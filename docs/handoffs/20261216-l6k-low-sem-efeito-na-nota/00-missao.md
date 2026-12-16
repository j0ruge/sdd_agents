---
missao: 20261216-l6k-low-sem-efeito-na-nota
titulo: A REVIEW registra o LOW dispensável e reserva a EXEC para consertos requeridos
data: 2026-12-16
versao:
branch: codex/l6k-low-sem-efeito-na-nota
aprovacao: humano-2026-12-16
risk_links: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6k
---

# Missão — O LOW que preserva a nota

## Problema (Gemba)

Na issue [#377](https://github.com/j0ruge/sdd_agents/issues/377), a instrução que causa retrabalho aparece duas vezes no próprio chapéu. Em `agents/sdd-reviewer.md:170`, a tabela envia MEDIUM/LOW barato para o lote de consertos. Em `agents/sdd-reviewer.md:356`, a lista de regras repete a ordem. O manual a reproduz em `docs/pipeline.md:482`. Nenhuma dessas instruções pergunta se o conserto é necessário.

A missão `20261028-whf-162-jdb-na-descricao` do `warehouse_explorer_web` mostra a consequência concreta. A r1 registrou 11 LOW dispensáveis. A r2 abriu R2 por uma falha reproduzida de foco e conservou dois LOW novos no relatório, com motivos verificáveis. A r3 conservou seis LOW funcionais, distinguiu um achado de prosa e atribuiu B a `Documentation`. O relatório de publicação registra nove suítes e 42 testes com rc 0. A nota efetiva e o destino de cada achado podem ser conferidos separadamente.

## Métrica

Para cada LOW dispensável, o relatório permite localizar o achado, o critério avaliado e a justificativa da nota e da dispensa. Esse achado gera zero linhas `R<n>`. Um LOW barato com correção funcional exigida pelo aceite aparece no lote da rodada com Check próprio, inclusive quando o critério recebe A. O sensor passa com o contrato completo e falha se qualquer instrução operacional voltar a mandar todo LOW barato para o lote, mesmo que a orientação correta continue ao lado.

## Resultado esperado

O revisor atribui a nota pela evidência, registra o destino e só então usa o custo para organizar os consertos. Quem lê a rodada consegue distinguir uma observação encerrada, um conserto requerido, um defeito adiado e uma decisão pendente. A fase continua aplicando sua tolerância configurada para prosa. O worker exige A em todos os critérios para o merge e cada relatório continua contando como uma rodada.

## Fora de escopo

Alterar severidades, a skill de terceiros, os leitores de notas, os critérios de merge, a contagem ou os tetos de rodadas. A calibração do tamanho e custo do lote segue com a triagem registrada em `CONTEXT.md`. O catálogo integral de mutação fica para o fechamento da campanha. A missão histórica serve de evidência e não recebe edição.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | As decisões abaixo cobrem observação, aceite funcional, julgamento humano e prosa. |
| b | Checklist kaizen e DDD | ✅ | K1–K8 têm evidência ou entrega atribuída. DDD justificado abaixo. |
| c | Plano autocontido | ✅ | A leitura conjunta identifica as fontes, a regra de precedência, o controle negativo, a instalação e o critério de conclusão de I1. |
| d | Check executável vermelho no HEAD e vínculos válidos | ✅ | Forma e vínculos passaram. I1 imprimiu 0 em 02b7edfe, com esperado 1. |
| e | Versão confirmada ou Jira desligado | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR decidida | ✅ | `none`. O ajuste é reversível no contrato escrito e preserva interfaces, artefatos e gates. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Tabela, lista de regras, manual, régua instalada e relatórios da WHF-162 lidos. |
| K2 | Problema declarado com métrica | ✅ | Zero R por observação dispensável e um Check por conserto barato requerido. |
| K3 | Desperdícios identificados e cortados | ✅ | Evita uma sessão EXEC cujo único produto seria corrigir uma observação já encerrada. |
| K4 | Fatiamento incremental | ✅ | I1 entrega e prova o contrato em uma sessão. |
| K5 | Check por artefato | ✅ | O teste lê as instruções distribuídas e desafia cada ocorrência com a regra antiga. |
| K6 | Jidoka | ✅ | Contradição sobrevivente, cópia defasada ou controle negativo ineficaz reprova I1. |
| K7 | SDCA | ✅ | Padrão no chapéu, nos textos consumidos pela equipe e no teste funcional do CI. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registra o antes, o depois e a prova executada para esta missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. A mudança especifica o uso dos destinos já existentes da REVIEW.

## Decisões do grill (não re-litigar)

1. Question de453d515b3444b0a34523f4d580bddf
   - question: Quando um LOW é barato de corrigir, mas nenhum critério perde nota e a missão não exige o conserto, qual destino o revisor deve registrar?&#10;&#10;A (recomendada) — Manter o achado no \`40-review-r&lt;N&gt;.md\`, identificar o critério avaliado e explicar por que a nota se mantém e a correção é dispensável. O registro encerra o achado nessa rodada, sem abrir \`R&lt;n&gt;\`. Um defeito real fora do escopo continua seguindo para o \`TODO\_FILE\`.&#10;&#10;B — Registrar o mesmo motivo no relatório e levar também esse LOW ao \`TODO\_FILE\`, para triagem futura.
   - answer: (other: Manter o achado no \`40-review-r&lt;N&gt;.md\`, identificar o critério avaliado e explicar por que a nota se mantém e a correção é dispensável. O registro encerra o achado nessa rodada, sem abrir \`R&lt;n&gt;\`. Um defeito real fora do escopo continua seguindo para o \`TODO\_FILE\`.)

2. Question f229d71af83e4c33921cd1a3e507d6b1
   - question: Se uma correção funcional barata é exigida por um critério de aceite, mas a nota do critério continua A, como o revisor deve encaminhá-la?&#10;&#10;A (recomendada) — Incluir a correção no \`R&lt;n&gt;\` de lote da rodada, com um Check próprio. A exigência de aceite basta para pedir o conserto. Se ainda falta uma decisão humana para saber qual comportamento aceitar, registrar a pergunta em \`Decisions for a Human\` antes de abrir qualquer \`R&lt;n&gt;\`.&#10;&#10;B — Incluir a correção no lote somente se a nota também cair. Com A, registrar no relatório tanto o achado quanto o critério de aceite pendente e deixar a decisão de pedir o conserto para o humano.
   - answer: (other: Incluir a correção no \`R&lt;n&gt;\` de lote da rodada, com um Check próprio. A exigência de aceite basta para pedir o conserto. Se ainda falta uma decisão humana para saber qual comportamento aceitar, registrar a pergunta em \`Decisions for a Human\` antes de abrir qualquer \`R&lt;n&gt;\`.)

3. Question 2a51cf03190745d8a5e7ae8cb7f2ab65
   - question: Como a REVIEW deve tratar um LOW de documentação quando o texto afeta o comportamento de quem segue a instrução?&#10;&#10;A (recomendada) — Aplicar a régua da skill em cada caso. Um LOW de forma fica em \`Deferred (form)\`, com o motivo e sem perda de nota. Uma instrução que induz uma ação errada é \`behavior\` e reduz \`Documentation\` para B ou pior, conforme os demais achados. Se o achado for só de prosa, segue para o \`TODO\_FILE\`, sem \`R&lt;n&gt;\`. A fase aplica a tolerância configurada para prosa. O merge continua exigindo A em todos os critérios, e cada relatório conta como rodada.&#10;&#10;B — Aplicar as mesmas notas e manter a mesma régua de merge e contagem de rodadas, mas abrir um \`R&lt;n&gt;\` para corrigir a instrução de comportamento mesmo quando o achado se limita à prosa.
   - answer: (other: Aplicar a régua da skill em cada caso. Um LOW de forma fica em \`Deferred (form)\`, com o motivo e sem perda de nota. Uma instrução que induz uma ação errada é \`behavior\` e reduz \`Documentation\` para B ou pior, conforme os demais achados. Se o achado for só de prosa, segue para o \`TODO\_FILE\`, sem \`R&lt;n&gt;\`. A fase aplica a tolerância configurada para prosa. O merge continua exigindo A em todos os critérios, e cada relatório conta como rodada.)

## Pendências para o humano

Nenhuma decisão de produto em aberto. O aceite regular do plano depende da materialização pelo relay e da medição indicada no critério d.
