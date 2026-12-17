---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: REVIEW
rodada: 1
status: done
sessao: 01a22dd4-8829-7461-ab47-cda5b95f68be
data: 2026-11-30 16:21
gate: 'Em 004c06c65290ca024722ce0aea6e48466f2b663d, bash tests/run-all.sh retornou rc 0 (21 etapas, suite green) e bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md retornou rc 0 (8/8 Checks). Árvore limpa durante a medição. A nota B e R1–R2 pendentes devolvem a missão à EXEC.'
reviewed_head: 004c06c65290ca024722ce0aea6e48466f2b663d
---

# Review — rodada r1 — O runner, as notas, o plano e o turno

## TL;DR

Rodada FULL sobre 21 commits do L5c, de `8419a3ec` a `004c06c6`. Suíte e oito Checks verdes.
Quatro achados confirmados, um HIGH e três MEDIUM. A rodada tem nota B e entrega `R1` e `R2` para a EXEC.
Nenhum arquivo de código foi alterado.

## Nota da rodada

### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | B | A nova guarda do publisher prova a integridade da árvore, mas ainda não confirma que a ref é a da missão. |
| Type Safety | A | O inventário conserva caminhos literais delimitados por NUL e a projeção valida os dois objetos como commits. |
| Error Handling | B | Um Git aceito pela verificação de capacidade só revela na publicação que não consegue projetar a mescla. |
| Security | A | Regex e gitleaks não localizaram credenciais no escopo varrido. A projeção lê blobs regulares sem filtros de checkout. |
| Performance | A | A projeção do par revisado materializou uma árvore de 653 entradas em 2,34 s em Git 2.43.0. |
| Test Coverage | B | Os oito Checks estão verdes, mas não distinguem Git sem projeção, branch de outra missão ou rascunho novo sem a versão. |
| Documentation | B | O README ainda afirma que as demais operações mantêm os requisitos de Git, mas a publicação passou a exigir o modo de mescla do Git 2.38. |
| **Overall** | **B** | Quatro achados confirmados. O diagnóstico tardio de Git fica isolado em R1 e os três reparos menores ficam em R2. |

## Achados da rodada

| # | Severidade | Achado | Onde |
|---|---|---|---|
| 1 | HIGH | O Git pode passar na verificação de capacidade sem suportar a projeção obrigatória no publisher. | `bin/sdd:7588`, `tests/check-todo.sh:3254`, `README.md:293` |
| 2 | MEDIUM | A sequência de publicação aceita uma branch não-base mesmo quando não é a branch da missão. | `agents/sdd-publisher.md:54`, espelho em `.claude/agents/sdd-publisher.md` |
| 3 | MEDIUM | O relay materializa um novo plano sem a versão de vínculo e o trata como legado. | `bin/sdd-plan-codex:248`, `tests/check-checkpoint.sh:1683` |
| 4 | MEDIUM | O piso de 32 permite que duas asserções do contrato de REVIEW desapareçam sem sinal. | `tests/check-templates.sh:889` |

1. **Git sem projeção.** As notas do Git 2.38.0 registram o novo modo de `merge-tree`. Num fixture local, comparei `bin/sdd preflight` com Git 2.43.0 e com um substituto que preserva `rev-parse --path-format` e simula a falta de `--write-tree`. Os dois imprimiram `ok git speaks --path-format (2.31+)`, sem diagnóstico da capacidade de projeção. O rc geral foi 1 nos dois por dependências externas simuladas, portanto só a linha de Git foi comparada. Com o substituto, o medidor do I3 parou em rc interno 129 e rc externo 1 para o mesmo par que passa em 2.43.0. A parada segura funcionou, mas a incompatibilidade de Git só aparece depois das fases que antecedem a publicação.
2. **Identidade da branch.** Extraí a sequência real do chapéu e executei em dois repositórios descartáveis, com base local e `push` substituído por registro de argumentos. A branch `mission` deu rc 0 e destino `refs/heads/mission`. Com `other`, o esperado era `status: blocked` e zero pedidos de envio. Obtive rc 0 e destino `refs/heads/other`. Nenhum envio real foi executado. O runner normalmente posiciona a branch correta, mas o procedimento também é executado pelo worker e a própria guarda diz conferir a branch da missão.
3. **Versão no relay.** Passei a `materialize` o mesmo rascunho válido com Check e vínculo `I1`, primeiro com `risk_links: v1` e depois sem a chave. O primeiro materializou como esperado. O segundo também criou o diretório, embora seja um rascunho novo e o chapéu mande manter a chave do template. A compatibilidade continua necessária para missões já materializadas, não para a entrada nova do relay.
4. **Catraca de 32.** O sensor original anunciou 34 asserções. Em cópia descartável, suprimi só duas chamadas que medem o contrato de suficiência da mitigação. `bash tests/check-templates.sh` anunciou 32 asserções, `template contract intact` e rc 0. As funções e as outras asserções ficaram iguais. É um achado de redundância do sensor, sem efeito isolado na nota.

