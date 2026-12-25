---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 2
status: done
sessao: 01a2ac07-cb10-7071-b8bb-0d85440778a6
data: 2026-12-25 04:19
gate: "TEST_CMD=tests/run-all.sh executado em 7bf28377c175efe5c8476a6d58bbc469c27836f1 com árvore limpa, rc 0, suite green, 23 passos e 1081 âncoras em 449.03 s. Replay com registro, rc 0, nove Checks verdes em 550.92 s. Code Quality (Zen) B. R3 cobre o falso verde na ordem entre sensores e R4 cobre a duplicação de execuções após divergência da projeção."
reviewed_head: 7bf28377c175efe5c8476a6d58bbc469c27836f1
---

# Review — rodada r2 — Menos voltas e menos espera

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

O delta confirmou as reproduções de R1 e R2 e os retestes de F1 e F2. A suíte e os nove Checks passaram.
A ordem real dos sensores ainda pode mudar o veredito de uma célula respondida pelo log. O achado virou R3.
A rejeição de duas projeções do mesmo sensor duplica a execução ao vivo. O achado virou R4.
A nota de `Code Quality (Zen)` ficou em B.

## Nota da rodada

- `/codereview:codereview base=c497ba28c9b412babfefe87d95763cd5fb682533` aplicado via Codex sobre `7bf28377c175efe5c8476a6d58bbc469c27836f1`, com árvore limpa. O delta lido contém nove commits, 11 arquivos e 671 linhas acrescentadas.
- Dois verificadores leram 147 unidades. A nota de Documentation cobre oito arquivos com 63 unidades verificadas e o relatório r1, que voltou ao fluxo normal por conter marcadores e registros interpretados pelo sensor.
- `SDD_TEST_JOBS=6 bash /home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `7bf28377c175efe5c8476a6d58bbc469c27836f1`, rc 0, nove Checks em 550.92 s. Todos registraram `executed`. O checkpoint declara zero opt-ins e o boot não forneceu log para o replay. Saída em `/tmp/sdd-l9a-review-r2.7zoRjZ/checks.log`.
- `SDD_TEST_JOBS=6 tests/run-all.sh` em `7bf28377c175efe5c8476a6d58bbc469c27836f1`, executado de forma independente conforme `TEST_CMD`, rc 0, `suite green`, 23 passos e 1.081 âncoras em 449.03 s. O boot veio sem bloco de reúso da suíte. Saída em `/tmp/sdd-l9a-review-r2.7zoRjZ/suite.log`.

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I3","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F1","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R1","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R2","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F2","head":"7bf28377c175efe5c8476a6d58bbc469c27836f1","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

**PASS.** Regex e Gitleaks examinaram 11 arquivos e 671 linhas acrescentadas, com zero ocorrências e zero erros. O recorte excluiu o conteúdo das notas contínuas.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A projeção usa trechos completos mesmo quando os sensores mediram estados em ordem diferente da célula. R3 reproduz a diferença no veredito. |
| Type Safety | A | O recibo exige a forma exata com SHA e produtor e a gramática restringe as capturas e contagens aceitas. |
| Error Handling | B | R3 mostra a decisão suite para uma célula que devolve valor divergente ao vivo. |
| Security | A | A varredura de segredos passou e os padrões aceitos na cauda não avaliam substituições de comando. |
| Performance | B | R4 reproduz duas execuções do mesmo sensor depois da divergência da projeção, ante uma no replay ao vivo e uma no leitor anterior. |
| Test Coverage | B | Os controles de R1, R2 e F2 passaram. R3 e R4 expõem lacunas verificadas na ordem efetiva e no agrupamento do fallback. |
| Documentation | A | As unidades verificadas registram a marca do produtor, o fallback e a execução ao vivo para leituras de arquivo. As ocorrências de forma preservam a nota. |
| **Overall** | **B** | O falso verde de R3 e a execução extra de R4 exigem os dois Checks novos. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A projeção combina trechos de A e B mesmo quando B mediu o estado anterior ao efeito de A. A célula fica verde pelo log e vermelha ao vivo. | `tests/check-checkpoint.sh:2388`, `tests/check-checkpoint.sh:2622` |
| 2 | MEDIUM | As células projetáveis saem do lote compartilhado antes de o resultado ser conferido. Quando as projeções divergem, cada fallback chama o mesmo sensor. | `tests/check-checkpoint.sh:2426`, `tests/check-checkpoint.sh:2630` |

### Reprodução

Os logs saíram de `bash "$kit/bin/sdd-worker" review-suite "$dir" "$(git rev-parse HEAD)"` com `TEST_CMD='bash tests/run-all.sh'`. Os recibos registraram o HEAD de cada fixture e o produtor. Cada medição chamou `bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"` com e sem `--suite-log "$log"`, a partir de uma árvore limpa e com nova testemunha.

