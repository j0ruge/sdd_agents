---
missao: 20261217-l7c-contrato-do-planner
fase: QA
status: done
data: 2026-12-17 17:50
qa_tested_head: dc084f44bd05e908624f0a75bee9d421c636e72b
gate: "O reteste da L7c e tests/run-all.sh passaram no sandbox nativo em dc084f44bd05e908624f0a75bee9d421c636e72b."
---

# QA · L7c · Reteste da aprovação e das âncoras

## TL;DR

O parecer nativo reproduziu dois defeitos. A comparação identificava a deriva
com hashes e confundia linha ausente com linha vazia. Uma aprovação nova sem o
marcador podia passar sem recibo e abrir a primeira EXEC com a referência deslocada.

O diagnóstico agora informa a nova posição quando a linha aprovada é única,
distingue linha vazia de fim de arquivo e usa impressão digital para conteúdo
novo. Nos casos de deriva, a fixture confirmou zero sessões EXEC abertas.
## Jornadas repetidas

O aceite sem marcador gravou o recibo com o bloco válido após leitura fria e
manteve a trava no primeiro lançamento. O teste também recusou a citação sem
bloco. O sensor de gates confirmou que um aceite sem campo de aprovação ou
com missão em link simbólico deixa os arquivos intactos. O plano aprovado pelo binário do contrato anterior abriu a sessão de
fixture. A âncora restaurada abriu uma sessão no controle positivo.

| Prova | Resultado |
|---|---|
| Reteste de deriva pela CLI | `test_anchor_drift` com rc 0 |
| Suíte completa no sandbox nativo | `tests/run-all.sh` com rc 0 no SHA acima |
| Mutante de aceite sem marcador | Controle verde e sensor vermelho com rc 1 |
| Checkpoint em revisão | Onze Checks executados no SHA acima |

[Parecer nativo](31-qa-antes-das-correcoes.md) · [Checkpoint](checkpoint.md)
