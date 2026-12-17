---
missao: 20261215-l6f-qa-sem-interface
titulo: A QA encaminha o defeito de lógica e o EXEC escreve a regressão
data: 2026-12-15
versao:
branch: codex/l6f-qa-sem-interface
aprovacao: humano-2026-12-15
risk_links: v1
adr: none
ddd: n/a
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6f
---

# Missão — A QA encaminha o defeito de lógica e o EXEC escreve a regressão

## Problema (Gemba)

O item aberto em `TODO.md:184` registra o incidente do `magic_tutor`. A QA de `20261024-mesa-e-escolhas` commitou o teste vermelho de F1 em `tests/test_replays.py`. A fronteira acusou `touched 1 path(s) outside its writes`, rc 3. A sessão levou 1522 s e custou US$ 7,96. O operador precisou conceder `HAT_WRITES_EXTRA` para retomar a execução. Essa é a evidência histórica da issue [#354](https://github.com/j0ruge/sdd_agents/issues/354).

No kit atual, o §3 da QA ainda encaminha lógica para a suíte `TEST_CMD` sem identificar o autor do teste. O §4 e o executor pressupõem um arquivo BUG, inclusive na rota em que o §0 da QA manda dispensar a criação do registro. O §6 já prevê evidência da jornada de terminal no handoff.

## Métrica

O Check de I1 passa de `0` para `1` e mede o contrato pelo sensor de chapéus. O sensor de contrato da suíte funcional deve aprovar três casos: lógica sem interface, lógica descoberta pelo navegador e defeito de jornada do navegador. Em cada caso identifica o responsável pelo sensor, a evidência que o próximo chapéu lê e o reteste devido. A fronteira original de escrita da QA integra o aceite.

## Resultado esperado

A QA consegue abrir um F<n> sanável com evidência suficiente para outra sessão reproduzir o defeito. O EXEC escreve a regressão de lógica, observa o vermelho e corrige o defeito. A QA continua escrevendo as specs de jornada no navegador. Depois do fix, a jornada afetada é percorrida novamente e a QA registra o resultado do reteste no handoff da missão.

## Fora de escopo

O lote cobre exclusivamente a #354. Configuração de alvos, nova permissão de escrita, alterações na derivação das fases, novos gates, mudanças na triagem `human`/`deferred` e demais itens da campanha ficam fora do lote. A suíte funcional e o CI independente continuam obrigatórios. O catálogo integral de mutação pertence ao fechamento da campanha, conforme decisão do dono.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | As duas decisões abaixo foram respondidas pelo relay. |
| b | Kaizen e DDD | ✅ | K1–K8 contemplados no plano. DDD tem justificativa abaixo. |
| c | Autocontenção | ✅ | A leitura conjunta dos três rascunhos fornece ao EXEC o caso histórico, os arquivos, a reprodução do vermelho, as duas fontes do achado e a verificação do reteste. |
| d | Checks vermelhos no HEAD e vínculos validados | ✅ | Em `6bc180ff6bfc8f0bcbfe9e2b763324616e2c5980`, `--check` e `--risks-required` passaram. `--red` mediu I1 com saída `0` e alvo `1`. Os logs estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-plan-*.log`. |
| e | Versão | ✅ | `JIRA_ENABLED=false`. |
| f | ADR decidido | ✅ | `none`. A mudança explicita responsabilidades e usa o fluxo já estabelecido pela ADR 0018 §2. É reversível em um incremento. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Incidente registrado e instruções atuais confrontados. |
| K2 | Métrica | ✅ | Vermelho observado e três casos distintos de aceite. |
| K3 | Desperdícios | ✅ | Elimina a intervenção por alvo e aproveita o checkpoint existente. |
| K4 | Fatiamento | ✅ | Um incremento entrega e prova o contrato entre os chapéus. |
| K5 | Artefato | ✅ | Check sobre as instruções efetivas e asserções de contrato na suíte. |
| K6 | Jidoka | ✅ | Vermelho pelo motivo errado ou falha de reteste impede concluir o incremento. |
| K7 | SDCA | ✅ | Instruções de boot, agentes e sensor durável acompanham a mudança. |
| K8 | Registro | ✅ | DOCS registra o antes/depois medido em `KAIZEN_LOG.md` sob o ID da missão. |

## Checklist DDD (`ddd`) — condicional

n/a — sem toque de domínio. O achado, o F<n>, a jornada e o handoff já existem. A mudança corrige as instruções dadas aos dois participantes do mesmo ciclo.

## Decisões do grill (não re-litigar)

1. Question 6e903ad5ac18449ba8a022b092c9b640
   - question: Quem deve escrever o teste de regressão de um defeito de lógica sanável, tanto num projeto sem interface quanto quando a QA descobre o defeito pelo navegador?&#10;&#10;A) O EXEC do F&lt;n&gt; (recomendado). A QA registra como reproduzir o defeito, o resultado observado e o esperado, e abre o F&lt;n&gt; no checkpoint. O EXEC escreve o teste na suíte TEST\_CMD, observa a falha e corrige o defeito. Isso aproveita o ciclo existente e evita a permissão extra que o magic\_tutor precisou conceder após o bloqueio. A QA continua responsável pelas specs de jornada e pelo reteste da jornada afetada.&#10;&#10;B) A QA escreve o teste vermelho, e o EXEC do F&lt;n&gt; corrige o defeito. A QA passa a precisar de permissão de escrita nos diretórios da suíte unitária ou de integração de cada projeto.
   - answer: (other: O EXEC do F&lt;n&gt; (recomendado). A QA registra como reproduzir o defeito, o resultado observado e o esperado, e abre o F&lt;n&gt; no checkpoint. O EXEC escreve o teste na suíte TEST\_CMD, observa a falha e corrige o defeito. Isso aproveita o ciclo existente e evita a permissão extra que o magic\_tutor precisou conceder após o bloqueio. A QA continua responsável pelas specs de jornada e pelo reteste da jornada afetada.)

2. Question 925c0782e4e247248601a6870079b99d
   - question: Sem interface, onde a QA deve registrar a reprodução para que o EXEC consiga executar o F&lt;n&gt;? Hoje o executor procura o arquivo BUG citado nas notas, mas nessa rota a QA recebe a instrução de não criar o registro de bugs.&#10;&#10;A) No 30-handoff-qa.md, em uma entrada identificada pelo F&lt;n&gt; (recomendado). A QA registra o comando, a entrada, o resultado observado e o esperado. A linha do checkpoint aponta para essa entrada e reserva o Check para o teste de regressão e o reteste da jornada. O EXEC consegue recuperar a evidência mesmo quando a nota sai das dez últimas exibidas no boot. Com interface, o arquivo BUG existente continua sendo a referência.&#10;&#10;B) Na própria linha do F&lt;n&gt; no checkpoint. O EXEC encontra a reprodução ao abrir a tabela, mas comandos com pipes e saídas de várias linhas precisam ser condensados para caber na célula que o runner interpreta.
   - answer: (other: No 30-handoff-qa.md, em uma entrada identificada pelo F&lt;n&gt; (recomendado). A QA registra o comando, a entrada, o resultado observado e o esperado. A linha do checkpoint aponta para essa entrada e reserva o Check para o teste de regressão e o reteste da jornada. O EXEC consegue recuperar a evidência mesmo quando a nota sai das dez últimas exibidas no boot. Com interface, o arquivo BUG existente continua sendo a referência.)

## Pendências para o humano

Nenhuma decisão de desenho pendente. O aceite regular ocorre após a materialização e a medição do critério d. O corpo do PR deve levar as duas escolhas do grill para o aceite do dono da campanha.
