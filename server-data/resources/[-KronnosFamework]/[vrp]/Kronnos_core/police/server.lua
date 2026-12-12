--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_core: server.lua.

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
local _ENV = setmetatable({ config = KronnosCorePoliceConfig }, { __index = _G })

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local Tools = module("vrp", "lib/Tools")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local func = exports["vrp"]

vCLIENT = Tunnel.getInterface("vrp_policia")

local idgens = Tools.newIDGenerator()
src = {}
Tunnel.bindInterface("vrp_policia", src)


local nationcfg = module("vrp","cfg/nationcfg")

local pick = {}
local pickTime = {}
local blips = {}
local webhookpoliciaapreendidos =
    "https:///929924230009733131/k1Jhqme4Of7IHkwNdNgeNOU_fRy4APObDBCFGFeIRwyVv7nYa9CeqdePBRi8nfPpq8lU"

function SendWebhookMessage(webhook, message)
    if webhook ~= nil and webhook ~= "" then
        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST',
                           json.encode({content = message}),
                           {['Content-Type'] = 'application/json'})
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TOOGLE
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterCommand('toogle',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	  -- RECRUTA --------------------------------------------------------------------------------------------------------------------------
	if vRP.hasPermission(user_id,"recruta.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaRecruta")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[RECRUTA]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)

	elseif vRP.hasPermission(user_id,"recruta.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Recruta")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[RECRUTA]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- SOLDADO --------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"soldado.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaSoldado")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[SOLDADO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	
	elseif vRP.hasPermission(user_id,"soldado.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Soldado")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[SOLDADO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- SARGENTO -------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"sargento.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaSargento")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[SARGENTO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	
	elseif vRP.hasPermission(user_id,"sargento.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Sargento")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[SARGENTO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- TENENTE -------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"tenente.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaTenente")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[TENENTE]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	
	elseif vRP.hasPermission(user_id,"tenente.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Tenente")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[TENENTE]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- CAPITÃO -------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"capitao.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaCapitão")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[CAPITAO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	
	elseif vRP.hasPermission(user_id,"capitao.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Capitão")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[CAPITAO]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- TENENTE CORONEL -------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"tencoronel.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaTenCoronel")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[TEN. CORONEL]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	elseif vRP.hasPermission(user_id,"tencoronel.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"TenCoronel")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[TEN. CORONEL]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  -- CORONEL -------------------------------------------------------------------------------------------------------------------------
    elseif vRP.hasPermission(user_id,"coronel.servico") then
		TriggerEvent('eblips:remove',source)
		vRP.addUserGroup(user_id,"PaisanaCoronel")
		vRPclient.setArmour(source,0)
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
		SendWebhookMessage(webhookponto,"```prolog\n[CORONEL]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → SAIU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		TriggerClientEvent('desligarRadios',source)
	
	elseif vRP.hasPermission(user_id,"coronel.folga") then
		TriggerEvent('eblips:add',{ name = "Policial", src = source, color = 47 })
		vRP.addUserGroup(user_id,"Coronel")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
		SendWebhookMessage(webhookponto,"```prolog\n[CORONEL]: » "..user_id.." "..identity.name.." "..identity.firstname.." \n[PONTO]: → ENTROU "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
	  -------------------------------------------------------------------------------------------------------------------------------------
	  	elseif vRP.hasPermission(user_id,"cabo.permissao") then
		vRP.addUserGroup(user_id,"PaisanaCabo")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
	elseif vRP.hasPermission(user_id,"paisanacabo.permissao") then
		vRP.addUserGroup(user_id,"Cabo")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-------------------------------------------------------------------------------------------------------------------------------------
		  	elseif vRP.hasPermission(user_id,"major.permissao") then
		vRP.addUserGroup(user_id,"PaisanaMajor")
        TriggerEvent("blipsystem:serviceExit",source)
		vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
	elseif vRP.hasPermission(user_id,"paisanamajor.permissao") then
		vRP.addUserGroup(user_id,"Major")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-------------------------------------------------------------------------------------------------------------------------------------
			  	elseif vRP.hasPermission(user_id,"subcomando.permissao") then
		vRP.addUserGroup(user_id,"PaisanaSubComando")
        TriggerEvent("blipsystem:serviceExit",source)
		vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
	elseif vRP.hasPermission(user_id,"paisanasubcomando.permissao") then
		vRP.addUserGroup(user_id,"SubComando")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-------------------------------------------------------------------------------------------------------------------------------------
				  	elseif vRP.hasPermission(user_id,"subtenente.permissao") then
		vRP.addUserGroup(user_id,"PaisanaSubTenente")
        TriggerEvent("blipsystem:serviceExit",source)
		vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
		TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
	elseif vRP.hasPermission(user_id,"paisanasubtenente.permissao") then
		vRP.addUserGroup(user_id,"SubTenente")
        TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-------------------------------------------------------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"aspirante.permissao") then
	vRP.addUserGroup(user_id,"PaisanaAspirante")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaaspirante.permissao") then
	vRP.addUserGroup(user_id,"Aspirante")
    TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-------------------------------------------------------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"comandantegeral.permissao") then
	vRP.addUserGroup(user_id,"PaisanaComandanteGeral")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanacomandantegeral.permissao") then
	vRP.addUserGroup(user_id,"ComandanteGeral")
    TriggerEvent("blipsystem:serviceEnter",source,"Policia",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-------------------------------------------------------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"escrivao.permissao") then
	vRP.addUserGroup(user_id,"PaisanaEscrivao")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaescrivao.permissao") then
	vRP.addUserGroup(user_id,"Escrivao")
    TriggerEvent("blipsystem:serviceEnter",source,"PoliciaCivil",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-------------------------------------------------------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"delegadopc.permissao") then
	vRP.addUserGroup(user_id,"PaisanaDelegadoPC")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanadelegadopc.permissao") then
	vRP.addUserGroup(user_id,"DelegadoPC")
    TriggerEvent("blipsystem:serviceEnter",source,"PoliciaCivil",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"investigador.permissao") then
	vRP.addUserGroup(user_id,"PaisanaInvestigador")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanainvestigador.permissao") then
	vRP.addUserGroup(user_id,"Investigador")
    TriggerEvent("blipsystem:serviceEnter",source,"PoliciaCivil",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"prfterceiraclasse.permissao") then
	vRP.addUserGroup(user_id,"PaisanaPRFTerceiraClasse")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaprfterceiraclasse.permissao") then
	vRP.addUserGroup(user_id,"PRFTerceiraClasse")
    TriggerEvent("blipsystem:serviceEnter",source,"PRF",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"prfsegundaclasse.permissao") then
	vRP.addUserGroup(user_id,"PaisanaPRFSegundaClasse")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaprfsegundaclasse.permissao") then
	vRP.addUserGroup(user_id,"PRFSegundaClasse")
    TriggerEvent("blipsystem:serviceEnter",source,"PRF",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"prfprimeiraclasse.permissao") then
	vRP.addUserGroup(user_id,"PaisanaPRFPrimeiraClasse")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaprfprimeiraclasse.permissao") then
	vRP.addUserGroup(user_id,"PRFPrimeiraClasse")
    TriggerEvent("blipsystem:serviceEnter",source,"PRF",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"prfespecial.permissao") then
	vRP.addUserGroup(user_id,"PaisanaPRFEspecial")
    TriggerEvent("blipsystem:serviceExit",source)
	vRPclient.setArmour(source,0)
		TriggerClientEvent('limparArmas',source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	TriggerClientEvent("Notify",source,"aviso","Suas armas foram desequipadas.")
elseif vRP.hasPermission(user_id,"paisanaprfespecial.permissao") then
	vRP.addUserGroup(user_id,"PRFEspecial")
    TriggerEvent("blipsystem:serviceEnter",source,"PRF",77)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
---------------------------------------------------------------------------------------
	-------- Hospital
	----------------------------------------------------------------------------------------------------------------------------

				  	elseif vRP.hasPermission(user_id,"enfermeirohp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaEnfermeiroHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanaenfermeirohp.permissao") then
		vRP.addUserGroup(user_id,"EnfermeiroHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-----------------------------------------------------------------------------------------------------------------------------------
				  	elseif vRP.hasPermission(user_id,"paramedicohp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaParamedicoHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanaparamedicohp.permissao") then
		vRP.addUserGroup(user_id,"ParamedicoHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	----------------------------------------------------------------------------------------------------------------------------------
	elseif vRP.hasPermission(user_id,"medicohp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaMedicoHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanamedicohp.permissao") then
		vRP.addUserGroup(user_id,"MedicoHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	----------------------------------------------------------------------------------------------------------------------------------	
	elseif vRP.hasPermission(user_id,"medicochefehp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaMedicoChefeHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanamedicochefehp.permissao") then
		vRP.addUserGroup(user_id,"MedicoChefeHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	---------------------------------------------------------------------------------------------------------------------------------- 
	elseif vRP.hasPermission(user_id,"diretorhp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaDiretorHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanadiretorhp.permissao") then
		vRP.addUserGroup(user_id,"DiretorHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	----------------------------------------------------------------------------------------------------------------------------------
	elseif vRP.hasPermission(user_id,"vicediretorhp.permissao") then
		vRP.addUserGroup(user_id,"PaisanaViceDiretorHP")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanavicediretorhp.permissao") then
		vRP.addUserGroup(user_id,"ViceDiretorHP")
        TriggerEvent("blipsystem:serviceEnter",source,"Medico",37)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	----------------------------------------------------------------------------------------------------------------------------------

	--------------------------------------------------------------------------------------------------------------------------------
	-------------------- Mecanica 
	--------------------------------------------------------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"liderls.permissao") then
		vRP.addUserGroup(user_id,"PaisanaLiderLS")
        TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
	elseif vRP.hasPermission(user_id,"paisanaliderls.permissao") then
		vRP.addUserGroup(user_id,"LiderLS")
        TriggerEvent("blipsystem:serviceEnter",source,"Mecanico",47)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
	-----------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"viceliderls.permissao") then
	vRP.addUserGroup(user_id,"PaisanaViceLiderLS")
    TriggerEvent("blipsystem:serviceExit",source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
elseif vRP.hasPermission(user_id,"paisanaviceliderls.permissao") then
	vRP.addUserGroup(user_id,"ViceLiderLS")
    TriggerEvent("blipsystem:serviceEnter",source,"Mecanico",47)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-----------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"gerentels.permissao") then
	vRP.addUserGroup(user_id,"PaisanaGerenteLS")
    TriggerEvent("blipsystem:serviceExit",source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
elseif vRP.hasPermission(user_id,"paisanagerentels.permissao") then
	vRP.addUserGroup(user_id,"GerenteLS")
    TriggerEvent("blipsystem:serviceEnter",source,"Mecanico",47)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-----------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"tunagemls.permissao") then
	vRP.addUserGroup(user_id,"PaisanaTunagemLS")
    TriggerEvent("blipsystem:serviceExit",source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
elseif vRP.hasPermission(user_id,"paisanatunagemls.permissao") then
	vRP.addUserGroup(user_id,"TunagemLS")
    TriggerEvent("blipsystem:serviceEnter",source,"Mecanico",47)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-----------------------------------------------------------------------------------
elseif vRP.hasPermission(user_id,"reparols.permissao") then
	vRP.addUserGroup(user_id,"PaisanaReparoLS")
    TriggerEvent("blipsystem:serviceExit",source)
	TriggerClientEvent("Notify",source,"aviso","Você saiu de serviço.")
elseif vRP.hasPermission(user_id,"paisanareparols.permissao") then
	vRP.addUserGroup(user_id,"ReparoLS")
    TriggerEvent("blipsystem:serviceEnter",source,"Mecanico",47)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.")
-----------------------------------------------------------------------------------
	end
end)

RegisterCommand('placa', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "administrador.permissao") or
        vRP.hasPermission(user_id, "policia.permissao") then
        if args[1] then
            local user_id = vRP.getUserByRegistration(args[1])
            if user_id then
                local identity = vRP.getUserIdentity(user_id)
                if identity then
                    vRPclient.playSound(source, "Event_Message_Purple",
                                        "GTAO_FM_Events_Soundset")
                    TriggerClientEvent('chatMessage', source, "911",{64, 64, 255},
                                       "^1Passaporte: ^0" .. identity.user_id ..
                                           "   ^2|   ^1Placa: ^0" ..
                                           identity.registration ..
                                           "   ^2|   ^1Proprietário: ^0" ..
                                           identity.name .. " " ..
                                           identity.firstname ..
                                           "   ^2|   ^1Idade: ^0" ..
                                           identity.age ..
                                           " anos   ^2|   ^1Telefone: ^0" ..
                                           identity.phone)
                end
            else
                TriggerClientEvent("Notify", source, "aviso",
                                   "Placa inválida ou veículo de americano.")
            end
        else
            local vehicle, vnetid, placa, vname, lock, banned =
                vRPclient.vehList(source, 7)
--				print("placa "..tostring(placa))
            local placa_user = vRP.getUserByRegistration(placa)
            if placa then
                if placa_user then
                    local identity = vRP.getUserIdentity(placa_user)
                    if identity then
                        
                        local vehicleName = nationcfg.getVehicleModel(vname)
                      
                        vRPclient.playSound(source, "Event_Message_Purple",
                                            "GTAO_FM_Events_Soundset")
                        TriggerClientEvent('chatMessage', source, "911",
                                           {64, 64, 255},
                                           "^1Passaporte: ^0" ..identity.user_id ..                               
                                               "   ^2|   ^1Placa: ^0" ..
                                               identity.registration ..
                                               "   ^2|   ^1Proprietário: ^0" ..
                                               identity.name .. " " ..
                                               identity.firstname ..
                                               "   ^2|   ^1Modelo: ^0" ..
                                               vehicleName ..
                                               "   ^2|   ^1Idade: ^0" ..
                                               identity.age ..
                                               " anos   ^2|   ^1Telefone: ^0" ..
                                               identity.phone)
                    end
                else
                    TriggerClientEvent("Notify", source, "aviso",
                                       "Placa inválida ou veículo de americano.")
                end
            end
        end
    end
end)

local policia = {}
RegisterCommand('p', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    local uplayer = vRP.getUserSource(user_id)
    local identity = vRP.getUserIdentity(user_id)
    local x, y, z = vRPclient.getPosition(source)
    if vRPclient.getHealth(source) > 100 then
        if vRP.hasPermission(user_id, "policia.permissao") then
            local soldado = vRP.getUsersByPermission("policia.permissao")
            for l, w in pairs(soldado) do
                local player = vRP.getUserSource(parseInt(w))
                if player and player ~= uplayer then
                    async(function()
                        local id = idgens:gen()
                        policia[id] = vRPclient.addBlip(player, x, y, z, 153,
                                                        84,
                                                        "Localização de " ..
                                                            identity.name .. " " ..
                                                            identity.firstname,
                                                        0.8, false)
                        TriggerClientEvent("NotifyPush", player, {
                            code = "QRU",
                            time = os.date("%H:%M"),
                            title = "Localização recebida de <b>" ..
                                identity.name .. " " .. identity.firstname ..
                                "</b>.",
                            x = x,
                            y = y,
                            z = z,
                            rgba = {75, 100, 160, 1}
                        })
                         TriggerClientEvent("Notify",player,"aviso","Localização recebida de <b>"..identity.name.." "..identity.firstname.."</b>.")
                        vRPclient._playSound(player, "Out_Of_Bounds_Timer",
                                             "DLC_HEISTS_GENERAL_FRONTEND_SOUNDS")
                        SetTimeout(60000, function()
                            vRPclient.removeBlip(player, policia[id])
                            idgens:free(id)
                        end)
                    end)
                end
            end
            TriggerClientEvent("Notify", source, "sucesso",
                               "Localização enviada com sucesso.")
            vRPclient.playSound(source, "Event_Message_Purple",
                                "GTAO_FM_Events_Soundset")
        end
    end
end)

RegisterCommand('paytow', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 2)
        if nplayer then
            local nuser_id = vRP.getUserId(nplayer)
            if nuser_id then
                vRP.giveMoney(nuser_id, 200)
                vRPclient._playAnim(source, true,
                                    {{"mp_common", "givetake1_a"}}, false)
                vRPclient._playAnim(nplayer, true,
                                    {{"mp_common", "givetake1_a"}}, false)
                TriggerClientEvent("Notify", source, "sucesso",
                                   "Efetuou o pagamento pelo serviço do mecânico.")
                TriggerClientEvent("Notify", nplayer, "sucesso",
                                   "Recebeu <b>$200 reais</b> pelo serviço de mecânico.")
            end
        end
    end
end)

RegisterCommand('multar',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"policia.permissao") then
		local id = vRP.prompt(source,"Passaporte:","")
		local valor = vRP.prompt(source,"Valor:","")
		local motivo = vRP.prompt(source,"Motivo:","")
		if id == "" or valor == "" or motivo == "" then
			return
		end
		local value = vRP.getUData(parseInt(id),"vRP:multas")
		local multas = json.decode(value) or 0
		vRP.setUData(parseInt(id),"vRP:multas",json.encode(parseInt(multas)+parseInt(valor)))
		local oficialid = vRP.getUserIdentity(user_id)
		local identity = vRP.getUserIdentity(parseInt(id))
		local nplayer = vRP.getUserSource(parseInt(id))

		randmoney = math.random(90,150)
		vRP.giveMoney(user_id,parseInt(randmoney))
		TriggerClientEvent("Notify",source,"sucesso","Multa aplicada com sucesso.")
		TriggerClientEvent("Notify",source,"aviso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais</b> de bonificação.")
		TriggerClientEvent("Notify",nplayer,"aviso","Você foi multado em <b>$"..vRP.format(parseInt(valor)).." reais</b>.<br><b>Motivo:</b> "..motivo..".")
		vRPclient.playSound(source,"Hack_Success","DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS")
	end
end)
 
RegisterCommand('ocorrencia',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"policia.permissao") then
		local id = vRP.prompt(source,"Passaporte:","")
		local ocorrencia = vRP.prompt(source,"Ocorrência:","")
		if id == "" or ocorrencia == "" then
			return
		end
		local oficialid = vRP.getUserIdentity(user_id)
		local identity = vRP.getUserIdentity(parseInt(id))
		local nplayer = vRP.getUserSource(parseInt(id))

		TriggerClientEvent("Notify",source,"sucesso","Ocorrência registrada com sucesso.")
		TriggerClientEvent("Notify",nplayer,"aviso","Sua <b>Ocorrência</b> foi registrada com sucesso.")
		vRPclient.playSound(source,"Hack_Success","DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS")
	end
end)

vRP._prepare("creative/get_vehicles","SELECT * FROM vrp_user_vehicles WHERE user_id = :user_id AND vehicle = :vehicle")
vRP._prepare("mb_setDetido","UPDATE vrp_user_vehicles SET detido = @detido, time = @time WHERE user_id = @user_id AND vehicle = @vehicle")


local weebhookDetido =
    'https:///929963086763393034/p3OuQH17Qu8k43Q3tofrAlz08XgJTKY7qPFyA4ImiMw7cDLVuijhBsefFFRkUnyAFSWb'
RegisterCommand('detido', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        local vehicle, vnetid, placa, vname, lock, banned = vRPclient.vehList(
                                                                source, 5)
        local motivo = vRP.prompt(source, "Motivo:", "")
        if motivo == "" then return end
        local oficialid = vRP.getUserIdentity(user_id)
        if vehicle then
            local puser_id = vRP.getUserByRegistration(placa)
            local rows = vRP.query("creative/get_vehicles", {
                user_id = parseInt(puser_id),
                vehicle = vname
            })
            if rows[1] then
                if parseInt(rows[1].detido) == 1 then
                    TriggerClientEvent("Notify", source, "aviso",
                                       "Este veículo já se encontra detido.",
                                       8000)
                else
                    local identity = vRP.getUserIdentity(user_id)
                    local nplayer = vRP.getUserSource(parseInt(puser_id))
                    local nidentity = vRP.getUserIdentity(puser_id)

                    vRP.execute("mb_setDetido", {
                        user_id = parseInt(puser_id),
                        vehicle = vname,
                        detido = 1,
                        time = parseInt(os.time())
                    })

                    randmoney = math.random(90, 150)
                    vRP.giveMoney(user_id, parseInt(randmoney))
                    TriggerClientEvent("Notify", source, "sucesso",
                                       "Carro apreendido com sucesso.")
                    TriggerClientEvent("Notify", source, "aviso",
                                       "Você recebeu <b>$" ..
                                           vRP.format(parseInt(randmoney)) ..
                                           " reais</b> de bonificação.")
                    TriggerClientEvent("Notify", nplayer, "aviso",
                                       "Seu Veículo foi <b>Detido</b>.<br><b>Motivo:</b> " ..
                                           motivo .. ".")
                    vRPclient.playSound(source, "Hack_Success",
                                        "DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS")
                                     
                    TriggerEvent("nation:deleteVehicleSync",vnetid)                  

                    SendWebhookMessage(weebhookDetido,
                                       "```prolog\n[ID]: " .. user_id .. " " ..
                                           identity.name .. " " ..
                                           identity.firstname .. " \n[DETEU]:  " ..
                                           puser_id .. " " .. nidentity.name ..
                                           " " .. nidentity.firstname .. "\n" ..
                                           rows[1].vehicle ..
                                           os.date(
                                               "\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") ..
                                           "```")

                end
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- RG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rg',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"staff.permissao") or vRP.terPemissao(user_id,"policia.permissao") or vRP.terPemissao(user_id,"conce.permissao") or vRP.terPemissao(user_id,"suporte.permissao") or vRP.terPemissao(user_id,"juiz.permissao") or vRP.terPemissao(user_id,"mecanico.permissao") then
		if args[1] then
			local nplayer = vRP.getUserSource(parseInt(args[1]))
			if nplayer == nil then
				TriggerClientEvent("Notify",source,"aviso","Passaporte <b>"..vRP.format(args[1]).."</b> indisponível no momento.")
				return
			end
			nuser_id = vRP.getUserId(nplayer)
			if nuser_id then
				local value = vRP.getUData(nuser_id,"vRP:multas")
				local valormultas = json.decode(value) or 0
				local identity = vRP.getUserIdentity(nuser_id)
				local carteira = vRP.getMoney(nuser_id)
				local banco = vRP.getBankMoney(nuser_id)
                local portearma = "Não"

                if identity.gunlicense >= 1 then
                    portearma = "Sim"
                end

				vRPclient.setDiv(source,"completerg",".div_completerg { background-color: rgba(0,0,0,0.60); font-size: 13px; font-family: arial; color: #fff; width: 420px; padding: 20px 20px 5px; bottom: 20%; right: 2.5%; position: absolute; border: 1px solid rgba(255,255,255,0.2); letter-spacing: 0.5px; } .local { width: 220px; padding-bottom: 15px; float: left; } .local2 { width: 200px; padding-bottom: 15px; float: left; } .local b, .local2 b { color: #d1257d; }","<div class=\"local\"><b>Nome:</b> "..identity.name.." "..identity.firstname.." ( "..vRP.format(identity.user_id).." )</div><div class=\"local2\"><b>Identidade:</b> "..identity.registration.."</div><div class=\"local\"><b>Idade:</b> "..identity.age.." Anos</div><div class=\"local2\"><b>Telefone:</b> "..identity.phone.."</div><div class=\"local\"><b>Multas pendentes:</b> "..vRP.format(parseInt(valormultas)).."</div><div class=\"local2\"><b>Carteira:</b> "..vRP.format(parseInt(carteira)).."</div><div class=\"local2\"><b>Porte de Armas:</b> "..portearma.."</div>")
				vRP.request(source,"Você deseja fechar o registro geral?",1000)
				vRPclient.removeDiv(source,"completerg")
			end
		else
			local nplayer = vRPclient.getNearestPlayer(source,2)
			local nuser_id = vRP.getUserId(nplayer)
			if nuser_id then
				local value = vRP.getUData(nuser_id,"vRP:multas")
				local valormultas = json.decode(value) or 0
				local identityv = vRP.getUserIdentity(user_id)
				local identity = vRP.getUserIdentity(nuser_id)
				local carteira = vRP.getMoney(nuser_id)
				local banco = vRP.getBankMoney(nuser_id)
                local portearma = "Não"

                if identity.gunlicense >= 1 then
                    portearma = "Sim"
                end
				TriggerClientEvent("Notify",nplayer,"aviso","Seu documento está sendo verificado por <b>"..identityv.name.." "..identityv.firstname.."</b>.")
				vRPclient.setDiv(source,"completerg",".div_completerg { background-color: rgba(0,0,0,0.60); font-size: 13px; font-family: arial; color: #fff; width: 420px; padding: 20px 20px 5px; bottom: 8%; right: 2.5%; position: absolute; border: 1px solid rgba(255,255,255,0.2); letter-spacing: 0.5px; } .local { width: 220px; padding-bottom: 15px; float: left; } .local2 { width: 200px; padding-bottom: 15px; float: left; } .local b, .local2 b { color: #d1257d; }","<div class=\"local\"><b>Nome:</b> "..identity.name.." "..identity.firstname.." ( "..vRP.format(identity.user_id).." )</div><div class=\"local2\"><b>Identidade:</b> "..identity.registration.."</div><div class=\"local\"><b>Idade:</b> "..identity.age.." Anos</div><div class=\"local2\"><b>Telefone:</b> "..identity.phone.."</div><div class=\"local\"><b>Multas pendentes:</b> "..vRP.format(parseInt(valormultas)).."</div><div class=\"local2\"><b>Carteira:</b> "..vRP.format(parseInt(carteira)).."</div></div><div class=\"local2\"><b>Porte de Armas:</b> "..portearma.."</div>")
				vRP.request(source,"Você deseja fechar o registro geral?",1000)
				vRPclient.removeDiv(source,"completerg")
			end
		end
	end
end)

RegisterCommand('prender', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "dono.permissao") or
        vRP.hasPermission(user_id, "policia.permissao") then
        TriggerClientEvent("Notify", source, "aviso",
                           "Você precisa fazer essa ação diretamente do tablet da policia")
        -- local crimes = vRP.prompt(source,"Crimes:","")
        -- if crimes == "" then
        -- 	return
        -- end

        -- local player = vRP.getUserSource(parseInt(args[1]))
        -- if player then
        -- 	vRP.setUData(parseInt(args[1]),"vRP:prisao",json.encode(parseInt(args[2])))
        -- 	vRPclient.setHandcuffed(player,false)
        -- 	TriggerClientEvent('prisioneiro',player,true)
        -- 	vRPclient.teleport(player,1680.1,2513.0,45.5)
        -- 	prison_lock(parseInt(args[1]))
        -- 	TriggerClientEvent('removealgemas',player)
        -- 	TriggerClientEvent("vrp_sound:source",player,'jaildoor',0.7)
        -- 	TriggerClientEvent("vrp_sound:source",source,'jaildoor',0.7)

        -- 	local oficialid = vRP.getUserIdentity(user_id)
        -- 	local identity = vRP.getUserIdentity(parseInt(args[1]))
        -- 	local nplayer = vRP.getUserSource(parseInt(args[1]))

        -- 	randmoney = math.random(3500,5500)
        -- 	vRP.giveMoney(user_id,parseInt(randmoney))
        -- 	TriggerClientEvent("Notify",source,"sucesso","Prisão efetuada com sucesso.")
        -- 	TriggerClientEvent("Notify",source,"aviso","Você recebeu <b>$"..vRP.format(parseInt(randmoney)).." reais</b> de bonificação.")
        -- 	TriggerClientEvent("Notify",nplayer,"aviso","Você foi preso por <b>"..vRP.format(parseInt(args[2])).." meses</b>.<br><b>Motivo:</b> "..crimes..".")
        -- 	vRPclient.playSound(source,"Hack_Success","DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS")
        -- end 
    end
end)

RegisterServerEvent("vrp_policia:algemar")
AddEventHandler("vrp_policia:algemar", function()
    local source = source
    local user_id = vRP.getUserId(source)
    local nplayer = vRPclient.getNearestPlayer(source, 2)
    if nplayer then
        if not vRPclient.isHandcuffed(source) then
            if vRP.getInventoryItemAmount(user_id, "algemas") >= 1 then
                if vRPclient.isHandcuffed(nplayer) then
                    TriggerClientEvent('carregar:alg', nplayer, source)
                    vRPclient._playAnim(source, false,
                                        {{"mp_arresting", "a_uncuff"}}, false)
                    SetTimeout(5000, function()
                        vRPclient.toggleHandcuff(nplayer)
                        TriggerClientEvent('carregar:alg', nplayer, source)
                        TriggerClientEvent("vrp_sound:source", source, 'uncuff',
                                           0.1)
                        TriggerClientEvent("vrp_sound:source", nplayer,
                                           'uncuff', 0.1)
                        TriggerClientEvent('removealgemas', nplayer)
                    end)
                else
                    TriggerClientEvent('cancelando', source, true)
                    TriggerClientEvent('cancelando', nplayer, true)
                    TriggerClientEvent('carregar:alg', nplayer, source)
                    vRPclient._playAnim(source, false, {
                        {"mp_arrest_paired", "cop_p2_back_left"}
                    }, false)
                    vRPclient._playAnim(nplayer, false, {
                        {"mp_arrest_paired", "crook_p2_back_left"}
                    }, false)
                    SetTimeout(3500, function()
                        vRPclient._stopAnim(source, false)
                        vRPclient.toggleHandcuff(nplayer)
                        TriggerClientEvent('carregar:alg', nplayer, source)
                        TriggerClientEvent('cancelando', source, false)
                        TriggerClientEvent('cancelando', nplayer, false)
                        TriggerClientEvent("vrp_sound:source", source, 'cuff',
                                           0.1)
                        TriggerClientEvent("vrp_sound:source", nplayer, 'cuff',
                                           0.1)
                        TriggerClientEvent('setalgemas', nplayer)
                    end)
                end
            else
                if vRP.hasPermission(user_id, "administrador.permissao") or
                    vRP.hasPermission(user_id, "policia.permissao") then
                    if vRPclient.isHandcuffed(nplayer) then
                        TriggerClientEvent('carregar:alg', nplayer, source)
                        vRPclient._playAnim(source, false,
                                            {{"mp_arresting", "a_uncuff"}},
                                            false)
                        SetTimeout(5000, function()
                            vRPclient.toggleHandcuff(nplayer)
                            TriggerClientEvent('carregar:alg', nplayer, source)
                            TriggerClientEvent("vrp_sound:source", source,
                                               'uncuff', 0.1)
                            TriggerClientEvent("vrp_sound:source", nplayer,
                                               'uncuff', 0.1)
                            TriggerClientEvent('removealgemas', nplayer)
                        end)
                    else
                        TriggerClientEvent('cancelando', source, true)
                        TriggerClientEvent('cancelando', nplayer, true)
                        TriggerClientEvent('carregar:alg', nplayer, source)
                        vRPclient._playAnim(source, false, {
                            {"mp_arrest_paired", "cop_p2_back_left"}
                        }, false)
                        vRPclient._playAnim(nplayer, false, {
                            {"mp_arrest_paired", "crook_p2_back_left"}
                        }, false)
                        SetTimeout(3500, function()
                            vRPclient._stopAnim(source, false)
                            vRPclient.toggleHandcuff(nplayer)
                            TriggerClientEvent('carregar:alg', nplayer, source)
                            TriggerClientEvent('cancelando', source, false)
                            TriggerClientEvent('cancelando', nplayer, false)
                            TriggerClientEvent("vrp_sound:source", source,
                                               'cuff', 0.1)
                            TriggerClientEvent("vrp_sound:source", nplayer,
                                               'cuff', 0.1)
                            TriggerClientEvent('setalgemas', nplayer)
                        end)
                    end
                end
            end
        end
    end
end)



RegisterServerEvent("vrp_policia:carregar")
AddEventHandler("vrp_policia:carregar", function()
    local source = source
    local user_id = vRP.getUserId(source)
    local nplayer = vRPclient.getNearestPlayer(source, 2)
    if vRP.hasPermission(user_id, "dono.permissao") or
        vRP.hasPermission(user_id, "administrador.permissao") or
        vRP.hasPermission(user_id, "moderador.permissao") or
        vRP.hasPermission(user_id, "policia.permissao") or
        vRP.hasPermission(user_id, "suporte.permissao") or
        vRP.hasPermission(user_id, "medico.permissao") then
        if nplayer then
            if not vRPclient.isHandcuffed(source) then
                TriggerClientEvent('carregar', nplayer, source)
            end
        end
    end
end)

RegisterCommand('rcolete', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "dono.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 2)
        if nplayer then TriggerClientEvent('rcolete', nplayer) end
    end
end)

RegisterCommand('rmascara', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 2)
        if nplayer then TriggerClientEvent('rmascara', nplayer) end
    end
end)

