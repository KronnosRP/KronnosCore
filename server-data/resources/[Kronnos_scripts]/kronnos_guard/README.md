# KronnosGuard

Anti-cheat modular para FiveM com prioridade em vRP/vRPex, autoridade server-side, evidencias e reducao de falso positivo.

O KronnosGuard nao le processos, arquivos ou memoria do computador do jogador. Ele usa apenas APIs do FiveM, eventos, natives permitidas, estado do servidor, NUI e banco de dados.

## Principios

1. Prevenir a acao invalida.
2. Nunca confiar em valores sensiveis enviados pelo client.
3. Tratar checks client-side como sinais auxiliares.
4. Somar risco antes de punir sinais ambiguos.
5. Registrar evidencia para revisao.
6. Permitir excecoes temporarias para scripts legitimos.

## Instalacao

1. Mantenha o nome da pasta como `kronnos_guard`.
2. Inicie `oxmysql`, framework e driver do banco antes do resource.
3. Importe `sql/kronnos_guard.sql`. O resource tambem tenta criar as tabelas automaticamente.
4. Adicione `ensure kronnos_guard` antes dos resources de gameplay.
5. Configure permissoes e limites em `config.lua`.
6. Comece com `Config.Mode = "monitor"` em homologacao.
7. Depois dos testes, altere para `balanced`.

Ordem recomendada:

```cfg
ensure oxmysql
ensure vrp
ensure vrp_oxmysql
ensure kronnos_guard
ensure [Core]
```

Permissoes ACE:

```cfg
add_ace group.admin kronnosguard.admin allow
add_ace group.admin kronnosguard.bans allow
add_ace group.admin kronnosguard.bypass allow
set kronnosguard_hash_salt "troque-por-um-valor-longo-e-privado"
```

No vRPex desta base, o painel aceita `dono.permissao`, `chefeadmin.permissao`,
`administrador.permissao`, `moderador.permissao` e `suporte.permissao`.
O bypass usa `staff.permissao`. Acoes de banimento exigem permissao de dono,
chefe admin ou administrador, ou as ACEs configuradas no `server.cfg`.

## Arquitetura

- `secure_events.lua`: schema, cooldown, rate limit, permissao, distancia e estado.
- `money_guard.lua` e `item_guard.lua`: operacoes auditadas com teto e origem.
- `entity_guard.lua`: intercepta `entityCreating`.
- `explosion_guard.lua`: intercepta `explosionEvent`.
- `weapon_guard.lua`: weapon events e sinais locais.
- `risk.lua`: score, decay, watch e thresholds.
- `detections.lua`: evidencia, banco, webhook e decisao.
- `bans.lua`: ban temporario/permanente e verificacao no connect.
- `admin*.lua`: painel e callbacks revalidados no servidor.
- `client/*.lua`: heartbeat e checks auxiliares de baixo custo.

## Modos

- `monitor`: somente logs e alertas.
- `manual`: nenhuma punicao automatica.
- `balanced`: pune quando existe acumulacao ou evidencia server-side.
- `strict`: reservado para configuracao testada; usa os mesmos thresholds configurados.

## Secure events

```lua
exports.kronnos_guard:RegisterSecureEvent("minhaloja:comprar", {
    schema = {
        product = { type = "string", required = true, maxLength = 64 },
        amount = { type = "number", required = true, integer = true, min = 1, max = 10 }
    },
    cooldown = 1,
    rateLimit = { max = 4, window = 10 },
    rejectExtraFields = true,
    riskOnFail = 25,
    logPayload = true
}, function(source, payload)
    local product = ServerProducts[payload.product]
    if not product then return end
    local total = product.price * payload.amount
    local paid = exports.kronnos_guard:RemoveMoneySecure(
        source, "cash", total, "purchase:" .. payload.product,
        { maxAmount = 50000, allowedResources = { GetCurrentResourceName() } }
    )
    if paid then
        exports.kronnos_guard:GiveItemSecure(
            source, product.item, payload.amount, "purchase:" .. payload.product,
            { allowedResources = { GetCurrentResourceName() } }
        )
    end
end)
```

