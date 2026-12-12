--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: server.lua.

==========================================================
]]
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

vRP.prepare("kronnos_tuning/get_vehicle", "SELECT vehicle, properties FROM vrp_user_vehicles WHERE user_id = @user_id AND vehicle = @vehicle")
vRP.prepare("kronnos_tuning/update_vehicle", "UPDATE vrp_user_vehicles SET properties = @properties WHERE user_id = @user_id AND vehicle = @vehicle")

local sessions = {}
local cooldowns = {}

local function currentMs()
    return GetGameTimer()
end

local function notify(source, kind, message)
    TriggerClientEvent("Notify", source, kind, message, 5000)
end

local function decodeJson(value)
    if type(value) ~= "string" or value == "" then return {} end
    local ok, decoded = pcall(json.decode, value)
    if ok and type(decoded) == "table" then return decoded end
    return {}
end

local function encodeJson(value)
    local ok, encoded = pcall(json.encode, value)
    if ok then return encoded end
    return "{}"
end

local function deepSame(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end

    for key, value in pairs(a) do
        if not deepSame(value, b[key]) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end
    return true
end

local function clampNumber(value, minValue, maxValue, fallback)
    return KronnosTuning.ClampNumber(value, minValue, maxValue, fallback)
end

local function sanitizeColorArray(value, fallback)
    if type(value) ~= "table" then return fallback or { 255, 255, 255 } end
    return {
        clampNumber(value[1], 0, 255, 255),
        clampNumber(value[2], 0, 255, 255),
        clampNumber(value[3], 0, 255, 255)
    }
end

local function sanitizeBoolArray(value)
    if type(value) ~= "table" then return { false, false, false, false } end
    return {
        value[1] == true,
        value[2] == true,
        value[3] == true,
        value[4] == true
    }
end

local function sanitizeExtras(value)
    local extras = {}
    if type(value) ~= "table" then return extras end
    for key, enabled in pairs(value) do
        local id = tonumber(key)
        if id and id >= 0 and id <= 20 then
            extras[tostring(id)] = enabled == true
        end
    end
    return extras
end

local function sanitizeProperties(props)
    if type(props) ~= "table" then return nil end

    local clean = {
        schema = 2,
        model = clampNumber(props.model, 0, 9999999999, 0),
        plate = tostring(props.plate or ""):sub(1, 16),
        plateIndex = clampNumber(props.plateIndex, -1, 5, 0),
        engineHealth = clampNumber(props.engineHealth, -4000.0, 1000.0, 1000.0),
        bodyHealth = clampNumber(props.bodyHealth, 0.0, 1000.0, 1000.0),
        tankHealth = clampNumber(props.tankHealth, -4000.0, 1000.0, 1000.0),
        dirtLevel = clampNumber(props.dirtLevel, 0.0, 15.0, 0.0),
        color1 = clampNumber(props.color1, 0, 255, 0),
        color2 = clampNumber(props.color2, 0, 255, 0),
        pearlescentColor = clampNumber(props.pearlescentColor, 0, 255, 0),
        wheelColor = clampNumber(props.wheelColor, 0, 255, 0),
        dashboardColor = clampNumber(props.dashboardColor, 0, 255, 0),
        interiorColor = clampNumber(props.interiorColor, 0, 255, 0),
        windowTint = clampNumber(props.windowTint, -1, 6, -1),
        wheelType = clampNumber(props.wheelType, 0, 12, 0),
        customTires = props.customTires == true,
        customBackTires = props.customBackTires == true,
        modTurbo = props.modTurbo == true,
        modSmokeEnabled = props.modSmokeEnabled == true,
        modXenon = props.modXenon == true,
        xenonColor = clampNumber(props.xenonColor, 0, 255, 255),
        neonEnabled = sanitizeBoolArray(props.neonEnabled),
        neonColor = sanitizeColorArray(props.neonColor),
        tyreSmokeColor = sanitizeColorArray(props.tyreSmokeColor),
        livery = clampNumber(props.livery, -1, 255, -1),
        extras = sanitizeExtras(props.extras)
    }

    for key in pairs(KronnosTuning.ModSlots) do
        clean[key] = clampNumber(props[key], -1, 500, -1)
    end

    return clean
end

local function getNearbyShop(source)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return nil end

    local coords = GetEntityCoords(ped)
    for _, location in ipairs(Config.Locations or {}) do
        local distance = #(coords - location.coords)
        if distance <= Config.Security.MaxDistanceFromShop then
            return location, distance
        end
    end

    return nil
end

local function hasShopAccess(source, user_id, location)
    if Config.UsePermission and Config.Permission and Config.Permission ~= "" and not vRP.hasPermission(user_id, Config.Permission) then
        return false
    end

    if location and location.permission and location.permission ~= "" and not vRP.hasPermission(user_id, location.permission) then
        return false
    end

    return true
end

local function isOnCooldown(source, action)
    local key = ("%s:%s"):format(source, action or "default")
    local last = cooldowns[key]
    local now = currentMs()
    if last and now - last < Config.Security.CooldownMs then return true end
    cooldowns[key] = now
    return false
end

local function getEntityAndVehicleName(source, netId)
    local entity = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if entity == 0 or not DoesEntityExist(entity) then return nil, nil end

    local state = Entity(entity).state
    local modelName = state.garageModel
    if type(modelName) == "string" and modelName ~= "" then
        return entity, string.lower(modelName)
    end

    return entity, nil
end

local function validateVehicleAccess(source, user_id, netId)
    local entity, modelName = getEntityAndVehicleName(source, netId)
    if not entity then return false, "Veiculo nao encontrado." end

    local owner = Entity(entity).state.owner
    if Config.OnlyOwnerCanTune and tostring(owner) ~= tostring(user_id) then
        print(("[TUNING] Jogador %s tentou tunar veiculo sem posse valida. owner=%s"):format(user_id, tostring(owner)))
        return false, "Voce nao possui as chaves deste veiculo."
    end

    if not modelName then
        return false, "Este veiculo nao foi retirado pela garagem."
    end

    return true, nil, entity, modelName
end

local function getVehicleRow(user_id, modelName)
    local rows = vRP.query("kronnos_tuning/get_vehicle", { user_id = user_id, vehicle = modelName })
    if rows and rows[1] then return rows[1] end
    return nil
end

local function calculateChangedPrice(oldProps, newProps)
    local total = 0
    local changed = {}

    for key in pairs(Config.PriceGroups or {}) do
        local oldValue = oldProps and oldProps[key]
        local newValue = newProps and newProps[key]
        if newValue ~= nil and not deepSame(oldValue, newValue) then
            local price = KronnosTuning.GetPriceForKey(key, newValue)
            if price > 0 then
                total = total + price
                changed[#changed + 1] = { key = key, price = price }
            end
        end
    end

    return math.floor(total), changed
end

local function tryPayment(user_id, amount)
    amount = tonumber(amount) or 0
    if amount <= 0 then return true end

    if Config.PaymentType == "wallet" then
        return vRP.tryPayment(user_id, amount)
    elseif Config.PaymentType == "full" then
        return vRP.tryFullPayment(user_id, amount)
    end

    return vRP.tryWithdraw(user_id, amount)
end

local function createSession(source, netId, modelName, shopName, originalProps)
    local sessionId = ("%s:%s:%s"):format(source, currentMs(), math.random(100000, 999999))
    sessions[source] = {
        id = sessionId,
        netId = tonumber(netId),
        modelName = modelName,
        shopName = shopName,
        originalProps = originalProps,
        createdAt = currentMs()
    }
    return sessionId
end

local function requestOpen(source, netId, originalPropsJson)
    if isOnCooldown(source, "open") then return end

    local user_id = vRP.getUserId(source)
    if not user_id then return end

    local location = getNearbyShop(source)
    if not location then
        notify(source, "negado", "Voce esta longe de uma oficina.")
        return
    end

    if not hasShopAccess(source, user_id, location) then
        notify(source, "negado", "Voce nao tem permissao para usar esta oficina.")
        return
    end

    local ok, reason, _, modelName = validateVehicleAccess(source, user_id, netId)
    if not ok then
        notify(source, "negado", reason)
        return
    end

    local row = getVehicleRow(user_id, modelName)
    if not row and not Config.AllowServiceVehicles then
        notify(source, "negado", "Este veiculo nao esta vinculado a sua garagem.")
        return
    end

    local originalProps = nil
    if type(originalPropsJson) == "string" and #originalPropsJson <= Config.Security.MaxJsonBytes then
        originalProps = sanitizeProperties(decodeJson(originalPropsJson))
    end

    local sessionId = createSession(source, netId, modelName, location.name, originalProps)
    TriggerClientEvent("Kronnos_tuning:openAuthorized", source, sessionId, tonumber(netId), modelName, location.name)
end

local function confirmTuning(source, sessionId, netId, propsJson)
    if isOnCooldown(source, "confirm") then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Aguarde alguns segundos antes de salvar novamente.")
        return
    end

    local user_id = vRP.getUserId(source)
    if not user_id then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Passaporte invalido.")
        return
    end

    local session = sessions[source]
    if not session or session.id ~= sessionId or tonumber(session.netId) ~= tonumber(netId) then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Sessao de tunagem invalida.")
        return
    end

    if currentMs() - session.createdAt > Config.Security.SessionTimeoutMs then
        sessions[source] = nil
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Sessao de tunagem expirada.")
        return
    end

    local location = getNearbyShop(source)
    if not location then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Veiculo longe da oficina.")
        return
    end

    local ok, reason, _, modelName = validateVehicleAccess(source, user_id, netId)
    if not ok then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, reason)
        return
    end

    if modelName ~= session.modelName then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Veiculo diferente da sessao iniciada.")
        return
    end

    if type(propsJson) ~= "string" or #propsJson > Config.Security.MaxJsonBytes then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Dados de tunagem invalidos.")
        return
    end

    local decoded = decodeJson(propsJson)
    local cleanProps = sanitizeProperties(decoded)
    if not cleanProps then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Tunagem invalida.")
        return
    end

    local row = getVehicleRow(user_id, modelName)
    if not row then
        if Config.AllowServiceVehicles then
            TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Veiculos de servico nao possuem salvamento permanente.")
        else
            TriggerClientEvent("Kronnos_tuning:saveResult", source, false, "Veiculo nao encontrado na garagem.")
        end
        return
    end

    local rawOldProps = tostring(row.properties or "")
    local decodedOldProps = decodeJson(row.properties)
    local useSessionBase = rawOldProps == "" or rawOldProps == "{}" or rawOldProps == "null" or decodedOldProps.schema ~= 2
    local oldProps = nil
    if useSessionBase and session.originalProps then
        oldProps = session.originalProps
    else
        oldProps = sanitizeProperties(decodedOldProps) or session.originalProps or {}
    end
    local totalPrice = calculateChangedPrice(oldProps, cleanProps)

    if not tryPayment(user_id, totalPrice) then
        TriggerClientEvent("Kronnos_tuning:saveResult", source, false, ("Saldo insuficiente. Necessario $%s."):format(totalPrice))
        return
    end

    vRP.execute("kronnos_tuning/update_vehicle", {
        user_id = user_id,
        vehicle = modelName,
        properties = encodeJson(cleanProps)
    })

    sessions[source] = nil
    print(("[TUNING] Tunagem salva: user_id=%s vehicle=%s price=%s"):format(user_id, modelName, totalPrice))
    TriggerClientEvent("Kronnos_tuning:saveResult", source, true, ("Tunagem salva. Valor: $%s."):format(totalPrice))
end

RegisterNetEvent("Kronnos_tuning:requestOpen", function(netId, originalPropsJson)
    requestOpen(source, netId, originalPropsJson)
end)

RegisterNetEvent("Kronnos_tuning:confirm", function(sessionId, netId, propsJson)
    local src = source
    local ok, err = pcall(confirmTuning, src, sessionId, netId, propsJson)
    if not ok then
        print("[TUNING] Erro ao salvar tunagem: " .. tostring(err))
        TriggerClientEvent("Kronnos_tuning:saveResult", src, false, "Erro interno ao salvar tunagem.")
    end
end)

RegisterNetEvent("tuning:requestOpen", function(netId, originalPropsJson)
    requestOpen(source, netId, originalPropsJson)
end)

RegisterNetEvent("tuning:saveVehicleTuning", function(sessionId, netId, propsJson)
    local src = source
    local ok, err = pcall(confirmTuning, src, sessionId, netId, propsJson)
    if not ok then
        print("[TUNING] Erro ao salvar tunagem: " .. tostring(err))
        TriggerClientEvent("Kronnos_tuning:saveResult", src, false, "Erro interno ao salvar tunagem.")
    end
end)

AddEventHandler("playerDropped", function()
    sessions[source] = nil
    local prefix = tostring(source) .. ":"
    for key in pairs(cooldowns) do
        if key:sub(1, #prefix) == prefix then cooldowns[key] = nil end
    end
end)

exports("GetSavedTuning", function(user_id, vehicle)
    local row = getVehicleRow(user_id, string.lower(tostring(vehicle or "")))
    return row and row.properties or nil
end)

exports("LoadVehicleTuning", function(user_id, vehicle)
    local row = getVehicleRow(user_id, string.lower(tostring(vehicle or "")))
    return row and decodeJson(row.properties) or nil
end)

exports("SaveVehicleTuning", function(user_id, vehicle, data)
    if not user_id or not vehicle then return false end
    local properties = type(data) == "string" and data or encodeJson(sanitizeProperties(data) or {})
    vRP.execute("kronnos_tuning/update_vehicle", {
        user_id = user_id,
        vehicle = string.lower(tostring(vehicle)),
        properties = properties
    })
    return true
end)
