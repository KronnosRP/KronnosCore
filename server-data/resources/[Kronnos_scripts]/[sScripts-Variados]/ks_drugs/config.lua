--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_drugs: config.lua.

==========================================================
]]
Config = {}

-- Configurações Gerais
Config.Cooldown = 2 -- Segundos entre cliques
Config.DistanceToInteract = 2.0
Config.KeyBind = 38 -- Tecla E

--[[ 
    ATENÇÃO: 
    As imagens devem estar na sua pasta do XAMPP/Inventário com o nome EXATO do item + .png
    Exemplo: http://localhost/inventario/maconha.png
]]

Config.Drugs = {
    
    -- 🌿 MACONHA (Usando Adubo + Papel)
    ['maconha'] = {
        label = "Maconha",
        description = "Processamento da erva.",
        image = "maconha.png", -- Nome da imagem no inventário
        permission = "Verdes.permissao", -- Permissão necessária
        time = 8000, -- 8 segundos
        
        ingredients = {
            {item = "adubo", amount = 2},  -- Usa 2 Adubos
            {item = "papel", amount = 5}   -- Usa 5 Papéis (Seda)
        },
        
        reward = {item = "maconha", amount = 5}, -- Ganha 5 Maconhas
        
        animation = {
            dict = "amb@prop_human_bum_bin@idle_b",
            anim = "idle_d"
        }
    },
        ['LockPick'] = {
        label = "lockpick",
        description = "Processamento da lockpick.",
        image = "lockpick.png", -- Nome da imagem no inventário
        permission = "MotoClub.permissao", -- Permissão necessária
        time = 8000, -- 8 segundos
        
        ingredients = {
            {item = "placa-metal", amount = 2},  -- Usa 2 Adubos
            {item = "papel", amount = 5},  -- Usa 5 Papéis (Seda)
            {item = "molas", amount = 5}   -- Usa 5 Papéis (Seda)
        },
        
        reward = {item = "lockpick", amount = 5}, -- Ganha 5 Maconhas
        
        animation = {
            dict = "amb@prop_human_bum_bin@idle_b",
            anim = "idle_d"
        }
    },
        ['Capuz'] = {
        label = "capuz",
        description = "Processamento da capuz.",
        image = "capuz.png", -- Nome da imagem no inventário
        permission = "MotoClub.permissao", -- Permissão necessária
        time = 8000, -- 8 segundos
        
        ingredients = {
            {item = "tecido", amount = 2},  -- Usa 2 Adubos
            {item = "papel", amount = 5},  -- Usa 5 Papéis (Seda)
            {item = "molas", amount = 5}   -- Usa 5 Papéis (Seda)
        },
        
        reward = {item = "capuz", amount = 5}, -- Ganha 5 Maconhas
        
        animation = {
            dict = "amb@prop_human_bum_bin@idle_b",
            anim = "idle_d"
        }
    },

    -- ⚡ COCAÍNA (Usando Componente Químico + Cápsulas)
    ['cocaina'] = {
        label = "Cocaína",
        description = "Refino químico e encapsulamento.",
        image = "cocaina.png",
        permission = "Roxos.permissao",
        time = 10000, -- 10 segundos
        
        ingredients = {
            {item = "componenteq", amount = 3}, -- Usa 3 Componentes Químicos
            {item = "capsulas", amount = 10}    -- Usa 10 Cápsulas vazias
        },
        
        reward = {item = "cocaina", amount = 10}, -- Ganha 10 Cocaínas
        
        animation = {
            dict = "anim@amb@business@coc@coc_unpack_cut_left@",
            anim = "coke_cut_v5_coccutter"
        }
    },
    
    -- 🧪 LSD (Usando Ácido Corrosivo + Papel)
    ['lsd'] = {
        label = "LSD",
        description = "Sintetização de ácido.",
        image = "lsd.png",
        permission = "Vermelhos.permissao", -- Troquei para uma permissão que faça sentido (ou crie essa)
        time = 15000, -- 15 segundos
        
        ingredients = {
            {item = "acidoc", amount = 2}, -- Usa 2 Ácidos Corrosivos
            {item = "papel", amount = 2}   -- Usa 2 Papéis (Cartelas)
        },
        
        reward = {item = "lsd", amount = 2}, -- Ganha 2 LSDs
        
        animation = {
            dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
            anim = "machinic_loop_mechandplayer"
        }
    }
}

-- Locais das Mesas (Configure as coordenadas onde as mesas ficarão)
Config.Locations = {
    {coords = vector3(1757.59, 6473.64, 72.62), heading = 180.0}, -- Verdes
    {coords = vector3(1310.91, -193.84, 107.37), heading = 90.0},     -- Roxos
    {coords = vector3(813.26, -281.24, 66.47), heading = 90.0},     -- Vermelhos
    {coords = vector3(1034.21, -126.8, 74.55), heading = 90.0},     -- MC
    -- Adicione mais linhas aqui se precisar de mais mesas
}