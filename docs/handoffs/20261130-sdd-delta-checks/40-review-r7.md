---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 7
status: done
sessao: 01a25335-1abf-7c71-92fa-64c334e2ea9a
data: 2026-12-07 22:52
gate: No HEAD limpo `8b61a44f1e06b73697e161e6aac607a763d13568`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2396 s com dez Checks executados. `tests/run-all.sh` retornou 0 em 1386 s com 21 etapas e `suite green`. Error Handling ficou em B, com o mesmo conjunto de notas da r6. Platô em Error Handling. R8 está `pending`.
reviewed_head: 8b61a44f1e06b73697e161e6aac607a763d13568
---

# Review — rodada r7 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R7 corrigiu o falso erro de saúde para tabelas em blocos de código. Uma linha avulsa de Markdown ainda pode ocupar o lugar do R3 oficial ou ser contada como duplicata. O achado reproduzido gerou R8 `pending`. Os dez Checks e a suíte integral passaram no HEAD revisado. A nota geral ficou em **B**, com platô em `Error Handling`.

## Nota da rodada

A revisão delta usou `base=735655a3dc35c58555cec79862cb32551b4bf973`, confirmado por `bin/sdd review-base 20261130-sdd-delta-checks`. O intervalo tem três commits e seis caminhos. Examinei os dois testes, o checkpoint e os relatórios de EXEC e da r6. A verificação da skill cobriu 86 unidades em três documentos. O bloco de evidências da r6 passou também pela revisão dos registros lidos pelo sensor. Seus nove registros coincidem com a saída original do replay. Usei o extrato de notas fornecido no boot. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r6](40-review-r6.md)

