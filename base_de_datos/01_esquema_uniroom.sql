-- =============================================================
--  UniRoom · App móvil de renta estudiantil
--  Script 1 de 4: ESQUEMA (tablas, llaves e índices)
--  Motor: MySQL 8.0 o superior (también funciona en MariaDB 10.6+)
--
--  Cómo usarlo (MySQL Workbench):
--    File > Open SQL Script > 01_esquema_uniroom.sql > ⚡ Ejecutar
--    Después ejecuta 02, 03 y (opcional) 04 en ese orden.
-- =============================================================

DROP DATABASE IF EXISTS uniroom;
CREATE DATABASE uniroom
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE uniroom;

-- -------------------------------------------------------------
-- CATÁLOGOS
-- -------------------------------------------------------------

-- Universidades: sirven para la búsqueda por distancia (propuesta 01)
CREATE TABLE universidades (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(120)  NOT NULL,
  siglas        VARCHAR(15)   NOT NULL,
  campus        VARCHAR(80)   NOT NULL,
  ciudad        VARCHAR(80)   NOT NULL,
  entidad       VARCHAR(60)   NOT NULL,          -- estado de la república
  latitud       DECIMAL(9,6)  NOT NULL,
  longitud      DECIMAL(9,6)  NOT NULL,
  UNIQUE KEY uq_universidad_campus (siglas, campus)
) ENGINE=InnoDB;

-- Categorías del inicio: Departamentos, Habitaciones, Casas, Roomies
CREATE TABLE categorias (
  id            TINYINT UNSIGNED PRIMARY KEY,
  clave         VARCHAR(20)  NOT NULL UNIQUE,     -- departamento | habitacion | casa | roomie
  nombre        VARCHAR(40)  NOT NULL,
  icono         VARCHAR(40)  NOT NULL             -- nombre del ícono en Flutter
) ENGINE=InnoDB;

