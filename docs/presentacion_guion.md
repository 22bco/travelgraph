# Guión de presentación (≤ 12 minutos)

> El profesor elige quién expone, así que **los 3 deben dominar todo el flujo**.
> Tiempo total ≤ 12 min. Sugerencia de reparto abajo.

## Estructura sugerida (12 min)

| Min | Bloque | Contenido | Material de apoyo |
|-----|--------|-----------|-------------------|
| 0–1.5 | **Caso y consultas** | Qué es TravelGraph, las consultas que resuelve | `docs/01_requerimientos_consultas.md` |
| 1.5–3.5 | **Modelo conceptual** | Diagrama de clases UML (10 clases) | `uml/conceptual.png` |
| 3.5–6 | **El corte (lo clave)** | Por qué cada clase va a relacional/documental/grafos + mapa de IDs | `docs/03_justificacion_split.md` |
| 6–8 | **Relacional** | Esquema + 1 consulta SQL en vivo (R2: promedio por lugar) | `relacional/consultas.sql` |
| 8–10 | **Documental** | Un documento JSON + 1 consulta MQL (D3: actividad trekking) | `documental/consultas_mql.js` |
| 10–11.5 | **Grafos** | Grafo en Neo4j Browser + 1 consulta Cypher (G1: camino más corto) | `grafos/consultas.cypher` |
| 11.5–12 | **Cierre** | Persistencia políglota: las 3 bases conversan por IDs | diapositiva del "mapa de IDs" |

## Demos en vivo (tener listas y probadas antes)

1. **SQL** — R2 (promedio de calificación por lugar).
2. **Mongo** — D3 (lugares con actividad "trekking") en mongosh o Compass.
3. **Neo4j** — G1 (`shortestPath` Santiago → Río) en el Browser, que se ve muy bien.

## Mensaje que debe quedar claro al profesor

> "No usamos tres bases porque sí: cada clase fue al modelo que mejor resuelve
> sus consultas. La red de rutas es un grafo, las fichas variables son
> documentos, y los datos con integridad y agregaciones son relacionales."

## Checklist pre-presentación

- [ ] Neo4j corriendo y grafo cargado
- [ ] Mongo corriendo y datos cargados (`seed.js`)
- [ ] Base SQL creada con `esquema.sql` + `datos_ejemplo.sql`
- [ ] Diagramas exportados a PNG
- [ ] PDF final subido al aula (lun 20 jul, antes de 23:55)
- [ ] Los 3 integrantes presentes y capaces de exponer cualquier parte
