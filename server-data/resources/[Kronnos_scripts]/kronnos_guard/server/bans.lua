--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: bans.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Bans = {}

local function expiration(minutes)
    if not minutes then return nil end
    return os.date("!%Y-%m-%d %H:%M:%S", os.time() + minutes * 60)
end

function KG.Bans.create(source, reason, banType, minutes, evidence, bannedBy)
    source = tonumber(source)
    if not KG.Utils.validSource(source) then return nil, "invalid_source" end
    if KG.Permissions.isStaff(source) then return nil, "staff_protected" end
    local identifiers = KG.Utils.publicIdentifiers(source)
    local row = {
        ban_id = KG.Utils.randomId("KG"),
        player_name = GetPlayerName(source) or "unknown",
        user_id = tostring(KG.Framework.getUserId(source) or ""),
        license = identifiers.license,
        license2 = identifiers.license2,
        discord = identifiers.discord,
        fivem = identifiers.fivem,
        steam = identifiers.steam,
        live = identifiers.live,
        xbl = identifiers.xbl,
        ip_hash = identifiers.ip_hash,
        reason = tostring(reason or "Atividade suspeita"),
        evidence_json = KG.Utils.safeJson(evidence or {}),
        risk_score = KG.State.risk[source] and KG.State.risk[source].score or 0,
        banned_by = tostring(bannedBy or KG_CONSTANTS.NAME),
        ban_type = banType == "permanent" and "permanent" or "temp",
        expires_at = banType == "permanent" and nil or expiration(minutes or Config.Risk.tempBanMinutes),
        active = 1,
        created_at = os.date("!%Y-%m-%d %H:%M:%S")
    }

    if KG.DB.available then
        row.id = KG.DB.insert([[INSERT INTO kg_bans
            (ban_id,player_name,user_id,license,license2,discord,fivem,steam,live,xbl,ip_hash,
             reason,evidence_json,risk_score,banned_by,ban_type,expires_at,active)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,1)]], {
            row.ban_id, row.player_name, row.user_id, row.license, row.license2, row.discord,
            row.fivem, row.steam, row.live, row.xbl, row.ip_hash, row.reason, row.evidence_json,
            row.risk_score, row.banned_by, row.ban_type, row.expires_at
        })
    else
        row.id = #KG.DB.memory.bans + 1
        table.insert(KG.DB.memory.bans, 1, row)
    end

    KG.State.stats.bans = KG.State.stats.bans + 1
    KG.DB.addLog("ban", "Banimento aplicado", row)
    KG.Webhooks.ban({
        player = row.player_name, source = source, user_id = row.user_id,
        ban_id = row.ban_id, reason = row.reason, type = row.ban_type,
        expires = row.expires_at or KG_LOCALE.permanent, risk = row.risk_score
    })
    return row
end

local function memoryFind(identifiers)
    for _, ban in ipairs(KG.DB.memory.bans) do
        if ban.active == 1 then
            local expired = ban.expires_at and ban.expires_at <= os.date("!%Y-%m-%d %H:%M:%S")
            if expired then
                ban.active = 0
            else
                for kind, value in pairs(identifiers) do
                    if value and ban[kind] == value then return ban end
                end
            end
        end
    end
end

function KG.Bans.findActiveBySource(source, explicitUserId)
    if KG.Framework.isStaffUserId(explicitUserId) or KG.Permissions.isStaff(source) then return nil end
    local identifiers = KG.Utils.publicIdentifiers(source)
    if not KG.DB.available then return memoryFind(identifiers) end

    KG.DB.update("UPDATE kg_bans SET active=0 WHERE active=1 AND ban_type='temp' AND expires_at IS NOT NULL AND expires_at <= UTC_TIMESTAMP()", {})
    local clauses, parameters = {}, {}
    for _, kind in ipairs({ "license", "license2", "discord", "fivem", "steam", "live", "xbl", "ip_hash" }) do
        if identifiers[kind] then
            table.insert(clauses, kind .. " = ?")
            table.insert(parameters, identifiers[kind])
        end
    end
    local userId = explicitUserId or KG.Framework.getUserId(source)
    if userId then
        table.insert(clauses, "user_id = ?")
        table.insert(parameters, tostring(userId))
    end
    if #clauses == 0 then return nil end
    return KG.DB.single("SELECT * FROM kg_bans WHERE active=1 AND (" .. table.concat(clauses, " OR ") .. ") ORDER BY id DESC LIMIT 1", parameters)
end

function KG.Bans.reconcileFalsePositives()
    if not KG.DB.available then return 0 end
    local rows = KG.DB.query("SELECT id,user_id,reason,banned_by FROM kg_bans WHERE active=1", {}) or {}
    local falsePositiveReasons = {
        ["client:health"] = true,
        ["client:godmode"] = true,
        ["client:invisible"] = true,
        ["client_signal:invalid_session"] = true,
        ["heartbeat:invalid_session"] = true,
        ["entity:entity_spam"] = true
    }
    local removed = 0
    for _, row in ipairs(rows) do
        local staff = row.user_id and KG.Framework.isStaffUserId(row.user_id)
        local legacyFalsePositive = Config.Database.cleanupLegacyFalseBans
            and tostring(row.banned_by or "") == KG_CONSTANTS.NAME
            and falsePositiveReasons[tostring(row.reason or "")] == true
        if staff or legacyFalsePositive then
            KG.DB.update("UPDATE kg_bans SET active=0,updated_at=UTC_TIMESTAMP() WHERE id=?", { row.id })
            removed = removed + 1
        end
    end
    if removed > 0 then
        KG.DB.addLog("reconciliation", "Banimentos incorretos foram desativados", {
            count = removed
        })
    end
    return removed
end

function KG.Bans.unban(banId, admin)
    if not banId then return false end
    if KG.DB.available then
        local changed = KG.DB.update("UPDATE kg_bans SET active=0, updated_at=UTC_TIMESTAMP() WHERE ban_id=?", { tostring(banId) })
        KG.DB.addLog("unban", "Banimento removido", { ban_id = banId, admin = admin })
        return tonumber(changed or 0) > 0
    end
    for _, ban in ipairs(KG.DB.memory.bans) do
        if ban.ban_id == banId then ban.active = 0 return true end
    end
    return false
end

function KG.Bans.formatMessage(ban)
    local expires = ban.expires_at or KG_LOCALE.permanent
    local support = Config.Connection.supportDiscord ~= "" and ("\nSuporte: " .. Config.Connection.supportDiscord) or ""
    return KG_LOCALE.banned:format(ban.ban_id, ban.reason, expires) .. support
end

exports("CheckConnectionBan", function(source, userId)
    if not userId and KG.Framework.name == "vrpex" and KG.Framework.object then
        local ok, resolved = pcall(function()
            return KG.Framework.object.getUserIdByIdentifiers(GetPlayerIdentifiers(tonumber(source)))
        end)
        if ok then userId = resolved end
    end
    if KG.Framework.isStaffUserId(userId) then return false, nil, nil end
    local ban = KG.Bans.findActiveBySource(tonumber(source), userId)
    if ban then return true, KG.Bans.formatMessage(ban), ban.ban_id end
    return false, nil, nil
end)
