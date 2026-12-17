---
missao: 20261215-l6c-caminhos-do-plano
data: 2026-12-15
---

# Plano — O plano encaminha caminhos protegidos à fase autorizada

## Contexto

`config/schema.md` descreve os caminhos protegidos do harness. `agents/sdd-docs.md`
e `agents/sdd-publisher.md` já descrevem como encaminhar uma proposta que depende
de permissão externa à fase. O plano deve apontar para esse caminho antes de abrir o EXEC.

### I1 — Nomear a fase autorizada quando o destino é protegido

Escrever primeiro o Check do contrato no sensor de templates. Atualizar a instrução
de arquivos do incremento em `templates/plano.md` e a orientação de `agents/sdd-planner.md`.
Usar a proposta da DOCS para o destino protegido. Para os caminhos comuns, preservar a
rota padrão do executor. Conferir a cópia do agente com `sdd install --force` quando a
fonte do kit estiver autorizada. Testar a ausência da instrução protegida em cópia do template.

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| O plano deixa um incremento sem responsável pelo destino | Média | Encaminhar a proposta pela DOCS e explicitar o responsável | I1 |
| A instrução altera a rota normal de um caminho permitido | Média | Distinguir o caminho permitido do destino que exige outra fase | I1 |

## Verificação

O sensor de templates passa em árvore íntegra e acusa a orientação ausente na cópia
de teste. O teste funcional é sobre o plano e o artefato, com as permissões preservadas.
