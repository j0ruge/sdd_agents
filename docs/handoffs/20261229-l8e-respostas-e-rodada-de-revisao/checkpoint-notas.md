# Notas de execução — Respostas e rodada de revisão do worker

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

- 2026-12-29 18:05 · `I1` · Baseline em `a23180c8` com `nice -n 10 tests/run-all.sh` verde (rc 0). O vermelho focal (rc 1) reproduziu a recusa da disposição explícita, o diagnóstico de edição para resposta divergente e a falta da resposta no caso #674. Em cópia da baseline, a disposição antiga com justificativa de adiamento publicou `Fixed in` e o caso #674 registrou zero escritas.
- 2026-12-29 18:05 · `I1` · `tests/check-worker.sh` obteve `0 1` no Check I1, com 196 probes em 674 s. No caso #674 houve uma única resposta com o fingerprint original, a conversa permaneceu fechada e a repetição não escreveu.
- 2026-12-29 18:05 · `I1` · `nice -n 10 bash tests/check-mutation.sh --only WORKER_reply_forces_fixed check-worker.sh` (648 s) e `--only WORKER_reply_uses_edited_fingerprint check-worker.sh` (642 s) devolveram rc 0. Os controles ficaram verdes e o grupo do I1 capturou os dois mutantes (rc 1). Teto de 1500 s por grupo e de 2 GiB de memória virtual por processo.
- 2026-12-29 18:05 · `I1` · `nice -n 10 tests/run-all.sh` verde (rc 0 em 461 s), com 1082 âncoras de mutação válidas. `bash -n` e ShellCheck passaram nos três scripts alterados. As 20 âncoras do TODO ficaram no alvo.
- 2026-12-29 18:05 · `I1` · A receita de fechamento aceitou os três recibos (rc 0, `resolved` por título), inclusive a remoção simulada com recibo. Os controles descartáveis recusaram remoção sem recibo, marcador vizinho, SHA desconhecido, conserto fora da história e reabertura sem resolução.
- 2026-12-29 18:05 · `I1` · O `pr-ready` diz que o fio mudou quando só a resposta do worker não tem o texto exato · conserto `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` · recibo `c3475ef0294189ade244c8d6a25365be0902743d` · Check `0 1`.
- 2026-12-29 18:05 · `I1` · O `pr-ready` só aceita a conversa fechada que diz "Fixed in", até quando nada foi consertado · conserto `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` · recibo `c3475ef0294189ade244c8d6a25365be0902743d` · Check `0 1`.
- 2026-12-29 18:05 · `I1` · O `review-findings --resolve` responde "Fixed in" a um achado que só foi adiado · conserto `ac12dc8dcf840e6e3756aa2a70bf059aaa4ccccc` · recibo `c3475ef0294189ade244c8d6a25365be0902743d` · Check `0 1`.
- 2026-12-29 18:05 · `I1` · Duração desde o início da baseline até o registro foi de 3143 s. Próxima sessão começa em I2.
- 2026-12-29 18:35 · `I2` · Baseline em `ed25063b` verde (rc 0 em 571 s). O vermelho focal (rc 1) reproduziu o verbo ausente (rc 2). O verde releu o mesmo comentário, preservou os 45 s restantes na retomada e distinguiu recibo com achados de prontidão. A primeira suíte encontrou o nome ausente na cobertura da orientação do ato. Após a correção, `nice -n 10 tests/run-all.sh` passou (rc 0), com 197 probes do worker e 1082 âncoras de mutação. `bash -n`, ShellCheck e as 20 âncoras do TODO passaram. Duração até o registro: 1734 s.
- 2026-12-29 18:35 · `I2` · O worker não tem como esperar o recibo do Codex, e cada sessão reescreve a espera · conserto `88962a8d53c74c3fec61d3531526a25074eed49d` · recibo `0524958ea36a5ff12ed9525e561abbe85ed2ac24` · Check `0 1`. A receita retornou `resolved` antes e depois da remoção simulada e recusou remoção sem recibo, marcador vizinho, SHA desconhecido, conserto fora da história e reabertura sem resolução. Próxima sessão começa em I3.
- 2026-12-29 19:17 · `I3` · Baseline em `0c2ea02e` verde (rc 0 em 492 s). O vermelho focal (rc 1) mostrou os dois briefings sem linhas preenchíveis e `pr-ready` aceitando resultados ausentes. O verde confirmou duas linhas em ambos os briefings e recusou cada omissão, resultado inválido, exemplo cercado, registro na rodada anterior e falta da referência oficial. Rodadas integrais e sem junções passaram. A primeira suíte sob teto de memória acusou falta de memória no ShellCheck e uma âncora antiga de mutação deslocada. Corrigida a âncora, `nice -n 10 tests/run-all.sh` passou na configuração normal (rc 0 em 550 s), com 198 probes do worker, 1083 âncoras de mutação e Check `0 1`. `bash -n`, ShellCheck no nível da suíte e as 20 âncoras do TODO passaram. A proposta literal da anatomia está em `anatomy-proposal.md` para DOCS. Duração até o registro: 2470 s.
- 2026-12-29 19:17 · `I3` · `nice -n 10 bash tests/check-mutation.sh --only WORKER_ready_ignores_junction_results check-worker.sh` retornou rc 0 em 643 s. Controle verde e mutante recusado (rc 1) por `delta readiness requires every reviewed junction`. Teto de 1500 s por grupo e 2 GiB de memória virtual por processo.
- 2026-12-29 19:17 · `I3` · O `pr-ready` aceita uma rodada delta sem a prova da leitura das junções · conserto `13b95c49e146549ac9f4d8ba8ddb2cd7240695da` · recibo `d2436c67124b3be05905762eb4ff458c80e7d6e1` · Check `0 1`. A receita retornou `resolved` no checkout e após a remoção simulada. Recusou remoção sem recibo, marcador vizinho, SHA desconhecido, conserto fora da história e reabertura sem resolução. Próxima sessão começa em I4.
- 2026-12-29 19:27 · `I3` · Bloqueado na baseline do I4 em `96bb71e4`. `nice -n 10 tests/run-all.sh` saiu com rc 1 em 517 s, com uma etapa vermelha. `nice -n 10 bash tests/check-todo.sh --check TODO.md` confirmou rc 1 em `TODO.md:172`: o recibo `d2436c67` acrescentou `RESOLVED by` depois da linha de autoria datada, que precisa encerrar o item. A suíte registrou 198 probes verdes do worker. O I4 permanece `pending`.
- intervention: 2026-12-29 20:38 · `I3` · Com o sim do dono, o worker corrigiu em `7958cd69` a posição dos recibos de I2 e I3 no `TODO.md` e devolveu I3 a `done`. O código de `13b95c49` não mudou. `check-todo.sh --check` e `--anchors` passaram. A suíte inteira roda no preflight do relançamento. Próxima sessão começa em I4.
- 2026-12-29 21:18 · `I4` · Baseline em `31e56cf6` verde (rc 0 em 510 s). Check `0 1 0` → `0 4 0`; I3 já contava um chapéu. Conserto `cd4d926bfcbf837d8fcdab8e473a91326e14afaf` e recibo `d2640b61dff2514dfb40938b4c45f3d8141419dd`. Primeira tentativa sob /tmp rc 1 em 483 s por controle de autonomia sob /tmp e duas fixtures do worker que tentaram escrever em /var/tmp somente leitura. Repetição fora de /tmp rc 0 em 516 s, 23 etapas, quatro Checks verdes e seis recibos com controles aprovados. Duração até o registro: 1616 s. Próxima fase: QA.
- 2026-12-29 21:40 · `F1` · A reprodução está em `30-handoff-qa.md`, seção F1. Com 3 s de saldo, consultas válidas de 6 s atrasaram `no-receipt` no terminal. Encaminhado ao EXEC.
- 2026-12-29 22:04 · `F1` · Baseline verde em `ef38dfab` (rc 0 em 618 s). O vermelho focal reproduziu quatro consultas de 8 s com saldo de 3 s. No conserto `a87dab206c9598becc0c3325723ed3aadaa346f3`, suíte rc 0 em 525 s, Check `0 1 1`. O bloco de QA deu recibo no controle e `no-receipt` com rc 1 em 3 s e 3 s. Duração até o registro de 1348 s. Próxima fase QA.
- 2026-12-29 22:25 · `F1` · QA retestou em `1165baca03571df6c8021adf98791a584d2f7e30` com a árvore limpa. O Check F1 deu `0 1 1` e 199 sondas passaram. O bloco F1 de `30-handoff-qa.md` entregou o recibo rápido em 0 s com rc 0. As duas consultas lentas deram `no-receipt` em 3 s com rc 1. Conserto `a87dab20` confirmado. Próxima fase REVIEW.
- 2026-12-29 22:46 · `R1` · REVIEW r1, achado #1. `pr-ready` retornou `ready` para resultado em comentário HTML e para `<resultado>`. Incremento pendente com duas recusas e reteste da jornada I3.
- 2026-12-29 23:11 · `R1` · R1 sabotage: cerca reconhecida dentro do comentário → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: leitura de resultados dentro de cercas → `delta readiness requires every reviewed junction`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: candidato sem o prefixo ativo → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: texto visível reaproveitado da linha anterior → `junction readiness ignores commented evidence, junction readiness rejects unfilled results, delta readiness requires every reviewed junction`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: texto bruto da linha omitido → `junction readiness ignores commented evidence, junction readiness rejects unfilled results, delta readiness requires every reviewed junction`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: abertura de comentário ignorada → `junction readiness ignores commented evidence, junction readiness rejects unfilled results`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: abertura procurada dentro do comentário → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: trecho visível anterior ao comentário descartado → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: linha descartada junto da abertura → `junction readiness ignores commented evidence, junction readiness rejects unfilled results, delta readiness requires every reviewed junction`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: comentário encerrado sem delimitador → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: conteúdo do comentário sem fechamento mantido → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: trecho após o fechamento descartado → `junction readiness ignores commented evidence`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: linha original emitida com o comentário → `junction readiness ignores commented evidence, junction readiness rejects unfilled results`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: filtro antigo recolocado ao lado do novo → `junction readiness ignores commented evidence, junction readiness rejects unfilled results`.
- 2026-12-29 23:11 · `R1` · R1 sabotage: marcador em português aceito → `junction readiness rejects unfilled results`.
- 2026-12-29 23:11 · `R1` · Baseline em `a9130384` verde (rc 0 em 549 s). No vermelho focal, as duas sondas de R1 falharam pelo falso `ready` e o Check de I3 passou. O conserto `c19e503f1512f5a61b9bf13276ac98f4478edc14` passou em `nice -n 10 tests/run-all.sh` (rc 0 em 584 s, 23 etapas, 201 sondas do worker e 1083 âncoras de mutação). Check R1 `0 1 1 1`. As 20 âncoras do TODO passaram antes e depois. Próxima fase QA.
- 2026-12-29 23:35 · `F2` · QA revalidou R1 (`0 1 1 1`) e F1 (`0 1 1`) em `84fd1474`. O `pr-ready` recusou provas ativas após uma citação do delimitador HTML em código em linha. Reprodução [F2 em 30-handoff-qa.md](30-handoff-qa.md#f2--o-código-em-linha-oculta-resultados-válidos). F2 segue para EXEC.
- 2026-12-29 23:57 · `F2` · Baseline em `87a043cd` com rc 0 em 557 s. O focal vermelho recusou a rodada com o delimitador citado, enquanto I3 e R1 passaram. O conserto `03f4b7c2991b7d30157ddffb3d89ced39db48080` passou em `nice -n 10 tests/run-all.sh` (rc 0 em 591 s, 23 etapas, 202 sondas do worker e 1083 âncoras de mutação). Check F2 `0 1 1 1 1`. A reprodução da QA deu `ready` com rc 0. As 20 âncoras do TODO passaram. Próxima fase QA.
- 2026-12-30 00:28 · `EXEC` · O gate falhou na revisão seletiva ao atravessar a meia-noite. Baseline em `7f029fda` com rc 0 em 534 s. A virada simulada reproduziu a reexecução inesperada de I1 (rc 90). O conserto `44d13b197dc20f60cd5ce01a8737cbb23c235fc4` isolou a data da fixture e confirmou a reexecução quando ela muda. O mesmo reteste deu rc 0. A suíte completa passou em 532 s, com 23 etapas, 202 sondas do worker e 1083 âncoras de mutação. Os sete Checks foram confirmados. Próxima fase QA.
- 2026-12-30 00:43 · `F3` · QA confirmou F1, R1 e F2 em `2afd0a73`. Citações em código que atravessam linhas provocaram recusa indevida e falso `ready` em rodadas commitadas. Reprodução [F3 em 30-handoff-qa.md](30-handoff-qa.md#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada). F3 segue `pending` para EXEC.
- intervention: 2026-12-30 01:15 · `F3` · a sessão do worker encerrou a corrida depois da QA (rc 143, `73255e63`) e fez o conserto à mão, pela regra do dono de simplificar no terceiro conserto da mesma parte. O conserto `fc48be6c0f65d1978c2288fedf8a51c4d679b3e4` retira a leitura de crases e de comentário no meio da linha. O registro só conta em parágrafo próprio, fora de cerca e de bloco de comentário. As duas sondas de F3 ficaram vermelhas com o leitor anterior e verdes com o novo. As 625 provas das rodadas já commitadas foram lidas de forma idêntica pelos dois leitores. `nice tests/run-all.sh` em `35991988` com rc 0 em 517 s, 203 sondas do worker e 1083 âncoras de mutação. Check F3 `0 1 1 1 1 1 1`. O recuo de até três espaços passou a valer no mawk e fechou o item das cercas recuadas no TODO, fora do escopo original. Próxima fase QA.
- 2026-12-30 01:15 · `F3` · Limite do leitor: um registro colado à linha de texto anterior não conta e o `pr-ready` pede o resultado. O modelo da rodada pede parágrafo próprio.
- 2026-12-30 02:16 · `F3` · QA confirmou F3 em `7d4d42a3`: as duas reproduções deram `ready` (rc 0) e `missing result` (rc 1). `bash tests/check-worker.sh` com rc 0 e 203 sondas, e os oito Checks conferem. Nenhum `F<n>` novo. Os limites do leitor estão em [Limites do leitor](30-handoff-qa.md#limites-do-leitor). Próxima fase REVIEW.
- 2026-12-30 02:48 · R2 · REVIEW r2 confirmou a correção de R1 e reproduziu a regressão de cercas em listas após F3. Com os oito Checks verdes, a recusa de prova ativa e o falso ready da prova cercada abriram R2. Nota geral B. Próxima fase EXEC. [Achados](40-review-r2.md#achados-da-rodada)
- intervention: 2026-12-30 10:38 · `R2` · a sessão do worker encerrou a corrida depois da REVIEW r2 (rc 143, `ebfb4e76`) e fez o conserto com o sim do dono. `5cdb6bcf4a7d8db46552921e4eb090c89cd85e9d` retira a normalização do recuo da cerca, trazida em `fc48be6c`. Só conta cerca na coluna 1. Os dois casos da r2 ficaram vermelhos com o leitor anterior e verdes com o novo. 536 leituras das rodadas do repositório saíram iguais nos dois leitores. `nice tests/run-all.sh` em `0e8efdd4` com rc 0 em 518 s, 204 sondas do worker e 1083 âncoras de mutação. Check R2 `0 1 1`. Os quatro textos pedem o registro em parágrafo próprio na coluna 1, o que atende o achado #2 da r2. Próxima fase QA.
- 2026-12-30 10:38 · `R2` · Limite decidido pelo dono: um exemplo na coluna 1 dentro de cerca recuada conta como registro. Sem caso real, fica no item das cercas recuadas do TODO, que vai para os decididos no pós-merge. A sonda `junctions-indented-fence` de F3 saiu junto. Se este leitor tiver outro defeito, a decisão do dono é não remendar e levar a ele a retirada da checagem.
- 2026-12-30 12:24 · `R2` · QA confirmou R2 em `cdb9b386`: prova ativa depois de cerca em lista deu `ready` (rc 0) e prova só de exemplo deu `missing result` (rc 1), nas junções e nas disposições. `bash tests/check-worker.sh` com rc 0 e 204 sondas, e os nove Checks conferem. O leitor concordou com o CommonMark nos 962 registros de rodadas reais. Nenhum `F<n>` novo. Limites em [Limites do leitor](30-handoff-qa.md#limites-do-leitor). Próxima fase REVIEW.
- 2026-12-30 14:50 · `DOCS` · Documentação viva e KAIZEN em `b5fdfb82`. Os sensores de forma, âncoras e idioma passaram, com 21 achados no alvo, sete recibos e nove linhas no checkpoint. A checklist em [45-docs.md](45-docs.md) leva uma proposta para a regra protegida de anatomia. Próxima fase PR.
- intervention: 2026-12-30 14:51 · `DOCS` · a sessão do worker devolveu `03-leitura-independente.md` aos bytes de `a823324b`. A DOCS tinha retirado o espaço final de `approved_fixes:`, e o `sdd run` parou com `the receipt does not attest to this version of the plan`. Missão, plano e checkpoint não mudaram. O validador do recibo voltou a rc 0. Próxima fase PR.
