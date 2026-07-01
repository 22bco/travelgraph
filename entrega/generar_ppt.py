#!/usr/bin/env python3
"""Genera la presentación PowerPoint de TravelGraph."""
import os
from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR

BASE = os.path.dirname(os.path.abspath(__file__))
PROY = os.path.dirname(BASE)
def P(*p): return os.path.join(PROY, *p)

NAVY  = RGBColor(0x0F, 0x17, 0x2A)
BLUE  = RGBColor(0x25, 0x63, 0xEB)
GREEN = RGBColor(0x2E, 0x9B, 0x6B)
ORANGE= RGBColor(0xE8, 0x83, 0x3A)
GOLD  = RGBColor(0xD9, 0x77, 0x06)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
GRAY  = RGBColor(0x47, 0x55, 0x69)
LIGHT = RGBColor(0xF1, 0xF5, 0xF9)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
SW, SH = prs.slide_width, prs.slide_height
BLANK = prs.slide_layouts[6]

def rect(slide, x, y, w, h, color, line=None):
    from pptx.enum.shapes import MSO_SHAPE
    sp = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, x, y, w, h)
    sp.fill.solid(); sp.fill.fore_color.rgb = color
    if line is None:
        sp.line.fill.background()
    else:
        sp.line.color.rgb = line; sp.line.width = Pt(1)
    sp.shadow.inherit = False
    return sp

def text(slide, x, y, w, h, runs, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP, sp_after=6):
    """runs: lista de párrafos; cada uno lista de (txt, size, bold, color, font)"""
    tb = slide.shapes.add_textbox(x, y, w, h); tf = tb.text_frame
    tf.word_wrap = True; tf.vertical_anchor = anchor
    for i, para in enumerate(runs):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = align; p.space_after = Pt(sp_after)
        for (t, sz, b, col, fnt) in para:
            r = p.add_run(); r.text = t
            r.font.size = Pt(sz); r.font.bold = b; r.font.color.rgb = col
            r.font.name = fnt
    return tb

def header(slide, titulo, accent=BLUE):
    rect(slide, 0, 0, SW, Inches(1.05), NAVY)
    rect(slide, 0, Inches(1.05), SW, Inches(0.08), accent)
    text(slide, Inches(0.5), Inches(0.18), Inches(12.3), Inches(0.8),
         [[(titulo, 30, True, WHITE, 'Calibri')]], anchor=MSO_ANCHOR.MIDDLE)

def footer(slide, n):
    text(slide, Inches(0.5), Inches(7.05), Inches(11), Inches(0.4),
         [[('TravelGraph · Bases de Datos · Grupo 8 — USM', 10, False, GRAY, 'Calibri')]])
    text(slide, Inches(12.3), Inches(7.05), Inches(0.8), Inches(0.4),
         [[(str(n), 10, False, GRAY, 'Calibri')]], align=PP_ALIGN.RIGHT)

def code_box(slide, x, y, w, h, lines, size=12):
    sp = rect(slide, x, y, w, h, RGBColor(0x1E, 0x29, 0x3B))
    tf = sp.text_frame; tf.word_wrap = True
    tf.margin_left = Pt(8); tf.margin_top = Pt(6); tf.margin_right = Pt(8)
    for i, ln in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        r = p.add_run(); r.text = ln
        r.font.size = Pt(size); r.font.name = 'Consolas'
        r.font.color.rgb = RGBColor(0xE2, 0xE8, 0xF0)
    return sp

