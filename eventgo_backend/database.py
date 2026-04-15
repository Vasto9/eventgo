# -------------------------------------------------------
# database.py — Configuración SQLAlchemy + SQLite
# Autor principal: Massimo Vasta
# -------------------------------------------------------

from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

# En desarrollo usamos SQLite. Para producción cambiar por PostgreSQL:
# "postgresql://usuario:contraseña@localhost/eventgo_db"
DATABASE_URL = "sqlite:///./eventgo.db"

engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False},  # Solo necesario para SQLite
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()


def get_db():
    """Dependency para obtener una sesión de BBDD por request."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
