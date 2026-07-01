#!/usr/bin/env python3
"""Genera el grafo COMBINADO: Chile en detalle + resto de LATAM como capitales.
   - grafos/latam_combinado.cypher  (Neo4j)
   - web/data.js                    (mapa/grafo web)
Chile (regiones, ciudades, atracciones, rutas internas) se lee de los CSV
exportados; las otras 19 capitales y los vuelos entre capitales se generan aquí.
"""
import csv, json, math, os

BASE = os.path.dirname(os.path.abspath(__file__))
PROY = os.path.dirname(BASE)

def leer(n):
    with open(os.path.join(BASE, n), newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f, skipinitialspace=True))

ZONA_CL = {'AP':'Norte','TA':'Norte','AN':'Norte','AT':'Norte','CO':'Norte',
           'VA':'Centro','RM':'Centro','OH':'Centro','MA':'Centro',
           'NB':'Sur','BI':'Sur','AR':'Sur','LR':'Sur','LL':'Sur','AY':'Austral','MG':'Austral'}

# 20 países LATAM (code, país, capital, lat, lon, zona). Chile incluido para el país.
CAP = [
    ('MX','México','Ciudad de México',19.43,-99.13,'Norteamérica'),
    ('GT','Guatemala','Ciudad de Guatemala',14.63,-90.51,'Centroamérica'),
    ('SV','El Salvador','San Salvador',13.69,-89.22,'Centroamérica'),
    ('HN','Honduras','Tegucigalpa',14.07,-87.19,'Centroamérica'),
    ('NI','Nicaragua','Managua',12.11,-86.24,'Centroamérica'),
    ('CR','Costa Rica','San José',9.93,-84.08,'Centroamérica'),
    ('PA','Panamá','Ciudad de Panamá',8.98,-79.52,'Centroamérica'),
    ('CU','Cuba','La Habana',23.11,-82.37,'Caribe'),
    ('DO','República Dominicana','Santo Domingo',18.49,-69.93,'Caribe'),
    ('PR','Puerto Rico','San Juan',18.47,-66.11,'Caribe'),
    ('CO','Colombia','Bogotá',4.71,-74.07,'Sudamérica'),
    ('VE','Venezuela','Caracas',10.48,-66.90,'Sudamérica'),
    ('EC','Ecuador','Quito',-0.18,-78.47,'Sudamérica'),
    ('PE','Perú','Lima',-12.05,-77.04,'Sudamérica'),
    ('BO','Bolivia','La Paz',-16.50,-68.15,'Sudamérica'),
    ('CL','Chile','Santiago',-33.45,-70.66,'Sudamérica'),
    ('AR','Argentina','Buenos Aires',-34.61,-58.38,'Sudamérica'),
    ('PY','Paraguay','Asunción',-25.28,-57.63,'Sudamérica'),
    ('UY','Uruguay','Montevideo',-34.90,-56.16,'Sudamérica'),
    ('BR','Brasil','Brasília',-15.79,-47.88,'Sudamérica'),
]

# --- Chile desde CSV ---
cl_ciudades = leer('ciudades.csv')
cl_atr = leer('atracciones.csv')
cl_rutas = leer('rutas.csv')
# Sitios UNESCO del resto de LATAM (Wikidata), si existe el archivo
try:
    unesco = json.load(open(os.path.join(BASE, 'unesco_latam.json'), encoding='utf-8'))
except FileNotFoundError:
    unesco = []
atr_por_ciudad = {}
for a in cl_atr:
    atr_por_ciudad.setdefault(a['ciudad'], []).append(
        {'nombre': a['nombre'], 'tipo': a['tipo'], 'unesco': a['unesco'].strip().lower()=='true'})
# regiones distintas
regiones = {}
for c in cl_ciudades:
    regiones[c['region']] = {'codigo': c['region'], 'nombre': c['regionNombre'], 'capital': c['capital']}

# --- Red de vuelos entre capitales (Chile = 'santiago') ---
def hav(a, b):
    R=6371.0; la1,lo1,la2,lo2=map(math.radians,[a[0],a[1],b[0],b[1]])
    h=math.sin((la2-la1)/2)**2+math.cos(la1)*math.cos(la2)*math.sin((lo2-lo1)/2)**2
    return 2*R*math.asin(math.sqrt(h))

# nodo de capital: para CL usamos 'santiago'
def cap_node(code): return 'santiago' if code=='CL' else code
pt = {}
for code,_,_,lat,lon,_ in CAP: pt[cap_node(code)] = (lat, lon)
HUBS = {'MX','CO','PE','BR','PA'}; HUBS = {cap_node(c) for c in HUBS} | {'santiago'}

