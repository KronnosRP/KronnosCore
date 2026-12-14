-- WIPE TOTAL para MariaDB 10.4+. Execute somente com o servidor parado e backup verificado.
-- Selecione o banco kronnoscore no HeidiSQL. Não inclua este arquivo na inicialização.
-- O ID 1 é reservado pelo vRP. Não crie um jogador fictício para ocupar esse ID.

DELIMITER //
BEGIN NOT ATOMIC
    DECLARE core_tables INT DEFAULT 0;
    DECLARE counters TEXT DEFAULT '';
    DECLARE target_name VARCHAR(64);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF DATABASE() IS NULL OR BINARY DATABASE() <> 'kronnoscore' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Selecione o banco kronnoscore antes do wipe.';
    END IF;

    -- Só as tabelas conhecidas. Os recursos de garagem e guard podem ainda não ter iniciado.
    -- Apague os filhos antes de vrp_users, mantendo as chaves estrangeiras ativas.
    START TRANSACTION;
    FOR tab IN (
        SELECT TABLE_NAME AS tbl, ENGINE AS storage_engine, AUTO_INCREMENT AS next_id
        FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND BINARY TABLE_NAME IN (
            'bank', 'bank_transfer', 'bjornstriper', 'cc_boletim',
            'mirtin_homes', 'mirtin_users_homes', 'police_bulletins', 'police_fines',
            'police_logs', 'tablet_ocorrencias', 'vrp_cameras', 'vrp_homes_permissions',
            'vrp_logs', 'vrp_multas', 'vrp_priority', 'vrp_prison', 'vrp_shops',
            'vrp_srv_data', 'vrp_user_data', 'vrp_user_fines', 'vrp_user_homes',
            'vrp_user_identities', 'vrp_user_ids', 'vrp_user_moneys', 'vrp_user_vehicles',
            'vrp_users', 'kg_admin_actions', 'kg_bans', 'kg_config', 'kg_detections',
            'kg_logs', 'kg_trusted_players', 'kronnos_garages_data'
        )
        ORDER BY TABLE_NAME = 'vrp_users', TABLE_NAME
    ) DO
        IF tab.storage_engine IS NULL OR tab.storage_engine <> 'InnoDB' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wipe cancelado: tabela fora do InnoDB.';
        END IF;
        IF LEFT(tab.tbl, 3) <> 'kg_' AND tab.tbl <> 'kronnos_garages_data' THEN
            SET core_tables = core_tables + 1;
        END IF;
        EXECUTE IMMEDIATE CONCAT('DELETE FROM `', tab.tbl, '`');
        IF tab.next_id IS NOT NULL AND tab.tbl <> 'vrp_users' THEN
            SET counters = CONCAT(counters, tab.tbl, ',');
        END IF;
    END FOR;
    IF core_tables <> 26 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Wipe cancelado: schema principal incompleto.';
    END IF;
    COMMIT;

    -- ALTER TABLE faz commit implícito. Ajuste os contadores só após a limpeza completa.
    ALTER TABLE vrp_users AUTO_INCREMENT = 2;
    WHILE counters <> '' DO
        SET target_name = SUBSTRING_INDEX(counters, ',', 1);
        EXECUTE IMMEDIATE CONCAT('ALTER TABLE `', target_name, '` AUTO_INCREMENT = 1');
        SET counters = SUBSTRING(counters, LENGTH(target_name) + 2);
    END WHILE;
END//
DELIMITER ;

SELECT COUNT(*) AS jogadores,
       (SELECT AUTO_INCREMENT FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vrp_users') AS proximo_id
FROM vrp_users;
