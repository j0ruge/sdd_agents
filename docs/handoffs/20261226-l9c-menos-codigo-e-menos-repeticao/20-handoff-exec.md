---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: EXEC
status: done
sessao: 01a2b471-92bd-7b50-bc04-34ddec86a3dd
data: 2026-12-26 19:37
gate: "`nice -n 10 bash tests/run-all.sh` na árvore `5b8e95558b77ac67bef8c9613589f30ddae7ee1f` do commit `68bccf0d4ec90303c38cb7216ddb0d8bccea1af1`, rc 0 em 533 s, `suite green`, 23 passos e uma aprovação em cada uma das oito sondas. O roteiro da QA confirmou os dois replays de F2. Saídas em `/tmp/sdd-l9c-f2.POgUaI`."
---

# Handoff — EXEC — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

F2 faz a suíte reservar seu diretório de captura antes de consultar o Git.
A suíte posterior em série pode invalidar a captura enquanto a anterior ainda verifica a árvore.
Os dois replays do cenário da QA devolveram rc 1 e chamaram cada sensor uma vez.
A suíte integrada aprovou as oito sondas do checkpoint.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`.
- **Último commit de implementação** `68bccf0d`, reserva antecipada da captura no F2.
- **Working tree** com as alterações de F2 no índice durante a suíte. A árvore testada corresponde à do commit de implementação.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 533 s, 23 passos.
- **E2E** `E2E_CMD` vazio. As jornadas usam Bash e Git em fixtures.

## O que foi feito

- `0cfb81fd` — I1 reutiliza saídas individuais elegíveis. Na medição pareada do mesmo SHA, os dez Checks da L9a passaram a frio em 464 s e com reúso em 1 s. A suíte entre as duas levas durou 466 s. Quatro sensores evitaram uma nova execução.
- `4520c280` — I2 cobre quatro de quatro chapéus e sete de sete pontos de entrada. Os seis espelhos foram sincronizados pela instalação. Os controles em cópia rejeitaram a retirada da orientação, da referência e de cada exceção.
- `d7844c12` — I3 repete somente o passo que excede o prazo, com um aviso e no máximo duas tentativas. A recuperação paralela levou 4 s na fixture. O replay executou o sensor repetido uma vez e o vizinho zero vezes. A célula que esperava a testemunha parcial ficou vermelha. Em mutante, a primeira expiração continuou inconclusiva com rc 124.
- `f752474c` — Fecha I3 no checkpoint e registra as medições de base, vermelho e verde nas notas.

### Conserto após a QA

- `75c5a4a8` — F1 usa o diagnóstico do GNU timeout para comprovar a expiração. A CLI em fixture trata a saída 124 antes do prazo como falha comum em série, em paralelo e em mutante.
- `nice -n 10 bash tests/check-health.sh` com a regressão sobre a implementação de `29ebf417` deu rc 1 em 180 s. Série e paralelo fizeram duas tentativas e o mutante devolveu rc 124. A mesma sonda passou na suíte do conserto.
- Controles isolados em `/tmp/sdd-l9c-f1.9AuQHo/deadline-paths.log` deram rc 1 para saídas próprias 124 e 137 e rc 124 inconclusivo depois de SIGKILL por prazo. O testemunho isolado da entrada manteve o ambiente fixo.

### Consertos após a REVIEW r1

- `2bb0a4a1` — R1 serializa a troca do ponteiro e a invalidação da publicação anterior por checkout. Na fixture concorrente, a suíte anterior terminou com rc 0 e a posterior com rc 1. Os replays paralelo e a frio devolveram rc 1 e chamaram cada sensor uma vez.
- `c53dc75d` — R2 roda a suíte no checkout de origem e avalia os mesmos Checks em dois checkouts limpos de mesmo SHA e diretório comum do Git. A origem deu rc 0 sem novas chamadas. O segundo deu rc 1, chamou cada sensor uma vez e mostrou a falha programada de I1. I2 permaneceu verde.
- Na base `fb8cf799`, a suíte deu rc 0 e a contagem da aprovação de R2 foi zero. Na cópia com a chave de reúso baseada no diretório comum do Git, o segundo checkout deu rc 0 sem chamadas e a nova sonda reprovou.

### Redesenho após a REVIEW r2

- `88ca5fb9` — R3 substitui o mecanismo de R1. A suíte nova apaga as capturas anteriores antes de começar, e duas capturas juntas não respondem. O diff tira 22 linhas líquidas de três arquivos, com a sonda nova incluída. Os roteiros de falha da trava de `40-review-r2.md` perdem o alvo, porque a trava saiu. A QA deve repetir a jornada concorrente de `40-review-r1.md` e a captura dupla da sonda.

### Conserto após a QA de R3

- `68bccf0d` — F2 reserva a captura antes de invalidar as demais e de consultar o Git. A suíte em série invalida a captura anterior antes de rodar seus passos. Uma suíte paralela só publica na própria captura.
- No vermelho de TDD, com a regressão sobre a implementação de `6277f48e`, a sonda de R1 passou e a de F2 falhou. Em F2, o replay paralelo deu rc 0 e contagem `0 0`. O replay a frio deu rc 1 e contagem `1 1`.
- No conserto, as sondas de R1, R2, R3 e F2 passaram em execução focada. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` deu rc 0 no roteiro. Na fixture, a suíte anterior deu rc 0, a posterior em série deu rc 1 e ambos os replays deram rc 1, com uma chamada de cada sensor e I1 vermelho e I2 verde.
- A ADR 0039 registra a ordem da reserva, da invalidação e da consulta ao Git.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Oito Checks `done` com os commits dos incrementos. |
| `checkpoint-notas.md` | Tempos, controles e códigos registrados por incremento. |
| `tests/check-health.sh` | Sondas de reúso, concorrência, isolamento entre checkouts, repetição seletiva e saída 124 antes do prazo. |
| `tests/run-all.sh` | Reserva e invalidação de capturas e diagnóstico de expiração separado da saída do sensor. |
| `/tmp/sdd-l9c-f2.POgUaI/` | Vermelho de TDD, sondas focadas, roteiro da QA e suíte integrada de F2. |
| `/tmp/sdd-l9c-f1.9AuQHo/` | Vermelho de F1, replay da CLI, controles isolados e suíte do conserto. |
| `/tmp/sdd-l9c-r2.UmiZ2y/` | Suíte de base, replay da revisão, controles de R2 e suíte integrada. |
| `tests/check-hat.sh` | Sondas da orientação dos quatro chapéus e da admissão nos sete pontos. |
| `/tmp/sdd-l9c-i3.zijhaF/` | Saídas da base, da sonda vermelha, da sonda verde, da suíte integrada e dos três Checks. |

