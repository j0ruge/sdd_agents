---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
data: 2026-12-27
---

# Plano — Threads respondidos e orientações do worker

## Contexto verificado (não re-descobrir)

### Árvore e contrato

- Raiz — `git rev-parse --show-toplevel` → `/home/joruge/repos/sdd_agents-l7e`. `git branch --show-current` → `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`. `git rev-parse HEAD` → `5dc7bdfe6cb75415f85bf00d2c6ec2d31a50797a`. `git --no-optional-locks status --porcelain` → saída vazia durante o planejamento.
- `grep -E '^(DEFAULT_BRANCH|TEST_CMD|OUTPUT_LANG|JIRA_ENABLED)=' .sdd/config.sh` → `DEFAULT_BRANCH="main"`, `TEST_CMD="tests/run-all.sh"`, `JIRA_ENABLED=false`, `OUTPUT_LANG="pt-BR"`. A base deste kit é `main`. A superfície do kit, inclusive os testes e as mensagens, é inglês. Os artefatos da missão e commits são em português.
- `git --version` → `git version 2.43.0`. `bash --version | head -1` → `GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)`. `jq --version` → `jq-1.7`. `shellcheck --version | head -2` → `ShellCheck - shell script analysis tool` e `version: 0.10.0`.
- `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` → `ok    anchors: 42 measured, 0 off target`, rc 0. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` → saída vazia, rc 0.
- `grep -nE '^- \[ \] \*\*(O LOW de comportamento|O .pr-ready. conta|A parada .conflict.|No alvo, o checkout|Sob merge delegado)' TODO.md | cut -d: -f1` → `47 56 65 149 157`, uma linha por resultado. São `TODO.md:47`, `TODO.md:56`, `TODO.md:65`, `TODO.md:149` e `TODO.md:157`, na ordem da tabela de fechamento abaixo.

### Prova dos threads

- `grep -nE '^(gh_review_threads|review_findings_ready|review_disposition_commit|review_thread_stage|review_resolve_thread|cmd_review_findings)\(' bin/sdd-worker` → `1796:gh_review_threads`, `1910:review_disposition_commit`, `1968:review_findings_ready`, `2050:review_thread_stage`, `2070:review_resolve_thread`, `2108:cmd_review_findings`. Pontos de entrada em `bin/sdd-worker:1796`, `bin/sdd-worker:1910`, `bin/sdd-worker:1968`, `bin/sdd-worker:2050`, `bin/sdd-worker:2070` e `bin/sdd-worker:2108`.
- `grep -n 'isResolved' bin/sdd-worker | grep -E '^(1803|2054|2147):'` → a consulta traz `id isResolved comments(first:2)` em `bin/sdd-worker:1803`, a classificação antecipa `elif .isResolved then "resolved"` em `bin/sdd-worker:2054` e a seleção exige `.isResolved == false` em `bin/sdd-worker:2147`. Só retirar o filtro da seleção não basta.
- `sed -n '1757,1794p;1827,1855p' bin/sdd-worker` → `gh_review_comments` relê páginas longas, confere prefixo e IDs. `review_finding_record` calcula a identidade de thread com `{id, comment: .comments.nodes[0]}`. Os novos dados de autoria não devem mudar essa identidade.
- `sed -n '1910,1924p;1944,1967p;1982,2038p' bin/sdd-worker` → o commit da disposição é único para tipo, ID e fingerprint, exige motivo, commit real e ancestralidade. A prova dos tratados considera disposição atual, histórico, resposta exata, confirmação terminal do CodeRabbit e follow-ups. O ramo de um único comentário já existe em `review_resolved_proof`.
- `grep -nE '^(thread_fixture|prose_missing)\(|an unrelated bot finding closed|a surviving bot comment alone|resolved-valid\|resolved-absent' tests/check-worker.sh | cut -d: -f1` → `3410 3763 3771 3851 4433`. Ver `tests/check-worker.sh:3410`, `tests/check-worker.sh:3763`, `tests/check-worker.sh:3771`, `tests/check-worker.sh:3851` e `tests/check-worker.sh:4433`. Há controles positivos antigos sem evidência suficiente para a nova regra.
- `sed -n '1877,1933p;3518,3624p' tests/check-worker.sh` → o dublê de `gh` autentica `worker-account`, registra `reply` e `resolve` em `review-events` e simula alterações de thread e HEAD durante o ato.
- Reprodução local em Bash, sem acesso ao GitHub, com o código do HEAD e histórico vazio. O comando abaixo imprimiu `rc=0` e `resolved`. Trata-se do predicado interno com uma fixture, sem reivindicar nova medição do PR remoto.

```bash
source <(sed -n '1847,2060p' bin/sdd-worker)
source <(sed -n '/^thread_fixture() {/,/^}/p' tests/check-worker.sh)
GH_REVIEWS='[]'
GH_THREADS=$(thread_fixture Bot | jq -c '.data.repository.pullRequest.reviewThreads.nodes | .[0] += {isResolved:true,resolvedBy:{login:"reviewer"}}')
review_findings_ready . o/r 458 HEAD "" . '{"thread":{},"comment":{}}'
echo "rc=$?"
review_thread_stage "$(jq -c '.[0]' <<< "$GH_THREADS")" worker-account dummy
```

### Procedimento e mensagens

- `grep -nE 'Never in the checkout|^## The transitions|Fix what the round finds|^Run .*review-findings .*--resolve|^3\. .*conflict' commands/sdd-worker.md | cut -d: -f1` → `111 120 681 690 912`. O passo 5 em `commands/sdd-worker.md:111` nomeia a árvore do kit. As transições começam em `commands/sdd-worker.md:120`. O conserto da rodada está em `commands/sdd-worker.md:681`, o `--resolve` em `commands/sdd-worker.md:690` e a parada em `commands/sdd-worker.md:912`.
- `grep -n '^| F6 |' docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md | cut -c1-35` → `21:| F6 | O worker (W1–W7) | **co`. A exceção é a linha de estado `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md:21`.
- `grep -n 'only the merge is left' bin/sdd | cut -d: -f1` → `9823` e `11721`. São o término de `status` em `bin/sdd:9823` e de `run` em `bin/sdd:11721`. `grep -n 'REVIEW_PROSE_MIN_GRADE:=B' bin/sdd` → `224` e o valor padrão `B` em `bin/sdd:224`. `grep -n 'every row must read A' bin/sdd-worker` → a recusa por nota em `bin/sdd-worker:2297`.
- `grep -n 'reminder: pipeline complete' tests/check-kaizen.sh` → `1287:echo "== reminder: pipeline complete points at the judge =="`. A fixture em `tests/check-kaizen.sh:1287` já executa os dois comandos com missão completa e valida `sdd close`. `sed -n '1310,1332p' tests/check-kaizen.sh` → tabela de notas A, execução de `run` e `status`, asserções do aviso pós-merge.
- `grep -n 'threads.*every page\|For a single bot finding' docs/worker.md` → `459` e `562`. Sincronizar o item de prontidão em `docs/worker.md:459` e a descrição da escrita em `docs/worker.md:562`.
- `grep -n 'review thread is open' docs/adr/0022*` → `101` e `no review thread is open` em `docs/adr/0022-the-worker-is-a-session-orchestrator.md:101`. `grep -n 'resolves threads only' docs/adr/0027*` → `34` e `resolves threads only with evidence` em `docs/adr/0027-worker-campaign-evidence.md:34`.
- `grep -c 'resolved threads require PR author evidence' tests/check-worker.sh`, `grep -c 'worker guidance covers the round and checkout boundaries' tests/check-worker.sh` e `grep -c 'run and status point to review below A' tests/check-kaizen.sh` → `0`, `0`, `0`. Confirma ausência das asserções planejadas. O vermelho funcional ainda deve ser medido.

### Evidência externa à árvore da missão

- Em 27/12/2026, `git -C /home/joruge/repos/sdd_agents rev-parse HEAD` → `7f39963e486128dfed10ffd94f204516bcc83dfc`. Para os comandos seguintes, `a=/home/joruge/repos/sdd_agents` e `f=docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. `git -C "$a" --no-optional-locks status --short -- "$f"` → ` M docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`. A fila canônica é a cópia de trabalho indicada pelo dono. `git -C "$a" hash-object "$f"` → `1dcc6787f2b49f4f1ff75fa73c3c761a7cb66fc2`. Esse é o identificador do conteúdo lido, sem atribuir ao commit o arquivo modificado.
- Predicado da fila — `grep -A6 '^#### L7e' "$a/$f" | sed -n 's/^- \[ \] //p' | while IFS= read -r t; do grep -Fc -- "- [ ] **$t**" TODO.md; done` → cinco linhas com `1`. A tabela canônica nomeia L7e com cinco itens e teto `-`. O tópico fixa a autonomia máxima `full`. Não editar esse checkout nesta missão.
- Predicado histórico — `git -C /home/joruge/repos/sdd_agents show 7f39963e486128dfed10ffd94f204516bcc83dfc:commands/sdd-worker.md | sed -n '136,138p'` → o parágrafo reproduzido literalmente em I2. `git -C /home/joruge/repos/sdd_agents show 7f39963e486128dfed10ffd94f204516bcc83dfc:TODO.md | grep 'RECURRED 1: expiry_guardian/20261220-vdr'` → `RECURRED 1: expiry_guardian/20261220-vdr-catalogo-de-equipamentos (2026-12-21)`. `git merge-base --is-ancestor 7f39963e HEAD` nesta árvore → rc 1. Aproveitar apenas a redação solicitada e o registro da reincidência no item correspondente, sem integrar o commit inteiro.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor TODO.md:47
sdd:plan-anchor TODO.md:56
sdd:plan-anchor TODO.md:65
sdd:plan-anchor TODO.md:149
sdd:plan-anchor TODO.md:157
sdd:plan-anchor bin/sdd-worker:1796
sdd:plan-anchor bin/sdd-worker:1803
sdd:plan-anchor bin/sdd-worker:1910
sdd:plan-anchor bin/sdd-worker:1968
sdd:plan-anchor bin/sdd-worker:2050
sdd:plan-anchor bin/sdd-worker:2054
sdd:plan-anchor bin/sdd-worker:2070
sdd:plan-anchor bin/sdd-worker:2108
sdd:plan-anchor bin/sdd-worker:2147
sdd:plan-anchor bin/sdd-worker:2297
sdd:plan-anchor tests/check-worker.sh:3410
sdd:plan-anchor tests/check-worker.sh:3763
sdd:plan-anchor tests/check-worker.sh:3771
sdd:plan-anchor tests/check-worker.sh:3851
sdd:plan-anchor tests/check-worker.sh:4433
sdd:plan-anchor commands/sdd-worker.md:111
sdd:plan-anchor commands/sdd-worker.md:120
sdd:plan-anchor commands/sdd-worker.md:681
sdd:plan-anchor commands/sdd-worker.md:690
sdd:plan-anchor commands/sdd-worker.md:912
sdd:plan-anchor docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md:21
sdd:plan-anchor bin/sdd:224
sdd:plan-anchor bin/sdd:9823
sdd:plan-anchor bin/sdd:11721
sdd:plan-anchor tests/check-kaizen.sh:1287
sdd:plan-anchor docs/worker.md:459
sdd:plan-anchor docs/worker.md:562
sdd:plan-anchor docs/adr/0022-the-worker-is-a-session-orchestrator.md:101
sdd:plan-anchor docs/adr/0027-worker-campaign-evidence.md:34
<!-- /sdd:plan-anchors-v1 -->

