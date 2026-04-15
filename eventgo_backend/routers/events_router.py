# -------------------------------------------------------
# events_router.py — CRUD de eventos
# Autor principal: Mario Amador
# -------------------------------------------------------

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List

from database import get_db
import models, schemas
from auth import get_current_user

router = APIRouter()


@router.post("/", response_model=schemas.EventoOut, status_code=201)
def crear_evento(
    data: schemas.EventoCreate,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    evento = models.Evento(**data.model_dump(), usuario_id=current_user.id)
    db.add(evento)
    db.commit()
    db.refresh(evento)
    return evento


@router.get("/", response_model=List[schemas.EventoOut])
def listar_eventos(
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    """Devuelve todos los eventos del usuario autenticado."""
    return db.query(models.Evento).filter(models.Evento.usuario_id == current_user.id).all()


@router.get("/{evento_id}", response_model=schemas.EventoOut)
def obtener_evento(
    evento_id: int,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    evento = db.query(models.Evento).filter(
        models.Evento.id == evento_id,
        models.Evento.usuario_id == current_user.id,
    ).first()
    if not evento:
        raise HTTPException(status_code=404, detail="Evento no encontrado")
    return evento


@router.put("/{evento_id}", response_model=schemas.EventoOut)
def actualizar_evento(
    evento_id: int,
    data: schemas.EventoUpdate,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    evento = db.query(models.Evento).filter(
        models.Evento.id == evento_id,
        models.Evento.usuario_id == current_user.id,
    ).first()
    if not evento:
        raise HTTPException(status_code=404, detail="Evento no encontrado")

    for field, value in data.model_dump(exclude_none=True).items():
        setattr(evento, field, value)
    db.commit()
    db.refresh(evento)
    return evento


@router.delete("/{evento_id}", status_code=204)
def eliminar_evento(
    evento_id: int,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    evento = db.query(models.Evento).filter(
        models.Evento.id == evento_id,
        models.Evento.usuario_id == current_user.id,
    ).first()
    if not evento:
        raise HTTPException(status_code=404, detail="Evento no encontrado")
    db.delete(evento)
    db.commit()