RegisterCommand('rchapeu', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 2)
        if nplayer then TriggerClientEvent('rchapeu', nplayer) end
    end
end)

RegisterCommand('rcapuz', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 2)
        if nplayer then
            if vRPclient.isCapuz(nplayer) then
                vRPclient.setCapuz(nplayer)
                TriggerClientEvent("Notify", source, "sucesso",
                                   "Capuz colocado com sucesso.")
            else
                TriggerClientEvent("Notify", source, "aviso",
                                   "A pessoa não está com o capuz na cabeça.")
            end
        end
    end
end)

RegisterCommand('cv', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "dono.permissao") or
        vRP.hasPermission(user_id, "administrador.permissao") or
        vRP.hasPermission(user_id, "moderador.permissao") or
        vRP.hasPermission(user_id, "policia.permissao") or
        vRP.hasPermission(user_id, "medico.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 10)
        if nplayer then
            vRPclient.putInNearestVehicleAsPassenger(nplayer, 7)
        end
    end
end)

RegisterServerEvent("target:cv")
AddEventHandler("target:cv",function()
    local source = source
    local nplayer = vRPclient.getNearestPlayer(source, 10)
    if nplayer then
        vRPclient.putInNearestVehicleAsPassenger(nplayer, 7)
    end
end)

RegisterCommand('rv', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "dono.permissao") or
        vRP.hasPermission(user_id, "administrador.permissao") or
        vRP.hasPermission(user_id, "moderador.permissao") or
        vRP.hasPermission(user_id, "policia.permissao") or
        vRP.hasPermission(user_id, "medico.permissao") then
        local nplayer = vRPclient.getNearestPlayer(source, 10)
        if nplayer then vRPclient.ejectVehicle(nplayer) end
    end
