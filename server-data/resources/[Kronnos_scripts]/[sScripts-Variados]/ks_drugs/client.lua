--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_drugs: client.lua.

==========================================================
]]
--print("[KS_DRUGS] Iniciando script do cliente...") -- Debug no F8

local isMenuOpen = false
local isCrafting = false

-- Thread principal
Citizen.CreateThread(function()
    -- Confirmação de carregamento do Config
    if not Config or not Config.Locations then
        --print("[KS_DRUGS] ERRO CRÍTICO: Config.lua não foi carregado ou está vazio!")
        return
    end

    --print("[KS_DRUGS] Carregado com "..#Config.Locations.." locais configurados.")

    -- Adiciona os Blips no Mapa (Opcional, se quiser ver no GPS)
    for _, loc in pairs(Config.Locations) do
        local blip = AddBlipForCoord(loc.coords.x, loc.coords.y, loc.coords.z)
        SetBlipSprite(blip, 140) -- Ícone (140 = Bolinha)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, 1) -- Vermelho
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Mesa de Drogas")
        EndTextCommandSetBlipName(blip)
    end

    while true do
        local idle = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        if not isCrafting and not isMenuOpen then
            for _, loc in pairs(Config.Locations) do
                local dist = #(coords - loc.coords)
                
                -- Aumentei para 15.0 para facilitar ver o marker
                if dist < 15.0 then
                    idle = 0
                    -- Desenha o Marker no chão
                    DrawMarker(27, loc.coords.x, loc.coords.y, loc.coords.z-0.98, 
                        0,0,0, 0,0,0, 
                        1.0,1.0,1.0, 
                        128,0,128,150, 
                        false, false, 2, true)
                    
                    if dist < Config.DistanceToInteract then
                        -- Texto flutuante 3D (Mais visível que o HelpNotify)
                        DrawText3D(loc.coords.x, loc.coords.y, loc.coords.z, "~p~[E]~w~ ACESSAR MESA")

                        if IsControlJustPressed(0, Config.KeyBind) then
                            --print("[KS_DRUGS] Solicitando menu ao servidor...")
                            TriggerServerEvent("ks_drugs:requestMenu")
                        end
                    end
                end
            end
        end
        Citizen.Wait(idle)
    end
end)

-- Função auxiliar para Texto 3D
function DrawText3D(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
    end
end

-- Abrir NUI
RegisterNetEvent("ks_drugs:openNUI")
AddEventHandler("ks_drugs:openNUI", function(allowedDrugs)
    --print("[KS_DRUGS] Abrindo NUI...")
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        drugs = allowedDrugs
    })
end)

-- Callback Fechar NUI
RegisterNUICallback("close", function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false)
    if cb then cb("ok") end
end)

-- Callback Solicitar Craft
RegisterNUICallback("craft", function(data, cb)
    TriggerServerEvent("ks_drugs:craftItem", data.drugId)
    if cb then cb("ok") end
end)

-- Iniciar Animação
RegisterNetEvent("ks_drugs:startAnimation")
AddEventHandler("ks_drugs:startAnimation", function(time, animData)
    local ped = PlayerPedId()
    isCrafting = true
    
    SendNUIMessage({ action = "close" })
    SetNuiFocus(false, false)
    isMenuOpen = false

    RequestAnimDict(animData.dict)
    while not HasAnimDictLoaded(animData.dict) do Citizen.Wait(10) end
    TaskPlayAnim(ped, animData.dict, animData.anim, 8.0, -8.0, time, 1, 0, false, false, false)

    FreezeEntityPosition(ped, true)
    
    Citizen.Wait(time)
    
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)
    isCrafting = false
end)