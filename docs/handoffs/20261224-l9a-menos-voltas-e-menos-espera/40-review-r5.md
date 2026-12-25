---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 5
status: done
sessao: 01a2ad39-7d99-7442-8ee4-40a82eac1533
data: 2026-12-25 09:52
gate: "SDD_TEST_JOBS=6 tests/run-all.sh (TEST_CMD) executado em 1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4 com árvore limpa, rc 0, suite green, 23 passos e 1080 âncoras do catálogo válidas em 444,00 s. Os seis Checks executaram com rc 0 em 547,75 s. R8 retirou o caminho de R6 e R7. F5 passou no reteste da QA. R9 reproduz uma causa distinta: o recibo aceita uma linha em branco acrescentada isoladamente antes de F ou R já registrado, com rc 0 onde o contrato exige rc 1 (Code Quality, Error Handling e Test Coverage)."
reviewed_head: 1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4
---

# Review — rodada r5 — Menos voltas e menos espera

## TL;DR

A suíte e os seis Checks passaram. R8 retirou o caminho de R6 e R7 e o reteste de F5 manteve os cinco resultados da QA.
A r5 reproduziu um aceite indevido do recibo ao acrescentar somente uma linha em branco antes de um conserto já registrado.
O achado virou R9. O exemplo de Check no chapéu de QA foi encaminhado ao backlog. Nota geral B.

## Nota da rodada

Delta `base=ded23a60f9880658f988864f62a4f669f9866e03` até `1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4`, na branch `feat/l9a-menos-voltas-e-menos-espera`. Os 17 commits e os 34 caminhos do delta foram avaliados com a exclusão pedida para o diário append-only. As três cópias de chapéus espelhadas em `.claude/agents/` foram comparadas aos originais. Os registros de evidência da r4 e a catraca foram lidos como dados de execução.

- `SDD_TEST_JOBS=6 /home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4` deu rc 0 em 547,75 s. O checkpoint declara zero opt-ins. `verified_inputs` ficou vazio. A partilha dentro desta execução cobriu as chamadas aos sensores de autonomia, Codex e gates. [Saída dos Checks](/tmp/sdd-l9a-review-r5.2GFMr8tw/checks.log)
- `SDD_TEST_JOBS=6 tests/run-all.sh` executou em `1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4` com árvore limpa e deu rc 0, `suite green`, 23 passos e 1080 âncoras válidas em 444,00 s. O boot não trouxe comprovante de suíte para este SHA. [Saída da suíte](/tmp/sdd-l9a-review-r5.2GFMr8tw/suite.log)

| Check | Esperado e obtido | Decisão e motivo |
|---|---|---|
| I1 | `1 1 1 1 1` | `executed`. Sem opt-in. |
| I2 | `1 1 1` | `executed`. Sem opt-in. |
| I4 | `1 1 1 1 1` | `executed`. Sem opt-in. |
| I5 | `1 1 1` | `executed`. Sem opt-in. |
| R8 | `0 0 0 1` | `executed`. Sem opt-in. |
| F5 | `1` | `executed`. Sem opt-in. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R8","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0 0 1","got":"0 0 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F5","head":"1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

**PASS.** Regex e Gitleaks examinaram 34 arquivos e 545 linhas acrescentadas, com zero ocorrências e zero erros. [Saída da varredura](/tmp/sdd-l9a-review-r5.2GFMr8tw/secrets.json)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | R9 reproduz uma decisão incorreta ao normalizar pelo espaçamento adjacente sem distinguir consertos acrescentados dos já presentes. |
| Type Safety | A | Os modos internos são produzidos pelo próprio leitor e o caminho restaurado dos Checks mantém a validação das entradas da CLI. |
| Error Handling | B | O leitor atual retorna rc 0 para uma alteração isolada que o contrato do recibo manda recusar. |
| Security | A | A varredura passou e a alteração de uma célula de Check continuou recusada nos controles do recibo. |
| Performance | A | O delta retirou a projeção de logs e preservou o aviso de suíte. A comparação da ordem, da saída e do rc da suíte serial e paralela passou. |
| Test Coverage | B | Os sensores cobrem a inclusão de um novo F5 e a alteração de um Check. Falta a combinação de uma nova linha em branco com um conserto já registrado. |
| Documentation | B | O exemplo recolocado no chapéu da QA tem um resultado esperado que o leitor recusa antes de executar a célula. |
| **Overall** | **B** | O aceite incorreto do recibo exige R9. A retirada prevista de I3 e o reteste de F5 foram confirmados. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O recibo aceita uma mudança isolada de espaçamento antes de um F ou R que já estava no checkpoint aprovado. | `bin/sdd-plan-readback.py:61`, `bin/sdd-plan-readback.py:133` |
| 2 | MEDIUM | O exemplo de Check da QA deixa o esperado fora das crases e a execução recusa a célula quando ela chega a `done`. | `agents/sdd-qa.md:134`, `.claude/agents/sdd-qa.md:134` |

