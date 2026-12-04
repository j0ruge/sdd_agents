---
missao: 20261127-sdd-worker-headless
fase: DOCS
status: done
sessao: 01a2405a-d00d-7e20-9c35-17b83f7e1d88
data: 2026-12-04 06:50
gate: tests/run-all.sh na árvore de 5448982f → rc 0, suite green em 21 etapas, 137 sondas do worker e 3 casos Codex em skipped. Saída em /tmp/sdd-headless-docs.6yvRKJ/suite.log. Em 5448982f, bash tests/check-todo.sh --check TODO.md e bash tests/check-todo.sh --anchors TODO.md → rc 0, 66 achados e 66 âncoras válidas. bash tests/check-checkpoint.sh --check docs/handoffs/20261127-sdd-worker-headless/checkpoint.md → rc 0, sete linhas.
---

# Handoff — DOCS — Operar uma campanha SDD full sem manter um terminal aberto

## TL;DR

O README encaminha ao procedimento de lançamento e retomada sem TTY. O manual distingue a posse
da campanha e o glossário dá nome a essa fronteira. O índice da frente e o Kaizen registram o
resultado em fixture. Os cinco achados da missão passaram na checagem do TODO. Na fase PR,
use o checklist, as decisões do grill e a proposta de nota de versão.

## Estado do repo

- **Branch** `feat/sdd-worker-headless`, sem upstream configurado. Base local `origin/main` em `1b1d1d07`.
- **Último commit antes deste handoff** `5448982f`, documentação operacional, índice, Kaizen e recorrência no TODO.
- **Working tree** limpa no Git da sessão ao iniciar a suíte.
- **Suíte** tests/run-all.sh na árvore de 5448982f → rc 0, suite green em 21 etapas, 137 sondas do worker e 3 casos Codex em skipped. Saída em /tmp/sdd-headless-docs.6yvRKJ/suite.log.
- **E2E** `E2E_CMD` vazio. As jornadas da suíte usam processos e Git reais, modelos e GitHub simulados e um destinatário local.

## O que foi feito

- `5448982f` — Apontou o lançamento e a retomada no README e documentou o escopo da posse da campanha
  e os diagnósticos da parada no manual e no glossário.
- `5448982f` — Registrou a evidência da L5d no índice e o antes/depois e os sensores no Kaizen.
- `5448982f` — Acrescentou a recorrência do tamanho do guia do worker ao item existente do TODO.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `README.md` | Entrada do operador e link para o procedimento. |
| `docs/pipeline.md` e `CONTEXT.md` | Escopo da posse e orientação para diagnosticar uma recusa de parada. |
| `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md` | Estado comprovado da L5d. |
| `KAIZEN_LOG.md` | Antes e depois do lançamento, dos dois lotes e da parada concorrente. |
| `TODO.md` | Cinco registros da missão e a recorrência no item do guia. |

## Boot da próxima fase

Leia `00-missao.md` (decisões do grill), `checkpoint.md`, `40-review-r4.md` e o checklist abaixo.
Confira o gate com `bin/sdd why 20261127-sdd-worker-headless DOCS`. Ao preparar o PR, use a base
`main` declarada no kit. Leve as medidas da QA e do replay final, os limites da fixture, a confirmação
do canal operacional antes de piloto e o texto proposto para o changelog da skill.

## Pendências / Decisions for a Human

- Aplicar a nota de versão proposta em `skills/sdd-worker/CHANGELOG.md`. O caminho fica fora dos
  permitidos para DOCS.
- Antes de um piloto real, confirmar o recebimento no canal configurado no host e a delegação assinada
  para escopo e teto reais, conforme o grill de `00-missao.md`.

## Riscos e não-feitos

- A entrega de avisos foi verificada com destinatário local. O host do piloto ainda precisa demonstrar
  a entrega no canal operacional.

## Achados fora de escopo

- A seção do worker no manual chegou a 563 linhas. A proposta de extrair a seção e manter o link no
  manual ganhou uma recorrência em `TODO.md` › Comentário e registro.

## Drift checklist

