# Notas da campanha `20261117-zerar-as-issues`

Incômodos vistos uma vez e contornados na hora. Não estão no `TODO.md`, pela regra de entrada do
`CLAUDE.md` (princípio 5). Se um deles voltar, entra lá já com a linha `RECURRED`, com o texto daqui.
O texto de cada nota é o do achado como estava no dia em que saiu, com as âncoras daquele dia.

## O ! do Claude Code fecha o stdin, e o sdd-worker delegate do dono sai 66 sem assinar

Issue #502. **Situação.** **O `!` do Claude Code fecha o stdin, e o `sdd-worker delegate` do dono sai 66 sem assinar** —
`commands/sdd-worker.md:45` (`sdd-worker delegate`) — o texto manda o dono assinar "in a terminal of his own" e
não fala do `!`. Pelo `! sdd-worker delegate <campanha>`, o `read` do `cmd_delegate` (`bin/sdd-worker:304`) achou
o stdin fechado: `not signed — no answer reached the prompt`, rc 66. O `! printf 'y\n' | sdd-worker delegate`
assinou. Os limites declarados da ADR 0022 (linha 168) dizem só que a assinatura prova uma resposta no stdin.
Direção: o passo 2 diz que o `!` fecha o stdin e qual forma serve, e a frase do rc 66 nomeia o `!`.
— descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

**Lição.** O `!` do Claude Code fecha o stdin: quem pede resposta ao dono por ali recebe rc 66.

**Confiança.** alta, medido.

## O ahead plan não lê a intenção do dono de planejar o lote só depois do merge do anterior

Issue #504. **Situação.** **O `ahead plan` não lê a intenção do dono de planejar o lote só depois do merge do anterior** —
`bin/sdd-worker:1378` (`ahead plan`) — o `next` dá `ahead plan <lote seguinte>` sempre que o lote atual está em
`run` ou `review` e o seguinte não tem missão. No `curso-ddd` respondeu `ahead plan L2`, e o `campaign.md` diz só
na prosa "A missão do L2 se planeja depois do merge do L1". Nenhuma chave do frontmatter nem coluna da tabela
(`templates/campaign.md:30`) diz isso, e o `lots_table` lê só `Lot` e `Ceiling`. Direção: uma coluna ou valor
que o `next` lê e que cala o `ahead` daquele lote.
— descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

**Lição.** Não há: o adiantamento em Codex já exige pedido do dono, e em Claude o worker leu a prosa e não adiantou.

**Confiança.** alta.

## No ListAgents do worker, a fase do próprio sdd run parece outra sessão interativa do checkout

Issue #505. **Situação.** **No `ListAgents` do worker, a fase do próprio `sdd run` parece outra sessão interativa do checkout** —
`commands/sdd-worker.md:66` (`names who holds a checkout`) — o worker leu `curso-ddd-bf` e `curso-ddd-dc` como
outro worker. Medido: o run tem um só filho `claude -p` por vez, e o `~/.claude/sessions/<pid>.json` dele diz
`kind interactive`, nome `curso-ddd-<2 hex>` novo a cada fase e o `sessionId` da fase no log (PID 3041580,
`20cac683…`). Em 2026-11-24, `curso-ddd-1c` era a fase `DOCS` (`7cb194af…`), e o dono perguntou se ela parara.
Direção: o worker reconhece a fase pelo PID do run e pelo log, e o passo 4 diz isso; ou o runner passa
`--name sdd-<missão>-<fase>` (`claude --help`: `-n, --name`) no `claude -p` (`bin/sdd:6010`), ainda não medido.
— descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

**Lição.** A fase do próprio run aparece como outra sessão. Antes de acusar concorrência, conferir o PID do run e o id da sessão no log.

**Confiança.** alta, medido.

## O planner não diz onde o Claude lê o Ponytail original

