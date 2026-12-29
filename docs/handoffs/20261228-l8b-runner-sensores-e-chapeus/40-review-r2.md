---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: REVIEW
rodada: 2
status: done
sessao: 01a2beeb-6d26-7901-b4ba-982d3dd62bf6
data: 2026-12-28 20:32
gate: "Em a67731342713e5f85a08e79df01d8b18a6d860ca, árvore limpa, TEST_CMD `tests/run-all.sh` executado por `nice -n 10 bash -c 'tests/run-all.sh'`, rc 0 e suite green em 23 etapas. Saída em /tmp/sdd-l8b-review-r2.TQKjhB/suite.log. `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` executou dez Checks, rc 0. Saída em /tmp/sdd-l8b-review-r2.TQKjhB/checks.log. Nota B. R4 trata erro na leitura do upstream que ainda seleciona a missão vizinha. R5 trata a perda de uma cadeia interna que o baseline aceita como herdada."
reviewed_head: a67731342713e5f85a08e79df01d8b18a6d860ca
---

# Review — rodada r2 — Runner, sensores e chapéus

## TL;DR

O delta confirma os quatro consertos da r1 nos cenários originais. Dois casos ainda reprovam. Uma falha de configuração do Git faz o fechamento consultar a missão vizinha. A remoção de uma cadeia interna de 41 links passa como violação herdada. Os achados viraram R4 e R5. A suíte e os dez Checks executados passaram.

## Nota da rodada

### Escopo e medições

- Aplicação de `codereview:codereview base=3cc28870b2376cc364e49fb258078717b8359788`, com Bash genérico, no delta até `a67731342713e5f85a08e79df01d8b18a6d860ca`. Quatro arquivos de código e sensores, cinco arquivos de prosa encaminhados à verificação e três artefatos consumidos por sensores ou gates conferidos nesta sessão. O histórico de notas append-only ficou fora do escopo de leitura.
- Os commits sem linha R concluída foram conferidos. `b116081b` registra a r1 e sua entrada no backlog. `37527847`, `14f3959a` e `35156121` registram as provas e o fechamento de R1 a R3. `a6773134` acrescenta a revalidação da QA. As mudanças de comportamento vêm de `6efc78ae`, `438d8adc` e `4a00847a`. A QA avaliou `35156121`, e o delta posterior alterou apenas artefatos. O replay desta rodada mede o SHA completo em `reviewed_head`.
- `nice -n 10 /home/joruge/.wt/sdd-runtime-l8b/tests/check-checkpoint.sh --green docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/checkpoint.md --review 20261228-l8b-runner-sensores-e-chapeus` retornou rc 0 em `a67731342713e5f85a08e79df01d8b18a6d860ca`. A seção de insumos não declara opt-in. Os comandos usam fixtures Git, stubs e o ambiente efetivo. Todos os Checks foram executados, com saída em `/tmp/sdd-l8b-review-r2.TQKjhB/checks.log`.
- `nice -n 10 bash -c 'tests/run-all.sh'` retornou rc 0 e `suite green` em 23 etapas em `a67731342713e5f85a08e79df01d8b18a6d860ca`. O recibo verde da QA pertence a outro SHA. Saída em `/tmp/sdd-l8b-review-r2.TQKjhB/suite.log`.
- O leitor de riscos retornou rc 0. O sensor de âncoras mediu 36 no alvo e zero fora. O sensor de resoluções encontrou os mesmos 13 itens registrados pela EXEC e conferidos pela QA.

| Check | Decisão | Saída | Prova executada |
|---|---|---|---|
| I1 | Executado | `0 1` | Deslocamento, exclusão, símbolo removido, vínculo de resolução e objetos históricos ilegíveis. |
| I2 | Executado | `0 1` | Descarte simples e ordenado permitido. Ordem inversa, captura mesclada e segunda mescla recusadas. |
| I3 | Executado | `0 1 0 1` | Evidência de retomada vinculada à missão e ao engine. Worker recusa aviso indevido. Suíte vermelha remanescente reprova. |
| I4 | Executado | `0 1` | Dois ADRs aceitos em conjunto. Vínculo errado, escopo indevido, âncora de status e conjunto incompleto recusados. |
| I5 | Executado | `0 1` | Duas provas de integração com base ocupada. Preservação dos checkouts e recusa de fetch falho. |
| I6 | Executado | `0 1 0 1` | Mesmos IDs de fixes concluídos nos três boots. Aviso de terceiros no limiar e na ausência de histórico, com rc preservado. |
| F1 | Executado | `0 1 1` | O fechamento consulta só o PR exato e avança até o tip da base buscada. Preserva a jornada com base ocupada. |
| R1 | Executado | `0 1 1 1` | Fetch falho, árvore ilegível e PR exato inválido recusados. Os controles de missão exata e base ocupada continuam verdes. |
| R2 | Executado | `0 1 1 1` | Fetch concorrente troca os resultados compartilhados. PR e avanço seguem o OID da própria chamada. |
| R3 | Executado | `0 1 0 1` | Perda de link interno detectada e aceite com barra validado para dois ADRs. |

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I1","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I2","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I3","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I4","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I5","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"I6","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"F1","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R1","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R2","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 1","got":"0 1 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261228-l8b-runner-sensores-e-chapeus","id":"R3","head":"a67731342713e5f85a08e79df01d8b18a6d860ca","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Riscos do plano