| Área tocada no diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| Entrada headless e seleção da instalação em `bin/sdd-worker` (I1, I2) | `README.md`, `commands/sdd-worker.md`, `docs/pipeline.md` | ✅ | Lançamento, log e retornos em `dcd826c2`. Resolução dos verbos da instalação em `3f2b1a8e`. Entrada no README em `5448982f`. |
| Posse, consulta e parada em `bin/sdd-coordination.py` (I1, R1, R3–R5) | `commands/sdd-worker.md`, `docs/pipeline.md`, `CONTEXT.md` | ✅ | Procedimento cobre sobrevivência da sessão, escopo de campanha, saída completa e troca de dono em `d6eb0e39`, `d5bfeea4`, `a40f1444` e `8609cf04`. Glossário e diagnóstico de ambiente ou permissão em `5448982f`. |
| Recusa tardia, recuperação de merge e prestação de contas (R2) | `commands/sdd-worker.md` | ✅ | `c6bd2bd7` descreve a recusa após a posse, a parada com intenção pendente e diagnóstico original e o relatório com subtotal conhecido e exceção assinada. |
| Divisão de responsabilidades entre sessão, verbos e runner | `docs/adr/0022-the-worker-is-a-session-orchestrator.md`, `CLAUDE.md` | n/a | O lançamento usa o mesmo procedimento e os mesmos verbos de autoridade. A decisão e as convenções do kit continuam aplicáveis. |
| Estado da frente e desenho da missão | `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`, `docs/superpowers/specs/2026-11-27-sdd-worker-headless-plan.md` | ✅ | `7aea4ec3` registra o desenho. `5448982f` liga o índice ao checkpoint e ao procedimento e situa o piloto após a prova em fixture. |
| `tests/check-worker-headless.py`, `tests/check-worker.sh`, `tests/run-all.sh` | `KAIZEN_LOG.md` | ✅ | `5448982f` registra os cenários da suíte e as medidas de lançamento, efeitos dos dois lotes e parada. O prazo da etapa do worker está em `tests/run-all.sh`. |
| `TODO.md` e `tests/health-baseline.txt` | `TODO.md` | ✅ | Cinco achados registrados por `51ce07a2`, `c65478eb`, `ebad2939` e `09f23687`. A recorrência em `5448982f` mantém a catraca em 66 itens e as 66 âncoras passaram. |
| Missão, plano, aceite, checkpoint, notas e handoffs EXEC, QA e REVIEW | — | n/a | São registros da decisão, dos Checks e dos replays. A orientação de uso está no procedimento e no manual. |
| Lançamento e recuperação visíveis ao operador | `skills/sdd-worker/CHANGELOG.md` | ⛔ | Acrescentar a entrada antes da primeira versão existente. Texto exato abaixo. |
| Fechamento documental da missão | `docs/handoffs/20261127-sdd-worker-headless/45-docs.md` | n/a | Este checklist registra a evidência e aponta para os documentos vivos de cada área. |

## Texto proposto
<!-- sdd:proposed -->

Em `skills/sdd-worker/CHANGELOG.md`, inserir depois de `# Changelog` e antes da primeira entrada existente.

> ## 2026-12-04
>
> - Start or resume a signed Codex campaign on Linux with `sdd-worker headless <campaign-dir>`.
>   The launch reports the verified owner and log path. The session continues after the terminal
>   closes and reconciles the previous act before proceeding.
> - Use the campaign-scoped owner query and stop request to recover after supervisor loss.
>   If the owner changes during a stop request, query ownership again before retrying.
>   Configure a pager that can reach its recipient without a desktop.

## Achados do TODO conferidos

- EXEC — requisito de `tomllib` no sensor do adaptador Codex.
- REVIEW r1 — aspas escapadas no plano e texto de aprovação pendente após o aceite.
- REVIEW r3 — saída bruta da varredura de credenciais da r2.
- REVIEW r4 — evidência da busca citada na r3.
- DOCS — recorrência no item sobre a extensão do guia do worker. Os cinco achados da missão
  continuam abertos sob `<!-- sdd:open -->`, com âncoras, direção, fonte e atribuição.
