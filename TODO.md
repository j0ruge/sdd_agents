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

- [ ] **Missão: fazer o worker de campanhas funcionar também no Codex** — `commands/sdd-worker.md:59`
  (`harness:`) — só aceita `claude`, embora o Codex já consiga chamar os verbos de `bin/sdd-worker`.
  Direção: aceitar `harness: codex`, retomar planner e grill e definir a integração com `sdd run` (hoje `claude -p`).
  Preservar o fluxo Claude e as regras de delegação, orçamento, aprovação e retomada.
  Aceite: campanha de teste no Codex real, sem publicação, e regressão do fluxo Claude.
  **Preferir o próprio Codex para planejar, implementar e validar a missão**, para medir o harness real.
  — registrado a pedido do dono ao planejar a S10 do `ui24_agent` (2026-11-21)

- [ ] **O carimbo é tudo ou nada: uma linha de prosa em `agents/` refaz o catálogo inteiro** — `bin/sdd:2757`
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
  `tests/check-worker.sh:4165` (`worker decisions bind grants and current git identities`)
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
  `tests/check-preflight.sh:1917` (`out_rx_none`) — em cópia sob os tetos do catálogo, a primeira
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

- [ ] **O probe do processo deixado pelo TEST_CMD falha de forma intermitente** —
  `tests/check-preflight.sh:1669` (`st_warn_at`) — o sensor isolado do I15 não viu o aviso do processo residual,
  embora a suíte de base e a execução isolada seguinte o tenham visto. Isso pode bloquear o controle de mutação.
  Direção: verificar a prontidão do filho antes de o fixture devolver o controle ao preflight.
  Fonte: `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261121-l5-saida-humana-e-contrato-do-runner` (2026-11-25)

- [ ] **A cópia do catálogo deixa o controle do check-hat sem os guias que ele lê** —
  `tests/check-mutation.sh:9026` (`sandbox`) — `--only … check-hat.sh` retorna `HARNESS-BROKEN` sem sabotagem.
  Faltam `docs/finding-prs.md`, `docs/plan-only.md` e `docs/failure-modes.md`. Com os três, controle verde.
  Direção: copiar os guias e testar o controle do catálogo com o conjunto que o sensor lê.
  Fonte: `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261121-l5-saida-humana-e-contrato-do-runner` (2026-11-25)
  RECURRED 1: sdd_agents/20261130-sdd-delta-checks (2026-12-07)

- [ ] **O fixture de fast-forward do close esconde falhas na criação do remoto** —
  `tests/check-gates.sh:7514` (`git clone`) — uma rodada de `--only` parou em `HARNESS-BROKEN` sem o diretório
  `peer`. O bloco descarta stderr do push e do clone e só acusa a comparação do fast-forward.
  Direção: validar a preparação do remoto e mostrar qual comando falhou antes de medir o close.
  Fonte: `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261121-l5-saida-humana-e-contrato-do-runner` (2026-11-25)

- [ ] **A prosa que a DOCS escreve depois da REVIEW não passa por revisão nenhuma** — `bin/sdd:3175` (`PHASES`) —
  a ordem é `REVIEW DOCS PR`: o `gate_REVIEW` aceita B na prosa (`REVIEW_PROSE_MIN_GRADE`), o achado de prosa vai
  ao `TODO_FILE` e quem reescreve a prosa é a DOCS, cujo gate lê a checklist, não a prosa. Na 3.2a do `dotp-remake`
  uma r2 extra do `/codereview:codereview` achou 1 MEDIUM na prosa da DOCS (`3044b3c`): o ponteiro novo diz que
  toda condição do filtro está na linha do `Add`, e faltava o `FE_NUM_COLOURS` (consertado em `3a57106`).
  Direção: a REVIEW revê o diff da DOCS antes do PR, ou o corpo do PR diz que essa prosa ninguém revisou.
  Fonte: PR `j0ruge/dotp-remake#10`, Evidências (r2 e r3) — descoberto por `/codereview:codereview` (r2) na
  missão `20261019-plano-3-2-a-magicas-de-uma-vez` (2026-10-19)

- [ ] **O LOW de comportamento que a rodada do worker manda ao chore volta como achado do Codex** —
  `commands/sdd-worker.md:648` (`Fix what the round finds`) — sob a régua A (decisão do dono, 2026-11-18) o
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
  `commands/sdd-worker.md:872` (`conflict`) — só o conflito no `TODO.md` e na catraca fica com o worker. No L4
  (`20261121-l4-preflight-health-e-sensores`) o publisher parou (`b03993b`) num conflito com a `main` do PR #460 na
  linha F6 da gaveta, que todo lote reescreve: cada lado com a sua frase, e a união resolveu (`67d69db`), mas a
  campanha esperou o dono das 04:25 às 07:49. Direção (decisão do dono): a parada lista, com o `TODO.md` e a
  catraca, os arquivos de estado que o worker resolve pela união (hoje a gaveta), nomeada no merge e no diário.
  — registrado a pedido do dono na parada `conflict` do L4, campanha `20261117-zerar-as-issues` (2026-11-22)

- [ ] **O `/sdd-worker` chamado com argumento entrega o trecho do `sdd run` com o `$1` trocado** —
  `commands/sdd-worker.md:367` (`bash -c`) — o carregador do Claude Code troca `$0`, `$1` e `$2` (base zero; o `$3`
  não foi medido) pelas palavras do argumento, também dentro de aspas, e deixa `${1}`, `${4:-}`, `$@`, `$?` e `$!`.
  Medido em 2.1.327 (`/subst-probe alfa beta gama`: `"$1"` → `"beta"`) e em 2026-12-03 (com "A run do L1 …"):
  `sdd run "run"`, o `local pr="L1"` das cinco funções do `pr` ao `postmerge` e o `$0` do `awk` da causa do rc 3
  (`line = A`), que nunca casa e dá sempre `indeterminate`. Direção: nenhum `$<dígito>` em `commands/` (variável
  ou `${1}`; no `awk`, `$(0)`, a medir) e um sensor que o recuse.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-22)
  RECURRED 1: dotp-remake/20261203-som-do-dotp-2014 (2026-12-03)

