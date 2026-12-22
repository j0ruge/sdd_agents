---
missao: 20261221-l8a-os-reincidentes
data: 2026-12-21
---

# Plano — Os reincidentes

## Contexto verificado (não re-descobrir)

- Checkout da missão em `codex/l8a-os-reincidentes`. `git rev-parse HEAD origin/main` → `3a439c4af31623848e6f5883d77c94146f652b29` nas duas linhas. `git branch --show-current` → `codex/l8a-os-reincidentes`. `.sdd/config.sh` define `DEFAULT_BRANCH=main`, `TEST_CMD=tests/run-all.sh`, `JIRA_ENABLED=false`, `ADR_CHECK=block` e `OUTPUT_LANG=pt-BR`.
- `bin/sdd:1201` — `rg -n '^latest_matching\(' bin/sdd` → `1201:latest_matching() {`. O corpo passa `$pattern` sem aspas ao `ls`. `rg -n 'latest_matching ' bin/sdd` mostra consumidores de rodadas, charters, relatórios e handoffs, inclusive o padrão de nome `[1-9][0-9]-*.md`.
- `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md:88` — `rg -n 'As 16 sabotagens do leitor e as 34' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md` → linha 88. `rg -c 'R8 sabotage:' docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/checkpoint-notas.md` → `50`. A revisão r6 confirma o conserto `1a50dd42` e distingue o reteste da falta de saída auditável do EXEC.
- `docs/pipeline.md:2136` — `rg -n '^## The worker$' docs/pipeline.md` → `2136:## The worker`. `rg -n 'docs/pipeline.md#(the-worker|codex-campaigns)' README.md` → links no README. `tests/check-worker.sh` também lê o conteúdo do guia e monta cópias parciais de arquivos para seus controles.
- `bin/sdd:15112` — `rg -n 'rev-list --merges -n 1' bin/sdd` → linha 15112 de `review_base_line`. `rg -n 'a merge after the reviewed head answers full' tests/check-gates.sh` encontra o teste que hoje exige `full`. A ADR 0023 documenta essa decisão. Um teste verde que exige a conduta antiga não cobre a #553.
- `bin/sdd-worker:1735` — `rg -n 'no findings' bin/sdd-worker` encontra nessa linha a lista de corpos informativos. `git show 3abde6142c7e7a3e8a34b5646dbf595803e79aec:docs/handoffs/20261220-l7d-execucao-coordenacao-retomada/40-review-r7.md | rg 'review-disposition review 6450909798'` → disposição específica para a falta de cota. `git merge-base --is-ancestor 3abde6142c7e7a3e8a34b5646dbf595803e79aec origin/main` → rc 0. O registro local confirma a evidência do PR #628 indicada pela campanha.
- `bin/sdd-worker:2261` — `rg -n '^cmd_pr_ready\(' bin/sdd-worker` → `2261:cmd_pr_ready() {`. O runner já interpreta as linhas da checklist em `docs_checklist_rows`. O `gate_PR` procura no corpo do PR os documentos com ⛔. A ADR 0013 descreve propostas em prosa, inclusive para caminhos protegidos.
- `commands/sdd-worker.md:382` — `rg -nF 'sdd run "$1"' commands/sdd-worker.md` → lançamento via `bash -c` na linha 382. `rg -n '\$[0-9]' commands/sdd-worker.md` também mostra campos do awk e parâmetros de funções de PR. Os dois títulos distintos continuam no TODO.
- `agents/sdd-planner.md:242` — `rg -n 'A Check for an increment that files' agents/sdd-planner.md` → linha 242, regra para um incremento que registra achado. `templates/todo.pt-BR.md` documenta a retirada posterior do item resolvido. A receita necessária é para o Check do fechamento.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor bin/sdd:1201
sdd:plan-anchor docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md:88
sdd:plan-anchor docs/pipeline.md:2136
sdd:plan-anchor bin/sdd:15112
sdd:plan-anchor bin/sdd-worker:1735
sdd:plan-anchor bin/sdd-worker:2261
sdd:plan-anchor commands/sdd-worker.md:382
sdd:plan-anchor agents/sdd-planner.md:242
<!-- /sdd:plan-anchors-v1 -->

