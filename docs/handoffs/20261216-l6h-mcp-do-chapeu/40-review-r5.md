---
missao: 20261216-l6h-mcp-do-chapeu
fase: REVIEW
status: done
rodada: 5
data: 2026-12-16 09:47
gate: "A revisão de documentação em 63a45b0c877b4b325b2bf1c407d9059e71324a4b conferiu os resultados das portas, a regra dos nomes reservados e os quatro Checks executados nesse SHA."
reviewed_head: 63a45b0c877b4b325b2bf1c407d9059e71324a4b
---

# Review · L6h · Evidência de retry e close

A última revisão pediu as jornadas de retry e close previstas no
plano. As duas CLIs reais executaram retry e recusaram outra sessão
após a retirada do catálogo. O Claude real executou close com GitHub
e Jira simulados. A regra do kit registra os nomes reservados.

## Provas

- O teste de terminal executou as portas em `781c8954379d8f4a393699efeb1c63ab62ff1274`. A tabela
  registra rc, inventário Claude, identidade Codex e contagens.
  [Jornadas](evidence-L6h.md#jornada-por-porta)
- A suíte funcional da R4 passou em `bd8f53388dad99321b1d5f597debfef381e87ec1`.
  Os quatro Checks foram novamente executados em `63a45b0c877b4b325b2bf1c407d9059e71324a4b`.
  [Suítes](evidence-L6h.md#suítes-e-checks)

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"I1","head":"63a45b0c877b4b325b2bf1c407d9059e71324a4b","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R1","head":"63a45b0c877b4b325b2bf1c407d9059e71324a4b","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R2","head":"63a45b0c877b4b325b2bf1c407d9059e71324a4b","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R3","head":"63a45b0c877b4b325b2bf1c407d9059e71324a4b","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0","got":"0 0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A regra descreve o caminho efetivo da validação. |
| Type Safety | A | A tabela registra rc e contagens em cada entrada. |
| Error Handling | A | O caso de catálogo retirado foi recusado antes da próxima sessão. |
| Security | A | A regra registra os nomes reservados e a admissão pela seleção de STDIO. |
| Performance | A | O caso de catálogo retirado teve zero requisições ao provedor na nova tentativa. |
| Test Coverage | A | O terminal real mede run, retry, recusa antes de retry e close. |
| Documentation | A | Os resultados e os logs estão vinculados na árvore pública. |
| Overall | A | O plano de prova foi conferido por porta e harness. |

## Disposições

review-disposition review 6368483249 0a8f1b6bf12e57dad346465e402822c8b19e69c0 e0e3591e9258b3ada3503f6d3636d4882f8a944c O aviso do Copilot registra cota insuficiente para revisar o SHA publicado.
review-disposition review 6368755124 95b0f36590d48ef1fbbe26d4b01864938b0848e8 d668f161c301364965feb6a89a195afb2e642c13 Os argumentos privados saíram do argv do Codex e do timeout. O prompt permite a mesma seleção que o runner aplicou.
review-disposition thread PRRT_kwDOT4v71c7E6HV2 bc89bef0d8c704f03c9c24280bde1024a8117fd5 d668f161c301364965feb6a89a195afb2e642c13 O catálogo aceita nomes exportados. A fixture real registrou a variável escolhida e a ausência da alheia no servidor Codex.
review-disposition thread PRRT_kwDOT4v71c7E6HWC 85b5e068717d655fa3869e6ef08c2f3cacb1db80 d668f161c301364965feb6a89a195afb2e642c13 Uma definição ausente ou inválida identifica o servidor recusado. A matriz verifica o diagnóstico sem os argumentos.
review-disposition thread PRRT_kwDOT4v71c7E6HWK 61def8330c4ca5a7a61b037f0a23d6976ab524d6 d668f161c301364965feb6a89a195afb2e642c13 A suíte mede 25 caminhos de lint, 24 de pipefail, 19 sensores de prefixo e 20 pontos de entrada Git. A fixture de pipefail acompanha o piso.
review-disposition review 6369571887 7948d223114df886d87efdf06faafb86bb4d78fa 6ca8b410a840f9395139413aa1b2ef4d22c78882 O launcher encaminha as variáveis nomeadas ao servidor. O provedor e a shell mantêm a filtragem de Git.
review-disposition thread PRRT_kwDOT4v71c7E7iV0 8a1b4189d4ff0be257953ef3faa6a0438b872a4c 6ca8b410a840f9395139413aa1b2ef4d22c78882 O launcher encaminha as variáveis nomeadas ao servidor. O provedor e a shell mantêm a filtragem de Git.
review-disposition review 6370205209 7075d47f0e287c2a9a1490589b5ae16f0bed0e4e bd8f53388dad99321b1d5f597debfef381e87ec1 As três portas de lançamento foram corrigidas e os relatórios apontam para evidências públicas verificáveis.
review-disposition thread PRRT_kwDOT4v71c7E8uAn bb642e2841897bf8f52376f1f0d3291abf4f9c69 7711d583bd068016f432327a4cd7b852f0e4d051 O boot valida a mesma seleção que a fase e imprime os servidores autorizados.
review-disposition thread PRRT_kwDOT4v71c7E8uAu 4c06a5c3ccdc15e48a46f0beeb731dd362cc7acb 7711d583bd068016f432327a4cd7b852f0e4d051 A definição privada viaja em blocos. O controle encaminha duas variáveis de 70.000 bytes com rc 0.
review-disposition thread PRRT_kwDOT4v71c7E8uA3 90c85aee5a3054704a447b2daa22a4864efa5f4d 7711d583bd068016f432327a4cd7b852f0e4d051 A seleção recusa antecipadamente nomes removidos pela porta de execução ou pelo close.
review-disposition thread PRRT_kwDOT4v71c7E8uA- 22e665bb3443f6f7bf2a2a6d5b15371b878be762 bd8f53388dad99321b1d5f597debfef381e87ec1 O esquema distingue as variáveis adicionais escolhidas das variáveis padrão do harness.
review-disposition thread PRRT_kwDOT4v71c7E8uBB 95fb79a72284f0bae5bb6815347e6acbf20ee8a8 bd8f53388dad99321b1d5f597debfef381e87ec1 A revisão limita o diagnóstico por nome às recusas de configuração.
review-disposition thread PRRT_kwDOT4v71c7E8uBC 744eaec88d6549e2a45b22b17c0e6687285b9d0f bd8f53388dad99321b1d5f597debfef381e87ec1 O artefato rastreado inclui o resultado público sanitizado e os relatórios apontam para ele.
review-disposition comment PRRC_kwDOT4v71c8AAAABJsY9Yg 775b51e8a9ecd7801d35b8c3b312737e5659f915 d76d4c8a1b8d4dd1453d5120ac766d4aa92079a2 O handoff EXEC distingue as variáveis adicionais das variáveis padrão, como PATH.
review-disposition comment PRRC_kwDOT4v71c8AAAABJsY7lQ bc3424e2825888fef36a07c7daf7655ebb1b9212 d76d4c8a1b8d4dd1453d5120ac766d4aa92079a2 A QA e as revisões apontam para os logs completos das duas suítes no repositório, com caminhos locais normalizados.
review-disposition review 6371309216 ab2ceed3516d552d2d3c9aa17f7aa8b66d6349a0 63a45b0c877b4b325b2bf1c407d9059e71324a4b A regra de anatomia registra os nomes reservados. A tabela pública registra as três portas com CLIs reais, respostas, rc e contagens.
review-disposition thread PRRT_kwDOT4v71c7E-vEy 0213143ab87eaa55466599dcb6f004994d112df8 63a45b0c877b4b325b2bf1c407d9059e71324a4b As seções Ferramentas e Sandboxes documentam a recusa antecipada dos nomes suprimidos pela porta.
review-disposition thread PRRT_kwDOT4v71c7E-vE6 2c9b2693b6bf238ffb568799590bb6a4b634c43e 63a45b0c877b4b325b2bf1c407d9059e71324a4b O retry foi exercitado com as duas CLIs reais. O close usou Claude real e Jira e PR simulados.
review-disposition thread PRRT_kwDOT4v71c7E-vFD 3588282cd086338dfcc0519c86c163380b28b6ec 63a45b0c877b4b325b2bf1c407d9059e71324a4b A tabela pública registra rc, init de Claude, chamada Codex e contagens de cada instância.

review-disposition comment PRRC_kwDOT4v71c8AAAABJs9C-w c3f642b580156e2b2f1457fcb2cfbde10c0b3207 63a45b0c877b4b325b2bf1c407d9059e71324a4b O CodeRabbit confirmou a correção da regra de nomes reservados e o GitHub registrou o tópico resolvido.
