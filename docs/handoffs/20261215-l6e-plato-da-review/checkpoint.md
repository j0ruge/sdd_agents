---
missao: 20261215-l6e-plato-da-review
---

# Checkpoint — A REVIEW distingue achados persistentes de progresso com a mesma nota

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Vincular o progresso aos achados e ao intervalo efetivamente avaliado | `if grep -qF -- 'delta boot lists commits without a recorded review increment' tests/check-dry-run.sh && result=$(tests/check-dry-run.sh) && grep -qxF -- '  ok    delta boot lists commits without a recorded review increment' <<< "$result" && tests/check-templates.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | pending | — |
