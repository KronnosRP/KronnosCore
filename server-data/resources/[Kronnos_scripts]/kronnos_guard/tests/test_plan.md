# Plano de testes

Ambiente: servidor de homologacao com OneSync, dois jogadores, uma conta admin e banco separado.

| Area | Objetivo | Passos | Resultado esperado | Evidencia | Falso positivo |
|---|---|---|---|---|---|
| Evento valido | Aceitar schema correto | Registrar evento e enviar payload permitido | Callback executa uma vez | Contador `accepted` | Baixo |
| Evento invalido | Bloquear tipo errado | Enviar string em campo numerico | Callback nao executa; detection criada | `kg_detections` | Baixo |
| Campo extra | Rejeitar dados nao declarados | Adicionar campo ao payload | Evento bloqueado | Painel/event stats | Baixo |
| Numero negativo | Validar limites | Enviar `amount=-1` | Evento bloqueado | Detection schema | Baixo |
| String gigante | Limitar payload | Enviar string acima do maximo | Evento bloqueado | Detection schema | Baixo |
| Spam | Validar janela | Disparar acima do `rateLimit.max` | Excesso bloqueado e score somado | Event stats/log | Baixo |
| Sem permissao | Proteger operacao | Chamar evento administrativo como usuario | Bloqueio e detection | Webhook/painel | Baixo |
| Dinheiro | Valor valido | Chamar `AddMoneySecure` por resource autorizado | Saldo e log alterados | `kg_logs` | Baixo |
| Dinheiro negativo | Rejeitar valor | Chamar export com valor negativo | Sem alteracao | Retorno `invalid_amount` | Baixo |
| Dinheiro absurdo | Rejeitar teto | Valor acima de `maxMoneyPerAction` | Sem alteracao | Retorno `amount_too_high` | Baixo |
| Sem motivo | Exigir auditoria | Motivo vazio | Sem alteracao | Retorno `invalid_reason` | Baixo |
| Item valido | Entregar item existente | Chamar `GiveItemSecure` | Inventario recebe e loga | Inventario/log | Baixo |
| Item invalido | Rejeitar item | Nome inexistente | Sem alteracao | `unknown_item` | Baixo |
| Item absurdo | Limitar quantidade | Quantidade acima do teto | Sem alteracao | `amount_too_high` | Baixo |
| Troca distante | Validar distancia | Informar target longe | Sem alteracao | `distance` | Medio |
| Entidade autorizada | Respeitar janela legal | Registrar model e criar entidade | Entidade permanece | Sem detection | Medio |
| Entidade bloqueada | Cancelar blacklist | Criar model blacklistado | Entidade cancelada | Detection server | Baixo |
| Spam de objeto | Limitar owner | Criar objetos acima da janela | Excesso cancelado | Detection server | Medio |
| Teleporte legal | Evitar falso positivo | Registrar export e teleportar | Sinal ignorado | `legal_exception` | Baixo |
| Teleporte suspeito | Acumular amostras | Mover acima do limite repetidamente | Score e alerta | Detection client | Alto |
| Ping alto | Ignorar movimento | Simular ping acima do limite | Detection ignorada | `ignored_detection` | Medio |
| Hospital | Godmode temporario | Registrar janela e reviver | Sem punicao | `legal_exception` | Medio |
| Admin noclip | Bypass autorizado | Usar noclip com permissao | Sem score | Sem detection | Medio |
| Painel admin | Autorizar abertura | Executar `/kg` | Painel abre | Admin action | Baixo |
| Painel usuario | Bloquear abertura | Executar `/kg` sem permissao | Painel nao abre; detection | Detection server | Baixo |
| Ban manual | Persistir ban | Aplicar ban temporario | Player removido e ban ativo | `kg_bans` | Baixo |
| Unban | Revogar ban | Desbanir pelo painel | `active=0` | Admin action | Baixo |
| Banco offline | Fallback | Parar oxmysql antes do KG | Resource inicia com aviso | Console | Alto: dados nao persistem |

O campo "resultado real" deve ser preenchido durante homologacao, anexando ID da detection, ban ID e screenshot do painel quando aplicavel.

