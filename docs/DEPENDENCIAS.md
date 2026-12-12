# Dependências

## Dependências principais

| Componente | Versão conhecida | Uso | Licença identificada |
|---|---:|---|---|
| FiveM / Cfx.re | build 2802 indicado | servidor | consultar termos Cfx.re |
| vRP/VRPEX | versão não declarada | framework principal | não identificada |
| oxmysql | 2.5.4 | banco de dados | LGPL-3.0 |
| PolyZone | 2.6.0 | zonas | MIT |
| screencapture | 0.13.0-beta.5 | captura de tela/vídeo | AGPL-3.0 |
| pma-voice | versão não identificada | voz | não incluída no repositório |
| MySQL/MariaDB | MariaDB 10.4.32 referenciada | persistência | consultar distribuição usada |

## Dependências declaradas por manifests

- `Kronnos_core`: `vrp`, `oxmysql`.
- `Kronnos_tuning`: `vrp`, `oxmysql`.
- `Kronnos_Arsenal`: `vrp`.
- `kronnos_guard`: `/onesync`, `oxmysql`, `vrp`, `screencapture`.
- `Kronnos_jobs`: `vrp`.
- `tabletpolicia`: `vrp`, `oxmysql`.
- `vrp_oxmysql`: `vrp`, `oxmysql`.
- `corolacros`, `korean`, `tfx-favpaleto`: `/assetpacks`.

## APIs auxiliares

- `server-data/[- APIs ]/[Spotify]/lafyapi`: Node.js, Express, Axios, MySQL2, Socket.IO; licença ISC no pacote principal.
- `Kronnos_inventory/KronnosBot`: Node.js, Discord.js, Prisma, Zod, TypeScript; pacote marcado como privado.

## Dependências não verificadas

Vários recursos não possuem versão ou licença declarada. Não presumir redistribuição permissiva. Consulte `docs/CREDITOS.md` e os arquivos de cada componente.
