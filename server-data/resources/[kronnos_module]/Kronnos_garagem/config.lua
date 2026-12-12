--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_garagem: config.lua.

==========================================================
]]
Config = Config or {}

-- ==========================================
-- CONFIGURAÇÕES DE SEGURANÇA E SISTEMA
-- ==========================================
Config.Security = {
    MaxSpawnRadius = 15.0, -- Distância máxima (em metros) para o jogador conseguir interagir com a vaga
    AdminPermission = "staff.permissao", -- Permissão para usar o /criargaragem e deletar garagens
    SpawnTimeoutMs = 5000  -- Tempo de trava anti-duplicação
}

Config.Modules = {
    FuelSystem = true, -- Salva a gasolina exata do carro
    LockSystem = true, -- Ativa o sistema de travas nativo
    LockKeybind = "L"  -- Tecla para trancar/destrancar
}

-- ==========================================
-- SISTEMA FINANCEIRO (SEGURO E APREENSÃO)
-- ==========================================
-- Public garages imported from vrp_garages.
-- Service garages, houses, boats and bicycles are intentionally excluded.
Config.PublicGarages = {
    ["public_01"] = {
        name = "Garagem Publica - Centro",
        locations = {
            {
                blipCoords = { x = 55.43, y = -876.19, z = 30.66 },
                spawnCoords = {
                    { x = 50.66, y = -873.02, z = 30.45, h = 159.65 },
                    { x = 47.34, y = -871.81, z = 30.45, h = 159.65 },
                    { x = 44.17, y = -870.50, z = 30.45, h = 159.65 }
                }
            }
        }
    },
    ["public_02"] = {
        name = "Garagem Publica - Vinewood",
        locations = {
            {
                blipCoords = { x = 596.40, y = 90.65, z = 93.12 },
                spawnCoords = {
                    { x = 599.38, y = 98.16, z = 92.06, h = 249.86 },
                    { x = 600.74, y = 101.16, z = 92.06, h = 249.86 }
                }
            }
        }
    },
    ["public_03"] = {
        name = "Garagem Publica - Eclipse",
        locations = {
            {
                blipCoords = { x = -340.76, y = 265.97, z = 85.67 },
                spawnCoords = {
                    { x = -329.74, y = 274.20, z = 85.44, h = 93.80 },
                    { x = -329.88, y = 277.63, z = 85.43, h = 93.80 }
                }
            }
        }
    },
    ["public_04"] = {
        name = "Garagem Publica - Del Perro",
        locations = {
            {
                blipCoords = { x = -2030.01, y = -465.97, z = 11.60 },
                spawnCoords = {
                    { x = -2024.27, y = -471.93, z = 11.40, h = 140.0 },
                    { x = -2021.90, y = -474.17, z = 11.40, h = 140.0 }
                }
            }
        }
    },
    ["public_05"] = {
        name = "Garagem Publica - Vespucci",
        locations = {
            {
                blipCoords = { x = -1184.92, y = -1510.00, z = 4.64 },
                spawnCoords = {
                    { x = -1183.49, y = -1495.92, z = 4.37, h = 125.0 },
                    { x = -1186.70, y = -1490.54, z = 4.37, h = 125.0 }
                }
            }
        }
    },
    ["public_06"] = {
        name = "Garagem Publica - Strawberry",
        locations = {
            {
                blipCoords = { x = -73.44, y = -2004.99, z = 18.27 },
                spawnCoords = {
                    { x = -84.96, y = -2004.22, z = 18.01, h = 352.0 }
                }
            }
        }
    },
    ["public_07"] = {
        name = "Garagem Publica - Pillbox",
        locations = {
            {
                blipCoords = { x = 214.02, y = -808.44, z = 31.01 },
                spawnCoords = {
                    { x = 222.11, y = -804.16, z = 29.83, h = 247.0 },
                    { x = 224.14, y = -799.27, z = 29.83, h = 247.0 }
                }
            }
        }
    },
    ["public_08"] = {
        name = "Garagem Publica - Mission Row",
        locations = {
            {
                blipCoords = { x = -348.88, y = -874.02, z = 31.31 },
                spawnCoords = {
                    { x = -343.73, y = -875.45, z = 30.22, h = 168.42 },
                    { x = -340.11, y = -877.03, z = 30.22, h = 168.42 },
                    { x = -336.49, y = -877.69, z = 30.22, h = 168.42 }
                }
            }
        }
    },
    ["public_09"] = {
        name = "Garagem Publica - Alta",
        locations = {
            {
                blipCoords = { x = 67.74, y = 12.27, z = 69.21 },
                spawnCoords = {
                    { x = 64.17, y = 17.22, z = 68.37, h = 339.38 },
                    { x = 61.17, y = 18.40, z = 68.42, h = 339.38 }
                }
            }
        }
    },
    ["public_10"] = {
        name = "Garagem Publica - Hawick",
        locations = {
            {
                blipCoords = { x = 361.90, y = 297.81, z = 103.88 },
                spawnCoords = {
                    { x = 361.08, y = 293.50, z = 102.65, h = 249.67 },
                    { x = 360.02, y = 289.80, z = 102.64, h = 249.67 },
                    { x = 358.35, y = 286.42, z = 102.62, h = 249.67 }
                }
            }
        }
    },
    ["public_11"] = {
        name = "Garagem Publica - Paleto Oeste",
        locations = {
            {
                blipCoords = { x = -773.34, y = 5598.15, z = 33.60 },
                spawnCoords = {
                    { x = -772.82, y = 5578.48, z = 32.64, h = 89.01 },
                    { x = -773.07, y = 5575.31, z = 32.64, h = 89.01 }
                }
            }
        }
    },
    ["public_12"] = {
        name = "Garagem Publica - Vinewood Leste",
        locations = {
            {
                blipCoords = { x = 323.50, y = -203.07, z = 54.08 },
                spawnCoords = {
                    { x = 318.07, y = -203.28, z = 53.24, h = 249.14 },
                    { x = 316.71, y = -206.49, z = 53.24, h = 249.14 },
                    { x = 315.57, y = -209.74, z = 53.24, h = 249.14 }
                }
            }
        }
    },
    ["public_13"] = {
        name = "Garagem Publica - Harmony",
        locations = {
            {
                blipCoords = { x = 317.25, y = 2623.14, z = 44.46 },
                spawnCoords = {
                    { x = 334.52, y = 2623.09, z = 44.49, h = 20.0 }
                }
            }
        }
    },
    ["public_14"] = {
        name = "Garagem Publica - Mirror Park",
        locations = {
            {
                blipCoords = { x = 1035.95, y = -763.81, z = 58.0 },
                spawnCoords = {
                    { x = 1029.27, y = -763.78, z = 57.48, h = 56.43 }
                }
            }
        }
    },
    ["public_15"] = {
        name = "Garagem Publica - Paleto",
        locations = {
            {
                blipCoords = { x = -102.21, y = 6345.18, z = 31.57 },
                spawnCoords = {
                    { x = -98.29, y = 6341.76, z = 30.64, h = 224.27 },
                    { x = -95.52, y = 6344.59, z = 30.64, h = 224.27 },
                    { x = -92.98, y = 6347.16, z = 30.64, h = 224.27 },
                    { x = -85.39, y = 6338.94, z = 30.64, h = 44.80 }
                }
            }
        }
    },
    ["public_21"] = {
        name = "Garagem Publica - Terminal",
        locations = {
            {
                blipCoords = { x = 436.74, y = -629.97, z = 28.72 },
                spawnCoords = {
                    { x = 429.70, y = -632.30, z = 27.99, h = 116.75 },
                    { x = 429.75, y = -633.67, z = 27.99, h = 116.75 },
                    { x = 429.52, y = -635.04, z = 27.99, h = 116.75 }
                }
            }
        }
    }
}

