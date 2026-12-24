---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 2
status: done
sessao: 01a2a143-a8a0-7db3-afb8-82a5f25f7cc7
data: 2026-12-23 03:48
gate: `tests/run-all.sh` executada em `d51cf907cb8a8f72b5b60448fffca30325e77345` com árvore limpa e rc 0 em 23 etapas, 152 sondas do worker e três casos nativos do Codex pulados pelo opt-in. `/home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executado no mesmo SHA com rc 0 e 11 Checks verdes. Error Handling e Test Coverage ficam em B pelos achados de classificação pendente e citação em código. R3 e R4 voltam a EXEC.
reviewed_head: d51cf907cb8a8f72b5b60448fffca30325e77345
---

# Review — rodada r2 — Os reincidentes

## TL;DR

R1 e R2 passaram nos casos que motivaram a r1. A rodada delta recebeu nota geral B.
O `pr-ready` ainda libera uma checklist com status pendente. O verificador da #533
recusa uma menção em código ao token de resolução. R3 e R4 voltam a EXEC.

## Nota da rodada

`codereview:codereview base=8df0bbe99443f59f813af9eca63cfffc6ef413b6` em `d51cf907cb8a8f72b5b60448fffca30325e77345`, com a árvore limpa. O verbo
`bin/sdd review-base 20261221-l8a-os-reincidentes` confirmou essa base. O delta tem seis commits e nenhuma junção.
A revisão por verificador cobriu as unidades de prosa editadas. A análise de código cobriu os
hunks e seus contratos. O diário da missão ficou fora da leitura e da varredura.

| Commits | Escopo conferido |
|---|---|
| `3e7e09df` | Relatório r1 e abertura de R1 e R2. |
| `89f5f7a5` e `d5761ae1` | Correções de R1 e R2, sensores e documentação correspondente. |
| `f7638fdb` e `c8805333` | Fechamento dos incrementos e evidências de EXEC. |
| `d51cf907` | Reteste e handoff da QA. |

`/home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` executou os 11 Checks no SHA revisado e retornou rc 0.
Cada célula foi reexecutada porque o checkpoint não declara opt-in de reúso. A suíte
`tests/run-all.sh` executou separadamente no mesmo SHA, sem bloco de reúso, com rc 0 e 23 etapas, 152 sondas do worker e três casos nativos do Codex pulados pelo opt-in.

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"d51cf907cb8a8f72b5b60448fffca30325e77345","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Vínculos de risco

| Vínculo | O que os Checks mediram |
|---|---|
| I1 | A r10 e seu SHA vieram do caminho literal, com um checkout concorrente. |
| I2 e R2 | O inventário preservou 50 casos e 12 controles. A retirada e a resolução real do item falharam. Uma menção literal válida também falhou, conforme o achado 2. |
| I3 | Os links ativos chegaram às seções do guia extraído, com fixtures migradas. |
| I4 | A fixture identificou o merge alheio apesar do merge oficial e entregou as junções na revisão. |
| I5 | A fixture reconheceu identidade e corpo completo do aviso. O corpo misto conservou a exigência de disposição. |
| I6, F1 e R1 | A fixture conferiu os trechos e os locais no blob publicado. Os relatórios vazio e só com cabeçalho falharam. Faltou testar a saída pendente do leitor compartilhado, conforme o achado 1. |
| I7 | As duas asserções executaram o comando renderizado com PR e missão selecionados. |
| I8 | O teste exigiu vínculo histórico e ancestralidade na retirada legítima e recusou a retirada sem prova. |

### Varredura de credenciais

| Scanners | Arquivos | Linhas adicionadas | Achados | Erros | Status |
|---|---|---|---|---|---|
| Regex e Gitleaks | 13 | 373 | 0 | 0 | PASS |

### Cobertura do delta

| Código e sensores | Prova |
|---|---|
| `bin/sdd` e `bin/sdd-worker` | `tests/check-gates.sh` e `tests/check-worker.sh` pela suíte. O PR simulado exercitou o leitor compartilhado pelo verbo público. |
| `tests/check-worker.sh` e `tests/check-mutation.sh` | A suíte executou as 152 sondas do worker e validou as âncoras do catálogo de mutação. |
| `check-r8-record.py` da missão | I2 e R2, com controle e três variantes em cópia isolada. |

A varredura de símbolos confirmou os consumidores de `has_status`, `ISSUE_TITLE`,
`verify_open_issue` e `selftest_open_issue`. A inspeção cobriu também `TODO.md`,
`commands/sdd-worker.md`, `docs/worker.md` e, na missão, `20-handoff-exec.md`,
`30-handoff-qa.md`, `40-review-r1.md`, `checkpoint.md` e `record-I2.md`.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | O worker reutiliza a leitura da checklist do runner e os consertos têm alcance localizado. |
| Type Safety | A | A fronteira Bash e Python preserva os registros por linha e os prefixos da checklist. O inventário mantém textos e identidades comparáveis. |
| Error Handling | B | O worker libera status que o leitor classifica como pendentes. O verificador da R8 confunde uma citação com uma resolução. |
| Security | A | Regex e Gitleaks terminaram sem achados e as verificações da DOCS leem blobs do SHA publicado. |
| Performance | A | A leitura de status continua em uma passada e o verificador lê o registro de itens abertos uma vez. |
| Test Coverage | B | Os Checks verdes deixam descobertos os estados reproduzidos de status pendente e de menção em código. |
| Documentation | B | O guia acompanha a recusa de checklist ausente. Duas afirmações de ausência nos relatórios carecem do resultado da busca correspondente. |
| **Overall** | **B** | A rodada confirmou os cenários originais de R1 e R2 e reproduziu dois casos adicionais para EXEC. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O `pr-ready` aceita linhas que o leitor da checklist classifica como pendentes. | `bin/sdd:2554` e `bin/sdd-worker:2569` |
| 2 | MEDIUM | A #533 aberta falha no verificador quando seu corpo cita o token de resolução em código. | `docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py:133` |
| 3 | MEDIUM | O zero do cadastro de bugs vinculados ao F1 ficou sem a saída da consulta. | `docs/handoffs/20261221-l8a-os-reincidentes/30-handoff-qa.md:168` |
| 4 | MEDIUM | O resultado da busca final por símbolos órfãos da r1 ficou sem a saída da varredura. | `docs/handoffs/20261221-l8a-os-reincidentes/40-review-r1.md:103` |

**1 · Error Handling e Test Coverage · I6.** Usei `docs_world` de `tests/check-worker.sh`
no PR simulado #412, com Git local, `gh` dublado e ambos os destinos com a redação antiga.
O relatório original deu rc 1 e nomeou os dois documentos. Publiquei com `land` uma checklist
com cabeçalho, separador e uma única linha `Contract`, cuja célula `Status` era `✗`.
O blob no SHA `879924fca9a3a68ba0aa344091f5c72dc15f1af1` produziu `P|✗` ao entrar em
`bin/sdd _docs-proof-input proposals`. `bin/sdd-worker pr-ready "$MD" 412` devolveu
rc 0 e `ready 879924fca9a3a68ba0aa344091f5c72dc15f1af1`. Outra variante com
status truncado `pend` produziu `P|pend` e também devolveu `ready` com rc 0.
Relatórios vazio, só com cabeçalho e com a única célula vazia deram rc 1. O controle com
todos os trechos aplicados devolveu rc 0 e o SHA exato.

A condição nova marca qualquer célula não vazia como preenchida, inclusive as que geram
`P|`. O worker recusa `N|` e depois decide apenas pelas propostas `B|`. Esperado
rc 1, `not-ready docs` e indicação da checklist pendente, usando a classificação atual.
O caso preserva a gramática de troca de status da L7f. A r1 mediu a perda do sinal `N|`.
A r2 mede a perda do sinal `P|` com o caminho de recusa de `N|` já confirmado.

**2 · Error Handling e Test Coverage · I2.** Em cópia isolada, alterei só a linha
`Direção` do item real para ``Direção: guardar as saídas por caso antes de usar `RESOLVED by 24f1523f`.``
O item continuou aberto. A extração desse único item com suas seções passou em
`bash tests/check-todo.sh --check <fixture>` e `--anchors`, com uma âncora válida.
`bash tests/check-todo.sh --resolved <TODO-da-fixture>` deu rc 0 e omitiu a #533.
No mesmo TODO, `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py`
deu rc 1 com `I2: a #533 tem marca de resolução no TODO`. O TODO original deu rc 0.
A retirada e a marca em prosa na linha `Fonte` deram rc 1. O leitor oficial reconheceu só
a marca em prosa. Esperado rc 0 com inventário íntegro e menção exclusivamente em código.
A busca textual do R2 aplica a mesma semântica à prosa e ao código, enquanto o leitor de
resoluções distingue ambos.