### Reprodução de R9

1. Copie os três artefatos do plano para uma pasta temporária. Use o checkpoint de `a0d99615` e, no fim dele, acrescente uma linha em branco e um F5 de fixture. Grave o recibo com `python3 -B bin/sdd-plan-readback.py snapshot <pasta>` e `record <pasta> <fingerprint>`, com `APTO` e uma linha de evidência na entrada.
2. Rode `python3 -B bin/sdd-plan-readback.py check <pasta>`. A entrada recém-aprovada devolve rc 0.
3. Acrescente somente mais uma linha em branco imediatamente antes do mesmo F5 e repita `check`. O diff da fixture contém uma única linha acrescentada. O leitor de `42ce7f45` deu rc 1 e o leitor em `1cb63dc0` deu rc 0. Repetir com um R8 no lugar do F5 produziu o mesmo contraste. O esperado é rc 1, conforme `docs/plan-only.md:99`. [Script](/tmp/sdd-l9a-review-r5.2GFMr8tw/existing-fix.sh) · [Diffs e códigos](/tmp/sdd-l9a-review-r5.2GFMr8tw/existing-fix.log)

O modo `one` retira a linha anterior ao item de conserto mesmo quando o recibo já havia sido emitido com aquele item. Os cinco casos do handoff da QA mantiveram `0 0 0 1 1` no leitor atual, inclusive a recusa de um Check alterado. [Reteste da QA](/tmp/sdd-l9a-review-r5.2GFMr8tw/receipts.log)

### Reprodução do exemplo da QA

Em um Git temporário, preenchi o comando no exemplo de `agents/sdd-qa.md:134` com um comando que imprime `green` e deixa uma testemunha. A célula usou `done` e manteve o esperado sem crases. `--check` deu rc 0 e `--green` deu rc 1, com `no Check was run` e sem testemunha. Com o mesmo comando e esperado `green` entre crases, `--green` deu rc 0 e a testemunha apareceu. O texto também estava na versão anterior à missão e voltou com R8, que mudou essa linha no delta. [Comandos e resultados](/tmp/sdd-l9a-review-r5.2GFMr8tw/qa-cell.log) · [Script](/tmp/sdd-l9a-review-r5.2GFMr8tw/qa-cell.sh)

### Riscos vinculados

| Incremento | Mitigação lida nas asserções |
|---|---|
| I1 | A sonda compara REVIEW e DOCS no mesmo cenário. O censo exige zero ocorrências do mecanismo antigo e do rótulo no chapéu, com os controles do produtor e do marcador de medida. A sonda do ato `review` exige as duas disposições e a espera dos bots antes de `review-ci`. |
| I2 | O Check exige recusar uma linha em branco isolada no caso sem conserto preexistente e uma célula de Check alterada. Exige o aceite do F colado ao título seguinte após a separação aprovada. R9 cobre a lacuna com F ou R já presente em um recibo reemitido. A sonda do teto mede os argumentos e as recusas no runner, e o teste do adaptador mede o `timeout`. |
| I4 | A linha `ok` do gerador requer corpus vivo e nenhum pendente aceito. O oráculo tem controle sabotado com escapes. A sonda de `.gitattributes` exercita os drivers Bash e Python em Git temporário e a fixture do catálogo copia o arquivo. |
| I5 | Os controles preservam QA nos caminhos listados e reabrem para subpasta de `docs/`, `agents/`, código e `CHANGELOG.md`. A sonda ainda confere descendentes de `README.md/`. |

### Cobertura, sincronização e referências

