local Tunnel = module("vrp", "lib/tunnel")
local Proxy = module("vrp", "lib/proxy")
vRP = Proxy.getInterface("vRP")

MeuOvoEsquerdo = Tunnel.getInterface("Stripers")

usandosaque = false

local saquex, saquey, saquez = 94.28,-1295.22,29.26

local money = {
	[1] = {107.82,-1294.78,28.26},
	[2] = {106.88,-1292.45,28.26},
	[3] = {106.38,-1290.27,28.26},
	[4] = {104.14,-1288.64,28.26},
	[5] = {101.75,-1288.04,28.26},
	[6] = {111.01,-1281.98,28.26},
	[7] = {122.85,-1295.48,29.27},
	[8] = {123.46,-1288.03,28.26},
	[9] = {105.51,-933.74,87.97},
}

Citizen.CreateThread(
	function()
		while true do
			local CrazySleep = 300
			local ped = PlayerPedId()
			local cordplayer = GetEntityCoords(ped)
			for k, v in pairs(money) do
				local cordmoney = vector3(v[1], v[2], v[3])

				local distance = #(cordplayer - cordmoney)
				if distance <= 5 then
					CrazySleep = 4
					DrawMarker(27, v[1], v[2], v[3] - 1, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 255, 0, 0, 150, 0, 0, 2, 1, nil, nil, false)
					if distance <= 1.2 then
						drawTxt(
							"PRESSIONE  ~b~[E]~w~  PARA DAR R$~y~" .. config.moneydancarina .. "~w~ PARA A DANÇARINA",
							4,
							0.5,
							0.93,
							0.50,
							255,
							255,
							255,
							180
						)

						if IsControlJustPressed(0, 38) and MeuOvoEsquerdo.pagarputa() then
							TriggerEvent("cancelando", true)
							print("AQQQdentrod")
							vRP.playAnim(false, {{"anim@mp_player_intcelebrationfemale@raining_cash", "raining_cash"}}, true)
							cash = CreateObject(GetHashKey("prop_cash_pile_01"), 0, 0, 0, true, true, true)
							AttachEntityToEntity(
								cash,
								GetPlayerPed(-1),
								GetPedBoneIndex(GetPlayerPed(-1), 18905),
								0.12,
								0.01,
								0.05,
								300.00,
								180.0,
								0.0,
								true,
								true,
								false,
								true,
								1,
								true
							)
							Wait(1000)
							RequestNamedPtfxAsset("core")
							UseParticleFxAssetNextCall("core")
							local fx =
								StartParticleFxNonLoopedOnEntity(
								"ent_brk_banknotes",
								PlayerPedId(),0.0,0.0,1.0,0.0,0.0,0.0,1.0,false,false,false)
								FreezeEntityPosition(PlayerPedId(), true)
							Wait(3000)
							vRP._stopAnim(source, false)
							FreezeEntityPosition(PlayerPedId(), false)
							ClearPedTasksImmediately(PlayerPedId())
							TriggerEvent("cancelando", source, false)
							vRP._DeletarObjeto(source)
							DeleteEntity(cash)
							vRP._DeletarObjeto(cash)
						end
					end
				end
			end

			local cordrmoney = vector3(saquex, saquey, saquez)
			local distmoney = #(cordplayer - cordrmoney)
			if distmoney < 3 and permacesso then
				CrazySleep = 4
				if usandosaque then
					DrawMarker(27,saquex,saquey,saquez - 0.9,0,0,0,0,0,0,1.0,1.0,1.0,255,0,0,255,0,0,2,1,nil,nil,false)
				else
					DrawMarker(27,saquex,saquey,saquez - 0.9,0,0,0,0,0,0,1.0,1.0,1.0,0,255,0,255,0,0,2,1,nil,nil,false)

					if distmoney < 1.2 then
						drawTxt("PRESSIONE  ~b~[E]~w~  PARA SACAR OS LUCROS DA EMPRESA", 4, 0.5, 0.93, 0.50, 255, 255, 255, 180)
						if IsControlJustPressed(0, 38) then
							MeuOvoEsquerdo.setsaque()
							MeuOvoEsquerdo.saque()
						end
					end
				end
			end
			Wait(CrazySleep)
		end
	end
)

function drawTxt(text, font, x, y, scale, r, g, b, a)
	SetTextFont(font)
	SetTextScale(scale, scale)
	SetTextColour(r, g, b, a)
	SetTextOutline()
	SetTextCentre(1)
	SetTextEntry("STRING")
	AddTextComponentString(text)
	DrawText(x, y)
end
