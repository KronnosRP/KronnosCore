--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_drugs: server.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")


local activeCrafting = {} -- Tabela para impedir anti-dupe/spam

-- Função auxiliar para checar itens
local function hasItems(user_id, ingredients)
    for _, v in pairs(ingredients) do
        if vRP.getInventoryItemAmount(user_id, v.item) < v.amount then
            return false
        end
    end
    return true
end

-- Evento para abrir a NUI
RegisterNetEvent("ks_drugs:requestMenu")
AddEventHandler("ks_drugs:requestMenu", function()
    local source = source
    local user_id = vRP.getUserId(source)
    if not user_id then return end

    local allowedDrugs = {}

    -- Filtra quais drogas esse jogador pode ver baseado na permissão
    for k, v in pairs(Config.Drugs) do
        if vRP.hasPermission(user_id, v.permission) then
            allowedDrugs[k] = v
        end
    end

    -- Se não tiver permissão para nada, avisa
    local count = 0
    for _ in pairs(allowedDrugs) do count = count + 1 end

    if count > 0 then
        TriggerClientEvent("ks_drugs:openNUI", source, allowedDrugs)
    else
        TriggerClientEvent("Notify", source, "negado", "Você não tem conhecimento para usar esta mesa.")
    end
end)

-- Evento de Produção
RegisterNetEvent("ks_drugs:craftItem")
AddEventHandler("ks_drugs:craftItem", function(drugId)
    local source = source
    local user_id = vRP.getUserId(source)
    local drug = Config.Drugs[drugId]

    if not user_id or not drug then return end
    if activeCrafting[user_id] then return end -- Anti-spam

    -- 1. Verificação de Segurança (Permissão e Distância)
    if not vRP.hasPermission(user_id, drug.permission) then
        TriggerClientEvent("Notify", source, "negado", "Tentativa de exploit detectada.")
        return 
    end

    -- 2. Verificação de Itens
    if hasItems(user_id, drug.ingredients) then
        activeCrafting[user_id] = true
        
        -- Inicia o processo no Client (animação e progress bar)
        TriggerClientEvent("ks_drugs:startAnimation", source, drug.time, drug.animation)
        TriggerClientEvent("progress", source, drug.time, "Produzindo "..drug.label)
        
        -- Aguarda o tempo (Server-side wait)
        SetTimeout(drug.time, function()
            -- Re-checa se o player ainda está conectado e tem itens (caso tenha dropado no chão durante o tempo)
            if vRP.getUserId(source) and hasItems(user_id, drug.ingredients) and activeCrafting[user_id] then
                
                -- Consome itens
                for _, v in pairs(drug.ingredients) do
                    vRP.tryGetInventoryItem(user_id, v.item, v.amount)
                end
                
                -- Entrega recompensa
                vRP.giveInventoryItem(user_id, drug.reward.item, drug.reward.amount)
                TriggerClientEvent("Notify", source, "sucesso", "Você produziu "..drug.reward.amount.."x "..drug.label)
            else
                TriggerClientEvent("Notify", source, "negado", "Produção cancelada ou itens insuficientes.")
            end
            
            activeCrafting[user_id] = nil
        end)
    else
        TriggerClientEvent("Notify", source, "negado", "Ingredientes insuficientes.")
    end
end)

-- Cancela se o jogador sair
AddEventHandler("vRP:playerLeave", function(user_id, source)
    if activeCrafting[user_id] then activeCrafting[user_id] = nil end
end)