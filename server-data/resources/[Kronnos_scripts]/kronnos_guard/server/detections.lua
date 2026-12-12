--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: detections.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Detections = {}

local lastDetection = {}

local function shouldThrottle(source, detectionType)
    local key = ("%s:%s"):format(source, detectionType)
    local now = os.time()
    local last = lastDetection[key] or 0
    if now - last < Config.FalsePositiveProtection.minimumDetectionIntervalSeconds then return true end
    lastDetection[key] = now
    return false
end

function KG.Detections.report(source, detectionType, severity, details, options)
    source = tonumber(source)
    if not KG.Utils.validSource(source) then return false end
    if shouldThrottle(source, detectionType) then return false end
    options = options or {}
    details = details or {}

    if KG.Permissions.isStaff(source) then
        if Config.StaffProtection.keepAuditLogs and options.autoPunish == true then
            KG.DB.addLog("staff_protection", "Sinal bloqueado pela protecao de staff", {
                source = source,
                user_id = KG.Framework.getUserId(source),
                detection = detectionType,
                details = details
            })
        end
        return false
    end

    if options.respectGrace and KG.Utils.isInGrace(source) then return false end

    local ping = GetPlayerPing(source)
    if options.movement and ping >= Config.FalsePositiveProtection.ignoreHighPingAbove then
        KG.DB.addLog("ignored_detection", "Deteccao de movimento ignorada por ping alto", {
            source = source, ping = ping, detection = detectionType, details = details
        })
        return false
    end
    if options.movement then
        local inSafeZone, zoneName = KG.Utils.isInSafeZone(KG.Utils.getCoords(source))
        if inSafeZone then
            KG.DB.addLog("ignored_detection", "Deteccao de movimento ignorada em safe zone", {
                source = source, zone = zoneName, detection = detectionType, details = details
            })
            return false
        end
    end

    if options.legalKind and KG.Utils.isLegal(source, options.legalKind) then
        KG.DB.addLog("legal_exception", "Deteccao coberta por excecao temporaria", {
            source = source, detection = detectionType, kind = options.legalKind
        })
        return false
    end

    local basePoints = KG_CONSTANTS.SEVERITY[severity] or KG_CONSTANTS.SEVERITY.low
    local score, action, added = KG.Risk.add(source, options.points or basePoints, detectionType, {
        server = options.serverEvidence == true,
        autoPunish = options.autoPunish == true,
        details = details
    })
    local identifiers = KG.Utils.publicIdentifiers(source)
    local coords = KG.Utils.getCoords(source)
    local row = {
        player_name = GetPlayerName(source) or "unknown",
        source = source,
        user_id = tostring(KG.Framework.getUserId(source) or ""),
        license = identifiers.license,
        detection_type = detectionType,
        severity = severity,
        risk_score_added = added,
        details_json = KG.Utils.safeJson(details),
        coords_json = KG.Utils.safeJson(coords)
    }
    KG.DB.addDetection(row)
    KG.Webhooks.detection({
        player = row.player_name, source = source, user_id = row.user_id,
        detection = detectionType, severity = severity, score = score,
        action = action, coords = KG.Utils.safeJson(coords),
        evidence = KG.Utils.safeJson(details)
    }, severity)
    if action ~= KG_CONSTANTS.ACTION.LOG then
        KG.Punishments.alert(source, detectionType, score)
    end

    local evidence = {
        detection = detectionType, severity = severity, details = details,
        history = KG.Risk.get(source).history
    }
    if action == KG_CONSTANTS.ACTION.KICK then
        KG.Punishments.kick(source, detectionType)
    elseif action == KG_CONSTANTS.ACTION.TEMP_BAN then
        KG.Punishments.ban(source, detectionType, "temp", Config.Risk.tempBanMinutes, evidence, KG_CONSTANTS.NAME)
    elseif action == KG_CONSTANTS.ACTION.PERM_BAN then
        KG.Punishments.ban(source, detectionType, "permanent", nil, evidence, KG_CONSTANTS.NAME)
    end
    return true, score, action
end
