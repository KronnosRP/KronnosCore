--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso desmanche_simples: client.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-- Variáveis Globais
local currentVehicle = nil
local isWorking = false
local isCarrying = false
local isBusy = false 
local partsDelivered = 0
local targetVehicleNetId = 0
local propObject = nil

-- Armazena o local de entrega ATUAL (baseado em onde o job começou)
local currentDeliverySpot = nil 

-- [[ CONFIG PEÇAS ]]
local vehicleParts = {
    { bone = "door_dside_f", type = "door", label = "Porta Motorista", prop = "prop_car_door_01" },
    { bone = "door_pside_f", type = "door", label = "Porta Passageiro", prop = "prop_car_door_01" },
    { bone = "door_dside_r", type = "door", label = "Porta Tras. Esq", prop = "prop_car_door_01" },
    { bone = "door_pside_r", type = "door", label = "Porta Tras. Dir", prop = "prop_car_door_01" },
    { bone = "bonnet",       type = "bonnet", label = "Capô",          prop = "prop_car_bonnet_01" }, 
    { bone = "boot",         type = "bonnet", label = "Porta-Malas",   prop = "prop_car_bonnet_01" }, 
    { bone = "wheel_lf",     type = "tire",   label = "Pneu Diant. Esq", prop = "prop_rub_tyre" },
    { bone = "wheel_rf",     type = "tire",   label = "Pneu Diant. Dir", prop = "prop_rub_tyre" },
    { bone = "wheel_lr",     type = "tire",   label = "Pneu Tras. Esq",  prop = "prop_rub_tyre" },
    { bone = "wheel_rr",     type = "tire",   label = "Pneu Tras. Dir",  prop = "prop_rub_tyre" },
}

