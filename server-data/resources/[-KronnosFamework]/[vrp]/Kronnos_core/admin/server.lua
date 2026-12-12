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
local _ENV = setmetatable({ config = KronnosCoreAdminConfig }, { __index = _G })

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local nationcfg = module("vrp","cfg/nationcfg")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

vRPidd = {}
Tunnel.bindInterface("vrp_admin",vRPidd)
Proxy.addInterface("vrp_admin",vRPidd)
IDDclient = Tunnel.getInterface("vrp_admin")

local webhookcds = "https:///920982142668898364/mZPCU2HghHeJ6Pd8NnKVfmtb5ayLtEPPNUnHKQU51x_oQ3KZ2sgu15oCMenY6Gdk70v9"

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end
vRP._prepare("bm_module/dealership/addUserVehicle", "INSERT INTO vrp_user_veiculos(user_id,veiculo,ipva) VALUES(@user_id,@vehicle,@ipva)")
local qtdAmmunition = 250 --// Quantidade de balas
local itemlist = {
     --// pra adicionais mais armas s처 pegar id modelo em https://wiki.rage.mp/index.php?title=Weapons // em arg= "nome spawn que vai ser a arma"
   
    ["WEAPON_PISTOL_MK2"] = { arg = "five" },
	["weapon_raypistol"] = { arg = "ray" },
    ["WEAPON_MICROSMG"] = { arg = "uzi" },
    ["WEAPON_SPECIALCARBINE"] = { arg = "specialcarbine" },
    ["WEAPON_COMBATPISTOL"] = { arg = "glock" }, 
	["weapon_assaultrifle_mk2"] = { arg = "ak" },
	--
	["weapon_dagger"] = { arg = "adaga" },
	["weapon_bat"] = { arg = "bat" },
	["weapon_bottle"] = { arg = "garrafa" },
	["weapon_crowbar"] = { arg = "crowbar" },
	["weapon_flashlight"] = { arg = "lanterna" },
	["weapon_golfclub"] = { arg = "golf" },
	["weapon_hammer"] = { arg = "martelo" },
	["weapon_hatchet"] = { arg = "hatchet" },
	["weapon_knuckle"] = { arg = "socoingles" },
	["weapon_knife"] = { arg = "faca" },
	["weapon_machete"] = { arg = "machete" },
	["weapon_switchblade"] = { arg = "switchblade" },
	["weapon_nightstick"] = { arg = "nighstick" },
	["weapon_wrench"] = { arg = "wrench" },
	["weapon_battleaxe"] = { arg = "battleaxe" },
	["weapon_poolcue"] = { arg = "poolcue" },
	["weapon_stone_hatchet"] = { arg = "stonehatchet" },
	--
	["weapon_pistol"] = { arg = "pistol" },
	["weapon_appistol"] = { arg = "appistol" },
	["weapon_stungun"] = { arg = "taser" },
	["weapon_pistol50"] = { arg = "pistol50" },
	["weapon_snspistol"] = { arg = "snspistol" },
	["weapon_snspistol_mk2"] = { arg = "snspistol_mk2" },
	["weapon_heavypistol"] = { arg = "heavypistol" },
	["weapon_vintagepistol"] = { arg = "vintagepistol" },
	["weapon_flaregun"] = { arg = "flaregun" },
	["weapon_marksmanpistol"] = { arg = "marksmanpistol" },
	["weapon_revolver"] = { arg = "revolver" },
	["weapon_revolver_mk2"] = { arg = "revolver_mk2" },
	["weapon_doubleaction"] = { arg = "doubleaction" },
	["weapon_ceramicpistol"] = { arg = "ceramicpistol" },
	["weapon_navyrevolver"] = { arg = "navyrevolver" },
	["weapon_gadgetpistol"] = { arg = "gadgetpistol" },
	["weapon_stungun_mp"] = { arg = "stungun_mp" },
	["weapon_smg"] = { arg = "smg" },
	["weapon_smg_mk2"] = { arg = "smg_mk2" },
	["weapon_assaultsmg"] = { arg = "assaultsmg" },
	["weapon_combatpdw"] = { arg = "combatpdw" },
	["weapon_machinepistol"] = { arg = "machinepistol" },
	["weapon_minismg"] = { arg = "minismg" },
	["weapon_raycarbine"] = { arg = "raycarbine" },

	--
	["weapon_pumpshotgun"] = { arg = "pumpshotgun" },
	["weapon_pumpshotgun_mk2"] = { arg = "pumpshotgun_mk2" },
	["weapon_sawnoffshotgun"] = { arg = "sawnoffshotgun" },
	["weapon_assaultshotgun"] = { arg = "assaultshotgun" },
	["weapon_bullpupshotgun"] = { arg = "bullpupshotgun" },
	["weapon_musket"] = { arg = "musket" },
	["weapon_heavyshotgun"] = { arg = "heavyshotgun" },
	["weapon_dbshotgun"] = { arg = "dbshotgun" },
	["weapon_autoshotgun"] = { arg = "autoshotgun" },
	["weapon_combatshotgun"] = { arg = "combatshotgun" },
	["weapon_carbinerifle"] = { arg = "carbinerifle" },
	["weapon_carbinerifle_mk2"] = { arg = "carbinerifle_mk2" },
	["weapon_advancedrifle"] = { arg = "advancedrifle" },
	["weapon_specialcarbine"] = { arg = "specialcarbine" },
	["weapon_specialcarbine_mk2"] = { arg = "specialcarbine_mk2" },
	["weapon_bullpuprifle"] = { arg = "bullpuprifle" },
	["weapon_bullpuprifle_mk2"] = { arg = "bullpuprifle_mk2" },
	["weapon_compactrifle"] = { arg = "compactrifle" },
	["weapon_militaryrifle"] = { arg = "militaryrifle" },
	["weapon_heavyrifle"] = { arg = "heavyrifle" },
	["weapon_tacticalrifle"] = { arg = "tacticalrifle" },
	["weapon_mg"] = { arg = "mg" },
	["weapon_combatmg"] = { arg = "combatmg" },
	["weapon_combatmg_mk2"] = { arg = "combatmg_mk2" },
	["weapon_gusenberg"] = { arg = "gusenberg" },
	["weapon_sniperrifle"] = { arg = "sniperrifle" },
	["weapon_heavysniper"] = { arg = "heavysniper" },
	["weapon_heavysniper_mk2"] = { arg = "heavysniper_mk2" },
	["weapon_marksmanrifle"] = { arg = "marksmanrifle" },
	["weapon_marksmanrifle_mk2"] = { arg = "marksmanrifle_mk2" },
	["weapon_precisionrifle"] = { arg = "precisionrifle" },
	["weapon_grenadelauncher"] = { arg = "grenadelauncher" },
	["weapon_grenadelauncher_smoke"] = { arg = "grenadelauncher_smoke" },
	["weapon_minigun"] = { arg = "minigun" },
	["weapon_firework"] = { arg = "firework" },
	["weapon_railgun"] = { arg = "railgun" },
	["weapon_hominglauncher"] = { arg = "hominglauncher" },
	["weapon_compactlauncher"] = { arg = "compactlauncher" },
	["weapon_rayminigun"] = { arg = "rayminigun" },
	["weapon_emplauncher"] = { arg = "emplauncher" },
	["weapon_grenade"] = { arg = "grenade" },
	["weapon_bzgas"] = { arg = "bzgas" },
	["weapon_molotov"] = { arg = "molotov" },
	["weapon_stickybomb"] = { arg = "stickybomb" },
	["weapon_proxmine"] = { arg = "proxmine" },
	["weapon_snowball"] = { arg = "snowball" },
	["weapon_pipebomb"] = { arg = "pipebomb" },
	["weapon_ball"] = { arg = "ball" },
	["weapon_smokegrenade"] = { arg = "smokegrenade" },
	["weapon_flare"] = { arg = "flare" },
	["weapon_parachute"] = { arg = "paraquedas" },
	["weapon_fireextinguisher"] = { arg = "extintor" },
	["WEAPON_RPG"] = { arg = "bazuca" }
}
RegisterCommand('arma',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
        if vRP.hasPermission(user_id,"dono.permissao") then --// troca a permiss찾o de quem pode usar o comando // pra ter log, so copiar uma log do vrp_admin la bo inicio e subistituir por "webhookarma" e o link
        if args[1] then
            for k,v in pairs(itemlist) do
                if v.arg == args[1] then
                    result = k
                    vRPclient.giveWeapons(source,{[result] = { ammo = qtdAmmunition }})
					TriggerClientEvent("Notify",source, "sucesso", "Arma equipada")
					SendWebhookMessage(webhookarma,"```prolog\n[ID]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[SPAWNOU]: "..(args[1]).." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                end
            end
        end
    end
end) 

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ADM FUEL COMMAND
------------------------------------------------------------------------------------------------------------------------------------------------------------------
local logadmfuel = ""


RegisterCommand('admfuel',function(source,args,rawCommand)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"suporte.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
			TriggerClientEvent("admfuel",source)
			SendWebhookMessage(logadmfuel,"```prolog\n[ID]: "..user_id.."\n[INFO]: Utilizou o comando /admfuel" ..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		end	
	end
end)

RegisterCommand('festinha',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"event.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        local identity = vRP.getUserIdentity(user_id)
        local mensagem = vRP.prompt(source,"Mensagem:","")
        if mensagem == "" then
            return
        end
        vRPclient.setDiv(-1,"festinha"," @keyframes blinking {    0%{ background-color: #ff3d50; border: 2px solid #871924; opacity: 1.8; } 25%{ background-color: #d22d99; border: 2px solid #901f69; opacity: 0.8; } 50%{ background-color: #55d66b; border: 2px solid #126620; opacity: 0.8; } 75%{ background-color: #22e5e0; border: 2px solid #15928f; opacity: 0.8; } 100%{ background-color: #222291; border: 2px solid #6565f2; opacity: 0.8; }  } .div_festinha { font-size: 11px; font-family: arial; color: rgba(255, 255, 255,1); padding: 20px; bottom: 10%; right: 5%; max-width: 500px; position: absolute; -webkit-border-radius: 5px; animation: blinking 1s infinite; } bold { font-size: 16px; }","<bold>"..mensagem.."</bold><br><br>Festeiro(a): "..identity.name.." "..identity.firstname)
        SetTimeout(7000,function()
            vRPclient.removeDiv(-1,"festinha")
        end)
    end
end)

-------------------------------------------------------------------------
-- ADDCOLETE Função: colocar colete em alguém ou si colocar colete
-------------------------------------------------------------------------
RegisterCommand('acolete',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    if vRP.hasPermission(user_id,"dono.permissao") then
        if args[1] then
            local nplayer = vRP.getUserSource(parseInt(args[1]))
            if nplayer then
                vRPclient.setArmour(nplayer,100)
                TriggerClientEvent("Notify",source,"sucesso","Voce adicionou colete no passaporte <b>"..args[1].."</b>.")
            end
        else
            vRPclient.setArmour(source,100)
            TriggerClientEvent("Notify",source,"sucesso","Voce si adicionou colete.")
        end
    end
end)

RegisterCommand('dvall', function(source, args)
    user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,'administrador.permissao') then
        if tonumber(args[1]) then
            local vehicles = vRPclient.getNearestVehicles(source,tonumber(args[1]))
            for k,v in pairs(vehicles) do
                TriggerClientEvent('deleteVeh', source, k, vehicles)
            end
            TriggerClientEvent('Notify',source, 'sucesso', '<b>Você deletou '.. tablelen(vehicles) ..'x veículos')
        else
            TriggerClientEvent('Notify',source, 'negado', 'Comando dado de forma incorreta, use a estrutura /dvall [raio]')
        end
    else
        TriggerClientEvent('Notify', source,'negado', 'Sem permissão!')
    end
end)

function tablelen(a)
    num = 0
    for k,v in pairs(a) do
        num = num + 1
    end
    return num
end


RegisterCommand('ney',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    if user_id then
        if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"admin.permissao") then
            if args[1] then
                local nplayer = vRP.getUserSource(parseInt(args[1]))
                if nplayer then
                    TriggerClientEvent('derrubarwebjogador',nplayer,args[1])
                end
            end
        end
    end
end)

