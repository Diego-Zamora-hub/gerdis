-- ============================================================================
-- GERDIS - Gestión y Registro de Dispositivos del SENA
-- Script 01: esquema de dominio, restricciones, índices y reglas de integridad
-- ----------------------------------------------------------------------------
-- Fuente de verdad del esquema de dominio (06-database.md).
-- Modelo base: 02-plan.md §3.
-- Extensiones documentadas en el README:
--   * gates, operating_calendar, non_operating_days
--   * pending_stay_reviews
--   * movements.gate_id
--   * shift_closures.closure_type y shift_closures.reason
--   * users.failed_login_attempts y users.locked_until
--
-- Ejecución:
--   mysql -u root -p --default-character-set=utf8mb4 < 01-schema.sql
--
-- Este script es idempotente en su creación inicial (CREATE TABLE IF NOT
-- EXISTS). Para cambios posteriores se debe crear un script nuevo y
-- versionado; no se debe editar un script ya ejecutado en producción.
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';
SET sql_mode = 'STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION,ERROR_FOR_DIVISION_BY_ZERO,NO_ZERO_DATE,NO_ZERO_IN_DATE';

USE `gerdis`;

-- ============================================================================
-- 1. USUARIOS
-- ============================================================================
CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(120) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('ADMINISTRADOR', 'VIGILANTE') NOT NULL,
  `active` BOOLEAN NOT NULL DEFAULT TRUE,
  `must_change_password` BOOLEAN NOT NULL DEFAULT TRUE,
  `failed_login_attempts` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `locked_until` DATETIME NULL,
  `last_login_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_role_active` (`role`, `active`),
  KEY `idx_users_active` (`active`),
  CONSTRAINT `chk_users_name_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`name`)) > 0),
  CONSTRAINT `chk_users_email_format`
    CHECK (`email` LIKE '%_@_%._%'),
  CONSTRAINT `chk_users_failed_attempts`
    CHECK (`failed_login_attempts` >= 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Usuarios del sistema: Administrador y Vigilante. Nunca se eliminan; se desactivan.';

-- ============================================================================
-- 2. APRENDICES
-- ============================================================================
CREATE TABLE IF NOT EXISTS `apprentices` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `document` VARCHAR(20) NOT NULL,
  `first_name` VARCHAR(80) NOT NULL,
  `last_name` VARCHAR(80) NOT NULL,
  `ficha` VARCHAR(20) NULL,
  `program` VARCHAR(120) NULL,
  `phone` VARCHAR(20) NULL,
  `email` VARCHAR(150) NULL,
  `active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_apprentices_document` (`document`),
  KEY `idx_apprentices_name` (`last_name`, `first_name`),
  KEY `idx_apprentices_ficha` (`ficha`),
  KEY `idx_apprentices_program` (`program`),
  KEY `idx_apprentices_active` (`active`),
  CONSTRAINT `chk_apprentices_document_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`document`)) > 0),
  CONSTRAINT `chk_apprentices_first_name_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`first_name`)) > 0),
  CONSTRAINT `chk_apprentices_last_name_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`last_name`)) > 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Aprendices que ingresan equipos. El documento es único.';

-- ============================================================================
-- 3. EQUIPOS
-- ============================================================================
CREATE TABLE IF NOT EXISTS `devices` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `serial` VARCHAR(80) NOT NULL,
  `barcode` VARCHAR(100) NOT NULL,
  `brand` VARCHAR(60) NOT NULL,
  `model` VARCHAR(60) NULL,
  `color` VARCHAR(40) NOT NULL,
  `owner_apprentice_id` BIGINT UNSIGNED NULL,
  `active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_devices_serial` (`serial`),
  UNIQUE KEY `uq_devices_barcode` (`barcode`),
  KEY `idx_devices_active` (`active`),
  KEY `idx_devices_brand` (`brand`),
  KEY `idx_devices_owner` (`owner_apprentice_id`),
  CONSTRAINT `fk_devices_owner_apprentice`
    FOREIGN KEY (`owner_apprentice_id`) REFERENCES `apprentices` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `chk_devices_serial_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`serial`)) > 0),
  CONSTRAINT `chk_devices_brand_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`brand`)) > 0),
  CONSTRAINT `chk_devices_color_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`color`)) > 0),
  CONSTRAINT `chk_devices_barcode_code128`
    CHECK (`barcode` = CONCAT('GD-', `serial`))
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Catálogo de equipos. El serial es único y no reutilizable; el barcode es GD-<serial>.';

-- ============================================================================
-- 4. PORTERÍAS (extensión de configuración)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `gates` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(30) NOT NULL,
  `description` VARCHAR(255) NULL,
  `active` BOOLEAN NOT NULL DEFAULT TRUE,
  `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_gates_name` (`name`),
  KEY `idx_gates_active_order` (`active`, `sort_order`),
  CONSTRAINT `chk_gates_name_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`name`)) > 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Porterías configurables. El movimiento conserva además el nombre como copia histórica.';

