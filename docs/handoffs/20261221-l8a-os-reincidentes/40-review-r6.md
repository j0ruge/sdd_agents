---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 6
status: done
sessao: 01a2a950-c689-7dd2-8e0e-252d5a9d8740
data: 2026-12-24 15:47
gate: "`SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" tests/run-all.sh` executado no HEAD `ef335a895a088a04f91f547086eec81257711d53`, rc 0 e `suite green` em 23 etapas. Os 23 Checks executados devolveram rc 0 no mesmo HEAD. Árvore limpa durante a medição. Error Handling e Test Coverage ficam em B pelo limite de reconhecimento de blocos antes das cercas de lista em R10. As entradas originais de R9 passaram."
reviewed_head: ef335a895a088a04f91f547086eec81257711d53
---

# Review — rodada r6 — Os reincidentes

## TL;DR

Os 23 Checks e a suíte passaram. O reteste confirmou R9, F5 e F6. A busca legada ainda lê a tabela de exemplo ou perde a tabela real quando uma cerca de lista segue certos blocos. O achado funcional virou R10. O roteiro de reteste desatualizado foi para o `TODO.md`. Error Handling, Test Coverage, Documentation e Overall ficam em B.

## Nota da rodada

A skill `codereview` recebeu `base=3a49e6246b4169075cf461bc4241fbf7633ac126`. O comando
`bin/sdd review-base 20261221-l8a-os-reincidentes` confirmou essa base e os achados da r5.
O intervalo tem 14 commits. A análise abriu 13 arquivos do delta e omitiu o diário de execução
reservado no boot. Leu o handoff da QA e a parte pertinente do handoff de EXEC. O HEAD que a QA
testou foi `c2eb0ac6c61f139e317f42626e82a1ca4337a667`. A diferença funcional entre ele e o HEAD
revisado é vazia. A árvore abriu limpa.

A lista de commits do boot inclui o relatório da r5 (`04678a15`), os encerramentos de R9, F5 e F6
(`d42fefafa`, `87f097cc`, `b7e0e46c`), os retestes e os registros da QA (`1a02b340`, `b00fe8f0`,
`5e82d3f0`, `1691caaa`, `ef335a89`) e o reparo de âncoras `00a33946`. Os commits
`4bdd6a0a` e `cc10ef95` corrigem F5 e F6. O commit `c2eb0ac6` aplica a decisão do dono e
estende a duplicidade a toda linha do relatório. O R9 tem seu próprio commit `064ecafd` na tabela.

`SDD_MUTATION_FIXTURE_ROOT="$PWD" /home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` devolveu rc 0 em `ef335a895a088a04f91f547086eec81257711d53`. A suíte `tests/run-all.sh` executou no mesmo HEAD, com a mesma variável de ambiente, rc 0 e `suite green` em 23 etapas. Saídas em `/tmp/l8a-review-r6.Fsb7NL/checks.log` e `/tmp/l8a-review-r6.Fsb7NL/suite.log`.

Todas as células `done` foram executadas nesta rodada. O checkpoint não declarou insumos
para reúso seletivo. A saída compartilhada por células que executam a mesma sonda se originou
no próprio replay. A suíte foi executada de forma independente. O bloco Codex informou três casos em skip e a etapa de âncoras confirmou 1.076 mutantes aplicáveis.

| Checks | Assertivas consideradas na leitura de risco e no reteste |
|---|---|
| I1 | A fixture distingue checkout literal e vizinho por caminhos e SHAs, com escolha da r10. |
| I2, R2 e R4 | O inventário identifica casos, controles e lacunas. Exige a #533 aberta e distingue texto de resolução de sua menção em código. |
| I3 | Os links e as fixtures apontam para as seções do guia extraído. O controle da r5 removeu um destino e a sonda recusou. |
| I4 | As asserções conferem merges alheios nas duas ordens e a presença dos SHAs de junção no briefing. |
| I5 | Os dois verbos distinguem o aviso de cota de um corpo misto por identidade e mensagem completa. |
| I6 | O PR simulado recusa trecho parcial, local errado e divergência do checkout em relação ao blob publicado. O controle confere o SHA. |
| I7 | As duas asserções executam os blocos renderizados e conferem argumentos de PR, entrada do awk e a missão recebida por `sdd run`. |
| I8 | O teste exige vínculo histórico e ancestralidade antes e depois da retirada. Remover o item sozinho não satisfaz a prova. |
| F1, R1, R3, F2, R5, R6 e F3 | Os Checks do worker distinguem relatório ilegível, pendência real, propostas aplicadas e seleção da checklist fora de exemplos. |
| R7, F4 e R8 | Os Checks distinguem tabela sem separador, sem linhas e com formato inválido, além do controle preenchido. |
| R9, F5 e F6 | Os dois verbos repetiram as asserções das cercas em lista e da duplicidade após marcador ordenado ou não ordenado isolado. |

A correspondência entre os oito riscos e suas asserções preservou o que a r5 conferiu. O delta
acrescentou casos aos sensores de I1, I3, I4, I5, I6 e I7 sem retirar as asserções vinculadas. Os
Checks de I2 e I8 não mudaram. `bash tests/check-checkpoint.sh --risks docs/handoffs/20261221-l8a-os-reincidentes`
deu rc 0. A saída ordenada do sensor está reproduzida abaixo.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R7","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F4","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R8","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R9","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1 1","got":"1 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F5","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F6","head":"ef335a895a088a04f91f547086eec81257711d53","round":6,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

| Status | Arquivos examinados | Ocorrências | Erros |
|---|---:|---:|---:|
| PASS | 13 | 0 | 0 |

A pré-varredura usou regex e Gitleaks sobre as 781 linhas adicionadas do recorte. O diário reservado
ficou fora.

### Cobertura e varredura de código sem uso

| Código | Sondas |
|---|---|
| `bin/sdd` | `tests/check-gates.sh` mede a fase e o diagnóstico. `tests/check-worker.sh` mede o resultado e o SHA do PR simulado. |
| Mutações da checklist | `tests/check-mutation.sh --anchors` verifica aplicação e sintaxe do catálogo na suíte. |

A varredura inline encontrou a definição e as duas chamadas de `checklist_fence_line`.
Os mutadores novos têm uma entrada cada no catálogo, e a grafia antiga saiu da definição e do
catálogo. Nenhum símbolo órfão confirmado no recorte. A varredura de código preexistente ficou fora do delta.

### Sincronização da documentação

O manual e o guia registram a duplicidade por linha. As duas cópias da instrução de DOCS são iguais
byte a byte. O antigo resultado esperado no roteiro de EXEC está no achado 2.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | As duas passagens compartilham o leitor de cercas e a duplicidade usa uma contagem por linha. |
| Type Safety | A | O leitor preserva os registros que os dois verbos consomem para distinguir duplicidade, pendência e tabela válida. |
| Error Handling | B | A busca legada lê uma tabela de exemplo ou perde a tabela real quando o item segue um bloco que o leitor considera parágrafo. |
| Security | A | A varredura do delta teve zero ocorrências. O worker avaliou o blob no SHA publicado e informou esse SHA nas respostas. |
| Performance | A | A duplicidade custa uma passagem linear, independente da profundidade das listas e cercas. A leitura opera em memória. |
| Test Coverage | B | As sondas existentes fecham os casos de R9, F5 e F6. Falta a fronteira de bloco antes de uma lista com cerca nas duas jornadas. |
| Documentation | B | O roteiro de EXEC espera aprovação com a segunda marca em código recuado. |
| **Overall** | **B** | A revisão confirmou as correções dos casos anteriores e reproduziu as variantes da busca legada que viraram R10. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Um bloco tratado como parágrafo faz a busca legada escolher a tabela de exemplo em uma lista ou perder a tabela real. | [Guarda de interrupção](../../../bin/sdd#L2550) e [estado do parágrafo](../../../bin/sdd#L2564) |
| 2 | MEDIUM | O roteiro de EXEC pede aprovação para um relatório com uma segunda marca em código recuado. | [Roteiro de EXEC](20-handoff-exec.md#L286) |

### 1. Cerca em lista logo após outro bloco

Publique o relatório legado abaixo, sem marca. Use o mesmo arquivo na missão Git temporária do runner e no PR simulado #412 criado por `docs_world`. [Fixture do F4 da QA](30-handoff-qa.md#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada)

~~~~md
___
2. ~~~markdown
   | Área | Documento | Status | Evidência |
   |---|---|---|---|
   | Exemplo | README.md | ✅ | Exemplo |
   ~~~

## Drift checklist

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Guia | README.md | pend | Revisão do guia. |
~~~~

Execute `bin/sdd phase 20990300-qa-docs` e `bin/sdd why 20990300-qa-docs DOCS` no checkout da fixture. Confira `bin/sdd-worker pr-ready "$MD" 412` sobre o blob publicado. A tabela real deve manter `DOCS` e provocar rc 1 com `status (pend)` e o SHA do PR. No controle invertido, troque o status do exemplo para `pend` e o da tabela real para `n/a` com justificativa. A fase deve avançar para `PR` e o worker deve imprimir `ready <sha>` com rc 0.

| Variante | `phase` | `why DOCS` | `pr-ready` no PR #412 |
|---|---|---|---|
| Linha temática `___` imediatamente antes de `2. ~~~markdown` | `PR` | `drift checklist complete` | rc 0, `ready 158dc8b4f16dc9f05d3c61e5a065542a5b5ff66f` |
| Título Setext (`Exemplo` e `===`) no lugar de `___` | `PR` | `drift checklist complete` | rc 0, `ready a7c7a6914b6f2a657ab080a5d09abe3638fa7b2d` |
| Comentário HTML de duas linhas seguido de `2.` logo após `-->` | `PR` | `drift checklist complete` | rc 0, `ready d6c62f513b6d0e2ed2cdb23f281c5d9dd6bfad71` |
| Título Setext, `-` isolado na linha seguinte e cerca sem fechamento, recuada dois espaços no item | `DOCS` | `has no drift table the gate can read` | rc 1, `has no readable drift checklist` em `7c12e6e6c0b03974aa74c7b6e40740f118832102` |
| Linha em branco entre `___` e `2.`, tabela real com `pend` | `DOCS` | `Status 'pend'` | rc 1, pendência em `1b12797cca82da0d7df6e37856f13f2ac763b0de` |
| Controle invertido com `___` imediatamente antes de `2.` | `DOCS` | `Status 'pend'` | rc 1, pendência em `88aaa0f33c269548ffebc148183eb9faf7b8407c` |
| Tabela real com `pend` sem exemplo | `DOCS` | `Status 'pend'` | rc 1, pendência em `985fc49afd148039e2ba011f7540164774f479ea` |

Os dois roteiros retornaram rc 1 pelas quatro divergências da matriz inicial. A variante adicional começa com `<!-- comentário` e uma segunda linha `   fim -->`, seguida pelo item `2.`. Cada roteiro retornou rc 1 também nesse recorte. `markdown-it-py` 3.0.0 em modo `commonmark`, com a extensão `table`, separa a linha temática, o título ou o comentário, a lista que contém a cerca e a tabela real. No caso de `-` isolado, a cerca termina com o item. O diagnóstico esperado continua sendo a pendência da tabela real.

O leitor introduzido em R9 trata `___`, `===` e a linha final do comentário HTML como continuação de parágrafo. A guarda de interrupção então desconsidera `2.` e a busca toma a tabela de exemplo. Com o `-` isolado, a mesma classificação impede registrar a margem do item. O delimitador recuado abre uma cerca de nível superior e a tabela real fica fora da busca. A sonda `bin/sdd _docs-proof-input proposals` deu `C|README.md` nas entradas com `___` ou `===` e `N|` no item isolado em cada um dos SHAs `3a49e624`, `064ecafd`, `4bdd6a0a`, `cc10ef95`, `c2eb0ac6` e `ef335a89`. O caso com linha em branco passou de `C|README.md` para `P|pend` em `064ecafd`.

### 2. O roteiro do EXEC conserva um controle antigo

O [roteiro](20-handoff-exec.md#L283) manda confirmar a leitura válida com uma marca extra em código recuado fora de lista. Repeti o caso `duplicate-indented` com uma marca ativa e a segunda quatro espaços à direita. A fase ficou em `DOCS` e `why` citou `has multiple sdd:docs-checklist markers`. O worker devolveu `not-ready docs` e rc 1 com o mesmo diagnóstico no SHA `430e2e1a46e98681664fecc08485e2e5787d350c`. O relatório válido com uma única linha dessa grafia chegou a `PR` e a `ready 57eb299321e624fb59faf87b6336d261db1e4845`. O [reteste da QA](30-handoff-qa.md#f6--marca-duplicada-em-cerca-após-marcador-de-lista-não-ordenada) registra a mesma distinção. A pendência está na instrução de reteste e foi registrada no `TODO.md`.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R10 | #1 | `g=$(bash tests/check-gates.sh) && w=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    DOCS reads the legacy checklist after list fences at block boundaries' <<< "$g"; true) && b=$(grep -Fxc '  ok    pr-ready reads the published legacy checklist after list fences at block boundaries' <<< "$w"; true) && echo "$a $b"` → `1 1` |