edges = {}
def add(o,d):
    if o==d: return
    edges[tuple(sorted([o,d]))] = hav(pt[o], pt[d])
for o in pt:
    vec = sorted((d for d in pt if d!=o), key=lambda d: hav(pt[o],pt[d]))
    for d in vec[:(6 if o in HUBS else 3)]: add(o,d)
def comps():
    adj={n:set() for n in pt}
    for a,b in edges: adj[a].add(b); adj[b].add(a)
    seen=set(); cs=[]
    for n in pt:
        if n in seen: continue
        st=[n]; c=[]
        while st:
            x=st.pop()
            if x in seen: continue
            seen.add(x); c.append(x); st+=list(adj[x]-seen)
        cs.append(c)
    return cs
while len(comps())>1:
    c0,c1=comps()[0],comps()[1]
    add(*min(((a,b) for a in c0 for b in c1), key=lambda p: hav(pt[p[0]],pt[p[1]])))
vuelos = [{'o':o,'d':d,'km':round(dist),'horas':round(dist/750+1,1),'costo':round(dist*0.08+40)}
          for (o,d),dist in sorted(edges.items())]

# ===================== CYPHER =====================
def q(s): return s.replace("'", "\\'")
L = ["// TravelGraph - LATAM combinado (Chile en detalle + capitales del resto)",
     "// ⚠️ DATASET DE VISUALIZACIÓN / PRÁCTICA — NO es el grafo del modelo formal.",
     "//    Usa labels Region/Atraccion que NO están en las 10 clases del modelo.",
     "//    El grafo del corte evaluado es grafos/grafo_seed.cypher (ver docs/03).",
     "// Cargar: docker exec -i travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /comb.cypher", "",
     "MATCH (n) DETACH DELETE n;", "",
     "MERGE (am:Continente {codigo:'LATAM', nombre:'Latinoamérica'});", "",
     "// Países (20)", "UNWIND ["]
L.append(",\n".join(f"  {{code:'{c[0]}', nombre:'{q(c[1])}', zona:'{c[5]}'}}" for c in CAP))
L += ["] AS x", "MATCH (am:Continente {codigo:'LATAM'})",
      "MERGE (p:Pais {codigo:x.code}) SET p.nombre=x.nombre, p.zona=x.zona",
      "MERGE (am)-[:CONTIENE]->(p);", "",
      "// --- CHILE EN DETALLE ---", "// Regiones", "UNWIND ["]
L.append(",\n".join(f"  {{codigo:'{r['codigo']}', nombre:'{q(r['nombre'])}', capital:'{q(r['capital'])}'}}" for r in regiones.values()))
L += ["] AS r", "MATCH (cl:Pais {codigo:'CL'})",
      "MERGE (reg:Region {codigo:r.codigo}) SET reg.nombre=r.nombre, reg.capital=r.capital",
      "MERGE (cl)-[:CONTIENE]->(reg);", "", "// Ciudades de Chile", "UNWIND ["]
L.append(",\n".join(f"  {{id:'{c['id']}', nombre:'{q(c['nombre'])}', lat:{float(c['lat'])}, lon:{float(c['lon'])}, region:'{c['region']}'}}" for c in cl_ciudades))
L += ["] AS c", "MATCH (reg:Region {codigo:c.region})",
      "MERGE (ci:Ciudad {id:c.id}) SET ci.nombre=c.nombre, ci.lat=c.lat, ci.lon=c.lon",
      "MERGE (reg)-[:CONTIENE]->(ci);", "", "// Atracciones de Chile", "UNWIND ["]
L.append(",\n".join(f"  {{ciudad:'{a['ciudad']}', nombre:'{q(a['nombre'])}', tipo:'{q(a['tipo'])}', unesco:{a['unesco'].strip().lower()}}}" for a in cl_atr))
L += ["] AS a", "MATCH (ci:Ciudad {id:a.ciudad})",
      "MERGE (at:Atraccion {id:a.ciudad+'-'+a.nombre}) SET at.nombre=a.nombre, at.tipo=a.tipo, at.unesco=a.unesco",
      "MERGE (ci)-[:TIENE]->(at);", "", "// Rutas internas de Chile", "UNWIND ["]
L.append(",\n".join(f"  {{o:'{r['origen']}', d:'{r['destino']}', medio:'{q(r['medio'])}', km:{float(r['km'])}, horas:{float(r['horas'])}, costo:{float(r['costo'])}}}" for r in cl_rutas))
L += ["] AS v", "MATCH (o:Ciudad {id:v.o}),(d:Ciudad {id:v.d})",
      "MERGE (o)-[r:RUTA {medio:v.medio}]->(d) SET r.km=v.km, r.horas=v.horas, r.costoUSD=v.costo;", "",
      "// --- CAPITALES DEL RESTO DE LATAM (19) ---", "UNWIND ["]
