--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso tabletpolicia: server.lua.

==========================================================
]]
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

-- Debug config check
if not Config then print("^1[ERRO] Config nao carregado! Verifique o fxmanifest.^7") end

-- ==============================================================================
--  CALLBACKS E EVENTOS
-- ==============================================================================

-- 1. DASHBOARD COMPLETA
RegisterServerEvent("tablet:requestDashboard")
AddEventHandler("tablet:requestDashboard", function()
    local source = source
    local user_id = vRP.getUserId(source)
    local perm = Config and Config.Permissao or "policia.permissao"

    if user_id and vRP.hasPermission(user_id, perm) then
        local oficiais = vRP.getUsersByPermission(perm)
        
        exports.oxmysql:execute('SELECT COUNT(*) as total FROM tablet_ocorrencias', {}, function(resBoletins)
             exports.oxmysql:execute('SELECT * FROM tablet_ocorrencias ORDER BY id DESC LIMIT 5', {}, function(resFeed)
                
                local identity = vRP.getUserIdentity(user_id)
                local nomePolicial = identity.name .. " " .. identity.firstname
                
                local dados = {
                    oficiaisOnline = #oficiais,
                    totalBoletins = resBoletins[1].total or 0,
                    userNome = nomePolicial,
                    feed = resFeed or {}
                }
                TriggerClientEvent("tablet:openUI", source, dados)
             end)
        end)
    else
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.")
    end
end)

-- 2. CONSULTAR CIDADÃO + VEÍCULOS
RegisterServerEvent("tablet:searchPerson")
AddEventHandler("tablet:searchPerson", function(target_id)
    local source = source
    local target_id = parseInt(target_id)
    
    if target_id > 0 then
        local identity = vRP.getUserIdentity(target_id)
        if identity then
            local multasRaw = vRP.getUData(target_id, "vRP:multas")
            local multas = parseInt(multasRaw) or 0
            
            exports.oxmysql:execute('SELECT * FROM vrp_user_vehicles WHERE user_id = ?', {target_id}, function(veiculos)
                local listaVeiculos = {}
                for k,v in pairs(veiculos) do
                    table.insert(listaVeiculos, { vehicle = v.vehicle, plate = v.plate })
                end

                local data = {
                    found = true,
                    user_id = target_id,
                    nome = identity.name,
                    sobrenome = identity.firstname,
                    idade = identity.age,
                    rg = identity.registration,
                    telefone = identity.phone,
                    multas = multas,
                    veiculos = listaVeiculos
                }
                TriggerClientEvent("tablet:receiveSearchResult", source, data)
            end)
        else
            TriggerClientEvent("tablet:receiveSearchResult", source, { found = false })
        end
    else
        TriggerClientEvent("tablet:receiveSearchResult", source, { found = false })
    end
end)

-- 3. BUSCAR HISTÓRICO CRIMINAL (NOVO)
RegisterServerEvent("tablet:getPersonHistory")
AddEventHandler("tablet:getPersonHistory", function(target_id)
    local source = source
    local target_id = parseInt(target_id)
    
    if target_id > 0 then
        exports.oxmysql:execute('SELECT * FROM tablet_ocorrencias WHERE acusado_id = ? ORDER BY id DESC', {target_id}, function(results)
            TriggerClientEvent("tablet:receivePersonHistory", source, results)
        end)
    end
end)

-- 4. APLICAR MULTA
RegisterServerEvent("tablet:applyFine")
AddEventHandler("tablet:applyFine", function(data)
    local source = source
    local user_id = vRP.getUserId(source)
    local nuser_id = parseInt(data.id)
    local valor = parseInt(data.valor)
    local motivo = data.motivo

    if valor > 0 and valor <= (Config.MaxMulta or 500000) then
        local multasAtuais = vRP.getUData(nuser_id, "vRP:multas")
        local novasMultas = parseInt(multasAtuais) + valor
        vRP.setUData(nuser_id, "vRP:multas", novasMultas)
        
        local nsource = vRP.getUserSource(nuser_id)
        if nsource then
            TriggerClientEvent("Notify", nsource, "importante", "Você foi multado em R$"..valor.." por: "..motivo)
        end
        
        TriggerClientEvent("Notify", source, "sucesso", "Multa aplicada com sucesso.")
        
        local identity = vRP.getUserIdentity(user_id)
        local autor = identity.name.." "..identity.firstname
        
        -- Salva como ocorrência para aparecer no histórico
        exports.oxmysql:insert('INSERT INTO tablet_ocorrencias (autor_id, autor_nome, acusado_id, acusado_nome, crimes, descricao) VALUES (?, ?, ?, ?, ?, ?)', {
            user_id, autor, nuser_id, "Multa", json.encode({"Multa: R$"..valor}), motivo
        })
    else
        TriggerClientEvent("Notify", source, "negado", "Valor inválido.")
    end
end)

