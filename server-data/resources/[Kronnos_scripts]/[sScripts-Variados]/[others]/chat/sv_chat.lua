if not _PerformHttpRequestWrapperAdded then
    _PerformHttpRequestWrapperAdded = true
    local _original_PerformHttpRequest = PerformHttpRequest
    PerformHttpRequest = function(url, cb, method, data, headers)
        if type(url) ~= "string" or url == "" or url == "none" then return end
        return _original_PerformHttpRequest(url, cb, method, data, headers)
    end
end
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP","vRP")

local func = exports["vrp"]

local webhookchatgeral = ""
local webhookchat190 = ""
local webhookchat192 = ""
local webhookchatadmin = ""
local webhookchatbandidos = ""
local webhookchatilegal = ""
local webhookchatmc = ""
local webhookchattw = ""

function SendWebhookMessage(webhook,message)
    if webhook ~= nil and webhook ~= "" then
        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
    end
end


RegisterServerEvent('chat:init')
RegisterServerEvent('chat:addTemplate')
RegisterServerEvent('chat:addMessage')
RegisterServerEvent('chat:addSuggestion')
RegisterServerEvent('chat:removeSuggestion')
RegisterServerEvent('_chat:messageEntered')
RegisterServerEvent('chat:clear')
RegisterServerEvent('__cfx_internal:commandFallback')

