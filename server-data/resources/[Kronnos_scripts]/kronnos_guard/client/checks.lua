--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: checks.lua.

==========================================================
]]
AddEventHandler("onClientResourceStop", function(resourceName)
    if not Config.Modules.antiResourceStop then return end
    if resourceName == GetCurrentResourceName() then
        KronnosGuardClient.report("resource_stop", { resource = resourceName }, 1)
    end
end)

AddEventHandler("gameEventTriggered", function(name, args)
    if name == "CEventNetworkEntityDamage" and Config.Modules.antiWeapon then
        local victim, attacker = args[1], args[2]
        if attacker == PlayerPedId() and victim ~= 0 then
            KronnosGuardClient.lastDamageAt = GetGameTimer()
        end
    end
end)
