--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: client.lua.

==========================================================
]]
local tuning = {
    active = false,
    vehicle = 0,
    cam = nil,
    sessionId = nil,
    originalProps = nil,
    cameraView = Config.Camera.default,
    cameraDistance = Config.Camera.distance,
    nuiReady = false,
    awaitingSave = false
}

local tuningBlips = {}

local function DebugMsg(message)
    --print(("^5[Kronnos Tuning]^7 %s"):format(tostring(message)))
end

local function notify(kind, message, time)
    TriggerEvent("Notify", kind, message, time or 5000)
end

local function drawText3D(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 220)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(sx, sy)
    local factor = string.len(text) / 370
    DrawRect(sx, sy + 0.0125, 0.02 + factor, 0.032, 0, 0, 0, 115)
end

local function getLabelFromMod(vehicle, slot, index)
    local label = GetModTextLabel(vehicle, slot, index)
    if label and label ~= "" then
        local text = GetLabelText(label)
        if text and text ~= "NULL" then return text end
    end
    if index == -1 then return "Original" end
    return ("Opcao %02d"):format(index + 1)
end

local function safeNumber(value, fallback)
    local number = tonumber(value)
    if number == nil then return fallback end
    return number
end

local function getVehicleProperties(vehicle)
    if not DoesEntityExist(vehicle) then return nil end

    SetVehicleModKit(vehicle, 0)

    local color1, color2 = GetVehicleColours(vehicle)
    local pearlescentColor, wheelColor = GetVehicleExtraColours(vehicle)
    local neonR, neonG, neonB = GetVehicleNeonLightsColour(vehicle)
    local smokeR, smokeG, smokeB = GetVehicleTyreSmokeColor(vehicle)

    local props = {
        schema = 2,
        model = GetEntityModel(vehicle),
        plate = GetVehicleNumberPlateText(vehicle),
        plateIndex = GetVehicleNumberPlateTextIndex(vehicle),
        engineHealth = GetVehicleEngineHealth(vehicle),
        bodyHealth = GetVehicleBodyHealth(vehicle),
        tankHealth = GetVehiclePetrolTankHealth(vehicle),
        dirtLevel = GetVehicleDirtLevel(vehicle),
        color1 = color1,
        color2 = color2,
        pearlescentColor = pearlescentColor,
        wheelColor = wheelColor,
        dashboardColor = GetVehicleDashboardColour(vehicle),
        interiorColor = GetVehicleInteriorColour(vehicle),
        windowTint = GetVehicleWindowTint(vehicle),
        wheelType = GetVehicleWheelType(vehicle),
        customTires = GetVehicleModVariation(vehicle, 23),
        customBackTires = GetVehicleModVariation(vehicle, 24),
        modTurbo = IsToggleModOn(vehicle, 18),
        modSmokeEnabled = IsToggleModOn(vehicle, 20),
        modXenon = IsToggleModOn(vehicle, 22),
        xenonColor = GetVehicleXenonLightsColor(vehicle),
        neonEnabled = {
            IsVehicleNeonLightEnabled(vehicle, 0),
            IsVehicleNeonLightEnabled(vehicle, 1),
            IsVehicleNeonLightEnabled(vehicle, 2),
            IsVehicleNeonLightEnabled(vehicle, 3)
        },
        neonColor = { neonR, neonG, neonB },
        tyreSmokeColor = { smokeR, smokeG, smokeB },
        livery = GetVehicleLivery(vehicle),
        extras = {}
    }

    for key, slot in pairs(KronnosTuning.ModSlots) do
        props[key] = GetVehicleMod(vehicle, slot)
    end

    for extraId = 0, 14 do
        if DoesExtraExist(vehicle, extraId) then
            props.extras[tostring(extraId)] = IsVehicleExtraTurnedOn(vehicle, extraId)
        end
    end

    return props
end

