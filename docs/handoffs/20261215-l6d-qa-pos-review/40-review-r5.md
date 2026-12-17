---
missao: 20261215-l6d-qa-pos-review
fase: REVIEW
status: done
data: 2026-12-15 18:31
gate: "I1 a R4 imprimiram 1. O sensor de QA reproduziu o veredito indevido para uma mudança de submódulo e passou com a comparação explícita. O handoff registra a candidata avaliada."
rodada: 5
reviewed_head: e463098e46a486cbb922d3d9dcf08d043573e4a8
---

# Review · Submódulos e evidência da candidata

## TL;DR

A comparação de QA inclui mudanças de commits de submódulo mesmo quando a configuração
de visualização do Git as omite. O handoff de QA registra a candidata que inclui a
correção do fixture de reúso e o novo sensor.

## Provas

O sensor reproduziu o veredito indevido com `diff.ignoreSubmodules=all`: a alteração
do gitlink preservava o relatório fechado. Com a comparação explícita, o mesmo
cenário pede revalidação e o cenário que só altera o handoff segue para REVIEW.

Antes da atualização do handoff, `sdd why 20261215-l6d-qa-pos-review QA`
identificou R3 como correção posterior à árvore avaliada. O novo handoff registra
`670a96b3`. Os cinco Checks foram reexecutados no delta publicado.
O diretório de provas é `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"I1","head":"e463098e46a486cbb922d3d9dcf08d043573e4a8","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R1","head":"e463098e46a486cbb922d3d9dcf08d043573e4a8","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R2","head":"e463098e46a486cbb922d3d9dcf08d043573e4a8","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R3","head":"e463098e46a486cbb922d3d9dcf08d043573e4a8","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R4","head":"e463098e46a486cbb922d3d9dcf08d043573e4a8","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A comparação existente passa a fixar também o comportamento para gitlinks. |
| Type Safety | A | O handoff identifica o SHA completo da árvore avaliada. |
| Error Handling | A | O teste reproduz a configuração que ocultava a mudança e confirma o retorno à QA. |
| Security | A | A comparação continua sem diff externo e a varredura do delta passou. |
| Performance | A | A revisão de alterações restritas ao handoff preserva o veredito anterior. |
| Test Coverage | A | O sensor mede tanto o aceite da revisão avaliada quanto a invalidação após a mudança do submódulo. |
| Documentation | A | Os artefatos citam a candidata, a medição e o alcance do ajuste. |
| Overall | A | O delta passou pelos cinco Checks e pelas verificações focais. |

## Disposições

review-disposition review 6358263859 59e31590d427af727251f9277292fcbd203a877b 86b0b67158145f347c232cb24b76c4de3df4df27 O Copilot registrou falta de cota para revisar este SHA. A mensagem é um aviso operacional.

review-disposition review 6358475340 c56c98e96a0da64a5105ed40768170a317b25433 7694106fabcf962d287c862a81e227d4de5be26b R1 trata a comparação com HEAD, os caminhos canônicos, a regra no manual e a medição do fixture. As quatro disposições abaixo registram as provas por achado.

review-disposition thread PRRT_kwDOT4v71c7Embnn 5218be6ebca8ab757584866d27f62538484b5eaf 3aad3011971cf6ca8452373e22ebec296a45c3f2 Os caminhos da missão e do artefato são normalizados antes das consultas Git. Os controles com barra inicial preservam a decisão nas duas rotas.

review-disposition thread PRRT_kwDOT4v71c7Embny a646779207f969fef253f51ce1fe3db90c2fc498 3aad3011971cf6ca8452373e22ebec296a45c3f2 O delta usa HEAD, inclusive quando o commit registrado no checkpoint altera só um handoff. A projeção voltou de QA:close para QA:exec no caso de alteração posterior. O CodeRabbit confirmou a correção no tópico.

review-disposition thread PRRT_kwDOT4v71c7Embn6 3b74a414adb7fbe443f20c56490ba86f01f6ac9f 7694106fabcf962d287c862a81e227d4de5be26b O handoff de QA registra as contagens de retorno ao reteste na base e na correção para cada cenário medido. O CodeRabbit confirmou a correção no tópico.

review-disposition thread PRRT_kwDOT4v71c7EmboA 4e19b95e2ca3529f2b5eb779a77ed5d98a2109de 3aad3011971cf6ca8452373e22ebec296a45c3f2 O manual referencia uma regra comum de revalidação de R e descreve a comparação com o candidato. O CodeRabbit confirmou a correção no tópico.

review-disposition review 6358857731 0fe930312e19060a48e29742ae8833f7dca3a704 e605513915d7f84fb67d2b6b7d183826a2faf980 R2 cobre a evidência defasada por um commit de produto posterior ao reteste. O teste reproduziu a passagem indevida e confirmou a reabertura da QA com a correção.

review-disposition thread PRRT_kwDOT4v71c7EnKfW 4d68f5e311e8e95b90ad176bfa1b0dbbff2b48e4 e605513915d7f84fb67d2b6b7d183826a2faf980 Toda reutilização usa o delta até HEAD. Os sensores verificaram o novo commit, o relatório antigo, o fechamento e a restauração da árvore avaliada.

review-disposition review 6360309911 1bc34481e3ed34922e5ab34c04f679db927b9e09 e463098e46a486cbb922d3d9dcf08d043573e4a8 R4 inclui gitlinks na comparação e registra a candidata reavaliada em 30-handoff-qa.md. Os dois tópicos registram as provas.

review-disposition thread PRRT_kwDOT4v71c7Ep7E8 0f5579d4d5c51062cc468e6c4b4135d0c5b2caff 670a96b322e56b2214fb82dbb70def1ebe482e5a O sensor reproduziu a omissão de gitlinks com diff.ignoreSubmodules=all e confirmou o retorno à QA com a comparação explícita.

review-disposition thread PRRT_kwDOT4v71c7Ep7FB 87091cce736265f18b335cde849fcb2df862608d e463098e46a486cbb922d3d9dcf08d043573e4a8 O handoff de QA registra a candidata que inclui R3 e R4. Os sensores de gate e de reúso da suíte foram reexecutados.