## Arquitetura da mudança

I1 conserva a decisão de prontidão por artefatos da ADR 0022 §5 e a exigência de evidência da ADR 0027. Corrige o significado operacional de conversa tratada e reutiliza o único verbo de resposta autorizado. Não muda os níveis ou os donos dos atos. `adr: none`.

O inventário de threads já pagina a consulta GraphQL e completa os comentários dos threads longos. Obter nessa consulta a identidade do autor do PR e `resolvedBy`. Usar a identidade do PR para julgar participação e `review_reply_login` para verificar a conta autenticada antes de escrever. Não confundir as duas. Preservar o fingerprint atual e as regras de histórico.

O predicado de prontidão e a decisão final de `--resolve` continuam compartilhando `review_findings_ready`. A resposta automática é uma extensão pequena do caminho existente de `review_resolve_thread`. I2 altera o procedimento e a comunicação final, sem criar outro leitor de notas ou gate. O parágrafo condicional das mensagens explica o que fazer quando a rodada mais nova está abaixo de A.

São consertos pontuais em caminhos existentes. Não há frente nova, dependência, serviço ou mudança de arquitetura que peça comparação de plataformas.

### Execução e limites

Trabalhar com Bash na raiz indicada. Não há instalação necessária. Usar `m=docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker` e `kit=/home/joruge/.wt/sdd-runtime-l7e`. O harness da campanha é Codex. O frontmatter de `agents/sdd-executor.md` do runtime declara `writes: ""` e o executor pode editar os fontes do incremento. O de `agents/sdd-docs.md` cobre `docs/**` e `KAIZEN_LOG.md`. Não editar `.claude/` ou o checkout canônico.

