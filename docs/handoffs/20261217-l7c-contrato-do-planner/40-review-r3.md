---
missao: 20261217-l7c-contrato-do-planner
fase: REVIEW
status: done
rodada: 3
data: 2026-12-19 16:38
gate: "Suíte nativa, suíte do host e 20 Checks passaram em a90abb5f0f6f339367212fd257a8a80254642ce5."
reviewed_head: a90abb5f0f6f339367212fd257a8a80254642ce5
---

# Review · L7c · Isolamento das provas e recuperação

## TL;DR

A terceira rodada conferiu as correções R7 a R10. A retomada preserva a
pergunta pendente. O relay reaplica a correção indicada por LACUNA à mesma
versão do rascunho. O registro do início fica restrito à missão e ao
recibo. O aceite recusa a linha de status da ADR nas duas grafias testadas.

## Provas

- `bin/sdd-worker review-suite` e a suíte completa no sandbox Codex
  retornaram rc 0 no SHA revisado.
- Os 20 Checks foram executados no mesmo SHA. O controle dos mutantes
  `PLAN_readback_ignored` e `EXEC_plan_anchor_drift_ignored` ficou verde e os
  sensores detectaram ambas as mutações.
- A projeção da catraca confirmou 84 achados. Regex e Gitleaks retornaram
  zero achados e zero erros.
- [Reteste de QA](30-handoff-qa.md) · [Achados da segunda rodada](40-review-r2.md).

review-disposition review 6399986274 0edfb28d5a290dd4719006f6b887ff7877ebcd99 267de6f8633eadd8439ab1e5ccc800db6f035a76 O aviso do Copilot informa cota insuficiente. Ele não revisou esse commit.
review-disposition review 6400016612 df570ba40e4d6de9d0d2ca405240e5a1bbec4173 026c109ea547227b8007ffc553aac82619a4b123 O recibo do Codex remete aos dois comentários de TICKET e data, com retestes R2 e R3 executados no novo head.
review-disposition review 6400234312 7d1ca924dfbbbd0e8eed1a0b405494cc80c9adc6 136a971cc7184bfa2b9f4428156f571d84533ccd O resumo inclui o aceite renovável, a origem da leitura manual no Claude e os comentários em linha. R6 confirma a recusa sem novo aceite, a aprovação explícita e a troca de APTO por LACUNA. O guia explicita que o relay verifica a sessão independente no fluxo manual. R2 verifica a transição de TICKET, R4 cobre posse, ADR, notificação, Git e recuo, e R5 cobre o stream. A revisão seguinte conferiu a recuperação e aplicação após LACUNA, a separação por missão e o caminho alternativo da ADR em R7 a R10. O inventário de verificação está atualizado em .claude/rules/anatomia-do-agente.md.
review-disposition thread PRRT_kwDOT4v71c7FzlZA 562287c08c8ed43db6f2c628b323b172c346f5b5 026c109ea547227b8007ffc553aac82619a4b123 R2 cobre a atribuição atestada pelo TICKET no teste test_cold_read. O mesmo teste recusa um destino divergente.
review-disposition thread PRRT_kwDOT4v71c7FzlZI f3eb5b01c250d580c11c9c96a5e8016a2880d868 026c109ea547227b8007ffc553aac82619a4b123 R3 aceita a atualização da data em test_cold_read e recusa a alteração do comando de Check.
review-disposition thread PRRT_kwDOT4v71c7Fz_mE 06de06b2ba339deb41725a9243ea9c9d83e66a07 026c109ea547227b8007ffc553aac82619a4b123 R2 confirma o TICKET válido e recusa mudanças em branch escrita explicitamente no parecer.
review-disposition thread PRRT_kwDOT4v71c7Fz_mL 265e2d57905582a4a81c4e3812358a453ad395c8 136a971cc7184bfa2b9f4428156f571d84533ccd R5 move o stream antes do resultado e R9 confirma que a prova da primeira EXEC não libera uma segunda missão de plano idêntico.
review-disposition thread PRRT_kwDOT4v71c7Fz_mS cd93ca6bda4dbae5088488e48e6c39c5dff3155b e126982bb6a8daca7edc39271cfea07a468a8185 R4 liga as duas recusas de âncora ao mesmo anchor_exec_blocked. O reteste de deriva mediu o diário e as notificações.
review-disposition thread PRRT_kwDOT4v71c7Fz_mW 2eae4d75c926ddb3dd41635203beaec634eab951 a90abb5f0f6f339367212fd257a8a80254642ce5 R10 recusa a linha de status da ADR pelo caminho canônico, inclusive após normalizar ./ e componentes .. . O teste conserva proposed e a ausência do recibo.
review-disposition thread PRRT_kwDOT4v71c7Fz_mf 0e2593b9d2f578987664afcf664ed5f9e7daa25f e126982bb6a8daca7edc39271cfea07a468a8185 R4 consulta a posse pelo worker sobrevivente e a verifica em test_checkout_owner.
review-disposition thread PRRT_kwDOT4v71c7Fz_mq c26876bb22c3f9bda835eeef971abcac2a43cb5f e126982bb6a8daca7edc39271cfea07a468a8185 R4 usa rev-parse --git-common-dir e resolve o caminho relativo contra a raiz. O Check de âncoras exercita o registro na área Git.
review-disposition thread PRRT_kwDOT4v71c7Fz_m1 610eb88c7b1a2835419e02380cc3052739ccae57 a90abb5f0f6f339367212fd257a8a80254642ce5 R6 invalida o APTO anterior em uma LACUNA. R8 retoma a aplicação da versão revisada, preserva a ADR atribuída e edições externas, e exige nova leitura independente.
review-disposition thread PRRT_kwDOT4v71c7Fz_nA e57ca05951e2f685c5cb92a2549b86180864dbd3 e126982bb6a8daca7edc39271cfea07a468a8185 R4 exercita em test_cold_read a progressão de linha recuada e a mudança de data sob o mesmo parecer.
review-disposition thread PRRT_kwDOT4v71c7Fz_nH f0338ddd47f90ca20833cf68fca2424010a636aa e126982bb6a8daca7edc39271cfea07a468a8185 R4 registra em 20-handoff-exec.md a receita pós-EXEC completa, com caminho explícito para reexecução fora da sessão anterior.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I1","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I2","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I3","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I4","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I5","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I6","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I7","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I8","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R1","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F1","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F2","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R2","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R3","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R4","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R5","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R6","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R7","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R8","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R9","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R10","head":"a90abb5f0f6f339367212fd257a8a80254642ce5","round":3,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | A retomada aplica a revisão ao rascunho lido, e o registro da primeira EXEC pertence à missão e ao recibo de aceite. |
| Type Safety | A | A revisão confere os campos da missão, a ADR atribuída e o caminho canônico antes de gravar. |
| Error Handling | A | A falha de retomada mostra a pergunta pendente. Uma nova tentativa de `finish` conclui a troca parcial e recusa edições divergentes. |
| Security | A | A retomada mantém privado o ID da sessão. Regex e Gitleaks retornaram zero achados. |
| Performance | A | A retomada pula arquivos já atualizados. A confirmação da primeira EXEC continua local. |
| Test Coverage | A | Os 20 Checks, os dois testes focais de mutação e as suítes completas nativa e do host passaram em `a90abb5f`. |
| Documentation | A | O guia descreve a ordem de recuperação, a preservação da ADR e a retomada após interrupção. |
| Overall | A | Os quatro achados anteriores foram fechados. O delta final passou nos retestes e nas duas execuções da suíte completa. |
