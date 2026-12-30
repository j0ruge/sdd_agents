# TODO — `sdd_agents`

Achados que **não cabem na missão atual**, registrados por qualquer agente ou humano
(kaizen princípio 10: oportunidade registrada, nunca desvio de escopo, nunca achado perdido).
Formato, esqueleto e ciclo de vida: [`templates/todo.pt-BR.md`](templates/todo.pt-BR.md) — a
semente que o `sdd install` grava nos repos-alvo, uma variante por `OUTPUT_LANG`, com a forma
medida por `tests/check-todo.sh`. Os planos estacionados do kit moram na gaveta,
[`docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`](docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md).

Achados sobre **repos-alvo** vão para o `TODO.md` daquele repo. Este arquivo é só sobre o kit.

> **Catraca do volume — crescer é permitido, crescer calado não.** Quantos itens este arquivo
> carrega é o achado `todo-findings <N>` do `sdd health`, congelado em `tests/health-baseline.txt`.
> Reprova nos **dois** sentidos: número que subiu sem registro, e baseline que ficou para trás
> depois de uma faxina. Quem acrescenta item aqui **e** move a linha da baseline no mesmo commit
> está certo — o número tem dono e aparece no diff. Quem só acrescenta descobre no `sdd health`.
> Ela mora lá e não no `TEST_CMD` porque um teto dentro da suíte reprovaria toda missão em voo.
> ⚠️ A contagem sai de `tests/check-todo.sh`, nunca de um `grep -c '^- \[ \]'`, que não sabe
> onde a seção aberta termina.
> A fila de PRs de achado (cada um move a mesma linha da catraca e o fim da mesma seção, e
> conflita com o seguinte) tem receita em [`docs/finding-prs.md`](docs/finding-prs.md), que também
> serve ao chore pós-merge que apaga os itens `RESOLVED by` de uma missão.

## Aberto
<!-- sdd:open -->

### Prioridade — resolver logo

