---------------------------------------------------------------------------------------------------------------------------------------------------
--------- TUNNEL
---------------------------------------------------------------------------------------------------------------------------------------------------

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

src = {}
Tunnel.bindInterface(GetCurrentResourceName(), src)
vSERVER = Tunnel.getInterface(GetCurrentResourceName())

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- VARIABLES
---------------------------------------------------------------------------------------------------------------------------------------------------

local farmando = false
local pos = 1
local blips = nil
local typefarm = 'none'

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- THREADS
---------------------------------------------------------------------------------------------------------------------------------------------------

Citizen.CreateThread(function()

    while true do
        local idle = 1000
        for k,v in pairs(cfg.geral) do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = #(vector3(coords.x,coords.y,coords.z) - vector3(v.inicio[1],v.inicio[2],v.inicio[3]))

            if not farmando then
                if distance <= 5.0 then
                    idle = 1
                    typefarm = k
                    DrawMarker(27,v.inicio[1],v.inicio[2],v.inicio[3]-0.97,0,0,0,0,0,0,0.7,0.7,0.3,0,255,249,249,0,0,0,1)
                    if distance <= 3.0 then
                        idle = 1
                        DrawText3D(v.inicio[1],v.inicio[2],v.inicio[3], "~w~[~r~"..k.."~w~]<br>"..cfg.lang['bliptxt'].."")
                        if distance <= 2.0 and IsControlJustPressed(0, 38) and vSERVER.checkPerm(v.permissao) then                                                    
                            farmando = true
                            criandoblip(cfg.geral[typefarm].rotas[1][1],cfg.geral[typefarm].rotas[1][2],cfg.geral[typefarm].rotas[1][3])                                                   
                        end
                    end
                end
            end
        end
    Citizen.Wait(idle)
    end
end)

Citizen.CreateThread(function()

    while true do
            local idle = 1000
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(vector3(coords.x,coords.y,coords.z) - vector3(cfg.geral[typefarm].rotas[pos][1],cfg.geral[typefarm].rotas[pos][2],cfg.geral[typefarm].rotas[pos][3]))

                if farmando then
                    if distance <= 20.0 then
                        idle = 1
                        DrawMarker(27,cfg.geral[typefarm].rotas[pos][1],cfg.geral[typefarm].rotas[pos][2],cfg.geral[typefarm].rotas[pos][3]-0.97,0,0,0,0,0,0,0.7,0.7,0.3,0,255,249,249,0,0,0,1)
                        if distance <= 3.0 then
                            idle = 1
                            DrawText3D(cfg.geral[typefarm].rotas[pos][1],cfg.geral[typefarm].rotas[pos][2],cfg.geral[typefarm].rotas[pos][3], cfg.lang['farmtxt'])
                            if distance <= 2.0 and IsControlJustPressed(0, 38) then
                                if checkOnVehicle() then
                                     
                                            if cfg.animation == true then 
                                                vRP._playAnim(false,{{"amb@medic@standing@tendtodead@idle_a","idle_a"}},true)
                                            end

                                                SetTimeout(500,function()
                                                TriggerEvent('cancelando',false)
                                                ClearPedTasks(PlayerPedId())
                                                end)

                                                checkFarm()

                                                if pos == #cfg.geral[typefarm].rotas then
                                                    pos = 1
                                                else
                                                    pos = pos + 1                                
                                                end

                                                if blips then
                                                    RemoveBlip(blips)
                                                end
                        
                                                criandoblip(cfg.geral[typefarm].rotas[pos][1],cfg.geral[typefarm].rotas[pos][2],cfg.geral[typefarm].rotas[pos][3])

                                end
                            end
                        end
                    end
                end
    Citizen.Wait(idle)
    end
end)

Citizen.CreateThread(function()
    while true do
    local idle = 1000
    if farmando then
        idle = 1
        drawTxt("~y~PRESSIONE ~r~F7 ~w~SE DESEJA FINALIZAR A ROTA ",4,0.270,0.905,0.45,255,255,255,200)
		drawTxt("VA ATÉ O DESTINO PARA COLETAR OS ~g~ITENS",4,0.270,0.93,0.45,255,255,255,200)
        if IsControlJustPressed(0, 168) then
            TriggerEvent('Notify','importante','Você cancelou a rota!',5000)
            pos = 1
            farmando = false
            RemoveBlip(blips)
        end
    end
        Citizen.Wait(idle)
    end
end)

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- FUNCTIONS
---------------------------------------------------------------------------------------------------------------------------------------------------

function checkFarm()
    for k,v in pairs(cfg.geral[typefarm].itens) do

        local itens = v.item
        local amount = math.random(v.min,v.max)

        vSERVER.giveFarm(itens,amount) 
    
    end
end

function checkOnVehicle()

    local ped = PlayerPedId()

    if cfg.invehicle then
        return true
    else
        if IsPedInAnyVehicle(ped) then
            TriggerEvent('Notify','importante','Saia do veículo para coletar!',5000)
            return false
        else
            return true
        end
    end
end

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

function DrawText3D(x, y, z, text)
	local onScreen,_x,_y = World3dToScreen2d(x,y,z)
	SetTextFont(4)
	SetTextScale(0.50,0.50)
	SetTextColour(255,255,255,150)
	SetTextEntry("STRING")
	SetTextCentre(1)
	AddTextComponentString(text)
	DrawText(_x,_y)
end

function criandoblip(x,y,z)
	blips = AddBlipForCoord(x,y,z)
	SetBlipSprite(blips,1)
	SetBlipColour(blips,5)
	SetBlipScale(blips,0.4)
	SetBlipAsShortRange(blips,false)
	SetBlipRoute(blips,true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Destino")
	EndTextCommandSetBlipName(blips)
end

---------------------------------------------------------------------------------------------------------------------------------------------------
--------- Mamute | https://discord.gg/S2dMBN7uFD | Contato: mamute_fps
---------------------------------------------------------------------------------------------------------------------------------------------------


