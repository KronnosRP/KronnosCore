# Configuração

## Arquivos principais

- `server-data/server.cfg`: configuração local privada.
- `server-data/server.cfg.example`: modelo público.
- `server-data/resources/[smartphone]/smartphone/config.json`: configuração privada do smartphone.
- `server-data/resources/[smartphone]/smartphone/config.example.json`: modelo público.
- `server-data/resources/[Kronnos_scripts]/kronnos_guard/config.lua`: regras do KronnosGuard.
- `server-data/resources/[kronnos_module]/Kronnos_garagem/config.lua`: garagens e segurança.

## Banco de dados

```cfg
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/DATABASE"
set mysql_slow_query_warning 200
set mysql_debug false
set mysql_transaction_isolation_level 2
```

## FiveM

- `sv_licenseKey`: chave Cfx.re privada.
- `sv_maxclients`: limite de jogadores.
- `sv_endpointprivacy`: oculta endpoints nos logs.
- `sv_scriptHookAllowed`: mantenha `0` salvo necessidade comprovada.
- `onesync`: configuração de sincronização.

## Webhooks

```cfg
set kronnos_guard_webhook "https://discord.com/api/webhooks/WEBHOOK_ID/WEBHOOK_TOKEN"
set kronnos_money_webhook "https://discord.com/api/webhooks/WEBHOOK_ID/WEBHOOK_TOKEN"
```

Os webhooks são consumidos somente no server-side.

## Imagens

```cfg
setr kronnos_image_server "http://127.0.0.1/images/vrp_itens"
```

O convar é replicado para o cliente e usado pelos recursos policiais.

## Smartphone

Use `config.example.json` como base. Configure:

- `client.uploadServer`
- `client.uploadServerVideo`
- `client.videoServer`
- `client.db_driver`
- `token`, quando houver integração que realmente exija.

## KronnosGuard

O arquivo `config.lua` controla:

- framework e detecção automática;
- permissões;
- proteção de staff;
- modo de deteção;
- privacidade de IP;
- limites de risco;
- módulos ativos;
- retenção de evidências;
- comandos e entidades protegidas.

## Garagem

O recurso usa tabelas próprias no banco e configurações de garagens públicas/policiais. Revise permissões e coordenadas antes de usar em produção.
