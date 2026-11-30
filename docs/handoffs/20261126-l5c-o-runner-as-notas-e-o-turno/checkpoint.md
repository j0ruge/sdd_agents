---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
atualizado: 2026-11-30 19:26
---

# Checkpoint — O runner, as notas, o plano e o turno

> Cada Check exige o rc da suíte e a ocorrência de cada asserção nominal. A célula Commit recebe o SHA nu, depois do commit. Estados válidos: `pending`, `doing`, `done` e `blocked`.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Delimitar e completar a tabela de notas | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    grade table boundaries and required criteria agree$' <<< "$o"); echo "$r $a"` → `0 1` | done | bceac57a |
| I2 | Reler os Checks concluídos na REVIEW | `o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    review replays completed checks and reports drift$' <<< "$o"); echo "$r $a"` → `0 1` | done | 7862a9cf |
| I3 | Medir âncoras e números na árvore de mescla | `o=$(bash tests/check-todo.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    projected merge checks anchors and item numbers$' <<< "$o"); echo "$r $a"` → `0 1` | done | 8016c436 |
| I4 | Vincular o push à prova da mescla | `o=$(bash tests/check-templates.sh 2>&1); r=$?; a=$(grep -c '^  ok    publisher verifies the projected todo before each push$' <<< "$o"); echo "$r $a"` → `0 1` | done | af9bb52f |
| I5 | Recusar aprovação com alterações externas | `o=$(bash tests/check-gates.sh 2>&1); r=$?; a=$(grep -c '^  ok    approval refuses external changes before writing$' <<< "$o"); echo "$r $a"` → `0 1` | done | 59d02c78 |
| I6 | Vincular cada mitigação ao checkpoint | `o=$(bash tests/check-gates.sh 2>&1); r=$?; a=$(grep -c '^  ok    new plans bind each risk to a check or a destination$' <<< "$o"); echo "$r $a"` → `0 1` | done | 6ca59ad5 |
| I7 | Entregar as duas regras no turno comum | `o=$(bash tests/check-dry-run.sh 2>&1); r=$?; a=$(grep -c '^  ok    phase prompts carry bash timeout rules$' <<< "$o"); b=$(grep -c '^  ok    phase prompts require literal removal targets$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 1b6f504b |
| I8 | Escolher a forma disponível do grill | `o=$(bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    planner skill discovery covers split combined and absent forms$' <<< "$o"); echo "$r $a"` → `0 1` | done | 5b0c3385 |
| R1 | Diagnosticar antes da execução um Git que não projeta a mescla | `o=$(bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    preflight detects missing merge-tree write-tree before publication$' <<< "$o"); p=$(bash tests/check-templates.sh 2>&1); s=$?; b=$(grep -c '^  ok    publisher verifies the projected todo before each push$' <<< "$p"); echo "$r $a $s $b"` → `0 1 0 1` | done | 53fd54a8 |
| R2 | Cobrir a identidade da branch, a versão do rascunho e o piso do sensor | `o=$(bash tests/check-templates.sh 2>&1); r=$?; a=$(grep -c '^  ok    publisher refuses an unexpected branch before push$' <<< "$o"); b=$(grep -c '^  ok    review template floor notices missing assertions$' <<< "$o"); p=$(python3 tests/check-codex-planner.py PlannerTest.test_new_draft_requires_risk_link_version 2>&1); s=$?; c=0; [[ "$p" == *"Ran 1 test in "* && "$p"$'\n' == *$'\nOK\n'* ]] && c=1; echo "$r $a $b $s $c"` → `0 1 1 0 1` | done | c2a8db59 |

> Atualizar a linha depois do commit. As notas de execução do layout separado ficam em `checkpoint-notas.md`, em ordem de acréscimo.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` com teste de regressão e nova caminhada da jornada afetada. A REVIEW acrescenta `R<n>` com Check discriminante e identifica o achado na rodada. O executor implementa e commita o fix antes de fechar a linha. Quando um R altera uma contagem anterior, o commit registra por que a propriedade continua coberta. A rodada seguinte relê os Checks `done` antes da nota.
