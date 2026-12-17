---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: DOCS
status: done
sessao: 01a22ee4-fd47-7a31-ba29-814348ade63b
data: 2026-11-30 21:18
gate: "npm_config_update_notifier=false SDD_MUTATION_FIXTURE_ROOT=\"$PWD\" bash tests/run-all.sh em 91e74918 → rc 0, suite green, 21 etapas e 1021 âncoras de mutantes válidas. Em 91e74918, bash tests/check-todo.sh --check TODO.md → rc 0, 71 itens, e bash tests/check-todo.sh --anchors TODO.md → 71 medidos, 0 fora do alvo."
---

# Handoff — DOCS — O runner, as notas, o plano e o turno

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Documentação de aprovação, riscos e retomada da publicação alinhada ao comportamento validado.
O KAIZEN registra os nove achados, a revalidação de R1–R2 e a diferença entre a projeção local e a do envio.
O TODO conserva 71 itens, todos ancorados, e a catraca coincide. A fase PR precisa medir o par que publicar.

## Estado do repo

- **Branch:** `fix/l5c-o-runner-as-notas-e-o-turno`, sem upstream. A referência local `origin/main` estava em `8419a3ec`, 29 commits atrás do HEAD medido, sem consulta remota em DOCS.
- **Último commit medido:** `91e74918` `docs(l5c): orientar a retomada e registrar as provas do lote`.
- **Working tree:** limpo na medição.
- **Suíte:** npm_config_update_notifier=false SDD_MUTATION_FIXTURE_ROOT="$PWD" bash tests/run-all.sh em 91e74918 → rc 0, suite green, 21 etapas e 1021 âncoras de mutantes válidas.
- **E2E:** `E2E_CMD` vazio. As jornadas de CLI foram verificadas pela QA e pela REVIEW em fixtures.

## O que foi feito

- `91e74918` — O manual distingue conflito textual de TODO inválido na projeção e aponta a retomada. O guia PLAN-only remete ao contrato de vínculos, o glossário distingue projeção de `verified_head:` e o KAIZEN registra o antes/depois.
- `91e74918` — Revisou o TODO sem baixar a catraca, registrou a resolução do espelho Ponytail por `6ca59ad5` e acrescentou uma recorrência à proposta de separar o guia do worker.
- Em `91e74918`, `bash tests/check-checkpoint.sh --check docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md` aceitou 10 linhas sob a regra de âncoras, sem Check cego. `git merge-base --is-ancestor <sha> 91e74918` retornou 0 para os dez SHAs do checkpoint e para `f7b8071` do L5b.
- A REVIEW r2 confirmou as provas de R1 (`53fd54a8`, esperado `0 1 0 1`) e R2 (`c2a8db59`, esperado `0 1 1 0 1`) ao reler os dez Checks. O checkpoint contém os comandos.
- Em clone bare descartável criado a partir de um bundle local, sem fetch remoto, o sensor da missão rodou `bash tests/check-todo.sh --projected-merge 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0 91e749186d47f16f1c3afecda3a5640b2d01f3f8 TODO.md` a partir da raiz Git do clone (script indicado pelo caminho absoluto do kit). Retornou rc 0, 71 âncoras no alvo e zero números de item aberto repetidos. A cópia separa os objetos do teste do Git injetado pelo harness. O resultado vale só para esse par.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [KAIZEN_LOG.md](../../../KAIZEN_LOG.md) | Métricas e padronização do L5c. |
| [docs/pipeline.md](../../pipeline.md), [docs/plan-only.md](../../plan-only.md) e [CONTEXT.md](../../../CONTEXT.md) | Guias vivos e glossário. |
| [30-handoff-qa.md](30-handoff-qa.md) e [checkpoint.md](checkpoint.md) | Nove disposições, dez Checks e SHAs. |
| [40-review-r2.md](40-review-r2.md) | Rodada final com nota A em todos os critérios, sem novo incremento. |
| [TODO.md](../../../TODO.md) e [tests/health-baseline.txt](../../../tests/health-baseline.txt) | Censo e catraca em 71. |

## Boot da próxima fase

