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

- [ ] **O carimbo é tudo ou nada: uma linha de prosa em `agents/` refaz o catálogo inteiro** — `bin/sdd:2843`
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

- [ ] **A confirmação do worker pode falhar com o pipe fechado** —
  `tests/check-worker.sh:4189` (`worker decisions bind grants and current git identities`)
  Em `approval stable`, o `printf` acusou `Broken pipe` e a suíte retornou 1. I2 e I3 passaram no mesmo HEAD.
  Direção: isolar o fechamento do pipe e medir novamente a sonda de confirmação.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r18.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **O marcador do catálogo impede a prova de suíte da fixture do worker** —
  `tests/check-worker.sh:2068` (`FIXTURE_REVIEW_SUITE_RC=7`) — com `SDD_MUTANT=1`, a suíte retorna rc 0 e
  o worker deixa de emitir a prova exigida nessa fixture. Direção: isolar o marcador no cenário de REVIEW.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261130-sdd-delta-checks` (2026-12-07)

- [ ] **O fixture de READ_EXTRA deixa o npm real alterar o veredito do preflight** —
  `tests/check-preflight.sh:1948` (`out_rx_none`) — em cópia sob os tetos do catálogo, a primeira
  chamada com HOME vazio falhou sem evidência de package.json e a segunda avisou da ausência do manifesto.
  A diferença derrubou o controle de mutação sem relação com READ_EXTRA. Direção: usar um comando de teste estável.
  Fonte: `docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261126-l5c-o-runner-as-notas-e-o-turno` (2026-11-30)

- [ ] **O autocontrole dos templates altera a origem quando o diretório é um link simbólico** —
  `tests/check-templates.sh:282` (`T_KEEP`) — a cópia preserva o link e o probe acrescenta prosa no original.
  Direção: copiar um diretório real para o fixture e medir que a fonte permanece intacta.
  Fonte: `docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261126-l5c-o-runner-as-notas-e-o-turno` (2026-11-30)

- [ ] **O teste do retry de REVIEW perde a segunda sessão** —
  `tests/check-autonomy.sh:5862` (`hat-count`) — no TEST_CMD de base, o caso registrou uma sessão em vez de duas.
  Direção: exibir o motivo do primeiro bloqueio e validar que o fixture chega ao retry antes de medir o chapéu.
  Fonte: `docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261126-l5c-o-runner-as-notas-e-o-turno` (2026-11-30)

- [ ] **O LOW de comportamento que a rodada do worker manda ao chore volta como achado do Codex** —
  `commands/sdd-worker.md:673` (`Fix what the round finds`) — sob a régua A (decisão do dono, 2026-11-18) o
  LOW vai ao chore, mas o item `codex` do `pr-ready` pede recibo sem achado aberto. Duas vezes o Codex deu P2
  a um LOW deixado ao chore e a rodada voltou ao PR: no PR #457 (`af6d490`, um dos LOW da r4) e no PR #458
  (`f2559cb`, o LOW 3 da r3, consertado em `3000409`; 38 min do recibo ao merge). Os três LOW só de
  comentário da r5 do PR #460 ele não levantou. Direção (decisão do dono, toca a régua A): o `review` conserta
  na leva o LOW que nomeia entrada e saída errada; só o de prosa ou registro vai ao chore, como no `sdd-reviewer`.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)

- [ ] **O `pr-ready` conta como fechado o thread que o próprio bot resolveu, sem resposta do worker** —
  `bin/sdd-worker:1790` (`reviewThreads`) — o item `threads` lê só o `isResolved`. No PR #458, 14 dos 16
  threads foram resolvidos pelo `coderabbitai[bot]`, 12 sem resposta do worker, com o bot sem cota (`Review
  limit reached` sobre `4ef8e23..f2559cb`), e o verbo deu `ready`. Os 12 eram consertos reais, mas o thread
  que o bot fecha porque a linha mudou passa calado. Vizinho de "Nenhum ato do worker resolve os threads".
  Direção: ler `resolvedBy` e os autores, e contar como aberto, pelo id, o thread resolvido por outra conta
  sem resposta da conta do PR.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)

- [ ] **A parada `conflict` do worker leva ao dono a linha de estado que os dois lados reescreveram** —
  `commands/sdd-worker.md:888` (`conflict`) — só o conflito no `TODO.md` e na catraca fica com o worker. No L4
  (`20261121-l4-preflight-health-e-sensores`) o publisher parou (`b03993b`) num conflito com a `main` do PR #460 na
  linha F6 da gaveta, que todo lote reescreve: cada lado com a sua frase, e a união resolveu (`67d69db`), mas a
  campanha esperou o dono das 04:25 às 07:49. Direção (decisão do dono): a parada lista, com o `TODO.md` e a
  catraca, os arquivos de estado que o worker resolve pela união (hoje a gaveta), nomeada no merge e no diário.
  — registrado a pedido do dono na parada `conflict` do L4, campanha `20261117-zerar-as-issues` (2026-11-22)

- [ ] **O `/sdd-worker` chamado com argumento entrega o trecho do `sdd run` com o `$1` trocado** —
  `commands/sdd-worker.md:379` (`bash -c`) — o carregador do Claude Code troca `$0`, `$1` e `$2` (base zero; o `$3`
  não foi medido) pelas palavras do argumento, também dentro de aspas, e deixa `${1}`, `${4:-}`, `$@`, `$?` e `$!`.
  Medido em 2.1.327 (`/subst-probe alfa beta gama`: `"$1"` → `"beta"`) e em 2026-12-03 (com "A run do L1 …"):
  `sdd run "run"`, o `local pr="L1"` das cinco funções do `pr` ao `postmerge` e o `$0` do `awk` da causa do rc 3
  (`line = A`), que nunca casa e dá sempre `indeterminate`. Direção: nenhum `$<dígito>` em `commands/` (variável
  ou `${1}`; no `awk`, `$(0)`, a medir) e um sensor que o recuse.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-22)
  RECURRED 2: dotp-remake/20261203-som-do-dotp-2014 (2026-12-03); dotp-remake/20261206-a-vitrine-e-o-revelar (2026-12-15)

- [ ] **Um Check por presença de um ID solto fica verde por outra mudança, e o `--red` não vê o termo cego** —
  `agents/sdd-planner.md:223` (`artifact and exact record`) — a regra não avisa que um ID curto (`D13`) pode
  nascer de outro PR entre o plano e o EXEC: num alvo, o `a=$(grep -c 'D13' …)` de um `test "$a" -ge 1 -a …`
  ficou sempre verdadeiro quando outro PR deu à D13 outro assunto, e o `--check` disse `none blind`, porque o
  Check inteiro seguia vermelho (faltava o registro): o `--red` prova "not green", não "red for the right reason".
  Direção: a presença do que só o incremento escreve (ID e texto, `^. D18 . .*texto`); mais caro, o `--red`
  avaliar cada termo de um `test … -a …`. Fonte: o `checkpoint.md` do alvo `expiry_guardian`, antes da aprovação
  RESOLVED by 6a1ffbea — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-25)

- [ ] **Ninguém remede as âncoras `arquivo:linha` do `01-plano.md` entre o plano e o `sdd run`** —
  `agents/sdd-planner.md:128` (`Declare the local line evidence`) — o planner exige o comando da âncora, mas só o
  `TODO_FILE` tem quem a remeça (`tests/check-todo.sh --anchors`), e a guarda de plano velho fica com cada plano:
  num alvo, ela conferia `git diff --stat <sha>..HEAD -- src supabase package.json` e daria vazio, mas as linhas
  97 e 252 do roadmap que um incremento edita por número tinham ido para 99 e 277 com outro PR (medido com
  `grep -n -F -x` da linha antiga). Direção: a guarda cobre todo caminho que o plano cita como `path:N`, ou um
  `--anchors` para o `01-plano.md` que compara o texto da linha no commit do plano com o HEAD. Fonte: o plano
  RESOLVED by b45de811 — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-25)

### Contrato e configuração

- [ ] **A leitura de R3 aceita linhas de blocos HTML** —
  `tests/check-checkpoint.sh:1293` (`markdown_atx(text)`) — Na r9, o leitor emitiu R3 dentro de `<pre>`.
  R20 retirou esse leitor da sonda de saúde. Direção: conferir o encerramento da tabela no replay atual.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r9.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-08)

- [ ] **A busca da rodada falha com colchetes no caminho do checkout** —
  `bin/sdd:1190` (`latest_matching`) — o runner não localizou uma rodada presente no checkout do fixture.
  Direção: separar o diretório literal do padrão de arquivo e medir a descoberta com caminhos especiais.
  Fonte: `docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261126-l5c-o-runner-as-notas-e-o-turno` (2026-11-30)
  RECURRED 1: sdd_agents/20261130-sdd-delta-checks (2026-12-06)

- [ ] **O worker não ignora disposições em cercas recuadas** — `bin/sdd-worker:1860` (`review_dispositions`) —
  No mawk, o leitor deixa espaços antes do delimitador recuado. Pode tratar exemplo como evidência de revisão.
  Direção: medir o recuo de até três espaços e testar a recusa de uma disposição dentro de uma cerca recuada.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` — descoberto por `sdd-executor`
  na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)

