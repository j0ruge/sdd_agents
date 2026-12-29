---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: EXEC
status: done
sessao: 01a2c240-af44-7650-b454-513a27744ae3
data: 2026-12-29 12:16
gate: "Em `2c643c93c0840e50b490f28e62ccbacfa6dc8751`, `nice -n 10 tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas. Saída em /tmp/sdd-l8b-exec-suite.ortw2C/suite-retry.log."
---

# Handoff — EXEC — Runner, sensores e chapéus

## TL;DR

A reexecução após a REVIEW r6 corrigiu a leitura dos descritores na fixture que compara
a suíte serial com a paralela. A repetição passou nas 23 etapas no commit do conserto.
Os 17 incrementos do checkpoint estavam concluídos. A evidência de F4 está na seção correspondente.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream de tracking configurado.
- **Conserto de F4** `c056deb8`, árvore funcional avaliada `c056deb85dee1cd815bd6668fa11f77f3d08380b`.
- **Working tree na abertura de F4** Limpo. O stream da sessão anterior continuava presente e ignorado
  pelo Git em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/EXEC-20261229-092340-0dc32c82.stream.jsonl`. O runner informou que faltava o fechamento no diário.
- **Recuperação do TEST_CMD** `2c643c93`, árvore avaliada `2c643c93c0840e50b490f28e62ccbacfa6dc8751`.
- **Suíte** `nice -n 10 tests/run-all.sh` → rc 0, `suite green`, 23 etapas.
- **E2E** `E2E_CMD` vazio. As jornadas usam Git e stubs locais de PR e Jira.

## O que foi feito

- `1ad2a1ff` · I1 mede a âncora histórica no blob do baseline e detecta perda do símbolo.
- `8f0dc94e` · I2 separa descarte de mescla e documenta os limites da marca de aprovação.
- `e675830a` · I3 admite retomadas comprovadas e alerta sobre cópias Claude defasadas em Codex.
- `1320e41c` · I4 confere e aceita todos os ADRs da lista declarada.
- `341938bf` · I5 lê as resoluções no commit recém-obtido quando a base está ocupada.
- `6e18dadf` · I6 entrega a mesma lista de reincidências a EXEC, REVIEW e QA, alinha seus procedimentos e
  avisa quando a conferência de versões vence ou não pode ser datada. O Check foi de `1 0 1 0` a `0 1 0 1`.
  O alvo da simplificação continua sendo um defeito confirmado. Cada lugar sadio fica fora do checkpoint.

## Retorno da QA — F1

- `dd5c0593` · A busca de `sdd close` verifica a missão local exata, depois a missão exata
  na base recém-obtida e por fim as abreviações locais. A regressão mede código de saída,
  avanço do HEAD e a URL da única consulta ao PR.
- O Check passou de `1 0 1` a `0 1 1`. Na reprodução de QA, o checkout atrasado deixou de consultar
  o PR 7 em estado `OPEN` e consultou apenas o PR 8 em estado `MERGED`. O comando retornou rc 0 e
  avançou a base até o commit remoto. Os controles de fetch recusado e de fechamento entre
  worktrees passaram. A abreviação única selecionou seu PR, e a ambígua foi recusada antes da consulta.

## Consertos da REVIEW r1

- `6efc78ae` · R1 recusa o fechamento quando o fetch da missão exata é inconclusivo. A fixture
  confirma a precedência da missão exata e preserva a abreviação inequívoca.
- `438d8adc` · R2 vincula a consulta do PR e o fast-forward ao commit obtido pelo próprio comando,
  mesmo quando outro fetch substitui `FETCH_HEAD` e a referência de acompanhamento.
- `4a00847a` · R3 resolve destinos de âncoras em objetos Git do baseline. A remoção de um link interno
  passou de zero violações novas para uma. Os controles incluem destino externo, ciclo, destino
  ausente, barra final, conteúdo ilegível e links que atravessam diretórios internos.
- `4a00847a` · R3 usa o caminho canônico da missão para validar os vínculos de ADR no aceite. O mesmo
  teste mede a grafia canônica e a grafia com barra inicial, com dois ADRs válidos, vínculo inválido
  e controles de escopo e de alteração de linhas de status.
- A sabotagem em cópias descartáveis confirmou as regressões funcionais. Os controles íntegros
  passaram sob grupo de processos próprio, 45 s e 384 MiB por processo. Os resultados estão em
  `checkpoint-notas.md` e os logs do turno em `/tmp/sdd-r3.HO7w3n`.

## Consertos da REVIEW r2

- `82301cd7` · R4 distingue configuração de upstream ausente de erro de leitura. O Check
  `0 1 1 1 1 1` confirma recusa sem consultas a PR ou Jira nem fetch indevido, com preservação
  da seleção exata, do fetch concorrente e da base ocupada em outro worktree.
- `d00c17e2` · R5 troca o teto de 40 links por detecção de ciclos durante a expansão dos destinos
  no commit. O Check passou de `91 0 1` para `0 1 1`. A cadeia de 41 links é válida intacta.
  Após retirar o link de entrada, o baseline informa uma violação nova. A fixture confirma
  reuso válido de alias de diretório e conserva a violação herdada de um ciclo.
- A sabotagem de R5 usou grupo de processos próprio, 25 s e 384 MiB por processo. Os resultados
  por linha estão em `checkpoint-notas.md` e as saídas em `/tmp/sdd-r5.JRCVX6`. O sensor reprovou 42 de 45
  perturbações. As três restantes preservaram o comportamento. Repor a âncora anterior do TODO
  também reprovou.

## Retorno da QA — F2

- `22aa9320` · `sdd close` obtém do Git, na mesma consulta, o remoto e a ref do upstream da base.
  O Check passou de `1 0 1 1` para `0 1 1 1`. Os controles de configuração ilegível,
  seleção exata, base ocupada e fetch concorrente passaram.
- A reprodução da seção F2 de `30-handoff-qa.md` retornou rc 1 na base anterior.
  Com duas refs, o checkout consultou o PR 9 e avançou para `auxiliary`.
  Com o conserto, os dois clones retornaram rc 0, informaram `refs/remotes/origin/main`,
  consultaram apenas `https://github.com/fixture/repo/pull/8` e ficaram no OID
  `981842c7ac432a98c3e8e0d37f4d0512368d8bed`.
  As saídas estão em `/tmp/sdd-f2.BAcx0q/repro-red.log` e `/tmp/sdd-f2.BAcx0q/repro-green.log`.

