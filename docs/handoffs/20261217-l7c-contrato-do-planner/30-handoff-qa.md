---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
data: 2026-12-19 18:33
qa_tested_head: 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57
gate: "Suíte nativa, suíte do host e 27 Checks passaram em 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57."
---

# QA · L7c · Parecer, recibo e edições concorrentes

## TL;DR

- R15 verifica que `sdd note-manual` conserva o parecer e grava a nota
  em `checkpoint-notas.md`. O commit inclui somente a nota e preserva
  o checkpoint já preparado pelo operador.
- R16 verifica a conversão CRLF no plano e no recibo, recusa alteração
  de campo e exige a declaração de citações locais mesmo sem arquivo.
  Duas worktrees aprovam a mesma missão e mantêm recibos distintos.
- R17 confirma que uma gravação posterior por descritor aberto permanece
  recuperável depois da troca concluída.
- As duas suítes, os 27 Checks e os três mutantes foram executados em `88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57`.

[QA da quarta rodada](35-qa-antes-da-conferencia-do-recibo.md)
