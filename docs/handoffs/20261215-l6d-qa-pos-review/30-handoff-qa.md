---
missao: 20261215-l6d-qa-pos-review
fase: QA
status: done
data: 2026-12-15 16:00
gate: "tests/check-gates.sh e tests/check-dry-run.sh verificaram as rotas da QA em 9b234cb2."
qa_tested_head: 9b234cb2e095d5ac69733df1feb5887dfd4f1ad1
---

# Handoff QA · L6d

## TL;DR

Os sensores confirmaram que uma correção fora do handoff reabre a QA. Uma alteração
restrita aos artefatos da missão preserva o veredito. O reteste da jornada ativa
atualiza o relatório antes do fechamento.

## Casos verificados

| Cenário | Resultado |
|---|---|
| Correção restrita ao handoff da missão | A QA preserva o veredito. |
| Correção em múltiplos commits com alteração de comportamento antes da nota final | O gate pede revalidação. |
| Handoff atualizado com referência a um commit antigo | O gate exige evidência da árvore revisada. |
| `skipped` legado restaurado após a correção | O gate pede revalidação pela rota aplicável. |
| Handoff novo com relatório antigo | A jornada precisa de reteste. |
| Rename para fora da pasta da missão | A projeção volta ao reteste. |
| Relatório atualizado depois do reteste | A QA volta a liberar a REVIEW. |

Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/gates-exact.log` e `dry-run-exact.log`.
