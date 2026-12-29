---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 7
status: done
sessao: 01a2c26f-dd3e-7941-b999-9622a71d1d72
data: 2026-12-29 12:57
gate: "Em a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58, árvore limpa, TEST_CMD `tests/run-all.sh` executado com rc 0 e suite green em 23 etapas (/tmp/sdd-l8b-review-r7.tYO1Qk/suite.log). `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` executou 17 Checks com rc 0 (/tmp/sdd-l8b-review-r7.tYO1Qk/checks.log). R8 está pending porque a fixture aprovou a ausência de slots após uma falha na leitura com um slot herdado presente. Documentation e Overall B pelo recibo ausente na r6."
reviewed_head: a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58
---

# Review — rodada r7 — Runner, sensores e chapéus

## TL;DR

A r7 confirmou que a leitura dos próprios descritores remove a corrida do processo pai. Os 17 Checks e a suíte de 23 etapas passaram. Um MEDIUM reproduzido virou R8, pois uma falha de leitura mascarou um slot herdado. Documentation e Overall ficaram em B.

## Nota da rodada

### Escopo e medições

Skill `codereview` 2.30.6 com `base=559baaef790c46ec399009060047b81dcba4cb6f` e HEAD `a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58`.
O intervalo tem quatro commits. A revisão textual cobriu sete arquivos, com 364 linhas
adicionadas e 43 removidas. As notas de execução serviram pelo recorte em linha do boot.
A varredura, a seleção de unidades e a análise textual excluíram o arquivo de notas.

| Commit | Mudança conferida |
|---|---|
| `019b9eed` | Publica a r6 e o achado de auditoria. Os 17 registros do relatório coincidem com o log original do sensor. |
| `2c643c93` | Troca o alvo da leitura de descritores no stub da fixture do pool. |
| `d64fa745` | Registra o ensaio da fixture e a intermitência do worker. A catraca mede 38 itens, confirmados por `bash tests/check-todo.sh --count TODO.md`. |
| `a529dd7c` | Renova o recibo de QA. O diff de `bin`, `tests` e `docs/pipeline.md` desde o SHA testado em QA ficou vazio. |

`nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` executou em `a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58` e retornou rc 0.
O checkpoint não opta pelo reúso de Checks. `verified_inputs` ficou vazio após a inspeção das 17 células.
Os comandos carregam configuração, fixtures, histórico e ferramentas externas aos scripts de entrada.
A saída está em `/tmp/sdd-l8b-review-r7.tYO1Qk/checks.log`.

| Check | Decisão | Resultado e motivo |
|---|---|---|
| I1 | Executado | `0 1`, sem declaração de insumos para reúso. |
| I2 | Executado | `0 1`, sem declaração de insumos para reúso. |
| I3 | Executado | `0 1 0 1`, sem declaração de insumos para reúso. |
| I4 | Executado | `0 1`, sem declaração de insumos para reúso. |
| I5 | Executado | `0 1`, sem declaração de insumos para reúso. |
| I6 | Executado | `0 1 0 1`, sem declaração de insumos para reúso. |
| F1, R5 | Executados | `0 1 1` cada, sem declaração de insumos para reúso. |
| R1, R2, F2, F3 | Executados | `0 1 1 1` cada, sem declaração de insumos para reúso. |
| R3 | Executado | `0 1 0 1`, sem declaração de insumos para reúso. |
| R4 | Executado | `0 1 1 1 1 1`, sem declaração de insumos para reúso. |
| R6, R7, F4 | Executados | `0 1 1 1 1` cada, sem declaração de insumos para reúso. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R7","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F4","head":"a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58","round":7,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

O `TEST_CMD` configurado, `tests/run-all.sh`, executou em `a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58`, com a árvore limpa, rc 0
e `suite green` em 23 etapas. A suíte de QA foi executada em `d64fa745`. A divergência de SHA
impediu o reúso. Os recibos desta rodada estão em `/tmp/sdd-l8b-review-r7.tYO1Qk/suite.log` e `/tmp/sdd-l8b-review-r7.tYO1Qk/suite.rc`.

