---
missao: 20261221-l8a-os-reincidentes
fase: REVIEW
rodada: 5
status: done
sessao: 01a2a85d-6c11-7ad0-b898-790cb22635d9
data: 2026-12-24 11:24
gate: "`tests/run-all.sh` executado em `3a49e6246b4169075cf461bc4241fbf7633ac126`, rc 0. `suite green` em 23 etapas. Os 20 Checks executados deram rc 0 no mesmo HEAD. Árvore limpa durante a medição. Error Handling e Test Coverage em B por R9."
reviewed_head: 3a49e6246b4169075cf461bc4241fbf7633ac126
---

# Review — rodada r5 — Os reincidentes

## TL;DR

A rodada integral conferiu o diff da L8a, a junção do merge #643 e o reteste de R7, F4 e R8.
Dois casos de exemplo cercado em lista liberaram DOCS e `pr-ready` indevidamente. Ambos entram em R9.
Error Handling, Test Coverage e Overall ficam em B.

## Nota da rodada

A revisão completa aplicou a skill `codereview` ao diff `166390639d6ac913b233069bc7814589396a142a...3a49e6246b4169075cf461bc4241fbf7633ac126`, desde a base oficial local. A árvore abriu limpa. O escopo incluiu os sensores Bash e Python, o verificador do inventário e as instruções dos agentes. O boot forneceu o resumo da r4.

`git show --remerge-diff 38256810e611c3e2c14520a15ba5932093bd8c6f` mostrou resoluções em `TODO.md` e `tests/health-baseline.txt`. A junção preservou os 79 títulos abertos da união dos dois pais. Os sensores de agendamento que entraram pelo merge são os da base oficial. `bash tests/check-todo.sh --anchors TODO.md` conferiu as 79 âncoras. O sensor de riscos `bash tests/check-checkpoint.sh --risks docs/handoffs/20261221-l8a-os-reincidentes` deu rc 0. Entre o SHA do reteste da QA, `450271b9a510ab686fa3c85b3bbebc74c0120c1c`, e o HEAD revisado, o diff contém o handoff de QA e a inclusão da sua nota de execução.

`/home/joruge/.wt/sdd-runtime-l8a-20261221/tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md --review 20261221-l8a-os-reincidentes` deu rc 0 em `3a49e6246b4169075cf461bc4241fbf7633ac126`. Nenhuma célula declarou reúso seletivo. As 20 células `done` foram executadas. Quando duas células pediram a mesma sonda, o sensor compartilhou a saída produzida nesta execução. A suíte `tests/run-all.sh` rodou de forma independente no mesmo HEAD, rc 0. O log registrou 23 etapas, 159 sondas do worker e 1075 âncoras do catálogo. Três casos nativos de Codex ficaram fora por opt-in.

| Checks executados | Propriedade conferida |
|---|---|
| I1 | Checkouts vizinhos com nomes e SHAs distintos. A r10 no caminho literal vence a r2 e a rodada do vizinho. |
| I2 | O inventário confere a fonte dos 50 casos e 12 controles, evidencia as lacunas e exige a #533 aberta. |
| I3 | Os links ativos alcançam os headings do guia. Retirar um heading na fixture produz a recusa do sensor. |
| I4 | A fixture examina merges alheios nas duas ordens e a entrega do SHA de cada junção no briefing. |
| I5 | Identidade, estado e corpo completo distinguem o aviso de cota de corpo misto nas duas leituras. |
| I6 | O PR simulado recusa aplicação parcial, local errado e divergência entre o checkout e o blob publicado. Confere dois documentos e o SHA do controle aplicado. |
| I7 | Duas asserções executam os blocos renderizados. Uma confere argumentos de PR e leitura do awk. A outra confere a missão que chega a `sdd run`. |
| I8 | A receita exige resolução no item exato, vínculo histórico e ancestralidade. O Check funcional roda antes e depois da retirada. |
| F1, R1, R3, F2, R5, R6, F3 | Cada célula executou seu Check do worker com o controle de relatório aplicado ou com a leitura da tabela marcada. |
| R2, R4 | Cada célula executou o verificador da #533. O item aberto tem uma referência de código e segue sem marca de resolução. |
| R7, F4, R8 | Cada célula devolveu `1 1 1`. As sondas distinguem tabela completa, separador ausente, falta de dados e tabela marcada malformada. |

