---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 8
status: done
sessao: 01a256d3-8f8c-7963-957c-3cde1984c520
data: 2026-12-08 15:46
gate: No HEAD limpo `feda5447293097c51b53773bb4fa5281522f1c2e`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2499 s com 11 Checks executados. `tests/run-all.sh` retornou 0 em 1276 s com 21 etapas e `suite green`. Error Handling ficou em B, com o mesmo conjunto de notas da r7. Platô em Error Handling. R9 está `pending`.
reviewed_head: feda5447293097c51b53773bb4fa5281522f1c2e
---

# Review — rodada r8 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R8 corrigiu os casos originais de linha avulsa e cabeçalho sem separador. A saúde ainda combina cabeçalho e separador de lados diferentes de uma lista Markdown. Reproduzi um falso erro e um falso verde e registrei R9. Os 11 Checks e as 21 etapas da suíte passaram. A nota geral ficou em **B**, com platô em `Error Handling`.

## Nota da rodada

A revisão aplicou `codereview base=8b61a44f1e06b73697e161e6aac607a763d13568`, mesma base retornada por `bin/sdd review-base 20261130-sdd-delta-checks`. O intervalo até `feda5447293097c51b53773bb4fa5281522f1c2e` tem três commits e seis caminhos. Cinco foram analisados. Para as notas append-only usei as linhas fornecidas no boot. O verificador leu 96 unidades em três documentos. Os registros de evidência da r7 são entradas do sensor e foram conferidos separadamente. Comparei os dez JSONs, que coincidem com o replay da r7. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r7](40-review-r7.md) · [Replay da r7](/tmp/sdd-review-r7.2vR54JVO/checks.log)

No HEAD limpo `feda5447293097c51b53773bb4fa5281522f1c2e`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2499 s com 11 Checks executados. `tests/run-all.sh` retornou 0 em 1276 s com 21 etapas e `suite green`. Error Handling ficou em B, com o mesmo conjunto de notas da r7. Platô em Error Handling. R9 está `pending`. Os dois comandos rodaram em paralelo. A etapa `Codex campaign and planner` registrou três casos `skipped`. [Replay](/tmp/sdd-review-r8.rrvlYjDn/checks.log) · [rc e duração dos Checks](/tmp/sdd-review-r8.rrvlYjDn/checks.rc) · [Suíte](/tmp/sdd-review-r8.rrvlYjDn/suite.log) · [rc e duração da suíte](/tmp/sdd-review-r8.rrvlYjDn/suite.rc)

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R5","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R6","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R7","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R8","head":"feda5447293097c51b53773bb4fa5281522f1c2e","round":8,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

