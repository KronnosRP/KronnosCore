--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_snippets: mamute.lua.

==========================================================
]]
------- PLACAS BR

--- IMAGE CONFIG HERE ---
imageUrl = "https://i.imgur.com/b1icsdb.png" -- Paste your image URL here (doesn't have to be from imgur)


-- The actual script --
local textureDic = CreateRuntimeTxd('duiTxd') -- Create custom texture dictionary only needs to be done once
local object = CreateDui(imageUrl, 600, 350) -- Load image into object
local handle = GetDuiHandle(object) -- Gets DUI handle from object
CreateRuntimeTextureFromDuiHandle(textureDic, "duiTex", handle) -- Creates the texture "duiTex" in the "duiTxd" dictionary
AddReplaceTexture('vehshare', 'plate01', 'duiTxd', 'duiTex') -- Applies "duiTex" from "duiTxd" to "plate01" from "vehshare"
AddReplaceTexture('vehshare', 'plate02', 'duiTxd', 'duiTex') -- Applies "duiTex" from "duiTxd" to "plate02" from "vehshare"
AddReplaceTexture('vehshare', 'plate03', 'duiTxd', 'duiTex') -- Applies "duiTex" from "duiTxd" to "plate03" from "vehshare"
AddReplaceTexture('vehshare', 'plate04', 'duiTxd', 'duiTex') -- Applies "duiTex" from "duiTxd" to "plate04" from "vehshare"
AddReplaceTexture('vehshare', 'plate05', 'duiTxd', 'duiTex') -- Applies "duiTex" from "duiTxd" to "plate05" from "vehshare"


local object = CreateDui('https://i.imgur.com/Q3uw6V7.png', 600, 350) -- this URL doesn't need to be edited, its just the 2d model for the plate -- Load image into object
local handle = GetDuiHandle(object) -- Gets DUI handle from object
CreateRuntimeTextureFromDuiHandle(textureDic, "duiTex2", handle) -- Creates the texture "duiTex" in the "duiTxd" dictionary
AddReplaceTexture('vehshare', 'plate01_n', 'duiTxd', 'duiTex2') -- Applies "duiTex2" from "duiTxd" to "plate01_n" from "vehshare"
AddReplaceTexture('vehshare', 'plate02_n', 'duiTxd', 'duiTex2') -- Applies "duiTex2" from "duiTxd" to "plate02_n" from "vehshare"
AddReplaceTexture('vehshare', 'plate03_n', 'duiTxd', 'duiTex2') -- Applies "duiTex2" from "duiTxd" to "plate03_n" from "vehshare"
AddReplaceTexture('vehshare', 'plate04_n', 'duiTxd', 'duiTex2') -- Applies "duiTex2" from "duiTxd" to "plate04_n" from "vehshare"
AddReplaceTexture('vehshare', 'plate05_n', 'duiTxd', 'duiTex2') -- Applies "duiTex2" from "duiTxd" to "plate05_n" from "vehshare"

----------------- NAO ATIRAR DENTRO DO CARRO

-- Citizen.CreateThread(function()
--     while true do
--         local timeDistance = 500
--         local ped = PlayerPedId()
--         if IsPedInAnyVehicle(ped) then
--             timeDistance = 4
--             local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
--             local speed = GetEntitySpeed(vehicle)*3.6
--             if GetEntityModel(vehicle) ~= GetHashKey('buzzard2') and GetEntityModel(vehicle) ~= GetHashKey('polmav') then
--                 timeDistance = 4
--                 if speed >= 40 or GetSelectedPedWeapon(ped) ~= GetHashKey("WEAPON_STUNGUN") then
--                     timeDistance = 4
--                     DisableControlAction(0, 69, true)
--                     DisableControlAction(0, 92, true)
--                 end
--             end
--         end
--         Citizen.Wait(timeDistance)
--     end
-- end)

-- -- SOCO N DA DANO      -------- Caso queira ligar novamente Apagar da linha 53 até a linha 64
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- Citizen.CreateThread(function()
--     while true do
--     N_0x4757f00bc6323cfe(GetHashKey("WEAPON_UNARMED"), 0.0) 
--     Wait(1)
--     end
-- end)
-- Citizen.CreateThread(function()
--     while true do
--         Wait(4)
--         SetPedSuffersCriticalHits(PlayerPedId(-1), true)
--     end
-- end)


-- CARRO N DA DANO  -------- Caso queira ligar novamente Apagar da linha 69 até a linha 80
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
    N_0x4757f00bc6323cfe(GetHashKey("WEAPON_RUN_OVER_BY_CAR"), 0.0)
    Wait(1)
    end
end)
Citizen.CreateThread(function()
    while true do
        Wait(4)
        SetPedSuffersCriticalHits(PlayerPedId(-1), true)
    end
end)


CreateThread(function() 
    StartAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE");
    SetAudioFlag("PoliceScannerDisabled",true); 
  end)
  -----------------------------------------------------------------------------------------------------------------------------------------
-- TREM NO MAPA
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
  SwitchTrainTrack(0, true)
  SwitchTrainTrack(3, true)
  N_0x21973bbf8d17edfa(0, 120000)
  SetRandomTrains(true)
end)