---
missao: 20261215-l6f-qa-sem-interface
atualizado: 2026-12-15 22:16
---

# Checkpoint — QA de achados de lógica

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Encaminhar o achado de lógica ao EXEC | `q=$(sed -n '/^## 3[.] /,/^## 4[.] /p' agents/sdd-qa.md); if grep -qF 'The executor writes the regression test in the TEST_CMD suite' <<< "$q" && grep -qF 'read the matching F<n> entry in 30-handoff-qa.md' agents/sdd-executor.md && tests/check-hat.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | done | ffcda50d7193661d791ae8addcfc56b4b87bb31f |
| R1 | Corrigir as fontes de reprodução e os SHAs da publicação | `qa=$(sed -n '/^## 4[.] /,/^## 5[.] /p' agents/sdd-qa.md); if grep -qF 'When no BUG record exists, including in a project with an interface' <<< "$qa" && grep -qF 'A jornada de QA foi avaliada em' docs/handoffs/20261215-l6f-qa-sem-interface/50-pr.md && tests/check-hat.sh >/dev/null && tests/check-dry-run.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | done | 6b26212f1b92ebd084c09e7c833a7fe98a4c3892 |

Atualizar a linha depois do commit e gravar o hash nu na coluna Commit. As notas seguem o layout da missão.

## Insumos dos Checks da REVIEW (opcional)

A REVIEW reexecuta a célula I1, que confirma as instruções e executa `tests/check-hat.sh`. A jornada completa está em `01-plano.md`, seção Verificação end-to-end.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta F<n> sanável à tabela com regressão e reteste da jornada no Check. A REVIEW acrescenta R<n> conforme os achados da rodada. Uma linha `pending` devolve o trabalho ao EXEC.
