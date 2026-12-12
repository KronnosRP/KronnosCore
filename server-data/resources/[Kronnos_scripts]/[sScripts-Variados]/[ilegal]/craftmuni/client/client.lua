local isMenuOpen = false
local isProductionOpen = false
local npcCreated = false
local benchProps = {}

-- Coordenadas do NPC e bancada
local npcCoords = {
    x = 2532.03, 
    y = 2574.17, 
    z = 37.95,
    h = 270.0 
}

local benchObjects = {
    -- Mesa de trabalho principal
    {
        model = "prop_table_03",
        offset = vector3(0.0, 0.0, 0.0),
        heading = 270.0
    },
    -- Caixas de munição
    {
        model = "prop_box_ammo07a",
        offset = vector3(0.0, 0.4, 0.9),
        heading = 270.0
    },
    {
        model = "prop_box_ammo07b",
        offset = vector3(0.5, 0.4, 0.9),
        heading = 270.0
    },
    -- Caixa de ferramentas
 
}

-- Função para criar o NPC e a bancada
function CreateAmmoDealer()
    if npcCreated then return end

    -- Carregar modelo do NPC
    local npcModel = "s_m_y_ammucity_01"
    RequestModel(GetHashKey(npcModel))
    while not HasModelLoaded(GetHashKey(npcModel)) do
        Wait(1)
    end

    -- Criar NPC
    local ped = CreatePed(4, GetHashKey(npcModel), npcCoords.x - 1, npcCoords.y, npcCoords.z - 1.0, npcCoords.h, false, true)
    SetEntityHeading(ped, npcCoords.h)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    
    -- Animação do NPC trabalhando
    RequestAnimDict("mini@repair")
    while not HasAnimDictLoaded("mini@repair") do
        Wait(1)
    end
    
    TaskPlayAnim(ped, "mini@repair", "fixing_a_ped", 8.0, 1.0, -1, 1, 0, 0, 0, 0)

    -- Criar objetos da bancada
    for _, prop in ipairs(benchObjects) do
        RequestModel(GetHashKey(prop.model))
        while not HasModelLoaded(GetHashKey(prop.model)) do
            Wait(1)
        end

        local propObj = CreateObject(GetHashKey(prop.model), 
            npcCoords.x + prop.offset.x, 
            npcCoords.y + prop.offset.y, 
            npcCoords.z + prop.offset.z -1.0,
            false, false, true)
        
        SetEntityHeading(propObj, prop.heading)
        FreezeEntityPosition(propObj, true)
        table.insert(benchProps, propObj)
    end

    npcCreated = true
end

-- Função para remover NPC e bancada
function RemoveAmmoDealer()
    if not npcCreated then return end

    -- Remover objetos da bancada
    for _, prop in ipairs(benchProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
    benchProps = {}

    -- Remover NPC
    local ped = GetClosestPed(npcCoords.x, npcCoords.y, npcCoords.z, 2.0, true, true, true)
    if DoesEntityExist(ped) then
        DeleteEntity(ped)
    end

    npcCreated = false
end

-- Função para abrir o menu de fabricação
function OpenCraftingMenu()
    if not isMenuOpen then
        isMenuOpen = true
        local playerName = GetPlayerName(PlayerId())
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "open",
            playerName = playerName
        })
        TriggerServerEvent("ammo:getMaterials")
    end
end

-- Função para fechar o menu de fabricação
function CloseCraftingMenu()
    if isMenuOpen then
        isMenuOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = "close"
        })
    end
end

-- Função para abrir menu de produção
function OpenProductionMenu()
    if not isProductionOpen then
        isProductionOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "openProduction"
        })
        TriggerServerEvent("ammo:getProductions")
    end
end

-- Função para fechar menu de produção
function CloseProductionMenu()
    if isProductionOpen then
        isProductionOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = "closeProduction"
        })
    end
end

-- Registrar callbacks da NUI
RegisterNUICallback("close", function(data, cb)
    CloseCraftingMenu()
    cb("ok")
end)

RegisterNUICallback("closeProduction", function(data, cb)
    CloseProductionMenu()
    cb("ok")
end)

RegisterNUICallback("openProduction", function(data, cb)
    OpenProductionMenu()
    cb("ok")
end)

RegisterNUICallback("craftAmmo", function(data, cb)
    TriggerServerEvent("ammo:craftAmmo", data.ammoId)
    cb("ok")
end)

-- Eventos do servidor
RegisterNetEvent("ammo:updateMaterials")
AddEventHandler("ammo:updateMaterials", function(materials)
    SendNUIMessage({
        action = "updateMaterials",
        materials = materials
    })
end)

RegisterNetEvent("ammo:updateProductions")
AddEventHandler("ammo:updateProductions", function(productions)
    SendNUIMessage({
        action = "updateProductions",
        productions = productions
    })
end)

RegisterNetEvent("ammo:startCrafting")
AddEventHandler("ammo:startCrafting", function(ammoId, craftTime)
    TriggerServerEvent("ammo:getMaterials")
end)

-- Thread para atualizar produções
CreateThread(function()
    while true do
        if isProductionOpen then
            TriggerServerEvent("ammo:getProductions")
        end
        Wait(1000)
    end
end)

-- Thread para verificar proximidade e criar/remover NPC
CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = #(coords - vector3(npcCoords.x, npcCoords.y, npcCoords.z))
        
        if distance < 50.0 and not npcCreated then
            CreateAmmoDealer()
        elseif distance > 50.0 and npcCreated then
            RemoveAmmoDealer()
        end
        
        if distance <= 2.0 then
            sleep = 0
            DrawText3D(npcCoords.x, npcCoords.y, npcCoords.z, "Pressione [E] para fabricar munição")
            
            if IsControlJustPressed(0, 38) then
                OpenCraftingMenu()
            end
        end
        
        Wait(sleep)
    end
end)

-- Função auxiliar para desenhar texto 3D
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local scale = 0.35
    
    if onScreen then
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end