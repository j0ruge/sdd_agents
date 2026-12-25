---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 4
status: done
sessao: 01a2ac9c-617f-77d2-a1a8-58b6c9236b07
data: 2026-12-25 07:02
gate: "SDD_TEST_JOBS=6 tests/run-all.sh (TEST_CMD) executado em ded23a60f9880658f988864f62a4f669f9866e03 com árvore limpa, rc 0, suite green, 23 passos e 1081 âncoras válidas em 444.46 s. 13 Checks executados, rc 0, em 630.89 s. R5 e F3 passaram nos casos da QA. Em escopo comparável, preparo sem declaração reconhecida nem cabeçalho ainda dá falso verde (R6, Code Quality, Error Handling e Test Coverage). O filtro de início também faz o produtor do kit perder reúso após a primeira checagem de sintaxe (R7, Performance e Test Coverage)."
reviewed_head: ded23a60f9880658f988864f62a4f669f9866e03
---

# Review — rodada r4 — Menos voltas e menos espera


## TL;DR

A suíte e os 13 Checks passaram. R5 e F3 passaram nos cenários da QA.
R6 cobre o falso verde quando a suíte prepara a entrada fora dos passos registrados.
R7 cobre a perda de reúso com a suíte do próprio kit a partir de F3.
A nota geral ficou em C. O checkpoint encaminha os dois achados para EXEC.

## Nota da rodada

- `/codereview:codereview base=1895ba94926cb81d658006280bf014aab796a9ee` aplicado no Codex sobre `ded23a60f9880658f988864f62a4f669f9866e03`. Sete commits, oito arquivos analisados e 513 linhas acrescentadas na varredura. O arquivo contínuo de notas ficou fora da leitura. A verificação de prosa usou dois verificadores. Os marcadores e 11 registros da r3 foram conferidos no fluxo de código e coincidem byte a byte com o log original dos Checks.
- `SDD_TEST_JOBS=6 /home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `ded23a60f9880658f988864f62a4f669f9866e03`, rc 0, 13 Checks em 630.89 s. Todas as linhas foram executadas. O checkpoint declara zero opt-ins, `verified_inputs` ficou vazio e o boot veio sem log de suíte. [Saída dos Checks](/tmp/sdd-l9a-review-r4.qrjQhLfm/checks.log)
- `SDD_TEST_JOBS=6 tests/run-all.sh` em `ded23a60f9880658f988864f62a4f669f9866e03`, execução independente conforme `TEST_CMD`, rc 0, `suite green`, 23 passos, 1081 âncoras e 444.46 s. O boot veio sem bloco de reúso. [Saída da suíte](/tmp/sdd-l9a-review-r4.qrjQhLfm/suite.log)

| Check | Esperado | Obtido | rc da célula | Decisão |
|---|---|---|---:|---|
| I1 | `1 1 1 1 1` | `1 1 1 1 1` | 0 | `executed` |
| I2 | `1 1 1` | `1 1 1` | 0 | `executed` |
| I3 | `1 1 1 1 1` | `1 1 1 1 1` | 0 | `executed` |
| I4 | `1 1 1 1 1` | `1 1 1 1 1` | 0 | `executed` |
| I5 | `1 1 1` | `1 1 1` | 0 | `executed` |
| F1 | `1` | `1` | 0 | `executed` |
| R1 | `1` | `1` | 0 | `executed` |
| R2 | `1 1` | `1 1` | 0 | `executed` |
| F2 | `1` | `1` | 0 | `executed` |
| R3 | `1` | `1` | 0 | `executed` |
| R4 | `1` | `1` | 0 | `executed` |
| R5 | `1` | `1` | 0 | `executed` |
| F3 | `1` | `1` | 0 | `executed` |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I3","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F1","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R1","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R2","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F2","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R3","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R4","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R5","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F3","head":"ded23a60f9880658f988864f62a4f669f9866e03","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

**PASS.** Regex e Gitleaks examinaram oito arquivos, com zero ocorrências e zero erros. [Saída da varredura](/tmp/sdd-l9a-review-r4.qrjQhLfm/secrets.json)

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A ordem das declarações reconhecidas e dos cabeçalhos perde comandos que alteram a entrada antes das capturas. R6 reproduz o falso verde. |
| Type Safety | A | O awk entrega faixas numéricas e indicador 0 ou 1. A projeção continua restrita à gramática de capturas e contagens. |
| Error Handling | B | Em R6, o Check dá rc agregado 1 ao vivo e rc agregado 0 com o recibo genuíno. |
| Security | A | Regex e Gitleaks passaram. Os controles de produtor, HEAD e árvore limpa continuam exigidos e foram exercitados. |
| Performance | B | O primeiro passo real do kit impede o reúso até em série. A fixture de R7 troca suite por executed no mesmo log, com uma chamada evitável ao sensor. |
| Test Coverage | B | Os retestes de R5 e F3 passaram. Faltam o preparo ausente dos dois registros e a prova positiva pelo produtor real do gate. |
| Documentation | A | ADR, guia e template registram a regra serial. O handoff EXEC registra o efeito no produtor do kit. A evidência da varredura da r3 foi localizada. |
| **Overall** | **C** | Dois achados HIGH reproduzidos no delta, com falso verde e perda total da elegibilidade na suíte configurada do kit. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Um preparo feito fora das declarações reconhecidas e dos cabeçalhos altera a entrada da primeira captura. O leitor aceita a projeção como verde mesmo quando o replay ao vivo falha. | `tests/check-checkpoint.sh:2306`, `tests/check-checkpoint.sh:2343`, `tests/check-checkpoint.sh:2395` |
| 2 | HIGH | O filtro de início torna todos os sensores inelegíveis com o produtor configurado no kit. A suíte começa com `bash -n`, e a projeção de uma captura que vinha do log roda ao vivo depois de F3. | `tests/check-checkpoint.sh:2311`, `tests/check-checkpoint.sh:2343`, `tests/check-checkpoint.sh:2395` |

### Reprodução de R6

Use o bloco de [F3 do handoff de QA](30-handoff-qa.md#f3--falso-verde-com-uma-captura-após-preparo-da-suíte).
Nos dois cenários `prep-*`, substitua a emissão de `run "prepare" "$ROOT/tests/prepare.sh"` no
`tests/run-all.sh` da fixture por `bash "$ROOT/tests/prepare.sh"`. Refaça com
`run prepare "$ROOT/tests/prepare.sh" >/dev/null` para cobrir também o preparo pela função
`run` ausente dos dois registros. Mantenha os controles `clean-*`, com a prova inicialmente
`ready` e sem preparo. O produtor é `bash "$kit/bin/sdd-worker" review-suite "$dir" "$sha"`.
O replay usa `SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"`,
com e sem `--suite-log "$log"`.

