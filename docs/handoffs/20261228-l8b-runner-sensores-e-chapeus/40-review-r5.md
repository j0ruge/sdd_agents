---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 5
status: done
sessao: 01a2c205-bd7a-7de0-af80-ce074920c2aa
data: 2026-12-29 11:00
gate: "Em b86e13bc92b3af1acbba449555c92e15f9802e17, com árvore limpa, TEST_CMD `tests/run-all.sh` executado por `nice -n 10 bash -c 'tests/run-all.sh'` retornou rc 0 e suite green em 23 etapas (/tmp/sdd-l8b-review-r5.J0hl8A/suite.log). `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` executou 17 Checks, rc 0 (/tmp/sdd-l8b-review-r5.J0hl8A/checks.log). Test Coverage B pelo vínculo I5, que passou mesmo com a prova falsa de integração reproduzida no caminho fora do delta. R7 e F4 fecharam no escopo decidido. O achado de I5 foi registrado no TODO.md e requer revisão de escopo para outro conserto."
reviewed_head: b86e13bc92b3af1acbba449555c92e15f9802e17
---

# Review — rodada r5 — Runner, sensores e chapéus

## TL;DR

R7 e F4 passaram. Os 17 Checks e a suíte de 23 etapas passaram. A listagem com base
ocupada ainda pode indicar que um commit de `aux` entrou em `main`. O caso também ocorre
no SHA da r4 e foi para o backlog, junto com uma divergência no manual. Test Coverage B,
Documentation B e Overall B. Nenhum novo incremento.

## Nota da rodada

### Escopo e medições

Apliquei `codereview` com `base=500c17b57800f4e9f48b380c63d6d6ca2a40108b`, sobre o HEAD `b86e13bc92b3af1acbba449555c92e15f9802e17`.
O delta substantivo tem sete arquivos, 562 linhas acrescentadas e 79 removidas. A revisão foi
em linha para `bin/sdd` e `tests/check-gates.sh`, com verificação de 173 unidades em cinco
arquivos. Os registros lidos pelo sensor em `40-review-r4.md` passaram também pelo fluxo de
código. Os 15 registros daquela prova são idênticos aos do log original, na mesma ordem
(`/tmp/sdd-l8b-review-r5.J0hl8A/r4-evidence.log`).

| Commit | Papel no delta |
|---|---|
| `2e7d332b` | Publica a r4 e o Check original de R7 sobre a procedência da base. |
| `81563a66` | Registra a decisão do dono de exigir correspondência exata para nome datado e declarar os limites do upstream. |
| `7780ce59` | Implementa R7, encerra a resolução datada sem correspondência exata e mede as duas jornadas de fechamento. |
| `edb385cb` | Registra o conserto e os retestes de R7 para QA. |
| `18fe2312` | QA revalida R7 e registra F4 para a data sem slug. |
| `d1a692e8` | Define o Check de F4 para entradas que começam com dígito. |
| `c056deb8` | Implementa F4, valida o formato antes da consulta e publica a regra da CLI. |
| `c02745bd` | EXEC registra a conclusão e as provas de F4. |
| `b86e13bc` | QA encerra a fase. O diff de `bin/sdd`, `tests/check-gates.sh` e `docs/pipeline.md` em relação ao SHA testado `c02745bd` é vazio. |

O comando `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` retornou rc 0 no SHA `b86e13bc92b3af1acbba449555c92e15f9802e17`.
Cada célula foi executada porque o checkpoint declara ausência de opt-in e seus sensores
usam histórico Git, fixtures, stubs e ferramentas transitivas. A revisão deixou
`verified_inputs` vazio. O leitor compartilhou execuções canônicas dentro da mesma chamada.
A suíte `nice -n 10 bash -c 'tests/run-all.sh'` executou nesse mesmo SHA com árvore limpa, retornou rc 0 e
encerrou com `suite green` em 23 etapas. O último recibo de QA avaliava `c02745bd`,
com SHA diferente do HEAD revisado.

| Check | Decisão | Esperado | Obtido | rc |
|---|---|---|---|---|
| I1 | Executado | `0 1` | `0 1` | 0 |
| I2 | Executado | `0 1` | `0 1` | 0 |
| I3 | Executado | `0 1 0 1` | `0 1 0 1` | 0 |
| I4 | Executado | `0 1` | `0 1` | 0 |
| I5 | Executado | `0 1` | `0 1` | 0 |
| I6 | Executado | `0 1 0 1` | `0 1 0 1` | 0 |
| F1 | Executado | `0 1 1` | `0 1 1` | 0 |
| R1 | Executado | `0 1 1 1` | `0 1 1 1` | 0 |
| R2 | Executado | `0 1 1 1` | `0 1 1 1` | 0 |
| R3 | Executado | `0 1 0 1` | `0 1 0 1` | 0 |
| R4 | Executado | `0 1 1 1 1 1` | `0 1 1 1 1 1` | 0 |
| R5 | Executado | `0 1 1` | `0 1 1` | 0 |
| F2 | Executado | `0 1 1 1` | `0 1 1 1` | 0 |
| R6 | Executado | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F3 | Executado | `0 1 1 1` | `0 1 1 1` | 0 |
| R7 | Executado | `0 1 1 1 1` | `0 1 1 1 1` | 0 |
| F4 | Executado | `0 1 1 1 1` | `0 1 1 1 1` | 0 |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R7","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F4","head":"b86e13bc92b3af1acbba449555c92e15f9802e17","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Riscos ligados aos Checks

