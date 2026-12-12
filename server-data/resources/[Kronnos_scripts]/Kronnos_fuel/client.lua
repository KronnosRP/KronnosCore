--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_fuel: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")

local vSERVER = Tunnel.getInterface("Kronnos_fuel")

local pumpHashes = {}
local noFuelModels = {}
local electricModels = {}
local uiOpen = false
local fueling = false
local jerryFueling = false
local activeVehicle = 0
local activePump = 0
local lastVehicle = 0
local lastSync = 0
local controlledVehicle = 0
local emptyTankLocked = {}

for _, model in ipairs(Config.PumpModels) do
    pumpHashes[#pumpHashes + 1] = GetHashKey(model)
end

for _, model in ipairs(Config.NoFuelModels) do
    noFuelModels[GetHashKey(model)] = true
end

for _, model in ipairs(Config.ElectricModels) do
    electricModels[GetHashKey(model)] = true
end

local function notify(kind, message)
    TriggerEvent("Notify", kind, "POSTO", message, 5000)
end

local function clamp(value, minimum, maximum)
    return math.min(maximum, math.max(minimum, value))
end

local function getFuel(vehicle)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return 0 end

    -- O state.fuel é usado apenas para checar se o veículo já foi inicializado
    if Entity(vehicle).state.fuel == nil then
        local initFuel = tonumber(GetVehicleFuelLevel(vehicle)) or Config.MaxFuel
        initFuel = clamp(initFuel, 0, Config.MaxFuel)
        SetVehicleFuelLevel(vehicle, initFuel + 0.0)

        local netId = VehToNet(vehicle)
        if netId > 0 then
            TriggerServerEvent("Kronnos_fuel:initializeFuel", netId, initFuel)
        end
        return initFuel
    end

    -- Uma vez inicializado, o native GetVehicleFuelLevel é a única fonte em tempo real
    local liveFuel = tonumber(GetVehicleFuelLevel(vehicle)) or 0
    return clamp(liveFuel, 0, Config.MaxFuel)
end

local function setFuel(vehicle, fuel, replicate)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return end

    fuel = clamp(fuel, 0, Config.MaxFuel)
    SetVehicleFuelLevel(vehicle, fuel + 0.0)

    if replicate then
        Entity(vehicle).state:set("fuel", fuel, true)
    end
end

local function isFuelVehicle(vehicle)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    local model = GetEntityModel(vehicle)
    if noFuelModels[model] or electricModels[model] then return false end
    return Config.VehicleClassMultiplier[GetVehicleClass(vehicle)] ~= 0
end

local function nearestPump(coords)
    local closest, closestDistance = 0, Config.InteractionDistance + 0.01

    for _, hash in ipairs(pumpHashes) do
        local object = GetClosestObjectOfType(coords.x, coords.y, coords.z, Config.InteractionDistance, hash, false, false, false)
        if object ~= 0 then
            local distance = #(coords - GetEntityCoords(object))
            if distance < closestDistance then
                closest = object
                closestDistance = distance
            end
        end
    end

    return closest, closestDistance
end

local function nearestVehicle(coords, radius)
    local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, radius, 0, 71)
    if vehicle ~= 0 and DoesEntityExist(vehicle) then return vehicle end
    return 0
end

local function stationName(coords)
    local name = "Posto de Combustivel"
    local bestDistance = 1000.0

    for _, station in ipairs(Config.Stations) do
        local distance = #(coords - station.coords)
        if distance < bestDistance then
            bestDistance = distance
            name = station.name
        end
    end

    return name
end

local function drawText3D(coords, text)
    local visible, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not visible then return end

    SetTextScale(0.30, 0.30)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 230)
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)

    local width = math.max(0.105, string.len(text) / 430)
    DrawRect(x, y + 0.014, width, 0.032, 8, 10, 11, 175)
end

local holdingNozzle = false
local nozzleProp = nil
local activeRope = nil
local nozzleVehicle = 0
local jerryFueling = false
local function loadAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(10) end
end

local function closeUi()
    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

