--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: heartbeat.lua.

==========================================================
]]
local KGC = KronnosGuardClient

CreateThread(function()
    while true do
        Wait(Config.Heartbeat.intervalSeconds * 1000)
        if KGC.session then
            TriggerServerEvent("kronnos_guard:heartbeat", KGC.session)
        end
    end
end)

