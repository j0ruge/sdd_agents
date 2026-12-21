# Notas de execução — Execução, coordenação e retomada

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

- 2026-12-20 10:22 · `I1` · #472 em `68b5b41a`. O Check de TICKET passou de `1 0 1 1 1 0 0 0` na base a `1 1 1 1 1 1 1 1`. O sensor de autonomia confirmou zero sessões, rc 3 e uma escalada por relance preexistente em TICKET, QA, REVIEW e PR, além dos controles de recuperação, projeção e bloqueio declarado pela sessão. `bash tests/run-all.sh` retornou 0 em 23 etapas no clone descartável com diff idêntico ao commit, incluindo 1040 âncoras de mutação. A referência foi concluída em duas partes após o limite externo inicial de 10 minutos. O harness recusou a remoção da cópia ignorada `.sdd-tmpguard-i1.OAa4Wn` após a suíte.
- 2026-12-20 11:11 · `I2` · #479 e #485 em `5f4359b5`. O Check passou de `0 0 0` a `1 1 1`. Em `tests/check-hat.sh`, a receita antiga deixou o PID do launcher igual ao do processo efetivo e retornou rc 1. A receita com `-f` produziu PIDs distintos, com os redirecionamentos conferidos, e o fixture recuperou a edição rastreada e o arquivo novo pelo stash identificado. O sensor retornou rc 0. As 76 âncoras do TODO passaram. A suíte de referência sob `/tmp` falhou nos controles de autonomia e do worker que exigem uma raiz fora de `/tmp`. Os dois sensores retornaram rc 0 na cópia isolada do workspace. Nessa mesma configuração, `bash tests/run-all.sh` retornou 0 em 23 etapas no candidato com diff idêntico ao commit, incluindo 1040 âncoras de mutação. As cópias ignoradas ficaram no workspace após a recusa da remoção recursiva da cópia de controle pelo harness.
- 2026-12-20 12:03 · `I3` · #480 e #484 em `f697d3f7`. O Check passou de `0 0 0 0` a `1 1 1 1`. Os sensores falharam na base pela ausência da opção na ajuda dos dois comandos, do aviso no journal e da explicação no schema. No candidato, o aviso veio logo após `LEFTOVER` para o stream órfão. O subtotal medido foi US$ 12,40 antes e depois, com os campos de custo desconhecido em `?`. A rodada com árvore suja e streams fechados ou já tratados não acrescentou aviso. O guia do pipeline documenta `LEFTOVER-COST`. As 76 âncoras do TODO passaram. `bash tests/run-all.sh` retornou 0 em 23 etapas na base e no candidato, cuja árvore é idêntica à do commit técnico. A suíte validou 1040 âncoras de mutação. O harness recusou a remoção recursiva da cópia de teste ignorada `.sdd-tmpguard-i3.qhxlsI`.

- 2026-12-20 13:48 · `I4` · #483 em `c0575ee4`. O Check passou de `0 0 0` na base a `1 1 1`. O sensor de autonomia mediu o aviso antes do retorno a PLAN na primeira tentativa e no retry, além das saídas imediatas. A sessão anterior encerrou pelo limite de tempo. O relay conferiu o diff preservado e repetiu a suíte nativa do Codex fora da sessão do modelo, com rc 0 na mesma árvore do commit. As 76 âncoras do TODO passaram.
- 2026-12-20 15:01 · `I5` · #487 em `b356335d`. O Check passou de `0 0` a `1 1`. O bloco 3c falhou na base pelo aviso genérico no checkout da base e pela falta de orientação no checkout lateral. No candidato, a base configurada ficou silenciosa e o aviso lateral nomeou as duas branches e o risco antes de `[y/N]`. Os controles confirmaram a recusa sem escrita, a aprovação no checkout corrente, o caminho com branch declarada, o handoff TICKET existente, JIRA desligado e a exigência de branch real no Codex. `bash tests/run-all.sh` retornou 0 em 23 etapas na base `45340ab4` e na cópia isolada com diff idêntico ao commit técnico, com 1040 âncoras de mutação válidas. As 76 âncoras do TODO passaram. O harness recusou a remoção da cópia ignorada `.sdd-tmpguard-i5.d3imT3`.