RegisterCommand('renomear',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

    if vRP.hasPermission(user_id, "administrador.permissao") or vRP.hasPermission(user_id, "dono.permissao") then
        local idjogador = vRP.prompt(source, "Qual id do jogador?", "")
        local nome = vRP.prompt(source, "Novo nome", "")
        local firstname = vRP.prompt(source, "Novo sobrenome", "")
        local idade = vRP.prompt(source, "Nova idade", "")
		local nuidentity = vRP.getUserIdentity(parseInt(idjogador))
		
        vRP.execute("vRP/update_user_identity",{
            user_id = idjogador,
            firstname = firstname,
            name = nome,
            age = idade,
            registration = nuidentity.registration,
            phone = nuidentity.phone
		})
		
		PerformHttpRequest(config.Rename, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	------------------------------------------------------------
					title = "REGISTRO DE ALTERAÇÃO IDENTIDADE⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR DA EQUIPE:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						},
						{
							name = "**NOVOS DADOS DO RG:**",
							value = "**["..vRP.format(parseInt(idjogador)).."][ Nome: "..nome.." ][ Sobrenome: "..firstname.." ][ Idade: "..idade.." ]**\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor 
				}
			}
		}), { ['Content-Type'] = 'application/json' })
    end
end)

local player_customs = {}
RegisterCommand('vroupas',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
	local custom = vRPclient.getCustomization(source)
	
    if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id, "moderador.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        if player_customs[source] then
            player_customs[source] = nil
            vRPclient._removeDiv(source,"customization")
        else 
			local content = ""
			
            for k,v in pairs(custom) do
                content = content..k.." => "..json.encode(v).."<br/>" 
            end

            player_customs[source] = true
            vRPclient._setDiv(source,"customization",".div_customization{ margin: auto; padding: 4px; width: 250px; margin-top: 200px; margin-right: 50px; background: rgba(15,15,15,0.7); color: #ffff; font-weight: bold; }",content)
        end
    end
end)

RegisterCommand('estoque',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
    if vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] and args[2] then
			
			PerformHttpRequest(config.Stock, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 	------------------------------------------------------------
						title = "REGISTRO DE ALTERAÇÃO DE ESTOQUE⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**MODIFICAÇÃO DE ESTOQUE:**",
								value = "**[ Modelo: "..args[1].." ][ Quantidade: "..vRP.format(parseInt(args[2])).." ]**\n⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

            vRP.execute("losanjos/set_estoque",{ vehicle = args[1], quantidade = args[2] })
            TriggerClientEvent("Notify",source,"sucesso","Voce colocou mais <b>"..args[2].."</b> no estoque, para o carro <b>"..args[1].."</b>.") 
        end
    end
end)