`nice -n 10 bash /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --risks docs/handoffs/20261228-l8b-runner-sensores-e-chapeus`
retornou rc 0 no SHA revisado (`/tmp/sdd-l8b-review-r5.J0hl8A/risks.log`). A leitura dos vínculos de `01-plano.md`
separou a prova do sensor e os limites da jornada.

- **I1, linhas 304–305.** O sensor projeta os alvos no OID do TODO histórico e distingue
  ausência de objeto ilegível. A marca de resolução conserva a medição da âncora. R3 e R5
  exercitam links internos e cadeias profundas.
- **I2, linhas 306–307.** As duas ordens de redirecionamento e as mesclas reais são exercitadas.
  A célula conta exatamente uma marca ancorada, emitida sem cor.
- **I3, linhas 308–311.** `check-preflight.sh` verifica identidade, branch, fase própria, recusa no
  lançamento inicial, falha remanescente no gate e avisos de cópia. As 36 sobras são preservadas
  e a rota `review-suite` recusa a árvore suja. `check-worker.sh` mede a admissão pelo aviso
  da missão selecionada e a chamada única ao runner. A prova integrada de campanha segue
  aberta no plano.
- **I4, linha 312.** A fixture exige os dois vínculos, as linhas mutáveis, o escopo de aprovação
  e os inventários. Nos negativos compara HEAD, blobs, índice e ausência de selo.
- **I5, linha 313.** O Check exige as duas provas em condições normais, recusa ref em cache após
  falha de fetch e compara os dois checkouts. R2 cobre concorrência na captura do OID e R6
  cobre refspec restrito. Falta a asserção de que o OID usado para afirmar `in main` seja
  da própria base, mesmo quando a configuração aponta o fetch a outra ref. A reprodução do
  achado 1 produziu um falso positivo com o Check de I5 verde. Esse vínculo mantém Test Coverage em B.
- **I6, linhas 314–317.** O Check mede a lista de reincidências em EXEC, QA e REVIEW e o custo zero
  de suíte naquele boot. A conferência dos commits e a anotação sem literais são procedimentos
  dos chapéus. O produto mantém o gate final de suíte e documenta a janela de loopback. A
  sonda de health mede histórico ausente, dias 29 a 31, erro, data inválida, ausência de rede
  e preservação do rc.

### Secrets Detection

| Scanner | Ocorrências | Resultado |
|---|---:|---|
| `regex` e `gitleaks` | 0 | `PASS` em sete arquivos e 562 linhas adicionadas, sem erros. |

A varredura `git diff 500c17b57800f4e9f48b380c63d6d6ca2a40108b...b86e13bc92b3af1acbba449555c92e15f9802e17 --unified=0` com o pathspec do delta alimentou
`/home/joruge/.agents/skills/codereview/scripts/scan_secrets.sh`. JSON em `/tmp/sdd-l8b-review-r5.J0hl8A/secrets.json`.

### Cobertura e sincronização

| Arquivo | Sensor ou evidência |
|---|---|
| `bin/sdd` | R7 e F4 cobrem a recusa, as consultas corretas por ID exato e por slug e a listagem com base ocupada. |
| `tests/check-gates.sh` | Acumula os controles anteriores. O ensaio com `GIT_TRACE` completa a prova de zero fetch para formato inválido. |
| `docs/pipeline.md` | O contrato do upstream foi limitado explicitamente. Duas frases confundem a gramática com a existência de um ID. |
| Handoffs e checkpoint | Os hashes e os resultados de R7 e F4 conferem com a medição desta rodada. |

### Código sem uso

