# Guion para el video de demostración (3–5 minutos)

> Ten listos antes de grabar: MySQL encendido, la API corriendo (`uvicorn main:app --host 0.0.0.0 --port 8000`), Postman abierto, el emulador o celular con la app, y una imagen en tu computadora para la prueba en Postman.

## 1. Presentación (≈20 s)
**Di:** "Hola, soy Raúl Vázquez Martínez, del grupo LITIID019. Les presento la Práctica 10 de Aplicaciones Móviles: una API en FastAPI para subir, guardar y mostrar imágenes, conectada a MySQL y a una app en Flutter."

## 2. Base de datos (≈20 s)
**Pantalla:** `DESC P10_foto;` en MySQL.
**Di:** "La tabla P10_foto tiene el id autoincremental, la descripción, la ruta donde se guarda la imagen y la fecha, que se llena automáticamente."

## 3. Código de la API (≈60 s)
**Pantalla:** `backend/main.py`.
**Di:**
- "Primero se configura la conexión a MySQL con SQLAlchemy y se define el modelo FotoDB."
- "Con Pydantic, FotoSchema y FotoResponse validan y dan formato a las respuestas."
- "Se habilita CORS para que Flutter pueda hacer peticiones, y la carpeta uploads se monta como archivos estáticos para poder ver las imágenes desde el navegador o la app."
- "El endpoint POST /fotos recibe la descripción y el archivo en form-data, valida que sea una imagen, la guarda en la carpeta uploads y registra la ruta en la base de datos. GET /fotos regresa la lista de fotos."

## 4. Prueba en Postman (≈45 s)
1. Petición POST a `http://localhost:8000/fotos`, Body → form-data, `descripcion` (Text) y `file` (File). Presiona **Send**. "Responde 200 con el mensaje Foto subida correctamente y los datos guardados."
2. Petición GET a `http://localhost:8000/fotos`. "Aquí está la lista de fotos."
3. Abre en el navegador `http://localhost:8000/uploads/<archivo>`. "La imagen se sirve como archivo estático con su tipo MIME correcto."

## 5. App en Flutter (≈60 s)
1. "Esta es la pantalla Subir Foto." Presiona **Tomar Foto**, toma la foto, escribe una descripción y presiona **Subir a API**. "Aparece el mensaje Foto subida correctamente."
2. Presiona el ícono de galería. "La galería consume GET /fotos y muestra cada imagen con su descripción y fecha. Las imágenes se cargan desde la carpeta uploads de la API."

## 6. Cierre (≈15 s)
**Pantalla:** `SELECT * FROM P10_foto;` y la carpeta `uploads`.
**Di:** "Los registros quedan en MySQL y los archivos en la carpeta uploads. Con esto se completa el flujo: la app toma la foto, la API la guarda y la galería la muestra. El código está en el repositorio de GitHub. Gracias."
