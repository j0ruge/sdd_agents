---
missao: 20261216-l6h-mcp-do-chapeu
fase: REVIEW
status: done
rodada: 4
data: 2026-12-16 09:00
gate: "TEST_CMD tests/run-all.sh executado em bd8f53388dad99321b1d5f597debfef381e87ec1 com rc 0. I1, R1, R2 e R3 passaram nesse SHA."
reviewed_head: bd8f53388dad99321b1d5f597debfef381e87ec1
---

# Review · L6h · Portas de lançamento

O boot usa a seleção autorizada que a fase recebe. A validação
recusa nomes que o lançador suprime. O adaptador Codex transporta
a definição privada em blocos, preservando as variáveis extras de
cada servidor e o ambiente padrão do harness.

## Provas

- QA no Codex e REVIEW no host executaram `tests/run-all.sh` no SHA
  `bd8f53388dad99321b1d5f597debfef381e87ec1` com rc 0. I1, R1, R2 e R3 também passaram.
  [Suítes e Checks](evidence-L6h.md#suítes-e-checks)
- Os testes focados mediram boot, reserva, valores grandes e o isolamento
  entre servidores. [Testes](evidence-L6h.md#testes-do-adaptador) ·
  [Jornada nas CLIs](evidence-L6h.md#portas-de-lançamento)

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"I1","head":"bd8f53388dad99321b1d5f597debfef381e87ec1","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R1","head":"bd8f53388dad99321b1d5f597debfef381e87ec1","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R2","head":"bd8f53388dad99321b1d5f597debfef381e87ec1","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l6h-mcp-do-chapeu","id":"R3","head":"bd8f53388dad99321b1d5f597debfef381e87ec1","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0","got":"0 0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O boot e a fase reutilizam a seleção e a validação do catálogo. |
| Type Safety | A | A entrada reservada é validada na seleção e cada bloco é serializado em ASCII. |
| Error Handling | A | Recusas da configuração identificam o servidor antes de abrir a fase. |
| Security | A | A projeção envia variáveis adicionais só ao servidor escolhido e preserva a filtragem do provedor. |
| Performance | A | O launcher continua a executar diretamente o servidor autorizado. |
| Test Coverage | A | As suítes e os quatro Checks passaram no SHA registrado. |
| Documentation | A | O contrato e as evidências estão acessíveis na árvore deste PR. |
| Overall | A | Os controles reproduziram os três casos de execução e passaram depois da correção. |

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


## Logs de QA e revisão

As duas execuções de `tests/run-all.sh` no SHA `bd8f53388dad99321b1d5f597debfef381e87ec1` terminaram com rc 0.
[Log de QA](evidence/qa-suite.txt) · [Log de REVIEW](evidence/review-suite.txt)

review-disposition comment PRRC_kwDOT4v71c8AAAABJsY9Yg 775b51e8a9ecd7801d35b8c3b312737e5659f915 d76d4c8a1b8d4dd1453d5120ac766d4aa92079a2 O handoff EXEC distingue as variáveis adicionais das variáveis padrão, como PATH.
review-disposition comment PRRC_kwDOT4v71c8AAAABJsY7lQ bc3424e2825888fef36a07c7daf7655ebb1b9212 d76d4c8a1b8d4dd1453d5120ac766d4aa92079a2 A QA e as revisões apontam para os logs completos das duas suítes no repositório, com caminhos locais normalizados.
