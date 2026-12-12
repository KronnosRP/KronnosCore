--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_lavagem: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

-- Evento para checar saldo e mandar abrir a NUI
RegisterServerEvent("kronnos_lavagem:solicitarAbertura")
AddEventHandler("kronnos_lavagem:solicitarAbertura", function()
    local source = source
    local user_id = vRP.getUserId(source)
    
    if user_id then
        -- 1. Verifica Permissão
        if Config.Permissao and not vRP.hasPermission(user_id, Config.Permissao) then
            TriggerClientEvent("Notify", source, "negado", Config.Lang.sem_perm)
            return
        end
        
        -- 2. Verifica Saldo
        local amount = vRP.getInventoryItemAmount(user_id, Config.ItemSujo) or 0
        
        -- DEBUG VISUAL NO CONSOLE
        print("^2[Kronnos Lavagem] ID: "..user_id.." solicitou abertura. Dinheiro Sujo: "..amount.."^0")

        -- 3. Manda abrir a NUI no cliente (Força bruta)
        TriggerClientEvent("kronnos_lavagem:abrirNUI", source, amount)
    end
end)

RegisterServerEvent("kronnos_lavagem:processar")
AddEventHandler("kronnos_lavagem:processar", function(valorEnviado)
    local source = source
    local user_id = vRP.getUserId(source)
    if not user_id then return end
    
    local valor = math.floor(tonumber(valorEnviado) or 0)

    -- Validação Mínima
    if valor < Config.Minimo then
        TriggerClientEvent("Notify", source, "negado", string.format(Config.Lang.erro_min, Config.Minimo))
        return
    end

    local userAmount = vRP.getInventoryItemAmount(user_id, Config.ItemSujo)

    if userAmount >= valor then
        local taxaValor = math.floor(valor * Config.Taxa)
        local valorFinal = valor - taxaValor

        if vRP.tryGetInventoryItem(user_id, Config.ItemSujo, valor) then
            vRP.giveMoney(user_id, valorFinal)
            TriggerClientEvent("Notify", source, "sucesso", string.format(Config.Lang.sucesso, vRP.format(valorFinal), vRP.format(taxaValor)))
            
            -- Log (Função simplificada)
            print("^2[Lavagem] ID "..user_id.." lavou "..valor.."^0")
        else
            TriggerClientEvent("Notify", source, "negado", Config.Lang.erro_qtd)
        end
    else
        TriggerClientEvent("Notify", source, "negado", Config.Lang.erro_qtd)
    end
end)