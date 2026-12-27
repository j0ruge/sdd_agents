---
missao: 20261227-l7e-threads-respondidos-e-textos-do-worker
fase: QA
status: done
sessao: 01a2b897-eb43-7562-8d73-a10dfa627844
data: 2026-12-27 14:44
gate: Em 2f3c27e273214f89c889c75e4dc625de7c3d068d, tests/run-all.sh do runner registrou suite green e 195 provas do worker em .sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-143325-4Zp2vF.log. O comando TMPDIR=/tmp TMP=/tmp TEMP=/tmp nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md retornou rc 0 com I1 0 1, I2 0 1 0 1, F1 0 1 0 e R1 0 1 1 1. O recorte de tests/check-worker.sh abaixo retornou rc 0 com dez provas. O pr-ready recusou thread_A sem participação do autor e review-findings --resolve respondeu uma vez, com zero reaberturas, resoluções adicionais ou duplicatas. O comando TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 150s nice -n 10 bash tests/check-kaizen.sh retornou rc 0. Na fixture 20260102-donemission, run e status indicaram pr-ready com PR aberto, review abaixo de A, PR merged com sdd close após a integração e PR closed quando encerrado sem merge.
qa_tested_head: 2f3c27e273214f89c889c75e4dc625de7c3d068d
---

# Handoff — QA — Threads respondidos e orientações do worker

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal repassadas após R1, com GitHub simulado e suíte verde no SHA avaliado.
Nenhum achado novo. O único defeito da QA virou F1, cujo Check retornou `0 1 0` e cuja jornada confirmou o estado do PR e o próximo ato.
Zero specs de navegador e zero decisões humanas de QA.

## Estado do repo

