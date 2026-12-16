---
missao: 20261216-l6j-incremento-longo
fase: DOCS
status: done
data: 2026-12-16 14:52
gate: "O checklist foi conferido na ADR, nas fontes, nos espelhos, no template, no pipeline e no TODO."
---

# Handoff DOCS · L6j

O plano passa ao operador o comando longo, o Check e a forma de
registrar a conclusão. O runner informa a espera pelo incremento
e libera a próxima linha após o checkpoint indicar uma prova válida.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Decisão | ADR 0033 | ✅ | O título carrega a responsabilidade do operador. |
| Planner e executor | Fontes e espelhos em `.claude/agents/` | ✅ | As instruções concordam na ordem física e na vez do operador. |
| Retomada | `templates/checkpoint.md` e `docs/failure-modes.md` | ✅ | O procedimento registra a prova, marca `done` e retoma a missão. |
| Observabilidade | `docs/pipeline.md` | ✅ | A categoria `operator-increment` aparece no vocabulário do ledger. |
| Aprendizado | `KAIZEN_LOG.md` | ✅ | O registro contém o RED e o GREEN nas portas públicas. |
| Backlog | `TODO.md` | ✅ | O achado da #376 carrega o commit da correção e as 66 âncoras conferiram. |

[Revisão](40-review-r1.md)

A R2 conferiu a contagem da sessão anterior à espera do operador.
[Revisão](40-review-r2.md)

A R3 conferiu a base integrada e a projeção do TODO.
[Revisão](40-review-r3.md)

A R4 registra as regras do pager com aviso de ADR e após retry. [Revisão](40-review-r4.md)
