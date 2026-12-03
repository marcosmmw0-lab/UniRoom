-- =============================================================
--  UniRoom · Script 2 de 4: DATOS DE EJEMPLO
--  Son los mismos datos que muestra la app (mismos id).
--  Contraseña de todos los usuarios de prueba: 123456
-- =============================================================
USE uniroom;

-- -------------------------------------------------------------
-- Catálogos
-- -------------------------------------------------------------
INSERT INTO universidades (id, nombre, siglas, campus, ciudad, entidad, latitud, longitud) VALUES
 (1, 'Universidad Autónoma de Nuevo León',      'UANL', 'Ciudad Universitaria',      'San Nicolás de los Garza', 'Nuevo León',       25.725800, -100.312700),
 (2, 'Tecnológico de Monterrey',                'Tec',  'Campus Monterrey',          'Monterrey',                'Nuevo León',       25.651400, -100.289500),
 (3, 'Universidad de Monterrey',                'UDEM', 'Campus San Pedro',          'San Pedro Garza García',   'Nuevo León',       25.661000, -100.420400),
 (4, 'Universidad Nacional Autónoma de México', 'UNAM', 'Ciudad Universitaria (CU)', 'Ciudad de México',         'Ciudad de México', 19.332000,  -99.187000),
 (5, 'Universidad de Guadalajara',              'UdeG', 'CUCEI',                     'Guadalajara',              'Jalisco',          20.656600, -103.325300);

INSERT INTO categorias (id, clave, nombre, icono) VALUES
 (1, 'departamento', 'Departamentos', 'apartment_outlined'),
 (2, 'habitacion',   'Habitaciones',  'bed_outlined'),
 (3, 'casa',         'Casas',         'home_outlined'),
 (4, 'roomie',       'Roomies',       'people_outline');

INSERT INTO servicios (id, nombre, icono) VALUES
 (1,  'Wi-Fi',              'wifi'),
 (2,  'Agua',               'water_drop_outlined'),
 (3,  'Luz',                'bolt_outlined'),
 (4,  'Gas',                'local_fire_department_outlined'),
 (5,  'Lavandería',         'local_laundry_service_outlined'),
 (6,  'Estacionamiento',    'local_parking_outlined'),
 (7,  'Cocina equipada',    'kitchen_outlined'),
 (8,  'Aire acondicionado', 'ac_unit'),
 (9,  'Seguridad 24/7',     'shield_outlined'),
 (10, 'Acepta mascotas',    'pets_outlined'),
 (11, 'Limpieza semanal',   'cleaning_services_outlined');

-- -------------------------------------------------------------
-- Usuarios  (SHA2 solo para la práctica; en producción usar bcrypt)
-- -------------------------------------------------------------
INSERT INTO usuarios (id, nombre, apellidos, correo, contrasena_hash, telefono, tipo, universidad_id, verificado) VALUES
 (1, 'Ana',     'García Torres',   'ana.garcia@uanl.edu.mx',      SHA2('123456', 256), '8112345678', 'estudiante', 1,    TRUE),
 (2, 'Luis',    'Martínez Ruiz',   'luis.martinez@gmail.com',     SHA2('123456', 256), '5512345678', 'rentador',   NULL, TRUE),
 (3, 'Mariana', 'López Garza',     'mariana.lopez@gmail.com',     SHA2('123456', 256), '8187654321', 'rentador',   NULL, TRUE),
 (4, 'Carlos',  'Ramírez Soto',    'carlos.ramirez@uanl.edu.mx',  SHA2('123456', 256), '8111122233', 'estudiante', 1,    TRUE),
 (5, 'Sofía',   'Hernández Vela',  'sofia.hernandez@uanl.edu.mx', SHA2('123456', 256), '8144455566', 'estudiante', 1,    FALSE),
 (6, 'Jorge',   'Treviño Cantú',   'jorge.trevino@gmail.com',     SHA2('123456', 256), '3312345678', 'rentador',   NULL, TRUE);

