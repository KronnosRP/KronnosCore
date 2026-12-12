--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: weapon_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Weapons = { legal = {} }
local projectileCounters = {}

local blacklist = KG.Utils.modelSet(Config.Weapons.blacklist)

function KG.Weapons.registerLegal(source, weapon, reason, duration)
    source = tonumber(source)
    local hash = type(weapon) == "number" and weapon or GetHashKey(weapon)
    KG.Weapons.legal[source] = KG.Weapons.legal[source] or {}
    KG.Weapons.legal[source][hash] = {
        reason = reason or "registered", expires = os.time() + math.max(1, tonumber(duration) or 10)
    }
    return true
end

function KG.Weapons.isLegal(source, weapon)
    local entry = KG.Weapons.legal[source] and KG.Weapons.legal[source][weapon]
    if not entry then return false end
    if entry.expires <= os.time() then KG.Weapons.legal[source][weapon] = nil return false end
    return true
end

AddEventHandler("giveWeaponEvent", function(sender, data)
    if not Config.Modules.antiWeapon or not KG.Utils.validSource(sender) then return end
    local weapon = data.weaponType
    if blacklist[weapon] and not KG.Permissions.hasBypass(sender) and not KG.Weapons.isLegal(sender, weapon) then
        CancelEvent()
        KG.Detections.report(sender, "weapon:blacklisted_give", "high", {
            weapon = weapon, ammo = data.ammo
        }, { serverEvidence = true })
    end
end)

AddEventHandler("weaponDamageEvent", function(sender, data)
    if not Config.Modules.antiWeapon or not KG.Utils.validSource(sender) then return end
    if blacklist[data.weaponType] and not KG.Permissions.hasBypass(sender) and not KG.Weapons.isLegal(sender, data.weaponType) then
        CancelEvent()
        KG.Detections.report(sender, "weapon:blacklisted_damage", "high", {
            weapon = data.weaponType, damage = data.weaponDamage
        }, { serverEvidence = true })
    end
end)

AddEventHandler("startProjectileEvent", function(sender, data)
    if not Config.Modules.antiWeapon or not KG.Utils.validSource(sender) then return end
    local now = os.time()
    local bucket = projectileCounters[sender]
    if not bucket or now - bucket.started >= 5 then
        bucket = { started = now, count = 0 }
        projectileCounters[sender] = bucket
    end
    bucket.count = bucket.count + 1
    if blacklist[data.weaponHash] or bucket.count > 8 then
        CancelEvent()
        KG.Detections.report(sender, "weapon:projectile", bucket.count > 8 and "high" or "medium", {
            weapon = data.weaponHash, projectile = data.projectileHash, count = bucket.count
        }, { serverEvidence = true })
    end
end)

RegisterNetEvent("kronnos_guard:weaponSignal")
AddEventHandler("kronnos_guard:weaponSignal", function(payload)
    local playerSource = source
    if type(payload) ~= "table" then return end
    if payload.token ~= KG.State.sessions[playerSource] then return end
    local weapon = tonumber(payload.weapon)
    if not weapon or KG.Permissions.hasBypass(playerSource) or KG.Weapons.isLegal(playerSource, weapon) then return end
    if payload.kind == "blacklist" and blacklist[weapon] then
        KG.Detections.report(playerSource, "weapon:blacklisted_client", "medium", payload, {
            serverEvidence = false
        })
    elseif payload.kind == "damage_modifier" and tonumber(payload.value) > Config.Weapons.maxDamageModifier then
        KG.Detections.report(playerSource, "weapon:damage_modifier", "medium", payload, {
            serverEvidence = false
        })
    end
end)

AddEventHandler("playerDropped", function()
    KG.Weapons.legal[source] = nil
    projectileCounters[source] = nil
end)

exports("RegisterLegalWeaponGive", KG.Weapons.registerLegal)
