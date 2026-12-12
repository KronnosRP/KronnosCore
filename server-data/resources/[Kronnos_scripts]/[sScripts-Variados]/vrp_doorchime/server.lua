--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso vrp_doorchime: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

-- Evento recebido quando alguém entra na zona
RegisterNetEvent('vrp_doorchime:triggerSound')
AddEventHandler('vrp_doorchime:triggerSound', function(doorIndex)
    local source = source
    local door = Config.Doors[doorIndex]
    
    if not door then return end

    -- Segurança: Valida se o player está realmente perto da porta
    local playerPed = GetPlayerPed(source)
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Se estiver a mais de 15 metros da porta que diz estar, ignora (Anti-Trigger)
    if #(playerCoords - door.coords) > 15.0 then
        return
    end

    -- Envia o comando para TODOS tocarem o som naquela coordenada
    -- O client.lua de cada jogador decidirá o volume baseando-se na distância
    TriggerClientEvent('vrp_doorchime:playSoundAtLocation', -1, door.coords)
    
    if Config.Debug then
        print("^2[KR-DOOR] Som disparado na porta: " .. door.label .. " (Source: " .. source .. ")^0")
    end
end)