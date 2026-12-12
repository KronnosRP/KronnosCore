# Auditoria do KronnosCore

## Escopo

Auditoria técnica realizada em `C:\BASE\KronnosCore` em 2026-12-11 e 2026-12-12, com backup integral em `C:\BASE\KronnosCore_backup_20261211_140001` e quarentena em `C:\BASE\KronnosCore_quarantine_20261212`.

## Resumo

- 103 recursos em `server-data/resources`, distribuídos em 5 categorias.
- Aproximadamente 19,4 mil arquivos e 10,9 GiB no diretório completo.
- 426 arquivos Lua, 727 JavaScript, 326 TypeScript, 51 HTML, 61 CSS e 5 SQL.
- Grande volume de assets GTA V (`.ytd`, `.ydr`, `.ydd`, `.yft`, `.ymap`, `.ytyp`, `.ybn`, `.rpf`).
- 5,5 GB concentrados em `server-data/resources/[-KronnosMods]`.
- Cache FiveM, banco runtime e artefatos gerados presentes na instalação original e excluídos do Git.

## Arquitetura identificada

- `build/`: artifact FiveM e recursos de sistema (não versionado).
- `server-data/resources/[-KronnosFamework]/`: framework vRP/VRPEX e núcleo.
- `server-data/resources/[kronnos_module]/`: módulos próprios.
- `server-data/resources/[Kronnos_scripts]/`: scripts próprios e de terceiros.
- `server-data/resources/[-KronnosMods]/`: mapas, veículos, fardas e assets (distribuído via Google Drive).
- `server-data/resources/[smartphone]/`: smartphone NUI.
- `server-data/[- APIs ]/`: APIs auxiliares e schema SQL.
- `scripts/`: instalação dos assets baixados do Google Drive.
- `server-data/cache/`, `server-data/db/`, `server-data/logs/`: runtime local, não publicado.

## Recursos

### [kronnos_module] (4)

- Kronnos_conce
- kronnos_config
- Kronnos_garagem
- Kronnos_tuning

### [Kronnos_scripts] (47)

- 18anim
- bank
- blipsystem
- chat
- craftarmas
- craftmuni
- desmanche_simples
- drogas_entregas
- dynamic
- Kronnos_animacoes
- Kronnos_Arsenal
- kronnos_cameras
- Kronnos_fuel
- kronnos_guard
- Kronnos_hud
- Kronnos_inventory
- Kronnos_jobs
- kronnos_lavagem
- kronnos_loadingscreen
- kronnos_notify
- kronnos_pausemenu
- Kronnos_snippets
- Kronnos_survival
- ks_admin
- ks_drugs
- lafy
- lux-vehcontrol
- mamute_desmanche
- mamute_farms
- mirtin_homes
- nation_barbershop
- nation_creator
- nation_skinshop
- nation_tattoos
- npc
- oxmysql
- PolySafeZone
- PolyZone
- Q_vestiario
- screencapture
- sessionmanager
- stripers
- tabletpolicia
- vrp_doorchime
- vrp_progressbar
- vrp_wardrobe
- vSync

### [-KronnosFamework] (8)

- Kronnos_core
- vrp
- vrp_hospital
- vrp_interiores
- vrp_notifycall
- vrp_oxmysql
- vrp_realista
- vrp_sounds

### [-KronnosMods] (43)

- aguia33
- bennys
- Conce
- corolacros
- FavelaBarragemRDshop
- FavelaCampinhoRDshop
- helipa
- korean
- landerrocam
- mansao
- Maps
- Mc
- Mechanic_icecream
- onibuspm
- PalioPm
- SAMUCBMPack
- tfx-favpaleto
- trailblazer
- up24hrs
- vanilla
- Viaturas7
- vtrs_baep
- vtrs_choque
- vtrs_civil
- vtrs_ft
- vtrs_gcm
- vtrs_tor
- zr_coldre
- zr_fardamenos24
- zr_fardamenosfem
- zr_fardaschoque
- zr_fardasgcm
- zr_mecanica
- zr_prf
- Zr_PRF_vtr
- zr_samu
- zrBAEP
- zrGCM
- zrPCESP
- zrPMESP
- zrPRF
- zrROTA
- zrTOR

### [smartphone] (1)

- smartphone

### Recursos de sistema (3)

- chat
- core
- monitor

## Dependências

Dependências explícitas principais:

- `Kronnos_core`: `vrp`, `oxmysql`.
- `Kronnos_tuning`: `vrp`, `oxmysql`.
- `Kronnos_Arsenal`: `vrp`.
- `kronnos_guard`: `/onesync`, `oxmysql`, `vrp`, `screencapture`.
- `Kronnos_jobs`: `vrp`.
- `tabletpolicia`: `vrp`, `oxmysql`.
- `vrp_oxmysql`: `vrp`, `oxmysql`.
- `corolacros`, `korean`, `tfx-favpaleto`: `/assetpacks`.

## Segurança

### Código malicioso encontrado e removido

