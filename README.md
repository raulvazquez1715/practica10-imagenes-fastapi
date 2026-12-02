# Práctica 10 · API en FastAPI para la gestión y visualización de imágenes con Flutter

**Alumno:** Raúl Vázquez Martínez · **Matrícula:** 2025310266 · **Grupo:** LITIID019
**Materia:** Aplicaciones Móviles · **Docente:** Gabriel Alberto Martín Vega
Universidad Tecnológica de Querétaro

API en **FastAPI** que permite **subir, guardar y listar imágenes**. Usa **SQLAlchemy** para la base de datos **MySQL**, **Pydantic** para validar y **StaticFiles** para servir las imágenes. La app en **Flutter** toma una foto con la cámara, la sube a la API y muestra una galería con las fotos guardadas.

```
Flutter ──POST /fotos (form-data: descripcion + file)──▶ FastAPI ──▶ carpeta uploads/
   ▲                                                        │
   └──── GET /fotos  +  GET /uploads/<archivo> ◀────────────┴──▶ MySQL (P10_foto)
```

## Estructura del repositorio

```
practica10/
├── database/practica10.sql      # Script de la tabla P10_foto
├── backend/
│   ├── main.py                  # API en FastAPI
│   └── requirements.txt
├── app_flutter/
│   ├── lib/main.dart            # App Flutter: subir foto + galería
│   ├── pubspec.yaml
│   └── permisos.md              # Permisos de Android / iOS
└── docs/guion_video.md          # Guion para el video de demostración
```

## 1. Base de datos

```bash
mysql -u root < database/practica10.sql
```

| Campo | Tipo | Null | Llave | Default |
|---|---|---|---|---|
| id | int | NO | PRI | auto_increment |
| descripcion | varchar(255) | NO | | |
| ruta_foto | varchar(255) | NO | | |
| fecha | timestamp | YES | | CURRENT_TIMESTAMP |

## 2. API

Instalación (comprueba cada librería con `pip show nombrelibreria`):

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

| Librería | ¿Estándar? | Uso |
|---|---|---|
| fastapi | No | Framework de la API |
| uvicorn | No | Servidor ASGI |
| sqlalchemy | No | ORM y modelo `P10_foto` |
| pymysql | No | Conector de MySQL |
| pydantic | No | Validación (`FotoSchema`, `FotoResponse`) |
| python-multipart | No | Recibir archivos con `UploadFile` |
| aiofiles | No | Requerido por `StaticFiles` |
| shutil, os, datetime, typing | Sí | Copiar archivos, rutas, fechas y tipado |

| Método | Endpoint | Descripción |
|---|---|---|
| POST | `/fotos` | Recibe `descripcion` (texto) y `file` (imagen) en form-data, guarda la imagen en `uploads/` y el registro en MySQL |
| GET | `/fotos` | Lista todas las fotos (`id`, `descripcion`, `ruta_foto`, `fecha`) |
| GET | `/uploads/<archivo>` | Sirve la imagen como archivo estático con su tipo MIME (`image/png`, `image/jpeg`…) |

Documentación interactiva: <http://127.0.0.1:8000/docs>

### Prueba en Postman
1. Crea una nueva petición **POST** a `http://localhost:8000/fotos`.
2. En **Body**, selecciona **form-data**.
3. Agrega la key `descripcion` de tipo **Text** y la key `file` de tipo **File**, y elige una imagen.
4. Presiona **Send**: la respuesta es `200 OK` con `"msg": "Foto subida correctamente"`.

### Ajustes al código base
- **Base de datos:** `tu_base_de_datos` se cambió a `practica10`; también se puede configurar con la variable de entorno `DATABASE_URL`.
- **Tipo MIME:** solo se aceptan imágenes (`jpeg`, `png`, `gif`, `webp`); cualquier otro archivo responde `400`. Flutter envía `application/octet-stream`, así que en ese caso el tipo se deduce por la extensión.
- **Nombres únicos:** cada archivo se guarda con fecha y un código aleatorio para no sobrescribir fotos con el mismo nombre.
- **Pydantic v2:** se usa `model_config = ConfigDict(from_attributes=True)` en lugar de `class Config`, y `declarative_base` se importa de `sqlalchemy.orm`.
- **Tabla automática:** `Base.metadata.create_all()` crea la tabla si no existe.

### Pruebas realizadas (MariaDB 10.11)

```text
POST /fotos  descripcion="Hola Foto 1", file=foto1.png        → 200 {"msg":"Foto subida correctamente","foto":{"id":1,...}}
POST /fotos  file=scaled_123.jpg (application/octet-stream)   → 200 (tipo deducido por extensión, como lo envía Flutter)
POST /fotos  file=nota.txt                                    → 400 {"detail":"Tipo de archivo no permitido: text/plain"}
POST /fotos  sin descripcion                                  → 422 Field required
GET  /fotos                                                   → 200 lista de fotos (más reciente primero)
GET  /uploads/<archivo>.png                                   → 200 content-type: image/png
```

## 3. App Flutter

1. Copia `app_flutter/lib/main.dart` en tu proyecto y agrega `http` e `image_picker` de `pubspec.yaml`. Luego ejecuta `flutter pub get`.
2. Agrega los permisos de `app_flutter/permisos.md`.
3. Ajusta `baseUrl`:
   - Emulador de Android: `http://10.0.2.2:8000`
   - Celular físico: `http://<IP de tu PC>:8000`
4. Ejecuta `flutter run`.

Pantallas:
- **Subir Foto** (código base): «Tomar Foto» abre la cámara, se escribe la descripción y «Subir a API» envía un `MultipartRequest` a `POST /fotos`.
- **Galería** (agregada para la parte de visualización): se abre con el ícono 🖼️ o con «Ver fotos subidas». Consume `GET /fotos` y muestra cada imagen con `Image.network` desde `/uploads/`, junto con su descripción y fecha. Se actualiza deslizando hacia abajo.

## Video de demostración

🎥 Enlace al video: _(pega aquí tu enlace de YouTube o Drive)_
