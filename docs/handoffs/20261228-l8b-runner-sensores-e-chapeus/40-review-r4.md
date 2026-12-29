---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 4
status: done
sessao: 01a2bfcf-0d5e-7e72-b39d-55e63c131078
data: 2026-12-29 00:40
gate: "Em 500c17b57800f4e9f48b380c63d6d6ca2a40108b, com árvore limpa, TEST_CMD `tests/run-all.sh` executado por `nice -n 10 bash -c 'tests/run-all.sh'` retornou rc 0 e suite green em 23 etapas (/tmp/sdd-l8b-review-r4.7CsMlc/suite.log). `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` executou 15 Checks, rc 0 (/tmp/sdd-l8b-review-r4.7CsMlc/checks.log). Code Quality (Zen), Type Safety, Error Handling, Security e Test Coverage ficaram em B. R7 registra a regressão da r4: a leitura perde limites dos valores e combina leituras de momentos distintos, o que reproduziu acesso à missão vizinha mesmo com os controles de R6 e F3 verdes."
reviewed_head: 500c17b57800f4e9f48b380c63d6d6ca2a40108b
---

# Review — rodada r4 — Runner, sensores e chapéus


## TL;DR

R6 e F3 passaram nas reproduções originais. O delta perde bytes da configuração e pode misturar
o remoto e a ref de estados diferentes. As duas entradas reproduziram consulta à missão vizinha.
R7 reúne a correção da descoberta e as jornadas de seleção e listagem. Os 15 Checks e a suíte
de 23 etapas passaram. Overall B.

## Nota da rodada

### Escopo e medições

A skill `codereview` recebeu `base=8b3f53ba3b33e8501e0c4cceca204c9158b2de19`. A revisão
analisou `bin/sdd`, `tests/check-gates.sh` e 164 unidades editadas de cinco arquivos Markdown.
A verificação de prosa incluiu `docs/pipeline.md`, os handoffs, o checkpoint e a r3.
A inspeção de conteúdo excluiu `checkpoint-notas.md`, conforme o contrato do boot.

- `124847e3` implementa R6. `02948f9c` implementa F3 e acrescenta o teste dos valores vazios.
- `2196fdb9` registra a r3. `acb7bf51` delimita R6. `f33d70a2` registra sua passagem para QA.
- `fbe2ac70` registra o reteste de R6 e abre F3. `0222e3b0` registra a correção de F3 para o reteste.
  `500c17b5` encerra a QA. O código e os testes do SHA de QA permanecem idênticos no HEAD revisado.

Em `500c17b57800f4e9f48b380c63d6d6ca2a40108b`, a árvore abriu limpa. `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` retornou rc 0.
O checkpoint declara a execução integral dos Checks. As células usam fixtures Git, stubs e
ferramentas com insumos transitivos. A cobertura integral desses insumos ficou sem
atestado de reúso. Essa é a razão da execução de cada Check abaixo.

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

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R4","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1 1","got":"0 1 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R5","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F2","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R6","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1 1","got":"0 1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F3","head":"500c17b57800f4e9f48b380c63d6d6ca2a40108b","round":4,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

TEST_CMD `tests/run-all.sh` executou por `nice -n 10 bash -c 'tests/run-all.sh'` no mesmo SHA, retornou rc 0 e
`suite green` em 23 etapas. As duas saídas estão em `/tmp/sdd-l8b-review-r4.7CsMlc/`.

### Riscos ligados aos Checks

O leitor do kit retornou rc 0 em `nice -n 10 bash /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --risks docs/handoffs/20261228-l8b-runner-sensores-e-chapeus`.

- I1, `01-plano.md`, linhas 304–305. O sensor distingue alvo ausente de blob ilegível, mede os dois OIDs e
  exige âncora válida mesmo com marca de resolução. R3 e R5 cobrem links internos e cadeias profundas.
- I2, `01-plano.md`, linhas 306–307. As asserções mantêm a guarda nas mesclas reais e na ordem inversa dos
  redirecionamentos. A célula mede a marca de grupo ancorada, com rc zero e exatamente uma ocorrência.
- I3, `01-plano.md`, linhas 308–311. As fixtures conferem identidade, branch, fase própria, recusa inicial e falha
  remanescente no gate de EXEC. Também conferem a recusa de checkout sujo em `review-suite` com
  36 arquivos preservados, além dos avisos de cópia e da admissão do worker. A prova integrada
  da rota de campanha segue explicitamente aberta no plano.
