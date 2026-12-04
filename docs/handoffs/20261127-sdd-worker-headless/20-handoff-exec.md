---
missao: 20261127-sdd-worker-headless
fase: EXEC
status: done
sessao: 01a23f84-a5d4-7cf3-8c02-2c957172e3bb
data: 2026-12-04 03:16
gate: Na árvore de a40f1444, tests/run-all.sh → suite green em 21 etapas, rc 0. python3 -B tests/check-worker-headless.py lifecycle → rc 0 com o Check de R4.
---

# Handoff — EXEC — Operar uma campanha SDD full sem manter um terminal aberto

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

A parada exige posse de campanha. Se o dono terminar durante a solicitação, o comando informa ausência de dono verificado.
O cenário de dois lotes passou com PLAN2 iniciado enquanto EXEC1 seguia ativo.
A suíte passou nas 21 etapas. Na próxima fase, confira o Check de R4 e a parada normal.

## Estado do repo

- **Branch** `feat/sdd-worker-headless`
- **Último commit de execução** `a40f1444` com a correção e o sensor de R4
- **Working tree** limpa após o registro deste handoff
- **Suíte** `tests/run-all.sh` → `suite green` com 21 etapas e rc 0
- **E2E** `python3 -B tests/check-worker-headless.py full` → rc 0 nos cenários `positive`, `expired`, `no-receipt` e `ambiguous`

## O que foi feito

- `dcd826c2` — lançou e retomou campanhas Codex sem terminal, com posse exclusiva e aviso local.
- `3f2b1a8e` — ligou o PATH da sessão à instalação que a lançou e incorporou a prova de dois lotes e das duas paradas à suíte.

| PR da fixture | Head revisado | Merge no Git local |
|---|---|---|
| #1 L1 | `e53f3cd7cb949bb87b54b118d494344e8c89b117` | `461f55fc802da1ab6a907483ead4d91c5bf77cdb` |
| #2 acompanhamento | `1ceb00c390b00825252514c0e6b9acd6a3e6adfe` | `934457630996cfa8b71916df62333eb0d32ad91c` |
| #3 L2 | `3c63275f198f46e2f2fe5a579d9e21b55adebcaa` | `6bf724a059111953e23e9e8b1ee2f4691203c060` |

O relay de L2 recuperou a resposta no mesmo turno e revalidou o rascunho depois da integração. A base integrada registrou TODO-1 e TODO-2 como resolvidos. O GitHub simulado fechou as issues 101 e 102. TODO-3 e a issue 103 permaneceram abertos e apareceram no relatório da fila. Os controles negativos acusaram o atraso de PLAN2 e uma mutação injetada após o bloqueio.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Os seis incrementos concluídos, com Check e commit por incremento. |
| `commands/sdd-worker.md` | Procedimento de lançamento e retomada sem terminal. |
| `tests/check-worker-headless.py` | Sensores de posse, execução de dois lotes, avisos e estado remoto. |

## Boot da próxima fase

Leia `00-missao.md`, `01-plano.md`, `checkpoint.md` e a seção da revisão r2 deste handoff. Em Linux, na raiz do kit, rode `python3 -B tests/check-worker-headless.py lifecycle` e `python3 -B tests/check-worker-headless.py full`. Confira a recusa quando falta posse de campanha, a saída concorrente nas duas chamadas de pidfd e a entrega normal de `TERM`. Confira também a ordem EXEC1/PLAN2, os merges pelo SHA revisado e as paradas do fluxo. Os cenários criam Git local, worktrees, modelos de teste e um destinatário de aviso em diretórios temporários.

## Pendências / Decisions for a Human

- Antes de um piloto, o mantenedor confirma a campanha, o escopo, o teto assinado e o recebimento pelo canal headless do host.

## Riscos e não-feitos

- As provas usam respostas de modelo e GitHub simulados. O piloto previsto mede o canal operacional e o comportamento do modelo no host real.

## Achados fora de escopo

- A prova existente do adaptador Codex importa `tomllib`, disponível na biblioteca padrão a partir do Python 3.11. Ao simular a ausência do módulo, `tests/check-codex-adapter.py` falhou no import, antes das asserções. O README declara Python 3.9+ para o kit. O achado foi registrado em `TODO.md` › Contrato e configuração.

## Retomada após a revisão r1

R1 fechou a perda de identificação do dono após queda do supervisor em d6eb0e39. R2 fechou a recusa tardia, a leitura inconclusiva do merge e a prestação de contas em c6bd2bd7. O checkpoint conserva os quatro Checks e suas referências.

No diff de R2, lifecycle e full retornaram rc 0 com as três linhas exatas do Check. A suíte desse diff registrou suite green após corrigir o prazo da etapa do worker de 550 para 650 s. As notas registram os controles negativos. Leia os artefatos de R1/R2 antes de revisar e meça novamente no contexto exigido pelo seu gate.

## Retomada após a revisão r2

- `d5bfeea4` — R3 restringiu consulta e parada à posse de campanha. A prova mantém um runner comum ativo enquanto a consulta e a parada são recusadas nesse escopo.
- `a40f1444` — R4 trata o encerramento durante `pidfd_open` ou `pidfd_send_signal` com rc 1 e `headless stop refused — no verified campaign owner`. O sensor aguarda a saída do dono descartável antes de chamar cada syscall real e verifica `CHECKOUT-UNAVAILABLE` para uma recusa de permissão nas duas chamadas.

Em `a40f1444`, `tests/run-all.sh` registrou `suite green` nas 21 etapas. A etapa do worker executou os cenários `lifecycle` e `full`. O Check de R4 passou com a linha exata do cenário `lifecycle`. As evidências da referência, do vermelho e dos controles estão em `/tmp/sdd-r4.jMjwM6`.
