# TravelGraph — Rutas turísticas del mundo

Trabajo Práctico · Bases de Datos · USM · Grupo 8

Plataforma para navegar destinos turísticos del mundo agrupados por
**Continente → País → Ciudad → Lugar turístico**, conectados por **rutas**
(avión, bus, tren). Los usuarios arman **itinerarios** y dejan **reseñas**.
Arranca en LATAM y queda preparado para expandirse a Asia, Europa, Oceanía y África.

> Caso real propuesto. **Requiere Vº Bº del profesor** antes de desarrollar (ver `docs/00_propuesta_tema.md`).

## Hitos

| Fecha | Hito |
|-------|------|
| **lun 20 jul 2026, 23:55** | Subir el PDF final al aula (sin esto, nota 0 y no hay presentación) |
| **mar 21 jul 2026** | Presentación en clases (≤ 12 min, el profe elige quién expone) |

## Cómo está organizado este repositorio

| Carpeta | Contenido | Punto del enunciado |
|---------|-----------|---------------------|
| `enunciado/` | PDF original del trabajo | — |
| `docs/` | Propuesta de tema, requerimientos, modelo conceptual, justificación del corte, guión de presentación | a, b, c |
| `uml/` | Diagramas StarUML (`.mdj`) conceptual y relacional + cómo exportarlos | b, d |
| `relacional/` | Esquema SQL (DDL), datos e INSERTs, consultas SQL con respuesta | d, e |
| `documental/` | Documentos JSON de ejemplo, seed y consultas MQL con respuesta | f, g |
| `grafos/` | Seed Cypher (modelo + grafo completo de Chile), consultas, cómo levantar Neo4j | h, i |
| `diagramas/` | Diagramas Mermaid renderizados (conceptual, relacional, grafo) | apoyo |
| `web/` | Visor web: mapa interactivo de Chile con ciudades, atracciones y rutas | apoyo |
| `docs/04_aprendizaje.md` | Ruta de aprendizaje para Neo4j/Cypher, Mongo/MQL y SQL | apoyo |
| `docs/05_guia_implementacion.md` | **Cómo está hecho el sistema y cómo correrlo desde cero** | apoyo |
| `docs/06_guion_hablado.md` | **Guion hablado de la presentación (12 min, reparto + demos + preguntas)** | presentación |
| `uml/GUIA_STARUML.md` | **Paso a paso para armar los diagramas en StarUML** | b, d |
| `entrega/` | Aquí se compila el PDF final que se sube al aula | — |

### Visor web (mapa de Chile)

```bash
cd web
python3 -m http.server 8080
# abrir http://localhost:8080/index.html
```

El mapa se alimenta de `web/data.js`, que se regenera con los scripts de `web/`
(`generar_combinado.py` para LATAM+Chile, `generar_latam.py` para solo capitales,
`generar_data.py` para Chile detallado). El dataset de Chile se reconstruye desde
los CSV en `web/` (`ciudades.csv`, `atracciones.csv`, `rutas.csv`), que a su vez
se exportan de Neo4j con:
```bash
docker exec travelgraph-neo4j cypher-shell -u neo4j -p travel2026 --format plain \
  "MATCH (r:Region)-[:CONTIENE]->(c:Ciudad) RETURN c.id AS id, c.nombre AS nombre, c.lat AS lat, c.lon AS lon, r.codigo AS region, r.nombre AS regionNombre, r.capital AS capital;" > web/ciudades.csv
```
(equivalentes para `atracciones.csv` y `rutas.csv`; ver cabecera de `web/generar_data.py`).

### Grafo turístico completo de Chile (Neo4j)

```bash
docker cp grafos/chile_turismo.cypher travelgraph-neo4j:/chile.cypher
docker exec travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /chile.cypher
```

Consultas listas para practicar en `grafos/consultas_chile.cypher`. Credenciales
Neo4j actuales: usuario `neo4j`, contraseña `travel2026`.