Os comandos e resultados integrais ficaram em `/tmp/l8a-review-r5.jsBEUuaW`. As linhas de prova abaixo são as do sensor.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I1","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I2","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I3","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I4","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I5","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I6","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I7","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"I8","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F1","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R1","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R2","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R3","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R4","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1","got":"1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F2","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R5","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R6","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F3","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1","got":"1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R7","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"F4","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261221-l8a-os-reincidentes","id":"R8","head":"3a49e6246b4169075cf461bc4241fbf7633ac126","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"1 1 1","got":"1 1 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Detecção de segredos

A pré-varredura da skill aplicou as regras de regex e Gitleaks, com zero ocorrências e zero erros no recorte de 36 arquivos. O recorte omitiu os dois arquivos reservados no boot, as notas históricas desta missão e a íntegra da r4.

### Varredura de código sem uso

A busca de referências por texto conferiu consumidores dos novos leitores, das rotinas do worker, do verificador e das sondas de mutação. Nenhum símbolo introduzido ou órfão confirmado nesta rodada. A busca cobriu os símbolos do diff.

### Sincronização da documentação

O guia preserva os destinos de navegação. O runner e o worker entregam as junções previstas na ADR 0037, e o worker compara os trechos no SHA publicado. O teste I8 executa a receita publicada pelo planner. Os dois desvios de comportamento na gramática documentada da checklist estão nos achados desta rodada.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | Os verbos usam o leitor de checklist em comum e os símbolos novos examinados têm consumidores identificados. |
| Type Safety | A | O worker valida o formato das respostas de review e lê apenas blobs regulares no SHA avaliado. |
| Error Handling | B | Exemplo legado em lista encobre pendência e marca duplicada em cerca aninhada deixa passar a checklist. Ambos ocorrem no runner e no worker. |
| Security | A | A varredura de credenciais ficou limpa e a prova resolve o blob no SHA publicado com caminhos literais. |
| Performance | A | O replay executou o conjunto previsto de Checks e a leitura da prova usa o blob por documento. |
| Test Coverage | B | O F4 e as células anteriores passaram. Faltam as duas combinações de cerca em lista reproduzidas nesta rodada. |
| Documentation | A | O guia, a instrução da DOCS e a ADR descrevem as verificações exigidas. Os desvios observados pedem correção no leitor. |
| **Overall** | **B** | A rodada confirma o progresso da revisão anterior e abre R9 para os dois desvios da checklist. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | MEDIUM | Uma tabela de exemplo em cerca de lista encobre a pendência da checklist legada. | `bin/sdd:2590` |
| 2 | LOW | Uma segunda marca em cerca de lista aninhada passa sem o diagnóstico de duplicidade. | `bin/sdd:2562` |

### 1. Checklist legada encoberta por tabela de exemplo

