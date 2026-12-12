-- ========================================================
-- KRONNOS SOLUTIONS | KRONNOSCORE
-- Desenvolvedor: Kronnos
-- Empresa: Kronnos Solutions
-- Projeto: KronnosCore
-- Descrição: Código-fonte do recurso kronnos_guard: kronnos_guard.sql.
-- ========================================================
CREATE TABLE IF NOT EXISTS `kg_bans` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `ban_id` VARCHAR(64) NOT NULL,
  `player_name` VARCHAR(128) NOT NULL,
  `user_id` VARCHAR(64) NULL,
  `license` VARCHAR(128) NULL,
  `license2` VARCHAR(128) NULL,
  `discord` VARCHAR(128) NULL,
  `fivem` VARCHAR(128) NULL,
  `steam` VARCHAR(128) NULL,
  `live` VARCHAR(128) NULL,
  `xbl` VARCHAR(128) NULL,
  `ip_hash` VARCHAR(128) NULL,
  `reason` VARCHAR(512) NOT NULL,
  `evidence_json` LONGTEXT NULL,
  `risk_score` INT NOT NULL DEFAULT 0,
  `banned_by` VARCHAR(128) NOT NULL,
  `ban_type` ENUM('temp','permanent') NOT NULL,
  `expires_at` DATETIME NULL,
  `active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_kg_ban_id` (`ban_id`),
  KEY `idx_kg_ban_license` (`license`),
  KEY `idx_kg_ban_discord` (`discord`),
  KEY `idx_kg_ban_user` (`user_id`),
  KEY `idx_kg_ban_active` (`active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kg_detections` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_name` VARCHAR(128) NOT NULL,
  `source` INT NOT NULL,
  `user_id` VARCHAR(64) NULL,
  `license` VARCHAR(128) NULL,
  `detection_type` VARCHAR(96) NOT NULL,
  `severity` VARCHAR(16) NOT NULL,
  `risk_score_added` INT NOT NULL,
  `details_json` LONGTEXT NULL,
  `coords_json` TEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_kg_detection_license` (`license`),
  KEY `idx_kg_detection_type` (`detection_type`),
  KEY `idx_kg_detection_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kg_logs` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `log_type` VARCHAR(64) NOT NULL,
  `message` VARCHAR(512) NOT NULL,
  `data_json` LONGTEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_kg_log_type` (`log_type`),
  KEY `idx_kg_log_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kg_admin_actions` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `admin_source` INT NULL,
  `admin_name` VARCHAR(128) NOT NULL,
  `admin_user_id` VARCHAR(64) NULL,
  `action` VARCHAR(64) NOT NULL,
  `target_source` INT NULL,
  `target_name` VARCHAR(128) NULL,
  `target_user_id` VARCHAR(64) NULL,
  `details_json` LONGTEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_kg_admin_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kg_trusted_players` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `identifier_type` VARCHAR(32) NOT NULL,
  `identifier_value` VARCHAR(128) NOT NULL,
  `note` VARCHAR(256) NULL,
  `added_by` VARCHAR(128) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_kg_trusted_identifier` (`identifier_type`,`identifier_value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kg_config` (
  `key` VARCHAR(128) NOT NULL,
  `value_json` LONGTEXT NOT NULL,
  `updated_by` VARCHAR(128) NOT NULL,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

