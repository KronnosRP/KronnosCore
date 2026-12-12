--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: admin_callbacks.lua.

==========================================================
]]
local KG = KronnosGuard
KG.AdminCallbacks = {}
local adminWall = {}

local function discordUploadUrl(url)
    if url:find("?", 1, true) then return url .. "&wait=true" end
    return url .. "?wait=true"
end

local function captureContext(adminSource, target)
    return {
        adminName = adminSource == 0 and "Console" or (GetPlayerName(adminSource) or "Administrador"),
        adminUserId = adminSource == 0 and "console" or tostring(KG.Framework.getUserId(adminSource) or ""),
        targetName = GetPlayerName(target) or "Jogador",
        targetUserId = tostring(KG.Framework.getUserId(target) or ""),
        requestedAt = os.date("!%d/%m/%Y %H:%M:%S UTC")
    }
end

local function captureWebhookData(kind, context, target, extra)
    local data = {
        evidencia = kind,
        jogador = context.targetName,
        passaporte = context.targetUserId,
        id_sessao = target,
        solicitado_por = context.adminName,
        passaporte_staff = context.adminUserId,
        horario = context.requestedAt
    }
    for key, value in pairs(extra or {}) do data[key] = value end
    return data
end

AddEventHandler("playerDropped", function()
    adminWall[source] = nil
end)

local function players()
    local output = {}
    for _, value in ipairs(GetPlayers()) do
        local source = tonumber(value)
        local risk = KG.Risk.get(source)
        local identifiers = KG.Utils.publicIdentifiers(source)
        table.insert(output, {
            source = source,
            name = GetPlayerName(source),
            user_id = KG.Framework.getUserId(source),
            ping = GetPlayerPing(source),
            risk = risk.score,
            watched = KG.State.watched[source] == true,
            trusted = KG.Permissions.isTrusted(source),
            staff = KG.Permissions.isStaff(source),
            license = identifiers.license and identifiers.license:sub(1, 24) .. "..." or nil,
            discord = identifiers.discord
        })
    end
    table.sort(output, function(a, b) return a.risk > b.risk end)
    return output
end

local function dashboard()
    local suspectCount = 0
    for _, state in pairs(KG.State.risk) do
        if state.score >= math.floor(Config.Risk.kickAt * 0.5) then suspectCount = suspectCount + 1 end
    end
    local activeBans
    if KG.DB.available then
        activeBans = KG.DB.scalar("SELECT COUNT(*) FROM kg_bans WHERE active=1", {}) or 0
    else
        activeBans = 0
        for _, ban in ipairs(KG.DB.memory.bans) do if ban.active == 1 then activeBans = activeBans + 1 end end
    end
    return {
        online = #GetPlayers(),
        suspects = suspectCount,
        activeBans = activeBans,
        stats = KG.State.stats,
        modules = Config.Modules,
        mode = Config.Mode,
        framework = KG.Framework.name,
        database = KG.DB.available and "oxmysql" or "memory",
        settings = {
            kickAt = Config.Risk.kickAt,
            tempBanAt = Config.Risk.tempBanAt,
            permBanAt = Config.Risk.permBanAt,
            evidenceRetentionDays = Config.Privacy.evidenceRetentionDays,
            maxMoneyPerAction = Config.Economy.maxMoneyPerAction,
            maxItemPerAction = Config.Economy.maxItemPerAction
        }
    }
end

local function trustedRows()
    if KG.DB.available then
        return KG.DB.query("SELECT * FROM kg_trusted_players WHERE active=1 ORDER BY id DESC LIMIT " .. Config.Panel.maxRows, {}) or {}
    end
    local result = {}
    for _, row in ipairs(KG.DB.memory.trusted) do if row.active == 1 then table.insert(result, row) end end
    return result
end

function KG.AdminCallbacks.snapshot()
    return {
        dashboard = dashboard(),
        players = players(),
        detections = KG.DB.recent("kg_detections", Config.Panel.maxRows),
        bans = KG.DB.recent("kg_bans", Config.Panel.maxRows),
        logs = KG.DB.recent("kg_logs", Config.Panel.maxRows),
        trusted = trustedRows(),
        events = KG.SecureEvents.stats
    }
end