Na fixture do [F4](30-handoff-qa.md#f4--docs-avança-sem-linhas-de-dados-na-checklist-marcada), use sem marca uma checklist real com a linha `| Guia | README.md | pend | Revisão pendente. |`. Antes do heading da checklist, coloque o exemplo abaixo.

~~~~markdown
- ~~~md
  | Área | Documento | Status | Evidência |
  |---|---|---|---|
  | Exemplo | README.md | ✅ | Exemplo |
  ~~~
~~~~

`bin/sdd phase 20990300-qa-docs` devolveu `PR` e `bin/sdd why 20990300-qa-docs DOCS` disse `drift checklist complete`. No bloco de worker do F4, publicar o mesmo relatório com `docs_world` no PR simulado #412 fez `bin/sdd-worker pr-ready "$MD" "$PRN"` devolver rc 0 e `ready 508741739a5f47caf6c688b0c7cb43fea3127856`. O controle sem o exemplo e o controle com a cerca no nível do documento permaneceram em `DOCS`. O worker devolveu rc 1 com `not-ready docs` e status `pend` em ambos. O relatório legado com ✅ avançou e devolveu o SHA publicado.

A busca legada passa a linha bruta a `fence_line`. A abertura `- ~~~md` fica fora do padrão. O cabeçalho interno tem dois espaços iniciais, entra como tabela elegível e consome a busca. O [manual](../../../docs/pipeline.md#docs--drift-checklist) exige que exemplos cercados sejam ignorados.

### 2. Duplicidade em cerca de lista aninhada

Na variante completa, mantenha a marca ativa imediatamente antes da tabela. Insira o exemplo abaixo antes do heading da checklist. O mesmo relatório alimenta o runner e o blob publicado no PR #412. Os dois roteiros usam apenas Git local e o dublê de `gh`.

~~~~markdown
- Exemplo de preenchimento

  - ~~~md
    <!-- sdd:docs-checklist -->
    ~~~
~~~~

O runner devolveu `PR` com `drift checklist complete`. O worker devolveu rc 0 e `ready 8e23d4245d455fbe7aa752e3e35445e53955a024`. Com a segunda marca em uma cerca de lista de primeiro nível, o runner permaneceu em `DOCS` e o worker devolveu rc 1. Ambos citaram `multiple sdd:docs-checklist markers`, resultado também esperado na lista aninhada. A tabela marcada sem o exemplo permaneceu válida nos dois verbos.

O primeiro leitor acompanha a margem da lista para identificar cercas, mas conta a marca na linha bruta com até três espaços. A linha do exemplo tem quatro espaços absolutos e zero relativos ao item. A instrução da DOCS exige contar uma segunda ocorrência cercada em item de lista. O controle de R8 que ignora a marca em código recuado fora de lista continua aplicável.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R9 | #1 e #2 | Quatro asserções, uma por achado em cada jornada. `tests/check-gates.sh` prova a fase e o diagnóstico. `tests/check-worker.sh` prova a recusa e o SHA no PR simulado. |

## O que virou incremento

- R9 reúne dois casos do leitor de cercas. Para o #1, exija a pendência real com a tabela cercada antes dela e preserve a prontidão do controle completo. Para o #2, exija a recusa com diagnóstico de duplicidade na lista aninhada e preserve o controle com uma única marca. Passe pelos verbos de fase e de prontidão.
- R7 (`1767f1b6`) e F4 (`550a44e7`) fecham, respectivamente, falta de separador e de linhas de dados. Os dois blocos de reprodução F4 da QA passaram nesta rodada. O runner devolveu `PR`, `DOCS`, `DOCS`. O worker conferiu o SHA publicado no controle completo e na variante com barra escapada. Recusou as variantes sem linhas, sem separador, com traço pendente e com tabela partida.
- R8 (`7f52e8a5`) fechou a forma da tabela selecionada. Seu Check deu `1 1 1`. R5 (`f2eefe97`), R6 (`429a8a1e`) e F3 (`46973e63`) passaram nas suas células. R9 trata a seleção da tabela e a contagem de marcas em cercas de lista. A nota de Error Handling permanece B por esses casos distintos.
  A sonda `_docs-proof-input proposals` no leitor de `124b33ec`, anterior ao R8, e no HEAD atual
  devolveu `C|README.md` nos dois casos novos. Com a marca duplicada em lista de primeiro nível,
  a saída avançou de `N|` para o diagnóstico específico `M|has multiple sdd:docs-checklist markers`.

## O que foi refutado

- A falta de separador continua liberando DOCS ou `pr-ready`. No reteste independente do F4, a variante deu `DOCS` com checklist ilegível e rc 1 no worker. A tabela completa avançou e devolveu o SHA publicado.
- Qualquer cerca anterior ao relatório legado encobre a checklist. O controle com a mesma tabela de exemplo em cerca de nível superior preservou `pend` nos dois verbos. A reprodução depende da cerca iniciada no item da lista.

## Achados fora de escopo

Nenhum registro novo nesta rodada.

## Pendências / Decisions for a Human

Nenhuma.

## Boot da próxima fase

O EXEC começa por R9 no [checkpoint](checkpoint.md) e pelos dois relatórios da seção de achados.
Reaproveite a fixture do F4 e preserve os controles do leitor nos dois verbos. Registre o vermelho no HEAD revisado antes da correção.

### Recommended Actions

- **Correção requerida** — R9, com as quatro asserções do checkpoint e os controles válidos.
- **Deferred (form)** — nenhum.

Skill `codereview` 2.30.6, carregada da cópia versionada local. Comparação com o commit publicado indisponível nesta sessão. Dois agentes de análise por arquivo em `gpt-6.1-terra` revisaram seis recortes e um agente no mesmo modelo executou a varredura. A consolidação, as reproduções e a nota ficaram nesta sessão.
