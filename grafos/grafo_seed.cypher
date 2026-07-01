// ============================================================
// h) TravelGraph - Grafo del MODELO FORMAL (Neo4j / Cypher)
// Este ES el grafo que corresponde al corte conceptual evaluado:
//   clases Continente, Pais, Ciudad y la relación Ruta.
//   (LugarTuristico vive en Mongo, NO aquí — ver docs/03_justificacion_split.md)
// Nodos: Continente, Pais, Ciudad   Relaciones: CONTIENE, RUTA
// Idempotente: usa MERGE + constraints, se puede correr varias veces sin duplicar.
// Cargar con cypher-shell -f, o pegar por bloques en el Neo4j Browser.
// ============================================================

// 0) Constraints de unicidad (Neo4j 5) — garantizan que MERGE no duplique
CREATE CONSTRAINT continente_codigo IF NOT EXISTS FOR (c:Continente) REQUIRE c.codigo IS UNIQUE;
CREATE CONSTRAINT pais_codigo       IF NOT EXISTS FOR (p:Pais)       REQUIRE p.codigo IS UNIQUE;
CREATE CONSTRAINT ciudad_id         IF NOT EXISTS FOR (c:Ciudad)     REQUIRE c.id     IS UNIQUE;

// 1) (Opcional) limpieza total antes de recargar. Comentar si solo se quiere actualizar.
MATCH (n) DETACH DELETE n;

// 2) Continente
MERGE (am:Continente {codigo:'AM'}) SET am.nombre = 'América';

// 3) Países (CONTIENE desde el continente)
UNWIND [
  {codigo:'CL', nombre:'Chile',     idioma:'Español',   moneda:'CLP'},
  {codigo:'PE', nombre:'Perú',      idioma:'Español',   moneda:'PEN'},
  {codigo:'BR', nombre:'Brasil',    idioma:'Portugués', moneda:'BRL'},
  {codigo:'AR', nombre:'Argentina', idioma:'Español',   moneda:'ARS'}
] AS p
MATCH (am:Continente {codigo:'AM'})
MERGE (pais:Pais {codigo:p.codigo})
  SET pais.nombre = p.nombre, pais.idioma = p.idioma, pais.moneda = p.moneda
MERGE (am)-[:CONTIENE]->(pais);

// 4) Ciudades (CONTIENE desde su país). Los id calzan con ciudadId de Mongo.
UNWIND [
  {id:'stgo',           nombre:'Santiago',       lat:-33.45, lon:-70.66, pais:'CL'},
  {id:'valpo',          nombre:'Valparaíso',     lat:-33.05, lon:-71.62, pais:'CL'},
  {id:'puerto-natales', nombre:'Puerto Natales', lat:-51.73, lon:-72.51, pais:'CL'},
  {id:'cusco',          nombre:'Cusco',          lat:-13.53, lon:-71.97, pais:'PE'},
  {id:'lima',           nombre:'Lima',           lat:-12.05, lon:-77.04, pais:'PE'},
  {id:'rio',            nombre:'Río de Janeiro', lat:-22.91, lon:-43.17, pais:'BR'},
  {id:'bsas',           nombre:'Buenos Aires',   lat:-34.60, lon:-58.38, pais:'AR'}
] AS c
MATCH (pais:Pais {codigo:c.pais})
MERGE (ci:Ciudad {id:c.id})
  SET ci.nombre = c.nombre, ci.lat = c.lat, ci.lon = c.lon
MERGE (pais)-[:CONTIENE]->(ci);

// 5) RUTA entre ciudades (medioId referencia a MedioTransporte en SQL: 1=Avión, 2=Bus, 3=Tren)
UNWIND [
  {o:'stgo', d:'valpo',          medioId:2, km:120,  horas:1.5, costo:10},
  {o:'stgo', d:'lima',           medioId:1, km:2460, horas:3.7, costo:180},
  {o:'lima', d:'cusco',          medioId:1, km:590,  horas:1.4, costo:90},
  {o:'stgo', d:'bsas',           medioId:1, km:1140, horas:2.2, costo:120},
  {o:'bsas', d:'rio',            medioId:1, km:1970, horas:2.8, costo:160},
  {o:'stgo', d:'puerto-natales', medioId:1, km:2420, horas:3.5, costo:150}
] AS r
MATCH (a:Ciudad {id:r.o}), (b:Ciudad {id:r.d})
MERGE (a)-[ru:RUTA {medioId:r.medioId}]->(b)
  SET ru.distanciaKm = r.km, ru.duracionHoras = r.horas, ru.costoUSD = r.costo;

RETURN 'Grafo creado' AS estado;
