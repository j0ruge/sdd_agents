---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: REVIEW
rodada: 1
status: done
sessao: 01a2ab91-2583-7352-92f6-132e585e5a71
data: 2026-12-25 02:15
gate: "`tests/run-all.sh` executado em `c497ba28c9b412babfefe87d95763cd5fb682533` com árvore limpa, rc 0, `suite green`, 23 passos, 7 min 50,89 s. Os seis Checks passaram sem log. Dois falsos verdes confirmados em fixtures de I3 deixam R1 e R2 pendentes."
reviewed_head: c497ba28c9b412babfefe87d95763cd5fb682533
---

# Review — rodada r1 — Menos voltas e menos espera

> Escrito ao fim de cada rodada de revisão, em `docs/handoffs/<missão>/40-review-r<N>.md`.
> O runner lê **a mais recente**. Uma rodada que não fechou também escreve o arquivo, com a nota
> real: nota inflada para passar no gate desliga o único sensor de qualidade da missão.

## TL;DR

A rodada integral confirmou duas causas de falso verde no reúso de Checks, com logs reais e recibos do mesmo HEAD. O leitor atribuiu a saída de B a A e avaliou comandos da célula antes da execução devida, chegando a repetir seus efeitos. Os consertos vão para `R1` e `R2`. O F1 passou no caso literal retestado pela QA.

## Nota da rodada

- Base da missão `270631322a19d16464794ccffba8dc3ee45350b9` (`origin/main`), conforme `DEFAULT_BRANCH` e a ancestralidade dos 15 commits. HEAD revisado `c497ba28c9b412babfefe87d95763cd5fb682533`. A árvore estava limpa antes das medições.
- Sem log, `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md` no HEAD revisado → rc 0, seis Checks verdes em **7 min 33,49 s**. A primeira passagem da QA com log foi de **8 min 42,19 s**, com I1, I2, I4 e I5 respondidos pelo log e I3 executado. O relógio da passagem atual marcou 1 min 08,70 s a menos. A passagem atual inclui F1 e usa outro HEAD. A diferença é observacional e houve concorrência do replay com registro durante parte da medição. A medida de campo continua para a primeira missão após o merge.
- Replay com registro em `c497ba28c9b412babfefe87d95763cd5fb682533`, `SDD_TEST_JOBS=6 bash /home/joruge/.wt/sdd-runtime-l9a/tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --review 20261224-l9a-menos-voltas-e-menos-espera` → rc 0, seis Checks executados em 7 min 53,05 s. O checkpoint declara zero opt-ins, e o boot desta rodada veio sem referência a um log de suíte utilizável.
- `TEST_CMD=tests/run-all.sh` foi executado de forma independente → rc 0, `suite green`, 23 passos em 7 min 50,89 s.

