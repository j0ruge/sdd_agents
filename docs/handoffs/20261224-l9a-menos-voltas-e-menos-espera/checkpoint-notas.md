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
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2268 do leitor (nova) → controle verde. o escopo de script fica isolado nos pontos de chamada e recebe o valor antes de cada uso.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2269 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2270 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2271 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2272 do leitor (nova) → controle verde na primeira passada. A forma degradada foi retestada com sonda específica.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2268 do leitor (anterior) → controle verde. a variável rest antiga fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2269 do leitor (anterior) → controle verde. a reinicialização duplicada ocorre antes do primeiro preenchimento.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2270 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2271 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2272 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2347 do leitor (nova) → controle funcional do leitor reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2348 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2349 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2350 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2351 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2352 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2353 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2354 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2355 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2356 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2357 do leitor (nova) → sonda de contagem de diretório em atribuição reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2358 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2359 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2360 do leitor (nova) → sonda de reúso e fallback do log reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2361 do leitor (nova) → controle verde na primeira passada. A forma degradada foi retestada com sonda específica.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2362 do leitor (nova) → sonda de execução única do fallback reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2363 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2364 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2365 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2370 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2371 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2348 do leitor (anterior) → controle verde. a segunda declaração local só acrescenta nomes sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2349 do leitor (anterior) → controle verde. os dados da rodada passaram ao laço que emite o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2350 do leitor (anterior) → controle verde. os mapas ainda estão vazios quando são declarados pela segunda vez.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2381 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2382 do leitor (nova) → controle verde na primeira passada. A forma degradada foi retestada com sonda específica.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2360 do leitor (anterior) → sonda de ordem das linhas reprovou por deixar fatias temporárias.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2361 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2389 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2368 do leitor (anterior) → controle verde. a guarda combinada já rejeita o prefixo vazio.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2397 do leitor (nova) → controle verde na primeira passada. A forma degradada foi retestada com sonda específica.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2376 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2399 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2378 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2403 do leitor (nova) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2382 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2406 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2387 do leitor (anterior) → controle verde na primeira passada. A forma degradada foi retestada com sonda específica.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2388 do leitor (anterior) → controle verde. o laço recalcula o esperado antes de emitir o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2389 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2390 do leitor (anterior) → sonda de reúso e fallback do log reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2391 do leitor (anterior) → controle verde. a decisão seletiva ainda ocorre antes da projeção no laço de execução.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2392 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2393 do leitor (anterior) → controle verde. o resultado descartado do trecho admissível preservou valor e testemunha. A antecipação com resultado usado reprovou file-order.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2394 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2395 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2396 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2397 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2398 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2399 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2401 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2402 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2403 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2404 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2429 do leitor (nova) → sonda de reúso e fallback do log reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2426 do leitor (anterior) → controle verde. o vetor antigo fica ausente e a guarda atual decide pela projeção preparada.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2503 do leitor (nova) → controle funcional do leitor reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2500 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2508 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2509 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2505 do leitor (anterior) → controle verde. a redeclaração local preserva os valores atuais.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2511 do leitor (nova) → controle verde. o subshell já isola os vetores e os consumidores toleram entradas ausentes.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2507 do leitor (anterior) → controle verde. o vetor antigo fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2569 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2570 do leitor (nova) → sonda de ordem das linhas reprovou por deixar fatias temporárias.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2571 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2572 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2565 do leitor (anterior) → sonda de ordem das linhas reprovou por deixar fatias temporárias.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2611 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2604 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2625 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2626 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2627 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2628 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2629 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2630 do leitor (nova) → controle funcional do leitor reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2631 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2632 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2633 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2634 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2635 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2636 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2637 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2638 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2639 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2618 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2619 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2622 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2623 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2624 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2625 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2674 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2675 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2676 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2689 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2670 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, aceitar qualquer cauda → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, permitir expansão no padrão do grep → sonda de expansão dentro do padrão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, aceitar comandos depois do echo → sonda de comando depois da impressão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, contar arquivo antes das linhas anteriores → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2268 do leitor (nova) → controle verde. o escopo de script fica isolado nos pontos de chamada e recebe o valor antes de cada uso.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2272 do leitor (nova) → sonda de capturas repetidas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2268 do leitor (anterior) → controle verde. a variável rest antiga fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2269 do leitor (anterior) → controle verde. a reinicialização duplicada ocorre antes do primeiro preenchimento.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2361 do leitor (nova) → sonda de contagem final em arquivo especial reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2348 do leitor (anterior) → controle verde. a segunda declaração local só acrescenta nomes sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2349 do leitor (anterior) → controle verde. os dados da rodada passaram ao laço que emite o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2350 do leitor (anterior) → controle verde. os mapas ainda estão vazios quando são declarados pela segunda vez.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2382 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2368 do leitor (anterior) → controle verde. a guarda combinada já rejeita o prefixo vazio.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2397 do leitor (nova) → sonda de fatia vazia com separador condicional reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2387 do leitor (anterior) → sonda de caminho literal dentro do padrão da contagem reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2388 do leitor (anterior) → controle verde. o laço recalcula o esperado antes de emitir o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2391 do leitor (anterior) → controle verde. a decisão seletiva ainda ocorre antes da projeção no laço de execução.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2393 do leitor (anterior) → controle verde. o resultado descartado do trecho admissível preservou valor e testemunha. A antecipação com resultado usado reprovou file-order.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2426 do leitor (anterior) → controle verde. o vetor antigo fica ausente e a guarda atual decide pela projeção preparada.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2505 do leitor (anterior) → controle verde. a redeclaração local preserva os valores atuais.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, suprimir a linha 2511 do leitor (nova) → controle verde. o subshell já isola os vetores e os consumidores toleram entradas ausentes.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, repor a linha 2507 do leitor (anterior) → controle verde. o vetor antigo fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, aceitar qualquer cauda → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, permitir expansão no padrão do grep → sonda de expansão dentro do padrão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, aceitar comandos depois do echo → sonda de comando depois da impressão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: primeira implementação, contar arquivo antes das linhas anteriores → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · A primeira execução integral reprovou a interrupção por TERM. A limpeza das fatias passou ao tratador de saída do processo original e a sonda de sinais voltou a passar.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2268 do leitor (nova) → controle verde. o escopo de script fica isolado nos pontos de chamada e recebe o valor antes de cada uso.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2269 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2270 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2271 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2272 do leitor (nova) → sonda de capturas repetidas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2268 do leitor (anterior) → controle verde. a variável rest antiga fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2269 do leitor (anterior) → controle verde. a reinicialização duplicada ocorre antes do primeiro preenchimento.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2270 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2271 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2272 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2347 do leitor (nova) → controle funcional do leitor reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2348 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2349 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2350 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2351 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2352 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2353 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2354 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2355 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2356 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2357 do leitor (nova) → sonda de contagem de diretório em atribuição reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2358 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2359 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2360 do leitor (nova) → sonda de fatia vazia com separador condicional reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2361 do leitor (nova) → sonda de contagem final em arquivo especial reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2362 do leitor (nova) → sonda de execução única do fallback reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2363 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2364 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2365 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2370 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2371 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2348 do leitor (anterior) → controle verde. a segunda declaração local só acrescenta nomes sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2349 do leitor (anterior) → controle verde. os dados da rodada passaram ao laço que emite o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2350 do leitor (anterior) → controle verde. os mapas ainda estão vazios quando são declarados pela segunda vez.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2381 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2382 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2385 do leitor (nova) → sonda de ordem das linhas reprovou por deixar fatias temporárias.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2386 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2360 do leitor (anterior) → sonda de ordem das linhas reprovou por deixar fatias temporárias.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2361 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2393 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2368 do leitor (anterior) → controle verde. a guarda combinada já rejeita o prefixo vazio.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2401 do leitor (nova) → sonda de fatia vazia com separador condicional reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2376 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2403 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2378 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2407 do leitor (nova) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2382 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2410 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2387 do leitor (anterior) → sonda de caminho literal dentro do padrão da contagem reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2388 do leitor (anterior) → controle verde. o laço recalcula o esperado antes de emitir o resultado.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2389 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2390 do leitor (anterior) → sonda de reúso e fallback do log reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2391 do leitor (anterior) → controle verde. a decisão seletiva ainda ocorre antes da projeção no laço de execução.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2392 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2393 do leitor (anterior) → controle verde. o resultado descartado do trecho admissível preservou valor e testemunha. A antecipação com resultado usado reprovou file-order.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2394 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2395 do leitor (anterior) → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2396 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2397 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2398 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2399 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2401 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2402 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2403 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2404 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2433 do leitor (nova) → sonda de reúso e fallback do log reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2426 do leitor (anterior) → controle verde. o vetor antigo fica ausente e a guarda atual decide pela projeção preparada.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2512 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2513 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2505 do leitor (anterior) → controle verde. a redeclaração local preserva os valores atuais.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2515 do leitor (nova) → controle verde. a CLI executa cada leitura em processo próprio e os consumidores toleram vetores ausentes.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2507 do leitor (anterior) → controle verde. o vetor antigo fica sem leitor.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2612 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2604 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2626 do leitor (nova) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2627 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2628 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2629 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2630 do leitor (nova) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2631 do leitor (nova) → controle funcional do leitor reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2632 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2633 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2634 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2635 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2636 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2637 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2638 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2639 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2640 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2618 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2619 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2622 do leitor (anterior) → sonda de reúso dos dois sensores cobertos reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2623 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2624 do leitor (anterior) → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor a linha 2625 do leitor (anterior) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2675 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2676 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: suprimir a linha 2677 do leitor (nova) → Bash reprovou a estrutura da função.
- 2026-12-25 03:10 · `R2` · R2 sabotage: aceitar qualquer cauda → sonda de ordem das linhas reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: permitir expansão no padrão do grep → sonda de expansão dentro do padrão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: aceitar comandos depois do echo → sonda de comando depois da impressão reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: contar arquivo antes das linhas anteriores → sonda de ordem da leitura de arquivo reprovou.
- 2026-12-25 03:10 · `R2` · R2 sabotage: repor subshell nas medições → prazo de 25 s atingido no grupo da sonda.
- 2026-12-25 03:10 · `R2` · A regressão saiu com rc 90 na base. Em `7ec3d723`, o Check deu `1 1`. Ordem e fallback deram `1 0`, rc 1, com testemunhas `a` e `a fim`. O log parcial com caminho indireto registrou `executed` e `a b`. O reúso integral registrou `suite` com testemunha vazia. Das 104 variantes finais, 90 reprovaram e 14 preservaram o comportamento medido, com justificativas acima. Os controles passaram sob grupo próprio, prazo de 25 s e 512 MiB de memória virtual. `tests/run-all.sh` concluiu com `suite green`, 23 passos e 1081 âncoras válidas.
- 2026-12-25 03:25 · `F2` · A QA reproduziu o falso verde em 30-handoff-qa.md, seção F2. Com log do mesmo HEAD, o Check deu `1 1` como `suite`; ao vivo, deu `1 0`, rc 1, com uma única execução de A. F1, R1 e R2 passaram no reteste.
- 2026-12-25 03:47 · `F2` · A sonda reprovou na implementação de `c350ab9a` com `1 1`, rc 0 e decisão `suite`. Em `7d058128`, o Check imprimiu `1`; o percurso com e sem log deu `1 0`, rc 1, decisão `executed`, testemunha `a` e prova `stale`. O controle integral de F1 deu `1 1` como `suite`, com testemunha vazia. `bash tests/run-all.sh` terminou com `suite green`, 23 passos e 1081 âncoras válidas. Uma chamada avulsa da fixture herdou o Git do harness e gerou um commit temporário, retirado da branch antes do reteste, com a configuração local restaurada.
- 2026-12-25 04:00 · `F2` · A QA confirmou em 4c1f42db que o Check imprime 1 e que o percurso de 30-handoff-qa.md devolve 1 0, rc 1, executed, testemunha a e prova stale com e sem o log. O controle integral de F1 devolveu 1 1 como suite, com a testemunha vazia. A suíte de abertura terminou com suite green e 23 passos.
- 2026-12-25 04:19 ·  · Achado 1 da r2. A célula de dois sensores retornou , rc 1, ao vivo e , rc 0, com o log genuíno. O Check exige preservar a ordem efetiva dos sensores.
- 2026-12-25 04:19 ·  · Achado 2 da r2. Duas projeções divergentes repetiram o sensor ao vivo. Sem log e no leitor de c9ffc12c houve uma execução compartilhada. O Check exige a mesma contagem no fallback.
- 2026-12-25 04:19 · `R3` · Registro completo do achado 1 da r2. A célula retornou `1 0`, rc agregado 1, ao vivo e `1 1`, rc 0, com o log genuíno. O Check exige preservar a ordem efetiva entre sensores.
- 2026-12-25 04:19 · `R4` · Registro completo do achado 2 da r2. Duas projeções divergentes repetiram o sensor. O percurso sem log e o leitor de `c9ffc12c` fizeram uma execução compartilhada. O Check mede essa contagem no fallback.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2294 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2294 reposta → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2321 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2341 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2340 reposta → o quarto campo da linha nova prevalece sobre a saída extra anterior.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2365 removida → as três variáveis continuam atribuídas antes do uso neste chamador.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2382 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2383 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2384 removida → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2385 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2380 reposta → a leitura nova sobrescreve as faixas da leitura anterior.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2392 removida → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2387 reposta → a atribuição nova sobrescreve a atribuição reposta.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2396 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2397 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2398 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2399 removida → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2400 removida → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2393 reposta → a atribuição reposta repete os mesmos limites.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2745 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2736 reposta → o novo piso de sondas sobrescreve a atribuição anterior reposta.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 2757 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 2748 reposta → o novo piso de regras sobrescreve a atribuição anterior reposta.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3400 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3401 removida → controle de reúso de sensores em células separadas (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha anterior 3391 reposta → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3533 removida → controle da projeção integral (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3687 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3688 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3689 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3690 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3691 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3692 removida → as variáveis ainda ficam confinadas ao subshell da fixture.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3693 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3694 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3695 removida → a atribuição args=() ainda cria o array no subshell.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3696 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3697 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3698 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3699 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3700 removida → a fixture isolada não tem hooks e o ambiente do teste já fornece identidade.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3701 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3702 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3703 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3704 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3705 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3706 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3707 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3708 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3709 removida → prova do produtor para o passo intermediário (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3710 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3711 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3712 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3713 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3714 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3715 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3716 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3717 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3718 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3719 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3720 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3721 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3722 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3723 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3724 removida → prova do produtor para ordem serial invertida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3725 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3726 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3727 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3728 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3729 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3730 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3731 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3732 removida → ordem mascarada pelos cabeçalhos, ao vivo (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3733 removida → ordem serial invertida, ao vivo (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3734 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3735 removida → prova do produtor para saída agrupada (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3736 removida → preparação do produtor ou leitura do recibo reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3737 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3738 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3739 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3740 removida → sonda da testemunha do produtor (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3741 removida → sonda da testemunha do produtor (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3742 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3743 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3744 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3745 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3746 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3747 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3748 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3749 removida → controle serial compatível, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3750 removida → ordem serial invertida, ao vivo (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3751 removida → execução da sonda falhou ao preparar ou medir a fixture (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3752 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3753 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3754 removida → sonda de ordem com projeção deliberadamente incorreta (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3755 removida → sonda de ordem com projeção deliberadamente incorreta (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3756 removida → sonda de ordem com projeção deliberadamente incorreta (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3757 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3758 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3759 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 3760 removida → sonda de ordem com projeção deliberadamente incorreta (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5509 removida → contagem de sondas ou despacho verde da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5510 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5511 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5512 removida → contagem de sondas ou despacho verde da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5513 removida → despacho vermelho da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5514 removida → despacho vermelho da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5515 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, linha 5516 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 522 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 523 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 524 removida → produtor não marcou a suíte serial (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 525 removida → produtor não marcou a suíte serial (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 526 removida → saída dos passos divergiu (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha 527 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: run-all.sh, linha anterior 522 reposta → produtor não marcou a suíte serial (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2008 removida → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha anterior 2008 reposta → mudança de comentário ou separação visual sem efeito executável.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2069 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2070 removida → comparação da suíte aceitou marca serial inválida (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2071 removida → comparação da suíte aceitou saída divergente (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha anterior 2069 reposta → comparação das saídas da suíte reprovou (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2076 removida → altera só o diagnóstico da comparação quando ela falha.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha 2077 removida → validação de sintaxe reprovou.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha anterior 2074 reposta → altera só o diagnóstico da comparação quando ela falha.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-health.sh, linha anterior 2075 reposta → altera só o diagnóstico da comparação quando ela falha.
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, aceitar marca dentro de saída de sensor → ordem mascarada pelos cabeçalhos, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, aceitar passos sem prova serial → ordem mascarada pelos cabeçalhos, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, aceitar passos fora de sequência → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, comparar só ordem crescente sem exigir adjacência → passo intermediário, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, pular só a captura e manter a projeção parcial → ordem serial invertida, com log (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, reduzir o piso de sondas a 500 → contagem de sondas ou despacho verde da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · R3 sabotage: check-checkpoint.sh, reduzir o piso de regras a 18 → contagem de sondas ou despacho verde da regressão (rc 1).
- 2026-12-25 04:39 · `R3` · A suíte de abertura passou em `7ee0ecd5`. A regressão falhou com rc 90 nessa base: os dois casos da r2 e o passo intermediário deram `1 1`, rc 0, como `suite`. Em `15f4f006`, os três deram `1 0`, rc 1, `executed` e testemunha `a b`, com e sem log. O controle serial compatível deu `1 1`, rc 0, `suite` e testemunha vazia. Das 133 variantes finais, 112 reprovaram e 21 preservaram o comportamento medido pelas razões registradas acima. Os controles passaram em grupo próprio, com prazo de 25 s e 512 MiB de memória virtual. O Check deu `1` e `tests/run-all.sh` terminou com `suite green`, 23 passos e 1081 âncoras válidas.
