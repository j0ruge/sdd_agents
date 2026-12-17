---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 19
status: done
sessao: 01a25b7e-1e54-7d02-9e0f-93b8915f0186
data: 2026-12-09 13:39
gate: No HEAD limpo `b8a81e2df0e7d7f4e3cbcc5964989651cd1bf4a6`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 em 2978 s, com 21 de 21 Checks verdes. `tests/run-all.sh` retornou 0 em 1339 s, percorreu 21 etapas e encerrou com `suite green`, com 3 cenários opcionais pulados. Platô em Error Handling e Test Coverage, ambos B. R19 está pending para EXEC.
reviewed_head: b8a81e2df0e7d7f4e3cbcc5964989651cd1bf4a6
---

# Review — rodada r19 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R18 fechou os dois achados funcionais da r18. Ainda há divergências na leitura de definições de referência e de tabelas em citações aninhadas após o separador. Os dois achados confirmados viraram R19. Error Handling e Test Coverage permaneceram em **B**. A suíte integral terminou verde.

## Nota da rodada

Apliquei `/codereview:codereview base=d2f6b769244d602ec108d0ed4a4e986a28bfe0f8` à branch `feat/sdd-delta-checks`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O intervalo até `b8a81e2df0e7d7f4e3cbcc5964989651cd1bf4a6` contém três commits e oito caminhos. O recorte autorizado cobre sete caminhos, 321 adições e 16 remoções. As notas de execução vieram do extrato do boot. [QA](30-handoff-qa.md) · [Entrega de R18](20-handoff-exec.md#décima-oitava-review) · [REVIEW r18](40-review-r18.md)

No HEAD limpo `b8a81e2df0e7d7f4e3cbcc5964989651cd1bf4a6`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 em 2978 s, com 21 de 21 Checks verdes. `tests/run-all.sh` retornou 0 em 1339 s, percorreu 21 etapas e encerrou com `suite green`, com 3 cenários opcionais pulados. Os comandos rodaram em paralelo. [Replay](/tmp/sdd-r19-review.pGTDYz/checks.log) · [Suíte](/tmp/sdd-r19-review.pGTDYz/suite.log)

| ID | Decisão | Esperado | Observado | rc da célula |
|---|---|---|---|---|
| I1 | executed | `0 1` | `0 1` | 0 |
| I2 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | executed | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | executed | `0 1 1` | `0 1 1` | 0 |
| R2 | executed | `0 1 1` | `0 1 1` | 0 |
| R3 | executed | `0 1` | `0 1` | 0 |
| R4 | executed | `0 1 1` | `0 1 1` | 0 |
| R5 | executed | `0 1` | `0 1` | 0 |
| R6 | executed | `0 1 1` | `0 1 1` | 0 |
| R7 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R8 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R9 | executed | `0 1` | `0 1` | 0 |
| R10 | executed | `0 1 1` | `0 1 1` | 0 |
| R11 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R12 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R13 | executed | `0 1 1` | `0 1 1` | 0 |
| R14 | executed | `0 1 1` | `0 1 1` | 0 |
| R15 | executed | `0 1 1` | `0 1 1` | 0 |
| R16 | executed | `0 1 1 1` | `0 1 1 1` | 0 |
| R17 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| R18 | executed | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

### Vínculos de risco

No HEAD revisado, `bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0. A comparação das propriedades prometidas com as asserções vinculadas e a evidência da QA ficou assim.

| Plano | Check | Propriedade medida |
|---|---|---|
| Linha 81, elegibilidade no par histórico | I1 | A marca do Check exige reexecução sob prova inválida. O piloto histórico mediu 10 execuções no integral e 9 no seletivo, com R1 e R2 executados e vereditos iguais. |
| Linha 82, fechamento de insumos | I1 | A marca exige execução na ausência de prova válida. A QA observou reexecução por alteração do arquivo compartilhado e por insumos ou ambiente sem prova. |
| Linha 83, continuidade da origem | I2 | A marca do runner exige a origem de I1 na terceira rodada e uma nova execução quando falta uma passagem. |
| Linha 84, visibilidade do Check vermelho | I2 | A jornada exige `pass`, `different` e rc agregado 1 do replay, com execução da suíte e rc 0 registrado separadamente. |
| Linha 85, integração no SHA exato | I2 | A marca do worker exige status do produtor e recibo no SHA publicado, com controles que recusam cada prova no SHA anterior. |
| Linha 86, identidade da prova da suíte | I3 | A marca do runner exige uma execução integral com prova válida e duas com prova inválida ou ausente, com variações de contexto e controle em outro HEAD. |
| Linha 87, execução independente na integração | I3 | A marca do worker exige uma invocação integral de `review-ci` no SHA publicado mesmo com reúso anterior na REVIEW. |

[Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 321 | 0 | 0 | PASS |

O pré-scan usou Regex e Gitleaks no diff autorizado. O leitor recebe as linhas Markdown como dados para classificar e emitir células. [Saída JSON](/tmp/sdd-r19-review.pGTDYz/secrets.json)

### Qualidade e cobertura

| Script | Evidência do delta |
|---|---|
| `tests/check-checkpoint.sh` | A leitura de tabelas citadas consulta a linha imediatamente seguinte. A matriz confrontou o leitor de HEAD e da base com `Markdown-it-py 3.0.0` e incluiu controles com a tabela real. |
| `tests/check-health.sh` | As asserções de R18 chamam o leitor real e exigem rc de sucesso com zero linhas nos exemplos negativos ou uma célula exata nos positivos. As novas variações de R19 ainda escapam das marcas de R18. |

`bash -n tests/check-checkpoint.sh`, `bash -n tests/check-health.sh` e `shellcheck -S warning tests/check-checkpoint.sh tests/check-health.sh` retornaram 0 no HEAD revisado. [Matriz de reprodução](/tmp/sdd-r19-review.pGTDYz/repro.tsv) · [Sondas novas](/tmp/sdd-r19-review.pGTDYz/probes.log)

### Sincronização da documentação

O verificador leu 135 de 135 unidades e identificou a entrada do baseline como dado lido pela suíte. Confirmei seu valor separadamente. `bash tests/check-todo.sh --count TODO.md` retornou 78 e `bash tests/check-todo.sh --anchors TODO.md` retornou 0 com 78 âncoras válidas, de acordo com a única linha ativa `todo-findings 78`. As outras 134 unidades do recorte foram verificadas sem achado de documentação. [Escopo](/tmp/sdd-r19-review.pGTDYz/prose.json) · [Backlog](../../../TODO.md) · [Baseline](../../../tests/health-baseline.txt)

### Código sem uso

As três funções novas têm chamadores no classificador de blocos, e a linha marcada por `example_quote_table_delimiter` é consumida ao examinar o delimitador. As duas variáveis de falha acumuladas pelas fixtures são consumidas nas respectivas asserções. As linhas substituídas preservaram o ponto de chamada e o contrato de `--rows`. A varredura dos símbolos do delta encontrou zero itens órfãos. [Leitor](../../../tests/check-checkpoint.sh#L1366) · [Sonda](../../../tests/check-health.sh#L530)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A classificação e a comparação de células reutilizam as rotinas existentes e as funções novas têm chamadores identificados. |
| Type Safety | A | A contagem de colunas e os recuos são comparados como números e o texto da célula permanece íntegro até a asserção. |
| Error Handling | B | O leitor seleciona a cópia após uma referência inválida e omite a célula legítima após uma referência válida ou tabela aninhada com a grafia reproduzida. |
| Security | A | Regex e Gitleaks registraram zero ocorrências e zero erros e as novas sondas tratam as células como dados. |
| Performance | A | O classificador consulta uma linha seguinte por entrada elegível e os novos cenários executam sobre fixtures locais de tamanho fixo. |
| Test Coverage | B | As marcas de R18 ficaram verdes enquanto as duas sondas novas de R19 reproduziram falha. |
| Documentation | A | O verificador conferiu as unidades alteradas de prosa e o valor do baseline coincidiu com a contagem e as âncoras. |
| **Overall** | **B** | R18 fechou os casos anteriores e duas divergências confirmadas no mesmo ramo exigem R19. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O classificador lê um destino com parêntese aberto como definição e conta a cópia de R3. Também perde a tabela externa após uma referência válida com escape no rótulo ou no título. | [check-checkpoint.sh:1402](../../../tests/check-checkpoint.sh#L1402) |
| 2 | MEDIUM | A margem do delimitador depende do espaço que segue o marcador de citação no cabeçalho. Uma tabela interna válida com `>\|---\|` faz o leitor omitir a R3 externa. | [check-checkpoint.sh:1387](../../../tests/check-checkpoint.sh#L1387) |


**Achado 1.** Use o prefixo de R18 e coloque na terceira linha `    >      [ref]: /example(`. Em seguida acrescente na coluna 1 uma tabela com R3 e, para o controle, outra com célula distinta após uma linha em branco. O renderizador retornou zero tabelas no primeiro caso e só a tabela real no controle. O leitor de HEAD retornou rc 0 e emitiu a cópia no primeiro caso e as duas células no controle. A base emitia zero e uma, respectivamente. Com `[re\]f]: /example` ou `[ref]: /example "a \"quote\""` na terceira linha, a tabela externa é renderizada e HEAD emite zero. O caminho de leitura da saúde aceitou a cópia isolada com rc 0 e acusou rc 90 no controle com a tabela real e no exemplo com escape no rótulo. [Matriz](/tmp/sdd-r19-review.pGTDYz/repro.tsv) · [Renderização do controle](/tmp/sdd-r19-review.pGTDYz/unbalanced-open-control.html) · [Sonda de saúde](/tmp/sdd-r19-review.pGTDYz/health-path.tsv)

**Achado 2.** Após `    >      ***`, use o cabeçalho `    >      > | A |` e o delimitador `    >      >|---|`, seguidos pela tabela de R3 na coluna 1. O renderizador mostrou a tabela aninhada e a tabela externa. O leitor retornou rc 0 com zero R3, e a sonda de saúde acusou rc 90. Com um espaço após o segundo `>` nas duas linhas, o leitor seleciona a célula externa. O caso com cabeçalho sem espaço e delimitador com quatro espaços também reproduziu a omissão. [Fixture](/tmp/sdd-r19-review.pGTDYz/nested-spaced-header-tight-delimiter-single.md) · [Renderização](/tmp/sdd-r19-review.pGTDYz/nested-spaced-header-tight-delimiter-single.html) · [Sondas](/tmp/sdd-r19-review.pGTDYz/probes.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R19 | Achados 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes reference definitions after quoted breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after unpadded nested quote delimiters$' <<< "$o"); c=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); d=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` |

## O que virou incremento

- **R18 da r18**, entregue em `0248d54ccf9ec07a93f739e6ac1988b25cadb75c`. Reproduzi uma célula externa exata após a definição de referência, o item numerado vazio e o título aninhado. As fixtures de autolink e HTML inline emitiram zero R3 isoladas e só a célula real quando ela veio em seguida. O Check R18 mediu `0 1 1 1 1`. [Matriz](/tmp/sdd-r19-review.pGTDYz/repro.tsv) · [Replay](/tmp/sdd-r19-review.pGTDYz/checks.log)
- **R19**, achados 1 e 2. A primeira marca exige que uma referência válida com escape preserve a célula externa e que a linha inválida preserve o parágrafo. A segunda exige a célula externa exata após um delimitador válido com espaçamento diferente do cabeçalho na citação aninhada. As duas marcas de R18 ficam como controles. Em cópia descartável, acrescentei as sondas ao recorte da saúde e rodei `bash tests/check-checkpoint.sh --red /tmp/sdd-r19-review.pGTDYz/red/docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R19`. O comando retornou 0 confirmando um Check vermelho com `1 0 0 1 1`, diante de `0 1 1 1 1`. [Vermelho](/tmp/sdd-r19-review.pGTDYz/red-r19.log) · [Sondas](/tmp/sdd-r19-review.pGTDYz/r19-probes.sh)

```text
| R19 | Distinguir referências válidas de texto e reconhecer delimitadores de tabelas em citações aninhadas após separadores | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes reference definitions after quoted breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads external tables after unpadded nested quote delimiters$' <<< "$o"); c=$(grep -c '^  ok    R3 health check reads external tables after non-paragraph quoted content$' <<< "$o"); d=$(grep -c '^  ok    R3 health check ignores paragraph tables after quoted autolinks and inline HTML$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | pending | — |
```

## O que foi refutado

- A suspeita de que R18 só tivesse suprimido a duplicidade da r18 caiu nos controles com uma tabela legítima após o exemplo. O leitor retornou zero isoladamente e a célula real no controle em cada caso de autolink e HTML inline reproduzido. A referência balanceada e o destino com parêntese escapado também preservaram a célula externa. [Matriz](/tmp/sdd-r19-review.pGTDYz/repro.tsv)
- A hipótese de que qualquer tabela aninhada após o separador ocultasse a R3 externa caiu no caso em que o cabeçalho e o delimitador trazem um espaço após o marcador. As falhas reproduzidas dependem da variação de recuo. [Sondas](/tmp/sdd-r19-review.pGTDYz/probes.log)
- O verificador classificou `todo-findings 78` como dado da suíte. A verificação do baseline confirmou o valor e a unicidade da entrada. [Baseline](../../../tests/health-baseline.txt) · [Backlog](../../../TODO.md)

## Achados fora de escopo

A falha intermitente do cenário `approval stable` do worker já consta em «Sensores que faltam». Nesta rodada, a suíte retornou 0 e a marca `worker decisions bind grants and current git identities` passou. O delta de `tests/check-worker.sh` está vazio. [Registro da r18](40-review-r18.md#achados-fora-de-escopo) · [Suíte desta rodada](/tmp/sdd-r19-review.pGTDYz/suite.log:2771) · [Backlog](../../../TODO.md#sensores-que-faltam)

## Pendências / Decisions for a Human

R18 tem um commit de correção e passou nas reproduções anteriores. As notas da r19 repetem as da r18. O platô de **Error Handling** e **Test Coverage** consta no `gate:`. R19 está `pending`. Cabe ao dono decidir sobre a retomada da REVIEW após a entrega.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

Executar R19 em TDD com os contrastes de referência válida, texto e tabela aninhada.

**Prosa de forma**

Nenhuma.

_Custo da revisão. Contrato da skill codereview 2.30.1 no caminho solicitado, com referências e scripts da instalação 2.30.3 após verificar que só mudou a linha de versão. Dois scripts analisados em linha e varredura em linha para os símbolos do delta. Um verificador gpt-6.1-terra leu 135 unidades em cinco chamadas e registrou zero cortes._
