--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: main.lua.

==========================================================
]]
local KG = KronnosGuard

math.randomseed(os.time() + GetGameTimer())

local function printStartupBanner(framework)
    local enabledModules = 0
    for _, enabled in pairs(Config.Modules or {}) do
        if enabled then enabledModules = enabledModules + 1 end
    end

    local blue = "^4"
    local green = "^2"
    local reset = "^7"
    local database = KG.DB.available and "OXMYSQL CONECTADO" or "MEMORIA TEMPORARIA"

    print(blue .. "+=================================================================+" .. reset)
    print(blue .. "|                    [ KRONNOS GUARD ]                            |" .. reset)
    print(blue .. "|              " .. green .. "+ ESCUDO DIGITAL DA KRONNOS CORE +" .. blue .. "                 |" .. reset)
    print(blue .. "+=================================================================+" .. reset)
    print(blue .. "|  " .. green .. "[PROTEGIDO]" .. blue .. " Base monitorada em tempo real                      |" .. reset)
    print(blue .. ("|  [VERSAO]    %-50s|"):format(KG_CONSTANTS.VERSION) .. reset)
    print(blue .. ("|  [FRAMEWORK] %-50s|"):format(string.upper(tostring(framework))) .. reset)
    print(blue .. "|  [BANCO]     " .. green .. ("%-50s"):format(database) .. blue .. "|" .. reset)
    print(blue .. "|  [MODULOS]   " .. green .. ("%-2d camadas de seguranca ativas"):format(enabledModules) .. blue .. "                    |" .. reset)
    print(blue .. "+=================================================================+" .. reset)
    print(blue .. "|  " .. green .. "+" .. blue .. " Eventos vigiados       " .. green .. "+" .. blue .. " Armas e entidades monitoradas       |" .. reset)
    print(blue .. "|  " .. green .. "+" .. blue .. " Economia protegida     " .. green .. "+" .. blue .. " Risco e evidencias registrados      |" .. reset)
    print(blue .. "+=================================================================+" .. reset)
    print(blue .. "|       STATUS: " .. green .. "ESCUDO ATIVO - PROTEGENDO A CIDADE" .. blue .. "                |" .. reset)
    print(blue .. "+=================================================================+" .. reset)
end

local clientSignals = {
    teleport = { severity = "medium", movement = true, legalKind = "teleport", module = "antiTeleport", points = 0 },
    noclip = { severity = "medium", movement = true, legalKind = "teleport", module = "antiNoclip", points = 0 },
    speed = { severity = "low", movement = true, legalKind = "teleport", module = "antiNoclip", points = 0 },
    godmode = { severity = "medium", legalKind = "godmode", module = "antiGodmode", points = 0, record = false },
    invisible = { severity = "low", legalKind = "invisible", module = "antiInvisibility", points = 0, record = false },
    super_jump = { severity = "low", module = "antiGodmode", points = 0 },
    health = { severity = "low", legalKind = "godmode", module = "antiGodmode", points = 0, record = false },
    armor = { severity = "low", legalKind = "godmode", module = "antiGodmode", points = 0, record = false },
    stamina = { severity = "low", module = "antiStamina", points = 0 },
    vehicle_modifier = { severity = "medium", module = "antiVehicleModifier", points = 0 },
    resource_stop = { severity = "medium", module = "antiResourceStop", points = 0 },
    heartbeat_timeout = { severity = "low", module = "antiResourceStop", points = 0 }
}

function KG.getClientConfig()
    return {
        Modules = {
            antiTeleport = Config.Modules.antiTeleport,
            antiNoclip = Config.Modules.antiNoclip,
            antiGodmode = Config.Modules.antiGodmode,
            antiInvisibility = Config.Modules.antiInvisibility,
            antiWeapon = Config.Modules.antiWeapon,
            antiVehicleModifier = Config.Modules.antiVehicleModifier,
            antiResourceStop = Config.Modules.antiResourceStop,
            antiStamina = Config.Modules.antiStamina
        },
        Heartbeat = KG.Utils.copy(Config.Heartbeat),
        Movement = KG.Utils.copy(Config.Movement),
        StateChecks = KG.Utils.copy(Config.StateChecks),
        Weapons = KG.Utils.copy(Config.Weapons),
        VehicleModifiers = KG.Utils.copy(Config.VehicleModifiers),
        AdminWall = KG.Utils.copy(Config.AdminWall)
    }