vRP.prepare("kronnos/add_user_vehicle", "INSERT IGNORE INTO vrp_user_vehicles (user_id, vehicle, ipva) VALUES (@user_id, @vehicle, @ipva)")
RegisterCommand('addcar',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
	local oficialid = vRP.getUserIdentity(user_id)
    if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
        if args[1] and args[2] then
			local nplayer = vRP.getUserId(parseInt(args[2]))
            local nuser_id = args[2]
			local vehicle = args[1]
            local identity = vRP.getUserIdentity(user_id)
            local identitynu = vRP.getUserIdentity(nuser_id)
			 vRP.execute("kronnos/add_user_vehicle", {
        user_id = nuser_id,
        vehicle = vehicle,
        ipva = os.time()
    })
            TriggerClientEvent("Notify",source,"sucesso","Voce adicionou o veículo <b>"..args[1].."</b> para o Passaporte: <b>"..parseInt(args[2]).."</b>.", 5000)	
            PerformHttpRequest(config.AddCar, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTROS -  ADDCAR:",
						thumbnail = {
						url = "https://i.imgur.com/0Fo94vU.png"
						}, 
						fields = {
							{ 
								name = "**STAFF:**", 
								value = "```md\n# [ID]: "..user_id.." | "..oficialid.name.." "..oficialid.firstname.." ```"
							},
							{ 
								name = "**COMANDO UTILIZADO:**", 
								value = " ```fix\n/addcar``` "
							},
							{ 
								name = "**CARRO ADICIONADO:**", 
								value = " ```diff\n-"..vehicle.."``` "
							},
							{ 
								name = "**ID DO PLAYER QUE RECEBEU O CARRO:**", 
								value = "```md\n# [ID]: "..nuser_id.." | "..identitynu.name.." "..identitynu.firstname.." ```"
							}
	
						}, 
						footer = { 
							text = os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"), 
							icon_url = "https://i.imgur.com/x9sfLy2.jpg" 
						},
						color = 15914080 
					}
				}
			}), { ['Content-Type'] = 'application/json' })
           
        end
    end
end)

vRP._prepare("creative/removeUserVehicle","DELETE FROM vrp_user_vehicles WHERE user_id = :user_id AND vehicle = :vehicle")
RegisterCommand('remcar',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
        if args[1] and args[2] then
			local nplayer = vRP.getUserId(parseInt(args[2]))
            local nuser_id = args[2]
			local vehicle = args[1]
            local identity = vRP.getUserIdentity(user_id)
            local identitynu = vRP.getUserIdentity(nuser_id)
			vRP.execute("creative/removeUserVehicle", {user_id = nuser_id, vehicle = vehicle})
            TriggerClientEvent("Notify",source,"sucesso","Voce removeu o veículo <b>"..args[1].."</b> para o Passaporte: <b>"..parseInt(args[2]).."</b>.", 5000)
            PerformHttpRequest(config.RemCar, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTROS - REMCAR:",
						thumbnail = {
						url = "https://i.imgur.com/0Fo94vU.png"
						}, 
						fields = {
							{ 
								name = "**STAFF:**", 
								value = "```md\n# [ID]: "..user_id.." | "..identity.name.." "..identity.firstname.." ```"
							},
							{ 
								name = "**COMANDO UTILIZADO:**", 
								value = " ```fix\n/remcar``` "
							},
							{ 
								name = "**CARRO REMOVIDO:**", 
								value = " ```diff\n-"..vehicle.."``` "
							},
							{ 
								name = "**ID DO PLAYER QUE FOI REMOVIDO O CARRO:**", 
								value = "```md\n# [ID]: "..nuser_id.." | "..identitynu.name.." "..identitynu.firstname.." ```"
							}
	
						}, 
						footer = { 
							text = os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"), 
							icon_url = "https://i.imgur.com/x9sfLy2.jpg" 
						},
						color = 15914080 
					}
				}
			}), { ['Content-Type'] = 'application/json' })	                      
		end
    end
end)

RegisterCommand('car',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if user_id then
		local identity = vRP.getUserIdentity(user_id)
		if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
			if args[1] then
				
				if not tostring(user_id) == "2" then
				PerformHttpRequest(config.spawnvehicle, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 
							title = "REGISTRO DE SPAWNCAR⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR DA EQUIPE:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{
									name = "**CARRO SPAWNADO: **"..args[1],
									value = "⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor 
						}
					}
				}), { ['Content-Type'] = 'application/json' })
				end
				TriggerClientEvent('spawnarveiculo2427',source,args[1])
--				TriggerEvent("setPlateEveryone",identity.registration)
			end
		end
	end
end)

RegisterNetEvent("vrp_admin:registerSpawnedVehicle")
AddEventHandler("vrp_admin:registerSpawnedVehicle", function(netId)
	local source = source
	local user_id = vRP.getUserId(source)
	if not user_id then return end
	if not vRP.hasPermission(user_id, "dono.permissao") and not vRP.hasPermission(user_id, "administrador.permissao") then return end

	netId = tonumber(netId)
	if not netId then return end

	local vehicle = 0
	local deadline = GetGameTimer() + 3000
	repeat
		vehicle = NetworkGetEntityFromNetworkId(netId)
		if vehicle > 0 and DoesEntityExist(vehicle) then break end
		Citizen.Wait(25)
	until GetGameTimer() >= deadline

	local ped = GetPlayerPed(source)
	if vehicle <= 0 or not DoesEntityExist(vehicle) or GetEntityType(vehicle) ~= 2 or ped <= 0 then return end
	if #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 15.0 then return end

	Entity(vehicle).state:set("owner", user_id, true)
	Entity(vehicle).state:set("adminSpawned", true, true)

	local identity = vRP.getUserIdentity(user_id)
	if identity and identity.registration then
		TriggerClientEvent("vrp_admin:setSpawnedVehiclePlate", source, netId, tostring(identity.registration))
	end
end)


RegisterCommand('uncuff',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
			TriggerClientEvent("admcuff",source)
		end
	end
end)

RegisterCommand('desalgemar',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if user_id then
		if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
			TriggerClientEvent("admcuff",source)
		end
	end
end)

RegisterCommand('limpararea',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local x,y,z = vRPclient.getPosition(source)
    if vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        TriggerClientEvent("syncarea",-1,x,y,z)
    end
end)

RegisterCommand('apagao',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id ~= nil then
        local player = vRP.getUserSource(user_id)
        if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") and args[1] ~= nil then
            local cond = tonumber(args[1])
            --TriggerEvent("cloud:setApagao",cond)
            TriggerClientEvent("cloud:setApagao",-1,cond)                    
        end
    end
end)

RegisterCommand('raios', function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id ~= nil then
        local player = vRP.getUserSource(user_id)
        if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") and args[1] ~= nil then
            local vezes = tonumber(args[1])
            TriggerClientEvent("cloud:raios",-1,vezes)           
        end
    end
end)

RegisterCommand('skin',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        if parseInt(args[1]) then
            local nplayer = vRP.getUserSource(parseInt(args[1]))
            if nplayer then
                TriggerClientEvent("skinmenu",nplayer,args[2])
                TriggerClientEvent("Notify",source,"sucesso","Voce setou a skin <b>"..args[2].."</b> no passaporte <b>"..parseInt(args[1]).."</b>.")
            end
        end
    end
end)

RegisterCommand('debug',function(source, args, rawCommand)
	local user_id = vRP.getUserId(source)
	if user_id ~= nil then
		local player = vRP.getUserSource(user_id)
		if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
			TriggerClientEvent("ToggleDebug",player)
		end
	end
end)

RegisterServerEvent("trydeleteobj")
AddEventHandler("trydeleteobj",function(index)
    TriggerClientEvent("syncdeleteobj",-1,index)
end)

RegisterCommand('fix',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	local vehicle = vRPclient.getNearestVehicle(source,11)
	if vehicle then
		if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
			
			PerformHttpRequest(config.Fix, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 	------------------------------------------------------------
						title = "REGISTRO DE FIX⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor
					}
				}
			}), { ['Content-Type'] = 'application/json' })
			
			TriggerClientEvent('reparar',source)
		end
	end
end)