O preco e o item sao obtidos de `ServerProducts`. O client envia apenas a escolha e quantidade dentro do schema.

### Banco

```lua
exports.kronnos_guard:RegisterSecureEvent("meubanco:depositar", {
    schema = {
        amount = { type = "number", required = true, integer = true, min = 1, max = 100000 }
    },
    cooldown = 1,
    rateLimit = { max = 5, window = 10 }
}, function(source, payload)
    if exports.kronnos_guard:RemoveMoneySecure(source, "cash", payload.amount, "bank_deposit") then
        exports.kronnos_guard:AddMoneySecure(source, "bank", payload.amount, "bank_deposit")
    end
end)
```

### Garagem

Antes de criar um veiculo para um jogador:

```lua
exports.kronnos_guard:RegisterLegalEntity(source, vehicleModel, 2, 15)
```

O servidor ainda deve verificar propriedade, garagem, estado do veiculo e limite de spawn.

### Itens entre jogadores

```lua
local options = { targetSource = target, maxDistance = 3.0, maxAmount = 20 }
local removed = exports.kronnos_guard:RemoveItemSecure(source, item, amount, "player_trade", options)
if removed then
    local given = exports.kronnos_guard:GiveItemSecure(target, item, amount, "player_trade", {
        targetSource = source, maxDistance = 3.0, maxAmount = 20
    })
    if not given then
        exports.kronnos_guard:GiveItemSecure(source, item, amount, "player_trade_rollback")
    end
end
```

## Exports

### Eventos

- `RegisterSecureEvent(eventName, options, callback)`
- `ValidatePayload(payload, schema, rejectExtraFields)`
- `AddEventRateLimit(source, eventName, settings)`
- `IsEventAllowed(source, eventName, payload, options)`

### Economia e inventario

- `AddMoneySecure(source, account, amount, reason, options)`
- `RemoveMoneySecure(source, account, amount, reason, options)`
- `SetMoneySecure(source, account, amount, reason, options)`
- `GiveItemSecure(source, item, amount, reason, options)`
- `RemoveItemSecure(source, item, amount, reason, options)`

### Excecoes temporarias

- `RegisterLegalTeleport(source, reason, durationSeconds)`
- `RegisterLegalGodmode(source, reason, durationSeconds)`
- `RegisterLegalInvisible(source, reason, durationSeconds)`
- `RegisterLegalWeaponGive(source, weapon, reason, durationSeconds)`
- `RegisterLegalEntity(source, model, entityType, durationSeconds)`
- `RegisterLegalExplosion(source, reason, durationSeconds)`

### Administracao e integracao

- `RegisterProtectedCommand(command, permission, callback, restricted)`
- `CanUseProtectedCommand(source, command)`
- `GetRiskScore(source)`
- `ReportDetection(source, type, severity, details, serverEvidence)`

## Comandos

- `/kg`
- `/kronnosguard`
- `/anticheat`
- `/kgclose`

Cada callback do painel verifica novamente a permissao no servidor. Esconder a NUI ou verificar permissao apenas no client nao seria suficiente.

## Webhooks e privacidade

Webhooks ficam em `config.lua`, carregado somente no servidor. `default` recebe todos os canais sem URL propria.
Use `kgwebhooktest` no console ou como administrador para validar a integracao.

Exports disponiveis:

- `SendWebhook(channel, title, data, severity, description)`
- `SendDetectionWebhook(data, severity)`
- `SendBanWebhook(data)`
- `SendKickWebhook(data)`
- `SendAdminWebhook(data)`
- `SendErrorWebhook(title, data)`

### Captura de tela e video

