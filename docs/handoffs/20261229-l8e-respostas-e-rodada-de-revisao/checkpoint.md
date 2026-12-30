---
missao: 20261229-l8e-respostas-e-rodada-de-revisao
atualizado: 2026-12-30 10:38
---

# Checkpoint — Respostas e rodada de revisão do worker

> **Este arquivo é lido por máquina.** Manter as cinco colunas e os tokens `pending`, `doing`, `done` e `blocked`. Cada célula de Check tem um único comando e uma única saída esperada entre crases. Nenhum pipe cru. A saída mesclada exige o padrão ancorado em `^  ok    `.
>
> Rodar uma suíte por vez, com `nice -n 10` na invocação externa. Nunca sobrepor ShellCheck avulso à suíte. Manter a captura inicial compartilhável dos três Checks do worker. O catálogo integral de mutantes fica para a rodada final da campanha.
>
> Atualizar a tabela por último, depois dos commits. A célula Commit recebe o SHA curto nu do conserto funcional. Associar os seis títulos e os respectivos commits de recibo ao Check correspondente na evidência de EXEC. Registrar em I4 a revisão conjunta da matriz de admissão descrita no plano.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Responder pela disposição e identificar a prova ausente | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    review replies match the verified disposition$' <<< "$o"); echo "$r $n"` → `0 1` | done | ac12dc8d |
| I2 | Esperar o recibo do head solicitado | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    codex wait follows the requested head$' <<< "$o"); echo "$r $n"` → `0 1` | done | 88962a8d |
| I3 | Exigir cada junção da rodada delta | `o=$(bash tests/check-worker.sh 2>&1); r=$?; n=$(grep -c '^  ok    delta readiness requires every reviewed junction$' <<< "$o"); echo "$r $n"` → `0 1` | done | 13b95c49 |
| I4 | Aplicar a admissão antes de R e F nos quatro textos | `p=(templates/todo.md templates/todo.pt-BR.md agents/sdd-reviewer.md agents/sdd-qa.md); d=$(git diff -w --numstat --diff-filter=M b884538f73cc1107bc9640e00c5fc321632b9cf7 -- "${p[@]}"); r=$?; n=$(awk '$1>0 {n++} END {print n+0}' <<< "$d"); git diff --check b884538f73cc1107bc9640e00c5fc321632b9cf7 -- "${p[@]}" >/dev/null; echo "$r $n $?"` → `0 4 0` | done | cd4d926b |
| F1 | Limitar as consultas de `codex-wait` ao saldo do pedido. Reprodução [F1 em 30-handoff-qa.md](30-handoff-qa.md#f1--a-consulta-ao-github-ultrapassa-o-prazo-do-pedido) | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    codex wait bounds slow API calls$' <<< "$o"); j=$(grep -c '^  ok    codex wait follows the requested head$' <<< "$o"); echo "$r $f $j"` → `0 1 1` | done | a87dab20 |
| R1 | Impedir que comentários HTML e marcadores por preencher satisfaçam a prova de uma junção. Achado #1 da [rodada r1](40-review-r1.md#achados-da-rodada). | `o=$(bash tests/check-worker.sh 2>&1); r=$?; a=$(grep -c "^  ok    junction readiness ignores commented evidence$" <<< "$o"); b=$(grep -c "^  ok    junction readiness rejects unfilled results$" <<< "$o"); j=$(grep -c "^  ok    delta readiness requires every reviewed junction$" <<< "$o"); echo "$r $a $b $j"` → `0 1 1 1` | done | c19e503f |
| F2 | simplificar e refazer a leitura de evidências da rodada. Reprodução [F2 em 30-handoff-qa.md](30-handoff-qa.md#f2--o-código-em-linha-oculta-resultados-válidos) | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    junction readiness preserves inline code$' <<< "$o"); a=$(grep -c '^  ok    junction readiness ignores commented evidence$' <<< "$o"); b=$(grep -c '^  ok    junction readiness rejects unfilled results$' <<< "$o"); j=$(grep -c '^  ok    delta readiness requires every reviewed junction$' <<< "$o"); echo "$r $f $a $b $j"` → `0 1 1 1 1` | done | 03f4b7c2 |
| F3 | simplificar e refazer a leitura de evidências da rodada. Reprodução [F3 em 30-handoff-qa.md](30-handoff-qa.md#f3--simplificar-e-refazer-a-leitura-de-evidências-da-rodada) | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    junction readiness distinguishes multiline code$' <<< "$o"); i=$(grep -c '^  ok    junction readiness preserves inline code$' <<< "$o"); a=$(grep -c '^  ok    junction readiness ignores commented evidence$' <<< "$o"); b=$(grep -c '^  ok    junction readiness rejects unfilled results$' <<< "$o"); j=$(grep -c '^  ok    delta readiness requires every reviewed junction$' <<< "$o"); d=$(grep -c '^  ok    review replies match the verified disposition$' <<< "$o"); echo "$r $f $i $a $b $j $d"` → `0 1 1 1 1 1 1` | done | fc48be6c |
| R2 | simplificar e refazer o reconhecimento de cercas na leitura de evidências da rodada. Achado #1 da [rodada r2](40-review-r2.md#achados-da-rodada). | `o=$(bash tests/check-worker.sh 2>&1); r=$?; f=$(grep -c '^  ok    junction readiness respects fences in lists$' <<< "$o"); j=$(grep -c '^  ok    delta readiness requires every reviewed junction$' <<< "$o"); echo "$r $f $j"` → `0 1 1` | done | 5cdb6bcf |

> As notas de execução ficam em `checkpoint-notas.md`, em modo append-only. O boot entrega as últimas notas pelo mecanismo do runner.

## Insumos dos Checks da REVIEW (opcional)

Nenhuma declaração de reúso seletivo. Os Checks funcionais exercitam fixtures, ferramentas e repositórios Git dinâmicos. I4 consulta o diff da árvore corrente. A REVIEW utiliza a rota normal de `--green` e os mecanismos de compartilhamento que o kit comprovar para o mesmo commit.

## Incrementos de fix (QA e REVIEW)

> A QA abre `F<n>` para defeito sanável admitido, com reprodução, teste de regressão e nova verificação da jornada atingida. A REVIEW abre `R<n>` para conserto requerido admitido, mantendo a regra de agrupamento dos achados baratos e a separação dos CRITICAL/HIGH.
>
> Aplicar a admissão antes de abrir a linha. Falha demonstrável apenas com erro injetado à mão, sem caminho de uso real, fica como limite registrado no relatório ou handoff. Segurança, perda de dados e aprovação sem medição em uso real preservam a exceção. A fase que encontra o defeito registra a evidência e o EXEC executa o conserto.