Leia as nove disposições em [30-handoff-qa.md](30-handoff-qa.md#o-que-foi-feito), o checkpoint
e o TL;DR da REVIEW r2. Use este checklist e o KAIZEN para compor o PR. Para a verificação,
use `bash tests/run-all.sh` e o procedimento do chapéu de publicação. Confirme a branch declarada,
atualize a referência de `origin/main` e registre os SHAs efetivamente medidos antes de cada push.
Se o fetch, a projeção ou o TODO falhar, registre `status: blocked` e o diagnóstico sem fazer o push.

## Pendências / Decisions for a Human

- Se a base avançar depois do envio, a pessoa responsável pelo merge repete a projeção sobre o novo par. A limpeza do TODO e o recálculo da catraca ficam para o pós-merge.

## Riscos e não-feitos

- Sem publicação, execução de `sdd health` ou sessão ao vivo de planner nesta fase. Os resultados locais não provam disponibilidade das skills em outra sessão nem substituem o sensor sobre o par enviado.
- A ADR 0028 já contém a decisão adotada. O `CLAUDE.md` mantém seus princípios e a regra específica já entrou no chapéu e na anatomia. O repositório não tem `CHANGELOG.md` na raiz, e o changelog de `skills/sdd-worker` não descreve mudanças internas de leitura de notas.

## Achados fora de escopo

- Nenhum achado novo em DOCS. O pedido de separar o guia do worker continua no TODO, com a recorrência deste lote.

## Checklist de documentação (drift)

| Área tocada pelo diff | Documento correspondente | Status | Evidência |
|---|---|---|---|
| Runner e worker delimitam a tabela de notas (`bin/sdd`, `bin/sdd-worker`) | `docs/pipeline.md` | ✅ | `bceac57a` descreve a tabela contígua e sua fronteira. |
| Runner e worker exigem os critérios pelo nome | `docs/pipeline.md` | ✅ | `bceac57a` registra sete critérios e `Overall` sem confundir completude com a política de notas. Prova do diagnóstico distinto herdada de `f7b8071`. |
| Checks concluídos na REVIEW e piso de asserções (`tests/check-checkpoint.sh`, `tests/check-templates.sh`) | `docs/pipeline.md`, `agents/sdd-reviewer.md`, `.claude/agents/sdd-reviewer.md`, `templates/review.md` | ✅ | `7862a9cf` documenta a releitura antes da nota. `6ca59ad5` inclui a suficiência da mitigação. R2 em `c2a8db59` prova o piso de 34 asserções. |
| TODO na árvore de mescla (`tests/check-todo.sh`) | `docs/adr/0028-review-checks-and-projected-merge.md`, `CONTEXT.md` | ✅ | `b6030618` registra a decisão e o comando. `91e74918` distingue a projeção do head verificado pela suíte. |
| Branch efetiva, prova e push | `docs/pipeline.md`, `agents/sdd-publisher.md`, `.claude/agents/sdd-publisher.md` | ✅ | `af9bb52f` cobre os três caminhos. `c2a8db59` exige a branch da missão antes do fetch. `91e74918` diferencia a retomada para conflito e para TODO inválido. |
| Git necessário para publicar e sensor de preflight (R1) | `README.md`, `docs/failure-modes.md`, `docs/pipeline.md`, `.claude/rules/anatomia-do-agente.md` | ✅ | `5e22c963` distingue o aviso de `--path-format` da recusa por falta de `merge-tree --write-tree` e da prova no push. |
| Aprovação com alterações externas | `docs/pipeline.md`, `docs/plan-only.md`, `commands/sdd-plan.md` | ✅ | `59d02c78` descreve a recusa antes de aprovar e ao trocar de branch. `91e74918` liga os dois guias. |
| Risco provado por Check ou adiado para outra missão (`bin/sdd`, `bin/sdd-plan-codex`) | `docs/pipeline.md`, `docs/plan-only.md`, `commands/sdd-plan.md`, `agents/sdd-planner.md`, `.claude/agents/sdd-planner.md`, `templates/missao.md`, `templates/plano.md`, `templates/risk-links.pt-BR.txt` | ✅ | `6ca59ad5` cobre formato e compatibilidade. `c2a8db59` documenta a versão única exigida pelo relay para rascunhos novos. `91e74918` leva o guia PLAN-only ao contrato. |
| Tempo de Bash e conclusão no turno comum | `docs/pipeline.md`, `.claude/rules/anatomia-do-agente.md` | ✅ | `1b6f504b` documenta os limites e a coleta de saída e rc no mesmo turno, inclusive KAIZEN. |
| Alvo literal para remoções autorizadas no turno comum | `docs/pipeline.md`, `.claude/rules/anatomia-do-agente.md` | ✅ | `1b6f504b` registra conferência do caminho e chamada separada de Git. |
| Descoberta das formas de grill | `docs/pipeline.md`, `.claude/rules/anatomia-do-agente.md`, `agents/sdd-planner.md`, `.claude/agents/sdd-planner.md` | ✅ | `5b0c3385` registra o par, a forma combinada, o contrato escrito e o aviso do preflight. |
| Adequação de fixtures e catálogo | — | n/a | `tests/check-autonomy.sh`, `tests/check-codex-planner.py`, `tests/check-codex-runner.sh`, `tests/check-dry-run.sh`, `tests/check-gates.sh`, `tests/check-hat.sh`, `tests/check-kaizen.sh`, `tests/check-mutation.sh`, `tests/check-preflight.sh` e `tests/check-worker.sh` exercitam os contratos acima. O desenho interno dessas sondas não é procedimento de uso. |
| Achados, resoluções e censo | `TODO.md`, `tests/health-baseline.txt` | ✅ | `53fd54a8` levou a catraca a 71. `91e74918` conferiu 71 itens, reancorou o guia do worker e preservou a contagem oficial. |
| Evidência da evolução do lote | `KAIZEN_LOG.md` | ✅ | `91e74918` registra as medições e os SHAs, sem prometer contagem pós-merge. |
| Handoffs de PLAN, EXEC, QA e REVIEW e checkpoint da missão | — | n/a | Evidência histórica datada, não uma instrução viva. Este handoff indica o resultado final sem reescrever as medições anteriores. |

## Achados do TODO conferidos

- Os cinco registros nascidos no lote têm título, âncora com símbolo, relevância, direção, fonte e autoria. São o fixture de READ_EXTRA com npm real, o autocontrole dos templates via symlink, o retry de REVIEW sem segunda sessão, o espelho Ponytail e a descoberta de rodada com colchetes no caminho.
- O trecho Ponytail coincide nos dois chapéus versionados. O achado era real e recebeu `RESOLVED by 6ca59ad5`, sem sair dos abertos antes da prova de merge. Os outros quatro permanecem fora do escopo.
- As nove disposições do plano preservam as respectivas provas em TODO e na QA. A proposta já aberta de extrair o guia do worker ganhou uma ocorrência na linha `RECURRED`, sem item duplicado.
