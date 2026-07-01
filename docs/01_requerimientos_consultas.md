# a) Requerimientos — listado de consultas

> El enunciado pide partir de las **consultas** que el sistema debe resolver.
> De aquí sale el modelo conceptual (punto b) y la justificación del corte (c).
> Cada consulta está marcada con el modelo que la resuelve, para que el corte
> quede trazable.

## Grafos (Neo4j) — la red de destinos y rutas

- **G1.** ¿Cuál es el **camino más corto** (en cantidad de rutas / en horas) para
  ir de una ciudad A a una ciudad B? *(ej.: Santiago → Río de Janeiro)*
- **G2.** ¿Qué **ciudades** pertenecen a un país? ¿Y a un continente completo?
- **G3.** Desde una ciudad, ¿qué destinos son **alcanzables en a lo más N rutas**?
  *(ej.: a dónde puedo llegar desde Cusco con máximo 2 conexiones)*
- **G4.** ¿Qué **rutas conectan dos países** y con qué medio de transporte?

## Documental (Mongo) — fichas de lugares e itinerarios

- **D1.** Obtener la **ficha completa** de un lugar turístico (descripción, fotos,
  horarios, actividades, precio de entrada).
- **D2.** Buscar lugares de una **categoría** con cierto criterio
  *(ej.: lugares de tipo "playa" con entrada gratuita)*.
- **D3.** Listar lugares que ofrecen una **actividad** específica
  *(ej.: que tengan "trekking" entre sus actividades)*.
- **D4.** Obtener el **itinerario** de un usuario con todos sus días y los lugares
  planificados en cada día.

## Relacional (SQL) — usuarios, reseñas y catálogos

- **R1.** Listar los **usuarios** registrados, filtrando por país de origen o por
  fecha de registro.
- **R2.** **Promedio de calificación** y **número de reseñas** por lugar turístico.
- **R3.** **Top categorías** mejor evaluadas (promedio de calificación de las
  reseñas de los lugares de cada categoría).
- **R4.** Todas las **reseñas de un usuario**, ordenadas por fecha.

## Consultas que cruzan modelos (mostrar en la presentación)

> Útiles para defender la *persistencia políglota* (que las 3 bases conversan por IDs).

- **X1.** Dado un lugar turístico (Mongo), traer su ciudad y país (Neo4j) y el
  promedio de sus reseñas (SQL).
- **X2.** Para un itinerario (Mongo), calcular la ruta más corta entre sus
  ciudades (Neo4j).
