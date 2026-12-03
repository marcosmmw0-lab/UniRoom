-- =============================================================
--  UniRoom · Script 3 de 4: FUNCIONES, VISTAS, TRIGGERS Y PROCEDIMIENTOS
--  Ejecutar DESPUÉS de 01 y 02.
-- =============================================================
USE uniroom;

DROP FUNCTION  IF EXISTS fn_distancia_km;
DROP VIEW      IF EXISTS v_propiedades_distancia;
DROP VIEW      IF EXISTS v_tarjetas_propiedad;
DROP VIEW      IF EXISTS v_conversaciones;
DROP VIEW      IF EXISTS v_balance_roomies;
DROP TRIGGER   IF EXISTS trg_resena_insert;
DROP TRIGGER   IF EXISTS trg_resena_delete;
DROP PROCEDURE IF EXISTS sp_registrar_usuario;
DROP PROCEDURE IF EXISTS sp_iniciar_sesion;
DROP PROCEDURE IF EXISTS sp_buscar_propiedades;
DROP PROCEDURE IF EXISTS sp_alternar_favorito;
DROP PROCEDURE IF EXISTS sp_abrir_conversacion;
DROP PROCEDURE IF EXISTS sp_enviar_mensaje;
DROP PROCEDURE IF EXISTS sp_registrar_pago;

DELIMITER $$

-- -------------------------------------------------------------
-- FUNCIÓN: distancia en km entre dos coordenadas (Haversine)
-- Es la misma fórmula que usa la app (lib/utilidades.dart).
-- -------------------------------------------------------------
CREATE FUNCTION fn_distancia_km(lat1 DECIMAL(9,6), lng1 DECIMAL(9,6),
                                lat2 DECIMAL(9,6), lng2 DECIMAL(9,6))
RETURNS DECIMAL(8,2)
DETERMINISTIC NO SQL
BEGIN
  RETURN 6371 * 2 * ASIN(SQRT(
      POW(SIN(RADIANS(lat2 - lat1) / 2), 2) +
      COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
      POW(SIN(RADIANS(lng2 - lng1) / 2), 2)
  ));
END $$

-- -------------------------------------------------------------
-- TRIGGERS: mantienen el promedio de estrellas de cada propiedad
-- -------------------------------------------------------------
CREATE TRIGGER trg_resena_insert AFTER INSERT ON resenas
FOR EACH ROW
BEGIN
  UPDATE propiedades
     SET calificacion = ROUND((calificacion * num_resenas + NEW.calificacion) / (num_resenas + 1), 1),
         num_resenas  = num_resenas + 1
   WHERE id = NEW.propiedad_id;
END $$

CREATE TRIGGER trg_resena_delete AFTER DELETE ON resenas
FOR EACH ROW
BEGIN
  UPDATE propiedades
     SET calificacion = IF(num_resenas <= 1, 0,
                           ROUND((calificacion * num_resenas - OLD.calificacion) / (num_resenas - 1), 1)),
         num_resenas  = IF(num_resenas = 0, 0, num_resenas - 1)
   WHERE id = OLD.propiedad_id;
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: crear cuenta  (pantalla Crear cuenta)
-- -------------------------------------------------------------
CREATE PROCEDURE sp_registrar_usuario(
  IN p_nombre VARCHAR(60), IN p_apellidos VARCHAR(80), IN p_correo VARCHAR(120),
  IN p_contrasena VARCHAR(100), IN p_telefono CHAR(10),
  IN p_tipo VARCHAR(20), IN p_universidad_id INT UNSIGNED)
