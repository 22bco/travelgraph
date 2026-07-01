### Actividad en Clases — MongoDB (Soluciones)

**Ramo:** Bases de Datos — UTFSM, Campus Santiago
**Profesor:** José Luis Martí Lara
**Tema:** Bases de Datos Documentales (MongoDB)
**Dataset:** `seriesEspanolas.json` (10 series + 2 que agregamos)

---

## ⚠️ Cosas a cachar antes de partir

1. **El dataset usa `_id`, no `id`.** Aunque el enunciado dice "id: 11", el JSON real usa `_id`. Usar `_id` para que calce con todo lo demás.
2. **Campos con tilde:** `capítulos`, `género`, `dirección`, `localizaciónPrincipal`. Hay que escribirlos **idénticos** (con tilde) o no encuentran nada.
3. **`anios` es inconsistente:** a veces es arreglo `[2015, 2016]` y a veces número suelto `2018`. Afecta las búsquedas por año.
4. **Trampa del PDF:** los ejemplos del profe traen comillas tipográficas (`"` `"` `"`). Esas **NO funcionan** en Mongo. Usar siempre comillas rectas `"` o `'`.
5. **Nombre de colección:** el enunciado pide llamarla `Españolas`, pero los ejemplos usan `db.seriesEspanolas`. Acá uso `seriesEspanolas` para ser consistente con las queries de ejemplo.

---

## Punto 1 — Agregar las dos series

```js
db.seriesEspanolas.insertMany([
  { _id: 11, nombreTitulo: 'La casa de papel' },
  { _id: 12, nombreTitulo: 'El ministerio del tiempo' }
])
```

> Error típico: cerrar con `]}` en vez de `])`. Se abre con `insertMany([` → se cierra con `]` (el arreglo) y `)` (la función).

---

## Punto 2 — Crear BD y colección (MongoDB Compass)

1. Crear base de datos **`Series`**.
2. Dentro, crear la colección **`Españolas`** (o `seriesEspanolas`).
3. Importar el archivo `seriesEspanolas.json` (con las 2 series agregadas) vía **ADD DATA → Import JSON**.

---

## Punto 3 — Consultas

**Datos de una serie por su id:**

```js
db.seriesEspanolas.find({ _id: 1 })
```

**Datos de una serie por su nombre:**

```js
db.seriesEspanolas.find({ nombreTitulo: "Mar de Plástico" })
```

**Series con una cantidad de capítulos dada (ej: 26):**

```js
db.seriesEspanolas.find({ "capítulos": 26 })
```

**Que tengan 26 capítulos O se hayan emitido en 2018 (`$or`):**

```js
db.seriesEspanolas.find({ $or: [ { "capítulos": 26 }, { anios: 2018 } ] })
```

> `anios: 2018` matchea tanto si el campo es el número `2018` como si es un arreglo que **contiene** 2018. Por eso funciona pese a la inconsistencia del dataset.

**Nombre "Allí Abajo" o "Presunto Culpable" — con `$or` y con `$in`:**

```js
// con $or
db.seriesEspanolas.find({ $or: [ { nombreTitulo: "Allí Abajo" }, { nombreTitulo: "Presunto Culpable" } ] })

// con $in (más corto, mismo resultado)
db.seriesEspanolas.find({ nombreTitulo: { $in: ["Allí Abajo", "Presunto Culpable"] } })
```

---

## Punto 4 — Proyección, orden y límite (sobre `capítulos: 26`)

**Id y nombre (proyección):**

```js
db.seriesEspanolas.find({ "capítulos": 26 }, { nombreTitulo: 1 })
```

> El segundo `{}` es la **proyección**: `1` = mostrar el campo. El `_id` sale siempre salvo que lo apagues.

**Solo el nombre (apagando `_id`):**

```js
db.seriesEspanolas.find({ "capítulos": 26 }, { _id: 0, nombreTitulo: 1 })
```

**Ordenado ascendente y descendente (`sort`):**

```js
db.seriesEspanolas.find({ "capítulos": 26 }, { _id: 0, nombreTitulo: 1 }).sort({ nombreTitulo: 1 })   // ascendente (A→Z)
db.seriesEspanolas.find({ "capítulos": 26 }, { _id: 0, nombreTitulo: 1 }).sort({ nombreTitulo: -1 })  // descendente (Z→A)
```

> `1` = ascendente, `-1` = descendente.

**Limitar a una sola serie (`limit`):**

```js
db.seriesEspanolas.find({ "capítulos": 26 }, { _id: 0, nombreTitulo: 1 }).sort({ nombreTitulo: 1 }).limit(1)
```

---

## 💡 Nota para practicar

Con `capítulos: 26` solo califica **Mar de Plástico**. Para ver el `sort` y `limit` trabajando con varios resultados, usar `capítulos: 13` (trae *Presunto Culpable* y *El Nudo*).

### Bonus — operadores extra para seguir practicando

```js
// Series con más de 50 capítulos
db.seriesEspanolas.find({ "capítulos": { $gt: 50 } })

// Series con capítulos entre 13 y 30
db.seriesEspanolas.find({ "capítulos": { $gte: 13, $lte: 30 } })

// Buscar dentro del arreglo de reparto
db.seriesEspanolas.find({ reparto: "Miquel Fernández" })

// Empieza con "El" (regex, ancla ^)
db.seriesEspanolas.find({ nombreTitulo: { $regex: /^El/ } })

// Contar cuántas series hay
db.seriesEspanolas.countDocuments()
```
