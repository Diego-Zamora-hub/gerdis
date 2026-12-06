-- ============================================================================
-- GERDIS - Script 05: verificación del esquema, datos, permisos e integridad
-- ----------------------------------------------------------------------------
-- Ejecutar como usuario administrador o de mantenimiento:
--   mysql -u root -p --default-character-set=utf8mb4 < 05-checks.sql
--
-- Las consultas de este archivo son de solo lectura. La prueba activa de
-- DELETE/UPDATE se ejecuta aparte con checks/checks-as-app.sql para no
-- abortar este informe.
--
-- Guarde la salida como evidencia:
--   mysql ... < 05-checks.sql > docs/evidencias/mysql/checks.txt
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';

USE `gerdis`;

SELECT '=== 1. ENTORNO ===' AS seccion;
SELECT
  VERSION() AS `mysql_version`,
  DATABASE() AS `base_de_datos`,
  @@character_set_database AS `charset`,
  @@collation_database AS `collation`,
  @@session.time_zone AS `zona_horaria_sesion`,
  @@sql_mode AS `sql_mode`;

SELECT '=== 2. TABLAS BASE (esperadas 22 con infraestructura Laravel) ===' AS seccion;
SELECT
  `table_name`,
  `engine`,
  `table_collation`,
  `table_comment`
FROM information_schema.tables
WHERE `table_schema` = DATABASE()
  AND `table_type` = 'BASE TABLE'
ORDER BY `table_name`;

SELECT
  'Total tablas base' AS `check_name`,
  COUNT(*) AS `actual`,
  22 AS `esperado`,
  IF(COUNT(*) = 22, 'PASS', 'REVISAR') AS `resultado`
FROM information_schema.tables
WHERE `table_schema` = DATABASE()
  AND `table_type` = 'BASE TABLE';

SELECT '=== 3. VISTAS (esperadas 10) ===' AS seccion;
SELECT `table_name` AS `vista`
FROM information_schema.views
WHERE `table_schema` = DATABASE()
ORDER BY `table_name`;

SELECT
  'Total vistas' AS `check_name`,
  COUNT(*) AS `actual`,
  10 AS `esperado`,
  IF(COUNT(*) = 10, 'PASS', 'REVISAR') AS `resultado`
FROM information_schema.views
WHERE `table_schema` = DATABASE();

SELECT '=== 4. COLUMNAS POR TABLA ===' AS seccion;
SELECT
  `table_name`,
  COUNT(*) AS `columnas`,
  SUM(CASE WHEN `is_nullable` = 'NO' THEN 1 ELSE 0 END) AS `obligatorias`,
  SUM(CASE WHEN `is_nullable` = 'YES' THEN 1 ELSE 0 END) AS `opcionales`
FROM information_schema.columns
WHERE `table_schema` = DATABASE()
GROUP BY `table_name`
ORDER BY `table_name`;

SELECT '=== 5. RESTRICCIONES ÚNICAS Y CLAVES ===' AS seccion;
SELECT
  `table_name`,
  `index_name`,
  IF(`non_unique` = 0, 'UNIQUE', 'INDEX') AS `tipo`,
  GROUP_CONCAT(`column_name` ORDER BY `seq_in_index`) AS `columnas`
FROM information_schema.statistics
WHERE `table_schema` = DATABASE()
GROUP BY `table_name`, `index_name`, `non_unique`
ORDER BY `table_name`, `non_unique`, `index_name`;

SELECT '=== 6. CLAVES FORÁNEAS ===' AS seccion;
SELECT
  `table_name`,
  `constraint_name`,
  `column_name`,
  `referenced_table_name`,
  `referenced_column_name`
FROM information_schema.key_column_usage
WHERE `table_schema` = DATABASE()
  AND `referenced_table_name` IS NOT NULL
ORDER BY `table_name`, `constraint_name`, `ordinal_position`;

SELECT '=== 7. RESTRICCIONES CHECK ===' AS seccion;
SELECT
  tc.`table_name`,
  cc.`constraint_name`,
  cc.`check_clause`
FROM information_schema.check_constraints cc
JOIN information_schema.table_constraints tc
  ON tc.`constraint_schema` = cc.`constraint_schema`
 AND tc.`constraint_name` = cc.`constraint_name`
