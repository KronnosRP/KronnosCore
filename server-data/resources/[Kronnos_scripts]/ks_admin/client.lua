--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_admin: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

-- ========================================
-- VARIÁVEIS GLOBAIS
-- ========================================
local isNuiOpen = false
local staffModes = { 
    noclip = false, 
    god = false, 
    invisible = false, 
    esp = false 
}

-- ========================================
-- COMANDO PRINCIPAL
-- ========================================
RegisterCommand(Config.Command, function()
    if isNuiOpen then return end
    
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open" })
    isNuiOpen = true
    
    TriggerServerEvent("ks_admin:requestDashboard")
end)

RegisterKeyMapping(Config.Command, 'Abrir Painel Admin', 'keyboard', 'INSERT')

-- ========================================
-- EVENTOS DO SERVIDOR
-- ========================================

RegisterNetEvent("ks_admin:receiveDashboard")
AddEventHandler("ks_admin:receiveDashboard", function(data, showroom, itemCategories, allItems, availableGroups, logs)
    SendNUIMessage({ 
        action = "updateDashboard", 
        data = data, 
        showroom = showroom,
        itemCategories = itemCategories,
        allItems = allItems,
        availableGroups = availableGroups,
        logs = logs
    })
end)

RegisterNetEvent("ks_admin:receiveDetails")
AddEventHandler("ks_admin:receiveDetails", function(details)
    SendNUIMessage({ 
        action = "openDetails", 
        data = details 
    })
end)

RegisterNetEvent("ks_admin:receiveGroups")
AddEventHandler("ks_admin:receiveGroups", function(availableGroups, userGroups, targetId)
    SendNUIMessage({
        action = "updateGroups",
        availableGroups = availableGroups,
        userGroups = userGroups,
        targetId = targetId
    })
end)

-- ========================================
-- CALLBACKS DA NUI
-- ========================================

RegisterNUICallback("close", function(data, cb)
    SetNuiFocus(false, false)
    isNuiOpen = false
    cb('ok')
end)

RegisterNUICallback("performAction", function(data, cb)
    TriggerServerEvent("ks_admin:performAction", data.type, data.target)
    cb('ok')
end)

RegisterNUICallback("reqDetails", function(data, cb)
    TriggerServerEvent("ks_admin:reqPlayerDetails", data.target)
    cb('ok')
end)

RegisterNUICallback("requestUpdate", function(data, cb)
    if isNuiOpen then
        TriggerServerEvent("ks_admin:requestDashboard")
    end
    cb('ok')
end)

RegisterNUICallback("giveItem", function(data, cb)
    TriggerServerEvent("ks_admin:giveItem", data.target, data.itemId, data.amount)
    cb('ok')
end)

RegisterNUICallback("removeItem", function(data, cb)
    TriggerServerEvent("ks_admin:removeItem", data.target, data.itemId, data.amount)
    cb('ok')
end)

RegisterNUICallback("spawnItemSelf", function(data, cb)
    TriggerServerEvent("ks_admin:spawnItemSelf", data.itemId, data.amount)
    cb('ok')
end)

RegisterNUICallback("addGroup", function(data, cb)
    TriggerServerEvent("ks_admin:addGroup", data.target, data.groupName)
    cb('ok')
end)

RegisterNUICallback("removeGroup", function(data, cb)
    TriggerServerEvent("ks_admin:removeGroup", data.target, data.groupName)
    cb('ok')
end)

RegisterNUICallback("requestGroups", function(data, cb)
    TriggerServerEvent("ks_admin:requestGroups", data.target)
    cb('ok')
end)

RegisterNUICallback("sendAnnouncement", function(data, cb)
    TriggerServerEvent("ks_admin:sendAnnouncement", data.message)
    cb('ok')
end)

RegisterNUICallback("teleportXYZ", function(data, cb)
    TriggerServerEvent("ks_admin:teleportXYZ", data.x, data.y, data.z)
    cb('ok')
end)

-- ========================================
-- VEÍCULOS
-- ========================================

RegisterNUICallback("spawnVehicle", function(data, cb)
    local modelHash = GetHashKey(data.model)
    
    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 100 do 
        Wait(10)
        timeout = timeout + 1
    end
    
    if not HasModelLoaded(modelHash) then
        cb('error')
        return
    end
    
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    
    local vehicle = CreateVehicle(modelHash, coords.x, coords.y, coords.z, heading, true, false)
    
    if DoesEntityExist(vehicle) then
        NetworkRegisterEntityAsNetworked(vehicle)
        local networkTimeout = GetGameTimer() + 3000
        while not NetworkGetEntityIsNetworked(vehicle) and GetGameTimer() < networkTimeout do
            NetworkRegisterEntityAsNetworked(vehicle)
            Wait(0)
        end

        SetPedIntoVehicle(ped, vehicle, -1)
        SetVehicleEngineOn(vehicle, true, true, false)
        SetVehicleOnGroundProperly(vehicle)

        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        if netId > 0 then
            TriggerServerEvent("ks_admin:registerSpawnedVehicle", netId)
        end
    end
    
    SetModelAsNoLongerNeeded(modelHash)
    cb('ok')
end)

RegisterNetEvent("ks_admin:setSpawnedVehiclePlate")
AddEventHandler("ks_admin:setSpawnedVehiclePlate", function(netId, plate)
    netId = tonumber(netId) or 0
    local vehicle = NetToVeh(netId)
    local deadline = GetGameTimer() + 3000
    while vehicle == 0 and GetGameTimer() < deadline do
        Wait(25)
        vehicle = NetToVeh(netId)
    end

    if vehicle ~= 0 and DoesEntityExist(vehicle) then
        SetVehicleNumberPlateText(vehicle, tostring(plate))
    end
end)

