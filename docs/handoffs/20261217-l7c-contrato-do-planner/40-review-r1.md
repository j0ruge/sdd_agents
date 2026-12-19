---
missao: 20261217-l7c-contrato-do-planner
fase: REVIEW
status: done
rodada: 1
data: 2026-12-17 17:50
gate: "QA nativo, 11 Checks e tests/run-all.sh do host passaram em dc084f44bd05e908624f0a75bee9d421c636e72b."
reviewed_head: dc084f44bd05e908624f0a75bee9d421c636e72b
---

# Review · L7c · Contrato do planner

## TL;DR

O reteste nativo do QA, 11 Checks e a suíte completa do host passaram
no mesmo SHA de implementação. A R1 separou o parecer do rascunho. O F1
corrigiu o diagnóstico de deriva e o fim de arquivo, com impressão digital
para conteúdo novo. O F2 garantiu recibo para toda nova aprovação humana.
A publicação pede os recibos no head da PR.

## Detecção de segredos

| Verificação | Status | Achados |
|---|---|---|
| Regex e Gitleaks | PASS | 0 |

## Provas

- `tests/check-checkpoint.sh --green docs/handoffs/20261217-l7c-contrato-do-planner/checkpoint.md --review 20261217-l7c-contrato-do-planner`
  executou os 11 Checks no head revisado.
- `bin/sdd-worker review-suite <mission-dir> dc084f44bd05e908624f0a75bee9d421c636e72b` executou
  `tests/run-all.sh` no host com rc 0.
- A suíte nativa da árvore final validou o plano adiantado depois de o fluxo
  passar a obter o parecer antes do aceite. O F1 foi retestado na CLI e conserva
  a impressão digital para conteúdo que não pertence à evidência aprovada.
- Os controles nativos dos mutantes de leitura fria, âncoras e trava do linker
  ficaram verdes, assim como os controles do aceite sem marcador e do frontmatter por link.
  Cada mutante
  foi pego pelo respectivo sensor. A verificação do catálogo conferiu 1040 definições.
- [QA](30-handoff-qa.md) · [Execução e provas focais](checkpoint-notas.md).

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I1","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I2","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I3","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I4","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I5","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I6","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I7","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I8","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R1","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F1","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F2","head":"dc084f44bd05e908624f0a75bee9d421c636e72b","round":1,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A consulta reutiliza o lock do checkout, e as provas de planejamento têm escritores próprios. |
| Type Safety | A | IDs, commits, caminhos e formatos dos recibos são validados antes de orientar o runner. |
| Error Handling | A | Passagem inválida do grill, posse desconhecida, parecer antigo e âncora deslocada produzem diagnósticos e param na etapa apropriada. |
| Security | A | A retomada mantém a referência da sessão no registro local, a leitura fria usa sandbox somente leitura e a R1 preserva o rascunho. |
| Performance | A | A consulta de posse lê o estado local e a verificação de âncoras ocorre antes da primeira EXEC. |
| Test Coverage | A | QA, suíte do host, 11 Checks e os mutantes focais passaram. |
| Documentation | A | Os chapéus, comandos, templates, ADR e registro de aprendizado correspondem às provas. |
| Overall | A | A árvore revisada inclui a correção da escrita concorrente, com prova nativa, focal e integral. |
