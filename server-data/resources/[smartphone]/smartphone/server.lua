local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

vRP = Proxy.getInterface("vRP")

RegisterServerEvent('smartphone:LuaIsTheBest')
AddEventHandler('smartphone:LuaIsTheBest', function(users, id, infos,name, loc, motivo)
  local aceito = false
  for k,v in pairs(users) do
    async(function()
      local source =  vRP.getUserSource(parseInt(k))
      if source then
        TriggerClientEvent('chatMessage', source, 'CHAMADO', {19, 197, 43}, '('..infos.name..')  Enviado por ^1'..name..'^0 ['..id..'], '..motivo);
        local request =  vRP.request(source,'Atender o chamado de '..name..'?', motivo)
        if request then
          if aceito then
              TriggerClientEvent('Notify', source, 'vermelho', 'Esse chamado já foi atendido', 5000);
            return
          end
          aceito = true
          TriggerClientEvent('smartphone:setLoc', source, loc)
          TriggerClientEvent('Notify', vRP.getUserSource(parseInt(id)), 'verde', "Seu chamado foi atendido, aguarde no local.", 10000)
        end
      end
    end)
  end
  Wait(31000)
  if not aceito then
    TriggerClientEvent('Notify', vRP.getUserSource(parseInt(id)), 'vermelho', "Seu chamado não foi atendido por ninguem.", 10000)
  end
end)

RegisterServerEvent("smartphone:abrir")
AddEventHandler("smartphone:abrir", function()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        local config = json.decode(LoadResourceFile(GetCurrentResourceName(), "config.json") or "{}")
        local item = config.item or "celular"
        
        if vRP.getInventoryItemAmount(user_id, item) > 0 then
            TriggerClientEvent("CelularClient", source)
        else
            TriggerClientEvent("Notify", source, "vermelho", "Você não possui um " .. item .. " em sua mochila.", 5000)
        end
    end
end)
