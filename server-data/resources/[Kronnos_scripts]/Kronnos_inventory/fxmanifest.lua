--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: fxmanifest.lua.

==========================================================
]]




 
fx_version "bodacious"
game "gta5" 

ui_page_preload "yes"
ui_page "web-side/index.html"

client_scripts {
    "@vrp/lib/utils.lua",
    "client-side/*",
    "config-side/*"
}

server_scripts {
    "@vrp/lib/utils.lua",
    "server-side/*",
    "config-side/*",
}

files {
   "web-side/*",
   "web-side/**/*",
}                            
