---
missao: 20261216-l7b-sensores-e-provas
fase: REVIEW
status: done
rodada: 2
data: 2026-12-17 09:52
gate: "Os oito Checks, o reteste no sandbox Codex e tests/run-all.sh do host passaram em 0362728eec41a4aa6c269103988e0958cc9a7769."
reviewed_head: 0362728eec41a4aa6c269103988e0958cc9a7769
---

# Review · L7b · Correções após a revisão do PR #602

## TL;DR

O QA no sandbox e a suíte do host passaram em `0362728eec41a4aa6c269103988e0958cc9a7769`.
Os oito Checks passaram no mesmo SHA. A revisão do delta conferiu
o isolamento Git, os renomes no índice, a reserva de ADR e o I6.

## Achados e verificação

- Os snapshots do chapéu conferem as duas pontas de um renome
  preparado no índice. A fixture verifica a mudança da sessão e
  reconhece as alterações que já estavam preparadas.
- O rollback preserva um ADR cujo vínculo com a spec já foi publicado.
  O controle interrompe o primeiro alocador após gravar o vínculo e
  confirma que o segundo obtém o número seguinte.
- O I6 localiza o merge a partir do upstream configurado e exige que
  ele seja ancestral do checkout. O controle usa um remoto com nome diferente.
- A documentação de operação mostra o comando de evidência com
  `--no-renames`. A regra de anatomia descreve a trava de ADR e o rollback.
- No fluxo assinado, o worker usa merge commit e preserva os cinco
  ancestrais do I6. A R1 guarda o ensaio do SHA publicado e da baixa por merge.

## Provas do host e do sandbox

A varredura por regex e Gitleaks retornou 0 achados. A suíte completa
do host passou. O sandbox confirmou a configuração, o índice, o HEAD,
as referências e a árvore do repositório isca após o autocontrole.

Os mutantes focais verificaram os dois snapshots de renome, a captura
do estado anterior, a preservação do ADR publicado e o rollback.
As 1037 âncoras do catálogo passaram.

[Reteste de QA](30-handoff-qa.md) · [Checkpoint e provas](checkpoint-notas.md)

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I1","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I2","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I3","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 0 1","got":"0 1 0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I4","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1","got":"0 1 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I5","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 17","got":"0 17","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"I6","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 5","got":"0 5","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"F1","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1","got":"0 1","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261216-l7b-sensores-e-provas","id":"R1","head":"0362728eec41a4aa6c269103988e0958cc9a7769","round":2,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0 1 1 0 1 0","got":"0 1 1 0 1 0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | Os snapshots compartilham o leitor de status e a recuperação reutiliza o leitor da spec. |
| Type Safety | A | O I6 resolve a referência de integração e valida seus commits e pares de título. |
| Error Handling | A | A interrupção após o vínculo preserva o par, e os casos anteriores continuam liberando a reserva. |
| Security | A | A fronteira confere os dois caminhos no índice e o autocontrole isola o Git do chamador. |
| Performance | A | A prova usa leitura de refs locais e mantém a exclusão mútua pelo período da alocação. |
| Test Coverage | A | Os oito Checks, o QA no sandbox, a suíte do host e os mutantes focais passaram. |
| Documentation | A | O comando de evidência, a regra de anatomia e o handoff correspondem ao comportamento medido. |
| Overall | A | As três correções funcionais e os dois ajustes de documentação foram conferidos. |

## Disposições

review-disposition review 6390890935 889b4fdc74a37111d2f641b09f6cb8234bf1c83f 9adcb9ee435d8753410c1026a3cc1abc21317aab O aviso informa que a cota impediu a revisão do Copilot.
review-disposition review 6390962634 4b7e20bf45b43d8df4993c3cc84501b3e3a253b1 9adcb9ee435d8753410c1026a3cc1abc21317aab O corpo aponta ao comentário de I6. O head publicado e o merge previsto no worker devolveram 5.
review-disposition thread PRRT_kwDOT4v71c7FjVs8 85eca5539cdceb0f67fc52d1795557be6b5947ca 9adcb9ee435d8753410c1026a3cc1abc21317aab O ato assinado usa merge commit. A prova no head publicado, no merge de fixture e após a baixa devolveu 5.
review-disposition review 6391060954 80d058720b96a0360ed0827d7b87e92ec920fe9e 0e9e18c446abf8ae1c2fdd6bd48ef352023304f4 R1 corrige os renomes no índice, o rollback após a publicação da spec, o upstream de I6, o comando de evidência e a regra de anatomia. Os Checks da rodada medem as três correções funcionais.
review-disposition thread PRRT_kwDOT4v71c7FjhmT 9136d3acbacdaa30bd21440805f3e841da705160 0e9e18c446abf8ae1c2fdd6bd48ef352023304f4 A regra de anatomia descreve a trava do diretório Git comum, o vínculo publicado e a reversão da reserva.