No HEAD limpo `8b61a44f1e06b73697e161e6aac607a763d13568`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2396 s com dez Checks executados. `tests/run-all.sh` retornou 0 em 1386 s com 21 etapas e `suite green`. Os comandos rodaram em paralelo. [Replay](/tmp/sdd-review-r7.2vR54JVO/checks.log) [Retorno e duração](/tmp/sdd-review-r7.2vR54JVO/checks.rc) [Suíte](/tmp/sdd-review-r7.2vR54JVO/suite.log) [Retorno e duração](/tmp/sdd-review-r7.2vR54JVO/suite.rc)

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
| R7 | `executed` | Sem declaração elegível. | `0 1 1 1` | `0 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"8b61a44f1e06b73697e161e6aac607a763d13568","round":7,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. Cotejei as sete mitigações das linhas 81–87 do plano com os Checks e com os cenários do handoff de QA. [Plano](01-plano.md#L77) · [QA](30-handoff-qa.md#L29)

| Vínculo | O que a evidência mede |
|---|---|
| I1 | A marca do autodiagnóstico depende da execução quando os insumos mudam ou a prova é insuficiente. Na QA, I2 e I3 reexecutaram por mudança compartilhada, e I6 reexecutou por prova insuficiente. O piloto real executou 9 de 10 Checks no seletivo, incluindo R1 e R2, com o mesmo veredito. [Piloto](record-I1.md) |
| I2 | A marca do runner exige três rodadas, vínculo ao verde original e reexecução por lacuna intermediária. No controle vermelho de I2, o replay registrou `pass` esperado, `different` observado e rc 1, com suíte integral rc 0. O Check do worker também exercita o produtor, o status e o recibo no SHA publicado e a recusa de status ou recibo de outro SHA. [Integração](record-I2.md) |
| I3 | A marca do runner exige uma chamada integral com prova válida e fallback quando divergem SHA, árvore, modo, comando, ferramenta ou prova do produtor. O piloto com seleção fixa mediu duas invocações contra uma. A marca do worker exige a execução integral própria de `review-ci` no SHA publicado. [Piloto](record-I3.md) |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 5 | 182 | 0 | 0 | PASS |

Os scanners regex e Gitleaks concluíram a varredura dos cinco caminhos inspecionados. [Saída JSON](/tmp/sdd-review-r7.2vR54JVO/secrets.json)

### Código, testes e documentação

O delta de código abre a opção interna `--rows` e muda a seleção usada pela regressão de saúde. Os dois scripts passaram em `bash -n`. As chamadas pelo arquivo e pelo stdin leem a mesma saída delimitada por tabulações. A célula segue como dado até a comparação literal. A combinação de um Bash e dois leitores AWK por sonda é limitada ao checkpoint ou à pequena fixture. A varredura de referências no delta confirmou uso da rota e de todas as variáveis acrescentadas. [Opção interna](../../../tests/check-checkpoint.sh#L4476) · [Sonda](../../../tests/check-health.sh#L192)

O handoff de EXEC registra a forma nova de leitura e os controles de R7. Os logs de suíte confirmam as 21 etapas e o veredito. A vinculação de cada saída ao comando, rc e SHA ainda depende da prosa do handoff, recorrência já registrada no backlog. [Handoff de EXEC](20-handoff-exec.md#L7) · [Backlog](../../../TODO.md#L261)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A rota interna reutiliza o leitor e os dois pontos de entrada usam a mesma extração. A seleção de R3 por tabela é o defeito registrado em Error Handling. |
| Type Safety | A | A linha mantém os campos tabulados, a célula é comparada como texto integral e a contagem de ocorrências é numérica. |
| Error Handling | B | A linha avulsa dispara rc 90 junto ao R3 real e produz verde quando a linha real falta na tabela. |
| Security | A | O leitor trata o Check como dado. A varredura do delta inspecionado retornou zero ocorrências e zero erros. |
| Performance | A | A leitura adicional se limita ao checkpoint e às entradas curtas das sondas. A suíte integral concluiu no HEAD revisado. |
| Test Coverage | A | R7 cobre os dois tipos de bloco de código, ausência e duplicata reais. Os Checks de I1–I3 conservaram as marcas dos cenários de seleção, prova e integração. |
| Documentation | B | Os logs históricos registram etapas e vereditos. O vínculo de cada execução ao comando, rc e SHA depende do handoff. |
| **Overall** | **B** | R7 fecha o caso dos blocos de código. R8 registra a divergência reproduzida na seleção de uma linha fora da tabela. |

`Error Handling`, `Documentation` e `Overall` mantêm B em relação à r6. A entrega `e20d2bb2` corrigiu a regressão original. O novo caso mantém o conjunto de notas. [REVIEW r6](40-review-r6.md)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A sonda de saúde de R3 aceita como incremento uma linha avulsa de Markdown com o identificador `R3` entre barras verticais. A presença dessa linha pode abortar um Check válido ou dar a marca de R3 após a remoção da linha real. | [check-health.sh:192](../../../tests/check-health.sh#L192) |
| 2 | LOW | Os dois logs de suíte do EXEC mostram etapas e resultado. O vínculo com o comando, rc e SHA está escrito no handoff. | [20-handoff-exec.md:7](20-handoff-exec.md#L7) |

Em cópia descartável, acrescentei abaixo de um parágrafo, com uma linha em branco de separação, uma única linha com os cinco campos de R3, sem cabeçalho nem separador. A cópia usa a célula exata do R3 e `pending` no quarto campo. Repeti o ensaio com a linha real e depois sem ela. Isolei o replay retirando apenas os outros IDs. A validação de forma retornou 0 nas duas cópias. [Roteiro de reprodução](/tmp/sdd-review-r7.2vR54JVO/repro-r8.sh) · [Saídas e retornos](/tmp/sdd-review-r7.2vR54JVO/repro-r8.log)

| Caso | Replay isolado de R3 | Saúde com leitor da r6, trecho de R3 | Saúde integral com leitor da r7 |
|---|---|---|---|
| R3 real e linha avulsa | rc 0, um R3 medido com saída `0 1` | rc 0 | rc 90, `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint` |
| Só a linha avulsa | rc 93, zero Checks `done` | rc 90 | rc 0, marca da regressão de R3 e `sdd health discriminates` |

A opção nova entrega também a linha avulsa. O consumidor conta toda ocorrência de `R3` na segunda coluna antes de verificar se veio da tabela. A contagem dá dois no primeiro caso e um no segundo. O achado incide na seleção introduzida para o teste de saúde. [Saída com R3 real](/tmp/sdd-review-r7.2vR54JVO/r8-with-real.full.log) · [Saída sem R3 real](/tmp/sdd-review-r7.2vR54JVO/r8-without-real.complete.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R8 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check requires an active increment table row$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); c=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); e=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c $e"` → `0 1 1 1 1` |

