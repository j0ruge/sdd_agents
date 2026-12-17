---
missao: 20261216-l6g-kit-guard-docs
fase: DOCS
status: done
data: 2026-12-16 02:20
gate: "O checklist confere a ADR, as leituras da guarda, a reação do operador, a medição de kaizen e a resolução da issue no TODO."
---

# Handoff DOCS · L6g

## TL;DR

A documentação descreve as provas exigidas para aceitar um avanço
externo, o aviso registrado no alvo e as divergências que exigem
pausar a corrida.

## Checklist de drift

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Histórico e caminhos | `docs/adr/0031-kit-guard-external-docs-fast-forward.md` | ✅ | A ADR registra a fronteira da prova e a escolha aprovada em f84412d6. |
| Comportamento e operação | `docs/pipeline.md` e `docs/failure-modes.md` | ✅ | O contrato em `eb562746` registra KIT-DOCS-FF e a parada em divergências sem prova. |
| Convenções do kit | `CLAUDE.md`, `CONTEXT.md` e `.claude/rules/anatomia-do-agente.md` | ✅ | A convenção em eb562746 usa a lista de caminhos da ADR. O sensor voltou a confirmar as leituras em a0f5c76d. |
| Evidência da QA | `30-handoff-qa.md` | ✅ | O commit `93ca4e91` registra a jornada de terminal e indica o sensor que observou as duas saídas. |
| Kaizen | `KAIZEN_LOG.md` | ✅ | `93ca4e91` registra os três avanços aceitos e as três correções de falsos verdes em fixture. |
| Backlog | `TODO.md` | ✅ | `93ca4e91` anota a correção em `a0f5c76d`. O sensor confere as 69 âncoras. |

## Conferência após R1

| Área | Documento | Status | Evidência |
|---|---|---|---|
| Limites e revalidação | `docs/adr/0031-kit-guard-external-docs-fast-forward.md` e `docs/pipeline.md` | ✅ | `1f3f2742` exige os caminhos exatos e repete a leitura após a prova do histórico. |
| Aviso recuperável | `docs/failure-modes.md` | ✅ | `1f3f2742` inclui as duas pontas no aviso do terminal se o journal estiver sem escrita. |
| Prova do reteste | `20-handoff-exec.md`, `30-handoff-qa.md` e `KAIZEN_LOG.md` | ✅ | A matriz de 32 cenários e o Red dos cinco controles estão registrados no reteste de `1f3f2742`. |
