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
KronnosCoreAdminConfig = { }
local config = KronnosCoreAdminConfig

config.Stock = ""  -- Webhook: Log Estoque de carros.						OK
config.Whitelist = "" -- Webhook: Log Adição Whitelist.						OK
config.UnWhitelist = "" -- Webhook: Log Remoção Whitelist.					OK
config.Ban = "" -- Webhook: Log Adição Ban.									OK
config.UnBan = "" -- Webhook: Log Remoção Ban.								OK
config.Rename = "" -- Webhook: Log Renomear Jogador.						OK
config.spawnvehicle = "" -- Webhook: Log Spawn Veiculo.						OK
config.AddCar = "" -- Webhook: Log Adição Veiculo.							OK
config.RemCar = "" -- Webhook: Log Remoção Veiculo.							OK
config.Group = "" -- Webhook: Log Adição de Grupo. 							OK
config.UnGroup = "" -- Webhook: Log Remoção de Grupo.						OK
config.God = "" -- Webhook: Log God. 										OK
config.Kick = "" -- Webhook: Log Kick.										OK
config.Fix = "" -- Webhook: Log Fix.										OK
config.Nc = "" -- Webhook: Log NoClip.										OK
config.Tpto = "" -- Webhook: Log TPTO 										OK
config.Tptome = "" -- Webhook: Log TPTOME 									OK
config.Tpway = "" -- Webhook: Log TPWAY 									OK
config.Ids = "" -- Webhook: Log ID Visivel de ADM.							OK			
config.Fome = "" -- Webhook: Log Fome.										RETIRADO									
config.Tuning = "" -- Webhook: Log tuning									OK
config.matar = "" -- Webhook: Log Matar										OK 
config.DM = ""  -- Webhook: Log Direct Message								OK
config.webhookIcon = "https://i.imgur.com/c4FM81O.png" -- Sua Logo Aqui
config.webhookBottomText = "KronnosCore "
config.webhookColor = 16431885
