---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 6
status: done
sessao: 01a2ad87-dd50-7671-ac32-6f3225471407
data: 2026-12-25 11:19
gate: "tests/run-all.sh (TEST_CMD) executado em 3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8 com árvore limpa, rc 0, suite green, 23 passos e 1080 âncoras válidas. Os sete Checks executaram no mesmo SHA com rc 0. R9 e F5 passaram no reteste. Test Coverage B pela falta de uma entrada histórica fixa no sensor do recibo legado. A reprodução de perda de compatibilidade abre R10."
reviewed_head: 3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8
---

# Review — rodada r6 — Menos voltas e menos espera

## TL;DR

R9 passou a recusar alterações isoladas de espaçamento antes de consertos já aprovados. F5 continuou passando e a fixture de aprovação delegada preservou as recusas quando a base ou o HEAD mudou.
Houve um achado de cobertura. A sonda nova de compatibilidade passou mesmo quando uma cópia do leitor recusou um recibo gravado pela versão anterior. O Check de R10 exige uma entrada histórica fixa. Nota geral B.

## Nota da rodada

Rodada DELTA de `/codereview:codereview base=1cb63dc0a06c4ffe43429ea9fc6a8fee3797a7b4` aplicada pelo fluxo da skill no Codex. Comparei essa base com `3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8` na branch `feat/l9a-menos-voltas-e-menos-espera`. A análise abrangeu dez caminhos do delta. O diário de execução entrou pelo resumo de boot.

- **Checks.** `/home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` nesse SHA, rc 0. O checkpoint não declara insumos para reúso seletivo e nenhum ID foi atestado. O sensor executou uma vez cada teste compartilhado nesta leva. [Log dos Checks](/tmp/sdd-l9a-review-r6.Xw7L3DhD/checks.log)
- **Suíte.** `tests/run-all.sh` nesse SHA, rc 0, execução integral com 23 passos verdes e 1080 âncoras válidas. A árvore estava limpa e o boot não trouxe bloco de reúso. [Log da suíte](/tmp/sdd-l9a-review-r6.Xw7L3DhD/suite.log)

