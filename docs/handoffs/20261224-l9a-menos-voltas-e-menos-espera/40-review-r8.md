---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 8
status: done
sessao: 01a2aea8-783a-7690-ac19-9d2f396bb0c9
data: 2026-12-25 16:33
gate: "tests/run-all.sh (TEST_CMD) executado integralmente em d29581450f295ef4aabd7729afe034259f478895 com árvore limpa, rc 0, suite green, 23 passos e 1080 âncoras válidas. Dez Checks executados no mesmo SHA, rc 0. F6 e R11 passaram no verbo público. A nos critérios técnicos e B em Documentation e Overall."
reviewed_head: d29581450f295ef4aabd7729afe034259f478895
---

# Review — rodada r8 — Menos voltas e menos espera

## TL;DR

R11 fecha os dois achados técnicos da r7. F6 continua verde no verbo público.
A suíte completa e os dez Checks passaram. A em todos os critérios técnicos.
Documentation e Overall ficam em B pela expectativa de concorrência escrita no handoff da EXEC. O achado foi registrado no backlog.

## Nota da rodada

Executei o fluxo da skill `/codereview:codereview base=edbf8281873d78e09631dd4278b41364003714c7` no Codex. O intervalo congelado foi `edbf8281873d78e09631dd4278b41364003714c7...d29581450f295ef4aabd7729afe034259f478895`. O delta tem quatro commits, dois arquivos de shell e seis arquivos de registros revisados. As notas de execução vieram do boot.

- `/home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `d29581450f295ef4aabd7729afe034259f478895`, rc 0 em 581 s. Nenhum insumo foi atestado para reúso seletivo. A leva executou os dez Checks. [Log dos Checks](/tmp/sdd-l9a-review-r8.xYY1UDzk/checks.log)
- `tests/run-all.sh` em `d29581450f295ef4aabd7729afe034259f478895`, rc 0 em 481 s, `suite green`, 23 passos e 1080 âncoras válidas. A árvore estava limpa e o boot veio sem bloco de reúso. [Log da suíte](/tmp/sdd-l9a-review-r8.xYY1UDzk/suite.log)

| ID | Decisão | Motivo | Esperado | Obtido | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem opt-in para reúso | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I2 | `executed` | Sem opt-in para reúso | `1 1 1` | `1 1 1` | 0 |
| I4 | `executed` | Sem opt-in para reúso | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I5 | `executed` | Sem opt-in para reúso | `1 1 1` | `1 1 1` | 0 |
| R8 | `executed` | Sem opt-in para reúso | `0 0 0 1` | `0 0 0 1` | 0 |
| F5 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| R9 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| R10 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| F6 | `executed` | Sem opt-in para reúso | `1` | `1` | 0 |
| R11 | `executed` | Sem opt-in para reúso | `1 1` | `1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R8","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0 0 1","got":"0 0 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F5","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R9","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R10","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F6","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R11","head":"d29581450f295ef4aabd7729afe034259f478895","round":8,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Estado | Arquivos | Linhas acrescentadas | Ocorrências | Erros |
|---|---|---|---|---|
| `PASS` | 8 | 287 | 0 | 0 |

O pré-scan usou regex e Gitleaks. As notas de execução ficaram fora do diff lido e do pré-scan por instrução do boot. [Resultado](/tmp/sdd-l9a-review-r8.xYY1UDzk/secrets.json)

### Cobertura e referências

| Caminho | Prova |
|---|---|
| `bin/sdd` | F6 e R11 exercitam o verbo público. A matriz compara o pai do delta com o HEAD, verifica o log publicado, observa a árvore durante a consulta ao Git e repete a chamada após liberação do checkout. |
| `tests/check-worker.sh` | As duas asserções novas medem a execução via stderr com o destino bloqueado e a ausência de arquivos novos durante a consulta de exclusão. A matriz acrescenta a chamada aninhada, a admissão independente e as execuções com rc 23. |
| `tests/health-baseline.txt` | O delta de 49 para 50 acompanha o único item que a r7 acrescentou. O validador do backlog confirmou 50 com âncoras válidas no HEAD avaliado. |
| Handoffs, checkpoint e backlog | A verificação leu 146 unidades em seis arquivos. A linha numérica da baseline foi tratada como insumo do sensor. Os hashes e a instrução de concorrência foram comparados com o log Git e a matriz. |

