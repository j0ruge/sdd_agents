---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 17
status: done
sessao: 01a25a89-38af-7ea2-b897-ba6c527ba7db
data: 2026-12-09 09:10
gate: No HEAD limpo `c5a2966ad524b08c7cf865ac30e55afe2a3617b3`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 19 Checks aprovados em 2884 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1316 s e encerrou com `suite green`. Error Handling e Test Coverage ficaram em B. Documentation subiu para A. R17 está pending para EXEC.
reviewed_head: c5a2966ad524b08c7cf865ac30e55afe2a3617b3
---

# Review — rodada r17 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

A entrega de R16 resolveu os dois achados do relatório anterior. Quando um separador dentro do item citado é seguido por texto, o leitor passou a contar uma cópia de R3 que pertence ao parágrafo. O controle negativo da saúde também passa se o leitor emitir duas cópias. Os dois casos viraram R17. Error Handling e Test Coverage ficaram em **B**.

## Nota da rodada

Apliquei `/codereview:codereview base=5e9af2812eea2f38cb661cf7a51621111ce98016` ao delta da branch `feat/sdd-delta-checks` para `c5a2966ad524b08c7cf865ac30e55afe2a3617b3`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta tem três commits. O recorte analisado cobre sete caminhos, com 253 linhas adicionadas e 15 removidas. Revisei em linha os dois scripts, a célula executável de R16 e a contagem do baseline. O verificador cobriu 127 unidades editadas em três documentos. Usei o extrato do boot para as notas de execução. [QA](30-handoff-qa.md#o-que-foi-feito) · [EXEC](20-handoff-exec.md#correção-da-décima-sexta-review) · [REVIEW r16](40-review-r16.md#achados-da-rodada)

No HEAD limpo `c5a2966ad524b08c7cf865ac30e55afe2a3617b3`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 19 Checks aprovados em 2884 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1316 s e encerrou com `suite green`. Os dois comandos rodaram em paralelo. A suíte registrou 3 cenários opcionais como `skipped`. [Replay](/tmp/sdd-r17-review.whoCh7/green.log) · [Suíte](/tmp/sdd-r17-review.whoCh7/suite.log)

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

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. Confrontei as marcas de I1–I3 com as asserções e medições registradas pela QA e pelo EXEC. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

| Risco | Check | Asserção e evidência |
|---|---|---|
| Nenhum insumo histórico elegível | I1 | A célula exige a matriz de reexecução por evidência inválida. O piloto pareado separado registrou 10 execuções no controle e 9 no seletivo, com R1 e R2 executados e vereditos iguais. |
| Insumo transitivo omitido ou arquivo compartilhado alterado | I1 | A matriz observa nova execução quando os insumos ou o ambiente ficam incertos e quando muda o arquivo compartilhado de que o Check depende. |
| Perda da origem após reúsos sucessivos | I2 | A fixture liga a terceira rodada à execução original e faz I1 rodar quando falta uma passagem. |
| Check divergente encobre diagnóstico ou suíte | I2 | O controle registra esperado `pass`, obtido `different`, rc agregado 1 dos Checks e conclusão independente da suíte com rc 0. |
| Prova de outro SHA aceita na integração | I2 | O worker recusa status e recibo de SHA divergente e aceita o controle com ambos no SHA publicado. |
| Suíte atribuída a comando, SHA ou contexto divergente | I3 | A fixture conta uma execução com prova válida e duas sem prova. Mudanças de SHA, árvore, comando, ambiente e origem exercitam o fallback. |
| Reúso elimina a execução de integração | I3 | O cenário com reúso conta uma execução integral independente de `review-ci` no SHA publicado. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 253 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o recorte autorizado. [Saída JSON](/tmp/sdd-r17-review.whoCh7/secrets.json)

### Leitura do delta e cobertura

- `bash -n tests/check-checkpoint.sh`, `bash -n tests/check-health.sh` e `shellcheck -S warning tests/check-checkpoint.sh tests/check-health.sh` retornaram 0. A comparação numérica continua restrita às colunas e à contagem de células. As fixtures passam o Markdown como dado.
- `tests/check-health.sh` mede a célula externa exata nos cinco casos da r16 e a ausência de uma célula única no controle com dois hífens. A tabela de reprodução mostra a lacuna após o separador seguido de texto. O teste de duplicidade isola a lacuna do controle negativo. [Comparação](/tmp/sdd-r17-review.whoCh7/reader.tsv)
- A verificação de prosa terminou com 127 de 127 unidades lidas e zero achados. `bash tests/check-todo.sh --anchors TODO.md` mediu 77 âncoras válidas e a contagem conferiu com `todo-findings 77`. [Backlog](../../../TODO.md) · [Baseline](../../../tests/health-baseline.txt)

### Código sem uso

A varredura em linha encontrou uso local para as novas variáveis de falha e de separador e nenhuma função ou chamada órfã no delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta reutiliza o classificador de separadores e a extração compartilhada da célula de R3. |
| Type Safety | A | A comparação usa colunas numéricas no leitor e a célula completa como texto na saúde. |
| Error Handling | B | A saúde aceita a cópia isolada de R3 dentro do parágrafo e retorna rc 90 quando a tabela legítima aparece junto. |
| Security | A | O recorte teve zero ocorrências e zero erros na varredura. As novas sondas leem texto local. |
| Performance | A | A classificação acrescenta uma avaliação local da linha e as fixtures têm tamanho fixo. |
| Test Coverage | B | Os casos da r16 passaram, mas o novo contraste com texto após o separador escapa das fixtures. O controle negativo também aceitou a saída duplicada simulada. |
| Documentation | A | As unidades de prosa editadas conferem com os registros de execução e com o alcance das fixtures descritas. |
| **Overall** | **B** | A entrega fechou os casos anteriores e o contraste reproduzido ainda exige correção para a saúde distinguir o exemplo da tabela real. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Um separador dentro do item citado seguido de texto faz o leitor contar uma cópia de R3 que ainda pertence ao parágrafo. | [check-checkpoint.sh:1441](../../../tests/check-checkpoint.sh#L1441) |
| 2 | LOW | O controle negativo da saúde passa tanto com zero linhas quanto com duas linhas R3 devolvidas pelo leitor. | [check-health.sh:469](../../../tests/check-health.sh#L469) |

Para reproduzir o achado 1, acrescente imediatamente depois deste prefixo o cabeçalho, o delimitador e a linha R3 do checkpoint, na coluna 1.

```markdown
10. > 1.   A
    >      ***
    >      Texto
```

O Markdown-it-py 3.0.0 renderiza o separador dentro do item e conserva as três linhas seguintes de R3 no parágrafo que começa em `Texto`. O ramo que chama `markdown_break` esvazia `rest` e fecha o parágrafo. A linha `Texto` ainda está na margem do item, mas o leitor só admite que um novo parágrafo comece ali com a forma de sinais tratada no ramo seguinte. `bash tests/check-checkpoint.sh --rows <fixture>` retornou 0 nas duas versões. [Entrada](/tmp/sdd-r17-review.whoCh7/r17-asteriscos.md) · [HTML](/tmp/sdd-r17-review.whoCh7/r17-asteriscos.html) · [Medições](/tmp/sdd-r17-review.whoCh7/reader.tsv)

| Caso | Tabelas renderizadas | Células exatas na base | Células exatas no HEAD |
|---|---|---|---|
| Asteriscos, sublinhados ou hífens espaçados seguidos de texto | 0 | 0 | 1 |
| Cópia no parágrafo e tabela legítima após linha em branco | 1 | 1 | 2 |
| Texto seguido apenas de tabela externa separada | 1 | 1 | 1 |

Na cópia descartável, o recorte de `tests/check-health.sh` até o fim das asserções de R3 retornou 0 com a cópia isolada e 0 com a tabela externa isolada. Com a cópia e a tabela real juntas, retornou 90 com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. [Cópia isolada](/tmp/sdd-r17-review.whoCh7/r17-asteriscos-probe.log) · [Tabela externa isolada](/tmp/sdd-r17-review.whoCh7/r17-so-tabela-probe.log) · [Cópia e tabela](/tmp/sdd-r17-review.whoCh7/r17-copia-e-tabela-probe.log)

Para o achado 2, numa cópia isolada fiz o leitor devolver duas linhas R3 com rc 0 somente para o exemplo negativo da r16. A função intermediária devolveu rc 1 por falta de unicidade e o teste negou esse rc. O recorte da sonda retornou 0 e emitiu `R3 health check keeps quoted code open across lines`. O controle precisa exigir uma leitura bem-sucedida com zero linhas R3 e conferir a célula única quando houver uma tabela real depois do exemplo. [Experimento](/tmp/sdd-r17-review.whoCh7/reproduce.py) · [Saúde](/tmp/sdd-r17-review.whoCh7/r17-negativo-duplicado-probe.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R17 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); d=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` |

## O que virou incremento

- **R16 da r16**, entregue em `edf53e8852a6b302b1ea0fbe7411ff72912dffef`. Para `--` e `===` na segunda linha de código e para `- - -`, `___` e `***` antes da margem, o leitor passou de zero para uma célula exata. O controle com dois hífens após separador dentro da margem passou de uma para zero. O replay de R16 mediu `0 1 1 1`. [Comparação](/tmp/sdd-r17-review.whoCh7/reader.tsv) · [Replay](/tmp/sdd-r17-review.whoCh7/green.log)
- **R17** exige zero linhas para a cópia no parágrafo, uma célula exata no controle com tabela externa e distinção entre leitura vazia, duplicidade e erro do leitor. Conserva as duas marcas introduzidas em R16. Em cópia descartável com a primeira regressão adicionada, `SDD_MUTANT=1 bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R17` retornou 0 ao confirmar o vermelho `1 0 0 1 1` diante do esperado `0 1 1 1 1`. [Check vermelho](/tmp/sdd-r17-review.whoCh7/red-r17.log)

```text
| R17 | Distinguir o parágrafo após o separador citado e exigir leitura vazia bem-sucedida para o exemplo | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check preserves paragraphs after quoted thematic breaks$' <<< "$o"); b=$(grep -c '^  ok    R3 health check requires a successful empty read for quoted examples$' <<< "$o"); c=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); d=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); echo "$r $a $b $c $d"` → `0 1 1 1 1` | pending | — |
```

## O que foi refutado

- A hipótese de que os cinco casos positivos da r16 continuassem sem célula externa foi refutada pelo contraste entre `5e9af2812eea2f38cb661cf7a51621111ce98016` e `c5a2966ad524b08c7cf865ac30e55afe2a3617b3`. O renderizador mostrou uma tabela externa nos cinco, e o leitor no HEAD emitiu uma célula exata em cada caso. [Comparação](/tmp/sdd-r17-review.whoCh7/reader.tsv)
- A hipótese de que o separador sozinho produzisse a seleção indevida foi refutada ao retirar apenas a linha `Texto`. Com essa remoção, o renderizador mostra uma tabela externa e a célula única que o HEAD emite é legítima. [Controle](/tmp/sdd-r17-review.whoCh7/r17-sem-texto.html)

## Achados fora de escopo

A citação aninhada do achado 3 da r16 voltou a emitir uma célula em ambas as versões, sem tabela renderizada. O achado 4 da r16 sobre a evidência da varredura r15 também segue registrado. Ambos já estão abertos para esta missão. A contagem segue em 77. [Comparação](/tmp/sdd-r17-review.whoCh7/reader.tsv) · [Backlog](../../../TODO.md)

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

Executar R17 para distinguir o parágrafo após o separador citado e exigir que o controle negativo comprove uma leitura vazia bem-sucedida.

**Prosa de forma**

Nenhuma.

_Custo da revisão. Skill `codereview` 2.30.1 carregada do caminho solicitado. Dois scripts analisados em linha, com varredura de símbolos em linha. Um verificador `gpt-6.1-terra` leu 127 unidades em sete chamadas, com zero cortes._
