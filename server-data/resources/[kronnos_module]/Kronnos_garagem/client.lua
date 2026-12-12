--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_garagem: client.lua.

==========================================================
]]
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local isNuiOpen = false
local currentGarage = nil
local uiIsReady = false
local isPlacing = false
local previewEntity = 0
local DynamicGarages = {}
local GarageEntries = {}
local ActiveBlips = {}

local HiddenBlipTypes = {
    rota = true,
    tor = true,
    coe = true
}

local function shouldCreateGarageBlip(data)
    local garageType = tostring(data.type or ""):lower()
    local garageName = tostring(data.name or ""):lower()

    return not (HiddenBlipTypes[garageType] or garageName:find("rota", 1, true) or garageName:find("tor", 1, true) or garageName:find("coe", 1, true))
end

RegisterNUICallback("uiReady", function(data, cb) uiIsReady = true cb("ok") end)

RegisterNetEvent("kronnos_garage:syncGarages", function(garages)
    DynamicGarages = garages
    GarageEntries = {}
    for _, blip in pairs(ActiveBlips) do RemoveBlip(blip) end
    ActiveBlips = {}
    for name, data in pairs(DynamicGarages) do
        if data.blipCoords then
            GarageEntries[#GarageEntries + 1] = {
                id = name,
                data = data,
                coords = vec3(data.blipCoords.x, data.blipCoords.y, data.blipCoords.z)
            }
        end

        if shouldCreateGarageBlip(data) then
            local blip = AddBlipForCoord(data.blipCoords.x, data.blipCoords.y, data.blipCoords.z)
            SetBlipSprite(blip, data.sprite or 357)
            SetBlipColour(blip, data.color or 3)
            SetBlipScale(blip, 0.7)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(data.name or "Garagem")
            EndTextCommandSetBlipName(blip)
            table.insert(ActiveBlips, blip)
        end
    end
end)

CreateThread(function() Wait(1500) TriggerServerEvent("kronnos_garage:requestInitialSync") end)

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for _, entry in ipairs(GarageEntries) do
            local id = entry.id
            local data = entry.data
            local gCoords = entry.coords
            if #(coords - gCoords) < 5.0 then
                sleep = 0
                DrawMarker(27, gCoords.x, gCoords.y, gCoords.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 255, 100, false, false, 2, false, nil, nil, false)
                if #(coords - gCoords) < 1.5 then
                    DrawText3D(gCoords.x, gCoords.y, gCoords.z + 0.35, "~w~Pressione ~g~E~w~ para acessar")
                    if IsControlJustPressed(0, 38) and not isNuiOpen and uiIsReady then
                        TriggerServerEvent("kronnos_garage:requestOpen", id)
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

RegisterNetEvent("kronnos_garage:openAuthorized", function(garageId, garageName, filteredVehicles)
    currentGarage = garageId
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", garageName = garageName, garageId = garageId, vehicles = filteredVehicles })
    isNuiOpen = true
end)

RegisterNetEvent("kronnos_garage:refreshUI", function()
    if isNuiOpen and currentGarage then TriggerServerEvent("kronnos_garage:requestOpen", currentGarage) end
end)

RegisterNetEvent("kronnos_garage:openAdminForm", function()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openAdmin", garages = DynamicGarages })
    isNuiOpen = true
end)

-- ==========================================
-- SMART SPAWN (MULTI-VAGAS FALLBACK)
-- ==========================================
local function GetSafeSpawnCoords(garageId)
    local data = DynamicGarages[garageId]
    if not data then return nil end

    local spawnPoints = data.spawnCoords
    if spawnPoints.x then
        spawnPoints = { spawnPoints }
    end

    for _, spawnPoint in ipairs(spawnPoints) do
        if not IsAnyVehicleNearPoint(spawnPoint.x, spawnPoint.y, spawnPoint.z, 2.5) then
            return spawnPoint
        end
    end

    return nil
end

RegisterNUICallback("spawnVehicle", function(data, cb) 
    local safeCoords = GetSafeSpawnCoords(data.garage)
    if not safeCoords then
        TriggerEvent("Notify", "negado", "A vaga de spawn e os arredores estão bloqueados! Limpe a área.")
    else
        TriggerServerEvent("kronnos_garage:requestSpawn", data.model, data.garage, safeCoords) 
    end
    cb("ok") 
end)

RegisterNUICallback("payFee", function(data, cb)
    TriggerServerEvent("kronnos_garage:payFee", data.model, data.type)
    cb("ok")
end)

