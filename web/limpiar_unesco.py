#!/usr/bin/env python3
"""Limpia web/unesco_latam.json (idempotente):
  1. Renombra nombres en inglés a español.
  2. Corrige el 'tipo' (parques/reservas marcados Cultural -> Natural).
  3. Descarta coordenadas fuera del bounding box de LATAM (saca, p.ej., el
     componente suizo de "Obra arquitectónica de Le Corbusier" asignado a AR).
  4. Deduplica dentro de cada país (mismo sitio repetido por componentes o por
     variantes de nombre): por coordenada (~mismo punto) y por contención de tokens.
  5. Re-limita a 8 sitios por país.
Vuelve a escribir unesco_latam.json. Luego regenerar con generar_combinado.py.
"""
import json, os, unicodedata, re
from collections import defaultdict

BASE = os.path.dirname(os.path.abspath(__file__))
PATH = os.path.join(BASE, 'unesco_latam.json')

# 1) Renombres a español / nombre canónico
RENAME = {
    'Galápagos Islands': 'Islas Galápagos',
    'Pre-Hispanic Town of Uxmal': 'Ciudad prehispánica de Uxmal',
    'Precolumbian Chiefdom Settlements with Stone Spheres of the Diquís': 'Esferas de piedra de los Diquís',
}
# 2) Palabras que, si el sitio está marcado Cultural, lo reclasifican a Natural
NATURAL_KEYS = ['parque nacional', 'parque natural', 'santuario de fauna',
                'reserva de la biosfera', 'reserva de la biósfera',
                'reserva de la cordillera', 'área de conservación', 'isla del coco']
# 4b) Pares de duplicados que la heurística de tokens no detecta (distinta grafía/idioma)
MANUAL_DUP = [
    {'Santa Cruz de Mompós', 'Centro histórico de Santa Cruz de Mompox'},
    {'Esferas de piedra de los Diquís', 'Esferas de piedra de Costa Rica'},
]
# Bounding box LATAM
LAT_MIN, LAT_MAX, LON_MIN, LON_MAX = -56.0, 33.0, -120.0, -30.0

STOP = set("""de del la el los las y su centro historico ciudad casco conjunto monumental
sitio distrito plan plano piloto islas isla parque nacional natural reserva biosfera
area conservacion santuario paisaje complejo zona arqueologica arqueologico arqueologico
fauna flora cordillera precolombino prehispanica town islands settlements with stone
spheres of the""".split())

def norm(s):
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9 ]', ' ', s)

def tokens(name):
    return {t for t in norm(name).split() if t and t not in STOP}

def es_natural(name):
    n = norm(name)
    return any(k in n for k in (norm(x) for x in NATURAL_KEYS))

def es_dup(a, b):
    # mismo punto (~) o un nombre contenido en el otro (tokens) o par manual
    if round(a['lat'], 2) == round(b['lat'], 2) and round(a['lon'], 2) == round(b['lon'], 2):
        return True
    ta, tb = tokens(a['nombre']), tokens(b['nombre'])
    if ta and tb and (ta <= tb or tb <= ta):
        return True
    par = {a['nombre'], b['nombre']}
    return any(par == m for m in MANUAL_DUP)

def mejor(a, b):
    # preferir tipo específico (no Cultural); luego el nombre más corto
    rank = lambda x: (0 if x['tipo'] != 'Cultural' else 1, len(x['nombre']))
    return a if rank(a) <= rank(b) else b

d = json.load(open(PATH, encoding='utf-8'))
n0 = len(d)

# 1 + 2 + 3
limpio = []
for s in d:
    s['nombre'] = RENAME.get(s['nombre'], s['nombre'])
    if s['tipo'] == 'Cultural' and es_natural(s['nombre']):
        s['tipo'] = 'Natural'
    if not (LAT_MIN <= s['lat'] <= LAT_MAX and LON_MIN <= s['lon'] <= LON_MAX):
        continue  # fuera de LATAM
    limpio.append(s)

# 4) dedup por país
por_pais = defaultdict(list)
for s in limpio:
    por_pais[s['paisCodigo']].append(s)

final = []
for cod, lst in por_pais.items():
    kept = []
    for s in lst:
        dup_idx = next((i for i, k in enumerate(kept) if es_dup(k, s)), None)
        if dup_idx is None:
            kept.append(s)
        else:
            kept[dup_idx] = mejor(kept[dup_idx], s)  # conservar el mejor del par
    final.extend(kept[:8])  # 5) re-cap 8/país

# salida estable
final.sort(key=lambda s: (s['paisCodigo'], s['nombre']))
json.dump(final, open(PATH, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

from collections import Counter
print(f"UNESCO: {n0} -> {len(final)} sitios (quitados {n0-len(final)} dup/fuera de LATAM)")
print("por tipo:", dict(Counter(s['tipo'] for s in final)))
