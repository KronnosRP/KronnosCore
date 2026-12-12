--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Kronnos Tuning - premium vehicle tuning integrated with Kronnos_garagem'
version '1.0.0'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/script.js'
}

shared_scripts {
    'config.lua',
    'shared/utils.lua'
}

client_scripts {
    '@vrp/lib/utils.lua',
    'client/client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'server/server.lua'
}

dependencies {
    'vrp'
}