end

local function createSession(source, force)
    if force or not KG.State.sessions[source] then
        KG.State.sessions[source] = KG.Utils.randomId("S")
    end
    KG.State.heartbeat[source] = { last = os.time(), misses = 0 }
    KG.Utils.setGrace(source, "entrada_na_cidade", Config.Grace.joinSeconds)
    TriggerClientEvent("kronnos_guard:session", source, KG.State.sessions[source], KG.getClientConfig())
end

local function refreshClientSession(source, reason)
    if not KG.State.sessions[source] then
        createSession(source, false)
        return
    end
    TriggerClientEvent("kronnos_guard:session", source, KG.State.sessions[source], KG.getClientConfig())
    local allowed = KG.Utils.cooldown("invalid_session_log", source, 30)
    if allowed then
        KG.DB.addLog("session_sync", "Sessao do cliente foi ressincronizada", {
            source = source, reason = reason
        })
    end
end

CreateThread(function()
    local framework = KG.Framework.detect()
    KG.Utils.log("info", "Framework detectado: " .. framework)
    KG.DB.initialize()
    KG.DB.loadRuntimeConfig()
    KG.DB.cleanup()
    KG.Bans.reconcileFalsePositives()
    for _, source in ipairs(GetPlayers()) do createSession(tonumber(source), true) end
    KG.DB.addLog("system", "KronnosGuard iniciado", {
        version = KG_CONSTANTS.VERSION, framework = framework,
        database = KG.DB.available and "oxmysql" or "memory"
    })
    printStartupBanner(framework)
end)

AddEventHandler("playerConnecting", function(playerName, setKickReason, deferrals)
    local playerSource = source
    if GetResourceState("vrp") == "started" then return end
    deferrals.defer()
    Wait(0)
    deferrals.update(Config.Connection.deferralMessage)
    Wait(0)
    local ban = KG.Bans.findActiveBySource(playerSource)
    if ban then
        deferrals.done(KG.Bans.formatMessage(ban))
    else
        deferrals.done()
    end
end)

AddEventHandler("playerJoining", function()
    createSession(source, true)
end)

RegisterNetEvent("kronnos_guard:clientReady")
AddEventHandler("kronnos_guard:clientReady", function()
    createSession(source, false)
end)

RegisterNetEvent("kronnos_guard:heartbeat")
AddEventHandler("kronnos_guard:heartbeat", function(token)
    local playerSource = source
    if token ~= KG.State.sessions[playerSource] then
        refreshClientSession(playerSource, "heartbeat")
        return
    end
    KG.State.heartbeat[playerSource] = { last = os.time(), misses = 0 }
end)

RegisterNetEvent("kronnos_guard:clientSignal")
AddEventHandler("kronnos_guard:clientSignal", function(payload)
    local playerSource = source
    if type(payload) ~= "table" or type(payload.type) ~= "string" then return end
    if payload.token ~= KG.State.sessions[playerSource] then
        refreshClientSession(playerSource, "client_signal")
        return
    end
    if payload.details ~= nil and type(payload.details) ~= "table" then return end
    if KG.Utils.tableSize(payload.details or {}) > 24 or #KG.Utils.safeJson(payload.details or {}) > 4096 then return end
    local definition = clientSignals[payload.type]
    if not definition or Config.Modules[definition.module] == false or KG.Permissions.hasBypass(playerSource) then return end
    if definition.record == false then return end
    local samples = tonumber(payload.samples) or 1
    if definition.movement and Config.FalsePositiveProtection.requireMultipleSamplesForMovement
        and samples < Config.Movement.suspiciousSamples then return end
    KG.Detections.report(playerSource, "client:" .. payload.type, definition.severity, payload.details or {}, {
        serverEvidence = false,
        movement = definition.movement,
        legalKind = definition.legalKind,
        points = definition.points,
        autoPunish = false,
        respectGrace = true
    })
end)

