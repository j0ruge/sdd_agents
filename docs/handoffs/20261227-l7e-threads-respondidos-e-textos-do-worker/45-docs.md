---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: DOCS
status: done
data: 2026-12-27 22:44
gate: "bash tests/check-lang.sh, bash tests/check-todo.sh --check TODO.md e bash bin/sdd adr check --mission 20261227-l7e-threads-respondidos-e-textos-do-worker com rc 0 na árvore deste registro."
---

# Handoff — DOCS — Threads respondidos e orientações do worker

## TL;DR

Fase feita pelo worker, sem sessão `sdd-docs`, depois que a corrida parou no teto da QA.
O roteiro, o manual do worker, a anatomia e o KAIZEN_LOG dizem o que o código faz hoje.

## Checklist de deriva documental (Drift checklist)

<!-- sdd:docs-checklist -->
| Área do diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| `bin/sdd-worker` · prova do autor nos threads e resposta única | `docs/worker.md`, `commands/sdd-worker.md` | ✅ | Escritos em I1, `e32f4144`. |
| `bin/sdd` · estado do PR no fim de `run` e `status` | `docs/worker.md`, `commands/sdd-worker.md` | ✅ | I2, F1 e a transição condicionada, em `f461b3f8`. |
| Prontidão delegada, fim de corrida e diário durante o run | `.claude/rules/anatomia-do-agente.md` | ⛔ | Seções 4 e 7, aplicadas pelo worker na redação abaixo. Na 7, a frase «O merge do PR é humano.» virou «O merge do PR é do humano, que pode delegá-lo numa campanha.» |
| Medidas da missão | `KAIZEN_LOG.md` | ✅ | Entrada com o ID inteiro da missão. |
| Achados fechados e âncoras deslocadas | `TODO.md` | ✅ | Seis itens com `RESOLVED by`, para a limpeza pós-merge. |
| `tests/check-worker.sh`, `tests/check-kaizen.sh` | — | n/a | Sensores. O limite do leitor de texto está no próprio arquivo. |

## Pendências / Decisions for a Human

- Nenhuma nova. As respostas do grill estão no corpo do PR.

## Texto proposto
<!-- sdd:proposed -->

In `.claude/rules/anatomia-do-agente.md`, after `[Requisitos do merge delegado](../../docs/worker.md#pull-request-readiness).`:
>
> O runner aceita o piso configurado para critérios de prosa. Quando `sdd run` e `sdd status`
> chegam a `pipeline complete`, dizem o estado real do PR. Com o PR aberto, mandam consultar
> `pr-ready` no HEAD publicado, e a rodada mais nova abaixo de A devolve a sessão ao ato `review`.
> O `pr-ready` só conta como tratado o thread resolvido pela conta do autor do PR ou com resposta
> dela depois do achado. Resolvido por outra conta sem essa resposta, ele recusa e nomeia o thread.

In `.claude/rules/anatomia-do-agente.md`, after `versionadas que ainda o dão como aberto, fora dos handoffs, sem editar os arquivos.`:
>
> No merge delegado, a sessão exige `ready <sha>` de `sdd-worker pr-ready` no HEAD publicado.
> Durante o run, ela preserva os arquivos da campanha tanto no checkout do kit no PATH quanto no
> checkout da missão. Se o diário estiver numa dessas árvores, guarda as linhas fora das duas e as
> anexa depois que o processo termina, com os instantes, a ordem e os resultados originais.
