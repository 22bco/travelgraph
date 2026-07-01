# Guía de implementación — cómo está hecho y cómo correrlo

Esta guía explica, paso a paso, **cómo se construyó el sistema TravelGraph** y
**cómo levantarlo y reproducirlo** desde cero. Sirve para entender el proyecto,
para preparar la defensa y para que cualquier integrante lo deje andando.

---

## 1. La idea en una frase

Un mismo caso (planificación de viajes turísticos) modelado con **tres paradigmas
de bases de datos**, donde cada clase del modelo vive en la base que mejor la
resuelve (**persistencia políglota**):

- **Grafos (Neo4j)** → la red geográfica y las rutas (consultas de caminos).
- **Documental (MongoDB)** → fichas de lugares e itinerarios (datos variables).
- **Relacional (SQL)** → usuarios, reseñas y catálogos (integridad y agregaciones).

Las tres bases se enlazan por **identificadores** ( no por FKs entre motores).

---

## 2. Cómo se construyó (el orden en que se hizo)

1. **Caso y consultas** (`docs/01_requerimientos_consultas.md`): se listaron las
   preguntas que el sistema debe responder (G1–G4 grafo, D1–D4 documento, R1–R4 SQL).
2. **Modelo conceptual** (`docs/02_modelo_conceptual.md`): 10 clases + 1 clase de
   asociación, en diagrama de clases UML.
3. **Corte de los 3 modelos** (`docs/03_justificacion_split.md`): se justificó qué
   clase va a cada motor. Es el punto que más pesa en la nota.
4. **Implementación por motor**:
   - SQL: `relacional/esquema.sql` (DDL) + `datos_ejemplo.sql` (INSERT) + `consultas.sql`.
   - Mongo: `documental/seed.js` (carga) + `consultas_mql.js`, con JSON de ejemplo.
   - Neo4j: `grafos/grafo_seed.cypher` (grafo del modelo) + `consultas.cypher`.
5. **Visualización** (extra, para entender y presentar): un visor web (`web/`) y
   datasets ampliados de Chile/LATAM con sitios UNESCO reales (Wikidata).

> Importante para la defensa: el grafo del **modelo formal** es
> `grafos/grafo_seed.cypher`. Los datasets `chile_turismo`/`latam_combinado` son
> de **visualización** (esquema ampliado), no parte del corte evaluado.

---

## 3. Requisitos (una sola vez)

Ver `INSTALACION.md`. Resumen:
- **Docker** (para Neo4j), **MongoDB** (`mongod`+`mongosh`), **sqlite3** o Postgres
  para el SQL, **Python 3** (para regenerar datos del visor), **StarUML** (diagramas).

---

## 4. Levantar las tres bases (paso a paso)

### 4.1 Neo4j (grafos)
```bash
# 1. Contenedor (una vez)
docker run -d --name travelgraph-neo4j -p 7474:7474 -p 7687:7687 \
  -e NEO4J_AUTH=neo4j/travel2026 neo4j:5

# 2. Cargar el grafo DEL MODELO formal
docker cp grafos/grafo_seed.cypher travelgraph-neo4j:/seed.cypher
docker exec travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /seed.cypher

# 3. (Opcional) cargar el dataset AMPLIADO para la demo/visualización
docker cp grafos/latam_combinado.cypher travelgraph-neo4j:/comb.cypher
docker exec travelgraph-neo4j cypher-shell -u neo4j -p travel2026 -f /comb.cypher
```
- Browser: http://localhost:7474 (usuario `neo4j`, clave `travel2026`).
- Consultas del modelo: `grafos/consultas.cypher` (G1–G4). Las del dataset
  ampliado: `grafos/consultas_chile.cypher`.

### 4.2 MongoDB (documental)
```bash
# arrancar mongod si no está corriendo
mongod --dbpath ~/data/db --logpath /tmp/mongod.log &

# cargar datos de ejemplo
mongosh travelgraph documental/seed.js

# correr consultas (D1–D4) — abrir mongosh y pegar de:
#   documental/consultas_mql.js
mongosh travelgraph
```

### 4.3 SQL (relacional) — ejemplo con SQLite
```bash
sqlite3 /tmp/travelgraph.db < relacional/esquema.sql
sqlite3 /tmp/travelgraph.db < relacional/datos_ejemplo.sql
# correr las consultas R1–R4:
sqlite3 -header -column /tmp/travelgraph.db < relacional/consultas.sql
```
(El mismo SQL corre en PostgreSQL/MySQL; las consultas se escribieron portables.)

---

## 5. El visor web (mapa + grafo + buscador de rutas)
```bash
cd web
python3 -m http.server 8080
# abrir http://localhost:8080/index.html
```
- Pestaña **Mapa**: ciudades, atracciones, rutas, sitios UNESCO (por tipo) y un
  **buscador de rutas** (Dijkstra: menos tramos / más rápida / más barata).
- Pestaña **Grafo**: vista tipo Neo4j (continente → países → ciudades → atracciones).
- Se alimenta de `web/data.js`.

### 5.1 Cómo se generan los datos del visor (pipeline)
```bash
# 1. (solo si cambió el grafo de Chile) exportar CSV desde Neo4j — ver cabecera de generar_data.py
# 2. limpiar sitios UNESCO (dedup, tipos, coords):
python3 web/limpiar_unesco.py
# 3. generar el cypher combinado + web/data.js:
python3 web/generar_combinado.py
# 4. recargar Neo4j con el nuevo combinado (ver 4.1 paso 3)
```
Otros generadores: `generar_data.py` (solo Chile → `data_chile.js`),
`generar_latam.py` (solo capitales LATAM).

---

## 6. Qué archivo cubre cada entregable del enunciado

| Punto | Entregable | Archivo(s) |
|-------|-----------|------------|
| a | Caso + consultas | `docs/01_requerimientos_consultas.md` |
| b | Modelo conceptual UML | `uml/conceptual.mdj` (StarUML) + `docs/02` |
| c | Justificación del corte | `docs/03_justificacion_split.md` |
| d | Esquema relacional (texto + UML) | `relacional/esquema_texto.md`, `relacional/esquema.sql`, `uml/relacional.mdj` |
| e | SQL + respuesta | `relacional/consultas.sql` |
| f | JSON (Mongo) | `documental/lugares_ejemplo.json`, `itinerarios_ejemplo.json` |
| g | MQL + respuesta | `documental/consultas_mql.js` |
| h | Grafo Cypher (Neo4j) | `grafos/grafo_seed.cypher` |
| i | Cypher + respuesta | `grafos/consultas.cypher` |

---

## 7. Apagar / reiniciar
```bash
docker stop travelgraph-neo4j        # detener Neo4j (docker start para volver)
# Mongo: matar el proceso mongod si se lanzó manual
# Web: Ctrl+C en la terminal del http.server
```

## 8. Solución de problemas frecuentes
- **Neo4j "connection failed"**: el contenedor tarda ~20s en arrancar; revisa
  `docker logs travelgraph-neo4j`. Clave correcta: `travel2026`.
- **Mongo no conecta**: ¿está corriendo `mongod`? Verifica con
  `mongosh --eval "db.runCommand({ping:1})"`.
- **El mapa sale en blanco**: abre la consola del navegador (F12); normalmente es
  que `data.js` no cargó (sirve la web con `http.server`, no con `file://`).
