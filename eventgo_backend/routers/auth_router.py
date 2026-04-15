# -------------------------------------------------------
# auth_router.py — Endpoints de registro y login
# Autor principal: Javier Muñoz
# -------------------------------------------------------

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
import models, schemas
from auth import hash_password, verify_password, create_access_token

router = APIRouter()


@router.post("/register", response_model=schemas.Token, status_code=201)
def register(data: schemas.UsuarioCreate, db: Session = Depends(get_db)):
    """Registra un nuevo usuario y devuelve su token JWT."""
    if db.query(models.Usuario).filter(models.Usuario.email == data.email).first():
        raise HTTPException(status_code=400, detail="El email ya está registrado")

    nuevo_usuario = models.Usuario(
        email         = data.email,
        nombre        = data.nombre,
        apellidos     = data.apellidos,
        password_hash = hash_password(data.password),
        telefono      = data.telefono,
        genero        = data.genero,
        edad          = data.edad,
    )
    db.add(nuevo_usuario)
    db.commit()
    db.refresh(nuevo_usuario)

    token = create_access_token({"sub": nuevo_usuario.id})
    return schemas.Token(access_token=token, usuario=nuevo_usuario)


@router.post("/login", response_model=schemas.Token)
def login(data: schemas.LoginRequest, db: Session = Depends(get_db)):
    """Inicia sesión y devuelve el token JWT."""
    usuario = db.query(models.Usuario).filter(models.Usuario.email == data.email).first()
    if not usuario or not verify_password(data.password, usuario.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Email o contraseña incorrectos",
        )
    if not usuario.activo:
        raise HTTPException(status_code=403, detail="Cuenta desactivada")

    token = create_access_token({"sub": usuario.id})
    return schemas.Token(access_token=token, usuario=usuario)
