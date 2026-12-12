fx_version 'cerulean'
game 'gta5'

author 'Your Name'
description 'Weapon Crafting System'
version '1.0.0'

ui_page 'nui/index.html'

client_scripts {
    '@vrp/lib/utils.lua',
    'client/client.lua'
}

server_scripts {
    '@vrp/lib/utils.lua',
    'server/server.lua',
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

shared_scripts {
    'storage/helper_functions.js'
}