- [ ] **A prova do adaptador Codex requer `tomllib`** —
  `tests/check-codex-adapter.py:9` (`tomllib`) — sem esse módulo, a suíte falha antes de executar as asserções.
  O README declara Python 3.9+, e a biblioteca padrão passou a incluir `tomllib` no Python 3.11.
  Direção: alinhar o requisito da suíte ou executar o sensor na versão mínima documentada.
  Fonte: `docs/handoffs/20261127-sdd-worker-headless/20-handoff-exec.md`
  — descoberto por `sdd-executor` na missão `20261127-sdd-worker-headless` (2026-12-03)

- [ ] **O EXEC Codex não consegue repetir o TEST_CMD que usa loopback** — `bin/sdd:6617` (`[ "$hat" = sdd-qa ]`)
  Na S11 do `ui24_agent`, o preflight com `CODEX_TEST_LOOPBACK=on` (kit local `cf1f794b`) passou 18.810 testes.
  No EXEC, o mesmo `uv run pytest -q` passou 18.806 e falhou nos quatro testes de sockets locais.
  Direção: oferecer ao EXEC um modo de repetir apenas o `TEST_CMD` pelo sandbox já usado pelos gates.
  Aceite: reproduzir a suíte no EXEC e no preflight com a opção ligada e medir o comportamento com ela desligada.
  — registrado a pedido do dono durante a S11 do `ui24_agent` (2026-12-12)

### Saída humana e cosmética

- [ ] **O fim da sessão de QA deixa o gate em execução sem aviso** —
  `bin/sdd:2205` (`gate-qa-test`) — na L7c, `sdd run --max-phases 1` exibiu `session ended` e
  manteve a posse do checkout enquanto `gate-qa-test` rodou por 25 min. A posse foi liberada ao sair com rc 0.
  Anunciar o início do gate e mostrar que o runner ainda detém o checkout até a conclusão da rodada.
  — descoberto pela sessão orquestradora na missão `20261217-l7c-contrato-do-planner` (2026-12-17)

### Comentário e registro

- [ ] **A contagem da varredura de credenciais da r15 carece do resultado bruto** —
  `docs/handoffs/20261130-sdd-delta-checks/40-review-r15.md:64` (`Regex e Gitleaks`)
  O relatório informa os zeros, mas a saída da medição não está vinculada.
  Direção: vincular a saída da varredura original quando estiver disponível.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r16.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **O handoff de R8 da L5b não vincula a saída das sabotagens aos resultados** —
  `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md:88`
  (`sabotagens do leitor`) — a contagem resume o resultado, mas não aponta a saída de cada mutante e controle.
  Direção: guardar os resultados por caso e vincular o comando, seu SHA, rc e saída ao resumo do handoff.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/40-review-r6.md`
  — descoberto por `sdd-reviewer` na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-27)
  RECURRED 1: sdd_agents/20261130-sdd-delta-checks (2026-12-07)

- [ ] **O manual do pipeline acumula o guia completo do worker** — `docs/pipeline.md:2123` (`The worker`) —
  A seção do worker tem 507 linhas. Consultar só os verbos ou a prontidão de merge exige navegar pelo manual inteiro.
  Direção: extrair a seção para um guia do worker, manter um link no índice e verificar os links para os headings.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/45-docs.md`
  — descoberto por `sdd-docs` na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)
  RECURRED 3: sdd_agents/20261126-l5c-o-runner-as-notas-e-o-turno (2026-11-30); sdd_agents/20261127-sdd-worker-headless (2026-12-04); sdd_agents/20261130-sdd-delta-checks (2026-12-09)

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

- [ ] **Um `sdd run` retomado sobre um handoff que já diz `status: blocked` compra uma sessão antes de parar** —
  `bin/sdd:11140` (`handoff_blocked_escalation`) — as duas portas do laço do `cmd_run` ficam depois do `run_phase`
  (desenho de `20260826-o-laco-da-qa`, mantido pelo I2 do L3), então o `50-pr.md` ou a rodada de REVIEW que já
  declaram `blocked` pagam uma sessão do chapéu (na REVIEW, opus) antes do rc 3 quando o humano relança sem ter agido;
  o `sdd retry` também. O marcador poupa a 2ª sessão, nunca a 1ª, e o comentário dele não diz isso. Direção a decidir:
  porta antes da sessão para o marcador que a derivação armou, ou o limite declarado no comentário.
  — descoberto pelo CodeRabbit em j0ruge/sdd_agents#458 ("Unverified", conferido na r3 da REVIEW do worker) na
  missão `20261121-l3-gates-do-fim-da-linha` (2026-11-21)

### Sem seção — chegaram depois da última classificação

> ⚠️ Esta seção **chamava-se "Adiados por YAGNI"** e não guarda mais nenhum adiamento: os três que
> havia (espelho global de vereditos, multi-missão por `git worktree`, `sdd digest`) viraram Y1–Y3
> da tabela **Decisões adiadas por YAGNI** do [`CONTEXT.md`](CONTEXT.md), onde cada um nomeia o
> evento que o reabre — pela régua D15, ausência de consumidor é decisão adiada, não achado. Os
> itens abaixo são achados de verdade que foram apendados ao fim do arquivo e nunca classificados;
> quem mexer num deles o move para a seção a que ele pertence.