WHERE cc.`constraint_schema` = DATABASE()
ORDER BY tc.`table_name`, cc.`constraint_name`;

SELECT '=== 8. TRIGGERS (esperados 20) ===' AS seccion;
SELECT
  `event_object_table` AS `tabla`,
  `trigger_name`,
  `action_timing`,
  `event_manipulation`
FROM information_schema.triggers
WHERE `trigger_schema` = DATABASE()
ORDER BY `event_object_table`, `action_timing`, `event_manipulation`;

SELECT
  'Total triggers' AS `check_name`,
  COUNT(*) AS `actual`,
  20 AS `esperado`,
  IF(COUNT(*) = 20, 'PASS', 'REVISAR') AS `resultado`
FROM information_schema.triggers
WHERE `trigger_schema` = DATABASE();

SELECT '=== 9. DATOS INICIALES ===' AS seccion;
SELECT 'Porterías activas' AS `dato`, COUNT(*) AS `actual`, 2 AS `esperado`,
       IF(COUNT(*) = 2, 'PASS', 'REVISAR') AS `resultado`
FROM `gates` WHERE `active` = TRUE
UNION ALL
SELECT 'Calendario semanal', COUNT(*), 7,
       IF(COUNT(*) = 7, 'PASS', 'REVISAR')
FROM `operating_calendar`
UNION ALL
SELECT 'Días operativos', COUNT(*), 6,
       IF(COUNT(*) = 6, 'PASS', 'REVISAR')
FROM `operating_calendar` WHERE `is_operating` = TRUE
UNION ALL
SELECT 'Administradores activos', COUNT(*), 1,
       IF(COUNT(*) >= 1, 'PASS', 'REVISAR')
FROM `users` WHERE `role` = 'ADMINISTRADOR' AND `active` = TRUE
UNION ALL
SELECT 'Migraciones base marcadas', COUNT(*), 3,
       IF(COUNT(*) >= 3, 'PASS', 'REVISAR')
FROM `migrations`
WHERE `migration` IN (
  '0001_01_01_000000_create_users_table',
  '0001_01_01_000001_create_cache_table',
  '0001_01_01_000002_create_jobs_table'
);

SELECT
  `id`, `email`, `role`, `active`, `must_change_password`,
  CHAR_LENGTH(`password_hash`) AS `longitud_hash`
FROM `users`
WHERE `role` = 'ADMINISTRADOR'
ORDER BY `id`;

SELECT '=== 10. CALENDARIO OPERATIVO ===' AS seccion;
SELECT
  `weekday`,
  CASE `weekday`
    WHEN 1 THEN 'Lunes'
    WHEN 2 THEN 'Martes'
    WHEN 3 THEN 'Miércoles'
    WHEN 4 THEN 'Jueves'
    WHEN 5 THEN 'Viernes'
    WHEN 6 THEN 'Sábado'
    WHEN 7 THEN 'Domingo'
  END AS `dia`,
  `is_operating`,
  `opens_at`,
  `closes_at`,
  `timezone`
FROM `operating_calendar`
ORDER BY `weekday`;

SELECT '=== 11. PERMISOS DEL USUARIO DE APLICACIÓN ===' AS seccion;
SELECT
  `table_name`,
  `privilege_type`
FROM information_schema.table_privileges
WHERE `grantee` = '''gerdis_app''@''%'''
  AND `table_schema` = DATABASE()
ORDER BY `table_name`, `privilege_type`;

SELECT
  'Privilegios peligrosos en gerdis_app' AS `check_name`,
  COUNT(*) AS `actual`,
  0 AS `esperado`,
  IF(COUNT(*) = 0, 'PASS', 'FALLA') AS `resultado`
FROM information_schema.table_privileges
WHERE `grantee` = '''gerdis_app''@''%'''
  AND `table_schema` = DATABASE()
  AND (
    (`table_name` IN ('movements', 'movement_corrections', 'anomaly_reviews', 'audit_logs', 'label_prints', 'shift_closure_movements', 'pending_stay_reviews')
     AND `privilege_type` IN ('UPDATE', 'DELETE'))
    OR
    (`table_name` IN ('users', 'apprentices', 'devices', 'shift_closures')
     AND `privilege_type` = 'DELETE')
  );

