-- ========================================================
-- KRONNOS SOLUTIONS | KRONNOSCORE
-- Desenvolvedor: Kronnos
-- Empresa: Kronnos Solutions
-- Projeto: KronnosCore
-- Descrição: Código-fonte do recurso Kronnos_tuning: migration.sql.
-- ========================================================
-- Kronnos_tuning usa o campo `properties` ja existente na tabela da garagem:
-- vrp_user_vehicles.properties
--
-- Execute apenas se a sua tabela ainda nao possuir esse campo.
-- Nao apaga dados e nao recria tabela.

ALTER TABLE `vrp_user_vehicles`
    ADD COLUMN IF NOT EXISTS `properties` LONGTEXT NULL;
