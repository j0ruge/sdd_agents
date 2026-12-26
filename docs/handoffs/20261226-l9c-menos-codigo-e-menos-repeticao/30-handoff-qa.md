---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b4b3-7052-7e21-be48-0695a96f9da3
data: 2026-12-26 20:38
gate: 'No SHA limpo `23d2733204c91ed7567caea2e0d6b22ccdd63f45`, `tests/run-all.sh` do runner deu rc 0, `suite green` e 23 passos (`.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-202412-CmjoPO.log`). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deu rc 0 e nove Checks em `0 1`, com reúso de dois sensores. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-reuse.sh "$PWD"` deu rc 0. Reúso elegível sem novas chamadas. Concorrência de R1, captura dupla de R3 e segundo checkout de R2 deram rc 1 e uma chamada por sensor nos respectivos replays. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` deu rc 0, com uma tentativa, zero avisos e rc 1 da CLI em série, em paralelo e em mutante. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` deu rc 0. Os dois replays após a suíte serial vermelha deram rc 1 e uma chamada por sensor. `DENY_OPEN=0 nice -n 10 bash /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh`, `DENY_OPEN=1 nice -n 10 bash /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh` e `DENY_OPEN=1 FAIL_DELETE_ONLY=1 nice -n 10 bash /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh` deram rc 0 nos roteiros. Nos três casos, suíte serial e ambos os replays deram rc 1, com uma chamada do sensor em falha por replay. `DENY_OPEN=1 TMPDIR=/tmp/sdd-l9c-qa-r4.C0TWs2 nice -n 10 bash /tmp/sdd-l9c-qa-r4.C0TWs2/replay-sem-reserva.sh` deu rc 0 no roteiro e reproduziu F3 em duas tentativas. A suíte serial deu rc 1, o replay paralelo aprovou com rc 0 e zero chamadas do sensor em falha, e a frio deu rc 1 com uma chamada. `DENY_OPEN=0 TMPDIR=/tmp/sdd-l9c-qa-r4.C0TWs2 nice -n 10 bash /tmp/sdd-l9c-qa-r4.C0TWs2/replay-sem-reserva.sh` deu rc 0 no roteiro e rc 1 com uma chamada em cada replay. F3 é limite registrado por decisão do dono, sem incremento.'
qa_tested_head: 23d2733204c91ed7567caea2e0d6b22ccdd63f45
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Cinco jornadas de terminal avaliadas após R4. A suíte do runner e os nove Checks existentes passaram.
R4 preservou os vereditos no controle íntegro, na falha de listagem com reserva e na falha de remoção com reserva.
Quando a reserva também falha, o replay paralelo aprova com prova antiga. Esse caso, `F3`, virou limite registrado por decisão do dono (2026-12-26 20:10) e não abre incremento.
A decisão vale para todo caso do reúso da suíte que só existe provocado à mão. Falha possível no uso normal continua abrindo conserto.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `23d2733204c91ed7567caea2e0d6b22ccdd63f45` (`chore(missão): fecha R4 e encaminha o reteste à QA`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 passos no log do runner.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram Bash e Git em fixtures.

## O que foi feito

- `0cfb81fd` — No reúso elegível houve zero novas chamadas e o mesmo veredito a frio. Uma expectativa incorreta permaneceu vermelha com a saída guardada. Commit diferente, árvore suja e suíte vermelha executaram os dois sensores. Com uma saída ausente, apenas o sensor afetado rodou. A medição pareada da execução registrou 464 s a frio, 1 s com reúso e quatro sensores evitados.
- `4520c280` — O Check aprovou quatro chapéus e sete pontos de entrada. A leitura das instruções confirmou as exceções para falso verde, segurança e perda de dados, o tratamento do incidente admissível contornado e a primeira ocorrência do passo escrito que faria outro projeto repetir trabalho.
- `d7844c12` — Na suíte do runner, o passo recuperado no paralelo fez duas tentativas e emitiu um aviso. O vizinho teve uma chamada. No replay, apenas o sensor repetido rodou, e uma expectativa baseada na saída parcial ficou vermelha. O mutante com expiração real seguiu inconclusivo.
- `75c5a4a8` e `68bccf0d` — F1 passou nos três modos. Em F2, a suíte serial posterior invalidou a prova ainda em preparação. Os dois replays devolveram rc 1 e executaram ambos os sensores.
- `2bb0a4a1`, `c53dc75d` e `88ca5fb9` — A corrida de R1, a captura dupla de R3 e o replay no segundo checkout em R2 deram rc 1 com uma chamada de cada sensor. O checkout de origem de R2 reaproveitou a prova com rc 0 e zero chamadas.
- `1100cfc7` — R4 passou no controle íntegro e nos recuos com reserva. O caso em que a própria reserva falha está reproduzido na seção F3.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Nove Checks em `done`. As linhas F1 e F2 apontam para as reproduções abaixo. F3 não tem linha, por decisão do dono. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-202412-CmjoPO.log` | Suíte do runner no SHA avaliado, com 23 passos e as nove aprovações. |
| `/tmp/sdd-l9c-qa-r4.C0TWs2/checkpoint.log` | Nove Checks em `0 1`, com dois sensores reaproveitados. |
| `/tmp/sdd-l9c-qa-r4.C0TWs2/reuso.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/f1.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/f2.log` | Replays de reúso, concorrência, captura dupla, isolamento, saída antecipada 124 e invalidação antes da consulta ao Git. |
| `/tmp/sdd-l9c-qa-r4.C0TWs2/r4-legivel.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/r4-sem-leitura.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/r4-falha-rm.log` | Os três cenários de R4, com vereditos e chamadas após a suíte serial vermelha. |
| `/tmp/sdd-l9c-qa-r4.C0TWs2/f3.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/f3-confirmacao-0.log`, `/tmp/sdd-l9c-qa-r4.C0TWs2/f3-confirmacao-1.log` | Reprodução repetida de F3, com o controle íntegro e a pasta da fixture identificada na primeira linha. |

### F1 — Saída 124 antes do prazo tratada como estouro

**Jornada e entrada.** Rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` na raiz. A fixture executa `tests/run-all.sh` com prazo de 1 s para `template contract`. O stub de `check-templates.sh` dorme cerca de 0,5 s e sai por conta própria com 124 após a virada do segundo.

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, série e paralelo repetiram o passo e o mutante ficou inconclusivo com rc 124. O arredondamento em segundos inteiros indicava 1 s mesmo dentro do prazo.

**Esperado.** Uma tentativa, zero avisos ou diagnósticos de estouro e rc 1 nos três modos. A expiração real repete uma vez em modo normal e permanece inconclusiva com rc 124 em mutante.

**Reteste.** No SHA avaliado, o roteiro deu rc 0. Os três stubs registraram `self_exit=124` entre 0,501 s e 0,503 s. Em cada modo, a CLI deu rc 1, com uma tentativa e nenhum aviso ou diagnóstico de estouro. O Check de F1 deu `0 1`.

### F2 — A suíte anterior publica depois da invalidação feita pela posterior em série

**Jornada e comando.** Rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` na raiz. O roteiro copia o produtor e o leitor reais e roda a sequência abaixo em uma fixture Git limpa, com dois Checks e contadores fora do checkout.

1. Rode uma suíte verde com `SDD_TEST_JOBS=3` para obter uma captura inicial no SHA limpo.
2. Inicie outra suíte paralela com sensores verdes. Pause sua primeira chamada a `git -C … status --porcelain` via um wrapper local de Git. Na implementação anterior, a suíte já havia removido a captura anterior e ainda não havia reservado a sua.
3. Inicie a suíte posterior com `SDD_TEST_JOBS=1`. Segure o stub de `check-templates.sh` quando ele entrar, depois da invalidação.
4. Solte a anterior e aguarde rc 0. Solte o stub posterior com saída 1 e aguarde rc 1 da suíte. Confirme que o checkout continua limpo no mesmo SHA.
5. Rode `bash tests/checkpoint-reader.sh --green checkpoint.md` com `SDD_TEST_JOBS=3` e em seguida com `SDD_TEST_JOBS=1`. Nos dois modos, `check-templates.sh` sai com 1 e `check-gates.sh` aprova. Conte as chamadas de cada sensor.

**Observado antes do conserto.** Em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, a anterior publicou a captura e ela sobrou após a falha da posterior. O replay paralelo deu rc 0, zero chamadas e reúso dos dois sensores. A frio, deu rc 1 e uma chamada de cada, com I1 vermelho (`1 0` diante de `0 1`) e I2 verde. O roteiro deu rc 1. R1 cobre a ordem em que a captura anterior já existe quando a posterior inicia. R3 cobre duas capturas simultâneas.

**Esperado.** Ambos os replays dão rc 1, com uma chamada de cada sensor, I1 vermelho e I2 verde.

**Reteste.** No SHA avaliado, o roteiro deu rc 0. A suíte anterior deu rc 0 e sua captura estava ausente quando ela terminou. A posterior em série deu rc 1. O paralelo e o frio deram rc 1, com contagem `1 1` em cada modo. I1 imprimiu `1 0` e I2 aprovou na fixture. O Check de F2 deu `0 1`.

### Reteste de R4 — A reserva existe quando a invalidação falha

| Condição durante a suíte serial vermelha | Capturas após a suíte | Replay paralelo | Replay a frio |
|---|---|---|---|
| Leitura normal (`DENY_OPEN=0`) | Zero após remoção bem-sucedida. | rc 1, uma chamada do sensor em falha. | rc 1, uma chamada do sensor em falha. |
| Pasta no modo `300` (`DENY_OPEN=1`) | Duas. A reserva foi criada e a listagem foi recusada. | rc 1, uma chamada do sensor em falha. | rc 1, uma chamada do sensor em falha. |
| Pasta legível e captura anterior no modo `500` (`FAIL_DELETE_ONLY=1`) | Duas. A reserva foi criada e a remoção retornou 1. | rc 1, uma chamada do sensor em falha. | rc 1, uma chamada do sensor em falha. |

Nos três casos, a suíte em série deu rc 1, I1 da fixture imprimiu `1 0` e I2 aprovou em ambos os replays. No log do runner, a sonda durável de R4 confirma também uma chamada do vizinho a cada replay depois da suíte vermelha e zero chamadas dos dois no controle elegível. O Check de R4 deu `0 1`.

### F3 — A reserva e a invalidação falham na mesma suíte

**Jornada e comando.** Na raiz, rode os comandos abaixo. O roteiro é o de R4 com modo `100` em vez de `300` na pasta de captura.

```bash
qa_lab=/tmp/sdd-l9c-qa-r4.C0TWs2
DENY_OPEN=0 TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-sem-reserva.sh"
DENY_OPEN=1 TMPDIR="$qa_lab" nice -n 10 bash "$qa_lab/replay-sem-reserva.sh"
```

Para recriar o roteiro a partir do de R4, aplique `sed 's/chmod 300 "\$REVIEW_KEEP"/chmod 100 "$REVIEW_KEEP"/' /tmp/sdd-l9c-r4.aORyFV/replay-modo.sh` e grave a saída em `replay-sem-reserva.sh` num diretório criado com `mktemp -d`. A reprodução usa os scripts reais em um Git limpo. Uma suíte paralela verde com `SDD_TEST_JOBS=3` publica a captura inicial. Na suíte seguinte, com `SDD_TEST_JOBS=1`, o wrapper de `mkdir` muda a pasta para modo `100` após a validação de `pool_kept`, impedindo criação de entradas e listagem. O stub de `check-templates.sh` restaura o modo `700` durante a suíte e sai com rc 1. No mesmo SHA limpo, o roteiro roda `bash tests/checkpoint-reader.sh --green checkpoint.md` primeiro com `SDD_TEST_JOBS=3`, depois com `SDD_TEST_JOBS=1`.

A fixture durável de R4 em [tests/check-health.sh](../../../tests/check-health.sh#L2390) tem as mesmas etapas. Em uma cópia descartável, trocar `chmod 300` por `chmod 100` no wrapper de `mkdir` exercita F3 com os contadores dos dois sensores.

**Observado.** No controle íntegro, a suíte serial deu rc 1, a captura anterior foi removida e ambos os replays deram rc 1 com uma chamada do sensor em falha. Com modo `100`, o log da suíte serial registra `Permission denied` de `mktemp` e `find`. A suíte deu rc 1 e restou apenas a captura verde anterior, com o mesmo marcador. O replay paralelo deu rc 0, I1 em `0 1` e zero chamadas do sensor em falha. A frio, rc 1, I1 em `1 0` e uma chamada. I2 aprovou nos dois. O roteiro deu rc 0 por concluir a medição. Os mesmos resultados apareceram nas duas execuções do cenário.

**Causa.** Em [tests/run-all.sh](../../../tests/run-all.sh#L555), a falha de `mktemp` deixa `capture` vazia. Quando `find` também falha, o ramo de R4 deixa de publicar, mas já não há uma reserva para tornar a captura antiga inelegível. Restaurada a permissão, o leitor encontra a captura antiga como única no mesmo SHA.

**Esperado.** Após a suíte serial vermelha, os replays paralelo e a frio executam o sensor em falha uma vez e dão rc 1, com I1 em `1 0` e I2 verde. O controle elegível anterior continua com rc 0 e zero novas chamadas. 

**Decisão do dono (2026-12-26 20:10, gravada em 2026-12-26 20:48).** Limite registrado, sem conserto. Para ocorrer, um processo do mesmo usuário precisa tirar leitura e escrita da pasta privada depois da validação de `pool_kept` e devolver o modo `700` antes do fim da mesma suíte. Uma permissão que continue errada é recusada por `pool_kept`, na escrita e na leitura.

## Boot da próxima fase

A REVIEW lê o delta desde `40-review-r3.md`: o conserto `1100cfc7` (R4), a fixture dele em `tests/check-health.sh` e esta decisão. Os nove Checks estão em `done`.

O dono decidiu que caso do reúso da suíte que só existe provocado à mão vira limite registrado: permissão trocada no meio da suíte, suíte pausada por wrapper, comando do sistema trocado. A rodada que achar outro o descreve em uma linha, sem incremento e sem baixar a nota. Falha possível no uso normal, falha de segurança ou perda de dados segue a régua de sempre.

## Pendências / Decisions for a Human

Nenhuma pendente. A decisão sobre F3 está registrada na seção dele.

## Riscos e não-feitos

- A evidência de F3 cobre a perda temporária de leitura e escrita depois da validação de `pool_kept`.
- O catálogo completo de mutação segue reservado ao fim da campanha. A QA confirmou os comportamentos pertinentes ao prazo em fixtures e no log da suíte do runner.

## Achados fora de escopo

A abrangência da redação da ADR 0039 no modo mutante já foi registrada pela REVIEW em [TODO.md](../../../TODO.md), seção Comentário e registro.
