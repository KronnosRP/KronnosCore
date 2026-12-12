--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: permissions.lua.

==========================================================
]]
local KG = KronnosGuard
KG.Permissions = {}

function KG.Permissions.check(source, permission)
    if source == 0 then return true end
    if type(permission) == "table" then
        if permission.ace and IsPlayerAceAllowed(source, permission.ace) then return true end
        if type(permission.vrp) == "table" then
            for _, vrpPermission in ipairs(permission.vrp) do
                if KG.Framework.hasPermission(source, vrpPermission) then return true end
            end
        elseif permission.vrp and KG.Framework.hasPermission(source, permission.vrp) then
            return true
        end
        return false
    end
    return IsPlayerAceAllowed(source, permission) or KG.Framework.hasPermission(source, permission)
end

function KG.Permissions.isStaff(source)
    return KG.Framework.isStaff(tonumber(source))
end

function KG.Permissions.isTrusted(source)
    if KG.State.trusted[source] then return true end
    local identifiers = KG.Utils.getIdentifiers(source)
    identifiers.user_id = tostring(KG.Framework.getUserId(source) or "")
    if KG.DB.available then
        for kind, value in pairs(identifiers) do
            if value then
                local found = KG.DB.scalar(
                    "SELECT id FROM kg_trusted_players WHERE identifier_type = ? AND identifier_value = ? AND active = 1 LIMIT 1",
                    { kind, value }
                )
                if found then
                    KG.State.trusted[source] = true
                    return true
                end
            end
        end
    else
        for _, entry in ipairs(KG.DB.memory.trusted) do
            if entry.active == 1 and identifiers[entry.identifier_type] == entry.identifier_value then
                KG.State.trusted[source] = true
                return true
            end
        end
    end
    return false
end

function KG.Permissions.hasBypass(source)
    return KG.Permissions.isStaff(source)
        or KG.Permissions.check(source, Config.Permissions.bypass)
end

function KG.Permissions.addTrusted(source, identifierType, identifierValue, note, addedBy)
    if not identifierType or not identifierValue then return false, "invalid_identifier" end
    if KG.DB.available then
        KG.DB.update([[INSERT INTO kg_trusted_players
            (identifier_type,identifier_value,note,added_by,active) VALUES (?,?,?,?,1)
            ON DUPLICATE KEY UPDATE note=VALUES(note),added_by=VALUES(added_by),active=1]],
            { identifierType, identifierValue, note or "", addedBy or "system" })
    else
        table.insert(KG.DB.memory.trusted, {
            identifier_type = identifierType, identifier_value = identifierValue,
            note = note, added_by = addedBy, active = 1
        })
    end
    if source and source > 0 then KG.State.trusted[source] = true end
    return true
end

function KG.Permissions.removeTrusted(source, identifierType, identifierValue)
    if KG.DB.available then
        KG.DB.update("UPDATE kg_trusted_players SET active = 0 WHERE identifier_type = ? AND identifier_value = ?",
            { identifierType, identifierValue })
    else
        for _, entry in ipairs(KG.DB.memory.trusted) do
            if entry.identifier_type == identifierType and entry.identifier_value == identifierValue then entry.active = 0 end
        end
    end
    if source and source > 0 then KG.State.trusted[source] = nil end
    return true
end
