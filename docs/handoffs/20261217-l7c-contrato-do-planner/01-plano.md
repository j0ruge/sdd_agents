---
missao: 20261217-l7c-contrato-do-planner
data: 2026-12-17
---

# Plano — Contrato do planner

## Contexto verificado (não re-descobrir)

Comandos relativos partem da raiz do worktree. As medições abaixo são da base inicial.

- `git rev-parse HEAD` → `56a66441fbd52df327804c5d5066bb7a0bffa9f3`. `git branch --show-current` → `codex/l7c-contrato-do-planner`. `git status --porcelain=v1` → saída vazia. `git rev-parse origin/main` → o mesmo SHA na consulta local.
- A fila autorizadora é a do checkout principal. `rg -n '^#### L7[cd]' /home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → início de L7c na linha 310 e de L7d na 321. `git -C /home/joruge/repos/sdd_agents hash-object docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → `c1fb4449a3731821ea8683ceb13a052c7739cdbd`. `git -C /home/joruge/repos/sdd_agents merge-base --is-ancestor 56a66441fbd52df327804c5d5066bb7a0bffa9f3 refs/heads/main; echo $?` → `0`.
- Fonte dos relatos e do escopo: `l7c-plan-input.md` e `l7c-preliminary-open-issues.json` em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/`. `python3 -c 'import json,sys; from pathlib import Path; t=Path("TODO.md").read_text(); print([(x["number"],x["state"],t.count("- [ ] **"+x["title"]+"**")) for x in json.load(open(sys.argv[1]))])' /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l7c-preliminary-open-issues.json` → `[(481, 'OPEN', 1), (486, 'OPEN', 1), (488, 'OPEN', 1), (496, 'OPEN', 1), (499, 'OPEN', 1), (500, 'OPEN', 1), (523, 'OPEN', 1), (524, 'OPEN', 1)]`. `OPEN` é o estado do instantâneo fornecido.
- `rg -n -o 'pgrep -af|A dirty tree with no command|tell the human in one line the id|N \(recommended\) of M' commands/sdd-plan.md` → `31:pgrep -af`, `43:A dirty tree with no command`, `196:tell the human in one line the id`, `284:pgrep -af` e `N (recommended) of M` nas linhas 304, 317 e 349. O uso na medição de `--red` tem outra finalidade. O leitor executável está na seção de renderização.
- `rg -n -o 'Write, beside every count|Write a Check by the PRESENCE|^## 5\. Self-containment test' agents/sdd-planner.md` → `116:Write, beside every count`, `212:Write a Check by the PRESENCE`, `252:## 5. Self-containment test`. `cmp -s agents/sdd-planner.md .claude/agents/sdd-planner.md; echo $?` → `0`.
- `rg -n '^def (status|record_grill|materialize)\(' bin/sdd-plan-codex` → `84:def status(state):`, `225:def record_grill(mission_text, answers):`, `242:def materialize(root, mission, state):`. `record_grill` reconstrói a seção a partir dos recibos e hoje grava `other` também para uma resposta recomendada. O recibo verdadeiro precisa sobreviver à materialização. `status` já omite o ID de sessão na pergunta, mas o imprime nos demais estados.
- `rg -n '^coordination_owner\(' bin/sdd` → `14379:coordination_owner() {`. `rg -n 'CHECKOUT-OWNER' bin/sdd-coordination.py | tail -1` → `684:            print(describe('CHECKOUT-OWNER', root, value))`. O helper `show` consulta o lock no diretório Git do worktree. Ausência do lock e certos casos de metadados sem posse demonstrada hoje podem produzir saída vazia.
- `rg -n '^cmd_(approve|run)\(' bin/sdd` → `10819:cmd_approve() {` e `11342:cmd_run() {`. `rg -n 'not green.*red for the right reason' tests/check-checkpoint.sh` → linha 82 explicita o limite de `--red`.
- O primeiro Check começa com um método de teste novo. `git ls-files tests/test_planner_contract.py` → saída vazia. Na base, a execução individual de cada célula de I1 a I8, na ordem da tabela, imprimiu `1 1 1 1 1 1 1 1` em oito linhas. É a medição anterior à criação dos testes. EXEC ainda precisa demonstrar que cada fixture, já escrito, falha pelo defeito específico antes de aplicar o conserto.

