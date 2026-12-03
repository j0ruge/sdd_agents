# Notas de execução — O runner, as notas, o plano e o turno

> **Append-only.** Uma linha por evento; nunca reescreva o arquivo, nunca o releia inteiro.
>
> Este arquivo nasceu em `20260904-a-dieta-de-contexto`, separado do `checkpoint.md` por medição:
> as notas eram **69% daquele arquivo** (67 166 B de 97 865 B em `20260901-o-revisor-so-acha`), e
> aquele arquivo era **44,7% de tudo que a missão releu** — 160 leituras, 1 114 571 B. Enquanto
> tabela e notas dividiam o arquivo havia um piso mecânico: em sessão headless o `Edit` exige um
> `Read` prévio, então toda sessão que atualizasse a tabela pagava o arquivo inteiro. Separadas,
> escrever nota é `>>` e custa **zero leitura**.
>
> O prompt de boot **inlina as últimas 10 notas** (`BOOT_NOTES_TAIL` no `bin/sdd`) e manda
> explicitamente **não abrir este arquivo**. Se você precisa de uma nota mais antiga, ela é
> história — e história se lê no `git log`, não no boot de toda sessão.

## Notas de execução

> Uma linha por evento relevante: bloqueio, decisão tomada, desvio do plano com justificativa.
> É o que a próxima sessão lê para não repetir um erro que já custou caro.


> **Toda vez que um humano precisou entrar na linha** — um `sdd retry`, um conserto à mão, um
> `BLOCKED` assumido — sai uma linha com o marcador `intervention:`. É a **narrativa** do que o
> humano fez. O **número** de intervenções o `sdd autonomy --by-mission` lê do ledger, em
> `launch(es)` (`run_id` distintos — cada `sdd run`/`sdd retry`), e imprime estas notas ao lado
> como `intervention note(s)`. Medido em 2026-08-28: a missão de três lançamentos tinha zero
> notas — o contador não pode depender de alguém lembrar de escrever; a narrativa, sim, e é a
> única fonte que diz o que o humano *fez*.
>
> ⚠️ O marcador é **inglês e minúsculo**, como `pending`/`done`/`blocked`: é contrato, não prosa.
> O texto depois dos dois-pontos vai no idioma do `OUTPUT_LANG`, como o resto deste arquivo.
> Só conta quando abre a linha — `intervention` no meio de uma frase é prosa e não é contado.
>
> Desde 2026-09-03 o **runner escreve a linha sozinho** quando é ele quem recebe a mão do humano —
> `sdd run --phase X`, `sdd retry`, `--budget-override` — **e só na volta que abre sessão** (uma
> volta parada antes dela, por PLAN, carimbo, teto ou no-work, não grava nota), e a commita sozinha,
> na hora, para a árvore chegar limpa ao gate da fase seguinte. A linha escrita à mão continua valendo para o que
> o runner não vê: conserto manual, `BLOCKED` assumido. Fase feita à mão tem comando:
> `sdd note-manual <missão> <FASE>` escreve a nota e a linha `manual` do ledger, que não gradua
> nada — escrita só aqui, a fase não existe para o ledger. `sdd approve` não
> escreve nenhuma: aprovar o plano é o gate humano desenhado, não uma entrada na linha. A nota
> diz o que o runner **sabe** ("forçada pela CLI"), nunca quem estava na CLI: outro agente com
> shell entra pela mesma porta, e o runner não distingue — medido em 2026-09-03.
>
> O exemplo abaixo mora **dentro** desta citação de propósito: o `>` quebra o casamento com
> `^[[:space:]]*-`, e sem ele o exemplo era contado verbatim — todo checkpoint recém-instanciado
> nascia devendo uma intervenção fantasma ao instrumento que mede autonomia. Copie a forma para
> fora da citação ao registrar uma intervenção de verdade.
>
> - intervention: <o que o humano teve de fazer> — <fase> — <custo, se houver>


