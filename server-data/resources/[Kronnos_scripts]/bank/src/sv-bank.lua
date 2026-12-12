--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso bank: sv-bank.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

cRP = {}
Tunnel.bindInterface("bank",cRP)

-- QUERY CORRIGIDA: Agora busca APENAS os dados do usuário, e não do servidor inteiro.
vRP.prepare("vRP/Get_Transactions","SELECT * FROM bank WHERE receiver_identifier = @identifier OR sender_identifier = @identifier ORDER BY id DESC LIMIT 50")
vRP.prepare("vRP/Transactions",[[
	SELECT *, 
	DATE(date) = CURDATE() AS "day1", 
	DATE(date) = CURDATE() - INTERVAL 1 DAY AS "day2", 
	DATE(date) = CURDATE() - INTERVAL 2 DAY AS "day3", 
	DATE(date) = CURDATE() - INTERVAL 3 DAY AS "day4", 
	DATE(date) = CURDATE() - INTERVAL 4 DAY AS "day5", 
	DATE(date) = CURDATE() - INTERVAL 5 DAY AS "day6", 
	DATE(date) = CURDATE() - INTERVAL 6 DAY AS "day7" 
	FROM `bank` 
	WHERE (receiver_identifier = @identifier OR sender_identifier = @identifier) 
	AND DATE(date) >= CURDATE() - INTERVAL 7 DAY
]])

function cRP.GetPlayerInfo()
    local source = source
    local user_id = vRP.getUserId(source)
    if not user_id then return nil end
    local identity = vRP.getUserIdentity(user_id)
    
    local data = {
        playerName = identity.name .. " " .. identity.firstname,
        playerBankMoney = vRP.getBankMoney(user_id) or 0,
        walletMoney = vRP.getMoney(user_id) or 0
    }
    return data
end

function cRP.requestFines()
	local source = source
	local user_id = vRP.getUserId(source)
    if not user_id then return 0 end
	local value = vRP.getUData(user_id,"vRP:multas")
    if not value or value == "" then return 0 end
    return parseInt(value)
end

function cRP.finesPayment(id, price)
    local source = source
    local user_id = vRP.getUserId(source)
    local amount = parseInt(price)

    if user_id and amount > 0 then
        if vRP.getBankMoney(user_id) >= amount then
            vRP.setBankMoney(user_id, vRP.getBankMoney(user_id) - amount)
            vRP.setUData(user_id, "vRP:multas", 0) 
            TriggerClientEvent("Notify", source, "sucesso", "Você pagou $"..amount.." em multas.", 5000)
            TriggerClientEvent('bank:updateFines', source, vRP.getBankMoney(user_id), vRP.getMoney(user_id))
        else
            TriggerClientEvent("Notify", source, "negado", "Dinheiro insuficiente no banco.", 5000)
        end
    end
end

RegisterServerEvent("bank:DepositMoney")
AddEventHandler("bank:DepositMoney", function(amount)
	local source = source
	local user_id = vRP.getUserId(source)
    if not user_id or amount <= 0 then return end

	if vRP.tryPayment(user_id, amount) then
		vRP.giveBankMoney(user_id, amount)
		TriggerEvent('bank:AddDepositTransaction', amount, source)
		TriggerClientEvent('bank:updateTransactions', source, vRP.getBankMoney(user_id), vRP.getMoney(user_id))
		TriggerClientEvent('Notify', source, "sucesso", "Você depositou $"..amount, 5000)
	else
		TriggerClientEvent('Notify', source, "negado", "Dinheiro insuficiente na carteira.", 5000)
	end
end)

RegisterServerEvent("bank:WithdrawMoney")
AddEventHandler("bank:WithdrawMoney", function(amount)
	local source = source
	local user_id = vRP.getUserId(source)
    if not user_id or amount <= 0 then return end

	if vRP.tryWithdraw(user_id,amount) then
		TriggerEvent('bank:AddWithdrawTransaction', amount, source)
		TriggerClientEvent('bank:updateTransactions', source, vRP.getBankMoney(user_id), vRP.getMoney(user_id))
		TriggerClientEvent('Notify', source, "sucesso", "Você sacou $"..amount, 5000)
	else
		TriggerClientEvent('Notify', source, "negado", "Dinheiro insuficiente no banco.", 5000)
	end
end)

