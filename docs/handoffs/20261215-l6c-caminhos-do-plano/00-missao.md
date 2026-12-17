---
missao: 20261215-l6c-caminhos-do-plano
titulo: O plano encaminha caminhos protegidos à fase autorizada
data: 2026-12-15
branch: feat/sdd-protected-plan-paths
aprovacao: humano-2026-12-15
risk_links: v1
adr: none
ddd: n/a
kaizen_log: skipped
campaign: 20261117-zerar-as-issues
lot: L6c
---

# Missão — O plano encaminha caminhos protegidos à fase autorizada

## Problema

A [issue #348](https://github.com/j0ruge/sdd_agents/issues/348) registra um plano de execução
que apontava como destino um caminho protegido pelo harness. A negativa chegou durante
a execução. O caso deve ser identificado quando o planner define arquivos e responsáveis.

## Resultado esperado

O campo de arquivos de cada incremento conecta a alteração à fase e ao caminho
autorizados. Quando a política do harness restringe o destino, o plano usa o fluxo
de proposta da DOCS, registrado no handoff e no PR para o responsável autorizado.

## Decisões do grill

1. Usar as regras já documentadas no plano e no agente. O sensor verifica a presença
   do encaminhamento ao invés de criar outro gate de execução.
   - answer: (recommended)

2. Preservar o fluxo documentado de instalação do kit quando a fonte editável e a
   operação estão autorizadas. Para um destino restrito, usar o artefato de proposta.
   - answer: (recommended)

## Limite

O lote orienta o uso das permissões existentes. A validação usa exemplos de planos e
o contrato dos templates. Os testes de mutação ficam para a rodada final da campanha.

A menor entrega foi definida com a [Ponytail original de Dietrich Gebert](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md).
