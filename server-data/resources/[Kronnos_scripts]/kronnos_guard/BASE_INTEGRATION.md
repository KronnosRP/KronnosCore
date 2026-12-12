# Integracao com a base Unity vRPex

## Correcoes aplicadas

- `unity_core/itemdrop`: o evento remoto `DropSystem:drop` nao cria mais qualquer item. Chamadas sao tratadas como evidencia critica.
- `five_setgroup`: a permissao admin e validada novamente no evento de confirmacao; grupos e target sao validados.
- `unity_core/player`: pagamento de salario possui cooldown server-side de 29 minutos.
- `vrp_bank`: deposito e saque rejeitam nil, NaN, fracao, negativo, zero e valores acima de 100.000.
- `vrp_concessionaria`: consulta de estoque nao devolve mais dinheiro sem pagamento previo.
- `vrp_vehCustom`: reparo so confirma depois do pagamento, tipos de mod sao validados e customizacao exige propriedade da placa.
- `server.cfg`: `kronnos_guard` inicia depois de vRP/oxmysql e antes dos
  recursos avulsos carregados no final da base.

## Migracao prioritaria

1. `vrp_skinshop`: `LojaDeRoupas:Comprar` ainda recebe o preco calculado pelo client. O servidor deve receber as categorias escolhidas, validar a lista e calcular `quantidade * 75`.
2. `vrp_legacyfuel`: preco, combustivel inicial e combustivel final chegam do client. Crie uma sessao de abastecimento server-side, valide proximidade da bomba e derive o custo no servidor.
3. `vrp_vehCustom`: alem das correcoes aplicadas, associe cada compra a uma sessao de oficina e ao veiculo registrado no servidor.
4. `shops`: reative a verificacao de distancia em `openShop` e vincule `buyProduct` a uma sessao de loja aberta no servidor.
5. `diminuirpena`: use cooldown e confirme que o jogador esta na rota/area e executando o trabalho prisional.
6. `tryextras`, sincronizacao de portas, reboque e reparos: confirme ownership, distancia e permissao antes de retransmitir para todos.
7. `vrp_tattoo` e `vrp_barbershop`: valide custo e dados persistidos no servidor.
8. Comandos administrativos: mantenha permission check dentro de cada handler ou migre para `RegisterProtectedCommand`.

## Padrao para migracao

1. O client solicita uma acao.
2. O servidor valida source, estado, distancia, cooldown e permissao.
3. O servidor escolhe item, valor e quantidade.
4. O servidor aplica a operacao pelos exports seguros.
5. O servidor registra motivo e resource de origem.

Nao envie ao servidor `user_id`, preco final, nome livre de item, recompensa ou permissao calculada no client.
