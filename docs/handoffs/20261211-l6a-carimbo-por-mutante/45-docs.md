---
missao: 20261211-l6a-carimbo-por-mutante
fase: DOCS
status: done
data: 2026-12-15 12:15
gate: "checklist de drift completo com piloto opt-in e issue 340 aberta"
---

# Handoff DOCS · L6a

## TL;DR

A documentação descreve o catálogo integral como padrão e o piloto como opção explícita. A evidência de ganho fica na issue #340.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| CLI e operação | README.md e docs/failure-modes.md | ✅ | Comando opt-in, padrão integral e modo forçado em `006fc4ba`. |
| Arquitetura | ADR 0030 e .claude/rules/anatomia-do-agente.md | ✅ | Fronteira da prova, controles e rollout em `006fc4ba`. |
| Campanha | Plano e índice da gaveta | ✅ | Piloto final e espera pela prova de ganho em `006fc4ba`. |
| Backlog | TODO.md | ✅ | Em `006fc4ba`, a issue #340 segue aberta e a correção dos guias tem marca de resolução. |
| Kaizen | KAIZEN_LOG.md | n/a | A entrada de ganho depende da medição pareada. |
