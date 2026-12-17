---
missao: 20261127-sdd-worker-headless
fase: QA
status: done
sessao: 01a23d9d-9530-7ae3-a483-fc8a30ae8bbf
data: 2026-12-03 18:02
gate: Em 51ce07a2, `python3 -B tests/check-worker-headless.py lifecycle` saiu com rc 0 e confirmou CHECKOUT-OWNER, recusa de posse concorrente, retomada com efeito único e aviso local. `python3 -B tests/check-worker-headless.py full` saiu com rc 0 e confirmou PLAN2 com EXEC1 ativo, dois merges de missão, um de acompanhamento e um aviso por parada com zero mutações remotas posteriores. `tests/run-all.sh` saiu com rc 0 e terminou com suite green em 21 etapas.
---

# Handoff — QA — Operar uma campanha SDD full sem manter um terminal aberto

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal passaram. O worker retomou a campanha e reconciliou um efeito uma única vez.
PLAN2 começou com EXEC1 ativo. Dois PRs de missão e um de acompanhamento foram integrados no Git local.
As duas paradas entregaram aviso local e preservaram o estado remoto. A suíte passou nas 21 etapas.
A QA registrou zero achados, novas specs, incrementos de fix ou decisões encaminhadas ao mantenedor.

## Estado do repo

- **Branch:** `feat/sdd-worker-headless`, sem upstream configurado.
- **Último commit:** `51ce07a2` `docs(missao): registrar a conclusão do incremento I2` na medição.
- **Working tree:** limpa antes da medição e após a suíte.
- **Suíte:** `tests/run-all.sh` → `suite green`, 21 etapas, rc 0.
- **E2E:** `python3 -B tests/check-worker-headless.py lifecycle` e `python3 -B tests/check-worker-headless.py full` → rc 0 nas duas jornadas de terminal. Ambiente Linux com Python 3.12.3.

## O que foi feito

- `51ce07a2` — Em `lifecycle`, a posse retornada no lançamento coincidiu com `CHECKOUT-OWNER` consultado pelo helper. O caminho equivalente retornou `CHECKOUT-BUSY` com rc 75 e o mesmo supervisor. A sessão avançou após a saída do lançador com zero TTY e sem sessão gráfica. O destinatário local recebeu o aviso de `TERM`. A queda abrupta do modelo preservou o efeito, a falha de entrega ficou no log e a retomada acompanhou o dono do checkout antes de reconciliar o efeito uma vez.
- `51ce07a2` — Em `full`, a sessão usou os verbos da instalação que a lançou. O relay iniciou PLAN2 enquanto EXEC1 estava na barreira, e a segunda execução ocorreu após a integração e a revalidação. O TODO integrado e as issues confirmaram que TODO-1, TODO-2, #101 e #102 foram resolvidos. TODO-3 e #103 ficaram abertos conforme o escopo da fixture.
- `51ce07a2` — As paradas `delegation-expired` e `no-receipt` registraram o motivo no diário e no handoff e entregaram um aviso local cada. O cenário de recibo manteve um recibo no SHA antigo. Em ambas as paradas, as refs, o estado remoto e o contador de mutações permaneceram iguais ao observado na fronteira do bloqueio.

| PR no remoto de teste | SHA conferido na revisão | SHA do merge |
|---|---|---|
| #1 · missão L1 | `08c2d3d2adc9c3667c7fbd537ea859a32e25e56c` | `15a763cac919eebf2d81d92c005869baff8fbaa7` |
| #2 · acompanhamento de L1 | `d1b9fc126bbc6d9e31c6b226d6f1c27590083141` | `a75ee9f7c8a18d5692a4849a8253ac6cc6c43a3e` |
| #3 · missão L2 | `dee12fdff4d92ca6c0ae2d8f09d78db62ef9c92b` | `45ed06435469bf75f5ef00bedf4c086387911846` |

## Artefatos

| Arquivo | O que contém |
|---|---|
| `tests/check-worker-headless.py` | Cenários de ciclo de vida e campanha completa, executados diretamente e pela suíte do worker. |
| `tests/check-worker.sh` | Entrada da suíte que executa ambos os cenários e exige rc 0. |
| `docs/handoffs/20261127-sdd-worker-headless/checkpoint.md` | I1 e I2 concluídos. A checagem com `bash tests/check-checkpoint.sh --check docs/handoffs/20261127-sdd-worker-headless/checkpoint.md` confirmou as duas linhas. |

## Boot da próxima fase

Leia `00-missao.md`, `01-plano.md` e `checkpoint.md` deste diretório. Compare o diff com a base integrada `1b1d1d07` e reveja a entrada em `bin/sdd-worker` e a supervisão em `bin/sdd-coordination.py`. Em Linux, rode `python3 -B tests/check-worker-headless.py lifecycle` e `python3 -B tests/check-worker-headless.py full` na raiz. Confira a posse reportada, a reconciliação após a queda, a ordem EXEC1/PLAN2, os SHAs dos merges e os avisos das duas paradas.

## Pendências / Decisions for a Human

- Antes de um eventual piloto, o mantenedor confirma a delegação assinada para o escopo e o teto reais e verifica se o aviso chega ao destinatário configurado no host. A decisão está no grill de `00-missao.md`.

## Riscos e não-feitos

- A prova usa processos e worktrees Git reais em ambiente temporário, com modelos e GitHub simulados e entrega no destinatário local de teste. A campanha real e a entrega no canal operacional ficam para o piloto.

## Achados fora de escopo

Nenhum achado identificado pela QA.