-- -------------------------------------------------------------
-- Propiedades
-- -------------------------------------------------------------
INSERT INTO propiedades
 (id, rentador_id, categoria_id, titulo, descripcion, direccion, colonia, ciudad, entidad, latitud, longitud,
  precio_mensual, deposito, habitaciones, banos, metros2, amueblado, acepta_compartida, max_roomies, paleta,
  calificacion, num_resenas, fecha_publicacion) VALUES
 (1, 3, 1, 'Depa cerca de la UANL',
  'Departamento iluminado a 5 minutos caminando de Ciudad Universitaria. Edificio con acceso controlado, cocina integral y área de lavado. Ideal para uno o dos estudiantes.',
  'Av. Pedro de Alba 315', 'Anáhuac', 'Monterrey', 'Nuevo León', 25.723000, -100.308000,
  4900, 4900, 2, 1, 55, TRUE, TRUE, 2, 0, 4.7, 23, '2026-11-20 10:00:00'),
 (2, 3, 2, 'Habitación amueblada',
  'Habitación privada en casa familiar, con cama matrimonial, escritorio y closet. Servicios incluidos. Ruta de camión directa a la UANL.',
  'Calle Morelos 1204', 'Centro', 'Guadalupe', 'Nuevo León', 25.677000, -100.256000,
  2800, 1500, 1, 1, 18, TRUE, FALSE, 1, 2, 4.5, 11, '2026-11-25 10:00:00'),
 (3, 2, 1, 'Depa amueblado cerca de CU',
  'Departamento amueblado a 10 minutos de Ciudad Universitaria. Cuenta con escritorio de estudio, internet de fibra óptica y vigilancia. Cerca del Metrobús y supermercados.',
  'Av. Copilco 180', 'Copilco Universidad', 'Coyoacán', 'Ciudad de México', 19.342000, -99.180000,
  5200, 5200, 1, 1, 42, TRUE, FALSE, 1, 1, 4.8, 31, '2026-11-18 10:00:00'),
 (4, 6, 3, 'Casa para roomies cerca del Tec',
  'Casa de dos plantas con 4 recámaras, patio y cochera. Perfecta para compartir: cada roomie tiene su recámara y comparten sala, cocina y lavandería.',
  'Calle Junco de la Vega 2410', 'Roma', 'Monterrey', 'Nuevo León', 25.648000, -100.295000,
  12000, 12000, 4, 3, 140, FALSE, TRUE, 4, 3, 4.6, 9, '2026-11-10 10:00:00'),
 (5, 6, 2, 'Cuarto con baño propio',
  'Recámara con baño privado y entrada independiente, a 10 minutos de la UDEM. Incluye limpieza semanal de áreas comunes.',
  'Calzada del Valle 455', 'Del Valle', 'San Pedro Garza García', 'Nuevo León', 25.660000, -100.410000,
  3500, 3500, 1, 1, 22, TRUE, FALSE, 1, 0, 4.4, 7, '2026-11-22 10:00:00'),
 (6, 4, 4, 'Busco roomie · depa de 3 recámaras',
  'Somos dos estudiantes de la UANL y buscamos un tercer roomie. La recámara disponible tiene closet y ventana grande. Ambiente tranquilo para estudiar.',
  'Calle Fidel Velázquez 120', 'Residencial Anáhuac', 'San Nicolás de los Garza', 'Nuevo León', 25.730000, -100.305000,
  2400, 2400, 3, 2, 80, TRUE, TRUE, 3, 2, 4.9, 5, '2026-11-26 10:00:00'),
 (7, 2, 2, 'Habitación en casa de huéspedes',
  'Habitación sencilla en casa de huéspedes para estudiantes, a 8 minutos de CU. Comidas opcionales de lunes a viernes.',
  'Calle Cerro del Agua 77', 'Romero de Terreros', 'Coyoacán', 'Ciudad de México', 19.336000, -99.176000,
  3000, 1500, 1, 1, 14, TRUE, FALSE, 1, 3, 4.3, 14, '2026-11-15 10:00:00'),
 (8, 6, 1, 'Loft para estudiante cerca de CUCEI',
  'Loft moderno con zona de estudio, cocineta y aire acondicionado. A una cuadra del tren ligero y a 10 minutos de CUCEI.',
  'Blvd. Marcelino García Barragán 1500', 'Olímpica', 'Guadalajara', 'Jalisco', 20.660000, -103.330000,
  4200, 4200, 1, 1, 35, TRUE, FALSE, 1, 1, 4.6, 12, '2026-11-12 10:00:00');

