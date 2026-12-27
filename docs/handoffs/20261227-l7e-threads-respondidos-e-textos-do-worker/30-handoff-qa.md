---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b90c-9984-7782-85d7-e94e9f37818d
data: 2026-12-27 16:53
gate: Em f22461fe147b9aa0cf7473593249be1dbb8b0358, tests/run-all.sh retornou rc 0 com suite green e 199 provas do worker no log .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-163957-qWPZPQ.log. O recorte abaixo de tests/check-worker.sh retornou rc 0 com 14 provas e 0 falhas. O pr-ready recusou thread_A sem participação do autor e review-findings --resolve registrou uma resposta na jornada autorizada, sem reabrir, resolver novamente ou duplicar na retomada. R3 detectou as três regras confinadas a exemplos e comentou as duas frases da confirmação nas três quebras. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 150s nice -n 10 bash tests/check-kaizen.sh retornou rc 0. Na fixture 20260102-donemission, run e status indicaram pr-ready com o PR aberto, review abaixo de A, PR merged com sdd close após a integração e PR closed no encerramento. TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md retornou rc 0 com I1 0 1, I2 0 1 0 1, F1 0 1 0, R1 0 1 1 1, R2 0 1 1 e R3 0 1 1.
qa_tested_head: f22461fe147b9aa0cf7473593249be1dbb8b0358
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas após R3 com GitHub simulado. Os seis Checks passaram.
O ciclo teve um achado de QA, encaminhado como F1, corrigido e retestado. Zero achados novos.
Zero specs de navegador e zero decisões humanas de QA.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado.
- **Commit avaliado** `f22461fe147b9aa0cf7473593249be1dbb8b0358`, que registra a entrega de R3 (`3c126a37`).
- **Árvore de trabalho** limpa durante as medições.
- **Suíte** `tests/run-all.sh` registrou `suite green`, com 199 provas do worker no commit avaliado. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-163957-qWPZPQ.log)
- **E2E** Jornadas de terminal, com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução por terceiro sem participação posterior do autor. O comentário inicial do autor e a resposta posterior de outra conta foram recusados. Resolução pelo autor e resposta dele em página posterior devolveram `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` registrou uma única chamada `reply thread_A <sha>` no cenário autorizado. A releitura confirmou o texto exato e o thread encerrado pelo mesmo bot. A retomada terminou com rc 0 e uma única escrita acumulada.
- `7b4ef0a9` e `38a0664d` — `sdd run 20260102-donemission` e `sdd status 20260102-donemission` orientaram `pr-ready` no HEAD publicado com PR aberto. Com piso B, ambos concluíram e indicaram retomar `review` abaixo de A. O piso A recusou a rodada B mais nova. Com `MERGED`, ambos exibiram `PR merged` e indicaram `sdd close`. Com `CLOSED`, ambos exibiram `PR closed`. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)
- `ec7e9a3b`, `e884ae3e` e `3c126a37` — O sensor confirmou a exigência de verificar o conserto antes de responder, a regra de LOW de comportamento na rodada corrente, os limites da união de F6 e a orientação do diário. As regras confinadas a comentários HTML ou a exemplos cercados foram rejeitadas. Nas três quebras equivalentes, a orientação ativa passou e o controle comentou as duas frases completas, com diagnóstico exclusivo da confirmação.

Da raiz do kit, este recorte repete as 14 provas de prontidão, resposta e procedimento.

```bash
set -o pipefail
qa_worker_slice() {
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  sed -n '497,552p;993,1011p;1700,1955p;3373,3444p;3491,3994p;4522p;4588,4594p' tests/check-worker.sh
  printf '%s\n' 'COMMAND="$ROOT/commands/sdd-worker.md"'
  sed -n '4741,4907p' tests/check-worker.sh
  printf '%s\n' 'printf "worker: %s provas, %s falhas\n" "$PROBES" "$fails"' '(( PROBES == 14 && fails == 0 ))'
}
qa_worker_slice | bash -n &&
qa_worker_slice | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 180s nice -n 10 bash
```

O recorte retornou `worker: 14 provas, 0 falhas`. O leitor de checkpoint reutilizou a saída dos sensores
da suíte verde no mesmo SHA e repetiu o replay de F1.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, F1, R1, R2 e R3 em `done`, com os seis Checks verdes. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-163957-qWPZPQ.log) | Linha `suite green` e as asserções dos sensores no commit avaliado. |
| [Handoff de execução](20-handoff-exec.md#retorno-da-review-r3--r3) | Correção e controles negativos de R3. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução original e reteste após R3. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Regras de confirmação do conserto, LOW, F6 e diário. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste após R3 em `f22461fe147b9aa0cf7473593249be1dbb8b0358`, com a árvore limpa. O Check retornou `0 1 0` e o replay abaixo saiu com rc 0. Em `MERGED`, `sdd run` e `sdd status` saíram com rc 0, exibiram `pipeline complete — PR merged.` e indicaram `after the merge: sdd close 20260102-donemission`. A regressão de `tests/check-kaizen.sh` também confirmou `PR merged: https://example.com/pr/1` no gate de `status` e a ausência de instruções de `pr-ready` e `resume review` com PR integrado. Os controles passaram com PR aberto em A e B e com PR encerrado sem merge.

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

Comece pelo [checkpoint](checkpoint.md) e pela [entrega de R3](20-handoff-exec.md#retorno-da-review-r3--r3).
No delta de R3, confira que os exemplos cercados em `review` e F6 ficam fora da prosa medida e que
o controle de comentário cobre as duas frases completas da confirmação nas três quebras.
Use o recorte acima para rever essas provas e `bash tests/check-kaizen.sh` para repetir a saída de
`run` e `status`. A seção [F1](#f1--pr-integrado-aparece-como-aberto) guarda a reprodução consumida pelo Check.

## Pendências / Decisions for a Human

Nenhuma decisão humana originada nesta revalidação.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição corresponde a um conserto cabe ao ato `review`, conforme o plano.
- F6 e diário foram verificados no procedimento e nos controles negativos do sensor.
- F1 tem reprodução neste handoff. A consulta a `docs/qa/bugs/` encontrou zero registros abertos e nenhum vínculo a F1.

## Achados fora de escopo

A REVIEW r1 registrou a transição contraditória do procedimento para PR integrado ou encerrado no item **O procedimento trata todo `run` com rc 0 como PR aberto**. [TODO.md](../../../TODO.md#comentário-e-registro)