def img_fit(slide, path, x, y, max_w, max_h):
    from PIL import Image
    iw, ih = Image.open(path).size
    r = min(max_w / iw, max_h / ih)
    w, h = int(iw * r), int(ih * r)
    slide.shapes.add_picture(path, x + (max_w - w)//2, y + (max_h - h)//2, w, h)

# ---------- Slide 1: Portada ----------
s = prs.slides.add_slide(BLANK)
rect(s, 0, 0, SW, SH, NAVY)
rect(s, 0, Inches(3.05), SW, Inches(0.06), BLUE)
text(s, Inches(0.8), Inches(2.0), Inches(11.7), Inches(1.2),
     [[('🌎 TravelGraph', 54, True, WHITE, 'Calibri')]])
text(s, Inches(0.85), Inches(3.25), Inches(11.7), Inches(0.8),
     [[('Un caso, tres paradigmas de bases de datos', 24, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')]])
text(s, Inches(0.85), Inches(4.2), Inches(11.7), Inches(1.6),
     [[('Relacional (SQL)  ·  Documental (MongoDB)  ·  Grafos (Neo4j)', 18, False, WHITE, 'Calibri')],
      [('Trabajo Práctico — Bases de Datos · USM', 16, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')],
      [('Grupo 8 — Integrante 1 · Integrante 2 · Integrante 3', 14, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')]],
     sp_after=10)

# ---------- Slide 2: El caso ----------
s = prs.slides.add_slide(BLANK); header(s, 'El caso y sus consultas')
text(s, Inches(0.6), Inches(1.4), Inches(12), Inches(1.0),
     [[('Plataforma de planificación de viajes: ', 18, False, GRAY, 'Calibri'),
       ('Continente → País → Ciudad → Lugar turístico', 18, True, NAVY, 'Calibri'),
       (', conectados por rutas. Usuarios arman itinerarios y dejan reseñas.', 18, False, GRAY, 'Calibri')]])
cols = [('🕸️ De caminos', BLUE, '¿Cómo llego de A a B?\nCamino más corto, alcanzabilidad'),
        ('📄 De fichas', GREEN, '¿Qué tiene este lugar?\nDatos ricos y variables'),
        ('📊 De agregación', ORANGE, '¿Cuál es el mejor evaluado?\nPromedios, conteos, integridad')]
for i, (t, c, d) in enumerate(cols):
    x = Inches(0.6 + i*4.15)
    rect(s, x, Inches(2.7), Inches(3.9), Inches(2.6), LIGHT)
    rect(s, x, Inches(2.7), Inches(3.9), Inches(0.7), c)
    text(s, x, Inches(2.78), Inches(3.9), Inches(0.6), [[(t, 18, True, WHITE, 'Calibri')]], align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    text(s, x+Inches(0.2), Inches(3.6), Inches(3.5), Inches(1.6), [[(l, 15, False, NAVY, 'Calibri')] for l in d.split('\n')])
text(s, Inches(0.6), Inches(5.6), Inches(12), Inches(0.8),
     [[('Esa separación de consultas es la que justifica usar tres tipos de base de datos.', 16, True, NAVY, 'Calibri')]])
footer(s, 2)

# ---------- Slide 3: Modelo conceptual ----------
s = prs.slides.add_slide(BLANK); header(s, 'Modelo conceptual (10 clases UML)')
if os.path.exists(P('diagramas','conceptual_colores.png')):
    img_fit(s, P('diagramas','conceptual_colores.png'), Inches(0.4), Inches(1.3), Inches(7.5), Inches(5.5))
text(s, Inches(8.2), Inches(1.5), Inches(4.7), Inches(5),
     [[('10 clases + 2 de asociación', 18, True, NAVY, 'Calibri')],
      [('• Ruta e ItinerarioLugar son clases de asociación (tienen atributos propios).', 14, False, GRAY, 'Calibri')],
      [('', 6, False, GRAY, 'Calibri')],
      [('Color = motor destino:', 15, True, NAVY, 'Calibri')],
      [('🔵 Grafos: Continente, País, Ciudad, Ruta', 14, False, BLUE, 'Calibri')],
      [('🟢 Documental: LugarTurístico, Itinerario', 14, False, GREEN, 'Calibri')],
      [('🟠 Relacional: Usuario, Reseña, Categoría, MedioTransporte', 14, False, ORANGE, 'Calibri')]], sp_after=8)
footer(s, 3)

# ---------- Slide 4: El corte ----------
s = prs.slides.add_slide(BLANK); header(s, 'El corte: cada clase a UN solo motor')
filas = [('Grafos (Neo4j)', BLUE, 'Continente, País, Ciudad, Ruta', 'Consultas de caminos → shortestPath nativo'),
         ('Documental (Mongo)', GREEN, 'LugarTurístico, Itinerario', 'Estructura variable → documento anidado'),
         ('Relacional (SQL)', ORANGE, 'Usuario, Reseña, Categoría, MedioTransporte', 'Integridad y agregaciones → AVG, COUNT')]
y = Inches(1.5)
for nombre, c, clases, motivo in filas:
    rect(s, Inches(0.6), y, Inches(3.0), Inches(1.5), c)
    text(s, Inches(0.6), y, Inches(3.0), Inches(1.5), [[(nombre, 17, True, WHITE, 'Calibri')]], align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    rect(s, Inches(3.7), y, Inches(9.0), Inches(1.5), LIGHT)
    text(s, Inches(3.9), y+Inches(0.18), Inches(8.6), Inches(1.2),
         [[(clases, 16, True, NAVY, 'Calibri')], [(motivo, 14, False, GRAY, 'Calibri')]])
    y += Inches(1.65)
text(s, Inches(0.6), Inches(6.7), Inches(12), Inches(0.5),
     [[('Regla del enunciado: una clase pertenece a un único esquema.', 14, True, NAVY, 'Calibri')]])
footer(s, 4)

# ---------- Slide 5: Persistencia políglota ----------
s = prs.slides.add_slide(BLANK); header(s, 'Persistencia políglota: enlaces por ID')
text(s, Inches(0.6), Inches(1.4), Inches(12), Inches(0.8),
     [[('Las tres bases NO se unen por FKs entre motores: se enlazan por identificadores.', 17, False, GRAY, 'Calibri')]])
links = [
 ('Reseña (SQL)', ORANGE, 'lugar_id  →  documento en Mongo'),
 ('LugarTurístico (Mongo)', GREEN, 'ciudadId  →  nodo Ciudad en Neo4j'),
 ('LugarTurístico (Mongo)', GREEN, 'categoriaId  →  fila Categoría en SQL'),
 ('Ruta (Neo4j)', BLUE, 'medioId  →  fila MedioTransporte en SQL'),
 ('Itinerario (Mongo)', GREEN, 'usuarioId  →  fila Usuario en SQL'),
]
y = Inches(2.4)
for origen, c, dest in links:
    rect(s, Inches(1.0), y, Inches(4.2), Inches(0.7), c)
    text(s, Inches(1.0), y, Inches(4.2), Inches(0.7), [[(origen, 15, True, WHITE, 'Calibri')]], align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    text(s, Inches(5.4), y, Inches(7), Inches(0.7), [[(dest, 16, False, NAVY, 'Consolas')]], anchor=MSO_ANCHOR.MIDDLE)
    y += Inches(0.85)
footer(s, 5)

# ---------- Slide 6: Relacional ----------
s = prs.slides.add_slide(BLANK); header(s, 'Modelo relacional + SQL', ORANGE)
if os.path.exists(P('diagramas','relacional.png')):
    img_fit(s, P('diagramas','relacional.png'), Inches(0.4), Inches(1.4), Inches(6.2), Inches(5.2))
text(s, Inches(7.0), Inches(1.4), Inches(5.8), Inches(0.5), [[('R2 · Promedio y nº de reseñas por lugar', 15, True, NAVY, 'Calibri')]])
code_box(s, Inches(7.0), Inches(1.9), Inches(5.9), Inches(1.9),
         ['SELECT lugar_id,', '  COUNT(*) AS total,',
          '  ROUND(AVG(calificacion),2) AS prom', 'FROM Resena',
          'GROUP BY lugar_id', 'ORDER BY prom DESC, lugar_id;'], size=12)
text(s, Inches(7.0), Inches(4.0), Inches(5.8), Inches(0.4), [[('Resultado:', 14, True, NAVY, 'Calibri')]])
code_box(s, Inches(7.0), Inches(4.4), Inches(5.9), Inches(2.0),
         ['torres-paine     1   5.00', 'machu-picchu     2   4.50',
          'cerros-valpo     1   4.00', 'cristo-redentor  2   4.00'], size=12)
footer(s, 6)

# ---------- Slide 7: Documental ----------
s = prs.slides.add_slide(BLANK); header(s, 'Modelo documental + MQL', GREEN)
text(s, Inches(0.5), Inches(1.35), Inches(6), Inches(0.4), [[('Documento (estructura variable):', 14, True, NAVY, 'Calibri')]])
code_box(s, Inches(0.5), Inches(1.8), Inches(6.2), Inches(4.6),
         ['{', '  _id: "lug-torres-paine",', '  nombre: "Torres del Paine",',
          '  precioEntrada: {moneda:"CLP", valor:35400},',
          '  actividades: ["trekking","kayak",...],',
          '  atributos: {', '    circuitos: ["W","O"],',
          '    fauna: ["guanaco","puma"]', '  }', '}'], size=12)
text(s, Inches(7.0), Inches(1.35), Inches(5.8), Inches(0.4), [[('D3 · Lugares con "trekking":', 14, True, NAVY, 'Calibri')]])
code_box(s, Inches(7.0), Inches(1.8), Inches(5.9), Inches(1.3),
         ['db.lugares.find(', '  { actividades: "trekking" },', '  { nombre: 1, _id: 0 });'], size=12)
code_box(s, Inches(7.0), Inches(3.3), Inches(5.9), Inches(1.2),
         ['{ "Machu Picchu" }', '{ "Parque Nacional Torres del Paine" }'], size=12)
text(s, Inches(7.0), Inches(4.7), Inches(5.8), Inches(1.6),
     [[('La ficha se lee completa de una vez, sin joins. Cada tipo de lugar guarda atributos distintos.', 15, False, GRAY, 'Calibri')]])
footer(s, 7)

# ---------- Slide 8: Grafos ----------
s = prs.slides.add_slide(BLANK); header(s, 'Modelo de grafos + Cypher', BLUE)
if os.path.exists(P('diagramas','grafo_modelo.png')):
    img_fit(s, P('diagramas','grafo_modelo.png'), Inches(0.4), Inches(1.4), Inches(7.2), Inches(4.2))
text(s, Inches(7.8), Inches(1.4), Inches(5.2), Inches(0.4), [[('G1 · Camino más corto', 14, True, NAVY, 'Calibri')]])
code_box(s, Inches(7.8), Inches(1.85), Inches(5.1), Inches(2.4),
         ['MATCH (o:Ciudad {id:"stgo"}),', '      (d:Ciudad {id:"rio"}),',
          '  p = shortestPath(', '    (o)-[:RUTA*]->(d))',
          'RETURN [c IN nodes(p)|c.nombre],', '       length(p);'], size=12)
code_box(s, Inches(7.8), Inches(4.4), Inches(5.1), Inches(1.2),
         ['["Santiago","Buenos Aires",', ' "Río de Janeiro"]  → 2 tramos'], size=12)
text(s, Inches(0.5), Inches(5.9), Inches(12), Inches(0.6),
     [[('shortestPath es nativo del grafo; en SQL sería una consulta recursiva costosa.', 15, True, NAVY, 'Calibri')]])
footer(s, 8)

# ---------- Slide 9: Visualización (screenshots) ----------
s = prs.slides.add_slide(BLANK); header(s, 'Visualización extendida (visor web)', GOLD)
if os.path.exists(P('entrega','capturas','web_mapa.png')):
    img_fit(s, P('entrega','capturas','web_mapa.png'), Inches(0.4), Inches(1.4), Inches(6.3), Inches(4.4))
if os.path.exists(P('entrega','capturas','web_grafo.png')):
    img_fit(s, P('entrega','capturas','web_grafo.png'), Inches(6.8), Inches(1.4), Inches(6.3), Inches(4.4))
text(s, Inches(0.5), Inches(5.95), Inches(12.3), Inches(1.0),
     [[('Mapa interactivo (LATAM, 138 atracciones, 82 sitios UNESCO) y vista de grafo, con buscador de rutas (Dijkstra).', 14, False, GRAY, 'Calibri')],
      [('Material de apoyo: dataset ampliado de visualización, no el grafo del modelo formal.', 12, False, GOLD, 'Calibri')]])
footer(s, 9)

# ---------- Slide 10: Cierre ----------
s = prs.slides.add_slide(BLANK)
rect(s, 0, 0, SW, SH, NAVY)
text(s, Inches(0.9), Inches(1.6), Inches(11.5), Inches(1.0), [[('Conclusión', 40, True, WHITE, 'Calibri')]])
text(s, Inches(0.95), Inches(2.9), Inches(11.4), Inches(3),
     [[('Un mismo caso, tres motores, cada clase donde rinde mejor.', 22, True, WHITE, 'Calibri')],
      [('• Caminos → grafos · fichas variables → documentos · agregaciones → relacional.', 17, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')],
      [('• Las tres bases conversan por identificadores (persistencia políglota).', 17, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')],
      [('• Elegir dónde vive cada dato es la decisión de diseño central del trabajo.', 17, False, RGBColor(0x94,0xA3,0xB8), 'Calibri')]],
     sp_after=14)
text(s, Inches(0.95), Inches(6.3), Inches(11), Inches(0.6), [[('¡Gracias!', 24, True, BLUE, 'Calibri')]])

out = P('entrega', 'TravelGraph_presentacion.pptx')
prs.save(out)
print('PPT generado:', out, '|', len(prs.slides.__iter__.__self__._sldIdLst), 'slides')
