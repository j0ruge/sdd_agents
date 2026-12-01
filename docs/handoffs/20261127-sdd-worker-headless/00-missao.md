---
missao: 20261127-sdd-worker-headless
titulo: Operar uma campanha SDD full sem manter um terminal aberto
data: 2026-11-27
versao:
branch: feat/sdd-worker-headless
aprovacao:
adr: none
ddd: aplicado
risk_links: v1
qa:
kaizen_log:
campaign: 20261117-zerar-as-issues
lot: L5d
---

# Missão — Operar uma campanha SDD full sem manter um terminal aberto

## Problema (Gemba)

O comando do worker já descreve como lançar `sdd run` separado do terminal e como descobrir o dono do checkout (`commands/sdd-worker.md:63` e `:188`). Isso resolve a vida de um runner. Ainda falta provar que a sessão que conduz a campanha sobrevive à saída de quem a lançou, retoma um ato interrompido e entrega um aviso sem desktop. O pager configurado neste checkout usa `notify-send` e `spd-say` (`.sdd/config.sh:87`). A prova de planejamento antecipado existe na branch da L5b. Sua integração ainda não está demonstrada na base consultada.

## Métrica

- **I1:** depois de encerrar o lançador, observar progresso com zero TTY e sem sessão gráfica. Para a mesma campanha, observar um dono, zero atos concluídos repetidos e zero lançamentos concorrentes sobre checkout ocupado. Ler no destinatário o aviso correspondente à parada registrada.
- **I2:** em dois lotes elegíveis, observar `EXEC1 iniciado < PLAN2 iniciado < EXEC1 encerrado`, dois PRs de missão, dois merges de missão pelo SHA conferido e o pós-merge reconciliado. Conferir os itens do TODO na base integrada e as issues no remoto de teste. Em cada parada injetada, observar o motivo, o aviso e zero mutações remotas posteriores ao bloqueio.

## Resultado esperado

Em um host Linux ligado e autenticado, o mantenedor inicia ou retoma a campanha por um comando. Uma sessão Codex segue a delegação assinada, responde às perguntas elegíveis do `sdd-plan` com a recomendação e entrega os lotes permitidos. Diário, logs, handoffs, Git e GitHub permitem reconstituir o último ato após interrupção. O relatório final distingue fila concluída, itens fora do escopo e ações que exigem o mantenedor.

## Fora de escopo

Esta missão é independente. Ficam fora a alteração ou reassinatura da campanha existente, instalar serviço ou timer, iniciar automaticamente no boot e operar durante indisponibilidade do host. Assinatura, ampliação de escopo ou teto e aceite visual pertencem ao mantenedor. Exclusão de branches ou worktrees e push direto à base continuam vedados. Um piloto real exige campanha, escopo e teto assinados e canal de aviso confirmado. O piloto não integra o checkpoint desta missão.

## Gate PLAN-AUTO

| # | Critério | Status | Evidência |
|---|---|---|---|
| a | Grill sem perguntas abertas não endereçadas | ✅ | As duas decisões materiais estão registradas abaixo. |
| b | Checklist kaizen e checklist DDD | ✅ | K1–K8 e D1–D6 cobrem as decisões e as obrigações da execução. |
| c | Autocontenção do plano | ✅ | O roteiro de I1 identifica entrada, coordenação, fonte de autoridade, comportamento sob sinais, fixture, Check e condição de retomada. |
| d | Todo Check executável e vermelho no HEAD pelo verificador do kit | ✗ | As duas células executadas na raiz imprimiram `red`. `--check` retornou rc 0 no checkpoint materializado em `7aea4ec`. O `--red` confirmou dois Checks vermelhos porque o novo sensor ainda não existe. Repetir na base integrada e guardar o controle de comportamento antes da correção. |
| e | Versão confirmada ou Jira desativado | ✅ | `JIRA_ENABLED=false` em `.sdd/config.sh`. |
| f | ADR decidida | ✅ | `adr: none`. A ADR 0022 já atribui a campanha à sessão e as decisões de autoridade aos verbos. O lançamento sem TTY preserva essa divisão. |

**Aprovação pendente.** O mantenedor só aprova após comprovar a integração da L5b, conferir a cobertura da L5c, atualizar este rascunho contra a base efetiva e obter o vermelho dos dois Checks pelo verificador do kit. A decisão de aceitar o rascunho agora não autoriza EXEC. Na aprovação, revalidar a delegação `full` assinada do lote L5d.

## Checklist kaizen (`kaizen-software`)