## O que virou incremento

- R10 cobre o achado 1. As duas asserções devem medir os casos de linha temática, título Setext,
  comentário HTML, item isolado e controle invertido, com os diagnósticos e o SHA publicado. Preserve os controles
  com linha em branco, sem exemplo, com marca única e com marca duplicada.
- R9 (`064ecafd`) devolveu `1 1 1 1`. A tabela de exemplo após um item de primeiro nível e a
  duplicidade em cerca aninhada foram medidas nos dois verbos. O primeiro achado da r5 fica
  fechado para as entradas originais. R10 cobre a falha do estado de parágrafo antes do item,
  que conserva a nota B em um recorte mais específico.
- F5 (`4bdd6a0a`) devolveu `1 1 1` e F6 (`cc10ef95`) deu `1 1`. A regra de
  `c2eb0ac6` substituiu a contagem por contexto e preservou a recusa dos dois incrementos.
  A duplicidade em cerca aninhada da r5 também continuou recusada.

## O que foi refutado

- Uma segunda marca em código recuado fora de lista ainda libera a prontidão. A reprodução do
  achado 2 obteve o diagnóstico de duplicidade nos dois verbos. O controle com marca única passou.
- Toda cerca iniciada por lista numerada encobre a checklist. Com a linha em branco entre
  `___` e `2.`, o runner e o worker devolveram a pendência real. Essa mesma entrada ainda
  selecionava a tabela de exemplo em `3a49e624`.
