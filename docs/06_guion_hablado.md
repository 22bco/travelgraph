# Guion hablado — Presentación (≤ 12 minutos)

Guion detallado con reparto por integrante, qué decir y las consultas a mostrar
en vivo. **Ojo:** el profesor elige quién expone, así que los 3 deben dominar
TODO; el reparto de abajo es para ensayar y repartir el peso.

> Antes de empezar: dejar **todo cargado y probado** (ver checklist al final).
> Para las demos del MODELO usar `grafos/grafo_seed.cypher` (el grafo formal).
> El visor web / dataset LATAM se muestran al final como "visualización extendida".

Convención: **P1**, **P2**, **P3** = integrantes 1, 2 y 3.

---

## 0:00 – 1:30 · Caso y consultas — **P1**
**Qué decir:**
> "Nuestro caso es *TravelGraph*, una plataforma de planificación de viajes. El
> mundo se organiza en Continente → País → Ciudad → Lugar turístico, las ciudades
> se conectan por rutas, y los usuarios arman itinerarios y dejan reseñas.
> Partimos de las consultas que el sistema debe responder y las agrupamos en tres
> familias: **de caminos** (¿cómo llego de A a B?), **de fichas** (¿qué tiene este
> lugar?) y **de agregación** (¿cuál es el mejor evaluado?). Esa separación es la
> que nos llevó a usar tres tipos de base de datos."

Mostrar: la diapositiva con las 3 familias de consultas (de `docs/01`).

---

## 1:30 – 3:30 · Modelo conceptual — **P1**
**Qué decir:**
> "Modelamos 10 clases en un diagrama de clases UML. Estas dos —Ruta e
> ItinerarioLugar— son clases de asociación: Ruta conecta dos ciudades y guarda
> distancia, duración y costo; ItinerarioLugar relaciona un itinerario con los
> lugares de cada día. El resto son entidades normales."

Mostrar: `uml/conceptual.png` (o el `.mdj` abierto en StarUML).
**Puntos a recalcar:** las multiplicidades y por qué Ruta/ItinerarioLugar son de
asociación (tienen atributos propios).

---

## 3:30 – 6:00 · El corte de los 3 modelos (lo que más pesa) — **P2**
**Qué decir:**
> "La regla del trabajo es que cada clase va a UN solo esquema. Lo decidimos según
> qué consulta resuelve mejor cada motor:
> - A **grafos (Neo4j)** van Continente, País, Ciudad y Ruta, porque las consultas
>   centrales son de **caminos**: el camino más corto entre dos ciudades es una
>   operación nativa del grafo, y en SQL sería un join recursivo carísimo.
> - A **documental (Mongo)** van LugarTurístico e Itinerario, porque tienen
>   **estructura variable**: una playa, un museo y un volcán guardan atributos
>   distintos; el documento se adapta sin columnas vacías.
> - A **relacional** van Usuario, Reseña, Categoría y MedioTransporte, porque
>   necesitan **integridad y agregaciones** (promedios, conteos).
> Y las tres bases se hablan por **identificadores**: una reseña en SQL guarda el
> lugar_id del documento en Mongo, un lugar en Mongo guarda el ciudadId del nodo en
> Neo4j. Eso es persistencia políglota."

Mostrar: el "mapa de IDs" de `docs/03_justificacion_split.md` y el diagrama
coloreado `diagramas/conceptual_colores.png` (azul/verde/naranjo = los 3 motores).

---

## 6:00 – 8:00 · Modelo relacional + demo SQL — **P2**
**Qué decir:**
> "En relacional tenemos Usuario, Reseña y los catálogos. Acá la consulta R2:
> promedio de calificación y número de reseñas por lugar."

**Demo en vivo (SQLite ya cargado):**
```sql
SELECT lugar_id, COUNT(*) AS total_resenas,
       ROUND(AVG(calificacion),2) AS promedio
FROM Resena GROUP BY lugar_id ORDER BY promedio DESC, lugar_id;
```
Resultado esperado: Torres del Paine 5.00, Machu Picchu 4.50, Cerros Valpo 4.00,
Cristo Redentor 4.00. **Decir:** "el AVG y el GROUP BY son justo lo que el modelo
relacional hace bien y el grafo o el documento no."

---