- [ ] **O `failure-modes.md` só conhece o `blocked` da suíte vermelha, e não o da parada que o plano manda** —
  `docs/failure-modes.md:161` (`found the suite red`) — a seção diz que a linha para "sem abrir sessão", porque a
  suíte de um incremento anterior ficou vermelha. Na 7b1 do `dotp-remake` o executor parou o I3 depois de uma
  sessão, num portão fora da faixa, e a decisão era do dono (o I8 parou do mesmo jeito); na 7c, o I9 parou no
  "Quando parar" do plano. O conserto verificado: a decisão no `01-plano.md` aprovado, o incremento em `pending`,
  um commit (`34738a8`, `b9fb061`) e o `sdd run`. Direção: a seção ganha essa causa, o sintoma e esse conserto.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-17)
  RECURRED 1: dotp-remake/20261118-plano-7-c-o-hud-e-a-pilha (2026-11-20)

- [ ] **O `--budget-override` não aparece no `sdd run --help`, e quem o ensina é o `BLOCKED` do teto** —
  `bin/sdd:14310` (`--max-phases <N>`) — as opções do `run` na ajuda são `--dry-run`, `--phase` e `--max-phases`;
  a opção é lida no `cmd_run` (`:9647`) e no `cmd_retry` (`:10367`), e só o motivo do teto a nomeia (`:6118`),
  depois de a linha parar. Na 7b1 e na 7b2 do `dotp-remake` o teto de US$ 150 parou a run antes do PR, e o relance
  saiu dessa mensagem e do `docs/pipeline.md:1222`. Medido na `origin/main` `336640e`. Direção: a ajuda do `run`
  e a do `retry` listam `--budget-override`, com a nota de intervenção que ele escreve.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **O leitor D22 do aceite tira da conta, calado, o `- answer:` que leva nota depois do parêntese** —
  `commands/sdd-plan.md:406` (`N (recommended) of M`) — o `awk` casa só a linha inteira (`\)$`), e a linha
  `- answer: (recommended) — nota` some do `N` e do `M`. Na 7b2 do `dotp-remake`, 8 das 10 respostas tinham nota
  na mesma linha e a conta deu `2 (recommended) of 2`; com as notas numa linha `Revisão:` embaixo, `10 of 10`. A
  regra anterior do planner (`agents/sdd-planner.md:66`) proibia nota dentro do parêntese, não depois. Direção: o leitor
  conta toda linha `- answer:` da seção e nomeia a que não tem a forma inteira; o planner proíbe texto depois.
  RESOLVED by 8bc8e42d
  — descoberto pelo relay na missão `20261117-plano-7-b2-o-selo-e-o-combate` do `dotp-remake` (2026-11-18)

- [ ] **O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo** —
  `bin/sdd:2563` (`cell == "n/a"`) — o gate rejeita texto adicional na célula de status, e nada diz como marcar o `⛔`
  já aplicado. Na 7b1 do `dotp-remake` o relay aplicou o texto (`756d51b`) e escreveu `⛔ → aplicado em 756d51b`;
  a run, ainda viva depois do PR, leu a célula como pendente, abriu uma DOCS de US$ 1,23 e a trocou por `✅` com o
  hash (`9c373d2`). Direção: a linha `- [ ] ⛔` do corpo do PR (`agents/sdd-publisher.md:79`) e o
  `docs/pipeline.md:521` dizem que o `⛔` aplicado vira `✅` com o hash do commit.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **A run segue viva depois de abrir o PR e rederiva tudo, e quem mexe no worktree antes do `rc` colide** —
  `bin/sdd:11539` (`derive_phase`) — o PR é a última fase, mas o laço volta à derivação, que roda o `TEST_CMD` nos
  gates e reabre a fase cujo artefato mudou. Na 7b1 do `dotp-remake` o PR abriu às 06:04, o relay commitou às
  06:06, a DOCS rodou de novo e o `rc=0` saiu às 06:21; na 7b2, 5,5 min de derivação depois do PR. O `ok gate PR`
  não avisa que a run continua. Direção: depois do `gate_PR`, uma linha diz que a run ainda deriva e manda esperar
  o `rc`, e o `docs/failure-modes.md` ensina o mesmo; ou a run sai no `gate_PR` sem rederivar.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **O teto da missão não soma a sessão que o ambiente matou junto com o runner** —
  `bin/sdd:7389` (`mission_cost_usd`) — a soma lê o `cost_usd=` das linhas do journal, e a linha da sessão só é
  escrita quando ela volta (`:5698`): morta junto com a run, não há linha, e sem `result` o custo vira `?`, que
  conta zero (`:5642`). Na 7b2 do `dotp-remake` a `5c6a936f` morreu no corte de luz, e 90,21 + 64,82 deram os
  155,03 do teto; na 7c a `159ca22a` (115 mensagens, 32,7 M de cache-read; a `5e44e390` leu 31,2 M e custou
  US$ 12,40) não tem linha. Direção: o `config/schema.md:294` declara o furo, e o `LEFTOVER` avisa o gasto órfão.
  — descoberto pelo relay da missão `20261117-plano-7-b2-o-selo-e-o-combate` do `dotp-remake` (2026-11-19)
  RECURRED 1: dotp-remake/20261118-plano-7-c-o-hud-e-a-pilha (2026-11-20)

- [ ] **O `failure-modes.md` solta a run com `setsid nohup`, e assim ela segue filha da tarefa que o host mata** —
  `docs/failure-modes.md:881` (`setsid nohup`) — sem `-f`, o `setsid` de um shell sem job control fica no mesmo
  PID, filho do shell (medido: com `-w` o `PPID` é o shell; com `-f`, um pai fora dele). Na 7c do `dotp-remake`, o
  `setsid -w nohup sdd run …` numa tarefa de fundo do Claude Code morreu no corte de memória com a sessão ociosa:
  `run-2.log` sem `rc=`, a `159ca22a` (I6) aberta, 47 entradas sujas. `git stash -u` e o relance por `setsid -f`
  passaram pelo corte das 02:05; na 7b2, depois do corte de luz, tree limpo e relance bastaram. Direção: a seção
  dá o `setsid -f` e diz o que fazer com o incremento pela metade (o boot o nomeia, ou `git stash -u`).
  — descoberto pelo relay da missão `20261118-plano-7-c-o-hud-e-a-pilha` do `dotp-remake` (2026-11-20)

- [ ] **Sem pasta de missão, o passo 1 do `/sdd-plan` lê corrida de qualquer repo como dona do checkout** —
  `commands/sdd-plan.md:28` (`sdd checkout-owner`) — o `pgrep` casa todo `sdd run` da máquina, e a saída
  "outro comando segura o checkout" fala de "a live `sdd run` of this repository": um alvo alheio rodando manda o
  relay cortar um worktree que não precisava. Falha para o lado seguro, mas custa uma pergunta e um worktree.
  Direção: casar o pid com este repo (o `cwd` em `/proc/<pid>/cwd`), ou mostrar a linha ao humano e deixá-lo decidir.
  Fonte: `docs/handoffs/20261120-l2-o-sdd-plan-e-o-planner/40-review-r1.md`
  RESOLVED by 870c3909
  — descoberto por `sdd-reviewer` na r1 da missão `20261120-l2-o-sdd-plan-e-o-planner` (2026-11-20)

