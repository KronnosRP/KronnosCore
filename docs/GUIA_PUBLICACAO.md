# Guia de Publicação

## 1. Estado atual

O KronnosCore está preparado para publicação:

- código, configurações de exemplo e documentação saneados;
- credenciais reais fora dos arquivos versionáveis;
- código malicioso removido ou neutralizado;
- manifests quebrados corrigidos;
- assets de 5,5 GB separados do histórico Git;
- pacote público gerado por `scripts/build-package.ps1` (sem `server.cfg`, `config.json`, `build/`, cache, logs e `node_modules`);
- `scripts/install-assets.ps1` atualizado para `.rar`, link de compartilhamento do Drive e pasta aninhada; `.zip` revalidado com pacote de teste;
- auditor estático sem FAIL;
- commit inicial e tag `v1.0.0` criados localmente.

O que ainda depende do responsável: publicar um pacote completo gerado sem credenciais, rotacionar as credenciais que já estiveram em arquivos locais, confirmar licenças de terceiros e testar em servidor FiveM real.

## 2. Estratégia de publicação

| Conteúdo | Onde fica |
|---|---|
| Código, docs, configs de exemplo, `[-KronnosFamework]`, `[Kronnos_scripts]`, `[kronnos_module]`, `[smartphone]` | Repositório Git (~105 MB) |
| `server-data/resources/[-KronnosMods]` (~5,5 GB) | ZIP único no Google Drive |
| Pacote completo (código + mods) | `KronnosCore.rar` (~5,5 GB) no Google Drive |
| `server.cfg`, `smartphone/config.json`, cache, db, logs, backups | Fora do Git e fora do Drive público |

O GitHub recomenda repositórios abaixo de 1 GB e bloqueia arquivos acima de 100 MB. Por isso os assets ficam em um pacote no Drive e o instalador apenas baixa/extrai o conteúdo.

O pacote completo é um espelho do repositório com `[-KronnosMods]` incluída. Gere-o com `scripts/build-package.ps1`, que remove segredos e valida o resultado antes de publicar.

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

## 4. Commit e envio do código

O commit inicial e a tag `v1.0.0` já existem. Confira com:

```powershell
git -C C:\BASE\KronnosCore log --oneline --decorate
```

Para conferir o estado:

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
git -C $repo tag -a v1.0.0 -m "KronnosCore v1.0.0"
```

Crie um repositório vazio no GitHub, sem README, licença ou `.gitignore`, e envie:

```powershell
git -C C:\BASE\KronnosCore remote add origin https://github.com/USUARIO/KronnosCore.git
git -C C:\BASE\KronnosCore push -u origin main --tags
```

Confira no GitHub se `server.cfg`, `config.json` e `[-KronnosMods]` estão ausentes.

## 5. Gerar o pacote público

Use o empacotador do repositório em vez de compactar a pasta na mão:

```powershell
# pacote completo (código + mods), sem segredos
powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -Output C:\BASE\KronnosCore.rar

# somente os assets
powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -AssetsOnly -Output C:\BASE\KronnosMods.zip
```

O script exclui `server.cfg`, `smartphone/config.json`, `.git`, `build/`, cache, db, logs, `node_modules` e pacotes antigos. Ele também valida o conteúdo e apaga o arquivo se encontrar credenciais ou runtime.

Regras do pacote:

- mantenha a pasta `[-KronnosMods]` na raiz do ZIP de assets (o pacote completo já vem com a estrutura `KronnosCore\server-data\resources\[-KronnosMods]`);
- `.zip` e `.7z` usam 7-Zip; `.rar` exige WinRAR instalado;
- não publique o `server.cfg` da máquina de origem nem o `config.json` do smartphone;
- nunca envie o pacote para o Git.

O hash sai no console e em `<pacote>.sha256`, pronto para publicar junto com o link:

```powershell
Get-FileHash C:\BASE\KronnosCore.rar -Algorithm SHA256 | Format-List
```

## 6. Publicar no Google Drive

1. Envie o pacote (`KronnosCore.rar` e/ou `KronnosMods.zip`) para o Google Drive.
2. Clique com o botão direito no arquivo → **Compartilhar**.
3. Em **Acesso geral**, escolha **Qualquer pessoa com o link**.
4. Copie o link e guarde também o ID do arquivo (trecho entre `/d/` e `/view`).
5. Opcional: crie uma cópia do arquivo como backup em outra conta.

Link em uso do pacote completo:

```text
https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing
```

Para download direto pelo instalador, monte a URL no formato:

```text
https://drive.usercontent.google.com/download?id=1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9&export=download&confirm=t
```

O Drive exibe aviso de verificação em arquivos grandes; o parâmetro `confirm=t` evita a página intermediária. Se o download automático falhar, baixe pelo navegador e use `-Archive`.

> Arquivos muito baixados podem esbarrar na cota de download do Drive ("exceeded quota"). Se isso acontecer, mantenha uma cópia em outra conta ou serviço e atualize o link do README.

## 7. Atualizar o README

O README atual aponta para o pacote completo e traz o hash de referência do ZIP de assets:

- link do Drive: `https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing`;
- SHA-256 do `KronnosMods.zip` validado: `ca6d20a13c21381b72f722714b30eab8f562652c89d9fa907095d1dbeeedfb95`.

Ao republicar qualquer um dos arquivos, atualize o link, o hash e a data no README e neste guia. Depois registre no Git:

```powershell
git -C C:\BASE\KronnosCore add README.md docs\GUIA_PUBLICACAO.md
git -C C:\BASE\KronnosCore commit -m "docs: update assets download link"
git -C C:\BASE\KronnosCore push
```

## 8. Instalação para o usuário final

```powershell
git clone https://github.com/MamuteRP/KronnosCore.git
cd KronnosCore
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosCore.rar
```

Ou, baixando pelo link do Drive:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 `
  -Url "https://drive.google.com/file/d/1k8QAi_tgYtXJ836i1VwRzvZ0YksFToj9/view?usp=sharing" `
  -Sha256 SHA256_DO_ARQUIVO
```

O instalador extrai em `server-data\resources\[-KronnosMods]` e valida a pasta final.

## 9. Configuração pós-instalação

1. Copie `server-data/server.cfg.example` para `server-data/server.cfg`.
2. Copie `server-data/resources/[smartphone]/smartphone/config.example.json` para `config.json`.
3. Preencha chave Cfx.re, MySQL, webhooks e identificadores administrativos.
4. Importe `server-data/[- APIs ]/[DataBase]/DATABASE.sql`.
5. Inicie o artifact FiveM compatível com o build configurado.

## 10. Pós-publicação

- Executar novamente a busca por credenciais no repositório remoto.
- Confirmar que o link do Drive abre em janela anônima e permite download.
- Baixar o pacote do Drive e conferir que `server.cfg` e `smartphone/config.json` **não** estão dentro dele.
- Testar o instalador em uma pasta limpa, com o RAR completo e com o ZIP de assets.
- Testar o servidor com o pacote de assets extraído.
- Registrar no CHANGELOG qualquer correção feita após o lançamento.

## 11. O que nunca publicar

- `server-data/server.cfg`;
- `server-data/resources/[smartphone]/smartphone/config.json`;
- `server-data/cache/`, `server-data/db/` e `server-data/logs/`;
- `build/` e `node_modules/`;
- arquivos `.env`, dumps, logs, bancos e backups;
- o ZIP dos assets dentro do repositório Git;
- pacote completo ou ZIP gerado sem passar por `scripts/build-package.ps1`;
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