-- Fotos (rutas de ejemplo; se llenan cuando se suban fotos reales)
INSERT INTO fotos_propiedad (propiedad_id, url, orden, es_portada) VALUES
 (1, 'fotos/1/sala.jpg', 1, TRUE),      (1, 'fotos/1/recamara.jpg', 2, FALSE),
 (2, 'fotos/2/recamara.jpg', 1, TRUE),  (3, 'fotos/3/sala.jpg', 1, TRUE),
 (4, 'fotos/4/fachada.jpg', 1, TRUE),   (5, 'fotos/5/recamara.jpg', 1, TRUE),
 (6, 'fotos/6/recamara.jpg', 1, TRUE),  (7, 'fotos/7/recamara.jpg', 1, TRUE),
 (8, 'fotos/8/estudio.jpg', 1, TRUE);

-- Recorrido virtual (mismo orden que en la app)
INSERT INTO recorridos_virtuales (propiedad_id, espacio, orden) VALUES
 (1,'sala',1),(1,'recamara',2),(1,'cocina',3),(1,'bano',4),(1,'fachada',5),
 (2,'recamara',1),(2,'estudio',2),(2,'bano',3),(2,'fachada',4),
 (3,'sala',1),(3,'estudio',2),(3,'recamara',3),(3,'cocina',4),(3,'bano',5),
 (4,'fachada',1),(4,'sala',2),(4,'cocina',3),(4,'recamara',4),(4,'bano',5),
 (5,'recamara',1),(5,'bano',2),(5,'estudio',3),
 (6,'recamara',1),(6,'sala',2),(6,'cocina',3),(6,'estudio',4),
 (7,'recamara',1),(7,'estudio',2),(7,'fachada',3),
 (8,'estudio',1),(8,'sala',2),(8,'cocina',3),(8,'bano',4);

-- Servicios de cada propiedad
INSERT INTO propiedad_servicio (propiedad_id, servicio_id) VALUES
 (1,1),(1,2),(1,4),(1,5),(1,9),
 (2,1),(2,2),(2,3),(2,4),(2,7),
 (3,1),(3,2),(3,4),(3,9),
 (4,1),(4,2),(4,6),(4,5),(4,10),
 (5,1),(5,2),(5,3),(5,11),(5,8),
 (6,1),(6,2),(6,4),(6,5),
 (7,1),(7,2),(7,3),(7,4),(7,11),
 (8,1),(8,2),(8,8),(8,9);

-- Algunas reseñas (el promedio histórico ya está en propiedades.calificacion)
INSERT INTO resenas (propiedad_id, usuario_id, calificacion, comentario, fecha) VALUES
 (1, 4, 5, 'Muy cerca de la facultad y el dueño siempre responde rápido.', '2026-08-15 18:00:00'),
 (1, 5, 4, 'Buen depa, el internet podría ser más rápido.',               '2026-09-02 20:10:00'),
 (4, 1, 5, 'La casa es amplia y perfecta para compartir.',                '2026-10-20 12:30:00');

-- Guardados de Ana
INSERT INTO favoritos (usuario_id, propiedad_id) VALUES (1, 1), (1, 3);

