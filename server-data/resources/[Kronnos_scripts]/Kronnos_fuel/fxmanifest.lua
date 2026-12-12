--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_fuel: fxmanifest.lua.

==========================================================
]]
fx_version "cerulean"
game "gta5"

author "Kronnos"
description "Sistema completo de combustivel para vRPex"
version "1.0.0"

ui_page "web/index.html"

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
    "web/index.html",
    "web/style.css",
    "web/script.js"
}

