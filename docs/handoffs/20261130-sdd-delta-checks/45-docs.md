---
missao: 20261130-sdd-delta-checks
fase: DOCS
status: done
sessao: 01a25d7b-39a5-70b3-8674-44a9cc3b624e
data: 2026-12-09 22:30
gate: No SHA `89fb146300036b01074729250cee4f5e5351b7de`, `tests/run-all.sh` retornou 0 com 21 etapas e `suite green`, com três casos opcionais `skipped`. Log em `/tmp/sdd-delta-docs-suite.p8tH4N/suite.log`. No SHA `dbf824488ca9b77264f62c1f4eab27bc3a845e26`, `bash tests/check-todo.sh --check TODO.md`, `bash tests/check-todo.sh --check TODO.md --baseline main`, `bash tests/check-todo.sh --anchors TODO.md` e `bash tests/check-todo.sh --findings-baseline TODO.md tests/health-baseline.txt` retornaram 0. O backlog tem 80 itens e zero âncoras fora do alvo.
---

# Handoff — DOCS — Replay seletivo dos Checks e reúso da suíte na REVIEW

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O manual, o papel da REVIEW e o boot do EXEC agora descrevem as provas e os Checks em vigor.
O Kaizen registra um Check e uma invocação integral evitados, com os tempos dos controles.
A publicação deve transportar o texto proposto para o guia do worker e verificar a integração no SHA publicado.

## Estado do repo

- **Branch** — `feat/sdd-delta-checks`, sem upstream neste ambiente.
- **Último commit antes deste handoff** — `dbf824488ca9b77264f62c1f4eab27bc3a845e26`, conciliação do backlog.
- **Working tree** — limpa após os commits de documentação e do checklist.
- **Suíte** — `tests/run-all.sh` em `89fb146300036b01074729250cee4f5e5351b7de` retornou 0 nas 21 etapas e encerrou com `suite green`. O adaptador Codex marcou três cenários opcionais como `skipped`.
- **E2E** — `E2E_CMD` vazio. A QA exercitou a CLI e a integração com transporte simulado.

## O que foi feito

- `ddfb910a` — Sincroniza a instrução de replay integral e seletivo, a verificação da suíte, o contrato de R20 e a referência entre as ADRs.
- `ddfb910a` — Registra no Kaizen as contagens, os tempos e os limites dos dois pilotos.
- `89fb1463` — Vincula os achados corrigidos às entregas e reancora os itens deslocados pela edição.
- `dbf824488ca9b77264f62c1f4eab27bc3a845e26` — Completa a direção de um achado e confere a atribuição da recorrência e o escopo do leitor de HTML.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Oito Checks ativos e seus commits, com referência às provas históricas. |
| [REVIEW r20](40-review-r20.md) | Veredito da rodada após R19 e R20. |
| [Manuais da REVIEW e da integração](../../pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose) | Seleção, execução integral, prova da suíte e fronteira de integração. |
| [Kaizen](../../../KAIZEN_LOG.md) | Contagens e tempos pareados. |
| [TODO](../../../TODO.md) | Achados abertos, resoluções vinculadas e contagem do baseline. |

## Boot da próxima fase

Leia o checklist e o texto proposto abaixo, o [checkpoint](checkpoint.md) e a
[REVIEW r20](40-review-r20.md). Na raiz do kit, confirme o checklist com
`bin/sdd why 20261130-sdd-delta-checks DOCS`. No ato autorizado de publicação, carregue
o texto proposto no PR. O worker mede `TEST_CMD` de forma independente no SHA publicado
com `review-ci`. A integração exige `local/ci` e recibo no mesmo SHA.

## Pendências / Decisions for a Human

- Aplicar ou ajustar no PR o texto proposto para `commands/sdd-worker.md`. A escrita nesse caminho está fora da fronteira de DOCS.

## Riscos e não-feitos

- A sonda de saúde valida o contrato com arquivos de teste. O vínculo entre a célula de R3 e os caminhos ativos ainda tem um item no backlog.
- A integração no SHA publicado depende do ato de publicação.

## Achados fora de escopo

- O sensor pode deixar passar a troca de arquivos da célula de baseline. O registro está em **Sensores que faltam**.
- O desmembramento da seção do worker e a obtenção da saída bruta da r15 continuam no backlog. [TODO](../../../TODO.md)

## Checklist de drift