-- ============================================================================
-- 5. CALENDARIO OPERATIVO (extensión de configuración)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `operating_calendar` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `weekday` TINYINT UNSIGNED NOT NULL COMMENT '1=lunes ... 7=domingo (ISO-8601)',
  `is_operating` BOOLEAN NOT NULL DEFAULT TRUE,
  `opens_at` TIME NULL,
  `closes_at` TIME NULL,
  `timezone` VARCHAR(64) NOT NULL DEFAULT 'America/Bogota',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_operating_calendar_weekday` (`weekday`),
  CONSTRAINT `chk_operating_calendar_weekday`
    CHECK (`weekday` BETWEEN 1 AND 7),
  CONSTRAINT `chk_operating_calendar_hours`
    CHECK (
      `is_operating` = FALSE
      OR (`opens_at` IS NOT NULL AND `closes_at` IS NOT NULL AND `opens_at` < `closes_at`)
    )
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Jornada semanal configurable. Por defecto: lunes a sábado, 06:00-22:00, America/Bogota.';

CREATE TABLE IF NOT EXISTS `non_operating_days` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `calendar_date` DATE NOT NULL,
  `reason` VARCHAR(255) NULL,
  `created_by` BIGINT UNSIGNED NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_non_operating_days_date` (`calendar_date`),
  KEY `idx_non_operating_days_created_by` (`created_by`),
  CONSTRAINT `fk_non_operating_days_created_by`
    FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Días no operativos (festivos, cierres institucionales). No generan cierre automático.';

