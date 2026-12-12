--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_pausemenu: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

local isMenuOpen = false

-- Garante que o script inicie sem travar a tela
Citizen.CreateThread(function()
    SetNuiFocus(false, false)
end)

-- Loop Principal Otimizado
Citizen.CreateThread(function()
    while true do
        -- Wait 0 é OBRIGATÓRIO para leitura de teclas instantânea
        Citizen.Wait(0)
        
        -- 1. Bloqueia o Pause Menu nativo
        SetPauseMenuActive(false) 

        -- 2. Desabilita as teclas ESC (200) e P (199) para o jogo não as usar
        DisableControlAction(0, 200, true) 
        DisableControlAction(0, 199, true)

        -- 3. Se o menu NÃO estiver aberto, verificamos o clique
        if not isMenuOpen then
            -- IsDisabledControlJustPressed detecta o clique mesmo com a tecla desativada acima
            if IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 199) then
                OpenMenu()
            end
        end
    end
end)

function OpenMenu()
    isMenuOpen = true
    SendNUIMessage({ action = "open_ui" })
    SetNuiFocus(true, true)
    TriggerScreenblurFadeIn(400)
    TriggerServerEvent("kronnos_pausemenu:getData")
end

function CloseMenu()
    isMenuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    TriggerScreenblurFadeOut(400)
end

RegisterNetEvent("kronnos_pausemenu:updateData")
AddEventHandler("kronnos_pausemenu:updateData", function(data)
    SendNUIMessage({ action = "update_data", data = data })
end)

-- CALLBACKS
RegisterNUICallback("close", function(data, cb)
    CloseMenu()
    cb("ok")
end)

RegisterNUICallback("disconnect", function(data, cb)
    TriggerServerEvent("kronnos_pausemenu:quit")
    cb("ok")
end)

RegisterNUICallback("openMap", function(data, cb)
    CloseMenu()
    ActivateFrontendMenu(GetHashKey("FE_MENU_VERSION_MP_PAUSE"), false, -1)
    cb("ok")
end)

RegisterNUICallback("openSettings", function(data, cb)
    CloseMenu()
    ActivateFrontendMenu(GetHashKey("FE_MENU_VERSION_LANDING_MENU"), false, -1)
    cb("ok")
end)

-- Adicione esta função auxiliar no final do arquivo ou antes dos callbacks
function PlaySoundEffect()
    PlaySoundFrontend(-1, "Hack_Success", "DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS", 1)
end

-- Substitua o callback antigo "openUrl" por este:
RegisterNUICallback("openUrl", function(data, cb)
    if Config.Links and Config.Links[data.type] then
        -- 1. Envia para o JS copiar
        SendNUIMessage({ action = "copyLink", link = Config.Links[data.type] })
        
        -- 2. Toca som de confirmação
        PlaySoundEffect()

        -- 3. Notificação Visual (Tenta o padrão VRPEX, se não der, usa nativa do GTA)
        -- Tenta notificação estilo VRPEX (Notify.js)
        TriggerEvent("Notify", "sucesso", "Link do " .. string.upper(data.type) .. " copiado com sucesso!", 5000)
        
        -- (Opcional) Notificação Nativa do GTA caso a do VRP falhe
        SetNotificationTextEntry("STRING")
        AddTextComponentString("Link do ~b~" .. string.upper(data.type) .. "~w~ copiado! Cole no navegador (CTRL+V).")
        DrawNotification(false, false)
    else
        -- Caso o dono do servidor esqueceu de configurar
        TriggerEvent("Notify", "negado", "Link não configurado!", 5000)
    end
    cb("ok")
end)