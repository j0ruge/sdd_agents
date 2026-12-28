---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: EXEC
status: done
sessao: 01a2b9e3-8753-7e11-bea8-c6091394d317
data: 2026-12-27 21:03
gate: SDD_MUTATION_FIXTURE_ROOT=/home/joruge/repos/sdd_agents-l7e TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash tests/run-all.sh em c44dd3642e2767a464d829df8f412cab901a515a, na cópia limpa /tmp/sdd-l7e-r8.OyPGuX/clean, rc 0 em 464 s e 205 provas do worker. SDD_MUTATION_FIXTURE_ROOT=/home/joruge/repos/sdd_agents-l7e TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash tests/check-checkpoint.sh --green .sdd-review-fixture-r8.exec/checkpoint.md no mesmo SHA, rc 0 em 29 s, onze Checks verdes e R8 0 1. Saídas em /tmp/sdd-l7e-r8.OyPGuX/suite.log e /tmp/sdd-l7e-r8.OyPGuX/checks.log.
---

# Handoff — EXEC — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R8 faz o sensor ignorar a condição de F6 em blocos de código recuados após os marcadores vazios `-` e `2.`.
As duas cópias com a condição também em prosa são aceitas, assim como o controle de R7.
A suíte passou com 205 provas do worker e os onze Checks ficaram verdes. A QA repete as jornadas locais.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`.
- **Último commit verificado** `c44dd364`.
- **Working tree** limpa na cópia onde foram executados a suíte e os Checks.
- **Suíte** `nice -n 10 bash tests/run-all.sh`, rc 0 em 464 s, com 205 provas do worker.
- **E2E** `E2E_CMD` vazio. As jornadas usam as fixtures da suíte.

## O que foi feito

- `e32f4144` — I1 exige participação verificável do autor e permite completar a resposta
  autorizada ao bot em thread já encerrado, com releitura e sem repetir a resolução.
- `b3c3b6d4` — Vincula o item de autoria ao conserto no TODO.
- `7b4ef0a9` — I2 inclui LOW de comportamento na leva com teste, delimita a união de F6,
  adia o diário nas duas árvores e orienta `pr-ready` e `review` em `run` e `status`.
- `bf228dab` — Vincula os quatro itens de I2 ao conserto e registra a reincidência de 21/12.
- `da173c3c` — Fecha a tabela de incrementos com os hashes dos dois consertos.

## Retorno da QA — F1

- `38a0664d` — Usa o estado confirmado pelo gate PR no resumo de `run` e `status`. O `status` usa a mesma avaliação na tabela e no resumo. A regressão cobre `MERGED` e `CLOSED`, com controles de PR aberto em A e B.
- `9cc73724` — Realinha oito referências de linha do TODO deslocadas pelo conserto. O sensor mediu 42 âncoras com zero fora do alvo.
- O Check de F1 combina `bash tests/check-kaizen.sh` com a reprodução do handoff de QA. Em `9cc73724`, retornou `0 1 0`.

## Retorno da REVIEW r1 — R1

- `ec7e9a3b` — O sensor exige confirmação do conserto antes de responder ao bot, proíbe
  rodada exclusiva por um LOW de comportamento e aceita a união de F6 quando preserva
  os fatos e as pendências de ambos os lados.
- Com a lógica anterior, as três asserções adicionadas falharam no recorte de `tests/check-worker.sh`.
  Com a correção, passaram no procedimento íntegro e cada variante da REVIEW acionou a falha esperada.
- O Check de R1 retornou `0 1 1 1`. O leitor confirmou os quatro Checks no mesmo SHA da suíte,
  em uma cópia limpa com a tabela final de Checks em `.r1-proof/checkpoint.md`.

## Retorno da REVIEW r2 — R2

- `e884ae3e` — O sensor descarta comentários HTML antes de ler as seções de revisão e de conflito.
  A edição negativa da confirmação altera um verbo dentro de `review` e funciona antes e depois de mover a quebra.
- No vermelho, o recorte aceitou as três ordens contrárias com a regra antiga comentada e perdeu
  a edição negativa na cópia reformatada. No verde, recusou as três regras comentadas, aceitou a
  reformatação e apontou a confirmação quando ela foi alterada. As seis provas do recorte passaram
  tanto com a formatação do checkout quanto com a descrita na REVIEW r2.
- A cópia de verificação levou o SHA do Git gravável para um checkout limpo. O isolamento
  da suíte ignora as variáveis que apontam para esse Git na árvore da missão.
- A sabotagem em cópia confirmou que retirar a filtragem ou recuperar a edição presa à linha
  reproduz os dois defeitos. A célula de R2 retornou `0 1 1`.

## Retorno da REVIEW r3 — R3

- `3c126a37` — O sensor lê a prosa de revisão e conflito após descartar comentários HTML e blocos
  cercados, inclusive dentro de F6. A edição negativa usa as duas frases inteiras da confirmação
  para localizar o trecho independentemente das quebras de linha.
- O recorte com a lógica anterior deu rc 1, com duas falhas em oito provas. Aceitou as três ordens
  contrárias apoiadas por exemplos e falhou ao comentar a confirmação em duas quebras equivalentes.
  Após o conserto, as oito provas passaram. Cada uma das três quebras preservou a orientação ativa
  e, depois de comentada a confirmação inteira, só ela foi apontada como ausente.
- Foram feitas 69 sabotagens por linha em cópias descartáveis, com grupo de processos
  próprio, timeout de 15 s e teto de 192 MiB. 57 foram detectadas. As 12 equivalentes
  para a prova estão justificadas nas notas.
- O Check de R3 retornou `0 1 1`. O leitor confirmou os seis Checks na árvore limpa de `3c126a37`.

## Retorno da REVIEW r4 — R4

- `b81b72eb` — O sensor reconhece cercas pela margem do item de lista. A prova rejeita a
  condição de F6 dentro do exemplo e aceita a condição ativa depois do fechamento. Os
  controles localizam as duas frases da confirmação em conjunto e reproduzem as mesmas
  quebras a partir do documento que já vem reformatado.
- O recorte de TDD voltou vermelho nos dois achados. Depois do conserto, as dez provas
  passaram com a formatação do checkout e com cada uma das duas quebras da REVIEW.
- A sabotagem por linha, em cópias com grupo de processos próprio, limite de 30 s e teto
  de 192 MiB, detectou 93 das 116 omissões ou reposições. Houve 6 verificações
  complementares. As 17 sobreviventes restantes estão justificadas nas notas.
- O Check de R4 retornou `0 1 1`. Os sete Checks ficaram verdes em `b81b72eb`.

## Retorno da REVIEW r5 — R5

- `de3c4c9a` — A margem do item acompanha o parágrafo de F6 quando uma linha de prosa
  continua sem recuo. A cerca interna exclui a condição usada no exemplo. Quando outro
  bloco encerra o item, o leitor volta à margem externa.
- Antes do conserto, o recorte deu rc 1. O controle que devia apontar apenas
  `conflict: bounded F6 union` recebeu saída vazia. Após o conserto, as 11 provas passaram
  com o procedimento do checkout e com a continuação sem recuo. Os controles cobrem
  a condição ativa após a cerca, o fim do item por um parágrafo externo e uma cerca externa
  que contém um exemplo de próximo passo.
- O protótipo classificou os exemplos com Markdown-it e conferiu as saídas do leitor nas
  variantes de R4 e R5, incluindo o término do item por outro bloco.
- A sabotagem por linha em cópias descartáveis detectou 39 de 50 omissões ou
  reposições, com grupo de processos próprio, limite de 25 s e teto de 192 MiB.
  Sete verificações complementares detectaram outras perdas de estado ou de diagnóstico.
  As 4 omissões equivalentes estão justificadas nas notas. O Check R5 retornou `0 1`.

## Retorno da REVIEW r6 — R6

- `f8666db5` — O leitor calcula o recuo em relação à margem que contém a linha antes de
  decidir se encerra o item. Assim, o marcador aparente a quatro espaços da margem do pai
  preserva o parágrafo do filho e a cerca interna exclui o exemplo.
- No vermelho, a nova prova foi a única falha em 12 e os dois marcadores aparentes
  produziram saída vazia com a condição cercada. O Markdown-it 3.0.0 confirmou a classificação
  das seis entradas da REVIEW e das cercas de R4 e R5.
- No verde, cada entrada cercada devolveu apenas `conflict: bounded F6 union`. Cada entrada com a
  condição ativa deu saída vazia. O recorte passou com 18 provas no procedimento original e 12
  em cada variante íntegra, incluindo as três entradas aninhadas e os controles de R2, R4 e R5.
- A sabotagem por linha usou cópias descartáveis, grupo de processos próprio, prazo de 25 s
  e teto de 192 MiB. O recorte detectou 29 das 43 degradações. Sete verificações complementares
  detectaram perdas na montagem das entradas ou na asserção. As sete omissões equivalentes
  ou redundantes estão justificadas nas notas. Os registros estão em `/tmp/sdd-l7e-r6-exec.CE4xtK/sabotage.tsv`
  e `/tmp/sdd-l7e-r6-exec.CE4xtK/complements.tsv`.
- O Check R6 retornou `0 1`.

## Retorno da REVIEW r7 — R7

- `1e3776ba` — O leitor classifica a linha na margem que a contém antes de alterar a pilha de
  itens. Um ordinal diferente de 1 que continua o parágrafo mantém o recuo da cerca. A prova
  cobre `2.`, `2)`, a continuação sem prefixo, um subitem iniciado por `01)` e um item vazio
  aberto na margem do pai.
- No vermelho, `TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash tests/check-worker.sh`
  em `61fd5929` com apenas a prova nova voltou com rc 1 em 640 s. A única falha foi a de R7.
  Na reprodução verde da REVIEW, a condição cercada devolveu apenas `conflict: bounded F6 union`
  e a condição ativa deu saída vazia. Registros em `/tmp/sdd-l7e-exec-r7.UOGtF1/worker-red.log` e
  `/tmp/sdd-l7e-exec-r7.UOGtF1/repro-green.log`.
- O protótipo confrontou a classificação com o Markdown-it 3.0.0. As oito entradas da prova
  renderizaram como esperado. O leitor excluiu a condição em 15.025 entradas geradas nas
  quais ela estava numa cerca. O recorte de QA passou com 19 provas no original e 13 em cada
  variante `worker`, `the` e `f6`. Registros em `/tmp/sdd-l7e-exec-r7.UOGtF1/oracle.log`,
  `/tmp/sdd-l7e-exec-r7.UOGtF1/differential.log` e `/tmp/sdd-l7e-exec-r7.UOGtF1/qa.log`.
- A sabotagem por linha usou grupo de processos próprio, prazo de 25 s e teto de 192 MiB.
  O recorte detectou 76 das 118 degradações. Os controles complementares detectaram 24.
  As 18 alterações equivalentes estão justificadas nas notas. Registros em
  `/tmp/sdd-l7e-exec-r7.UOGtF1/sabotage.tsv`, `/tmp/sdd-l7e-exec-r7.UOGtF1/complements.tsv`, `/tmp/sdd-l7e-exec-r7.UOGtF1/omissao-4806.extra.log`,
  `/tmp/sdd-l7e-exec-r7.UOGtF1/omissao-4812.extra.log` e `/tmp/sdd-l7e-exec-r7.UOGtF1/negative-controls.tsv`.

## Retorno da REVIEW r8 — R8

- `c44dd364` — O sensor classifica como bloco de código o conteúdo recuado quatro ou mais colunas
  em relação à margem aplicável quando abre um bloco. No caso de `-`, a margem do item vazio é 5
  e o código começa na coluna de recuo 9. No caso de `2.`, a linha de recuo 7 volta ao item de F6,
  cuja margem é 3. Assim, uma condição exibida só no código não autoriza a união.
- A suíte de base passou em 480 s, no commit `2f7c1755`. No vermelho, apenas com a prova nova,
  o recorte de F6 retornou rc 1. Os dois marcadores devolveram saída vazia onde deveria aparecer
  `conflict: bounded F6 union`. Com o conserto, o diagnóstico saiu só nas variantes sem a condição
  ativa. Registros em `/tmp/sdd-l7e-r8.OyPGuX/baseline.log`, `/tmp/sdd-l7e-r8.OyPGuX/red.log` e `/tmp/sdd-l7e-r8.OyPGuX/repro-green.log`.
- A comparação com Markdown-it 3.0.0 confirmou as quatro cópias de R8 e 672 combinações
  de recuo, marcador, cerca e texto ativo. O recorte de QA passou com 20 provas no original
  e 14 em cada variante `worker`, `the`, `f6`, `r8-bullet` e `r8-ordinal`. Registros em
  `/tmp/sdd-l7e-r8.OyPGuX/fixture-oracle.log`, `/tmp/sdd-l7e-r8.OyPGuX/differential.log`, `/tmp/sdd-l7e-r8.OyPGuX/prototype.log` e `/tmp/sdd-l7e-r8.OyPGuX/qa.log`.
- A sabotagem por linha usou cópias descartáveis com grupo de processos próprio, prazo de 40 s
  e teto de 192 MiB. As omissões foram confrontadas com o recorte, as quatro fixtures ou a
  injeção de erro na condição ativa. As equivalências estão justificadas nas notas.
  Registros em `/tmp/sdd-l7e-r8.OyPGuX/sabotage.tsv`, `/tmp/sdd-l7e-r8.OyPGuX/supplement.tsv` e `/tmp/sdd-l7e-r8.OyPGuX/oracle-mutations.log`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Checks de I1, I2, F1 e R1–R8 e commits dos consertos. |
| [REVIEW r8](40-review-r8.md#reprodução-independente) | Pares com a condição em bloco recuado e em prosa após os marcadores vazios. |
| [REVIEW r7](40-review-r7.md#reprodução-independente) | Reprodução da condição cercada e ativa após um ordinal que continua o parágrafo. |
| [REVIEW r6](40-review-r6.md#achados-da-rodada) | Seis variantes da continuação aninhada. |
| [REVIEW r5](40-review-r5.md#achados-da-rodada) | Reprodução da continuação sem recuo no item de F6. |
| [REVIEW r4](40-review-r4.md#achados-da-rodada) | Cerca relativa ao item de F6 e duas quebras equivalentes. |
| [REVIEW r3](40-review-r3.md#achados-da-rodada) | Três exemplos cercados e duas quebras equivalentes que motivaram R3. |
| [REVIEW r2](40-review-r2.md#achados-da-rodada) | Reproduções de R2 para comentários e reformatação. |
| [REVIEW r1](40-review-r1.md#achados-da-rodada) | Três lacunas cobertas em R1 e o achado registrado no TODO. |
| [Handoff de QA](30-handoff-qa.md#f1--pr-integrado-aparece-como-aberto) | Reprodução de F1 com o GitHub simulado. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Decisões nas etapas do diário, das transições, da revisão e da parada por conflito. |
| [Guia do worker](../../worker.md) | Contrato de revisão e prontidão do HEAD publicado. |
| [Proposta de anatomia](anatomy-proposal.md) | Redação para as seções 4 e 7 da regra protegida. |
| [TODO](../../../TODO.md) | Cinco títulos com `RESOLVED by` e a reincidência do item de saída do pipeline. |

## Boot da próxima fase

Leia [o checkpoint](checkpoint.md), a [reprodução da REVIEW r8](40-review-r8.md#reprodução-independente)
e [a reprodução de F1](30-handoff-qa.md#f1--pr-integrado-aparece-como-aberto).
Na raiz do kit, rode `nice -n 10 bash tests/run-all.sh` e
`nice -n 10 bash tests/check-checkpoint.sh --green <caminho-do-checkpoint>`. A suíte e os Checks usam GitHub simulado.

1. Repita `sdd run` e `sdd status` com PR `MERGED`. Ambos devem concluir com rc 0, mostrar
   `PR merged` e indicar `sdd close`. Confira também os controles com PR aberto em A e B e com PR `CLOSED`.
   Para o PR aberto, confira `pr-ready` no HEAD publicado e a orientação de retomar `review`
   quando a nota fica abaixo de A. O `run` preserva o lembrete de kaizen.
2. Revalide a recusa do thread fechado por terceiro sem participação do autor, a resposta única no
   caso autorizado e a releitura que evita duplicatas.
3. Confira R1 no sensor do worker. O Check deve retornar `0 1 1 1` e as variantes omitindo
   a confirmação, invertendo a regra de LOW ou liberando a união de F6 devem ser rejeitadas.
   Confira também a orientação de preservar a ordem do diário durante o run.
4. Confira R2 em `bash tests/check-worker.sh`. O Check deve retornar `0 1 1`.
   Compare as três cópias com regras comentadas e o parágrafo com a quebra movida.
   Na cópia reformatada, a edição da confirmação deve produzir o mesmo diagnóstico de R1.

5. Confira R3 em `bash tests/check-worker.sh`. O Check deve retornar `0 1 1`.
   Repita as três cópias que transferem a regra para um exemplo cercado. Cada uma deve apontar
   apenas sua regra ausente. Nas três versões reformatadas, a orientação íntegra deve passar e o
   controle deve comentar as duas frases completas, com diagnóstico exclusivo da confirmação.

6. Confira R4 em `bash tests/check-worker.sh`. O Check deve retornar `0 1 1`.
   Na variante de F6 com cerca de quatro espaços, o único diagnóstico deve ser
   `conflict: bounded F6 union`. Nas cópias com quebra depois de `worker` ou de `the`,
   confirme que a orientação íntegra passa e que comentar ou cercar as duas frases produz
   apenas `review: confirm the fix before replying`. Em uma cópia sob `/tmp`, aponte
   `SDD_MUTATION_FIXTURE_ROOT` para o checkout gravável da missão para as fixtures
   que exigem uma raiz fora de `/tmp`.

7. Confira R5 em `bash tests/check-worker.sh`. O Check deve retornar `0 1`.
   Repita a variante da REVIEW com a continuação sem recuo antes da cerca de quatro espaços.
   Exija apenas `conflict: bounded F6 union` quando a condição aparecer cercada e saída vazia
   quando ela estiver ativa depois do fechamento. Repita as dez provas anteriores com a
   continuação no documento íntegro e confirme que a cerca externa preserva o passo de F6.

8. Confira R6 em `bash tests/check-worker.sh`. O Check deve retornar `0 1`.
   Execute o bloco de reprodução da REVIEW r6 na raiz do kit. As três entradas com a
   condição cercada devolvem somente `conflict: bounded F6 union`. As três com a condição
   ativa devolvem saída vazia. No recorte de QA, use `sed -n '4741,5075p' tests/check-worker.sh`
   para incluir R6. Espere 18 provas na entrada original e 12 em cada variante íntegra.

9. Confira R7 em `bash tests/check-worker.sh`. O Check deve retornar `0 1`. Repita o bloco
   de reprodução da REVIEW r7 e confira a recusa da condição cercada e o aceite da ativa.
   No recorte de QA, inclua de `reply_guidance=` até antes do comentário
   `# The review act reads the delta`. Após R8, espere 20 provas no original e 14 nas três variantes.

