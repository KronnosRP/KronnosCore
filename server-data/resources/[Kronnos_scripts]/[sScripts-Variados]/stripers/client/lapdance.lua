local Keys = {
  ["ESC"] = 322, ["F1"] = 288, ["F2"] = 289, ["F3"] = 170, ["F5"] = 166, ["F6"] = 167, ["F7"] = 168, ["F8"] = 169, ["F9"] = 56, ["F10"] = 57,
  ["~"] = 243, ["1"] = 157, ["2"] = 158, ["3"] = 160, ["4"] = 164, ["5"] = 165, ["6"] = 159, ["7"] = 161, ["8"] = 162, ["9"] = 163, ["-"] = 84, ["="] = 83, ["BACKSPACE"] = 177,
  ["TAB"] = 37, ["Q"] = 44, ["W"] = 32, ["E"] = 38, ["R"] = 45, ["T"] = 245, ["Y"] = 246, ["U"] = 303, ["P"] = 199, ["["] = 39, ["]"] = 40, ["ENTER"] = 18,
  ["CAPS"] = 137, ["A"] = 34, ["S"] = 8, ["D"] = 9, ["F"] = 23, ["G"] = 47, ["H"] = 74, ["K"] = 311, ["L"] = 182,
  ["LEFTSHIFT"] = 21, ["Z"] = 20, ["X"] = 73, ["C"] = 26, ["V"] = 0, ["B"] = 29, ["N"] = 249, ["M"] = 244, [","] = 82, ["."] = 81,
  ["LEFTCTRL"] = 36, ["LEFTALT"] = 19, ["SPACE"] = 22, ["RIGHTCTRL"] = 70,
  ["HOME"] = 213, ["PAGEUP"] = 10, ["PAGEDOWN"] = 11, ["DELETE"] = 178,
  ["LEFT"] = 174, ["RIGHT"] = 175, ["TOP"] = 27, ["DOWN"] = 173,
}
local recebendoLapdance = false
local usando = false
permacesso = false

CreateThread(function()
while true do 
Wait(2500)
if MeuOvoEsquerdo.checkativo() then 
		usando = true
	else 
		usando = false	
	end	

if MeuOvoEsquerdo.checkperm() then

	permacesso = true
else 
	permacesso = false	
end		

if MeuOvoEsquerdo.checksaque() then

	usandosaque = true
else 
	usandosaque = false	
end	

end	
	
end)

Citizen.CreateThread(function()

	
    while true do
    
    local Sleep = 500
		local coords = GetEntityCoords(GetPlayerPed(-1))
		
        if GetDistanceBetweenCoords(coords, 117.19, -1294.86, 28.42, true) < 3 then
			Sleep = 4
		if usando then	
		   DrawMarker(27, 117.19, -1294.86, 28.42, 1.0, 3.0, 3.0, 2, 1.0, 2.0, 1.0, 1.0, 1.0, 255, 0, 0, 150, false, true, 4, true, false, false, false)
		else
			DrawMarker(27, 117.19, -1294.86, 28.42, 1.0, 3.0, 3.0, 2, 1.0, 2.0, 1.0, 1.0, 1.0, 0, 255, 0, 150, false, true, 4, true, false, false, false)		
            if GetDistanceBetweenCoords(coords, 117.19, -1294.86, 28.42, true) < 1.5 then
             drawTxt("PRESSIONE  ~b~[E]~w~  PARA RECEBER UMA DANÇA ~y~PARTICULAR",4,0.5,0.93,0.50,255,255,255,180)
                   
			if IsControlPressed(0,  Keys['E']) then
			TriggerServerEvent('BjornStrip:Buy')
			Citizen.Wait(3000)
            end
        end
		end
		end
		Wait(Sleep)
    end
end) 