- 2026-11-30 06:48 · `I1` · TDD: o Check de `bash tests/check-worker.sh` foi de `1 0` sem a correção a `0 1` com ela. Runner e worker leem a mesma rodada, ignoram notas fora da tabela e nomeiam os critérios ausentes. O controle de árvore limpa herdado de `f7b8071` permaneceu verde. Correção em `bceac57a`.
- 2026-11-30 06:48 · `I1` · `tests/run-all.sh` passou com rc 0 e a verificação estática confirmou 1018 mutantes aplicáveis. O teste de retry de REVIEW que falhou no TEST_CMD da base (uma sessão em vez de duas) passou na repetição. O achado ficou no TODO.
- 2026-11-30 06:48 · `I1` · O TODO registra a busca de rodada em caminhos com colchetes e a divergência do espelho do planner. O instalador sincronizou o espelho do revisor. O espelho do planner ficou como na base. Contagem e catraca em 69, sem âncoras fora do alvo.
- 2026-11-30 07:40 · `I2` · TDD: o Check foi de `90 0` (modo ausente) a `0 1`. O `--green` valida a tabela antes de executar, relê apenas as linhas `done` e relata divergência com ID, esperado, obtido e rc. O contrato da REVIEW passou, o espelho do revisor foi sincronizado e `tests/run-all.sh` terminou com rc 0 na base e na entrega. Correção em `7862a9cf`.
- 2026-11-30 08:05 · `I3` · TDD: Check `92 0` → `0 1`, com 12 sondas da projeção. Três mutantes dirigidos (âncora, número e conflito) ficaram vermelhos em cópia descartável. `tests/run-all.sh` terminou com rc 0 na base e na entrega. A catraca segue em 69, sem âncoras fora do alvo. Medidor em `8016c436`; o item segue aberto até o I4 aplicar a prova antes do push.
- 2026-11-30 08:31 · `I4` · TDD: Check `1 0` → `0 1`. O remoto de teste confirmou fetch → prova → envio do SHA medido nos três caminhos. Fetch falho e âncora inválida deram `status: blocked` e zero pushes. Medidor `8016c436`, consumidor `af9bb52f`.
- 2026-11-30 08:31 · `I4` · `tests/run-all.sh` rc 0 na base. Na entrega passaram o Check, o contrato do chapéu, o lint e o sensor do TODO. O catálogo manteve 1018 mutantes aplicáveis. A sonda revelou que o autocontrole dos templates escreve na origem se a pasta for um link simbólico. A alteração da sonda foi revertida, o achado ficou no TODO e a catraca passou a 70, sem âncoras fora do alvo.
- 2026-11-30 08:56 · `I4` · Jidoka: `tests/run-all.sh` no HEAD `f6b5aac5` terminou com rc 1 e uma falha. O registro de resolução em `TODO.md:147` passou de 102 para 122 caracteres (limite 120). `bash tests/check-todo.sh --check TODO.md --baseline f6b5aac5^` confirmou uma violação nova e zero herdadas. I4 fica `blocked`, preservando `af9bb52f`. I5 segue `pending` até a correção do registro e a revalidação da suíte.