RegisterNUICallback("vehicleAction", function(data, cb)
    if data.action == "dvall" then
        TriggerServerEvent("ks_admin:performAction", "dvall_server", 0)
    else
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle == 0 then
            local coords = GetEntityCoords(ped)
            vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
        end
        
        if vehicle ~= 0 and DoesEntityExist(vehicle) then
            if data.action == "dv" then
                DeleteEntity(vehicle)
            elseif data.action == "fix" then
                SetVehicleFixed(vehicle)
                SetVehicleDirtLevel(vehicle, 0.0)
                SetVehicleEngineHealth(vehicle, 1000.0)
                SetVehicleBodyHealth(vehicle, 1000.0)
            end
        end
    end
    cb('ok')
end)

-- ========================================
-- MUNDO & CLIMA (CORRIGIDO)
-- ========================================
RegisterNUICallback("worldAction", function(data, cb)
    if data.action == "weather" then
        local weatherType = data.value
        
        SetWeatherTypeNowPersist(weatherType)
        SetWeatherTypeNow(weatherType)
        SetWeatherTypePersist(weatherType)
        
        Citizen.CreateThread(function()
            for i = 1, 30 do
                SetWeatherTypeNow(weatherType)
                Citizen.Wait(100)
            end
        end)
        
    elseif data.action == "time" then
        local hour = tonumber(data.value) or 12
        
        NetworkOverrideClockTime(hour, 0, 0)
        
        Citizen.CreateThread(function()
            for i = 1, 30 do
                NetworkOverrideClockTime(hour, 0, 0)
                Citizen.Wait(100)
            end
        end)
    end
    
    cb('ok')
end)

-- ========================================
-- STAFF MODES
-- ========================================
RegisterNUICallback("toggleStaffMode", function(data, cb)
    staffModes[data.mode] = data.state
    
    local ped = PlayerPedId()
    
    if data.mode == "noclip" then
        if data.state then
            SetEntityCollision(ped, false, false)
            FreezeEntityPosition(ped, true)
            SetEntityVisible(ped, false, false)
            SetEntityInvincible(ped, true)
            SetLocalPlayerVisibleLocally(true)
        else
            SetEntityCollision(ped, true, true)
            FreezeEntityPosition(ped, false)
            SetEntityVisible(ped, true, false)
            SetEntityInvincible(ped, false)
        end
        
    elseif data.mode == "god" then
        SetEntityInvincible(ped, data.state)
        
    elseif data.mode == "invisible" then
        SetEntityVisible(ped, not data.state, false)
        SetLocalPlayerVisibleLocally(not data.state)
        
    elseif data.mode == "esp" then
        -- ESP implementado via thread
    end
    
    cb('ok')
end)

-- ========================================
-- NOCLIP THREAD
-- ========================================
Citizen.CreateThread(function()
    while true do
        local idle = 1000
        
        if staffModes.noclip then
            idle = 0
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local dx, dy, dz = GetCamDirection()
            
            local speed = 1.0
            if IsControlPressed(0, 21) then
                speed = 3.0
            elseif IsControlPressed(0, 19) then
                speed = 5.0
            end
            
            SetEntityVelocity(ped, 0.0, 0.0, 0.0)
            
            local newX, newY, newZ = coords.x, coords.y, coords.z
            
            if IsControlPressed(0, 32) then
                newX = newX + speed * dx
                newY = newY + speed * dy
                newZ = newZ + speed * dz
            end
            
            if IsControlPressed(0, 33) then
                newX = newX - speed * dx
                newY = newY - speed * dy
                newZ = newZ - speed * dz
            end
            
            if IsControlPressed(0, 34) then
                newX = newX + speed * (-dy)
                newY = newY + speed * dx
            end
            
            if IsControlPressed(0, 35) then
                newX = newX - speed * (-dy)
                newY = newY - speed * dx
            end
            
            if IsControlPressed(0, 44) then
                newZ = newZ - speed * 0.5
            end
            
            if IsControlPressed(0, 38) then
                newZ = newZ + speed * 0.5
            end
            
            SetEntityCoordsNoOffset(ped, newX, newY, newZ, true, true, true)
        end
        
        Citizen.Wait(idle)
    end
end)

-- ========================================
-- ESP THREAD
-- ========================================
Citizen.CreateThread(function()
    while true do
        local idle = 1000
        
        if staffModes.esp then
            idle = 0
            
            local players = GetActivePlayers()
            for _, player in ipairs(players) do
                if player ~= PlayerId() then
                    local ped = GetPlayerPed(player)
                    local coords = GetEntityCoords(ped)
                    local dist = #(GetEntityCoords(PlayerPedId()) - coords)
                    
                    if dist < 500.0 then
                        DrawMarker(
                            2,
                            coords.x, coords.y, coords.z + 1.0,
                            0.0, 0.0, 0.0,
                            0.0, 0.0, 0.0,
                            0.3, 0.3, 0.3,
                            255, 0, 0, 200,
                            false, true, 2, false, nil, nil, false
                        )
                    end
                end
            end
        end
        
        Citizen.Wait(idle)
    end
end)

-- ========================================
-- FUNÇÕES AUXILIARES
-- ========================================
function GetCamDirection()
    local heading = GetGameplayCamRelativeHeading() + GetEntityHeading(PlayerPedId())
    local pitch = GetGameplayCamRelativePitch()
    
    local x = -math.sin(heading * math.pi / 180.0)
    local y = math.cos(heading * math.pi / 180.0)
    local z = math.sin(pitch * math.pi / 180.0)
    
    local len = math.sqrt(x*x + y*y + z*z)
    if len ~= 0 then
        x = x / len
        y = y / len
        z = z / len
    end
    
    return x, y, z
end