- **Branch** `feat/20261227-l7e-threads-respondidos-e-textos-do-worker`, sem upstream configurado no Git local.
- **Último commit avaliado** `2f3c27e273214f89c889c75e4dc625de7c3d068d`, registro da entrega de R1.
- **Working tree** limpa durante as medições.
- **Suíte** `tests/run-all.sh` registrou `suite green`, com 195 provas do worker no SHA avaliado. [Log do runner](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-143325-4Zp2vF.log)
- **E2E** Jornadas de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `e32f4144` — `sdd-worker pr-ready "$MD" "$PRN"` recusou `thread_A` com rc 1 após resolução por terceiro sem participação do autor. Comentário inicial do autor e resposta posterior de outra conta também foram recusados. Resolução pelo autor e resposta dele em página posterior devolveram `ready <sha>` com rc 0.
- `e32f4144` — `sdd-worker review-findings "$MD" "$PRN" --resolve` registrou uma única chamada `reply thread_A <sha>` no cenário autorizado. A releitura confirmou o texto exato e o thread encerrado pelo mesmo bot. A retomada terminou com rc 0 e uma escrita acumulada.
- `7b4ef0a9` e `38a0664d` — `bash tests/check-kaizen.sh` repetiu `sdd run 20260102-donemission` e `sdd status 20260102-donemission` na fixture. Com PR aberto, as rodadas A e B concluíram com rc 0 e indicaram `pr-ready` no HEAD publicado, com retomada de `review` abaixo de A. O piso A recusou a rodada B mais nova. Com PR integrado, os dois comandos exibiram `PR merged` e indicaram `sdd close`. Com PR encerrado sem integração, exibiram `PR closed`. [Reteste de F1](#f1--pr-integrado-aparece-como-aberto)
- `ec7e9a3b` — O recorte confirmou as três provas de R1. O ato `review` exige confirmar o conserto antes da resposta automática, inclui o LOW de comportamento na rodada corrente com regressão e proíbe rodada exclusiva para ele. A união da linha F6 exige os fatos e as pendências dos dois lados. As três cópias alteradas foram recusadas e a orientação do diário passou no mesmo grupo.

Execute da raiz do kit para repetir as dez provas de prontidão, resposta e procedimento usadas na revalidação.

```bash
{
  printf '%s\n' 'set -uo pipefail' '. "$PWD/tests/isolate-git.sh"' 'ROOT=$PWD'
  sed -n '497,552p;993,1011p;1700,1955p;3373,3444p;3491,3994p;4522p;4588,4593p' tests/check-worker.sh
  printf '%s\n' 'COMMAND="$ROOT/commands/sdd-worker.md"'
  sed -n '4741,4818p' tests/check-worker.sh
  printf '%s\n' 'printf "worker: %s provas, %s falhas\n" "$PROBES" "$fails"' '(( PROBES == 10 && fails == 0 ))'
} | TMPDIR=/tmp TMP=/tmp TEMP=/tmp timeout --kill-after=5s 150s nice -n 10 bash
```

O recorte imprimiu `worker: 10 provas, 0 falhas` e saiu com rc 0. O Check do checkpoint reaproveitou a saída verde dos sensores e executou a reprodução de F1, confirmando os quatro incrementos.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [Checkpoint](checkpoint.md) | I1, I2, F1 e R1 em `done`, com Checks verdes. |
| [Log da suíte](../../../.sdd/logs/20261227-l7e-threads-respondidos-e-textos-do-worker/gate-exec-test-20261227-143325-4Zp2vF.log) | Baseline verde do runner na árvore limpa avaliada. |
| [F1](#f1--pr-integrado-aparece-como-aberto) | Reprodução original e reteste após R1. |
| [Procedimento do worker](../../../commands/sdd-worker.md) | Regras verificadas de autoria, resposta, LOW, F6 e diário. |

### F1 — PR integrado aparece como aberto

- A entrada é a missão completa `20260102-donemission`, com uma rodada A e outra mais nova com `Documentation` em B, piso B e PR confirmado. O controle usa `OPEN`. Para reproduzir o achado, o mesmo dublê devolve `MERGED` com a mesma URL e o mesmo HEAD.
- Execute `sdd run 20260102-donemission` e `sdd status 20260102-donemission` pela fixture de `tests/check-kaizen.sh` com `gh` simulado.
- Em `561d971a45e195b5c158dbe103ba702dd842c16a`, ambos retornaram rc 0 e exibiram `pipeline complete — PR open. For delegated merge, check pr-ready on the published head. If the latest review is below A, resume review.` O `status` acrescentou `PR open: https://example.com/pr/1` na linha do gate PR. Os avisos de `sdd close` saíram nas duas jornadas. O replay deu rc 1 e contou uma afirmação incorreta no `run` e duas no `status`.
- A saída esperada é conclusão com rc 0, indicação de `sdd close` após o merge e textos compatíveis com `MERGED`. A orientação de `pr-ready` no HEAD publicado e de retomada de `review` abaixo de A se aplica a PR aberto.
- Na versão com o defeito, o gate reconhecia `MERGED`, mas seu veredito e os resumos de `status` e `run` usavam `PR open` incondicionalmente. O procedimento e o guia repetiam essa leitura.
- O conserto `38a0664d` passa o estado confirmado pelo gate PR aos dois resumos. O sensor cobre `MERGED` e `CLOSED` e conserva os controles de PR aberto em A e B. O procedimento e o guia destinam `pr-ready` aos PRs abertos e `sdd close` ao pós-merge.
- `bash tests/check-checkpoint.sh --red docs/handoffs/20261227-l7e-threads-respondidos-e-textos-do-worker/checkpoint.md` confirmou o vermelho de F1. A célula imprimiu `0 0 1`, com sensor existente verde, asserção nova ausente e jornada reproduzida em vermelho.
- Reteste em `2f3c27e273214f89c889c75e4dc625de7c3d068d`, com a árvore limpa. O Check retornou `0 1 0`. As asserções de PR aberto, integrado e encerrado sem merge passaram na execução de `bash tests/check-kaizen.sh`. O replay abaixo saiu com rc 0 em execução com saída visível. Em `MERGED`, tanto `sdd run` quanto `sdd status` saíram com rc 0, exibiram `pipeline complete — PR merged.` e indicaram `after the merge: sdd close 20260102-donemission`. O sensor confirmou `PR merged: https://example.com/pr/1` na linha do gate de `status` e ausência de `pr-ready` ou `resume review` no cenário integrado.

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
Na raiz do kit, `bash tests/check-kaizen.sh` exercita o PR aberto com rodadas A e B, integrado e encerrado sem merge.
Use o recorte de `tests/check-worker.sh` acima para rever a recusa por falta de autoria, a resposta única na retomada e as três regras cobertas por R1.

## Pendências / Decisions for a Human

Nenhuma decisão humana originada nesta revalidação.

## Riscos e não-feitos

- As jornadas usaram API e PRs simulados. A conferência de que a disposição corresponde a um conserto cabe ao ato `review`, conforme a decisão da missão.
- F6 e diário foram verificados no procedimento e nos controles negativos do sensor.
- F1 tem reprodução no handoff. O registro de QA do projeto consta sem BUG aberto vinculado a este incremento.

## Achados fora de escopo

A REVIEW r1 já registrou a transição contraditória do procedimento para PR integrado ou encerrado no item **O procedimento trata todo `run` com rc 0 como PR aberto**. Nenhum novo achado fora de escopo nesta revalidação. [TODO.md](../../../TODO.md#comentário-e-registro)
