---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: EXEC
status: done
sessao: 01a2b8a7-1487-7e63-9f94-d413e2b579fd
data: 2026-12-27 15:36
gate: nice -n 10 bash tests/run-all.sh em e884ae3e → rc 0 em 678 s, com 197 provas do worker. nice -n 10 bash tests/check-checkpoint.sh --green .sdd-r2-checkpoint-Cj92PTBA.log no mesmo SHA → rc 0 em 49 s, I1 0 1, I2 0 1 0 1, F1 0 1 0, R1 0 1 1 1 e R2 0 1 1.
---

# Handoff — EXEC — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R2 faz o sensor do procedimento considerar apenas instruções visíveis nas seções de revisão e F6.
A confirmação do conserto continua verificável depois de mover a quebra de linha.
A suíte e os cinco Checks passaram em `e884ae3e`. A QA revalida as jornadas com GitHub simulado.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`.
- **Último commit verificado** `e884ae3e`.
- **Working tree** limpa na cópia de verificação durante a suíte e a leitura dos Checks.
- **Suíte** `nice -n 10 bash tests/run-all.sh`, rc 0 em 678 s, com 197 provas do worker.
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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Checks de I1, I2, F1, R1 e R2 e commits dos consertos. |
| [REVIEW r2](40-review-r2.md#achados-da-rodada) | Reproduções de R2 para comentários e reformatação. |
| [REVIEW r1](40-review-r1.md#achados-da-rodada) | Três lacunas cobertas em R1 e o achado registrado no TODO. |
| [Handoff de QA](30-handoff-qa.md#f1--pr-integrado-aparece-como-aberto) | Reprodução de F1 com o GitHub simulado. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Decisões nas etapas do diário, das transições, da revisão e da parada por conflito. |
| [Guia do worker](../../worker.md) | Contrato de revisão e prontidão do HEAD publicado. |
| [Proposta de anatomia](anatomy-proposal.md) | Redação para as seções 4 e 7 da regra protegida. |
| [TODO](../../../TODO.md) | Cinco títulos com `RESOLVED by` e a reincidência do item de saída do pipeline. |

## Boot da próxima fase

Leia [o checkpoint](checkpoint.md), os [achados da REVIEW r2](40-review-r2.md#achados-da-rodada)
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
