# Instalação

## Pré-requisitos

- Artifact FiveM compatível com o build `2802`.
- MySQL ou MariaDB.
- Acesso ao diretório de dados do servidor.
- Chave Cfx.re.
- Node.js somente para APIs auxiliares opcionais.

## 1. Preparar o diretório

Faça backup da instalação atual e copie `server-data` para o diretório de dados do seu servidor FiveM.

## 2. Instalar os assets

O pacote `server-data/resources/[-KronnosMods]` (~5,5 GB) não está no Git. Baixe `KronnosMods.zip` no Google Drive e extraia com:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosMods.zip
```

O script também aceita um link direto (`-Url`) e a verificação de integridade (`-Sha256`). Na instalação manual, basta extrair o ZIP e copiar a pasta `[-KronnosMods]` para `server-data\resources`.

## 3. Criar configurações locais

```text
server-data/server.cfg.example -> server-data/server.cfg
server-data/resources/[smartphone]/smartphone/config.example.json -> config.json
```

Os arquivos reais são ignorados pelo Git.

## 4. Configurar o banco

Crie o banco e importe:

```text
server-data/[- APIs ]/[DataBase]/DATABASE.sql
```

Configure a conexão em `server.cfg`:

```cfg
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/DATABASE"
```

## 5. Configurar o servidor

Preencha:

- `sv_licenseKey`
- identificador Discord administrativo
- `kronnos_guard_webhook`
- `kronnos_money_webhook`
- `kronnos_image_server`

Não reutilize chaves ou webhooks presentes em uma instalação pública.

## 6. Validar recursos

Confira os `ensure` em `server.cfg` e confirme que os diretórios referenciados existem. Recursos com arquivos ausentes são registrados em `docs/AUDITORIA.md`.

## 7. Iniciar

Inicie o servidor FiveM com o artifact compatível e o `server.cfg` local. Observe o console para erros de manifest, dependência, banco ou asset.

## 8. Verificação mínima

- Conexão ao banco concluída.
- vRP carregado.
- `Kronnos_core` carregado.
- Inventário, garagem e HUD disponíveis.
- Painel do KronnosGuard acessível para administrador autorizado.
- Nenhum erro de arquivo ou export ausente.
