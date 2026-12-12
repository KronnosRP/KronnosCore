# Arquitetura

## Visão geral

O KronnosCore utiliza um servidor FiveM com o framework vRP/VRPEX customizado. Os recursos são organizados por responsabilidade, mas não seguem um único padrão legado: há manifests `fxmanifest.lua`, `__resource.lua` e recursos com scripts compartilhados.

## Núcleo

`server-data/resources/[-KronnosFamework]/[vrp]` contém:

- `vrp`: framework, interfaces, módulos, GUI e exports.
- `Kronnos_core`: administração, jogador e polícia.
- `vrp_hospital`, `vrp_interiores`, `vrp_realista`, `vrp_sounds` e `vrp_notifycall`: extensões do núcleo.
- `vrp_oxmysql`: adaptação de banco para o vRP.

## Módulos da Kronnos Solutions

`server-data/resources/[kronnos_module]` contém:

- `Kronnos_conce`: concessionária.
- `Kronnos_garagem`: persistência e controle de acesso a veículos.
- `Kronnos_tuning`: propriedades e aplicação de tuning.
- `kronnos_config`: export de compatibilidade do cliente.

## Scripts

`server-data/resources/[Kronnos_scripts]` reúne sistemas próprios e de terceiros:

- inventário e lojas;
- empregos;
- HUD e notificações;
- combustível;
- arsenal;
- administração;
- KronnosGuard;
- oxmysql, PolyZone e capturas;
- recursos variados de terceiros.

## Banco de dados

O banco é acessado por `oxmysql` e pelas interfaces do vRP. O schema principal está em `server-data/[- APIs ]/[DataBase]/DATABASE.sql`. Recursos adicionais possuem SQL próprio.

## Interfaces NUI

Os recursos usam HTML, CSS e JavaScript em diretórios `html`, `web-side` ou `nui`. A comunicação ocorre por `RegisterNUICallback`, `SendNUIMessage` e eventos de FiveM.

## Segurança

O KronnosGuard atua no servidor e no cliente. O servidor valida permissões, eventos, entidades, economia, itens e sinais de risco. Configurações sensíveis permanecem no server-side.

## Conteúdo

`[-KronnosMods]` contém mapas, veículos, fardas e assets. Esses recursos devem ser tratados como componentes separados para fins de licença e redistribuição. Por causa do tamanho (~5,5 GB), a pasta é distribuída como partes de 7z nas GitHub Releases e instalada pelos scripts em `scripts/` (`pack-assets.ps1` e `install-assets.ps1`), não pelo histórico Git.