## O que virou incremento

- **R8** mede que a saúde aceita R3 com uma linha avulsa à parte e recusa o caso em que só essa linha resta. O Check conserva as marcas de R5 a R7. No checkout descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/isolated-r8.md --only R8` observou `0 0 1 1 1` e confirmou o vermelho com rc 0. [Saída do vermelho](/tmp/sdd-review-r7.2vR54JVO/r8-red.complete.log)
- **R7 da r6** foi entregue em `e20d2bb2`. A rodada mediu `0 1 1 1` para R7 no replay. Em uma cópia com os dois blocos, a saúde integral retornou 0. [Saúde integral](/tmp/sdd-review-r7.2vR54JVO/r7-with-blocks.complete.log)

```text
| R8 | Exigir que a sonda de saúde leia R3 na tabela de incrementos | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check requires an active increment table row$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); c=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); e=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c $e"` → `0 1 1 1 1` | pending | — |
```

## O que foi refutado

- **A correção ainda contaria os exemplos cercados ou indentados.** Acrescentei cada formato isolado e os dois juntos, sempre com a tabela real. Em cada caso, a validação contou dez linhas, o replay isolado executou um R3 com `0 1` e rc 0, e o trecho correspondente da saúde passou de rc 90 na r6 para 0 na r7. A suíte de saúde completa com os dois blocos também retornou 0. [Matriz pareada](/tmp/sdd-review-r7.2vR54JVO/repro-r7.log) · [Saúde integral com os dois blocos](/tmp/sdd-review-r7.2vR54JVO/r7-with-blocks.complete.log)
- **A correção aceita zero ou duas linhas reais para abrir espaço aos exemplos.** O teste recusou os dois casos com rc 90. Com a célula apontada a um validador ausente, a regressão perdeu só a marca de R5 entre R5–R7 e retornou 1 no trecho isolado. [Matriz pareada](/tmp/sdd-review-r7.2vR54JVO/repro-r7.log)

## Achados fora de escopo

- O achado 2 corresponde ao item aberto de rastreabilidade de EXEC. A entrada `RECURRED` já identifica este projeto e esta missão. O template do backlog conta uma entrada por projeto e missão. [Backlog](../../../TODO.md#L261) · [Suíte da base](/tmp/sdd-r7.EvWSENVZ/base.log) · [Suíte da entrega](/tmp/sdd-r7.EvWSENVZ/suite-final.log)

## Pendências / Decisions for a Human

A série atingiu um platô em `Error Handling`. Cabe ao dono decidir a retomada pelo R8, registrado como `pending`.

### Ações recomendadas

- **CRITICAL** — Nenhum achado.
- **HIGH** — Nenhum achado.
- **MEDIUM** — R8 registra o erro na escolha da linha de R3.
- **LOW** — A rastreabilidade do EXEC segue no item aberto do backlog.
- **Prosa de forma** — Nenhum achado.
- **Fora do escopo da verificação de prosa** — Nenhum achado adicional. A saída truncada da busca de referências do verificador foi complementada na sessão principal pelo cotejo dos nove registros da r6 com o replay.

_Custo da revisão. Skill `codereview` 2.30.1 conforme o caminho indicado no boot. A versão instalada 2.30.3 difere na linha de versão do contrato principal. Um verificador `gpt-6.1-terra` cobriu 86 unidades em três arquivos, com 101 chamadas declaradas. Os dois testes, a varredura de símbolos do delta e as reproduções foram analisados na sessão principal._