| Check | Esperado e observado | Decisão no replay | Motivo |
|---|---|---|---|
| I1 | `1 1 1 1 1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |
| I2 | `1 1 1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |
| I3 | `1 1 1 1 1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |
| I4 | `1 1 1 1 1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |
| I5 | `1 1 1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |
| F1 | `1`, rc da célula 0 | `executed` | Célula sem declaração de insumos verificada e sem log da suíte. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I1","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I2","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I3","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I4","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1 1","got":"1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"I5","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261224-l9a-menos-voltas-e-menos-espera","id":"F1","head":"c497ba28c9b412babfefe87d95763cd5fb682533","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | O leitor associa cabeçalhos a uma suíte presumida e admite células sem validar a projeção inteira. |
| Type Safety | A | A configuração e o argumento do teto rejeitam valores fora da faixa antes de formar a chamada ao adaptador. |
| Error Handling | B | Os controles do produtor, da ordem e do fallback passaram com log onde o replay sem log reprovou. |
| Security | A | A varredura de segredos não registrou ocorrências. As regressões demonstradas afetam a integridade da medição do Check. |
| Performance | A | A evidência cobre o reúso integral de sensores compatíveis. A duplicação de efeitos no fallback entra em R2 e a medida de campo continua pendente. |
| Test Coverage | B | As sondas de I3 e F1 passam pelos controles existentes, mas faltam casos de produtor diferente, ordem de avaliação e caminho indireto. |
| Documentation | A | Configuração, ADR e instruções do worker acompanham as decisões. As duas ocorrências de forma no insumo arquivado preservam a nota. |
| **Overall** | **B** | Dois falsos verdes reproduzidos na verificação central de I3 exigem conserto e nova rodada. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O recibo vincula o log ao commit, mas o leitor atribui seus cabeçalhos ao `tests/run-all.sh` mesmo quando outro comando produziu a suíte. Um Check vermelho ficou verde com a saída de outro sensor. | `bin/sdd:1086`, `tests/check-checkpoint.sh:2357` |
| 2 | HIGH | A passada de reúso executa o restante da célula antes de processar as linhas anteriores. O Check dependente de ordem ficou verde ao ler o estado cedo demais. O fallback também ficou verde após executar duas vezes o efeito da célula. Uma captura indireta também atravessou a detecção de cobertura parcial. | `tests/check-checkpoint.sh:2385`, `tests/check-checkpoint.sh:2392`, `tests/check-checkpoint.sh:2564` |

### Reprodução dos achados

As sondas rodaram a partir de repositórios descartáveis fora da árvore revisada. Cada log veio de `<kit-revisado>/bin/sdd-worker review-suite <pasta-da-missão> <HEAD>`, com árvore limpa, `suite green` e recibo que nomeava o HEAD da fixture. Cada comparação usou `SDD_TEST_JOBS=1 bash <kit-revisado>/tests/check-checkpoint.sh --green <checkpoint> --review <missão>` com o leitor da árvore revisada, primeiro sem log e depois com `--suite-log <log do worker>`. A testemunha externa ao checkout foi zerada a cada chamada.

| Controle reproduzível | Sem log | Com o log produzido pelo worker |
|---|---|---|
| **#1, produtor diferente.** `TEST_CMD='bash tests/ci.sh'`. O `run-all.sh` declara `run "first" "$ROOT/tests/check-a.sh"`. O `ci.sh` usa o mesmo cabeçalho para B, que imprime `  ok    first`. A imprime `  ok    other`. A célula conta `^  ok    first$` na captura mesclada de A, com esperado `1`. | `0`, rc agregado 1, `executed`, testemunha `a`. | `1`, rc 0, `suite`, testemunha vazia. O produtor executou somente B. |
| **#2, ordem.** O log de `tests/run-all.sh` cobre A. I1 grava `ready` em `$STATE` e imprime `ready`. I2 conta a asserção de A e emite `1` no segundo campo se `$STATE` ainda estiver vazio. Esperado de I2 `1 1`. | I2 deu `1 0`, rc agregado 1, `executed`, testemunha `a`. | I2 deu `1 1`, rc 0, `suite`, testemunha vazia. |
| **#2, fallback.** O log cobre A. A célula captura A, registra se `$STATE` tem conteúdo, anexa `fim` à testemunha e escreve `ready` no estado. Imprime a contagem da asserção de A e o estado lido, com esperado `1 1`. | `1 0`, rc agregado 1, `executed`, testemunha `a fim`. | `1 1`, rc 0, `executed`, testemunha `fim a fim`. |
| **#2, caminho indireto.** A célula captura A, define `script=check-b.sh`, captura B com `bash "tests/$script" 2>&1` e depois conta as duas saídas, com esperado `1 1`. O log cobre só A. | `1 1`, rc 0, `executed`, testemunha `a b`. | `1 1`, rc 0, `suite`, testemunha `b`. |

O primeiro achado exige vincular a saída ao produtor compatível antes de fatiar o log. Nos três controles do segundo achado, a admissão examina o prefixo e executa o restante do shell sem validar que a célula inteira é uma projeção do log. A célula inteira precisa ser elegível antes de executar comandos a partir do log, com ordem e efeitos compatíveis com o replay sem ele. O controle positivo deve preservar o reúso integral de dois sensores compatíveis e a testemunha vazia.

### Riscos vinculados

| Vínculo do plano | Propriedade e asserção avaliada |
|---|---|
| I1 | `tests/check-autonomy.sh:8029` compara REVIEW e DOCS e o censo seguinte exige contagem zero no runner e no chapéu com dois controles positivos. `tests/check-worker.sh:4562` verifica a posição da espera, dos commits só da missão e do reinício por mudança externa antes da chamada de CI. O sensor de ordenação lê as instruções do ato. |
| I2 | `tests/check-codex-runner.sh:791` verifica o recibo com a linha em branco do conserto, a recusa de alteração do Check e a recusa de uma linha em branco sem conserto. A asserção da linha 643 e o adaptador de teste verificam argumento, ambiente, limites e prazo efetivo. |
| I3 | `tests/check-autonomy.sh:8087` exige o recibo do HEAD e nenhum recibo novo nas fixtures vermelha e suja. `tests/check-checkpoint.sh:3352` cobre configurações de paralelismo, corte por cabeçalho e a decisão `suite` que não se propaga ao reúso seletivo. Para o risco “O log da suíte responde verde a um Check que rodaria vermelho”, faltam a prova de que o produtor mediu o sensor atribuído e a equivalência com a ordem da célula real. Achados #1 e #2. |
| I4 | `tests/check-autonomy.sh:7977` mede o conteúdo dos cabeçalhos Bash e Python em repositório temporário. `tests/check-docs-checklist.py` verifica zero escapes, piso do oráculo e escape em controle afrouxado. A suíte desta rodada mediu 2.500 documentos, 54 recusas a mais e 24 escapes no controle de 64. |
| I5 | `tests/check-gates.sh:2379` percorre os seis registros que preservam a QA e, depois, reabre QA para código, agentes, `CHANGELOG.md`, subpasta de `docs/` e conteúdo dentro de `README.md/`. |

### Detecção de segredos e cobertura

A varredura `scan_secrets.sh` leu 44 arquivos e 2.755 linhas adicionadas com regex e Gitleaks, com zero ocorrências e zero erros. As notas de execução ficaram fora do diff de conteúdo por instrução da fase. Da QA foi examinada a entrada F1 indicada no boot.

| Superfície alterada | Prova associada |
|---|---|
| Runner e aviso do worker | `check-autonomy.sh`, `check-dry-run.sh` e `check-worker.sh`, com instâncias de teste do boot, produtor e ordem do ato. |
| Adaptador Codex e recibo de aprovação | `check-codex-runner.sh` e `check-codex-adapter.py`. |
| Leitor de Checks, chapéus e templates | Selftest de `check-checkpoint.sh`, `check-hat.sh` e `check-templates.sh`. Os novos controles de I3 estão em R1 e R2. |
| Checklist da DOCS e revalidação da QA | `check-docs-checklist.py` e `check-gates.sh`. |

A varredura de referências no diff não confirmou código morto ou chamadas órfãs do mecanismo anterior. O censo da suíte confirma a ausência dos nomes antigos no runner e no chapéu. A varredura global ficou fora do escopo da skill nesta rodada.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | #1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite log provenance matches the compatible producer$' <<< "$o"` → `1` |
| R2 | #2 | `o=$(bash tests/check-checkpoint.sh 2>&1); a=$(grep -c '^  ok    rule: suite replay respects ordered Check inputs and single execution$' <<< "$o"); b=$(grep -c '^  ok    rule: suite replay rejects indirect partial coverage$' <<< "$o"); echo "$a $b"` → `1 1` |