## Incrementos de conserto (R<n>)

| R<n> | Achado | Check escrito no checkpoint |
|---|---|---|
| R1 | Achado 1 | `o=$(bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    preflight detects missing merge-tree write-tree before publication$' <<< "$o"); p=$(bash tests/check-templates.sh 2>&1); s=$?; b=$(grep -c '^  ok    publisher verifies the projected todo before each push$' <<< "$p"); echo "$r $a $s $b"` → `0 1 0 1` |
| R2 | Achados 2–4 | `o=$(bash tests/check-templates.sh 2>&1); r=$?; a=$(grep -c '^  ok    publisher refuses an unexpected branch before push$' <<< "$o"); b=$(grep -c '^  ok    review template floor notices missing assertions$' <<< "$o"); p=$(python3 tests/check-codex-planner.py PlannerTest.test_new_draft_requires_risk_link_version 2>&1); s=$?; c=0; [[ "$p" == *"Ran 1 test in "* && "$p"$'\n' == *$'\nOK\n'* ]] && c=1; echo "$r $a $b $s $c"` → `0 1 1 0 1` |

## O que virou incremento

- **R1 — achado 1.** Provar no preflight a diferença entre Git com e sem a capacidade efetivamente usada na publicação e conservar o controle positivo do publisher. O diagnóstico deve chegar antes da execução da missão, sem dispensar a medição nem autorizar envio sem prova.
- **R2 — achados 2 a 4.** Exigir a branch efetiva da missão, com controle na branch correta e zero pedidos de envio na incorreta. Exigir a versão em novos rascunhos antes da materialização, mantendo a leitura legada em PLAN. Fazer a remoção das duas asserções ficar vermelha no sensor, sem confundir com o resultado da asserção suprimida.

## O que foi refutado

- A hipótese de que `--green` devesse reprovar só pelo rc do comando não se aplica ao contrato. O selftest confirma a comparação de stdout normalizado, inclusive com rc 7, e o Check de cada entrega imprime explicitamente o rc da suíte. Não houve divergência no HEAD avaliado.
- A recusa a `\|` na mitigação não contradiz o formato. Um fixture com quatro células e pipe escapado recebeu `expected four risk columns with a link`, e `templates/plano.md` proíbe pipes nas células e mantém comandos no checkpoint. O mesmo fixture sem o pipe materializou.
- O procedimento do worker Codex não constitui outra rota sem a prova. O ato `pr` de `commands/sdd-worker.md:491` manda seguir o chapéu de publisher. O achado 2 trata a guarda no procedimento compartilhado, não o despacho do worker.
- O corte de `--projected-merge` em Git sem o modo novo não autoriza publicação. O rc não zero encerra a sequência em `status: blocked`. O achado 1 trata o momento do diagnóstico, não pede relaxar a guarda.

## Achados fora de escopo

Nenhum achado novo fora do escopo ou exclusivamente de prosa. Não houve alteração em `TODO.md` nem na catraca.

## Pendências / Decisions for a Human

Nenhuma.

## Evidências e cobertura

- `git rev-parse HEAD` → `004c06c65290ca024722ce0aea6e48466f2b663d`. A revisão comparou o diff com a base `8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0`, ancestral do HEAD. Examinou o diff de 38 dos 40 arquivos mudados, usando o resumo de QA entregue no boot e apenas a cauda de notas fornecida no prompt. Não abriu o relatório de QA nem o arquivo de notas.
- `bash tests/run-all.sh` → rc 0, `suite green`, 21 etapas no HEAD revisado. `bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md` → rc 0 e `8 done Check(s), every one green` no mesmo SHA, após inspeção das oito células. Nenhum R ainda existia na medição.
- `bash tests/check-todo.sh --count TODO.md` → 70, igual a `todo-findings 70`. `bash tests/check-todo.sh --anchors TODO.md` → 70 medidas e zero fora do alvo. A comparação foi feita na árvore revisada, não estima o número depois do merge.
- `bash tests/check-todo.sh --projected-merge 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0 004c06c65290ca024722ce0aea6e48466f2b663d TODO.md` → rc 0, sem número aberto repetido, 70 âncoras medidas e zero fora do alvo. O teste do publisher usa remoto descartável e substitui o envio por uma testemunha.