## Arquitetura da mudança

**Proposta de ADR para alocação antes do aceite.** O aceite e a primeira EXEC passam a compartilhar uma evidência versionada da árvore medida para as âncoras locais. O relay registra a referência Git completa e identifica a versão do plano conferida. O runner compara a linha do objeto aprovado com a linha da árvore que efetivamente executará. Uma mudança em outro trecho do arquivo não bloqueia. Uma mudança da linha bloqueia antes de comprar sessão, ainda que o texto possa ser encontrado em outra posição. Cada novo aceite produz a evidência obrigatória, inclusive nos fluxos regular e automático. Um plano já aprovado sob o contrato anterior continua válido. Descartadas a comparação do arquivo inteiro, que recusaria alterações irrelevantes, e a realocação automática, que executaria uma referência diferente da aprovada. O relay aloca com `./bin/sdd adr new --slug plan-anchor-validation --spec docs/handoffs/20261217-l7c-contrato-do-planner/00-missao.md`, completa o corpo conforme `docs/adr/`, confirma o caminho em `adr:` e executa `./bin/sdd adr check --mission 20261217-l7c-contrato-do-planner --phase plan`. O número não é reservado neste rascunho.

**Fronteiras.** A fonte do chapéu é `agents/sdd-planner.md`. Quando um incremento a alterar, EXEC usa `./bin/sdd install --force` e confere `cmp agents/sdd-planner.md .claude/agents/sdd-planner.md`. A cópia protegida só é atualizada pela instalação documentada. O comando interativo está em `commands/sdd-plan.md`, o transporte Codex em `bin/sdd-plan-codex`, o dono do checkout em `bin/sdd-coordination.py` e a admissão de EXEC em `bin/sdd`. O conteúdo do kit e os nomes dos testes seguem o inglês. Handoffs e commits seguem `pt-BR`.

**Regras de execução.** EXEC trabalha nesta branch, a partir do estado deixado pelo incremento anterior. Para cada método, escreve primeiro o fixture, executa o teste sem redirecionar stderr, registra a asserção que falhou, corrige a fonte e roda a célula do checkpoint. Reverter um incremento significa reverter seu commit com teste e mudança juntos, respeitando as dependências seguintes. Registrar SHA e prova por issue no handoff EXEC e marcar `done` depois do commit. Em cada mudança de fonte, localizar em `TODO.md` todos os símbolos designados que ela edita, remove ou desloca mais de dez linhas. Reancorar no mesmo commit, inclusive itens vizinhos afetados, e rodar `bash tests/check-todo.sh --anchors TODO.md`. Manter títulos, caixas abertas e catraca. Reavaliar os deslocamentos sobre o disco daquele incremento. DOCS consolida a evidência em `45-docs.md` e `KAIZEN_LOG.md`.

## Incrementos

Revisão conjunta do plano e do checkpoint com a instalação original `DietrichGebert/ponytail` em `/home/joruge/.codex/skills/ponytail/SKILL.md`. Cada issue ficou com um Check e um commit identificável. A correção dos dois consumidores de D22 ficou em I1. O fixture, o teste e a correção entram na mesma sessão. I6 e I8 ficam separados porque provar um fato em outro repositório e bloquear uma sessão por deriva local têm entradas e falhas diferentes. I7 exercita o comando completo sem introduzir um parser de expressões shell. Nenhum incremento de fechamento administrativo.

**Contrato dos Checks.** O comando completo e o esperado de cada incremento estão na linha de mesmo ID do `checkpoint.md`. Todos usam um método nomeado de `PlannerContractTest` em `tests/test_planner_contract.py`, `unittest` da biblioteca padrão. O comando imprime o código de saída. Em toda linha, `1` foi o valor medido na base e `0` é o esperado. I1 inscreve o módulo completo na suíte normal em `tests/run-all.sh`, usando `python3 -B tests/test_planner_contract.py` e `unittest.main()` no módulo. Os demais incrementos acrescentam métodos ao mesmo sensor. Fixtures Git e relays simulados usam diretório temporário isolado durante EXEC e CI. Os testes chamam a receita ou o leitor de produção para que um exemplo duplicado no teste não mascare regressões.

### I1 — Contagem do grill (#481)