Antes de editar, verificar credenciais e preservar alterações alheias. Uma suíte por vez com `nice -n 10`. A suíte já divide os sensores em paralelo, em cerca de 7 min: não exportar `SDD_TEST_JOBS`, que a faria levar cerca de 30. `TMPDIR`, `TEMP` e `TMP` ficam fora das worktrees. Se um teste esperar outro processo, usar espera limitada pela condição efetiva com folga para máquina carregada e limpeza mesmo em falha. Não adicionar esperas aos testes que só comparam artefatos.

No aceite, o relay usa o sensor do runtime com `--check`, `--risks` e `--red` sobre os arquivos materializados, exige rc 0 e os dois IDs vermelhos, e registra o resultado no critério d. O readback independente e as âncoras da versão final fecham o aceite antes da aprovação.

## Incrementos

A tabela executável vive em `checkpoint.md`. A revisão conjunta com o [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md), lido em `/home/joruge/.codex/skills/ponytail/SKILL.md`, manteve duas fatias. A leitura e a resposta do mesmo thread exigem a mesma fixture e cabem em I1. Os quatro ajustes de comunicação compartilham o procedimento e a fixture de missão completa em I2. Foram descartados o desenho antigo de oito incrementos, um formato novo de disposição, um novo verbo, um segundo parser de notas, um Check por frase e um sensor de recibos próprio da missão. Os Checks ficam na forma simples da L9b e da L9c, que a suíte verde responde sem rodar o sensor de novo.

