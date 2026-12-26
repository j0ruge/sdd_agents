---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
fase: QA
status: done
sessao: 01a2b464-f2b1-7463-a676-8c493ac80b36
data: 2026-12-26 19:12
gate: 'Em 68d7649e0322b6d7b4a19e3e347e7630cc48b5c0 limpo, `tests/run-all.sh` do runner deu rc 0, `suite green` e 23 passos (.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-185905-82O36r.log). `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/checkpoint.md` deu rc 0, sete Checks em `0 1` e reúso de dois sensores. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-reuse.sh "$PWD"` deu rc 0. No reúso válido, zero novas chamadas. Os replays paralelo e a frio em R1, a captura dupla de R3 e o segundo checkout de R2 deram rc 1 com uma chamada de cada sensor. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` deu rc 0, com uma tentativa e rc 1 da CLI em cada modo. `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` deu rc 1. Após uma suíte posterior vermelha em série, o replay paralelo deu rc 0 sem chamadas e o replay a frio deu rc 1 com uma chamada de cada sensor. F2 segue pending.'
qa_tested_head: 68d7649e0322b6d7b4a19e3e347e7630cc48b5c0
---

# Handoff — QA — Menos código e menos repetição

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Quatro jornadas de terminal reexecutadas após R3. A suíte do runner e os sete Checks existentes passaram.
O replay paralelo aprovou com a captura da suíte anterior depois de uma suíte posterior vermelha em série. O achado virou `F2`.
O reteste de `F1` passou em série, em paralelo e em mutante. Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/l9c-menos-codigo-e-menos-repeticao`, sem upstream configurado.
- **Último commit avaliado** `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, que registra o encerramento de R3.
- **Árvore de trabalho** limpa antes das medições e da escrita do handoff. O diff de entrada não trouxe `.bak` nem mutante aplicado.
- **Suíte** `tests/run-all.sh` do runner deu rc 0 e `suite green` em 23 passos. Log em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-185905-82O36r.log`.
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas usaram Bash e Git.

## O que foi feito

- `0cfb81fd` — I1. No reteste, o replay a frio chamou cada sensor uma vez e o elegível chamou zero, com o mesmo veredito. Commit diferente, árvore suja e suíte vermelha voltaram a chamar ambos. A saída individual ausente voltou a chamar só o sensor afetado. Uma expectativa incorreta continuou vermelha com saída guardada. Na medição pareada da execução, registrada no handoff de EXEC, os dez Checks passaram em 464 s a frio e 1 s com reúso, com quatro sensores evitados.
- `4520c280` — I2. A sonda confirmou quatro chapéus e sete pontos de entrada. A regra comum admite falso verde, falha de segurança e perda de dados na primeira ocorrência. Um incidente admissível contornado sem parada ou veredito errado fica nas notas até reincidir. Entra desde a primeira ocorrência o passo escrito que voltaria a cobrar trabalho de outro projeto.
- `d7844c12` — I3. Na suíte do runner, a recuperação paralela deu rc 0, duas tentativas, um aviso e uma chamada do vizinho. No replay, rodou só o sensor repetido. Após uma falha comum, ambos voltaram a rodar. Em mutante, a expiração real seguiu inconclusiva com rc 124.
- `75c5a4a8` — F1. Reteste independente confirmou uma tentativa em série, em paralelo e em mutante. A reprodução foi registrada neste handoff e vinculada no checkpoint. Nenhum BUG do registro está vinculado a F1.
- `2bb0a4a1` e `88ca5fb9` — R1 e R3. No cenário original, a suíte anterior verde já tinha criado a captura quando a posterior começou. A posterior eliminou essa captura e terminou vermelha. Tanto o replay paralelo quanto o frio deram rc 1 e chamaram cada sensor uma vez. Na variante com duas capturas, o replay deu rc 1 e chamou cada sensor uma vez.
- `c53dc75d` — R2. Para dois checkouts limpos do mesmo SHA, a origem deu rc 0 sem novas chamadas. O segundo executou cada sensor uma vez e deu rc 1 ao revelar a falha programada.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Sete Checks em `done` e F2 em `pending`, vinculado à reprodução abaixo. |
| `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/gate-exec-test-20261226-185905-82O36r.log` | Suíte do runner no SHA avaliado, com as sete aprovações do checkpoint. |
| `/tmp/sdd-l9c-qa-close.c06kDx/checkpoint.log` | Replay dos sete Checks no SHA limpo, antes de registrar F2. |
| `/tmp/sdd-l9c-qa-close.c06kDx/replay-reuse.log` | Retestes de I1, R1, R2 e R3, com produtor e leitor reais sobre os stubs da suíte. |
| `/tmp/sdd-l9c-qa-close.c06kDx/replay-f1.log` | Reteste de F1 nos três modos da CLI. |
| `/tmp/sdd-l9c-qa-close.c06kDx/replay-f2.log` | Falso verde e controle a frio de F2, com os logs de cada processo em `f2.iSThB3/`. |

### F1 — Saída 124 antes do prazo tratada como estouro

**Jornada e entrada.** `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f1.sh` na raiz. A fixture executa `tests/run-all.sh` com prazo de 1 s para `template contract`. O stub de `check-templates.sh` dorme cerca de 0,5 s e sai por conta própria com 124 após a virada do segundo.

**Observado antes do conserto.** Em `ce27fffd2bc0eb6924271f97be300d207deda97e`, a suíte repetiu em série e em paralelo e declarou o mutante inconclusivo com rc 124. A contagem em segundos inteiros chegava a 1 pela virada do relógio ainda dentro do prazo.

**Esperado.** Uma tentativa, zero avisos de repetição, zero diagnósticos de estouro e rc 1 nos três modos. A expiração real repete uma vez em modo normal e permanece inconclusiva com rc 124 em mutante.

**Reteste após R3.** Em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`, o roteiro deu rc 0. Cada modo deu rc 1, uma tentativa e zero avisos ou diagnósticos de estouro. Os três stubs confirmaram `self_exit=124` em cerca de 0,502 s. O Check de F1 deu `0 1`.

