local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local craftingConfig = {
    materials = {
        capsula = { item = "capsulas", name = "Cápsulas" },
        placa = { item = "placa-metal", name = "Placa de Metal" },
        polvora = { item = "polvora", name = "Pólvora" }
    },
    ammo = {
        -- Pistolas
        snspistol_mk2 = { 
            item = "AMMO_SNSPISTOL_MK2", 
            name = "Munição Pistola Frajuta",
            time = 30,
            amount = 30,
            materials = {
                capsula = 2,
                placa = 1,
                polvora = 1
            }
        },
        combatpistol = { 
            item = "AMMO_COMBATPISTOL", 
            name = "Munição Glock",
            time = 45,
            amount = 30,
            materials = {
                capsula = 3,
                placa = 1,
                polvora = 2
            }
        },
        pistol_mk2 = { 
            item = "AMMO_PISTOL_MK2", 
            name = "Munição Five",
            time = 60,
            amount = 30,
            materials = {
                capsula = 3,
                placa = 2,
                polvora = 2
            }
        },
        pistol50 = { 
            item = "AMMO_PISTOL50", 
            name = "Munição Desert Eagle",
            time = 50,
            amount = 30,
            materials = {
                capsula = 4,
                placa = 2,
                polvora = 3
            }
        },
        -- Submetralhadoras
        microsmg = { 
            item = "AMMO_MICROSMG", 
            name = "Munição Micro SMG",
            time = 90,
            amount = 50,
            materials = {
                capsula = 5,
                placa = 2,
                polvora = 3
            }
        },
        machinepistol = { 
            item = "AMMO_MACHINEPISTOL", 
            name = "Munição Tec 9",
            time = 90,
            amount = 50,
            materials = {
                capsula = 5,
                placa = 2,
                polvora = 3
            }
        },
        smg = { 
            item = "AMMO_SMG", 
            name = "Munição SMG",
            time = 120,
            amount = 50,
            materials = {
                capsula = 6,
                placa = 3,
                polvora = 4
            }
        },
        combatpdw = { 
            item = "AMMO_COMBATPDW", 
            name = "Munição Combat PDW",
            time = 150,
            amount = 50,
            materials = {
                capsula = 7,
                placa = 3,
                polvora = 4
            }
        },
        -- Rifles
        assaultrifle = { 
            item = "AMMO_ASSAULTRIFLE", 
            name = "Munição AK-47",
            time = 180,
            amount = 60,
            materials = {
                capsula = 8,
                placa = 4,
                polvora = 5
            }
        },
        carbinerifle = { 
            item = "AMMO_CARBINERIFLE", 
            name = "Munição M4",
            time = 180,
            amount = 60,
            materials = {
                capsula = 8,
                placa = 4,
                polvora = 5
            }
        },
        specialcarbine_mk2 = { 
            item = "AMMO_SPECIALCARBINE_MK2", 
            name = "Munição G3",
            time = 210,
            amount = 60,
            materials = {
                capsula = 9,
                placa = 4,
                polvora = 6
            }
        },
        specialcarbine = { 
            item = "AMMO_SPECIALCARBINE", 
            name = "Munição Carabina Especial",
            time = 210,
            amount = 60,
            materials = {
                capsula = 9,
                placa = 5,
                polvora = 6
            }
        },
        compactrifle = { 
            item = "AMMO_SPECIALCARBINE", 
            name = "Munição Parafal",
            time = 150,
            amount = 60,
            materials = {
                capsula = 7,
                placa = 4,
                polvora = 5
            }
        }
    }
}

-- Tabela para armazenar as produções em andamento
local activeProductions = {}

-- Função para verificar se o jogador tem os materiais necessários
local function hasRequiredMaterials(user_id, materials)
    for materialId, amount in pairs(materials) do
        local materialItem = craftingConfig.materials[materialId].item
        if vRP.getInventoryItemAmount(user_id, materialItem) < amount then
            return false
        end
    end
    return true
