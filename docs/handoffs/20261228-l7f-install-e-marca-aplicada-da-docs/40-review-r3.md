---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: REVIEW
rodada: 3
status: done
data: 2026-12-28 09:02
gate: "tests/run-all.sh (TEST_CMD) executado integralmente em 1cf426afd36f600b720cae05d211e07bdbbd0c5e com árvore limpa, rc 0 em 463 s, suite green. Cinco Checks no mesmo SHA, rc 0 em 110 s. A em todos os critérios."
reviewed_head: 1cf426afd36f600b720cae05d211e07bdbbd0c5e
---

# Review — rodada r3 — Instalação do kit com verificações reais

## TL;DR

Rodada delta sobre os textos que mudaram depois da r2. Os dois achados de prosa que seguravam Documentation em B estão fechados.
O revisor achou mais quatro frases desatualizadas, corrigidas em `1cf426af`. A em todos os critérios.

## Nota da rodada

- **Escopo:** delta desde `41f80e6599bc70de108fbd94b4e5ca3e92c8b462`. Nenhum arquivo de `bin/`, `tests/` ou `config/starter.conf` mudou.
- **Quem leu:** um subagente `sdd-reviewer` do Claude, só leitura, sem a skill `codereview:codereview`. Leu `0c5c8bfd` e depois os consertos em `1cf426af`.
- **Suíte:** `tests/run-all.sh`, rodada pelo worker, rc 0 em 463 s.
- **Checks:** `check-checkpoint.sh --green` com `--review`, logo depois da suíte, rc 0 em 110 s.
- **CodeRabbit:** revisou o PR e deixou cinco apontamentos. Dois foram atendidos em `54f74df2`, só na pasta da missão. Três foram recusados, com o motivo abaixo e nas conversas.
- **Copilot:** não revisou, por falta de cota.
- **Codex:** o pedido no head desta rodada é feito depois do push.

| ID | Decisão | Esperado | Obtido | rc |
|---|---|---|---|---|
| I1 | `executed` | `0 1` | `0 1` | 0 |
| I2 | `executed` | `0 5 0` | `0 5 0` | 0 |
| F1 | `executed` | `0 1` | `0 1` | 0 |
| R1 | `executed` | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I1","head":"1cf426afd36f600b720cae05d211e07bdbbd0c5e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"I2","head":"1cf426afd36f600b720cae05d211e07bdbbd0c5e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 5 0","got":"0 5 0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"F1","head":"1cf426afd36f600b720cae05d211e07bdbbd0c5e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"R1","head":"1cf426afd36f600b720cae05d211e07bdbbd0c5e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l7f-install-e-marca-aplicada-da-docs","id":"R2","head":"1cf426afd36f600b720cae05d211e07bdbbd0c5e","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O código não mudou desde a r2, e a semeadura segue pela mesma busca do preflight, sem segunda implementação. |
| Type Safety | A | O código não mudou desde a r2: o manifesto só é lido depois de validado como um único objeto JSON. |
| Error Handling | A | O código não mudou desde a r2: manifesto inválido, `HOME` ausente e link amplo viram pendência com aviso. |
| Security | A | O código não mudou desde a r2, e a prosa descreve o alcance real: o runner só libera os templates do kit e o que `READ_EXTRA` declara. |
| Performance | A | O delta é só prosa e não acrescenta custo ao que a r2 avaliou. |
| Test Coverage | A | Suíte e cinco Checks passaram em `1cf426af`, e os sensores não mudaram desde a r2. |
| Documentation | A | Os achados 3 e 4 da r2 e os quatro desta rodada estão fechados, e a busca não achou outro documento vigente que negue a semeadura. |
| **Overall** | **A** | O código está em A desde a r2 e não resta achado de prosa aberto. |

## Achados da rodada

| # | Severidade | Achado | Destino |
|---|---|---|---|
| 1 | LOW | O schema ainda negava a semeadura do `READ_EXTRA`. | Corrigido em `1cf426af` |
| 2 | LOW | O pipeline repetia a mesma negação. | Corrigido em `1cf426af` |
| 3 | LOW | O `45-docs.md` descrevia a proposta da anatomia como pendente. | Corrigido em `1cf426af` |
| 4 | LOW | O `KAIZEN_LOG.md` dizia que o passo do commit seguia na fila. | Corrigido em `1cf426af` |
| 5 | LOW | O handoff da QA apontava para um log que não vai ao Git (CodeRabbit). | Corrigido em `54f74df2` |
| 6 | LOW | A nota da DOCS sem `- ` ficava fora do boot (CodeRabbit). | Corrigido em `54f74df2` |

## O que foi recusado

- **Conferir também os trechos de linhas `✅` no `pr-ready` (CodeRabbit).** O fato procede: a conferência automática do trecho só cobre linhas `⛔`. O contrato em `docs/worker.md` já é esse, e a missão deixou os gates fora do escopo. O `✅` é a declaração de quem aplicou, com o SHA, e um commit posterior à rodada fora da pasta da missão obriga uma rodada nova. Neste PR, o trecho da anatomia foi comparado byte a byte com a regra.
- **Aceitar link dedicado de plugin sem registro (CodeRabbit).** Sem registro e com a pasta do plugin sendo um link, o install recusa e avisa. A falha é fechada, e nenhum projeto real tem essa forma. Fica sem conserto, pela regra do dono sobre achado que não atinge projeto real.
- **Reconferir o alcance quando a pasta autorizada vira link depois (CodeRabbit).** É o comportamento declarado do `READ_EXTRA` na ADR 0019, igual para entrada escrita à mão. Exige alguém trocar a pasta dentro da home do próprio usuário, e a permissão é só de leitura.

## Limites

- As duas guardas novas do install não ganharam mutante próprio. Têm provas na suíte e foram sabotadas à mão na r2.
- As observações LOW da r2 sobre versão no link, byte inválido no manifesto e texto do preflight seguem como limites aceitos.

## Registros de revisão

review-disposition review 6530057665 a7e996d9f5c53d634406693b7ac39ec18405b17f 54f74df2e9c77315a79335af1c909ebf418855be Cinco apontamentos. O link do log e a nota sem marcador foram corrigidos em 30-handoff-qa.md e checkpoint-notas.md. A conferência de linhas concluídas, o link sem registro e a troca posterior da pasta foram recusados, com o motivo na seção O que foi recusado.
review-disposition review 6529840927 20a0c57761d6a8ce8c3b695e1f9988e0a11188ff 54f74df2e9c77315a79335af1c909ebf418855be Aviso de falta de cota do Copilot. Não houve revisão nem achado.

## Incrementos de conserto (R<n>)

Nenhum.

## Pendências / Decisions for a Human

- Nenhuma. O merge segue a delegação `full` do dono.
