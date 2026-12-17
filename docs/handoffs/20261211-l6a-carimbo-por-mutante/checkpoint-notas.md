# Notas — L6a

## Retomada em condução direta · 2026-12-11

- Kit do PATH resolve para `/home/joruge/repos/sdd_agents/bin/sdd`. HEAD, origin/main
  e FETCH_HEAD conferidos em `57d9d055fffc5cfac5466ee2b03db6ff8fa68db9`.
- Worktree `/home/joruge/.wt/sdd-l6a-mutation-delta`, branch
  `feat/sdd-mutation-delta`. A delegação da campanha autoriza aprovação até
  16/12 às 18h. `sdd approve` validou o plano em `253fb085`. O marcador
  de condução direta está presente. A fila lê `run L6a`, seguida de L6b.
- Controle da testemunha em duas cópias de `253fb085` com
  `tests/check-mutation.sh --only RUN_entrypoint_unguarded check-entrypoint.sh`.
  O sensor íntegro passou nas duas e detectou o mesmo mutante com rc 1.
  Tempos de 3,66 s sem a edição e 3,28 s com uma linha de prosa acrescentada.
  Ambas as chamadas executaram o sensor. Esses tempos caracterizam o controle e
  não são a medição de economia. Logs em `/tmp/sdd-l6a-sample.WS6Hjzqu`.
- Primeiro teste TDD do reúso ficou vermelho antes das funções de prova.
  O cenário verde exige execução inicial, aceite do recibo, queda de elegibilidade
  por mudança de contexto, permissão ou sensor, e reexecução integral com
  recibo disponível. A prova cobre um único perfil aprovado neste incremento.
- I1 fechado em `0b2b7f9f` e I2 em `e5003b1a`. O sensor da chamada confirmou
  default e `--with-mutation` com seleção, `--full` íntegro e caminho de carimbo
  sem catálogo. `check-mutation.sh --anchors` mediu 1028 âncoras aplicáveis.
- A revisão achou divergência entre o contexto da testemunha e o contexto da
  suíte, corrigida em `3de18c3d`. Em `1d760843`, o recibo passou a exigir
  os logs originais e os hashes dos dois. A revisão do delta fechou ambos
  os achados. O Check de reúso confirmou que a perda de um log força execução.
- I3 em medição. Às 12h45, o serviço local
  `sdd-l6a-paired-1d760843.service` iniciou a carga inicial do catálogo de
  `1d760843c7fc87b3895ca6cadfc4ea4caed39226` numa cópia isolada, com 12 jobs.
  `/tmp/sdd-l6a-paired.Dot3FHjH/stages.tsv` aponta a fase e
  `/tmp/sdd-l6a-paired.Dot3FHjH/seed.log` guarda a saída inicial. O ensaio
  faz uma mudança de prosa e compara os dois modos no mesmo candidato.
  `summary.tsv` é gravado perto do fim e `result.rc` registra o retorno
  de cada execução completa do script. A comparação e o tempo da
  REVIEW pós-L5e continuam pendentes. A issue #340 segue aberta.

## Reparo do controle do ensaio · 2026-12-11

- A primeira carga parou com `HARNESS-BROKEN`. O censo da suíte contava
  a nova comparação do caminho de `check-entrypoint.sh` como outra chamada.
  A comparação pelo nome do arquivo preserva o ambiente isolado desse sensor
  e o censo agora confirma uma chamada. A regra de superfície passou de rc 1
  para rc 0. Evidência original em `/tmp/sdd-l6a-paired.Dot3FHjH/seed.log`.
- A suíte rápida registrou uma referência fora de posição no TODO. Atualizada
  para a definição de `adr_next_id`. O sensor confirmou 75 âncoras válidas
  e a mesma contagem na catraca. A fixture de reúso também passou.
- O controle seguinte alcançou a prova de parada no primeiro teste vermelho.
  O isolamento do sensor de entrada havia limpado as variáveis da fixture
  interna. A suíte agora aplica esse isolamento ao diretório do catálogo
  que abriu a execução. A fixture interna simula herdar o contexto externo
  e conserva as variáveis do seu próprio teste. As provas de parada e de
  reúso passaram. Falha original em `/tmp/sdd-l6a-control-repair.vqwfvL08`.