No painel, abra `Jogadores`, clique em `Gerenciar` e selecione
`Capturar tela e enviar ao Discord` ou `Gravar 10 segundos e enviar ao Discord`.
As evidencias usam `screencapture`, sao enviadas ao webhook de acoes
administrativas e registram solicitante, alvo, passaportes e resultado em
`kg_logs`.

A captura registra o render do jogo. NUI de outros resources, menus externos
e overlays injetados por executores podem nao aparecer. Elementos desenhados
dentro do mundo do GTA podem aparecer, mas screenshot ou video ausente nunca
deve ser tratado sozinho como prova de que o jogador esta limpo.

O intervalo entre capturas do mesmo alvo por administrador e configurado por
`Config.Privacy.screenshotCooldownSeconds`. Para videos, use
`Config.Privacy.videoCooldownSeconds`, `videoDurationSeconds`, `videoMaxWidth`
e `videoMaxHeight`.

### Wall administrativo

No gerenciamento de qualquer jogador, use `Ativar wall administrativo`.
O wall mostra nome, ID, distancia, vida, colete, linhas e caixas dos jogadores
carregados pelo OneSync. Durante os testes, o proprio administrador tambem e
incluido e aparece com a marcacao `VOCE`.

Com `storeIp=false` e `hashIp=true`, o endereco IP puro nao e persistido pelo KronnosGuard. Screenshots ficam desativadas e nao sao coletadas automaticamente.

## Banco offline

Sem `oxmysql`, o resource inicia em memoria e mostra aviso no console. Detections, logs e bans deixam de persistir entre reinicios. Esse fallback serve para manter o servidor operacional, nao para producao.

## Hardening recomendado

Avalie em homologacao:

```cfg
sv_scriptHookAllowed 0
sv_endpointprivacy true
sv_enableNetworkedSounds false
sv_enableNetworkedPhoneExplosions false
sv_enableNetworkedScriptEntityStates false
```

Essas convars podem quebrar resources legitimos. Consulte a documentacao da Cfx.re e teste antes de aplicar.

Rotacione a `sv_licenseKey` e webhooks que estavam expostos na base original. Use usuario MySQL dedicado com senha e privilegios apenas no schema.

## Limitacoes reais

O KronnosGuard reduz abuso, mas nao garante bloqueio de 100%:

- Um executor pode manipular ou bloquear checks client-side.
- Noclip, aimbot, ESP e triggerbot exigem contexto e revisao.
- Tokens presentes no client podem ser reproduzidos.
- Um evento vulneravel em outro resource continua perigoso ate ser migrado.
- Scripts legitimos podem parecer spam se limites forem configurados sem homologacao.
- O fallback em memoria nao protege bans depois de reiniciar.
- NUI devtools nao possui uma deteccao confiavel e nao invasiva que justifique ban automatico.

## Reducao de falso ban

- Use `monitor` por pelo menos um ciclo completo de gameplay.
- Registre teleporte, invencibilidade, invisibilidade, arma, entidade e explosao legitimos.
- Nao use ban permanente para um unico sinal client-side.
- Ajuste limites usando logs reais de garagem, casas, creator, hospital e empregos.
- Mantenha bypass administrativo restrito e auditado.
- Revise detections no painel antes de elevar thresholds ou severidades.

## Revisao e desbanimento

No painel, abra `Bans`, pesquise o `ban_id` e use `Desbanir`. A acao define `active=0` e registra o administrador. Para auditoria manual:

```sql
SELECT * FROM kg_bans WHERE ban_id = 'KG-...';
SELECT * FROM kg_detections WHERE license = 'license:...' ORDER BY id DESC;
UPDATE kg_bans SET active = 0 WHERE ban_id = 'KG-...';
```

## Testes

Execute os cenarios em:

- `tests/test_plan.md`
- `tests/manual_tests.md`
- `tests/false_positive_tests.md`

Nao habilite `balanced` ou `strict` antes de validar garagem, hospital, creator, inventario, banco, empregos e administracao.
