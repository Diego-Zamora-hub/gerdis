-- ============================================================================
-- GERDIS - Script 04: vistas de consulta, dashboard y reportes
-- ----------------------------------------------------------------------------
-- Las vistas usan SQL SECURITY INVOKER para que los permisos del usuario que
-- consulta se apliquen también a las tablas base.
--
-- America/Bogota no tiene horario de verano; por eso se usa el desplazamiento
-- fijo -05:00 en lugar de CONVERT_TZ con nombres, que exige cargar las tablas
-- de zonas horarias de MySQL.
--
-- Ejecutar después de 01-schema.sql, 06-laravel-infrastructure.sql y
-- 03-app-users.sql.
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';

USE `gerdis`;

-- ---------------------------------------------------------------------------
-- 1. Estancias abiertas (ENTRADA sin SALIDA que la cierre)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_open_stays` AS
SELECT
  m.`id` AS `movement_id`,
  m.`device_id`,
  m.`device_serial`,
  m.`device_brand`,
  m.`device_model`,
  m.`device_color`,
  m.`apprentice_id`,
  m.`apprentice_document`,
  m.`apprentice_name`,
  m.`guard_id`,
  u.`name` AS `guard_name`,
  m.`occurred_at` AS `entered_at`,
  TIMESTAMPDIFF(MINUTE, m.`occurred_at`, UTC_TIMESTAMP()) AS `minutes_open`,
  m.`gate`,
  m.`anomaly_flag`,
  m.`observations`,
  EXISTS (
    SELECT 1
    FROM `shift_closure_movements` scm
    WHERE scm.`movement_id` = m.`id`
  ) AS `has_closure`,
  (
    SELECT MAX(sc.`business_date`)
    FROM `shift_closure_movements` scm
    JOIN `shift_closures` sc ON sc.`id` = scm.`shift_closure_id`
    WHERE scm.`movement_id` = m.`id`
  ) AS `last_closure_date`
FROM `movements` m
JOIN `devices` d ON d.`id` = m.`device_id`
LEFT JOIN `users` u ON u.`id` = m.`guard_id`
WHERE m.`type` = 'ENTRADA'
  AND NOT EXISTS (
    SELECT 1
    FROM `movements` s
    WHERE s.`closes_movement_id` = m.`id`
  );

-- ---------------------------------------------------------------------------
-- 2. Estado de custodia derivado por equipo
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_device_custody` AS
WITH `open_entries` AS (
  SELECT
    m.`id`,
    m.`device_id`,
    m.`occurred_at`
  FROM `movements` m
  WHERE m.`type` = 'ENTRADA'
    AND NOT EXISTS (
      SELECT 1
      FROM `movements` s
      WHERE s.`closes_movement_id` = m.`id`
    )
),
`open_summary` AS (
  SELECT
    `device_id`,
    COUNT(*) AS `open_stays`,
    MAX(`occurred_at`) AS `last_open_at`
  FROM `open_entries`
  GROUP BY `device_id`
),
`pending_summary` AS (
  SELECT
    oe.`device_id`,
    MAX(sc.`business_date`) AS `last_pending_date`
  FROM `open_entries` oe
  JOIN `shift_closure_movements` scm ON scm.`movement_id` = oe.`id`
  JOIN `shift_closures` sc ON sc.`id` = scm.`shift_closure_id`
  GROUP BY oe.`device_id`
),
`last_movement` AS (
  SELECT
    `device_id`,
    `type`,
    `occurred_at`,
    `id`
  FROM (
    SELECT
      m.`device_id`,
      m.`type`,
      m.`occurred_at`,
      m.`id`,
      ROW_NUMBER() OVER (
        PARTITION BY m.`device_id`
        ORDER BY m.`occurred_at` DESC, m.`id` DESC
      ) AS `rn`
    FROM `movements` m
  ) ranked
  WHERE ranked.`rn` = 1
)
SELECT
  d.`id` AS `device_id`,
  d.`serial`,
  d.`barcode`,
  d.`brand`,
  d.`model`,
  d.`color`,
  d.`active`,
  lm.`type` AS `last_movement_type`,
  lm.`occurred_at` AS `last_movement_at`,
  COALESCE(os.`open_stays`, 0) AS `open_stays`,
  os.`last_open_at`,
  ps.`last_pending_date`,
  CASE
    WHEN lm.`type` IS NULL OR lm.`type` = 'SALIDA' THEN 'FUERA'
    WHEN COALESCE(os.`open_stays`, 0) = 0 THEN 'FUERA'
    WHEN ps.`device_id` IS NOT NULL THEN 'PENDIENTE_CIERRE'
    WHEN os.`open_stays` > 1 THEN 'DENTRO_CON_ANOMALIA'
    ELSE 'DENTRO'
  END AS `custody_state`,
  (
    SELECT COUNT(*)
    FROM `movements` m
    WHERE m.`device_id` = d.`id`
      AND m.`anomaly_flag` <> 'NINGUNA'
      AND NOT EXISTS (
        SELECT 1
        FROM `anomaly_reviews` ar
        WHERE ar.`movement_id` = m.`id`
      )
  ) AS `unreviewed_anomalies`