Issue #570. **Situação.** **O planner não diz onde o Claude lê o Ponytail original** — `agents/sdd-planner.md:170`
(`DietrichGebert/ponytail`) — o §4 só dá o caminho do Codex. Numa sessão Claude Code não existe
`~/.claude/skills/ponytail`, e o planner do L2 da M4 do `expiry_guardian` leu a cópia do Codex, conferida
byte a byte com o `skills/ponytail/SKILL.md` do upstream (`ebd8654c2c`) por `gh api`. Direção: nomear o
caminho do Claude e o modo de conferir a cópia contra o upstream — found by `Claude` (2026-12-07)

**Lição.** Numa sessão Claude, conferir a cópia do Ponytail contra o upstream antes de citá-la.

**Confiança.** média, um caso.

## O /sdd-worker não diz quem escreve o campaign.md de uma campanha nova

Issue #604. **Situação.** **O `/sdd-worker` não diz quem escreve o `campaign.md` de uma campanha nova** — `commands/sdd-worker.md:44`
(`campaign.md`) — o passo 1 só manda parar e perguntar qual campanha, e o `templates/campaign.md` diz que o
`sdd-planner` o escreve com o dono, mas o `/sdd-plan` planeja uma missão, não a fila. O dono pediu o worker
`full` para a M4 do expiry_guardian, sem campanha; a sessão perguntou lotes, grill e tetos e redigiu os dois
arquivos até `level assisted — unsigned`. Direção: um passo que diga quem redige, de quais templates, até o
`delegate`.
— descoberto pela sessão orquestradora na campanha `20261203-m4-interface` do expiry_guardian (2026-12-04)

**Lição.** Em campanha nova, o worker pergunta lotes, grill e tetos e redige o rascunho até o `delegate`.

**Confiança.** média, um caso.

## Campanha harness: codex com plan_model: fable tem dois caminhos de plano

Issue #605. **Situação.** **Campanha `harness: codex` com `plan_model: fable` tem dois caminhos de plano** — `commands/sdd-worker.md:165`
(`plan_model:`) — a orientação geral manda `/sdd-plan` com o modelo da campanha. A rota Codex delegada
usa `sdd-plan-codex` (linha 175), que lê `CODEX_PLAN_MODEL` da `.sdd/config.sh` (linha 183).
Na M4 do expiry_guardian, o dono pediu o plano no Fable e a configuração fixava o Codex.
Direção: explicitar qual rota vale para cada harness e como reconciliar `plan_model:` com o modelo efetivo
do relay antes de abrir a sessão.
— descoberto pela sessão orquestradora na campanha `20261203-m4-interface` do expiry_guardian (2026-12-04)

**Lição.** Antes de abrir o plano, conferir se o `plan_model:` da campanha e o `CODEX_PLAN_MODEL` da configuração concordam.

**Confiança.** média, um caso.

## Num worktree sem dependências, o review-suite sai com rc 127 em vez de dizer o que falta

Issue #615. **Situação.** **Num worktree sem dependências, o `review-suite` sai com rc 127 em vez de dizer o que falta** —
`bin/sdd:15542` (`TEST_CMD`) — no worktree recém-cortado do pós-merge do L4 do `expiry_guardian`, sem
`node_modules`, o `TEST_CMD` parou em `tsc: not found`, e o verbo devolveu só o rc 127. A causa só apareceu no
log. Direção: o `review-suite` reconhecer o rc 127 e dizer que faltam as dependências do checkout
— found by `Claude` (2026-12-16)

**Lição.** Um rc 127 do `review-suite` num worktree novo costuma ser dependência não instalada. A causa está no log.

**Confiança.** média, um caso.

## O fim da sessão de QA deixa o gate em execução sem aviso

