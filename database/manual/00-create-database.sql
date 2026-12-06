-- ============================================================================
-- GERDIS - Gestión y Registro de Dispositivos del SENA
-- Script 00: creación de la base de datos
-- ----------------------------------------------------------------------------
-- Motor objetivo : MySQL 8.4
-- Charset        : utf8mb4
-- Collation      : utf8mb4_0900_ai_ci
-- Zona horaria   : UTC (+00:00) para la sesión
--
-- Este script NO crea usuarios. Los usuarios y permisos se crean en
-- 03-app-users.sql.
--
-- Ejecución:
--   mysql -u root -p --default-character-set=utf8mb4 < 00-create-database.sql
-- ============================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';
SET sql_mode = 'STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION,ERROR_FOR_DIVISION_BY_ZERO,NO_ZERO_DATE,NO_ZERO_IN_DATE';

CREATE DATABASE IF NOT EXISTS `gerdis`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE `gerdis`;

-- La base de datos debe quedar en UTF-8 y UTC. En MySQL 8.4 la zona horaria
-- con nombre puede no estar cargada; por eso se usa el desplazamiento +00:00.
ALTER DATABASE `gerdis`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

SELECT
  DATABASE() AS base_de_datos,
  @@character_set_database AS charset,
  @@collation_database AS collation,
  @@session.time_zone AS zona_horaria_sesion,
  VERSION() AS version_mysql;
