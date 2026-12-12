--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: weapon_checks.lua.

==========================================================
]]
local blacklist = {}
local function rebuildBlacklist()
    blacklist = {}
    for _, weapon in ipairs(Config.Weapons.blacklist or {}) do blacklist[GetHashKey(weapon)] = true end
end
rebuildBlacklist()

AddEventHandler("kronnos_guard:clientConfig", function()
    Wait(0)
    rebuildBlacklist()
end)

CreateThread(function()
    while true do
        Wait(Config.Weapons.checkIntervalMs)
        if Config.Modules.antiWeapon then
            local weapon = GetSelectedPedWeapon(PlayerPedId())
            if blacklist[weapon] then
                TriggerServerEvent("kronnos_guard:weaponSignal", {
                    token = KronnosGuardClient.session, kind = "blacklist", weapon = weapon
                })
            end
            local modifier = type(GetPlayerWeaponDamageModifier) == "function"
                and GetPlayerWeaponDamageModifier(PlayerId()) or 1.0
            if modifier and modifier > Config.Weapons.maxDamageModifier then
                TriggerServerEvent("kronnos_guard:weaponSignal", {
                    token = KronnosGuardClient.session, kind = "damage_modifier", weapon = weapon, value = modifier
                })
            end
        end
    end
end)