Varredura limitada aos símbolos que o delta introduziu ou deixou sem referência. O delta preserva `mission_id`, `resolve_mission` e `close_fetch_base` na CLI. O grep pelos nomes
antigos das asserções de abreviação e do primeiro Check proposto para R7 ficou vazio fora do
registro histórico da r4. Nenhum símbolo de produção novo ou órfão no delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | A rota datada tem uma guarda de formato seguida de busca exata, e a resolução local de slugs iniciados por letra conserva seu fluxo. |
| Type Safety | A | A distinção entre formato inválido, entrada ausente e caminho encontrado ficou comprovada nas entradas da CLI. |
| Error Handling | A | As recusas de R7 e F4 precederam PR e Jira, com diagnóstico e HEAD preservado. |
| Security | A | As seleções consultaram somente o PR e o Jira da missão comprovada nos controles, e a varredura de segredos passou. |
| Performance | A | Os controles fizeram um fetch, as seis entradas de formato inválido fizeram zero e o timeout existente foi preservado. |
| Test Coverage | B | Os 17 Checks e as 23 etapas passaram, mas I5 continua verde quando a listagem chama de integrado na base um commit exclusivo de outra ref. |
| Documentation | B | O manual generaliza a exigência de correspondência exata e promete zero fetch para todo ID incompleto. |
| **Overall** | **B** | R7 e F4 fecharam no escopo decidido. A prova falsa de integração de I5 permanece fora do delta. |

A r4 deu B a Code Quality, Type Safety, Error Handling, Security e Test Coverage. Os
quatro primeiros sobem para A pela seleção explícita e pelas consultas observadas depois de
R7 e F4. Test Coverage permanece em B. A causa da leitura incorreta da base ficou intacta
e a nova contraprova mostra um resultado adicional, a atribuição positiva de um conserto
exclusivo de outra ref a `main`.

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A listagem pode afirmar `in main` para um commit presente só em `aux`. O falso positivo também ocorre na r4 e a implementação responsável ficou fora do delta. | `bin/sdd:15240`, `bin/sdd:15210`, `bin/sdd:15328` |
| 2 | MEDIUM | O manual atribui seleção exata a todo `sdd close` e usa o mesmo termo para formato inválido e prefixo com formato válido. | `docs/pipeline.md:1094`, `docs/pipeline.md:1097` |

### 1. Prova de integração atribuída à ref errada

R2 isolou o OID da invocação, R4 distinguiu erro de leitura e ausência, F2 preservou a ordem
normal das refs, R6 acomodou o upstream sem mapeamento utilizável e F3 recusou valores vazios.
Eles tratam da procedência da base. F1, R1, R4, R7 e F4 também tocaram um segundo problema,
a escolha da missão depois de uma busca inconclusiva. R7 e F4 fecharam esse segundo caminho.
Para a prova de integração ainda falta distinguir **objeto recém-buscado** de **objeto da ref
que dá o nome à prova**. O aceite de I5 em `01-plano.md:260` exige consulta a partir do
OID confirmado e veda a lista quando a prova de integração é incompleta.

A reprodução usa a base local ocupada, um controle com `branch.main.merge=refs/heads/main` e a
variante em que um único valor de mescla contém `refs/heads/aux` seguido de LF e `refs/heads/main`.
Cada ref carrega um TODO e uma resolução distintos. `git merge-base --is-ancestor` retorna 1
para o conserto de `aux` em `main` e 0 em `aux`. A execução na variante retorna rc 0 e imprime
`Aux-only finding` com `in main` e `can go`. O controle imprime só `Integrated finding`, com o
OID correto de `main`. Os dois HEADs foram preservados e os stubs registraram somente PR 8 e
FIX-8. Nenhum item foi removido.

~~~bash
out=/tmp/sdd-l8b-review-r5.J0hl8A
nice -n 10 timeout 40 bash "$out/close-occupied-proof.sh" "$out"
nice -n 10 timeout 40 bash "$out/close-occupied-proof.sh" "$out" "$out/sdd-at-r4"
~~~

Os dois comandos retornaram rc 0, a confirmação do comportamento previsto pela reprodução.
A contraprova usa `git show 500c17b57800f4e9f48b380c63d6d6ca2a40108b:bin/sdd` no segundo comando e produziu o mesmo falso positivo.
O resultado amplia a evidência da r4, que tinha medido omissão de prova. A comparação de
`close_fetch_base`, `close_return_home` e `close_list_resolved` no delta mostra por que a redução
de escopo de R7, registrada em `81563a66`, preservou esse resultado. As saídas estão em
`/tmp/sdd-l8b-review-r5.J0hl8A/close-occupied-proof.head.log` e `close-occupied-proof.r4.log`.

### 2. Limites da seleção exata no manual

`nice -n 10 timeout 40 bash /tmp/sdd-l8b-review-r5.J0hl8A/close-reachable.sh` retornou rc 0 com upstream local acessível.
O slug `neighbor` selecionou a missão pela correspondência parcial, com PR 7 e FIX-7. O ID
completo com barras também preservou o fechamento. Uma entrada como `20261228-close-r7`
é um prefixo da missão vizinha e tem formato válido de ID. Fez um fetch, recebeu a recusa de
ausência no OID buscado e fez zero consultas. `20261228`, `20261228-`, `1228`, `2`,
`/20261228` e `7-neighbor` fizeram zero fetches e zero consultas. Todos os HEADs foram
preservados. Essa distinção determina quando o operador pode esperar uma busca no remoto.
Registro em `/tmp/sdd-l8b-review-r5.J0hl8A/close-reachable.log`.

