---
missao: 20261216-l6i-preserva-achados-qa
fase: DOCS
status: done
data: 2026-12-16 11:43
gate: "O checklist foi conferido para a receita, o publisher, o exemplo de PR, o registro de melhora e o item resolvido."
---

# Handoff DOCS · L6i

O operador arquiva o handoff refutado na própria missão. O publisher
encontra a evidência e leva a descrição com as continuações ao PR.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Recuperação | `agents/sdd-qa.md` | ✅ | O procedimento verifica o destino, move o handoff e reabre o caminho da QA. |
| Publicação | `agents/sdd-publisher.md` e `templates/pr-body.md` | ✅ | Os dois documentos pedem o item inteiro e mostram sua continuação. |
| Pipeline | `docs/pipeline.md` | ✅ | A receita, as continuidades e a contagem por marcador concordam com as portas existentes. |
| Aprendizado | `KAIZEN_LOG.md` | ✅ | O registro contém o RED e o GREEN do cenário. |
| Backlog | `TODO.md` | ✅ | O achado da #396 referencia `f66e06987f1cf32d4ed24cf7df715a395e3546ca` e as 67 âncoras conferiram. |

[Revisão](40-review-r1.md)

A R2 conferiu a sincronização dos dois espelhos e a regra de
contexto que mantém o handoff arquivado disponível ao publisher.
[Revisão](40-review-r2.md)
