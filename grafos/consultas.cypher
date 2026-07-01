// ============================================================
// i) Consultas Cypher + respuesta de ejemplo
// Corresponden a los requerimientos G1-G4 de
// docs/01_requerimientos_consultas.md
// ============================================================

// ------------------------------------------------------------
// G1. Camino más corto (en número de rutas) de Santiago a Río.
// ------------------------------------------------------------
MATCH (origen:Ciudad {id:'stgo'}), (destino:Ciudad {id:'rio'}),
      p = shortestPath((origen)-[:RUTA*]->(destino))
RETURN [c IN nodes(p) | c.nombre] AS recorrido,
       length(p)                  AS numRutas;

/* Respuesta esperada:
 recorrido                                   | numRutas
 --------------------------------------------+---------
 ["Santiago", "Buenos Aires", "Río de Janeiro"] | 2
*/


// ------------------------------------------------------------
// G2. Ciudades de un país (Perú) y de un continente (América).
// ------------------------------------------------------------
// Por país:
MATCH (:Pais {codigo:'PE'})-[:CONTIENE]->(c:Ciudad)
RETURN c.nombre AS ciudad;
/* Respuesta: "Cusco", "Lima" */

// Por continente (dos saltos de CONTIENE):
MATCH (:Continente {codigo:'AM'})-[:CONTIENE]->(:Pais)-[:CONTIENE]->(c:Ciudad)
RETURN c.nombre AS ciudad
ORDER BY ciudad;
/* Respuesta: Buenos Aires, Cusco, Lima, Puerto Natales, Río de Janeiro, Santiago, Valparaíso */


// ------------------------------------------------------------
// G3. Destinos alcanzables desde Santiago en a lo más 2 rutas.
// ------------------------------------------------------------
MATCH (origen:Ciudad {id:'stgo'})-[:RUTA*1..2]->(destino:Ciudad)
RETURN DISTINCT destino.nombre AS alcanzable
ORDER BY alcanzable;

/* Respuesta esperada:
 alcanzable
 -----------
 Buenos Aires
 Cusco               // vía Lima (2 rutas)
 Lima
 Puerto Natales
 Río de Janeiro      // vía Buenos Aires (2 rutas)
 Valparaíso
*/


// ------------------------------------------------------------
// G4. Rutas que conectan dos países (Chile -> Perú) con su medio.
// ------------------------------------------------------------
MATCH (pa:Pais {codigo:'CL'})-[:CONTIENE]->(a:Ciudad)-[r:RUTA]->(b:Ciudad)<-[:CONTIENE]-(pb:Pais {codigo:'PE'})
RETURN a.nombre AS origen, b.nombre AS destino,
       r.medioId AS medioId, r.duracionHoras AS horas, r.costoUSD AS costo;

/* Respuesta esperada:
 origen   | destino | medioId | horas | costo
 ---------+---------+---------+-------+------
 Santiago | Lima    | 1       | 3.7   | 180
*/


// ------------------------------------------------------------
// Extra. Ruta más barata (suma de costoUSD) de Santiago a Cusco.
// ------------------------------------------------------------
MATCH p = (a:Ciudad {id:'stgo'})-[:RUTA*]->(b:Ciudad {id:'cusco'})
RETURN [c IN nodes(p) | c.nombre]                          AS recorrido,
       reduce(t = 0, r IN relationships(p) | t + r.costoUSD) AS costoTotal
ORDER BY costoTotal ASC
LIMIT 1;

/* Respuesta esperada:
 recorrido                          | costoTotal
 -----------------------------------+-----------
 ["Santiago", "Lima", "Cusco"]      | 270
*/
