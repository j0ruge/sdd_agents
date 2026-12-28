---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: EXEC
status: done
sessao: 01a2bb80-0274-7760-b816-afe30eacbc46
data: 2026-12-28 04:40
gate: `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` em `750dc2133d5fcd94788a42a7e40fecbb500a13ea` → `suite green`, rc 0, 3.298 linhas de aprovação. `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh` sobre o conserto → R2 `0 1 1`.
---

# Handoff — EXEC — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## TL;DR

I1 e I2 entregam a instalação com gates reais, a orientação da DOCS e a atualização da skill.
F1 cobre a primeira instalação sem `HOME`. R1 limita o alcance de links na leitura inicial.
R2 mantém `TEST_CMD="TODO"` para JSON inválido mesmo quando o jq aceita o manifesto.
A suíte passou. A REVIEW reavalia os dois consertos da rodada r1.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream configurado localmente.
- **Último commit medido** `750dc213` — conserto de R2.
- **Working tree** limpa na execução da suíte.
- **Suíte** `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0, 3.298 linhas de aprovação.
- **E2E** `E2E_CMD` vazio. As jornadas de CLI usam fixtures descartáveis.

## O que foi feito

- `f85c02d3` — I1 gera `TEST_CMD` com os scripts declarados e semeia `READ_EXTRA` na criação da configuração. O Check retornou `0 1`.
- `77248348` — Recibo de I1 para os dois achados de instalação.
- `be8a05e9` — I2 orienta o registro da aplicação no modelo do PR, no publisher e no pipeline. Atualiza a descrição da skill e o changelog da L7e. O Check foi de `0 0 0` para `0 5 0`. O espelho veio de `./bin/sdd install --force`.
- `3a58d5ec` — Recibo de I2. A receita do planner retornou `resolved`, rc 0.

| Item em `TODO.md` | ID | Conserto | Recibo | Check |
|---|---|---|---|---|
| O `sdd install` grava um `TEST_CMD` vermelho num repo Node sem script `test` | I1 | f85c02d3 | 77248348 | `0 1` |
| O `sdd install` deixa vazio o `READ_EXTRA` que o `sdd preflight` pede logo em seguida | I1 | f85c02d3 | 77248348 | `0 1` |
| O `⛔` que o humano aplica não tem grafia que o `gate_DOCS` aceite, e a DOCS roda de novo | I2 | be8a05e9 | 3a58d5ec | `0 5 0` |

Os snapshots dos recibos contêm os marcadores dos três itens. A ancestralidade conserto → recibo → HEAD foi conferida. `nice -n 10 bash tests/check-todo.sh --anchors TODO.md` mediu 38 âncoras, todas válidas. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` retornou os três itens. `git diff --check` passou.

### Retorno da QA — F1

- `72b8c0b5` — A primeira instalação com Claude grava a configuração mesmo quando faltam `HOME` e `SDD_SKILLS_ROOT`. Nesse caso, avisa que a descoberta de skills ficou pendente. O teste com raiz explícita e sem `HOME` confirma a descoberta e a entrada absoluta em `READ_EXTRA`.
- No sensor de preflight, o Check foi de `1 0` com `HOME: unbound variable` e configuração ausente para `0 1`. A reprodução da entrada F1 de `30-handoff-qa.md`, com `env -u HOME -u SDD_SKILLS_ROOT PHASE_ENGINE=claude "$kit/bin/sdd" install` em Git descartável, saiu com rc 0, exibiu o aviso e gravou `TEST_CMD="npm test"` e `READ_EXTRA=""`.

### Retorno da REVIEW — rodada r1

