--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_hud: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

description 'Premium Modern VRPex HUD'
version '3.2.0'
author 'Kronnos Solutions'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/imagens/*.png',
    'html/fontes/*.TTF'
}

client_scripts {
    '@vrp/lib/utils.lua',
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'server.lua'
}
