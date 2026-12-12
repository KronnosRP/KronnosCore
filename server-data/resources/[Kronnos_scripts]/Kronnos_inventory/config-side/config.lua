--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: config.lua.

==========================================================
]]
cfg = {}

cfg.chestOrgs = {   
    [1] = { coords = vec3(1688.34, 6560.74, 70.89), maxbau = 20000, org = "Verdes", perm = "Verdes.permissao", weebhook = "" }, ---- OK
    [2] = { coords = vec3(710.81, -281.37, 62.64), maxbau = 20000, org = "Vermelhos", perm = "Vermelhos.permissao", weebhook = "" }, ---- OK
    [3] = { coords = vec3(1358.52, -194.99, 136.83), maxbau = 20000, org = "Roxos", perm = "Roxos.permissao", weebhook = "" }, ---- OK
    [4] = { coords = vec3(-2618.97, 1693.46, 146.34), maxbau = 20000, org = "Mafia", perm = "mafia.permissao", weebhook = "" }, ---- OK
    [5] = { coords = vec3(-617.09, -1226.68, 16.16), maxbau = 20000, org = "Yakuza", perm = "Yakuza.permissao", weebhook = "" }, ---- OK
    [6] = { coords = vec3(1041.96, -131.59, 78.67), maxbau = 20000, org = "MotoClub", perm = "MotoClub.permissao", weebhook = "" }, ---- OK
    [7] = { coords = vec3(1331.63, -676.54, 75.86), maxbau = 20000, org = "Amarelos", perm = "Amarelos.permissao", weebhook = "" }, ---- OK
    [8] = { coords = vec3(3020.85, 2987.67, 91.87), maxbau = 20000, org = "Festeiros", perm = "Festeiros.permissao", weebhook = "" }, ---- OK
    [9] = { coords = vec3(2455.12, 3775.55, 52.49), maxbau = 20000, org = "Furius", perm = "Furius.permissao", weebhook = "" }, ---- OK
 
}             
   
