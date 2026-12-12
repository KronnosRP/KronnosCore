local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
func = Tunnel.getInterface(GetCurrentResourceName())
fclient = {}
Tunnel.bindInterface(GetCurrentResourceName(), fclient)


---------------------------------------------------------------------------
-----------------------ANIMAÇÃO DE PARADO---------------------------
---------------------------------------------------------------------------

function LoadAnim(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(10)
    end
end

function freezeAnim(dict, anim, flag, keep)
    if not keep then
        ClearPedTasks(PlayerPedId())
    end
    LoadAnim(dict)
    TaskPlayAnim(PlayerPedId(), dict, anim, 2.0, 2.0, -1, flag or 1, 0, false, false, false)
    RemoveAnimDict(dict)
end

handsUp = false
handsup = function()
    handsUp = not handsUp
    if handsUp then
        freezeAnim("random@mugging3", "handsup_standing_base", 49)
    else
        freezeAnim("move_f@multiplayer", "idle")
    end
end



---------------------------------------------------------------------------
-----------------------CÂMERAS--------------------------
---------------------------------------------------------------------------

local cameras = {
    body = { coords = vec3(0.4, 2.1, 0.9), point = vec3(-0.7,-0.1,-0.2) }, 
    head = { coords = vec3(0.0, 0.7, 0.8), point = vec3(-0.1,0.0,0.6) },
    chest = { coords = vec3(0.0, 1.4, 0.7), point = vec3(-0.4,0.0,0.2) },
    legs = { coords = vec3(0.0, 1.3, 0.2), point = vec3(-0.4,0.0,-0.5) },
    feet = { coords = vec3(0.0, 0.8, -0.5), point = vec3(-0.25,0.0,-1.0) }
}


componentCams = {
    ["masks"] = "head",
    ["torsos"] = "chest",
    ["legs"] = "legs",
    ["bags"] = "chest",
    ["shoes"] = "feet",
    ["accessories"] = "body",
    ["undershirts"] = "chest",
    ["bodyArmors"] = "chest",
    ["decals"] = "body",
    ["tops"] = "chest",
    ["hats"] = "head",
    ["glasses"] = "head",
    ["ears"] = "head",
    ["watches"] = "legs",
    ["bracelets"] = "legs",
}

local activeCam

function interpCamera(cameraName)
    if cameras[cameraName] then
        if cameraName == activeCam then return end
        activeCam = cameraName
        local ped = PlayerPedId()
        local cam = cameras[cameraName]
        local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords)
        local tempCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord, 0,0,0, 50.0)
        local pointCoords = GetOffsetFromEntityInWorldCoords(ped,cam.point)
        SetCamActive(tempCam, true)
        SetCamActiveWithInterp(tempCam, fixedCam, 600, true, true)
        PointCamAtCoord(tempCam, pointCoords)
        CreateThread(function()
            Wait(600)
            DestroyCam(fixedCam)
            fixedCam = tempCam
        end)
    end
end


function createCamera()
    local ped = PlayerPedId()
    local groundCam = CreateCam("DEFAULT_SCRIPTED_CAMERA")
    if store and store.coords then
        SetEntityCoords(ped, store.coords.x, store.coords.y, store.coords.z-0.97)
        if store.h then
            SetEntityHeading(ped, store.h)
        end
    end
    AttachCamToEntity(groundCam, ped, 0.5, -1.6, 0.0)
    SetCamRot(groundCam, 0, 0.0, 0.0)
    SetCamActive(groundCam, true)
    RenderScriptCams(true, false, 1, true, true)
    activeCam = "body"
    local cam = cameras[activeCam]
    local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords)
    fixedCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord, 0,0,0, 50.0)
    local pointCoords = GetOffsetFromEntityInWorldCoords(ped,cam.point)
    PointCamAtCoord(fixedCam, pointCoords)
    SetCamActive(fixedCam, true)
    SetCamActiveWithInterp(fixedCam, groundCam, 1000, true, true)
    CreateThread(function()
        Wait(1000)
        DestroyCam(groundCam)
    end)
