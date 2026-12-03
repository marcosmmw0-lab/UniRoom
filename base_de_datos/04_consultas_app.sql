-- =============================================================
--  UniRoom · Script 4 de 4: CONSULTAS QUE USA LA APP
--  Cada bloque corresponde a un método de lib/datos/estado_app.dart.
--  Sirve para probar la base de datos y, después, para conectar
--  la app (los valores fijos se cambian por parámetros ?).
-- =============================================================
USE uniroom;

-- Q01 · iniciarSesion(correo, contraseña)  -> pantalla Iniciar sesión
CALL sp_iniciar_sesion('ana.garcia@uanl.edu.mx', '123456');

-- Q02 · registrar(...)  -> pantalla Crear cuenta
-- CALL sp_registrar_usuario('Pedro', 'Salinas Ríos', 'pedro.salinas@uanl.edu.mx', 'miClave1', '8199988877', 'estudiante', 1);

-- Q03 · recomendadas()  -> Explorar · "Recomendados para ti" (las 5 más cercanas a la universidad)
SELECT t.*, d.distancia_km, d.siglas
  FROM v_tarjetas_propiedad t
  JOIN v_propiedades_distancia d ON d.propiedad_id = t.id AND d.universidad_id = 1
 WHERE t.disponible = TRUE
 ORDER BY d.distancia_km, t.calificacion DESC
 LIMIT 5;

-- Q03b · publicacionesNuevas()  -> Explorar · "Publicaciones nuevas"
SELECT * FROM v_tarjetas_propiedad
 WHERE disponible = TRUE
 ORDER BY fecha_publicacion DESC
 LIMIT 6;

-- Q04 · buscar(...)  -> pantalla Búsqueda con filtros
--   (universidad, texto, categoría, km máx, precio máx, amuebladas, compartida, orden)
CALL sp_buscar_propiedades(1, NULL, NULL, 5, NULL, FALSE, FALSE, 'distancia');
CALL sp_buscar_propiedades(4, 'CU', NULL, NULL, 6000, FALSE, FALSE, 'precio');
CALL sp_buscar_propiedades(1, NULL, 'casa', NULL, NULL, FALSE, TRUE, 'calificacion');

-- Q04b · universidadesCercanas(propiedad)  -> Detalle · "Distancia a universidades"
SELECT siglas, campus, distancia_km, minutos_caminando
  FROM v_propiedades_distancia
 WHERE propiedad_id = 1 AND distancia_km <= 25
 ORDER BY distancia_km;

-- Q04c · Detalle de propiedad: servicios y recorrido virtual
SELECT s.nombre, s.icono
  FROM propiedad_servicio ps JOIN servicios s ON s.id = ps.servicio_id
 WHERE ps.propiedad_id = 1;

SELECT espacio, url_imagen FROM recorridos_virtuales
 WHERE propiedad_id = 1 ORDER BY orden;

-- Q05 · propiedadesGuardadas  -> pantalla Guardados
SELECT t.* FROM favoritos f
  JOIN v_tarjetas_propiedad t ON t.id = f.propiedad_id
 WHERE f.usuario_id = 1
 ORDER BY f.fecha DESC;

-- Q06 · alternarFavorito(propiedad)  -> botón del corazón
-- CALL sp_alternar_favorito(1, 4);

-- Q07 · misConversaciones  -> pantalla Mensajes (con no leídos)
SELECT v.*,
       (SELECT COUNT(*) FROM mensajes m
         WHERE m.conversacion_id = v.conversacion_id
           AND m.leido = FALSE AND m.remitente_id <> 1) AS no_leidos
  FROM v_conversaciones v
 WHERE 1 IN (v.estudiante_id, v.rentador_id)
 ORDER BY v.fecha_ultimo DESC;

-- Q08 · mensajes de un chat + marcarLeidos()  -> pantalla Chat
SELECT id, remitente_id, contenido, fecha_envio, leido
  FROM mensajes WHERE conversacion_id = 1 ORDER BY fecha_envio, id;

