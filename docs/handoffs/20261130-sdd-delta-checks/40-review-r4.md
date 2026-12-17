---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 4
status: done
sessao: 01a251f5-9910-77a1-a566-7b354b0cd474
data: 2026-12-07 17:01
gate: No HEAD limpo `162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd`, `tests/run-all.sh` retornou 0 em 1360 s com 21 etapas e `suite green`. `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2252 s com sete Checks concluídos. `Test Coverage` caiu de A para B porque R4 manteve as duas marcas verdes após a regressão isolada da célula de R3. R5 está `pending` e a regressão da nota interrompe a série para decisão do dono.
reviewed_head: 162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd
---

# Review — rodada r4 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

O replay de R3 rejeitou o baseline misto e aceitou a linha válida comentada. R4 conservou as duas marcas verdes após a restauração isolada da célula antiga, que voltou a errar nos dois casos.
`R5` fica `pending` para recuperar a cobertura do vínculo entre o Check de R3 e o validador. A nota geral é **B**.

## Nota da rodada

A skill `codereview` recebeu `base=6ef290c9d3a37333c44123b9a3e78a4745b1fded`, a mesma base retornada por `bin/sdd review-base 20261130-sdd-delta-checks`. O delta até `162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd` contém quatro commits e sete caminhos. A revisão examinou seis caminhos e usou o extrato fornecido no boot para as notas. O verificador leu as 12 unidades alteradas no handoff de EXEC e no backlog. [Plano](01-plano.md) · [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r3](40-review-r3.md)

No HEAD limpo `162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd`, `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou **0** em 2252 s e executou os sete Checks `done`. [Replay](/tmp/sdd-review-r4.t0DezP/checks.log)

| ID | Decisão | Motivo | Esperado | Observado | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R3 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| R4 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R4","head":"162b5b98be3463eaa9f95f1ed841b98b3ce4dbcd","round":4,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

`tests/run-all.sh` retornou **0** em 1360 s no mesmo SHA, com 21 etapas e `suite green`. A suíte e o replay executaram em paralelo. [Suíte](/tmp/sdd-review-r4.t0DezP/suite.log)

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. Comparei as sete mitigações com as células, as asserções nominais e seus resultados na QA e nos pilotos. I1 exige o rc do `--selftest` e a marca que só sai depois da reexecução por prova incompleta. O piloto real mediu 9 de 10 Checks, com R1 e R2 executados e o mesmo veredito. I2 exige as marcas do runner e do worker após os cenários de prova original, passagem ausente, Check divergente com suíte verde e status e recibo no SHA publicado. I3 exige as marcas que observam o fallback diante de SHA, comando, árvore ou contexto divergente e a execução de `review-ci` mesmo com prova reaproveitável. Com seleção fixa, o piloto de I3 mediu duas invocações integrais no controle e uma com reúso. [Plano](01-plano.md) · [QA](30-handoff-qa.md) · [I1](record-I1.md) · [I2](record-I2.md) · [I3](record-I3.md)

### Detecção de credenciais

| Arquivos examinados | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 6 | 217 | 0 | 0 | PASS |

A varredura por regex e Gitleaks cobriu os seis caminhos autorizados do delta. [Saída da varredura](/tmp/sdd-review-r4.t0DezP/secrets.json)

### Código e testes

A varredura de referências encontrou `probe_review_r3` nas sete chamadas de `check-health.sh` e `check-findings-baseline.awk` na sonda e na célula de R3. As duas chaves de configuração presentes só na fixture são entradas intencionais da calibração. Os dois arquivos executáveis do delta participam dos ensaios. A ativação do validador pela célula está coberta pela execução nominal desta REVIEW, e a regressão de R4 fica exposta no ensaio pareado abaixo.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A entrega centraliza a comparação em um validador pequeno. A fixture mantém dois achados próprios para a calibração. |
| Type Safety | A | O sensor exige uma contagem numérica antes da aritmética e o validador compara a chave e o valor inteiros. |
| Error Handling | A | O replay acusa saída divergente para baseline misto, obsoleto, duplicado ou ausente. A sonda acusa falha de leitura do contador ou do validador. |
| Security | A | A suíte chama o validador como código versionado, com o baseline como dado. Regex e Gitleaks detectaram zero credenciais. |
| Performance | A | O Check acrescenta uma leitura local do baseline e a suíte dispensa a inicialização e os replays da fixture anterior de R4. Os dois pilotos preservam as medições de execução evitada. |
| Test Coverage | B | R4 perdeu a prova do vínculo com a célula. O sensor inteiro retorna 0 com as duas marcas verdes quando a célula de R3 volta a falhar nos dois casos. |
| Documentation | B | O handoff identifica o SHA anterior à entrega de R4. A saída integral dessa medição segue sem referência. Permanecem os dois registros de orientação da r1. |
| **Overall** | **B** | Os dois comportamentos de R3 foram corrigidos e reproduzidos. R5 registra a perda de cobertura da regressão na entrega mais recente. |

