--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: command_guard.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Commands = { registry = {} }

function KG.Commands.canUse(source, commandName)
    local permission = Config.ProtectedCommands[commandName]
    if not permission then return true end
    if KG.Permissions.check(source, permission) then return true end
    KG.Detections.report(source, "protected_command:" .. commandName, "medium", {
        command = commandName
    }, { serverEvidence = true, points = 25 })
    return false
end

function KG.Commands.register(commandName, permission, callback, restricted)
    if type(commandName) ~= "string" or commandName == "" or type(callback) ~= "function" then
        return false, "invalid_command"
    end
    if KG.Commands.registry[commandName] then return false, "already_registered" end
    permission = permission or Config.ProtectedCommands[commandName]
    KG.Commands.registry[commandName] = { permission = permission }
    RegisterCommand(commandName, function(source, args, rawCommand)
        if source > 0 and not KG.Permissions.check(source, permission) then
            KG.Detections.report(source, "protected_command:" .. commandName, "medium", {
                command = rawCommand
            }, { serverEvidence = true, points = 25 })
            return
        end
        local ok, errorMessage = pcall(callback, source, args, rawCommand)
        if not ok then KG.DB.addLog("error", "Erro em comando protegido", { command = commandName, error = errorMessage }) end
    end, restricted == true)
    return true
end

exports("RegisterProtectedCommand", KG.Commands.register)
exports("CanUseProtectedCommand", KG.Commands.canUse)
