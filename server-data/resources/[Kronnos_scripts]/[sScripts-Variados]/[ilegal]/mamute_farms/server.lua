---------------------------------------------------------------------------------------------------------------------------------------------------
--------- TUNNEL
---------------------------------------------------------------------------------------------------------------------------------------------------

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

src = {}
Tunnel.bindInterface(GetCurrentResourceName(), src)
vCLIENT = Tunnel.getInterface(GetCurrentResourceName())

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- FUNCTIONS
---------------------------------------------------------------------------------------------------------------------------------------------------

function src.checkPerm(perm)

    local source = source
    local user_id = vRP.getUserId(source)

    if vRP.hasPermission(user_id, perm) then
        TriggerClientEvent('Notify',source,'sucesso','Você inicou a coleta!',5000) 
        return true 
    else
        TriggerClientEvent('Notify',source,'negado','Você não tem permissão!',5000)
        return false
    end

end

function src.giveFarm(itens,amount)

    local source = source
    local user_id = vRP.getUserId(source)

    if vRP.getInventoryWeight(user_id)+vRP.getItemWeight(itens) <= vRP.getInventoryMaxWeight(user_id) then  
        vRP.giveInventoryItem(user_id, itens, amount, true) 
        TriggerClientEvent('Notify',source,'sucesso','Você coletou: x'..amount..' '..itens,5000)
    else
        TriggerClientEvent('Notify',source,'negado','Mochila cheia!',5000)
    end
    
end

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- Mamute | https://discord.gg/rDCXcctEjV | Contato: mamute_fps
---------------------------------------------------------------------------------------------------------------------------------------------------
