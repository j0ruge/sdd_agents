---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b83a-7bbb-76d2-bf72-0f1b70d0aebd
data: 2026-12-27 13:06
gate: Em 561d971a45e195b5c158dbe103ba702dd842c16a, tests/run-all.sh do runner registrou suite green em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-125112-XX5FdC.log. Com bash -s e as fixtures de check-worker.sh, pr-ready recusou thread_A sem participação do autor com rc 1, review-findings --resolve escreveu uma resposta e a retomada manteve uma escrita com rc 0. O procedimento passou nos controles de LOW, F6, diário e transições. Com bash -s e as fixtures de check-kaizen.sh, sdd run e sdd status deram rc 0 e apontaram sdd close nas rodadas A e B. Em B indicaram pr-ready e review. Com MERGED, ambos afirmaram PR open, reproduzindo F1.
qa_tested_head: 561d971a45e195b5c158dbe103ba702dd842c16a
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Percorri três jornadas de terminal com GitHub simulado. O worker recusou o thread sem prova do autor e publicou uma única resposta no caso autorizado.
A saída com PR aberto passou em A e B. Com o PR já integrado, os dois comandos informaram que ele estava aberto.
Um achado confirmado, um incremento F1, zero specs de navegador e zero decisões humanas.

## Estado do repo

- **Branch:** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker` — sem upstream configurado no Git local.
- **Último commit avaliado:** `561d971a45e195b5c158dbe103ba702dd842c16a` — entrega das provas do I2 e das jornadas para QA.
- **Working tree:** limpa durante as medições.
- **Suíte:** `tests/run-all.sh` → `suite green` no [log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-125112-XX5FdC.log).
- **E2E:** `E2E_CMD` vazio e `APP_URL` ausente em `.sdd/config.sh`. As jornadas foram percorridas no terminal.

## O que foi feito

- `e32f4144` — `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução pelo bot ou por outra pessoa sem participação do autor. Uma resposta de terceiro e o comentário inicial do autor também foram recusados. Resolver pelo autor ou encontrar resposta dele em página posterior deu `ready <sha>`, com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` respondeu uma vez como o autor autenticado. O dublê registrou só `reply thread_A <sha>`. A releitura confirmou a resposta exata e o thread encerrado pelo mesmo bot. A retomada deu rc 0 com uma escrita acumulada. As provas de disposições históricas, respostas posteriores e páginas inválidas também passaram.
- `7b4ef0a9` — na fixture `20260102-donemission`, `sdd run` e `sdd status` chegaram a rc 0 com aviso de `sdd close` em A e em B. Em B indicaram `pr-ready` no HEAD publicado e a retomada de `review` abaixo de A. `run` mostrou o lembrete de kaizen e `status` com piso A recusou a rodada B mais nova. A variação `MERGED` confirmou F1.
- `7b4ef0a9` — conferi o [LOW de comportamento](../../../commands/sdd-worker.md#review), a [parada de conflito](../../../commands/sdd-worker.md#the-five-stops) e o [diário](../../../commands/sdd-worker.md#the-loop). O LOW reproduzível entra na rodada corrente com regressão. A união só vale para a linha F6, preserva fatos e pendências dos dois lados e entra no commit e no diário. As linhas do diário aguardam fora dos dois checkouts até o fim do run e voltam na ordem original, com os instantes e resultados. O sensor aceitou o procedimento e recusou seis cópias incompletas.

As medições acima usaram `561d971a45e195b5c158dbe103ba702dd842c16a`. Para reproduzir as sete provas do worker, execute da raiz do kit. Os recortes reusam as fixtures e asserções do sensor, incluindo os controles de procedimento.

```bash
{
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  git show 561d971a45e195b5c158dbe103ba702dd842c16a:tests/check-worker.sh |
    sed -n '497,552p;993,1011p;1700,1955p;3373,3444p;3491,3994p;4522p;4588,4593p'
  printf '%s\n' 'COMMAND="$ROOT/commands/sdd-worker.md"'
  git show 561d971a45e195b5c158dbe103ba702dd842c16a:tests/check-worker.sh |
    sed -n '4741,4792p'
  printf '%s\n' 'printf "worker: %s provas, %s falhas\n" "$PROBES" "$fails"' '(( fails == 0 ))'
} | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 150s nice -n 10 bash
```

A execução devolveu `worker: 7 provas, 0 falhas`, com rc 0.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 em `pending` com Check da regressão e repetição da jornada. |
| [checkpoint-notas.md](checkpoint-notas.md) | Nota de encaminhamento do F1. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-125112-XX5FdC.log) | Baseline verde do runner no SHA avaliado. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução local da saída com PR integrado. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- O gate reconhece `MERGED`, mas seu veredito e os resumos de `status` e `run` usam `PR open` incondicionalmente. A mesma inferência entrou no procedimento e no guia. [Leitura do gate](../../../bin/sdd#L3199) · [Veredito](../../../bin/sdd#L3377) · [status](../../../bin/sdd#L9824) · [run](../../../bin/sdd#L11723) · [Procedimento](../../../commands/sdd-worker.md#the-transitions) · [Guia](../../../docs/worker.md#L616)
- Para EXEC, estenda a fixture de conclusão com o estado integrado e veja a prova `run and status reflect the merged PR` ficar vermelha. Corrija as mensagens e as duas passagens da documentação. Preserve os critérios do gate PR, os retornos, os lembretes de fechamento e kaizen e a jornada com PR aberto em A e B.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- O reteste aguarda o conserto e a passagem de F1 para `done`.

Execute da raiz do kit. As asserções de A e B aberto são o controle. Na variação integrada, rc 2 identifica falha de montagem ou de chegada ao fim da jornada. Rc 1 identifica a afirmação incorreta. Após o conserto, o replay deve dar rc 0.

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

EXEC lê [o checkpoint](checkpoint.md) e começa pela reprodução de [F1](#f1--pr-integrado-aparece-como-aberto). O Check mede `bash tests/check-kaizen.sh` e repete a jornada pelo trecho de reprodução acima. Depois de F1 em `done`, QA reexecuta o Check e registra o novo SHA neste handoff.

Na REVIEW, confira a participação verificável do autor, a resposta única sem reabrir e a diferença entre a conclusão do pipeline, a prontidão para merge delegado e o fechamento após a integração.

## Pendências / Decisions for a Human

Nenhuma decisão humana pendente.

## Riscos e não-feitos

- GitHub e PRs foram simulados. O limite de F6 e as regras do diário foram verificados no procedimento e nos controles negativos do sensor.
- O F1 permanece aberto para EXEC. O verde de `tests/run-all.sh` vale para o SHA avaliado e antecede o registro do F1.

## Achados fora de escopo

Nenhum achado fora de escopo admitido.
