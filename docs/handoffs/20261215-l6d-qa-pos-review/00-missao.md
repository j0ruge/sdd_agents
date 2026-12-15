---
missao: 20261215-l6d-qa-pos-review
titulo: A QA revalida o veredito quando a revisão muda o que foi testado
data: 2026-12-15
branch: fix/qa-revalidates-review-fixes
aprovacao: humano-2026-12-15
risk_links: v1
adr: none
ddd: n/a
kaizen_log: skipped
campaign: 20261117-zerar-as-issues
lot: L6d
---

# Missão — A QA revalida o veredito quando a revisão muda o que foi testado

## Problema

A [issue #259](https://github.com/j0ruge/sdd_agents/issues/259) registra que um `R<n>` feito depois
da QA pode deixar o veredito anterior válido na leitura do runner. A D21 da missão
`20261012-a-rota-da-qa` registrou o risco tanto para uma jornada já concluída quanto para `skipped`.
Naquela missão, um reteste improvisado levou 1.144 segundos e custou US$ 7,19.

## Resultado esperado

O runner identifica se o estado coberto pela QA mudou após um `R<n>` concluído. Se a mudança alcança
uma área que a QA ainda precisa avaliar, a fase volta ao responsável pela evidência. Se o delta se
limita aos handoffs da missão, o veredito atual continua válido e o fluxo segue sem abrir sessões.

## Decisões do grill

1. Recomendação. Registrar o commit avaliado pela QA e usar o delta completo até o candidato atual.
   O único recorte dispensado é a pasta de handoff da própria missão. Uma evidência anterior sem
   commit utilizável continua no fluxo existente até aparecer um `R<n>` concluído ainda não coberto.
   - answer: (recommended)
2. Recomendação. Usar a rota existente da QA. Com interface e jornada ativa, a evidência de reteste
   é o relatório da missão. Com `qa: skipped` no plano ou sem interface, `QA:close` reavalia o
   veredito. Um `status: skipped` sem declaração no plano volta à rota aplicável ao projeto e ao
   relatório. A QA preserva o fluxo atual de `F<n>`.
   - answer: (recommended)

## Fora de escopo

O sensor mede as transições e a quantidade de sessões que seriam abertas com fixtures locais.
O catálogo de mutação fica para a validação final da campanha.
