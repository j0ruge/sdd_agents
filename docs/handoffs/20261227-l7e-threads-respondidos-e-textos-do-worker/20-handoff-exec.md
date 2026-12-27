---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: EXEC
status: done
sessao: 01a2b843-7ade-7221-bc2c-e915712bbd94
data: 2026-12-27 13:37
gate: nice -n 10 bash tests/run-all.sh em 9cc73724 → rc 0, 7 min 59 s. O Check de F1 no mesmo SHA retornou 0 1 0.
---

# Handoff — EXEC — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

F1 corrige o estado do PR em `sdd run` e `sdd status`.
PR aberto recebe a orientação de prontidão. PR integrado recebe a orientação de `sdd close`.
A suíte completa e o Check de F1 passaram. QA deve repetir a jornada com GitHub simulado.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Último commit verificado** `9cc73724`.
- **Working tree** limpa na cópia local usada para a suíte e o Check. A fixture de autonomia
  criou seu controle fora de `/tmp` pela variável `SDD_MUTATION_FIXTURE_ROOT`.
- **Suíte** `nice -n 10 bash tests/run-all.sh`, rc 0 em 7 min 59 s.
- **E2E** `E2E_CMD` vazio. As jornadas do lote rodam em fixtures da suíte.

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

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Checks de I1, I2 e F1 e commits dos consertos. |
| [Handoff de QA](30-handoff-qa.md#f1--pr-integrado-aparece-como-aberto) | Reprodução de F1 com o GitHub simulado. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Decisões nas etapas do diário, das transições, da revisão e da parada por conflito. |
| [Guia do worker](../../worker.md) | Contrato de revisão e prontidão do HEAD publicado. |
| [Proposta de anatomia](anatomy-proposal.md) | Redação para as seções 4 e 7 da regra protegida. |
| [TODO](../../../TODO.md) | Cinco títulos com `RESOLVED by` e a reincidência do item de saída do pipeline. |

## Boot da próxima fase

Leia [o checkpoint](checkpoint.md) e [a reprodução de F1](30-handoff-qa.md#f1--pr-integrado-aparece-como-aberto).
Na raiz do kit, rode `nice -n 10 bash tests/run-all.sh` e o Check de F1. A suíte e o Check usam GitHub simulado.

1. Repita `sdd run` e `sdd status` com PR `MERGED`. Ambos devem concluir com rc 0, mostrar `PR merged` e indicar `sdd close`. Registre o SHA do reteste no handoff de QA.
2. Confira os controles de PR aberto com rodada A e com `Documentation` em B. As saídas orientam `pr-ready` no HEAD publicado e a retomada de `review` quando a nota fica abaixo de A. O `run` preserva o lembrete de kaizen.
3. Revalide a recusa do thread fechado por terceiro sem participação do autor, a resposta única no caso autorizado e a releitura que evita duplicatas. Confira no procedimento o tratamento do LOW de comportamento, o limite de F6 e a ordem do diário.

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