BEGIN
  IF EXISTS (SELECT 1 FROM usuarios WHERE correo = LOWER(TRIM(p_correo))) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya existe una cuenta con ese correo';
  END IF;

  INSERT INTO usuarios (nombre, apellidos, correo, contrasena_hash, telefono, tipo, universidad_id)
  VALUES (TRIM(p_nombre), TRIM(p_apellidos), LOWER(TRIM(p_correo)), SHA2(p_contrasena, 256),
          p_telefono, p_tipo, IF(p_tipo = 'estudiante', p_universidad_id, NULL));

  SELECT id, nombre, apellidos, correo, telefono, tipo, universidad_id, verificado
    FROM usuarios WHERE id = LAST_INSERT_ID();
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: iniciar sesión  (regresa 0 filas si no coincide)
-- -------------------------------------------------------------
CREATE PROCEDURE sp_iniciar_sesion(IN p_correo VARCHAR(120), IN p_contrasena VARCHAR(100))
BEGIN
  SELECT id, nombre, apellidos, correo, telefono, tipo, universidad_id, verificado
    FROM usuarios
   WHERE correo = LOWER(TRIM(p_correo))
     AND contrasena_hash = SHA2(p_contrasena, 256)
     AND activo = TRUE;
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: búsqueda por distancia a la universidad (propuesta 01)
--   p_distancia_max / p_precio_max = NULL  -> sin límite
--   p_categoria = NULL -> todas  ('departamento','habitacion','casa','roomie')
--   p_orden = 'distancia' | 'precio' | 'calificacion'
-- -------------------------------------------------------------
CREATE PROCEDURE sp_buscar_propiedades(
  IN p_universidad_id INT UNSIGNED, IN p_texto VARCHAR(100), IN p_categoria VARCHAR(20),
  IN p_distancia_max DECIMAL(6,2), IN p_precio_max DECIMAL(10,2),
  IN p_solo_amuebladas BOOLEAN, IN p_solo_compartida BOOLEAN, IN p_orden VARCHAR(15))
BEGIN
  SELECT * FROM (
    SELECT p.id, p.titulo, c.clave AS categoria, p.colonia, p.ciudad, p.entidad,
           p.precio_mensual, p.habitaciones, p.banos, p.metros2, p.amueblado,
           p.acepta_compartida, p.calificacion, p.num_resenas, p.paleta,
           fn_distancia_km(p.latitud, p.longitud, u.latitud, u.longitud) AS distancia_km,
           u.siglas AS universidad
      FROM propiedades p
      JOIN categorias c   ON c.id = p.categoria_id
      JOIN universidades u ON u.id = p_universidad_id
     WHERE p.disponible = TRUE
       AND (p_categoria IS NULL OR c.clave = p_categoria)
       AND (p_precio_max IS NULL OR p.precio_mensual <= p_precio_max)
       AND (p_solo_amuebladas = FALSE OR p.amueblado = TRUE)
       AND (p_solo_compartida = FALSE OR p.acepta_compartida = TRUE)
       AND (p_texto IS NULL OR p_texto = ''
            OR CONCAT_WS(' ', p.titulo, p.colonia, p.ciudad, p.entidad, c.nombre) LIKE CONCAT('%', p_texto, '%')
            OR EXISTS (SELECT 1 FROM universidades u2
                        WHERE fn_distancia_km(p.latitud, p.longitud, u2.latitud, u2.longitud) <= 25
                          AND CONCAT_WS(' ', u2.siglas, u2.nombre, u2.campus) LIKE CONCAT('%', p_texto, '%')))
  ) AS resultados
  WHERE (p_distancia_max IS NULL OR distancia_km <= p_distancia_max)
  ORDER BY
    CASE WHEN p_orden = 'precio'       THEN precio_mensual END ASC,
    CASE WHEN p_orden = 'calificacion' THEN calificacion   END DESC,
    distancia_km ASC;
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: guardar / quitar de guardados (corazón)
-- -------------------------------------------------------------
CREATE PROCEDURE sp_alternar_favorito(IN p_usuario_id INT UNSIGNED, IN p_propiedad_id INT UNSIGNED)
BEGIN
  IF EXISTS (SELECT 1 FROM favoritos WHERE usuario_id = p_usuario_id AND propiedad_id = p_propiedad_id) THEN
    DELETE FROM favoritos WHERE usuario_id = p_usuario_id AND propiedad_id = p_propiedad_id;
    SELECT FALSE AS es_favorito;
  ELSE
    INSERT INTO favoritos (usuario_id, propiedad_id) VALUES (p_usuario_id, p_propiedad_id);
    SELECT TRUE AS es_favorito;
  END IF;
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: abrir (o crear) el chat con el rentador
-- -------------------------------------------------------------
CREATE PROCEDURE sp_abrir_conversacion(IN p_propiedad_id INT UNSIGNED, IN p_estudiante_id INT UNSIGNED)
BEGIN
  DECLARE v_rentador INT UNSIGNED;
  SELECT rentador_id INTO v_rentador FROM propiedades WHERE id = p_propiedad_id;

  IF v_rentador IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La propiedad no existe';
  END IF;
  IF v_rentador = p_estudiante_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No puedes escribirte a ti mismo';
  END IF;

  INSERT IGNORE INTO conversaciones (propiedad_id, estudiante_id, rentador_id)
  VALUES (p_propiedad_id, p_estudiante_id, v_rentador);

  SELECT id FROM conversaciones
   WHERE propiedad_id = p_propiedad_id AND estudiante_id = p_estudiante_id;
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: enviar mensaje
-- -------------------------------------------------------------
CREATE PROCEDURE sp_enviar_mensaje(IN p_conversacion_id INT UNSIGNED, IN p_remitente_id INT UNSIGNED,
                                   IN p_contenido VARCHAR(1000))
