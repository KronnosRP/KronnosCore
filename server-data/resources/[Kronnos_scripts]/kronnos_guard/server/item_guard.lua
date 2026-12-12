--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: item_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Items = {}

local function validate(source, item, amount, reason, options)
    source, amount = tonumber(source), tonumber(amount)
    options = options or {}
    if not KG.Utils.validSource(source) then return false, "invalid_source" end
    if type(item) ~= "string" or item == "" or #item > 64 then return false, "invalid_item" end
    if not amount or amount <= 0 or amount % 1 ~= 0 then return false, "invalid_amount" end
    if amount > (options.maxAmount or Config.Economy.maxItemPerAction) then return false, "amount_too_high" end
    if type(reason) ~= "string" or KG.Utils.trim(reason) == "" or #reason > 128 then return false, "invalid_reason" end
    if not KG.Framework.itemExists(item) then return false, "unknown_item" end
    if options.permission and not KG.Permissions.check(source, options.permission) then return false, "permission" end
    if options.targetSource then
        local sourceCoords, targetCoords = KG.Utils.getCoords(source), KG.Utils.getCoords(options.targetSource)
        if KG.Utils.distance(sourceCoords, targetCoords) > (options.maxDistance or 5.0) then return false, "distance" end
    end
    local origin = GetInvokingResource() or GetCurrentResourceName()
    if options.allowedResources then
        local allowed = false
        for _, resource in ipairs(options.allowedResources) do if resource == origin then allowed = true break end end
        if not allowed then return false, "origin" end
    end
    local cooldownOk = KG.Utils.cooldown("item:" .. origin, source, options.cooldown or Config.Economy.itemCooldownSeconds)
    if not cooldownOk then return false, "cooldown" end
    return true, nil, origin, amount
end

local function log(action, source, item, amount, reason, origin)
    KG.DB.addLog("item", "Operacao de item segura", {
        action = action, source = source, player = GetPlayerName(source),
        user_id = KG.Framework.getUserId(source), item = item,
        amount = amount, reason = reason, origin = origin
    })
end

function KG.Items.give(source, item, amount, reason, options)
    local ok, failure, origin, normalized = validate(source, item, amount, reason, options)
    if not ok then return false, failure end
    local changed, frameworkFailure = KG.Framework.giveItem(source, item, normalized)
    if changed then log("give", source, item, normalized, reason, origin) end
    return changed, frameworkFailure
end

function KG.Items.remove(source, item, amount, reason, options)
    local ok, failure, origin, normalized = validate(source, item, amount, reason, options)
    if not ok then return false, failure end
    local changed = KG.Framework.removeItem(source, item, normalized)
    if changed then log("remove", source, item, normalized, reason, origin) end
    return changed
end

exports("GiveItemSecure", KG.Items.give)
exports("RemoveItemSecure", KG.Items.remove)