No HEAD revisado, `bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. Cotejei as sete mitigações com as asserções exigidas pelos Checks e os resultados das fixtures. [Plano](01-plano.md#L77) · [QA](30-handoff-qa.md#L29)

| Risco no plano | Check | Evidência |
|---|---|---|
| Linha 81, viabilidade no par real | I1 | O Check exige a marca da matriz seletiva. O piloto real registrou 9 execuções contra 10, R1 e R2 medidos e vereditos iguais. [Piloto](record-I1.md) |
| Linha 82, insumo compartilhado ou incompleto | I1 | A marca exige replay quando a prova de insumos é inválida. A QA observou execução por mudança compartilhada e por prova insuficiente. [QA](30-handoff-qa.md#L29) |
| Linha 83, origem perdida no reúso | I2 | A marca do runner exige origem da primeira rodada e execução observada quando falta a passagem intermediária. [Integração](record-I2.md) |
| Linha 84, divergência do Check suprimida | I2 | A fixture observou `pass` esperado, `different` obtido, rc 1 agregado dos Checks e rc 0 da suíte no cenário vermelho. [QA](30-handoff-qa.md#L30) |
| Linha 85, evidência fora do SHA do PR | I2 | A marca do worker exige produtor, status e recibo no SHA publicado e recusa de status ou recibo de outro SHA. [Integração](record-I2.md) |
| Linha 86, identidade da suíte | I3 | A marca do runner exige reúso com prova válida e fallback por divergência de SHA, árvore, modo, comando, ambiente ou prova. [Piloto](record-I3.md) |
| Linha 87, suíte de integração suprimida | I3 | A marca do worker exige uma execução integral própria de `review-ci` no SHA publicado com prova de REVIEW disponível. [QA](30-handoff-qa.md#L32) |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 5 | 186 | 0 | 0 | PASS |

Os scanners regex e Gitleaks concluíram sobre o recorte de cinco caminhos. A primeira chamada passou o diff das notas ao scanner. Repeti a varredura com esse caminho excluído antes de registrar o resultado. [Resultado](/tmp/sdd-review-r8.rrvlYjDn/secrets.json)

### Código, testes e documentação

| Arquivo | Cobertura no delta |
|---|---|
| `tests/check-checkpoint.sh` | `--rows` é chamado pelo Check de saúde nas leituras de arquivo e stdin. I1 preserva o exercício do replay legado. |
| `tests/check-health.sh` | R8 exige a asserção da linha ativa e as três marcas anteriores. Os casos pareados medem a presença da linha real, a recusa de linha avulsa e de cabeçalho sem separador. |

Os dois scripts passaram em `bash -n` e `shellcheck -S warning`. O registro de EXEC lista 24 intervenções que alteraram a saída, a contagem ou o diagnóstico e três alterações de comentário ou espaçamento que preservaram o controle. A REVIEW repetiu o caso original e mediu as fronteiras da lista de maneira independente. [Sabotagens do EXEC](/tmp/sdd-r8-base.7vas0H/sabotagem-final.log)

### Varredura de símbolos

O ramo de seleção usa `increment_table_only` e `increment_header`. A asserção nova usa `REVIEW_R3_LOOSE`, `REVIEW_R3_NO_DELIMITER` e `REVIEW_R3_ACTIVE`. A busca pelo nome da opção interna encontrou o consumidor em `review_r3_cell`. A varredura ficou no delta e na busca pelo nome da interface. [Leitor](../../../tests/check-checkpoint.sh#L1480) · [Consumidor](../../../tests/check-health.sh#L192) · [Asserção](../../../tests/check-health.sh#L241)

O handoff de EXEC descreve o caminho exercitado e cita os logs de saída. Os arquivos de tempo e de identidade da execução complementam a evidência. [Handoff](20-handoff-exec.md#L7) · [Tempo da base](/tmp/sdd-r8-base.7vas0H/time) · [Tempo da entrega](/tmp/sdd-r8-base.7vas0H/final-time)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O modo interno reutiliza a leitura de linhas e a emissão tabulada. As novas variáveis têm consumidores identificados. |
| Type Safety | A | A leitura preserva os campos tabulados e compara a célula completa como texto. A largura e a unicidade usam contagens numéricas. |
| Error Handling | B | Cabeçalho e separador em lados distintos de uma lista contam uma linha avulsa como R3. A saúde rejeita a duplicata aparente e aprova a célula avulsa quando ela aparece sozinha. |
| Security | A | A célula lida pela sonda permanece como dado. A varredura de credenciais teve zero ocorrências e zero erros. |
| Performance | A | O modo interno reaproveita a leitura do checkpoint e examina linhas adjacentes para detectar transições. Nenhuma célula executa durante essa leitura. |
| Test Coverage | A | Os Checks de R5 a R8 passaram e o par independente confirmou a correção da r7. A transição de lista descoberta nesta rodada está no Check de R9. |
| Documentation | B | A rastreabilidade do tempo, rc e identidade da execução ainda exige combinar arquivos que o handoff não vincula diretamente. |
| **Overall** | **B** | O commit de R8 fechou o cenário da r7. A divergência de leitura reproduzida mantém Error Handling em B. |

As letras de todos os critérios coincidem com a r7. `ed43fda6` alterou o leitor e acrescentou a asserção de R8. [REVIEW r7](40-review-r7.md)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O modo `--rows` preserva o cabeçalho ao sair de um item de lista e aceita o separador no nível externo. Uma linha que o Markdown renderiza como parágrafo pode substituir R3 ou ser contada como duplicata. | [check-checkpoint.sh:1482](../../../tests/check-checkpoint.sh#L1482) |
| 2 | LOW | O handoff aponta para as saídas da suíte. Para vincular tempo, rc e identidade da árvore é necessário localizar os arquivos auxiliares. | [20-handoff-exec.md:7](20-handoff-exec.md#L7) |

Na cópia descartável, usei um item numerado `10.`, o cabeçalho recuado quatro espaços dentro dele e o separador e a cópia de R3 no nível externo. A cópia repete a célula literal de R3 e traz status `pending`. O Markdown renderiza o trecho como parágrafo, com zero ocorrências de R3 em células de tabela. `--check` retornou 0 nos quatro cenários. `--rows` retornou 0 e produziu as contagens abaixo. [Fixture](/tmp/sdd-review-r8.rrvlYjDn/list-split-header.md) · [HTML](/tmp/sdd-review-r8.rrvlYjDn/list-split-header.html) · [Script](/tmp/sdd-review-r8.rrvlYjDn/repro-git.sh) · [Resultados](/tmp/sdd-review-r8.rrvlYjDn/repro-git.log)

| Cenário | Linhas R3 emitidas | `bash tests/check-health.sh` |
|---|---|---|
| R3 real e linha avulsa após parágrafo | 1 | rc 0, quatro marcas de R5 a R8 e `sdd health discriminates` |
| Só a linha avulsa após parágrafo | 0 | rc 90, `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint` |
| R3 real e exemplo com cabeçalho e separador em níveis distintos | 2 | rc 90, mesmo diagnóstico |
| Só o exemplo com cabeçalho e separador em níveis distintos | 1 | rc 0, quatro marcas de R5 a R8 e `sdd health discriminates` |

O estado que indica um cabeçalho pendente é um booleano e atravessa a mudança de margem. O mesmo leitor mantém a tabela aberta após uma saída de lista e após um título Markdown recuado quatro espaços dentro de lista. As duas variações também emitiram R3 apesar de zero células R3 no HTML. O positivo com cabeçalho, separador e linha no mesmo item de lista emitiu um R3. [Matriz do leitor](/tmp/sdd-review-r8.rrvlYjDn/matrix.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R9 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    R3 health check keeps Markdown list and table boundaries$' <<< "$o"); echo "$r $n"` → `0 1` |

