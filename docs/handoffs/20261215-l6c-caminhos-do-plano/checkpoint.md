---
missao: 20261215-l6c-caminhos-do-plano
---

# Checkpoint — O plano encaminha caminhos protegidos à fase autorizada

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Encaminhar destinos protegidos à fase autorizada | `if grep -qF -- 'plan preserves protected harness paths' tests/check-templates.sh && tests/check-templates.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | done | 57f93fb0 |
| R1 | Recusar instruções incompletas que preservam o início da frase | `if grep -qF -- 'protected-path assertions reject incomplete instructions' tests/check-templates.sh && tests/check-templates.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | done | 33670ec9 |
