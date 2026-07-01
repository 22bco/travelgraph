// ============================================================
// g) Consultas MQL (MongoDB Query Language) + respuesta de ejemplo
// Base: travelgraph   Colecciones: lugares, itinerarios
// Ejecutar en mongosh:  mongosh travelgraph
// ============================================================

// ------------------------------------------------------------
// D1. Ficha completa de un lugar turístico.
// ------------------------------------------------------------
db.lugares.findOne({ _id: "lug-machu-picchu" });

/* Respuesta esperada (resumen):
{
  _id: "lug-machu-picchu",
  nombre: "Machu Picchu",
  ciudadId: "cusco",
  categoriaId: 2,
  precioEntrada: { moneda: "USD", valor: 45 },
  actividades: [ "trekking", "fotografía", "tour guiado" ],
  atributos: { altitudMsnm: 2430, patrimonioUnesco: true, dificultadAcceso: "media" }
}
*/


// ------------------------------------------------------------
// D2. Lugares de categoría "Playa" (4) con entrada gratuita.
// ------------------------------------------------------------
db.lugares.find(
  { categoriaId: 4, "precioEntrada.valor": 0 },
  { nombre: 1, ciudadId: 1, "precioEntrada.valor": 1 }
);

/* Respuesta esperada:
{ _id: "lug-copacabana", nombre: "Playa de Copacabana", ciudadId: "rio", precioEntrada: { valor: 0 } }
*/


// ------------------------------------------------------------
// D3. Lugares que ofrecen la actividad "trekking".
// ------------------------------------------------------------
db.lugares.find(
  { actividades: "trekking" },
  { nombre: 1, actividades: 1 }
);

/* Respuesta esperada:
{ _id: "lug-machu-picchu", nombre: "Machu Picchu", actividades: [ "trekking", ... ] }
{ _id: "lug-torres-paine", nombre: "Parque Nacional Torres del Paine", actividades: [ "trekking", ... ] }
*/


// ------------------------------------------------------------
// D4. Itinerario de un usuario con todos sus días y lugares.
// ------------------------------------------------------------
db.itinerarios.find(
  { usuarioId: 1 },
  { titulo: 1, "dias.dia": 1, "dias.ciudadId": 1, "dias.lugares.lugarId": 1 }
);

/* Respuesta esperada (resumen):
{
  _id: "itin-001",
  titulo: "Sudamérica en 10 días",
  dias: [
    { dia: 1, ciudadId: "cusco",          lugares: [ { lugarId: "lug-machu-picchu" } ] },
    { dia: 4, ciudadId: "rio",            lugares: [ { lugarId: "lug-cristo-redentor" } ] },
    { dia: 8, ciudadId: "puerto-natales", lugares: [ { lugarId: "lug-torres-paine" } ] }
  ]
}
*/


// ------------------------------------------------------------
// Extra (agregación): contar lugares por categoría.
// ------------------------------------------------------------
db.lugares.aggregate([
  { $group: { _id: "$categoriaId", total: { $sum: 1 } } },
  { $sort: { total: -1 } }
]);

/* Respuesta esperada:
{ _id: 3, total: 2 }   // Urbano
{ _id: 1, total: 1 }   // Naturaleza
{ _id: 2, total: 1 }   // Arqueológico
*/
