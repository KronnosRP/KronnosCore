--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_cameras: config.lua.

==========================================================
]]

---------------------------------------------
--Desenvolvedor Kronnos Discord: kronnossxyz
----------------------------------------------

Config = {}



Config.Permission = "policia.permissao" 

-- Comando para abrir o painel
Config.Command = "cameras"

-- Modelo do suporte da câmera (Prop)
Config.PropModel = "prop_cctv_cam_06a"

-- Distância para renderizar o objeto (otimização)
Config.RenderDistance = 50.0

-- Teclas de Controle
Config.Keys = {
    Close = 177, -- BACKSPACE / ESC
    RotSpeed = 0.5, -- Velocidade de rotação
    ZoomSpeed = 1.0 -- Velocidade do zoom
}