---
missao: 20261130-sdd-delta-checks
fase: REVIEW
rodada: 3
status: done
sessao: 01a2502b-c773-78a2-84f4-751f0a1cf147
data: 2026-12-07 08:40
gate: No HEAD limpo `6ef290c9d3a37333c44123b9a3e78a4745b1fded`, `tests/run-all.sh` retornou 0 em 1357 s, com 21 etapas e `suite green`. `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou 0 em 2180 s e executou os seis Checks concluídos. R3 conciliou a catraca. O replay e a catraca divergiram nos casos isolados de baseline misto e linha comentada. `R4` está `pending` para EXEC.
reviewed_head: 6ef290c9d3a37333c44123b9a3e78a4745b1fded
---

# Review — rodada r3 — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

O commit `50ca7725` conciliou os 70 achados do backlog com o baseline. Os seis Checks e a suíte integral passaram.
Em cópia isolada, o Check aceitou o baseline misto e rejeitou uma linha correta com comentário. A catraca deu o veredito oposto em cada caso.
A nota geral é **B**. `R4` aguarda EXEC para cobrir os dois casos.

## Nota da rodada

A revisão usou `codereview base=472af7bb88a987786a1669be234288f3dcd790d7`. `bin/sdd review-base 20261130-sdd-delta-checks` retornou a mesma base. O delta até `6ef290c9d3a37333c44123b9a3e78a4745b1fded` tem três commits. Examinei os quatro caminhos do delta que contêm o baseline, o checkpoint e os dois relatórios. As notas de execução vieram do extrato recebido no boot. O verificador conferiu as unidades editadas do handoff de EXEC. A evidência estruturada da r2 também recebeu revisão do contrato consumido pelo leitor. [EXEC](20-handoff-exec.md) · [QA](30-handoff-qa.md) · [REVIEW r2](40-review-r2.md)

`bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` retornou **0** em 2180 s no HEAD `6ef290c9d3a37333c44123b9a3e78a4745b1fded`. Todos os seis Checks `done` executaram. [Replay](/tmp/sdd-review-r3.o1qMzs/checks.log)

| ID | Decisão | Motivo | Esperado | Observado | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |
| I2 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| I3 | `executed` | Sem declaração elegível. | `0 1 0 1` | `0 1 0 1` | 0 |
| R1 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R2 | `executed` | Sem declaração elegível. | `0 1 1` | `0 1 1` | 0 |
| R3 | `executed` | Sem declaração elegível. | `0 1` | `0 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I1","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I2","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"I3","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R1","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R2","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261130-sdd-delta-checks","id":"R3","head":"6ef290c9d3a37333c44123b9a3e78a4745b1fded","round":3,"decision":"executed","reason":"no eligible declaration","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

`tests/run-all.sh` retornou **0** em 1357 s no mesmo HEAD, com 21 etapas e `suite green`. A suíte registrou 3 skips condicionados a `SDD_TEST_NATIVE_CODEX`. A integração usa o transporte simulado documentado pela QA. [Suíte](/tmp/sdd-review-r3.o1qMzs/suite.log) · [QA](30-handoff-qa.md)

### Vínculos de risco

`bash tests/check-checkpoint.sh --risks docs/handoffs/20261130-sdd-delta-checks` retornou 0. As células I1–I3 preservam as asserções e os rc que sustentam os vínculos do plano. [Plano](01-plano.md) · [QA](30-handoff-qa.md)

| Vínculo | Propriedade verificada |
|---|---|
| I1, economia real | O piloto no mesmo HEAD reexecutou 10 Checks no integral e 9 no seletivo, com os mesmos vereditos. Os dois R históricos executaram. A janela seletiva do piloto foi 1,184 s maior. |
| I1, fechamento de insumos | O `--selftest` mede reexecução por mudanças de célula, esperado, insumos compartilhados, configuração e ambiente e por prova insuficiente. A análise do conjunto declarado integra o aceite do reúso. |
| I2, prova original | A fixture de três rodadas rastreia a execução original e reexecuta por lacuna, ambiguidade, origem divergente ou mudança intermediária seguida de restauração. |
| I2, Check vermelho | A fixture mede esperado, observado e rc agregado da divergência e o rc separado da suíte. O worker conserva a recusa de integração mesmo com `local/ci` verde. |
| I2, integração no SHA certo | A fixture do worker observa `review-ci` no SHA publicado simulado e recusa separadamente status e recibo do SHA anterior. |
| I3, prova da suíte | A fixture varia SHA, comando, log, árvore, modo e ferramenta. R1 cobre mudança de bytes ou permissões com status Git limpo. O piloto com seleção fixa mediu duas chamadas integrais no controle e uma com reúso. |
| I3, independência de `review-ci` | A fixture do worker observa uma execução integral independente no SHA publicado, com `local/ci` e recibo correspondentes, mesmo com prova reutilizada pela REVIEW. |