### Fechamento dos itens da campanha

| Ordem | Título exato no TODO.md | Incremento |
|---|---|---|
| 1 | O LOW de comportamento que a rodada do worker manda ao chore volta como achado do Codex | I2 |
| 2 | O `pr-ready` conta como fechado o thread que o próprio bot resolveu, sem resposta do worker | I1 |
| 3 | A parada `conflict` do worker leva ao dono a linha de estado que os dois lados reescreveram | I2 |
| 4 | No alvo, o checkout da campanha é o da missão, e uma linha do journal durante o run para a fase | I2 |
| 5 | Sob merge delegado, o run diz que só falta o merge com a REVIEW em B, e o `pr-ready` recusa | I2 |

EXEC faz o commit do conserto de cada incremento. Em seguida, acrescenta `RESOLVED by <SHA-do-conserto>` no corpo de cada item correspondente, dentro dos limites do template, e commita. Preservar títulos e reincidências. Em I2, acrescentar ao item 5 a reincidência de 21/12, se ainda faltar. O commit da célula identifica o conserto. Atualizar o checkpoint por último. `bash tests/check-todo.sh --resolved TODO.md` confere os marcadores. Não apagar itens nem baixar a catraca: isso é da limpeza depois do merge.

### I1 — Exigir prova do autor e responder ao bot sem reabrir

