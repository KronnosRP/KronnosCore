-- --------------------------------------------------------
-- Servidor:                     127.0.0.1
-- Versão do servidor:           13.1.2-MariaDB - MariaDB Server
-- OS do Servidor:               Win64
-- HeidiSQL Versão:              12.23.0.7453
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Copiando estrutura do banco de dados para kronnoscore
CREATE DATABASE IF NOT EXISTS `kronnoscore` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `kronnoscore`;

-- Copiando estrutura para tabela kronnoscore.bank
CREATE TABLE IF NOT EXISTS `bank` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `receiver_identifier` varchar(255) NOT NULL,
  `receiver_name` varchar(255) NOT NULL,
  `sender_identifier` varchar(255) NOT NULL,
  `sender_name` varchar(255) NOT NULL,
  `date` varchar(255) NOT NULL,
  `value` int(50) NOT NULL,
  `type` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.bank: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.bank_transfer
CREATE TABLE IF NOT EXISTS `bank_transfer` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` int(11) NOT NULL,
  `identifier` varchar(50) NOT NULL,
  `price` varchar(50) NOT NULL,
  `name` varchar(50) NOT NULL,
  `time` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.bank_transfer: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.bjornstriper
CREATE TABLE IF NOT EXISTS `bjornstriper` (
  `Empresa` varchar(50) DEFAULT NULL,
  `Fundos` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.bjornstriper: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.cc_boletim
CREATE TABLE IF NOT EXISTS `cc_boletim` (
  `token` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `nuser_id` int(11) NOT NULL,
  `image` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'images/profile.png',
  `tempo` int(11) NOT NULL,
  `multa` int(11) NOT NULL,
  `fianca` int(11) NOT NULL,
  `descricao` varchar(255) DEFAULT NULL,
  `info` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`info`)),
  `status` varchar(255) NOT NULL DEFAULT 'Aberto',
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`token`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.cc_boletim: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_admin_actions
CREATE TABLE IF NOT EXISTS `kg_admin_actions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `admin_source` int(11) DEFAULT NULL,
  `admin_name` varchar(128) NOT NULL,
  `admin_user_id` varchar(64) DEFAULT NULL,
  `action` varchar(64) NOT NULL,
  `target_source` int(11) DEFAULT NULL,
  `target_name` varchar(128) DEFAULT NULL,
  `target_user_id` varchar(64) DEFAULT NULL,
  `details_json` longtext DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_kg_admin_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_admin_actions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_bans
