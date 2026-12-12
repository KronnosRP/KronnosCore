--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_core: server.lua.

==========================================================
]]
if not _PerformHttpRequestWrapperAdded then
    _PerformHttpRequestWrapperAdded = true
    local _original_PerformHttpRequest = PerformHttpRequest
    PerformHttpRequest = function(url, cb, method, data, headers)
        if type(url) ~= "string" or url == "" or url == "none" then return end
        return _original_PerformHttpRequest(url, cb, method, data, headers)
    end
end
local _ENV = setmetatable({ config = KronnosCorePlayerConfig }, { __index = _G })

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local Tools = module("vrp","lib/Tools")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")
local arena = Tunnel.getInterface("mirtin_arena")
local nationcfg = module("vrp","cfg/nationcfg")

src = {}
Tunnel.bindInterface("vrp_player",src)
vCLIENT = Tunnel.getInterface("vrp_player")
local idgens = Tools.newIDGenerator()

RegisterCommand('item',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] and args[2] then
			if args[1] == "money" then
				local creturn = vRP.getItemInSlot(user_id, "money", false)
				if creturn then
					vRP.giveInventoryItem(user_id,""..args[1].."",parseInt(args[2]), true, creturn)
				else
					vRP.giveInventoryItem(user_id,""..args[1].."",parseInt(args[2]), true)
				end
			else
				vRP.giveInventoryItem(user_id,""..args[1].."",parseInt(args[2]), true)
			end
			
			vRP.sendLog("ITEM", "O ID "..user_id.." givou o item "..args[1].." na quantidade de "..args[2].." x")
		end
	end
end)


RegisterCommand('uservehs',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id then
        if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
        	local nuser_id = parseInt(args[1])
            if nuser_id > 0 then 
                local vehicle = vRP.query("creative/get_vehicle",{ user_id = parseInt(nuser_id) })
                local car_names = {}
                for k,v in pairs(vehicle) do
                	table.insert(car_names, "<b>" .. vRP.vehicleName(v.vehicle) .. "</b>")
                end
                car_names = table.concat(car_names, ", ")
                local identity = vRP.getUserIdentity(nuser_id)
                TriggerClientEvent("Notify",source,"aviso","Veículos de <b>"..identity.name.." " .. identity.firstname.. " ("..#vehicle..")</b>: "..car_names,10000)
            end
        end
    end
end)



RegisterCommand("beijar",function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local nplayer = vRPclient.getNearestPlayer(source,2)
    if nplayer then
        local pedido = vRP.request(nplayer,"Deseja iniciar o beijo ?",10)
        if pedido then
            vRPclient.playAnim(source,true,{{"mp_ped_interaction","kisses_guy_a"}},false)
            vRPclient.playAnim(nplayer,true,{{"mp_ped_interaction","kisses_guy_b"}},false)
        end
    end
end)


RegisterCommand('reskin',function(source,rawCommand)
	local user_id = vRP.getUserId(source)		
	vRPclient._setCustomization(vRPclient.getCustomization(source))		
end)

RegisterCommand('id',function(source,rawCommand)	
	local nplayer = vRPclient.getNearestPlayer(source,2)
	local nuser_id = vRP.getUserId(nplayer)
	local user_id = vRP.getUserId(source)
	if nuser_id then
	--	if vRP.hasPermission(user_id,"staff.permissao") then
		local identity = vRP.getUserIdentity(nuser_id)
		vRPclient.setDiv(source,"completerg",".div_completerg { background-color: rgba(0,0,0,0.60); font-size: 13px; font-family: arial; color: #fff; width: 420px; padding: 20px 20px 5px; bottom: 8%; right: 2.5%; position: absolute; border: 1px solid rgba(255,255,255,0.2); letter-spacing: 0.5px; } .local { width: 220px; padding-bottom: 15px; float: left; } .local2 { width: 200px; padding-bottom: 15px; float: left; } .local b, .local2 b { color: #d1257d; }","<div class=\"local\"><b>Passaporte:</b> ( "..vRP.format(identity.user_id).." )</div>")
		vRP.request(source,"Você deseja fechar o registro geral?",1000)
		vRPclient.removeDiv(source,"completerg")
		--[[else
			TriggerClientEvent("Notify",source,"aviso","Você não possui permissão",10000)
		end]]
	end
end)


local timers = {}
Citizen.CreateThread(function()
	while true do
		Citizen.Wait(1000)
		for k,v in pairs(timers) do
			if v > 0 then
				timers[k] = v - 1
			end
		end
	end
end)

------------------------------------------- PERM COMANDDS VIPS

--- Permissao cor da arma

function src.guncolorPermission()
	local source = source
	local user_id = vRP.getUserId(source)
	return vRP.hasPermission(user_id,"guncolor.permissao")
end

--- Permissao attachs

function src.attachsPermission()
	local source = source
	local user_id = vRP.getUserId(source)
	return vRP.hasPermission(user_id,"attachs.permissao")
end


RegisterServerEvent('salario:pagamento')
AddEventHandler('salario:pagamento',function()
	local source = source
	local user_id = vRP.getUserId(source)


	if timers[user_id] == 0 or not timers[user_id] then
		timers[user_id] = 5
		if user_id then
			for k,v in pairs(config.payments) do
				if vRP.hasPermission(user_id,v.permissao) then
					TriggerClientEvent("vrp_sound:source",source,'coins',0.5)
					TriggerClientEvent("Notify",source,"aviso","Obrigado por colaborar com a cidade, seu salario de <b>$"..vRP.format(parseInt(v.payment)).." reais</b> foi depositado.")
					vRP.giveBankMoney(user_id,parseInt(v.payment))

					if v.permissao == "ferro.permissao" or v.permissao == "bronze.permissao" or v.permissao == "prata.permissao"
					or v.permissao == "ouro.permissao" or v.permissao == "platina.permissao" or v.permissao == "god.permissao" 
					or v.permissao == "rubi.permissao" or v.permissao == "Bruxopremium.permissao" or v.permissao == "Bruxosupremo.permissao" then
						PerformHttpRequest(config.salarioVip, function(err, text, headers) end, 'POST', json.encode({
							embeds = {
								{ 	
									title = "REGISTRO DE SALARIO VIP:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
									thumbnail = {
										url = config.webhookIcon
									}, 
									fields = {
										{
											name = "**ID: **"..user_id,
											value = v.permissao
										}
									}, 
									footer = { 
										text = config.webhookBottomText.." "..os.date("%d/%m/%Y |: %H:%M:%S"), 
										icon_url = config.webhookIcon
									},
									color = 15906321 
								}
							}
						}), { ['Content-Type'] = 'application/json' })
				
					end
				end
			end
		end
	else
		PerformHttpRequest(config.Dumb, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	
					title = "REGISTRO DE BANIMENTO POR CHEAT:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{
							name = "**ID BANIDO: **"..user_id,
							value = "Banido ao tentar usar o evento de salário."
						}
					}, 
					footer = { 
						text = config.webhookBottomText.." "..os.date("%d/%m/%Y |: %H:%M:%S"), 
						icon_url = config.webhookIcon
					},
					color = 15906321 
				}
			}
		}), { ['Content-Type'] = 'application/json' })

		vRP.setBanned(user_id,true)
		vRP.kick(source,"Você foi banido, PAU NO CU!")
	end
end)

local veiculos = {}
RegisterServerEvent("TryDoorsEveryone")
AddEventHandler("TryDoorsEveryone",function(veh,doors,placa)
	if not veiculos[placa] then
		TriggerClientEvent("SyncDoorsEveryone",-1,veh,doors)
		veiculos[placa] = true
	end
end)

