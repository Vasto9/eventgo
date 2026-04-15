# -------------------------------------------------------
# services_router.py — Servicios / catálogo de proveedores
# Autor principal: Ignacio Navas
# -------------------------------------------------------

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional

from database import get_db
import models, schemas
from auth import get_current_user, require_proveedor

router = APIRouter()


@router.get("/", response_model=List[schemas.ServicioOut])
def listar_servicios(
    categoria: Optional[str] = Query(None),
    precio_max: Optional[float] = Query(None),
    orden: Optional[str] = Query("precio"),   # "precio" | "rating"
    db: Session = Depends(get_db),
):
    """Catálogo público de servicios con filtros opcionales."""
    query = db.query(models.Servicio).filter(models.Servicio.activo == True)

    if categoria:
        query = query.filter(models.Servicio.categoria == categoria)
    if precio_max:
        query = query.filter(models.Servicio.precio <= precio_max)
    if orden == "rating":
        query = query.order_by(models.Servicio.rating.desc())
    else:
        query = query.order_by(models.Servicio.precio.asc())

    return query.all()


@router.get("/{servicio_id}", response_model=schemas.ServicioOut)
def obtener_servicio(servicio_id: int, db: Session = Depends(get_db)):
    servicio = db.query(models.Servicio).filter(models.Servicio.id == servicio_id).first()
    if not servicio:
        raise HTTPException(status_code=404, detail="Servicio no encontrado")
    return servicio


@router.post("/", response_model=schemas.ServicioOut, status_code=201)
def crear_servicio(
    data: schemas.ServicioCreate,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(require_proveedor),
):
    """Solo proveedores pueden publicar servicios."""
    servicio = models.Servicio(**data.model_dump(), proveedor_id=current_user.id)
    db.add(servicio)
    db.commit()
    db.refresh(servicio)
    return servicio


@router.post("/{servicio_id}/reservar", response_model=schemas.ReservaOut, status_code=201)
def reservar_servicio(
    servicio_id: int,
    data: schemas.ReservaCreate,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    servicio = db.query(models.Servicio).filter(models.Servicio.id == servicio_id).first()
    if not servicio or not servicio.activo:
        raise HTTPException(status_code=404, detail="Servicio no disponible")

    reserva = models.Reserva(
        usuario_id   = current_user.id,
        servicio_id  = servicio_id,
        evento_id    = data.evento_id,
        precio_total = data.precio_total,
    )
    db.add(reserva)
    db.commit()
    db.refresh(reserva)
    return reserva


@router.post("/{servicio_id}/resena", response_model=schemas.ResenaOut, status_code=201)
def añadir_resena(
    servicio_id: int,
    data: schemas.ResenaCreate,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    servicio = db.query(models.Servicio).filter(models.Servicio.id == servicio_id).first()
    if not servicio:
        raise HTTPException(status_code=404, detail="Servicio no encontrado")

    resena = models.Resena(
        usuario_id  = current_user.id,
        servicio_id = servicio_id,
        puntuacion  = data.puntuacion,
        comentario  = data.comentario,
    )
    db.add(resena)

    # Actualizar rating del servicio
    todas = db.query(models.Resena).filter(models.Resena.servicio_id == servicio_id).all()
    total_puntos = sum(r.puntuacion for r in todas) + data.puntuacion
    servicio.num_resenas += 1
    servicio.rating = round(total_puntos / servicio.num_resenas, 2)

    db.commit()
    db.refresh(resena)
    return resena
