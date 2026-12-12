--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso desmanche_simples: config.lua.

==========================================================
]]
Config = {}

-- [[ LOCAIS ONDE O CARRO PARA ]]
Config.Locations = {
    { 
        car = vector3(993.75, -121.68, 69.66), 
        delivery = vector3(1004.2, -112.27, 69.66) 
    },
    { 
        car = vector3(-426.86, -1689.94, 19.03), 
        delivery = vector3(-422.22, -1693.12, 19.03) 
    },
}

Config.Distance = 3.0
Config.ItemName = "dinheirosujo"
Config.Percentage = 0.25 

-- Quantas peças o jogador precisa entregar para finalizar o carro?
Config.PartsRequired = 4 

-- Textos
Config.Lang = {
    start = "Pressione ~g~[E]~w~ para iniciar o orçamento.",
    remove_part = "Pressione ~g~[E]~w~ para remover esta peça.",
    deliver_part = "Leve a peça até a ~y~Pilha de Sucata~w~.",
    drop_part = "Pressione ~g~[E]~w~ para jogar a peça na pilha.",
    completed = "Serviço finalizado! Veículo compactado.",
    carrying = "Você está carregando uma peça, leve para a pilha!",
    no_value = "Veículo sem valor ou não encontrado."
}