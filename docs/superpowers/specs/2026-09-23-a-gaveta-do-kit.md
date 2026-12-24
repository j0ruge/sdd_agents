# A gaveta do kit — tudo o que está planejado e parado, num lugar só (2026-09-23)

> **Por que este arquivo existe.** Até hoje os planos parados do kit moravam fora do repo:
> em `~/.claude/plans/` (sem versionamento) e num branch local nunca empurrado
> (`docs/worker-roadmap`, com o spec do worker). Uma troca de máquina ou uma limpeza do `$HOME`
> os levaria. Regra daqui em diante: **plano de kit mora em `docs/superpowers/specs/`**, e este
> índice é atualizado no mesmo commit em que uma frente anda, fecha ou nasce.
>
> O estado de cada frente foi levantado em 2026-09-23 a partir de artefato (commit na `main`, PR
> mergeado, issue fechada), não do título do plano. Onde há número, a fonte está ao lado.

## Índice

| # | Frente | Estado | Próximo passo | Espera por |
|---|---|---|---|---|
| F1 | Custo do catálogo de mutação | PR #59 mergeado (`d0ac22d`); P2(a) feito em 2026-09-25 (assassino primeiro, amostra 389 → 171 s, `sdd health` 1h27 → ~38–40 min); P2(b) **FEITO**, PR #170 mergeado (`31dfd43`; o sensor para no primeiro FAIL, [spec](2026-09-25-o-sensor-para-no-primeiro-fail-design.md), amostra 1328,7 → 571 s, `sdd health` 37 min 42 s → **~18 min**, carimbo 406/406 válido na `main`); P1, P3, P4 abertos | E6 do #170 **feito** em 2026-09-26 (espelho 82 ↔ 82, #144 fechada, PR #171; [handoff](../plans/2026-09-25-depois-do-170-handoff.md)). O P3 **ficou fora** da carona (`20260926-a-carona-antes-do-congelamento`, decisão 6 do grill): é pré-requisito do próximo aumento de paralelismo, que não acontece com o kit congelado | o descongelamento do kit, no merge do PR #302 (F3) |
| F2 | Faxina pós-#57 | **fechada** pela missão `20260926-a-carona-antes-do-congelamento` (I7; o yokoten da crase no I1) | nada | — |
| F3 | T3 e a janela do juiz | janela 1 **fechada**: veredito `melhorou` sobre `4fd0f31` (PR #175, `3d350ed`). Dos 8 achados, 5 foram consertados na missão `20260928-os-achados-da-janela` (3, 4, 6, 7 e 8; PR #176) e 3 foram para o `TODO.md` (1, 2 e 5). Janela 2 **fechada sem veredito** em 2026-09-30: `indeterminado` sobre `6323c6f`, porque o PR #184 (só `TODO.md` + catraca) cunhou um `kit_sha` novo e deixou as 3 missões de `5b98087` em `previous` (`window_missions_stranded: 3`); o achado está no `TODO.md`. Janela 3 (aberta no merge do PR #185, missão `20260930-a-sub-etapa-que-andou`) **abandonada por decisão humana em 2026-10-01, sem veredito**: o kit descongela para a missão `20261001-a-janela-nao-se-parte` (ADR 0014), que conserta a causa — o eixo passa a agrupar pelo último commit de comportamento (`kit_rev`, de `bin agents templates config`) e a chave do carimbo deixa a catraca de fora, então um PR só de `TODO.md` deixa de partir a janela e de matar o carimbo. **A janela 4 abre no primeiro carimbo de alvo após o merge desta missão**. Ela partiu com os lotes 1–5, que mudaram o runner sem juiz (`./bin/sdd kaizen --series` em 2026-10-08: última fatia em `94123a4`, 1 missão, `window_broken: true`). **O kit congelou no merge do lote 6** (`20261008-lote-6-as-quatro-que-faltam`, decisão 6). Janela do lote 6 **fechada** em 2026-10-12: veredito `melhorou` sobre `0270727` (`sdd kaizen` de um worktree ligado; 5 missões do `sales_quote`, `advance_rate` 0,91 → 0,98, o `kit-touched` some da fatia), e o plano nascido foi replanejado com o humano como o lote 7 (`20261012-a-rota-da-qa`, ADR 0018). O kit descongelou no merge do veredito; o lote 7 foi executado num worktree ligado, e **O kit congelou no merge do lote 7** (D11 daquela missão); o lote 8 (`20261015-lote-8-a-leva-que-nao-parte-a-janela`) levou só `tests/` e `commands/`, sem partir a janela, e o lote 9 (`20261016-lote-9-o-papel-de-cada-palavra`) levou os três itens de `tests/` (#269, #270, #272), também sem partir, e o lote 10 (`20261016-lote-10-as-cinco-livres`) levou as cinco livres de `tests/` e `commands/` (#278, #280 e #281 consertados; #277 e #279 decididos sem conserto), também sem partir (`kaizen --series` em 2026-10-16 às 20:01: `bad6168`, `missions: 1`); a janela do lote 7 **fechou** em 2026-10-20 com veredito `melhorou` sobre `bad6168` (`sdd kaizen` de um worktree ligado; 4 missões de 3 repos, guarda `sufficient: true`; o veredito está em `docs/handoffs/20261020-a-sessao-le-o-que-o-boot-manda/05-verdict.md`), e a triagem leu os 26 itens abertos sem tirar nenhum | o kit descongelou no merge do PR #302 (`45a16a6`, 2026-10-20); o plano nascido é a F9; a T3 se desfez em 2026-10-04 (§ F3) | a próxima janela, que abre no merge da F9 |
| F4 | Portabilidade para outros repos | sem pendência de código: lacunas 2 e 3 **consertadas** na missão `20260926-a-carona-antes-do-congelamento` (I5, I6), 4 e 5 no `TODO.md` (I7), 6 declarada no ADR 0007 | a prova num 2º alvo, que conta para a próxima janela do juiz | nada desde o veredito (F3, PR #175) |
| F5 | Issues avulsas #50–#53 | #53 fechada; #50, #51 e #52 consertadas na missão `20260926-a-carona-antes-do-congelamento` (I1–I4) | as três fecham com o merge do PR | — |
| F6 | O worker (W1–W7) | **construído e mergeado em 2026-11-19** (PR #414, merge `57c6d2f`), por decisão do dono de 2026-11-17: a [ADR 0022](../../adr/0022-the-worker-is-a-session-orchestrator.md) faz do worker uma sessão que orquestra uma campanha, sob uma delegação assinada de cinco níveis, revisa D1, D2 e D5 do roadmap e deixa a forma do tick de lado; a missão `20261117-o-worker-orquestrador` construiu `bin/sdd-worker`, `commands/sdd-worker.md` e a campanha do kit (`docs/superpowers/campaigns/20261117-zerar-as-issues/`; delegação `pr` só do L1 assinada em 2026-11-19 15:15). O piloto, o L1 (`20261117-l1-a-prosa-do-chapeu`), rodou por `sdd run` no worktree ligado em 2026-11-19: 13 sessões e US$ 17,82 até a REVIEW r2, 15 e US$ 20,22 com a DOCS e a PR, nenhuma parada; o PR #446 entrou por merge commit em `91a7524` (entrada no `KAIZEN_LOG.md`). A coleta de campo segue ([caderno](2026-10-09-o-worker-caderno-de-campo.md), [linha de base](2026-10-09-o-worker-linha-de-base.md), [merge delegado](2026-11-16-o-worker-merge-delegado.md)) | o L1b (`20261119-l1b-a-rodada-delta`, [ADR 0023](../../adr/0023-the-next-round-reviews-the-delta.md): a rodada grava o `reviewed_head:` e a seguinte revisa só o delta) entrou pelo PR #452 (`079bc39`); o L2 (`20261120-l2-o-sdd-plan-e-o-planner`, o `/sdd-plan` e o planner, EXEC em `xhigh`) entrou pelo PR #456 (`6198b68`) e o chore dele pelo #457 (`a0004df`); a EXEC volta a `medium` (veredito no `KAIZEN_LOG.md`); o L3 (`20261121-l3-gates-do-fim-da-linha`, os gates do fim da linha, [ADR 0024](../../adr/0024-the-end-of-line-gates-read-the-head-they-check.md)) rodou até a DOCS em 2026-11-21: 13 sessões até a REVIEW r2, US$ 34,11, nenhuma parada (entrada no `KAIZEN_LOG.md`, ao lado do L1 e do L2), e entrou pelo PR #458 por merge commit em `86e16c0` (2026-11-21), depois das rodadas delta r3 e r4 do worker sobre os consertos do CodeRabbit e do Codex; o chore dele entrou pelo #460 (`1f7f527`); o L4 (`20261121-l4-preflight-health-e-sensores`, o preflight, as paradas do `sdd run` e quatro sensores) rodou até a DOCS em 2026-11-22: 17 sessões até a REVIEW r2, US$ 41,97, nenhuma parada (entrada no `KAIZEN_LOG.md`), e entrou pelo PR #464 por merge commit em `cef90b1` (2026-11-22), depois da r3 inteira e da r4 delta do worker; o chore dele vem a seguir; o L5 (`20261121-l5-saida-humana-e-contrato-do-runner`, com a ADR 0025 no branch dele) está aprovado, e o `sdd run` dele espera o fim da semana, por decisão do dono (tokens); os 11 achados do CodeRabbit no #414 estão no `TODO.md` | **decisão humana**: aceitar as escolhas do L3 (pendência 3 do `00-missao.md` dele) e do L4 (pendência 2 do dele), feitas sob delegação |
| F7 | Plano Astra, fases 2–7 | não iniciada | nada; vem depois do worker | F6 |
| F8 | O plano mede contra a base, não contra os incrementos anteriores | **fechada** pelo I4 de `20261008-lote-6-as-quatro-que-faltam`: o parágrafo no § 4 do `sdd-planner`, segurado pelo probe `hat:` do `tests/check-hat.sh` | nada | — |
| F9 | A sessão lê o que o boot manda ler | plano nascido do `sdd kaizen` em 2026-10-20 e levado ao grill do `/sdd-plan` no mesmo dia (7 decisões, todas no recomendado; ADR 0019), aprovado `humano-2026-10-20` (`c7f9ad8`): `docs/handoffs/20261020-a-sessao-le-o-que-o-boot-manda/`, 6 incrementos (a regra só de leitura dos templates no `run_phase` e no `sdd close`, a sessão isolada do preflight, a negativa nomeada no journal, o `READ_EXTRA` e os avisos do preflight); os três achados da janela saíram para o `TODO.md` pelo #309. **Executada** de forma interativa no worktree `~/repos/sdd_agents-f9`: os seis incrementos e a rodada de conserto da revisão final (R1 `f9f3b34`, R2 `5f05cf4`) feitos, suíte verde em `259222b` (2027 `ok`), catálogo 716 → 742 mutantes (`--anchors`); a sonda isolada lê o template com a regra e é `DENIED` sem ela (2026-10-20 22:59, 2.1.304), e o preflight fica vermelho com o `kit_read_rules` sabotado; a DOCS escreveu a entrada do `KAIZEN_LOG.md` | o PR com `@codex review`, os consertos da revisão numa leva, depois o `./bin/sdd health` (carimbo) e o merge humano; depois do merge, o yokoten do `READ_EXTRA` no lighthouse e no jrc-libs | o PR e a revisão dele |
| F10 | Reincidência no `TODO.md` | nasceu de um pedido do dono no relay do `/sdd-plan` da 3.4b do `dotp-remake` (2026-10-23): o achado que volta ganha a linha `RECURRED`, medida pelo `tests/check-todo.sh` (regra 6), e a issue espelhada ganha a label `reincidente`; ADR 0020, proposta. [spec](2026-10-23-reincidencia-no-todo-design.md) · [plano](../plans/2026-10-23-reincidencia-no-todo.md), 9 tarefas em duas partes. **Parte 1 (o kit) em execução** no worktree `~/repos/sdd_agents-reincidencia` (`feat/reincidencia-no-todo`), com as Tasks 1–4 feitas: o sensor (`fc69e16`, `5745b51`), o formato e a regra nos escritores (`b0c80aa`, `50cbe96`), o ADR (`a97f21b`, `ed95165`) e a migração das três voltas escritas à mão no `TODO.md` do kit (`a48f7f4`); a revisão final do branch pediu um conserto, feito no mesmo branch (a gramática e a dobra da duplicata no template, a obrigação do `--fix` do espelho no ADR e no Task 7) | o PR da Parte 1 (Task 5) com `@codex review`, o carimbo e o merge humano; a Parte 2 (o espelho e o `retrofit-watch`, em `~/repos/skills`) só abre com a Parte 1 na `main`, e até ela sair o `--fix --write` do espelho não roda num `TODO.md` com `RECURRED` de mais de 120 caracteres | o PR da Parte 1 e a revisão dele |
| F11 | Vários kits ao mesmo tempo | nasceu de um pedido do dono em 2026-10-24, no fim da 3.4b do `dotp-remake`; desenho não iniciado ([§ F11](#f11--vários-kits-ao-mesmo-tempo)) | planejar com o dono pelo `/sdd-plan`: o que cada corrida fixa, e o que muda no ledger, na guarda do kit e na janela do juiz | **decisão humana** |
| F12 | Na direção do CompozyOS | nasceu de um pedido do dono em 2026-12-24: o CompozyOS é a fonte de inspiração do kit ([regra](../../../.claude/rules/fonte-de-inspiracao.md), [estudo](2026-12-24-a-direcao-do-compozyos.md)). O estudo escolhe cinco adoções em ordem de ganho, e o dono aprovou as cinco em 2026-12-24, com o kit simples. A 2 está no #645 | a adoção 1 (fechar a classe, não o caso), depois a 4 e a 5, uma por vez e com a medida de cada uma | a 3 é a F11: direção aprovada, desenho com o dono |
| F13 | O `sdd-watcher`, o worker sempre ligado | nasceu de um pedido do dono em 2026-12-24: o worker acha sozinho as issues do GitHub e do Jira dos projetos que o dono mandar vigiar, e trata as tarefas que aparecerem; desenho não iniciado ([§ F13](#f13--o-worker-sempre-ligado)) | nada agora: vem depois da fila da campanha, da F11 e das adoções da F12 | **decisão humana** no desenho (`/sdd-plan`) |

Fechados, para ninguém reabrir: o laço do fingerprint (#54–#56 → missão
`20260922-o-motivo-da-fase`, PR #57, merge `2258e53`); o fluxo `develop → staging → main` com o
`sdd close` voltando para `develop` (`147add7` no kit; ADR 0003 no `lighthouse_project`); T1 (PR #46);
T2 (PR #47, com o I6 no PR #174 do `sales_quote`); o número do ADR (PR #45); a fase 1 do Astra, "um
checkout, um dono de execução" (PR #48, merge `589a7bc`), que também é o W1 do worker; o effort por
fase, `EFFORT_<FASE>` e `--effort` (PR #166, merge `c81dd46`), que nunca esteve aqui como frente.

---

## F1 — O custo do catálogo de mutação

> Nasceu no PR #59 (`perf/catalogo-para-no-primeiro-vermelho`, mergeado em `d0ac22d`). Todo número
> foi medido em 2026-09-23 com o comando ou a amostra citada; estimativa está marcada como tal.

A [L6a](../../handoffs/20261211-l6a-carimbo-por-mutante/checkpoint.md) prepara o piloto
opt-in da issue #340. A fixture verifica reúso explícito, execução integral por padrão
e `--full`. Os vereditos e tempos do ensaio pareado ficam para a rodada final da campanha.

**De onde se partiu.** O `sdd health` sobre o catálogo de 389 mutantes levou **3h05** (`589a7bc`,
23:57 → 03:02) e **3h23** (`54af87e`, 10:23 → 13:47). O "meia hora" que esteve escrito no `e1d0c49`
e no `CLAUDE.md` nunca foi medido. A conta é `mutantes × suíte comportamental ÷ jobs`, e os três
termos pioraram:
- a suíte rodava inteira com o mutante já pego;
- o teto de jobs era 8, sem medição por trás;
- o PR #48 levou a suíte comportamental de **117 s para 251 s**, porque uma chamada coordenada do
  `bin/sdd` passou de **35 para 126 ms** (`sdd install` ×20).

Decomposição de uma chamada coordenada: o bash lê o `bin/sdd` (~15 ms, duas vezes), sobem 2
processos Python (~22 ms cada: o `enter` e o `check` do worker), e há 4× `git rev-parse` antes do
trabalho de fato.

**O que entrou no PR #59.**

| alavanca | medido |
|---|---|
| Sob `SDD_MUTANT`, a suíte para no primeiro sensor vermelho | amostra fixa de 40 mutantes: mediana 226 → 133 s, 40/40 pegos antes e depois |
| Teto de jobs de 8 para 16 | mesma amostra: 133 → 160 s por mutante, catálogo projetado ~1h58 → ~1h06 |
| Helper com `python3 -I -S` e supervisor acordado pelo pidfd | 158 → 147 ms por chamada coordenada (`sdd install` ×60, versões alternadas) |
| Primeiro carimbo real, com a máquina livre | 1h24 (17:39 → 19:03), vermelho 391/392 por um probe cego sob carga, depois consertado |
| Carimbo final do #59 (`b4d2c3e`) | **1h21** (19:46 → 21:08), verde 392/392, com ~30 min disputando CPU com um `vitest` de outro projeto (load 46) |

**Próximas alavancas, em ordem de custo-benefício.**

- **P1. Dispensar o 2º Python do worker** (~30 ms por chamada coordenada). O worker relê o
  `bin/sdd` e sobe um Python (`check`) só para provar que é o worker legítimo. Direção: o
  supervisor entrega ao worker um FD do próprio flock; o worker o verifica (`/proc/self/fdinfo`,
  mesmo inode do lock) e fecha **antes do primeiro fork**, para nenhum descendente herdar a prova.
  Pede **ADR**, porque mexe na autorização de reentrada ("ambiente sozinho não autoriza"). Check
  antes: `copied owner environment is not authorization` e `forged environment is not
  authorization` continuam recusando o impostor, e um probe novo recusa o descendente sem o FD no
  caso `pipeline`. Saiu do `TODO.md` como decidido em 2026-10-03
  (`20261003-lote-3-a-catraca-desce`): o plano mora aqui.
- **P2. Catálogo mais barato por estrutura**, a maior alavanca que resta sem trocar linguagem.
  - **(a) Mutante → sensor alvo. FEITO em 2026-09-25**, derivado dos logs e não dos comentários
    (274 dos 406 mutantes não nomeiam sensor): o catálogo grava em `.sdd/cache/mutation-killers.tsv`
    o passo que matou cada mutante, e na rodada seguinte `SDD_MUTANT_FIRST` o roda primeiro. Numa
    amostra fixa de 40 mutantes de `583b3c3`, com 16 jobs: relógio **389 → 171 s**, soma
    **4 828 → 1 959 s**, 0 de 40 vereditos diferentes. A 1ª rodada aprende o mapa e custa como antes (1h27); no
    catálogo inteiro, as duas seguintes levaram 40 min 07 s e 37 min 42 s, 406 de 406. O texto original do plano: cada mutante roda primeiro o sensor que o comentário dele
    nomeia. Se ele morre, a suíte morreria também, então um subconjunto vermelho prova o veredito.
    Se fica verde, cai para a suíte inteira antes de declarar sobrevivente. Nenhum veredito muda.
    O custo é anotar os 392 mutantes; dá para derivar dos logs de uma corrida completa, que mostram
    o primeiro sensor vermelho de cada um.
  - **(b) Parar no primeiro assert vermelho dentro do sensor** sob `SDD_MUTANT`. **FEITO em
    2026-09-25** no **PR #170**, mergeado em `31dfd43`: `sdd health` 37 min 42 s → **18 min 14 s** (nº 2, o mais longo
    primeiro, carimbou 406/406 em `f5f6aba`; o nº 1, ainda na ordem do catálogo, 18 min 56 s).
    [`spec`](2026-09-25-o-sensor-para-no-primeiro-fail-design.md) ·
    [`handoff`](../plans/2026-09-25-o-sensor-para-no-primeiro-fail-handoff.md). Medido na mesma
    amostra: soma do passo assassino 1328,7 → 570,9 / 570,5 / 574,0 s (−57%).
    Amostra de 24 mutantes: o 1º FAIL sai na metade do sensor (1328,7 → 624,4 s, −53%). Vem
    junto: o controle em paralelo com o pool e o mais longo primeiro. Meta: health ≤ 20 min.
- **P3. Probes sensíveis a tempo sob carga.** Os 16 jobs expuseram um probe que distinguia o
  mutante contando sinais. Sinais comuns se fundem quando o processo não é escalonado a tempo, e
  o `mut_COORD_hook_relay_signaled` sobreviveu ao primeiro carimbo do #59. Falta varrer os sensores
  com prazo ou contagem de sinais sob carga artificial (`yes` × 28) e trocar cada discriminador
  frágil por uma leitura direta, como foi feito com o relay. É pré-requisito de qualquer aumento
  futuro de paralelismo, e o mais barato desta lista.
- **P4. Helper de coordenação em Go** (opcional, pede ADR). São 400 linhas isoladas e específicas
  de Linux (pidfd, prctl, flock), que Go faz bem. Troca os ~45 ms dos dois Pythons por ~2 ms.
  Estimativa, não medida: suíte ~20% menor, catálogo de ~1h24 para ~1h05. O custo é trazer uma
  etapa de build e um binário por arquitetura para um kit que hoje instala copiando arquivos
  (princípio 6 do `CLAUDE.md`). Decidir **depois** do P1: se o P1 eliminar o `check`, sobra um
  Python só.
- **P5. Reescrever o runner em Go ou Rust — não recomendado.** Um binário compilado sobe em
  ~1–2 ms (estimativa: 10× a 30× por chamada), mas os 392 mutantes são `sed` sobre bash e teriam de
  ser refeitos. Em linguagem compilada cada mutante exige recompilar: em Go, ~1–2 s; em **Rust**,
  de dezenas de segundos a minutos, o que deixaria o catálogo mais lento que hoje. São ~9 300 linhas
  de runner e ~15 mil de testes, e o valor do kit está nos sensores. Só se reabre se o kit virar
  produto distribuído.

**Como medir o depois.**
- Tempo de parede do `sdd health`, do início ao `kit healthy`, com a máquina livre (load < 5). Um
  `vitest` de outro projeto, com ~20 workers relançados a cada poucos segundos, levou o load a 46
  durante o segundo carimbo do #59.
- Suíte comportamental: soma dos sensores com `SDD_MUTANT=1`, sensor por sensor.
- Custo por chamada: `sdd install` ×60, alternando a versão antiga e a nova.
- ⚠️ O carimbo é o **último** passo de qualquer PR desta frente, depois de todos os revisores e das
  pré-checagens baratas: `--anchors` sempre, e o P3 quando a mudança mexer em carga.

## F2 — Faxina pós-#57

> **Fechada** pela missão `20260926-a-carona-antes-do-congelamento`: as ADRs 0010 e 0011 estão `accepted` (I7), o item "A economia de
> `current_phase()`" saiu pago por `3245bfd` (o outro já tinha saído em `f43788f`), e o yokoten da
> crase foi consertado no I1, com probes e mutantes, em vez de registrado.

Prevista no próprio plano da missão (`docs/handoffs/20260922-o-motivo-da-fase/00-missao.md`, l.161):
- `docs/adr/0010-o-motivo-da-fase.md` ainda diz `Status: proposed`; deve ir para `accepted`.
- Os dois itens do `TODO.md` sobre o memo do `run_check_cmd` ("A economia de
  `current_phase()`/`next_pending_phase()` depende da memoização" e "O memo do `run_check_cmd` marca
  ZERO acertos") foram fechados pela missão e ainda estão lá. Apagar exige provar pelo artefato
  (`git merge-base --is-ancestor`).
- O "yokoten da crase" para `gate_REVIEW` e `gate_DOCS` não foi registrado. Registrar ou não é
  decisão humana, porque mexe na catraca.

Mexe em `TODO.md` e `tests/health-baseline.txt`, então invalida o carimbo. Deve ir de carona no
próximo PR do kit que já precise carimbar.

## F3 — T3 e a janela do juiz

**A T3** era a terceira missão de kit nascida de `ACHADOS-20260917-sales-quote.md` (a T1 foi o #46
e a T2 o #47), e **se desfez em 2026-10-04**: dos três itens que ela juntava, nenhum sobrou para ela.
- **#6 — fase feita à mão não pode ser registrada.** Sai pelos I17–I19 da missão
  `20261004-lote-4-a-catraca-zera`: `sdd note-manual <missão> <fase>`, com o 6º `event` do ledger
  (`manual`, que não pontua). O ACHADOS o chamava de "o mais caro dos nove".
- **#7 — o teto de orçamento não conhece "missão reaberta".** Decidido em 2026-10-03, na seção
  decidida do `TODO.md`: a porta humana para gastar mais é `--budget-override`, com a nota
  `intervention:` que o runner escreve.
- **Observação "T5" — `Test Coverage = A` não implica caso negativo.** Decidida como limite em
  2026-10-04, na seção decidida do `TODO.md`: a nota de revisão é rótulo (anatomia §4). A parte
  barata e real — o executor sabota a linha nova de um `R<n>` — é o I3 da mesma missão.

As três perguntas de desenho que as fontes listavam para o humano — o 6º `event`, a definição de
"reaberta" e a âncora de sabotagem no `gate_REVIEW` — estão respondidas: a primeira no grill do lote
4, as outras duas por decisão escrita. A âncora no `gate_REVIEW` **não** foi construída: o risco de
gate insatisfazível (princípio 1) que a recusava continua de pé.

**A janela do juiz** (estado de 2026-09-23, **histórico**; o de hoje está logo abaixo). Para o
`sdd kaizen` emitir veredito são necessárias **3 missões de alvo com sessão sobre o mesmo
`kit_sha`**, com um único harness na fatia. Toda mudança na `main` do kit encalha a janela. Em
2026-09-23 ela estava zerada: a única missão de alvo sobre `ea39868` foi a do
`lighthouse_project` (46 sessões, ~US$ 196), e a `main` andou depois disso (`147add7`, #57, #48,
#58, #59). Ordem registrada na memória (2026-09-21): planejar a T3 → congelar o kit → 3 missões de
alvo → `sdd kaizen`, este do terminal do humano, numa branch `kaizen/…` (~US$ 5 por veredito, teto
de US$ 15). A memória de 2026-09-20 dizia o contrário ("NÃO planejar a T3 ainda"), e a linha mais
nova prevalece. ⚠️ **Congelar o kit é decisão humana e trava tudo o que está acima.**

**Hoje (2026-09-29).** A ordem que valeu foi outra: o kit congelou no merge da carona (`4fd0f31`),
as 3 missões de alvo rodaram sobre ele, e o `sdd kaizen` deu `melhorou` (PR #175, `3d350ed`). A
janela está **fechada**. Dos 8 achados dela, 5 estão na missão `20260928-os-achados-da-janela` e
3 no `TODO.md`. A missão foi mergeada (PR #176), e a **janela 2** abriu com o kit congelado de
novo (linha F3). A janela 2 fechou sem veredito: um PR só de `TODO.md` partiu a fatia. A
**janela 3** abriu no merge do PR #185 e foi **abandonada por decisão humana em 2026-10-01, sem
veredito**: em vez de congelar de novo sob a regra "nenhum commit, nem de `TODO.md`", o humano
preferiu consertar a causa (missão `20261001-a-janela-nao-se-parte`, ADR 0014). A **janela 4** abre
no primeiro carimbo de alvo após o merge dessa missão; a T3 vem **depois** do veredito dela.

**Hoje (2026-10-08).** A janela 4 partiu: os lotes 1–5 mudaram o runner sem juiz, e o último veredito
continua o `melhorou` sobre `4fd0f31` (PR #175). Com o backlog zerando no chore do lote 6, o humano
decidiu **congelar o kit no merge do lote 6** (`20261008-lote-6-as-quatro-que-faltam`, decisão 6):
a janela seguinte abre no primeiro carimbo de alvo depois do merge; nada em `bin agents templates
config` até o veredito (achado novo vai só ao `TODO.md`, que desde a ADR 0014 não parte a janela);
o `sdd kaizen` roda de um worktree ligado do kit (ADR 0017); a frente F1-P1 espera o veredito.

**Hoje (2026-10-13).** A janela do lote 6 fechou com veredito: `melhorou` sobre `0270727`, no
`docs/handoffs/20261012-a-rota-da-qa/05-verdict.md` (5 missões do `sales_quote`, 66 sessões, um harness só).
Os limites estão escritos no veredito: a fatia anterior é uma missão só, o harness mudou entre as fatias, e
três das cinco missões fizeram a QA à mão — a lacuna que virou o lote 7 (`20261012-a-rota-da-qa`, ADR
0018), replanejado com o humano no grill e nas rodadas de revisão do PR #247; cada resposta é uma
linha `- answer:` nas decisões do `00-missao.md`, e a contagem sai do leitor da D22 (I6 do
`01-plano.md`), nunca deste parágrafo. O kit descongela no merge do veredito e congela de novo no
merge do lote 7 (D11); a frente F1-P1 continua esperando.

**Hoje (2026-10-14).** O lote 7 (`20261012-a-rota-da-qa`, ADR 0018 aceita) foi executado num worktree
ligado, I1–I13: a rota do `qa: skipped` declarado, o reteste e o frescor do handoff de QA, o aceite
que mede de novo e renderiza o plano, o carimbo de hora pelo `date`, o K8 cobrado pelo `gate_DOCS` e
a gramática do id da missão. O kit congelou no merge do lote 7: a janela seguinte abre no primeiro
carimbo de alvo depois desse merge, e o veredito dela mede a M7 do lote (nenhuma linha `manual` de
QA em missão com `qa: skipped`, nenhuma sessão `sdd-qa` chamando a ferramenta `Skill`, nenhum
`data:` de handoff fora da janela da sessão).

**Hoje (2026-10-15).** A janela do lote 7 tinha 1 de 3 missões às 14:58 (`20261014-amep-entrada-em-dois-niveis`,
no `lighthouse_project`). O lote 8 (`20261015-lote-8-a-leva-que-nao-parte-a-janela`) levou só os 5
itens do backlog que não tocam `bin agents templates config` (#249, #257, #258, #264 e o `--no-track`
do `/sdd-plan`), num worktree ligado e sem partir a janela. Os 9 itens congelados, o gêmeo do
`--no-track` no motivo do `sdd kaizen` e a prosa congelada mais estrita que os sensores esperam a
triagem do `sdd kaizen` depois do veredito. Os dois achados de sensor nascidos no EXEC (o grep de
esperado `0` e a mescla `&>`) só tocam `tests/` e cabem numa leva como esta.

**Hoje (2026-10-16).** A janela do lote 7 segue com 1 de 3 missões (`./bin/sdd kaizen --series` às 11:42,
no worktree do lote 9: `latest.kit_sha: bad6168`, `missions: 1`, `sufficient: false`, `window_broken:
false`). O lote 9 (`20261016-lote-9-o-papel-de-cada-palavra`) levou os três itens de `tests/` (#269, #270
e #272, todos na regra 2 do `check-checkpoint.sh`), num worktree ligado e sem partir a janela: nos dois
alvos as recusas da regra 2 foram de 114 para 105, e a LH-4 de 2 para 1. Depois do chore pós-merge o
backlog fica em 12: os 11 congelados esperam a triagem do `sdd kaizen` depois do veredito, e o achado do
passo 2 do `/sdd-plan` (`6e20c92`, só `commands/`) cabe numa leva como esta.

**Hoje (2026-10-16, 20:01).** A janela do lote 7 segue com 1 de 3 missões (`./bin/sdd kaizen --series`,
20:01, no worktree do lote 10: `latest.kit_sha: bad6168`, `missions: 1`, `guard.sufficient: false`,
`window_broken: false`). O lote 10 (`20261016-lote-10-as-cinco-livres`) levou as cinco livres, num worktree
ligado e sem partir a janela: o #278 (a substituição de processo da stderr é mescla na regra 2; nos dois alvos
as recusas ficaram em 106 → 106), o #280 e o #281 (o `/sdd-plan` corta uma branch provisória e mantém o
planner fora do checkout principal), e o #277 e o #279 foram para a seção decidida do `TODO.md`, sem conserto:
a família da regra 2 fecha pelo critério do corpus (0 de 67 checkpoints escrevem uma grafia aberta). Depois do
chore pós-merge o backlog fica em 12, todos congelados, esperando a triagem do `sdd kaizen` depois do veredito.

**Hoje (2026-10-20).** A janela do lote 7 fechou com veredito: `melhorou` sobre `bad6168`, no
`docs/handoffs/20261020-a-sessao-le-o-que-o-boot-manda/05-verdict.md`. A fatia tem 4 missões com sessão
(2 do `sales_quote`, 1 do `jrc-libs` e 1 do `lighthouse_project`), 102 sessões num harness só (2.1.296),
`window_broken: false`. Os agregados não melhoraram sozinhos; o veredito sai da decomposição por causa,
e os limites estão escritos nele. A triagem leu os 26 itens abertos do `TODO.md` e não tirou nenhum. O
plano nascido é a F9: as fases não conseguem ler `$SDD_HOME/templates` nem as referências das skills,
e no `lighthouse_project` e no `jrc-libs` isso custou um TICKET parado e REVIEWs sem referência. O kit
descongela no merge do PR #302, e a frente F1 deixa de esperar. O #302 mergeou (`45a16a6`), a F9 passou
pelo grill e foi aprovada no mesmo dia, e foi executada num worktree ligado (2026-10-21: seis
incrementos e a rodada de conserto da revisão final; o próximo passo é o PR). Os três achados que o
juiz deixou só no plano entraram no `TODO.md` pelo #309 (catraca 29), e zerar a catraca é o lote
seguinte à F9, por decisão humana.

**Hoje (2026-11-12).** A série de zerar a catraca começou, com a catraca em 86. O lote 1,
`20261112-as-reincidentes-primeiro`, fechou as 13 reincidentes do `TODO.md` (os itens com `RECURRED`, 25
voltas em quatro projetos): cada conserto tem asserção nova num sensor da suíte, e os do runner têm
mutante (o catálogo foi de 792 a 813, com o R6 do codereview do branch). Foi executado à mão num worktree ligado, fora do `sdd run`, e o
PR sai sem carimbo de mutação: o `./bin/sdd health` da série roda quando a catraca zerar (decisão 6 da
missão). Os 13 itens ficam no `TODO.md` com `RESOLVED by` até o chore pós-merge, que leva a catraca a
75 (o fecho registrou um achado novo, o do `gh pr edit`, e o codereview do branch outro, o do lint
que a suíte pula sem o `shellcheck`); cada lote seguinte ganha o seu `/sdd-plan`.

## F4 — Portabilidade para outros repos

Fontes, transcritas aqui porque não eram versionadas:
`~/.claude/plans/analsie-o-estado-atual-rippling-kettle.md` (2026-09-11) e
`~/.claude/plans/2026-09-07-handoff-janela-4-fechada-e-portabilidade.md`.

**A prova já aconteceu, sem ter sido planejada como prova.** O `lighthouse_project` rodou headless
a missão `20260921-amep-backend-0-1-0` sobre o kit `ea39868`: 46 sessões, US$ 195,99, escaladas
`budget-exhausted` ×6, `increment-blocked` ×2 e `hat-crossed` ×1. O PR #1 foi mergeado em `develop`
(`e218c0a`) e o close registrado em 2026-09-22.

**Lacunas ainda abertas, e fora do `TODO.md`** (numeração da fonte):
2. **Sem Jira, ninguém preenche `branch:`, e o pipeline commita onde o humano estiver.**
   `ensure_mission_branch` lê `branch:` do `00-missao.md`; vazio ou placeholder ⇒ não cria branch,
   só o `warn` do `warn_if_on_base_branch`. Com `JIRA_ENABLED=false`, que é o default de repo
   novo, a fase TICKET (que escrevia o campo) é pulada. É o único gap que corrompe a `main` de um
   repo novo por omissão. **Consertada** no I5 da missão `20260926-a-carona-antes-do-congelamento`:
   com o Jira desligado o `gate_PLAN` recusa `branch:` vazio ou placeholder e nomeia o remédio; o
   planner decide o nome com o humano.
3. **O `sdd install` adivinha o `TEST_CMD` pelo primeiro manifesto.** `package.json` ⇒ `npm test`,
   que no `erp_api` é Vitest em watch mode e travaria o `gate_EXEC`. Direção: detectar
   `"test": "vitest"` sem `run` e recusar, ou nomear `test:run`. **Consertada** no I6 da missão
   `20260926-a-carona-antes-do-congelamento` pela raiz: o `run_check_cmd` (gates, `E2E_CMD` e
   preflight) roda o comando com o stdin em `/dev/null`, e o vitest sem TTY não entra em watch.
4. **O tier PLAN-only não tem sensor dedicado.** O `sdd install --force` faz `cp` sobre o symlink
   de `bin/sdd-link-agents` e escreve no kit através do link. O install não é sessão e não passa
   pela guarda de kit. **Registrada no `TODO.md`** (I7 da carona).
5. **A prosa dos chapéus ainda é do `sales_quote`.** `agents/sdd-docs.md` cita `packages/x/...`;
   `sdd-docs.md` e `sdd-reviewer.md` mandam ler `KAIZEN_LOG.md`, `CHANGELOG.md` e `CONTEXT.md`, que
   nenhum gate exige. É ruído de prompt, não falha. **Registrada no `TODO.md`** (I7 da carona).
6. **A dependência do `~/.claude` do humano** (`--setting-sources`, `KIT_THIRD_PARTY_SKILLS`) já é
   limite declarado na linha 2 do ADR 0007.

A etapa 1 (`install` + `preflight`) custa zero; uma missão completa custa US$ 50–150. Os candidatos
originais (`erp_api`, `warehouse_explorer_api`) nunca receberam missão headless. A issue #53
pertence a esta frente.

## F5 — Issues abertas (j0ruge/sdd_agents)

São quatro, todas abertas em 2026-09-22 a partir da missão do `lighthouse_project`:
- **#50** — o `adr_link` aceita `**Spec**:` e recusa `**Spec:**`, e a mensagem aponta o lugar
  errado. Avulsa. **Consertada** no I1 da missão `20260926-a-carona-antes-do-congelamento`: as duas
  grafias e o caminho entre crases passam, o valor que não é caminho diz "not a path", e o yokoten
  leva a mesma leitura à nota do `gate_REVIEW` e ao Status do `gate_DOCS`; fecha com o merge do PR.
- **#51** — o sensor de fronteira de escrita culpa o chapéu por um commit concorrente feito de fora
  da sessão. É da mesma classe do item "a linha `kit-touched` afirma atribuição que ninguém mediu";
  o #48 declara que "coordena entradas do kit, não edição externa". **Consertada** no I3 e no I4 da
  mesma missão (ADR 0012): toda sessão roda com o rótulo `GIT_REFLOG_ACTION=sdd:<passo>:<sid8>`, e um
  commit sem ele fora do `writes:` para a linha como `foreign-commit`, com o commit nomeado. O item
  do `kit-touched` continua aberto no `TODO.md`.
- **#52** — o `sdd approve` sai 0 com "not approved" quando não há TTY. Liga-se ao W3 (F6) e ao
  item do `TODO.md` sobre o `sdd approve`. **Consertada** no I2 da mesma missão: sem nenhum
  caractere no stdin o comando sai 66 e não escreve nada; `n` e Enter seguem rc 0.
- **#53** — o preflight reprova `TEST_CMD` em missão greenfield cujo I1 cria o manifesto. Liga-se
  a F4. **Fechada** pela missão `20260925-o-sensor-le-o-que-a-ancora-diz` (`bc624f9`, `warn` estreito
  quando o manifesto do runner não existe na raiz); a issue fecha com o merge do PR.

## F6 — O worker (W1–W7)

O suporte do worker ao Codex entrou na main pelo [PR #511](https://github.com/j0ruge/sdd_agents/pull/511),
merge `57bba7d3`. Em 2026-11-24, o [piloto real](../../handoffs/20261124-worker-codex/record-I2.md)
retomou o planejamento, passou de PLAN a DOCS e parou no handoff de PR, sem publicação.
A [verificação da L7a](../../handoffs/20261216-l7a-prova-worker-codex/20-handoff-exec.md)
confirmou a entrega e a evidência de regressão Claude para a
[issue #466](https://github.com/j0ruge/sdd_agents/issues/466).

Com a [L5b integrada](../../handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint.md), o worker
dispara o plano antecipado de campanhas Codex com pedido escrito e dono de execução confirmado.
A reserva de lote foi exercitada com retomada concorrente em fixture. Aprovação e execução do
sucessor continuam dependentes de merge, revalidação e autoridade própria.

Na [L5d](../../handoffs/20261127-sdd-worker-headless/checkpoint.md), o lançamento e a retomada
de campanhas Codex sem terminal passaram em fixture. A QA observou dois lotes integrados,
planejamento antecipado e entrega de avisos a um destinatário local. A campanha real fica para
um eventual piloto. [Procedimento headless](../../../commands/sdd-worker.md#headless-launch-and-recovery).

A [L5e](../../handoffs/20261130-sdd-delta-checks/checkpoint.md) entrou na main em df599be8
pelo PR #559. O piloto da L5c reaproveitou um Check histórico. No piloto pareado do terceiro
incremento, o reúso evitou uma execução integral da suíte no mesmo SHA e contexto, com o
mesmo resultado. A integração exige um `review-ci` independente no HEAD publicado.

Spec completo neste repo: `docs/superpowers/specs/2026-09-22-o-worker-roadmap-design.md` (trazido
do branch local `docs/worker-roadmap`, commit `8722dc1`, que nunca tinha sido empurrado). O desenho
de setembro era um `bin/sdd-worker tick --once`, disparado por systemd timer, que leva uma missão
**aprovada em disco** até o PR com os bots tratados; o `bin/sdd-worker` que existe hoje é outro
(o parágrafo "Em construção", abaixo).

- **W1 — um checkout, um dono:** entregue pelo PR #48 (`coordination_enter`, `flock`).
- **W2 — identidade do repo no ledger vinda do remote**, não do caminho.
- **W3 — missão entregue como branch empurrada:** `sdd approve` consertado, `TRACKER=jira|github|none`,
  TICKET adotando o cartão existente.
- **W4 — `ENV_UP_CMD`/`ENV_DOWN_CMD`** executados pelo runner.
- **W5 — `tick --dry-run`:** "rodaria X no repo Y porque Z".
- **W6 — tick real,** com timer, lock da máquina e teto diário.
- **W7 — bots do PR:** no máximo uma leva de consertos, depois escala.

**Construído por decisão do dono (2026-11-17), mergeado em 2026-11-19 (PR #414, `57c6d2f`).** Estacionado em 2026-09-22 até os fluxos atuais
rodarem até o fim sem problemas, o worker voltou por outro caminho: o dono delegou três cadeias
inteiras de missões a uma sessão no `dotp-remake` (5a, 5b e o Plano 7, de 2026-11-15 a 2026-11-17),
e o fluxo que rodou está em [`2026-11-16-o-worker-merge-delegado.md`](2026-11-16-o-worker-merge-delegado.md).
A [ADR 0022](../../adr/0022-the-worker-is-a-session-orchestrator.md) faz dele uma **sessão que
orquestra uma campanha**, sob uma delegação assinada de cinco níveis cumulativos (`assisted` < `pr`
< `plan` < `merge` < `full`), e revisa três decisões do roadmap: D1 (o worker planeja, do nível
`plan` para cima), D2 (o kit é alvo, por `sdd run` no worktree ligado da missão) e D5 (o merge é
delegável, do nível `merge` para cima, pela régua lida num sha só). A forma do tick (W5, W6) fica de
lado, sem ser recusada. A missão `20261117-o-worker-orquestrador` construiu `bin/sdd-worker` (seis
verbos que respondem por artefato), `commands/sdd-worker.md` (o laço da sessão) e a campanha que
zera as issues do kit, `docs/superpowers/campaigns/20261117-zerar-as-issues/`, que espera a
assinatura do dono. Dos degraus acima, W2 a W6 seguem como estavam (a ADR registra que nenhum deles
rodou), e o W4 (`ENV_UP_CMD`) continua sendo o que falta para um alvo com interface.

**Coleta de campo desde 2026-10-09.** O humano passou a resolver as issues do `sales_quote` com o
kit, e cada missão deixa uma linha no
[caderno de campo](2026-10-09-o-worker-caderno-de-campo.md) — só o que ledger e journal não sabem.
A [linha de base](2026-10-09-o-worker-linha-de-base.md) mede as 21 missões anteriores e acrescenta
ao roadmap nove fatos (C1–C9 do caderno), entre eles um degrau que nenhum W nomeia: o **kit fixo**
que o worker executa (6 das 25 escaladas foram `kit-touched`).

A C2 do caderno de campo (PR #246: no `sales_quote` a QA é por projeto, não por missão) tem a
resposta do D2 do lote 7 (`20261012-a-rota-da-qa`): uma missão cujo plano declara `qa: skipped` vai
direto ao `sdd-qa`, que confere o diff, sem as sessões de QA nem o stack de pé.

## F7 — Plano Astra, fases 2–7

Fonte (versionada no vault do Obsidian):
`obsidian/03 Resources/IA e Agentes/sdd-agents-team-harness-raft.md`. A fase 1 foi o PR #48. As
fases 2–4 e 6 ficam **depois** do worker; a 5 é o W5–W6.
- **2 — Identidade e tarefa mínimas:** `config/team.schema.json`, `templates/task.json` e
  `bin/sdd-team`, opt-in.
- **3 — Handoff com destinatário e aceite:** `from_agent`, `to_agent`, `task_id`, `thread_id`.
- **4 — Memória e revisão rastreáveis:** `producer_agent_id` e `reviewer_agent_id`, recusando
  autor igual ao revisor ou revisão obsoleta.
- **5 — Agenda supervisionada por política:** `sdd-team tick --once`, que virou o W5–W6.
- **6 — Canal externo e bastidores:** `bin/sdd-bridge`, envelopes e teste de canário.
- **7 — Otimização comparável:** provavelmente coberta em boa parte pelo PR #43 (`5e3c427`,
  `154f58f`, `477cb9a`); conferir e atualizar a nota.
- Sem número na nota: "hook de skills e retrospectiva pós-tarefa" e a validação pedida ao Fable em
  2026-09-09, sem parecer encontrado.

---

## F8 — O plano mede contra a base, não contra os incrementos anteriores

Nota da execução de `20261004-lote-4-a-catraca-zera` (2026-10-05), guardada aqui por decisão humana
e **fora** do `TODO.md`: o lint do `TODO.md` já reprova o caso caro, então pela régua D15 não é
fail-open. O plano mediu cada incremento contra o commit base (`fe9441d`), e três incrementos
encontraram o disco que os anteriores deixaram:
- **I14:** o plano dizia que a âncora `agents/sdd-publisher.md:41` "continua no alvo (medido)"; o
  `check-todo.sh` reprovou (`off target — nearest ./bin/sdd health is at line 71`), porque o I5
  tinha designado `./bin/sdd health` nesse item e o I14 tirou o símbolo do parágrafo;
- **I11:** o conserto apaga `kit_root`, o símbolo que o I5 designou no item do `kaizen_reminder`, e o
  plano dizia "nenhuma âncora em `bin/sdd`";
- **I9:** a prosa do `config/schema.md` citava "110 herdadas", medidas antes de o I5 mudar a regra
  (o número real passou a 209 e 127).

A seção "Âncoras do TODO.md que o incremento desloca" conta só **deslocamento de linha**. Desde o
símbolo designado (ADR 0015 §2), editar o símbolo derruba a âncora tanto quanto deslocá-la. Direção:
uma frase no § 4 do `sdd-planner` — para cada incremento, `grep` dos símbolos designados do
`TODO.md` contra o diff previsto, e número escrito em prosa que um incremento anterior muda é
re-medido no estado depois dele. Nas três vezes, a execução decidiu na hora e registrou nas notas do
checkpoint daquela missão.

**Fechada pelo I4 de `20261008-lote-6-as-quatro-que-faltam` (2026-10-08).** A frase entrou no § 4 do
`agents/sdd-planner.md` como parágrafo `⚠️`, e o probe `hat: the planner measures each increment
against the disk the earlier ones leave` do `tests/check-hat.sh` a lê como seção, no `TEST_CMD`. A
lição foi paga pela segunda vez no planejamento do próprio lote 6: os quatro consertos editam
exatamente os quatro símbolos designados do `TODO.md`, e o plano trouxe a tabela de âncoras por
incremento.

---

## F11 — Vários kits ao mesmo tempo

Pedido do dono em 2026-10-24: rodar vários kits ao mesmo tempo. Hoje toda corrida de alvo
(`sdd run`) executa o mesmo checkout, o `~/repos/sdd_agents` (o `sdd` do PATH), e a guarda do kit
é armada a cada fase (no `bin/sdd`, o `kit_guard_arm` antes de cada sessão de fase e o
`kit_guard_check` depois). Duas consequências, medidas no mesmo dia:

- **O kit não avança com corrida em voo.** Se o HEAD ou a árvore do kit mudam dentro de uma fase, a
  corrida para (a escalada `kit-touched`). Se mudam entre duas fases, a guarda, rearmada no começo
  da seguinte, não vê: essa fase lê os agentes e os templates do disco novo, mas o runner já
  carregado segue o antigo, e o journal só ganha a linha `RUNNER` com os dois shas uma vez por
  processo (`AUTONOMY_RUNNER_NOTED`), na primeira linha do ledger que sai com o HEAD do kit
  diferente do lançado. Por isso, na 3.4b do `dotp-remake`, só o `git merge --ff-only` do checkout
  esperou o fim da corrida: o PR #322 foi mergeado no GitHub com ela em voo (`64114d2`), e o #321
  não foi mergeado durante ela.
- **Nenhuma corrida consegue ficar na sua versão do kit.** O runner de cada processo fica no sha do
  lançamento (o `AUTONOMY_RUNNER_SHA`), mas os agentes e os templates vêm do disco comum: para
  começar uma corrida numa versão nova é preciso avançar o checkout, e isso muda o que leem as que
  estão em voo.

Medido de novo em 2026-12-24, no `~/.sdd/autonomy-log.jsonl`: 21 paradas `kit-touched` só em dezembro (de 02 a 16), todas no
`expiry_guardian`, e em 20 delas o commit do kit era o mesmo antes e depois, só a árvore não commitada mudou. O
L8a da campanha `20261117-zerar-as-issues` já roda de uma cópia destacada do kit, montada à mão.

O que o desenho tem de responder, com o dono: o que cada corrida fixa no início (um checkout ou uma
cópia do kit por corrida, ou só o sha); como o `kit_sha` e o `kit_rev` do ledger (ADR 0014) e a
janela do juiz (F3) contam corridas de versões diferentes; e o que vira o `sdd` do PATH. Não
confundir com a **Y2** do `CONTEXT.md` (duas missões no mesmo repo-alvo, por `git worktree`), que
segue adiada: as duas podem acabar no mesmo desenho, e quem planejar decide.

---

## F13 — O worker sempre ligado

Pedido do dono em 2026-12-24, para depois: o worker vai sozinho às issues do GitHub e do Jira dos projetos que o dono
mandar vigiar e trata as tarefas que forem aparecendo. A referência é o CompozyOS
([regra](../../../.claude/rules/fonte-de-inspiracao.md)).

**O nome:** `sdd-watcher`. O dono sugeriu "watcher" ou "watchman", e "watchman" já é uma ferramenta conhecida da Meta. O
watcher vigia e entrega a tarefa, e o worker a executa. Lá também são dois agentes: um acha a issue, outro a resolve.

**Como eles fazem** (li os arquivos dos agentes no commit `0807f002`; não executei nada):

- **O modelo não fica perguntando.** O programa consulta o GitHub num intervalo e em horário definido, guarda até onde
  já leu, e só abre sessão quando há issue nova
  ([`issue-watch/HEARTBEAT.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/.compozy/profiles/default/agents/issue-watch/HEARTBEAT.md)). No arquivo lido essa consulta está desligada.
- **Dois níveis de autonomia.** Um agente só propõe, e o dono manda
  ([`issue-watch/AGENT.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/.compozy/profiles/default/agents/issue-watch/AGENT.md)). Outro faz a triagem a cada 5 horas sem ninguém: responde, fecha
  a inválida ou repetida e passa a tarefa pequena adiante ([`issue-triage/AGENT.md`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/.compozy/profiles/default/agents/issue-triage/AGENT.md)).
- **Um registro do que já foi visto**, uma linha por issue, e a conferência de que ninguém já cuida dela (PR aberto,
  sessão viva).
- **O texto da issue é dado, nunca ordem.** Para nós isso é obrigatório: este repositório é público, e qualquer pessoa
  pode abrir uma issue.
- **Jira:** não achei nada nos arquivos lidos. Essa parte é nossa.

**O que já temos:** a delegação assinada com níveis e tetos (ADR 0022) e o desenho do `tick` disparado por temporizador
do sistema (W5 e W6 da F6), deixado de lado sem ser recusado.

**A decidir com o dono no desenho:**

- temporizador do sistema que acorda, olha e sai, ou programa que fica rodando. O primeiro talvez baste (inferência:
  eles também trabalham por intervalo) e cabe no kit como ele é; o segundo revisa o princípio 6 do `CLAUDE.md`;
- quais projetos, e que tipo de tarefa ele pode pegar sem perguntar;
- quem aprova o plano, qual o teto de gasto por dia e como ele avisa.

**Antes disso:** o kit fixo por corrida (F11) e corridas que terminem sem alguém vigiando (adoções 1 e 4 da F12).

---

## Ordem sugerida

**O que as fontes já decidem:** o worker só voltava com os fluxos limpos (F6; voltou por decisão do
dono em 2026-11-17, pela ADR 0022); as fases 2–4 e 6 do
Astra vêm depois do worker (F7); a T3 vem depois do veredito da janela (F3 — a ordem de
2026-09-21, com a T3 antes do congelamento, foi superada pela carona); o `sdd kaizen` roda do
terminal do humano; e qualquer PR do kit segue abrir → todos os revisores → uma leva de consertos
→ carimbo **uma vez** → merge.

**Recomendação desta sessão, marcada como tal:**
1. ~~Terminar o #59~~ — mergeado em `d0ac22d`, carimbo 392/392.
2. ~~Decidir se o kit congela agora~~ — **feito**: congelou no merge da carona (`4fd0f31`), e a
   janela fechou com `melhorou` (PR #175). O texto de 2026-09-23 segue como histórico:
   **Decidir se o kit congela agora** para a janela do juiz. Tudo o que vem abaixo muda a `main` e
   encalha a janela; se congelar, os itens 3–5 esperam o veredito. Respondido em 2026-09-26: "não
   ainda — PR de carona" (item 3); a pergunta volta ao humano no fechamento da carona.
3. ~~Um PR de kit "de carona", que carimba uma vez só~~ — **feito** pela missão `20260926-a-carona-antes-do-congelamento`: F2, F4
   (lacunas 2 e 3 consertadas, 4 e 5 registradas) e as issues #50, #51 e #52 (a #53 já estava
   fechada). O F1-P3 ficou fora por decisão do grill.
4. ~~A T3 com as três decisões humanas~~ — desfeita em 2026-10-04: os três itens saíram pela missão
   `20261004-lote-4-a-catraca-zera` ou por decisão escrita (§ F3).
5. F1-P1 com ADR; depois decidir o F1-P4.
6. F6 em construção desde 2026-11-17 (ADR 0022); F7 depois do worker.
7. F13 depois da F11 e das adoções 1 e 4 da F12 (recomendação de 2026-12-24).