---- DESATIVADO POIS COLOQUEI O CÓDIGO NA TELA DE MORTE
RegisterCommand('god',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

    if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        if args[1] then
			local nplayer = vRP.getUserSource(parseInt(args[1]))
			if nplayer then
				local nuser_id = vRP.getUserId(nplayer)
				local identitynu = vRP.getUserIdentity(nuser_id)

				PerformHttpRequest(config.God, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 	
							title = "REGISTRO DE REVIVER⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR DA EQUIPE:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{
									name = "**INFORMAÇÕES DO PLAYER REVIVIDO:**",
									value = "**"..identitynu.name.." "..identitynu.firstname.."** [**"..nuser_id.."**]\n⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor 
						}
					}
				}), { ['Content-Type'] = 'application/json' })

				TriggerClientEvent("resetBleeding",nplayer)
                TriggerClientEvent("resetDiagnostic",nplayer)

                vRPclient.killGod(nplayer)
				vRPclient.setHealth(nplayer,400)
				vRP.setHunger(user_id, -100)
				vRP.setThirst(user_id, -100)
            end
		else
			PerformHttpRequest(config.God, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 	
						title = "REGISTRO DE REVIVER⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			TriggerClientEvent("resetBleeding",source)
            TriggerClientEvent("resetDiagnostic",source)

            vRPclient.killGod(source)
			vRPclient.setHealth(source,400)
			vRP.setHunger(user_id, -100)
			vRP.setThirst(user_id, -100)
        end
    end
end)

-- LIMPAR INVENTARIO mindmaster.permissao
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('limparinv',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") then
		local newSource
		local newPlayerId
		if args[1] then
			newSource = vRP.getUserSource(parseInt(args[1]))
			newPlayerId = parseInt(args[1])
		else
			newSource = source
			newPlayerId = user_id
		end

		if newSource then
			vRP.clearInventory(newPlayerId)
			TriggerClientEvent("Notify",newSource,"aviso","Seu <b>inventario</b> foi limpado.")
		end
    end
end)
--[[
RegisterCommand('fome',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

    if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
        if args[1] then
			local nplayer = vRP.getUserSource(parseInt(args[1]))
			if nplayer then
				local nuser_id = vRP.getUserId(nplayer)
				local identitynu = vRP.getUserIdentity(nuser_id)

				PerformHttpRequest(config.Fome, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 	
							title = "REGISTRO DE FOME⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR DA EQUIPE:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{
									name = "**INFORMAÇÕES DO PLAYER ESFOMEADO:**",
									value = "**"..identitynu.name.." "..identitynu.firstname.."** [**"..nuser_id.."**]\n⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor 
						}
					}
				}), { ['Content-Type'] = 'application/json' })

				vRP.varyThirst(nuser_id, -100)
				vRP.varyHunger(nuser_id, -100)
            end
		else
			PerformHttpRequest(config.Fome, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 	
						title = "REGISTRO DE FOME⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE ESFOMEADO:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			vRP.varyThirst(user_id, -100)
			vRP.varyHunger(user_id, -100)
        end
    end
end)
]]
RegisterCommand('godall',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
    if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
    	local users = vRP.getUsers()
        for k,v in pairs(users) do
            local id = vRP.getUserSource(parseInt(k))
            if id then
            	TriggerClientEvent("resetBleeding",id)
            	TriggerClientEvent("resetDiagnostic",id)
            	vRPclient.killGod(id)
				vRPclient.setHealth(id,400)
            end
		end
		
		PerformHttpRequest(config.Revive, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	
					title = "REGISTRO DE REVIVER TODOS⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR DA EQUIPE:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor 
				}
			}
		}), { ['Content-Type'] = 'application/json' })
    end
end)

RegisterCommand('hash',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		TriggerClientEvent('vehash',source)
	end
end)

RegisterCommand('tuning',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		PerformHttpRequest(config.Tuning, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	------------------------------------------------------------
					title = "REGISTRO DE TUNING⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR DA EQUIPE:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor
				}
			}
		}), { ['Content-Type'] = 'application/json' })
		TriggerClientEvent('vehtuning',source)
	end
end)

------ ANUNCIO
RegisterCommand('anuncio',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"policia.permissao") or vRP.hasPermission(user_id,"conce.permissao") or vRP.vRP.hasPemission(user_id,"news.permissao") then
		local identity = vRP.getUserIdentity(user_id)
		local mensagem = vRP.prompt(source,"Mensagem:","")
		if mensagem == "" then
			return
		end
		vRPclient.setDiv(-1,"anuncio",".div_anuncio { background: rgba(0,128,192,0.8); font-size: 11px; font-family: arial; color: #fff; padding: 20px; bottom: 7%; right: 5%; max-width: 500px; position: absolute; -webkit-border-radius: 5px; } bold { font-size: 15px; }","<bold>"..mensagem.."</bold><br><br>Via COMPOM. Oficial: "..identity.name.." "..identity.firstname)
		SetTimeout(30000,function()
			vRPclient.removeDiv(-1,"anuncio")
		end)
	end
end)

RegisterCommand('wl',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id) 
    if vRP.hasPermission(user_id,"staff.permissao") then
		if args[1] then
			
			PerformHttpRequest(config.Whitelist, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 	
						title = "NOVO ID ADICIONADO A WHITELIST⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID ADICIONADO: **"..vRP.format(parseInt(args[1])),
								value = "⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

            vRP.setWhitelisted(parseInt(args[1]),true)
            TriggerClientEvent("Notify",source,"sucesso","Você aprovou o passaporte <b>"..args[1].."</b> na whitelist.")
        end
    end
end)

RegisterCommand('unwl',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"suporte.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] then

			PerformHttpRequest(config.UnWhitelist, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "ID REMOVIDO DA WHITELIST⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID REMOVIDO: **"..vRP.format(parseInt(args[1])),
								value = "⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			vRP.setWhitelisted(parseInt(args[1]),false)
			TriggerClientEvent("Notify",source,"sucesso","Você retirou o passaporte <b>"..args[1].."</b> da whitelist.")
		end
	end
end)

RegisterCommand('kick',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] then
			local id = vRP.getUserSource(parseInt(args[1]))
			if id then

				PerformHttpRequest(config.Kick, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 	
							title = "REGISTRO DE KICK⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR DA EQUIPE:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{
									name = "**ID KIKADO: **"..vRP.format(parseInt(args[1])),
									value = "⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor 
						}
					}
				}), { ['Content-Type'] = 'application/json' })

				vRP.kick(id,"Você foi expulso da cidade.")
				TriggerClientEvent("Notify",source,"sucesso","Voce kickou o passaporte <b>"..args[1].."</b> da cidade.")
			end
		end
	end
end)

-----------------------------
--VROUPAS2
-----------------------------
function IsNumber( numero )
    return tonumber(numero) ~= nil
end

RegisterCommand('vroupas2', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    local custom = vRPclient.getCustomization(source)
    if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"mod.permissao") then
          if player_customs[source] then
            player_customs[source] = nil
            vRPclient._removeDiv(source,"customization")
        else 
            local content = ""
            for k, v in pairs(custom) do
                if (IsNumber(k) and k <= 11) or k == "p0" or k == "p1" or k == "p2" or k == "p6" or k == "p7" then
                    if IsNumber(k) then
                        content = content .. '[' .. k .. '] = {' 
                    else
                        content = content .. '["' ..k..'"] = {'
                    end
                    local contador = 1
                    for y, x in pairs(v) do
                        if contador < #v then
                            content  = content .. x .. ',' 
                        else
                            content = content .. x 
                        end
                        contador = contador + 1
                    end
                    content = content .. "},\n"
                end
            end
            player_customs[source] = true
            vRPclient.prompt(source, 'vRoupas: ', content)
        end
    end
end)

