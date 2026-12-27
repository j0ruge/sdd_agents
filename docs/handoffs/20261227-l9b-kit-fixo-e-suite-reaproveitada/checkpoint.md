---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
atualizado: 2026-12-27 07:38
---

# Checkpoint — Kit fixo por corrida e suíte reaproveitada

> O runner lê a tabela abaixo. Cada incremento termina com o commit e, por último, a atualização do status e do SHA curto nu. As evidências de execução ficam em `checkpoint-notas.md`, append-only, quando materializado pelo relay. A primeira medição vermelha dos Checks completos cabe ao aceite regular do plano.

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Reusar a suíte verde nos gates da mesma corrida do kit | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; n=$(grep -c '^  ok    kit gates reuse only a clean mission delta in one run$' <<< "$o"); echo "$r $n"` → `0 1` | done | cab0ca90 |
| I2 | Fixar o kit de projetos em run, retry e close | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; n=$(grep -c '^  ok    project runs pin one clean kit and guard linked agents$' <<< "$o"); echo "$r $n"` → `0 1` | done | 66d9ef91 |
| F1 | Recusar cópia manual suja e repetir a jornada com cópia limpa (F1 de `30-handoff-qa.md`) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; d=$(grep -c '^  ok    dirty manual kit is refused before a project session$' <<< "$o"); c=$(grep -c '^  ok    clean manual kit admits a project run without another copy$' <<< "$o"); echo "$r $d $c"` → `0 1 1` | done | 61538a05 |
| R1 | Isolar o checkout principal com HEAD destacado em corridas de projeto (achado 1 da r1) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    detached primary kit uses a clean managed copy$' <<< "$o"); b=$(grep -c '^  ok    detached primary origin edit leaves the project run uninterrupted$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 05a8119d |
| R2 | Vincular as provas de review-ci e da autorização delegada de I1 e I2 (achados 2 e 3 da r1) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; a=$(grep -c '^  ok    review-ci measures the published head independently of gate reuse$' <<< "$o"); b=$(grep -c '^  ok    pinned kit preserves the delegated grant through coordinated admission$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | 28fce735 |
| F2 | Medir os três gates do projeto com instalação local sem Git (F2 de `30-handoff-qa.md`) | `o=$(bash tests/check-autonomy.sh 2>&1); r=$?; p=$(grep -c '^  ok    nested plain kit uses fresh project gate tests$' <<< "$o"); i=$(grep -c '^  ok    kit gates reuse only a clean mission delta in one run$' <<< "$o"); echo "$r $p $i"` → `0 1 1` | done | 43ee0328 |

## Insumos dos Checks da REVIEW (opcional)

Sem declaração de insumos para reaproveitamento seletivo entre commits. As duas sondas exercitam processos filhos, repositórios temporários, ledger, permissões e estado dinâmico do Git. A execução compartilhada que o leitor já permite no mesmo commit continua disponível sob as regras existentes.

## Incrementos de fix (QA e REVIEW)

A QA acrescenta `F<n>` à tabela para cada defeito sanável, com teste de regressão e nova caminhada da jornada impactada. Julgamento humano vai para as pendências do handoff de QA.

A REVIEW acrescenta `R<n>` para cada correção CRITICAL/HIGH exigida. Agrupa os MEDIUM/LOW baratos requeridos por rodada, com uma prova por achado. Respeitar o aceite funcional com nota A e a admissão de achados em `TODO.md`. Ao terceiro conserto da mesma parte, parar e redesenhar com a evidência dos dois anteriores.
