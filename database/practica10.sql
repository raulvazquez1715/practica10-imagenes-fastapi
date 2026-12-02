-- Práctica 10: API en FastAPI para la gestión y visualización de imágenes
-- Script de base de datos (MySQL)

CREATE DATABASE IF NOT EXISTS practica10;
USE practica10;

CREATE TABLE IF NOT EXISTS P10_foto (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    descripcion VARCHAR(255) NOT NULL,
    ruta_foto VARCHAR(255) NOT NULL,
    fecha TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP
);

-- Verificar la estructura:
-- DESC P10_foto;
