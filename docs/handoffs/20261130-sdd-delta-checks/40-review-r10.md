---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 10
status: done
sessao: 01a257bb-5ecb-7522-922a-8050884b922b
data: 2026-12-08 20:03
gate: No HEAD limpo `07c3f32d1f0e72ca247cd9c552284243bc515333`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2726 s e os 13 Checks executados passaram. `tests/run-all.sh` retornou 0 em 1345 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R11 `pending`. Documentation e Overall ficaram em B.
reviewed_head: 07c3f32d1f0e72ca247cd9c552284243bc515333
---

# Review — rodada r10 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R10 fechou os dois casos da r9. A sonda passou a perder R3 em uma tabela externa válida quando o item anterior termina em certos blocos sem parágrafo aberto. Registrei a regressão em R11. Os 13 Checks e as 21 etapas da suíte passaram. A nota geral ficou em **B**, com platô em `Error Handling`.

## Nota da rodada

A revisão aplicou `codereview base=40e552377d58ef9245d299cae88e9889a69e2316`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta contém três commits e oito caminhos. A análise examinou sete caminhos e usou a cauda fornecida no boot para as notas. A QA mediu o CLI e a integração no HEAD `331b09c0`. O replay desta rodada conferiu os Checks no HEAD acima. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r9](40-review-r9.md)

No HEAD limpo `07c3f32d1f0e72ca247cd9c552284243bc515333`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2726 s e os 13 Checks executados passaram. `tests/run-all.sh` retornou 0 em 1345 s nas 21 etapas, com `suite green`. Platô em Error Handling (B), com R11 `pending`. Documentation e Overall ficaram em B. Os comandos rodaram em paralelo. A etapa Codex campaign and planner registrou 3 casos `skipped`. [Replay](/tmp/sdd-review-r10.6AxQoXQl/checks.log) · [rc e duração dos Checks](/tmp/sdd-review-r10.6AxQoXQl/checks.rc) · [Suíte](/tmp/sdd-review-r10.6AxQoXQl/suite.log) · [rc e duração da suíte](/tmp/sdd-review-r10.6AxQoXQl/suite.rc)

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
| R8 | `executed` | Sem declaração elegível. | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R9 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R10 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R9","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R10","head":"07c3f32d1f0e72ca247cd9c552284243bc515333","round":10,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. Cotejei as sete mitigações com as células executadas e com os contrastes do handoff de QA. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito)

| Risco | Check | Propriedade medida |
|---|---|---|
| Viabilidade no par real | I1 | A célula exige a matriz seletiva verde. O piloto real mediu 9 execuções em 10 Checks com R1 e R2 executados e vereditos iguais. [Piloto](record-I1.md) |
| Insumo compartilhado ou incompleto | I1 | A marca exige replay quando a prova de insumos falha. A QA observou execução por mudança compartilhada e por prova insuficiente. |
| Origem perdida em reúso sucessivo | I2 | A marca do runner exige a origem da primeira rodada e a testemunha da reexecução quando falta a passagem intermediária. |
| Divergência de Check suprimida | I2 | A fixture contrapõe `pass` e `different`, com rc 1 agregado dos Checks e rc 0 da suíte. |
| Prova de integração de SHA diferente | I2 | A marca do worker exige status e recibo no SHA publicado e exercita a recusa de prova de outro SHA. |
| Identidade do resultado integral | I3 | A marca do runner exige o reúso válido e o fallback integral diante de divergência de SHA, árvore, modo, comando, ambiente ou prova. |
| Execução independente de integração | I3 | A marca do worker exige uma execução de `review-ci` no SHA publicado com prova de REVIEW disponível. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 243 | 0 | 0 | PASS |

A varredura regex e o Gitleaks rodaram sobre o recorte autorizado. [Resultado](/tmp/sdd-review-r10.6AxQoXQl/secrets.json)

### Código, testes e documentação