**Fila externa ao worktree.** No checkout `/home/joruge/repos/sdd_agents`, `git rev-parse HEAD` → `7f39963e486128dfed10ffd94f204516bcc83dfc`. O `campaign.md` indicado pelo dono estava modificado no disco. Nesse checkout, `git hash-object docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → `c24d07460f317f1f6f1d90ce848f8224446d6474`. `rg -n 'L8a'` nesse arquivo encontra a linha da fila com 8 itens e a seção `L8a — Os reincidentes`. Essa leitura pertence à cópia de trabalho identificada pelo blob. Não atribuir o conteúdo ao commit do checkout nem copiar a fila para a branch da missão.

## Arquitetura da mudança

**Decisão proposta para ADR.** Antes de aprovar, o relay executa `sdd adr new --slug review-scope-and-merge-evidence --spec docs/handoffs/20261221-l8a-os-reincidentes/00-missao.md`, preenche o corpo e mantém `proposed` até o aceite. A decisão revisa a cláusula de merge da ADR 0023 e explicita a prova de aplicação da ADR 0013 no merge delegado. O alcance da REVIEW depende de quais commits entraram na branch. A prontidão exige provas no HEAD efetivamente publicado. São decisões distintas do mesmo fluxo: uma rodada delta válida não libera o merge por si só. Registrar as alternativas recusadas no grill, o custo de revisar novamente código integrado e o risco de liberar texto pendente. Conservar as provas de integração e de suíte das ADRs 0028 e 0029. Alocação, redação e atualização do frontmatter são atos de PLAN.

O EXEC trabalha a partir da raiz do kit, no harness Codex da campanha. Usar Bash, Git, Python 3, jq e os dublês locais já usados nos testes. Superfície do kit, nomes das asserções e mensagens dos verbos em inglês. Artefatos de missão, commits e registro kaizen em pt-BR. Consultar as instruções da raiz e `.claude/rules/anatomia-do-agente.md`. As mudanças do lote têm fontes editáveis em `bin/`, `commands/`, `agents/`, `docs/` e `tests/`. Não há instalação no alvo nem edição de `.claude/` como incremento. Para I6, arquivos de destino protegidos são dados de um repositório de teste temporário. Em uso real, o responsável autorizado aplica o texto pelo PR.

**Triagem na main.** A leitura da base mostrou a implementação antiga ou a lacuna documental nos oito itens. Entre os precedentes estão `6c7b1df7` para ordenação de rodadas, `1ffe3448` para `review-base` e `2b01f339` para o registro de reincidência. Cada um trata um comportamento vizinho. Antes de editar, conferir a base efetiva e o teste correspondente. Se a base tiver avançado, só retirar a implementação quando houver commit integrado e teste funcional que falhe no estado defeituoso e passe com a correção. Registrar ambos e o resultado por issue. Não usar título, hash isolado ou suíte global verde como prova.

## Incrementos

**Dimensionamento Ponytail.** Fonte indicada pela campanha: https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md. Foi lida a instalação Codex em `/home/joruge/.codex/skills/ponytail/SKILL.md`. Oito incrementos bastam: o teste acompanha a alteração que prova. A classificação de cota é compartilhada pelos dois verbos, a troca de guia inclui os consumidores, e os dois títulos sobre `$N` exigem uma única edição com duas provas. A recuperação histórica da R8 fica separada das alterações de comportamento. Reutilizar os leitores, fixtures, marcadores de aprovação e suítes do kit. Sem serviço, dependência ou opção de configuração nova.

**Registro comum.** O Check exato de cada ID está no checkpoint. Os rótulos em inglês abaixo são novas asserções funcionais, emitidas apenas depois de conferir todos os casos descritos. O gate de PLAN mede o vermelho antes do EXEC. Primeiro adicionar o caso e demonstrar a falha do comportamento antigo, depois corrigir e registrar o verde e o commit. Se algum Check exceder a janela da sessão, expor o mesmo caso na fixture por invocação focal e revalidar a célula no PLAN. A rodada final é dona de mutação. Não usar `--with-mutation` nem `sdd health` neste lote.

Em cada incremento, conferir os itens abertos cuja linha ou símbolo se moveu. Reancorar no mesmo commit inclusive itens de lotes futuros, preservando título e escopo. Executar `bash tests/check-todo.sh --anchors TODO.md`. Depois do commit do conserto, registrar `RESOLVED by <hash>` no corpo do item exato conforme `templates/todo.pt-BR.md`. Fazer o registro em commit posterior para que o hash já exista. `RECURRED` conserva sua história. O checkpoint recebe o SHA verificável depois do commit. O chore de retirada não entra na tabela.

### I1 — Encontrar a última rodada sob um diretório literal (#545)

**Onde e como.** EXEC em `bin/sdd` e `tests/check-gates.sh`. Começar pela fixture de `review-base` que cria rodadas commitadas com `reviewed_head`. Colocá-la em `kit [a]` e criar ao lado `kit a` com rodada divergente para acusar seleção acidental. Criar r2 e r10 na missão literal. Invocar o `bin/sdd review-base` real e exigir a decisão da r10 correta, incluindo seu SHA. Na base, o `$pattern` permite divisão de palavras e expansão dos colchetes do diretório. Separar diretório literal do padrão de nome em `latest_matching` e conferir todos os chamadores. Preservar `sort -V`, exclusão, padrão com colchetes no nome e retorno vazio quando não houver candidato.

**Check e sensor.** I1 exige `latest round uses the literal checkout directory`. Exercitar também diretório simples, rodada ausente e exclusão do handoff refutado. **Reversão.** Reverter a alteração do leitor, dos chamadores e da fixture em conjunto.

### I2 — Ligar a evidência da R8 ao handoff da L5b (#533)

**Onde e como.** EXEC em `docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/20-handoff-exec.md` e `docs/handoffs/20261221-l8a-os-reincidentes/record-I2.md`. Conservar o resumo original e acrescentar um vínculo para o inventário. Começar pelos 50 registros `R8 sabotage:` do `checkpoint-notas.md` histórico, pelos controles antes/depois citados no handoff e pela revisão r6. Conferir commits e saídas originais recuperáveis nos registros autorizados. Para cada caso e controle anotar identidade, fonte imutável e, onde recuperáveis, comando, SHA executado, rc e saída observada. Distinguir nome do caso, resultado resumido e saída bruta. Identificar explicitamente cada campo perdido. Não inferir `rc=1` porque o texto diz que a sabotagem foi detectada. Não usar uma execução de R9 nem o reteste amostral da REVIEW como saída original de R8.

**Check e sensor.** EXEC mantém `check-r8-record.py` junto ao inventário. O verificador lê o link da seção R8, deriva a lista histórica do blob fixado, confere a cobertura individual, os controles e os vínculos a fontes. Recusa caso omitido ou duplicado, saída atribuída ao caso errado e declaração de completude com campo faltante. Um inventário fiel com lacunas pode passar o Check da entrega documental. Nessa situação a #533 continua aberta, e `record-I2.md` lista os casos para o operador da rodada final. Uma reexecução futura ganha procedência e data próprias. A checagem histórica é focal, executável pelo checkpoint, sem custo permanente na suíte de todos os projetos. **Reversão.** Reverter o vínculo histórico e os dois arquivos da missão como unidade.

### I3 — Extrair o guia e conservar a navegação (#534)

**Onde e como.** EXEC move o conteúdo operacional de `## The worker` para `docs/worker.md`. Manter no pipeline a entrada curta com link. Ajustar links relativos, índices e referências ativas em `README.md`, `CONTEXT.md`, `docs/`, `commands/` e demais consumidores encontrados por `rg`. Preservar os pontos de entrada usados pelo kit por link direto ao destino ou por âncora de encaminhamento. Não reescrever handoffs publicados para modernizar links. Migrar em `tests/check-worker.sh` os conjuntos de arquivos copiados, os seletores de seção e controles funcionais que hoje exigem o guia dentro do pipeline. Reancorar a #534 para um símbolo real no manual.

