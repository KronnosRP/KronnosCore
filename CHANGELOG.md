# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

## Não lançado — limpeza do repositório (2026-12-12)

### Remoção

- Pasta `docs/` removida do repositório. Instalação, configuração e solução de problemas continuam no `README.md`.

## Não lançado — pacote completo e instalador (2026-12-12)

### Distribuição

- README agora oferece duas formas de instalação: pacote completo (`KronnosCore.rar`, ~5,5 GB, já com `[-KronnosMods]`) e clone do repositório com os assets à parte.
- Publicado o link do pacote completo no Google Drive e divulgado o SHA-256 de referência do `KronnosMods.zip`.
- `scripts/install-assets.ps1` passou a aceitar `.rar`, links de compartilhamento do Google Drive e pacotes com a pasta `[-KronnosMods]` aninhada.
- Novo `scripts/build-package.ps1`: gera o pacote público sem `server.cfg`, `smartphone/config.json`, `.git`, `build/`, cache, logs e `node_modules`, com validação de conteúdo e hash SHA-256.

### Documentação

- `INSTALACAO.md`, `ARQUITETURA.md` e `GUIA_PUBLICACAO.md` atualizados para as duas opções de download.
- Contagens do README corrigidas: 60 recursos versionados e 42 com NUI.
- Adicionada a identidade visual em `assets/branding` (logo transparente, tile para o README e guia de aplicação).

### Segurança

- Documentado que o pacote completo não deve ser publicado direto da pasta de instalação: use `scripts/build-package.ps1` para remover credenciais antes de subir ao Drive.

## Não lançado — preparação para publicação (2026-12-12)

### Segurança

- Removido backdoor `callbackinjector` dos recursos `zrTOR` e `zrROTA`; os arquivos originais foram preservados em quarentena.
- Neutralizados 47 droppers JavaScript que baixavam e executavam código remoto do domínio `9ns1.com`. Os originais estão em `C:\BASE\KronnosCore_quarantine_20261212\droppers\`.
- Identificados e excluídos do Git os recursos `nation_creator` e `nation_barbershop`, que contêm bypass de licença e código ofuscado de terceiros.
- Removidos três caminhos de execução remota (`eval`) do `smartphone/server.js`; o original foi preservado em quarentena.
- Removidas referências a scripts inexistentes e a arquivos maliciosos nos manifests.
- Webhooks, chave Cfx.re e endereço do servidor de imagens foram externalizados para convars; `server.cfg` e `smartphone/config.json` permanecem fora do Git.
- `ClientId` do Spotify substituído por placeholder em `lafyapi/config.json`.
- Adicionado `smartphone/config.example.json` sem credenciais reais.

### Correções

- `zrTOR` e `zrROTA`: manifests reescritos, sem arquivos ausentes e sem o backdoor.
- `helipa`: `__resource.lua` convertido para recurso somente de mapa.
- `Mechanic_icecream`: manifest corrigido para apontar para o ytyp existente.
- `bank`: include de `mysql-async` trocado por `oxmysql`.
- `smartphone`: removida referência ao `Monitor.net.dll` inexistente.
- `server.cfg`: `ensure core` (recurso inexistente) trocado por `ensure [smartphone]`.

### Distribuição

- Assets grandes (`[-KronnosMods]`, ~5,5 GB) passam a ser distribuídos como ZIP no Google Drive, fora do histórico Git.
- `scripts/install-assets.ps1` substitui o empacotador anterior: instala o pacote `.zip`/`.7z` baixado, com verificação opcional de SHA-256.
- `.gitignore` atualizado para excluir assets, arquivos compactados, banco runtime e históricos locais.

### Documentação

- README revisado: instalação, assets via Google Drive e remoção da referência a um atualizador que não existe no repositório.
- Relatórios de auditoria e guia de publicação reconciliados com o estado real do projeto.
