---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b52b-4fea-75a0-947d-da3616bbd605
data: 2026-12-26 22:49
gate: 'No HEAD limpo `b5549094a382c6d94decedc02c0fce8a464f4cef`, `tests/run-all.sh` do runner deu rc 0 e `suite green` em 23 passos (`.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-223531-usfjJd.log`). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` retornou rc 0 e dez Checks em `0 1`, com reúso de dois sensores. Os comandos da seção Artefatos repetiram cinco jornadas em Bash e Git. O reúso elegível evitou novas chamadas. O passo que excedeu o prazo repetiu uma vez. Em F1, o sensor que saiu por conta própria com 124 fez uma tentativa nos três modos. Em F2 e R5, os replays paralelo e a frio deram rc 1 e uma chamada por sensor após a suíte serial vermelha. R5 passou com UID 1001 e UID 0 na fixture.'
qa_tested_head: b5549094a382c6d94decedc02c0fce8a464f4cef
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Cinco jornadas de terminal revalidadas após R5. Suíte do runner e dez Checks verdes.
Nesta rodada, zero achados novos, zero specs, zero novos consertos e zero decisões encaminhadas ao dono.
F1 e F2 passaram nos replays. R5 confirmou o recuo quando a listagem falha com a reserva criada, em UID 1001 e UID 0.
F3 segue como limite aceito. A REVIEW confere o delta de `b1409917`.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `b5549094a382c6d94decedc02c0fce8a464f4cef` (`docs(missão): devolve F2 a done e fecha R5`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 passos no log do runner.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A superfície exercitada foi a CLI.

## O que foi feito

- `0cfb81fd`, `2bb0a4a1`, `c53dc75d` e `88ca5fb9` — No reúso elegível, o replay deu rc 0 sem novas chamadas. Uma expectativa incorreta deu rc 1 mesmo com a saída guardada. Commit diferente, árvore suja e suíte vermelha chamaram os dois sensores. Com saída ausente, só o sensor afetado rodou. Na disputa de R1, na captura dupla de R3 e no segundo checkout de R2, os replays deram rc 1 e uma chamada por sensor. A medição pareada do EXEC registrou 464 s a frio, 1 s com reúso e quatro sensores evitados.
- `4520c280` — O Check aprovou quatro chapéus e sete pontos de entrada. A leitura das instruções confirmou os casos de admissão no [template](../../../templates/todo.md). Um falso verde entra na primeira ocorrência. Um incidente admissível, contornado e sem parada ou veredito incorreto, fica no histórico até reincidir. Uma instrução que fará outro projeto repetir trabalho entra na primeira ocorrência. Os dois itens da missão têm `RESOLVED by` em [TODO.md](../../../TODO.md).
- `d7844c12` — Com um estouro transitório, a suíte paralela deu rc 0 em 5 s, com duas tentativas, um aviso e uma chamada do vizinho. No replay, a expectativa que dependia da saída parcial deu rc 1. O sensor repetido rodou uma vez e o vizinho zero. Após falha comum, ambos voltaram a rodar. O log do runner confirma o rc 124 inconclusivo no mutante com estouro real.
- `75c5a4a8`, `68bccf0d`, `1100cfc7` e `b1409917` — Confirmações de F1, F2, R4 e R5 nas seções abaixo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Dez Checks em `done`. F1 e F2 remetem às reproduções abaixo. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-223531-usfjJd.log` | Suíte verde do runner no SHA avaliado e as dez sondas aprovadas. |
| `/tmp/sdd-l9c-qa-r5.a3IPmV/checkpoint.log` | As dez células em `0 1`, com reúso de `check-health.sh` e `check-hat.sh`. |
| `/tmp/sdd-l9c-qa-r5.a3IPmV/replay-fixture.sh` | Sondas extraídas de `tests/check-health.sh` no SHA avaliado. Cada execução cria uma fixture em Git e chama o produtor e o leitor reais. |
| `/tmp/sdd-l9c-qa-r5.a3IPmV/replay-f1.sh` | Reprodução anterior de F1 reaplicada aos scripts do SHA avaliado. |

Os comandos abaixo foram executados na raiz, com `qa_lab=/tmp/sdd-l9c-qa-r5.a3IPmV`. Todos os roteiros deram rc 0. Os valores dentro dos cenários incluem os vermelhos esperados da CLI.

| Jornada | Comando | Saída |
|---|---|---|
| Reúso, recuos, concorrência e isolamento | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" ""`, repetido com `race`, `twin` e `checkout` no último argumento | `reuso.log`, `race.log`, `twin.log`, `checkout.log` |
| Recuperação após estouro | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" retry` | `retry.log` |
| F1 | `TMPDIR="$qa_lab" nice -n 10 timeout -k 3 100 bash "$qa_lab/replay-f1.sh"` | `f1.log` |
| F2 | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" preparing` | `preparing.log` |
| R5 | `TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-fixture.sh" unreadable` e `TMPDIR="$qa_lab" unshare --map-root-user nice -n 10 bash "$qa_lab/replay-fixture.sh" unreadable` | `unreadable.log`, `unreadable-uid0.log` |

### F1 — Saída 124 antes do prazo tratada como estouro

**Jornada e entrada.** Execute o roteiro F1 da tabela. Ele chama `tests/run-all.sh` com prazo de 1 s para `template contract`. O stub de `check-templates.sh` dorme cerca de 0,5 s e sai por conta própria com 124 após a virada do segundo.

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, série e paralelo repetiram o passo. O mutante ficou inconclusivo com rc 124. O relógio em segundos inteiros já indicava 1 s antes do prazo real.

**Esperado e reteste.** Uma tentativa, zero avisos ou diagnósticos de estouro e rc 1 em série, em paralelo e em mutante. O roteiro confirmou os três resultados no SHA avaliado. As saídas próprias 124 ocorreram entre 0,501 s e 0,503 s. O Check de F1 deu `0 1`.

### F2 — A suíte anterior publica depois da invalidação feita pela posterior em série

**Jornada e entrada.** Execute o roteiro F2 da tabela. Uma suíte paralela verde publica no SHA limpo. Outra suíte paralela para na primeira chamada a `git -C … status --porcelain`. A suíte posterior, serial, chega ao sensor que vai falhar. A fixture libera a anterior, aguarda seu rc 0 e libera a posterior, que dá rc 1. No mesmo SHA limpo, roda `bash tests/checkpoint-reader.sh --green checkpoint.md` em paralelo e a frio. Um sensor falha e o vizinho aprova.

**Observado antes do conserto.** Em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, a anterior ainda preparava a captura ao começar a posterior. O replay paralelo usou a prova antiga e deu rc 0 com zero chamadas. A frio, deu rc 1 com uma chamada por sensor e marcou I1 vermelho e I2 verde.

**Esperado e reteste.** Os dois replays deram rc 1, com chamadas `1 1` em cada modo, I1 vermelho e I2 verde na fixture. O roteiro comprovou a falha programada na suíte posterior. A barreira da sonda usa 60 s com teto de 150 s por suíte em `b1409917`. O Check de F2 deu `0 1`.

### Reteste de R4 e R5 — Falha de listagem com reserva criada

Em `b1409917`, um `find` no PATH da fixture devolve rc 1 ao enumerar a pasta de capturas, que continua legível. A sonda exige a testemunha da recusa na saída do produtor. Em UID 1001 e UID 0, o controle elegível deu rc 0 sem chamadas. Após a suíte serial vermelha, os replays paralelo e a frio deram rc 1 e uma chamada de cada sensor, com a mesma saída das células e o arquivo alheio à captura preservado. O controle com listagem normal deu os mesmos vereditos após a suíte vermelha. R4 e R5 deram `0 1` no checkpoint.

A reprodução de R4 com falha de remoção está em [40-review-r4.md](40-review-r4.md), na seção “O que virou incremento”. Nesta rodada a jornada reexecutada usou a falha de listagem.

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

A REVIEW lê o achado 1 de [40-review-r4.md](40-review-r4.md) e o delta de `b1409917` em `tests/check-health.sh`. Confira a janela de F2 e a testemunha de R5, que exige a recusa do `find` com a pasta legível. Os comandos e logs acima trazem o controle elegível e os replays em UID 1001 e UID 0.
A decisão registrada para F3 continua valendo para interferência provocada à mão durante a execução, como mudança de permissão ou substituição de comando do sistema. Um defeito possível no uso normal segue a triagem da fase.

## Pendências / Decisions for a Human

Nenhuma pendente. A decisão sobre F3 está registrada na seção dele.

## Riscos e não-feitos

- F3 documenta a perda temporária de leitura e escrita entre a validação de `pool_kept` e o fim da suíte. A evidência da reprodução é da rodada anterior.
- O catálogo completo de mutação segue reservado ao fim da campanha. A QA confirmou os casos de prazo em fixtures e no log da suíte do runner.

## Achados fora de escopo

A abrangência da redação da ADR 0039 no modo mutante já consta de [TODO.md](../../../TODO.md), em “Comentário e registro”.
