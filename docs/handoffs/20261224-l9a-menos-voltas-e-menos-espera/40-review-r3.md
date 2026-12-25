---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 3
status: done
sessao: 01a2ac49-e464-7fe1-b1a1-ce202367a1f2
data: 2026-12-25 05:37
gate: "SDD_TEST_JOBS=6 tests/run-all.sh (TEST_CMD) executado em 1895ba94926cb81d658006280bf014aab796a9ee com árvore limpa, rc 0, suite green, 23 passos e 1081 âncoras em 461.35 s. 11 Checks executados, rc 0, em 463.63 s. Code Quality (Zen), Error Handling e Test Coverage em B. R3 e R4 retestados. R5 cobre o falso verde que persiste quando um passo anterior altera o estado lido por capturas adjacentes."
reviewed_head: 1895ba94926cb81d658006280bf014aab796a9ee
---

# Review — rodada r3 — Menos voltas e menos espera

## TL;DR

O delta confirmou R3 e R4. A suíte e os 11 Checks passaram.
Um passo anterior da suíte pode preparar o estado lido pelas capturas adjacentes e fazer o Check aceitar um resultado que falha ao vivo. O caso virou R5.
A nota geral ficou em B. O gate exige A em Code Quality (Zen), Error Handling e Test Coverage.

## Nota da rodada

- `/codereview:codereview base=7bf28377c175efe5c8476a6d58bbc469c27836f1` aplicado no Codex sobre `1895ba94926cb81d658006280bf014aab796a9ee`, com árvore limpa. Seis commits no intervalo. O recorte analisado teve nove arquivos e 475 linhas acrescentadas. O verificador leu 44 unidades de prosa. O relatório r2 passou pelo fluxo por arquivo porque seus registros são consumidos pelo sensor.
- `SDD_TEST_JOBS=6 /home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` em `1895ba94926cb81d658006280bf014aab796a9ee`, rc 0, 11 Checks em 463.63 s. Todas as linhas abaixo foram executadas porque o checkpoint declara zero opt-ins e o boot veio sem log de suíte. Saída em `/tmp/sdd-l9a-review-r3.2HCXta/checks.log`.
- `SDD_TEST_JOBS=6 tests/run-all.sh` em `1895ba94926cb81d658006280bf014aab796a9ee`, executado conforme `TEST_CMD` sem bloco de reúso no boot, rc 0, `suite green`, 23 passos, 1081 âncoras e 461.35 s. Saída em `/tmp/sdd-l9a-review-r3.2HCXta/suite.log`.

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I3","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F1","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R1","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R2","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F2","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R3","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"R4","head":"1895ba94926cb81d658006280bf014aab796a9ee","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

**PASS.** Regex e Gitleaks examinaram nove arquivos e 475 linhas acrescentadas, com zero ocorrências e zero erros. A varredura registrada exclui o arquivo de notas contínuas.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | O leitor aceita a projeção de capturas adjacentes mesmo quando um passo omitido preparou a entrada. R5 reproduz a diferença. |
| Type Safety | A | As faixas e o indicador serial são emitidos em campos numéricos pelo awk, e o leitor mantém a gramática restrita de capturas e contagens. |
| Error Handling | B | Em R5, o replay registra suite e rc agregado 0 para o mesmo Check cujo rc agregado é 1 ao vivo. |
| Security | A | A varredura de segredos passou, e os controles de proveniência, HEAD e árvore limpa continuam exigidos. |
| Performance | A | R4 preserva uma execução ao vivo partilhada com dois slots e mantém o reúso da terceira projeção. |
| Test Coverage | B | Os controles de R3 e R4 passaram. Falta medir a influência de um passo anterior às capturas adjacentes no risco associado a I3. |
| Documentation | A | O manual e a ADR descrevem a condição serial e o agendamento observados. As omissões de forma ficam registradas abaixo. |
| **Overall** | **B** | A suíte e os Checks passaram. R5 ainda precisa provar equivalência entre a projeção e o Check ao vivo. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A prova de ordem serial e adjacência permite uma projeção cujo estado inicial veio de um passo anterior fora da célula. O log dá verde a um Check vermelho ao vivo. | `tests/check-checkpoint.sh:2399`, `tests/check-checkpoint.sh:2414` |

