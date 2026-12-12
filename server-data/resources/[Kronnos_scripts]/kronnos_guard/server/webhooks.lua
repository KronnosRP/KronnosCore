--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: webhooks.lua.

==========================================================
]]
if not _PerformHttpRequestWrapperAdded then
    _PerformHttpRequestWrapperAdded = true
    local _original_PerformHttpRequest = PerformHttpRequest
    PerformHttpRequest = function(url, cb, method, data, headers)
        if type(url) ~= "string" or url == "" or url == "none" then return end
        return _original_PerformHttpRequest(url, cb, method, data, headers)
    end
end
local KG = KronnosGuard
KG.Webhooks = {}

local colors = {
    info = 9807270,
    low = 9807270,
    medium = 16766720,
    high = 16744192,
    critical = 15158332
}

local function webhookUrl(channel)
    local configured = Config.Webhooks[channel]
    if type(configured) == "string" and configured ~= "" then return configured end
    local fallback = Config.Webhooks.default
    return type(fallback) == "string" and fallback ~= "" and fallback or nil
end

function KG.Webhooks.getUrl(channel)
    return webhookUrl(channel)
end

local function stringify(value)
    if type(value) == "table" then return KG.Utils.safeJson(value) end
    if value == nil then return "Nao informado" end
    return tostring(value)
end

local function fieldsFrom(data)
    local fields = {}
    local keys = {}
    for key in pairs(data or {}) do table.insert(keys, tostring(key)) end
    table.sort(keys)

    for _, key in ipairs(keys) do
        local value = data[key]
        if key ~= "ip" or Config.Privacy.storeIp then
            table.insert(fields, {
                name = key:sub(1, 256),
                value = ("```%s```"):format(stringify(value):sub(1, 900)),
                inline = true
            })
        end
        if #fields >= 25 then break end
    end
    return fields
end

local function perform(url, payload, attempt)
    PerformHttpRequest(url, function(status, response)
        status = tonumber(status) or 0
        if status >= 200 and status < 300 then return end

        if status == 429 and attempt < 2 then
            local body = KG.Utils.decode(response, {})
            local retryAfter = math.max(1, math.ceil((tonumber(body.retry_after) or 1000) / 1000))
            SetTimeout(retryAfter * 1000, function()
                perform(url, payload, attempt + 1)
            end)
            return
        end

        KG.Utils.log("warn", "Webhook retornou HTTP " .. tostring(status))
    end, "POST", json.encode(payload), {
        ["Content-Type"] = "application/json"
    })
end

function KG.Webhooks.send(channel, title, data, severity, description)
    local url = webhookUrl(channel)
    if not url then return false, "webhook_not_configured" end

    local payload = {
        username = Config.Webhooks.username or KG_CONSTANTS.NAME,
        avatar_url = Config.Webhooks.avatarUrl ~= "" and Config.Webhooks.avatarUrl or nil,
        allowed_mentions = { parse = {} },
        embeds = {{
            author = { name = "KRONNOSGUARD / SISTEMA DE PROTECAO" },
            title = tostring(title or "Registro do sistema"):sub(1, 256),
            description = description and tostring(description):sub(1, 4000) or nil,
            color = colors[severity or "info"] or colors.info,
            fields = fieldsFrom(data),
            footer = {
                text = ("%s %s | modo %s"):format(
                    KG_CONSTANTS.NAME,
                    KG_CONSTANTS.VERSION,
                    Config.Mode
                )
            },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }

    perform(url, payload, 1)
    return true
end

function KG.Webhooks.detection(data, severity)
    return KG.Webhooks.send("detections", "Deteccao registrada", data, severity or "medium")
end

function KG.Webhooks.ban(data)
    return KG.Webhooks.send("bans", "Banimento aplicado", data, "critical")
end

function KG.Webhooks.kick(data)
    return KG.Webhooks.send("kicks", "Jogador removido", data, "high")
end

function KG.Webhooks.adminAction(data)
    return KG.Webhooks.send("adminActions", "Acao administrativa", data, "info")
end

function KG.Webhooks.error(title, data)
    return KG.Webhooks.send("errors", title or "Erro interno", data, "high")
end

function KG.Webhooks.test(source)
    return KG.Webhooks.send("default", "Webhook conectado", {
        servidor = GetConvar("sv_projectName", "Unity Roleplay"),
        origem = source == 0 and "console" or (GetPlayerName(source) or source),
        framework = KG.Framework.name,
        horario_utc = os.date("!%d/%m/%Y %H:%M:%S")
    }, "info", "O canal de auditoria do KronnosGuard foi configurado com sucesso.")
end

RegisterCommand("kgwebhooktest", function(source)
    if source ~= 0 and not KG.Permissions.check(source, Config.Permissions.manageBans) then
        TriggerClientEvent("chat:addMessage", source, {
            args = { KG_CONSTANTS.NAME, KG_LOCALE.no_permission }
        })
        return
    end
    local success, errorMessage = KG.Webhooks.test(source)
    if source ~= 0 then
        TriggerClientEvent("chat:addMessage", source, {
            args = {
                KG_CONSTANTS.NAME,
                success and "Webhook de teste enviado." or ("Falha: " .. tostring(errorMessage))
            }
        })
    end
end, false)

exports("SendWebhook", function(channel, title, data, severity, description)
    return KG.Webhooks.send(channel, title, data, severity, description)
end)

exports("SendDetectionWebhook", KG.Webhooks.detection)
exports("SendBanWebhook", KG.Webhooks.ban)
exports("SendKickWebhook", KG.Webhooks.kick)
exports("SendAdminWebhook", KG.Webhooks.adminAction)
exports("SendErrorWebhook", KG.Webhooks.error)
