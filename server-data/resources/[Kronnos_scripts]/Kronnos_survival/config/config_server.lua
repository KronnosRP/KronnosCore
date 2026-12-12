--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_survival: config_server.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")
src = {}
Tunnel.bindInterface("Kronnos_survival",src)
Proxy.addInterface("Kronnos_survival",src)
vCLIENT = Tunnel.getInterface("Kronnos_survival")
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
cfg = {}

cfg.weebhook = "" -- WEEBHOOK LOG MORTE
cfg.logo = "https://i.imgur.com/QM65WZu.png" -- IMAGEM DO WEEBHOOK
cfg.servidor = "Mamute"
cfg.color = 320082 -- COR DO WEEBHOOK

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE DISCONNECT
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("playerDropped", function(reason)
    local source = source
    local coords = GetEntityCoords(GetPlayerPed(source))
    local user_id = vRP.getUserId(source)
    if user_id then
        if GetPlayerRoutingBucket(source) == 0 then
            TriggerClientEvent("anticl", -1, user_id, coords, reason )
        end
    end
end)

function src.clearInvs()
    local source = source
    local user_id = vRP.getUserId(source)
   
    
    if user_id then

        vRP.clearInventory(user_id)
        vRPclient._clearWeapons(source)

        if not vRP.hasPermission(user_id, "mochila.permissao") then
            vRP.remMochila(user_id)
        end
    end


end

RegisterCommand("finalizar", function(source, args, rawCommand)
	local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source, 5)
	local lifeplayer = vRPclient.getHealth(nplayer)
    local time = 3
	if user_id then
		if lifeplayer <= 101 then
			local request = vRP.request(source, 'Você deseja finalizar o individuo?', 10000)
			if request then
				TriggerClientEvent("finalizar",nplayer,time)
                TriggerClientEvent('Notify',nplayer,'negado','Você foi finalizado por alguém!',5000)
			end
		else
			TriggerClientEvent('Notify',source,'negado','O jogador precisa estar desmaiado!',5000)
		end
	end
end)
