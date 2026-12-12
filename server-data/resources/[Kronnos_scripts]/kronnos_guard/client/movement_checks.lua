--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: movement_checks.lua.

==========================================================
]]
local KGC = KronnosGuardClient
local lastCoords

CreateThread(function()
    while true do
        Wait(Config.Movement.sampleMs)
        if Config.Modules.antiTeleport or Config.Modules.antiNoclip then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            if lastCoords and DoesEntityExist(ped) and not IsEntityDead(ped) then
                local distance = #(coords - lastCoords)
                local inVehicle = IsPedInAnyVehicle(ped, false)
                local speed = GetEntitySpeed(inVehicle and GetVehiclePedIsIn(ped, false) or ped)
                local falling = IsPedFalling(ped) or IsPedRagdoll(ped) or IsPedInParachuteFreeFall(ped)
                local attached = IsEntityAttached(ped)

                if Config.Modules.antiTeleport then
                    local samples = KGC.bump("teleport", distance > Config.Movement.teleportDistance and not attached)
                    if samples >= Config.Movement.suspiciousSamples then
                        KGC.report("teleport", { distance = distance, speed = speed }, samples)
                        KGC.samples.teleport = 0
                    end
                end

                if Config.Modules.antiNoclip and not inVehicle then
                    local suspicious = speed > Config.Movement.maxOnFootSpeed and not falling and not attached
                    local samples = KGC.bump("noclip", suspicious)
                    if samples >= Config.Movement.suspiciousSamples then
                        KGC.report("noclip", {
                            distance = distance, speed = speed,
                            height = GetEntityHeightAboveGround(ped)
                        }, samples)
                        KGC.samples.noclip = 0
                    end
                end

                local speedLimit = inVehicle and Config.Movement.maxVehicleSpeed or Config.Movement.maxOnFootSpeed
                local speedSamples = KGC.bump("speed", speed > speedLimit)
                if speedSamples >= Config.Movement.suspiciousSamples then
                    KGC.report("speed", { speed = speed, inVehicle = inVehicle }, speedSamples)
                    KGC.samples.speed = 0
                end
            end
            lastCoords = coords
        end
    end
end)

