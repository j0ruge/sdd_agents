---
missao: 20261127-sdd-worker-headless
atualizado: 2026-12-04 12:54
---

# Checkpoint — Operar a campanha SDD sem terminal

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Lançamento, posse e retomada | `if python3 -B tests/check-worker-headless.py lifecycle >/dev/null; then echo green; else echo red; fi` → `green` | done | dcd826c2 |
| I2 | Dois lotes sob delegação full | `if python3 -B tests/check-worker-headless.py full >/dev/null; then echo green; else echo red; fi` → `green` | done | 3f2b1a8e |
| R1 | Identificar a posse e permitir parada segura quando a sessão sobrevive ao supervisor | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    supervisor loss keeps a verifiable owner and allows safe recovery' <<< "$o"; then echo green; else echo red; fi` → `green` | done | d6eb0e39 |
| R2 | Achados 2–4 da r1: diagnóstico da recusa, parada sob leitura ambígua e prestação de contas | `if a=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    delegation refusal after ownership records one stop without a success exit' <<< "$a" && b=$(python3 -B tests/check-worker-headless.py full) && grep -Fxq '  ok    ambiguous merge recovery retains the intent and stops before another mutation' <<< "$b" && grep -Fxq '  ok    final report records known spend and signed cost exception' <<< "$b"; then echo green; else echo red; fi` → `green` | done | c6bd2bd7 |
| R3 | Recusar consulta e parada de campanha sobre a posse de um runner comum | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign control ignores a live pipeline owner and stops only the campaign' <<< "$o"; then echo green; else echo red; fi` → `green` | done | d5bfeea4 |
| R4 | Distinguir encerramento concorrente do dono de falha do ambiente ao solicitar parada | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign stop handles owner exit before pidfd open and before signal' <<< "$o"; then echo green; else echo red; fi` → `green` | done | a40f1444 |
| R5 | Distinguir a troca de dono da ausência de posse quando a sessão sobrevive ao supervisor durante o stop | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign stop reports owner change when the verified session survives' <<< "$o"; then echo green; else echo red; fi` → `green` | done | 8609cf04 |
| R6 | Diagnosticar parada sem dono e falha ao admitir campanha | `if o=$(python3 -B tests/check-worker-headless.py lifecycle) && grep -Fxq '  ok    campaign stop diagnoses missing coordination state without creating it' <<< "$o" && grep -Fxq '  ok    headless admission logs a metadata failure and cleans its temporary file' <<< "$o"; then echo green; else echo red; fi` → `green` | done | 61cab4e02300 |


## Incrementos de fix (QA e REVIEW)

QA registra F<n> com regressão e nova caminhada. REVIEW registra R<n> por achado crítico ou alto e agrupa os menores por rodada. Atualizar a linha após o commit com seu SHA curto, sem crases.
