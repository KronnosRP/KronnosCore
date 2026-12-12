--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso tabletpolicia: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'KRONNOS'
description 'Tablet Policial VRPEX 3.0'
version '3.0.0'

dependency 'vrp'
dependency 'oxmysql'

shared_script 'config.lua'

client_scripts {
    '@vrp/lib/utils.lua',
    'client/client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/img/*.png',
    'html/img/*.ttf'
}
