--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso vrp_doorchime: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

local nearbyDoors = {}
local insideZone = false
local lastTrigger = 0

--[[ 🧮 FUNÇÕES DE MATEMÁTICA E DEBUG ]]
local function GetRotation(heading)
    local rad = math.rad(heading)
    return math.cos(rad), math.sin(rad)
end

local function IsPointInBox(point, boxCenter, boxSize, boxHeading)
    local dx = point.x - boxCenter.x
    local dy = point.y - boxCenter.y
    local cos, sin = GetRotation(-boxHeading)
    local rx = dx * cos - dy * sin
    local ry = dx * sin + dy * cos
    local halfX = boxSize.x / 2
    local halfY = boxSize.y / 2
    local halfZ = boxSize.z / 2
    local dz = math.abs(point.z - boxCenter.z)
    return (math.abs(rx) <= halfX) and (math.abs(ry) <= halfY) and (dz <= halfZ)
end

local function DrawDebugBox(center, size, heading, r, g, b)
    DrawMarker(28, center.x, center.y, center.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size.x, size.y, size.z, r, g, b, 100, false, false, 2, nil, nil, false)
end

--[[ 🔄 LOOP DE DISTÂNCIA (OTIMIZAÇÃO - Roda a cada 1s) ]]
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local nearby = {}
        for k, v in pairs(Config.Doors) do
            if #(coords - v.coords) < 30.0 then -- Raio de ativação da lógica
                table.insert(nearby, {index = k, data = v})
            end
        end
        nearbyDoors = nearby
        Wait(1000)
    end
end)

--[[ 🔄 LOOP DE ZONA (ALTA FREQUÊNCIA - Só roda se tiver porta perto) ]]
local lastState = {}
local cooldownActive = false

-- 🔁 THREAD PRINCIPAL DE DETECÇÃO
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for k, door in pairs(Config.Doors) do
            local dist = #(coords - door.coords)

            if dist <= 1.5 then
                sleep = 0

                if not lastState[k] then
                    lastState[k] = true

                    -- 🔒 VERIFICA COOLDOWN
                    if not cooldownActive then
                        cooldownActive = true
                        TriggerServerEvent("vrp_doorchime:triggerSound", k)

                        if Config.Debug then
                            --print("[DOORCHIME] Entrou na porta:", door.label)
                        end

                        -- ⏱️ THREAD DO COOLDOWN (20s)
                        CreateThread(function()
                            Wait(20000)
                            cooldownActive = false

                            if Config.Debug then
                                --print("[DOORCHIME] Cooldown finalizado")
                            end
                        end)
                    else
                        if Config.Debug then
                            --print("[DOORCHIME] Cooldown ativo, som não tocado")
                        end
                    end
                end
            else
                lastState[k] = false
            end
        end

        Wait(sleep)
    end
end)

RegisterCommand("testesound", function()
    SendNUIMessage({
        action = 'playSound',
        file = Config.SoundName,
        volume = 1.0
    })
end)
CreateThread(function()
    Wait(2000)
    --print("PORTAS CARREGADAS:", json.encode(Config.Doors))
end)


--[[ 🔊 SISTEMA DE ÁUDIO ]]
RegisterNetEvent('vrp_doorchime:playSoundAtLocation')
AddEventHandler('vrp_doorchime:playSoundAtLocation', function(soundCoords)
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    local dist = #(myCoords - soundCoords)
    local maxDist = 15.0 -- Jogadores a mais de 15m não ouvem

    if dist < maxDist then
        if Config.SoundType == 'custom_ui' then
            -- MODO CUSTOM (NUI)
            -- Simula áudio 3D: Mais perto = Volume alto (1.0), Mais longe = Volume baixo (0.0)
            local volume3D = (1.0 - (dist / maxDist)) * Config.Volume
            if volume3D < 0 then volume3D = 0 end

            SendNUIMessage({
                action = 'playSound',
                file = Config.SoundName,
                volume = volume3D
            })
            
            if Config.Debug then
                print("[CLIENT] NUI Áudio Tocado. Vol: " .. volume3D)
            end

        elseif Config.SoundType == 'native' then
            -- MODO NATIVO (GTA V)
            RequestScriptAudioBank(Config.SoundRef, false)
            Citizen.Wait(10)
            PlaySoundFromCoord(-1, Config.SoundName, soundCoords.x, soundCoords.y, soundCoords.z, Config.SoundRef, 0, 0, 0)
        end
    end
end)
