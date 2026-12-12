local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local craftingConfig = {
    materials = {
        gatilho = { item = "gatilho", name = "Gatilho" },
        pecadearma = { item = "pecadearma", name = "Peça de Arma" },
        placa = { item = "placa-metal", name = "Placa de Metal" },
        mola = { item = "molas", name = "Molas" }
    },
    weapons = {
        -- Pistolas
        pistol = { 
            item = "WEAPON_SNSPISTOL_MK2", 
            name = "Pistola Frajuta",
            time = 60,
            materials = {
                gatilho = 1,
                pecadearma = 1,
                placa = 1,
                mola = 1
            }
        },
        combatpistol = { 
            item = "WEAPON_COMBATPISTOL", 
            name = "Pistola Glock",
            time = 90,
            materials = {
                gatilho = 2,
                pecadearma = 2,
                placa = 2,
                mola = 1
            }
        },
        appistol = { 
            item = "WEAPON_PISTOL_MK2", 
            name = "Pistola Five",
            time = 120,
            materials = {
                gatilho = 3,
                pecadearma = 2,
                placa = 2,
                mola = 2
            }
        },
        heavypistol = { 
            item = "WEAPON_PISTOL50", 
            name = "Pistola Desert Eagle",
            time = 100,
            materials = {
                gatilho = 2,
                pecadearma = 3,
                placa = 2,
                mola = 1
            }
        },
        -- Submetralhadoras
        microsmg = { 
            item = "WEAPON_MICROSMG", 
            name = "Micro SMG",
            time = 180,
            materials = {
                gatilho = 3,
                pecadearma = 3,
                placa = 3,
                mola = 2
            }
        },
        minismg = { 
            item = "WEAPON_MACHINEPISTOL", 
            name = "Tec 9",
            time = 180,
            materials = {
                gatilho = 4,
                pecadearma = 3,
                placa = 3,
                mola = 2
            }
        },
        smg = { 
            item = "WEAPON_SMG", 
            name = "SMG",
            time = 240,
            materials = {
                gatilho = 4,
                pecadearma = 4,
                placa = 3,
                mola = 2
            }
        },
        combatpdw = { 
            item = "WEAPON_COMBATPDW", 
            name = "Combat PDW",
            time = 300,
            materials = {
                gatilho = 5,
                pecadearma = 4,
                placa = 3,
                mola = 3
            }
        },
        -- Rifles
        assaultrifle = { 
            item = "WEAPON_ASSAULTRIFLE", 
            name = "AK-47",
            time = 360,
            materials = {
                gatilho = 6,
                pecadearma = 5,
                placa = 4,
                mola = 3
            }
        },
        carbinerifle = { 
            item = "WEAPON_CARBINERIFLE", 
            name = "M4",
            time = 360,
            materials = {
                gatilho = 6,
                pecadearma = 5,
                placa = 4,
                mola = 3
            }
        },
        bullpuprifle = { 
            item = "WEAPON_SPECIALCARBINE_MK2", 
            name = "G3",
            time = 420,
            materials = {
                gatilho = 7,
                pecadearma = 6,
                placa = 4,
                mola = 3
            }
        },
        specialcarbine = { 
            item = "WEAPON_SPECIALCARBINE", 
            name = "Carabina Especial",
            time = 420,
            materials = {
                gatilho = 7,
                pecadearma = 6,
                placa = 5,
                mola = 4
            }
        },
        compactrifle = { 
            item = "WEAPON_SPECIALCARBINE", 
            name = "Parafal",
            time = 300,
            materials = {
                gatilho = 5,
                pecadearma = 4,
                placa = 4,
                mola = 3
            }
        }
    }
}

-- Tabela para armazenar as produções em andamento
local activeProductions = {}

