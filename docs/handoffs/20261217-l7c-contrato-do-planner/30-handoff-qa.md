---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
data: 2026-12-19 16:38
qa_tested_head: a90abb5f0f6f339367212fd257a8a80254642ce5
gate: "Suíte nativa, suíte do host e 20 Checks em rc 0 no SHA a90abb5f0f6f339367212fd257a8a80254642ce5."
---

# QA · L7c · Reteste da retomada

## TL;DR

A recuperação exibe a pergunta pendente quando a retomada falha. Após uma
LACUNA, o relay reaplica a revisão ao rascunho original sem substituir uma
edição posterior do operador. O teste também preserva a ADR atribuída e
confirma a continuação de uma aplicação parcial. A nova leitura é exigida.

- R9 aprova dois planos idênticos a partir da mesma base e mede a verificação
  de âncoras na missão sem início, após a outra missão iniciar EXEC.
- R10 verifica a recusa da linha mutável da ADR também com o prefixo `./` e caminhos equivalentes com `..`.
- O reteste usou a suíte completa no host e no sandbox Codex, além dos
  20 Checks no mesmo SHA. O controle dos dois mutantes focais passou e
  os sensores detectaram as mutações.

[Reteste anterior](33-qa-antes-do-reteste-da-retomada.md)
