---
missao: 20261216-l6j-incremento-longo
fase: EXEC
status: done
data: 2026-12-16 14:17
gate: "I1 verificou a espera do operador em run, EXEC forçado e retry, e liberou a linha seguinte após o registro."
---

# Handoff EXEC · L6j

O commit `af098ec2e7daf45454194938526ddd5294760c84` identifica a primeira linha por concluir e
aplica a admissão nas portas de EXEC. O plano identifica o
incremento do operador com `[operator]` e aponta o comando e
o Check. O runner registra `operator-increment` e devolve 3
antes de iniciar o harness.

## Provas

| Controle | Antes | Depois |
|---|---|---|
| Run com a linha do operador na vez | 1 sessão de fixture | 0 sessões, rc 3 |
| EXEC forçado | 1 sessão de fixture | 0 sessões, rc 3 |
| Retry de EXEC | 1 sessão de fixture | 0 sessões, rc 3 |
| Retomada depois da evidência | A fixture podia entregar I2 ao agente | O traço observado foi I1 e I3, com a espera em I2 |

Saída do controle anterior à implementação.

```text
run: rc 0, harness fixture launches 1
forced: rc 0, harness fixture launches 1
retry: rc 3, harness fixture launches 1
```

A fixture executa a CLI `sdd` real e substitui apenas o harness
para contar as aberturas. O comando do operador é imediato e usa
duração nominal no plano da fixture. As três portas preservaram a
tabela quando a linha do operador estava `pending` ou `doing`.
As recusas por evidência Git inválida e `blocked` mantiveram
seus motivos.

[ADR 0033](../../adr/0033-operator-owned-increment.md) · [Issue #376](https://github.com/j0ruge/sdd_agents/issues/376)