end)

RegisterServerEvent("target:rv")
AddEventHandler("target:rv",function()
    local user_id = vRP.getUserId(source)
    local nplayer = vRPclient.getNearestPlayer(source, 10)
    if nplayer then vRPclient.ejectVehicle(nplayer) end
end)

RegisterCommand('extras', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") or
        vRP.hasPermission(user_id, "ems.permissao") then
        if vRPclient.isInVehicle(source) then
            TriggerClientEvent('extras', source)
        end
    end
end)

RegisterServerEvent("tryextras")
AddEventHandler("tryextras", function(index, extra)
    TriggerClientEvent("syncextras", -1, index, parseInt(extra))
end)

RegisterCommand('cone', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") or
        vRP.hasPermission(user_id, "ems.permissao") then
        TriggerClientEvent('cone', source, args[1])
    end
end)

RegisterCommand('barreira', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        TriggerClientEvent('barreira', source, args[1])
    end
end)

RegisterCommand('spike', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then
        TriggerClientEvent('spike', source, args[1])
    end
end)

AddEventHandler("vRP:playerSpawn", function(user_id, source, first_spawn)
    local player = vRP.getUserSource(parseInt(user_id))
    if player then
        SetTimeout(30000, function()
            local value = vRP.getUData(parseInt(user_id), "vRP:prisao")
            local tempo = json.decode(value) or -1

            if tempo == -1 then return end

            if tempo > 0 then
                TriggerClientEvent('prisioneiro', player, true)
                vRPclient.teleport(player, 1680.1, 2513.0, 46.5)
                prison_lock(parseInt(user_id))
            end
        end)
    end
end)