- 2026-11-30 11:24 · `I4` · Retomada autorizada. O marcador de resolução foi movido para a linha seguinte. O sensor confirmou a mesma contagem, as mesmas provas de resolução e as âncoras. I4 volta a pending para reconferir o Check do código já registrado em `af9bb52f`, após a suíte do preflight Codex.
- 2026-11-30 12:09 · `I4` · Revalidação em `45a339af`: `bash tests/run-all.sh` terminou com rc 0 e o Check de `bash tests/check-templates.sh` retornou `0 1`. O sensor do TODO confirmou zero violações de formato, 70 itens e zero âncoras fora do alvo. I4 volta a `done` com a entrega `af9bb52f`.
- 2026-11-30 12:57 · `I5` · TDD: a sonda isolada ficou vermelha na base: com y, HEAD, índice, aprovação e ADR mudaram; com stdin fechado, não houve lista. Na entrega 59d02c78, o Check completo deu 0 1, inclusive na recusa após checkout. A sonda de inventário parcial recusou com a causa. O mutante dirigido morreu com rc 1, e tests/run-all.sh terminou com rc 0 na base e na entrega, com 1019 mutantes aplicáveis na entrega.
- 2026-11-30 13:34 · `I6` · O Check passou de `1 0` para `0 1`. PLAN e approve apontam a linha e o vínculo inválido, e o relay recusa materializar o rascunho. O controle do L5b continuou válido. A REVIEW confere a suficiência da prova. O mutante dirigido morreu com rc 1, e `tests/run-all.sh` deu rc 0 na base e na entrega, com 1020 mutantes aplicáveis. Entrega `6ca59ad5`.
- 2026-11-30 14:14 · `I7` · O Check passou de `1 0 0` para `0 1 1` em nove blocos, inclusive KAIZEN. Em cópia descartável, retirar só a orientação de timeout deu `1 0 1` e retirar só a de remoção deu `1 1 0`. `tests/run-all.sh` deu rc 0 na base e na entrega. Os dois achados citam suas provas e a entrega `1b6f504b`. O TODO segue com 70 itens e zero âncoras fora do alvo.
- 2026-11-30 14:58 · `I8` · Check `1 0` → `0 1`. Claude usa a lista da sonda e Codex usa as raízes ativas. As formas separada, combinada, parcial e ausente foram medidas, incluindo cache sem instalação. A calibração voltou a reconhecer o prefixo da suíte após ajustar a asserção. `bash tests/run-all.sh` deu rc 0 na base e em `5b0c3385`, com 1020 mutantes aplicáveis. O TODO segue com 70 itens e zero âncoras fora do alvo.
- 2026-11-30 16:21 · `R1` · REVIEW r1, achado 1. Provar no preflight a capacidade de Git exigida pela projeção e preservar o controle do publisher.
- 2026-11-30 16:21 · `R2` · REVIEW r1, achados 2 a 4. Provar a branch da missão, a versão em rascunho novo e a recusa quando faltam asserções.
- 2026-11-30 18:37 · `R1` · R1 sabotage: condição forçada a passar → a sonda de capacidade do Git falhou (rc 1).
- 2026-11-30 18:37 · `R1` · R1 sabotage: diagnóstico de suporte suprimido → a sonda de capacidade do Git falhou (rc 1).
- 2026-11-30 18:37 · `R1` · R1 sabotage: ramo de recusa removido → a sonda de capacidade do Git falhou (rc 1).
- 2026-11-30 18:37 · `R1` · R1 sabotage: diagnóstico de recusa sem contabilizar a falha → a sonda de capacidade do Git falhou (rc 1).
- 2026-11-30 18:37 · `R1` · R1 sabotage: fecho do condicional removido → o controle de instalação falhou com erro de sintaxe. A cópia restaurada passou.
- 2026-11-30 18:37 · `R1` · Sob o teto de memória, o npm 12 tentou consultar o registro em HOME novo e o fixture de READ_EXTRA falhou, conforme o TODO já aberto. Com npm_config_update_notifier=false só na verificação isolada, o preflight e o controle do catálogo passaram. PRE_merge_tree_unchecked morreu com rc 1.
- 2026-11-30 18:37 · `R1` · A sonda dirigida falhou sem a implementação e passou com ela. Check 0 1 0 1, com a prova do publisher preservada. Suíte completa rc 0 em 53fd54a8 (21 etapas, 1021 âncoras de mutantes válidas). A documentação de diagnóstico ficou em 5e22c963. R2 segue pending.
- 2026-11-30 19:26 · `R2` · RED antes do conserto: a sonda aceitou a branch divergente, o relay materializou sem marcador e a cópia do sensor aceitou só 32 asserções. Ambos os comandos retornaram rc 1.
- 2026-11-30 19:26 · `R2` · R2 sabotage: branch efetiva substituída pela declarada → a sonda do publisher falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: comparação da branch removida → a sonda do publisher falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: proteção da base suprimida → a sonda do publisher falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: diagnóstico anterior restaurado → a sonda do publisher falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: predicado da versão neutralizado → o teste do relay falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: recusa do rascunho substituída por passagem → o teste do relay falhou (rc 1).
- 2026-11-30 19:26 · `R2` · R2 sabotage: piso anterior de 32 restaurado → a sonda de asserções da REVIEW falhou (rc 1).
- 2026-11-30 19:26 · `R2` · Controles e cópias restauradas verdes nos mesmos tetos: grupo próprio, 45 s e 512 MiB de memória virtual por processo. A sonda do piso confirmou o rc e o diagnóstico da falta de duas asserções, com controle de 34.
- 2026-11-30 19:26 · `R2` · Check 0 1 1 0 1. Espelho do publisher sincronizado pelo instalador e conferido byte a byte. Prosa conferida nos caminhos de publicação e no contrato de novos rascunhos. Suíte completa rc 0 na base 2918c52c e em c2a8db59 (21 etapas, 1021 âncoras de mutantes válidas). O TODO tem 71 itens e zero âncoras fora do alvo.
- 2026-11-30 21:18 · `DOCS` · Manual, glossário e KAIZEN em `91e74918`. TODO 71, zero âncoras fora do alvo, catraca 71. A projeção local não substitui a do envio. Consulte `45-docs.md`.
