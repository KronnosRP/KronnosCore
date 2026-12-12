--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso bank: cl-bank.lua.

==========================================================
]]
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vSERVER = Tunnel.getInterface("bank")

local isBankOpened = false
local trans = {}
local allDaysValues = {}

-- TODAS AS COORDENADAS ORIGINAIS RESTAURADAS
local banks = {
	{ -1212.63,-330.80,37.78 }, { 149.85,-1040.71,29.37 }, { -2962.56,482.95,15.70 },
	{ -111.97,6469.19,31.62 }, { 1175.05,2706.90,38.09 }, { -351.02,-49.97,49.04 },
	{ 238.32,215.99,106.29 }, { 237.9,216.89,106.29 }, { 237.47,217.81,106.29 },
	{ 237.04,218.72,106.29 }, { 236.62,219.64,106.29 }, { 314.13,-279.09,54.17 }
}

local atmList = {
	{ 228.18,338.4,105.56 }, { 158.63,234.22,106.63 }, { -57.67,-92.62,57.78 },
	{ 356.97,173.54,103.07 }, { -1415.94,-212.03,46.51 }, { -1430.2,-211.08,46.51 },
	{ -1282.54,-210.9,42.44 }, { -1286.25,-213.44,42.44 }, { -1289.32,-226.82,42.44 },
	{ -1285.58,-224.28,42.44 }, { -1109.8,-1690.82,4.36 }, { 1686.84,4815.82,42.01 },
	{ 1701.21,6426.57,32.76 }, { 1822.66,3683.04,34.27 }, { 1171.56,2702.58,38.16 },
	{ 1172.5,2702.59,38.16 }, { -1091.49,2708.66,18.96 }, { -3144.38,1127.6,20.86 },
	{ 527.36,-160.69,57.09 }, { 285.45,143.39,104.17 }, { -846.27,-341.28,38.67 },
	{ -846.85,-340.2,38.67 }, { -721.06,-415.56,34.98 }, { -1410.34,-98.75,52.42 },
	{ -1409.78,-100.49,52.39 }, { -712.9,-818.92,23.72 }, { -710.05,-818.9,23.72 },
	{ -660.71,-854.07,24.48 }, { -594.58,-1161.29,22.33 }, { -596.09,-1161.28,22.33 },
	{ -821.64,-1081.91,11.12 }, { 155.93,6642.86,31.59 }, { 174.14,6637.94,31.58 },
	{ -283.01,6226.11,31.49 }, { -95.55,6457.19,31.46 }, { -97.3,6455.48,31.46 },
	{ -132.93,6366.52,31.48 }, { -386.74,6046.08,31.49 }, { 24.47,-945.96,29.35 },
	{ 5.24,-919.83,29.55 }, { 295.77,-896.1,29.22 }, { 296.47,-894.21,29.23 },
	{ 1138.22,-468.93,66.73 }, { 1166.97,-456.06,66.79 }, { 1077.75,-776.54,58.23 },
	{ 289.1,-1256.8,29.44 }, { 288.81,-1282.37,29.64 }, { -1571.05,-547.38,34.95 },
	{ -1570.12,-546.72,34.95 }, { -1305.4,-706.41,25.33 }, { -2072.36,-317.28,13.31 },
	{ -2295.48,358.13,174.6 }, { -2294.7,356.46,174.6 }, { -2293.92,354.8,174.6 },
	{ 2558.75,351.01,108.61 }, { 89.69,2.47,68.29 }, { -866.69,-187.75,37.84 },
	{ -867.62,-186.09,37.84 }, { -618.22,-708.89,30.04 }, { -618.23,-706.89,30.04 },
	{ -614.58,-704.83,31.24 }, { -611.93,-704.83,31.24 }, { -537.82,-854.49,29.28 },
	{ -526.62,-1222.98,18.45 }, { -165.15,232.7,94.91 }, { -165.17,234.78,94.91 },
	{ -303.25,-829.74,32.42 }, { -301.7,-830.01,32.42 }, { -203.81,-861.37,30.26 },
	{ 119.06,-883.72,31.12 }, { 112.58,-819.4,31.34 }, { 111.26,-775.25,31.44 },
	{ 114.43,-776.38,31.41 }, { -256.23,-715.99,33.53 }, { -258.87,-723.38,33.48 },
	{ -254.42,-692.49,33.6 }, { -28.0,-724.52,44.23 }, { -30.23,-723.69,44.23 },
	{ -1315.75,-834.69,16.95 }, { -1314.81,-835.96,16.95 }, { -2956.86,487.64,15.47 },
	{ -2956.89,487.63,15.47 }, { -2958.98,487.73,15.47 }, { -3043.97,594.56,7.73 },
	{ -3241.17,997.6,12.55 }, { -1205.78,-324.79,37.86 }, { -1205.02,-326.3,37.84 },
	{ 147.58,-1035.77,29.34 }, { 146.0,-1035.17,29.34 }, { 33.18,-1348.24,29.49 },
	{ 2558.51,389.48,108.61 }, { 1153.65,-326.78,69.2 }, { -717.71,-915.66,19.21 },
	{ 380.75,323.39,103.56 }, { -3240.58,1008.59,12.82 }, { 1735.24,6410.52,35.03 },
	{ 540.31,2671.14,42.16 }, { 1968.07,3743.57,32.33 }, { 2683.1,3286.55,55.23 },
	{ 1703.0,4933.6,42.06 }, { -1827.3,784.88,138.3 }, { -3040.72,593.11,7.9 },
	{ -556.12,-205.21,38.22 }, { 1099.77,207.12,-49.44 }
}

