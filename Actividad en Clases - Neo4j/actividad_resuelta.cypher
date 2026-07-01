// ============================================================
// Actividad en Clase - Neo4j (recomendación sobre grafo de compras)
// Consultas LIMPIAS (las del PDF traen 'x' en vez de '-' por error de copiado)
// + resultado esperado de cada una (según los datos de compras.txt).
// Cargar primero los datos: pegar el contenido de compras.txt y ejecutar.
// ============================================================

// --- Datos (igual que compras.txt) ---
// 6 Producto, 4 Usuario, 3 Marca, 7 COMPRO, 4 PERTENECE_A.
// (Si vas a cargar en una base que ya tiene otro grafo, considera limpiarla:
//  MATCH (n) DETACH DELETE n;  — ¡borra TODO!)

// ------------------------------------------------------------
// Consulta 1: Listar productos con precio
MATCH (p:Producto) RETURN p.nombre, p.precio;
/* iPhone 13→900, Galaxy S21→null, MacBook Air→1200, Dell XPS 13→1100,
   AirPods Pro→null, Mouse Logitech→null */

// Consulta 2: Productos sin precio
MATCH (p:Producto) WHERE p.precio IS NULL RETURN p.nombre;
/* Galaxy S21, AirPods Pro, Mouse Logitech */

// Consulta 3: Productos con marca (OPTIONAL)
MATCH (p:Producto)
OPTIONAL MATCH (p)-[:PERTENECE_A]->(m:Marca)
RETURN p.nombre, m.nombre;
/* iPhone 13→Apple, Galaxy S21→Samsung, MacBook Air→Apple, Dell XPS 13→Dell,
   AirPods Pro→null, Mouse Logitech→null */

// Consulta 4: Compras de Juan
MATCH (:Usuario {nombre:"Juan"})--(p:Producto) RETURN p.nombre;
/* iPhone 13, AirPods Pro */

// Consulta 5: Quién compró iPhone
MATCH (:Producto {nombre:"iPhone 13"})<-[:COMPRO]-(u) RETURN u.nombre;
/* Juan, Pedro */

// Consulta 6: Usuarios similares
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)
RETURN otro.nombre, COUNT(*) AS coincidencias ORDER BY coincidencias DESC;
/* Pedro → 1  (ambos compraron iPhone 13) */

// Consulta 7: Recomendación básica
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)-[:COMPRO]->(rec)
WHERE NOT (u)-[:COMPRO]->(rec)
RETURN DISTINCT rec.nombre;
/* MacBook Air  (Pedro también compró iPhone y además MacBook) */

// Consulta 8: Productos comprados juntos
MATCH (p1:Producto)<-[:COMPRO]-(u)-[:COMPRO]->(p2:Producto)
WHERE p1 <> p2
RETURN p1.nombre, p2.nombre, COUNT(*) AS frecuencia ORDER BY frecuencia DESC;
/* Cada par con frecuencia 1 (en ambos sentidos): iPhone-AirPods, iPhone-MacBook,
   Dell-Mouse (y sus inversos) */

// Consulta 9: Usuarios sin edad
MATCH (u:Usuario) WHERE u.edad IS NULL RETURN u.nombre;
/* Ana */

// Consulta 10: Recomendación básica (igual a la 7)
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)-[:COMPRO]->(rec)
WHERE NOT (u)-[:COMPRO]->(rec)
RETURN DISTINCT rec.nombre;
/* MacBook Air */

// Consulta 11: Recomendación con ranking
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)-[:COMPRO]->(rec)
WHERE NOT (u)-[:COMPRO]->(rec)
RETURN rec.nombre, COUNT(*) AS score ORDER BY score DESC;
/* MacBook Air → 1 */

// Consulta 12: Recomendación por marca
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)-[:PERTENECE_A]->(m)<-[:PERTENECE_A]-(rec)
WHERE NOT (u)-[:COMPRO]->(rec)
RETURN DISTINCT rec.nombre;
/* MacBook Air  (Juan compró iPhone=Apple; otro Apple es MacBook) */

// Consulta 13: Recomendación combinada (usuarios + marca)
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p1)<-[:COMPRO]-(otro)-[:COMPRO]->(rec)
OPTIONAL MATCH (rec)-[:PERTENECE_A]->(m)
WHERE NOT (u)-[:COMPRO]->(rec)
RETURN rec.nombre, COUNT(otro) AS score, m.nombre ORDER BY score DESC;
/* MacBook Air → 1, Apple */

// Consulta 14: Productos comprados juntos (coocurrencia) — igual a la 8
MATCH (p1:Producto)<-[:COMPRO]-(u)-[:COMPRO]->(p2:Producto)
WHERE p1 <> p2
RETURN p1.nombre, p2.nombre, COUNT(*) AS frecuencia ORDER BY frecuencia DESC;

// Consulta 15: Usuarios similares (ranking) — igual a la 6
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)
RETURN otro.nombre, COUNT(*) AS similitud ORDER BY similitud DESC;
/* Pedro → 1 */

// Consulta 16: Recomendación excluyendo productos sin precio
MATCH (u:Usuario {nombre:"Juan"})-[:COMPRO]->(p)<-[:COMPRO]-(otro)-[:COMPRO]->(rec)
WHERE NOT (u)-[:COMPRO]->(rec) AND rec.precio IS NOT NULL
RETURN DISTINCT rec.nombre;
/* MacBook Air  (tiene precio 1200) */

// Consulta 17: Score de recomendación global
MATCH (p:Producto)<-[:COMPRO]-(:Usuario)-[:COMPRO]->(rec:Producto)
WHERE p <> rec
RETURN rec.nombre, COUNT(*) AS score ORDER BY score DESC;
/* iPhone 13 → 2; AirPods Pro, MacBook Air, Dell XPS 13, Mouse Logitech → 1 c/u */
