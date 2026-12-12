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
