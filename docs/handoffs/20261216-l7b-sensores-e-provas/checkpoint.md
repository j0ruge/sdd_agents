---
missao: 20261216-l7b-sensores-e-provas
atualizado: 2026-12-17 09:28
---

# Checkpoint — Sensores e provas de aceitação do L7b

| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Confirmar prontidão do processo residual | `o=$(bash tests/check-preflight.sh 2>&1); r=$?; n=$(grep -cx '^  ok    straggler fixture waits for the child executable before returning$' <<< "$o"); echo "$r $n"` → `0 1` | done | cf11fc37 |
| I2 | Identificar falhas de push e clone no preparo do remoto | `o=$(bash tests/check-gates.sh 2>&1); r=$?; a=$(grep -cx '^  ok    close fixture reports push failure before running close$' <<< "$o"); b=$(grep -cx '^  ok    close fixture reports clone failure before running close$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | f8251c56 |
| I3 | Conferir as duas pontas do rename no chapéu e na REVIEW | `h=$(bash tests/check-hat.sh 2>&1); x=$?; g=$(bash tests/check-gates.sh 2>&1); y=$?; a=$(grep -cx '^  ok    hat checks both paths of a renamed fixture file$' <<< "$h"); b=$(grep -cx '^  ok    review checks both paths of a renamed fixture file$' <<< "$g"); echo "$x $a $y $b"` → `0 1 0 1` | done | 8288eccf |
| I4 | Serializar as reservas e concluir o rollback antes de liberar a espera | `o=$(bash tests/check-adr.sh 2>&1); r=$?; a=$(grep -cx '^  ok    concurrent worktrees reserve distinct consecutive ADR ids$' <<< "$o"); b=$(grep -cx '^  ok    waiting allocator reuses the id after spec rollback$' <<< "$o"); echo "$r $a $b"` → `0 1 1` | done | efc6a28d |
| I5 | Corrigir e reexecutar a célula histórica dos 17 pares | `d=docs/handoffs/20261121-l5-saida-humana-e-contrato-do-runner; s=$d/check-i18.sh; c=$(awk -F'\174' '$2==" I18 "{print $4,$5,$6}' "$d/checkpoint.md"); want=$(printf ' \x60bash %s\x60 → \x6017\x60   done   a033008 ' "$s"); n=0; test "$c" = "$want" && n=$(bash "$s"); r=$?; echo "$r $n"` → `0 17` | done | 551df60b |
| I6 | Vincular os cinco itens aos commits e provar a baixa por ancestralidade | `s=docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh; n=0; bash "$s" --selftest >/dev/null && n=$(bash "$s"); r=$?; echo "$r $n"` → `0 5` | done | e3805ad5 |
| F1 | Isolar o Git da fixture de resoluções (`30-handoff-qa.md` § F1) | `s=docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh; o=$(bash "$s" --selftest-git-routing 2>&1); r=$?; n=$(grep -cx '^  ok    resolution selftest isolates inherited Git routing$' <<< "$o"); echo "$r $n"` → `0 1` | done | f428ab64 |
| R1 | Conferir renomes no índice, preservar ADR vinculado e revalidar a base do I6 | `h=$(bash tests/check-hat.sh 2>&1); x=$?; a=$(grep -cx '^  ok    hat checks both paths of a staged rename$' <<< "$h"); b=$(grep -cx '^  ok    hat separates pre-existing staged renames from session changes$' <<< "$h"); d=$(bash tests/check-adr.sh 2>&1); y=$?; c=$(grep -cx '^  ok    an interrupted allocator keeps an ADR already linked from its spec$' <<< "$d"); bash docs/handoffs/20261216-l7b-sensores-e-provas/check-resolutions.sh --selftest; z=$?; echo "$x $a $b $y $c $z"` → `0 1 1 0 1 0` | done | 0e9e18c4 |

## Insumos dos Checks da REVIEW (opcional)

Reexecutar as seis células. As fixtures dependem de processos, Git, worktrees ou histórico. O Check I6 acompanha também o TODO depois da integração.

## Incrementos de fix (QA e REVIEW)

QA e REVIEW acrescentam à tabela as linhas `F<n>` e `R<n>` exigidas pelos achados, com Check executável e commit de entrega. As notas de execução seguem o layout materializado pelo relay.
