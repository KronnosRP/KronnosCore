--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: schemas.lua.

==========================================================
]]
KG_SCHEMAS = {
    adminAction = {
        action = { type = "string", required = true, maxLength = 32 },
        target = { type = "number", required = true, min = 1, max = 65535 },
        reason = { type = "string", required = false, maxLength = 256 },
        duration = { type = "number", required = false, min = 1, max = 525600 }
    },
    clientDetection = {
        detectionType = { type = "string", required = true, maxLength = 64 },
        details = { type = "table", required = false, maxItems = 24 },
        sampleCount = { type = "number", required = false, min = 1, max = 100 }
    }
}

