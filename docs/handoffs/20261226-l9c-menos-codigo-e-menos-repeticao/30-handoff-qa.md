---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b487-e96b-7af3-b2f4-fa821e7b7640
data: 2026-12-26 19:49
gate: 'Em `2ba98acee82694c36238ed1a4ca64e1520de37d2` limpo, `tests/run-all.sh` do runner deu rc 0, `suite green` e 23 passos (`.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-193713-40BFyw.log`). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deu rc 0 e oito Checks em `0 1`, com reúso de dois sensores. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-reuse.sh "$PWD"` deu rc 0, com zero novas chamadas no reúso válido. Os replays de R1, a captura dupla de R3 e o segundo checkout de R2 deram rc 1 e uma chamada por sensor. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` deu rc 0, com uma tentativa e rc 1 da CLI em série, em paralelo e em mutante. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` deu rc 0. Após a suíte posterior vermelha em série, os replays paralelo e a frio deram rc 1 e uma chamada por sensor, com I1 vermelho e I2 verde na fixture.'
qa_tested_head: 2ba98acee82694c36238ed1a4ca64e1520de37d2
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal retestadas após F2. A suíte do runner e os oito Checks passaram.
Após a suíte posterior vermelha em série, os replays de F2 deram rc 1, com uma chamada por sensor em cada modo.
O ciclo de QA encaminhou dois achados, F1 e F2, ambos corrigidos e retestados. Esta rodada teve zero novos achados, zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `2ba98acee82694c36238ed1a4ca64e1520de37d2` (`chore(missão): fecha F2 com o reteste da QA`).
- **Árvore de trabalho** limpa durante a avaliação.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 passos no log do runner.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram Bash e Git.

## O que foi feito

- `0cfb81fd` — I1. Na fixture, o replay a frio chamou cada sensor uma vez. O reúso elegível preservou o veredito com zero chamadas. Commit diferente, árvore suja e suíte vermelha chamaram ambos. A saída ausente chamou apenas o sensor afetado. Uma expectativa incorreta permaneceu vermelha com saída guardada. A medição pareada da execução está em `20-handoff-exec.md` (464 s a frio, 1 s com reúso, quatro sensores evitados).
- `4520c280` — I2. A aprovação do Check confirma quatro chapéus e sete pontos de entrada. Na leitura dos textos, falso verde, falha de segurança e perda de dados entram na primeira ocorrência. Um incidente admissível, contornado sem parada ou erro de veredito, fica registrado nas notas até reincidir. O passo escrito que faria outro projeto repetir trabalho entra na primeira ocorrência.
- `d7844c12` — I3. Na suíte do runner, o passo recuperado fez duas tentativas, emitiu um aviso e deixou o vizinho com uma chamada. O replay chamou apenas o sensor repetido. O mutante com expiração real seguiu inconclusivo.
- `75c5a4a8` — F1. Reteste em série, em paralelo e em mutante confirmou saída 124 própria, uma tentativa por modo, zero avisos e rc 1.
- `2bb0a4a1` e `88ca5fb9` — R1 e R3. Na corrida de R1, a captura anterior já existia quando a suíte posterior iniciou. A anterior deu rc 0, a posterior deu rc 1 e os replays deram rc 1 e uma chamada por sensor. Com duas capturas simultâneas, o replay de R3 também deu rc 1 e uma chamada por sensor.
- `c53dc75d` — R2. Com dois checkouts limpos de mesmo SHA, a origem reaproveitou a prova, com rc 0 e zero chamadas. O segundo revelou a falha programada, com rc 1 e uma chamada por sensor.
- `68bccf0d` — F2. A reserva da captura ocorre antes da consulta ao Git. A suíte posterior em série conseguiu invalidá-la enquanto a anterior ainda preparava a execução. Ambos os replays da fixture retornaram rc 1 e uma chamada por sensor.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Oito Checks em `done`, com F1 e F2 vinculados às reproduções abaixo. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-193713-40BFyw.log` | Suíte do runner no SHA avaliado, com os 23 passos e as oito aprovações do checkpoint. |
| `/tmp/sdd-l9c-qa-f2.Ivpa3q/checkpoint.log` | Oito Checks em `0 1` e dois sensores reaproveitados. |
| `/tmp/sdd-l9c-qa-f2.Ivpa3q/replay-reuse.log` | I1, R1, R2 e R3 com o produtor e o leitor reais sobre sensores controlados. |
| `/tmp/sdd-l9c-qa-f2.Ivpa3q/replay-f1.log` | Saída antecipada 124 nos três modos da CLI. |
| `/tmp/sdd-l9c-qa-f2.Ivpa3q/replay-f2.log` | Corrida entre as suítes e vereditos dos dois replays em F2. |

### F1 — Saída 124 antes do prazo tratada como estouro

**Jornada e entrada.** Rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` na raiz. A fixture executa `tests/run-all.sh` com prazo de 1 s para `template contract`. O stub de `check-templates.sh` dorme cerca de 0,5 s e sai por conta própria com 124 após a virada do segundo.

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, série e paralelo repetiram o passo e o mutante ficou inconclusivo com rc 124. O arredondamento em segundos inteiros indicava 1 s mesmo dentro do prazo.

