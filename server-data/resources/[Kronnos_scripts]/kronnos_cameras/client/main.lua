--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_cameras: main.lua.

==========================================================
]]


---------------------------------------------
--Desenvolvedor Kronnos Discord: kronnossxyz
----------------------------------------------







local cameras = {}
local createdProps = {}
local inCamera = false
local currentCamObj = nil
local fov = 60.0
local isPlacing = false 
local tempProp = nil 

local availableProps = {
    "prop_cctv_cam_06a",
    "prop_cctv_cam_01a",
    "prop_cctv_cam_01b",
    "prop_cctv_cam_03a",
    "prop_cctv_cam_04a",
    "prop_cctv_cam_05a",
    "prop_cctv_cam_07a",
    "prop_cs_cctv"
}
local currentPropIndex = 1
local isInverted = false

Citizen.CreateThread(function()
    TriggerServerEvent('kronnos_cameras:requestSync')
end)

RegisterNetEvent('kronnos_cameras:syncCameras')
AddEventHandler('kronnos_cameras:syncCameras', function(serverCameras)
    cameras = serverCameras
    UpdateProps()
    SendNUIMessage({ action = "updateList", cameras = cameras })
end)

function UpdateProps()
    for k, v in pairs(createdProps) do
        if DoesEntityExist(v) then DeleteEntity(v) end
    end
    createdProps = {}

    for _, cam in pairs(cameras) do
        local modelName = cam.model or availableProps[1]
        local model = GetHashKey(modelName)
        RequestModel(model)
        local timeout = 0
        while not HasModelLoaded(model) and timeout < 100 do Wait(10) timeout = timeout + 1 end

        if HasModelLoaded(model) then
            local obj = CreateObject(model, cam.x, cam.y, cam.z, false, false, false)
            SetEntityRotation(obj, cam.rot_x, cam.rot_y, cam.rot_z, 2, true)
            FreezeEntityPosition(obj, true)
            SetEntityCollision(obj, true, true)
            table.insert(createdProps, obj)
        end
    end
end


function StartCameraPlacement(name)
    if isPlacing then return end
    isPlacing = true
    
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })

    currentPropIndex = 1
    isInverted = false
    local rotZ = 0.0
    local heightOffset = 0.0

    local function SpawnTempProp()
        if tempProp and DoesEntityExist(tempProp) then DeleteEntity(tempProp) end
        local modelName = availableProps[currentPropIndex]
        local model = GetHashKey(modelName)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end

        local ped = PlayerPedId()
        local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0)
        tempProp = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
        SetEntityAlpha(tempProp, 200, false)
        SetEntityCollision(tempProp, false, false)
    end

    SpawnTempProp()

    Citizen.CreateThread(function()
        while isPlacing do
            Citizen.Wait(0)
            DisableAllControlActions(0)
            
            EnableControlAction(0, 30, true) -- Move LR
            EnableControlAction(0, 31, true) -- Move UD
            EnableControlAction(0, 1, true) -- Mouse
            EnableControlAction(0, 2, true)
            EnableControlAction(0, 249, true) -- N
            EnableControlAction(0, 245, true) -- T

            local hit, hitCoords, surfaceNormal = RayCastGamePlayCamera(10.0)
            if hit then
                SetEntityCoords(tempProp, hitCoords.x, hitCoords.y, hitCoords.z + heightOffset)
            end

            if IsDisabledControlPressed(0, 14) then rotZ = rotZ - 2.0 end
            if IsDisabledControlPressed(0, 15) then rotZ = rotZ + 2.0 end
            
            if IsDisabledControlPressed(0, 172) then heightOffset = heightOffset + 0.01 end
            if IsDisabledControlPressed(0, 173) then heightOffset = heightOffset - 0.01 end

            if IsDisabledControlJustPressed(0, 174) then 
                currentPropIndex = currentPropIndex - 1
                if currentPropIndex < 1 then currentPropIndex = #availableProps end
                SpawnTempProp()
            elseif IsDisabledControlJustPressed(0, 175) then 
                currentPropIndex = currentPropIndex + 1
                if currentPropIndex > #availableProps then currentPropIndex = 1 end
                SpawnTempProp()
            end

            if IsDisabledControlJustPressed(0, 44) then 
                isInverted = not isInverted
            end

            local finalRotX = isInverted and 180.0 or 0.0
            SetEntityRotation(tempProp, finalRotX, 0.0, rotZ, 2, true)

            DrawText2D("~g~[ENTER]~w~ Salvar  ~r~[BACKSPACE]~w~ Cancelar\n~b~[SCROLL]~w~ Girar  ~y~[Setas]~w~ Altura  ~p~[Esq/Dir]~w~ Modelo  ~o~[Q]~w~ Inverter", 0.5, 0.88)

            if IsDisabledControlJustPressed(0, 18) or IsDisabledControlJustPressed(0, 191) then
                local finalCoords = GetEntityCoords(tempProp)
                local finalRot = GetEntityRotation(tempProp, 2)
                TriggerServerEvent('kronnos_cameras:create', {
                    name = name,
                    model = availableProps[currentPropIndex],
                    coords = { x = finalCoords.x, y = finalCoords.y, z = finalCoords.z },
                    rot = { x = finalRot.x, y = finalRot.y, z = finalRot.z }
                })
                DeleteEntity(tempProp)
                tempProp = nil
                isPlacing = false
                break
            end

            if IsDisabledControlJustPressed(0, 177) then 
                DeleteEntity(tempProp)
                tempProp = nil
                isPlacing = false
                break
            end
        end
    end)