end

-- Função para remover materiais do jogador
local function removeMaterials(user_id, materials)
    for materialId, amount in pairs(materials) do
        local materialItem = craftingConfig.materials[materialId].item
        vRP.tryGetInventoryItem(user_id, materialItem, amount)
    end
end

-- Função para obter a quantidade de materiais do jogador
local function getPlayerMaterials(user_id)
    local materials = {}
    for materialId, config in pairs(craftingConfig.materials) do
        materials[materialId] = vRP.getInventoryItemAmount(user_id, config.item)
    end
    return materials
end

-- Função para obter as produções ativas do jogador
local function getPlayerProductions(user_id)
    local productions = {}
    local currentTime = os.time()

    for productionId, production in pairs(activeProductions) do
        if production.user_id == user_id then
            local timeLeft = math.max(0, production.endTime - currentTime)
            if timeLeft > 0 then
                table.insert(productions, {
                    id = productionId,
                    ammoName = production.ammoName,
                    timeLeft = timeLeft,
                    totalTime = production.totalTime
                })
            else
                -- Produção finalizada, limpar
                activeProductions[productionId] = nil
            end
        end
    end

    return productions
end

-- Iniciar processo de fabricação
RegisterServerEvent("ammo:craftAmmo")
AddEventHandler("ammo:craftAmmo", function(ammoId)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        local ammoConfig = craftingConfig.ammo[ammoId]
        if not ammoConfig then
            TriggerClientEvent("Notify", source, "negado", "Tipo de munição inválido!")
            return
        end

        -- Verificar se tem materiais necessários
        if not hasRequiredMaterials(user_id, ammoConfig.materials) then
            TriggerClientEvent("Notify", source, "negado", "Materiais insuficientes!")
            return
        end

        -- Remover materiais do jogador
        removeMaterials(user_id, ammoConfig.materials)

        -- Criar nova produção
        local currentTime = os.time()
        local productionId = user_id .. "_" .. currentTime .. "_" .. ammoId
        
        activeProductions[productionId] = {
            user_id = user_id,
            ammoId = ammoId,
            ammoName = ammoConfig.name,
            amount = ammoConfig.amount,
            startTime = currentTime,
            endTime = currentTime + ammoConfig.time,
            totalTime = ammoConfig.time
        }

        -- Notificar cliente
        TriggerClientEvent("Notify", source, "sucesso", "Iniciou a produção de " .. ammoConfig.name .. "!")
        TriggerClientEvent("ammo:startCrafting", source, ammoId, ammoConfig.time)

        -- Agendar conclusão
        SetTimeout(ammoConfig.time * 1000, function()
            local production = activeProductions[productionId]
            if production then
                local player = vRP.getUserSource(production.user_id)
                
                if player then
                    vRP.giveInventoryItem(production.user_id, ammoConfig.item, production.amount)
                    TriggerClientEvent("Notify", player, "sucesso", ammoConfig.name .. " está pronta para retirada!")
                end
                
                activeProductions[productionId] = nil
            end
        end)
    end
end)

-- Obter quantidade de materiais do jogador
RegisterServerEvent("ammo:getMaterials")
AddEventHandler("ammo:getMaterials", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        local materials = getPlayerMaterials(user_id)
        TriggerClientEvent("ammo:updateMaterials", source, materials)
    end
end)

-- Obter produções ativas do jogador
RegisterServerEvent("ammo:getProductions")
AddEventHandler("ammo:getProductions", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        local productions = getPlayerProductions(user_id)
        TriggerClientEvent("ammo:updateProductions", source, productions)
    end
end)

-- Limpar produções completadas periodicamente
CreateThread(function()
    while true do
        Wait(60000) -- Verificar a cada minuto
        local currentTime = os.time()
        for productionId, production in pairs(activeProductions) do
            if currentTime >= production.endTime then
                activeProductions[productionId] = nil
            end
        end
    end
end)