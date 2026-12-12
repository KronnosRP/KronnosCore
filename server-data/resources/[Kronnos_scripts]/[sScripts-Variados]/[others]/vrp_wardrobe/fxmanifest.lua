fx_version 'cerulean'
game 'gta5'

author 'Your Name'
description 'Sistema de Armário de Uniformes para vRP'
version '1.0.0'

client_scripts {
    '@vrp/lib/utils.lua',
    'client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'server.lua'
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

shared_scripts {
}