CreateThread(function()
    while true do
        Wait(Config.Heartbeat.intervalSeconds * 1000)
        local now = os.time()
        for source, heartbeat in pairs(KG.State.heartbeat) do
            if KG.Utils.validSource(source) and now - heartbeat.last > Config.Heartbeat.timeoutSeconds then
                heartbeat.misses = heartbeat.misses + 1
                heartbeat.last = now
                if heartbeat.misses >= Config.Heartbeat.missesBeforeFlag then
                    KG.Detections.report(source, "client:heartbeat_timeout", "low", {
                        misses = heartbeat.misses
                    }, { serverEvidence = false, points = 0, autoPunish = false, respectGrace = true })
                end
            end
        end
    end
end)

AddEventHandler("playerDropped", function(reason)
    local playerSource = source
    KG.DB.addLog("disconnect", "Jogador desconectou", {
        source = playerSource, name = GetPlayerName(playerSource), reason = reason
    })
    KG.State.risk[playerSource] = nil
    KG.State.heartbeat[playerSource] = nil
    KG.State.sessions[playerSource] = nil
    KG.State.grace[playerSource] = nil
    KG.State.legal[playerSource] = nil
    KG.State.trusted[playerSource] = nil
    KG.State.watched[playerSource] = nil
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        KG.Utils.log("warn", "Resource KronnosGuard interrompido.")
        return
    end
    for _, protectedResource in ipairs(Config.ProtectedResources or {}) do
        if resourceName == protectedResource then
            KG.DB.addLog("resource_stop", "Resource protegido interrompido", { resource = resourceName })
            KG.Webhooks.error("Resource protegido interrompido", { resource = resourceName })
            break
        end
    end
end)

-- Resource lifecycle is audited for the whole server. A stop is evidence for
-- operators, but never an automatic ban because maintenance and crashes are
-- legitimate causes.
AddEventHandler("onResourceStarting", function(resourceName)
    KG.DB.addLog("resource_starting", "Resource iniciando", {
        resource = resourceName
    })
end)

AddEventHandler("onResourceStart", function(resourceName)
    KG.DB.addLog("resource_started", "Resource iniciado", {
        resource = resourceName
    })
end)

AddEventHandler("onResourceStop", function(resourceName)
    KG.DB.addLog("resource_stopped", "Resource parado", {
        resource = resourceName
    })
end)

for _, eventName in ipairs(Config.HoneypotEvents or {}) do
    RegisterNetEvent(eventName)
    AddEventHandler(eventName, function(payload)
        local playerSource = source
        if playerSource and playerSource > 0 then
            KG.Detections.report(playerSource, "honeypot:" .. eventName, "critical", {
                payloadType = type(payload)
            }, { serverEvidence = true, autoPunish = true })
            CancelEvent()
        end
    end)
end

exports("RegisterLegalTeleport", function(source, reason, duration)
    return KG.Utils.setLegal(source, "teleport", reason, duration or Config.Movement.legalWindowSeconds)
end)
exports("RegisterLegalGodmode", function(source, reason, duration)
    return KG.Utils.setLegal(source, "godmode", reason, duration)
end)
exports("RegisterLegalInvisible", function(source, reason, duration)
    return KG.Utils.setLegal(source, "invisible", reason, duration)
end)
exports("RegisterSpawnGrace", function(source, reason, duration)
    return KG.Utils.setGrace(source, reason, duration or Config.Grace.spawnSeconds)
end)
exports("GetRiskScore", function(source) return KG.Risk.get(tonumber(source)).score end)
exports("ReportDetection", function(source, detectionType, severity, details, serverEvidence)
    return KG.Detections.report(tonumber(source), detectionType, severity, details, {
        serverEvidence = serverEvidence == true,
        autoPunish = false
    })
end)

AddEventHandler("vRP:playerSpawn", function(userId, playerSource)
    KG.Utils.setGrace(playerSource, "spawn_vrp", Config.Grace.spawnSeconds)
end)
