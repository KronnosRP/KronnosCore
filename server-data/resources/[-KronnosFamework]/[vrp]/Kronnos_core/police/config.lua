--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_core: config.lua.

==========================================================
]]
KronnosCorePoliceConfig = {}
local config = KronnosCorePoliceConfig

config.imageServer = GetConvar("kronnos_image_server", "http://127.0.0.1/images/vrp_itens")

config.webhookMedico = ""
config.webhookMecanico = ""

config.webhookBottom = ''
config.webhookIcon = 'http://imgur.com/rtIcKyt.png'
config.webhookColor = 16431885

config.inspectAnim = { 'gestures@miss@fbi_5', 'loop' }
config.nuInspectAnim = { 'random@arrests@busted', 'idle_a' }

config.plunderAnim = { 'amb@medic@standing@tendtodead@idle_a', 'idle_a' }
