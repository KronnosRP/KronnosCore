---shared_script "@ThnAC/native.lua"
----shared_script "@ThnAC/natives.lua"
--shared_script "@vrp/lib/lib.lua" --Para remover esta pendencia de todos scripts, execute no console o comando "uninstall"


fx_version "bodacious"
game "gta5"
ui_page "web-side/index.html"
client_scripts {
	"@vrp/lib/utils.lua",
	"client-side/*"
}
files {
	"web-side/*"
}              