## Conserto da REVIEW r3 — R6

- `124847e3` · `sdd close` usa `branch.<base>.remote` e a primeira entrada de
  `branch.<base>.merge` para buscar a base. A ausência de configuração permite a abreviação
  local. Falhas de leitura, busca ou inspeção mantêm a seleção inconclusiva.
- A reprodução da r3 confirmou, antes do conserto, a consulta ao PR 7 e ao FIX-7 com fetch restrito
  e a omissão da lista quando a base estava ocupada. O Check completo passou de `1 0 0 1 0` na
  cópia com o código de `acb7bf51` para `0 1 1 1 1` na árvore funcional. A suíte confirmou a consulta exclusiva ao PR e ao ticket exatos, avanço ao OID
  buscado, listagem com a base ocupada e preservação do estado dos dois checkouts. Passaram os
  controles de F1, R1, R2, R4 e F2. A reprodução independente da r3 passou nas seis asserções.
  Saídas em `/tmp/sdd-r6.KMPvU2`.
- Nove sabotagens comportamentais reprovaram com os limites de 35 s e 512 MiB por processo.
  A reposição de duas declarações locais sem uso manteve o sensor verde, pois elas não têm
  efeito observável. A sessão anterior deixou um stream sem linha de fechamento no diário.
  A árvore e o índice estavam limpos na abertura.

## Retorno da QA — F3

- `02948f9c` · `close_fetch_base` conserva os códigos de saída das duas leituras até classificar a configuração.
  Valor vazio e erro de leitura tornam a busca inconclusiva. Quando os valores presentes são válidos,
  a ausência de uma chave ou o remoto local permite o fluxo local.
  Um par remoto válido continua usando a primeira ref de mescla.
