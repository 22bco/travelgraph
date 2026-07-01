# b) Modelo conceptual

> 10 clases conceptuales (sin contar la clase de asociación). El diagrama
> **definitivo va en StarUML** (`uml/conceptual.mdj`), usando **diagrama de
> clases UML**. Acá está la descripción textual y un borrador en Mermaid para
> revisar rápido antes de pasarlo a StarUML.

## Clases y atributos

| # | Clase | Atributos principales (id en **negrita**) |
|---|-------|--------------------------------------------|
| 1 | **Continente** | **codigo**, nombre |
| 2 | **Pais** | **codigo** (ISO), nombre, idioma, moneda |
| 3 | **Ciudad** | **id**, nombre, latitud, longitud |
| 4 | **LugarTuristico** | **id**, nombre, descripcion, precioEntrada, horarios, actividades[], fotos[] |
| 5 | **Ruta** | **id**, distanciaKm, duracionHoras, costoUSD |
| 6 | **Categoria** | **id**, nombre, descripcion |
| 7 | **Usuario** | **id**, nombre, email, paisOrigen, fechaRegistro |
| 8 | **Itinerario** | **id**, titulo, fechaInicio, fechaFin |
| 9 | **Resena** | **id**, calificacion, comentario, fecha |
| 10 | **MedioTransporte** | **id**, nombre, tipo |

**Clase de asociación (no cuenta en el límite 8–10):**

- **ItinerarioLugar** — entre `Itinerario` y `LugarTuristico`: `dia`, `orden`, `notas`.

## Relaciones y cardinalidades

| Relación | Cardinalidad | Lectura |
|----------|--------------|---------|
| Continente — contiene — Pais | 1 : 0..* | un continente tiene muchos países |
| Pais — contiene — Ciudad | 1 : 0..* | un país tiene muchas ciudades |
| Ciudad — tiene — LugarTuristico | 1 : 0..* | una ciudad tiene muchos lugares |
| Ciudad — Ruta — Ciudad | 0..* : 0..* | rutas conectan ciudades (origen/destino) |
| Ruta — usa — MedioTransporte | 0..* : 1 | cada ruta usa un medio |
| LugarTuristico — clasificado en — Categoria | 0..* : 1 | cada lugar tiene una categoría |
| Usuario — crea — Itinerario | 1 : 0..* | un usuario arma muchos itinerarios |
| Itinerario — *(ItinerarioLugar)* — LugarTuristico | 0..* : 0..* | un itinerario incluye lugares con día/orden |
| Usuario — escribe — Resena | 1 : 0..* | un usuario escribe muchas reseñas |
| LugarTuristico — recibe — Resena | 1 : 0..* | un lugar recibe muchas reseñas |

## Borrador Mermaid (para revisar; el final es StarUML)

```mermaid
classDiagram
    class Continente { +codigo; +nombre }
    class Pais { +codigo; +nombre; +idioma; +moneda }
    class Ciudad { +id; +nombre; +latitud; +longitud }
    class LugarTuristico { +id; +nombre; +descripcion; +precioEntrada }
    class Ruta { +id; +distanciaKm; +duracionHoras; +costoUSD }
    class Categoria { +id; +nombre; +descripcion }
    class Usuario { +id; +nombre; +email; +paisOrigen; +fechaRegistro }
    class Itinerario { +id; +titulo; +fechaInicio; +fechaFin }
    class Resena { +id; +calificacion; +comentario; +fecha }
    class MedioTransporte { +id; +nombre; +tipo }

    Continente "1" --> "0..*" Pais : contiene
    Pais "1" --> "0..*" Ciudad : contiene
    Ciudad "1" --> "0..*" LugarTuristico : tiene
    Ciudad "0..*" --> "0..*" Ciudad : Ruta
    Ruta "0..*" --> "1" MedioTransporte : usa
    LugarTuristico "0..*" --> "1" Categoria : clasificado
    Usuario "1" --> "0..*" Itinerario : crea
    Itinerario "0..*" --> "0..*" LugarTuristico : ItinerarioLugar
    Usuario "1" --> "0..*" Resena : escribe
    LugarTuristico "1" --> "0..*" Resena : recibe
```

> **Importante:** en la entrega el diagrama debe estar hecho en **StarUML** y
> exportado como imagen. El Mermaid es solo para iterar rápido en equipo.
