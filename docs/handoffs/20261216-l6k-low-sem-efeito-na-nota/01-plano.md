---
missao: 20261216-l6k-low-sem-efeito-na-nota
data: 2026-12-16
---

# Plano — Destino do LOW que preserva a nota

## Contexto verificado (não re-descobrir)

- `git branch --show-current` → `codex/l6k-low-sem-efeito-na-nota`. `git rev-parse --short HEAD` → `02b7edfe`. `rg -n '^DEFAULT_BRANCH=|^TEST_CMD=|^JIRA_ENABLED=|^OUTPUT_LANG=' .sdd/config.sh` → base `main`, suíte `tests/run-all.sh`, Jira desligado e artefatos em `pt-BR`.
- A fila canônica reserva uma missão à #377. `rg -n 'L6k — O LOW|◆ O revisor não tem destino' /home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` → seção L6k na linha 286 e decisão na 288. O insumo do relay está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6k-plan-input.md`.
- `rg -n 'MEDIUM/LOW, cheap|cheap MEDIUM/LOW|MEDIUM/LOW baratos' agents/sdd-reviewer.md docs/pipeline.md templates/review.md templates/checkpoint.md CONTEXT.md` → agente 170 e 356, manual 482, modelo de revisão 110, modelo de checkpoint 102 e verbete `Laço REVIEW⇄EXEC` na linha 48. `rg -n 'a finding that is prose alone' bin/sdd` → 3929, no texto entregue à REVIEW. Essa frase também precisa distinguir o LOW de forma encerrado no relatório.
- `rg -n 'LOW .behavior. finding|LOW .form. finding lowers' ~/.codex/skills/codereview/references/report-template.md` → a régua de `Documentation` põe LOW `behavior` em B e declara que LOW `form` preserva `Documentation` e `Overall`. `rg -n "owner's bar is higher" docs/pipeline.md` → 2646, a regra de merge do worker exige A em cada critério.
- Para repetir a leitura histórica, use `h=/home/joruge/repos/warehouse_explorer_web/docs/handoffs/20261028-whf-162-jdb-na-descricao`. `rg -n '11 LOW' "$h/40-review-r1.md"` → 18. `rg -n 'LOW sem conserto' "$h/40-review-r2.md"` → 165, achados #3 e #4 ficam no relatório. `rg -n '6 LOW sem|^\| Documentation \| B' "$h/40-review-r3.md"` → resumo e nota B. `rg -n '42 testes' "$h/50-pr.md"` → gate com nove suítes, 42 testes e rc 0.
- `git ls-files '*sdd-reviewer*'` → `agents/sdd-reviewer.md` e `.claude/agents/sdd-reviewer.md`. `cmp -s agents/sdd-reviewer.md .claude/agents/sdd-reviewer.md; echo $?` → `0` no HEAD. `rg -n 'Codex cannot read the .*hat' bin/sdd` → a checagem Codex consulta `$SDD_HOME/agents/`. `rg -n 'Quem sincroniza o espelho' CLAUDE.md` → 272, instalação documentada pelo kit.
- `rg -n 'the reviewer compares the findings' tests/check-templates.sh` → 927, asserção existente sobre as instruções do chapéu. `rg -n 'run "template contract"' tests/run-all.sh` → 375, o sensor já pertence à suíte. `rg -n 'O revisor não tem destino|O manual do pipeline acumula' TODO.md` → itens nas linhas 248 e 210, com âncoras nas superfícies que I1 pode deslocar.

## Arquitetura da mudança

A tabela `Where each finding goes` é a instrução detalhada. A lista `Rules that are not negotiable`, o manual e os modelos precisam permitir a mesma decisão quando lidos isoladamente. Usar a seção de achados já existente no relatório. Para cada observação, registrar referência localizável, critério efetivamente avaliado, efeito na nota e motivo da dispensa. Um B no relatório por outro achado não altera o destino deste LOW. A nota decorre dos critérios reais e de toda a evidência da rodada.

| Situação verificada pelo revisor | Destino |
|---|---|
| Falta julgamento humano para estabelecer o comportamento correto | Pergunta concreta em `Decisions for a Human`. Aguardar decisão antes de criar fix. |
| Defeito real fora do escopo ou MEDIUM/LOW caro encaminhado segundo a regra existente | `TODO_FILE`, com a evidência. Usar `RECURRED` para item aberto equivalente e levar item já decidido ao humano. |
| LOW dispensável que preserva a nota do critério | Observação motivada em `40-review-r<N>.md`, encerrada nessa rodada. |
| LOW documental `form` | `Deferred (form)` no relatório, com localização e motivo. Preserva `Documentation` e `Overall`. |
| Achado documental `behavior` | Aplicar a régua real de `Documentation`. Se o problema for só de prosa e baixar a nota, registrar no `TODO_FILE`, sem R. |
| Conserto funcional requerido, inclusive por aceite explícito com nota A | CRITICAL/HIGH recebe um `R<n>` por achado. MEDIUM/LOW barato entra no único lote da rodada, com um Check por achado. |

A facilidade entra depois de estabelecer a necessidade do conserto. A tolerância de prosa pertence ao gate da fase. O worker continua exigindo todos os A no head revisado. Uma rodada apenas com observações produz seu `40-review-r<N>.md` e entra na contagem normal. Preservar a regra de delta para achado fora do trecho revisado e as condições vigentes de parada.

## Incrementos

### I1 — Alinhar e provar o destino do LOW em todas as instruções operacionais

