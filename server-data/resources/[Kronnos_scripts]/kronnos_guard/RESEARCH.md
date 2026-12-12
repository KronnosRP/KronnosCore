# Relatorio de pesquisa do KronnosGuard

Data de acesso: 12 de junho de 2026.

## Fontes consultadas

| Fonte | Link | Confiabilidade | Resumo tecnico | Aplicacao no KronnosGuard |
|---|---|---:|---|---|
| Cfx.re - Secure your events | https://docs.fivem.net/docs/developers/server-security/ | Alta | Recomenda validar no servidor dinheiro, inventario, posicao, experiencia, state bags e permissoes. Alerta que checks client-side podem ser sobrescritos. | Secure events com schema, rate limit, permissao, distancia e consulta server-side. |
| Cfx.re - Server events | https://docs.fivem.net/docs/scripting-reference/events/server-events/ | Alta | Documenta `entityCreating`, `entityCreated`, `playerConnecting`, lifecycle de resources e eventos OneSync. `entityCreating` pode ser cancelado. | Entity guard cancelavel, verificacao de ban na conexao e auditoria de lifecycle. |
| Cfx.re - OneSync | https://docs.fivem.net/docs/scripting-reference/onesync/ | Alta | Recomenda entidades criadas no servidor, entity lockdown, routing buckets e state bags. | Prioridade para autoridade server-side e entidades registradas. |
| Cfx.re - State bags | https://docs.fivem.net/docs/scripting-manual/networking/state-bags/ | Alta | State bags sincronizam estado associado a players e entidades, com regras de replicacao. | Estado pode complementar integracoes, mas nao substitui validacao do servidor. |
| Cfx.re - playerConnecting | https://docs.fivem.net/docs/scripting-reference/events/list/playerConnecting/ | Alta | Explica deferrals e rejeicao de conexao antes da entrada. | Consulta de bans ativos com mensagem, motivo, ID e expiracao. |
| Cfx.re - playerDropped | https://docs.fivem.net/docs/scripting-reference/events/list/playerDropped/ | Alta | Fornece motivo, resource e codigo interno de desconexao. | Limpeza de estado temporario e log de sessao. |
| Cfx.re - client events | https://docs.fivem.net/docs/scripting-reference/events/client-events/ | Alta | Lista `gameEventTriggered` e lifecycle client-side. | Sinais auxiliares; nunca prova unica de ban permanente. |
| Cfx.re - server commands/convars | https://docs.fivem.net/docs/server-manual/server-commands/ | Alta | Documenta controles de eventos de rede, pure level e configuracoes de seguranca. | Recomendacoes de hardening no README, avaliadas por compatibilidade. |
| FiveGuard docs | https://docs.fiveguard.net/ | Media | Documentacao do fornecedor anuncia safe events, exports, painel, screenshots, bans e permissoes. | Benchmark conceitual de APIs e painel; nenhum codigo ou protocolo foi copiado. |
| FiveGuard - false bans | https://docs.fiveguard.net/false-bans | Media | Reconhece que resources legitimos exigem permissoes temporarias para reduzir falsos bans. | Exports temporarios de teleporte, godmode, invisibilidade, armas e entidades. |
| FiveGuard - auto safe events | https://docs.fiveguard.net/safe-events/auto-safe-events | Media | Alerta que protecao automatica de eventos pode causar falso ban e conflito com overrides. | KronnosGuard usa registro explicito com schema, sem sobrescrever globalmente `TriggerServerEvent`. |
| WaveShield docs - false bans de eventos | https://ayznnn.gitbook.io/waveshield-v4/troubleshooting/common-false-bans/trigger-client-server-events | Media | Relata conflitos entre protecoes, overrides e resources Lua/JS/C#. | Evitar monkey patch de funcoes nativas e exigir integracao explicita. |
| PL Protect | https://www.plnetworking.com/ | Media | Pagina comercial anuncia deteccao de noclip, aimbot e spawn de armas/veiculos. Detalhes tecnicos publicos sao limitados. | Apenas benchmark de cobertura anunciada. |
| Thunder Anti-Cheat | https://www.youtube.com/c/thunderanticheat | Baixa/Media | Canal oficial publico encontrado, mas sem documentacao tecnica atual suficiente para confirmar arquitetura, safe events ou tratamento de falso positivo. | Nenhuma implementacao foi derivada; apenas registro de existencia no benchmark. |
| Raven Anticheat | https://www.ravenac.net/ | Media | O fornecedor anuncia camadas client/server, evidencia, regras configuraveis, painel e ban global. Claims de deteccao e desempenho nao sao verificaveis externamente. | Separacao de camadas e evidencia; o KronnosGuard nao adota ban global. |
| ChocoHax / Lyxia | https://lynxcollective.ltd/ | Media | O fornecedor anuncia painel, mapa, protecao em tempo real, administracao e historico de banimentos. | Benchmark de operacao administrativa; nenhum codigo ou metodo proprietario foi usado. |
| SecureServe-AC | https://github.com/peleg-development/SecureServe-AC | Media/Alta | Projeto publico AGPL-3.0 com protecoes client/server, entidades, eventos, painel e whitelisting. | Referencia de categorias e necessidade de whitelist; implementacao original. |
| FIREAC | https://github.com/AmirrezaJaberi/FIREAC | Media/Alta | Projeto publico AGPL-3.0 com checks client-side e interceptacoes server-side. | Referencia de cobertura e de integracao com banco; nenhum trecho reutilizado. |
| FIREAC issue #82 | https://github.com/AmirrezaJaberi/FIREAC/issues/82 | Media | Relato de falso positivo em ped changer, resource stop e invisibilidade mesmo com whitelist. | Essas categorias nao geram ban permanente sozinhas. |
| anticheese-anticheat | https://github.com/Blumlaut/anticheese-anticheat | Media/Alta | Projeto publico Unlicense baseado em strikes e integrado ao EasyAdmin. | Risk score, acumulacao de sinais e separacao entre checks punitivos e informativos. |
| Anticheese issue #15 | https://github.com/Blumlaut/anticheese-anticheat/issues/15 | Media/Alta | Defende auditar resources e tratar todo evento do cliente como superficie hostil. | Prioridade para corrigir recursos vulneraveis da base vRPex. |
| Cfx.re Forum - proteger de cheaters | https://forum.cfx.re/t/how-to-protect-your-server-from-most-cheaters-easily-101/5160816 | Media | Discute convars, sons de rede, pure level e protecao server-side. | Checklist de hardening, sem aplicar configuracoes incompatíveis automaticamente. |