local function openUi(vehicle, pump)
    if uiOpen or fueling then return end
    if vehicle ~= 0 and GetIsVehicleEngineRunning(vehicle) then
        notify("negado", "Desligue o motor antes de abastecer.")
        return
    end
    if vehicle ~= 0 and not isFuelVehicle(vehicle) then
        notify("negado", electricModels[GetEntityModel(vehicle)] and "Este veiculo e eletrico." or "Este veiculo nao utiliza combustivel.")
        return
    end

    local playerData = vSERVER.getPlayerData()
    if not playerData then return end

    activeVehicle = vehicle or 0
    activePump = pump
    uiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        station = stationName(GetEntityCoords(pump)),
        hasVehicle = vehicle ~= 0,
        fuel = vehicle ~= 0 and getFuel(vehicle) or 0,
        maxFuel = Config.MaxFuel,
        price = Config.PricePerLiter,
        cash = playerData.cash,
        bank = playerData.bank,
        jerryCan = Config.JerryCan
    })
end

local function dropNozzle()
    if DoesEntityExist(nozzleProp) then
        DeleteEntity(nozzleProp)
    end
    if activeRope then
        DeleteRope(activeRope)
    end
    nozzleProp = nil
    activeRope = nil
    holdingNozzle = false
    nozzleVehicle = 0
    activePump = 0
    if fueling then
        fueling = false
    end
    if uiOpen then
        closeUi()
    end
end

local function pickUpNozzle(pump)
    local ped = PlayerPedId()
    
    local animDict = "anim@am_hold_up@male"
    loadAnim(animDict)
    TaskPlayAnim(ped, animDict, "shoplift_high", 2.0, 2.0, 500, 49, 0, false, false, false)
    Wait(300)
    
    local model = GetHashKey("prop_cs_fuel_nozle")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    
    local coords = GetEntityCoords(ped)
    nozzleProp = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
    SetModelAsNoLongerNeeded(model)
    
    AttachEntityToEntity(
        nozzleProp, ped, GetPedBoneIndex(ped, 60309),
        0.05, 0.05, 0.05,
        -90.0, 0.0, 0.0,
        true, true, false, true, 1, true
    )
    
    RopeLoadTextures()
    while not RopeAreTexturesLoaded() do Wait(10) end
    
    local pumpCoords = GetEntityCoords(pump)
    local pumpTop = pumpCoords + vector3(0.0, 0.0, 1.2)
    local pedCoords = GetEntityCoords(ped)
    local initialDist = #(pumpTop - pedCoords)
    
    -- Anexar a corda ao ped evita bugs de engine com objetos sem colisão
    activeRope = AddRope(pumpTop.x, pumpTop.y, pumpTop.z, 0.0, 0.0, 0.0, initialDist, 1, 15.0, 0.1, 1.0, false, false, false, 1.0, false, 0)
    AttachEntitiesToRope(activeRope, pump, ped, pumpTop.x, pumpTop.y, pumpTop.z, pedCoords.x, pedCoords.y, pedCoords.z, 15.0, false, false)
    
    ActivatePhysics(activeRope)
    RopeForceLength(activeRope, 15.0)
    
    holdingNozzle = true
    activePump = pump
end

local function plugNozzle(vehicle)
    local ped = PlayerPedId()
    
    local animDict = "timetable@gardener@filling_can"
    loadAnim(animDict)
    TaskTurnPedToFaceEntity(ped, vehicle, 500)
    Wait(500)
    TaskPlayAnim(ped, animDict, "gar_ig_5_filling_can", 2.0, 2.0, 1000, 49, 0, false, false, false)
    Wait(500)
    
    local boneIndex = GetEntityBoneIndexByName(vehicle, "petroltank_l")
    if boneIndex == -1 then boneIndex = GetEntityBoneIndexByName(vehicle, "petroltank_r") end
    if boneIndex == -1 then boneIndex = GetEntityBoneIndexByName(vehicle, "wheel_lr") end
    
    DetachEntity(nozzleProp, true, true)
    if boneIndex ~= -1 then
        AttachEntityToEntity(nozzleProp, vehicle, boneIndex, 0.0, 0.0, 0.1, -90.0, 0.0, 0.0, true, true, false, true, 1, true)
    else
        AttachEntityToEntity(nozzleProp, vehicle, 0, -1.0, -1.0, 0.5, -90.0, 0.0, 0.0, true, true, false, true, 1, true)
    end
    
    -- Ao plugar, passamos a corda pro carro
    if activeRope then DeleteRope(activeRope) end
    local pumpCoords = GetEntityCoords(activePump)
    local pumpTop = pumpCoords + vector3(0.0, 0.0, 1.2)
    local vehCoords = GetEntityCoords(vehicle)
    local initialDist = #(pumpTop - vehCoords)
    
    activeRope = AddRope(pumpTop.x, pumpTop.y, pumpTop.z, 0.0, 0.0, 0.0, initialDist, 1, 15.0, 0.1, 1.0, false, false, false, 1.0, false, 0)
    AttachEntitiesToRope(activeRope, activePump, vehicle, pumpTop.x, pumpTop.y, pumpTop.z, vehCoords.x, vehCoords.y, vehCoords.z, 15.0, false, false)
    ActivatePhysics(activeRope)
    RopeForceLength(activeRope, 15.0)
    
    holdingNozzle = false
    nozzleVehicle = vehicle
    
    openUi(vehicle, activePump)