UPDATE mensajes SET leido = TRUE
 WHERE conversacion_id = 2 AND remitente_id <> 1 AND leido = FALSE;

-- Q09 · abrirConversacion(propiedad) / enviarMensaje(texto)
-- CALL sp_abrir_conversacion(1, 1);
-- CALL sp_enviar_mensaje(1, 1, '¿Puedo llevar a mis papás a la visita?');

-- Q10 · agendarVisita(propiedad, fecha)
-- INSERT INTO visitas (propiedad_id, estudiante_id, fecha_hora) VALUES (1, 1, '2026-12-02 17:00:00');

-- Q11 · publicarPropiedad(...)  -> pantalla Publicar propiedad
-- INSERT INTO propiedades (rentador_id, categoria_id, titulo, descripcion, direccion, colonia, ciudad, entidad,
--                          latitud, longitud, precio_mensual, deposito, habitaciones, banos, metros2,
--                          amueblado, acepta_compartida, max_roomies)
-- VALUES (2, 1, 'Depa nuevo', 'Descripción...', 'Calle 1', 'Centro', 'Monterrey', 'Nuevo León',
--         25.6700, -100.3090, 5000, 5000, 2, 1, 60, TRUE, TRUE, 2);

-- Q11b · misPublicaciones  -> Perfil · Mis publicaciones
SELECT * FROM v_tarjetas_propiedad WHERE rentador = 'Luis Martínez Ruiz';

-- Q12 · registrarPago(...)  -> pantalla Pago seguro
-- CALL sp_registrar_pago(1, 1, 1, 'Primer mes + depósito', 9800);

-- Q13 · misPagos  -> Perfil · Historial de pagos
SELECT pg.concepto, pg.monto, pg.estado, pg.referencia, pg.fecha_pago,
       p.titulo AS propiedad,
       CONCAT(mp.alias, IFNULL(CONCAT(' •••• ', mp.ultimos4), '')) AS metodo
  FROM pagos pg
  JOIN propiedades p ON p.id = pg.propiedad_id
  LEFT JOIN metodos_pago mp ON mp.id = pg.metodo_pago_id
 WHERE pg.usuario_id = 1
 ORDER BY pg.fecha_pago DESC;

-- Q14 · miRentaCompartida  -> pantalla Mi renta compartida
SELECT r.id AS renta_id, p.titulo, r.monto_mensual,
       COUNT(rp.usuario_id) AS roomies,
       ROUND(r.monto_mensual / COUNT(rp.usuario_id), 2) AS parte_por_roomie
  FROM rentas r
  JOIN propiedades p ON p.id = r.propiedad_id
  JOIN renta_participantes rp ON rp.renta_id = r.id
 WHERE r.estado = 'activa'
   AND r.id IN (SELECT renta_id FROM renta_participantes WHERE usuario_id = 1)
 GROUP BY r.id, p.titulo, r.monto_mensual;

SELECT g.concepto, g.monto, g.fecha,
       u.nombre AS pagado_por, g.para_usuario_id
  FROM gastos_compartidos g JOIN usuarios u ON u.id = g.pagado_por_id
 WHERE g.renta_id = 1 ORDER BY g.fecha DESC;

-- Q15 · Balance "Para quedar a mano"  (positivo = le deben, negativo = debe)
SELECT roomie, saldo FROM v_balance_roomies WHERE renta_id = 1 ORDER BY saldo DESC;

-- Q15b · agregarGasto / saldarDeuda
-- INSERT INTO gastos_compartidos (renta_id, concepto, monto, pagado_por_id, fecha) VALUES (1, 'Internet', 450, 1, CURDATE());
-- INSERT INTO gastos_compartidos (renta_id, concepto, monto, pagado_por_id, para_usuario_id, fecha) VALUES (1, 'Pago a Carlos', 250, 5, 4, CURDATE());