RegisterServerEvent("bank:TransferMoney")
AddEventHandler("bank:TransferMoney", function(amount, nuser_id)
    local source = source
    local user_id = vRP.getUserId(source)
    nuser_id = parseInt(nuser_id)
    
    if not user_id or not nuser_id or amount <= 0 then return end

	local identity = vRP.getUserIdentity(user_id)
    if user_id ~= nuser_id then
        if vRP.tryWithdraw(user_id, amount) then
            vRP.giveBankMoney(nuser_id, amount)
            
            local targetSource = vRP.getUserSource(nuser_id)
            if targetSource then
                local identity2 = vRP.getUserIdentity(nuser_id)
                TriggerClientEvent('bank:updateTransactions', targetSource, vRP.getBankMoney(nuser_id), vRP.getMoney(nuser_id))
                TriggerClientEvent('Notify', targetSource, "sucesso", "Transferência recebida de $"..amount, 5000)
            end
            
            TriggerEvent('bank:AddTransferTransaction', amount, nuser_id, source)
            TriggerClientEvent('bank:updateTransactions', source, vRP.getBankMoney(user_id), vRP.getMoney(user_id))
            TriggerClientEvent('Notify', source, "sucesso", "Você transferiu $"..amount.." para o ID "..nuser_id, 5000)
        else
            TriggerClientEvent('Notify', source, "negado", "Dinheiro insuficiente no banco.", 5000)
        end
    else
        TriggerClientEvent('Notify', source, "negado", "Você não pode transferir para si mesmo.", 5000)
    end
end)

function cRP.GetOverviewTransactions()
	local source = source
	local user_id = vRP.getUserId(source)
	local playerIdentifier = tostring(user_id)
	
	local allDays = {}
	local income = 0
	local outcome = 0
	local day_totals = {0, 0, 0, 0, 0, 0, 0}

	local result = vRP.query("vRP/Get_Transactions", { identifier = playerIdentifier })
	local result2 = vRP.query("vRP/Transactions", { identifier = playerIdentifier })

	for _, v in pairs(result2) do
		local type = v.type
		local val = tonumber(v.value) or 0
        local isIncome = (type == "deposit" or (type == "transfer" and tostring(v.receiver_identifier) == playerIdentifier) or type == "salary")
        
        for i=1, 7 do
            if v["day"..i] == 1 then
                if isIncome then
                    day_totals[i] = day_totals[i] + val
                    income = income + val
                else
                    day_totals[i] = day_totals[i] - val
                    outcome = outcome + val -- Registrado como saída total
                end
            end
        end
	end

    for i=1, 7 do table.insert(allDays, day_totals[i]) end
	table.insert(allDays, income)
	table.insert(allDays, outcome)

	return result, playerIdentifier, allDays
end

RegisterServerEvent("bank:AddDepositTransaction")
AddEventHandler("bank:AddDepositTransaction", function(amount, source_)
	local user_id = vRP.getUserId(source_)
	local identity = vRP.getUserIdentity(user_id)
	MySQL.Async.execute('INSERT INTO bank (receiver_identifier, receiver_name, sender_identifier, sender_name, date, value, type) VALUES (@id, @name, @sid, @sname, CURRENT_TIMESTAMP(), @val, @type)', {
		['@id'] = 'bank', ['@name'] = 'Caixa Eletrônico', ['@sid'] = tostring(user_id), ['@sname'] = identity.name, ['@val'] = amount, ['@type'] = 'deposit'
	})
end)

RegisterServerEvent("bank:AddWithdrawTransaction")
AddEventHandler("bank:AddWithdrawTransaction", function(amount, source_)
	local user_id = vRP.getUserId(source_)
	local identity = vRP.getUserIdentity(user_id)
	MySQL.Async.execute('INSERT INTO bank (receiver_identifier, receiver_name, sender_identifier, sender_name, date, value, type) VALUES (@id, @name, @sid, @sname, CURRENT_TIMESTAMP(), @val, @type)', {
		['@id'] = tostring(user_id), ['@name'] = identity.name, ['@sid'] = 'bank', ['@sname'] = 'Caixa Eletrônico', ['@val'] = amount, ['@type'] = 'withdraw'
	})
end)

RegisterServerEvent("bank:AddTransferTransaction")
AddEventHandler("bank:AddTransferTransaction", function(amount, xTarget, source_)
	local user_id = vRP.getUserId(source_)
	local identity = vRP.getUserIdentity(user_id)
	local identity2 = vRP.getUserIdentity(xTarget)
	MySQL.Async.execute('INSERT INTO bank (receiver_identifier, receiver_name, sender_identifier, sender_name, date, value, type) VALUES (@id, @name, @sid, @sname, CURRENT_TIMESTAMP(), @val, @type)', {
		['@id'] = tostring(xTarget), ['@name'] = identity2.name, ['@sid'] = tostring(user_id), ['@sname'] = identity.name, ['@val'] = amount, ['@type'] = 'transfer'
	})
end)