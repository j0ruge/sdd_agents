---
missao: 20261216-l6g-kit-guard-docs
atualizado: 2026-12-16 00:56
---

# Checkpoint — Integração externa de documentação no kit

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Provar e classificar a integração externa | `o=$(if grep -qF 'kit-guard: external docs fast-forward matrix' tests/check-autonomy.sh; then bash tests/check-autonomy.sh; fi); r=$?; a=$(grep -cxF '  ok    kit-guard: external docs fast-forward matrix' <<< "$o"); echo "$r $a"` → `0 1` | done | a0f5c76d792206d42825fad2a9fbfd3cd0912521 |
| R1 | Reconfere as pontas, os renomes e os caminhos exatos e conserva o par no aviso | `o=$(if grep -qF 'kit-guard FF no-journal keeps both heads in the warning' tests/check-autonomy.sh; then bash tests/check-autonomy.sh; fi); r=$?; a=$(grep -cxF -e '  ok    kit-guard FF todo-slot classifies the divergence and controls continuation' -e '  ok    kit-guard FF baseline-slot classifies the divergence and controls continuation' -e '  ok    kit-guard FF rename-source classifies the divergence and controls continuation' -e '  ok    kit-guard FF late-dirty classifies the divergence and controls continuation' -e '  ok    kit-guard FF no-journal keeps both heads in the warning' <<< "$o"); echo "$r $a"` → `0 5` | done | 1f3f2742d66728fcbe5c8a43b9e587854b11e074 |

## Insumos dos Checks da REVIEW (opcional)

Reexecutar I1. O sensor lê reflog, journal e ledger produzidos em execução.