RegisterServerEvent("kickAFK")
AddEventHandler("kickAFK",function()
    local source = source
    local user_id = vRP.getUserId(source)
    if not vRP.hasPermission(user_id,"dono.permissao") and not vRP.hasPermission(user_id,"administrador.permissao") then
        DropPlayer(source,"Voce foi desconectado por ficar ausente.")
    end
end)

-- RegisterCommand('sequestro',function(source,args,rawCommand)
-- 	local nplayer = vRPclient.getNearestPlayer(source,5)
-- 	if nplayer then
-- 		if vRPclient.isHandcuffed(nplayer) then
-- 			if not vRPclient.getNoCarro(source) then
-- 				local vehicle = vRPclient.getNearestVehicle(source,7)
-- 				if vehicle then
-- 					if vRPclient.getCarroClass(source,vehicle) then
-- 						vRPclient.setMalas(nplayer)
-- 					end
-- 				end
-- 			elseif vRPclient.isMalas(nplayer) then
-- 				vRPclient.setMalas(nplayer)
-- 			end
-- 		else
-- 			TriggerClientEvent("Notify",source,"aviso","A pessoa precisa estar algemada para colocar ou retirar do Porta-Malas.")
-- 		end
-- 	end
-- end)

RegisterServerEvent("trytow")
AddEventHandler("trytow",function(nveh,rveh)
	TriggerClientEvent("synctow",-1,nveh,rveh)
end)

RegisterServerEvent("trywins")
AddEventHandler("trywins",function(nveh)
	TriggerClientEvent("syncwins",-1,nveh)
end)

RegisterServerEvent("tryhood")
AddEventHandler("tryhood",function(nveh)
	TriggerClientEvent("synchood",-1,nveh)
end)

RegisterServerEvent("trytrunkVisual")
AddEventHandler("trytrunkVisual",function(nveh)
	TriggerClientEvent("synctrunkVisual",-1,nveh)
end)

RegisterServerEvent("trydoors")
AddEventHandler("trydoors",function(nveh,door)
	TriggerClientEvent("syncdoors",-1,nveh,door)
end)

RegisterCommand('ptr', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local player = vRP.getUserSource(user_id)
	local oficiais = vRP.getUsersByPermission("policia.permissao")
	local inService = 0
	local oficiais_nomes = ""
	
	if (oficiais ~= nil) then
		for k,v in ipairs(oficiais) do
			local identity = vRP.getUserIdentity(parseInt(v))
			inService = inService + 1
			oficiais_nomes = oficiais_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
		end
	end

	TriggerClientEvent("Notify",source,"aviso", "Atualmente <b>"..inService.." Oficiais</b> em serviço.")

	if vRP.hasPermission(user_id,"policia.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") and parseInt(inService) > 0 then
		TriggerClientEvent("Notify",source,"aviso", oficiais_nomes)
	end
end)

RegisterCommand('mecs', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local player = vRP.getUserSource(user_id)
	local oficiais = vRP.getUsersByPermission("mecanico.permissao")
	local inService = 0
	local oficiais_nomes = ""
	
	if (oficiais ~= nil) then
		for k,v in ipairs(oficiais) do
			local identity = vRP.getUserIdentity(parseInt(v))
			inService = inService + 1
			oficiais_nomes = oficiais_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
		end
	end

	TriggerClientEvent("Notify",source,"aviso", "Atualmente <b>"..inService.." Mecânicos</b> em serviço.")

	if vRP.hasPermission(user_id,"mecanico.permissao") or vRP.hasPermission(user_id,"administrador.permissao") and parseInt(inService) > 0 then
		TriggerClientEvent("Notify",source,"aviso", oficiais_nomes)
	end
end)

RegisterCommand('medicos', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local player = vRP.getUserSource(user_id)
	local oficiais = vRP.getUsersByPermission("medico.permissao")
	local inService = 0
	local oficiais_nomes = ""
	
	if (oficiais ~= nil) then
		for k,v in ipairs(oficiais) do
			local identity = vRP.getUserIdentity(parseInt(v))
			inService = inService + 1
			oficiais_nomes = oficiais_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
		end
	end

	TriggerClientEvent("Notify",source,"aviso", "Atualmente <b>"..inService.." Médicos</b> em serviço.")

	if vRP.hasPermission(user_id,"medico.permissao") or vRP.hasPermission(user_id,"administrador.permissao") and parseInt(inService) > 0 then
		TriggerClientEvent("Notify",source,"aviso", oficiais_nomes)
	end
end)