**Onde e dono.** EXEC em `commands/sdd-plan.md`, `agents/sdd-planner.md`, `bin/sdd-plan-codex`, `tests/check-hat.sh`, `tests/check-codex-planner.py`, `tests/test_planner_contract.py` e `tests/run-all.sh`. Instalação do chapéu conforme acima. Reancorar o leitor de #481.

**Começo para uma sessão fria.** Na raiz da branch indicada, abrir a seção `When the artifacts exist` de `commands/sdd-plan.md` e localizar o `awk` que imprime `N (recommended) of M`. Criar `PlannerContractTest.test_answer_marks`. Extrair e exercitar o leitor de produção com uma missão que tenha, nas decisões, uma recomendada válida, uma alternativa válida, uma recomendada com nota após `)` e uma marca incompleta. Esperar N=1, M=4, retorno de recusa e número e motivo das duas linhas inválidas. O leitor antigo deixa as inválidas fora do total. Depois de corrigidas, as quatro marcas entram, o retorno é zero e N reflete as recomendações efetivas. Incluir controles para marca em outra seção, citação em prosa e cabeçalhos aceitos pelos relays.

**Entrega e Check.** Usar a mesma leitura a cada devolução e no aceite. Uma linha candidata malformada entra em M e interrompe a devolução. Uma marca válida precisa ocupar a linha inteira e conter uma escolha completa. O diagnóstico orienta mover a nota para a prosa. No Codex, verificar o arquivo materializado contra os recibos: recomendação só quando a opção recomendada foi inequivocamente identificada na resposta entregue, alternativa para a escolha efetiva, texto livre preservado e nenhum voto inferido. Manter legíveis os recibos antigos. Exercitar pela entrada normal de materialização. Atualizar o teste de contrato que hoje cobra literalmente o leitor. Check I1, método `test_answer_marks`.

### I2 — Dono do checkout (#486)

**Onde e dono.** EXEC em `commands/sdd-plan.md`, `bin/sdd`, `bin/sdd-coordination.py`, `tests/check-coordination.sh`, `tests/check-hat.sh` e no sensor comum. Reancorar a referência inicial de #486.

**Entrega e Check.** Expor a consulta de posse sem nome de missão reutilizando `coordination_paths`, o lock por worktree e o helper existente. A consulta é observacional e distingue livre, ocupado por dono verificável e inconclusivo. Não tomar posse para testar disponibilidade. Exercitar pelo caminho ensinado no passo inicial: checkout sem pasta e livre, mesmo checkout com dono vivo, outro repositório ocupado, worktree irmã ocupada, metadados antigos sem lock vivo e lock ocupado com identidade ilegível. Os casos alheios deixam prosseguir; o último mostra checkout e motivo e interrompe antes de delegar. Manter a precedência de missão existente e a regra específica do worktree do próprio kit. Check I2, método `test_checkout_owner`.

### I3 — Retomada privada (#488)

**Onde e dono.** EXEC em `commands/sdd-plan.md`, `bin/sdd-plan-codex`, `tests/check-hat.sh`, `tests/check-codex-planner.py` e no sensor comum. Reancorar a referência da retomada. Limitar ao planner.

**Entrega e Check.** No Claude, instruir o relay a gravar o identificador assim que o harness o entrega, em registro local privado por missão no diretório Git resolvido para aquele worktree. No Codex, reutilizar o registro `sdd-codex-planner/<missão>.json` no diretório Git e suas operações de retomada. Ao operador mostrar missão, estado e comando ou caminho de retomada. Cobrir pergunta, interrupção, rascunho e erro. Usar um ID sentinela, interromper o relay e abrir outro processo: o harness recebe o mesmo ID e a pergunta pendente continua a mesma. Verificar ausência da sentinela em stdout e stderr apresentados ao dono e no estado versionado. Se o harness já não conseguir retomar, indicar a falha e a pergunta pendente, preservando os recibos existentes. Check I3, método `test_private_resume`.

### I4 — Commit da instalação (#496)

**Onde e dono.** EXEC em `docs/plan-only.md`, `commands/sdd-plan.md`, na orientação `Next:` de `bin/sdd` usada por `sdd-link-agents`, e no sensor comum. Reancorar a entrada de árvore suja de #496 se deslocada.

