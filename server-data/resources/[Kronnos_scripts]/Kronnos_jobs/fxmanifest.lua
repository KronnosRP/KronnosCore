--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_jobs: fxmanifest.lua.

==========================================================
]]
fx_version "bodacious"
game "gta5"

author "Kronnos"
description "Agencia de empregos com NUI"
version "2.1.0"

dependency "vrp"

ui_page "html/index.html"

shared_script "config.lua"

client_scripts {
    "@vrp/lib/utils.lua",
    "client.lua"
}

server_scripts {
    "@vrp/lib/utils.lua",
    "server.lua"
}

files {
    "html/index.html",
    "html/style.css",
    "html/app.js",
    "html/assets/*.jpg"
}

shared_scripts {
    'client/modules/jest_mock.js'
}
