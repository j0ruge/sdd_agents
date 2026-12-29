---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 8
status: done
data: 2026-12-29 14:34
gate: "tests/run-all.sh (TEST_CMD) executado integralmente em a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 com árvore limpa, rc 0 em 460 s, suite green. Dezessete Checks no mesmo SHA, rc 0 em 471 s. A em todos os critérios."
reviewed_head: a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57
---

# Review — rodada r8 — Runner, sensores e chapéus

## TL;DR

Rodada delta do PR #674, desde a r7. O revisor achou oito textos desatualizados, e o CodeRabbit deixou seis apontamentos.
Treze foram corrigidos e um foi recusado com medição. Suíte e 17 Checks verdes em `a47a2b8a`. A em todos os critérios.

## Nota da rodada

- **Escopo:** `base=a529dd7ca4fbd1d021bbdbd4a1e436d221be9f58` até `a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57`, sem merges de integração.
- **Quem leu:** um subagente `sdd-reviewer` do Claude, só leitura, com a skill `codereview` 2.30.7. Leu `cda8b397` e depois os consertos em `ed7c3449` e `a47a2b8a`.
- **Suíte:** `tests/run-all.sh`, rodada pelo worker, rc 0 em 460 s.
- **Checks:** `check-checkpoint.sh --green` com `--review`, logo depois da suíte, rc 0 em 471 s.
- **Segredos:** 24 arquivos e 555 linhas adicionadas, zero ocorrências e zero erros.
- **Codex:** revisou `b3cae059` sem achados. O pedido no head desta rodada é feito depois do push.
- **Copilot:** não revisou, por falta de cota.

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
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R7","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F4","head":"a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Recibo da busca de referências

`git grep -nE -e '<padrão>' a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 -- . ':(exclude)docs/handoffs' ':(exclude)docs/superpowers' ':(exclude)docs/qa'`

rc 1 quer dizer nenhuma ocorrência. As ocorrências restantes foram lidas: são o texto atual, contexto histórico da ADR 0042,
comentários de fixture, outras missões ou item da fila.

```text
=== P1 rc=1 n=0  deixa de ser certificado por grafia|o campo sozinho era rótulo
=== P2 rc=1 n=0  bin/sdd:1649|agent <nome> stale
=== P3 rc=0 n=3  [Rr]ecebem no boot até cinco lugares|REVIEW and QA boots|QA and REVIEW boots
=== P4 rc=0 n=2  the file `adr:`|file adr: names|plus the file
=== P5 rc=0 n=1  switches? to the declared branch, writes|reservation protects
=== P6 rc=1 n=0  jornadas de planejamento do worker reprovam|busca de referências sem recibo
=== P7 rc=1 n=0  todo-findings 3[78]
=== P8 rc=1 n=0  texto para aplicação no PR
=== P9 rc=1 n=0  does not serialize concurrent allocations
=== P10 rc=0 n=1  one path in `adr:`|a single ADR|um único ADR
=== P11 rc=1 n=0  [Aa]n advisory for REVIEW and QA|aviso.*REVIEW e QA
=== P12 rc=0 n=19  R8
=== P13 rc=0 n=8  preflight.*(clean tree|árvore limpa|suíte verde|dirty|clean checkout)
=== P14 rc=1 n=0  slot probe distinguishes failed reads
=== P15 rc=0 n=1  the file .?adr:.? names|plus the file adr
=== P16 rc=0 n=5  sort -u <<< "\$ids"|> <id> —
```

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O conserto normaliza a raiz uma vez, na função que todos os caminhos de lista usam, sem opção nem função nova. |
| Type Safety | A | A assinatura e a saída de `adr_check_mission_paths` não mudaram, e a catraca segue inteira, em 36. |
| Error Handling | A | Raiz que não resolve retorna rc 1, e link, caminho não canônico e ADR ausente foram recusados nas cinco grafias de `--repo`. |
| Security | A | A varredura de segredos leu 24 arquivos e 555 linhas adicionadas, com 0 ocorrências e 0 erros, e a recusa de link por ADR foi mantida. |
| Performance | A | O código acrescenta uma chamada de `realpath` por lista conferida, sem sessão nem etapa de suíte nova. |
| Test Coverage | A | Em `a47a2b8a`, `tests/run-all.sh` e os 17 Checks deram rc 0, e `tests/check-adr.sh` cobre `--repo` relativo e com barra final. |
| Documentation | A | Os oito achados de texto seguem fechados, a ressalva de F3 foi reproduzida e a busca de 16 padrões não achou instrução desatualizada em documento vivo. |
| **Overall** | **A** | Nenhum achado segue aberto no delta, e código, testes e manuais descrevem o mesmo contrato. |

## Achados da rodada

