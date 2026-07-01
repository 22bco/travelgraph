// ============================================================
// TravelGraph - Capitales de LATAM (Neo4j)
// Países: dataset mledoze/countries. Rutas: vuelos por cercanía + hubs.
// Cargar: docker exec -i travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /latam.cypher
// ============================================================

MATCH (n) DETACH DELETE n;

MERGE (am:Continente {codigo:'LATAM', nombre:'Latinoamérica'});

// Países + capitales
UNWIND [
  {code:'MX', pais:'México', cap:'Ciudad de México', lat:19.43, lon:-99.13, zona:'Norteamérica'},
  {code:'GT', pais:'Guatemala', cap:'Ciudad de Guatemala', lat:14.63, lon:-90.51, zona:'Centroamérica'},
  {code:'SV', pais:'El Salvador', cap:'San Salvador', lat:13.69, lon:-89.22, zona:'Centroamérica'},
  {code:'HN', pais:'Honduras', cap:'Tegucigalpa', lat:14.07, lon:-87.19, zona:'Centroamérica'},
  {code:'NI', pais:'Nicaragua', cap:'Managua', lat:12.11, lon:-86.24, zona:'Centroamérica'},
  {code:'CR', pais:'Costa Rica', cap:'San José', lat:9.93, lon:-84.08, zona:'Centroamérica'},
  {code:'PA', pais:'Panamá', cap:'Ciudad de Panamá', lat:8.98, lon:-79.52, zona:'Centroamérica'},
  {code:'CU', pais:'Cuba', cap:'La Habana', lat:23.11, lon:-82.37, zona:'Caribe'},
  {code:'DO', pais:'República Dominicana', cap:'Santo Domingo', lat:18.49, lon:-69.93, zona:'Caribe'},
  {code:'PR', pais:'Puerto Rico', cap:'San Juan', lat:18.47, lon:-66.11, zona:'Caribe'},
  {code:'CO', pais:'Colombia', cap:'Bogotá', lat:4.71, lon:-74.07, zona:'Sudamérica'},
  {code:'VE', pais:'Venezuela', cap:'Caracas', lat:10.48, lon:-66.9, zona:'Sudamérica'},
  {code:'EC', pais:'Ecuador', cap:'Quito', lat:-0.18, lon:-78.47, zona:'Sudamérica'},
  {code:'PE', pais:'Perú', cap:'Lima', lat:-12.05, lon:-77.04, zona:'Sudamérica'},
  {code:'BO', pais:'Bolivia', cap:'La Paz', lat:-16.5, lon:-68.15, zona:'Sudamérica'},
  {code:'CL', pais:'Chile', cap:'Santiago', lat:-33.45, lon:-70.66, zona:'Sudamérica'},
  {code:'AR', pais:'Argentina', cap:'Buenos Aires', lat:-34.61, lon:-58.38, zona:'Sudamérica'},
  {code:'PY', pais:'Paraguay', cap:'Asunción', lat:-25.28, lon:-57.63, zona:'Sudamérica'},
  {code:'UY', pais:'Uruguay', cap:'Montevideo', lat:-34.9, lon:-56.16, zona:'Sudamérica'},
  {code:'BR', pais:'Brasil', cap:'Brasília', lat:-15.79, lon:-47.88, zona:'Sudamérica'}
] AS x
MATCH (am:Continente {codigo:'LATAM'})
MERGE (p:Pais {codigo:x.code}) SET p.nombre = x.pais, p.zona = x.zona
MERGE (am)-[:CONTIENE]->(p)
MERGE (c:Ciudad {id:x.code}) SET c.nombre = x.cap, c.lat = x.lat, c.lon = x.lon, c.esCapital = true
MERGE (p)-[:CONTIENE]->(c);