local function setVehicleProperties(vehicle, props)
    if not DoesEntityExist(vehicle) or type(props) ~= "table" then return false end

    SetVehicleModKit(vehicle, 0)

    if props.plateIndex ~= nil then SetVehicleNumberPlateTextIndex(vehicle, safeNumber(props.plateIndex, 0)) end
    if props.engineHealth ~= nil then SetVehicleEngineHealth(vehicle, safeNumber(props.engineHealth, 1000.0)) end
    if props.bodyHealth ~= nil then SetVehicleBodyHealth(vehicle, safeNumber(props.bodyHealth, 1000.0)) end
    if props.tankHealth ~= nil then SetVehiclePetrolTankHealth(vehicle, safeNumber(props.tankHealth, 1000.0)) end
    if props.dirtLevel ~= nil then SetVehicleDirtLevel(vehicle, safeNumber(props.dirtLevel, 0.0)) end

    if props.color1 ~= nil then SetVehicleColours(vehicle, safeNumber(props.color1, 0), safeNumber(props.color2, props.color1)) end
    if props.pearlescentColor ~= nil or props.wheelColor ~= nil then
        local _, currentWheel = GetVehicleExtraColours(vehicle)
        SetVehicleExtraColours(vehicle, safeNumber(props.pearlescentColor, 0), safeNumber(props.wheelColor, currentWheel))
    end
    if props.dashboardColor ~= nil then SetVehicleDashboardColour(vehicle, safeNumber(props.dashboardColor, 0)) end
    if props.interiorColor ~= nil then SetVehicleInteriorColour(vehicle, safeNumber(props.interiorColor, 0)) end
    if props.windowTint ~= nil then SetVehicleWindowTint(vehicle, safeNumber(props.windowTint, 0)) end
    if props.wheelType ~= nil then SetVehicleWheelType(vehicle, safeNumber(props.wheelType, 0)) end

    for key, slot in pairs(KronnosTuning.ModSlots) do
        if props[key] ~= nil then
            local custom = false
            if slot == 23 then custom = props.customTires == true end
            if slot == 24 then custom = props.customBackTires == true end
            SetVehicleMod(vehicle, slot, safeNumber(props[key], -1), custom)
        end
    end

    if props.modTurbo ~= nil then ToggleVehicleMod(vehicle, 18, props.modTurbo == true) end
    if props.modSmokeEnabled ~= nil then ToggleVehicleMod(vehicle, 20, props.modSmokeEnabled == true) end
    if props.modXenon ~= nil then ToggleVehicleMod(vehicle, 22, props.modXenon == true) end
    if props.xenonColor ~= nil then SetVehicleXenonLightsColor(vehicle, safeNumber(props.xenonColor, 255)) end

    if type(props.neonEnabled) == "table" then
        for i = 0, 3 do SetVehicleNeonLightEnabled(vehicle, i, props.neonEnabled[i + 1] == true) end
    end
    if type(props.neonColor) == "table" then
        SetVehicleNeonLightsColour(vehicle, safeNumber(props.neonColor[1], 255), safeNumber(props.neonColor[2], 255), safeNumber(props.neonColor[3], 255))
    end
    if type(props.tyreSmokeColor) == "table" then
        SetVehicleTyreSmokeColor(vehicle, safeNumber(props.tyreSmokeColor[1], 255), safeNumber(props.tyreSmokeColor[2], 255), safeNumber(props.tyreSmokeColor[3], 255))
    end

    if props.livery ~= nil and safeNumber(props.livery, -1) >= 0 then SetVehicleLivery(vehicle, safeNumber(props.livery, 0)) end

    if type(props.extras) == "table" then
        for extraId, enabled in pairs(props.extras) do
            local id = tonumber(extraId)
            if id and DoesExtraExist(vehicle, id) then SetVehicleExtra(vehicle, id, enabled and 0 or 1) end
        end
    end

    return true
end

local function applyVehicleTuning(vehicle, tuningData)
    if type(tuningData) == "string" and tuningData ~= "" then
        local ok, decoded = pcall(json.decode, tuningData)
        if ok then tuningData = decoded end
    end
    return setVehicleProperties(vehicle, tuningData)
end

exports("GetVehicleProperties", getVehicleProperties)
exports("SetVehicleProperties", setVehicleProperties)
exports("ApplyVehicleTuning", applyVehicleTuning)

