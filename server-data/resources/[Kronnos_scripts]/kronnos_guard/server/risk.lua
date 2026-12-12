--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: risk.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Risk = {}

local function stateFor(source)
    KG.State.risk[source] = KG.State.risk[source] or {
        score = 0, history = {}, serverEvidence = 0, clientEvidence = 0,
        punitiveEvidence = 0,
        lastAction = nil, lastActionAt = 0
    }
    return KG.State.risk[source]
end

function KG.Risk.get(source)
    return stateFor(source)
end

function KG.Risk.clear(source, actor)
    local state = stateFor(source)
    state.score, state.history, state.serverEvidence, state.clientEvidence, state.punitiveEvidence = 0, {}, 0, 0, 0
    KG.DB.addLog("risk", "Risk score limpo", { source = source, actor = actor })
    return true
end

function KG.Risk.setWatch(source, enabled, actor)
    KG.State.watched[source] = enabled == true
    KG.DB.addLog("watch", enabled and "Jogador observado" or "Observacao removida", {
        source = source, actor = actor
    })
    return true
end

local function decide(source, state, evidence)
    if Config.Mode == "monitor" or Config.Mode == "manual" then return KG_CONSTANTS.ACTION.ALERT end
    if evidence.autoPunish ~= true or state.punitiveEvidence <= 0 then
        return state.score >= math.floor(Config.Risk.kickAt * 0.5)
            and KG_CONSTANTS.ACTION.ALERT or KG_CONSTANTS.ACTION.LOG
    end
    local now = os.time()
    if now - state.lastActionAt < Config.Risk.punishmentCooldownSeconds then return KG_CONSTANTS.ACTION.LOG end
    local multiplier = Config.Mode == "strict" and 0.8 or 1.0
    local permBanAt = math.floor(Config.Risk.permBanAt * multiplier)
    local tempBanAt = math.floor(Config.Risk.tempBanAt * multiplier)
    local kickAt = math.floor(Config.Risk.kickAt * multiplier)

    if state.score >= permBanAt
        and state.serverEvidence > 0
        and not (Config.FalsePositiveProtection.requireServerEvidenceForPermanentBan and not evidence.server) then
        return KG_CONSTANTS.ACTION.PERM_BAN
    end
    if state.score >= tempBanAt and (state.serverEvidence > 0 or state.clientEvidence >= 3) then
        return KG_CONSTANTS.ACTION.TEMP_BAN
    end
    if state.score >= kickAt and (state.serverEvidence > 0 or state.clientEvidence >= 3) then
        return KG_CONSTANTS.ACTION.KICK
    end
    if state.score >= math.floor(kickAt * 0.5) then return KG_CONSTANTS.ACTION.ALERT end
    return KG_CONSTANTS.ACTION.LOG
end

function KG.Risk.add(source, points, reason, evidence)
    if not KG.Utils.validSource(source) then return 0, KG_CONSTANTS.ACTION.LOG end
    if KG.Permissions.isStaff(source) then return 0, KG_CONSTANTS.ACTION.LOG, 0 end
    evidence = evidence or {}
    local state = stateFor(source)
    local multiplier = KG.Permissions.isTrusted(source) and Config.Risk.trustedScoreMultiplier or 1.0
    local added = math.max(0, math.floor((tonumber(points) or 0) * multiplier))
    state.score = state.score + added
    if evidence.server then state.serverEvidence = state.serverEvidence + 1 else state.clientEvidence = state.clientEvidence + 1 end
    if evidence.autoPunish == true then state.punitiveEvidence = state.punitiveEvidence + 1 end
    table.insert(state.history, 1, {
        at = os.time(), points = added, reason = reason,
        server = evidence.server == true, autoPunish = evidence.autoPunish == true,
        details = evidence.details
    })
    while #state.history > 50 do table.remove(state.history) end

    local action = decide(source, state, evidence)
    if action ~= KG_CONSTANTS.ACTION.LOG then
        state.lastAction, state.lastActionAt = action, os.time()
    end
    return state.score, action, added
end

CreateThread(function()
    while true do
        Wait(math.max(1, Config.Risk.decayEveryMinutes) * 60000)
        if Config.Risk.decayEnabled then
            for source, state in pairs(KG.State.risk) do
                if KG.Utils.validSource(source) then
                    state.score = math.max(0, state.score - Config.Risk.decayAmount)
                end
            end
        end
    end
end)