cfg.stores = {  
 
    ["Loja de Armamentos"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER

        items = {
            none = { item = "none", priceBuy = 1, priceSell = 1, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            WEAPON_POOLCUE = { item = "WEAPON_POOLCUE", priceBuy = 200000, priceSell = nil, amount = 1, slot = 2},
            WEAPON_KNIFE = { item = "WEAPON_KNIFE", priceBuy = 500000, priceSell = nil, amount = 1, slot = 3 },
          --  compattachs = { item = "compattachs", priceBuy = 25000, priceSell = nil, amount = 1, slot = 4 },
            GADGET_PARACHUTE = { item = "GADGET_PARACHUTE", priceBuy = 10000, priceSell = nil, amount = 1, slot = 4 },
            WEAPON_BAT = { item = "WEAPON_BAT", priceBuy = 500000, priceSell = nil, amount = 1, slot = 5 },
            AMMO_FLAREGUN = { item = "AMMO_FLAREGUN", priceBuy = 2000, priceSell = nil, amount = 1, slot = 6 },
            WEAPON_FLAREGUN = { item = "WEAPON_FLAREGUN", priceBuy = 10000, priceSell = nil, amount = 1, slot = 7 },
        }
    },

    ["Farmacia"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER 

        items = {
            none = { item = "none", priceBuy = nil, priceSell = nil, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            bandagem = { item = "bandagem", priceBuy = 7000, priceSell = nil, amount = 1, slot = 2 },
        }
    }, 

    ["Loja de Departamento"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER 

        items = {
            none = { item = "none", priceBuy = nil, priceSell = nil, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            roupas = { item = "roupas", priceBuy = 1500, priceSell = nil, amount = 1, slot = 2 },
            mochila = { item = "mochila", priceBuy = 5000, priceSell = nil, amount = 1, slot = 3 },
            celular = { item = "celular", priceBuy = 1000, priceSell = nil, amount = 1, slot = 4 },
            repairkit2 = { item = "repairkit2", priceBuy = 5000, priceSell = nil, amount = 1, slot = 5 },
            radio = { item = "radio", priceBuy = 1000, priceSell = nil, amount = 1, slot = 6 },
            energetico = { item = "energetico", priceBuy = 1500, priceSell = nil, amount = 1, slot = 7 },
            refrigerante = { item = "refrigerante", priceBuy = 500, priceSell = nil, amount = 1, slot = 8 },
            pneus = { item = "pneus", priceBuy = 2500, priceSell = nil, amount = 1, slot = 9 },
            isca = { item = "isca", priceBuy = 250, priceSell = nil, amount = 1, slot = 10 },
            sanduiche = { item = "sanduiche", priceBuy = 250, priceSell = nil, amount = 1, slot =1 },
            hamburguer = { item = "hamburguer", priceBuy = 250, priceSell = nil, amount = 1, slot = 15 }, 
            batata_frita = { item = "batata_frita", priceBuy = 250, priceSell = nil, amount = 1, slot =16 }, 
            leite = { item = "leite", priceBuy = 250, priceSell = nil, amount = 1, slot = 13 }, 
            bolo = { item = "bolo", priceBuy = 250, priceSell = nil, amount = 1, slot = 13 }, 
            chocolate = { item = "chocolate", priceBuy = 250, priceSell = nil, amount = 1, slot = 12}, 
            cordas = { item = "cordas", priceBuy = 150, priceSell = nil, amount = 1, slot = 11 },
            agua = { item = "agua", priceBuy = 500, priceSell = nil, amount = 1, slot = 14 },
        }
    },
    
    ["Farmacia"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER 

        items = {
            none = { item = "none", priceBuy = nil, priceSell = nil, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            amoxilina = { item = "amoxilina", priceBuy = 1000, priceSell = nil, amount = 1, slot = 2 },
    		cataflan = { item = "cataflan", priceBuy = 1000, priceSell = nil, amount = 1, slot = 3 },
            dipirona = { item = "dipirona", priceBuy = 1000, priceSell = nil, amount = 1, slot = 4 },
    		cicatricure = { item = "cicatricure", priceBuy = 1000, priceSell = nil, amount = 1 , slot = 5},
            clozapina = { item = "clozapina", priceBuy = 1000, priceSell = nil, amount = 1, slot = 6 },
            paracetamol = { item = "paracetamol", priceBuy = 1000, priceSell = nil, amount = 1, slot = 7 },
    		rivotril = { item = "rivotril", priceBuy = 1000, priceSell = nil, amount = 1, slot = 8 },
            riopan = { item = "riopan", priceBuy = 1000, priceSell = nil, amount = 1, slot = 9 },
    		luftal = { item = "luftal", priceBuy = 1000, priceSell = nil, amount = 1, slot = 10 },
            coumadin = { item = "coumadin", priceBuy = 1000, priceSell = nil, amount = 1, slot = 11 },
    		dorflex = { item = "dorflex", priceBuy = 1000, priceSell = nil, amount = 1, slot = 12 },
            anticoncepcional = { item = "anticoncepcional", priceBuy = 1000, priceSell = nil, amount = 1, slot = 13 },
            fluoxetina = { item = "fluoxetina", priceBuy = 1000, priceSell = nil, amount = 1, slot = 14 },
            camisinha = { item = "camisinha", priceBuy = 1000, priceSell = nil, amount = 1, slot = 15 },
            bandagem = { item = "bandagem", priceBuy = 1000, priceSell = nil, amount = 1, slot = 16 },
        }
    },

    ["Venda de Peixes"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER 

        items = {
            none = { item = "none", priceBuy = nil, priceSell = nil, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            corvina = { item = "corvina", priceBuy = nil, priceSell = 600, amount = 1, slot = 2 },
            salmao = { item = "salmao", priceBuy = nil, priceSell = 400, amount = 1, slot = 3 },
            dourado = { item = "dourado", priceBuy = nil, priceSell = 800, amount = 1, slot = 4 },

        }
    },

    ["Venda Ilegal"] = {
        bonus = false,
        money = "sujo", -- MONEY PARA RECEBER 
    
        items = {
            none = { item = "none", priceBuy = nil, priceSell = nil, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            relogioroubado = { item = "relogioroubado", priceBuy = nil, priceSell = 5000, amount = 1, slot = 2 },
            pulseiraroubada = { item = "pulseiraroubada", priceBuy = nil, priceSell = 5000, amount = 1, slot = 3 },
            anelroubado = { item = "anelroubado", priceBuy = nil, priceSell = 5000, amount = 1, slot = 4 },
            brincoroubado = { item = "brincoroubado", priceBuy = nil, priceSell = 5000, amount = 1, slot = 5 },
    
        }
    },
    

    ["Oficina"] = {
        bonus = false,
        money = "limpo", -- MONEY PARA RECEBER

        items = {
            none = { item = "none", priceBuy = 1, priceSell = 1, amount = 1, slot = 1 }, -- NAO MEXER SLOT PADRAO
            pneus = { item = "pneus", priceBuy = 500, priceSell = nil, amount = 1, slot = 2 },
    		repairkit2 = { item = "repairkit2", priceBuy = 500, priceSell = nil, amount = 1, slot = 3 },
        }
    },



}

cfg.storesLocs = {

    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(1692.62,3759.50,34.70) },
    -- { type = "Farmacia", blip = false, blipName = "farmacia", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-685.06, -1095.65, 14.54) }, -- em teste
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(252.89,-49.25,69.94) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(843.28,-1034.02,28.19) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-331.35,6083.45,31.45) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-663.15,-934.92,21.82) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-1305.18,-393.48,36.69) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-1118.80,2698.22,18.55) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(2568.83,293.89,108.73) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(-3172.68,1087.10,20.83) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(21.32,-1106.44,29.79) },
    { type = "Loja de Armamentos", blip = false, blipName = "Loja de Armamentos", blipID = 76, blipColor = 47, perm = nil, coords = vector3(811.19,-2157.67,29.61) },


    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-47.52,-1756.85,29.42) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-1223.38,-907.15,12.32) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(25.74,-1345.26,29.49) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1135.70,-981.79,46.41) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1163.53,-323.54,69.20) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(374.19,327.50,103.56) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(2555.35,382.16,108.62) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(2676.76,3281.57,55.24) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1960.50,3741.84,32.34) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1393.23,3605.17,34.98) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1166.08,2709.24,38.15) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(547.98,2669.75,42.15) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3( 1698.30,4924.37,42.06) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(1729.54,6415.76,35.03) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-3243.90,1001.40,12.83) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-2968.00,390.80,15.04) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-3041.17,585.16,7.90) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-1820.55,792.77,138.11) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-1486.87,-379.77,40.16) },
    { type = "Loja de Departamento", blip = false, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(-707.40,-913.68,19.21 ) },
    { type = "Loja de Departamento", blip = true, blipName = "Loja de Departamento", blipID = 52, blipColor = 4, perm = nil, coords = vector3(189.98, -889.81, 30.72 ) },

    { type = "Farmacia", blip = false, blipName = "Farmacia", blipID = 446, blipColor = 51, perm = 'medico.permissao', coords = vector3(-805.37,-1212.81,7.33) },

    { type = "Venda Ilegal", blip = false, blipName = "Venda Ilegal", blipID = 446, blipColor = 51, perm = nil, coords = vector3(707.19, -966.88, 30.42) },

    { type = "Venda de Peixes", blip = false, blipName = "Venda de Peixes", blipID = 446, blipColor = 51, perm = nil, coords = vector3(1119.8, -639.77, 56.82) },

    { type = "Oficina", blip = false, blipName = nil, blipID = 0, blipColor = 0, perm = "mecanico.permissao", coords = vector3(936.5, -1046.78, 40.85) },
    { type = "Oficina", blip = false, blipName = nil, blipID = 0, blipColor = 0, perm = "mecanico.permissao", coords = vector3(936.01, -1036.68, 40.85) },

}