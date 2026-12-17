---
missao: 20261216-l7b-sensores-e-provas
fase: EXEC
status: done
data: 2026-12-17 02:43
gate: "Os seis incrementos têm Checks medidos. check-resolutions.sh devolveu 5 em e3805ad5; sua fixture validou a baixa após o merge ancestral."
---

# Handoff EXEC · L7b

## TL;DR

Os seis incrementos estão registrados no checkpoint. A prova abrange prontidão
do processo residual, falhas de preparo do remoto, as duas guardas de caminhos,
ADR concorrente, o I18 histórico e os cinco pares da L7b.

## Estado do repo

- **Branch** `codex/l7b-sensores-e-provas`.
- **Último commit de entrega** `e3805ad5`.
- **Suíte** `tests/run-all.sh` verde na conclusão da correção das guardas. Os
  controles de ADR passaram no sensor focal e no sandbox de mutação do Codex.
  O gate de EXEC reexecuta a suíte completa na árvore final.
- **E2E** `E2E_CMD` vazio. QA reexecuta os cenários do kit.

## O que foi feito

- `cf11fc37` confirma a prontidão do processo residual antes de publicar seu PID.
- `f8251c56` preserva a operação e o erro do Git no preparo do remoto.
- `8288eccf` faz as duas guardas conferirem origem e destino dos renomes.
- `efc6a28d` serializa a alocação de ADR e o rollback da reserva.
- `551df60b` confere os 17 pares nominais do I18 no histórico do L5.
- `e3805ad5` associa os cinco achados ao commit exato de cada correção.

## Artefatos

- [Checkpoint da missão](checkpoint.md).
- [Provas e intervenção do operador](checkpoint-notas.md).
- [Decisão de alocação](../../adr/0035-serialize-adr-allocation-across-worktrees.md).
- [Check histórico I18](../20261121-l5-saida-humana-e-contrato-do-runner/checkpoint.md).

## Boot da próxima fase

QA executa o percurso de prontidão, a preparação do remoto, as guardas e as
duas chamadas de ADR concorrentes. Reexecuta `check-i18.sh` e espera 17.
Executa `check-resolutions.sh --selftest` e o Check nominal, que espera 5.
Registra o SHA testado, os comandos e o resultado em `30-handoff-qa.md`.

## Riscos e não-feitos

A remoção dos cinco achados ocorre no pós-merge. A prova nominal foi testada
em Git descartável. O catálogo integral de mutação fica para o fechamento
da campanha.
