---
missao: 20261217-l7c-contrato-do-planner
fase: REVIEW
status: done
rodada: 5
data: 2026-12-19 18:33
gate: "Suíte nativa, suíte do host e 27 Checks passaram em 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57."
reviewed_head: 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57
---

# Review · L7c · Parecer, recibo e edições concorrentes

## TL;DR

A intervenção conserva a leitura aprovada e o índice do operador.
O início da EXEC agora identifica o commit de aprovação de cada missão.
O arquivo deslocado pela troca do rascunho continua recuperável para
quem ainda o tem aberto.

## Provas

- `bin/sdd-worker review-suite docs/handoffs/20261217-l7c-contrato-do-planner 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57`
  e a suíte completa no sandbox Codex retornaram rc 0.
- Os 27 Checks passaram nesse SHA. Os controles dos mutantes
  `PLAN_readback_ignored`, `EXEC_plan_anchor_drift_ignored` e
  `RUN_intervention_ignores_notes_file` ficaram verdes, e os sensores
  detectaram as três mutações. O sandbox Codex também conferiu o mutante
  do escritor de notas e seu controle.
- Regex e Gitleaks retornaram zero achados e zero erros. A projeção
  da catraca técnica conferiu 84 achados.
- A conferência interpreta `arquivo.ext:linha` como citação local,
  inclusive quando o arquivo está ausente. Uma URI explícita, como
  `https://api.example.com:443`, identifica um endpoint externo.
- No fluxo manual com Claude, o relay solicita a leitura em sessão
  independente. O gate confere o vínculo do recibo com os artefatos e
  seu formato. O relay Codex abre uma sessão de leitura separada.
- [QA atualizado](30-handoff-qa.md) · [Quarta rodada](40-review-r4.md).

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
review-disposition review 6426005510 3d1378da7d72e8a86af9088518743634825fc2b3 255c9498a9bf590880d5e3c565e42445a75431d5 O resumo reúne R11 a R14, a limpeza do temporário e a atualização do guia. R14 também reconstitui a LACUNA confirmada no disco antes da persistência do registro privado e verifica os diagnósticos de PLAN e o rc dos casos positivos. O teste de recuperação conserva o parecer bloqueado até a nova leitura.
review-disposition thread PRRT_kwDOT4v71c7GjdGC 920ec7ed216af41c1d291c9fdddf05611a6e6a62 255c9498a9bf590880d5e3c565e42445a75431d5 R12 testa a falha na confirmação de início, a saída do provedor e os registros da sessão e da parada. O relay agora supervisiona a família do provedor.
review-disposition thread PRRT_kwDOT4v71c7GjdGE cc74e56c93e2b3e9072e85dc6571c66654346cdb 255c9498a9bf590880d5e3c565e42445a75431d5 R11 recusa uma citação local sem declaração mesmo com o bloco presente. O contexto com apenas horários, endpoints ou exemplos mantém o bloco vazio válido. Declarações explícitas exigem o arquivo.
review-disposition thread PRRT_kwDOT4v71c7GjdGI 47cc1d7c195359aa0ba308b6d79fa7e3bce17af1 255c9498a9bf590880d5e3c565e42445a75431d5 R11 aprova o checkout CRLF contra a versão LF do Git. A regressão distingue alteração do texto, linha vazia e fim de arquivo.
review-disposition thread PRRT_kwDOT4v71c7GjdGJ 4098b245a7fff1aff8af27eb39c213f4f95f9151 255c9498a9bf590880d5e3c565e42445a75431d5 R11 verifica a linha de aprovação antes de escrever e confirma que a recusa mantém o rascunho e o recibo intactos.
review-disposition thread PRRT_kwDOT4v71c7GjdGK fb0fe662b6ba86d2864ab8e3d923fba425cb929a 255c9498a9bf590880d5e3c565e42445a75431d5 R13 injeta uma edição no momento da troca atômica. A troca observa os bytes efetivamente deslocados e restaura a edição concorrente ou preserva o diretório de recuperação quando interrompida.
review-disposition thread PRRT_kwDOT4v71c7GjdGN 1b00b4710a90a4242f20ae18e7d9ae4bca054402 255c9498a9bf590880d5e3c565e42445a75431d5 R14 confirma que o segundo recover recebe a recusa mais recente, a proposta rejeitada e a ADR original, mantendo separado o snapshot para comparação.
review-disposition thread PRRT_kwDOT4v71c7GjdGT 6a1623949319045e52b149eae7ff5e6966b6efd2 255c9498a9bf590880d5e3c565e42445a75431d5 O controle remoto de escrita com ENOSPC preservou o recibo anterior e demonstrou o temporário residual no SHA publicado. O reteste no candidato conservou o recibo e removeu o temporário.
review-disposition thread PRRT_kwDOT4v71c7GjdGZ e0825e3f0e7ed162c20772ed3fdcce554940b066 255c9498a9bf590880d5e3c565e42445a75431d5 commands/sdd-plan.md orienta a commitar a mudança intencional da fonte ou restaurar a fonte antes de renovar o recibo.
review-disposition review 6426247139 5be6c56e7e74587466fc7690bbdd34bf7b407097 444ccce4ad1dfc6bd238089ef295e6ac7ccede3f O recibo remete ao achado tratado por R15, que executa o escritor real da intervenção.
review-disposition review 6426268679 c1b18f6d54f0fd74d5cdd5b3cad5da4b106a922f 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 O comentário de arquitetura sobre aprovações distintas é coberto em R16: duas worktrees aprovam o mesmo plano a partir da mesma base e apenas o início da própria aprovação libera a conferência. No Claude manual, o relay deve obter a leitura em sessão independente; o recibo atesta versão e formato, e o guia declara essa fronteira. R16 cobre as citações ausentes e CRLF, e R17 conserva a edição por descritor aberto. A rodada 4 agora registra a invocação completa de review-suite.
review-disposition comment PRRC_kwDOT4v71c8AAAABKWrwbA ec6a2f2130becd244d33425928322f0d14016a6b 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 A réplica do CodeRabbit confirma a resolução do achado sobre o contexto da LACUNA. R14 mantém a revisão rejeitada, a última recusa e o snapshot original.
review-disposition comment PRRC_kwDOT4v71c8AAAABKWrw8g e732d9a2df0b2c38d1484b8f5ad848159760231d 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 O guia da EXEC agora orienta diretamente a commitar a mudança intencional na fonte ou restaurá-la antes de renovar o recibo.
review-disposition thread PRRT_kwDOT4v71c7Gj7Pm 5c9fd773d40a6e1cd890824e7a4284f818d73be2 444ccce4ad1dfc6bd238089ef295e6ac7ccede3f R15 executa note-manual em uma missão sem arquivo de notas, conserva o veredito de PLAN e comprova que o checkpoint preparado continua no índice.
review-disposition thread PRRT_kwDOT4v71c7Gj-RI 13e34ced90c5c26651243107cca972c7805ef341 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 R16 mantém a citação com grafia de arquivo mesmo quando a fonte não existe. Horários e localhost sem sufixo continuam fora. Use URI explícita para endpoints externos com nome pontuado.
review-disposition thread PRRT_kwDOT4v71c7Gj-RM 024d4fc583633296f5ebab68ac0c3cc16a5047b5 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 R16 confere plano e recibo numa worktree limpa em CRLF e recusa a alteração de um campo do recibo.
review-disposition thread PRRT_kwDOT4v71c7Gj-RQ 0704b48b0ef805b0d5ad76367093a2187cf6483e 88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57 R17 confirma que uma gravação tardia por descritor aberto fica no arquivo deslocado retido, e a revisão permanece no caminho ativo.
review-disposition comment PRRC_kwDOT4v71c8AAAABKW4LUA 022cc0999d303bd61597e49f16d7cce79a3eb888 b01a380624172000ebccee1e4da4757f60afd2fd O CodeRabbit confirmou a retenção da citação local sem arquivo e marcou a conversa como resolvida. R16 comprova a recusa.

