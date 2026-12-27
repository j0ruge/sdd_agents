---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: EXEC
status: done
sessao: 01a2b809-558b-7de2-ae75-52ad0c73f810
data: 2026-12-27 12:50
gate: nice -n 10 bash tests/run-all.sh em da173c3c → rc 0, 8 min 42 s. nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md em da173c3c → rc 0, I1 [0 1] e I2 [0 1 0 1], em cópia local limpa.
---

# Handoff — EXEC — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

O I1 exige evidência do autor em threads fechados e cobre a resposta autorizada ao bot.
O I2 corrige o tratamento dos LOWs, o limite de F6, a escrita no diário e o próximo ato após o pipeline.
A suíte e os dois Checks passaram. QA deve reexecutar as jornadas locais com API simulada.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Último commit verificado** `da173c3c`.
- **Working tree** limpa no clone local de verificação em ambas as medições. O isolamento Git
  dos sensores remove as variáveis do harness. A cópia usa metadados próprios, fica fora de `/tmp` para a fixture
  de autonomia e tem leitor de Checks e auxiliares idênticos aos do runtime.
- **Suíte** `nice -n 10 bash tests/run-all.sh`, rc 0 em 8 min 42 s, com 192 asserções do worker.
- **E2E** `E2E_CMD` vazio. As jornadas do lote rodam em fixtures da suíte.

## O que foi feito

- `e32f4144` — I1 exige participação verificável do autor e permite completar a resposta
  autorizada ao bot em thread já encerrado, com releitura e sem repetir a resolução.
- `b3c3b6d4` — Vincula o item de autoria ao conserto no TODO.
- `7b4ef0a9` — I2 inclui LOW de comportamento na leva com teste, delimita a união de F6,
  adia o diário nas duas árvores e orienta `pr-ready` e `review` em `run` e `status`.
- `bf228dab` — Vincula os quatro itens de I2 ao conserto e registra a reincidência de 21/12.
- `da173c3c` — Fecha a tabela de incrementos com os hashes dos dois consertos.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Checks de I1 e I2 e commits dos consertos. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Decisões nas etapas do diário, das transições, da revisão e da parada por conflito. |
| [Guia do worker](../../worker.md) | Contrato de revisão e prontidão do HEAD publicado. |
| [Proposta de anatomia](anatomy-proposal.md) | Redação para as seções 4 e 7 da regra protegida. |
| [TODO](../../../TODO.md) | Cinco títulos com `RESOLVED by` e a reincidência do item de saída do pipeline. |

## Boot da próxima fase

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md).
Na raiz do kit, rode `nice -n 10 bash tests/run-all.sh` com temporários em `/tmp`. A suíte
executa `tests/check-worker.sh` e `tests/check-kaizen.sh` com `gh` simulado.

1. Revalide a recusa de thread fechado por terceiro sem participação do autor, a resposta
   única do autor autenticado no caso autorizado e a releitura que evita duplicatas.
2. Confira `sdd run` e `sdd status` na fixture com rodada A e com uma rodada mais nova que
   dá B em `Documentation`. As duas saídas devem continuar com rc 0 e aviso de `sdd close`.
   Na rodada B, o fim do pipeline deve orientar `pr-ready` no HEAD publicado e a retomada de
   `review` se o requisito de nota falhar. `run` também preserva o lembrete de kaizen.
3. Confira no procedimento onde o worker trata o LOW de comportamento, quando a linha F6
   admite união sem perder fatos e pendências e como o diário retém a ordem durante o run.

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

Nenhum nesta execução.
