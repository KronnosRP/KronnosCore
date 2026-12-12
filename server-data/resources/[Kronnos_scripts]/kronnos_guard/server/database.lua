--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: database.lua.

==========================================================
]]
local KG = KronnosGuard
KG.DB = {
    available = false,
    memory = {
        bans = {}, detections = {}, logs = {}, adminActions = {}, trusted = {}, config = {}
    }
}

local schema = {
    [[CREATE TABLE IF NOT EXISTS kg_bans (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
        ban_id VARCHAR(64) NOT NULL,
        player_name VARCHAR(128) NOT NULL,
        user_id VARCHAR(64) NULL,
        license VARCHAR(128) NULL,
        license2 VARCHAR(128) NULL,
        discord VARCHAR(128) NULL,
        fivem VARCHAR(128) NULL,
        steam VARCHAR(128) NULL,
        live VARCHAR(128) NULL,
        xbl VARCHAR(128) NULL,
        ip_hash VARCHAR(128) NULL,
        reason VARCHAR(512) NOT NULL,
        evidence_json LONGTEXT NULL,
        risk_score INT NOT NULL DEFAULT 0,
        banned_by VARCHAR(128) NOT NULL,
        ban_type ENUM('temp','permanent') NOT NULL,
        expires_at DATETIME NULL,
        active TINYINT(1) NOT NULL DEFAULT 1,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (id), UNIQUE KEY uq_kg_ban_id (ban_id),
        KEY idx_kg_ban_license (license), KEY idx_kg_ban_discord (discord),
        KEY idx_kg_ban_user (user_id), KEY idx_kg_ban_active (active)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS kg_detections (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
        player_name VARCHAR(128) NOT NULL, source INT NOT NULL,
        user_id VARCHAR(64) NULL, license VARCHAR(128) NULL,
        detection_type VARCHAR(96) NOT NULL, severity VARCHAR(16) NOT NULL,
        risk_score_added INT NOT NULL, details_json LONGTEXT NULL,
        coords_json TEXT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id), KEY idx_kg_detection_license (license),
        KEY idx_kg_detection_type (detection_type), KEY idx_kg_detection_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS kg_logs (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, log_type VARCHAR(64) NOT NULL,
        message VARCHAR(512) NOT NULL, data_json LONGTEXT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id), KEY idx_kg_log_type (log_type), KEY idx_kg_log_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS kg_admin_actions (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, admin_source INT NULL,
        admin_name VARCHAR(128) NOT NULL, admin_user_id VARCHAR(64) NULL,
        action VARCHAR(64) NOT NULL, target_source INT NULL,
        target_name VARCHAR(128) NULL, target_user_id VARCHAR(64) NULL,
        details_json LONGTEXT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (id), KEY idx_kg_admin_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS kg_trusted_players (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT, identifier_type VARCHAR(32) NOT NULL,
        identifier_value VARCHAR(128) NOT NULL, note VARCHAR(256) NULL,
        added_by VARCHAR(128) NOT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        active TINYINT(1) NOT NULL DEFAULT 1, PRIMARY KEY (id),
        UNIQUE KEY uq_kg_trusted_identifier (identifier_type, identifier_value)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS kg_config (
        `key` VARCHAR(128) NOT NULL, value_json LONGTEXT NOT NULL,
        updated_by VARCHAR(128) NOT NULL, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`key`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]]
}

local function invoke(method, query, parameters)
    if not KG.DB.available then return nil, "database_unavailable" end
    local deferred = promise.new()
    local ok, errorMessage = pcall(function()
        local callback = function(result)
            deferred:resolve({ result = result })
        end
        if method == "query" then
            exports[Config.Database.resource]:query(query, parameters or {}, callback)
        elseif method == "single" then
            exports[Config.Database.resource]:single(query, parameters or {}, callback)
        elseif method == "scalar" then
            exports[Config.Database.resource]:scalar(query, parameters or {}, callback)
        elseif method == "insert" then
            exports[Config.Database.resource]:insert(query, parameters or {}, callback)
        elseif method == "update" then
            exports[Config.Database.resource]:update(query, parameters or {}, callback)
        else
            error("unsupported database method: " .. tostring(method))
        end
    end)
    if not ok then return nil, errorMessage end
    local response = Citizen.Await(deferred)
    return response and response.result or nil
end

function KG.DB.query(query, parameters)
    return invoke("query", query, parameters)
end

function KG.DB.single(query, parameters)
    return invoke("single", query, parameters)
end

function KG.DB.scalar(query, parameters)
    return invoke("scalar", query, parameters)
end

function KG.DB.insert(query, parameters)
    return invoke("insert", query, parameters)
end

function KG.DB.update(query, parameters)
    return invoke("update", query, parameters)
end

function KG.DB.initialize()
    local deadline = GetGameTimer() + Config.Database.waitForReadySeconds * 1000
    while GetResourceState(Config.Database.resource) ~= "started" and GetGameTimer() < deadline do Wait(250) end
    KG.DB.available = GetResourceState(Config.Database.resource) == "started"
    if not KG.DB.available then
        KG.Utils.log("warn", KG_LOCALE.database_fallback)
        return false
    end
    for _, statement in ipairs(schema) do
        local _, errorMessage = KG.DB.update(statement, {})
        if errorMessage then KG.Utils.log("error", "Falha criando schema: " .. tostring(errorMessage)) end
    end
    KG.Utils.log("info", "Banco oxmysql inicializado.")
    return true
end

function KG.DB.cleanup()
    if not KG.DB.available or Config.Privacy.evidenceRetentionDays <= 0 then return end
    local days = math.floor(Config.Privacy.evidenceRetentionDays)
    KG.DB.update(("DELETE FROM kg_detections WHERE created_at < UTC_TIMESTAMP() - INTERVAL %d DAY"):format(days), {})
    KG.DB.update(("DELETE FROM kg_logs WHERE created_at < UTC_TIMESTAMP() - INTERVAL %d DAY"):format(days), {})
    KG.DB.update(("DELETE FROM kg_admin_actions WHERE created_at < UTC_TIMESTAMP() - INTERVAL %d DAY"):format(days), {})
end

function KG.DB.loadRuntimeConfig()
    if not KG.DB.available then return end
    local row = KG.DB.single("SELECT value_json FROM kg_config WHERE `key`='runtime' LIMIT 1", {})
    local saved = row and KG.Utils.decode(row.value_json, nil) or nil
    if type(saved) ~= "table" then return end
    if saved.mode and ({ monitor = true, manual = true, balanced = true, strict = true })[saved.mode] then
        Config.Mode = saved.mode
    end
    if type(saved.modules) == "table" then
        for name, enabled in pairs(saved.modules) do
            if Config.Modules[name] ~= nil and type(enabled) == "boolean" then Config.Modules[name] = enabled end
        end
    end
    if saved.risk then
        local kickAt = tonumber(saved.risk.kickAt)
        local tempBanAt = tonumber(saved.risk.tempBanAt)
        local permBanAt = tonumber(saved.risk.permBanAt)
        if kickAt and tempBanAt and permBanAt and kickAt >= 10 and tempBanAt > kickAt and permBanAt > tempBanAt then
            Config.Risk.kickAt, Config.Risk.tempBanAt, Config.Risk.permBanAt = kickAt, tempBanAt, permBanAt
        end
    end
    if saved.privacy and tonumber(saved.privacy.evidenceRetentionDays) then
        Config.Privacy.evidenceRetentionDays = KG.Utils.clamp(saved.privacy.evidenceRetentionDays, 1, 3650)
    end
    if saved.economy then
        if tonumber(saved.economy.maxMoneyPerAction) then
            Config.Economy.maxMoneyPerAction = KG.Utils.clamp(saved.economy.maxMoneyPerAction, 1, 100000000)
        end
        if tonumber(saved.economy.maxItemPerAction) then
            Config.Economy.maxItemPerAction = KG.Utils.clamp(saved.economy.maxItemPerAction, 1, 100000)
        end
    end
end

function KG.DB.saveRuntimeConfig(updatedBy)
    if not KG.DB.available then return false end
    local saved = {
        mode = Config.Mode,
        modules = Config.Modules,
        risk = {
            kickAt = Config.Risk.kickAt,
            tempBanAt = Config.Risk.tempBanAt,
            permBanAt = Config.Risk.permBanAt
        },
        privacy = { evidenceRetentionDays = Config.Privacy.evidenceRetentionDays },
        economy = {
            maxMoneyPerAction = Config.Economy.maxMoneyPerAction,
            maxItemPerAction = Config.Economy.maxItemPerAction
        }
    }
    KG.DB.update([[INSERT INTO kg_config (`key`,value_json,updated_by) VALUES ('runtime',?,?)
        ON DUPLICATE KEY UPDATE value_json=VALUES(value_json),updated_by=VALUES(updated_by)]],
        { KG.Utils.safeJson(saved), updatedBy or "system" })
    return true
end

CreateThread(function()
    while true do
        Wait(24 * 60 * 60 * 1000)
        KG.DB.cleanup()
    end
end)

function KG.DB.addLog(logType, message, data)
    if KG.DB.available then
        return KG.DB.insert("INSERT INTO kg_logs (log_type,message,data_json) VALUES (?,?,?)",
            { logType, message, KG.Utils.safeJson(data) })
    end
    table.insert(KG.DB.memory.logs, 1, {
        id = #KG.DB.memory.logs + 1, log_type = logType, message = message,
        data_json = KG.Utils.safeJson(data), created_at = os.date("!%Y-%m-%d %H:%M:%S")
    })
end

function KG.DB.addDetection(row)
    if KG.DB.available then
        return KG.DB.insert([[INSERT INTO kg_detections
            (player_name,source,user_id,license,detection_type,severity,risk_score_added,details_json,coords_json)
            VALUES (?,?,?,?,?,?,?,?,?)]], {
            row.player_name, row.source, row.user_id, row.license, row.detection_type,
            row.severity, row.risk_score_added, row.details_json, row.coords_json
        })
    end
    row.id = #KG.DB.memory.detections + 1
    row.created_at = os.date("!%Y-%m-%d %H:%M:%S")
    table.insert(KG.DB.memory.detections, 1, row)
end

function KG.DB.recent(tableName, limit)
    limit = math.min(tonumber(limit) or 100, Config.Panel.maxRows)
    local allowed = {
        kg_detections = true, kg_logs = true, kg_admin_actions = true, kg_bans = true
    }
    if not allowed[tableName] then return {} end
    if KG.DB.available then
        return KG.DB.query(("SELECT * FROM %s ORDER BY id DESC LIMIT %d"):format(tableName, limit), {}) or {}
    end
    local map = {
        kg_detections = "detections", kg_logs = "logs",
        kg_admin_actions = "adminActions", kg_bans = "bans"
    }
    local source = KG.DB.memory[map[tableName]] or {}
    local result = {}
    for index = 1, math.min(limit, #source) do result[index] = source[index] end
    return result
end
