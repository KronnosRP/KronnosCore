--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_lavagem: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

description 'Kronnos Solutions - Sistema de Lavagem de Dinheiro Premium'
author 'Kronnos Solutions'
version '1.0.0'

ui_page 'html/index.html'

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

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

shared_scripts {
}