**Escolha Ponytail.** Consultei a instalação da original `DietrichGebert/ponytail` em `~/.codex/skills/ponytail/SKILL.md`. Reuni o ajuste do contrato, o espelho e seu teste em I1. Dividi-los deixaria uma sessão entregando instruções contraditórias ou outra sem prova da mudança. O sensor existente já lê agentes e modelos e roda no CI. A solução dispensa novo classificador no runner, chave de configuração e formato de relatório. [Fonte original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md)

**Onde e quem.** EXEC edita `agents/sdd-reviewer.md` nas duas seções, `docs/pipeline.md` em REVIEW, `templates/review.md`, `templates/checkpoint.md`, o verbete vigente de `CONTEXT.md` e apenas a orientação de prosa do prompt REVIEW de `bin/sdd`. Preservar frontmatter do agente e interfaces dos templates. Superfície do kit em inglês, modelos e registro da missão em pt-BR. EXEC estende `tests/check-templates.sh`. Na raiz deste worktree, usar `./bin/sdd install --force` para gerar `.claude/agents/sdd-reviewer.md` a partir da fonte local e conferir o diff e a igualdade dos arquivos. O agente instalado só recebe a mudança pelo instalador. A publicação para outros checkouts segue o ciclo normal do kit.

**Como (TDD).** Começar pelas asserções do sensor. Delimitar a tabela de destinos, a lista final de regras e a seção REVIEW do manual pelos respectivos headings. Em cada uma, exigir o destino no relatório com motivo e a qualificação do lote pelos consertos requeridos. Cobrir as instruções equivalentes dos templates e do verbete, a exceção de prosa no prompt e a igualdade do espelho. Um exemplo histórico, uma regra em outra seção ou a palavra `LOW` sozinha não satisfazem a asserção. Verificar o vermelho sobre as fontes anteriores, anotando qual instrução falhou.

Na infraestrutura de cópias temporárias do próprio teste, incluir somente os arquivos adicionais lidos. Rodar o controle com as fontes corrigidas. Depois, em cópias independentes, manter o texto correto e recolocar a ordem antiga em cada ocorrência operacional, uma por vez, usando a formulação que aquela ocorrência distribuía. Cada variante deve falhar pelo arquivo e seção adulterados. Incluir o caso da lista final com a tabela correta, o caso do manual com o agente correto e o da instrução antiga de prosa com LOW `form`. Para o espelho, alterar só a cópia e exigir falha de paridade. A asserção agregada emite `  ok    review routing rejects unconditional LOW batching` uma única vez após o controle verde e todas as recusas esperadas. O selftest usa cópias privadas para a sabotagem e jamais altera as fontes reais.

**Check.** `o=$(bash tests/check-templates.sh) && grep -cx '^  ok    review routing rejects unconditional LOW batching$' <<< "$o"` → `1`. O código de saída do sensor também precisa ser zero. O vermelho formal no HEAD cabe ao relay após materializar o checkpoint. O teste negativo do I1 prova que manter a frase antiga ao lado da nova também reprova.

**Fechamento do incremento.** Conferir `git diff`, rodar `bash -n bin/sdd`, `bash tests/check-todo.sh --anchors TODO.md` e a suíte funcional. Em `TODO.md`, reancorar o item da #377 à nova linha de roteamento e conferir as âncoras que se deslocarem no manual ou em `bin/sdd`. Registrar a resolução pelo SHA real do conserto conforme o ciclo do kit, conservando a remoção para o pós-merge. EXEC commita a fatia, registra a prova e só então fecha I1 com o SHA nu. DOCS registra a melhoria verificada em `KAIZEN_LOG.md` e a conferência de drift em `45-docs.md`.

**Reversível por.** Reverter o commit do contrato com o teste e o espelho correspondente. Conferir a paridade entre fonte e cópia após a reversão.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Uma seção continuar mandando abrir lote apesar da nova orientação em outra | Alta | Provar a recusa da ordem antiga em cada seção isoladamente, mantendo as demais corretas. A prova funcional será medida na execução. | I1 |
| A cópia carregada pelo harness reter a regra anterior | Média | Instalar da fonte local e comparar fonte e cópia. A comparação retornou zero antes da mudança. | I1 |
| Uma tolerância da fase encobrir perda real de nota ou um aceite obrigatório | Média | Exercitar no contrato os pares LOW dispensável e fix requerido com A, e LOW documental de forma e de comportamento. | I1 |

## Verificação end-to-end

Antes do aceite, o relay materializa os rascunhos em `d=docs/handoffs/20261216-l6k-low-sem-efeito-na-nota`, executa `bash tests/check-checkpoint.sh --check "$d/checkpoint.md"`, `bash tests/check-checkpoint.sh --red "$d/checkpoint.md"` e `bash tests/check-checkpoint.sh --risks "$d"`. Esperado rc 0 em cada comando, I1 vermelho no HEAD e vínculos válidos. Registrar os resultados reais no critério d antes da aprovação regular.

Na execução, `bash tests/check-templates.sh` deve concluir com rc 0 e a asserção agregada do I1. `cmp agents/sdd-reviewer.md .claude/agents/sdd-reviewer.md` deve retornar zero. Com I1 concluído, `bash tests/check-checkpoint.sh --green "$d/checkpoint.md"` deve reproduzir o Check. `tests/run-all.sh` deve passar no modo funcional padrão. A REVIEW confere os destinos com a matriz acima e verifica a nota, o merge e a contagem pelos mecanismos já existentes. Seguir `commands/sdd-worker.md`, seção `A mission of the kit`, quanto ao carimbo. A execução do catálogo integral de mutação pertence ao fechamento da campanha.