-- LOOP OTIMIZADO DE PERFORMANCE (Mantém 0.00ms quando distante)
Citizen.CreateThread(function()
	while true do
		local idle = 1000
		local ped = PlayerPedId()
		local playercoords = GetEntityCoords(ped)
		
		if not isBankOpened then
			for _, coords in ipairs(banks) do
                local dist = #(playercoords - vec3(coords[1], coords[2], coords[3]))
				if dist < Config.BankDistance then
					idle = 0
					DrawText3D(coords[1], coords[2], coords[3], "~w~E - ACESSAR BANCO")
					if IsControlJustPressed(0,38) then openBank() end
				end
			end
			for _, coords in ipairs(atmList) do
                local dist = #(playercoords - vec3(coords[1], coords[2], coords[3]))
				if dist < Config.ATMDistance then
					idle = 0
					DrawText3D(coords[1], coords[2], coords[3], "~w~E - ACESSAR ATM")
					if IsControlJustPressed(0,38) then openBank() end
				end
			end
		end
		Citizen.Wait(idle)
	end
end)

function DrawText3D(x, y, z, text)
	local onScreen,_x,_y=World3dToScreen2d(x,y,z)
	if onScreen then
		SetTextScale(0.35, 0.35)
		SetTextFont(4)
		SetTextColour(255, 255, 255, 215)
		SetTextEntry("STRING")
		SetTextCentre(1)
		AddTextComponentString(text)
		DrawText(_x,_y)
	end
end

function openBank()
	if isBankOpened then return end
	isBankOpened = true
	
	local data = vSERVER.GetPlayerInfo()
	if not data then isBankOpened = false return end
	
	local multas = vSERVER.requestFines()
	local cb, identifier, allDays = vSERVER.GetOverviewTransactions()
	
	trans = cb
	allDaysValues = allDays
	
	SetNuiFocus(true, true)
	SendNUIMessage({
		action = 'bankmenu',
		playerName = data.playerName,
		playerBankMoney = data.playerBankMoney,
		walletMoney = data.walletMoney,
		db = trans,
		multas = multas,
		graphDays = allDaysValues,
	})
end

RegisterNUICallback("action", function(data, cb)
	if data.action == "close" then
		isBankOpened = false
		SetNuiFocus(false, false)
	elseif data.action == "deposit" and tonumber(data.value) > 0 then
		TriggerServerEvent('bank:DepositMoney', tonumber(data.value))
	elseif data.action == "withdraw" and tonumber(data.value) > 0 then
		TriggerServerEvent('bank:WithdrawMoney', tonumber(data.value))
	elseif data.action == "transfer" and tonumber(data.value) > 0 then
		TriggerServerEvent('bank:TransferMoney', tonumber(data.value), data.iban)
	end
	cb('ok')
end)

RegisterNUICallback("finesPayment",function(data, cb)
	if data.price ~= nil then
		vSERVER.finesPayment(data.id, data.price)
	end
	cb('ok')
end)

RegisterNetEvent("bank:updateTransactions")
AddEventHandler("bank:updateTransactions", function(bank, wallet)
	if isBankOpened then
		local cb, id, allDays = vSERVER.GetOverviewTransactions()
		trans = cb
		allDaysValues = allDays
		SendNUIMessage({
			action = 'updatevalue',
			playerBankMoney = bank,
			walletMoney = wallet,
			db = trans,
			graphDays = allDaysValues
		})
	end
end)

RegisterNetEvent("bank:updateFines")
AddEventHandler("bank:updateFines", function(bank, wallet)
    if isBankOpened then
        local multas = vSERVER.requestFines()
        SendNUIMessage({
            action = 'updatevalue',
            playerBankMoney = bank,
            walletMoney = wallet,
			multas = multas
        })
    end
end)