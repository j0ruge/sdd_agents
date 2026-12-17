---
missao: 20261216-l6i-preserva-achados-qa
data: 2026-12-16
---

# Plano — Preservar o achado e reabrir a QA

## Contexto verificado (não re-descobrir)

- Na raiz do worktree, `git branch --show-current` → `codex/l6i-preserva-achados-qa` e `git rev-parse --short HEAD` → `6d25bdf4`. `rg -n 'DEFAULT_BRANCH=|TEST_CMD=|JIRA_ENABLED=|OUTPUT_LANG=' .sdd/config.sh` identifica `main`, `tests/run-all.sh`, `false` e `pt-BR`. A superfície do kit usa inglês. O nome do arquivo de recuperação é o literal escolhido no grill.
- `rg -n 'L6i|rodada final' /home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md` identifica a linha do lote e a regra da mutação ao final. `sed -n '184,189p' TODO.md` mostra o item do `git rm` e sua âncora `delete this handoff`. Os insumos fornecidos estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6i-plan-input.md`.
- `git -C /home/joruge/repos/magic_tutor show --stat --oneline 74c5610` → remoção de 133 linhas do `30-handoff-qa.md`. `git -C /home/joruge/repos/magic_tutor show '74c5610^:docs/handoffs/20261103-perfil-por-tipo/30-handoff-qa.md' | rg -n -A2 '^- kit:'` → marcador na linha 129 e continuação nas linhas 130–131. Os testes devem criar esses tipos de dado na fixture local, sem depender desse checkout.
- `rg -n 'delete this handoff|git rm' agents/sdd-qa.md docs/pipeline.md` localiza a receita em `agents/sdd-qa.md:81` e sua reprodução em `docs/pipeline.md:456`. `rg -n 'missing 30-handoff-qa.md|30-handoff-qa.md has status: blocked|^qa_substep\(' bin/sdd` identifica os motivos distintos de QA incompleta e QA bloqueada, e a seleção da subetapa. `sed -n '3394,3413p' bin/sdd` mostra que, com interface, a declaração leva a `close` e a ausência de charters leva a `plan` depois de retirar a declaração.
- `sed -n '2955,2970p;3123,3135p' bin/sdd` mostra que `mission_kit_lines` inclui `[0-9][0-9]-*.md`, exclui os nomes `00-missao.md`, `01-plano.md` e `50-pr.md` e ignora cercas. O PR aberto com marcadores a menos é recusado pela contagem. `rg -n -A2 '^mission_latest_handoff\(' bin/sdd` mostra a seleção do handoff numerado mais recente. O prefixo `29-` participa da coleta e precede o novo `30-`.
- `rg -n '30-handoff-qa|one line each' agents/sdd-publisher.md` → lista de leitura em 26 e instrução em 116. `rg -n 'whole, one line each|git rm' tests/check-hat.sh` → as duas instruções antigas são cobradas pelo sensor. `rg -n 'a linha completa do handoff' templates/pr-body.md tests/check-templates.sh` identifica o exemplo e a asserção correspondente.
- `rg -n 'qa: skipped skips|# 1e\. KIT|carries 1 of the 2 kit:' tests/check-gates.sh` identifica os cenários funcionais de QA e o corpo devolvido pelo `gh` simulado. `rg -n 'starts at QA:plan|--dry-run --phase QA' tests/check-dry-run.sh` mostra o uso da entrada pública para observar a subetapa.

## Arquitetura da mudança

O dono da recuperação é o humano no repo-alvo. Na receita de `sdd-qa` §2, identificar o diretório da missão e obter o SHA do HEAD antes da recuperação com `git rev-parse HEAD`. Mover o `30-handoff-qa.md` bloqueado para `29-qa-refutada-<sha>.md` nesse diretório com `git mv --`, sem forçar sobrescrita. Se o movimento falhar ou o destino já existir, parar antes de alterar a declaração. Depois do movimento, retirar apenas `qa: skipped` do frontmatter, incluir o `00-missao.md` no mesmo commit e retomar com `sdd run <missão>`. O `status: blocked` continua válido como registro histórico dentro do arquivo movido. O próximo `30-handoff-qa.md` pertence à QA.

O publisher inclui os `29-qa-refutada-*.md` presentes na leitura dos handoffs. Ao compor a seção de achados fora de escopo, copia cada item ativo com a indentação e as continuações que lhe pertencem. Um item multilinha fornece um marcador à contagem existente. A comparação de conteúdo cabe à prova funcional do publisher. O runner continua decidindo a porta do PR pela contagem. A referência para quem precisa aplicar a receita fica em `docs/pipeline.md`.

## Incrementos

A revisão conjunta do plano e do checkpoint seguiu a Ponytail original de Dietrich Gebert, lida em `~/.codex/skills/ponytail/SKILL.md`. Um único incremento reúne o movimento, o consumo do arquivo e a prova nas duas portas. Separar QA e publicação deixaria uma entrega intermediária em que o humano ainda poderia perder a explicação do achado. A solução reutiliza Git, os leitores do runner e o `gh` simulado da suíte. [Ponytail original](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md)

### I1 — Reabrir a QA e transportar o achado completo

**Onde e quem.** EXEC altera as fontes `agents/sdd-qa.md` e `agents/sdd-publisher.md`, e os sensores `tests/check-gates.sh` e `tests/check-hat.sh`. Alinhar o exemplo em `templates/pr-body.md` com uma continuação e manter a cobertura correspondente de `tests/check-templates.sh`. DOCS atualiza a receita de recuperação e a explicação da contagem em `docs/pipeline.md`, além do registro em `KAIZEN_LOG.md`. As fontes editáveis são `agents/`. Para sincronizar espelhos instalados, a rota documentada é `sdd install --force` no contexto autorizado. A execução dos testes usa as fontes do kit.

**RED funcional antes da correção.** Estender a fixture descartável de `tests/check-gates.sh`. Começar com `qa: skipped`, etapas anteriores satisfeitas e um `30-handoff-qa.md` bloqueado, já commitado. Incluir um único item ativo `- kit:` com duas continuações distintas e um achado sem marcador. Guardar o ID do blob do `30` e o texto esperado do item. Comprovar pelo `sdd why <missão> QA` que o motivo inicial é `has status: blocked`. Exercitar a operação que o §2 realmente publica, restrita aos caminhos da fixture. O teste deve poder aplicar tanto a remoção antiga quanto o movimento corrigido. Reaproveitar a forma de extrair receitas documentadas do kit ou reconhecer estritamente as duas operações. Uma receita desconhecida é erro de preparação. Não executar Markdown arbitrário.

Com a receita antiga, retirar a declaração e commitar a recuperação. Medir separadamente o estado da QA e o do achado: o caminho ativo está livre, a QA é retomável, mas não existe blob arquivado e o PR de teste aceita a omissão quando esse era o único item. Registrar as observações mesmo quando a primeira comparação reprovar. Esse é o RED do defeito. A ausência inicial do nome de uma nova asserção na saída do checkpoint serve apenas à validação de PLAN.

**GREEN com a mesma fixture.** Aplicar a receita corrigida. Comparar o blob em `HEAD:<diretório>/29-qa-refutada-<sha>.md` com o blob guardado. Conferir no commit a retirada da declaração e a ausência do caminho ativo. O arquivo inteiro, inclusive o achado sem marcador, deve sobreviver. `sdd phase <missão>` deve indicar `QA` e `sdd why <missão> QA` deve identificar a falta do novo `30`. Em projeto de fixture com interface, usar `sdd run <missão> --dry-run --phase QA` sem charters para observar `QA:plan` após a retirada da declaração. Satisfazer os artefatos normais de QA da fixture, gravar um novo `30` válido e comprovar o avanço a `REVIEW` com o `29` ainda no disco. A medição pós-recuperação precisa alcançar `REVIEW` também no controle antigo quando se fornece a mesma nova prova.

**PR.** Exercitar a porta pública na fixture de PR aberto, com os outros gates satisfeitos e o arquivo produzido pela recuperação como única origem do item. Preservar o arquivo entre as duas partes da prova. Corpo sem o item → `PR`, e `sdd why <missão> PR` informa `carries 0 of the 1 kit: line(s)`. Compor o corpo a partir do item arquivado segundo a instrução do publisher. Ler de volta o corpo servido pelo `gh` da fixture e comparar o item, incluindo ambas as continuações, com o texto esperado guardado antes da recuperação. Corpo completo → `DONE`. Como controle da comparação, truncar uma continuação mantendo o marcador: a comparação textual deve detectar a perda, ainda que o gate por contagem aceite esse corpo. Preservar os controles já existentes de cerca e citação. Em `check-hat.sh`, manter a verificação no §2 da QA e no bullet de achados do publisher, substituindo as exigências de `git rm` e `whole, one line each` pelas decisões do grill.

**Check e sensor durável.** Emitir `pass "refuted QA reopens and its archived kit item reaches the PR whole"` apenas quando o cenário comprovar preservação, reabertura, avanço e transporte integral. O checkpoint verifica essa aprovação e o rc da suíte de gates. Guardar o RED causal e o GREEN nas notas de execução. Rodar `bash tests/check-hat.sh`, `bash tests/check-templates.sh` e `bash tests/run-all.sh`. Conservar o ciclo do item existente de `TODO.md`: reancorar a receita alterada, registrar `RESOLVED by <hash>` com o commit real e verificar `bash tests/check-todo.sh --anchors TODO.md`. A limpeza do item ocorre após o merge.

**Reversibilidade.** Reverter o commit de I1 e os ajustes documentais correspondentes. Os `29-` que já existirem em alvos continuam sendo handoffs rastreados e legíveis.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Uma segunda tentativa sobrescreve a única cópia arquivada | Baixa | Usar destino por SHA e interromper em colisão antes da edição do frontmatter. | I1 |
| O teste move o arquivo por conta própria e passa mesmo com uma receita destrutiva no chapéu | Média | Exercitar a operação publicada e comparar o blob commitado pelo caminho arquivado. | I1 |
| O marcador chega ao PR e a explicação fica pelo caminho | Média | Usar continuações distintas e controlar o comparador com uma continuação removida. | I1 |
| O arquivo sai do caminho ativo mas a QA permanece presa | Média | Observar o motivo do gate, a subetapa retomada e o avanço com a nova evidência. | I1 |

## Verificação end-to-end

Após a materialização, o aceite roda `bash tests/check-checkpoint.sh --check docs/handoffs/20261216-l6i-preserva-achados-qa/checkpoint.md`, o mesmo comando com `--red` e `bash tests/check-checkpoint.sh --risks docs/handoffs/20261216-l6i-preserva-achados-qa`. Registrar os rc reais no critério d antes da aprovação. Na execução, `bash tests/check-gates.sh` deve comprovar o item completo e a sequência QA → REVIEW, PR por omissão → DONE com o corpo completo. `bash tests/run-all.sh` deve sair 0. O catálogo integral segue a janela final da campanha descrita em `commands/sdd-worker.md`.
