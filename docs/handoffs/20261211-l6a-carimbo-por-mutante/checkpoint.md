---
missao: 20261211-l6a-carimbo-por-mutante
atualizado: 2026-12-11 12:44
---

# Checkpoint — O health repete somente os mutantes que precisam de medição

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Provar o reúso por mutante | `if tests/check-mutation.sh --reuse-selftest >/dev/null 2>&1; then echo 1; else echo 0; fi` → `1` | done | 0b2b7f9f |
| I2 | Ligar a decisão ao health e ao carimbo | `if grep -qF -- '--mutation-reuse-selftest)' tests/check-health.sh && tests/check-health.sh --mutation-reuse-selftest >/dev/null; then echo 1; else echo 0; fi` → `1` | done | e5003b1a |
| I3 | Demonstrar paridade e ganho no catálogo real | `if bash docs/handoffs/20261211-l6a-carimbo-por-mutante/pilot-check.sh >/dev/null 2>&1; then echo 1; else echo 0; fi` → `1` | pending | — |
