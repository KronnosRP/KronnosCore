--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_jobs: config.lua.

==========================================================
]]
JobsConfig = {}

JobsConfig.Agency = vector3(-264.62, -963.77, 31.22)
JobsConfig.VehicleSpawn = vector4(-274.17, -990.26, 31.09, 205.0)
JobsConfig.AgencyBlip = { sprite = 407, color = 2, scale = 0.8, name = "Agencia de Empregos" }
JobsConfig.ActionDistance = 4.0
JobsConfig.RouteDistance = 12.0
JobsConfig.PaymentCooldown = 4

JobsConfig.Jobs = {
    lixeiro = {
        label = "Lixeiro",
        category = "Servicos Urbanos",
        description = "Mantenha a cidade limpa recolhendo residuos em pontos residenciais e comerciais.",
        difficulty = "Facil",
        image = "assets/lixeiro.jpg",
        group = "lixeiro",
        vehicle = "trash",
        payment = { min = 450, max = 650 },
        start = vector4(-321.72, -1545.89, 31.02, 270.0),
        route = {
            vector3(-362.25, -1864.95, 20.53),
            vector3(114.47, -1462.05, 29.29),
            vector3(297.05, -2018.27, 20.49),
            vector3(42.61, -1877.82, 22.42),
            vector3(-535.12, -1220.63, 18.45)
        }
    },
    leiteiro = {
        label = "Leiteiro",
        category = "Abastecimento",
        description = "Abasteca mercados e comércios com entregas refrigeradas em diferentes bairros.",
        difficulty = "Facil",
        image = "assets/leiteiro.jpg",
        group = "leiteiro",
        vehicle = "speedo",
        payment = { min = 380, max = 560 },
        start = vector4(893.65, -2172.77, 30.51, 175.0),
        route = {
            vector3(255.55, -1013.38, 29.27),
            vector3(-48.42, -1757.89, 29.42),
            vector3(-707.42, -914.63, 19.22),
            vector3(-1224.12, -907.13, 12.33),
            vector3(1163.43, -323.92, 69.21)
        }
    },
    entregador = {
        label = "Entregador",
        category = "Logistica",
        description = "Transporte encomendas pela cidade cumprindo uma rota comercial de entregas.",
        difficulty = "Medio",
        image = "assets/entregador.jpg",
        group = "entregador",
        vehicle = "boxville2",
        payment = { min = 420, max = 620 },
        start = vector4(78.19, 111.84, 81.17, 160.0),
        route = {
            vector3(-296.75, -829.87, 32.42),
            vector3(-673.15, -981.42, 22.34),
            vector3(-1173.04, -1154.33, 5.65),
            vector3(-1308.19, -824.38, 17.15),
            vector3(-821.62, -1081.88, 11.13)
        }
    },
    carteiro = {
        label = "Carteiro",
        category = "Correspondencias",
        description = "Entregue cartas e pequenos pacotes com agilidade pelas áreas residenciais.",
        difficulty = "Facil",
        image = "assets/carteiro.jpg",
        group = "carteiro",
        vehicle = "faggio",
        payment = { min = 300, max = 470 },
        start = vector4(-413.31, -279.78, 35.47, 115.0),
        -- CORREÇÃO: Rotas ajustadas para calçadas de Mirror Park (fora de prédios)
        route = {
            vector3(1106.6, -753.5, 57.5),
            vector3(1131.5, -733.9, 56.6),
            vector3(1088.1, -668.7, 56.9),
            vector3(1015.6, -654.5, 57.7),
            vector3(1054.4, -734.0, 57.5)
        }
    },
    minerador = {
        label = "Minerador",
        category = "Industria",
        description = "Trabalhe na pedreira, inspecione áreas de extração e percorra terrenos difíceis.",
        difficulty = "Dificil",
        image = "assets/minerador.jpg",
        group = "minerador",
        vehicle = "rebel",
        payment = { min = 520, max = 760 },
        start = vector4(2954.34, 2787.85, 41.49, 5.0),
        route = {
            vector3(2947.43, 2818.74, 43.42),
            vector3(2977.79, 2791.14, 40.61),
            vector3(2995.18, 2753.46, 43.11),
            vector3(2925.62, 2796.42, 40.63),
            vector3(2904.71, 2742.48, 43.28)
        }
    }
}