**O quê:** eliminar o falso verde de um thread resolvido por terceiro sem participação posterior do autor do PR. Completar com segurança a resposta automática permitida.

**Onde:** EXEC em `bin/sdd-worker`, `tests/check-worker.sh`, `commands/sdd-worker.md`, `docs/worker.md` e `TODO.md`. Para a cobertura da condição nova, `tests/check-mutation.sh` apenas se necessário para provar que a guarda não pode ser removida. Evidências no diretório da missão.

**Como (TDD):**

1. Começar pelos mundos de `thread_fixture`, `serve`, `ready_is`, `finding_worker`, `record_finding` e `land`. Ajustar o dublê de `gh` para fornecer os campos consultados e conferir que a consulta realmente os pede. Derivar os controles positivos gerais como resolvidos pelo autor ou efetivamente respondidos. Não fazer o dublê fabricar respostas ausentes para salvar uma asserção.
2. Provar o vermelho com um PR em que os outros requisitos passam, autor `worker-account`, bot diferente, `isResolved=true` e um único comentário do bot. `pr-ready` precisa sair 1 com `not-ready threads:` e o ID `thread_A`. Repetir com resolução por outra pessoa e com resposta apenas de terceiro. O comentário inicial escrito pelo autor do PR não conta como resposta.
3. Provar o verde do thread resolvido pelo próprio autor e do resolvido por terceiro com resposta do autor depois do inicial, inclusive em página posterior. Um `resolvedBy` ausente ou nulo não prova resolução pelo autor. Não comparar duas identidades ausentes como iguais. Ausência de participação verificável mantém a recusa. Página estruturalmente ilegível conserva rc 3. Não transformar um caso ambíguo em permissão de escrita.
4. Ajustar só os controles que hoje esperam `ready` pelo defeito. Examinar `f-edited-original-unclaimed`, `f-removed-reply-unclaimed`, `f-followups-unclaimed`, `resolved-valid` e `resolved-absent` segundo os autores e comentários reais de cada fixture. Um thread sem o campo de comentários não prova uma resposta. Preservar o inventário válido que a API já admite e a recusa de metadados malformados. Manter os casos legítimos explicitando a prova de resolução pelo autor quando apropriado.
5. Medir `--resolve` com bot, um comentário, fechamento por terceiro, conta autenticada igual ao autor do PR e disposição válida na rodada publicada. Esperar uma única chamada `addPullRequestReviewThreadReply` com `Fixed in <sha> (finding <fp>).`, releitura da resposta exata no mesmo thread ainda resolvido e nenhum `resolveReviewThread` ou `unresolveReviewThread`. Repetir a chamada e provar que não duplica. Sem disposição, com SHA inválido, conta divergente, comentário humano, autoria ambígua ou conversa adicional não reconciliada, exigir ausência de escrita. Testar alteração na releitura e mudança de HEAD com os controles de corrida existentes.
6. Consultar a autoria do PR e `resolvedBy` em `gh_review_threads` sem perder a paginação, as verificações de integridade e os comentários completos. Aplicar a exigência de participação a todos os threads encerrados por terceiro, inclusive os sem disposição. Procurar o autor nos comentários posteriores ao primeiro. Conservar a recusa dos abertos e a reconciliação específica dos tratados. O novo predicado não dispensa nenhuma prova anterior.
7. Em `cmd_review_findings`, `review_thread_stage` e `review_resolve_thread`, permitir a passagem pelo caminho existente de resposta somente no caso novo autorizado. O estado encerrado originalmente deve ser distinguível na releitura para verificar o conteúdo e sair sem tentar resolver de novo. Preservar o caminho dos abertos, o controle de HEAD, o histórico, a posição dos follow-ups e a decisão final sobre inventário fresco. Não alterar a identidade do achado nem afrouxar `review_resolved_proof`.
8. No ato `review`, exigir conferência do conserto demonstrável antes de oferecer o thread ao `--resolve`. Se o lote de disposições tornar incerta uma resposta automática, não invocar a escrita até esclarecer. O formato atual verifica o commit e o vínculo com o achado. A decisão do grill atribui a confirmação semântica ao ato. Atualizar `docs/worker.md` com a diferença entre provar prontidão e autorizar resposta. Manter os casos humanos ou ambíguos para o autor.
9. Executar os controles existentes de thread aberto, disposição histórica, comentário deslocado, resposta editada, confirmação do CodeRabbit e follow-ups. Demonstrar em cópia que retirar a exigência nova volta a aceitar o caso do bot e torna o teste vermelho. Se introduzir o mutante específico, conferir a aplicação e usar somente `nice -n 10 bash tests/check-mutation.sh --only WORKER_resolved_without_author check-worker.sh` com o slug registrado. Não executar o catálogo.
10. Reancorar no próprio commit os itens abertos cujo símbolo foi editado ou deslocado mais de dez linhas. Conferir `reviewThreads`, `review_dispositions`, `changed after its disposition`, `review_reply_body`, `Fixed in` e os itens posteriores de `bin/sdd-worker`. Em `commands/sdd-worker.md`, conferir `Fix what the round finds`, `wait for its receipt`, `postmerge` e `conflict`. Não resolver os achados vizinhos. Executar `bash tests/check-todo.sh --anchors TODO.md`.

