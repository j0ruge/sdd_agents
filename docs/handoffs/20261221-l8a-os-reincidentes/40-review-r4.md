---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 4
status: done
sessao: 01a2a65b-4949-7a81-9a0c-2332a9683ca4
data: 2026-12-24 03:42
gate: Suíte `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh` executada em `c42861aa7f8cfa993aedebfc01f3e5e8149fc140` com árvore limpa, rc 0, 23 etapas, 157 sondas do worker, 3 casos nativos do Codex pulados por opt-in e 1052 âncoras válidas no catálogo. `SDD_MUTATION_FIXTURE_ROOT="$PWD" /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executado no mesmo SHA com rc 0 e 17 Checks verdes. Error Handling e Test Coverage ficam em B pela aceitação de checklist marcada sem separador. R7 volta a EXEC.
reviewed_head: c42861aa7f8cfa993aedebfc01f3e5e8149fc140
---

# Review — rodada r4 — Os reincidentes

## TL;DR

R5, R6 e F3 passaram nas respectivas sondas. O PR simulado revelou que uma checklist marcada sem linha separadora ainda libera `pr-ready` e DOCS.
O achado virou R7. Error Handling, Test Coverage e Overall ficam em B.

## Nota da rodada

**Escopo.** `codereview:codereview base=5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1` em `c42861aa7f8cfa993aedebfc01f3e5e8149fc140`.
A base é ancestral do HEAD e é o `reviewed_head` da r3. A rodada r4 é a próxima numerada entre os relatórios presentes no Git.
O commit `efd8afbe` registra a abertura de R6 no checkpoint. Os commits `f2eefe97`, `429a8a1e` e `46973e63` correspondem, respectivamente, a R5, R6 e F3.
`46973e63` é a correção do F3 e foi conferido também entre os commits listados no boot. O restante do intervalo introduz a r3 (`9bca4f44`), registra a lacuna de QA offline (`facf4e05`) e documenta as entregas ou os retestes (`dd2ae0ef`, `0babc284`, `818e6473`, `c3a32450`, `78220738`, `c42861aa`).
A sonda nova é sobre a estrutura da tabela sob a marca. R5 tratou dos delimitadores recuados e F3 da escolha da marca quando ela aparece em exemplo cercado.

**Medição.** Na raiz e antes de alterar o checkpoint, executei
`SDD_MUTATION_FIXTURE_ROOT="$PWD" /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes`
e a suíte configurada `SDD_MUTATION_FIXTURE_ROOT="$PWD" tests/run-all.sh`, ambas no SHA revisado.
A suíte saiu com rc 0. Todos os 17 Checks (`I1`, `I2`, `I3`, `I4`, `I5`, `I6`, `I7`, `I8`, `F1`, `R1`, `R2`, `R3`, `R4`, `F2`, `R5`, `R6`, `F3`) foram executados com rc agregado 0. O checkpoint está sem declaração de reúso seletivo e o sensor registrou os insumos como não verificados para cada célula. A suíte também foi executada integralmente. As saídas estão em `/tmp/l8a-review-delta.DzLt3IYq/suite.log` e `/tmp/l8a-review-delta.DzLt3IYq/checks.log`.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"c42861aa7f8cfa993aedebfc01f3e5e8149fc140","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

| Vínculo | Prova conferida |
|---|---|
| I1 | A fixture põe rodadas em checkouts concorrentes e compara o SHA da rodada no caminho literal. |
| I2 | O inventário distingue as fontes de 50 casos e 12 controles. R2 e R4 provam que a #533 continua aberta e que a citação em código preserva o estado. |
| I3 | A asserção confere os destinos do guia por seção e cobre as leituras ativas migradas. |
| I4 | A fixture distingue o merge oficial do alheio mesmo quando há merge posterior. A segunda asserção identifica os SHAs das junções no briefing. |
| I5 | O cenário de aviso de cota confere os dois verbos. O corpo misto continua sujeito à disposição. |
| I6 | A fixture verifica trecho e local no mesmo SHA e recusa o trecho divergente. R1, R3, R5, R6 e F3 exercitam ausência de checklist, pendência, contexto Markdown e escolha de marca. Falta uma asserção que rejeite a tabela marcada sem linha separadora. |
| I7 | Uma asserção exercita os argumentos de PR e a entrada do awk. A outra compara a missão selecionada com a missão passada a `sdd run`. |
| I8 | O teste exige vínculo histórico e ancestralidade após a limpeza, com controle de retirada sem prova. |

### Varredura de credenciais

**Status: PASS.** Regex e Gitleaks retornaram JSON com zero achados e zero erros, em 14 arquivos e 802 linhas adicionadas.
O diário ficou fora da varredura e da análise de unidades por instrução do boot. Os cinco caminhos de código e testes foram revisados pelos trechos alterados. Os verificadores cobriram 211 unidades de nove arquivos de documentação e dados.

### Qualidade e cobertura do delta

- O runner concentra a escolha de tabela em `docs_checklist_rows`. DOCS, PR e worker partilham a leitura. `M` conserva o diagnóstico próprio da duplicidade e o worker vincula o diagnóstico ao SHA publicado.
- `tests/check-gates.sh` e `tests/check-worker.sh` cobrem as duas entradas do parser e os controles de R5, R6 e F3. O catálogo liga os 12 novos casos às respectivas funções de sabotagem. O teste de divergência de trecho verifica o conteúdo publicado mesmo quando o relatório traz a marca.
- A busca de símbolos alterados conferiu o uso de `report`, `marker_lines`, `marker` e `M` e o vínculo dos novos rótulos de teste e dos 12 mutadores com os pontos de uso. A varredura cobre símbolos do delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A seleção de checklist permanece no leitor compartilhado e o registro de duplicidade tem um consumidor explícito por jornada. |
| Type Safety | A | A primeira passagem transmite ao awk um número de linha ou zero. A duplicidade é tratada antes de transmitir o valor. A prova de merge consome registros com prefixos explícitos. |
| Error Handling | B | Um relatório marcado sem tabela Markdown legível passou em DOCS e devolveu `ready` no PR simulado. |
| Security | A | Regex e Gitleaks terminaram sem achados. A prova de trecho e local permanece ligada ao blob do SHA publicado. |
| Performance | A | A escolha da marca acrescenta uma passagem linear no relatório. Os recortes exercitaram as rotas sem uma nova consulta ao GitHub. |
| Test Coverage | B | As sondas de R5, R6 e F3 passaram. Falta uma asserção para a linha separadora exigida na tabela marcada. |
| Documentation | B | O bloco F3 aceita um diagnóstico alternativo e o handoff de EXEC resume as sabotagens de R5 e R6 sem vincular as saídas individuais. |
| **Overall** | **B** | A correção do falso bloqueio da r3 passou. A liberação de uma checklist marcada incompleta exige R7. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | DOCS e `pr-ready` aceitam as linhas de texto logo abaixo da marca como uma checklist, mesmo sem a linha separadora. | `bin/sdd:2540`, `bin/sdd:2546`, `bin/sdd:2556` |
| 2 | LOW | A última asserção do bloco F3 aceita qualquer motivo de `not-ready docs` com o SHA publicado. | `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md:443` |
| 3 | LOW | As contagens de sabotagens de R5 e R6 no handoff de EXEC carecem de referência às saídas por caso. | `docs/handoffs/20261221-l8a-os-reincidentes/20-handoff-exec.md:85`, `docs/handoffs/20261221-l8a-os-reincidentes/20-handoff-exec.md:98` |

**1 · Error Handling e Test Coverage · I6.** Na preparação do bloco F3 do handoff de QA, publique o relatório a seguir como quinto argumento de `docs_world`, com os três trechos válidos da fixture. Rode o `run_docs` do mesmo bloco para cada variante no PR simulado #412.

~~~md
## Drift checklist

<!-- sdd:docs-checklist -->
| Area | Document | Status | Evidence |
|---|---|---|---|
| Contract | README.md | n/a | No change. |
~~~

O controle válido retornou rc 0 e `ready 1eef1f2e4014833f192c7481e03028578da995d7`.
Trocar `n/a` por `pend` retornou rc 1 e `not-ready docs` com `pend` e o SHA `85f9711f502ebd76adf148a60a554cd416cfc4e2`.
Remover somente `|---|---|---|---|` devolveu rc 0 e `ready 2d2fcbe97ea3ed4a1dbb30f7044876edbe70bb91`. O esperado é rc 1, `has no readable drift checklist` e o SHA dessa variante.
Em outro repositório temporário, `bin/sdd why 20990300-marked-docs DOCS` imprimiu `DOCS: drift checklist complete` com rc 0 no controle e na variante sem separador.
O Markdown-it com extensão de tabelas leu o controle como tabela e a variante como parágrafo.
O comando `L8A_QA_ROOT="$PWD" bash "/tmp/l8a-review-delta.DzLt3IYq/marked-table.sh"` saiu com rc 1 após observar a liberação indevida. As saídas estão em `/tmp/l8a-review-delta.DzLt3IYq/marked-table.log` e `/tmp/l8a-review-delta.DzLt3IYq/gate-docs.log`.

A seleção nova fixa a posição do cabeçalho após a marca e aceita as linhas seguintes sem validar a transição para os dados. No controle de comparação, antepus ao relatório incompleto uma tabela válida com `pend`.
`bin/sdd _docs-proof-input proposals` em `5586b5bf` emitiu `P|pend`. No HEAD revisado, o mesmo texto não emitiu `P` nem `N`. A tabela anterior é corretamente descartada pelo seletor novo. Falta recusar a tabela marcada que ficou ilegível.

**2 · Documentation · comportamento da receita.** Repeti o bloco original, que retornou rc 0 e `pend` nos dois casos.
Em uma cópia do bloco, acrescentei ao relatório `qa-exemplo-marcado` um segundo exemplo cercado contendo a marca. O worker recusou a duplicidade no SHA `0fb7275402460633c9092007008f70a2056e6e4d` e o bloco ainda saiu com rc 0.
A sonda funcional `pr-ready refuses pending DOCS behind a fenced checklist marker` exige o prefixo com o diagnóstico de `pend` e o SHA, por isso esse desvio ficou restrito à receita documentada. As duas saídas estão em `/tmp/l8a-review-delta.DzLt3IYq/qa-f3.log` e `/tmp/l8a-review-delta.DzLt3IYq/qa-f3-duplicate.log`.

**3 · Documentation · evidência histórica.** O EXEC informa 18 sabotagens de R5 e 12 de R6.
O handoff fornece a invocação de R6 e o boot traz cinco registros focais de R6 com rc 1. As duas afirmações carecem de referências às saídas originais de cada sabotagem e de seus controles. As reproduções funcionais e a prova de aplicação das âncoras são medidas desta rodada.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R7 | 1 | `g=$(bash tests/check-gates.sh) && w=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    DOCS refuses a marked checklist without a separator' <<< "$g"; true) && b=$(grep -Fxc '  ok    pr-ready refuses a marked checklist without a separator' <<< "$w"; true) && c=$(grep -Fxc '  ok    pr-ready reads the checklist under its marker' <<< "$w"; true) && echo "$a $b $c"` → `1 1 1` |

