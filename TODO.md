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

- [ ] **O carimbo é tudo ou nada: uma linha de prosa em `agents/` refaz o catálogo inteiro** — `bin/sdd:2921`
  (`MUTATION_STAMP_PATHS`) — a chave é um md5 dos arquivos rastreados em `bin/ tests/ templates/ config/ agents/`,
  menos o `tests/health-baseline.txt`, e o pulo do catálogo (PR #330) só vale com ela igual. O PR #337 mudou
  prosa do `agents/sdd-executor.md` e uma sonda do `check-hat.sh`, e o `sdd health` refez o catálogo (775
  mutantes em 2026-10-26) por mais de 3 h, até o dono mandar parar: ele pediu não recarimbar o que já está
  carimbado. Nenhum veredito por mutante persiste (o mapa guarda o matador e o tempo). Direção: guardar o veredito
  com as dependências do mutante (alvo, sensores, runner, config) e refazer só o que mudou, e sempre o sobrevivente.
  — descoberto pelo relay da 3.5d do `dotp-remake`, com o dono (2026-11-02)

### Sensores que faltam

- [ ] **A sonda de saúde deixa passar a troca do alvo do Check de baseline** —
  `tests/check-health.sh:179` (`--findings-baseline`) — Em cópia, o replay aceitou o baseline alternativo correto
  e a sonda passou, enquanto a célula original reprovou o baseline ativo obsoleto.
  Direção: definir como verificar o vínculo entre a célula e os arquivos medidos.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r20.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **O LOW de comportamento que a rodada do worker manda ao chore volta como achado do Codex** —
  `commands/sdd-worker.md:680` (`Fix what the round finds`) — sob a régua A (decisão do dono, 2026-11-18) o
  LOW vai ao chore, mas o item `codex` do `pr-ready` pede recibo sem achado aberto. Duas vezes o Codex deu P2
  a um LOW deixado ao chore e a rodada voltou ao PR: no PR #457 (`af6d490`, um dos LOW da r4) e no PR #458
  (`f2559cb`, o LOW 3 da r3, consertado em `3000409`; 38 min do recibo ao merge). Os três LOW só de
  comentário da r5 do PR #460 ele não levantou. Direção (decisão do dono, toca a régua A): o `review` conserta
  na leva o LOW que nomeia entrada e saída errada; só o de prosa ou registro vai ao chore, como no `sdd-reviewer`.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)

- [ ] **O `pr-ready` conta como fechado o thread que o próprio bot resolveu, sem resposta do worker** —
  `bin/sdd-worker:1802` (`reviewThreads`) — o item `threads` lê só o `isResolved`. No PR #458, 14 dos 16
  threads foram resolvidos pelo `coderabbitai[bot]`, 12 sem resposta do worker, com o bot sem cota (`Review
  limit reached` sobre `4ef8e23..f2559cb`), e o verbo deu `ready`. Os 12 eram consertos reais, mas o thread
  que o bot fecha porque a linha mudou passa calado. Vizinho de "Nenhum ato do worker resolve os threads".
  Direção: ler `resolvedBy` e os autores, e contar como aberto, pelo id, o thread resolvido por outra conta
  sem resposta da conta do PR.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)

- [ ] **A parada `conflict` do worker leva ao dono a linha de estado que os dois lados reescreveram** —
  `commands/sdd-worker.md:911` (`conflict`) — só o conflito no `TODO.md` e na catraca fica com o worker. No L4
  (`20261121-l4-preflight-health-e-sensores`) o publisher parou (`b03993b`) num conflito com a `main` do PR #460 na
  linha F6 da gaveta, que todo lote reescreve: cada lado com a sua frase, e a união resolveu (`67d69db`), mas a
  campanha esperou o dono das 04:25 às 07:49. Direção (decisão do dono): a parada lista, com o `TODO.md` e a
  catraca, os arquivos de estado que o worker resolve pela união (hoje a gaveta), nomeada no merge e no diário.
  — registrado a pedido do dono na parada `conflict` do L4, campanha `20261117-zerar-as-issues` (2026-11-22)

### Contrato e configuração

- [ ] **O exemplo de F no chapéu de QA passa no lint e falha ao executar o Check** —
  `agents/sdd-qa.md:134` (`green AND re-walk`) — o esperado do exemplo fica fora das crases. A célula em `done`
  passa em `--check`, mas `--green` dá rc 1 antes de executar o comando. Direção: mostrar um Check executável com
  a regressão e a jornada e verificar a célula no leitor.
  Fonte: `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r5.md`
  — descoberto por `sdd-reviewer` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

