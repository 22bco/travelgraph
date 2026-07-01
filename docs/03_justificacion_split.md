# c) Justificación del corte: ¿qué clase va a qué modelo?

> Este es **el punto que más pesa en la nota**. Regla del enunciado: *cada clase
> conceptual pertenece a UN solo esquema*. Abajo, la asignación y el argumento
> de por qué cada una calza con su modelo y NO con los otros.

## Resumen del corte

| Clase | Modelo | Clave de la decisión |
|-------|--------|----------------------|
| Continente | **Grafos** | nodo de la jerarquía geográfica |
| Pais | **Grafos** | nodo de la jerarquía geográfica |
| Ciudad | **Grafos** | nodo conectado por rutas |
| Ruta | **Grafos** | es una *relación* entre ciudades, con propiedades |
| LugarTuristico | **Documental** | atributos heterogéneos + anidados |
| Itinerario | **Documental** | documento variable, se lee como unidad |
| Usuario | **Relacional** | entidad estructurada, integridad |
| Resena | **Relacional** | requiere agregaciones (AVG, COUNT) |
| Categoria | **Relacional** | catálogo tabular fijo |
| MedioTransporte | **Relacional** | catálogo tabular fijo |

## Grafos (Neo4j): Continente, Pais, Ciudad, Ruta

**Por qué SÍ grafos:** las consultas centrales del sistema (G1–G4) son
*recorridos*: camino más corto entre ciudades, alcanzabilidad en N saltos,
agrupación por continente/país. En un grafo, `Ruta` es una **arista con
propiedades** (`distanciaKm`, `duracionHoras`, `costoUSD`) y el camino más corto
es una operación nativa (`shortestPath`).

**Por qué NO relacional:** resolver "camino más corto" en SQL exige *joins
recursivos* (CTE recursivas) que escalan mal y son difíciles de leer. La
jerarquía Continente→País→Ciudad sería una cadena de tablas con FKs y joins
múltiples.

**Por qué NO documental:** un documento no representa bien una red de conexiones
arbitrarias entre nodos; los recorridos requerirían múltiples lecturas y lógica
en la aplicación.

## Documental (Mongo): LugarTuristico, Itinerario

**Por qué SÍ documental:** un `LugarTuristico` tiene **atributos que varían según
su tipo** — una playa tiene "actividades acuáticas", un museo tiene "colecciones",
un volcán tiene "altitud" y "dificultad". Más fotos, horarios por día y listas
anidadas. Eso es un **esquema flexible**, y se consume como una **unidad
completa** (la ficha del lugar). El `Itinerario` es un documento con días, y
dentro de cada día una lista de lugares y notas; su tamaño y forma varían por
viaje.

**Por qué NO relacional:** modelar atributos variables en tablas obliga a
esquemas dispersos (muchas columnas NULL) o a tablas EAV (entidad-atributo-valor)
incómodas; los horarios y actividades anidadas requerirían tablas hijas y joins
solo para reconstruir una ficha.

**Por qué NO grafos:** el valor del lugar/itinerario no está en sus conexiones
sino en su **contenido**; no se hacen recorridos sobre ellos.

## Relacional: Usuario, Resena, Categoria, MedioTransporte

**Por qué SÍ relacional:** son datos **estructurados y estables**, con
**integridad referencial** (una reseña pertenece a un usuario y a un lugar) y
necesidad de **agregaciones** (R2: promedio de calificación por lugar; R3: top
categorías). `Categoria` y `MedioTransporte` son **catálogos** clásicos.

**Por qué NO documental/grafos:** no tienen estructura variable ni se navegan por
relaciones; las agregaciones SQL (`AVG`, `COUNT`, `GROUP BY`) son la herramienta
natural y eficiente.

## Cómo conversan las 3 bases (persistencia políglota)

Las clases viven en bases distintas pero se enlazan por **identificadores**:

- `LugarTuristico` (Mongo) guarda `ciudadId` → nodo `Ciudad` en Neo4j.
- `LugarTuristico` (Mongo) guarda `categoriaId` → fila `Categoria` en SQL.
- `Resena` (SQL) guarda `usuario_id` (FK interna) y `lugar_id` → documento en Mongo.
- `Itinerario` (Mongo) guarda `usuarioId` → fila `Usuario` en SQL y `lugarId[]` → docs en Mongo.
- La arista `RUTA` (Neo4j) guarda `medioId` → fila `MedioTransporte` en SQL.

> Esta diapositiva (el "mapa de IDs") suele ser la que más convence en la
> presentación: muestra que el corte fue intencional y consistente.

## Datasets de visualización (NO forman parte del corte evaluado)

Para la demo y el visor web se cargaron en Neo4j datasets **ampliados** de Chile
y LATAM (`grafos/chile_turismo.cypher`, `grafos/latam_combinado.cypher`). Esos
datasets usan un esquema propio más rico —con labels `Region` y `Atraccion`— que
**no corresponde** al modelo conceptual de 10 clases y se sale de la regla "una
clase, un esquema". Son material de apoyo para que el mapa/grafo se vea completo.

**El grafo que corresponde al modelo formal es `grafos/grafo_seed.cypher`**, con
exactamente las clases asignadas a grafos: `Continente`, `Pais`, `Ciudad` y la
relación `Ruta`. Ahí `LugarTuristico` NO aparece como nodo (vive en Mongo, como
manda el corte). En la presentación, la parte de grafos del **modelo** se muestra
con `grafo_seed.cypher`; los datasets ampliados se presentan, si acaso, como
"visualización extendida", dejando claro que no alteran el corte.
