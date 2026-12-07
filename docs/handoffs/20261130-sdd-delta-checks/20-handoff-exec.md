---
missao: 20261130-sdd-delta-checks
fase: EXEC
status: done
sessao: 01a24f93-ed46-7041-a6eb-be6f051b0706
data: 2026-12-07 05:58
gate: `tests/run-all.sh` no SHA inicial `48f3890ce79b1bd0c12c36afd458a618191a38e8` retornou 0 em 21 etapas. `bash tests/check-worker.sh` com o diff entregue em `6b6591577e8e040a6060ea73642c1bb3eea1a082` sobre essa base retornou 0 em 565 s, com 141 sondas e Check de R2 `0 1 1`.
---

# Handoff — EXEC — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

I1–I3 concluídos. A suíte integral passou nas 21 etapas.
Na L5c, o replay seletivo executou 9 de 10 Checks, incluindo R1 e R2, com os mesmos vereditos.
Com a seleção fixa, a REVIEW reaproveitou uma suíte verde e reduziu as chamadas integrais de duas para uma no mesmo SHA.
R1 e R2 fecharam os dois defeitos funcionais da primeira REVIEW. A próxima rodada revalida os Checks.

## Estado do repo

- **Branch** — `feat/sdd-delta-checks` no checkout da execução, sem upstream configurado neste ambiente.
- **Último commit antes do fecho** — `6b659157`, que resolve caminhos equivalentes em `review-suite`.
- **Working tree antes do fecho** — árvore rastreada limpa após o commit da entrega.
- **Suíte de base** — `tests/run-all.sh` retornou 0 em 21 etapas antes de R2.
- **Validação da entrega** — `bash tests/check-worker.sh` retornou 0 em 565 s. O diff medido confere byte a byte com o commit da entrega.
- **E2E** — `E2E_CMD` está vazio. A suíte do kit percorreu o runner, a REVIEW e a integração com transporte GitHub simulado.

## O que foi feito

- `e0f69ebc` — I1 executa todos os Checks na primeira REVIEW e no replay integral explícito. No par reconstruído da L5c, o modo seletivo reaproveitou o I2 histórico. As duas suítes do piloto passaram.
- `411541b2` — I2 integrou a seleção à REVIEW e validou a origem do resultado em cada passagem. O relatório preserva a divergência de um Check e o resultado da suíte. O worker mede a integração separadamente.
- `da5c58bb` — I3 permite à REVIEW consumir a prova integral e verde do produtor na mesma invocação e no mesmo SHA e contexto. Quando a prova falha, a REVIEW executa a suíte integral.
- `a6160196` — O Check de I3 aponta para o commit que isolou a contagem da fixture e registrou o piloto de reúso.
- `290861ae` — O registro do piloto confirmou uma chamada integral evitada, com o mesmo Check e veredito em ambos os modos.
- `f2a40b84` — A fixture de reúso passou a usar um `HOME` vazio próprio para reproduzir o contexto de execução no pré-voo.

### Correções da primeira REVIEW

- `0da06123` — R1 recusa a prova da suíte quando mudam bytes ou permissões efetivos no mesmo SHA.
  A regressão observou o fallback com rc 126, 127 e 1.
- `6b659157` — R2 resolve o diretório antes de identificar a missão. A fixture exige uma execução
  e uma oferta de prova no mesmo SHA para o caminho nominal, com barra final e com `/.`.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1–I3, Checks e commits da entrega. |
| [record-I1.md](record-I1.md) | Comparação no par reconstruído da L5c, com decisão por Check e tempos. |
| [record-I2.md](record-I2.md) | Continuidade em três rodadas, divergência de Check e integração no PR simulado. |
| [record-I3.md](record-I3.md) | Piloto com a suíte real, tempos, contagens e correção da fixture de pré-voo. |

## Boot da próxima fase

### Segunda REVIEW

Leia a [primeira REVIEW](40-review-r1.md) e o [checkpoint](checkpoint.md). Consulte a base
com `bin/sdd review-base 20261130-sdd-delta-checks` e revalide R1 e R2 com
`bash tests/check-worker.sh`. A fixture usa GitHub simulado. No cenário de reúso, a REVIEW
mediu `fc441204d1f3fde514976d880a8f4b7ae899d662` e a integração mediu
`6495f1f56142312cb03428a6dd99017b3e277a30`. Confira `local/ci` e o recibo no SHA
da integração. O runner volta a executar `TEST_CMD` no gate.

### Jornadas da QA inicial

Leia o [plano](01-plano.md), o [checkpoint](checkpoint.md) e os três registros acima. Rode os comandos na raiz Git do kit, em um checkout gravável fora de `/tmp`, com Bash, Git, Python 3 e ShellCheck. As fixtures criam o ambiente de teste e simulam o provedor e o GitHub.

1. Rode `bash tests/check-checkpoint.sh --selftest`. Compare o caminho integral `--green <checkpoint>` com `--green <checkpoint> --review <missão>`. Confira a execução na primeira rodada, a justificativa por ID e a reexecução de Check novo, afetado ou com prova insuficiente.
2. Rode `bash tests/check-codex-runner.sh`. Examine a prova original ao longo de três rodadas, a reexecução após lacuna na cadeia e a divergência visível no relatório. Compare o reúso da suíte com o fallback integral quando SHA, árvore, comando ou contexto divergem.
3. Rode `bash tests/check-worker.sh`. No PR simulado, confirme que `review-ci` executa a suíte integral independentemente, publica `local/ci` e emite recibo no SHA exato. Confira que `pr-ready` recusa outro SHA e que a divergência de Check impede a integração mesmo com suíte verde.

## Pendências / Decisions for a Human

Nenhuma pendência de decisão foi identificada no fecho de EXEC.

## Riscos e não-feitos

- No piloto I1, as execuções se sobrepuseram. A janela observada do seletivo foi de 1.007,025 s e a do integral foi de 1.005,841 s. O ganho confirmado foi um Check a menos. A medição de I3 usou ensaios sequenciais.
- A comprovação de `local/ci` e do recibo nesta fase usou PR simulado. A verificação no HEAD publicado será feita na integração.
- A cópia ignorada `.sdd-tmpguard-i2-qjLBQa/` identificada em I2 continua no checkout.

## Achados fora de escopo

- A descoberta de rodadas em checkout com colchetes já consta no [TODO.md](../../../TODO.md), com a recorrência desta missão registrada em Contrato e configuração.
- A interferência de `SDD_MUTANT` na oferta da prova e os dois ajustes de texto da primeira REVIEW constam no [TODO.md](../../../TODO.md).
