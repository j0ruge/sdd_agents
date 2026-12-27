---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: EXEC
status: done
sessao: 01a2b91e-2192-7ed2-8b12-d14bd5582c2e
data: 2026-12-27 17:45
gate: SDD_MUTATION_FIXTURE_ROOT=/home/joruge/repos/sdd_agents-l7e TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash tests/run-all.sh em b81b72eb7a1c7384c6d3e359e62f9f7862d5202b → rc 0 em 484 s, com 201 provas do worker. nice -n 10 bash tests/check-checkpoint.sh --green .r4-proof/checkpoint.md no mesmo SHA e ambiente → rc 0 em 44 s, I1 0 1, I2 0 1 0 1, F1 0 1 0, R1 0 1 1 1, R2 0 1 1, R3 0 1 1 e R4 0 1 1. Saídas em /tmp/sdd-l7e-r4.bh5mnv/clean.log e /tmp/sdd-l7e-r4.bh5mnv/checks.log.
---

# Handoff — EXEC — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R4 faz o sensor de F6 ler o recuo da cerca a partir da margem do item.
Os controles de comentário e de cerca abrangem a confirmação inteira nas duas quebras da REVIEW.
A suíte passou com 201 provas do worker. A QA revalida essas variantes e as jornadas com GitHub simulado.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`.
- **Último commit verificado** `b81b72eb`.
- **Working tree** limpa na cópia de verificação durante a suíte e a leitura dos Checks.
- **Suíte** `nice -n 10 bash tests/run-all.sh`, rc 0 em 484 s, com 201 provas do worker.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Checks de I1, I2, F1 e R1–R4 e commits dos consertos. |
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

Leia [o checkpoint](checkpoint.md), os [achados da REVIEW r4](40-review-r4.md#achados-da-rodada)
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