otras = [c for c in CAP if c[0]!='CL']
L.append(",\n".join(f"  {{code:'{c[0]}', cap:'{q(c[2])}', lat:{c[3]}, lon:{c[4]}}}" for c in otras))
L += ["] AS x", "MATCH (p:Pais {codigo:x.code})",
      "MERGE (c:Ciudad {id:x.code}) SET c.nombre=x.cap, c.lat=x.lat, c.lon=x.lon, c.esCapital=true",
      "MERGE (p)-[:CONTIENE]->(c);", "", "// Vuelos entre capitales", "UNWIND ["]
L.append(",\n".join(f"  {{o:'{v['o']}', d:'{v['d']}', km:{v['km']}, horas:{v['horas']}, costo:{v['costo']}}}" for v in vuelos))
L += ["] AS v", "MATCH (o:Ciudad {id:v.o}),(d:Ciudad {id:v.d})",
      "MERGE (o)-[r:RUTA {medio:'Avión'}]->(d) SET r.km=v.km, r.horas=v.horas, r.costoUSD=v.costo;", ""]
if unesco:
    L += ["// --- SITIOS UNESCO del resto de LATAM (ligados a su país) ---", "UNWIND ["]
    L.append(",\n".join(
        f"  {{uid:'whc-{u['paisCodigo']}-{i}', nombre:'{q(u['nombre'])}', pais:'{u['paisCodigo']}', tipo:'{u.get('tipo','Cultural')}', lat:{u['lat']}, lon:{u['lon']}}}"
        for i, u in enumerate(unesco)))
    L += ["] AS u", "MATCH (p:Pais {codigo:u.pais})",
          "MERGE (a:Atraccion {id:u.uid}) SET a.nombre=u.nombre, a.tipo=u.tipo, a.unesco=true, a.lat=u.lat, a.lon=u.lon",
          "MERGE (p)-[:TIENE]->(a);", ""]
L += ["MATCH (n) RETURN labels(n)[0] AS tipo, count(*) AS n ORDER BY n DESC;", ""]
os.makedirs(os.path.join(PROY,'grafos'), exist_ok=True)
with open(os.path.join(PROY,'grafos','latam_combinado.cypher'),'w',encoding='utf-8') as f:
    f.write("\n".join(L))

# ===================== DATA.JS (web) =====================
ciudades = []
for c in cl_ciudades:
    ciudades.append({'id':c['id'],'nombre':c['nombre'],'lat':float(c['lat']),'lon':float(c['lon']),
                     'paisCodigo':'CL','paisNombre':'Chile','zona':ZONA_CL.get(c['region'],'Otra'),
                     'atracciones':atr_por_ciudad.get(c['id'],[])})
for code,pais,cap,lat,lon,zona in otras:
    ciudades.append({'id':code,'nombre':cap,'lat':lat,'lon':lon,'paisCodigo':code,
                     'paisNombre':pais,'zona':zona,'atracciones':[]})
rutas = [{'origen':r['origen'],'destino':r['destino'],'medio':r['medio'],
          'km':float(r['km']),'horas':float(r['horas']),'costo':float(r['costo'])} for r in cl_rutas]
rutas += [{'origen':v['o'],'destino':v['d'],'medio':'Avión','km':v['km'],'horas':v['horas'],'costo':v['costo']} for v in vuelos]
unesco_cl = sum(1 for a in cl_atr if a['unesco'].strip().lower()=='true')
data = {'raiz':{'label':'Latinoamérica (Chile en detalle)'},'ciudades':ciudades,'rutas':rutas,
        'sitiosUnesco':unesco,
        'stats':{'paises':len(CAP),'ciudades':len(ciudades),
                 'atracciones':len(cl_atr)+len(unesco),
                 'unesco':unesco_cl+len(unesco),'rutas':len(rutas)}}
with open(os.path.join(BASE,'data.js'),'w',encoding='utf-8') as f:
    f.write('// Generado por generar_combinado.py — Chile detallado + capitales LATAM\n')
    f.write('const DATA = '); json.dump(data,f,ensure_ascii=False,indent=2); f.write(';\n')

print(f"OK -> países:{len(CAP)} ciudades:{len(ciudades)} atracciones:{len(cl_atr)} rutas:{len(rutas)} vuelos:{len(vuelos)}")
print("Componentes conexas (capitales):", len(comps()))
