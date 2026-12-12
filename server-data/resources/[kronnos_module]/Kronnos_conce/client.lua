--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_conce: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local isNuiOpen = false
local testDriveVehicle = nil
local testDriveActive = false

-- CreateThread(function()
--     local blip = AddBlipForCoord(Config.DealershipLocation.x, Config.DealershipLocation.y, Config.DealershipLocation.z)
--     SetBlipSprite(blip, 326) 
--     SetBlipColour(blip, 1)   
--     SetBlipScale(blip, 0.8)  
--     SetBlipAsShortRange(blip, true)
--     BeginTextCommandSetBlipName("STRING")
--     AddTextComponentString("Kronnos Motors")
--     EndTextCommandSetBlipName(blip)
-- end)

CreateThread(function()
    while true do
        local sleep = 1000 
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local dist = #(coords - Config.DealershipLocation)

        if dist < Config.DrawDistance and not testDriveActive then
            sleep = 0
            DrawMarker(27, Config.DealershipLocation.x, Config.DealershipLocation.y, Config.DealershipLocation.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, 192, 24, 24, 150, false, false, 2, false, nil, nil, false)

            if dist < 1.5 then
                DrawText3Ds(Config.DealershipLocation.x, Config.DealershipLocation.y, Config.DealershipLocation.z, "~r~E~w~ - ACESSAR CATÁLOGO")
                if IsControlJustPressed(0, 38) and not isNuiOpen then
                    TriggerServerEvent("kronnos_dealership:requestOpen")
                end
            end
        end
        Wait(sleep)
    end
end)

-- ==========================================
-- LÓGICA DE TEST DRIVE CLIENT-SIDE
-- ==========================================
local function EndTestDrive()
    testDriveActive = false
    local ped = PlayerPedId()
    
    -- Deleta o veículo fisicamente
    if testDriveVehicle and DoesEntityExist(testDriveVehicle) then
        SetEntityAsMissionEntity(testDriveVehicle, true, true)
        DeleteVehicle(testDriveVehicle)
    end
    
    testDriveVehicle = nil
    
    -- Teleporta de volta para a concessionária
    SetEntityCoords(ped, Config.TestDrive.ReturnPos.x, Config.TestDrive.ReturnPos.y, Config.TestDrive.ReturnPos.z)
    
    -- Avisa o servidor para devolver ao Routing Bucket normal (0)
    TriggerServerEvent("kronnos_dealership:endTestDriveServer")
end

RegisterNetEvent("kronnos_dealership:startTestDriveClient")
AddEventHandler("kronnos_dealership:startTestDriveClient", function(modelName)
    local hash = GetHashKey(modelName)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(10) end

    local ped = PlayerPedId()
    local spawn = Config.TestDrive.Spawn
    
    -- Cria o veículo
    testDriveVehicle = CreateVehicle(hash, spawn.x, spawn.y, spawn.z, spawn.w, false, false)
    SetPedIntoVehicle(ped, testDriveVehicle, -1)
    SetVehicleEngineOn(testDriveVehicle, true, true, false)
    SetModelAsNoLongerNeeded(hash)

    testDriveActive = true
    local timeLeft = Config.TestDrive.Duration

    -- Thread Dedicada e Temporária para o HUD e Regras do Test Drive
    CreateThread(function()
        while testDriveActive do
            Wait(0) -- O loop precisa ser 0 para desenhar na tela suavemente
            
            -- UI Minimalista Nativa (Premium)
            SetTextFont(4)
            SetTextScale(0.5, 0.5)
            SetTextColour(255, 255, 255, 255)
            SetTextDropShadow(0, 0, 0, 0, 255)
            SetTextOutline()
            SetTextEntry("STRING")
            AddTextComponentString("~w~TEST DRIVE: ~r~" .. timeLeft .. "s~w~ restantes.\nSaia do veículo para cancelar.")
            DrawText(0.40, 0.90)

            -- Regra de Quebra: Se o jogador sair do carro, o teste acaba na hora
            if GetPedInVehicleSeat(testDriveVehicle, -1) ~= ped then
                EndTestDrive()
                break
            end
        end
    end)

    -- Thread para o Cronômetro
    CreateThread(function()
        while testDriveActive and timeLeft > 0 do
            Wait(1000)
            timeLeft = timeLeft - 1
        end
        if testDriveActive and timeLeft <= 0 then
            EndTestDrive()
        end
    end)
end)

-- ==========================================
-- EVENTOS NUI
-- ==========================================
RegisterNetEvent("kronnos_dealership:openUI")
AddEventHandler("kronnos_dealership:openUI", function(realBalance)
    isNuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", vehicles = Config.Vehicles, wallet = realBalance })
end)

RegisterNUICallback("close", function(data, cb)
    isNuiOpen = false
    SetNuiFocus(false, false)
    cb("ok")
end)

RegisterNUICallback("buyVehicle", function(data, cb)
    if data.model then TriggerServerEvent("kronnos_dealership:buyVehicle", data.model) end
    cb("ok")
end)

RegisterNUICallback("testDrive", function(data, cb)
    if data.model then TriggerServerEvent("kronnos_dealership:requestTestDrive", data.model) end
    cb("ok")
end)

function DrawText3Ds(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
