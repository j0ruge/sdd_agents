---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b9d4-d3e8-7381-8e66-3dc52b1f77f1
data: 2026-12-27 20:31
gate: Em f5acb62205eccb41f34c4ae36b6396ecb050488f, tests/run-all.sh retornou rc 0 e suite green com 204 provas do worker em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-201934-lWqGcG.log. O recorte de tests/check-worker.sh em O que foi feito retornou rc 0 com 19 provas no original e 13 em cada variante. pr-ready recusou thread_A resolvido por terceiro sem resposta posterior do autor, e review-findings --resolve registrou uma única resposta no caso autorizado, comprovada na releitura e na retomada. bash /tmp/sdd-l7e-exec-r7.UOGtF1/repro.sh saiu com rc 0. A condição cercada de F6 acionou o diagnóstico de condição ausente, e a condição ativa deu saída vazia. bash tests/check-kaizen.sh saiu com rc 0. sdd run e sdd status orientaram pr-ready e a retomada de review abaixo de A com PR aberto, exibiram PR merged e sdd close com PR integrado e PR closed com PR encerrado sem merge. bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md retornou rc 0 com dez Checks verdes, F1 0 1 0 e R7 0 1.
qa_tested_head: f5acb62205eccb41f34c4ae36b6396ecb050488f
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas após R7, com GitHub simulado e dez Checks verdes.
O ciclo teve um achado de QA, corrigido e retestado em F1. Zero achados novos, specs de navegador ou decisões humanas de QA.

> **Depois desta sessão:** `f461b3f8` alterou só o sensor das orientações e o texto do roteiro. `bin/` é
> idêntico ao que a QA percorreu em `f5acb622`. A QA não foi repetida. O recorte por número de linha
> de `tests/check-worker.sh`, abaixo, vale para o commit avaliado, não para o atual.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Último commit avaliado** `f5acb62205eccb41f34c4ae36b6396ecb050488f`.
- **Árvore de trabalho** limpa durante a suíte e os retestes.
- **Suíte** `tests/run-all.sh`, rc 0, `suite green` e 204 provas do worker. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-201934-lWqGcG.log)
- **E2E** Jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — Na fixture, `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 e `not-ready threads` após resolução por terceiro sem participação posterior do autor. Um comentário inicial do autor ou uma resposta posterior de outra conta mantiveram a recusa. Resolução pelo autor ou resposta dele em página posterior devolveu `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` terminou com rc 0 e registrou uma chamada `reply thread_A <sha>` na fixture autorizada. A releitura confirmou a resposta exata no mesmo thread, ainda encerrado pelo bot. A retomada terminou com rc 0 e manteve uma única escrita acumulada.
- `7b4ef0a9` e `38a0664d` — Na fixture de `tests/check-kaizen.sh`, `sdd run 20260102-donemission` e `sdd status 20260102-donemission` concluíram com PR aberto e orientaram `pr-ready` no HEAD publicado. Com piso B, ambos indicaram retomar `review` abaixo de A. O piso A recusou a rodada B mais nova. Com `MERGED`, ambos exibiram `PR merged` e indicaram `sdd close`. Com `CLOSED`, ambos exibiram `PR closed`. O `run` preservou o lembrete de kaizen. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)
- `1e3776ba` — Em `TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 30s nice -n 10 bash /tmp/sdd-l7e-exec-r7.UOGtF1/repro.sh`, as duas entradas têm `2.` na continuação do parágrafo. O Markdown-it identificou a condição de F6 apenas na cerca na primeira, e na cerca e no parágrafo ativo na segunda. O sensor devolveu apenas `conflict: bounded F6 union` na primeira e saída vazia na segunda. O comando saiu com rc 0. [Reprodução da REVIEW r7](40-review-r7.md#reprodução-independente)

Execute o recorte abaixo na raiz do kit. As 19 provas do original incluem as duas jornadas do worker. As 13 provas de cada variante íntegra cobrem as regras do procedimento, inclusive R7 após duas quebras de linha equivalentes da confirmação e uma continuação sem recuo no item de F6. Os quatro comandos retornaram rc 0.

```bash
set -o pipefail
qa_worker_slice() {
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  sed -n '497,552p' tests/check-worker.sh
  if [ "$1" = original ]; then
    sed -n '993,1011p;1700,1955p;3373,3444p;3491,3994p' tests/check-worker.sh
  fi
  sed -n '4522p;4588,4594p' tests/check-worker.sh
  cat <<'SOURCE'
COMMAND="$ROOT/commands/sdd-worker.md"
case "$1" in
  worker) sed 's/^Before asking the worker to reply,/Before asking the worker\nto reply,/' "$COMMAND" > "$BOX/input.md" ;;
  the) sed 's/^invoking the write\.$/invoking the\nwrite./' "$COMMAND" > "$BOX/input.md" ;;
  f6) sed '/^   Merge that row by union only when it preserves/i\
   The exception applies to one row.\nThis prose continues the same list item.' "$COMMAND" > "$BOX/input.md" ;;
esac
if [ "$1" != original ]; then
  cmp -s "$COMMAND" "$BOX/input.md" && exit 2
  COMMAND="$BOX/input.md"
fi
SOURCE
  sed -n '/^reply_guidance=/,/^# The review act reads/{ /^# The review act reads/d; p; }' tests/check-worker.sh
  printf '%s\n' 'printf "%s: %s provas, %s falhas\n" "$1" "$PROBES" "$fails"' '(( PROBES == $2 && fails == 0 ))'
}
for variant in original worker the f6; do
  expected=13
  [ "$variant" != original ] || expected=19
  qa_worker_slice "$variant" | bash -n &&
    qa_worker_slice "$variant" | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash -s -- "$variant" "$expected" ||
    exit "$?"
