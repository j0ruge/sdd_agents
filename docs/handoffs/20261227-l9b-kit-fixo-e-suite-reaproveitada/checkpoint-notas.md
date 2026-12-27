# Notas de execução — Kit fixo por corrida e suíte reaproveitada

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

- 2026-12-27 02:32 · `I1` · Base `5edb7e3b`: `tests/run-all.sh` rc 0 em 456 s. Na mesma base, a sonda nova isolada devolveu rc 1 em 10 s. A jornada EXEC → QA → REVIEW devolveu rc 0 em 1 s, com três gates verdes, três execuções reais nos SHAs `2a47987e`, `48c5f846` e `c0433d3c` e zero reaproveitamentos. Com E2E de texto idêntico, a base devolveu rc 0 sem chamada própria de E2E.
- 2026-12-27 02:32 · `I1` · No conteúdo de `cab0ca90`, a mesma jornada devolveu rc 0 em 2 s e os três gates verdes. Houve uma execução real em `bef0b0919fb8c3a5362784fe3274cd1b26180b8e`, no log de `gate-exec-test`. QA e REVIEW citaram esse log e SHA ao atender `a8953335` e `8b4f82da`. A sessão simulada de REVIEW fez uma medição própria em `a8953335`. Cada nova chamada, real e `--dry-run`, mediu uma suíte em `8b4f82da`.
- 2026-12-27 02:32 · `I1` · Outro clone devolveu rc 0 em 1 s com três execuções e zero reaproveitamentos. O E2E idêntico fez uma chamada em `91a6a8c2`, registrou a falha em `gate-qa-e2e` e acionou `app-down` com rc 3 em 1 s, com a conexão recusada simulada. Os controles de escopo, renomeação, divergência, Git, árvore suja, configuração e log exigiram nova execução. Na sequência verde → vermelho → commit documental, o vermelho devolveu rc 1 e a medição seguinte chamou a suíte novamente.
- 2026-12-27 02:32 · `I1` · `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 462 s sobre o conteúdo de `cab0ca90`, com uma aprovação da sonda de reúso e 1.080 âncoras de mutação válidas. O publisher simulado mediu `69fad826`, aceitou o registro da missão e recusou conteúdo externo posterior. A fixture do worker fez a suíte final em `744ddf83`, HEAD publicado simulado distinto de `6ab8b976`, HEAD da REVIEW. O risco aceito é adiar a checagem de forma do checkpoint até a próxima suíte integral. A proposta para DOCS está em `anatomy-proposal.md`.
- 2026-12-27 03:15 · `I2` · No conteúdo de `5edb7e3b`, a sonda vermelha devolveu rc 1. A corrida observou uma sessão e `KIT-TOUCHED` com rc 3 em 1 s no SHA `1cb2164e7d5bd99ebf7e11190b0cf937abfd7b67`. Base `cc108b6f` verde com `nice -n 10 bash tests/run-all.sh`, rc 0 em 461 s. Sobre o mesmo conteúdo, a sonda vermelha devolveu rc 1 em 1 s de jornada, com uma sessão e parada `KIT-TOUCHED` no SHA `5e57cfca890830b12d31e7eea2a4408aee89594b`, inalterado após a edição de `TODO.md`.
- 2026-12-27 03:15 · `I2` · O protótipo descartável com `git worktree add --detach` e `exec` devolveu rc 0 em 7 s, com duas sessões em `1bb119237260076e81c881c05e4dbf89bf87ddec`, dois projetos admitidos sobre a mesma cópia fria e rc 75 na disputa pelo mesmo checkout. A seleção pela estrutura física também recusou a cópia suja quando a chamada direta mudou `HOME`. A sonda de processo em `fa94487ecf7637e1c7bae6d39f8058cc3b7661f8` preservou a entrada padrão e o limite de 128 descritores e devolveu rc 143 após TERM, sem provedor remanescente.
- 2026-12-27 03:15 · `I2` · Em `66d9ef91`, a jornada medida passou de uma sessão e uma parada pela origem para duas sessões e zero paradas pela origem, em 1 s, usando `94d17c3084c0dca1e3b890c8a3211241ba8e6149`. O SHA `3024e39f6fc57b33d9466b72c4cb7852a9bcd459` serviu a `run` e `retry` concorrentes. O CLOSE sem Jira devolveu rc 0 sem sessão e o simulado devolveu rc 0 com uma sessão em `f10c6a3a53c5319fc849756cc6e6e79e687ca1f0`. Cópia inválida, divergência e link quebrado resultaram em zero novas sessões. Uma edição da própria cópia acionou `KIT-TOUCHED`. O controle de HEAD incorreto esperou `af0cf16b031a6b4545a3a78c47aba6b619ea1e75`, encontrou `1bb119237260076e81c881c05e4dbf89bf87ddec` e recusou a sessão com rc 1.
- 2026-12-27 03:15 · `I2` · `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 470 s sobre o conteúdo de `66d9ef91`. As sondas de I1 e I2 e as 1.080 âncoras de mutação passaram. A rodada integrada anterior revelou fixtures que referenciavam a instalação real e uma âncora de mutação quebrada. A versão final mediu as fixtures com o runner em teste e restaurou a âncora. A fixture de âncoras do planner passou no reteste isolado em 7 s após receber uma instalação descartável.
- 2026-12-27 03:37 · `F1` · Reprodução em `30-handoff-qa.md`, entrada F1. O `sdd run` abriu uma sessão EXEC com a cópia manual suja, rc 0 e `kit_dirty=true`. A correção e o reteste ficam no incremento `pending`.
- 2026-12-27 04:03 · `F1` · Em `25ff9995`, o sensor com a nova asserção devolveu rc 1. A cópia manual suja em `f5b1d2958736ed0638ae4f32662405fde0997df2` devolveu rc 0, com uma chamada ao provedor e uma sessão no ledger em 1 s. Sobre o conteúdo de `61538a05`, `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 466 s e validou as 1.080 âncoras de mutação. A cópia `468e911b26a43dd099b73890b2284edee3db3407` limpa abriu uma sessão com rc 0 em 1 s pela mesma instalação. Suja, devolveu rc 1 em menos de 1 s, com zero chamadas e zero sessões. O reteste independente fica com QA.
- 2026-12-27 04:14 · `F1` · QA em `ed09c43bd14d99cb934faa06d198e42b9bf9bc58`: o leitor do checkpoint devolveu rc 0 e confirmou `0 1 1` a partir da suíte verde do gate de EXEC. Na reprodução de F1 em `30-handoff-qa.md`, a cópia limpa abriu uma sessão com rc 0 e a suja devolveu rc 1 com o caminho no diagnóstico, zero chamadas ao provedor e zero sessões no ledger. O par levou 1 s e a edição local permaneceu.
- 2026-12-27 04:29 · `R1` · Achado 1 de `40-review-r1.md`. No mesmo SHA, a origem em branch teve duas sessões e zero paradas KIT-TOUCHED. A origem destacada teve uma sessão com kit_dirty=true e uma parada KIT-TOUCHED. O Check exige cópia gerenciada limpa e nova caminhada com edição da origem.
- 2026-12-27 04:29 · `R2` · Achados 2 e 3 de `40-review-r1.md`. Checks I1 e I2 verdes sem as provas vinculadas do HEAD de review-ci e da autorização delegada na reentrada. A suíte mediu esses controles separadamente. O Check exige uma asserção por risco.
- 2026-12-27 04:56 · `R1` · A base `7fdfb36d` passou em `nice -n 10 bash tests/run-all.sh`, rc 0 em 467 s. A sonda vermelha isolada devolveu rc 1. A corrida na origem `afe6b24a5413b2d81879362515d13ca0d363813c` abriu uma sessão em 1 s, devolveu rc 3 e registrou um `KIT-TOUCHED` com SHA inalterado.
- 2026-12-27 04:56 · `R1` · R1 sabotage: volta ao escopo antigo do ramo destacado → a corrida abriu uma sessão e registrou `KIT-TOUCHED`.
- 2026-12-27 04:56 · `R1` · R1 sabotage: marcador da cópia manual trocado por zero → a sonda de agente ligado divergente ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: retorno do worktree manual removido → a sonda que exige os templates do worktree manual ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: retorno antigo reposto fora do ramo de worktree vinculado → uma sessão e `KIT-TOUCHED` na origem destacada.
- 2026-12-27 04:56 · `R1` · R1 sabotage: atribuição antiga reposta sozinha antes de preparar a cópia → a sonda permaneceu verde. A atribuição é local a um processo que termina em `exec` ou erro, e o novo runner inicializa e valida seu próprio marcador.
- 2026-12-27 04:56 · `R1` · R1 sabotage: removido o isolamento da admissão na fixture exclusiva da guarda → a asserção de edição da cópia em uso ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitida a reposição do runner integral na fixture de seleção → a origem destacada voltou a receber a sessão e acionou `KIT-TOUCHED`.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitido o runner integral do commit da fixture → a sonda de agente divergente ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitido o destaque da origem → a leitura da ref do Git recusou a fixture.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitida a edição anterior ao run → a testemunha da edição inicial ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitida a edição feita pelo provedor → a testemunha da edição durante a sessão ficou vermelha.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitida a aprovação da cópia gerenciada → o Check ficou com zero ocorrências dessa aprovação.
- 2026-12-27 04:56 · `R1` · R1 sabotage: omitida a aprovação da jornada → o Check ficou com zero ocorrências dessa aprovação.
- 2026-12-27 04:56 · `R1` · R1 sabotage: retirado o `HOME` da fixture de I1 com o `HOME` externo indisponível → rc 1 e zero sessões. O controle com cache próprio voltou a rc 0, três suítes e zero reaproveitamentos.
- 2026-12-27 04:56 · `R1` · R1 sabotage: executado diretamente o runner do snapshot na fixture de ledger do worker → a segunda verificação devolveu `1 silent 0` em vez de `3 silent 0`. A instalação simples formada com os arquivos do snapshot passou nas quatro verificações.
- 2026-12-27 04:56 · `R1` · A rodada integrada intermediária devolveu rc 1 em 463 s. A seleção da cópia revelou duas fixtures que ainda iniciavam o runner a partir de uma origem principal destacada. A jornada de projeto de I1 ganhou um cache temporário. A sonda de ledger do worker usa os arquivos do snapshot como instalação simples para alcançar o escritor. Os controles isolados usaram grupo próprio, `timeout -k 5 60` e limite de memória virtual de 786432 KiB.
- 2026-12-27 04:56 · `R1` · Uma sonda auxiliar herdou `GIT_DIR` e `GIT_WORK_TREE` e criou `0dfa40d3` na branch da missão. A branch voltou a `7fdfb36d` com as alterações do incremento preservadas. A sonda foi repetida com `tests/isolate-git.sh` antes de criar o repositório descartável.
- 2026-12-27 04:56 · `R1` · `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 467 s sobre o conteúdo de `05a8119d`, com 1.080 âncoras de mutação válidas. Na origem destacada `2d1b04ed345dd931380fe588ca277932586167dd`, a jornada abriu duas sessões na cópia gerenciada limpa em 1s, com zero paradas `KIT-TOUCHED` e rc 3 pela falta de progresso intencional da fixture. As duas aprovações de R1 apareceram uma vez cada, resultado `0 1 1`. R2 segue `pending`.
- 2026-12-27 05:25 · `R2` · Vermelho de R2 no HEAD `b53b5c40`: a suíte de base passou em 467 s, com I1 e I2 verdes e Check R2 `0 0 0`.
- 2026-12-27 05:25 · `R2` · Controle de sabotagem verde sob as mesmas condições dos mutantes. Cada sonda rodou em grupo próprio, com `timeout -k 5 60` e limite de memória virtual de 786432 KiB, usando arquivos descartáveis.
- 2026-12-27 05:25 · `R2` · R2 sabotage: SHA inválido no relatório → o gate de REVIEW recusou a fixture.
- 2026-12-27 05:25 · `R2` · R2 sabotage: SHA publicado igual ao SHA revisado → a prova do `review-ci` ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: PR simulado anunciou um SHA divergente do checkout → o worker recusou iniciar a suíte.
- 2026-12-27 05:25 · `R2` · R2 sabotage: identificação inválida do repositório → o worker recusou a publicação simulada.
- 2026-12-27 05:25 · `R2` · R2 sabotage: produtor simulado com ID zero → o worker recusou a publicação simulada.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a testemunha de `pending` → a sequência do `review-ci` ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a testemunha de `success` → a sequência do `review-ci` ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: contexto incorreto na resposta de publicação → o worker recusou a confirmação do status.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a testemunha da chamada real da suíte → a sequência do `review-ci` ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: testemunha da suíte apontou ao pai do SHA publicado → a comparação da sequência ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a chamada ao worker → a sequência do `review-ci` ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a aprovação de `review-ci` → o Check encontrou zero ocorrências dessa marca.
- 2026-12-27 05:25 · `R2` · R2 sabotage: caminho esperado apontou para a origem → as admissões reduzidas em run e retry ficaram vermelhas.
- 2026-12-27 05:25 · `R2` · R2 sabotage: trocada a leitura esperada de templates → a testemunha do provedor na cópia gerenciada ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: retirado o identificador da coordenação na chamada de verificação → a testemunha de posse ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: fornecido teto 60 também nos controles de teto ausente ou divergente → os controles de recusa ficaram vermelhos.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a renovação durante o gate → a recusa esperada da delegação renovada ficou vermelha.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a autorização no lançamento → a sonda de delegação acusou perda da recusa esperada.
- 2026-12-27 05:25 · `R2` · R2 sabotage: omitida a aprovação da delegação → o Check encontrou zero ocorrências dessa marca.
- 2026-12-27 05:25 · `R2` · R2 sabotage: retirado o rc da fixture de delegação do resultado de I2 → a falha controlada deixou sair a marca de I2 e a comparação diferencial reprovou essa ligação.
- 2026-12-27 05:25 · `R2` · Declarações, delimitadores e diagnósticos são parte da estrutura das fixtures. A cobertura dessas linhas vem do comando inteiro e das testemunhas observáveis.
- 2026-12-27 05:25 · `R2` · Verde em `28fce735`: `nice -n 10 bash tests/run-all.sh` devolveu rc 0 em 465 s, com 1.080 âncoras de mutação válidas. Check R2 `0 1 1`. Na jornada elegível, uma execução dos gates e dois reúsos. O `review-ci` fez uma nova execução em `c61a25de845e1897013ad031a560e8c77ed1d98c` e o stub de delegação confirmou uma sessão coordenada por comando com teto US$ 40.
- 2026-12-27 05:38 · `R2` · QA pós-revisão em `b5d59bc39407819cb544103b175d49c41a310973`: cinco Checks verdes com a suíte do gate de EXEC, reteste focal rc 0 em 52 s e F1 confirmado. Ver `30-handoff-qa.md` para a reprodução e os resultados de publicação e delegação.
- 2026-12-27 06:05 · `DOCS` · Manual, F11 e KAIZEN_LOG sincronizados em `d7dfbadf`. TODO validado com 44 âncoras e proposta de anatomia registrada em `45-docs.md`.
- 2026-12-27 06:19 · `QA` · Reteste em f97cccaf com árvore limpa: suíte do gate de EXEC verde, cinco Checks verdes e reteste focal rc 0 em 51 s. F1 confirmado.
- 2026-12-27 06:19 · `F2` · Reprodução na entrada F2 de 30-handoff-qa.md: a instalação sem Git no projeto fez uma execução e dois reúsos. O controle externo fez três execuções e zero reúsos. Check pendente para EXEC.
- 2026-12-27 06:45 · `F2` · Vermelho com a sonda em `3fcc650d` (rc 1 em 420 s): uma execução e dois reúsos na instalação interna. Verde em `43ee0328` (`nice -n 10 bash tests/run-all.sh`, rc 0 em 468 s): três execuções e zero reúsos nas duas instalações sem Git, uma execução e dois reúsos na missão elegível do kit. Check `0 1 1`.
- 2026-12-27 07:23 · `QA` · Fechamento no HEAD limpo `a3c232792c9fd8ea2e3e4c6b7911a653e36a8449`: suíte do gate de EXEC verde, seis Checks verdes e F2 `0 1 1`. Reteste focal rc 0 em 56 s e reprodução F2 rc 0 em 6 s, com três execuções e zero reúsos nas duas instalações sem Git. O kit elegível fez uma execução e dois reúsos. Ver `30-handoff-qa.md`.
