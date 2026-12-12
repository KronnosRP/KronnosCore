--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: utils.lua.

==========================================================
]]
KronnosTuning = KronnosTuning or {}

KronnosTuning.ModSlots = {
    modSpoilers = 0,
    modFrontBumper = 1,
    modRearBumper = 2,
    modSideSkirt = 3,
    modExhaust = 4,
    modFrame = 5,
    modGrille = 6,
    modHood = 7,
    modFender = 8,
    modRightFender = 9,
    modRoof = 10,
    modEngine = 11,
    modBrakes = 12,
    modTransmission = 13,
    modHorns = 14,
    modSuspension = 15,
    modArmor = 16,
    modFrontWheels = 23,
    modBackWheels = 24,
    modPlateHolder = 25,
    modVanityPlate = 26,
    modTrimA = 27,
    modOrnaments = 28,
    modDashboard = 29,
    modDial = 30,
    modDoorSpeaker = 31,
    modSeats = 32,
    modSteeringWheel = 33,
    modShifterLeavers = 34,
    modPlaques = 35,
    modSpeakers = 36,
    modTrunk = 37,
    modHydrolic = 38,
    modEngineBlock = 39,
    modAirFilter = 40,
    modStruts = 41,
    modArchCover = 42,
    modAerials = 43,
    modTrimB = 44,
    modTank = 45,
    modWindows = 46,
    modLivery = 48
}

KronnosTuning.ModNamesBySlot = {}
for key, slot in pairs(KronnosTuning.ModSlots) do
    KronnosTuning.ModNamesBySlot[slot] = key
end

local function sameArray(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for i = 1, math.max(#a, #b) do
        if tonumber(a[i]) ~= tonumber(b[i]) then return false end
    end
    return true
end

function KronnosTuning.SameValue(a, b)
    if type(a) == "table" or type(b) == "table" then return sameArray(a, b) end
    return a == b
end

function KronnosTuning.ClampNumber(value, minValue, maxValue, fallback)
    local number = tonumber(value)
    if not number then return fallback or minValue end
    if minValue and number < minValue then return minValue end
    if maxValue and number > maxValue then return maxValue end
    return number
end

function KronnosTuning.GetPriceForKey(key, value)
    local priceGroup = Config.PriceGroups[key]
    if not priceGroup then return 0 end

    local price = Config.Prices[priceGroup]
    if type(price) == "table" then
        local level = tonumber(value) or -1
        if level < 0 then return 0 end
        return tonumber(price[level + 2] or price[#price] or 0) or 0
    end

    if type(value) == "boolean" and value == false then return 0 end
    if type(value) == "number" and value < 0 then return 0 end
    return tonumber(price) or 0
end

function KronnosTuning.GetChangedPrice(key, oldValue, newValue)
    if KronnosTuning.SameValue(oldValue, newValue) then return 0 end
    return KronnosTuning.GetPriceForKey(key, newValue)
end

function KronnosTuning.Notify(source, kind, message, time)
    if source then
        TriggerClientEvent("Notify", source, kind, message, time or 5000)
    else
        TriggerEvent("Notify", kind, message, time or 5000)
    end
end