-- ==========================================
-- ENGINE DE PROPERTIES (PERSISTÊNCIA TOTAL)
-- ==========================================
local function GetVehicleProperties(vehicle)
    if DoesEntityExist(vehicle) then
        local colorPrimary, colorSecondary = GetVehicleColours(vehicle)
        local pearlescentColor, wheelColor = GetVehicleExtraColours(vehicle)
        
        return {
            model = GetEntityModel(vehicle),
            plate = GetVehicleNumberPlateText(vehicle),
            plateIndex = GetVehicleNumberPlateTextIndex(vehicle),
            health = GetEntityHealth(vehicle),
            dirtLevel = GetVehicleDirtLevel(vehicle),
            color1 = colorPrimary,
            color2 = colorSecondary,
            pearlescentColor = pearlescentColor,
            wheelColor = wheelColor,
            wheels = GetVehicleWheelType(vehicle),
            windowTint = GetVehicleWindowTint(vehicle),
            neonEnabled = {
                IsVehicleNeonLightEnabled(vehicle, 0),
                IsVehicleNeonLightEnabled(vehicle, 1),
                IsVehicleNeonLightEnabled(vehicle, 2),
                IsVehicleNeonLightEnabled(vehicle, 3)
            },
            neonColor = table.pack(GetVehicleNeonLightsColour(vehicle)),
            tyreSmokeColor = table.pack(GetVehicleTyreSmokeColor(vehicle)),
            modSpoilers = GetVehicleMod(vehicle, 0),
            modFrontBumper = GetVehicleMod(vehicle, 1),
            modRearBumper = GetVehicleMod(vehicle, 2),
            modSideSkirt = GetVehicleMod(vehicle, 3),
            modExhaust = GetVehicleMod(vehicle, 4),
            modEngine = GetVehicleMod(vehicle, 11),
            modBrakes = GetVehicleMod(vehicle, 12),
            modTransmission = GetVehicleMod(vehicle, 13),
            modHorns = GetVehicleMod(vehicle, 14),
            modSuspension = GetVehicleMod(vehicle, 15),
            modArmor = GetVehicleMod(vehicle, 16),
            modTurbo = IsToggleModOn(vehicle, 18),
            modXenon = IsToggleModOn(vehicle, 22)
        }
    end
    return nil
end

local function SetVehicleProperties(vehicle, props)
    if DoesEntityExist(vehicle) and props then
        SetVehicleModKit(vehicle, 0)
        
        if props.plateIndex then SetVehicleNumberPlateTextIndex(vehicle, props.plateIndex) end
        if props.dirtLevel then SetVehicleDirtLevel(vehicle, props.dirtLevel) end
        if props.color1 then SetVehicleColours(vehicle, props.color1, props.color2 or props.color1) end
        if props.pearlescentColor then SetVehicleExtraColours(vehicle, props.pearlescentColor, props.wheelColor) end
        if props.wheels then SetVehicleWheelType(vehicle, props.wheels) end
        if props.windowTint then SetVehicleWindowTint(vehicle, props.windowTint) end

        if props.neonEnabled then
            SetVehicleNeonLightEnabled(vehicle, 0, props.neonEnabled[1])
            SetVehicleNeonLightEnabled(vehicle, 1, props.neonEnabled[2])
            SetVehicleNeonLightEnabled(vehicle, 2, props.neonEnabled[3])
            SetVehicleNeonLightEnabled(vehicle, 3, props.neonEnabled[4])
        end

        if props.neonColor then SetVehicleNeonLightsColour(vehicle, props.neonColor[1], props.neonColor[2], props.neonColor[3]) end
        if props.tyreSmokeColor then SetVehicleTyreSmokeColor(vehicle, props.tyreSmokeColor[1], props.tyreSmokeColor[2], props.tyreSmokeColor[3]) end

        if props.modEngine then SetVehicleMod(vehicle, 11, props.modEngine, false) end
        if props.modBrakes then SetVehicleMod(vehicle, 12, props.modBrakes, false) end
        if props.modTransmission then SetVehicleMod(vehicle, 13, props.modTransmission, false) end
        if props.modSuspension then SetVehicleMod(vehicle, 15, props.modSuspension, false) end
        if props.modArmor then SetVehicleMod(vehicle, 16, props.modArmor, false) end
        if props.modTurbo then ToggleVehicleMod(vehicle, 18, props.modTurbo) end
        if props.modXenon then ToggleVehicleMod(vehicle, 22, props.modXenon) end
        
        for i = 0, 4 do
            local key = ({[0]="modSpoilers", [1]="modFrontBumper", [2]="modRearBumper", [3]="modSideSkirt", [4]="modExhaust"})[i]
            if props[key] then SetVehicleMod(vehicle, i, props[key], false) end
        end
    end
end