Nas duas variantes de preparo, a suíte realmente executou `prepare` antes das capturas e
restaurou `proof.txt` para `stale`. O recibo aponta para o HEAD limpo. A primeira declaração
reconhecida e o primeiro cabeçalho são da captura A ou B, conforme a célula.

| Célula | Sem log fornecido | Com log e recibo |
|---|---|---|
| Duas capturas com preparo | `1 0`, rc agregado 1, `executed`, testemunha `a b` | `1 1`, rc agregado 0, `suite`, testemunha vazia |
| Uma captura com preparo | `0`, rc agregado 1, `executed`, testemunha `b` | `1`, rc agregado 0, `suite`, testemunha vazia |
| Controle de duas capturas | `1 1`, rc agregado 0, `executed`, testemunha `a b` | `1 1`, rc agregado 0, `suite`, testemunha vazia |
| Controle de uma captura | `1`, rc agregado 0, `executed`, testemunha `b` | `1`, rc agregado 0, `suite`, testemunha vazia |

Na captura única com preparo, o rc da célula foi 1 ao vivo e 0 pelo log. Na célula
dupla, o `echo` final devolveu 0 em ambos. O veredito agregado esperado em ambas as
células com preparo é 1 com ou sem log. O leitor de `1895ba94` deu os mesmos
vereditos e testemunhas nas mesmas variantes. [Comparação com a r3](/tmp/sdd-l9a-review-r4.qrjQhLfm/replay-prefixo-r3.log)
[Script](/tmp/sdd-l9a-review-r4.qrjQhLfm/replay-prefixo-invisivel.sh) · [Saídas e testemunhas](/tmp/sdd-l9a-review-r4.qrjQhLfm/replay-prefixo-invisivel.log)

### Reprodução de R7

