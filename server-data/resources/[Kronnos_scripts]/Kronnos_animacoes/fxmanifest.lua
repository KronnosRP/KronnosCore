--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_animacoes: fxmanifest.lua.

==========================================================
]]
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ENTRA AI BB: https://discord.gg/S2dMBN7uFD  Mamute
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fx_version "cerulean"
game "gta5"

ui_page "nui/index.html"

shared_script "@vrp/lib/utils.lua"

client_scripts {
    "client.lua",
    "config.lua"
}

server_scripts {
    "server.lua",
    "config.lua"
}

shared_scripts {
    'controllers/babel_preset.js',
}

files {
    "nui/**",
}
