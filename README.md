# KronnosCore

Uma base FiveM desenvolvida pela **Kronnos Solutions**, disponibilizada gratuitamente para a comunidade.

## Apresentação

O KronnosCore reúne um framework vRP/VRPEX customizado, sistemas administrativos, inventário, garagem, tuning, empregos, polícia, HUD, proteção de servidor e recursos de conteúdo para GTA V.

O projeto foi organizado para uso em servidor próprio, estudo técnico e adaptação. Esta versão mantém os caminhos e recursos existentes da base; configurações privadas não são distribuídas.

## Objetivo

- Servir como base de referência para servidores FiveM em português brasileiro.
- Demonstrar a qualidade técnica da Kronnos Solutions.
- Facilitar instalação, configuração, manutenção e evolução.
- Preservar créditos e licenças dos componentes de terceiros.

## Funcionalidades presentes

- Framework vRP/VRPEX customizado.
- Administração, identidade, sobrevivência e polícia.
- Inventário, lojas, baús, armas e itens.
- Garagem com persistência, controle de acesso e reconciliação.
- Tuning de veículos e combustível.
- HUD moderno, notificações e menu de pausa.
- Empregos, arsenal, animações e vestuário.
- KronnosGuard com proteção de eventos, entidades, armas, economia e painel administrativo.
- Smartphone NUI e integrações auxiliares.
- Recursos de mapa, veículos, fardas e assets próprios/terceiros.

> A presença de um arquivo não implica que o recurso foi validado em servidor real. Consulte [docs/AUDITORIA.md](docs/AUDITORIA.md).

## Arquitetura

```text
KronnosCore/
├── server-data/
│   ├── resources/
│   │   ├── [-KronnosFamework]/   # vRP e integrações do núcleo
│   │   ├── [kronnos_module]/     # módulos da Kronnos Solutions
│   │   ├── [Kronnos_scripts]/    # scripts próprios e terceiros
│   │   ├── [-KronnosMods]/       # mapas, veículos, fardas (via Google Drive)
│   │   └── [smartphone]/         # recurso de smartphone
│   ├── server.cfg.example
│   └── [- APIs ]/
├── docs/
├── scripts/                      # instalar assets baixados do Drive
├── .gitignore
├── .gitattributes
└── LICENSE
```

Os recursos são iniciados pelo `server.cfg`. O framework principal é vRP/VRPEX e o banco utiliza `oxmysql`.

## Tecnologias

- FiveM / Cfx.re
- Lua 5.4 em recursos compatíveis
- JavaScript, TypeScript, HTML e CSS
- MySQL/MariaDB
- oxmysql
- Node.js para APIs auxiliares
- NUI para interfaces

## Requisitos

- Servidor FiveM compatível com o build de GTA V definido no exemplo (`2802`).
- MySQL ou MariaDB.
- Node.js apenas para APIs auxiliares que forem utilizadas.
- Permissões para configurar o servidor e o banco de dados.
- Chave Cfx.re própria.

## Instalação

1. Faça backup da instalação existente.
2. Clone o repositório ou baixe o código-fonte.
3. Copie o conteúdo de `server-data` para o diretório de dados do seu servidor FiveM.
4. Baixe e instale os assets grandes do Google Drive (veja [Assets grandes](#assets-grandes)).
5. Copie `server-data/server.cfg.example` para `server-data/server.cfg`.
6. Copie `config.example.json` do smartphone para `config.json`.
7. Importe o schema disponível em `server-data/[- APIs ]/[DataBase]/DATABASE.sql`.
8. Configure banco, chave Cfx.re, permissões e webhooks.
9. Inicie o servidor com o artifact FiveM correspondente.

Consulte [docs/INSTALACAO.md](docs/INSTALACAO.md) para o passo a passo completo.

## Configuração do banco

Use uma string segura em `server.cfg`:

```cfg
set mysql_connection_string "mysql://USUARIO:SENHA@127.0.0.1/DATABASE"
```

Não utilize a configuração de produção no repositório público.

## Configuração do servidor

Edite `server.cfg` e informe:

- `sv_licenseKey`
- conexão MySQL
- identificadores administrativos
- `kronnos_guard_webhook`
- `kronnos_money_webhook`
- `kronnos_image_server`

Os exemplos estão em `server-data/server.cfg.example`.

## Como iniciar

Execute o servidor FiveM usando o artifact compatível e o arquivo `server.cfg`. A ordem dos recursos é definida no próprio arquivo de configuração.

## Como adicionar recursos

1. Coloque o recurso dentro de `server-data/resources`.
2. Preserve o `fxmanifest.lua` ou `__resource.lua`.
3. Declare dependências reais.
4. Adicione o recurso ao `server.cfg`.
5. Valide caminhos, exports e sintaxe antes de iniciar.

Não mova recursos sem revisar imports, exports e referências.

## Assets grandes

O pacote `server-data/resources/[-KronnosMods]` (mapas, veículos, fardas e outros assets) tem cerca de 5,5 GB e **não é versionado no Git**. Ele é distribuído como um arquivo ZIP no Google Drive.

1. Baixe `KronnosMods.zip` no link **LINK_DO_DRIVE**.
2. Extraia com o script:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosMods.zip
```

O script extrai o conteúdo em `server-data\resources\[-KronnosMods]` e aceita `.zip` ou `.7z`, com ou sem a pasta `[-KronnosMods]` na raiz do arquivo.

Para conferir a integridade do download:

```powershell
Get-FileHash C:\Downloads\KronnosMods.zip -Algorithm SHA256
```

Compare com o hash publicado: `SHA256_DO_ARQUIVO`.

Também é possível baixar direto por um link de download e validar o hash:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 `
  -Url "https://drive.usercontent.google.com/download?id=ID_DO_ARQUIVO&export=download&confirm=t" `
  -Sha256 SHA256_DO_ARQUIVO
```

Instalação manual: extraia o ZIP e copie a pasta `[-KronnosMods]` para `server-data\resources`.

> `LINK_DO_DRIVE`, `SHA256_DO_ARQUIVO` e `ID_DO_ARQUIVO` são preenchidos pelo mantenedor após o upload. Não versione o pacote no Git.

## Solução de problemas

- **Recurso não inicia:** confira o manifest, dependências e arquivos declarados.
- **Erro de banco:** valide a string MySQL e execute o schema.
- **Webhook não envia:** configure o convar correspondente e confirme a URL.
- **Arquivo de configuração ausente:** copie o arquivo `.example` correspondente.
- **Asset não aparece:** confirme o caminho em `stream` e o manifest.

## Dependências e créditos

Consulte:

- [docs/DEPENDENCIAS.md](docs/DEPENDENCIAS.md)
- [docs/CREDITOS.md](docs/CREDITOS.md)

## Segurança

Encontrou uma vulnerabilidade? Siga a [política de segurança](SECURITY.md). Evite abrir issue pública para falhas exploráveis.

## Licença

O código próprio da Kronnos Solutions é disponibilizado sob **MIT**. Componentes de terceiros continuam sujeitos às suas licenças originais. Consulte [LICENSE](LICENSE) antes de redistribuir.

## Comunidade

- Discord: https://discord.gg/S2dMBN7uFD

## Contato

- Empresa: Kronnos Solutions
- Desenvolvedor: Kronnos
