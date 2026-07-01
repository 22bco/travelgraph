// ============================================================
// TravelGraph - Grafo turístico COMPLETO de Chile (Neo4j)
// ⚠️ DATASET DE VISUALIZACIÓN / PRÁCTICA — NO es el grafo del modelo formal.
//    Usa labels Region/Atraccion que NO están en las 10 clases del modelo
//    conceptual. El grafo del corte evaluado es grafos/grafo_seed.cypher.
//    Ver docs/03_justificacion_split.md (sección "Datasets de visualización").
// Versión "rica" para practicar Cypher y visualizar harta info.
// Estructura: (:Pais)-[:CONTIENE]->(:Region)-[:CONTIENE]->(:Ciudad)
//             (:Ciudad)-[:TIENE]->(:Atraccion)
//             (:Ciudad)-[:RUTA {medio,km,horas,costoUSD}]->(:Ciudad)
// Atracciones y geografía inspiradas en lugares reales de Chile (16 regiones);
// distancias/duraciones/costos de las rutas son estimados (datos de ejemplo).
// Cargar:  pegar en Neo4j Browser (http://localhost:7474)  o
//          docker exec -i travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /chile.cypher
// ============================================================

// 1) Limpieza total
MATCH (n) DETACH DELETE n;

// 2) Continente y País
MERGE (am:Continente {codigo:'AM', nombre:'América'})
MERGE (cl:Pais {codigo:'CL', nombre:'Chile', idioma:'Español', moneda:'CLP'})
MERGE (am)-[:CONTIENE]->(cl);

// 3) Regiones (16) con su capital
UNWIND [
  {codigo:'AP', nombre:'Arica y Parinacota',  capital:'Arica'},
  {codigo:'TA', nombre:'Tarapacá',            capital:'Iquique'},
  {codigo:'AN', nombre:'Antofagasta',         capital:'Antofagasta'},
  {codigo:'AT', nombre:'Atacama',             capital:'Copiapó'},
  {codigo:'CO', nombre:'Coquimbo',            capital:'La Serena'},
  {codigo:'VA', nombre:'Valparaíso',          capital:'Valparaíso'},
  {codigo:'RM', nombre:'Metropolitana',       capital:'Santiago'},
  {codigo:'OH', nombre:"O'Higgins",           capital:'Rancagua'},
  {codigo:'MA', nombre:'Maule',               capital:'Talca'},
  {codigo:'NB', nombre:'Ñuble',               capital:'Chillán'},
  {codigo:'BI', nombre:'Biobío',              capital:'Concepción'},
  {codigo:'AR', nombre:'La Araucanía',        capital:'Temuco'},
  {codigo:'LR', nombre:'Los Ríos',            capital:'Valdivia'},
  {codigo:'LL', nombre:'Los Lagos',           capital:'Puerto Montt'},
  {codigo:'AY', nombre:'Aysén',               capital:'Coyhaique'},
  {codigo:'MG', nombre:'Magallanes',          capital:'Punta Arenas'}
] AS r
MATCH (cl:Pais {codigo:'CL'})
MERGE (reg:Region {codigo:r.codigo})
  SET reg.nombre = r.nombre, reg.capital = r.capital
MERGE (cl)-[:CONTIENE]->(reg);