- Em `fbe2ac70545be133c50914bdbb1db17f9b080ef9`, a reprodução de QA retornou rc 1. As três variantes
  de valor vazio consultaram o PR 7 e o FIX-7. As mesmas variantes falharam no teste novo antes da correção.
- Na árvore funcional de `02948f9c6146ac8b3ce1ff696ef793279ee081b5`, a reprodução de QA retornou rc 0. Com configuração válida,
  houve um fetch, consulta ao PR 8 e ao FIX-8 e avanço ao OID remoto. Com as chaves ausentes,
  a abreviação local consultou o PR 7 e o FIX-7. Os três valores vazios retornaram rc 1, com
  diagnóstico de busca inconclusiva, zero fetches, zero consultas e HEAD preservado.
- A jornada com fetch restrito encontrou a missão exata e avançou ao OID remoto. Com a base ocupada,
  a listagem mostrou a prova de ancestralidade e preservou os dois checkouts. A suíte também
  revalidou os controles de F1, R1, R2, R4, F2 e R6. Saídas em `/tmp/sdd-f3.NOPSdG/`.

## Conserto da REVIEW r4 — R7

- `7780ce59` · `cmd_close` exige correspondência exata para o nome datado, no checkout ou no
  OID buscado. Falha ou ausência de upstream e ausência na árvore buscada pedem o nome completo
  antes de PR e Jira. O slug sem data continua em `resolve_mission`.
- Em `81563a66`, cinco casos de fallback consultaram o PR 7 e o Jira da vizinha. No teste focado,
  as cinco recusas e os diagnósticos de dois controles reprovaram antes de mudar o runner.
  No SHA funcional, os cinco casos retornaram rc 1, pediram o nome completo, preservaram HEAD
  e fizeram zero consultas. A seleção exata com fetch restrito consultou PR 8 e FIX-8.
- Os retestes de `40-review-r4.md` seguiram o escopo decidido em 2026-12-29. Nos casos de ref de
  mescla com quebra de linha, caminho literal de remoto truncado e troca de upstream durante a
  busca, houve rc 1, um fetch, zero consultas a PR e Jira e HEAD preservado. Com a base ocupada,
  os controles com configuração normal e refspec restrito listaram a prova. Nos dois casos
  anômalos, a prova ficou ausente. Os quatro casos preservaram os HEADs.
- Sete sabotagens da busca falharam nas asserções esperadas. O controle passou com o mesmo teto
  de 100 s, grupo de processos próprio e 2 GiB de memória virtual por processo. O ShellCheck
  passou e as 36 âncoras do TODO ficaram no alvo.
- Saídas em `/tmp/sdd-r7.hxu0tK/`, especialmente `focused-red.log`, `replay-verdict.log`,
  `check-r7.log`, `sabotage.log` e `suite-final.log`.

## Retorno da QA — F4

- `c056deb8` · `cmd_close` trata toda entrada que começa com dígito como tentativa de
  informar um ID. A gramática de missão já existente recusa a entrada incompleta antes do fetch
  ou da busca local. Slugs que começam com número também exigem o ID completo.
- Na base `d1a692e80529f373f538e1c79ce98df7b39c8c32`, `nice -n 10 timeout 40 bash /tmp/sdd-f4.08v54U/close-incomplete-date.sh`
  reproduziu o defeito com rc 1. A data isolada e a data seguida de hífen consultaram o PR 7
  e o FIX-7. Na árvore funcional, a mesma reprodução retornou rc 0. As três entradas datadas
  incompletas foram recusadas com pedido do nome completo, zero consultas e HEAD preservado.
  O ID local completo e o slug `neighbor` consultaram apenas o PR 7 e o FIX-7.
- Na célula F4, o teste novo tornou o resultado `1 0 1 1 1` antes do conserto e
  `0 1 1 1 1` depois. Os quatro casos de data parcial, entre eles um único dígito,
  preservaram o HEAD e passaram a retornar rc 1 sem consultar PR ou Jira. A célula confirmou
  também a seleção exata na base obtida e a listagem com a base ocupada.
