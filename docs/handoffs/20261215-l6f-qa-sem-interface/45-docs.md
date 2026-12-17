---
missao: 20261215-l6f-qa-sem-interface
fase: DOCS
status: done
data: 2026-12-15 22:55
gate: "O checklist confere as instruções do boot e dos chapéus, o template e o antes/depois medido no KAIZEN_LOG."
---

# Handoff DOCS · L6f

## TL;DR

O manual e os chapéus também descrevem o encaminhamento da
reprodução de lógica e a leitura da entrada F<n> quando a QA
opera pelo terminal.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Responsabilidades da QA e do EXEC | `agents/sdd-qa.md` e `agents/sdd-executor.md` | ✅ | Fontes e espelhos instalados no conserto `cadb9307`. |
| Boot e caminhos de reteste | `docs/pipeline.md` e `templates/handoff.md` | ✅ | O manual e o template seguem o contrato do boot e do F<n> em `cadb9307`. |
| Sensor de chapéus | `tests/check-hat.sh` | ✅ | Asserções de contrato em `cadb9307` e a recusa de boot com erro em `ffcda50d`. |
| Kaizen | `KAIZEN_LOG.md` | ✅ | O registro da missão compara o controle anterior e a correção em `f243fa77`. |
| Backlog | `TODO.md` | ✅ | O item da #354 aponta ao conserto em `f243fa77` e o sensor confirma as 70 âncoras. |