-- [[ FUNÇÃO TEXTO 3D ]]
function DrawText3D(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
        local factor = (string.len(text)) / 370
        DrawRect(_x,_y+0.0125, 0.015+ factor, 0.03, 41, 11, 41, 68)
    end
end

-- [[ THREAD 1: MONITORAMENTO (Check de Vagas) ]]
Citizen.CreateThread(function()
    while true do
        local idle = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        if not isWorking then
            -- Varre a nova tabela de Locations (que tem .car e .delivery)
            for _, spot in pairs(Config.Locations) do
                local dist = #(coords - spot.car)
                if dist < 10.0 then
                    idle = 5
                    DrawMarker(27, spot.car.x, spot.car.y, spot.car.z - 0.95, 0, 0, 0, 0, 0, 0, 3.0, 3.0, 1.0, 255, 0, 0, 100, 0, 0, 0, 1)

                    if dist < 3.0 and IsPedInAnyVehicle(ped, false) then
                        DrawText3D(spot.car.x, spot.car.y, spot.car.z, Config.Lang.start)
                        if IsControlJustPressed(0, 38) and not isBusy then
                            isBusy = true
                            local veh = GetVehiclePedIsIn(ped, false)
                            local hash = GetEntityModel(veh)
                            local name = GetDisplayNameFromVehicleModel(hash):lower()
                            local plate = GetVehicleNumberPlateText(veh)
                            
                            TriggerServerEvent("simple_desmanche:checkVehicle", plate, name, hash)
                            
                            SetTimeout(2000, function() isBusy = false end)
                        end
                    end
                end
            end
        end
        Citizen.Wait(idle)
    end
end)

-- [[ EVENTO: INICIAR JOB ]]
RegisterNetEvent("simple_desmanche:startJob")
AddEventHandler("simple_desmanche:startJob", function()
    local ped = PlayerPedId()
    currentVehicle = GetVehiclePedIsIn(ped, false)
    targetVehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
    local vehCoords = GetEntityCoords(currentVehicle)

    -- DESCUBRA QUAL PILHA DE SUCATA USAR
    -- O script procura qual vaga da config está mais perto do carro atual
    local closestDistance = 100.0
    currentDeliverySpot = nil

    for _, spot in pairs(Config.Locations) do
        local dist = #(vehCoords - spot.car)
        if dist < closestDistance then
            closestDistance = dist
            currentDeliverySpot = spot.delivery -- Define a pilha correta
        end
    end

    -- Se por algum milagre não achar (bug), pega a primeira
    if not currentDeliverySpot then currentDeliverySpot = Config.Locations[1].delivery end
    
    FreezeEntityPosition(currentVehicle, true)
    SetVehicleDoorsLocked(currentVehicle, 2)
    TaskLeaveVehicle(ped, currentVehicle, 0)
    
    isWorking = true
    isBusy = false
    partsDelivered = 0
    
    for i=0, 7 do SetVehicleDoorOpen(currentVehicle, i, false, false) end
    TriggerEvent("Notify", "sucesso", "Desmonte iniciado! Leve as peças para a pilha indicada.")
end)

-- [[ THREAD 2: LÓGICA DO TRABALHO ]]
Citizen.CreateThread(function()
    while true do
        local idle = 1000
        
        if isWorking and currentVehicle and DoesEntityExist(currentVehicle) and currentDeliverySpot then
            idle = 0
            local ped = PlayerPedId()
            local pedCoords = GetEntityCoords(ped)
            
            -- Desenha o Marker na pilha correta (currentDeliverySpot)
            DrawMarker(20, currentDeliverySpot.x, currentDeliverySpot.y, currentDeliverySpot.z, 0,0,0,0,0,0, 1.0,1.0,1.0, 0,255,0,100, 1,0,0,1)

            if isCarrying then
                -- CARREGANDO PEÇA
                DisableControlAction(0, 21, true) 
                DisableControlAction(0, 22, true)
                DisableControlAction(0, 24, true)
                
                local distEntrega = #(pedCoords - currentDeliverySpot)
                
                if distEntrega < 2.0 then
                    DrawText3D(currentDeliverySpot.x, currentDeliverySpot.y, currentDeliverySpot.z + 0.5, Config.Lang.drop_part)
                    
                    if IsControlJustPressed(0, 38) and not isBusy then
                        isBusy = true
                        RequestAnimDict("anim@heists@narcotics@trash")
                        while not HasAnimDictLoaded("anim@heists@narcotics@trash") do Citizen.Wait(10) end
                        TaskPlayAnim(ped, "anim@heists@narcotics@trash", "drop_front", 8.0, 8.0, -1, 0, 0, false, false, false)
                        
                        Citizen.Wait(1200)
                        
                        if DoesEntityExist(propObject) then DeleteEntity(propObject) end
                        propObject = nil
                        isCarrying = false
                        ClearPedTasks(ped)
                        
                        partsDelivered = partsDelivered + 1
                        TriggerEvent("Notify", "importante", "Peças: "..partsDelivered.."/"..Config.PartsRequired)

                        if partsDelivered >= Config.PartsRequired then
                            FinishJob()
                        end
                        isBusy = false
                    end
                else
                    DrawText3D(pedCoords.x, pedCoords.y, pedCoords.z, Config.Lang.deliver_part)
                end

            else
                -- BUSCANDO PEÇA NO CARRO
                local closestBone = nil
                local minDistance = 1.8 

                for _, part in pairs(vehicleParts) do
                    local isGone = false
                    if (part.type == "door" or part.type == "bonnet") and IsVehicleDoorDamaged(currentVehicle, GetVehicleDoorIndex(part.bone)) then isGone = true end
                    if part.type == "tire" and IsVehicleTyreBurst(currentVehicle, part.index, false) then isGone = true end

                    if not isGone then
                        local boneIndex = GetEntityBoneIndexByName(currentVehicle, part.bone)
                        if boneIndex ~= -1 then
                            local boneCoords = GetWorldPositionOfEntityBone(currentVehicle, boneIndex)
                            local dist = #(pedCoords - boneCoords)
                            local detectDist = (part.type == "tire") and 1.6 or 1.2
                            
                            if dist < detectDist and dist < minDistance then
                                minDistance = dist
                                closestBone = { coords = boneCoords, data = part }
                            end
                        end
                    end
                end

                if closestBone then
                    DrawText3D(closestBone.coords.x, closestBone.coords.y, closestBone.coords.z, Config.Lang.remove_part)
                    if IsControlJustPressed(0, 38) and not isBusy then
                        RemovePartAnimation(closestBone.data)
                    end
                end
            end
        end
        Citizen.Wait(idle)
    end
end)

-- [[ AUXILIARES E ANIMAÇÕES ]]
function RemovePartAnimation(partData)
    isBusy = true
    local ped = PlayerPedId()
    
    if partData.type == "tire" then
        TaskStartScenarioInPlace(ped, "CODE_HUMAN_MEDIC_TEND_TO_DEAD", 0, true)
    else
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_WELDING", 0, true)
    end
    
    FreezeEntityPosition(ped, true)
    TriggerEvent("progress", 4000, "Removendo "..partData.label.."...") 
    Citizen.Wait(4000)
    
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)

    if partData.type == "tire" then
        SetVehicleTyreBurst(currentVehicle, partData.index, true, 1000.0)
    elseif partData.type == "door" or partData.type == "bonnet" then
        SetVehicleDoorBroken(currentVehicle, GetVehicleDoorIndex(partData.bone), true) 
    end

    local modelHash = GetHashKey(partData.prop)
    if not IsModelInCdimage(modelHash) then modelHash = GetHashKey("prop_car_door_01") end

    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do Citizen.Wait(10) end
    
    local coords = GetEntityCoords(ped)
    propObject = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, true)
    
    if partData.type == "tire" then
        AttachEntityToEntity(propObject, ped, GetPedBoneIndex(ped, 60309), 0.20, 0.30, 0.05, 0.0, 0.0, 180.0, true, true, false, true, 1, true)
    else
        AttachEntityToEntity(propObject, ped, GetPedBoneIndex(ped, 60309), 0.025, 0.08, 0.255, -145.0, 290.0, 0.0, true, true, false, true, 1, true)
    end
    
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do Citizen.Wait(10) end
    TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 50, 0, false, false, false)
    
    isCarrying = true
    isBusy = false
end

function GetVehicleDoorIndex(boneName)
    if boneName == "door_dside_f" then return 0 end
    if boneName == "door_pside_f" then return 1 end
    if boneName == "door_dside_r" then return 2 end
    if boneName == "door_pside_r" then return 3 end
    if boneName == "bonnet" then return 4 end
    if boneName == "boot" then return 5 end
    return 0
end

function FinishJob()
    isWorking = false
    isBusy = false
    TriggerServerEvent("simple_desmanche:success", targetVehicleNetId)
    if propObject and DoesEntityExist(propObject) then DeleteEntity(propObject) end
    propObject = nil
    currentVehicle = nil
    targetVehicleNetId = 0
end

-- Monitoramento de distância (Abortar)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2000)
        if isWorking and currentVehicle and DoesEntityExist(currentVehicle) then
            local ped = PlayerPedId()
            local dist = #(GetEntityCoords(ped) - GetEntityCoords(currentVehicle))
            if dist > 40.0 then
                isWorking = false
                isCarrying = false
                isBusy = false
                if propObject and DoesEntityExist(propObject) then DeleteEntity(propObject) end
                propObject = nil
                FreezeEntityPosition(currentVehicle, false)
                TriggerEvent("Notify", "negado", "Desmanche cancelado (longe demais).")
                currentVehicle = nil
            end
        end
    end
end)