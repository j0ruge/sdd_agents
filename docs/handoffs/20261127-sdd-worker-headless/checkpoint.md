---
missao: 20261127-sdd-worker-headless
atualizado: 2026-12-03 17:11
---

# Checkpoint — Operar a campanha SDD sem terminal

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Lançamento, posse e retomada | `if python3 -B tests/check-worker-headless.py lifecycle >/dev/null; then echo green; else echo red; fi` → `green` | done | dcd826c2 |
| I2 | Dois lotes sob delegação full | `if python3 -B tests/check-worker-headless.py full >/dev/null; then echo green; else echo red; fi` → `green` | done | 3f2b1a8e |

## Incrementos de fix (QA e REVIEW)

QA registra F<n> com regressão e nova caminhada. REVIEW registra R<n> por achado crítico ou alto e agrupa os menores por rodada. Atualizar a linha após o commit com seu SHA curto, sem crases.
