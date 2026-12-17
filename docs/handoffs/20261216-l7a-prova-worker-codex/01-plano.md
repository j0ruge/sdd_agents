---
missao: 20261216-l7a-prova-worker-codex
data: 2026-12-16
---

# Plano — Comprovar a entrega do worker Codex e baixar a issue 466

## Contexto verificado (não re-descobrir)

Comandos a partir da raiz do worktree. Nas referências abaixo, `d=docs/handoffs/20261124-worker-codex` é a missão que entregou o suporte.

- `git branch --show-current` → `codex/l7a-prova-worker-codex`. `git rev-parse HEAD main origin/main` → `b9a681c03dd1b2930d04b490af8b96921750c429` nas três linhas. `.sdd/config.sh` define `DEFAULT_BRANCH="main"`, `TEST_CMD="tests/run-all.sh"`, `OUTPUT_LANG="pt-BR"` e `JIRA_ENABLED=false`.
- `rg -n -A6 'Missão: fazer o worker de campanhas funcionar também no Codex' TODO.md` → item na linha 29, aceite na linha 33 e última linha do corpo na 35. O título identifica o item no espelho. A fila canônica em `/home/joruge/repos/sdd_agents/docs/superpowers/campaigns/20261117-zerar-as-issues/campaign.md`, seção L7a, indica o #511 e o piloto como primeiras provas.
- `git log -1 --format='%H %s' 57bba7d3` → `57bba7d3aa1bdba0e9e5f8a1769b928f3ab5a2ef Merge pull request #511 from j0ruge/plan/466-worker-codex`. `git merge-base --is-ancestor 0991ba2 57bba7d3 && git merge-base --is-ancestor 57bba7d3 main && git merge-base --is-ancestor 57bba7d3 HEAD` → rc 0. A revisão testada entrou no merge e o merge está na base efetiva da missão.
- `rg -n '0abeee2|5e06852' "$d/checkpoint.md"` → linha 10, I1 de regressão Claude com `tests/run-all.sh`, `done` em `0abeee2`; linha 11, I2 do piloto, `done` em `5e06852`. `git merge-base --is-ancestor 0abeee2 0991ba2` → rc 0. `cat "$d/50-pr.md"` → PR #511, `verified_head: 0991ba206dbe244918c8c97dc103e0f63ecef41b`, suíte completa com `SDD_TEST_NATIVE_CODEX`.
- `rg -n 'planner session same|git_remotes=0|pr_session_logs=0|PR needs worker publish|^rc=2$' "$d/record-I2.md"` → linhas 28–29 com zero remotos, refs remotas, artefatos de PR, logs de publicação e novas linhas de ledger na rechecagem; linha 53 com a sessão retomada `01a21015-2d0f-78b2-b5db-e1574aef588c`; linhas 58–59 com o handoff de publicação e `rc=2`. O mesmo arquivo registra Codex CLI 0.172.0, autenticação ChatGPT, sandbox operacional, aprovação após a retomada e os gates de EXEC, QA, REVIEW e DOCS. `git diff --exit-code 57bba7d3 -- "$d/record-I2.md" "$d/checkpoint.md" "$d/50-pr.md"` → sem diff, rc 0.
- `rg -n 'Claude preserves valid config precedence|even signed Codex PR delegation|Codex PR handoff cannot' tests/check-codex-runner.sh` → linhas 755, 289 e 291, respectivamente. O sensor executa o runner Claude com mudanças de teto e verifica a precedência válida. Para o Codex, exige `rc=2` e ausência de lançamento mesmo com delegação de PR assinada. `rg -n 'Claude still sums measured USD' tests/check-worker.sh` → linhas 7125 e 7127, ramos de sucesso e falha da prova de orçamento Claude. `rg -n 'run .*tests/check-(worker|codex-runner)\.sh' tests/run-all.sh` → linhas 416–417, ambos na suíte funcional. A inspeção local identifica cobertura. O resultado histórico vem da suíte executada na missão do #511 e o resultado atual virá do gate da L7a.
- O insumo verificado `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l7a-plan-input.md` informa #466 aberta e #511 integrado. A consulta `gh` ao vivo ficou indisponível neste sandbox. A prova local da integração é o histórico Git. O estado final da issue será consultado no pós-merge.

## Arquitetura da mudança

