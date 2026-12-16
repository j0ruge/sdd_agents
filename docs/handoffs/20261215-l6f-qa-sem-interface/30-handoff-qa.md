---
missao: 20261215-l6f-qa-sem-interface
fase: QA
status: done
data: 2026-12-15 22:32
gate: "A jornada de terminal passou no candidato f243fa77a06ec666f3526334a0405f2a73f1fe4f. python3 -I l6f-qa-terminal-fixture.py verificou a transição de QA para EXEC, o reteste e o gate final. A saída está em /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-qa-terminal-fixture.log."
qa_tested_head: f243fa77a06ec666f3526334a0405f2a73f1fe4f
---

# Handoff QA · L6f

## TL;DR

A jornada de terminal registrou a falha em F1 e voltou para
EXEC. Após a correção, o runner exigiu atualizar a evidência e
achou o reteste em `QA:close`.

## Jornada de terminal

Comando executado:

```bash
python3 -I /home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-qa-terminal-fixture.py /home/joruge/.codex/worktrees/sdd-l6f-qa-sem-interface/sdd_agents f243fa77a06ec666f3526334a0405f2a73f1fe4f
```

1. `cat saida.txt` retornou `incorreto` na fixture. O resultado esperado era `correto`.
2. A QA gravou a reprodução numa entrada F1 do próprio handoff e abriu F1
   pendente no checkpoint. `sdd phase` respondeu `EXEC`.
3. Com F1 concluído, o gate recusou o handoff anterior ao fix. O dry-run
   destinou o reteste a `QA:close`.
4. `cat saida.txt` retornou `correto`, a QA registrou o novo veredito com
   a evidência e `sdd why QA` confirmou a conclusão da jornada.

O ensaio de terminal usa `TEST_CMD=true` na fixture para isolar a
derivação das fases. I1 verificou as regras dos chapéus e do boot com
`tests/check-hat.sh`. A saída está em `/home/joruge/.local/state/sdd-l6d.O8o6Orc3/cleanup-ci-c49eba74/l6f-checkpoint-qa.log`.
