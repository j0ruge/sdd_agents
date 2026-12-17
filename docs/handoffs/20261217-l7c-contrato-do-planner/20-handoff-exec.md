---
missao: 20261217-l7c-contrato-do-planner
fase: EXEC
status: done
data: 2026-12-17 15:51
gate: "Oito incrementos e R1 verdes. Suíte nativa na árvore de código conferida e três mutantes focais medidos."
---

# Handoff EXEC · L7c

## TL;DR

Os oito incrementos e a correção R1 estão registrados no checkpoint.
O kit agora conserva a evidência do plano desde o grill até a primeira EXEC.
QA verifica a retomada, o aceite e a recusa de uma âncora deslocada.

## Estado do repo

- Branch `codex/l7c-contrato-do-planner`, base `56a66441fbd52df327804c5d5066bb7a0bffa9f3`.
- Última entrega de implementação `a0c34898`.
- `tests/run-all.sh` passou no sandbox nativo sobre a mesma árvore de código.
- `E2E_CMD` vazio. A jornada de QA é executada pelo terminal.

## O que foi feito

| Incremento | Issue | Commit | Entrega |
|---|---|---|---|
| I1 | #481 | `8bc8e42d` | conta todas as marcas do grill, aponta as inválidas e preserva a escolha do relay |
| I2 | #486 | `870c3909` | consulta a posse no checkout, inclusive sem uma missão criada |
| I3 | #488 | `dca905be` | retoma o planner pelo registro local e mostra ao operador a missão e o estado |
| I4 | #496 | `f08326a2` | orienta o primeiro commit de instalação preservando o índice do operador |
| I5 | #499 | `f2988fa4` | exige leitura independente da versão apresentada antes do aceite |
| I6 | #500 | `2ac1bc3d` | mede fatos externos pelo predicado de Git e pelo conteúdo do objeto registrado |
| I7 | #523 | `6a1ffbea` | prova que um ID repetido fora do registro certo mantém o Check vermelho |
| I8 | #524 | `b45de811` | compara as âncoras aceitas antes de abrir a primeira EXEC |
| R1 | #499 | `a0c34898` | Grava o parecer em arquivo próprio e conserva os bytes do rascunho examinado. |

O executor iniciou pelo fluxo oficial. Ao atingir o limite nativo, a recuperação
conferiu o patch e a árvore de cada candidato antes de registrar a execução local.
As provas correspondentes ficam no [checkpoint e nas notas](checkpoint-notas.md).
A [ADR 0036](../../adr/0036-plan-anchor-validation.md) registra a fronteira entre
o aceite e a primeira sessão de execução.

## Boot da próxima fase

Rodar `python3 -B tests/test_planner_contract.py` e verificar os oito casos
e o Check da correção R1. Reproduzir em fixtures Git isoladas a retomada sem
identificador público, a recusa de um parecer referente ao rascunho anterior,
o primeiro lançamento bloqueado por deriva de âncora e o aceite legado.
Registrar o SHA avaliado, comandos e resultados em `30-handoff-qa.md`.

## Riscos e pendências

A baixa das oito issues e a catraca do TODO ficam para o pós-merge.
Os mutantes focais de leitura fria, guarda de âncoras e trava do linker foram
medidos no sandbox. O catálogo integral fica para o fechamento autorizado.

## Reexecução dos Checks

Em uma nova sessão a partir da raiz do repositório, execute
`bash tests/check-checkpoint.sh --green docs/handoffs/20261217-l7c-contrato-do-planner/checkpoint.md`.