- [ ] **O `sdd approve` com o `branch:` no placeholder commita onde a TICKET não corta** — `bin/sdd:7827`
  (`warn_if_on_base_branch`) — com `JIRA_ENABLED=true` e o `branch:` vazio ou `<...>`, o approve commita a pasta e
  o `adr:` no branch atual e só avisa quando ele é o `DEFAULT_BRANCH`. A skill `ticket` faz `checkout` e `pull` da
  base e corta dali: fora dela o plano não chega ao branch da missão, e o `checkout` tira a pasta da árvore da
  TICKET (reproduzido num repo de rascunho na r5). O aviso cala no único caso que perde o plano. Direção: com o
  placeholder, avisar fora da base e calar nela, um caso de cada lado no bloco 3c do `check-gates.sh`. Vizinho
  do item do `sdd run` que diz commitar na base: a mesma função, e o `cmd_run` cala nela.
  — descoberto pela r5 da REVIEW do worker na missão `20261120-l2-o-sdd-plan-e-o-planner` (2026-11-21)

- [ ] **O `/sdd-plan` manda dizer ao humano o id do planner, e o harness proíbe citá-lo na resposta** —
  `commands/sdd-plan.md:198` (`planner agent`) — o resultado do `Agent` no Claude Code manda não citar o id
  numa resposta ao usuário. O relay do L5 (2026-11-21 18:11) seguiu o harness e gravou o id num arquivo do
  scratchpad, que o handoff dele aponta; a retomada pelo id noutra sessão já está medida (3.2c do
  `dotp-remake`). Quem segue o comando expõe o id, e quem segue o harness perde o grill se a sessão cai sem
  handoff. Direção: o relay grava o id em disco (o handoff dele, ou a linha do diário da campanha) e diz ao
  humano onde está, nunca o id na resposta. RESOLVED by dca905be
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)
  RECURRED 2: curso-ddd/relay-do-sdd-plan (2026-11-23); expiry_guardian/20261124 (2026-11-24)

- [ ] **Num projeto novo, o `/sdd-plan` para na árvore suja que o próprio `sdd install` deixou** —
  `commands/sdd-plan.md:43` (`A dirty tree with no command`) — a receita do `docs/plan-only.md` e o
  "Next: $ /sdd-plan" do `sdd-link-agents` levam direto ao passo 1, e o `git status --porcelain` logo depois
  da instalação já mostra `?? .gitignore`, `?? .sdd/` e `?? TODO.md`. A saída da árvore suja manda parar e
  perguntar a base, por caminhos que o kit acabou de criar. Direção: a receita commita a instalação antes do
  `/sdd-plan`, ou o passo 1 reconhece esses três caminhos e diz isso ao humano numa linha.
  RESOLVED by f08326a2
  — descoberto pelo relay do `/sdd-plan` no primeiro plano do repositório `curso-ddd` (2026-11-23)

- [ ] **O reteste do QA que só roda o sensor dá pass ao que a correção quebrou ao lado** — `config/schema.md:124`
  (`QA_DOCS_PATH`) — o `docs/qa` não diz como retestar. Num guia de estudo em HTML (2026-11-22), três retestes
  acharam bugs novos ao lado das correções: o anel de foco que o escuro forçado do Chrome levou a 2,03:1, a dica
  "arraste" que o mouse não faz, o magenta trocado no gráfico e esquecido no rótulo. Um reteste de conteúdo deu
  pass a um bug cuja frase ("a norma não fixa") saiu de duas lições e ficou numa terceira página, com todos os
  sensores verdes. Direção: o reteste refaz a reprodução pela persona, procura o efeito colateral perto da
  correção e varre o artefato inteiro pelo padrão corrigido, antes de dar `verified`.
  — descoberto no QA do guia de estudo do `PROJETO_FINAL`, com o método do kit aplicado à mão (2026-11-22)

- [ ] **O agente que corrige grava a seção Fix só no fim, e morto no meio deixa código mudado e bug vazio** —
  `config/schema.md:124` (`QA_DOCS_PATH`) — no mesmo QA, a máquina reiniciou com o agente de correção no meio:
  `quiz.js`, `estudo.css`, `diagramas.js` e sete sensores já estavam mudados, e os sete bugs dele seguiam com a
  seção Fix vazia e `Status: open`. O orquestrador teve de refazer, por cópia sabotada, a prova de que cada sensor
  falha com o bug presente. Direção: quem corrige preenche Fix (causa, correção, sensor antes e depois) e muda o
  status bug a bug, logo que cada um fecha, e não num lote no fim.
  — descoberto no QA do guia de estudo do `PROJETO_FINAL` (2026-11-22)

- [ ] **O planner marca o critério c com ✅ pela própria releitura e o deixa para um aceite que não o refaz** —
  `agents/sdd-planner.md:272` (`Self-containment test`) — o planner que leu a conversa inteira não é sessão nova.
  A evidência de c dizia "o aceite do `/sdd-plan` o refaz", e o aceite (`commands/sdd-plan.md:259`) só mede,
  renderiza e pergunta. Um teste independente (sessão nova, só leitura) achou 5 pontos de adivinhar e 2
  contradições, um deles uma variável sem padrão que gravava o commit do repo errado com rc 0. Direção: o hat
  recusa ✅ em c sem sessão independente, ou o aceite a despacha antes da pergunta YES/NO.
  RESOLVED by f2988fa4
  — descoberto pelo relay da missão `20261123-curso-ddd-l1-base-e-aulas-1-4` do `curso-ddd` (2026-11-23)

- [ ] **Um fato de outro repositório no "Contexto verificado" é medido pelo topo do ramo, que anda sozinho** —
  `agents/sdd-planner.md:122` (`For a fact in another repository`) — `git -C <loja> log --oneline -1 main` → `fd39d62`
  provava um merge no `main` de outro repo. Durante o aceite, outro commit lá mudou a saída com o fato intacto, e
  a regra do commit do relay (`commands/sdd-plan.md:163`) só cobre o repo alvo. Corrigido no plano por
  `merge-base --is-ancestor fd39d62 main; echo $?` → `0`. Direção: fato de outro repo se mede pelo próprio fato
  (ancestral, `grep` no arquivo), nunca pelo topo de um ramo.
  RESOLVED by 2ac1bc3d
  — descoberto pelo relay da missão `20261123-curso-ddd-l1-base-e-aulas-1-4` do `curso-ddd` (2026-11-23)

