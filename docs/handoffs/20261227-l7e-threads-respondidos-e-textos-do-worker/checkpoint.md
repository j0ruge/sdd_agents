---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
atualizado: 2026-12-27 21:03
---

# Checkpoint — Threads respondidos e orientações do worker

> O runner lê esta tabela. Cada incremento entrega um conserto verificável, o marcador `RESOLVED by` dos seus itens e, por último, a atualização do status e do SHA curto nu. Os resultados das suítes e as provas de execução ficam nas notas da missão.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Exigir prova do autor e responder ao bot sem reabrir | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    resolved threads require PR author evidence$' <<< "$o"); echo "$r $n"` → `0 1` | done | e32f4144 |
| I2 | Orientar a rodada, F6, o diário e a saída do pipeline | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    worker guidance covers the round and checkout boundaries$' <<< "$o"); k=$(bash tests/check-kaizen.sh 2>&1); s=$?; a=$(grep -c '^  ok    run and status point to review below A$' <<< "$k"); echo "$r $n $s $a"` → `0 1 0 1` | done | 7b4ef0a9 |
| F1 | Corrigir o estado exibido e a orientação após merge — reprodução em F1 de 30-handoff-qa.md | `o=$(bash tests/check-kaizen.sh 2>&1); r=$?; n=$(grep -c '^  ok    run and status reflect the merged PR$' <<< "$o"); w=$(sed -n '/^~~~bash f1$/,/^~~~$/{ /^~~~/d; p; }' docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/30-handoff-qa.md); [ -n "$w" ] && bash -s <<< "$w" >/dev/null 2>&1; q=$?; echo "$r $n $q"` → `0 1 0` | done | 38a0664d |
| R1 | Achados 1–3 da r1. Cobrir as condições de resposta, de rodada para LOW e de união de F6 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    auto replies require a confirmed fix in the review act$' <<< "$o"); b=$(grep -c '^  ok    a behavioral LOW alone does not start a review round$' <<< "$o"); c=$(grep -c '^  ok    the F6 union requires preserving both sides$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | ec7e9a3b |
| R2 | Achados 1–2 da r2. Distinguir regras ativas de frases comentadas e aceitar a quebra de linha equivalente | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    commented guidance does not satisfy review and F6 checks$' <<< "$o"); b=$(grep -c '^  ok    reflow preserves the auto reply guidance check$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | e884ae3e |
| R3 | Achados 1–2 da r3. Validar prosa ativa e construir o controle de comentário sem depender das quebras do parágrafo | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    fenced examples do not satisfy review and F6 guidance checks$' <<< "$o"); b=$(grep -c '^  ok    commented reply control accepts equivalent paragraph wraps$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 3c126a37 |
| R4 | Achados 1–2 da r4. Validar cercas internas da lista de F6 e executar os controles sobre a confirmação já reformatada | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    a fence inside the F6 list item cannot satisfy its guard$' <<< "$o"); w=$(grep -c '^  ok    guidance controls accept an already reflowed source paragraph$' <<< "$o"); echo "$r $f $w"` → `0 1 1` | done | b81b72eb |
| R5 | Achado 1 da r5. Preservar o contexto do item de F6 após uma continuação de parágrafo sem recuo | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 fences survive a lazy continuation of the list paragraph$' <<< "$o"); echo "$r $n"` → `0 1` | done | de3c4c9a |
| R6 | Achado 1 da r6. Distinguir o marcador aparente na continuação aninhada da regra ativa de F6 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 ignores fenced examples after nested lazy prose$' <<< "$o"); echo "$r $n"` → `0 1` | done | f8666db5 |
| R7 | Achado 1 da r7. Distinguir os ordinais que continuam o parágrafo e ocultar o exemplo cercado de F6 | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 ignores a fenced guard after an ordinal paragraph continuation$' <<< "$o"); echo "$r $n"` → `0 1` | done | 1e3776ba |
| R8 | Achado 1 da r8. Excluir a condição de F6 exibida apenas em bloco de código recuado após marcador vazio | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    F6 ignores indented code after an empty list marker$' <<< "$o"); echo "$r $n"` → `0 1` | done | c44dd364 |

> As notas de execução ficam em `checkpoint-notas.md`, append-only. Depois da suíte inteira verde, no mesmo commit e com a árvore limpa, os Checks leem a saída que ela já produziu (ADR 0039). Não substituir o vermelho funcional por erro de infraestrutura.

## Insumos dos Checks da REVIEW (opcional)

Sem declaração de insumos. Rodar a suíte inteira primeiro e os Checks logo depois, no mesmo commit.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` para defeitos sanáveis, com regressão e nova passagem pela jornada afetada. A REVIEW acrescenta `R<n>` conforme o contrato do kit. Os consertos MEDIUM/LOW baratos requeridos da rodada ficam na mesma leva, com as provas correspondentes. Julgamentos humanos permanecem nos handoffs.
