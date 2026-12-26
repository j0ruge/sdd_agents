---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: EXEC
status: done
sessao: 01a2b49b-9124-7693-a8be-dc1a7b7c6ee2
data: 2026-12-26 20:24
gate: "`nice -n 10 bash tests/run-all.sh` na árvore `2c0dcd9a22fae313292efbcc4df2277fc4a346ca` do commit `1100cfc7f8f78919100656ed55edee09e8f959c9`, rc 0 em 496 s, `suite green`, 23 passos e uma aprovação em cada uma das nove sondas. O roteiro da REVIEW confirmou a paridade após suíte vermelha em série. Saídas em `/tmp/sdd-l9c-r4.aORyFV`."
---

# Handoff — EXEC — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

R4 mantém a reserva quando a listagem falha. A captura anterior perde a elegibilidade.
Com a pasta legível ou temporariamente sem leitura, a suíte posterior em série ficou vermelha.
Os replays paralelo e a frio deram rc 1 e executaram os sensores. O controle elegível manteve o reúso.
A suíte integrada aprovou as nove sondas do checkpoint.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`.
- **Último commit de implementação** `1100cfc7`, recuo após falha de invalidação no R4.
- **Working tree** com as alterações de R4 no índice durante a suíte. A árvore testada corresponde à do commit de implementação.
- **Suíte** `nice -n 10 bash tests/run-all.sh` → `suite green`, rc 0 em 496 s, 23 passos.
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

### Conserto após a REVIEW r3

- `1100cfc7` — R4 passa a usar o código de saída de `find` e da remoção das capturas anteriores. Uma falha preserva a reserva sem publicá-la. Quando a leitura volta, duas capturas continuam inelegíveis.
- A base `e5ca81bc` passou em 480 s. Com a sonda nova sobre essa implementação, a suíte serial ficou vermelha nos dois cenários. Sem leitura durante a invalidação, o replay paralelo deu rc 0 com chamadas `0 0` e o replay a frio deu rc 1 com chamadas `1 1`.
- Com a correção, ambos os replays deram rc 1 e chamadas `1 1` nos dois cenários da sonda. I1 ficou vermelho e I2 verde. Antes da falha, o controle elegível deu rc 0 e chamadas `0 0`. O roteiro da REVIEW confirmou rc 1 e uma chamada do sensor em falha em cada replay.
- As sabotagens em cópia derrubaram a sonda ao apagar a própria reserva, ignorar falha de listagem, ampliar a remoção além das capturas ou repor o laço anterior. O controle íntegro passou antes e depois, sob os mesmos limites.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Nove Checks `done` com os commits dos incrementos. |
| `checkpoint-notas.md` | Tempos, controles e códigos registrados por incremento. |
| `tests/check-health.sh` | Sondas de reúso, concorrência, isolamento entre checkouts, repetição seletiva, saída 124 antes do prazo e recuo após falha de listagem. |
| `tests/run-all.sh` | Reserva e invalidação de capturas e diagnóstico de expiração separado da saída do sensor. |
| `/tmp/sdd-l9c-r4.aORyFV/` | Base, vermelho de TDD, replays da REVIEW, sabotagens e suíte integrada de R4. |
| `/tmp/sdd-l9c-f2.POgUaI/` | Vermelho de TDD, sondas focadas, roteiro da QA e suíte integrada de F2. |
| `/tmp/sdd-l9c-f1.9AuQHo/` | Vermelho de F1, replay da CLI, controles isolados e suíte do conserto. |
| `/tmp/sdd-l9c-r2.UmiZ2y/` | Suíte de base, replay da revisão, controles de R2 e suíte integrada. |
| `tests/check-hat.sh` | Sondas da orientação dos quatro chapéus e da admissão nos sete pontos. |
| `/tmp/sdd-l9c-i3.zijhaF/` | Saídas da base, da sonda vermelha, da sonda verde, da suíte integrada e dos três Checks. |

## Boot da próxima fase

Leia o achado 1 de `40-review-r3.md`. Na raiz, rode `DENY_OPEN=1 nice -n 10 bash /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh` e repita com `DENY_OPEN=0` se o roteiro estiver disponível. Nos dois controles, espere suíte serial rc 1, replay paralelo e a frio rc 1 e uma chamada do sensor em falha, com I1 vermelho e I2 verde. A sonda durável de R4 em `tests/check-health.sh` também conta o vizinho e exige reúso na execução elegível anterior.

No HEAD limpo, rode `nice -n 10 bash tests/run-all.sh` e `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md`. Espere `0 1` por célula. Revalide a concorrência de R1 e F2, o isolamento de R2, a captura dupla de R3 e o 124 precoce de F1.

## Pendências / Decisions for a Human

Nenhuma pendência funcional identificada na execução.

## Riscos e não-feitos

- A duração de uma falha persistente pode incluir dois prazos do mesmo passo. As duas tentativas ficam no log humano.
- A repetição e o veredito de mutante foram exercitados em fixtures. O catálogo completo ficou reservado ao fim da campanha.
- A sonda R4 reproduz a recusa de leitura com reserva bem-sucedida. A evidência cobre esse cenário e o controle com acesso normal.
- A DOCS tem as atualizações de `docs/failure-modes.md`, `docs/pipeline.md`, `CLAUDE.md` e `KAIZEN_LOG.md` previstas no plano.

## Achados fora de escopo

O escopo da regra de invalidação em modo mutante foi registrado pela REVIEW em `TODO.md`, seção Comentário e registro.
