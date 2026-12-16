---
missao: 20261216-l6j-incremento-longo
atualizado: 2026-12-16 14:00
---

# Checkpoint — Incremento do operador

> Tabela lida pelo runner. Atualizar Status e Commit depois do commit do incremento. O Check imprime o código de saída do teste de terminal.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Respeitar a vez do operador nas portas de EXEC | `bash tests/check-operator-increment.sh >/dev/null 2>&1; echo $?` → `0` | pending | — |

## Insumos dos Checks da REVIEW (opcional)

O Check lê estado Git e observa chamadas de sessão em tempo de execução. A REVIEW executa a célula.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para bug sanável, com teste de regressão e repetição da jornada. A REVIEW registra os incrementos `R<n>` aplicáveis na mesma tabela.
