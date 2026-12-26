---
missao: 20261226-l9c-menos-codigo-e-menos-repeticao
atualizado: 2026-12-26 20:38
---

# Checkpoint — Menos código e menos repetição

> A tabela é lida pelo runner. Atualizar o status e o SHA curto sem crases depois do commit, como último ato do incremento. Estados válidos `pending`, `doing`, `done` e `blocked`. As notas de execução ficam em `checkpoint-notas.md` quando o layout separado estiver materializado.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Reusar a saída elegível da suíte verde | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: green suite reuse passes one hit and four fallbacks$' <<< "$o"); echo "$r $n"` → `0 1` | done | 0cfb81fd |
| I2 | Simplificar os quatro chapéus e alinhar os sete pontos de entrada | `o=$(bash tests/check-hat.sh 2>&1); r=$?; n=$(grep -c '^  ok    hat: four roles apply KISS and seven entry points filter findings$' <<< "$o"); echo "$r $n"` → `0 1` | done | 4520c280 |
| I3 | Repetir uma vez só o passo que excedeu o prazo | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: only a real timeout retries once outside mutants and skips reuse$' <<< "$o"); echo "$r $n"` → `0 1` | done | d7844c12 |
| F1 | Corrigir a classificação de saída 124 por conta própria antes do prazo. Repetir a jornada CLI de `30-handoff-qa.md`, seção F1, em série, em paralelo e em mutante | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a sensor exiting 124 before its deadline never retries$' <<< "$o"); echo "$r $n"` → `0 1` | done | 75c5a4a8 |
| R1 | Impedir falso verde quando uma suíte posterior vermelha disputa a publicação com uma anterior verde. Repetir a jornada concorrente de `40-review-r1.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a newer red suite invalidates an older concurrent run$' <<< "$o"); echo "$r $n"` → `0 1` | done | 2bb0a4a1 |
| R2 | Medir o isolamento do reúso entre dois checkouts limpos com o mesmo SHA. Repetir a jornada de isolamento de `40-review-r1.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a green suite cannot answer Checks of another checkout$' <<< "$o"); echo "$r $n"` → `0 1` | done | c53dc75d |
| R3 | Trocar o ponteiro e a trava de publicação por uma captura única. A suíte nova apaga as anteriores, e duas capturas juntas não respondem. Fecha o achado de `40-review-r2.md` sem trava que possa falhar | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: two suite captures at once answer no Check$' <<< "$o"); echo "$r $n"` → `0 1` | done | 88ca5fb9 |
| F2 | Impedir que uma suíte anterior ainda preparando a captura responda depois de uma posterior vermelha em série. Repetir os replays paralelo e a frio de `30-handoff-qa.md`, seção F2 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a newer serial red suite invalidates an older run still preparing its capture$' <<< "$o"); echo "$r $n"` → `0 1` | done | 68bccf0d |
| R4 | Impedir que uma suíte serial vermelha deixe prova verde antiga elegível quando perder acesso à listagem durante a invalidação. Repetir a jornada e o controle íntegro de `40-review-r3.md` | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: an unreadable capture directory cannot preserve stale suite proof$' <<< "$o"); echo "$r $n"` → `0 1` | done | 1100cfc7 |
| F3 | Impedir falso verde quando a reserva e a invalidação falham na suíte serial posterior. Repetir o controle íntegro e os replays paralelo e a frio de `30-handoff-qa.md`, seção F3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    surface: a failed reservation and invalidation cannot preserve stale suite proof$' <<< "$o"); echo "$r $n"` → `0 1` | pending | — |

## Insumos dos Checks da REVIEW (opcional)

Sem declaração de insumos para replay seletivo entre commits. As sondas leem fixtures dinâmicas e estado do Git. A REVIEW executa as células e preserva os registros `sdd:check-evidence` da rodada. O reúso da saída de um sensor da suíte verde do mesmo commit segue o contrato de I1 e I3.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` à tabela para defeito sanável, com teste de regressão e nova execução da jornada afetada. A REVIEW acrescenta `R<n>` conforme o contrato da rodada, reunindo correções baratas exigidas quando couber. Cada linha mantém um Check executável com a aprovação ancorada e sem pipe na célula. Ao chegar ao terceiro conserto da mesma parte, parar para redesenhar com as provas anteriores. Achados fora do escopo seguem a admissão definida em I2. Questões de julgamento seguem para o handoff da fase.
