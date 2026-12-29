---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
data: 2026-12-29
---

# Plano — Respostas e rodada de revisão do worker

> **Teste de autocontenção.** Uma sessão nova recebe o checkout da missão, os três artefatos e o contrato do executor do runtime. Começa em I1 pelo grupo de fixtures de `review-findings` de `tests/check-worker.sh`, reproduz as duas recusas descritas abaixo e mede o Check I1 de `checkpoint.md`. O relay fará a leitura independente da versão materializada antes do aceite.

## Contexto verificado (não re-descobrir)

### Checkout e fontes locais

- `git branch --show-current` → `feat/20261229-l8e-respostas-e-rodada-de-revisao`. `git rev-parse HEAD main` → duas linhas iguais a `b884538f73cc1107bc9640e00c5fc321632b9cf7`. `git --no-optional-locks status --short` → vazio. `git diff --exit-code main -- bin/sdd-worker bin/sdd tests/check-worker.sh templates/todo.md templates/todo.pt-BR.md agents/sdd-qa.md agents/sdd-reviewer.md TODO.md` → rc 0.
- `rg -n '^(DEFAULT_BRANCH|TEST_CMD|E2E_CMD|JIRA_ENABLED|OUTPUT_LANG|ADR_CHECK)=' .sdd/config.sh` → `main`, `tests/run-all.sh`, E2E vazio, `block`, Jira desabilitado e `pt-BR`. A base própria deste kit é `main`. `sed -n '1,12p' agents/sdd-executor.md` → `writes: ""` e proibição de push, abertura e merge de PR. `sed -n '1,12p' agents/sdd-docs.md` → DOCS pode escrever `KAIZEN_LOG.md`, `docs/**`, templates e agentes.
- `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → `20 measured, 0 off target`. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → vazio, rc 0.
- `sed -n '49,53p;131,137p;154,161p;171,187p' TODO.md` → os seis títulos completos da tabela de dimensionamento. Em ordem da fila, começam em `TODO.md:131`, `TODO.md:49`, `TODO.md:176`, `TODO.md:182`, `TODO.md:154` e `TODO.md:171`. Os dois registros de recorrência pertinentes já estão no arquivo.

### Disposições, publicação e recusa

- `git show main:bin/sdd-worker | sed -n '1853,1866p;1880,1896p;1918,1930p'` → `bin/sdd-worker:1855` calcula a identidade do thread com o primeiro comentário. `bin/sdd-worker:1880` lê as disposições da rodada. `bin/sdd-worker:1918` seleciona uma linha pelo tipo, ID e fingerprint, exige SHA de commit ancestral e justificativa, devolvendo só o SHA.
- `git show main:bin/sdd-worker | sed -n '1952,1975p;2006,2048p;2055,2057p'` → `bin/sdd-worker:1952` combina disposição e resposta. `bin/sdd-worker:1962` recupera a confirmação terminal somente quando já há segunda mensagem. `bin/sdd-worker:2013` reconhece a forma fixa em conversa longa. `bin/sdd-worker:2022` imprime `changed after its disposition` para falhas diferentes. `bin/sdd-worker:2056` emite `Fixed in`.
- `sed -n '2066,2114p;2136,2192p' bin/sdd-worker` → `bin/sdd-worker:2066` compara a fotografia remota com a fotografia anterior. `bin/sdd-worker:2088` publica, relê e preserva o fechamento anterior. `bin/sdd-worker:2183` exige o fingerprint da fotografia atual antes de chamar esse caminho.
- `git log -1 --format='%h %s' -G 'review_acknowledged_finding' main -- bin/sdd-worker` → `0cb5f7c4 fix(review): revalidar provas e preservar confirmações verificadas`. `git show --stat --oneline e32f4144` → `fix(worker): exige participação do autor nos threads encerrados`, com alterações em worker, orientação, manual e sensor. `sed -n '3552,3599p;3693,3719p' tests/check-worker.sh` → o primeiro grupo cobre thread fechado com comentário original intacto. `tests/check-worker.sh:3709` cobre o sufixo de commits depois da resposta. Falta a ordem inversa medida no #674.
- `git grep -n -F 'review-disposition thread PRRT_kwDOT4v71c7KHeev ' main -- 'docs/handoffs/20261228-*/40-review*'` → `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r8.md:134` contém fingerprint `9483e1ff1390723ee96ea804398fd0fc9cb9dbac` e evidência `a47a2b8ac05abbaa2c9841bb0ae5886255c0fd57`. `git merge-base --is-ancestor 5b713ca4cb7e06a5739257fab46277df7c8e54e8 main` → rc 0.
- `sed -n '654,675p;713,727p' commands/sdd-worker.md` → `commands/sdd-worker.md:660` documenta a gramática antiga. `sed -n '4758,4771p;4823,4827p' tests/check-worker.sh` → `tests/check-worker.sh:4763` e seu controle negativo ainda exigem a orientação de confirmar um conserto para toda resposta automática. Considerar essa dependência ao atualizar o contrato, sem criar uma nova família de verificações editoriais.

### Recibo e rodada

- `sed -n '1552,1588p;2404,2428p' bin/sdd-worker` → `bin/sdd-worker:1566` lê head e estado do PR. `bin/sdd-worker:2413` contém a consulta paginada ao último comentário marcado do bot. Primeiro escolhe o comentário, depois interpreta `code_review`. Exige SHA correspondente, `completed` e ausência de achados pendentes para `pr-ready`.
- `sed -n '704,711p;936,944p' commands/sdd-worker.md` → `commands/sdd-worker.md:708` pede a espera e o novo pedido após alteração da missão. A parada continua aos 60 minutos. `git grep -n 'codex-wait' main -- bin tests` → nenhum resultado. `sed -n '1766,1797p' tests/check-worker.sh` → `tests/check-worker.sh:1772` referencia a fixture real do PR #409, com construtores de comentários e páginas. `sed -n '7524,7526p;7777,7786p' tests/check-mutation.sh` → os mutantes `WORKER_ready_codex_any_sha`, `WORKER_receipt_parsed_first` e `WORKER_receipt_any_comment` delimitam a busca por `cmd_pr_ready`.
- `sed -n '15615,15699p;15726,15744p' bin/sdd` → `bin/sdd:15615` é o juízo único `review_base_line`. Usa último relatório, `reviewed_head`, HEAD, primeiro pai e `origin/$DEFAULT_BRANCH`. `bin/sdd:15685` imprime `integration merges:` seguido dos SHAs. `bin/sdd:15726` monta o briefing do runner. `sed -n '1263,1271p' bin/sdd` → `latest_matching` já admite exclusão e ordena por versão.
- `sed -n '594,624p;681,701p' commands/sdd-worker.md` → `commands/sdd-worker.md:594` define o procedimento executável `review_scope`. `commands/sdd-worker.md:620` chama `sdd review-base`. O procedimento entrega primeiro o head e depois o veredito. `sed -n '4973,5027p' tests/check-worker.sh` → `tests/check-worker.sh:4973` já monta duas integrações oficiais e verifica o briefing. `sed -n '2301,2435p' bin/sdd-worker` → `bin/sdd-worker:2301` valida a rodada mais recente, mas não há leitura dos resultados das junções. `git grep -n 'review-junction' main -- bin/sdd-worker commands/sdd-worker.md tests/check-worker.sh` → nenhum resultado.
- `sed -n '26,39p' docs/adr/0037-review-scope-and-merge-evidence.md` → `docs/adr/0037-review-scope-and-merge-evidence.md:32` exige ler e registrar cada junção, inclusive diff vazio. `sed -n '43,85p' docs/adr/0023-the-next-round-reviews-the-delta.md` → um só cálculo de escopo no runner. `sed -n '97,109p' docs/adr/0022-the-worker-is-a-session-orchestrator.md` → recibo concluído e limpo para merge, com prazo de 60 minutos. `sed -n '31,36p' docs/adr/0027-worker-campaign-evidence.md` → resolução com evidência e pedido ativo de mudança bloqueante.

### Admissão e custo

- `sed -n '37,45p' templates/todo.md` e `sed -n '37,45p' templates/todo.pt-BR.md` → `templates/todo.md:37` e `templates/todo.pt-BR.md:37` trazem a exceção de segurança, perda de dados e falso verde sem distinguir injeção manual exclusiva.
- `sed -n '174,190p' agents/sdd-reviewer.md` → `agents/sdd-reviewer.md:178` aplica a admissão ao backlog. `sed -n '116,129p;279,287p' agents/sdd-qa.md` → `agents/sdd-qa.md:122` abre F por causa técnica e `agents/sdd-qa.md:281` aplica admissão ao encaminhamento externo. `sed -n '1980,2012p' tests/check-hat.sh` → contratos editoriais existentes dos chapéus e da variante inglesa.
- `sed -n '148,157p' docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md` → `docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md:154` registra a injeção de rc 1 em `find /proc/self/fd`.
- `sed -n '286,294p;313,318p;515,519p' tests/run-all.sh` → `tests/run-all.sh:290` registra 455 s do sensor do worker na medição anterior e 735 s com seis cópias. `tests/run-all.sh:517` já executa `check-worker.sh`. Esses tempos são históricos. O limite de 3650 s do passo da suíte não aumenta a janela de 3600 s da sessão.
- `sed -n '3058,3065p' tests/check-worker.sh` → `tests/check-worker.sh:3061` cria por padrão uma fixture temporária sob a raiz do checkout. O planejamento somente leitura não pode executar esse sensor inteiro.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor TODO.md:131
sdd:plan-anchor TODO.md:49
sdd:plan-anchor TODO.md:176
sdd:plan-anchor TODO.md:182
sdd:plan-anchor TODO.md:154
sdd:plan-anchor TODO.md:171
sdd:plan-anchor bin/sdd-worker:1855
sdd:plan-anchor bin/sdd-worker:1880
sdd:plan-anchor bin/sdd-worker:1918
sdd:plan-anchor bin/sdd-worker:1952
sdd:plan-anchor bin/sdd-worker:1962
sdd:plan-anchor bin/sdd-worker:2013
sdd:plan-anchor bin/sdd-worker:2022
sdd:plan-anchor bin/sdd-worker:2056
sdd:plan-anchor bin/sdd-worker:2066
sdd:plan-anchor bin/sdd-worker:2088
sdd:plan-anchor bin/sdd-worker:2183
sdd:plan-anchor tests/check-worker.sh:3709
sdd:plan-anchor docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r8.md:134
sdd:plan-anchor commands/sdd-worker.md:660
sdd:plan-anchor tests/check-worker.sh:4763
sdd:plan-anchor bin/sdd-worker:1566
sdd:plan-anchor bin/sdd-worker:2413
sdd:plan-anchor commands/sdd-worker.md:708
sdd:plan-anchor tests/check-worker.sh:1772
sdd:plan-anchor bin/sdd:15615
sdd:plan-anchor bin/sdd:15685
sdd:plan-anchor bin/sdd:15726
sdd:plan-anchor commands/sdd-worker.md:594
sdd:plan-anchor commands/sdd-worker.md:620
sdd:plan-anchor tests/check-worker.sh:4973
sdd:plan-anchor bin/sdd-worker:2301
sdd:plan-anchor docs/adr/0037-review-scope-and-merge-evidence.md:32
sdd:plan-anchor templates/todo.md:37
sdd:plan-anchor templates/todo.pt-BR.md:37
sdd:plan-anchor agents/sdd-reviewer.md:178
sdd:plan-anchor agents/sdd-qa.md:122
sdd:plan-anchor agents/sdd-qa.md:281
sdd:plan-anchor docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/40-review-r7.md:154
sdd:plan-anchor tests/run-all.sh:290
sdd:plan-anchor tests/run-all.sh:517
sdd:plan-anchor tests/check-worker.sh:3061
<!-- /sdd:plan-anchors-v1 -->

### Evidência externa ao checkout da missão

- Checkout principal `principal=/home/joruge/repos/sdd_agents`. `git -C "$principal" rev-parse HEAD` → `b884538f73cc1107bc9640e00c5fc321632b9cf7`. `c=$principal/docs/superpowers/campaigns/20261117-zerar-as-issues`. `git -C "$principal" --no-optional-locks status --short -- docs/superpowers/campaigns/20261117-zerar-as-issues/` mostra a fila e delegação modificadas e o handoff L8b sem rastreamento na leitura. A fonte canônica solicitada é a cópia de trabalho do principal. Não atribuir seu conteúdo ao commit.
- `sed -n '74p;393,403p' "$c/campaign.md"` → L8e, teto `-`, seis itens, precisamente os títulos abaixo. `sha256sum "$c/campaign.md"` → `1a0a271b1affbf373763c171e9bc33aebf12310551ed7dbf4e8387785e6b03d8` na leitura de 2026-12-29. `sed -n '3,5p' "$c/delegation.md"` → `level: full`, `lots: all`, validade declarada até 2027-01-31. O cabeçalho registra assinatura de 2026-12-29. Revalidar pelos verbos do worker durante a campanha.
- `sed -n '38,42p;75,81p;101,107p' "$c/handoff-L8b.md"` → ShellCheck morto pelo kernel durante sobreposição, F3 e R8 provocados manualmente, três threads do #674 encerrados pelo CodeRabbit antes da resposta e contorno com fingerprint original. `sha256sum "$c/handoff-L8b.md"` → `eaa9d003aa3c2de40b2c24653af8b0feefd19acabaeae284ba7d202479491ad5`. Trata-se do relato da corrida, corroborado pela disposição versionada e pela reprodução local. Não foi feita nova consulta ao GitHub.
- `kit=/home/joruge/.wt/sdd-runtime-l8b` e `git -C "$kit" rev-parse HEAD` → `b884538f73cc1107bc9640e00c5fc321632b9cf7`. Foram lidos `agents/sdd-planner.md` e os templates `missao.md`, `plano.md` e `checkpoint.md` desse runtime.

### Protótipos descartáveis executados no PLAN

1. **Casos definidos antes do ensaio de I1.** Disposição antiga, `fixed`, `deferred`, `rejected`, resposta divergente com achado intacto, confirmação terminal antes da resposta, edição efetiva, SHA inexistente, disposição duplicada, resultado desconhecido e motivo ausente. O ensaio usou Bash em memória, com `source <(git show main:bin/sdd-worker | sed -n '/^review_finding_record() {/,/^}/p; /^review_disposition_commit() {/,/^}/p; /^review_resolved_proof() {/,/^}/p; /^review_reply_body() {/,/^}/p; /^review_thread_stage() {/,/^}/p; /^review_acknowledged_finding() {/,/^}/p')` e `source <(git show main:tests/check-worker.sh | sed -n '/^thread_fixture() {/,/^}/p')`. Nenhum arquivo criado ou alterado.
2. **Antes.** Gerar `thread_fixture Bot coderabbitai`, selecionar seu primeiro thread, fechá-lo por `review-bot[bot]` e calcular `review_finding_record . j0ruge/sdd_agents 674 thread` antes da edição. Usar o SHA de `git rev-parse main` como evidência. Acrescentar ao corpo `\n\n✅ Addressed in commits ed7c344 to 2b1028c`. O leitor do commit com o registro editado e a recuperação sem segunda mensagem falharam. Saída `main: no match before reply`. Com o achado original e segunda mensagem `explanation`, `review_resolved_proof` também falhou. Saída `main: reply fails combined proof`.
3. **Ensaio da solução.** Interpor a palavra do resultado entre fingerprint e SHA, normalizar apenas as três palavras reconhecidas para usar o verificador existente e recuperar a identidade anterior somente pelo sufixo terminal conhecido no bot fechado. Manter a fotografia editada na comparação de `review_thread_stage`. Para os quatro formatos, a sequência observada foi `new -> replied; divergent reply -> changed`. Com a mensagem publicada em memória, `review_acknowledged_finding` reconstituiu o fingerprint que verificou o mesmo commit. O controle final imprimiu `rejected: unknown commit, duplicate, invalid outcome, missing reason, edited finding`. O ensaio prova a separação entre identidade da disposição e fotografia remota. A publicação GraphQL, as corridas e a idempotência completa ficam para as fixtures funcionais de I1.
4. **Recibo.** Extrair o filtro `jq` de `cmd_pr_ready` e aplicá-lo com `jq -rn --arg head <sha-da-fixture> --arg login 'chatgpt-codex-connector[bot]'` ao mesmo comentário de `tests/fixtures/codex-review-state.txt`, variando o corpo. Resultados observados em ordem `is pending, not completed`, `has unresolved findings (true)` e `ok`. O leitor já distingue os estados necessários. O tempo e a releitura ainda não existem.
5. **Intervalo no delta.** Usar `source <(git show main:bin/sdd | sed -n '/^review_base_line() {/,/^}/p')`, `REPO_ROOT=$PWD`, `DEFAULT_BRANCH=main`, com a seleção do relatório e o frontmatter substituídos em memória por um relatório rastreado e `frontmatter(){ git rev-parse "$target"; }`. Com `target=main~2`, o veredito trouxe `integration merges: c47633df4e78f3f4a7839d52215051c6dcfc8d97 b884538f73cc1107bc9640e00c5fc321632b9cf7`. Com `target=main`, imprimiu `base=b884538f73cc1107bc9640e00c5fc321632b9cf7` sem lista. Este ensaio usa a topologia Git real e uma origem de frontmatter simulada. Demonstra por que consultar a próxima rodada depois de publicar a atual perde as junções desta última.
6. **Checkpoint.** A tabela integral enviada por stdin a `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check /dev/stdin` → `ok    stdin: 4 row(s), 3 under the anchor rule, none blind`, rc 0. `--red /dev/stdin` → `stdin is not inside a git work tree`, rc 95. `grep -Fc` de cada um dos três nomes novos em `tests/check-worker.sh` → `0`, `0`, `0`. A célula I4 executada na raiz → `0 0 0`. Na revisão do rascunho, a função `risk_links` do runtime recebeu em memória o frontmatter, a seção de riscos e as quatro células. A versão com parágrafo depois da tabela devolveu `unexpected content after the risk declaration`, rc 1. A versão com o parágrafo sob o heading de verificação devolveu rc 0. O vermelho funcional integral e a confirmação de `--risks` nos arquivos reais dependem da materialização pelo relay.

## Arquitetura da mudança

A missão corrige quatro comportamentos já contratados. O `bin/sdd-worker` permanece dono do inventário, da escrita de respostas e da prontidão. O runner permanece dono do cálculo de escopo. A disposição continua na rodada commitada. O comentário do Codex continua sendo a fonte remota do recibo. Os relatórios de QA e REVIEW continuam sendo os destinos dos limites observados.

Não há decisão arquitetural nova. A ADR 0022 §5 conserva os critérios de merge e o prazo. A ADR 0027 exige evidência para tratar achados. A ADR 0023 mantém um único juízo do delta. A ADR 0037 já exige o registro das junções. Os tokens de resultado e a linha estruturada concretizam esses contratos. `adr: none`.

As quatro correções são pontuais. A regra de inspiração do CompozyOS dispensa nova frente de pesquisa para esse caso. Nenhuma dependência ou mecanismo externo será introduzido.

### Regras comuns de execução

- Executar na raiz da branch declarada. `id=20261229-l8e-respostas-e-rodada-de-revisao`, `m=docs/handoffs/$id`, `kit=/home/joruge/.wt/sdd-runtime-l8b`. Usar o harness Codex da campanha. Comentários, mensagens, identificadores e testes da superfície do kit em inglês. Handoffs, commits e artefatos desta missão em português. Manter as duas variantes do TODO em seus idiomas.
- Uma sessão por incremento, abaixo de 3600 s. As estimativas abaixo são de planejamento. Registrar duração efetiva. Aproveitar somente a prova de suíte verde que o boot autoriza no mesmo commit. Aplicar o contrato de baseline e suíte final do executor. Rodar uma suíte ou sensor de cada vez, com `nice -n 10` na invocação externa. Manter o escalonamento interno normal da suíte. ShellCheck dos arquivos alterados em `bin/` e `tests/` somente quando nenhuma suíte estiver em execução. Não rodar catálogo completo, `health --full` ou medição ampla de mutação. Mutante novo se prova exclusivamente com `nice -n 10 bash tests/check-mutation.sh --only <slug> check-worker.sh`, em série. A conferência barata de âncoras permanece na suíte.
- Os Checks dos três incrementos funcionais começam com a captura canônica do mesmo sensor para permitir o reúso que o leitor de `--green` oferece. Desenvolver o vermelho com os mundos específicos da fixture, sem repetir a suíte inteira para cada caso. Um único `pass` por grupo novo, somente depois de todos os casos passarem. Um `fail` com o mesmo nome em qualquer divergência. Conferir a causa do vermelho antes de editar produção.
- EXEC responde pelos arquivos indicados em cada fatia, por `TODO.md`, pelo registro de evidência da missão e pelo checkpoint. DOCS registra as medições em `KAIZEN_LOG.md` e reconcilia a documentação viva. Inspecionar o diff antes dos commits. Não editar diretamente `.claude/agents/`. Se o espelho precisar ser adotado neste checkout, usar a instalação autorizada `./bin/sdd install --force`, inspecionar previamente o diff da instalação e confirmar igualdade com `cmp -s` nos dois chapéus. Preservar diferenças alheias.
- Em I3, se a alteração no briefing do runner exigir atualização da seção 3 de `.claude/rules/anatomia-do-agente.md`, EXEC registra a proposta literal em `$m/anatomy-proposal.md` no mesmo conjunto de commits. O Check de I3 mede o briefing executado ao qual a proposta se refere. DOCS leva a proposta para `45-docs.md` e o responsável autorizado pelo PR aplica o texto pelo fluxo existente. Não escrever diretamente no destino protegido.
- Antes e depois de cada incremento, examinar `rg -n 'bin/sdd-worker:|commands/sdd-worker.md:|bin/sdd:|templates/todo.md:|agents/sdd-' TODO.md` e rodar `nice -n 10 bash tests/check-todo.sh --anchors TODO.md`. Reapontar no mesmo commit todo símbolo editado, removido ou deslocado mais de dez linhas, inclusive itens vizinhos ainda abertos. Usar a posição deixada pela fatia anterior. Não congelar números antigos.

### Recibos dos seis títulos

Cada título literal da tabela abaixo é a chave de um recibo. Fazer primeiro o commit funcional e obter seu SHA. Em commit posterior, acrescentar `RESOLVED by <sha-do-conserto>` no corpo do item exato de `TODO.md`. Preservar `RECURRED`, o teto de oito linhas e o conteúdo dos outros itens. Os três itens de I1 podem usar o mesmo conserto e o mesmo commit de recibo. Não apagar item nem reduzir a catraca nesta missão.

Registrar em `$m/20-handoff-exec.md` o título integral, o ID do incremento, o SHA do conserto, o SHA do recibo e o Check funcional com saída obtida. Enquanto o handoff final ainda não existir, registrar esses dados nas notas append-only para a próxima sessão. O executor é dono do handoff no `sdd run`. Atualizar a tabela por último, após os commits, com o SHA curto nu do conserto funcional.

Para cada título, executar a receita `Check for closing a TODO item` de `$kit/agents/sdd-planner.md` com `todo_file=TODO.md`, `title` igual ao título da tabela sem a marcação externa, `fix` e `record` extraídos da evidência nominal, `todo_sensor=$kit/tests/check-todo.sh` e `functional_check` como array Bash que exige a saída exata da célula e sucesso. Reaproveitar a medição funcional por incremento para os três títulos de I1. Esperar `resolved`, rc 0. Validar unicidade dos commits, ancestralidade do conserto ao recibo e do recibo ao HEAD, conteúdo de `git show <recibo>:TODO.md` e marcador do item presente por `--resolved`.

Em cópia descartável, conferir o controle positivo antes e depois de simular a remoção autorizada. Exigir falha com remoção sem recibo, marcador em título vizinho, SHA desconhecido, conserto fora da história ou título reaberto sem resolução. O pós-merge continua seguindo as provas de integração existentes do kit. Ausência do título, sozinha, não prova fechamento.

## Incrementos

A tabela executável fica em `checkpoint.md`. Aplicado o [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido em `/home/joruge/.codex/skills/ponytail/SKILL.md`. A revisão conjunta do plano e do checkpoint manteve quatro fatias. Uniu os três primeiros títulos num único leitor e numa única matriz. Separou a espera e o delta por terem fontes de evidência e controles diferentes. A alteração editorial mantém uma única verificação de entrega e leitura conjunta. Juntar o delta à primeira sessão introduziria uma segunda alteração de contrato na parte que já concentrou correções sucessivas.

### Dimensionamento em ordem da fila assinada

| Título literal | ID | O que falta e o que foi cortado |
|---|---|---|
| O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato | I1 | Diferenciar as provas no leitor existente e recuperar o caso #674. Sem contorno manual nem segundo validador. |
| O `pr-ready` só aceita a conversa fechada que diz "Fixed in", até quando nada foi consertado | I1 | Usar a disposição verificada para derivar a resposta. Sem interpretação de justificativa livre. |
| O `review-findings --resolve` responde "Fixed in" a um achado que só foi adiado | I1 | Compartilhar o mesmo resultado e gerador com a escrita. Sem uma segunda regra de decisão. |
| A revisão e a QA abrem conserto para falha que só existe provocada à mão | I4 | Qualificar a regra existente e antecipar sua aplicação nos dois chapéus. Sem sensor novo de prosa nem novo gate. |
| O worker não tem como esperar o recibo do Codex, e cada sessão reescreve a espera | I2 | Reaproveitar o filtro paginado já usado por `pr-ready` e acrescentar somente a espera. Sem watcher ou registro de estado próprio. |
| O `pr-ready` aceita uma rodada delta sem a prova da leitura das junções | I3 | Reutilizar o cálculo do runner e exigir uma linha por SHA. Sem segundo algoritmo de elegibilidade ou interpretação automática da análise do revisor. |

### I1 — Responder pela disposição e identificar a prova ausente

**O quê.** Resolver os três primeiros títulos de uma vez. Estimativa de 40–55 minutos, incluindo provas e commits. Trabalhar primeiro na matriz inteira, mantendo o desenho comprovado no protótipo.

**Onde.** EXEC em `bin/sdd-worker`, `tests/check-worker.sh`, `commands/sdd-worker.md`, `docs/worker.md` e `TODO.md`. Ajustar em `tests/check-mutation.sh` apenas âncoras atingidas do catálogo existente e eventual mutante novo do comportamento. Reexaminar especialmente `review_dispositions`, `review_disposition_commit`, `review_resolved_proof`, `review_acknowledged_finding`, `review_findings_ready`, `review_reply_body`, `review_thread_stage`, `review_resolve_thread` e `cmd_review_findings`. Preservar os contratos dos demais chamadores de disposições de `review` e `comment`.

**Casos antes da mudança.** Usar `thread_fixture`, `finding_worker`, `record_finding`, `serve`, `land`, `ready_is` e o histórico de eventos do falso `gh`. Para cada caso, montar estado independente. A mesma matriz deve alcançar os dois verbos públicos.

| Entrada ou ocorrência | Resultado que a prova exige |
|---|---|
| Disposição antiga com SHA válido e motivo | Continua equivalente a `fixed`, com resposta antiga exata. |
| `fixed`, `deferred` e `rejected` explícitos | Três frases distintas, SHA e fingerprint integrais. Cada frase passa somente para a disposição correspondente. |
| Palavra desconhecida, repetição ambígua, motivo vazio, commit inexistente ou fora da história e fingerprint divergente | Recusa identificável da prova inválida, sem escrita indevida. |
| Achado inalterado e segunda mensagem em prosa livre ou com resultado errado | Diagnóstico de resposta divergente. Não atribuir edição ao achado. |
| Achado realmente editado ou outro PR | Recusa por identidade ou fingerprint. Não reutilizar a disposição anterior. |
| CodeRabbit encerrou e acrescentou o sufixo de commits antes da resposta, como no #674 | Uma resposta exata baseada na disposição original, nenhuma segunda resolução, conversa permanece fechada. Nova execução não repete a escrita. |
| Confirmação terminal depois da resposta | Manter os controles existentes sobre as duas formas conhecidas de confirmação e a autoria verificada. |
| Autor humano, bot diferente, outro sufixo, comentário adicional, autor do PR ausente, login diferente, mudança de head, reabertura ou edição durante a escrita | Preservar as recusas e as releituras existentes. Não normalizar edições arbitrárias. |
| Seguimento de bot, disposição histórica ou pedido ativo de mudança | Manter a análise de cada comentário na posição correta e o bloqueio de mudança solicitada. Reconhecer também as novas frases no caminho das conversas longas. |

**Como (TDD).** Reproduzir primeiro um `deferred` que recebe a frase errada, a resposta livre com fingerprint intacto e a edição terminal sem resposta. Observar os retornos e as escritas em `review-events`. Só então implementar o ajuste conjunto.

1. Gramática nova da linha ativa, fora de exemplos, `review-disposition <review|thread|comment> <id> <fingerprint> <fixed|deferred|rejected> <full-evidence-commit> <finding and evidence>`. A quinta posição com SHA completo conserva a leitura antiga. Uma quinta posição textual desconhecida é inválida. A posição do resultado evita confundir a primeira palavra de uma justificativa antiga com um token. Manter uma única linha aplicável, justificativa não vazia, commit Git real e ancestralidade no head publicado.
2. O leitor entrega o resultado validado, o commit e o fingerprint efetivamente comprovado. Usar uma única definição das respostas em inglês. `fixed` → `Fixed in <sha> (finding <fingerprint>).`, `deferred` → `Deferred in <sha> (finding <fingerprint>).`, `rejected` → `Rejected in <sha> (finding <fingerprint>).`. A justificativa guarda a evidência do conserto, do adiamento ou da recusa. O ato confere essa evidência antes da escrita. Não copiar a justificativa para o comentário.
3. Separar a prova da disposição da conferência da mensagem. Distinguir pelo menos disposição ausente ou ambígua, fingerprint incompatível, commit não comprovado e resposta ausente ou diferente. Conservar os prefixos e códigos de saída utilizados pelo worker. Quando a disposição é válida e só a resposta diverge, nomear a resposta. A ausência de resposta não autoriza inventar uma participação do autor.
4. No caso #674, distinguir a identidade comprovada do achado da fotografia remota usada para detectar corridas. Tentar primeiro o registro intacto. Somente no thread já fechado, do bot identificado `coderabbitai`, com confirmação terminal reconhecida e sem outra edição, retirar o sufixo conhecido para recomputar o fingerprint original. Para a situação sem segunda mensagem, admitir o sufixo de faixa de commits comprovado no caso real. Manter os requisitos anteriores da confirmação por login quando já há resposta. Exigir correspondência única com a disposição e o commit ancestral. Nunca aceitar o fingerprint declarado isoladamente.
5. Usar o fingerprint recuperado para gerar a frase. Usar o comentário remoto intacto para `review_thread_stage` e as releituras. No thread fechado por outro ator identificado, exigir o autor autenticado do PR e a única mensagem elegível antes de postar. Reler head, thread, autoria e resposta, mantendo `isResolved`. Sem reabrir ou resolver outra vez. Reutilizar a resposta exata de tentativa anterior. Preservar o comportamento de thread fechado pelo próprio autor quando a regra existente já admite sua participação sem resposta automática.
6. Atualizar a orientação e o manual no mesmo commit. A confirmação anterior sobre conserto vale para `fixed`. Para os demais resultados, verificar o tratamento documentado. Substituir a expectativa editorial obsoleta que exige conserto para toda resposta pelo cenário funcional correspondente. Não criar outra asserção que procure a nova frase no manual.

**Âncoras.** Reapontar os três itens desta fatia para o leitor ou diagnóstico que efetivamente os substitui, inclusive se `changed after its disposition` deixar de existir. Conferir `review_dispositions` do item alheio de cercas, `the report`, `wait for its receipt` e `postmerge` em `commands/sdd-worker.md` se deslocados. Não corrigir o conteúdo dos itens vizinhos.

**Check.** I1 do checkpoint. O grupo `review replies match the verified disposition` deve passar exatamente uma vez e o sensor encerrar com rc 0. Antes da implementação o grupo está ausente. O vermelho funcional deve reproduzir os três sintomas, inclusive o evento ausente no #674.

**Sensor durável.** Probes de comportamento em `tests/check-worker.sh`, já executado pela suíte. Preservar os testes de `0cb5f7c4` e `e32f4144`. Conferir que a retirada da distinção de resultado ou a troca do fingerprint recuperado pelo editado quebra a matriz. Se introduzir mutante, exercitá-lo somente por `--only`.

**Reversível por.** Reverter recibo e commits funcionais em ordem inversa. Antes de reverter uma versão já usada, identificar rodadas que emitiram o novo formato. O leitor antigo não as interpreta.

### I2 — Esperar o recibo do head solicitado

**O quê.** Entregar `sdd-worker codex-wait <mission-dir> <pr>` para o ato `review`, com a espera já prevista. Estimativa de 30–45 minutos.

**Onde.** EXEC em `bin/sdd-worker`, `tests/check-worker.sh`, `tests/check-mutation.sh` para as âncoras atingidas, `commands/sdd-worker.md`, `docs/worker.md` e `TODO.md`. Reutilizar `tests/fixtures/codex-review-state.txt`, os dublês paginados e `gh_pr_snapshot`.

**Como (TDD).** Criar o grupo `codex wait follows the requested head`. Antes da mudança o verbo não existe. Exercitar a chamada pública com relógio e espera simulados no ambiente de teste, sem dormir uma hora, sem rede e sem nova chave de configuração de produção.

1. Extrair a interpretação já usada por `cmd_pr_ready` para um único leitor compartilhado. Preservar `CODEX_LOGIN`, a paginação, a escolha do último comentário do bot que contém `codex-review-state:v1` antes de interpretar o corpo e o uso de `code_review.commit_sha`. Um comentário mais recente truncado não permite recorrer a um anterior verde.
2. O ato pede `@codex review` e inicia a espera imediatamente para o head publicado verificado. Fixar o SHA esperado no início. Reler o corpo do comentário a cada consulta, inclusive se o ID continuar igual. Usar o relógio apenas para limitar a espera. A origem do prazo é o pedido explícito. Na retomada, preservar o instante do pedido já registrado pelo ato e o tempo restante, sem renovar a hora nem publicar outro pedido por causa da retomada. Usar o registro de campanha existente quando necessário, sem criar armazenamento próprio. Sempre revalidar o head após a espera.
3. Revisão `completed` no SHA esperado devolve `receipt <sha>` e rc 0, inclusive quando há achados a tratar. O ato então lê os achados. Só `pr-ready` e a condição já existente de `review-ci` exigem `has_unresolved_findings == false`. Ausência, outro SHA e estado ainda em andamento não produzem recibo. Aos 60 minutos sem recibo, devolver `no-receipt` e rc 1 para a parada já existente. Não exceder o restante do prazo na última espera. Resposta de API ilegível conserva rc 3 e diagnóstico. Se o PR mudar de head ou fechar, abandonar a espera daquele head e voltar ao fluxo existente de reconciliação, sem certificar o novo head nem criar parada humana.
4. Usar a mesma rota após publicação inicial e após commit só de disposição. Conservar a releitura das demais revisões, a volta à verificação de orçamento e autoridade depois da espera, e `review-ci` uma vez no head apto. O verbo é de leitura. Não publica pedidos, respostas ou estados.
5. Provar por fixture a edição do mesmo ID de `pending` para `completed`, o SHA antigo seguido do correto, autor alheio, marcador mais recente truncado, múltiplas páginas, revisão concluída com achados, mudança de head e expiração. Contar as leituras e provar que o relógio simulado chega ao limite sem espera real. Verificar diferencialmente que o mesmo recibo com achados encerra `codex-wait` e ainda reprova `pr-ready`.
6. Reancorar os três mutantes do recebimento no leitor compartilhado se o filtro se mover. Não criar uma alternativa de interpretação no worker. Conferir as âncoras pelo passo barato. Manter o catálogo completo para a rodada final da campanha.

**Âncoras.** Atualizar o título do recibo para a chamada real de `codex-wait` ou para o leitor que a implementa. Reavaliar `ci_snapshot`, `review_dispositions`, os três itens já resolvidos de I1 e os símbolos do ato `review` e `postmerge` afetados pelos deslocamentos.

**Check.** I2 do checkpoint. O grupo `codex wait follows the requested head` deve passar exatamente uma vez, rc 0. O vermelho inicial vem da ausência do verbo e da incapacidade de observar a segunda versão do mesmo comentário.

**Sensor durável.** Cenários do CLI e da prontidão no `tests/check-worker.sh`. A fixture original tem proveniência e permanece como fonte do formato.

**Reversível por.** Reverter recibo e commits de I2, incluindo a mudança da orientação e as âncoras dos mutantes. Não há estado novo a migrar.

### I3 — Exigir cada junção da rodada delta

**O quê.** O revisor recebe uma linha preenchida por SHA elegível. A rodada publicada deve conter resultado para cada uma. Estimativa de 40–55 minutos. A pequena intervenção no runner é necessária para reutilizar o cálculo no intervalo correto e preservar a ADR 0023.

**Onde.** EXEC em `bin/sdd-worker`, no trecho de cálculo e briefing de `bin/sdd`, em `commands/sdd-worker.md`, `tests/check-worker.sh`, `tests/check-mutation.sh`, `docs/worker.md`, `docs/pipeline.md`, `templates/review.md` e `TODO.md`. Ajustar `agents/sdd-reviewer.md` apenas se necessário para a emissão do contrato de junções, deixando a admissão para I4. A proposta de atualização da regra protegida segue a rota comum. Não alterar os critérios de `gate_REVIEW`.

**Como (TDD).** Começar por `review_integration_briefing`, que já cria duas junções oficiais. Estender o mundo até uma nova rodada commitada e `pr-ready` com todas as outras provas satisfeitas. Antes da mudança a ausência de uma linha não impede `ready`. O mundo deve demonstrar a falha pelo motivo específico.

1. Preservar `sdd review-base <missão>` e seu formato público. Reaproveitar o cálculo de `review_base_line` para o intervalo da rodada que se está validando. Na seleção inicial, o limite inferior é o `reviewed_head` válido da rodada anterior e o superior é o head que será revisado. Na prontidão, o superior é o `reviewed_head` da rodada publicada. Obter a rodada anterior vigente naquele commit pelos objetos Git da missão, com a mesma ordenação do runner. Não usar o HEAD de publicação como se ainda fosse o instante anterior à criação da rodada. Não usar uma lista autodeclarada pela própria rodada como fonte exclusiva dos SHAs exigidos.
2. Manter no runner um único trecho de decisão de primeiro pai, número de pais, base oficial, ancestralidade e histórico legível. Permitir que o worker consulte esse trecho para o intervalo histórico por uma entrada interna de leitura do runner, seguindo a convenção dos leitores internos já chamados pelo worker. Usar o `sdd` irmão do executável real e o checkout da missão, sem copiar o algoritmo, criar worktree, executar suíte ou adquirir trava para a consulta. Conservar o caminho normal da próxima revisão e os mutantes que o protegem. Se o intervalo puder ser atendido com uma parametrização menor do leitor existente, preferi-la.
3. Distinguir `full` legitimamente determinado pelo leitor de erro ao recuperar as provas necessárias para validar uma rodada delta. Um erro de leitura da consulta obrigatória não vira lista vazia. Não transformar uma rodada integral em delta por conta própria. Rodada inicial, integral ou delta sem junção não exige registros adicionais.
4. No procedimento executável `review_scope` de `commands/sdd-worker.md`, preservar a primeira linha com o head e a segunda com o veredito. A partir exclusivamente da lista `integration merges:` já calculada, acrescentar ao briefing passado ao revisor uma linha pronta `review-junction <sha-real> <result>` por SHA, na ordem recebida. Explicitar que todas essas linhas seguem ao revisor, além dos comandos `git show --remerge-diff <sha-real>`. No briefing de `review_delta_prompt`, usar a lista que já foi separada para apresentar o mesmo formato. Nenhuma consulta extra de escopo para compor o texto. Sem junções, a saída anterior permanece igual.
5. O revisor substitui `<result>` pela conclusão da leitura, inclusive `empty diff` quando aplicável. Formato publicado `review-junction <sha-completo> <resultado>`, uma linha ativa fora de blocos de exemplo. O resultado é obrigatório e não pode ser o marcador de preenchimento. A linha já preenchida com SHA reduz o risco de esquecimento, conforme o complemento do grill.
6. `pr-ready` lê o texto da rodada commitada no head do PR e exige o SHA integral de cada junção calculada com resultado não vazio. Usar comparação exata por campo. Uma citação solta, um abreviado, o SHA em `reviewed_head`, a linha de outro merge ou a mera repetição de uma linha não satisfazem uma junção ausente. Reaproveitar a distinção existente entre linhas de prova e exemplos sem expandir o item de cercas fora do lote. Recusar a falta com `not-ready review:` e o SHA que precisa de resultado. A correção é completar a rodada no fluxo existente.
7. Provar entrega de duas linhas no briefing realmente executado, com os SHAs calculados, e ausência de linhas em `full` e sem junções. Confirmar `ready` com os dois resultados, um deles vazio no sentido de diff. Retirar cada prova separadamente. Testar SHA do próprio head de revisão aparecendo só no frontmatter, resultado ausente, placeholder, repetição do outro SHA e registro somente em rodada anterior. Preservar os mundos de merge alheio e todas as recusas por código posterior à revisão. Adicionar um mutante que neutralize a exigência das junções. Medir somente `--only` desse mutante contra `check-worker.sh`.

**Âncoras.** O título de junções já aponta para a ADR válida e pode permanecer ali. Reapontar os símbolos deslocados do worker, do procedimento `review_scope`, de `the report`, do pedido de recibo e de `postmerge`. Conferir as sedes dos mutantes `review_base_line` se o cálculo se mover. Nenhum item alheio é resolvido por isso.

**Check.** I3 do checkpoint. Uma aprovação de `delta readiness requires every reviewed junction`, rc 0. O Check inclui a entrega do briefing real e a leitura da rodada posterior. Um teste que exercite apenas a seleção inicial não satisfaz a fatia.

**Sensor durável.** Fixture Git existente, execução do procedimento de revisão e `pr-ready` com GitHub simulado em `tests/check-worker.sh`. Mutante focal do novo requisito. O resultado escrito continua sendo julgamento do revisor. O gate mede o vínculo e a presença do resultado.

**Reversível por.** Reverter recibo, integração de leitura, briefing, contratos e mutante de I3. Os registros já emitidos podem permanecer como evidência da rodada.

### I4 — Aplicar a admissão antes de R e F nos quatro textos

**O quê.** Corrigir a orientação de admissão na origem e nos dois pontos que compram uma sessão de conserto. Estimativa de 15–30 minutos, além da suíte que o executor deva executar. Uma única fatia editorial.

**Onde.** EXEC em `templates/todo.md`, `templates/todo.pt-BR.md`, `agents/sdd-reviewer.md` e `agents/sdd-qa.md`, mais o recibo em `TODO.md` e a evidência no handoff. Os quatro textos são o escopo de conteúdo. Sincronização de espelho somente pela rota autorizada já indicada.

**Como (TDD).** Rodar a célula I4 antes de modificar os textos. No HEAD inicial a saída comprovada foi `0 0 0`, para esperado `0 4 0`. Se I3 já tiver precisado ajustar o revisor por causa das junções, medir novamente antes de I4. O Check continua vermelho porque faltam as outras fontes. Relê-las em conjunto antes e depois da mudança.

1. Na regra `Finding admission` e na variante `Admissão de achados`, explicitar que uma falha somente obtida pela injeção manual de um erro sem caminho demonstrável de uso real é limite registrado. Documentar no relatório ou handoff a condição artificial, a evidência e o limite. Não abrir TODO, `R<n>` ou `F<n>` só por essa demonstração.
2. Conservar a distinção entre injetar uma falha para reproduzir uma condição real e inventar uma condição sem ocorrência possível demonstrada. Preservar a admissão imediata de falha de segurança, perda de dados e sensor ou gate que aprova o que deixou de medir em uso real. Continuar ignorando o restante sem impacto real. Manter as regras de primeira ocorrência, recorrência e custo repetido de um passo escrito do kit.
3. Em `agents/sdd-reviewer.md`, aplicar a admissão antes de classificar e abrir um `R<n>`, inclusive para conserto de aceitação funcional. Em `agents/sdd-qa.md`, aplicá-la antes de mandar criar o `F<n>` de causa técnica, inclusive na orientação anterior à seção 4. Manter a referência comum à fonte de admissão, a reprodução dos defeitos admissíveis e o registro dos limites. Não mudar o formato do checkpoint ou as notas de qualidade por conta própria.
4. Fazer uma única leitura crítica dos quatro textos e registrar a matriz no handoff. R8 do L8b com rc injetado sem ocorrência real → limite registrado. F3 do L9c nas mesmas condições → limite registrado. Defeito reproduzível que atinge projeto real → encaminhamento normal. Segurança, perda de dados e falso verde alcançáveis em uso real → admissão imediata. Incômodo sem efeito real → ignorado. Uma simulação de condição comprovadamente real continua valendo como reprodução.

**Âncoras.** Manter ou ajustar a referência `Finding admission` do título de I4. Fazer a conferência final de todas as âncoras e dos seis recibos.

**Check.** I4 do checkpoint. `git diff -w --numstat --diff-filter=M` restrito aos quatro caminhos e comparado ao SHA inicial exige os quatro modificados com conteúdo adicionado. `git diff --check` exige ausência de problemas de whitespace. Saída `0 4 0`.

**Sensor durável.** O Check confirma os arquivos entregues e a integridade básica do diff. O mérito da regra depende da leitura da matriz registrada no handoff e da revisão do texto completo. Não há teste novo de prosa. O `check-hat.sh` já presente continua cobrando seu contrato anterior. Esta é a única verificação semântica manual da fatia, justificada pelo custo medido no L7e e pela ordem expressa do dono.

**Reversível por.** Reverter recibo e commit editorial juntos, preservando a mudança anterior de junções caso ela tenha atingido o mesmo chapéu. Reconciliar os espelhos pela instalação autorizada.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Tratar adiamento ou recusa como conserto, ou ocultar a prova que falhou | alta | Derivar a frase uma vez da disposição verificada e exercitar casos cruzados de identidade, commit e mensagem. | I1 |
| Aceitar uma edição real do achado ou repetir a escrita ao recuperar a confirmação do bot | alta | Separar a identidade recuperada da fotografia usada nas releituras. O protótipo verificou a distinção. Provar a sequência completa e as corridas na fixture. | I1 |
| Esperar somente comentários novos, reutilizar outro head ou deixar o prazo recomeçar | média | Reconsultar o corpo mais recente do bot e manter o SHA e o prazo do pedido durante a espera. Exercitar edição, retomada e prazo com relógio simulado. | I2 |
| Confundir recebimento da revisão com ausência de achados | média | Preservar a exigência de revisão limpa em prontidão e confrontar os dois consumidores do mesmo estado. | I2 |
| Consultar o intervalo seguinte e perder as junções da rodada publicada | alta | Reutilizar o cálculo do runner com a base anterior e o head que o revisor leu. O ensaio com dois intervalos confirmou a diferença. | I3 |
| Aceitar o SHA do frontmatter ou uma linha incompleta como prova de leitura | média | Entregar a linha por SHA no briefing e exigir resultado preenchido na rodada commitada. | I3 |
| Comprar sessões para erros exclusivamente artificiais ou dispensar uma falha real grave | média | Rever conjuntamente os quatro textos contra os casos medidos e os controles reais. O Check editorial mede a entrega, e o handoff registra a avaliação semântica. | I4 |

## Verificação end-to-end

Os tempos das sessões são estimativas e a condição da máquina pode variar. Não aumentar a janela da sessão. Não iniciar uma segunda suíte para acelerar. Medir a duração de cada execução, aproveitar a prova verde válida e manter somente uma execução pesada ativa. A execução completa de mutação permanece reservada à rodada final da campanha.

1. **PLAN pelo relay.** Materializar os três arquivos e o arquivo irmão de notas conforme a convenção do runner. Conferir a identidade da missão, a branch e as duas respostas, incluindo o complemento da segunda. Na raiz, executar em série `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --check "$m/checkpoint.md"`, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --red "$m/checkpoint.md"` e `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --risks "$m"`. Esperar rc 0 dos três, quatro incrementos vermelhos e vínculos válidos. Registrar a saída real de cada Check antes de EXEC. Não confundir falha ambiental de criação de fixture com vermelho funcional. Obter leitura independente APTO para a versão apresentada. Manter a aprovação vazia até o gate regular.
2. **EXEC.** Em cada sessão confirmar o vermelho da própria fatia, os controles negativos e o verde após a mudança. Rodar `bash -n` nos scripts alterados. Cumprir lint e `TEST_CMD` conforme o contrato do executor e a evidência já entregue pelo boot, em série e com `nice`. Registrar commit, recibo e saída dos Checks. O executor entrega `20-handoff-exec.md` ao final do último incremento.
3. **QA e REVIEW.** Reproduzir o ciclo de resposta antes e depois da confirmação do CodeRabbit, assegurar que o adiamento e a recusa não publiquem `Fixed in`, editar o mesmo recibo simulado e verificar prontidão separadamente. Executar a transição real da fixture de duas integrações até a rodada publicada. A retirada de cada linha deve impedir prontidão e sua reposição deve restaurá-la. Avaliar a matriz de admissão nos quatro textos. Não publicar no GitHub para executar essas provas.
4. **Fecho técnico.** Na árvore limpa, `nice -n 10 bash tests/run-all.sh` → rc 0 e `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$m/checkpoint.md"` → todos os Checks concluídos verdes. Reaproveitar somente resultados admitidos pelo kit. `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → zero fora do alvo. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → identificar os seis títulos desta missão e confirmar cada recibo pela receita acima. Não exigir que outros lotes tenham permanecido imóveis para contar estes títulos.
5. **DOCS e campanha.** Registrar em `KAIZEN_LOG.md` o antes e o depois com as contagens e durações observadas. Registrar com precisão qualquer limite residual. Conferir contrato de resposta, espera e briefing nos documentos efetivamente atingidos. O worker revalida delegação e orçamento entre atos e conserva as provas usuais de revisão, status e merge. O chore posterior só remove os itens com integração comprovada. Não executar o catálogo integral nesta missão.