- [ ] **Ninguém confere de tempos em tempos se o que usamos de terceiros tem versão nova** —
  `bin/sdd:8932` (`KIT_THIRD_PARTY_SKILLS`) — skills, plugins e ferramentas externas (a lista está em *Credits* do
  `README.md`) só mudam quando alguém lembra. Direção: conferência periódica, com aviso quando vencer (proposta: a cada
  30 dias, pelo `sdd health`), que lista o que tem versão nova. Atualizar um de cada vez, lendo o que mudou, com a
  suíte e o `sdd health` verdes antes e depois, e com a versão anterior guardada para voltar.
  — descoberto por `Claude`, a pedido do dono (2026-12-24)

- [ ] **O worker não ignora disposições em cercas recuadas** — `bin/sdd-worker:1872` (`review_dispositions`) —
  No mawk, o leitor deixa espaços antes do delimitador recuado. Pode tratar exemplo como evidência de revisão.
  Direção: medir o recuo de até três espaços e testar a recusa de uma disposição dentro de uma cerca recuada.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` — descoberto por `sdd-executor`
  na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)

- [ ] **O EXEC Codex não consegue repetir o TEST_CMD que usa loopback** — `bin/sdd:6712` (`[ "$hat" = sdd-qa ]`)
  Na S11 do `ui24_agent`, o preflight com `CODEX_TEST_LOOPBACK=on` (kit local `cf1f794b`) passou 18.810 testes.
  No EXEC, o mesmo `uv run pytest -q` passou 18.806 e falhou nos quatro testes de sockets locais.
  Direção: oferecer ao EXEC um modo de repetir apenas o `TEST_CMD` pelo sandbox já usado pelos gates.
  Aceite: reproduzir a suíte no EXEC e no preflight com a opção ligada e medir o comportamento com ela desligada.
  — registrado a pedido do dono durante a S11 do `ui24_agent` (2026-12-12)

### Saída humana e cosmética

### Comentário e registro

- [ ] **O handoff da EXEC aponta um commit anterior ao desbloqueio** —
  `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/20-handoff-exec.md:25` (`HEAD do reteste do gate EXEC`)
  — no SHA da r7 (`edbf8281`), o estado citava `263a1387`. O desbloqueio `5b97cc57` tem como pai `6958b9ef`.
  O handoff passou a citar seu pai imediato, `f2c5de1f`. RESOLVED by 88862c15
  Fonte: `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r7.md`
  — descoberto por `sdd-reviewer` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

- [ ] **O handoff da EXEC atribui o mesmo retorno a chamadas sobrepostas de review-suite** —
  `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/20-handoff-exec.md:235` (`segunda chamada independente`)
  — no sdd_agents, a segunda chamada independente dá rc 75 com CHECKOUT-BUSY. Na aninhada, ambas dão rc 0.
  Direção: nomear a forma de chamada e registrar o resultado esperado de cada reteste. RESOLVED by bb5cad2a
  Fonte: `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r8.md`
  — descoberto por `sdd-reviewer` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

- [ ] **Documentar as quatro verificações da retro do worker Codex** —
  `commands/sdd-worker.md:502` (`before pushing`) — o piloto de j0ruge/skills#12 mostrou quatro lacunas.
  Em revisão pontual, `--max-phases 1` saiu 0 com REVIEW em B. Ler o veredito de `sdd why <missão> REVIEW`.
  No executor, fixtures Git do alvo herdaram `GIT_DIR` e `GIT_WORK_TREE`. Isolar o subprocesso, além do escopo da #226.
  Antes do PR, checar `TODO_FILE` sem baseline após DOCS e reancorar as referências movidas pela missão.
  Antes de devolver um Check ao executor, conferir o esperado da célula com os controles da reprodução.
  Atualizar `commands/sdd-worker.md` e `skills/sdd-worker/CHANGELOG.md` em modo lean.
  — descoberto por `worker` no piloto de j0ruge/skills#12 (2026-11-26)

### Idioma

### Custo e escala

- [ ] **Os Checks repetem os sensores que a suíte do gate acabou de rodar no mesmo commit** —
  `tests/check-checkpoint.sh:2294` (`red_beside`) — na r4 do L9a, 13 Checks levaram 630 s depois de uma suíte
  verde de 444 s. O dono autorizou aproveitar o resultado (mesmo commit, árvore limpa, só verde). O I3 do L9a
  tentou ler o trecho do sensor no log e saiu depois de 11 consertos em 7 h (`ff563bf3` a `553e967f`, revertidos).
  Direção, pedida pelo dono: voltar mais simples, sem interpretar a célula do Check nem recortar o log
  Fonte: `docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/40-review-r4.md`
  — descoberto por `claude` na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-25)

### Sem seção — chegaram depois da última classificação

> ⚠️ Esta seção **chamava-se "Adiados por YAGNI"** e não guarda mais nenhum adiamento: os três que
> havia (espelho global de vereditos, multi-missão por `git worktree`, `sdd digest`) viraram Y1–Y3
> da tabela **Decisões adiadas por YAGNI** do [`CONTEXT.md`](CONTEXT.md), onde cada um nomeia o
> evento que o reabre — pela régua D15, ausência de consumidor é decisão adiada, não achado. Os
> itens abaixo são achados de verdade que foram apendados ao fim do arquivo e nunca classificados;
> quem mexer num deles o move para a seção a que ele pertence.

- [ ] **O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo** —
  `bin/sdd:2632` (`cell == "n/a"`) — o gate rejeita texto adicional na célula de status, e nada diz como marcar o `⛔`
  já aplicado. Na 7b1 do `dotp-remake` o relay aplicou o texto (`756d51b`) e escreveu `⛔ → aplicado em 756d51b`;
  a run, ainda viva depois do PR, leu a célula como pendente, abriu uma DOCS de US$ 1,23 e a trocou por `✅` com o
  hash (`9c373d2`). Direção: a linha `- [ ] ⛔` do corpo do PR (`agents/sdd-publisher.md:79`) e o
  `docs/pipeline.md:521` dizem que o `⛔` aplicado vira `✅` com o hash do commit.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **No alvo, o checkout da campanha é o da missão, e uma linha do journal durante o run para a fase** —
  `commands/sdd-worker.md:103` (`journal.md`) — o passo 5 só proíbe o journal no checkout do kit, e a seção do
  worktree (linha 122) supõe a missão fora do checkout da campanha. No `curso-ddd` os dois são o mesmo, no ramo da
  missão. Medido numa fixture com o `hat_guard_check` (`bin/sdd:5197`): uma linha nova num journal limpo durante a
  REVIEW dá `touched 1 path(s) outside its writes`, o `hat-crossed`; com o journal já sujo antes da fase, nada; na
  EXEC, nada. O `dirty-tree` só para a EXEC com a suíte vermelha. Direção: o passo 5 vale também para esse checkout.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **Sob merge delegado, o run diz que só falta o merge com a REVIEW em B, e o `pr-ready` recusa** —
  `bin/sdd:11677` (`pipeline complete`) — a spec do merge delegado (§1 e M5) diz que o piso B do
  `REVIEW_PROSE_CRITERIA` não basta ao dono e que a régua é do alvo, mas nada a configura: o `curso-ddd` ficou
  com o `REVIEW_PROSE_MIN_GRADE="B"` do starter. A r3 deu Documentation B, o `gate_REVIEW` passou, e o run disse
  `only the merge is left`; o dono pediu o merge, o `pr-ready` deu `not-ready review: … every row must read A`
  (rc 1), e o ato `review` fez a r4 com o PR aberto, como na 5a do M5. Direção: o `allows run` avisa no nível
  `merge` com o piso abaixo de A no worktree da missão, e o fim do run nomeia o próximo ato do worker.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-24)

- [ ] **O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test`** — `bin/sdd:7328`
  (`npm test`) — o `node_test_cmd` encadeia os scripts de gate e termina sempre em `npm test`, declarado ou
  não, e sempre com `npm`, mesmo com `bun.lock`. No `expiry_guardian` (só `build`, `lint`, `dev`, sem `test`;
  `bun.lock` e `bunfig.toml`) saiu `npm run lint && npm run build && npm test`, e o `sdd preflight` reprovou
  (`TEST_CMD FAILED (rc 1)`); reproduzido num repo de rascunho, onde o `npm test` sozinho sai com rc 1.
  Direção: só pôr o `npm test` quando `scripts.test` existe, e escolher o runner pelo lockfile
  (`bun.lock`/`bun.lockb` → `bun run`, `pnpm-lock.yaml` → `pnpm`, `yarn.lock` → `yarn`).
  — descoberto pela retro do retrofit-watch ao instalar o kit no `expiry_guardian` (2026-11-23)

