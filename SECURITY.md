# Política de Segurança

## Versões suportadas

Apenas a versão mais recente publicada em Releases recebe correções de segurança.

## Como reportar

Não abra issue pública para vulnerabilidades exploráveis. Envie um relato privado com:

- recurso e arquivo afetado;
- versão ou commit;
- passo a passo de reprodução;
- impacto esperado;
- sugestão de correção, se houver.

Canal: mensagem direta para a staff no Discord da Kronnos Solutions — https://discord.gg/S2dMBN7uFD.

Você receberá confirmação de recebimento em até 7 dias. Correções são publicadas em uma Release e registradas no `CHANGELOG.md`, com crédito ao autor do relato quando autorizado.

## Escopo

Estão no escopo:

- execução remota de código, backdoors e droppers;
- bypass de permissões, grupos ou comandos administrativos;
- falhas de validação em eventos e callbacks de rede;
- injeção em NUI, SQL e comandos de console;
- exposição de credenciais em arquivos versionados.

Fora do escopo:

- configurações privadas da sua instalação (chave Cfx.re, banco, webhooks);
- recursos de terceiros sem correção disponível no projeto;
- falhas que dependem de acesso administrativo ao servidor.

## Credenciais

Se você encontrar uma credencial real em qualquer arquivo do repositório, trate-a como comprometida: rotacione a chave e abra um relato privado para que o arquivo seja saneado.

## Arquivos maliciosos

A base original continha backdoors e droppers, removidos antes da publicação. Os originais ficam em quarentena fora do repositório. Não restaure esses arquivos em produção. Detalhes em [docs/AUDITORIA.md](docs/AUDITORIA.md).