- I4, `01-plano.md`, linhas 312. A fixture verifica os dois vínculos, o conjunto aceito, as âncoras mutáveis e o
  escopo. Os casos inválidos comparam HEAD, os blobs e a ausência do selo. R3 conserva o nome com barras.
- I5, `01-plano.md`, linhas 313. I5 e R2 conferem as duas provas de integração e o OID da própria invocação,
  inclusive com fetch concorrente ou falho. R6 acrescenta o mapeamento restrito e F3 os valores
  vazios. Falta medir no Check de I5/R6 que os valores cheguem completos e que o par venha da mesma
  leitura. A reprodução com a base ocupada confirma que a seleção de um prefixo falso omite a
  resolução, embora o fetch retorne sucesso. R7 exige a prova dessa origem.
- I6, `01-plano.md`, linhas 314–317. O sensor confere a lista de reincidências nos três boots. A confirmação pelos
  commits é procedimento dos chapéus. O limite de loopback e o uso de dado sintético em sabotagem
  são instruções do plano. O sensor de health observa ausência de histórico, dias 29 a 31, erro ou
  data inválida, ausência de rede e preservação do rc.

### Secrets Detection

| Estado | Arquivos | Linhas acrescentadas | Ocorrências | Scanners |
|---|---|---|---|---|
| PASS | 7 | 558 | 0 | regex, gitleaks |

### Cobertura e sincronização

| Produção | Sensor | Prova |
|---|---|---|
| `bin/sdd` | `tests/check-gates.sh` | R6 e F3 medem erro de leitura, vazio, ref não mapeada e listagem. A fixture desta rodada acrescenta valores contendo LF e retargeting entre leituras. |

`docs/pipeline.md:1087–1102` descreve a leitura da primeira entrada e a seleção a partir da base
buscada. O achado 1 contradiz essa descrição em dois casos. A sincronização faz parte do contrato
funcional de R7. O limite de 30 segundos, o transporte de arquivo das fixtures e a ref temporária
por invocação foram conferidos no código e nas ações efetivas.

### Código sem uso

`close_fetch_base` tem três consumidores no runner. `remote_rc` e `merge_rc` participam da
classificação. As variáveis, o stub de Jira e a nova rota de `close_stale_run` são usados pelas
asserções de R6 e F3. A varredura do delta não encontrou símbolo órfão.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A descoberta reparte o mesmo par em duas leituras e perde a fronteira dos valores antes do fetch. |
| Type Safety | B | Um escalar de configuração com LF e duas entradas distintas ficam indistinguíveis na saída textual consumida como ref. |
| Error Handling | B | Uma ref inválida vira uma ref válida de outra branch e autoriza a abreviação local. |
| Security | B | As fixtures registraram consulta ao PR e ao Jira da missão vizinha, fora do alvo solicitado. |
| Performance | A | Os caminhos válidos dos controles fizeram um fetch, com prazo de 30 segundos preservado no runner. |
| Test Coverage | B | Os 15 Checks passaram, mas as novas reproduções escapam às asserções de F3 e R6 e ao vínculo de I5. |
| Documentation | B | A divergência de PLAN-AUTO continua no backlog e o contrato funcional de leitura da base é inexato nos casos de R7. |
| **Overall** | **B** | R6 e F3 fecharam nos cenários originais. A procedência da base ainda permite consultar outra missão e requer R7. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | A descoberta usa valores truncados ou um par remoto/ref de leituras distintas. O fetch de outro destino valida a missão vizinha ou suprime a prova de resolução. | `bin/sdd:15235`, `bin/sdd:15236`, `bin/sdd:15240`, `tests/check-gates.sh:8868` |
| 2 | MEDIUM | O quadro PLAN-AUTO ainda tem marcas de rascunho após o aceite. Achado da r1, já aberto no backlog. | `00-missao.md:66`, `00-missao.md:71` |

### Achado 1 — procedência dos valores da base

R2 isolou o OID da própria invocação. R4 separou erro de leitura de ausência. F2 fixou a ordem das
entradas de mescla. R6 passou a buscar o par fora do mapeamento. F3 separou vazio de ausência.
F1 e R1 já preservavam a precedência da missão exata e a recusa do fetch inconclusivo.
A classe comum é a procedência da evidência que permite selecionar a missão ou listar resoluções.
Falta representar o destino obtido de uma só leitura coerente, com os limites e o conteúdo de cada
valor preservados até a validação. A ausência só autoriza o fallback depois dessa classificação.

Em Git 2.43.0, com arquivos locais e stubs para PR e Jira, o resultado foi o seguinte.

