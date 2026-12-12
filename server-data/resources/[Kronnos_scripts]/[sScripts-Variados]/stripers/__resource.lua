resource_manifest_version '44febabe-d386-4d18-afbe-5e627f4af937'



server_scripts {
  "@vrp/lib/utils.lua",
  'server/server.lua',
  'config.lua',
}

client_scripts {
  "@vrp/lib/utils.lua", 	
  'client/client.lua',
  'client/npcs.lua',
  'client/lapdance.lua',
  'config.lua',
}



files {
'peds.meta'
}

data_file 'PED_METADATA_FILE' 'peds.meta'                            