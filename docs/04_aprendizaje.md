# Ruta de aprendizaje — Neo4j/Cypher, MongoDB/MQL y SQL

Guía para ir progresando con los tres sistemas del trabajo, usando **los datos
de este proyecto** como campo de práctica. La idea: subir de nivel resolviendo
consultas reales, no memorizando sintaxis.

> Regla de oro: por cada concepto nuevo, **escribe tú la consulta** sobre el
> grafo de Chile / la base Mongo / las tablas SQL antes de mirar la solución en
> los archivos `consultas_*`.

---

## 🟢 Neo4j + Cypher (el foco de hoy)

### Modelo mental
Un grafo es **nodos** (cosas) unidos por **relaciones** (verbos). En Cypher
"dibujas" el patrón que buscas con paréntesis y flechas:

```cypher
(ciudad:Ciudad)-[:TIENE]->(atraccion:Atraccion)
//  nodo          relación        nodo
```

### Niveles (practica con `grafos/consultas_chile.cypher`)

| Nivel | Qué dominar | Cláusulas clave |
|-------|-------------|-----------------|
| **1. Leer** | Encontrar y filtrar nodos | `MATCH`, `WHERE`, `RETURN`, `ORDER BY`, `LIMIT` |
| **2. Recorrer** | Saltar entre nodos, agrupar | patrones de varios saltos, `count()`, `collect()`, `WITH` |
| **3. Caminos** | Lo que hace ganar a los grafos | `shortestPath`, `[:RUTA*1..2]`, `reduce()` |
| **4. Escribir** | Crear/actualizar datos | `CREATE`, `MERGE`, `SET`, `DETACH DELETE` |
| **5. Patrones avanzados** | Consultas "de negocio" | `OPTIONAL MATCH`, `UNWIND`, `EXISTS {}`, índices |

### Ejercicios propuestos (resuélvelos tú)
1. ¿Qué atracciones de tipo *Aventura* hay y en qué ciudad?
2. ¿Cuántas atracciones tiene cada región? (ya está en 2.1, intenta sin mirar)
3. Camino más barato de Punta Arenas a San Pedro de Atacama.
4. Agrega una atracción nueva a Santiago con `MERGE` y enlázala con `:TIENE`.
5. ¿Existe ruta directa entre dos ciudades del sur sin pasar por Santiago?

### Por qué se entiende mejor "viéndolo"
Corre esto en el Neo4j Browser y arrastra los nodos: el grafo se explica solo.
```cypher
MATCH (r:Region {codigo:'AN'})-[:CONTIENE]->(c:Ciudad)-[:TIENE]->(a:Atraccion)
RETURN r, c, a;
```

### Recursos gratis
- **Neo4j GraphAcademy** (cursos oficiales, gratis con certificado): https://graphacademy.neo4j.com
- **Cypher Cheat Sheet**: https://neo4j.com/docs/cypher-cheat-sheet/
- **Sandbox online** (sin instalar): https://sandbox.neo4j.com

---

## 🍃 MongoDB + MQL

### Modelo mental
No hay tablas ni joins: guardas **documentos** (JSON) que contienen todo lo que
necesitas leer junto. Consultas con `db.coleccion.find(filtro, proyección)`.

### Niveles (practica con `documental/consultas_mql.js`)

| Nivel | Qué dominar | Operadores clave |
|-------|-------------|------------------|
| **1. Buscar** | Filtrar y proyectar campos | `find`, `findOne`, proyección `{campo:1}` |
| **2. Operadores** | Comparar y combinar | `$gt`, `$in`, `$and`, `$or`, `$regex` |
| **3. Anidado** | Entrar a sub-documentos y arrays | `"campo.subcampo"`, match dentro de arrays |
| **4. Agregación** | El "GROUP BY" de Mongo | `aggregate`, `$match`, `$group`, `$sort`, `$unwind` |
| **5. Modelado** | Embeber vs referenciar | cuándo anidar y cuándo guardar un `id` externo |

### Ejercicios propuestos
1. Lugares con `precioEntrada.valor` mayor a 0.
2. Lugares cuyas `actividades` incluyan "kayak".
3. Con `aggregate`: promedio de `precioEntrada.valor` por `categoriaId`.
4. Del itinerario de un usuario, sacar solo los `lugarId` de cada día (`$unwind`).

### Recursos gratis
- **MongoDB University** (gratis): https://learn.mongodb.com
- **Compass** (GUI para ver y consultar): muy útil para entender la estructura.

---

## 🔵 SQL (modelo relacional)

### Modelo mental
Datos en **tablas** con filas y columnas; las relaciones se arman con **JOIN**
sobre claves. Fuerte para integridad y agregaciones.

### Niveles (practica con `relacional/consultas.sql`)

| Nivel | Qué dominar | Cláusulas clave |
|-------|-------------|-----------------|
| **1. Seleccionar** | Filtrar y ordenar | `SELECT`, `WHERE`, `ORDER BY` |
| **2. Agregar** | Resumir datos | `COUNT`, `AVG`, `SUM`, `GROUP BY`, `HAVING` |
| **3. Combinar** | Unir tablas | `JOIN`, `LEFT JOIN` |
| **4. Subconsultas** | Consultas dentro de consultas | subqueries, `CTE` (`WITH`) |
| **5. Diseño** | Normalización y claves | PK, FK, índices, normalización |

### Ejercicios propuestos
1. Usuarios registrados después del 1 de junio de 2026.
2. Lugar con mejor promedio de calificación (`GROUP BY` + `ORDER BY`).
3. Cantidad de reseñas por usuario (`JOIN` + `GROUP BY`).

### Recursos gratis
- **SQLBolt** (interactivo): https://sqlbolt.com
- **Mode SQL Tutorial**: https://mode.com/sql-tutorial

---

## 🧭 Cómo lo conectamos en el trabajo (lo más valioso para aprender)

Lo potente de este proyecto es ver **por qué cada dato vive en la base que mejor
lo resuelve** (ver `docs/03_justificacion_split.md`):

- Una *pregunta de camino* ("¿cómo llego de A a B?") → **grafo**.
- Una *ficha completa con datos variables* → **documento**.
- Un *promedio o conteo con integridad* → **relacional**.

Si entiendes **cuándo usar cada uno**, ya estás pensando como ingeniero/a de
datos, que es justo lo que evalúa el ramo.

## Plan sugerido para esta semana
1. **Hoy:** clase de Neo4j → cargar `chile_turismo.cypher`, jugar con
   `consultas_chile.cypher` niveles 1–3.
2. **Día 2:** Mongo → cargar `seed.js`, hacer los ejercicios MQL.
3. **Día 3:** SQL → correr `esquema.sql` + `datos_ejemplo.sql`, ejercicios.
4. **Día 4:** repasar la justificación del corte y armar el guión de presentación.
