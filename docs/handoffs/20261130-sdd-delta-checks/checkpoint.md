---
missao: 20261130-sdd-delta-checks
atualizado: 2026-12-09 21:40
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
| R3 | Conciliar a contagem dos achados abertos com o baseline de saúde | `bash tests/check-todo.sh --findings-baseline TODO.md tests/health-baseline.txt` → `ok findings baseline matches the open count` | done | fd03d2d50689b344316945f84e35bc41899ac510 |
| R4 | Alinhar o Check de R3 ao formato e à unicidade do baseline de saúde | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review Check rejects conflicting todo-findings entries$' <<< "$o"); b=$(grep -c '^  ok    review Check accepts todo-findings with a trailing comment$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | bffdad64 |
| R20 | Conferir o baseline por contrato de dados compartilhado entre saúde e replay | `o=$(bash tests/check-health.sh 2>&1); r=$?; a=$(grep -c '^  ok    review Check validates findings baseline from fixture files$' <<< "$o"); echo "$r $a"` → `0 1` | done | fd03d2d50689b344316945f84e35bc41899ac510 |
| R21 | Admitir a suíte da REVIEW pelo checkout e pelo diretório de missão selecionados | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker review-suite respects checkout ownership and mission identity$' <<< "$o"); echo "$r $a"` → `0 1` | done | c796fb5fbb4af16fe08c7b7da7cd847fc1a219e8 |
| R22 | Manter a mesma regra de stdout na execução e na prova reutilizável do Check | `o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    selective review leaves blank output without reusable evidence$' <<< "$o"); echo "$r $a"` → `0 1` | done | 176ad6cd14d4fdc50ddd3e52bc3b876ba9b0ee70 |
| R23 | Medir a fixture nominal de REVIEW com o sensor no modo do catálogo | `o=$(SDD_MUTANT=1 SDD_MUTANT_FIRST='' bash tests/check-codex-runner.sh 2>&1); r=$?; a=$(grep -c '^  ok    review reuses only a verified full suite on the same head$' <<< "$o"); echo "$r $a"` → `0 1` | done | 83e13512ee17edfc507376a0d3e113ff53b0521b |
| R24 | Medir a fixture nominal do worker com o sensor no modo do catálogo | `o=$(SDD_MUTANT=1 SDD_MUTANT_FIRST='' bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c '^  ok    worker measures review integration on the exact PR head$' <<< "$o"); echo "$r $a"` → `0 1` | done | 596a543aa28cadc9dc74330055101e8220087b2b |
| R25 | Alinhar a cadeia de Checks ao formato do relatório e conservar os recibos de cada execução | `o=$(bash tests/check-checkpoint.sh --selftest 2>&1); r=$?; a=$(grep -c '^  ok    selective review accepts quoted commits and ignores Markdown examples$' <<< "$o"); echo "$r $a"` → `0 1` | done | 65913bc935cff2be549439c15736d55406bb4dfb |


Os Checks históricos de R5 a R19 estão em [checkpoint-notas.md](checkpoint-notas.md#replay-atual-e-provas-históricas). R20 cobre o contrato de dados em vigor.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` por correção sanável, com teste de regressão e nova execução da jornada afetada. A REVIEW acrescenta `R<n>` conforme a gravidade e registra a evidência no relatório da rodada. As linhas novas entram na mesma tabela com status `pending`. O executor fecha cada linha com o Check medido e o SHA da entrega.
