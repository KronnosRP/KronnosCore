# Guia de Publicação

## 1. Estado atual

O KronnosCore está preparado para publicação:

- código, configurações de exemplo e documentação saneados;
- credenciais reais fora dos arquivos versionáveis;
- código malicioso removido ou neutralizado;
- manifests quebrados corrigidos;
- assets de 5,5 GB separados do histórico Git;
- scripts de empacotamento e instalação prontos;
- auditor estático sem FAIL.

O que ainda depende do responsável: rotacionar credenciais expostas, confirmar licenças de terceiros, testar em servidor FiveM real e executar o primeiro commit/push.

## 2. Estratégia de publicação

| Conteúdo | Onde fica |
|---|---|
| Código, docs, configs de exemplo, `[-KronnosFamework]`, `[Kronnos_scripts]`, `[kronnos_module]`, `[smartphone]` | Repositório Git (~125 MB) |
| `server-data/resources/[-KronnosMods]` (~5,5 GB) | GitHub Releases, em partes de até 1,8 GB |
| `server.cfg`, `smartphone/config.json`, cache, db, logs, backups | Fora do Git e fora da Release |

O GitHub recomenda repositórios abaixo de 1 GB e limita cada asset de Release a 2 GB. Por isso o pacote de assets é dividido com 7-Zip.

## 3. Checklist antes de publicar

### Segurança

- [x] `server.cfg` e `smartphone/config.json` no `.gitignore`.
- [x] Webhooks, chave Cfx.re e endereço de imagens externalizados.
- [x] `ClientId` do Spotify substituído por placeholder.
- [x] Varredura de tokens, webhooks e IPs privados executada.
- [x] Backdoor e droppers removidos/neutralizados.
- [ ] Rotacionar a chave Cfx.re usada anteriormente.
- [ ] Revogar/substituir os webhooks Discord expostos.
- [ ] Confirmar que nenhum `.env`, dump, banco ou log entrou no índice.

### Recursos

- [x] `zrTOR` e `zrROTA` corrigidos.
- [x] `helipa` e `Mechanic_icecream` convertidos para map-only.
- [x] `bank` migrado para `oxmysql`.
- [x] `smartphone` sem `Monitor.net.dll`.
- [x] `ensure core` substituído por `ensure [smartphone]`.
- [x] `nation_creator` e `nation_barbershop` (bypass de licença) excluídos do Git.
- [x] Backdoor de execução remota removido do `smartphone/server.js`.
- [ ] Testar os globs restantes em runtime (`dynamic`, `Kronnos_survival`, `bennys`, `vrp_doorchime`).
- [ ] Inicializar o servidor completo em ambiente FiveM real.

### Licenças

- [ ] Confirmar licença do vRP.
- [ ] Confirmar licença dos scripts sem licença identificada.
- [ ] Confirmar autorização dos mapas, veículos e fardas.
- [ ] Preservar LICENSE, NOTICE e copyrights de terceiros.
- [ ] Revisar a convivência entre MIT própria, LGPL-3.0 e AGPL-3.0.

## 4. Primeiro commit

O commit inicial já foi criado localmente:

```text
aba2ee2 chore: prepare KronnosCore for public release
```

Para conferir o estado a qualquer momento:

```powershell
$repo = 'C:\BASE\KronnosCore'
git -C $repo status
git -C $repo check-ignore -v server-data/server.cfg
git -C $repo check-ignore -v "server-data/resources/[smartphone]/smartphone/config.json"
git -C $repo check-ignore -v "server-data/resources/[-KronnosMods]/"
```

Se precisar refazer o índice, limpe objetos órfãos antes de commitar:

```powershell
git -C $repo gc --prune=now
git -C $repo add .
git -C $repo status
git -C $repo commit -m "chore: prepare KronnosCore for public release"
```

Crie a tag da versão depois do commit final:

```powershell
git -C $repo tag -a v1.0.0 -m "KronnosCore v1.0.0"
```

## 5. Criar o repositório remoto

