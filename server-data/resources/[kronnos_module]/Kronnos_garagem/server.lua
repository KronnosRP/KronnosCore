--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_garagem: server.lua.

==========================================================
]]
print("[KRONNOS CORE] BOOTSTRAP: Iniciando Garagem V3.0 (Full Persistence & Access Control)...")

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

-- ==========================================
-- PREPARAÇÃO SQL (CLEAN BOOT - SEM ALTER TABLES)
-- ==========================================
vRP.prepare("kronnos_garage/create_table", "CREATE TABLE IF NOT EXISTS kronnos_garages_data (id VARCHAR(50) PRIMARY KEY, name VARCHAR(100), blip_coords LONGTEXT, spawn_coords LONGTEXT, blip_sprite INT, blip_color INT, slots INT, type VARCHAR(50) DEFAULT 'public', permission VARCHAR(100) DEFAULT '')")

vRP.prepare("kronnos_garage/get_vehicles", "SELECT vehicle, engine, body, fuel, state, properties FROM vrp_user_vehicles WHERE user_id = @user_id")
vRP.prepare("kronnos_garage/get_out_vehicles", "SELECT user_id, vehicle FROM vrp_user_vehicles WHERE state = 0")
vRP.prepare("kronnos_garage/update_state", "UPDATE vrp_user_vehicles SET state = @state, engine = @engine, body = @body, fuel = @fuel, properties = @properties WHERE user_id = @user_id AND vehicle = @vehicle")
vRP.prepare("kronnos_garage/update_state_only", "UPDATE vrp_user_vehicles SET state = @state WHERE user_id = @user_id AND vehicle = @vehicle")

vRP.prepare("kronnos_garage/insert_garage", "INSERT INTO kronnos_garages_data (id, name, blip_coords, spawn_coords, blip_sprite, blip_color, slots, type, permission) VALUES (@id, @name, @blip_coords, @spawn_coords, @blip_sprite, @blip_color, @slots, @type, @permission) ON DUPLICATE KEY UPDATE name = @name, blip_coords = @blip_coords, spawn_coords = @spawn_coords, blip_sprite = @blip_sprite, blip_color = @blip_color, type = @type, permission = @permission")
vRP.prepare("kronnos_garage/insert_default_garage", "INSERT IGNORE INTO kronnos_garages_data (id, name, blip_coords, spawn_coords, blip_sprite, blip_color, slots, type, permission) VALUES (@id, @name, @blip_coords, @spawn_coords, @blip_sprite, @blip_color, @slots, 'public', '')")
vRP.prepare("kronnos_garage/get_all_garages", "SELECT * FROM kronnos_garages_data")
vRP.prepare("kronnos_garage/delete_garage", "DELETE FROM kronnos_garages_data WHERE id = @id")

GlobalGarages = {}
local memoryLocks = {}
local spawnedEntities = {}

local function VehicleKey(user_id, modelName)
    return string.format("%s:%s", tostring(user_id), string.lower(tostring(modelName)))
end

local function GetEntityOwner(entity)
    if not DoesEntityExist(entity) then return nil end
    return tonumber(Entity(entity).state.owner)
end

local function GetEntityGarageModel(entity)
    if not DoesEntityExist(entity) then return nil end
    local modelName = Entity(entity).state.garageModel
    if type(modelName) == "string" and modelName ~= "" then
        return string.lower(modelName)
    end
    return nil
end

local function FindActiveVehicle(user_id, modelName)
    local key = VehicleKey(user_id, modelName)
    local storedNetId = spawnedEntities[key]

    if storedNetId then
        local storedEntity = NetworkGetEntityFromNetworkId(storedNetId)
        if DoesEntityExist(storedEntity) and GetEntityOwner(storedEntity) == tonumber(user_id) then
            return storedEntity, storedNetId
        end
        spawnedEntities[key] = nil
    end

    local targetHash = GetHashKey(modelName)
    local vehicles = GetAllVehicles() or {}
    for _, entity in ipairs(vehicles) do
        if DoesEntityExist(entity) and GetEntityOwner(entity) == tonumber(user_id) then
            local garageModel = GetEntityGarageModel(entity)
            if garageModel == string.lower(modelName) or (not garageModel and GetEntityModel(entity) == targetHash) then
                local netId = NetworkGetNetworkIdFromEntity(entity)
                Entity(entity).state:set("garageModel", string.lower(modelName), true)
                spawnedEntities[key] = netId
                return entity, netId
            end
        end
    end

    return nil, nil