**Check e sensor.** `worker guide links resolve to their sections` verifica os destinos e headings reais para entrada do manual, campanhas Codex, verbos e prontidão. Confere a cobertura dos verbos pelo guia único. Remover um destino em fixture deve falhar mesmo que o texto do link continue no índice. **Reversão.** Voltar conteúdo, referências e leitores juntos.

### I4 — Revisar o delta após integrações da base oficial (#553)

**Onde e como.** EXEC altera `review_base_line` e `review_delta_prompt` em `bin/sdd`, instrução de `review` em `commands/sdd-worker.md`, guia já extraído e fixtures em `tests/check-gates.sh` e `tests/check-worker.sh`. Uma decisão alimenta runner e worker. Preservar os fallbacks atuais para rodada ausente, suja ou sem ancestral válido. Inspecionar todos os merges feitos na cadeia de primeiro pai da missão desde `reviewed_head`. Exigir que o HEAD revisado delimite essa cadeia sem ambiguidade e que cada pai integrado de um merge simples seja comprovadamente da história da ref oficial configurada. Comparar objetos Git; nome em mensagem de merge não prova origem. Usar a referência oficial disponível para a operação, sem promover uma branch local divergente a autoridade remota. Histórico incompleto, leitura Git falha, topologia ambígua ou merge de terceiro → `full` com motivo e SHA do merge quando identificável. Merges internos que já vieram na história da base não são merges feitos na missão.

