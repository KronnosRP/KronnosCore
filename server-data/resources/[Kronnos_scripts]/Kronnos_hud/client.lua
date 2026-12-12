--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_hud: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local hunger = 0
local thirst = 0
local showHud = true
local seatbelt = false
local wasInCar = false
local lastVehicle = 0
local speedBuffer = {}
local velBuffer = {}

-- Estamina
local myStamina = 100.0
local isTired = false
local energyActive = false

-- Dados do servidor / voz
local user_id = 0
local diamonds = 0
local voip = "NORMAL"
local radioFreq = 0
local talking = false
local radioTalking = false

local voiceModes = {
    [1] = "SUSSURRO",
    [2] = "NORMAL",
    [3] = "GRITANDO",
    [4] = "GRITANDO"
}

local function setVoiceMode(mode)
    local numberMode = tonumber(mode)

    if numberMode then
        voip = voiceModes[numberMode] or "NORMAL"
        return
    end

    if type(mode) == "string" and mode ~= "" then
        voip = string.upper(mode)
    else
        voip = "NORMAL"
    end
end

local function setRadioChannel(channel)
    local numberChannel = tonumber(channel) or 0
    if numberChannel < 0 then numberChannel = 0 end
    radioFreq = numberChannel
end

RegisterNetEvent("hud:updateStatus")
AddEventHandler("hud:updateStatus", function(h, t, id, diam)
    hunger = tonumber(h) or 0
    thirst = tonumber(t) or 0
    user_id = tonumber(id) or 0
    diamonds = tonumber(diam) or 0
end)

RegisterNetEvent("pma-voice:setTalkingMode")
AddEventHandler("pma-voice:setTalkingMode", setVoiceMode)

RegisterNetEvent("pma-voice:radioActive")
AddEventHandler("pma-voice:radioActive", function(active)
    radioTalking = active == true
end)

RegisterNetEvent("pma-voice:radioChannel")
AddEventHandler("pma-voice:radioChannel", setRadioChannel)

RegisterNetEvent("hud:setVoiceMode")
AddEventHandler("hud:setVoiceMode", setVoiceMode)

RegisterNetEvent("hud:setRadioChannel")
AddEventHandler("hud:setRadioChannel", setRadioChannel)

RegisterNetEvent("hud:setEnergy")
AddEventHandler("hud:setEnergy", function(seconds)
    energyActive = true
    TriggerEvent("Notify", "sucesso", "Energético consumido. Fôlego restaurado.", 5000)
    StartScreenEffect("FocusIn", 0, false)
    Wait(1000)
    StopScreenEffect("FocusIn")
    SetTimeout((tonumber(seconds) or 0) * 1000, function() energyActive = false end)
end)

CreateThread(function()
    while true do
        talking = NetworkIsPlayerTalking(PlayerId())

        local state = LocalPlayer and LocalPlayer.state
        if state then
            local proximity = state.proximity
            if type(proximity) == "table" then
                setVoiceMode(proximity.mode or proximity.index)
            elseif proximity ~= nil then
                setVoiceMode(proximity)
            end

            if state.radioChannel ~= nil then
                setRadioChannel(state.radioChannel)
            elseif state.radio ~= nil then
                setRadioChannel(state.radio)
            end
        end

        Wait(300)
    end
end)

-- THREAD 1: BLOQUEIO DE MOVIMENTO (CORREÇÃO DO BUG DA ESTAMINA)
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if isTired then
            Wait(0)
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            SetPedMaxMoveBlendRatio(ped, 1.0)
        else
            Wait(250)
            SetPedMaxMoveBlendRatio(ped, 3.0)
        end
    end
end)

-- Controle do cinto por frame para não perder o clique da tecla G.
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            local vehicleClass = GetVehicleClass(vehicle)
            local isBike = vehicleClass == 8 or vehicleClass == 13

            if not isBike and IsControlJustReleased(0, 47) then
                seatbelt = not seatbelt
                if seatbelt then
                    TriggerEvent("Notify", "sucesso", "Cinto afivelado.")
                else
                    TriggerEvent("Notify", "aviso", "Cinto solto.")
                end
            end

            Wait(0)
        else
            Wait(250)
        end
    end
end)