Thunder Anti-Cheat nao apresentou documentacao tecnica oficial atual suficiente para uma avaliacao detalhada. Raven e ChocoHax foram avaliados apenas pelas paginas oficiais de marketing/documentacao, portanto suas afirmacoes foram tratadas como claims do fornecedor, nao como resultados independentes.

## Comparativo

| Produto/projeto | Tipo | Protecoes publicamente anunciadas | Safe events | Painel | Logs | Ban global | Falso-ban handling | Screenshot | Server-side | Client-side | Limitacoes percebidas | Adaptacao original |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Cfx.re Docs | Documentacao | Eventos, OneSync, entidades, conexao, state bags | Conceito | Nao | Nao | Nao | Boas praticas | Nao | Sim | Sim | Nao e um anti-cheat pronto | Autoridade server-side e eventos cancelaveis |
| FiveGuard | Comercial | Safe events, entidades, deteccoes, bans e administracao | Sim | Sim | Sim | Nao confirmado | API de permissao temporaria | Sim | Sim | Sim | Claims nao auditaveis; docs alertam falso positivo | APIs temporarias e painel local, sem copiar protocolos |
| WaveShield | Comercial | Event protection, monitoramento e deteccoes | Sim/anunciado | Sim/anunciado | Sim/anunciado | Nao confirmado | Documentacao de conflitos | Nao confirmado | Sim/anunciado | Sim/anunciado | Protecao de evento documentada com restricoes por linguagem | Registro explicito, sem override global |
| PL Protect | Comercial | Noclip, aimbot, armas e veiculos | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Anunciado | Anunciado | Pouca documentacao tecnica publica | Apenas cobertura como benchmark |
| Thunder Anti-Cheat | Comercial | Claims em videos oficiais | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Nao confirmado | Anunciado | Sem documentacao tecnica atual verificavel | Nenhuma adaptacao especifica |
| Raven | Comercial | Camadas client/server, evidencia e regras configuraveis | Nao confirmado | Sim | Sim | Sim/anunciado | AI/anunciado | Evidencia/anunciada | Sim/anunciado | Sim/anunciado | Claims comerciais sem auditoria independente | Evidencia local e revisao; sem ban global |
| ChocoHax / Lyxia | Comercial | Painel, mapa, administracao e protecao em tempo real | Nao confirmado | Sim | Sim/anunciado | Anunciado | Nao confirmado | Nao confirmado | Sim/anunciado | Sim/anunciado | Detalhes internos proprietarios | Painel local e auditoria administrativa |
| SecureServe-AC | Open-source AGPL | Eventos, entidades, explosoes, armas, resource e painel | Anunciado | Sim | Sim | Nao | Whitelist documentada | Nao confirmado | Sim | Sim | Precisa configuracao por servidor | Whitelist temporaria e evidencia |
| FIREAC | Open-source AGPL | Grande conjunto client/server, banco e screenshot | Trigger protection | Sim | Sim | Nao | Whitelist, com issues de falso positivo | Sim | Sim | Sim | Checks client-side amplos e relatos de falso positivo | Client apenas auxiliar; score acumulativo |
| anticheese | Open-source Unlicense | Strikes, movimento e integracao administrativa | Nao | Via EasyAdmin | Webhook | Nao | Sistema de strikes | Nao | Parcial | Sim | Projeto antigo e dependente de EasyAdmin | Risk score sem dependencia administrativa |

