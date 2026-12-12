--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_fuel: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

local vRP = Proxy.getInterface("vRP")
local API = {}
Tunnel.bindInterface("Kronnos_fuel", API)

local sessions = {}
local locks = {}

local function round(value)
    return math.floor(value + 0.5)
end

local function notify(source, kind, message)
    TriggerClientEvent("Notify", source, kind, "POSTO", message, 5000)
end

local function takePayment(userId, method, amount)
    if amount <= 0 then return true end

    if method == "cash" and Config.PaymentMethods.cash then
        return vRP.tryGetInventoryItem(userId, "dinheiro", amount, true)
    end

    if method == "bank" and Config.PaymentMethods.bank then
        local balance = vRP.getBankMoney(userId) or 0
        if balance >= amount then
            vRP.setBankMoney(userId, balance - amount)
            return true
        end
    end

    return false
end

local function refund(userId, method, amount)
    if amount <= 0 then return end

    if method == "bank" then
        vRP.giveBankMoney(userId, amount)
    else
        vRP.giveMoney(userId, amount)
    end
end

local function validVehicle(source, netId)
    local vehicle = NetworkGetEntityFromNetworkId(parseInt(netId))
    if vehicle == 0 or not DoesEntityExist(vehicle) then return false end

    local ped = GetPlayerPed(source)
    if ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    local vehicleCoords = GetEntityCoords(vehicle)
    return #(playerCoords - vehicleCoords) <= (Config.MaxHoseDistance + 2.0)
end

local function isNearPump(source, pumpCoords)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end

    if type(pumpCoords) ~= "table" then return false end

    local pumpX = tonumber(pumpCoords.x)
    local pumpY = tonumber(pumpCoords.y)
    local pumpZ = tonumber(pumpCoords.z)
    if not pumpX or not pumpY or not pumpZ then return false end

    local playerCoords = GetEntityCoords(ped)
    local dx = playerCoords.x - pumpX
    local dy = playerCoords.y - pumpY
    local dz = playerCoords.z - pumpZ
    return math.sqrt(dx * dx + dy * dy + dz * dz) <= (Config.InteractionDistance + 3.0)
end

function API.getPlayerData()
    local source = source
    local userId = vRP.getUserId(source)
    if not userId then return nil end

    return {
        cash = vRP.getMoney(userId) or 0,
        bank = vRP.getBankMoney(userId) or 0,
        price = Config.PricePerLiter
    }
end

function API.beginFuel(netId, liters, paymentMethod, pumpCoords)
    local source = source
    local userId = vRP.getUserId(source)
    liters = tonumber(liters) or 0

    if not userId or locks[source] then return nil end
    if sessions[source] then
        notify(source, "negado", "Voce ja possui um abastecimento em andamento.")
        return nil
    end
    if not isNearPump(source, pumpCoords) then
        notify(source, "negado", "Voce nao esta em um posto de combustivel.")
        return nil
    end
    if not validVehicle(source, netId) then
        notify(source, "negado", "Veiculo muito distante.")
        return nil
    end

    liters = math.min(Config.MaxFuel, math.max(0, liters))
    if liters < Config.MinimumPurchase then
        notify(source, "negado", "Escolha ao menos "..Config.MinimumPurchase.." litro.")
        return nil
    end

    if paymentMethod ~= "cash" and paymentMethod ~= "bank" then
        return nil
    end

    local charged = round(liters * Config.PricePerLiter)
    locks[source] = true
    local paid = takePayment(userId, paymentMethod, charged)
    locks[source] = nil

    if not paid then
        notify(source, "negado", "Saldo insuficiente para abastecer.")
        return nil
    end

    local token = ("%s:%s:%s"):format(userId, os.time(), math.random(100000, 999999))
    local vehicle = NetworkGetEntityFromNetworkId(parseInt(netId))
    local startFuel = tonumber(Entity(vehicle).state.fuel) or 0
    sessions[source] = {
        token = token,
        userId = userId,
        netId = parseInt(netId),
        liters = liters,
        charged = charged,
        payment = paymentMethod,
        startFuel = math.min(Config.MaxFuel, math.max(0, startFuel)),
        startedAt = os.time()
    }

    return {
        token = token,
        liters = liters,
        charged = charged
    }