SELECT '=== 12. INTEGRIDAD DE MOVIMIENTOS ===' AS seccion;
SELECT
  'SALIDAS sin ENTRADA que cierren' AS `check_name`,
  COUNT(*) AS `actual`,
  0 AS `esperado`,
  IF(COUNT(*) = 0, 'PASS', 'FALLA') AS `resultado`
FROM `movements`
WHERE `type` = 'SALIDA' AND `closes_movement_id` IS NULL
UNION ALL
SELECT
  'ENTRADAS que cierran otro movimiento',
  COUNT(*),
  0,
  IF(COUNT(*) = 0, 'PASS', 'FALLA')
FROM `movements`
WHERE `type` = 'ENTRADA' AND `closes_movement_id` IS NOT NULL
UNION ALL
SELECT
  'Barcodes que no cumplen GD-<serial>',
  COUNT(*),
  0,
  IF(COUNT(*) = 0, 'PASS', 'FALLA')
FROM `devices`
WHERE `barcode` <> CONCAT('GD-', `serial`)
UNION ALL
SELECT
  'Anomalías sin observación',
  COUNT(*),
  0,
  IF(COUNT(*) = 0, 'PASS', 'FALLA')
FROM `movements`
WHERE `anomaly_flag` = 'ANOMALIA_SIN_SALIDA'
  AND (`observations` IS NULL OR CHAR_LENGTH(TRIM(`observations`)) = 0)
UNION ALL
SELECT
  'Revisiones sobre movimientos sin anomalía',
  COUNT(*),
  0,
  IF(COUNT(*) = 0, 'PASS', 'FALLA')
FROM `anomaly_reviews` ar
JOIN `movements` m ON m.`id` = ar.`movement_id`
WHERE m.`anomaly_flag` = 'NINGUNA'
UNION ALL
SELECT
  'Movimientos en cierres que no son ENTRADA',
  COUNT(*),
  0,
  IF(COUNT(*) = 0, 'PASS', 'FALLA')
FROM `shift_closure_movements` scm
JOIN `movements` m ON m.`id` = scm.`movement_id`
WHERE m.`type` <> 'ENTRADA';

SELECT '=== 13. COHERENCIA DE CIERRES ===' AS seccion;
SELECT
  sc.`id`,
  sc.`business_date`,
  sc.`pending_count`,
  COUNT(scm.`movement_id`) AS `movimientos_vinculados`,
  IF(sc.`pending_count` = COUNT(scm.`movement_id`), 'PASS', 'REVISAR') AS `resultado`
FROM `shift_closures` sc
LEFT JOIN `shift_closure_movements` scm ON scm.`shift_closure_id` = sc.`id`
GROUP BY sc.`id`, sc.`business_date`, sc.`pending_count`
HAVING sc.`pending_count` <> COUNT(scm.`movement_id`);

SELECT
  'Cierres con pending_count incoherente' AS `check_name`,
  COUNT(*) AS `actual`,
  0 AS `esperado`,
  IF(COUNT(*) = 0, 'PASS', 'REVISAR') AS `resultado`
FROM (
  SELECT sc.`id`
  FROM `shift_closures` sc
  LEFT JOIN `shift_closure_movements` scm ON scm.`shift_closure_id` = sc.`id`
  GROUP BY sc.`id`, sc.`pending_count`
  HAVING sc.`pending_count` <> COUNT(scm.`movement_id`)
) x;

SELECT '=== 14. ESTADO DE CUSTODIA (muestra) ===' AS seccion;
SELECT
  `custody_state`,
  COUNT(*) AS `equipos`
FROM `vw_device_custody`
GROUP BY `custody_state`
ORDER BY `custody_state`;

SELECT '=== 15. RESUMEN DE PERMISOS POR USUARIO ===' AS seccion;
SELECT
  `grantee`,
  COUNT(*) AS `privilegios`
FROM information_schema.table_privileges
WHERE `table_schema` = DATABASE()
GROUP BY `grantee`
ORDER BY `grantee`;

SELECT '=== 16. NOTA SOBRE PRUEBA DE INMUTABILIDAD ===' AS seccion;
SELECT
  'Ejecute checks/checks-as-app.sql con el usuario gerdis_app. Un DELETE o UPDATE sobre una tabla histórica debe fallar con ERROR 1142.' AS `instruccion`;
