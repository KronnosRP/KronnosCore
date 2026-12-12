local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

-- Configurações
local cfg = {
    fome_rate = 0.1,      -- Taxa de diminuição da fome (a cada 10 segundos)
    sede_rate = 0.2,      -- Taxa de diminuição da sede (a cada 10 segundos)
    timer = 10,           -- Intervalo de atualização em segundos
    fome_dano = 1,        -- Dano causado pela fome
    sede_dano = 1         -- Dano causado pela sede
}

-- Função para inicializar os valores de fome e sede
AddEventHandler("vRP:playerSpawn", function(user_id, source, first_spawn)
    if first_spawn then
        vRP.setUData(user_id, "vRP:fome", json.encode(100))
        vRP.setUData(user_id, "vRP:sede", json.encode(100))
    end
end)

-- Função para atualizar fome e sede
function updateNeeds()
    local users = vRP.getUsers()
    for k, v in pairs(users) do
        local user_id = tonumber(k)
        local player = vRP.getUserSource(user_id)
        
        if player ~= nil then
            -- Atualiza fome
            local fome = json.decode(vRP.getUData(user_id, "vRP:fome")) or 100
            fome = math.max(0, fome - cfg.fome_rate)
            vRP.setUData(user_id, "vRP:fome", json.encode(fome))
            
            -- Atualiza sede
            local sede = json.decode(vRP.getUData(user_id, "vRP:sede")) or 100
            sede = math.max(0, sede - cfg.sede_rate)
            vRP.setUData(user_id, "vRP:sede", json.encode(sede))
            
            -- Envia valores para o cliente
            TriggerClientEvent("vrp_needs:updateStatus", player, fome, sede)
            
            -- Aplica dano se fome ou sede estiverem muito baixos
            if fome < 10 or sede < 10 then
                local health = GetEntityHealth(GetPlayerPed(player))
                if health > 0 then
                    SetEntityHealth(GetPlayerPed(player), health - cfg.fome_dano)
                end
            end
        end
    end
end

-- Timer para atualizar necessidades
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(cfg.timer * 1000)
        updateNeeds()
    end
end)

-- Comandos para comer e beber
RegisterCommand("comer", function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id ~= nil then
        local fome = json.decode(vRP.getUData(user_id, "vRP:fome")) or 0
        vRP.setUData(user_id, "vRP:fome", json.encode(math.min(100, fome + 30)))
        TriggerClientEvent("Notify", source, "sucesso", "Você se alimentou!")
    end
end)

RegisterCommand("beber", function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if user_id ~= nil then
        local sede = json.decode(vRP.getUData(user_id, "vRP:sede")) or 0
        vRP.setUData(user_id, "vRP:sede", json.encode(math.min(100, sede + 30)))
        TriggerClientEvent("Notify", source, "sucesso", "Você bebeu água!")
    end
end)