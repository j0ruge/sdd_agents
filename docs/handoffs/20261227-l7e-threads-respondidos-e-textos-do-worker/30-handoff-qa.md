---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b948-3010-7f90-99d2-876e242a87e0
data: 2026-12-27 17:57
gate: Em 91ec32e63825a39d7ff2e488e8f7ce8649f0b389, tests/run-all.sh retornou rc 0 com suite green e 201 provas do worker em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-174544-C4nUnz.log. O recorte de tests/check-worker.sh em O que foi feito retornou rc 0 nas três entradas, com 16 provas no original e 10 em cada quebra equivalente. pr-ready recusou thread_A sem participação do autor, e review-findings --resolve respondeu uma vez ao bot na jornada autorizada, com o thread ainda fechado e sem duplicata na retomada. Em R4 a cerca relativa ao item de F6 produziu só o diagnóstico de união limitada, e comentar ou cercar a confirmação reformatada produziu só o diagnóstico da confirmação. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-kaizen.sh retornou rc 0. run e status orientaram pr-ready para PR aberto, review se a nota ficar abaixo de A, e exibiram PR merged e sdd close após a integração. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md retornou rc 0 com sete Checks verdes, F1 0 1 0 e R4 0 1 1.
qa_tested_head: 91ec32e63825a39d7ff2e488e8f7ce8649f0b389
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas após R4 com GitHub simulado. Os sete Checks passaram.
O ciclo teve um achado de QA, encaminhado como F1, corrigido e retestado. Zero achados novos.
Zero specs de navegador e zero decisões humanas de QA.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Commit avaliado** `91ec32e63825a39d7ff2e488e8f7ce8649f0b389`, que inclui R4 (`b81b72eb`).
- **Árvore de trabalho** limpa durante as medições.
- **Suíte** `tests/run-all.sh` registrou `suite green`, com 201 provas do worker no commit avaliado. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-174544-C4nUnz.log)
- **E2E** Jornadas de terminal, com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução por terceiro sem participação posterior do autor. O comentário inicial do autor e a resposta posterior de outra conta foram recusados. Resolução pelo autor e resposta dele em página posterior devolveram `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` registrou uma chamada `reply thread_A <sha>` no caso autorizado. A releitura confirmou o texto exato no mesmo thread, ainda encerrado pelo bot. A retomada terminou com rc 0 e uma única escrita acumulada.
- `7b4ef0a9` e `38a0664d` — `sdd run 20260102-donemission` e `sdd status 20260102-donemission` orientaram `pr-ready` no HEAD publicado quando o PR estava aberto. Com piso B, ambos concluíram e indicaram retomar `review` abaixo de A. O piso A recusou a rodada B mais nova. Com `MERGED`, ambos exibiram `PR merged` e indicaram `sdd close`. Com `CLOSED`, ambos exibiram `PR closed`. O `run` preservou o lembrete de kaizen. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)
- `ec7e9a3b`, `e884ae3e` e `3c126a37` — O sensor confirmou a verificação do conserto antes da resposta, o LOW de comportamento na rodada corrente, os limites da união de F6 e a orientação do diário. Rejeitou as regras confinadas a comentários HTML ou a exemplos cercados.
- `b81b72eb` — Na cerca de quatro espaços e na combinação de marcadores e recuos relativos ao item de F6, a única saída foi `conflict: bounded F6 union`. Com a condição ativa após o fechamento da cerca, a saída ficou vazia. Com a quebra depois de `worker` ou de `the`, o texto íntegro passou e comentar ou cercar as duas frases produziu apenas `review: confirm the fix before replying`.

Repita da raiz do kit. O recorte executa 16 provas na entrada original e 10 provas do procedimento em cada uma das duas quebras. O leitor do checkpoint reutiliza as saídas da suíte verde do mesmo SHA e executa o replay de F1.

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
esac
if [ "$1" != original ]; then
  cmp -s "$COMMAND" "$BOX/input.md" && exit 2
  COMMAND="$BOX/input.md"
fi
SOURCE
  sed -n '4741,4996p' tests/check-worker.sh
  printf '%s\n' 'printf "%s: %s provas, %s falhas\n" "$1" "$PROBES" "$fails"' '(( PROBES == $2 && fails == 0 ))'
}
for variant in original worker the; do
  expected=10
  [ "$variant" != original ] || expected=16
  qa_worker_slice "$variant" | bash -n &&
    qa_worker_slice "$variant" | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash -s -- "$variant" "$expected" ||
    exit "$?"
done
```

O recorte saiu com rc 0 nas três entradas. A leitura do checkpoint confirmou I1 `0 1`, I2 `0 1 0 1`, F1 `0 1 0`, R1 `0 1 1 1` e R2, R3 e R4 `0 1 1`. Os comandos `bash tests/check-todo.sh --anchors TODO.md`, `bash tests/check-todo.sh --check TODO.md` e `bash tests/check-todo.sh --resolved TODO.md` saíram com rc 0. O TODO contém os cinco marcadores de resolução da missão.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, F1 e R1–R4 em `done`, com os sete Checks verdes. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-174544-C4nUnz.log) | `suite green` e as asserções dos sensores no commit avaliado. |
| [Handoff de execução](20-handoff-exec.md#retorno-da-review-r4--r4) | Correção e controles negativos de R4. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução original e reteste após R4. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Orientações sobre confirmação do conserto, LOW, F6 e diário. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste após R4 em `91ec32e63825a39d7ff2e488e8f7ce8649f0b389`, com a árvore limpa. O Check retornou `0 1 0`. A reprodução abaixo saiu com rc 0 e a regressão de `tests/check-kaizen.sh` passou. Em `MERGED`, `sdd run` e `sdd status` saíram com rc 0, exibiram `pipeline complete — PR merged.` e indicaram `after the merge: sdd close 20260102-donemission`. A linha do gate de `status` informou `PR merged: https://example.com/pr/1`. As mensagens de prontidão e retomada de revisão ficaram restritas ao PR aberto. Os controles também passaram com PR aberto em A e B e com PR encerrado sem merge.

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

Comece pelo [checkpoint](checkpoint.md) e pela [entrega de R4](20-handoff-exec.md#retorno-da-review-r4--r4).
Revise as duas asserções de R4 em `tests/check-worker.sh` no delta de `b81b72eb`. O recorte acima
repete a cerca relativa ao item de F6 e as quebras da confirmação depois de `worker` e de `the`.
Use `bash tests/check-kaizen.sh` para conferir os estados de PR exibidos por `run` e `status`.
A seção [F1](#f1--pr-integrado-aparece-como-aberto) guarda a reprodução consumida pelo Check.

## Pendências / Decisions for a Human

Nenhuma decisão humana originada nesta revalidação.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição corresponde a um conserto cabe ao ato `review`, conforme o plano.
- F6 e diário foram verificados na leitura do procedimento e nos controles negativos do sensor.
- F1 tem reprodução neste handoff. A consulta a `docs/qa/bugs/` encontrou zero registros abertos e nenhum vínculo a F1.

## Achados fora de escopo

A REVIEW r1 registrou a transição contraditória do procedimento para PR integrado ou encerrado no item **O procedimento trata todo `run` com rc 0 como PR aberto**. [TODO.md](../../../TODO.md#comentário-e-registro)
