--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: utils.lua.

==========================================================
]]
KronnosGuard = KronnosGuard or {}
local KG = KronnosGuard

KG.State = KG.State or {
    risk = {},
    detections = {},
    cooldowns = {},
    rateLimits = {},
    legal = {},
    watched = {},
    trusted = {},
    heartbeat = {},
    sessions = {},
    grace = {},
    punishments = {},
    stats = {
        blockedEvents = 0,
        deletedEntities = 0,
        blockedExplosions = 0,
        kicks = 0,
        bans = 0
    }
}

KG.Utils = {}

function KG.Utils.now()
    return os.time()
end

function KG.Utils.safeJson(value)
    local ok, encoded = pcall(json.encode, value)
    return ok and encoded or "{}"
end

function KG.Utils.decode(value, fallback)
    if type(value) ~= "string" or value == "" then return fallback end
    local ok, decoded = pcall(json.decode, value)
    return ok and decoded or fallback
end

function KG.Utils.trim(value)
    if type(value) ~= "string" then return "" end
    return value:match("^%s*(.-)%s*$")
end

function KG.Utils.clamp(value, minimum, maximum)
    value = tonumber(value) or minimum
    if value < minimum then return minimum end
    if value > maximum then return maximum end
    return value
end

function KG.Utils.tableSize(value)
    if type(value) ~= "table" then return 0 end
    local count = 0
    for _ in pairs(value) do count = count + 1 end
    return count
end

function KG.Utils.copy(value, depth)
    depth = depth or 0
    if type(value) ~= "table" or depth > 6 then return value end
    local output = {}
    for key, item in pairs(value) do
        output[KG.Utils.copy(key, depth + 1)] = KG.Utils.copy(item, depth + 1)
    end
    return output
end

function KG.Utils.getIdentifiers(source)
    local identifiers = {
        license = nil, license2 = nil, discord = nil, fivem = nil,
        steam = nil, live = nil, xbl = nil, ip = nil
    }
    for _, identifier in ipairs(GetPlayerIdentifiers(source)) do
        local kind = identifier:match("^([^:]+):")
        if kind and identifiers[kind] == nil then identifiers[kind] = identifier end
    end
    return identifiers
end

function KG.Utils.hash(value)
    if not value then return nil end
    local salted = GetConvar("kronnosguard_hash_salt", "kronnosguard-local") .. ":" .. value
    local hash = 5381
    for index = 1, #salted do
        hash = (hash * 33 + salted:byte(index)) % 4294967296
    end
    return ("%08x"):format(hash)
end

function KG.Utils.publicIdentifiers(source)
    local identifiers = KG.Utils.getIdentifiers(source)
    if not Config.Privacy.storeIp then identifiers.ip = nil end
    if Config.Privacy.hashIp then
        local endpoint = GetPlayerEndpoint(source)
        identifiers.ip_hash = endpoint and KG.Utils.hash(endpoint) or nil
        identifiers.ip = nil
    end
    return identifiers
end

function KG.Utils.getCoords(source)
    local ped = GetPlayerPed(source)
    if not ped or ped <= 0 then return nil end
    local coords = GetEntityCoords(ped)
    if not coords then return nil end
    return { x = coords.x + 0.0, y = coords.y + 0.0, z = coords.z + 0.0 }
end

function KG.Utils.distance(a, b)
    if not a or not b then return math.huge end
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function KG.Utils.isInSafeZone(coords)
    if not Config.Modules.safeZones or not coords then return false, nil end
    for _, zone in ipairs(Config.SafeZones) do
        if KG.Utils.distance(coords, zone.coords) <= zone.radius then
            return true, zone.name
        end
    end
    return false, nil
end

function KG.Utils.validSource(source)
    source = tonumber(source)
    return source and source > 0 and GetPlayerName(source) ~= nil
end

function KG.Utils.randomId(prefix)
    local seed = ("%s:%s:%s:%s"):format(prefix or "KG", os.time(), math.random(), GetGameTimer())
    return ("%s-%s-%s"):format(prefix or "KG", os.date("%Y%m%d"), KG.Utils.hash(seed):upper())
end

function KG.Utils.log(level, message)
    print(("[%s][%s] %s"):format(KG_CONSTANTS.NAME, level:upper(), message))
end

function KG.Utils.modelSet(list)
    local result = {}
    for _, model in ipairs(list or {}) do
        local hash = type(model) == "number" and model or GetHashKey(model)
        result[hash] = true
    end
    return result
end

function KG.Utils.cooldown(bucket, key, seconds)
    local now = os.time()
    KG.State.cooldowns[bucket] = KG.State.cooldowns[bucket] or {}
    local expires = KG.State.cooldowns[bucket][key] or 0
    if expires > now then return false, expires - now end
    KG.State.cooldowns[bucket][key] = now + seconds
    return true, 0
end

function KG.Utils.setLegal(source, kind, reason, duration)
    source = tonumber(source)
    if not KG.Utils.validSource(source) then return false end
    KG.State.legal[source] = KG.State.legal[source] or {}
    KG.State.legal[source][kind] = {
        reason = tostring(reason or "registered"),
        expires = os.time() + math.max(1, tonumber(duration) or 5)
    }
    return true
end

function KG.Utils.isLegal(source, kind)
    local entry = KG.State.legal[source] and KG.State.legal[source][kind]
    if not entry then return false end
    if entry.expires <= os.time() then
        KG.State.legal[source][kind] = nil
        return false
    end
    return true, entry.reason
end

function KG.Utils.setGrace(source, reason, duration)
    source = tonumber(source)
    if not KG.Utils.validSource(source) then return false end
    local expires = os.time() + math.max(1, tonumber(duration) or Config.Grace.spawnSeconds)
    local current = KG.State.grace[source]
    if not current or current.expires < expires then
        KG.State.grace[source] = {
            reason = tostring(reason or "spawn"),
            expires = expires
        }
    end
    return true
end

function KG.Utils.isInGrace(source)
    local entry = KG.State.grace[tonumber(source)]
    if not entry then return false end
    if entry.expires <= os.time() then
        KG.State.grace[tonumber(source)] = nil
        return false
    end
    return true, entry.reason, entry.expires - os.time()
end