A busca de referências encontrou o chamador de `review_suite_overlap` e as chamadas de `review_suite_log_paths`, incluindo a de controle sem exclusão. A grafia removida `ignored-only` e a variável `log_policy` tiveram zero ocorrências na superfície ativa inspecionada. A grafia de `/review-test.log` reapareceu somente na fixture de compatibilidade.

### Riscos vinculados

| Incremento | Propriedade confrontada com o Check e a suíte |
|---|---|
| I1 | O Check exige a presença do aviso no boot de REVIEW e a sonda preserva sua ausência em DOCS. O censo mede a ausência da prova antiga no runner e no chapéu, com marcadores de controle. A sonda de ordem exige as duas disposições antes de `review-ci`. O delta conserva essas asserções. |
| I2 | O Check do recibo recusa um separador acrescentado sem conserto e um Check editado, e aceita o conserto antes do próximo título. O Check de duração mede o argumento do adaptador, a variável homônima ignorada e as três recusas da faixa. A suíte mede a chamada do `timeout`. |
| I4 | A prova geradora verifica zero pendências escapadas, piso de documentos aceitos e escape no controle sabotado. A sonda de hunk usa Bash e Python num repositório temporário. A suíte valida as âncoras de mutação. |
| I5 | Os Checks preservam a QA após os registros enumerados e reabrem para subpasta de `docs/`, `agents/`, código e `CHANGELOG.md`. |

### Comparação com a r7

| Commit | Papel no delta |
|---|---|
| `dc8e012a` | Publicou a r7, abriu R11 e registrou no backlog o SHA desatualizado no handoff da EXEC. |
| `f2c5de1f` | Concentrou a decisão no verbo `review-suite`, restaurou a rotina compartilhada e acrescentou as duas asserções de R11. |
| `88862c15` | Registrou R11 como `done` e documentou o fechamento na EXEC. O pai é `f2c5de1f`, o SHA agora citado no estado do repo do handoff. |
| `d2958145` | Registrou a QA no commit `88862c15` e distinguiu a admissão de processos independentes do estado da árvore durante a consulta. |

