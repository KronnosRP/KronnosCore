--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso desmanche_simples: server.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

-- [[ 1. CARREGAR CONFIGURAÇÃO ]]
local nation_cfg = module("vrp", "cfg/nationcfg")

if not nation_cfg then
    print("^1[DESMANCHE] ERRO: Nao foi possivel carregar 'vrp/cfg/nationcfg.lua'^7")
    nation_cfg = {}
else
    print("^2[DESMANCHE] Nation Config carregada com sucesso.^7")
    -- Debug para ver a estrutura inicial
    local keys = ""
    for k,v in pairs(nation_cfg) do keys = keys .. k .. ", " end
    print("^3[DESMANCHE] Chaves encontradas na raiz da config: " .. keys .. "^7")
end

-- [[ QUERIES ]]
vRP._prepare("desmanche/get_vehicle", "SELECT * FROM vrp_user_vehicles WHERE user_id = @user_id AND vehicle = @vehicle")
vRP._prepare("desmanche/set_dismantled", "UPDATE vrp_user_vehicles SET desmanchado = 1, state = 2 WHERE user_id = @user_id AND vehicle = @vehicle")

-- [[ FUNÇÃO DE BUSCA RECURSIVA (O SEGREDO) ]]
-- Essa função entra em todas as sub-tabelas procurando o Hash ou o Nome
local function getVehicleInfo(modelName, modelHash)
    if not nation_cfg then return 0, nil end
    local searchName = string.lower(modelName)
    local targetHash = tonumber(modelHash)

    local function recursiveFind(tbl, depth)
        if depth > 5 then return nil end -- Evita loop infinito
        
        for k, v in pairs(tbl) do
            if type(v) == "table" then
                -- 1. Verifica se ESTA tabela é o veículo (pelo HASH)
                if v.hash and targetHash and tonumber(v.hash) == targetHash then
                    local realName = v.name or v.modelo or k
                    return v.price, realName
                end

                -- 2. Verifica se ESTA tabela é o veículo (pelo NOME)
                -- (Caso o hash não bata ou seja nil)
                local vName = v.name and string.lower(v.name)
                local vModelo = v.modelo and string.lower(v.modelo)
                local vKey = string.lower(tostring(k))

                if (vName == searchName or vModelo == searchName or vKey == searchName) and v.price then
                    local realName = v.name or v.modelo or k
                    return v.price, realName
                end

                -- 3. Se não achou aqui, MERGULHA mais fundo (Recursão)
                -- Só mergulha se essa tabela NÃO for um veículo (não tem preço)
                if not v.price then
                    local foundPrice, foundName = recursiveFind(v, depth + 1)
                    if foundPrice then 
                        return foundPrice, foundName 
                    end
                end
            end
        end
        return nil, nil
    end

    local price, realSpawnName = recursiveFind(nation_cfg, 1)
    return price and parseInt(price) or 0, realSpawnName
end

-- [[ EVENTO: CHECAR VEÍCULO ]]
-- [[ EVENTO: CHECAR VEÍCULO ]]
RegisterServerEvent("simple_desmanche:checkVehicle")
AddEventHandler("simple_desmanche:checkVehicle", function(plate, clientModelName, clientModelHash)
    local source = source
    local user_id = vRP.getUserId(source)

    if user_id then
        local price, realSpawnName = getVehicleInfo(clientModelName, clientModelHash)
        
        -- Fallback de segurança
        if not realSpawnName then realSpawnName = clientModelName end

        print("^3[DEBUG] Verificando: "..realSpawnName.." | Hash: "..clientModelHash.." | Preço: "..price.."^7")

        if price <= 0 then
            TriggerClientEvent("Notify", source, "negado", Config.Lang.no_value)
            return
        end

        local rows = vRP.query("desmanche/get_vehicle", { user_id = user_id, vehicle = realSpawnName })
        
        if rows and #rows > 0 then
            local vehicleData = rows[1]
            local isDesmanchado = false
            if vehicleData.desmanchado == 1 or vehicleData.desmanchado == true then isDesmanchado = true end

            if isDesmanchado then
                TriggerClientEvent("Notify", source, "negado", "Este veículo já foi desmanchado.")
                return
            end

            -- MUDANÇA AQUI: Inicia o JOB no cliente em vez de só animação
            SetPlayerRoutingBucket(source, 0)
            TriggerClientEvent("simple_desmanche:startJob", source)
            
            local tmpData = { model = realSpawnName, price = price }
            SetStateBagValue(source, "dismantling_vehicle", tmpData)
        else
            TriggerClientEvent("Notify", source, "negado", Config.Lang.error_owner)
        end
    end
end)

-- [[ EVENTO: SUCESSO ]]
RegisterServerEvent("simple_desmanche:success")
AddEventHandler("simple_desmanche:success", function(netId)
    local source = source
    local user_id = vRP.getUserId(source)
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    
    local isNear = false
    for _, loc in pairs(Config.Locations) do
        if #(coords - loc) <= 20.0 then isNear = true break end
    end
    if not isNear then return end

    local sessionData = GetStateBagValue(source, "dismantling_vehicle")
    
    if user_id and sessionData then
        local model = sessionData.model
        local reward = math.floor(sessionData.price * Config.Percentage)

        if reward > 0 then
            vRP.execute("desmanche/set_dismantled", { user_id = user_id, vehicle = model })
            
            local entity = NetworkGetEntityFromNetworkId(netId)
            if DoesEntityExist(entity) then DeleteEntity(entity) end

            vRP.giveInventoryItem(user_id, Config.ItemName, reward, true)
            TriggerClientEvent("Notify", source, "sucesso", "Desmanche concluído!<br>Recebido: <b>$" .. vRP.format(reward) .. "</b>")
        end
        SetStateBagValue(source, "dismantling_vehicle", nil)
    end
end)

local serverStates = {}
function SetStateBagValue(src, key, val) serverStates[src] = serverStates[src] or {}; serverStates[src][key] = val end
function GetStateBagValue(src, key) return serverStates[src] and serverStates[src][key] or nil end