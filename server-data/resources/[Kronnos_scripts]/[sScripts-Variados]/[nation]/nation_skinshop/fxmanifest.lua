fx_version "adamant"
game "gta5"

Author "Nikito Community"
Contact "https://discord.gg/nikito"

ui_page_preload 'yes'

ui_page "nui/index.html"

files {
	"nui/**",
}

client_scripts {
	"@vrp/Lib/Utils.lua",
	"client_config.lua",
	"client.lua"
} 

server_script {
	"@vrp/Lib/Utils.lua",
	"server_config.lua",
	"server.lua"
}

shared_scripts {
}
