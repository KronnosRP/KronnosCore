--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_notify: config.lua.

==========================================================
]]
Config = {}
Config.Position = 'top-right'
Config.DefaultTime = 5000

Config.Types = {
    ['sucesso'] = {
        color = '#2ecc71', -- Verde
        icon = 'fa-solid fa-check',
        anim = 'pulse', -- Animação do ícone
        title = 'SUCESSO'
    },
    ['negado'] = {
        color = '#e74c3c', -- Vermelho
        icon = 'fa-solid fa-xmark',
        anim = 'shake',
        title = 'ERRO'
    },
    ['erro'] = {
        color = '#e74c3c', -- Vermelho
        icon = 'fa-solid fa-xmark',
        anim = 'shake',
        title = 'ERRO'
    },
    ['aviso'] = {
        color = '#f1c40f', -- Amarelo
        icon = 'fa-solid fa-exclamation',
        anim = 'wobble',
        title = 'AVISO'
    },
    ['importante'] = {
        color = '#f1c40f', -- Amarelo
        icon = 'fa-solid fa-exclamation',
        anim = 'wobble',
        title = 'AVISO'
    },
    ['informacao'] = {
        color = '#3498db', -- Azul
        icon = 'fa-solid fa-info',
        anim = 'rotate',
        title = 'INFO'
    },
    ['policia'] = {
        color = '#34495e',
        icon = 'fa-solid fa-shield-halved',
        anim = 'pulse',
        title = 'QTH'
    },
    ['hospital'] = {
        color = '#e84393',
        icon = 'fa-solid fa-heart-pulse',
        anim = 'beat',
        title = 'SAMU'
    }
}