local function logAdmin(adminSource, action, target, details)
    local row = {
        admin_source = adminSource,
        admin_name = adminSource == 0 and "console" or (GetPlayerName(adminSource) or "unknown"),
        admin_user_id = tostring(adminSource == 0 and "console" or KG.Framework.getUserId(adminSource) or ""),
        action = action,
        target_source = target,
        target_name = target and GetPlayerName(target) or nil,
        target_user_id = target and tostring(KG.Framework.getUserId(target) or "") or nil,
        details_json = KG.Utils.safeJson(details or {}),
        created_at = os.date("!%Y-%m-%d %H:%M:%S")
    }
    if KG.DB.available then
        KG.DB.insert([[INSERT INTO kg_admin_actions
            (admin_source,admin_name,admin_user_id,action,target_source,target_name,target_user_id,details_json)
            VALUES (?,?,?,?,?,?,?,?)]], {
            row.admin_source, row.admin_name, row.admin_user_id, row.action,
            row.target_source, row.target_name, row.target_user_id, row.details_json
        })
    else
        row.id = #KG.DB.memory.adminActions + 1
        table.insert(KG.DB.memory.adminActions, 1, row)
    end
    KG.Webhooks.adminAction({
        admin = row.admin_name, action = action, target = row.target_name or target or "-",
        details = row.details_json
    })
end

