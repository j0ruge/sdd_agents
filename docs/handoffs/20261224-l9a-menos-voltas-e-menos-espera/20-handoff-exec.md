---
missao: 20261224-l9a-menos-voltas-e-menos-espera
fase: EXEC
status: done
sessao: 01a2ab41-a61e-7d72-8262-6406545e4b39
data: 2026-12-25 01:02
gate: "`bash tests/run-all.sh` na árvore de `4eff86fd` concluiu com `suite green` em 23 passos, com 1081 âncoras de mutação válidas. O Check do I5 deu `1 1 1`."
---

# Handoff — EXEC — Menos voltas e menos espera

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Os cinco incrementos estão concluídos e a suíte do kit passou.
O I5 preserva o veredito da QA quando a rodada altera apenas os registros enumerados.
A QA segue pela jornada de linha de comando da seção Verificação end-to-end do plano.

## Estado do repo

- Branch `feat/l9a-menos-voltas-e-menos-espera`.
- Último commit de implementação `4eff86fd`.
- Árvore de trabalho limpa ao fechar o EXEC.
- Suíte `bash tests/run-all.sh` → `suite green`, 23 passos.
- `E2E_CMD` está vazio. A jornada desta missão é de linha de comando.

## O que foi feito

- `85e840c1` — I1. A REVIEW recebe o aviso da suíte e o worker espera os bots antes do `review-ci`.
- `d97fe224` — I2. O recibo aceita a linha em branco antes do conserto e o teto do Codex vira configuração.
- `ff563bf3` — I3. O log da suíte verde pode responder aos Checks compatíveis do mesmo commit.
- `c67c3b67` — I4. O boot indica consertos repetidos e o gerador verifica a checklist da DOCS.
- `4eff86fd` — I5. A QA preserva o veredito para os registros listados. Código novo, mudanças em subpastas de `docs/` e arquivos dentro de `README.md/` reabrem a QA.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | Cinco incrementos concluídos e respectivos Checks. |
| [Proposta de regra](proposta-anatomia-do-agente.md) | Texto dos cinco incrementos para aplicação no PR. |
| `tests/check-gates.sh` | Controles de preservação e reabertura do veredito, incluindo a volta após reverter cada mudança. |
| `tests/check-mutation.sh` | Mutantes que retiram as exceções e ampliam a exclusão para toda a árvore de `docs/`. |

## Boot da próxima fase

Leia [a missão](00-missao.md), [o plano](01-plano.md) e [o checkpoint](checkpoint.md). Siga a seção Verificação end-to-end com o `./bin/sdd` deste worktree. O kit usa fixtures locais e dispensa subir uma aplicação.

Rode `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW` em árvore limpa e confira o aviso, o log da suíte e o recibo `<log>.head`. Meça `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log <log>` com o caminho recebido no aviso. Se o boot responder `CHECKOUT-BUSY`, registre o resultado e use as sondas dos sensores como evidência.

No I5, `bash tests/check-gates.sh` com apenas as novas sondas sobre `9fba652a` saiu com rc 1. Na árvore de `4eff86fd`, os seis registros preservaram o veredito e `docs/adr/x.md`, `agents/x.md`, `review-behavior.txt`, `CHANGELOG.md` e `README.md/nested.sh` reabriram a QA. O catálogo detectou os dois mutantes do incremento com os controles verdes.

## Pendências / Decisions for a Human

- As decisões para aceite no PR estão em [Pendências para o humano](00-missao.md#pendências-para-o-humano). A DOCS leva [a proposta](proposta-anatomia-do-agente.md) a `45-docs.md` para aplicação pelo worker ou pelo dono no PR.

## Riscos e não-feitos

- Um comando errado em um documento da lista pode passar após o veredito da QA. Os gates continuam executando a suíte.
- A medida de campo depende da primeira missão sobre o kit mergeado. O worker registra o resultado da campanha.

## Achados fora de escopo

- Nenhum achado fora de escopo no I5.