Para todos os merges elegíveis, devolver `base=<reviewed_head>` no formato que os consumidores aceitam. Levar os SHAs de junção ao briefing do runner e ao ato do worker. O revisor passa `base=<sha>` à ferramenta existente, examina as alterações da missão e roda `git show --remerge-diff <merge>` em cada junção, inclusive quando a resolução não produz diff. Registrar alcance, junções e resultado no relatório. Manter prova de suíte e integração no HEAD efetivo.

**Check e sensor.** `review base distinguishes official and foreign merges` usa grafos Git reais: sem merge, um e dois merges oficiais, merge interno da base, mistura com terceiro nas duas ordens, origem incerta e HEAD revisado divergente. `review briefing names the integration commits` confere a decisão entregue ao ato e o foco de junção. O antigo teste que exige `full` sempre passa a exercer o merge alheio. **Reversão.** Reverter decisão e consumidores em conjunto e registrar o efeito sobre a ADR.

### I5 — Tratar a falta de cota do Copilot como revisão não realizada (#554)

**Onde e como.** EXEC em `bin/sdd-worker`, `tests/check-worker.sh` e guia do worker. Usar a classificação existente que alimenta `review-findings` e `pr-ready`. Reproduzir a mensagem documentada no TODO: `Copilot was unable to review this pull request because the user who requested the review has insufficient remaining quota`. Preservar o identificador da revisão e mostrar que o bot não revisou, conforme exige a campanha para o relato no PR. Reconhecer o aviso informativo completo do Copilot, com identidade e estado compatíveis. Corpo misto com achado técnico, autor humano, pedido de mudanças e thread com comentário continuam pelo fluxo de achados. Não usar busca genérica por `quota`.

**Check e sensor.** `copilot quota notice needs no disposition` passa pelos dois verbos com `gh` simulado, usando a identidade da review 6450909798 e todos os demais requisitos de prontidão satisfeitos. Só o aviso dispensa disposição. Um achado genuíno ainda bloqueia, e a falta de recibo Codex impede `ready` mesmo com aviso puramente informativo. **Reversão.** Reverter a regra focal e seus casos.

### I6 — Conferir cada proposta da DOCS no HEAD do PR (#555)

**Onde e como.** EXEC em `bin/sdd-worker`, leitor de checklist de `bin/sdd` se necessário para compartilhamento, `agents/sdd-docs.md`, instruções do publisher/worker e guia onde descrevem a aplicação. Reusar a semântica de `docs_checklist_rows` para headings, cercas, documentos e VS16. Ler o `45-docs.md` da missão no objeto do HEAD informado pelo snapshot do PR. Uma missão antiga sem esse artefato conserva o comportamento aplicável antes desta prova. Distinguir ausência histórica de arquivo esperado perdido ou leitura Git que falhou.

Usar a seção `<!-- sdd:proposed -->` existente. Para propostas novas, documentar a menor forma inequívoca de associar **cada** trecho literal ao caminho e ao local indicado, por seção ou contexto literal identificador. Aceitar proposta existente quando essa associação já puder ser conferida. Para forma ambígua ou contexto repetido, retornar o documento e pedir que o responsável explicite o local na proposta. Comparar o trecho completo no local indicado do blob do destino no mesmo HEAD. Duas propostas no mesmo arquivo exigem duas correspondências. Preservar no PR o registro da proposta aplicada. A alteração de redação aprovada atualiza também a proposta. Aplicação num arquivo versionado fora da pasta da missão continua sujeita à regra de revisão do novo código.

**Check e sensor.** `pr-ready checks every proposed excerpt at the PR head` monta um PR apto sob os demais critérios. Verifica rc de bloqueio e lista completa com dois documentos pendentes, aplicação parcial no mesmo arquivo, texto na seção errada, arquivo homônimo, cópia só no disco local, alteração revertida, localização ambígua e texto antigo. No positivo, todos os trechos estão nos locais certos do HEAD e `pr-ready` devolve `ready <sha>` com aquele SHA. Manter controles sem ⛔, recibo Codex ausente e HEAD trocado. **Reversão.** Reverter a verificação e o contrato de produção da proposta juntos.

### I7 — Preservar os argumentos do comando renderizado (#567 e título coincidente da L7e)

**Onde e como.** EXEC em `commands/sdd-worker.md`, `tests/check-worker.sh` e `skills/sdd-worker/CHANGELOG.md` conforme o fluxo da skill. Usar `${1}`, `${2}` etc. para parâmetros do Bash e `$(0)` no código awk onde se quer o registro inteiro. Manter a expansão intencional do argumento do comando pelo carregador. Testar o texto que o operador recebe: renderizar a fonte real com argumentos distinguíveis conforme a substituição posicional registrada no TODO, extrair os blocos e exercitá-los com executáveis locais de teste. Verificar o comando inteiro contra posicional vulnerável para proteger os demais atos.

