--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso bank: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Kronnos Bank System Premium'
version '2.0.0'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/script.js'
}

client_scripts {
    '@vrp/lib/utils.lua',
    'config.lua',
    'src/cl-bank.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'src/sv-bank.lua'
}

shared_scripts {
    'build/production.js'
}
