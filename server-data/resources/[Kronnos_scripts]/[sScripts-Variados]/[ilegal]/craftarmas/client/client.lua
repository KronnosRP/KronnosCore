local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local display = false
-- Locais da bancada
local craftingLocations = {
    { x = -1156.31, y = -2021.05, z = 13.13 },
    {x = 1172.47, y = -1278.43, z = 34.75},
    {x = 1222.37, y = -1771.24, z = 40.84}
}

-- Inicialização e Loop Principal
Citizen.CreateThread(function()
    -- Carregar Modelos (NPC e Mesa)
    local pedHash = GetHashKey("s_m_y_ammucity_01")
    local tableHash = GetHashKey("prop_tool_bench02")
    
    RequestModel(pedHash)
    RequestModel(tableHash)
    
    while not HasModelLoaded(pedHash) or not HasModelLoaded(tableHash) do 
        Citizen.Wait(1) 
    end

    -- Criar objetos visuais
    for _, loc in pairs(craftingLocations) do
        local table = CreateObject(tableHash, loc.x, loc.y, loc.z - 1.0, false, false, false)
        SetEntityHeading(table, 80.0)
        FreezeEntityPosition(table, true)

        local ped = CreatePed(4, pedHash, loc.x + 1.0, loc.y, loc.z - 1.0, 108.91, false, true)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_WELDING", 0, true)
    end
    
    SetModelAsNoLongerNeeded(pedHash)
    SetModelAsNoLongerNeeded(tableHash)

    -- Loop de Interação
    while true do
        local idle = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for _, loc in pairs(craftingLocations) do
            local distance = #(coords - vector3(loc.x, loc.y, loc.z))
            
            if distance <= 3.0 then
                idle = 0
                DrawText3D(loc.x, loc.y, loc.z + 1.0, "~b~[E]~w~ ACESSAR BANCADA")
                
                if IsControlJustPressed(0, 38) and distance <= 1.5 then
                    SetDisplay(true)
                end
            end
        end
        Citizen.Wait(idle)
    end
end)

-- Loop de Atualização em Tempo Real (Só roda com NUI aberta)
Citizen.CreateThread(function()
    while true do
        if display then
            -- Solicita atualização da fila a cada 1 segundo
            TriggerServerEvent("crafting:getProductions")
        end
        Citizen.Wait(1000)
    end
end)

-- Lógica de Controle da NUI
function SetDisplay(bool)
    display = bool
    SetNuiFocus(bool, bool)
    
    if bool then
        TriggerServerEvent("crafting:getMaterials")
        -- Envia sinal para abrir
        SendNUIMessage({
            action = "open",
            playerName = "Jogador",
            money = 0 -- Se tiver vRP.getMoney, passe pelo server event
        })
    else
        SendNUIMessage({ action = "close" })
    end
end

-- Callbacks da NUI
RegisterNUICallback("close", function()
    SetDisplay(false)
end)

RegisterNUICallback("craftWeapon", function(data)
    TriggerServerEvent("crafting:craftWeapon", data.weaponId)
end)

-- Eventos do Servidor
RegisterNetEvent("crafting:startCrafting")
AddEventHandler("crafting:startCrafting", function()
    -- NÃO FECHA A NUI, apenas avisa
    TriggerEvent("Notify", "sucesso", "Ordem enviada para linha de montagem.")
end)

RegisterNetEvent("crafting:updateMaterials")
AddEventHandler("crafting:updateMaterials", function(materials)
    SendNUIMessage({
        action = "updateMaterials",
        materials = materials
    })
end)

RegisterNetEvent("crafting:updateProductions")
AddEventHandler("crafting:updateProductions", function(productions)
    SendNUIMessage({
        action = "updateProductions",
        productions = productions
    })
end)

-- Função Texto 3D
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end