## Conclusoes tecnicas

### Viavel e forte no servidor

- Schema, limites, cooldown e permissao em eventos.
- Calculo de dinheiro, item, preco e recompensa no servidor.
- Ban na conexao por identifiers.
- Interceptacao de `entityCreating`, explosoes e eventos de dano.
- Limites por owner, model blacklist e safe zones.
- Auditoria de comandos registrados por API segura.

### Fragil quando somente client-side

- Godmode, invisibilidade, noclip, teleporte, super jump, stamina e damage modifier.
- Heartbeat, resource stop e deteccao de menus.
- Tokens guardados no client. Eles elevam custo de abuso, mas nao provam legitimidade.

### Alto risco de falso positivo

- Teleporte, noclip e velocidade durante lag, interiores, spawn, revive ou scripts administrativos.
- Invisibilidade e godmode usados por hospital, creator, routing bucket ou cutscene.
- Entity spam em garagem, housing, mapas e scripts de empregos.
- Explosoes produzidas por recursos legitimos.
- Weapon checks durante loadout, respawn ou troca de personagem.

### Nunca devem banir permanentemente sozinhos

- Falha de heartbeat ou resource stop.
- Uma unica amostra de movimento.
- Invisibilidade, godmode ou super jump reportados apenas pelo client.
- Ping alto, packet loss, screenshot ausente ou resource reiniciando.

### Prevencao em vez de punicao

- Payload invalido deve ser descartado.
- Entidade proibida deve ser cancelada.
- Explosao proibida deve ser cancelada.
- Preco, recompensa e inventario devem ser recalculados.
- Evento administrativo sem permissao deve ser bloqueado e auditado.

## Checklist final

**Obrigatorios:** secure events, permissoes server-side, rate limit, risk score, banco/fallback, bans na conexao, entity guard, explosion guard, APIs seguras de dinheiro/item, logs e revisao admin.

**Opcionais:** screenshot sob acao administrativa, chat spam, listas externas e integracoes ESX/QBCore.

**Somente monitoramento:** resource stop, heartbeat, invisibilidade, super jump, damage modifier local e primeiro sinal de movimento.

**Podem punir automaticamente:** spam deterministico de evento, payload malicioso repetido, model blacklist server-side, explosao bloqueada repetida e weapon event blacklistado.

**Exigem revisao admin:** aimbot, noclip, teleporte, godmode, invisibilidade, speed hack e comportamento combinado sem evidencia server-side.