| Área do diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| `bin/sdd` e `tests/check-checkpoint.sh` — seleção, prova original, replay integral e leitores estáticos | `README.md`, `docs/pipeline.md`, `CONTEXT.md` | ✅ | Índice, procedimento da REVIEW e verbetes em `ddfb910a`. |
| `bin/sdd` e `bin/sdd-worker` — produção e verificação da suíte da rodada | `docs/pipeline.md` | ✅ | Produtores, escopo do reúso, arquivos ignorados, bytes, modos e fallback em `ddfb910a`. Revalidação do runner e `local/ci` independente documentados. |
| `bin/sdd-worker` — sucesso de `review-suite` sem bloco reutilizável | `commands/sdd-worker.md` | ⛔ | Seção do ato `review`, parágrafo iniciado por `Run sdd-worker review-suite`. O arquivo está fora da fronteira de escrita de DOCS. |
| `bin/sdd-worker` — caminhos equivalentes e prova no HEAD do PR | `docs/pipeline.md` | ✅ | Aceitação de caminhos equivalentes registrada em `6b659157`, sob “Review suite evidence”. |
| `agents/sdd-reviewer.md` e `.claude/agents/sdd-reviewer.md` — invocação e fallback | `agents/sdd-reviewer.md`, `.claude/agents/sdd-reviewer.md` | ✅ | Instruções e exemplo de replay integral em `ddfb910a`, com as duas cópias idênticas. |
| `.claude/rules/anatomia-do-agente.md` — evidência no boot | `.claude/rules/anatomia-do-agente.md` | ✅ | A regra da invocação está registrada em `da5c58bb`. |
| `templates/checkpoint.md` e `templates/review.md` — declaração de insumos, bloco de provas e resultado de suíte | `templates/checkpoint.md`, `templates/review.md` | ✅ | Declaração e exemplos publicados em `411541b2`. Registro do produtor, log e resultado independente em `da5c58bb`. |
| Decisão arquitetural de replay e suíte | `docs/adr/0029-selective-review-check-replay.md`, `docs/adr/0028-review-checks-and-projected-merge.md` | ✅ | Decisão aceita em `02b734a5`. A ADR anterior aponta para a alteração e preserva a decisão da projeção em `ddfb910a`. |
| `tests/check-todo.sh`, `tests/check-findings-baseline.awk`, `tests/check-health.sh` e `tests/health-baseline.txt` — contrato compartilhado entre R3 e R20 | `docs/finding-prs.md`, `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md` | ✅ | Validador de arquivos e receita ativa documentados em `ddfb910a`. R20 substituiu a leitura do checkpoint na sonda de saúde em `fd03d2d5`. |
| `tests/check-codex-runner.sh` e `tests/check-worker.sh` — fixtures de continuidade, divergência, fallback e integração | `docs/pipeline.md`, `KAIZEN_LOG.md` | ✅ | Procedimento em `ddfb910a` e medições por rodada em [QA](30-handoff-qa.md) e nos registros I1–I3. |
| `tests/run-all.sh` — prazo do sensor de checkpoint e isolamento do linter | — | n/a | O prazo e a retirada da função do linter do ambiente são internos à suíte. O comando configurado permanece `tests/run-all.sh`. |
| `TODO.md` — achados, recorrências e âncoras | `TODO.md` | ✅ | Resoluções e âncoras em `89fb1463`. A conferência final de forma e recorrências está em `dbf824488ca9b77264f62c1f4eab27bc3a845e26`. |
| `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md` — registro da frente L5e | `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md` | ✅ | O índice aponta para o trabalho da missão desde `411541b2`. |
| Missão, plano, aceite, checkpoint, diário, EXEC, QA, relatórios REVIEW e registros I1–I3 | `docs/handoffs/20261130-sdd-delta-checks/20-handoff-exec.md` | ✅ | Boot e índice corrigidos em `ddfb910a`. As receitas anteriores ficam como histórico. |
| Comparação antes/depois dos dois pilotos | `KAIZEN_LOG.md` | ✅ | Contagens, vereditos, tempos e limites dos ensaios em `ddfb910a`. |

## Texto proposto
<!-- sdd:proposed -->

Em `commands/sdd-worker.md`, na seção do ato `review`, substitua o trecho desde
`Run sdd-worker review-suite` até `the loop.` pelo texto abaixo. A redação segue
o idioma da documentação do comando.

> Run `sdd-worker review-suite <mission-dir> <head>` before opening the round.
> It runs the configured full suite and confirms the checkout is clean at the
> selected PR head on both sides of the call. If the command fails, discard the
> scope and start again through the loop. If it succeeds, proceed with the round.
> Pass any evidence block directly to the reviewer in this invocation's trusted
> context. The reviewer runs the full configured suite if the block is absent
> or fails verification.

## Achados do TODO conferidos

- A forma, a comparação com `main`, as 80 âncoras e a contagem do baseline passaram.
- Replay de Checks já verdes, exemplo de fallback e manual da suíte têm entregas vinculadas aos itens.
- O boot de EXEC arquiva a receita de R19 e aponta para R20. O relato de R11 delimita o controle ao exemplo medido.
- A seleção de cópias de R3 pela antiga sonda e a perda da tabela externa já apontavam para a correção de R20.
- A troca dos arquivos medidos pela célula de R3 segue aberta. Também foram conferidos os itens da falha intermitente no worker, da prova da fixture sob o marcador do catálogo, do leitor de blocos HTML e da saída bruta da r15.
- As recorrências estão nos itens existentes sobre a cópia do catálogo, a busca de rodada em caminhos com colchetes e o handoff de R8 da L5b. Os registros de novas rodadas da própria missão preservam a atribuição original.
- O desmembramento do capítulo do worker já tem um item no backlog.
