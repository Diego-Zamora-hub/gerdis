-- ============================================================================
-- GERDIS - Prueba de permisos con el usuario de aplicación
-- ----------------------------------------------------------------------------
-- Ejecutar como gerdis_app, después de checks/00-create-permission-procedure.sql:
--   mysql -u gerdis_app -p gerdis < checks/checks-as-app.sql
--
-- Resultado esperado:
--   * Todas las operaciones marcadas "debe ser DENEGADO" deben dar DENEGADO.
--   * Las operaciones marcadas "debe ser PERMITIDO" deben dar PERMITIDO.
-- ============================================================================

SELECT
  CURRENT_USER() AS `usuario`,
  DATABASE() AS `base_de_datos`,
  UTC_TIMESTAMP() AS `fecha_utc`;

CALL `sp_gerdis_permissions_self_test`();
