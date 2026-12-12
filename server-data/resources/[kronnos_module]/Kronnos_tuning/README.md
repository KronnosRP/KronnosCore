# Kronnos Tuning

Sistema premium de tunagem integrado com `Kronnos_garagem`.

## Banco

O script reutiliza `vrp_user_vehicles.properties`. A garagem atual ja consulta e salva esse campo.

Se sua tabela nao tiver o campo, use `sql/migration.sql`.

## Integracao

- Ao guardar veiculo, `Kronnos_garagem` passa a capturar propriedades pelo export de `Kronnos_tuning`.
- Ao retirar veiculo, `Kronnos_garagem` aplica a tunagem pelo export `ApplyVehicleTuning`.
- O servidor do tuning tambem salva no mesmo campo `properties`, validando dono, proximidade da oficina e pagamento.

## Configuracao

Edite `config.lua`:

- `Config.Locations`: oficinas.
- `Config.Prices`: precos.
- `Config.PaymentType`: `bank`, `wallet` ou `full`.
- `Config.UsePermission` e `Config.Permission`: trava por permissao.

## Teste rapido

1. Reinicie `Kronnos_tuning` e `Kronnos_garagem`.
2. Retire um veiculo da garagem.
3. Va ate uma oficina configurada.
4. Aperte `E` dentro do veiculo.
5. Aplique uma modificacao e confirme.
6. Guarde o veiculo na garagem.
7. Retire novamente e confira se a tunagem voltou aplicada.
