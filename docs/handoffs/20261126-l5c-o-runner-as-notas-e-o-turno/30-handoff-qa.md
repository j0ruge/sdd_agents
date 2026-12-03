---
missao: 20261126-l5c-o-runner-as-notas-e-o-turno
fase: QA
status: done
sessao: 01a22dac-4357-7281-8bce-2976fcbc94ad
data: 2026-11-30 15:35
gate: "Em `5ec4d7b1`, `bash tests/check-checkpoint.sh --selftest` mostrou o ID, o esperado, o obtido e o rc do Check divergente. `bash tests/check-todo.sh --selftest` detectou âncora fora do alvo e número repetido em mesclas de fixture. No `bash tests/run-all.sh`, `tests/check-worker.sh` confirmou paridade nas notas e nomeou critérios ausentes. `tests/check-templates.sh` confirmou fetch e prova antes do push simulado, sem push nas recusas. `tests/check-gates.sh` confirmou a recusa de alterações externas sem escrita de aprovação, o controle limpo e os vínculos de riscos, inclusive o formato legado. `tests/check-dry-run.sh` encontrou as duas orientações de Bash em nove prompts. `tests/check-preflight.sh` distinguiu as formas do grill na lista do Claude e `tests/check-codex-runner.sh` aceitou a raiz ativa do Codex e descartou só cache. TEST_CMD retornou rc 0 e imprimiu `suite green` em 21 etapas."
---

# Handoff — QA — O runner, as notas, o plano e o turno

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Oito jornadas de CLI percorridas em fixtures. Os nove achados do plano foram revalidados em `5ec4d7b1`.
Nenhum achado novo, nenhuma spec, nenhum incremento de fix e nenhuma decisão humana.
`bash tests/run-all.sh` retornou rc 0. Na REVIEW, inspecione as células e rode `--green` antes de cada nota.

## Estado do repo

- **Branch:** `fix/l5c-o-runner-as-notas-e-o-turno` — 20 commits à frente da referência local `origin/main` (`8419a3ec`), sem consulta remota nesta fase.
- **Último commit:** `5ec4d7b1` `docs(exec): concluir o I8 e entregar as provas à QA` (HEAD medido antes deste handoff).
- **Working tree:** limpo na medição.
- **Suíte:** `bash tests/run-all.sh` em `5ec4d7b1` → rc 0, `suite green`, 21 etapas e 1020 mutantes aplicáveis na checagem de âncoras do catálogo.
- **E2E:** não configurado. Sem `E2E_CMD` ou `APP_URL`, as jornadas foram de CLI.

## O que foi feito

As nove disposições abaixo correspondem aos oito incrementos concluídos. O Check estrutural aceitou as oito linhas e todos os SHAs de entrega são ancestrais do HEAD medido.

| Achado do plano | Incremento | Entrega | Resultado observado no fixture |
|---|---|---|---|
| Fronteira da tabela | I1 | `bceac57a` | A mesma rodada, já commitada em fixture limpo, terminou na primeira linha fora da tabela nos dois consumidores. A tabela completa passou com preâmbulo ou EOF. |
| Critério obrigatório ausente | I1 | `bceac57a` | O runner e o worker nomearam cada critério faltante. Só `Overall` ou um nome duplicado não completou a rodada. O controle herdado do I7 do L5b, `f7b8071`, distinguiu os diagnósticos de nota, ancestralidade e árvore suja. |
| Check `done` divergente | I2 | `7862a9cf` | `--green` apontou `I1: expected 'before', got 'here' (rc 7)` e deixou a linha `pending` intocada. O controle verde mediu a linha concluída. |
| TODO inválido na mescla | I3 e I4 | `8016c436` e `af9bb52f` | A projeção detectou âncora fora do alvo e número repetido em casos separados. O publisher fez fetch, mediu o par e destinou ao push simulado o SHA medido nos três caminhos. Fetch falho ou âncora inválida produziu `status: blocked` e zero chamadas ao push. |
| Alterações externas no `approve` | I5 | `59d02c78` | A recusa nomeou os caminhos com confirmação e com stdin fechado, preservando HEAD, índice, aprovação e ADR no bloqueio inicial. Uma mudança criada após checkout também impediu a aprovação. O controle limpo commitou apenas os caminhos autorizados. |
| Vínculo da mitigação | I6 | `6ca59ad5` | PLAN, `approve` e relay recusaram vínculo inválido. O gate aceitou ID exato com Check executável, adiamento com destino e plano legado. A suficiência da prova permanece com a REVIEW. |
| Tempo de Bash no turno | I7 | `1b6f504b` | A orientação de 120000/600000 ms e de concluir com saída e rc apareceu nos nove blocos de prompt projetados, inclusive KAIZEN. |
| Alvo de remoção no turno | I7 | `1b6f504b` | A asserção independente confirmou nos mesmos blocos o caminho resolvido e literal em chamada separada de operações Git. |
| Descoberta de skills do planner | I8 | `5b0c3385` | Claude distinguiu formas separada, combinada, ambas, parcial e ausente pela lista da sessão. Codex aceitou a raiz ativa e não contou só cache. O chapéu instalado manteve a orientação de recorrer ao contrato escrito quando faltar uma skill. |

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | Oito linhas `done` com comandos e resultados esperados, sem novo incremento de fix. |
| `TODO.md` e `tests/health-baseline.txt` | Em `5ec4d7b1`, `bash tests/check-todo.sh --count TODO.md` mediu 70, igual a `todo-findings 70`. `bash tests/check-todo.sh --anchors TODO.md` confirmou zero âncoras fora do alvo. |
| `docs/qa/` | Árvore histórica preservada, sem bug com `Status: open` nem relatório desta missão. |

A projeção também foi medida diretamente sobre o par local, sem fetch ou push. O comando retornou rc 0, sem números repetidos e com 70 âncoras medidas, todas no alvo.

```bash
bash tests/check-todo.sh --projected-merge 8419a3ece8fdf977f6a5e84ca71c02c53e46b0f0 5ec4d7b150114adeadd61ef54423bbbb4a1b5fc7 TODO.md
```

## Boot da próxima fase

Comece por `00-missao.md`, pela seção **Verificação end-to-end** de `01-plano.md` e pelo `checkpoint.md` desta missão. Antes de atribuir a nota de cada rodada, inclusive delta, inspecione as células e execute na raiz:

```bash
git rev-parse HEAD
bash tests/check-checkpoint.sh --green docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/checkpoint.md
```

Anote o SHA e o resultado. Se divergir, registre o ID, o esperado, o observado e o rc. Compare o que cada Check mede com a mitigação vinculada no plano. A QA verificou o vínculo estrutural e a compatibilidade legada, mas a suficiência da prova cabe à REVIEW.

## Pendências / Decisions for a Human

- Nenhuma decisão humana surgiu nesta QA.

## Riscos e não-feitos

- A prova em `8419a3ec` e `5ec4d7b1` vale para esse par local. O publisher mede o par efetivamente enviado e quem fizer a mescla repete a prova se a base avançar.
- A descoberta de skills foi exercitada com fixtures, sem sessão paga nos harnesses. Os três testes optativos do adaptador Codex nativo ficaram de fora, como indica `OK (skipped=3)` no TEST_CMD.
- Não houve publicação externa nem execução operacional de `sdd health` no checkout da missão.

## Achados fora de escopo

- Nenhum achado novo confirmado fora do escopo. O TODO foi preservado.
