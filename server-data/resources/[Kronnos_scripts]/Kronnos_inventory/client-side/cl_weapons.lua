--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: cl_weapons.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface("Kronnos_inventory")

local weaponNames = {
    "WEAPON_SNSPISTOL_MK2",
    "WEAPON_PISTOL_MK2",
    "WEAPON_GUSENBERG",
    "WEAPON_PISTOL50",
    "WEAPON_HEAVYPISTOL",
    "WEAPON_COMBATPISTOL",
    "WEAPON_COMBATPDW",
    "WEAPON_MACHINEPISTOL",
    "WEAPON_SMG_MK2",
    "WEAPON_SMG",
    "WEAPON_ASSAULTSMG",
    "WEAPON_MICROSMG",
    "WEAPON_SAWNOFFSHOTGUN",
    "WEAPON_PUMPSHOTGUN_MK2",
    "WEAPON_ASSAULTRIFLE",
    "WEAPON_ADVANCEDRIFLE",
    "WEAPON_ASSAULTRIFLE_MK2",
    "WEAPON_SPECIALCARBINE_MK2",
    "WEAPON_DOUBLEACTION",
    "WEAPON_CARBINERIFLE",
    "WEAPON_CARBINERIFLE_MK2",
    "WEAPON_SPECIALCARBINE",
    "WEAPON_FLAREGUN",
    "WEAPON_PETROLCAN",
    "WEAPON_POOLCUE",
    "WEAPON_KNIFE",
    "WEAPON_BAT"
}

local weaponByHash = {}

Citizen.CreateThread(function()
    for _, weaponName in ipairs(weaponNames) do
        weaponByHash[GetHashKey(weaponName)] = weaponName
    end

    while true do
        local ped = PlayerPedId()
        SetPedCanSwitchWeapon(ped, true)
        DisablePlayerVehicleRewards(PlayerId())
        Citizen.Wait(1000)
    end
end)

RegisterNetEvent("Kronnos_inventory:addAmmoToWeapon")
AddEventHandler("Kronnos_inventory:addAmmoToWeapon", function(weaponName, ammoAmount)
    local ped = PlayerPedId()
    local weaponHash = GetHashKey(weaponName)
    local amount = parseInt(ammoAmount)

    if amount <= 0 then return end
    if not HasPedGotWeapon(ped, weaponHash, false) then return end

    SetCurrentPedWeapon(ped, weaponHash, true)
    AddAmmoToPed(ped, weaponHash, amount)
    TriggerEvent("Notify", "sucesso", "Municao adicionada.")
end)

RegisterNetEvent("Kronnos_inventory:selectWeapon")
AddEventHandler("Kronnos_inventory:selectWeapon", function(weaponName)
    local ped = PlayerPedId()
    local weaponHash = GetHashKey(weaponName)

    if HasPedGotWeapon(ped, weaponHash, false) then
        SetCurrentPedWeapon(ped, weaponHash, true)
    end
end)

function src.hasWeapon(weaponName)
    return HasPedGotWeapon(PlayerPedId(), GetHashKey(weaponName), false)
end

function src.getCurrentWeapon()
    local selectedWeapon = GetSelectedPedWeapon(PlayerPedId())

    if selectedWeapon == GetHashKey("WEAPON_UNARMED") then
        return nil
    end

    return weaponByHash[selectedWeapon]
end

function src.getWeaponAmmo()
    local ped = PlayerPedId()
    local selectedWeapon = GetSelectedPedWeapon(ped)

    if selectedWeapon == GetHashKey("WEAPON_UNARMED") then
        return 0
    end

    return GetAmmoInPedWeapon(ped, selectedWeapon)
end
