--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: sv_amain.lua.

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
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local Tools = module("vrp","lib/Tools")
local nationcfg = module("vrp","cfg/nationcfg")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

src = {}
Tunnel.bindInterface("Kronnos_inventory",src)
Proxy.addInterface("Kronnos_inventory",src)

vCLIENT = Tunnel.getInterface("Kronnos_inventory")
vGARAGE = Tunnel.getInterface("nation_garages")

vCREATOR = Tunnel.getInterface("nation_creator")

local arena = Tunnel.getInterface("mirtin_arena")
local func = exports["vrp"]
local actived = {}
local delayGarmas = {}

-------------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local idgens = Tools.newIDGenerator()
local allItems = {}

local weebhook = {
	vehicles = {}
}

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE INVENTARIO PERSONAL
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local droplist = {}
local dropCooldown = {}

function src.Mochila()
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	if user_id then
		
		local inv = vRP.getInventory(user_id)
		local amountMoc = vRP.getMochilaAmount(user_id)
		if inv then 
			local inventory = {}
 
			for k,v in pairs(inv) do
				if allItems[v.item] then
					if (parseInt(v["amount"]) <= 0 or allItems[v.item] == nil) then
						vRP.removeInventoryItem(user_id,v.item,parseInt(v["amount"]))
					else
						v["amount"] = parseInt(v["amount"])
						v["name"] = allItems[v["item"]].name
						v["peso"] = allItems[v["item"]].weight
						v["index"] = allItems[v["item"]].tipo
						v["key"] = v["item"]
						v["slot"] = k
						inventory[k] = v
					end
				end
			end
			
			local org = vRP.getUserGroupByType(user_id,"org")
			if org == nil or org == "" then org = "Nenhum(a)" end

			return inventory,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id), { identity["name"].." "..identity["firstname"],user_id,identity["telefone"],identity["registro"], org }, amountMoc
		end
	end
end

