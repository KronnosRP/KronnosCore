--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_Arsenal: fxmanifest.lua.

==========================================================
]]
fx_version "cerulean"
game "gta5"

author "Kronnos"
description "Arsenal Policial Premium - KronnosCore"
version "3.0.1"

dependencies {
    "vrp",
    "kronnos_guard"
}

ui_page "ui.html"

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
    "ui.html"
}
