---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 9
status: done
data: 2026-12-29 15:46
gate: "tests/run-all.sh (TEST_CMD) executado integralmente em 7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d com árvore limpa, rc 0 em 454 s, suite green. Dezessete Checks no mesmo SHA, rc 0 em 469 s. A em todos os critérios."
reviewed_head: 7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d
---

# Review — rodada r9 — Limpeza pós-merge da L8b

## TL;DR

Rodada sobre o PR #675. Saem os 13 itens entregues pelo #674, quatro viram decisão registrada, entra um achado e outro
ganha a primeira volta. A catraca fecha em 20. A em todos os critérios.

## Nota da rodada

- **Escopo:** tudo o que o PR muda sobre a `main`, de `5b713ca4cb7e06a5739257fab46277df7c8e54e8` a `7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d`.
- **Quem leu:** um subagente `sdd-reviewer` do Claude, só leitura.
- **Suíte:** `tests/run-all.sh`, rodada pelo worker no SHA revisado, rc 0 em 454 s.
- **Checks:** `check-checkpoint.sh --green` com `--review`, logo depois da suíte, rc 0 em 469 s.
- **Copilot:** sem cota nesta campanha. Um review dele, quando existe, está nos registros abaixo.

| ID | Decisão | Esperado | Obtido | rc |
|---|---|---|---|---|
| I1 | `executed` | `0 1` | `0 1` | 0 |
| I2 | `executed` | `0 1` | `0 1` | 0 |
| I3 | `executed` | `0 1 0 1` | `0 1 0 1` | 0 |
| I4 | `executed` | `0 1` | `0 1` | 0 |
| I5 | `executed` | `0 1` | `0 1` | 0 |
| I6 | `executed` | `0 1 0 1` | `0 1 0 1` | 0 |
| F1 | `executed` | `0 1 1` | `0 1 1` | 0 |
| R1 | `executed` | `0 1 1 1` | `0 1 1 1` | 0 |
| R2 | `executed` | `0 1 1 1` | `0 1 1 1` | 0 |
| R3 | `executed` | `0 1 0 1` | `0 1 0 1` | 0 |
| R4 | `executed` | `0 1 1 1 1 1` | `0 1 1 1 1 1` | 0 |
| R5 | `executed` | `0 1 1` | `0 1 1` | 0 |
| F2 | `executed` | `0 1 1 1` | `0 1 1 1` | 0 |
| R6 | `executed` | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F3 | `executed` | `0 1 1 1` | `0 1 1 1` | 0 |
| R7 | `executed` | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F4 | `executed` | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R7","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F4","head":"7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d","round":9,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O diff toca só `TODO.md` e a catraca, com 13 linhas novas e 126 removidas, e a subseção esvaziada manteve o título. |
| Type Safety | A | Nenhum código tipado mudou, e a linha `todo-findings 20` segue legível pelo `--findings-baseline`. |
| Error Handling | A | Nenhum caminho de erro mudou, e o `check-todo.sh --check` deu rc 0 sem violação nova contra `5b713ca4`. |
| Security | A | A varredura por regex e gitleaks leu as 13 linhas novas e terminou com zero achados e zero erros. |
| Performance | A | Nenhum comando nem etapa da suíte mudou nos dois commits da limpeza. |
| Test Coverage | A | Suíte e 17 Checks com rc 0 no commit revisado, e as 20 âncoras do backlog medidas no alvo. |
| Documentation | A | Os 13 hashes são ancestrais da `main` e os quatro decididos têm evidência localizada, com dois LOW dispensáveis sobre a volta do `pr-ready` e a recusa a mais sob título sublinhado. |
| **Overall** | **A** | A conta de 36 para 20 fecha item por item, e nenhum achado exige conserto. |

## Achados da rodada

| # | Severidade | Achado | Destino |
|---|---|---|---|
| 1 | LOW | A volta somada ao item "O `pr-ready` diz que o fio mudou" difere do caso descrito nele, e a linha `RECURRED` não tem onde dizer isso. | Explicado abaixo, sem mudança no `TODO.md` |
| 2 | LOW | A decisão sobre a localização da proposta omitia que o `pr-ready` pode aceitar um trecho em outra seção (CodeRabbit). | Corrigido em `7864f2a0` |
| 3 | LOW | A mesma decisão não cita que, sob título sublinhado, o `pr-ready` também recusa a mais. | Fica neste relatório. O lado que aceita errado está escrito |

**A volta de 2026-12-29, para quem for consertar o item.** No #674, o CodeRabbit editou o próprio comentário
("✅ Addressed in commits…") e fechou três conversas antes de o worker responder. O `review-findings --resolve` deu rc 1 com
`changed after its disposition`. O leitor `review_acknowledged_finding` só reconhece essa edição quando o segundo comentário já é
do autor do PR, e o verbo recusa antes de publicar a resposta que falta. Responder à mão com
`Fixed in <sha> (finding <fingerprint da disposição>).` fez a recusa sumir. Direção: publicar a resposta nesse caso, ou dizer que
só ela falta.

## Registros de revisão

review-disposition review 6549440195 e2b4afce221dde6d85141ed5877fc1ced43931a0 7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d Aviso de falta de cota do Copilot. Não houve revisão nem achado.
review-disposition review 6549474895 1be3f7eb5f3f1177b81fb1451ca5040577f3ba9b 7864f2a0e5232b47ef7b32a27b0a44a9bd4f355d Um achado, corrigido. A decisão no TODO.md sobre a localização da proposta diz agora que o pr-ready pode aceitar um trecho em outra seção quando o título é sublinhado.

## Pendências / Decisions for a Human

- Nenhuma.