| Entrada | Observado em `500c17b5` | Esperado |
|---|---|---|
| Duas entradas válidas na ordem `main`, `aux` | rc 0, um fetch de `main`, PR 8, FIX-8, avanço ao OID remoto | Controle verde |
| Uma única entrada de mescla contendo LF entre `refs/heads/aux` e `refs/heads/main`, ou contendo LF após `refs/heads/aux` | Cada caso retornou rc 0, dois fetches de `origin/aux`, PR 7, FIX-7 e HEAD atrasado | rc 1, diagnóstico de busca inconclusiva, zero fetches e consultas, HEAD preservado |
| Caminho de remoto válido terminando em LF e outro repositório no caminho sem LF | rc 0, dois fetches do caminho encurtado, PR 7, FIX-7 e HEAD atrasado | Um fetch do caminho completo, PR 8, FIX-8 e avanço ao OID remoto |
| Troca de tracking entre as leituras, de `origin/main` para `second/aux` | Consulta inicial a `origin/aux`, PR 7, FIX-7, segundo fetch de `second/aux` e avanço ao OID correto depois da consulta errada | Um par coerente, PR 8 e FIX-8, ou busca inconclusiva sem consultas |
| Base ocupada, em cada uma das entradas de mescla com LF interno e remoto de caminho válido com LF no fim | A missão exata estava no checkout de trabalho. O comando leu a base incorreta, omitiu a prova e manteve os dois HEADs. | Com a ref inválida, avisar e omitir a leitura. Com o caminho válido, listar a prova do OID buscado e preservar os dois checkouts. |

`git config --null --get-all` mostrou um registro terminado em NUL contendo LF nas entradas
inválidas. `git check-ref-format` recusou os dois valores inteiros. O fetch direto do caminho
com LF entregou o OID esperado. A substituição de comando remove LF final e o corte no primeiro LF
trata parte de um valor como entrada completa. Na troca de tracking, um stub disparou o comando
real `git branch --set-upstream-to=second/aux main` após a leitura de `remote`. Cada estado
estável consultou o PR 8 e o FIX-8. O par misto `origin/aux` só apareceu no intervalo.

Da raiz do repo, os comandos abaixo reproduzem o achado com branches e stubs descartáveis.
O primeiro e o segundo retornaram rc 1 em `500c17b5`, com controles positivos verdes.
O terceiro é observacional e retornou rc 0, com duas listagens de controle completas e
zero linhas do achado integrado nos dois casos afetados. Os arquivos de saída e o fetch direto
estão em `/tmp/sdd-l8b-review-r4.7CsMlc/`.

~~~bash
d=/tmp/sdd-l8b-review-r4.7CsMlc
nice -n 10 timeout 40 bash "$d/close-config-values.sh"
nice -n 10 timeout 40 bash "$d/close-config-snapshot.sh"
nice -n 10 timeout 40 bash "$d/close-occupied-values.sh" "$d"
~~~

A contraprova com `8b3f53ba:bin/sdd` também consultou a vizinha nos casos de ref com LF.
Ela fez zero fetches no caso do caminho de remoto com LF. Em `500c17b5`, o caminho se
transforma em outro remoto efetivamente buscado. Na contraprova da troca entre leituras,
o binário anterior consultou apenas PR 8 e FIX-8. O ponto do stub pertence à nova leitura separada.
Os casos de R6 e F3 fecharam no reteste e a nota B se repete por uma falha comparável de seleção
reproduzida na descoberta atual, com evidência de um destino diferente obtido por outro mecanismo.

**Direção de R7.** Refazer a descoberta em `close_fetch_base` em uma leitura que preserve os
registros completos do Git e a coerência do par. Classificar ausência, destino válido e
descoberta inconclusiva antes da busca. Manter o OID isolado por invocação. O EXEC pode
reaproveitar as fixtures de F3 e R6 para medir os casos na CLI.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R7 | Achado 1 | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close uses one intact upstream configuration for exact mission selection$' <<< "$o"); n1=$(grep -c '^  ok    close uses the intact upstream when listing across worktrees$' <<< "$o"); n2=$(grep -c '^  ok    close rejects empty configured upstream values$' <<< "$o"); n3=$(grep -c '^  ok    close lists resolved findings with an unmapped upstream across worktrees$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3"` → `0 1 1 1 1` |

