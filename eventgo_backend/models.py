# -------------------------------------------------------
# models.py — Modelos SQLAlchemy (tablas de la BBDD)
# Autor principal: Ignacio Navas
# -------------------------------------------------------

from sqlalchemy import Column, Integer, String, Float, Boolean, DateTime, ForeignKey, Enum as SAEnum
from sqlalchemy.orm import relationship
from datetime import datetime
import enum

from database import Base


# ─── Enumeraciones ───────────────────────────────────────

class RolUsuario(str, enum.Enum):
    usuario    = "usuario"
    proveedor  = "proveedor"
    admin      = "admin"

class CategoriaEvento(str, enum.Enum):
    cumpleanos   = "cumpleanos"
    boda         = "boda"
    comunion     = "comunion"
    celebracion  = "celebracion"
    empresa      = "empresa"

class EstadoReserva(str, enum.Enum):
    pendiente   = "pendiente"
    confirmada  = "confirmada"
    cancelada   = "cancelada"


# ─── Modelo: Usuario ─────────────────────────────────────

class Usuario(Base):
    __tablename__ = "usuarios"

    id            = Column(Integer, primary_key=True, index=True)
    email         = Column(String, unique=True, index=True, nullable=False)
    nombre        = Column(String, nullable=False)
    apellidos     = Column(String, nullable=False)
    password_hash = Column(String, nullable=False)
    telefono      = Column(String, nullable=True)
    genero        = Column(String, nullable=True)
    edad          = Column(Integer, nullable=True)
    rol           = Column(SAEnum(RolUsuario), default=RolUsuario.usuario, nullable=False)
    activo        = Column(Boolean, default=True)
    created_at    = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    eventos    = relationship("Evento",    back_populates="organizador")
    favoritos  = relationship("Favorito",  back_populates="usuario")
    reservas   = relationship("Reserva",   back_populates="usuario")
    resenas    = relationship("Resena",    back_populates="usuario")


# ─── Modelo: Evento ──────────────────────────────────────

class Evento(Base):
    __tablename__ = "eventos"

    id           = Column(Integer, primary_key=True, index=True)
    titulo       = Column(String, nullable=False)
    descripcion  = Column(String, nullable=True)
    categoria    = Column(SAEnum(CategoriaEvento), nullable=False)
    fecha        = Column(DateTime, nullable=False)
    ubicacion    = Column(String, nullable=True)
    usuario_id   = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    created_at   = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    organizador = relationship("Usuario",  back_populates="eventos")
    reservas    = relationship("Reserva",  back_populates="evento")


# ─── Modelo: Servicio (ofertado por proveedores) ─────────

class Servicio(Base):
    __tablename__ = "servicios"

    id            = Column(Integer, primary_key=True, index=True)
    nombre        = Column(String, nullable=False)
    descripcion   = Column(String, nullable=True)
    categoria     = Column(String, nullable=False)         # ej: "catering", "fotografia", "decoracion"
    precio        = Column(Float, nullable=False)
    imagen_url    = Column(String, nullable=True)
    proveedor_id  = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    rating        = Column(Float, default=0.0)
    num_resenas   = Column(Integer, default=0)
    activo        = Column(Boolean, default=True)
    created_at    = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    proveedor = relationship("Usuario")
    favoritos = relationship("Favorito", back_populates="servicio")
    reservas  = relationship("Reserva",  back_populates="servicio")
    resenas   = relationship("Resena",   back_populates="servicio")


# ─── Modelo: Favorito ────────────────────────────────────

class Favorito(Base):
    __tablename__ = "favoritos"

    id           = Column(Integer, primary_key=True, index=True)
    usuario_id   = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    servicio_id  = Column(Integer, ForeignKey("servicios.id"), nullable=False)
    created_at   = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    usuario  = relationship("Usuario",  back_populates="favoritos")
    servicio = relationship("Servicio", back_populates="favoritos")


# ─── Modelo: Reserva ─────────────────────────────────────

class Reserva(Base):
    __tablename__ = "reservas"

    id           = Column(Integer, primary_key=True, index=True)
    usuario_id   = Column(Integer, ForeignKey("usuarios.id"), nullable=False)
    servicio_id  = Column(Integer, ForeignKey("servicios.id"), nullable=False)
    evento_id    = Column(Integer, ForeignKey("eventos.id"),   nullable=True)
    estado       = Column(SAEnum(EstadoReserva), default=EstadoReserva.pendiente)
    precio_total = Column(Float, nullable=False)
    created_at   = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    usuario  = relationship("Usuario",  back_populates="reservas")
    servicio = relationship("Servicio", back_populates="reservas")
    evento   = relationship("Evento",   back_populates="reservas")


# ─── Modelo: Reseña ──────────────────────────────────────

class Resena(Base):
    __tablename__ = "resenas"

    id           = Column(Integer, primary_key=True, index=True)
    usuario_id   = Column(Integer, ForeignKey("usuarios.id"),  nullable=False)
    servicio_id  = Column(Integer, ForeignKey("servicios.id"), nullable=False)
    puntuacion   = Column(Integer, nullable=False)    # 1-5
    comentario   = Column(String, nullable=True)
    created_at   = Column(DateTime, default=datetime.utcnow)

    # Relaciones
    usuario  = relationship("Usuario",  back_populates="resenas")
    servicio = relationship("Servicio", back_populates="resenas")
