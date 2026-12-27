---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b864-db2e-78c0-8e5f-3f2e5c563be3
data: 2026-12-27 13:49
gate: Em 980eb4e51c39e972f93a6f744e3f7c5f77edd78b, tests/run-all.sh do runner registrou suite green em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-133743-PlEwX0.log. Com bash -s e as fixtures de tests/check-worker.sh, sdd-worker pr-ready recusou thread_A sem participação do autor com rc 1 e sdd-worker review-findings --resolve registrou uma resposta, sem reabertura, nova resolução ou duplicata na retomada. A reprodução do worker retornou 0 com sete provas verdes. O Check de F1 executou bash tests/check-kaizen.sh e o bloco f1 deste handoff com bash -s, retornando 0 1 0. Com GitHub simulado, sdd run 20260102-donemission e sdd status 20260102-donemission retornaram 0 com PR merged e sdd close 20260102-donemission. O sensor também confirmou PR closed e a orientação para pr-ready e review com PR aberto nas rodadas A e B.
qa_tested_head: 980eb4e51c39e972f93a6f744e3f7c5f77edd78b
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal com GitHub simulado passaram no SHA avaliado. O worker recusou o thread sem prova do autor e respondeu uma vez no caso autorizado.
O único achado virou F1. O Check retornou `0 1 0` e o reteste confirmou `PR merged` e a orientação de `sdd close` nos dois comandos.
Zero specs de navegador e zero decisões humanas de QA. A REVIEW recebe as provas de autoria, de escrita e da orientação pelo estado do PR.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado no Git local.
- **Último commit avaliado** `980eb4e51c39e972f93a6f744e3f7c5f77edd78b`, entrega do reteste de F1 à QA.
- **Working tree** limpa durante as medições.
- **Suíte** `tests/run-all.sh` registrou `suite green`, com 192 provas do worker, no mesmo SHA. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-133743-PlEwX0.log)
- **E2E** Jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução pelo bot ou por outra pessoa sem participação do autor. Resposta de terceiro e comentário inicial do autor também foram recusados. Resolução pelo autor ou resposta dele em página posterior deram `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` respondeu como o autor autenticado. O dublê registrou uma única chamada, `reply thread_A <sha>`. A releitura confirmou a resposta exata e o thread encerrado pelo mesmo bot. A retomada deu rc 0 com uma escrita acumulada.
- `7b4ef0a9` — O procedimento põe o LOW de comportamento reproduzível na rodada corrente com regressão. A exceção de conflito é restrita à linha F6 e exige preservar os fatos e as pendências dos dois lados. O diário aguarda o fim do run fora dos dois checkouts. O sensor recusou seis cópias incompletas. [Procedimento do worker](../../../commands/sdd-worker.md)
- `7b4ef0a9` e `38a0664d` — Com PR aberto, as rodadas A e B completaram `run` e `status` com rc 0 e orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A. O piso A recusou a rodada B mais nova. Com PR integrado, os dois comandos indicaram `sdd close`. O sensor confirmou a mensagem `PR closed` em ambos quando o PR foi encerrado sem merge. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)

Para repetir as sete provas do worker, execute na raiz do kit no SHA avaliado. O recorte
usa os comandos e a fixture do sensor, incluindo as provas de disposição histórica,
páginas de comentários e procedimento.

```bash
{
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  sed -n '497,552p;993,1011p;1700,1955p;3373,3444p;3491,3994p;4522p;4588,4593p' tests/check-worker.sh
  printf '%s\n' 'COMMAND="$ROOT/commands/sdd-worker.md"'
  sed -n '4741,4794p' tests/check-worker.sh
  printf '%s\n' 'printf "worker: %s provas, %s falhas\n" "$PROBES" "$fails"' '(( PROBES == 7 && fails == 0 ))'
} | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 150s nice -n 10 bash
```

A execução devolveu `worker: 7 provas, 0 falhas`, com rc 0.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | F1 em `done` com o conserto `38a0664d` e o Check da regressão e da jornada. |
| [Notas de execução](checkpoint-notas.md) | Registro do reteste de F1 no SHA avaliado. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-133743-PlEwX0.log) | Execução verde do runner na árvore limpa avaliada pela QA. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução do defeito original e resultado do reteste. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste em `980eb4e51c39e972f93a6f744e3f7c5f77edd78b`, com a árvore limpa. O Check literal do checkpoint
  devolveu `0 1 0`. `bash tests/check-kaizen.sh` confirmou as asserções
  `run and status reflect the merged PR` e `run and status reflect the closed PR`,
  além dos controles de PR aberto. O replay abaixo também saiu com rc 0 em execução
  com a saída visível. Em `MERGED`, os dois verbos deram rc 0 e exibiram
  `pipeline complete — PR merged.` e `after the merge: sdd close 20260102-donemission`.
  O sensor confirmou também `PR merged: https://example.com/pr/1` na linha do gate
  de `status` e zero ocorrências de `PR open`, `pr-ready` ou `resume review` nos dois
  comandos com PR integrado. A reprodução abaixo é o registro de F1.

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

REVIEW começa pelo [checkpoint](checkpoint.md) e pelo [reteste de F1](#f1--pr-integrado-aparece-como-aberto).
Compare a saída de `run` e `status` em PR aberto com rodada A ou B, integrado
e encerrado sem merge. O sensor é `bash tests/check-kaizen.sh`. Em PR aberto,
confira a exigência de `ready <sha>` no HEAD publicado antes de reportar prontidão
para merge delegado. Após a integração, confira a indicação de `sdd close`.
Na prova do worker acima, verifique a participação do autor, a resposta única na
retomada e o thread que permanece encerrado pelo mesmo bot.

## Pendências / Decisions for a Human

Zero decisões humanas originadas pelas jornadas de QA.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição
  corresponde a um conserto cabe ao ato `review`, conforme a decisão da missão.
- F6 e o diário foram verificados no procedimento e nos controles negativos do sensor.

## Achados fora de escopo

Nenhum achado fora de escopo admitido.
