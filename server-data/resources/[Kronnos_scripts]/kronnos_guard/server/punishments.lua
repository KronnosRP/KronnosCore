--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: punishments.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Punishments = {}

local function canPunish(source, action)
    KG.State.punishments[source] = KG.State.punishments[source] or {}
    local last = KG.State.punishments[source][action] or 0
    if os.time() - last < Config.Risk.punishmentCooldownSeconds then return false end
    KG.State.punishments[source][action] = os.time()
    return true
end

local function staffBlocked(source, action)
    if not Config.StaffProtection.enabled or not KG.Permissions.isStaff(source) then return false end
    KG.DB.addLog("staff_protection", "Punicao bloqueada para membro da staff", {
        source = source,
        user_id = KG.Framework.getUserId(source),
        name = GetPlayerName(source),
        action = action
    })
    return true
end

function KG.Punishments.alert(source, reason, score)
    for _, adminSource in ipairs(GetPlayers()) do
        adminSource = tonumber(adminSource)
        if KG.Permissions.check(adminSource, Config.Permissions.openPanel) then
            TriggerClientEvent("kronnos_guard:adminAlert", adminSource, {
                source = source,
                name = GetPlayerName(source),
                reason = reason,
                score = score
            })
        end
    end
end

function KG.Punishments.freeze(source, enabled)
    if not KG.Utils.validSource(source) then return false end
    TriggerClientEvent("kronnos_guard:setFrozen", source, enabled == true)
    return true
end

function KG.Punishments.kick(source, reason)
    if staffBlocked(source, "kick") then return false, "staff_protected" end
    if not KG.Utils.validSource(source) or not canPunish(source, "kick") then return false end
    KG.State.stats.kicks = KG.State.stats.kicks + 1
    KG.DB.addLog("kick", "Jogador removido", { source = source, name = GetPlayerName(source), reason = reason })
    KG.Webhooks.kick({
        player = GetPlayerName(source), source = source,
        user_id = KG.Framework.getUserId(source), reason = reason
    })
    DropPlayer(source, ("%s\n%s"):format(KG_LOCALE.kicked, tostring(reason or "")))
    return true
end

function KG.Punishments.ban(source, reason, banType, minutes, evidence, bannedBy)
    if staffBlocked(source, "ban") then return false, "staff_protected" end
    if not KG.Utils.validSource(source) or not canPunish(source, "ban") then return false end
    local ban, errorMessage = KG.Bans.create(source, reason, banType, minutes, evidence, bannedBy)
    if not ban then return false, errorMessage end
    DropPlayer(source, KG.Bans.formatMessage(ban))
    return true, ban
end
