# Notas de execução — Sensores e provas de aceitação do L7b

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


- 2026-12-17 00:10 · `I1` · O controle com atraso de 1 s registrou `bash` no retorno da fixture (Check `1 0`). Após a espera limitada pelo executável do PID, o Check no host retornou `0 1`. `tests/run-all.sh` retornou rc 0 e repetiu a asserção com sucesso. Os controles de morte antecipada e de timeout retornaram rc 1 com diagnósticos distintos, sem publicar PID nem deixar o filho ativo.

- 2026-12-17 02:04 · `I2` · Os controles de push e clone produziram `1 0 0` antes da correção e `0 1 1` depois. Cada controle identificou a operação, preservou o diagnóstico Git e confirmou que a fixture parou antes de `close`. Fast-forward, divergência, árvore suja e falha de fetch permaneceram verdes. A primeira suíte após a alteração foi interrompida no limite de uma hora do Codex. O operador verificou o mesmo patch e executou `tests/run-all.sh` sob a trava do checkout, com rc 0.

- 2026-12-17 02:39 · `I3` · Os controles das duas guardas deram vermelho no movimento de fora para dentro. A mudança para `--no-renames` deixou verdes os dois sentidos e o controle com os dois caminhos permitidos. O Check retornou `0 1 0 1`. O sandbox Codex confirmou o controle íntegro e pegou `RUN_hat_rename_detection`, `REVIEW_head_rename_detection` e `REVIEW_head_range_quoted`. O catálogo conferiu 1031 âncoras e `tests/run-all.sh` retornou 0.

- 2026-12-17 02:41 · `I4` · O teste sincronizado reproduziu dois ids 0001 no código inicial. Com a trava, os worktrees receberam 0001 e 0002. Depois de erro na declaração da spec e de falha do mktemp, a segunda chamada recuperou 0001. A aquisição recusada deixou o diretório de ADR sem criação. Check I4 `0 1 1`. O sandbox Codex capturou `ADR_alloc_unlocked` e `ADR_no_rollback_on_declare_fail` com controles íntegros verdes. As 1032 âncoras passaram.

- 2026-12-17 02:42 · `I5` · A contagem anterior comparava 20 marcas da revisão com duas da base e devolvia 18. Os 17 pares previstos foram confirmados no commit original, na revisão e no merge. O Check I5 retornou `0 17`. A prova recusou hash trocado, título ausente antes do merge, duplicidade e substituição com a mesma contagem global. Depois da baixa, o par no merge ancestral segue aceito.

- 2026-12-17 02:43 · `I6` · O selftest recusou baixa antes da integração, título aberto sem marca, hash divergente e merges com marca ausente ou trocada. A baixa após o merge que contém o par passou. O Check I6 retornou `0 5` para os cinco títulos da missão. O TODO mediu 72 itens com âncoras e catraca válidas.
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — EXEC — 2026-12-17 02:43 · written by the runner

- 2026-12-17 03:15 · `I4` · A revisão independente apontou que o sinal da segunda chamada chegava antes de ela tentar a trava. A fixture passou a exigir que uma tentativa sem espera confirme a contenção antes de liberar o primeiro alocador. O controle íntegro passou; o sandbox pegou `ADR_alloc_worktree_lock`, `ADR_alloc_unlocked` e `ADR_no_rollback_on_declare_fail`. O catálogo confirmou 1033 âncoras. A primeira tentativa de iniciar o QA foi interrompida durante o gate anterior à abertura de uma sessão, e o novo pré-voo usa esta revisão do teste.

- 2026-12-17 03:20 · `I4` · A segunda verificação mostrou que o controle precisava usar o modo de trava solicitado pelo próprio alocador. A tentativa sem espera agora encaminha seus argumentos originais. O controle íntegro ficou verde. Uma trava compartilhada, uma trava isolada por worktree, a falta de trava e a remoção do rollback foram detectadas no sandbox. O catálogo verificou 1034 âncoras.
- 2026-12-17 04:33 · `F1` · Reprodução em `30-handoff-qa.md` (seção F1). O autocontrole herdou o repositório Git do chamador, retornou 1 e alterou a configuração do repositório descartável.

- 2026-12-17 04:36 · `F1` · O QA nativo reproduziu a herança de GIT_DIR e GIT_WORK_TREE e confirmou a alteração da configuração em um repositório isca. O vermelho ocorreu antes da correção. A fixture agora usa o isolador do kit antes de qualquer operação Git. O controle executado no sandbox com o ambiente herdado conferiu HEAD, refs, configuração e árvore do repositório isca. O autoteste e os cinco pares passaram; Check F1 `0 1`.

- 2026-12-17 08:40 · `F1` · O autoteste passou a carregar os helpers do checkout que contém o script. A prova com outro diretório de trabalho usou a cópia correta. O controle no sandbox conferiu HEAD, referências, configuração, índice e árvore do Git isca após a execução.
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — QA — 2026-12-17 09:04 · written by the runner
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — REVIEW — 2026-12-17 09:05 · written by the runner
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — DOCS — 2026-12-17 09:05 · written by the runner

- 2026-12-17 09:28 · `R1` · A guarda reproduziu a ausência da origem no renome da fixture preparado no índice. Os dois snapshots passaram a listar origem e destino, com controle para mudança anterior à sessão. A interrupção logo após publicar o vínculo da spec deixou um ADR ausente no controle vermelho. Após a correção, o arquivo vinculado ficou presente e a segunda reserva recebeu 0002. O I6 reprovou em um clone com upstream de outro nome e passou com a leitura do upstream configurado. Check `0 1 1 0 1 0`. As âncoras descreveram 1037 mutantes, e as mutações focais dos snapshots, da trava e do rollback foram detectadas no sandbox Codex.
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — QA — 2026-12-17 09:52 · written by the runner
- intervention: sdd note-manual (the phase was recorded from the CLI as done by hand) — REVIEW — 2026-12-17 09:52 · written by the runner
