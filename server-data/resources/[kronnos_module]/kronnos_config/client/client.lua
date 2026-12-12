--[[
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_config: client.lua.

==========================================================
]]
-- Evita erros no client-side em arquivos de config compartilhados da base vRP
exports("GetWebhook", function(name)
    return ""
end)

-- O log de inicialização do client foi removido a pedido do usuário.