RegisterCommand('kickall',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	
    if vRP.hasPermission(user_id,"dono.permissao") then
        local users = vRP.getUsers()
        for k,v in pairs(users) do
            local id = vRP.getUserSource(parseInt(k))
            if id then
                vRP.kick(id,"Você foi vitima do terremoto.")
            end
		end
		
		PerformHttpRequest(config.Kick, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	
					title = "REGISTRO DE KICKAR TODOS⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR DA EQUIPE:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor 
				}
			}
		}), { ['Content-Type'] = 'application/json' })
    end
end)

RegisterCommand('ban',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] then
			local nuser_id = vRP.getUserSource(parseInt(args[1]))

			PerformHttpRequest(config.Ban, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTRO DE BANIMENTO:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID BANIDO: **"..vRP.format(parseInt(args[1])),
								value = "⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			vRP.setBanned(parseInt(args[1]),true)
			vRP.kick(nuser_id,"Você foi banido! [ Mais informações em: SEUDISCORD ]")

			TriggerClientEvent("Notify",source,"sucesso","Voce baniu o passaporte <b>"..args[1].."</b> da cidade.")
		end
	end
end)

RegisterCommand('unban',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] then

			PerformHttpRequest(config.UnBan, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTRO DE DESBANIMENTO:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID DESBANIDO: **"..vRP.format(parseInt(args[1])),
								value = "⠀"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			vRP.setBanned(parseInt(args[1]),false)
			TriggerClientEvent("Notify",source,"sucesso","Voce desbaniu o passaporte <b>"..args[1].."</b> da cidade.")
		end
	end
end)

RegisterCommand('nc',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	if vRP.hasPermission(user_id, "lider-corretor.permissao") or vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		
		PerformHttpRequest(config.Nc, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	
					title = "REGISTRO DE NC⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR DA EQUIPE:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor
				}
			}
		}), { ['Content-Type'] = 'application/json' })
		
		vRPclient.toggleNoclip(source)
	end
end)

RegisterCommand('tpcds',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"moderador.permissao")  then
		local fcoords = vRP.prompt(source,"Cordenadas:","")
		if fcoords == "" then
			return
		end
		local coords = {}
		for coord in string.gmatch(fcoords or "0,0,0","[^,]+") do
			table.insert(coords,parseInt(coord))
		end
		vRPclient.teleport(source,coords[1] or 0,coords[2] or 0,coords[3] or 0)
	end
end)

RegisterCommand('cds',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
		local x,y,z = vRPclient.getPosition(source)
		heading = GetEntityHeading(GetPlayerPed(-1))
		vRP.prompt(source,"Cordenadas:","['x'] = "..tD(x)..", ['y'] = "..tD(y)..", ['z'] = "..tD(z))
	end
end)

RegisterCommand('cds2',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		local x,y,z = vRPclient.getPosition(source)
		vRP.prompt(source,"Cordenadas:",tD(x)..", "..tD(y)..", "..tD(z))
	end
end)

RegisterCommand('cds3',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		local x,y,z = vRPclient.getPosition(source)
		vRP.prompt(source,"Cordenadas:","{name='ATM', id=277, x="..tD(x)..", y="..tD(y)..", z="..tD(z).."},")
	end
end)

RegisterCommand('cds4',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		local x,y,z = vRPclient.getPosition(source)
		vRP.prompt(source,"Cordenadas:","x = "..tD(x)..", y = "..tD(y)..", z = "..tD(z))
	end
end)




RegisterCommand('group',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	local nplayer = vRP.getUserSource(parseInt(args[1]))
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
		if args[1] and args[2] then
			vRP.addUserGroup(parseInt(args[1]),args[2])
			
			TriggerClientEvent("Notify",source,"sucesso","Voce setou o passaporte <b>"..parseInt(args[1]).."</b> no grupo <b>"..args[2].."</b>.")
			
			PerformHttpRequest(config.Group, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTRO DE GROUP:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID & GROUP: **",
								value = "**"..args[1].." no grupo: "..args[2].."**"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			TriggerClientEvent("eblips:toggle",source,true)
			TriggerClientEvent("oc_gps:coords", nplayer)
		end
	end
end)

RegisterCommand('ungroup',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
        if args[1] and args[2] then
            local nplayer = vRP.getUserSource(parseInt(args[1]))
			-- if not (vRP.hasPermission(nplayer,"dono.permissao") and (vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao"))) then
			-- 	if not (vRP.hasPermission(nplayer,"administrador.permissao") and vRP.hasPermission(user_id,"administrador.permissao") ) then
					if nplayer then
						vRP.removeUserGroup(parseInt(args[1]),args[2])
						TriggerClientEvent("Notify",source,"sucesso","Voce removeu o passaporte <b>"..parseInt(args[1]).."</b> do grupo <b>"..args[2].."</b>.")

						PerformHttpRequest(config.UnGroup, function(err, text, headers) end, 'POST', json.encode({
							embeds = {
								{ 
									title = "REGISTRO DE UNGROUP:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
									thumbnail = {
										url = config.webhookIcon
									}, 
									fields = {
										{ 
											name = "**COLABORADOR DA EQUIPE:**",
											value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
										},
										{
											name = "**ID & GROUP: **",
											value = "**"..args[1].." retirou o grupo: "..args[2].."**"
										}
									}, 
									footer = { 
										text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
										icon_url = config.webhookIcon
									},
									color = config.webhookColor 
								}
							}
						}), { ['Content-Type'] = 'application/json' })
					else
						local data = json.decode(vRP.getUData(parseInt(args[1]), "vRP:datatable") or {})
						if data.groups then
							data.groups[args[2]] = nil
						end
						vRP.setUData(parseInt(args[1]),"vRP:datatable",json.encode(data))
						TriggerClientEvent("Notify",source,"sucesso","Voce removeu o passaporte <b>"..parseInt(args[1]).."</b> do grupo <b>"..args[2].."</b>.")
						PerformHttpRequest(config.UnGroup, function(err, text, headers) end, 'POST', json.encode({
							embeds = {
								{ 
									title = "REGISTRO DE UNGROUP:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
									thumbnail = {
										url = config.webhookIcon
									}, 
									fields = {
										{ 
											name = "**COLABORADOR DA EQUIPE:**",
											value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
										},
										{
											name = "**ID & GROUP: **",
											value = "**"..args[1].." retirou o grupo: "..args[2].."**"
										}
									}, 
									footer = { 
										text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
										icon_url = config.webhookIcon
									},
									color = config.webhookColor 
								}
							}
						}), { ['Content-Type'] = 'application/json' })
					end
			-- 	else
			-- 		TriggerClientEvent("Notify",source,"sucesso","Voce nao pode remover o grupo de um superior.")
			-- 	end
			-- else
			-- 	TriggerClientEvent("Notify",source,"sucesso","Voce nao pode remover o grupo de um superior.")
			-- end
        end
    end
end)
--[[
RegisterCommand('ungroup',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
		if args[1] and args[2] then
			vRP.removeUserGroup(parseInt(args[1]),args[2])

			TriggerClientEvent("Notify",source,"sucesso","Voce removeu o passaporte <b>"..parseInt(args[1]).."</b> do grupo <b>"..args[2].."</b>.")

			PerformHttpRequest(config.UnGroup, function(err, text, headers) end, 'POST', json.encode({
				embeds = {
					{ 
						title = "REGISTRO DE UNGROUP:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
						thumbnail = {
							url = config.webhookIcon
						}, 
						fields = {
							{ 
								name = "**COLABORADOR DA EQUIPE:**",
								value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
							},
							{
								name = "**ID & GROUP: **",
								value = "**"..args[1].." retirou o grupo: "..args[2].."**"
							}
						}, 
						footer = { 
							text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
							icon_url = config.webhookIcon
						},
						color = config.webhookColor 
					}
				}
			}), { ['Content-Type'] = 'application/json' })

			TriggerClientEvent("eblips:toggle",source,false)
			TriggerClientEvent("oc_gps:coords", nplayer)
		end
	end
end)
--]]
RegisterCommand('tptome',function(source,args,rawCommand)

	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] and tostring(args[1]) ~= "1" then
			local tplayer = vRP.getUserSource(parseInt(args[1]))
			local x,y,z = vRPclient.getPosition(source)
			if tplayer then

				PerformHttpRequest(config.Tptome, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 	------------------------------------------------------------
							title = "REGISTRO DE TPTOME⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{ 
									name = "**ID DO PLAYER PUXADO: **"..args[1],
									value = "⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor
						}
					}
				}), { ['Content-Type'] = 'application/json' })

				vRPclient.teleport(tplayer,x,y,z)
			end
		end
	end