- [ ] **No alvo, o checkout da campanha é o da missão, e uma linha do journal durante o run para a fase** —
  `commands/sdd-worker.md:103` (`journal.md`) — o passo 5 só proíbe o journal no checkout do kit, e a seção do
  worktree (linha 122) supõe a missão fora do checkout da campanha. No `curso-ddd` os dois são o mesmo, no ramo da
  missão. Medido numa fixture com o `hat_guard_check` (`bin/sdd:5156`): uma linha nova num journal limpo durante a
  REVIEW dá `touched 1 path(s) outside its writes`, o `hat-crossed`; com o journal já sujo antes da fase, nada; na
  EXEC, nada. O `dirty-tree` só para a EXEC com a suíte vermelha. Direção: o passo 5 vale também para esse checkout.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **O `!` do Claude Code fecha o stdin, e o `sdd-worker delegate` do dono sai 66 sem assinar** —
  `commands/sdd-worker.md:45` (`sdd-worker delegate`) — o texto manda o dono assinar "in a terminal of his own" e
  não fala do `!`. Pelo `! sdd-worker delegate <campanha>`, o `read` do `cmd_delegate` (`bin/sdd-worker:304`) achou
  o stdin fechado: `not signed — no answer reached the prompt`, rc 66. O `! printf 'y\n' | sdd-worker delegate`
  assinou. Os limites declarados da ADR 0022 (linha 168) dizem só que a assinatura prova uma resposta no stdin.
  Direção: o passo 2 diz que o `!` fecha o stdin e qual forma serve, e a frase do rc 66 nomeia o `!`.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **O aviso "kit behind origin/main" conta commits e não separa um atraso só de `TODO.md`** —
  `bin/sdd:7081` (`rev-list --count`) — o `kit_stale_check` conta `HEAD..origin/<def>` e diz "every phase runs
  the older runner, hats and templates". Medido no checkout do kit em 2026-11-23: 6 commits atrás, e o diff deles
  só toca `TODO.md` e `tests/health-baseline.txt` (0 caminhos de `bin agents templates config`). O
  `KIT_BEHAVIOR_PATHS` (`bin/sdd:4584`) já separa o que uma fase executa. Direção: o aviso conta só os commits
  que tocam `KIT_BEHAVIOR_PATHS`, e um atraso só de achados vira linha `dim`, não `warn`.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **O `ahead plan` não lê a intenção do dono de planejar o lote só depois do merge do anterior** —
  `bin/sdd-worker:1378` (`ahead plan`) — o `next` dá `ahead plan <lote seguinte>` sempre que o lote atual está em
  `run` ou `review` e o seguinte não tem missão. No `curso-ddd` respondeu `ahead plan L2`, e o `campaign.md` diz só
  na prosa "A missão do L2 se planeja depois do merge do L1". Nenhuma chave do frontmatter nem coluna da tabela
  (`templates/campaign.md:30`) diz isso, e o `lots_table` lê só `Lot` e `Ceiling`. Direção: uma coluna ou valor
  que o `next` lê e que cala o `ahead` daquele lote.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **No `ListAgents` do worker, a fase do próprio `sdd run` parece outra sessão interativa do checkout** —
  `commands/sdd-worker.md:66` (`names who holds a checkout`) — o worker leu `curso-ddd-bf` e `curso-ddd-dc` como
  outro worker. Medido: o run tem um só filho `claude -p` por vez, e o `~/.claude/sessions/<pid>.json` dele diz
  `kind interactive`, nome `curso-ddd-<2 hex>` novo a cada fase e o `sessionId` da fase no log (PID 3041580,
  `20cac683…`). Em 2026-11-24, `curso-ddd-1c` era a fase `DOCS` (`7cb194af…`), e o dono perguntou se ela parara.
  Direção: o worker reconhece a fase pelo PID do run e pelo log, e o passo 4 diz isso; ou o runner passa
  `--name sdd-<missão>-<fase>` (`claude --help`: `-n, --name`) no `claude -p` (`bin/sdd:5974`), ainda não medido.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **O ato `pr` do worker não diz que o `gh pr edit` falha, e o aviso mora só no chapéu do publisher** —
  `commands/sdd-worker.md:516` (`grill answers`) — o ato manda pôr no corpo do PR as respostas do grill e os bots
  que não revisaram, sem dizer como. O `agents/sdd-publisher.md:100` manda o `gh api -X PATCH`, com o corpo num
  arquivo, e proíbe o `gh pr edit`, que falha no gh 2.45; o worker não lê esse chapéu. Medido no PR
  j0ruge/curso-ddd#1, gh 2.45.0: o `gh pr edit 1 --body-file …` saiu rc 1 com `GraphQL: Projects (classic) is being
  deprecated …`, e o corpo ficou como estava; o `gh api -X PATCH` saiu rc 0, com as duas seções no corpo.
  Direção: o ato `pr` cita a mesma chamada REST.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-24)

- [ ] **Sob merge delegado, o run diz que só falta o merge com a REVIEW em B, e o `pr-ready` recusa** —
  `bin/sdd:11586` (`pipeline complete`) — a spec do merge delegado (§1 e M5) diz que o piso B do
  `REVIEW_PROSE_CRITERIA` não basta ao dono e que a régua é do alvo, mas nada a configura: o `curso-ddd` ficou
  com o `REVIEW_PROSE_MIN_GRADE="B"` do starter. A r3 deu Documentation B, o `gate_REVIEW` passou, e o run disse
  `only the merge is left`; o dono pediu o merge, o `pr-ready` deu `not-ready review: … every row must read A`
  (rc 1), e o ato `review` fez a r4 com o PR aberto, como na 5a do M5. Direção: o `allows run` avisa no nível
  `merge` com o piso abaixo de A no worktree da missão, e o fim do run nomeia o próximo ato do worker.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-24)

- [ ] **Os logs de sessão só existem no checkout da corrida, e o `sdd census` de outro checkout responde vazio** —
  `bin/sdd:1162` (`log_dir`) — a missão rodada num worktree ligado (ADR 0016 §2, ADR 0022 §7) deixa os streams
  só no `.sdd/logs/` dele, ignorado, e o `git worktree remove` os apaga sem aviso (5 worktrees, 278 arquivos).
  Do principal, `sdd census 20261112-as-reincidentes-primeiro` dá o cabeçalho e o boot bill, nenhuma fase, rc 0,
  sem dizer que a pasta não existe; o `e2e_red_history` do `gate_QA` também só lê o checkout atual. Direção: o
  census avisa a pasta ausente; o desenho maior leva o log ao diretório comum do git, como o carimbo (ADR 0021).
  — descoberto na limpeza dos worktrees da campanha `20261117-zerar-as-issues` (2026-11-24)

- [ ] **O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test`** — `bin/sdd:7202`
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
  `agents/sdd-planner.md:276` (`reading **only**`) — a fase EXEC abre com `--agent sdd-executor` (`bin/sdd:6147`),
  e o fluxo `approve` → TICKET commita a missão e cria a branch. A primeira rodada, só com os três arquivos, deu
  três bloqueantes que não eram: a branch e a pasta da missão fora do git, a permissão de escrever no
  `.sdd/config.sh` (`writes: ""` é escrever em qualquer lugar) e o formato da nota (`agents/sdd-executor.md:217`).
  A segunda, com o `sdd-executor.md`, deu zero. Direção: o § 5 e o `templates/plano.md:9` dão à sessão do teste
  a definição do executor e dizem o que o runner já faz. Vizinho do item do critério c, que é outro defeito.
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **O Check pela marca `✓` conta linhas, e não casos, e fica vermelho quando o runner pinta a marca** —
  `tests/check-checkpoint.sh:244` (`DECLARED LIMITS of the pass mark`) — a regra 2 aceita
  `grep -c '^ *✓ .*REGUA-0[1-6]'`, mas o vitest 3.2.7 monta a linha com o nome completo (arquivo > describe >
  teste): numa saída sintética, essa forma deu 6 com dois ids repetidos e 6 com o id num `describe`. Com
  `FORCE_COLOR` ou `CI` no ambiente, a cor vem antes do `✓` e o Check dá 0 com o incremento certo; o `NO_COLOR`
  vence (tinyrainbow 2.0.0, `chunk-BVHSVHOK.js:59`). Nenhum dos dois está nos limites declarados. Direção:
  declará-los, e o planner escrever `NO_COLOR=1` e contar ids distintos (` > <id> — `, `sort -u` por herestring).
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **Um `>/dev/null 2>&1` fora das capturas põe a regra 2 no modo estrito, e o FAIL não diz por quê** —
  `tests/check-checkpoint.sh:1101` (`left outside the clean captures`) — num Check que lê o `$o` só por greps
  ancorados, acrescentar `lint >/dev/null 2>&1; e=$?` faz o `grep -c . <<< "$l"`, que não lê o `$o`, dever
  âncora: "1 of 2 pattern(s) anchored". Com `2>/dev/null` no lugar, passa ("1 under the anchor rule, none
  blind"); reproduzido em quatro células mínimas. Um descarte para `/dev/null` não mistura nada que um grep
  leia, e a mensagem aponta os greps, e não a mescla. Direção: tratar o descarte como sem mescla, ou o FAIL
  dizer que o leitor caiu no modo estrito e por qual mescla.
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-26)

