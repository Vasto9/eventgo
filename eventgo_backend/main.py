# =============================================================
#  ███████╗██╗   ██╗███████╗███╗   ██╗████████╗ ██████╗  ██████╗
#  ██╔════╝██║   ██║██╔════╝████╗  ██║╚══██╔══╝██╔════╝ ██╔═══██╗
#  █████╗  ██║   ██║█████╗  ██╔██╗ ██║   ██║   ██║  ███╗██║   ██║
#  ██╔══╝  ╚██╗ ██╔╝██╔══╝  ██║╚██╗██║   ██║   ██║   ██║██║   ██║
#  ███████╗ ╚████╔╝ ███████╗██║ ╚████║   ██║   ╚██████╔╝╚██████╔╝
#  ╚══════╝  ╚═══╝  ╚══════╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝  ╚═════╝
# =============================================================
#  PROYECTO INTERMODULAR — 2B DAM — Davante
#  App de gestión y contratación de servicios para eventos
# =============================================================
#
#  👤 MASSIMO VASTA      → Arquitectura del backend, diseño de la
#                          API REST, configuración CORS y coordinación
#                          técnica general del proyecto.
#
#  👤 MARIO AMADOR       → Módulo de eventos y reservas, lógica de
#                          negocio, sistema de carrito y flujo de pagos.
#
#  👤 JAVIER MUÑOZ       → Sistema de autenticación JWT, seguridad,
#                          hashing de contraseñas y gestión de roles
#                          (usuario / proveedor / administrador).
#
#  👤 IGNACIO NAVAS      → Modelos de base de datos SQLAlchemy, schemas
#                          Pydantic, integración de proveedores y
#                          sistema de valoraciones y reseñas.
#
# =============================================================

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import engine, Base
from routers import auth_router, events_router, services_router, favorites_router

# Crear todas las tablas en la base de datos al iniciar
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="EventGo API",
    description="Backend para la plataforma de gestión y organización de eventos EventGo.",
    version="1.0.0",
    contact={
        "name": "Equipo EventGo — 2B DAM Davante",
    },
)

# Middleware CORS — permite peticiones desde Flutter (Android emulator usa 10.0.2.2)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(auth_router.router,     prefix="/auth",      tags=["Autenticación"])
app.include_router(events_router.router,   prefix="/events",    tags=["Eventos"])
app.include_router(services_router.router, prefix="/services",  tags=["Servicios"])
app.include_router(favorites_router.router,prefix="/favorites", tags=["Favoritos"])


@app.get("/", tags=["Health"])
def root():
    return {
        "app": "EventGo API",
        "version": "1.0.0",
        "status": "running",
        "docs": "/docs",
    }
