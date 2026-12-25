# Notas de execução — Menos voltas e menos espera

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


- 2026-12-24 22:47 · worker · I1: na leitura independente, a regra do caminho fora da pasta da missão vale para QUALQUER commit depois do `reviewed_head`, não só o de disposição (o da própria rodada pode levar `TODO.md`). A terceira frase do comando deve dizer isso.
- 2026-12-24 22:47 · worker · I1: antes do `review-ci`, o recibo do Codex no head tem de estar completo E sem achado aberto, senão o `pr-ready` recusa (`bin/sdd-worker:2388`). A linha de transição para o merge em `commands/sdd-worker.md:131` precisa citar o `review-ci` verde.
- 2026-12-24 22:47 · worker · I1: o aviso sai em repositório cuja pasta de logs é ignorada, como dizem a ADR 0038 e o plano; o `qualquer repositório` da decisão 4 lê-se assim.
- 2026-12-24 22:47 · worker · I2: `CODEX_MAX_TURN_SECONDS=` vazio no arquivo é erro que nomeia a chave, como no modelo `CODEX_TEST_LOOPBACK`.
- 2026-12-24 22:47 · worker · I3: se só parte dos sensores de um Check está no log, a linha inteira roda de verdade. Árvore limpa usa as flags de `CLEAN_TREE_FLAGS`. A Decision 4 da ADR 0038 ganha a exceção do último passo, fechado por `suite green`.
- 2026-12-24 23:26 · `I1` · As quatro sondas do Check falharam antes da implementação. A árvore de `85e840c1` terminou `tests/run-all.sh` com `suite green`, 23 passos e 1.075 âncoras de mutação válidas. As saídas dos sensores e a proposta deram `1 1 1 1 1`.
- 2026-12-24 23:43 · `I2` · As sondas do runner, do recibo e do adaptador falharam na base. O Check deu `1 1 1`. A suíte da árvore de `d97fe224` terminou com `suite green`, 23 passos e 1.076 âncoras válidas. O sensor do Codex detectou o mutante `RUN_codex_turn_limit_unpassed`. Os recibos normal, legado e com ticket atribuído mantiveram a compatibilidade.
- 2026-12-25 00:12 · `I3` · As quatro sondas falharam na base e o Check completo deu `1 1 1 1 1`. A projeção passou a aceitar o recibo ao lado do log, e `RUN_gate_log_in_tree` continuou reprovando. A árvore de `ff563bf3` terminou `tests/run-all.sh` com `suite green`, 23 passos e 1077 âncoras de mutação válidas. A rodada final usou a memória padrão do ambiente após o ShellCheck esgotar o teto de uma rodada anterior. O selftest do leitor reprovou as 15 variantes e a sonda do recibo detectou `RUN_green_suite_receipt_dropped` e `BOOT_green_suite_red_counts`.
- 2026-12-25 00:31 · `I4` · As sondas isoladas falharam na base. O Check deu `1 1 1 1 1` e `tests/run-all.sh` terminou com `suite green`, 23 passos e 1.079 âncoras de mutação válidas na árvore de `c67c3b67`. O gerador conferiu 2.500 documentos, contou 54 recusas a mais e viu zero pendências escaparem. No controle afrouxado, escaparam 24 em 64. Os dois mutantes do aviso foram detectados com controles verdes. O boot sem consertos coincidiu com a base após normalizar o caminho do kit.
- 2026-12-25 01:02 · `I5` · As duas sondas da célula falharam na base e o Check terminou com `1 1 1` na árvore de `4eff86fd`. A suíte terminou com `suite green`, 23 passos e 1081 âncoras de mutação válidas. Os dois mutantes foram detectados com controles verdes. O pathspec exato foi medido com a troca de `README.md` por um diretório com código, que reabriu a QA.
- 2026-12-25 01:20 · `F1` · A QA reproduziu o reúso parcial de uma célula e registrou o comando, a testemunha e o reteste na entrada F1 de `30-handoff-qa.md`.
- 2026-12-25 01:39 · `F1` · A sonda falhou com rc 90 antes do conserto. Na árvore de `5f0bd15b`, o Check deu `1`, a reprodução com log parcial registrou `executed`, saída `1 1` e testemunha `a b`. A suíte terminou com `suite green`, 23 passos e 1081 âncoras de mutação válidas.
- 2026-12-25 01:50 · `F1` · A QA retestou `2c7e6c6`. O Check deu `1`. Com log parcial, a célula deu `1 1`, decisão `executed` e testemunha `a b`. O controle de cobertura integral deu `suite` com testemunha vazia. Evidência em `30-handoff-qa.md`.
- 2026-12-25 02:15 · `R1` · REVIEW r1, achado 1. Log genuíno de outro TEST_CMD emprestou a saída do sensor B ao Check de A e mudou rc 1 para rc 0.
- 2026-12-25 02:15 · `R2` · REVIEW r1, achado 2. O reúso adiantou uma célula, repetiu o efeito de outra no fallback e aceitou cobertura parcial por caminho indireto.
- 2026-12-25 02:42 · `R1` · R1 sabotage: esvaziar o HEAD do recibo → o controle de reúso do produtor compatível executou A.
- 2026-12-25 02:42 · `R1` · R1 sabotage: comparar a seleção do produtor com um comando vazio → o controle de reúso do produtor compatível executou A.
- 2026-12-25 02:42 · `R1` · R1 sabotage: aceitar a marca por substring → o controle com outro comando e comentário coincidente voltou ao falso verde.
- 2026-12-25 02:42 · `R1` · R1 sabotage: omitir a marca do produtor → o controle de reúso do produtor compatível executou A.
- 2026-12-25 02:42 · `R1` · R1 sabotage: retirar a invocação direta da seleção → o controle de `tests/run-all.sh` executou A durante o Check.
- 2026-12-25 02:42 · `R1` · R1 sabotage: retirar a invocação com Bash da seleção → o controle de `bash tests/run-all.sh` executou A durante o Check.
- 2026-12-25 02:42 · `R1` · R1 sabotage: retirar o fechamento do `case` → a sonda do produtor reprovou com erro de sintaxe.
- 2026-12-25 02:42 · `R1` · R1 sabotage: omitir a gravação do recibo → a sonda do worker reprovou por falta do recibo ao lado do log.
- 2026-12-25 02:42 · `R1` · R1 sabotage: repor a escrita só do HEAD → o controle de reúso do produtor compatível executou A.
- 2026-12-25 02:42 · `R1` · R1 sabotage: ignorar o conteúdo do recibo no leitor → o controle com outro produtor voltou ao falso verde.
- 2026-12-25 02:42 · `R1` · R1 sabotage: repor a leitura só do HEAD → o controle com outro produtor voltou ao falso verde.
- 2026-12-25 02:42 · `R1` · A regressão deu rc 90 na base. Em `c9ffc12c`, o Check deu `1`. Com outro produtor, a saída foi `0`, rc agregado 1, decisão `executed` e testemunha `a`. As duas invocações compatíveis deram `suite` com testemunha vazia durante o Check. O controle das 11 sabotagens passou sob grupo próprio, prazo de 20 s e 512 MiB de memória virtual. Após reancorar dez referências do TODO.md, `tests/run-all.sh` terminou com `suite green`, 23 passos e 1081 âncoras de mutação válidas.
