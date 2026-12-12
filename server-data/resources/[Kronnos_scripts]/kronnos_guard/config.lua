--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: config.lua.

==========================================================
]]
Config = {}

-- Adapter principal. autoDetect tenta vRPex, ESX e QBCore nesta ordem.
Config.Framework = {
    type = "vrpex",
    autoDetect = true
}

-- Cada permissao aceita a permissao do framework ou ACE.
Config.Permissions = {
    openPanel = {
        vrp = {
            "dono.permissao", "chefeadmin.permissao", "administrador.permissao",
            "moderador.permissao", "suporte.permissao"
        },
        ace = "kronnosguard.admin"
    },
    bypass = { vrp = "staff.permissao", ace = "kronnosguard.bypass" },
    manageBans = {
        vrp = { "dono.permissao", "chefeadmin.permissao", "administrador.permissao" },
        ace = "kronnosguard.bans"
    }
}

-- Staff nunca recebe punicao do KronnosGuard. Os IDs cobrem a conexao antes
-- de o datatable do vRP estar carregado; grupos e permissoes cobrem o runtime.
Config.StaffProtection = {
    enabled = true,
    blockAutomaticPunishments = true,
    blockManualPunishments = true,
    keepAuditLogs = true,
    protectedUserIds = { 1, 2, 3 },
    groups = {
        "dono", "off-dono",
        "chefeadmin", "off-chefeadmin",
        "administrador", "off-administrador",
        "moderador", "off-moderador",
        "suporte", "off-suporte"
    },
    permissions = {
        "staff.permissao",
        "dono.permissao", "off-dono.permissao",
        "chefeadmin.permissao", "off-chefeadmin.permissao",
        "administrador.permissao", "off-administrador.permissao",
        "moderador.permissao", "off-moderador.permissao",
        "suporte.permissao", "off-suporte.permissao"
    }
}

-- monitor: logs; manual: decisao humana; balanced: cauteloso; strict: thresholds 20% menores.
Config.Mode = "balanced"

-- Webhooks e IP puro nunca sao enviados ao client.
Config.Privacy = {
    storeIp = false,
    hashIp = true,
    screenshotsEnabled = true,
    videosEnabled = true,
    screenshotRequiresAdminAction = true,
    screenshotEncoding = "jpg",
    screenshotQuality = 0.90,
    screenshotTimeoutMs = 30000,
    screenshotCooldownSeconds = 20,
    videoDurationSeconds = 10,
    videoMaxWidth = 854,
    videoMaxHeight = 480,
    videoCooldownSeconds = 15,
    evidenceRetentionDays = 90
}

Config.AdminWall = {
    maxDistance = 1500.0,
    showSelf = true,
    showLines = true,
    showBoxes = true
}

-- Pontos acumulam por jogador e decaem durante a sessao.
Config.Risk = {
    kickAt = 70,
    tempBanAt = 100,
    permBanAt = 160,
    tempBanMinutes = 1440,
    decayEnabled = true,
    decayAmount = 5,
    decayEveryMinutes = 10,
    punishmentCooldownSeconds = 60,
    trustedScoreMultiplier = 0.25
}

-- Modulos podem ser alterados no painel e persistidos em kg_config.
Config.Modules = {
    antiEventSpam = true,
    secureEvents = true,
    antiEntitySpam = true,
    antiExplosion = true,
    antiTeleport = true,
    antiNoclip = true,
    antiGodmode = true,
    antiInvisibility = true,
    antiWeapon = true,
    antiVehicleModifier = true,
    antiStamina = true,
    antiResourceStop = true,
    antiCommandAbuse = true,
    antiChatSpam = false,
    antiMoneyExploit = true,
    antiItemExploit = true,
    safeZones = true
}

-- Mantenha URLs somente neste arquivo server-side.
Config.Webhooks = {
    default = GetConvar("kronnos_guard_webhook", ""),
    detections = "",
    bans = "",
    kicks = "",
    adminActions = "",
    errors = "",
    username = "KronnosGuard",
    avatarUrl = ""
}

-- Barreiras contra decisoes baseadas em um unico sinal ambiguo.
Config.FalsePositiveProtection = {
    neverAutoBanOnSingleClientFlag = true,
    requireMultipleSamplesForMovement = true,
    requireServerEvidenceForPermanentBan = true,
    ignoreHighPingAbove = 250,
    ignorePacketLoss = true,
    minimumDetectionIntervalSeconds = 5
}