end

local function unplugNozzle()
    local ped = PlayerPedId()
    
    local animDict = "anim@am_hold_up@male"
    loadAnim(animDict)
    TaskTurnPedToFaceEntity(ped, nozzleProp, 500)
    Wait(500)
    TaskPlayAnim(ped, animDict, "shoplift_high", 2.0, 2.0, 500, 49, 0, false, false, false)
    Wait(300)
    
    DetachEntity(nozzleProp, true, true)
    AttachEntityToEntity(
        nozzleProp, ped, GetPedBoneIndex(ped, 60309),
        0.05, 0.05, 0.05,
        -90.0, 0.0, 0.0,
        true, true, false, true, 1, true
    )
    
    -- Devolve a corda pro ped
    if activeRope then DeleteRope(activeRope) end
    local pumpCoords = GetEntityCoords(activePump)
    local pumpTop = pumpCoords + vector3(0.0, 0.0, 1.2)
    local pedCoords = GetEntityCoords(ped)
    local initialDist = #(pumpTop - pedCoords)
    
    activeRope = AddRope(pumpTop.x, pumpTop.y, pumpTop.z, 0.0, 0.0, 0.0, initialDist, 1, 15.0, 0.1, 1.0, false, false, false, 1.0, false, 0)
    AttachEntitiesToRope(activeRope, activePump, ped, pumpTop.x, pumpTop.y, pumpTop.z, pedCoords.x, pedCoords.y, pedCoords.z, 15.0, false, false)
    ActivatePhysics(activeRope)
    RopeForceLength(activeRope, 15.0)
    
    holdingNozzle = true
    nozzleVehicle = 0
    if fueling then
        fueling = false
    end
    if uiOpen then
        closeUi()
    end
end

local function finishFuelSession(token, delivered, vehicle)
    local finalFuel = getFuel(vehicle)
    local result = vSERVER.finishFuel(token, delivered, finalFuel)
    TriggerServerEvent("Kronnos_fuel:syncFuel", VehToNet(vehicle), finalFuel)

    if result then
        if delivered > 0 then
            notify("sucesso", ("Abastecimento concluido: %.1fL por $%s."):format(delivered, result.cost))
        else
            notify("importante", "Abastecimento cancelado e valor devolvido.")
        end
    end
end

local function startFueling(vehicle, pump, session)
    closeUi()
    fueling = true

    local startFuel = getFuel(vehicle)
    local delivered = 0.0
    SendNUIMessage({
        action = "progress",
        visible = true,
        liters = 0,
        target = session.liters,
        cost = session.charged
    })

    while fueling and delivered < session.liters do
        Wait(Config.FuelTickMs)

        if not DoesEntityExist(vehicle)
            or nozzleVehicle ~= vehicle
            or not DoesEntityExist(nozzleProp)
            or IsControlJustPressed(0, 73) then
            fueling = false
            break
        end

        local remainingTank = Config.MaxFuel - getFuel(vehicle)
        if remainingTank <= 0.01 then break end

        local step = math.min(Config.LitersPerTick, session.liters - delivered, remainingTank)
        delivered = delivered + step
        setFuel(vehicle, startFuel + delivered, false)

        SendNUIMessage({
            action = "progress",
            visible = true,
            liters = delivered,
            target = session.liters,
            cost = math.floor((delivered * Config.PricePerLiter) + 0.5)
        })
    end

    fueling = false
    SendNUIMessage({ action = "progress", visible = false })
    finishFuelSession(session.token, delivered, vehicle)