local function GetGarageVehicleProperties(vehicle)
    if GetResourceState("Kronnos_tuning") == "started" then
        local ok, props = pcall(function()
            return exports["Kronnos_tuning"]:GetVehicleProperties(vehicle)
        end)
        if ok and props then return props end
    end

    return GetVehicleProperties(vehicle)
end

local function ApplyGarageVehicleProperties(vehicle, props)
    if GetResourceState("Kronnos_tuning") == "started" then
        local ok = pcall(function()
            exports["Kronnos_tuning"]:ApplyVehicleTuning(vehicle, props)
        end)
        if ok then return end
    end

    SetVehicleProperties(vehicle, props)
end

RegisterNUICallback("storeVehicle", function(data, cb)
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then veh = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71) end

    if veh ~= 0 then
        local netId = NetworkGetNetworkIdFromEntity(veh)
        local fuel = GetVehicleFuelLevel(veh)
        if Config.Modules.FuelSystem and GetResourceState("Kronnos_fuel") == "started" then
            fuel = exports["Kronnos_fuel"]:GetFuel(veh)
        end

        local healthData = {
            engine = GetVehicleEngineHealth(veh),
            body = GetVehicleBodyHealth(veh),
            fuel = tonumber(fuel) or 100.0
        }
        
        local props = GetGarageVehicleProperties(veh)
        local propsJson = props and json.encode(props) or nil
        
        TriggerServerEvent("kronnos_garage:storeVehicle", netId, data.model, healthData, propsJson)
    else 
        TriggerEvent("Notify", "negado", "Nenhum veículo próximo.") 
    end
    cb("ok")
end)

RegisterNetEvent("kronnos_garage:spawnSuccess", function(netId, modelName, propsJson)
    local timer = GetGameTimer() + 4000
    while not NetworkDoesEntityExistWithNetworkId(netId) do Wait(50) if GetGameTimer() > timer then break end end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        NetworkRequestControlOfEntity(entity)
        SetVehicleOnGroundProperly(entity)
        
        if propsJson and propsJson ~= "" then
            local props = json.decode(propsJson)
            ApplyGarageVehicleProperties(entity, props)
        end

        SetPedIntoVehicle(PlayerPedId(), entity, -1)
        TriggerEvent("Notify", "sucesso", "Veículo liberado da garagem.")
    else TriggerEvent("Notify", "negado", "Erro na transição física da rede.") end
end)

-- ==========================================
-- ADMIN UI & RAYCASTING
-- ==========================================
RegisterNUICallback("createGarageAdmin", function(data, cb) TriggerServerEvent("kronnos_garage:saveNewGarage", data) cb("ok") end)
RegisterNUICallback("deleteGarageAdmin", function(data, cb) TriggerServerEvent("kronnos_garage:deleteGarage", data.id) cb("ok") end)
RegisterNUICallback("close", function(data, cb) isNuiOpen = false SetNuiFocus(false, false) cb("ok") end)

local function CleanupPreview() if previewEntity ~= 0 and DoesEntityExist(previewEntity) then DeleteEntity(previewEntity) previewEntity = 0 end end
local function RotationToDirection(rotation) local adjustedRotation = { x = (math.pi / 180) * rotation.x, y = (math.pi / 180) * rotation.y, z = (math.pi / 180) * rotation.z } return { x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), z = math.sin(adjustedRotation.x) } end
local function RayCastGamePlayCamera(distance) local cameraRotation = GetGameplayCamRot() local cameraCoord = GetGameplayCamCoord() local direction = RotationToDirection(cameraRotation) local destination = { x = cameraCoord.x + direction.x * distance, y = cameraCoord.y + direction.y * distance, z = cameraCoord.z + direction.z * distance } local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0)) return b, c end