CREATE TABLE IF NOT EXISTS `kg_bans` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ban_id` varchar(64) NOT NULL,
  `player_name` varchar(128) NOT NULL,
  `user_id` varchar(64) DEFAULT NULL,
  `license` varchar(128) DEFAULT NULL,
  `license2` varchar(128) DEFAULT NULL,
  `discord` varchar(128) DEFAULT NULL,
  `fivem` varchar(128) DEFAULT NULL,
  `steam` varchar(128) DEFAULT NULL,
  `live` varchar(128) DEFAULT NULL,
  `xbl` varchar(128) DEFAULT NULL,
  `ip_hash` varchar(128) DEFAULT NULL,
  `reason` varchar(512) NOT NULL,
  `evidence_json` longtext DEFAULT NULL,
  `risk_score` int(11) NOT NULL DEFAULT 0,
  `banned_by` varchar(128) NOT NULL,
  `ban_type` enum('temp','permanent') NOT NULL,
  `expires_at` datetime DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_kg_ban_id` (`ban_id`),
  KEY `idx_kg_ban_license` (`license`),
  KEY `idx_kg_ban_discord` (`discord`),
  KEY `idx_kg_ban_user` (`user_id`),
  KEY `idx_kg_ban_active` (`active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_bans: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_config
CREATE TABLE IF NOT EXISTS `kg_config` (
  `key` varchar(128) NOT NULL,
  `value_json` longtext NOT NULL,
  `updated_by` varchar(128) NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_config: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_detections
CREATE TABLE IF NOT EXISTS `kg_detections` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `player_name` varchar(128) NOT NULL,
  `source` int(11) NOT NULL,
  `user_id` varchar(64) DEFAULT NULL,
  `license` varchar(128) DEFAULT NULL,
  `detection_type` varchar(96) NOT NULL,
  `severity` varchar(16) NOT NULL,
  `risk_score_added` int(11) NOT NULL,
  `details_json` longtext DEFAULT NULL,
  `coords_json` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_kg_detection_license` (`license`),
  KEY `idx_kg_detection_type` (`detection_type`),
  KEY `idx_kg_detection_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_detections: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_logs
CREATE TABLE IF NOT EXISTS `kg_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `log_type` varchar(64) NOT NULL,
  `message` varchar(512) NOT NULL,
  `data_json` longtext DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_kg_log_type` (`log_type`),
  KEY `idx_kg_log_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_logs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kg_trusted_players
CREATE TABLE IF NOT EXISTS `kg_trusted_players` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `identifier_type` varchar(32) NOT NULL,
  `identifier_value` varchar(128) NOT NULL,
  `note` varchar(256) DEFAULT NULL,
  `added_by` varchar(128) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_kg_trusted_identifier` (`identifier_type`,`identifier_value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela kronnoscore.kg_trusted_players: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.kronnos_garages_data
CREATE TABLE IF NOT EXISTS `kronnos_garages_data` (
  `id` varchar(50) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `blip_coords` longtext DEFAULT NULL,
  `spawn_coords` longtext DEFAULT NULL,
  `blip_sprite` int(11) DEFAULT NULL,
  `blip_color` int(11) DEFAULT NULL,
  `slots` int(11) DEFAULT NULL,
  `type` varchar(50) DEFAULT 'public',
  `permission` varchar(100) DEFAULT '',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.kronnos_garages_data: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.mirtin_homes
CREATE TABLE IF NOT EXISTS `mirtin_homes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `tipo` varchar(15000) NOT NULL,
  `price` int(11) NOT NULL,
  `coords` varchar(50) NOT NULL,
  `garagem` text DEFAULT '{}',
  `chaves` int(11) DEFAULT NULL,
  `minBau` int(11) NOT NULL,
  `permissao` varchar(50) NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 1,
  `maxMoradores` int(11) NOT NULL DEFAULT 3,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.mirtin_homes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.mirtin_users_homes
CREATE TABLE IF NOT EXISTS `mirtin_users_homes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `tipo` varchar(50) NOT NULL,
  `houseID` int(11) NOT NULL,
  `proprietario` int(11) NOT NULL,
  `moradores` text DEFAULT '{}',
  `bau` text DEFAULT '{}',
  `armario` text DEFAULT '{}',
  `interior` int(11) NOT NULL,
  `iptu` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.mirtin_users_homes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.police_bulletins
CREATE TABLE IF NOT EXISTS `police_bulletins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `acusado_id` int(11) NOT NULL,
  `policial_id` int(11) NOT NULL,
  `descricao` text DEFAULT NULL,
  `crimes` text DEFAULT NULL,
  `atenuantes` text DEFAULT NULL,
  `data` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.police_bulletins: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.police_fines
CREATE TABLE IF NOT EXISTS `police_fines` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `officer_id` int(11) NOT NULL,
  `amount` int(11) NOT NULL,
  `reason` text NOT NULL,
  `date` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.police_fines: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.police_logs
CREATE TABLE IF NOT EXISTS `police_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `action` varchar(50) NOT NULL,
  `details` text DEFAULT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.police_logs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.tablet_ocorrencias
CREATE TABLE IF NOT EXISTS `tablet_ocorrencias` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `autor_id` int(11) NOT NULL,
  `autor_nome` varchar(100) DEFAULT NULL,
  `acusado_id` int(11) NOT NULL,
  `acusado_nome` varchar(100) DEFAULT NULL,
  `crimes` text NOT NULL,
  `atenuantes` text DEFAULT NULL,
  `descricao` text NOT NULL,
  `data_criacao` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.tablet_ocorrencias: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_cameras
CREATE TABLE IF NOT EXISTS `vrp_cameras` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) DEFAULT 'Câmera',
  `x` float DEFAULT 0,
  `y` float DEFAULT 0,
  `z` float DEFAULT 0,
  `rot_x` float DEFAULT 0,
  `rot_y` float DEFAULT 0,
  `rot_z` float DEFAULT 0,
  `fov` float DEFAULT 60,
  `creator_id` int(11) DEFAULT NULL,
  `model` varchar(50) DEFAULT 'prop_cctv_cam_06a',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_cameras: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_homes_permissions
CREATE TABLE IF NOT EXISTS `vrp_homes_permissions` (
  `home` varchar(50) NOT NULL,
  `owner` int(11) NOT NULL,
  `tax` int(11) DEFAULT 0,
  `garage` int(1) DEFAULT 1,
  PRIMARY KEY (`home`,`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_homes_permissions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_logs
CREATE TABLE IF NOT EXISTS `vrp_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `type` varchar(50) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_logs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_multas
CREATE TABLE IF NOT EXISTS `vrp_multas` (
  `multas` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_multas: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_priority
CREATE TABLE IF NOT EXISTS `vrp_priority` (
  `priority` int(10) DEFAULT NULL,
  `steam` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_priority: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_prison
CREATE TABLE IF NOT EXISTS `vrp_prison` (
  `user_id` int(11) NOT NULL,
  `prison_time` int(11) DEFAULT 0,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_prison: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_shops
CREATE TABLE IF NOT EXISTS `vrp_shops` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `security` varchar(255) NOT NULL DEFAULT '1',
  `price` int(11) DEFAULT NULL,
  `forsale` tinyint(1) DEFAULT NULL,
  `stock` text DEFAULT NULL,
  `maxstock` int(11) DEFAULT NULL,
  `vault` int(11) DEFAULT NULL,
  `maxvault` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_shops: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_srv_data
CREATE TABLE IF NOT EXISTS `vrp_srv_data` (
  `dkey` varchar(100) NOT NULL,
  `dvalue` text DEFAULT NULL,
  PRIMARY KEY (`dkey`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_srv_data: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_data
CREATE TABLE IF NOT EXISTS `vrp_user_data` (
  `user_id` int(11) NOT NULL,
  `dkey` varchar(100) NOT NULL,
  `dvalue` text DEFAULT NULL,
  PRIMARY KEY (`user_id`,`dkey`),
  CONSTRAINT `fk_user_data_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_data: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_fines
CREATE TABLE IF NOT EXISTS `vrp_user_fines` (
  `user_id` int(11) NOT NULL,
  `fine` int(11) DEFAULT 0,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_fines: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_homes
CREATE TABLE IF NOT EXISTS `vrp_user_homes` (
  `user_id` int(11) NOT NULL,
  `home` varchar(255) NOT NULL,
  `number` int(11) DEFAULT NULL,
  PRIMARY KEY (`user_id`,`home`),
  CONSTRAINT `fk_user_homes_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_homes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_identities
CREATE TABLE IF NOT EXISTS `vrp_user_identities` (
  `user_id` int(11) NOT NULL,
  `registration` varchar(20) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `firstname` varchar(50) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `age` int(11) DEFAULT NULL,
  `driverlicense` int(1) NOT NULL DEFAULT 0,
  `fugitive` int(1) NOT NULL DEFAULT 0,
  `crimerecord` int(1) NOT NULL DEFAULT 0,
  `gunlicense` int(1) NOT NULL DEFAULT 0,
  `foto` varchar(200) DEFAULT NULL,
  `extrato` text DEFAULT '{}',
  `pincode` text DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  KEY `registration` (`registration`),
  KEY `phone` (`phone`),
  CONSTRAINT `fk_user_identities_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_identities: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_ids
CREATE TABLE IF NOT EXISTS `vrp_user_ids` (
  `identifier` varchar(100) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`identifier`),
  KEY `fk_user_ids_users` (`user_id`),
  CONSTRAINT `fk_user_ids_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_ids: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_moneys
CREATE TABLE IF NOT EXISTS `vrp_user_moneys` (
  `user_id` int(11) NOT NULL,
  `bank` int(11) DEFAULT NULL,
  `paypal` int(11) DEFAULT 0,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_user_moneys_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_moneys: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_user_vehicles
CREATE TABLE IF NOT EXISTS `vrp_user_vehicles` (
  `user_id` int(11) NOT NULL,
  `vehicle` varchar(100) NOT NULL,
  `detido` int(1) NOT NULL DEFAULT 0,
  `time` varchar(24) NOT NULL DEFAULT '0',
  `engine` int(4) NOT NULL DEFAULT 1000,
  `body` int(4) NOT NULL DEFAULT 1000,
  `fuel` int(3) NOT NULL DEFAULT 100,
  `ipva` varchar(50) DEFAULT NULL,
  `alugado` tinyint(4) NOT NULL DEFAULT 0,
  `data_alugado` text DEFAULT NULL,
  `estado` text DEFAULT '[]',
  `portamalas` text DEFAULT '{}',
  `state` int(11) DEFAULT 1,
  `plate` varchar(20) DEFAULT 'KRONNOS',
  `mods` text DEFAULT NULL,
  PRIMARY KEY (`user_id`,`vehicle`),
  CONSTRAINT `fk_user_vehicles_users` FOREIGN KEY (`user_id`) REFERENCES `vrp_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_user_vehicles: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela kronnoscore.vrp_users
CREATE TABLE IF NOT EXISTS `vrp_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `whitelisted` tinyint(1) DEFAULT NULL,
  `banned` tinyint(1) DEFAULT NULL,
  `ip` varchar(255) NOT NULL DEFAULT '0.0.0',
  `last_login` varchar(255) NOT NULL DEFAULT '0.0.0',
  `coins` int(50) NOT NULL DEFAULT 0,
  `lastLogin` int(11) DEFAULT NULL,
  `socialSupport` varchar(255) NOT NULL DEFAULT '0',
  `tempoTotal` int(11) DEFAULT 0,
  `license` varchar(255) DEFAULT NULL,
  `ultimo_login` varchar(255) DEFAULT NULL,
  `whitelist` tinyint(1) DEFAULT 0,
  `paypal` int(11) DEFAULT 0,
  `deleted` int(11) DEFAULT 0,
  `Motivo_BAN` varchar(255) DEFAULT NULL,
  `Motivo_UNBAN` varchar(255) DEFAULT NULL,
  `health` int(11) DEFAULT 400,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela kronnoscore.vrp_users: ~0 rows (aproximadamente)

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
