--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: money_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Money = { daily = {} }

local function validate(source, amount, reason, options)
    source, amount = tonumber(source), tonumber(amount)
    options = options or {}
    if not KG.Utils.validSource(source) then return false, "invalid_source" end
    if not amount or amount <= 0 or amount % 1 ~= 0 then return false, "invalid_amount" end
    if amount > (options.maxAmount or Config.Economy.maxMoneyPerAction) then return false, "amount_too_high" end
    if type(reason) ~= "string" or KG.Utils.trim(reason) == "" or #reason > 128 then return false, "invalid_reason" end
    if options.permission and not KG.Permissions.check(source, options.permission) then return false, "permission" end
    local origin = GetInvokingResource() or GetCurrentResourceName()
    if options.allowedResources then
        local allowed = false
        for _, resource in ipairs(options.allowedResources) do if resource == origin then allowed = true break end end
        if not allowed then return false, "origin" end
    end
    local cooldownOk = KG.Utils.cooldown("money:" .. origin, source, options.cooldown or Config.Economy.moneyCooldownSeconds)
    if not cooldownOk then return false, "cooldown" end
    return true, nil, origin, amount
end

local function dailyAllowed(source, amount)
    local day = os.date("!%Y-%m-%d")
    KG.Money.daily[source] = KG.Money.daily[source] or { day = day, amount = 0 }
    local state = KG.Money.daily[source]
    if state.day ~= day then state.day, state.amount = day, 0 end
    if Config.Economy.dailyLimit > 0 and state.amount + amount > Config.Economy.dailyLimit then return false end
    state.amount = state.amount + amount
    return true
end

local function log(action, source, account, amount, reason, origin)
    local data = {
        action = action, source = source, player = GetPlayerName(source),
        user_id = KG.Framework.getUserId(source), account = account,
        amount = amount, reason = reason, origin = origin
    }
    KG.DB.addLog("money", "Operacao financeira segura", data)
    if amount >= Config.Economy.highValueLogAt then
        KG.Webhooks.send("detections", "Movimentacao financeira alta", data, "medium")
    end
end

function KG.Money.add(source, account, amount, reason, options)
    if not Config.Modules.antiMoneyExploit then return KG.Framework.addMoney(source, account, amount) end
    local ok, failure, origin, normalized = validate(source, amount, reason, options)
    if not ok then return false, failure end
    if not dailyAllowed(source, normalized) then return false, "daily_limit" end
    local changed = KG.Framework.addMoney(source, account, normalized)
    if changed then log("add", source, account, normalized, reason, origin) end
    return changed
end

function KG.Money.remove(source, account, amount, reason, options)
    local ok, failure, origin, normalized = validate(source, amount, reason, options)
    if not ok then return false, failure end
    local changed = KG.Framework.removeMoney(source, account, normalized)
    if changed then log("remove", source, account, normalized, reason, origin) end
    return changed
end

function KG.Money.set(source, account, amount, reason, options)
    options = options or {}
    options.permission = options.permission or Config.Permissions.manageBans
    local ok, failure, origin, normalized = validate(source, amount, reason, options)
    if not ok then return false, failure end
    local changed = KG.Framework.setMoney(source, account, normalized)
    if changed then log("set", source, account, normalized, reason, origin) end
    return changed
end

exports("AddMoneySecure", KG.Money.add)
exports("RemoveMoneySecure", KG.Money.remove)
exports("SetMoneySecure", KG.Money.set)
