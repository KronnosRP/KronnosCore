--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_jobs: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")

local sessions = {}
local cooldowns = {}

local function notify(source, kind, message)
    TriggerClientEvent("Notify", source, kind, message, 5000)
end

local function getUserId(source)
    return vRP.getUserId(source)
end

local function near(source, target, maxDistance)
    local ped = GetPlayerPed(source)
    if not ped or ped <= 0 then return false end

    local coords = GetEntityCoords(ped)
    return #(coords - target) <= maxDistance
end

local function normalizeJob(jobId)
    return string.lower(tostring(jobId or ""))
end

local function startJob(source, jobId)
    jobId = normalizeJob(jobId)
    local job = JobsConfig.Jobs[jobId]

    if not job then
        notify(source, "negado", "Emprego invalido.")
        return
    end

    if not near(source, JobsConfig.Agency, JobsConfig.ActionDistance) then
        notify(source, "negado", "Va ate a Agencia de Empregos.")
        return
    end

    local userId = getUserId(source)
    if not userId then return end

    if sessions[source] then
        -- Remove o grupo do trabalho antigo caso ele já estivesse trabalhando
        local oldJob = JobsConfig.Jobs[sessions[source].jobId]
        if oldJob and oldJob.group then
            vRP.removeUserGroup(userId, oldJob.group)
        end
        notify(source, "aviso", "Seu trabalho anterior foi substituido.")
    end

    vRP.addUserGroup(userId, job.group)
    sessions[source] = {
        jobId = jobId,
        index = 1,
        paid = 0,
        startedAt = os.time()
    }

    TriggerClientEvent("kronnos_jobs:startClient", source, jobId)
end

local function completeStop(source, index)
    local session = sessions[source]
    if not session then return end

    local job = JobsConfig.Jobs[session.jobId]
    if not job then
        sessions[source] = nil
        return
    end

    -- Sistema de Anti-Spam Server-Side
    local now = os.time()
    if cooldowns[source] and now - cooldowns[source] < JobsConfig.PaymentCooldown then
        return
    end
    cooldowns[source] = now

    -- Validação de índice para evitar exploits de pulo de rota
    if tonumber(index) ~= session.index then
        notify(source, "negado", "Etapa de rota invalida.")
        return
    end

    -- Validação de distância (o player deve estar fisicamente próximo ao blip)
    local target = job.route[session.index]
    if not target or not near(source, target, JobsConfig.RouteDistance) then
        notify(source, "negado", "Voce nao esta no ponto correto da rota.")
        return
    end

    local userId = getUserId(source)
    if not userId then return end

    local payment = math.random(job.payment.min, job.payment.max)
    vRP.giveMoney(userId, payment)

    session.paid = session.paid + payment
    session.index = session.index + 1

    local formatted = vRP.format and vRP.format(payment) or tostring(payment)
    notify(source, "sucesso", ("Servico concluido: $%s."):format(formatted))

    if session.index > #job.route then
        if vRP.sendLog then
            vRP.sendLog("EMPREGOS_LEGAIS", ("ID %s concluiu %s e recebeu $%s."):format(userId, job.label, session.paid))
        end

        -- Remove o grupo ao finalizar toda a rota
        vRP.removeUserGroup(userId, job.group)
        sessions[source] = nil
        TriggerClientEvent("kronnos_jobs:finishClient", source)
    else
        TriggerClientEvent("kronnos_jobs:advanceClient", source, session.index)
    end
end

RegisterNetEvent("kronnos_jobs:list", function()
    local source = source
    if near(source, JobsConfig.Agency, JobsConfig.ActionDistance) then
        TriggerClientEvent("kronnos_jobs:showAgency", source)
    end
end)

RegisterNetEvent("kronnos_jobs:selectJob", function(jobId)
    startJob(source, jobId)
end)

-- CORREÇÃO: Remoção segura do grupo VRP ao cancelar o emprego
RegisterNetEvent("kronnos_jobs:cancelJob", function()
    local source = source
    local session = sessions[source]

    if session then
        local userId = getUserId(source)
        if userId then
            local job = JobsConfig.Jobs[session.jobId]
            if job and job.group then
                vRP.removeUserGroup(userId, job.group)
            end
        end
    end

    sessions[source] = nil
    cooldowns[source] = nil
end)

RegisterNetEvent("kronnos_jobs:completeStop", function(index)
    completeStop(source, index)
end)

RegisterCommand("emprego", function(source, args)
    if source <= 0 then return end
    startJob(source, args[1])
end)

-- Garante que se o cara der F8 quit ou crashar, o grupo não buga na memória do script (VRP salva no banco por padrão, mas limpa a sessão)
AddEventHandler("playerDropped", function()
    local source = source
    local session = sessions[source]

    if session then
        local userId = getUserId(source)
        if userId then
            local job = JobsConfig.Jobs[session.jobId]
            if job and job.group then
                vRP.removeUserGroup(userId, job.group)
            end
        end
    end

    sessions[source] = nil
    cooldowns[source] = nil
end)