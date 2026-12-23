---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 3
status: done
sessao: 01a2a39a-9387-7d40-948c-e7036c228d61
data: 2026-12-23 14:15
gate: `tests/run-all.sh` executada em `5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1` com árvore limpa, rc 0, 23 etapas, 154 sondas do worker, três casos nativos do Codex pulados pelo opt-in e 1.040 âncoras do catálogo válidas. `/home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executado no mesmo SHA com rc 0 e 14 Checks verdes. Error Handling e Test Coverage ficam em B pelo falso bloqueio com exemplos recuados. R5 volta a EXEC.
reviewed_head: 5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1
---

# Review — rodada r3 — Os reincidentes

## TL;DR

R3 e R4 passaram nas reproduções da r2. O F2 passou na jornada original da QA.
A rodada reproduziu um falso bloqueio quando uma sequência de til tem quatro espaços de recuo.
O achado virou R5. Error Handling, Test Coverage e Overall ficaram em B.

## Nota da rodada

`codereview:codereview base=d51cf907cb8a8f72b5b60448fffca30325e77345` em `5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1`, com árvore limpa. O verbo
`bin/sdd review-base 20261221-l8a-os-reincidentes` confirmou a base. O intervalo tem nove commits e zero merges.

| Commits | Escopo conferido |
|---|---|
| `0578986d` | Relatório r2, backlog e abertura de R3 e R4. |
| `4c9f4089`, `7098d379` | Recusa de status pendente, sonda e evidência de R3. |
| `877409a1`, `fb315f9f` | Semântica de resolução da #533, sonda e evidência de R4. |
| `55d746a9` | QA revalidou R3 e R4 e abriu F2. |
| `ed8b6cf8`, `466dc1ee`, `5586b5bf` | Correção de F2, registro de EXEC e reteste da QA. |

O delta autorizado abrangeu `bin/sdd`, `bin/sdd-worker`, `tests/check-worker.sh`,
`check-r8-record.py`, `TODO.md`, `tests/health-baseline.txt`, `commands/sdd-worker.md`,
`docs/pipeline.md`, `docs/worker.md` e, nesta missão, os handoffs EXEC e QA, a r2 e o checkpoint.
O diário da missão ficou fora da leitura, da delimitação de unidades e da varredura de credenciais.
Dois verificadores examinaram as unidades alteradas. Os campos da r2 e a catraca que alimentam
os sensores passaram também pela conferência de contrato. O teste do worker recebeu análise própria.

`/home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executou os Checks abaixo, com rc 0 no SHA revisado.
Todas as células `done` foram repetidas porque o checkpoint não declarou opt-in de reúso.
A suíte `tests/run-all.sh` executou separadamente no mesmo SHA, com rc 0. O boot não incluiu bloco de reúso.

| Check | Decisão | Saída |
|---|---|---|
| I1 | executado | `1` |
| I2 | executado | `0` |
| I3 | executado | `1` |
| I4 | executado | `1 1` |
| I5 | executado | `1` |
| I6 | executado | `1` |
| I7 | executado | `1 1` |
| I8 | executado | `0` |
| F1 | executado | `1 1` |
| R1 | executado | `1 1` |
| R2 | executado | `1` |
| R3 | executado | `1 1` |
| R4 | executado | `1` |
| F2 | executado | `1 1` |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"5586b5bf8ff5c61bdd0e40e51b279bae5fa5e1f1","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

| Vínculo | O que foi medido |
|---|---|
| I1 | O checkout com colchetes fornece sua r10 e seu SHA mesmo com checkout concorrente. |
| I2, R2 e R4 | O inventário confere 50 casos e 12 controles nas fontes identificadas. Retirada ou resolução em prosa falham. Citação em código passa. A #533 segue aberta. |
| I3 | Os links e seletores ativos chegam às seções do guia do worker. |
| I4 | Os grafos da fixture distinguem o merge alheio e os oficiais e o briefing leva os SHAs de junção. |
| I5 | Os dois verbos reconhecem a identidade e o aviso completo. O corpo misto mantém a exigência de disposição. |
| I6, F1, R1, R3 e F2 | Os Checks comparam cada trecho e local no blob publicado, inclusive os casos com status mistos. As recusas por relatório vazio, cabeçalho solto, pendência e trecho divergente passaram. Falta provar a leitura da checklist quando exemplos contêm delimitadores com quatro espaços, conforme o achado 1. |
| I7 | Duas asserções exercitam o comando renderizado. Uma confere PR e entrada do awk. A outra confere a missão passada a `sdd run`. |
| I8 | O teste requer vínculo histórico e ancestralidade no fechamento após a retirada do item e recusa retirada sem prova. |

