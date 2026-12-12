--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_survival: client.lua.

==========================================================
]]
local reasonDeath
local pedKiller
local Killer
local enable = true
local cooldown = 0
local morto = false
local deathtimer = cfg.deathtimer
local nuiOpen = false
local respawning = false
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

Citizen.CreateThread(function()
	while true do
        local time = 180
		local ped = PlayerPedId()
		local vida = GetEntityHealth(ped)
		local x,y,z = table.unpack(GetEntityCoords(ped,true))
        if cfg.dependencys() then
            if IsEntityDead(ped) then
                time = 0
                if GetPedCauseOfDeath(ped) ~= 0 and cooldown == 0 then
                    cooldown = cfg.cooldown
                    reasonDeath = GetPedCauseOfDeath(ped)
                    pedKiller = GetPedSourceOfDeath(ped)

                    if IsEntityAPed(pedKiller) and IsPedAPlayer(pedKiller) then
                        Killer = NetworkGetPlayerIndexFromPed(pedKiller)
                    elseif IsEntityAVehicle(pedKiller) and IsEntityAPed(GetPedInVehicleSeat(pedKiller, -1)) and IsPedAPlayer(GetPedInVehicleSeat(pedKiller, -1)) then
                        Killer = NetworkGetPlayerIndexFromPed(GetPedInVehicleSeat(pedKiller, -1))
                    end

                    sendToLog(PlayerId(), reasonDeath, Killer)
                end 

                NetworkResurrectLocalPlayer(x,y,z,true,true, false)
                SetEntityInvincible(ped,true)
                --SetPedDiesInWater(ped, false)
                SetEntityHealth(ped, cfg.minHealth)
            end

            if vida <= cfg.minHealth and not morto and not respawning then
                morto = true
                SetEntityHealth(ped, cfg.minHealth)
                vRPserver.updateHealth(cfg.minHealth)
                -- print("Atualizou vida para: "..cfg.minHealth)
                TriggerEvent('radio:Outservers')
                TriggerEvent('survival:updateComa', morto)
                TriggerServerEvent("pma-voice:toggleMutePlayer",true)
            end

            if morto then
                if vida <= cfg.minHealth then
                    time = 5
                        cfg.animDeath()

                    if cfg.versionNUI then
                        if enable then
                            openNui()
                        end
                    else
                        cfg.drawtext(deathtimer)
                    end
                end

                if vida > cfg.minHealth and not respawning then
                    morto = false
                    block = false
                    deathtimer = cfg.deathtimer
                    SetEntityInvincible(ped,false)
                    --SetPedDiesInWater(ped, true)
                    TriggerEvent('survival:updateComa', morto)
                    StopScreenEffect("DeathFailMPIn")
                    vRPserver.updateHealth(GetEntityHealth(ped))
                    TriggerServerEvent("pma-voice:toggleMutePlayer",false)
                    vRP._stopAnim(false)
                    
                    if cfg.versionNUI then
                        closeNui()
                    end
                end

                if deathtimer <= 0 then
                    if cfg.timedown then
                        morrer()
                    end
                end
            end
        end

        Citizen.Wait(time)
	end
end)


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTION
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
sendToLog = function(idMorto, motivoMorto, quemMatou)
    local source = 0
    local ksource = 0
    local motivo = ""

    if idMorto ~= 0 then
        source = GetPlayerServerId(idMorto)
    end

    if type(quemMatou) == "number" and quemMatou >= 0 then
        ksource = GetPlayerServerId(quemMatou)
    end
    
    if cfg.reasons[motivoMorto] then
        motivo = cfg.reasons[motivoMorto]
    else
        motivo= cfg.reasons[0]
    end

    vSERVER.receberMorte(source, motivo, ksource)
end

