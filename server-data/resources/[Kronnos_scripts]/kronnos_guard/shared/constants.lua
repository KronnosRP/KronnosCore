--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: constants.lua.

==========================================================
]]
KG_CONSTANTS = {
    NAME = "KronnosGuard",
    VERSION = "1.0.0",
    SEVERITY = {
        info = 0,
        low = 10,
        medium = 25,
        high = 50,
        critical = 100
    },
    ACTION = {
        LOG = "log",
        ALERT = "alert",
        KICK = "kick",
        TEMP_BAN = "temp_ban",
        PERM_BAN = "perm_ban",
        FREEZE = "freeze",
        WATCH = "watch"
    },
    STATUS = {
        NORMAL = "normal",
        WATCHED = "watched",
        TRUSTED = "trusted",
        PUNISHED = "punished"
    }
}

