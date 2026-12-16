---
missao: 20261215-l6d-qa-pos-review
---

# Checkpoint — A QA revalida o veredito quando a revisão muda o que foi testado

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Revalidar o veredito quando a revisão altera a árvore avaliada pela QA | `if grep -qF -- 'QA revalidation follows the reviewed tree' tests/check-gates.sh && gates=$(tests/check-gates.sh) && grep -qxF -- '  ok    QA revalidation follows the reviewed tree' <<< "$gates" && routes=$(tests/check-dry-run.sh) && grep -qxF -- '  ok    review corrections reopen the affected QA route' <<< "$routes"; then echo 1; else echo 0; fi` → `1` | done | 9b234cb2 |
| R1 | Comparar toda a árvore atual com caminhos canônicos, inclusive depois de um R só de handoff | `if grep -qF -- 'review freshness uses the normalized candidate' tests/check-dry-run.sh && routes=$(tests/check-dry-run.sh) && grep -qxF -- '  ok    review freshness uses the normalized candidate' <<< "$routes"; then echo 1; else echo 0; fi` → `1` | done | 3aad3011 |
| R2 | Revalidar a árvore mesmo depois de um reteste concluído | `if grep -qF -- 'review freshness rechecks the candidate after a retest' tests/check-dry-run.sh && routes=$(tests/check-dry-run.sh) && grep -qxF -- '  ok    review freshness rechecks the candidate after a retest' <<< "$routes"; then echo 1; else echo 0; fi` → `1` | done | e6055139 |
| R3 | Registrar a QA da árvore candidata no fixture de reúso da suíte | `if log=$(tests/check-codex-runner.sh 2>&1) && grep -q '^  ok    review reuses only a verified full suite on the same head$' <<< "$log"; then echo 1; else echo 0; fi` → `1` | done | 07c027cc |
| R4 | Incluir mudanças de submódulos na candidata e revalidar a evidência da QA | `if gates=$(tests/check-gates.sh 2>&1) && grep -q '^  ok    QA sees a submodule commit regardless of diff display settings$' <<< "$gates"; then echo 1; else echo 0; fi` → `1` | done | 670a96b3 |