## 8:00 – 10:00 · Modelo documental + demo Mongo — **P3**
**Qué decir:**
> "Cada lugar es un documento. Fíjense que Torres del Paine guarda un objeto
> 'atributos' con circuitos y fauna, y una playa guardaría otros campos totalmente
> distintos. Eso en una tabla serían decenas de columnas vacías."

**Demo en vivo (mongosh, base `travelgraph`):**
```js
// D3 — lugares que ofrecen "trekking"
db.lugares.find({ actividades: "trekking" }, { nombre: 1, _id: 0 });
// D1 — ficha completa (mostrar la estructura anidada)
db.lugares.findOne({ _id: "lug-torres-paine" });
```
Resultado: Machu Picchu y Torres del Paine; y la ficha anidada completa.
**Decir:** "se lee el lugar entero de una sola vez, sin joins."

---

## 10:00 – 11:30 · Modelo de grafos + demo Neo4j — **P3**
**Qué decir:**
> "El grafo del modelo tiene continentes, países, ciudades y rutas. La consulta
> estrella es el camino más corto."

**Demo en vivo (Neo4j Browser, grafo `grafo_seed.cypher` cargado):**
```cypher
// G1 — camino más corto Santiago -> Río de Janeiro
MATCH (o:Ciudad {id:'stgo'}), (d:Ciudad {id:'rio'}),
      p = shortestPath((o)-[:RUTA*]->(d))
RETURN [c IN nodes(p) | c.nombre] AS recorrido, length(p) AS tramos;
```
Resultado: `["Santiago","Buenos Aires","Río de Janeiro"]`, 2 tramos.
**Decir:** "shortestPath es nativo; esto en SQL sería una consulta recursiva."

(Opcional, si sobra tiempo: mostrar el visor web en el navegador como
"visualización extendida" — el mapa de LATAM con sitios UNESCO y el buscador de
rutas. Aclarar que es material de apoyo, no el modelo formal.)

---

## 11:30 – 12:00 · Cierre — **P1**
**Qué decir:**
> "En resumen: un mismo caso, tres motores, cada clase donde rinde mejor, y todo
> conectado por identificadores. Elegir bien dónde vive cada dato es la decisión de
> diseño central de este trabajo."

---

## Preguntas probables del profesor (y respuesta corta)

- **"¿Por qué LugarTurístico no está en el grafo si tiene ciudad?"**
  → Está en Mongo por su estructura variable; el grafo solo guarda el `ciudadId`
  como referencia. El valor del lugar está en su contenido, no en sus conexiones.

- **"En la web/demo veo nodos Atracción y Región que no están en el modelo."**
  → Correcto: ese es un **dataset ampliado de visualización**, con un esquema más
  rico. El grafo del modelo evaluado es `grafo_seed.cypher` (Continente/País/
  Ciudad/Ruta). No altera el corte. (Está documentado en `docs/03`.)

- **"¿Los datos son reales?"**
  → Los sitios UNESCO sí (dataset de Wikidata, con coordenadas). Las
  distancias/duraciones/costos de las rutas son **estimados** (datos de ejemplo);
  el enunciado permite usar IA para los datos de los puntos f–i.

- **"¿Cómo se haría el join entre las tres bases en producción?"**
  → No hay join entre motores; la **aplicación** resuelve la referencia por id
  (ej.: toma el lugar_id de la reseña en SQL y busca el documento en Mongo).

- **"¿Por qué Ruta es clase de asociación?"**
  → Porque la relación Ciudad–Ciudad tiene atributos propios (distancia, duración,
  costo); no es una simple línea, es una entidad que reifica la relación.

---

## Checklist pre-presentación (correr en la máquina real)
- [ ] Neo4j arriba y `grafo_seed.cypher` cargado → probar G1.
- [ ] Mongo arriba y `seed.js` cargado → probar D3.
- [ ] SQLite con `esquema.sql` + `datos_ejemplo.sql` → probar R2.
- [ ] (Opcional) visor web sirviendo en :8080.
- [ ] `uml/conceptual.png` y `relacional.png` exportados y en el informe/diapos.
- [ ] PDF final subido al aula (lunes 20 jul, antes de 23:55).
- [ ] Los 3 integrantes presentes y capaces de exponer cualquier parte.