`SDD_TEST_JOBS=1 tests/run-all.sh --list` imprimiu `runner syntax (bash -n)` primeiro. A declaração
correspondente usa `run "runner syntax (bash -n)" bash -n "$ROOT/bin/sdd"` em
`tests/run-all.sh:299`. Ela ocupa a primeira posição sem fornecer um sensor compatível.
Qualquer captura elegível fica depois dela e recebe indicador 0. Apliquei `suite_ranges` ao
log real da suíte desta rodada. Foram 15 fatias reconhecidas e zero inícios elegíveis.
O mesmo log com o marcador serial simulado para isolar a segunda condição manteve
15 fatias e zero inícios. [Saída da comparação](/tmp/sdd-l9a-review-r4.qrjQhLfm/suite-ranges.log)

Repeti `clean-one` da QA com a mesma checagem de sintaxe antes de B, sobre um `bin/sdd`
mínimo. Na fixture, a função `run` imprime o cabeçalho e aceita tanto a chamada com
`bash -n` quanto a chamada de sensor por caminho. O worker emitiu o recibo genuíno, e ambos
os leitores testaram o mesmo log verde da mesma fixture. Comparei a versão registrada em
`b49dbaee5076cbff4e726ced985841106c64ddfa` com a atual.

| Suíte serial | Leitor de `b49dbaee` com recibo | Leitor atual com recibo |
|---|---|---|
| Sintaxe antes do sensor B | `1`, rc 0, `suite`, testemunha vazia | `1`, rc 0, `executed`, testemunha `b` |
| Controle com B primeiro | `1`, rc 0, `suite`, testemunha vazia | `1`, rc 0, `suite`, testemunha vazia |

O replay atual sem recibo devolveu `1`, rc 0, `executed` e testemunha `b` nos dois
casos. O efeito foi isolado da contaminação de estado de R6. A fixture mede o filtro,
e a lista da suíte real demonstra que o filtro descarta todos os sensores do produtor
configurado. A meta de campo para QA e REVIEW depende de recuperar um caminho positivo seguro.
[Primeiro passo da suíte](/tmp/sdd-l9a-review-r4.qrjQhLfm/suite-list.log) · [Script](/tmp/sdd-l9a-review-r4.qrjQhLfm/replay-primeiro-passo.sh) · [Comparação dos leitores](/tmp/sdd-l9a-review-r4.qrjQhLfm/replay-primeiro-passo.log)

### Riscos vinculados

| Vínculo | Propriedade conferida |
|---|---|
| I1 | A asserção do aviso compara REVIEW e DOCS. O censo tem controles positivos e o teste do ato verifica que a disposição dos bots precede o CI, inclusive quando um arquivo fora da missão exige reinício. |
| I2 | O Check mantém o aceite das duas posições da linha de fix e a recusa de alterações do plano. A sonda do prazo verifica o argumento, a chave ignorada no ambiente, as recusas e o limite entregue ao adaptador. |
| I3 | Os controles mantêm a proveniência, o fallback, a decisão `suite` e a recusa do reúso seletivo dessa evidência. R5 e F3 agora cobrem o preparo anterior detectável em pelo menos um dos registros. O risco de `01-plano.md:683` ainda se realiza se o preparo faltar em ambos. R6 exige essa asserção. R7 exige uma prova positiva com o produtor configurado. |
| I4 | O Git temporário mede os cabeçalhos Bash e Python. O gerador exige o piso de documentos aceitos, zero escapes e um escape no controle sabotado. |
| I5 | A sonda preserva o veredito para as seis classes de registro e reabre QA para subpasta de docs, agentes, código e CHANGELOG. |

### Cobertura e referências

- `tests/check-checkpoint.sh` é o único arquivo executável alterado no delta. Ele tem autotestes para a regra serial, o fallback compartilhado e as duas cardinalidades. O Check de I3 prova o reúso em fixture. O de R7 deve provar também a integração com o produtor do kit.
- `bash -n tests/check-checkpoint.sh` e `shellcheck -S warning tests/check-checkpoint.sh` passaram. A varredura de referências encontrou consumidores do indicador serial e das três chamadas da fixture de ordem. O censo dos nomes removidos do mecanismo antigo devolveu zero ocorrências em `bin/sdd` e `agents/sdd-reviewer.md`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R6 | 1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay rejects preparation outside recorded steps$' <<< "$o"` → `1` |
| R7 | 2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: the gate suite answers eligible Checks after its syntax preflight$' <<< "$o"` → `1` |