- As âncoras deslocadas deixaram a suíte vermelha. `bash tests/check-todo.sh --anchors TODO.md`
  mediu 79 âncoras antes da edição, com zero desvios. As três referências cujo contexto pode
  ficar mais preciso estão em *Deferred (form)*.

## Achados fora de escopo

- A expectativa antiga do controle de duplicidade no handoff de EXEC foi registrada em
  [Comentário e registro](../../../TODO.md#comentário-e-registro).

## Pendências / Decisions for a Human

Nenhuma.

## Boot da próxima fase

O EXEC começa pelo R10 no [checkpoint](checkpoint.md) e pela reprodução do achado 1. Reaproveite
as fixtures do F4 e a matriz do R9. Registre o vermelho no HEAD desta revisão antes da correção.
O controle com um parágrafo real deve continuar respeitando as regras de interrupção de listas.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

Nenhum.

**Consider Fixing (MEDIUM/LOW)**

- R10 mede a escolha da checklist legada nos dois verbos. O roteiro de EXEC desatualizado está no
  arquivo de achados.

**Deferred (form)**

- `TODO.md` na entrada do F3 aponta para a preparação na linha 480 do handoff da QA. A asserção
  está na linha 482. O contexto mantém a âncora dentro da tolerância e o desvio é de localização.
- `TODO.md` na entrada do cadastro de bugs do F1 aponta para a linha 197 no handoff da QA.
  A menção está na linha 199. A consulta da revalidação está nas linhas 43–45. A diferença da
  âncora é de localização.
- `TODO.md` na entrada do guia do worker aponta para a linha 2178 do manual. O link está
  na linha 2187. O sensor encontrou o símbolo no contexto aceito.

**Outside scope (tracker)**

Nenhum outro registro.

_Skill `codereview` 2.30.6 da cópia local versionada pedida no boot. O checkout local do marketplace em
13b6e729 informa 2.30.7. A referência de release não foi verificada nesta sessão. Um agente revisou os testes de contrato e dois verificaram a prosa em
`gpt-6.1-terra`. A sessão completou a checagem dos achados, das evidências e da leitura técnica
do delta e fez a varredura de símbolos inline. Os agentes registraram de 2 a 11 chamadas._
