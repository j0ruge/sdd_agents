# Notas de execução — Menos código e menos repetição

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

- 2026-12-26 15:33 · `I1` · Base `6ca43ef48021bb8b95923250c8ffdb91238a3f3f` limpa: `nice -n 10 bash tests/run-all.sh` rc 0, 463 s. Vermelho do TDD com a sonda sobre a implementação da base: `nice -n 10 bash tests/check-health.sh` rc 1, 121 s, uma chamada nova de cada sensor mesmo após a suíte verde.
- 2026-12-26 15:33 · `I1` · Sonda em `nice -n 10 bash tests/check-health.sh`, rc 0 em 108 s, e Check I1 `0 1` na suíte de integração. Chamadas novas do sensor principal em reúso, commit diferente, árvore suja, suíte vermelha e saída ausente: `0 1 1 1 1`. Na saída ausente, o vizinho teve zero chamadas. A célula com esperado errado ficou vermelha com zero chamadas de ambos. Num controle adicional com duas suítes sobrepostas, a anterior verde não republicou o marcador da mais nova vermelha.
- 2026-12-26 15:33 · `I1` · `nice -n 10 bash tests/check-checkpoint.sh` rc 0 em 65 s com os arquivos fixos. Uma tentativa foi descartada após `pool.sh` mudar enquanto a fixture de REVIEW ainda o copiava. ShellCheck, idioma e âncoras do TODO passaram.
- 2026-12-26 15:33 · `I1` · A primeira leva fria, em checkout sob /tmp, levou 477 s e terminou com rc 1 em F6 e R11. Os dois Checks dependem do rc integral de `check-worker.sh`, cujo probe de snapshot requer uma raiz gravável fora de /tmp. Repeti o par no mesmo SHA em checkout descartável na área gravável do workspace. Saída da tentativa descartada em `/tmp/sdd-l9c-i1.z4TR3c/location-reject`.
- 2026-12-26 15:33 · `I1` · Medição pareada em checkout temporário limpo no SHA `0cfb81fd03826883095c0d8458e0183b1ea3cad6`. Seis vagas automáticas em 20 CPUs, 22.246 MiB de memória disponível, 30.025 MiB livres em /tmp e carga inicial 1,44 / 5,05 / 5,47. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md`: 464 s a frio e 1 s com reúso, ambos rc 0 e os mesmos dez resultados por ID, esperado, observado e rc. Entre as duas levas, `nice -n 10 bash tests/run-all.sh` rc 0 em 466 s, `suite green`. 4 sensores evitaram nova execução (check-autonomy.sh, check-worker.sh, check-codex-runner.sh, check-gates.sh). A referência histórica da r9 da L9a foi 446 s. Saídas da medição em `/tmp/sdd-l9c-i1.z4TR3c`.
- 2026-12-26 15:53 · `I2` · Base limpa ddc7dfe4d1d76934e42c5cd23bdb77c0cf302ea3: `nice -n 10 bash tests/run-all.sh` rc 0, 465 s. Vermelho com a sonda sobre as fontes da base: `nice -n 10 bash tests/check-hat.sh` rc 1, 10 s, 0/4 chapéus e 0/7 pontos de entrada.
- 2026-12-26 15:53 · `I2` · No conserto 4520c280, `nice -n 10 bash tests/check-hat.sh` rc 0, 8 s, Check `0 1`: 4/4 chapéus e 7/7 pontos de entrada. A sonda permanente lê a regra em inglês e a leitura pontual dos dois parágrafos confirmou 2/2. `./bin/sdd install` mostrou as diferenças e `./bin/sdd install --force` sincronizou os seis espelhos. As sete fontes somaram +66/-53 em `git diff --stat`, com saída em /tmp/sdd-l9c-i2.hD89XX/sources.stat.
- 2026-12-26 15:53 · `I2` · Sonda em cópias com `timeout -k 10 30` e `ulimit -v 262144`: controle original rc 0 antes e depois. Retirar a orientação do terceiro conserto no executor deu 3/4, retirar a referência de DOCS deu 6/7 e retirar cada uma das três exceções da regra em inglês deu 0/1. Cada cópia alterada retornou rc 1.
- 2026-12-26 15:53 · `I2` · Suíte de integração: `nice -n 10 bash tests/run-all.sh` rc 0, 464 s, `suite green`, na árvore 5065f910c4d7890ae24878d5112f49115d32386c do commit 4520c280. Templates, idioma e ShellCheck verdes. `bash tests/check-todo.sh --anchors TODO.md` mediu 44 âncoras sem desvio. `--resolved` confirmou os marcadores de I1 e I2. Saídas em /tmp/sdd-l9c-i2.hD89XX.
- 2026-12-26 16:14 · `I3` · Base limpa `53f581d5c85d9bd1280e65a15c194a0781bb02a5`: `nice -n 10 bash tests/run-all.sh` rc 0 em 462 s. Vermelho do TDD com a sonda sobre a implementação da base: `nice -n 10 bash tests/check-health.sh` rc 1 em 165 s. O passo recuperável fez uma tentativa e zero avisos, em série e em paralelo.
- 2026-12-26 16:14 · `I3` · Sonda em `d7844c12937398911f4212482f17f4f0360cb40c` com `nice -n 10 bash tests/check-health.sh`, rc 0 em 173 s. Check I1 e I3 `0 1` cada. Matriz (rc, tentativas, avisos): verde `0 1 0`, recuperado `0 2 1`, dois estouros `1 2 1`, estouro e falha comum `1 2 1`, falha comum e 124 precoce `1 1 0` cada, mutante com estouro `124 1 0` e mutante com 124 precoce `1 1 0`. A fixture serial passou com os arquivos de apoio exigidos pelo lint.
- 2026-12-26 16:14 · `I3` · Recuperação paralela em 4 s, com rc 0, duas tentativas no mesmo passo e um aviso. Replay com a testemunha parcial exigida ficou vermelho, uma nova chamada do repetido e zero do vizinho. Após falha comum da suíte, ambos rodaram no replay. Saídas em /tmp/sdd-l9c-i3.zijhaF.
- 2026-12-26 16:24 · `I3` · Árvore limpa no Git do harness em `f752474c624a1163ac3c89d1bfd93fee3c76fae1`. `nice -n 10 bash tests/run-all.sh` rc 0 em 463 s, `suite green`, 23 passos. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` no mesmo SHA, rc 0 em 140 s, I1, I2 e I3 com `0 1`. O leitor isolou o Git do harness e executou os sensores sobre os mesmos arquivos. Forma, 44 âncoras e duas resoluções do TODO conferidas. Saídas e recursos em /tmp/sdd-l9c-i3.zijhaF.
- 2026-12-26 16:38 · `F1` · A QA reproduziu a repetição indevida de um 124 antes do prazo em série e em paralelo e o falso inconclusivo em mutante. Reprodução e reteste em `30-handoff-qa.md`, seção F1.
- 2026-12-26 16:59 · `F1` · Base limpa `29ebf417` verde pelo gate de abertura. `nice -n 10 bash tests/check-health.sh` com a sonda sobre a base, rc 1 em 180 s. No conserto `75c5a4a8`, replay da CLI com rc 1, uma tentativa e zero avisos em série, em paralelo e em mutante. O controle de SIGKILL por prazo manteve rc 124 em mutante. `nice -n 10 bash tests/run-all.sh` na árvore limpa do conserto, rc 0 em 463 s, `suite green`, 23 passos e F1 com uma aprovação. Saídas em /tmp/sdd-l9c-f1.9AuQHo.
- 2026-12-26 17:12 · `F1` · QA retestou a reprodução de `30-handoff-qa.md`, seção F1, em `520c2cd454f9e69f4769279bbbffcd1e97f9dbc0` limpo. Série, paralelo e mutante deram rc 1, uma tentativa e zero avisos. `nice -n 10 bash tests/check-health.sh` deu rc 0 em 179 s, Check de F1 `0 1`. Saídas em /tmp/sdd-l9c-qa-close.KdxMaf.
- 2026-12-26 17:28 · `R1` · A REVIEW r1 reproduziu o achado #1 em duas suítes concorrentes no mesmo checkout. A mais recente saiu com rc 1, o replay deu rc 0 sem chamar o sensor e o controle a frio deu rc 1. Reprodução em 40-review-r1.md.
- 2026-12-26 17:28 · `R2` · A REVIEW r1 confirmou o achado #2. O replay manual chamou o sensor de novo no segundo checkout limpo de mesmo SHA, mas a sonda I1 não mede esse recuo. Reprodução em 40-review-r1.md.
- 2026-12-26 17:49 · `R1` · Base limpa 0318f04c com `nice -n 10 bash tests/run-all.sh`, rc 0 em 462 s. A sonda focal sobre a base retornou rc 1 e reproduziu o achado em 8 s. Suítes anterior e posterior deram rc 0 e 1. Replay paralelo deu rc 0 e zero chamadas por sensor. A frio deu rc 1 e uma chamada por sensor.
- 2026-12-26 17:49 · `R1` · Trava exclusiva no diretório de provas do checkout, liberada antes dos passos. A sonda passou com rc 1 e uma chamada por sensor nos dois replays após a suíte posterior vermelha. O controle elegível manteve zero chamadas adicionais. Sabotagens em cópia com grupo próprio, prazo de 70 s e teto virtual de 1 GiB por processo. Em cada cópia limitada, o passo de lint rodou `bash -n`. O ShellCheck real rodou na suíte completa.
- 2026-12-26 17:49 · `R1` · R1 sabotage: suprimir a trava do produtor → R1 vermelho pelo falso verde no replay paralelo.
- 2026-12-26 17:49 · `R1` · R1 sabotage: trocar a espera pela tentativa sem bloqueio → R1 vermelho pelo falso verde no replay paralelo.
- 2026-12-26 17:49 · `R1` · R1 sabotage: travar o diretório privado de cada execução em vez do diretório comum do checkout → R1 vermelho pelo falso verde no replay paralelo.
- 2026-12-26 17:49 · `R1` · R1 sabotage: exigir diretório de provas preexistente → I1 vermelho, uma chamada por sensor no controle elegível.
- 2026-12-26 17:49 · `R1` · R1 sabotage: restaurar a leitura de `current` antes da trava → R1 vermelho, a captura anterior sobreviveu à troca.
- 2026-12-26 17:49 · `R1` · R1 sabotage: omitir o fechamento do descritor antes dos passos → R1 vermelho, a suíte posterior não atingiu a barreira do sensor.
- 2026-12-26 17:49 · `R1` · `nice -n 10 bash tests/run-all.sh` rc 0 em 462 s, `suite green`, 23 passos e uma aprovação de R1 na árvore cb172518b210558013113c76eb205f36c6e17c4c do commit 2bb0a4a1. Forma do checkpoint e 44 âncoras do TODO conferidas. Saídas em /tmp/sdd-l9c-r1.X4k0uD.
- 2026-12-26 18:08 · `R2` · Base limpa fb8cf799 com `nice -n 10 bash tests/run-all.sh`, rc 0 em 463 s. A saída individual de `check-health.sh` preservada pela suíte deu `0 0` na célula de R2, que exige `0 1`.
- 2026-12-26 18:08 · `R2` · Replay de `40-review-r1.md` com `nice -n 10 bash /tmp/sdd-l9c-review-r1.kbjXrk/replay-checkout.sh`, rc 0 em 4 s. Origem com rc 0 e zero novas chamadas. Outro checkout com rc 1 e uma chamada ao sensor observado.
- 2026-12-26 18:08 · `R2` · Sonda focal em /tmp/sdd-l9c-r2.UmiZ2y/probe.sh, rc 0 em 5 s. A fixture ligada tem dois checkouts limpos com o mesmo SHA e diretório comum do Git. A fonte deu rc 0 e zero chamadas adicionais. O outro checkout deu rc 1, uma chamada por sensor e a testemunha vermelha em I1 com I2 verde.
- 2026-12-26 18:08 · `R2` · Controles de sabotagem em cópia, com grupo próprio, prazo de 35 s mais 5 s de encerramento e limite virtual de 1 GiB por processo. A cópia limitada usa bash -n no passo de lint. O ShellCheck real passou no arquivo e na suíte completa.
- 2026-12-26 18:08 · `R2` · R2 sabotage: chave pelo diretório comum do Git → R2 vermelho. O outro checkout devolveu rc 0 sem chamar os sensores.
- 2026-12-26 18:08 · `R2` · R2 sabotage: remover a guarda de modalidade desconhecida → o controle de seletor inválido devolveu rc 0 e uma aprovação, quando deveria reprovar.
- 2026-12-26 18:08 · `R2` · R2 sabotage: trocar o nome do ramo checkout → R2 vermelho pela recusa do seletor.
- 2026-12-26 18:08 · `R2` · R2 sabotage: usar o mesmo caminho para os dois lados → R2 vermelho ao tentar criar o segundo checkout.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir a criação do segundo checkout → R2 vermelho na verificação de limpeza e SHA.
- 2026-12-26 18:08 · `R2` · R2 sabotage: exigir SHA incorreto na origem → R2 vermelho na verificação de identidade da origem.
- 2026-12-26 18:08 · `R2` · R2 sabotage: exigir SHA incorreto no segundo checkout → R2 vermelho na verificação de identidade do segundo checkout.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir a suíte da origem → R2 vermelho porque o replay executou sensores na origem.
- 2026-12-26 18:08 · `R2` · R2 sabotage: esperar rc 1 da suíte verde → R2 vermelho na verificação do rc da suíte.
- 2026-12-26 18:08 · `R2` · R2 sabotage: remover a falha programada → R2 vermelho porque o segundo checkout devolveu rc 0.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir o replay da origem → R2 vermelho sem o contador de chamadas desse replay.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir o diagnóstico da origem → R2 verde. A linha relata a medição e as asserções usam rc e contadores diretamente.
- 2026-12-26 18:08 · `R2` · R2 sabotage: esperar novas chamadas na origem → R2 vermelho no controle de reúso.
- 2026-12-26 18:08 · `R2` · R2 sabotage: repetir o Check na origem em vez de passar a tabela do outro checkout → R2 vermelho porque o segundo replay devolveu rc 0 sem chamadas.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir o diagnóstico do segundo checkout → R2 verde. A linha relata a medição e as asserções usam rc, contadores e saída do leitor.
- 2026-12-26 18:08 · `R2` · R2 sabotage: esperar rc 0 e nenhuma chamada no segundo checkout → R2 vermelho porque o replay executou cada sensor e devolveu rc 1.
- 2026-12-26 18:08 · `R2` · R2 sabotage: exigir valor incorreto do vizinho no segundo checkout → R2 vermelho na conferência de I2.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir o retorno do ramo de isolamento → R2 vermelho quando cai na guarda do caminho sem modalidade.
- 2026-12-26 18:08 · `R2` · R2 sabotage: trocar a descrição da aprovação → a célula R2 voltou a 0 0.
- 2026-12-26 18:08 · `R2` · R2 sabotage: executar a modalidade comum no lugar de checkout → R2 vermelho pela recusa do seletor.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir a impressão do relatório no caminho verde → R2 verde. A impressão dá contexto ao log e a aprovação conserva sua própria linha.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir a aprovação → a célula R2 voltou a 0 0.
- 2026-12-26 18:08 · `R2` · R2 sabotage: omitir a chamada de falha no mundo de chave compartilhada → a sonda reduzida perdeu o rc 1 e a célula ainda reprovou com 0 0.
- 2026-12-26 18:08 · `R2` · Controle íntegro restaurado sob os mesmos limites, rc 0 e uma aprovação. A suíte `nice -n 10 bash tests/run-all.sh` deu rc 0 em 431 s, `suite green`, 23 passos e as seis aprovações. Árvore 29ca61ac16cb6e6ea38d0453456f4edf9c8089ff do commit c53dc75d6b58da6f8e35abbb5babdc634038c099. Saídas em /tmp/sdd-l9c-r2.UmiZ2y.
- 2026-12-26 18:23 · `QA` · QA após R2 em 758bf22a. Suíte do runner verde, seis Checks em 0 1 e retestes de F1, R1 e R2 aprovados. Evidências em 30-handoff-qa.md.
- 2026-12-26 18:39 · `R3` · Achado #1 de `40-review-r2.md`. Falhar ao abrir ou adquirir o lock de publicação permitiu replay paralelo rc 0 com zero chamadas após suíte vermelha. O replay a frio deu rc 1 e uma chamada. As duas reproduções estão no relatório.
- 2026-12-26 18:48 · `R3` · Redesenho com o sim do dono, no lugar do terceiro conserto no mesmo trecho. A corrida parou às 18:46, antes de a sessão do R3 editar arquivos. Saem o ponteiro `current` e a trava. As sondas de reúso rodaram sozinhas em cópia, rc 0, com captura dupla em rc 1 e uma chamada por sensor.
- 2026-12-26 18:48 · `R3` · R3 sabotage: aceitar mais de uma captura → sonda da captura dupla vermelha, rc 0 e zero chamadas.
- 2026-12-26 18:48 · `R3` · R3 sabotage: manter a captura anterior e aceitar mais de uma → R1 vermelho, replay paralelo rc 0 com zero chamadas e a frio rc 1.
- 2026-12-26 18:48 · `R3` · Limite declarado: se o próprio `rm` da captura anterior falhar, ela fica. A pasta é do usuário, com modo 700, e `pool_kept` recusa a que não for gravável.
- 2026-12-26 19:12 · `F2` · Após R3, os sete Checks deram `0 1` e F1 passou no reteste. A reprodução na seção F2 de `30-handoff-qa.md` mostrou replay paralelo rc 0 sem chamadas após a suíte posterior vermelha em série. A frio, rc 1 e uma chamada de cada sensor. F2 aberto para EXEC.
- 2026-12-26 19:37 · `F2` · Regressão isolada vermelha sobre `6277f48e`: replay paralelo rc 0 e chamadas 0 0, a frio rc 1 e chamadas 1 1. Em `68bccf0d`, os dois replays deram rc 1 e chamadas 1 1, com R1, R2 e R3 verdes nas sondas focadas. `nice -n 10 bash tests/run-all.sh`: rc 0 em 533 s, 23 passos e oito aprovações na árvore `5b8e95558b77ac67bef8c9613589f30ddae7ee1f`. Saídas em `/tmp/sdd-l9c-f2.POgUaI`.
- 2026-12-26 19:49 · `QA` · QA após F2 em 2ba98ace. Suíte do runner verde e oito Checks em `0 1`. Replays paralelo e a frio de F2 em rc 1 com uma chamada por sensor. F1, reúso, concorrência, captura dupla e isolamento passaram. Evidências em 30-handoff-qa.md.
2026-12-26 20:06 · `R4` · Achado 1 de `40-review-r3.md`. Com modo 300 após a validação, a suíte serial vermelha reservou uma captura, mas o rm recebeu run.* literal. O replay paralelo deu rc 0 sem chamada e o frio deu rc 1 com uma chamada. F2 e os oito Checks passaram. R4 aberto para EXEC.
- 2026-12-26 20:24 · `R4` · R4 sabotage: retirar a exclusão da reserva → controle elegível vermelho, rc 1 e chamadas 1 1.
- 2026-12-26 20:24 · `R4` · R4 sabotage: ignorar o rc da enumeração → replay sem leitura aprovou com rc 0 e chamadas 0 0.
- 2026-12-26 20:24 · `R4` · R4 sabotage: retirar o filtro run.* → sonda acusou a remoção de arquivo alheio à captura.
- 2026-12-26 20:24 · `R4` · R4 sabotage: repor o laço com expansão de glob → replay sem leitura aprovou com rc 0 e chamadas 0 0.
- 2026-12-26 20:24 · `R4` · `1100cfc7`. Controle íntegro restaurado com prazo de 150 s e limite de dados de 2 GiB. Os dois replays deram rc 1 e chamadas 1 1 na sonda. Suíte rc 0 em 496 s, 23 passos e nove aprovações na árvore `2c0dcd9a22fae313292efbcc4df2277fc4a346ca`. Saídas em /tmp/sdd-l9c-r4.aORyFV.
- 2026-12-26 20:38 · `F3` · Após R4, suíte do runner verde e nove Checks em `0 1`. A perda simultânea de leitura e escrita impediu a reserva e a invalidação. A suíte serial deu rc 1, o replay paralelo deu rc 0 sem chamadas e a frio deu rc 1 com uma chamada do sensor em falha. F3 segue para o EXEC. Reprodução em `30-handoff-qa.md`, seção F3.
- 2026-12-26 20:48 · `F3` · Decisão do dono: caso do reúso que só existe provocado à mão é limite registrado, sem incremento. A linha F3 saiu da tabela e a reprodução ficou em 30-handoff-qa.md. A corrida parou às 20:48, antes de editar arquivos. O worker editou o handoff da QA para gravar a decisão.
2026-12-26 21:12 · `R5` · REVIEW r4, achado 1. A fixture de R4 deu rc 0 em UID 1001 e rc 1 em UID 0, em que o modo 300 deixou leitura e o stub saiu antes dos replays. R5 exige recusa de listagem com reserva e paridade dos replays sem depender do privilégio de leitura. Provas em /tmp/sdd-l9c-review-r4.X2bHl5.
- 2026-12-26 21:22 · `F2` · Jidoka na base limpa `6d866f2f`. `nice -n 10 bash tests/run-all.sh` deu rc 1 em 500 s. A sonda de F2 registrou suíte anterior rc 0 e posterior rc 1, mas a barreira `release-newer` expirou antes dos replays. A execução não chegou a medir o veredito do reúso. F2 fica `blocked` com o SHA original, abaixo de R4 para preservar a ordem exigida pelo sensor do checkpoint. R5 segue `pending`. Saída em `/tmp/sdd-l9c-r5.BtzOLs/baseline.log` (linhas 2302 e 2423).
- 2026-12-26 22:24 · `F2` · Impedimento resolvido pelo worker, com o sim do dono. A barreira de 10 s expirou com a máquina carregada (load 9,5 a 10); o reúso não falhou. Em `b1409917` ela passa a 60 s, com 150 s por suíte. F2 volta a `done` com o SHA original.
- 2026-12-26 22:24 · `R5` · Fechado pelo worker em `b1409917`. A recusa vem de um `find` no PATH da fixture, com a pasta legível. As sondas do reúso deram rc 0 no UID 1001 e no UID 0 (namespace de usuário), três cópias ao mesmo tempo. Com o `|| SENSOR_OUT=''` trocado por `|| true`, a sonda fica vermelha. A suíte inteira roda no preflight do relançamento.
- 2026-12-26 22:49 · `QA` · Fechamento no SHA `b5549094a382c6d94decedc02c0fce8a464f4cef` após R5. Suíte do runner verde, dez Checks em `0 1` e cinco jornadas CLI revalidadas. R5 deu os mesmos vereditos em UID 1001 e UID 0. Evidência em 30-handoff-qa.md.
- 2026-12-26 23:23 · `DOCS` · Suíte rc 0 em 460 s no SHA `f20c473f5f7237a4c72483eb543864aff55a15f3`, com 23 passos e aprovação das dez sondas. Manuais, ADR, kaizen e proposta da regra protegida em `45-docs.md`.
- 2026-12-26 23:36 · `QA` · Fechamento em `2330d369599f88c36d57b530594bfac5323f5aac`. Suíte do runner verde, dez Checks em `0 1` e cinco jornadas CLI revalidadas. F1 e F2 passaram, e R5 confirmou os mesmos vereditos em UID 1001 e UID 0. F3 segue como limite aceito. Evidência em 30-handoff-qa.md.
