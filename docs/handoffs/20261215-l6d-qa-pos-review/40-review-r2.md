---
missao: 20261215-l6d-qa-pos-review
fase: REVIEW
status: done
data: 2026-12-15 16:34
gate: "Os Checks de I1 e R1 imprimiram 1 em 7694106f. A revisão independente confirmou o delta do runner e os quatro pontos do CodeRabbit foram tratados."
rodada: 2
reviewed_head: 7694106fabcf962d287c862a81e227d4de5be26b
---

# Review · Árvore candidata e caminhos canônicos

## TL;DR

R1 compara o commit avaliado com toda a árvore do candidato. A normalização mantém
o resultado ao chamar a missão com barra inicial. O manual e o handoff de QA registram
o contrato e a contagem de retornos a `QA:exec` no fixture.

## Provas

As duas regressões foram observadas na base da rodada anterior. Com a correção,
`tests/check-gates.sh` verifica o veredito com caminho canônico e alias e rejeita uma
alteração posterior a um `R<n>` restrito ao handoff. `tests/check-dry-run.sh` mostra zero
retornos ao reteste para o alias de uma correção só de handoff e um retorno para o
candidato com alteração posterior fora do handoff.

Os Checks de I1 e R1 foram reexecutados no delta `86b0b671..7694106f`. A varredura regex
e Gitleaks encontrou zero credenciais e zero erros. Evidências em
`/home/joruge/.local/state/sdd-l6d.O8o6Orc3/`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"I1","head":"7694106fabcf962d287c862a81e227d4de5be26b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261215-l6d-qa-pos-review","id":"R1","head":"7694106fabcf962d287c862a81e227d4de5be26b","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A mesma comparação cobre a árvore inteira e preserva a responsabilidade de cada artefato. |
| Type Safety | A | As comparações Git usam caminhos relativos normalizados e SHAs validados. |
| Error Handling | A | A revisão exige revalidação quando existe mudança fora do handoff e a evidência está defasada. |
| Security | A | A varredura do delta passou e a comparação mantém o diff externo desativado. |
| Performance | A | O alias mantém zero retornos ao reteste em mudanças restritas ao handoff. |
| Test Coverage | A | I1 e R1 passaram com os dois controles que falhavam antes da correção. |
| Documentation | A | O manual tem uma regra coerente e o handoff registra os resultados da projeção. |
| Overall | A | O delta preserva o fluxo de QA e cobre os casos reportados na revisão. |

## Disposições

review-disposition review 6358263859 59e31590d427af727251f9277292fcbd203a877b 86b0b67158145f347c232cb24b76c4de3df4df27 O Copilot registrou falta de cota para revisar este SHA. A mensagem é um aviso operacional.

review-disposition review 6358475340 c56c98e96a0da64a5105ed40768170a317b25433 7694106fabcf962d287c862a81e227d4de5be26b R1 trata a comparação com HEAD, os caminhos canônicos, a regra no manual e a medição do fixture. As quatro disposições abaixo registram as provas por achado.

review-disposition thread PRRT_kwDOT4v71c7Embnn 5218be6ebca8ab757584866d27f62538484b5eaf 3aad3011971cf6ca8452373e22ebec296a45c3f2 Os caminhos da missão e do artefato são normalizados antes das consultas Git. Os controles com barra inicial preservam a decisão nas duas rotas.

review-disposition thread PRRT_kwDOT4v71c7Embny d1a233898e358589a1d7e1b77b0fc5772da658df 3aad3011971cf6ca8452373e22ebec296a45c3f2 O delta usa HEAD, inclusive quando o commit registrado no checkpoint altera só um handoff. A projeção voltou de QA:close para QA:exec no caso de alteração posterior.

review-disposition thread PRRT_kwDOT4v71c7Embn6 08675b3c1736585735092301615a38724ce1113f 7694106fabcf962d287c862a81e227d4de5be26b O handoff de QA registra as contagens de retorno ao reteste na base e na correção para cada cenário medido.

review-disposition thread PRRT_kwDOT4v71c7EmboA 9a96cbfaef17797d2090fd07bf0774df55c9ea5f 3aad3011971cf6ca8452373e22ebec296a45c3f2 O manual referencia uma regra comum de revalidação de R e descreve a comparação com o candidato.