### Riscos ligados aos Checks

`nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --risks docs/handoffs/20261228-l8b-runner-sensores-e-chapeus`
retornou rc 0. Confrontei `01-plano.md:304–317` com os Checks executados e com a relação
de asserções da r6. O único sensor executável alterado no delta é `tests/check-health.sh`,
no trecho do pool. As asserções citadas na r6 para os riscos de I1–I6 estão fora desse trecho.

- **I1, linhas 304–305.** O grupo de âncoras distingue caminho ausente de objeto histórico
  ilegível e mede a perda de âncora nova, inclusive com marcador de resolução. R3 e R5
  conservam os controles para links internos e cadeias de links.
- **I2, linhas 306–307.** O grupo de descarte conserva a recusa da ordem inversa e da mescla
  real. A célula exige uma marca ancorada. A regra de usar saída sem cor e IDs distintos
  continua a cargo da elaboração dos Checks.
- **I3, linhas 308–311.** Os grupos do preflight e do worker distinguem identidade, fase da
  própria missão, cópias de agentes e lançamento selecionado. O controle recusa a revisão
  de árvore suja e mantém o gate vermelho após encerrar o fix quando a segunda falha
  permanece. A prova integrada de campanha continua registrada como aberta.
- **I4, linha 312.** O grupo de aceite mede os dois ADRs, o conjunto exato de arquivos e as
  recusas sem selo nem alterações de HEAD ou blobs quando há vínculo ou escopo inválido.
- **I5, linha 313.** O grupo de fechamento mede as duas provas de integração e recusa o uso
  de cache após fetch falho. A QA refez a listagem com base ocupada. A decisão de R7 cobre
  a configuração com quebra de linha e a troca de upstream durante o comando.
- **I6, linhas 314–317.** O Check mede a indicação igual para os três chapéus, zero suítes
  intermediárias e o aviso de conferência sem rede no prazo ou com referência inconclusiva,
  preservando rc. As instruções dos chapéus cobrem a confirmação dos hunks e a nota sem
  segredo. O risco de regressão de socket até o último gate continua aceito. R8 incide
  sobre a asserção de slots do pool, que também é executada pelo health.

### Secrets Detection

| Scanner | Ocorrências | Resultado |
|---|---:|---|
| `regex` e `gitleaks` | 0 | `PASS`, sete arquivos e 364 linhas adicionadas, zero erros. |

Comando `git diff 559baaef790c46ec399009060047b81dcba4cb6f...HEAD --unified=0 -- . ':(exclude,glob)**/checkpoint-notas.md' | bash /home/joruge/.agents/skills/codereview/scripts/scan_secrets.sh`.
Recibo em `/tmp/sdd-l8b-review-r7.tYO1Qk/secrets.json`.

### Cobertura e sincronização

- `tests/check-health.sh:2151` e `tests/check-health.sh:2246`. A suíte roda a fixture de
  comparação serial e paralela e a asserção de ausência de slots. A falha injetada ao
  ler o próprio processo, mesmo com slot herdado, revelou R8.
- `20-handoff-exec.md` e `30-handoff-qa.md`. Os recibos localizados confirmaram o ensaio da
  fixture, a suíte final e o reteste dos caminhos de fechamento. A intermitência do worker
  tem registro próprio. O reteste independente saiu em `/tmp/sdd-l8b-review-r7.tYO1Qk/replay-qa.log`.
- `40-review-r6.md:71–89` e `tests/health-baseline.txt:26` contêm dados lidos pelo
  pipeline. A conferência direta comparou 17 registros com o log original e 38 itens
  medidos com o valor da catraca. Recibos em `/tmp/sdd-l8b-review-r7.tYO1Qk/auditoria-r6.log` e
  `/tmp/sdd-l8b-review-r7.tYO1Qk/revisao-estatica.log`.
