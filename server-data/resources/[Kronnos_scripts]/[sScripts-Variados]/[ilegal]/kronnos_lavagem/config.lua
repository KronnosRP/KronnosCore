--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_lavagem: config.lua.

==========================================================
]]
Config = {}

-- Configurações Gerais
Config.ItemSujo = "dinheirosujo" -- Nome do item no inventário
Config.Taxa = 0.30 -- 30% de taxa
Config.Minimo = 1000 -- Valor mínimo para lavar
Config.Maximo = 5000000 -- Valor máximo por transação

-- Configurações de Interação (NOVAS)
Config.MarkerDistance = 10.0 -- Distância para ver o marker no chão
Config.InteractDistance = 1.5 -- Distância para aparecer a mensagem de pressionar E

-- LOCAIS DE LAVAGEM (Adicione suas coordenadas aqui)
Config.Locais = {
    -- Exemplo 1:
    {x = -74.21, y = -820.0, z = 326.17 }, 
    
    -- Exemplo 2:
    { x = -615.92, y = -1228.11, z = 16.16 },
    
    -- Adicione mais linhas conforme necessário:
    -- { x = COORD_X, y = COORD_Y, z = COORD_Z },
}

Config.Permissao = "Yakuza.permissao"-- Permissão vRP (nil para todos, ou ex: "lavagem.permissao")

-- Webhook Discord
Config.Webhook = "SUA_URL_DO_WEBHOOK_AQUI"
Config.WebhookNome = "Kronnos Lavagem"
Config.WebhookAvatar = "https://i.imgur.com/link_da_logo.png"

-- Textos
Config.Lang = {
    sucesso = "Você lavou R$%s e pagou R$%s de taxa.",
    erro_qtd = "Você não possui essa quantidade de dinheiro sujo.",
    erro_min = "O valor mínimo para lavagem é de R$%s.",
    erro_max = "O valor máximo por vez é de R$%s.",
    sem_perm = "Você não tem permissão para acessar o sistema financeiro.",
    invalido = "Valor inválido detectado.",
    interagir = "Pressione ~b~E~w~ para acessar o sistema de lavagem." -- Novo texto
}