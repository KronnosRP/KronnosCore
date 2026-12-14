<div align="center">

# KronnosCore

**Base FiveM vRP/VRPEX em português brasileiro**

![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-blue.svg)
[![FiveM](https://img.shields.io/badge/FiveM-build%202802-orange.svg)](https://fivem.net)
[![Banco](https://img.shields.io/badge/banco-MySQL%20%2F%20MariaDB-4479A1.svg)](https://mariadb.org)
![Versão](https://img.shields.io/badge/vers%C3%A3o-v1.0.0-green.svg)
[![Pacote completo](https://img.shields.io/badge/download-pacote%20completo%20%2B%20mods-2ea44f?logo=googledrive&logoColor=white)](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing)

[Visão geral](#visão-geral) • [Funcionalidades](#funcionalidades) • [Instalação](#instalação) • [Configuração](#configuração)

</div>

---

## Visão geral

O **KronnosCore** é uma base de servidor FiveM mantida pela **Kronnos Solutions**, construída sobre um framework **vRP/VRPEX** customizado e persistência em **MySQL/MariaDB via oxmysql**. O projeto reúne administração, inventário, economia, empregos, polícia, garagem, tuning, HUD, smartphone NUI e uma camada de proteção de servidor.

O código é publicado para uso em servidor próprio, estudo técnico e adaptação. Configurações privadas, banco de dados de produção e assets de grande porte não fazem parte do histórico Git.

| Indicador | Valor |
|---|---:|
| Recursos versionados | 60 |
| Recursos no pacote de assets | 43 |
| Recursos com NUI | 42 |
| Tabelas no schema SQL | 26 |
| Pacote completo (código + mods) | ~5,5 GB (RAR no Google Drive) |
| Versão | v1.0.0 |

> A presença de um recurso no repositório não significa que ele foi validado em servidor real.

## Funcionalidades

**Framework e persistência**
- vRP/VRPEX customizado com Proxy/Tunnel, grupos, permissões e itens.
- Driver `vrp_oxmysql` com pool de conexões e transações.
- Identidades, multas, prisão, casas, lojas, baús e logs de auditoria.
- Schema SQL único em `server-data/[- APIs ]/[DataBase]/DATABASE.sql`.

**Administração e staff**
- `ks_admin` com comandos, punições e gestão de jogadores.
- `tabletpolicia` com boletins, ocorrências, multas e consultas.
- `kronnos_cameras`, `vrp_priority` e logs centralizados.
- Painel e webhooks do KronnosGuard para eventos sensíveis.

**Inventário e economia**
- `Kronnos_inventory` com peso, hotbar, baús, lojas e integração com o banco.
- Itens, armas, munição, crafting e desmanche.
- Lavagem de dinheiro, entregas ilegais e farms configuráveis.
- Banco, transferências, extratos e controle de transações.

**Veículos**
- `Kronnos_garagem` com persistência, permissões e reconciliação.
- `Kronnos_tuning` para modificações e desempenho.
- `Kronnos_fuel` e `lux-vehcontrol` para combustível e controle veicular.
- Viaturas, fardas, mapas e favelas no pacote de assets.

**Interface**
- HUD, notificações, progress bar, loading screen e menu de pausa.
- Smartphone NUI com aplicativos, chamadas e integrações.
- Vestiário, animações e arsenal.
- Temas e layouts em HTML/CSS/JS servidos por NUI.

**Segurança**
- `KronnosGuard` com proteção de eventos, entidades, armas e economia.
- Validação server-side de callbacks e permissões.
- Webhooks e endpoints externalizados para convars.
- Backdoors, droppers e bypass de licença removidos antes da publicação.

## Conteúdo do repositório

| Pasta | Recursos | Conteúdo |
|---|---:|---|
| `[-KronnosFamework]` | 8 | vRP, `vrp_oxmysql`, hospital, interiores, sons, notificações e core |
| `[kronnos_module]` | 4 | `Kronnos_conce`, `Kronnos_garagem`, `Kronnos_tuning`, `kronnos_config` |
| `[Kronnos_scripts]` | 45 | inventário, HUD, empregos, guard, admin, polícia, ilegal, utilitários |
| `[smartphone]` | 1 | smartphone NUI completo |
| `[-KronnosMods]` | 43 | mapas, viaturas, fardas, favelas e interiores (RAR completo ou ZIP de assets no Drive) |

## Requisitos

| Item | Detalhe |
|---|---|
| Servidor | Artifact FiveM atualizado, build de GTA V **2802** (definido no exemplo) |
| Banco | MySQL 5.7+ ou MariaDB 10.4+ |
| Chave | `sv_licenseKey` própria, obtida no Cfx.re |
| Sistema | Windows Server ou Linux com artifacts correspondentes |
| Disco | ~8 GB para uso; ~12 GB livres durante a extração do pacote completo |
| Node.js | 18+ apenas para APIs auxiliares (`lafyapi`, `KronnosBot`) |
| 7-Zip | Necessário para `.7z` e `.rar`; recomendado para `.zip` |

## Instalação

Escolha uma das opções. O resultado final é o mesmo; muda o que já vem pronto no download.

### Opção 1 — pacote completo (código + mods)

Indicado para quem quer subir a base rapidamente, sem clonar o repositório e sem instalar os assets em separado.

[![Baixar pacote completo](https://img.shields.io/badge/Google%20Drive-KronnosCore.rar%20(~5,5%20GB)-2ea44f?logo=googledrive&logoColor=white)](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing)

O `KronnosCore.rar` já contém `server-data`, todos os recursos versionados e a pasta `[-KronnosMods]` completa.

1. Baixe e extraia o arquivo (7-Zip ou WinRAR).
2. Copie a pasta extraída para o diretório do servidor.
3. Crie as configurações locais (passo 3 abaixo). O pacote pode incluir um `server.cfg` da máquina de origem: **substitua a chave Cfx.re, a conexão MySQL e os webhooks por valores seus**.
4. Importe o banco e inicie o artifact.

> O pacote completo é um snapshot. O repositório Git é a fonte oficial do código; correções chegam primeiro nele.

### Opção 2 — clonar o repositório e instalar os assets

Indicado para acompanhar atualizações via Git.

```powershell
git clone https://github.com/KronnosRP/KronnosCore.git
cd KronnosCore
```

O código do repositório tem ~105 MB. A pasta `[-KronnosMods]` (~5,5 GB) não é versionada e precisa ser extraída à parte (veja [Assets grandes](#assets-grandes)). Também é possível baixar o ZIP do repositório pelo GitHub e extrair.

### 3. Crie as configurações locais

```powershell
Copy-Item server-data\server.cfg.example server-data\server.cfg
Copy-Item "server-data\resources\[smartphone]\smartphone\config.example.json" "server-data\resources\[smartphone]\smartphone\config.json"
```

Os arquivos reais não devem ser versionados: eles contêm chave Cfx.re, conexão MySQL e webhooks.

### 4. Importe o banco

```powershell
mysql -u USUARIO -p NOME_DO_BANCO < "server-data\[- APIs ]\[DataBase]\DATABASE.sql"
```

### 5. Configure e inicie

Edite `server-data\server.cfg` com a chave Cfx.re, a conexão MySQL, os webhooks e os identificadores administrativos. Depois inicie o artifact FiveM apontando para o diretório `server-data`.

## Assets grandes

| Pacote | Conteúdo | Tamanho |
|---|---|---:|
| `KronnosCore.rar` | código + `server-data` + `[-KronnosMods]` | ~5,5 GB |
| `KronnosMods.zip` | apenas `[-KronnosMods]` | ~5,3 GB |

O pacote completo fica no Google Drive: [KronnosCore.rar](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing). O ZIP só com os assets é uma extração desse pacote, distribuída sob demanda no Discord. Hash de referência do ZIP validado localmente:

```text
ca6d20a13c21381b72f722714b30eab8f562652c89d9fa907095d1dbeeedfb95  KronnosMods.zip
```

Instalação manual dos assets:

1. Baixe o `KronnosCore.rar` (ou o `KronnosMods.zip`) e extraia com 7-Zip ou WinRAR.
2. Copie a pasta `[-KronnosMods]` para `server-data\resources`.
3. Confirme que `[-KronnosMods]` está listado no `server.cfg`.

Conferência de integridade (opcional):

```powershell
Get-FileHash C:\Downloads\KronnosMods.zip -Algorithm SHA256
```

> A extração precisa de ~12 GB livres. Nunca versione o RAR, o ZIP ou a pasta `[-KronnosMods]` no Git.

## Configuração

As configurações ficam em `server-data/server.cfg` (privado) e nos arquivos `config.lua` de cada recurso.

| Convar | Uso |
|---|---|
| `sv_licenseKey` | chave Cfx.re do servidor |
| `mysql_connection_string` | conexão MySQL/MariaDB |
| `sv_maxclients` | limite de jogadores |
| `sv_endpointprivacy` | oculta endpoints nos logs |
| `sv_scriptHookAllowed` | mantenha `0` |
| `onesync` | sincronização de entidades |
| `kronnos_guard_webhook` | auditoria do KronnosGuard |
| `kronnos_money_webhook` | movimentações de dinheiro |
| `kronnos_image_server` | servidor de imagens de itens |

Banco de dados:

```cfg
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/DATABASE"
set mysql_slow_query_warning 200
set mysql_debug false
set mysql_transaction_isolation_level 2
```

Smartphone (`config.json`):

- `client.uploadServer` e `client.uploadServerVideo`: upload de mídia.
- `client.videoServer`: chamadas de vídeo.
- `client.db_driver`: driver do banco.
- `token`: apenas se a integração exigir.

KronnosGuard (`kronnos_guard/config.lua`) controla permissões de staff, módulos ativos, limites de risco e retenção de evidências.

## Banco de dados

O schema tem 26 tabelas, agrupadas por área:

| Área | Tabelas |
|---|---|
| vRP core | `vrp_users`, `vrp_user_ids`, `vrp_user_data`, `vrp_user_identities`, `vrp_user_moneys`, `vrp_srv_data`, `vrp_logs` |
| Veículos e casas | `vrp_user_vehicles`, `vrp_user_homes`, `vrp_homes_permissions`, `mirtin_homes`, `mirtin_users_homes` |
| Polícia | `police_bulletins`, `police_fines`, `police_logs`, `tablet_ocorrencias`, `vrp_prison`, `vrp_cameras`, `vrp_priority` |
| Economia | `bank`, `bank_transfer`, `vrp_shops`, `vrp_multas`, `vrp_user_fines` |
| Conteúdo | `bjornstriper`, `cc_boletim` |

### Instalação e wipe

O arquivo `DATABASE.sql` cria o banco `kronnoscore` e as tabelas ausentes. Em uma instalação nova ou após o wipe, o primeiro cadastro recebe o **ID 1**. O vRP atribui o grupo `dono` ao ID 1 no primeiro spawn. Faça o primeiro acesso com a conta do responsável antes de liberar o servidor ao público. Reimportar o schema preserva os registros e os contadores das tabelas existentes.

**O arquivo `WIPE.sql` apaga os dados da base.** Use-o apenas para reiniciar a cidade em MariaDB 10.4 ou superior. Ele limpa as 26 tabelas principais e, se existirem, os dados de garagem e do Kronnos Guard, incluindo banimentos e configurações. O recurso de garagem recria as garagens padrão na inicialização. Tabelas de outros recursos ficam de fora.

1. Pare o FXServer, faça um backup completo e teste a restauração em outro banco.
2. No HeidiSQL, selecione `kronnoscore` e execute somente `server-data/[- APIs ]/[DataBase]/WIPE.sql`. Nunca adicione esse arquivo à inicialização.
3. Confira o resultado esperado de 0 jogadores e próximo ID 1 antes de iniciar o FXServer. Os demais contadores voltam a 1.

As exclusões são transacionais. A redefinição dos contadores ocorre depois do commit. Se essa etapa falhar, mantenha o servidor parado e verifique os contadores antes de liberar conexões.

## Estrutura do repositório

```text
KronnosCore/
├── server-data/
│   ├── resources/
│   │   ├── [-KronnosFamework]/   # vRP, oxmysql e integrações do núcleo
│   │   ├── [kronnos_module]/     # conce, garagem, tuning e config
│   │   ├── [Kronnos_scripts]/    # scripts próprios e de terceiros
│   │   ├── [smartphone]/         # smartphone NUI
│   │   └── [-KronnosMods]/       # assets (não versionado; pacote no Drive)
│   ├── [- APIs ]/                # DataBase, Spotify e chamada de vídeo
│   ├── server.cfg.example        # modelo público de configuração
│   └── start.bat
└── README.md
```

## Segurança

Antes da publicação, a base passou por auditoria estática e revisão manual:

- backdoor `callbackinjector` removido de `zrTOR` e `zrROTA`;
- 47 droppers JavaScript neutralizados (payload de `9ns1.com`);
- três caminhos de execução remota removidos do `smartphone/server.js`;
- scripts com bypass de licença excluídos do repositório;
- manifests quebrados corrigidos;
- chave Cfx.re, webhooks e IPs mantidos fora do Git.

Os arquivos originais maliciosos ficam em quarentena fora do repositório. Não restaure esses arquivos em produção.

Encontrou uma vulnerabilidade? Reporte em privado para a staff no [Discord](https://discord.gg/TfpvMZat87) e evite abrir issue pública para falhas exploráveis.

## Desenvolvimento

Para adicionar um recurso:

1. Coloque a pasta em `server-data/resources`.
2. Mantenha `fxmanifest.lua` com `fx_version`, `game` e dependências reais.
3. Declare apenas arquivos que existem (`client_scripts`, `server_scripts`, `files`, `ui_page`).
4. Registre o recurso no `server.cfg` na ordem correta.
5. Valide sintaxe, caminhos, exports e eventos antes de subir.

> Este repositório não mantém `.gitignore`. Nunca use `git add .`: adicione apenas as pastas de recursos desejadas. `server.cfg`, `smartphone/config.json` e `[-KronnosMods]` não devem ser versionados.

Convenções da base:

- scripts próprios usam os prefixos `Kronnos_`, `kronnos_` e `ks_`;
- NUI usa `ui_page` + `SendNUIMessage` + `RegisterNUICallback`;
- acesso ao banco é server-side via `oxmysql`;
- permissões são verificadas no servidor, nunca apenas na interface.

## Solução de problemas

| Sintoma | Verifique |
|---|---|
| Recurso não inicia | manifest, dependências e arquivos declarados |
| Erro de banco | string MySQL, schema importado e permissões do usuário |
| NUI em branco | `ui_page`, caminhos de `files` e console do cliente |
| Webhook não envia | convar configurada e URL válida |
| Asset não aparece | pasta `stream`, manifest e `[-KronnosMods]` instalado |
| Smartphone sem funções | `config.json` criado a partir do exemplo |
| Permissão negada | grupo e permissões no vRP |

## Documentação

Toda a documentação do projeto está neste README: visão geral, funcionalidades, instalação, configuração, banco de dados, estrutura e solução de problemas.

## Licença

O código próprio da Kronnos Solutions é disponibilizado sob a licença **MIT** (texto em <https://opensource.org/license/mit>). Componentes de terceiros continuam sujeitos às suas licenças originais (LGPL-3.0, AGPL-3.0, MIT ou não identificadas). Consulte os arquivos de licença de cada componente antes de redistribuir.

## Créditos

- **Kronnos Solutions** — framework, módulos, scripts próprios e documentação.
- **overextended** — oxmysql (LGPL-3.0).
- **Michael Afrin** — PolyZone (MIT).
- Autores de mapas, veículos, fardas e demais recursos de terceiros, conforme os arquivos de cada recurso.

## Comunidade

- Discord: <https://discord.gg/TfpvMZat87>
- Empresa: Kronnos Solutions
- Desenvolvedor: Kronnos

---

<div align="center">

Feito com dedicação pela **Kronnos Solutions**.

</div>
