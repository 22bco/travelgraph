# Guía paso a paso — Diagramas en StarUML

Objetivo: crear los dos diagramas de **clases UML** que exige el enunciado
(prohibido entidad-relación):
- `uml/conceptual.mdj` → modelo conceptual (punto b)
- `uml/relacional.mdj` → esquema relacional como diagrama de clases (punto d)

Usa como referencia exacta `docs/02_modelo_conceptual.md`, `relacional/esquema_texto.md`
y las imágenes en `diagramas/` (que ya tienen la forma final, hechas con Mermaid).

---

## A. Diagrama CONCEPTUAL (`conceptual.mdj`)

### Paso 1 — Crear el proyecto y el diagrama
1. Abre **StarUML** → `File > New`.
2. En el panel derecho (Model Explorer), clic derecho sobre `Model` →
   `Add Diagram > Class Diagram`. Renómbralo "Modelo Conceptual".

### Paso 2 — Crear las 10 clases
Desde la **Toolbox** (izquierda) arrastra un elemento **Class** al lienzo, una por
cada clase. Doble clic en el nombre para renombrar. Crea estas 10:

`Continente`, `Pais`, `Ciudad`, `LugarTuristico`, `Ruta`, `Categoria`,
`Usuario`, `Itinerario`, `Resena`, `MedioTransporte`

### Paso 3 — Agregar atributos a cada clase
Selecciona una clase → en la Toolbox aparece el botón **Attribute** (o clic derecho
sobre la clase → `Add > Attribute`). Escríbelos así (nombre : tipo). Marca el id
poniéndolo primero. Atributos (de `docs/02_modelo_conceptual.md`):

| Clase | Atributos |
|-------|-----------|
| Continente | codigo, nombre |
| Pais | codigo, nombre, idioma, moneda |
| Ciudad | id, nombre, latitud, longitud |
| LugarTuristico | id, nombre, descripcion, precioEntrada, horarios, actividades, fotos |
| Ruta | id, distanciaKm, duracionHoras, costoUSD |
| Categoria | id, nombre, descripcion |
| Usuario | id, nombre, email, paisOrigen, fechaRegistro |
| Itinerario | id, titulo, fechaInicio, fechaFin |
| Resena | id, calificacion, comentario, fecha |
| MedioTransporte | id, nombre, tipo |

### Paso 4 — Dibujar las asociaciones con multiplicidad
Desde la Toolbox usa **Association** (línea simple) y conecta las clases. Para poner
la multiplicidad: haz clic en la línea y, en cada extremo, edita el campo
`Multiplicity` (en el panel de propiedades, abajo) con `1`, `0..*`, etc.

| Desde | Hacia | Mult. origen → destino | Nombre |
|-------|-------|------------------------|--------|
| Continente | Pais | 1 → 0..* | contiene |
| Pais | Ciudad | 1 → 0..* | contiene |
| Ciudad | LugarTuristico | 1 → 0..* | tiene |
| LugarTuristico | Categoria | 0..* → 1 | clasificado |
| Usuario | Itinerario | 1 → 0..* | crea |
| Usuario | Resena | 1 → 0..* | escribe |
| LugarTuristico | Resena | 1 → 0..* | recibe |

### Paso 5 — Las dos clases de asociación (lo que más se evalúa)
**Ruta** y **ItinerarioLugar** no son entidades sueltas: representan una relación
con atributos. En StarUML se modelan como **Association Class**.

- **Ruta** (conecta dos `Ciudad`): la ruta es una relación de `Ciudad` consigo misma
  (origen y destino). Forma simple y clara:
  1. Crea la clase `Ruta` con sus atributos.
  2. Dibuja **dos** asociaciones desde `Ruta` hacia `Ciudad`, una etiquetada
     `origen` (0..* → 1) y otra `destino` (0..* → 1).
  3. Agrega también la asociación `Ruta → MedioTransporte` (0..* → 1, nombre "usa").

- **ItinerarioLugar** (entre `Itinerario` y `LugarTuristico`, con `dia`, `orden`, `notas`):
  1. Dibuja la asociación M:N `Itinerario` —— `LugarTuristico`.
  2. En la Toolbox usa **Association Class** (o crea la clase `ItinerarioLugar` y
     únela a la línea de asociación con un vínculo punteado).
  3. Atributos de `ItinerarioLugar`: dia, orden, notas.

> Recordatorio del enunciado: las clases de asociación **no cuentan** dentro del
> límite de 8–10 clases. Por eso el modelo tiene 10 clases + estas 2 de asociación.

### Paso 6 — (Opcional) Colorear por modelo de persistencia
Selecciona una clase → panel de propiedades → `Fill Color`. Usa el mismo código que
`diagramas/conceptual_colores.png`:
- 🔵 Azul: Continente, Pais, Ciudad, Ruta (grafos)
- 🟢 Verde: LugarTuristico, Itinerario (documental)
- 🟠 Naranjo: Usuario, Resena, Categoria, MedioTransporte (relacional)

### Paso 7 — Guardar y exportar
1. `File > Save` en `uml/conceptual.mdj`.
2. `File > Export Diagram As > PNG` (o PDF) → guarda `uml/conceptual.png`.

---

## B. Diagrama RELACIONAL (`relacional.mdj`)

Aquí las "clases" son **tablas**. Referencia: `relacional/esquema_texto.md` y
`diagramas/relacional.png`.

### Paso 1 — Nuevo Class Diagram "Modelo Relacional"
Igual que antes, agrega un Class Diagram nuevo.

### Paso 2 — Crear 4 tablas como Class
`Usuario`, `Resena`, `Categoria`, `MedioTransporte`. En los atributos, marca las
claves con estereotipos escribiéndolos en el nombre:

- `Usuario`: «PK» id_usuario, nombre, email «UNIQUE», pais_origen, fecha_registro
- `Resena`: «PK» id_resena, calificacion, comentario, fecha, «FK» id_usuario, lugar_id
- `Categoria`: «PK» id_categoria, nombre, descripcion
- `MedioTransporte`: «PK» id_medio, nombre, tipo

### Paso 3 — La FK como asociación
Dibuja una **Association** dirigida de `Resena` → `Usuario` (multiplicidad 0..* → 1),
etiquetada `id_usuario (FK)`. `Categoria` y `MedioTransporte` quedan como catálogos
sin FK entrante (es correcto; explícalo en la defensa: se enlazan con los otros
esquemas por id, no por FK relacional).

> Nota: `lugar_id` de `Resena` NO se dibuja como FK porque apunta a un documento de
> MongoDB (persistencia políglota), no a una tabla.

### Paso 4 — Guardar y exportar
`uml/relacional.mdj` y exporta `uml/relacional.png`.

---

## Checklist final
- [ ] `conceptual.mdj` con 10 clases + Ruta e ItinerarioLugar como clases de asociación
- [ ] Multiplicidades en todos los extremos
- [ ] `relacional.mdj` con las 4 tablas y la FK Resena→Usuario
- [ ] PNG exportados (`conceptual.png`, `relacional.png`) para pegar en el informe
- [ ] Verificar que es **diagrama de clases** (cajas con atributos), NO entidad-relación