### F2 — A suíte anterior publica depois da invalidação feita pela posterior em série

**Jornada e comando.** Na raiz, rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh`. O roteiro copia o produtor e o leitor reais e roda a sequência abaixo em uma fixture Git limpa, com dois Checks e contadores fora do checkout.

1. Rode uma suíte verde com `SDD_TEST_JOBS=3` para obter uma captura inicial com o SHA limpo.
2. Inicie outra suíte paralela, com sensores verdes. Pause sua primeira chamada a `git -C … status --porcelain` via um wrapper local de Git. Em `tests/run-all.sh:553`, a suíte já executou o `rm -rf` e ainda não chegou ao `mkdir` ou ao `mktemp`. A captura inicial desapareceu.
3. Inicie a suíte posterior com `SDD_TEST_JOBS=1`. Segure o stub de `check-templates.sh` quando ele entrar. A suíte posterior já passou pela invalidação e a pasta continua ausente.
4. Solte a anterior. Ela termina com rc 0 e publica a captura com o mesmo SHA. Solte o stub posterior com saída 1 e aguarde o rc 1 da suíte. Confirme que o checkout continua limpo no mesmo SHA.
5. Rode `bash tests/checkpoint-reader.sh --green checkpoint.md` com `SDD_TEST_JOBS=3` e depois com `SDD_TEST_JOBS=1`, no mesmo ambiente de replay. Nele, `check-templates.sh` sai com 1 e `check-gates.sh` aprova. Conte as chamadas de cada sensor.

**Observado em `68d7649e0322b6d7b4a19e3e347e7630cc48b5c0`.** A suíte anterior ficou verde, a posterior ficou vermelha e a captura anterior sobrou. No paralelo, rc 0 e zero chamadas, com reúso dos dois sensores. A frio, rc 1 e uma chamada de cada, com `I1: expected '0 1', got '1 0'` e I2 verde. O roteiro de reprovação deu rc 1. A barreira coordena a ordem, com Git, remoção, criação e leitura reais.

**Esperado.** Os dois replays dão rc 1, uma chamada de cada sensor e o mesmo resultado por célula. Criar uma captura depois da invalidação de uma suíte posterior em série permite que a anterior responda como se a posterior nunca tivesse rodado. R1 cobre a ordem em que a captura anterior já existia. R3 cobre duas capturas simultâneas. Aqui só aparece uma e ela pertence à suíte anterior.

**Reteste pendente.** O executor deve medir essa ordem com barreiras e provar a regressão vermelha antes do conserto. Depois, o Check de F2 e a jornada acima devem passar.

## Boot da próxima fase

Leia F2 acima e sua linha em `checkpoint.md`. A próxima parada é EXEC pelo incremento `pending`. Rode `nice -n 10 bash /tmp/sdd-l9c-qa-close.c06kDx/replay-f2.sh` e use a ordem das barreiras para construir a regressão da suíte. Antes de mudar a publicação, confronte F2 com o cenário de R1 e as duas capturas de R3.

Após o conserto, repita os dois modos de replay de F2 no mesmo SHA e confira a marca da regressão na célula do checkpoint. Na REVIEW, compare também as evidências de R1 e R3.

## Pendências / Decisions for a Human

Nenhuma decisão pendente.

## Riscos e não-feitos

- F2 ainda permite um falso verde após a suíte posterior em série. O limite da falha do próprio `rm`, registrado na execução de R3, ficou sem reteste.
- O catálogo completo de mutação continua reservado ao fim da campanha. Nesta volta, a fixture percorreu a CLI em modo mutante.
- Foi encontrado o stream de execução anterior sem fechamento no diário em `.sdd/logs/20261226-l9c-menos-codigo-e-menos-repeticao/EXEC-20261226-184018-8cfaca8b.stream.jsonl`. Ele é resíduo operacional fora do diff.

## Achados fora de escopo

Nenhum achado fora do escopo nesta rodada.