### Reprodução

Em um Git temporário, `proof.txt` começa com `stale` e está versionado. A suíte serial executa `prepare`, A e B nessa ordem. O primeiro passo grava `ready`. A imprime `  ok    first`. B imprime `  ok    second` quando lê `ready` e `  ok    other` quando lê `stale`. A suíte restaura o arquivo antes de terminar. O worker gera o recibo com o HEAD limpo e o produtor `tests/run-all.sh` a partir de `TEST_CMD='bash tests/run-all.sh'`.

```bash
a=$(bash tests/check-a.sh 2>&1); b=$(bash tests/check-b.sh 2>&1); x=$(grep -c '^  ok    first$' <<< "$a"); y=$(grep -c '^  ok    second$' <<< "$b"); echo "$x $y"
```

A célula espera `1 1`. O leitor executa `SDD_TEST_JOBS=1 bash "$kit/tests/check-checkpoint.sh" --green "$table" --review "$mission"`, com e sem `--suite-log "$log"`. A árvore inicial está limpa nos dois casos.

| Caso | Testemunha da suíte | Sem log | Com log |
|---|---|---|---|
| Passo anterior muda a prova | `prepare a b` | `1 0`, rc agregado 1, `executed`, testemunha `a b` | `1 1`, rc agregado 0, `suite`, testemunha vazia |
| Controle sem preparo, prova inicia em `ready` | `a b` | `1 1`, rc agregado 0, `executed`, testemunha `a b` | `1 1`, rc agregado 0, `suite`, testemunha vazia |

A testemunha é zerada após a suíte. O rc da célula é 0 nos quatro casos, por causa do `echo` final. O leitor de `7bf28377` deu os mesmos resultados na mesma fixture. R3 fechou os casos de inversão, ordem impressa e passo entre capturas. A condição acrescentada no delta deixa passar este efeito anterior ao primeiro sensor, mesmo com as duas capturas na ordem efetiva. O risco de falso verde de I3 permanece.

Rode na raiz do repositório.

```bash
repro=$(mktemp -d /tmp/sdd-l9a-r5-repro.XXXXXX)
bash /tmp/sdd-l9a-review-r3.2HCXta/replay-prefix.sh "$PWD" "$repro"
```

As duas medições ficaram em `/tmp/sdd-l9a-review-r3.2HCXta/prefix.log` e `/tmp/sdd-l9a-review-r3.2HCXta/prefix-standalone.log`.

### Riscos vinculados

| Vínculo | Propriedade conferida no sensor |
|---|---|
| I1 | A sonda compara aviso na REVIEW e ausência na DOCS. O censo dos nomes removidos tem controles positivos. O texto do ato exige resolver bots e disposição antes do CI, com reinício se um caminho externo à missão mudar. |
| I2 | A sonda aceita as duas posições do incremento de fix, recusa linha em branco sem fix e alteração do Check. A sonda do prazo verifica argumento, ambiente ignorado e valores recusados. O sensor do adaptador mede o limite entregue ao timeout. |
| I3 | O teste do recibo exige ausência de recibo novo em suíte vermelha e árvore suja. O teste do leitor exige fallback nos controles de compatibilidade e rejeita reúso seletivo de evidência `suite`. O risco em `01-plano.md:683` ainda carece da asserção de que um passo anterior, ausente da célula, pode contaminar o resultado das capturas. R5 cobre a lacuna. |
| I4 | A sonda usa Git temporário e exige cabeçalhos Bash e Python. O gerador exige piso de documentos aceitos, zero escapes e escape no controle sabotado. |
| I5 | A sonda preserva o veredito com as seis classes de registros do plano e reabre QA para subpasta de docs, agentes, código e CHANGELOG. |

### Cobertura e referências