## O que virou incremento

- **R9** exige que a sonda preserve a linha real e descarte linhas de exemplos quando cabeçalho, separador ou continuação cruzam os limites da lista ou da tabela. O controle positivo conserva a linha válida com os três elementos dentro do mesmo item. Na cópia Git, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R9` retornou 0 ao observar `0 0` contra `0 1`. [Saída do vermelho](/tmp/sdd-review-r8.rrvlYjDn/r9-red.log)
- **R8 da r7** foi entregue em `ed43fda6`. O replay desta rodada observou `0 1 1 1 1`. A saúde passou com R3 real e linha avulsa e retornou 90 quando restou apenas a linha avulsa. [Replay](/tmp/sdd-review-r8.rrvlYjDn/checks.log) · [Resultados pareados](/tmp/sdd-review-r8.rrvlYjDn/repro-git.log)

```text
| R9 | Respeitar os limites de lista e de tabela na leitura de R3 pela saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    R3 health check keeps Markdown list and table boundaries$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |
```

## O que foi refutado

- A comparação com o leitor da r7 passou de duas para uma linha com R3 real e exemplo, e de uma para zero nos casos só com a linha avulsa ou com cabeçalho sem separador. A matriz da r8 registrou zero linhas nos exemplos cercados e indentados fora de lista. [Comparação](/tmp/sdd-review-r8.rrvlYjDn/comparacao-r7-r8.log) · [Matriz do leitor](/tmp/sdd-review-r8.rrvlYjDn/matrix.log)
- O verificador apontou duas menções à duração das suítes como medições sem evidência salva. Os arquivos `time` e `final-time` registram 1608,74 s e 1522,62 s, ambos com rc 0. `final-base` e `final-tree` contêm as identidades citadas no handoff. O achado que permanece é o vínculo de rastreabilidade, contado uma vez. [Tempo da base](/tmp/sdd-r8-base.7vas0H/time) · [Tempo da entrega](/tmp/sdd-r8-base.7vas0H/final-time) · [Identidade da base](/tmp/sdd-r8-base.7vas0H/final-base) · [Identidade da entrega](/tmp/sdd-r8-base.7vas0H/final-tree)

## Achados fora de escopo

- O achado 2 recorre no item aberto de rastreabilidade do EXEC. A linha `RECURRED` já inclui o par `sdd_agents/20261130-sdd-delta-checks`. O template conta cada par uma vez. [Backlog](../../../TODO.md#L261)

## Pendências / Decisions for a Human

O conjunto de notas ficou no mesmo patamar da r7. Cabe ao dono decidir se retoma a série pelo R9 registrado como `pending`.

### Ações recomendadas

**CRITICAL**

Nenhum.

**HIGH**

Nenhum.

**MEDIUM e LOW**

- R9 cobre a leitura de R3 quando o exemplo cruza o limite da lista ou da tabela.
- A lacuna de rastreabilidade já consta no backlog.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

O verificador identificou 12 linhas que o sensor lê no bloco de evidência da r7. As dez entradas JSON foram cotejadas com a saída original do replay. O verificador declarou zero cortes.

_Custo da revisão. Skill `codereview` 2.30.3 instalada e cópia do boot 2.30.1 com diferença apenas na versão do contrato principal. Um verificador `gpt-6.1-terra` leu 96 unidades em três documentos e declarou 20 chamadas. A sessão principal analisou os dois scripts e o bloco de evidências e executou a varredura de símbolos do delta._