Issue #629. **Situação.** **O fim da sessão de QA deixa o gate em execução sem aviso** —
`bin/sdd:2221` (`gate-qa-test`) — na L7c, `sdd run --max-phases 1` exibiu `session ended` e
manteve a posse do checkout enquanto `gate-qa-test` rodou por 25 min. A posse foi liberada ao sair com rc 0.
Anunciar o início do gate e mostrar que o runner ainda detém o checkout até a conclusão da rodada.
— descoberto pela sessão orquestradora na missão `20261217-l7c-contrato-do-planner` (2026-12-17)

**Lição.** Depois do `session ended`, o gate ainda roda a suíte e segura o checkout. Não ler isso como travamento.

**Confiança.** alta, medido.

## O kit não diz onde guardar o id de um subagente para outra sessão

Issue #630. **Situação.** **O kit não diz onde guardar o id de um subagente para outra sessão** — `commands/sdd-plan.md:199`
(`private relay record`) — no `expiry_guardian` os ids do planner, do revisor e do executor ficaram
no scratchpad em `/tmp`, e um reinício os apagou. Voltaram por `~/.claude/projects/<projeto>/<sessão>/subagents/
agent-*.meta.json`, e o `SendMessage` retomou o executor na conversa retomada. Depois de um `/clear`, o id só
serve a quem ainda roda: o revisor vivo recebeu a mensagem e notificou a conversa nova, e o planner terminado deu
`No transcript found for agent ID`, porque a conversa nova grava noutra pasta de sessão. Ele voltou por um planner
novo com o briefing em arquivo. Direção: nomear esse caminho no `/sdd-plan` e no "Context" do `/sdd-worker`, o
journal como lugar do ponteiro e o briefing em arquivo como volta do terminado — found by `Claude` (2026-12-15)

**Lição.** Guardar o id do subagente fora de `/tmp`. O briefing em arquivo é a volta de quem já terminou.

**Confiança.** alta, medido.

## O pr-grill só traz as escolhas do planner quando elas moram no grill do 00-missao.md

Issue #632. **Situação.** **O `pr-grill` só traz as escolhas do planner quando elas moram no grill do `00-missao.md`** —
`bin/sdd-worker:2162` (`grill_section`) — ele lê só o `## Decisões do grill`. No L4 do `expiry_guardian`, as
escolhas que o planner fez sozinho só apareceram no `02-extrato-da-aprovacao.md` do worker e foram copiadas à
mão para o corpo do JRC-Brasil/expiry_guardian#57. No L6, com um `### Escolhas do planner` dentro do grill, o
`pr-grill` as trouxe. Direção: o `agents/sdd-planner.md` nomear esse `###` dentro do grill, que o `pr-grill`
já renderiza — found by `Claude` (2026-12-16)

**Lição.** As escolhas do planner vão num `### Escolhas do planner` dentro do grill, e o `pr-grill` as leva sozinho.

**Confiança.** alta, medido nos dois sentidos.

## O recibo do delegate não mostra se o orçamento libera a retomada

Issue #637. **Situação.** **O recibo do `delegate` não mostra se o orçamento libera a retomada** —
`bin/sdd-worker:321` (`cmd_delegate`) — numa campanha de alvo, a delegação reassinada com os mesmos
tetos retornou `level full`, e o `budget` ainda devolveu `no room` (rc 1). A parada só ficou visível
na checagem feita pelo worker. Direção: mostrar o veredito de `budget` após assinar uma campanha
ativa, como diagnóstico, com o resultado da assinatura preservado.
— found by `Codex` na retomada de uma campanha de alvo (2026-12-20)

**Lição.** Depois de reassinar, rodar o `budget` antes de avisar que a campanha pode seguir.

**Confiança.** média, um caso.

## A sonda do fechamento de QA perde a sessão esperada de DOCS

**Situação.** **A sonda do fechamento de QA perde a sessão esperada de DOCS** —
`tests/check-autonomy.sh:1820` (`the fixture walked QA`) — Uma execução registrou QA, EXEC e REVIEW.
O recorte passou três vezes com a base e três com o conserto do R7. Direção: preservar a saída de
`sdd run` e o motivo da transição para localizar a próxima ocorrência.
Fonte: `docs/handoffs/20261221-l8a-os-reincidentes/20-handoff-exec.md`
— descoberto por `sdd-executor` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