end

---------------------------------------------------------------------------
-----------------------DEIXAR OUTROS PLAYERS INVISÍVEIS--------------------------
---------------------------------------------------------------------------

function setPlayersVisible(bool)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, not bool)
    SetEntityInvincible(ped,false) -- COMENTAR CASO DE PROBLEMAS COM ANTI CHEAT
    if bool then
        for _, player in ipairs(GetActivePlayers()) do
            local otherPlayer = GetPlayerPed(player)
            if ped ~= otherPlayer then
                SetEntityVisible(otherPlayer, bool)
            end
        end
    else
        CreateThread(function()
            while inMenu do
                for _, player in ipairs(GetActivePlayers()) do
                    local otherPlayer = GetPlayerPed(player)
                    if ped ~= otherPlayer then
                        SetEntityVisible(otherPlayer, bool)
                    end
                end
                InvalidateIdleCam()
                Wait(1)
            end
        end)
    end
end



---------------------------------------------------------------------------
-----------------------LOJAS DE ROUPAS--------------------------
---------------------------------------------------------------------------


defaultPrices = {
    ["masks"] = 500,
    ["torsos"] = 500,
    ["legs"] = 500,
    ["bags"] = 500,
    ["shoes"] = 500,
    ["accessories"] = 500,
    ["undershirts"] = 500,
    ["bodyArmors"] = 500,
    ["decals"] = 500,
    ["tops"] = 500,
    ["hats"] = 500,
    ["glasses"] = 500,
    ["ears"] = 500,
    ["watches"] = 500,
    ["bracelets"] = 500,
}



customClothes = {
    ["test"] = {
        ['tops'] = {
            male = {
                defaultPrice = 500,
                type = "insert",
                [0] = true,
                [1] = true,
                [2] = 1000,
                [3] = true,
            }
        },

        ['glasses'] = {
            male = {
                defaultPrice = 500,
                type = "insert",
                [1] = { price = 250,
                    textures = {
                        [0] = { blocked = true }
                    }
                },
            }
        },

        ['legs'] = {
            male = {
                type = "remove",
                [0] = 5000,
                [1] = true,
                [2] = true,
                [3] = true,
            }
        },
    },


}

local blackList = {
    ['masks'] = { 
        ['120'] = { 
			['female'] = {
				['1'] = true,
			}
        }, 
		['247'] = { 
			['female'] = {
				['1'] = true,
			}
        }, 
        ['246'] = { 
			['male'] = {
				['2'] = true,
			}
        },
		['250'] = { 
			['male'] = {
				['2'] = true,
			}
        },
		['120'] = { 
			['male'] = {
				['2'] = true,
			}
        },
    },
	["accessory"] = {
		['192'] = { 
			["male"] = {
				['4'] = true,
			}
		},
		['193'] = { 
			["male"] = {
				['4'] = true,
			}
		},
	}
}

function checkBlacklist(comp, model, gender)
    local userId = LocalPlayer.state.userId
    if not userId then return true end 
    if not blackList[comp] then return true end
    if not blackList[comp][tostring(model)] then return true end
    if blackList[comp][tostring(model)][gender] then 
        return  blackList[comp][tostring(model)][gender][tostring(userId)]
    end
    return blackList[comp][tostring(model)][tostring(userId)]
end

function format(n)
	local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
	return left..(num:reverse():gsub('(%d%d%d)','%1.'):reverse())..right
end


function isCloth(index, value)
    return type(index) == "number" and type(value) == "table" -- verificar se está acessando o indice de uma roupa
end

isComponentBlocked = function(id, component)
    --if component == "bodyArmors" then return true end
    return customClothes[id] and customClothes[id][component] and customClothes[id][component].blocked
end

