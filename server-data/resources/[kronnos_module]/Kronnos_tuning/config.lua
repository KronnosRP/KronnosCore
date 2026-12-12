--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: config.lua.

==========================================================
]]
Config = Config or {}

Config.OpenKey = 38
Config.DrawDistance = 80.0
Config.InteractionDistance = 8.0
Config.VehicleSearchDistance = 7.0
Config.RequireDriver = false
Config.RequireInsideVehicle = false
Config.OnlyOwnerCanTune = true
Config.AllowServiceVehicles = false
Config.PaymentType = "bank" -- bank, wallet, full
Config.UsePermission = false
Config.Permission = "mecanico.permissao"

Config.Security = {
    CooldownMs = 2500,
    SessionTimeoutMs = 900000,
    MaxJsonBytes = 65000,
    MaxDistanceFromShop = 12.0
}

Config.Marker = {
    type = 27,
    scale = vec3(2.4, 2.4, 1.0),
    color = { 0, 180, 255, 120 }
}

Config.Blip = {
    sprite = 72,
    color = 5,
    scale = 0.65,
    name = "Centro de Tunagem"
}

Config.Locations = {
    {
        name = "Centro de Tunagem",
        coords = vec3(126.74, -1096.24, 29.23),
        heading = 90.0,
        blip = true,
        permission = nil
    }
}

Config.Camera = {
    default = "front",
    distance = 6.2,
    minDistance = 3.2,
    maxDistance = 10.0,
    height = 1.8,
    views = {
        front = { label = "Frente", angle = 25.0, height = 1.5, distance = 6.0 },
        rear = { label = "Traseira", angle = 205.0, height = 1.5, distance = 6.0 },
        side = { label = "Lateral", angle = 105.0, height = 1.65, distance = 6.6 },
        wheels = { label = "Rodas", angle = 70.0, height = 0.65, distance = 4.0 },
        interior = { label = "Interior", angle = 35.0, height = 1.15, distance = 2.2 }
    }
}

Config.Prices = {
    engine = { 0, 2800, 5600, 9200, 13500 },
    brakes = { 0, 2200, 4600, 7600 },
    transmission = { 0, 2600, 5900, 9400 },
    suspension = { 0, 1800, 3600, 6500, 8800 },
    armor = { 0, 5200, 11000, 19000, 28000, 38000 },
    turbo = 15000,
    xenon = 4500,
    tyreSmoke = 2800,
    visual = 1800,
    wheels = 3200,
    paint = 1600,
    neon = 6000,
    extra = 1200,
    plate = 900,
    horn = 1200,
    livery = 2500,
    windowTint = 1500
}

Config.PriceGroups = {
    modEngine = "engine",
    modBrakes = "brakes",
    modTransmission = "transmission",
    modSuspension = "suspension",
    modArmor = "armor",
    modTurbo = "turbo",
    modXenon = "xenon",
    xenonColor = "xenon",
    modSmokeEnabled = "tyreSmoke",
    tyreSmokeColor = "tyreSmoke",
    modSpoilers = "visual",
    modFrontBumper = "visual",
    modRearBumper = "visual",
    modSideSkirt = "visual",
    modExhaust = "visual",
    modFrame = "visual",
    modGrille = "visual",
    modHood = "visual",
    modFender = "visual",
    modRightFender = "visual",
    modRoof = "visual",
    modTrimA = "visual",
    modOrnaments = "visual",
    modDashboard = "visual",
    modDial = "visual",
    modDoorSpeaker = "visual",
    modSeats = "visual",
    modSteeringWheel = "visual",
    modShifterLeavers = "visual",
    modPlaques = "visual",
    modSpeakers = "visual",
    modTrunk = "visual",
    modHydrolic = "visual",
    modEngineBlock = "visual",
    modAirFilter = "visual",
    modStruts = "visual",
    modArchCover = "visual",
    modAerials = "visual",
    modTrimB = "visual",
    modTank = "visual",
    modWindows = "visual",
    modFrontWheels = "wheels",
    modBackWheels = "wheels",
    wheelType = "wheels",
    wheelColor = "paint",
    customTires = "wheels",
    color1 = "paint",
    color2 = "paint",
    pearlescentColor = "paint",
    interiorColor = "paint",
    dashboardColor = "paint",
    neonEnabled = "neon",
    neonColor = "neon",
    extras = "extra",
    windowTint = "windowTint",
    plateIndex = "plate",
    modHorns = "horn",
    modLivery = "livery",
    livery = "livery"
}

Config.ModLabels = {
    modSpoilers = "Spoiler",
    modFrontBumper = "Para-choque dianteiro",
    modRearBumper = "Para-choque traseiro",
    modSideSkirt = "Saias laterais",
    modExhaust = "Escapamento",
    modFrame = "Gaiola",
    modGrille = "Grade",
    modHood = "Capo",
    modFender = "Para-lama esquerdo",
    modRightFender = "Para-lama direito",
    modRoof = "Teto",
    modEngine = "Motor",
    modBrakes = "Freios",
    modTransmission = "Transmissao",
    modHorns = "Buzina",
    modSuspension = "Suspensao",
    modArmor = "Blindagem",
    modTurbo = "Turbo",
    modXenon = "Xenon",
    modFrontWheels = "Rodas dianteiras",
    modBackWheels = "Rodas traseiras",
    modLivery = "Livery"
}

Config.PaintPalette = {
    { label = "Preto", value = 0 },
    { label = "Cinza Grafite", value = 1 },
    { label = "Prata", value = 4 },
    { label = "Branco", value = 111 },
    { label = "Vermelho", value = 27 },
    { label = "Vinho", value = 34 },
    { label = "Azul", value = 64 },
    { label = "Azul Escuro", value = 73 },
    { label = "Verde", value = 55 },
    { label = "Amarelo", value = 89 },
    { label = "Laranja", value = 38 },
    { label = "Marrom", value = 45 },
    { label = "Roxo", value = 71 },
    { label = "Dourado", value = 37 }
}

Config.NeonPalette = {
    { label = "Branco", value = { 255, 255, 255 } },
    { label = "Azul", value = { 0, 120, 255 } },
    { label = "Verde", value = { 0, 220, 120 } },
    { label = "Vermelho", value = { 255, 40, 40 } },
    { label = "Roxo", value = { 120, 80, 255 } },
    { label = "Ambar", value = { 255, 170, 40 } }
}

Config.XenonColors = {
    { label = "Padrao", value = 255 },
    { label = "Branco", value = 0 },
    { label = "Azul", value = 1 },
    { label = "Azul Eletrico", value = 2 },
    { label = "Menta", value = 3 },
    { label = "Verde Lima", value = 4 },
    { label = "Amarelo", value = 5 },
    { label = "Dourado", value = 6 },
    { label = "Laranja", value = 7 },
    { label = "Vermelho", value = 8 },
    { label = "Rosa", value = 9 },
    { label = "Roxo", value = 10 },
    { label = "Blacklight", value = 12 }
}

Config.WheelTypes = {
    { label = "Sport", value = 0 },
    { label = "Muscle", value = 1 },
    { label = "Lowrider", value = 2 },
    { label = "SUV", value = 3 },
    { label = "Off-road", value = 4 },
    { label = "Tuner", value = 5 },
    { label = "Moto", value = 6 },
    { label = "High End", value = 7 },
    { label = "Bennys", value = 8 },
    { label = "Bennys Bespoke", value = 9 },
    { label = "Open Wheel", value = 10 },
    { label = "Street", value = 11 },
    { label = "Track", value = 12 }
}