- O controle completo `SDD_MUTANT=1 tests/check-health.sh` passou com rc 0
  em `/tmp/sdd-l6a-control-repair.eDZRQabU`. Às 14h27, a carga inicial
  recomeçou com 12 jobs e o commit `5ea1bf3b551d8de5f45d87f1473b8cb0d610b7bd`.
  Unidade de teste `sdd-l6a-paired-5ea1bf3b.service`, registros em
  `/home/joruge/.local/state/sdd-l6a/paired.YjZ3vaGh/`. A pré-checagem do
  clone confirmou as 75 âncoras. A campanha segue em condução direta.

## Documentos da cópia de mutação · 2026-12-12

- A segunda carga parou no controle de `check-hat.sh` antes de pontuar o catálogo.
  A cópia de mutação não levava `docs/finding-prs.md`, `docs/plan-only.md` e
  `docs/failure-modes.md`, três arquivos que o sensor lê. A mesma lacuna existia
  na base `57d9d055`. Evidência em
  `/home/joruge/.local/state/sdd-l6a/paired.YjZ3vaGh/seed.log`.
- `tests/check-mutation.sh --only CENSUS_templates_count_plan check-hat.sh`
  reproduziu a falha em `/tmp/sdd-l6a-hat-sandbox-before.h62sWIxM`. Após a
  correção, o controle passou e o mutante foi detectado em
  `/tmp/sdd-l6a-hat-sandbox-after.TjccXM85`. O teste de reúso também passou.
- Às 12h43, iniciou o controle da cópia inteira no commit `a951f1e2`, pela
  unidade de teste `sdd-l6a-paired-a951f1e2.service`. O catálogo só inicia
  se esse controle e a execução de um mutante passarem. Registros em
  `/home/joruge/.local/state/sdd-l6a/paired.JKRRudv5/`.

## Três sobreviventes no catálogo · 2026-12-12

- O controle da cópia inteira passou. O catálogo detectou 1025 dos 1028
  mutantes e terminou com rc 1 após 17778,53 s. O ensaio pareado não chegou
  à comparação. Log em `/home/joruge/.local/state/sdd-l6a/paired.JKRRudv5/seed.log`.
- `RUN_read_rules_list_unscanned` também sobreviveu em `check-dry-run.sh`
  isolado. O sensor agora enumera `mapfile` e `readarray` e capturou o
  caso no mesmo caminho. Logs `/tmp/sdd-l6a-dryrun-before.6K7mNlZY` e
  `/tmp/sdd-l6a-dryrun-after.0A6lUknB`.
- `PRE_greenfield_warn_always` foi detectado em execução isolada mesmo antes
  da correção e sobreviveu no catálogo. A fixture usa agora o mesmo
  diagnóstico controlado de npm quando o manifesto existe e quando falta.
  O sensor detectou o mutante e o controle passou em
  `/tmp/sdd-l6a-preflight-after.Kei8SYMC`.
- `WORKER_pr_ready_rewrites_index` passou pela asserção anterior, que
  só comparava o inode. A fixture registra também as travas opcionais
  da chamada Git que lê a pasta da missão. O controle local passou
  por essa asserção e o mutante falhou nela. Recorte salvo em
  `/home/joruge/.local/state/sdd-l6a/paired.vqEE06b9/focused-evidence.txt`.
- As 1028 âncoras do catálogo aplicaram e as 75 referências do TODO passaram.
  Às 19h42, o ensaio do commit `01db70cb` entrou em pré-validação pela
  unidade `sdd-l6a-paired-01db70cb.service`. O log do teste focado
  `/tmp/sdd-l6a-worker-fixture-after.qvcjcWWw` registra o controle verde
  e a detecção do mutante. A carga começou às 19h45 com o mapa de 1025
  matadores. Parou às 20h19 com rc 1 em `control-first-12`, que põe
  `the worker answers from artifacts` primeiro. O catálogo imprimiu a
  saída do controle padrão, o que impediu identificar a asserção
  vermelha após a limpeza da cópia. Registros em
  `/home/joruge/.local/state/sdd-l6a/paired.vqEE06b9/`.

## Diagnóstico do controle reordenado · 2026-12-14

- O teste de regressão exigiu a saída do controle reordenado, a do
  controle padrão quando ele falha e o aviso quando falta o log. Em
  `dff70321`, o catálogo na recusa do score imprime a saída do controle
  que falhou antes de remover a cópia. O arquivo
  `/home/joruge/.local/state/sdd-l6a/paired.rd7u0b28/diagnostic-checks.log`
  registra o HEAD testado e rc 0 para `--anchors`, `--reuse-selftest`,
  âncoras do TODO e ShellCheck.