RegisterNUICallback("startPlacement", function(data, cb)
    local type = data.type
    isPlacing = true
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "hide" })

    local heading = 0.0
    if type == "spawn" then
        local modelHash = GetHashKey("adder")
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(10) end
        previewEntity = CreateVehicle(modelHash, 0.0, 0.0, 0.0, 0.0, false, false)
        SetEntityCollision(previewEntity, false, false)
        SetEntityAlpha(previewEntity, 150, false)
        SetVehicleColours(previewEntity, 111, 111) 
    end

    CreateThread(function()
        while isPlacing do
            Wait(0)
            local hit, coords = RayCastGamePlayCamera(25.0)

            if hit then
                if type == "spawn" then
                    if IsControlPressed(0, 14) then heading = heading - 2.5 elseif IsControlPressed(0, 15) then heading = heading + 2.5 end
                    if IsControlPressed(0, 21) then heading = heading + (IsControlPressed(0, 15) and -2.0 or 2.0) end
                    SetEntityCoords(previewEntity, coords.x, coords.y, coords.z + 0.5, false, false, false, false)
                    SetEntityHeading(previewEntity, heading)
                    SetVehicleOnGroundProperly(previewEntity)
                    DrawText2D(0.5, 0.9, "Botão Esquerdo: ~g~Confirmar~w~ | Botão Direito: ~r~Cancelar~w~ | Scroll: ~y~Girar~w~ | Shift: ~b~Precisão")
                else
                    DrawMarker(2, coords.x, coords.y, coords.z + 0.3, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.4, 0.4, 0.4, 255, 255, 255, 180, false, true, 2, false, nil, nil, false)
                    DrawText2D(0.5, 0.9, "Botão Esquerdo: ~g~Definir Painel~w~ | Botão Direito: ~r~Cancelar")
                end

                if IsControlJustPressed(0, 24) then 
                    isPlacing = false
                    local finalX, finalY, finalZ = coords.x, coords.y, coords.z
                    if type == "spawn" then
                        local calcCoords = GetEntityCoords(previewEntity)
                        finalX, finalY, finalZ = calcCoords.x, calcCoords.y, calcCoords.z
                    end
                    CleanupPreview()
                    SetNuiFocus(true, true)
                    SendNUIMessage({ action = "show" })
                    SendNUIMessage({ action = "setCoords", type = type, coords = { x = finalX, y = finalY, z = finalZ, h = heading } })
                elseif IsControlJustPressed(0, 25) then 
                    isPlacing = false
                    CleanupPreview()
                    SetNuiFocus(true, true)
                    SendNUIMessage({ action = "show" })
                end
            end
        end
    end)
    cb("ok")
end)

-- ==========================================
-- SISTEMA DE TRAVAS (LOCK & SOUNDS)
-- ==========================================
if Config.Modules.LockSystem then
    RegisterCommand("vehiclelock", function()
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local veh = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
        if veh ~= 0 then TriggerServerEvent("kronnos_garage:toggleLock", NetworkGetNetworkIdFromEntity(veh)) end
    end)
    RegisterKeyMapping("vehiclelock", "Trancar/Destrancar Veículo", "keyboard", Config.Modules.LockKeybind)
end

RegisterNetEvent("kronnos_garage:playLockEffects", function(netId, isLocked)
    local veh = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(veh) then
        SetVehicleDoorsLocked(veh, isLocked and 2 or 1)
        SetVehicleLights(veh, 2) StartVehicleHorn(veh, 50, "HELDDOWN", false) Wait(200) SetVehicleLights(veh, 0) Wait(200)
        SetVehicleLights(veh, 2) StartVehicleHorn(veh, 50, "HELDDOWN", false) Wait(200) SetVehicleLights(veh, 0)
        PlaySoundFrontend(-1, "Remote_Control_Fob", "PI_Menu_Sounds", 1)
    end
end)

-- FIX: Interceptação do DV no Client
RegisterNetEvent("kronnos_garage:dv", function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then veh = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71) end
    
    if veh ~= 0 then 
        local netId = NetworkGetNetworkIdFromEntity(veh)
        if netId > 0 then
            -- Manda o Servidor atualizar o status para GUARDADO antes de apagar
            TriggerServerEvent("kronnos_garage:adminStoreVehicle", netId)
        end
        
        SetEntityAsMissionEntity(veh, true, true) 
        DeleteVehicle(veh) 
        TriggerEvent("Notify", "sucesso", "Veículo recolhido à garagem e removido do mundo.") 
    end
end)

AddEventHandler('onResourceStop', function(resourceName) if (GetCurrentResourceName() == resourceName) then CleanupPreview() end end)
function DrawText3D(x,y,z, text) local onScreen,_x,_y=World3dToScreen2d(x,y,z) SetTextScale(0.35, 0.35) SetTextFont(4) SetTextProportional(1) SetTextColour(255, 255, 255, 215) SetTextEntry("STRING") SetTextCentre(1) AddTextComponentString(text) DrawText(_x,_y) local factor = (string.len(text)) / 370 DrawRect(_x,_y+0.0125, 0.015+ factor, 0.03, 0, 0, 0, 90) end
function DrawText2D(x, y, text) SetTextFont(4) SetTextProportional(1) SetTextScale(0.45, 0.45) SetTextColour(255, 255, 255, 255) SetTextDropShadow(0, 0, 0, 0, 255) SetTextEdge(1, 0, 0, 0, 255) SetTextDropShadow() SetTextOutline() SetTextEntry("STRING") AddTextComponentString(text) DrawText(x, y) end
