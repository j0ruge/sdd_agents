---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 2
status: done
sessao: 01a24fd0-9e3f-7cc1-9ff2-612b558fd1f3
data: 2026-12-07 07:00
gate: No HEAD inicial limpo `472af7bb88a987786a1669be234288f3dcd790d7`, `tests/run-all.sh` retornou 0 em 1384 s com 21 etapas e `suite green`. `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2190 s, com os cinco Checks concluídos executados e verdes. A catraca de saúde apontou 70 achados abertos diante de um baseline de 69. Error Handling segue em B e R3 aguarda EXEC.
reviewed_head: 472af7bb88a987786a1669be234288f3dcd790d7
---

# Review — rodada r2 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

A REVIEW delta confirmou as entregas de R1 e R2. Os cinco Checks e a suíte de 21 etapas passaram.
A catraca de saúde detectou um achado aberto a mais que o baseline declara.
A nota geral é **B**. O incremento `R3` aguarda EXEC.

## Nota da rodada

A base validada por `bin/sdd review-base 20261130-sdd-delta-checks` foi `ece379498148da083dd8b09a6bf295b613fbc4fb`. O delta tem cinco commits e dez caminhos. A revisão de código cobriu `bin/sdd`, `bin/sdd-worker` e `tests/check-worker.sh`. A revisão de texto cobriu os trechos editados do manual, do handoff de EXEC, do checkpoint e do backlog. Usei a primeira REVIEW como registro das pendências e o handoff de QA como evidência anterior das três jornadas. [REVIEW r1](40-review-r1.md) · [QA](30-handoff-qa.md)

`bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou **0** em 2190 s no HEAD `472af7bb88a987786a1669be234288f3dcd790d7`. O leitor executou todas as células `done` desta missão, equivalentes ao replay integral nesse checkpoint. [Saída do replay](/tmp/sdd-l5e-r2.wUEMR1/checks.log)

| ID | Decisão | Motivo | Esperado | Observado | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"472af7bb88a987786a1669be234288f3dcd790d7","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"472af7bb88a987786a1669be234288f3dcd790d7","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"472af7bb88a987786a1669be234288f3dcd790d7","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"472af7bb88a987786a1669be234288f3dcd790d7","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"472af7bb88a987786a1669be234288f3dcd790d7","round":2,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

`tests/run-all.sh` retornou **0** em 1384 s no mesmo HEAD, com 21 etapas e `suite green`. A execução padrão registrou 3 skips condicionados a `SDD_TEST_NATIVE_CODEX`. A integração usou transporte GitHub simulado. [Saída da suíte](/tmp/sdd-l5e-r2.wUEMR1/suite.log)

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0 no HEAD revisado. As asserções das células e as testemunhas dos pilotos sustentam as seguintes propriedades. [Plano](01-plano.md)

| Vínculo | Evidência |
|---|---|
| I1, ao menos um Check real elegível | O piloto pareado reexecutou 10 contra 9 Checks no mesmo HEAD e nos mesmos vereditos. Os dois R históricos rodaram e o I2 histórico foi reaproveitado. O seletivo teve janela 1,184 s maior. |
| I1, fechamento dos insumos | A fixture altera célula, esperado, arquivos, configuração e ambiente. A mudança compartilhada força a execução das células dependentes. A inspeção humana de dependências omitidas segue necessária. A orientação de replay integral nesse caso permanece aberta no backlog. |
| I2, origem preservada | A fixture mede a cadeia em três rodadas e força replay com passagem ausente, duplicata, origem divergente ou edição intermediária seguida de restauração. |
| I2, falha de Check e suíte independente | A fixture exige esperado, observado e rc do Check divergente e mede a suíte da REVIEW separadamente. O worker recusa a integração com Check vermelho mesmo diante de `local/ci` verde. |
| I2, prova de integração no SHA certo | A fixture executa `review-ci` no SHA publicado simulado e recusa separadamente status e recibo do SHA anterior. R2 preserva essa jornada. |
| I3, contexto efetivo | A fixture de runner varia HEAD, log, modo, comando, árvore e ferramenta. R1 acrescenta mudanças de modo e bytes em arquivo rastreado com status Git limpo. O piloto original mediu duas invocações no controle e uma com reúso. |
| I3, execução separada em `review-ci` | O worker consome prova válida no SHA revisado e testemunha nova execução integral no SHA publicado com status do produtor e recibo do mesmo SHA. |