end

local function RecoverMissingVehicle(user_id, modelName)
    local entity = FindActiveVehicle(user_id, modelName)
    if entity then return false end

    vRP.execute("kronnos_garage/update_state_only", {
        state = 1,
        user_id = user_id,
        vehicle = modelName
    })
    spawnedEntities[VehicleKey(user_id, modelName)] = nil
    return true
end

local function ReconcileOutVehicles()
    local rows = vRP.query("kronnos_garage/get_out_vehicles", {})
    local recovered = 0
    local active = 0

    for _, row in ipairs(rows) do
        if RecoverMissingVehicle(row.user_id, row.vehicle) then
            recovered = recovered + 1
        else
            active = active + 1
        end
    end

    print(string.format("[KRONNOS CORE] Garagem reconciliada: %s ativos / %s recuperados.", active, recovered))
end

-- ==========================================
-- INICIALIZAÇÃO
-- ==========================================
CreateThread(function()
    vRP.execute("kronnos_garage/create_table", {})
    Wait(1000)

    for id, garage in pairs(Config.PublicGarages or {}) do
        if garage.locations then
            for i, loc in ipairs(garage.locations) do
                local slotsCount = loc.spawnCoords.x and 1 or #loc.spawnCoords
                vRP.execute("kronnos_garage/insert_default_garage", {
                    id = id .. "_" .. i,
                    name = garage.name,
                    blip_coords = json.encode(loc.blipCoords),
                    spawn_coords = json.encode(loc.spawnCoords),
                    blip_sprite = garage.sprite or 357,
                    blip_color = garage.color or 3,
                    slots = slotsCount
                })
            end
        else
            local slotsCount = garage.spawnCoords.x and 1 or #garage.spawnCoords
            vRP.execute("kronnos_garage/insert_default_garage", {
                id = id,
                name = garage.name,
                blip_coords = json.encode(garage.blipCoords),
                spawn_coords = json.encode(garage.spawnCoords),
                blip_sprite = garage.sprite or 357,
                blip_color = garage.color or 3,
                slots = slotsCount
            })
        end
    end

    for id, garage in pairs(Config.PoliceGarages or {}) do
        if garage.locations then
            for i, loc in ipairs(garage.locations) do
                local slotsCount = loc.spawnCoords.x and 1 or #loc.spawnCoords
                vRP.execute("kronnos_garage/insert_garage", {
                    id = id .. "_" .. i,
                    name = garage.name,
                    blip_coords = json.encode(loc.blipCoords),
                    spawn_coords = json.encode(loc.spawnCoords),
                    blip_sprite = garage.sprite or 60,
                    blip_color = garage.color or 38,
                    slots = slotsCount,
                    type = garage.type,
                    permission = garage.permission
                })
            end
        else
            local slotsCount = garage.spawnCoords.x and 1 or #garage.spawnCoords
            vRP.execute("kronnos_garage/insert_garage", {
                id = id,
                name = garage.name,
                blip_coords = json.encode(garage.blipCoords),
                spawn_coords = json.encode(garage.spawnCoords),
                blip_sprite = garage.sprite or 60,
                blip_color = garage.color or 38,
                slots = slotsCount,
                type = garage.type,
                permission = garage.permission
            })
        end
    end
    
    local rows = vRP.query("kronnos_garage/get_all_garages", {})
    for _, row in ipairs(rows) do
        GlobalGarages[row.id] = {
            name = row.name, blipCoords = json.decode(row.blip_coords), spawnCoords = json.decode(row.spawn_coords),
            sprite = row.blip_sprite, color = row.blip_color, slots = row.slots,
            type = row.type or "public", permission = row.permission or ""
        }
    end
    Wait(2000)
    ReconcileOutVehicles()
    print("[KRONNOS CORE] Ready! " .. #rows .. " Garagens / Security & Persistence Active.")
end)

CreateThread(function()
    while true do
        Wait(30000)

        for key, netId in pairs(spawnedEntities) do
            local entity = NetworkGetEntityFromNetworkId(netId)
            if not DoesEntityExist(entity) then
                local ownerId, modelName = string.match(key, "^([^:]+):(.+)$")
                if ownerId and modelName then
                    vRP.execute("kronnos_garage/update_state_only", {
                        state = 1,
                        user_id = tonumber(ownerId) or ownerId,
                        vehicle = modelName
                    })
                end
                spawnedEntities[key] = nil
            end
        end
    end
end)

AddEventHandler("vRP:playerSpawn", function(user_id, source, first_spawn)
    if first_spawn then TriggerClientEvent("kronnos_garage:syncGarages", source, GlobalGarages) end
end)

RegisterNetEvent("kronnos_garage:requestInitialSync", function() TriggerClientEvent("kronnos_garage:syncGarages", source, GlobalGarages) end)

-- ==========================================
-- SISTEMA ADMIN (CRUD DE GARAGENS)
-- ==========================================
RegisterCommand("criargaragem", function(source, args, rawCommand)
    local src = source
    local user_id = vRP.getUserId(src)
    if not user_id then return end
    if vRP.hasPermission(user_id, Config.Security.AdminPermission) then TriggerClientEvent("kronnos_garage:openAdminForm", src) else TriggerClientEvent("Notify", src, "negado", "Permissão negada.") end
end)

RegisterNetEvent("kronnos_garage:saveNewGarage", function(data)
    local src = source
    local user_id = vRP.getUserId(src)
    if not vRP.hasPermission(user_id, Config.Security.AdminPermission) then return end

    local id = string.lower(data.id)
    local blipCoordsJson = json.encode(data.coords)
    local spawnCoordsJson = json.encode(data.spawnCoords)
    local perm = (data.permission and data.permission ~= "") and data.permission or ""

    vRP.execute("kronnos_garage/insert_garage", { id = id, name = data.name, blip_coords = blipCoordsJson, spawn_coords = spawnCoordsJson, blip_sprite = data.blip, blip_color = data.color, slots = data.slots or 1, type = data.type, permission = perm })
    GlobalGarages[id] = { name = data.name, blipCoords = data.coords, spawnCoords = data.spawnCoords, sprite = data.blip, color = data.color, slots = data.slots or 1, type = data.type, permission = perm }
    TriggerClientEvent("kronnos_garage:syncGarages", -1, GlobalGarages)
    TriggerClientEvent("Notify", src, "sucesso", "Acesso à garagem configurado.")

end)

RegisterNetEvent("kronnos_garage:deleteGarage", function(garageId)
    local src = source
    local user_id = vRP.getUserId(src)
    if not vRP.hasPermission(user_id, Config.Security.AdminPermission) then return end
    vRP.execute("kronnos_garage/delete_garage", { id = garageId })
    GlobalGarages[garageId] = nil
    TriggerClientEvent("kronnos_garage:syncGarages", -1, GlobalGarages)
    TriggerClientEvent("Notify", src, "sucesso", "Garagem removida.")
end)

-- ==========================================
-- GATEKEEPER & FILTRAGEM DE VEÍCULOS
-- ==========================================
local function IsVehicleAllowed(model, gType)
    local cfg = Config.Types[gType]
    if not cfg or not cfg.isExclusive then return true end
    for _, allowed in ipairs(cfg.whitelist) do if string.lower(model) == string.lower(allowed) then return true end end
    return false
end

RegisterNetEvent("kronnos_garage:requestOpen", function(garageId)
    local src = source
    local user_id = vRP.getUserId(src)
    if not user_id then return end

    local garage = GlobalGarages[garageId]
    if not garage then return end

    if garage.permission ~= "" and not vRP.hasPermission(user_id, garage.permission) then
        TriggerClientEvent("Notify", src, "negado", "Seu nível de acesso é insuficiente para esta garagem.") return
    end

    local vehicles = vRP.query("kronnos_garage/get_vehicles", { user_id = user_id })
    local filteredVehicles = {}
    local ownedModels = {}

    for _, v in ipairs(vehicles) do
        ownedModels[string.lower(v.vehicle)] = true
        if IsVehicleAllowed(v.vehicle, garage.type) then
            v.state = tonumber(v.state) or 1
            if v.state == 0 and RecoverMissingVehicle(user_id, v.vehicle) then
                v.state = 1
            end
            v.impoundFee = Config.Fees.Impound
            v.insuranceFee = Config.Fees.Insurance
            table.insert(filteredVehicles, v)
        end
    end

    local cfg = Config.Types[garage.type]
    if cfg and cfg.isExclusive and cfg.whitelist then
        for _, allowed in ipairs(cfg.whitelist) do
            if not ownedModels[string.lower(allowed)] then
                table.insert(filteredVehicles, {
                    vehicle = allowed,
                    engine = 1000,
                    body = 1000,
                    fuel = 100,
                    state = 1,
                    properties = "{}",
                    impoundFee = 0,
                    insuranceFee = 0
                })
            end
        end
    end

    TriggerClientEvent("kronnos_garage:openAuthorized", src, garageId, garage.name, filteredVehicles)
end)

-- ==========================================
-- PAGAMENTO DE TAXAS (SEGURO E APREENSÃO)
-- ==========================================
RegisterNetEvent("kronnos_garage:payFee", function(modelName, feeType)
    local src = source
    local user_id = vRP.getUserId(src)
    if not user_id then return end

    local lockKey = string.format("%s:%s:fee", user_id, modelName)
    if memoryLocks[lockKey] then return end
    memoryLocks[lockKey] = os.time()

    local rows = vRP.query("kronnos_garage/get_vehicles", { user_id = user_id })
    local vehData = nil
    for _, v in ipairs(rows) do if string.lower(v.vehicle) == string.lower(modelName) then vehData = v break end end
    
    if not vehData then memoryLocks[lockKey] = nil return end

    vehData.state = tonumber(vehData.state) or 1

    local amount = 0
    local successMsg = ""

    if feeType == "insurance" and vehData.state == 0 then
        if RecoverMissingVehicle(user_id, modelName) then
            memoryLocks[lockKey] = nil
            TriggerClientEvent("Notify", src, "sucesso", "Veículo perdido recuperado automaticamente.")
            TriggerClientEvent("kronnos_garage:refreshUI", src)
            return
        end
        amount = Config.Fees.Insurance
        successMsg = "Seguro acionado! Veículo recuperado e entregue na garagem."
    elseif feeType == "impound" and vehData.state == 2 then
        amount = Config.Fees.Impound
        successMsg = "Taxa de apreensão paga! O veículo foi liberado."
    else
        memoryLocks[lockKey] = nil
        TriggerClientEvent("Notify", src, "negado", "Este veículo não necessita deste pagamento no momento.")
        return
    end

    if vRP.tryFullPayment(user_id, amount) then
        vRP.execute("kronnos_garage/update_state_only", { state = 1, user_id = user_id, vehicle = modelName })
        TriggerClientEvent("Notify", src, "sucesso", successMsg)
        TriggerClientEvent("kronnos_garage:refreshUI", src)
    else
        TriggerClientEvent("Notify", src, "negado", "Fundos insuficientes. Necessário $"..amount)
    end
    
    SetTimeout(2000, function() memoryLocks[lockKey] = nil end)
end)

-- ==========================================
-- ENGINE DE SPAWN (ONESYNC + PROPERTIES)
-- ==========================================
RegisterNetEvent("kronnos_garage:requestSpawn", function(modelName, garageId, overrideCoords)
    local src = source
    local user_id = vRP.getUserId(src)
    if not user_id then return end

    local lockKey = VehicleKey(user_id, modelName)
    if memoryLocks[lockKey] then TriggerClientEvent("Notify", src, "negado", "Em processamento.") return end
    
    local garageData = GlobalGarages[garageId]
    if not garageData then return end
    if garageData.permission ~= "" and not vRP.hasPermission(user_id, garageData.permission) then return end
    if not IsVehicleAllowed(modelName, garageData.type) then return end

    memoryLocks[lockKey] = os.time()

    local rows = vRP.query("kronnos_garage/get_vehicles", { user_id = user_id })
    local vehData = nil
    for _, v in ipairs(rows) do if string.lower(v.vehicle) == string.lower(modelName) then vehData = v break end end

    local isServiceVehicle = false
    if not vehData and garageData.type and Config.Types[garageData.type] and Config.Types[garageData.type].isExclusive then
        local cfg = Config.Types[garageData.type]
        if cfg.whitelist then
            for _, allowed in ipairs(cfg.whitelist) do
                if string.lower(modelName) == string.lower(allowed) then
                    vehData = { state = 1, fuel = 100, properties = "{}" }
                    isServiceVehicle = true
                    break
                end
            end
        end
    end

    if vehData then
        vehData.state = tonumber(vehData.state) or 1
        if vehData.state == 0 and not isServiceVehicle and RecoverMissingVehicle(user_id, modelName) then
            vehData.state = 1
        end
    end

    if not vehData or vehData.state ~= 1 then
        memoryLocks[lockKey] = nil
        TriggerClientEvent("Notify", src, "negado", "Veículo indisponível. Verifique taxas ou apreensão.")
        return
    end

    local activeEntity = FindActiveVehicle(user_id, modelName)
    if activeEntity then
        vRP.execute("kronnos_garage/update_state_only", { state = 0, user_id = user_id, vehicle = modelName })
        memoryLocks[lockKey] = nil
        TriggerClientEvent("Notify", src, "negado", "Este veículo já está fora da garagem.")
        return
    end

    local spawnPoints = garageData.spawnCoords.x and { garageData.spawnCoords } or garageData.spawnCoords
    local selectedSpawn = nil

    if type(overrideCoords) == "table" then
        local overrideX = tonumber(overrideCoords.x)
        local overrideY = tonumber(overrideCoords.y)
        local overrideZ = tonumber(overrideCoords.z)

        for _, spawnPoint in ipairs(spawnPoints) do
            if overrideX and overrideY and overrideZ then
                local dx = overrideX - tonumber(spawnPoint.x)
                local dy = overrideY - tonumber(spawnPoint.y)
                local dz = overrideZ - tonumber(spawnPoint.z)
                if math.sqrt(dx * dx + dy * dy + dz * dz) <= 1.0 then
                    selectedSpawn = spawnPoint
                    break
                end
            end
        end
    elseif overrideCoords == nil then
        selectedSpawn = spawnPoints[1]
    end

    if not selectedSpawn then
        memoryLocks[lockKey] = nil
        TriggerClientEvent("Notify", src, "negado", "Vaga de garagem invalida.")
        return
    end

    local spawnX = selectedSpawn.x
    local spawnY = selectedSpawn.y
    local spawnZ = selectedSpawn.z
    local spawnH = selectedSpawn.h

    local vehEntity = CreateVehicle(GetHashKey(modelName), spawnX, spawnY, spawnZ, spawnH, true, true)
    local spawnDeadline = GetGameTimer() + 5000
    while vehEntity ~= 0 and not DoesEntityExist(vehEntity) and GetGameTimer() < spawnDeadline do Wait(10) end

    if vehEntity == 0 or not DoesEntityExist(vehEntity) then
        memoryLocks[lockKey] = nil
        vRP.execute("kronnos_garage/update_state_only", { state = 1, user_id = user_id, vehicle = modelName })
        TriggerClientEvent("Notify", src, "negado", "Falha ao criar o veículo. Ele continua guardado.")
        return
    end

    local netId = NetworkGetNetworkIdFromEntity(vehEntity)
    
    Entity(vehEntity).state:set("owner", user_id, true)
    Entity(vehEntity).state:set("garageModel", string.lower(modelName), true)
    Entity(vehEntity).state:set("locked", true, true)
    if Config.Modules.FuelSystem then
        local savedFuel = math.min(100.0, math.max(0.0, tonumber(vehData.fuel) or 100.0))
        Entity(vehEntity).state:set("fuel", savedFuel, true)
    end

    spawnedEntities[lockKey] = netId
    vRP.execute("kronnos_garage/update_state_only", { state = 0, user_id = user_id, vehicle = modelName })
    
    TriggerClientEvent("kronnos_garage:spawnSuccess", src, netId, modelName, vehData.properties)
    SetTimeout(Config.Security.SpawnTimeoutMs, function() memoryLocks[lockKey] = nil end)
end)

-- ==========================================
-- STORE COM EXTRAÇÃO DE PROPERTIES
-- ==========================================
RegisterNetEvent("kronnos_garage:storeVehicle", function(netId, modelName, healthData, propsJson)
    local src = source
    local user_id = vRP.getUserId(src)
    if not user_id then return end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(entity) then return end
    if Entity(entity).state.owner ~= user_id then TriggerClientEvent("Notify", src, "negado", "Chaves inválidas.") return end

    local entityModelName = GetEntityGarageModel(entity)
    if entityModelName then modelName = entityModelName end

    local lockKey = VehicleKey(user_id, modelName)
    vRP.execute("kronnos_garage/update_state", {
        state = 1, engine = healthData.engine, body = healthData.body, fuel = healthData.fuel, 
        properties = propsJson, user_id = user_id, vehicle = modelName
    })

    DeleteEntity(entity)
    spawnedEntities[lockKey] = nil
    TriggerClientEvent("Notify", src, "sucesso", "Veículo recolhido.")
end)

-- ==========================================
-- TRAVAS E COMANDOS EXTRAS
-- ==========================================
RegisterNetEvent("kronnos_garage:toggleLock", function(netId)
    local src = source
    local user_id = vRP.getUserId(src)
    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) and GetEntityOwner(entity) == tonumber(user_id) then
        local currentState = Entity(entity).state.locked
        Entity(entity).state:set("locked", not currentState, true)
        TriggerClientEvent("kronnos_garage:playLockEffects", -1, netId, not currentState)
    end
end)