## O que virou incremento

- **R7.** Exigir recusa da checklist marcada sem separador no gate DOCS e no PR simulado, com `not-ready docs`, motivo de checklist ilegível e o SHA publicado no worker. A terceira asserção repete a jornada de R6, que inclui o relatório marcado bem formado e os controles de duplicidade, `pend` e trecho divergente.
- **R5 em `f2eefe97`.** `bash "/tmp/l8a-review-delta.DzLt3IYq/qa-r5.sh"` retornou rc 0. As variantes de abertura e fechamento com quatro espaços e o controle com três devolveram `ready` com o SHA publicado. Pendência real e trecho divergente retornaram rc 1. O Check R5 imprimiu `1 1`.
- **R6 em `429a8a1e`.** O Check R6 imprimiu `1 1`. Os controles distinguem a tabela marcada, o legado com código indentado, a duplicidade e a pendência real. Na suíte, os dois rótulos de duplicidade dos gates DOCS e PR passaram.
- **F3 em `46973e63`.** `bash "/tmp/l8a-review-delta.DzLt3IYq/qa-f3.sh"` retornou rc 0. As duas negativas registraram `pend` com os SHAs `e6c24b45dd514fed1b89ee77ea25b32fd64b9b26` e `559b9a45eab523cacbf7cd4583c90938d6ffeef8`. O Check F3 imprimiu `1 1`.

