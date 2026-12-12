--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_jobs: client.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")

local activeJob = nil
local routeIndex = 1
local workVehicle = nil
local routeBlip = nil
local agencyOpen = false

local function notify(kind, message)
    TriggerEvent("Notify", kind, message, 5000)
end

local function drawText3D(coords, text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    SetTextFont(4)
    SetTextScale(0.35, 0.35)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 220)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function forceCloseNui()
    agencyOpen = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = "close" })
end

local function setRouteBlip(coords)
    if routeBlip then
        RemoveBlip(routeBlip)
        routeBlip = nil
    end

    routeBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(routeBlip, 1)
    SetBlipColour(routeBlip, 2)
    SetBlipScale(routeBlip, 0.7)
    SetBlipRoute(routeBlip, true)
    SetBlipRouteColour(routeBlip, 2)
end

local function deleteWorkVehicle()
    if workVehicle and DoesEntityExist(workVehicle) then
        DeleteEntity(workVehicle)
    end
    workVehicle = nil
end

local function spawnWorkVehicle(job)
    local model = joaat(job.vehicle)

    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        notify("negado", "O veiculo deste emprego esta invalido na config.")
        return false
    end

    RequestModel(model)
    local timeout = GetGameTimer() + 10000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do
        Wait(50)
    end

    if not HasModelLoaded(model) then
        notify("negado", "Nao foi possivel carregar o veiculo de trabalho.")
        return false
    end

    local spawn = JobsConfig.VehicleSpawn
    RequestCollisionAtCoord(spawn.x, spawn.y, spawn.z)
    deleteWorkVehicle()

    workVehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w, true, false)
    SetModelAsNoLongerNeeded(model)

    if not workVehicle or workVehicle == 0 or not DoesEntityExist(workVehicle) then
        notify("negado", "Nao foi possivel criar o veiculo de trabalho.")
        return false
    end

    SetEntityAsMissionEntity(workVehicle, true, true)
    SetVehicleNumberPlateText(workVehicle, "TRABALHO")
    SetVehicleOnGroundProperly(workVehicle)
    SetEntityHeading(workVehicle, spawn.w)
    SetPedIntoVehicle(PlayerPedId(), workVehicle, -1)
    return true
end

local function buildJobsForNui()
    local jobs = {}

    for id, job in pairs(JobsConfig.Jobs) do
        jobs[#jobs + 1] = {
            id = id,
            label = job.label,
            category = job.category,
            description = job.description,
            difficulty = job.difficulty,
            image = job.image,
            vehicle = job.vehicle,
            stops = #job.route,
            paymentMin = job.payment.min,
            paymentMax = job.payment.max
        }
    end

    table.sort(jobs, function(a, b)
        return a.label < b.label
    end)

    return jobs
end

local function openAgency()
    agencyOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({
        action = "open",
        jobs = buildJobsForNui(),
        activeJob = activeJob
    })
end

RegisterNUICallback("ready", function(_, cb)
    cb({ ok = true })
    SendNUIMessage({ action = "close" })
end)

RegisterNUICallback("close", function(_, cb)
    forceCloseNui()
    cb({ ok = true })
end)

RegisterNUICallback("selectJob", function(data, cb)
    local jobId = type(data) == "table" and tostring(data.jobId or "") or ""

    if not JobsConfig.Jobs[jobId] then
        cb({ ok = false })
        return
    end

    forceCloseNui()
    cb({ ok = true })
    TriggerServerEvent("kronnos_jobs:selectJob", jobId)
end)

RegisterNetEvent("kronnos_jobs:startClient", function(jobId)
    local job = JobsConfig.Jobs[jobId]
    if not job then return end

    forceCloseNui()
    activeJob = jobId
    routeIndex = 1

    if routeBlip then
        RemoveBlip(routeBlip)
        routeBlip = nil
    end

    if not spawnWorkVehicle(job) then
        activeJob = nil
        return
    end

    setRouteBlip(job.route[routeIndex])
    notify("sucesso", "Trabalho iniciado. Siga a rota marcada. Pressione F7 para cancelar o servico.")
end)

RegisterNetEvent("kronnos_jobs:advanceClient", function(nextIndex)
    if not activeJob then return end

    routeIndex = nextIndex
    local job = JobsConfig.Jobs[activeJob]
    if job and job.route[routeIndex] then
        setRouteBlip(job.route[routeIndex])
    end
end)