`Test Coverage` cai de A para B em relação à r3. A regressão fica registrada no gate e a decisão de retomar a série cabe ao dono. [REVIEW r3](40-review-r3.md)

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | R4 aprova os dois casos mesmo quando a célula de R3 deixa de invocar o validador e volta a errar no replay. | [check-health.sh:162](../../../tests/check-health.sh#L162) · [checkpoint.md:17](checkpoint.md#L17) |
| 2 | LOW | O handoff atribui a suíte anterior a R4 a `a5718507` sem apontar a saída integral dessa execução. | [20-handoff-exec.md:7](20-handoff-exec.md#L7) |

Em duas execuções de `bash tests/check-health.sh` a partir da cópia de `162b5b98`, troquei somente a linha de R3 pela versão de `6ef290c9` entre o controle e a segunda execução. O Check R4 produziu `0 1 1` nos dois estados. Em uma fixture separada, `bash tests/check-checkpoint.sh --green <checkpoint-da-fixture>` confirmou a regressão no consumidor real. A célula antiga ainda passou no nominal. [Roteiro da reprodução](/tmp/sdd-review-r4.t0DezP/reproduce-r3.sh) · [Comparação](/tmp/sdd-review-r4.t0DezP/paired.log) · [Controle de R4](/tmp/sdd-review-r4.t0DezP/sandbox-r4-control.log) · [Sensor com célula antiga](/tmp/sdd-review-r4.t0DezP/sandbox-r4.log)

| Baseline isolado | Célula de `162b5b98` | Célula de `6ef290c9` |
|---|---|---|
| Total correto | `0 1`, replay rc 0 | `0 1`, replay rc 0 |
| Total correto e obsoleto | `0 0`, replay rc 1 | `0 1`, replay rc 0 |
| Total correto com comentário final | `0 1`, replay rc 0 | `0 0`, replay rc 1 |

O rc interno da célula foi 0 nesses seis casos. O replay da célula entregue também retornou 1 nos controles com só o total obsoleto, duas linhas idênticas e nenhuma entrada da chave. [Comparação](/tmp/sdd-review-r4.t0DezP/paired.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R5 | 1 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a"` → `0 1` |

## O que virou incremento

- **R5** exige uma regressão que passe com a célula entregue e acuse a restauração da célula antiga, preservando a separação entre texto do checkpoint e execução da suíte apresentada em `162b5b98`. A nova marca teve zero ocorrências na saída do sensor no controle. O Check deu `0 0` nesse ensaio. [Saída do Check proposto](/tmp/sdd-review-r4.t0DezP/r5-red.log)
- **R4 da r3** foi entregue em `bffdad64` e teve a implementação substituída em `162b5b98`. No replay isolado, o Check atual rejeita a mistura e aceita o comentário. A substituição preservou o resultado de R3 e perdeu o teste do vínculo com a célula. [REVIEW r3](40-review-r3.md) · [Comparação](/tmp/sdd-review-r4.t0DezP/paired.log)

```text
| R5 | Fazer a regressão de saúde acusar a perda do validador na célula de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a"` → `0 1` | pending | — |
```

## O que foi refutado

- **Os dois defeitos de R3 da r3 persistiriam.** O replay confirmou os dois resultados esperados na célula atual. O contraste com a célula antiga reproduziu o erro de cada lado. [Comparação](/tmp/sdd-review-r4.t0DezP/paired.log)
- **R4 perdeu toda a cobertura.** Os casos da sonda ainda exercitam a unicidade, a contagem e os comentários no validador compartilhado. A evidência que faltou foi a ligação desse validador ao Check de R3. [Sonda](../../../tests/check-health.sh#L156) · [Validador](../../../tests/check-findings-baseline.awk)
- **Os resultados históricos do contador, das duas propriedades de R4 e dos guias ausentes carecem de evidência.** O contador sobre o conteúdo de `50ca7725` devolveu 70. Os logs do EXEC mostram as duas marcas verdes e os dois vermelhos da célula antiga na entrega `bffdad64`, além dos três caminhos ausentes na cópia mínima. O log integral preservado ao fim de R4 contém as 21 etapas e `suite green`. O extrato e o handoff registram o resultado anterior em `a5718507`. A saída integral dessa execução segue sem referência. [Contagem](/tmp/sdd-review-r4.t0DezP/historical-count.log) · [Controle do EXEC](/tmp/sdd-delta-r4.Ex9N9m/green.log) · [Reprodução do EXEC](/tmp/sdd-delta-r4.Ex9N9m/red-complete.log) · [Guias ausentes](/tmp/sdd-delta-r4.Ex9N9m/red-hat.log) · [Suíte do EXEC](/tmp/sdd-delta-r4.Ex9N9m/suite.log)

## Achados fora de escopo

- Registrei o achado de prosa como recorrência no item aberto sobre vincular saídas aos comandos e SHAs do handoff. A recorrência dos três guias do catálogo já está registrada nesta missão. Os dois registros de orientação da r1 seguem abertos. [Backlog](../../../TODO.md)

## Pendências / Decisions for a Human

A nota de `Test Coverage` regrediu nesta rodada. A decisão é se a série deve retomar pelo R5 já especificado.

### Ações recomendadas

- **CRITICAL** e **HIGH** — Nenhum.
- **MEDIUM** — R5 passa a observar a regressão da célula de R3.
- **LOW** — O registro de evidência histórica está no backlog.

_Custo da revisão. Skill `codereview` 2.30.1 solicitada e 2.30.3 registrada na instalação, com diferença restrita ao número de versão no arquivo principal. Um verificador `gpt-6.1-terra` leu 12 unidades em 18 chamadas. Um agente do mesmo modelo inspecionou o relatório anterior e o checkpoint em duas chamadas. Rodei a análise dos dois arquivos de código e a pesquisa de referências na sessão principal._
