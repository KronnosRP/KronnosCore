--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_admin: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP","ks_admin")

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local startTime = os.time()
local liveLogsBuffer = {}
local maxLogs = 100

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================

-- Valida se o usuário tem permissão admin
local function hasAdminPermission(user_id)
    if not user_id then return false end
    return vRP.hasPermission(user_id, Config.Permission)
end

RegisterNetEvent("ks_admin:registerSpawnedVehicle")
AddEventHandler("ks_admin:registerSpawnedVehicle", function(netId)
    local source = source
    local user_id = vRP.getUserId(source)
    if not hasAdminPermission(user_id) then return end

    netId = tonumber(netId)
    if not netId then return end

    local vehicle = 0
    local deadline = GetGameTimer() + 3000
    repeat
        vehicle = NetworkGetEntityFromNetworkId(netId)
        if vehicle > 0 and DoesEntityExist(vehicle) then break end
        Wait(25)
    until GetGameTimer() >= deadline

    local ped = GetPlayerPed(source)
    if vehicle <= 0 or not DoesEntityExist(vehicle) or GetEntityType(vehicle) ~= 2 or ped <= 0 then return end
    if #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 15.0 then return end

    Entity(vehicle).state:set("owner", user_id, true)
    Entity(vehicle).state:set("adminSpawned", true, true)

    local identity = vRP.getUserIdentity(user_id)
    if identity and identity.registration then
        TriggerClientEvent("ks_admin:setSpawnedVehiclePlate", source, netId, tostring(identity.registration))
    end
end)

-- Pega o nome do jogador de forma segura
local function getSafeName(user_id, source)
    local name = "Desconhecido"
    if user_id then
        local identity = vRP.getUserIdentity(user_id)
        if identity then
            local firstName = identity.name or identity.firstname or ""
            local lastName = identity.firstname or identity.name or ""
            name = (firstName .. " " .. lastName):gsub("^%s+", ""):gsub("%s+$", "")
            if name == "" then name = "Sem Nome" end
        end
    end
    if name == "Desconhecido" or name == "Sem Nome" or name == " " then
        if source then 
            name = GetPlayerName(source) or "Player #"..source 
        end
    end
    return name
end

-- Normaliza nome do item para URL de imagem
local function normalizeItemName(itemId)
    local name = tostring(itemId)
    name = name:gsub("^wbody|", "")
    name = name:gsub("^wammo|", "")
    name = name:gsub("^WEAPON_", "weapon_")
    name = name:lower():gsub("%s+", "_")
    name = name:gsub("[^%w_%-]", "")
    return name
end

-- Tenta descobrir o nome do item
local function tryGetItemName(itemId)
    local idStr = tostring(itemId)
    
    if Config.ItemNames and Config.ItemNames[idStr] then
        return Config.ItemNames[idStr]
    end

    local name = vRP.getItemName(idStr)
    if name and name ~= "" and name ~= "nil" and name:lower() ~= idStr:lower() then 
        return name 
    end

    local idNum = tonumber(itemId)
    if idNum then
        name = vRP.getItemName(idNum)
        if name and name ~= "" and name ~= "nil" then 
            return name 
        end
    end
    
    return "Item " .. idStr
end

-- Formata dinheiro
local function formatMoney(val)
    val = tonumber(val) or 0
    if val >= 1000000 then 
        return string.format("$%.1fM", val/1000000) 
    end
    if val >= 1000 then 
        return string.format("$%.1fK", val/1000) 
    end
    return "$" .. tostring(math.floor(val))
end

-- Calcula uptime do servidor
local function getUptime()
    local uptimeSec = os.difftime(os.time(), startTime)
    local h = math.floor(uptimeSec / 3600)
    local m = math.floor((uptimeSec % 3600) / 60)
    return string.format("%dh %dm", h, m)
end

