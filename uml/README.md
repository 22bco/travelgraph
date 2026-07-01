# Diagramas UML (StarUML)

El enunciado exige **herramienta CASE** (StarUML) y **solo diagramas de clases
UML**. No se aceptan diagramas entidad-relación.

## Diagramas a entregar

| Archivo | Diagrama | Punto |
|---------|----------|-------|
| `conceptual.mdj` | Modelo conceptual completo (10 clases + clase de asociación) | b |
| `relacional.mdj` | Esquema relacional como diagrama de clases (Usuario, Resena, Categoria, MedioTransporte) | d |

> Los `.mdj` se crean dentro de StarUML (Archivo → Guardar en esta carpeta).
> La descripción de qué dibujar está en `docs/02_modelo_conceptual.md` y
> `relacional/esquema_texto.md`.

## Cómo armar el diagrama conceptual en StarUML

1. Abrir StarUML → nuevo proyecto.
2. En el explorador, agregar un **Class Diagram**.
3. Crear una **Class** por cada clase de `docs/02_modelo_conceptual.md` con sus
   atributos.
4. Conectar con **Association**; en cada extremo poner la **multiplicidad**
   (1, 0..*, etc.) haciendo doble clic en el extremo de la línea.
5. Para `ItinerarioLugar` usar una **Association Class** (clase colgando de la
   asociación Itinerario–LugarTuristico).

## Cómo exportar a imagen (para el informe PDF)

- **Archivo → Export Diagram As → PNG** (o PDF).
- Repetir para cada diagrama y guardarlos en esta carpeta (ej. `conceptual.png`,
  `relacional.png`) para incrustarlos en el documento final.

## Diagrama relacional

Igual que arriba, pero las "clases" son las **tablas**: cada tabla es una Class
con sus columnas; las **FK** se representan como asociaciones dirigidas
(`Resena → Usuario`). Indicar PK/FK en el nombre del atributo
(ej. `«PK» id_usuario`, `«FK» id_usuario`).
