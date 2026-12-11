-- ====================================================================
-- Migración 009: Privacidad de visitantes (RGPD)
--
-- Deja de guardar la IP completa de cada visitante:
--   visitor_id   identificador anónimo y diario (HMAC con secreto del servidor).
--                Cambia cada día, así que no permite seguir a nadie de un día a otro.
--   ip_address   se vacía. Las IPs antiguas se reducen a los dos primeros octetos
--                (IPv4) o a los tres primeros bloques (IPv6) antes de vaciarse, para
--                conservar el conteo aproximado de visitantes del histórico.
--   bm_geo_cache guarda la ubicación por HMAC de la IP durante 30 días, sin la IP.
--
-- Ejecutar en phpMyAdmin (cPanel). Es seguro ejecutarla dos veces.
-- ====================================================================

SET @col_exists := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_analytics_events' AND COLUMN_NAME = 'visitor_id');
SET @sql := IF(@col_exists = 0, 'ALTER TABLE `bm_analytics_events` ADD COLUMN `visitor_id` VARCHAR(64) NULL AFTER `ip_address`', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Histórico: IP reducida a red (/16 en IPv4, /48 en IPv6) como identificador de visitante
UPDATE `bm_analytics_events`
SET `visitor_id` = CONCAT('historico:', IF(`ip_address` LIKE '%:%',
      SUBSTRING_INDEX(`ip_address`, ':', 3),
      SUBSTRING_INDEX(`ip_address`, '.', 2)))
WHERE `visitor_id` IS NULL AND `ip_address` IS NOT NULL;

-- Se borran las IPs completas
UPDATE `bm_analytics_events` SET `ip_address` = NULL WHERE `ip_address` IS NOT NULL;

-- Índices: el antiguo por IP ya no sirve
SET @idx_exists := (SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_analytics_events' AND INDEX_NAME = 'idx_ip');
SET @sql := IF(@idx_exists > 0, 'ALTER TABLE `bm_analytics_events` DROP INDEX `idx_ip`', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists := (SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bm_analytics_events' AND INDEX_NAME = 'idx_visitor_fecha');
SET @sql := IF(@idx_exists = 0, 'ALTER TABLE `bm_analytics_events` ADD INDEX `idx_visitor_fecha` (`visitor_id`, `created_at`)', 'SELECT 1');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

CREATE TABLE IF NOT EXISTS `bm_geo_cache` (
  `ip_hash` CHAR(64) NOT NULL,
  `country_code` VARCHAR(3) NULL,
  `country_name` VARCHAR(100) NULL,
  `city` VARCHAR(100) NULL,
  `latitude` DECIMAL(10, 7) NULL,
  `longitude` DECIMAL(10, 7) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ip_hash`),
  INDEX `idx_geo_fecha` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