| # | Severidade | Achado | Destino |
|---|---|---|---|
| 1 | MEDIUM | A anatomia dizia que só QA e REVIEW recebem a lista de reincidências. | Corrigido em `ed7c3449` |
| 2 | MEDIUM | O `docs/pipeline.md` repetia o contrato antigo. | Corrigido em `ed7c3449` |
| 3 | LOW | O `KAIZEN_LOG.md` dava como pendente a proposta já aplicada. | Corrigido em `ed7c3449` |
| 4 | LOW | O `45-docs.md` se contradizia sobre a mesma proposta. | Corrigido em `ed7c3449` |
| 5 | LOW | O manual negava a trava da alocação de ADR entre worktrees. | Corrigido em `ed7c3449` |
| 6 | LOW | O `/sdd-plan` e a mensagem do `sdd approve` falavam em um ADR só. | Corrigido em `ed7c3449` |
| 7 | LOW | O manual não dizia que árvore suja só reprova no primeiro lançamento. | Corrigido em `ed7c3449` |
| 8 | LOW | O guia de falhas não dizia que cópia defasada é aviso no Codex. | Corrigido em `ed7c3449` |
| 9 | MEDIUM | `sdd adr check --repo .` recusava uma lista válida de ADRs (CodeRabbit). | Corrigido em `a47a2b8a` |
| 10 | LOW | O planner fixava o separador do nome do caso de teste (CodeRabbit). | Corrigido em `a47a2b8a` |
| 11 | LOW | O exemplo de Check da QA imprimia mais que o código de saída (CodeRabbit). | Corrigido em `a47a2b8a` |
| 12 | LOW | O bloco de F3 no handoff da QA seguia a regra anterior a R7 (CodeRabbit). | Corrigido em `a47a2b8a` |
| 13 | LOW | O boot da QA apontava para um roteiro só em `/tmp` (CodeRabbit). | Corrigido em `a47a2b8a` |

Da r7: o achado 1 é limite aceito, registrado no `TODO.md` e em `checkpoint-notas.md`. O achado 2 fica fechado pelo recibo acima.

## O que foi recusado

- **Reconhecer a retomada quando o log tem barra dobrada (CodeRabbit).** O fato procede: uma missão lançada com barra no nome grava `log=` com `//`, e `preflight_resume_mission` não conta esse registro. A falha é fechada, porque vale a regra mais exigente do primeiro lançamento, e um registro sem a barra basta para reconhecer a retomada. Nenhum dos 81 `pipeline.log` dos projetos nesta máquina tem essa forma. Fica sem conserto, pela regra do dono sobre achado que não atinge projeto real. O revisor concordou em separado.

## Registros de revisão

review-disposition thread PRRT_kwDOT4v71c7KHeer 889ec004801da09989b17077839fc38f3c1445a6 a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 O planner deixou de fixar o separador. Em agents/sdd-planner.md, com cópia igual em .claude/agents, o nome do caso segue o separador que o executor de testes do projeto imprime, com os exemplos do Vitest e do Playwright.
review-disposition thread PRRT_kwDOT4v71c7KHeev 9483e1ff1390723ee96ea804398fd0fc9cb9dbac a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 O exemplo de F1 em agents/sdd-qa.md captura a saída dos dois scripts e imprime só o código de saída. A cópia em .claude/agents é igual.
review-disposition thread PRRT_kwDOT4v71c7KHee_ 6029e53c60af905114379b4ad6cc5240b3288e7d a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 Reproduzido com lista de ADRs, rc 1 com --repo relativo e com barra final. adr_check_mission_paths normaliza a raiz, e tests/check-adr.sh cobre as duas grafias, com vermelho antes do conserto.
review-disposition thread PRRT_kwDOT4v71c7KHefJ fee4f66a6ac0313e1b0f7d63306b6d6715a7e8f0 a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 A ressalva em 30-handoff-qa.md separa a regra anterior a R7 e dá a troca para a regra atual. O bloco como está deu rc 2 e o trocado deu rc 0 no código revisado.
review-disposition thread PRRT_kwDOT4v71c7KHefQ ed396f6a21ce6b993b12c7465a57cd0e2ba75987 a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 O boot de 30-handoff-qa.md aponta para os blocos F1 a F4 do próprio handoff. F1, F2 e F4 deram rc 0 no código revisado, e F3 tem a ressalva própria.
review-disposition review 6548316428 9805f9912aef1acf068c370af78c7f2887eddc30 a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 Aviso de falta de cota do Copilot. Não houve revisão nem achado.
review-disposition review 6548507519 6529207287add6790f290f757a0c63df39eede07 a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57 Seis apontamentos, cada um com conversa própria. Cinco corrigidos neste commit. O reconhecimento da retomada com barra dobrada no log foi recusado, com a medição na seção O que foi recusado.
review-disposition comment PRRC_kwDOT4v71c8AAAABL1U3rA 8e1c3534870f799f1e8345e56a825ee3da31caa4 0c5d742a795636e857442bcf90accfde543858aa O pedido procede. O bloco de F3 em 30-handoff-qa.md passou a conferir a regra atual e rodou sem edição, com rc 0 e as cinco variantes. O resultado anterior a R7 ficou só na nota.

## Incrementos de conserto (R<n>)

Nenhum. Os consertos entraram nos commits citados, dentro desta rodada.

## Limites

- A QA avaliou `db2ecb83`. Depois dela entraram textos, a linha que normaliza a raiz no `adr check`, a mensagem do `sdd approve` e testes. A suíte e os Checks cobrem o commit final, sem nova sessão de QA.
- O catálogo de mutação e o carimbo ficam para a rodada final da campanha.

## Pendências / Decisions for a Human

- Nenhuma. O merge segue a delegação `full` do dono.
