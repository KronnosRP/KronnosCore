--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_notify: client.lua.

==========================================================
]]
local ready = false
RegisterNUICallback('nuiReady', function(data, cb)
    ready = true
    SendNUIMessage({ action = 'init', config = Config })
    cb('ok')
end)
RegisterNetEvent("Notify")
AddEventHandler("Notify", function(tipo, titulo, mensagem, tempo)
    if not ready then 
        SendNUIMessage({ action = 'init', config = Config })
        Wait(100)
    end
    SendNUIMessage({ action = 'notify', type = tipo, title = titulo, message = mensagem, time = tempo })
end)