[Registro de I1](record-I1.md) · [Registro de I2](record-I2.md) · [Registro de I3](record-I3.md)

### Detecção de credenciais

Regex e Gitleaks passaram com zero ocorrências e zero erros nos nove caminhos examinados. A contagem exclui o diário de execução.

### Cobertura

| Arquivo | Cobertura executada |
|---|---|
| `bin/sdd` | Sintaxe e lint, produção da prova, condição de consumo no mesmo contexto e fallback com rc real. |
| `bin/sdd-worker` | Sintaxe e lint, caminhos equivalentes e integração simulada no SHA publicado. |
| `tests/check-worker.sh` | Duas regressões novas medidas pelos Checks de R1 e R2. |

`tests/check-codex-runner.sh` mediu o caminho do runner até a REVIEW e a continuidade da prova. O produtor e o consumidor existentes continuam compartilhando a mesma leitura do contexto.

### Sincronização da documentação

| Arquivo | Verificação |
|---|---|
| `docs/pipeline.md` | O trecho editado corresponde ao tratamento de barra final e `/.` e à comparação de bytes e modos dos arquivos rastreados. A instrução geral sobre a suíte segue no backlog da r1. |
| Handoff de EXEC e checkpoint | As entregas citadas, os Checks e os resultados da fixture correspondem aos commits e às medições. |

### Código morto

As duas funções novas em `tests/check-worker.sh` têm chamadas nas linhas 2081 e 2083. O runner continua consumindo o contexto de prova pelos verbos internos. A busca ficou nos símbolos introduzidos ou deslocados pelo delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O contexto e o produtor existentes incorporam as duas correções, com chamadas ativas para os novos testes. |
| Type Safety | A | A CLI preserva a validação de argumentos e SHA. O leitor de entradas rastreadas separa caminhos por NUL e verifica o tipo do arquivo aberto. |
| Error Handling | B | Os fallbacks e os caminhos equivalentes passam. A catraca de saúde ainda acusa um achado aberto sem baseline correspondente. |
| Security | A | A varredura encontrou zero credenciais. A prova mudou de contexto nos três desvios locais medidos e a integração manteve a execução independente. |
| Performance | A | Os pilotos documentados preservaram os vereditos e evitaram uma execução em cada comparação. O replay desta rodada registra o tempo real dos cinco Checks. |
| Test Coverage | A | As regressões de R1 e R2 executaram, com controle de prova válida, rc do fallback e testemunha no SHA publicado pela fixture. |
| Documentation | B | Seguem abertas as duas divergências da r1 sobre a escolha do replay integral e a condição para repetir a suíte. |
| **Overall** | **B** | R1 e R2 estão verificados. A catraca de saúde tem uma divergência reproduzível encaminhada a R3. |

Em relação à r1, Test Coverage sobe de B a A com as entregas de `0da06123` e `6b659157`. Error Handling permanece em B pelo achado do baseline. O total de critérios estritos abaixo de A cai de dois para um.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O fechamento de R1 adicionou um achado aberto e deixou a catraca de saúde com o total anterior. | `tests/health-baseline.txt:26`, `TODO.md:48` |