- I1, linhas 304–305. O Check distingue a leitura histórica ilegível de um alvo ausente, mede cada árvore pelo objeto correspondente e mantém a exigência de âncora válida para itens com marcador. R3 cobre cadeias curtas. R5 exige o caso em que o limite da leitura histórica oculta a perda de um alvo que o working tree mede como válido.
- I2, linhas 306–307. O Check exige recusa da ordem inversa mesmo com descarte válido na mesma célula. O autor do Check fornece a saída sem cor e distingue IDs. A amostra da r1 mediu a diferença entre quatro marcas e dois IDs, além da ausência de correspondências com o prefixo ANSI.
- I3, linhas 308–311. Os sensores medem branch, identidade e diário da missão, além do aviso associado à cópia efetivamente usada. Os controles da QA preservaram os 36 arquivos, mostraram os caminhos no boot e recusaram a árvore suja na rota de revisão. O cenário com a segunda falha retornou vermelho depois do último fix.
- I4, linha 312. Os controles observam HEAD, índice e blobs antes do aceite. A mesma bateria exercita a grafia com barra em R3 e o aceite conjunto com os dois inventários permitidos.
- I5, linha 313. Os Checks vinculam duas provas ao objeto buscado e recusam lista de base em cache após fetch falho. R1 protege o fetch e o exame da árvore. R2 prova a estabilidade do OID frente a outro fetch. R4 exige que uma leitura ilegível da configuração impeça a consulta antes mesmo do fetch.
- I6, linhas 314–317. Os Checks medem IDs concluídos e distintos nos três boots, limiar de 30 dias, ausência de histórico, renovação comprovada e rc preservado. A confirmação do hunk nos commits é feita antes de abrir a linha. Os ensaios de instrução previstos no plano têm provas próprias. A QA conferiu os dois perfis de loopback pelo adaptador simulado e o gate final continua obrigatório. A r1 registrou a fixture de sabotagem sintética, a leitura independente e os três veredictos da célula de QA.

### Secrets Detection

**Status** PASS. `regex` e `gitleaks` examinaram 12 arquivos e 504 linhas adicionadas, com zero ocorrências e zero erros.

### Cobertura e documentação

- `tests/check-gates.sh` cobre o delta de `bin/sdd` no aceite e no fechamento. `tests/check-todo.sh` executa os próprios controles históricos. A etapa de âncoras de mutação exercita as duas mudanças em `tests/check-mutation.sh`. Os Checks verdes cobrem as regressões específicas da r1. As duas novas reproduções explicam as lacunas.
- `docs/pipeline.md` documenta a recusa de lookup inconclusivo. R4 exige o cumprimento desse contrato para a consulta à configuração do upstream. `docs/finding-prs.md` descreve a resolução de links dentro do commit. R5 exige a paridade com as âncoras válidas no working tree. A divergência do quadro PLAN-AUTO continua registrada no backlog.

### Código sem uso

A varredura dos símbolos introduzidos ou órfãos encontrou chamadas para `historical_tree_entry`, `historical_anchor_oid` e `close_stale_run`. `close_fetch_base` conserva três consumidores. A busca da grafia antiga não encontrou referência ativa a `close_find_fetched_mission` nem ao antigo cabeçalho de `close_fetch_base` nos mutantes. A varredura usou busca por referência e ficou no delta.

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A seleção ainda colapsa erro de leitura e ausência de upstream. O sensor histórico aplica um limite diferente do working tree. |
| Type Safety | A | A revisão confirmou o uso de IDs validados, inventários de ADR, OIDs e modos de objeto Git nas interfaces do delta. |
| Error Handling | B | Uma leitura fatal da configuração chega à decisão de ausência e permite consultar a missão vizinha. |
| Security | B | O controle com stubs confirmou consultas ao PR e ao ticket fora do escopo solicitado. A varredura de credenciais passou. |
| Performance | A | O fetch tem prazo de 30 s. A medição do backlog contra main completou em 0,69 s no checkout. A missão mantém a suíte completa no gate final de EXEC. |
| Test Coverage | B | Os quatro casos da r1 passaram novamente. As fixtures mostram duas classes de entrada ainda ausentes nas asserções permanentes. |
| Documentation | B | O quadro de PLAN-AUTO conserva a divergência registrada pela r1 após o aceite. |
| **Overall** | **B** | Duas correções anteriores retiraram falhas da seleção e do OID. Falhas distintas de configuração e profundidade de links ainda exigem R4 e R5. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | Falha na leitura da configuração do upstream seleciona a missão vizinha. | `bin/sdd:15360`, `bin/sdd:15234` |
| 2 | MEDIUM | A perda de cadeia interna válida acima de 40 links aparece como violação herdada. | `tests/check-todo.sh:3286`, `tests/check-todo.sh:3372` |
| 3 | MEDIUM | O quadro PLAN-AUTO conserva estados do rascunho após a materialização das provas e o aceite. Achado 5 da r1, em aberto no backlog. | `00-missao.md:66`, `00-missao.md:71` |

