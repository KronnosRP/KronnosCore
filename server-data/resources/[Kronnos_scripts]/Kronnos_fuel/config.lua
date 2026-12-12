--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_fuel: config.lua.

==========================================================
]]
Config = {}

Config.PricePerLiter = 18
Config.MaxFuel = 100.0
Config.MinimumPurchase = 1.0
Config.PaymentMethods = {
    cash = true,
    bank = true
}

Config.InteractionDistance = 2.2
Config.VehicleDistance = 4.5
Config.MaxHoseDistance = 7.0
Config.FuelTickMs = 450
Config.LitersPerTick = 0.65

Config.ConsumptionTickMs = 1000
Config.BaseConsumption = 0.065
Config.RpmMultiplier = 2.6
Config.MinimumRpmFactor = 0.45
Config.SpeedMultiplier = 0.75
Config.SyncIntervalMs = 3000
Config.EmptyTankCheckMs = 250

Config.JerryCan = {
    enabled = true,
    weapon = "WEAPON_PETROLCAN",
    purchasePrice = 750,
    refillPrice = 450,
    maxAmmo = 4500,
    fuelPerTick = 0.35,
    ammoPerTick = 45,
    tickMs = 550
}

Config.VehicleClassMultiplier = {
    [0] = 0.85,  -- Compactos
    [1] = 0.95,  -- Sedans
    [2] = 1.10,  -- SUVs
    [3] = 1.00,  -- Coupes
    [4] = 1.25,  -- Muscle
    [5] = 1.05,  -- Classicos
    [6] = 1.15,  -- Esportivos
    [7] = 1.35,  -- Super
    [8] = 0.55,  -- Motos
    [9] = 1.25,  -- Off-road
    [10] = 1.45, -- Industrial
    [11] = 1.20, -- Utilitarios
    [12] = 1.30, -- Vans
    [13] = 0.00, -- Bicicletas
    [14] = 1.10, -- Barcos
    [15] = 1.85, -- Helicopteros
    [16] = 2.10, -- Avioes
    [17] = 1.15, -- Servico
    [18] = 1.20, -- Emergencia
    [19] = 1.60, -- Militar
    [20] = 1.50, -- Comercial
    [21] = 0.00
}

Config.NoFuelModels = {
    "BMX", "CRUISER", "FIXTER", "SCORCHER", "TRIBIKE", "TRIBIKE2", "TRIBIKE3"
}

Config.ElectricModels = {
    "AIRTUG", "CYCLONE", "DILETTANTE", "DILETTANTE2", "IMORGON",
    "KHAMELION", "NEON", "RAIDEN", "SURGE", "TEZERACT", "VOLTIC",
    "VOLTIC2", "IWAGEN", "OMNISEGT", "CADDY", "CADDY2", "CADDY3"
}

Config.PumpModels = {
    "prop_gas_pump_1a",
    "prop_gas_pump_1b",
    "prop_gas_pump_1c",
    "prop_gas_pump_1d",
    "prop_vintage_pump",
    "prop_gas_pump_old2",
    "prop_gas_pump_old3"
}

Config.Stations = {
    { name = "Posto Downtown", coords = vector3(49.41, 2778.79, 58.04) },
    { name = "Posto Sandy", coords = vector3(2005.05, 3773.88, 32.40) },
    { name = "Posto Grapeseed", coords = vector3(1687.15, 4929.39, 42.08) },
    { name = "Posto Paleto", coords = vector3(1701.31, 6416.03, 32.76) },
    { name = "Posto Route 68", coords = vector3(1179.95, 2640.10, 37.75) },
    { name = "Posto Harmony", coords = vector3(1039.96, 2671.13, 39.55) },
    { name = "Posto Tongva", coords = vector3(-2554.99, 2334.40, 33.08) },
    { name = "Posto Pacific", coords = vector3(-1799.04, 803.11, 138.70) },
    { name = "Posto Morningwood", coords = vector3(-1437.62, -276.75, 46.21) },
    { name = "Posto Little Seoul", coords = vector3(-526.02, -1211.00, 18.18) },
    { name = "Posto Strawberry", coords = vector3(265.65, -1261.31, 29.29) },
    { name = "Posto Grove", coords = vector3(-70.30, -1761.35, 29.53) },
    { name = "Posto La Mesa", coords = vector3(818.99, -1028.26, 26.40) },
    { name = "Posto Mirror Park", coords = vector3(1181.18, -330.64, 69.18) },
    { name = "Posto East Vinewood", coords = vector3(620.84, 269.10, 103.09) },
    { name = "Posto Richman", coords = vector3(-2096.60, -320.17, 13.17) },
    { name = "Posto Chumash", coords = vector3(-3241.89, 1001.46, 12.83) },
    { name = "Posto Zancudo", coords = vector3(-319.29, -1471.71, 30.55) },
    { name = "Posto Senora", coords = vector3(1784.32, 3330.55, 41.25) }
}

Config.Blip = {
    enabled = false,
    sprite = 361,
    color = 5,
    scale = 0.55,
    name = "Posto de Combustivel"
}