FROM `devices` d
LEFT JOIN `last_movement` lm ON lm.`device_id` = d.`id`
LEFT JOIN `open_summary` os ON os.`device_id` = d.`id`
LEFT JOIN `pending_summary` ps ON ps.`device_id` = d.`id`;

-- ---------------------------------------------------------------------------
-- 3. Salidas pendientes por cierre de jornada
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_pending_stays` AS
SELECT
  sc.`id` AS `shift_closure_id`,
  sc.`business_date`,
  sc.`closed_at`,
  sc.`closure_type`,
  sc.`closed_by`,
  cu.`name` AS `closed_by_name`,
  sc.`pending_count`,
  m.`id` AS `movement_id`,
  m.`device_id`,
  m.`device_serial`,
  m.`device_brand`,
  m.`device_model`,
  m.`device_color`,
  m.`apprentice_id`,
  m.`apprentice_document`,
  m.`apprentice_name`,
  m.`guard_id`,
  gu.`name` AS `guard_name`,
  m.`occurred_at` AS `entered_at`,
  m.`gate`,
  m.`anomaly_flag`,
  m.`observations`,
  EXISTS (
    SELECT 1
    FROM `movements` s
    WHERE s.`closes_movement_id` = m.`id`
  ) AS `resolved_by_exit`,
  (
    SELECT MAX(s.`occurred_at`)
    FROM `movements` s
    WHERE s.`closes_movement_id` = m.`id`
  ) AS `resolved_at`,
  (
    SELECT COUNT(*)
    FROM `pending_stay_reviews` psr
    WHERE psr.`shift_closure_id` = sc.`id`
      AND psr.`movement_id` = m.`id`
  ) AS `review_count`,
  (
    SELECT MAX(psr.`created_at`)
    FROM `pending_stay_reviews` psr
    WHERE psr.`shift_closure_id` = sc.`id`
      AND psr.`movement_id` = m.`id`
  ) AS `last_review_at`,
  CASE
    WHEN EXISTS (
      SELECT 1
      FROM `pending_stay_reviews` psr
      WHERE psr.`shift_closure_id` = sc.`id`
        AND psr.`movement_id` = m.`id`
    ) THEN 'REVISADO'
    WHEN EXISTS (
      SELECT 1
      FROM `movements` s
      WHERE s.`closes_movement_id` = m.`id`
    ) THEN 'RESUELTO'
    ELSE 'PENDIENTE'
  END AS `status`
FROM `shift_closures` sc
JOIN `shift_closure_movements` scm ON scm.`shift_closure_id` = sc.`id`
JOIN `movements` m ON m.`id` = scm.`movement_id`
LEFT JOIN `users` cu ON cu.`id` = sc.`closed_by`
LEFT JOIN `users` gu ON gu.`id` = m.`guard_id`
WHERE m.`type` = 'ENTRADA';

-- ---------------------------------------------------------------------------
-- 4. Anomalías sin revisión
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_unreviewed_anomalies` AS
SELECT
  m.`id` AS `movement_id`,
  m.`device_id`,
  m.`device_serial`,
  m.`device_brand`,
  m.`device_model`,
  m.`device_color`,
  m.`apprentice_document`,
  m.`apprentice_name`,
  m.`type`,
  m.`occurred_at`,
  TIMESTAMPDIFF(MINUTE, m.`occurred_at`, UTC_TIMESTAMP()) AS `age_minutes`,
  m.`gate`,
  m.`anomaly_flag`,
  m.`observations`,
  m.`guard_id`,
  u.`name` AS `guard_name`
FROM `movements` m
LEFT JOIN `users` u ON u.`id` = m.`guard_id`
WHERE m.`anomaly_flag` <> 'NINGUNA'
  AND NOT EXISTS (
    SELECT 1
    FROM `anomaly_reviews` ar
    WHERE ar.`movement_id` = m.`id`
  );

