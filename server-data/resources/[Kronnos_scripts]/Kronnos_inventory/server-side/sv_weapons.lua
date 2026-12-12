--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: sv_weapons.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

vRP = Proxy.getInterface("vRP")
local vRPclient = Tunnel.getInterface("vRP")

function KronnosInventoryIsWeaponItem(item, itemType)
    if not item then return false end

    return itemType == "equipar"
        and (string.sub(item, 1, 7) == "WEAPON_" or string.sub(item, 1, 7) == "GADGET_")
end

function KronnosInventoryUseWeapon(source, user_id, weaponItem, slot)
    if vCLIENT.hasWeapon(source, weaponItem) then
        TriggerClientEvent("Notify", source, "negado", "Voce ja esta com essa arma equipada.")
        return false
    end

    if not vRP.tryGetInventoryItem(user_id, weaponItem, 1, true, slot) then
        TriggerClientEvent("Notify", source, "negado", "Nao foi possivel equipar essa arma.")
        return false
    end

    vRPclient.giveWeapons(source, {
        [weaponItem] = { ammo = 0 }
    }, false)

    vCLIENT._closeInventory(source)
    TriggerClientEvent("Kronnos_inventory:selectWeapon", source, weaponItem)
    vCLIENT._updateWeapons(source)
    TriggerClientEvent("Notify", source, "sucesso", "Arma equipada.")
    return true
end

local function getAmmoConfig(ammoItem)
    if not cfg or not cfg.weapons or not cfg.weapons.ammo then
        return nil
    end

    return cfg.weapons.ammo[ammoItem]
end

local function isAmmoCompatible(ammoItem, weaponName)
    local ammoConfig = getAmmoConfig(ammoItem)

    if not weaponName then
        return false
    end

    if not ammoConfig then
        local expectedAmmo = string.gsub(string.upper(weaponName), "WEAPON_", "AMMO_")
        return string.upper(ammoItem) == expectedAmmo
    end

    if not ammoConfig.weapons then return false end

    local selectedWeapon = string.upper(weaponName)
    for _, configWeapon in ipairs(ammoConfig.weapons) do
        if string.upper(configWeapon) == selectedWeapon then
            return true
        end
    end

    return false
end

function KronnosInventoryIsAmmoItem(item)
    return getAmmoConfig(item) ~= nil or string.sub(item, 1, 5) == "AMMO_"
end

function KronnosInventoryUseAmmo(source, user_id, ammoItem, slot, amount)
    local weaponName = vCLIENT.getCurrentWeapon(source)

    if not weaponName then
        TriggerClientEvent("Notify", source, "negado", "Voce precisa estar com uma arma na mao.")
        return false
    end

    if not isAmmoCompatible(ammoItem, weaponName) then
        TriggerClientEvent("Notify", source, "negado", "Essa municao nao serve nessa arma.")
        return false
    end

    local ammoAmount = parseInt(amount)
    if ammoAmount <= 0 then
        ammoAmount = 1
    end

    local availableAmmo = vRP.getInventoryItemAmount(user_id, ammoItem)
    if availableAmmo <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Voce nao possui essa municao.")
        return false
    end

    ammoAmount = math.min(ammoAmount, availableAmmo)

    if vRP.tryGetInventoryItem(user_id, ammoItem, ammoAmount, true, slot) then
        TriggerClientEvent("Kronnos_inventory:addAmmoToWeapon", source, weaponName, ammoAmount)
        return true
    end

    TriggerClientEvent("Notify", source, "negado", "Nao foi possivel usar a municao.")
    return false
end
