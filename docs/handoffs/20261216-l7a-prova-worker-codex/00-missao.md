---
missao: 20261216-l7a-prova-worker-codex
titulo: Comprovar a entrega do worker Codex e baixar a issue 466
 data: 2026-12-16
versao:
branch: codex/l7a-prova-worker-codex
aprovacao: humano-2026-12-16
risk_links: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L7a
---

# Missão — Comprovar a entrega do worker Codex e baixar a issue 466

## Problema (Gemba)

O item em `TODO.md:29` ainda descreve o worker como exclusivo do Claude. O merge `57bba7d3` do PR #511 já pertence à `main`. O checkpoint da entrega registra a regressão Claude, o handoff de PR identifica a revisão testada e o piloto nativo registra a retomada do planner e a parada antes de publicar. Falta vincular o item aberto à entrega comprovada. A fila canônica atribui essa baixa à L7a.

## Métrica

Antes do merge da L7a, exatamente um marcador `RESOLVED by 57bba7d3` no corpo do item da #466, com as provas do #511 íntegras e a suíte funcional verde. No pós-merge, o item sai da catraca e a consulta à #466 retorna `CLOSED`.

## Resultado esperado

Quem revisar a baixa consegue ir do item ao commit integrado, identificar qual revisão passou pela suíte e conferir como terminou a campanha real no Codex. O piloto terminou em `PR needs worker publish`, com `rc=2`, zero remotos e zero sessões de publicação. A campanha encerra a #466 pelo fluxo de pós-merge.

## Fora de escopo

Reimplementação, novo piloto pago, publicação do repositório piloto e mudanças no runner, nos sensores, na delegação ou no orçamento. O catálogo integral de mutação fica para o fechamento da campanha.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | A decisão abaixo fixa a prova, o marcador e a rodada funcional. |
| b | Checklist kaizen e decisão de DDD | ✅ | K1–K8 abaixo. A missão trata do registro de uma entrega. |
| c | Plano passa no teste de autocontenção | ✅ | A partir dos caminhos e do Check destes três arquivos, o planner reproduziu o vermelho e o controle positivo em memória. |
| d | Todo incremento tem Check executável, vermelho no HEAD, e vínculos de risco válidos | ✅ | Forma e riscos passaram. I1 imprimiu 1 na base b9a681c0, com esperado 0. |
| e | Versão confirmada ou Jira desativado | ✅ | `JIRA_ENABLED=false`. |
| f | ADR decidida | ✅ | `adr: none`. A baixa aplica contratos existentes. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Conferidos histórico Git, três artefatos da entrega e asserções dos sensores atuais. |
| K2 | Problema declarado com métrica | ✅ | O item ainda aberto passa a ter um marcador associado ao merge comprovado. |
| K3 | Desperdícios identificados e cortados | ✅ | Reuso do piloto e da regressão. A suíte roda nos gates habituais. |
| K4 | Fatiamento incremental | ✅ | I1 entrega o vínculo e verifica o seu alcance em um commit. |
| K5 | Check por artefato | ✅ | O Check compara os três arquivos com a versão integrada e lê o marcador dentro do item. |
| K6 | Jidoka | ✅ | Divergência de ancestralidade, evidência, regressão funcional ou autorização interrompe o ato correspondente. |
| K7 | SDCA | ✅ | O checkpoint preserva a prova reproduzível. O fluxo existente do TODO rege a baixa. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registra o antes/depois medido de I1 e referencia esta missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. O incremento registra uma entrega existente e usa os contratos atuais do worker e do TODO.

## Decisões do grill (não re-litigar)

1. Question 00f67d6056b042eca51335b01d7f72a1
   - question: Que comprovação deve sustentar a baixa da #466 no pós-merge da L7a?&#10;&#10;A) Recomendo um único incremento. O Check confirma que o merge \`57bba7d3\` do PR #511 pertence à \`main\`, confere no \`record-I2.md\` a retomada do piloto Codex e a parada com \`rc=2\` sem publicação, e vincula a regressão Claude à suíte aprovada no #511 e aos sensores atuais. Com a prova verde, o incremento marca o item da #466 no \`TODO.md\` com \`RESOLVED by 57bba7d3\`. A suíte funcional roda no gate normal.&#10;&#10;B) Exigir também, antes de marcar o \`TODO.md\`, uma execução isolada dos sensores atuais de Claude e da publicação separada do Codex, com os resultados registrados na missão. Isso produz evidência específica no HEAD da L7a e repete parte da suíte do gate.
   - answer: (other: Recomendo um único incremento. O Check confirma que o merge \`57bba7d3\` do PR #511 pertence à \`main\`, confere no \`record-I2.md\` a retomada do piloto Codex e a parada com \`rc=2\` sem publicação, e vincula a regressão Claude à suíte aprovada no #511 e aos sensores atuais. Com a prova verde, o incremento marca o item da #466 no \`TODO.md\` com \`RESOLVED by 57bba7d3\`. A suíte funcional roda no gate normal.)

## Pendências para o humano

Nenhuma decisão de escopo em aberto. A aprovação segue pelo gate regular após o relay materializar e validar o plano.
