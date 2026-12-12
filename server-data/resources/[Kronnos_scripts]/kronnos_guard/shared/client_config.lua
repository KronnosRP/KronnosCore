--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: client_config.lua.

==========================================================
]]
Config = {
    Modules = {
        antiTeleport = true,
        antiNoclip = true,
        antiGodmode = true,
        antiInvisibility = true,
        antiWeapon = true,
        antiVehicleModifier = true,
        antiResourceStop = true,
        antiStamina = true
    },
    Heartbeat = {
        intervalSeconds = 15
    },
    Movement = {
        sampleMs = 2000,
        teleportDistance = 120.0,
        maxOnFootSpeed = 16.0,
        maxVehicleSpeed = 160.0,
        suspiciousSamples = 3
    },
    StateChecks = {
        intervalMs = 3000,
        suspiciousSamples = 3,
        maxHealth = 400,
        maxArmor = 100,
        minVisibleAlpha = 180
    },
    Weapons = {
        checkIntervalMs = 2500,
        maxDamageModifier = 1.35,
        blacklist = {
            "WEAPON_RAILGUN",
            "WEAPON_RPG",
            "WEAPON_MINIGUN"
        }
    },
    VehicleModifiers = {
        maxCheatPowerIncrease = 1.5,
        maxTopSpeedModifier = 1.5,
        suspiciousSamples = 3
    },
    AdminWall = {
        maxDistance = 1500.0,
        showSelf = true,
        showLines = true,
        showBoxes = true
    }
}
