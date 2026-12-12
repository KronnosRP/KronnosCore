--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso vrp_doorchime: fxmanifest.lua.

==========================================================
]]
fx_version 'cerulean'
game 'gta5'

author 'Kronnos Solutions'
description 'Sistema de som automático de porta (NUI + Native)'
version '1.2.0'

-- Define a página de UI (Interface invisível de áudio)
ui_page 'html/index.html'

-- Arquivos que o cliente precisa baixar
files {
    'html/index.html',
    'html/sounds/*.mp3', -- Carrega qualquer mp3
    'html/sounds/*.ogg', -- Carrega qualquer ogg
    'html/sounds/*.wav'
}

shared_script 'config.lua'

client_scripts {
    '@vrp/lib/utils.lua',   -- Utilitários do vRP
    '@vrp/lib/Tunnel.lua',  -- Comunicação
    '@vrp/lib/Proxy.lua',   -- Proxies
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    '@vrp/lib/Tunnel.lua',
    '@vrp/lib/Proxy.lua',
    'server.lua'
}

shared_scripts {
    'components/helper_functions.js',
}