- `7ee0ecd5` contém a r2. `84d868d2` e `8a1a9228` registram o encerramento de R3 e R4. `1895ba94` revalida a QA após R4. Os commits executáveis são `15f4f006` e `60398543`.
- `tests/check-health.sh:2070` compara a suíte serial e a paralela, exige o marcador na primeira linha da serial e compara o restante byte a byte. Os dois novos testes do leitor têm chamadas no autoteste e participam do censo. A varredura de referências confirmou os consumidores de `SUITE_OUT` e `SUITE_RC` e a retirada de `SUITE_CMD`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R5 | 1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay rejects state prepared before captured sensors$' <<< "$o"` → `1` |

A asserção nova deve confrontar o recibo genuíno da suíte serial com a execução ao vivo. No caso com preparo, os dois caminhos devem devolver `1 0`, rc agregado 1, `executed` e testemunha `a b`. O controle sem preparo deve preservar `1 1`, rc agregado 0 e `suite` com testemunha vazia ao receber o log. A contagem da asserção no HEAD avaliado é `0`.

~~~text
| R5 | Recusar a projeção de capturas que dependem de estado preparado por passo anterior omitido, conforme o achado 1 da r3 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite replay rejects state prepared before captured sensors$' <<< "$o"` → `1` | pending | — |
~~~

## O que virou incremento

- **R5** recebe o achado 1. O caso usa a mesma ordem para A e B na suíte e na célula. Quem produz a diferença é o passo anterior às duas capturas.
- **R3**, fechado em `15f4f006`, deu `1` no Check. Replays com ordem invertida, saída impressa posteriormente e passo intermediário deram `1 0`, rc agregado 1 e `executed` com ou sem recibo, com testemunha `a b`. No controle compatível, o log deu `1 1`, rc agregado 0, `suite` e testemunha vazia. Evidências em `qa-retest.log` e `buffered.log`, no diretório de medição.
- **R4**, fechado em `60398543`, deu `1` no Check. As duas células divergentes deram `0`, rc agregado 1 e `executed`, com uma chamada a A com ou sem log e dois slots. A terceira ganhou decisão `suite` com o log. O controle com um slot explícito chamou A duas vezes. Evidência em `qa-retest.log`, no diretório de medição.

## O que foi refutado

- A verificação de prosa pediu as saídas individuais citadas pelo handoff EXEC. Os replays desta rodada em `qa-retest.log` e `buffered.log` confirmam vereditos, decisões e testemunhas. Os logs de EXEC `/tmp/sdd-r4.GvZP81/review-red.log` e `/tmp/sdd-r4.GvZP81/review-green.log` registram as duas chamadas antes do conserto e uma depois.
- Os rc da configuração e do recibo citados pela QA estão em `/tmp/sdd-qa-l9a.Orzk9Q/plano-config.log`. O arquivo registra os três aceites da forma do recibo, a recusa do Check alterado e os dois diagnósticos da configuração.
- O registro de zero achados, specs de navegador e decisões novas descreve as jornadas de terminal registradas pela QA. O handoff registra `E2E_CMD` vazio, mantém apenas F1 e F2 e registra as decisões delegadas como pendências anteriores. O checkpoint no SHA da QA tem onze linhas em `done` e nenhuma pendência nova de QA.

## Achados fora de escopo

Nenhum achado confirmado fora do delta.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- Executar R5 em TDD. Reproduzir o passo anterior que altera a prova e manter o controle serial compatível.

**Consider Fixing (MEDIUM/LOW)**

Nenhum.

## Deferred (form)

- `docs/adr/0038-the-gate-suite-answers-review-and-checks.md:59` e `docs/pipeline.md:521` descrevem contagens literais. A condição de ancoragem em `^` está no sensor e no template. Um padrão fora dessa forma cai no replay ao vivo, e a omissão preserva a nota de Documentation.

### Boot da próxima fase

Leia R5 no checkpoint e a reprodução desta rodada. Comece pelo cenário `prep`, confira os dois rc agregados e mantenha o caso `control` verde e respondido pelo log. Reteste os Checks de R3 e R4.

_Cost footprint: skill codereview 2.30.6 na instalação indicada, dois agentes por arquivo e um verificador gpt-6.1-terra, 44 unidades verificadas, cinco arquivos lidos integralmente pelos agentes, de três a oito chamadas por agente e varredura de referências na sessão principal._
