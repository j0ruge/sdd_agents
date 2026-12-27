---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b556-7748-71d3-b95d-bb13df7493f3
data: 2026-12-26 23:36
gate: 'No HEAD limpo `2330d369599f88c36d57b530594bfac5323f5aac`, `tests/run-all.sh` do runner deu rc 0 e `suite green` em 23 passos (`.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-232324-hj0kGs.log`). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deu rc 0, dez Checks em `0 1` e dois sensores reaproveitados. Com `qa_lab=/tmp/sdd-l9c-qa-close.8ue3xH`, `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh"` com o argumento vazio e depois com `race`, `twin` e `checkout` confirmou o reúso sem novas chamadas e o recuo quando a prova perdeu validade. O argumento `retry` confirmou duas tentativas, um aviso e uma chamada do vizinho. O argumento `preparing` confirmou F2 com rc 1 e chamadas `1 1` nos replays paralelo e a frio. Com `unreadable`, o mesmo comando e `TMPDIR="$qa_lab" unshare --map-root-user nice -n 10 bash "$qa_lab/replay-fixture.sh" unreadable` confirmaram R5 em UID 1001 e UID 0, ambos com recuo após a suíte serial vermelha. `TMPDIR="$qa_lab" nice -n 10 timeout -k 3 100 bash "$qa_lab/replay-f1.sh"` confirmou F1 com rc 1, uma tentativa e zero avisos em série, paralelo e mutante.'
qa_tested_head: 2330d369599f88c36d57b530594bfac5323f5aac
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Cinco jornadas de terminal revalidadas em `2330d369`, com suíte do runner verde e dez Checks em `0 1`.
F1 e F2 passaram nos replays. R5 confirmou o recuo com falha de listagem em UID 1001 e UID 0.
Zero achados novos, zero specs, zero novos consertos e zero decisões encaminhadas ao dono.
F3 segue como limite aceito e mantém a reprodução registrada abaixo.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `2330d369599f88c36d57b530594bfac5323f5aac` (`docs(missão): fecha o checklist de drift da L9c`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → rc 0 e `suite green` em 23 passos no log do runner desse commit. QA usou essa execução como base e rodou os retestes isolados.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas exercitaram a CLI.

## O que foi feito

- `0cfb81fd`, `2bb0a4a1`, `c53dc75d` e `88ca5fb9` — O replay elegível deu rc 0 com chamadas `0 0`. Uma expectativa errada deu rc 1 com a mesma saída guardada. Commit diferente, árvore suja e suíte vermelha deram rc 1 com chamadas `1 1`. Com saída ausente, o replay deu rc 1 com chamadas `1 0`. Na disputa de R1, na captura dupla de R3 e no segundo checkout de R2, o replay deu rc 1 com chamadas `1 1`.
- `4520c280` — A sonda do runner aprovou quatro chapéus e sete pontos de entrada. A leitura dos textos confirmou a admissão na primeira ocorrência de falso verde e de passo escrito que voltará a cobrar trabalho. Um incidente admissível contornado, sem parada nem veredito errado, fica no histórico até reincidir. `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --anchors TODO.md` deram rc 0. `bash tests/check-todo.sh --resolved TODO.md` mostrou os dois itens da missão resolvidos por `4520c280` e `0cfb81fd`.
- `d7844c12` — Após o estouro transitório, a suíte da fixture deu rc 0 em 5 s, com duas tentativas, um aviso e uma chamada do vizinho. A célula que esperava saída parcial deu rc 1. Houve uma nova chamada do sensor repetido e zero do vizinho. Após falha comum, ambos voltaram a rodar. O log do runner confirma rc 124 inconclusivo no mutante com estouro real.
- `75c5a4a8`, `68bccf0d`, `1100cfc7` e `b1409917` — Retestes de F1, F2 e R4/R5 descritos abaixo. O registro de QA não tem bug aberto vinculado a F1 ou F2.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Dez Checks `done` com os commits dos incrementos e os vínculos a F1 e F2. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-232324-hj0kGs.log` | Suíte verde do runner no SHA avaliado, com uma aprovação por sonda dos dez Checks. |
| `/tmp/sdd-l9c-qa-close.8ue3xH/checkpoint.log` | Dez células em `0 1`, com reúso de `check-health.sh` e `check-hat.sh`. |
| `/tmp/sdd-l9c-qa-close.8ue3xH/replay-fixture.sh` e `/tmp/sdd-l9c-qa-close.8ue3xH/replay-f1.sh` | Roteiros de reteste com os scripts do SHA avaliado copiados para fixtures temporárias. |

Na raiz, com `qa_lab=/tmp/sdd-l9c-qa-close.8ue3xH`, os comandos a seguir deram rc 0 no roteiro. Os códigos na coluna de saída descrevem os comandos da CLI exercitados dentro das fixtures.

| Jornada | Comando | Saída |
|---|---|---|
| Reúso, recuos, concorrência e isolamento | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" ""`, repetido com `race`, `twin` e `checkout` no último argumento | `reuso.log`, `race.log`, `twin.log`, `checkout.log` |
| Recuperação após estouro | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" retry` | `retry.log` |
| F1 | `TMPDIR="$qa_lab" nice -n 10 timeout -k 3 100 bash "$qa_lab/replay-f1.sh"` | `f1.log` |
| F2 | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" preparing` | `preparing.log` |
| R4/R5 | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" unreadable` e `TMPDIR="$qa_lab" unshare --map-root-user nice -n 10 bash "$qa_lab/replay-fixture.sh" unreadable` | `unreadable.log`, `unreadable-uid0.log` |

### F1 — Saída 124 antes do prazo tratada como estouro

**Jornada e entrada.** O roteiro F1 da tabela chama `tests/run-all.sh` com prazo de 1 s para `template contract`. O stub de `check-templates.sh` dorme cerca de 0,5 s e sai por conta própria com 124 após a virada do segundo.

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, série e paralelo repetiram o passo. O mutante ficou inconclusivo com rc 124. O relógio em segundos inteiros já indicava 1 s antes do prazo real.

**Esperado e reteste.** Uma tentativa, zero avisos ou diagnósticos de estouro e rc 1 em série, em paralelo e em mutante. O roteiro confirmou os três resultados em `2330d369`. As saídas próprias 124 ocorreram entre 0,502 s e 0,503 s, arredondados ao milésimo. O Check de F1 deu `0 1`.

### F2 — A suíte anterior publica depois da invalidação feita pela posterior em série

**Jornada e entrada.** O roteiro F2 da tabela começa com uma suíte paralela verde que publica no SHA limpo. Outra suíte paralela para na primeira chamada a `git -C … status --porcelain`. A suíte posterior, serial, chega ao sensor que vai falhar. A fixture libera a anterior, aguarda seu rc 0 e libera a posterior, que dá rc 1. No mesmo SHA limpo, roda `bash tests/checkpoint-reader.sh --green checkpoint.md` em paralelo e a frio. Um sensor falha e o vizinho aprova.

**Observado antes do conserto.** Em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, a anterior ainda preparava a captura ao começar a posterior. O replay paralelo usou a prova antiga e deu rc 0 com zero chamadas. A frio, deu rc 1 com uma chamada por sensor, I1 vermelho e I2 verde.

**Esperado e reteste.** Os dois replays deram rc 1 com chamadas `1 1` em `2330d369`. I1 ficou vermelho e I2 verde na fixture. O roteiro confirmou a falha programada na suíte posterior. A barreira de `b1409917` usa 60 s, com teto de 150 s por suíte. O Check de F2 deu `0 1`.

### Reteste de R4 e R5 — Falha de listagem com reserva criada

A fixture inclui o controle íntegro e a recusa de listagem em `find`, com a pasta legível. Em UID 1001 e UID 0, o controle elegível deu rc 0 e chamadas `0 0`. Após a suíte serial vermelha, os replays paralelo e a frio deram rc 1 e chamadas `1 1` em ambos os cenários. A sonda verificou a testemunha da recusa, a mesma saída das células nos dois replays e a preservação do arquivo alheio à captura. Os Checks de R4 e R5 deram `0 1`.

A reprodução de R4 com falha de remoção está na seção “O que virou incremento” da [40-review-r4.md](40-review-r4.md).

### F3 — A reserva e a invalidação falham na mesma suíte

**Jornada e comando.** Na raiz, rode os comandos abaixo. O roteiro é o de R4 com modo `100` em vez de `300` na pasta de captura.

```bash
qa_lab=/tmp/sdd-l9c-qa-r4.C0TWs2
DENY_OPEN=0 TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-sem-reserva.sh"
DENY_OPEN=1 TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-sem-reserva.sh"
```

Para recriar o roteiro a partir do de R4, aplique `sed 's/chmod 300 "\$REVIEW_KEEP"/chmod 100 "$REVIEW_KEEP"/' /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh` e grave a saída em `replay-sem-reserva.sh` num diretório criado com `mktemp -d`. A reprodução usa os scripts reais em um Git limpo. Uma suíte paralela verde com `SDD_TEST_JOBS=3` publica a captura inicial. Na suíte seguinte, com `SDD_TEST_JOBS=1`, o wrapper de `mkdir` muda a pasta para modo `100` após a validação de `pool_kept`, impedindo criação de entradas e listagem. O stub de `check-templates.sh` restaura o modo `700` durante a suíte e sai com rc 1. No mesmo SHA limpo, o roteiro roda `bash tests/checkpoint-reader.sh --green checkpoint.md` primeiro com `SDD_TEST_JOBS=3`, depois com `SDD_TEST_JOBS=1`.

**Observado.** No controle íntegro, a suíte serial deu rc 1, a captura anterior foi removida e ambos os replays deram rc 1 com uma chamada do sensor em falha. Com modo `100`, o log da suíte serial registra `Permission denied` de `mktemp` e `find`. A suíte deu rc 1 e restou apenas a captura verde anterior, com o mesmo marcador. O replay paralelo deu rc 0, I1 em `0 1` e zero chamadas do sensor em falha. A frio, rc 1, I1 em `1 0` e uma chamada. I2 aprovou nos dois. O roteiro deu rc 0 por concluir a medição. Os mesmos resultados apareceram nas duas execuções do cenário.

**Causa.** Em [tests/run-all.sh](../../../tests/run-all.sh#L555), a falha de `mktemp` deixa `capture` vazia. Quando `find` também falha, o ramo de R4 deixa de publicar, mas já não há uma reserva para tornar a captura antiga inelegível. Restaurada a permissão, o leitor encontra a captura antiga como única no mesmo SHA.

**Esperado.** Após a suíte serial vermelha, os replays paralelo e a frio executam o sensor em falha uma vez e dão rc 1, com I1 em `1 0` e I2 verde. O controle elegível anterior continua com rc 0 e zero novas chamadas.

**Decisão do dono.** O commit `beb13467` registra F3 como limite aceito e retira a linha do checkpoint. Para ocorrer, um processo do mesmo usuário precisa tirar leitura e escrita da pasta privada depois da validação de `pool_kept` e devolver o modo `700` antes do fim da mesma suíte. Uma permissão que continue errada é recusada por `pool_kept`, na escrita e na leitura.

## Boot da próxima fase

A REVIEW pode partir das seções F1, F2 e R4/R5 e da rodada que aprovou R5. Os scripts de suíte, pool e sondas são iguais aos do fechamento em `b5549094`. Esta revalidação usou `2330d369` com a documentação da missão já integrada. Para conferir os dez valores, use o comando `--green` do gate e os logs da tabela. Para publicação, preserve a decisão do dono sobre F3 e cite a medição pareada do EXEC registrada no [KAIZEN_LOG.md](../../../KAIZEN_LOG.md). A rodada da correção está em [40-review-r5.md](40-review-r5.md).

## Pendências / Decisions for a Human

Nenhuma decisão pendente. A decisão tomada sobre F3 consta na seção dele.

## Riscos e não-feitos

- F3 continua delimitado à perda temporária de leitura e escrita durante a suíte. A reprodução registrada é da rodada anterior.
- O catálogo completo de mutação fica para o fim da campanha. A QA conferiu os casos de prazo em fixture e pelo log do runner.

## Achados fora de escopo

Nenhum achado novo. A redação da ADR 0039 sobre mutantes consta em “Comentário e registro” com `RESOLVED by 1d6bbb6e`. [TODO.md](../../../TODO.md)