-- Servicios: Wi-Fi, agua, luz, lavandería, etc.
CREATE TABLE servicios (
  id            SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(40)  NOT NULL UNIQUE,
  icono         VARCHAR(40)  NOT NULL
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- USUARIOS
-- -------------------------------------------------------------
CREATE TABLE usuarios (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre           VARCHAR(60)   NOT NULL,
  apellidos        VARCHAR(80)   NOT NULL,
  correo           VARCHAR(120)  NOT NULL UNIQUE,
  contrasena_hash  VARCHAR(255)  NOT NULL,        -- guardar con bcrypt/argon2, NUNCA en texto plano
  telefono         CHAR(10)      NULL,
  tipo             ENUM('estudiante','rentador') NOT NULL DEFAULT 'estudiante',
  universidad_id   INT UNSIGNED  NULL,            -- solo estudiantes
  foto_url         VARCHAR(255)  NULL,
  verificado       BOOLEAN       NOT NULL DEFAULT FALSE,  -- identidad verificada (seguridad)
  activo           BOOLEAN       NOT NULL DEFAULT TRUE,
  fecha_registro   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuario_universidad
    FOREIGN KEY (universidad_id) REFERENCES universidades(id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_telefono CHECK (telefono IS NULL OR telefono REGEXP '^[0-9]{10}$')
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- PROPIEDADES
-- -------------------------------------------------------------
CREATE TABLE propiedades (
  id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  rentador_id         INT UNSIGNED      NOT NULL,
  categoria_id        TINYINT UNSIGNED  NOT NULL,
  titulo              VARCHAR(120)      NOT NULL,
  descripcion         TEXT              NOT NULL,
  direccion           VARCHAR(150)      NOT NULL,
  colonia             VARCHAR(80)       NOT NULL,
  ciudad              VARCHAR(80)       NOT NULL,
  entidad             VARCHAR(60)       NOT NULL,
  latitud             DECIMAL(9,6)      NOT NULL,
  longitud            DECIMAL(9,6)      NOT NULL,
  precio_mensual      DECIMAL(10,2)     NOT NULL,  -- en 'roomie' es el precio por persona
  deposito            DECIMAL(10,2)     NOT NULL DEFAULT 0,
  habitaciones        TINYINT UNSIGNED  NOT NULL DEFAULT 1,
  banos               TINYINT UNSIGNED  NOT NULL DEFAULT 1,
  metros2             SMALLINT UNSIGNED NOT NULL,
  amueblado           BOOLEAN           NOT NULL DEFAULT FALSE,
  acepta_compartida   BOOLEAN           NOT NULL DEFAULT FALSE,  -- propuesta 05
  max_roomies         TINYINT UNSIGNED  NOT NULL DEFAULT 1,
  paleta              TINYINT UNSIGNED  NOT NULL DEFAULT 0,      -- estilo de ilustración en la app
  calificacion        DECIMAL(2,1)      NOT NULL DEFAULT 0,      -- promedio (lo actualiza un trigger)
  num_resenas         INT UNSIGNED      NOT NULL DEFAULT 0,      -- total   (lo actualiza un trigger)
  disponible          BOOLEAN           NOT NULL DEFAULT TRUE,
  fecha_publicacion   DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_propiedad_rentador  FOREIGN KEY (rentador_id)  REFERENCES usuarios(id)   ON DELETE CASCADE,
  CONSTRAINT fk_propiedad_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(id),
  CONSTRAINT chk_precio   CHECK (precio_mensual > 0),
  CONSTRAINT chk_deposito CHECK (deposito >= 0),
  CONSTRAINT chk_roomies  CHECK (max_roomies BETWEEN 1 AND 10),
  INDEX idx_propiedad_ubicacion (latitud, longitud),
  INDEX idx_propiedad_busqueda (disponible, categoria_id, precio_mensual)
) ENGINE=InnoDB;

-- Fotos de cada propiedad (galería del detalle)
CREATE TABLE fotos_propiedad (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id  INT UNSIGNED NOT NULL,
  url           VARCHAR(255) NOT NULL,
  orden         TINYINT UNSIGNED NOT NULL DEFAULT 0,
  es_portada    BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_foto_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Recorrido virtual: un registro por espacio (propuesta 04)
CREATE TABLE recorridos_virtuales (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id  INT UNSIGNED NOT NULL,
  espacio       ENUM('fachada','sala','recamara','cocina','bano','estudio') NOT NULL,
  url_imagen    VARCHAR(255) NULL,                 -- foto 360° (opcional)
  orden         TINYINT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT fk_recorrido_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id) ON DELETE CASCADE,
  UNIQUE KEY uq_recorrido_espacio (propiedad_id, espacio)
) ENGINE=InnoDB;

-- Relación muchos a muchos propiedad <-> servicio
CREATE TABLE propiedad_servicio (
  propiedad_id  INT UNSIGNED      NOT NULL,
  servicio_id   SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (propiedad_id, servicio_id),
  CONSTRAINT fk_ps_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id) ON DELETE CASCADE,
  CONSTRAINT fk_ps_servicio  FOREIGN KEY (servicio_id)  REFERENCES servicios(id)   ON DELETE CASCADE
) ENGINE=InnoDB;

-- Reseñas (calificación con estrellas de la tarjeta)
CREATE TABLE resenas (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id  INT UNSIGNED NOT NULL,
  usuario_id    INT UNSIGNED NOT NULL,
  calificacion  TINYINT UNSIGNED NOT NULL,
  comentario    VARCHAR(500) NULL,
  fecha         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_resena_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id) ON DELETE CASCADE,
  CONSTRAINT fk_resena_usuario   FOREIGN KEY (usuario_id)   REFERENCES usuarios(id)    ON DELETE CASCADE,
  CONSTRAINT chk_calificacion CHECK (calificacion BETWEEN 1 AND 5),
  UNIQUE KEY uq_resena_unica (propiedad_id, usuario_id)   -- una reseña por usuario
) ENGINE=InnoDB;

-- Guardados / favoritos (corazón)
CREATE TABLE favoritos (
  usuario_id    INT UNSIGNED NOT NULL,
  propiedad_id  INT UNSIGNED NOT NULL,
  fecha         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (usuario_id, propiedad_id),
  CONSTRAINT fk_fav_usuario   FOREIGN KEY (usuario_id)   REFERENCES usuarios(id)    ON DELETE CASCADE,
  CONSTRAINT fk_fav_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- CHAT INTEGRADO (propuesta 03)
-- -------------------------------------------------------------
CREATE TABLE conversaciones (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id    INT UNSIGNED NOT NULL,
  estudiante_id   INT UNSIGNED NOT NULL,
  rentador_id     INT UNSIGNED NOT NULL,
  fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_conv_propiedad  FOREIGN KEY (propiedad_id)  REFERENCES propiedades(id) ON DELETE CASCADE,
  CONSTRAINT fk_conv_estudiante FOREIGN KEY (estudiante_id) REFERENCES usuarios(id)    ON DELETE CASCADE,
  CONSTRAINT fk_conv_rentador   FOREIGN KEY (rentador_id)   REFERENCES usuarios(id)    ON DELETE CASCADE,
  UNIQUE KEY uq_conversacion (propiedad_id, estudiante_id)  -- un chat por propiedad y estudiante
) ENGINE=InnoDB;

CREATE TABLE mensajes (
  id               BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  conversacion_id  INT UNSIGNED NOT NULL,
  remitente_id     INT UNSIGNED NOT NULL,
  contenido        VARCHAR(1000) NOT NULL,
  fecha_envio      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  leido            BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_msg_conversacion FOREIGN KEY (conversacion_id) REFERENCES conversaciones(id) ON DELETE CASCADE,
  CONSTRAINT fk_msg_remitente    FOREIGN KEY (remitente_id)    REFERENCES usuarios(id)       ON DELETE CASCADE,
  INDEX idx_msg_conversacion (conversacion_id, fecha_envio)
) ENGINE=InnoDB;

-- Visitas agendadas desde el detalle o el chat
CREATE TABLE visitas (
  id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id   INT UNSIGNED NOT NULL,
  estudiante_id  INT UNSIGNED NOT NULL,
  fecha_hora     DATETIME NOT NULL,
  estado         ENUM('solicitada','confirmada','realizada','cancelada') NOT NULL DEFAULT 'solicitada',
  fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_visita_propiedad  FOREIGN KEY (propiedad_id)  REFERENCES propiedades(id) ON DELETE CASCADE,
  CONSTRAINT fk_visita_estudiante FOREIGN KEY (estudiante_id) REFERENCES usuarios(id)    ON DELETE CASCADE
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- RENTAS Y RENTA COMPARTIDA (propuesta 05)
-- -------------------------------------------------------------
CREATE TABLE rentas (
  id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  propiedad_id   INT UNSIGNED  NOT NULL,
  fecha_inicio   DATE          NOT NULL,
  fecha_fin      DATE          NULL,
  monto_mensual  DECIMAL(10,2) NOT NULL,
  es_compartida  BOOLEAN       NOT NULL DEFAULT FALSE,
  estado         ENUM('apartada','activa','finalizada','cancelada') NOT NULL DEFAULT 'apartada',
  CONSTRAINT fk_renta_propiedad FOREIGN KEY (propiedad_id) REFERENCES propiedades(id),
  CONSTRAINT chk_fechas_renta CHECK (fecha_fin IS NULL OR fecha_fin > fecha_inicio)
) ENGINE=InnoDB;

-- Quiénes viven en cada renta y qué porcentaje pagan
CREATE TABLE renta_participantes (
  renta_id     INT UNSIGNED NOT NULL,
  usuario_id   INT UNSIGNED NOT NULL,
  porcentaje   DECIMAL(5,2) NOT NULL DEFAULT 100.00,
  es_titular   BOOLEAN      NOT NULL DEFAULT FALSE,
  PRIMARY KEY (renta_id, usuario_id),
  CONSTRAINT fk_rp_renta   FOREIGN KEY (renta_id)   REFERENCES rentas(id)   ON DELETE CASCADE,
  CONSTRAINT fk_rp_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT chk_porcentaje CHECK (porcentaje > 0 AND porcentaje <= 100)
) ENGINE=InnoDB;

-- Gastos que se dividen entre roomies (luz, internet, súper...)
-- Si para_usuario_id NO es NULL, es un pago entre roomies para quedar a mano.
CREATE TABLE gastos_compartidos (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  renta_id         INT UNSIGNED  NOT NULL,
  concepto         VARCHAR(80)   NOT NULL,
  monto            DECIMAL(10,2) NOT NULL,
  pagado_por_id    INT UNSIGNED  NOT NULL,
  para_usuario_id  INT UNSIGNED  NULL,
  fecha            DATE          NOT NULL,
  CONSTRAINT fk_gasto_renta  FOREIGN KEY (renta_id)        REFERENCES rentas(id)   ON DELETE CASCADE,
  CONSTRAINT fk_gasto_pagado FOREIGN KEY (pagado_por_id)   REFERENCES usuarios(id),
  CONSTRAINT fk_gasto_para   FOREIGN KEY (para_usuario_id) REFERENCES usuarios(id),
  CONSTRAINT chk_monto_gasto CHECK (monto > 0)
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- PAGOS DIGITALES SEGUROS (propuesta 02)
-- -------------------------------------------------------------
CREATE TABLE metodos_pago (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id       INT UNSIGNED NOT NULL,
  tipo             ENUM('tarjeta','spei','oxxo') NOT NULL,
  alias            VARCHAR(40)  NOT NULL,
  ultimos4         CHAR(4)      NULL,             -- nunca se guarda el número completo
  token_pasarela   VARCHAR(120) NULL,             -- token de Stripe / Conekta / Mercado Pago
  predeterminado   BOOLEAN      NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_metodo_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pagos (
  id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  renta_id         INT UNSIGNED  NULL,            -- NULL si aún no existe la renta (apartado)
  propiedad_id     INT UNSIGNED  NOT NULL,
  usuario_id       INT UNSIGNED  NOT NULL,
  metodo_pago_id   INT UNSIGNED  NULL,
  concepto         VARCHAR(60)   NOT NULL,
  monto            DECIMAL(10,2) NOT NULL,
  referencia       VARCHAR(30)   NOT NULL UNIQUE,
  estado           ENUM('pendiente','completado','liberado','reembolsado','fallido') NOT NULL DEFAULT 'pendiente',
  fecha_pago       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_liberacion DATETIME      NULL,            -- cuando el dinero se entrega al rentador
  CONSTRAINT fk_pago_renta     FOREIGN KEY (renta_id)       REFERENCES rentas(id),
  CONSTRAINT fk_pago_propiedad FOREIGN KEY (propiedad_id)   REFERENCES propiedades(id),
  CONSTRAINT fk_pago_usuario   FOREIGN KEY (usuario_id)     REFERENCES usuarios(id),
  CONSTRAINT fk_pago_metodo    FOREIGN KEY (metodo_pago_id) REFERENCES metodos_pago(id) ON DELETE SET NULL,
  CONSTRAINT chk_monto_pago CHECK (monto > 0),
  INDEX idx_pago_usuario (usuario_id, fecha_pago)
) ENGINE=InnoDB;