### Varredura de credenciais

| Scanners | Arquivos | Linhas adicionadas | Achados | Erros | Status |
|---|---|---|---|---|---|
| Regex e Gitleaks | 13 | 524 | 0 | 0 | PASS |

### Cobertura do delta

| Código e sensores | Prova |
|---|---|
| `bin/sdd`, `bin/sdd-worker` e `tests/check-worker.sh` | `tests/check-gates.sh` e `tests/check-worker.sh` pela suíte e pelos Checks. F1, F2 e os casos de R5 foram exercitados pelo verbo público no PR simulado #412. |
| `check-r8-record.py` | I2, R2 e R4, execução focal do script e cinco variantes com o TODO real em arquivo temporário. |
| Backlog e catraca | `bash tests/check-todo.sh --count TODO.md` retornou `69`, igual a `tests/health-baseline.txt`. `--anchors` conferiu 69 âncoras válidas. |

A varredura de referências no delta identificou o leitor comum e seus consumidores. O novo uso de
`NamedTemporaryFile` está no verificador e o ramo `P|` consome o registro do leitor. Nenhuma função pública
foi renomeada e o delta não deixou símbolos sem uso.


### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O worker mantém uma leitura compartilhada da checklist e o verificador reusa o leitor oficial de resoluções. |
| Type Safety | A | O Bash mantém os registros marcados por linha. O Python distingue os estados e preserva o texto do diagnóstico. |
| Error Handling | B | O reconhecimento de cercas provoca duas recusas indevidas de uma checklist publicada válida. |
| Security | A | A varredura por Regex e Gitleaks terminou sem achados. A verificação continua lendo objetos do SHA publicado. |
| Performance | A | O leitor continua em uma passada. O verificador da R8 consulta o leitor oficial uma vez por variante. |
| Test Coverage | B | A sonda de F2 cobre cercas com delimitadores sem recuo. As duas variantes com quatro espaços estão descobertas. |
| Documentation | B | A consulta ao cadastro do F1 ganhou comando e resultado. A lacuna histórica da saída da busca de símbolos da r1 permanece no backlog. |
| **Overall** | **B** | R3, R4 e a reprodução original de F2 passaram. O falso bloqueio com recuo exige R5. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | O leitor trata delimitadores com quatro espaços de recuo como abertura ou fechamento da cerca e bloqueia o PR com a checklist válida. | `bin/sdd:2529`, `bin/sdd:1931` |