RegisterServerEvent("crafting:craftWeapon")
AddEventHandler("crafting:craftWeapon", function(weaponId)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        print("[CRAFT] Iniciando craft para usuário ID: " .. user_id) -- Debug
        
        local weapon = craftingConfig.weapons[weaponId]
        if weapon then
            print("[CRAFT] Arma encontrada: " .. weapon.item) -- Debug
            
            -- Verificar materiais
            local hasMaterials = true
            local materials = {}
            
            for materialId, amount in pairs(weapon.materials) do
                local material = craftingConfig.materials[materialId]
                local hasItem = vRP.getInventoryItemAmount(user_id, material.item)

                
                if hasItem < amount then
                    hasMaterials = false
                    TriggerClientEvent("Notify", source, "negado", "Você não tem " .. material.name .. " suficiente!")
                    break
                end
            end
            
            if hasMaterials then

                -- Remover materiais primeiro
                for materialId, amount in pairs(weapon.materials) do
                    local material = craftingConfig.materials[materialId]
                    if vRP.tryGetInventoryItem(user_id, material.item, amount) then
                        print("[CRAFT] Removido: " .. amount .. "x " .. material.item) -- Debug
                    else
                        print("[CRAFT] ERRO ao remover material: " .. material.item) -- Debug
                        -- Se falhar em remover algum material, devolver os que já foram removidos
                        for m, a in pairs(materials) do
                            vRP.giveInventoryItem(user_id, craftingConfig.materials[m].item, a)
                            print("[CRAFT] Devolvido: " .. a .. "x " .. craftingConfig.materials[m].item) -- Debug
                        end
                        TriggerClientEvent("Notify", source, "negado", "Erro ao remover materiais!")
                        return
                    end
                    materials[materialId] = amount
                end
                
                -- Adicionar à lista de produções
                if not activeProductions[user_id] then
                    activeProductions[user_id] = {}
                end
                
                table.insert(activeProductions[user_id], {
                    weaponId = weaponId,
                    weaponName = weapon.name,
                    endTime = os.time() + weapon.time,
                    time = weapon.time
                })
                
                -- Iniciar crafting
                TriggerClientEvent("crafting:startCrafting", source, weaponId, weapon.time)
                TriggerClientEvent("Notify", source, "sucesso", "Começando a fabricação...")
                
                -- Dar a arma após o tempo
                SetTimeout(weapon.time * 1000, function()
                    if vRP.getUserId(source) == user_id then

                        
                        -- Verificar se o jogador tem espaço no inventário
                        if vRP.getInventoryWeight(user_id) + vRP.getItemWeight(weapon.item) <= vRP.getInventoryMaxWeight(user_id) then
                            if vRP.giveInventoryItem(user_id, weapon.item, 1) then

                                TriggerClientEvent("Notify", source, "sucesso", "Arma fabricada com sucesso!")
                                
                                -- Remover da lista de produções
                                for i, prod in ipairs(activeProductions[user_id]) do
                                    if prod.weaponId == weaponId then
                                        table.remove(activeProductions[user_id], i)
                                        break
                                    end
                                end
                            else
                       
                                TriggerClientEvent("Notify", source, "sucesso", "Arma fabricada com sucesso!")
                                
                                -- Devolver materiais se a arma não puder ser entregue
                                for materialId, amount in pairs(weapon.materials) do
                                    local material = craftingConfig.materials[materialId]
                                    vRP.giveInventoryItem(user_id, material.item, amount)
                  
                                end
                            end
                        else

                            TriggerClientEvent("Notify", source, "negado", "Seu inventário está cheio!")
                            
                            -- Devolver materiais se o inventário estiver cheio
                            for materialId, amount in pairs(weapon.materials) do
                                local material = craftingConfig.materials[materialId]
                                vRP.giveInventoryItem(user_id, material.item, amount)
                         
                            end
                        end
                    else
                
                    end
                end)
            else
      
            end
        else

            TriggerClientEvent("Notify", source, "negado", "Arma inválida!")
        end
    else
   
        TriggerClientEvent("Notify", source, "negado", "Usuário não encontrado!")
    end
end)

RegisterServerEvent("crafting:getMaterials")
AddEventHandler("crafting:getMaterials", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        local materials = {}
        for materialId, material in pairs(craftingConfig.materials) do
            materials[materialId] = vRP.getInventoryItemAmount(user_id, material.item)
        end
        
        TriggerClientEvent("crafting:updateMaterials", source, materials)
    end
end)

RegisterServerEvent("crafting:getProductions")
AddEventHandler("crafting:getProductions", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id and activeProductions[user_id] then
        -- Atualizar tempos restantes
        local currentTime = os.time()
        local productions = {}
        
        for _, prod in ipairs(activeProductions[user_id]) do
            local timeLeft = prod.endTime - currentTime
            if timeLeft > 0 then
                table.insert(productions, {
                    weaponName = prod.weaponName,
                    timeLeft = timeLeft,
                    totalTime = prod.time
                })
            end
        end
        
        TriggerClientEvent("crafting:updateProductions", source, productions)
    end
end)