local function addModItem(vehicle, category, key)
    local slot = KronnosTuning.ModSlots[key]
    if not slot then return end

    local count = GetNumVehicleMods(vehicle, slot)
    if not count or count <= 0 then return end

    local options = {
        { label = "Original", value = -1, price = 0 }
    }

    for i = 0, count - 1 do
        options[#options + 1] = {
            label = getLabelFromMod(vehicle, slot, i),
            value = i,
            price = KronnosTuning.GetPriceForKey(key, i)
        }
    end

    category.items[#category.items + 1] = {
        key = key,
        type = "mod",
        slot = slot,
        label = Config.ModLabels[key] or key,
        value = GetVehicleMod(vehicle, slot),
        options = options
    }
end

local function addSelectItem(category, key, label, value, options)
    category.items[#category.items + 1] = {
        key = key,
        type = "select",
        label = label,
        value = value,
        price = KronnosTuning.GetPriceForKey(key, value),
        options = options
    }
end

local function addToggleItem(category, key, label, value)
    category.items[#category.items + 1] = {
        key = key,
        type = "toggle",
        label = label,
        value = value == true,
        price = KronnosTuning.GetPriceForKey(key, true)
    }
end

local function buildOptions(vehicle)
    SetVehicleModKit(vehicle, 0)

    local color1, color2 = GetVehicleColours(vehicle)
    local pearl, wheelColor = GetVehicleExtraColours(vehicle)
    local categories = {
        { id = "performance", label = "Performance", items = {} },
        { id = "visual", label = "Visual", items = {} },
        { id = "wheels", label = "Rodas", items = {} },
        { id = "paint", label = "Pintura", items = {} },
        { id = "lights", label = "Luzes", items = {} },
        { id = "extras", label = "Extras", items = {} }
    }

    addModItem(vehicle, categories[1], "modEngine")
    addModItem(vehicle, categories[1], "modBrakes")
    addModItem(vehicle, categories[1], "modTransmission")
    addModItem(vehicle, categories[1], "modSuspension")
    addModItem(vehicle, categories[1], "modArmor")
    addToggleItem(categories[1], "modTurbo", "Turbo", IsToggleModOn(vehicle, 18))

    for _, key in ipairs({ "modSpoilers", "modFrontBumper", "modRearBumper", "modSideSkirt", "modExhaust", "modFrame", "modGrille", "modHood", "modFender", "modRightFender", "modRoof" }) do
        addModItem(vehicle, categories[2], key)
    end

    addSelectItem(categories[3], "wheelType", "Tipo de roda", GetVehicleWheelType(vehicle), Config.WheelTypes)
    addModItem(vehicle, categories[3], "modFrontWheels")
    addModItem(vehicle, categories[3], "modBackWheels")
    addSelectItem(categories[3], "wheelColor", "Cor da roda", wheelColor, Config.PaintPalette)
    addToggleItem(categories[3], "customTires", "Pneu custom", GetVehicleModVariation(vehicle, 23))
    addToggleItem(categories[3], "modSmokeEnabled", "Fumaca do pneu", IsToggleModOn(vehicle, 20))
    addSelectItem(categories[3], "tyreSmokeColor", "Cor da fumaca", { GetVehicleTyreSmokeColor(vehicle) }, Config.NeonPalette)

    addSelectItem(categories[4], "color1", "Cor primaria", color1, Config.PaintPalette)
    addSelectItem(categories[4], "color2", "Cor secundaria", color2, Config.PaintPalette)
    addSelectItem(categories[4], "pearlescentColor", "Perolado", pearl, Config.PaintPalette)
    addSelectItem(categories[4], "interiorColor", "Interior", GetVehicleInteriorColour(vehicle), Config.PaintPalette)
    addSelectItem(categories[4], "dashboardColor", "Painel", GetVehicleDashboardColour(vehicle), Config.PaintPalette)

    addToggleItem(categories[5], "modXenon", "Farol xenon", IsToggleModOn(vehicle, 22))
    addSelectItem(categories[5], "xenonColor", "Cor xenon", GetVehicleXenonLightsColor(vehicle), Config.XenonColors)
    addToggleItem(categories[5], "neonEnabled", "Neon completo", IsVehicleNeonLightEnabled(vehicle, 0))
    addSelectItem(categories[5], "neonColor", "Cor neon", { GetVehicleNeonLightsColour(vehicle) }, Config.NeonPalette)

    addSelectItem(categories[6], "windowTint", "Insulfilm", GetVehicleWindowTint(vehicle), {
        { label = "Original", value = -1 },
        { label = "Nenhum", value = 0 },
        { label = "Fume escuro", value = 1 },
        { label = "Fume medio", value = 2 },
        { label = "Fume claro", value = 3 },
        { label = "Limo", value = 4 },
        { label = "Verde", value = 5 }
    })
    addSelectItem(categories[6], "plateIndex", "Tipo da placa", GetVehicleNumberPlateTextIndex(vehicle), {
        { label = "Azul e branco", value = 0 },
        { label = "Amarelo e preto", value = 1 },
        { label = "Preto e amarelo", value = 2 },
        { label = "Azul e branco 2", value = 3 },
        { label = "Azul e branco 3", value = 4 }
    })
    addModItem(vehicle, categories[6], "modHorns")
    addModItem(vehicle, categories[6], "modLivery")

    local liveryCount = GetVehicleLiveryCount(vehicle)
    if liveryCount and liveryCount > 0 then
        local options = { { label = "Original", value = -1, price = 0 } }
        for i = 0, liveryCount - 1 do
            options[#options + 1] = { label = ("Livery %02d"):format(i + 1), value = i, price = KronnosTuning.GetPriceForKey("livery", i) }
        end
        addSelectItem(categories[6], "livery", "Livery nativa", GetVehicleLivery(vehicle), options)
    end

    for extraId = 0, 14 do
        if DoesExtraExist(vehicle, extraId) then
            categories[6].items[#categories[6].items + 1] = {
                key = "extra:" .. extraId,
                type = "extra",
                label = "Extra " .. extraId,
                value = IsVehicleExtraTurnedOn(vehicle, extraId),
                extraId = extraId,
                price = Config.Prices.extra
            }
        end
    end

    return categories
end

local function updateCamera()
    if not tuning.cam or not DoesEntityExist(tuning.vehicle) then return end

    local view = Config.Camera.views[tuning.cameraView] or Config.Camera.views[Config.Camera.default]
    local coords = GetEntityCoords(tuning.vehicle)
    local angle = math.rad(view.angle)
    local distance = math.max(Config.Camera.minDistance, math.min(Config.Camera.maxDistance, tuning.cameraDistance or view.distance))
    local camX = coords.x + math.cos(angle) * distance
    local camY = coords.y + math.sin(angle) * distance
    local camZ = coords.z + (view.height or Config.Camera.height)

    SetCamCoord(tuning.cam, camX, camY, camZ)
    PointCamAtCoord(tuning.cam, coords.x, coords.y, coords.z + 0.75)
end

local function createCamera(vehicle)
    tuning.cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    tuning.cameraView = Config.Camera.default
    tuning.cameraDistance = Config.Camera.distance
    updateCamera()
    RenderScriptCams(true, true, 450, true, true)
end

local function destroyCamera()
    if tuning.cam then
        RenderScriptCams(false, true, 350, true, true)
        DestroyCam(tuning.cam, false)
        tuning.cam = nil
    end
end

local function closeTuning(restore)
    if restore and tuning.vehicle ~= 0 and DoesEntityExist(tuning.vehicle) and tuning.originalProps then
        setVehicleProperties(tuning.vehicle, tuning.originalProps)
    end

    if tuning.vehicle ~= 0 and DoesEntityExist(tuning.vehicle) then
        FreezeEntityPosition(tuning.vehicle, false)
        SetVehicleUndriveable(tuning.vehicle, false)
    end

    destroyCamera()
    DisplayRadar(true)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })

    tuning.active = false
    tuning.vehicle = 0
    tuning.sessionId = nil
    tuning.originalProps = nil
    tuning.awaitingSave = false
