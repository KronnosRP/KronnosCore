# Kronnos Fuel

Sistema de combustivel para vRPex integrado ao statebag `fuel` usado pela
`Kronnos_garagem`.

## Recursos

- Consumo por RPM e classe do veiculo.
- Persistencia compativel com a garagem.
- Interacao em todas as bombas GTA configuradas.
- Abastecimento por litros ou tanque cheio.
- Pagamento em dinheiro ou banco.
- Abastecimento gradual, animacao e bico na mao.
- Cancelamento com `X` e estorno automatico.
- Compra, recarga e uso de galao.
- Veiculos eletricos e bicicletas ignorados.
- Blips configuraveis.
- Protecao de distancia, sessao e timeout.

## Instalacao

O `server.cfg` desta base ja possui:

```cfg
ensure [Kronnos_scripts]
```

Portanto basta manter a pasta `Kronnos_fuel` dentro de `[Kronnos_scripts]` e
reiniciar o servidor ou executar:

```text
ensure Kronnos_fuel
```

## Configuracao

Precos, consumo, modelos, bombas, postos e blips ficam em `config.lua`.

## Exports client

```lua
exports["Kronnos_fuel"]:GetFuel(vehicle)
exports["Kronnos_fuel"]:SetFuel(vehicle, 75.0)
exports["Kronnos_fuel"]:AddFuel(vehicle, 10.0)
```

