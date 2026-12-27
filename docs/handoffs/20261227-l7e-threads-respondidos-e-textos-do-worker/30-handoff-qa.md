---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b9a1-f6bd-7550-841c-0b4f2180f88a
data: 2026-12-27 19:35
gate: Em 2ca5a005aea414de5e15ccdebd25bce5f5e1aaae, tests/run-all.sh retornou rc 0 e suite green com 203 provas do worker, em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-192400-DIOY16.log. O recorte de tests/check-worker.sh em O que foi feito retornou rc 0 com 18 provas no original e 12 em cada variante. pr-ready recusou thread_A sem resposta posterior do autor e review-findings --resolve gravou uma única resposta no caso autorizado, inclusive após a retomada. O bloco de reprodução da REVIEW r6 retornou rc 0. As três condições cercadas geraram somente conflict: bounded F6 union e as três condições ativas deram saída vazia. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-kaizen.sh retornou rc 0. run e status orientaram pr-ready e a retomada de review abaixo de A com PR aberto, PR merged e sdd close após a integração e PR closed quando encerrado sem merge. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 90s nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md retornou rc 0 com nove Checks verdes, F1 0 1 0 e R6 0 1.
qa_tested_head: 2ca5a005aea414de5e15ccdebd25bce5f5e1aaae
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas após R6 com GitHub simulado. Os nove Checks passaram.
O ciclo teve um achado de QA, encaminhado como F1, corrigido e retestado. Zero achados novos.
Zero specs de navegador e zero decisões humanas de QA.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Último commit avaliado** `2ca5a005aea414de5e15ccdebd25bce5f5e1aaae` (`docs(exec): registra as provas de R6 e fecha o incremento`).
- **Árvore de trabalho** limpa durante as medições.
- **Suíte** `tests/run-all.sh` registrou `suite green`, com 203 provas do worker. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-192400-DIOY16.log)
- **E2E** Jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — Na fixture, `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução por terceiro sem participação posterior do autor. A abertura do thread pelo autor e a resposta posterior de outra conta também foram recusadas. Resolução pelo autor e resposta dele em página posterior devolveram `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` registrou uma chamada `reply thread_A <sha>` no caso autorizado. A releitura confirmou o texto exato no mesmo thread, ainda encerrado pelo bot. A retomada terminou com rc 0 e uma única escrita acumulada.
- `7b4ef0a9` e `38a0664d` — Pela fixture de `tests/check-kaizen.sh`, `sdd run 20260102-donemission` e `sdd status 20260102-donemission` concluíram com PR aberto e orientaram `pr-ready` no HEAD publicado. Com piso B, ambos indicaram retomar `review` abaixo de A. O piso A recusou a rodada B mais nova. Com `MERGED`, ambos exibiram `PR merged` e indicaram `sdd close`. Com `CLOSED`, ambos exibiram `PR closed`. O `run` preservou o lembrete de kaizen. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)
- `ec7e9a3b`, `e884ae3e`, `3c126a37` e `b81b72eb` — As provas do procedimento confirmaram a verificação do conserto antes da resposta, o LOW de comportamento na rodada corrente, o diário fora das árvores durante o run e os limites da união de F6. As cópias com regras comentadas ou cercadas apontaram a condição ausente, inclusive após mover as quebras da confirmação.
- `de3c4c9a` — Com uma linha sem recuo continuando o parágrafo do item de F6, a cerca de quatro espaços que oculta a condição produziu apenas `conflict: bounded F6 union`. A condição em prosa após o fechamento e as variantes que encerram o item com um novo bloco passaram.
- `f8666db5` — As seis entradas do bloco em [Reprodução independente](40-review-r6.md#reprodução-independente) passaram. A condição dentro da cerca gerou somente `conflict: bounded F6 union`, tanto com texto simples quanto com `-` e `2.` na continuação aninhada. A condição ativa após a cerca deu saída vazia nas três entradas.

Na raiz do kit, execute o recorte abaixo. A entrada original cobre as duas jornadas do worker e as regras do procedimento. As outras três entradas reaplicam as provas do procedimento sobre duas quebras equivalentes e sobre o item de F6 com uma continuação sem recuo. Os quatro comandos retornaram rc 0, com 18 provas no original e 12 em cada variante.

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
  sed -n '4741,5075p' tests/check-worker.sh
  printf '%s\n' 'printf "%s: %s provas, %s falhas\n" "$1" "$PROBES" "$fails"' '(( PROBES == $2 && fails == 0 ))'
}
for variant in original worker the f6; do
  expected=12
  [ "$variant" != original ] || expected=18
  qa_worker_slice "$variant" | bash -n &&
    qa_worker_slice "$variant" | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash -s -- "$variant" "$expected" ||
    exit "$?"
done
```