**Entrega e Check.** Documentar a sequência real de primeiro uso: capturar status, diff e índice antes da instalação, executar instalação e vinculação, comparar depois, revisar somente os trechos criados pelo kit, conferir `git diff --cached` antes do commit próprio e confirmar o índice e a árvore ao final. A instalação não commita sozinha. Com índice já ocupado ou mudança do operador no mesmo arquivo cuja separação não seja demonstrável, parar antes do commit e indicar o conflito de autoria. No fixture limpo, o commit contém apenas arquivos versionáveis da instalação e `/sdd-plan` encontra a árvore limpa. No fixture misto, preservar uma mudança já staged, outra unstaged e texto anterior em `.gitignore`; confirmar por bytes e estado do índice que nada preexistente foi absorvido ou perdido. Exercitar também os links ignorados. Check I4, método `test_bootstrap_commit`.

### I5 — Leitura independente (#499)

**Onde e dono.** EXEC em `agents/sdd-planner.md`, `commands/sdd-plan.md`, `bin/sdd-plan-codex`, `templates/missao.md`, `docs/plan-only.md`, `tests/check-hat.sh`, `tests/check-codex-planner.py` e no sensor comum. Sincronizar o chapéu e reancorar #499.

**Entrega e Check.** O relay abre sessão nova e somente leitura, com os três rascunhos e o checkout. O avaliador aponta o ponto inicial de I1, a alteração, o comando e a saída esperada. O relay associa o parecer à versão dos três rascunhos que vai apresentar, com identificação reprodutível dos conteúdos examinados. Registrar o parecer sem criar uma dependência circular entre seu próprio texto e o identificador da versão. O gate de aceite exige evidência válida antes da aprovação, inclusive na rota antecipada ou automática. Uma mudança substantiva ou um parecer com lacuna devolve ao planner e exige outra leitura; indisponibilidade do avaliador deixa `c` pendente. Testar com transporte simulado, inspecionando entradas e ordem dos eventos: a conversa do autor está ausente, a aprovação não ocorre na falta de parecer e um parecer anterior não libera rascunho modificado. Check I5, método `test_cold_read`.

### I6 — Fato externo (#500)

**Onde e dono.** EXEC em `agents/sdd-planner.md`, `commands/sdd-plan.md`, `templates/plano.md` e no sensor comum. Sincronizar o chapéu e reancorar #500.

**Entrega e Check.** Registrar repositório, objeto Git imutável, predicado, comando e resultado. Para integração, executar `git -C <repo> merge-base --is-ancestor <sha-integrado> <ref>` e medir o rc. Para conteúdo histórico, ler o arquivo com `git -C <repo> show <sha>:<caminho>` e conferir o conteúdo que fundamenta a afirmação. Um SHA sem predicado não demonstra o fato. Exercitar a receita de produção em dois repositórios temporários: um novo commit alheio na ponta conserva o resultado verdadeiro; objeto ausente, ramo sem o ancestral ou conteúdo incorreto não servem de prova. O teste falha se a receita voltar a exigir igualdade com a ponta. Check I6, método `test_external_fact`.

### I7 — Check específico (#523)

**Onde e dono.** EXEC em `agents/sdd-planner.md`, `templates/checkpoint.md` e no sensor comum. Sincronizar o chapéu e reancorar #523.

**Entrega e Check.** Ensinar e exercitar um Check que localiza o registro pelo arquivo, seção ou linha pertinente, ID e conteúdo esperado. O fixture usa o comando completo do exemplo do kit. Preparar todas as demais condições verdadeiras. Colocar o mesmo ID no arquivo vizinho e medir vermelho; colocar o ID com outro assunto no arquivo correto e medir vermelho; acrescentar o registro exato e medir verde. O teste também demonstra que a versão deliberadamente enfraquecida para ID solto falharia nessa matriz. Preservar o contrato geral de `--red`. Check I7, método `test_specific_check`.

### I8 — Deriva de âncora (#524)

**Onde e dono.** EXEC em `bin/sdd`, `bin/sdd-plan-codex`, `commands/sdd-plan.md`, `agents/sdd-planner.md`, `templates/plano.md`, `docs/pipeline.md`, `tests/check-gates.sh` e no sensor comum. Sincronizar o chapéu e reancorar #524.

