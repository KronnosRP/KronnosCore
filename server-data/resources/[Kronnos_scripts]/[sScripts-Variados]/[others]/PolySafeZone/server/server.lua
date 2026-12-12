-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local cfg = module("vrp","cfg/groups")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONEXÃO
-----------------------------------------------------------------------------------------------------------------------------------------
vRPG = {}
Tunnel.bindInterface("PolySafeZone",vRPG)
Proxy.addInterface("PolySafeZone",vRPG)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local groups = cfg.groups
-----------------------------------------------------------------------------------------------------------------------------------------
-- IDENTIDADE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRPG.Identidade()
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		local job = vRPG.getUserGroupByType(user_id, "job")
	--	local cargo = vRPG.getUserGroupByType(user_id,"cargo")
		return job

	end
end


function vRPG.getUserGroupByType(user_id, tipo)
    local source = source
	local user_id = vRP.getUserId(source)
	local user_groups = vRP.getUserGroups(user_id)
	for k,v in pairs(user_groups) do
		local kgroup = groups[k]
		if kgroup then
			if kgroup._config and kgroup._config.gtype and kgroup._config.gtype == tipo then
				return kgroup._config.cargo
			end
		end
	end
	return ""
end