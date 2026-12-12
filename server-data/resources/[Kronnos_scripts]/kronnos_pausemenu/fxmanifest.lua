--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_pausemenu: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Pause Menu Moderno para VRPEX'
version '1.0.0'

ui_page 'html/index.html'

-- CONFIGURAÇÃO DE SCRIPTS
shared_scripts {
    '@vrp/lib/utils.lua',
    'config.lua',
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'server.lua'
}

-- AQUI ESTAVA O ERRO DO MAPA: O arquivo map.jpg precisa estar listado aqui
files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/logo.png',
    'html/map.jpg' 
}
