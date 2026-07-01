// ============================================================
// Consultas sobre el grafo turístico de Chile (chile_turismo.cypher)
// Ordenadas de más simple a más avanzada — sirven para la clase de hoy
// y para practicar Cypher. Pega una a la vez en el Neo4j Browser.
// ============================================================

// --- NIVEL 1: ver y filtrar --------------------------------

// 1.1 Ver TODO el grafo (cuidado, son ~107 nodos; bonito para screenshot)
MATCH (n)-[r]->(m) RETURN n, r, m;

// 1.2 Todas las regiones con su capital
MATCH (:Pais {codigo:'CL'})-[:CONTIENE]->(r:Region)
RETURN r.nombre AS region, r.capital AS capital
ORDER BY region;

// 1.3 Atracciones de tipo "Playa"
MATCH (a:Atraccion {tipo:'Playa'})
RETURN a.nombre AS playa;

// 1.4 Todas las atracciones de una ciudad
MATCH (c:Ciudad {nombre:'San Pedro de Atacama'})-[:TIENE]->(a:Atraccion)
RETURN a.nombre AS atraccion, a.tipo AS tipo;


// --- NIVEL 2: recorridos y agrupaciones --------------------

// 2.1 Atracciones agrupadas por región (recorrido de 2 saltos)
MATCH (r:Region)-[:CONTIENE]->(:Ciudad)-[:TIENE]->(a:Atraccion)
RETURN r.nombre AS region, count(a) AS nAtracciones, collect(a.nombre)[0..3] AS ejemplos
ORDER BY nAtracciones DESC;

// 2.2 Sitios Patrimonio de la Humanidad (UNESCO) en Chile
MATCH (r:Region)-[:CONTIENE]->(c:Ciudad)-[:TIENE]->(a:Atraccion {unesco:true})
RETURN a.nombre AS sitio, c.nombre AS ciudad, r.nombre AS region;

// 2.3 ¿Cuántas atracciones hay por tipo?
MATCH (a:Atraccion)
RETURN a.tipo AS tipo, count(*) AS total
ORDER BY total DESC;

// 2.4 Ciudades que NO tienen ninguna ruta (aisladas)
MATCH (c:Ciudad)
WHERE NOT (c)-[:RUTA]-()
RETURN c.nombre AS ciudadSinRutas;


// --- NIVEL 3: caminos (lo estrella de los grafos) ----------

// 3.1 Camino más corto (en nº de tramos) de Arica a Punta Arenas
MATCH (o:Ciudad {id:'arica'}), (d:Ciudad {id:'punta-arenas'}),
      p = shortestPath((o)-[:RUTA*]-(d))
RETURN [c IN nodes(p) | c.nombre] AS recorrido, length(p) AS tramos;

// 3.2 Destinos alcanzables desde Santiago en a lo más 2 tramos
MATCH (o:Ciudad {id:'santiago'})-[:RUTA*1..2]-(d:Ciudad)
RETURN DISTINCT d.nombre AS alcanzable
ORDER BY alcanzable;

// 3.3 Ruta más BARATA de Santiago a Pisco Elqui (suma de costoUSD)
MATCH p = (a:Ciudad {id:'santiago'})-[:RUTA*]-(b:Ciudad {id:'pisco-elqui'})
RETURN [c IN nodes(p) | c.nombre] AS recorrido,
       reduce(t = 0.0, r IN relationships(p) | t + r.costoUSD) AS costoUSD
ORDER BY costoUSD ASC
LIMIT 1;

// 3.4 Ruta más RÁPIDA de Santiago a San Pedro de Atacama (suma de horas)
MATCH p = (a:Ciudad {id:'santiago'})-[:RUTA*]-(b:Ciudad {id:'san-pedro'})
RETURN [c IN nodes(p) | c.nombre] AS recorrido,
       reduce(t = 0.0, r IN relationships(p) | t + r.horas) AS horas
ORDER BY horas ASC
LIMIT 1;


// --- NIVEL 4: recomendación / consultas "de negocio" -------

// 4.1 "Quiero hacer trekking/naturaleza partiendo desde el sur":
//     atracciones de Naturaleza en regiones desde Los Lagos al sur
MATCH (r:Region)-[:CONTIENE]->(c:Ciudad)-[:TIENE]->(a:Atraccion {tipo:'Naturaleza'})
WHERE r.codigo IN ['LL','AY','MG']
RETURN r.nombre AS region, c.nombre AS ciudad, a.nombre AS atraccion;

// 4.2 Para cada región, su atracción "estrella" (la primera alfabéticamente)
MATCH (r:Region)-[:CONTIENE]->(:Ciudad)-[:TIENE]->(a:Atraccion)
WITH r, a ORDER BY a.nombre
RETURN r.nombre AS region, collect(a.nombre)[0] AS atraccionDestacada
ORDER BY region;

// 4.3 Ciudades "hub": las que tienen más rutas directas
MATCH (c:Ciudad)-[r:RUTA]-()
RETURN c.nombre AS ciudad, count(r) AS conexiones
ORDER BY conexiones DESC
LIMIT 5;
