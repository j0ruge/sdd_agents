---
missao: 20261215-l6b-escopo-da-review
---

# Checkpoint — O PR explicita o limite da REVIEW sobre a prosa da DOCS

| ID | Incremento | Check (comando → esperado) | Status | Commit |
| --- | --- | --- | --- | --- |
| I1 | Expor no PR o escopo da REVIEW e da DOCS | `if grep -qF -- 'PR body discloses the review scope' tests/check-templates.sh && tests/check-templates.sh >/dev/null; then echo 1; else echo 0; fi` → `1` | done | b40f15de |
