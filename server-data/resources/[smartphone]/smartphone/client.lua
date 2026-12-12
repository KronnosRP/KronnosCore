local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
tvRP = Tunnel.getInterface("vRP")



vSERVER = Tunnel.getInterface("smartphone")




IsNuiOpen = false
Summerz = false
src = {
  close = function()
    IsNuiOpen = false
    SetNuiFocus(false)
  end,
  open = function()
    IsNuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({event='open',args={}})
    local id = vSERVER.getPassport()
  
    
    -- Envia o ID para o JavaScript usando SendNUIMessage
    SendNUIMessage({
      action = "showPassport", -- Define uma ação específica para o JS
      passportID = id
    })
  end,
  eval = function(code)
    return load(code)()
  end,
  __clear = function()
    return true
  end
}


RegisterNetEvent("CelularClient")
AddEventHandler("CelularClient", function()
  -- -- Fecha o NUI
  -- src.close()

  -- -- Aguarda um curto intervalo para garantir que o NUI foi fechado antes de abrir novamente
  -- Citizen.Wait(100) -- Ajuste o tempo se necessário
 
  -- Abre o NUI novamente
  src.open()
end)


RegisterNUICallback('client', function(data, cb)
  if table.unpack(data.args) then
    res =src[data.member](table.unpack(data.args))
    if res == nil then
      res = true
    end
  else
    -- print(table.unpack(data.args))
    res =src[data.member](table.unpack(data.args))
    if res == nil then
      res = true
    end
  end
  cb(res)
end)

RegisterNUICallback('backend', function(data, cb)
  requestToBackend(data.member, data.args, cb)
end)

local backend_promises = { id=1 }
RegisterNetEvent('backend:res')
AddEventHandler('backend:res', function(rid, res)
  if backend_promises[rid] then
    backend_promises[rid](res)
    backend_promises[rid] = nil
  end
end)

function requestToBackend(member, args, cb)
  local id = backend_promises.id
  backend_promises.id=id+1
  
  backend_promises[id] = cb
  TriggerServerEvent('backend:req', id, member, args or {})
end

Citizen.CreateThread(function()
  Wait(5000)
  
  requestToBackend('download', {}, function(script)
    SendNUIMessage(script)
  end)
end)

local delaynotify = false
function NoPhoneCallback()
  if not delaynotify then
    delaynotify = true
    TriggerEvent("Notify","vermelho","Você não tem um <b>celular</b> em sua mochila!",5000)
    TriggerEvent("itensNotify",{ "~","celular",1,"CELULAR" })
    Wait(3000)
    delaynotify = false
  end
end

-- AddEventHandler("onResourceStart",function(Resource)
--   if "smartphone" == Resource then
--     print("foi")
--     os.execute("start 'nui://smartphone/chamadadevideo/Start.bat")
--   end
-- end)



-- Registrando o callback do NUI
RegisterNUICallback("showPassport", function(data, cb)
  local passportID = data.passportID
  local capas
  if data.passportID then 
     capas = vSERVER.getCapas(data.passportID)
  end 
  -- Retorna os dados para o frontend
  cb(capas)
end)


-- Registrando o callback do NUI
RegisterNUICallback("showPassportBackground", function(data, cb)
  local passportID = data.passportID
  local background
  if data.passportID then 
    background = vSERVER.getbackground(data.passportID)
  end 
  -- Retorna os dados para o frontend
  cb(background)
end)

RegisterCommand("abrir_celular", function()
    TriggerServerEvent("smartphone:abrir")
end)

RegisterKeyMapping("abrir_celular", "Abrir o Celular", "keyboard", "K")