RegisterServerEvent("diminuirpena78")
AddEventHandler("diminuirpena78", function()
    local source = source
    local user_id = vRP.getUserId(source)
    local value = vRP.getUData(parseInt(user_id), "vRP:prisao")
    local tempo = json.decode(value) or 0
    if tempo >= 5 then
        vRP.setUData(parseInt(user_id), "vRP:prisao",
                     json.encode(parseInt(tempo) - 2))
        TriggerClientEvent("Notify", source, "aviso",
                           "Sua pena foi reduzida em <b>2 meses</b>, continue o trabalho.")
    else
        TriggerClientEvent("Notify", source, "aviso",
                           "Atingiu o limite da redução de pena, não precisa mais trabalhar.")
    end
end)

function src.checkPermissao()
    local source = source
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, "policia.permissao") then return true end
    return false
end

function src.periciaDinheiro()
    local source = source
    local user_id = vRP.getUserId(source)
    if vRP.getInventoryItemAmount(user_id, "dinheiro-sujo") >= 2 then
        TriggerClientEvent("progress", source, 25000, "Analisando")
        vRPclient._playAnim(source, false, {
            {"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}
        }, true)
        SetTimeout(25000, function()
            vRPclient._stopAnim(source, false)
            local totalDinheiro = parseInt(
                                      vRP.getInventoryItemAmount(user_id,
                                                                 "dinheiro-sujo"))
            TriggerClientEvent("Notify", source, "sucesso",
                               "Foram identificados <b>$" .. totalDinheiro ..
                                   " reais</b> em dinheiro sujo.")
        end)
    elseif vRP.getInventoryItemAmount(user_id, "dinheiro-sujo") == 1 then
        TriggerClientEvent("progress", source, 10000, "Analisando")
        vRPclient._playAnim(source, false, {
            {"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}
        }, true)
        SetTimeout(25000, function()
            vRPclient._stopAnim(source, false)
            local totalDinheiro = parseInt(
                                      vRP.getInventoryItemAmount(user_id,
                                                                 "dinheiro-sujo"))
            TriggerClientEvent("Notify", source, "sucesso",
                               "Foi identificado <b>$" .. totalDinheiro ..
                                   " dólar</b> em dinheiro sujo.")
        end)
    else
        TriggerClientEvent("progress", source, 10000, "Analisando")
        vRPclient._playAnim(source, false, {
            {"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}
        }, true)
        SetTimeout(25000, function()
            vRPclient._stopAnim(source, false)
            TriggerClientEvent("Notify", source, "negado",
                               "Não foram identificados quantidas de dinheiro sujo.")
        end)
    end
end

-- RegisterCommand('servico', function(source, args, rawCommand)
--     local source = source
--     local user_id = vRP.getUserId(source)

--     if vRP.hasPermission(user_id, "policia-patrulha.permissao") then
--         vRP.removeUserGroup(user_id, "policia-patrulha")
--         TriggerClientEvent("Notify", source, "negado", "Você saiu de patrulha.")
--     else
--         if vRP.hasPermission(user_id, "policia.permissao") then
--             vRP.addUserGroup(user_id, "policia-patrulha")
--             TriggerClientEvent("Notify", source, "sucesso",
--                                "Você entrou em patrulha.")
--         end
--     end
-- end)

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- [ APREENDER ]----------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local blackItens = {
    'dinheirosujo', 'maconha', 'cocaina','lsd','lockpick','acidoc','componenteq','capuz','algemas','adubo','capsulas','polvora','tecido','placa-metal','gatilho','relogioroubado','pulseiraroubada','brincoroubado','anelroubado','keycard','cartaovirgem','pendrive','papel','ticketcorrida','c4','contador','linha','pecadearma',
	"WEAPON_SNSPISTOL_MK2",
	"AMMO_SNSPISTOL_MK2",
	"WEAPON_PISTOL_MK2",
	"WEAPON_GUSENBERG",
	"WEAPON_PISTOL50",
	"WEAPON_HATCHET",
	"AMMO_PISTOL_MK2",
	"WEAPON_COMBATPISTOL",
	"WEAPON_COMBATPDW",
	"AMMO_COMBATPISTOL",
	"WEAPON_MACHINEPISTOL",
	"AMMO_MACHINEPISTOL",
	"WEAPON_SMG_MK2",
	"AMMO_SMG_MK2",
	"WEAPON_SMG",
	"AMMO_SMG",
	"WEAPON_ASSAULTSMG",
	"AMMO_ASSAULTSMG",
	"WEAPON_SAWNOFFSHOTGUN",
	"AMMO_SAWNOFFSHOTGUN",
	"WEAPON_PUMPSHOTGUN_MK2",
	"AMMO_PUMPSHOTGUN_MK2",
	"WEAPON_ASSAULTRIFLE_MK2",
	"AMMO_ASSAULTRIFLE_MK2",
	"WEAPON_SPECIALCARBINE_MK2",
	"AMMO_SPECIALCARBINE_MK2",
	"WEAPON_CARBINERIFLE",
	"AMMO_CARBINERIFLE",
	"WEAPON_SPECIALCARBINE",
	"AMMO_SPECIALCARBINE",
	"WEAPON_STUNGUN",
	"WEAPON_PETROLCAN",
	"AMMO_PETROLCAN",

}

RegisterCommand('apreender',function(source,args)
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source,5)
	local nuser_id = vRP.getUserId(nplayer)
	if user_id then
		if vRP.hasPermission(user_id,'policia.permissao') then
			if nplayer then
				for k,v in pairs(blackItens) do
					if vRP.getInventoryItemAmount(nuser_id, v) > 0 then
						vRP.tryGetInventoryItem(nuser_id, v, vRP.getInventoryItemAmount(nuser_id, v), true)
					end
				end

				vRPclient._giveWeapons(nplayer, {}, true)

				vCLIENT._updateWeapons(nplayer)

				TriggerClientEvent("Notify",nplayer,"negado","Seus Itens ilegais foram apreendidos.", 5000)
				TriggerClientEvent("Notify",source,"sucesso","Você aprendeu os itens ilegais.", 5000)
			else
				TriggerClientEvent("Notify",source,"negado","Nenhum jogador proximo.", 5000)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso.", 5000)
		end
	end
end)

RegisterServerEvent('target:apreender')
AddEventHandler('target:apreender', function()
    
    local source = source
    local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source,5)
	local nuser_id = vRP.getUserId(nplayer)

    for k,v in pairs(blackItens) do
        if vRP.getInventoryItemAmount(nuser_id, v) > 0 then
            vRP.tryGetInventoryItem(nuser_id, v, vRP.getInventoryItemAmount(nuser_id, v), true)
        end
    end

    vRPclient._giveWeapons(nplayer, {}, true)

    vCLIENT._updateWeapons(nplayer)

    TriggerClientEvent("Notify",nplayer,"negado","Seus Itens ilegais foram apreendidos.", 5000)
    TriggerClientEvent("Notify",source,"sucesso","Você aprendeu os itens ilegais.", 5000)

end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        for k, v in pairs(pickTime) do
            if v > 0 then pickTime[k] = v - 1 end
        end
    end
end)

RegisterServerEvent('atirando')
AddEventHandler('atirando', function(x, y, z, infos)
    local user_id = vRP.getUserId(source)
    if user_id then
        if not vRP.hasPermission(user_id, "policia.permissao") then
            local policiais = vRP.getUsersByPermission("policia.permissao")
            for l, w in pairs(policiais) do
                local player = vRP.getUserSource(w)
                if player then
                    -- TriggerClientEvent('notificacao', player, x, y, z, user_id,
                    --                    infos)
                    TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M"), text = 'Disparo de arma de fogo', code = "QRU", title = 'Notificação', x = x, y = y, z = z, rgba = {255,0,0,1} })
                end
            end
        end
    end
end)


--[[----------------------------------------------------------------------------
---- 30s    --   smaby#9295 --
------------------------------------------------------------------------------
RegisterCommand('30s',function(source,args,rawCommand)
    local user_id = vRP.getUserId(source)
    local nplayer = vRPclient.getNearestPlayer(source,2)
    local nuser_id = vRP.getUserId(nplayer)
    if vRP.hasPermission(user_id,"policia.permissao") then
        TriggerClientEvent("Notify",source,"negado","aviso","Contagem dos 30 segundos de ação")
        TriggerClientEvent("Notify",nplayer,"aviso","Contagem dos 30 segundos de ação iniciada")
        TriggerClientEvent("Notify",source,"aviso","Contagem dos 30 segundos de ação iniciada")
        TriggerClientEvent("progress",source,30000,"trinta")
        TriggerClientEvent("progress",nplayer,30000,"trinta")
    else
        TriggerClientEvent("Notify",source,"negado","Negado","Você não tem permissão para acessar esse comando.")
    end
end)]]

-----------------------------------------------------------------------------------------------------------------------------------------
-- TOOGLE
-----------------------------------------------------------------------------------------------------------------------------------------

--[[RegisterCommand('toogle', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    local x, y, z = vRPclient.getPosition(source)
    local weebhookToUse
    local state
    local role
    local found = false
    local hasEntered = false
    ---------
    ---- HOSPITAL ----
    ---------
    if vRP.hasPermission(user_id, "diretor.permissao") then
        vRP.addUserGroup(user_id, "paisana-diretor")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'DIRETOR'
        found = true

    elseif vRP.hasPermission(user_id, "paisana-diretor.permissao") then
        vRP.addUserGroup(user_id, "diretor")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'DIRETOR'
        found = true
        hasEntered = true
    elseif vRP.hasPermission(user_id, "medico.permissao") then
        vRP.addUserGroup(user_id, "paisana-medico")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'MEDICO'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-medico.permissao") then
        vRP.addUserGroup(user_id, "medico")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'MEDICO'
        found = true
        hasEntered = true
    elseif vRP.hasPermission(user_id, "paramedico.permissao") then
        vRP.addUserGroup(user_id, "paisana-paramedico")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'PARAMEDICO'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-paramedico.permissao") then
        vRP.addUserGroup(user_id, "paramedico")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'PARAMEDICO'
        found = true
        hasEntered = true
    elseif vRP.hasPermission(user_id, "socorrista.permissao") then
        vRP.addUserGroup(user_id, "paisana-socorrista")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'SOCORRISTA'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-socorrista.permissao") then
        vRP.addUserGroup(user_id, "socorrista")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'SOCORRISTA'
        found = true
        hasEntered = true
    elseif vRP.hasPermission(user_id, "residente.permissao") then
        vRP.addUserGroup(user_id, "paisana-residente")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'RESIDENTE'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-residente.permissao") then
        vRP.addUserGroup(user_id, "residente")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'RESIDENTE'
        found = true
        hasEntered = true
        ---------
        ---- MECANICA ----
        ---------
    elseif vRP.hasPermission(user_id, "lidermecanico.permissao") then
        vRP.addUserGroup(user_id, "paisana-lidermecanico")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMecanico
        state = 'SAIU'
        role = 'LIDER MECANICO'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-lidermecanico.permissao") then
        vRP.addUserGroup(user_id, "lidermecanico")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMecanico
        state = 'ENTROU'
        role = 'LIDER MECANICO'
        found = true
        hasEntered = true
    elseif vRP.hasPermission(user_id, "mecanico.permissao") then
        vRP.addUserGroup(user_id, "paisana-mecanico")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de serviço.")
        weebhookToUse = config.webhookMecanico
        state = 'SAIU'
        role = 'MECANICO'
        found = true
    elseif vRP.hasPermission(user_id, "paisana-mecanico.permissao") then
        vRP.addUserGroup(user_id, "mecanico")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você entrou em serviço.")
        weebhookToUse = config.webhookMecanico
        state = 'ENTROU'
        role = 'MECANICO'
        found = true
        hasEntered = true
    end

    if (found) then
        TriggerClientEvent("eblips:toggle", source, hasEntered)
        PerformHttpRequest(weebhookToUse, function(err, text, headers) end,
                           'POST', json.encode({
            embeds = {
                {
                    title = 'REGISTRO DE PONTO:⠀⠀\n⠀',
                    thumbnail = {url = config.webhookBottom},
                    fields = {
                        {
                            name = '**' .. role .. ' ' .. state ..
                                ' DE SERVIÇO:**',
                            value = '**' .. identity.name .. ' ' ..
                                identity.firstname .. '** [**' .. user_id ..
                                '**]'
                        }, {
                            name = '**LOCAL: ' .. tD(x) .. ', ' .. tD(y) .. ', ' ..
                                tD(z) .. '**',
                            value = '⠀'
                        }
                    },
                    footer = {
                        text = config.webhookBottom ..
                            os.date('%d/%m/%Y | %H:%M:%S'),
                        icon_url = config.webhookIcon
                    },
                    color = config.webhookColor
                }
            }
        }), {['Content-Type'] = 'application/json'})

    end

end)

RegisterCommand('toogle2', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    local x, y, z = vRPclient.getPosition(source)
    local weebhookToUse
    local state
    local role
    local found = false
    
    if vRP.hasPermission(user_id, "patrulha.permissao") then
        vRP.addUserGroup(user_id, "acao-patrulha")
        TriggerClientEvent("Notify", source, "aviso", "Você saiu de patrulha.")
        weebhookToUse = config.webhookMedico
        state = 'SAIU'
        role = 'PATRULHA'
        found = true

    elseif vRP.hasPermission(user_id, "acao-patrulha.permissao") then
        vRP.addUserGroup(user_id, "patrulha")
        TriggerClientEvent("Notify", source, "sucesso",
                           "Você voltou a patrulhar.")
        weebhookToUse = config.webhookMedico
        state = 'ENTROU'
        role = 'PATRULHA'
        found = true
    end

    if (found) then
        PerformHttpRequest(weebhookToUse, function(err, text, headers) end,
                           'POST', json.encode({
            embeds = {
                {
                    title = 'REGISTRO DE PONTO:⠀⠀\n⠀',
                    thumbnail = {url = config.webhookBottom},
                    fields = {
                        {
                            name = '**' .. role .. ' ' .. state ..
                                ' DE SERVIÇO:**',
                            value = '**' .. identity.name .. ' ' ..
                                identity.firstname .. '** [**' .. user_id ..
                                '**]'
                        }, {
                            name = '**LOCAL: ' .. tD(x) .. ', ' .. tD(y) .. ', ' ..
                                tD(z) .. '**',
                            value = '⠀'
                        }
                    },
                    footer = {
                        text = config.webhookBottom ..
                            os.date('%d/%m/%Y | %H:%M:%S'),
                        icon_url = config.webhookIcon
                    },
                    color = config.webhookColor
                }
            }
        }), {['Content-Type'] = 'application/json'})

    end

end)]]

function tD(n)
    n = math.ceil(n * 100) / 100
    return n
end