end

RegisterNUICallback("close", function(_, cb)
    closeUi()
    cb("ok")
end)

RegisterNUICallback("fuel", function(data, cb)
    if activeVehicle == 0 or activePump == 0 then
        closeUi()
        cb({ ok = false })
        return
    end

    local liters = tonumber(data.liters) or 0
    local room = Config.MaxFuel - getFuel(activeVehicle)
    liters = math.min(liters, room)

    if liters < Config.MinimumPurchase then
        cb({ ok = false, message = "O tanque ja esta cheio ou a quantidade e invalida." })
        return
    end

    local vehicle, pump = activeVehicle, activePump
    local pumpCoords = GetEntityCoords(pump)
    local session = vSERVER.beginFuel(VehToNet(vehicle), liters, data.payment, {
        x = pumpCoords.x,
        y = pumpCoords.y,
        z = pumpCoords.z
    })

    if not session then
        cb({ ok = false, message = "Nao foi possivel autorizar o abastecimento." })
        return
    end

    cb({ ok = true })
    CreateThread(function()
        startFueling(vehicle, pump, session)
    end)
end)

RegisterNUICallback("buyJerryCan", function(data, cb)
    if activePump == 0 or not DoesEntityExist(activePump) then
        cb({ ok = false, message = "Bomba de combustivel indisponivel." })
        return
    end

    local pumpCoords = GetEntityCoords(activePump)
    if vSERVER.buyJerryCan(data.payment, { x = pumpCoords.x, y = pumpCoords.y, z = pumpCoords.z }) then
        local ped = PlayerPedId()
        GiveWeaponToPed(ped, GetHashKey(Config.JerryCan.weapon), Config.JerryCan.maxAmmo, false, true)
        SetPedAmmo(ped, GetHashKey(Config.JerryCan.weapon), Config.JerryCan.maxAmmo)
        notify("sucesso", "Galao comprado e entregue.")
        closeUi()
        cb({ ok = true })
        return
    end
    cb({ ok = false })
end)

RegisterNUICallback("refillJerryCan", function(data, cb)
    local ped = PlayerPedId()
    local hash = GetHashKey(Config.JerryCan.weapon)
    if not HasPedGotWeapon(ped, hash, false) then
        cb({ ok = false, message = "Voce nao possui um galao." })
        return
    end

    if activePump == 0 or not DoesEntityExist(activePump) then
        cb({ ok = false, message = "Bomba de combustivel indisponivel." })
        return
    end

    local pumpCoords = GetEntityCoords(activePump)
    if vSERVER.refillJerryCan(data.payment, { x = pumpCoords.x, y = pumpCoords.y, z = pumpCoords.z }) then
        SetPedAmmo(ped, hash, Config.JerryCan.maxAmmo)
        notify("sucesso", "Galao recarregado.")
        closeUi()
        cb({ ok = true })
        return
    end
    cb({ ok = false })
end)

RegisterCommand("cancelfuel", function()
    if fueling or jerryFueling then
        fueling = false
        jerryFueling = false
    end
end)
RegisterKeyMapping("cancelfuel", "Cancelar abastecimento", "keyboard", "X")