function KG.AdminCallbacks.action(adminSource, payload)
    if type(payload) ~= "table" then return false, "invalid_payload" end
    local action, target = payload.action, tonumber(payload.target)
    if action == "refresh" then return true, KG.AdminCallbacks.snapshot() end
    if action == "unban" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local success = KG.Bans.unban(payload.banId, GetPlayerName(adminSource))
        logAdmin(adminSource, action, nil, payload)
        return success, KG.AdminCallbacks.snapshot()
    end
    if action == "editBan" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local banId = type(payload.banId) == "string" and payload.banId or nil
        local reason = type(payload.reason) == "string" and KG.Utils.trim(payload.reason) or nil
        local duration = tonumber(payload.duration)
        if not banId or #banId > 64 or not reason or reason == "" or #reason > 512 then return false, "invalid_ban" end
        local banType = duration and duration > 0 and "temp" or "permanent"
        local expiresAt = duration and duration > 0 and os.date("!%Y-%m-%d %H:%M:%S", os.time() + duration * 60) or nil
        if KG.DB.available then
            KG.DB.update("UPDATE kg_bans SET reason=?,ban_type=?,expires_at=?,updated_at=UTC_TIMESTAMP() WHERE ban_id=?",
                { reason, banType, expiresAt, banId })
        else
            for _, ban in ipairs(KG.DB.memory.bans) do
                if ban.ban_id == banId then
                    ban.reason, ban.ban_type, ban.expires_at = reason, banType, expiresAt
                end
            end
        end
        logAdmin(adminSource, action, nil, payload)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "addTrustedIdentifier" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local allowedTypes = { license = true, license2 = true, discord = true, fivem = true, steam = true, user_id = true }
        local identifierType = payload.identifierType
        local identifierValue = type(payload.identifierValue) == "string" and KG.Utils.trim(payload.identifierValue) or nil
        local note = type(payload.note) == "string" and payload.note:sub(1, 256) or ""
        if not allowedTypes[identifierType] or not identifierValue or identifierValue == "" or #identifierValue > 128 then
            return false, "invalid_identifier"
        end
        KG.Permissions.addTrusted(0, identifierType, identifierValue, note, GetPlayerName(adminSource))
        logAdmin(adminSource, action, nil, payload)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "removeTrustedIdentifier" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        if type(payload.identifierType) ~= "string" or type(payload.identifierValue) ~= "string" then return false, "invalid_identifier" end
        KG.Permissions.removeTrusted(0, payload.identifierType, payload.identifierValue)
        logAdmin(adminSource, action, nil, payload)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "reviewDetection" then
        local detectionId = tonumber(payload.detectionId)
        if not detectionId or detectionId < 1 then return false, "invalid_detection" end
        logAdmin(adminSource, action, nil, { detectionId = detectionId, note = payload.note })
        KG.DB.addLog("detection_review", "Deteccao revisada por administrador", {
            detection_id = detectionId, admin = GetPlayerName(adminSource), note = payload.note
        })
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "setMode" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local allowed = { monitor = true, manual = true, balanced = true, strict = true }
        if not allowed[payload.mode] then return false, "invalid_mode" end
        Config.Mode = payload.mode
        KG.DB.saveRuntimeConfig(GetPlayerName(adminSource))
        logAdmin(adminSource, action, nil, payload)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "toggleModule" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        if Config.Modules[payload.module] == nil then return false, "invalid_module" end
        Config.Modules[payload.module] = payload.enabled == true
        KG.DB.saveRuntimeConfig(GetPlayerName(adminSource))
        if KG.getClientConfig then
            TriggerClientEvent("kronnos_guard:clientConfig", -1, KG.getClientConfig())
        end
        logAdmin(adminSource, action, nil, payload)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "updateSettings" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local settings = payload.settings
        if type(settings) ~= "table" then return false, "invalid_settings" end
        local kickAt = math.floor(tonumber(settings.kickAt) or 0)
        local tempBanAt = math.floor(tonumber(settings.tempBanAt) or 0)
        local permBanAt = math.floor(tonumber(settings.permBanAt) or 0)
        if kickAt < 10 or tempBanAt <= kickAt or permBanAt <= tempBanAt or permBanAt > 1000 then
            return false, "invalid_thresholds"
        end
        Config.Risk.kickAt, Config.Risk.tempBanAt, Config.Risk.permBanAt = kickAt, tempBanAt, permBanAt
        Config.Privacy.evidenceRetentionDays = KG.Utils.clamp(settings.evidenceRetentionDays, 1, 3650)
        Config.Economy.maxMoneyPerAction = KG.Utils.clamp(settings.maxMoneyPerAction, 1, 100000000)
        Config.Economy.maxItemPerAction = KG.Utils.clamp(settings.maxItemPerAction, 1, 100000)
        local persisted = {
            risk = { kickAt = kickAt, tempBanAt = tempBanAt, permBanAt = permBanAt },
            privacy = { evidenceRetentionDays = Config.Privacy.evidenceRetentionDays },
            economy = {
                maxMoneyPerAction = Config.Economy.maxMoneyPerAction,
                maxItemPerAction = Config.Economy.maxItemPerAction
            }
        }
        KG.DB.saveRuntimeConfig(GetPlayerName(adminSource))
        logAdmin(adminSource, action, nil, persisted)
        return true, KG.AdminCallbacks.snapshot()
    end
    if action == "wall" then
        if payload.enabled == nil then
            adminWall[adminSource] = not adminWall[adminSource]
        else
            adminWall[adminSource] = payload.enabled == true
        end
        TriggerClientEvent("kronnos_guard:setAdminWall", adminSource, adminWall[adminSource])
        logAdmin(adminSource, action, adminSource, {
            enabled = adminWall[adminSource],
            includesSelf = Config.AdminWall.showSelf
        })
        return true, KG.AdminCallbacks.snapshot()
    end
    if not target or not KG.Utils.validSource(target) then return false, "invalid_target" end

    if action == "kick" then
        local success, errorMessage = KG.Punishments.kick(target, payload.reason or "Acao administrativa")
        if not success then return false, errorMessage or "kick_failed" end
    elseif action == "tempBan" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local success, errorMessage = KG.Punishments.ban(target, payload.reason or "Banimento administrativo", "temp",
            tonumber(payload.duration) or 60, { manual = true }, GetPlayerName(adminSource))
        if not success then return false, errorMessage or "ban_failed" end
    elseif action == "permBan" then
        if not KG.Permissions.check(adminSource, Config.Permissions.manageBans) then return false, "permission" end
        local success, errorMessage = KG.Punishments.ban(target, payload.reason or "Banimento administrativo", "permanent",
            nil, { manual = true }, GetPlayerName(adminSource))
        if not success then return false, errorMessage or "ban_failed" end
    elseif action == "clearRisk" then
        KG.Risk.clear(target, GetPlayerName(adminSource))
    elseif action == "watch" then
        KG.Risk.setWatch(target, payload.enabled ~= false, GetPlayerName(adminSource))
    elseif action == "freeze" then
        KG.Punishments.freeze(target, payload.enabled ~= false)
    elseif action == "trust" then
        local identifiers = KG.Utils.getIdentifiers(target)
        local kind, value = payload.identifierType or "license", nil
        value = identifiers[kind]
        if not value then return false, "identifier_unavailable" end
        KG.Permissions.addTrusted(target, kind, value, payload.note, GetPlayerName(adminSource))
    elseif action == "untrust" then
        local identifiers = KG.Utils.getIdentifiers(target)
        local kind = payload.identifierType or "license"
        if not identifiers[kind] then return false, "identifier_unavailable" end
        KG.Permissions.removeTrusted(target, kind, identifiers[kind])
    elseif action == "screenshot" then
        if not Config.Privacy.screenshotsEnabled then return false, "screenshots_disabled" end
        if GetResourceState("screencapture") ~= "started" then
            return false, "screenshot_resource_unavailable"
        end

        local webhookUrl = KG.Webhooks.getUrl("adminActions")
        if not webhookUrl then return false, "webhook_not_configured" end

        local allowed, remaining = KG.Utils.cooldown(
            "admin_screenshot",
            ("%s:%s"):format(adminSource, target),
            Config.Privacy.screenshotCooldownSeconds
        )
        if not allowed then return false, "screenshot_cooldown:" .. tostring(remaining) end

        local context = captureContext(adminSource, target)
        KG.Webhooks.adminAction(captureWebhookData("Captura de tela solicitada", context, target))

        exports.screencapture:remoteUpload(
            target,
            discordUploadUrl(webhookUrl),
            {
                encoding = Config.Privacy.screenshotEncoding,
                quality = Config.Privacy.screenshotQuality,
                formField = "files[0]",
                filename = ("kronnosguard-screenshot-%s-%s"):format(target, os.time())
            },
            function(response)
                local success = type(response) == "table" and response.id ~= nil
                KG.DB.addLog("screenshot", success
                    and "Captura administrativa enviada ao webhook"
                    or "Falha ao enviar captura administrativa", {
                    admin = context.adminName,
                    admin_user_id = context.adminUserId,
                    target = target,
                    target_name = context.targetName,
                    target_user_id = context.targetUserId,
                    discord_message_id = success and response.id or nil
                })
                if not success then
                    KG.Webhooks.error("Falha na captura de tela", {
                        admin = context.adminName,
                        target = context.targetName,
                        error = "upload_failed"
                    })
                end
            end,
            "blob"
        )
    elseif action == "video" then
        if not Config.Privacy.videosEnabled then return false, "videos_disabled" end
        if GetResourceState("screencapture") ~= "started" then
            return false, "video_resource_unavailable"
        end

        local webhookUrl = KG.Webhooks.getUrl("adminActions")
        if not webhookUrl then return false, "webhook_not_configured" end

        local allowed, remaining = KG.Utils.cooldown(
            "admin_video",
            ("%s:%s"):format(adminSource, target),
            Config.Privacy.videoCooldownSeconds
        )
        if not allowed then return false, "video_cooldown:" .. tostring(remaining) end

        local context = captureContext(adminSource, target)
        local duration = Config.Privacy.videoDurationSeconds
        KG.Webhooks.adminAction(captureWebhookData("Gravacao solicitada", context, target, {
            duracao = duration .. " segundos"
        }))

        local captureId
        captureId = exports.screencapture:startVideoCaptureUpload(
            target,
            discordUploadUrl(webhookUrl),
            {
                duration = duration,
                maxWidth = Config.Privacy.videoMaxWidth,
                maxHeight = Config.Privacy.videoMaxHeight,
                formField = "files[0]",
                filename = ("kronnosguard-video-%s-%s"):format(target, os.time())
            },
            function(result)
                local success = type(result) == "table" and result.status == "success"
                KG.DB.addLog("video", success
                    and "Gravacao administrativa enviada ao webhook"
                    or "Falha ao enviar gravacao administrativa", {
                    admin = context.adminName,
                    admin_user_id = context.adminUserId,
                    target = target,
                    target_name = context.targetName,
                    target_user_id = context.targetUserId,
                    capture_id = result and result.captureId or captureId,
                    bytes = result and result.bytesReceived or 0,
                    duration = result and result.duration or duration,
                    error = result and result.error or nil
                })
                if not success then
                    KG.Webhooks.error("Falha na gravacao de tela", {
                        admin = context.adminName,
                        target = context.targetName,
                        capture_id = result and result.captureId or captureId,
                        error = result and result.error or "capture_failed"
                    })
                end
            end
        )
        if not captureId then return false, "video_start_failed" end
    else
        return false, "unknown_action"
    end
    logAdmin(adminSource, action, target, payload)
    return true, KG.AdminCallbacks.snapshot()
end
