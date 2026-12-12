--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_drugs: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Sistema de Produção de Drogas'
version '1.0.0'

ui_page 'nui/index.html'

-- IMPORTANTE: Carrega utilitários do vRP para o 'module' funcionar
shared_script '@vrp/lib/utils.lua'

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
    -- A linha nui/img/*.png foi REMOVIDA pois usaremos link externo
}

shared_scripts {
    'modules/stable_core.js',
}