-- ---------------------------------------------------------------------------
-- 5. Actividad diaria en hora de America/Bogota (-05:00)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_daily_activity` AS
SELECT
  DATE(m.`occurred_at` - INTERVAL 5 HOUR) AS `business_date`,
  COUNT(*) AS `total_movements`,
  SUM(CASE WHEN m.`type` = 'ENTRADA' THEN 1 ELSE 0 END) AS `entries`,
  SUM(CASE WHEN m.`type` = 'SALIDA' THEN 1 ELSE 0 END) AS `exits`,
  SUM(CASE WHEN m.`anomaly_flag` <> 'NINGUNA' THEN 1 ELSE 0 END) AS `anomalies`,
  COUNT(DISTINCT m.`device_id`) AS `devices`,
  COUNT(DISTINCT m.`apprentice_document`) AS `apprentices`,
  COUNT(DISTINCT m.`gate_id`) AS `gates`
FROM `movements` m
GROUP BY DATE(m.`occurred_at` - INTERVAL 5 HOUR);

-- ---------------------------------------------------------------------------
-- 6. Historial enriquecido de movimientos
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_movement_history` AS
SELECT
  m.`id` AS `movement_id`,
  m.`occurred_at`,
  DATE(m.`occurred_at` - INTERVAL 5 HOUR) AS `business_date`,
  m.`type`,
  m.`device_id`,
  m.`device_serial`,
  m.`device_brand`,
  m.`device_model`,
  m.`device_color`,
  d.`serial` AS `device_serial_current`,
  d.`active` AS `device_active`,
  m.`apprentice_id`,
  m.`apprentice_document`,
  m.`apprentice_name`,
  m.`guard_id`,
  u.`name` AS `guard_name`,
  m.`gate`,
  m.`photo_path`,
  m.`anomaly_flag`,
  m.`observations`,
  m.`closes_movement_id`,
  cm.`occurred_at` AS `closes_occurred_at`,
  (
    SELECT COUNT(*)
    FROM `movement_corrections` mc
    WHERE mc.`movement_id` = m.`id`
  ) AS `corrections_count`,
  (
    SELECT COUNT(*)
    FROM `anomaly_reviews` ar
    WHERE ar.`movement_id` = m.`id`
  ) AS `reviews_count`
FROM `movements` m
LEFT JOIN `devices` d ON d.`id` = m.`device_id`
LEFT JOIN `users` u ON u.`id` = m.`guard_id`
LEFT JOIN `movements` cm ON cm.`id` = m.`closes_movement_id`;

-- ---------------------------------------------------------------------------
-- 7. Bitácora de auditoría enriquecida
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_audit_trail` AS
SELECT
  a.`id`,
  a.`created_at`,
  a.`user_id`,
  COALESCE(u.`name`, 'Sistema') AS `user_name`,
  a.`action`,
  a.`entity`,
  a.`entity_id`,
  a.`old_values`,
  a.`new_values`,
  a.`ip`,
  a.`user_agent`
FROM `audit_logs` a
LEFT JOIN `users` u ON u.`id` = a.`user_id`;

-- ---------------------------------------------------------------------------
-- 8. Historial de impresiones de etiquetas
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_label_history` AS
SELECT
  lp.`id`,
  lp.`created_at`,
  lp.`device_id`,
  d.`serial`,
  d.`barcode`,
  d.`brand`,
  d.`model`,
  d.`color`,
  lp.`user_id`,
  u.`name` AS `user_name`,
  lp.`reason`
FROM `label_prints` lp
JOIN `devices` d ON d.`id` = lp.`device_id`
LEFT JOIN `users` u ON u.`id` = lp.`user_id`;

-- ---------------------------------------------------------------------------
-- 9. Catálogo de equipos con propietario
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_catalog_devices` AS
SELECT
  d.`id`,
  d.`serial`,
  d.`barcode`,
  d.`brand`,
  d.`model`,
  d.`color`,
  d.`active`,
  d.`owner_apprentice_id`,
  a.`document` AS `owner_document`,
  CONCAT_WS(' ', a.`first_name`, a.`last_name`) AS `owner_name`,
  d.`created_at`,
  d.`updated_at`
FROM `devices` d
LEFT JOIN `apprentices` a ON a.`id` = d.`owner_apprentice_id`;

-- ---------------------------------------------------------------------------
-- 10. Catálogo de aprendices
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vw_catalog_apprentices` AS
SELECT
  a.`id`,
  a.`document`,
  a.`first_name`,
  a.`last_name`,
  CONCAT_WS(' ', a.`first_name`, a.`last_name`) AS `full_name`,
  a.`ficha`,
  a.`program`,
  a.`phone`,
  a.`email`,
  a.`active`,
  a.`created_at`,
  a.`updated_at`
FROM `apprentices` a;

-- ---------------------------------------------------------------------------
-- Permisos sobre las vistas
-- ---------------------------------------------------------------------------
GRANT SELECT ON `gerdis`.`vw_open_stays` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_device_custody` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_pending_stays` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_unreviewed_anomalies` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_daily_activity` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_movement_history` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_audit_trail` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_label_history` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_catalog_devices` TO 'gerdis_app'@'%';
GRANT SELECT ON `gerdis`.`vw_catalog_apprentices` TO 'gerdis_app'@'%';

GRANT SELECT ON `gerdis`.`vw_open_stays` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_device_custody` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_pending_stays` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_unreviewed_anomalies` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_daily_activity` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_movement_history` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_audit_trail` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_label_history` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_catalog_devices` TO 'gerdis_report'@'%';
GRANT SELECT ON `gerdis`.`vw_catalog_apprentices` TO 'gerdis_report'@'%';

FLUSH PRIVILEGES;

SELECT
  '04-views.sql ejecutado' AS resultado,
  COUNT(*) AS vistas_creadas
FROM information_schema.views
WHERE table_schema = DATABASE();