- [ ] **O `sdd review-base` pede rodada inteira depois de um merge da base, e o dono quer só o delta** —
  `bin/sdd:15096` (`rev-list --merges`) — um merge da base depois da última rodada dá `full — merge <sha> entered
  after <rodada>`. Em j0ruge/dotp-remake#72 (`1d232a3c`), a rodada inteira leria 70 arquivos e 5814 linhas, e o
  delta da r3 ao head, 35 e 1520. O código da base já passou pela revisão do PR dele, e o `pr-ready` não exige a
  rodada inteira; o worker escolheu o delta contra o verbo, sem rastro no artefato. Direção: dar
  `base=<reviewed_head>` com a junção como foco (`git show --remerge-diff <merge>`), ou registrar a escolha na rodada.
  Em JRC-Brasil/expiry_guardian#65, o merge `0cc9a0c` também pediu rodada inteira.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)
  RECURRED 1: expiry_guardian/20261215-colaboradores-reativar-e-motivo (2026-12-17)

- [ ] **O `review-findings` lê o "sem cota" do Copilot como achado, e o `pr-ready` espera uma disposição** —
  `bin/sdd-worker:1728` (`no findings`) — só o corpo vazio, `lgtm`, `looks good`, `thanks`, `no findings`,
  `approved` e `aprovado` passam por informativos. "Copilot was unable to review this pull request because the user
  who requested the review has insufficient remaining quota" deu `"finding":true` em j0ruge/dotp-remake#72, e cada
  rodada precisou de uma linha `review-disposition` para ele. Sem cota, isso volta em todo PR da conta. Direção:
  reconhecer o aviso de bot que não revisou (cota, plano, limite) como informativo, com a mensagem exata num teste.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)
  RECURRED 1: expiry_guardian/20261216-controle-de-calibracao-por-ano (2026-12-17)

- [ ] **O `pr-ready` responde `ready` com linhas `⛔` do `45-docs.md` ainda sem aplicar** — `bin/sdd-worker:2259`
  (`cmd_pr_ready`) — a DOCS deixa o texto proposto para o humano aplicar no PR (`agents/sdd-docs.md:114`), e o
  corpo do PR diz "aplicar antes do merge". Em j0ruge/dotp-remake#72, o `pr-ready` deu `ready 4784cb01` com três
  `⛔` pendentes; o worker perguntou ao dono, que mandou aplicá-los no pós-merge. Nenhum item do `pr-ready`, do ato
  `merge` ou do `postmerge` nomeia essas linhas. Direção: o `pr-ready` nomear o `⛔` sem prova de aplicação, ou o
  `postmerge` levá-lo por regra escrita.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)
  RECURRED 1: expiry_guardian/20261216-calibracao-historico-e-troca (2026-12-16)

- [ ] **O `check-todo.sh --baseline` aceita a troca do título de um item aberto** — `tests/check-todo.sh:125`
  (`--baseline`) — o título é a chave do espelho de issues (`templates/todo.pt-BR.md`), e a troca solta a issue do
  item. Em j0ruge/sdd_agents#546, o `900dbb2e` trocou o título do item do `$N`, e o `--check TODO.md --baseline
  origin/main` deu 0 violação nova; a sessão viu o efeito ao ler o template, e o `7a0a8f42` voltou o título.
  Direção: sob `--baseline`, listar os títulos abertos da base que sumiram, para o autor confirmar que o item fechou.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)
- [ ] **O argumento do `/sdd-worker` reescreve os `$N` dos blocos bash** — `commands/sdd-worker.md:527`
  (`publish_grill`) — o Claude Code troca `$0`…`$9` do texto do comando pelas palavras do argumento. Com
  `/sdd-worker mudo full — seguir …`, `local mission="$1" pr="$2"` chegou como `mission="full" pr="—"`, o
  `$0` do `awk` de `:446` virou `mudo`, e o `"${4:-}"` de `:683` passou intacto. Copiado como veio, o bloco
  recusa toda entrada ou age sobre o PR errado. Direção: `${1}` nos blocos, `$(0)` no `awk` e um teste que
  renderize o comando com argumento. Em 16/12, `sdd run "$1"` chegou como `sdd run "e"`; em 17/12,
  `$0` do awk virou o caminho da campanha. Em 2.1.332, `$(0)` passou intacto.
  Sessão Claude Code da M4 do `expiry_guardian` — found by `Claude` (2026-12-07)
  RECURRED 6: dotp-remake/20261203-som-do-dotp-2014 (2026-12-03); expiry_guardian/20261203-m4-interface (2026-12-04); expiry_guardian/20261215 (2026-12-15); expiry_guardian/20261216-calibracao-historico-e-troca (2026-12-16); expiry_guardian/20261216-controle-de-calibracao-por-ano (2026-12-16); expiry_guardian/20261215-colaboradores-reativar-e-motivo (2026-12-17)
- [ ] **Campanha em Codex acumula cópias de agente defasadas sem aviso** — `bin/sdd:8594` (`PHASE_ENGINE`)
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
- [ ] **O planner não diz onde o Claude lê o Ponytail original** — `agents/sdd-planner.md:170`
  (`DietrichGebert/ponytail`) — o §4 só dá o caminho do Codex. Numa sessão Claude Code não existe
  `~/.claude/skills/ponytail`, e o planner do L2 da M4 do `expiry_guardian` leu a cópia do Codex, conferida
  byte a byte com o `skills/ponytail/SKILL.md` do upstream (`ebd8654c2c`) por `gh api`. Direção: nomear o
  caminho do Claude e o modo de conferir a cópia contra o upstream — found by `Claude` (2026-12-07)
- [ ] **Os blocos do `/sdd-worker` que leem `BASH_REMATCH` falham no zsh do Bash tool** — `commands/sdd-worker.md:449`
  (`BASH_REMATCH`) — no Claude Code o Bash tool roda zsh, e lá `[[ =~ ]]` não preenche `BASH_REMATCH`. Com o log
  terminando em `sdd run rc=0`, o bloco deu `rc` vazio, e nem o ramo `unknown` nem o `3` roda: nada classifica a
  parada. O `grant_pattern` do lançamento e o `ready` do `merge_checked` têm a mesma forma. No `expiry_guardian` o
  rc foi lido com `tail`. No L2 da M4 (2026-12-08), `set -- $p`, `PIPESTATUS`, `${!v}` e um glob vazio
  também falharam no zsh e funcionaram com Bash. Direção: declarar Bash para os blocos e testar a chamada
  a partir de zsh — found by `Claude` (2026-12-15)
- [ ] **O kit não diz onde guardar o id de um subagente para outra sessão** — `commands/sdd-plan.md:199`
  (`private relay record`) — no `expiry_guardian` os ids do planner, do revisor e do executor ficaram
  no scratchpad em `/tmp`, e um reinício os apagou. Voltaram por `~/.claude/projects/<projeto>/<sessão>/subagents/
  agent-*.meta.json`, e o `SendMessage` retomou o executor na conversa retomada. Depois de um `/clear`, o id só
  serve a quem ainda roda: o revisor vivo recebeu a mensagem e notificou a conversa nova, e o planner terminado deu
  `No transcript found for agent ID`, porque a conversa nova grava noutra pasta de sessão. Ele voltou por um planner
  novo com o briefing em arquivo. Direção: nomear esse caminho no `/sdd-plan` e no "Context" do `/sdd-worker`, o
  journal como lugar do ponteiro e o briefing em arquivo como volta do terminado — found by `Claude` (2026-12-15)
- [ ] **O `check-todo` reprova o item `RESOLVED by` quando o conserto apaga o símbolo da âncora** —
  `tests/check-todo.sh:93` (`within 10 lines`) — o item consertado fica aberto até o chore pós-merge, e a âncora
  ainda aponta o que o conserto tirou. No JRC-Brasil/expiry_guardian#57, o `b9043fb` tirou "oito jornadas" do
  `DESIGN.md`, e o item marcado deu âncora fora do alvo. O contorno foi reapontar a âncora para o que o conserto
  escreveu (`b20d48e`). Direção: o lint medir a âncora do item `RESOLVED by` no pai do hash, ou o ciclo de vida
  do template mandar reapontar no mesmo commit — found by `Claude` (2026-12-16)
- [ ] **O `pr-grill` só traz as escolhas do planner quando elas moram no grill do `00-missao.md`** —
  `bin/sdd-worker:2157` (`grill_section`) — ele lê só o `## Decisões do grill`. No L4 do `expiry_guardian`, as
  escolhas que o planner fez sozinho só apareceram no `02-extrato-da-aprovacao.md` do worker e foram copiadas à
  mão para o corpo do JRC-Brasil/expiry_guardian#57. No L6, com um `### Escolhas do planner` dentro do grill, o
  `pr-grill` as trouxe. Direção: o `agents/sdd-planner.md` nomear esse `###` dentro do grill, que o `pr-grill`
  já renderiza — found by `Claude` (2026-12-16)
