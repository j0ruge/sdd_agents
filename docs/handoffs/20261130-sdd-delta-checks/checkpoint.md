---
missao: 20261130-sdd-delta-checks
atualizado: 2026-12-08 18:46
---

# Checkpoint — Replay seletivo dos Checks e reúso da suíte na REVIEW

> O runner lê a tabela abaixo. Após o commit da entrega, registrar seu SHA nu na coluna Commit e atualizar o status por último. O plano contém as condições de aceite do piloto e a verificação end-to-end.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Provar a seleção por Check e demonstrar economia no piloto real da L5c | `o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    selective review replays every check without valid input evidence$' <<< "$o"); echo "$r $a"` → `0 1` | done | e0f69ebc |
| I2 | Integrar o replay à REVIEW e provar continuidade, falha e integração no SHA exato | `o=$(bash tests/check-codex-runner.sh 2>&1); r=$?; a=$(grep -c '^  ok    review rounds preserve original evidence and exact-head integration$' <<< "$o"); o=$(bash tests/check-worker.sh 2>&1); q=$?; b=$(grep -c '^  ok    worker measures review integration on the exact PR head$' <<< "$o"); echo "$r $a $q $b"` → `0 1 0 1` | done | 411541b2 |
| I3 | Reaproveitar a suíte integral da REVIEW com prova do mesmo SHA | `o=$(bash tests/check-codex-runner.sh 2>&1); r=$?; a=$(grep -c '^  ok    review reuses only a verified full suite on the same head$' <<< "$o"); o=$(bash tests/check-worker.sh 2>&1); q=$?; b=$(grep -c '^  ok    worker keeps published head testing independent of review reuse$' <<< "$o"); echo "$r $a $q $b"` → `0 1 0 1` | done | a6160196 |
| R1 | Recusar prova da suíte quando bytes ou permissões efetivos mudam no mesmo SHA | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker rejects suite proof after checkout mode or byte drift$' <<< "$o"); b=$(grep -c '^  ok    worker keeps published head testing independent of review reuse$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 0da06123 |
| R2 | Aceitar caminhos equivalentes para o diretório da missão em review-suite | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker review-suite accepts equivalent mission directory paths$' <<< "$o"); b=$(grep -c '^  ok    worker measures review integration on the exact PR head$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 6b659157 |
| R3 | Conciliar a contagem dos achados abertos com o baseline de saúde | `o=$(bash tests/check-todo.sh --count TODO.md 2>&1); r=$?; a=$(awk -v expected="todo-findings $o" -f tests/check-findings-baseline.awk tests/health-baseline.txt); echo "$r $a"` → `0 1` | done | 50ca7725 |
| R4 | Alinhar o Check de R3 ao formato e à unicidade do baseline de saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review Check rejects conflicting todo-findings entries$' <<< "$o"); b=$(grep -c '^  ok    review Check accepts todo-findings with a trailing comment$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | bffdad64 |
| R5 | Fazer a regressão de saúde acusar a perda do validador na célula de R3 | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a"` → `0 1` | done | 6bc66ad2 |
| R6 | Aceitar no teste de saúde o cabeçalho de checkpoint que o replay aceita | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); b=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 12b1a93e |
| R7 | Fazer o teste de saúde ignorar tabelas de exemplo em blocos de código do checkpoint | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); b=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); c=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c"` → `0 1 1 1` | done | e20d2bb2 |
| R8 | Exigir que a sonda de saúde leia R3 na tabela de incrementos | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check requires an active increment table row$' <<< "$o"); b=$(grep -c '^  ok    R3 health check ignores quoted checkpoint tables$' <<< "$o"); c=$(grep -c '^  ok    R3 health check accepts supported checkpoint header spacing$' <<< "$o"); e=$(grep -c '^  ok    review health regression detects a disconnected R3 check$' <<< "$o"); echo "$r $a $b $c $e"` → `0 1 1 1 1` | done | ed43fda6 |
| R9 | Respeitar os limites de lista e de tabela na leitura de R3 pela saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; n=$(grep -c '^  ok    R3 health check keeps Markdown list and table boundaries$' <<< "$o"); echo "$r $n"` → `0 1` | done | f2c3d225 |
| R10 | Distinguir a continuação de um parágrafo de lista e preservar R3 antes de uma linha de hífens da tabela | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    R3 health check ignores lazy list paragraphs$' <<< "$o"); b=$(grep -c '^  ok    R3 health check keeps rows before delimiter-like table data$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | f1c35db7 |

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` por correção sanável, com teste de regressão e nova execução da jornada afetada. A REVIEW acrescenta `R<n>` conforme a gravidade e registra a evidência no relatório da rodada. As linhas novas entram na mesma tabela com status `pending`. O executor fecha cada linha com o Check medido e o SHA da entrega.