- [ ] **Dois leitores de "o que mudou" listam com detecção de rename, e um `git mv` esconde o caminho que saiu** —
  `bin/sdd:14633` (`review_head_ok`) — e `hat_diff_names`, a guarda do chapéu: `git diff --name-only` sem
  `--no-renames` mostra só o destino de um arquivo movido sem mudança (git 2.43.0: `git mv run.sh d/m/run.sh` dá
  só o destino; `--no-renames` e `diff-tree -r` dão os dois), e a saída de código de fora do `writes:` passa calada.
  O `gate_PR` ganhou `--no-renames` em j0ruge/sdd_agents#458 (CodeRabbit 4654284461). Direção: `--no-renames` nos
  dois, o mundo do `git mv` no `check-gates.sh` e no `check-hat.sh`, um mutante por sítio (censo `diff.*--name-only`).
  — descoberto na r3 da REVIEW do worker na missão `20261121-l3-gates-do-fim-da-linha` (2026-11-21)

- [ ] **Um Check por presença de um ID solto fica verde por outra mudança, e o `--red` não vê o termo cego** —
  `agents/sdd-planner.md:197` (`Write a Check by the PRESENCE`) — a regra não avisa que um ID curto (`D13`) pode
  nascer de outro PR entre o plano e o EXEC: num alvo, o `a=$(grep -c 'D13' …)` de um `test "$a" -ge 1 -a …`
  ficou sempre verdadeiro quando outro PR deu à D13 outro assunto, e o `--check` disse `none blind`, porque o
  Check inteiro seguia vermelho (faltava o registro): o `--red` prova "not green", não "red for the right reason".
  Direção: a presença do que só o incremento escreve (ID e texto, `^. D18 . .*texto`); mais caro, o `--red`
  avaliar cada termo de um `test … -a …`. Fonte: o `checkpoint.md` do alvo `expiry_guardian`, antes da aprovação
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-25)

- [ ] **Ninguém remede as âncoras `arquivo:linha` do `01-plano.md` entre o plano e o `sdd run`** —
  `agents/sdd-planner.md:111` (`file:line`) — o planner exige a âncora com o comando que a mediu, mas só o
  `TODO_FILE` tem quem a remeça (`tests/check-todo.sh --anchors`), e a guarda de plano velho fica com cada plano:
  num alvo, ela conferia `git diff --stat <sha>..HEAD -- src supabase package.json` e daria vazio, mas as linhas
  97 e 252 do roadmap que um incremento edita por número tinham ido para 99 e 277 com outro PR (medido com
  `grep -n -F -x` da linha antiga). Direção: a guarda cobre todo caminho que o plano cita como `path:N`, ou um
  `--anchors` para o `01-plano.md` que compara o texto da linha no commit do plano com o HEAD. Fonte: o plano
  — descoberto por `claude` na missão `20261124-m0-caracterizacao-do-mvp` (2026-11-25)

### Contrato e configuração

- [ ] **Uma citação aninhada no item faz a saúde selecionar uma cópia de R3** —
  `tests/check-health.sh:179` (`--findings-baseline`) — A sonda antiga aceitava uma célula de citação
  aninhada e acusava duplicidade quando a tabela real vinha depois.
  R20 passou o arquivo de achados e o baseline direto ao validador. RESOLVED by fd03d2d5
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r16.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **A leitura de R3 perde tabelas externas após outros blocos de lista** —
  `tests/check-health.sh:179` (`--findings-baseline`) — A sonda antiga perdia tabelas externas depois
  de cercas citadas ou blocos HTML de uma lista. O caso antecede R11.
  R20 faz a sonda validar a contagem com arquivos de dados. RESOLVED by fd03d2d5
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r11.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-08)

- [ ] **A leitura de R3 aceita linhas de blocos HTML** —
  `tests/check-checkpoint.sh:1293` (`markdown_atx(text)`) — Na r9, o leitor emitiu R3 dentro de `<pre>`.
  R20 retirou esse leitor da sonda de saúde. Direção: conferir o encerramento da tabela no replay atual.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r9.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-08)

- [ ] **A busca da rodada falha com colchetes no caminho do checkout** —
  `bin/sdd:1162` (`latest_matching`) — o runner não localizou uma rodada presente no checkout do fixture.
  Direção: separar o diretório literal do padrão de arquivo e medir a descoberta com caminhos especiais.
  Fonte: `docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint-notas.md`
  — descoberto por `sdd-executor` na missão `20261126-l5c-o-runner-as-notas-e-o-turno` (2026-11-30)
  RECURRED 1: sdd_agents/20261130-sdd-delta-checks (2026-12-06)

