-- ============================================================================
-- GERDIS - Procedimiento auxiliar para probar permisos como gerdis_app
-- ----------------------------------------------------------------------------
-- Ejecutar UNA VEZ como administrador:
--   mysql -u root -p < checks/00-create-permission-procedure.sql
--
-- Luego, como gerdis_app:
--   mysql -u gerdis_app -p gerdis < checks/checks-as-app.sql
--
-- El procedimiento es SQL SECURITY INVOKER: al ejecutarlo gerdis_app, cada
-- sentencia interna se evalúa con los privilegios de gerdis_app. Los errores
-- se capturan para reportar DENEGADO sin abortar toda la prueba.
-- ============================================================================

USE `gerdis`;

DROP PROCEDURE IF EXISTS `sp_gerdis_permissions_self_test`;

DELIMITER $$
CREATE PROCEDURE `sp_gerdis_permissions_self_test`()
SQL SECURITY INVOKER
BEGIN
  DECLARE v_result VARCHAR(20);
  DECLARE v_count BIGINT;

  -- -----------------------------------------------------------------------
  -- Operaciones que deben ser DENEGADAS
  -- -----------------------------------------------------------------------
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `movements` WHERE 1 = 0;
    SELECT 'DELETE movements' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `movements` SET `observations` = `observations` WHERE 1 = 0;
    SELECT 'UPDATE movements' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `movement_corrections` WHERE 1 = 0;
    SELECT 'DELETE movement_corrections' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `movement_corrections` SET `reason` = `reason` WHERE 1 = 0;
    SELECT 'UPDATE movement_corrections' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `anomaly_reviews` WHERE 1 = 0;
    SELECT 'DELETE anomaly_reviews' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `anomaly_reviews` SET `notes` = `notes` WHERE 1 = 0;
    SELECT 'UPDATE anomaly_reviews' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `audit_logs` WHERE 1 = 0;
    SELECT 'DELETE audit_logs' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `audit_logs` SET `action` = `action` WHERE 1 = 0;
    SELECT 'UPDATE audit_logs' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `label_prints` WHERE 1 = 0;
    SELECT 'DELETE label_prints' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `label_prints` SET `reason` = `reason` WHERE 1 = 0;
    SELECT 'UPDATE label_prints' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `shift_closure_movements` WHERE 1 = 0;
    SELECT 'DELETE shift_closure_movements' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `shift_closure_movements` SET `created_at` = `created_at` WHERE 1 = 0;
    SELECT 'UPDATE shift_closure_movements' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `pending_stay_reviews` WHERE 1 = 0;
    SELECT 'DELETE pending_stay_reviews' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `pending_stay_reviews` SET `notes` = `notes` WHERE 1 = 0;
    SELECT 'UPDATE pending_stay_reviews' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `users` WHERE 1 = 0;
    SELECT 'DELETE users' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `apprentices` WHERE 1 = 0;
    SELECT 'DELETE apprentices' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `devices` WHERE 1 = 0;
    SELECT 'DELETE devices' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `shift_closures` WHERE 1 = 0;
    SELECT 'DELETE shift_closures' AS `prueba`, v_result AS `resultado`, 'debe ser DENEGADO' AS `esperado`;
  END;

  -- -----------------------------------------------------------------------
  -- Operaciones que deben ser PERMITIDAS
  -- -----------------------------------------------------------------------
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    SELECT COUNT(*) INTO v_count FROM `movements`;
    SELECT 'SELECT movements' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    SELECT COUNT(*) INTO v_count FROM `vw_device_custody`;
    SELECT 'SELECT vw_device_custody' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `users` SET `active` = `active` WHERE 1 = 0;
    SELECT 'UPDATE users' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `devices` SET `active` = `active` WHERE 1 = 0;
    SELECT 'UPDATE devices' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    UPDATE `shift_closures` SET `notes` = `notes` WHERE 1 = 0;
    SELECT 'UPDATE shift_closures' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;

  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET v_result = 'DENEGADO';
    SET v_result = 'PERMITIDO';
    DELETE FROM `non_operating_days` WHERE 1 = 0;
    SELECT 'DELETE non_operating_days' AS `prueba`, v_result AS `resultado`, 'debe ser PERMITIDO' AS `esperado`;
  END;
END$$
DELIMITER ;

GRANT EXECUTE ON PROCEDURE `gerdis`.`sp_gerdis_permissions_self_test` TO 'gerdis_app'@'%';
FLUSH PRIVILEGES;

SELECT 'Procedimiento sp_gerdis_permissions_self_test creado y autorizado para gerdis_app.' AS resultado;
