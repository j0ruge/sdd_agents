---
missao: 20261130-sdd-delta-checks
data: 2026-12-06 20:06
---

# Registro de I2 — Replay seletivo no fluxo de REVIEW

A suíte de base `tests/run-all.sh` passou em `b1aa831b130de97bad01fb4a1753d11b590e141e`.
A suíte do mesmo diff aplicado à entrega passou em 21 etapas, em 1.363 s.
O Check do incremento deu `0 1 0 1`. As etapas `bash tests/check-codex-runner.sh` e
`bash tests/check-worker.sh` retornaram 0 e emitiram uma marca de aprovação cada.

## TDD

- Antes da mudança, a fixture do runner executou I1 e I2 na primeira rodada. Na segunda,
  executou I1 junto de I2 e R1, e a asserção que exigia o reúso de I1 falhou.
- Com o sensor anterior, o recorte da fixture do worker observou o reúso de I1 e a divergência
  de I2, mas faltou o SHA original no registro reutilizado. A asserção de integração falhou.
- Com a entrega, a primeira execução, o relatório imediatamente anterior e as passagens
  intermediárias ficam vinculados no registro. A fixture observa o efeito nos Checks executados.

## Rodadas pelo consumidor

`bash tests/check-codex-runner.sh` abre `sdd run 20260102-review-fixture --phase REVIEW --max-phases 1`.
O processo simulado lê o contrato do chapéu enviado pelo runner e mede o checkpoint e a suíte
reais da fixture. Cada ID abaixo pertence à fixture. No segundo HEAD, a ordem foi controle
integral com `--green <checkpoint>` e execução seletiva com `--green <checkpoint> --review <missão>`.
Cada modo concluiu uma invocação da suíte da fixture, com o mesmo veredito agregado.

| Cenário | HEAD avaliado | Checks executados | rc dos Checks | Tempo observado |
|---|---|---|---|---|
| Primeira | `ca19476b98a8851434f3f4c239a7cf21c6d97d46` | `I1`, `I2` | 0 | 2s |
| Segunda, controle integral | `d7719c642b86b0cba1b83e241f8605a9f65b779c` | `I1`, `I2`, `R1` | 0 | 0s |
| Segunda, seletiva | `d7719c642b86b0cba1b83e241f8605a9f65b779c` | `I2`, `R1` | 0 | 3s |
| Terceira | `ef0a5e5a824c10837ce9ed4a6b4407cb0139dc07` | `R1` | 0 | 2s |
| Divergência no Check afetado | `360c77d067a1f4502e60b4c5f217ffb71e4fbc58` | `I2`, `R1` | 1 | 2s |

O tempo da segunda rodada seletiva inclui o controle pareado e o invólucro do runner.
O seletivo poupou uma execução. I1 preservou a origem na primeira rodada, I2 executou
porque o insumo mudou e R1 executou por ser novo. Na terceira, I1 ainda apontou para a
primeira rodada, I2 reaproveitou a medição da segunda e R1 voltou a executar por falta de
declaração elegível. A comparação no par histórico real está no [registro de I1](record-I1.md).

A testemunha registrou I1 executado quando faltou a passagem intermediária, houve duplicata,
divergiu o SHA anterior ou original, ou o relatório da origem foi editado. A mudança de insumo
na segunda rodada seguida de restauração também fez I1 executar. Relatório sem
`reviewed_head` e relatório sem prova levaram à execução integral. Na divergência nominal,
I1 foi reaproveitado e R1 executou depois da falha de I2. O relatório registrou I2 com esperado
`pass`, obtido `different`, rc da célula 0 e rc agregado 1. A suíte da REVIEW terminou verde.

## Integração no SHA publicado

`bash tests/check-worker.sh` chama `sdd-worker review-ci <diretório-da-missão> <PR>` e
`sdd-worker pr-ready <diretório-da-missão> <PR>` com transporte GitHub simulado. O contador
observou uma suíte integral da REVIEW no SHA revisado e uma execução independente de
`review-ci` no SHA publicado em cada cenário. O produtor 42 publicou `pending` e `success`
desse SHA no teste.

| Cenário | SHA revisado | SHA publicado | rc dos Checks | Execuções da suíte, REVIEW e integração | Tempo de integração |
|---|---|---|---|---|---|
| Check divergente | `378d39bd8a18d7b3c6876c840ad5d37f6c31a0ae` | `0bc82c594ccdaa87afe484be7ac7e350f70ca8e5` | 1 | 1 e 1 | 0s |
| Checks verdes | `bd1ac2cf5d7d8574ec3967503e272fb08bd2a90b` | `460b9d1dbfe21a7d49ee13b224a27c86555e1c3f` | 0 | 1 e 1 | 0s |

Com o achado, `pr-ready` recusou a integração mesmo com `local/ci` verde. No cenário verde,
o status e o recibo de outro SHA foram recusados separadamente. O controle passou após
confirmar a suíte independente, o status do produtor e o recibo no SHA publicado.

A descoberta de rodadas em checkout com colchetes repetiu a pendência de `latest_matching`
registrada no [TODO](../../../TODO.md). A seleção do worker foi medida em checkout nominal.
O reúso da suíte da REVIEW permanece no incremento I3.