- [ ] **O worker não ignora disposições em cercas recuadas** — `bin/sdd-worker:1860` (`review_dispositions`) —
  No mawk, o leitor deixa espaços antes do delimitador recuado. Pode tratar exemplo como evidência de revisão.
  Direção: medir o recuo de até três espaços e testar a recusa de uma disposição dentro de uma cerca recuada.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` — descoberto por `sdd-executor`
  na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)

- [ ] **O plano manda o EXEC editar em `.claude/`, o `claude -p` recusa, e a sessão contorna pelo Bash** —
  `config/schema.md:149` (`claude -p`) — no I6 da missão `20261020-narracao-com-dicas` do `magic_tutor`
  (`49d2c89`) o "Onde" listava `.claude/skills/revisar-partida/`; o `Edit` foi recusado e o executor trocou o
  texto por um script Python via Bash, a rota que o `schema.md:144-148` fecha ao `sdd-docs` em `.claude/rules/**`.
  O planner aceitou o I6 sem aviso, e o `check-checkpoint.sh --check`/`--red` não olham caminhos. Direção: o
  planner (ou o `--check`) avisa o incremento EXEC que toca `.claude/`, e o executor deixa o texto proposto ao
  humano no PR, como o `sdd-docs`. Fonte: `20-handoff-exec.md:167` da missão.
  — descoberto por `retrofit-watch` no `magic_tutor` (2026-10-20)
  RECURRED 1: magic_tutor/20261118-o-que-a-mesa-nao-diz (2026-11-18)

- [ ] **O veredito da QA não é revalidado depois de um R<n>** — `docs/pipeline.md:99` (`R<n>`) — o REVIEW
  vem depois da QA e um `R<n>` muda o código sem reabri-la: o reteste do lote 7 só lê `F<n>`, e o `skipped`
  que o `sdd-qa` conferiu no diff não é reconferido (Codex no PR #247, 14ª rodada; 22 de 64 missões reais
  tiveram `R<n>`). Falha aberta, com consumidor fora da suíte do kit (D15). Direção: amarrar o veredito
  ao commit que a QA viu e decidir, com custo medido, o que um `R<n>` reabre (um reteste custou US$ 7,19).
  Fonte: `docs/handoffs/20261012-a-rota-da-qa/00-missao.md` — D21 do grill, registrado pelo `sdd-planner` (2026-10-14)
- [ ] **O platô da REVIEW lê só as letras, e pararia um laço que converge** — `agents/sdd-reviewer.md:119`
  (`Overall Grade`) — "as mesmas letras da rodada anterior" é platô, mas não separa o achado que a rodada
  não fechou do material que entrou entre as rodadas sem ser `R<n>`, nem da classe que a varredura pulou. No
  `lighthouse_project` a REVIEW ficou em B de r3 a r6, cada rodada com um achado real e menor, fechado pelo
  `R<n>` seguinte sem defeito novo; 4 dos 7 da r6 vieram de um bump commitado entre r5 e r6. A regra teria
  parado na r4; a r7, com só o `R7` entre as rodadas, deu A em tudo. Direção: só `R<n>` entra entre rodadas,
  o boot da rodada lista o commit que não fecha `R<n>`, e o platô compara a classe do achado, não só a letra.
  — descoberto por `sdd-reviewer` na missão `20261013-amep-alignment-review` (2026-10-14)

- [ ] **Num repo sem interface, a QA para em `BLOCKED` ao seguir a própria instrução de escrever o teste do achado** —
  `agents/sdd-qa.md:11` (`writes:`) — o § 3 manda o achado de lógica virar teste da suíte do `TEST_CMD` (linha 107),
  e o `writes:` não cobre a suíte. No `magic_tutor`, a `QA:close` da `20261024-mesa-e-escolhas` (1522 s, US$ 7,96)
  commitou o sensor vermelho do F1 em `tests/test_replays.py`: `touched 1 path(s) outside its writes`, rc 3; destravou
  com `HAT_WRITES_EXTRA="sdd-qa: tests/**"`, que todo repo sem interface repetiria (a lista que o `config/schema.md`
  diz que a chave substituiu). Direção: decidir de quem é o sensor do achado de lógica (a QA, com a suíte no
  `writes:`, ou o EXEC do `F<n>`) e alinhar o texto e o `writes:` do chapéu.
  — descoberto pelo `sdd run` da missão `20261024-mesa-e-escolhas` do `magic_tutor` (2026-10-24)
- [ ] **A guarda do kit para a corrida do alvo por um merge só de docs no checkout do kit** — `bin/sdd:4945`
  (`kit_guard_check`) — compara o par cru (HEAD e sujeira) e não lê o rótulo `sdd:` do reflog (anatomia §6). No
  lighthouse o operador puxou o #246 e o #254 (só `docs/`, `TODO.md` e catraca) para o checkout principal do kit
  com a corrida viva: `kit-touched` 2×, 2 células `refez` e 2 das 6 intervenções da missão; o reflog dizia
  `merge origin/main: Fast-forward`, sem rótulo. Direção: com ADR, só o HEAD movido por entrada do reflog sem o
  rótulo da sessão (alheia, como esse fast-forward) e que não toca `bin agents templates config` vira aviso no
  journal; a sujeira não commitada, que não deixa reflog, e o resto continuam parando a linha.
  — descoberto por `sdd-kaizen` na missão `20261014-amep-entrada-em-dois-niveis` (2026-10-20)

- [ ] **O chapéu não pode declarar MCP, e o executor fica sem o REA** — `bin/sdd:6166` (`--strict-mcp-config`) —
  toda fase roda sem servidor MCP, e um `mcp:` no chapéu para o runner ("carving those servers into a
  --mcp-config is not implemented"). No `dotp-remake`, ler o `DotP_D14.exe` pelo MCP `rea` só cabe no PLAN: na
  3.3d o planner levantou no REA o que o EXEC precisaria ler, e o dono pediu o REA também no `sdd run`. Direção:
  montar um `--mcp-config` com só os servidores que o chapéu declara, tirados da config do humano (o `rea` traz
  frida, gdb e adb: o recorte é a fronteira), e o `hat_init_facts` já compara o declarado com o visto.
  Fonte: grill da 3.3d do `dotp-remake` (2026-10-21) — descoberto por `sdd-plan` (relay) no `dotp-remake` (2026-10-21)

- [ ] **O remédio do `qa: skipped` refutado apaga, com o handoff, os achados fora de escopo dele** —
  `agents/sdd-qa.md:79` (`delete this handoff`) — o `git rm` do `30-handoff-qa.md` tira da árvore a seção
  "Achados fora de escopo", e o achado do kit que só existia ali (o item acima) ficou só no histórico do alvo:
  o humano seguiu a receita no `magic_tutor` (`74c5610`) e só o achou na retro da sessão. Direção: o passo 4
  manda levar antes os achados do kit ao `TODO.md` do kit, ou o runner os colhe antes do `git rm`.
  — descoberto pela retro do `sdd` no `20261103-perfil-por-tipo` do `magic_tutor` (2026-11-03)

- [ ] **A prova do adaptador Codex requer `tomllib`** —
  `tests/check-codex-adapter.py:9` (`tomllib`) — sem esse módulo, a suíte falha antes de executar as asserções.
  O README declara Python 3.9+, e a biblioteca padrão passou a incluir `tomllib` no Python 3.11.
  Direção: alinhar o requisito da suíte ou executar o sensor na versão mínima documentada.
  Fonte: `docs/handoffs/20261127-sdd-worker-headless/20-handoff-exec.md`
  — descoberto por `sdd-executor` na missão `20261127-sdd-worker-headless` (2026-12-03)

### Saída humana e cosmética

### Comentário e registro

- [ ] **O boot do handoff de EXEC pede o Check arquivado de R19** —
  `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md:174` (`linha R19 do checkpoint`)
  A instrução exige quatro marcas removidas e o índice ainda descreve a tabela anterior.
  Direção: apontar o boot para R20 e identificar a receita de R19 como histórica. RESOLVED by ddfb910a
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r20.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **A contagem da varredura de credenciais da r15 carece do resultado bruto** —
  `docs/handoffs/20261130-sdd-delta-checks/40-review-r15.md:64` (`Regex e Gitleaks`)
  O relatório informa os zeros, mas a saída da medição não está vinculada.
  Direção: vincular a saída da varredura original quando estiver disponível.
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r16.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **O TL;DR de R12 generaliza a seleção da tabela externa** —
  `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md:18` (`R12 preserva o parágrafo citado`)
  A garantia abrange exemplos de tabela externa para os quais o leitor omite R3.
  Direção: explicitar os controles medidos no EXEC. RESOLVED by fe09c95a
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r12.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-09)

- [ ] **O handoff de R11 generaliza o controle de parágrafo citado** —
  `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md:95` (`A citação com parágrafo aberto conserva`) —
  A garantia inclui a continuação recuada que o leitor interpreta como fim do parágrafo.
  Direção: citar o controle de uma linha medido pelo EXEC. RESOLVED by ddfb910a
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r11.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-08)

- [ ] **O TL;DR do EXEC generaliza a fronteira de lista medida em R9** —
  `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md:18` (`R9 mantém a leitura de R3`) —
  A garantia anunciada inclui o parágrafo de lista que ainda produz R3.
  Direção: descrever os contrastes realmente medidos em R9. RESOLVED by 07c3f32d
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r9.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-08)

- [ ] **O exemplo da REVIEW omite a escolha de replay integral** —
  `agents/sdd-reviewer.md:70` (`--review "$mission"`) — a receita usa seleção até quando há insumo incerto.
  Direção: explicitar o replay integral quando a declaração não pode ser confirmada. RESOLVED by ddfb910a
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r1.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-07)

- [ ] **A seção REVIEW do manual manda repetir a suíte com prova válida** —
  `docs/pipeline.md:468` (`When proof is missing`) — a seção do worker permite aproveitar a execução do produtor.
  Direção: verificar a prova e executar a suíte integral quando ela faltar. RESOLVED by ddfb910a
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/40-review-r1.md`
  — descoberto por `sdd-reviewer` na missão `20261130-sdd-delta-checks` (2026-12-07)

- [ ] **O handoff de R8 da L5b não vincula a saída das sabotagens aos resultados** —
  `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md:88`
  (`sabotagens do leitor`) — a contagem resume o resultado, mas não aponta a saída de cada mutante e controle.
  Direção: guardar os resultados por caso e vincular o comando, seu SHA, rc e saída ao resumo do handoff.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/40-review-r6.md`
  — descoberto por `sdd-reviewer` na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-27)
  RECURRED 1: sdd_agents/20261130-sdd-delta-checks (2026-12-07)

- [ ] **O manual do pipeline acumula o guia completo do worker** — `docs/pipeline.md:2044` (`The worker`) —
  A seção do worker tem 507 linhas. Consultar só os verbos ou a prontidão de merge exige navegar pelo manual inteiro.
  Direção: extrair a seção para um guia do worker, manter um link no índice e verificar os links para os headings.
  Fonte: `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/45-docs.md`
  — descoberto por `sdd-docs` na missão `20261126-l5b-o-worker-e-os-verbos-dele` (2026-11-28)
  RECURRED 3: sdd_agents/20261126-l5c-o-runner-as-notas-e-o-turno (2026-11-30); sdd_agents/20261127-sdd-worker-headless (2026-12-04); sdd_agents/20261130-sdd-delta-checks (2026-12-09)

- [ ] **Documentar as quatro verificações da retro do worker Codex** —
  `commands/sdd-worker.md:488` (`before pushing`) — o piloto de j0ruge/skills#12 mostrou quatro lacunas.
  Em revisão pontual, `--max-phases 1` saiu 0 com REVIEW em B. Ler o veredito de `sdd why <missão> REVIEW`.
  No executor, fixtures Git do alvo herdaram `GIT_DIR` e `GIT_WORK_TREE`. Isolar o subprocesso, além do escopo da #226.
  Antes do PR, checar `TODO_FILE` sem baseline após DOCS e reancorar as referências movidas pela missão.
  Antes de devolver um Check ao executor, conferir o esperado da célula com os controles da reprodução.
  Atualizar `commands/sdd-worker.md` e `skills/sdd-worker/CHANGELOG.md` em modo lean.
  — descoberto por `worker` no piloto de j0ruge/skills#12 (2026-11-26)

### Idioma

### Custo e escala

- [ ] **A rodada delta reexecuta todos os Checks já verdes** — `agents/sdd-reviewer.md:47` (`Run the review`) —
  Na L5c, a REVIEW integral levou 20min43s e a delta 44min23s. Na segunda, a suíte levou 1.244 s e os 10 Checks
  levaram 1.298 s. Direção: reaproveitar provas verdes e medir os Checks executados. RESOLVED by 411541b2
  Fonte: `docs/handoffs/20261130-sdd-delta-checks/01-plano.md`
  — descoberto por `sdd-worker` na avaliação da L5c (2026-11-30)

- [ ] **Um incremento que roda por quase 1 h não cabe no `sdd-executor`, que não tem `Monitor`** —
  `agents/sdd-executor.md:7` (`disallowedTools`) — a fronteira do chapéu
  (`docs/superpowers/specs/2026-09-03-a-fronteira-do-chapeu-design.md`) tira o `Monitor` e o `ScheduleWakeup` do
  executor, e o Bash em primeiro plano para em 10 min. No `magic_tutor` (missão `20261021-dica-mais-rapida`), o I8 a
  I10 eram a bancada real (7 rodadas do coach, de 45 min a 1 h em segundo plano), e a sessão do relay os rodou à mão
  ("rodados pela sessão do relay", `checkpoint-notas.md`). Direção: o `/sdd-plan` marca como do operador o
  incremento cujo comando passa de 10 min, com o comando e o critério no plano, e o runner não o entrega ao executor.
  — descoberto pelo relay da missão `20261021-dica-mais-rapida` do `magic_tutor` (2026-10-21)

- [ ] **Um `sdd run` retomado sobre um handoff que já diz `status: blocked` compra uma sessão antes de parar** —
  `bin/sdd:10632` (`handoff_blocked_escalation`) — as duas portas do laço do `cmd_run` ficam depois do `run_phase`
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

- [ ] **O revisor não tem destino para o LOW que não move a nota** — `agents/sdd-reviewer.md:157`
  (`MEDIUM/LOW, cheap`) — a tabela manda todo MEDIUM/LOW barato para um `R<n>` de lote, mas a escala do
  `codereview` dá A com "minor MEDIUM/LOW", e as rodadas deixam o LOW no relatório com motivo escrito: na
  `20261028-whf-162-jdb-na-descricao` do `warehouse_explorer_web`, 11 LOW na r1, 2 na r2 e 6 na r3, e o gate
  passou na r3. Seguir a tabela compra uma EXEC que não muda nota; não seguir a contraria. Direção: uma linha
  "LOW sem efeito na nota → fica no relatório, com motivo", decidida junto da régua do `CONTEXT.md:140`.
  — descoberto pela retro do `codereview` na r3 da `20261028-whf-162-jdb-na-descricao` (2026-10-30)
  RECURRED 1: sdd_agents/20261117-o-worker-orquestrador (2026-11-18)

- [ ] **O `failure-modes.md` só conhece o `blocked` da suíte vermelha, e não o da parada que o plano manda** —
  `docs/failure-modes.md:161` (`found the suite red`) — a seção diz que a linha para "sem abrir sessão", porque a
  suíte de um incremento anterior ficou vermelha. Na 7b1 do `dotp-remake` o executor parou o I3 depois de uma
  sessão, num portão fora da faixa, e a decisão era do dono (o I8 parou do mesmo jeito); na 7c, o I9 parou no
  "Quando parar" do plano. O conserto verificado: a decisão no `01-plano.md` aprovado, o incremento em `pending`,
  um commit (`34738a8`, `b9fb061`) e o `sdd run`. Direção: a seção ganha essa causa, o sintoma e esse conserto.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-17)
  RECURRED 1: dotp-remake/20261118-plano-7-c-o-hud-e-a-pilha (2026-11-20)

- [ ] **O `--budget-override` não aparece no `sdd run --help`, e quem o ensina é o `BLOCKED` do teto** —
  `bin/sdd:13800` (`--max-phases <N>`) — as opções do `run` na ajuda são `--dry-run`, `--phase` e `--max-phases`;
  a opção é lida no `cmd_run` (`:9647`) e no `cmd_retry` (`:10367`), e só o motivo do teto a nomeia (`:6118`),
  depois de a linha parar. Na 7b1 e na 7b2 do `dotp-remake` o teto de US$ 150 parou a run antes do PR, e o relance
  saiu dessa mensagem e do `docs/pipeline.md:1211`. Medido na `origin/main` `336640e`. Direção: a ajuda do `run`
  e a do `retry` listam `--budget-override`, com a nota de intervenção que ele escreve.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **O leitor D22 do aceite tira da conta, calado, o `- answer:` que leva nota depois do parêntese** —
  `commands/sdd-plan.md:296` (`N (recommended) of M`) — o `awk` casa só a linha inteira (`\)$`), e a linha
  `- answer: (recommended) — nota` some do `N` e do `M`. Na 7b2 do `dotp-remake`, 8 das 10 respostas tinham nota
  na mesma linha e a conta deu `2 (recommended) of 2`; com as notas numa linha `Revisão:` embaixo, `10 of 10`. A
  regra do planner (`agents/sdd-planner.md:59`) proíbe nota dentro do parêntese, não depois. Direção: o leitor
  conta toda linha `- answer:` da seção e nomeia a que não tem a forma inteira; o planner proíbe texto depois.
  — descoberto pelo relay na missão `20261117-plano-7-b2-o-selo-e-o-combate` do `dotp-remake` (2026-11-18)

- [ ] **O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo** —
  `bin/sdd:2477` (`cell == "n/a"`) — o gate rejeita texto adicional na célula de status, e nada diz como marcar o `⛔`
  já aplicado. Na 7b1 do `dotp-remake` o relay aplicou o texto (`756d51b`) e escreveu `⛔ → aplicado em 756d51b`;
  a run, ainda viva depois do PR, leu a célula como pendente, abriu uma DOCS de US$ 1,23 e a trocou por `✅` com o
  hash (`9c373d2`). Direção: a linha `- [ ] ⛔` do corpo do PR (`agents/sdd-publisher.md:79`) e o
  `docs/pipeline.md:510` dizem que o `⛔` aplicado vira `✅` com o hash do commit.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **A run segue viva depois de abrir o PR e rederiva tudo, e quem mexe no worktree antes do `rc` colide** —
  `bin/sdd:11031` (`derive_phase`) — o PR é a última fase, mas o laço volta à derivação, que roda o `TEST_CMD` nos
  gates e reabre a fase cujo artefato mudou. Na 7b1 do `dotp-remake` o PR abriu às 06:04, o relay commitou às
  06:06, a DOCS rodou de novo e o `rc=0` saiu às 06:21; na 7b2, 5,5 min de derivação depois do PR. O `ok gate PR`
  não avisa que a run continua. Direção: depois do `gate_PR`, uma linha diz que a run ainda deriva e manda esperar
  o `rc`, e o `docs/failure-modes.md` ensina o mesmo; ou a run sai no `gate_PR` sem rederivar.
  — descoberto pelo relay da missão `20261117-plano-7-b1-a-mesa-cheia` do `dotp-remake` (2026-11-18)

- [ ] **O teto da missão não soma a sessão que o ambiente matou junto com o runner** —
  `bin/sdd:6968` (`mission_cost_usd`) — a soma lê o `cost_usd=` das linhas do journal, e a linha da sessão só é
  escrita quando ela volta (`:5698`): morta junto com a run, não há linha, e sem `result` o custo vira `?`, que
  conta zero (`:5642`). Na 7b2 do `dotp-remake` a `5c6a936f` morreu no corte de luz, e 90,21 + 64,82 deram os
  155,03 do teto; na 7c a `159ca22a` (115 mensagens, 32,7 M de cache-read; a `5e44e390` leu 31,2 M e custou
  US$ 12,40) não tem linha. Direção: o `config/schema.md:294` declara o furo, e o `LEFTOVER` avisa o gasto órfão.
  — descoberto pelo relay da missão `20261117-plano-7-b2-o-selo-e-o-combate` do `dotp-remake` (2026-11-19)
  RECURRED 1: dotp-remake/20261118-plano-7-c-o-hud-e-a-pilha (2026-11-20)

- [ ] **O `failure-modes.md` solta a run com `setsid nohup`, e assim ela segue filha da tarefa que o host mata** —
  `docs/failure-modes.md:835` (`setsid nohup`) — sem `-f`, o `setsid` de um shell sem job control fica no mesmo
  PID, filho do shell (medido: com `-w` o `PPID` é o shell; com `-f`, um pai fora dele). Na 7c do `dotp-remake`, o
  `setsid -w nohup sdd run …` numa tarefa de fundo do Claude Code morreu no corte de memória com a sessão ociosa:
  `run-2.log` sem `rc=`, a `159ca22a` (I6) aberta, 47 entradas sujas. `git stash -u` e o relance por `setsid -f`
  passaram pelo corte das 02:05; na 7b2, depois do corte de luz, tree limpo e relance bastaram. Direção: a seção
  dá o `setsid -f` e diz o que fazer com o incremento pela metade (o boot o nomeia, ou `git stash -u`).
  — descoberto pelo relay da missão `20261118-plano-7-c-o-hud-e-a-pilha` do `dotp-remake` (2026-11-20)

- [ ] **Sem pasta de missão, o passo 1 do `/sdd-plan` lê corrida de qualquer repo como dona do checkout** —
  `commands/sdd-plan.md:31` (`pgrep -af '[b]in/sdd run'`) — o `pgrep` casa todo `sdd run` da máquina, e a saída
  "outro comando segura o checkout" fala de "a live `sdd run` of this repository": um alvo alheio rodando manda o
  relay cortar um worktree que não precisava. Falha para o lado seguro, mas custa uma pergunta e um worktree.
  Direção: casar o pid com este repo (o `cwd` em `/proc/<pid>/cwd`), ou mostrar a linha ao humano e deixá-lo decidir.
  Fonte: `docs/handoffs/20261120-l2-o-sdd-plan-e-o-planner/40-review-r1.md`
  — descoberto por `sdd-reviewer` na r1 da missão `20261120-l2-o-sdd-plan-e-o-planner` (2026-11-20)

- [ ] **O `sdd approve` com o `branch:` no placeholder commita onde a TICKET não corta** — `bin/sdd:7406`
  (`warn_if_on_base_branch`) — com `JIRA_ENABLED=true` e o `branch:` vazio ou `<...>`, o approve commita a pasta e
  o `adr:` no branch atual e só avisa quando ele é o `DEFAULT_BRANCH`. A skill `ticket` faz `checkout` e `pull` da
  base e corta dali: fora dela o plano não chega ao branch da missão, e o `checkout` tira a pasta da árvore da
  TICKET (reproduzido num repo de rascunho na r5). O aviso cala no único caso que perde o plano. Direção: com o
  placeholder, avisar fora da base e calar nela, um caso de cada lado no bloco 3c do `check-gates.sh`. Vizinho
  do item do `sdd run` que diz commitar na base: a mesma função, e o `cmd_run` cala nela.
  — descoberto pela r5 da REVIEW do worker na missão `20261120-l2-o-sdd-plan-e-o-planner` (2026-11-21)

- [ ] **O `/sdd-plan` manda dizer ao humano o id do planner, e o harness proíbe citá-lo na resposta** —
  `commands/sdd-plan.md:195` (`planner agent`) — o resultado do `Agent` no Claude Code manda não citar o id
  numa resposta ao usuário. O relay do L5 (2026-11-21 18:11) seguiu o harness e gravou o id num arquivo do
  scratchpad, que o handoff dele aponta; a retomada pelo id noutra sessão já está medida (3.2c do
  `dotp-remake`). Quem segue o comando expõe o id, e quem segue o harness perde o grill se a sessão cai sem
  handoff. Direção: o relay grava o id em disco (o handoff dele, ou a linha do diário da campanha) e diz ao
  humano onde está, nunca o id na resposta.
  — descoberto pela sessão orquestradora na campanha `20261117-zerar-as-issues` (2026-11-21)
  RECURRED 2: curso-ddd/relay-do-sdd-plan (2026-11-23); expiry_guardian/20261124 (2026-11-24)

- [ ] **Num projeto novo, o `/sdd-plan` para na árvore suja que o próprio `sdd install` deixou** —
  `commands/sdd-plan.md:43` (`A dirty tree with no command`) — a receita do `docs/plan-only.md` e o
  "Next: $ /sdd-plan" do `sdd-link-agents` levam direto ao passo 1, e o `git status --porcelain` logo depois
  da instalação já mostra `?? .gitignore`, `?? .sdd/` e `?? TODO.md`. A saída da árvore suja manda parar e
  perguntar a base, por caminhos que o kit acabou de criar. Direção: a receita commita a instalação antes do
  `/sdd-plan`, ou o passo 1 reconhece esses três caminhos e diz isso ao humano numa linha.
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
  `agents/sdd-planner.md:237` (`Self-containment test`) — o planner que leu a conversa inteira não é sessão nova.
  A evidência de c dizia "o aceite do `/sdd-plan` o refaz", e o aceite (`commands/sdd-plan.md:259`) só mede,
  renderiza e pergunta. Um teste independente (sessão nova, só leitura) achou 5 pontos de adivinhar e 2
  contradições, um deles uma variável sem padrão que gravava o commit do repo errado com rc 0. Direção: o hat
  recusa ✅ em c sem sessão independente, ou o aceite a despacha antes da pergunta YES/NO.
  — descoberto pelo relay da missão `20261123-curso-ddd-l1-base-e-aulas-1-4` do `curso-ddd` (2026-11-23)

- [ ] **Um fato de outro repositório no "Contexto verificado" é medido pelo topo do ramo, que anda sozinho** —
  `agents/sdd-planner.md:116` (`beside every count`) — `git -C <loja> log --oneline -1 main` → `fd39d62` provava
  um merge no `main` de outro repo. Um commit do relay lá, durante o aceite, mudou a saída com o fato intacto, e
  a regra do commit do relay (`commands/sdd-plan.md:163`) só cobre o repo alvo. Corrigido no plano por
  `merge-base --is-ancestor fd39d62 main; echo $?` → `0`. Direção: fato de outro repo se mede pelo próprio fato
  (ancestral, `grep` no arquivo), nunca pelo topo de um ramo.
  — descoberto pelo relay da missão `20261123-curso-ddd-l1-base-e-aulas-1-4` do `curso-ddd` (2026-11-23)

- [ ] **No alvo, o checkout da campanha é o da missão, e uma linha do journal durante o run para a fase** —
  `commands/sdd-worker.md:103` (`journal.md`) — o passo 5 só proíbe o journal no checkout do kit, e a seção do
  worktree (linha 122) supõe a missão fora do checkout da campanha. No `curso-ddd` os dois são o mesmo, no ramo da
  missão. Medido numa fixture com o `hat_guard_check` (`bin/sdd:5106`): uma linha nova num journal limpo durante a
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
  `bin/sdd:6660` (`rev-list --count`) — o `kit_stale_check` conta `HEAD..origin/<def>` e diz "every phase runs
  the older runner, hats and templates". Medido no checkout do kit em 2026-11-23: 6 commits atrás, e o diff deles
  só toca `TODO.md` e `tests/health-baseline.txt` (0 caminhos de `bin agents templates config`). O
  `KIT_BEHAVIOR_PATHS` (`bin/sdd:4534`) já separa o que uma fase executa. Direção: o aviso conta só os commits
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
  `--name sdd-<missão>-<fase>` (`claude --help`: `-n, --name`) no `claude -p` (`bin/sdd:5924`), ainda não medido.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-23)

- [ ] **O ato `pr` do worker não diz que o `gh pr edit` falha, e o aviso mora só no chapéu do publisher** —
  `commands/sdd-worker.md:502` (`grill answers`) — o ato manda pôr no corpo do PR as respostas do grill e os bots
  que não revisaram, sem dizer como. O `agents/sdd-publisher.md:100` manda o `gh api -X PATCH`, com o corpo num
  arquivo, e proíbe o `gh pr edit`, que falha no gh 2.45; o worker não lê esse chapéu. Medido no PR
  j0ruge/curso-ddd#1, gh 2.45.0: o `gh pr edit 1 --body-file …` saiu rc 1 com `GraphQL: Projects (classic) is being
  deprecated …`, e o corpo ficou como estava; o `gh api -X PATCH` saiu rc 0, com as duas seções no corpo.
  Direção: o ato `pr` cita a mesma chamada REST.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-24)

- [ ] **Sob merge delegado, o run diz que só falta o merge com a REVIEW em B, e o `pr-ready` recusa** —
  `bin/sdd:11078` (`pipeline complete`) — a spec do merge delegado (§1 e M5) diz que o piso B do
  `REVIEW_PROSE_CRITERIA` não basta ao dono e que a régua é do alvo, mas nada a configura: o `curso-ddd` ficou
  com o `REVIEW_PROSE_MIN_GRADE="B"` do starter. A r3 deu Documentation B, o `gate_REVIEW` passou, e o run disse
  `only the merge is left`; o dono pediu o merge, o `pr-ready` deu `not-ready review: … every row must read A`
  (rc 1), e o ato `review` fez a r4 com o PR aberto, como na 5a do M5. Direção: o `allows run` avisa no nível
  `merge` com o piso abaixo de A no worktree da missão, e o fim do run nomeia o próximo ato do worker.
  — descoberto pela sessão orquestradora na campanha `20261123-curso-ddd` do `curso-ddd` (2026-11-24)

- [ ] **Os logs de sessão só existem no checkout da corrida, e o `sdd census` de outro checkout responde vazio** —
  `bin/sdd:1134` (`log_dir`) — a missão rodada num worktree ligado (ADR 0016 §2, ADR 0022 §7) deixa os streams
  só no `.sdd/logs/` dele, ignorado, e o `git worktree remove` os apaga sem aviso (5 worktrees, 278 arquivos).
  Do principal, `sdd census 20261112-as-reincidentes-primeiro` dá o cabeçalho e o boot bill, nenhuma fase, rc 0,
  sem dizer que a pasta não existe; o `e2e_red_history` do `gate_QA` também só lê o checkout atual. Direção: o
  census avisa a pasta ausente; o desenho maior leva o log ao diretório comum do git, como o carimbo (ADR 0021).
  — descoberto na limpeza dos worktrees da campanha `20261117-zerar-as-issues` (2026-11-24)

- [ ] **O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test`** — `bin/sdd:6800`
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


- [ ] **Duas alocações concorrentes de ADR reservam o mesmo número em worktrees distintos** —
  `bin/sdd:10037` (`adr_next_id`) — duas chamadas reais sincronizadas após a leitura do máximo
  reservaram 0001 com rc 0 em ambos os worktrees. A exclusividade por caminho não serializa a
  escolha do número entre checkouts. Direção: desenhar uma reserva compartilhada por ID.
  Fonte: `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/40-review-r1.md`
  — descoberto por `sdd-reviewer` na missão `20261121-l5-saida-humana-e-contrato-do-runner` (2026-11-26)

- [ ] **O Check I18 do L5 conta resoluções de fora da missão** —
  `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/checkpoint.md:68` (`Fecho`) —
  a contagem global mudou de 17 para 18 com o conserto da ajuda, sem alterar os 17 hashes planejados.
  Direção: em checagens de fecho, comparar os títulos previstos e os hashes, sem somar resoluções alheias.
  Fonte: `docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner/40-review-r5.md`
  — descoberto por `sdd-reviewer` na missão `20261121-l5-saida-humana-e-contrato-do-runner` (2026-11-26)

- [ ] **O teste de autocontenção lê "só os três arquivos", e a sessão nova acusa o que o kit já garante** —
  `agents/sdd-planner.md:241` (`reading **only**`) — a fase EXEC abre com `--agent sdd-executor` (`bin/sdd:6097`),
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
  `bin/sdd:14568` (`rev-list --merges`) — um merge da base depois da última rodada dá `full — merge <sha> entered
  after <rodada>`. Em j0ruge/dotp-remake#72 (`1d232a3c`), a rodada inteira leria 70 arquivos e 5814 linhas, e o
  delta da r3 ao head, 35 e 1520. O código da base já passou pela revisão do PR dele, e o `pr-ready` não exige a
  rodada inteira; o worker escolheu o delta contra o verbo, sem rastro no artefato. Direção: dar
  `base=<reviewed_head>` com a junção como foco (`git show --remerge-diff <merge>`), ou registrar a escolha na rodada.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)

- [ ] **O `review-findings` lê o "sem cota" do Copilot como achado, e o `pr-ready` espera uma disposição** —
  `bin/sdd-worker:1728` (`no findings`) — só o corpo vazio, `lgtm`, `looks good`, `thanks`, `no findings`,
  `approved` e `aprovado` passam por informativos. "Copilot was unable to review this pull request because the user
  who requested the review has insufficient remaining quota" deu `"finding":true` em j0ruge/dotp-remake#72, e cada
  rodada precisou de uma linha `review-disposition` para ele. Sem cota, isso volta em todo PR da conta. Direção:
  reconhecer o aviso de bot que não revisou (cota, plano, limite) como informativo, com a mensagem exata num teste.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)

- [ ] **O `pr-ready` responde `ready` com linhas `⛔` do `45-docs.md` ainda sem aplicar** — `bin/sdd-worker:2259`
  (`cmd_pr_ready`) — a DOCS deixa o texto proposto para o humano aplicar no PR (`agents/sdd-docs.md:114`), e o
  corpo do PR diz "aplicar antes do merge". Em j0ruge/dotp-remake#72, o `pr-ready` deu `ready 4784cb01` com três
  `⛔` pendentes; o worker perguntou ao dono, que mandou aplicá-los no pós-merge. Nenhum item do `pr-ready`, do ato
  `merge` ou do `postmerge` nomeia essas linhas. Direção: o `pr-ready` nomear o `⛔` sem prova de aplicação, ou o
  `postmerge` levá-lo por regra escrita.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)

- [ ] **O `check-todo.sh --baseline` aceita a troca do título de um item aberto** — `tests/check-todo.sh:125`
  (`--baseline`) — o título é a chave do espelho de issues (`templates/todo.pt-BR.md`), e a troca solta a issue do
  item. Em j0ruge/sdd_agents#546, o `900dbb2e` trocou o título do item do `$N`, e o `--check TODO.md --baseline
  origin/main` deu 0 violação nova; a sessão viu o efeito ao ler o template, e o `7a0a8f42` voltou o título.
  Direção: sob `--baseline`, listar os títulos abertos da base que sumiram, para o autor confirmar que o item fechou.
  — descoberto pela sessão orquestradora na campanha `20261203-som-do-dotp-2014` do dotp-remake (2026-12-03)
- [ ] **O argumento do `/sdd-worker` reescreve os `$N` dos blocos bash** — `commands/sdd-worker.md:515`
  (`publish_grill`) — o Claude Code troca `$0`…`$9` do texto do comando pelas palavras do argumento. Com
  `/sdd-worker mudo full — seguir …`, `local mission="$1" pr="$2"` chegou como `mission="full" pr="—"`, o
  `$0` do `awk` de `:446` virou `mudo`, e o `"${4:-}"` de `:683` passou intacto. Copiado como veio, o bloco
  recusa toda entrada ou age sobre o PR errado. Direção: `${1}` nos blocos, `$(0)` no `awk` e um teste que
  renderize o comando com argumento. Sessão Claude Code da M4 do `expiry_guardian` — found by `Claude` (2026-12-07)
- [ ] **Campanha em Codex acumula cópias de agente defasadas sem aviso** — `bin/sdd:8176` (`PHASE_ENGINE`)
  — o check `agent … stale` do preflight só roda com `PHASE_ENGINE=claude`, e no Codex o runner lê
  `$SDD_HOME/agents/<hat>.md`. No `expiry_guardian`, seis cópias de `.claude/agents/` ficaram atrás do kit
  `0ad6113e` e só apareceram ao passar a campanha a `harness: claude` (PR #26 de lá). O worker também não tem
  roteiro da troca: harness, `exec_model`, `allow_unknown_cost`, `PHASE_ENGINE`, reassinatura e cópias.
  Direção: avisar cópia defasada nos dois engines e um passo de troca de harness no `commands/sdd-worker.md`
  — found by `Claude` (2026-12-07)
- [ ] **O `budget` esconde as sessões Codex sem custo depois da troca de harness** — `bin/sdd-worker:1049`
  (`campaign known`) — a linha `billing — … unknown session(s)` só sai com `harness = codex`. Ao passar a
  campanha `20261203-m4-interface` do `expiry_guardian` a `claude`, as 39 sessões do L1, com custo `null`,
  sumiram da saída, que ficou em `campaign US$ 0.00 of 550.00`. Direção: listar as sessões de custo
  desconhecido da campanha qualquer que seja o harness atual — found by `Claude` (2026-12-07)
- [ ] **O planner não diz onde o Claude lê o Ponytail original** — `agents/sdd-planner.md:159`
  (`DietrichGebert/ponytail`) — o §4 só dá o caminho do Codex. Numa sessão Claude Code não existe
  `~/.claude/skills/ponytail`, e o planner do L2 da M4 do `expiry_guardian` leu a cópia do Codex, conferida
  byte a byte com o `skills/ponytail/SKILL.md` do upstream (`ebd8654c2c`) por `gh api`. Direção: nomear o
  caminho do Claude e o modo de conferir a cópia contra o upstream — found by `Claude` (2026-12-07)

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