-- ============================================================================
-- 6. MOVIMIENTOS (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `movements` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `device_id` BIGINT UNSIGNED NOT NULL,
  `device_serial` VARCHAR(80) NOT NULL COMMENT 'Copia histórica al momento del movimiento',
  `device_brand` VARCHAR(60) NOT NULL COMMENT 'Copia histórica al momento del movimiento',
  `device_model` VARCHAR(60) NULL COMMENT 'Copia histórica al momento del movimiento',
  `device_color` VARCHAR(40) NOT NULL COMMENT 'Copia histórica al momento del movimiento',
  `apprentice_id` BIGINT UNSIGNED NOT NULL,
  `apprentice_document` VARCHAR(20) NOT NULL COMMENT 'Copia histórica al momento del movimiento',
  `apprentice_name` VARCHAR(160) NOT NULL COMMENT 'Copia histórica al momento del movimiento',
  `guard_id` BIGINT UNSIGNED NOT NULL,
  `type` ENUM('ENTRADA', 'SALIDA') NOT NULL,
  `occurred_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Hora oficial UTC generada por el servidor',
  `gate_id` BIGINT UNSIGNED NULL,
  `gate` VARCHAR(30) NOT NULL COMMENT 'Copia histórica del nombre de la portería',
  `photo_path` VARCHAR(255) NULL COMMENT 'Ruta privada; nunca public/',
  `anomaly_flag` ENUM('NINGUNA', 'ANOMALIA_SIN_SALIDA', 'SALIDA_CON_ENTRADAS_PENDIENTES')
    NOT NULL DEFAULT 'NINGUNA',
  `observations` TEXT NULL,
  `closes_movement_id` BIGINT UNSIGNED NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_movements_closes_movement` (`closes_movement_id`),
  KEY `idx_movements_occurred_at` (`occurred_at`),
  KEY `idx_movements_device_occurred` (`device_id`, `occurred_at`),
  KEY `idx_movements_apprentice_document` (`apprentice_document`),
  KEY `idx_movements_apprentice_id` (`apprentice_id`, `occurred_at`),
  KEY `idx_movements_type_occurred` (`type`, `occurred_at`),
  KEY `idx_movements_anomaly_flag` (`anomaly_flag`),
  KEY `idx_movements_guard` (`guard_id`, `occurred_at`),
  KEY `idx_movements_gate` (`gate_id`, `occurred_at`),
  CONSTRAINT `fk_movements_device`
    FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_movements_apprentice`
    FOREIGN KEY (`apprentice_id`) REFERENCES `apprentices` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_movements_guard`
    FOREIGN KEY (`guard_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_movements_gate`
    FOREIGN KEY (`gate_id`) REFERENCES `gates` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  -- ON UPDATE RESTRICT: MySQL no permite una acción referencial en cascada
  -- sobre una columna que también participa en un CHECK. Los movimientos son
  -- inmutables, así que no se requiere CASCADE.
  CONSTRAINT `fk_movements_closes`
    FOREIGN KEY (`closes_movement_id`) REFERENCES `movements` (`id`)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_movements_closes_only_exit`
    CHECK (
      (`type` = 'SALIDA' AND `closes_movement_id` IS NOT NULL)
      OR (`type` = 'ENTRADA' AND `closes_movement_id` IS NULL)
    ),
  CONSTRAINT `chk_movements_anomaly_by_type`
    CHECK (
      (`type` = 'ENTRADA' AND `anomaly_flag` IN ('NINGUNA', 'ANOMALIA_SIN_SALIDA'))
      OR (`type` = 'SALIDA' AND `anomaly_flag` IN ('NINGUNA', 'SALIDA_CON_ENTRADAS_PENDIENTES'))
    ),
  CONSTRAINT `chk_movements_anomaly_requires_observation`
    CHECK (`anomaly_flag` <> 'ANOMALIA_SIN_SALIDA' OR (`observations` IS NOT NULL AND CHAR_LENGTH(TRIM(`observations`)) > 0)),
  CONSTRAINT `chk_movements_private_photo`
    CHECK (`photo_path` IS NULL OR `photo_path` NOT LIKE 'public/%'),
  CONSTRAINT `chk_movements_gate_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`gate`)) > 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Movimientos inmutables de ENTRADA/SALIDA. No se actualizan ni se eliminan.';

