// ============================================================
// TravelGraph - Carga de datos en MongoDB
// Uso:
//   mongosh travelgraph documental/seed.js
// (o pegar en mongosh / MongoDB Compass)
// ============================================================

db = db.getSiblingDB("travelgraph");

db.lugares.drop();
db.itinerarios.drop();

// --- Colección lugares (LugarTuristico) ---
db.lugares.insertMany([
  {
    _id: "lug-machu-picchu",
    nombre: "Machu Picchu",
    ciudadId: "cusco",
    categoriaId: 2,
    descripcion: "Ciudadela inca del siglo XV en los Andes peruanos.",
    precioEntrada: { moneda: "USD", valor: 45 },
    horarios: { lunes_domingo: "06:00-17:30", notas: "Entrada por turnos" },
    actividades: ["trekking", "fotografía", "tour guiado"],
    fotos: ["machupicchu_1.jpg", "machupicchu_2.jpg"],
    atributos: { altitudMsnm: 2430, patrimonioUnesco: true, dificultadAcceso: "media" }
  },
  {
    _id: "lug-torres-paine",
    nombre: "Parque Nacional Torres del Paine",
    ciudadId: "puerto-natales",
    categoriaId: 1,
    descripcion: "Parque con montañas, glaciares y lagos en la Patagonia chilena.",
    precioEntrada: { moneda: "CLP", valor: 35400 },
    horarios: { temporada_alta: "08:00-20:00", temporada_baja: "08:30-17:30" },
    actividades: ["trekking", "kayak", "avistamiento de fauna", "camping"],
    fotos: ["torres_1.jpg"],
    atributos: { circuitos: ["W", "O"], dificultadAcceso: "alta", faunaDestacada: ["guanaco", "puma", "cóndor"] }
  },
  {
    _id: "lug-cristo-redentor",
    nombre: "Cristo Redentor",
    ciudadId: "rio",
    categoriaId: 3,
    descripcion: "Estatua art déco sobre el cerro Corcovado.",
    precioEntrada: { moneda: "BRL", valor: 90 },
    horarios: { lunes_domingo: "08:00-19:00" },
    actividades: ["mirador", "fotografía", "tren del Corcovado"],
    fotos: ["cristo_1.jpg", "cristo_2.jpg"],
    atributos: { alturaMetros: 38, accesos: ["tren", "van", "escaleras"] }
  },
  {
    _id: "lug-cerros-valpo",
    nombre: "Cerros de Valparaíso",
    ciudadId: "valpo",
    categoriaId: 3,
    descripcion: "Barrios patrimoniales con arte urbano y ascensores históricos.",
    precioEntrada: { moneda: "CLP", valor: 0 },
    horarios: { acceso: "libre" },
    actividades: ["city tour", "arte urbano", "ascensores"],
    fotos: ["valpo_1.jpg"],
    atributos: { entradaGratuita: true, ascensoresHistoricos: ["Concepción", "Reina Victoria"] }
  },
  {
    _id: "lug-copacabana",
    nombre: "Playa de Copacabana",
    ciudadId: "rio",
    categoriaId: 4,
    descripcion: "Playa urbana emblemática de Río de Janeiro, de acceso libre.",
    precioEntrada: { moneda: "BRL", valor: 0 },
    horarios: { acceso: "libre" },
    actividades: ["sol y playa", "vóleibol", "caminata"],
    fotos: ["copacabana_1.jpg"],
    atributos: { entradaGratuita: true, largoMetros: 4000, oleaje: "moderado" }
  }
]);

// --- Colección itinerarios (Itinerario) ---
db.itinerarios.insertMany([
  {
    _id: "itin-001",
    usuarioId: 1,
    titulo: "Sudamérica en 10 días",
    fechaInicio: "2026-07-01",
    fechaFin: "2026-07-10",
    dias: [
      { dia: 1, fecha: "2026-07-01", ciudadId: "cusco",          lugares: [{ lugarId: "lug-machu-picchu",   orden: 1, notas: "Reservar turno 06:00" }] },
      { dia: 4, fecha: "2026-07-04", ciudadId: "rio",            lugares: [{ lugarId: "lug-cristo-redentor", orden: 1, notas: "Ir temprano" }] },
      { dia: 8, fecha: "2026-07-08", ciudadId: "puerto-natales", lugares: [{ lugarId: "lug-torres-paine",    orden: 1, notas: "Ropa de lluvia" }] }
    ]
  },
  {
    _id: "itin-002",
    usuarioId: 2,
    titulo: "Escapada a Valparaíso",
    fechaInicio: "2026-08-15",
    fechaFin: "2026-08-16",
    dias: [
      { dia: 1, fecha: "2026-08-15", ciudadId: "valpo", lugares: [{ lugarId: "lug-cerros-valpo", orden: 1, notas: "Tour de murales" }] }
    ]
  }
]);

print("Cargados: " + db.lugares.countDocuments() + " lugares, " +
      db.itinerarios.countDocuments() + " itinerarios.");
