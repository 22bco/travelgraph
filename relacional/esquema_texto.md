# d) Esquema relacional — formato texto

> Transformación conceptual → relacional para las clases asignadas al modelo
> relacional: **Usuario, Resena, Categoria, MedioTransporte**.
> El diagrama de clases UML equivalente va en `uml/relacional.mdj` (StarUML).

## Notación

`Tabla(PK, atributos…, FK → TablaReferida)` — PK subrayada conceptualmente,
FK indicada con flecha.

## Esquema

```
Categoria( id_categoria, nombre, descripcion )
    PK: id_categoria

MedioTransporte( id_medio, nombre, tipo )
    PK: id_medio

Usuario( id_usuario, nombre, email, pais_origen, fecha_registro )
    PK: id_usuario
    UNIQUE: email

Resena( id_resena, calificacion, comentario, fecha,
        id_usuario → Usuario, lugar_id )
    PK: id_resena
    FK: id_usuario → Usuario(id_usuario)
    lugar_id: referencia lógica al documento LugarTuristico en MongoDB (no es FK)
```

## Notas de la transformación (lo que se explica en la defensa)

- **Categoria** y **MedioTransporte** son catálogos: pasan directo a tabla con su
  PK propia.
- **Usuario** pasa directo; `email` queda como clave única.
- **Resena**: la asociación 1:N `Usuario → Resena` se resuelve con la FK
  `id_usuario` en la tabla del lado N (Resena). La asociación con
  `LugarTuristico` **no** es FK relacional porque ese lado vive en Mongo: se
  guarda `lugar_id` como referencia lógica (persistencia políglota).
- No hay relaciones M:N dentro del sub-esquema relacional, así que no se generan
  tablas intermedias acá. (Las M:N del modelo completo, como Itinerario↔Lugar,
  quedaron en el lado documental/grafos.)

## Mapeo conceptual → relacional

| Clase conceptual | Tabla | Observación |
|------------------|-------|-------------|
| Usuario | `Usuario` | directo |
| Resena | `Resena` | + FK `id_usuario`, + ref lógica `lugar_id` |
| Categoria | `Categoria` | catálogo |
| MedioTransporte | `MedioTransporte` | catálogo |
