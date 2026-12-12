--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_pausemenu: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

RegisterServerEvent("kronnos_pausemenu:getData")
AddEventHandler("kronnos_pausemenu:getData", function()
    local source = source
    local user_id = vRP.getUserId(source)

    if user_id then
        -- 1. IDENTIDADE
        local identity = vRP.getUserIdentity(user_id)
        local fullName = "Indigente"
        if identity then
            fullName = identity.name .. " " .. identity.firstname
        end
        
        -- 2. DINHEIRO (Lógica Tripla)
        local money = vRP.getMoney(user_id)
        if not money or money == 0 then
            money = vRP.getInventoryItemAmount(user_id, "dinheiro") 
        end
        if not money or money == 0 then
            money = vRP.getInventoryItemAmount(user_id, "dollars")
        end
        
        -- 3. BANCO
        local bank = vRP.getBankMoney(user_id)
        
        -- 4. EMPREGO
        local job = "Desempregado"
        local user_groups = vRP.getUserGroups(user_id)
        
        if user_groups then
            for k,v in pairs(user_groups) do
                if k ~= "user" and k ~= "banned" and k ~= "whitelisted" and k ~= "admin" and k ~= "platinum" then
                    job = k
                    break
                end
            end
        end

        job = job:gsub("^%l", string.upper)

        local data = {
            name = fullName,
            id = user_id,
            job = job,
            money = vRP.format(parseInt(money or 0)),
            bank = vRP.format(parseInt(bank or 0)),
            ping = GetPlayerPing(source)
        }
        
        TriggerClientEvent("kronnos_pausemenu:updateData", source, data)
    end
end)

RegisterServerEvent("kronnos_pausemenu:quit")
AddEventHandler("kronnos_pausemenu:quit", function()
    local source = source
    DropPlayer(source, "Saiu via Menu Principal")
end)