1. Crie um repositório vazio no GitHub, sem README, licença ou `.gitignore`.
2. Adicione o remote e envie a branch:

```powershell
git -C C:\BASE\KronnosCore remote add origin https://github.com/USUARIO/KronnosCore.git
git -C C:\BASE\KronnosCore push -u origin main
```

3. Confira no GitHub se `server.cfg`, `config.json` e `[-KronnosMods]` estão ausentes.

## 6. Empacotar os assets

Requisito: [7-Zip](https://7-zip.org/) instalado.

```powershell
powershell -ExecutionPolicy Bypass -File C:\BASE\KronnosCore\scripts\pack-assets.ps1
```

Saída esperada em `assets-release/`:

```text
KronnosMods.7z.001
KronnosMods.7z.002
...
SHA256SUMS.txt
```

O script preserva a pasta `[-KronnosMods]` na raiz do arquivo e gera partes de até 1,8 GB.

O pacote já foi gerado em `assets-release/` e validado:

```text
KronnosMods.7z.001   1.800,0 MB
KronnosMods.7z.002   1.800,0 MB
KronnosMods.7z.003     944,3 MB
SHA256SUMS.txt
```

O teste de integridade do 7-Zip retornou `Everything is Ok` para 7.879 arquivos e os três hashes conferem com o `SHA256SUMS.txt`. O conteúdo da raiz é apenas `[-KronnosMods]`.

## 7. Publicar a Release

1. No GitHub, abra **Releases → Draft a new release**.
2. Crie a tag `v1.0.0`.
3. Título: `KronnosCore v1.0.0`.
4. Anexe **todas** as partes `KronnosMods.7z.*` e o `SHA256SUMS.txt`.
5. Publique a release.
6. Copie a URL da release para o README, se desejar.

## 8. Instalação para o usuário final

Com o repositório publicado:

```powershell
git clone https://github.com/USUARIO/KronnosCore.git
cd KronnosCore
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Repo USUARIO/KronnosCore
```

O instalador baixa a release `latest`, confere os SHA256, extrai em `server-data/resources` e valida a pasta `[-KronnosMods]`.

Se o usuário preferir baixar manualmente:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -PartsDirectory C:\Downloads\kronnos-assets
```

## 9. Configuração pós-instalação

1. Copie `server-data/server.cfg.example` para `server-data/server.cfg`.
2. Copie `server-data/resources/[smartphone]/smartphone/config.example.json` para `config.json`.
3. Preencha chave Cfx.re, MySQL, webhooks e identificadores administrativos.
4. Importe `server-data/[- APIs ]/[DataBase]/DATABASE.sql`.
5. Inicie o artifact FiveM compatível com o build configurado.

## 10. Pós-publicação

- Executar novamente a busca por credenciais no repositório remoto.
- Confirmar que a Release contém todas as partes e o `SHA256SUMS.txt`.
- Testar o instalador em uma pasta limpa.
- Testar o servidor com o pacote de assets extraído.
- Registrar no CHANGELOG qualquer correção feita após o lançamento.

## 11. O que nunca publicar

- `server-data/server.cfg`;
- `server-data/resources/[smartphone]/smartphone/config.json`;
- `server-data/cache/`, `server-data/db/` e `server-data/logs/`;
- `build/` e `node_modules/`;
- arquivos `.env`, dumps, logs, bancos e backups;
- chaves Cfx.re, tokens Discord, senhas e IPs privados;
- assets sem autorização de redistribuição;
- scripts crackeados ou com bypass de licença (`nation_creator`, `nation_barbershop` e similares).

## 12. Documentos relacionados

- [README.md](../README.md)
- [AUDITORIA.md](AUDITORIA.md)
- [RELATORIO_FINAL.md](RELATORIO_FINAL.md)
- [INSTALACAO.md](INSTALACAO.md)
- [CONFIGURACAO.md](CONFIGURACAO.md)
- [ARQUITETURA.md](ARQUITETURA.md)
- [DEPENDENCIAS.md](DEPENDENCIAS.md)
- [CREDITOS.md](CREDITOS.md)
