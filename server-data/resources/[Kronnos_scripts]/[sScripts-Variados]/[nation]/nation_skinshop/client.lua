scriptLoaded = true

cart = { total = 0 }

components = {
    [1] = "masks",
    [3] = "torsos",
    [4] = "legs",
    [5] = "bags",
    [6] = "shoes",
    [7] = "accessories",
    [8] = "undershirts",
    [9] = "bodyArmors",
    [10] = "decals",
    [11] = "tops",
    ["p"..(0)] = "hats",
    ["p"..(1)] = "glasses",
    ["p"..(2)] = "ears",
    ["p"..(6)] = "watches",
    ["p"..(7)] = "bracelets",
}


getComponentKey = function(component)
    for key, comp in pairs(components) do
        if comp == component then return key end
    end
end

parse_part = function(component)
    if not scriptLoaded then return end
    local key = getComponentKey(component)
    if type(key) == "string" and string.sub(key,1,1) == "p" then
		return true,tonumber(string.sub(key,2))
	else
		return false,tonumber(key)
	end
end

setClothes = function(custom)
    local ped = PlayerPedId()
    for k,v in pairs(custom or {}) do
        if k ~= "gender" then
            local isprop, index = parse_part(k)
            if isprop then
                if v[1] < 0 then
                    ClearPedProp(ped,index)
                else
                    SetPedPropIndex(ped,index,v[1],v[2],v[3] or 2)
                end
            elseif index >= 0 and index < 12 then
                SetPedComponentVariation(ped,index,v[1],v[2],v[3] or 2)
            end
        end
    end
end


local selectCloth = function(data, cb)
    if not scriptLoaded then return end
    if not inMenu then return end
    local ped = PlayerPedId()
    local key, component, texture = data.key, data.component, data.texture
    local isprop, index = parse_part(key)
    if isprop then
        if component < 0 then
            ClearPedProp(ped, index)
        else
            SetPedPropIndex(ped, index, component, texture or 0, 2)
        end
        myClothes[key] = { component, math.max(GetPedPropTextureIndex(ped,index),0) }
    else
        if component >= 0 then
            SetPedComponentVariation(ped, index, component, texture or 0,  2)
            myClothes[key] = { component, GetPedTextureVariation(ped,index), GetPedPaletteVariation(ped,index) }
        end
    end
    cb({ myClothes = myClothes })
    cart[key] = myClothes[key][1]
    cart.total = getCartTotal(cart, oldClothes, storeId)
    SendNUIMessage({ action = "updateTotal", total = cart.total })
end



getGender = function()
    local ped = PlayerPedId()
    if GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
        return "female"
    end
    return "male"
end

getMyClothes = function()
    if not scriptLoaded then return end
    local ped = PlayerPedId()
	local custom = {}
	custom.gender = getGender()
	for i = 0,20 do
        local k = components[i]
        if k then
		    custom[k] = { GetPedDrawableVariation(ped,i),GetPedTextureVariation(ped,i),GetPedPaletteVariation(ped,i) }
        end
	end

	for i = 0,10 do
        local k = components["p"..i]
        if k then
		    custom[k] = { GetPedPropIndex(ped,i),math.max(GetPedPropTextureIndex(ped,i),0) }
        end
	end
	return custom
end

fclient.getMyClothes = getMyClothes

getAllClothes = function()
    if not scriptLoaded then return end
    local ped = PlayerPedId()
    local custom = {}
    for i = 0,20 do
        local k = components[i]
        if k then
            custom[k] = { drawables = GetNumberOfPedDrawableVariations(ped, i) }
            for j = 0, custom[k].drawables do
                custom[k][j] = { textures = GetNumberOfPedTextureVariations(ped, i, j) }
            end
        end
	end
	for i = 0,10 do
        local k = components["p"..i]
        if k then
            custom[k] = { drawables = GetNumberOfPedPropDrawableVariations(ped, i) }
            for j = 0, custom[k].drawables do
                custom[k][j] = { textures = GetNumberOfPedPropTextureVariations(ped, i, j) }
            end
        end
	end
    return custom
end

rotate = function(data)
    if not inMenu then return end
    local ped = PlayerPedId()
    local amount = 5
    if data.increase then amount = -amount end
    SetEntityHeading(ped, GetEntityHeading(ped) + amount)
end

setCameraCoords = function(preset)
    if not DoesCamExist(fixedCam) then
        createCamera()
    end
    interpCamera(preset)
end

deleteCam = function()
    DestroyCam(fixedCam)
	DestroyAllCams(true)
    RenderScriptCams(false, true, 500, true, true)
end

changeCam = function(data)
    if data.cam and inMenu then 
        setCameraCoords(data.cam)
    end
end

requestPopup = function(data, cb)
    if inMenu then
        cb({message = getPopupText(cart.total)})
        return
    end
    cb({message = "ERROR!"})
end

buy = function(data,cb)
    if not scriptLoaded or not inMenu then return end
    local paid = func.tryPayClothes(cart.total or 0)
    cb(paid)
    if paid then
        oldClothes = getMyClothes()
        Wait(3000)
        closeMenu()
    end
end

local requestAuth = function()
    if not scriptLoaded then return end
    while not loaded do
        Wait(1000)
        SendNUIMessage({message = "authenticated " })
    end
    CreateThread(mainThread)
end






inMenu = false
toggleMenu = function(id, force)
    if not scriptLoaded then return end
    inMenu = not inMenu
    if force ~= nil then inMenu = force end
    if inMenu then
        cart = { total = 0 }
        storeId = id
        handsUp = false
        store = skinshops[storeId]
        freezeAnim("move_f@multiplayer", "idle")
        setCameraCoords("body")
        setPlayersVisible(false)
        SetNuiFocus(true, true)
        myClothes = getMyClothes()
        oldClothes = getMyClothes()
        SendNUIMessage({action = "show", clothes = store.clothes(storeId), myClothes = myClothes, componentCams = componentCams})
    else
        setPlayersVisible(true)
        deleteCam()
        SetNuiFocus(false, false)
        SendNUIMessage({action = "hide"})
        ClearPedTasks(PlayerPedId())
        setClothes(oldClothes)
        startedScreenshots = false
        if storeId == "nation_creator" then
            TriggerEvent("nation_creator:finishClothes")
        end
    end
end

closeMenu = function() 
    toggleMenu(1,false) 
end


RegisterNUICallback("close", closeMenu)
RegisterNUICallback("selectCloth", selectCloth)
RegisterNUICallback("rotate", rotate)
RegisterNUICallback("changeCam", changeCam)
RegisterNUICallback("requestPopup", requestPopup)
RegisterNUICallback("buy", buy)
RegisterNUICallback("handsup", handsup)
RegisterNUICallback("requestAuth", requestAuth)

RegisterNUICallback("loaded", function(data, cb)
    if not scriptLoaded or loaded then return end
    loaded = true
end)

CreateThread(requestAuth)


-----------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------

