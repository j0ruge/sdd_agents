# Notas de execução — Threads respondidos e orientações do worker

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

- 2026-12-27 12:05 · `I1` · Base `fdecf6b1`: `nice -n 10 bash tests/run-all.sh` passou em 7 min 49 s.
- 2026-12-27 12:05 · `I1` · Vermelho em `bash tests/check-worker.sh` antes do conserto (10 min 41 s), Check `1 0`. A fixture registrou `ready` no `thread_A` fechado pelo bot sem resposta e zero escritas para o caso autorizado. A montagem dos casos sem autor foi corrigida antes do verde.
- 2026-12-27 12:05 · `I1` · Sabotagem em cópia com 30 s de limite, grupo de processos próprio e 512 MiB de memória virtual por processo. O controle recusou `thread_A` com rc 1. Suprimir a recusa fez o predicado retornar rc 0 e o probe falhar. A cópia foi restaurada.
- 2026-12-27 12:05 · `I1` · Verde do conserto `e32f4144`: `nice -n 10 bash tests/run-all.sh` passou em 7 min 24 s, com 191 provas do worker e Check de I1 `0 1`. Sintaxe, ShellCheck e diff passaram. O TODO mediu 42 âncoras válidas e registrou a resolução em `b3c3b6d4`.
- 2026-12-27 12:50 · `I2` · Base `b28d8084`: `nice -n 10 bash tests/run-all.sh` passou em 8 min. O vermelho focado passou pelas demais asserções do kaizen em 34 s e falhou nas duas provas novas. Com Documentation B e piso B, `run` e `status` concluíram com rc 0 e repetiram a promessa de merge imediato.
- 2026-12-27 12:50 · `I2` · Verde focado em 33 s. A prova do procedimento recusou seis cópias incompletas, sob limite de 30 s, grupo próprio e 512 MiB de memória virtual por processo. A fixture também conferiu que o piso A recusa a rodada mais nova em B. Sintaxe, ShellCheck e diff passaram.
- 2026-12-27 12:50 · `I2` · A cópia temporária limpa em `da173c3c` passou em `nice -n 10 bash tests/run-all.sh` em 8 min 42 s, com 192 provas do worker. No mesmo HEAD, o `--green` com leitor idêntico ao do runtime passou em 42 s, I1 `0 1` e I2 `0 1 0 1`. O TODO tem 42 âncoras válidas e cinco títulos vinculados aos consertos.
- 2026-12-27 12:50 · `I2` · O isolamento Git dos sensores remove GIT_DIR e GIT_WORK_TREE do harness. O replay direto leu os metadados anteriores do checkout. A cópia em /tmp falhou no controle de autonomia que exige um checkout fora dos diretórios temporários. Uma edição prematura no script temporário também invalidou o código de saída dessa tentativa. A verificação final usou um clone local descartável fora de /tmp, no mesmo SHA, com leitor e auxiliares idênticos aos do runtime.
- 2026-12-27 13:06 · `F1` · QA confirmou que `run` e `status` anunciam PR aberto com `MERGED`. Reprodução na seção F1 de `30-handoff-qa.md`.
- 2026-12-27 13:37 · `F1` · Base `2ed49280`: `nice -n 10 bash tests/run-all.sh` passou em 7 min 54 s. A jornada da QA voltou com rc 1, com uma afirmação incorreta em run e duas em status. O vermelho de `tests/check-kaizen.sh` ocorreu em 48 s nos cenários MERGED e CLOSED, com os controles de PR aberto em A e B verdes.
- 2026-12-27 13:37 · `F1` · Conserto `38a0664d`: a jornada da QA retornou rc 0 e o sensor focado passou em 42 s. Sintaxe, ShellCheck e diff passaram. A suíte em cópia limpa apontou oito âncoras deslocadas no TODO em 7 min 57 s. As referências foram ajustadas em `9cc73724` e `bash tests/check-todo.sh --anchors TODO.md` mediu 42 âncoras válidas.
- 2026-12-27 13:37 · `F1` · Verde em `9cc73724`: `nice -n 10 bash tests/run-all.sh` passou em 7 min 59 s e o Check literal de F1 retornou `0 1 0` em 52 s no mesmo SHA. A cópia local permaneceu limpa e a fixture de autonomia usou o checkout da missão para criar seu controle fora de /tmp.
- 2026-12-27 13:49 · `F1` · QA repetiu o Check em `980eb4e51c39e972f93a6f744e3f7c5f77edd78b` com resultado `0 1 0`. Com GitHub simulado, `run` e `status` retornaram rc 0, exibiram `PR merged` e indicaram `sdd close`. O sensor confirmou PR aberto em A e B e PR encerrado sem merge. As sete provas do worker passaram. A suíte do runner já estava verde nesse SHA.
- 2026-12-27 14:00 · `R1` · REVIEW r1 em `e9234a14`: os achados 1–3 registram três regras de procedimento que o sensor deixou passar nas cópias alteradas. A suíte e os Checks de I1, I2 e F1 ficaram verdes, com Test Coverage B e Documentation B.
- 2026-12-27 14:33 · `R1` · Base `9202d417`: `nice -n 10 bash tests/run-all.sh` passou em aproximadamente 7 min 53 s. O procedimento íntegro e as três cópias da REVIEW passaram no sensor anterior.
- 2026-12-27 14:33 · `R1` · Vermelho: o recorte de `tests/check-worker.sh` devolveu rc 1 com as três falhas esperadas. A execução avulsa completa mostrou as mesmas falhas e depois atingiu o limite de 180 s, rc 124. Sintaxe, ShellCheck, diff e as 43 âncoras do TODO passaram.
- 2026-12-27 14:33 · `R1` · Sabotagens em cópias fora da árvore, com grupo próprio, timeout de 30 s e limite de 512 MiB. O recorte sem mutação passou sob os mesmos limites.
- 2026-12-27 14:33 · `R1` · R1 sabotage: retirada da confirmação do conserto antes da resposta → falhou a prova de resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: troca da proibição por ordem de abrir rodada exclusiva → falhou a prova de LOW de comportamento
- 2026-12-27 14:33 · `R1` · R1 sabotage: liberação da união de F6 sem preservar os dois lados → falhou a prova de união de F6
- 2026-12-27 14:33 · `R1` · R1 sabotage: desativada a condição que verifica a confirmação → falhou a prova de resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: mantidas as quebras de linha no texto comparado → falhou a prova de resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitido o diagnóstico da confirmação → falhou a prova de resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: removido o fecho da condição de confirmação → Bash recusou a sintaxe
- 2026-12-27 14:33 · `R1` · R1 sabotage: reposta a condição de LOW sem a negação → falhou a prova de LOW de comportamento
- 2026-12-27 14:33 · `R1` · R1 sabotage: reposta a condição de F6 sem a restrição → falhou a prova de união de F6
- 2026-12-27 14:33 · `R1` · R1 sabotage: trocado o nome da função de prova → o Check perdeu as três linhas de aprovação
- 2026-12-27 14:33 · `R1` · R1 sabotage: contaminado o estado local de cada prova → falharam as três asserções
- 2026-12-27 14:33 · `R1` · R1 sabotage: ignorada a falha no texto original → a comparação perdeu a recusa da resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: suprimido o diagnóstico do texto original → a comparação perdeu a recusa da resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: removido o fecho do controle do texto original → Bash recusou a sintaxe
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitida a execução da variante → o controle de cópia intacta revelou falso verde
- 2026-12-27 14:33 · `R1` · R1 sabotage: invertida a condição de aprovação da prova → falharam as três asserções
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitida a emissão da aprovação → o Check perdeu as três linhas de aprovação
- 2026-12-27 14:33 · `R1` · R1 sabotage: removido o ramo alternativo da prova → o recorte devolveu rc 1 no texto íntegro
- 2026-12-27 14:33 · `R1` · R1 sabotage: suprimida a falha explícita → o controle de cópia intacta detectou rc 0 incorreto
- 2026-12-27 14:33 · `R1` · R1 sabotage: removido o fecho da decisão final → Bash recusou a sintaxe
- 2026-12-27 14:33 · `R1` · R1 sabotage: removido o fecho da função de prova → Bash recusou a sintaxe
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitida a chamada da prova de resposta automática → o Check perdeu a linha de aprovação correspondente
- 2026-12-27 14:33 · `R1` · R1 sabotage: tornada inócua a edição da confirmação → falhou a prova de resposta automática
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitida a chamada da prova de LOW → o Check perdeu a linha de aprovação correspondente
- 2026-12-27 14:33 · `R1` · R1 sabotage: tornada inócua a edição de LOW → falhou a prova de LOW de comportamento
- 2026-12-27 14:33 · `R1` · R1 sabotage: omitida a chamada da prova de F6 → o Check perdeu a linha de aprovação correspondente
- 2026-12-27 14:33 · `R1` · R1 sabotage: tornada inócua a edição de F6 → falhou a prova de união de F6
- 2026-12-27 14:33 · `R1` · Verde em `ec7e9a3b`: `nice -n 10 bash tests/run-all.sh` passou em 8 min 3 s, com 195 provas do worker. No mesmo SHA, o leitor idêntico ao do runtime conferiu os quatro Checks em 46 s. R1 retornou `0 1 1 1`.

