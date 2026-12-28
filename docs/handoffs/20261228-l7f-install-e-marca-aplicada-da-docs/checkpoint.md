---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
atualizado: 2026-12-28 04:40
---

# Checkpoint — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

> O runner lê esta tabela. Execute um incremento por sessão e uma suíte por vez, em `nice`. O Check precisa nascer vermelho e terminar verde pelo motivo descrito em `01-plano.md`. Primeiro commite o conserto e o recibo dos itens correspondentes. Atualize o checkpoint por último, com o SHA curto nu do conserto. Status válidos são `pending`, `doing`, `done` e `blocked`.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Gerar TEST_CMD e READ_EXTRA na primeira instalação | `o=$(bash tests/check-preflight.sh 2>&1); r=$?; n=$(grep -c '^  ok    install uses declared Node gates and seeds preflight reads$' <<< "$o"); echo "$r $n"` → `0 1` | done | f85c02d3 |
| I2 | Orientar a aplicação da DOCS no PR e atualizar a skill do worker | `p=$(git diff --name-only --diff-filter=M a426be0783fcdd1e2314e6bea6b7ef03116c5978 -- agents/sdd-publisher.md templates/pr-body.md docs/pipeline.md skills/sdd-worker/SKILL.md skills/sdd-worker/CHANGELOG.md); r=$?; n=$(grep -c . <<< "$p"); cmp -s agents/sdd-publisher.md .claude/agents/sdd-publisher.md; echo "$r $n $?"` → `0 5 0` | done | be8a05e9 |
| F1 | Permitir primeira instalação sem HOME e repetir a jornada da entrada F1 de 30-handoff-qa.md | `o=$(npm_config_update_notifier=false bash tests/check-preflight.sh 2>&1); r=$?; n=$(grep -c '^  ok    install creates a Node config without HOME and leaves reads empty$' <<< "$o"); echo "$r $n"` → `0 1` | done | 72b8c0b5 |
| R1 | Recusar leitura ampla na instalação e repetir a jornada com um link dedicado | `o=$(npm_config_update_notifier=false bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    install refuses broad read access through a plugin symlink$' <<< "$o"); b=$(grep -c '^  ok    install preserves access through a dedicated plugin symlink$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 41f526e8 |
| R2 | Deixar pendente um manifesto Node inválido que o jq aceita e repetir o preflight | `o=$(npm_config_update_notifier=false bash tests/check-preflight.sh 2>&1); r=$?; a=$(grep -c '^  ok    install rejects invalid Node JSON silently accepted by jq$' <<< "$o"); b=$(grep -c '^  ok    preflight refuses the pending command from an invalid Node manifest$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 750dc213 |

> As notas de execução ficam em `checkpoint-notas.md` no layout separado do runner. Registrar o vermelho comportamental de I1, o resultado da leitura do diff de I2 e os SHAs dos recibos no handoff. Nenhuma célula leva pipe cru. Na saída mesclada, a asserção positiva começa por `^  ok    `.

## Insumos dos Checks da REVIEW (opcional)

Sem declaração opcional de insumos. I1 usa fixtures dinâmicas e I2 consulta a árvore e o histórico Git. Executar a suíte e os Checks em sequência no mesmo commit, aproveitando apenas a reutilização que o kit comprovar.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para defeitos sanáveis, com teste de regressão e nova passagem pela jornada afetada. A REVIEW acrescenta `R<n>` segundo o contrato do kit, agrupando os consertos MEDIUM e LOW baratos requeridos da rodada. Julgamentos humanos ficam nos handoffs. Não criar incrementos para interpretar prosa em Markdown, executar o catálogo completo ou realizar atos de pós-merge.
