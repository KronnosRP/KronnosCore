--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso vrp_doorchime: config.lua.

==========================================================
]]
Config = {}

Config.Debug = true
Config.Volume = 0.5
Config.Cooldown = 1113000

Config.SoundType = 'custom_ui' 
Config.SoundName = "chime.mp3" 
Config.SoundRef = "HUD_FRONTEND_DEFAULT_SOUNDSET"

Config.Doors = {
{ label = "departamento 1", coords = vector3(29.135, -1349.482, 29.317), size = vector3(1.5, 1.5, 2.5), heading = 354.17 },
{ label = "loja de roupas 1", coords = vector3(82.138, -1391.330, 29.388), size = vector3(1.5, 1.5, 2.5), heading = 99.29 },
{ label = "loja de arma 1", coords = vector3(17.181, -1115.395, 29.791), size = vector3(1.5, 1.5, 2.5), heading = 348.55 },
{ label = "conce 1", coords = vector3(-60.349, -1093.974, 26.673), size = vector3(1.5, 1.5, 2.5), heading = 339.93 },
{ label = "conce 2", coords = vector3(-38.350, -1108.972, 26.437), size = vector3(1.5, 1.5, 2.5), heading = 350.84 },
{ label = "loja de roupas 2", coords = vector3(417.881, -807.516, 29.398), size = vector3(1.5, 1.5, 2.5), heading = 262.17 },
{ label = "loja de roupas 3", coords = vector3(127.277, -211.524, 54.557), size = vector3(1.5, 1.5, 2.5), heading = 149.90 },
{ label = "babearia 1)", coords = vector3(-30.717, -147.826, 57.077), size = vector3(1.5, 1.5, 2.5), heading = 164.45 },
{ label = "loja de tatuagem 1", coords = vector3(320.879, 178.075, 103.540), size = vector3(1.5, 1.5, 2.5), heading = 242.64 },
{ label = "departamento 3", coords = vector3(376.314, 322.860, 103.442), size = vector3(1.5, 1.5, 2.5), heading = 335.11 },
{ label = "loja departamento 3", coords = vector3(1159.430, -326.876, 69.220), size = vector3(1.5, 1.5, 2.5), heading = 17.23 },
{ label = "Loja roupas 4", coords = vector3(-716.281, -156.804, 37.186), size = vector3(1.5, 1.5, 2.5), heading = 20.82 }

}