- `bin/sdd:1084` mantém a associação em memória usada no aviso da suíte verde. A remoção de `.log.head` foi exercitada pela sonda de dry-run, pelos controles de aviso verde e pela recusa de `--suite-log`. A ADR 0038, os chapéus e os templates retiraram o contrato de projeção.
- `bin/sdd-plan-readback.py` teve a jornada independente de `snapshot`, `record` e `check` repetida. O contrato em `docs/plan-only.md:99–101` descreve o resultado exigido de R9.
- A varredura de referências do delta confirmou os usos do parâmetro `fix_spacing`, a chamada da sonda acrescentada e a ausência das grafias antigas de I3 na superfície ativa examinada. Nenhum símbolo órfão foi confirmado. [Censo de retirada](/tmp/sdd-l9a-review-r5.2GFMr8tw/revert.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R9 | 1 | `o=$(bash tests/check-codex-runner.sh 2>&1); grep -c '^  ok    plan readback rejects a blank line added before an existing fix row$' <<< "$o"` → `1` |

## O que virou incremento

| R9 | Recusar uma linha em branco acrescentada antes de um conserto já registrado, conforme o achado 1 de [r5](40-review-r5.md#reprodução-de-r9) | `o=$(bash tests/check-codex-runner.sh 2>&1); grep -c '^  ok    plan readback rejects a blank line added before an existing fix row$' <<< "$o"` → `1` | pending | — |

- R6 e R7 da r4 foram tratados em `f4875715` e `5b8fe362`, com os fechamentos em `1c8d594d` e `f8c38fa9`. A QA abriu F4 pelo conteúdo do produtor misturado ao do sensor e `553e967f` tratou essa causa. As duas asserções passaram na [suíte de R7](/tmp/sdd-r7.DZy9Tw/suite-green.log). `0839c968` retirou I3 e os consertos pela decisão 11. O Check R8 deu `0 0 0 1`. O comando explícito com `--suite-log x` deu rc 96. Os blobs do leitor de Checks, do produtor e dos chapéus tocados por I3 coincidiram com os de `53b8f274`. [Recusa da opção](/tmp/sdd-l9a-review-r5.2GFMr8tw/no-suite-log.log) · [Comparação](/tmp/sdd-l9a-review-r5.2GFMr8tw/revert.log)
- `d9633944`, `61bb3dd2`, `53525160` e `a0d99615` registraram a emenda, a leitura e a aprovação do plano após R8. `42ce7f45` abriu F5. `93b70039` fechou F5 no código, com Check `1`. `5c03996b` e `1cb63dc0` registraram o reteste. O delta do último SHA avaliado pela QA até o SHA desta rodada traz o fechamento da QA e a nota de execução.
- A nota geral muda de C para B com a retirada do escopo de R6 e R7. R9 tem causa distinta no leitor do recibo de plano, alterado por F5. O próximo ciclo tem uma entrada e um veredito para corrigir.

## O que foi refutado

- Uma hipótese de que F5 deixou passar edição de Check foi refutada pelo caso da QA com a alteração de `1 1 1 1 1` e a nova separação. Ambos os leitores deram rc 1. R9 trata a edição isolada de espaçamento com um conserto preexistente. [Reteste](/tmp/sdd-l9a-review-r5.2GFMr8tw/receipts.log)
- O registro das durações aproximadas da decisão 11 pode ser conferido pelos marcos Git. Foram 132 min de `45ca270f` a `4eff86fd` e 437 min de `4eff86fd` a `553e967f`. O censo de grafias antigas e as saídas dos Checks confirmam as alegações de retirada e os 11 rótulos ativos da leitura independente. [Marcos](/tmp/sdd-l9a-review-r5.2GFMr8tw/controls.log) · [Checks](/tmp/sdd-l9a-review-r5.2GFMr8tw/checks.log)
- Os 13 registros de evidência da r4 coincidem com o log daquela rodada. São entradas do leitor de evidência, com marco e dados preservados no relatório histórico. A catraca de entrada desta rodada registrava 48 itens, igual à contagem de `tests/check-todo.sh --count TODO.md`. [Comparações](/tmp/sdd-l9a-review-r5.2GFMr8tw/controls.log)

## Achados fora de escopo

O achado 2 é de prosa operacional. Foi registrado em `TODO.md` como «O exemplo de F no chapéu de QA passa no lint e falha ao executar o Check». A catraca acompanha o novo item.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R9. No mesmo sensor, prove que o recibo recém-emitido aceita o checkpoint original, recusa a nova linha isolada antes de F e R já registrados e mantém os cinco resultados de F5.
- Resolva o exemplo da QA pelo item de backlog, exercitando o comando e a jornada com o leitor real.

## Deferred (form)

- As referências numéricas alteradas em `TODO.md:76,88,145,181,190,198,225,232,276,291,323,358` ficaram de seis a dez linhas antes dos seus símbolos. A catraca de âncoras localiza o símbolo dentro da janela aceita. Ajuste de precisão editorial, com a nota preservada.
- Em `docs/adr/0038-the-gate-suite-answers-review-and-checks.md:80`, explicitar a condição do replay seletivo daria mais precisão à nota sobre o custo que restou. O parágrafo descreve o custo após retirar a resposta pelo log, e `docs/pipeline.md:510–514` dá a condição para reúso entre rodadas.

### Boot da próxima fase

Reproduza [R9](#reprodução-de-r9) no leitor do recibo e feche seu Check com TDD. Repita a matriz F5 do handoff de QA, que continua dando `0 0 0 1 1`.

_Cost footprint: skill 2.30.6, dois revisores de código, três verificadores de prosa e uma varredura de referências com gpt-6.1-terra. Os verificadores leram 226 unidades. A fase principal repetiu as sondas de recibo e do exemplo da QA em diretórios temporários._