- 2026-12-20 21:40 · `I6` · #503 em `3ae3bafe`. O Check passou de `0 0` na base a `1 1`. O sensor de preflight confere o aviso por caminho de comportamento e a informação de atraso em outros arquivos. A sessão anterior encerrou pelo limite de tempo. O relay conferiu o diff preservado e repetiu a suíte nativa do Codex fora da sessão do modelo, com rc 0 na mesma árvore do commit. As 76 âncoras do TODO passaram.
- 2026-12-21 00:15 · `I7` · #508 em `537f1d57`. O Check passou de `0 1 1` a `1 1 1`. O sensor falhou na base pela falta da orientação e passou com o caminho consultado, o comando para repetir no checkout da execução, cabeçalho, boot bill e rc 0. A pasta vazia e o checkout ligado com streams passaram como controles. `bash tests/run-all.sh` retornou 0 em 23 etapas na base `1adb7f6c` e em 23 etapas no candidato de diff idêntico ao commit, com 1040 âncoras de mutação. A referência começou antes das edições e terminou enquanto a suíte do candidato rodava em outra cópia isolada. As 76 âncoras do TODO passaram. As cópias ignoradas `.sdd-tmpguard-i7.aY5Vhg` e `.sdd-tmpguard-i7-candidate.ktnelz` ficaram no workspace após o harness recusar a remoção recursiva da referência.
- 2026-12-21 01:06 · `EXEC` · O gate foi reaberto pela nona linha do item #485 no TODO em `6d65247c`. A referência retornou rc 1 somente nessa etapa. Com a orientação condensada em `a878c812`, `bash tests/run-all.sh` retornou 0 em 23 etapas na árvore idêntica à do commit, com 1040 âncoras de mutação válidas. Os sete Checks passaram. O harness recusou remover as duas cópias descartáveis ignoradas usadas no reteste.
- 2026-12-21 02:03 · `F1` · Reprodução na seção F1 de `30-handoff-qa.md`. Com TL;DR de 21 linhas, um handoff de QA já bloqueado admitiu 2, 1 e 2 sessões em `run`, `retry` e `run --phase QA`. Com 20 linhas, os três relances pararam com zero sessões. Incremento em `pending` para EXEC.
- 2026-12-21 03:04 · `F1` · Correção em `7a2bd771`. No teste de regressão, o controle de 20 linhas passou e as seis asserções dos três relances com 21 linhas falharam antes da correção. A sonda de QA passou de `0 0 0 1 1 1` a `1 1 1 1 1 1`. Os oito Checks passaram, com `0 1 1 1 1 1 1` em F1. `bash tests/run-all.sh` retornou 0 em 23 etapas na referência e na árvore idêntica à do commit técnico, com 1040 âncoras de mutação válidas. O harness recusou a remoção recursiva da cópia descartável do teste vermelho.
- 2026-12-21 04:06 · `QA` · F1 retestada em `0f871db3b9df30f7e80f4602cfa5d4fbad1ae6b3`. Os seis relances com TL;DR de 20 ou 21 linhas retornaram 3, abriram zero sessões e registraram um `handoff-blocked` de QA cada. Os oito Checks passaram, com `0 1 1 1 1 1 1` em F1, e a suíte retornou 0 em 23 etapas. A evidência e a reprodução estão em `30-handoff-qa.md`.
- 2026-12-21 05:10 · `R1` · REVIEW r1, achados 1 e 2. TICKET forçada abriu uma sessão sobre handoff bloqueado com Jira desligado. A revisão confirmou seis lacunas nas provas vinculadas e registrou a rodada com nota B.
- 2026-12-21 05:42 · `R1` · R1 sabotage: repor a saída antecipada de `gate_TICKET` com Jira desligado → a TICKET forçada abriu uma sessão e falhou na prova de admissão bloqueada.
- 2026-12-21 05:42 · `R1` · R1 sabotage: retirar toda a saída antecipada de `gate_TICKET` → a prova da derivação normal parou em TICKET com Jira desligado.
- 2026-12-21 05:42 · `R1` · R1 sabotage: alterar a missão do fixture após `n` → reprovaram as asserções de preservação da base e da lateral.
- 2026-12-21 05:42 · `R1` · R1 sabotage: alterar a missão do fixture após `y` → reprovaram as asserções de preservação do conteúdo aprovado na lateral e na base.
- 2026-12-21 05:42 · `R1` · R1 sabotage: introduzir um commit entre a origem e a aprovação → reprovaram as asserções de aprovação da lateral e da base.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `run 20260101-fixture --phase TICKET: preexisting TICKET block returns 3 without a session or intervention` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `run 20260101-fixture --phase TICKET: one escalation names the TICKET handoff in the ledger and on the terminal` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `a forced TICKET with Jira disabled stops before admission when its handoff is blocked` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `a forced TICKET with Jira disabled still opens a session without a handoff` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `derived execution skips a blocked TICKET when Jira is disabled` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `run after the ticket block is cleared reaches the ordinary no-progress stop` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `retry after the ticket block is cleared admits one session` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `a QA session that declares blocked stops even under --max-phases 1` → o bit I1 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `help: the published recipe forks from a shell without job control and redirects all streams` → o bit I2 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `doc: an identified stash restores the tracked edit and the untracked file` → o bit I2 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `the journal writes LEFTOVER before the session opened over a dead session's leftovers` → o bit I3 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `an orphan stream adds a cost warning immediately after its LEFTOVER row` → o bit I3 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `an orphan cost warning preserves the recorded subtotal and unknown cost fields` → o bit I3 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `a dirty tree with closed or retired streams adds no cost warning` → o bit I3 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `approval on the configured base is quiet when TICKET will cut the branch` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `declining approval on the configured base preserves the plan and git state` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `approval off the base warns before the prompt where TICKET cuts and why the plan is at risk` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `declining approval leaves the tip, branch and pending artifacts alone` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `approval with a placeholder branch and yes commits the whole directory on the current branch` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `approval on the current branch commits the original plan and checkpoint` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `approval on the configured base commits the plan there without a warning` → o bit I5 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `lag from findings and their baseline is reported once on stdout` → o bit I6 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `mixed lag warns once on stderr and counts two behavior paths in one commit once` → o bit I6 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: missing logs preserve the header, boot bill and successful exit` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: missing logs name the path and where to rerun the command` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: an existing empty directory keeps the boot bill without missing-directory advice` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: the worktree with logs receives no missing-directory advice` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: EXEC counts its one session and its turns` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · R1 sabotage: omitir o resultado verde de `census: denials are summed off the result` → o bit I7 caiu para 0, com os demais em 1.
- 2026-12-21 05:42 · `R1` · Correção técnica em `8777bbc7`. No vermelho, TICKET forçada com Jira desligado abriu uma sessão e mudou HEAD. No candidato, retornou 3 com zero chamadas e sessões, HEAD preservado e uma escalada TICKET. Os controles de admissão, as seis mitigações e os oito Checks anteriores passaram. A célula de R1 usa sed para extrair a sonda e reaproveita a saída de autonomia. O Check retornou `0 1 1 1 1 1 1 1`. A suíte de referência e a do candidato retornaram 0 em 23 etapas. As 78 âncoras do TODO e 1040 âncoras de mutação passaram. O controle de autonomia do candidato usou o checkout da missão como raiz gravável fora de /tmp.
- 2026-12-21 06:40 · `QA` · Fechamento após R1 em `93296afee2eabf190ab58ffd0653704a39b7235a`. Os nove Checks e as 23 etapas da suíte passaram. F1 repetiu seis relances com zero sessões. Em R1, a TICKET forçada com Jira desligado retornou 3, preservou HEAD e registrou uma escalada com zero sessões. Evidência em `30-handoff-qa.md`.
2026-12-21 07:42 · `R2` · REVIEW r2, achado 1. Nove Checks e 23 etapas passaram. Em replay isolado R1 continuou verde com rc 23 em cada um dos quatro sensores complementares após as asserções. A sonda de R2 retornou `1 0 0 0 0` e espera `1 1 1 1 1`. TICKET forçada com Jira desligado retornou 3 com zero sessões e HEAD preservado.
- 2026-12-21 08:48 · `R2` · R2 sabotage: aceitar o stdout de `run_sensor` sem conferir o código de saída → o Check R2 voltou a `1 0 0 0 0`. O candidato e a cópia restaurada retornaram `1 1 1 1 1` com o mesmo grupo de processos, prazo de 20 s e limite de memória virtual de 512 MiB.
- 2026-12-21 09:12 · `R2` · Correção em `2642242b`. O Check R2 retornou `1 0 0 0 0` antes da mudança e `1 1 1 1 1` depois. R1 retornou 1 para cada falha complementar com rc 23 e preservou o controle e o vetor nominal. Os dez Checks passaram. A suíte de referência e a do candidato retornaram 0 em 23 etapas, com 1040 âncoras de mutação válidas.
- 2026-12-21 10:34 ·  · Documentação sincronizada em  e . Kaizen e resoluções de REVIEW em . A suíte passou em 23 etapas e os dez Checks passaram em . O sensor de documentação passou após a revisão final do guia. Matriz de verificação em .
- 2026-12-21 10:34 · `DOCS` · Retificação da nota anterior, que saiu sem os identificadores. Guias sincronizados em `01db5292` e `4c74ba05`. Kaizen e resoluções de REVIEW em `519acc1a`, SHA em que passaram 23 etapas da suíte e dez Checks. O sensor de documentação passou em `4c74ba05`. A matriz está em `45-docs.md`, validada pelo gate DOCS em `95dfc1be`.
- 2026-12-21 11:33 · `QA` · Fechamento após R2 no SHA `5466ce763f9b73261908774a1f0563f15eb2c1a6`. Os dez Checks e as 23 etapas da suíte passaram. F1 repetiu seis relances com zero sessões, R1 confirmou a parada de TICKET antes da admissão e R2 rejeitou quatro falhas com rc 23, preservando o controle verde. Evidência em 30-handoff-qa.md.

- 2026-12-21 14:09 · `R3` · Correção em `76aeedcb`. As duas asserções do aviso pós-PR falharam antes da mudança e passaram após exigir `sdd checkout-owner` e `CHECKOUT-FREE`. A nota de `no-work` descreve sua condição de parada antes da sessão. O sensor de autonomia retornou 0.

- 2026-12-21 15:36 · R4 · Correção em 60ed2e80. Os controles passaram de 1 0 0 0 1 0 a 1 1 1 1 1 1. A regra ausente e os dois marcadores trocados agora são recusados. O recibo atribui os testes ao SHA executado.

- 2026-12-21 16:35 · R4 · Complemento em 78d5456b. O controle que remove só o comando pós-PR mudou de 1 1 1 1 1 1 0 para 1 1 1 1 1 1 1. O Check agora confere sdd checkout-owner e CHECKOUT-FREE na seção dedicada ao gate de PR.

- 2026-12-21 17:07 · Suíte de publicação de 23 etapas e onze Checks aprovados no SHA `b6551ce9c43663bbfb6ad9827e5750a4bb4b46a5`. Os recibos independentes r3-full-suite.rc e r3-all-checks.rc retornaram 0.

- 2026-12-21 17:07 · R4 · Complemento em 920403ab. Retirar o comando na receita destacada ou trocar todas as referências do SHA no recibo derrubou os dois controles correspondentes. O vetor passou de 1 1 1 1 1 1 1 0 0 a 1 1 1 1 1 1 1 1 1.

- 2026-12-21 18:14 · R5 · Correção em 0bab38e9. Os controles contra executável e subcomando inválidos passaram de 0 0 a 1 1. Os nove controles de R4 continuaram verdes.