10. Confira R8 em `bash tests/check-worker.sh`. O Check deve retornar `0 1`. Repita a
    reprodução com `-` e `2.` vazios e com as duas entradas de ordinal alinhado de R7.
    A condição exibida só em código deve produzir apenas `conflict: bounded F6 union`.
    As três entradas que também trazem a condição em prosa devem dar saída vazia.
    Reexecute o recorte com as duas variantes de marcador vazio que mantêm a condição ativa.
    Espere 14 provas verdes em cada uma.

## Pendências / Decisions for a Human

- Aplicação dos trechos da [proposta de anatomia](anatomy-proposal.md) pelo mantenedor
  autorizado. A DOCS registra os textos e os destinos no `45-docs.md`.

## Riscos e não-feitos

- A resposta autorizada e o estado do PR foram verificados com API simulada.
- A confirmação de que a disposição representa um conserto é uma decisão do ato `review`.
- A união de F6 exige reconciliar os fatos e as pendências dos dois lados. Em caso de ambiguidade
  ou perda de informação, o worker leva o conflito ao dono.
- A campanha fará a rodada de mutação completa e a limpeza dos itens no pós-merge.

## Achados fora de escopo

- A transição do procedimento para PR integrado ou encerrado segue em [TODO.md](../../../TODO.md),
  no item **O procedimento trata todo `run` com rc 0 como PR aberto**. O registro inclui
  o ajuste correspondente na proposta de anatomia.