- Saídas em `/tmp/sdd-f4.08v54U/`, incluindo `baseline.log`, `gates-red-isolated.log`,
  `gates-green.log`, `repro-red.log`, `repro-green.log` e `suite-final.log`.

## Recuperação do TEST_CMD após a REVIEW r6

- `2c643c93` · A fixture de `tests/check-health.sh` consulta `/proc/self/fd`. O `find` lê os
  descritores que herdou, incluindo um slot que vaze. A comparação exige as mesmas
  etapas, tentativas, saídas e códigos de retorno nas duas execuções.
- O log do gate `gate-review-test-20261229-113222-98Sy6o.log` registrou um `ENOENT` em
  `/proc/<pid>/fd/4` na comparação de saída. Na abertura desta sessão, `nice -n 10 tests/run-all.sh`
  em `019b9eed16280b39af3459656fa0f54ca6eaa10b` passou em 23 etapas com a árvore limpa.
  Um ensaio com descritores transitórios reproduziu o `ENOENT` com rc 1
  inspecionando o processo pai. Com a leitura dos próprios descritores, passou em 100 leituras.
  O controle contou zero slots sem herança e um com o slot aberto. Saídas em `/tmp/sdd-l8b-fd.leaYHj/`.
- `SUITE_ROOT="$PWD" nice -n 10 timeout -k 5 120 bash /tmp/sdd-l8b-exec-suite.ortw2C/check-pool-output.sh "$PWD"`
  retornou rc 0 em quatro asserções, incluindo a comparação de saída e a checagem de slots.
  O recorte executou a fixture na árvore do conserto antes do commit.
- Em `2c643c93c0840e50b490f28e62ccbacfa6dc8751`, a primeira chamada de `nice -n 10 tests/run-all.sh`
  passou na comparação serial e paralela e retornou rc 1 por três asserções do worker. A espera pela marca de início
  em `check-worker-ahead.py` falhou em dois diagnósticos. `check-worker-headless.py` excedeu
  270 s aguardando o planner com EXEC1 retido. O reteste
  `nice -n 10 timeout -k 5 240 python3 tests/check-worker-ahead.py "$PWD"` retornou rc 0.
- A repetição de `nice -n 10 tests/run-all.sh` no mesmo SHA retornou rc 0 e `suite green`
  em 23 etapas, com 1.080 âncoras de mutação válidas. Saídas em `/tmp/sdd-l8b-exec-suite.ortw2C/`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Dezessete Checks executáveis e os SHAs funcionais. |
| `TODO.md` | Marcadores de resolução conferidos por título. |
| `anatomy-proposal.md` | Texto para DOCS encaminhar à publicação da rule protegida. |

Os 13 títulos retornaram `resolved` na árvore corrente e na simulação de remoção autorizada.
A receita do planner conferiu a ancestralidade, o marcador no título exato, o recibo e o Check da linha.
Os controles de I6 recusaram remoção sem recibo, marcador no vizinho, SHA inexistente, conserto fora da história
e reabertura sem resolução.

| Incremento | Título literal | Conserto | Recibo | Check funcional |
|---|---|---|---|---|
| I6 | O EXEC Codex não consegue repetir o TEST_CMD que usa loopback | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I3 | O `sdd preflight` trava o relançamento de uma missão que já rodou fases | `e675830a` | `c146cd99` | `0 1 0 1` |
| I4 | O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão | `1320e41c` | `66b1ba4a` | `0 1` |
| I5 | O `sdd close` não lista as resoluções quando a base mora noutro worktree | `341938bf` | `d263afe6` | `0 1` |
| I3 | Campanha em Codex acumula cópias de agente defasadas sem aviso | `e675830a` | `c146cd99` | `0 1 0 1` |
| I6 | Ninguém confere de tempos em tempos se o que usamos de terceiros tem versão nova | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I1 | O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora | `1ad2a1ff` | `1b9be41a` | `0 1` |
| I1 | O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo | `1ad2a1ff` | `1b9be41a` | `0 1` |
| I2 | O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca | `8f0dc94e` | `ee494534` | `0 1` |
| I2 | Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê | `8f0dc94e` | `ee494534` | `0 1` |
| I6 | O teste de autocontenção lê "só os três arquivos", e a sessão nova acusa o que o kit já garante | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I6 | A nota de sabotagem de um `R<n>` de segredo repete o literal que ele tirou | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |
| I6 | O exemplo de F no chapéu de QA passa no lint e falha ao executar o Check | `6e18dadf` | `ee8df1e0` | `0 1 0 1` |