local blips = {}
RegisterCommand('chamar',function(source,args,rawCommand)
	local source = source
	local answered = false
	local user_id = vRP.getUserId(source)
	local uplayer = vRP.getUserSource(user_id)
	vida = vRPclient.getHealth(source)
	vRPclient._CarregarObjeto(source,"cellphone@","cellphone_call_to_text","prop_amb_phone",50,28422)
	if user_id then
		local descricao = vRP.prompt(source,"Descrição:","")
		if descricao == "" then
			vRPclient._stopAnim(source,false)
			vRPclient._DeletarObjeto(source)
			return
		end

		local x,y,z = vRPclient.getPosition(source)
		local players = {}
		local playerstwo = {}
		local playersthree = {}
		local playersfour = {}
		vRPclient._stopAnim(source,false)
		vRPclient._DeletarObjeto(source)
		local especialidade = false
		local cor

		if args[1] == "policia" then
			players = vRP.getUsersByPermission("policia.permissao")
			especialidade = "Policiais"
			cor = {10,76,228,1}
		elseif args[1] == "medico" then
			players = vRP.getUsersByPermission("medico.permissao")
			especialidade = "Médicos"
			cor = {248,11,82,1}
		elseif args[1] == "mecanico" then
			players = vRP.getUsersByPermission("mecanico.permissao")
			especialidade = "mecânicos"
			cor = {247,71,27,1}
		elseif args[1] == "taxi" then
			players = vRP.getUsersByPermission("taxista.permissao")
			especialidade = "taxistas"
			cor = {247,71,27,1}
		elseif args[1] == "adv" then
			players = vRP.getUsersByPermission("advogado.permissao")
			especialidade = "advogados"
			cor = {204,147,27,1}
		elseif args[1] == "adm" then
			players = vRP.getUsersByPermission("staff.permissao")
			especialidade = "STAFF"
			cor = {104,15,142,1}
		end
		
		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
		
		local identitys = vRP.getUserIdentity(user_id)
		TriggerClientEvent("Notify",source,"sucesso","Chamado enviado com sucesso.")

		for l,w in pairs(players) do
			local player = vRP.getUserSource(parseInt(w))
			local nuser_id = vRP.getUserId(player)
			if player then
				async(function()
					vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = descricao, code = "PEDIDO DE AJUDA", title = especialidade, x = x, y = y, z = z, name = identitys.name.." "..identitys.firstname.." "..user_id, rgba = cor })
					
					local request = vRP.request(player,"Aceitar o chamado de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					if request then
						if not answered then
							answered = true
							
							vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
							TriggerClientEvent("Notify",source,"aviso","Chamado atendido.</b>Aguarde no local.",10000)
						else
							TriggerClientEvent("Notify",player,"negado","Chamado já foi atendido por outra pessoa.",5000)
							vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
						end
					end
					
					-- vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					-- TriggerClientEvent('chatMessage',player,"CHAMADO "..especialidade,{19,197,43},"Enviado por ^1"..identitys.name.." "..identitys.firstname.."^0 ["..user_id.."], "..descricao)
					-- local ok = vRP.request(player,"Aceitar o chamado para <b>"..especialidade.."</b> de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					-- if ok then
					-- 	if not answered then
					-- 		answered = true
					-- 		local identity = vRP.getUserIdentity(nuser_id)
					-- 		TriggerClientEvent("Notify",source,"aviso","Chamado atendido por <b>"..identity.name.." "..identity.firstname.."</b>, aguarde no local.")
					-- 		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
					-- 		vRPclient._setGPS(player,x,y)
					-- 	else
					-- 		TriggerClientEvent("Notify",player,"aviso","Chamado ja foi atendido por outra pessoa.")
					-- 		vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
					-- 	end
					-- end
					-- local id = idgens:gen()
					-- blips[id] = vRPclient.addBlip(player,x,y,z,358,71,"Chamado",0.6,false)
					-- SetTimeout(300000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
				end)
			end
		end

		for l,w in pairs(playerstwo) do
			local player = vRP.getUserSource(parseInt(w))
			local nuser_id = vRP.getUserId(player)
			if player and player ~= uplayer then
				async(function()
					vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = descricao, code = "PEDIDO DE AJUDA", title = especialidade, x = x, y = y, z = z, name = identitys.name.." "..identitys.firstname.." "..user_id, rgba = cor })
					
					local request = vRP.request(player,"Aceitar o chamado de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					if request then
						if not answered then
							answered = true
							
							vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
							TriggerClientEvent("Notify",source,"aviso","Chamado atendido.</b>Aguarde no local.",10000)
						else
							TriggerClientEvent("Notify",player,"negado","Chamado já foi atendido por outra pessoa.",5000)
							vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
						end
					end

					-- vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					-- TriggerClientEvent('chatMessage',player,"CHAMADO "..especialidade,{19,197,43},"Enviado por ^1"..identitys.name.." "..identitys.firstname.."^0 ["..user_id.."], "..descricao)
					-- local ok = vRP.request(player,"Aceitar o chamado para <b>"..especialidade.."</b> de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					-- if ok then
					-- 	if not answered then
					-- 		answered = true
					-- 		local identity = vRP.getUserIdentity(nuser_id)
					-- 		TriggerClientEvent("Notify",source,"aviso","Chamado atendido por <b>"..identity.name.." "..identity.firstname.."</b>, aguarde no local.")
					-- 		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
					-- 		vRPclient._setGPS(player,x,y)
					-- 	else
					-- 		TriggerClientEvent("Notify",player,"aviso","Chamado ja foi atendido por outra pessoa.")
					-- 		vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
					-- 	end
					-- end
					-- local id = idgens:gen()
					-- blips[id] = vRPclient.addBlip(player,x,y,z,358,71,"Chamado",0.6,false)
					-- SetTimeout(300000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
				end)
			end
		end

		for l,w in pairs(playersthree) do
			local player = vRP.getUserSource(parseInt(w))
			local nuser_id = vRP.getUserId(player)
			if player and player ~= uplayer then
				async(function()
					vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = descricao, code = "PEDIDO DE AJUDA", title = especialidade, x = x, y = y, z = z, name = identitys.name.." "..identitys.firstname.." "..user_id, rgba = cor })
					
					local request = vRP.request(player,"Aceitar o chamado de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					if request then
						if not answered then
							answered = true
							
							vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
							TriggerClientEvent("Notify",source,"aviso","Chamado atendido.</b>Aguarde no local.",10000)
						else
							TriggerClientEvent("Notify",player,"negado","Chamado já foi atendido por outra pessoa.",5000)
							vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
						end
					end
					
					-- TriggerClientEvent('chatMessage',player,"CHAMADO "..especialidade,{19,197,43},"Enviado por ^1"..identitys.name.." "..identitys.firstname.."^0 ["..user_id.."], "..descricao)
					-- local ok = vRP.request(player,"Aceitar o chamado para <b>"..especialidade.."</b> de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					-- if ok then
					-- 	if not answered then
					-- 		answered = true
					-- 		local identity = vRP.getUserIdentity(nuser_id)
					-- 		TriggerClientEvent("Notify",source,"aviso","Chamado atendido por <b>"..identity.name.." "..identity.firstname.."</b>, aguarde no local.")
					-- 		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
					-- 		vRPclient._setGPS(player,x,y)
					-- 	else
					-- 		TriggerClientEvent("Notify",player,"aviso","Chamado ja foi atendido por outra pessoa.")
					-- 		vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
					-- 	end
					-- end
					-- local id = idgens:gen()
					-- blips[id] = vRPclient.addBlip(player,x,y,z,358,71,"Chamado",0.6,false)
					-- SetTimeout(300000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
				end)
			end
		end

		for l,w in pairs(playersfour) do
			local player = vRP.getUserSource(parseInt(w))
			local nuser_id = vRP.getUserId(player)
			if player and player ~= uplayer then
				async(function()
					vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = descricao, code = "PEDIDO DE AJUDA", title = especialidade, x = x, y = y, z = z, name = identitys.name.." "..identitys.firstname.." "..user_id, rgba = cor })
					
					local request = vRP.request(player,"Aceitar o chamado de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					if request then
						if not answered then
							answered = true
							
							vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
							TriggerClientEvent("Notify",source,"aviso","Chamado atendido.</b>Aguarde no local.",10000)
						else
							TriggerClientEvent("Notify",player,"negado","Chamado já foi atendido por outra pessoa.",5000)
							vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
						end
					end

					-- vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
					-- TriggerClientEvent('chatMessage',player,"CHAMADO "..especialidade,{19,197,43},"Enviado por ^1"..identitys.name.." "..identitys.firstname.."^0 ["..user_id.."], "..descricao)
					-- local ok = vRP.request(player,"Aceitar o chamado para <b>"..especialidade.."</b> de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
					-- if ok then
					-- 	if not answered then
					-- 		answered = true
					-- 		local identity = vRP.getUserIdentity(nuser_id)
					-- 		TriggerClientEvent("Notify",source,"aviso","Chamado atendido por <b>"..identity.name.." "..identity.firstname.."</b>, aguarde no local.")
					-- 		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
					-- 		vRPclient._setGPS(player,x,y)
					-- 	else
					-- 		TriggerClientEvent("Notify",player,"aviso","Chamado ja foi atendido por outra pessoa.")
					-- 		vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
					-- 	end
					-- end
					-- local id = idgens:gen()
					-- blips[id] = vRPclient.addBlip(player,x,y,z,358,71,"Chamado",0.6,false)
					-- SetTimeout(300000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
				end)
			end
		end
	end
end)



function src.checkPassGold()
	local source = source
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"dono.permissao")then
		return true
	end
end

function src.checkPassPlatinum()
	local source = source
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"attchsp.permissao") then
		return true
	end
end

--[[
RegisterCommand('servico',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"policia.permissao") then
		TriggerClientEvent("Notify",source,"aviso","<b>[DPDC]</b> Em serviço.")

	elseif vRP.hasPermission(user_id,"paisana-policia.permissao") then
		TriggerClientEvent("Notify",source,"aviso","<b>[DPDC]</b> Fora de serviço.")

	elseif vRP.hasPermission(user_id,"mecanico.permissao") then
	    vRP.addUserGroup(user_id,"paisana-mecanico")
	    TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.")
	    --SendWebhookMessage(webhookmecanicoponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========SAIU DE SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 
	elseif vRP.hasPermission(user_id,"paisana-mecanico.permissao") then
	    vRP.addUserGroup(user_id,"mecanico")
	    TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	    --SendWebhookMessage(webhookmecanicoponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========ENTROU EM SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 

	elseif vRP.hasPermission(user_id,"ems.permissao") then
	    vRP.addUserGroup(user_id,"paisana-ems")
	    TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.")
	    --SendWebhookMessage(webhookmedicoponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========SAIU DE SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 
	elseif vRP.hasPermission(user_id,"paisana-ems.permissao") then
	    vRP.addUserGroup(user_id,"ems")
	    TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	    --SendWebhookMessage(webhookmedicoponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========ENTROU EM SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 

	elseif vRP.hasPermission(user_id,"taxista.permissao") then
	    vRP.addUserGroup(user_id,"paisana-taxista")
	    TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.")
	    --SendWebhookMessage(webhooktaxistaponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========SAIU DE SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 
	elseif vRP.hasPermission(user_id,"paisana-taxista.permissao") then
	    vRP.addUserGroup(user_id,"taxista")
	    TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	    --SendWebhookMessage(webhooktaxistaponto,"```prolog\n[MECANICO]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[==========ENTROU EM SERVICO=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```") 


		else
		TriggerClientEvent("Notify",source,"negado","<b>[SET]</b> Inválido.")

	end
end)
]]--
---------------------------------
function src.checkRoupas()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.getInventoryItemAmount(user_id,"roupas") >= 1 or vRP.hasPermission(user_id,"roupas.permissao") then
			return true 
		else
			TriggerClientEvent("Notify",source,"negado","Você não possui <b>Roupas Secundárias</b> na mochila.")
			TriggerClientEvent("Notify",source,"aviso","VIP Platina acima não precisa de Roupas Secundárias para trocar.") 
			return false
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent('ChatMe')
AddEventHandler('ChatMe',function(text)
	local user_id = vRP.getUserId(source)
	if user_id then
		TriggerClientEvent('DisplayMe',-1,text,source)
	end
end)


--------
-----------------------------------------------------------------------------------------------------------------------------------------
-- /mascara
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('mascara',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setmascara",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /blusa
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('blusa',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setblusa",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /colete
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('colete',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setcolete",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /jaqueta
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('jaqueta',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setjaqueta",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /maos
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('maos',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setmaos",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /calca
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('calca',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setcalca",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /acessorios
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('acessorios',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setacessorios",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /sapatos
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('sapatos',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setsapatos",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /chapeu
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('chapeu',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setchapeu",source,args[1],args[2])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- /oculos
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('oculos',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setoculos",source,args[1],args[2])
				end
			end
		end
	end
end)

------------------ tratamento

RegisterCommand('tratamento',function(source,args,rawCommand)
    local source = source
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    local nplayer = vRPclient.getNearestPlayer(source,5)
    local nuser_id = vRP.getUserId(nplayer)
    local identityu = vRP.getUserIdentity(nuser_id)
	local vidanplayer = vRPclient.getHealth(nplayer)
    
    if vRP.hasPermission(user_id,"medico.permissao") then
		if not arena.inArena(source) then
			if vidanplayer > 101 then
					local valor = vRP.prompt(source,"Valor do tratamento:","")
					if tonumber(valor) then
						if tonumber(valor) >= 1 then
							if vRP.request(nplayer,"Deseja receber tratamento no valor de <b>$"..valor.."</b>?",30) then
								if vRP.tryFullPayment(nuser_id,tonumber(valor)) then
									vRP.giveBankMoney(user_id,tonumber(valor))
									TriggerClientEvent('Notify',source,"sucesso","Recebeu <b>R$ " ..valor.. "</b> de <b>"..identityu.name.. " "..identityu.firstname.."</b>.", 5000)
									if nplayer then					
										TriggerClientEvent("tratamento",nplayer)
										TriggerClientEvent("Notify",source,"sucesso","Tratamento no paciente iniciado com sucesso.",10000)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Dinheiro insuficiente.")
								end
							else
								TriggerClientEvent("Notify",source,"negado","O paciente recusou o tratamento.")
							end
						elseif tonumber(valor) == 0 then
							if vRP.request(nplayer,"Deseja receber tratamento no valor de <b>$"..valor.."</b>?",30) then
										TriggerClientEvent('Notify',source,"sucesso","Recebeu <b>R$ " ..valor.. "</b> de <b>"..identityu.nome.. " "..identityu.sobrenome.."</b>.", 5)
								if nplayer then
									TriggerClientEvent("tratamento",nplayer)
									TriggerClientEvent("Notify",source,"sucesso","Tratamento no paciente iniciado com sucesso.",10000)
								end
							end
						end
					else
						TriggerClientEvent("Notify",source,"negado","Coloque um valor válido!.",10000)
					end
				else
					TriggerClientEvent("Notify",source,"negado","O paciente não pode estar desmaiado!.",10000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso aqui!.",10000)
			end
	else
		TriggerClientEvent("Notify",source,"negado","Você não tem permissão.",10000)
    end
end)

RegisterServerEvent("target:tratamento")
AddEventHandler("target:tratamento",function()
	local source = source
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    local nplayer = vRPclient.getNearestPlayer(source,5)
    local nuser_id = vRP.getUserId(nplayer)
    local identityu = vRP.getUserIdentity(nuser_id)
	local vidanplayer = vRPclient.getHealth(nplayer)
    
		if not arena.inArena(source) then
			if vidanplayer > 101 then
					local valor = vRP.prompt(source,"Valor do tratamento:","")
					if tonumber(valor) then
						if tonumber(valor) >= 1 then
							if vRP.request(nplayer,"Deseja receber tratamento no valor de <b>$"..valor.."</b>?",30) then
								if vRP.tryFullPayment(nuser_id,tonumber(valor)) then
									vRP.giveBankMoney(user_id,tonumber(valor))
									TriggerClientEvent('Notify',source,"sucesso","Recebeu <b>R$ " ..valor.. "</b> de <b>"..identityu.name.. " "..identityu.firstname.."</b>.", 5000)
									if nplayer then					
										TriggerClientEvent("tratamento",nplayer)
										TriggerClientEvent("Notify",source,"sucesso","Tratamento no paciente iniciado com sucesso.",10000)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Dinheiro insuficiente.")
								end
							else
								TriggerClientEvent("Notify",source,"negado","O paciente recusou o tratamento.")
							end
						elseif tonumber(valor) == 0 then
							if vRP.request(nplayer,"Deseja receber tratamento no valor de <b>$"..valor.."</b>?",30) then
										TriggerClientEvent('Notify',source,"sucesso","Recebeu <b>R$ " ..valor.. "</b> de <b>"..identityu.nome.. " "..identityu.sobrenome.."</b>.", 5)
								if nplayer then
									TriggerClientEvent("tratamento",nplayer)
									TriggerClientEvent("Notify",source,"sucesso","Tratamento no paciente iniciado com sucesso.",10000)
								end
							end
						end
					else
						TriggerClientEvent("Notify",source,"negado","Coloque um valor válido!.",10000)
					end
				else
					TriggerClientEvent("Notify",source,"negado","O paciente não pode estar desmaiado!.",10000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso aqui!.",10000)
			end

end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- STATUS
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('status',function(source,args,rawCommand)
    local onlinePlayers = GetNumPlayerIndices()
    local policia = vRP.getUsersByPermission("policia.permissao")
    local paramedico = vRP.getUsersByPermission("medico.permissao")
	local mec = vRP.getUsersByPermission("mecanico.permissao")
	local staff = vRP.getUsersByPermission("staff.permissao")
	local user_id = vRP.getUserId(source)        
		TriggerClientEvent("Notify",source,"aviso","<bold><b>Jogadores</b>: <b>"..onlinePlayers.."<br>Administração</b>: <b>"..#staff.."<br>Policiais</b>: <b>"..#policia.."<br>Paramédicos</b>: <b>"..#paramedico.."<br>Mecânicos</b> em serviço: <b>"..#mec.."</b></bold>.",9000)
	end)

-----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------------------------------------------------------
-- RE
------------------- 
local webhookre = ""
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('re',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"admin.permissao") or vRP.hasPermission(user_id,"medico.permissao") or vRP.hasPermission(user_id,"policia.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,2)
		local vidanplayer = vRPclient.getHealth(nplayer)
		local status, time = exports['vrp']:getCooldown(user_id, "re")
		if nplayer then
			if not arena.inArena(source) then
				if status then
					
					if vidanplayer <= 105 then
						local identity_user = vRP.getUserIdentity(user_id)
						local nuser_id = vRP.getUserId(nplayer)
						local identity_coma = vRP.getUserIdentity(nuser_id)
						local set_user = "Policia"
						
						if vRP.hasPermission(user_id,"paramedico.permissao") then
							
							set_user = "Paramedico"
						end
						
						exports['vrp']:setCooldown(user_id, "re", 13)
						TriggerClientEvent('cancelando',source,true)
						vRPclient._playAnim(source,false,{{"amb@medic@standing@tendtodead@base","base"},{"mini@cpr@char_a@cpr_str","cpr_pumpchest"}},true)
						TriggerClientEvent("progress",source,10000,"reanimando")
						SetTimeout(10000,function()
							SendWebhookMessage(webhookre,"```prolog\n[ID]: "..user_id.." "..identity_user.name.." "..identity_user.firstname.." \n[REVIVEU]: "..nuser_id.." "..identity_coma.name.." "..identity_coma.firstname .. "\n[SET]: "..set_user..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
							vRPclient.killGod(nplayer)
							vRPclient._stopAnim(source,false)
							vRP.giveMoney(user_id,1500)
							TriggerClientEvent("resetBleeding",nplayer)
							TriggerClientEvent('cancelando',source,false)
						end)
					else
						TriggerClientEvent("Notify",source,"aviso","A pessoa precisa estar em coma para prosseguir.")
					end
				else
					TriggerClientEvent("Notify",source,"negado","Você só pode usar novamente em ".. time .." segundos.", 15000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Você não pode usar isso aqui!", 5000)
			end
		end
	end
end)

RegisterServerEvent("target:reanimar")
AddEventHandler("target:reanimar",function()

		local source = source
		local user_id = vRP.getUserId(source)
		local nplayer = vRPclient.getNearestPlayer(source,2)
		local vidanplayer = vRPclient.getHealth(nplayer)
		local status, time = exports['vrp']:getCooldown(user_id, "re")
		local identity_user = vRP.getUserIdentity(user_id)
		local nuser_id = vRP.getUserId(nplayer)
		local identity_coma = vRP.getUserIdentity(nuser_id)		

		if nplayer then
			if not arena.inArena(source) then
				if status then
					
					if vidanplayer <= 105 then

						exports['vrp']:setCooldown(user_id, "re", 13)
						TriggerClientEvent('cancelando',source,true)
						vRPclient._playAnim(source,false,{{"amb@medic@standing@tendtodead@base","base"},{"mini@cpr@char_a@cpr_str","cpr_pumpchest"}},true)
						TriggerClientEvent("progress",source,10000,"reanimando")
						SetTimeout(10000,function()
							SendWebhookMessage(webhookre,"```prolog\n[ID]: "..user_id.." "..identity_user.name.." "..identity_user.firstname.." \n[REVIVEU]: "..nuser_id.." "..identity_coma.name.." "..identity_coma.firstname .. "\n[SET]: "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
							vRPclient.killGod(nplayer)
							vRPclient._stopAnim(source,false)
							vRP.giveMoney(user_id,1500)
							TriggerClientEvent("resetBleeding",nplayer)
							TriggerClientEvent('cancelando',source,false)
						end)
					else
						TriggerClientEvent("Notify",source,"aviso","A pessoa precisa estar em coma para prosseguir.")
					end
				else
					TriggerClientEvent("Notify",source,"negado","Você só pode usar novamente em ".. time .." segundos.", 15000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Você não pode usar isso aqui!", 5000)
			end
		end
end)

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

--#########################################
-- ANTIGO
--[[
function src.checkChapeu()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if not vRPclient.checkAcao(source) then
			if vRP.getInventoryItemAmount(user_id,"chapeu") >= 1 or vRP.hasPermission(user_id,"gold.permissao") or vRP.hasPermission(user_id,"prata.permissao") or vRP.hasPermission(user_id,"hellfire.permissao") then
				return true 
			else
				TriggerClientEvent("Notify",source,"negado","Você não possui uma <b>mascara</b> em sua mochila.") 
				return false
			end
		end
	end
end

function src.checkMascara()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if not vRPclient.checkAcao(source) then
			if vRP.getInventoryItemAmount(user_id,"mascara") >= 1 or vRP.hasPermission(user_id,"gold.permissao") or vRP.hasPermission(user_id,"prata.permissao") or vRP.hasPermission(user_id,"hellfire.permissao") then
				return true 
			else
				TriggerClientEvent("Notify",source,"negado","Você não possui uma <b>mascara</b> em sua mochila.") 
				return false
			end
		end
	end
end

function src.checkOculos()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if not vRPclient.checkAcao(source) then
			if vRP.getInventoryItemAmount(user_id,"oculos") >= 1 or vRP.hasPermission(user_id,"gold.permissao") or vRP.hasPermission(user_id,"prata.permissao") or vRP.hasPermission(user_id,"hellfire.permissao") then
				return true 
			else
				TriggerClientEvent("Notify",source,"negado","Você não possui uma <b>óculos</b> em sua mochila.") 
				return false
			end
		end
	end
end

RegisterCommand('chapeu',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setchapeu",source,args[1],args[2])
				end
			end
		end
	end
end)

RegisterCommand('mascara',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setmascara",source,args[1],args[2])
				end
			end
		end
	end
end)

RegisterCommand('colete',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setcolete",source)
				end
			end
		end
	end
end)

RegisterCommand('oculos',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRPclient.getHealth(source) > 101 then
		if not vRPclient.isHandcuffed(source) then
			if not vRP.searchReturn(source,user_id) then
				if user_id then
					TriggerClientEvent("setoculos",source,args[1],args[2])
				end
			end
		end
	end
end)
]]--
RegisterCommand("seat",function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id then
        if vRPclient.getHealth(source) > 101 and not vRPclient.isHandcuffed(source) then
            TriggerClientEvent("vrp_player:SeatPlayer",source,args[1])
        end
    end
end)



----------------------------------------------------------------
------------------------ FESTINHA ------------------------------
----------------------------------------------------------------

RegisterCommand('festinha',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
        local identity = vRP.getUserIdentity(user_id)
        local mensagem = vRP.prompt(source,"Mensagem:","")
        if mensagem == "" then
            return
        end
        vRPclient.setDiv(-1,"festinha"," @keyframes blinking {    0%{ background-color: #ff3d50; border: 2px solid #871924; opacity: 0.8; } 25%{ background-color: #d22d99; border: 2px solid #901f69; opacity: 0.8; } 50%{ background-color: #55d66b; border: 2px solid #126620; opacity: 0.8; } 75%{ background-color: #22e5e0; border: 2px solid #15928f; opacity: 0.8; } 100%{ background-color: #222291; border: 2px solid #6565f2; opacity: 0.8; }  } .div_festinha { font-size: 11px; font-family: arial; color: rgba(255, 255, 255,1); padding: 20px; bottom: 65%; right: 5%; max-width: 500px; position: absolute; -webkit-border-radius: 5px; animation: blinking 1s infinite; } bold { font-size: 16px; }","<bold>"..mensagem.."</bold><br><br>Festeiro(a): "..identity.name.." "..identity.firstname)
        SetTimeout(70000,function()
            vRPclient.removeDiv(-1,"festinha")
        end)
    end
end)

RegisterCommand('congelar',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") then
        if args[1] then
            local nplayer = vRP.getUserSource(parseInt(args[1]))
            if nplayer then
                TriggerClientEvent('Congelar', nplayer, source)
                TriggerClientEvent("Notify",source,"sucesso","Você congelou o id <b>" ..args[1].. "<b>.") 
            end
        else
            TriggerClientEvent('Congelar', source)
            TriggerClientEvent("Notify", source, "sucesso", "Você se congelou")
        end
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- /VEHS
-----------------------------------------------------------------------------------------------------------------------------------------
vRP._prepare("MB/get_vehicles","SELECT vehicle FROM vrp_user_vehicles WHERE user_id = :user_id")
vRP._prepare("MB/get_detido","SELECT * FROM vrp_user_vehicles WHERE user_id = :user_id AND vehicle = :vehicle")
vRP._prepare("MB/get_maxcars","SELECT COUNT(vehicle) as quantidade FROM vrp_user_vehicles WHERE user_id = :user_id")

function getVehicleInfo(vehicle)
    return nationcfg.getVehicleInfo(vehicle)
end

local totalgaragem = 5

RegisterCommand('vehs',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if user_id then
		local menu = {name = "Veiculos"}
		local vehicles = vRP.query("MB/get_vehicles",{ user_id = user_id })
		for k,v in pairs(vehicles) do
			menu[v.vehicle] = {function(source,choice)
				local detido = vRP.query('MB/get_detido',{user_id = user_id, vehicle = v.vehicle})

				typevehicle = getVehicleInfo(v.vehicle).tipo
				if typevehicle ~= "exclusive" and typevehicle ~= "import" then
					if detido[1].detido == 0 then
						vRP.closeMenu(source)
						transVehicle(source,v.vehicle)
					else
						TriggerClientEvent('Notify',source,'negado',"Veículo roubado ou detido pela policia, acione a seguradora.")
					end
				else
					TriggerClientEvent('Notify',source,'negado',"Veíclos VIP não podem ser transferidos!.")
				end

			end}vRP.openMenu(source,menu)
		end
	end
end)

function transVehicle(source,vehicle)
	local user_id = vRP.getUserId(source)
	local id_target = tonumber(vRP.prompt(source,"Qual o passaporte do comprador?",""))
	local src_target = vRP.getUserSource(id_target)
	local identity = vRP.getUserIdentity(vRP.getUserId(source))
	if user_id ~= id_target then
		if src_target then
			if checkMaxVehicles(src_target,source) then
				local value_target = tonumber(vRP.prompt(source,"Qual o valor que deseja vender?",""))
				if value_target > 0 then
					PaymentNewVehicle(value_target,id_target,vehicle,identity,source)
				else
					TriggerClientEvent('Notify',source,'aviso',"O valor precisa ser maior que R$0")
					return
				end
			end
		else
			TriggerClientEvent('Notify',source,'aviso',"Pessoa não encontrada")
			return
		end
	else
		TriggerClientEvent('Notify',source,'aviso',"Você não pode vender carros para voce mesmo")
		return
	end
end


vRP._prepare("vRP/transfer_vehicle","UPDATE vrp_user_vehicles SET user_id = :newId WHERE vehicle = :vehicle AND user_id = :oldId")

function PaymentNewVehicle(valor,id,vehicle,identity,source)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(vRP.getUserId(source))
	if id then
		local ok = vRP.request(vRP.getUserSource(id), "Deseja pagar R$"..vRP.format(parseInt(valor)).." para comprar o veiculo "..vehicle.." de "..identity.name.." "..identity.firstname..".",10)
		if ok then
			if vRP.tryPayment(id,valor) then
				vRP.giveMoney(user_id,valor)

				vRP.execute("vRP/transfer_vehicle",{newId = id, vehicle = vehicle, oldId = user_id})

				local data = vRP.getSData("custom:u"..vRP.getUserId(source).."veh_"..vehicle)
 		 	    local custom = json.decode(data)
 				vRP.setSData("custom:u"..id.."veh_"..vehicle, json.encode(custom))
 				vRP.setSData("custom:u"..vRP.getUserId(source).."veh_"..vehicle, json.encode())

				TriggerClientEvent('Notify',vRP.getUserSource(id),'sucesso',vehicle.." Foi entregue em sua garagem!")
				TriggerClientEvent('Notify',source,'sucesso','Você recebeu R$'..vRP.format(parseInt(valor)).." pela venda de seu veiculo!")
			else
				TriggerClientEvent('Notify',vRP.getUserSource(id),'aviso',"Você não tem dinheiro para realizar a compra!")
				TriggerClientEvent('Notify',source,'aviso',"O comprador não possui dinheiro suficiente para esta compra!")
			end
		end
	end
end

function checkMaxVehicles(src,psrc)
	local tuser_id = vRP.getUserId(src)
	
	local totalv = vRP.query("MB/get_maxcars",{ user_id = tuser_id })

	if vRP.hasPermission(tuser_id,"bronze.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 0 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	elseif vRP.hasPermission(tuser_id,"prata.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 2 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	elseif vRP.hasPermission(tuser_id,"ouro.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 4 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	elseif vRP.hasPermission(tuser_id,"platina.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 6 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	elseif vRP.hasPermission(tuser_id,"diamante.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 9 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end	
	elseif vRP.hasPermission(tuser_id,"esmeralda.permissao") then
		if parseInt(totalv[1].quantidade) >= totalgaragem + 20 then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	else
		if parseInt(totalv[1].quantidade) >= totalgaragem then
			TriggerClientEvent("Notify",psrc,"aviso","A pessoa atingiu o número máximo de veículos na garagem.")
			return
		end
	end
	return true
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- LIMBO
-----------------------------------------------------------------------------------------------------------------------------------------
--[[
RegisterCommand('limbo',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
        if user_id then
            local fcoords = vRP.prompt(source,"Digite SIM para sair do limbo!(Digite: SIM)","")
            if string.lower(fcoords) == "sim" then
                vRPclient.teleport(source,298.63,-577.36,43.13)
                TriggerClientEvent("Notify",source,"sucesso","Você saiu do limbo!")
            end
			local parAmount = vRP.getUsersByPermission("ems.permissao")
            if parseInt(#parAmount) > 1 then
				TriggerClientEvent("Notify",source,"negado","Existe paramédicos em serviço")
            end
        elseif vRPclient.getHealth(source) <= 101 then
                vRP.updateThirst(user_id,100)
                vRP.updateHunger(user_id,100)
               vCLIENT.teleportLimbo(source)
        end
end)
]]
-----------------------------------------------------------------------------------------------------------------------------------------
-- REPARAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('reparar',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if not vRPclient.isInVehicle(source) then
		local vehicle = vRPclient.getNearestVehicle(source,7)
		if vRP.hasPermission(user_id,"mecanico.permissao") then
			TriggerClientEvent('cancelando',source,true)
			vRPclient._playAnim(source,false,{{"mini@repair","fixing_a_player"}},true)
			TriggerClientEvent("progress",source,30000,"reparando")
			SetTimeout(30000,function()
				TriggerClientEvent('cancelando',source,false)
				TriggerClientEvent('reparar',source,vehicle)
				vRPclient._stopAnim(source,false)
			end)
		else
			if vRP.tryGetInventoryItem(user_id,"repairkit",1) then
				TriggerClientEvent('cancelando',source,true)
				vRPclient._playAnim(source,false,{{"mini@repair","fixing_a_player"}},true)
				TriggerClientEvent("progress",source,30000,"reparando")
				SetTimeout(30000,function()
					TriggerClientEvent('cancelando',source,false)
					TriggerClientEvent('reparar',source,vehicle)
					vRPclient._stopAnim(source,false)
				end)
			else
				TriggerClientEvent("Notify",source,"negado","Precisa de um <b>Kit de Reparos</b> para reparar o veículo.")
			end
		end
	else
		TriggerClientEvent("Notify",source,"negado","Precisa estar próximo ou fora do veículo para efetuar os reparos.")
	end
end)

local cooldown1 = 0

function cdown()
Citizen.CreateThread(function()
	while cooldown1 >= 1 do
		Citizen.Wait(1000)
		if cooldown1 > 0 then
			cooldown1 = cooldown1 - 1
		end
	end
end)
end

RegisterCommand('fixvip',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if not vRPclient.isInVehicle(source) then
		local vehicle = vRPclient.getNearestVehicle(source,7)
		if vRP.hasPermission(user_id,"fixvip.permissao") then
			if cooldown1 < 1 then
			TriggerClientEvent('cancelando',source,true)
			vRPclient._playAnim(source,false,{{"mini@repair","fixing_a_player"}},true)
			TriggerClientEvent("progress",source,5000,"reparando")
			SetTimeout(5000,function()
				TriggerClientEvent('cancelando',source,false)
				TriggerClientEvent('reparar',source,vehicle)
				cooldown1 = 120
		        cdown()	
				vRPclient._stopAnim(source,false)
			end)
		else
			TriggerClientEvent("Notify",source,"aviso","Aguarde "..cooldown1.." Segundos para usar novamente.")
		end	

		end
	else
		TriggerClientEvent("Notify",source,"negado","Precisa estar Fora do veículo para efetuar os reparos.")
	end
end)



RegisterServerEvent("tryreparar")
AddEventHandler("tryreparar",function(nveh)
	TriggerClientEvent("syncreparar",-1,nveh)
end)

-------------------

function src.checkpermcarregar()
	
    local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source, 5)
	local nhealth = vRPclient.getHealth(nplayer)
	local request = nil

    if user_id then
		if nplayer then
			
		if nhealth <= 105 then
			request = true
		else
			request = vRP.request(nplayer, 'Deseja aceitar ser carregado?', 5000)
		end

			if request then
				if vRP.getInventoryItemAmount(user_id,"cordas") >= 1 then
					return true
				else
					TriggerClientEvent("Notify",source,"Negado","Você não possui item <b>CORDAS</b>")
					return false
				end
			else
				TriggerClientEvent("Notify",source,"Negado","<b>Recusado</b>")
				return false
			end
		else
			TriggerClientEvent("Notify",source,"Negado","<b>Não há ninguém próximo!</b>")
			return false
		end
    end
end



---------------------------------------------------------------------------------
--  CARREGAR NO OMBRO------------------------------------------------------------
---------------------------------------------------------------------------------
RegisterServerEvent('cmg2_animations:sync')
AddEventHandler('cmg2_animations:sync', function(target, animationLib,animationLib2, animation, animation2, distans, distans2, height,targetSrc,length,spin,controlFlagSrc,controlFlagTarget,animFlagTarget)
    --print("got to srv cmg2_animations:sync")
    TriggerClientEvent('cmg2_animations:syncTarget', targetSrc, source, animationLib2, animation2, distans, distans2, height, length,spin,controlFlagTarget,animFlagTarget)
    --print("triggering to target: " .. tostring(targetSrc))
    TriggerClientEvent('cmg2_animations:syncMe', source, animationLib, animation,length,controlFlagSrc,animFlagTarget)
end)

RegisterServerEvent('cmg2_animations:stop')
AddEventHandler('cmg2_animations:stop', function(targetSrc)
    TriggerClientEvent('cmg2_animations:cl_stop', targetSrc)
end)

------------------------------------------------------------
-- CAVALINHO
----------------------------------------------------------------
RegisterServerEvent('cmg2_animations:sync')
AddEventHandler('cmg2_animations:sync', function(target, animationLib, animation, animation2, distans, distans2, height,targetSrc,length,spin,controlFlagSrc,controlFlagTarget,animFlagTarget)
	---print("got to srv cmg2_animations:sync")
	TriggerClientEvent('cmg2_animations:syncTarget', targetSrc, source, animationLib, animation2, distans, distans2, height, length,spin,controlFlagTarget,animFlagTarget)
	---print("triggering to target: " .. tostring(targetSrc))
	TriggerClientEvent('cmg2_animations:syncMe', source, animationLib, animation,length,controlFlagSrc,animFlagTarget)
end)

RegisterServerEvent('cmg2_animations:stop')
AddEventHandler('cmg2_animations:stop', function(targetSrc)
	TriggerClientEvent('cmg2_animations:cl_stop', targetSrc)
end)

------------------------------------------------------------
-- REFEM
----------------------------------------------------------------


RegisterServerEvent('cmg3_animations:sync')
AddEventHandler('cmg3_animations:sync', function(target, animationLib,animationLib2, animation, animation2, distans, distans2, height,targetSrc,length,spin,controlFlagSrc,controlFlagTarget,animFlagTarget,attachFlag)
	-- print("got to srv cmg3_animations:sync")
	-- print("got that fucking attach flag as: " .. tostring(attachFlag))
	TriggerClientEvent('cmg3_animations:syncTarget', targetSrc, source, animationLib2, animation2, distans, distans2, height, length,spin,controlFlagTarget,animFlagTarget,attachFlag)
	-- print("triggering to target: " .. tostring(targetSrc))
	TriggerClientEvent('cmg3_animations:syncMe', source, animationLib, animation,length,controlFlagSrc,animFlagTarget)
end)

RegisterServerEvent('cmg3_animations:stop')
AddEventHandler('cmg3_animations:stop', function(targetSrc)
	TriggerClientEvent('cmg3_animations:cl_stop', targetSrc)
end)



------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- DISCORD API
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
function src.CheckPlayers()
	return GetNumPlayerIndices()
end

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /SOCORRO
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


local timersocorro = 0

function cdown()
Citizen.CreateThread(function()
	while timersocorro >= 1 do
		Citizen.Wait(1000)
		if timersocorro > 0 then
			timersocorro = timersocorro - 1
		end
	end
end)
end


RegisterCommand('socorro',function(source)

	local source = source
	local user_id = vRP.getUserId(source)
	local medicos = vRP.getUsersByPermission("medico.permissao")

	if user_id then
		if #medicos < 1 then
			if timersocorro <= 0 then
				if vRPclient.isInComa(source) then
					if vRP.tryFullPayment(user_id,10000) then
								TriggerClientEvent("progress",source,5000,"revivendo")
								SetTimeout(5000,function()
									vRPclient.killGod(source)								
									timersocorro = 120
									cdown()
									TriggerClientEvent('Notify',source,'sucesso','Você foi reanimado.', 3000)
									TriggerClientEvent('Notify',source,'sucesso','Você pagou 10000 pelo tratamento', 3000)	
						end)
					else
						TriggerClientEvent('Notify',source,'negado','Dinheiro insuficiente. 10000', 3000)
					end
				else
					TriggerClientEvent('Notify',source,'negado','Você precisa estar desmaiado', 3000)
				end
			else
				TriggerClientEvent("Notify",source,"aviso","Aguarde "..timersocorro.." Segundos para usar novamente.")
			end
		else
			TriggerClientEvent('Notify',source,'negado','Há médicos em serviço', 3000)
		end
	end
end)

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SEQUESTRAR
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local totalSequestro = {}
RegisterCommand('sequestrar', function(source,args)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		local nplayer = vRPclient.getNearestPlayer(source,5)
		if nplayer then
			local mPlaca,mName,mNet,mPortaMalas,mPrice,mLock,_,_,mVeh = vRPclient.ModelName(source, 5)
			if mName and mVeh then
				if vRPclient.isMalas(nplayer) then
					vRPclient._setMalas(nplayer, false)
					TriggerClientEvent("Notify",source,"sucesso","Você retirou o jogador do porta malas.", 5)

					totalSequestro[mPlaca] = totalSequestro[mPlaca] - 1
					if totalSequestro[mPlaca] <= 0 then
						totalSequestro[mPlaca] = 0
					end
				else
					if totalSequestro[mPlaca] == nil then
						totalSequestro[mPlaca] = 0
					end

					if vRPclient.isHandcuffed(nplayer) and vRPclient.isCapuz(nplayer) then
						if totalSequestro[mPlaca] >= 1 then
							TriggerClientEvent("Notify",source,"sucesso","Veiculo Cheio...", 5)
							return
						end

						vRPclient._setMalas(nplayer, true)
						TriggerClientEvent("Notify",source,"sucesso","Você colocou o jogador no porta malas.", 5)

						totalSequestro[mPlaca] = totalSequestro[mPlaca] + 1
					else
						TriggerClientEvent("Notify",source,"aviso","A pessoa precisa estar algemada para colocar ou retirar do Porta-Malas.")
					end
				end
			end
		end
	end
end)

local totalSequestros = {}
RegisterServerEvent('target:sequestrar')
AddEventHandler('target:sequestrar', function()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then

		local nplayer = vRPclient.getNearestPlayer(source,5)
		if nplayer then

			local mPlaca,mName,mNet,mPortaMalas,mPrice,mLock,_,_,mVeh = vRPclient.ModelName(source, 5)
			if not mLock then

				if vRPclient.isHandcuffed(source) then
					return
				end

				if vRPclient.isMalas(nplayer) then

					vRPclient._setMalas(nplayer, false)
					TriggerClientEvent("Notify",source,"sucesso","Você retirou o jogador do porta malas.", 5)

						totalSequestros[mPlaca] = totalSequestros[mPlaca] - 1
					if totalSequestros[mPlaca] <= 0 then
						totalSequestros[mPlaca] = 0
					end
				else
					if totalSequestros[mPlaca] == nil then
						totalSequestros[mPlaca] = 0
					end

					if vRPclient.isHandcuffed(nplayer) then
						if totalSequestros[mPlaca] >= 1 then
							TriggerClientEvent("Notify",source,"sucesso","Veiculo Cheio...", 5)
							return
						end

						vRPclient._setMalas(nplayer, true)
						TriggerClientEvent("Notify",source,"sucesso","Você colocou o jogador no porta malas.", 5)

						totalSequestros[mPlaca] = totalSequestros[mPlaca] + 1
					else
						TriggerClientEvent("Notify",source,"aviso","A pessoa precisa estar algemada para colocar ou retirar do Porta-Malas.")
					end
				end
			end
		end
	end
end)

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKIN
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local totalVehicle = {}
RegisterCommand('trunkin', function(source,args)
	local user_id = vRP.getUserId(source)
	if user_id then
		local mPlaca,mName,mNet,mPortaMalas,mPrice,mLock,_,_,mVeh = vRPclient.ModelName(source, 5)

		if not mLock then
			if vRPclient.isHandcuffed(source) then
				return
			end
			
			if totalVehicle[mPlaca] == nil then
				totalVehicle[mPlaca] = 0
			end

			if not vRPclient.isInVehicle(source) then
				if vRPclient.isMalas(source) then
					vRPclient._setMalas(source, false)
					vCLIENT._updateTrunkIn(source, nil, false)
					TriggerClientEvent("Notify",source,"sucesso","Você saiu do porta malas.", 5)

					totalVehicle[mPlaca] = totalVehicle[mPlaca] - 1
					if totalVehicle[mPlaca] <= 0 then
						totalVehicle[mPlaca] = 0
					end
				else
					if totalVehicle[mPlaca] >= 2 then
						TriggerClientEvent("Notify",source,"sucesso","Veiculo Cheio...", 5)
						return
					end

					vRPclient._setMalas(source, true)
					vCLIENT._updateTrunkIn(source, mVeh, true)
					TriggerClientEvent("Notify",source,"sucesso","Você entrou no porta malas.", 5)

					totalVehicle[mPlaca] = totalVehicle[mPlaca] + 1
				end
			end
		end
	end
end)

local totalVehicles = {}
RegisterServerEvent('target:trunkin')
AddEventHandler('target:trunkin', function()

	local user_id = vRP.getUserId(source)
	if user_id then
		local mPlaca,mName,mNet,mPortaMalas,mPrice,mLock,_,_,mVeh = vRPclient.ModelName(source, 5)

		if not mLock then
			if vRPclient.isHandcuffed(source) then
				return
			end

			if totalVehicles[mPlaca] == nil then
				totalVehicles[mPlaca] = 0
			end

			if not vRPclient.isInVehicle(source) then
				if vRPclient.isMalas(source) then
					vRPclient._setMalas(source, false)
					vCLIENT._updateTrunkIn(source, nil, false)
					TriggerClientEvent("Notify",source,"sucesso","Você saiu do porta malas.", 5)

						totalVehicles[mPlaca] = totalVehicles[mPlaca] - 1
					if totalVehicles[mPlaca] <= 0 then
						totalVehicles[mPlaca] = 0
					end
				else
					if totalVehicles[mPlaca] >= 2 then
						TriggerClientEvent("Notify",source,"sucesso","Veiculo Cheio...", 5)
						return
					end

					vRPclient._setMalas(source, true)
					vCLIENT._updateTrunkIn(source, mVeh, true)
					TriggerClientEvent("Notify",source,"sucesso","Você entrou no porta malas.", 5)

					totalVehicles[mPlaca] = totalVehicles[mPlaca] + 1
				end
			end
		end
	end
end)

RegisterServerEvent('target:cobrar')
AddEventHandler('target:cobrar', function()

	local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source, 3)
	local nuser_id = vRP.getUserId(nplayer)
	local valor = vRP.prompt(source, 'Qual valor deseja cobrar?', '')

	if user_id then
		if tonumber(valor) and tonumber(valor) >= 1 then
			TriggerClientEvent("Notify",source,"sucesso","Cobrança enviada.", 5)		
			local request = vRP.request(nplayer,"Deseja pagar a cobrança no valor de: R$ "..valor.."?",20)
			if request then
				if vRP.tryFullPayment(nuser_id,parseInt(valor)) then
					TriggerClientEvent("Notify",source,"sucesso","Cobrança feita, você recebeu R$ "..valor..".", 5)
					TriggerClientEvent("Notify",nplayer,"sucesso","Você pagou R$ "..valor..".", 5)
					vRP.giveMoney(user_id,parseInt(valor))
				else
					TriggerClientEvent("Notify",source,"negado","O cidadão não possui dinheiro suficiente.", 5)
					TriggerClientEvent("Notify",nplayer,"negado","Você não possui dinheiro suficiente.", 5)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Cobrança recusada.", 5)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Coloque um valor válido!.", 5)
		end
	end
end)









