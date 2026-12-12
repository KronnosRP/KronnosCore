--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_notify: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

function vRP.notify(source, message)
    local tipo = "info"
    local msg = string.lower(message)
    if string.find(msg, "sucesso") then tipo = "success"
    elseif string.find(msg, "erro") or string.find(msg, "negado") then tipo = "error"
    elseif string.find(msg, "aviso") then tipo = "warning"
    elseif string.find(msg, "policia") then tipo = "police" end
    TriggerClientEvent("Notify", source, tipo, nil, message, 5000)
end