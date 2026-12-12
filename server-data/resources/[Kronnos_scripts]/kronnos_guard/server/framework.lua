--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: framework.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Framework = { name = "standalone", object = nil }

local function loadLegacyVrp()
    if GetResourceState("vrp") ~= "started" then return false end

    if type(module) ~= "function" then
        local source = LoadResourceFile("vrp", "lib/utils.lua")
        if not source then return false end
        local chunk, errorMessage = load(source, "@vrp/lib/utils.lua", "t", _ENV)
        if not chunk then
            KG.Utils.log("error", "Falha carregando vRP utils: " .. tostring(errorMessage))
            return false
        end
        chunk()
    end

    local ok, interface = pcall(function()
        local Proxy = module("vrp", "lib/Proxy")
        return Proxy.getInterface("vRP")
    end)
    if ok and interface then
        KG.Framework.name = "vrpex"
        KG.Framework.object = interface
        return true
    end
    return false
end

function KG.Framework.detect()
    local requested = string.lower(Config.Framework.type or "standalone")
    if requested == "vrpex" or requested == "vrp" or Config.Framework.autoDetect then
        if loadLegacyVrp() then return KG.Framework.name end
    end

    if (requested == "esx" or Config.Framework.autoDetect) and GetResourceState("es_extended") == "started" then
        local ok, object = pcall(function() return exports.es_extended:getSharedObject() end)
        if ok and object then
            KG.Framework.name, KG.Framework.object = "esx", object
            return KG.Framework.name
        end
    end

    if (requested == "qbcore" or Config.Framework.autoDetect) and GetResourceState("qb-core") == "started" then
        local ok, object = pcall(function() return exports["qb-core"]:GetCoreObject() end)
        if ok and object then
            KG.Framework.name, KG.Framework.object = "qbcore", object
            return KG.Framework.name
        end
    end

    KG.Framework.name, KG.Framework.object = "standalone", nil
    return KG.Framework.name
end

function KG.Framework.getUserId(source)
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        return framework.getUserId(source)
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        return player and (player.identifier or source) or nil
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.PlayerData.citizenid or nil
    end
    return source
end

function KG.Framework.hasPermission(source, permission)
    if not permission or permission == "" then return true end
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        return userId and framework.hasPermission(userId, permission) or false
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        local group = player and player.getGroup and player.getGroup() or "user"
        return group == permission or group == "admin" or group == "superadmin"
    elseif KG.Framework.name == "qbcore" then
        return framework.Functions.HasPermission(source, permission)
    end
    return false
end

local function configuredStaffId(userId)
    userId = tonumber(userId)
    if not userId then return false end
    for _, protectedId in ipairs(Config.StaffProtection.protectedUserIds or {}) do
        if userId == tonumber(protectedId) then return true end
    end
    return false
end

local function configuredStaffGroup(groups)
    if type(groups) ~= "table" then return false end
    for _, group in ipairs(Config.StaffProtection.groups or {}) do
        if groups[group] ~= nil then return true end
    end
    return false
end

function KG.Framework.isStaffUserId(userId)
    if not Config.StaffProtection.enabled then return false end
    if configuredStaffId(userId) then return true end
    if KG.Framework.name ~= "vrpex" or not KG.Framework.object or not userId then return false end

    local framework = KG.Framework.object
    local ok, groups = pcall(function() return framework.getUserGroups(tonumber(userId)) end)
    if ok and configuredStaffGroup(groups) then return true end

    -- Durante a deferral o usuario ainda nao existe em user_tables.
    local dataOk, encoded = pcall(function()
        return framework.getUData(tonumber(userId), "vRP:datatable")
    end)
    if dataOk then
        local datatable = KG.Utils.decode(encoded, {})
        if configuredStaffGroup(datatable and datatable.groups) then return true end
    end
    return false
end

function KG.Framework.isStaff(source)
    if not Config.StaffProtection.enabled then return false end
    source = tonumber(source)
    if not source then return false end
    local userId = KG.Framework.getUserId(source)
    if KG.Framework.isStaffUserId(userId) then return true end
    for _, permission in ipairs(Config.StaffProtection.permissions or {}) do
        if KG.Framework.hasPermission(source, permission) then return true end
    end
    return false