**Esperado.** Uma tentativa, zero avisos ou diagnósticos de estouro e rc 1 nos três modos. A expiração real repete uma vez em modo normal e permanece inconclusiva com rc 124 em mutante.

**Reteste.** Em `2ba98acee82694c36238ed1a4ca64e1520de37d2`, o roteiro deu rc 0. Os três stubs registraram `self_exit=124` entre 0,501 s e 0,503 s. Em cada modo a CLI deu rc 1, com uma tentativa e zero avisos ou diagnósticos de estouro. O Check de F1 deu `0 1`.

### F2 — A suíte anterior publica depois da invalidação feita pela posterior em série

**Jornada e comando.** Rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` na raiz. O roteiro copia o produtor e o leitor reais e roda a sequência abaixo em uma fixture Git limpa, com dois Checks e contadores fora do checkout.

1. Rode uma suíte verde com `SDD_TEST_JOBS=3` para obter uma captura inicial no SHA limpo.
2. Inicie outra suíte paralela com sensores verdes. Pause sua primeira chamada a `git -C … status --porcelain` via um wrapper local de Git. Na implementação anterior, a suíte já havia removido a captura anterior e ainda não havia reservado a sua.
3. Inicie a suíte posterior com `SDD_TEST_JOBS=1`. Segure o stub de `check-templates.sh` quando ele entrar, depois da invalidação.
4. Solte a anterior e aguarde rc 0. Solte o stub posterior com saída 1 e aguarde rc 1 da suíte. Confirme que o checkout continua limpo no mesmo SHA.
5. Rode `bash tests/checkpoint-reader.sh --green checkpoint.md` com `SDD_TEST_JOBS=3` e em seguida com `SDD_TEST_JOBS=1`. Nos dois modos, `check-templates.sh` sai com 1 e `check-gates.sh` aprova. Conte as chamadas de cada sensor.

**Observado antes do conserto.** Em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, a anterior publicou a captura e ela sobrou após a falha da posterior. O replay paralelo deu rc 0, zero chamadas e reúso dos dois sensores. A frio, deu rc 1 e uma chamada de cada, com I1 vermelho (`1 0` diante de `0 1`) e I2 verde. O roteiro deu rc 1. R1 cobre a ordem em que a captura anterior já existe quando a posterior inicia. R3 cobre duas capturas simultâneas.

**Esperado.** Ambos os replays dão rc 1, com uma chamada de cada sensor, I1 vermelho e I2 verde.

**Reteste.** Em `2ba98acee82694c36238ed1a4ca64e1520de37d2`, com o conserto de `68bccf0d`, o roteiro deu rc 0. A suíte anterior deu rc 0 e sua captura estava ausente quando ela terminou. A posterior em série deu rc 1. O paralelo e o frio deram rc 1, com contagem `1 1` em cada modo, I1 em `1 0` e I2 verde. O Check de F2 deu `0 1` no checkpoint da missão.

F1 e F2 têm reprodução registrada neste handoff. O checkpoint vincula os dois consertos a estas seções.

## Boot da próxima fase

A REVIEW começa pelo delta de `68bccf0d` e pela seção F2 acima. Compare a ordem da reserva, da invalidação e da consulta ao Git em `tests/run-all.sh` com a [ADR 0039](../../adr/0039-reuse-green-suite-sensor-output.md). O roteiro `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` e a sonda durável `surface: a newer serial red suite invalidates an older run still preparing its capture` em `tests/check-health.sh` são os dois pontos de reprodução.

Leia [checkpoint.md](checkpoint.md) para comparar F2 com os controles de R1 e R3. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deve dar `0 1` por célula. O SHA registrado no gate é o da avaliação de QA, anterior ao commit deste handoff.

## Pendências / Decisions for a Human

Nenhuma decisão pendente.

## Riscos e não-feitos

- O limite registrado em R3 para falha do próprio `rm` da captura anterior ficou sem reteste nesta rodada.
- O catálogo completo de mutação segue reservado ao fim da campanha. A QA confirmou o modo mutante em fixture.

## Achados fora de escopo

Nenhum achado fora do escopo nesta rodada.
