--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_cameras: fxmanifest.lua.

==========================================================
]]

---------------------------------------------
--Desenvolvedor Kronnos Discord: kronnossxyz
----------------------------------------------


fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'

version '1.0.0'

ui_page 'nui/index.html'

shared_scripts {
    '@vrp/lib/utils.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    -- VERIFIQUE QUAL VOCÊ USA NA SUA BASE:
    '@oxmysql/lib/MySQL.lua', 
    -- '@ghmattimysql/lib/MySQL.lua', -- Descomente essa e comente a de cima se usar Ghmatti
    'server/main.lua'
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}