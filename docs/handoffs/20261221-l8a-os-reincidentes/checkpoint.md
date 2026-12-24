---
missao: 20261221-l8a-os-reincidentes
atualizado: 2026-12-24 10:25
---

# Checkpoint — Os reincidentes

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Encontrar a rodada no checkout literal | `o=$(bash tests/check-gates.sh) && grep -Fxc '  ok    latest round uses the literal checkout directory' <<< "$o"` → `1` | done | 47ae0d69 |
| I2 | Vincular casos e controles da R8 à evidência recuperada | `python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py >/dev/null; echo $?` → `0` | done | 24f1523f |
| I3 | Extrair o guia preservando os destinos de navegação | `o=$(bash tests/check-worker.sh) && grep -Fxc '  ok    worker guide links resolve to their sections' <<< "$o"` → `1` | done | 01d30f06 |
| I4 | Distinguir merges da base e entregar as junções à revisão | `g=$(bash tests/check-gates.sh) && w=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    review base distinguishes official and foreign merges' <<< "$g"); b=$(grep -Fxc '  ok    review briefing names the integration commits' <<< "$w"); echo "$a $b"` → `1 1` | done | 2b2d1743 |
| I5 | Classificar o aviso de cota nas duas leituras do worker | `o=$(bash tests/check-worker.sh) && grep -Fxc '  ok    copilot quota notice needs no disposition' <<< "$o"` → `1` | done | c97aeab9 |
| I6 | Conferir todas as propostas no documento publicado | `o=$(bash tests/check-worker.sh) && grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"` → `1` | done | dec93431 |
| I7 | Preservar o PR, o registro do awk e a missão de sdd run | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    rendered worker preserves PR arguments and awk input' <<< "$o"); b=$(grep -Fxc '  ok    rendered run passes the selected mission' <<< "$o"); echo "$a $b"` → `1 1` | done | b2b7cafb |
| I8 | Provar o fechamento antes e depois da retirada do TODO | `python3 -B tests/test_planner_contract.py PlannerContractTest.test_resolved_todo_after_cleanup >/dev/null; echo $?` → `0` | done | bb7fceb1 |
| F1 | Conferir propostas com status mistos em `pr-ready` conforme o F1 do `30-handoff-qa.md` | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready accepts applied DOCS with mixed checklist statuses' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready still blocks an unapplied DOCS excerpt with mixed checklist statuses' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | dbac33da |
| R1 | Recusar relatório DOCS publicado sem checklist legível e repetir a jornada de aplicação | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready refuses a published DOCS report without a checklist' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | 89f5f7a5 |
| R2 | Verificar que a #533 segue aberta e sem resolução enquanto faltar prova original | `o=$(python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py) && grep -Fxc 'I2: item aberto sem resolução enquanto faltar prova original' <<< "$o"` → `1` | done | d5761ae1 |
| R3 | Recusar no PR publicado uma checklist DOCS com status pendente e repetir a jornada aplicada | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready refuses pending DOCS checklist rows' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | 4c9f4089 |
| R4 | Aceitar a #533 aberta quando o token de resolução aparece só em código | `o=$(python3 -B docs/handoffs/20261221-l8a-os-reincidentes/check-r8-record.py) && grep -Fxc 'I2: referência em código não marca a issue como resolvida' <<< "$o"` → `1` | done | 877409a1 |
| F2 | Ignorar exemplos cercados na checklist publicada conforme o F2 do `30-handoff-qa.md` | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready ignores fenced checklist examples' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | ed8b6cf8 |
| R5 | Preservar a checklist DOCS publicada quando exemplos usam delimitadores com quatro espaços de recuo | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready preserves the published checklist around indented code' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | f2eefe97 |
| R6 | Ler a checklist DOCS a partir da marca própria e ignorar tabela em código indentado quando a marca faltar | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready reads the checklist under its marker' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready checks every proposed excerpt at the PR head' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | 429a8a1e |
| F3 | Recusar o falso `ready` quando a única marca está no exemplo cercado, conforme o F3 do `30-handoff-qa.md` | `o=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    pr-ready refuses pending DOCS behind a fenced checklist marker' <<< "$o"; true) && b=$(grep -Fxc '  ok    pr-ready reads the checklist under its marker' <<< "$o"; true) && echo "$a $b"` → `1 1` | done | 46973e63 |
| R7 | Recusar a checklist DOCS marcada sem linha separadora e repetir a jornada com tabela válida | `g=$(bash tests/check-gates.sh) && w=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    DOCS refuses a marked checklist without a separator' <<< "$g"; true) && b=$(grep -Fxc '  ok    pr-ready refuses a marked checklist without a separator' <<< "$w"; true) && c=$(grep -Fxc '  ok    pr-ready reads the checklist under its marker' <<< "$w"; true) && echo "$a $b $c"` → `1 1 1` | done | 1767f1b6 |
| F4 | Manter DOCS quando a checklist marcada não tem linhas de dados, conforme o F4 do `30-handoff-qa.md` | `o=$(bash tests/check-gates.sh) && a=$(grep -Fxc '  ok    DOCS refuses a marked checklist without data rows' <<< "$o"; true) && b=$(grep -Fxc '  ok    a marked checklist without data rows holds DOCS → DOCS' <<< "$o"; true) && c=$(grep -Fxc '  ok    a populated marked checklist advances to PR → PR' <<< "$o"; true) && echo "$a $b $c"` → `1 1 1` | done | 550a44e7 |
| R8 | Ler a checklist DOCS marcada como uma tabela fechada e recusar toda forma que fuja dela | `g=$(bash tests/check-gates.sh) && w=$(bash tests/check-worker.sh) && a=$(grep -Fxc '  ok    DOCS refuses a marked checklist that is not one closed table' <<< "$g"; true) && b=$(grep -Fxc '  ok    pr-ready refuses a marked checklist that is not one closed table' <<< "$w"; true) && c=$(grep -Fxc '  ok    pr-ready reads the checklist under its marker' <<< "$w"; true) && echo "$a $b $c"` → `1 1 1` | done | 7f52e8a5 |

## Insumos dos Checks da REVIEW (opcional)

Sem opt-in para reúso seletivo nesta versão. Executar as células.

## Incrementos de fix (QA e REVIEW)

QA acrescenta `F<n>` para regressão reproduzida e re-walk da jornada afetada. REVIEW acrescenta `R<n>` conforme o contrato da rodada. As notas e as provas de execução ficam em `checkpoint-notas.md` e nos handoffs.