RegisterNetEvent("kronnos_jobs:finishClient", function()
    if routeBlip then
        RemoveBlip(routeBlip)
        routeBlip = nil
    end

    activeJob = nil
    routeIndex = 1
    notify("sucesso", "Rota concluida. Retorne a agencia para escolher outro emprego.")
end)

RegisterNetEvent("kronnos_jobs:showAgency", function()
    openAgency()
end)

RegisterCommand("agencia", function()
    local distance = #(GetEntityCoords(PlayerPedId()) - JobsConfig.Agency)
    if distance <= JobsConfig.ActionDistance then
        openAgency()
    else
        notify("negado", "Voce precisa estar na Agencia de Empregos.")
    end
end, false)

RegisterCommand("+kronnos_agencia", function()
    if agencyOpen then return end

    local distance = #(GetEntityCoords(PlayerPedId()) - JobsConfig.Agency)
    if distance <= JobsConfig.ActionDistance then
        openAgency()
    end
end, false)

RegisterCommand("-kronnos_agencia", function() end, false)
RegisterKeyMapping("+kronnos_agencia", "Abrir Agencia de Empregos", "keyboard", "E")


-- =====================================================================
-- COMANDOS DE SAÍDA DE EMPREGO (E KEYMAPPING)
-- =====================================================================

RegisterCommand("sairemprego", function()
    if not activeJob then
        -- Se não tiver trabalho ativo, não faz nada para não floodar notificação à toa
        return
    end

    TriggerServerEvent("kronnos_jobs:cancelJob")
    
    if routeBlip then
        RemoveBlip(routeBlip)
        routeBlip = nil
    end
    
    activeJob = nil
    routeIndex = 1
    deleteWorkVehicle()
    notify("aviso", "Voce cancelou o servico e devolveu o veiculo.")
end, false)

-- Alias para não quebrar o hábito de quem usava o antigo
RegisterCommand("sairtrabalho", function()
    ExecuteCommand("sairemprego")
end, false)

-- CORREÇÃO: Mapeamento nativo e otimizado da tecla F7 para cancelar o trampo
RegisterKeyMapping("sairemprego", "Cancelar Servico (Empregos)", "keyboard", "F7")


-- =====================================================================
-- THREADS E RENDERIZAÇÃO
-- =====================================================================

CreateThread(function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end)

CreateThread(function()
    local blip = AddBlipForCoord(JobsConfig.Agency.x, JobsConfig.Agency.y, JobsConfig.Agency.z)
    SetBlipSprite(blip, JobsConfig.AgencyBlip.sprite)
    SetBlipColour(blip, JobsConfig.AgencyBlip.color)
    SetBlipScale(blip, JobsConfig.AgencyBlip.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(JobsConfig.AgencyBlip.name)
    EndTextCommandSetBlipName(blip)

    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = #(coords - JobsConfig.Agency)

        if distance < 20.0 then
            wait = 0
            DrawMarker(1, JobsConfig.Agency.x, JobsConfig.Agency.y, JobsConfig.Agency.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 0.5, 36, 190, 90, 130, false, false, 2, false)

            if distance < 2.0 then
                drawText3D(JobsConfig.Agency + vector3(0.0, 0.0, 1.0), "~g~[E]~w~ Agencia de Empregos")
                if not agencyOpen and IsControlJustReleased(0, 38) then
                    openAgency()
                end
            end
        end

        Wait(wait)
    end
end)

CreateThread(function()
    while true do
        local wait = 1000

        if activeJob then
            local job = JobsConfig.Jobs[activeJob]
            local target = job and job.route[routeIndex]

            if target then
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                local distance = #(coords - target)

                if distance < 25.0 then
                    wait = 0
                    DrawMarker(1, target.x, target.y, target.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 2.0, 0.7, 36, 190, 90, 150, false, false, 2, false)

                    if distance < 3.0 then
                        if IsPedInAnyVehicle(ped, false) then
                            drawText3D(target + vector3(0.0, 0.0, 1.0), "~r~Saia do veiculo~w~ para interagir")
                        else
                            drawText3D(target + vector3(0.0, 0.0, 1.0), "~g~[E]~w~ Concluir servico")
                            if IsControlJustPressed(0, 38) then
                                TriggerServerEvent("kronnos_jobs:completeStop", routeIndex)
                                Wait(1500)
                            end
                        end
                    end
                end
            end
        end

        Wait(wait)
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    forceCloseNui()
    if routeBlip then RemoveBlip(routeBlip) end
    deleteWorkVehicle()
end)