// Vuelos entre capitales
UNWIND [
  {o:'AR', d:'BR', km:2341, horas:4.1, costo:227},
  {o:'AR', d:'CL', km:1138, horas:2.5, costo:131},
  {o:'AR', d:'PY', km:1040, horas:2.4, costo:123},
  {o:'AR', d:'UY', km:205, horas:1.3, costo:56},
  {o:'BO', d:'BR', km:2166, horas:3.9, costo:213},
  {o:'BO', d:'CL', km:1901, horas:3.5, costo:192},
  {o:'BO', d:'PE', km:1078, horas:2.4, costo:126},
  {o:'BO', d:'PY', km:1464, horas:3.0, costo:157},
  {o:'BR', d:'CL', km:3013, horas:5.0, costo:281},
  {o:'BR', d:'PE', km:3172, horas:5.2, costo:294},
  {o:'BR', d:'PY', km:1463, horas:3.0, costo:157},
  {o:'BR', d:'UY', km:2280, horas:4.0, costo:222},
  {o:'CL', d:'PE', km:2466, horas:4.3, costo:237},
  {o:'CL', d:'PY', km:1553, horas:3.1, costo:164},
  {o:'CL', d:'UY', km:1342, horas:2.8, costo:147},
  {o:'CO', d:'CR', km:1247, horas:2.7, costo:140},
  {o:'CO', d:'DO', km:1597, horas:3.1, costo:168},
  {o:'CO', d:'EC', km:731, horas:2.0, costo:98},
  {o:'CO', d:'NI', km:1570, horas:3.1, costo:166},
  {o:'CO', d:'PA', km:766, horas:2.0, costo:101},
  {o:'CO', d:'PE', km:1892, horas:3.5, costo:191},
  {o:'CO', d:'PR', km:1757, horas:3.3, costo:181},
  {o:'CO', d:'VE', km:1018, horas:2.4, costo:121},
  {o:'CR', d:'EC', km:1284, horas:2.7, costo:143},
  {o:'CR', d:'HN', km:571, horas:1.8, costo:86},
  {o:'CR', d:'MX', km:1931, horas:3.6, costo:194},
  {o:'CR', d:'NI', km:338, horas:1.5, costo:67},
  {o:'CR', d:'PA', km:511, horas:1.7, costo:81},
  {o:'CU', d:'DO', km:1391, horas:2.9, costo:151},
  {o:'CU', d:'GT', km:1273, horas:2.7, costo:142},
  {o:'CU', d:'HN', km:1126, horas:2.5, costo:130},
  {o:'CU', d:'MX', km:1783, horas:3.4, costo:183},
  {o:'CU', d:'SV', km:1272, horas:2.7, costo:142},
  {o:'DO', d:'PR', km:403, horas:1.5, costo:72},
  {o:'DO', d:'VE', km:948, horas:2.3, costo:116},
  {o:'EC', d:'PA', km:1025, horas:2.4, costo:122},
  {o:'EC', d:'PE', km:1329, horas:2.8, costo:146},
  {o:'GT', d:'HN', km:363, horas:1.5, costo:69},
  {o:'GT', d:'MX', km:1060, horas:2.4, costo:125},
  {o:'GT', d:'NI', km:540, horas:1.7, costo:83},
  {o:'GT', d:'SV', km:174, horas:1.2, costo:54},
  {o:'HN', d:'MX', km:1403, horas:2.9, costo:152},
  {o:'HN', d:'NI', km:241, horas:1.3, costo:59},
  {o:'HN', d:'PA', km:1009, horas:2.3, costo:121},
  {o:'HN', d:'SV', km:223, horas:1.3, costo:58},
  {o:'MX', d:'NI', km:1600, horas:3.1, costo:168},
  {o:'MX', d:'SV', km:1234, horas:2.6, costo:139},
  {o:'NI', d:'PA', km:813, horas:2.1, costo:105},
  {o:'NI', d:'SV', km:368, horas:1.5, costo:69},
  {o:'PA', d:'PE', km:2354, horas:4.1, costo:228},
  {o:'PA', d:'SV', km:1180, horas:2.6, costo:134},
  {o:'PE', d:'PY', km:2513, horas:4.4, costo:241},
  {o:'PR', d:'VE', km:893, horas:2.2, costo:111},
  {o:'PY', d:'UY', km:1079, horas:2.4, costo:126}
] AS v
MATCH (o:Ciudad {id:v.o}), (d:Ciudad {id:v.d})
MERGE (o)-[r:RUTA {medio:'Avión'}]->(d) SET r.km = v.km, r.horas = v.horas, r.costoUSD = v.costo;

MATCH (n) RETURN labels(n)[0] AS tipo, count(*) AS cantidad ORDER BY cantidad DESC;