Config.Fees = {
    Impound = 5000, -- Valor para retirar carro apreendido pela Polícia (State 2 no Banco de Dados)
    Insurance = 10000 -- Valor do Seguro para carro destruído/perdido na rua (State 0 no Banco de Dados)
}

-- ==========================================
-- CATEGORIAS E PERMISSÕES (ACCESS CONTROL)
-- ==========================================
Config.Types = {
    ["public"] = { 
        name = "Civil / Pública", 
        isExclusive = false -- Aceita qualquer carro pessoal
    },
    ["police"] = { 
        name = "Departamento Policial", 
        isExclusive = true, -- SE TRUE: Só aceita os carros da whitelist abaixo
        whitelist = { "police", "police2", "police3", "polmav", "fbi", "fbi2", "riot" } 
    },
    ["ems"] = { 
        name = "Centro Médico (EMS)", 
        isExclusive = true, 
        whitelist = { "WRsprinter22", "WRsw4" } 
    },
    ["mechanic"] = { 
        name = "Oficina Mecânica", 
        isExclusive = true, 
        whitelist = { "nd600lt3", "ndguincho", "ndmaverick2", "ndr1200mec" } 
    },
    ["vip"] = { 
        name = "Área VIP", 
        isExclusive = false -- Exclusividade de carros é falsa, pois a trava de VIP é feita por Permissão no painel admin
    },
    ["faction"] = { 
        name = "Facção / Ilegal", 
        isExclusive = false 
    },
    ["gcm"] = { name = "Garagem GCM", isExclusive = true, whitelist = { "dusterembu", "nc750xembu", "s10embu", "amarokgcm", "duster21gcm1", "trail19iope1", "xregcm" } },
    ["tor"] = { name = "Garagem TOR", isExclusive = true, whitelist = { "dusterpmesp", "trail21TOR" } },
    ["pmsp"] = { name = "Garagem PMSP", isExclusive = true, whitelist = { "dusterpmesp", "corollacross", "lander", "onibuspolicia", "palio17pm", "trail23pmsp", "trail2020ft" } },
    ["rota"] = { name = "Garagem ROTA", isExclusive = true, whitelist = {} },
    ["baep"] = { name = "Garagem BAEP", isExclusive = true, whitelist = { "f800pm", "sw42020baep3", "trail23engesig" } },
    ["civil"] = { name = "Garagem Civil", isExclusive = true, whitelist = { "dustercivil", "s10hccivil", "s10garrasp", "trail20pcesp1", "trail21dope2", "trail21ger1", "vtrail21" } },
    ["coe"] = { name = "Garagem COE", isExclusive = true, whitelist = { "l200coe", "trail20bpchq" } },
    ["prf"] = { name = "Garagem PRF", isExclusive = true, whitelist = { "as350prf", "WRr1200prf", "l200prf", "trail21federalg2", "prfcamaro19", "cruze21prf" } }
}