- [ ] **O `sdd install` deixa vazio o `READ_EXTRA` que o `sdd preflight` pede logo em seguida** —
  `config/starter.conf:60` (`READ_EXTRA=""`) — o preflight já acha a skill `codereview:codereview` e diz a
  entrada exata (`$HOME/.claude/plugins/cache/chewiesoft-marketplace/codereview`), mas o install semeia o
  starter com a chave vazia. Todo alvo novo nasce com a REVIEW sem ler as references da skill, a mesma
  leitura negada que a fase do `1fcb66cc` sofreu em 2026-11-18, até alguém copiar o aviso à mão.
  Direção: o install semear o `READ_EXTRA` com as entradas que a busca do preflight resolve (o mesmo
  `plugin_install_paths`), e avisar só do que não achou.
  — descoberto pela retro do retrofit-watch ao instalar o kit no `expiry_guardian` (2026-11-23)

- [ ] **O teste de autocontenção lê "só os três arquivos", e a sessão nova acusa o que o kit já garante** —
  `agents/sdd-planner.md:357` (`reading **only**`) — a fase EXEC abre com `--agent sdd-executor` (`bin/sdd:6152`),
  e o fluxo `approve` → TICKET commita a missão e cria a branch. A primeira rodada, só com os três arquivos, deu
  três bloqueantes que não eram: a branch e a pasta da missão fora do git, a permissão de escrever no
  `.sdd/config.sh` (`writes: ""` é escrever em qualquer lugar) e o formato da nota (`agents/sdd-executor.md:217`).
  A segunda, com o `sdd-executor.md`, deu zero. Direção: o § 5 e o `templates/plano.md:9` dão à sessão do teste
  a definição do executor e dizem o que o runner já faz. Vizinho do item do critério c, que é outro defeito.
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca** —
  `tests/check-checkpoint.sh:248` (`DECLARED LIMITS of the pass mark`) — a regra 2 aceita
  `grep -c '^ *✓ .*REGUA-0[1-6]'`, mas o vitest 3.2.7 monta a linha com o nome completo (arquivo > describe >
  teste): numa saída sintética, essa forma deu 6 com dois ids repetidos e 6 com o id num `describe`. Com
  `FORCE_COLOR` ou `CI` no ambiente, a cor vem antes do `✓` e o Check dá 0 com o incremento certo; o `NO_COLOR`
  vence (tinyrainbow 2.0.0, `chunk-BVHSVHOK.js:59`). Nenhum dos dois está nos limites declarados. Direção:
  declará-los, e o planner escrever `NO_COLOR=1` e contar ids distintos (` > <id> — `, `sort -u` por herestring).
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê** —
  `tests/check-checkpoint.sh:1107` (`left outside the clean captures`) — num Check que lê o `$o` só por greps
  ancorados, acrescentar `lint >/dev/null 2>&1; e=$?` faz o `grep -c . <<< "$l"`, que não lê o `$o`, dever
  âncora: "1 of 2 pattern(s) anchored". Com `2>/dev/null` no lugar, passa ("1 under the anchor rule, none
  blind"); reproduzido em quatro células mínimas. Um descarte para `/dev/null` não mistura nada que um grep
  leia, e a mensagem aponta os greps, e não a mescla. Direção: tratar o descarte como sem mescla, ou o FAIL
  dizer que o leitor caiu no modo estrito e por qual mescla.
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **Campanha em Codex acumula cópias de agente defasadas sem aviso** — `bin/sdd:8721` (`PHASE_ENGINE`)
  — o check `agent … stale` do preflight só roda com `PHASE_ENGINE=claude`, e no Codex o runner lê
  `$SDD_HOME/agents/<hat>.md`. No `expiry_guardian`, seis cópias de `.claude/agents/` ficaram atrás do kit
  `0ad6113e` e só apareceram ao passar a campanha a `harness: claude` (JRC-Brasil/expiry_guardian#26).
  O worker também não tem roteiro da troca: harness, `exec_model`, `allow_unknown_cost`, `PHASE_ENGINE`,
  reassinatura e cópias.
  Direção: avisar cópia defasada nos dois engines e um passo de troca de harness no `commands/sdd-worker.md`
  — found by `Claude` (2026-12-07)
- [ ] **O `budget` esconde as sessões Codex sem custo depois da troca de harness** — `bin/sdd-worker:1049`
  (`campaign known`) — a linha `billing — … unknown session(s)` só sai com `harness = codex`. Ao passar a
  campanha `20261203-m4-interface` do `expiry_guardian` a `claude`, as 39 sessões do L1, com custo `null`,
  sumiram da saída, que ficou em `campaign US$ 0.00 of 550.00`. Direção: listar as sessões de custo
  desconhecido da campanha qualquer que seja o harness atual — found by `Claude` (2026-12-07)
- [ ] **Os blocos do `/sdd-worker` que leem `BASH_REMATCH` falham no zsh do Bash tool** — `commands/sdd-worker.md:449`
  (`BASH_REMATCH`) — no Claude Code o Bash tool roda zsh, e lá `[[ =~ ]]` não preenche `BASH_REMATCH`. Com o log
  terminando em `sdd run rc=0`, o bloco deu `rc` vazio, e nem o ramo `unknown` nem o `3` roda: nada classifica a
  parada. O `grant_pattern` do lançamento e o `ready` do `merge_checked` têm a mesma forma. No `expiry_guardian` o
  rc foi lido com `tail`. No L2 da M4 (2026-12-08), `set -- $p`, `PIPESTATUS`, `${!v}` e um glob vazio
  também falharam no zsh e funcionaram com Bash. Direção: declarar Bash para os blocos e testar a chamada
  a partir de zsh — found by `Claude` (2026-12-15)
- [ ] **O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora** —
  `tests/check-todo.sh:93` (`within 10 lines`) — o item consertado fica aberto até o chore pós-merge, e a âncora
  ainda aponta o que o conserto tirou. No JRC-Brasil/expiry_guardian#57, o `b9043fb` tirou "oito jornadas" do
  `DESIGN.md`, e o item marcado deu âncora fora do alvo. O contorno foi reapontar a âncora para o que o conserto
  escreveu (`b20d48e`). Direção: o lint medir a âncora do item `RESOLVED by` no pai do hash, ou o ciclo de vida
  do template mandar reapontar no mesmo commit — found by `Claude` (2026-12-16)
- [ ] **Fora do kit, o `review-suite` não deixa bloco de evidência, e o revisor roda a suíte de novo** —
  `bin/sdd:15445` (`review_suite_produce`) — o `review_suite_produce` só oferece o bloco quando o projeto é o
  `sdd_agents` com `TEST_CMD=tests/run-all.sh`; num alvo ele roda o `TEST_CMD` e devolve só o rc. No L4 do
  `expiry_guardian`, as rodadas r3 a r6 rodaram o gate duas vezes cada, uns 3 min a mais por rodada, e os logs do
  verbo não têm `sdd:review-suite`. Direção: oferecer o bloco também no alvo, ou o verbo dizer que o revisor
  vai repetir a suíte RESOLVED by 85e840c1 — found by `Claude` (2026-12-16)

- [ ] **O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão** —
  `bin/sdd:10934` (`approval_check_changes`) — a aprovação recusa mudança fora da pasta da missão e do arquivo do
  `adr:`, e só esse ADR vira `accepted`. No L8 do `expiry_guardian`, com o ADR 0015 no `adr:` e o 0018 ligado pelo
  `sdd adr new --spec`, o relay pôs o 0018 `proposed` num commit (`e68a19e`), rodou o `sdd approve` (`7727556`, só o
  0015) e passou o 0018 a `accepted` em outro (`33916cf`). O roteiro saiu do plano, e nada confere o segundo ADR
  antes do EXEC. Sem correção verificada. Direção: o `adr:` listar os arquivos que o dono revisa no mesmo
  aceite, com a guarda de escopo aplicada a todos os caminhos — found by `Claude` (2026-12-17)
- [ ] **O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo** —
  `tests/check-todo.sh:130` (`--baseline fails only on the violations`) — ele mede a cópia do `TODO.md` em `<ref>`
  contra os arquivos do HEAD. Um PR que desloca o arquivo ancorado sem tocar o `TODO.md` faz a base falhar igual, e
  a violação sai herdada. No JRC-Brasil/expiry_guardian#58, o `--anchors` deu `2 off target`, e o `--baseline` deu
  `0 new shape violation(s) … (2 inherited)`; a base, na árvore dela, deu `0 off target`. Sem correção verificada.
  Direção: medir a cópia de `<ref>` na árvore de `<ref>` — found by `Claude` (2026-12-16)

- [ ] **O `sdd preflight` trava o relançamento de uma missão que já rodou fases** — `bin/sdd:8811` (`_pf_dirty_msg`)
  e `commands/sdd-worker.md:319` (`A failed preflight`) — o relançamento repete o preflight do começo da missão. No L3
  do som, o sensor do F1 da QA estava vermelho por desenho, e o preflight recusou a suíte; o dono relançou sem ele. No
  L1 das animações, depois de um I<n> `blocked`, as fumaças do Godot tinham gerado 36 `*.cs.uid` sem rastreio, e deu
  `working tree dirty`; o preflight inicial passou com o worktree novo. Direção: um gate de retomada que reconheça
  a falha esperada de F<n> ou R<n> e a origem comprovada dos artefatos gerados pela própria fase.
  — descoberto pela sessão orquestradora nas campanhas `20261203-som-do-dotp-2014` e
  `20261205-animacoes-do-dotp-2014` do dotp-remake (2026-12-05)

- [ ] **A nota de sabotagem de um `R<n>` de segredo repete o literal que ele tirou** — `agents/sdd-executor.md:126`
  (`R<n> sabotage:`) — no L2 da M4 do `expiry_guardian`, o R1 tirou dois literais de token de um teste, e as
  notas "posta de volta a linha apagada `…`" os citaram. O Check do R1 passa o pré-scan de segredos sobre o
  diff da missão, notas inclusive: voltou a `0 3`, o R2 marcou o R1 `blocked` e o run saiu com rc 3.
  Direção: descrever a linha posta de volta, sem citá-la, quando ela é o que um scanner do Check lê — found by
  `Claude` (2026-12-08)
- [ ] **O `publish_grill` do worker é barrado pelo Claude Code por causa do `rm`** — `commands/sdd-worker.md:530`
  (`rm -f -- "$body"`) — rodado num `bash -c`, o bloco foi recusado pela checagem de remoção do Claude Code
  ("passes a shell -c script that runs rm"), e o corpo de JRC-Brasil/expiry_guardian#29 não saiu. Funcionou
  montar o corpo num arquivo sem remoção e mandar com `gh api -F body=@<arquivo>`. Direção: mandar o grill e o
  resto pela entrada padrão (`-F body=@-`), sem arquivo temporário — found by `Claude` (2026-12-08)
- [ ] **O ato `review` não diz como arquivar as saídas do subagente** — `commands/sdd-worker.md:673`
  (`the report`) — no L2 da M4 do `expiry_guardian`, as rodadas r5 a r10 ficaram em B em
  Documentation por saídas citadas como `out/` e não arquivadas, e pelos `*.log` que o `.gitignore` ignora.
  Fechou ao copiar a `out/` inteira para `evidencias/r<N>-out/` e conferir pelo índice do git, com `cmp`.
  Direção: o ato manda arquivar a pasta inteira e conferir pelo índice — found by `Claude` (2026-12-08)
- [ ] **O `postmerge` do worker não cita o `sdd close`** — `commands/sdd-worker.md:776` (`postmerge`) — o runner
  termina com "after the merge: sdd close", e o ato não o nomeia. No `expiry_guardian`, o EG-11 do L1 e o EG-12
  do L2 ficaram "Em andamento" no Jira até o dono pedir o `sdd close`, que os fechou. Direção: o `postmerge` diz
  quando rodar o `sdd close` e sob que autoridade, já que ele abre uma sessão paga — found by `Claude`
  (2026-12-08)

- [ ] **A campanha do próprio kit para os `sdd run` dos alvos a cada linha do journal** — `bin/sdd:5453`
  (`kit_guard_check`) — o worker da `20261117-zerar-as-issues` grava `journal.md` e `handoff-L5*.md` no
  checkout principal. A guarda compara também o conteúdo de caminhos já sujos. No `expiry_guardian` houve
  `KIT-TOUCHED` 1× na M6 e 3× na `20261210-calibracao-p6` (EXEC, QA e EXEC), com relançamentos manuais.
  O passo 5 de `commands/sdd-worker.md:111` já proíbe a escrita, mas o adiamento depende de o worker
  saber quais runs usam o checkout. Direção: coordenar a escrita com todos esses runs ou executar com
  uma cópia imutável do kit. A #311 já tratou fast-forward documental comprovado, via `eb562746`.
  — found by `Claude` (2026-12-10)

- [ ] **O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato** —
  `bin/sdd-worker:2014` (`changed after its disposition`) — uma disposição divergente e uma resposta fora de
  `Fixed in <sha> (finding <fingerprint>).` podem cair na mesma frase. Em j0ruge/dotp-remake#83, o thread tinha
  o mesmo fingerprint e nenhum comentário editado. A resposta anterior era prosa de 756 caracteres.
  Após registrar a resposta com a forma esperada, o `pr-ready` deu `ready`. Direção: identificar a prova que
  falhou, preservando a exigência de confirmar ambas — found by `Claude` (2026-12-15)
- [ ] **O `sdd close` não lista as resoluções quando a base mora noutro worktree** — `bin/sdd:14839`
  (`close_return_home`) — se a branch base já está no checkout principal, o `checkout` falha e a função
  retorna antes de `close_list_resolved`. No checkout principal desatualizado, `cmd_close` (`bin/sdd:14907`)
  chama `resolve_mission` antes de buscar a base. Depois de j0ruge/dotp-remake#83, a lista só saiu quando o
  operador atualizou o checkout principal. Direção: usar a referência remota verificada para a consulta
  de resoluções e da missão, preservando o checkout que já detém a base — found by `Claude` (2026-12-15)

- [ ] **Campanha `harness: claude` com `plan_model` do Codex não tem relay de planejamento assinável** —
  `bin/sdd-worker:218` (`requires harness: codex`) — o `codex_cost_consent` de `:1133` exige `allow_unknown_cost: true`
  no `codex-plan`, e a delegação fica ilegível com essa linha fora de `harness: codex`. No L7 da campanha
  `20261214-calibracao-ajustes` do `expiry_guardian` (`plan_model: gpt-6.3-astra`), o `codex-plan … --lot L7` deu rc 1,
  `no cost exception — …/delegation.md must sign allow_unknown_cost: true`. O plano saiu pelo `sdd-codex --hat
  sdd-planner` direto, sem a checagem por turno dos termos e do orçamento. Sem correção verificada. Direção: uma
  exceção assinada só para o planejamento Codex, com a checagem de orçamento em cada turno
  — found by `Claude` (2026-12-16)
- [ ] **O ato `plan` deixa o planner ler um `sdd-planner.md` defasado no worktree do alvo** —
  `commands/sdd-worker.md:195` (`git worktree add <mission-worktree>`) — o worktree sai da base do alvo, e as cópias
  de `.claude/agents/` só são conferidas no preflight do `run`. No L7 do `expiry_guardian`, o worktree cortado de
  `80b2b57` com o kit em `b9a681c0` tinha 5 agentes diferentes, o `sdd-planner.md` entre eles (`cmp`). Resolveu um
  `sdd install --force` num commit próprio (`c51cbeb`) antes do plano, e o preflight do `run` deu
  `8 kit agent(s) checked`.
  Direção: o ato `plan` conferir as cópias e trazê-las num commit antes do planner — found by `Claude` (2026-12-16)
- [ ] **O worker não tem como esperar o recibo do Codex, e cada sessão reescreve a espera** —
  `commands/sdd-worker.md:682` (`wait for its receipt`) — o ato `review` manda pedir o `@codex review` e esperar o
  recibo no head, com a parada `no-receipt` aos 60 minutos, mas nem o comando nem o `bin/sdd-worker` trazem o laço.
  No L8 do `expiry_guardian`, o handoff apontava o laço do #63 "no transcript desta sessão", perdido no `/clear`, e a
  espera foi reescrita à mão. O `codex-review-state:v1` é editado no lugar: no JRC-Brasil/expiry_guardian#64, o
  comentário `7805099495` nasceu às 11:55:03 e mudou às 12:01:46, então quem espera um comentário novo não vê o
  recibo, e quem casa pela hora repete a M13. Sem correção verificada. Direção: um verbo `sdd-worker codex-wait
  <mission-dir> <pr>` que relê o corpo e devolve `receipt <sha>` ou `no-receipt` — found by `Claude` (2026-12-17)

- [ ] **Um comando do Claude Code durante o `review-suite` apaga a prova, e o verbo não avisa** —
  `bin/sdd:15445` (`review_suite_produce`) — a foto do ambiente inclui o mtime de cada diretório do `PATH`, e o
  `~/.claude/rm-guard/<id>` do Claude Code muda a cada chamada de Bash. Com a suíte verde em 26 min, o verbo saiu
  com rc 0 e nenhum bloco. Medido: a foto muda entre duas chamadas com esse diretório e fica igual sem ele. O
  revisor sem o bloco repete a suíte inteira. Direção: comparar nome e conteúdo em vez do mtime do diretório, e
  dizer na stderr por que a prova não saiu RESOLVED by 85e840c1
  — found by `Claude` na limpeza da missão `20261220-l7d-execucao-coordenacao-retomada` (2026-12-21)
  RECURRED 1: sdd_agents/20261221-l8a-os-reincidentes (2026-12-22)
- [ ] **O ato `review` roda o `review-ci` antes da resposta dos bots, e a disposição dela refaz a suíte** —
  `commands/sdd-worker.md:699` (`review-ci <mission-dir> <pr>`) — a ordem escrita é push, `review-ci` e
  `review-findings --resolve`. No j0ruge/sdd_agents#628, o CodeRabbit respondeu ao `--resolve` retirando o achado, o
  `pr-ready` cobrou a disposição desse comentário, e o commit dela mudou o head: mais 34 min de suíte. As revisões
  do push também chegam depois dele. Sem correção verificada. Direção: esperar os bots, dispor, resolver, esperar a
  resposta e só então rodar o `review-ci` RESOLVED by 85e840c1
  — found by `Claude` na limpeza da missão `20261220-l7d-execucao-coordenacao-retomada` (2026-12-21)
- [ ] **O tempo máximo de um turno do Codex é fixo no código, e o config não o muda** —
  `bin/sdd-codex:41` (`MAX_TURN_SECONDS`) — o limite de 3600 s vale para toda fase, e o
  `SDD_CODEX_MAX_TURN_SECONDS` só o reduz. O diário da campanha `20261117-zerar-as-issues` registra cinco sessões
  mortas por ele (L5e, L7b e L7d), com os commits ainda no sandbox perdidos. Na L7d, um incremento que terminou
  levou 55 min. No L8a, o dono autorizou 7200 s, e foi preciso editar a cópia do kit. Direção: uma chave no
  `.sdd/config.sh`, com 3600 de default, validada no `load_config` e descrita no `config/schema.md` RESOLVED by d97fe224
  — found by `Claude`, a pedido do dono, na missão `20261221-l8a-os-reincidentes` (2026-12-22)
- [ ] **O lançamento do `/sdd-worker` só confere a missão selecionada depois do preflight inteiro** —
  `commands/sdd-worker.md:338` (`preflight_output`) — no L8a, o `sdd preflight` rodou 26 min até `preflight ok`, e
  só então o `next` recusou: `Run selection changed: approve L8a`. A causa era uma cópia da missão, ainda sem
  aprovação, deixada num worktree ligado para medir os Checks: o `next` exige toda cópia aprovada, de propósito.
  O `next`, o `run-grant` e o `codex-run` juntos levaram menos de 2 min. Direção: rodar os dois primeiros também
  antes do preflight, manter a conferência de depois, e avisar no ato `approve` que a cópia de medição conta
  — found by `Claude` no lançamento da missão `20261221-l8a-os-reincidentes` (2026-12-22)

- [ ] **O recibo do plano recusa um checkpoint que só ganhou uma linha em branco antes do `F<n>`** —
  `bin/sdd-plan-readback.py:48` (`normalized_checkpoint`) — ele descarta a linha `F` ou `R` e conserva a linha em
  branco em volta. No L8a a QA pôs o F1 sob outro título, depois de uma linha em branco, e o `sdd run` parou no PLAN
  com rc 2. Direção: ignorar as linhas em branco que separam os incrementos acrescentados. RESOLVED by d97fe224
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **O reaproveitamento da suíte na REVIEW nunca funcionou com o Codex** — `bin/sdd:15445`
  (`review_suite_produce`) — em 38 suítes de gate de L7b a L8a, nenhuma prova foi gravada, e a REVIEW do L8a repetiu
  a suíte cinco vezes. A gravação exige o `HOME` temporário vazio, e o `check-preflight.sh` deixa `.npm` lá; a
  conferência abre o sandbox do Codex dentro do sandbox da sessão, e falha. Direção: lote L9a, usar o aviso simples
  do #645 e apagar o mecanismo. RESOLVED by 85e840c1
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **Duas tabelas completas em itens seguidos de lista fazem o leitor da DOCS recusar à toa** —
  `bin/sdd:2563` (`docs_checklist_rows`) — a segunda tabela é lida como continuação da primeira, e o cabeçalho
  dela vira um status inválido. Nada pendente escapa. Aceito pelo dono em 2026-12-24 como limite do L8a. Direção:
  o marcador de lista encerra a tabela anterior.
  Fonte: `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md`
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **A QA é reaberta pelo registro que ela mesma, a REVIEW ou a DOCS escreve** —
  `bin/sdd:3522` (`qa_review_ahead_of`) — ele compara a árvore toda fora da pasta da missão. No L8a, um achado no
  `TODO.md` e os textos da DOCS pediram outra QA, com cerca de 28 min na última. Direção: lote L9a, comparar só o
  que a QA testa, sem abrir brecha para código novo. RESOLVED by 4eff86fd
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **O `pr-ready` localiza mal a proposta na primeira linha e sob título sublinhado** — `bin/sdd-worker:2510`
  (`destination_issue`) — não há forma para um trecho que muda a primeira linha, e a recusa é a mais. O leitor de
  títulos não vê os sublinhados (`---`), e a forma `section "…", append` pode aceitar um trecho que está em outra
  seção. Nenhum documento do repo fora dos handoffs usa esse título. Direção: aceitar "início do arquivo" como
  lugar e retirar a forma antiga.
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **A receita de fechamento do planner aceita o item reaberto e depois apagado sem registro** —
  `agents/sdd-planner.md:322` (`may_be_absent`) — com o item ausente, ela confia no recibo antigo e não olha se o
  título voltou depois dele. Direção: procurar o título nos commits depois do recibo e recusar se reapareceu.
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **O `pr-ready` aceita uma rodada delta sem a prova da leitura das junções** —
  `docs/adr/0037-review-scope-and-merge-evidence.md:32` (`junctions`) — a ADR manda registrar o resultado de cada
  merge da base, e nada confere que o registro existe. Direção: exigir na rodada o SHA de cada junção elegível.
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

- [ ] **O `review-findings --resolve` responde "Fixed in" a um achado que só foi adiado** — `bin/sdd-worker:2040`
  (`Fixed in`) — a resposta é fixa. No j0ruge/sdd_agents#646, três achados adiados foram respondidos como
  consertados, e um comentário à mão teve de corrigir. Direção: a disposição diz se consertou ou adiou, e a
  resposta repete isso.
  — found by `Claude` na missão `20261221-l8a-os-reincidentes` (2026-12-24)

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
- **Quatro registros da L8a ficariam sem a saída original da medição (F3, R5 e R6, F1 e r1)** — decidido: handoff e rodada de missão encerrada não se reescrevem, o mesmo caso da #533 e da #566 — `docs/handoffs/20261221-l8a-os-reincidentes/40-review-r8.md` (2026-12-24)
