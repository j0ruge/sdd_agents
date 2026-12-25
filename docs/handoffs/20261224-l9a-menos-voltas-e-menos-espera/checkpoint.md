---
missao: 20261224-l9a-menos-voltas-e-menos-espera
atualizado: 2026-12-25 16:33
---

# Checkpoint — Menos voltas e menos espera

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | A REVIEW lê o aviso simples, o mecanismo antigo sai e o ato review espera os bots | `a=$(bash tests/check-autonomy.sh 2>&1); w=$(bash tests/check-worker.sh 2>&1); x=$(grep -c '^  ok    the REVIEW session reads the green suite note too$' <<< "$a"); v=$(grep -c '^  ok    the runner carries no REVIEW suite evidence mechanism$' <<< "$a"); y=$(grep -c '^  ok    worker review-suite prints the green suite note in any repo$' <<< "$w"); z=$(grep -c '^  ok    command: the review act waits for the bots before review-ci$' <<< "$w"); p=$(grep -c '^## I1 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$x $v $y $z $p"` → `1 1 1 1 1` | done | 85e840c1 |
| I2 | Recibo do plano e teto do turno do Codex | `o=$(bash tests/check-codex-runner.sh 2>&1); a=$(grep -c '^  ok    plan readback ignores a blank line before fix rows$' <<< "$o"); b=$(grep -c '^  ok    Codex turn limit follows CODEX_MAX_TURN_SECONDS$' <<< "$o"); p=$(grep -c '^## I2 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$a $b $p"` → `1 1 1` | done | d97fe224 |
| I4 | Aviso de mesmo lugar e prova geradora do leitor da DOCS | `a=$(bash tests/check-autonomy.sh 2>&1); g=$(bash tests/check-gates.sh 2>&1); x=$(grep -c '^  ok    REVIEW and QA are told the places two or more fix items touched$' <<< "$a"); k=$(grep -c '^  ok    the kit names bash and python functions in its hunk headers$' <<< "$a"); y=$(grep -c '^  ok    generated DOCS checklists let no pending row through$' <<< "$g"); r=$(grep -c 'executablebooks/markdown-it-py' README.md); p=$(grep -c '^## I4 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$x $k $y $r $p"` → `1 1 1 1 1` | done | c67c3b67 |
| I5 | A QA não reabre pelo próprio registro | `o=$(bash tests/check-gates.sh 2>&1); a=$(grep -c '^  ok    QA revalidation ignores the records written after its verdict$' <<< "$o"); b=$(grep -c '^  ok    QA revalidation still follows docs subfolders, agents and code$' <<< "$o"); p=$(grep -c '^## I5 ' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md); echo "$a $b $p"` → `1 1 1` | done | 4eff86fd |
| R8 | Retirar o reúso do log da suíte pelos Checks (I3 e os consertos F1 a F4 e R1 a R7), conforme a decisão 11 do 00-missao.md | `a=$(grep -c -- '--suite-log' tests/check-checkpoint.sh); b=$(grep -c -- '--suite-log' agents/sdd-reviewer.md); c=$(grep -c 'logfile.head' bin/sdd); d=$(grep -c '^red_beside()' tests/check-checkpoint.sh); echo "$a $b $c $d"` → `0 0 0 1` | done | 0839c968 |
| F5 | Preservar a linha em branco já aprovada no recibo ao acrescentar um conserto. Reprodução e re-walk em [F5](30-handoff-qa.md#f5--o-recibo-recusa-um-fix-após-uma-linha-em-branco-já-aprovada) | `o=$(bash tests/check-codex-runner.sh 2>&1); grep -c '^  ok    plan readback accepts a fix after one approved and one added blank line$' <<< "$o"` → `1` | done | 93b70039 |
| R9 | Recusar uma linha em branco acrescentada antes de um conserto já registrado, conforme o achado 1 de [r5](40-review-r5.md#reprodução-de-r9) | `o=$(bash tests/check-codex-runner.sh 2>&1); grep -c '^  ok    plan readback rejects a blank line added before an existing fix row$' <<< "$o"` → `1` | done | 1f539c8d |
| R10 | Testar a leitura de um recibo emitido antes do inventário com entrada legada fixa, conforme o achado 1 de [r6](40-review-r6.md#reprodução-do-achado-1) | `o=$(bash tests/check-codex-runner.sh 2>&1) && grep -c '^  ok    plan readback verifies receipts issued before the fix inventory$' <<< "$o"` → `1` | done | 17fc305b |
| F6 | Preservar o checkout quando a configuração ignora só o nome antigo do log. Reprodução e novo percurso pelo verbo público em [F6](30-handoff-qa.md#f6--o-log-do-review-suite-suja-o-checkout-e-reprova-uma-suíte-verde) | `o=$(bash tests/check-worker.sh 2>&1) && grep -c '^  ok    worker review-suite preserves a clean checkout when only the old log name is ignored$' <<< "$o"` → `1` | done | 822105a1 |
| R11 | Executar a suíte quando o destino do log não está disponível e preservar a árvore durante chamadas sobrepostas, conforme os achados 1 e 2 da [r7](40-review-r7.md#achados-da-rodada) | `o=$(bash tests/check-worker.sh 2>&1) && { a=$(grep -c '^  ok    worker review-suite runs when the log directory cannot be created$' <<< "$o"); b=$(grep -c '^  ok    overlapping worker review-suite calls do not expose unignored logs$' <<< "$o"); echo "$a $b"; }` → `1 1` | done | f2c5de1f |

## Insumos dos Checks da REVIEW (opcional)

Sem opt-in para reúso seletivo nesta missão. Executar as células.

## Incrementos de fix (QA e REVIEW)

QA acrescenta `F<n>` para regressão reproduzida e re-walk da jornada afetada. REVIEW acrescenta `R<n>` conforme o contrato da rodada. Escreva o Check de cada um na forma `o=$(bash tests/check-<nome>.sh 2>&1); grep -c '^  ok    <asserção>$' <<< "$o"`. As notas e as provas de execução ficam em `checkpoint-notas.md` e nos handoffs.
