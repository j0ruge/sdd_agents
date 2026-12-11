# Extrato para o aceite da L5e

O rascunho materializado está integrado em `34de0bba5f3ef2c8a77ae74bbd7c01925985d87f`, na branch `feat/sdd-delta-checks`, sobre a base `0ad6113ea4acf919ff829a72f0ebed4d5886d6c5` do PR #551. A revalidação do planner devolveu `READY` após confirmar as três correções e as quatro decisões registradas do grill. A decisão arquitetural está em `docs/adr/0029-selective-review-check-replay.md`, com vínculo validado pelo gate de PLAN.

- I1 mede a seleção por Check no par real da L5c. Exige os oito Checks na primeira rodada e os dez no controle integral da segunda. R1 e R2 executam nos dois modos da segunda rodada e ao menos um Check anterior é poupado com o mesmo veredito.
- I2 liga a seleção à REVIEW e mede falhas e integração independente no HEAD publicado com `review-ci` e `pr-ready`.
- I3 mede em ensaio pareado uma repetição integral de `TEST_CMD` evitada no mesmo SHA e contexto. O CI de integração executa a própria suíte no HEAD publicado.

Os ensaios reais ficam divididos em etapas retomáveis com identidade e resultado por etapa. O incremento permanece pendente até completar sua prova e vai ao dono se o piloto não demonstrar o ganho exigido.

Forma e vínculos de risco passaram. Antes da aprovação, `--red` confirmou três Checks pendentes no candidato integrado com as fixtures verdes e as marcas nominais novas ausentes.

| Check | Observado | Esperado |
|---|---|---|
| I1 | `0 0` | `0 1` |
| I2 | `0 0 0 0` | `0 1 0 1` |
| I3 | `0 0 0 0` | `0 1 0 1` |
