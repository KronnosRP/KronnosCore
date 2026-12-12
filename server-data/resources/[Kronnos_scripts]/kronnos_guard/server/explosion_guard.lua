--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: explosion_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Explosions = { counters = {} }

local blockedTypes, allowedTypes = {}, {}
for _, value in ipairs(Config.Explosions.blockedTypes) do blockedTypes[value] = true end
for _, value in ipairs(Config.Explosions.allowedTypes) do allowedTypes[value] = true end

local function increment(sender)
    local now = os.time()
    local bucket = KG.Explosions.counters[sender]
    if not bucket or now - bucket.started >= Config.Explosions.windowSeconds then
        bucket = { started = now, count = 0 }
        KG.Explosions.counters[sender] = bucket
    end
    bucket.count = bucket.count + 1
    return bucket.count
end

AddEventHandler("explosionEvent", function(sender, event)
    if not Config.Modules.antiExplosion or not KG.Utils.validSource(sender) then return end
    if KG.Permissions.hasBypass(sender) or KG.Utils.isLegal(sender, "explosion") then return end
    local explosionType = event.explosionType
    local coords = { x = event.posX + 0.0, y = event.posY + 0.0, z = event.posZ + 0.0 }
    local safeZone, zoneName = KG.Utils.isInSafeZone(coords)
    local count = increment(sender)
    local reason
    if blockedTypes[explosionType] then reason = "blocked_type"
    elseif next(allowedTypes) and not allowedTypes[explosionType] then reason = "type_not_allowed"
    elseif safeZone and Config.Explosions.cancelInSafeZones then reason = "safe_zone"
    elseif count > Config.Explosions.maxPerWindow then reason = "spam" end
    if reason then
        CancelEvent()
        KG.State.stats.blockedExplosions = KG.State.stats.blockedExplosions + 1
        KG.Detections.report(sender, "explosion:" .. reason, reason == "spam" and "high" or "medium", {
            explosionType = explosionType, count = count, coords = coords, zone = zoneName
        }, { serverEvidence = true })
    end
end)

exports("RegisterLegalExplosion", function(source, reason, duration)
    return KG.Utils.setLegal(source, "explosion", reason, duration)
end)