- `41f526e8` — R1 recusa o destino ancestral e semeia somente a entrada da skill quando o link aponta para um diretório dedicado. O Check foi de `1 0 0` para `0 1 1`.
- `750dc213` — R2 valida o JSON original com a biblioteca padrão do Python, já exigido pelo kit. O instalador informa a falha de leitura e deixa `TEST_CMD="TODO"`. O preflight recusa a pendência e só compara scripts auxiliares de manifestos legíveis.
- Com `{"scripts":{"test":"true"},"config":{"retries":01}}`, o jq 1.7 aceitou o manifesto e `npm --offline test` retornou rc 1 com `EJSONPARSE`. O Check de R2 foi de `1 0 0` para `0 1 1`. O controle com BOM e números válidos ainda gera `npm test`.
- As sabotagens dirigidas de R2 usaram cópia descartável, grupo próprio, teto de 45 s e 512 MiB por processo. O controle íntegro passou antes e depois. O mutante existente `PRE_node_manifest_unread_blind` também caiu no sensor completo de preflight, com teto de 720 s e 2 GiB por processo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | I1, I2, F1, R1 e R2 em `done`, com os SHAs dos consertos e os Checks executáveis. |
| `anatomy-proposal.md` | Redação e localização da proposta protegida sobre a autorização inicial de leitura. |
| `templates/pr-body.md`, `agents/sdd-publisher.md`, `docs/pipeline.md` | A orientação para registrar a aplicação e conservar a proposta no PR. |
| `skills/sdd-worker/SKILL.md`, `skills/sdd-worker/CHANGELOG.md` | Consulta avulsa na descrição e histórico das mudanças da L7e. |

## Boot da próxima fase

A REVIEW começa pelos achados 1 e 2 de `40-review-r1.md` e roda os Checks de R1 e R2 do checkpoint. As fixtures de CLI em `tests/check-preflight.sh` cobrem a autorização do link dedicado, a recusa de destinos amplos e a configuração pendente quando o jq aceita JSON inválido. A suíte verde identifica o SHA do conserto no campo `gate`.

1. Leia `00-missao.md`, `01-plano.md` e `checkpoint.md` no diretório desta missão.
2. Na raiz da worktree, rode `npm_config_update_notifier=false nice -n 10 bash tests/check-preflight.sh`. O teste cria os repositórios e o HOME descartáveis. Confira Bun sem `test`, manifesto sem scripts de gate, autorização de leitura descoberta pelo preflight e preservação da configuração na reinstalação com `--force`.
3. Revise a linha `- [ ] ⛔` nos três destinos e rode `cmp agents/sdd-publisher.md .claude/agents/sdd-publisher.md`. Na fixture Git descartável da EXEC, `./bin/sdd why 20261228-docs-fixture DOCS` apontou uma área pendente com `⛔ → aplicado em <SHA>` em `Status`. Com `✅` sozinho em `Status` e o SHA em `Evidence`, retornou `DOCS: drift checklist complete`. O relatório da fixture conservou o trecho proposto.
4. Compare a descrição e a nota da L7e com `commands/sdd-worker.md`. Na DOCS, registre o antes e depois em `KAIZEN_LOG.md` com o ID completo `20261228-l7f-install-e-marca-aplicada-da-docs` e leve `anatomy-proposal.md` ao checklist de `45-docs.md` e ao PR.

## Pendências / Decisions for a Human

- Aplicar os trechos propostos para `.claude/rules/anatomia-do-agente.md` quando aprovados no PR e registrar o SHA da aplicação em `Evidence`, com `✅` em `Status`. Ver `anatomy-proposal.md`.

## Riscos e não-feitos

- O Check de I2 mede os cinco destinos e a igualdade do publisher instalado. A QA e a REVIEW conferem a redação e os fatos do changelog pelo diff.
- A suíte valida as âncoras do catálogo. A rodada completa de mutação pertence à etapa final da campanha.
- As configurações de projetos já instalados continuam sob controle dos responsáveis por esses projetos.

- O ambiente recusou a remoção de `/tmp/sdd-qa-l7f-install.r4kqpl`, a fixture descartável da reprodução.

## Achados fora de escopo

Os achados 3 e 4 da REVIEW tratam do commit do checklist e da grafia de caminhos em `READ_EXTRA`. A rodada registrou os dois na seção aberta da fila. [TODO.md](../../../TODO.md)
