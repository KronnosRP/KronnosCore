# Instalação

## Pré-requisitos

- Artifact FiveM compatível com o build `2802`.
- MySQL ou MariaDB.
- Acesso ao diretório de dados do servidor.
- Chave Cfx.re.
- Node.js somente para APIs auxiliares opcionais.

## 1. Escolher o pacote

| Opção | O que baixar | Quando usar |
|---|---|---|
| Completo | `KronnosCore.rar` (~5,5 GB) no [Google Drive](https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing) | subir rápido, sem Git; já inclui `[-KronnosMods]` |
| Git + assets | repositório (~105 MB) + assets (~5,5 GB) | acompanhar atualizações e correções |

## 2. Preparar o diretório

Faça backup da instalação atual e copie `server-data` para o diretório de dados do seu servidor FiveM.

> O pacote completo pode trazer um `server.cfg` da máquina de origem. Substitua a chave Cfx.re, a conexão MySQL e os webhooks por valores seus antes de iniciar.

## 3. Instalar os assets (opção Git)

O pacote `server-data/resources/[-KronnosMods]` (~5,5 GB) não está no Git. O instalador aceita o RAR completo ou um ZIP/7z só com os assets:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosCore.rar
```

Ou pule esta etapa se você baixou o pacote completo e já tem a pasta `[-KronnosMods]` em `server-data\resources`.

O script também aceita um link do Google Drive (`-Url`) e a verificação de integridade (`-Sha256`). Na instalação manual, basta extrair o pacote e copiar a pasta `[-KronnosMods]` para `server-data\resources`.

## 4. Criar configurações locais

```text
server-data/server.cfg.example -> server-data/server.cfg
server-data/resources/[smartphone]/smartphone/config.example.json -> config.json
```

Os arquivos reais são ignorados pelo Git.

## 5. Configurar o banco

Crie o banco e importe:

```text
server-data/[- APIs ]/[DataBase]/DATABASE.sql
```

Configure a conexão em `server.cfg`:

```cfg
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/DATABASE"
```

## 6. Configurar o servidor

Preencha:

- `sv_licenseKey`
- identificador Discord administrativo
- `kronnos_guard_webhook`
- `kronnos_money_webhook`
- `kronnos_image_server`

Não reutilize chaves ou webhooks presentes em uma instalação pública.

## 7. Validar recursos

Confira os `ensure` em `server.cfg` e confirme que os diretórios referenciados existem. Recursos com arquivos ausentes são registrados em `docs/AUDITORIA.md`.

## 8. Iniciar

Inicie o servidor FiveM com o artifact compatível e o `server.cfg` local. Observe o console para erros de manifest, dependência, banco ou asset.

## 9. Verificação mínima

- Conexão ao banco concluída.
- vRP carregado.
- `Kronnos_core` carregado.
- Inventário, garagem e HUD disponíveis.
- Painel do KronnosGuard acessível para administrador autorizado.
- Nenhum erro de arquivo ou export ausente.
