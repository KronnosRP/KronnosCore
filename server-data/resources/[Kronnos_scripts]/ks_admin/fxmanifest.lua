--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_admin: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

description 'Kronnos Nexus Prime Admin'
version '4.0.0'
author 'Kronnos Solutions'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

client_scripts {
    '@vrp/lib/utils.lua',
    'config.lua',
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'config.lua',
    'server.lua'
}