end

function API.finishFuel(token, deliveredLiters, finalFuel)
    local source = source
    local session = sessions[source]
    if not session or session.token ~= token then return false end

    deliveredLiters = math.min(session.liters, math.max(0, tonumber(deliveredLiters) or 0))
    finalFuel = math.min(
        Config.MaxFuel,
        session.startFuel + deliveredLiters,
        math.max(0, tonumber(finalFuel) or 0)
    )

    local actualCost = round(deliveredLiters * Config.PricePerLiter)
    local refundAmount = math.max(0, session.charged - actualCost)
    refund(session.userId, session.payment, refundAmount)

    if validVehicle(source, session.netId) then
        local vehicle = NetworkGetEntityFromNetworkId(session.netId)
        Entity(vehicle).state:set("fuel", finalFuel, true)
    end

    sessions[source] = nil
    return {
        cost = actualCost,
        refund = refundAmount
    }
end

function API.buyJerryCan(paymentMethod, pumpCoords)
    local source = source
    local userId = vRP.getUserId(source)
    if not userId or not Config.JerryCan.enabled then return false end
    if not isNearPump(source, pumpCoords) then
        notify(source, "negado", "Voce nao esta proximo de uma bomba de combustivel.")
        return false
    end

    if not takePayment(userId, paymentMethod, Config.JerryCan.purchasePrice) then
        notify(source, "negado", "Saldo insuficiente para comprar o galao.")
        return false
    end

    return true
end

function API.refillJerryCan(paymentMethod, pumpCoords)
    local source = source
    local userId = vRP.getUserId(source)
    if not userId or not Config.JerryCan.enabled then return false end
    if not isNearPump(source, pumpCoords) then
        notify(source, "negado", "Voce nao esta proximo de uma bomba de combustivel.")
        return false
    end

    if not takePayment(userId, paymentMethod, Config.JerryCan.refillPrice) then
        notify(source, "negado", "Saldo insuficiente para recarregar o galao.")
        return false
    end

    return true
end

RegisterNetEvent("Kronnos_fuel:syncFuel")
AddEventHandler("Kronnos_fuel:syncFuel", function(netId, fuel)
    local source = source
    local vehicle = NetworkGetEntityFromNetworkId(parseInt(netId))
    if vehicle == 0 or not DoesEntityExist(vehicle) then return end

    local ped = GetPlayerPed(source)
    if ped == 0 then return end
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then return end

    fuel = math.min(Config.MaxFuel, math.max(0, tonumber(fuel) or 0))
    Entity(vehicle).state:set("fuel", fuel, true)
end)

RegisterNetEvent("Kronnos_fuel:initializeFuel")
AddEventHandler("Kronnos_fuel:initializeFuel", function(netId, fuel)
    local source = source
    local vehicle = NetworkGetEntityFromNetworkId(parseInt(netId))
    if vehicle == 0 or not DoesEntityExist(vehicle) then return end
    if Entity(vehicle).state.fuel ~= nil then return end

    local ped = GetPlayerPed(source)
    if ped == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped then return end

    fuel = math.min(Config.MaxFuel, math.max(0, tonumber(fuel) or Config.MaxFuel))
    Entity(vehicle).state:set("fuel", fuel, true)
end)

AddEventHandler("playerDropped", function()
    local source = source
    local session = sessions[source]
    if session then
        refund(session.userId, session.payment, session.charged)
        sessions[source] = nil
    end
    locks[source] = nil
end)

CreateThread(function()
    while true do
        Wait(60000)
        local now = os.time()

        for playerSource, session in pairs(sessions) do
            if now - session.startedAt > 180 then
                refund(session.userId, session.payment, session.charged)
                sessions[playerSource] = nil
                notify(playerSource, "importante", "Abastecimento expirado. O valor foi devolvido.")
            end
        end
    end
end)