## Boot da próxima fase

Leia a seção F2 de `30-handoff-qa.md`. Na raiz, rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` se o roteiro estiver disponível. A sonda durável em `tests/check-health.sh` repete a mesma ordem com barreiras. Confira a suíte anterior verde, a posterior em série vermelha e os replays paralelo e a frio com rc 1, uma chamada por sensor, I1 vermelho e I2 verde.

No HEAD limpo, confira a suíte com `nice -n 10 bash tests/run-all.sh` e as oito células com `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md`. Espere `0 1` por célula. Revalide a concorrência de R1, a captura dupla de R3 e o reteste de F1 na seção F1 de `30-handoff-qa.md`.

## Pendências / Decisions for a Human

Nenhuma pendência funcional identificada na execução.

## Riscos e não-feitos

- A duração de uma falha persistente pode incluir dois prazos do mesmo passo. As duas tentativas ficam no log humano.
- A repetição e o veredito de mutante foram exercitados em fixtures. O catálogo completo ficou reservado ao fim da campanha.
- Falhas de remoção da captura anterior ficaram sem reteste em F2.
- A DOCS tem as atualizações de `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` e `KAIZEN_LOG.md` previstas no plano.

## Achados fora de escopo

Nenhum achado fora do escopo durante F1 ou F2.
