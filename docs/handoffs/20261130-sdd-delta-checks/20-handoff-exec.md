---
missao: 20261130-sdd-delta-checks
fase: EXEC
status: done
sessao: 01a24edd-142a-7c72-b590-a1ade88b97f2
data: 2026-12-07 02:28
gate: bash tests/run-all.sh em f2a40b84f96f42a5fab3a984bc3c4637c8a748cc retornou 0 em 1.809 s, com 21 etapas e veredito suite green. Os três commits da tabela são ancestrais do HEAD medido.
---

# Handoff — EXEC — Replay seletivo dos Checks e reúso da suíte na REVIEW

## TL;DR

I1–I3 concluídos. A suíte integral passou nas 21 etapas.
Na L5c, o replay seletivo executou 9 de 10 Checks, incluindo R1 e R2, com os mesmos vereditos.
Com a seleção fixa, a REVIEW reaproveitou uma suíte verde e reduziu as chamadas integrais de duas para uma no mesmo SHA.
A QA deve percorrer o replay, o fallback e a integração independente no HEAD publicado.

## Estado do repo

- **Branch** — `feat/sdd-delta-checks` no checkout da execução, sem upstream configurado neste ambiente.
- **Último commit antes do handoff** — `f2a40b84f96f42a5fab3a984bc3c4637c8a748cc`, que isola o `HOME` da fixture de reúso no pré-voo.
- **Working tree antes do handoff** — limpa segundo `git status --porcelain`. A cópia ignorada de I2 está listada em Riscos e não-feitos.
- **Suíte** — `bash tests/run-all.sh` retornou 0 em 1.809 s, com 21 etapas e as cinco asserções nominais de I1–I3. Log local em `/tmp/sdd-delta-exec.IpFIhx/suite.log`.
- **E2E** — `E2E_CMD` está vazio. A suíte do kit percorreu o runner, a REVIEW e a integração com transporte GitHub simulado.

## O que foi feito

- `e0f69ebc` — I1 executa todos os Checks na primeira REVIEW e no replay integral explícito. No par reconstruído da L5c, o modo seletivo reaproveitou o I2 histórico. As duas suítes do piloto passaram.
- `411541b2` — I2 integrou a seleção à REVIEW e validou a origem do resultado em cada passagem. O relatório preserva a divergência de um Check e o resultado da suíte. O worker mede a integração separadamente.
- `da5c58bb` — I3 permite à REVIEW consumir a prova integral e verde do produtor na mesma invocação e no mesmo SHA e contexto. Quando a prova falha, a REVIEW executa a suíte integral.
- `a6160196` — O Check de I3 aponta para o commit que isolou a contagem da fixture e registrou o piloto de reúso.
- `290861ae` — O registro do piloto confirmou uma chamada integral evitada, com o mesmo Check e veredito em ambos os modos.
- `f2a40b84` — A fixture de reúso passou a usar um `HOME` vazio próprio para reproduzir o contexto de execução no pré-voo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1–I3, Checks e commits da entrega. |
| [record-I1.md](record-I1.md) | Comparação no par reconstruído da L5c, com decisão por Check e tempos. |
| [record-I2.md](record-I2.md) | Continuidade em três rodadas, divergência de Check e integração no PR simulado. |
| [record-I3.md](record-I3.md) | Piloto com a suíte real, tempos, contagens e correção da fixture de pré-voo. |

## Boot da próxima fase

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
