-- ============================================================
-- e) Consultas SQL + respuesta de ejemplo
-- Cada consulta corresponde a un requerimiento de
-- docs/01_requerimientos_consultas.md
-- ============================================================

-- ------------------------------------------------------------
-- R1. Usuarios registrados, filtrando por país de origen.
-- ------------------------------------------------------------
SELECT id_usuario, nombre, email, pais_origen, fecha_registro
FROM   Usuario
WHERE  pais_origen = 'Chile'
ORDER  BY fecha_registro;

/* Respuesta esperada:
 id_usuario | nombre       | email              | pais_origen | fecha_registro
 -----------+--------------+--------------------+-------------+---------------
 1          | Camila Rojas | camila@example.com | Chile       | 2026-05-10
*/


-- ------------------------------------------------------------
-- R2. Promedio de calificación y número de reseñas por lugar.
-- ------------------------------------------------------------
SELECT lugar_id,
       COUNT(*)                       AS total_resenas,
       ROUND(AVG(calificacion), 2)    AS promedio
FROM   Resena
GROUP  BY lugar_id
ORDER  BY promedio DESC, lugar_id;   -- desempate estable cuando hay igual promedio

/* Respuesta esperada:
 lugar_id            | total_resenas | promedio
 --------------------+---------------+---------
 lug-torres-paine    | 1             | 5.00
 lug-machu-picchu    | 2             | 4.50
 lug-cerros-valpo    | 1             | 4.00
 lug-cristo-redentor | 2             | 4.00
*/


-- ------------------------------------------------------------
-- R3. Top categorías mejor evaluadas.
-- Cruza categoría (SQL) con reseñas (SQL) usando el mapeo
-- lugar_id -> categoría (resuelto aquí con un VALUES de apoyo,
-- porque la categoría real del lugar vive en Mongo).
-- ------------------------------------------------------------
-- Subconsulta con UNION ALL (portable a PostgreSQL, SQLite y MySQL;
-- el CTE con VALUES de cuatro filas no es válido en MySQL).
SELECT c.nombre                       AS categoria,
       COUNT(r.id_resena)             AS total_resenas,
       ROUND(AVG(r.calificacion), 2)  AS promedio
FROM   Resena r
JOIN   (
           SELECT 'lug-machu-picchu'   AS lugar_id, 2 AS id_categoria
           UNION ALL SELECT 'lug-torres-paine',    1
           UNION ALL SELECT 'lug-cristo-redentor', 3
           UNION ALL SELECT 'lug-cerros-valpo',    3
       ) lc ON lc.lugar_id = r.lugar_id
JOIN   Categoria c ON c.id_categoria = lc.id_categoria
GROUP  BY c.nombre
ORDER  BY promedio DESC, categoria;

/* Respuesta esperada:
 categoria     | total_resenas | promedio
 --------------+---------------+---------
 Naturaleza    | 1             | 5.00
 Arqueológico  | 2             | 4.50
 Urbano        | 3             | 4.00   -- (5 + 3 + 4) / 3
*/


-- ------------------------------------------------------------
-- R4. Todas las reseñas de un usuario, ordenadas por fecha.
-- ------------------------------------------------------------
SELECT r.id_resena, r.lugar_id, r.calificacion, r.comentario, r.fecha
FROM   Resena r
JOIN   Usuario u ON u.id_usuario = r.id_usuario
WHERE  u.nombre = 'Camila Rojas'
ORDER  BY r.fecha;

/* Respuesta esperada:
 id_resena | lugar_id            | calificacion | comentario                  | fecha
 ----------+---------------------+--------------+-----------------------------+-----------
 1         | lug-machu-picchu    | 5            | Imperdible, vistas...       | 2026-06-02
 5         | lug-cristo-redentor | 3            | Lindo pero caro el acceso   | 2026-06-11
*/
