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
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local cameras = {}

MySQL.ready(function() LoadCameras() end)

function LoadCameras()
    MySQL.Async.fetchAll('SELECT * FROM vrp_cameras', {}, function(result)
        if result then
            cameras = result
            print("^2[KRONNOS CAMERAS] Carregadas " .. #cameras .. " câmeras.^0")
            TriggerClientEvent('kronnos_cameras:syncCameras', -1, cameras)
        end
    end)
end

RegisterCommand(Config.Command, function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, Config.Permission) then
        TriggerClientEvent('kronnos_cameras:openUI', source, cameras, true)
    else
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.")
    end
end)

RegisterNetEvent('kronnos_cameras:requestSync')
AddEventHandler('kronnos_cameras:requestSync', function()
    local source = source
    TriggerClientEvent('kronnos_cameras:syncCameras', source, cameras)
end)

RegisterNetEvent('kronnos_cameras:create')
AddEventHandler('kronnos_cameras:create', function(data)
    local source = source
    local user_id = vRP.getUserId(source)
    
    if vRP.hasPermission(user_id, Config.Permission) then
        local name = data.name or "Câmera"
        local model = data.model or "prop_cctv_cam_06a" -- Novo campo
        local x, y, z = data.coords.x + 0.0, data.coords.y + 0.0, data.coords.z + 0.0
        local rx, ry, rz = data.rot.x + 0.0, data.rot.y + 0.0, data.rot.z + 0.0

        MySQL.Async.insert('INSERT INTO vrp_cameras (name, model, x, y, z, rot_x, rot_y, rot_z, fov, creator_id) VALUES (@name, @model, @x, @y, @z, @rx, @ry, @rz, @fov, @cid)', {
            ['@name'] = name,
            ['@model'] = model,
            ['@x'] = x, ['@y'] = y, ['@z'] = z,
            ['@rx'] = rx, ['@ry'] = ry, ['@rz'] = rz,
            ['@fov'] = 60.0,
            ['@cid'] = user_id
        }, function(id)
            if id then
                local newCam = {
                    id = id,
                    name = name,
                    model = model,
                    x = x, y = y, z = z,
                    rot_x = rx, rot_y = ry, rot_z = rz,
                    fov = 60.0
                }
                table.insert(cameras, newCam)
                TriggerClientEvent('kronnos_cameras:syncCameras', -1, cameras)
                TriggerClientEvent("Notify", source, "sucesso", "Câmera instalada com sucesso.")
            end
        end)
    end
end)

RegisterNetEvent('kronnos_cameras:delete')
AddEventHandler('kronnos_cameras:delete', function(id)
    local source = source
    local user_id = vRP.getUserId(source)
    if vRP.hasPermission(user_id, Config.Permission) then
        MySQL.Async.execute('DELETE FROM vrp_cameras WHERE id = @id', { ['@id'] = id }, function(rows)
            if rows > 0 then
                for k,v in pairs(cameras) do
                    if v.id == id then table.remove(cameras, k) break end
                end
                TriggerClientEvent('kronnos_cameras:syncCameras', -1, cameras)
                TriggerClientEvent("Notify", source, "sucesso", "Câmera removida.")
            end
        end)
    end
end)