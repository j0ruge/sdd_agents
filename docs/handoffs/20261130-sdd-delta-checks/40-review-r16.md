---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 16
status: done
sessao: 01a25a0a-7524-76c2-a8b1-c3446458f00a
data: 2026-12-09 06:55
gate: No HEAD limpo `5e9af2812eea2f38cb661cf7a51621111ce98016`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 18 Checks aprovados em 3103 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1307 s, com `suite green`. Error Handling e Overall permaneceram em B. Test Coverage e Documentation caíram para B. R16 ficou pending. A queda interrompe o ciclo de REVIEW e pede decisão humana.
reviewed_head: 5e9af2812eea2f38cb661cf7a51621111ce98016
---

# Review — rodada r16 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R15 corrigiu os dois casos da r15. Quando o código recuado continua na linha seguinte, o novo ramo pode omitir a tabela externa. O ramo também perde a tabela após separadores com espaços, sublinhados ou asteriscos. R16 reúne os dois achados do delta. O backlog recebeu outros dois registros. Error Handling ficou em **B**.

## Nota da rodada

Apliquei `/codereview:codereview base=8dc14658219112c812c29d59f5d047b5509e878e` no Codex usando o fluxo da skill com o delta congelado. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou essa base. O recorte contém três commits e seis caminhos. Examinei os dois scripts e, com um verificador, 123 unidades de três documentos, incluindo a célula de R15 como contrato executável. Usei o extrato do boot para as notas de execução. A QA inicial exercitou três jornadas de CLI no SHA `331b09c09e9a1c73e487228ab96d9a8fa1b24c11`. [QA](30-handoff-qa.md#o-que-foi-feito) · [EXEC](20-handoff-exec.md#correção-da-décima-quinta-review) · [REVIEW r15](40-review-r15.md#achados-da-rodada)

No HEAD limpo `5e9af2812eea2f38cb661cf7a51621111ce98016`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 18 Checks aprovados em 3103 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1307 s, com `suite green`. Executei o replay integral explícito e a suíte em paralelo. O resultado do EXEC era de outra árvore e o revisor mediu o próprio HEAD. A etapa Codex campaign and planner registrou três cenários opcionais como `skipped`. [Replay](/tmp/sdd-r16-review.1hJmb2/green.log) · [Suíte](/tmp/sdd-r16-review.1hJmb2/suite.log)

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

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. Comparei as marcas das células com as testemunhas de QA e com os registros de I1–I3. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

| Risco | Check | Asserção e evidência |
|---|---|---|
| Nenhum insumo fechado e igual no par histórico | I1 | A marca de seleção exige execução sem evidência válida. O piloto complementar demonstrou o caso positivo, com 10 execuções no modo integral e 9 no seletivo, R1 e R2 executados e vereditos iguais. |
| Omissão de insumo transitivo ou alteração de arquivo compartilhado | I1 | A fixture mede nova execução por incerteza de insumos ou ambiente e por mudança do arquivo compartilhado para os Checks que dependem dele. |
| Perda da origem do resultado em reúsos sucessivos | I2 | A fixture de três rodadas vincula I1 à primeira execução e observa nova execução quando falta uma passagem intermediária. |
| Divergência de Check ou execução da suíte fica escondida | I2 | A fixture mede esperado `pass`, observado `different`, rc 1 dos Checks e suíte integral com rc 0. |
| Prova da REVIEW ou de outro SHA aceita na integração | I2 | A fixture mede `review-ci` independente, com recusa de status e de recibo de outro SHA e aceitação do controle no SHA publicado. |
| Suíte atribuída a outro comando, SHA ou contexto | I3 | A testemunha conta uma chamada com prova válida e duas sem prova. HEAD, modo, comando, árvore, ambiente e origem divergentes forçam execução integral. |
| Reúso suprime a suíte da integração | I3 | O worker mede uma execução integral própria de `review-ci` no HEAD publicado, inclusive com prova válida na REVIEW. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 5 | 230 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o recorte autorizado. [Saída JSON](/tmp/sdd-r16-review.1hJmb2/secrets.json)

### Código, testes e documentação

| Arquivo | Evidência conferida |
|---|---|
| `tests/check-checkpoint.sh` | `bash -n` e `shellcheck -S warning` retornaram 0. O leitor `--rows` foi comparado nas duas versões com `markdown-it-py` 3.0.0 e tabelas habilitadas. |
| `tests/check-health.sh` | `bash -n` e `shellcheck -S warning` retornaram 0. As oito entradas da sonda de R15 medem a célula exata, a cópia isolada e a cópia seguida de tabela real. Os cenários adicionais exercitam o mesmo leitor pelo consumidor. |
| `checkpoint.md` | `bash tests/check-checkpoint.sh --check docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` aceitou as 18 linhas no HEAD revisado. O Check de R15 combina o rc da sonda com as marcas de R15 e R14. |
| `20-handoff-exec.md` | As reproduções confirmaram os contrastes de R15 descritos no EXEC. A suíte do executor foi medida na árvore da entrega, conforme registrado no handoff. |
| `40-review-r15.md` | Os dois achados abertos foram reproduzidos na base e fechados no HEAD. A seção de credenciais traz as contagens e os dois scanners. O resultado bruto ficou sem referência. |

### Varredura de código sem uso

A condição alterada consome `markdown_break` e atualiza `example_paragraph`, usado na decisão sobre a próxima linha. `REVIEW_R3_DASH_FAILURE` alimenta o diagnóstico da sonda. A inspeção do delta encontrou uso para os símbolos introduzidos e preservados. [Leitor](../../../tests/check-checkpoint.sh#L1441) · [Sonda](../../../tests/check-health.sh#L427)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta reutiliza `markdown_break` e a leitura da célula exata compartilhada com as demais sondas de saúde. |
| Type Safety | A | O leitor conserva o cálculo numérico das colunas e a sonda compara a célula inteira como texto. |
| Error Handling | B | O leitor perde uma tabela externa após a continuação de um bloco de código ou após separadores recuados com outros formatos. A saúde retorna rc 90 nos casos reproduzidos. |
| Security | A | As reproduções passam a célula como texto e a varredura do recorte registrou zero ocorrências e zero erros. |
| Performance | A | O ramo acrescenta comparações locais sobre a linha carregada e a sonda tem um conjunto fixo de entradas. |
| Test Coverage | B | R15 fechou os casos anteriores. A sonda segue verde sem medir a continuação do código ou os separadores adicionais que fazem a seleção falhar. |
| Documentation | B | O EXEC identifica os controles que mediu. A r15 informa o resultado da varredura de credenciais sem apontar a saída que produziu as contagens. |
| **Overall** | **B** | O commit de R15 fechou os dois casos da rodada anterior. A saúde ainda recusa checkpoints válidos nos contrastes registrados em R16. |

Error Handling e Overall mantiveram B. Test Coverage e Documentation caíram de A para B. O commit `70b6010c` entregou os dois contrastes da r15. A queda nas notas interrompe o avanço automático da REVIEW conforme o contrato da fase.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Após uma linha de três hífens abrir código recuado fora da margem do item, uma segunda linha de `--` ou `===` reabre um parágrafo usando a margem do item já encerrado. A tabela externa desaparece da leitura de saúde. | [check-checkpoint.sh:1443](../../../tests/check-checkpoint.sh#L1443) |
| 2 | MEDIUM | O ramo alterado chama `markdown_break` só após filtrar por hífens contíguos ou sinais de igual. Linhas de `- - -`, `___` e `***` antes da margem fecham o item e abrem código recuado no Markdown, mas o leitor deixa o parágrafo aberto. | [check-checkpoint.sh:1442](../../../tests/check-checkpoint.sh#L1442) |
| 3 | MEDIUM | Uma citação aninhada depois do marcador do item deixa a cópia de R3 passar na sonda. O comportamento ocorre nas duas versões e vem do cálculo anterior de profundidade. | [check-checkpoint.sh:1463](../../../tests/check-checkpoint.sh#L1463) |
| 4 | LOW | O relatório r15 informa contagem zero de ocorrências e erros na varredura de credenciais. A seção carece de vínculo para a evidência original. | [40-review-r15.md:62](40-review-r15.md#L62) |

Para reproduzir o achado 1, ponha o cabeçalho, o separador e a linha R3 do checkpoint imediatamente após o prefixo abaixo. O renderizador fecha a lista interna e mantém as duas linhas no mesmo bloco de código dentro da citação. A tabela fica no nível externo. Trocar `--` por `===` produz a mesma divergência. [Roteiro](/tmp/sdd-r16-review.1hJmb2/cases.py) · [Entrada](/tmp/sdd-r16-review.1hJmb2/r16-code-then-dash.md) · [HTML](/tmp/sdd-r16-review.1hJmb2/r16-code-then-dash.html)

```markdown
10. > 1.   A
    >     ---
    >      --
```

Para o achado 2, mantenha a primeira linha desse prefixo e use apenas a segunda linha, com cinco espaços após `>` e `- - -` no lugar de `---`. Repita com `___` e `***`. O renderizador produz código recuado seguido da tabela externa. O filtro do ramo de R15 impede a classificação desses três formatos pelo auxiliar que já normaliza espaços e reconhece os marcadores. [Entrada](/tmp/sdd-r16-review.1hJmb2/r16-spaced-dashes.md) · [HTML](/tmp/sdd-r16-review.1hJmb2/r16-spaced-dashes.html)

`bash tests/check-checkpoint.sh --rows <fixture>` retornou rc 0 nas duas versões para os casos abaixo. A tabela registra quantas células R3 exatas o comando emitiu. Nos quatro casos confirmados pelo consumidor, `bash tests/check-health.sh` retornou 90 com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint`. [Comparação do leitor](/tmp/sdd-r16-review.1hJmb2/cases.tsv) · [Saúde](/tmp/sdd-r16-review.1hJmb2/consumer-final.tsv)

| Caso | Tabelas externas renderizadas | Células exatas na base | Células exatas no HEAD |
|---|---|---|---|
| R15, `---` antes da margem com espaços | 1 | 0 | 1 |
| R15, `---` antes da margem com tabulação | 1 | 0 | 1 |
| R15, `--` após a abertura do item com código | 0 | 1 | 0 |
| R15, mesma cópia seguida de tabela real separada | 1 | 2 | 1 |
| R16, `---` antes da margem seguido por `--` ou `===` | 1 | 1 | 0 |
| R16, `- - -`, `___` ou `***` antes da margem | 1 | 0 | 0 |
| Controle, linha em branco depois do bloco de duas linhas | 1 | 1 | 1 |

O achado 3 aparece com `10. > 1. > A` e, na linha seguinte, quatro espaços, `>`, cinco espaços e `--`. A tabela imediatamente seguinte fica no texto da citação. O leitor emite uma célula exata na base e no HEAD, e a sonda aceita a cópia isolada com rc 0. Com uma tabela externa real separada por linha em branco, a sonda encontra duas células e retorna 90. [Entrada](/tmp/sdd-r16-review.1hJmb2/r16-nested-quote.md) · [HTML](/tmp/sdd-r16-review.1hJmb2/r16-nested-quote.html) · [Saúde](/tmp/sdd-r16-review.1hJmb2/consumer-final.tsv)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R16 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` |

## O que virou incremento

- **R15 da r15** foi entregue em `70b6010c`. Os controles com espaço e tabulação passaram a emitir a célula externa. A cópia isolada após dois hífens passou a emitir zero, e a cópia seguida de tabela real passou a emitir somente a célula real. [Comparação do leitor](/tmp/sdd-r16-review.1hJmb2/cases.tsv) · [Replay de R15](/tmp/sdd-r16-review.1hJmb2/green.log)
- **R16** exige a célula externa exata para o bloco recuado de duas linhas e para os três formatos adicionais, além da marca já entregue em R15. Na cópia descartável com as duas asserções da reprodução sobre o leitor de `5e9af2812eea2f38cb661cf7a51621111ce98016`, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R16` retornou 0 ao confirmar um Check vermelho. A saída da célula foi `1 0 0 1` para o esperado `0 1 1 1`. [Check vermelho](/tmp/sdd-r16-review.1hJmb2/r16-final-red.log) · [Diagnósticos das duas asserções](/tmp/sdd-r16-review.1hJmb2/r16-probe-failures.log)

```text
| R16 | Preservar a tabela externa depois de linhas sucessivas de código recuado e de separadores Markdown em citações | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check keeps quoted code open across lines$' <<< "$o"); b=$(grep -c '^  ok    R3 health check reads tables after additional quoted breaks$' <<< "$o"); c=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | pending | — |
```

## O que foi refutado

- A hipótese de que R15 ainda aceitasse a cópia após dois hífens no item que começa com código foi refutada. No HEAD, o leitor emitiu zero para a cópia isolada e uma célula exata quando a tabela real veio após uma linha em branco. Três hífens no mesmo ponto conservaram a seleção da tabela externa. [Medições](/tmp/sdd-r16-review.1hJmb2/cases.tsv)
- A hipótese de que a regressão dependesse de formatação inválida da tabela foi refutada pelo controle que acrescenta uma única linha em branco. A mesma tabela continua no nível externo no renderizador e passa a produzir uma célula exata para a saúde. [HTML do controle](/tmp/sdd-r16-review.1hJmb2/r16-code-then-dash-external-separated.html) · [Saúde](/tmp/sdd-r16-review.1hJmb2/consumer-final.tsv)

## Achados fora de escopo

Os achados 3 e 4 foram registrados no backlog em 2026-12-09. O primeiro está ancorado na classificação de citações fora das linhas alteradas. O segundo trata da rastreabilidade da prosa da r15. A contagem de saúde acompanha as duas novas entradas. [Backlog](../../../TODO.md) · [Baseline](../../../tests/health-baseline.txt)

## Pendências / Decisions for a Human

Decidir se o EXEC deve seguir com R16 diante de Error Handling ainda em B e da queda em Test Coverage e Documentation. O checkpoint deixa o incremento pronto para uma retomada.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

Executar R16 se a revisão for retomada. O contraste de citação aninhada está no backlog.

**Prosa de forma**

Vincular a saída original da varredura da r15 quando estiver disponível, conforme o backlog.

_Custo da revisão. Skill `codereview` 2.30.1. Análise funcional e varredura de símbolos em linha. Um verificador `gpt-6.1-terra` cobriu 123 unidades em 10 chamadas e registrou zero cortes._
