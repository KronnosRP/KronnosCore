--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: admin.lua.

==========================================================
]]
local KG = KronnosGuard

local function openPanel(source)
    if source <= 0 then return end
    if not KG.Permissions.check(source, Config.Permissions.openPanel) then
        KG.Detections.report(source, "admin_panel:unauthorized", "medium", {}, {
            serverEvidence = true, points = 25
        })
        TriggerClientEvent("chat:addMessage", source, { args = { KG_CONSTANTS.NAME, KG_LOCALE.no_permission } })
        return
    end
    TriggerClientEvent("kronnos_guard:openPanel", source, KG.AdminCallbacks.snapshot())
end

for _, command in ipairs({ "kg", "kronnosguard", "anticheat" }) do
    RegisterCommand(command, function(source)
        openPanel(source)
    end, false)
end

RegisterNetEvent("kronnos_guard:adminRequest")
AddEventHandler("kronnos_guard:adminRequest", function(requestId, payload)
    local playerSource = source
    if type(requestId) ~= "string" or #requestId > 64 then return end
    local rateAllowed = KG.SecureEvents.addRateLimit(playerSource, "kronnos_guard:adminRequest", { max = 20, window = 10 })
    if not rateAllowed then
        KG.Detections.report(playerSource, "admin_callback:spam", "high", {}, { serverEvidence = true })
        return
    end
    if type(payload) ~= "table" or type(payload.action) ~= "string" or #payload.action > 32 then return end
    if not KG.Permissions.check(playerSource, Config.Permissions.openPanel) then
        KG.Detections.report(playerSource, "admin_callback:unauthorized", "high", {
            action = type(payload) == "table" and payload.action or nil
        }, { serverEvidence = true })
        TriggerClientEvent("kronnos_guard:adminResponse", playerSource, requestId, false, "permission")
        return
    end
    local ok, result = KG.AdminCallbacks.action(playerSource, payload)
    TriggerClientEvent("kronnos_guard:adminResponse", playerSource, requestId, ok, result)
end)
