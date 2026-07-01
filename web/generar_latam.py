#!/usr/bin/env python3
"""Genera el grafo de capitales de LATAM:
   - grafos/latam_capitales.cypher  (para Neo4j)
   - web/data.js                    (para el mapa/grafo web)
Lista de países: dataset mledoze/countries. Coordenadas de capitales: precisas.
Rutas (vuelos) generadas por cercanía (haversine) + hubs, garantizando conexión.
"""
import json, math, os

BASE = os.path.dirname(os.path.abspath(__file__))
PROY = os.path.dirname(BASE)

# código, país, capital, lat, lon, zona
CAPITALES = [
    ('MX', 'México',              'Ciudad de México',        19.43,  -99.13, 'Norteamérica'),
    ('GT', 'Guatemala',           'Ciudad de Guatemala',     14.63,  -90.51, 'Centroamérica'),
    ('SV', 'El Salvador',         'San Salvador',            13.69,  -89.22, 'Centroamérica'),
    ('HN', 'Honduras',            'Tegucigalpa',             14.07,  -87.19, 'Centroamérica'),
    ('NI', 'Nicaragua',           'Managua',                 12.11,  -86.24, 'Centroamérica'),
    ('CR', 'Costa Rica',          'San José',                 9.93,  -84.08, 'Centroamérica'),
    ('PA', 'Panamá',              'Ciudad de Panamá',         8.98,  -79.52, 'Centroamérica'),
    ('CU', 'Cuba',                'La Habana',               23.11,  -82.37, 'Caribe'),
    ('DO', 'República Dominicana','Santo Domingo',           18.49,  -69.93, 'Caribe'),
    ('PR', 'Puerto Rico',         'San Juan',                18.47,  -66.11, 'Caribe'),
    ('CO', 'Colombia',            'Bogotá',                   4.71,  -74.07, 'Sudamérica'),
    ('VE', 'Venezuela',           'Caracas',                 10.48,  -66.90, 'Sudamérica'),
    ('EC', 'Ecuador',             'Quito',                   -0.18,  -78.47, 'Sudamérica'),
    ('PE', 'Perú',                'Lima',                   -12.05,  -77.04, 'Sudamérica'),
    ('BO', 'Bolivia',             'La Paz',                 -16.50,  -68.15, 'Sudamérica'),
    ('CL', 'Chile',               'Santiago',               -33.45,  -70.66, 'Sudamérica'),
    ('AR', 'Argentina',           'Buenos Aires',           -34.61,  -58.38, 'Sudamérica'),
    ('PY', 'Paraguay',            'Asunción',               -25.28,  -57.63, 'Sudamérica'),
    ('UY', 'Uruguay',             'Montevideo',             -34.90,  -56.16, 'Sudamérica'),
    ('BR', 'Brasil',              'Brasília',               -15.79,  -47.88, 'Sudamérica'),
]

def haversine(a, b):
    R = 6371.0
    la1, lo1, la2, lo2 = map(math.radians, [a[0], a[1], b[0], b[1]])
    h = math.sin((la2-la1)/2)**2 + math.cos(la1)*math.cos(la2)*math.sin((lo2-lo1)/2)**2
    return 2*R*math.asin(math.sqrt(h))

coord = {c[0]: (c[3], c[4]) for c in CAPITALES}
HUBS = {'MX', 'CO', 'PE', 'CL', 'BR', 'PA'}

# --- Generar rutas: cada capital -> 3 más cercanas; hubs -> 6 más cercanas ---
edges = {}  # (min,max) -> dist
def add_edge(o, d):
    if o == d: return
    key = tuple(sorted([o, d]))
    edges[key] = haversine(coord[o], coord[d])

for o in coord:
    vecinos = sorted((d for d in coord if d != o), key=lambda d: haversine(coord[o], coord[d]))
    k = 6 if o in HUBS else 3
    for d in vecinos[:k]:
        add_edge(o, d)

# --- Asegurar grafo conexo (unir componentes por par más cercano) ---
def componentes():
    adj = {n: set() for n in coord}
    for (a, b) in edges: adj[a].add(b); adj[b].add(a)
    vistos, comps = set(), []
    for n in coord:
        if n in vistos: continue
        pila, comp = [n], []
        while pila:
            x = pila.pop()
            if x in vistos: continue
            vistos.add(x); comp.append(x); pila.extend(adj[x]-vistos)
        comps.append(comp)
    return comps

