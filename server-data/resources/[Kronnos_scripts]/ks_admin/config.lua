--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_admin: config.lua.

==========================================================
]]
if not _PerformHttpRequestWrapperAdded then
    _PerformHttpRequestWrapperAdded = true
    local _original_PerformHttpRequest = PerformHttpRequest
    PerformHttpRequest = function(url, cb, method, data, headers)
        if type(url) ~= "string" or url == "" or url == "none" then return end
        return _original_PerformHttpRequest(url, cb, method, data, headers)
    end
end
Config = {}

-- ========================================
-- CONFIGURAÇÕES GERAIS
-- ========================================
Config.Command = "painel"
Config.Permission = "staff.permissao"

-- ========================================
-- MAPA COMPLETO DE ITENS
-- ========================================
Config.ItemNames = {
    -- COMIDAS
    ["hamburguer"] = "Hambúrguer",
    ["pizza"] = "Fatia de Pizza",
    ["batata_frita"] = "Batata Frita",
    ["sanduiche"] = "Sanduíche",
    ["salada"] = "Salada",
    ["chocolate"] = "Barra de Chocolate",
    ["biscoito"] = "Biscoito",
    ["macarrao"] = "Macarrão",
    ["sushi"] = "Sushi",
    ["bolo"] = "Fatia de Bolo",
    
    -- BEBIDAS
    ["leite"] = "Leite",
    ["cha_gengibre"] = "Chá de Gengibre",
    ["suco_uva"] = "Suco de Uva",
    ["vitamina"] = "Vitamina de Frutas",
    ["isotonico"] = "Isotônico",
    ["agua"] = "Garrafa de Água",
    ["cafe"] = "Café",
    ["suco_laranja"] = "Suco de Laranja",
    ["refrigerante"] = "Refrigerante",
    ["cha_verde"] = "Chá Verde",
    ["energetico"] = "Energético",
    ["vodka"] = "Vodka",
    ["cerveja"] = "Cerveja",
    ["corote"] = "Corote",
    ["pinga"] = "Pinga",
    ["whisky"] = "Whisky",
    ["absinto"] = "Absinto",
    ["skolb"] = "Skol Beats",
    
    -- ITENS PADRÃO
    ["roupas"] = "Roupas",
    ["dinheiro"] = "Dinheiro",
    ["mochila"] = "Mochila",
    ["algemas"] = "Algemas",
    ["alianca"] = "Aliança",
    ["radio"] = "Rádio",
    ["celular"] = "Celular",
    ["pneus"] = "Pneus",
    ["repairkit2"] = "Kit de Reparo",
    ["attachs"] = "Attachs",
    ["cordas"] = "Cordas",
    ["portearma"] = "Porte de Armas",
    ["bisturi"] = "Bisturi de Cirurgia",
    ["colete"] = "Colete",
    
    -- JOALHERIA
    ["relogioroubado"] = "Relógio Roubado",
    ["colarroubado"] = "Colar Roubado",
    ["anelroubado"] = "Anel Roubado",
    ["brincoroubado"] = "Brinco Roubado",
    ["pulseiraroubada"] = "Pulseira Roubada",
    
    -- PESCA
    ["isca"] = "Isca",
    ["dourado"] = "Dourado",
    ["corvina"] = "Corvina",
    ["salmao"] = "Salmão",
    
    -- ILEGAIS
    ["keycard"] = "Keycard",
    ["cartaovirgem"] = "Cartão Virgem",
    ["pendrive"] = "Pendrive Ilegal",
    ["c4"] = "C4",
    ["contador"] = "Contador",
    ["linha"] = "Linha",
    ["capsulas"] = "Cápsulas",
    ["polvora"] = "Pólvora",
    ["tecido"] = "Tecido",
    ["pecadearma"] = "Peça de Arma",
    ["gatilho"] = "Gatilhos",
    ["placa-metal"] = "Placa de Metal",
    ["molas"] = "Molas",
    ["dinheirosujo"] = "Dinheiro Sujo",
    ["capuz"] = "Capuz",
    ["lockpick"] = "Lockpick",
    ["papel"] = "Papel",
    ["ticketcorrida"] = "Ticket de Corrida",
    
    -- DROGAS
    ["adubo"] = "Adubo",
    ["maconha"] = "Maconha",
    ["cocaina"] = "Cocaína",
    ["lsd"] = "LSD",
    ["acidoc"] = "Ácido Corrosivo",
    ["componenteq"] = "Componente Químico",
    
    -- REMÉDIOS
    ["amoxilina"] = "Amoxilina",
    ["cataflan"] = "Cataflan",
    ["cicatricure"] = "Cicatricure",
    ["clozapina"] = "Clozapina",
    ["dipirona"] = "Dipirona",
    ["paracetamol"] = "Paracetamol",
    ["rivotril"] = "Rivotril",
    ["riopan"] = "Riopan",
    ["luftal"] = "Luftal",
    ["coumadin"] = "Coumadin",
    ["dorflex"] = "Dorflex",
    ["anticoncepcional"] = "Anticoncepcional",
    ["camisinha"] = "Camisinha",
    ["fluoxetina"] = "Fluoxetina",
    ["bandagem"] = "Bandagem",
    
    -- ARMAS - PISTOLAS
    ["WEAPON_SNSPISTOL_MK2"] = "Fajuta",
    ["AMMO_SNSPISTOL_MK2"] = "M-Fajuta",
    ["WEAPON_PISTOL_MK2"] = "Five-Seven",
    ["AMMO_PISTOL_MK2"] = "M-Five-Seven",
    ["WEAPON_GUSENBERG"] = "Thompson",
    ["AMMO_GUSENBERG"] = "M-Thompson",
    ["WEAPON_PISTOL50"] = "Desert Eagle",
    ["AMMO_PISTOL50"] = "M-Desert",
    ["WEAPON_COMBATPISTOL"] = "Glock",
    ["AMMO_COMBATPISTOL"] = "M-Glock",
    ["WEAPON_COMBATPDW"] = "Combat PDW",
    ["AMMO_COMBATPDW"] = "M-Pdw",
    
    -- ARMAS - MELEE
    ["WEAPON_HATCHET"] = "Machado",
    ["WEAPON_KNIFE"] = "Faca",
    ["WEAPON_DAGGER"] = "Dagger",
    ["WEAPON_KNUCKLE"] = "Knuckle",
    ["WEAPON_MACHETE"] = "Machete",
    ["WEAPON_SWITCHBLADE"] = "SwitchBlade",
    ["WEAPON_WRENCH"] = "Wrench",
    ["WEAPON_HAMMER"] = "Hammer",
    ["WEAPON_GOLFCLUB"] = "GolfClub",
    ["WEAPON_CROWBAR"] = "CrowBar",
    ["WEAPON_NIGHTSTICK"] = "Cassetete",
    ["WEAPON_FLASHLIGHT"] = "Lanterna",
    ["WEAPON_BAT"] = "Bastão de Beisebol",
    ["WEAPON_BOTTLE"] = "Bottle",
    ["WEAPON_BATTLEAXE"] = "Battleaxe",
    ["WEAPON_POOLCUE"] = "Taco Sinuca",
    ["GADGET_PARACHUTE"] = "Paraquedas",
    ["WEAPON_FLAREGUN"] = "Sinalizador",
    ["AMMO_FLAREGUN"] = "M-Sinalizador",
    
    -- ARMAS - SUBMETRALHADORAS
    ["WEAPON_MACHINEPISTOL"] = "Tec-9",
    ["AMMO_MACHINEPISTOL"] = "M-Tec-9",
    ["WEAPON_SMG_MK2"] = "SMG MK2",
    ["AMMO_SMG_MK2"] = "M-SMG MK2",
    ["WEAPON_SMG"] = "SMG",
    ["AMMO_SMG"] = "M-SMG",
    ["WEAPON_MICROSMG"] = "UZI",
    ["AMMO_MICROSMG"] = "M-UZI",
    ["WEAPON_ASSAULTSMG"] = "SMG Assault",
    ["AMMO_ASSAULTSMG"] = "M-SMG Assault",
    
    -- ARMAS - SHOTGUNS
    ["WEAPON_SAWNOFFSHOTGUN"] = "Shotgun",
    ["AMMO_SAWNOFFSHOTGUN"] = "M-Shotgun",
    ["WEAPON_PUMPSHOTGUN_MK2"] = "Pump Shotgun",
    ["AMMO_PUMPSHOTGUN_MK2"] = "M-Pump Shotgun",
    
    -- ARMAS - FUZIS
    ["WEAPON_ASSAULTRIFLE"] = "AK-74",
    ["AMMO_ASSAULTRIFLE"] = "M-AK-74",
    ["WEAPON_ADVANCEDRIFLE"] = "MTAR",
    ["AMMO_ADVANCEDRIFLE"] = "M-MTAR",
    ["WEAPON_ASSAULTRIFLE_MK2"] = "AK-47",
    ["AMMO_ASSAULTRIFLE_MK2"] = "M-AK-47",
    ["WEAPON_SPECIALCARBINE_MK2"] = "G3",
    ["AMMO_SPECIALCARBINE_MK2"] = "M-G3",
    ["WEAPON_DOUBLEACTION"] = "DoubleAction",
    ["AMMO_DOUBLEACTION"] = "M-DoubleAction",
    ["WEAPON_CARBINERIFLE"] = "M4",
    ["AMMO_CARBINERIFLE"] = "M-M4",
    ["WEAPON_CARBINERIFLE_MK2"] = "M4A1",
    ["AMMO_CARBINERIFLE_MK2"] = "M-M4A1",
    ["WEAPON_SPECIALCARBINE"] = "Parafal",
    ["AMMO_SPECIALCARBINE"] = "M-Parafal",
    
    -- OUTROS
    ["WEAPON_STUNGUN"] = "Tazer",
    ["WEAPON_PETROLCAN"] = "Galão de Gasolina",
    ["AMMO_PETROLCAN"] = "Gasolina",
}