-- THREAD PRINCIPAL: GERENCIA TUDO E ENVIA UM ÚNICO NUI MESSAGE PARA EVITAR PISCADO
CreateThread(function()
    local serverTick = 0
    local hudHidden = false
    while true do
        local sleep = 100
        local ped = PlayerPedId()

        if showHud and not IsPauseMenuActive() then
            hudHidden = false
            serverTick = serverTick + 1
            if serverTick >= 20 then
                TriggerServerEvent("hud:requestData")
                serverTick = 0
            end

            -- Lógica da Estamina
            if energyActive then
                myStamina = 100.0
                isTired = false
                RestorePlayerStamina(PlayerId(), 1.0)
            else
                if IsPedSprinting(ped) or IsPedRunning(ped) then
                    myStamina = math.max(0.0, myStamina - 1.0)
                else
                    myStamina = math.min(100.0, myStamina + 1.2)
                end
                if IsPedJumping(ped) then myStamina = math.max(0.0, myStamina - 10.0) end
            end

            if myStamina <= 0.0 and not isTired then
                isTired = true
                TriggerEvent("Notify", "negado", "Você está exausto!", 4000)
            elseif myStamina > 30.0 and isTired then
                isTired = false
            end

            local currentHealth = GetEntityHealth(ped)
            local maxHealth = GetEntityMaxHealth(ped)
            local hp = (currentHealth > 100 and maxHealth > 100) and ((currentHealth - 100) / (maxHealth - 100)) * 100 or 0
            local armor = GetPedArmour(ped)

            local coords = GetEntityCoords(ped)
            local streetName = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))

            local hour = GetClockHours()
            local minute = GetClockMinutes()
            if hour <= 9 then hour = "0"..hour end
            if minute <= 9 then minute = "0"..minute end

            -- LÓGICA DE VEÍCULO INTEGRADA
            local isInVeh = IsPedInAnyVehicle(ped, false)
            local speed = 0
            local fuel = 0
            local farol = 0
            local gear = "N"
            local rpm = 0
            local engine = 0
            local engineRunning = false
            local isBike = false

            if isInVeh then
                sleep = 100
                local vehicle = GetVehiclePedIsIn(ped, false)
                isBike = (GetVehicleClass(vehicle) == 8 or GetVehicleClass(vehicle) == 13)

                if vehicle ~= lastVehicle then
                    seatbelt = false
                    speedBuffer, velBuffer = {}, {}
                    lastVehicle = vehicle
                end

                if isBike then
                    seatbelt = false
                end

                speed = (tonumber(GetEntitySpeed(vehicle)) or 0) * 3.6
                fuel = tonumber(GetVehicleFuelLevel(vehicle)) or 0
                engine = math.floor(math.max(0.0, math.min(100.0, (tonumber(GetVehicleEngineHealth(vehicle)) or 0) / 10.0)))

                local telemetryOk, telemetryError = pcall(function()
                    engineRunning = GetIsVehicleEngineRunning(vehicle) == true
                    rpm = math.floor(math.max(0.0, math.min(1.0, tonumber(GetVehicleCurrentRpm(vehicle)) or 0)) * 100)

                    local currentGear = tonumber(GetVehicleCurrentGear(vehicle)) or 0
                    local localVelocity = GetEntitySpeedVector(vehicle, true)
                    if localVelocity and localVelocity.y < -0.5 then
                        gear = "R"
                    elseif currentGear <= 0 or speed < 1.0 then
                        gear = "N"
                    else
                        gear = tostring(currentGear)
                    end
                end)

                if not telemetryOk then
                    rpm = 0
                    gear = speed < 1.0 and "N" or "-"
                    print("[Kronnos_hud] Falha na telemetria do veículo: "..tostring(telemetryError))
                end

                -- Ejeção por colisão/desaceleração brusca.
                speedBuffer[2] = speedBuffer[1]
                speedBuffer[1] = speed
                if speedBuffer[2] and velBuffer[2] then
                    local speedDrop = speedBuffer[2] - speedBuffer[1]
                    local collided = HasEntityCollidedWithAnything(vehicle)
                    local shouldEjectCar = collided and not isBike and not seatbelt and speedBuffer[2] > 30.0 and speedDrop > 15.0
                    local shouldEjectBike = collided and isBike and speedBuffer[2] > 50.0 and speedDrop > 15.0

                    if shouldEjectCar or shouldEjectBike then
                        local co = GetEntityCoords(ped)
                        local fw = GetEntityForwardVector(ped)
                        SetEntityCoords(ped, co.x + fw.x, co.y + fw.y, co.z - 0.47, true, true, true)
                        SetEntityVelocity(ped, velBuffer[2].x, velBuffer[2].y, velBuffer[2].z)
                        SetPedToRagdoll(ped, 1500, 1500, 0, false, false, false)
                    end
                end
                velBuffer[2] = velBuffer[1]
                velBuffer[1] = GetEntityVelocity(vehicle)

                if isBike then
                    -- Em motos/bicicletas não existe cinto e a queda só é liberada acima de 50 km/h.
                    SetPedConfigFlag(ped, 32, true)
                    SetPedCanBeKnockedOffVehicle(ped, speed > 50.0 and 0 or 1)
                else
                    SetPedConfigFlag(ped, 32, not seatbelt)
                    SetPedCanBeKnockedOffVehicle(ped, seatbelt and 1 or 0)
                end

                local _, lightsOn, highbeams = GetVehicleLightsState(vehicle)
                if highbeams == 1 then farol = 2 elseif lightsOn == 1 then farol = 1 end
                wasInCar = true
            else
                if wasInCar then
                    seatbelt = false
                    speedBuffer, velBuffer = {}, {}
                    lastVehicle = 0
                    wasInCar = false
                end
            end

            -- ENVIO ÚNICO PARA A NUI
            SendNUIMessage({
                type = "updateStatus",
                display = true,
                heal = math.max(0, math.ceil(hp)),
                armor = math.max(0, math.ceil(armor)),
                hunger = math.max(0, math.ceil(hunger)),
                thirst = math.max(0, math.ceil(thirst)),
                stamina = math.ceil(myStamina),
                rua = streetName,
                hora = hour,
                minuto = minute,
                passaporte = user_id,
                diamante = diamonds,
                voip = voip,
                frequencia = radioFreq,
                falando = talking,
                radioFalando = radioTalking,
                incar = isInVeh,
                speed = math.ceil(speed),
                gas = math.ceil(fuel),
                farol = farol,
                cinto = seatbelt,
                moto = isBike,
                marcha = gear,
                rpm = rpm,
                motor = engine,
                motorLigado = engineRunning
            })
        else
            if not hudHidden then
                SendNUIMessage({ display = false })
                hudHidden = true
            end
            sleep = 1000
        end
        Wait(sleep)
    end
end)

CreateThread(function()
    SetRadarBigmapEnabled(false, false)
    while true do
        DisplayRadar(IsPedInAnyVehicle(PlayerPedId(), false))
        Wait(1000)
    end
end)

RegisterCommand("hud", function() showHud = not showHud end)