end

local function applySelection(data)
    local vehicle = tuning.vehicle
    if not DoesEntityExist(vehicle) or type(data) ~= "table" then return false end

    local key = tostring(data.key or "")
    local value = data.value
    SetVehicleModKit(vehicle, 0)

    if data.type == "mod" then
        local slot = tonumber(data.slot) or KronnosTuning.ModSlots[key]
        if slot then
            local custom = false
            if slot == 23 then custom = GetVehicleModVariation(vehicle, 23) end
            if slot == 24 then custom = GetVehicleModVariation(vehicle, 24) end
            SetVehicleMod(vehicle, slot, safeNumber(value, -1), custom)
        end
    elseif data.type == "toggle" then
        local enabled = value == true
        if key == "modTurbo" then ToggleVehicleMod(vehicle, 18, enabled)
        elseif key == "modSmokeEnabled" then ToggleVehicleMod(vehicle, 20, enabled)
        elseif key == "modXenon" then ToggleVehicleMod(vehicle, 22, enabled)
        elseif key == "customTires" then
            SetVehicleMod(vehicle, 23, GetVehicleMod(vehicle, 23), enabled)
            SetVehicleMod(vehicle, 24, GetVehicleMod(vehicle, 24), enabled)
        elseif key == "neonEnabled" then
            for i = 0, 3 do SetVehicleNeonLightEnabled(vehicle, i, enabled) end
        end
    elseif data.type == "select" then
        if type(value) == "table" then
            if key == "neonColor" then SetVehicleNeonLightsColour(vehicle, safeNumber(value[1], 255), safeNumber(value[2], 255), safeNumber(value[3], 255))
            elseif key == "tyreSmokeColor" then SetVehicleTyreSmokeColor(vehicle, safeNumber(value[1], 255), safeNumber(value[2], 255), safeNumber(value[3], 255)) end
        else
            local number = safeNumber(value, 0)
            if key == "wheelType" then SetVehicleWheelType(vehicle, number)
            elseif key == "wheelColor" then
                local pearl = select(1, GetVehicleExtraColours(vehicle))
                SetVehicleExtraColours(vehicle, pearl, number)
            elseif key == "color1" then
                local _, secondary = GetVehicleColours(vehicle)
                SetVehicleColours(vehicle, number, secondary)
            elseif key == "color2" then
                local primary = select(1, GetVehicleColours(vehicle))
                SetVehicleColours(vehicle, primary, number)
            elseif key == "pearlescentColor" then
                local _, wheels = GetVehicleExtraColours(vehicle)
                SetVehicleExtraColours(vehicle, number, wheels)
            elseif key == "interiorColor" then SetVehicleInteriorColour(vehicle, number)
            elseif key == "dashboardColor" then SetVehicleDashboardColour(vehicle, number)
            elseif key == "windowTint" then SetVehicleWindowTint(vehicle, number)
            elseif key == "plateIndex" then SetVehicleNumberPlateTextIndex(vehicle, number)
            elseif key == "xenonColor" then SetVehicleXenonLightsColor(vehicle, number)
            elseif key == "livery" then SetVehicleLivery(vehicle, number)
            end
        end
    elseif data.type == "extra" then
        local extraId = tonumber(data.extraId)
        if extraId and DoesExtraExist(vehicle, extraId) then SetVehicleExtra(vehicle, extraId, value and 0 or 1) end
    end

    return true