Config.Grace = {
    joinSeconds = 300,
    spawnSeconds = 180,
    characterCreatorSeconds = 1800
}

Config.Database = {
    resource = "oxmysql",
    waitForReadySeconds = 20,
    cleanupLegacyFalseBans = true
}

Config.Connection = {
    supportDiscord = "",
    deferralMessage = "KronnosGuard: verificando banimentos..."
}

Config.Heartbeat = {
    intervalSeconds = 15,
    timeoutSeconds = 50,
    missesBeforeFlag = 2
}

Config.SecureEvents = {
    defaultCooldown = 1,
    defaultRateLimit = { max = 8, window = 10 },
    maxPayloadDepth = 5,
    maxStringLength = 512,
    maxTableItems = 64
}

-- Limites globais; cada chamada de export pode definir limites menores.
Config.Economy = {
    maxMoneyPerAction = 100000,
    highValueLogAt = 25000,
    dailyLimit = 500000,
    maxItemPerAction = 100,
    itemCooldownSeconds = 1,
    moneyCooldownSeconds = 1
}

-- Tipo de entidade: 1 ped, 2 veiculo, 3 objeto.
Config.Entities = {
    windowSeconds = 10,
    maxVehicles = 8,
    maxPeds = 12,
    maxObjects = 20,
    cancelUnknownOwner = false,
    -- Population types 1-6 sao entidades naturais do mapa/engine.
    ignoredPopulationTypes = { 1, 2, 3, 4, 5, 6 },
    blacklist = {
        vehicles = {},
        peds = {},
        objects = {}
    }
}

Config.Explosions = {
    windowSeconds = 10,
    maxPerWindow = 5,
    blockedTypes = {},
    allowedTypes = {},
    cancelInSafeZones = true
}

Config.Movement = {
    sampleMs = 2000,
    teleportDistance = 120.0,
    maxOnFootSpeed = 16.0,
    maxVehicleSpeed = 160.0,
    suspiciousSamples = 3,
    legalWindowSeconds = 10
}

Config.StateChecks = {
    intervalMs = 3000,
    suspiciousSamples = 3,
    -- Esta base usa 400 como vida maxima no respawn e em rotinas legitimas.
    maxHealth = 400,
    maxArmor = 100,
    minVisibleAlpha = 180
}

Config.Weapons = {
    checkIntervalMs = 2500,
    maxDamageModifier = 1.35,
    blacklist = {
        "WEAPON_RAILGUN",
        "WEAPON_RPG",
        "WEAPON_MINIGUN"
    }
}

Config.VehicleModifiers = {
    maxCheatPowerIncrease = 1.5,
    maxTopSpeedModifier = 1.5,
    suspiciousSamples = 3
}

Config.HoneypotEvents = {
    "kronnos_guard:giveMoney",
    "kronnos_guard:giveItem",
    "kronnos_guard:adminBypass"
}

Config.ProtectedResources = {
    "vrp",
    "oxmysql",
    "Kronnos_core",
    "Kronnos_inventory",
    "Kronnos_jobs",
    "Kronnos_police_armory",
    "kronnos_guard"
}

Config.SafeZones = {
    { name = "Hospital", coords = vector3(300.0, -585.0, 43.0), radius = 80.0 }
}

-- Para novos comandos, use o export RegisterProtectedCommand.
Config.ProtectedCommands = {
    giveitem = {
        vrp = { "dono.permissao", "chefeadmin.permissao", "administrador.permissao" },
        ace = "kronnosguard.admin"
    },
    item = {
        vrp = { "dono.permissao", "chefeadmin.permissao", "administrador.permissao" },
        ace = "kronnosguard.admin"
    },
    car = {
        vrp = { "dono.permissao", "chefeadmin.permissao", "administrador.permissao" },
        ace = "kronnosguard.admin"
    },
    dv = {
        vrp = {
            "dono.permissao", "chefeadmin.permissao", "administrador.permissao",
            "moderador.permissao"
        },
        ace = "kronnosguard.admin"
    }
}

Config.Panel = {
    maxRows = 200
}
