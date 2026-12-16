---
missao: 20261216-l6j-incremento-longo
atualizado: 2026-12-16 14:17
---

# Checkpoint — Incremento do operador

> Tabela lida pelo runner. Atualizar Status e Commit depois do commit do incremento. O Check imprime o código de saída do teste de terminal.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Respeitar a vez do operador nas portas de EXEC | `bash tests/check-operator-increment.sh >/dev/null 2>&1; echo $?` → `0` | done | af098ec2e7daf45454194938526ddd5294760c84 |
| R1 | Medir o avanço que antecede a espera do operador | `o=$(bash tests/check-operator-increment.sh 2>&1); r=$?; echo "$r $(grep -cE '^  ok    autonomy classifies the completed increment as advanced$' <<< "$o")"` → `0 1` | done | 803a33291de7c26024236c34f748d35e4afb3939 |

## Insumos dos Checks da REVIEW (opcional)

O Check lê estado Git e observa chamadas de sessão em tempo de execução. A REVIEW executa a célula.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para bug sanável, com teste de regressão e repetição da jornada. A REVIEW registra os incrementos `R<n>` aplicáveis na mesma tabela.
