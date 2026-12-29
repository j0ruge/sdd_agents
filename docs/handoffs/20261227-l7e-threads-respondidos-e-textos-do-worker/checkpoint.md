---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
atualizado: 2026-12-27 22:44
---

# Checkpoint — Threads respondidos e orientações do worker

> O runner lê esta tabela. Cada incremento entrega um conserto verificável, o marcador `RESOLVED by` dos seus itens e, por último, a atualização do status e do SHA curto nu. Os resultados das suítes e as provas de execução ficam nas notas da missão.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Exigir prova do autor e responder ao bot sem reabrir | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    resolved threads require PR author evidence$' <<< "$o"); echo "$r $n"` → `0 1` | done | e32f4144 |
| I2 | Orientar a rodada, F6, o diário e a saída do pipeline | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    worker guidance covers the round and checkout boundaries$' <<< "$o"); k=$(bash tests/check-kaizen.sh 2>&1); s=$?; a=$(grep -c '^  ok    run and status point to review below A$' <<< "$k"); echo "$r $n $s $a"` → `0 1 0 1` | done | 7b4ef0a9 |
| F1 | Corrigir o estado exibido e a orientação após merge — reprodução em F1 de 30-handoff-qa.md | `o=$(bash tests/check-kaizen.sh 2>&1); r=$?; n=$(grep -c '^  ok    run and status reflect the merged PR$' <<< "$o"); w=$(sed -n '/^~~~bash f1$/,/^~~~$/{ /^~~~/d; p; }' docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/30-handoff-qa.md); [ -n "$w" ] && bash -s <<< "$w" >/dev/null 2>&1; q=$?; echo "$r $n $q"` → `0 1 0` | done | 38a0664d |
| R1 | Achados 1–3 da r1. Cobrir as condições de resposta, de rodada para LOW e de união de F6 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    auto replies require a confirmed fix in the review act$' <<< "$o"); b=$(grep -c '^  ok    a behavioral LOW alone does not start a review round$' <<< "$o"); c=$(grep -c '^  ok    the F6 union requires preserving both sides$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | ec7e9a3b |

> As notas de execução ficam em `checkpoint-notas.md`, append-only. Depois da suíte inteira verde, no mesmo commit e com a árvore limpa, os Checks leem a saída que ela já produziu (ADR 0039). Não substituir o vermelho funcional por erro de infraestrutura.

## Insumos dos Checks da REVIEW (opcional)

Sem declaração de insumos. Rodar a suíte inteira primeiro e os Checks logo depois, no mesmo commit.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para defeitos sanáveis, com regressão e nova passagem pela jornada afetada. A REVIEW acrescenta `R<n>` conforme o contrato do kit. Os consertos MEDIUM/LOW baratos requeridos da rodada ficam na mesma leva, com as provas correspondentes. Julgamentos humanos permanecem nos handoffs.

## Consertos retirados do plano (R2 a R8)

O dono autorizou a retirada em 2026-12-27. Os sete consertos mexeram só em `tests/check-worker.sh`
e tentavam ensinar o sensor das orientações a separar regra ativa de comentário e de exemplo em
Markdown. Cada rodada achou outra construção que enganava ou confundia o leitor, sempre em cópia
alterada pela própria revisão. `f461b3f8` devolve o sensor à versão do R1 e declara o limite nele.
Os commits `e884ae3e`, `3c126a37`, `b81b72eb`, `de3c4c9a`, `f8666db5`, `1e3776ba` e `c44dd364`
seguem no histórico da branch.
