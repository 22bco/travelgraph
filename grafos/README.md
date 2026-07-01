# Modelo de grafos (Neo4j)

## Levantar Neo4j con Docker

```bash
docker run -d \
  --name travelgraph-neo4j \
  -p 7474:7474 -p 7687:7687 \
  -e NEO4J_AUTH=neo4j/travel2026 \
  neo4j:5
```

- Browser: http://localhost:7474 — usuario `neo4j`, clave `travel2026`

## Cargar el grafo

> **¿Cuál es el grafo del modelo formal?** `grafo_seed.cypher` es el grafo que
> corresponde al modelo conceptual evaluado (clases Continente, País, Ciudad,
> Ruta). Los archivos `chile_turismo.cypher`, `latam_capitales.cypher` y
> `latam_combinado.cypher` son **datasets ampliados de visualización/práctica**
> (agregan labels Region/Atraccion que NO forman parte del corte evaluado; ver
> `docs/03_justificacion_split.md`).

**Opción A — Neo4j Browser (más fácil):** abrir http://localhost:7474, pegar el
contenido de `grafo_seed.cypher` y ejecutar. Luego pegar consultas de
`consultas.cypher` una por una.

**Opción B — cypher-shell desde el contenedor:**

```bash
docker cp grafo_seed.cypher travelgraph-neo4j:/seed.cypher
docker exec -it travelgraph-neo4j \
  cypher-shell -u neo4j -p travel2026 -f /seed.cypher
```

## Visualizar el grafo completo (útil para screenshots de la presentación)

```cypher
MATCH (n)-[r]->(m) RETURN n, r, m;
```

## Modelo del grafo

- `(:Continente)-[:CONTIENE]->(:Pais)-[:CONTIENE]->(:Ciudad)`
- `(:Ciudad)-[:RUTA {medioId, distanciaKm, duracionHoras, costoUSD}]->(:Ciudad)`

`medioId` enlaza con la tabla `MedioTransporte` del modelo relacional
(1=Avión, 2=Bus, 3=Tren).
