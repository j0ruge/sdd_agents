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
