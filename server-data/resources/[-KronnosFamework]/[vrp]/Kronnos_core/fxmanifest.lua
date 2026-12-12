--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_core: fxmanifest.lua.

==========================================================
]]
fx_version "cerulean"
game "gta5"

author "Kronnos"
description "Kronnos Core - Admin, Player e Policia"
version "1.0.0"

dependencies {
    "vrp",
    "oxmysql"
}

client_scripts {
    "@vrp/lib/utils.lua",
    "admin/config.lua",
    "player/config.lua",
    "police/config.lua",
    "admin/client.lua",
    "player/client.lua",
    "police/client.lua"
}

server_scripts {
    "@vrp/lib/utils.lua",
    "@oxmysql/lib/MySQL.lua",
    "admin/config.lua",
    "player/config.lua",
    "police/config.lua",
    "admin/server.lua",
    "player/server.lua",
    "police/server.lua"
}

files {
    "police/html/UI.html",
    "police/html/style.css",
    "damage-weapons/*"
}

data_file "FIVEM_LOVES_YOU_4B38E96CC036038F" "damage-weapons/events.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_assaultrifle_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponcompactrifle.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapongusenberg.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponheavypistol.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponmachinepistol.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponminismg.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_pistol_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponrevolver.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponsnspistol.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_snspistol_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponvintagepistol.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponbattleaxe.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponbottle.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponflashlight.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponhatchet.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponknuckle.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponmachete.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponpoolcue.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponstonehatchet.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponwrench.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponmusket.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponbullpuprifle.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_bullpuprifle_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_carbinerifle_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_pumpshotgun_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_smg_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weapons_specialcarbine_mk2.meta"
data_file "WEAPONINFO_FILE_PATCH" "damage-weapons/weaponspecialcarbine.meta"