| Vínculo | Resultado observado | Mitigação efetivamente coberta |
|---|---|---|
| I1 · `bceac57a` | `0 1` | Rodada commitada, fronteira e critérios obrigatórios confrontados nos dois leitores. A distinção entre nota ausente e árvore suja já tinha o controle `f7b8071` no L5b. São dois achados do plano. |
| I2 · `7862a9cf` | `0 1` | Divergência nomeada com esperado, saída e rc. A releitura ignora o Check `pending` e mede os outros concluídos. |
| I3 · `8016c436` | `0 1` | A prova na árvore projetada distingue âncora deslocada, número repetido, árvore saudável e conflito. |
| I4 · `af9bb52f` | `0 1` | Fetch, medição e pedido do SHA medido nos caminhos de publicação. O teste para sem pedir envio no fetch falho e na âncora inválida. Os achados 1 e 2 complementam esse Check. |
| I5 · `59d02c78` | `0 1` | A recusa lista caminhos staged, excluídos e não rastreados antes da aprovação. Provas com confirmação, EOF e mudança observada após checkout. |
| I6 · `6ca59ad5` | `0 1` | Vínculo exato, adiamento e formato legado exercitados. Os vínculos deste plano foram lidos pelos efeitos, não só pelo ID. Os achados 3 e 4 cobrem lacunas na entrada nova e na prova do chapéu. |
| I7 · `1b6f504b` | `0 1 1` | Nove blocos, inclusive KAIZEN, medidos por duas asserções independentes. São dois achados do plano. |
| I8 · `5b0c3385` | `0 1` | Sonda lista as formas separada, combinada, parcial e ausente. Cache sem instalação não equivale a capacidade e a escolha final usa a lista da sessão. |

Todos os oito SHAs das entregas e `f7b8071` passaram em `git merge-base --is-ancestor <SHA> HEAD`. A revisão não executou `sdd health` nem publicou externamente.

### Secrets Detection

| Status | Escopo | Resultado |
|---|---|---|
| PASS | 38 arquivos e 1.756 linhas adicionadas, sem os dois artefatos cujo conteúdo integral ficou fora do boot | Regex e gitleaks, zero achados e zero erros |

### Qualidade e comportamento

O inventário de aprovação preserva os caminhos literais e recusa inventário parcial. A medição de publicação falha fechada, mas falta antecipar o diagnóstico de capacidade e conferir a identidade da branch. Não há interface visual neste diff.

### Cobertura de testes

| Ponto de entrada | Testes atualizados | Limite observado |
|---|---|---|
| `bin/sdd` | `tests/check-gates.sh`, `tests/check-preflight.sh` e `tests/check-dry-run.sh` | O preflight ainda não mede a capacidade de projeção do Git. |
| `bin/sdd-worker` | `tests/check-worker.sh` | Prova de paridade dos leitores em fixture. |
| `bin/sdd-plan-codex` | `tests/check-codex-planner.py` | A versão ausente ainda não tem sensor. |

Os três pontos de entrada têm testes atualizados. Os scripts de teste que são sensores do kit foram analisados como código.

### Sincronização da documentação

- ADR 0028 e `docs/pipeline.md` descrevem o par projetado, a prova na REVIEW e a parada antes do envio. O requisito de Git do publisher ainda precisa acompanhar a capacidade do achado 1.
- O plano e o handoff de EXEC ligam os oito incrementos às provas nominais. Não foram acrescentados endpoints nem interfaces de usuário.

### Código morto e limpeza

A varredura por referências não encontrou símbolo introduzido ou órfão no diff. Não houve varredura de dívida anterior.

### Recommended Actions

- **Must Fix (CRITICAL)** — nenhum.
- **Should Fix (HIGH)** — executar R1 e verificar o preflight com as duas capacidades.
- **Consider Fixing (MEDIUM/LOW)** — executar R2 com as três provas nominais.
- **Deferred (form)** — nenhum.

_Cost footprint — codereview v2.30.1 do caminho solicitado, registro do plugin em v2.30.2, sete agentes por arquivo e uma varredura (gpt-6.1-terra), zero verificadores delta, 16 leituras integrais informadas pelos agentes e 3–18 chamadas por agente._
