local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
emP = Tunnel.getInterface("emp_hospital")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local macas = {
    { ['x'] = 1126.46, ['y'] = -1591.09, ['z'] = 35.39, ['x2'] = 1126.52, ['y2'] = -1592.21, ['z2'] = 36.31, ['h'] = 281.92 }, --- verificado
    { ['x'] = 1126.38, ['y'] = -1587.31, ['z'] = 35.39, ['x2'] = 1126.44, ['y2'] = -1588.38, ['z2'] = 36.31, ['h'] = 281.92 }, --- verificado
    { ['x'] = 1126.32, ['y'] = -1583.52, ['z'] = 35.39, ['x2'] = 1126.35, ['y2'] = -1584.35, ['z2'] = 36.31, ['h'] = 281.92 }, --- verificado
    { ['x'] = 1126.64, ['y'] = -1579.74, ['z'] = 35.39,['x2'] = 1126.41, ['y2'] = -1580.64, ['z2'] = 36.31, ['h'] = 281.92 }, --- verificado
    { ['x'] = 1132.16, ['y'] = -1579.63, ['z'] = 35.39, ['x2'] = 1133.2, ['y2'] = -1579.67, ['z2'] = 36.31, ['h'] = 356.38 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEITANDO
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		local ms = 1000
		for k,v in pairs(macas) do
			local ped = PlayerPedId()
			local x,y,z = table.unpack(GetEntityCoords(ped))
			local bowz,cdz = GetGroundZFor_3dCoord(v.x,v.y,v.z)
			local distance = GetDistanceBetweenCoords(v.x,v.y,cdz,x,y,z,true)
			if distance <= 1.5 then
				ms = 1
				drawTxt("~r~E~w~  DEITAR    ~g~G~w~  TRATAMENTO",4,0.5,0.93,0.50,255,255,255,180)
				if IsControlJustPressed(0,38) then
					SetEntityCoords(ped,v.x2,v.y2,v.z2)
					SetEntityHeading(ped,v.h)
					vRP._playAnim(false,{{"amb@world_human_sunbathe@female@back@idle_a","idle_a"}},true)
				end
				if IsControlJustPressed(0,47) then
					if emP.checkServices() then
						TriggerEvent('tratamento-macas')
						TriggerEvent('resetDiagnostic')
						TriggerEvent('resetWarfarina')
						SetEntityCoords(ped,v.x2,v.y2,v.z2)
						SetEntityHeading(ped,v.h)
						vRP._playAnim(false,{{"amb@world_human_sunbathe@female@back@idle_a","idle_a"}},true)
					else
						TriggerEvent("Notify","aviso","Existem paramédicos em serviço.")
					end
				end
			end
		end
		Wait(ms)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterNetEvent('event:deitarpaciente')
AddEventHandler('event:deitarpaciente',function()

	for k,v in pairs(macas) do
		local ped = PlayerPedId()
		local x,y,z = table.unpack(GetEntityCoords(ped))
		local bowz,cdz = GetGroundZFor_3dCoord(v.x,v.y,v.z)
		local distance = GetDistanceBetweenCoords(v.x,v.y,cdz,x,y,z,true)
		if distance <= 1.5 then
			SetEntityCoords(ped,v.x2,v.y2,v.z2)
			SetEntityHeading(ped,v.h)
			vRP._playAnim(false,{{"amb@world_human_sunbathe@female@back@idle_a","idle_a"}},true)
		end
	end

end)

function drawTxt(text,font,x,y,scale,r,g,b,a)
	SetTextFont(font)
	SetTextScale(scale,scale)
	SetTextColour(r,g,b,a)
	SetTextOutline()
	SetTextCentre(1)
	SetTextEntry("STRING")
	AddTextComponentString(text)
	DrawText(x,y)
end

RegisterNetEvent('tratamento-macas')
AddEventHandler('tratamento-macas',function()
	TriggerEvent("cancelando",true)
	repeat
		SetEntityHealth(PlayerPedId(),GetEntityHealth(PlayerPedId())+1)
		Citizen.Wait(60)
	until GetEntityHealth(PlayerPedId()) >= 400 or GetEntityHealth(PlayerPedId()) <= 100
	TriggerEvent("Notify","sucesso","Tratamento concluido.")
	TriggerEvent("cancelando",false)
end)