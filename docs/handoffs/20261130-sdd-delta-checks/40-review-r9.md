---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 9
status: done
sessao: 01a25741-cfeb-7903-91f9-0b1ceac3b894
data: 2026-12-08 17:49
gate: No HEAD limpo `40e552377d58ef9245d299cae88e9889a69e2316`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2662 s com 12 Checks executados. `tests/run-all.sh` retornou 0 em 1353 s com 21 etapas e `suite green`. Platô em Error Handling (B) com R10 `pending`. Documentation e Overall permaneceram em B.
reviewed_head: 40e552377d58ef9245d299cae88e9889a69e2316
---

# Review — rodada r9 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R9 fechou os três exemplos da r8. A sonda ainda aceita R3 em um parágrafo de lista e passou a perder uma R3 válida antes de uma linha de hífens dentro da tabela. Registrei os dois casos em R10. Os 12 Checks e as 21 etapas da suíte passaram. A nota geral ficou em **B**, com platô em `Error Handling`.

## Nota da rodada

A revisão aplicou `codereview base=feda5447293097c51b53773bb4fa5281522f1c2e`, base confirmada por `bin/sdd review-base 20261130-sdd-delta-checks`. O delta até `40e552377d58ef9245d299cae88e9889a69e2316` contém três commits e seis caminhos. Analisei dois scripts e três documentos. Usei as notas fornecidas no boot para o caminho append-only. A verificação de prosa leu as 16 unidades do handoff de EXEC e do checkpoint. O relatório r8 passou pela análise por arquivo e seus 11 registros JSON coincidiram com o replay original. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r8](40-review-r8.md) · [Replay da r8](/tmp/sdd-review-r8.rrvlYjDn/checks.log)

No HEAD limpo `40e552377d58ef9245d299cae88e9889a69e2316`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2662 s com 12 Checks executados. `tests/run-all.sh` retornou 0 em 1353 s com 21 etapas e `suite green`. Platô em Error Handling (B) com R10 `pending`. Documentation e Overall permaneceram em B. Os comandos rodaram em paralelo. A execução da suíte registrou 3 casos `skipped` na etapa `Codex campaign and planner`. [Replay](/tmp/sdd-review-r9.Mhs0kCnK/checks.log) · [rc e tempo dos Checks](/tmp/sdd-review-r9.Mhs0kCnK/checks.rc) · [Suíte](/tmp/sdd-review-r9.Mhs0kCnK/suite.log) · [rc e tempo da suíte](/tmp/sdd-review-r9.Mhs0kCnK/suite.rc)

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R9","head":"40e552377d58ef9245d299cae88e9889a69e2316","round":9,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. Cotejei as sete mitigações com as marcas exigidas pelos Checks e os contrastes registrados na QA. [Plano](01-plano.md#L77) · [QA](30-handoff-qa.md#L29)

