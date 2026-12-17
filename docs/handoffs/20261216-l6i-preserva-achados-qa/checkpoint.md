---
missao: 20261216-l6i-preserva-achados-qa
atualizado: 2026-12-16 12:02
---

# Checkpoint — A QA reabre e o achado do handoff refutado chega inteiro ao PR

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Reabrir a QA, preservar o handoff rastreado e transportar o item completo ao PR | `o=$(bash tests/check-gates.sh 2>&1); rc=$?; n=$(grep -c '^  ok    refuted QA reopens and its archived kit item reaches the PR whole$' <<< "$o"); echo "$rc $n"` → `0 1` | done | f66e06987f1cf32d4ed24cf7df715a395e3546ca |
| R1 | Verificar os espelhos instalados dos dois chapéus | `cmp -s agents/sdd-qa.md .claude/agents/sdd-qa.md; q=$?; cmp -s agents/sdd-publisher.md .claude/agents/sdd-publisher.md; p=$?; echo "$q $p"` → `0 0` | done | c6c5d20b8e3420791f18d06eebe2b1d89d31ff61 |

## Insumos dos Checks da REVIEW (opcional)

O Check exercita Git, a derivação de fases e o corpo de um PR simulado em uma fixture dinâmica. A REVIEW executa a célula.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` quando houver defeito sanável. A REVIEW acrescenta `R<n>` conforme os achados da rodada. As notas de execução seguem em `checkpoint-notas.md`.
