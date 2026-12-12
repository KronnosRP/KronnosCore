-- ========================================================
-- KRONNOS SOLUTIONS | KRONNOSCORE
-- Desenvolvedor: Kronnos
-- Empresa: Kronnos Solutions
-- Projeto: KronnosCore
-- Descrição: Código-fonte do recurso tabletpolicia: database.sql.
-- ========================================================
-- Tabelas necessárias para o funcionamento do Tablet Policial

CREATE TABLE IF NOT EXISTS `police_bulletins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `acusado_id` int(11) NOT NULL,
  `policial_id` int(11) NOT NULL,
  `descricao` text DEFAULT NULL,
  `crimes` text DEFAULT NULL,
  `atenuantes` text DEFAULT NULL,
  `data` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `police_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `action` varchar(50) NOT NULL,
  `details` text DEFAULT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Nota: Certifique-se de que as tabelas vrp_users, vrp_user_identities e vrp_user_fines já existem no seu banco de dados (padrão vRPEX).