function src.useItem(slot, amount)
    local source = source
    local user_id = vRP.getUserId(source)

    if user_id then
        local inv = vRP.getInventory(user_id)
        if inv then
            if not inv[tostring(slot)] or inv[tostring(slot)].item == nil then
                return
            end

            local item = inv[tostring(slot)].item
            local itemType = vRP.getItemType(item)

            if KronnosInventoryIsWeaponItem and KronnosInventoryIsWeaponItem(item, itemType) then
                KronnosInventoryUseWeapon(source, user_id, item, slot)
                return
            end

            if KronnosInventoryIsAmmoItem and KronnosInventoryIsAmmoItem(item) then
                if amount == nil or amount <= 0 then
                    amount = 1
                end

                KronnosInventoryUseAmmo(source, user_id, item, slot, amount)
                return
            end

            if itemType then
				local status,time = func:getCooldown(user_id, "inventario")
                if status then
					if amount == nil or amount <= 0 then
						amount = 1
					end
					
                        if itemType == "usar" then 
							func:setCooldown(user_id, "inventario", 2)
							
                            if item == "mochila" then
                                local maxMochila = {}
								maxMochila[user_id] = 3

                                if tonumber(maxMochila[user_id]) > tonumber(vRP.getMochilaAmount(user_id)) then
                                    if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
                                        vRP.addMochila(user_id)
                                        TriggerClientEvent( "Notify", source, "importante", "Você equipou a mochila, limite maximo de <b>(" .. vRP.getMochilaAmount(user_id) .. "/" .. maxMochila[user_id] .. ")</b> mochilas.", 5000 )
                                    end
                                else
                                    TriggerClientEvent( "Notify", source, "negado", "Você ja antigiu o limite maximo de <b>(" .. maxMochila[user_id] .. ")</b> mochilas.", 5000 )
                                end

                            elseif item == "scubagear" then
                                if not vCLIENT.checkScuba(source) then
                                    if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
                                        vCLIENT._setScuba(source, true)
                                    end
                                else
                                    TriggerClientEvent( "Notify", source, "negado", "Você ja possui uma scuba equipada, para retira-la /rscuba", 5000 )
                                end

							elseif item == "colete" then
								
								local source = source
								local user_id = vRP.getUserId(source)

                                if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
									vRPclient.setArmour(source,100)
                                end

							elseif item == "capuz" then
								
								if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
									local nplayer = vRPclient.getNearestPlayer(source, 5)
									if nplayer then
										local nuser_id = vRP.getUserId(nplayer)

										if vRPclient.isCapuz(nplayer) then
											vRPclient._setCapuz(nplayer, false)
											TriggerClientEvent( "Notify", source, "sucesso", "Você retirou o capuz desse jogador.", 5000 )
										else
											vRPclient._setCapuz(nplayer, true)
											TriggerClientEvent( "Notify", source, "sucesso", "Você colocou o capuz nesse jogador, para retirar use o item novamente.", 5000 )
										end

										vRP.sendLog("", "O USER_ID: "..user_id.. " Usou o Capuz no USER_ID: "..nuser_id)
									else
										TriggerClientEvent( "Notify", source, "negado", "Nenhum jogador proximo.", 5000 )
									end
								end
								
                            elseif item == "emptybottle" then
                                local status, style = vCLIENT.checkFountain(source)
                                if status then
                                    if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
                                        if style == "fountain" then
                                            vCLIENT._closeInventory(source)
                                            vRPclient._playAnim( source, false, {{"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}}, true )
                                        elseif style == "floor" then
                                            vCLIENT._closeInventory(source)
                                            vRPclient._playAnim( source, false, {{"amb@world_human_bum_wash@male@high@base", "base"}}, true )
                                        end

                                        TriggerClientEvent("progress", source, 10)
                                        func:setBlockCommand(user_id, 10)
                                        SetTimeout( 10000, function() vRP.giveInventoryItem(user_id, "water", 1, true) vRPclient._stopAnim(source, false) vCLIENT._updateInventory(source, "updateMochila") end )
                                    end
                                end
							elseif item == "maconha" then
								if not vCLIENT.isInDrug(source) then
									if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
										vRPclient._playAnim( source, true, {{"mp_player_int_uppersmoke", "mp_player_int_smoke"}}, true )
										
										vRPclient._playScreenEffect(source, "RaceTurbo", 30)
										vRPclient._playScreenEffect(source, "DrugsTrevorClownsFight", 30)
										vCLIENT._SetAnim(source, 30)
							
										SetTimeout(10000,function() vRPclient._stopAnim(source, false) TriggerClientEvent("inventory:useDrugs", source, item) end)
									end
								else
									TriggerClientEvent( "Notify", source, "negado", "Você ja está sobre um efeito de uma droga..", 5000 )
								end
							elseif item == "cocaina" then
								if not vCLIENT.isInDrug(source) then
									if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
							
										vRPclient._playAnim( source, true, {{"mp_player_int_uppersmoke", "mp_player_int_smoke"}}, true )
										
										vRPclient._playScreenEffect(source, "RaceTurbo", 30)
										vRPclient._playScreenEffect(source, "DrugsTrevorClownsFight", 30)
										vCLIENT._SetAnim(source, 30)
							
										SetTimeout(10000,function() vRPclient._stopAnim(source, false) TriggerClientEvent("inventory:useDrugs", source, item) end)
									end
								else
									TriggerClientEvent( "Notify", source, "negado", "Você ja está sobre um efeito de uma droga..", 5000 )
								end
							elseif item == "lsd" then
								if not vCLIENT.isInDrug(source) then
									if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
							
										vRPclient._playAnim( source, true, {{"mp_player_int_uppersmoke", "mp_player_int_smoke"}}, true )
										
										vRPclient._playScreenEffect(source, "RaceTurbo", 30)
										vRPclient._playScreenEffect(source, "DrugsTrevorClownsFight", 30)
										vCLIENT._SetAnim(source, 30)
							
										SetTimeout(10000,function() vRPclient._stopAnim(source, false) TriggerClientEvent("inventory:useDrugs", source, item) end)
									end
								else
									TriggerClientEvent( "Notify", source, "negado", "Você ja está sobre um efeito de uma droga..", 5000 )
								end
							elseif item == "colete" then
								
								local source = source
								local user_id = vRP.getUserId(source)
							
								if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
									vRPclient.setArmour(source,100)
								end
							

                            elseif item == "lockpick" then
								
								local vehicle,vnetid,placa,vname,lock,banned,trunk,model,street = vRPclient.vehList(source,7)
								local plateUser = vRP.getUserByRegistration(placa)
								local policiais = vRP.getUsersByPermission("policia.permissao")
								local plyCoords = GetEntityCoords(GetPlayerPed(source))
								local choice = math.random(1,20)
								local x,y,z = plyCoords[1],plyCoords[2],plyCoords[3]
								
								if plateUser then
									if lock then
										vCLIENT._closeInventory(source)
								
										Wait(1000)
										vCLIENT._startAnimHotwired(source)
										
											local finished = vRPclient.taskBar(source, 2500, math.random(7, 15))
											if finished then
												local finished = vRPclient.taskBar(source, 2500, math.random(7, 15))
												if finished then
													local finished = vRPclient.taskBar(source, 2500, math.random(7, 15))
													if finished then
								
															TriggerEvent("setPlateEveryone",placa)
															TriggerEvent("nation:tryLockVehicle",(vnetid))
															TriggerClientEvent("vrp_sound:source", source, "lock", 0.1)
															TriggerClientEvent( "Notify", source, "negado", "Você destrancou o veiculo, cuidado a policia foi acionada.", 10000 )
														
								
													for l,w in pairs(policiais) do
														local player = vRP.getUserSource(w)
														if player then 
															TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = 'Roubo a veículo', code = "QRU", title = 'Notificação', x = x, y = y, z = z, rgba = {255,0,0,1} })
														end
													end
													
														vRP.sendLog("LOCKPICK", "**sucess** O [ID: " .. user_id .. "] Roubou o veiculo " .. model .. "(ID:" .. plateUser .. ") nas nas cordenadas: " .. x .. "," .. y .. "," .. z )
													
														if choice <= 10 then
															vRP.tryGetInventoryItem(user_id, "lockpick", 1)
															TriggerClientEvent( "Notify", source, "negado", "Lockpick quebrou.", 10000 )
														end
													end
												end
											end
								
										--	exports['vrp']:alertPolice({ x = x, y = y, z = z, blipID = 161, blipColor = 63, blipScale = 0.5, time = 20, code = "911", title = "Veiculo Roubado (" .. mModel .. ")", name = "Um novo registro de tentativa de roubo de veiculo, Modelo: " .. mModel .. " Placa: " .. plate .. ". "})
											vRPclient._stopAnim(source, false)
											vCLIENT._updateInventory(source, "updateMochila")
										
									else
										TriggerClientEvent( "Notify", source, "negado", "Este veiculo ja esta destracando.", 1000 )
									end
								else
									TriggerClientEvent( "Notify", source, "negado", "Este veiculo não pode ser roubado.", 10000 )
								end								
								
                            elseif item == "repairkit2" then
                                if not vRPclient.isInVehicle(source) then
                                    local vehicle = vRPclient.getNearestVehicle(source, 7)
									if vRP.tryGetInventoryItem(user_id, "repairkit2", 1, true, slot)--[[ or vRP.hasPermission(user_id, "perm.bennys") ]]then
										vRPclient._playAnim( source, false, {{"mini@repair", "fixing_a_player"}}, true )
										TriggerClientEvent("progress",source,10000,"reparando veículo")
										TriggerClientEvent('cancelando',source,true)
										func:setBlockCommand(user_id, 35)
										SetTimeout(10000,function()
											TriggerClientEvent("reparar", source, vehicle)
											vRPclient._stopAnim(source, false)
											TriggerClientEvent('cancelando',source,false)
											TriggerClientEvent( "Notify", source, "sucesso", "Você reparou o veiculo.", 5000 )
										end)
									end
                                else
                                    TriggerClientEvent( "Notify", source, "negado", "Precisa estar próximo ou fora do veículo para efetuar os reparos.", 5000 )
                                end

							elseif item == "pneus" then
                                if not vRPclient.isInVehicle(source) then
                                    local vehicle = vRPclient.getNearestVehicle(source, 7)
									if vRP.tryGetInventoryItem(user_id, "pneus", 1, true, slot) then
										vRPclient._playAnim(source,false,{{"anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer"}},true)
										TriggerClientEvent("progress",source,10000,"reparando pneu")
										TriggerClientEvent('cancelando',source,true)
										func:setBlockCommand(user_id, 15)
										SetTimeout(10000,function()
												TriggerClientEvent('repararpneus',source,vehicle)
												vRPclient._stopAnim(source, false)
												TriggerClientEvent('cancelando',source,false)
												TriggerClientEvent( "Notify", source, "sucesso", "Você reparou o pneu do veiculo.", 5000 )
											end)
									end
                                else
                                    TriggerClientEvent( "Notify", source, "negado", "Precisa estar próximo ou fora do veículo para efetuar os reparos.", 5000 )
                                end

                           --[[ elseif item == "algemas" then
                                local nplayer = vRPclient.getNearestPlayer(source, 3)
                                if nplayer then
									if not vCLIENT.checkAnim(nplayer) then
										TriggerClientEvent("Notify",source,"importante","O jogador não está rendido.", 5000)
										return
									end

                                    if not vRPclient.isHandcuffed(nplayer) then
                                        if vRP.tryGetInventoryItem(user_id, "algemas", 1, true, slot) then
                                            vRP.giveInventoryItem(user_id, "chave_algemas", 1, true)
                                            vCLIENT._arrastar(nplayer, source)
                                            vRPclient._playAnim( source, false, {{"mp_arrest_paired", "cop_p2_back_left"}}, false )
                                            vRPclient._playAnim( nplayer, false, {{"mp_arrest_paired", "crook_p2_back_left"}}, false )
                                            SetTimeout(3500,function()
                                                    vRPclient._stopAnim(source, false)
                                                    vRPclient._toggleHandcuff(nplayer)
                                                    vCLIENT._arrastar(nplayer, source)
                                                    TriggerClientEvent("vrp_sound:source", source, "cuff", 0.1)
                                                    TriggerClientEvent("vrp_sound:source", nplayer, "cuff", 0.1)
                                                    vRPclient._setHandcuffed(nplayer, true)
                                                end)
                                        else
                                            TriggerClientEvent( "Notify", source, "negado", "Você não possui algemas.", 5000 )
                                        end
                                    end
                                else
                                    TriggerClientEvent("Notify", source, "negado", "Nenhum jogador proximo.", 5000)
                                end]]
                            elseif item == "chave_algemas" then
                                local nplayer = vRPclient.getNearestPlayer(source, 3)
                                if nplayer then
                                    if vRPclient.isHandcuffed(source) then
                                        if vRP.tryGetInventoryItem(user_id, "chave_algemas", 1, true, slot) then
                                            vRP.giveInventoryItem(user_id, "algemas", 1, true)
                                            TriggerClientEvent("vrp_sound:source", source, "uncuff", 0.4)
                                            TriggerClientEvent("vrp_sound:source", nplayer, "uncuff", 0.4)
                                            vRPclient._setHandcuffed(nplayer, false)
                                        else
                                            TriggerClientEvent( "Notify", source, "negado", "Você não possui chave de algemas.", 5000 )
                                        end
                                    end
                                else
                                    TriggerClientEvent("Notify", source, "negado", "Nenhum jogador proximo.", 5000)
                                end
																
							elseif item == "portearma" then

								local user_id = vRP.getUserId(source)
								local identity = vRP.getUserIdentity(user_id)
								
								vCLIENT._closeInventory(source)

								Wait(500)
								
								vRP._prepare("mamute_setgunlicense","UPDATE vrp_user_identities SET gunlicense = @gunlicense WHERE user_id = @user_id ")
								
								if user_id then
									if identity.gunlicense < 1 then
										local request = vRP.request(source,"Deseja usar o item porte de armas agora?",1000)
										if request then  
							
											vRP.execute("mamute_setgunlicense", {
												user_id = parseInt(user_id),
												gunlicense = 1
											})
											vRP.tryGetInventoryItem(user_id, item, 1,true)
											TriggerClientEvent('Notify', source,'sucesso','Você agora tem porte de armas no RG!',5000)
										end
									else
										TriggerClientEvent('Notify', source,'negado','Você já possui porte de armas!',5000)
									end
								end
							elseif item == "bisturi" then
								vCLIENT._closeInventory(source)

								Wait(500)

								if vRP.request(source, "Deseja resetar seu personagem agora?", 30) then
									local user_id = vRP.getUserId(source)
									vCREATOR._startCreator(source)
									vRP.tryGetInventoryItem(user_id, item, 1,true)
								end
							end
                        end
							
						if itemType == "usarVIP" then
							if item == "alterarplaca" then
								local vehicle = vRPclient.getNearestVehicle(source,4)
								local plate,mName,mNetVeh = vRPclient.ModelName(source, 4)
								local PlacaID = vRP.getUserByRegistration(plate)

								if tonumber(PlacaID) == tonumber(user_id) then
									if plate then
										vCLIENT._closeInventory(source)

										Wait(500)
										local placa = vRP.prompt(source, "Digite sua placa: (MAX 7) (EXEMPLO: THA0001)", "")
										if placa ~= nil and placa ~= "" and placa and string.len(placa) == 7 then
											if checkPlate(placa) then
												if vRP.request(source, "Tem certeza que deseja alterar a placa do seu veiculo para <b>"..placa.."</b> ?", 5000) then
													if vRP.tryGetInventoryItem(user_id,item,1, true, slot) then
														exports['bm_module']:deleteVehicle(source, vehicle)
														vRP.execute("vRP/update_plate",{ user_id = user_id, veiculo = mName, placa = placa })
														vRP.updatePlate(placa, user_id)
														
														TriggerClientEvent("Notify",source,"sucesso","Você alterou a placa do seu veiculo para: <b> "..placa.." </b>.", 15)
													end
												end
											else
												TriggerClientEvent("Notify",source,"negado","Esta placa ja existe", 5000)
											end
										else
											TriggerClientEvent("Notify",source,"negado","Digite a placa correta. (EXEMPLO: THA0001)", 5000)
										end
									else
										TriggerClientEvent("Notify",source,"negado","Nenhum veiculo proximo.", 5000)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Este veiculo nao pertence a você", 5000)
								end
							elseif item == "alterarrg" then
								vCLIENT._closeInventory(source)
								Wait(500)
								local numero = vRP.prompt(source, "Digite o numero: (MAX 6) (EXEMPLO: ABC123)", "")
								if numero ~= nil and numero ~= "" and numero and string.len(numero) == 6 then
									if checkRG(numero) then
										if vRP.request(source, "Tem certeza que deseja alterar seu rg para <b>"..numero.."</b> ?", 5000) then
											if vRP.tryGetInventoryItem(user_id,item,1, true, slot) then
												vRP.updateIdentity(user_id)
												vRP.execute("vRP/update_registro",{ user_id = user_id, registro = numero })
												TriggerClientEvent("Notify",source,"sucesso","Você trocou o seu rg para <b>"..numero.."</b>, aguarde a cidade reiniciar para alteração ser feita.", 5000)
											end
										end
									else
										TriggerClientEvent("Notify",source,"negado","Este rg ja existe.", 5000)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Digite o rg correto. (EXEMPLO: ABC123)", 5000)
								end
							elseif item == "alterartelefone" then
								vCLIENT._closeInventory(source)
								Wait(500)
								local numero = vRP.prompt(source, "Digite o numero: (MAX 6) (EXEMPLO: 123456)", "")
								if tonumber(numero) ~= nil and numero ~= "" and tonumber(numero) and string.len(numero) == 6 then
									numero = formatNumber(numero)
									if checkNumber(numero) then
										if vRP.request(source, "Tem certeza que deseja alterar o numero de telefone para <b>"..numero.."</b> ?", 5000) then
											if vRP.tryGetInventoryItem(user_id,item,1, true, slot) then
												vRP.execute("vRP/update_number",{ user_id = user_id, telefone = numero })
												TriggerClientEvent("Notify",source,"sucesso","Você trocou o numero de telefone para <b>"..numero.."</b>, aguarde a cidade reiniciar para alteração ser feita.", 15)
											end
										end
									else
										TriggerClientEvent("Notify",source,"negado","Este numero de telefone ja existe.", 5000)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Digite o numero de telefone correto. (EXEMPLO: 123456)", 5000)
								end
							end
						end

							-- Armas ficam no sistema nativo do GTA; municao e tratada antes dos usos comuns.

						if itemType == "beber" then
							func:setCooldown(user_id, "inventario", 5)

							local fome,sede = vRP.itemFood(item)
							if item == "energetico" then
								local src = source
								if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then

									local tempo_energetico = 60 -- Tempo em segundos

									actived[user_id] = true

									vRPclient._CarregarObjeto(src,"amb@world_human_drinking@beer@male@idle_a","idle_a","prop_energy_drink",49,28422)
									
									TriggerClientEvent("progress",source,10000)
				
									SetTimeout(10000,function()

										actived[user_id] = nil

										-- Evento antigo do inventário (mantive para não quebrar speed boost se tiver)
										TriggerClientEvent('energeticos',source,true)

										-- [NOVO] AVISA A HUD QUE A ENERGIA É INFINITA
										TriggerClientEvent("hud:setEnergy", source, tempo_energetico) 

										vRPclient._stopAnim(source,false)
										vRP.varyThirst(user_id,-100)
										vRP.varyHunger(user_id,0)

										vRPclient._DeletarObjeto(src)

										TriggerClientEvent("Notify",source,"sucesso","Você bebeu um energético.")
										TriggerClientEvent("Notify",source,"importante","Efeito do energético irá passar em: "..tempo_energetico.." Segundos!.")

										SetTimeout(tempo_energetico*1000,function()
											TriggerClientEvent('energeticos',source,false)
											TriggerClientEvent("Notify",source,"importante","O efeito do energético passou.")
										end)
									end)
								end
							elseif vRP.tryGetInventoryItem(user_id, item, amount, true, slot) then
								TriggerClientEvent("progress",source, 10000)
								play_drink(source, item, 10*amount)
								SetTimeout((10*amount)*1000, function()
									vRP.varyThirst(user_id, tonumber(sede)*amount)
									if item == "water" then
										vRP.giveInventoryItem(user_id, "emptybottle", amount, true)
									end
								end)
							end
						end

						--if itemType == "beber" then
						--	func:setCooldown(user_id, "inventario", 5000)
--
						--	local fome,sede = vRP.itemFood(item)
						--	if vRP.tryGetInventoryItem(user_id, item, amount, true, slot) then
						--		TriggerClientEvent("progress",source, 10*amount)
						--		play_drink(source, item, 10*amount)
						--		SetTimeout((10*amount)*1000, function()
						--			vRP.varyThirst(user_id, tonumber(sede)*amount)
						--			if item == "energetico" then
						--				TriggerClientEvent("Notify",source,"sucesso","Energetico utilizado com sucess.", 5000)
						--				vCLIENT._setEnergetico(source, true)
				--
						--				SetTimeout(30*1000, function() 
						--					TriggerClientEvent("Notify",source,"negado","O Efeito do energetico acabou.", 5000)
						--					vCLIENT._setEnergetico(source, false)
						--				end)
						--			elseif item == "water" then
						--				vRP.giveInventoryItem(user_id, "emptybottle", amount, true)
						--			end
						--		end)
						--	end
						--end

						if itemType == "comer" then
							func:setCooldown(user_id, "inventario", 5)
							local fome,sede = vRP.itemFood(item)

							TriggerClientEvent("progress",source, 10000)
							play_eat(source, item, 10*amount)
				
							if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
								SetTimeout((10*amount), function() vRP.varyHunger(user_id, tonumber(fome)*amount) end)
							end
				
							vCLIENT._updateInventory(source)
							vCLIENT._updateDrop(source)
						end

						if itemType == "bebera" then
							local fome,sede = vRP.itemFood(item)
							func:setCooldown(user_id, "inventario", 10*amount)

							TriggerClientEvent("progress",source, 10000,"Bebendo")
							play_drink(source, item, 10*amount)
				
							if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
								SetTimeout(15*1000, function()
									vRPclient._playScreenEffect(source, "RaceTurbo", 60*amount)
									vRPclient._playScreenEffect(source, "DrugsTrevorClownsFight", 60*amount)
									vCLIENT._SetAnim(source, amount)
								end)
							end
						end

						if itemType == "remedio" then
							func:setCooldown(user_id, "inventario", 5)
							local source = source
							local vidaplayer = vRPclient.getHealth(source)

							if item == "bandagem" or "cataflan" or "cicatricure" or "paracetamol" or "dipirona" or "fluoxetina" or "dorflex" or "coumadin" or "luftal"  or "riopan" or "rivotril" or "clozapina" or ""   then
								if vidaplayer <= 200 then
									if vRP.tryGetInventoryItem(user_id, item, 1, true, slot) then
											vRPclient._CarregarObjeto(source,"amb@world_human_clipboard@male@idle_a","idle_c","v_ret_ta_firstaid",49,60309)
											TriggerClientEvent("progress",source, 15000,"Usando Remedio")
											SetTimeout(15*1000, function()
												vRPclient._DeletarObjeto(source)
												vCLIENT._useBandagem(source)
												TriggerClientEvent( "Notify", source, "importante", "Você utilizou o Remedio, não tome nenhum tipo de dano para não ser cancelada..", 6000 )
											end)				
									end
								else
									TriggerClientEvent( "Notify", source, "importante", "Só pode ser usado com menos da metade da saúde!", 6000 )
								end
									
							end

						end

                        vCLIENT._updateInventory(source, "updateMochila")
                else
                    TriggerClientEvent( "Notify", source, "negado", "Aguarde <b>" .. time .. " segundo(s)</b> para utilizar isso novamente.", 5000 )
                end
            end
        end
    end
end

function src.droparItem(slot,amount)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		local status,time = func:getCooldown(user_id, "drop")

		if GetPlayerRoutingBucket(source) ~= 0 then
			TriggerClientEvent( "Notify", source, "negado", "Você não pode item agora.", 6000 )
			return
		end

		if status then
			func:setCooldown(user_id, "drop", 2)

			local inv = vRP.getInventory(user_id)
			if inv then
				if not inv[tostring(slot)] or inv[tostring(slot)].item == nil then
					return
				end

				local itemName = inv[tostring(slot)].item
				if vRP.tryGetInventoryItem(user_id,itemName, parseInt(amount), true, slot) then
					vRPclient._playAnim(source,true,{{"pickup_object","pickup_low"}},false)
					src.createDropItem(itemName,parseInt(amount),source)
					vCLIENT._updateInventory(source, "updateMochila")

					vRP.sendLog("DROPAR", "O ID "..user_id.." dropou o item "..vRP.getItemName(itemName).." na quantidade de "..amount.."x.")
				end
			end
		else
			TriggerClientEvent( "Notify", source, "negado", "Aguarde <b>" .. time .. " segundo(s)</b> para utilizar isso novamente.", 6000 )
		end
	end
end

function src.pegarItem(id, slot, amount)
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        print("[DEBUG] Tentando pegar item. ID Drop: "..tostring(id).." | User: "..user_id) -- DEBUG

        local status, time = func:getCooldown(user_id, "pegar")
        
        -- Removida verificação de bucket para teste
        -- if GetPlayerRoutingBucket(source) ~= 0 then
        --     TriggerClientEvent("Notify", source, "negado", "Você não pode pegar item agora.", 6000)
        --     return
        -- end

        if status then
            func:setCooldown(user_id, "pegar", 2)

            if droplist[id] == nil then
                print("[DEBUG] Erro: DropList ID é nulo.") -- DEBUG
                return
            end
            
            if dropCooldown[id] then
                return
            end
            dropCooldown[id] = true

            -- PROTEÇÃO DE PESO E ITEM
            local itemNome = tostring(droplist[id].item)
            local pesoItem = vRP.getItemWeight(itemNome)
            
            if pesoItem == nil then
                print("[DEBUG] AVISO: Item sem peso cadastrado: "..itemNome)
                pesoItem = 0.5 -- Peso padrão de emergência
            end

            print("[DEBUG] Calculando peso: "..itemNome.." | Peso: "..pesoItem.." | Qtd: "..amount) -- DEBUG

            if vRP.computeInvWeight(user_id) + (pesoItem * parseInt(amount)) <= vRP.getInventoryMaxWeight(user_id) then
                dropCache = droplist[id]

                if (droplist[id].count - amount) >= 1 then 
                    vCLIENT._removeDrop(-1, id)
                    local newamount = droplist[id].count - amount
                    src.createDropItem(droplist[id].item, newamount, source)
                    droplist[id] = nil
                    idgens:free(id)
                else
                    vCLIENT._removeDrop(-1, id)
                    droplist[id] = nil
                    idgens:free(id)
                end

                if itemNome == "dinheiro" then
                    vRP.giveInventoryItem(user_id, itemNome, parseInt(amount), true)
                else
                    vRP.giveInventoryItem(user_id, itemNome, parseInt(amount), true, slot)
                end
                
                print("[DEBUG] Sucesso! Item entregue ao jogador.") -- DEBUG
                
                -- ATUALIZAÇÃO FORÇADA
                vCLIENT._updateInventory(source, "updateMochila")
                TriggerClientEvent("itensNotify", source, { "recebeu", itemNome, vRP.format(parseInt(amount)) })
            else
                print("[DEBUG] Erro: Mochila cheia.") -- DEBUG
                TriggerClientEvent("Notify", source, "negado", "Mochila cheia.", 6000)
            end

            dropCooldown[id] = nil
        else
            TriggerClientEvent("Notify", source, "negado", "Aguarde <b>" .. time .. " segundo(s)</b>.", 6000)
        end
    end
end
function src.sendItem(item,slot,amount)
	local source = source
    local user_id = vRP.getUserId(source)
	if user_id then
		local status,time = func:getCooldown(user_id, "enviar")
		if GetPlayerRoutingBucket(source) ~= 0 then
			TriggerClientEvent( "Notify", source, "negado", "Você não enviar item agora.", 6000 )
			return
		end

		if status then
			func:setCooldown(user_id, "enviar", 60)

			if amount == nil or amount <= 0 then
				amount = vRP.getInventoryItemAmount(user_id, item)
			end

			local nplayer = vRPclient.getNearestPlayer(source, 3)
			if nplayer then
				local nuser_id = vRP.getUserId(nplayer)
				if vRP.computeInvWeight(nuser_id)+vRP.getItemWeight(tostring(item))*parseInt(amount) <= vRP.getInventoryMaxWeight(nuser_id) then

					if item == "dinheiro" or item == "dinheirosujo" then

						if amount >= 15000000 then
							vRP.setBanned(user_id, true)
							DropPlayer(source, "VAI TOMAR NO CU E METE O PÉ PORRA, SAI DAQUI!")
							vRP.sendLog("ENVIAR", "@everyone | O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id.." (SUSPEITO HACK)")
						elseif amount >= 500000 then
							if vRP.tryGetInventoryItem(user_id, item, parseInt(amount), true, slot) then 

								vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
								vRP.giveInventoryItem(nuser_id, item, parseInt(amount), true)
								vRPclient._playAnim(nplayer,true,{{"mp_common","givetake1_a"}},false)
								vRP.sendLog("ENVIAR", "@everyone | O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id..".")
							end
						else
							if vRP.tryGetInventoryItem(user_id, item, parseInt(amount), true, slot) then 
								vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
								vRP.giveInventoryItem(nuser_id, item, parseInt(amount), true)
								vRPclient._playAnim(nplayer,true,{{"mp_common","givetake1_a"}},false)
								vRP.sendLog("ENVIAR", "O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id..".")
							end
						end
						
					elseif item == "WEAPON_PISTOL_MK2" or item == "WEAPON_SPECIALCARBINE_MK2" or item == "WEAPON_ASSAULTRIFLE_MK2" then

							if amount >= 9 then
								if vRP.tryGetInventoryItem(user_id, item, parseInt(amount), true, slot) then 
	
								vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
								vRP.giveInventoryItem(nuser_id, item, parseInt(amount), true)
								vRPclient._playAnim(nplayer,true,{{"mp_common","givetake1_a"}},false)
								vRP.sendLog("ENVIAR", "@everyone | O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id..".")
								end
							else
								if vRP.tryGetInventoryItem(user_id, item, parseInt(amount), true, slot) then 
									vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
									vRP.giveInventoryItem(nuser_id, item, parseInt(amount), true)
									vRPclient._playAnim(nplayer,true,{{"mp_common","givetake1_a"}},false)
									vRP.sendLog("ENVIAR", "O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id..".")
								end
							end

					elseif vRP.tryGetInventoryItem(user_id, item, parseInt(amount), true, slot) then
						vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
						vRP.giveInventoryItem(nuser_id, item, parseInt(amount), true)
						vRPclient._playAnim(nplayer,true,{{"mp_common","givetake1_a"}},false)
						vRP.sendLog("ENVIAR", "O ID "..user_id.." enviou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x para o id "..nuser_id..".")
					end


				else
					TriggerClientEvent( "Notify", source, "negado", "Mochila do jogador cheia.", 5)
				end 

				vCLIENT._updateInventory(nplayer, "updateMochila")
				vCLIENT._updateInventory(source, "updateMochila")
			else
				TriggerClientEvent( "Notify", source, "negado", "Nenhum jogador proximo.", 6000 )
			end
		else
			TriggerClientEvent( "Notify", source, "negado", "CALMA AI PO, ESPERE UM POUCO PARA ENVIAR OUTRO ITEM | TEMPO:"..time.."!", 6000 )
		end
	end
end

function src.updateSlot(itemName, slot, target, targetName, targetamount, amount)
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        local inv = vRP.getInventory(user_id)
        if inv then
            local slotStr = tostring(slot)
            local targetStr = tostring(target)
            
            -- Se o slot de origem não tiver o item, cancela
            if not inv[slotStr] or inv[slotStr].item ~= itemName then return end
            
            local itemOrigem = inv[slotStr]
            local amountMover = parseInt(amount)
            if amountMover <= 0 or amountMover > itemOrigem.amount then 
                amountMover = itemOrigem.amount 
            end

            -- RESTRITIVO: Só permite mover se o slot de destino estiver VAZIO
            if inv[targetStr] == nil then
                if vRP.tryGetInventoryItem(user_id, itemOrigem.item, amountMover, false, slotStr) then
                    vRP.giveInventoryItem(user_id, itemOrigem.item, amountMover, false, targetStr)
                end
            else
                -- Se o slot de destino estiver ocupado, não faz nada (o item volta para a origem no client)
                TriggerClientEvent("Notify", source, "negado", "Este slot já está ocupado.")
                -- Força atualização do inventário para o player ver o item voltando
                vRPclient._updateInventory(source)
            end
        end
    end
end

function src.checkPermission(permission)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.hasPermission(user_id, permission) then
			return true
		end
	end
end

function checkPlate(plate)
	local rows = vRP.query("vRP/getPlate", {placa = plate} ) or nil
	if not rows[1] then
		return true
	end
end

function checkNumber(numero)
	local rows = vRP.query("vRP/getNumber", {telefone = numero} ) or nil
	if not rows[1] then
		return true
	end
end

function checkRG(numero)
	local rows = vRP.query("vRP/getRegistro", {registro = numero} ) or nil
	if not rows[1] then
		return true
	end
end

function formatNumber(n)
	local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
	return left..(num:reverse():gsub('(%d%d%d)','%1-'):reverse())..right
end

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE INVENTARIO DE VEICULOS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local openedVehicle = {}
local userVehicleOppened = {}
local dataVehicle = {}

function src.openVehicles(plate,name)
	plate = plate:gsub(" ", "")

	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	local amountMoc = vRP.getMochilaAmount(user_id)

	if user_id then
		if plate and name then
			if openedVehicle[plate] == user_id then
				local inv = vRP.getInventory(user_id)
				local myInventory = {}
				if inv then
					for k,v in pairs(inv) do
						if allItems[v["item"]] then
							v["amount"] = parseInt(v["amount"])
							v["name"] = allItems[v["item"]].name
							v["peso"] = allItems[v["item"]].weight
							v["index"] = allItems[v["item"]].tipo
							v["key"] = v["item"]
							v["slot"] = k
							myInventory[k] = v
						end
					end
				end

				if dataVehicle[plate..":"..name] == nil then
					local nuser_id = vRP.getUserByRegistration(plate)
					if nuser_id then
						local rows = vRP.query("vRP/get_portaMalas",{ user_id = parseInt(nuser_id), vehicle = string.lower(name) }) or {}
						if #rows > 0 then
							local malas = json.decode(rows[1].portamalas) or {}
							dataVehicle[plate..":"..name] = { malas,name,plate,false }
						else
							local rows = vRP.getSData("tmpChest:"..name.."_"..plate)
							dataVehicle[plate..":"..name] = { json.decode(rows) or {}, name, plate,true }
						end
					else
						local rows = vRP.getSData("tmpChest:"..name.."_"..plate)
						dataVehicle[plate..":"..name] = { json.decode(rows) or {}, name, plate,true }
					end
				end

				local myVehicle = {}
				local weight = 0.0
				if dataVehicle[plate..":"..name] then
					for k,v in pairs(dataVehicle[plate..":"..name][1]) do
						if allItems[v["item"]] then
							myVehicle[k] = {
								["amount"] = parseInt(v["amount"]),
								["name"] = allItems[v["item"]].name,
								["peso"] = allItems[v["item"]].weight,
								["index"] = allItems[v["item"]].tipo,
								["key"] = v["item"],
								["slot"] = k
							}

							weight = weight + (allItems[v["item"]].weight*parseInt(v["amount"]))
						end
					end
				end

				if not weebhook.vehicles[user_id] then
					weebhook.vehicles[user_id] = ""
				end

				return myInventory,myVehicle,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id),weight,nationcfg.getVehicleTrunk(name),{identity.name.." "..identity.firstname,user_id}, { plate,nationcfg.getVehicleModel(name) },amountMoc
			else
				vCLIENT._closeInventory(source)
			end
			
		end
	end
end

function src.colocarVehicle(item,amount,slot,plate,name)
	plate = plate:gsub(" ", "")
	
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id and plate then
		if GetPlayerPing(source) > 0 then
			if item == "dinheiro" then
				TriggerClientEvent( "Notify", source, "negado", "Você não pode fazer isso com esse item.", 5000 )
				return
			end

			if openedVehicle[plate] and openedVehicle[plate] == user_id and dataVehicle[plate..":"..name][1] ~= nil then
				if vRP.computeItemsWeight(dataVehicle[plate..":"..name][1])+vRP.getItemWeight(item)*parseInt(amount) <= nationcfg.getVehicleTrunk(name) then
					if vRP.tryGetInventoryItem(user_id, item, amount, true) then
						dataVehicle[plate..":"..name][1][tostring(slot)] =  { amount = amount, item = item }
						weebhook.vehicles[user_id] = weebhook.vehicles[user_id].. "\nCOLOCOU: "..vRP.getItemName(item).." "..amount.." x"
					end
				else
					TriggerClientEvent( "Notify", source, "negado", "Porta malas cheio.", 5000 )
				end
			else
				vCLIENT._closeInventory(source)
			end
		end
	end

end

function src.retirarVehicle(item,amount,slot,target,plate,name)
	plate = plate:gsub(" ", "")

	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if GetPlayerPing(source) > 0 then
			if plate then
				if openedVehicle[plate] and dataVehicle[plate..":"..name] and openedVehicle[plate] == user_id and dataVehicle[plate..":"..name][1][tostring(slot)] then
					local itemChest = dataVehicle[plate..":"..name][1][tostring(slot)].item
                    
                    -- [CORREÇÃO] Proteção contra item nulo e peso nulo
                    if itemChest then
                        local pesoItem = vRP.getItemWeight(tostring(itemChest)) or 0
                        
                        if vRP.computeInvWeight(user_id)+pesoItem*parseInt(amount) <= vRP.getInventoryMaxWeight(user_id) then
                            if itemChest == "dinheiro" then
                                vRP.giveInventoryItem(user_id, itemChest, amount, true, vRP.getItemInSlot(user_id, "dinheiro", target))
                            else
                                vRP.giveInventoryItem(user_id, itemChest, amount, true, target)
                            end

                            dataVehicle[plate..":"..name][1][tostring(slot)].amount = dataVehicle[plate..":"..name][1][tostring(slot)].amount - amount
                            if dataVehicle[plate..":"..name][1][tostring(slot)].amount <= 0 then
                                dataVehicle[plate..":"..name][1][tostring(slot)] = nil
                            end

                            if weebhook.vehicles[user_id] then
                                weebhook.vehicles[user_id] = weebhook.vehicles[user_id].. "\nRETIROU: "..vRP.getItemName(itemChest).." "..amount.."x "
                            end
                            
                            -- [CORREÇÃO] Força atualização visual da mochila
                            vCLIENT._updateInventory(source, "updateMochila") 
                        else
                            TriggerClientEvent( "Notify", source, "negado", "Mochila cheia.", 5000 )
                        end
                    end
				else
					vCLIENT._closeInventory(source)
				end
			end
		end
	end
end

function src.updateVehicleSlots(itemName, slot, target, targetName, targetamount, amount, plate, name)
	local source = source
	local user_id = vRP.getUserId(source)
	local plate = string.gsub(plate, " ","")

	if user_id and plate then
		if openedVehicle[plate] == user_id then
			if amount == nil or amount <= 0 then 
				amount = 1 
			end

			if targetamount == nil or targetamount <= 0 then 
				targetamount = 1
			end

			if itemName ~= targetName then
				dataVehicle[plate..":"..name][1][tostring(slot)].amount = dataVehicle[plate..":"..name][1][tostring(slot)].amount - amount
				dataVehicle[plate..":"..name][1][tostring(target)] = { amount = amount, item = itemName }

				if itemName and targetName then
					dataVehicle[plate..":"..name][1][tostring(slot)] = { amount = targetamount, item = targetName }
				end

				if dataVehicle[plate..":"..name][1][tostring(slot)].amount <= 0 then
					dataVehicle[plate..":"..name][1][tostring(slot)] = nil
				end

				if dataVehicle[plate..":"..name][1][tostring(target)].amount <= 0 then
					dataVehicle[plate..":"..name][1][tostring(target)] = nil
				end
				
				else
					dataVehicle[plate..":"..name][1][tostring(slot)].amount = dataVehicle[plate..":"..name][1][tostring(slot)].amount - amount
					if dataVehicle[plate..":"..name][1][tostring(target)] then
						dataVehicle[plate..":"..name][1][tostring(target)].amount = dataVehicle[plate..":"..name][1][tostring(target)].amount + amount
					else
						dataVehicle[plate..":"..name][1][tostring(target)] = { amount = amount, item = itemName }
					end

					if dataVehicle[plate..":"..name][1][tostring(slot)].amount <= 0 then
						dataVehicle[plate..":"..name][1][tostring(slot)] = nil
					end

					if dataVehicle[plate..":"..name][1][tostring(target)].amount <= 0 then
						dataVehicle[plate..":"..name][1][tostring(target)] = nil
					end
				end
		else
			vCLIENT._closeInventory(source)
		end

	end
end

function src.checkVehicleOpen(plate)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		local mPlaca,mName = vRPclient.ModelName(source, 5)
		local nuser_id = vRP.getUserByRegistration(mPlaca)

			local plate = string.gsub(plate, " ","")
			if openedVehicle[plate] == nil then
				openedVehicle[plate] = user_id
				userVehicleOppened[user_id] = plate
				return true
			else
				TriggerClientEvent("Notify",source,"negado","Este porta malas ja esta sendo utilizado por outra pessoa.", 5000)
			end
	end
end

function src.setVehicleClose(plate, name)
	local source = source
	local user_id = vRP.getUserId(source)
	local plate = string.gsub(plate, " ","")
	if user_id then
		if weebhook.vehicles[user_id] then
			Log("", "```prolog\n[USER_ID]: "..user_id.." [VEICULO]: "..name.." [PLACA]: "..plate.."\n\n[ACOES]: "..weebhook.vehicles[user_id].."```")
		end
		
		weebhook.vehicles[user_id] = nil
		openedVehicle[plate] = nil
		userVehicleOppened[user_id] = nil
	end
end

function save_vehicles_chest()
	local count = 0

	for k in pairs(dataVehicle) do
		local nuser_id = vRP.getUserByRegistration(dataVehicle[k][3])
		if nuser_id then
			if not dataVehicle[k][4] then
				if openedVehicle[dataVehicle[k][3]] == nil then
					vRP.execute("vRP/update_portaMalas",{ user_id = nuser_id, vehicle = dataVehicle[k][2], portamalas = json.encode(dataVehicle[k][1]) })
					dataVehicle[k] = nil
					count = count + 1
				end
			else
				if openedVehicle[dataVehicle[k][3]] == nil then
					vRP.setSData("tmpChest:"..dataVehicle[k][2].."_"..dataVehicle[k][3], json.encode(dataVehicle[k][1]))
					dataVehicle[k] = nil
					count = count + 1
				end
			end
		else
			if openedVehicle[dataVehicle[k][3]] == nil then
				vRP.setSData("tmpChest:"..dataVehicle[k][2].."_"..dataVehicle[k][3], json.encode(dataVehicle[k][1]))
				dataVehicle[k] = nil
				count = count + 1
			end
		end
	end

	if count > 0 then
		--print("^1[INVENTARIO] ^0Total de porta malas salvo(s): ^1"..count)
	end

	SetTimeout(10*1000,save_vehicles_chest)
end

function Log(webhook,message)
    if webhook ~= "none" then
        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
    end
end



----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE INVENTARIO DE FACTOPMS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local openedOrg = {}
local userOrgOppened = {}
local dataOrgChest = {}

function src.openOrgChest(id,org,maxbau)
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if user_id then
		local amountMoc = vRP.getMochilaAmount(user_id)

		if openedOrg[org] == user_id then
			local inv = vRP.getInventory(user_id)
			local myInventory = {}
			if inv then
				for k,v in pairs(inv) do
					if allItems[v["item"]] then
						if v.amount > 0 then
							v["amount"] = parseInt(v["amount"])
							v["name"] = allItems[v["item"]].name
							v["peso"] = allItems[v["item"]].weight
							v["index"] = allItems[v["item"]].tipo
							v["key"] = v["item"]
							v["slot"] = k

							myInventory[k] = v
						end
					end
				end
			end

			if dataOrgChest[org] == nil then
				local rows = vRP.getSData("orgChest:"..org)
				dataOrgChest[org] = { json.decode(rows) or {} }
			end

			local myOrgChest = {}
			local weight = 0.0
			for k,v in pairs(dataOrgChest[org][1]) do
				if allItems[v["item"]] then
					myOrgChest[k] = {
						["amount"] = parseInt(v["amount"]),
						["name"] = allItems[v["item"] ].name,
						["peso"] = allItems[v["item"] ].weight,
						["index"] = allItems[v["item"] ].tipo,
						["key"] = v["item"],
						["slot"] = k
					}

					weight = weight + (allItems[v["item"]].weight*parseInt(v["amount"]))
				end
			end 

			return myInventory,myOrgChest,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id),weight,maxbau,{identity["name"].." "..identity["firstname"],user_id}, { id,org },amountMoc
		else
			vCLIENT._closeInventory(source)
		end
	end
end

function src.colocarOrgChest(item,amount,slot, org, maxBau, id)
	local source = source
	local user_id = vRP.getUserId(source)

	if user_id and org then
		if openedOrg[org] == user_id then
			if item == "dinheiro" then
				TriggerClientEvent( "Notify", source, "negado", "Você não pode fazer isso com esse item.", 6000 )
				return
			end

			if vRP.computeItemsWeight(dataOrgChest[org][1])+vRP.getItemWeight(item)*parseInt(amount) <= maxBau then
				if vRP.tryGetInventoryItem(user_id, item, amount, true) then
					dataOrgChest[org][1][tostring(slot)] =  { amount = amount, item = item }
					
					if cfg.chestOrgs[id] then
						if cfg.chestOrgs[id].weebhook ~= nil then
							vRP.sendLog(cfg.chestOrgs[id].weebhook, "```css\n["..org.."]\n"..os.date("[%d/%m/%Y] [%X]").." O (ID: "..user_id..") colocou o item ("..vRP.getItemName(item).. " " ..amount.."x)```")
						end
					end
				end
			else
				TriggerClientEvent( "Notify", source, "negado", "Bau cheio.", 6000 )
			end
		else
			vCLIENT._closeInventory(source)
		end
	end

end

function src.retirarOrgChest(item,amount,slot,target, org, id)
	local source = source
	local user_id = vRP.getUserId(source)

	if user_id then
			if openedOrg[org] == user_id and dataOrgChest[org][1][tostring(slot)] then
				local itemChest = dataOrgChest[org][1][tostring(slot)].item
				if vRP.computeInvWeight(user_id)+vRP.getItemWeight(tostring(itemChest))*parseInt(amount) <= vRP.getInventoryMaxWeight(user_id) then
					if itemChest == "dinheiro" then
						vRP.giveInventoryItem(user_id, itemChest, amount, true, vRP.getItemInSlot(user_id, "dinheiro", target))
					else
						vRP.giveInventoryItem(user_id, itemChest, amount, true, target)
					end

					dataOrgChest[org][1][tostring(slot)].amount = dataOrgChest[org][1][tostring(slot)].amount - amount
					if dataOrgChest[org][1][tostring(slot)].amount <= 0 then
						dataOrgChest[org][1][tostring(slot)] = nil
					end

				if cfg.chestOrgs[id] then
					if cfg.chestOrgs[id].weebhook ~= nil then
							vRP.sendLog(cfg.chestOrgs[id].weebhook, "```css\n["..org.."]\n"..os.date("[%d/%m/%Y] [%X]").." O (ID: "..user_id..") retirou o item ("..vRP.getItemName(itemChest).. " " ..amount.."x)```")
					end
				end
			else
				TriggerClientEvent( "Notify", source, "negado", "Mochila cheia.", 6000 )
			end
		else
			vCLIENT._closeInventory(source)
		end
	end
	
end

function src.updateOrgSlots(itemName, slot, target, targetName, targetamount, amount, org)
	local source = source
	local user_id = vRP.getUserId(source)

	if user_id and org then
		if openedOrg[org] == user_id then
			if amount == nil or amount <= 0 then 
				amount = 1 
			end

			if targetamount == nil or targetamount <= 0 then 
				targetamount = 1
			end

			if itemName ~= targetName then
				if dataOrgChest[org] ~= nil then
					dataOrgChest[org][1][tostring(slot)].amount = dataOrgChest[org][1][tostring(slot)].amount - amount
					dataOrgChest[org][1][tostring(target)] = { amount = amount, item = itemName }

					if itemName and targetName then
						dataOrgChest[org][1][tostring(slot)] = { amount = targetamount, item = targetName }
					end

					if dataOrgChest[org][1][tostring(slot)].amount <= 0 then
						dataOrgChest[org][1][tostring(slot)] = nil
					end

					if dataOrgChest[org][1][tostring(target)].amount <= 0 then
						dataOrgChest[org][1][tostring(target)] = nil
					end
				end
				else
					dataOrgChest[org][1][tostring(slot)].amount = dataOrgChest[org][1][tostring(slot)].amount - amount
					if dataOrgChest[org][1][tostring(target)] then
						dataOrgChest[org][1][tostring(target)].amount = dataOrgChest[org][1][tostring(target)].amount + amount
					else
						dataOrgChest[org][1][tostring(target)] = { amount = amount, item = itemName }
					end

				if dataOrgChest[org][1][tostring(slot)].amount <= 0 then
					dataOrgChest[org][1][tostring(slot)] = nil
				end

				if dataOrgChest[org][1][tostring(target)].amount <= 0 then
					dataOrgChest[org][1][tostring(target)] = nil
				end
			end

		else
			vCLIENT._closeInventory(source)
		end
	end
end

function src.checkOrgOpen(permission, org)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.hasPermission(user_id, permission) then
			if openedOrg[org] == nil then
				openedOrg[org] = user_id
				userOrgOppened[user_id] = org
	
				return true
			else
				TriggerClientEvent("Notify",source,"negado","Este bau ja esta sendo utilizado por outra pessoa.", 3)
			end
		end
	end
end

function src.setOrgClose(org)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		openedOrg[org] = nil
		userOrgOppened[user_id] = nil
	end
end

function save_org_chest()
	for k in pairs(dataOrgChest) do
		if openedOrg[k] == nil then
			vRP.setSData("orgChest:"..k, json.encode(dataOrgChest[k][1]))
			dataOrgChest[k] = nil
		end
	end

	SetTimeout(60*1000,save_org_chest)
end

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- INVENTARIO HOUSE
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local openedHouseChest = {}
local userHouseOppened = {}
local dataHouseChest = {}

function src.openHouseChest(id, home, maxBau)
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if user_id then
		local amountMoc = vRP.getMochilaAmount(user_id)

		if openedHouseChest[id] == user_id then
			local inv = vRP.getInventory(user_id)
			local myInventory = {}
			if inv then
				for k,v in pairs(inv) do
					if allItems[v["item"]] then
						v["amount"] = parseInt(v["amount"])
						v["name"] = allItems[v["item"]].name
						v["peso"] = allItems[v["item"]].weight
						v["index"] = allItems[v["item"]].tipo
						v["key"] = v["item"]
						v["slot"] = k

						myInventory[k] = v
					end
				end
			end

			if dataHouseChest[id] == nil then
				local rows = vRP.getSData("houseChest:" .. id)
				dataHouseChest[id] = { json.decode(rows) or {}, houseID, maxBau }
			end

			local myHouseChest = {}
			local weight = 0.0
			for k,v in pairs(dataHouseChest[id][1]) do
				if allItems[v["item"]] then
					myHouseChest[k] = {
						["amount"] = parseInt(v["amount"]),
						["name"] = allItems[v["item"]].name,
						["peso"] = allItems[v["item"]].weight,
						["index"] = allItems[v["item"]].tipo,
						["key"] = v["item"],
						["slot"] = k
					}
					weight = weight + (allItems[v["item"]].weight*parseInt(v["amount"]))
				end
			end 

			return myInventory,myHouseChest,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id),weight,dataHouseChest[id][3] + 0.0,{identity.name.." "..identity.firstname,user_id}, { home },amountMoc
		else
			TriggerClientEvent("Notify",source,"negado","Este bau ja esta sendo utilizado por outra pessoa.", 5000)
			vCLIENT._closeInventory(source)
		end
	end
end

function src.colocarHousehest(item,amount,slot, id)
	local source = source
	local user_id = vRP.getUserId(source)

	if user_id and id then
		if openedHouseChest[id] == user_id or vRP.hasPermission(user_id, "developer.permissao") then
			if item == "dinheiro" then
				TriggerClientEvent( "Notify", source, "negado", "Você não pode fazer isso com esse item.", 5000 )
				return
			end

			if vRP.computeItemsWeight(dataHouseChest[id][1])+vRP.getItemWeight(item)*parseInt(amount) <= dataHouseChest[id][3] + 0.0 then
				if vRP.tryGetInventoryItem(user_id, item, amount, true) then
					dataHouseChest[id][1][tostring(slot)] =  { amount = amount, item = item }
				end

				vRP.sendLog("BAUCASAS", "** COLOCOU ** O ID "..user_id.." colocou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x da propriedade "..id.." ")
			else
				TriggerClientEvent( "Notify", source, "negado", "Bau cheio.", 5000 )
			end
		else
			vCLIENT._closeInventory(source)
		end
	end

end

function src.retirarHouseChest(item,amount,slot,target, id)
	local source = source
	local user_id = vRP.getUserId(source)

	if user_id then
			if (openedHouseChest[id] == user_id or vRP.hasPermission(user_id, "admin.permissao")) and dataHouseChest[id][1][tostring(slot)] then
				local itemChest = dataHouseChest[id][1][tostring(slot)].item
				if vRP.computeInvWeight(user_id)+vRP.getItemWeight(tostring(itemChest))*parseInt(amount) <= vRP.getInventoryMaxWeight(user_id) then
					if itemChest == "dinheiro" then
						vRP.giveInventoryItem(user_id, itemChest, amount, true, vRP.getItemInSlot(user_id, "dinheiro", target))
					else
						vRP.giveInventoryItem(user_id, itemChest, amount, true, target)
					end

					dataHouseChest[id][1][tostring(slot)].amount = dataHouseChest[id][1][tostring(slot)].amount - amount
					if dataHouseChest[id][1][tostring(slot)].amount <= 0 then
						dataHouseChest[id][1][tostring(slot)] = nil
					end

				vRP.sendLog("BAUCASAS", "** COLOCOU ** O ID "..user_id.." colocou o item "..vRP.getItemName(item).." na quantidade de "..amount.."x da propriedade "..id.." ")
			else
				TriggerClientEvent( "Notify", source, "negado", "Mochila cheia.", 5000 )
			end
		else
			vCLIENT._closeInventory(source)
		end
	end
	
end

function src.updateHouseSlots(itemName, slot, target, targetName, targetamount, amount, id)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id and id then
		if openedHouseChest[id] == user_id or vRP.hasPermission(user_id, "developer.permissao") then
			if amount == nil or amount <= 0 then 
				amount = 1 
			end

			if targetamount == nil or targetamount <= 0 then 
				targetamount = 1
			end

			if itemName ~= targetName then
				dataHouseChest[id][1][tostring(slot)].amount = dataHouseChest[id][1][tostring(slot)].amount - amount
				dataHouseChest[id][1][tostring(target)] = { amount = amount, item = itemName }

				if itemName and targetName then
					dataHouseChest[id][1][tostring(slot)] = { amount = targetamount, item = targetName }
				end

				if dataHouseChest[id][1][tostring(slot)].amount <= 0 then
					dataHouseChest[id][1][tostring(slot)] = nil
				end

				if dataHouseChest[id][1][tostring(target)].amount <= 0 then
					dataHouseChest[id][1][tostring(target)] = nil
				end
				
				else
					dataHouseChest[id][1][tostring(slot)].amount = dataHouseChest[id][1][tostring(slot)].amount - amount
					if dataHouseChest[id][1][tostring(target)] then
						dataHouseChest[id][1][tostring(target)].amount = dataHouseChest[id][1][tostring(target)].amount + amount
					else
						dataHouseChest[id][1][tostring(target)] = { amount = amount, item = itemName }
					end

					if dataHouseChest[id][1][tostring(slot)].amount <= 0 then
						dataHouseChest[id][1][tostring(slot)] = nil
					end

					if dataHouseChest[id][1][tostring(target)].amount <= 0 then
						dataHouseChest[id][1][tostring(target)] = nil
					end
				end
		else
			vCLIENT._closeInventory(source)
		end
	end
end

function src.checkHouseChest(id)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if openedHouseChest[id] == nil then
			openedHouseChest[id] = user_id
			userHouseOppened[user_id] = id
			return true
		else
			TriggerClientEvent("Notify",source,"negado","Este bau ja esta sendo utilizado por outra pessoa.", 5000)
		end
	end
end

function src.setHouseClose(id)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		openedHouseChest[id] = nil
		userHouseOppened[user_id] = nil
	end
end

function save_house_chest()
	local count = 0
	for k, v in pairs(dataHouseChest) do
		if openedHouseChest[k] == nil then
			vRP.setSData("houseChest:" .. k, json.encode(dataHouseChest[k][1]))
			dataHouseChest[k] = nil
			count = count + 1
		end
	end

	if count > 0 then
		print("^1[INVENTARIO] ^0Total de bau de casas salvo(s): ^1" .. count)
	end

	SetTimeout(20 * 1000, save_house_chest)
end
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE INVENTARIO REVISTAR
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local openedRevistar = {}

function src.openRevistar(nuser_id)
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	local nplayer = vRP.getUserSource(parseInt(nuser_id))
	if user_id then
		local amountMoc = vRP.getMochilaAmount(user_id)

		if nplayer then
			if openedRevistar[nuser_id] == user_id then
				local identity2 = vRP.getUserIdentity(nuser_id)

				local inv = vRP.getInventory(user_id)
				local myInventory = {}
				if inv then
					for k,v in pairs(inv) do
						if allItems[v["item"]] then
							v["amount"] = parseInt(v["amount"])
							v["name"] = allItems[v["item"]].name
							v["peso"] = allItems[v["item"]].weight
							v["index"] = allItems[v["item"]].tipo
							v["key"] = v["item"]
							v["slot"] = k

							myInventory[k] = v
						end
					end
				end

				local inv2 = vRP.getInventory(nuser_id)
				local myHouseChest = {}
				local weight = 0.0

				for k,v in pairs(inv2) do
					if allItems[v["item"]] then
						myHouseChest[k] = {
							["amount"] = parseInt(v["amount"]),
							["name"] = allItems[v["item"]].name,
							["peso"] = allItems[v["item"]].weight,
							["index"] = allItems[v["item"]].tipo,
							["key"] = v["item"],
							["slot"] = k
						}
						weight = weight + (allItems[v["item"]].weight*parseInt(v["amount"]))
					end
				end 
				return myInventory,myHouseChest,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id),weight,vRP.getInventoryMaxWeight(nuser_id),{identity["name"].." "..identity["firstname"],user_id}, { identity2.nome, identity2.sobrenome, nuser_id },amountMoc
			else
				vCLIENT._closeInventory(source)
			end

		end
	end
end

function src.checkOpenRevistar()

	local source = source
	local user_id = vRP.getUserId(source)
	local fnplayer = {}
	
	if user_id then
		local nplayer = vRPclient.getNearestPlayer(source, 5)
		local nuser_id = vRP.getUserId(nplayer)
		if nplayer then
			if not arena.inArena(source) then

					if openedRevistar[nuser_id] == nil then
						
						local nuser_id = vRP.getUserId(nplayer)
						local identitynu = vRP.getUserIdentity(nuser_id)
						fnplayer[user_id] = nplayer
						if not vRP.hasPermission(nuser_id,"policia.permissao") then
							if  vRP.hasPermission(user_id,"policia.permissao") and vRPclient.getHealth(nplayer) >= 102 then
								TriggerClientEvent("Notify",source,"sucesso","Iniciando revista...", 5000)
								TriggerClientEvent("Notify",nplayer,"negado","Você está sendo revistado...", 5000)
							
								local weapons = vRPclient.replaceWeapons(nplayer,{})
								for k,v in pairs(weapons) do
										vRP.giveInventoryItem(nuser_id, k, 1, true)
									if v.ammo > 0 then
										local weapon = string.gsub(k, "WEAPON_","AMMO_")
										vRP.giveInventoryItem(nuser_id, weapon, v.ammo, true)
									end
								end
								
								vCLIENT._updateWeapons(nplayer)
								vCLIENT._closeInventory(nplayer)
							
								return nuser_id
								
						elseif vRPclient.getHealth(nplayer) <= 102 then

				TriggerClientEvent("Notify",source,"sucesso","Iniciando revista...", 5000)
				TriggerClientEvent("Notify",nplayer,"negado","Você está sendo revistado...", 5000)
			
				local weapons = vRPclient.replaceWeapons(nplayer,{})
				for k,v in pairs(weapons) do
						vRP.giveInventoryItem(nuser_id, k, 1, true)
					if v.ammo > 0 then
						local weapon = string.gsub(k, "WEAPON_","AMMO_")
						vRP.giveInventoryItem(nuser_id, weapon, v.ammo, true)
					end
				end
				
				vCLIENT._updateWeapons(nplayer)
				vCLIENT._closeInventory(nplayer)
			
				return nuser_id

							else
								local policia = vRP.getUsersByPermission("policia.permissao")
								if #policia >= 0 then
									local h = vCLIENT.entityHeading(source)
									
									local request = nil

									if vRPclient.getHealth(nplayer) <= 105 then 
										request = true
									else 
										request = vRP.request(nplayer,"Solicitação de revista! Deseja cooperar?",60)
									end 

										if request then

											TriggerClientEvent("Notify",source,"sucesso","Iniciando revista...", 5000)
											TriggerClientEvent("Notify",nplayer,"negado","Você está sendo revistado...", 5000)
										
											local weapons = vRPclient.replaceWeapons(nplayer,{})
											for k,v in pairs(weapons) do
													vRP.giveInventoryItem(nuser_id, k, 1, true)
												if v.ammo > 0 then
													local weapon = string.gsub(k, "WEAPON_","AMMO_")
													vRP.giveInventoryItem(nuser_id, weapon, v.ammo, true)
												end
											end
											
											vCLIENT._updateWeapons(nplayer)
											vCLIENT._closeInventory(nplayer)
										
											return nuser_id
										else
											TriggerClientEvent("Notify",source,"negado","Revista negada! A pessoa não quer cooperar.",5000)
										end
									
								else
									TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso nesse momento.",5000)
								end
							end
						else
							TriggerClientEvent("Notify",source,"negado","Você não pode inspecionar o inventário de outros policiais.",5000)
						end
						

					else
						TriggerClientEvent("Notify",source,"negado","Este jogador ja esta sendo revistado por outra pessoa.", 5000)
					end
				
			else
				TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso aqui!.", 5000)
			end

		else
			TriggerClientEvent("Notify",source,"negado","Não há ninguem proximo.", 5000)
		end

		return false
	end
end 

function src.setRevistar(id, status)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if status then
			openedRevistar[id] = user_id
		else
			openedRevistar[id] = nil
		end
	end
end

local itensblock = {
	["algemas"] = true,
	["chave_algemas"] = true,
	["c4"] = true,
	--["bolsadinheiro"] = true,
	["masterpick"] = true,
	["pendrive"] = true,
	["furadeira"] = true,
	["lockpick"] = true,
	["m-aco"] = true,
	["m-capa_colete"] = true,
	["m-corpo_ak47_mk2"] = true,
	["m-corpo_g3"] = true,
	["m-corpo_machinepistol"] = true,
	["m-corpo_pistol_mk2"] = true,
	["m-corpo_shotgun"] = true,
	["m-corpo_smamute_mk2"] = true,
	["m-corpo_snspistol_mk2"] = true,
	["m-gatilho"] = true,
	["capsulas"] = true,
	["polvora"] = true,
	["pecadearma"] = true,
	["metal"] = true,
	["molas"] = true,
	["gatilho"] = true,
	["m-malha"] = true,
	["m-placametal"] = true,
	["m-tecido"] = true,
	["c-cobre"] = true,
	["c-ferro"] = true,
	["c-fio"] = true,
	["c-polvora"] = true,
	["l-alvejante"] = true,
	["folhamaconha"] = true,
	["maconha"] = true,
	["pastabase"] = true,
	["cocaina"] = true,
	["acidolsd"] = true,
	["body_armor"] = true,
	["capuz"] = true,
	["dinheirosujo"] = true,
	["scubagear"] = true,
	["relogioroubado"] = true,
	["colarroubado"] = true,
	["anelroubado"] = true,
	["brincoroubado"] = true,
	["pulseiraroubada"] = true,
	["carnedepuma"] = true,
	["carnedelobo"] = true,
	["carnedejavali"] = true,
	["lsd"] = true,
	["morfina"] = true,
	["heroina"] = true,
	["anfetamina"] = true,
	["metanfetamina"] = true,
	["tartaruga"] = true,
	["WEAPON_SNSPISTOL_MK2"] = true,
	["WEAPON_COMBATmamute_MK2"] = true,
	["AMMO_SNSPISTOL_MK2"] = true,
	["WEAPON_PISTOL_MK2"] = true,
	["WEAPON_GUSENBERG"] = true,
	["WEAPON_PISTOL50"] = true,
	["WEAPON_HEAVYPISTOL"] = true,
	["WEAPON_HATCHET"] = true,
	["AMMO_PISTOL_MK2"] = true,
	["WEAPON_COMBATPISTOL"] = true,
	["WEAPON_COMBATPDW"] = true,
	["AMMO_COMBATPISTOL"] = true,
	["WEAPON_MACHINEPISTOL"] = true,
	["AMMO_MACHINEPISTOL"] = true,
	["WEAPON_Smamute_MK2"] = true,
	["AMMO_Smamute_MK2"] = true,
	["WEAPON_SMG"] = true,
	["AMMO_SMG"] = true,
	["WEAPON_ASSAULTSMG"] = true,
	["AMMO_ASSAULTSMG"] = true,
	["WEAPON_SAWNOFFSHOTGUN"] = true,
	["AMMO_SAWNOFFSHOTGUN"] = true,
	["WEAPON_PUMPSHOTGUN_MK2"] = true,
	["AMMO_PUMPSHOTGUN_MK2"] = true,
	["WEAPON_ASSAULTRIFLE_MK2"] = true,
	["AMMO_ASSAULTRIFLE_MK2"] = true,
	["WEAPON_SPECIALCARBINE_MK2"] = true,
	["AMMO_SPECIALCARBINE_MK2"] = true,
	["WEAPON_CARBINERIFLE"] = true,
	["AMMO_CARBINERIFLE"] = true,
	["WEAPON_SPECIALCARBINE"] = true,
	["AMMO_SPECIALCARBINE"] = true,
	["WEAPON_STUNGUN"] = true,
	["WEAPON_PETROLCAN"] = true,
	["AMMO_PETROLCAN"] = true,
}

function src.retirarItemRevistar(id, item, target, amount, slot)
	local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRP.getUserSource(id)
	if user_id then
		if nplayer then
			if openedRevistar[id] == user_id then

				if vRP.hasPermission(user_id,"policia.permissao") or vRP.hasPermission(user_id,"perm.policiacivil") then
					if itensblock[item] ~= nil then
						TriggerClientEvent("Notify",source,"negado","Você não pode pegar esse item de bandidos.", 3)
						return
					end
				end

				if item == "WEAPON_STUNGUN" then
					TriggerClientEvent("Notify",source,"negado","Você não pode pegar esse item.", 3)
					return
				end

				if vRP.computeInvWeight(user_id)+vRP.getItemWeight(tostring(item))*parseInt(amount) <= vRP.getInventoryMaxWeight(user_id) then
					if vRP.tryGetInventoryItem(id, item, amount, true, slot) then
						if item == "dinheiro" then
							vRP.giveInventoryItem(user_id, item, amount, true, vRP.getItemInSlot(user_id, "dinheiro", target))
						else
							vRP.giveInventoryItem(user_id, item, amount, true, target)
						end

						vRP.sendLog("SAQUEAR", "O ID "..user_id.." saqueou o item "..vRP.getItemName(item).." na quantidade "..amount.."x do ID "..id..".")
					end
				else
					TriggerClientEvent( "Notify", source, "negado", "Mochila cheia.", 6000 )
				end
				
			else
				vCLIENT._closeInventory(source)
			end
		end
	end
end

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- NUIS CALLBACKS STORES
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local activeStores = {}

local function canUseStore(source, user_id, id)
	local store = cfg.stores[id]
	if not store then return false end

	local playerCoords = GetEntityCoords(GetPlayerPed(source))
	for i = 1, #cfg.storesLocs do
		local location = cfg.storesLocs[i]
		if location.type == id and #(playerCoords - location.coords) <= 10.0 then
			if location.perm and not vRP.hasPermission(user_id, location.perm) then
				return false
			end
			return true
		end
	end
	return false
end

function src.openStore(id)
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if user_id and canUseStore(source, user_id, id) then
		activeStores[source] = { id = id, expires = os.time() + 120 }
		local amountMoc = vRP.getMochilaAmount(user_id)
		local inv = vRP.getInventory(user_id)
		local myInventory = {}
		if inv then
			for k,v in pairs(inv) do
				if (parseInt(v["amount"]) <= 0 or allItems[v.item] == nil) then
					vRP.removeInventoryItem(user_id,v.item,parseInt(v["amount"]))
				else
					v["amount"] = parseInt(v["amount"])
					v["name"] = allItems[v["item"]].name
					v["peso"] = allItems[v["item"]].weight
					v["index"] = allItems[v["item"]].tipo
					v["key"] = v["item"]
					v["slot"] = k

					myInventory[k] = v
				end
			end
		end

		if cfg.stores[id] then
			local items = cfg.stores[id].items
			local myStore = {}
			for k,v in pairs(items) do
				if allItems[v.item] then
					v["name"] = allItems[v.item].name
					v["buyPrice"] = v.priceBuy
					v["sellPrice"] = v.priceSell
					v["key"] = v.item

					myStore[v.slot] = v
				end
			end

			return myInventory,myStore,vRP.computeInvWeight(user_id),vRP.getInventoryMaxWeight(user_id),0,9999,{identity["name"].." "..identity["firstname"],user_id}, { id },amountMoc
		end

	end
end

function src.buyStore(id, item, target, amount)
	local source = source
	local user_id = vRP.getUserId(source)
	amount = math.floor(tonumber(amount) or 0)
	target = math.floor(tonumber(target) or 0)
	local session = activeStores[source]
	if amount < 1 or amount > 100 or target < 1 or target > 100 then return end
	if user_id and session and session.id == id and session.expires >= os.time() and canUseStore(source, user_id, id) then
		if cfg.stores[id] then
			local items = cfg.stores[id].items
			if item and items[item] and items[item].priceBuy ~= nil then
				if vRP.computeInvWeight(user_id)+vRP.getItemWeight(tostring(item))*parseInt(amount) <= vRP.getInventoryMaxWeight(user_id) then
					if parseInt(items[item].priceBuy) == 0 or vRP.tryPayment(user_id, parseInt(items[item].priceBuy)*amount) then
						vRP.giveInventoryItem(user_id, item, amount, true, target)
						
						if parseInt(items[item].priceBuy)*amount > 0 then
							TriggerClientEvent( "Notify", source, "sucesso", "Você pagou <b>$ "..vRP.format(parseInt(items[item].priceBuy)*amount).."</b>.", 6000 )
						end
					else
						TriggerClientEvent( "Notify", source, "negado", "Você não possui dinheiro.", 6000 )
					end
				else
					TriggerClientEvent( "Notify", source, "negado", "Mochila cheia.", 6000 )
				end
			end
		end
	end
end

function src.sellStore(id, item, amount)
	local source = source
	local user_id = vRP.getUserId(source)
	amount = math.floor(tonumber(amount) or 0)
	local session = activeStores[source]
	if amount < 1 or amount > 100 then return end
	if user_id and session and session.id == id and session.expires >= os.time() and canUseStore(source, user_id, id) then
		if cfg.stores[id] then
			local items = cfg.stores[id].items
			local bonus = cfg.stores[id].bonus
			local dinheiro = cfg.stores[id].money

			if dinheiro == "limpo" then dinheiro = "dinheiro" elseif dinheiro == "sujo" then dinheiro = "dinheirosujo" else return end
			if item and items[item] and items[item].sellPrice ~= nil then 
				if vRP.tryGetInventoryItem(user_id, item, amount) then
					if bonus then
						vRP.giveInventoryItem(user_id, dinheiro, parseInt(items[item].sellPrice)*amount, true)
					else
						vRP.giveInventoryItem(user_id, dinheiro, parseInt(items[item].sellPrice)*amount, true)
					end
	
					vCLIENT._updateInventory(source, "updateStore")
				else
					TriggerClientEvent( "Notify", source, "negado", "Você não possui dinheiro.", 6000 )
				end
			 end
			 
		end
	end
end

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE DROPAR DROPAR ITEM
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
function src.createDropItem(item,count,source)
    local id = idgens:gen()
    local coords = GetEntityCoords(GetPlayerPed(source))

    droplist[id] = { item = item, count = count, x = coords[1], y = coords[2], z = coords[3], name = vRP.getItemName(item), key = item, index = vRP.getItemType(item), peso = vRP.getItemWeight(item) }
	vCLIENT._updateDrops(source,id,droplist[id]) 

	local nplayers = vRPclient.getNearestPlayers(source, 100)
	for k in pairs(nplayers) do
		vCLIENT._updateDrops(k, id,droplist[id]) 
	end
end

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES DE UTILIZAÇÃO DE ITENS INVENTARIO
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
function play_eat(source, tipo, segundos)
	local prop = ""
	-- COMIDAS
	if tipo == "pao" then
		prop = "prop_food_burg2"
	elseif tipo == "sanduiche" then
		prop = "prop_sandwich_01"
	elseif tipo == "pizza" then
		prop = "prop_pizza_slice_1"
	elseif tipo == "barrac" then
		prop = "prop_choc_meto"
	elseif tipo == "cachorroq" then
		prop = "prop_cs_hotdog_01"
	elseif tipo == "pipoca" then
		prop = "ng_proc_food_chips01b"
	elseif tipo == "donut" then
		prop = "prop_amb_donut"
	elseif tipo == "paoq" then
		prop = "prop_food_cb_nugets"
	elseif tipo == "marmita" then
		prop = "prop_taco_01"
	elseif tipo == "coxinha" then
		prop = "prop_food_cb_nugets"
	else
		prop = "prop_sandwich_01"
	end

	vRPclient._CarregarObjeto(source,"amb@code_human_wander_eating_donut@male@idle_a","idle_c",prop,49,28422)
	SetTimeout(segundos*1000, function() vRPclient._DeletarObjeto(source) end)
end

function play_drink(source, tipo, segundos)
	local prop = ""
	-- BEBIDAS
	if tipo == "energetico" then
		prop = "prop_energy_drink"
	elseif tipo == "water" then
		prop = "prop_ld_flow_bottle"
	elseif tipo == "cafe" then
		prop = "prop_fib_coffee"
	elseif tipo == "cocacola" then
		prop = "ng_proc_sodacan_01a" -- Lata eCola
	elseif tipo == "sucol" or tipo == "sucol2" then
		prop = "prop_food_bs_juice01" -- Copo de suco (Burger Shot)
	elseif tipo == "sprunk" then
		prop = "ng_proc_sodacan_01b" -- Lata verde

	-- BEBIDAS ALCOLICAS
	elseif tipo == "cerveja" or tipo == "skolb" then
		prop = "prop_amb_beer_bottle" -- Garrafa de cerveja
	elseif tipo == "whisky" or tipo == "absinto" then
		prop = "prop_drink_whisky" -- Copo de whisky
	elseif tipo == "vodka" then
		prop = "prop_vodka_bottle" -- Garrafa de vodka
	elseif tipo == "pinga" then
		prop = "p_whiskey_notop"
	elseif tipo == "corote" then
		prop = "prop_ld_flow_bottle" -- Corote é de plástico
	else
		prop = "prop_ld_flow_bottle"
	end
	
	vRPclient._CarregarObjeto(source,"amb@world_human_drinking@beer@male@idle_a","idle_a",prop,49,28422)
    SetTimeout(segundos*1000, function() vRPclient._DeletarObjeto(source) end)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rscuba', function(source,args)
	local user_id = vRP.getUserId(source)
    if user_id then
		local status,time = func:getCooldown(user_id, "rscuba")

        local ok = vRP.request(source, "Você deseja retirar a sua scuba?", 30)
        if ok and (GetEntityHealth(GetPlayerPed(source)) > 105) and status then
			func:setCooldown(user_id, "enviar", 5)

            if vCLIENT.checkScuba(source) then
                vCLIENT._setScuba(source, false)
                TriggerClientEvent("Notify",source,"negado","Você retirou sua scuba, não conseguimos recuperar ela houve um vazamento.", 5)
            else
                TriggerClientEvent("Notify",source,"negado","Você não possui scuba equipada.", 5)
            end
        end
	end
end)

-- RegisterCommand('reparar', function(source,args)
-- 	local user_id = vRP.getUserId(source)
--     if user_id then
-- 		if not vRPclient.isInVehicle(source) then
-- 			local vehicle = vRPclient.getNearestVehicle(source, 7)
-- 			if vRP.hasPermission(user_id, "perm.bennys") or vRP.hasPermission(user_id, "perm.mecanica") then
-- 				vRPclient._playAnim(source, false, {{"mini@repair", "fixing_a_player"}}, true )
-- 				TriggerClientEvent("progress", source, 30)
				
-- 				SetTimeout(30000,function()
-- 					TriggerClientEvent("reparar", source, vehicle)
-- 					vRPclient._stopAnim(source, false)
-- 					TriggerClientEvent( "Notify", source, "sucesso", "Você reparou o veiculo.", 6000 )
-- 				end)
-- 			end
-- 		else
-- 			TriggerClientEvent( "Notify", source, "negado", "Precisa estar próximo ou fora do veículo para efetuar os reparos.", 6000 )
-- 		end
-- 	end
-- end)

RegisterCommand('garmas', function(source,args)
    local user_id = vRP.getUserId(source)
    if user_id then
        local ok = vRP.request(source, "Você deseja guardar suas armas?", 30)
		local status, time = exports['vrp']:getCooldown(user_id, "garmas")
        if ok and GetEntityHealth(GetPlayerPed(source)) > 105 and status then
            exports['vrp']:setCooldown(user_id, "garmas", 10)

            if not vRP.checkPatrulhamento(user_id) then
                local weapons = vRPclient.replaceWeapons(source,{})
                local mensagem = ""
				delayGarmas[user_id] = os.time()
                vCLIENT._updateWeapons(source)

                for k,v in pairs(weapons) do
                    if k == "WEAPON_STUNGUN" or k == "WEAPON_PETROLCAN" then 
                        TriggerClientEvent("Notify",source,"negado","Não é possivel guardar <b>"..vRP.getItemName(k).."</b> na mochila..", 5)
                    else
                        vRP.giveInventoryItem(user_id, k, 1, true)

                        if v.ammo > 0 then
                            local ammo = string.gsub(k, "WEAPON_","AMMO_")
                            vRP.giveInventoryItem(user_id, ammo, v.ammo, true)
                        end
                        
                        if v.ammo > 0 then
                            mensagem = mensagem.. "(Arma: "..k.." Municao: "..v.ammo.."x) - "
                        else
                            mensagem = mensagem.. "(Arma: "..k.." Municao: 0x) - "
                        end
                    end
                end

                TriggerClientEvent("Notify",source,"sucesso","Você guardou seu armamento na mochila.", 5)
                vRP.sendLog("GARMAS", "O ID "..user_id.." guardou  [ "..mensagem.." ] ")
            else
                TriggerClientEvent("Notify",source,"negado","Você não pode guardar armas em patrulhamento.", 5)
            end
        end
    end
end)

AddEventHandler("vRP:playerLeave",function(user_id,source)
    if user_id then
        if delayGarmas[user_id] then
			if (os.time() - delayGarmas[user_id] <= 5) then
				delayGarmas[user_id] = nil
				vRP.execute("mirtin/insertBanned", { user_id = user_id, motivo = "Dupando Armas", banimento = os.date("%d/%m/%Y as %H:%M"), desbanimento = "Nunca", time = 0, hwid = 1 })
				return
			end

			delayGarmas[user_id] = nil
		end
    end
end)

RegisterServerEvent("playerleaveteste")
AddEventHandler("playerleaveteste",function(playerSrc, reason)
	local user_id = vRP.getUserId(playerSrc)
	vRP.sendLog("", "O ID "..user_id.." MOTIVO:  [ "..reason.." ] ")
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REPARAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("tryreparar")
AddEventHandler("tryreparar",function(nveh)
	TriggerClientEvent("syncreparar",-1,nveh)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REPARAR PNEUS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("tryrepararpneus")
AddEventHandler("tryrepararpneus",function(nveh)
	TriggerClientEvent("syncrepararpneus",-1,nveh)
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CreateThread(function()
-- 	vRP.execute("vRP/inv_deltmpchest",{})
-- end)

AddEventHandler("vRP:playerLeave",function(user_id,source)
	if user_id then 
		activeStores[source] = nil
		if userOrgOppened[user_id] then
			print("(ID: "..user_id.. ") Quitou/Crashou com Bau da Organização ("..userOrgOppened[user_id]..") aberto.")
			
			openedOrg[userOrgOppened[user_id]] = nil
			userOrgOppened[user_id] = nil
		end

		if userHouseOppened[user_id] then
			print("(ID: "..user_id.. ") Quitou/Crashou com Bau da Casa ("..userHouseOppened[user_id]..") aberto.")
			
			openedHouseChest[userHouseOppened[user_id]] = nil
			userHouseOppened[user_id] = nil
		end

		if userVehicleOppened[user_id] then
			print("(ID: "..user_id.. ") Quitou/Crashou com Bau do Carro ("..userVehicleOppened[user_id]..") aberto.")
			
			openedVehicle[userVehicleOppened[user_id]] = nil
			userVehicleOppened[user_id] = nil
		end

		if weebhook.vehicles[user_id] then
			weebhook.vehicles[user_id] = nil
		end
		
	end
end)

CreateThread(function()
	allItems = vRP.getAllItens()

	save_org_chest()
	save_vehicles_chest()
	save_house_chest()
end)


RegisterServerEvent("saveInventory")
AddEventHandler("saveInventory",function()
	print("Inventarios Salvos...")
	save_org_chest()
	save_vehicles_chest()
	save_house_chest()
end)

RegisterServerEvent("target:reparar")
AddEventHandler("target:reparar",function()

	local source = source
	local user_id = vRP.getUserId(source)

	if not vRPclient.isInVehicle(source) then
		local vehicle = vRPclient.getNearestVehicle(source, 7)
		if vRP.getInventoryItemAmount(user_id, "repairkit2") >= 1 then

			if not vRP.hasPermission(user_id, "mecanico.permissao") then
				vRP.tryGetInventoryItem(user_id, "repairkit2", 1, true)
			end

			vRPclient._playAnim( source, false, {{"mini@repair", "fixing_a_player"}}, true )
			TriggerClientEvent("progress",source,10000,"reparando veículo")
			TriggerClientEvent('cancelando',source,true)
			func:setBlockCommand(user_id, 35)
			SetTimeout(10000,function()
				TriggerClientEvent("reparar", source, vehicle)
				vRPclient._stopAnim(source, false)
				TriggerClientEvent('cancelando',source,false)
				TriggerClientEvent( "Notify", source, "sucesso", "Você reparou o veiculo.", 5000 )
			end)
		else
			TriggerClientEvent( "Notify", source, "negado", "Você precisa de um Kit de Reparo!.", 5000 )
		end
	else
		TriggerClientEvent( "Notify", source, "negado", "Precisa estar próximo ou fora do veículo para efetuar os reparos.", 5000 )
	end
end)

RegisterServerEvent("target:rpneus")
AddEventHandler("target:rpneus",function()

	local source = source
	local user_id = vRP.getUserId(source)

	if not vRPclient.isInVehicle(source) then
		local vehicle = vRPclient.getNearestVehicle(source, 7)
		if vRP.getInventoryItemAmount(user_id, "pneus") >= 1 then

			if not vRP.hasPermission(user_id, "mecanico.permissao") then
				vRP.tryGetInventoryItem(user_id, "pneus", 1, true)
			end

			vRPclient._playAnim(source,false,{{"anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer"}},true)
			TriggerClientEvent("progress",source,10000,"reparando pneu")
			TriggerClientEvent('cancelando',source,true)
			func:setBlockCommand(user_id, 15)
			SetTimeout(10000,function()
					TriggerClientEvent('repararpneus',source,vehicle)
					vRPclient._stopAnim(source, false)
					TriggerClientEvent('cancelando',source,false)
					TriggerClientEvent( "Notify", source, "sucesso", "Você reparou o pneu do veiculo.", 5000 )
				end)
		else
			TriggerClientEvent( "Notify", source, "negado", "Você precisa ter um pneu!.", 5000 )
		end
	else
		TriggerClientEvent( "Notify", source, "negado", "Precisa estar próximo ou fora do veículo para efetuar os reparos.", 5000 )
	end
end)