BEGIN
  IF NOT EXISTS (SELECT 1 FROM conversaciones
                  WHERE id = p_conversacion_id
                    AND p_remitente_id IN (estudiante_id, rentador_id)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El usuario no pertenece a esta conversación';
  END IF;

  INSERT INTO mensajes (conversacion_id, remitente_id, contenido)
  VALUES (p_conversacion_id, p_remitente_id, TRIM(p_contenido));

  SELECT * FROM mensajes WHERE id = LAST_INSERT_ID();
END $$

-- -------------------------------------------------------------
-- PROCEDIMIENTO: registrar un pago digital (propuesta 02)
-- Tarjeta = completado al instante; SPEI y OXXO quedan pendientes.
-- -------------------------------------------------------------
CREATE PROCEDURE sp_registrar_pago(
  IN p_propiedad_id INT UNSIGNED, IN p_usuario_id INT UNSIGNED, IN p_metodo_pago_id INT UNSIGNED,
  IN p_concepto VARCHAR(60), IN p_monto DECIMAL(10,2))
BEGIN
  DECLARE v_tipo VARCHAR(10);
  DECLARE v_id INT UNSIGNED;

  SELECT tipo INTO v_tipo FROM metodos_pago
   WHERE id = p_metodo_pago_id AND usuario_id = p_usuario_id;
  IF v_tipo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Método de pago no válido';
  END IF;

  INSERT INTO pagos (propiedad_id, usuario_id, metodo_pago_id, concepto, monto, referencia, estado)
  VALUES (p_propiedad_id, p_usuario_id, p_metodo_pago_id, p_concepto, p_monto,
          CONCAT('TMP-', UUID_SHORT()),
          IF(v_tipo = 'tarjeta', 'completado', 'pendiente'));

  SET v_id = LAST_INSERT_ID();
  UPDATE pagos SET referencia = CONCAT('UR-', YEAR(NOW()), '-', LPAD(v_id, 6, '0')) WHERE id = v_id;

  SELECT * FROM pagos WHERE id = v_id;
END $$

DELIMITER ;

-- -------------------------------------------------------------
-- VISTA: distancia de cada propiedad a cada universidad
-- -------------------------------------------------------------
CREATE VIEW v_propiedades_distancia AS
SELECT p.id  AS propiedad_id,
       u.id  AS universidad_id,
       u.siglas,
       u.campus,
       fn_distancia_km(p.latitud, p.longitud, u.latitud, u.longitud)               AS distancia_km,
       ROUND(fn_distancia_km(p.latitud, p.longitud, u.latitud, u.longitud) / 4.8 * 60) AS minutos_caminando
  FROM propiedades p
 CROSS JOIN universidades u;

-- -------------------------------------------------------------
-- VISTA: datos que muestran las tarjetas de propiedad
-- -------------------------------------------------------------
CREATE VIEW v_tarjetas_propiedad AS
SELECT p.id, p.titulo, c.clave AS categoria, c.nombre AS categoria_nombre,
       p.colonia, p.ciudad, p.entidad, p.precio_mensual, p.deposito,
       p.habitaciones, p.banos, p.metros2, p.amueblado, p.acepta_compartida, p.max_roomies,
       p.calificacion, p.num_resenas, p.paleta, p.disponible, p.fecha_publicacion,
       CONCAT(r.nombre, ' ', r.apellidos) AS rentador, r.verificado AS rentador_verificado,
       (SELECT f.url FROM fotos_propiedad f
         WHERE f.propiedad_id = p.id ORDER BY f.es_portada DESC, f.orden LIMIT 1) AS foto_portada
  FROM propiedades p
  JOIN categorias c ON c.id = p.categoria_id
  JOIN usuarios r   ON r.id = p.rentador_id;

-- -------------------------------------------------------------
-- VISTA: lista de chats con el último mensaje
-- -------------------------------------------------------------
CREATE VIEW v_conversaciones AS
SELECT c.id AS conversacion_id, c.propiedad_id, p.titulo AS propiedad,
       c.estudiante_id, c.rentador_id,
       m.contenido AS ultimo_mensaje, m.remitente_id AS ultimo_remitente, m.fecha_envio AS fecha_ultimo
  FROM conversaciones c
  JOIN propiedades p ON p.id = c.propiedad_id
  LEFT JOIN mensajes m ON m.id = (SELECT m2.id FROM mensajes m2
                                   WHERE m2.conversacion_id = c.id
                                   ORDER BY m2.fecha_envio DESC, m2.id DESC LIMIT 1);

-- -------------------------------------------------------------
-- VISTA: saldo de cada roomie (positivo = le deben, negativo = debe)
-- -------------------------------------------------------------
CREATE VIEW v_balance_roomies AS
SELECT rp.renta_id,
       rp.usuario_id,
       CONCAT(u.nombre, ' ', u.apellidos) AS roomie,
       ROUND(
         -- lo que pagó de gastos comunes
         COALESCE((SELECT SUM(g.monto) FROM gastos_compartidos g
                    WHERE g.renta_id = rp.renta_id AND g.pagado_por_id = rp.usuario_id
                      AND g.para_usuario_id IS NULL), 0)
         -- menos su parte de todos los gastos comunes
       - COALESCE((SELECT SUM(g.monto) FROM gastos_compartidos g
                    WHERE g.renta_id = rp.renta_id AND g.para_usuario_id IS NULL), 0) * rp.porcentaje / 100
         -- más lo que transfirió a otros roomies
       + COALESCE((SELECT SUM(g.monto) FROM gastos_compartidos g
                    WHERE g.renta_id = rp.renta_id AND g.pagado_por_id = rp.usuario_id
                      AND g.para_usuario_id IS NOT NULL), 0)
         -- menos lo que otros le transfirieron
       - COALESCE((SELECT SUM(g.monto) FROM gastos_compartidos g
                    WHERE g.renta_id = rp.renta_id AND g.para_usuario_id = rp.usuario_id), 0)
       , 2) AS saldo
  FROM renta_participantes rp
  JOIN usuarios u ON u.id = rp.usuario_id;