## Incrementos de conserto (R<n>)

Nenhum. A atribuição indevida da prova vem de código fora do delta, e a divergência do
manual é de prosa. Os dois achados estão no `TODO.md`.

## O que virou incremento

- **R7**, `7780ce59`, Check `0 1 1 1 1`. Repeti as reproduções de valores, troca de upstream
  e base ocupada da r4. Os dois scripts históricos retornaram rc 1 pela expectativa original
  de reconstruir a procedência. `python3 /tmp/sdd-r7.hxu0tK/check-replay.py /tmp/sdd-l8b-review-r5.J0hl8A` deu rc 0
  sob o escopo de `81563a66`. Quatro casos anômalos sem correspondência exata fizeram um fetch
  e zero consultas. A listagem normal e a de refspec restrito mostraram a prova, preservando
  os dois HEADs. As duas variantes anômalas sem resolução em `aux` omitiram a prova.
- **F4**, `c056deb8`, Check `0 1 1 1 1`. `nice -n 10 timeout 40 bash
  /tmp/sdd-l8b-qa-f4.yHiO2A/close-incomplete-date.sh` deu rc 0. As três abreviações foram
  recusadas com pedido de nome completo e zero consultas. O controle de slug e o ID local
  exato consultaram PR 7 e FIX-7. A fixture com upstream acessível confirmou a recusa antes
  de fetch para formato inválido. O ID exato remoto também passou em
  `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-exact.sh`.

## O que foi refutado

- A hipótese de que F4 recusa o ID exato local com barras foi refutada pelo controle
  `/20261228-close-r7-neighbor/`, rc 0, PR 7 e FIX-7.
- A hipótese de que a configuração vazia poderia consultar a vizinha depois de F4 foi refutada
  por `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-empty-upstream-r7.sh`, rc 0.
  A configuração de mescla múltipla passou em `nice -n 10 timeout 100 bash
  /tmp/sdd-l8b-qa-f4.yHiO2A/close-merge-config.sh`, rc 0.
- A verificação de prosa pediu evidência para os zero bugs abertos do handoff de QA. O censo do
  SHA revisado encontrou seis registros, cinco `verified`, um `fixed` e zero `open`
  (`/tmp/sdd-l8b-review-r5.J0hl8A/qa-bug-count.log`).
- A leitura de `hoje` em `30-handoff-qa.md:438` como descrição pós-F4 foi refutada pela seção
  de reprodução, que começa com o SHA anterior ao conserto e termina com as medições no
  `qa_tested_head`. A referência temporal ficou como forma.

## Achados fora de escopo

- Achado 1, **O `sdd close` atribui à base a prova de um commit de outra ref**. Novo item no `TODO.md`.
  A prova positiva indevida difere do item resolvido que tratava da ausência de listagem com a base ocupada.
- Achado 2, **O manual de `sdd close` mistura formato e correspondência do ID**. Novo item no `TODO.md`.
- **O aceite deixa as medições do PLAN-AUTO com status de rascunho** permanece aberto em
  `TODO.md:110`. É o mesmo aceite desta missão que a r1 registrou.

## Pendências / Decisions for a Human

A nota estrita de Test Coverage permanece em B. Para reavaliar esse critério neste lote, a
missão precisa abranger a prova positiva da listagem quando o OID buscado é de outra ref.
O incremento correspondente depende dessa mudança de escopo. O achado já tem reprodução e
destino no backlog.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- Vincular a prova de integração à ref que a saída cita, no item de backlog do achado 1.

**Consider Fixing (MEDIUM/LOW)**

- Sincronizar a descrição da CLI no item de backlog do achado 2.

**Deferred (form)**

- LOW, Documentation, `30-handoff-qa.md:435`. Fixar o SHA na referência à causa histórica
  e trocar `hoje` pela identificação da árvore anterior a F4. O reteste define a árvore atual.
- LOW, Documentation, `40-review-r4.md:108` e `40-review-r4.md:125`. Os logs históricos
  disponíveis não incluem os recibos da varredura de segredos e da busca de órfãos. A rodada
  atual registra sua própria varredura e os resultados do delta que efetivamente leu.

**Outside scope (tracker)**

- Achados 1 e 2 registrados no `TODO.md`.

_Custo da rodada. Skill 2.30.6, análise de código e varredura em linha. Dois verificadores
`gpt-6.1-terra` leram 173 unidades em 12 chamadas. Zero agentes por arquivo. O fluxo de código
reconferiu os registros contratuais da r4._
