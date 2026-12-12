local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local Tools = module("vrp","lib/Tools")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

aRCH = {}
Tunnel.bindInterface("drogas_entregas",aRCH)
-----------------------------------------------------------------------------------------------------------------------------------------
--[ VARIÁVEIS ]--------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
local quantidade = {}
local idgens = Tools.newIDGenerator()
local blips = {}

function aRCH.Quantidade()
	local source = source

	if quantidade[source] == nil then
	   quantidade[source] = math.random(4,7)
	end

	TriggerClientEvent("quantidade-drogas",source,parseInt(quantidade[source]))
end

-----------------------------------------------------------------------------------------------------------------------------------------
--[ VARIÁVEIS ]--------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
function aRCH.checkItens()
	aRCH.Quantidade()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.getInventoryItemAmount(user_id,"maconha") >= quantidade[source]
		or vRP.getInventoryItemAmount(user_id,"cocaina") >= quantidade[source]
		or vRP.getInventoryItemAmount(user_id,"metanfetamina") >= quantidade[source]
		or vRP.getInventoryItemAmount(user_id,"lsd") >= quantidade[source]
		or vRP.getInventoryItemAmount(user_id,"composito") >= quantidade[source]
		then
			return true
		else
			TriggerClientEvent("Notify",source,"negado","Você precisa de <b>"..quantidade[source].."x porções da sua droga</b>.")		
		end
	end
end

function aRCH.chamarPoliciais()
    local source = source
    local user_id = vRP.getUserId(source)
	local x,y,z = vRPclient.getPosition(source)
    if user_id then
        local soldado = vRP.getUsersByPermission("policia.permissao")
        for l,w in pairs(soldado) do
            local player = vRP.getUserSource(parseInt(w))
            if player then
                async(function()
                    local id = idgens:gen()
					
                    blips[id] = vRPclient.addBlip(player,x,y,z,10,84,"Ocorrência",0.5,false)
					vRPclient._playSound(player,"CONFIRM_BEEP","HUD_MINI_GAME_SOUNDSET")
					TriggerClientEvent('chatMessage',player,"911",{64,64,255},"Recebemos uma denuncia de coleta de pacotes suspeito, verifique o ocorrido.")
					SetTimeout(20000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
				end)
            end
        end
    end
end

function aRCH.checkPayment()
	local source = source
	local user_id = vRP.getUserId(source)
	
	if user_id then
		if vRP.tryGetInventoryItem(user_id,"maconha",quantidade[source]) then
			randmoney = ((2500)*quantidade[source])
			vRP.giveInventoryItem(user_id,"dinheirosujo",randmoney)
	        TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
	        TriggerClientEvent("Notify",source,"sucesso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais em dinheiro sujo</b>.")
			quantidade[source] = nil
			aRCH.Quantidade()	
		elseif vRP.tryGetInventoryItem(user_id,"cocaina",quantidade[source]) then
			randmoney = ((2500)*quantidade[source])
			vRP.giveInventoryItem(user_id,"dinheirosujo",randmoney)
	        TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
	        TriggerClientEvent("Notify",source,"sucesso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais em dinheiro sujo</b>.")
			quantidade[source] = nil
			aRCH.Quantidade()
		elseif vRP.tryGetInventoryItem(user_id,"metanfetamina",quantidade[source]) then
			randmoney = ((1000)*quantidade[source])
			vRP.giveInventoryItem(user_id,"dinheirosujo",randmoney)
	        TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
	        TriggerClientEvent("Notify",source,"sucesso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais em dinheiro sujo</b>.")
			quantidade[source] = nil
			aRCH.Quantidade()
		elseif vRP.tryGetInventoryItem(user_id,"lsd",quantidade[source]) then
			randmoney = ((2500)*quantidade[source])
			vRP.giveInventoryItem(user_id,"dinheirosujo",randmoney)
			TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
			TriggerClientEvent("Notify",source,"sucesso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais em dinheiro sujo</b>.")
			quantidade[source] = nil
			aRCH.Quantidade()
		elseif vRP.tryGetInventoryItem(user_id,"composito",quantidade[source]) then
			randmoney = ((250)*quantidade[source])
			vRP.giveInventoryItem(user_id,"dinheirosujo",randmoney)
			TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
			TriggerClientEvent("Notify",source,"sucesso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais em dinheiro sujo</b>.")
			quantidade[source] = nil
			aRCH.Quantidade()
		end
	end
end

function aRCH.checkPermissao()
	local source = source
	local user_id = vRP.getUserId(source)
	return vRP.hasPermission(user_id,"policia.permissao")
end
