-- ============================================================
-- TravelGraph - Esquema relacional (DDL)
-- Clases: Usuario, Resena, Categoria, MedioTransporte
-- Motor de referencia: PostgreSQL / SQLite / MySQL (SQL estándar)
-- ============================================================

DROP TABLE IF EXISTS Resena;
DROP TABLE IF EXISTS Usuario;
DROP TABLE IF EXISTS Categoria;
DROP TABLE IF EXISTS MedioTransporte;

-- Catálogo de categorías de lugares turísticos
CREATE TABLE Categoria (
    id_categoria  INTEGER      PRIMARY KEY,
    nombre        VARCHAR(50)  NOT NULL,
    descripcion   VARCHAR(200)
);

-- Catálogo de medios de transporte usados por las rutas (grafo)
CREATE TABLE MedioTransporte (
    id_medio      INTEGER      PRIMARY KEY,
    nombre        VARCHAR(50)  NOT NULL,   -- Avión, Bus, Tren...
    tipo          VARCHAR(30)              -- Aéreo, Terrestre, Marítimo
);

-- Usuarios viajeros
CREATE TABLE Usuario (
    id_usuario      INTEGER      PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    pais_origen     VARCHAR(60),
    fecha_registro  DATE         NOT NULL
);

-- Reseñas de lugares turísticos
-- lugar_id es una referencia LÓGICA al documento LugarTuristico en MongoDB
-- (no es FK relacional: persistencia políglota).
CREATE TABLE Resena (
    id_resena     INTEGER       PRIMARY KEY,
    calificacion  INTEGER       NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    comentario    VARCHAR(500),
    fecha         DATE          NOT NULL,
    id_usuario    INTEGER       NOT NULL,
    lugar_id      VARCHAR(60)   NOT NULL,
    FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario)
);