**Lição.** Se voltar, guardar a saída do `sdd run` da fixture antes de repetir a suíte.

**Confiança.** baixa, visto uma vez.

## O README do cadastro de QA omite a verificação de bugs na rota offline

**Situação.** **O README do cadastro de QA omite a verificação de bugs na rota offline** —
`docs/qa/README.md:127` (`Status:`) — A regra atribui a edição do status só às skills.
A rota offline manda `sdd-qa` registrar `verified` no bug vinculado após o reteste.
Direção: documentar no README a exceção da rota offline.
Fonte: `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md`
— descoberto por `sdd-qa` na missão `20261221-l8a-os-reincidentes` (2026-12-23)

**Lição.** Na rota offline, quem marca `verified` no bug é o `sdd-qa`, embora o README fale só das skills.

**Confiança.** alta, lido no texto.

## A sonda de HUP da suíte pode acusar processos após a saída

**Situação.** **A sonda de HUP da suíte pode acusar processos após a saída** —
`tests/check-health.sh:2202` (`POOL_LEFT`) — O TEST_CMD deu rc 1 após contar três processos com a suíte já encerrada.
O reteste isolado passou. Direção: registrar estado e parentesco dos processos contados quando a sonda falhar.
Fonte: `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md`
— descoberto por `sdd-qa` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

**Lição.** Se voltar, registrar o estado e o pai de cada processo contado antes de repetir.

**Confiança.** baixa, visto uma vez. O item esteve no `TODO.md` por dois minutos (`9a4ae711`, retirado em `7c0dec21`).

## Passo da suíte que estoura o tempo é lido como código reprovado

**Situação.** Em 2026-12-25 o lint da suíte passou dos 680 s às 17:23, com zero teste reprovado e a máquina sem
memória livre. O `gate_EXEC` leu suíte vermelha e abriu uma sessão de EXEC sem nada a consertar. A nota que ela
escreveu deslocou duas âncoras do `TODO.md` (`4fbb8250`), e a suíte seguinte reprovou por isso. Custo: cerca de 50 min.
Fonte: `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r9.md`
— descoberto por `Claude` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

**Lição.** Repetir só o passo que estourou, uma vez, antes de abrir sessão. Feito na L9c (`d7844c12`).

**Confiança.** média: o estouro está no log do gate, e a falta de memória é a causa provável, sem prova.

## Repetições que sobraram depois da L9c

**Situação.** Em 2026-12-26 a L9c levou cerca de 10 h, do lançamento ao merge. Três repetições pesaram:
- a DOCS mudou `CLAUDE.md`, `.md` abaixo de `docs/` e registros, e a QA rodou de novo (13 min com a suíte do gate);
- cinco consertos da REVIEW ou da QA (F1, R1, R2, F2 e R4) abriram, cada um, uma sessão e uma suíte só para ele;
- entre a última sessão da corrida e o merge, a suíte rodou quatro vezes inteira, e só texto mudou.
Fonte: `docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint-notas.md`
— descoberto por `Claude` na missão `20261226-l9c-menos-codigo-e-menos-repeticao` (2026-12-27)

**Lição.** Levar ao desenho da L9b, com o dono: não repetir a suíte quando só a pasta da missão ou texto mudou, e
juntar os consertos pequenos de uma revisão numa sessão e numa suíte. A primeira parte entrou na L9b
(`cab0ca90`: reaproveita a suíte quando só a pasta da missão mudou). Mudança de texto fora da pasta e consertos juntos
numa sessão ficaram fora do lote.

**Confiança.** alta nos tempos até as 23:44, que saem do `pipeline.log`. As suítes seguintes foram contadas pelo worker. A solução ainda não foi desenhada.