morrer = function()
    if respawning then
        return
    end

    respawning = true
    morto = false
    block = false
    deathtimer = cfg.deathtimer

    StopScreenEffect("DeathFailMPIn")
    if cfg.versionNUI then
        closeNui()
    end

    TriggerEvent('survival:updateComa', morto)
    TriggerServerEvent("pma-voice:toggleMutePlayer",false)
    TriggerEvent("resetBleeding")
	TriggerEvent("resetDiagnostic")
    vRPserver.updateHealth(cfg.maxHealth)

    DoScreenFadeOut(500)

    local fadeTimeout = GetGameTimer() + 2000
    while not IsScreenFadedOut() and GetGameTimer() < fadeTimeout do
        Citizen.Wait(0)
    end

    local respawn = cfg.respawn
    NetworkResurrectLocalPlayer(respawn.x, respawn.y, respawn.z, 0.0, true, false)

    local ped = PlayerPedId()
    SetEntityCoordsNoOffset(ped, respawn.x, respawn.y, respawn.z, false, false, false)
    SetEntityHealth(ped, cfg.maxHealth)
    SetEntityInvincible(ped, false)
    SetPedDiesInWater(ped, true)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)
    SetEntityCollision(ped, true, true)
    ClearPedTasksImmediately(ped)
    ClearPedBloodDamage(ped)
    StopScreenEffect("DeathFailMPIn")

    Citizen.Wait(300)
    DoScreenFadeIn(500)

    fadeTimeout = GetGameTimer() + 2000
    while not IsScreenFadedIn() and GetGameTimer() < fadeTimeout do
        Citizen.Wait(0)
    end

    if not IsScreenFadedIn() then
        DoScreenFadeIn(0)
    end

    respawning = false

    Citizen.CreateThread(cfg.clearAccount)
end

RegisterNetEvent("survival:updateComa")
AddEventHandler("survival:updateComa", function(state)
    if state == true then
        return
    end

    morto = false
    block = false
    deathtimer = cfg.deathtimer

    local ped = PlayerPedId()
    if GetEntityHealth(ped) > cfg.minHealth then
        respawning = false
    end

    SetEntityInvincible(ped, false)
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)
    SetEntityCollision(ped, true, true)
    StopScreenEffect("DeathFailMPIn")
    TriggerScreenblurFadeOut(0)
    closeNui()

    if not IsScreenFadedIn() then
        DoScreenFadeIn(0)
    end
end)

AddEventHandler("playerSpawned", function()
    Citizen.CreateThread(function()
        Citizen.Wait(1000)

        if GetEntityHealth(PlayerPedId()) > cfg.minHealth then
            morto = false
            respawning = false
            deathtimer = cfg.deathtimer
            SetEntityInvincible(PlayerPedId(), false)
            closeNui()
            StopScreenEffect("DeathFailMPIn")

            TriggerEvent("survival:updateComa", false)
        end
    end)
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- NUI
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
openNui = function()
    if not nuiOpen then
        nuiOpen = true
        SetNuiFocus(true,true)
    end

    SendNUIMessage({ setDisplay = true, setDisplayDead = false, deathtimer = deathtimer })
end

closeNui = function()
    nuiOpen = false
    SetNuiFocus(false,false)
	TransitionFromBlurred(0)
    SendNUIMessage({ setDisplay = false, setDisplayDead = false, deathtimer = deathtimer })
end

RegisterNUICallback('ButtonRevive', function(_, cb)
    if deathtimer <= cfg.deathNUItimer then
        cb({ ok = true })
        Citizen.CreateThread(morrer)
    else
        cb({ ok = false })
        TriggerEvent("Notify","negado","Você não pode desistir de sua vida agora.", 5000)
    end
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CONTADOR
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local time = 1000
        
        if cooldown > 0 then
            cooldown = cooldown - 1

            if cooldown <= 0 then
                cooldown = 0
            end
        end

        if morto then
            deathtimer = deathtimer - 1

            if deathtimer <= 0 then
                deathtimer = 0
            end
        end

        Citizen.Wait(time)
    end
end)


RegisterNetEvent("survival:updateTime")
AddEventHandler("survival:updateTime", function(time) 
    deathtimer = time
end)

RegisterNetEvent("survival:setHud")
AddEventHandler("survival:setHud", function(boolean) 
    if morto then
        SetNuiFocus(boolean,boolean)
        TransitionFromBlurred(0)
        SendNUIMessage({ setDisplay = boolean, setDisplayDead = false, deathtimer = deathtimer })
        nuiOpen = boolean
        enable = boolean
    end
end)

function src.getDeathTime()
    return deathtimer
end

RegisterNetEvent("finalizar")
AddEventHandler("finalizar",function(time)
    deathtimer = time
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    SetNuiFocus(false, false)
    TransitionFromBlurred(0)
    StopScreenEffect("DeathFailMPIn")

    if not IsScreenFadedIn() then
        DoScreenFadeIn(0)
    end
end)