-- FIX: Evento que recebe o DV do admin e muda o carro para State = 1 no banco de dados ANTES de apagar
RegisterNetEvent("kronnos_garage:adminStoreVehicle", function(netId)
    local src = source
    local user_id = vRP.getUserId(src)
    if not vRP.hasPermission(user_id, Config.Security.AdminPermission) then return end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(entity) then
        local ownerId = GetEntityOwner(entity)
        local modelName = GetEntityGarageModel(entity)
        if ownerId and modelName then
            vRP.execute("kronnos_garage/update_state_only", { state = 1, user_id = ownerId, vehicle = modelName })
            spawnedEntities[VehicleKey(ownerId, modelName)] = nil
            return
        end
    end

    for lockKey, storedNetId in pairs(spawnedEntities) do
        if storedNetId == netId then
            local separatorPos = string.find(lockKey, ":")
            if separatorPos then
                local owner_id = string.sub(lockKey, 1, separatorPos - 1)
                local modelName = string.sub(lockKey, separatorPos + 1)
                vRP.execute("kronnos_garage/update_state_only", { state = 1, user_id = owner_id, vehicle = modelName })
                spawnedEntities[lockKey] = nil
            end
            break
        end
    end
end)

RegisterCommand("dv", function(source, args, rawCommand)
    local src = source
    local user_id = vRP.getUserId(src)
    if vRP.hasPermission(user_id, Config.Security.AdminPermission) then TriggerClientEvent("kronnos_garage:dv", src) end
end)
