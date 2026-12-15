---
missao: 20261215-l6d-qa-pos-review
fase: EXEC
status: done
data: 2026-12-15 16:00
gate: "Os sensores de gate e projeção mediram o retorno da QA em 9b234cb2. A verificação de âncoras confirmou as 1.028 entradas do catálogo."
---

# Handoff EXEC · L6d

## TL;DR

O ramo da REVIEW que altera o estado avaliado pela QA pede evidência nova. O handoff
identifica a árvore testada e o relatório da jornada ativa é verificado separadamente.

## Provas

- Os testes de gate e projeção falharam antes da alteração com os casos de correções `R<n>` que passavam pela QA antiga. Saídas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/gates-red.log` e `dry-run-red.log`.
- `tests/check-gates.sh` e `tests/check-dry-run.sh` verificaram a revalidação em `9b234cb2`. As saídas funcionais estão em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/gates-exact.log` e `dry-run-exact.log`.
- `tests/check-mutation.sh --anchors` conferiu a aplicação estática das 1.028 âncoras após a atualização da regra de status da QA.
- `./bin/sdd install --force` sincronizou o agente de QA. `cmp`, `bash -n` e ShellCheck verificaram os arquivos da entrega.
- R1 confirmou a comparação com a árvore atual e a leitura com o caminho da missão iniciado por barra em `3aad3011`. Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/gates-r1-green.log`, `dry-run-r1-red.log` e `dry-run-r1-exact.log`.
- R2 exige a comparação com HEAD mesmo depois de um reteste concluído em `e6055139`. O retorno à árvore avaliada reaproveitou a evidência. Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/dry-run-r2-red.log` e `dry-run-r2-green.log`.
- R3 registra a QA de cada árvore candidata no fixture de reúso da suíte em `07c027cc`. A reprodução derivou `QA:close` no cenário `valid`. Depois da correção, o caso válido reutilizou a suíte no mesmo HEAD e os casos com evidência inválida voltaram a executá-la. Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/resume-focused-red.log` e `resume-focused-green.log`.
- R4 inclui gitlinks na comparação da árvore em `670a96b3`. O cenário com `diff.ignoreSubmodules=all` aceitou a evidência anterior na base e reabriu a QA com a correção. O handoff de QA registra o SHA avaliado. Provas em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/r4-gates-red.log`, `r4-gates-green.log` e `r4-qa-stale.log`.
