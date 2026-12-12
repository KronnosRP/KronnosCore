--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_Arsenal: server.lua.

==========================================================
]]
if not _PerformHttpRequestWrapperAdded then
    _PerformHttpRequestWrapperAdded = true
    local _original_PerformHttpRequest = PerformHttpRequest
    PerformHttpRequest = function(url, cb, method, data, headers)
        if type(url) ~= "string" or url == "" or url == "none" then return end
        return _original_PerformHttpRequest(url, cb, method, data, headers)
    end
end
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vRPclient = Tunnel.getInterface("vRP")
local cooldowns = {}

-- Sistema nativo de Webhook
local function SendDiscordLog(title, message, color)
    if ArmoryConfig.Webhook == "" or ArmoryConfig.Webhook == "SEU_WEBHOOK_AQUI" then return end
    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color,
            ["footer"] = { ["text"] = "KronnosCore - " .. os.date("%d/%m/%Y %H:%M:%S") }
        }
    }
    PerformHttpRequest(ArmoryConfig.Webhook, function(err, text, headers) end, 'POST', json.encode({embeds = embed}), { ['Content-Type'] = 'application/json' })
end

local function notify(source, kind, message)
    TriggerClientEvent("Notify", source, kind, message, 5000)
end

local function isNearArmory(source)
    local ped = GetPlayerPed(source)
    if ped <= 0 then return false end
    local coords = GetEntityCoords(ped)
    for _, location in ipairs(ArmoryConfig.Locations) do
        if #(coords - location) <= ArmoryConfig.Distance then return true end
    end
    return false
end

local function hasLoadoutPermission(userId, loadout)
    if loadout.permission and vRP.hasPermission(userId, loadout.permission) then return true end
    for _, permission in ipairs(loadout.permissions or {}) do
        if vRP.hasPermission(userId, permission) then return true end
    end
    return false
end

-- Eventos Protegidos via KronnosGuard
CreateThread(function()
    while GetResourceState("kronnos_guard") ~= "started" do Wait(500) end
    


    -- EQUIPAR ARMAMENTO (Eventos Nativos)
    RegisterNetEvent("kronnos_armory:request")
    AddEventHandler("kronnos_armory:request", function(payload)
        local source = source
        
        -- Verifica se o payload existe
        if type(payload) ~= "table" or not payload.index then
            return
        end

        -- Verifica distancia
        if not isNearArmory(source) then
            notify(source, "negado", "Você não está no arsenal.")
            return
        end
        
        local userId = vRP.getUserId(source)
        local loadout = ArmoryConfig.Loadouts[payload.index]
        if not userId or not loadout then 
            return 
        end

        if not hasLoadoutPermission(userId, loadout) then
            notify(source, "negado", "Sua patente não possui acesso a este kit.")
            return
        end

        local now = os.time()
        if cooldowns[source] and now - cooldowns[source] < ArmoryConfig.CooldownSeconds then
            notify(source, "negado", "Aguarde o cooldown antes de retirar outro kit.")
            return
        end
        cooldowns[source] = now

        local weapons = {}

        for _, wepData in ipairs(loadout.weapons) do
            -- Tenta registrar no KronnosGuard (se falhar nao impede o resto)
            pcall(function() exports.kronnos_guard:RegisterLegalWeaponGive(source, wepData.spawn, "police_armory", 15) end)
            
            -- Tenta dar o item no formato vRPex/Creative (wbody| e wammo|)
            pcall(function()
                vRP.giveInventoryItem(userId, "wbody|"..wepData.spawn, 1, true)
                if wepData.ammo and wepData.ammo > 0 then
                    vRP.giveInventoryItem(userId, "wammo|"..wepData.spawn, wepData.ammo, true)
                end
            end)
            
            -- Tenta dar no formato vRP clássico
            pcall(function()
                vRP.giveInventoryItem(userId, wepData.spawn, 1, true)
                if wepData.ammo and wepData.ammo > 0 then
                    vRP.giveInventoryItem(userId, "muni_"..wepData.spawn, wepData.ammo, true)
                end
            end)

            -- Prepara a tabela de armas para forçar nas mãos do jogador
            weapons[wepData.spawn] = { ammo = wepData.ammo or 250 }
        end
        
        -- Aplica Colete
        local armorAmount = loadout.armor or 0
        if armorAmount > 0 then
            pcall(function() vRPclient.setArmour(source, {armorAmount}) end)
            pcall(function() vRPclient.setArmour(source, armorAmount) end)
        end

        -- EQUIPA NA MÃO: Envia a tabela de armas para o client forçar o equipamento imediato
        TriggerClientEvent("kronnos_armory:forceEquip", source, weapons, armorAmount)

        vRP.sendLog("ARSENAL_POLICIAL", ("ID %s retirou o kit %s."):format(userId, loadout.name))
        notify(source, "sucesso", "Kit " .. loadout.name .. " equipado com munição!")
    end)

    -- DEVOLVER ARMAMENTO
    RegisterNetEvent("kronnos_armory:returnWeapons")
    AddEventHandler("kronnos_armory:returnWeapons", function()
        local source = source
        if not isNearArmory(source) then
            notify(source, "negado", "Você não está no arsenal.")
            return
        end

        local userId = vRP.getUserId(source)
        if not userId then return end

        -- Aciona o client enviando tabela vazia para limpar armas e zerar colete
        TriggerClientEvent("kronnos_armory:forceEquip", source, {}, 0)
        
        SendDiscordLog("🛡️ Arsenal Devolvido", "**Policial ID:** "..userId.."\nArmamento e colete devolvidos.", 15158332)
        notify(source, "sucesso", "Armamento e colete devolvidos à corporação.")
    end)
end)

AddEventHandler("playerDropped", function()
    cooldowns[source] = nil
end)