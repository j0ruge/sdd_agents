---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
fase: DOCS
status: done
sessao: 01a2c804-576c-7702-9bb3-789b8e17320b
data: 2026-12-30 14:50
gate: Em b5fdfb82103b631f9c05266b17b1e23565b1b5d8, `nice -n 10 bash tests/check-todo.sh --check TODO.md`, `nice -n 10 bash tests/check-todo.sh --anchors TODO.md`, `nice -n 10 bash tests/check-lang.sh` e `nice -n 10 bash tests/check-checkpoint.sh --check docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/checkpoint.md` retornaram rc 0. São 21 âncoras no alvo, zero regressões de idioma e nove Checks no formato do checkpoint.
---

# Handoff — DOCS — Respostas e rodada de revisão do worker

## TL;DR

Os manuais, o índice, o glossário e o KAIZEN refletem o contrato verificado. Sete recibos no TODO foram conferidos.
A checklist tem uma proposta para a regra protegida de anatomia. O publisher leva o texto ao PR para aplicação autorizada.
A suíte integral de referência passou em `0e8efdd4`. As verificações focadas de DOCS passaram em `b5fdfb82`.

## Estado do repo

- **Branch** `feat/20261229-l8e-respostas-e-rodada-de-revisao`, checkout sem remotos configurados.
- **Último commit dos documentos vivos** `b5fdfb82`.
- **Working tree** limpa antes da redação deste handoff.
- **Suíte** `nice -n 10 tests/run-all.sh` → rc 0 em 518 s em `0e8efdd4615aad54840a73217c9b11eda5f26567`, 23 etapas, 204 sondas do worker e 1083 âncoras de mutação, conforme [EXEC](20-handoff-exec.md). A DOCS executou os sensores focados do campo `gate:`.
- **E2E** `E2E_CMD` vazio. As jornadas de terminal foram medidas por fixtures locais na [QA](30-handoff-qa.md).

## O que foi feito

- `b5fdfb82` — documenta a espera do Codex, a disposição verificada, o formato das provas e a admissão antes dos incrementos de conserto. Registra as medidas no KAIZEN e ajusta a posição de três recibos ao formato do TODO.
- Este commit de handoff também retira um espaço final do campo `approved_fixes:` em `03-leitura-independente.md`, apontado pelo `git diff --check` da missão.
  O espaço voltou às 14:51: ele faz parte do cabeçalho que o validador do recibo compara, e sem ele a corrida parou no PLAN.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [docs/worker.md](../../../docs/worker.md) | Espera, respostas e provas que o worker verifica. |
| [docs/pipeline.md](../../../docs/pipeline.md) | Admissão em QA e REVIEW e publicação das linhas de junção. |
| [KAIZEN_LOG.md](../../../KAIZEN_LOG.md) | Medidas antes e depois e limite aceito do leitor. |
| [anatomy-proposal.md](anatomy-proposal.md) | Redação de EXEC para a regra protegida. |

## Boot da próxima fase

Leia o TL;DR, a checklist e a proposta abaixo. Use a nota A da [REVIEW r3](40-review-r3.md), os nove Checks de [checkpoint.md](checkpoint.md) e a cobertura da [QA](30-handoff-qa.md) para descrever a entrega. Leve integralmente a proposta de anatomia à seção de decisões do PR e deixe a aplicação com o responsável autorizado. Após a aplicação, a checklist precisa de `✅` em `Status` e do SHA em Evidência, com a proposta preservada.

## Pendências / Decisions for a Human

Nenhuma. A proposta de anatomia foi aprovada pelo dono e aplicada em `5fa4e31f8a7efe4c3ca635979e4921b2edb2841a`.

## Riscos e não-feitos

