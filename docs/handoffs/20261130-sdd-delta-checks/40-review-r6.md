---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 6
status: done
sessao: 01a252c9-b966-7f51-8320-d0e0c2ed2740
data: 2026-12-07 20:52
gate: No HEAD limpo `735655a3dc35c58555cec79862cb32551b4bf973`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2231 s com nove Checks executados. `tests/run-all.sh` retornou 0 em 1288 s com 21 etapas e `suite green`. Error Handling manteve B e atingiu o platô. R7 está `pending`.
reviewed_head: 735655a3dc35c58555cec79862cb32551b4bf973
---

# Review — rodada r6 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R6 corrigiu o cabeçalho compacto. O teste de saúde passou a confundir tabelas de exemplo em blocos de código com o Check real de R3. A regressão reproduzida gerou R7 `pending`. A nota geral ficou em **B** e a série atingiu um platô em `Error Handling`.

## Nota da rodada

A revisão delta usou `base=c11baef4f25214b12690b292258b3bb428832464`, confirmado por `bin/sdd review-base 20261130-sdd-delta-checks`. O intervalo tem três commits e cinco caminhos. Foram analisados quatro caminhos e 86 unidades de prosa. As notas de execução vieram do extrato fornecido no boot. [Plano](01-plano.md) · [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r5](40-review-r5.md)

No HEAD limpo `735655a3dc35c58555cec79862cb32551b4bf973`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2231 s com nove Checks executados. [Replay](/tmp/sdd-review-r6.qLt5Szvp/checks.log) · [Retorno e duração](/tmp/sdd-review-r6.qLt5Szvp/checks.rc)

| ID | Decisão | Motivo | Esperado | Observado | rc da célula |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R3 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R4 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R5 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R6 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"735655a3dc35c58555cec79862cb32551b4bf973","round":6,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

No mesmo HEAD, `tests/run-all.sh` retornou 0 em 1288 s com 21 etapas e `suite green`. [Suíte](/tmp/sdd-review-r6.qLt5Szvp/suite.log) · [Retorno e duração](/tmp/sdd-review-r6.qLt5Szvp/suite.rc)

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. Os sete vínculos do plano foram cotejados com as asserções que suas células exigem e com a evidência da QA.

- **I1** mede reexecução quando a declaração ou a igualdade dos insumos é insuficiente. O piloto exige economia em um Check real e preserva o veredito, com R1 e R2 executados e nove execuções de dez no modo seletivo. [QA](30-handoff-qa.md) · [Piloto I1](record-I1.md)
- **I2** mede a execução original em três rodadas e a reexecução quando falta uma passagem. A divergência registra ID, esperado, observado e retorno com a suíte concluída. O Check do worker mede `review-ci` independente e controles de `pr-ready` com status e recibo no SHA publicado e em SHA divergente. [QA](30-handoff-qa.md) · [Piloto I2](record-I2.md)
- **I3** observa o fallback quando a prova do produtor diverge quanto a SHA, árvore, comando ou contexto. O piloto com seleção fixa mediu duas invocações integrais contra uma. O Check do worker exige a execução integral adicional de `review-ci` no SHA publicado. [QA](30-handoff-qa.md) · [Piloto I3](record-I3.md)

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 4 | 169 | 0 | 0 | PASS |

A varredura usou os scanners regex e Gitleaks nos quatro caminhos analisados. [Saída JSON](/tmp/sdd-review-r6.qLt5Szvp/secrets.json)

### Código e testes