-- ========================================
-- CATEGORIAS DE ITENS
-- ========================================
Config.ItemCategories = {
    {
        name = "Comidas",
        icon = "fa-burger",
        items = {
            "hamburguer", "pizza", "batata_frita", "sanduiche", "salada",
            "chocolate", "biscoito", "macarrao", "sushi", "bolo"
        }
    },
    {
        name = "Bebidas",
        icon = "fa-wine-glass",
        items = {
            "leite", "cha_gengibre", "suco_uva", "vitamina", "isotonico",
            "agua", "cafe", "suco_laranja", "refrigerante", "cha_verde",
            "energetico", "vodka", "cerveja", "corote", "pinga", "whisky", "absinto", "skolb"
        }
    },
    {
        name = "Utilidades",
        icon = "fa-toolbox",
        items = {
            "roupas", "dinheiro", "mochila", "algemas", "alianca", "radio",
            "celular", "pneus", "repairkit2", "attachs", "cordas", "portearma",
            "bisturi", "colete"
        }
    },
    {
        name = "Pesca",
        icon = "fa-fish",
        items = {
            "isca", "dourado", "corvina", "salmao"
        }
    },
    {
        name = "Remédios",
        icon = "fa-pills",
        items = {
            "amoxilina", "cataflan", "cicatricure", "clozapina", "dipirona",
            "paracetamol", "rivotril", "riopan", "luftal", "coumadin",
            "dorflex", "anticoncepcional", "camisinha", "fluoxetina", "bandagem"
        }
    },
    {
        name = "Ilegais",
        icon = "fa-mask",
        items = {
            "keycard", "cartaovirgem", "pendrive", "c4", "contador", "linha",
            "capsulas", "polvora", "tecido", "pecadearma", "gatilho",
            "placa-metal", "molas", "dinheirosujo", "capuz", "lockpick",
            "papel", "ticketcorrida", "relogioroubado", "colarroubado",
            "anelroubado", "brincoroubado", "pulseiraroubada"
        }
    },
    {
        name = "Drogas",
        icon = "fa-cannabis",
        items = {
            "adubo", "maconha", "cocaina", "lsd", "acidoc", "componenteq"
        }
    },
    {
        name = "Pistolas",
        icon = "fa-gun",
        items = {
            "WEAPON_SNSPISTOL_MK2", "AMMO_SNSPISTOL_MK2", "WEAPON_PISTOL_MK2", "AMMO_PISTOL_MK2",
            "WEAPON_GUSENBERG", "AMMO_GUSENBERG", "WEAPON_PISTOL50", "AMMO_PISTOL50",
            "WEAPON_COMBATPISTOL", "AMMO_COMBATPISTOL", "WEAPON_COMBATPDW", "AMMO_COMBATPDW"
        }
    },
    {
        name = "Submetralhadoras",
        icon = "fa-gun",
        items = {
            "WEAPON_MACHINEPISTOL", "AMMO_MACHINEPISTOL", "WEAPON_SMG_MK2", "AMMO_SMG_MK2",
            "WEAPON_SMG", "AMMO_SMG", "WEAPON_MICROSMG", "AMMO_MICROSMG",
            "WEAPON_ASSAULTSMG", "AMMO_ASSAULTSMG"
        }
    },
    {
        name = "Fuzis",
        icon = "fa-gun",
        items = {
            "WEAPON_ASSAULTRIFLE", "AMMO_ASSAULTRIFLE", "WEAPON_ADVANCEDRIFLE", "AMMO_ADVANCEDRIFLE",
            "WEAPON_ASSAULTRIFLE_MK2", "AMMO_ASSAULTRIFLE_MK2", "WEAPON_SPECIALCARBINE_MK2", "AMMO_SPECIALCARBINE_MK2",
            "WEAPON_CARBINERIFLE", "AMMO_CARBINERIFLE", "WEAPON_CARBINERIFLE_MK2", "AMMO_CARBINERIFLE_MK2",
            "WEAPON_SPECIALCARBINE", "AMMO_SPECIALCARBINE"
        }
    },
    {
        name = "Shotguns",
        icon = "fa-gun",
        items = {
            "WEAPON_SAWNOFFSHOTGUN", "AMMO_SAWNOFFSHOTGUN", "WEAPON_PUMPSHOTGUN_MK2", "AMMO_PUMPSHOTGUN_MK2"
        }
    },
    {
        name = "Armas Brancas",
        icon = "fa-khanda",
        items = {
            "WEAPON_HATCHET", "WEAPON_KNIFE", "WEAPON_DAGGER", "WEAPON_KNUCKLE",
            "WEAPON_MACHETE", "WEAPON_SWITCHBLADE", "WEAPON_WRENCH", "WEAPON_HAMMER",
            "WEAPON_GOLFCLUB", "WEAPON_CROWBAR", "WEAPON_NIGHTSTICK", "WEAPON_FLASHLIGHT",
            "WEAPON_BAT", "WEAPON_BOTTLE", "WEAPON_BATTLEAXE", "WEAPON_POOLCUE"
        }
    },
    {
        name = "Outros",
        icon = "fa-boxes-stacked",
        items = {
            "GADGET_PARACHUTE", "WEAPON_FLAREGUN", "AMMO_FLAREGUN", "WEAPON_STUNGUN",
            "WEAPON_PETROLCAN", "AMMO_PETROLCAN"
        }
    }
}

