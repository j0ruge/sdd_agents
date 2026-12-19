---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
data: 2026-12-19 15:08
qa_tested_head: fa68504bf9bdcf6708e7e9a319f1db8a1abb3d2d
gate: "QA nativo no SHA fa68504bf9bdcf6708e7e9a319f1db8a1abb3d2d. Os 16 Checks da revisão e a suíte completa passaram."
---

# QA · L7c · Reteste dos achados do PR

## TL;DR

O TICKET e a atualização da data do checkpoint preservam um parecer válido.
A leitura que encontra uma lacuna substitui a aprovação da versão conferida.
A renovação do aceite exige confirmação explícita e grava as referências revisadas.

- O teste de leitura fria abre o avaliador em modo somente leitura e recusa
  a alteração da branch explícita ou do comando de Check.
- O teste de âncoras confirma o bloqueio antes do primeiro EXEC, a continuidade
  após a retirada do stream e a renovação do recibo antes do próximo início.
- Os fixtures também cobrem a retomada da posse do worker, o estado da ADR e
  a reexecução dos Checks em uma nova sessão.
- `bin/sdd-codex --sandbox-check 'tests/run-all.sh'` retornou rc 0. A revisão
  executou os 16 Checks no mesmo commit.

[Reteste anterior](32-qa-antes-da-revisao-remota.md)
