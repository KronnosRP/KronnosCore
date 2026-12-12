local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

API = {}
Tunnel.bindInterface(GetCurrentResourceName(), API)
fclient = Tunnel.getInterface(GetCurrentResourceName())

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES DO SERVIDOR
-----------------------------------------------------------------------------------------------------------------------------------------
function API.checkPermission(permission)
	local source = source
	local user_id = vRP.getUserId(source)
	
	if not user_id then return false end
	
	if not permission or permission == false then
		return true
	end
	
	for _, perm in ipairs(permission) do
		if vRP.hasPermission(user_id, perm) then
			return true
		end
	end

	return false
end

function API.tryPayClothes(amount)
	local source = source
	local user_id = vRP.getUserId(source)
	if not user_id then return false end
		
	if not vRP.tryFullPayment(user_id, tonumber(amount)) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem dinheiro suficiente!", 5000)
		return false
	end

	print(string.format("[SKINSHOP] Jogador %s (ID: %d) comprou roupas por $%d", GetPlayerName(source), user_id, amount))
	return true
end

function API._updateClothes()
	local source = source
	local user_id = vRP.getUserId(source)
	if not user_id then return end
	
	fclient.getMyClothes(source, {}, function(custom)
		if custom then
			vRP.setUData(user_id, "vRP:customization", json.encode(custom))
		end
	end)
end

function API.updateClothes()
	API._updateClothes()
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE REDE PARA GERENCIAR LOJAS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:addnew")
AddEventHandler("skinshop:addnew", function(new)
	local source = source
	local user_id = vRP.getUserId(source)
	
	-- Verifica permissão de admin
	if user_id and vRP.hasPermission(user_id, "Admin") then
		-- Envia para todos os clientes
		TriggerClientEvent("skinshop:addnew", -1, new)
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para isso!", 5000)
	end
end)

-- Evento para atualizar loja de roupas
RegisterNetEvent("skinshop:update")
AddEventHandler("skinshop:update", function(id, data)
	local source = source
	local user_id = vRP.getUserId(source)
	
	-- Verifica permissão de admin
	if user_id and vRP.hasPermission(user_id, "Admin") then
		-- Envia para todos os clientes
		TriggerClientEvent("skinshop:update", -1, id, data)
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para isso!", 5000)
	end
end)

-- Evento para remover loja de roupas
RegisterNetEvent("skinshop:remove")
AddEventHandler("skinshop:remove", function(id)
	local source = source
	local user_id = vRP.getUserId(source)
	
	-- Verifica permissão de admin
	if user_id and vRP.hasPermission(user_id, "Admin") then
		-- Envia para todos os clientes
		TriggerClientEvent("skinshop:remove", -1, id)
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para isso!", 5000)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDOS DO SERVIDOR
-----------------------------------------------------------------------------------------------------------------------------------------

-- Comando para abrir o menu de roupas (admin)
RegisterCommand("skinshop", function(source, args, rawCommand)
	local user_id = vRP.getUserId(source)
	
	if user_id and vRP.hasPermission(user_id, "Admin") then
		TriggerClientEvent("API:toggleMenu", source, "admin")
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para isso!", 5000)
	end
end)

-- Comando para guardar roupas (admin)
RegisterCommand("guardaroupas", function(source, args, rawCommand)
	local user_id = vRP.getUserId(source)
	
	if user_id and vRP.hasPermission(user_id, "Admin") then
		TriggerClientEvent("API:toggleMenu", source, "admin")
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para isso!", 5000)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CARREGAR ROUPAS DO BANCO DE DADOS AO ENTRAR NO SERVIDOR
-----------------------------------------------------------------------------------------------------------------------------------------

AddEventHandler("vRP:playerSpawn", function(user_id, source, first_spawn)
	if first_spawn then
		-- Carrega as roupas salvas do banco de dados
		vRP.getUData(user_id, "vRP:customization", function(data)
			if data and data ~= "" then
				local custom = json.decode(data)
				if custom then
					-- Envia as roupas para o cliente aplicar
					SetTimeout(2000, function()
						TriggerClientEvent("skinshop:skinData", source, custom)
					end)
				end
			end
		end)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- LOGS E DEBUG (OPCIONAL)
-----------------------------------------------------------------------------------------------------------------------------------------

-- Função para log de compras (pode ser adaptada para seu sistema de logs)
function logPurchase(user_id, amount, source)
	-- Adicione aqui seu sistema de logs
	-- Exemplo: MySQL.Async.execute("INSERT INTO skinshop_logs (user_id, amount, date) VALUES (@user_id, @amount, NOW())", {user_id = user_id, amount = amount})
end
