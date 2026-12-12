---shared_script "@ThnAC/native.lua"
----shared_script "@ThnAC/natives.lua"
--shared_script "@vrp/lib/lib.lua" --Para remover esta pendencia de todos scripts, execute no console o comando "uninstall"
fx_version 'bodacious'

game 'gta5'

name "PolySafeZone"
description "Versao avancada de SafeZone - Criacao de Areas personalizadas com PolyZone"
author "Edited by ThePox"

ui_page 'html/index.html'

dependencies {
    'PolyZone'
}

client_scripts {
	'@vrp/lib/utils.lua',
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/CircleZone.lua',
    '@PolyZone/ComboZone.lua',
    '@PolyZone/EntityZone.lua',
    'config.lua',
    'client/*.lua'
}

server_scripts {
	'@vrp/lib/utils.lua',
	'server/server.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/reset.css',
    'html/listener.js'
}              

shared_scripts {
    'client/utils/build_cache.js'
}
