# EventGo 🎉

App para la organización y gestión de eventos, conectando usuarios con proveedores de servicios (catering, fotografía, decoración, música...).

**Proyecto Intermodular — 2B DAM · Grupo 4**

| Nombre | Rol |
|--------|-----|
| Massimo Vasta | Backend & coordinación |
| Mario Amador | Frontend Flutter |
| Javier Muñoz | Base de datos & modelos |
| Ignacio Navas | API & servicios |

---

## Stack tecnológico

| Capa | Tecnología |
|------|-----------|
| Frontend | Flutter 3.29 (Dart) |
| Backend | FastAPI + Uvicorn |
| Base de datos | SQLite (dev) / PostgreSQL (prod) |
| Auth | JWT (python-jose) + bcrypt |
| Estado (Flutter) | Provider |

---

## Estructura del proyecto

```
eventgo/
├── eventgo_backend/      # API REST con FastAPI
│   ├── main.py
│   ├── models.py
│   ├── schemas.py
│   ├── auth.py
│   ├── database.py
│   ├── requirements.txt
│   └── routers/
│       ├── auth_router.py
│       ├── events_router.py
│       ├── services_router.py
│       └── favorites_router.py
│
└── eventgo_flutter/      # App móvil Flutter
    ├── lib/
    │   ├── main.dart
    │   ├── theme/
    │   ├── models/
    │   ├── services/
    │   └── screens/
    └── pubspec.yaml
```

---

## Arrancar el proyecto

### Backend

```bash
cd eventgo_backend
pip install -r requirements.txt
python -m uvicorn main:app --reload --port 8000
```

API docs: http://localhost:8000/docs

### Flutter

```bash
cd eventgo_flutter
flutter pub get
flutter run
```

> **Nota**: En el emulador Android, el backend se accede como `http://10.0.2.2:8000`

---

## Endpoints principales

| Método | Ruta | Descripción |
|--------|------|-------------|
| POST | `/auth/register` | Registro de usuario |
| POST | `/auth/login` | Login → JWT |
| GET | `/services/` | Catálogo público |
| POST | `/services/` | Crear servicio (proveedor) |
| GET | `/events/` | Mis eventos |
| POST | `/events/` | Crear evento |
| GET | `/favorites/` | Mis favoritos |
| POST | `/favorites/{id}` | Añadir favorito |

---

## Colores de la app

| Variable | Hex |
|----------|-----|
| Primary | `#1B6B5A` |
| Accent | `#4ECBA5` |
| Background | `#121212` |
| Surface | `#1E1E1E` |
