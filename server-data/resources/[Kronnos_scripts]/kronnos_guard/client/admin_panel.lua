--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: admin_panel.lua.

==========================================================
]]
local KGC = KronnosGuardClient

local function closePanel()
    KGC.panelOpen = false
    SetNuiFocus(false, false)
    if type(SetNuiFocusKeepInput) == "function" then SetNuiFocusKeepInput(false) end
    SendNUIMessage({ type = "close" })
end

CreateThread(function()
    Wait(0)
    closePanel()
end)

AddEventHandler("onClientResourceStart", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        closePanel()
    end
end)

AddEventHandler("onClientResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        SetNuiFocus(false, false)
        if type(SetNuiFocusKeepInput) == "function" then SetNuiFocusKeepInput(false) end
    end
end)

local function request(action, data, callback)
    local requestId = ("%s:%s"):format(GetGameTimer(), math.random(100000, 999999))
    KGC.pending[requestId] = callback
    data = data or {}
    data.action = action
    TriggerServerEvent("kronnos_guard:adminRequest", requestId, data)
end

RegisterNetEvent("kronnos_guard:openPanel")
AddEventHandler("kronnos_guard:openPanel", function(snapshot)
    KGC.panelOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ type = "open", payload = snapshot })
end)

RegisterNetEvent("kronnos_guard:adminResponse")
AddEventHandler("kronnos_guard:adminResponse", function(requestId, success, result)
    local callback = KGC.pending[requestId]
    if callback then
        KGC.pending[requestId] = nil
        callback(success, result)
    end
end)

RegisterNUICallback("close", function(_, cb)
    closePanel()
    cb({ ok = true })
end)

RegisterNUICallback("action", function(data, cb)
    if type(data) ~= "table" or type(data.action) ~= "string" then
        cb({ ok = false, error = "invalid_payload" })
        return
    end
    request(data.action, data, function(success, result)
        if success and type(result) == "table" then
            SendNUIMessage({ type = "snapshot", payload = result })
        end
        cb({ ok = success, result = result })
    end)
end)

RegisterNUICallback("refresh", function(_, cb)
    request("refresh", {}, function(success, result)
        if success then SendNUIMessage({ type = "snapshot", payload = result }) end
        cb({ ok = success })
    end)
end)

RegisterCommand("kgclose", function()
    if KGC.panelOpen then
        closePanel()
    end
end, false)