- A reprodução de `WORKER_handoff_dir_unnormalized` usa o candidato
  `01db70cb` da falha, com o mapa que põe a suíte do worker primeiro.
  Saída em `/home/joruge/.local/state/sdd-l6a/worker-first.NzVLPQDN/probe.log`.
  O serviço de teste `sdd-l6a-paired-dff70321.service` aguarda esse
  resultado e exige controle verde e detecção no passo esperado antes
  da carga de 12 jobs. Usa `a1fabe34` e salva etapas, tempos, logs e
  rc em `/home/joruge/.local/state/sdd-l6a/paired.rd7u0b28/`.

## Prazo da fixture do worker sob carga · 2026-12-15

- A integral de `326ff820` encerrou com rc 1 em `control-first-12`, antes do
  score. O caso positivo passou isolado. Com 12 cópias simultâneas, as 12
  pararam em `TimeoutExpired` após 15 s ao esperar o EXEC da L2 e terminaram
  com `KeyError: '3'`. O terceiro PR simulado ainda não havia sido criado.
  Evidências em `/home/joruge/.local/state/sdd-l6a/headless-positive.EzEsLMRn/`
  e `/home/joruge/.local/state/sdd-l6a/headless-load.f2ztPxJU/`.
- O commit `d6c9f6fd` dá 60 s à espera do runner dentro da fixture. O mesmo
  ensaio de carga passou nas 12 cópias e cada uma integrou os três PRs no
  remoto simulado. Evidência em
  `/home/joruge/.local/state/sdd-l6a/headless-load.t0MUjltC/`.
- O sensor inteiro do worker passou com 142 probes, incluindo os quatro
  cenários headless. O sensor de saúde confirmou a recusa de carimbo com
  sobrevivente. Logs em `/home/joruge/.local/state/sdd-l6a/fixture-checks.THdJshiw/`.
- Depois do reboot, o kernel passou de `7.0.0-42-generic` para
  `7.0.0-44-generic`. Com os mesmos arquivos e modos, o recibo histórico
  deixou de ser elegível e o mutante voltou à execução. Substituir só a
  versão do kernel no cálculo diagnóstico reproduziu a chave histórica.
  O ensaio de execução está em
  `/home/joruge/.local/state/sdd-l6a/changed-input.BLJJ93ZV/unchanged-output/`.
- O serviço `sdd-l6a-paired-d6c9f6fd.service` iniciou a carga de recibo novo
  com 12 jobs, usando o mapa histórico para ordenar. Ao terminar a carga,
  o roteiro cria duas cópias do mesmo commit com uma alteração de prosa,
  compara os vereditos por slug e registra os tempos e as execuções. Registros
  em `/home/joruge/.local/state/sdd-l6a/paired-after-fixture.xXTgx5ie/`.
  I3 e a medição separada da REVIEW pós-L5e seguem pendentes.

## Catálogo adiado para a rodada final · 2026-12-15

- O dono adiou os testes de mutação do `sdd_agents` até zerar as tarefas da
  campanha. O serviço `sdd-l6a-paired-d6c9f6fd.service` foi parado às 11h38
  durante a carga inicial. `result.rc` registra 143 e `stages.tsv` termina em
  `seed`. A carga não publicou resultado completo, e o par seletiva/integral
  fica pendente junto com o I3. Os logs do ensaio e as provas funcionais
  anteriores continuam disponíveis nos caminhos acima.

## Entrega opt-in antes do piloto final · 2026-12-15

- Na retomada solicitada pelo dono, I3 passa a medir a proteção do padrão.
  A fixture de `check-health.sh` registrou `1:0:1:0` antes do reparo e
  exigiu `0:0:1:0` para catálogo padrão, `--full`, piloto e chave já
  medida, com rc 0 nas quatro chamadas. O Check passou após `fac880bc`.
  Evidência em `/home/joruge/.local/state/sdd-l6a/opt-in.9Xfbzsv9/`.
- O ensaio pareado e a decisão de mudar o padrão ficam na issue #340.
  A publicação usa a regra de missões do kit em `commands/sdd-worker.md`.
  O carimbo de mutação e a comprovação de ganho ficam para a rodada final.