// 4) Ciudades (capitales + polos turísticos)
UNWIND [
  {id:'arica',          nombre:'Arica',                       region:'AP', lat:-18.48, lon:-70.31},
  {id:'putre',          nombre:'Putre',                       region:'AP', lat:-18.20, lon:-69.56},
  {id:'iquique',        nombre:'Iquique',                     region:'TA', lat:-20.21, lon:-70.15},
  {id:'antofagasta',    nombre:'Antofagasta',                 region:'AN', lat:-23.65, lon:-70.40},
  {id:'calama',         nombre:'Calama',                      region:'AN', lat:-22.46, lon:-68.93},
  {id:'san-pedro',      nombre:'San Pedro de Atacama',        region:'AN', lat:-22.91, lon:-68.20},
  {id:'copiapo',        nombre:'Copiapó',                     region:'AT', lat:-27.37, lon:-70.33},
  {id:'caldera',        nombre:'Caldera',                     region:'AT', lat:-27.07, lon:-70.82},
  {id:'la-serena',      nombre:'La Serena',                   region:'CO', lat:-29.90, lon:-71.25},
  {id:'vicuna',         nombre:'Vicuña',                      region:'CO', lat:-30.03, lon:-70.71},
  {id:'pisco-elqui',    nombre:'Pisco Elqui',                 region:'CO', lat:-30.12, lon:-70.49},
  {id:'valparaiso',     nombre:'Valparaíso',                  region:'VA', lat:-33.05, lon:-71.62},
  {id:'vina',           nombre:'Viña del Mar',                region:'VA', lat:-33.02, lon:-71.55},
  {id:'hanga-roa',      nombre:'Hanga Roa (Isla de Pascua)',  region:'VA', lat:-27.15, lon:-109.43},
  {id:'santiago',       nombre:'Santiago',                    region:'RM', lat:-33.45, lon:-70.66},
  {id:'san-jose-maipo', nombre:'San José de Maipo',           region:'RM', lat:-33.64, lon:-70.35},
  {id:'rancagua',       nombre:'Rancagua',                    region:'OH', lat:-34.17, lon:-70.74},
  {id:'pichilemu',      nombre:'Pichilemu',                   region:'OH', lat:-34.39, lon:-72.00},
  {id:'talca',          nombre:'Talca',                       region:'MA', lat:-35.43, lon:-71.67},
  {id:'constitucion',   nombre:'Constitución',                region:'MA', lat:-35.33, lon:-72.41},
  {id:'chillan',        nombre:'Chillán',                     region:'NB', lat:-36.61, lon:-72.10},
  {id:'concepcion',     nombre:'Concepción',                  region:'BI', lat:-36.83, lon:-73.05},
  {id:'temuco',         nombre:'Temuco',                      region:'AR', lat:-38.74, lon:-72.59},
  {id:'villarrica',     nombre:'Villarrica',                  region:'AR', lat:-39.28, lon:-72.23},
  {id:'pucon',          nombre:'Pucón',                       region:'AR', lat:-39.27, lon:-71.98},
  {id:'valdivia',       nombre:'Valdivia',                    region:'LR', lat:-39.81, lon:-73.25},
  {id:'puerto-montt',   nombre:'Puerto Montt',                region:'LL', lat:-41.47, lon:-72.94},
  {id:'puerto-varas',   nombre:'Puerto Varas',                region:'LL', lat:-41.32, lon:-72.99},
  {id:'castro',         nombre:'Castro (Chiloé)',             region:'LL', lat:-42.48, lon:-73.76},
  {id:'coyhaique',      nombre:'Coyhaique',                   region:'AY', lat:-45.57, lon:-72.07},
  {id:'rio-tranquilo',  nombre:'Puerto Río Tranquilo',        region:'AY', lat:-46.62, lon:-72.67},
  {id:'punta-arenas',   nombre:'Punta Arenas',                region:'MG', lat:-53.16, lon:-70.91},
  {id:'puerto-natales', nombre:'Puerto Natales',              region:'MG', lat:-51.73, lon:-72.51}
] AS c
MATCH (reg:Region {codigo:c.region})
MERGE (ci:Ciudad {id:c.id})
  SET ci.nombre = c.nombre, ci.lat = c.lat, ci.lon = c.lon
MERGE (reg)-[:CONTIENE]->(ci);

