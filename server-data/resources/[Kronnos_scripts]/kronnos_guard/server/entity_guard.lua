--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: entity_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Entities = { counters = {}, legalModels = {} }

local blacklists = {
    [1] = KG.Utils.modelSet(Config.Entities.blacklist.peds),
    [2] = KG.Utils.modelSet(Config.Entities.blacklist.vehicles),
    [3] = KG.Utils.modelSet(Config.Entities.blacklist.objects)
}
local limits = {
    [1] = Config.Entities.maxPeds,
    [2] = Config.Entities.maxVehicles,
    [3] = Config.Entities.maxObjects
}
local ignoredPopulationTypes = {}
for _, populationType in ipairs(Config.Entities.ignoredPopulationTypes or {}) do
    ignoredPopulationTypes[tonumber(populationType)] = true
end

function KG.Entities.registerLegal(source, model, entityType, duration)
    source = tonumber(source)
    local hash = type(model) == "number" and model or GetHashKey(model)
    KG.Entities.legalModels[source] = KG.Entities.legalModels[source] or {}
    KG.Entities.legalModels[source][hash] = {
        entityType = entityType, expires = os.time() + math.max(1, tonumber(duration) or 10)
    }
    return true
end

local function isLegal(source, model, entityType)
    local entry = KG.Entities.legalModels[source] and KG.Entities.legalModels[source][model]
    if not entry then return false end
    if entry.expires <= os.time() then KG.Entities.legalModels[source][model] = nil return false end
    return not entry.entityType or entry.entityType == entityType
end

local function increment(owner, entityType)
    local now = os.time()
    KG.Entities.counters[owner] = KG.Entities.counters[owner] or {}
    local bucket = KG.Entities.counters[owner][entityType]
    if not bucket or now - bucket.started >= Config.Entities.windowSeconds then
        bucket = { started = now, count = 0 }
        KG.Entities.counters[owner][entityType] = bucket
    end
    bucket.count = bucket.count + 1
    return bucket.count
end

AddEventHandler("entityCreating", function(entity)
    if not Config.Modules.antiEntitySpam then return end
    local owner = NetworkGetEntityOwner(entity)
    local entityType = GetEntityType(entity)
    local model = GetEntityModel(entity)
    if not owner or owner <= 0 or entityType < 1 or entityType > 3 then return end
    local populationType = GetEntityPopulationType(entity)
    if ignoredPopulationTypes[populationType] then return end
    if KG.Permissions.hasBypass(owner) or isLegal(owner, model, entityType) then return end
    if KG.Utils.isInGrace(owner) then return end

    local reason
    if blacklists[entityType] and blacklists[entityType][model] then
        reason = "blacklisted_model"
    elseif increment(owner, entityType) > (limits[entityType] or 10) then
        reason = "entity_spam"
    elseif Config.Entities.cancelUnknownOwner and owner <= 0 then
        reason = "unknown_owner"
    end
    if reason then
        CancelEvent()
        KG.State.stats.deletedEntities = KG.State.stats.deletedEntities + 1
        KG.Detections.report(owner, "entity:" .. reason, reason == "blacklisted_model" and "high" or "medium", {
            model = model, entityType = entityType, populationType = populationType
        }, {
            serverEvidence = true,
            points = reason == "blacklisted_model" and KG_CONSTANTS.SEVERITY.high or 0,
            autoPunish = reason == "blacklisted_model"
        })
    end
end)

AddEventHandler("entityCreated", function(entity)
    if not Config.Modules.antiEntitySpam or not DoesEntityExist(entity) then return end
    local owner = NetworkGetEntityOwner(entity)
    local entityType = GetEntityType(entity)
    local model = GetEntityModel(entity)
    local populationType = GetEntityPopulationType(entity)
    if ignoredPopulationTypes[populationType] then return end
    if owner and owner > 0 and blacklists[entityType] and blacklists[entityType][model]
        and not KG.Permissions.hasBypass(owner) and not isLegal(owner, model, entityType) then
        DeleteEntity(entity)
        KG.State.stats.deletedEntities = KG.State.stats.deletedEntities + 1
        KG.Detections.report(owner, "entity:blacklisted_created", "high", {
            model = model, entityType = entityType, populationType = populationType
        }, { serverEvidence = true, autoPunish = true })
    end
end)

AddEventHandler("playerDropped", function()
    KG.Entities.counters[source] = nil
    KG.Entities.legalModels[source] = nil
end)

exports("RegisterLegalEntity", KG.Entities.registerLegal)