O único arquivo de produto editável por I1 é `TODO.md`. O commit do #511 já contém as três provas que fundamentam a resolução. Compará-las com esse commit verifica de uma vez a integridade do piloto, do resultado da regressão e do handoff que identifica a revisão testada. A única diferença necessária para a catraca é acrescentar o marcador ao corpo do item correto.

## Incrementos

### I1 — Vincular a #466 à entrega integrada

**Dimensionamento.** A skill instalada em `~/.codex/skills/ponytail/SKILL.md` tem o mesmo blob `d64edd32265ba21cbf5270158f04e97d96925f27` do arquivo `skills/ponytail/SKILL.md` na revisão local `ebd8654` da [Ponytail original de DietrichGebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md). Aplicar o reuso reuniu prova e registro numa fatia. Um novo script, uma segunda campanha ou uma execução isolada da suíte duplicariam evidência.

**Onde e quem.** Na raiz do worktree da missão, EXEC altera `TODO.md`, commita e atualiza o checkpoint conforme o contrato do executor. Os arquivos da missão do #511 são entradas de leitura. DOCS registra o resultado no `KAIZEN_LOG.md` pelo fluxo normal.

**Como executar.**

1. No aceite do plano, depois de materializar os três arquivos, definir `p=docs/handoffs/20261216-l7a-prova-worker-codex`. Executar `tests/check-checkpoint.sh --check "$p/checkpoint.md"`, `tests/check-checkpoint.sh --red "$p/checkpoint.md"` e `tests/check-checkpoint.sh --risks "$p"`. Registrar os rc reais no critério d. Todos devem sair 0, com I1 vermelho no `--red`. Só então submeter ao gate de aprovação.
2. No EXEC, ler o bloco da #466 e executar a célula I1 antes de editar. O resultado medido foi `1`. A cadeia até a verificação dos sensores passou, e o marcador estava ausente. O mesmo comando com o marcador acrescentado somente ao fluxo de entrada do `awk` imprimiu `0`; nenhum arquivo foi modificado no controle.
3. Confirmadas as provas, acrescentar ` RESOLVED by 57bba7d3` ao fim da última linha do corpo do item em `TODO.md`, conforme `templates/todo.md`. Conservar o título, a caixa aberta e a origem. Executar a célula novamente. Resultado exigido `0`. Se uma prova anterior ao marcador falhar, identificar qual comando divergiu e interromper a baixa até esclarecer esse requisito.
4. Revisar o diff de `TODO.md`, commitar a marcação com o motivo em português e registrar o SHA nu na célula Commit antes de concluir a atualização do checkpoint. O runner conduz handoff, QA, REVIEW e DOCS e executa a suíte funcional pelos gates habituais.

**Check e sensor durável.** A célula I1 combina a ancestralidade, a identidade dos três registros integrados, a presença das asserções atuais e um marcador no corpo da #466. O `awk` reinicia o reconhecimento do item ao encontrar outra linha não indentada. O Git fornece os insumos históricos, por isso a REVIEW reexecuta a célula. A prova de comportamento continua em `tests/check-codex-runner.sh` e `tests/check-worker.sh`, executados por `tests/run-all.sh`.

**Reversão.** Antes do pós-merge, reverter o commit que acrescentou o marcador restaura o item aberto. O commit do #511 é a referência da entrega.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Baixar outro item ou aceitar prova divergente do que entrou na base | baixa | Exigir o marcador dentro do item identificado pelo título, comparar os três registros com o merge e conferir a ancestralidade antes da baixa. | I1 |

## Verificação end-to-end

Na branch da missão, exigir I1 verde e `tests/run-all.sh` verde no gate funcional. Uma falha de regressão interrompe o fluxo. A execução usa o worktree ligado e os atos normais da campanha, com a delegação vigente, orçamento, retomada e autorização de publicação próprios de cada ato. Aplica-se `commands/sdd-worker.md`, seção `A mission of the kit`. O catálogo integral de mutação fica para o fechamento.

Depois do merge confirmado da L7a, o responsável pelo pós-merge revalida `git merge-base --is-ancestor 57bba7d3 main`, remove o item marcado pelo fluxo normal e acompanha o espelho. Confirmar a ausência do título entre os itens abertos da base e `gh issue view 466 --repo j0ruge/sdd_agents --json state --jq .state` → `CLOSED`. Registrar o resultado no diário da campanha. Enquanto a consulta estiver indisponível ou retornar `OPEN`, a baixa externa continua pendente. Esses atos pertencem ao pós-merge e ficam fora do checkpoint de EXEC.