**Entrega e Check.** Usar a decisão da ADR alocada. Definir a gramática das âncoras locais na seção `Contexto verificado`, com caminhos relativos à raiz e número de linha positivo. Conferir todas as referências locais declaradas, distinguindo fatos externos de I6, exemplos de comando e texto livre. Na aprovação nova medir cada linha contra o objeto identificado e contra o conteúdo apresentado. Ausência, referência inválida ou arquivo local fora da raiz impedem o aceite. Registrar evidência versionada em associação com o plano aceito. Na entrada real da primeira EXEC, após escolher a branch e antes de `run_phase`, comparar com o arquivo em disco, inclusive alterações sem commit. Aplicar também a entradas equivalentes por `retry` quando forem a primeira EXEC. Usar a evidência de início da fase para que incrementos posteriores não invalidem seu próprio trabalho. Um registro obrigatório ausente ou inválido em plano novo não pode reclassificá-lo como legado.

**Prova.** Fixture de novo aceite com duas âncoras e checkout executável simulado. Estado idêntico e alteração alheia passam. Deslocamento, substituição, remoção do arquivo e alteração local sem commit param antes de qualquer sessão. Diagnóstico informa caminho, número, esperado e encontrado, inclusive fim de arquivo. Sugerir nova posição apenas para ocorrência única. Repetição do texto impede sugestão ambígua. Corrigir, revalidar e demonstrar uma primeira EXEC autorizada. Exercitar plano antigo já aprovado, novo aceite sem evidência e retomada após início válido. Check I8, método `test_anchor_drift`.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Materialização esconder uma marca inválida ou trocar uma recomendação por alternativa | alta | Comparar arquivo entregue e recibos verdadeiros nos casos válidos e inválidos | I1 |
| Uma consulta vazia autorizar trabalho sobre um lock ocupado | média | Verificar lock vivo com metadados inconclusivos e posse em worktree irmã | I2 |
| Diagnóstico de retomada publicar o identificador | alta | Inspecionar os dois fluxos públicos e retomar a sessão pelo registro local | I3 |
| Commit de instalação absorver trabalho já preparado | alta | Comparar conteúdo do commit e estado do índice antes e depois | I4 |
| Um parecer de versão anterior liberar o plano alterado | média | Alterar I1 após a leitura e exigir nova sessão | I5 |
| A ponta do repositório externo avançar durante o aceite | média | Avançar o ramo e reavaliar o predicado no fixture | I6 |
| Outro registro tornar verdadeiro um termo do Check | alta | Usar ID duplicado com demais condições já satisfeitas | I7 |
| Deslocamento ou edição local permitir execução sobre a linha errada | alta | Observar o diagnóstico e a ausência de lançamento na entrada real da primeira EXEC | I8 |

## Verificação end-to-end

As provas da tabela são entregas de EXEC. Na base, os oito métodos ainda não existem. A medição individual vermelha não certifica as mitigações como já implantadas.

Antes do aceite, com os arquivos materializados na branch indicada, definir `m=docs/handoffs/20261217-l7c-contrato-do-planner`. Rodar `bash tests/check-checkpoint.sh --check "$m/checkpoint.md"`, `bash tests/check-checkpoint.sh --red "$m/checkpoint.md"` e `bash tests/check-checkpoint.sh --risks "$m"`. Exigir rc 0 nas três, oito linhas vermelhas com `prints '1', wants '0'` e resumo integral. Repetir a amostra do contexto, completar a leitura fria e a ADR, e registrar a evidência real antes de apresentar para aceite. Na materialização Codex desta base, conferir especialmente a seção reconstruída por `record_grill` contra as respostas recomendadas efetivamente recebidas; divergência volta ao relay para correção na branch antes de aprovar.

Depois de EXEC, executar `python3 -B tests/test_planner_contract.py`, `bash tests/check-checkpoint.sh --green "$m/checkpoint.md"`, `bash tests/check-todo.sh --anchors TODO.md` e `bash tests/run-all.sh` no mesmo HEAD. Esperado: oito casos direcionados verdes, todos os Checks concluídos verdes, âncoras válidas e suíte integral rc 0. QA reproduz o primeiro plano, a retomada, o aceite e a primeira EXEC bloqueada em fixtures isolados. Registrar issue, SHA, comando e resultado no handoff. A REVIEW verifica os oito pares e o escopo do diff. O fechamento da campanha mede a integração antes de baixar a catraca e fechar issues.
