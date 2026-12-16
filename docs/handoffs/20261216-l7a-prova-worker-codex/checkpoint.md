---
missao: 20261216-l7a-prova-worker-codex
atualizado: 2026-12-16 20:12
---

# Checkpoint — Comprovar a entrega do worker Codex e baixar a issue 466

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Vincular o item da #466 à entrega comprovada no PR #511 | `d=docs/handoffs/20261124-worker-codex; m=57bba7d3; git merge-base --is-ancestor "$m" main && git merge-base --is-ancestor 0991ba2 "$m" && git diff --quiet "$m" -- "$d/record-I2.md" "$d/checkpoint.md" "$d/50-pr.md" && grep -Fq 'Claude preserves valid config precedence' tests/check-codex-runner.sh && grep -Fq 'even signed Codex PR delegation does not launch a publishing session' tests/check-codex-runner.sh && grep -Fq 'Claude still sums measured USD' tests/check-worker.sh && awk '/^[^ ]/{item=index($0,"- [ ] **Missão: fazer o worker de campanhas funcionar também no Codex**")==1} item && / RESOLVED by 57bba7d3$/{n++} END{exit n!=1}' TODO.md; echo $?` → `0` | done | b35da23191465c59ada3eee0b9a7338be85d80b5 |

## Insumos dos Checks da REVIEW (opcional)

I1 consulta o histórico Git e a referência `main`. A REVIEW reexecuta a célula.

## Incrementos de fix (QA e REVIEW)

A QA e a REVIEW acrescentam `F<n>` ou `R<n>` à tabela quando um achado exigir correção conforme seus contratos.