end

local function startTuning(vehicle, sessionId, modelName, shopName)
    tuning.active = true
    tuning.vehicle = vehicle
    tuning.sessionId = sessionId
    tuning.originalProps = getVehicleProperties(vehicle)

    FreezeEntityPosition(vehicle, true)
    SetVehicleUndriveable(vehicle, true)
    SetVehicleEngineOn(vehicle, false, true, true)
    DisplayRadar(false)
    createCamera(vehicle)

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        vehicleName = modelName or GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)),
        shopName = shopName or "Centro de Tunagem",
        categories = buildOptions(vehicle),
        cameraViews = Config.Camera.views
    })

    CreateThread(function()
        while tuning.active do
            Wait(0)
            DisableControlAction(0, 75, true)
            DisableControlAction(0, 76, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 71, true)
            DisableControlAction(0, 72, true)
        end
    end)
end

local function requestOpen()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)

    if Config.RequireInsideVehicle and vehicle == 0 then
        notify("negado", "Entre em um veiculo para acessar a tunagem.")
        return
    end

    if vehicle == 0 then
        vehicle = GetClosestVehicle(GetEntityCoords(ped), Config.VehicleSearchDistance or 7.0, 0, 71)
    end

    if vehicle == 0 or not DoesEntityExist(vehicle) then
        notify("negado", "Nenhum veiculo encontrado.")
        return
    end

    if Config.RequireDriver and GetPedInVehicleSeat(vehicle, -1) ~= ped then
        notify("negado", "Voce precisa estar no banco do motorista.")
        return
    end

    NetworkRequestControlOfEntity(vehicle)
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    if netId <= 0 then
        notify("negado", "Falha ao sincronizar o veiculo.")
        return
    end

    local props = getVehicleProperties(vehicle)
    TriggerServerEvent("Kronnos_tuning:requestOpen", netId, props and json.encode(props) or "{}")