**1.** `nice -n 10 timeout 60 bash /tmp/sdd-l8b-review-r2.TQKjhB/close-upstream-jira.sh /tmp/sdd-l8b-review-r2.TQKjhB` usou um remoto local e stubs de PR e Jira. O clone atrasado continha só a vizinha, e o remoto tinha a missão exata. Na leitura de `branch.main.merge`, o wrapper executou o Git real sobre uma configuração inválida e propagou rc 128. O fechamento retornou rc 0, consultou `pull/7` e `FIX-7` e preservou o HEAD. O controle com upstream configurado consultou só `pull/8` e `FIX-8` e avançou a base. O controle sem upstream teve rc 1 da consulta de configuração e permitiu a abreviação local. Para o erro de leitura, o esperado é rc 1 do fechamento, diagnóstico de consulta inconclusiva, zero chamadas a PR e Jira e HEAD preservado. Saída em `/tmp/sdd-l8b-review-r2.TQKjhB/close-upstream-jira.log`.

F1 e R1 compartilham a classificação da evidência que autoriza escolher a missão exata ou cair na abreviação. F1 corrigiu a precedência sobre a vizinha. R1 passou a recusar fetch ou árvore inconclusivos. O estado que falta é a falha ao descobrir o upstream. O código do delta recebe o status de upstream ausente mesmo quando a leitura falha com rc 128. Os controles originais passaram e a nova entrada falha antes do fetch. R4 pede um único redesenho da seleção que preserve as provas anteriores e distinga ausência comprovada de erro na configuração.

**2.** `nice -n 10 timeout 45 bash /tmp/sdd-l8b-review-r2.TQKjhB/anchor-depth.sh /tmp/sdd-l8b-review-r2.TQKjhB` criou duas árvores Git, com 40 e 41 links relativos acíclicos até um arquivo regular. GNU `realpath` 9.4 aceitou ambas pelo `--anchors`, com `1 measured, 0 off target`. Com cada cadeia intacta, o baseline retornou rc 0 e zero violações. Após mover só o link ancorado, com 40 links o baseline retornou rc 1 e uma violação nova. Com 41 retornou rc 0, zero novas e uma herdada. O limite fixo retorna alvo ausente apenas na medição histórica. O esperado é uma violação nova e zero herdadas nos dois casos. Saída em `/tmp/sdd-l8b-review-r2.TQKjhB/anchor-depth.log`.

**3.** A divergência entre `00-missao.md` e o extrato de aceite segue aberta nos arquivos revisados pela r1. Os commits intermediários registram execução e QA, sem modificar o quadro. A origem e a disposição seguem no item já registrado no backlog.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R4 | simplificar e refazer a seleção de missão no `sdd close` diante de configuração ilegível (achado 1 da r2) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close rejects an inconclusive upstream configuration lookup$' <<< "$o"); n1=$(grep -c '^  ok    close rejects the neighboring mission after a failed exact fetch$' <<< "$o"); n2=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); n3=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); n4=$(grep -c '^  ok    close uses the base fetched by this invocation with competing fetches$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3 $n4"` → `0 1 1 1 1 1` |
| R5 | Medir a perda de âncora com cadeia interna de links acima de 40 saltos (achado 2 da r2) | `o=$(bash tests/check-todo.sh 2>&1); r=$?; n0=$(grep -c '^  ok    anchors detect the removal of a valid deep internal symlink chain$' <<< "$o"); n1=$(grep -c '^  ok    anchors detect the removal of a valid internal symlink$' <<< "$o"); echo "$r $n0 $n1"` → `0 1 1` |

R4 precisa provar a recusa de erro na leitura de upstream, com zero consultas indevidas, e preservar os controles de F1, I5, R1 e R2. R5 precisa provar validade da cadeia longa intacta e perda nova após remoção, conservando os controles para alvo externo, ciclo e blob ilegível.

## O que virou incremento