[Registro I1](record-I1.md) · [Registro I2](record-I2.md) · [Registro I3](record-I3.md)

### Detecção de credenciais

| Arquivos | Linhas adicionadas | Ocorrências | Erros | Resultado |
|---|---|---|---|---|
| 4 | 168 | 0 | 0 | `PASS` |

Regex e Gitleaks analisaram o mesmo range e os mesmos caminhos do delta revisado. [Saída da varredura](/tmp/sdd-review-r3.o1qMzs/secrets.json)

### Cobertura

| Artefato | Evidência |
|---|---|
| `tests/health-baseline.txt:26` | O contador canônico retornou 70. A catraca isolada aceitou o valor atual e reprovou a restauração de 69. |
| `checkpoint.md:17` | `--green` reprovou o baseline com apenas 69 e o com duas linhas 70. O caso misto passou no Check e foi rejeitado pela catraca. A linha correta com comentário produziu a divergência inversa. |
| I1–I3, R1 e R2 | O replay executou as asserções nominais. A suíte integral exercitou sintaxe, lint, runner e worker. |

### Sincronização da documentação

O handoff de EXEC aponta para o commit que atualizou o baseline e dá os resultados reproduzidos. As duas divergências de orientação sobre replay e repetição da suíte continuam registradas no backlog. [Handoff de EXEC](20-handoff-exec.md) · [Backlog](../../../TODO.md)

### Código morto

O delta substituiu um valor de configuração e acrescentou uma célula que o leitor executou. A varredura dos artefatos do delta encontrou zero símbolos adicionados ou órfãos.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O ajuste pontual mantém o contador canônico e a catraca existentes. A célula registra o rc do contador e a contagem observada. |
| Type Safety | A | A linha editada preserva a chave e o formato numérico consumidos pela catraca. O comando compara a saída inteira do contador. |
| Error Handling | A | A catraca retorna 0 para o baseline corrigido, inclusive com comentário, e 1 para a linha obsoleta isolada ou junto da correta. |
| Security | A | Regex e Gitleaks encontraram zero credenciais e zero erros no delta examinado. |
| Performance | A | O delta muda um valor da catraca e adiciona um contador local ao replay. Os pilotos anteriores mantêm a evidência de uma repetição evitada em cada comparação. |
| Test Coverage | A | Os seis Checks e as 21 etapas passaram. A catraca isolada acusou os dois cenários adversos e aceitou o formato documentado. R4 acrescenta cobertura para o próprio Check. |
| Documentation | B | As duas divergências de orientação apontadas na r1 seguem abertas no backlog. |
| **Overall** | **B** | R3 fechou a divergência medida na r2. As duas divergências do Check em relação à catraca seguem para R4. |

Error Handling sobe de B para A com `50ca7725`. As demais notas da r2 se mantêm.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O Check de R3 fica verde quando uma linha com a contagem atual e outra com valor obsoleto coexistem. | `checkpoint.md:17` |
| 2 | LOW | O Check de R3 rejeita uma linha válida com comentário final, admitido pelo formato do baseline. | `checkpoint.md:17`, `tests/health-baseline.txt:14` |

