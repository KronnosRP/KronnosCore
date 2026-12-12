local player_customs = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- [ EVENTO ARMARIO ]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("armario")
AddEventHandler("armario", function(data)
    local source = source
    local user_id = vRP.getUserId(source)
    local custom = cfg[data]
    
    if custom then
        local old_custom = vRPclient.getCustomization(source)
        
        if old_custom then
            local modelhash = old_custom.pedModel or old_custom.modelhash
            
            if modelhash and custom[modelhash] then
                vRP.save_idle_custom(source, old_custom)
                
                -- Criamos a tabela de aplicação
                local farda = {}
                for k,v in pairs(custom[modelhash]) do
                    -- v[1] é o modelo, v[2] é a textura, v[3] é o pallete
                    -- Forçamos o v[2] (textura) para 0 se o erro persistir em cores específicas
                    farda[k] = v
                end
                
                -- Aplica a farda
                vRPclient._setCustomization(source, farda)
                vRPclient.notify(source, {"~g~Uniforme aplicado com sucesso."})
            else
                vRPclient.notify(source, {"~r~Farda não configurada para o seu modelo de personagem."})
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- [ REMOVER UNIFORME ]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("off-uniform")
AddEventHandler("off-uniform", function()
    local source = source
    vRP.removeCloak(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- [ PERMISSÕES ]
-----------------------------------------------------------------------------------------------------------------------------------------
function vRPReceiver.checkOfficer(perm)
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id and cfg.info[perm] then
        return vRP.hasPermission(user_id, cfg.info[perm]['permissao'])
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- [ COMANDO SETROUPA ]
-----------------------------------------------------------------------------------------------------------------------------------------
function IsNumber(numero) return tonumber(numero) ~= nil end

RegisterCommand('setroupa', function(source, args, rawCommand)
    local user_id = vRP.getUserId(source)
    local custom = vRPclient.getCustomization(source)

    if vRP.hasPermission(user_id, cfg.permSet) then
        local content = ""
        for k, v in pairs(custom) do
            if (IsNumber(k) and tonumber(k) <= 11) or k:find("p") then
                local index = IsNumber(k) and k or '"'..k..'"'
                content = content .. '[' .. index .. '] = {' .. v[1] .. ',' .. v[2] .. ',' .. (v[3] or 2) .. "},\n"
            end
        end
        -- Envia para o console do F8 para facilitar copiar
        print("\n--- COPIE A ROUPA ABAIXO ---\n" .. content .. "----------------------------")
        vRPclient.prompt(source, 'Copie do F8 ou daqui:', content)
    end
end)