**Achado 1.** A grava `stale` em `proof.txt` e imprime `  ok    first`. B imprime `  ok    second` se lê `ready` e `  ok    other` se lê `stale`. A suíte restaura `proof.txt` após os passos. A célula espera `1 1`, conta só as duas saídas e roda com `SDD_TEST_JOBS=1`.

~~~bash
o=$(bash tests/check-a.sh 2>&1); p=$(bash tests/check-b.sh 2>&1); x=$(grep -c '^  ok    first$' <<< "$o"); y=$(grep -c '^  ok    second$' <<< "$p"); echo "$x $y"
~~~

| Caso | Ordem medida no produtor | Sem log | Com log |
|---|---|---|---|
| Célula A, B e suíte B, A | `b a` | `1 0`, rc agregado 1, `executed`, testemunha `a b`. | `1 1`, rc 0, `suite`, testemunha vazia. |
| Célula e cabeçalhos A, B, com os resultados impressos ao fim | `b a` | `1 0`, rc agregado 1, `executed`, testemunha `a b`. | `1 1`, rc 0, `suite`, testemunha vazia. |
| Controle serial com célula e suíte B, A | `b a` | `1 1`, rc 0, `executed`, testemunha `b a`. | `1 1`, rc 0, `suite`, testemunha vazia. |

No segundo caso, a fixture só deixa A executar depois do término de B e imprime os cabeçalhos em ordem A, B. A comparação confirma que a ordem visível dos cabeçalhos é insuficiente. Com o leitor de `c9ffc12c`, anterior a R2, o primeiro caso já dava os mesmos vereditos. O risco que resta é a dependência entre os sensores da célula. As fixtures e saídas estão em `/tmp/sdd-l9a-review-r2.7zoRjZ/replay-order.sh`, `/tmp/sdd-l9a-review-r2.7zoRjZ/replay-order-buffered.sh` e nos logs `order-*.log` e `buffered-order-*.log` do mesmo diretório.

**Achado 2.** I1 e I2 capturam A. Cada célula espera `1`. I1 conta `^  ok    absent$` e I2 conta `^  ok    other$`. A só imprime `  ok    first`. As medições usaram `SDD_TEST_JOBS=2` com slots próprios. O leitor de `c9ffc12c` recebeu também um recibo genuíno e compartilhou o sensor.

| Leitor e entrada | Resultados das células | rc agregado | Testemunha |
|---|---|---|---|
| HEAD revisado, sem log | `0` e `0`, ambos `executed` | 1 | `a` |
| HEAD revisado, com log | `0` e `0`, ambos `executed` | 1 | `a a` |
| `c9ffc12c`, com log | `0` e `0`, ambos `executed` | 1 | `a` |

A sonda está em `/tmp/sdd-l9a-review-r2.7zoRjZ/replay-fallback-pure.sh`. As duas decisões conservam o vermelho. A duplicação ocorre no caminho que a mudança deveria poupar.

### Riscos vinculados

| Vínculo | Propriedade conferida |
|---|---|
| I1 | O Check exige aviso em REVIEW, DOCS sem aviso, ausência da prova antiga com controles positivos e disposição dos bots antes do CI. |
| I2 | O Check exige aceite da linha em branco com conserto, recusa de mudança do Check e de linha em branco sem conserto. O sensor mede argumento, limites e prazo efetivo do adaptador. |
| I3 | O Check do recibo exige ausência em suíte vermelha e árvore suja. O sensor mantém os quatro caminhos do reúso e a decisão suite sem reaproveitamento posterior. Para o risco de falso verde em `01-plano.md:683`, falta a asserção de equivalência da ordem efetiva entre sensores quando um afeta o resultado do outro. A sonda de reúso integral da mudança usa sensores independentes. R3 mede a lacuna. |
| I4 | As sondas medem os cabeçalhos Bash e Python em fixture separada e exigem zero escapes, piso e controle sabotado para o gerador. |
| I5 | O Check exige que os seis registros preservem a QA e que subpastas de docs, agentes, código e CHANGELOG a reabram. |

### Cobertura e referências

- O escritor de recibo em `bin/sdd` tem cobertura pelo produtor real em `tests/check-checkpoint.sh`. Os autotestes do leitor cobrem proveniência, projeção integral e parcial, ordem das células, efeitos de fallback e leitura de prova. Os dois arquivos executáveis da mudança têm testes associados.
- O censo dos nomes removidos em `bin/`, `agents/`, `templates/`, `commands/` e `docs/pipeline.md` teve zero ocorrências. Os novos símbolos da projeção têm chamadores no delta.
- Dos sete commits sem linha R concluída, `2da5e14a` contém a r1, `e2953379` e `d40a56d2` registram os dois consertos, `c350ab9a` abre F2, `7d058128` muda a projeção para F2, `4c1f42db` conclui F2 e `7bf28377` registra seu reteste. A correção F2 e os registros da QA entram no escopo desta rodada.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R3 | 1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay preserves sensor order with dependent captures$' <<< "$o"` → `1` |
| R4 | 2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite projection mismatches share a live sensor run$' <<< "$o"` → `1` |

