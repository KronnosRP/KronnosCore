<div align="center">

<img src="assets/branding/logo-tile.png" alt="Kronnos Solutions" width="132" />

# KronnosCore

**Base FiveM vRP/VRPEX em português brasileiro**

[![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-blue.svg)](LICENSE)
[![FiveM](https://img.shields.io/badge/FiveM-build%202802-orange.svg)](https://fivem.net)
[![Banco](https://img.shields.io/badge/banco-MySQL%20%2F%20MariaDB-4479A1.svg)](https://mariadb.org)
[![Versão](https://img.shields.io/badge/vers%C3%A3o-v1.0.0-green.svg)](CHANGELOG.md)
[![Pacote completo](https://img.shields.io/badge/download-pacote%20completo%20%2B%20mods-2ea44f?logo=googledrive&logoColor=white)](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing)

[Visão geral](#visão-geral) • [Funcionalidades](#funcionalidades) • [Instalação](#instalação) • [Configuração](#configuração) • [Documentação](#documentação)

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

> A presença de um recurso no repositório não significa que ele foi validado em servidor real. O estado de cada módulo está em [docs/AUDITORIA.md](docs/AUDITORIA.md).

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
git clone https://github.com/MamuteRP/KronnosCore.git
cd KronnosCore
```

O código do repositório tem ~105 MB. A pasta `[-KronnosMods]` (~5,5 GB) não é versionada e precisa ser instalada à parte, com o instalador descrito em [Assets grandes](#assets-grandes). Também é possível baixar o ZIP do repositório pelo GitHub e extrair.

### 3. Crie as configurações locais

```powershell
Copy-Item server-data\server.cfg.example server-data\server.cfg
Copy-Item "server-data\resources\[smartphone]\smartphone\config.example.json" "server-data\resources\[smartphone]\smartphone\config.json"
```

Os arquivos reais são ignorados pelo Git.

### 4. Importe o banco

```powershell
mysql -u USUARIO -p NOME_DO_BANCO < "server-data\[- APIs ]\[DataBase]\DATABASE.sql"
```

### 5. Configure e inicie

Edite `server-data\server.cfg` com a chave Cfx.re, a conexão MySQL, os webhooks e os identificadores administrativos. Depois inicie o artifact FiveM apontando para o diretório `server-data`.

Passo a passo detalhado: [docs/INSTALACAO.md](docs/INSTALACAO.md).

## Assets grandes

| Pacote | Conteúdo | Tamanho |
|---|---|---:|
| `KronnosCore.rar` | código + `server-data` + `[-KronnosMods]` | ~5,5 GB |
| `KronnosMods.zip` | apenas `[-KronnosMods]` | ~5,3 GB |

O pacote completo fica no Google Drive: [KronnosCore.rar](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing). O ZIP só com os assets é uma extração desse pacote, gerada com `scripts/build-package.ps1` e distribuída sob demanda no Discord. Hash de referência do ZIP validado localmente:

```text
ca6d20a13c21381b72f722714b30eab8f562652c89d9fa907095d1dbeeedfb95  KronnosMods.zip
```

O instalador aceita o RAR completo e extrai apenas a pasta `[-KronnosMods]`:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosCore.rar
```

Ou baixa direto do Google Drive (o link de compartilhamento é convertido em download):

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 `
  -Url "https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing"
```

Conferência de integridade (opcional), quando o hash for divulgado:

```powershell
Get-FileHash C:\Downloads\KronnosMods.zip -Algorithm SHA256
```

O script extrai em `server-data\resources\[-KronnosMods]`, aceita `.zip`, `.7z` e `.rar` e localiza a pasta mesmo quando o pacote vem aninhado (`KronnosCore\server-data\resources\[-KronnosMods]`).

> O pacote tem cerca de 5,5 GB: reserve ~12 GB livres durante a extração. Nunca versione o RAR ou o ZIP no Git.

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

KronnosGuard (`kronnos_guard/config.lua`) controla permissões de staff, módulos ativos, limites de risco e retenção de evidências. Detalhes em [docs/CONFIGURACAO.md](docs/CONFIGURACAO.md).

## Banco de dados

O schema tem 26 tabelas, agrupadas por área:

| Área | Tabelas |
|---|---|
| vRP core | `vrp_users`, `vrp_user_ids`, `vrp_user_data`, `vrp_user_identities`, `vrp_user_moneys`, `vrp_srv_data`, `vrp_logs` |
| Veículos e casas | `vrp_user_vehicles`, `vrp_user_homes`, `vrp_homes_permissions`, `mirtin_homes`, `mirtin_users_homes` |
| Polícia | `police_bulletins`, `police_fines`, `police_logs`, `tablet_ocorrencias`, `vrp_prison`, `vrp_cameras`, `vrp_priority` |
| Economia | `bank`, `bank_transfer`, `vrp_shops`, `vrp_multas`, `vrp_user_fines` |
| Conteúdo | `bjornstriper`, `cc_boletim` |

Importe com `mysql -u USUARIO -p BANCO < "server-data\[- APIs ]\[DataBase]\DATABASE.sql"` e faça backup antes de qualquer alteração de schema.

## Estrutura do repositório

```text
KronnosCore/
├── server-data/
│   ├── resources/
│   │   ├── [-KronnosFamework]/   # vRP, oxmysql e integrações do núcleo
│   │   ├── [kronnos_module]/     # conce, garagem, tuning e config
│   │   ├── [Kronnos_scripts]/    # scripts próprios e de terceiros
│   │   ├── [smartphone]/         # smartphone NUI
│   │   └── [-KronnosMods]/       # assets (não versionado; ZIP no Drive)
│   ├── [- APIs ]/                # DataBase, Spotify e chamada de vídeo
│   ├── server.cfg.example        # modelo público de configuração
│   └── start.bat
├── docs/                         # auditoria, instalação, arquitetura e créditos
├── scripts/                      # instalador dos assets e empacotador do release
├── SECURITY.md                   # política de segurança
├── CHANGELOG.md
├── LICENSE
└── README.md
```

## Scripts

### `scripts/install-assets.ps1`

Instala os assets a partir do pacote baixado do Google Drive (RAR completo, ZIP de assets ou 7z).

| Parâmetro | Descrição |
|---|---|
| `-Archive <arquivo>` | caminho do `.zip`, `.7z` ou `.rar` baixado |
| `-Url <link>` | baixa o pacote direto de um link (aceita link de compartilhamento do Drive) |
| `-Sha256 <hash>` | confere a integridade antes de extrair |
| `-Destination <pasta>` | destino (padrão: `server-data\resources`) |
| `-Force` | substitui uma instalação existente |
| `-KeepDownload` | mantém o arquivo baixado por `-Url` |

Exemplos:

```powershell
# arquivo local ou pacote completo
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosCore.rar

# link direto + hash
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Url "https://..." -Sha256 0123abcd...

# reinstalar
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosMods.zip -Force
```

### `scripts/build-package.ps1`

Gera o pacote completo para publicação no Google Drive, sem `server.cfg`, `smartphone/config.json`, `build/`, cache, logs, `node_modules` e `.git`. O script recusa o resultado se encontrar credenciais no arquivo final.

```powershell
# ZIP completo (código + mods)
powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -Output C:\BASE\KronnosCore.rar

# somente os assets, sem o código
powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -AssetsOnly -Output C:\BASE\KronnosMods.zip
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

Encontrou uma vulnerabilidade? Siga a [política de segurança](SECURITY.md) e evite abrir issue pública para falhas exploráveis.

## Desenvolvimento

Para adicionar um recurso:

1. Coloque a pasta em `server-data/resources`.
2. Mantenha `fxmanifest.lua` com `fx_version`, `game` e dependências reais.
3. Declare apenas arquivos que existem (`client_scripts`, `server_scripts`, `files`, `ui_page`).
4. Registre o recurso no `server.cfg` na ordem correta.
5. Valide sintaxe, caminhos, exports e eventos antes de subir.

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

| Documento | Conteúdo |
|---|---|
| [docs/INSTALACAO.md](docs/INSTALACAO.md) | instalação passo a passo |
| [docs/CONFIGURACAO.md](docs/CONFIGURACAO.md) | convars, banco, webhooks e módulos |
| [docs/ARQUITETURA.md](docs/ARQUITETURA.md) | organização dos recursos e fluxo de dados |
| [docs/DEPENDENCIAS.md](docs/DEPENDENCIAS.md) | dependências e versões |
| [docs/CREDITOS.md](docs/CREDITOS.md) | autores e licenças de terceiros |
| [docs/AUDITORIA.md](docs/AUDITORIA.md) | achados e correções de segurança |
| [docs/RELATORIO_FINAL.md](docs/RELATORIO_FINAL.md) | métricas e pendências |
| [docs/GUIA_PUBLICACAO.md](docs/GUIA_PUBLICACAO.md) | publicação do repositório e dos assets |
| [SECURITY.md](SECURITY.md) | política de segurança |
| [CHANGELOG.md](CHANGELOG.md) | histórico de mudanças |

## Licença

O código próprio da Kronnos Solutions é disponibilizado sob a licença **MIT**. Componentes de terceiros continuam sujeitos às suas licenças originais (LGPL-3.0, AGPL-3.0, MIT ou não identificadas). Consulte [LICENSE](LICENSE) e [docs/CREDITOS.md](docs/CREDITOS.md) antes de redistribuir.

## Créditos

- **Kronnos Solutions** — framework, módulos, scripts próprios e documentação.
- **overextended** — oxmysql (LGPL-3.0).
- **Michael Afrin** — PolyZone (MIT).
- Autores de mapas, veículos, fardas e demais recursos de terceiros, conforme [docs/CREDITOS.md](docs/CREDITOS.md).

## Comunidade

- Discord: <https://discord.gg/rDCXcctEjV>
- Empresa: Kronnos Solutions
- Desenvolvedor: Kronnos

---

<div align="center">

Feito com dedicação pela **Kronnos Solutions**.

</div>