<!-- sdd:review-evidence-v1 -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I1","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I2","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I3","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I4","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I5","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I6","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I7","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"I8","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R1","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F1","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"F2","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R2","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R3","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R4","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R5","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R6","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R7","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R8","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R9","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R10","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R11","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R12","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R13","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R14","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R15","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R16","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- sdd:check-evidence {"v":1,"mission":"20261217-l7c-contrato-do-planner","id":"R17","head":"88f8fbc5cd040e5fb3bd3e22615d0c0e5f330b57","round":5,"decision":"executed","reason":"input coverage not verified by reviewer","identity":"","inputs":"","want":"0","got":"0","rc":0} -->
<!-- /sdd:review-evidence-v1 -->

### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Code Quality (Zen) | A | O runner grava a intervenção num arquivo separado e limita o commit à nota, preservando o índice do operador. |
| Type Safety | A | O leitor aceita LF e CRLF no plano e no recibo e continua recusando alterações de campo. |
| Error Handling | A | A revisão preserva o arquivo deslocado após a troca bem-sucedida, inclusive quando um editor ainda escreve pelo descritor original. |
| Security | A | A prova de início pertence ao commit que registrou o aceite, e Regex e Gitleaks concluíram sem achados ou erros. |
| Performance | A | A busca do commit de aceite se restringe ao caminho do recibo, e a verificação de âncoras permanece local. |
| Test Coverage | A | Os 27 Checks, os três testes focais de mutação e as suítes completas nativa e do host passaram em `88f8fbc5`. |
| Documentation | A | As instruções descrevem o arquivo separado de notas, a retenção dos arquivos deslocados e como resolver alterações locais antes de renovar o aceite. |
| Overall | A | Os retestes confirmaram as correções da quinta rodada e as duas suítes terminaram com `suite green` e rc 0 no SHA revisado. |
