# Matriz de falso positivo

| Cenario legitimo | Integracao exigida | Resultado |
|---|---|---|
| Garagem cria veiculo | `RegisterLegalEntity` antes do spawn | Veiculo nao entra no limite temporario |
| Hospital aplica invencibilidade | `RegisterLegalGodmode` | Sinal ignorado durante a janela |
| Creator deixa player invisivel | `RegisterLegalInvisible` | Sem score durante a janela |
| Admin usa noclip/teleporte | ACE/vRP bypass ou `RegisterLegalTeleport` | Sem score |
| Spawn selector teleporta | `RegisterLegalTeleport` | Sem alerta |
| Loadout entrega arma | `RegisterLegalWeaponGive` | Weapon event aceito |
| Script cria explosao controlada | `RegisterLegalExplosion` | Explosao nao bloqueada |
| Jogador com ping acima de 250 | Config de protecao | Movimento ignorado |
| Resource reinicia | Modo monitor durante manutencao | Sem ban automatico por heartbeat |
| Banco legitimo movimenta saldo | Exports seguros e teto adequado | Operacao auditada sem detection |