while True:
    comps = componentes()
    if len(comps) <= 1: break
    # unir las dos primeras componentes por el par más cercano
    c0, c1 = comps[0], comps[1]
    mejor = min(((a, b) for a in c0 for b in c1), key=lambda p: haversine(coord[p[0]], coord[p[1]]))
    add_edge(*mejor)

rutas = []
for (o, d), dist in sorted(edges.items()):
    rutas.append({
        'origen': o, 'destino': d, 'medio': 'Avión',
        'km': round(dist), 'horas': round(dist/750 + 1, 1), 'costo': round(dist*0.08 + 40),
    })

# --- Escribir Cypher ---
def cy(s): return s.replace("'", "\\'")
lineas = [
    "// ============================================================",
    "// TravelGraph - Capitales de LATAM (Neo4j)",
    "// Países: dataset mledoze/countries. Rutas: vuelos por cercanía + hubs.",
    "// Cargar: docker exec -i travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /latam.cypher",
    "// ============================================================",
    "",
    "MATCH (n) DETACH DELETE n;",
    "",
    "MERGE (am:Continente {codigo:'LATAM', nombre:'Latinoamérica'});",
    "",
    "// Países + capitales",
    "UNWIND [",
]
filas = []
for code, pais, cap, lat, lon, zona in CAPITALES:
    filas.append(f"  {{code:'{code}', pais:'{cy(pais)}', cap:'{cy(cap)}', lat:{lat}, lon:{lon}, zona:'{zona}'}}")
lineas.append(",\n".join(filas))
lineas += [
    "] AS x",
    "MATCH (am:Continente {codigo:'LATAM'})",
    "MERGE (p:Pais {codigo:x.code}) SET p.nombre = x.pais, p.zona = x.zona",
    "MERGE (am)-[:CONTIENE]->(p)",
    "MERGE (c:Ciudad {id:x.code}) SET c.nombre = x.cap, c.lat = x.lat, c.lon = x.lon, c.esCapital = true",
    "MERGE (p)-[:CONTIENE]->(c);",
    "",
    "// Vuelos entre capitales",
    "UNWIND [",
]
filas = [f"  {{o:'{r['origen']}', d:'{r['destino']}', km:{r['km']}, horas:{r['horas']}, costo:{r['costo']}}}" for r in rutas]
lineas.append(",\n".join(filas))
lineas += [
    "] AS v",
    "MATCH (o:Ciudad {id:v.o}), (d:Ciudad {id:v.d})",
    "MERGE (o)-[r:RUTA {medio:'Avión'}]->(d) SET r.km = v.km, r.horas = v.horas, r.costoUSD = v.costo;",
    "",
    "MATCH (n) RETURN labels(n)[0] AS tipo, count(*) AS cantidad ORDER BY cantidad DESC;",
    "",
]
os.makedirs(os.path.join(PROY, 'grafos'), exist_ok=True)
with open(os.path.join(PROY, 'grafos', 'latam_capitales.cypher'), 'w', encoding='utf-8') as f:
    f.write("\n".join(lineas))

# --- Escribir data.js (esquema genérico para la web) ---
ciudades = [{
    'id': code, 'nombre': cap, 'lat': lat, 'lon': lon,
    'paisCodigo': code, 'paisNombre': pais, 'zona': zona, 'atracciones': [],
} for code, pais, cap, lat, lon, zona in CAPITALES]

data = {
    'raiz': {'label': 'Latinoamérica'},
    'ciudades': ciudades,
    'rutas': rutas,
    'stats': {'paises': len(CAPITALES), 'ciudades': len(CAPITALES),
              'atracciones': 0, 'unesco': 0, 'rutas': len(rutas)},
}
with open(os.path.join(BASE, 'data.js'), 'w', encoding='utf-8') as f:
    f.write('// Generado por generar_latam.py — capitales de LATAM\n')
    f.write('const DATA = ')
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write(';\n')

print(f"OK: {len(CAPITALES)} capitales, {len(rutas)} vuelos.")
print("Componentes conexas:", len(componentes()))