CreateThread(function()
    while true do
        local waitTime = 700
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        if activeRope and activePump ~= 0 and DoesEntityExist(nozzleProp) then
            local pumpCoords = GetEntityCoords(activePump)
            local propCoords = GetEntityCoords(nozzleProp)
            if #(pumpCoords - propCoords) > 14.0 then
                dropNozzle()
                notify("negado", "A mangueira esticou demais e estourou!")
            end
        end

        if not uiOpen and not IsPedInAnyVehicle(ped, false) then
            if not holdingNozzle and nozzleVehicle == 0 then
                local pump = nearestPump(coords)
                if pump ~= 0 then
                    waitTime = 0
                    local promptCoords = GetEntityCoords(pump) + vector3(0.0, 0.0, 1.25)
                    drawText3D(promptCoords, "[E] Pegar Mangueira")
                    if IsControlJustPressed(0, 38) then
                        pickUpNozzle(pump)
                    end
                end
            elseif holdingNozzle then
                waitTime = 0
                local vehicle = nearestVehicle(coords, Config.VehicleDistance)
                local pumpCoords = GetEntityCoords(activePump)
                local distToPump = #(coords - pumpCoords)
                
                local distToVeh = 999.0
                if vehicle ~= 0 then
                    distToVeh = #(coords - GetEntityCoords(vehicle))
                end
                
                -- Se estiver mais perto da bomba do que do carro, mostra devolver.
                if distToPump < distToVeh and distToPump < 3.0 then
                    drawText3D(pumpCoords + vector3(0.0, 0.0, 1.25), "[E] Devolver Mangueira")
                    if IsControlJustPressed(0, 38) then
                        dropNozzle()
                    end
                elseif vehicle ~= 0 then
                    local vCoords = GetEntityCoords(vehicle)
                    drawText3D(vCoords + vector3(0.0, 0.0, 1.0), "[E] Plugar no Veiculo")
                    if IsControlJustPressed(0, 38) then
                        plugNozzle(vehicle)
                    end
                elseif distToPump < 3.0 then
                    -- Fallback se nao tiver carro perto
                    drawText3D(pumpCoords + vector3(0.0, 0.0, 1.25), "[E] Devolver Mangueira")
                    if IsControlJustPressed(0, 38) then
                        dropNozzle()
                    end
                end
            elseif nozzleVehicle ~= 0 then
                waitTime = 0
                local propCoords = GetEntityCoords(nozzleProp)
                if #(coords - propCoords) < 2.5 then
                    drawText3D(propCoords + vector3(0.0, 0.0, 0.5), "[E] Retirar Bico")
                    if IsControlJustPressed(0, 38) then
                        unplugNozzle()
                    end
                end
            end
        end

        Wait(waitTime)
    end
end)

CreateThread(function()
    while true do
        local waitTime = 750
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)

        if not uiOpen and not fueling and weapon == GetHashKey(Config.JerryCan.weapon) and not IsPedInAnyVehicle(ped, false) then
            local vehicle = nearestVehicle(GetEntityCoords(ped), 2.5)
            if vehicle ~= 0 and isFuelVehicle(vehicle) then
                waitTime = 0
                drawText3D(GetEntityCoords(vehicle) + vector3(0.0, 0.0, 1.0), "[E] Abastecer com galao")

                if IsControlJustPressed(0, 38) then
                    local ammo = GetAmmoInPedWeapon(ped, weapon)
                    if ammo <= 0 then
                        notify("negado", "O galao esta vazio.")
                    elseif GetIsVehicleEngineRunning(vehicle) then
                        notify("negado", "Desligue o motor antes de abastecer.")
                    else
                        jerryFueling = true
                        local wasDriveable = IsVehicleDriveable(vehicle, false)
                        SetVehicleUndriveable(vehicle, true)
                        loadAnim("weapon@w_sp_jerrycan")
                        TaskPlayAnim(ped, "weapon@w_sp_jerrycan", "fire", 2.0, 2.0, -1, 49, 0, false, false, false)

                        while jerryFueling and ammo > 0 and getFuel(vehicle) < Config.MaxFuel do
                            Wait(Config.JerryCan.tickMs)
                            if #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 3.0 then break end

                            ammo = math.max(0, ammo - Config.JerryCan.ammoPerTick)
                            SetPedAmmo(ped, weapon, ammo)
                            setFuel(vehicle, getFuel(vehicle) + Config.JerryCan.fuelPerTick, false)
                        end

                        jerryFueling = false
                        ClearPedTasks(ped)
                        SetVehicleUndriveable(vehicle, not wasDriveable)
                        setFuel(vehicle, getFuel(vehicle), true)
                        TriggerServerEvent("Kronnos_fuel:syncFuel", VehToNet(vehicle), getFuel(vehicle))
                    end
                end
            end
        end

        Wait(waitTime)
    end