isClothBlocked = function(id, component, index, gender)
    if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] then
        local c = customClothes[id][component][gender]
        return (c.type == "insert" and (not c[index] or (type(c[index]) == "table" and c[index].blocked))) or (c.type == "remove" and c[index] and (type(c[index]) == "boolean" or (type(c[index]) == "table" and c[index].blocked)))
    end
    return not checkBlacklist(component, index, gender)
end

getBlockedComponentTextures = function(cloth, id, component, index, gender)
    for i = 0, cloth.textures do
        if not cloth[i] then
            cloth[i] = { blocked = false }
        else
            cloth[i].blocked = false
        end
        if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] and customClothes[id][component][gender][index] then
            local c = customClothes[id][component][gender][index]
            if type(c) == "table" and c.textures and c.textures[i] then
                cloth[i].blocked =  c.textures[i].blocked
            end
        end
    end
    return cloth
end

getClothPrice = function(id, component, index, gender)
    if id == "nation_creator" then return 0 end
    if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] then
        local c = customClothes[id][component][gender]
        if c[index] then
            local price = c[index]
            if type(price) == "table" then
                price = price.price or c.defaultPrice or defaultPrices[component]
            elseif type(price) == "boolean" then
                price = c.defaultPrice
            end
            return price
        else 
            return c.defaultPrice or defaultPrices[component]
        end
    end
    return defaultPrices[component]
end



getClothes = function(id)
    local clothes = getAllClothes()
    local gender = getGender()
    for component, v in pairs(clothes) do
        v.blocked = isComponentBlocked(id, component)
        for index, j in pairs(v) do
            if isCloth(index, j) then 
                j.price = getClothPrice(id, component, index, gender)
                j.blocked = isClothBlocked(id, component, index, gender)
                j = getBlockedComponentTextures(j, id, component, index, gender)
            end
        end
    end
    return clothes
end

getCartTotal = function(cart, initialClothes, storeId)
    local total = 0
    local gender = getGender()
    for component, index in pairs(cart) do
        if initialClothes[component] then
            local i = initialClothes[component][1]
            if index >= 0 and index ~= i then
                total = total + getClothPrice(storeId, component, index, gender)
            end
        end
    end
    return math.floor(total)
end


getPopupText = function(total) -- TEXTO QUE VAI APARECER NO POPUP NA HORA DE COMPRAR
    return "Você deseja pagar o valor de $ <b>"..format(total or 0).."</b> ?"
end

skinshops = {
    [1] = {
        clothes = getClothes, permission = nil, coords = vec3(77.69,-1399.37,29.37), h = 262.86, show = true
    },
    [2] = {
        clothes = getClothes, permission = nil, coords = vec3(-714.68,-147.41,37.41), h = 119.06, show = true
    },
    [3] = {
        clothes = getClothes, permission = nil, coords = vec3(-164.72,-310.14,39.73), h = 249.45, show = true
    },
    [4] = {
        clothes = getClothes, permission = nil, coords = vec3(423.25,-799.93,29.49), h = 189.93, show = true
    },
    [5] = {
        clothes = getClothes, permission = nil, coords = vec3(-826.72,-1078.83,11.32), h = 308.98, show = true
    },
    [6] = {
        clothes = getClothes, permission = nil, coords = vec3(-1446.59,-231.46,49.81), h = 39.69, show = true
    },
    [7] = {
        clothes = getClothes, permission = nil, coords = vec3(7.88,6518.38,31.88), h = 136.07, show = true
    },
    [8] = {
        clothes = getClothes, permission = nil, coords = vec3(125.06,-224.21,54.56), h = 0.0, show = true
    },
    [9] = {
        clothes = getClothes, permission = nil, coords = vec3(-1104.67,2704.58,19.11), h = 311.82, show = true
    },
    [10] = {
        clothes = getClothes, permission = nil, coords = vec3(-3171.34,1042.95,20.86), h = 354.34, show = true
    },
    [11] = {
        clothes = getClothes, permission = nil, coords = vec3(1190.37,2707.94,38.22), h = 280.63, show = true
    },
    [12] = {
        clothes = getClothes, permission = nil, coords = vec3(614.76,2763.86,42.09), h = 189.93, show = true
    },
    [13] = {
        clothes = getClothes, permission = nil, coords = vec3(1690.75,4828.69,42.06), h = 198.43, show = true
    },
    [14] = {
        clothes = getClothes, permission = nil, coords = vec3(-1191.92,-767.67,17.32), h = 130.4, show = true
    },

    ["admin"] = {
        clothes = getClothes
    },

    ["nation_creator"] = {
        clothes = getClothes
    },
}