- [ ] **O carimbo é tudo ou nada: uma linha de prosa em `agents/` refaz o catálogo inteiro** — `bin/sdd:2958`
  (`MUTATION_STAMP_PATHS`) — a chave é um md5 dos arquivos rastreados em `bin/ tests/ templates/ config/ agents/`,
  menos o `tests/health-baseline.txt`, e o pulo do catálogo (PR #330) só vale com ela igual. O PR #337 mudou
  prosa do `agents/sdd-executor.md` e uma sonda do `check-hat.sh`, e o `sdd health` refez o catálogo (775
  mutantes em 2026-10-26) por mais de 3 h, até o dono mandar parar: ele pediu não recarimbar o que já está
  carimbado. Nenhum veredito por mutante persiste (o mapa guarda o matador e o tempo). Direção: guardar o veredito
  com as dependências do mutante (alvo, sensores, runner, config) e refazer só o que mudou, e sempre o sobrevivente.
  — descoberto pelo relay da 3.5d do `dotp-remake`, com o dono (2026-11-02)

### Sensores que faltam

### Contrato e configuração

- [ ] **A orientação da rodada omite que o registro precisa começar na coluna 1** —
  `commands/sdd-worker.md:696` (`Write each completed line`) — na r2 do L8e, inserir linha vazia manteve
  a prova recuada dentro da lista e o `pr-ready` devolveu `missing result`. Direção: explicitar o
  parágrafo próprio na coluna 1 no procedimento e no manual da rodada.
  RESOLVED by 5cdb6bcf4a7d8db46552921e4eb090c89cd85e9d
  Fonte: `docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/40-review-r2.md`
  — descoberto por `sdd-reviewer` na missão `20261229-l8e-respostas-e-rodada-de-revisao` (2026-12-30)

- [ ] **O `review-ci` publica falha quando faltam insumos no checkout** —
  `bin/sdd-worker:1619` (`ci_snapshot`) — o snapshot copia os insumos ignorados disponíveis.
  No JRC-Brasil/expiry_guardian#78, faltaram o Prisma Client gerado e as dependências do legado.
  A suíte passou com o checkout preparado pelo runner e o status saiu verde no SHA final.
  Direção: checar o preparo do snapshot antes de publicar e distinguir falha de ambiente da suíte.
  — descoberto por `Codex` na missão `20261220-vdr-catalogo-de-equipamentos` (2026-12-21)

- [ ] **O `pr-ready` só aceita a conversa fechada que diz "Fixed in", até quando nada foi consertado** —
  `bin/sdd-worker:2114` (`review_reply_body`) — no #646 e no #657, achado recusado com motivo teve de levar a frase de
  consertado, e a resposta com o motivo real deu `changed after its disposition`. Direção: uma segunda frase fixa,
  para o tratado sem conserto, no mesmo leitor RESOLVED by ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc
  — found by `Claude` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

- [ ] **O worker não ignora disposições em cercas recuadas** — `bin/sdd-worker:1924` (`review_dispositions`) —
  O leitor só reconhece cerca na coluna 1. Um exemplo na coluna 1 dentro de cerca recuada conta como evidência.
  Medir o recuo inverteu o veredito em cercas de lista (r2 do L8e). Sem caso real: vai para os decididos no pós-merge.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` — descoberto por `sdd-executor`
  na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)

### Saída humana e cosmética

### Comentário e registro

- [ ] **O guia de entrada do kit acumula detalhes de operação** — `CLAUDE.md:81`
  (`Achado fora de escopo`) — o guia tem 619 linhas e toda sessão que segue `AGENTS.md` precisa carregá-lo.
  O princípio 5 reúne convenção, histórico e inventário de portas. Direção: manter a rota e as invariantes no guia,
  levar as provas e o inventário ao manual operacional e medir a redução de linhas carregadas no boot.
  Fonte: `docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/45-docs.md`
  — descoberto por `sdd-docs` na missão `20261226-l9c-menos-codigo-e-menos-repeticao` (2026-12-26)

- [ ] **Documentar as quatro verificações da retro do worker Codex** —
  `commands/sdd-worker.md:528` (`before pushing`) — o piloto de j0ruge/skills#12 mostrou quatro lacunas.
  Em revisão pontual, `--max-phases 1` saiu 0 com REVIEW em B. Ler o veredito de `sdd why <missão> REVIEW`.
  No executor, fixtures Git do alvo herdaram `GIT_DIR` e `GIT_WORK_TREE`. Isolar o subprocesso, além do escopo da #226.
  Antes do PR, checar `TODO_FILE` sem baseline após DOCS e reancorar as referências movidas pela missão.
  Antes de devolver um Check ao executor, conferir o esperado da célula com os controles da reprodução.
  Atualizar `commands/sdd-worker.md` e `skills/sdd-worker/CHANGELOG.md` em modo lean.
  — descoberto por `worker` no piloto de j0ruge/skills#12 (2026-11-26)

- [ ] **O aceite deixa as medições do PLAN-AUTO com status de rascunho** —
  `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/00-missao.md:66` (`Gate PLAN-AUTO`) —
  No L8b, c e d ficaram pendentes no quadro após o extrato registrar APTO e os três leitores.
  O quadro também diz que falta preencher a aprovação já registrada. Isso cobra uma nova conferência na revisão.
  Direção: sincronizar a evidência no relay antes de selar o plano e preservar o recibo de leitura.
  Fonte: `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r1.md`
  — descoberto por `sdd-reviewer` na missão `20261228-l8b-runner-sensores-e-chapeus` (2026-12-28)

### Idioma

### Custo e escala

### Sem seção — chegaram depois da última classificação

> ⚠️ Esta seção **chamava-se "Adiados por YAGNI"** e não guarda mais nenhum adiamento: os três que
> havia (espelho global de vereditos, multi-missão por `git worktree`, `sdd digest`) viraram Y1–Y3
> da tabela **Decisões adiadas por YAGNI** do [`CONTEXT.md`](CONTEXT.md), onde cada um nomeia o
> evento que o reabre — pela régua D15, ausência de consumidor é decisão adiada, não achado. Os
> itens abaixo são achados de verdade que foram apendados ao fim do arquivo e nunca classificados;
> quem mexer num deles o move para a seção a que ele pertence.

- [ ] **O `budget` esconde as sessões Codex sem custo depois da troca de harness** — `bin/sdd-worker:1049`
  (`campaign known`) — a linha `billing — … unknown session(s)` só sai com `harness = codex`. Ao passar a
  campanha `20261203-m4-interface` do `expiry_guardian` a `claude`, as 39 sessões do L1, com custo `null`,
  sumiram da saída, que ficou em `campaign US$ 0.00 of 550.00`. Direção: listar as sessões de custo
  desconhecido da campanha qualquer que seja o harness atual — found by `Claude` (2026-12-07)
- [ ] **Os blocos do `/sdd-worker` que leem `BASH_REMATCH` falham no zsh do Bash tool** — `commands/sdd-worker.md:460`
  (`BASH_REMATCH`) — no Claude Code o Bash tool roda zsh, e lá `[[ =~ ]]` não preenche `BASH_REMATCH`. Com o log
  terminando em `sdd run rc=0`, o bloco deu `rc` vazio, e nem o ramo `unknown` nem o `3` roda: nada classifica a
  parada. O `grant_pattern` do lançamento e o `ready` do `merge_checked` têm a mesma forma. No `expiry_guardian` o
  rc foi lido com `tail`. No L2 da M4 (2026-12-08), `set -- $p`, `PIPESTATUS`, `${!v}` e um glob vazio
  também falharam no zsh e funcionaram com Bash. Direção: declarar Bash para os blocos e testar a chamada
  a partir de zsh — found by `Claude` (2026-12-15)

- [ ] **O `publish_grill` do worker é barrado pelo Claude Code por causa do `rm`** — `commands/sdd-worker.md:556`
  (`rm -f -- "$body"`) — rodado num `bash -c`, o bloco foi recusado pela checagem de remoção do Claude Code
  ("passes a shell -c script that runs rm"), e o corpo de JRC-Brasil/expiry_guardian#29 não saiu. Funcionou
  montar o corpo num arquivo sem remoção e mandar com `gh api -F body=@<arquivo>`. Direção: mandar o grill e o
  resto pela entrada padrão (`-F body=@-`), sem arquivo temporário — found by `Claude` (2026-12-08)
- [ ] **O ato `review` não diz como arquivar as saídas do subagente** — `commands/sdd-worker.md:704`
  (`the report`) — no L2 da M4 do `expiry_guardian`, as rodadas r5 a r10 ficaram em B em
  Documentation por saídas citadas como `out/` e não arquivadas, e pelos `*.log` que o `.gitignore` ignora.
  Fechou ao copiar a `out/` inteira para `evidencias/r<N>-out/` e conferir pelo índice do git, com `cmp`.
  Direção: o ato manda arquivar a pasta inteira e conferir pelo índice — found by `Claude` (2026-12-08)
- [ ] **O `postmerge` do worker não cita o `sdd close`** — `commands/sdd-worker.md:833` (`postmerge`) — o runner
  termina com "after the merge: sdd close", e o ato não o nomeia. No `expiry_guardian`, o EG-11 do L1 e o EG-12
  do L2 ficaram "Em andamento" no Jira até o dono pedir o `sdd close`, que os fechou. Direção: o `postmerge` diz
  quando rodar o `sdd close` e sob que autoridade, já que ele abre uma sessão paga — found by `Claude`
  (2026-12-08)

- [ ] **O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato** —
  `bin/sdd-worker:2080` (`has a missing or different reply`) — uma disposição divergente e uma resposta fora de
  `Fixed in <sha> (finding <fingerprint>).` podem cair na mesma frase. Em j0ruge/dotp-remake#83, o thread tinha
  o mesmo fingerprint e nenhum comentário editado. A resposta anterior era prosa de 756 caracteres.
  Após registrar a resposta com a forma esperada, o `pr-ready` deu `ready`. Direção: identificar a prova que
  falhou, preservando a exigência de confirmar ambas RESOLVED by ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc
  — found by `Claude` (2026-12-15)
  RECURRED 1: sdd_agents/20261228-l8b-runner-sensores-e-chapeus (2026-12-29)

- [ ] **Campanha `harness: claude` com `plan_model` do Codex não tem relay de planejamento assinável** —
  `bin/sdd-worker:218` (`requires harness: codex`) — o `codex_cost_consent` de `:1133` exige `allow_unknown_cost: true`
  no `codex-plan`, e a delegação fica ilegível com essa linha fora de `harness: codex`. No L7 da campanha
  `20261214-calibracao-ajustes` do `expiry_guardian` (`plan_model: gpt-6.3-astra`), o `codex-plan … --lot L7` deu rc 1,
  `no cost exception — …/delegation.md must sign allow_unknown_cost: true`. O plano saiu pelo `sdd-codex --hat
  sdd-planner` direto, sem a checagem por turno dos termos e do orçamento. Sem correção verificada. Direção: uma
  exceção assinada só para o planejamento Codex, com a checagem de orçamento em cada turno
  — found by `Claude` (2026-12-16)
- [ ] **O ato `plan` deixa o planner ler um `sdd-planner.md` defasado no worktree do alvo** —
  `commands/sdd-worker.md:207` (`git worktree add <mission-worktree>`) — o worktree sai da base do alvo, e as cópias
  de `.claude/agents/` só são conferidas no preflight do `run`. No L7 do `expiry_guardian`, o worktree cortado de
  `80b2b57` com o kit em `b9a681c0` tinha 5 agentes diferentes, o `sdd-planner.md` entre eles (`cmp`). Resolveu um
  `sdd install --force` num commit próprio (`c51cbeb`) antes do plano, e o preflight do `run` deu
  `8 kit agent(s) checked`.
  Direção: o ato `plan` conferir as cópias e trazê-las num commit antes do planner — found by `Claude` (2026-12-16)
- [ ] **O worker não tem como esperar o recibo do Codex, e cada sessão reescreve a espera** —
  `bin/sdd-worker:2354` (`cmd_codex_wait`) — o ato `review` previa pedir `@codex review` e esperar o recibo no head,
  com a parada `no-receipt` aos 60 minutos, mas faltava o laço.
  No L8 do `expiry_guardian`, o handoff apontava o laço do #63 "no transcript desta sessão", perdido no `/clear`, e a
  espera foi reescrita à mão. O `codex-review-state:v1` é editado no lugar: no JRC-Brasil/expiry_guardian#64, o
  comentário `7805099495` nasceu às 11:55:03 e mudou às 12:01:46, então quem espera um comentário novo não vê o
  recibo, e quem casa pela hora repete a M13. Direção: reler o corpo e conferir o SHA.
  RESOLVED by 88962a8d53c74c3fec61d3531526a25074eed49d — found by `Claude` (2026-12-17)

- [ ] **O lançamento do `/sdd-worker` só confere a missão selecionada depois do preflight inteiro** —
  `commands/sdd-worker.md:350` (`preflight_output`) — no L8a, o `sdd preflight` rodou 26 min até `preflight ok`, e
  só então o `next` recusou: `Run selection changed: approve L8a`. A causa era uma cópia da missão, ainda sem
  aprovação, deixada num worktree ligado para medir os Checks: o `next` exige toda cópia aprovada, de propósito.
  O `next`, o `run-grant` e o `codex-run` juntos levaram menos de 2 min. Direção: rodar os dois primeiros também
  antes do preflight, manter a conferência de depois, e avisar no ato `approve` que a cópia de medição conta
  — found by `Claude` no lançamento da missão `20261221-l8a-os-reincidentes` (2026-12-22)

- [ ] **O `pr-ready` aceita uma rodada delta sem a prova da leitura das junções** —
  `docs/adr/0037-review-scope-and-merge-evidence.md:32` (`junctions`) — a ADR manda registrar o resultado de cada
  merge da base, e nada confere que o registro existe. Direção: exigir na rodada o SHA de cada junção elegível.
  RESOLVED by 13b95c49e146549ac9f4d8ba8ddb2cd7240695da
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **O `review-findings --resolve` responde "Fixed in" a um achado que só foi adiado** — `bin/sdd-worker:2114`
  (`review_reply_body`) — a resposta é fixa. No j0ruge/sdd_agents#646, três achados adiados foram respondidos como
  consertados, e um comentário à mão teve de corrigir. Direção: a disposição diz se consertou ou adiou, e a
  resposta repete isso. RESOLVED by ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **A revisão e a QA abrem conserto para falha que só existe provocada à mão** — `templates/todo.md:37`
  (`Finding admission`) — a exceção do gate que aprova sem medir vale mesmo quando o erro só aparece injetado, e os
  chapéus aplicam a admissão ao backlog, não antes de abrir `R<n>` ou `F<n>`. No L9c (F3) e no L8b (R8) o worker
  parou a corrida à mão. Direção: essa falha vira limite registrado, e a admissão vale também antes do `R<n>`/`F<n>`.
  RESOLVED by cd4d926bfcbf837d8fcdab8e473a91326e14afaf
  — descoberto por `Claude` na missão `20261226-l9c-menos-codigo-e-menos-repeticao` (2026-12-26)
  RECURRED 1: sdd_agents/20261228-l8b-runner-sensores-e-chapeus (2026-12-29)

## Decidido — não reabrir
<!-- sdd:decided -->
- **O laço de melhoria da sessão interativa não enxergaria o kit** — resolvido fora do kit, sem commit deste repo: `retrofit-watch` 0.2.0 (`j0ruge/skills@960e47b`) reconhece `/sdd-*`, subagente `sdd-*` e o CLI `sdd` (2026-10-01)
- **O `RESOLVED by` não deixa a catraca descer na missão que conserta** — decidido: o item fica até o merge e sai no chore pós-merge, `templates/todo.pt-BR.md` § Ciclo de vida (2026-09-25)
- **O stub do `sdd adr new` manda escrever em `OUTPUT_LANG`, e o `check-lang.sh` lê `docs/adr/` como inglês** — limite declarado pela D15, não achado: `bin/sdd:7388` (2026-09-25)
- **Aviso de merge durante a janela do juiz** — decidido fora: depois do conserto do eixo (I2) só mudança real do kit rompe a janela, e essa é ruptura legítima — `docs/adr/0014`, missão `20261001-a-janela-nao-se-parte` (2026-10-01)
- **A refutação R2 do handoff de QA citaria evidência que não existe** — refutado: o prompt renderizado nomeava o arquivo, porque o boot_prompt expande `$TODO_FILE` para TODO.md; o item conferiu a fonte, não o prompt — `148f693:bin/sdd:1683` (2026-10-03)
- **O sdd status travaria mais de 2 min segurando a trava do checkout** — refutado como defeito sem causa e como fila: sem `--no-gates` o status avalia todo gate sob a trava, TEST_CMD e E2E_CMD incluídos, e a segura enquanto eles rodam, sem prazo; a trava é não-bloqueante, então quem chega depois não enfileira, recebe CHECKOUT-BUSY com o dono; a leitura sem trava é `sdd status --no-gates` — `bin/sdd-coordination.py:504` (2026-10-03)
- **O cmd_kaizen escalaria no-progress como fricção no rubric depois de um retry que moveu** — decidido: o código escala sem olhar o moved2, mas as linhas KAIZEN são `$meta` e ficam fora do eixo do juiz nos dois leitores; o humano lê "two sessions without satisfying the gate", que é verdade — `bin/sdd:10322` (2026-10-03)
- **A Âncora 3 do gate_QA bloquearia a missão com bug aberto de OUTRA missão** — decidido por desenho: a ADR 0009 mantém recusada a alternativa (A) da 0006, porque contar só o bug da missão troca o laço por dívida calada; a saída humana é `deferred` — `docs/adr/0009-the-genre-gains-deferred-and-hats-gain-project-exceptions.md` (2026-10-03)
- **Slug de missão em pt-BR não poderia ser citado na superfície inglesa** — decidido: o selftest do check-lang afirma de propósito que slug em prosa é pego (exit 95); slug se cita numa linha `Spec:`/`ADR:` ou sem stopword — `tests/check-lang.sh:195` (2026-10-03)
- **As skills qa-report e qa-execution não conhecem o campo Closable by** — decidido: o lado do kit fechou (o sdd install semeia o campo, o sdd preflight reprova sem ele, o sdd-qa marca); ensinar a skill de terceiro é retrofit no marketplace, não item do kit — `f7bcf10` (2026-10-03)
- **O rows=13 do gate: da QA de 20260818-lote-facil não sai do extrator** — decidido: o número citado não reproduz (o extrator dá 8, o próprio item o mediu) e a conclusão da J6 segue certa; handoff de fase encerrada não se reescreve — `docs/handoffs/20260818-lote-facil/30-handoff-qa.md:7` (2026-10-03)
- **Nada mediria se o esperado de um Check do checkpoint ainda reproduz** — limite declarado: o cabeçalho do sensor diz que ele não mede o valor ao lado da seta, de propósito; rodar os Checks custaria a suíte por célula — `tests/check-checkpoint.sh:45` (2026-10-03)
- **O kit não tem CHANGELOG.md, e a fase DOCS cobraria um** — decidido: a linha do CHANGELOG na DOCS é condicional (só quando a missão entrega algo visível) e nenhum gate a cobra; o registro do kit é KAIZEN_LOG.md, handoffs, git log e corpo do PR — `agents/sdd-docs.md:49` (2026-10-03)
- **O teto de orçamento não conhece "missão reaberta"** — decidido: a porta humana para gastar mais é `--budget-override` com a nota intervention: que o runner escreve (anatomia §7) — `bin/sdd:5106` (2026-10-03)
- **O gate: do frontmatter da revisão só é cobrado quando existe** — decidido, sem conserto: as 6 rodadas sem o campo (de 30) são de 2026-08-16/17, anteriores a ele, e as 24 seguintes o trazem — `bin/sdd:1835` (2026-10-03)
- **run_phase cria o diretório de log da sessão sem guarda** — decidido, sem conserto: a falha é alta e fechada (rc 1 antes de abrir sessão, zero gasto) e nunca foi observada — `bin/sdd:4745` (2026-10-03)
- **Check de ausência reprovaria o conserto que precisa citar o defeito** — decidido: falha fechada, um caso em 2026-08-16; a regra de redação de Check do planner vem com o achado do Check que nasce verde, na leva 4 — `docs/handoffs/20260816-runner-sem-dividas/checkpoint.md:20` (2026-10-03)
- **A suíte segue acima do alvo "<30 s" da D7** — decidido: o critério (4) da D7 passa a ser o prazo por passo do step_timeout (8× o tempo ocioso, piso 60 s), que já é o orçamento medido e cobrado; o 🚩 do CONTEXT.md fecha — `tests/run-all.sh:168` (2026-10-03)
- **O 2º Python do worker custa ~30 ms em toda chamada coordenada** — decidido: 30 ms por chamada não chega ao humano; provar o worker por FD herdado pede ADR e fica na gaveta, F1 P1 — `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md:67` (2026-10-03)
- **35% do docs/pipeline.md seria um subsistema só, e cresceria a cada missão do ledger** — decidido, sem refator: as seções do ledger e do juiz são 525 de 1562 linhas (33,6%), estáveis em 33–34% desde 2026-09-29 depois do pico de 48% em 2026-08-31, e nenhum boot_prompt lê o pipeline.md, então nenhuma fase paga o índice inteiro; reabre se a fatia passar de 40% ou se um boot passar a ler o arquivo — `docs/pipeline.md:1100` (2026-10-04)
- **Test Coverage = A do revisor implicaria que os casos negativos existem** — decidido como limite: a nota de revisão é rótulo que o próprio modelo escreve, e a anatomia §4 o declara; a parte barata e real, o executor sabotar a linha nova de um R<n>, é o I3 de 20261004-lote-4-a-catraca-zera; reabre quando um segundo P1 escapar de um Test Coverage = A numa missão headless — `.claude/rules/anatomia-do-agente.md:126` (2026-10-04)
- **Nenhum instrumento mediria prosa de CONTRATO fora de templates/** — decidido: a fase DOCS é a dona dessa prosa (a checklist de drift do 45-docs.md percorre o diff inteiro da missão), o config/schema.md já é medido contra o load_config pelo sdd health, a tabela de agentes do README bate 8 = 8, e os drifts registrados foram pegos antes do merge; o limite está no cabeçalho do sensor; reabre quando um drift de contrato escapar para a main — `tests/check-templates.sh:39` (2026-10-04)
- **O checkpoint não teria grafia para incremento cujo produto não é commit** — decidido: a grafia é o commit de registro — o ato fora do git (e-mail, página da KB, config no IdP) deixa na pasta da missão um record-<ID>.md com o que foi feito, a URL ou o ID e a data, e o hash dele vai na célula Commit que o gate_EXEC já lê; passo pós-merge ou de janela externa sai da tabela para as Pendências para o humano do 00-missao.md ou para a missão seguinte (o token de espera é o Y8 do CONTEXT.md); os casos medidos (o I5 da LH-3, KB sem commit; o I6 de 20260918-a-excecao-do-chapeu-e-o-genero-diferido, pending eterno; os I1–I3 de 20260825-cif-forma-pagamento no sales_quote, blocked eterno) não são migrados, porque handoff fechado não se reescreve — `templates/checkpoint.md:35` (2026-10-04)
- **Drift de comentário em código não teria dono: nem a DOCS nem a EXEC** — decidido: comentário de código é do código — a REVIEW o manda para um lote R<n> da EXEC, a DOCS marca ⛔ com o texto proposto (o bin/sdd fica fora do writes: dela, e o gate só recusa ⛔ em documento que ela pode escrever), ou ele vai para o TODO_FILE quando o carimbo não compensa; o caminho estreito "a DOCS edita só hunk de comentário" falharia aberto, porque o bin/sdd tem 6 heredocs e # dentro de string, awk e jq; 0 hat-crossed por código em 15 sessões DOCS desde 2026-09-12 — `agents/sdd-docs.md:104` (2026-10-04)
- **A entrada do índice na árvore do kit leva vírgula inicial (`@,100644:…`)** — decidido (D15): o mawk avalia o lado esquerdo de `ix[q] = (q in ix) ? … : e` antes do `in`, então toda entrada nasce com `,`; é representação interna, igual nas duas amostras que a guarda compara, e o motivo do `kit-touched` não a imprime — sem consumidor, não é achado — `bin/sdd:4078` (`kit_guard_tree`), revisão final de `20261008-lote-6-as-quatro-que-faltam` (2026-10-08)
- **`kit_checkout_targets_run` com `REPO_ROOT` vazio responderia "recusado"** — decidido (D15): inalcançável, a recusa de identidade do `cmd_kaizen` vem antes e o `load_config` sempre publica a raiz; reabre se a função ganhar outro chamador — `bin/sdd:11342` (`kit_checkout_targets_run`), revisão final de `20261008-lote-6-as-quatro-que-faltam` (2026-10-08)
- **A regra 2 do check-checkpoint deixa abertos os casos que só o runtime decide** — decidido sem conserto (decisão 1 do lote 10): um leitor de texto não decide o terceiro descritor, o alvo de runtime (`2>$f`), a grafia da stdout que o sistema resolve, a palavra que abre com expansão lida como operando, o `POSIXLY_CORRECT` ou outro grep, nem o nome que substitui o grep; a peça que mediria a Check em execução não tem dono (no PLAN a asserção ainda não existe, e gate não executa texto de modelo); 0 de 67 checkpoints escrevem uma dessas grafias, e o cabeçalho do sensor as declara; reabre quando uma Check real escrever uma delas — `docs/handoffs/20261016-lote-10-as-cinco-livres/00-missao.md` (2026-10-16)
- **A regra 2 aceita a âncora seguida de uma expansão no padrão** — decidido sem conserto (decisão 1 do lote 10), confirmando a decisão 8(a) do lote 9: o padrão `dq` ancora pelo prefixo literal antes da 1ª expansão, limite declarado no cabeçalho do sensor; recusá-lo deixaria vermelha a varredura do kit em 2 checkpoints fechados (a I10 de 20261002-onde-o-comando-do-humano-escreve e a I20 de 20261003-lote-3-a-catraca-desce, cuja expansão é uma contagem da catraca), e nenhum texto prova que a expansão não acrescenta padrão nem alternância; reabre quando uma Check real escrever, depois da âncora, uma expansão que possa trazê-los — `docs/handoffs/20261016-lote-10-as-cinco-livres/00-missao.md` (2026-10-16)
- **A menção `@codex review` no corpo do PR não pediria a revisão do Codex** — refutado: no PR `j0ruge/dotp-remake#11`, aberto às 22:34:17Z com a menção no corpo, o Codex abriu o Code Review de `d959395` 14 s depois ("Manual request" no resumo do bot), sem o aviso "create an environment" dos #9 e #10 — `j0ruge/dotp-remake#11` (2026-10-19)
- **O reteste da QA daria pass ao que a correção quebrou ao lado** — decidido: o reteste é da skill `qa-execution`, que já traz o protocolo no seu `references/fix-loop.md`; destino: retrofit na skill, issue #497 — `config/schema.md` (2026-12-24)
- **O agente que corrige gravaria a seção Fix só no fim** — decidido: a seção Fix e o status do bug são das skills `qa-execution` e `qa-report`; destino: retrofit na skill, issue #498 — `config/schema.md` (2026-12-24)
- **A confirmação do worker falharia com o pipe fechado** — limite declarado pela D15, visto uma vez, issue #563 — cabeçalho de `tests/check-worker.sh` (2026-12-24)
- **O npm real alteraria o veredito do fixture de READ_EXTRA** — limite declarado pela D15, vermelho falso sob carga, issue #542 — cabeçalho de `tests/check-preflight.sh` (2026-12-24)
- **O autocontrole dos templates alteraria a origem num link simbólico** — limite declarado pela D15: o repo não tem `templates/` como link, issue #543 — cabeçalho de `tests/check-templates.sh` (2026-12-24)
- **O teste do retry de REVIEW perderia a segunda sessão** — limite declarado pela D15, visto uma vez, issue #544 — cabeçalho de `tests/check-autonomy.sh` (2026-12-24)
- **O leitor da tabela do checkpoint aceitaria linhas de blocos HTML** — limite declarado pela D15: soma incremento, nunca esconde, issue #565 — cabeçalho de `tests/check-checkpoint.sh` (2026-12-24)
- **A prova do adaptador Codex pediria um Python mais novo que o do kit** — limite declarado pela D15: a suíte pede 3.11 e o kit em uso 3.9, issue #552 — cabeçalho de `tests/check-codex-adapter.py` (2026-12-24)
- **O `--baseline` do `check-todo` aceitaria a troca do título de um item** — limite declarado pela D15: o plano do espelho acusa com `RENAME?`, issue #556 — cabeçalho de `tests/check-todo.sh` (2026-12-24)
- **Dois itens abertos no mesmo símbolo passariam por todos os sensores** — limite declarado pela D15: o sensor não promete achar duplicata, issue #634 — cabeçalho de `tests/check-todo.sh` (2026-12-24)
- **Um temporário dentro de um repositório git deixaria a suíte vermelha** — limite declarado pela D15, com a saída (limpar `TEMP`, `TMP` e `TMPDIR`), issue #638 — cabeçalho de `tests/isolate-git.sh` (2026-12-24)
- **A contagem de credenciais da r15 ficaria sem o resultado bruto** — decidido: a saída original não existe mais, e handoff de missão encerrada não se reescreve, issue #566 — `docs/handoffs/20261130-sdd-delta-checks/40-review-r15.md` (2026-12-24)
- **O handoff da R8 da L5b ficaria sem a saída de cada sabotagem** — decidido: o inventário do L8a diz o que há e o que falta em 50 casos e 12 controles, e as saídas originais não existem mais; as lacunas vão à rodada final de mutação, issue #533 — `docs/handoffs/20261221-l8a-os-reincidentes/record-I2.md` (2026-12-24)
- **A revalidação do plano adiantado poderia dispensar o pós-merge do antecessor** — decidido: não é defeito; esperar é a regra segura, e o atalho pouparia uns 15 min afrouxando a conferência, issue #623 — `commands/sdd-worker.md` (2026-12-24)
- **Quatro registros da L8a ficariam sem prova completa da medição (F3, R5 e R6, F1 e r1)** — decidido: handoff e rodada de missão encerrada não se reescrevem, o mesmo caso da #533 e da #566 — `docs/handoffs/20261221-l8a-os-reincidentes/40-review-r2.md` (F1 e r1) e `40-review-r4.md` (F3, R5 e R6) (2026-12-24)
- **O `sdd close` atribui à base a prova de um commit de outra ref** — limite aceito pelo dono para valores com quebra de linha ou troca de upstream durante a listagem. Confirmar o conserto na base antes da limpeza — `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r5.md` (2026-12-29)
- **A fixture do pool pode contar zero slots quando a leitura de descritores falha** — limite aceito. A falha só foi reproduzida com rc 1 injetado em `find /proc/self/fd`. A leitura válida detecta o slot herdado — `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md` (2026-12-29)
- **A sonda de saúde aceitaria a troca do alvo do Check de baseline** — nenhum projeto real esbarrou nisso, e o dono decidiu não consertar — `docs/handoffs/20261130-sdd-delta-checks/40-review-r20.md` (2026-12-28)
- **O leitor da DOCS recusaria duas tabelas completas em itens seguidos de lista** — limite do L8a, recusa a mais e nada pendente escapa; nenhum projeto real esbarrou nisso, e o dono decidiu não consertar — `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md` (2026-12-28)
- **O `pr-ready` localizaria mal a proposta na primeira linha e sob título sublinhado** — limite aceito: recusa a mais na primeira linha, e `section "…", append` pode aceitar um trecho posto em outra seção quando o documento usa título sublinhado; nenhum projeto real esbarrou nisso, e o dono decidiu não consertar — `bin/sdd-worker` (`destination_issue`) (2026-12-28)
- **A receita de fechamento do planner aceitaria o item reaberto e depois apagado sem registro** — nenhum projeto real esbarrou nisso, e o dono decidiu não consertar — `agents/sdd-planner.md` (`may_be_absent`) (2026-12-28)