~~~md
| R4 | simplificar e refazer a seleção de missão no `sdd close` diante de configuração ilegível (achado 1 da r2) | `o=$(bash tests/check-gates.sh 2>&1); r=$?; n0=$(grep -c '^  ok    close rejects an inconclusive upstream configuration lookup$' <<< "$o"); n1=$(grep -c '^  ok    close rejects the neighboring mission after a failed exact fetch$' <<< "$o"); n2=$(grep -c '^  ok    close resolves the exact fetched mission before local abbreviations$' <<< "$o"); n3=$(grep -c '^  ok    close reads the fetched base across worktrees$' <<< "$o"); n4=$(grep -c '^  ok    close uses the base fetched by this invocation with competing fetches$' <<< "$o"); echo "$r $n0 $n1 $n2 $n3 $n4"` → `0 1 1 1 1 1` | pending | — |
| R5 | Medir a perda de âncora com cadeia interna de links acima de 40 saltos (achado 2 da r2) | `o=$(bash tests/check-todo.sh 2>&1); r=$?; n0=$(grep -c '^  ok    anchors detect the removal of a valid deep internal symlink chain$' <<< "$o"); n1=$(grep -c '^  ok    anchors detect the removal of a valid internal symlink$' <<< "$o"); echo "$r $n0 $n1"` → `0 1 1` | pending | — |
~~~

- **F1**, `dd5c0593`, permanece verde. O Check `0 1 1` confirma precedência da missão exata e fechamento com base ocupada.
- **Achado 1 da r1**, `6efc78ae`, confirmado em R1. Check `0 1 1 1`. Fetch falho retorna rc 1 sem consulta ao PR ou Jira da vizinha. O achado 1 da r2 ocorre na configuração, antes do fetch.
- **Achado 2 da r1**, `438d8adc`, confirmado em R2. Check `0 1 1 1`. O concorrente altera `FETCH_HEAD` e a ref de acompanhamento. O fechamento consulta `pull/8`, avança ao OID original e limpa a ref temporária.
- **Achados 3 e 4 da r1**, `4a00847a`, confirmados em R3. Check `0 1 0 1`. A perda do link curto aparece como nova. O aceite com barra aprova dois ADRs no mesmo commit. R5 mede outra condição de validade histórica.

O avanço de C para B em Overall acompanha a confirmação dos quatro retestes da r1. Os dois vermelhos da r2 têm entradas reproduzíveis fora das matrizes originais.

## O que foi refutado

- **A sabotagem do EXEC carece de evidência.** `/tmp/sdd-r3.HO7w3n/retest-mutations.log` contém os dois controles com rc 0 e os resultados distintos das alterações funcionais. Ao ignorar o destino do link, a perda voltou a ser herdada. Ao restaurar o caminho antigo de aceite, caiu a asserção da grafia com barra. Os logs dos controles registram as marcas verdes correspondentes. Isso sustenta `20-handoff-exec.md:58`.
- **A contagem de âncoras da QA carece de evidência.** O log de suíte citado no `gate:` da QA, `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-195240-rzceId.log:3917`, registra `anchors: all 1080 mutants still apply and leave valid code`. A frase em `30-handoff-qa.md:167` descreve a validação de âncoras. A rodada integral de mutação segue programada para o fim da campanha.
- **Uma entrada exata sem handoff utilizável pode cair na missão vizinha.** O controle com entrada regular no nome canônico retornou rc 1, diagnosticou a falta de `pr_url` e registrou zero consultas. O caso com handoff inválido em diretório também é medido no sensor de gates. Saída em `/tmp/sdd-l8b-review-r2.TQKjhB/close-upstream-jira.log`.

## Achados fora de escopo

O item **O aceite deixa as medições do PLAN-AUTO com status de rascunho** permanece aberto no `TODO.md`, em *Comentário e registro*. Esta rodada confirmou a disposição da r1 dentro da mesma missão.

## Pendências / Decisions for a Human

Nenhuma.

### Recommended Actions

**Must Fix (CRITICAL)**

Nenhum.

**Should Fix (HIGH)**

- R4, preservar os controles de seleção e adicionar a recusa de erro ao ler a configuração do upstream.

**Consider Fixing (MEDIUM/LOW)**

- R5, cobrar simetria do sensor com uma cadeia interna válida acima de 40 links.
- Manter o quadro PLAN-AUTO no item já aberto do backlog.

**Deferred (form)**

Nenhum novo.

**Outside scope (tracker)**

O verificador não registrou ocorrências adicionais.

_Custo da rodada — skill 2.30.6 em `/home/joruge/.codex/skill-versions/codereview/2.30.6`, versão pedida no ambiente. A cópia local do marketplace em `8485da1` declara 2.30.7. Dois agentes de código, um verificador e uma varredura, todos gpt-6.1-terra. Trailers de 7, 7, 13 e 6 chamadas. O verificador leu 54 unidades. A varredura usou Git e busca textual._