// 5) Atracciones turísticas (reales)
UNWIND [
  {id:'atr-lauca',          nombre:'Parque Nacional Lauca',            ciudad:'putre',        tipo:'Naturaleza',  unesco:false},
  {id:'atr-chungara',       nombre:'Lago Chungará',                    ciudad:'putre',        tipo:'Naturaleza',  unesco:false},
  {id:'atr-morro',          nombre:'Morro de Arica',                   ciudad:'arica',        tipo:'Histórico',   unesco:false},
  {id:'atr-chinchorro',     nombre:'Playa Chinchorro',                 ciudad:'arica',        tipo:'Playa',       unesco:false},
  {id:'atr-humberstone',    nombre:'Salitrera Humberstone',            ciudad:'iquique',      tipo:'Patrimonio',  unesco:true},
  {id:'atr-cavancha',       nombre:'Playa Cavancha',                   ciudad:'iquique',      tipo:'Playa',       unesco:false},
  {id:'atr-gigante',        nombre:'Gigante de Atacama',               ciudad:'iquique',      tipo:'Arqueológico',unesco:false},
  {id:'atr-portada',        nombre:'Monumento Natural La Portada',     ciudad:'antofagasta',  tipo:'Naturaleza',  unesco:false},
  {id:'atr-mano',           nombre:'Mano del Desierto',                ciudad:'antofagasta',  tipo:'Escultura',   unesco:false},
  {id:'atr-valle-luna',     nombre:'Valle de la Luna',                 ciudad:'san-pedro',    tipo:'Naturaleza',  unesco:false},
  {id:'atr-tatio',          nombre:'Géiseres del Tatio',               ciudad:'san-pedro',    tipo:'Naturaleza',  unesco:false},
  {id:'atr-chaxa',          nombre:'Laguna Chaxa (Salar de Atacama)',  ciudad:'san-pedro',    tipo:'Naturaleza',  unesco:false},
  {id:'atr-lagunas-alti',   nombre:'Lagunas Altiplánicas',             ciudad:'san-pedro',    tipo:'Naturaleza',  unesco:false},
  {id:'atr-alma',           nombre:'Observatorio ALMA',                ciudad:'san-pedro',    tipo:'Astronómico', unesco:false},
  {id:'atr-bahia-inglesa',  nombre:'Bahía Inglesa',                    ciudad:'caldera',      tipo:'Playa',       unesco:false},
  {id:'atr-tres-cruces',    nombre:'PN Nevado Tres Cruces',            ciudad:'copiapo',      tipo:'Naturaleza',  unesco:false},
  {id:'atr-laguna-verde',   nombre:'Laguna Verde',                     ciudad:'copiapo',      tipo:'Naturaleza',  unesco:false},
  {id:'atr-mamalluca',      nombre:'Observatorio Mamalluca',           ciudad:'vicuna',       tipo:'Astronómico', unesco:false},
  {id:'atr-valle-elqui',    nombre:'Valle del Elqui',                  ciudad:'pisco-elqui',  tipo:'Vino',        unesco:false},
  {id:'atr-fray-jorge',     nombre:'PN Bosque Fray Jorge',             ciudad:'la-serena',    tipo:'Naturaleza',  unesco:true},
  {id:'atr-faro-serena',    nombre:'Faro Monumental',                  ciudad:'la-serena',    tipo:'Histórico',   unesco:false},
  {id:'atr-cerros-valpo',   nombre:'Cerros de Valparaíso',             ciudad:'valparaiso',   tipo:'Patrimonio',  unesco:true},
  {id:'atr-reloj-flores',   nombre:'Reloj de Flores',                  ciudad:'vina',         tipo:'Urbano',      unesco:false},
  {id:'atr-tongariki',      nombre:'Ahu Tongariki',                    ciudad:'hanga-roa',    tipo:'Patrimonio',  unesco:true},
  {id:'atr-rano-raraku',    nombre:'Rano Raraku',                      ciudad:'hanga-roa',    tipo:'Patrimonio',  unesco:true},
  {id:'atr-san-cristobal',  nombre:'Cerro San Cristóbal',              ciudad:'santiago',     tipo:'Urbano',      unesco:false},
  {id:'atr-costanera',      nombre:'Sky Costanera',                    ciudad:'santiago',     tipo:'Urbano',      unesco:false},
  {id:'atr-plaza-armas',    nombre:'Plaza de Armas',                   ciudad:'santiago',     tipo:'Histórico',   unesco:false},
  {id:'atr-valle-nevado',   nombre:'Valle Nevado',                     ciudad:'santiago',     tipo:'Aventura',    unesco:false},
  {id:'atr-cajon-maipo',    nombre:'Cajón del Maipo (Embalse El Yeso)',ciudad:'san-jose-maipo',tipo:'Naturaleza', unesco:false},
  {id:'atr-sewell',         nombre:'Campamento minero Sewell',         ciudad:'rancagua',     tipo:'Patrimonio',  unesco:true},
  {id:'atr-cauquenes',      nombre:'Termas de Cauquenes',              ciudad:'rancagua',     tipo:'Bienestar',   unesco:false},
  {id:'atr-punta-lobos',    nombre:'Punta de Lobos',                   ciudad:'pichilemu',    tipo:'Aventura',    unesco:false},
  {id:'atr-altos-lircay',   nombre:'RN Altos de Lircay',               ciudad:'talca',        tipo:'Naturaleza',  unesco:false},
  {id:'atr-piedras-iglesia',nombre:'Piedras de la Iglesia',           ciudad:'constitucion', tipo:'Naturaleza',  unesco:false},
  {id:'atr-nevados-chillan',nombre:'Nevados de Chillán',              ciudad:'chillan',      tipo:'Aventura',    unesco:false},
  {id:'atr-salto-laja',     nombre:'Salto del Laja',                   ciudad:'concepcion',   tipo:'Naturaleza',  unesco:false},
  {id:'atr-conguillio',     nombre:'PN Conguillío',                    ciudad:'temuco',       tipo:'Naturaleza',  unesco:false},
  {id:'atr-villarrica-vol', nombre:'Volcán Villarrica',                ciudad:'pucon',        tipo:'Aventura',    unesco:false},
  {id:'atr-huerquehue',     nombre:'PN Huerquehue',                    ciudad:'pucon',        tipo:'Naturaleza',  unesco:false},
  {id:'atr-termas-geom',    nombre:'Termas Geométricas',               ciudad:'pucon',        tipo:'Bienestar',   unesco:false},
  {id:'atr-lago-villarrica',nombre:'Lago Villarrica',                  ciudad:'villarrica',   tipo:'Naturaleza',  unesco:false},
  {id:'atr-kunstmann',      nombre:'Cervecería Kunstmann',             ciudad:'valdivia',     tipo:'Gastronomía', unesco:false},
  {id:'atr-niebla',         nombre:'Fuertes de Niebla',                ciudad:'valdivia',     tipo:'Histórico',   unesco:false},
  {id:'atr-mercado-fluvial',nombre:'Mercado Fluvial',                  ciudad:'valdivia',     tipo:'Gastronomía', unesco:false},
  {id:'atr-osorno-vol',     nombre:'Volcán Osorno',                    ciudad:'puerto-varas', tipo:'Aventura',    unesco:false},
  {id:'atr-petrohue',       nombre:'Saltos del Petrohué',              ciudad:'puerto-varas', tipo:'Naturaleza',  unesco:false},
  {id:'atr-llanquihue',     nombre:'Lago Llanquihue',                  ciudad:'puerto-varas', tipo:'Naturaleza',  unesco:false},
  {id:'atr-iglesias-chiloe',nombre:'Iglesias de Chiloé',               ciudad:'castro',       tipo:'Patrimonio',  unesco:true},
  {id:'atr-palafitos',      nombre:'Palafitos de Castro',              ciudad:'castro',       tipo:'Cultural',    unesco:false},
  {id:'atr-marmol',         nombre:'Capillas de Mármol',               ciudad:'rio-tranquilo',tipo:'Naturaleza',  unesco:false},
  {id:'atr-queulat',        nombre:'PN Queulat (Ventisquero Colgante)',ciudad:'coyhaique',    tipo:'Naturaleza',  unesco:false},
  {id:'atr-torres-paine',   nombre:'PN Torres del Paine',              ciudad:'puerto-natales',tipo:'Naturaleza', unesco:false},
  {id:'atr-milodon',        nombre:'Cueva del Milodón',                ciudad:'puerto-natales',tipo:'Naturaleza', unesco:false},
  {id:'atr-magdalena',      nombre:'Pingüinera Isla Magdalena',        ciudad:'punta-arenas', tipo:'Naturaleza',  unesco:false},
  {id:'atr-estrecho',       nombre:'Estrecho de Magallanes',           ciudad:'punta-arenas', tipo:'Histórico',   unesco:false}
] AS a
MATCH (ci:Ciudad {id:a.ciudad})
MERGE (at:Atraccion {id:a.id})
  SET at.nombre = a.nombre, at.tipo = a.tipo, at.unesco = a.unesco