-- ========================================
-- SHOWROOM DE VEÍCULOS
-- ========================================
Config.Showroom = {
-- 🔥 SUPER / ESPORTIVOS
{ label = "Adder", model = "adder", category = "Super" },
{ label = "T20", model = "t20", category = "Super" },
{ label = "Zentorno", model = "zentorno", category = "Super" },
{ label = "Osiris", model = "osiris", category = "Super" },
{ label = "Turismo R", model = "turismor", category = "Super" },
{ label = "Entity XF", model = "entityxf", category = "Super" },
{ label = "Entity XXR", model = "entityxxr", category = "Super" },
{ label = "FMJ", model = "fmj", category = "Super" },
{ label = "Reaper", model = "reaper", category = "Super" },
{ label = "Itali GTB", model = "italigtb", category = "Super" },
{ label = "Visione", model = "visione", category = "Super" },
{ label = "Nero", model = "nero", category = "Super" },
{ label = "Tempesta", model = "tempesta", category = "Super" },
{ label = "Thrax", model = "thrax", category = "Super" },
{ label = "Emerus", model = "emerus", category = "Super" },
{ label = "Krieger", model = "krieger", category = "Super" },
{ label = "Sultan RS", model = "sultanrs", category = "Esportivos" },
{ label = "Elegy RH8", model = "elegy2", category = "Esportivos" },
{ label = "Comet SR", model = "cometsr", category = "Esportivos" },
{ label = "Banshee 900R", model = "banshee2", category = "Esportivos" },

-- 🚗 SEDÃ / COUPÉ
{ label = "Schafter", model = "schafter2", category = "Sedã" },
{ label = "Fugitive", model = "fugitive", category = "Sedã" },
{ label = "Tailgater", model = "tailgater", category = "Sedã" },
{ label = "Oracle XS", model = "oracle2", category = "Sedã" },
{ label = "Intruder", model = "intruder", category = "Sedã" },
{ label = "Washington", model = "washington", category = "Sedã" },
{ label = "Cognoscenti", model = "cognoscenti", category = "Sedã" },
{ label = "Jackal", model = "jackal", category = "Coupé" },
{ label = "Zion", model = "zion", category = "Coupé" },
{ label = "Felon GT", model = "felon2", category = "Coupé" },

-- 🚙 SUV
{ label = "Baller", model = "baller", category = "SUV" },
{ label = "Baller 2", model = "baller2", category = "SUV" },
{ label = "Granger", model = "granger", category = "SUV" },
{ label = "XLS", model = "xls", category = "SUV" },
{ label = "Toros", model = "toros", category = "SUV" },
{ label = "Dubsta", model = "dubsta", category = "SUV" },
{ label = "Landstalker", model = "landstalker", category = "SUV" },

-- 💪 MUSCLE
{ label = "Dominator", model = "dominator", category = "Muscle" },
{ label = "Gauntlet", model = "gauntlet", category = "Muscle" },
{ label = "Buffalo", model = "buffalo", category = "Muscle" },
{ label = "Blade", model = "blade", category = "Muscle" },
{ label = "Ruiner", model = "ruiner", category = "Muscle" },
{ label = "Dukes", model = "dukes", category = "Muscle" },
{ label = "Chino", model = "chino", category = "Muscle" },

-- 🏍️ MOTOS
{ label = "Akuma", model = "akuma", category = "Motos" },
{ label = "Bati 801", model = "bati", category = "Motos" },
{ label = "Bagger", model = "bagger", category = "Motos" },
{ label = "Sanchez", model = "sanchez", category = "Motos" },
{ label = "Nemesis", model = "nemesis", category = "Motos" },
{ label = "Double T", model = "double", category = "Motos" },
{ label = "Vader", model = "vader", category = "Motos" },
{ label = "PCJ-600", model = "pcj", category = "Motos" },
{ label = "Manchez", model = "manchez", category = "Motos" },

-- 🛻 OFF-ROAD / UTILITÁRIOS
{ label = "Bifta", model = "bifta", category = "Off-road" },
{ label = "Kamacho", model = "kamacho", category = "Off-road" },
{ label = "Dubsta 6x6", model = "dubsta3", category = "Off-road" },
{ label = "Sandking", model = "sandking", category = "Off-road" },
{ label = "Rebel", model = "rebel2", category = "Off-road" },
{ label = "Trophy Truck", model = "trophytruck", category = "Off-road" },
{ label = "Bugatti Divo", model = "divo", category = "Super" },
{ label = "Itali RSX", model = "italirsx", category = "Super" },
{ label = "Tyrant", model = "tyrant", category = "Super" },
{ label = "XA-21", model = "xa21", category = "Super" },
{ label = "Cyclone", model = "cyclone", category = "Super" },
{ label = "S80RR", model = "s80rr", category = "Super" },
{ label = "Zorrusso", model = "zorrusso", category = "Super" },
{ label = "Autarch", model = "autarch", category = "Super" },
{ label = "Deveste Eight", model = "deveste", category = "Super" },
{ label = "Tezeract", model = "tezeract", category = "Super" },
{ label = "Ignus", model = "ignus", category = "Super" },
{ label = "Virtue", model = "virtue", category = "Super" },

-- 🏎️ ESPORTIVOS PREMIUM
{ label = "Calico GTF", model = "calico", category = "Esportivos" },
{ label = "Jester RR", model = "jester4", category = "Esportivos" },
{ label = "ZR350", model = "zr350", category = "Esportivos" },
{ label = "Euros", model = "euros", category = "Esportivos" },
{ label = "Remus", model = "remus", category = "Esportivos" },
{ label = "Growler", model = "growler", category = "Esportivos" },
{ label = "Comet S2", model = "comet6", category = "Esportivos" },
{ label = "Comet S2 Cabrio", model = "comet7", category = "Esportivos" },
{ label = "Neo", model = "neo", category = "Esportivos" },
{ label = "Paragon R", model = "paragon", category = "Esportivos" },
{ label = "Schlagen GT", model = "schlagen", category = "Esportivos" },
{ label = "Issi Sport", model = "issi7", category = "Esportivos" },

-- 💎 LUXO / EXECUTIVOS
{ label = "Stafford", model = "stafford", category = "Luxo" },
{ label = "Stretch", model = "stretch", category = "Luxo" },
{ label = "Windsor Drop", model = "windsor2", category = "Luxo" },
{ label = "Super Diamond", model = "superd", category = "Luxo" },
{ label = "Schafter V12", model = "schafter3", category = "Luxo" },
{ label = "Cognoscenti 55", model = "cog55", category = "Luxo" },

-- 💪 MUSCLE MODERNOS
{ label = "Dominator GTX", model = "dominator3", category = "Muscle" },
{ label = "Gauntlet Hellfire", model = "gauntlet4", category = "Muscle" },
{ label = "Tulip", model = "tulip", category = "Muscle" },
{ label = "Vamos", model = "vamos", category = "Muscle" },
{ label = "Ellie", model = "ellie", category = "Muscle" },
{ label = "Deviant", model = "deviant", category = "Muscle" },

-- 🚙 SUV / OFF-ROAD PREMIUM
{ label = "Novak", model = "novak", category = "SUV" },
{ label = "Rebla GTS", model = "rebla", category = "SUV" },
{ label = "Patriot Stretch", model = "patriots", category = "SUV" },
{ label = "Everon", model = "everon", category = "Off-road" },
{ label = "Caracara 4x4", model = "caracara2", category = "Off-road" },
{ label = "Guardian", model = "guardian", category = "Off-road" },
{ label = "Riata", model = "riata", category = "Off-road" },

-- 🏍️ MOTOS PREMIUM
{ label = "Shitzu Hakuchou", model = "hakuchou", category = "Motos" },
{ label = "Hakuchou Drag", model = "hakuchou2", category = "Motos" },
{ label = "Shotaro", model = "shotaro", category = "Motos" },
{ label = "BF400", model = "bf400", category = "Motos" },
{ label = "Diabolus", model = "diabolus", category = "Motos" },
{ label = "Diabolus Custom", model = "diabolus2", category = "Motos" },
{ label = "FCR 1000", model = "fcr", category = "Motos" },
{ label = "FCR 1000 Custom", model = "fcr2", category = "Motos" },

-- 🚘 COUPÉS / DIFERENCIADOS
{ label = "Previon", model = "previon", category = "Coupé" },
{ label = "Kanjo SJ", model = "kanjosj", category = "Coupé" },
{ label = "Postlude", model = "postlude", category = "Coupé" },
{ label = "Sugoi", model = "sugoi", category = "Coupé" },

-- 🚐 PICKUPS / UTILITÁRIOS TOP
{ label = "Yosemite", model = "yosemite", category = "Utilitário" },
{ label = "Yosemite Drift", model = "yosemite3", category = "Utilitário" },
{ label = "Contender", model = "contender", category = "Utilitário" },
{ label = "Freecrawler", model = "freecrawler", category = "Utilitário" },
-- 🚐 VANS / PICKUPS
{ label = "Speedo", model = "speedo", category = "Vans" },
{ label = "Burrito", model = "burrito3", category = "Vans" },
{ label = "Rumpo", model = "rumpo", category = "Vans" },
{ label = "Bobcat XL", model = "bobcatxl", category = "Utilitário" },
{ label = "Sadler", model = "sadler", category = "Utilitário" },
{ label = "Vagner", model = "vagner", category = "Super" },
{ label = "SC1", model = "sc1", category = "Super" },
{ label = "ETR1", model = "etr1", category = "Super" },
{ label = "Pfister 811", model = "pfister811", category = "Super" },
{ label = "X80 Proto", model = "prototipo", category = "Super" },
{ label = "Bullet", model = "bullet", category = "Super" },
{ label = "Infernus", model = "infernus", category = "Super" },
{ label = "Cheetah", model = "cheetah", category = "Super" },
{ label = "Tigon", model = "tigon", category = "Super" },
{ label = "LM87", model = "lm87", category = "Super" },

-- 🏎️ ESPORTIVOS / JDM / STREET
{ label = "Kuruma", model = "kuruma", category = "Esportivos" },
{ label = "Kuruma RS", model = "kuruma2", category = "Esportivos" },
{ label = "Massacro", model = "massacro", category = "Esportivos" },
{ label = "Massacro Race", model = "massacro2", category = "Esportivos" },
{ label = "Rapid GT", model = "rapidgt", category = "Esportivos" },
{ label = "Rapid GT Cabrio", model = "rapidgt2", category = "Esportivos" },
{ label = "Surano", model = "surano", category = "Esportivos" },
{ label = "Feltzer", model = "feltzer2", category = "Esportivos" },
{ label = "Carbonizzare", model = "carbonizzare", category = "Esportivos" },
{ label = "Ruston", model = "ruston", category = "Esportivos" },
{ label = "NineF", model = "ninef", category = "Esportivos" },
{ label = "NineF Cabrio", model = "ninef2", category = "Esportivos" },

-- 💪 MUSCLE / RETRÔ
{ label = "Phoenix", model = "phoenix", category = "Muscle" },
{ label = "Picador", model = "picador", category = "Muscle" },
{ label = "Sabre Turbo", model = "sabregt", category = "Muscle" },
{ label = "Sabre Turbo Custom", model = "sabregt2", category = "Muscle" },
{ label = "Virgo", model = "virgo", category = "Muscle" },
{ label = "Virgo Classic", model = "virgo2", category = "Muscle" },
{ label = "Virgo Classic Custom", model = "virgo3", category = "Muscle" },
{ label = "Slamvan", model = "slamvan", category = "Muscle" },
{ label = "Slamvan Custom", model = "slamvan3", category = "Muscle" },

-- 🚙 SUV / CROSSOVER
{ label = "Rocoto", model = "rocoto", category = "SUV" },
{ label = "Radius", model = "radi", category = "SUV" },
{ label = "Seminole", model = "seminole", category = "SUV" },
{ label = "Seminole Frontier", model = "seminole2", category = "SUV" },
{ label = "Huntley S", model = "huntley", category = "SUV" },
{ label = "FQ2", model = "fq2", category = "SUV" },

-- 🛻 OFF-ROAD / TRILHA
{ label = "Mesa", model = "mesa", category = "Off-road" },
{ label = "Mesa Merryweather", model = "mesa3", category = "Off-road" },
{ label = "Dune Buggy", model = "dune", category = "Off-road" },
{ label = "Blazer", model = "blazer", category = "Off-road" },
{ label = "Blazer Sport", model = "blazer4", category = "Off-road" },
{ label = "Outlaw", model = "outlaw", category = "Off-road" },
{ label = "Vagrant", model = "vagrant", category = "Off-road" },

-- 🏍️ MOTOS (SEM REPETIR)
{ label = "Innovation", model = "innovation", category = "Motos" },
{ label = "Nightblade", model = "nightblade", category = "Motos" },
{ label = "Ruffian", model = "ruffian", category = "Motos" },
{ label = "Cliffhanger", model = "cliffhanger", category = "Motos" },
{ label = "Daemon", model = "daemon", category = "Motos" },
{ label = "Daemon Custom", model = "daemon2", category = "Motos" },
{ label = "Zombie Bobber", model = "zombiea", category = "Motos" },
{ label = "Zombie Chopper", model = "zombieb", category = "Motos" },

-- 🚘 COUPÉ / DIFERENTE
{ label = "Prairie", model = "prairie", category = "Coupé" },
{ label = "F620", model = "f620", category = "Coupé" },
{ label = "Exemplar", model = "exemplar", category = "Coupé" },

-- 🚐 VANS / DIFERENCIADOS
{ label = "Minivan", model = "minivan", category = "Vans" },
{ label = "Minivan Custom", model = "minivan2", category = "Vans" },
{ label = "Moonbeam", model = "moonbeam", category = "Vans" },
{ label = "Moonbeam Custom", model = "moonbeam2", category = "Vans" },
{ label = "Youga", model = "youga", category = "Vans" },
{ label = "Youga Classic", model = "youga2", category = "Vans" },

{ label = "Oppressor Mk II", model = "oppressor2", category = "Armados" },
{ label = "Oppressor", model = "oppressor", category = "Armados" },
{ label = "Scramjet", model = "scramjet", category = "Armados" },
{ label = "Vigilante", model = "vigilante", category = "Armados" },
{ label = "Deluxo", model = "deluxo", category = "Armados" },

-- 🚗 CARROS BLINDADOS / COM ARMAS
{ label = "Kuruma Blindado", model = "kuruma2", category = "Armados" },
{ label = "Duke O'Death", model = "dukes2", category = "Armados" },
{ label = "Nightshark", model = "nightshark", category = "Armados" },
{ label = "Insurgent", model = "insurgent", category = "Armados" },
{ label = "Insurgent Pick-Up", model = "insurgent2", category = "Armados" },
{ label = "Insurgent Pick-Up Custom", model = "insurgent3", category = "Armados" },
{ label = "Menacer", model = "menacer", category = "Armados" },

-- 🛻 MILITARES / PESADOS
{ label = "APC", model = "apc", category = "Armados" },
{ label = "Half-Track", model = "halftrack", category = "Armados" },
{ label = "TM-02 Khanjali", model = "khanjali", category = "Armados" },
{ label = "Rhino Tank", model = "rhino", category = "Armados" },
{ label = "Chernobog", model = "chernobog", category = "Armados" },

-- 🚁 AÉREOS ARMADOS
{ label = "Buzzard Attack", model = "buzzard", category = "Armados" },
{ label = "Savage", model = "savage", category = "Armados" },
{ label = "Hunter", model = "hunter", category = "Armados" },
{ label = "Akula", model = "akula", category = "Armados" },
{ label = "Annihilator Stealth", model = "annihilator2", category = "Armados" },

-- ✈️ AVIÕES ARMADOS
{ label = "Hydra", model = "hydra", category = "Armados" },
{ label = "Lazer", model = "lazer", category = "Armados" },
{ label = "Molotok", model = "molotok", category = "Armados" },
{ label = "Pyro", model = "pyro", category = "Armados" },
{ label = "Rogue", model = "rogue", category = "Armados" },
{ label = "B-11 Strikeforce", model = "strikeforce", category = "Armados" },

-- 🚤 BARCOS ARMADOS
{ label = "Dinghy Weaponized", model = "dinghy5", category = "Armados" },
{ label = "Patrol Boat", model = "patrolboat", category = "Armados" },

-- 🧪 EXPERIMENTAIS / FUTURISTAS
{ label = "RC Bandito", model = "rcbandito", category = "Armados" },
{ label = "Weaponized Tampa", model = "tampa3", category = "Armados" },
{ label = "Technical", model = "technical", category = "Armados" },
{ label = "Technical Custom", model = "technical3", category = "Armados" },
}



-- ========================================
-- CONFIGURAÇÕES ADICIONAIS
-- ========================================
Config.AutoRefreshInterval = 3000
Config.EnableLogs = true
Config.DiscordWebhook = ""

function Config.SendLog(message)
    if Config.EnableLogs then
        print("[ADMIN LOG] " .. message)
    end
    
    if Config.DiscordWebhook and Config.DiscordWebhook ~= "" then
        PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode({
            content = message
        }), { ['Content-Type'] = 'application/json' })
    end
end