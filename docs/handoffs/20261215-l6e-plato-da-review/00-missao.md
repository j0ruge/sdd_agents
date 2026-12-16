---
missao: 20261215-l6e-plato-da-review
titulo: A REVIEW distingue achados persistentes de progresso com a mesma nota
data: 2026-12-15
branch: fix/review-tracks-later-findings
aprovacao: humano-2026-12-15
risk_links: v1
adr: none
ddd: n/a
kaizen_log: skipped
campaign: 20261117-zerar-as-issues
lot: L6e
---

# Missão — A REVIEW distingue achados persistentes de progresso com a mesma nota

## Problema

A [issue #263](https://github.com/j0ruge/sdd_agents/issues/263) registra um caso em que a nota
permaneceu em B enquanto diferentes achados eram resolvidos. O agente hoje trata a repetição das
letras como motivo de parada. A presença de alterações sem vínculo com `R<n>` também pode mudar
o que a rodada avaliou.

## Resultado esperado

A decisão de interromper uma revisão considera os achados que seguem abertos, as correções que
já têm prova e o escopo efetivamente avaliado. O boot da rodada delta mostra os commits do intervalo
que não correspondem ao campo Commit de um `R<n>` concluído.

## Decisões do grill

1. Recomendação. Comparar achados abertos pela classe e pela falha que descrevem, usando a nota
   como sinal adicional. Um achado novo pode exigir a próxima rodada mesmo com a mesma nota.
   - answer: (recommended)
2. Recomendação. A lista do boot registra o que o checkpoint comprova. O revisor identifica os
   artefatos do fluxo, os commits intermediários de uma correção e as mudanças independentes
   antes de decidir se os escopos são comparáveis.
   - answer: (recommended)