end)

RegisterCommand('tpto',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		if args[1] then
			local tplayer = vRP.getUserSource(parseInt(args[1]))
			if tplayer then
				PerformHttpRequest(config.Tpto, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 	------------------------------------------------------------
							title = "REGISTRO DE TPTO⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR:**",
									value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
								},
								{ 
									name = "**ID DO PLAYER: **"..args[1],
									value = "⠀"
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor
						}
					}
				}), { ['Content-Type'] = 'application/json' })

				vRPclient.teleport(source,vRPclient.getPosition(tplayer))
			end
		end
	end
end)

RegisterCommand('tpway',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		
		PerformHttpRequest(config.Tpway, function(err, text, headers) end, 'POST', json.encode({
			embeds = {
				{ 	------------------------------------------------------------
					title = "REGISTRO DE TPWAY⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
					thumbnail = {
						url = config.webhookIcon
					}, 
					fields = {
						{ 
							name = "**COLABORADOR:**",
							value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
						}
					}, 
					footer = { 
						text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
						icon_url = config.webhookIcon
					},
					color = config.webhookColor
				}
			}
		}), { ['Content-Type'] = 'application/json' })

		TriggerClientEvent('tptoway',source)
	end
end)

RegisterCommand('delnpcs',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
		TriggerClientEvent('delnpcs',source)
	end
end)

RegisterCommand('pon',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") or vRP.hasPermission(user_id,"suporte.permissao") then
        local users = vRP.getUsers()
        local players = ""
		local quantidade = 0
		
        for k,v in pairs(users) do
            if k ~= #users then
                players = players
			end
			
            players = players.." "..k
            quantidade = quantidade + 1
		end
		
        TriggerClientEvent('chatMessage',source,"TOTAL ONLINE",{255,160,0},quantidade)
        TriggerClientEvent('chatMessage',source,"ID's ONLINE",{255,160,0},players)
    end
end)

RegisterCommand('org',function(source,args,rawCommand)
	if args[1] then
		local source = source
		local contratado = vRP.prompt(source, "Passaporte:", "")
		local idcontratado = parseInt(contratado)
		if contratado ~= "" then
			local org = vRP.prompt(source, "Cargo:", "")
			if org ~= "" then
				if args[1] == "add" then
					local user_id = vRP.getUserId(source)
					local identity = vRP.getUserIdentity(user_id)
					if org == "vermelhos" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidervermelhos.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"vermelhos")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "azuis" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderazuis.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"azuis")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "laranjas" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderlaranjas.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"laranjas")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "verdes" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderverdes.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"verdes")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "thelost" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderthelost.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"thelost")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "playboy" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderplayboy.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"playboy")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "caveira" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidercaveira.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"caveira")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "vanilla" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidervanilla.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"vanilla")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "mafia" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermafia.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"mafia")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "milicia" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermilicia.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"milicia")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "anonymous" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lideranonymous.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"anonymous")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "mecanico" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermecanico.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"mecanico")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "bennys" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderbennys.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"bennys")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "roxos" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderroxos.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"roxos")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "medico" or org == "paramedico" or org == "socorrista" or org == "residente" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"diretor.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "recruta" or org == "soldado" or org == "cabo" or org == "sargento" or org == "subtenente" or org == "tenente" or org == "capitao" or org == "major" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"coronel.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "rotarecruta" or org == "rotasoldado" or org == "rotacabo" or org == "rotasargento" or org == "rotasubtenente" or org == "rotatenente" or org == "rotacapitao" or org == "rotamajor" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"rotacoronel.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "investigador" or org == "perito" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"delegado.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					end

					PerformHttpRequest(config.Org, function(err, text, headers) end, 'POST', json.encode({
						embeds = {
							{ 
								title = "REGISTRO DE CONTRATAÇÃO⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
								thumbnail = {
									url = config.webhookIcon
								}, 
								fields = {
									{ 
										name = "**LÍDER:**",
										value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
									},
									{ 
										name = "**INFORMAÇÕES DA CONTRATAÇÃO:**",
										value = "**[ ID Contratado: "..idcontratado.." ][ Cargo: "..org.." **]\n⠀"
									}
								}, 
								footer = { 
									text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
									icon_url = config.webhookIcon
								},
								color = config.webhookColor
							}
						}
					}), { ['Content-Type'] = 'application/json' })

				elseif args[1] == "rem" then
					local user_id = vRP.getUserId(source)
					local identity = vRP.getUserIdentity(user_id)

					if org == "vermelhos" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidervermelhos.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"vermelhos")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "azuis" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderazuis.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"azuis")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "laranjas" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderlaranjas.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"laranjas")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "verdes" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderverdes.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"verdes")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "thelost" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderbennys.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"thelost")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "vanilla" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidervanilla.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"vanilla")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "mafia" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermafia.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"mafia")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "milicia" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermilicia.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"milicia")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "anonymous" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lideranonymous.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"anonymous")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "mecanico" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"lidermecanico.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"mecanico")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "bennys" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"liderbennys.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,"bennys")
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "medico" or org == "paramedico" or org == "socorrista" or org == "residente" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"diretor.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "recruta" or org == "soldado" or org == "cabo" or org == "sargento" or org == "subtenente" or org == "tenente" or org == "capitao" or org == "major" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"coronel.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "rotarecruta" or org == "rotasoldado" or org == "rotacabo" or org == "rotasargento" or org == "rotasubtenente" or org == "rotatenente" or org == "rotacapitao" or org == "rotamajor" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"rotacoronel.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					elseif org == "investigador" or org == "perito" then
						local user_id = vRP.getUserId(source)
						if vRP.hasPermission(user_id,"delegado.permissao") or vRP.hasPermission(user_id,"dono.permissao") then
							vRP.addUserGroup(idcontratado,org)
						else
							TriggerClientEvent("Notify",source,"negado","Permissão <b>negada</b>!")	
						end
					end

					PerformHttpRequest(config.Org, function(err, text, headers) end, 'POST', json.encode({
						embeds = {
							{ 
								title = "REGISTRO DE DEMISSÃO⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
								thumbnail = {
									url = config.webhookIcon
								}, 
								fields = {
									{ 
										name = "**LÍDER:**",
										value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
									},
									{ 
										name = "**INFORMAÇÕES DA DEMISSÃO:**",
										value = "**[ ID Contratado: "..idcontratado.." ][ Cargo: "..org.." **]\n⠀"
									}
								}, 
								footer = { 
									text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
									icon_url = config.webhookIcon
								},
								color = config.webhookColor
							}
						}
					}), { ['Content-Type'] = 'application/json' })
				end
			else
				TriggerClientEvent("Notify",source,"negado","Cargo <b>inválido</b> ou <b>inexistente</b>.")
			end
		else
			TriggerClientEvent("Notify",source,"negado","Passaporte <b>inválido</b> ou <b>inexistente</b>.")
		end
	end
end)

