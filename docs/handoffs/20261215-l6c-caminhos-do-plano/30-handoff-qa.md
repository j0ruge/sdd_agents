---
missao: 20261215-l6c-caminhos-do-plano
fase: QA
status: done
data: 2026-12-15 14:28
gate: "tests/check-templates.sh retornou 0 em 57f93fb0 e o controle negativo acusou cada passo removido do modelo."
---

# Handoff QA · L6c

## TL;DR

O fluxo de planejamento foi conferido em `57f93fb0`. Um caminho editável identifica a
fase responsável. Um destino protegido passa pela proposta verificável em EXEC, pela
linha `⛔` da DOCS e pela publicação do texto para a pessoa autorizada.

## Casos

| Cenário | Resultado esperado |
|---|---|
| Alteração em caminho editável pela fase | O plano registra o caminho e quem escreve. |
| Destino protegido | O plano indica o destino, a pessoa autorizada, o arquivo de proposta e o Check que roda antes da DOCS. |
| Cópia que um instalador autorizado atualiza | O plano indica a fonte editável e o comando documentado. |
| Modelo sem a orientação para destinos protegidos | O sensor acusa a falta de cada passo no controle negativo. |

Evidência de `tests/check-templates.sh` em `/home/joruge/.local/state/sdd-l6c.yBbxhIG1/templates-scope-green.log`.
