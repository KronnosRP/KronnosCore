--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: fxmanifest.lua.

==========================================================
]]
fx_version "cerulean"
game "gta5"

author "Kronnos"
description "KronnosGuard - modular, privacy-respecting FiveM server protection"
version "1.0.0"

lua54 "yes"

ui_page "html/index.html"

shared_scripts {
    "shared/constants.lua",
    "shared/locale.lua",
    "shared/schemas.lua",
    "shared/client_config.lua"
}

server_scripts {
    "config.lua",
    "server/utils.lua",
    "server/framework.lua",
    "server/database.lua",
    "server/permissions.lua",
    "server/webhooks.lua",
    "server/bans.lua",
    "server/punishments.lua",
    "server/risk.lua",
    "server/detections.lua",
    "server/secure_events.lua",
    "server/money_guard.lua",
    "server/item_guard.lua",
    "server/command_guard.lua",
    "server/entity_guard.lua",
    "server/explosion_guard.lua",
    "server/weapon_guard.lua",
    "server/admin_callbacks.lua",
    "server/admin.lua",
    "server/main.lua"
}

client_scripts {
    "client/main.lua",
    "client/heartbeat.lua",
    "client/movement_checks.lua",
    "client/state_checks.lua",
    "client/weapon_checks.lua",
    "client/checks.lua",
    "client/admin_wall.lua",
    "client/admin_panel.lua"
}

files {
    "html/index.html",
    "html/style.css",
    "html/app.js",
    "html/assets/*"
}

dependencies {
    "/onesync",
    "oxmysql",
    "vrp",
    "screencapture"
}
