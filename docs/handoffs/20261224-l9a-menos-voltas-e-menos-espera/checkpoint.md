---
missao: 20261224-l9a-menos-voltas-e-menos-espera
atualizado: 2026-12-25 05:59
---

# Checkpoint — Menos voltas e menos espera

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | A REVIEW lê o aviso simples, o mecanismo antigo sai e o ato review espera os bots | `a=$(bash tests/check-autonomy.sh 2>&1); w=$(bash tests/check-worker.sh 2>&1); x=$(grep -c '^  ok    the REVIEW session reads the green suite note too$' <<< "$a"); v=$(grep -c '^  ok    the runner carries no REVIEW suite evidence mechanism$' <<< "$a"); y=$(grep -c '^  ok    worker review-suite prints the green suite note in any repo$' <<< "$w"); z=$(grep -c '^  ok    command: the review act waits for the bots before review-ci$' <<< "$w"); p=$(grep -c '^## I1 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$x $v $y $z $p"` → `1 1 1 1 1` | done | 85e840c1 |
| I2 | Recibo do plano e teto do turno do Codex | `o=$(bash tests/check-codex-runner.sh 2>&1); a=$(grep -c '^  ok    plan readback ignores a blank line before fix rows$' <<< "$o"); b=$(grep -c '^  ok    Codex turn limit follows CODEX_MAX_TURN_SECONDS$' <<< "$o"); p=$(grep -c '^## I2 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$a $b $p"` → `1 1 1` | done | d97fe224 |
| I3 | Os Checks leem a suíte verde do gate | `c=$(bash tests/check-checkpoint.sh 2>&1); a=$(bash tests/check-autonomy.sh 2>&1); h=$(bash tests/check-hat.sh 2>&1); t=$(bash tests/check-templates.sh 2>&1); w=$(grep -c '^  ok    rule: --green --suite-log answers a merged-output sensor from the green suite of this commit$' <<< "$c"); x=$(grep -c '^  ok    a green suite leaves its commit beside its log$' <<< "$a"); y=$(grep -c '^  ok    hat: the planner, the reviewer and the QA write Checks in the form the suite log answers$' <<< "$h"); z=$(grep -c '^  ok    checkpoint.md: the merged-output Check form is the one the suite log answers$' <<< "$t"); p=$(grep -c '^## I3 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$w $x $y $z $p"` → `1 1 1 1 1` | done | ff563bf3 |
| I4 | Aviso de mesmo lugar e prova geradora do leitor da DOCS | `a=$(bash tests/check-autonomy.sh 2>&1); g=$(bash tests/check-gates.sh 2>&1); x=$(grep -c '^  ok    REVIEW and QA are told the places two or more fix items touched$' <<< "$a"); k=$(grep -c '^  ok    the kit names bash and python functions in its hunk headers$' <<< "$a"); y=$(grep -c '^  ok    generated DOCS checklists let no pending row through$' <<< "$g"); r=$(grep -c 'executablebooks/markdown-it-py' README.md); p=$(grep -c '^## I4 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$x $k $y $r $p"` → `1 1 1 1 1` | done | c67c3b67 |
| I5 | A QA não reabre pelo próprio registro | `o=$(bash tests/check-gates.sh 2>&1); a=$(grep -c '^  ok    QA revalidation ignores the records written after its verdict$' <<< "$o"); b=$(grep -c '^  ok    QA revalidation still follows docs subfolders, agents and code$' <<< "$o"); p=$(grep -c '^## I5 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$a $b $p"` → `1 1 1` | done | 4eff86fd |
| F1 | Executar a célula inteira quando o log cobre apenas parte dos sensores, conforme F1 em 30-handoff-qa.md | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: partial suite coverage reruns the whole Check and records execution$' <<< "$o"` → `1` | done | 5f0bd15b |
| R1 | Vincular o log ao produtor que realmente executou os sensores compatíveis, conforme o achado #1 de r1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite log provenance matches the compatible producer$' <<< "$o"` → `1` | done | c9ffc12c |
| R2 | Preservar ordem, efeitos e cobertura integral ao projetar uma célula pelo log, conforme o achado #2 de r1 | `o=$(bash tests/check-checkpoint.sh 2>&1); a=$(grep -c '^  ok    rule: suite replay respects ordered Check inputs and single execution$' <<< "$o"); b=$(grep -c '^  ok    rule: suite replay rejects indirect partial coverage$' <<< "$o"); echo "$a $b"` → `1 1` | done | 7ec3d723 |
| F2 | Executar a célula que conta a prova atualizada pelo sensor e repetir a jornada F2 em 30-handoff-qa.md | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay reruns a Check that reads proof written by a sensor$' <<< "$o"` → `1` | done | 7d058128 |
| R3 | Preservar a ordem efetiva entre os sensores respondidos pela suíte, conforme o achado 1 da r2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay preserves sensor order with dependent captures$' <<< "$o"` → `1` | done | 15f4f006 |
| R4 | Compartilhar a execução do sensor no fallback de projeções divergentes, conforme o achado 2 da r2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite projection mismatches share a live sensor run$' <<< "$o"` → `1` | done | 60398543 |
| R5 | Recusar a projeção de capturas que dependem de estado preparado por passo anterior omitido, conforme o achado 1 da r3 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay rejects state prepared before captured sensors$' <<< "$o"` → `1` | done | 36ce44fe |

## Insumos dos Checks da REVIEW (opcional)

Sem opt-in para reúso seletivo nesta missão. Executar as células.

## Incrementos de fix (QA e REVIEW)

QA acrescenta `F<n>` para regressão reproduzida e re-walk da jornada afetada. REVIEW acrescenta `R<n>` conforme o contrato da rodada. Escreva o Check de cada um na forma `o=$(bash tests/check-<nome>.sh 2>&1); grep -c '^  ok    <asserção>$' <<< "$o"`. As notas e as provas de execução ficam em `checkpoint-notas.md` e nos handoffs.