end

function RayCastGamePlayCamera(distance)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = {
        x = cameraCoord.x + direction.x * distance,
        y = cameraCoord.y + direction.y * distance,
        z = cameraCoord.z + direction.z * distance
    }
    local a, hit, coords, d, entity = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, 1, PlayerPedId(), 0))
    return hit, coords, entity
end

function RotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z
    }
    local direction = {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x)
    }
    return direction
end

function DrawText2D(text, x, y)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.40, 0.40)
    SetTextColour(255, 255, 255, 255)
    SetTextDropShadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end

function EnterCamera(c)
    if inCamera then CloseCamera() end
    inCamera = true
    
    DoScreenFadeOut(500)
    Wait(500)

    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    local zOffset = (c.rot_x > 90.0 or c.rot_x < -90.0) and -0.3 or 0.4
    SetCamCoord(cam, c.x, c.y, c.z + zOffset) 
    SetCamRot(cam, c.rot_x, c.rot_y, c.rot_z, 2)
    SetCamFov(cam, c.fov or 60.0)
    RenderScriptCams(true, false, 0, 1, 0)
    
    currentCamObj = cam
    fov = c.fov or 60.0
    DisplayRadar(false)
    SetTimecycleModifier("scanline_cam_cheap") 
    SetTimecycleModifierStrength(1.0)
    
    Citizen.CreateThread(function()
        local rotX = c.rot_x
        local rotZ = c.rot_z
        local visionMode = 0

        while inCamera do
            Citizen.Wait(0)
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            EnableControlAction(0, 245, true) 

            local mouseX = GetDisabledControlNormal(0, 1) * 8.0
            local mouseY = GetDisabledControlNormal(0, 2) * 8.0

            rotZ = rotZ - mouseX
            rotX = rotX - mouseY

            if rotX > 89.0 then rotX = 89.0 end
            if rotX < -89.0 then rotX = -89.0 end

            SetCamRot(currentCamObj, rotX, 0.0, rotZ, 2)

            if IsDisabledControlPressed(0, 14) then
                fov = math.min(fov + 1.0, 110.0)
                SetCamFov(currentCamObj, fov)
            elseif IsDisabledControlPressed(0, 15) then
                fov = math.max(fov - 1.0, 10.0)
                SetCamFov(currentCamObj, fov)
            end

            if IsDisabledControlJustPressed(0, 22) then
                visionMode = visionMode + 1
                if visionMode > 2 then visionMode = 0 end
                if visionMode == 0 then
                    SetNightvision(false) SetSeethrough(false) SetTimecycleModifier("scanline_cam_cheap")
                elseif visionMode == 1 then
                    SetNightvision(true) SetTimecycleModifier("default")
                elseif visionMode == 2 then
                    SetNightvision(false) SetSeethrough(true)
                end
            end

           
            if IsDisabledControlJustPressed(0, 177) then
                CloseCamera() 
                SendNUIMessage({ action = "close" }) 
                SetNuiFocus(false, false)
            end
        end
    end)
    DoScreenFadeIn(500)
end

function CloseCamera()
    inCamera = false
    if currentCamObj then DestroyCam(currentCamObj, false) currentCamObj = nil end
    RenderScriptCams(false, false, 0, 1, 0)
    DisplayRadar(true)
    ClearTimecycleModifier()
    SetNightvision(false)
    SetSeethrough(false)
end


RegisterNetEvent('kronnos_cameras:openUI')
AddEventHandler('kronnos_cameras:openUI', function(data, isAdmin)
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", cameras = cameras, isAdmin = isAdmin })
end)

RegisterNUICallback('create', function(data, cb) 
    StartCameraPlacement(data.name) 
    cb('ok') 
end)

RegisterNUICallback('close', function(data, cb) 
    SetNuiFocus(false, false) 
    if inCamera then CloseCamera() end 
    cb('ok') 
end)

RegisterNUICallback('delete', function(data, cb) 
    TriggerServerEvent('kronnos_cameras:delete', data.id) 
    cb('ok') 
end)

RegisterNUICallback('view', function(data, cb) 
    SetNuiFocus(false, false) 
    for _, c in pairs(cameras) do 
        if c.id == data.id then EnterCamera(c) break end 
    end 
    cb('ok') 
end)