--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_Arsenal: client.lua.

==========================================================
]]
local isNuiOpen = false
local armoryLocations = {}

local function drawText3D(coords, text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    SetTextFont(4)
    SetTextScale(0.35, 0.35)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 220)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function toggleNui(state)
    isNuiOpen = state
    SetNuiFocus(state, state)
    
    if state then
        SendNUIMessage({
            action = "open",
            loadouts = ArmoryConfig.Loadouts
        })
    else
        SendNUIMessage({ action = "close" })
    end
end

-- Callbacks da NUI
RegisterNUICallback("close", function(_, cb)
    toggleNui(false)
    cb("ok")
end)

RegisterNUICallback("equipLoadout", function(data, cb)
    toggleNui(false)
    if data and data.index then
        TriggerServerEvent("kronnos_armory:request", { index = data.index })
    end
    cb("ok")
end)

RegisterNUICallback("returnWeapons", function(_, cb)
    toggleNui(false)
    TriggerServerEvent("kronnos_armory:returnWeapons")
    cb("ok")
end)

-- Sistema de Blips e Markers
CreateThread(function()
    for _, location in ipairs(ArmoryConfig.Locations) do
        armoryLocations[#armoryLocations + 1] = {
            coords = location,
            text = location + vector3(0.0, 0.0, 0.5)
        }
    end

    -- Criar Blips
    if ArmoryConfig.Blip.Enabled then
        for _, point in ipairs(armoryLocations) do
            local location = point.coords
            local blip = AddBlipForCoord(location.x, location.y, location.z)
            SetBlipSprite(blip, ArmoryConfig.Blip.Sprite)
            SetBlipColour(blip, ArmoryConfig.Blip.Color)
            SetBlipScale(blip, ArmoryConfig.Blip.Scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(ArmoryConfig.Blip.Name)
            EndTextCommandSetBlipName(blip)
        end
    end

    -- Loop do Marker
    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        for _, point in ipairs(armoryLocations) do
            local location = point.coords
            local distance = #(coords - location)
            
            if distance < 10.0 then
                wait = 0
                DrawMarker(27, location.x, location.y, location.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 0.5, 255, 255, 255, 100, false, false, 2, false)
                
                if distance <= ArmoryConfig.Distance then
                    drawText3D(point.text, "~w~[~c~E~w~] Arsenal")
                    
                    if not isNuiOpen and IsControlJustPressed(0, 38) then
                        toggleNui(true)
                    end
                end
            end
        end
        Wait(wait)
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        SetNuiFocus(false, false)
    end
end)

-- Recebe as armas do servidor e aplica direto no PED
RegisterNetEvent("kronnos_armory:forceEquip")
AddEventHandler("kronnos_armory:forceEquip", function(weapons, armor)
    local ped = PlayerPedId()
    
    -- Se o jogador estiver em veículo, alguns servidores bloqueiam a troca de armas
    if IsPedInAnyVehicle(ped, true) then return end
    
    -- Limpa as armas atuais
    RemoveAllPedWeapons(ped, true)
    
    -- Aplica o colete
    SetPedArmour(ped, armor)
    
    -- Adiciona as novas armas
    for weaponName, data in pairs(weapons) do
        local hash = GetHashKey(weaponName)
        GiveWeaponToPed(ped, hash, data.ammo, false, true)
        SetPedAmmo(ped, hash, data.ammo) -- Força a munição novamente para evitar bug
    end
    
    -- Opcional: Seleciona a primeira arma da lista se houver
    local firstWeapon = next(weapons)
    if firstWeapon then
        SetCurrentPedWeapon(ped, GetHashKey(firstWeapon), true)
    end
end)
