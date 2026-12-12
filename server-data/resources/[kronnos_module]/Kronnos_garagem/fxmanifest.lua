--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_garagem: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Kronnos Garage Enterprise - State Locked System'
version '2.5.0'

-- ==========================================
-- DEFINIÇÃO DE FRONT-END (NUI)
-- ==========================================
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

-- ==========================================
-- VARIÁVEIS COMPARTILHADAS (SHARED)
-- ==========================================
shared_scripts {
    'cache/local_config.js',
    'config.lua'
}

-- ==========================================
-- LÓGICA DO CLIENTE (FRONT-END ENGINE)
-- ==========================================
client_scripts {
    '@vrp/lib/utils.lua',
    'client.lua'
}

-- ==========================================
-- LÓGICA DO SERVIDOR (BACKEND & DB)
-- ==========================================
server_scripts {
    '@vrp/lib/utils.lua',
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}