O leitor pode contar um exemplo na coluna 1 dentro de cerca recuada. A decisão do dono remete esse item para os decididos no pós-merge. A QA lista os outros formatos cuja leitura diverge do CommonMark. [Limites do leitor](30-handoff-qa.md#limites-do-leitor)

## Achados fora de escopo

A orientação da coluna 1 já está registrada no TODO com recibo de R2. O item das cercas recuadas conserva o encaminhamento decidido no pós-merge.

## Checklist de divergências (drift)

<!-- sdd:docs-checklist -->
| Área tocada pelo diff | Documento | Status | Evidência |
|---|---|---|---|
| `bin/sdd-worker`: verbos e espera do recibo no head pedido | `README.md` | ✅ | Rota para a lista de verbos e para a espera em `b5fdfb82`. |
| `bin/sdd-worker`: disposição, resposta e leitura de provas | `docs/worker.md` | ✅ | Contrato de resposta em `ac12dc8d`, espera em `88962a8d` e prazo em `a87dab20`. Formato do registro e limite das cercas em `b5fdfb82`. |
| `commands/sdd-worker.md`: procedimento de revisão e de resposta | `commands/sdd-worker.md` | ✅ | Disposição em `ac12dc8d`, espera em `88962a8d`, linhas do briefing em `13b95c49` e parágrafo na coluna 1 em `5cdb6bcf`. |
| `bin/sdd`: briefing delta e intervalo da rodada publicada | `docs/pipeline.md` | ✅ | Cálculo e verificação em `13b95c49`. Publicação das linhas e admissão em `b5fdfb82`. |
| `bin/sdd`: briefing delta e intervalo da rodada publicada | `.claude/rules/anatomia-do-agente.md` | ✅ | Aplicado em `5fa4e31f8a7efe4c3ca635979e4921b2edb2841a`, com o sim do dono em 2026-12-30. Seção 3, da referência à ADR 0037 até antes da frase “O boot delta exibe os SHAs”, preservando essa frase. |
| `bin/sdd` e `bin/sdd-worker`: junção, disposição e recibo | `CONTEXT.md` | ✅ | Verbetes com links para os contratos em `b5fdfb82`. |
| `agents/sdd-qa.md`, `agents/sdd-reviewer.md` e espelhos em `.claude/agents/` | `agents/sdd-qa.md` e `agents/sdd-reviewer.md` | ✅ | Admissão em `cd4d926b`, evidência de junção em `13b95c49` e formato em `5cdb6bcf`. Os dois pares de espelhos passaram em `cmp -s`. |
| `templates/todo.md` e `templates/todo.pt-BR.md` | `templates/todo.md` e `templates/todo.pt-BR.md` | ✅ | Admissão em QA e REVIEW, com destino para falhas exclusivamente injetadas, em `cd4d926b`. |
| `templates/review.md`: registro de junção | `templates/review.md` | ✅ | Modelo da linha em `13b95c49` e parágrafo na coluna 1 em `5cdb6bcf`. |
| `TODO.md` e `tests/health-baseline.txt`: recibos, âncoras e contagem | `TODO.md` | ✅ | Seis recibos de fila, um de R2 e 21 achados medidos. A catraca subiu em `ebfb4e76`. Posição dos recibos ajustada em `b5fdfb82`. |
| `tests/check-worker.sh`, `tests/check-mutation.sh` e `tests/check-checkpoint.sh` | — | n/a | Sondas, âncoras de mutação e relógio da fixture de revisão seletiva exercitam o contrato e mantêm as mesmas invocações da suíte. |
| `docs/handoffs/20261229-l8e-respostas-e-rodada-de-revisao/`: trilha da missão | — | n/a | Plano, notas, incrementos e handoffs documentam a execução desta missão. Os contratos de uso estão nas linhas acima. |
| Resultados medidos de EXEC, QA e REVIEW | `KAIZEN_LOG.md` | ✅ | Entrada própria da missão com antes, depois e limite residual em `b5fdfb82`. |

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `do commit ou `reviewed_head:` ausente ou inválido, o prompt pede rodada inteira e diz por quê.`:
> Pela [ADR 0037](../../docs/adr/0037-review-scope-and-merge-evidence.md), o delta exige o HEAD revisado
> na cadeia de primeiro pai e que cada merge nela tenha dois pais, com o pai integrado no histórico
> da base oficial configurada. Origem alheia ou incerta exige rodada inteira. O briefing fornece
> `git show --remerge-diff <sha>` e uma linha `review-junction <sha-completo> <result>` por junção
> elegível. A rodada lê cada junção e publica a linha com o resultado, inclusive `empty diff` quando
> o diff estiver vazio. O argumento da skill impõe o delta (r7 do #414).
> O mesmo juízo responde por `sdd review-base <missão>`, que o ato `review` do worker passa ao
> subagente. A seleção roda sem a trava do checkout, com `GIT_OPTIONAL_LOCKS=0` no `git status` que
> confere se a rodada está commitada. Para a prontidão, o worker consulta o mesmo juízo no intervalo
> que termina no `reviewed_head:` da rodada publicada, usando a rodada anterior presente naquele
> commit. A falta de resultado para uma junção ou a impossibilidade de ler a prova impede `ready`.

## Entradas do TODO conferidas

- I1. Três títulos sobre diagnóstico divergente, fechamento que exigia `Fixed in` e resposta a adiamento. Recibo `c3475ef0`.
- I2. Espera do recibo do Codex. Recibo `0524958e`.
- I3. Prova de leitura das junções. Recibo `d2436c67`.
- I4. Consertos abertos por falhas exclusivamente injetadas. Recibo `d2640b61`, com a linha `RECURRED` preservada.
- R2. **A orientação da rodada omite que o registro precisa começar na coluna 1**. Âncora, fonte na revisão r2, autoria e recibo `0e8efdd4` conferidos.
- **O worker não ignora disposições em cercas recuadas**. A entrada anterior registra o limite aceito pelo dono e o encaminhamento para os decididos no pós-merge. [Evidência](30-handoff-qa.md#limites-do-leitor)

`bash tests/check-todo.sh --resolved TODO.md` listou os sete recibos. A forma e as 21 âncoras passaram nos sensores acima.