- [ ] **Fora do kit, o `review-suite` não deixa bloco de evidência, e o revisor roda a suíte de novo** —
  `bin/sdd:15366` (`tests/run-all.sh`) — o `review_suite_produce` só oferece o bloco quando o projeto é o
  `sdd_agents` com `TEST_CMD=tests/run-all.sh`; num alvo ele roda o `TEST_CMD` e devolve só o rc. No L4 do
  `expiry_guardian`, as rodadas r3 a r6 rodaram o gate duas vezes cada, uns 3 min a mais por rodada, e os logs do
  verbo não têm `sdd:review-suite`. Direção: oferecer o bloco também no alvo, ou o verbo dizer que o revisor
  vai repetir a suíte — found by `Claude` (2026-12-16)
- [ ] **Um Check que lê um item do `TODO.md` fica vermelho depois do pós-merge** — `agents/sdd-planner.md:236`
  (`TODO_FILE`) — o Check prova o fechamento pelo `RESOLVED by` do item, e o chore pós-merge apaga o item, como
  manda o ciclo de vida. Aconteceu duas vezes no `expiry_guardian`: o I10 do L1 da M5, refutado como defeito na r7
  daquela missão, e o I7 do L4, que virou o R2 do JRC-Brasil/expiry_guardian#59 (`35e76c9`). Direção: o planner
  escrever esse Check aceitando o item ausente quando o hash do conserto é ancestral do HEAD
  — found by `Claude` (2026-12-16)
  RECURRED 1: expiry_guardian/20261216-controle-de-calibracao-por-ano (2026-12-17)
- [ ] **O `sdd approve` aceita só o ADR do `adr:`, e um plano com dois ADRs precisa de três commits à mão** —
  `bin/sdd:10836` (`approval_check_changes`) — a aprovação recusa mudança fora da pasta da missão e do arquivo do
  `adr:`, e só esse ADR vira `accepted`. No L8 do `expiry_guardian`, com o ADR 0015 no `adr:` e o 0018 ligado pelo
  `sdd adr new --spec`, o relay pôs o 0018 `proposed` num commit (`e68a19e`), rodou o `sdd approve` (`7727556`, só o
  0015) e passou o 0018 a `accepted` em outro (`33916cf`). O roteiro saiu do plano, e nada confere o segundo ADR
  antes do EXEC. Sem correção verificada. Direção: o `adr:` listar os arquivos que o dono revisa no mesmo
  aceite, com a guarda de escopo aplicada a todos os caminhos — found by `Claude` (2026-12-17)
- [ ] **Num worktree sem dependências, o `review-suite` sai com rc 127 em vez de dizer o que falta** —
  `bin/sdd:15378` (`TEST_CMD`) — no worktree recém-cortado do pós-merge do L4 do `expiry_guardian`, sem
  `node_modules`, o `TEST_CMD` parou em `tsc: not found`, e o verbo devolveu só o rc 127. A causa só apareceu no
  log. Direção: o `review-suite` reconhecer o rc 127 e dizer que faltam as dependências do checkout
  — found by `Claude` (2026-12-16)
- [ ] **O `--baseline` do `check-todo` chama de herdada a âncora que o próprio PR tirou do alvo** —
  `tests/check-todo.sh:130` (`--baseline fails only on the violations`) — ele mede a cópia do `TODO.md` em `<ref>`
  contra os arquivos do HEAD. Um PR que desloca o arquivo ancorado sem tocar o `TODO.md` faz a base falhar igual, e
  a violação sai herdada. No JRC-Brasil/expiry_guardian#58, o `--anchors` deu `2 off target`, e o `--baseline` deu
  `0 new shape violation(s) … (2 inherited)`; a base, na árvore dela, deu `0 off target`. Sem correção verificada.
  Direção: medir a cópia de `<ref>` na árvore de `<ref>` — found by `Claude` (2026-12-16)
- [ ] **Dois itens abertos ancorados no mesmo símbolo passam por todos os sensores** —
  `tests/check-todo.sh:145` (`duplicate open item numbers`) — o j0ruge/sdd_agents#573 abriu um item em
  `commands/sdd-worker.md:513` (`publish_grill() (`) com o de 07/12 já na base, em `:515` (`publish_grill`), sobre o
  mesmo defeito. Nem o `--check`, nem o `--baseline`, nem o CodeRabbit avisaram, e a duplicata só apareceu ao ler os
  abertos. Direção: o `check-todo` avisar dois itens abertos com âncora no mesmo arquivo, a até 10 linhas, com um
  símbolo contido no outro — found by `Claude` (2026-12-16)