| Arquivo | Cobertura no delta |
|---|---|
| `tests/check-checkpoint.sh` | As duas marcas de R10 exercitam `--rows` por meio de `review_r3_cell`. O replay mediu também I1, que passa pelo leitor de linhas. O contraste de R11 mostrou uma fronteira de bloco que a matriz de R10 não exercita. |
| `tests/check-health.sh` | A execução retorna o rc da sonda e conta separadamente suas duas marcas. Os controles variam a linha em branco, o título, o dado sem barra inicial e a linha de hífens depois de R3. |
| `tests/health-baseline.txt` e `TODO.md` | R3 mediu a concordância do baseline com 72 achados. As 72 âncoras passaram. A redação da r9 ficou obsoleta como item aberto após a edição do handoff. |
| `20-handoff-exec.md` e `checkpoint.md` | A árvore salva coincide com a de `f1c35db7`. O log confirma o Check `0 1 1` e a suíte da entrega em 1794 s. A verificação de prosa cobriu 17 unidades, incluindo o backlog. |
| `40-review-r9.md` | Conferi o bloco consumido pelo leitor. Os 12 registros coincidem com a saída do replay da r9. [Replay da r9](/tmp/sdd-review-r9.Mhs0kCnK/checks.log) |

`bash -n` e `shellcheck -S warning` 0.10.0 passaram nos dois scripts. A varredura em linha encontrou uso para `track_lazy_list`, `table_body`, `REVIEW_R3_LAZY` e `REVIEW_R3_BARE_ROW`. As chamadas de `markdown_continuation` e `markdown_example` que omitem os novos argumentos preservam o comportamento anterior, pois esses parâmetros começam vazios no AWK. O caminho `--rows` emite a célula como texto. A classificação usa as linhas que o leitor já carrega. [Leitor](../../../tests/check-checkpoint.sh#L1284) · [Sonda](../../../tests/check-health.sh#L276)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta reaproveita o leitor e suas rotinas de continuação. A varredura dos símbolos alterados encontrou os usos correspondentes. |
| Type Safety | A | Os flags do AWK recebem valores booleanos ou ficam vazios nos consumidores legados. A sonda compara a célula completa como texto. |
| Error Handling | B | O leitor perdeu uma R3 válida após um item que termina em citação sem parágrafo ou em bloco HTML. A sonda emite rc 90 nesses casos. |
| Security | A | A seleção lê as células como dados. A varredura de sete arquivos encontrou zero ocorrências e zero erros. |
| Performance | A | O ramo novo usa as linhas e a margem já carregadas. O caminho de seleção executa zero células. |
| Test Coverage | A | I1 a R10 passaram. Os dois contrastes da r9 foram confirmados com controles positivos e negativos. R11 descreve a observação adicional que falta. |
| Documentation | B | No HEAD revisado, o backlog ainda descrevia como vigente a generalização do TL;DR anterior ao ajuste de `07c3f32d`. |
| **Overall** | **B** | `f1c35db7` fechou os dois casos da r9. A nova perda de uma célula válida mantém Error Handling em B. |

As letras coincidem com as da r9. [Notas da r9](40-review-r9.md#overall-grade)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A nova decisão de continuação trata uma tabela externa como continuação do item quando o item termina em citação com título, citação vazia, citação com linha temática ou bloco HTML com `<hr>`. A base emitia a célula válida. O HEAD omite a única R3 e a saúde retorna rc 90. | [check-checkpoint.sh:1388](../../../tests/check-checkpoint.sh#L1388) |
| 2 | LOW | O backlog ainda registra como vigente a generalização do TL;DR de R9. `07c3f32d` restringiu a descrição de R9 à tabela completa e registrou o contraste de R10. | [TODO.md:255](../../../TODO.md#L255) · [EXEC:18](20-handoff-exec.md#L18) |

Renderizei as mesmas linhas com `markdown-it-py` 3.0.0, CommonMark com a extensão de tabelas. Comparei a contagem de R3 em células HTML com `--rows` na base e no HEAD. Em cópia descartável, substituí a posição da R3 no checkpoint por cada fixture e rodei `--check` e o teste de saúde. O controle após `10. > Exemplo` mantém as linhas como parágrafo da citação. Na variante mínima, `10. > ## Exemplo` vem imediatamente antes do cabeçalho original, do separador e da linha R3. As três linhas da tabela começam na coluna 1. [Roteiro de leitura](/tmp/sdd-review-r10.6AxQoXQl/rows.py) · [Matriz de leitura](/tmp/sdd-review-r10.6AxQoXQl/rows.log) · [Roteiro da saúde](/tmp/sdd-review-r10.6AxQoXQl/health.py) · [Matriz da saúde](/tmp/sdd-review-r10.6AxQoXQl/health.log)

| Entrada antes da tabela externa ou variante | R3 em tabela renderizada | `--rows` base | `--rows` HEAD | rc `--check` | rc saúde |
|---|---|---|---|---|---|
| Tabela externa sem item | 1 | 1 | 1 | 0 | 0 |
| `10. Exemplo` sem linha em branco | 0 | 1 | 0 | 0 | 90 |
| `10. Exemplo` com linha em branco | 1 | 1 | 1 | 0 | 0 |
| `10. ## Exemplo` | 1 | 1 | 1 | 0 | 0 |
| `10. > Exemplo` | 0 | 1 | 0 | 0 | 90 |
| `10. > ## Exemplo` | 1 | 1 | 0 | 0 | 90 |
| `10. >` | 1 | 1 | 0 | 0 | 90 |
| `10. > ---` | 1 | 1 | 0 | 0 | 90 |
| `10. <hr>` | 1 | 1 | 0 | 0 | 90 |
| Tabela dentro do item com hífens após R3 | 1 | 0 | 1 | 0 | 0 |

No achado 1, `--rows` encerrou com rc 0 e nenhuma R3. A sonda emitiu `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. A nova decisão de continuação aproveita o estado de parágrafo que também é marcado para as linhas com `>` e `<hr>` no fim do item. [HTML após título citado](/tmp/sdd-review-r10.6AxQoXQl/quote_atx_in_list.html) · [Saúde após título citado](/tmp/sdd-review-r10.6AxQoXQl/quote_atx_in_list.health) · [Saúde após bloco HTML](/tmp/sdd-review-r10.6AxQoXQl/html_block_in_list.health)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R11 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` |

## O que virou incremento

- **R11** exige que a sonda devolva a célula exata e única de R3 nas tabelas externas válidas da matriz e preserve o caso em que a citação tem parágrafo ativo. As duas marcas de R10 continuam obrigatórias. Em cópia descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R11` retornou 0 com `0 0 1 1` observado e `0 1 1 1` esperado. [Vermelho](/tmp/sdd-review-r10.6AxQoXQl/r11-red.log)
- **R10 da r9** foi entregue em `f1c35db7`. O replay mediu `0 1 1`. A reprodução confirmou que o HEAD descarta a cópia isolada em parágrafo e mantém uma R3 quando a célula real está presente. Confirmou também a leitura de R3 antes dos hífens na tabela recuada. [Replay](/tmp/sdd-review-r10.6AxQoXQl/checks.log) · [Contrastes](/tmp/sdd-review-r10.6AxQoXQl/rows.log)

```text
| R11 | Preservar a tabela externa de R3 quando o item anterior termina em bloco sem parágrafo aberto | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check reads tables after non-paragraph list blocks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | pending | — |
```

## O que foi refutado

- O verificador apontou falta de evidência para os parâmetros das sabotagens. O executável de entrada usado pelo catálogo chama `ulimit -v 524288` e `timeout -k 3 20` sem `--foreground`. Os 23 resultados e os dois controles estão no registro que o handoff cita. O controle local da mesma chamada observou 524288 KiB e grupos de processos distintos. [Controle](/tmp/sdd-review-r10.6AxQoXQl/limites.log) · [Wrapper](/tmp/sdd-r10.guLejw/sabotage.py) · [Registro](/tmp/sdd-r10.guLejw/sabotage.log)

## Achados fora de escopo

- O item de prosa da r9 recebeu `RESOLVED by 07c3f32d` após a alteração do TL;DR. A marca preserva o histórico e a contagem de achados. [Backlog](../../../TODO.md#L255)
- O caso histórico de R3 já dentro de `<pre>` permaneceu com uma linha emitida na base e no HEAD. O backlog da r9 já registra esse caso. R11 mede a situação em que o bloco anterior termina e R3 está numa tabela externa válida. [Backlog](../../../TODO.md#L168) · [Matriz](/tmp/sdd-review-r10.6AxQoXQl/rows.log)

## Pendências / Decisions for a Human

O platô em `Error Handling` encerra a série automática. A retomada do EXEC com R11 fica para decisão do responsável pela missão.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

- R11 registra os contrastes da regressão funcional.
- A resolução do item de prosa consta no backlog.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

O verificador leu 17 unidades e registrou zero cortes. Os dados consumidos pelo gate, o replay e a contagem do baseline foram conferidos separadamente.

_Custo da revisão. `codereview` 2.30.1 na cópia indicada e 2.30.3 no registro de instalação. Dois scripts e a varredura de símbolos em linha. Um verificador em `gpt-6.1-terra`, com 31 chamadas declaradas._
