--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: admin_wall.lua.

==========================================================
]]
local wallEnabled = false

local function drawText3d(coords, text, color)
    local visible, screenX, screenY = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not visible then return end

    SetTextScale(0.0, 0.28)
    SetTextFont(0)
    SetTextProportional(true)
    SetTextColour(color.r, color.g, color.b, 230)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(screenX, screenY)
end

local function drawPedBox(ped, color)
    local minDim, maxDim = GetModelDimensions(GetEntityModel(ped))
    local corners = {
        GetOffsetFromEntityInWorldCoords(ped, minDim.x, minDim.y, minDim.z),
        GetOffsetFromEntityInWorldCoords(ped, maxDim.x, minDim.y, minDim.z),
        GetOffsetFromEntityInWorldCoords(ped, maxDim.x, maxDim.y, minDim.z),
        GetOffsetFromEntityInWorldCoords(ped, minDim.x, maxDim.y, minDim.z),
        GetOffsetFromEntityInWorldCoords(ped, minDim.x, minDim.y, maxDim.z),
        GetOffsetFromEntityInWorldCoords(ped, maxDim.x, minDim.y, maxDim.z),
        GetOffsetFromEntityInWorldCoords(ped, maxDim.x, maxDim.y, maxDim.z),
        GetOffsetFromEntityInWorldCoords(ped, minDim.x, maxDim.y, maxDim.z)
    }
    local edges = {
        { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
        { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
        { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 }
    }
    for _, edge in ipairs(edges) do
        local a, b = corners[edge[1]], corners[edge[2]]
        DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, color.r, color.g, color.b, 190)
    end
end

RegisterNetEvent("kronnos_guard:setAdminWall")
AddEventHandler("kronnos_guard:setAdminWall", function(enabled)
    wallEnabled = enabled == true
end)

CreateThread(function()
    while true do
        if not wallEnabled then
            Wait(500)
        else
            Wait(0)
            local localPlayer = PlayerId()
            local localPed = PlayerPedId()
            local localCoords = GetEntityCoords(localPed)

            for _, player in ipairs(GetActivePlayers()) do
                if Config.AdminWall.showSelf or player ~= localPlayer then
                    local ped = GetPlayerPed(player)
                    if DoesEntityExist(ped) then
                        local coords = GetEntityCoords(ped)
                        local distance = #(localCoords - coords)
                        if distance <= Config.AdminWall.maxDistance then
                            local isSelf = player == localPlayer
                            local color = isSelf
                                and { r = 80, g = 200, b = 255 }
                                or { r = 255, g = 80, b = 80 }
                            local serverId = GetPlayerServerId(player)
                            local health = math.max(0, GetEntityHealth(ped) - 100)
                            local armor = GetPedArmour(ped)
                            local label = ("~b~%s~s~ [ID %s] | %.0fm | HP %s | COLETE %s%s"):format(
                                GetPlayerName(player) or "Jogador",
                                serverId,
                                distance,
                                health,
                                armor,
                                isSelf and " | VOCE" or ""
                            )

                            drawText3d(vector3(coords.x, coords.y, coords.z + 1.15), label, color)
                            if Config.AdminWall.showBoxes then drawPedBox(ped, color) end
                            if Config.AdminWall.showLines and not isSelf then
                                DrawLine(
                                    localCoords.x, localCoords.y, localCoords.z,
                                    coords.x, coords.y, coords.z,
                                    color.r, color.g, color.b, 100
                                )
                            end
                        end
                    end
                end
            end
        end
    end
end)

AddEventHandler("onClientResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then wallEnabled = false end
end)