O delta de teste consiste em um leitor Bash/AWK e uma asserção de saúde. A varredura de símbolos confirmou que `review_r3_cell` é usado para o arquivo e para a entrada sintética. As duas variáveis produzidas pelas leituras alimentam as respectivas comparações. `bash -n tests/check-health.sh` retornou 0. [Teste de saúde](../../../tests/check-health.sh#L192)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A extração deixa as duas chamadas do leitor explícitas e mantém a comparação da célula inteira em um só ponto por chamada. |
| Type Safety | A | A célula lida e a expectativa permanecem texto com delimitadores protegidos, com a unicidade decidida por uma contagem numérica. |
| Error Handling | B | O leitor novo retorna 90 quando uma tabela citada parece duplicar R3, embora o replay reconheça uma única célula e passe. |
| Security | A | O leitor compara a célula como dado e a varredura do delta retornou zero ocorrências e zero erros. |
| Performance | A | A nova asserção usa um processo AWK sobre duas linhas em memória, além da leitura local que já existia. |
| Test Coverage | A | R6 prova a leitura do cabeçalho compacto e R5 acusa a célula histórica. Duplicata e ausência reais continuam reprovando nos controles isolados. |
| Documentation | B | Os arquivos das duas suítes históricas mostram as etapas e o veredito. A atribuição aos respectivos SHAs depende do handoff. |
| **Overall** | **B** | R6 encerra a divergência da r5 para o cabeçalho compacto. R7 registra a rejeição indevida de tabelas citadas. |

`Error Handling`, `Documentation` e `Overall` mantêm B em relação à r5. O commit de R6 corrige o caso original. O achado novo conserva o mesmo conjunto de notas. [REVIEW r5](40-review-r5.md)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O leitor de saúde conta uma tabela citada em bloco de código como segunda linha de R3 e interrompe o teste. | [check-health.sh:194](../../../tests/check-health.sh#L194) |
| 2 | LOW | A identificação dos SHAs das saídas de EXEC depende do handoff. O backlog já registra a recorrência nesta missão. | [20-handoff-exec.md:7](20-handoff-exec.md#L7) |

Em duas cópias do HEAD, mantive a tabela de incrementos e acrescentei ao final do checkpoint um exemplo com cabeçalho compacto, separador e cópia da linha R3. Na primeira, o exemplo estava em um bloco cercado por crases. Na segunda, usei quatro espaços de indentação. Em ambas, `bash tests/check-checkpoint.sh --check <checkpoint>` retornou 0 com nove linhas e `bash tests/check-checkpoint.sh --green <checkpoint>` mediu apenas um R3 com saída `0 1` e rc 0 no replay isolado. O isolamento removeu somente os outros incrementos executáveis. [Roteiro de reprodução](/tmp/sdd-review-r6.qLt5Szvp/quoted-table.sh) · [Saídas e retornos](/tmp/sdd-review-r6.qLt5Szvp/quoted-table.log)

No checkpoint completo de cada cópia, `bash tests/check-health.sh` retornou 90 com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. A execução com o leitor de `c11baef4` retornou 0 sobre os mesmos checkpoints. A expressão de R6 abre uma faixa para a tabela dentro do bloco de código e soma a linha citada ao R3 real. [Saída com bloco cercado](/tmp/sdd-review-r6.qLt5Szvp/fenced.quote.health-r6.log) · [Saída com bloco indentado](/tmp/sdd-review-r6.qLt5Szvp/indented.quote.health-r6.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R7 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); b=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); c=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` |

## O que virou incremento

- **R7** exige que o teste de saúde aceite o exemplo de cabeçalho compacto dentro de blocos de código cercados e indentados, com um único R3 ativo. O Check também exige as marcas de R6 e R5. Na cópia nominal, `bash tests/check-checkpoint.sh --red <checkpoint> --only R7` confirmou o vermelho de R7. A célula observou `0 0 1 1` e o sensor de vermelho retornou 0. [Roteiro](/tmp/sdd-review-r6.qLt5Szvp/r7-red.sh) · [Saída do vermelho](/tmp/sdd-review-r6.qLt5Szvp/r7.red.log)

- **R6 da r5** foi entregue em `12b1a93e`. Em cópia do HEAD, `|ID|` e o cabeçalho original passaram na validação, no replay isolado de R3 e na suíte de saúde. Com o leitor da r5, o mesmo cabeçalho compacto retorna 90. [Resultados dos controles](/tmp/sdd-review-r6.qLt5Szvp/controlled-replay.log)

```text
| R7 | Fazer o teste de saúde ignorar tabelas de exemplo em blocos de código do checkpoint | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); b=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); c=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | pending | — |
```

## O que foi refutado

- **O cabeçalho compacto ativo continuaria reprovando.** A cópia com o cabeçalho compacto manteve rc 0 e as quatro marcas de saúde esperadas. O replay isolado mediu `0 1` para R3. [Saúde](/tmp/sdd-review-r6.qLt5Szvp/full.compact-r6.health.log) · [Replay](/tmp/sdd-review-r6.qLt5Szvp/full.compact.replay.log)
- **A alteração de R6 deixaria escapar uma célula de R3 ausente, duplicada ou antiga.** Ausência e duplicata reais retornaram 90. A restauração da célula histórica `6ef290c9` retornou 1, com as marcas de R4 e R6 preservadas e sem a marca de R5. [Resultados dos controles](/tmp/sdd-review-r6.qLt5Szvp/controlled-replay.log)
- **O cabeçalho compacto impediria o catálogo de medir o mutante de contagem.** O comando `bash tests/check-mutation.sh --only HEALTH_todo_count_blind check-health.sh` aprovou o controle e detectou o mutante com o cabeçalho compacto. [Catálogo](/tmp/sdd-review-r6.qLt5Szvp/catalogue-compact.log)

## Achados fora de escopo

- O achado 2 corresponde ao item aberto sobre vínculo entre comando, SHA, retorno e saída no EXEC. A entrada `RECURRED` já registra `sdd_agents/20261130-sdd-delta-checks`. A gramática admite uma entrada por projeto e missão. [Backlog](../../../TODO.md#L261) · [Suíte histórica da base](/tmp/sdd-r6.zTnDfAOm/baseline.log) · [Suíte histórica da entrega](/tmp/sdd-r6.zTnDfAOm/suite.log)

## Pendências / Decisions for a Human

O conjunto de notas se manteve. O platô interrompe a série para o dono decidir sobre a retomada pelo R7.

### Ações recomendadas

- **CRITICAL e HIGH** — Nenhum achado.
- **MEDIUM** — R7 registra a divergência do leitor de saúde em blocos de código.
- **LOW** — A rastreabilidade histórica do EXEC segue no item aberto do backlog.

_Custo da revisão. A skill `codereview` foi lida na versão 2.30.1. A cópia instalada 2.30.3 difere somente na linha de versão do contrato principal. Dois verificadores `gpt-6.1-terra` cobriram 86 unidades em três documentos. Um agente do mesmo modelo examinou o teste de contrato. A reprodução, a classificação da regressão e a pesquisa de referências foram feitas na sessão principal._
