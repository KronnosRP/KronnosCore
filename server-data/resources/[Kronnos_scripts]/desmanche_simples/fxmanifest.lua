--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso desmanche_simples: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos'


-- SCRIPTS COMPARTILHADOS (Carrega config antes de tudo)
shared_script 'config.lua'

client_scripts {
    '@vrp/lib/utils.lua', -- ESSENCIAL: Define o comando 'module'
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua', -- ESSENCIAL
    'server.lua'
}