A primeira asserção cobre a ref inválida, o caminho literal válido e a troca entre leituras.
Exigir qual remoto e ref foram usados, a identidade consultada e o HEAD observado. A segunda
cobre a listagem pela CLI com a base ocupada, prova vinculada ao OID correto e os dois checkouts
preservados. Com ref inválida, exigir diagnóstico e ausência de listagem por um prefixo.
Preservar os controles de ausência real, upstream local, erros de leitura, valores vazios,
duas entradas de mescla, ref local indisponível e fetch restrito.

## O que virou incremento

~~~md
| R7 | simplificar e refazer a descoberta da base de `sdd close` para preservar os valores e a coerência do par remoto/ref (achado 1 da r4) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close uses one intact upstream configuration for exact mission selection$' <<< "$o"); n1=$(grep -c '^  ok    close uses the intact upstream when listing across worktrees$' <<< "$o"); n2=$(grep -c '^  ok    close rejects empty configured upstream values$' <<< "$o"); n3=$(grep -c '^  ok    close lists resolved findings with an unmapped upstream across worktrees$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3"` → `0 1 1 1 1` | pending | — |
~~~

- **R6**, `124847e3`, Check `0 1 1 1 1`. As reproduções da r3 de seleção e base ocupada,
  mais o validador `r6-check-reproduction.sh`, retornaram rc 0 no HEAD revisado. As seis
  asserções confirmaram o upstream não mapeado, a lista de resoluções, a ref local ausente,
  a ref local quebrada sem consulta e os dois controles de mapeamento e ausência.
  Registros em `/tmp/sdd-l8b-review-r4.7CsMlc/r6.log`, `close-selection-r4.log` e `close-occupied-r4.log`.
- **F3**, `02948f9c`, Check `0 1 1 1`. `nice -n 10 timeout 40 bash /tmp/sdd-l8b-review-r4.7CsMlc/close-f3.sh`,
  extraído da seção F3 do handoff de QA, retornou rc 0 nos cinco casos. Os três valores
  vazios falharam antes de fetch, PR e Jira. Configuração válida e ausência real preservaram
  seus resultados. Registro em `/tmp/sdd-l8b-review-r4.7CsMlc/f3.log`.

## O que foi refutado

- A falta de um censo citado deixaria incerta a afirmação de zero bugs abertos em
  `30-handoff-qa.md:400`. O censo independente dos campos `Status` em `docs/qa/bugs/`
  retornou seis registros, cinco `verified`, um `fixed` e zero `open` em `0222e3b0` e
  no HEAD revisado. Registro em `/tmp/sdd-l8b-review-r4.7CsMlc/qa-bug-count.log`.
- A ausência de um só campo poderia ainda deixar `main@{upstream}` resolvível de forma
  implícita. Em Git 2.43.0, com só `merge` e um remoto `origin`, com um remoto
  `upstream`, com dois remotos, ou com só `remote`, a resolução retornou rc 128
  com `no upstream configured`. O caso ausente de F3 preserva a abreviação.
- Uma ref excluída por refspec negativo poderia impedir R6. A fixture com
  `^refs/heads/main` buscou explicitamente a base em um fetch, consultou PR 8 e FIX-8
  e chegou ao OID certo. Registro em `/tmp/sdd-l8b-review-r4.7CsMlc/config-values-head.log`.

## Achados fora de escopo

O item **O aceite deixa as medições do PLAN-AUTO com status de rascunho** permanece aberto
em `TODO.md:110`. É a mesma ocorrência do mesmo aceite registrada na r1.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhuma.

**Should Fix (HIGH)**

- R7. Refazer a descoberta da base e medir a seleção e a listagem pela CLI.

**Consider Fixing (MEDIUM/LOW)**

- O quadro PLAN-AUTO permanece no item aberto do backlog.

**Deferred (form)**

- LOW, Documentation, `40-review-r3.md:140`. A referência ao ensaio de `realpath`
  aponta para a linha 143 do handoff de EXEC em `8b3f53ba`. O mesmo trecho foi movido
  para a linha 176 no HEAD. Fixar o SHA na referência tornaria explícita sua origem histórica.
- LOW, Documentation, `40-review-r3.md:141`. As linhas 128 e 230 do handoff de QA
  sustentam o censo em `8b3f53ba`. As duas linhas ficaram vazias no HEAD. A referência
  histórica continua verificável e o censo foi repetido nesta rodada.

**Outside scope (tracker)**

Nenhuma nova ocorrência admissível.

_Custo da rodada. Skill 2.30.6, revisão de código e varredura do delta em linha.
Um verificador gpt-6.1-terra leu 164 unidades com 8 chamadas. Zero agentes por arquivo._