`bash tests/check-todo.sh --count TODO.md` retornou `70` no HEAD revisado. Em `0da06123`, o contador e o baseline tinham `69`. O commit `48f3890c` acrescentou o item sobre a fixture com `SDD_MUTANT=1` e manteve o baseline em `69`. Exercitei a função `health_ratchet` extraída do HEAD com esse único valor divergente e os demais valores mantidos. Ela contou duas falhas, uma para `todo-findings 70` fora do baseline e outra para `todo-findings 69` obsoleto. O controle em cópia isolada com total correspondente contou zero. [Reprodução](/tmp/sdd-l5e-r2.wUEMR1/ratchet.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R3 | 1 | `o=$(bash tests/check-todo.sh --count TODO.md 2>&1); r=$?; a=$(awk -v expected="todo-findings $o" '$0 == expected { count++ } END { print count+0 }' tests/health-baseline.txt); echo "$r $a"` → `0 1` |

## O que virou incremento

- **R3** mede a concordância entre o contador canônico e uma única linha do baseline. O Check deu `0 0` no HEAD revisado.
- **R1 da r1**, fechado em `0da06123`. Em fixture isolada com status Git limpo e SHA fixo, a prova válida passou no controle. A base aceitou a prova também após as três mudanças. O HEAD revisado recusou a prova com rc `1` em cada cenário. A execução integral da fixture retornou `126`, `127` e `1` após as mudanças de permissão, bytes do script e bytes do insumo, respectivamente. [Reprodução](/tmp/sdd-l5e-r2.wUEMR1/probe.log)
- **R2 da r1**, fechado em `6b659157`. Na mesma fixture, as grafias nominal, com barra final e com `/.` retornaram 0, cada uma com uma oferta e uma execução testemunhada no SHA solicitado. Na base, as duas grafias equivalentes retornaram 1 sem testemunha. [Reprodução](/tmp/sdd-l5e-r2.wUEMR1/probe.log)

```text
| R3 | Conciliar a contagem dos achados abertos com o baseline de saúde | `o=$(bash tests/check-todo.sh --count TODO.md 2>&1); r=$?; a=$(awk -v expected="todo-findings $o" '$0 == expected { count++ } END { print count+0 }' tests/health-baseline.txt); echo "$r $a"` → `0 1` | pending | — |
```

## O que foi refutado

- **As mudanças em R1 e R2 perderiam a prova independente de integração.** O Check de I3 e os de R1 e R2 passaram. Na execução do worker retida pelo EXEC, a prova da REVIEW foi consumida no SHA `fc441204d1f3fde514976d880a8f4b7ae899d662` e houve outra execução integral no SHA publicado simulado `6495f1f56142312cb03428a6dd99017b3e277a30`. O Check de I2 verificou a recusa de status e recibo de SHA anterior. [Log do worker de EXEC](/tmp/sdd-delta-r2.t061Ks/worker.log)
- **A medição de 565 s do handoff de EXEC estaria sem evidência.** O contador de duração registrou `565`, o log terminou com 141 sondas, o Check registrou `0 1 1` e o diff retido coincide com o commit de R2. A execução de base em 21 etapas também consta no extrato de EXEC recebido por esta rodada. [Tempo](/tmp/sdd-delta-r2.t061Ks/worker.seconds) · [Worker](/tmp/sdd-delta-r2.t061Ks/worker.log) · [Check](/tmp/sdd-delta-r2.t061Ks/check.txt)

## Achados fora de escopo

Os achados 3 e 4 da r1 seguem abertos no backlog. A orientação do agente para insumo incerto e a exigência geral do manual de repetir a suíte continuam em vigor nesses trechos. Trata-se do mesmo registro nesta missão, conforme a regra de recorrência. [Backlog](../../../TODO.md) · [REVIEW r1](40-review-r1.md)

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

- **CRITICAL** — Nenhuma.
- **HIGH** — Nenhuma.
- **MEDIUM/LOW** — Fechar R3 com o contador do backlog e o baseline concordando.
- **Forma** — Nenhuma.
- **Fora de escopo** — Acompanhar os dois registros de documentação abertos na r1.

_Skill `codereview` v2.30.1 solicitada, v2.30.3 registrada na instalação. O fluxo do arquivo principal coincide. Um verificador de prosa `gpt-6.1-terra` leu 21 unidades em 17 chamadas. A análise de código e a busca de símbolos rodaram na sessão principal._
