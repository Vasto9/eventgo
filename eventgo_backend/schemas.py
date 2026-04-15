# -------------------------------------------------------
# schemas.py — Schemas Pydantic (validación y serialización)
# Autor principal: Ignacio Navas
# -------------------------------------------------------

from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime
from models import RolUsuario, CategoriaEvento, EstadoReserva


# ─── Schemas de Usuario ──────────────────────────────────

class UsuarioCreate(BaseModel):
    email:     EmailStr
    nombre:    str        = Field(..., min_length=2)
    apellidos: str        = Field(..., min_length=2)
    password:  str        = Field(..., min_length=6)
    telefono:  Optional[str]  = None
    genero:    Optional[str]  = None
    edad:      Optional[int]  = Field(None, ge=16, le=120)

class UsuarioOut(BaseModel):
    id:         int
    email:      str
    nombre:     str
    apellidos:  str
    telefono:   Optional[str]
    genero:     Optional[str]
    edad:       Optional[int]
    rol:        RolUsuario
    activo:     bool
    created_at: datetime

    class Config:
        from_attributes = True

class UsuarioUpdate(BaseModel):
    nombre:    Optional[str] = None
    apellidos: Optional[str] = None
    telefono:  Optional[str] = None
    genero:    Optional[str] = None
    edad:      Optional[int] = None


# ─── Schemas de Autenticación ────────────────────────────

class LoginRequest(BaseModel):
    email:    EmailStr
    password: str

class Token(BaseModel):
    access_token: str
    token_type:   str = "bearer"
    usuario:      UsuarioOut


# ─── Schemas de Evento ───────────────────────────────────

class EventoCreate(BaseModel):
    titulo:      str              = Field(..., min_length=3)
    descripcion: Optional[str]   = None
    categoria:   CategoriaEvento
    fecha:       datetime
    ubicacion:   Optional[str]   = None

class EventoOut(BaseModel):
    id:          int
    titulo:      str
    descripcion: Optional[str]
    categoria:   CategoriaEvento
    fecha:       datetime
    ubicacion:   Optional[str]
    usuario_id:  int
    created_at:  datetime

    class Config:
        from_attributes = True

class EventoUpdate(BaseModel):
    titulo:      Optional[str]            = None
    descripcion: Optional[str]            = None
    categoria:   Optional[CategoriaEvento]= None
    fecha:       Optional[datetime]       = None
    ubicacion:   Optional[str]            = None


# ─── Schemas de Servicio ─────────────────────────────────

class ServicioCreate(BaseModel):
    nombre:      str    = Field(..., min_length=3)
    descripcion: Optional[str]  = None
    categoria:   str
    precio:      float  = Field(..., gt=0)
    imagen_url:  Optional[str]  = None

class ServicioOut(BaseModel):
    id:           int
    nombre:       str
    descripcion:  Optional[str]
    categoria:    str
    precio:       float
    imagen_url:   Optional[str]
    proveedor_id: int
    rating:       float
    num_resenas:  int
    activo:       bool
    created_at:   datetime

    class Config:
        from_attributes = True


# ─── Schemas de Favorito ─────────────────────────────────

class FavoritoOut(BaseModel):
    id:          int
    usuario_id:  int
    servicio_id: int
    servicio:    ServicioOut
    created_at:  datetime

    class Config:
        from_attributes = True


# ─── Schemas de Reserva ──────────────────────────────────

class ReservaCreate(BaseModel):
    servicio_id:  int
    evento_id:    Optional[int] = None
    precio_total: float = Field(..., gt=0)

class ReservaOut(BaseModel):
    id:           int
    usuario_id:   int
    servicio_id:  int
    evento_id:    Optional[int]
    estado:       EstadoReserva
    precio_total: float
    created_at:   datetime

    class Config:
        from_attributes = True


# ─── Schemas de Reseña ───────────────────────────────────

class ResenaCreate(BaseModel):
    servicio_id: int
    puntuacion:  int   = Field(..., ge=1, le=5)
    comentario:  Optional[str] = None

class ResenaOut(BaseModel):
    id:          int
    usuario_id:  int
    servicio_id: int
    puntuacion:  int
    comentario:  Optional[str]
    created_at:  datetime

    class Config:
        from_attributes = True