- **Backdoor `callbackinjector`** em `[-KronnosMods]/[BATALHOES]/zrTOR/client.lua` e `zrROTA/client.lua`: permitia executar código Lua arbitrário recebido do cliente (`TriggerEvent('callbackinjector', function(cb) pcall(load(cb)) end)`).
- **Script remoto** `@nobodyhere/lsjpasjnxcahc.lua` declarado nos manifests de `zrTOR` e `zrROTA`.
- **47 droppers JavaScript** ofuscados que baixavam e executavam payload do domínio `9ns1.com` via `eval()` no servidor. Estavam espalhados por `[-KronnosFamework]`, `[-KronnosMods]` e `[Kronnos_scripts]`, inclusive em `bank/build/production.js`.
- **Bypass de licença** em `nation_creator` e `nation_barbershop`: os `server.lua` substituem `PerformHttpRequest` para responder `{"message":"Authorized"}` e servem arquivos ofuscados por `osguri` a partir de `localhost/*.json`. São scripts de terceiros crackeados e não podem ser redistribuídos.
- **Backdoor de execução remota no smartphone**: `server.js` registrava um handler HTTP com header `x-auth` fixo e executava `eval()`; havia um gatilho escondido em `ig_createPost` e um `tor_ping` com senha derivada do usuário/ano que também chamava `eval()`. Os três caminhos foram removidos.

Providências:

- linhas maliciosas removidas dos dois `client.lua`;
- manifests de `zrTOR` e `zrROTA` reescritos;
- os 47 arquivos foram substituídos por um stub inofensivo para não quebrar os manifests que os referenciam;
- `nation_creator` e `nation_barbershop` foram mantidos apenas na instalação local e incluídos no `.gitignore`, pois são scripts crackeados;
- backdoor do smartphone removido; original em `...\backdoors\smartphone\server.js`;
- todos os originais foram copiados para `C:\BASE\KronnosCore_quarantine_20261212\backdoors\` e `...\droppers\`, com instruções de não restauração.

### Credenciais

- Chave Cfx.re real em `server-data/server.cfg` (arquivo ignorado).
- Webhooks Discord reais em `server.cfg` e `smartphone/config.json` (arquivos ignorados).
- Webhook de dinheiro hardcoded em módulos administrativos.
- Endereço público do servidor de imagens hardcoded.
- `ClientId` do Spotify hardcoded em `lafyapi/config.json` (sanitizado para placeholder).

Correções aplicadas:

- arquivos reais incluídos no `.gitignore`;
- `server.cfg.example` e `smartphone/config.example.json` criados com placeholders;
- webhooks e endereço de imagens externalizados para convars;
- proteção contra envio de webhook vazio;
- `ClientId` do Spotify substituído por `SEU_SPOTIFY_CLIENT_ID`.

> As credenciais que já circularam em arquivos locais devem ser rotacionadas pelo responsável antes da publicação.

### Outros riscos

- `os.execute` em `smartphone/client.lua` foi revisado: uso legítimo de abertura de URLs, sem execução remota.
- Dois arquivos Lua usam ofuscação Luraph (`nation_tattoos/server.lua` e `lafy/client.lua`); não foi identificado dropper, mas o código não é auditável e deve ser tratado como risco residual.
- Funções globais de requisição HTTP (`PerformHttpRequest`) são interceptadas por wrapper defensivo em `Kronnos_core`.

## Manifests

### Corrigidos

- `kronnos_config`: reduzido a um stub mínimo, sem arquivos inexistentes.
- `Kronnos_inventory`: removida referência obsoleta a `@kronnos_config/config.lua`.
- `zrTOR` / `zrROTA`: removidos `interiorproxies.meta`, referências `creative*` e o script malicioso; mantidos os ytyps e `components/v2_settings.js` existentes.
- `helipa`: convertido para recurso somente de mapa.
- `Mechanic_icecream`: convertido para recurso somente de mapa, apontando para `stream/[ytyp]/gmap_mecanicnew.ytyp`.
- `bank`: include trocado de `mysql-async` para `oxmysql`.
- `smartphone`: removida referência ao `Monitor.net.dll` inexistente.
- `server.cfg`: `ensure core` (recurso inexistente) trocado por `ensure [smartphone]`.

### Warnings restantes

- `dynamic`: globs `server-side/*` sem arquivos correspondentes.
- `nation_skinshop`: `MySQL.Async` sem include explícito da lib.
- `kronnos_guard`, `lafy`, `nation_skinshop`: uso de Proxy/Tunnel sem os utilitários vRP declarados.
- `Kronnos_survival` (`images/*`), `bennys` (`audio/*`) e outros globs de assets que só podem ser validados em runtime.

Esses itens não impedem a publicação, mas devem ser testados em servidor real.

## Licenças

- Código próprio da Kronnos Solutions: MIT.
- `oxmysql`: LGPL-3.0.
- `PolyZone`: MIT.
- `screencapture`: AGPL-3.0.
- O framework vRP e vários scripts/assets não possuem licença identificável.
- A licença MIT do repositório cobre somente o código próprio e não substitui licenças de terceiros.

## Estado da auditoria

- Auditoria estrutural concluída.
- Backup e quarentena concluídos.
- Código malicioso removido/neutralizado.
- Credenciais externalizadas e exemplos seguros criados.
- Manifests quebrados corrigidos.
- Documentação criada e reconciliada com o estado real.
- Validação estática concluída (`kronnos_audit.py`: 0 FAIL).
- Teste em servidor FiveM real ainda pendente.
- Revisão jurídica das licenças de terceiros ainda pendente.
