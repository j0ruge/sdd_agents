---
missao: 20261217-l7c-contrato-do-planner
atualizado: 2026-12-17 17:11
---

# Checkpoint — Contrato do planner

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Contagem do grill | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_answer_marks >/dev/null 2>&1; echo $?` → `0` | done | 8bc8e42d |
| I2 | Dono do checkout | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_checkout_owner >/dev/null 2>&1; echo $?` → `0` | done | 870c3909 |
| I3 | Retomada privada | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_private_resume >/dev/null 2>&1; echo $?` → `0` | done | dca905be |
| I4 | Commit da instalação | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_bootstrap_commit >/dev/null 2>&1; echo $?` → `0` | done | f08326a2 |
| I5 | Leitura independente | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | f2988fa4 |
| I6 | Fato externo | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_external_fact >/dev/null 2>&1; echo $?` → `0` | done | 2ac1bc3d |
| I7 | Check específico | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_specific_check >/dev/null 2>&1; echo $?` → `0` | done | 6a1ffbea |
| I8 | Deriva de âncora | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | b45de811 |
| R1 | Preservar o rascunho ao registrar a leitura fria | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | a0c34898 |
| F1 | Exibir a diferença da âncora e distinguir fim de arquivo (F1 em `30-handoff-qa.md`) | `python3 -B tests/test_planner_contract.py PlannerContractTest.test_anchor_drift_diagnostic PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | pending | — |
| F2 | Exigir prova de âncoras no aceite novo (F2 em `30-handoff-qa.md`) | `python3 -B tests/test_planner_contract.py PlannerContractTest.test_new_approval_anchor_receipt PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | pending | — |

## Insumos dos Checks da REVIEW (opcional)

Executar os Checks. Os fixtures usam processos, metadados Git e árvores temporárias. Esta missão não declara reaproveitamento seletivo de resultados.

## Incrementos de fix (QA e REVIEW)

QA acrescenta `F<n>` para correções sanáveis com regressão e repetição da jornada. REVIEW acrescenta `R<n>` conforme o contrato do kit. Cada linha concluída recebe o SHA nu do commit.
