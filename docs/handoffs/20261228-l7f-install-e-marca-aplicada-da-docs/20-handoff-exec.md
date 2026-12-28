---
missao: 20261228-l7f-install-e-marca-aplicada-da-docs
fase: EXEC
status: done
sessao: 01a2bb13-91c9-70d3-8005-c5c252c0c957
data: 2026-12-28 02:37
gate: `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` em 3a58d5ec3f7dc7d8d60945a9fdaa47a4ab0dd372 → suite green, rc 0. `npm_config_update_notifier=false nice -n 10 bash /home/joruge/.wt/sdd-runtime-l7f/tests/check-checkpoint.sh --green docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/checkpoint.md` em 3a58d5ec3f7dc7d8d60945a9fdaa47a4ab0dd372 com a tabela de fechamento → I1 imprime 0 1 e I2 imprime 0 5 0, rc 0.
---

# Handoff — EXEC — Instalar o kit com verificações reais e registrar a aplicação das propostas da DOCS

## TL;DR

I1 entrega a instalação com scripts Node declarados e as leituras externas iniciais.
I2 orienta como registrar a aplicação das propostas da DOCS e atualiza a skill do worker.
A suíte e os dois Checks passaram. A QA começa pelas jornadas de instalação e pelo checklist.

## Estado do repo

- **Branch** `feat/20261228-l7f-install-e-marca-aplicada-da-docs`, sem upstream configurado localmente.
- **Último commit medido** `3a58d5ec` — recibo do achado da DOCS.
- **Working tree** limpa na execução da suíte.
- **Suíte** `npm_config_update_notifier=false nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0, 3.282 linhas de aprovação.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | I1 e I2 em `done`, com os SHAs dos consertos e os Checks executáveis. |
| `anatomy-proposal.md` | Redação e localização da proposta protegida sobre a autorização inicial de leitura. |
| `templates/pr-body.md`, `agents/sdd-publisher.md`, `docs/pipeline.md` | A orientação para registrar a aplicação e conservar a proposta no PR. |
| `skills/sdd-worker/SKILL.md`, `skills/sdd-worker/CHANGELOG.md` | Consulta avulsa na descrição e histórico das mudanças da L7e. |

## Boot da próxima fase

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

## Achados fora de escopo

Nenhum achado admitido.