| Risco no plano | Check | Evidência |
|---|---|---|
| Linha 81, viabilidade no par real | I1 | A marca exige a matriz seletiva. O piloto registrou 9 execuções em 10 Checks reais, com R1 e R2 executados e vereditos iguais. [Piloto](record-I1.md) |
| Linha 82, insumo compartilhado ou incompleto | I1 | A marca exige execução quando a prova de insumos é inválida. A QA viu o replay por mudança compartilhada e por prova insuficiente. [QA](30-handoff-qa.md#L29) |
| Linha 83, origem perdida no reúso | I2 | A marca do runner exige a origem na primeira rodada e nova execução quando falta a passagem intermediária. [QA](30-handoff-qa.md#L30) |
| Linha 84, divergência do Check suprimida | I2 | A fixture observou `pass` esperado, `different` obtido, rc 1 agregado dos Checks e rc 0 da suíte. [QA](30-handoff-qa.md#L30) |
| Linha 85, evidência fora do SHA do PR | I2 | A marca do worker exige status e recibo no SHA publicado e recusa a prova de SHA diferente. [QA](30-handoff-qa.md#L32) |
| Linha 86, identidade da suíte | I3 | A marca do runner exige reúso válido e execução integral diante de divergência de SHA, árvore, modo, comando, ambiente ou prova. [QA](30-handoff-qa.md#L31) |
| Linha 87, suíte de integração suprimida | I3 | A marca do worker exige uma execução integral independente de `review-ci` no SHA publicado, com uma prova de REVIEW disponível. [QA](30-handoff-qa.md#L32) |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 5 | 225 | 0 | 0 | PASS |

Os scanners regex e Gitleaks concluíram no recorte da revisão. [Resultado](/tmp/sdd-review-r9.Mhs0kCnK/secrets.json)

### Código, testes e documentação

| Arquivo | Cobertura no delta |
|---|---|
| `tests/check-checkpoint.sh` | `--rows` aplica a margem do item à detecção de fronteiras. R9 cobre três exemplos isolados, a combinação com R3 real e a tabela válida no item. I1 conserva o replay do leitor legado. |
| `tests/check-health.sh` | R9 exige uma marca com rc 0. A asserção observa a célula exata no caso válido. Os dois casos novos foram medidos na jornada completa do sensor em cópia descartável. |
| `20-handoff-exec.md` | A rodada vincula os logs, os arquivos com rc e duração e a identidade da árvore. A descrição do efeito de R9 generaliza a cobertura. |
| `40-review-r8.md` e `checkpoint.md` | Os 11 registros de replay da r8 conferem com a saída original. O SHA de entrega da linha R9 contém os dois scripts medidos. |

`bash -n` e `shellcheck -S warning` passaram nos dois scripts. A varredura dos símbolos encontrou os usos de `increment_margin`, `REVIEW_R3_LIST`, `REVIEW_R3_LIST_HEAD`, `REVIEW_R3_BOUNDARY_OK` e `REVIEW_R3_EXAMPLE` nos dois caminhos do delta, sem símbolo órfão. [Leitor](../../../tests/check-checkpoint.sh#L1483) · [Asserção](../../../tests/check-health.sh#L253)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O modo interno reaproveita a leitura de linhas e os novos símbolos têm usos no delta. |
| Type Safety | A | A margem é uma coluna numérica e a sonda compara a célula inteira como texto. |
| Error Handling | B | A sonda aceita R3 em um parágrafo de lista e perde uma R3 válida quando o próximo dado tem formato de separador. Os dois casos alteram o veredito de saúde. |
| Security | A | O leitor emite células como dados. A varredura de credenciais encontrou zero ocorrências e zero erros. |
| Performance | A | A mudança reutiliza a margem que o leitor já calcula e consulta a linha seguinte. A leitura de seleção executa zero células. |
| Test Coverage | A | I1 a R9 passaram. O Check de R9 discriminou os três exemplos originais e preservou a tabela válida. O Check de R10 define as duas observações que faltam. |
| Documentation | B | O handoff de EXEC vincula suas medições e generaliza o limite de lista além do que a sonda prova. |
| **Overall** | **B** | `f2c3d225` fecha o contraste da r8. Os vereditos indevidos reproduzidos mantêm Error Handling em B. |

O conjunto de letras coincide com a r8. [Notas da r8](40-review-r8.md#overall-grade)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | A chamada de `markdown_continuation` com a margem do item toma uma linha real de R3 por cabeçalho quando a próxima linha contém cinco células de hífens. A r8 emitia R3 no mesmo arquivo. | [check-checkpoint.sh:1486](../../../tests/check-checkpoint.sh#L1486) |
| 2 | MEDIUM | A comparação de margem conserva o cabeçalho e o separador em nível zero quando ambos dão continuidade ao parágrafo de um item de lista. A cópia de R3 no parágrafo passa pelo leitor. | [check-checkpoint.sh:1484](../../../tests/check-checkpoint.sh#L1484) |
| 3 | LOW | O TL;DR do handoff atribui a R9 uma garantia geral de leitura dentro do item. O parágrafo do achado 2 contradiz a afirmação. | [20-handoff-exec.md:18](20-handoff-exec.md#L18) |
| 4 | MEDIUM | A regra preexistente de continuação deixa R3 passar depois da abertura de um bloco HTML `<pre>`. O caso está no backlog. | [check-checkpoint.sh:1293](../../../tests/check-checkpoint.sh#L1293) |

Reproduzi os achados em cópias descartáveis dos scripts do HEAD e do checkpoint. O HTML foi renderizado com `markdown-it-py 3.0.0`, perfil CommonMark com a extensão de tabelas. `bash tests/check-checkpoint.sh --check <checkpoint da cópia>` retornou 0 nos cenários abaixo. A coluna HTML conta R3 em células de tabela. A primeira cópia deixou dependências de `check-hat.sh` de fora e retornou 1 no controle. Repeti a matriz completa com as dependências presentes. [Roteiro](/tmp/sdd-review-r9.Mhs0kCnK/confirmed/repro.py) · [Saídas](/tmp/sdd-review-r9.Mhs0kCnK/confirmed/repro.log) · [Comparação r8 e r9](/tmp/sdd-review-r9.Mhs0kCnK/separador-como-dado.log)

| Cenário | R3 no HTML | R3 em `--rows` | rc de `bash tests/check-health.sh` |
|---|---|---|---|
| Checkpoint original | 1 | 1 | 0 |
| R3 válida em tabela dentro de item, sem a próxima linha de hífens | 1 | 1 | 0 |
| Mesma tabela com os hífens como próxima linha de dados | 1 | 0 | 90 |
| R3 real e cópia em parágrafo do item | 1 | 2 | 90 |
| Só a cópia em parágrafo do item | 0 | 1 | 0 |
| R3 real e exemplo com separador dividido da r8 | 1 | 1 | 0 |
| Só o exemplo com separador dividido da r8 | 0 | 0 | 90 |
| Só a cópia no bloco HTML `<pre>` | 0 | 1 | 0 |

Os casos com rc 90 acusaram `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. O controle do achado 1 muda somente a linha seguinte à R3. No achado 2, uma linha em branco após `10. Exemplo` faz o HTML reconhecer uma tabela externa válida. `--rows` emitiu R3 com e sem essa linha em branco. [Par dos hífens](/tmp/sdd-review-r9.Mhs0kCnK/contraste-saude-hifens.log) · [Controle da linha em branco](/tmp/sdd-review-r9.Mhs0kCnK/controle-linha-em-branco.log) · [HTML do parágrafo](/tmp/sdd-review-r9.Mhs0kCnK/sem-linha-em-branco.html) · [HTML do bloco](/tmp/sdd-review-r9.Mhs0kCnK/confirmed/so-bloco-pre.html)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R10 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- **R10** exige preservar R3 na tabela válida quando o dado seguinte se parece com um separador. Também exige descartar a cópia no parágrafo do item com R3 real presente ou ausente e preservar a tabela externa que começa após a linha em branco. `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R10` retornou 0 na cópia com `0 0 0` observado contra `0 1 1` esperado. [Vermelho](/tmp/sdd-review-r9.Mhs0kCnK/red-r10.log)
- **R9 da r8** foi entregue em `f2c3d225`. O replay mediu `0 1` e o contraste independente confirmou o encerramento pelo separador externo, pela linha externa e pelo título dentro do item. Uma tabela completa dentro do mesmo item continuou emitindo uma R3. [Replay](/tmp/sdd-review-r9.Mhs0kCnK/checks.log) · [Contrastes](/tmp/sdd-review-r9.Mhs0kCnK/matrix.log)

```text
| R10 | Distinguir a continuação de um parágrafo de lista e preservar R3 antes de uma linha de hífens da tabela | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- O verificador apontou que `review_r3_cell` filtra R3. A ressalva sobre outros IDs vale para entradas distintas das citadas na linha 80. Cada uma das três fixtures descritas contém uma única linha candidata a incremento, com ID R3. O contraste pareado cobre o risco de a cópia substituir ou duplicar a célula real. A afirmação geral do TL;DR foi registrada no achado 3. [Construção dos exemplos](../../../tests/check-health.sh#L253) · [Matriz](/tmp/sdd-review-r9.Mhs0kCnK/matrix.log)
- A lacuna de rastreabilidade apontada na r8 foi fechada para R9. `base.rc` e `final.rc` registram rc 0 em 1386 s e 1721 s. `final-tree` é igual à árvore de `f2c3d225`, e o handoff agora vincula essas medidas aos logs. [Handoff](20-handoff-exec.md#L84) · [Medida da base](/tmp/sdd-r9.Yy5nGr/base.rc) · [Medida da entrega](/tmp/sdd-r9.Yy5nGr/final.rc) · [Identidade da árvore](/tmp/sdd-r9.Yy5nGr/final-tree)

## Achados fora de escopo

- O achado 3 registra no backlog a afirmação geral excessiva do TL;DR do EXEC. O achado 4 registra o bloco HTML. A regra de continuação já existia na base. Os leitores da r8 e da r9 emitiram uma R3 no exemplo com `<pre>`. [Comparação](/tmp/sdd-review-r9.Mhs0kCnK/bloco-pre-base-e-entrega.log) · [Backlog](../../../TODO.md)

## Pendências / Decisions for a Human

O platô em `Error Handling` encerra a série de revisão. Cabe ao dono decidir se retoma o EXEC com R10.

### Ações recomendadas

**CRITICAL**

Nenhum.

**HIGH**

Nenhum.

**MEDIUM e LOW**

- R10 especifica os dois contrastes funcionais deste delta.
- Os achados de prosa e de leitura de bloco HTML estão no backlog.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

O verificador leu as 16 unidades atribuídas e declarou zero cortes. A revisão por arquivo conferiu o bloco que o sensor consome no relatório da r8.

_Custo da revisão. `codereview` 2.30.1 na cópia indicada e 2.30.3 instalada, com diferença de versão no contrato principal. Dois scripts e a varredura de símbolos em linha. Um verificador e um revisor por arquivo em `gpt-6.1-terra`, com 28 e 12 chamadas declaradas._
