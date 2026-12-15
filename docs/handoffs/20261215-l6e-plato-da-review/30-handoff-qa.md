---
missao: 20261215-l6e-plato-da-review
fase: QA
status: done
data: 2026-12-15 20:04
gate: "A jornada da CLI passou em eab3cbfaef83259f4362aa07652b6f1a486a03b8. tests/check-checkpoint.sh --green docs/handoffs/20261215-l6e-plato-da-review/checkpoint.md retornou 0 em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6e-checkpoint-qa.log."
qa_tested_head: eab3cbfaef83259f4362aa07652b6f1a486a03b8
---

# Handoff QA · L6e

## TL;DR

A projeção de REVIEW em modo delta mostrou o SHA do commit independente.
O commit de conserto com hash abreviado na linha de R1 ficou fora da lista.

## Jornada da CLI

1. A rodada anterior registra o SHA que revisou.
2. A fixture acrescenta uma atualização de dependência e um conserto.
3. O checkpoint registra o hash abreviado do conserto como R1 concluído.
4. A projeção usa o SHA da rodada anterior como base. A lista exibe
   o SHA completo da dependência e omite o do conserto vinculado a R1.

I1 passou com a projeção e o sensor de template. A execução direta de
`tests/check-templates.sh` registrou as asserções sobre a comparação de causa
e escopo no template e no agente. Saída em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6e-templates-anchored.log`.
