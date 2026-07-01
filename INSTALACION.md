# Instalación de herramientas

Estado detectado en el equipo:

| Herramienta | Estado | Acción |
|-------------|--------|--------|
| MongoDB (`mongod` + `mongosh`) | ✅ Instalado | Nada |
| StarUML | ✅ Instalado | Nada |
| Docker | ✅ Instalado | Nada |
| Neo4j / Cypher | ⬜ Falta | Levantar con Docker (abajo) |

---

## 1. MongoDB (documental) — ya instalado

Verificar y arrancar:

```bash
mongosh --version            # debería responder 2.x
brew services start mongodb-community   # si lo instalaste con brew y no está corriendo
mongosh                      # abre la consola; 'exit' para salir
```

Si `mongod` no arranca como servicio, se puede levantar manual:

```bash
mkdir -p ~/data/db
mongod --dbpath ~/data/db
```

Cargar los datos de ejemplo del proyecto: ver las instrucciones en el encabezado de `documental/seed.js` (`mongosh travelgraph documental/seed.js`).

> Alternativa GUI (recomendada para la presentación): **MongoDB Compass**
> `brew install --cask mongodb-compass` — permite ver documentos y correr consultas visualmente.

---

## 2. Neo4j (grafos) — vía Docker (más simple, no requiere Java)

Como ya tienes Docker, esta es la vía más limpia. Un solo contenedor:

```bash
docker run -d \
  --name travelgraph-neo4j \
  -p 7474:7474 -p 7687:7687 \
  -e NEO4J_AUTH=neo4j/travel2026 \
  neo4j:5
```

- **Neo4j Browser (GUI):** abrir http://localhost:7474
- **Usuario / clave:** `neo4j` / `travel2026`
- **Puerto bolt (drivers):** 7687

Comandos útiles:

```bash
docker ps                          # ver que está corriendo
docker logs travelgraph-neo4j      # ver logs si no levanta
docker stop travelgraph-neo4j      # detener
docker start travelgraph-neo4j     # volver a iniciar
docker rm -f travelgraph-neo4j     # borrar el contenedor
```

Cargar el grafo de ejemplo: copiar el contenido de `grafos/grafo_seed.cypher` y pegarlo
en el Neo4j Browser, o ver el método con `cypher-shell` en `grafos/README.md`.

> **Alternativas si no quieres Docker:**
> - **Neo4j Aura Free** (cloud, sin instalar nada): https://neo4j.com/cloud/aura-free/
> - **Neo4j Desktop** (app de escritorio): https://neo4j.com/download/ — incluye su propio Java.

### 2.b Usar Neo4j Desktop (en vez del contenedor)

> ⚠️ **Conflicto de puertos:** Desktop usa 7474/7687 igual que el contenedor.
> Si el contenedor está corriendo, detenlo primero: `docker stop travelgraph-neo4j`.

1. Neo4j Desktop → `New` → `Create project` → `Add` → **Local DBMS**.
   Nombre `TravelGraph`, **versión 5.x** (los scripts usan sintaxis Neo4j 5),
   define y anota una contraseña.
2. `Start` el DBMS → `Open` (abre el Browser).
3. En el Browser: ⚙ (abajo izq) → activar **"Enable multi statement query editor"**.
   Luego pegar el contenido completo de `grafos/grafo_seed.cypher` y ejecutar ▶.
   (O ejecutar bloque por bloque; cada bloque termina en `;`.)
4. Verificar: `MATCH (n) RETURN labels(n)[0] AS tipo, count(*) ORDER BY tipo;`
   → 1 Continente, 4 Pais, 7 Ciudad.
5. Para el grafo ampliado de visualización, repetir con `grafos/latam_combinado.cypher`.

Alternativa por terminal del DBMS (menú `...` → `Terminal`):
```bash
cypher-shell -u neo4j -p TU_CONTRASEÑA -f "/Users/bchavez/Grupo 8 - Bases de datos/grafos/grafo_seed.cypher"
```

> El visor web (`web/`) NO se conecta en vivo a Neo4j (usa `web/data.js`), así que
> funciona igual con Docker o con Desktop.

---

## 3. StarUML (modelado UML) — ya instalado

Es la herramienta CASE que pide el enunciado. **Solo diagramas de clases UML**
(prohibido entidad-relación).

- Crear los diagramas en `uml/conceptual.mdj` y `uml/relacional.mdj`.
- Exportar a PNG/PDF para incrustar en el informe: ver `uml/README.md`.

> La versión gratis muestra un aviso al exportar; es aceptable para el trabajo.