end)

CreateThread(function()
    while true do
        Wait(Config.ConsumptionTickMs)

        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped and isFuelVehicle(vehicle) then
            if controlledVehicle ~= vehicle then
                controlledVehicle = vehicle
                lastVehicle = vehicle
                lastSync = 0
                getFuel(vehicle)
            end

            local fuel = getFuel(vehicle)

            if GetIsVehicleEngineRunning(vehicle) then
                local rpm = GetVehicleCurrentRpm(vehicle)
                local rpmFactor = math.max(Config.MinimumRpmFactor, rpm * Config.RpmMultiplier)
                local speedFactor = 1.0 + ((GetEntitySpeed(vehicle) / 30.0) * Config.SpeedMultiplier)
                local classMultiplier = Config.VehicleClassMultiplier[GetVehicleClass(vehicle)] or 1.0
                fuel = math.max(0, fuel - (Config.BaseConsumption * rpmFactor * speedFactor * classMultiplier))
                setFuel(vehicle, fuel, false)

                if fuel <= 0.01 then
                    emptyTankLocked[vehicle] = true
                    SetVehicleEngineOn(vehicle, false, true, true)
                    SetVehicleUndriveable(vehicle, true)
                elseif emptyTankLocked[vehicle] then
                    emptyTankLocked[vehicle] = nil
                    SetVehicleUndriveable(vehicle, false)
                end
            end

            lastVehicle = vehicle
            if GetGameTimer() - lastSync >= Config.SyncIntervalMs then
                lastSync = GetGameTimer()
                TriggerServerEvent("Kronnos_fuel:syncFuel", VehToNet(vehicle), fuel)
            end
        elseif lastVehicle ~= 0 and DoesEntityExist(lastVehicle) then
            TriggerServerEvent("Kronnos_fuel:syncFuel", VehToNet(lastVehicle), getFuel(lastVehicle))
            lastVehicle = 0
            controlledVehicle = 0
        else
            controlledVehicle = 0
        end
    end
end)

CreateThread(function()
    while true do
        local waitTime = 1000
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped and isFuelVehicle(vehicle) then
            waitTime = Config.EmptyTankCheckMs
            local fuel = getFuel(vehicle)

            if fuel <= 0.01 then
                emptyTankLocked[vehicle] = true
                SetVehicleFuelLevel(vehicle, 0.0)
                SetVehicleEngineOn(vehicle, false, true, true)
                SetVehicleUndriveable(vehicle, true)
            elseif emptyTankLocked[vehicle] and not fueling then
                emptyTankLocked[vehicle] = nil
                SetVehicleUndriveable(vehicle, false)
            end
        end

        Wait(waitTime)
    end
end)

AddStateBagChangeHandler("fuel", nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity ~= 0 and DoesEntityExist(entity) and IsEntityAVehicle(entity) then
        SetVehicleFuelLevel(entity, clamp(tonumber(value) or 0, 0, Config.MaxFuel) + 0.0)
    end
end)

CreateThread(function()
    if not Config.Blip.enabled then return end

    for _, station in ipairs(Config.Stations) do
        local blip = AddBlipForCoord(station.coords.x, station.coords.y, station.coords.z)
        SetBlipSprite(blip, Config.Blip.sprite)
        SetBlipColour(blip, Config.Blip.color)
        SetBlipScale(blip, Config.Blip.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Blip.name)
        EndTextCommandSetBlipName(blip)
    end
end)

RegisterNetEvent("admfuel")
AddEventHandler("admfuel", function()
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if vehicle ~= 0 then
        setFuel(vehicle, Config.MaxFuel, true)
        TriggerServerEvent("Kronnos_fuel:syncFuel", VehToNet(vehicle), Config.MaxFuel)
        notify("sucesso", "Tanque abastecido.")
    end
end)

exports("GetFuel", getFuel)
exports("SetFuel", function(vehicle, fuel)
    setFuel(vehicle, fuel, true)
end)
exports("AddFuel", function(vehicle, liters)
    setFuel(vehicle, getFuel(vehicle) + (tonumber(liters) or 0), true)
end)
