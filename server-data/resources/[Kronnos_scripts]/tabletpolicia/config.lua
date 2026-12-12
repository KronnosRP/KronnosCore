--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso tabletpolicia: config.lua.

==========================================================
]]
Config = {}

Config.Permissao = "policia.permissao"
Config.PermissaoAdmin = "policia.permissao" 
Config.Comando = "tabletpolicia"

-- Limite máximo para multar via tablet (segurança)
Config.MaxMulta = 500000

-- Lista de Crimes (Para o Boletim)
Config.Crimes = {
    "Homicídio Doloso",
    "Homicídio Culposo",
    "Roubo a Banco",
    "Roubo de Veículo",
    "Desacato",
    "Posse Ilegal de Armas",
    "Tráfico de Drogas",
    "Direção Perigosa",
    "Excesso de Velocidade",
    "Vandalismo",
    "Agressão",
    "Tentativa de Fuga",
    "Obstrução de Justiça"
}