## O que virou incremento

- **R1** exige o controle com outro `TEST_CMD` e cabeçalhos coincidentes, com decisão `executed`, saída `0`, rc agregado 1 e testemunha `a`. A prova inclui log genuíno do produtor compatível com reúso integral e preserva o controle do aviso para alvos com outro `TEST_CMD`.
- **R2** exige preservar o resultado da execução sem log no caso dependente de ordem, conservar uma só execução do efeito no fallback e recusar a cobertura parcial com caminho indireto. As duas asserções também preservam os controles já cobertos no F1.

Linhas acrescidas ao checkpoint

~~~text
| R1 | Vincular o log ao produtor que realmente executou os sensores compatíveis, conforme o achado #1 de r1 | `o=$(bash tests/check-checkpoint.sh 2>&1); grep -c '^  ok    rule: suite log provenance matches the compatible producer$' <<< "$o"` → `1` | pending | — |
| R2 | Preservar ordem, efeitos e cobertura integral ao projetar uma célula pelo log, conforme o achado #2 de r1 | `o=$(bash tests/check-checkpoint.sh 2>&1); a=$(grep -c '^  ok    rule: suite replay respects ordered Check inputs and single execution$' <<< "$o"); b=$(grep -c '^  ok    rule: suite replay rejects indirect partial coverage$' <<< "$o"); echo "$a $b"` → `1 1` | pending | — |
~~~

## O que foi refutado

- **Reúso parcial com o caminho literal do F1.** O bloco do reteste da QA, executado com o HEAD desta rodada, confirmou o recibo e retornou `1 1`, rc 0, `executed` e testemunha `a b`, tanto com log parcial quanto sem log. O controle integral com dois sensores contíguos e cobertos imprimiu `1 1`, rc 0, `suite` e testemunha vazia. O cenário com caminho indireto de R2 atravessa outra decisão no leitor.
- **Arquivos ignorados como regressão fora do contrato.** `clean_head` mede o estado visível ao Git e as decisões 4 e 7 da missão aceitam expressamente essa limitação e a diferença de ambiente. A ADR 0038 mantém a suíte nos gates. O achado #1 usa a saída de outro comando com árvore limpa e nenhum insumo ignorado alterado.
- **Metacaracteres em `TODO_FILE` no pathspec da QA.** `sdd status --no-gates` recusou `TODO_FILE='records/[abc].md'` na configuração da fixture, nomeou a chave e saiu com rc 1. A classe de caractere final limita a exclusão ao caminho do registro, e a fixture de `README.md/nested.sh` testa a abertura da QA para descendentes.

## Deferred (form)

- `insumo-gerador-l8a.py:37` e `:78` têm espaço no fim da linha, apontado por `git diff --check`. O arquivo é a cópia arquivada do insumo anterior. A diferença é de forma e preserva `Documentation` e `Overall`.

## Achados fora de escopo

Nenhum achado confirmado para registro no backlog.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

Executar R1 e R2 em TDD. A próxima rodada confere as provas dos dois consertos e reavalia o delta a partir de `reviewed_head`.

_A revisão usou a skill `codereview` 2.30.6 na instalação indicada, comparada à 2.30.7 no ref local do marketplace `13b6e72`. A mudança de regra para árvore suja não afeta o escopo desta rodada. Seis análises por arquivo ou grupo e uma varredura de referências com `gpt-6.1-terra`, sem verificadores de rodada anterior._