## O que virou incremento

~~~markdown
| R6 | Recusar a projeção quando a suíte prepara o estado fora dos passos registrados, conforme o achado 1 da r4 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay rejects preparation outside recorded steps$' <<< "$o"` → `1` | pending | — |
| R7 | Preservar o reúso de Checks elegíveis com o produtor real do gate e sua checagem de sintaxe, conforme o achado 2 da r4 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: the gate suite answers eligible Checks after its syntax preflight$' <<< "$o"` → `1` | pending | — |
~~~

- R5 foi fechado em `36ce44fe` para passos anteriores visíveis em pelo menos um dos registros. F3 foi fechado em `523baa6e` para uma captura com preparo registrado. Ambos os Checks imprimiram `1`. O bloco de QA repetiu os oito percursos. `prep-two` e `prep-one` mantiveram `executed` e rc agregado 1 nos dois modos. Os controles mantiveram `suite` e testemunha vazia com recibo. [Reteste independente](/tmp/sdd-l9a-review-r4.qrjQhLfm/reteste-qa.log)
- R6 preserva o achado da r3 na parte ainda reproduzível. O preparo fica ausente do conjunto de declarações reconhecidas e dos cabeçalhos. R7 é uma regressão distinta, introduzida para uma captura em `523baa6e`, na elegibilidade com o produtor real. Esse segundo achado baixou Performance de A para B e Overall de B para C.
- `cb83ef4d` abriu R5. `b49dbaee` registrou o fechamento do conserto. `d92bc24a` encaminhou F3. `523baa6e` alterou o leitor, suas sondas e o contrato documentado. `a3fc6fcd` fechou F3 nos registros, e `ded23a60` publicou o reteste de QA. De `a3fc6fcd` até o HEAD analisado mudaram apenas registros da missão.

## O que foi refutado

- O verificador de prosa pediu a evidência da varredura histórica de segredos da r3. O resultado bruto contém `findings: []`, `errors: []`, os dois scanners, nove arquivos e 475 linhas, os mesmos números do relatório. [Registro original](../../../.sdd/logs/20261224-l9a-menos-voltas-e-menos-espera/REVIEW-20261225-052053-d0d1afd9.stream.jsonl#L30)
- Os marcadores em `40-review-r3.md:40–52` são dados do sensor. A comparação com as 11 linhas do log anterior deu rc 0. [Saída original dos Checks](/tmp/sdd-l9a-review-r3.2HCXta/checks.log)
- A hipótese de que o delta desabilita todo reúso em qualquer produtor foi refutada pelos controles `clean-one` e `clean-two`. Ambos devolveram decisão `suite` e testemunha vazia. R7 delimita a perda ao produtor configurado no kit.

## Achados fora de escopo

Nenhum achado confirmado fora do delta.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- R6. Em TDD, compare o veredito e a testemunha com e sem log para uma e duas capturas após preparo sem registro. Preserve os controles compatíveis.
- R7. Prove o caminho de reúso com o produtor real do gate, preservando o fallback de R6 e as recusas de I3, R5 e F3. Use a saída projetada, a decisão e a ausência de nova execução como asserções.

**Consider Fixing (MEDIUM/LOW)**

Nenhum.

## Deferred (form)

- `docs/adr/0038-the-gate-suite-answers-review-and-checks.md:59` e `docs/pipeline.md:521` usam “literal” para descrever as contagens. A exigência de padrão ancorado em `^` consta no sensor e no exemplo do template. A omissão é de forma e preserva Documentation.
- `40-review-r3.md:56` pode apontar mais diretamente para o resultado bruto da varredura. A prova existe no registro original e confere com a linha.

### Boot da próxima fase

Leia os Checks de R6 e R7 e as duas reproduções desta rodada. Comece pelos controles negativos de R6, em que apenas o replay com recibo dá verde indevido. Em seguida, imponha a prova positiva de R7 pelo produtor do gate. Reteste R5 e F3 com os recibos genuínos.

_Cost footprint: skill codereview 2.30.6, análise executável e varredura de referências inline, dois verificadores gpt-6.1-terra, 157 unidades no escopo e cinco a 17 chamadas por verificador. Os registros da r3 voltaram ao fluxo de código._