### Datasets disponibles para el grafo

> ⚠️ Estos tres son **datasets de visualización/práctica** (esquema ampliado con
> Region/Atraccion). El grafo del **modelo formal evaluado** es
> `grafos/grafo_seed.cypher`. Ver `docs/03_justificacion_split.md`.

| Dataset | Archivo | Contenido |
|---------|---------|-----------|
| **Combinado (cargado)** | `grafos/latam_combinado.cypher` | Chile detallado (16 regiones, 33 ciudades, 56 atracciones) + **19 capitales del resto de LATAM** (Chile va en detalle → 19, no 20) + **82 sitios UNESCO del resto del continente** (de Wikidata, con coordenadas) + 90 rutas |
| Chile (detallado) | `grafos/chile_turismo.cypher` | 16 regiones, 33 ciudades, 56 atracciones, 36 rutas |
| LATAM (solo capitales) | `grafos/latam_capitales.cypher` | 20 países, 20 capitales, 54 vuelos |

Sobre los datos: los **sitios UNESCO** son reales (dataset de Wikidata, con
coordenadas). Las **rutas, distancias, duraciones y costos** son **estimados**
(generados por cercanía geográfica), no tarifas/vuelos comerciales reales.

El que esté cargado en Neo4j es el que se ve. Regenerar/recargar:
```bash
python3 web/limpiar_unesco.py       # limpia los sitios UNESCO (dedup, tipos, coords)
python3 web/generar_combinado.py    # regenera el cypher + web/data.js
docker cp grafos/latam_combinado.cypher travelgraph-neo4j:/comb.cypher
docker exec travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /comb.cypher
```
El mapa web (`web/data.js`) está sincronizado con el grafo **combinado**. La cifra
`stats.atracciones` que muestra el visor suma las atracciones de ciudad (Chile) y
los sitios UNESCO del resto de LATAM.

## El corte de los 3 modelos (resumen — detalle en `docs/03_justificacion_split.md`)

- **Grafos (Neo4j):** Continente, País, Ciudad, Ruta → red geográfica y caminos.
- **Documental (Mongo):** LugarTurístico, Itinerario → fichas ricas de estructura variable.
- **Relacional:** Usuario, Reseña, Categoría, MedioTransporte → integridad y agregaciones.

Las tres bases se enlazan por IDs (`ciudadId`, `lugarId`, `categoriaId`, `usuarioId`).

## Instalación de herramientas

Ver **`INSTALACION.md`**. Resumen del estado del equipo:

- ✅ MongoDB (`mongod` + `mongosh`) — ya instalado
- ✅ StarUML — ya instalado
- ✅ Docker — ya instalado
- ⬜ Neo4j — se levanta con Docker (un comando, ver `grafos/README.md`)

## Checklist de entregables

- [ ] a) Caso real + listado de consultas → `docs/01_requerimientos_consultas.md`
- [ ] b) Modelo conceptual UML (8–10 clases) → `uml/conceptual.mdj` + `docs/02_modelo_conceptual.md`
- [ ] c) Justificación del corte relacional/documental/grafos → `docs/03_justificacion_split.md`
- [ ] d) Esquema relacional (texto + UML) → `relacional/esquema_texto.md`, `relacional/esquema.sql`, `uml/relacional.mdj`
- [ ] e) Consultas SQL + respuesta → `relacional/consultas.sql`
- [ ] f) Documentos JSON (Mongo) → `documental/lugares_ejemplo.json`, `documental/itinerarios_ejemplo.json`
- [ ] g) Consultas MQL + respuesta → `documental/consultas_mql.js`
- [ ] h) Grafo Cypher (Neo4j) → `grafos/grafo_seed.cypher`
- [ ] i) Consultas Cypher + respuesta → `grafos/consultas.cypher`
- [ ] Guión de presentación (≤12 min) → `docs/presentacion_guion.md`
- [ ] Compilar todo en un PDF → `entrega/`