-- ============================================================================
-- 7. CORRECCIONES AUDITADAS (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `movement_corrections` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `movement_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `field` VARCHAR(50) NOT NULL,
  `old_value` TEXT NULL,
  `new_value` TEXT NULL,
  `reason` VARCHAR(500) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_movement_corrections_movement` (`movement_id`, `created_at`),
  KEY `idx_movement_corrections_user` (`user_id`, `created_at`),
  CONSTRAINT `fk_movement_corrections_movement`
    FOREIGN KEY (`movement_id`) REFERENCES `movements` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_movement_corrections_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `chk_movement_corrections_field_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`field`)) > 0),
  CONSTRAINT `chk_movement_corrections_reason_length`
    CHECK (CHAR_LENGTH(TRIM(`reason`)) >= 10)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Correcciones auditadas. Cada fila conserva valor anterior, nuevo y motivo.';

-- ============================================================================
-- 8. REVISIONES DE ANOMALÍA (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `anomaly_reviews` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `movement_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `notes` VARCHAR(500) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_anomaly_reviews_movement` (`movement_id`, `created_at`),
  KEY `idx_anomaly_reviews_user` (`user_id`, `created_at`),
  CONSTRAINT `fk_anomaly_reviews_movement`
    FOREIGN KEY (`movement_id`) REFERENCES `movements` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_anomaly_reviews_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Una anomalía está revisada cuando tiene al menos una fila. No modifica el movimiento.';

-- ============================================================================
-- 9. BITÁCORA DE AUDITORÍA (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NULL COMMENT 'NULL = Sistema',
  `action` VARCHAR(80) NOT NULL,
  `entity` VARCHAR(60) NOT NULL,
  `entity_id` BIGINT UNSIGNED NULL,
  `old_values` JSON NULL,
  `new_values` JSON NULL,
  `ip` VARCHAR(45) NOT NULL,
  `user_agent` VARCHAR(255) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_audit_logs_created_at` (`created_at`),
  KEY `idx_audit_logs_entity` (`entity`, `entity_id`),
  KEY `idx_audit_logs_user` (`user_id`, `created_at`),
  KEY `idx_audit_logs_action` (`action`, `created_at`),
  CONSTRAINT `fk_audit_logs_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `chk_audit_logs_action_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`action`)) > 0),
  CONSTRAINT `chk_audit_logs_entity_not_empty`
    CHECK (CHAR_LENGTH(TRIM(`entity`)) > 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Bitácora inmutable. No contiene contraseñas ni tokens.';

-- ============================================================================
-- 10. IMPRESIONES DE ETIQUETA (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `label_prints` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `device_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `reason` ENUM('INICIAL', 'PERDIDA', 'DETERIORO', 'CAMBIO') NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_label_prints_device` (`device_id`, `created_at`),
  KEY `idx_label_prints_user` (`user_id`, `created_at`),
  CONSTRAINT `fk_label_prints_device`
    FOREIGN KEY (`device_id`) REFERENCES `devices` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_label_prints_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Generación o reimpresión de etiquetas Code128 GD-<serial>.';

-- ============================================================================
-- 11. CIERRES DE JORNADA
-- ============================================================================
CREATE TABLE IF NOT EXISTS `shift_closures` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `business_date` DATE NOT NULL,
  `closed_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `closed_by` BIGINT UNSIGNED NULL COMMENT 'NULL = Sistema',
  `pending_count` INT UNSIGNED NOT NULL DEFAULT 0,
  `closure_type` ENUM('AUTOMATICO', 'MANUAL') NOT NULL DEFAULT 'AUTOMATICO',
  `reason` VARCHAR(500) NULL,
  `notes` TEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_shift_closures_business_date` (`business_date`),
  KEY `idx_shift_closures_closed_by` (`closed_by`),
  CONSTRAINT `fk_shift_closures_closed_by`
    FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT `chk_shift_closures_pending_count`
    CHECK (`pending_count` >= 0),
  CONSTRAINT `chk_shift_closures_manual_requires_reason`
    CHECK (
      (`closure_type` = 'AUTOMATICO' AND `closed_by` IS NULL)
      OR (
        `closure_type` = 'MANUAL'
        AND `closed_by` IS NOT NULL
        AND `reason` IS NOT NULL
        AND CHAR_LENGTH(TRIM(`reason`)) >= 10
      )
    )
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Marca histórica del cierre de jornada. Idempotente por business_date.';

-- ============================================================================
-- 12. MOVIMIENTOS PENDIENTES POR CIERRE (append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `shift_closure_movements` (
  `shift_closure_id` BIGINT UNSIGNED NOT NULL,
  `movement_id` BIGINT UNSIGNED NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`shift_closure_id`, `movement_id`),
  KEY `idx_shift_closure_movements_movement` (`movement_id`),
  CONSTRAINT `fk_shift_closure_movements_closure`
    FOREIGN KEY (`shift_closure_id`) REFERENCES `shift_closures` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_shift_closure_movements_movement`
    FOREIGN KEY (`movement_id`) REFERENCES `movements` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Estancias abiertas marcadas como pendientes en un cierre.';

-- ============================================================================
-- 13. REVISIÓN DE PENDIENTES (extensión append-only)
-- ============================================================================
CREATE TABLE IF NOT EXISTS `pending_stay_reviews` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `shift_closure_id` BIGINT UNSIGNED NOT NULL,
  `movement_id` BIGINT UNSIGNED NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `notes` VARCHAR(500) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pending_stay_reviews_closure_movement` (`shift_closure_id`, `movement_id`),
  KEY `idx_pending_stay_reviews_movement` (`movement_id`),
  KEY `idx_pending_stay_reviews_user` (`user_id`, `created_at`),
  CONSTRAINT `fk_pending_stay_reviews_closure`
    FOREIGN KEY (`shift_closure_id`) REFERENCES `shift_closures` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_pending_stay_reviews_movement`
    FOREIGN KEY (`movement_id`) REFERENCES `movements` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_pending_stay_reviews_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `chk_pending_stay_reviews_notes`
    CHECK (CHAR_LENGTH(TRIM(`notes`)) > 0)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci
  COMMENT='Revisión de una salida pendiente sin modificar el movimiento original.';

-- ============================================================================
-- 14. REGLAS DE INTEGRIDAD PROGRAMADAS
-- ----------------------------------------------------------------------------
-- Estas reglas refuerzan en la base de datos lo que la aplicación también
-- valida. Se ejecutan con el DEFINER del script (usuario administrador).
-- Para restaurar un respaldo con marcas históricas se debe activar:
--   SET @gerdis_restore = 1;
-- ============================================================================

DROP PROCEDURE IF EXISTS `sp_gerdis_immutable`;

DELIMITER $$
CREATE PROCEDURE `sp_gerdis_immutable`(
  IN p_object VARCHAR(64),
  IN p_action VARCHAR(20)
)
BEGIN
  DECLARE v_message VARCHAR(128);
  SET v_message = CONCAT(p_object, ' es inmutable; ', p_action, ' no está permitido');
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_message;
END$$
DELIMITER ;

-- 14.1 Generación de hora oficial, copias históricas y validación de estancia
DROP TRIGGER IF EXISTS `trg_movements_before_insert`;

DELIMITER $$
CREATE TRIGGER `trg_movements_before_insert`
BEFORE INSERT ON `movements`
FOR EACH ROW
BEGIN
  DECLARE v_restore TINYINT DEFAULT COALESCE(@gerdis_restore, 0);
  DECLARE v_device_serial VARCHAR(80);
  DECLARE v_device_brand VARCHAR(60);
  DECLARE v_device_model VARCHAR(60);
  DECLARE v_device_color VARCHAR(40);
  DECLARE v_device_active BOOLEAN;
  DECLARE v_apprentice_document VARCHAR(20);
  DECLARE v_apprentice_name VARCHAR(160);
  DECLARE v_apprentice_active BOOLEAN;
  DECLARE v_gate_id BIGINT UNSIGNED;
  DECLARE v_gate_name VARCHAR(30);
  DECLARE v_entry_device_id BIGINT UNSIGNED;
  DECLARE v_entry_apprentice_id BIGINT UNSIGNED;
  DECLARE v_entry_document VARCHAR(20);
  DECLARE v_entry_name VARCHAR(160);
  DECLARE v_entry_occurred_at DATETIME;

  IF v_restore = 0 THEN
    SET NEW.occurred_at = UTC_TIMESTAMP();
    SET NEW.created_at = UTC_TIMESTAMP();
  ELSE
    IF NEW.occurred_at IS NULL THEN
      SET NEW.occurred_at = UTC_TIMESTAMP();
    END IF;
    IF NEW.created_at IS NULL THEN
      SET NEW.created_at = UTC_TIMESTAMP();
    END IF;
  END IF;

  IF NEW.type = 'ENTRADA' THEN
    IF NEW.closes_movement_id IS NOT NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una ENTRADA no puede cerrar otro movimiento';
    END IF;

    SELECT serial, brand, model, color, active
      INTO v_device_serial, v_device_brand, v_device_model, v_device_color, v_device_active
      FROM devices
      WHERE id = NEW.device_id;

    IF v_device_serial IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El equipo indicado no existe';
    END IF;

    IF v_restore = 0 AND v_device_active = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un equipo inactivo no puede registrar una ENTRADA';
    END IF;

    SELECT document, CONCAT_WS(' ', first_name, last_name), active
      INTO v_apprentice_document, v_apprentice_name, v_apprentice_active
      FROM apprentices
      WHERE id = NEW.apprentice_id;

    IF v_apprentice_document IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El aprendiz indicado no existe';
    END IF;

    IF v_restore = 0 AND v_apprentice_active = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un aprendiz inactivo no puede registrar una ENTRADA';
    END IF;

    IF v_restore = 0 THEN
      SET NEW.device_serial = v_device_serial;
      SET NEW.device_brand = v_device_brand;
      SET NEW.device_model = v_device_model;
      SET NEW.device_color = v_device_color;
      SET NEW.apprentice_document = v_apprentice_document;
      SET NEW.apprentice_name = v_apprentice_name;
    END IF;

    IF NEW.anomaly_flag = 'SALIDA_CON_ENTRADAS_PENDIENTES' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SALIDA_CON_ENTRADAS_PENDIENTES solo aplica a SALIDAS';
    END IF;

    IF v_restore = 0
       AND NEW.anomaly_flag = 'ANOMALIA_SIN_SALIDA'
       AND (NEW.observations IS NULL OR CHAR_LENGTH(TRIM(NEW.observations)) = 0) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La anomalía ANOMALIA_SIN_SALIDA exige observaciones';
    END IF;

  ELSEIF NEW.type = 'SALIDA' THEN
    IF NEW.closes_movement_id IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una SALIDA debe indicar la ENTRADA que cierra';
    END IF;

    SELECT device_id, apprentice_id, apprentice_document, apprentice_name, occurred_at
      INTO v_entry_device_id, v_entry_apprentice_id, v_entry_document, v_entry_name, v_entry_occurred_at
      FROM movements
      WHERE id = NEW.closes_movement_id
        AND type = 'ENTRADA';

    IF v_entry_device_id IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ENTRADA que se intenta cerrar no existe o no es una ENTRADA';
    END IF;

    IF v_entry_device_id <> NEW.device_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La SALIDA debe pertenecer al mismo equipo de la ENTRADA';
    END IF;

    IF EXISTS (SELECT 1 FROM movements WHERE closes_movement_id = NEW.closes_movement_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La ENTRADA ya fue cerrada por otra SALIDA';
    END IF;

    IF v_entry_occurred_at > NEW.occurred_at THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La SALIDA no puede ser anterior a la ENTRADA que cierra';
    END IF;

    IF v_restore = 0 THEN
      SET NEW.apprentice_id = v_entry_apprentice_id;
      SET NEW.apprentice_document = v_entry_document;
      SET NEW.apprentice_name = v_entry_name;

      SELECT serial, brand, model, color
        INTO v_device_serial, v_device_brand, v_device_model, v_device_color
        FROM devices
        WHERE id = NEW.device_id;

      SET NEW.device_serial = v_device_serial;
      SET NEW.device_brand = v_device_brand;
      SET NEW.device_model = v_device_model;
      SET NEW.device_color = v_device_color;
    END IF;

    IF NEW.anomaly_flag = 'ANOMALIA_SIN_SALIDA' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ANOMALIA_SIN_SALIDA solo aplica a ENTRADAS';
    END IF;

  ELSE
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de movimiento inválido';
  END IF;

  IF NEW.gate_id IS NOT NULL THEN
    SELECT name INTO v_gate_name
      FROM gates
      WHERE id = NEW.gate_id AND active = 1;

    IF v_gate_name IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La portería indicada no existe o está inactiva';
    END IF;

    IF v_restore = 0 THEN
      SET NEW.gate = v_gate_name;
    END IF;
  ELSE
    SELECT id, name INTO v_gate_id, v_gate_name
      FROM gates
      WHERE name = NEW.gate AND active = 1;

    IF v_gate_name IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La portería indicada no existe o está inactiva';
    END IF;

    SET NEW.gate_id = v_gate_id;

    IF v_restore = 0 THEN
      SET NEW.gate = v_gate_name;
    END IF;
  END IF;

  IF NEW.gate IS NULL OR CHAR_LENGTH(TRIM(NEW.gate)) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La portería es obligatoria';
  END IF;
END$$
DELIMITER ;

-- 14.2 Hora oficial del cierre de jornada
DROP TRIGGER IF EXISTS `trg_shift_closures_before_insert`;

DELIMITER $$
CREATE TRIGGER `trg_shift_closures_before_insert`
BEFORE INSERT ON `shift_closures`
FOR EACH ROW
BEGIN
  IF COALESCE(@gerdis_restore, 0) = 0 THEN
    SET NEW.closed_at = UTC_TIMESTAMP();
    SET NEW.created_at = UTC_TIMESTAMP();
  ELSE
    IF NEW.closed_at IS NULL THEN
      SET NEW.closed_at = UTC_TIMESTAMP();
    END IF;
    IF NEW.created_at IS NULL THEN
      SET NEW.created_at = UTC_TIMESTAMP();
    END IF;
  END IF;
END$$
DELIMITER ;

-- 14.3 Inmutabilidad: no UPDATE
DROP TRIGGER IF EXISTS `trg_movements_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_movements_no_update`
BEFORE UPDATE ON `movements`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('movements', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_movement_corrections_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_movement_corrections_no_update`
BEFORE UPDATE ON `movement_corrections`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('movement_corrections', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_anomaly_reviews_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_anomaly_reviews_no_update`
BEFORE UPDATE ON `anomaly_reviews`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('anomaly_reviews', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_audit_logs_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_audit_logs_no_update`
BEFORE UPDATE ON `audit_logs`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('audit_logs', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_label_prints_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_label_prints_no_update`
BEFORE UPDATE ON `label_prints`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('label_prints', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_shift_closure_movements_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_shift_closure_movements_no_update`
BEFORE UPDATE ON `shift_closure_movements`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('shift_closure_movements', 'UPDATE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_pending_stay_reviews_no_update`;

DELIMITER $$
CREATE TRIGGER `trg_pending_stay_reviews_no_update`
BEFORE UPDATE ON `pending_stay_reviews`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('pending_stay_reviews', 'UPDATE');
END$$
DELIMITER ;

-- 14.3 Inmutabilidad: no DELETE. Se aplica a todas las tablas históricas y a
-- los catálogos que nunca se eliminan físicamente (se desactivan).
DROP TRIGGER IF EXISTS `trg_users_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_users_no_delete`
BEFORE DELETE ON `users`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('users', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_apprentices_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_apprentices_no_delete`
BEFORE DELETE ON `apprentices`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('apprentices', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_devices_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_devices_no_delete`
BEFORE DELETE ON `devices`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('devices', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_movements_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_movements_no_delete`
BEFORE DELETE ON `movements`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('movements', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_movement_corrections_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_movement_corrections_no_delete`
BEFORE DELETE ON `movement_corrections`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('movement_corrections', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_anomaly_reviews_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_anomaly_reviews_no_delete`
BEFORE DELETE ON `anomaly_reviews`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('anomaly_reviews', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_audit_logs_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_audit_logs_no_delete`
BEFORE DELETE ON `audit_logs`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('audit_logs', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_label_prints_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_label_prints_no_delete`
BEFORE DELETE ON `label_prints`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('label_prints', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_shift_closures_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_shift_closures_no_delete`
BEFORE DELETE ON `shift_closures`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('shift_closures', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_shift_closure_movements_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_shift_closure_movements_no_delete`
BEFORE DELETE ON `shift_closure_movements`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('shift_closure_movements', 'DELETE');
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS `trg_pending_stay_reviews_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_pending_stay_reviews_no_delete`
BEFORE DELETE ON `pending_stay_reviews`
FOR EACH ROW
BEGIN
  CALL sp_gerdis_immutable('pending_stay_reviews', 'DELETE');
END$$
DELIMITER ;

-- ============================================================================
-- 15. RESUMEN
-- ============================================================================
SELECT
  '01-schema.sql ejecutado' AS resultado,
  COUNT(*) AS tablas_dominio_y_soporte
FROM information_schema.tables
WHERE table_schema = DATABASE()
  AND table_type = 'BASE TABLE'
  AND table_name IN (
    'users', 'apprentices', 'devices', 'gates', 'operating_calendar',
    'non_operating_days', 'movements', 'movement_corrections',
    'anomaly_reviews', 'audit_logs', 'label_prints', 'shift_closures',
    'shift_closure_movements', 'pending_stay_reviews'
  );
