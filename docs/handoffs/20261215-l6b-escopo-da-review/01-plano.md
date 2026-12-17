---
missao: 20261215-l6b-escopo-da-review
data: 2026-12-15
---

# Plano — O PR explicita o limite da REVIEW sobre a prosa da DOCS

## Contexto verificado

`templates/pr-body.md` tem a tabela de evidências. `agents/sdd-publisher.md` define
o corpo no fluxo de publicação, e `commands/sdd-worker.md` define o ato `pr` no
fluxo de campanha. `tests/check-templates.sh` já mede o contrato do corpo e do chapéu.
A alteração da ordem das fases ampliaria o custo de toda missão por causa de um caso
que o próprio PR pode tornar visível.

### I1 — Expor no PR o escopo da REVIEW e da DOCS

Escrever primeiro a asserção no sensor de templates. O corpo deve identificar o SHA
revisado e declarar a cobertura da prosa escrita pela DOCS depois dele. Verificar
três situações nas instruções dos dois caminhos: arquivos de prosa posteriores ao
SHA, ausência de alterações posteriores e rodada legada sem SHA verificável.
Listar os caminhos entregues depois da REVIEW quando a comparação puder ser feita.
Manter a declaração perto das evidências existentes, com instruções iguais nos dois
produtores. A retirada da declaração ou da instrução de evidência ausente deve
reprovar o Check, em cópia isolada.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
| --- | --- | --- | --- |
| Confundir prosa posterior com revisão concluída | Média | Vincular a cobertura ao SHA e explicitar a evidência ausente | I1 |
| Divergência entre publicação direta e campanha | Média | Um contrato no template, conferido nos dois produtores pelo sensor | I1 |

## Verificação

Rodar o Check em árvore íntegra e em cópia com a declaração removida. A validação
da revisão registra o resultado nos dois casos. O catálogo de mutação fica para a
validação final.