**1 · Error Handling e Test Coverage · I6 e F2 (issue #555).** Na cópia temporária da fixture
`docs_world` de `tests/check-worker.sh`, executei `bin/sdd-worker pr-ready "$MD" 412`
com `gh` simulado, recibo e revisão válidos. As variantes alteram somente o relatório
publicado. Para repetir, use a preparação e a função `run_docs` do bloco F2 do handoff
de QA. Passe como quinto argumento de `docs_world` o relatório montado com cada
prefixo abaixo seguido de `"$docs_report"`. Passe `"$docs_first"`,
`"$docs_second"` e `"$docs_other"` como argumentos dos trechos já aplicados.
O caso de abertura antepõe estes parágrafos à checklist.

```text
## Example of a Markdown opener

    ~~~md

## Drift checklist
```

Um segundo caso antepõe à checklist da fixture um bloco cercado com uma linha
`    ~~~` e uma tabela ilustrativa com `pend`. A cerca externa fecha sem recuo.

```text
~~~md
    ~~~
| Area | Document | Evidence | Status |
|---|---|---|---|
| Example | README.md | Awaiting review | pend |
~~~
```

No primeiro caso, `markdown-it` renderizou um bloco de código indentado seguido pelo título
da checklist. No segundo, renderizou a linha recuada e a tabela ilustrativa dentro do bloco.
No Markdown, a indentação do delimitador externo pode ter até três espaços.
O leitor incorporado ao runner aceita quatro. A chamada nova
em `docs_checklist_rows` suprime a checklist no primeiro caso e lê a tabela ilustrativa no
segundo. No verbo `bin/sdd _docs-proof-input proposals`, o HEAD revisado devolveu
`N|` e `P|pend`, respectivamente. O mesmo blob do caso de abertura com trechos aplicados,
lido pelo extrator em `55d746a9`, identificou os dois registros `B|`.

Na variante com uma linha real `✅`, comparei o mesmo worker com o leitor de `55d746a9` e com o leitor atual. O anterior devolveu rc 0 e `ready 1894cd7a63c79a8a9c5f92bc9f608202bf47f512`. O atual devolveu rc 1 e `has no readable drift checklist on beb746c0200df348a1f2a6b6bbb50060749abfb9`. Os dois controles sem o exemplo retornaram rc 0. O novo chamador introduziu o falso bloqueio.

Com as propostas aplicadas, o controle no HEAD revisado retornou rc 0 e
`ready c2cda7773bbf6a8a3c3be3614dfd934a8f32171e`. Com o exemplo de abertura,
`00824ae809fdb8195721da80c3faba7a4d6ad3c7` devolveu rc 1 e
`has no readable drift checklist`. Com o exemplo de fechamento,
`68dbdc713c698508323e1684caa75b255c6e5dce` devolveu rc 1 e
`has a pending drift checklist status (pend)`. Nos dois casos, o esperado é rc 0
com `ready` e o SHA exato do PR simulado. Os controles do F2 original seguem verdes.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R5 | 1 | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready preserves the published checklist around indented code' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` |

## O que virou incremento

- R5 exige `ready` com o SHA publicado nos dois casos de recuo e repete o controle da aplicação dos trechos. O caso de fechamento deve manter o exemplo inteiro dentro da cerca. A recusa de pendência real e de relatório sem checklist continua coberta por R3 e F2.
- R3 em `4c9f4089` passou com Check `1 1`. As duas pendências reais da r2 devolvem rc 1 com diagnóstico do status. A jornada com as propostas aplicadas passa.
- R4 em `877409a1` passou com Check `1`. No corpo do item real, citação em código retornou rc 0. Resolução em prosa, com ou sem a citação, e retirada do título retornaram rc 1. O verificador completo confirmou 50 casos e 12 controles.
- F2 em `ed8b6cf8` passou com Check `1 1`. Os blocos de reprodução de F1 e F2 do handoff de QA retornaram rc 0. No F1, o trecho divergente recebeu a recusa esperada. No F2, `q-applied-example` devolveu exatamente `ready 1224c9459d17d190a2b1400bc8485326472baa25`. Os controles vazio, só com cabeçalho, `pend` e `✗` retornaram rc 1. R5 trata outro comportamento do leitor compartilhado, reproduzido com recuo de quatro espaços.

## O que foi refutado

- O cadastro do F1 ganhou a consulta com SHA e resultado. Repeti os comandos de `30-handoff-qa.md:183` e `:196`. Cada um devolveu rc 1 e zero bytes de saída, o resultado de busca sem correspondência. O achado 3 da r2 está verificado.
- O relato de F2 em `30-handoff-qa.md:265` descreve o comportamento anterior, dentro do bloco **Observado** em `fb315f9f`. A própria seção traz o reteste após a correção.
- As contagens de EXEC e QA têm saída salva. Para EXEC, `/tmp/l8a-f2-suite.z68TlVPa/output.log` e o item `item_288` da sessão `01a2a2d8-f80e-72f2-96dd-e5dede6278ea` registram a nova suíte. Para QA, o item `item_31` da sessão `01a2a331-7002-7933-834c-40878ccbbc57` registra o rc 0 e a saída da suíte. Os dois resultados mostram 154 sondas do worker, 1.040 âncoras e `suite green`.
- A saída da varredura da r2 consta no item `item_17` da sessão `01a2a143-a8a0-7db3-afb8-82a5f25f7cc7`. O JSON confirma 13 arquivos, 373 linhas adicionadas e listas vazias de achados e erros.

## Achados fora de escopo

O achado 4 da r2 sobre a saída da busca de símbolos da r1 segue registrado no `TODO.md`.
A saída daquela busca continua pendente. A catraca do backlog permanece em 69.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

R5 em EXEC.

**Deferred (form)**

- LOW de forma em `docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py:1`. A docstring do módulo explicitaria a finalidade já indicada pelo handoff e pelo inventário.
- LOW de forma em `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md:265`. O pretérito facilitaria a leitura do diagnóstico histórico. O cabeçalho Observado e o SHA já situam o comportamento.

**Outside scope (tracker)**

O backlog conserva o achado 4 da r2. Os verificadores registraram zero cortes de forma.

_Cost footprint: skill codereview v2.30.6 em Codex, carregada da instalação versionada local. A comparação independente com o commit publicado ficou indisponível. Um agente de testes e dois verificadores em gpt-6.1-terra, varredura de referências em linha. Os verificadores cobriram 167 unidades de nove arquivos. O agente de testes registrou oito chamadas e um arquivo integral. Os verificadores registraram nove e dez chamadas._
