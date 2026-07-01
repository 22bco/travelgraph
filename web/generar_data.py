#!/usr/bin/env python3
"""Convierte los CSV exportados de Neo4j en web/data.js para el mapa."""
import csv, json, os

BASE = os.path.dirname(os.path.abspath(__file__))

def leer(nombre):
    with open(os.path.join(BASE, nombre), newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f, skipinitialspace=True))

# Zona geográfica por código de región (para colorear el mapa)
ZONA = {
    'AP':'Norte','TA':'Norte','AN':'Norte','AT':'Norte','CO':'Norte',
    'VA':'Centro','RM':'Centro','OH':'Centro','MA':'Centro',
    'NB':'Sur','BI':'Sur','AR':'Sur','LR':'Sur','LL':'Sur',
    'AY':'Austral','MG':'Austral',
}

ciudades_raw = leer('ciudades.csv')
atracciones_raw = leer('atracciones.csv')
rutas_raw = leer('rutas.csv')

# Agrupar atracciones por ciudad
por_ciudad = {}
for a in atracciones_raw:
    por_ciudad.setdefault(a['ciudad'], []).append({
        'nombre': a['nombre'],
        'tipo': a['tipo'],
        'unesco': a['unesco'].strip().lower() == 'true',
    })

ciudades = []
for c in ciudades_raw:
    ciudades.append({
        'id': c['id'],
        'nombre': c['nombre'],
        'lat': float(c['lat']),
        'lon': float(c['lon']),
        # Esquema genérico que consume web/index.html (paisCodigo/paisNombre);
        # para el dataset de Chile el "país" agrupador es Chile y la zona es la macrozona.
        'paisCodigo': 'CL',
        'paisNombre': 'Chile',
        'region': c['region'],
        'regionNombre': c['regionNombre'],
        'capital': c['capital'],
        'zona': ZONA.get(c['region'], 'Otra'),
        'atracciones': por_ciudad.get(c['id'], []),
    })

rutas = [{
    'origen': r['origen'], 'destino': r['destino'], 'medio': r['medio'],
    'km': float(r['km']), 'horas': float(r['horas']), 'costo': float(r['costo']),
} for r in rutas_raw]

data = {
    'raiz': {'label': 'Chile turístico'},
    'ciudades': ciudades,
    'rutas': rutas,
    'sitiosUnesco': [],
    'stats': {
        # sin 'paises' a propósito: la web muestra "Regiones" (16) para el dataset de Chile
        'regiones': len({c['region'] for c in ciudades}),
        'ciudades': len(ciudades),
        'atracciones': len(atracciones_raw),
        'rutas': len(rutas),
        'unesco': sum(1 for a in atracciones_raw if a['unesco'].strip().lower()=='true'),
    },
}

with open(os.path.join(BASE, 'data.js'), 'w', encoding='utf-8') as f:
    f.write('// Generado por generar_data.py a partir del grafo de Neo4j\n')
    f.write('const DATA = ')
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write(';\n')

print(f"data.js generado: {data['stats']}")
