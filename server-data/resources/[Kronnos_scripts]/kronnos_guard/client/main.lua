--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: main.lua.

==========================================================
]]
KronnosGuardClient = KronnosGuardClient or {
    session = nil,
    ready = false,
    panelOpen = false,
    samples = {},
    pending = {}
}

local KGC = KronnosGuardClient

RegisterNetEvent("kronnos_guard:session")
AddEventHandler("kronnos_guard:session", function(token, clientConfig)
    KGC.session = token
    if type(clientConfig) == "table" then Config = clientConfig end
    KGC.ready = true
end)

RegisterNetEvent("kronnos_guard:clientConfig")
AddEventHandler("kronnos_guard:clientConfig", function(clientConfig)
    if type(clientConfig) == "table" then Config = clientConfig end
end)

RegisterNetEvent("kronnos_guard:setFrozen")
AddEventHandler("kronnos_guard:setFrozen", function(enabled)
    FreezeEntityPosition(PlayerPedId(), enabled == true)
end)

RegisterNetEvent("kronnos_guard:adminAlert")
AddEventHandler("kronnos_guard:adminAlert", function(data)
    SendNUIMessage({ type = "alert", payload = data })
end)

CreateThread(function()
    Wait(1000)
    TriggerServerEvent("kronnos_guard:clientReady")
end)

function KGC.report(kind, details, samples)
    if not KGC.ready then return end
    TriggerServerEvent("kronnos_guard:clientSignal", {
        token = KGC.session,
        type = kind,
        details = details or {},
        samples = samples or 1
    })
end

function KGC.bump(kind, condition)
    KGC.samples[kind] = condition and ((KGC.samples[kind] or 0) + 1) or 0
    return KGC.samples[kind]
end