Na mesma árvore limpa, `TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-kaizen.sh` retornou rc 0 com as três asserções `run and status point to review below A`, `run and status reflect the merged PR` e `run and status reflect the closed PR`.

`TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 90s nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` reutilizou a saída verde da suíte deste commit, reexecutou o trecho de F1 abaixo e retornou rc 0. I1 deu `0 1`, I2 `0 1 0 1`, F1 `0 1 0`, R1 `0 1 1 1`, R2, R3 e R4 `0 1 1` e R5 e R6 `0 1`. Os comandos `bash tests/check-todo.sh --anchors TODO.md`, `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --resolved TODO.md` saíram com rc 0, com 43 âncoras válidas e os cinco marcadores de resolução da missão.

Os registros desta rodada estão em `/tmp/sdd-l7e-qa-r6.ZuPZ9h` (`jornadas-worker.log`, `repro-r6.log`, `repro-f1.log`, `kaizen.log` e `checks.log`).

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, F1 e R1–R6 em `done`, com os nove Checks verdes. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-192400-DIOY16.log) | `suite green` e as 203 provas do worker no commit avaliado. |
| [Handoff de execução](20-handoff-exec.md#retorno-da-review-r6--r6) | Regressão e controles da continuação aninhada de F6. |
| [Reprodução independente](40-review-r6.md#reprodução-independente) | Seis entradas que distinguem a condição cercada da condição ativa após a cerca. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução original e reteste após R6. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Orientações sobre confirmação do conserto, LOW, F6 e diário. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste após R6 em `2ca5a005aea414de5e15ccdebd25bce5f5e1aaae`, com a árvore limpa. O Check retornou `0 1 0`. O trecho abaixo saiu com rc 0 e a regressão de `tests/check-kaizen.sh` passou. Em `MERGED`, `sdd run` e `sdd status` saíram com rc 0, exibiram `pipeline complete — PR merged.` e indicaram `after the merge: sdd close 20260102-donemission`. O sensor confirmou `PR merged: https://example.com/pr/1` na linha do gate de `status`, além dos controles `OPEN` em A e B e `CLOSED`.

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

Leia o [checkpoint](checkpoint.md) e a [entrega de R6](20-handoff-exec.md#retorno-da-review-r6--r6). Confira o delta de `f8666db5` em `tests/check-worker.sh` e execute o bloco da [reprodução independente da REVIEW r6](40-review-r6.md#reprodução-independente) na raiz do kit. As três condições cercadas devem produzir somente `conflict: bounded F6 union`. As três condições ativas devem dar saída vazia. O recorte em [O que foi feito](#o-que-foi-feito) repete as jornadas do worker e os controles anteriores. `bash tests/check-kaizen.sh` cobre PR aberto, integrado e encerrado. A seção [F1](#f1--pr-integrado-aparece-como-aberto) guarda o trecho executado pelo Check.

## Pendências / Decisions for a Human

Nenhuma decisão humana originada na QA.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição corresponde a um conserto cabe ao ato `review`, conforme o plano.
- F6 e o diário foram verificados no procedimento e nas variantes do sensor.
- F1 tem reprodução neste handoff. O registro em `docs/qa/bugs/` tem zero bugs abertos e zero vínculos com F1.

## Achados fora de escopo

A REVIEW r1 registrou a transição contraditória do procedimento para PR integrado ou encerrado no item **O procedimento trata todo `run` com rc 0 como PR aberto**. [TODO.md](../../../TODO.md#comentário-e-registro)
