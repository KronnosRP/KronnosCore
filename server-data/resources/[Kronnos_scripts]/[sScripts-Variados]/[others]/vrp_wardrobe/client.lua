local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPserver = Tunnel.getInterface("vRP", "vrp_wardrobe")

-- Locais dos armários com seus respectivos tipos
local armarios = {
    -- Delegacia PMERJ
    { x = -1651.95, y = 166.72, z = 61.82, tipo = "POLICIAPMERJ" },
    -- Delegacia Civil
    { x = -944.06, y = -2107.18, z = 11.28, tipo = "POLICIACIVIL" },
    -- Quartel BOPE
    { x = -1588.7, y = 185.65, z = 59.31, tipo = "POLICIABOPE" },
    -- Quartel Exército
    { x = -2353.52, y = 3249.77, z = 101.46, tipo = "POLICIAEXERCITO" },
    -- Base PRF
    { x = 2613.3, y = 5334.52, z = 47.57, tipo = "POLICIAPRF" },
    -- Quartel Bombeiros
    { x = 1193.42, y = -1473.72, z = 34.85, tipo = "BOMBEIRO" },
    -- Hospital
    {x = 1151.22, y = -1583.38, z = 35.3, tipo = "HOSPITAL" },
    -- Polícia Federal
    { x = 2500.42, y = -384.26, z = 94.12, tipo = "POLICIAFEDERAL" }
}

-- Variável para armazenar a roupa original
local roupaOriginal = nil

-- Roupa padrão para quando remover o uniforme (formato JSON)
local roupaPadrao = '{"1":[0,0,2],"2":[0,0,0],"3":[28,0,2],"4":[21,0,2],"5":[0,0,2],"6":[112,0,2],"7":[51,0,2],"8":[15,0,2],"9":[0,0,2],"10":[0,0,2],"11":[15,0,2],"12":[0,0,0],"13":[0,0,0],"14":[0,0,0],"15":[0,0,0],"16":[0,0,0],"17":[0,0,0],"18":[0,0,0],"19":[0,0,0],"20":[0,0,0],"p0":[-1,0],"p1":[-1,0],"p2":[-1,0],"p3":[-1,0],"p4":[-1,0],"p5":[-1,0],"p6":[-1,0],"p7":[-1,0],"p8":[-1,0],"p9":[-1,0],"p10":[-1,0],"modelhash":1885233650,"0":[0,0,0]}'

-- Função para abrir o armário
function AbrirArmario(tipo)
    -- Salvar roupa atual
    roupaOriginal = vRP.getCustomization()
    
    -- Solicitar uniformes disponíveis ao servidor
    TriggerServerEvent("vrp_wardrobe:abrirArmario", tipo)
end

-- Função para aplicar o uniforme
function AplicarUniforme(skin, modelo)
    if skin and modelo then
        local customizacao = json.decode(skin)
        local id = vRP.getUserSource(parseInt(k))  -- Verifique o valor de "k", se está correto
        print(id)
        if modelo == "mp_m_freemode_01" or modelo == "mp_f_freemode_01" then
            local mhash = GetHashKey(modelo)
            
            RequestModel(mhash)
            while not HasModelLoaded(mhash) do
                Citizen.Wait(10)
            end
            
            if HasModelLoaded(mhash) then
                SetPlayerModel(PlayerId(), mhash)
                SetModelAsNoLongerNeeded(mhash)
                
                -- Aplicar customização
                Citizen.Wait(50)
                vRP.setCustomization(customizacao)
                TriggerEvent("resetBleeding",id)  -- Verifique o que esse evento faz
                TriggerEvent("resetDiagnostic",id)  -- Verifique o que esse evento faz
                
                -- Usar a nativa para configurar a saúde
                Wait(2000)
                local ped = PlayerPedId()  -- Obtém o jogador
                SetEntityHealth(ped, 400)  -- Define a saúde para 200 (valor padrão)
            end
        end
    end
end


-- Função para resetar a roupa para a padrão
function ResetarRoupa()
    -- Aplicar a roupa padrão usando o formato JSON
    local customizacao = json.decode(roupaPadrao)
    local modelo = "mp_m_freemode_01" -- Modelo masculino padrão
    
    local mhash = GetHashKey(modelo)
    
    RequestModel(mhash)
    while not HasModelLoaded(mhash) do
        Citizen.Wait(10)
    end
    
    if HasModelLoaded(mhash) then
        SetPlayerModel(PlayerId(), mhash)
        SetModelAsNoLongerNeeded(mhash)
        
        -- Aplicar customização usando a função vRP
        Citizen.Wait(50)
        vRP.setCustomization(customizacao)
    end
end

-- Registrar evento para abrir a NUI
RegisterNetEvent("vrp_wardrobe:abrirNUI")
AddEventHandler("vrp_wardrobe:abrirNUI", function(uniformes)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "showMenu",
        uniformes = uniformes
    })
end)

-- Registrar evento para aplicar uniforme
RegisterNetEvent("vrp_wardrobe:setarUniforme")
AddEventHandler("vrp_wardrobe:setarUniforme", function(skin, modelo)
    AplicarUniforme(skin, modelo)
end)

-- Registrar evento para resetar roupa
RegisterNetEvent("vrp_wardrobe:resetarRoupa")
AddEventHandler("vrp_wardrobe:resetarRoupa", function()
    ResetarRoupa()
end)

-- Callback para fechar a NUI
RegisterNUICallback("fecharMenu", function(data, cb)
    SetNuiFocus(false, false)
    cb("ok")
end)

-- Callback para aplicar uniforme
RegisterNUICallback("aplicarUniforme", function(data, cb)
    TriggerServerEvent("vrp_wardrobe:aplicarUniforme", data.uniforme)
    SetNuiFocus(false, false)
    cb("ok")
end)

-- Callback para remover uniforme
RegisterNUICallback("removerUniforme", function(data, cb)
    TriggerServerEvent("vrp_wardrobe:removerUniforme")
    SetNuiFocus(false, false)
    cb("ok")
end)

-- Thread para verificar proximidade dos armários
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1)
        
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local encontrouArmario = false
        
        for k, v in pairs(armarios) do
            local distance = #(coords - vector3(v.x, v.y, v.z))
            
            if distance <= 3.0 then
                encontrouArmario = true
                
                -- Desenhar texto 3D
                DrawText3D(v.x, v.y, v.z, "Pressione ~g~E~w~ para acessar o armário")
                
                -- Verificar tecla E
                if IsControlJustPressed(0, 38) then
                    AbrirArmario(v.tipo)
                end
                
                break
            end
        end
        
        if not encontrouArmario then
            Citizen.Wait(1000)
        end
    end
end)

-- Função para desenhar texto 3D
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
end