A mudança fecha a causa comum dos achados 1 e 2 da r7. Comparei `run_check_cmd` byte a byte com o pai de `822105a1`. O conteúdo coincide. O B da r7 em Error Handling e Test Coverage sobe a A porque os dois casos da mesma matriz agora passam e as duas asserções estão no Check de R11. [Matriz comparativa](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A decisão de gravar o log fica no chamador do worker, e a rotina compartilhada voltou à versão anterior a F6. |
| Type Safety | A | O delta passa comando, rótulo e caminho como argumentos delimitados e conserva o retorno numérico da suíte. |
| Error Handling | A | A matriz provou a saída por stderr quando a guarda recusa o caminho, rc 23 para suíte vermelha e rc 75 para a disputa legítima pelo checkout. |
| Security | A | O argumento de caminho do Git é delimitado, a admissão continua exclusiva entre processos independentes e o pré-scan teve zero ocorrências. |
| Performance | A | A consulta de exclusão ocorre uma vez por chamada e a rotina compartilhada coincide com a de antes de F6. |
| Test Coverage | A | F6 e as duas asserções de R11 passaram e a matriz pública confirmou os controles verdes e vermelhos, incluindo admissão e repetição. |
| Documentation | B | O boot da EXEC instrui esperar rc 0 em duas chamadas sobrepostas sem dizer que esse resultado pertence à chamada aninhada. |
| **Overall** | **B** | Os achados técnicos da r7 fecharam com prova e a instrução de concorrência da EXEC ficou como achado de prosa. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | LOW | Documentation, `behavior`. O boot da EXEC manda esperar rc 0 nas duas chamadas sobrepostas. Ao seguir a instrução em processos independentes, o worker do `sdd_agents` devolve rc 75 na segunda chamada. A QA registrou a mesma admissão. | `20-handoff-exec.md:221` |

Na matriz, `overlap_independent` no HEAD registrou rc 0 na primeira chamada, rc 75 com `CHECKOUT-BUSY` na segunda e rc 0 na repetição. O status teve zero bytes enquanto o Git decidia a exclusão. Em `overlap_nested`, o processo filho herdou a coordenação e as duas chamadas deram rc 0. O handoff da QA descreve o primeiro percurso em `30-handoff-qa.md:216`. [Saída da matriz](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)

- LOW dispensável em Error Handling, `bin/sdd:15460`. Uma regra que ignora só `worker-review-test-probe.log` deixou o log real visível e deu rc 1 no alvo sintético. A colisão de um arquivo com o diretório de logs quando o próprio caminho é ignorado também deu rc 1, tanto na base quanto no HEAD. Nenhum uso normal identificado, sem incremento, backlog ou efeito na nota. [Controles sintéticos](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)

## Incrementos de conserto (R<n>)

Nenhum novo incremento. O Check de R11 permanece `done`, com as duas asserções exigidas pela r7.

## O que virou incremento

- Achado 1 da r7, fechado em `f2c5de1f`. No alvo com `.sdd/logs` como arquivo versionado, a base deu rc 1 antes de executar. O HEAD deu rc 0, `SUITE_OK` em stderr e árvore limpa. O controle vermelho devolveu rc 23. O primeiro valor de R11 foi `1`. [Matriz](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)
- Achado 2 da r7, fechado em `f2c5de1f`. Na chamada aninhada, a base expôs o log e a segunda chamada deu rc 1. No HEAD as duas deram rc 0, e o Git registrou zero bytes de status durante a consulta. O segundo valor de R11 foi `1`. [Sobreposição](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)
- F6 preservado em `f2c5de1f`. Os três padrões exercitados pela QA mantiveram a árvore limpa. A pasta inteira ou o padrão do worker produziu um aviso com SHA e log que continha `SUITE_OK`. Só o nome antigo ignorado enviou a saída a stderr. O Check F6 deu `1`. [Matriz](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)
- Achado 3 da r7, fechado em `88862c15`. O handoff da EXEC passou a apontar para o pai imediato `f2c5de1f`. O registro no backlog agora identifica a divergência como histórica e aponta o conserto. [Handoff da EXEC](20-handoff-exec.md#estado-do-repo)

## O que foi refutado

- A recusa da segunda chamada independente no HEAD é a admissão prevista, com rc 75 e árvore limpa. Após a liberação, a mesma chamada rodou a suíte e deu rc 0. A recusa indevida da r7 era rc 1 com o log exposto. [Comparação](/tmp/sdd-l9a-review-r8.xYY1UDzk/review-suite-matrix.log)
- O verificador apontou que a entrada do backlog ainda citava `263a1387` como SHA do handoff. A citação é verificável no estado histórico que a r7 julgou. A comparação de o handoff da EXEC em `edbf8281` com o HEAD confirmou a atualização em `88862c15`, registrada no próprio item. [Backlog](../../../TODO.md#comentário-e-registro)
- O verificador classificou a linha da catraca como dado consumido pelo teste. A contagem de 50 no HEAD confirmou o ajuste introduzido com o item da r7. A linha foi avaliada como insumo do sensor.

## Achados fora de escopo

- Achado 1 desta rodada registrado em «Comentário e registro», apontando o retorno do verbo público em cada forma de chamada. [Backlog](../../../TODO.md#comentário-e-registro)

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- O item de prosa no backlog guarda os dois retornos esperados para quem reproduzir a sobreposição.

## Deferred (form)

- `20-handoff-exec.md:202` mantém a contagem anterior de nove incrementos no rótulo de um link. O checkpoint apontado e o handoff de QA enumeram dez. A referência continua conduzindo ao artefato que o runner lê.

### Boot da próxima fase

Leia o reteste de R11 no handoff de QA e as notas desta rodada. A tabela de notas satisfaz a régua da REVIEW. A medida de campo continua na primeira missão sobre o kit mergeado. [Handoff da QA](30-handoff-qa.md#r11--destino-do-log-e-concorrência) · [Métrica da missão](00-missao.md#métrica)

_Cost footprint. Skill codereview 2.30.6. Código e varredura de referências na sessão principal. Um verificador gpt-6.1-terra leu 146 unidades em cinco chamadas. Os Checks levaram 581 s e a suíte, 481 s._