-- -------------------------------------------------------------
-- Chat
-- -------------------------------------------------------------
INSERT INTO conversaciones (id, propiedad_id, estudiante_id, rentador_id, fecha_creacion) VALUES
 (1, 3, 1, 2, '2026-11-27 10:30:00'),
 (2, 2, 1, 3, '2026-11-26 18:05:00');

INSERT INTO mensajes (id, conversacion_id, remitente_id, contenido, fecha_envio, leido) VALUES
 (1, 1, 2, '¡Hola! 👋\n¿Sigues interesado en la propiedad?',  '2026-11-27 10:30:00', TRUE),
 (2, 1, 1, 'Sí, me interesa.\n¿Aún está disponible?',         '2026-11-27 10:31:00', TRUE),
 (3, 1, 2, '¡Claro que sí! 😊\n¿Te gustaría agendar una visita?', '2026-11-27 10:32:00', TRUE),
 (4, 1, 1, 'Sí, ¿qué día tienes disponible?',                 '2026-11-27 10:33:00', TRUE),
 (5, 2, 1, 'Hola, ¿la habitación incluye internet?',          '2026-11-26 18:05:00', TRUE),
 (6, 2, 3, 'Hola Ana, sí: internet, agua, luz y gas están incluidos en la renta.', '2026-11-26 18:20:00', FALSE);

INSERT INTO visitas (propiedad_id, estudiante_id, fecha_hora, estado) VALUES
 (3, 1, '2026-11-29 17:00:00', 'solicitada');

-- -------------------------------------------------------------
-- Renta compartida de Ana, Carlos y Sofía (casa cerca del Tec)
-- -------------------------------------------------------------
INSERT INTO rentas (id, propiedad_id, fecha_inicio, fecha_fin, monto_mensual, es_compartida, estado) VALUES
 (1, 4, '2026-09-01', '2027-06-30', 12000, TRUE, 'activa');

INSERT INTO renta_participantes (renta_id, usuario_id, porcentaje, es_titular) VALUES
 (1, 1, 33.34, TRUE),
 (1, 4, 33.33, FALSE),
 (1, 5, 33.33, FALSE);

INSERT INTO gastos_compartidos (renta_id, concepto, monto, pagado_por_id, para_usuario_id, fecha) VALUES
 (1, 'Luz (CFE)',        680, 4, NULL, '2026-11-05'),
 (1, 'Internet',         450, 1, NULL, '2026-11-06'),
 (1, 'Agua',             240, 5, NULL, '2026-11-10'),
 (1, 'Gas',              390, 1, NULL, '2026-11-14'),
 (1, 'Súper (limpieza)', 315, 4, NULL, '2026-11-21');

-- -------------------------------------------------------------
-- Pagos
-- -------------------------------------------------------------
INSERT INTO metodos_pago (id, usuario_id, tipo, alias, ultimos4, predeterminado) VALUES
 (1, 1, 'tarjeta', 'Visa',               '4821', TRUE),
 (2, 1, 'spei',    'Transferencia SPEI', NULL,   FALSE),
 (3, 1, 'oxxo',    'Efectivo en OXXO',   NULL,   FALSE);

INSERT INTO pagos (id, renta_id, propiedad_id, usuario_id, metodo_pago_id, concepto, monto, referencia, estado, fecha_pago, fecha_liberacion) VALUES
 (1, 1, 4, 1, 1, 'Depósito de garantía', 4000, 'UR-2026-000101', 'liberado', '2026-09-01 12:00:00', '2026-09-03 12:00:00'),
 (2, 1, 4, 1, 1, 'Renta septiembre',     4000, 'UR-2026-000102', 'liberado', '2026-09-01 12:01:00', '2026-09-03 12:01:00'),
 (3, 1, 4, 1, 2, 'Renta octubre',        4000, 'UR-2026-000187', 'liberado', '2026-10-01 09:40:00', '2026-10-03 09:40:00'),
 (4, 1, 4, 1, 1, 'Renta noviembre',      4000, 'UR-2026-000243', 'liberado', '2026-11-01 10:15:00', '2026-11-03 10:15:00');
