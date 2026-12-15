---
missao: 20261215-l6d-qa-pos-review
fase: QA
status: done
data: 2026-12-15 18:21
gate: "O sensor da QA confirmou o retorno ao reteste após mudar um submódulo. O sensor do runner Codex confirmou a seleção de REVIEW e a evidência da suíte em 670a96b3."
qa_tested_head: 670a96b322e56b2214fb82dbb70def1ebe482e5a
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

## Medição da projeção

| Cenário no mesmo fixture | Retornos a `QA:exec` na base | Retornos a `QA:exec` com a correção |
|---|---|---|
| Alteração restrita ao handoff | 0 | 0 |
| Arquivo movido do handoff para fora da pasta | 0 | 1 |
| Relatório fechado atualizado após a correção | 0 | 0 |

Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/gates-exact.log` e `dry-run-exact.log`.

## Reteste de R1

| Cenário | Retornos a `QA:exec` antes de R1 | Retornos a `QA:exec` depois de R1 |
|---|---|---|
| Alteração restrita ao handoff com nome da missão iniciado por barra | 1 | 0 |
| Alteração fora do handoff após o `R<n>` registrado | 0 | 1 |

Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/dry-run-r1-red.log` e `dry-run-r1-exact.log`.

## Reteste de R2

| Cenário | Retornos a `QA:exec` antes de R2 | Retornos a `QA:exec` depois de R2 |
|---|---|---|
| Novo commit de produto após o relatório e o fechamento do reteste | 0 | 1 |
| Reversão desse commit, restaurando a árvore avaliada | 0 | 0 |

Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/dry-run-r2-red.log`,
`dry-run-r2-green.log` e `gates-r2-green.log`.

## Reteste de R3 e R4

O sensor do runner Codex deriva REVIEW depois que o fixture registra a QA da
candidata. O cenário `valid` reutiliza a suíte executada no mesmo HEAD, e os
cenários com evidência inválida voltam a executá-la.

| Cenário no mesmo fixture | Retornos à QA na base | Retornos à QA com a correção |
|---|---|---|
| Novo commit no submódulo com `diff.ignoreSubmodules=all` | 0 | 1 |

Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/r4-codex-green.log`,
`r4-gates-red.log` e `r4-gates-green.log`.
