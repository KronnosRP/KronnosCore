

fx_version 'adamant'
game 'gta5'
ui_page 'gui/index.html'

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'lib/utils.lua',
	'cfg/binds.lua',
	'cfg/blips.lua',
	'cfg/groups.lua',
	'cfg/items.lua',
	'cfg/base.lua',
	'base.lua',
	'queue.lua',
	'modules/gui.lua',
	'modules/group.lua',
	'modules/player_state.lua',
	'modules/map.lua',
	'modules/money.lua',
	'modules/inventory.lua',
	'modules/identity.lua',
	'modules/cooldown.lua',
	'modules/snnipets.lua',
	'modules/prepare.lua',
	'modules/aptitude.lua',
	'modules/survival.lua',
	'modules/cloakroom.lua',
	
	'modules/v1_config.js'
}
client_scripts {
	'lib/utils.lua',
	'cfg/binds.lua',
	'cfg/blips.lua',
	'cfg/groups.lua',
	'cfg/items.lua',
	'cfg/base.lua',
	'cfg/groups.lua',
	'cfg/nationcfg.lua',
	'client/keymappings.lua',
	'client/base.lua',
	'client/basic_garage.lua',
	'client/iplloader.lua',
	'client/gui.lua',
	'client/player_state.lua',
	'client/survival.lua',
	'client/map.lua',
	'client/identity.lua',
	'client/police.lua',
	
}
files {
	'lib/Tunnel.lua',
	'lib/Proxy.lua',
	'lib/Tools.lua',
	'gui/*',
	'loading/*',
}

-- A loading screen e fornecida pelo recurso kronnos_loadingscreen.
server_export 'AddPriority'
server_export 'RemovePriority'              
