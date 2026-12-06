-- ============================================================================
-- GERDIS - Script 02: datos iniciales y de referencia
-- ----------------------------------------------------------------------------
-- Contenido:
--   * Porterías Portería 1 y Portería 2.
--   * Calendario operativo: lunes a sábado, 06:00-22:00, America/Bogota.
--   * Domingo no operativo.
--   * Administrador inicial (solo si se entrega @admin_password_hash).
--
-- El script es idempotente. No contiene datos personales reales ni datos de
-- demostración. La contraseña inicial NO se escribe en el repositorio.
--
-- Para crear el Administrador inicial use:
--   powershell -ExecutionPolicy Bypass -File scripts/create-initial-admin.ps1
--
-- O pase las variables en una sesión de mysql:
--   SET @admin_email = 'admin@sena.edu.co';
--   SET @admin_name  = 'Administrador GERDIS';
--   SET @admin_password_hash = '<hash bcrypt o argon2id generado con PHP>';
--   SOURCE 02-reference-data.sql;
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';

USE `gerdis`;

-- ---------------------------------------------------------------------------
-- Porterías configurables
-- ---------------------------------------------------------------------------
INSERT INTO `gates` (`name`, `description`, `active`, `sort_order`)
VALUES
  ('Portería 1', 'Portería principal de operación', TRUE, 1),
  ('Portería 2', 'Portería secundaria de operación', TRUE, 2)
AS `new`
ON DUPLICATE KEY UPDATE
  `description` = `new`.`description`,
  `active` = `new`.`active`,
  `sort_order` = `new`.`sort_order`;

-- ---------------------------------------------------------------------------
-- Calendario semanal por defecto
-- weekday: 1=lunes ... 7=domingo
-- ---------------------------------------------------------------------------
INSERT INTO `operating_calendar`
  (`weekday`, `is_operating`, `opens_at`, `closes_at`, `timezone`)
VALUES
  (1, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (2, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (3, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (4, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (5, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (6, TRUE,  '06:00:00', '22:00:00', 'America/Bogota'),
  (7, FALSE, NULL, NULL, 'America/Bogota')
AS `new`
ON DUPLICATE KEY UPDATE
  `is_operating` = `new`.`is_operating`,
  `opens_at` = `new`.`opens_at`,
  `closes_at` = `new`.`closes_at`,
  `timezone` = `new`.`timezone`;

-- ---------------------------------------------------------------------------
-- Administrador inicial
-- La contraseña debe llegar como hash. Si no se suministra, no se crea el
-- usuario y el script lo informa. El usuario debe cambiarla en el primer
-- ingreso (must_change_password = TRUE).
-- ---------------------------------------------------------------------------
SET @admin_email = COALESCE(@admin_email, 'admin@sena.edu.co');
SET @admin_name = COALESCE(@admin_name, 'Administrador GERDIS');

INSERT INTO `users`
  (`name`, `email`, `password_hash`, `role`, `active`, `must_change_password`)
SELECT
  @admin_name,
  @admin_email,
  @admin_password_hash,
  'ADMINISTRADOR',
  TRUE,
  TRUE
WHERE @admin_password_hash IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM `users` WHERE `email` = @admin_email
  );

-- ---------------------------------------------------------------------------
-- Verificación de datos iniciales
-- ---------------------------------------------------------------------------
SELECT 'Porterías activas' AS dato, COUNT(*) AS cantidad, 2 AS esperado
FROM `gates`
WHERE `active` = TRUE
UNION ALL
SELECT 'Días de calendario', COUNT(*), 7
FROM `operating_calendar`
UNION ALL
SELECT 'Días operativos', COUNT(*), 6
FROM `operating_calendar`
WHERE `is_operating` = TRUE
UNION ALL
SELECT 'Administradores activos', COUNT(*), 1
FROM `users`
WHERE `role` = 'ADMINISTRADOR' AND `active` = TRUE;

SELECT
  CASE
    WHEN @admin_password_hash IS NULL
      THEN 'ADVERTENCIA: no se creó el Administrador inicial porque @admin_password_hash no fue suministrado. Use scripts/create-initial-admin.ps1.'
    ELSE 'Administrador inicial procesado (si el correo ya existía, no se modificó).'
  END AS nota_administrador;