function vRPidd.getPermissao()
	local source = source
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id, "moderador.permissao") or vRP.hasPermission(user_id, "administrador.permissao") or vRP.hasPermission(user_id, "dono.permissao") then
		return true
	else
		return false
	end
end

RegisterCommand('ids',function(source,args,rawCommand)
	local source = source
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id, "suporte.permissao") or vRP.hasPermission(user_id, "moderador.permissao") or vRP.hasPermission(user_id, "administrador.permissao") or vRP.hasPermission(user_id, "dono.permissao") then
		TriggerClientEvent("mostrarid",source)
	end
end)

function vRPidd.logID()
	local source = source
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	local x,y,z = vRPclient.getPosition(source)

	PerformHttpRequest(config.Ids, function(err, text, headers) end, 'POST', json.encode({
		embeds = {
			{ 	
				title = "REGISTRO DE ID VISIVEL:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
				thumbnail = {
				url = config.webhookIcon
				}, 
				fields = {
					{ 
						name = "**COLABORADOR DA EQUIPE:**", 
						value = "**"..identity.name.." "..identity.firstname.."** [**"..user_id.."**]\n⠀"
					},
					{ 
						name = "**LOCAL: "..tD(x)..", "..tD(y)..", "..tD(z).."**",
						value = "⠀"
					}
				}, 
				footer = { 
					text = "Bruxo - "..os.date("%d/%m/%Y |: %H:%M:%S"), 
					icon_url = config.webhookIcon 
				},
				color = config.webhookColor 
			}
		}
	}), { ['Content-Type'] = 'application/json' })
end

RegisterCommand('staff',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	local cargo = nil
	local status = nil

	if vRP.hasPermission(user_id,"dono.permissao") then
		cargo = "dono"
		status = "Saiu do modo administrativo."
		vRP.addUserGroup(user_id,"off-dono")
		TriggerClientEvent("Notify",source,"negado","<b>[DONO]</b> OFF.")

	elseif vRP.hasPermission(user_id,"off-dono.permissao") then
		cargo = "dono"
		status = "Entrou no modo administrativo."
		vRP.addUserGroup(user_id,"dono")
		TriggerClientEvent("Notify",source,"sucesso","<b>[DONO]</b> ON.")

	elseif vRP.hasPermission(user_id,"administrador.permissao") then
		cargo = "Administrador"
		status = "Saiu do modo administrativo."
		vRP.addUserGroup(user_id,"off-administrador")
		TriggerClientEvent("Notify",source,"negado","<b>[ADMINISTRADOR]</b> OFF.")

	elseif vRP.hasPermission(user_id,"off-administrador.permissao") then
		cargo = "Administrador"
		status = "Entrou no modo administrativo."
		vRP.addUserGroup(user_id,"administrador")
		TriggerClientEvent("Notify",source,"sucesso","<b>[ADMINISTRADOR]</b> ON.")

	elseif vRP.hasPermission(user_id,"moderador.permissao") then
		cargo = "Moderador"
		status = "Saiu do modo administrativo."
		vRP.addUserGroup(user_id,"off-moderador")
		TriggerClientEvent("Notify",source,"negado","<b>[MODERADOR]</b> OFF.")

	elseif vRP.hasPermission(user_id,"off-moderador.permissao") then
		cargo = "Moderador"
		status = "Entrou no modo administrativo."
		vRP.addUserGroup(user_id,"moderador")
		TriggerClientEvent("Notify",source,"sucesso","<b>[MODERADOR]</b> ON.")

	elseif vRP.hasPermission(user_id,"suporte.permissao") then
		cargo = "Suporte"
		status = "Saiu do modo administrativo."
		vRP.addUserGroup(user_id,"off-suporte")
		TriggerClientEvent("Notify",source,"negado","<b>[SUPORTE]</b> OFF.")

	elseif vRP.hasPermission(user_id,"off-suporte.permissao") then
		cargo = "Suporte"
		status = "Entrou no modo administrativo."
		vRP.addUserGroup(user_id,"suporte")
		TriggerClientEvent("Notify",source,"sucesso","<b>[SUPORTE]</b> ON.")

	end

	PerformHttpRequest(config.Status, function(err, text, headers) end, 'POST', json.encode({
        embeds = {
            { 	
                title = "REGISTRO ADMINISTRATIVO:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
                thumbnail = {
                    url = config.webhookIcon
                },
                fields = {
                    { 
                        name = "**IDENTIFICAÇÃO: "..identity.name.." "..identity.firstname.."** [**"..user_id.."**]",
                        value = "⠀"
					},
					{ 
                        name = "**CARGO: **"..cargo,
						value = "⠀",
						inline = true
					},
					{ 
                        name = "**STATUS: **"..status,
						value = "⠀",
						inline = true
                    }
                },
                footer = { 
                    text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
                    icon_url = config.webhookIcon
                },
                color = config.webhookColor
            }
        }
    }), { ['Content-Type'] = 'application/json' })
end)


RegisterCommand('matar',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
        if args[1] then
            local nplayer = vRP.getUserSource(parseInt(args[1]))
            if nplayer then
                vRPclient.killGod(nplayer)
				vRPclient.setHealth(nplayer,0)
				
                TriggerClientEvent("resetBleeding",nplayer)
				TriggerClientEvent("resetDiagnostic",nplayer)

				TriggerClientEvent("Notify",source,"sucesso","Você matou o ID: "..args[1])

				vRP.varyThirst(nplayer,-15)
				vRP.varyHunger(nplayer,-15)

				PerformHttpRequest(config.matar, function(err, text, headers) end, 'POST', json.encode({
					embeds = {
						{ 
							title = "REGISTRO DE MATOU:⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀\n⠀",
							thumbnail = {
								url = config.webhookIcon
							}, 
							fields = {
								{ 
									name = "**COLABORADOR DA EQUIPE:**",
									value = "[**"..user_id.."**]\n⠀"
								},
								{
									name = "**PLAYER: **",
									value = "**"..args[1]
								}
							}, 
							footer = { 
								text = config.webhookBottomText..os.date("%d/%m/%Y | %H:%M:%S"),
								icon_url = config.webhookIcon
							},
							color = config.webhookColor 
						}
					}
				}), { ['Content-Type'] = 'application/json' })
            end
        else
            vRPclient.killGod(source)
			vRPclient.setHealth(source,0)

			vRP.varyThirst(source,-100)
			vRP.varyHunger(source,-100)
			TriggerClientEvent("Notify",source,"sucesso","Você se matou!")

            TriggerClientEvent("resetBleeding",source)
            TriggerClientEvent("resetDiagnostic",source)
        end
    end
end)



function vRPidd.getId()
	local user_id = vRP.getUserId()
	return user_id
end

function tD(n)
    n = math.ceil(n * 100) / 100
    return n
end

--[[
RegisterCommand('bvida',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
--	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
  --      if args[1] then
 --           local nplayer = vRP.getUserSource(parseInt(args[1]))
   --         if nplayer then
--				vRPclient._setCustomization(nplayer,vRPclient.getCustomization(nplayer))
	--			vRP.removeCloak(nplayer)	
	--		end	
	--	else
			vRPclient._setCustomization(source,vRPclient.getCustomization(source))
			vRP.removeCloak(source)
	--	end
--	end	
end)
]]

-----------------------------------------------------------------------------------------------------------------------------------------
-- MONEY
-----------------------------------------------------------------------------------------------------------------------------------------

local wlogmoney = GetConvar("kronnos_money_webhook", "")