**Check:** célula I1 do checkpoint. A asserção agrupada `resolved threads require PR author evidence` só passa se os controles de leitura e escrita acima forem satisfeitos. O resultado esperado é `0 1`. Antes da mudança, a reprodução aceita o fechamento sem resposta e a asserção está ausente. Registrar o vermelho real da célula e o vermelho comportamental da fixture antes da correção.

**Sensor durável:** `tests/check-worker.sh`, já executado pela suíte do kit. A fixture usa a API simulada e o registro de chamadas, sem escrever em PR real.

**Reversível por:** reverter os commits de I1 em ordem inversa, preservando as alterações independentes de I2 caso já exista. Não apagar respostas históricas.

### I2 — Corrigir as orientações da rodada e o fim do pipeline

**O quê:** reunir os quatro ajustes de comunicação, preservando a máquina de estados e as regras de nota existentes.

**Onde:** EXEC em `commands/sdd-worker.md`, `bin/sdd`, `tests/check-worker.sh`, `tests/check-kaizen.sh`, `docs/worker.md` e `TODO.md`. DOCS confere a documentação afetada e registra `KAIZEN_LOG.md` e `45-docs.md`.

**Como (TDD):**

1. Partir do disco deixado por I1. Acrescentar uma asserção agrupada `worker guidance covers the round and checkout boundaries` ao mecanismo de leitura de seções de `tests/check-worker.sh`. Reutilizar os controles de cópia sabotada. Exigir que as orientações estejam na seção aplicável e que retirar uma regra material faça o grupo falhar. Uma asserção para o procedimento, sem congelar cada frase.
2. Na missão completa de `tests/check-kaizen.sh`, conservar a rodada A e criar uma rodada mais nova válida com `Documentation` em B, demais critérios em A e piso B. Garantir que a fixture realmente atingiu a saída completa com rc 0. Comparar `run` e `status`, exigir `pipeline complete`, a indicação condicional de `review` e a ausência da promessa `only the merge is left` nesse cenário. Preservar o aviso `sdd close` e o lembrete de kaizen. Manter o controle de rodada A sem afirmar falsamente que recebeu B. A asserção conjunta chama-se `run and status point to review below A`.
3. Em `### review`, explicitar que um LOW com entrada e resultado incorreto demonstráveis entra na leva da rodada corrente com teste. Não abrir rodada exclusivamente por esse LOW. Só prosa ou registro ficam para depois. Ignorar o que não atinge projeto real, conforme a regra de admissão. Manter os deveres de revisão do novo HEAD quando o código mudar.
4. Em `## The five stops`, restringir a exceção adicional de `conflict` à linha F6 de `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`. Autorizar a união somente quando preservar fatos e pendências de ambos os lados. Nomear a resolução no commit de merge e no diário. Ambiguidade, perda de informação ou outro trecho continuam parando. Ajustar a referência à exceção no ato `review`. Não editar a gaveta para simular um conflito.
5. No passo 5 de `## The loop`, proteger, durante toda a vida do run, tanto o checkout do kit já citado quanto o checkout onde a missão roda. Se a campanha compartilhar essa árvore, guardar as linhas fora dela e anexá-las depois do fim do processo, preservando instante, ordem e resultado. Não criar arquivo de estado ou mecanismo novo de coordenação.
6. Após a tabela de `## The transitions`, usar literalmente o parágrafo do commit local `7f39963e` transcrito abaixo. Preservar a obrigação de tratar o ato `pr` depois de um run bem-sucedido e consultar `pr-ready` no head publicado.