done
```

Na árvore avaliada, `TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-kaizen.sh` retornou rc 0. As asserções `run and status point to review below A`, `run and status reflect the merged PR` e `run and status reflect the closed PR` passaram.

`TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 125s nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` reutilizou as saídas de `check-worker.sh` e `check-kaizen.sh` da suíte verde deste commit e executou o trecho de F1 abaixo. Retornou rc 0 com I1 `0 1`, I2 `0 1 0 1`, F1 `0 1 0`, R1 `0 1 1 1`, R2–R4 `0 1 1` e R5–R7 `0 1`.

Os registros do reteste estão em `/tmp/sdd-l7e-qa-r7.oyVIYJ` (`jornadas-worker.log`, `kaizen.log`, `checks.log`, `repro-r7.log` e `repro-f1.log`).

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, F1 e R1–R7 em `done`, com dez Checks verdes. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-201934-lWqGcG.log) | `suite green` e 204 provas do worker no commit avaliado. |
| [Handoff de execução](20-handoff-exec.md#retorno-da-review-r7--r7) | Classificação dos ordinais, controles e evidência de regressão de R7. |
| [Reprodução independente](40-review-r7.md#reprodução-independente) | Distingue a condição cercada de F6 da condição ativa após a cerca. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução original e reteste após R7. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Orientações sobre confirmação do conserto, LOW, F6 e diário. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste após R7 em `f5acb62205eccb41f34c4ae36b6396ecb050488f`, com a árvore limpa. O Check retornou `0 1 0`. O trecho abaixo saiu com rc 0. Com `MERGED`, ambos os verbos saíram com rc 0, exibiram `pipeline complete — PR merged.` e indicaram `after the merge: sdd close 20260102-donemission`. A regressão em `tests/check-kaizen.sh` também confirmou `PR merged: https://example.com/pr/1` na linha do gate de `status`, o PR aberto em rodadas A e B e o estado `CLOSED`.

Execute da raiz do kit. Os cenários de controle usam PR aberto nas rodadas A e B. Na variação integrada, rc 2 identifica falha de montagem ou de chegada ao fim da jornada. Rc 1 identifica a afirmação incorreta. Após o conserto, o replay deve dar rc 0.

~~~bash f1
{
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  git show 561d971a45e195b5c158dbe103ba702dd842c16a:tests/check-kaizen.sh |
    sed -n '31,65p;1020,1094p;1287,1330p;1368,1390p' |
    sed '/^gh_stub_confirms_pr$/a loud_stub\ncp "$OUTSIDE/stub/claude" "$OUTSIDE/stub/codex"'
  cat <<'QA'
(( fails == 0 )) || exit 2

sed -i 's/\\nOPEN\\n/\\nMERGED\\n/' "$OUTSIDE/stub/gh"
pr_state="$(cd "$FIX" && gh pr view https://example.com/pr/1 --json url,state,headRefOid | sed -n '2p')"
test "$pr_state" = MERGED || exit 2
for verb in run status; do
  out="$(cd "$FIX" && REVIEW_PROSE_MIN_GRADE=B "$KSDD" "$verb" 20260102-donemission 2>&1)"
  rc=$?
  printf '%s %s rc=%s\n' "$pr_state" "$verb" "$rc"
  grep -E 'pipeline complete|after the merge: sdd close|[[:space:]]PR[[:space:]]+PR open' <<< "$out"
  [ "$rc" -eq 0 ] && grep -qF 'pipeline complete' <<< "$out" &&
    grep -qF 'sdd close 20260102-donemission' <<< "$out" || exit 2
  assert_eq "$verb does not say the merged PR is open" 0 \
    "$(grep -icE 'pipeline complete.*PR open|[[:space:]]PR[[:space:]]+PR open:' <<< "$out")"
done
(( fails == 0 ))
QA
} | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 90s nice -n 10 bash
~~~

## Boot da próxima fase

> **Histórico.** A reprodução da r7 e o recorte leem `reply_guidance=`, que saiu com R2 a R8. Eles só rodam num checkout de `f5acb622`. Hoje valem os quatro Checks do checkpoint.

Para REVIEW, leia o [checkpoint](checkpoint.md) e a [entrega de R7](20-handoff-exec.md#retorno-da-review-r7--r7). Confira o delta de `1e3776ba` em `tests/check-worker.sh` e repita a [reprodução da REVIEW r7](40-review-r7.md#reprodução-independente) na raiz do kit. A condição de F6 na cerca deve produzir apenas `conflict: bounded F6 union`. A condição ativa após a cerca deve dar saída vazia. O [recorte](#o-que-foi-feito) cobre as jornadas do worker e os controles anteriores. `bash tests/check-kaizen.sh` cobre os três estados do PR. A entrada [F1](#f1--pr-integrado-aparece-como-aberto) mantém o trecho executado pelo Check.

## Pendências / Decisions for a Human

Nenhuma decisão humana originada na QA.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição corresponde a um conserto cabe ao ato `review`.
- F6 e o diário foram verificados no procedimento e nas variantes do sensor.
- F1 tem reprodução neste handoff. O registro em `docs/qa/bugs/` tem zero bugs abertos e zero vínculos com F1.

## Achados fora de escopo

Nenhum achado novo nesta revalidação. A REVIEW r1 registrou a transição contraditória do procedimento para PR integrado ou encerrado no item **O procedimento trata todo `run` com rc 0 como PR aberto**. [TODO.md](../../../TODO.md#comentário-e-registro)