AddEventHandler('_chat:messageEntered',function(author,color,message)
	local source = source
	local user_id = vRP.getUserId(source)
	
	local status,time = func:getCooldown(user_id, "inventario")

	if status then 

		local identity = vRP.getUserIdentity(user_id)

		if not message or not author or not identity then
			return
		end

		if not WasEventCanceled() then
			TriggerClientEvent("chatMessage",source,identity.name.." "..identity.firstname,{131,174,0},message)
            SendWebhookMessage(webhookchatgeral, "```prolog\n[CHAT GERAL]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
			local players = vRPclient.getNearestPlayers(source,10)
			for k,v in pairs(players) do
				TriggerClientEvent("chatMessage",k,identity.name.." "..identity.firstname,{131,174,0},message)
			end
		end
	end
end)

AddEventHandler('__cfx_internal:commandFallback',function(command)
	local name = GetPlayerName(source)
	if not command or not name then
		return
	end

	if not WasEventCanceled() then
		TriggerEvent("chatMessage",source,name,'/'..command)
	end
	CancelEvent()
end)

local commandos = {
	["e"] = { help = "teste" },
}

  -- SUGESTÃO DE COMANDOS
local function refreshCommands(player)
    if GetRegisteredCommands then
        local registeredCommands = GetRegisteredCommands()

        local suggestions = {}

        for _, command in ipairs(registeredCommands) do
            if IsPlayerAceAllowed(player, ('command.%s'):format(command.name)) then
                table.insert(suggestions, {
                    name = '/' .. command.name,
                    help = '' -- COLOCAR DESC DE COMANDOS
                })
            end
        end

        TriggerClientEvent('chat:addSuggestions', player, suggestions)
    end
end

AddEventHandler('chat:init', function()
    refreshCommands(source)
end)

AddEventHandler('onServerResourceStart', function(resName)
    Citizen.Wait(1)

    for _, player in ipairs(GetPlayers()) do
        refreshCommands(player)
    end
end)

RegisterCommand('190', function(source, args, rawCommand)
    local message = rawCommand:sub(4)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    fal =  "Policia" 

    if vRP.hasPermission(user_id, "dono.permissao") then
        TriggerClientEvent('chat:addMessage', -1, {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(35, 142, 219,0.9) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><img style="width: 18px" src=""> {0}: {1}</div>',
            args = { fal, message }
        })
        SendWebhookMessage(webhookchat190, "```prolog\n[CHAT 190]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end, false)

RegisterCommand('ilegal', function(source, args, rawCommand)
    local message = rawCommand:sub(8)
    local user_id = vRP.getUserId(source)
    if user_id ~= nil then
        for k, v in pairs(vRP.getUsers()) do
            if not vRP.hasPermission(k, "policia.permissao") or not vRP.hasPermission(k, "paisanapolicia.permissao") then
                TriggerClientEvent('chat:addMessage', v, {
                    template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(0, 0, 0,0.7) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><i class="fab fa-twitter"></i> Anônimo: {1}</div>',
                    args = { fal, message }
                })
            end
        end
        SendWebhookMessage(webhookchatilegal, "```prolog\n[CHAT Ilegal]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end)

RegisterCommand('tw', function(source, args, rawCommand)
    local message = rawCommand:sub(3)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    fal = identity.name.. " " .. identity.firstname
    TriggerClientEvent('chat:addMessage', -1, {
        template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(36, 211, 242,1) 3%, rgba(36, 211, 242,0) 95%); border-radius: 15px 50px 30px 5px;"><img style="width: 20px" src=""> @{0}: {1}</div>',
        args = { fal, message }
    })
    SendWebhookMessage(webhookchattw, "```prolog\n[CHAT TW]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
end, false)

RegisterCommand('bandidos', function(source, args, rawCommand)
    local message = rawCommand:sub(9)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    TriggerClientEvent('chat:addMessage', -1, {
        template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(0, 0, 0,0.7) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><i class="fab fa-twitter"></i> Bandidos: {1}</div>',
        args = { fal, message }
    })
    SendWebhookMessage(webhookchatbandidos, "```prolog\n[CHAT Bandidos]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
end, false)


RegisterCommand('192', function(source, args, rawCommand)
    local message = rawCommand:sub(4)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    fal = identity.name.. " " .. identity.firstname
    if vRP.hasPermission(user_id, "dono.permissao") then
        TriggerClientEvent('chat:addMessage', -1, {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(0, 100, 0,0.7) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><img style="width: 18px" src=""> @HP {0}: {1}</div>',
            args = { fal, message }
        })
    SendWebhookMessage(webhookchat192, "```prolog\n[CHAT 192]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end, false)

RegisterCommand('admin', function(source, args, rawCommand)
    local message = rawCommand:sub(6)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    fal = identity.name.. " " .. identity.firstname
    if vRP.hasPermission(user_id, "dono.permissao") or vRP.hasPermission(user_id, "administrador.permissao") or vRP.hasPermission(user_id, "moderador.permissao") or vRP.hasPermission(user_id, "suporte.permissao") then --or vRP.hasPermission(user_id, "mqcu.permissao") then
        TriggerClientEvent('chat:addMessage', -1, {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(255, 10, 10,0.7) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><img style="width: 17px" src=""> Prefeitura: {1}</div>',
            args = { fal, message }
        })
    SendWebhookMessage(webhookchatadmin, "```prolog\n[CHAT Admin]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
    end
end, false)

RegisterCommand('mc', function(source, args, rawCommand)
    local message = rawCommand:sub(3)
    local user_id = vRP.getUserId(source)
    local identity = vRP.getUserIdentity(user_id)
    TriggerClientEvent('chat:addMessage', -1, {
        template = '<div style="padding: 0.5vw; margin: 0.5vw; background-image: linear-gradient(to right, rgba(255, 117, 24,0.7) 3%, rgba(0, 0, 0,0) 95%); border-radius: 15px 50px 30px 5px;"><i class="fab fa-twitter"></i> Mecânica: {1}</div>',
        args = { fal, message }
    })
    SendWebhookMessage(webhookchatmc, "```prolog\n[CHAT Mecânica]\n[ID]: "..user_id.."\n[Mensagem]: "..message.."\n"..os.date("[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."```")
end, false)



RegisterCommand('clear', function(source)
    local user_id = vRP.getUserId(source);
    if user_id ~= nil then
        if vRP.hasPermission(user_id, "dono.permissao") then
            TriggerClientEvent("chat:clear", -1);
        else
            TriggerClientEvent("chat:clear", source);
        end
    end
end)















































































































































































































































































































































































































































































































































































































































































































































































































