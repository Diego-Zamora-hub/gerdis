-- ============================================================================
-- GERDIS - Script 03: usuarios de base de datos y permisos mínimos
-- ----------------------------------------------------------------------------
-- Crea tres usuarios separados:
--   gerdis_app    : usuario de la aplicación Laravel.
--   gerdis_report : usuario de solo lectura para reportes.
--   gerdis_maint  : usuario de mantenimiento/migraciones.
--
-- Las contraseñas NO se escriben en el repositorio. Se pasan como variables
-- de sesión o con scripts/apply-all.ps1. Si no se pasan, se usan valores de
-- marcador que deben cambiarse antes de producción.
--
-- Ejecución:
--   mysql -u root -p --default-character-set=utf8mb4 < 03-app-users.sql
--
-- O con variables:
--   SET @app_password = '...';
--   SET @report_password = '...';
--   SET @maintenance_password = '...';
--   SOURCE 03-app-users.sql;
--
-- Requiere que 01-schema.sql y 06-laravel-infrastructure.sql ya se hayan
-- ejecutado, porque los GRANT referencian esas tablas.
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';

USE `gerdis`;

-- ---------------------------------------------------------------------------
-- Contraseñas de sesión. Reemplace los marcadores antes de ejecutar.
-- ---------------------------------------------------------------------------
SET @app_password = COALESCE(@app_password, 'CHANGE_ME_APP_PASSWORD');
SET @report_password = COALESCE(@report_password, 'CHANGE_ME_REPORT_PASSWORD');
SET @maintenance_password = COALESCE(@maintenance_password, 'CHANGE_ME_MAINT_PASSWORD');

-- ---------------------------------------------------------------------------
-- Creación de usuarios. Se usa SQL dinámico para no incrustar contraseñas.
-- ---------------------------------------------------------------------------
SET @sql = CONCAT(
  'CREATE USER IF NOT EXISTS ''gerdis_app''@''%'' IDENTIFIED BY ',
  QUOTE(@app_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = CONCAT(
  'ALTER USER ''gerdis_app''@''%'' IDENTIFIED BY ',
  QUOTE(@app_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = CONCAT(
  'CREATE USER IF NOT EXISTS ''gerdis_report''@''%'' IDENTIFIED BY ',
  QUOTE(@report_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = CONCAT(
  'ALTER USER ''gerdis_report''@''%'' IDENTIFIED BY ',
  QUOTE(@report_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = CONCAT(
  'CREATE USER IF NOT EXISTS ''gerdis_maint''@''%'' IDENTIFIED BY ',
  QUOTE(@maintenance_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = CONCAT(
  'ALTER USER ''gerdis_maint''@''%'' IDENTIFIED BY ',
  QUOTE(@maintenance_password)
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------------------------------------------------------------------
-- Permisos del usuario de aplicación (mínimo privilegio)
-- ---------------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE ON `gerdis`.`users` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE ON `gerdis`.`apprentices` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE ON `gerdis`.`devices` TO 'gerdis_app'@'%';

GRANT SELECT, INSERT ON `gerdis`.`movements` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`movement_corrections` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`anomaly_reviews` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`audit_logs` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`label_prints` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`shift_closure_movements` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT ON `gerdis`.`pending_stay_reviews` TO 'gerdis_app'@'%';

GRANT SELECT, INSERT, UPDATE ON `gerdis`.`shift_closures` TO 'gerdis_app'@'%';

-- Tablas de configuración: el Administrador puede mantenerlas, pero no borrar
-- porterías ni filas del calendario semanal. Los días no operativos sí pueden
-- eliminarse porque son configuración, no historia.
GRANT SELECT, INSERT, UPDATE ON `gerdis`.`gates` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE ON `gerdis`.`operating_calendar` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`non_operating_days` TO 'gerdis_app'@'%';

-- Infraestructura de Laravel (06-laravel-infrastructure.sql)
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`sessions` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`cache` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`cache_locks` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`jobs` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`job_batches` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`failed_jobs` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`password_reset_tokens` TO 'gerdis_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON `gerdis`.`migrations` TO 'gerdis_app'@'%';

-- ---------------------------------------------------------------------------
-- Permisos del usuario de reportes: solo lectura.
-- ---------------------------------------------------------------------------
GRANT SELECT ON `gerdis`.* TO 'gerdis_report'@'%';

-- ---------------------------------------------------------------------------
-- Permisos del usuario de mantenimiento: DDL y DML para migraciones,
-- respaldos y tareas controladas. Las tablas históricas siguen protegidas
-- por los triggers de inmutabilidad.
-- ---------------------------------------------------------------------------
GRANT ALL PRIVILEGES ON `gerdis`.* TO 'gerdis_maint'@'%';

-- SHOW_ROUTINE es un privilegio global y no está incluido en ALL PRIVILEGES
-- de una base. Lo necesita mysqldump --routines para respaldar
-- sp_gerdis_immutable.
GRANT SHOW_ROUTINE ON *.* TO 'gerdis_maint'@'%';

FLUSH PRIVILEGES;

-- ---------------------------------------------------------------------------
-- Verificación
-- ---------------------------------------------------------------------------
SELECT
  CASE
    WHEN @app_password LIKE 'CHANGE_ME%'
      THEN 'ADVERTENCIA: gerdis_app conserva la contraseña de marcador'
    ELSE 'OK: gerdis_app tiene contraseña personalizada'
  END AS estado_app,
  CASE
    WHEN @report_password LIKE 'CHANGE_ME%'
      THEN 'ADVERTENCIA: gerdis_report conserva la contraseña de marcador'
    ELSE 'OK: gerdis_report tiene contraseña personalizada'
  END AS estado_report,
  CASE
    WHEN @maintenance_password LIKE 'CHANGE_ME%'
      THEN 'ADVERTENCIA: gerdis_maint conserva la contraseña de marcador'
    ELSE 'OK: gerdis_maint tiene contraseña personalizada'
  END AS estado_maint;

SELECT
  `user`,
  `host`
FROM `mysql`.`user`
WHERE `user` IN ('gerdis_app', 'gerdis_report', 'gerdis_maint')
ORDER BY `user`;

SHOW GRANTS FOR 'gerdis_app'@'%';
SHOW GRANTS FOR 'gerdis_report'@'%';
SHOW GRANTS FOR 'gerdis_maint'@'%';
