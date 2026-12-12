--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_conce: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

vRP.prepare("kronnos_dealership/add_vehicle", "INSERT IGNORE INTO vrp_user_vehicles (user_id, vehicle, state) VALUES (@user_id, @vehicle, 1)")
vRP.prepare("kronnos_dealership/check_vehicle", "SELECT vehicle FROM vrp_user_vehicles WHERE user_id = @user_id AND vehicle = @vehicle")

-- Controle de Estado Sever-Side (Impedir duplo teste e manipulação)
local activeTesters = {}

local function GetVehicleDataFromModel(modelName)
    for category, vehicles in pairs(Config.Vehicles) do
        for _, veh in ipairs(vehicles) do
            if veh.model == modelName then return veh end
        end
    end
    return nil
end

RegisterNetEvent("kronnos_dealership:requestOpen")
AddEventHandler("kronnos_dealership:requestOpen", function()
    local _source = source
    local user_id = vRP.getUserId(_source)
    if not user_id then return end
    
    local totalBalance = (vRP.getMoney(user_id) or 0) + (vRP.getBankMoney(user_id) or 0)
    TriggerClientEvent("kronnos_dealership:openUI", _source, totalBalance)
end)

-- ==========================================
-- SISTEMA DE TEST DRIVE (Isolamento de Dimensão)
-- ==========================================
RegisterNetEvent("kronnos_dealership:requestTestDrive")
AddEventHandler("kronnos_dealership:requestTestDrive", function(modelName)
    local _source = source
    local user_id = vRP.getUserId(_source)

    if not user_id then return end
    if activeTesters[user_id] then
        TriggerClientEvent("Notify", _source, "negado", "Você já está em um test drive.")
        return
    end

    local vehData = GetVehicleDataFromModel(modelName)
    if not vehData then return end

    -- Taxa Anti-Abuso e Anti-Spam
    if vRP.tryFullPayment(user_id, Config.TestDrive.Cost) then
        activeTesters[user_id] = true
        
        -- ARQUITETURA DE ISOLAMENTO: Coloca o jogador num bucket único baseado na source.
        -- Ele não verá ninguém, e ninguém verá ele.
        SetPlayerRoutingBucket(_source, _source)

        TriggerClientEvent("Notify", _source, "sucesso", "Test drive iniciado! Taxa de $"..Config.TestDrive.Cost.." cobrada.")
        TriggerClientEvent("kronnos_dealership:startTestDriveClient", _source, vehData.model)
    else
        TriggerClientEvent("Notify", _source, "negado", "Você precisa de $"..Config.TestDrive.Cost.." para o test drive.")
    end
end)

-- Evento para finalizar o teste e retornar o jogador à dimensão real
RegisterNetEvent("kronnos_dealership:endTestDriveServer")
AddEventHandler("kronnos_dealership:endTestDriveServer", function()
    local _source = source
    local user_id = vRP.getUserId(_source)

    if user_id and activeTesters[user_id] then
        activeTesters[user_id] = nil
        SetPlayerRoutingBucket(_source, 0) -- Volta para o mundo real
        TriggerClientEvent("Notify", _source, "aviso", "Seu test drive foi encerrado.")
    end
end)

-- Prevenção de Abandono (Cleanup caso o jogador dê Alt+F4 no meio do teste)
AddEventHandler("playerDropped", function()
    local _source = source
    local user_id = vRP.getUserId(_source)
    if user_id and activeTesters[user_id] then
        activeTesters[user_id] = nil
        SetPlayerRoutingBucket(_source, 0)
    end
end)

-- ==========================================
-- COMPRA DE VEÍCULOS
-- ==========================================
RegisterNetEvent("kronnos_dealership:buyVehicle")
AddEventHandler("kronnos_dealership:buyVehicle", function(modelName)
    local _source = source
    local user_id = vRP.getUserId(_source)
    if not user_id then return end

    local vehData = GetVehicleDataFromModel(modelName)
    if not vehData then return end

    local hasVehicle = vRP.query("kronnos_dealership/check_vehicle", { user_id = user_id, vehicle = vehData.model })
    if hasVehicle[1] then
        TriggerClientEvent("Notify", _source, "negado", "Você já possui este veículo na sua garagem.")
        return
    end

    if vRP.tryFullPayment(user_id, vehData.price) then
        vRP.execute("kronnos_dealership/add_vehicle", { user_id = user_id, vehicle = vehData.model })
        TriggerClientEvent("Notify", _source, "sucesso", "Você comprou um " .. vehData.name .. " por $" .. vRP.format(vehData.price))
    else
        TriggerClientEvent("Notify", _source, "negado", "Fundos insuficientes.")
    end
end)
