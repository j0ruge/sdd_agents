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
| F1 | Diagnóstico de deriva e fim de arquivo | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | 8561c673 |
| F2 | Recibo de âncoras em toda nova aprovação humana | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | dc084f44 |
| R2 | Preservar o parecer quando o TICKET atribui a branch | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | 026c109e |
| R3 | Preservar o parecer após atualizar a data do checkpoint | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | 026c109e |
| R4 | Conferir posse, lacunas, recuo da tabela e âncoras | `python3 -B -m unittest discover -s tests -p test_planner_contract.py >/dev/null 2>&1; echo $?` → `0` | done | e126982b |
| R5 | Guardar a inicialização antes de expor o stream da primeira EXEC | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | 1f7b78c6 |
| R6 | Renovar o aceite e invalidar parecer substituído por uma lacuna | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | fa68504b |
| R7 | Mostrar a pergunta pendente se a retomada falhar | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_private_resume >/dev/null 2>&1; echo $?` → `0` | done | 136a971c |
| R8 | Materializar a revisão após LACUNA sem sobrescrever edição externa | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | a90abb5f |
| R9 | Isolar o recibo de início por missão | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | 136a971c |
| R10 | Proteger o status da ADR com caminho grafado com ponto | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | a90abb5f |
| R11 | Conferir citações, finais de linha e campos alterados pelo aceite | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift test_planner_contract.PlannerContractTest.test_anchor_citation_examples >/dev/null 2>&1; echo $?` → `0` | done | 255c9498 |
| R12 | Encerrar e contabilizar o provedor quando o recibo de início falha | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | 9e723919 |
| R13 | Preservar uma edição se a troca do rascunho for interrompida | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_concurrent_draft_save >/dev/null 2>&1; echo $?` → `0` | done | 255c9498 |
| R14 | Reconstituir a LACUNA e enviar a última recusa ao planner | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | 9e723919 |
| R15 | Conservar o parecer e o índice do operador ao anotar uma intervenção | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_cold_read >/dev/null 2>&1; echo $?` → `0` | done | 444ccce4 |
| R16 | Conferir citações, recibos CRLF e aceites distintos para a mesma missão | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_anchor_drift >/dev/null 2>&1; echo $?` → `0` | done | b01a3806 |
| R17 | Reter o arquivo deslocado mesmo após uma troca concluída | `cd tests && python3 -B -m unittest test_planner_contract.PlannerContractTest.test_concurrent_draft_save >/dev/null 2>&1; echo $?` → `0` | done | b01a3806 |

## Insumos dos Checks da REVIEW (opcional)

Executar os Checks. Os fixtures usam processos, metadados Git e árvores temporárias. Esta missão não declara reaproveitamento seletivo de resultados.

## Incrementos de fix (QA e REVIEW)

QA acrescenta `F<n>` para correções sanáveis com regressão e repetição da jornada. REVIEW acrescenta `R<n>` conforme o contrato do kit. Cada linha concluída recebe o SHA nu do commit.