Executei em cópia isolada o `--green` real com a célula de R3 extraída do checkpoint. Para o baseline com apenas `69`, o esperado era `0 1`, a célula produziu `0 0` com rc 0 e o replay retornou 1. Com `70` e `69` juntos, a célula produziu `0 1` e o replay retornou 0. Nesse mesmo cenário, a função da catraca identificou `todo-findings 69` como entrada obsoleta e retornou 1. Os controles com somente `70` passaram antes e depois. No segundo ensaio, `todo-findings 70   # contagem do arquivo de achados` produziu `0 0` e rc 1 no replay, enquanto a catraca aceitou a linha e retornou 0. A tentativa de executar `bin/sdd health` inteiro atingiu o teto de 120 s e retornou 124. A comparação usou a função da catraca em cópia isolada. [Replay de R3 isolado](/tmp/sdd-review-r3.o1qMzs/checkpoint-fixture.log) · [Catraca isolada](/tmp/sdd-review-r3.o1qMzs/ratchet.log) · [Linha com comentário](/tmp/sdd-review-r3.o1qMzs/annotated.log) · [Execução integral de health](/tmp/sdd-review-r3.o1qMzs/health.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R4 | 1 e 2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review Check rejects conflicting todo-findings entries$' <<< "$o"); b=$(grep -c '^  ok    review Check accepts todo-findings with a trailing comment$' <<< "$o"); echo "$r $a $b"` → `0 1 1` |

## O que virou incremento

- **R4** exige que a regressão exercite o mesmo Check de R3 em uma cópia isolada. O replay deve aprovar uma linha válida, inclusive com comentário no formato aceito pela catraca, e reprovar a linha obsoleta sozinha ou junto da correta. O comando de R4 retornou `0 0 0` no HEAD revisado. O esperado é `0 1 1`, com uma marca por propriedade. [Saída do sensor](/tmp/sdd-review-r3.o1qMzs/r4-red.log)
- **R3 da r2**, fechado em `50ca7725`. O baseline contém uma linha `todo-findings 70`, em acordo com o contador. A função da catraca passou no controle e apontou duas falhas com o valor antigo. [Catraca isolada](/tmp/sdd-review-r3.o1qMzs/ratchet.log)

```text
| R4 | Alinhar o Check de R3 ao formato e à unicidade do baseline de saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review Check rejects conflicting todo-findings entries$' <<< "$o"); b=$(grep -c '^  ok    review Check accepts todo-findings with a trailing comment$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | pending | — |
```

## O que foi refutado

- **A divergência de contagem da r2 persistiria.** Na entrega `50ca7725`, o contador e a linha do baseline concordam em 70. O controle de R3 passou e a troca isolada por 69 reproduziu o vermelho. [Catraca isolada](/tmp/sdd-review-r3.o1qMzs/ratchet.log)
- **A r2 teria publicado tempos sem medição.** Os arquivos de duração registram 1384 s para a suíte e 2190 s para o replay, com rc 0 nos dois comandos. [Tempo da suíte](/tmp/sdd-l5e-r2.wUEMR1/suite.seconds) · [Tempo do replay](/tmp/sdd-l5e-r2.wUEMR1/checks.seconds)
- **Qualquer duplicação dessa chave daria verde no Check.** Duas linhas idênticas `todo-findings 70` produziram `0 2` e o replay retornou 1. O falso verde exige valores diferentes. [Replay de R3 isolado](/tmp/sdd-review-r3.o1qMzs/checkpoint-fixture.log)

## Achados fora de escopo

A orientação sobre quando forçar replay integral e a exigência de repetir a suíte com prova válida seguem nos dois itens abertos da r1. [Backlog](../../../TODO.md) · [REVIEW r1](40-review-r1.md)

## Pendências / Decisions for a Human

Nenhuma.

### Ações recomendadas

- **CRITICAL** — Nenhuma.
- **HIGH** — Nenhuma.
- **MEDIUM/LOW** — Fechar R4 com os casos de baseline misto e de linha válida comentada.
- **Forma** — Nenhuma.
- **Fora de escopo** — Dois registros de orientação da r1 seguem no backlog.

_Custo da revisão. Skill `codereview` 2.30.1 solicitada e 2.30.3 registrada na instalação, com arquivo principal igual salvo a versão. Um verificador `gpt-6.1-terra` leu 94 unidades em 13 chamadas. Um agente do mesmo modelo examinou os dois artefatos executáveis em 2 chamadas. A varredura de símbolos rodou na sessão principal._
