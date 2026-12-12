--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_Arsenal: config.lua.

==========================================================
]]
ArmoryConfig = {}

-- Webhook para logs de retirada e devolução de arsenal
ArmoryConfig.Webhook = "COLOQUE_SEU_WEBHOOK_AQUI"

-- Configuração do Blip no Mapa
ArmoryConfig.Blip = {
    Enabled = true,
    Sprite = 175, -- Ícone de armas
    Color = 38,   -- Azul polícia
    Scale = 0.8,
    Name = "Arsenal Policial"
}

ArmoryConfig.Locations = {
    vector3(452.28, -980.05, 30.69),
    vector3(1848.54, 3690.12, 34.27),
    vector3(-1192.04, -1729.47, 4.59), -- BAEP
    vector3(285.24, -326.13, 45.28), -- GCM
    vector3(1076.41, -191.47, 71.72), -- Civil
    vector3(1155.17, 749.79, 154.37), -- PMSSP
    vector3(2605.62, 5342.99, 47.61) -- PRF
}

ArmoryConfig.Distance = 2.5
ArmoryConfig.CooldownSeconds = 15

ArmoryConfig.Loadouts = {
    {
        name = "Patrulhamento Base",
        permission = "policia.permissao",
        description = "Kit padrão para patrulhamento ostensivo diário.",
        armor = 50,
        weapons = {
            { spawn = "WEAPON_NIGHTSTICK", label = "Cassetete", ammo = 0 },
            { spawn = "WEAPON_STUNGUN", label = "Taser X26P", ammo = 0 },
            { spawn = "WEAPON_COMBATPISTOL", label = "Pistola de Combate", ammo = 90, attachments = {"Lanterna"} },
            { spawn = "WEAPON_FLASHLIGHT", label = "Lanterna Tática", ammo = 0 }
        }
    },
    {
        name = "Operacional",
        description = "Armamento letal médio para ocorrências de médio risco.",
        armor = 100,
        permissions = {
            "soldadopm.permissao", "cabopm.permissao", "sargentopm.permissao",
            "tenentepm.permissao", "capitaopm.permissao", "coronelpm.permissao",
            "comandantegeralpm.permissao"
        },
        weapons = {
            { spawn = "WEAPON_NIGHTSTICK", label = "Cassetete", ammo = 0 },
            { spawn = "WEAPON_STUNGUN", label = "Taser X26P", ammo = 0 },
            { spawn = "WEAPON_COMBATPISTOL", label = "Pistola de Combate", ammo = 120, attachments = {"Lanterna"} },
            { spawn = "WEAPON_CARBINERIFLE", label = "Carabina M4A1", ammo = 180, attachments = {"Lanterna", "Mira Macro"} }
        }
    },
    {
        name = "Grupamento Tático",
        description = "Armamento pesado de invasão. Acesso restrito.",
        armor = 100,
        permissions = {
            "recrutatatica.permissao", "soldadotatica.permissao", "cabotatica.permissao",
            "sargentotatica.permissao", "tenentetatical.permissao", "capitaotatica.permissao",
            "recrutarota.permissao", "soldadorota.permissao", "caborota.permissao"
        },
        weapons = {
            { spawn = "WEAPON_STUNGUN", label = "Taser X26P", ammo = 0 },
            { spawn = "WEAPON_COMBATPISTOL", label = "Pistola de Combate", ammo = 150, attachments = {"Lanterna"} },
            { spawn = "WEAPON_CARBINERIFLE_MK2", label = "Carabina MK2", ammo = 240, attachments = {"Lanterna", "Mira MK2", "Grip"} },
            { spawn = "WEAPON_PUMPSHOTGUN_MK2", label = "Escopeta MK2", ammo = 40, attachments = {"Mira", "Lanterna"} },
            { spawn = "WEAPON_SMOKEGRENADE", label = "Granada de Fumaça", ammo = 3 }
        }
    }
}
