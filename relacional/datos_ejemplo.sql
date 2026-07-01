-- ============================================================
-- TravelGraph - Datos de ejemplo (INSERT)
-- Los lugar_id coinciden con los _id de documental/lugares_ejemplo.json
-- ============================================================

INSERT INTO Categoria (id_categoria, nombre, descripcion) VALUES
  (1, 'Naturaleza',    'Parques, montañas, lagos y reservas'),
  (2, 'Arqueológico',  'Ruinas y sitios históricos'),
  (3, 'Urbano',        'Miradores y atractivos de ciudad'),
  (4, 'Playa',         'Balnearios y costas');

INSERT INTO MedioTransporte (id_medio, nombre, tipo) VALUES
  (1, 'Avión', 'Aéreo'),
  (2, 'Bus',   'Terrestre'),
  (3, 'Tren',  'Terrestre'),
  (4, 'Auto',  'Terrestre'),
  (5, 'Ferry', 'Marítimo');

INSERT INTO Usuario (id_usuario, nombre, email, pais_origen, fecha_registro) VALUES
  (1, 'Camila Rojas',   'camila@example.com',  'Chile',     '2026-05-10'),
  (2, 'Diego Fuentes',  'diego@example.com',   'Perú',      '2026-05-22'),
  (3, 'Ana Silva',      'ana@example.com',     'Brasil',    '2026-06-01'),
  (4, 'Tomás Herrera',  'tomas@example.com',   'Argentina', '2026-06-15');

INSERT INTO Resena (id_resena, calificacion, comentario, fecha, id_usuario, lugar_id) VALUES
  (1, 5, 'Imperdible, vistas increíbles',        '2026-06-02', 1, 'lug-machu-picchu'),
  (2, 4, 'Hermoso pero mucha gente',             '2026-06-05', 2, 'lug-machu-picchu'),
  (3, 5, 'El trekking vale totalmente la pena',  '2026-06-07', 3, 'lug-torres-paine'),
  (4, 5, 'La mejor postal de Río',               '2026-06-09', 4, 'lug-cristo-redentor'),
  (5, 3, 'Lindo pero caro el acceso',            '2026-06-11', 1, 'lug-cristo-redentor'),
  (6, 4, 'Cerros con mucho color y arte',        '2026-06-12', 2, 'lug-cerros-valpo');
