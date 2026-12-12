# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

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

- Assets grandes (`[-KronnosMods]`, ~5,5 GB) passam a ser distribuídos por GitHub Releases, fora do histórico Git.
- Adicionados `scripts/pack-assets.ps1` (partes de até 1,8 GB + SHA256) e `scripts/install-assets.ps1` (download, verificação e extração).
- Scripts de distribuição validados com um pacote de teste: empacotamento, checksum e extração local aprovados.
- `.gitignore` atualizado para excluir assets, arquivos compactados, banco runtime e históricos locais.

### Documentação

- README revisado: instalação, assets via Release e remoção da referência a um atualizador que não existe no repositório.
- Relatórios de auditoria e guia de publicação reconciliados com o estado real do projeto.