| # | Item | Status | Nota |
|---|---|---|---|
| K1 | Gemba | ✅ | Branch, base, relay, supervisor, pager e prova da L5b localizados no Git. |
| K2 | Problema com métrica | ✅ | Progresso após saída, dono único, ordenação de eventos, merges e mutações contáveis. |
| K3 | Desperdícios cortados | ✅ | Uma entrada, o mesmo procedimento de campanha e os sensores da base. |
| K4 | Fatiamento verificável | ✅ | I1 prova a vida do processo. I2 prova o resultado da campanha. |
| K5 | Check por artefato | ✅ | A fixture lê posse, eventos, destinatário, refs e estado das issues. |
| K6 | Jidoka | ✅ | Autoridade, orçamento, recibo ou resultado indeterminado interrompem o próximo ato aplicável. |
| K7 | SDCA | ✅ | Incorporar os dois cenários à suíte e documentar lançamento e retomada no comando do worker. |
| K8 | Registro no KAIZEN_LOG | ✅ | DOCS registrará antes/depois medido e o sensor durável sob o ID desta missão. |

## Checklist DDD (`ddd`) — condicional

| # | Item | Status | Aplicação |
|---|---|---|---|
| D1 | Vocabulário | ✅ | Campanha, lote, missão, ato, delegação e recibo conservam o sentido da ADR 0022. |
| D2 | Distinção de papéis | ✅ | O dono da campanha conduz os lotes. O dono do checkout protege a execução de uma missão. |
| D3 | Fronteiras | ✅ | O mantenedor assina, o worker orquestra, o relay planeja, o runner executa e GitHub atesta o PR. |
| D4 | Invariantes | ✅ | Autoridade e orçamento vêm dos verbos existentes a cada ato. O merge usa o SHA devolvido por `pr-ready`. |
| D5 | Identidade | ✅ | Repositório e campanha identificam a posse. Os vínculos `campaign` e `lot` identificam as missões delegadas. |
| D6 | Integração | ✅ | Diário, handoff, recibos do relay, refs e respostas de GitHub atravessam as fronteiras existentes. |

## Decisões do grill (não re-litigar)

1. Pergunta registrada pelo relay
   - question: Que evidência deve comprovar, no I1, que o aviso de parada chegou sem sessão gráfica? Hoje o \`ON\_ESCALATION\_CMD\` do kit chama \`notify-send\` e \`spd-say\`.&#10;&#10;A) Recomendada. Manter o \`ON\_ESCALATION\_CMD\` como ponto de integração. No teste, um destinatário local registra o aviso recebido com \`stdin\` fechado e sem \`DISPLAY\` ou \`WAYLAND\_DISPLAY\`. Antes do piloto real, o mantenedor confirma o recebimento pelo canal headless configurado no host.&#10;&#10;B) Exigir já no I1 a entrega de um aviso de teste ao canal operacional do mantenedor. Nesse caso, qual canal existente deve recebê-lo?
   - answer: (other: A) Recomendada. Manter o \`ON\_ESCALATION\_CMD\` como ponto de integração. No teste, um destinatário local registra o aviso recebido com \`stdin\` fechado e sem \`DISPLAY\` ou \`WAYLAND\_DISPLAY\`. Antes do piloto real, o mantenedor confirma o recebimento pelo canal headless configurado no host.)

2. Pergunta registrada pelo relay
   - question: A L5c também deve bloquear o aceite desta missão? A especificação pede conferir L5b e L5c antes de materializar o plano. Na referência local de \`origin/main\` (\`cfed016f\`), encontrei o teste de despacho antecipado apenas na branch da L5b. A branch da L5c aponta para o mesmo commit da base, sem handoff integrado que comprove sua entrega.&#10;&#10;A) Recomendada. Entregar o rascunho independente agora. Antes da aprovação, exigir a integração da L5b e conferir o que a L5c já cobre. A L5c só bloqueia se faltar um contrato concreto de que I1 ou I2 dependa.&#10;&#10;B) Entregar o rascunho agora e aguardar a integração comprovada dos dois lotes antes de aprová-lo, mesmo que os Checks precisem apenas da L5b.
   - answer: (other: A) Recomendada. Entregar o rascunho independente agora. Antes da aprovação, exigir a integração da L5b e conferir o que a L5c já cobre. A L5c só bloqueia se faltar um contrato concreto de que I1 ou I2 dependa.)

## Pendências para o humano

No aceite, conferir a base e as evidências de integração indicadas no plano. Para um eventual piloto, identificar a campanha efetivamente autorizada e confirmar o recebimento do aviso no host. O relatório do piloto deve conferir os IDs e totais do TODO e das issues após os merges, inclusive os itens reservados ao mantenedor.