- O diff executável troca um argumento de `find` e preserva o fluxo de dados. Nenhuma
  assinatura ou nome exportado mudou. A verificação de código sem uso ficou restrita ao
  delta da fixture. Comandos e referências do trecho em `/tmp/sdd-l8b-review-r7.tYO1Qk/revisao-estatica.log`.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A fixture concentra a leitura no próprio processo do find e mantém o mesmo produtor e consumidor do registro de slots. |
| Type Safety | A | Os controles de leitura válida devolveram contagens inteiras de zero ou um, compatíveis com o campo lido pela asserção. |
| Error Handling | A | A leitura no próprio processo eliminou o ENOENT medido. O falso verde sob falha de leitura está registrado no R8 pela regra de sensores. |
| Security | A | A mudança consulta os descritores do próprio processo. A varredura do delta retornou zero ocorrências e os controles de seleção limitaram as consultas à missão certa. |
| Performance | A | A expressão usa a mesma quantidade de processos e cem leituras no processo leitor terminaram sem erro. |
| Test Coverage | A | Os 17 Checks, as 23 etapas da suíte, as jornadas de QA e o controle com slot herdado passaram conforme suas expectativas. R8 exige o controle de falha de leitura. |
| Documentation | B | Os recibos do EXEC e da QA correspondem às medições registradas. A alegação de busca sem ocorrências da r6 continua sem recibo identificável. |
| **Overall** | **B** | O conserto da corrida foi confirmado. A leitura inconclusiva que aprova a asserção exige R8 e o histórico ainda carrega a lacuna de auditoria. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A contagem pode registrar zero slots e aprovar a asserção quando o leitor de descritores falha. | `tests/check-health.sh:2151` |
| 2 | MEDIUM | A r6 registrou zero referências à redação antiga sem publicar padrões, recorte e saída da busca. | `40-review-r6.md:156` |

**Achado 1, passe 6.11.** Em `a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58`, executei
`timeout -k 5 370 bash /tmp/sdd-l8b-review-r7.tYO1Qk/replay-slot.sh` na raiz do checkout. O recorte da fixture
está em `/tmp/sdd-l8b-review-r7.tYO1Qk/pool-fixture.sh`. O controle sem vazamento retornou rc 0. Com um
arquivo `slot.review` aberto no descritor herdado, a asserção de slots falhou com rc 1 e
contagem 1. Mantive o slot aberto e injetei rc 1 com stderr ao chamar `find /proc/self/fd`.
O stub registra o zero de `grep -c` em um `printf` que perde o rc de `find`. A fixture
imprimiu a aprovação da asserção e retornou rc 0, com 102 falhas de leitura registradas.
O esperado é a fixture recusar a medição inconclusiva. A comparação entre saídas tampouco
distingue a falha quando os dois lados recebem o mesmo stderr. A prova está em
`/tmp/sdd-l8b-review-r7.tYO1Qk/replay-slot.log` e nas saídas por cenário no mesmo diretório. A r6 avaliou uma
árvore sem a troca do alvo de leitura. O delta corrige a corrida de descritores do pai e traz
uma leitura cujo insucesso ainda rende a mesma contagem que uma ausência comprovada. O sensor
precisa distinguir esses estados para continuar sendo uma prova de ausência de slots.

**Achado 2, evidência de comportamento.** A r6 deixou aberto o achado de auditoria da r5 e publicou outra alegação do
mesmo tipo. O inventário do diretório citado e as referências no relatório estão em
`/tmp/sdd-l8b-review-r7.tYO1Qk/auditoria-r6.log`. Os 17 recibos de Check e a saída da varredura de segredos
foram localizados. O recibo da busca por redação antiga não foi identificado. A lacuna
persiste pelo mesmo motivo e mantém Documentation em B. É o mesmo item aberto em
`TODO.md`, com a ocorrência anterior atribuída à mesma missão.