**Provas separadas.** Para a #567, `rendered worker preserves PR arguments and awk input` exige que o bloco use o PR e a missão passados à função e que o awk leia a linha real de `sdd run stop`. Para o título da L7e, `rendered run passes the selected mission` executa o lançamento com `sdd` dublê e lê o argumento efetivamente recebido, que deve ser a missão selecionada mesmo com palavras diferentes no comando de entrada. Cada prova deve falhar isoladamente com a grafia antiga pertinente. O mesmo commit pode resolver os dois títulos somente após as duas provas. Registrar esse hash nos dois itens mantendo os títulos intactos e informar a L7e no handoff. **Reversão.** Reverter a edição e os casos de renderização juntos.

### I8 — Fazer o Check de fechamento sobreviver ao pós-merge (#618)

**Onde e como.** EXEC altera a receita em `agents/sdd-planner.md` e acrescenta um teste a `tests/test_planner_contract.py`, já executado por `tests/check-codex-runner.sh`. Ensinar a escrever um Check que liga o título exato, o hash do conserto e a prova funcional. Guardar identidade e vínculo em artefato durável da missão ou commit de registro consultável depois da retirada. Enquanto o item estiver aberto, exigir a resolução no corpo do item certo. Depois da retirada, verificar que o registro histórico vinculava exatamente aquele título ao conserto e que o commit do conserto é ancestral de HEAD. O SHA deve resolver para um commit. Ausência por si só nunca satisfaz o Check.

**Check e sensor.** Executar a receita publicada pelo planner em fixture Git. Medir o vermelho antes do conserto, o verde com item resolvido e o verde depois da retirada autorizada. Controles: título removido antes de qualquer resolução, `RESOLVED by` no vizinho, SHA desconhecido, conserto em branch não ancestral e item reaberto. O teste focal `PlannerContractTest.test_resolved_todo_after_cleanup` verifica rc e resultado de cada estado. Aplicar a mesma convenção aos registros de fechamento deste lote, conservando intacta a regra de `RECURRED` para achados novos. **Reversão.** Reverter a receita e o teste de contrato.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Checkout vizinho satisfaz o glob por acidente | média | Fixture com diretórios concorrentes e SHAs distintos | I1 |
| Lacuna da R8 é confundida com prova recuperada | alta | Identificar caso e procedência, manter a issue aberta enquanto incompleta | I2 |
| Extração quebra links ou deixa controles lendo a cópia antiga | alta | Migrar destinos, fixtures e controles ativos no mesmo incremento | I3 |
| Merge alheio fica escondido atrás de um merge oficial mais recente | média | Examinar toda a cadeia da missão e registrar o merge que exige rodada integral | I4 |
| Um achado real menciona cota | média | Vincular identidade e mensagem completa, exercitar corpo misto | I5 |
| Uma das várias propostas encontra texto coincidente no lugar errado | alta | Conferir trecho e local para todas as propostas no blob publicado | I6 |
| Corrigir o bloco de PR deixa o lançamento com missão errada | média | Executar as duas jornadas após renderizar com argumentos | I7 |
| A simples remoção do TODO simula fechamento | média | Exigir vínculo histórico e ancestralidade no controle pós-merge | I8 |

## Verificação end-to-end

O relay executa, na raiz e depois de materializar os arquivos, `bash tests/check-checkpoint.sh --check docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`, `bash tests/check-checkpoint.sh --red docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` e `bash tests/check-checkpoint.sh --risks docs/handoffs/20261221-l8a-os-reincidentes`. Registrar os rc reais, o antes observado de cada célula e o readback independente. Corrigir qualquer recusa antes de apresentar a versão para aprovação. Alocar a ADR e conferir `sdd adr check --mission 20261221-l8a-os-reincidentes --phase plan`.

No HEAD da entrega, rodar `bash tests/run-all.sh` no ambiente normal do kit, sem mutação, e `bash tests/check-checkpoint.sh --green docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`. Esperado: suíte funcional rc 0 e todos os Checks `done` verdes. Registrar skips reais. QA exercita os verbos públicos com checkout e PR simulados. REVIEW confere a junção, os documentos no SHA e as duas provas do item sobreposto. DOCS atualiza o `KAIZEN_LOG.md`. O handoff final dá para cada issue o hash, a prova e a situação. Para #533, informar exatamente o que foi recuperado e o que segue aberto. O pós-merge usa essa relação para a retirada, a catraca e o espelho.
