--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_core: config.lua.

==========================================================
]]
KronnosCorePlayerConfig = {}
local config = KronnosCorePlayerConfig

config.payments = {


	{ ['permissao'] = "juiz.permissao", ['nome'] = "juiz", ['payment'] = 20000 },
	{ ['permissao'] = "advogado.permissao", ['nome'] = "advogado", ['payment'] = 20000 },
	{ ['permissao'] = "lider-taxista.permissao", ['nome'] = "lider-taxista", ['payment'] = 7000 },

----- Policia

	
	{ ['permissao'] = "recruta.permissao", ['nome'] = "Recruta", ['payment'] = 2000 },
	{ ['permissao'] = "cabo.permissao", ['nome'] = "Cabo", ['payment'] = 4000 },
	{ ['permissao'] = "major.permissao", ['nome'] = "Major", ['payment'] = 4500 },
	{ ['permissao'] = "soldado.permissao", ['nome'] = "Soldado", ['payment'] = 5000 },
	{ ['permissao'] = "sargento.permissao", ['nome'] = "Sargento", ['payment'] = 5500 },
	{ ['permissao'] = "tenente.permissao", ['nome'] = "Tenente", ['payment'] = 6000 },
	{ ['permissao'] = "capitao.permissao", ['nome'] = "Capitão", ['payment'] = 6500 },
	{ ['permissao'] = "coronel.permissao", ['nome'] = "Coronel", ['payment'] = 10000 },
	{ ['permissao'] = "comandantegeral.permissao", ['nome'] = "ComandanteGeral", ['payment'] = 10000 },


	----- Civil

	{ ['permissao'] = "investigador.permissao", ['nome'] = "Investigador", ['payment'] = 5000 },
	{ ['permissao'] = "escrivao.permissao", ['nome'] = "Escrivao", ['payment'] = 8000 },
	{ ['permissao'] = "delegadopc.permissao", ['nome'] = "DelegadoPC", ['payment'] = 10000 },

	------ PRF

	{ ['permissao'] = "prfterceiraclasse.permissao", ['nome'] = "PRFTerceiraClasse", ['payment'] = 3000 },
	{ ['permissao'] = "prfsegundaclasse.permissao", ['nome'] = "PRFSegundaClasse", ['payment'] = 6000 },
	{ ['permissao'] = "prfprimeiraclasse.permissao", ['nome'] = "PRFPrimeiraClasse", ['payment'] = 9000 },
	{ ['permissao'] = "prfespecial.permissao", ['nome'] = "PRFEspecial", ['payment'] = 11000 },

	-------- Hospital 

	{ ['permissao'] = "enfermeirohp.permissao", ['nome'] = "EnfermeiroHP", ['payment'] = 2000 },
	{ ['permissao'] = "medicohp.permissao", ['nome'] = "MedicoHP", ['payment'] = 5000 },
	{ ['permissao'] = "medicochefehp.permissao", ['nome'] = "MedicoChefeHP", ['payment'] = 7000 },
	{ ['permissao'] = "vicediretorhp.permissao", ['nome'] = "ViceDiretorHP", ['payment'] = 10000 },
	{ ['permissao'] = "diretorhp.permissao", ['nome'] = "DiretorHP", ['payment'] = 13000 },

	------- Mecânica LS

	{ ['permissao'] = "liderls.permissao", ['nome'] = "LiderLS", ['payment'] = 10000 },
	{ ['permissao'] = "viceliderls.permissao", ['nome'] = "ViceLiderLS", ['payment'] = 8000 },
	{ ['permissao'] = "gerentels.permissao", ['nome'] = "GerenteLS", ['payment'] = 6000 },
	{ ['permissao'] = "tunagemls.permissao", ['nome'] = "TunagemLS", ['payment'] = 4000 },
	{ ['permissao'] = "reparols.permissao", ['nome'] = "ReparoLS", ['payment'] = 2000 },

	----- VIPS

	{ ['permissao'] = "bronze.permissao", ['nome'] = "Bronze", ['payment'] = 3000 },
	{ ['permissao'] = "prata.permissao", ['nome'] = "Prata", ['payment'] = 5000 },
	{ ['permissao'] = "ouro.permissao", ['nome'] = "Ouro", ['payment'] = 6500 },
	{ ['permissao'] = "platina.permissao", ['nome'] = "Platina", ['payment'] = 8000 },
	{ ['permissao'] = "diamante.permissao", ['nome'] = "Diamante", ['payment'] = 13000 },
	{ ['permissao'] = "esmeralda.permissao", ['nome'] = "Esmeralda", ['payment'] = 17000 },
	{ ['permissao'] = "rubi.permissao", ['nome'] = "Rubi", ['payment'] = 22000 },


}


config.Item  = "" -- Webhook: Log Item Gerado ADMIN.			OK
config.Dumb = "" -- Webhook: Log Anti BUG Salario.				OK
config.salarioVip = "" -- Webhook: Log Anti BUG Salario Vip.	OK


config.webhookIcon = "SUALOGOAQUI"
config.webhookBottomText = ''
config.webhookColor = 16431885
