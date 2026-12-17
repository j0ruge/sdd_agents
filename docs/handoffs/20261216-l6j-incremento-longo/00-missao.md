---
missao: 20261216-l6j-incremento-longo
titulo: O runner entrega ao operador a rodada que excede a janela do executor
data: 2026-12-16
versao:
branch: codex/l6j-incremento-longo
aprovacao: humano-2026-12-16
risk_links: v1
adr: docs/adr/0033-operator-owned-increment.md
ddd: aplicado
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L6j
---

# Missão — O runner respeita a vez do operador

## Problema (Gemba)

Na missão `20261021-dica-mais-rapida` do `magic_tutor`, o relay executou I8 a I10. Segundo o insumo histórico da L6j, I8 começou às 16:11 e terminou às 16:57, com 168 respostas, rc 0 e zero erros. O plano podia descrever essa rodada, mas o checkpoint não comunicava ao runner de quem era a vez. O executor recebe a primeira linha `pending` e seu chapéu veda `ScheduleWakeup`, `Monitor`, `Agent` e `ListAgents`. O defeito está registrado em `TODO.md:230` e na [issue #376](https://github.com/j0ruge/sdd_agents/issues/376).

## Métrica

Em um checkpoint com I1 comum, I2 `[operator]` e I3 comum, observar uma sessão simulada para I1, zero novas chamadas enquanto I2 aguarda o operador e uma sessão para I3 após a conclusão válida de I2. Com I2 na vez, `run`, `run --phase EXEC` e `retry` derivando EXEC retornam 3, identificam I2 e preservam a linha. Um `done` com SHA inválido não libera I3.

## Resultado esperado

O planner declara no título quem executa uma rodada cuja duração nominal excede a janela conhecida do executor. O plano informa o comando, a duração prevista e o Check. Ao chegar a vez dessa linha, o runner indica a intervenção e encerra a invocação. O operador executa, verifica, registra a evidência e retoma com `sdd run`. Checkpoints anteriores continuam executáveis.

## Fora de escopo

Bancada real, espera proporcional à duração nominal, sessão paga de teste, descoberta automática de timeouts, agendamento em segundo plano, mudança de permissões e migração de missões antigas. O catálogo integral de mutação fica com o operador no fechamento da campanha. A fila e o espelho da issue seguem o pós-merge habitual.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | Marcação, prova de conclusão e resposta do CLI decididas abaixo. |
| b | Checklist kaizen e checklist DDD | ✅ | Contramedida, linguagem, prova e responsáveis descritos abaixo. |
| c | Plano passa no teste de autocontenção | ✗ | Roteiro completo no 01; leitura independente dos arquivos materializados pendente no aceite. |
| d | Check executável, vermelho no HEAD e riscos vinculados | ✅ | `--check`, `--red` e `--risks` passaram no arquivo materializado. I1 imprimiu `127` na base. Na fixture comportamental, run, EXEC forçado e retry abriram uma sessão cada com o operador na vez. |
| e | Versão confirmada ou Jira desativado | ✅ | `.sdd/config.sh` declara `JIRA_ENABLED=false`. |
| f | ADR decidida e alocada | ✅ | `docs/adr/0033-operator-owned-increment.md` registra a escolha de propriedade e a evidência do operador. |

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Fila, relato histórico, leitor do checkpoint e portas de sessão conferidos. |
| K2 | Problema com métrica | ✅ | Contagem de chamadas, ID atendido, rc e evidência de retomada. |
| K3 | Desperdício | ✅ | A guarda evita a sessão que seria aberta sem trabalho executável. |
| K4 | Fatiamento | ✅ | I1 entrega a convenção, seu consumidor e a prova. |
| K5 | Check por artefato | ✅ | O teste lê chamadas efetivas do substituto do executor e usa commits reais em Git temporário. |
| K6 | Jidoka | ✅ | A vez do operador encerra visivelmente com rc 3. |
| K7 | SDCA | ✅ | A regra entra no planner, no template e na regressão da suíte. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registra nesta missão o antes/depois e o comando que mediu as chamadas. |

## Checklist DDD (`ddd`) — condicional

| # | Critério | Decisão |
|---|---|---|
| D1 | Linguagem | Incremento, operador, executor, Check, Status e Commit mantêm o significado do kit. |
| D2 | Identidade | O ID continua identificando a linha em todo o ciclo. |
| D3 | Responsabilidade | O planner declara o responsável, o runner controla a abertura de sessão, o operador verifica a rodada. |
| D4 | Estado | O responsável é independente dos quatro tokens existentes de Status. |
| D5 | Invariante | Só o primeiro incremento por concluir determina de quem é a vez, respeitadas as recusas do gate. |
| D6 | Fronteira | O checkpoint é o contrato persistido. A evidência usa a validação de commit já existente. |

## Decisões do grill (não re-litigar)

1. Question 818620ec04d34a1eb630a664d34dc75c
   - question: Como o planner deve identificar no checkpoint um incremento cuja duração prevista excede a janela do executor?&#10;&#10;A (recomendada) — Começar o título com o marcador literal \`\[operator\]\`, por exemplo \`\[operator\] Rodar a bancada\`. O ID continua \`I2\`, a coluna Status registra o andamento e o \`01-plano.md\` traz o comando e a duração prevista. O runner reconhece o responsável pela própria linha.&#10;&#10;B — Declarar o responsável fora da tabela, em uma linha como \`sdd:operator I2\`. O título fica livre, e o runner precisa associar a declaração ao ID do incremento.
   - answer: (other: A (recomendada) — Começar o título com o marcador literal \`\[operator\]\`, por exemplo \`\[operator\] Rodar a bancada\`. O ID continua \`I2\`, a coluna Status registra o andamento e o \`01-plano.md\` traz o comando e a duração prevista. O runner reconhece o responsável pela própria linha.)

2. Question e3c499cf6c764198a17db2cd539a2b2f
   - question: Que evidência o operador deve deixar para o runner liberar o incremento seguinte?&#10;&#10;A (recomendada) — O operador executa o comando do plano e o Check, registra o resultado em \`record-&lt;ID&gt;.md\` e commita a evidência. Só então marca a linha \`done\` com o SHA desse commit. Na retomada, o runner aplica a validação existente do \`gate\_EXEC\`: o SHA deve identificar um commit na história de \`HEAD\`. A confirmação de que o Check passou cabe ao operador.&#10;&#10;B — Exigir os mesmos passos e acrescentar uma validação ao runner: além de conferir o SHA, ele verifica se aquele commit incluiu o \`record-&lt;ID&gt;.md\` da missão. Assim, um SHA válido de outro trabalho não libera a linha do operador.
   - answer: (other: A (recomendada) — O operador executa o comando do plano e o Check, registra o resultado em \`record-&lt;ID&gt;.md\` e commita a evidência. Só então marca a linha \`done\` com o SHA desse commit. Na retomada, o runner aplica a validação existente do \`gate\_EXEC\`: o SHA deve identificar um commit na história de \`HEAD\`. A confirmação de que o Check passou cabe ao operador.)

3. Question 74e2d7f1fb9640e4b6db29603c229380
   - question: Quando a primeira linha por concluir for do operador, como \`sdd run\`, \`sdd run --phase EXEC\` e \`sdd retry\` de EXEC devem sinalizar a espera?&#10;&#10;A (recomendada) — Sair com \`rc 3\`, já usado pelo runner para uma parada que exige intervenção. A mensagem identifica o incremento, aponta para o comando no \`01-plano.md\` e orienta a retomada com \`sdd run\`. O status da linha é preservado e nenhuma sessão EXEC é aberta.&#10;&#10;B — Usar a mesma mensagem e o mesmo comportamento, com um código de saída novo e exclusivo. Isso permite que automações distingam a espera pelo operador apenas pelo código de saída, mas exige atualizar os consumidores desse código.
   - answer: (other: A (recomendada) — Sair com \`rc 3\`, já usado pelo runner para uma parada que exige intervenção. A mensagem identifica o incremento, aponta para o comando no \`01-plano.md\` e orienta a retomada com \`sdd run\`. O status da linha é preservado e nenhuma sessão EXEC é aberta.)

## Pendências para o humano

Nenhuma decisão de produto em aberto. O relay materializa os arquivos e encaminha a alocação da ADR, as verificações pendentes e a aprovação pelo gate regular.
