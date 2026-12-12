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
vRP = Proxy.getInterface("vRP")
MeuOvoEsquerdo = {}
Tunnel.bindInterface("Stripers", MeuOvoEsquerdo)

Citizen.CreateThread(
	function()
		vRP.prepare(
			"MeuOvoEsquerdo/dbStriper",
			[[
           CREATE TABLE IF NOT EXISTS `bjornstriper` (
		`Empresa` varchar(50) DEFAULT NULL,
		`Fundos` int(11) NOT NULL DEFAULT 0
            )
            COLLATE='utf8mb4_general_ci'
            ENGINE=InnoDB
            ;
        ]]
		)
		vRP.execute("MeuOvoEsquerdo/dbStriper")
	end
)

vRP.prepare("MeuOvoEsquerdo/addFundos", "INSERT IGNORE INTO BjornStriper(Empresa,fundos) VALUES(@Empresa,@fundos)")
vRP.prepare("MeuOvoEsquerdo/attFundos", "UPDATE BjornStriper SET fundos = @fundos WHERE empresa = @empresa")

vRP.prepare("MeuOvoEsquerdo/getFundos", "SELECT * FROM BjornStriper WHERE empresa = @empresa")

vRP.prepare("MeuOvoEsquerdo/puxarFundos", "SELECT * FROM BjornStriper")
-----------------------------------------------------------------------------------------------------------------------------------------
--[ FUNÇÃO DO WEBHOOK ]----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook, message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(
			webhook,
			function(err, text, headers)
			end,
			"POST",
			json.encode({content = message}),
			{["Content-Type"] = "application/json"}
		)
	end
end
-------------------------------------------------------
local usandosv = false
RegisterServerEvent("BjornStrip:Buy")
AddEventHandler(
	"BjornStrip:Buy",
	function()
		local source = source
		local Passport = vRP.getUserId(source)
		local pagamento = config.moneyparticular
		local porcentagempagamento = pagamento * config.porcentagemparticular

		if vRP.tryFullPayment(Passport, pagamento) then
			TriggerClientEvent("BjornStrip:lapdance", source)
			TriggerClientEvent("Notify", source, "sucesso", "Você pagou " .. pagamento .. " por uma dança particular!")
			MeuOvoEsquerdo.attDB(porcentagempagamento)
			usandosv = true
		else
			TriggerClientEvent("Notify", source, "negado", "Dinheiro insuficiente!")
		end
	end
)
function MeuOvoEsquerdo.checkperm()
	local source = source
	local Passport = vRP.getUserId(source)
	if vRP.hasPermission(Passport, config.permissao) then
		return true
	else
		return false
	end
end
function MeuOvoEsquerdo.pagarputa()
	local source = source
	local Passport = vRP.getUserId(source)
	local pagamento = config.moneydancarina
	local porcentagempagamento = pagamento * config.porcentagemdancarina
	if vRP.tryFullPayment(Passport, pagamento) then
		TriggerClientEvent("Notify", source, "sucesso", "Você deu 500 Reais para a dançarina!")
		MeuOvoEsquerdo.attDB(porcentagempagamento)
		return true
	else
		TriggerClientEvent("Notify", source, "negado", "Dinheiro insuficiente!")
		return false
	end
end
function MeuOvoEsquerdo.checkativo()
	if usandosv then
		return true
	else
		return false
	end
end
function MeuOvoEsquerdo.setativo()
	if usandosv then
		usandosv = false
	else
		usandosv = true
	end
end
function MeuOvoEsquerdo.attDB(porcentagempagamento)

	local orgs = vRP.query("MeuOvoEsquerdo/getFundos", {empresa = config.nomeempresa})

	if #orgs > 0 then
		local moneyFundos = orgs[1].Fundos
		local moneyOrg = moneyFundos + porcentagempagamento
		vRP.execute("MeuOvoEsquerdo/attFundos", {empresa = config.nomeempresa, fundos = parseInt(moneyOrg)})
		print("AW d")
	else
		vRP.execute("MeuOvoEsquerdo/addFundos", {empresa = config.nomeempresa, fundos = parseInt(porcentagempagamento)})
	end
end

function MeuOvoEsquerdo.saque()
	local source = source
	local Passport = vRP.getUserId(source)
	local organizacoes = vRP.query("MeuOvoEsquerdo/getFundos", {empresa = config.nomeempresa})
	local moneyFundos = organizacoes[1].Fundos
	local prompvalor = vRP.prompt(source, "QUANDTIDADE QUE DESEJA SACAR:  (SALDO ATUAL:" .. moneyFundos .. " )", "")
	local valorsaque = parseInt(prompvalor)
	if valorsaque >= 1 then
		local retirarmoney = moneyFundos - valorsaque
		vRP.execute("MeuOvoEsquerdo/attFundos", {empresa = config.nomeempresa, fundos = parseInt(retirarmoney)})

		if not config.dinheirosujo then
			vRP.giveMoney(Passport, parseInt(valorsaque))

			TriggerClientEvent(
				"Notify",
				source,
				"sucesso",
				"Você sacou R$" .. valorsaque .. " e o Saldo atual da empresa é " .. retirarmoney .. ""
			)
			SendWebhookMessage(
				config.logsaque,
				"```ini\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ NOVO SAQUE REALIZADO! ] \n\n\n[ ID ]: " ..
					Passport ..
						"\n[ SACOU ]: " ..
							valorsaque ..
								"\n[ SALDO ATUAL DA EMPRESA ]: R$" ..
									retirarmoney .. "  \n\n " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. "  \r```"
			)
		else
			vRP.giveInventoryItem(Passport, config.itemdinheirosujo, valorsaque)

			TriggerClientEvent(
				"Notify",
				source,
				"sucesso",
				"Você sacou R$" .. valorsaque .. " e o Saldo atual da empresa é " .. retirarmoney .. ""
			)
			SendWebhookMessage(
				config.logsaque,
				"```ini\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ NOVO SAQUE REALIZADO! ] \n\n\n[ ID ]: " ..
					Passport ..
						"\n[ SACOU ]: " ..
							valorsaque ..
								"  (Dinheiro Sujo)\n[ SALDO ATUAL DA EMPRESA ]: R$" ..
									retirarmoney .. "  \n\n " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. "  \r```"
			)
		end
		MeuOvoEsquerdo.setsaque()
	else
		MeuOvoEsquerdo.setsaque()
		TriggerClientEvent("Notify", source, "negado", "Quantidade invalida!")
	end
end

function MeuOvoEsquerdo.checksaque()
	if usandosaque then
		return true
	else
		return false
	end
end
function MeuOvoEsquerdo.setsaque()
	if usandosaque then
		usandosaque = false
	else
		usandosaque = true
	end
end