end

function KG.Framework.getJob(source)
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        if not userId then return nil end
        local groups = framework.getUserGroups(userId) or {}
        for group in pairs(groups) do return group end
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        return player and player.job and player.job.name or nil
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.PlayerData.job and player.PlayerData.job.name or nil
    end
    return nil
end

function KG.Framework.getMoney(source, account)
    local framework = KG.Framework.object
    account = account or "cash"
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        if not userId then return nil end
        return account == "bank" and framework.getBankMoney(userId) or framework.getMoney(userId)
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        if not player then return nil end
        return account == "bank" and player.getAccount("bank").money or player.getMoney()
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.PlayerData.money[account] or nil
    end
    return nil
end

function KG.Framework.addMoney(source, account, amount)
    local framework = KG.Framework.object
    account = account or "cash"
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        if not userId then return false end
        if account == "bank" then framework.giveBankMoney(userId, amount) else framework.giveMoney(userId, amount) end
        return true
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        if not player then return false end
        if account == "bank" then player.addAccountMoney("bank", amount) else player.addMoney(amount) end
        return true
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.Functions.AddMoney(account, amount, "kronnos_guard") or false
    end
    return false
end

function KG.Framework.removeMoney(source, account, amount)
    local current = KG.Framework.getMoney(source, account)
    if not current or current < amount then return false end
    local framework = KG.Framework.object
    account = account or "cash"
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        return account == "bank" and framework.tryWithdraw(userId, amount) or framework.tryPayment(userId, amount)
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        if account == "bank" then player.removeAccountMoney("bank", amount) else player.removeMoney(amount) end
        return true
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.Functions.RemoveMoney(account, amount, "kronnos_guard") or false
    end
    return false
end

function KG.Framework.setMoney(source, account, amount)
    local framework = KG.Framework.object
    account = account or "cash"
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        if not userId then return false end
        if account == "bank" then framework.setBankMoney(userId, amount) else framework.setMoney(userId, amount) end
        return true
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        if not player then return false end
        if account == "bank" then player.setAccountMoney("bank", amount) else player.setMoney(amount) end
        return true
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.Functions.SetMoney(account, amount, "kronnos_guard") or false
    end
    return false
end

function KG.Framework.itemExists(item)
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        return framework.itemBodyList(item) ~= nil
    elseif KG.Framework.name == "esx" then
        return framework.Items and framework.Items[item] ~= nil
    elseif KG.Framework.name == "qbcore" then
        return framework.Shared.Items[item] ~= nil
    end
    return false
end

function KG.Framework.giveItem(source, item, amount)
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        if not userId then return false end
        local nextWeight = framework.getInventoryWeight(userId) + framework.getItemWeight(item) * amount
        if nextWeight > framework.getInventoryMaxWeight(userId) then return false, "inventory_full" end
        framework.giveInventoryItem(userId, item, amount)
        return true
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        if not player then return false end
        if player.canCarryItem and not player.canCarryItem(item, amount) then return false, "inventory_full" end
        player.addInventoryItem(item, amount)
        return true
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.Functions.AddItem(item, amount, false, false, "kronnos_guard") or false
    end
    return false
end

function KG.Framework.removeItem(source, item, amount)
    local framework = KG.Framework.object
    if KG.Framework.name == "vrpex" then
        local userId = framework.getUserId(source)
        return userId and framework.tryGetInventoryItem(userId, item, amount) or false
    elseif KG.Framework.name == "esx" then
        local player = framework.GetPlayerFromId(source)
        local inventoryItem = player and player.getInventoryItem(item)
        if not inventoryItem or inventoryItem.count < amount then return false end
        player.removeInventoryItem(item, amount)
        return true
    elseif KG.Framework.name == "qbcore" then
        local player = framework.Functions.GetPlayer(source)
        return player and player.Functions.RemoveItem(item, amount, false, "kronnos_guard") or false
    end
    return false
end
