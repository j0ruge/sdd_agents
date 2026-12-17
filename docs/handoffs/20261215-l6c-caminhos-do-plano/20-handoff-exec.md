---
missao: 20261215-l6c-caminhos-do-plano
fase: EXEC
status: done
data: 2026-12-15 14:28
gate: "tests/check-templates.sh retornou 0 em 57f93fb0 e em 33670ec9. Os Checks de I1 e R1 imprimiram 1."
---

# Handoff EXEC · L6c

## TL;DR

O plano identifica o caminho editável e a fase responsável. Para um destino protegido,
o EXEC escreve e verifica a proposta em um arquivo da missão. A DOCS usa o texto no PR
para que a pessoa autorizada aplique a mudança.

## Provas

- `tests/check-checkpoint.sh --red docs/handoffs/20261215-l6c-caminhos-do-plano/checkpoint.md` mediu I1 vermelho em `224900e9`.
- `tests/check-templates.sh` passou em `57f93fb0` e acusou a ausência da orientação em uma cópia do template. Provas em `/home/joruge/.local/state/sdd-l6c.yBbxhIG1/templates-scope-red.log` e `templates-scope-green.log` no mesmo diretório.
- `./bin/sdd install --force` atualizou as cópias do planner e da DOCS. `cmp` confirmou a igualdade de cada cópia com a fonte.
- `shellcheck -S warning tests/check-templates.sh` passou.
- R1 preservou os prefixos das instruções nas cópias negativas. Três cópias do sensor com expressões relaxadas retornaram 92 com os diagnósticos esperados. Provas em `/home/joruge/.local/state/sdd-l6c.yBbxhIG1/weak-prefix-r3-{where,exec,planner}.log`.
