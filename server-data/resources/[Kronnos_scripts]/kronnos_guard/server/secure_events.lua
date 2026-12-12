--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: secure_events.lua.

==========================================================
]]
local KG = KronnosGuard
KG.SecureEvents = { registry = {}, stats = {} }

local function validatePrimitive(value, rule, path)
    local expected = rule.type
    if value == nil then
        if rule.required then return false, path .. " is required" end
        return true
    end
    if type(value) ~= expected then return false, path .. " must be " .. expected end
    if expected == "number" then
        if value ~= value or value == math.huge or value == -math.huge then return false, path .. " is not finite" end
        if rule.integer and value % 1 ~= 0 then return false, path .. " must be integer" end
        if rule.min and value < rule.min then return false, path .. " below minimum" end
        if rule.max and value > rule.max then return false, path .. " above maximum" end
    elseif expected == "string" then
        if rule.minLength and #value < rule.minLength then return false, path .. " too short" end
        if #value > (rule.maxLength or Config.SecureEvents.maxStringLength) then return false, path .. " too long" end
        if rule.pattern and not value:match(rule.pattern) then return false, path .. " invalid format" end
        if rule.enum then
            local found = false
            for _, item in ipairs(rule.enum) do if value == item then found = true break end end
            if not found then return false, path .. " not allowed" end
        end
    elseif expected == "table" then
        if KG.Utils.tableSize(value) > (rule.maxItems or Config.SecureEvents.maxTableItems) then
            return false, path .. " has too many items"
        end
    end
    return true
end

local function validateValue(value, rule, path, depth)
    depth = depth or 0
    if depth > Config.SecureEvents.maxPayloadDepth then return false, path .. " is too deep" end
    local ok, errorMessage = validatePrimitive(value, rule, path)
    if not ok or value == nil or rule.type ~= "table" then return ok, errorMessage end
    if rule.schema then
        for key, childRule in pairs(rule.schema) do
            local childOk, childError = validateValue(value[key], childRule, path .. "." .. tostring(key), depth + 1)
            if not childOk then return false, childError end
        end
        if rule.rejectExtraFields then
            for key in pairs(value) do
                if not rule.schema[key] then return false, path .. "." .. tostring(key) .. " is not allowed" end
            end
        end
    end
    return true
end

function KG.SecureEvents.validatePayload(payload, schema, rejectExtraFields)
    if type(payload) ~= "table" then return false, "payload must be table" end
    schema = schema or {}
    for key, rule in pairs(schema) do
        local ok, errorMessage = validateValue(payload[key], rule, tostring(key), 0)
        if not ok then return false, errorMessage end
    end
    if rejectExtraFields ~= false then
        for key in pairs(payload) do
            if not schema[key] then return false, tostring(key) .. " is not allowed" end
        end
    end
    return true
end

function KG.SecureEvents.addRateLimit(source, eventName, settings)
    settings = settings or Config.SecureEvents.defaultRateLimit
    local key = ("%s:%s"):format(source, eventName)
    local now = os.time()
    local bucket = KG.State.rateLimits[key]
    if not bucket or now - bucket.started >= settings.window then
        bucket = { started = now, count = 0 }
        KG.State.rateLimits[key] = bucket
    end
    bucket.count = bucket.count + 1
    return bucket.count <= settings.max, bucket.count
end

function KG.SecureEvents.isEventAllowed(source, eventName, payload, options)
    options = options or {}
    if not KG.Utils.validSource(source) then return false, "invalid_source" end

    local rateOk = KG.SecureEvents.addRateLimit(source, eventName, options.rateLimit)
    if not rateOk then return false, "rate_limit" end

    local cooldown = tonumber(options.cooldown or Config.SecureEvents.defaultCooldown) or 0
    if cooldown > 0 then
        local cooldownOk = KG.Utils.cooldown("event:" .. eventName, source, cooldown)
        if not cooldownOk then return false, "cooldown" end
    end

    local payloadOk, payloadError = KG.SecureEvents.validatePayload(
        payload, options.schema or {}, options.rejectExtraFields ~= false
    )
    if not payloadOk then return false, "schema:" .. payloadError end

    if options.permission and not KG.Permissions.check(source, options.permission) then
        return false, "permission"
    end

    if options.allowedJobs and #options.allowedJobs > 0 then
        local job = KG.Framework.getJob and KG.Framework.getJob(source) or nil
        local allowed = false
        for _, name in ipairs(options.allowedJobs) do if job == name then allowed = true break end end
        if not allowed then return false, "job" end
    end

    if options.requireNearCoords then
        local playerCoords = KG.Utils.getCoords(source)
        local nearest = math.huge
        for _, coords in ipairs(options.allowedCoords or {}) do
            nearest = math.min(nearest, KG.Utils.distance(playerCoords, coords))
        end
        if nearest > (options.maxDistance or 5.0) then return false, "distance" end
    end

    if options.stateValidator then
        local ok, result = pcall(options.stateValidator, source, payload)
        if not ok or result ~= true then return false, "state" end
    end
    return true
end

function KG.SecureEvents.register(eventName, options, callback)
    if type(eventName) ~= "string" or eventName == "" then return false, "invalid_event_name" end
    if type(callback) ~= "function" then return false, "invalid_callback" end
    if KG.SecureEvents.registry[eventName] then return false, "already_registered" end
    options = options or {}
    KG.SecureEvents.registry[eventName] = options
    KG.SecureEvents.stats[eventName] = { accepted = 0, blocked = 0, lastFailure = nil }

    RegisterNetEvent(eventName)
    AddEventHandler(eventName, function(payload)
        local playerSource = source
        local allowed, failure = KG.SecureEvents.isEventAllowed(playerSource, eventName, payload, options)
        local stats = KG.SecureEvents.stats[eventName]
        if not allowed then
            stats.blocked, stats.lastFailure = stats.blocked + 1, failure
            KG.State.stats.blockedEvents = KG.State.stats.blockedEvents + 1
            KG.Detections.report(playerSource, "secure_event:" .. eventName, "medium", {
                failure = failure,
                payload = options.logPayload and payload or nil
            }, { serverEvidence = true, points = options.riskOnFail or 25 })
            CancelEvent()
            return
        end
        stats.accepted = stats.accepted + 1
        local ok, errorMessage = pcall(callback, playerSource, payload)
        if not ok then
            KG.DB.addLog("error", "Erro em secure event " .. eventName, { error = errorMessage })
            KG.Webhooks.error("Erro em secure event", { event = eventName, error = errorMessage })
        end
    end)
    return true
end

KG.RegisterSecureEvent = KG.SecureEvents.register
KG.ValidatePayload = KG.SecureEvents.validatePayload
KG.AddEventRateLimit = KG.SecureEvents.addRateLimit
KG.IsEventAllowed = KG.SecureEvents.isEventAllowed

exports("RegisterSecureEvent", KG.SecureEvents.register)
exports("ValidatePayload", KG.SecureEvents.validatePayload)
exports("AddEventRateLimit", KG.SecureEvents.addRateLimit)
exports("IsEventAllowed", KG.SecureEvents.isEventAllowed)