- R3 exige, nos dois casos dependentes de ordem, `1 0`, rc agregado 1, `executed` e testemunha `a b` com e sem log. Preserva o controle integral com ordem efetiva compatível.
- R4 exige `0` para cada célula, rc agregado 1 e `executed` para ambas, com uma execução de A apesar das duas projeções divergentes.

~~~text
| R3 | Preservar a ordem efetiva entre os sensores respondidos pela suíte, conforme o achado 1 da r2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay preserves sensor order with dependent captures$' <<< "$o"` → `1` | pending | — |
| R4 | Compartilhar a execução do sensor no fallback de projeções divergentes, conforme o achado 2 da r2 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite projection mismatches share a live sensor run$' <<< "$o"` → `1` | pending | — |
~~~

## O que virou incremento

- **R3** recebe a divergência do achado 1 entre a ordem real dos sensores e a medição do Check.
- **R4** recebe a duplicação do achado 2 quando duas projeções voltam ao caminho ao vivo.
- **R1**, achado 1 da r1, fechado em `c9ffc12c`. Seu Check deu `1`. O teste usa o worker para gerar logs com produtor compatível e diferente. Na QA de `d40a56d2`, o produtor incompatível deu `0`, rc 1, `executed` e testemunha `a`.
- **R2**, reproduções do achado 2 da r1, fechado em `7ec3d723`. Seu Check deu `1 1`. Passaram os controles anteriores de ordem da célula no checkpoint, efeito único da cauda no fallback e cobertura parcial indireta. R3 trata a dependência entre sensores da mesma célula. R4 mede uma regressão nova no compartilhamento do fallback.
- **F2**, fechado em `7d058128`, e **F1**, fechado em `5f0bd15b`, passaram nos respectivos Checks e nos percursos de QA reproduzidos. A próxima rodada tem provas distintas a reavaliar, embora a nota de Code Quality (Zen) permaneça B.

## O que foi refutado

- F1 manteve `1 1`, rc agregado 0, `executed` e testemunha `a b` com e sem o log parcial. F2 manteve `1 0`, rc agregado 1, `executed`, testemunha `a` e prova `stale` nos dois caminhos. Saídas em `/tmp/sdd-l9a-review-r2.7zoRjZ/qa-F1.log` e `/tmp/sdd-l9a-review-r2.7zoRjZ/qa-F2.log`.
- Os tempos registrados em r1 têm saídas locais. `/tmp/sdd-l9a-review.DMfqZ5/check.seconds` registra `453.49` s em `c497ba28c9b412babfefe87d95763cd5fb682533`. `/tmp/sdd-l9a-qa.sTRf5O/checkpoint.err` registra `8:42.19` para o percurso com log. A diferença de `68.70` s confere. R1 registra que as duas corridas usaram HEADs e condições diferentes.
- A varredura de segredos de r1 foi repetida no intervalo legado para verificar seu registro. O JSON voltou com 44 arquivos, 2.755 linhas acrescentadas, zero ocorrências e zero erros.
- Os marcadores e as seis evidências de r1 sinalizados pelo verificador são dados consumidos pelo sensor. A leitura no fluxo normal confirmou o HEAD, a rodada e a decisão de execução em todos os seis registros.

## Achados fora de escopo

Nenhum defeito fora do delta exigiu registro no backlog.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- Executar R3 em TDD. Reproduzir o vermelho ao vivo e o falso verde com o recibo genuíno, inclusive quando o log apresenta os cabeçalhos na ordem da célula.

**Consider Fixing (MEDIUM/LOW)**

- Executar R4 em TDD, contando as chamadas reais do sensor após a divergência das duas projeções.

## Deferred (form)

- `docs/adr/0038-the-gate-suite-answers-review-and-checks.md:59` e `docs/pipeline.md:521` descrevem contagens literais e omitem que o padrão aceito começa com `^`. A omissão afeta a expectativa de reúso, e a execução ao vivo preserva o resultado. O template dá a forma ancorada. As notas são preservadas.
- `TODO.md:286` traz uma referência secundária de linha para `cmd_close` fora da unidade modificada, apontada na verificação de prosa. Fica como ocorrência de forma.

### Boot da próxima fase

Leia os Checks de R3 e R4 no checkpoint e as reproduções acima. Comece pelo caso serial de R3 e use a saída juntada ao fim para conferir a ordem real. Use duas projeções divergentes para o teste de partilha de R4. A próxima revisão retesta os dois incrementos desde o `reviewed_head` desta rodada.

_Cost footprint: skill codereview 2.30.6 na instalação indicada, código e varredura de referências inline, dois verificadores gpt-6.1-terra e 147 unidades despachadas. O relatório r1 voltou ao fluxo normal._