**3 e 4 · Documentation · comportamento.** O diff da QA declara zero bugs abertos no
cadastro para o F1 e o relatório anterior declara zero símbolos órfãos confirmados. As
seções correspondentes registram as conclusões. A saída da consulta ao cadastro e a da
busca complementar por símbolos estão ausentes dos artefatos citados. As medições
de suíte, Checks e credenciais têm evidência própria. Os dois achados dizem respeito
à rastreabilidade das consultas.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R3 | 1 | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready refuses pending DOCS checklist rows' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` |
| R4 | 2 | `o=$(python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py) && grep -Fxc 'I2: referência em código não marca a issue como resolvida' <<< "$o"` → `1` |

## O que virou incremento

- R3 exige a recusa de status pendente ou truncado e repete a jornada de aplicação no SHA publicado.
- R4 exige que uma citação em código preserve o verde e que a ausência do item ou a marca em prosa ainda sejam recusadas.
- R1 em `89f5f7a5` fechou a reprodução da r1 com `N|`. O Check `1 1` e a fixture independente confirmaram a recusa dos blobs sem checklist e a aceitação dos trechos aplicados.
- R2 em `d5761ae1` fechou a reprodução da r1 com item retirado ou resolvido. O Check `1` e a cópia isolada devolveram rc 1 nas duas variantes e rc 0 no inventário original.