```text
`pipeline complete` confirms the PR is open. The runner can accept B for configured prose criteria.
To report the PR as ready to merge, require `ready <sha>` from `sdd-worker pr-ready <mission-dir> <pr>`
on the published head. If it reports a grade below A, resume `review`.
```

7. Nas duas mensagens finais de `bin/sdd`, manter o prefixo reconhecível `pipeline complete` e trocar a promessa incondicional de merge por orientação explícita, por exemplo `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` A condição está no texto e vale para a rodada mais nova. Isso cobre B sem nova lógica de decisão, sem acusar B numa rodada A e sem chamar `gh` ou o worker pelo runner. Preservar cores, rc, URL, `post_merge_hint` e `kaizen_reminder`. Não alterar `allows run`.
8. Sincronizar as passagens correspondentes de `docs/worker.md`. A exceção de F6 é uma autorização específica do dono neste lote. Documentar seu limite junto à regra de parada. Não ampliar a exceção a arquivos de estado em geral. Se a atualização da anatomia das seções 4 e 7 for necessária para manter o texto vivo coerente, EXEC grava a redação exata em `$m/anatomy-proposal.md`, sem editar `.claude/rules/anatomia-do-agente.md`. DOCS registra a proposta em `45-docs.md` para aplicação pelo mantenedor autorizado no PR, conforme a regra de documentos protegidos. Não registrar como aplicada sem conferência no HEAD.
9. Depois de I1, medir novamente as posições dos itens abertos em `commands/sdd-worker.md`, sobretudo `journal.md`, `A failed preflight`, `preflight_output`, `before pushing`, `Fix what the round finds`, `wait for its receipt`, `postmerge` e `conflict`. Em `bin/sdd`, conferir `pipeline complete`, `approval_check_changes` e os itens de fechamento posteriores às mensagens. Reancorar os símbolos editados ou movidos além da tolerância no commit de I2. Rodar `bash tests/check-todo.sh --anchors TODO.md` e `bash tests/check-todo.sh --check TODO.md`.

