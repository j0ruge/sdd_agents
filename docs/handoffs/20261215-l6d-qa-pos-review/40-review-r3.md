---
missao: 20261215-l6d-qa-pos-review
fase: REVIEW
status: done
data: 2026-12-15 16:57
gate: "I1, R1 e R2 imprimiram 1. A revisão verificou o retorno à QA após um commit posterior ao reteste e o reaproveitamento quando a árvore avaliada é restaurada."
rodada: 3
reviewed_head: 01f4b954ad3a3c8f7a0a0d09c5f7a58f39fe5c73
---

# Review · Revalidação após reteste

## TL;DR

R2 usa a comparação até HEAD antes de reaproveitar qualquer evidência de uma correção
da REVIEW. O relatório e o handoff precisam cobrir o candidato, inclusive após outro
commit de produto. Restaurar a árvore avaliada reaproveita a evidência já registrada.

## Provas

`tests/check-dry-run.sh` reproduziu o passo de fechamento indevido na base de R2.
Com `e6055139`, um commit posterior ao reteste envia a jornada de volta a `QA:exec`.
A reversão que restaura a árvore avaliada mantém `QA:close`. `tests/check-gates.sh`
confirmou que um novo fechamento com relatório antigo continua exigindo reteste.

Os Checks de I1, R1 e R2 foram reexecutados no candidato `01f4b954`. A varredura regex
e Gitleaks do delta teve zero achados e zero erros. A comparação dos três tópicos
fechados pelo CodeRabbit confirmou o texto original seguido pelo reconhecimento de
`3aad301` a `3f05aca`. Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"I1","head":"01f4b954ad3a3c8f7a0a0d09c5f7a58f39fe5c73","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R1","head":"01f4b954ad3a3c8f7a0a0d09c5f7a58f39fe5c73","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R2","head":"01f4b954ad3a3c8f7a0a0d09c5f7a58f39fe5c73","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | Todos os caminhos de reaproveitamento dependem da mesma comparação com HEAD. |
| Type Safety | A | O candidato usa o SHA comprovado e o caminho relativo validado na rodada anterior. |
| Error Handling | A | A QA volta ao reteste quando o relatório ou o fechamento ficaram defasados. |
| Security | A | A varredura confirmou o delta e a comparação usa a árvore Git sem diff externo. |
| Performance | A | A comparação do candidato é feita uma vez por artefato, e a árvore restaurada preserva a evidência. |
| Test Coverage | A | Os controles cobrem o commit posterior, a restauração e os dois artefatos de QA. |
| Documentation | A | O manual e o handoff descrevem a revalidação após outro commit. |
| Overall | A | A revisão independente confirmou o ajuste e os Checks passaram. |

## Disposições

review-disposition review 6358263859 59e31590d427af727251f9277292fcbd203a877b 86b0b67158145f347c232cb24b76c4de3df4df27 O Copilot registrou falta de cota para revisar este SHA. A mensagem é um aviso operacional.

review-disposition review 6358475340 c56c98e96a0da64a5105ed40768170a317b25433 7694106fabcf962d287c862a81e227d4de5be26b R1 trata a comparação com HEAD, os caminhos canônicos, a regra no manual e a medição do fixture. As quatro disposições abaixo registram as provas por achado.

review-disposition thread PRRT_kwDOT4v71c7Embnn 5218be6ebca8ab757584866d27f62538484b5eaf 3aad3011971cf6ca8452373e22ebec296a45c3f2 Os caminhos da missão e do artefato são normalizados antes das consultas Git. Os controles com barra inicial preservam a decisão nas duas rotas.

review-disposition thread PRRT_kwDOT4v71c7Embny a646779207f969fef253f51ce1fe3db90c2fc498 3aad3011971cf6ca8452373e22ebec296a45c3f2 O delta usa HEAD, inclusive quando o commit registrado no checkpoint altera só um handoff. A projeção voltou de QA:close para QA:exec no caso de alteração posterior. O CodeRabbit confirmou a correção no tópico.

review-disposition thread PRRT_kwDOT4v71c7Embn6 3b74a414adb7fbe443f20c56490ba86f01f6ac9f 7694106fabcf962d287c862a81e227d4de5be26b O handoff de QA registra as contagens de retorno ao reteste na base e na correção para cada cenário medido. O CodeRabbit confirmou a correção no tópico.

review-disposition thread PRRT_kwDOT4v71c7EmboA 4e19b95e2ca3529f2b5eb779a77ed5d98a2109de 3aad3011971cf6ca8452373e22ebec296a45c3f2 O manual referencia uma regra comum de revalidação de R e descreve a comparação com o candidato. O CodeRabbit confirmou a correção no tópico.

review-disposition review 6358857731 0fe930312e19060a48e29742ae8833f7dca3a704 e605513915d7f84fb67d2b6b7d183826a2faf980 R2 cobre a evidência defasada por um commit de produto posterior ao reteste. O teste reproduziu a passagem indevida e confirmou a reabertura da QA com a correção.

review-disposition thread PRRT_kwDOT4v71c7EnKfW 4d68f5e311e8e95b90ad176bfa1b0dbbff2b48e4 e605513915d7f84fb67d2b6b7d183826a2faf980 Toda reutilização usa o delta até HEAD. Os sensores verificaram o novo commit, o relatório antigo, o fechamento e a restauração da árvore avaliada.
