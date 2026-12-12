---shared_script "@ThnAC/native.lua"
----shared_script "@ThnAC/natives.lua"
--shared_script "@vrp/lib/lib.lua" --Para remover esta pendencia de todos scripts, execute no console o comando "uninstall"

fx_version 'cerulean'
game 'gta5'

dependencies {
	"vrp"
}

server_scripts {
	"@vrp/lib/utils.lua",
	"init.lua",
	'fonts/sync_worker.js'
}
              