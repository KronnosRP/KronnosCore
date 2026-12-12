--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_hud: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

RegisterServerEvent("hud:requestData")
AddEventHandler("hud:requestData", function()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        local hunger = tonumber(vRP.getHunger(user_id)) or 0
        local thirst = tonumber(vRP.getThirst(user_id)) or 0

        -- Campo exibido como Diamantes na HUD. Nesta base, usa o saldo bancário como origem.
        local diamonds = tonumber(vRP.getBankMoney(user_id))
        if not diamonds then
            diamonds = tonumber(vRP.getMoney(user_id)) or 0
        end

        TriggerClientEvent("hud:updateStatus", source, hunger, thirst, user_id, diamonds)
    end
end)