RegisterNetEvent('BjornStrip:lapdance')
AddEventHandler('BjornStrip:lapdance', function()
			RequestModel("s_f_y_stripper_02")
			while not HasModelLoaded("s_f_y_stripper_02") do
				Wait(0)
			end
			
			SetEntityHeading(GetPlayerPed(-1), 120.18)
			local PedLapdance = CreatePed(4, 0x6E0FB794, 117.48,-1301.47,28.27)
			RequestAnimDict("mini@strip_club@idles@stripper")
				while not HasAnimDictLoaded("mini@strip_club@idles@stripper") do
					Citizen.Wait(100)
				end
			TaskPlayAnim(PedLapdance, "mini@strip_club@idles@stripper", "stripper_idle_02", 8.0, -8.0, -1, 0, 0, false, false, false)
			recebendoLapdance = true
			lapdance()
			SetEntityCoords(GetPlayerPed(-1), 116.88, -1295.04, 28.42) 
			SetEntityHeading(PedLapdance, 22.67)
			FreezeEntityPosition(PedLapdance, true)
			TaskGoToCoordAnyMeans(GetPlayerPed(-1), 115.64,-1295.38,29.27, 1.0, 0, 0, 786603, 1.0) 
			Wait(500)
			TaskGoToCoordAnyMeans(GetPlayerPed(-1), 116.5,-1298.87,29.27, 1.0, 0, 0, 786603, 1.0) 
			Wait(2000)			
			TaskGoToCoordAnyMeans(GetPlayerPed(-1), 115.36,-1304.38,29.3, 1.0, 0, 0, 786603, 1.0) 
			Wait(3000)
			FreezeEntityPosition(PedLapdance, false)
			Wait(100)
			
			TaskGoToCoordAnyMeans(PedLapdance, 114.75,-1302.44,29.3, 202.93, 0, 0, 0, 0xbf800000) 
			
			Wait(2300)
			
			TaskGoToCoordAnyMeans(PedLapdance, 115.19,-1303.8,29.3, 207.93, 0, 0, 0, 0xbf800000) 
			
			Wait(2000)
			FreezeEntityPosition(PedLapdance, true)
			SetEntityHeading(PedLapdance, 208.6)
			RequestAnimDict("mini@strip_club@private_dance@part2")
				while not HasAnimDictLoaded("mini@strip_club@private_dance@part2") do
					Citizen.Wait(100)
				end
			TaskPlayAnim(PedLapdance, "mini@strip_club@private_dance@part2", "priv_dance_p2", 8.0, -8.0, -1, 0, 0, false, false, false)
			Wait(25000)
			Wait(5000)
			RequestAnimDict("mini@strip_club@backroom@")
				while not HasAnimDictLoaded("mini@strip_club@backroom@") do
					Citizen.Wait(100)
				end
			TaskPlayAnim(PedLapdance, "mini@strip_club@backroom@", "stripper_b_backroom_idle_b", 8.0, -8.0, -1, 0, 0, false, false, false)
			Wait(5000)
			FreezeEntityPosition(PedLapdance, false)
			TaskGoToCoordAnyMeans(PedLapdance, 113.56,-1300.88,29.3, 286.93, 0, 0, 0, 0xbf800000) 
			Wait(1000)
			TaskGoToCoordAnyMeans(PedLapdance, 111.18,-1302.55,29.3, 286.93, 0, 0, 0, 0xbf800000) 
			Wait(2000)
			RequestAnimDict("mini@strip_club@idles@stripper")
				while not HasAnimDictLoaded("mini@strip_club@idles@stripper") do
					Wait(100)
				end
			TaskPlayAnim(PedLapdance, "mini@strip_club@idles@stripper", "stripper_idle_02", 8.0, -8.0, -1, 0, 0, false, false, false)
			SetEntityHeading(PedLapdance, 308.6)
			recebendoLapdance = false
			Wait(10000)
			DeleteEntity(PedLapdance)
			MeuOvoEsquerdo.setativo()
end)

function lapdance()
Citizen.CreateThread(function()

	while recebendoLapdance do

	Citizen.Wait(0)
				
		local coords = GetEntityCoords(GetPlayerPed(-1))
		if GetDistanceBetweenCoords(coords, 115.41,-1304.46,29.3-1, true) < 1.2 and recebendoLapdance then  
		
			local dict = "mini@strip_club@lap_dance_2g@ld_2g_reach"
			RequestAnimDict(dict)
				while not HasAnimDictLoaded(dict) do
					Citizen.Wait(100)
				end
			SetEntityCoords(GetPlayerPed(-1), 115.73,-1304.76,29.3-1.5) 
			FreezeEntityPosition(GetPlayerPed(-1), true)
			SetEntityHeading(GetPlayerPed(-1), 31.22)
			TaskPlayAnim(GetPlayerPed(-1), dict, "ld_2g_sit_idle", 8.0, -8.0, -1, 0, 0, false, false, false)
			repeat
			TaskPlayAnim(GetPlayerPed(-1), dict, "ld_2g_sit_idle", 8.0, -8.0, -1, 0, 0, false, false, false)
			Citizen.Wait(550)
			until(recebendoLapdance == false)
			FreezeEntityPosition(GetPlayerPed(-1), false)
			SetEntityCoords(GetPlayerPed(-1), 115.41,-1304.46,29.3) 
			Citizen.Wait(200)
			TaskGoToCoordAnyMeans(GetPlayerPed(-1), 117.48, -1294.82, 28.43, 1.0, 0, 0, 786603, 1.0)
			Citizen.Wait(5800)
			
		end
	if recebendoLapdance then
			SetFollowPedCamViewMode(4)
	end	
	if recebendoLapdance then
			DisableControlAction(2, 24, true)
			DisableControlAction(2, 257, true)
			DisableControlAction(2, 25, true)
			DisableControlAction(2, 263, true)
			DisableControlAction(2, Keys['W'], true)
			DisableControlAction(2, Keys['A'], true)
			DisableControlAction(2, Keys['S'], true) 
			DisableControlAction(2, Keys['D'], true)
		end
	end
end)
end