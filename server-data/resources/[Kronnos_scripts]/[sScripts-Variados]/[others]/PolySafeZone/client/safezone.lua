-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONEXÃO
-----------------------------------------------------------------------------------------------------------------------------------------
vRP = Proxy.getInterface("vRP")
vRPGserver = Tunnel.getInterface("PolySafeZone")
-----------------------------------------------------------------------------------------------------------------------------------------
local job = ""
local grade = 0
local display = false

if UseESX then
	Citizen.CreateThread(function()
		local ESX = nil -- dont need make this global it just for get job one time
		while ESX == nil do
			TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
			Citizen.Wait(10)
		end

		while ESX.GetPlayerData().job == nil do
			Citizen.Wait(100)
		end

		job = ESX.GetPlayerData().job.name
		grade = ESX.GetPlayerData().job.grade
	end)

	RegisterNetEvent("esx:setJob")
	AddEventHandler("esx:setJob",function(NewJob)
		job = NewJob.name
		grade = NewJob.grade
	end)
end

--[[
RegisterCommand("on", function()
    Citizen.CreateThread(function()
      TriggerEvent('nui:on', true)
    end)
end)
  


  RegisterCommand("off", function()
    Citizen.CreateThread(function()
        TriggerEvent("nui:off", true)
    end)
  end)

 ////////////////////////////////////////// ]]

RegisterNetEvent('nui:on')
AddEventHandler('nui:on', function()
	SendNUIMessage({
		type = "uisafe",
		display = true
	})
end)

RegisterNetEvent('nui:off')
AddEventHandler('nui:off', function()
	SendNUIMessage({
		type = "uisafe",
		display = false
	})
end)

local AllCreatedZones = {}

Citizen.CreateThread(function()
	TriggerEvent('nui:off')
	for k,v in pairs(AllZones) do
		local TempZone = nil
		local TempTable = {}
		for k2,v2 in ipairs(v.Zones) do
			TempZone = PolyZone:Create(v2.Coords, {
				name = k .. "_" .. k2,
				minZ = v2.minZ,
				maxZ = v2.maxZ,
				debugPoly = v.Debug,
				debugGrid = v.Debug,
			})
			table.insert(TempTable,TempZone)
		end
		if #TempTable > 1 then
			TempZone = ComboZone:Create(TempTable, {name= k .. "_combo"})
			
			TempZone:onPlayerInOut(function(isPointInside, point, zone)
				EnteredZone(isPointInside,k)
			end, CheckLoopTime)
		else
			TempZone:onPointInOut(PolyZone.getPlayerPosition, function(isPointInside, point, zone)
				EnteredZone(isPointInside,k)
			end, CheckLoopTime)
		end
	end
end)

local IsLoopStarted = false
local IsPlayerCanAttackInSafeZone = nil
local UnarmedHash = `WEAPON_UNARMED`
local WhatIsLastLoop = ""

function EnteredZone(isPointInside,Name)
	local InZone,Name = InZone,Name
	if isPointInside and WhatIsLastLoop ~= Name then
		Citizen.CreateThread(function()
			WhatIsLastLoop = Name
			IsLoopStarted = true
--			TriggerEvent("Notify", "sucesso", "Você entrou na SafeZone")
			TriggerEvent('nui:on')
--			local cargo = vRPGserver.Identidade()
			while WhatIsLastLoop == Name do
--				if not WhiteListedJobs[string.lower(cargo)] or not WhiteListedJobs[string.lower(cargo)][Name] then -- check player can attack in safezone or not
				if not WhiteListedJobs[job] or not WhiteListedJobs[job][Name] and (WhiteListedJobs[job][Name] <= grade) then -- check player can attack in safezone or not
--					print("bloqueado")
					local player = PlayerPedId() 
--					SetCurrentPedWeapon(player, UnarmedHash,true)
					NetworkSetFriendlyFireOption(false)

					DisablePlayerFiring(PlayerPedId(),true)
					DisableControlAction(0, 140, true) -- R
					DisableControlAction(0, 25, true) -- BOTÂO DIREITO DO MOUSE
					IsPlayerCanAttackInSafeZone = false
					Citizen.Wait(3)
				else
					IsPlayerCanAttackInSafeZone = true
					Citizen.Wait(500) -- Delay para se caso alguem mudar de cargo 
				end
			end
--			TriggerEvent("Notify", "sucesso", "Você saiu da SafeZone")
			NetworkSetFriendlyFireOption(true)
			IsPlayerCanAttackInSafeZone = nil
			IsLoopStarted = false
			TriggerEvent('nui:off')

		end)
	else
		WhatIsLastLoop = ""
	end
end

AddEventHandler('onResourceStop', function(resourceName)
	if (GetCurrentResourceName() ~= resourceName) then
		return
	end
	for i = 1, #AllCreatedZones do
		AllCreatedZones[i]:destroy() -- if restart script destroy old zones
	end
end)

-- Exports --
InSafeZone = function()
    return IsLoopStarted
end

exports("InSafeZone", InSafeZone)

SafeZoneName = function()
    return WhatIsLastLoop
end

exports("SafeZoneName", SafeZoneName)

CanAttackInSafeZone = function()
    return IsPlayerCanAttackInSafeZone
end

exports("CanAttackInSafeZone", CanAttackInSafeZone)

SetJobAndGrade = function(NewJob,NewGrade)
	job = NewJob
	grade = NewGrade
end

exports("SetJobAndGrade", SetJobAndGrade)