| ID | Decisão | Motivo | Esperado | Obtido | rc |
|---|---|---|---|---|---|
| I1 | `executed` | Sem insumos declarados | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I2 | `executed` | Sem insumos declarados | `1 1 1` | `1 1 1` | 0 |
| I4 | `executed` | Sem insumos declarados | `1 1 1 1 1` | `1 1 1 1 1` | 0 |
| I5 | `executed` | Sem insumos declarados | `1 1 1` | `1 1 1` | 0 |
| R8 | `executed` | Sem insumos declarados | `0 0 0 1` | `0 0 0 1` | 0 |
| F5 | `executed` | Sem insumos declarados | `1` | `1` | 0 |
| R9 | `executed` | Sem insumos declarados | `1` | `1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R8","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 0 0 1","got":"0 0 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F5","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R9","head":"3bd0f58abd96910e0f0ae81ab02ab81e5fcc93e8","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

PASS. A pré-varredura com regex e Gitleaks cobriu os 10 arquivos analisados, sem ocorrências ou erros.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O inventário dá ao leitor um critério explícito para preservar o separador de um conserto aprovado. O reteste fechou a causa da r5. |
| Type Safety | A | O leitor extrai o inventário pelo formato da linha e trata sua ausência. As duas formas do recibo passaram com dados reais de fixture. |
| Error Handling | A | O leitor recusou com rc 1 a linha solta antes de F5 ou R8 aprovados e a edição de um Check. A fixture de aprovação recusou tanto a troca de base quanto a troca de HEAD. |
| Security | A | A varredura do delta encontrou zero segredos. A emissão preserva a troca atômica do recibo. |
| Performance | A | A verificação continua com um conjunto limitado de variantes, sem E/S adicional em cada variante. O inventário é lido do mesmo recibo. |
| Test Coverage | B | A sonda de compatibilidade usa o snapshot da versão em teste para fabricar a entrada antiga e ficou verde após uma mudança que tornou ilegível um recibo histórico. |
| Documentation | A | A documentação distingue os dois formatos. O plano e a QA registram a limitação de espaçamentos mistos. As verificações dos registros desta rodada confirmaram os fatos ou reduziram os apontamentos a forma. |
| **Overall** | **B** | R9 fechou a regressão da r5. A compatibilidade foi confirmada no leitor atual e ainda precisa de uma prova automatizada independente do emissor atual. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O caso legado da sonda produz a entrada com o fingerprint calculado pelo snapshot do próprio leitor em teste. Uma mudança no formato canônico do checkpoint sem inventário passou pelas quatro sondas e fez o leitor recusar um recibo realmente emitido pela versão anterior. | `tests/check-codex-runner.sh:854`, `docs/plan-only.md:103` |

### Reprodução do achado 1

1. Em diretório temporário, grave um recibo de plano sem inventário com o código da base `1cb63dc0`. Mantenha o recibo e seus três artefatos fixos.
2. Rode as quatro asserções de readback de `tests/check-codex-runner.sh` e `python3 -B bin/sdd-plan-readback.py check <pasta>` no recibo da base. Obtive quatro asserções verdes e rc 0 no recibo.
3. Em outra cópia temporária, mude só o tratamento do fim do checkpoint na projeção sem inventário para produzir uma única quebra final. Obtive as mesmas quatro asserções verdes, inclusive `plan readback distinguishes new receipts from legacy receipts`. O recibo da base passou a dar rc 1 com `the receipt does not attest to this version of the plan`.

O controle fixa uma entrada produzida antes de R9. A reprodução demonstra a lacuna de teste e o leitor do HEAD aceitou o recibo histórico. [Reprodução](/tmp/sdd-l9a-review-r6.Xw7L3DhD/legacy-coverage.sh) · [Saída](/tmp/sdd-l9a-review-r6.Xw7L3DhD/legacy-coverage.log)

### Comparação com a r5

| Commit | Papel no delta |
|---|---|
| `208414be` | Abriu R9 e registrou o exemplo de Check da QA no backlog. A contagem atual e a catraca conferem em 49. |
| `1f539c8d` | Corrigiu R9 e alterou o leitor, as sondas e a documentação do recibo. |
| `d117ea03` | Marcou R9 como `done` e entregou à QA o reteste de R9 e F5. |
| `c0da4c4f` | Corrigiu a fixture de aprovação delegada. A sonda controlada reproduziu a falha anterior e passou nos três cenários com a fixture atual. |
| `e1478b58` | Registrou a recuperação da suíte de EXEC. |
| `3bd0f58a` | Registrou o reteste da QA em `e1478b58`. Fora do diário, o diff entre os dois SHAs contém só o handoff da QA. |

A nota de Code Quality subiu de B para A com o conserto de R9. A nota geral continua B pela prova de compatibilidade ainda ausente no sensor. O caso anterior era um veredito incorreto do leitor. O achado desta rodada é uma lacuna na sonda introduzida com R9.

### Riscos vinculados

| Incremento | Propriedade medida |
|---|---|
| I1 | A asserção de boot compara aviso presente em REVIEW com aviso ausente em DOCS. O censo cobre o runner e o chapéu. O teste de ordem exige as duas disposições antes de `review-ci`. |
| I2 | A sonda de leitura recusa a linha solta e o Check alterado e aceita o conserto junto do título. R9 acrescenta o caso de uma linha solta antes de conserto aprovado. A sonda de teto exige a entrega do argumento, ignora a variável homônima e mede os valores inválidos. O adaptador mede o `timeout`. |
| I4 | O gerador exige zero escapes, documentos aceitos e o controle com escape. A sonda dos nomes de função usa Git temporário com os drivers de Bash e Python, como a fixture do catálogo. |
| I5 | Os casos negativos exigem reabrir a QA para subpastas de `docs/`, agentes, código e `CHANGELOG.md`. O controle dos caminhos de registro exige manter o veredito. |

### Cobertura, sincronização e referências

- Código analisado no delta. `bin/sdd-plan-readback.py`, `tests/check-codex-runner.sh` e `tests/check-worker.sh`. Os dois scripts de teste e a jornada de QA exercitam os pontos alterados.
- Prosa verificada no delta. `20-handoff-exec.md`, `30-handoff-qa.md`, `40-review-r5.md`, `checkpoint.md`, `docs/plan-only.md` e o arquivo de backlog. A linha de `tests/health-baseline.txt` foi verificada como entrada do sensor.
- A varredura de referências encontrou chamadas para `receipt_header`, o inventário e ambas as sondas introduzidas. O censo da grafia retirada de I3 deu zero correspondências na superfície ativa, tanto na base da rodada quanto no HEAD. [Controles](/tmp/sdd-l9a-review-r6.Xw7L3DhD/controls.log)

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R10 | 1 | `o=$(bash tests/check-codex-runner.sh 2>&1) && grep -c '^  ok    plan readback verifies receipts issued before the fix inventory$' <<< "$o"` → `1` |

## O que virou incremento

| R10 | Testar a leitura de um recibo emitido antes do inventário com entrada legada fixa, conforme o achado 1 de [r6](40-review-r6.md#reprodução-do-achado-1) | `o=$(bash tests/check-codex-runner.sh 2>&1) && grep -c '^  ok    plan readback verifies receipts issued before the fix inventory$' <<< "$o"` → `1` | pending | — |

- A sonda durável de R10 deve consumir um recibo fixo emitido antes do inventário e verificar rc 0 no original e após o acréscimo permitido de um conserto. Deve preservar as recusas de R9. A reprodução usa um recibo emitido pela base e exerce a jornada do leitor. A nova asserção ainda não existe, como mostra a contagem `0` com rc 1 no sensor atual. [Red do Check](/tmp/sdd-l9a-review-r6.Xw7L3DhD/r10-red.log)
- R9 da r5 fechou em `1f539c8d`. Para F5 e R8 a base deu `0 0` e o HEAD, `0 1` ao acrescentar só uma linha em branco antes do conserto aprovado. O Check R9 deu `1`. [Matriz de R9](/tmp/sdd-l9a-review-r6.Xw7L3DhD/readback-matrix.log)
- F5 permaneceu com `0 0 0 1 1`. A aprovação delegada com `c0da4c4f` passou nos casos de base e HEAD estáveis, base alterada e HEAD alterado. A versão anterior da fixture reproduziu o pipe quebrado no caso estável. [Matriz de F5](/tmp/sdd-l9a-review-r6.Xw7L3DhD/f5.log) · [Fixture anterior](/tmp/sdd-l9a-review-r6.Xw7L3DhD/worker-before.log) · [Fixture atual](/tmp/sdd-l9a-review-r6.Xw7L3DhD/worker-head.log)

## O que foi refutado

- O leitor atual aceitou o recibo histórico com rc 0. A falha da cópia com formatação alterada demonstra fragilidade do teste. [Controle histórico](/tmp/sdd-l9a-review-r6.Xw7L3DhD/legacy-coverage.log)
- Dois consertos acrescentados com espaçamentos mistos deram rc 1 tanto na base quanto no HEAD. O plano de I2 declara esse limite e a QA registra o procedimento. Os controles com separadores uniformes passaram. [Plano de I2](01-plano.md#i2--recibo-do-plano-e-teto-do-turno-do-codex) · [Matriz](/tmp/sdd-l9a-review-r6.Xw7L3DhD/readback-matrix.log)
- Os quatro zeros do TL;DR da QA descrevem aquela rodada. O commit da QA não acrescentou arquivos de specs nem linhas ao checkpoint. O handoff registra jornadas de terminal, remete o único achado citado à r5 e explicita que nenhuma decisão nova saiu da QA. [QA](30-handoff-qa.md) · [Controles](/tmp/sdd-l9a-review-r6.Xw7L3DhD/controls.log)
- O censo histórico da grafia retirada foi refeito no SHA da r5 com zero correspondências. A restauração dos blobs dos sete arquivos consta da evidência daquele relatório. A afirmação sobre órfãos relata o resultado da busca, sem alegar uma contagem independente. [Censo atual](/tmp/sdd-l9a-review-r6.Xw7L3DhD/controls.log) · [Comparações da r5](/tmp/sdd-l9a-review-r5.2GFMr8tw/revert.log)

## Achados fora de escopo

O exemplo de Check do chapéu da QA continua no item que a r5 registrou em `TODO.md`. O artefato e a catraca conferem. [Backlog](../../../TODO.md)

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R10. Preserve um recibo anterior à mudança como entrada do teste automatizado e prove que o sensor detecta a perda de compatibilidade reproduzida nesta rodada.

## Deferred (form)

- `40-review-r5.md:94` poderia incluir o comando literal do censo. A rodada reproduziu o resultado com zero ocorrências no SHA histórico. A nota de Documentation se mantém.
- `30-handoff-qa.md:20` poderia apontar os quatro zeros para as seções correspondentes. O diff e o handoff sustentam a afirmação. A nota de Documentation se mantém.

### Boot da próxima fase

O EXEC começa pelo R10 do checkpoint e pela reprodução do achado 1. Registre uma entrada legada fixa com a versão anterior ao inventário. Feche o Check de R10 e repita os Checks de F5 e R9.

_Cost footprint: skill 2.30.6, análise de código e varredura de referências na sessão principal, três verificadores de prosa com gpt-6.1-terra. Os verificadores examinaram 130 unidades e registraram 6 a 20 chamadas cada. A suíte e os Checks executaram integralmente._