-- 5. APLICAR PRISÃO
RegisterServerEvent("tablet:applyJail")
AddEventHandler("tablet:applyJail", function(data)
    local source = source
    local user_id = vRP.getUserId(source)
    local nuser_id = parseInt(data.id)
    local tempo = parseInt(data.tempo)
    local motivo = data.motivo

    TriggerClientEvent("Notify", source, "sucesso", "Prisão registrada: "..tempo.." meses.")
    
    local nsource = vRP.getUserSource(nuser_id)
    if nsource then
         TriggerClientEvent("Notify", nsource, "importante", "Mandado de prisão: "..tempo.." meses.")
    end

    local identity = vRP.getUserIdentity(user_id)
    local autor = identity.name.." "..identity.firstname
    
    exports.oxmysql:insert('INSERT INTO tablet_ocorrencias (autor_id, autor_nome, acusado_id, acusado_nome, crimes, descricao) VALUES (?, ?, ?, ?, ?, ?)', {
        user_id, autor, nuser_id, "Prisão", json.encode({"Pena: "..tempo.." meses"}), motivo
    })
end)

-- 6. SALVAR BOLETIM
RegisterServerEvent("tablet:saveBoletim")
AddEventHandler("tablet:saveBoletim", function(data)
    local source = source
    local user_id = vRP.getUserId(source)
    
    local identityAuthor = vRP.getUserIdentity(user_id)
    local identityAcusado = vRP.getUserIdentity(parseInt(data.acusado_id))
    
    local autorNome = identityAuthor.name .. " " .. identityAuthor.firstname
    local acusadoNome = identityAcusado and (identityAcusado.name .. " " .. identityAcusado.firstname) or "Desconhecido"
    
    exports.oxmysql:insert('INSERT INTO tablet_ocorrencias (autor_id, autor_nome, acusado_id, acusado_nome, crimes, atenuantes, descricao) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        user_id, autorNome, data.acusado_id, acusadoNome, json.encode(data.crimes), data.atenuantes, data.descricao
    }, function(id)
        TriggerClientEvent("tablet:boletimSaved", source)
        TriggerClientEvent("Notify", source, "sucesso", "Boletim #"..id.." registrado.")
    end)
end)

-- 7. LISTAR TODOS REGISTROS (Para aba Registros)
RegisterServerEvent("tablet:getRegistros")
AddEventHandler("tablet:getRegistros", function()
    local source = source
    exports.oxmysql:execute('SELECT * FROM tablet_ocorrencias ORDER BY id DESC LIMIT 50', {}, function(results)
        TriggerClientEvent("tablet:receiveRegistros", source, results)
    end)
end)

-- 8. LISTAR OFICIAIS
RegisterServerEvent("tablet:getOficiais")
AddEventHandler("tablet:getOficiais", function()
    local source = source
    local user_id = vRP.getUserId(source)
    local permAdmin = Config and Config.PermissaoAdmin or "comandante.permissao"
    local permOficial = Config and Config.Permissao or "policia.permissao"
    
    if vRP.hasPermission(user_id, permAdmin) then
        local users = vRP.getUsersByPermission(permOficial)
        local oficiaisList = {}
        for k,v in pairs(users) do
            local identity = vRP.getUserIdentity(v)
            if identity then
                table.insert(oficiaisList, { user_id = v, nome = identity.name.." "..identity.firstname, status = "Em Serviço" })
            end
        end
        TriggerClientEvent("tablet:receiveOficiais", source, oficiaisList)
    end
end)