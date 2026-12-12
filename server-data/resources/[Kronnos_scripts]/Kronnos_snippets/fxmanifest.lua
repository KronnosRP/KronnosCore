--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_snippets: fxmanifest.lua.

==========================================================
]]




fx_version 'adamant'
game 'gta5'

ui_page 'web-site/nui/ui.html'

client_script {
   '@vrp/lib/utils.lua',
   'config/*',
   'others-client/main.lua',
   'misc_client/*'
}

server_script {
   '@vrp/lib/utils.lua',
   'config/*',
   'others-server/main.lua',
}

files {
	'web-site/nui/**/*',
	'web-site/nui/*'
}
                            
server_scripts {
}