MERGE (ci)-[:TIENE]->(at);

// 6) Rutas entre ciudades (medio: Avión, Bus, Auto, Ferry)
UNWIND [
  // Vuelos con eje en Santiago
  {o:'santiago', d:'arica',        medio:'Avión', km:2050, horas:3.0, costo:150},
  {o:'santiago', d:'iquique',      medio:'Avión', km:1850, horas:2.8, costo:140},
  {o:'santiago', d:'calama',       medio:'Avión', km:1570, horas:2.0, costo:120},
  {o:'santiago', d:'antofagasta',  medio:'Avión', km:1360, horas:1.9, costo:110},
  {o:'santiago', d:'copiapo',      medio:'Avión', km:800,  horas:1.3, costo:90},
  {o:'santiago', d:'la-serena',    medio:'Avión', km:470,  horas:1.0, costo:70},
  {o:'santiago', d:'concepcion',   medio:'Avión', km:500,  horas:1.1, costo:70},
  {o:'santiago', d:'temuco',       medio:'Avión', km:670,  horas:1.4, costo:80},
  {o:'santiago', d:'valdivia',     medio:'Avión', km:850,  horas:1.6, costo:90},
  {o:'santiago', d:'puerto-montt', medio:'Avión', km:1020, horas:1.8, costo:100},
  {o:'santiago', d:'coyhaique',    medio:'Avión', km:1630, horas:2.3, costo:160},
  {o:'santiago', d:'punta-arenas', medio:'Avión', km:3030, horas:3.5, costo:180},
  {o:'santiago', d:'hanga-roa',    medio:'Avión', km:3760, horas:5.5, costo:450},
  // Tramos terrestres y regionales
  {o:'santiago', d:'valparaiso',     medio:'Bus',  km:120, horas:1.5, costo:10},
  {o:'valparaiso', d:'vina',         medio:'Bus',  km:9,   horas:0.3, costo:2},
  {o:'santiago', d:'rancagua',       medio:'Bus',  km:87,  horas:1.2, costo:8},
  {o:'santiago', d:'san-jose-maipo', medio:'Auto', km:50,  horas:1.0, costo:6},
  {o:'rancagua', d:'pichilemu',      medio:'Bus',  km:180, horas:2.8, costo:14},
  {o:'santiago', d:'talca',          medio:'Bus',  km:255, horas:3.0, costo:18},
  {o:'talca', d:'constitucion',      medio:'Bus',  km:110, horas:1.8, costo:10},
  {o:'santiago', d:'chillan',        medio:'Bus',  km:400, horas:4.5, costo:25},
  {o:'chillan', d:'concepcion',      medio:'Bus',  km:110, horas:1.5, costo:10},
  {o:'la-serena', d:'vicuna',        medio:'Bus',  km:65,  horas:1.0, costo:6},
  {o:'vicuna', d:'pisco-elqui',      medio:'Bus',  km:40,  horas:0.8, costo:5},
  {o:'antofagasta', d:'calama',      medio:'Bus',  km:215, horas:2.8, costo:16},
  {o:'calama', d:'san-pedro',        medio:'Bus',  km:100, horas:1.3, costo:12},
  {o:'copiapo', d:'caldera',         medio:'Bus',  km:75,  horas:1.0, costo:7},
  {o:'arica', d:'putre',             medio:'Bus',  km:150, horas:2.5, costo:12},
  {o:'temuco', d:'villarrica',       medio:'Bus',  km:87,  horas:1.3, costo:8},
  {o:'villarrica', d:'pucon',        medio:'Bus',  km:26,  horas:0.5, costo:4},
  {o:'temuco', d:'valdivia',         medio:'Bus',  km:160, horas:2.2, costo:14},
  {o:'puerto-montt', d:'puerto-varas',medio:'Bus', km:20,  horas:0.4, costo:3},
  {o:'puerto-montt', d:'castro',     medio:'Bus',  km:180, horas:3.5, costo:18},
  {o:'puerto-montt', d:'coyhaique',  medio:'Ferry',km:0,   horas:24,  costo:90},
  {o:'coyhaique', d:'rio-tranquilo', medio:'Auto', km:220, horas:3.5, costo:25},
  {o:'punta-arenas', d:'puerto-natales',medio:'Bus',km:250,horas:3.0, costo:20}
] AS ru
MATCH (o:Ciudad {id:ru.o}), (d:Ciudad {id:ru.d})
MERGE (o)-[r:RUTA {medio:ru.medio}]->(d)
  SET r.km = ru.km, r.horas = ru.horas, r.costoUSD = ru.costo;

// 7) Resumen
MATCH (n)
RETURN labels(n)[0] AS tipo, count(*) AS cantidad
ORDER BY cantidad DESC;