Config.PoliceGarages = {
    ["police_gcm"] = { 
        name = "Garagem GCM", 
        locations = {
            { -- Base 1 GCM
                blipCoords = {x = 267.48, y = -342.71, z = 45.2 }, 
                spawnCoords = { { x = 263.97, y = -339.99, z = 45.2, h = 254.94 } }
            },
            { -- Base 2 GCM (Exemplo)
                blipCoords = {x = 250.00, y = -300.00, z = 45.0 }, 
                spawnCoords = { 
                    { x = 255.00, y = -305.00, z = 45.0, h = 90.0 }, -- Vaga 1
                    { x = 255.00, y = -310.00, z = 45.0, h = 90.0 }  -- Vaga 2
                }
            }
        },
        sprite = 60, color = 38, type = "gcm", permission = "policia.permissao" 
    },
    ["police_tor"] = { 
        name = "Garagem TOR", 
        locations = { 
            { 
                blipCoords = { x = 1436.45, y = 3531.74, z = 40.47 }, 
                spawnCoords = { { x = 1436.37, y = 3522.77, z = 38.48, h = 161.57 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "tor", permission = "policia.permissao" 
    },
    -- ["police_pmsp"] = { 
    --     name = "Garagem PMSP", 
    --     locations = { 

    --          { 
    --             blipCoords = { x = 1025.86, y = -229.32, z = 71.38 }, 
    --             spawnCoords = { { x = 1023.06, y = -230.89, z = 71.42, h = 319.77 } } 
    --         } 
    --     }, 
    --     sprite = 60, color = 38, type = "pmsp", permission = "policia.permissao" 
    -- },
    ["police_rota"] = { 
        name = "Garagem ROTA", 
        locations = { 
            { 
                blipCoords = { x = 0.0, y = 0.0, z = 0.0 }, 
                spawnCoords = { { x = 0.0, y = 0.0, z = 0.0, h = 0.0 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "rota", permission = "policia.permissao" 
    },
    ["police_baep"] = { 
        name = "Garagem BAEP", 
        locations = { 
            { 
                blipCoords = { x = -1152.88, y = -1719.36, z = 4.47 }, 
                spawnCoords = { { x = -1157.17, y = -1706.75, z = 4.47, h = 0.0 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "baep", permission = "policia.permissao" 
    },
    ["police_civil"] = { 
        name = "Garagem Civil", 
        locations = { 
            { 
                blipCoords = { x = 1071.37, y = -167.42, z = 71.72 }, 
                spawnCoords = { { x = 1068.95, y = -167.35, z = 71.6, h = 154.92 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "civil", permission = "policia.permissao" 
    },
    ["police_coe"] = { 
        name = "Garagem COE", 
        locations = { 
            { 
                blipCoords = { x = 0.0, y = 0.0, z = 0.0 }, 
                spawnCoords = { { x = 0.0, y = 0.0, z = 0.0, h = 0.0 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "coe", permission = "policia.permissao" 
    },
    ["police_prf"] = { 
        name = "Garagem PRF", 
        locations = { 
            { 
                blipCoords = { x = 2625.51, y = 5298.88, z = 47.55 }, 
                spawnCoords = { { x = 2621.84, y = 5302.87, z = 47.41, h = 99.50 } } 
            } 
        }, 
        sprite = 60, color = 38, type = "prf", permission = "policia.permissao" 
    },
    ["ems_hospital"] = { 
        name = "Garagem Hospital", 
        locations = { 
            { 
                blipCoords = { x = -662.36, y = 333.68, z = 78.12 }, 
                spawnCoords = { { x = -657.92, y = 349.65, z = 78.12, h = 165.32 } } 
            } 
        }, 
        sprite = 61, color = 1, type = "ems", permission = "medico.permissao" 
    }
}