RegisterCommand('money',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") then
		if args[1] then
			vRP.giveMoney(user_id,parseInt(args[1]))
			if wlogmoney ~= "" then
				SendWebhookMessage(wlogmoney,"```prolog\n[ID]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[Usou o comando /money]: $"..vRP.format(parseInt(args[1])).." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ADM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('adm',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
		local mensagem = vRP.prompt(source,"Mensagem:","")
		if mensagem == "" then
			return
		end
		SendWebhookMessage(webhookadmin,"```prolog\n[ID]: "..user_id.." "..identity.name.." "..identity.firstname.." \n[MENSAGEM]: "..mensagem.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		vRPclient.setDiv(-1,"anuncio",".div_anuncio { background: rgba(255,50,50,0.8); font-size: 11px; font-family: arial; color: #fff; padding: 20px; bottom: 25%; right: 5%; max-width: 500px; position: absolute; -webkit-border-radius: 5px; } bold { font-size: 16px; }","<bold>"..mensagem.."</bold><br><br>Mensagem enviada por: Administrador")
		SetTimeout(60000,function()
			vRPclient.removeDiv(-1,"anuncio")
		end)
	end
end)


RegisterCommand('rg2',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
        local nuser_id = parseInt(args[1])
        local identity = vRP.getUserIdentity(nuser_id)
        local bankMoney = vRP.getBankMoney(nuser_id)
        local walletMoney = vRP.getMoney(nuser_id)
        local sets = json.decode(vRP.getUData(nuser_id,"vRP:datatable"))


        if args[1] then
          TriggerClientEvent("Notify",source,"aviso","ID: <b>"..parseInt(nuser_id).."</b><br>Nome: <b>"..identity.name.." "..identity.firstname.."</b><br>Idade: <b>"..identity.age.."</b><br>Telefone: <b>"..identity.phone.."</b><br>Carteira: <b>"..vRP.format(parseInt(walletMoney)).."</b><br>Banco: <b>"..vRP.format(parseInt(bankMoney)).."</b><br>Sets: <b>"..json.encode(sets.groups).."</b>",5000)
 --         TriggerClientEvent("Notify",source,"aviso","ID: <b>"..parseInt(nuser_id).."</b><br>Nome: <b>"..identity.name.." "..identity.firstname.."</b><br>Idade: <b>"..identity.age.."</b><br>Telefone: <b>"..identity.phone.."</b><br>Nivel: <b>"..identity.level.."</b><br>Carteira: <b>"..vRP.format(parseInt(walletMoney)).."</b><br>Banco: <b>"..vRP.format(parseInt(bankMoney)).."</b><br>Sets: <b>"..json.encode(sets.groups).."</b>",5000)
        else
            TriggerClientEvent("Notify",source,"negado","Digite o ID desejado!")

        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DM (MENSAGEM PRIVADA)
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterCommand('dm',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local nplayer = vRP.getUserSource(parseInt(args[1]))
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
        if args[1] == nil then
            TriggerClientEvent("Notify",source,"negado","Necessário passar o ID após o comando, exemplo: <b>/dm 1</b>")
            return
        elseif nplayer == nil then
            TriggerClientEvent("Notify",source,"negado","O jogador não está online!")
            return
        end
        local mensagem = vRP.prompt(source,"Digite a mensagem:","")
        if mensagem == "" then
            return
        end
        TriggerClientEvent("Notify",source,"sucesso","Mensagem enviada com sucesso!")
        TriggerClientEvent('chatMessage',nplayer,"MENSAGEM DA ADMINISTRAÇÃO:",{50,205,50},mensagem)
        TriggerClientEvent("Notify",nplayer,"aviso","<b>Mensagem da Administração:</b> "..mensagem.."",30000)
		local nuserId = vRP.getUserId(nplayer)
		local identity = vRP.getUserIdentity(nuserId)
		SendWebhookMessage(config.DM, "```prolog\n[Admin]\n[ID]: "..user_id.."\n[Para]: "..identity.name.." "..identity.firstname.." ["..nuserId.."]\n[Mensagem]: "..mensagem.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end)

RegisterCommand('equipe', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local staff = vRP.getUsersByPermission("staff.permissao")
	local inService = 0
	local staff_nomes = ""
	
	if (staff ~= nil) then
		for k,v in ipairs(staff) do
			local identity = vRP.getUserIdentity(parseInt(v))
			inService = inService + 1
			staff_nomes = staff_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
		end
	end
	if vRP.hasPermission(user_id,"staff.permissao") and parseInt(inService) > 0 then
		TriggerClientEvent("Notify",source,"aviso", staff_nomes)
	end
end)

RegisterCommand('dmhp',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local nplayer = vRP.getUserSource(parseInt(args[1]))
	if vRP.hasPermission(user_id,"dono.permissao") or vRP.hasPermission(user_id,"administrador.permissao") or vRP.hasPermission(user_id,"moderador.permissao") then
        if args[1] == nil then
            TriggerClientEvent("Notify",source,"negado","Necessário passar o ID após o comando, exemplo: <b>/dm 1</b>")
            return
        elseif nplayer == nil then
            TriggerClientEvent("Notify",source,"negado","O jogador não está online!")
            return
        end
        local mensagem = vRP.prompt(source,"Digite a mensagem:","")
        if mensagem == "" then
            return
        end
        TriggerClientEvent("Notify",source,"sucesso","Mensagem enviada com sucesso!")
        TriggerClientEvent('chatMessage',nplayer,"MENSAGEM DO HOSPITAL:",{214,13,13},mensagem)
        TriggerClientEvent("Notify",nplayer,"aviso","<b>Mensagem dao hospital:</b> "..mensagem.."",30000)
		local nuserId = vRP.getUserId(nplayer)
		local identity = vRP.getUserIdentity(nuserId)
		SendWebhookMessage(webhookDM, "```prolog\n[Admin]\n[ID]: "..user_id.."\n[Para]: "..identity.name.." "..identity.firstname.." ["..nuserId.."]\n[Mensagem]: "..mensagem.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end)

RegisterCommand('removearmas',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") then
        local users = vRP.getUsers()
        for k,v in pairs(users) do
            local id = vRP.getUserSource(parseInt(k))
            if id then
                TriggerClientEvent('limparArmas',id)
            end
        end
    end
end)

RegisterCommand('carcolor',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") then
        local vehicle = vRPclient.getNearestVehicle(source,7)
        if vehicle then
            local rgb = vRP.prompt(source,"RGB Color(255 255 255):","")
            rgb = sanitizeString(rgb,"\"[]{}+=?!_()#@%/\\|,.",false)
            local r,g,b = table.unpack(splitString(rgb," "))
            TriggerClientEvent('vcolorv',source,vehicle,tonumber(r),tonumber(g),tonumber(b))
            TriggerClientEvent('Notify',source,"sucesso","Cor Alterada")
        end
    end
end) 

RegisterCommand('preguica',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id,"dono.permissao") then
		local carros = "["
--		for k,v in pairs(vRP.vehicleGlobal()) do
		for i in ipairs(nationcfg.vehList) do
--			if v.tipo == "carrosbr" or v.tipo == "carros" or v.tipo == "esportivos" then
			if nationcfg.vehList[i].tipo == "carrosbr" or nationcfg.vehList[i].tipo == "carros" or nationcfg.vehList[i].tipo == "esportivos" then
			-- if v.tipo == "motos" or v.tipo == "motosbr" then
				if nationcfg.vehList[i].price <= 200000 then
					carros = carros .."{(sql):("..nationcfg.vehList[i].name.."),(nAame):(" .. nationcfg.vehList[i].modelo ..")},\n"
				end
			end
		end
		vRP.prompt(source,"carros", carros)
    end
end) 

RegisterCommand("delitem", function(source, args, rawCommand)
	local source = source
	local user_id = vRP.getUserId(source)
	local id = tonumber(args[1])
	local item = args[2]
	local amount = tonumber(args[3])
	local nplayer = vRP.getUserSource(id)

		if vRP.getInventoryItemAmount(nplayer, item) >= 1 then
			vRP.tryGetInventoryItem(nplayer, item, amount, true)
		end
	
end)
