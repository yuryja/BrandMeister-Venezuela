-- ====================================================================
-- Migración 010: Privacidad en registros de actividad y contacto (RGPD)
--
-- Los registros dejan de guardar la IP completa. En su lugar guardan
-- ip_hash: una huella diaria (HMAC con clave del servidor, que cambia cada día),
-- suficiente para los frenos de abuso (intentos de acceso y mensajes por hora).
--
-- Las IPs que ya existen se borran (ip_address queda vacío).
--
-- Ejecutar en phpMyAdmin (cPanel) antes de desplegar el código. Es seguro ejecutarla dos veces.
-- ====================================================================

-- bm_activity_logs
SET @col_exists := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_activity_logs' AND COLUMN_NAME = 'ip_hash');
SET @sql := IF(@col_exists = 0, 'ALTER TABLE `bm_activity_logs` ADD COLUMN `ip_hash` CHAR(64) NULL AFTER `ip_address`', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists := (SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_activity_logs' AND INDEX_NAME = 'idx_log_action_hash');
SET @sql := IF(@idx_exists = 0, 'ALTER TABLE `bm_activity_logs` ADD INDEX `idx_log_action_hash` (`action`, `ip_hash`, `created_at`)', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `bm_activity_logs` SET `ip_address` = NULL WHERE `ip_address` IS NOT NULL;

-- bm_contact_messages
SET @col_exists := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_contact_messages' AND COLUMN_NAME = 'ip_hash');
SET @sql := IF(@col_exists = 0, 'ALTER TABLE `bm_contact_messages` ADD COLUMN `ip_hash` CHAR(64) NULL AFTER `ip_address`', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists := (SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_contact_messages' AND INDEX_NAME = 'idx_contacto_hash_fecha');
SET @sql := IF(@idx_exists = 0, 'ALTER TABLE `bm_contact_messages` ADD INDEX `idx_contacto_hash_fecha` (`ip_hash`, `created_at`)', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `bm_contact_messages` SET `ip_address` = NULL WHERE `ip_address` IS NOT NULL;
