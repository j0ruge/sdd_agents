---
missao: 20261216-l6i-preserva-achados-qa
fase: QA
status: done
data: 2026-12-16 11:12
gate: "A jornada de terminal preservou o blob, reabriu a QA e mediu a passagem do item completo ao PR."
qa_tested_head: 9e29ec6944cc7091c1387eb1416fde030e73ec0e
---

# Handoff QA · L6i

A jornada de recuperação usa o Git e a CLI `sdd` da instalação
descartável. O PR responde pelo `gh` simulado. O caso verifica o
caminho ativo da QA, o arquivo rastreado e o corpo lido pelo runner.

| Passo | Resultado |
|---|---|
| Refutar `qa: skipped` | O runner identifica o `30` bloqueado. |
| Arquivar o registro e ajustar o plano | O blob arquivado conserva todos os achados e a QA reabre. |
| Gravar o novo handoff | O runner volta a `REVIEW`. |
| Publicar o corpo sem o item | A fase fica em `PR` e indica zero de um marcador. |
| Publicar o item completo | O corpo contém as duas continuações e alcança `DONE`. |

O controle de corpo truncado mostra o alcance de cada prova. O gate
mede um marcador de kit. A comparação do texto mostra que uma
continuação desapareceu. O caso funcional registra o RED e o GREEN
em [Execução](20-handoff-exec.md).


A prova também alterou a origem do movimento somente na cópia do
prompt. O sensor recusou a receita divergente antes de executar um
comando de recuperação. [Controle](20-handoff-exec.md#prova-da-receita-publicada)
