---
missao: 20261130-sdd-delta-checks
fase: QA
status: done
sessao: 01a24f15-ab52-7802-bfaf-d52dd7c1128f
data: 2026-12-07 03:23
gate: No SHA `331b09c09e9a1c73e487228ab96d9a8fa1b24c11`, `bash tests/check-checkpoint.sh --selftest` retornou 0 com cinco Checks no replay integral e quatro no seletivo, com o mesmo veredito. `bash tests/check-codex-runner.sh` retornou 0 com prova original preservada em três rodadas, reexecução por lacuna, fallback integral e divergência de Check visível com suíte verde. `bash tests/check-worker.sh` retornou 0 com `local/ci` independente no SHA do PR simulado e `pr-ready` exigindo o recibo desse SHA. `tests/run-all.sh` retornou 0 em 21 etapas e encerrou com `suite green`.
---

# Handoff — QA — Replay seletivo dos Checks e reúso da suíte na REVIEW

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de CLI passaram. A suíte integral encerrou com `suite green` em 21 etapas.
O replay poupou uma execução na fixture pareada, e a integração executou sua própria suíte no SHA do PR simulado.
Zero achados confirmados, zero specs novas, zero incrementos de fix e zero decisões para o humano.

## Estado do repo

- A branch local `feat/sdd-delta-checks` está sem upstream configurado.
- O HEAD validado foi `331b09c09e9a1c73e487228ab96d9a8fa1b24c11` (`docs(missao): registrar a conclusão do EXEC dos Checks seletivos`).
- A árvore estava limpa na verificação.
- A suíte `tests/run-all.sh` retornou 0 em 21 etapas.
- A QA percorreu a CLI. A configuração deixa `E2E_CMD` vazio e `APP_URL` sem valor.

## O que foi feito

- `331b09c0` — `bash tests/check-checkpoint.sh --selftest` executou `I1`, `I2`, `I3` e `I6` na primeira rodada. No segundo HEAD da fixture, `--green <checkpoint>` executou também `R1`. `--green <checkpoint> --review <missão>` reaproveitou `I1` e conservou o veredito verde. `I2` e `I3` rodaram por mudança no insumo compartilhado, `I6` por prova insuficiente de insumos ou ambiente, e o novo `R1` por falta de declaração elegível.
- `331b09c0` — `bash tests/check-codex-runner.sh` observou `I1` e `I2` na primeira rodada, `I2` e `R1` na segunda seletiva e só `R1` na terceira. O relatório da terceira apontou para a execução original de `I1` na primeira. A lacuna na passagem intermediária fez `I1` rodar. A divergência nominal de `I2` registrou `pass` como esperado, `different` como obtido, rc 1 agregado dos Checks e rc 0 da suíte.
- `331b09c0` — A mesma fixture contou uma invocação integral no SHA `422b04ef9ee9525e08df73fd5af35356975ad67c` com prova válida, e duas nesse SHA quando faltou prova ou houve divergência no log, modo, comando, árvore ou ferramenta. Com outro HEAD, a testemunha observou a execução integral pelo revisor no novo SHA.
- `331b09c0` — `bash tests/check-worker.sh` contou uma execução independente de `review-ci` em cada SHA publicado da fixture, inclusive com reúso na REVIEW. Nesse cenário o SHA publicado foi `bce254252acd418f0c7b4e7b980a6ca66f50ace3`. O transporte simulado confirmou `pending` e `success` de `local/ci` pelo produtor 42. `pr-ready` recusou status ou recibo do SHA revisado quando o publicado era outro. Com as provas no SHA publicado e os demais requisitos satisfeitos, respondeu `ready`. O cenário com `I2` divergente continuou barrado em `not-ready review` com `local/ci` verde.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1–I3 `done`, com as três entregas presentes no HEAD validado. |
| [Registro de I1](record-I1.md) | Piloto real da L5c. O seletivo executou 9 de 10 Checks, incluindo R1 e R2, com os mesmos vereditos. |
| [Registro de I2](record-I2.md) | Rodadas pelo consumidor e integração no PR simulado. |
| [Registro de I3](record-I3.md) | Piloto com a mesma seleção de Checks e o mesmo SHA. As chamadas integrais passaram de duas para uma com o mesmo veredito. |

## Boot da próxima fase

Leia o [checkpoint](checkpoint.md) e o [contrato da REVIEW](../../../agents/sdd-reviewer.md). Inspecione as células e seus insumos. Na raiz do kit, no HEAD da rodada, execute `bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md --review 20261130-sdd-delta-checks` e registre a decisão e o motivo por ID.

Valide a prova do produtor da invocação atual antes de reaproveitar `TEST_CMD`. Sem prova válida, execute `tests/run-all.sh`. Registre o resultado da suíte separadamente do rc dos Checks, inclusive se um Check divergir. O worker verifica a integração no SHA do PR quando houver publicação.

## Pendências / Decisions for a Human

Nenhuma decisão humana pendente nesta QA.

## Riscos e não-feitos

- A integração foi exercitada em checkout nominal com transporte GitHub simulado e recibos fornecidos pela fixture. A verificação do PR real cabe ao worker após a publicação.
- A execução padrão do adaptador Codex marcou como `skipped` os três testes que exigem a opção `SDD_TEST_NATIVE_CODEX`. Os cenários de replay, reúso e fallback desta QA executaram.

## Achados fora de escopo

Nenhum achado fora de escopo nesta rodada.