**Check:** célula I2 do checkpoint. Exige o grupo de procedimento em `check-worker.sh`, e a comparação das duas saídas em `check-kaizen.sh`. Esperado `0 1 0 1`. O HEAD contém duas promessas de merge imediato e nenhuma das duas asserções novas. Medir o vermelho da fixture após I1 antes de editar as mensagens.

**Sensor durável:** os dois sensores existentes já fazem parte de `tests/run-all.sh`. As regras de julgamento da sessão são verificadas em suas seções com sabotagem. A comunicação do runner é exercitada pelos comandos reais na fixture.

**Reversível por:** reverter os commits de I2 em ordem inversa. I1 continua verificável e independente das mensagens.

### Quando parar de consertar

Decisão do dono de 25/12/2026, repetida na L9c: caso que só acontece provocado à mão, e que não atinge nenhum projeto real, vira limite registrado, sem conserto e sem item no `TODO.md`. Continuam exigindo conserto a falha de segurança, a perda de dado e o gate que aprova o que não mediu. No terceiro conserto da mesma parte, parar e redesenhar.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Uma resposta de terceiro ou o comentário inicial ser confundido com participação do autor | alta | Comparar identidade verificável e posição no thread completo. Manter o ID na recusa. A reprodução de PLAN passou indevidamente com rc 0. | I1 |
| Permitir o thread já encerrado desviar das provas históricas ou escrever em conversa humana | média | Conservar as provas atuais e limitar a escrita ao achado único de bot com disposição, autor autenticado e releitura íntegra. A classificação atual reproduzida em PLAN retornou `resolved` antes da prova. | I1 |
| Chamar de conserto uma disposição que apenas adiou o achado | média | O ato confere o conserto antes de pedir a escrita. Se houver dúvida, interrompe a automação daquele tratamento. A distinção automática permanece fora deste lote por decisão do grill. | I1 |
| Uma orientação ampla demais autorizar perda de fatos em F6 ou escrita na árvore em uso | média | Delimitar a linha, preservar fatos e pendências, registrar a união e adiar o diário nas duas árvores protegidas. A ambiguidade permanece uma parada. | I2 |
| O fim do pipeline continuar sendo lido como permissão de merge | alta | Substituir as duas promessas medidas no HEAD pela instrução condicional que nomeia `pr-ready` e `review`, preservando o piso do runner. | I2 |

## Verificação end-to-end

1. Em cada incremento, antes do commit, executar `bash -n` nos scripts tocados, `shellcheck -S warning` neles e `git diff --check`. Exigir rc 0. Registrar o teste vermelho pelo motivo certo, o verde, os controles sabotados e a duração.
2. Com os dois incrementos concluídos, com a árvore limpa e prioridade reduzida, executar `nice -n 10 bash tests/run-all.sh`. Exigir rc 0. Executar logo depois, no mesmo commit, `nice -n 10 bash "$kit/tests/check-checkpoint.sh" --green "$m/checkpoint.md"` e exigir os dois Checks verdes. Não iniciar outra suíte enquanto a anterior estiver viva.
3. Conferir `bash tests/check-todo.sh --anchors TODO.md`, `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --resolved TODO.md`. Exigir os cinco títulos exatos vinculados aos commits de conserto, sem remoção antecipada.
4. QA mantém a rota normal, pois as mensagens chegam ao operador. Reexecutar as jornadas de prontidão e saída em fixtures locais, mantendo `gh` simulado. REVIEW verifica os controles históricos, a ausência de escrita indevida, a condição de F6 e o próximo ato. Não usar um PR real como fixture.
5. EXEC produz seu handoff pelo fluxo normal. DOCS registra no `KAIZEN_LOG.md` o antes e depois medido, incluindo o falso verde reproduzido e a cobertura das duas saídas. Conferir os documentos após a edição e registrar o drift em `45-docs.md`. A campanha deixa o catálogo completo de mutação e a limpeza dos itens para a rodada autorizada. Não executar `sdd health` para carimbar esta missão.
