local menuactive1 = false
local pos = nil
local camPos = nil
local cam = -1
local aberto = false
function ToggleActionMenuhp(nome)
	menuactive1 = not menuactive1
	if menuactive1 then
		SetNuiFocus(true,true)
		--TransitionToBlurred(1000)
		SetCameraCoords()
		SendNUIMessage({ showmenu = true, set = cfg.info[nome] })
		aberto = true

	else
		SetNuiFocus(false)
		--TransitionFromBlurred(1000)
		SendNUIMessage({ hidemenu = true })
		DeleteCam()
		aberto = false
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
--[ BUTTON ]-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("ButtonClickhp",function(data,cb)
	if data == "fechar" then
		ToggleActionMenuhp()
	elseif data == "off-uniform" then
		TriggerServerEvent("off-uniform")
	else
		TriggerServerEvent("armario",data)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
--[ MENU ]-------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	SetNuiFocus(false,false)
	while true do
		wait = 1000
		local ped = PlayerPedId()
		if not aberto then
			local coords = GetEntityCoords(ped)
			for k,v in pairs(cfg.clothes) do
				local distance = Vdist(v.x,v.y,v.z,coords.x,coords.y,coords.z)
				if distance <= 5.0 then
					wait = 5
					-- Aqui você pode ajustar o valor de z para -0.97 para trazer o marcador para o nível do solo
					DrawMarker(27, v.x, v.y, v.z-0.97, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 1.0000, 0.2000, 220,220,220, 200, 0, 0, 0, 1)
					if distance <= 1.2 then
						if IsControlJustPressed(0,38) and vRPSend.checkOfficer(v.nome) then
							SetEntityHeading(PlayerPedId(),v.h)
							ToggleActionMenuhp(v.nome)
						end
					end
				end
			end
		end
		Citizen.Wait(wait)
	end
end)


function SetCameraCoords()
    local ped = PlayerPedId()
	RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(cam, false)
    
	if not DoesCamExist(cam) then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
		SetCamActive(cam, true)
        RenderScriptCams(true, true, 500, true, true)

        pos = GetEntityCoords(PlayerPedId())
        camPos = GetOffsetFromEntityInWorldCoords(PlayerPedId(), -1.0, 2.3, 0.0)
        SetCamCoord(cam, camPos.x, camPos.y, camPos.z+0.5)
        SetCamRot(cam,0.0,0.0,GetEntityHeading(PlayerPedId())+180)
    end
end

function DeleteCam()
	SetCamActive(cam, false)
	RenderScriptCams(false, true, 0, true, true)
	cam = nil
end
