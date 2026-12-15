---
missao: 20261215-l6b-escopo-da-review
titulo: O PR explicita o limite da REVIEW sobre a prosa da DOCS
data: 2026-12-15
branch: feat/sdd-docs-review-scope
aprovacao: humano-2026-12-15
risk_links: v1
adr: none
ddd: n/a
kaizen_log: skipped
campaign: 20261117-zerar-as-issues
lot: L6b
---

# Missão — O PR explicita o limite da REVIEW sobre a prosa da DOCS

## Problema

A [issue #304](https://github.com/j0ruge/sdd_agents/issues/304) registra um erro na prosa
escrita depois da REVIEW, encontrado na revisão adicional do PR `dotp-remake#10`.
A ADR 0024 preserva a ordem REVIEW, DOCS e PR e deixa a decisão de como comunicar
essa diferença para este lote.

## Resultado esperado

O leitor do PR identifica o limite da REVIEW pelo SHA revisado e sabe quando há prosa
alterada depois dele, ou quando faltam os dados para determinar esse escopo. Os dois
caminhos de publicação compartilham o contrato do corpo do PR. A missão preserva a
ordem das fases e a quantidade de rodadas obrigatórias.

## Limite

Sem novo gate ou nova rodada automática. A verificação funcional usa o sensor existente
de templates. Os testes de mutação ficam para a validação final da campanha.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
| --- | --- | --- | --- |
| a | Grill sem perguntas abertas | ✅ | Duas decisões recomendadas no escopo da issue. |
| b | Kaizen e DDD avaliados | ✅ | Uma etapa pequena no sensor existente, sem novo ciclo de review. DDD é n/a por ser um contrato de apresentação. |
| c | Autocontenção | ✅ | O plano nomeia os arquivos, as três situações, a prova negativa e o checkpoint. |
| d | Forma e risco | ✅ | Um Check vermelho no HEAD de planejamento, com resultado 0 diante de 1, e riscos vinculados ao I1. |
| e | Versão aplicável | ✅ | `JIRA_ENABLED=false`. |
| f | Decisão de arquitetura | ✅ | `adr: none` foi aceito. O lote preserva a ADR 0024. |

## Decisões do grill

1. Reaproveitar o corpo do PR para tornar visível o limite da revisão. É a alternativa
   de menor custo registrada na issue e preserva a ordem da ADR 0024.
   - answer: (recommended)

2. Declarar a ausência de evidência quando a rodada legada não registrar `reviewed_head`.
   Isso evita atribuir cobertura a um SHA que o publisher não conseguiu verificar.
   - answer: (recommended)

3. Registrar o contrato e as provas no checkpoint. A divulgação delimita a revisão
   sem mudar o tempo de execução da suíte, e a rodada não mede ganho operacional para o Kaizen Log.
   - answer: (recommended)

## Princípios do plano

A [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md)
orientou a escolha. O template, os dois produtores e o sensor já existem. A mudança
é de apresentação de evidência e preserva a arquitetura da ADR 0024.
