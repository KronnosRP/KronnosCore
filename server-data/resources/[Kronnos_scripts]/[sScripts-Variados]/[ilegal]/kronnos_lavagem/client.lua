--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_lavagem: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

local nuiOpen = false

-- Variáveis de Animação (Para o efeito "breathe" suave)
local angle = 0
local floatOffset = 0

-- Função para desenhar Texto 3D Premium
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local dist = #(vector3(px, py, pz) - vector3(x, y, z))
    
    local scale = (1 / dist) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = scale * fov * 0.35 -- Tamanho ajustado para ser elegante

    if onScreen then
        SetTextScale(0.0, scale)
        SetTextFont(4) -- Fonte 4 é mais moderna/compacta
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 255)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Thread Principal de Renderização
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        if not nuiOpen then
            -- Cálculos de animação (Math.sin para suavidade)
            angle = angle + 1
            if angle > 360 then angle = 0 end
            
            -- O objeto flutua suavemente para cima e para baixo
            floatOffset = math.sin(GetGameTimer() / 400) * 0.10 

            for _, loc in pairs(Config.Locais) do
                local distance = #(pCoords - vector3(loc.x, loc.y, loc.z))

                if distance <= 15.0 then -- Distância de visualização aumentada
                    sleep = 0
                    
                    -- COR DO TEMA (Azul Kronnos: 59, 130, 246)
                    local r, g, b = 266, 130, 246

                    -- 1. BASE: Anel Giratório no Chão (Type 27 alterado para girar ou Type 25)
                    -- Usando Type 23 (Disco) com rotação manual ou Type 27 estático
                    DrawMarker(25, loc.x, loc.y, loc.z - 0.98, 
                        0, 0, 0, 
                        0, 0, 0, 
                        1.5, 1.5, 0.0, -- Raio largo, altura zero
                        r, g, b, 100, 
                        0, 0, 0, 0)
                    
                    -- 2. EFEITO TECH: Anel menor girando rápido
                    DrawMarker(27, loc.x, loc.y, loc.z - 0.97, 
                        0, 0, 0, 
                        0, 0, angle, -- Rotação no eixo Z
                        1.0, 1.0, 1.0, 
                        r, g, b, 200, 
                        0, 0, 0, 0)

                    -- 3. ÍCONE FLUTUANTE: Símbolo de Dinheiro (Type 29)
                    -- Ele flutua acima da base (z + 1.0 + floatOffset) e gira
                    DrawMarker(29, loc.x, loc.y, loc.z + 0.8 + floatOffset, 
                        0, 0, 0, 
                        0, angle * 2, 0, -- Rotação rápida
                        0.8, 0.8, 0.8, 
                        r, g, b, 255, 
                        0, 0, 0, 1)

                    -- 4. TEXTO 3D MODERNO
                    if distance <= 5.0 then
                        DrawText3D(loc.x, loc.y, loc.z + 1.8 + floatOffset, "~b~KRONNOS~w~ SYSTEM")
                        
                        if distance <= Config.InteractDistance then
                            DrawText3D(loc.x, loc.y, loc.z + 1.6 + floatOffset, "Pressione [~b~E~w~] para conectar")
                            
                            -- Interação
                            if IsControlJustPressed(0, 38) then
                                TriggerServerEvent("kronnos_lavagem:solicitarAbertura")
                            end
                        end
                    end
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)


-- Eventos de NUI (Mantidos iguais)
RegisterNetEvent("kronnos_lavagem:abrirNUI")
AddEventHandler("kronnos_lavagem:abrirNUI", function(amount)
    if not nuiOpen then
        openNui(amount)
    end
end)

function openNui(amount)
    nuiOpen = true
    SetNuiFocus(true, true)
    
    SendNUIMessage({
        action = "open",
        currentMoney = amount,
        taxRate = Config.Taxa
    })
    
    -- Animação do personagem
    local ped = PlayerPedId()
    if not IsEntityPlayingAnim(ped, "amb@world_human_stand_mobile@male@text@base", "base", 3) then
        RequestAnimDict("amb@world_human_stand_mobile@male@text@base")
        while not HasAnimDictLoaded("amb@world_human_stand_mobile@male@text@base") do Wait(10) end
        TaskPlayAnim(ped, "amb@world_human_stand_mobile@male@text@base", "base", 8.0, 8.0, -1, 50, 0, false, false, false)
    end
end

function closeNui()
    nuiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ClearPedTasks(PlayerPedId())
end

RegisterNUICallback("close", function(data, cb)
    closeNui()
    cb("ok")
end)

RegisterNUICallback("washMoney", function(data, cb)
    local amount = tonumber(data.amount)
    if amount and amount > 0 then
        TriggerServerEvent("kronnos_lavagem:processar", amount)
        closeNui()
    end
    cb("ok")
end)