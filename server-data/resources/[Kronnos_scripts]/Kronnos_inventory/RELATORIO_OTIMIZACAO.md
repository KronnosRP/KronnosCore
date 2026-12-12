# Relatorio de Otimizacao - Kronnos Core

Data: 25/06/2026

## Escopo analisado

- `server.cfg`
- Pasta `resources`
- Recursos com maior chance de impacto no client/server tick:
  - `Kronnos_garagem`
  - `Kronnos_hud`
  - `Kronnos_conce`
  - `Kronnos_Arsenal`
  - `vSync`
  - `Kronnos_fuel`
  - `Kronnos_jobs`
  - `desmanche_simples`

Foram encontrados 54 resources com `fxmanifest.lua` e 3 resources antigos com `__resource.lua`.

## Otimizacoes aplicadas

### Kronnos_garagem

- Criado cache interno `GarageEntries`.
- As coordenadas `vec3` das garagens agora sao montadas apenas quando o servidor sincroniza as garagens, nao a cada loop.
- Mantido o filtro que impede blips de `ROTA`, `TOR` e `COE`.
- Impacto esperado: menos alocacao e menos custo no loop client de markers/garagens.

### Kronnos_hud

- A HUD nao envia mais `SendNUIMessage({ display = false })` repetidamente enquanto o pause menu esta aberto ou a HUD esta desativada.
- Agora envia o comando de ocultar apenas uma vez por troca de estado.
- Impacto esperado: menos mensagens NUI desnecessarias.

### Kronnos_conce

- Removido callback duplicado `cb("ok")` no test drive.
- Impacto esperado: evita resposta duplicada de NUI e possiveis inconsistencias no browser.

### vSync

- Loop de atualizacao interna do tempo no servidor mudou de `Citizen.Wait(0)` para `Citizen.Wait(1000)`.
- Os clientes ja recebem sync a cada 5 segundos, entao recalcular a base do tempo a cada frame era desperdicio.
- Impacto esperado: reducao direta de carga constante no servidor.

### Kronnos_Arsenal

- Criado cache `armoryLocations` com coordenada do ponto e coordenada do texto 3D.
- Evita criar `vector3(0.0, 0.0, 0.5)` repetidamente no loop de markers.
- Impacto esperado: pequena reducao de alocacao no client.

## Cache limpo

Foram removidos caches dos resources alterados:

- `Kronnos_garagem`
- `Kronnos_hud`
- `Kronnos_conce`
- `vSync`
- `Kronnos_Arsenal`

## Pontos de atencao

- O `server.cfg` possui webhook e license key em texto claro. Recomendo girar essas chaves e mover segredos para variaveis/arquivos privados.
- Existem varios scripts antigos/obfuscados em `sScripts-Variados`; a otimizacao profunda deles exige teste em servidor aberto para nao quebrar comportamento.
- `Kronnos_fuel` esta razoavelmente estruturado; nao alterei porque os loops principais ja usam intervalos configuraveis.
- `Kronnos_jobs` e `Kronnos_Arsenal` usam loops com `wait = 0` apenas quando o jogador esta perto do marker, padrao aceitavel.

## Restart recomendado

Execute:

```text
restart Kronnos_garagem
restart Kronnos_hud
restart Kronnos_conce
restart vSync
restart Kronnos_Arsenal
```

Se algum resource estiver dentro de ensure por pasta e nao aceitar restart direto, reinicie o servidor inteiro.

---

## Segunda analise - 25/06/2026

### Erros de log corrigidos

- `Kronnos_fuel`: corrigido erro `attempt to index a nil value (field 'Blip')`.
  - O `Config.Blip` existia apenas comentado.
  - Foi criada uma configuracao valida com `enabled = false`, mantendo os blips de posto desativados para evitar poluicao no mapa.
- `vrp`: corrigido erro `attempt to call a nil value (field 'isNoclip')` em `survival.lua`.
  - Adicionada a funcao `tvRP.isNoclip()` em `vrp/client/police.lua`, retornando o estado real do noclip.
- Manifests: removidos includes ativos para dependencias inexistentes:
  - `@ThnAC/native.lua`
  - `@ThnAC/natives.lua`
  - `@vrp/lib/lib.lua`

### Recursos com manifests corrigidos

- `aguia33`
- `mansao`
- `landerrocam`
- `PalioPm`
- `zr_fardaschoque`
- `corolacros`
- `onibuspm`
- `nation_tattoos`
- `nation_barbershop`

### Otimizacoes adicionais aplicadas

- `vSync/client.lua`
  - Loop de clima alterado de 100ms para 1000ms.
  - Loop de relogio alterado de frame a frame para 500ms.
  - Mantem sincronizacao funcional sem custo constante por frame.
- `Q_vestiario/client-side/client.lua`
  - Removidos prints de debug no start.
  - Coordenadas do jogador agora sao calculadas uma vez por ciclo antes de percorrer os vestiarios.
- `Kronnos_animacoes/client.lua`
  - Adicionados waits nos loops internos de binoculos/camera.
  - Adicionados waits nos loops que aguardam scaleforms carregarem.
  - Evita loop sem yield quando camera/binoculo e ativado.

### Cache limpo na segunda analise

Foram removidos caches dos resources alterados:

- `Kronnos_fuel`
- `vrp`
- `vSync`
- `Q_vestiario`
- `Kronnos_animacoes`
- `aguia33`
- `mansao`
- `landerrocam`
- `PalioPm`
- `zr_fardaschoque`
- `corolacros`
- `onibuspm`
- `nation_tattoos`
- `nation_barbershop`

### Validacoes feitas

- Nenhum include quebrado ativo restante para `ThnAC` ou `@vrp/lib/lib.lua` nos manifests.
- `vSync` nao possui mais loop `Wait(0)` no client.
- `vSync` server ficou com waits de 1000ms, 5000ms, 300000ms e 60000ms.
- `Kronnos_animacoes` ainda usa `Wait(0)` somente dentro de camera/binoculo ativo, onde a leitura por frame e esperada.

### Pontos que continuam exigindo atencao

- Ainda existem scripts com `Wait(0)` por design: HUD, pause menu, PolyZone, admin, anticheat, cameras e seletores de personagem/loja. Nao alterei esses pontos porque podem depender de leitura por frame.
- A base carrega muitos mods/mapas/veiculos. O log indicou custo alto de carregamento de objetos; a proxima otimizacao pesada deve revisar stream assets, texturas e mapas.
- Scripts obfuscados ou antigos devem ser testados em servidor aberto antes de cortes mais agressivos.

## Restart recomendado apos a segunda analise

Execute:

```text
restart Kronnos_fuel
restart vrp
restart vSync
restart Q_vestiario
restart Kronnos_animacoes
restart aguia33
restart mansao
restart landerrocam
restart PalioPm
restart zr_fardaschoque
restart corolacros
restart onibuspm
restart nation_tattoos
restart nation_barbershop
```

Se o `restart vrp` derrubar dependencias ou nao recarregar corretamente, reinicie o servidor inteiro.
