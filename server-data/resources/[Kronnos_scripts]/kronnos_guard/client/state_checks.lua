--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: state_checks.lua.

==========================================================
]]
local KGC = KronnosGuardClient

CreateThread(function()
    while true do
        Wait(Config.StateChecks.intervalMs)
        local ped, player = PlayerPedId(), PlayerId()
        if DoesEntityExist(ped) and not IsEntityDead(ped) then
            if Config.Modules.antiGodmode then
                local invincible = GetPlayerInvincible(player)
                local samples = KGC.bump("godmode", invincible)
                if samples >= Config.StateChecks.suspiciousSamples then
                    KGC.report("godmode", { invincible = true }, samples)
                    KGC.samples.godmode = 0
                end

                local health = GetEntityHealth(ped)
                local healthSamples = KGC.bump("health", health > Config.StateChecks.maxHealth)
                if healthSamples >= Config.StateChecks.suspiciousSamples then
                    KGC.report("health", { health = health }, healthSamples)
                    KGC.samples.health = 0
                end

                local armor = GetPedArmour(ped)
                local armorSamples = KGC.bump("armor", armor > Config.StateChecks.maxArmor)
                if armorSamples >= Config.StateChecks.suspiciousSamples then
                    KGC.report("armor", { armor = armor }, armorSamples)
                    KGC.samples.armor = 0
                end
            end

            if Config.Modules.antiInvisibility then
                local invisible = not IsEntityVisible(ped) or GetEntityAlpha(ped) < Config.StateChecks.minVisibleAlpha
                local samples = KGC.bump("invisible", invisible)
                if samples >= Config.StateChecks.suspiciousSamples then
                    KGC.report("invisible", {
                        visible = IsEntityVisible(ped), alpha = GetEntityAlpha(ped)
                    }, samples)
                    KGC.samples.invisible = 0
                end
            end

            if type(IsPlayerUsingSuperJump) == "function" and IsPlayerUsingSuperJump(player) then
                local samples = KGC.bump("super_jump", true)
                if samples >= 2 then
                    KGC.report("super_jump", {}, samples)
                    KGC.samples.super_jump = 0
                end
            else
                KGC.bump("super_jump", false)
            end

            if Config.Modules.antiStamina then
                local sprinting = IsPedSprinting(ped) or IsPedRunning(ped)
                local stamina = GetPlayerSprintStaminaRemaining(player)
                local samples = KGC.bump("stamina", sprinting and stamina >= 99.0)
                if samples >= 8 then
                    KGC.report("stamina", { stamina = stamina }, samples)
                    KGC.samples.stamina = 0
                end
            end

            if Config.Modules.antiVehicleModifier and type(GetVehicleCheatPowerIncrease) == "function"
                and type(GetVehicleTopSpeedModifier) == "function" and IsPedInAnyVehicle(ped, false) then
                local vehicle = GetVehiclePedIsIn(ped, false)
                if GetPedInVehicleSeat(vehicle, -1) == ped then
                    local power = GetVehicleCheatPowerIncrease(vehicle)
                    local topSpeed = GetVehicleTopSpeedModifier(vehicle)
                    local suspicious = power > Config.VehicleModifiers.maxCheatPowerIncrease
                        or topSpeed > Config.VehicleModifiers.maxTopSpeedModifier
                    local samples = KGC.bump("vehicle_modifier", suspicious)
                    if samples >= Config.VehicleModifiers.suspiciousSamples then
                        KGC.report("vehicle_modifier", {
                            power = power, topSpeed = topSpeed, model = GetEntityModel(vehicle)
                        }, samples)
                        KGC.samples.vehicle_modifier = 0
                    end
                end
            else
                KGC.bump("vehicle_modifier", false)
            end
        end
    end
end)