## Boot da próxima fase

Ao retomar o gate após a REVIEW r6, consulte **Recuperação do TEST_CMD após a REVIEW r6**
para o escopo da mudança e a evidência da suíte no commit da fixture.

Em QA, comece por **Retorno da QA — F4** e pela célula F4 de `checkpoint.md`.
Na raiz do checkout, execute a célula e espere `0 1 1 1 1`. Repita o script da seção F4 de
`30-handoff-qa.md` no novo SHA, conferindo as recusas, o ID completo local e o slug `neighbor`.
A fixture da célula também cobre fragmentos da data e a listagem com a base ocupada.
Registre no handoff de QA o resultado e o SHA avaliado.

Em seguida, leia **Conserto da REVIEW r4 — R7** neste arquivo e a célula R7 de `checkpoint.md`.
Execute a célula na raiz do checkout e confirme `0 1 1 1 1`. A fixture em
`tests/check-gates.sh` prepara os repositórios e stubs locais. Confira rc 1, pedido do nome
completo, HEAD preservado e zero consultas a PR ou Jira nos cinco casos de abreviação datada.
Confirme a correspondência exata local, a seleção do PR 8 e do FIX-8 com fetch restrito e
a resolução local do slug sem data.

Com a base ocupada, confirme que o refspec restrito ainda permite listar a prova e compare
branch, HEAD, índice e árvore dos dois checkouts. Para as anomalias da r4, use as entradas da
seção **Achado 1 — procedência dos valores da base** de `40-review-r4.md` com o contrato
de R7 descrito acima. Os casos em que o destino buscado não tem a missão exata devem parar
sem consultar a vizinha. A listagem em condições anômalas pode omitir a prova e só consulta
o estado. Registre o resultado e o `qa_tested_head` em `30-handoff-qa.md`.

Em REVIEW, confira a classificação de F4 e os controles de R4, R6 e F3. Em DOCS, encaminhe a proposta de
anatomia em `45-docs.md` e registre a medição em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Nenhuma decisão em aberto para o EXEC.

## Riscos e não-feitos

- Valores Git com quebra de linha e troca de upstream durante a execução podem levar a busca a
  outra base. A seleção de nome datado exige o ID exato. Com a base ocupada, a listagem pode
  ler do commit errado nessas condições e apenas informa os achados.
- Uma regressão de socket pode aparecer só no gate do último incremento com `CODEX_TEST_LOOPBACK=on`.
- Cabeçalhos de hunk sugerem o local da reincidência. Confirme a parte nos dois commits.
- A conferência real de versões continua no fluxo do operador. O lembrete apenas consulta o histórico do kit.
- A repetição da suíte em um clone sob `/tmp` reprovou o controle do ledger que exige um caminho fora dos diretórios temporários e dois probes do worker que tentaram gravar em `/var/tmp`, onde o sandbox só permite leitura. O replay isolado dos Checks usa um clone sob a área ignorada do checkout.
- A mutação integral fica para o fim da campanha. Nesta fase foram conferidas as 1.080 âncoras de mutação.
- A remoção dos itens do TODO segue a prova pós-integração da ADR 0025.
- Na fixture, `realpath -e` excedeu 3 s ao seguir um link que acrescentava um componente ao
  próprio destino. O caso foi isolado na árvore histórica para o teste de R5. A medição da
  árvore de trabalho continua a usar `realpath`. O ensaio foi sintético, sem ocorrência confirmada
  em projeto real.

## Achados fora de escopo

- Falhas intermitentes nas jornadas de planejamento do worker → `TODO.md`, fila em **Custo e escala**.
- A divergência entre o quadro PLAN-AUTO e o extrato de aceite segue no `TODO.md`, no item
  **O aceite deixa as medições do PLAN-AUTO com status de rascunho**, registrado pela REVIEW r1.
