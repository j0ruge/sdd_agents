---
missao: 20261216-l6h-mcp-do-chapeu
fase: REVIEW
status: done
rodada: 3
data: 2026-12-16 08:17
gate: "TEST_CMD tests/run-all.sh executado em 182d49776671b1c726d3318d117b853c0d26b18e com rc 0. I1, R1 e R2 passaram nesse SHA."
reviewed_head: 182d49776671b1c726d3318d117b853c0d26b18e
---

# Review · L6h · Escopo das variáveis exportadas

A revisão Codex no SHA `cb7e58ee3c1efc40b21f5e809c1365ce0b109a22` mostrou que a limpeza do
ambiente do provedor descartava variáveis de Git que o catálogo
autorizava. O lançador passa os valores ao servidor escolhido com
a filtragem do provedor e da shell do modelo preservada.

## Provas

- A QA no Codex e a revisão no host executaram `tests/run-all.sh` com rc 0
  no SHA `182d49776671b1c726d3318d117b853c0d26b18e`. [QA](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-qa-gate-suite.log) ·
  [Revisão](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-review-exact-suite.log).
- I1, R1 e R2 passaram no mesmo SHA.
  [Checks](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-review-checkpoint.log).
- A jornada real comprovou o marcador Git no servidor autorizado e sua
  ausência no provedor. O teste de adaptador iniciou dois servidores e
  mediu o isolamento dos valores. [Jornada](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-review-native-proof.log) ·
  [Adaptador](/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6h-r3-codex-unit-green.log).

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"I1","head":"182d49776671b1c726d3318d117b853c0d26b18e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R1","head":"182d49776671b1c726d3318d117b853c0d26b18e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R2","head":"182d49776671b1c726d3318d117b853c0d26b18e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O lançador reutiliza a definição de cada servidor. |
| Type Safety | A | Os nomes continuam validados antes de preparar o ambiente. |
| Error Handling | A | Uma variável indisponível recusa o lançamento e identifica o servidor. |
| Security | A | Os valores chegam somente ao servidor selecionado. As proteções do provedor e da shell permanecem. |
| Performance | A | A correção usa o mesmo processo de lançamento STDIO. |
| Test Coverage | A | A suíte e os Checks passaram. A jornada cobriu as duas CLIs e o sensor cobriu dois servidores simultâneos. |
| Documentation | A | O esquema registra como a variável de Git é encaminhada. |
| Overall | A | O reteste demonstrou o encaminhamento e o isolamento esperados. |

## Disposições

review-disposition review 6368483249 0a8f1b6bf12e57dad346465e402822c8b19e69c0 e0e3591e9258b3ada3503f6d3636d4882f8a944c O aviso do Copilot registra cota insuficiente para revisar o SHA publicado.
review-disposition review 6368755124 95b0f36590d48ef1fbbe26d4b01864938b0848e8 d668f161c301364965feb6a89a195afb2e642c13 Os argumentos privados saíram do argv do Codex e do timeout. O prompt permite a mesma seleção que o runner aplicou.
review-disposition thread PRRT_kwDOT4v71c7E6HV2 bc89bef0d8c704f03c9c24280bde1024a8117fd5 d668f161c301364965feb6a89a195afb2e642c13 O catálogo aceita nomes exportados. A fixture real registrou a variável escolhida e a ausência da alheia no servidor Codex.
review-disposition thread PRRT_kwDOT4v71c7E6HWC 85b5e068717d655fa3869e6ef08c2f3cacb1db80 d668f161c301364965feb6a89a195afb2e642c13 Uma definição ausente ou inválida identifica o servidor recusado. A matriz verifica o diagnóstico sem os argumentos.
review-disposition thread PRRT_kwDOT4v71c7E6HWK 61def8330c4ca5a7a61b037f0a23d6976ab524d6 d668f161c301364965feb6a89a195afb2e642c13 A suíte mede 25 caminhos de lint, 24 de pipefail, 19 sensores de prefixo e 20 pontos de entrada Git. A fixture de pipefail acompanha o piso.
review-disposition review 6369571887 7948d223114df886d87efdf06faafb86bb4d78fa 6ca8b410a840f9395139413aa1b2ef4d22c78882 O launcher encaminha as variáveis nomeadas ao servidor. O provedor e a shell mantêm a filtragem de Git.
review-disposition thread PRRT_kwDOT4v71c7E7iV0 8a1b4189d4ff0be257953ef3faa6a0438b872a4c 6ca8b410a840f9395139413aa1b2ef4d22c78882 O launcher encaminha as variáveis nomeadas ao servidor. O provedor e a shell mantêm a filtragem de Git.