- [ ] **O `/sdd-worker` não diz quem escreve o `campaign.md` de uma campanha nova** — `commands/sdd-worker.md:44`
  (`campaign.md`) — o passo 1 só manda parar e perguntar qual campanha, e o `templates/campaign.md` diz que o
  `sdd-planner` o escreve com o dono, mas o `/sdd-plan` planeja uma missão, não a fila. O dono pediu o worker
  `full` para a M4 do expiry_guardian, sem campanha; a sessão perguntou lotes, grill e tetos e redigiu os dois
  arquivos até `level assisted — unsigned`. Direção: um passo que diga quem redige, de quais templates, até o
  `delegate`.
  — descoberto pela sessão orquestradora na campanha `20261203-m4-interface` do expiry_guardian (2026-12-04)

- [ ] **Campanha `harness: codex` com `plan_model: fable` tem dois caminhos de plano** — `commands/sdd-worker.md:165`
  (`plan_model:`) — a orientação geral manda `/sdd-plan` com o modelo da campanha. A rota Codex delegada
  usa `sdd-plan-codex` (linha 175), que lê `CODEX_PLAN_MODEL` da `.sdd/config.sh` (linha 183).
  Na M4 do expiry_guardian, o dono pediu o plano no Fable e a configuração fixava o Codex.
  Direção: explicitar qual rota vale para cada harness e como reconciliar `plan_model:` com o modelo efetivo
  do relay antes de abrir a sessão.
  — descoberto pela sessão orquestradora na campanha `20261203-m4-interface` do expiry_guardian (2026-12-04)

- [ ] **O `sdd preflight` trava o relançamento de uma missão que já rodou fases** — `bin/sdd:8706` (`_pf_dirty_msg`)
  e `commands/sdd-worker.md:319` (`A failed preflight`) — o relançamento repete o preflight do começo da missão. No L3
  do som, o sensor do F1 da QA estava vermelho por desenho, e o preflight recusou a suíte; o dono relançou sem ele. No
  L1 das animações, depois de um I<n> `blocked`, as fumaças do Godot tinham gerado 36 `*.cs.uid` sem rastreio, e deu
  `working tree dirty`; o preflight inicial passou com o worktree novo. Direção: um gate de retomada que reconheça
  a falha esperada de F<n> ou R<n> e a origem comprovada dos artefatos gerados pela própria fase.
  — descoberto pela sessão orquestradora nas campanhas `20261203-som-do-dotp-2014` e
  `20261205-animacoes-do-dotp-2014` do dotp-remake (2026-12-05)

- [ ] **A nota de sabotagem de um `R<n>` de segredo repete o literal que ele tirou** — `agents/sdd-executor.md:123`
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
- [ ] **O ato `review` não diz como arquivar as saídas do subagente** — `commands/sdd-worker.md:664`
  (`the report`) — no L2 da M4 do `expiry_guardian`, as rodadas r5 a r10 ficaram em B em
  Documentation por saídas citadas como `out/` e não arquivadas, e pelos `*.log` que o `.gitignore` ignora.
  Fechou ao copiar a `out/` inteira para `evidencias/r<N>-out/` e conferir pelo índice do git, com `cmp`.
  Direção: o ato manda arquivar a pasta inteira e conferir pelo índice — found by `Claude` (2026-12-08)
- [ ] **O `postmerge` do worker não cita o `sdd close`** — `commands/sdd-worker.md:753` (`postmerge`) — o runner
  termina com "after the merge: sdd close", e o ato não o nomeia. No `expiry_guardian`, o EG-11 do L1 e o EG-12
  do L2 ficaram "Em andamento" no Jira até o dono pedir o `sdd close`, que os fechou. Direção: o `postmerge` diz
  quando rodar o `sdd close` e sob que autoridade, já que ele abre uma sessão paga — found by `Claude`
  (2026-12-08)

- [ ] **A campanha do próprio kit para os `sdd run` dos alvos a cada linha do journal** — `bin/sdd:5349`
  (`kit_guard_check`) — o worker da `20261117-zerar-as-issues` grava `journal.md` e `handoff-L5*.md` no
  checkout principal. A guarda compara também o conteúdo de caminhos já sujos. No `expiry_guardian` houve
  `KIT-TOUCHED` 1× na M6 e 3× na `20261210-calibracao-p6` (EXEC, QA e EXEC), com relançamentos manuais.
  O passo 5 de `commands/sdd-worker.md:111` já proíbe a escrita, mas o adiamento depende de o worker
  saber quais runs usam o checkout. Direção: coordenar a escrita com todos esses runs ou executar com
  uma cópia imutável do kit. A #311 já tratou fast-forward documental comprovado, via `eb562746`.
  — found by `Claude` (2026-12-10)

- [ ] **O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato** —
  `bin/sdd-worker:2009` (`changed after its disposition`) — uma disposição divergente e uma resposta fora de
  `Fixed in <sha> (finding <fingerprint>).` podem cair na mesma frase. Em j0ruge/dotp-remake#83, o thread tinha
  o mesmo fingerprint e nenhum comentário editado. A resposta anterior era prosa de 756 caracteres.
  Após registrar a resposta com a forma esperada, o `pr-ready` deu `ready`. Direção: identificar a prova que
  falhou, preservando a exigência de confirmar ambas — found by `Claude` (2026-12-15)
- [ ] **O `sdd close` não lista as resoluções quando a base mora noutro worktree** — `bin/sdd:14723`
  (`close_return_home`) — se a branch base já está no checkout principal, o `checkout` falha e a função
  retorna antes de `close_list_resolved`. No checkout principal desatualizado, `cmd_close` (`bin/sdd:14721`)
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
  `commands/sdd-worker.md:686` (`wait for its receipt`) — o ato `review` manda pedir o `@codex review` e esperar o
  recibo no head, com a parada `no-receipt` aos 60 minutos, mas nem o comando nem o `bin/sdd-worker` trazem o laço.
  No L8 do `expiry_guardian`, o handoff apontava o laço do #63 "no transcript desta sessão", perdido no `/clear`, e a
  espera foi reescrita à mão. O `codex-review-state:v1` é editado no lugar: no JRC-Brasil/expiry_guardian#64, o
  comentário `7805099495` nasceu às 11:55:03 e mudou às 12:01:46, então quem espera um comentário novo não vê o
  recibo, e quem casa pela hora repete a M13. Sem correção verificada. Direção: um verbo `sdd-worker codex-wait
  <mission-dir> <pr>` que relê o corpo e devolve `receipt <sha>` ou `no-receipt` — found by `Claude` (2026-12-17)
- [ ] **A revalidação do plano feito à frente espera o pós-merge do antecessor, mesmo só de documentação** —
  `commands/sdd-worker.md:235` (`wait for the predecessor's verified merge`) — o ato `approve` manda esperar o merge do
  antecessor e o pós-merge dele antes de revalidar. No L5 do `expiry_guardian`, o turno 3 do planner revalidou contra o
  merge `0cc9a0c` com o #65 ainda em revisão, e o relay mediu o delta até `49372c8` antes do approve: só as linhas 5
  e 6 do roadmap e a pasta do L8. Isso poupou ~15 minutos sem perder a prova. Sem correção verificada. Direção:
  revalidar a partir do merge da missão e exigir a medida do delta até a base final no bloco do approve
  — found by `Claude` (2026-12-17)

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