idSkinshops = {}

RegisterNetEvent("skinshop:addnew")
AddEventHandler("skinshop:addnew", function(new)
	idSkinshops[new.id] = #skinshops + 1

    skinshops[#skinshops + 1] = {
        clothes = getClothes, permission = new.perm and new.perm or nil, coords = vec3(new.coords[1], new.coords[2], new.coords[3]), show = false
    }
end)

RegisterNetEvent('skinshop:update')
AddEventHandler('skinshop:update', function(id, data)
	if idSkinshops[id] then
		local position = idSkinshops[id]
		skinshops[position].coords = vec3(data.coords[1], data.coords[2], data.coords[3])
		skinshops[position].perm = data.perm and data.perm or nil
	end
end)

RegisterNetEvent('skinshop:remove')
AddEventHandler('skinshop:remove', function(id)
	if idSkinshops[id] then
		local position = idSkinshops[id]
		skinshops[position] = nil
		idSkinshops[id] = nil
	end
end)

nearestSkinshops = {}
mainThread = function()
    addBlips()

    while true do
        local idle = 500
        local ped = PlayerPedId()
        local myCoords = GetEntityCoords(ped)
        if not inMenu then
            for skinShopId, v in pairs(skinshops) do
                if v and v.coords and GetEntityHealth(ped) > 101 then 
					local distance = #(myCoords - v.coords)
					if distance < 10 then
						idle = 0 
						local coords = v.coords
						DrawMarker(27,coords.x, coords.y, coords.z - 0.99,0,0,0,0,0,0,1.0,1.0,1.0,255,255,255,100,false,false,false,true)
						-- DrawText3D(coords.x, coords.y, coords.z+0.2,'~w~Pressione ~g~[E]~w~ para acessar')
						local distance = #(myCoords - v.coords)
						if IsControlJustPressed(0,38) and distance < 1.0 then
							local permission = v.permission or false
							if func.checkPermission(permission) then
								toggleMenu(skinShopId)
							end
						end
					end
                end
            end
        end
        Wait(idle)
    end
end



function addBlips()
    for _, v in pairs(skinshops) do
        local coords = v.coords
        if coords and v.show then
            local blip = AddBlipForCoord(coords)
            SetBlipSprite(blip, v.id or 73)
            SetBlipColour(blip, v.color or 13)
            SetBlipScale(blip, 0.4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.name or "Loja de Roupas")
            EndTextCommandSetBlipName(blip)
        end
    end
end