end

local function createTuningBlips()
    for _, blip in ipairs(tuningBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    tuningBlips = {}

    for _, location in ipairs(Config.Locations or {}) do
        if location.blip then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, Config.Blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipColour(blip, Config.Blip.color)
            SetBlipScale(blip, Config.Blip.scale)
            SetBlipAlpha(blip, 255)
            SetBlipHighDetail(blip, true)
            SetBlipAsShortRange(blip, false)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(location.name or Config.Blip.name)
            EndTextCommandSetBlipName(blip)
            tuningBlips[#tuningBlips + 1] = blip
            debugLog(("Blip criado: %s em %.2f, %.2f, %.2f"):format(location.name or Config.Blip.name, location.coords.x, location.coords.y, location.coords.z))
        end
    end

    debugLog(("Total de blips ativos: %d"):format(#tuningBlips))
end

CreateThread(function()
    debugLog("Client carregado.")
    Wait(1500)
    createTuningBlips()
end)

AddEventHandler("onClientResourceStart", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Wait(1500)
        createTuningBlips()
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        if not tuning.active then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)

            for _, location in ipairs(Config.Locations or {}) do
                local distance = #(coords - location.coords)
                if distance <= Config.DrawDistance then
                    sleep = 0
                    DrawMarker(Config.Marker.type, location.coords.x, location.coords.y, location.coords.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Config.Marker.scale.x, Config.Marker.scale.y, Config.Marker.scale.z, Config.Marker.color[1], Config.Marker.color[2], Config.Marker.color[3], Config.Marker.color[4], false, false, 2, false, nil, nil, false)

                    if distance <= Config.InteractionDistance then
                        drawText3D(location.coords.x, location.coords.y, location.coords.z + 0.35, "~w~Pressione ~g~E~w~ para tunar")
                        if IsControlJustPressed(0, Config.OpenKey) then requestOpen() end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

RegisterNetEvent("Kronnos_tuning:openAuthorized", function(sessionId, netId, modelName, shopName)
    local timer = GetGameTimer() + 4000
    while not NetworkDoesEntityExistWithNetworkId(netId) and GetGameTimer() < timer do Wait(50) end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle == 0 or not DoesEntityExist(vehicle) then
        notify("negado", "Veiculo nao encontrado para tunagem.")
        return
    end

    startTuning(vehicle, sessionId, modelName, shopName)
end)

RegisterNetEvent("Kronnos_tuning:saveResult", function(success, message)
    tuning.awaitingSave = false
    if success then
        notify("sucesso", message or "Tunagem salva com sucesso.")
        closeTuning(false)
    else
        notify("negado", message or "Nao foi possivel salvar a tunagem.")
        SendNUIMessage({ action = "saving", value = false })
    end
end)

RegisterNUICallback("uiReady", function(_, cb)
    tuning.nuiReady = true
    cb({ ok = true })
end)

RegisterNUICallback("preview", function(data, cb)
    local ok = applySelection(data)
    if data and data.key == "wheelType" and DoesEntityExist(tuning.vehicle) then
        cb({ ok = ok, categories = buildOptions(tuning.vehicle) })
    else
        cb({ ok = ok })
    end
end)

RegisterNUICallback("rotate", function(data, cb)
    if DoesEntityExist(tuning.vehicle) then
        local delta = safeNumber(data and data.delta, 0.0)
        SetEntityHeading(tuning.vehicle, GetEntityHeading(tuning.vehicle) + delta)
    end
    cb({ ok = true })
end)

RegisterNUICallback("camera", function(data, cb)
    if data and data.view and Config.Camera.views[data.view] then
        tuning.cameraView = data.view
        updateCamera()
    end
    cb({ ok = true })
end)

RegisterNUICallback("zoom", function(data, cb)
    local delta = safeNumber(data and data.delta, 0.0)
    tuning.cameraDistance = math.max(Config.Camera.minDistance, math.min(Config.Camera.maxDistance, tuning.cameraDistance + delta))
    updateCamera()
    cb({ ok = true })
end)

RegisterNUICallback("reset", function(_, cb)
    if DoesEntityExist(tuning.vehicle) and tuning.originalProps then
        setVehicleProperties(tuning.vehicle, tuning.originalProps)
        cb({ ok = true, categories = buildOptions(tuning.vehicle) })
    else
        cb({ ok = false })
    end
end)

RegisterNUICallback("cancel", function(_, cb)
    closeTuning(true)
    cb({ ok = true })
end)

RegisterNUICallback("confirm", function(_, cb)
    if not tuning.active or not DoesEntityExist(tuning.vehicle) then
        SendNUIMessage({ action = "saving", value = false })
        cb({ ok = false })
        return
    end

    local props = getVehicleProperties(tuning.vehicle)
    if not props then
        SendNUIMessage({ action = "saving", value = false })
        cb({ ok = false })
        return
    end

    tuning.awaitingSave = true
    SendNUIMessage({ action = "saving", value = true })
    TriggerServerEvent("Kronnos_tuning:confirm", tuning.sessionId, NetworkGetNetworkIdFromEntity(tuning.vehicle), json.encode(props))
    SetTimeout(15000, function()
        if tuning.active and tuning.awaitingSave then
            tuning.awaitingSave = false
            SendNUIMessage({ action = "saving", value = false })
            notify("negado", "Tempo limite ao salvar tunagem. Tente novamente ou cancele.")
        end
    end)
    cb({ ok = true })
end)

RegisterCommand("tunagem", function()
    requestOpen()
end)

RegisterCommand("tunagemfechar", function()
    if tuning.active then
        closeTuning(true)
        notify("sucesso", "Tunagem fechada e veiculo liberado.")
    end
end)

RegisterCommand("tunagemblip", function()
    createTuningBlips()
    local firstLocation = Config.Locations and Config.Locations[1]
    if firstLocation then
        SetNewWaypoint(firstLocation.coords.x, firstLocation.coords.y)
        notify("sucesso", "Blip de tunagem recriado e rota marcada no GPS.")
    else
        notify("negado", "Nenhuma oficina configurada.")
    end
end)

RegisterCommand("tunagemdebug", function()
    createTuningBlips()

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local firstLocation = Config.Locations and Config.Locations[1]

    if firstLocation then
        local distance = #(coords - firstLocation.coords)
        local message = ("Tunagem carregada. Distancia do ponto: %.1fm."):format(distance)
        debugLog(message)
        notify("sucesso", message, 10000)
        SetNewWaypoint(firstLocation.coords.x, firstLocation.coords.y)
    else
        debugLog("Nenhum ponto configurado em Config.Locations.")
        notify("negado", "Nenhuma oficina configurada.", 10000)
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() and tuning.active then
        closeTuning(true)
    end
end)