-- Adiciona log ao buffer
local function addLog(message)
    table.insert(liveLogsBuffer, 1, {
        timestamp = os.date("%H:%M:%S"),
        message = message
    })
    
    while #liveLogsBuffer > maxLogs do
        table.remove(liveLogsBuffer, #liveLogsBuffer)
    end
end

-- ========================================
-- INVENTÁRIO - ACESSO DIRETO
-- ========================================

vRP.prepare("ks_admin/get_datatable", "SELECT dvalue FROM vrp_user_data WHERE user_id = @user_id AND dkey = 'vRP:datatable'")

local function getRealInventory(user_id)
    local inventory = {}
    
    local data = vRP.getUserDataTable(user_id)
    if data and data.inventory then
        for slot, itemData in pairs(data.inventory) do
            if type(itemData) == "table" and itemData.item then
                local itemId = itemData.item
                local amount = tonumber(itemData.amount) or 0
                
                if amount > 0 then
                    local displayName = tryGetItemName(itemId)
                    local imageId = normalizeItemName(itemId)
                    
                    table.insert(inventory, {
                        id = tostring(itemId),
                        name = displayName,
                        img = imageId,
                        amount = amount
                    })
                end
            end
        end
        return inventory
    end
    
    local rows = vRP.query("ks_admin/get_datatable", { user_id = user_id })
    
    if #rows > 0 and rows[1].dvalue then
        local jsonData = rows[1].dvalue
        local success, datatable = pcall(json.decode, jsonData)
        
        if success and datatable and datatable.inventory then
            for slot, itemData in pairs(datatable.inventory) do
                if type(itemData) == "table" and itemData.item then
                    local itemId = itemData.item
                    local amount = tonumber(itemData.amount) or 0
                    
                    if amount > 0 then
                        local displayName = tryGetItemName(itemId)
                        local imageId = normalizeItemName(itemId)
                        
                        table.insert(inventory, {
                            id = tostring(itemId),
                            name = displayName,
                            img = imageId,
                            amount = amount
                        })
                    end
                end
            end
            return inventory
        end
    end
    
    return inventory
end

-- ========================================
-- GERENCIAMENTO DE GRUPOS (CORRIGIDO)
-- ========================================

local function loadGroupsConfig()
    local groups = {}
    
    -- FALLBACK: Grupos básicos padrão
    local defaultGroups = {
        ["admin"] = { name = "admin", title = "Administrador", gtype = "staff" },
        ["moderador"] = { name = "moderador", title = "Moderador", gtype = "staff" },
        ["suporte"] = { name = "suporte", title = "Suporte", gtype = "staff" },
        ["vip"] = { name = "vip", title = "VIP", gtype = "player" },
        ["user"] = { name = "user", title = "Usuário", gtype = "player" }
    }
    
    -- Tenta carregar grupos da vRP
    local success, groupsCfg = pcall(function()
        return module("cfg/groups")
    end)
    
    if success and groupsCfg and groupsCfg.groups then
        for groupName, groupData in pairs(groupsCfg.groups) do
            groups[groupName] = {
                name = groupName,
                title = groupData._config and groupData._config.title or groupName,
                gtype = groupData._config and groupData._config.gtype or "undefined"
            }
        end
        print("[ADMIN] ✅ Grupos carregados com sucesso")
        return groups
    else
        print("[ADMIN] ⚠️ Usando grupos padrão")
        return defaultGroups
    end
end

local function getUserGroups(user_id)
    local userGroups = {}
    
    if not user_id then return userGroups end
    
    local data = vRP.getUserDataTable(user_id)
    if data and data.groups then
        for group, _ in pairs(data.groups) do
            table.insert(userGroups, group)
        end
    end
    
    return userGroups
end

-- ========================================
-- EVENTO: DASHBOARD PRINCIPAL (CORRIGIDO)
-- ========================================

RegisterServerEvent("ks_admin:requestDashboard")
AddEventHandler("ks_admin:requestDashboard", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão.")
        return
    end
    
    local playersList = {}
    local totalEco = 0
    local onlineCount = 0
    
    -- CORRIGIDO: Obtém usuários online corretamente
    local users = vRP.getUsers()
    
    for k, v in pairs(users) do
        local target_id = k
        local target_source = v
        
        if target_id and target_source then
            local name = getSafeName(target_id, target_source)
            local wallet = vRP.getMoney(target_id) or 0
            local bank = vRP.getBankMoney(target_id) or 0
            local money = wallet + bank
            
            totalEco = totalEco + money
            onlineCount = onlineCount + 1
            
            table.insert(playersList, {
                id = target_id,
                name = name,
                ping = GetPlayerPing(target_source) or 0,
                money = formatMoney(money)
            })
        end
    end
    
    local adminName = getSafeName(user_id, source)
    
    local dashData = {
        adminName = adminName,
        online = onlineCount,
        max_slots = GetConvarInt("sv_maxclients", 32),
        economy = formatMoney(totalEco),
        uptime = getUptime(),
        players = playersList
    }
    
    local showroom = Config.Showroom or {}
    local itemCategories = Config.ItemCategories or {}
    local allItems = Config.ItemNames or {}
    local availableGroups = loadGroupsConfig()
    local logs = liveLogsBuffer
    
    TriggerClientEvent("ks_admin:receiveDashboard", source, dashData, showroom, itemCategories, allItems, availableGroups, logs)
    
    addLog("Dashboard acessado por " .. adminName .. " (ID: " .. user_id .. ")")
end)

-- ========================================
-- EVENTO: DETALHES DO JOGADOR
-- ========================================

RegisterServerEvent("ks_admin:reqPlayerDetails")
AddEventHandler("ks_admin:reqPlayerDetails", function(target_id)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.")
        return
    end
    
    local t_id = tonumber(target_id)
    if not t_id then return end
    
    local t_source = vRP.getUserSource(t_id)
    local inventory = getRealInventory(t_id)
    
    local health = 200
    local armor = 0
    local hunger = 0
    local thirst = 0
    
    if t_source then
        health = vRPclient.getHealth(t_source) or 200
        armor = vRPclient.getArmour(t_source) or 0
    end
    
    local data = vRP.getUserDataTable(t_id)
    if data then
        hunger = tonumber(data.hunger) or 0
        thirst = tonumber(data.thirst) or 0
    end
    
    local groups = getUserGroups(t_id)
    
    local details = {
        id = t_id,
        name = getSafeName(t_id, t_source),
        health = health,
        armor = armor,
        hunger = hunger,
        thirst = thirst,
        inventory = inventory,
        groups = groups
    }
    
    TriggerClientEvent("ks_admin:receiveDetails", source, details)
end)

-- ========================================
-- AÇÕES ADMINISTRATIVAS
-- ========================================

RegisterServerEvent("ks_admin:performAction")
AddEventHandler("ks_admin:performAction", function(actionType, target, extraData)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local adminName = getSafeName(user_id, source)
    
    if actionType == "dvall_server" then
        local vehs = GetAllVehicles()
        local count = 0
        for _, veh in ipairs(vehs) do
            if not IsPedAPlayer(GetPedInVehicleSeat(veh, -1)) then
                DeleteEntity(veh)
                count = count + 1
            end
        end
        TriggerClientEvent("Notify", source, "sucesso", count .. " veículos deletados.")
        addLog(adminName .. " deletou " .. count .. " veículos (DV All)")
        return
    end
    
    if actionType == "reviveall" then
        local users = vRP.getUsers()
        local count = 0
        for k, v in pairs(users) do
            vRPclient.varyHealth(v, 200)
            count = count + 1
        end
        TriggerClientEvent("Notify", source, "sucesso", count .. " jogadores revividos.")
        addLog(adminName .. " reviveu todos os jogadores (" .. count .. ")")
        return
    end
    
    if actionType == "clearchat" then
        TriggerClientEvent("chat:clear", -1)
        TriggerClientEvent("Notify", source, "sucesso", "Chat limpo.")
        addLog(adminName .. " limpou o chat global")
        return
    end
    
    if actionType == "freezeall" then
        local users = vRP.getUsers()
        local count = 0
        for k, v in pairs(users) do
            vRPclient.toggleFreeze(v, true)
            count = count + 1
        end
        TriggerClientEvent("Notify", source, "sucesso", count .. " jogadores congelados.")
        addLog(adminName .. " congelou todos os jogadores")
        return
    end
    
    local t_id = tonumber(target)
    if not t_id then return end
    
    local t_source = vRP.getUserSource(t_id)
    local targetName = getSafeName(t_id, t_source)
    
    if t_source then
        if actionType == "kick" then
            DropPlayer(t_source, "Kickado por " .. adminName)
            addLog(adminName .. " kickou " .. targetName .. " (ID: " .. t_id .. ")")
        
        elseif actionType == "ban" then
            vRP.setBanned(t_id, true)
            DropPlayer(t_source, "Banido por " .. adminName)
            addLog(adminName .. " baniu " .. targetName .. " (ID: " .. t_id .. ")")
        
        elseif actionType == "teleport_to" then
            local x, y, z = vRPclient.getPosition(t_source)
            if x then
                vRPclient.teleport(source, x, y, z)
                TriggerClientEvent("Notify", source, "sucesso", "Teleportado para " .. targetName)
                addLog(adminName .. " teleportou para " .. targetName)
            end
        
        elseif actionType == "teleport_here" then
            local x, y, z = vRPclient.getPosition(source)
            if x then
                vRPclient.teleport(t_source, x, y, z)
                TriggerClientEvent("Notify", source, "sucesso", targetName .. " trazido até você.")
                addLog(adminName .. " trouxe " .. targetName .. " até ele")
            end
        
        elseif actionType == "revive" then
            vRPclient.varyHealth(t_source, 200)
            TriggerClientEvent("Notify", source, "sucesso", targetName .. " revivido.")
            addLog(adminName .. " reviveu " .. targetName)
        
        elseif actionType == "heal" then
            vRPclient.setHealth(t_source, 400)
            TriggerClientEvent("Notify", source, "sucesso", targetName .. " curado.")
            addLog(adminName .. " curou " .. targetName)
        
        elseif actionType == "freeze" then
            vRPclient.toggleFreeze(t_source, true)
            TriggerClientEvent("Notify", source, "sucesso", targetName .. " congelado.")
            addLog(adminName .. " congelou " .. targetName)
        end
    else
        if actionType == "ban" then
            vRP.setBanned(t_id, true)
            TriggerClientEvent("Notify", source, "sucesso", "ID " .. t_id .. " banido (offline).")
            addLog(adminName .. " baniu ID " .. t_id .. " (offline)")
        else
            TriggerClientEvent("Notify", source, "negado", "Jogador offline.")
        end
    end
end)

-- ========================================
-- INVENTÁRIO
-- ========================================

RegisterServerEvent("ks_admin:giveItem")
AddEventHandler("ks_admin:giveItem", function(target_id, itemId, amount)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local t_id = tonumber(target_id)
    local qty = tonumber(amount) or 1
    
    if not t_id or not itemId or qty <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos.")
        return
    end
    
    local success = vRP.giveInventoryItem(t_id, itemId, qty)
    
    if success then
        local itemName = tryGetItemName(itemId)
        local adminName = getSafeName(user_id, source)
        local targetName = getSafeName(t_id, vRP.getUserSource(t_id))
        
        TriggerClientEvent("Notify", source, "sucesso", qty .. "x " .. itemName .. " dado para ID " .. t_id)
        addLog(adminName .. " deu " .. qty .. "x " .. itemName .. " para " .. targetName .. " (ID: " .. t_id .. ")")
    else
        TriggerClientEvent("Notify", source, "negado", "Falha ao dar item (inventário cheio?)")
    end
end)

RegisterServerEvent("ks_admin:removeItem")
AddEventHandler("ks_admin:removeItem", function(target_id, itemId, amount)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local t_id = tonumber(target_id)
    local qty = tonumber(amount) or 1
    
    if not t_id or not itemId then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos.")
        return
    end
    
    local success = vRP.tryGetInventoryItem(t_id, itemId, qty)
    
    if success then
        local itemName = tryGetItemName(itemId)
        local adminName = getSafeName(user_id, source)
        local targetName = getSafeName(t_id, vRP.getUserSource(t_id))
        
        TriggerClientEvent("Notify", source, "sucesso", qty .. "x " .. itemName .. " removido de ID " .. t_id)
        addLog(adminName .. " removeu " .. qty .. "x " .. itemName .. " de " .. targetName)
    else
        TriggerClientEvent("Notify", source, "negado", "Jogador não possui este item.")
    end
end)

RegisterServerEvent("ks_admin:spawnItemSelf")
AddEventHandler("ks_admin:spawnItemSelf", function(itemId, amount)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local qty = tonumber(amount) or 1
    
    if not itemId or qty <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos.")
        return
    end
    
    local success = vRP.giveInventoryItem(user_id, itemId, qty)
    
    if success then
        local itemName = tryGetItemName(itemId)
        local adminName = getSafeName(user_id, source)
        
        TriggerClientEvent("Notify", source, "sucesso", qty .. "x " .. itemName .. " adicionado ao seu inventário")
        addLog(adminName .. " spawnou " .. qty .. "x " .. itemName .. " para si mesmo")
    else
        TriggerClientEvent("Notify", source, "negado", "Falha ao dar item (inventário cheio?)")
    end
end)

-- ========================================
-- GRUPOS
-- ========================================

RegisterServerEvent("ks_admin:addGroup")
AddEventHandler("ks_admin:addGroup", function(target_id, groupName)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local t_id = tonumber(target_id)
    
    if not t_id or not groupName then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos.")
        return
    end
    
    vRP.addUserGroup(t_id, groupName)
    
    local adminName = getSafeName(user_id, source)
    local targetName = getSafeName(t_id, vRP.getUserSource(t_id))
    
    TriggerClientEvent("Notify", source, "sucesso", "Grupo '" .. groupName .. "' adicionado para ID " .. t_id)
    addLog(adminName .. " adicionou grupo '" .. groupName .. "' para " .. targetName .. " (ID: " .. t_id .. ")")
    
    local availableGroups = loadGroupsConfig()
    local userGroups = getUserGroups(t_id)
    TriggerClientEvent("ks_admin:receiveGroups", source, availableGroups, userGroups, t_id)
end)

RegisterServerEvent("ks_admin:removeGroup")
AddEventHandler("ks_admin:removeGroup", function(target_id, groupName)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local t_id = tonumber(target_id)
    
    if not t_id or not groupName then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos.")
        return
    end
    
    vRP.removeUserGroup(t_id, groupName)
    
    local adminName = getSafeName(user_id, source)
    local targetName = getSafeName(t_id, vRP.getUserSource(t_id))
    
    TriggerClientEvent("Notify", source, "sucesso", "Grupo '" .. groupName .. "' removido de ID " .. t_id)
    addLog(adminName .. " removeu grupo '" .. groupName .. "' de " .. targetName .. " (ID: " .. t_id .. ")")
    
    local availableGroups = loadGroupsConfig()
    local userGroups = getUserGroups(t_id)
    TriggerClientEvent("ks_admin:receiveGroups", source, availableGroups, userGroups, t_id)
end)

RegisterServerEvent("ks_admin:requestGroups")
AddEventHandler("ks_admin:requestGroups", function(target_id)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local t_id = tonumber(target_id)
    if not t_id then return end
    
    local availableGroups = loadGroupsConfig()
    local userGroups = getUserGroups(t_id)
    
    TriggerClientEvent("ks_admin:receiveGroups", source, availableGroups, userGroups, t_id)
end)

-- ========================================
-- ANÚNCIO GLOBAL
-- ========================================

RegisterServerEvent("ks_admin:sendAnnouncement")
AddEventHandler("ks_admin:sendAnnouncement", function(message)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    if not message or message == "" then return end
    
    local adminName = getSafeName(user_id, source)
    
    TriggerClientEvent("Notify", -1, "importante", "[ANÚNCIO] " .. message)
    
    addLog(adminName .. " enviou anúncio global: " .. message)
end)

-- ========================================
-- TELEPORTE XYZ
-- ========================================

RegisterServerEvent("ks_admin:teleportXYZ")
AddEventHandler("ks_admin:teleportXYZ", function(x, y, z)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if not hasAdminPermission(user_id) then return end
    
    local coordX = tonumber(x)
    local coordY = tonumber(y)
    local coordZ = tonumber(z)
    
    if not coordX or not coordY or not coordZ then
        TriggerClientEvent("Notify", source, "negado", "Coordenadas inválidas.")
        return
    end
    
    vRPclient.teleport(source, coordX, coordY, coordZ)
    
    local adminName = getSafeName(user_id, source)
    TriggerClientEvent("Notify", source, "sucesso", "Teleportado para " .. coordX .. ", " .. coordY .. ", " .. coordZ)
    addLog(adminName .. " teleportou para XYZ: " .. coordX .. ", " .. coordY .. ", " .. coordZ)
end)

-- ========================================
-- LOG INICIAL
-- ========================================
addLog("Sistema de Admin Kronnos Nexus Prime iniciado")