function DrawText3D(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    SetTextScale(0.45, 0.45)
    SetTextFont(6)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end


RegisterCommand('skinshop',function() -- COMANDO DE ADMIN
    if func.checkPermission({"Admin", "Skinshop"}) then
        toggleMenu("admin")
    end
end)


RegisterCommand('guardaroupas',function() -- COMANDO DE ADMIN
    if func.checkPermission({"Admin", "Skinshop"}) then
        toggleMenu("admin")
    end
end)

RegisterNetEvent("nation_skinshop:toggleMenu")
AddEventHandler("nation_skinshop:toggleMenu", function(menu)
	if func.checkPermission(false) then
    	toggleMenu(menu)
	end
end)




--------- CREATIVE V3 ------------

local currentClothes = {}

local skinData = {
	["pants"] = "legs",
	["arms"] = "torsos",
	["t-shirt"] = "undershirts",
	["torso2"] = "tops",
	["vest"] = "bodyArmors",
	["bag"] = "bags",
	["shoes"] = "shoes",
	["mask"] = "masks",
	["hat"] = "hats",
	["glass"] = "glasses",
	["ear"] = "ears",
	["watch"] = "watches",
	["bracelet"] = "bracelets",
	["accessory"] = "accessories",
	["decals"] = "decals"
}

CreateThread(function()
	local actualClothes = getMyClothes()

	for item, data in pairs(actualClothes) do
		local mappingKey = getMappingKey(item)
		if mappingKey then
			currentClothes[mappingKey] = { item = data[1], texture = data[2] }
		end
	end

	--print(json.encode(currentClothes))
end)

function getMappingKey(comp)
	for key, value in pairs(skinData) do
		if value == comp then
			return key
		end
	end
	return nil
end


RegisterNetEvent("skinshop:Apply")
AddEventHandler("skinshop:Apply",function(status)
	if status["pants"] ~= nil then
		currentClothes = status
	end
	
	resetClothing(currentClothes)
    func._updateClothes()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMASK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setMask")
AddEventHandler("skinshop:setMask",function()
	--print(json.encode(currentClothes))
	if GetPedDrawableVariation(PlayerPedId(),1) == currentClothes["mask"]["item"] then
		vRP.PlayAnim(true,{ "missfbi4","takeoff_mask" },false)
		Citizen.Wait(900)
		SetPedComponentVariation(PlayerPedId(),1,0,0,1)
	else
		vRP.PlayAnim(true,{ "mp_masks@on_foot","put_on_mask" },false)
		Citizen.Wait(700)
		SetPedComponentVariation(PlayerPedId(),1,currentClothes["mask"]["item"],currentClothes["mask"]["texture"],1)
	end

	vRP.removeObjects("one")
end)

local animation = false
RegisterNetEvent("skinshop:changeMask")
AddEventHandler("skinshop:changeMask", function(model, texture)
	if not animation then
		local ped = PlayerPedId()
		animation = true
		
		if not model then
			vRP.PlayAnim(true,{"missfbi4","takeoff_mask"},false)
			Citizen.Wait(1000)

			SetPedComponentVariation(ped,1,0,0,2)
		else
			if not texture then
				texture = 0
			end
			vRP.PlayAnim(true,{"mp_masks@on_foot","put_on_mask"},false)
			Citizen.Wait(600)
			SetPedComponentVariation(ped, 1, tonumber(model), tonumber(texture), 1) -- esse model nao ta pegando, se mudar para um numero qualquer ele pega
		end

		animation = false
		vRP.removeObjects()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETHAT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setHat")
AddEventHandler("skinshop:setHat",function()
	vRP.PlayAnim(true,{"mp_masks@standard_car@ds@","put_on_mask"},false)

	Citizen.Wait(900)

	if GetPedPropIndex(PlayerPedId(),0) == currentClothes["hat"]["item"] then
		ClearPedProp(PlayerPedId(),0)
	else
		SetPedPropIndex(PlayerPedId(),0,currentClothes["hat"]["item"],currentClothes["hat"]["texture"],1)
	end

	vRP.removeObjects("one")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETGLASSES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setGlasses")
AddEventHandler("skinshop:setGlasses",function()
	vRP.PlayAnim(true,{"clothingspecs","take_off"},false)

	Citizen.Wait(1000)

	if GetPedPropIndex(PlayerPedId(),1) == currentClothes["glass"]["item"] then
		ClearPedProp(PlayerPedId(),1)
	else
		SetPedPropIndex(PlayerPedId(),1,currentClothes["glass"]["item"],currentClothes["glass"]["texture"],2)
	end

	vRP.removeObjects("one")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETARMS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setArms")
AddEventHandler("skinshop:setArms", function()
	if GetPedDrawableVariation(PlayerPedId(),3) == currentClothes["arms"]["item"] then
		SetPedComponentVariation(PlayerPedId(),3,15,0,1)
	else
		SetPedComponentVariation(PlayerPedId(),3,currentClothes["arms"]["item"],currentClothes["arms"]["texture"],1)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETSHOES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setShoes")
AddEventHandler("skinshop:setShoes",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,6) == currentClothes["shoes"]["item"] then
			SetPedComponentVariation(ped,6,5,0,1)
		else
			SetPedComponentVariation(ped,6,currentClothes["shoes"]["item"],currentClothes["shoes"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETPANTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setPants")
AddEventHandler("skinshop:setPants",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,4) == currentClothes["pants"]["item"] then
			if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
				SetPedComponentVariation(ped,4,14,0,1)
			elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
				SetPedComponentVariation(ped,4,15,0,1)
			end
		else
			SetPedComponentVariation(ped,4,currentClothes["pants"]["item"],currentClothes["pants"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETSHIRT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setShirt")
AddEventHandler("skinshop:setShirt",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,8) == currentClothes["t-shirt"]["item"] then
			SetPedComponentVariation(ped,8,15,0,1)
			SetPedComponentVariation(ped,3,15,0,1)
		else
			SetPedComponentVariation(ped,8,currentClothes["t-shirt"]["item"],currentClothes["t-shirt"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETJACKET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setTorso")
AddEventHandler("skinshop:setTorso",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,11) == currentClothes["torso2"]["item"] then
			SetPedComponentVariation(ped,11,15,0,1)
			SetPedComponentVariation(ped,3,15,0,1)
		else
			SetPedComponentVariation(ped,11,currentClothes["torso2"]["item"],currentClothes["torso2"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETVEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setVest")
AddEventHandler("skinshop:setVest",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,9) == currentClothes["vest"]["item"] then
			SetPedComponentVariation(ped,9,0,0,1)
		else
			SetPedComponentVariation(ped,9,currentClothes["vest"]["item"],currentClothes["vest"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETACCESSORY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:setAccessory")
AddEventHandler("skinshop:setAccessory",function()
	if not animation and not LocalPlayer["state"]["Buttons"] then
		animation = true
		vRP.PlayAnim(true,{"clothingtie","try_tie_negative_a"},false)
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if GetPedDrawableVariation(ped,7) == currentClothes["accessory"]["item"] then
			SetPedComponentVariation(ped,7,0,0,1)
		else
			SetPedComponentVariation(ped,7,currentClothes["accessory"]["item"],currentClothes["accessory"]["texture"],1)
		end

		vRP.removeObjects()
		animation = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOGGLEBACKPACK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("skinshop:toggleBackpack")
AddEventHandler("skinshop:toggleBackpack",function(Infos)
	local splitName = splitString(Infos,"-")
	local Modelo = parseInt(splitName[1])
	local Textura = parseInt(splitName[2])

	if currentClothes["bag"]["item"] == Modelo then
		currentClothes["bag"]["item"] = 0
		currentClothes["bag"]["texture"] = 0
	else
		currentClothes["bag"]["texture"] = Textura
		currentClothes["bag"]["item"] = Modelo
	end

	SetPedComponentVariation(PlayerPedId(),5,currentClothes["bag"]["item"],currentClothes["bag"]["texture"],1)

    func._updateClothes()
end)

function fclient.getCloths()
    local myCloths = getMyClothes()
    local cloths = {}
    for cloth, comp in pairs(skinData) do
        local item = myCloths[comp][1]
        local texture = myCloths[comp][2]
        cloths[cloth] = { item = checkBlacklist(comp, item) and item or -1, texture = texture }
    end
    return cloths
end

function resetClothing(data)
	local ped = PlayerPedId()

	SetPedComponentVariation(ped,4,data["pants"].item,data["pants"].texture,2)
	SetPedComponentVariation(ped,3,data["arms"].item,data["arms"].texture,2)
	SetPedComponentVariation(ped,8,data["t-shirt"].item,data["t-shirt"].texture,2)
	SetPedComponentVariation(ped,9,data["vest"].item,data["vest"].texture,2)
	SetPedComponentVariation(ped,11,data["torso2"].item,data["torso2"].texture,2)
	SetPedComponentVariation(ped,6,data["shoes"].item,data["shoes"].texture,2)
	SetPedComponentVariation(ped,1,data["mask"].item,data["mask"].texture,2)
	SetPedComponentVariation(ped,10,data["decals"].item,data["decals"].texture,2)
	SetPedComponentVariation(ped,7,data["accessory"].item,data["accessory"].texture,2)
	SetPedComponentVariation(ped,5,data["bag"].item,data["bag"].texture,2)

	if data["hat"].item ~= -1 and data["hat"].item ~= 0 then
		SetPedPropIndex(ped,0,data["hat"].item,data["hat"].texture,2)
	else
		ClearPedProp(ped,0)
	end

	if data["glass"].item ~= -1 and data["glass"].item ~= 0 then
		SetPedPropIndex(ped,1,data["glass"].item,data["glass"].texture,2)
	else
		ClearPedProp(ped,1)
	end

	if data["ear"].item ~= -1 and data["ear"].item ~= 0 then
		SetPedPropIndex(ped,2,data["ear"].item,data["ear"].texture,2)
	else
		ClearPedProp(ped,2)
	end

	if data["watch"].item ~= -1 and data["watch"].item ~= 0 then
		SetPedPropIndex(ped,6,data["watch"].item,data["watch"].texture,2)
	else
		ClearPedProp(ped,6)
	end

	if data["bracelet"].item ~= -1 and data["bracelet"].item ~= 0 then
		SetPedPropIndex(ped,7,data["bracelet"].item,data["bracelet"].texture,2)
	else
		ClearPedProp(ped,7)
	end
end

RegisterNetEvent("vrp_skinshop:skinData")
AddEventHandler("vrp_skinshop:skinData",function(status)
	if status ~= "clean" then
		resetClothing(status)
	end
end)

RegisterNetEvent("skinshop:skinData")
AddEventHandler("skinshop:skinData",function(status)
	if status ~= "clean" then
		resetClothing(status)
	end
end)

RegisterNetEvent("updateRoupas")
AddEventHandler("updateRoupas",function(status)
    resetClothing(status)
    func.updateClothes()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKSHOES
-----------------------------------------------------------------------------------------------------------------------------------------
function fclient.checkShoes()
	local Number = 34
	local Ped = PlayerPedId()
	if GetEntityModel(Ped) == GetHashKey("mp_f_freemode_01") then
		Number = 35
	end

	if currentClothes["shoes"]["item"] ~= Number then
		currentClothes["shoes"]["item"] = Number
		currentClothes["shoes"]["texture"] = 0
		SetPedComponentVariation(Ped,6,currentClothes["shoes"]["item"],currentClothes["shoes"]["texture"],1)

		return true
	end

	return false
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMASCARA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setmascara')
AddEventHandler('setmascara',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if modelo == nil then
			vRP.PlayAnim(true,{"missfbi4","takeoff_mask"},false)
			Wait(1100)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,1,0,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") or GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(1500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,1,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)

----------------------------------------------------------------------------------------------------------------------------------------
-- SETMOCHILA
----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setmochila')
AddEventHandler('setmochila',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,0,0,1)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)

----------------------------------------------------------------------------------------------------------------------------------------
-- SETBLUSA
----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setblusa')
AddEventHandler('setblusa',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,15,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCOLETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setcolete')
AddEventHandler('setcolete',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,0,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SETJAQUETA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setjaqueta')
AddEventHandler('setjaqueta',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,15,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)

RegisterNetEvent('setjaquetajaleco')
AddEventHandler('setjaquetajaleco',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,444,0)
			SetPedComponentVariation(ped,8,15,0)
			SetPedComponentVariation(ped,4,20,0)
			SetPedComponentVariation(ped,3,15,0,2)
			currentClothes['torso'] = {item = 444, texture = 0}
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,475)
			SetPedComponentVariation(ped,3,15,0,2)
			SetPedComponentVariation(ped,8,15,0)
			SetPedComponentVariation(ped,4,23,0)
			currentClothes['torso'] = {item = 475, texture = 0}
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMAOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setmaos')
AddEventHandler('setmaos',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,15,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingshirt","try_shirt_positive_d"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCALCA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setcalca')
AddEventHandler('setcalca',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
				vRP.PlayAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
				Wait(2500)
				ClearPedTasks(ped)
				SetPedComponentVariation(ped,4,18,0,2)
			elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
				vRP.PlayAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
				Wait(2500)
				ClearPedTasks(ped)
				SetPedComponentVariation(ped,4,15,0,2)
			end
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,4,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,4,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETACESSORIOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setacessorios')
AddEventHandler('setacessorios',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			SetPedComponentVariation(ped,7,0,0,2)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			SetPedComponentVariation(ped,7,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			SetPedComponentVariation(ped,7,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETSAPATOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setsapatos')
AddEventHandler('setsapatos',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 and not IsPedInAnyVehicle(ped) then
		if not modelo then
			if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
				vRP.PlayAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
				Wait(2200)
				SetPedComponentVariation(ped,6,34,0,2)
				Wait(500)
				ClearPedTasks(ped)
			elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
				vRP.PlayAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
				Wait(2200)
				SetPedComponentVariation(ped,6,35,0,2)
				Wait(500)
				ClearPedTasks(ped)
			end
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
			Wait(2200)
			SetPedComponentVariation(ped,6,parseInt(modelo),parseInt(cor),2)
			Wait(500)
			ClearPedTasks(ped)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
			Wait(2200)
			SetPedComponentVariation(ped,6,parseInt(modelo),parseInt(cor),2)
			Wait(500)
			ClearPedTasks(ped)
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCHAPEU
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setchapeu')
AddEventHandler('setchapeu',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"veh@common@fp_helmet@","take_off_helmet_stand"},false)
			Wait(700)
			ClearPedProp(ped,0)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") and parseInt(modelo) ~= 39 then
			vRP.PlayAnim(true,{"veh@common@fp_helmet@","put_on_helmet"},false)
			Wait(1700)
			SetPedPropIndex(ped,0,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") and parseInt(modelo) ~= 38 then
			vRP.PlayAnim(true,{"veh@common@fp_helmet@","put_on_helmet"},false)
			Wait(1700)
			SetPedPropIndex(ped,0,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETOCULOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('setoculos')
AddEventHandler('setoculos',function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 101 then
		if not modelo then
			vRP.PlayAnim(true,{"mini@ears_defenders","takeoff_earsdefenders_idle"},false)
			Wait(500)
			ClearPedTasks(ped)
			ClearPedProp(ped,1)
            func._updateClothes()
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.PlayAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(800)
			ClearPedTasks(ped)
			SetPedPropIndex(ped,1,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.PlayAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(800)
			ClearPedTasks(ped)
			SetPedPropIndex(ped,1,parseInt(modelo),parseInt(cor),2)
		end
        func._updateClothes()
	end
end)





--------- NYO GUARDA ROUPAS ------------

--[[ local skinData = {
	["legs"] = 4,
	["torsos"] = 3,
	["undershirts"] = 8,
	["tops"] = 11,
	["bodyArmors"] = 9,
	["bags"] = 5,
	["shoes"] = 6,
	["masks"] = 1,
	["hats"] = "p0",
	["glasses"] = "p1",
	["ears"] = "p2",
	["watches"] = "p7",
	["bracelets"] = "p7",
	["accessories"] = 7,
	["decals"] = 10
}



function fclient.getCloths()
    local myCloths = getMyClothes()
    local cloths = {}
    for cloth, comp in pairs(skinData) do
        local item = myCloths[cloth][1]
        local texture = myCloths[cloth][2]
        cloths[comp] = { item, texture }
    end
    return cloths
end





 ]]