## O que foi refutado

- A hipótese de regressão do F1 após R1 foi refutada pelo bloco da QA executado na r2. Controle e status mistos com tudo aplicado retornaram o SHA exato. A variante pendente devolveu rc 1 e identificou a divergência no primeiro trecho de `operations.md`.
- A hipótese de que a R1 recusa somente o arquivo vazio foi refutada pelo cabeçalho sem linhas e pela checklist com uma única célula vazia. As duas variantes produziram `N|` e rc 1.
- A hipótese de que a R2 ainda aceita a marca real da r1 foi refutada com `RESOLVED by 24f1523f` em prosa na linha `Fonte` do próprio item. O leitor oficial a listou e I2 devolveu rc 1.

## Achados fora de escopo

- Os achados 3 e 4 foram registrados na seção aberta do `TODO.md`. A nota de Documentation reflete a evidência faltante. A #533 segue aberta pelas lacunas originais.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

R3 em EXEC.

**Consider Fixing (MEDIUM/LOW)**

R4 em EXEC. Os achados de evidência dos relatórios seguem no backlog.

**Deferred (form)**

- LOW de forma registrado na r1 em `docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py:1`. Uma docstring de módulo explicitaria a finalidade que o inventário e o handoff já descrevem.

**Outside scope (tracker)**

As duas lacunas de evidência da prosa estão no backlog. Os verificadores descartaram zero achados de forma.

_Cost footprint: skill v2.30.6 em Codex, 3 agentes por arquivo ou grupo e 2 verificadores (gpt-6.1-terra), varredura do PR por agente (gpt-6.1-terra), 2 arquivos integrais pelos agentes de código. Agentes de código e varredura reportaram de 3 a 11 chamadas. Verificadores reportaram 138 unidades e de 11 a 93 chamadas._
