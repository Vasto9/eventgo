# -------------------------------------------------------
# favorites_router.py — Sistema de favoritos
# Autor principal: Mario Amador
# -------------------------------------------------------

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List

from database import get_db
import models, schemas
from auth import get_current_user

router = APIRouter()


@router.get("/", response_model=List[schemas.FavoritoOut])
def mis_favoritos(
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    return db.query(models.Favorito).filter(models.Favorito.usuario_id == current_user.id).all()


@router.post("/{servicio_id}", response_model=schemas.FavoritoOut, status_code=201)
def añadir_favorito(
    servicio_id: int,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    ya_existe = db.query(models.Favorito).filter(
        models.Favorito.usuario_id  == current_user.id,
        models.Favorito.servicio_id == servicio_id,
    ).first()
    if ya_existe:
        raise HTTPException(status_code=400, detail="Ya está en favoritos")

    servicio = db.query(models.Servicio).filter(models.Servicio.id == servicio_id).first()
    if not servicio:
        raise HTTPException(status_code=404, detail="Servicio no encontrado")

    fav = models.Favorito(usuario_id=current_user.id, servicio_id=servicio_id)
    db.add(fav)
    db.commit()
    db.refresh(fav)
    return fav


@router.delete("/{servicio_id}", status_code=204)
def quitar_favorito(
    servicio_id: int,
    db: Session = Depends(get_db),
    current_user: models.Usuario = Depends(get_current_user),
):
    fav = db.query(models.Favorito).filter(
        models.Favorito.usuario_id  == current_user.id,
        models.Favorito.servicio_id == servicio_id,
    ).first()
    if not fav:
        raise HTTPException(status_code=404, detail="No está en favoritos")
    db.delete(fav)
    db.commit()
