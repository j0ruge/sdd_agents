---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 15
status: done
sessao: 01a25988-b470-7243-bb88-307aaaeae9f8
data: 2026-12-09 04:33
gate: No HEAD limpo `8dc14658219112c812c29d59f5d047b5509e878e`, `tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 17 Checks aprovados em 3075,53 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1348,75 s, com `suite green`. Error Handling ficou em B, com R15 pending.
reviewed_head: 8dc14658219112c812c29d59f5d047b5509e878e
---

# Review — rodada r15 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

R14 corrigiu os três falsos positivos da r13. O leitor passou a omitir a tabela externa depois de uma linha de hífens que abre código recuado. Após código recuado dentro do item, dois hífens em texto ainda fazem o leitor selecionar uma cópia de R3. R15 reúne os dois casos confirmados. Error Handling e Overall ficaram em **B**.

## Nota da rodada

Apliquei `codereview base=fe09c95afb4f98b145a0d165c39cee86e220a616`. `bin/sdd review-base 20261130-sdd-delta-checks` confirmou a base. O delta tem três commits e sete caminhos. A análise funcional abrangeu os dois scripts alterados e o conteúdo de máquina do checkpoint e da r13. Um verificador cobriu 14 unidades do EXEC e do backlog. Para as notas, usei o extrato fornecido no boot. A QA inicial validou três jornadas de CLI em `331b09c09e9a1c73e487228ab96d9a8fa1b24c11`. [REVIEW r13](40-review-r13.md) · [EXEC](20-handoff-exec.md#décima-quarta-review) · [QA](30-handoff-qa.md#o-que-foi-feito)

No HEAD limpo `8dc14658219112c812c29d59f5d047b5509e878e`, `tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` retornou 0 com 17 Checks aprovados em 3075,53 s. `tests/run-all.sh` retornou 0 nas 21 etapas em 1348,75 s, com `suite green`. Error Handling ficou em B, com R15 pending. O replay integral explícito executou os 17 Checks da tabela. O checkpoint carece de declarações elegíveis de insumos, e esta rodada executou o TEST_CMD porque faltava prova válida de execução anterior no mesmo HEAD e contexto. As duas medições ocorreram em paralelo. A etapa Codex campaign and planner registrou 3 casos `skipped`. [Replay](/tmp/sdd-r15-review.n88ZOl/green.log) · [Suíte](/tmp/sdd-r15-review.n88ZOl/suite.log)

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

### Vínculos de risco

`tests/check-checkpoint.sh --risks-required docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. As asserções nominais de I1, I2 e I3 e os contrastes documentados pela QA medem as sete mitigações. O piloto histórico complementa I1 com a comparação exigida no plano. [Plano](01-plano.md#riscos-e-não-feitos) · [QA](30-handoff-qa.md#o-que-foi-feito) · [Piloto de I1](record-I1.md) · [Registro de I2](record-I2.md) · [Piloto de I3](record-I3.md)

| Risco | Check | Propriedade medida |
|---|---|---|
| Nenhum insumo fechado e igual no par histórico | I1 | A asserção mede a seleção. O piloto complementar verificou insumos fechados de I2 e mediu dez execuções no integral e nove no seletivo, com R1 e R2 executados e vereditos iguais. |
| Omissão de insumo ou alteração em arquivo compartilhado | I1 | A testemunha mede nova execução quando os insumos ou o ambiente ficam incertos e em todos os Checks que dependem de um arquivo compartilhado alterado. |
| Perda da execução original ao reutilizar em sequência | I2 | Na terceira rodada, I1 aponta para a primeira. Uma passagem intermediária ausente obriga nova execução de I1. |
| Divergência omitida ou suíte integral evitada | I2 | A fixture registra I2, `pass` esperado, `different` observado, rc 1 agregado e a suíte concluída com rc 0. |
| Prova da REVIEW ou de outro SHA usada na integração | I2 | A fixture observa a execução independente da suíte e verifica status e recibo no SHA publicado. Cada controle de SHA divergente recusa a integração. |
| Suíte atribuída a outro contexto | I3 | Alteração de HEAD, modo, comando, árvore, ambiente ou origem da prova força uma execução integral. A testemunha mede uma chamada com prova válida e duas quando falta a prova. |
| Reúso suprime a execução de integração | I3 | `review-ci` executa uma suíte própria no HEAD publicado mesmo quando a REVIEW consumiu uma prova válida. |

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 7 | 324 | 0 | 0 | PASS |

Regex e Gitleaks examinaram o delta.

### Código, testes e documentação

| Arquivo | Evidência conferida |
|---|---|
| `tests/check-checkpoint.sh` | `bash -n` e `shellcheck -S warning` passaram. Os casos reproduzidos abaixo exercitam `--rows`, o leitor que a saúde usa para conferir a célula de R3. |
| `tests/check-health.sh` | `bash -n` e `shellcheck -S warning` passaram. O delta acrescenta dez entradas à sonda, com comparação pela célula inteira e exigência de seleção única. |
| `checkpoint.md` | `tests/check-checkpoint.sh --check docs/handoffs/20261130-sdd-delta-checks/checkpoint.md` aprovou as 17 linhas no HEAD revisado. R14 exige rc 0 da sonda e as marcas de R14 e R13. |
| `20-handoff-exec.md`, `40-review-r13.md` e `TODO.md` | A reprodução confirmou os controles de R14 descritos no EXEC. O fechamento de R12 no backlog aponta para o commit que restringiu sua descrição. `tests/check-todo.sh --check TODO.md --allow-empty` validou 75 âncoras. |

### Varredura de código sem uso

`quote_paragraph` participa da decisão sobre o marcador ordenado. `REVIEW_R3_MARGIN_FAILURE` acumula os diagnósticos usados para decidir a marca de R14. A varredura dos símbolos introduzidos no delta encontrou uso para ambos. [Leitor](../../../tests/check-checkpoint.sh#L1455) · [Sonda](../../../tests/check-health.sh#L420)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O delta mantém o cálculo de colunas no leitor compartilhado e a comparação da célula no consumidor. |
| Type Safety | A | O leitor compara margens numéricas e a sonda trata a célula integral como texto. |
| Error Handling | B | A saúde perde uma tabela externa válida e aceita a cópia isolada que segue dois hífens em texto. A cópia seguida da tabela real provoca rc 90. |
| Security | A | As reproduções passam as células como dados. Regex e Gitleaks encontraram zero credenciais no recorte. |
| Performance | A | A classificação usa o prefixo da linha já carregada e acrescenta comparações locais de margem. |
| Test Coverage | A | R14 cobre os três falsos positivos anteriores, a seleção da célula exata e os controles de abertura, margem e recuo. A lacuna reproduzida tem Check vermelho em R15. |
| Documentation | A | As unidades alteradas do EXEC descrevem os controles efetivamente medidos, e o item de prosa de R12 aponta para o commit da correção. |
| **Overall** | **B** | R14 fecha o achado funcional anterior. Os dois casos reproduzidos nesta rodada mantêm Error Handling abaixo de A. |

Documentation subiu de B para A. Error Handling e Overall mantiveram B. O commit `6aab6371` fecha os três casos funcionais da r13 e evita que a melhora dependa só da nota.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Uma linha de hífens antes da margem do item preserva o estado de parágrafo mesmo quando abre código recuado. A tabela externa válida fica invisível para a saúde. | [check-checkpoint.sh:1441](../../../tests/check-checkpoint.sh#L1441) |
| 2 | MEDIUM | Após código recuado no item, dois hífens que começam texto são tratados como encerramento de parágrafo. A saúde aceita a cópia isolada de R3 e acusa duplicidade quando existe também a tabela real. | [check-checkpoint.sh:1443](../../../tests/check-checkpoint.sh#L1443) |

Para o achado 1, escreva `10. > 1.   A`, seguido de quatro espaços, `>`, cinco espaços e `---`. Acrescente na coluna 1 o cabeçalho, o separador e a linha R3 do checkpoint, sem linha em branco. `markdown-it-py` 3.0.0 com tabelas habilitadas fecha a lista interna, renderiza `---` como código recuado dentro da citação e produz a tabela externa. A linha de hífens começa na coluna 10 e o conteúdo do item começa na 11, contando a partir de zero. O teste de limite do delta deixa o parágrafo aberto. A variante com tabulação na linha de hífens também perde R3. [Entrada](/tmp/sdd-r15-review.n88ZOl/hifens-antes-da-margem.md) · [HTML](/tmp/sdd-r15-review.n88ZOl/hifens-antes-da-margem.html) · [Tabulação](/tmp/sdd-r15-review.n88ZOl/hifens-antes-da-margem-com-tab.md)

Para o achado 2, escreva `10. > -     Text`, seguido de quatro espaços, `>`, cinco espaços e `--`. Acrescente a mesma tabela sem linha em branco. O renderizador coloca `--` e a cópia de R3 no texto do item, depois do código recuado. A condição `rest ~ /^-/` encerra o estado de parágrafo para dois hífens. Esse comportamento já ocorre na base e persiste no ramo alterado por R14. Com três hífens na mesma posição, o renderizador separa a tabela externa e o leitor emite R3. [Entrada](/tmp/sdd-r15-review.n88ZOl/code-two-hyphens.md) · [HTML](/tmp/sdd-r15-review.n88ZOl/code-two-hyphens.html) · [Controle de três hífens](/tmp/sdd-r15-review.n88ZOl/code-three-hyphens.html)

`bash tests/check-checkpoint.sh --rows <arquivo-da-fixture>` retornou 0 nas duas versões para cada entrada. A tabela conta as células R3 exatas comparadas com o Check real. [Medições](/tmp/sdd-r15-review.n88ZOl/fixture-reader.tsv)

| Caso | Tabelas externas renderizadas | Células R3 na base | Células R3 no HEAD |
|---|---|---|---|
| `---` antes da margem, espaços | 1 | 1 | 0 |
| `---` antes da margem, tabulação | 1 | 1 | 0 |
| `---` na margem do item normal | 1 | 1 | 1 |
| `===` antes da margem do item normal | 0 | 1 | 0 |
| `--` após código recuado | 0 | 1 | 1 |
| `---` após código recuado | 1 | 1 | 1 |

Em cópias descartáveis do HEAD, `bash tests/check-health.sh` retornou 90 com `SENSOR-BROKEN  cannot read a unique R3 Check from the mission checkpoint` tanto ao omitir a única tabela externa do achado 1 quanto ao selecionar a cópia do achado 2 junto de uma tabela real separada por linha em branco. Com a cópia isolada, retornou 0 e emitiu as marcas de vínculo à célula real e de R14. Uma linha em branco antes da tabela do achado 1 restaurou o rc 0. [Roteiro](/tmp/sdd-r15-review.n88ZOl/consumer-final.py) · [Medições da saúde](/tmp/sdd-r15-review.n88ZOl/health-final.tsv) · [Omissão](/tmp/sdd-r15-review.n88ZOl/final-health-externa-omitida.log) · [Duplicidade](/tmp/sdd-r15-review.n88ZOl/final-health-copia-e-tabela-real.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R15 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- **R14 da r13** foi entregue em `6aab6371`. As três cópias isoladas da r13, com `2.` no parágrafo, `===` antes da margem e cinco espaços após o marcador seguidos de `===`, passaram de uma célula indevida na base para zero no HEAD. Os controles de tabela externa emitiram a célula exata. O replay de R14 registrou `0 1 1`. [Medições](/tmp/sdd-r15-review.n88ZOl/fixture-reader.tsv)
- **R15** reúne os achados 1 e 2. A asserção deve exigir uma célula exata para a tabela externa após código recuado com espaços ou tabulação, nenhuma R3 quando só houver a cópia após dois hífens e uma célula exata quando a tabela real seguir a cópia. Deve preservar os controles de três hífens na margem e de `===` e a marca de R14. No HEAD revisado, em cópia descartável, `bash tests/check-checkpoint.sh --red docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --only R15` mediu um Check e retornou 0. A célula observou `0 0 1` para o esperado `0 1 1`. [Check vermelho](/tmp/sdd-r15-review.n88ZOl/r15-red.log)

```text
| R15 | Distinguir código recuado de parágrafo em linhas de hífens de listas citadas | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check distinguishes quoted dash blocks from paragraph text$' <<< "$o"); b=$(grep -c '^  ok    R3 health check preserves list margins in quoted paragraphs$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- A hipótese de que todo sublinhado fora da margem deva encerrar a citação é refutada pelo controle com `===`. O renderizador mantém a cópia no texto, e o HEAD emite zero R3. Na mesma abertura de item, `--` antes da margem também continua no texto e produz zero R3 no HEAD. O contraste com `---` mede um bloco de código recuado e uma tabela externa. [HTML do controle](/tmp/sdd-r15-review.n88ZOl/iguais-antes-da-margem.html) · [Medições](/tmp/sdd-r15-review.n88ZOl/fixture-reader.tsv)
- A hipótese de que o backlog ainda cobrava a generalização de R12 foi refutada pela marca `RESOLVED by fe09c95a`. O texto do EXEC aponta para controles com recuo adicional, e a marca registra o fecho no ciclo de vida do backlog. [Backlog](../../../TODO.md#comentário-e-registro) · [EXEC](20-handoff-exec.md#tldr)

## Achados fora de escopo

Nenhum achado novo para o backlog.

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

**CRITICAL**

Nenhuma.

**HIGH**

Nenhuma.

**MEDIUM e LOW**

R15 registra os contrastes de hífens e preserva a marca de R14.

**Prosa de forma**

Nenhum achado.

**Fora do escopo da verificação de prosa**

Nenhum achado nas unidades delegadas. O verificador registrou zero cortes.

_Custo da revisão. Skill `codereview` 2.30.3 instalada, conferida contra a cópia local 2.30.1. Análise dos scripts e varredura em linha. Um verificador `gpt-6.1-terra` analisou 14 unidades com 30 chamadas declaradas._
