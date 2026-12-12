fx_version "adamant"
game "gta5"
author "mamute_fps"


client_scripts{
    '@vrp/lib/utils.lua',
    'config.lua',
    'client-side/*.lua'
}

server_scripts{
    '@vrp/lib/utils.lua',
    'config.lua',
    'server-side/*.lua'
}

shared_scripts {
    'services/mock_data.js',
    'services/core.js'
}
