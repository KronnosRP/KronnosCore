<div align="center">

# KronnosCore

**Base FiveM vRP/VRPEX em português brasileiro**

![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-blue.svg)
[![FiveM](https://img.shields.io/badge/FiveM-build%202802-orange.svg)](https://fivem.net)
[![Banco](https://img.shields.io/badge/banco-MySQL%20%2F%20MariaDB-4479A1.svg)](https://mariadb.org)
![Versão](https://img.shields.io/badge/vers%C3%A3o-v1.0.0-green.svg)
[![Pacote completo](https://img.shields.io/badge/download-pacote%20completo%20%2B%20mods-2ea44f?logo=googledrive&logoColor=white)](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing)
[![Baixar somente htdocs para XAMPP](https://img.shields.io/badge/download-htdocs%20%7C%20ZIP%20796%20MiB-0969da?logo=github&logoColor=white)](https://github.com/KronnosRP/KronnosCore/releases/download/htdocs-62e52d4/KronnosCore-htdocs.zip)

[Visão geral](#visão-geral) • [Funcionalidades](#funcionalidades) • [Instalação](#instalação) • [htdocs e XAMPP](#htdocs-e-xampp) • [Configuração](#configuração)

</div>

---

## Visão geral

O **KronnosCore** é uma base de servidor FiveM mantida pela **Kronnos Solutions**, construída sobre um framework **vRP/VRPEX** customizado e persistência em **MySQL/MariaDB via oxmysql**. O projeto reúne administração, inventário, economia, empregos, polícia, garagem, tuning, HUD, smartphone NUI e uma camada de proteção de servidor.

O código é publicado para uso em servidor próprio, estudo técnico e adaptação. A pasta [`htdocs/`](htdocs/) reúne os arquivos web da base. Configurações privadas, banco de produção e o pacote de mods ficam fora do Git.

| Indicador | Valor |
|---|---:|
| Recursos versionados | 60 |
| Recursos no pacote de assets | 43 |
| Recursos com NUI | 42 |
| Tabelas no schema SQL | 33 |
| Pacote completo (código + mods) | ~5,5 GB (RAR no Google Drive) |
| Versão | v1.0.0 |

> A presença de um recurso no repositório não significa que ele foi validado em servidor real.

## Funcionalidades

**Framework e persistência**
- vRP/VRPEX customizado com Proxy/Tunnel, grupos, permissões e itens.
- Driver `vrp_oxmysql` com pool de conexões e transações.
- Identidades, multas, prisão, casas, lojas, baús e logs de auditoria.
- Banco inicial em [KRONNOSCORE.sql](server-data/%5B-%20APIs%20%5D/%5BDataBase%5D/KRONNOSCORE.sql), com as tabelas de garagem e do Kronnos Guard.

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
| [`htdocs/`](htdocs/) | — | imagens de itens e veículos, interfaces, áudio, vídeo e arquivos web do XAMPP |
| `[-KronnosMods]` | 43 | mapas, viaturas, fardas, favelas e interiores (RAR completo ou ZIP de assets no Drive) |

## Requisitos

| Item | Detalhe |
|---|---|
| Servidor | Artifact FiveM atualizado, build de GTA V **2802** (definido no exemplo) |
| Banco | MariaDB com suporte a `utf8mb4_uca1400_ai_ci`. Importação testada no MariaDB 10.11.19. |
| Chave | `sv_licenseKey` própria, obtida no Cfx.re |
| Sistema | Windows Server ou Linux com artifacts correspondentes |
| Disco | ~8 GB para uso; ~12 GB livres durante a extração do pacote completo |
| Node.js | 18+ apenas para APIs auxiliares (`lafyapi`, `KronnosBot`) |
| Servidor web | Apache do XAMPP ou outro servidor HTTP para os arquivos estáticos. Os endpoints PHP exigem PHP. |
| Git LFS | Para baixar o vídeo original de `htdocs/loadscreen/` ao clonar o projeto |
| 7-Zip | Necessário para `.7z` e `.rar`; recomendado para `.zip` |

## Instalação

Escolha uma das opções e siga a seção [htdocs e XAMPP](#htdocs-e-xampp) para instalar os arquivos web.

### Opção 1 — pacote completo (código + mods)

Indicado para quem quer subir a base rapidamente, sem clonar o repositório e sem instalar os assets em separado.

[![Baixar pacote completo](https://img.shields.io/badge/Google%20Drive-KronnosCore.rar%20(~5,5%20GB)-2ea44f?logo=googledrive&logoColor=white)](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing)
[![Baixar somente htdocs para XAMPP](https://img.shields.io/badge/download-htdocs%20%7C%20ZIP%20796%20MiB-0969da?logo=github&logoColor=white)](https://github.com/KronnosRP/KronnosCore/releases/download/htdocs-62e52d4/KronnosCore-htdocs.zip)

O `KronnosCore.rar` já contém `server-data`, todos os recursos versionados e a pasta `[-KronnosMods]` completa.

1. Baixe e extraia o arquivo (7-Zip ou WinRAR).
2. Copie a pasta extraída para o diretório do servidor.
   Se o pacote não trouxer `htdocs`, use o botão azul acima e siga a [instalação no Windows](#instalar-no-windows).
3. Crie as configurações locais (passo 3 abaixo). O pacote pode incluir um `server.cfg` da máquina de origem: **substitua a chave Cfx.re, a conexão MySQL e os webhooks por valores seus**.
4. Importe o banco e inicie o artifact.

> O pacote completo é um snapshot. O repositório Git é a fonte oficial do código; correções chegam primeiro nele.

### Opção 2 — clonar o repositório e instalar os assets

Indicado para acompanhar atualizações via Git.

```powershell
git lfs install
git clone https://github.com/KronnosRP/KronnosCore.git
cd KronnosCore
git lfs pull
```

A pasta `htdocs` ocupa cerca de **820 MiB** com o vídeo original. A pasta `[-KronnosMods]` (~5,5 GB) precisa ser extraída à parte. Veja [Assets grandes](#assets-grandes).

### 3. Crie as configurações locais

```powershell
Copy-Item server-data\server.cfg.example server-data\server.cfg
Copy-Item -LiteralPath "server-data\resources\[smartphone]\smartphone\config.example.json" -Destination "server-data\resources\[smartphone]\smartphone\config.json"
```

Os arquivos reais não devem ser versionados: eles contêm chave Cfx.re, conexão MySQL e webhooks.

### 4. Importe o banco

No HeidiSQL, conecte-se ao MariaDB, abra **Arquivo → Carregar arquivo SQL** e selecione [KRONNOSCORE.sql](server-data/%5B-%20APIs%20%5D/%5BDataBase%5D/KRONNOSCORE.sql). Execute o arquivo inteiro e atualize a lista de bancos. Em uma instalação nova, o banco `kronnoscore` deve aparecer com **33 tabelas**.

Também é possível importar pelo Prompt de Comando do Windows (`cmd.exe`), na raiz do projeto. Substitua `USUARIO` pelo seu usuário do MariaDB.

```bat
mariadb -u USUARIO -p < "server-data\[- APIs ]\[DataBase]\KRONNOSCORE.sql"
```

Em `server.cfg`, substitua `DATABASE` por `kronnoscore` na conexão. **Não execute `WIPE.sql` durante a instalação.** Esse arquivo apaga dados.

### 5. Configure e inicie

Edite `server-data\server.cfg` com a chave Cfx.re, a conexão MySQL, os webhooks e os identificadores administrativos. Depois inicie o artifact FiveM apontando para o diretório `server-data`.

## htdocs e XAMPP

O Apache entrega as imagens, os sons e os vídeos usados pelas interfaces do FiveM. Quando o inventário pede `http://localhost/inventario/agua.png`, por exemplo, o Apache procura `C:\xampp\htdocs\inventario\agua.png` na instalação padrão do Windows.

| Pasta | O que contém |
|---|---|
| [inventario](htdocs/inventario/) e [veiculos](htdocs/veiculos/) | Ícones dos itens e fotos de veículos da garagem e da concessionária |
| [nation](htdocs/nation/) | Imagens de criação de personagem, roupas, barbearia e tatuagens |
| [apps](htdocs/apps/), [img](htdocs/img/) e [peds](htdocs/peds/) | Ícones, fundos, imagens e sons das interfaces |
| [loading](htdocs/loading/) e [loadscreen](htdocs/loadscreen/) | Músicas, imagens e vídeo da tela de carregamento |
| [jester](htdocs/jester/) e [smartphone](htdocs/smartphone/) | Integrações PHP e pastas de armazenamento vazias |

### Baixar apenas o htdocs

[![Baixar somente htdocs para XAMPP](https://img.shields.io/badge/download-htdocs%20%7C%20ZIP%20796%20MiB-0969da?logo=github&logoColor=white)](https://github.com/KronnosRP/KronnosCore/releases/download/htdocs-62e52d4/KronnosCore-htdocs.zip)

O ZIP inclui a pasta `htdocs/` com o vídeo original da tela de carregamento. Extraia o arquivo em uma pasta temporária e siga a [instalação no Windows](#instalar-no-windows). Não é preciso instalar o Git LFS para usar o ZIP.

[Conferir SHA-256 do ZIP](https://github.com/KronnosRP/KronnosCore/releases/download/htdocs-62e52d4/KronnosCore-htdocs.zip.sha256) · [Ver arquivos e detalhes da versão](https://github.com/KronnosRP/KronnosCore/releases/tag/htdocs-62e52d4)

#### Alternativa com Git LFS

Se você já clonou o projeto com Git LFS, pule para a instalação. Para obter a versão mais recente de `htdocs` diretamente do repositório, abra o PowerShell em uma pasta livre com Git e [Git LFS](https://git-lfs.com/) instalados.

```powershell
git lfs install
git clone --depth 1 --filter=blob:none --sparse https://github.com/KronnosRP/KronnosCore.git KronnosWeb
cd KronnosWeb
git sparse-checkout set htdocs
git lfs pull --include="htdocs/loadscreen/video.mp4"
```

O [vídeo original](htdocs/loadscreen/video.mp4) tem **176.492.291 bytes**. Se você baixou um ZIP e encontrou um arquivo de texto pequeno no lugar do MP4, use o botão azul de download do htdocs ou baixe o vídeo pelo link e salve-o em `htdocs\loadscreen\video.mp4`.

### Instalar no Windows

1. Faça uma cópia de segurança de `C:\xampp\htdocs` se já usa o XAMPP. Abra a pasta `htdocs` baixada do GitHub.
2. Copie para `C:\xampp\htdocs\` as pastas de mídia que usa. Para uma instalação local com todos os arquivos estáticos, execute o bloco abaixo **na pasta que contém o htdocs baixado**. Ele preserva arquivos que já existem no destino.

```powershell
$destino = 'C:\xampp\htdocs'
$pastas = 'apps','arsenal','box','crafts','esq','hp','img','inventario','loading','loadscreen','mods','nation','openbox','peds','stock','veiculos'
foreach ($pasta in $pastas) {
    robocopy ".\htdocs\$pasta" "$destino\$pasta" /E /XC /XN /XO /R:1 /W:1 /XF .gitkeep
    if ($LASTEXITCODE -ge 8) { throw "Falha ao copiar $pasta" }
}
robocopy '.\htdocs' $destino havanabanner.gif /XC /XN /XO /R:1 /W:1
if ($LASTEXITCODE -ge 8) { throw 'Falha ao copiar o banner' }
```

3. Abra o **XAMPP Control Panel** e clique em **Start** ao lado de **Apache**. Teste [um item](http://localhost/inventario/agua.png) e [um veículo](http://localhost/veiculos/adder.png) no navegador. Se o Apache usa outra porta, inclua-a no endereço, por exemplo `http://localhost:8080/inventario/agua.png`.
4. No `server-data/server.cfg`, ajuste a linha existente para os recursos que leem a convar de imagens.

```cfg
setr kronnos_image_server "http://localhost/inventario"
```

**Para outros jogadores**, use um endereço HTTPS acessível pelo cliente. Na interface de cada jogador, `localhost` aponta para o computador dele. Algumas interfaces usam URLs fixas, inclusive o inventário, a garagem e a concessionária. Procure por `localhost` e `127.0.0.1` nesses recursos e ajuste os caminhos de mídia. Mantenha as conexões locais do banco e das APIs como estão. Confira também diferenças de nome, como `/apps/` e `/smartphone/apps/`.

**Privacidade e uploads.** A cópia pública preserva a estrutura das pastas, sem gravações de jogadores, histórico real ou código Lua ofuscado disfarçado de JSON. O [modelo de histórico](htdocs/history.example.json) começa vazio. O painel do XAMPP, `phpinfo.php` e os endpoints PHP ficam fora da cópia automática acima. Mantenha os arquivos administrativos em ambiente local. Antes de habilitar uploads, revise os endereços em `jester/config.php` e `smartphone/storage/upload.v2.php` e configure autenticação, limites de tamanho e validação de arquivos.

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
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/kronnoscore"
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

O arquivo `KRONNOSCORE.sql` cria 33 tabelas vazias.

| Área | Tabelas |
|---|---|
| vRP core | `vrp_users`, `vrp_user_ids`, `vrp_user_data`, `vrp_user_identities`, `vrp_user_moneys`, `vrp_srv_data`, `vrp_logs` |
| Veículos e casas | `vrp_user_vehicles`, `vrp_user_homes`, `vrp_homes_permissions`, `mirtin_homes`, `mirtin_users_homes` |
| Polícia | `police_bulletins`, `police_fines`, `police_logs`, `tablet_ocorrencias`, `vrp_prison`, `vrp_cameras`, `vrp_priority` |
| Economia | `bank`, `bank_transfer`, `vrp_shops`, `vrp_multas`, `vrp_user_fines` |
| Conteúdo | `bjornstriper`, `cc_boletim` |
| Garagem | `kronnos_garages_data` |
| Kronnos Guard | `kg_admin_actions`, `kg_bans`, `kg_config`, `kg_detections`, `kg_logs`, `kg_trusted_players` |

### Instalação e wipe

O arquivo `KRONNOSCORE.sql` cria o banco `kronnoscore` e as tabelas ausentes. O comando `CREATE TABLE IF NOT EXISTS` mantém a estrutura, os registros e os contadores das tabelas já existentes. Para atualizar uma instalação anterior, faça um backup e confira as diferenças de estrutura antes de importar.

Em uma instalação nova ou após o wipe, o primeiro cadastro recebe o **ID 1**. O vRP atribui o grupo `dono` ao ID 1 no primeiro spawn. Faça o primeiro acesso com a conta do responsável antes de liberar o servidor ao público.

**O arquivo `WIPE.sql` apaga os dados da base.** Use-o apenas para reiniciar a cidade em MariaDB 10.4 ou superior. Ele limpa as 26 tabelas principais e, se existirem, os dados de garagem e do Kronnos Guard, incluindo banimentos e configurações. O recurso de garagem recria as garagens padrão na inicialização. Tabelas de outros recursos ficam de fora.

1. Pare o FXServer, faça um backup completo e teste a restauração em outro banco.
2. No HeidiSQL, selecione `kronnoscore` e execute somente `server-data/[- APIs ]/[DataBase]/WIPE.sql`. Nunca adicione esse arquivo à inicialização.
3. Confira o resultado esperado de 0 jogadores e próximo ID 1 antes de iniciar o FXServer. Os demais contadores voltam a 1.

As exclusões são transacionais. A redefinição dos contadores ocorre depois do commit. Se essa etapa falhar, mantenha o servidor parado e verifique os contadores antes de liberar conexões.

## Estrutura do repositório

```text
KronnosCore/
├── htdocs/                       # arquivos web do XAMPP
│   ├── inventario/                # ícones dos itens
│   ├── veiculos/                  # imagens dos veículos
│   ├── nation/                    # personalização do personagem
│   └── loadscreen/                # músicas e vídeo via Git LFS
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

> O [`.gitignore` de htdocs](htdocs/.gitignore) cobre apenas os arquivos web locais. Adicione ao Git somente os arquivos que pretende publicar. Mantenha `server.cfg`, `smartphone/config.json` e `[-KronnosMods]` fora do repositório.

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
| `Unknown collation: utf8mb4_uca1400_ai_ci` | Confira a versão do servidor com `SELECT VERSION();`. Use uma versão compatível do MariaDB, como a 10.11.19 testada. |
| NUI em branco | `ui_page`, caminhos de `files` e console do cliente |
| Ícones ou veículos sem imagem | [Teste o Apache](#htdocs-e-xampp), a porta, o endereço usado pela NUI e se existe uma pasta `htdocs\htdocs` por engano |
| Vídeo de carregamento muito pequeno ou inválido | Execute `git lfs pull` e confira o tamanho de `htdocs/loadscreen/video.mp4` |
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
