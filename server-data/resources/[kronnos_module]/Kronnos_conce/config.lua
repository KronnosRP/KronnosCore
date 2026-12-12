--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_conce: config.lua.

==========================================================
]]
Config = {}

Config.DealershipLocation = vec3(-2199.44, -401.17, 14.24)
Config.DrawDistance = 5.0 

-- ==========================================
-- SHOWROOM (Renderização Local)
-- ==========================================
Config.Showroom = {
    carPos = vec4(-43.43, -1098.41, 26.42, 110.0),
    camPos = vec3(-46.60, -1103.62, 27.50),
    camLookAt = vec3(-43.43, -1098.41, 26.42)
}

-- ==========================================
-- TEST DRIVE & ENTREGA
-- ==========================================
Config.TestDrive = {
    Cost = 500, -- Taxa para evitar spam
    Duration = 60, -- Tempo em segundos
    Spawn = vec4(-11.87, -1080.34, 26.67, 132.8), -- Onde o carro spawna
    ReturnPos = vec3(-33.80, -1102.32, 26.42) -- Onde o jogador volta ao terminar
}

Config.DeliverySpawn = vec4(-11.87, -1080.34, 26.67, 132.8)

-- ==========================================
-- CATÁLOGO DE VEÍCULOS (Banco de Dados em Memória)
-- ==========================================
Config.Vehicles = {
    ["Hypercars"] = {
        { model = "nero", name = "Truffade Nero", price = 3500000, stock = 3, trunk = 10, speed = 98, engine = 100 },
        { model = "adder", name = "Truffade Adder", price = 3000000, stock = 5, trunk = 10, speed = 96, engine = 98 },
        { model = "xa21", name = "Ocelot XA-21", price = 2800000, stock = 4, trunk = 15, speed = 94, engine = 96 },
        { model = "osiris", name = "Pegassi Osiris", price = 2200000, stock = 8, trunk = 15, speed = 93, engine = 94 }
    },
    ["Esportivos"] = {
        { model = "t20", name = "Progen T20", price = 2500000, stock = 10, trunk = 20, speed = 95, engine = 100 },
        { model = "italigtb", name = "Progen Itali GTB", price = 2100000, stock = 5, trunk = 15, speed = 92, engine = 95 },
        { model = "zentorno", name = "Pegassi Zentorno", price = 1800000, stock = 15, trunk = 25, speed = 88, engine = 90 },
        { model = "sultanrs", name = "Karin Sultan RS", price = 1200000, stock = 12, trunk = 25, speed = 89, engine = 85 },
        { model = "elegy", name = "Annis Elegy RH8", price = 950000, stock = 20, trunk = 30, speed = 85, engine = 80 }
    },
    ["Luxo"] = {
        { model = "pariah", name = "Ocelot Pariah", price = 2000000, stock = 10, trunk = 20, speed = 95, engine = 90 },
        { model = "windsor", name = "Enus Windsor", price = 1800000, stock = 6, trunk = 35, speed = 78, engine = 82 },
        { model = "superd", name = "Enus Super Diamond", price = 1500000, stock = 5, trunk = 40, speed = 75, engine = 80 },
        { model = "cognoscenti", name = "Enus Cognoscenti", price = 1200000, stock = 8, trunk = 35, speed = 70, engine = 75 }
    },
    ["Motos"] = {
        { model = "shotaro", name = "Nagasaki Shotaro", price = 2500000, stock = 5, trunk = 0, speed = 98, engine = 95 },
        { model = "hakuchou", name = "Shitzu Hakuchou", price = 185000, stock = 25, trunk = 5, speed = 90, engine = 85 },
        { model = "gargoyle", name = "Western Gargoyle", price = 150000, stock = 15, trunk = 10, speed = 80, engine = 78 },
        { model = "bati", name = "Pegassi Bati 801", price = 120000, stock = 50, trunk = 5, speed = 85, engine = 80 },
        { model = "akuma", name = "Dinka Akuma", price = 95000, stock = 60, trunk = 5, speed = 82, engine = 75 }
    }
}