## O que foi refutado

- **Consulta do cadastro de QA.** Em `7822073840d8aceecf4387cc43e2dd5bdfaa7b30`, repeti `git grep -n -E '^- \*\*Status:\*\* open([[:space:]]|$)' 7822073840d8aceecf4387cc43e2dd5bdfaa7b30 -- docs/qa/bugs`. O rc foi 1 com zero bytes de saída. O handoff já fornece a expressão, o SHA e o resultado esperado.
- **Diagnóstico de F3 no comportamento atual.** O bloco original e a asserção do worker passaram com `pend` nos dois mundos. O diagnóstico alternativo do achado 2 ocorre no controle modificado, que demonstra a folga da asserção reproduzível no handoff.

## Achados fora de escopo

- Os achados documentais 2 e 3 foram registrados na seção de comentário e registro de `TODO.md`.
- O registro da saída da busca de símbolos da r1, indicado pela r3, permanece no `TODO.md`.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

Executar R7 e manter a dupla prova de recusa e jornada. As duas lacunas documentais têm registro no backlog.

**Deferred (form)**

- LOW em `TODO.md` (linhas 257, 284, 352 e 453 no SHA revisado). Os apontadores secundários `bin/sdd:5181` e `:5999` ficaram afastados de `hat_guard_check` e do lançamento de `claude -p` em `:5696` e `:6610`. Os apontadores `:15113` e `:10854` chegam perto das definições em `:15118` e `:10860`. O sensor valida as âncoras primárias dos itens. Os títulos, as fontes e as referências primárias permitem localizar os registros, portanto o desvio é de forma.

**Outside scope (tracker)**

Dois registros documentais no backlog. Os verificadores indicaram zero cortes de forma.

_Cost footprint: skill codereview v2.30.6 da instalação local em Codex, dois arquivos de código e varredura de símbolos em linha, um agente de testes e dois verificadores em gpt-6.1-terra. Os verificadores leram 211 unidades com 4 e 16 chamadas. O agente de testes registrou 3 chamadas e 2 arquivos integrais._