- 2026-12-27 14:44 · `QA` · Revalidação pós-R1 em `2f3c27e273214f89c889c75e4dc625de7c3d068d`: suíte verde do runner, dez provas focadas do worker sem falhas, três jornadas de terminal com GitHub simulado e quatro Checks verdes. F1 retornou `0 1 0`.
2026-12-27 14:56 · `R2` · REVIEW r2 em `6a464f46e02c4ab7b0ce73dc087b9f7ab330728a`: R1 verificado, suíte e quatro Checks verdes. Achados 1–2 viraram R2 por falso verde com regras comentadas e falso vermelho com quebra de linha equivalente.
- 2026-12-27 15:36 · `R2` · Base em `c54d19d0`: `nice -n 10 bash tests/run-all.sh` retornou 0, com 195 provas do worker.
- 2026-12-27 15:36 · `R2` · Vermelho TDD no recorte de 6 provas: três regras comentadas foram aceitas e a edição negativa reformatada ficou inócua. Rc 1, duas falhas agrupadas.
- 2026-12-27 15:36 · `R2` · Verde TDD: seis provas passaram na formatação original e na da REVIEW r2. Bash -n, ShellCheck e git diff --check retornaram 0.
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a declaração local de visible (linha 4742) → sem falha no recorte, as chamadas em subshell já isolam a variável
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o início da leitura em Python (linha 4743) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o filtro dos comentários (linha 4744) → Bash recusou a remoção da linha e o grupo de comentários falhou com o filtro neutralizado
- 2026-12-27 15:36 · `R2` · R2 sabotage: reposta a declaração local antiga em duplicata (linha 4742) → sem falha no recorte, a segunda declaração repete as mesmas variáveis
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a extração visível de review (linha 4746) → falharam as provas de orientação, incluindo o grupo de comentários
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a extração visível da parada F6 (linha 4747) → falharam as provas de orientação, incluindo o grupo de comentários
- 2026-12-27 15:36 · `R2` · R2 sabotage: reposta a extração anterior de review (linha 4744) → falhou a prova das regras comentadas
- 2026-12-27 15:36 · `R2` · R2 sabotage: reposta a extração anterior da parada F6 (linha 4745) → falhou a prova das regras comentadas
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a definição da edição da confirmação (linha 4815) → Bash detectou a variável sem valor
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o argumento da edição em R1 (linha 4817) → falhou a prova de confirmação de R1
- 2026-12-27 15:36 · `R2` · R2 sabotage: reposta a edição antiga como argumento de R1 (linha 4814) → a prova de confirmação de R1 falhou com a quebra movida
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a limpeza de got antes do grupo de comentários (linha 4823) → um diagnóstico anterior contaminou o grupo e removeu a aprovação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a validação do procedimento íntegro (linha 4824) → o grupo perdeu a falha com um diagnóstico prévio injetado
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o controle da confirmação comentada (linha 4825) → o vermelho perdeu o diagnóstico da confirmação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a abertura do comentário da confirmação (linha 4826) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o fechamento do comentário e a ordem contrária (linha 4827) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o controle do LOW comentado (linha 4828) → o vermelho perdeu o diagnóstico de LOW
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a edição que comenta a regra do LOW (linha 4829) → falhou a prova das regras comentadas
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o controle de F6 comentado (linha 4830) → o vermelho perdeu o diagnóstico de F6
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a edição que comenta a condição de F6 (linha 4831) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a decisão final do grupo de comentários (linha 4832) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a linha de aprovação do grupo de comentários (linha 4833) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a abertura do ramo de falha do grupo de comentários (linha 4834) → falhou a prova das regras comentadas
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a linha de falha do grupo de comentários (linha 4835) → o vermelho perdeu a linha de falha dos comentários
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida os argumentos do diagnóstico dos comentários (linha 4836) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o fecho do grupo de comentários (linha 4837) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a definição do caminho da cópia reformatada (linha 4839) → Bash detectou a variável sem valor
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o início da edição que move a quebra (linha 4840) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a inserção da quebra depois de fixes (linha 4841) → falhou a prova de reformatação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a união quando fixes já termina a linha (linha 4842) → a prova da reformatação falhou na entrada já reformatada
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o fecho da edição que grava a cópia (linha 4843) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a limpeza de got antes do grupo da reformatação (linha 4844) → um diagnóstico anterior contaminou o grupo e removeu a aprovação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a comparação com o original (linha 4845) → a prova aceitou uma cópia idêntica injetada
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a leitura da cópia reformatada (linha 4846) → Bash detectou a variável sem valor
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a validação da leitura da cópia reformatada (linha 4847) → a prova perdeu a falha com um diagnóstico injetado na cópia
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a chamada da edição negativa na cópia reformatada (linha 4848) → o vermelho perdeu o diagnóstico da edição inócua
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida os argumentos da edição negativa na cópia reformatada (linha 4849) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a decisão final do grupo da reformatação (linha 4850) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a linha de aprovação do grupo da reformatação (linha 4851) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a abertura do ramo de falha do grupo da reformatação (linha 4852) → falhou a prova de reformatação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida a linha de falha do grupo da reformatação (linha 4853) → o vermelho perdeu a linha de falha da reformatação
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida os argumentos do diagnóstico da reformatação (linha 4854) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · R2 sabotage: omitida o fecho do grupo da reformatação (linha 4855) → Bash recusou a sintaxe
- 2026-12-27 15:36 · `R2` · Verificação em cópia limpa do commit. O isolamento de Git dos sensores retira o apontamento para o Git gravável do harness na árvore original.
- 2026-12-27 15:36 · `R2` · Verde em `e884ae3e`: `nice -n 10 bash tests/run-all.sh` retornou 0 em 678 s, com 197 provas do worker. O leitor idêntico ao do runtime confirmou cinco Checks em 49 s. R2 retornou `0 1 1`.
- 2026-12-27 15:49 · `QA` · Revalidação após R2 em `009c62cd`: suíte verde do runner com 197 provas do worker, recorte de 12 provas sem falhas e cinco Checks verdes. F1 retornou `0 1 0` e o replay confirmou PR integrado e `sdd close` em `run` e `status`.
- 2026-12-27 16:16 · `R3` · Achados 1–2 da REVIEW r3. Exemplos cercados deixaram três ordens contrárias passarem, e duas quebras equivalentes quebraram o controle de comentário.
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4584) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4585) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4584) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4585) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4590) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4591) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4590) de `tests/check-worker.sh` → a edição nova sobrescreveu a mesma cópia antes de o leitor usá-la
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4741) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4742) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4746) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4747) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4749) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4750) de `tests/check-worker.sh` → falhou a prova de regras comentadas entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4751) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4752) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4753) de `tests/check-worker.sh` → falhou a prova de regras comentadas entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4754) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4755) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4744) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4765) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4754) de `tests/check-worker.sh` → falhou a prova de orientação geral da rodada e do checkout entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4755) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4835) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4836) de `tests/check-worker.sh` → o recorte deixou de emitir oito provas verdes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4837) de `tests/check-worker.sh` → falhou a prova de regras comentadas entre outras
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4838) de `tests/check-worker.sh` → o recorte deixou de emitir oito provas verdes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4840) de `tests/check-worker.sh` → falhou a prova de regras comentadas
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4826) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: reposta a linha anterior (4827) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4850) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4851) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4852) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4853) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4854) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4855) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4856) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4857) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4858) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4859) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4860) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4861) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4862) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4863) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4864) de `tests/check-worker.sh` → falhou a prova de recusa de exemplos cercados
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4865) de `tests/check-worker.sh` → a prova negativa perdeu o diagnóstico da asserção
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4866) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4885) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4886) de `tests/check-worker.sh` → equivalente para a execução porque altera documentação ou espaçamento
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4887) de `tests/check-worker.sh` → o recorte deixou de emitir oito provas verdes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4888) de `tests/check-worker.sh` → o recorte deixou de emitir oito provas verdes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4889) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4890) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4891) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4892) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4893) de `tests/check-worker.sh` → o recorte deixou de emitir oito provas verdes
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4894) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4895) de `tests/check-worker.sh` → a omissão reaproveitou o resultado vazio de R2 no controle verde. A troca por entrada vazia abaixo fez a prova falhar
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4896) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4897) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4898) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: degradada a condição ou a expectativa da linha (4899) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4900) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4901) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4902) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4903) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4904) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4905) de `tests/check-worker.sh` → a prova negativa perdeu o diagnóstico da asserção
- 2026-12-27 16:39 · `R3` · R3 sabotage: omitida a linha nova (4906) de `tests/check-worker.sh` → Bash recusou a sintaxe
- 2026-12-27 16:39 · `R3` · R3 sabotage: trocada a cópia reformatada por entrada vazia na linha (4895) de `tests/check-worker.sh` → falhou a prova de comentário integral nas quebras equivalentes
- 2026-12-27 16:39 · `R3` · Base `6d515d63`: `nice -n 10 bash tests/run-all.sh` retornou 0 em 490 s, com 197 provas do worker.
- 2026-12-27 16:39 · `R3` · Vermelho antes da correção: rc 1 no recorte, oito provas e duas falhas. Os três exemplos indevidos passaram e duas quebras perderam os limites do comentário.
- 2026-12-27 16:39 · `R3` · Verde no recorte: oito provas e zero falhas. As três reformatações mantêm a instrução ativa e o controle comenta as duas frases completas, com diagnóstico exclusivo da confirmação.
- 2026-12-27 16:39 · `R3` · Verde em `3c126a37`: suíte rc 0 em 534 s, com 199 provas do worker. O leitor idêntico ao do runtime confirmou seis Checks em 37 s. R3 retornou `0 1 1`.
- 2026-12-27 16:53 · `QA` · R3 revalidada em `f22461fe147b9aa0cf7473593249be1dbb8b0358`. Três jornadas de terminal com GitHub simulado, 14 provas no recorte e seis Checks verdes. F1 retestado com rc 0 pelo replay de `30-handoff-qa.md`.
- 2026-12-27 17:07 · `REVIEW` · R4 recebe os achados 1–2 da r4. Cerca dentro da lista de F6 aprovou ordem contrária em oito provas e duas quebras equivalentes reprovaram os controles. Test Coverage B.