## Incrementos de conserto (R<n>)

R8 exige um teste de regressão para a falha de leitura. O teste deve distinguir uma inspeção bem-sucedida sem slots, uma inspeção que detecta slot herdado e uma inspeção que falha. O Check cobra também as duas asserções existentes sobre a comparação serial e paralela e os descritores herdados. Na suíte deste SHA, essas asserções ocorreram uma vez cada. A nova marca ocorreu zero vezes. A leitura dessas marcas e do rc da etapa dá `0 0 1 1`.

## O que virou incremento

O checkpoint recebeu a linha abaixo.

| R8 | Distinguir falha na leitura dos descritores de zero slots herdados na fixture do pool (achado 1 da r7) | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    surface: the slot probe distinguishes failed reads from no inherited slots$' <<< "$o"); b=$(grep -c '^  ok    surface: beside others a step has a state directory of its own, one job, no slot, and SIGINT as it was$' <<< "$o"); c=$(grep -c '^  ok    surface: side by side the suite prints what it prints one at a time, with the same steps and rc$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | pending | — |

R7 (`7780ce59`) e F4 (`c056deb8`) continuam verificados. Cada Check deu `0 1 1 1 1`.
`timeout -k 5 420 bash /tmp/sdd-l8b-review-r7.tYO1Qk/replay-qa/replay-close.sh` retornou rc 0. A seleção exata
e as recusas sem consulta à missão vizinha passaram. Os controles da listagem conservaram
a prova e os dois HEADs. Os dois scripts referentes às anomalias de R7 retornaram rc 1
sob suas expectativas antigas. O comparador verificou as recusas aprovadas em R7.

## O que foi refutado

- A hipótese de que a mudança para `/proc/self/fd` impede medir slots herdados caiu
  com o controle que detectou um slot e reprovou. No ensaio independente, `timeout -k 2 20
  python3 /tmp/sdd-l8b-review-r7.tYO1Qk/probe-fd-race.py self` fez cem leituras com um slot cada e stderr vazio,
  rc 0. O ensaio com argumento `parent` encontrou `ENOENT` na terceira leitura, rc 1.
  Recibos em `/tmp/sdd-l8b-review-r7.tYO1Qk/fd-self.log` e `/tmp/sdd-l8b-review-r7.tYO1Qk/fd-parent.log`.
- A eventual atribuição da intermitência do worker à troca de alvo do `find` fica sem
  suporte no delta. O recibo da primeira suíte em `2c643c93` registra a fixture verde e
  as falhas nas esperas do worker. O teste isolado e a repetição integral passaram nesse SHA.
  Nesta rodada o `TEST_CMD` também passou. A ocorrência histórica fica no item aberto.

## Achados fora de escopo

- **A revisão registra busca de referências sem recibo verificável** permanece em
  `TODO.md`. O formato de recorrência guarda uma entrada por projeto e missão. A
  ocorrência de `40-review-r6.md:156` foi registrada acima.
- **As jornadas de planejamento do worker reprovam de forma intermitente na suíte**
  está em `TODO.md`, com os recibos de `20-handoff-exec.md`.
- **O `sdd close` atribui à base a prova de um commit de outra ref** continua no registro
  decidido após o limite aceito em `559baaef`.

## Pendências / Decisions for a Human

Nenhuma pendência para este delta. Uma eventual reabertura da decisão de I5 cabe ao dono.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R8 cobra prova de que a falha de leitura invalida a medição de slots.
- O registro aberto de auditoria pede recibo das buscas de referências.

**Deferred (form)**

Nenhum.

**Outside scope (tracker)**

O recibo da busca de referências e a intermitência do worker permanecem nos itens abertos.

_Custo da rodada. Um verificador gpt-6.1-terra, três chamadas e 138 unidades lidas. Quatro arquivos ficaram na verificação de prosa. O relatório r6 e a catraca passaram pela leitura de dados do gate. Uma fixture executável revisada na sessão principal._
