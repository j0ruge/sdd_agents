---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: QA
status: done
sessao: 01a2bf41-4962-7891-bb48-6631a8106715
data: 2026-12-28 21:48
gate: 'Em `b0bd893f38a8a3cff76941e20f3b78c51f5186c0`, `tests/run-all.sh` do runner retornou rc 0 e `suite green` em 23 etapas. Saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-213614-Wam53R.log`. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/close-review.sh` retornou rc 0 em 20 controles, com a recusa dos dois erros de configuração de upstream. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/close-exact.sh` consultou só o PR 8 nos dois casos de F1 e avançou ao commit remoto. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/approve-handoff-path.sh` aceitou os dois ADRs em um commit em cada grafia. `nice -n 10 timeout 100 bash tests/check-todo.sh` retornou rc 0 em 304 probes, com uma violação nova ao retirar a entrada da cadeia de 41 links. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r5.BgDcVz/close-merge-config.sh` retornou rc 1. Com duas entradas de `branch.main.merge`, o fechamento consultou o PR 9 e avançou a base local à ref auxiliar. F2 encaminhado a EXEC.'
qa_tested_head: b0bd893f38a8a3cff76941e20f3b78c51f5186c0
---

# Handoff — QA — Runner, sensores e chapéus

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas. R4, R5 e F1 passaram nos cenários originais.
Um novo defeito no fechamento virou F2 para o EXEC. Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream configurado. A base da missão é `main`.
- **Último commit avaliado** `b0bd893f38a8a3cff76941e20f3b78c51f5186c0` · `docs(exec): concluir R5 e entregar a missão à QA`.
- **Working tree** limpo durante as medições.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green` em 23 etapas no SHA avaliado. O log registra uma ocorrência de cada marca exigida pelos 12 Checks concluídos.
- **E2E** Rota de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `dd5c0593`, `6efc78ae`, `438d8adc` e `82301cd7` · Retestadas a missão exata, a recusa de busca inconclusiva, a captura do OID próprio e a falha de configuração do upstream.
- `4a00847a` e `d00c17e2` · Retestados o aceite de dois ADRs e a perda de âncoras em links simples e em cadeias longas.

| Jornada em `b0bd893f38a8a3cff76941e20f3b78c51f5186c0` | Comando | Observado |
|---|---|---|
| Fechar a missão após integração | `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/close-review.sh` | rc 0, 20 controles do bloco de fechamento de `tests/check-gates.sh`. Erro em qualquer chave de upstream foi recusado antes de fetch, PR ou Jira. A ausência de upstream preservou a abreviação única. A base ocupada produziu as duas provas e preservou os dois checkouts. O fetch concorrente preservou o OID da invocação. |
| Aceitar dois ADRs | `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/approve-handoff-path.sh` | rc 0. `sdd adr check` e `sdd approve` passaram para três grafias em fixtures. Cada aceite incluiu os dois ADRs em um commit, inclusive com barras em `HANDOFF_DIR` e no argumento. |
| Medir a perda de âncora no baseline | `nice -n 10 timeout 100 bash tests/check-todo.sh` | rc 0, 304 probes. Na fixture R5, a cadeia de 41 links intacta e o alias consecutivo produziram zero violações novas. A remoção da entrada produziu uma nova. A remoção do alias produziu a segunda. O ciclo histórico permaneceu como uma herdada. Os controles de R3 para alvo externo e blob ilegível também passaram. |

`nice -n 10 bash tests/check-todo.sh --anchors TODO.md` mediu 36 âncoras no alvo. `nice -n 10 bash tests/check-todo.sh --check TODO.md --baseline main` retornou zero violações novas e zero herdadas. `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` listou 13 resoluções.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | F2 em `pending`, vinculado à reprodução abaixo. F1 e R1–R5 em `done`. |
| `checkpoint-notas.md` | Ponteiro de reprodução de F2. |
| `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-213614-Wam53R.log` | Suíte do runner no SHA avaliado, incluindo as marcas dos 12 Checks concluídos. |
| `/tmp/sdd-l8b-qa-r5.BgDcVz/` | Logs dos retestes e script da reprodução funcional de F2. |

### F1 — Priorizar a missão exata no fechamento

**Jornada.** No checkout atrasado, rodar `sdd close 20261228-close-exact` depois de integrar essa missão na base remota. Nesse checkout já existe `20261228-close-exact-neighbor`, cujo PR simulado está `OPEN`. O PR da missão exata está `MERGED`.

**Observado.** No SHA `ad6c58377d8355752cc18568eb17490bffea37bc`, a execução `stale` chamou `gh pr view` uma única vez para `pull/7`, emitiu `is 'OPEN', not MERGED` e retornou rc 1 com HEAD preservado. No controle, em que o checkout atrasado antecede a missão vizinha, o mesmo comando consultou apenas `pull/8`, retornou rc 0 e atualizou a base local por fast-forward.

**Esperado.** Com a missão exata disponível na base recém-obtida, a execução `stale` consulta somente `pull/8`, retorna rc 0 e atualiza a base local por fast-forward. Conservar a resolução de abreviações inequívocas, a recusa das ambíguas e os controles de fetch recusado.

**Localização na árvore da reprodução.** Em `bin/sdd:397`, `resolve_mission` aplica a correspondência parcial local antes de chamar `close_find_fetched_mission`, reservada ao caso de zero correspondências. A correção pertence à resolução de `sdd close`. A ordem dos demais comandos que usam `resolve_mission` fica fora do incremento.

**Reprodução.** Na raiz do kit, defina `qa_tmp=$(mktemp -d /tmp/sdd-l8b-qa-close.XXXXXX)`, salve o bloco em `"$qa_tmp/close-exact.sh"` e rode `nice -n 10 bash "$qa_tmp/close-exact.sh"`.

```bash
#!/usr/bin/env bash
set -euo pipefail
source_root="$(pwd -P)"
mapfile -t git_vars < <(git rev-parse --local-env-vars)
unset "${git_vars[@]}"
box="$(mktemp -d /tmp/sdd-close-exact.XXXXXX)"
printf 'Fixture: %s\n' "$box"
mkdir -p "$box/kit"
cp -r "$source_root"/{agents,bin,commands,config,templates,tests} "$box/kit/"
runner="$box/kit/bin/sdd"
git init -q -b main "$box/base"
git -C "$box/base" config user.name Fixture
git -C "$box/base" config user.email fixture@example.com
exact=20261228-close-exact
neighbor=$exact-neighbor
mkdir -p "$box/base/.sdd" "$box/base/docs/handoffs/$neighbor" "$box/stub" "$box/home"
cat > "$box/base/.sdd/config.sh" <<'CFG'
PROJECT_NAME=close-exact-fixture
TEST_CMD=true
DEFAULT_BRANCH=main
HANDOFF_DIR=docs/handoffs
JIRA_ENABLED=false
CFG
write_pr() {
  printf '%s\n' '---' 'fase: PR' "pr_url: https://github.com/fixture/repo/pull/$2" '---' > "$1/50-pr.md"
}
git -C "$box/base" add -- .
git -C "$box/base" commit -qm 'Configurar a base'
git clone -q -- "$box/base" "$box/control"
write_pr "$box/base/docs/handoffs/$neighbor" 7
git -C "$box/base" add -- .
git -C "$box/base" commit -qm 'Preparar a missão parecida'
git clone -q -- "$box/base" "$box/stale"
mkdir -p "$box/base/docs/handoffs/$exact"
write_pr "$box/base/docs/handoffs/$exact" 8
git -C "$box/base" add -- .
git -C "$box/base" commit -qm 'Integrar a missão exata na base'
cat > "$box/stub/gh" <<'GH'
#!/usr/bin/env bash
if [[ "$1 $2" != 'pr view' ]]; then exit 99; fi
printf '%s\n' "$3" >> "$QA_GH_CALLS"
case "$3" in
  */pull/7) printf '%s\n' OPEN ;;
  */pull/8) printf '%s\n' MERGED ;;
  *) exit 99 ;;
esac
GH
chmod +x "$box/stub/gh"
for case_name in stale control; do
  repo="$box/$case_name"
  test ! -e "$repo/docs/handoffs/$exact"
  before="$(git -C "$repo" rev-parse HEAD)"
  : > "$box/$case_name.calls"
  rc=0
  ( cd "$repo" && HOME="$box/home" PATH="$box/stub:$PATH" QA_GH_CALLS="$box/$case_name.calls" GIT_ALLOW_PROTOCOL=file "$runner" close "$exact" ) > "$box/$case_name.out" 2>&1 || rc=$?
  printf '%s rc=%s HEAD-inicial=%s HEAD-final=%s consulta=%s\n' "$case_name" "$rc" "$before" "$(git -C "$repo" rev-parse HEAD)" "$(cat "$box/$case_name.calls")"
  cat "$box/$case_name.out"
done
```

**Reteste concluído.** No SHA `c64edfa3c5c24c7a9fd79cb5c79db0cf2adbe3f8`, o Check de F1 de `checkpoint.md` executou `bash tests/check-gates.sh` com rc 0 e retorno `0 1 1`. Os grupos `close resolves the exact fetched mission before local abbreviations` e `close reads the fetched base across worktrees` passaram uma vez cada. A fixture listou as duas provas de integração com a base ocupada, preservou os dois worktrees e recusou tanto a listagem quanto a busca por evidência em cache após fetch recusado.

Na repetição de `nice -n 10 bash "$qa_tmp/close-exact.sh"` sobre esse mesmo SHA, `stale` e `control` retornaram rc 0 e cada um consultou uma única vez `https://github.com/fixture/repo/pull/8`. Os dois saíram de HEADs distintos e terminaram em `b64b19d63efa8075f611d9c0c401397cb43199aa`, o `refs/heads/main` da base remota da fixture. Em ambos, `sdd close` registrou o fast-forward para `origin/main`.

**Reteste pós-R3.** Em `35156121c6011a1d7d646de3bc98adac6f2147ec`, `nice -n 10 bash "$qa_tmp/close-exact.sh"` devolveu rc 0 para `stale` e `control`. Cada checkout consultou apenas `https://github.com/fixture/repo/pull/8` e avançou por fast-forward até `57de766e127949e24e995a13887cf016380f4c58`, o commit remoto da fixture. F1 e R1 tratam da seleção da missão diante de uma abreviação local. Os controles confirmaram a precedência da missão exata, o uso da abreviação após ausência confirmada e a recusa quando a consulta ficou inconclusiva. Saída em `/tmp/sdd-l8b-qa-close.8imxq9/close-exact.log`.

**Reteste pós-R5.** Em `b0bd893f38a8a3cff76941e20f3b78c51f5186c0`, `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.8imxq9/close-exact.sh` retornou rc 0 para `stale` e `control`. Cada checkout consultou apenas o PR 8 e avançou ao mesmo commit remoto `5696e2d1a7e5c7a826aa7da3aa9e223b51ec3d31`. As duas marcas do Check de F1 ocorreram uma vez cada no log da suíte do runner. A reprodução está vinculada a esta seção. O registro `docs/qa/bugs/` tem cinco entradas `verified` e uma `fixed`, sem entrada `open` ligada a F1.

### F2 — Simplificar e refazer a seleção da base em `sdd close`

**Jornada.** Em dois clones atrasados, executar `sdd close 20261228-close-upstream` com o upstream de `main` apontando para `origin/main`. No segundo clone, acrescentar `refs/heads/auxiliary` como segunda entrada de `branch.main.merge`. Ambas as refs contêm a missão exata, com PRs distintos. O stub responde `MERGED` nos dois casos e registra a URL consultada.

**Observado em `b0bd893f38a8a3cff76941e20f3b78c51f5186c0`.** O Git informou `refs/remotes/origin/main` por `git rev-parse --symbolic-full-name 'main@{upstream}'` nos dois clones. Com uma entrada, o comando retornou rc 0, consultou apenas o PR 8 e avançou para `7c5c54fbace547678f036f03875d51b685a60c4b`, a ponta de `main`. Com duas entradas, retornou rc 0, consultou apenas o PR 9 e avançou a `main` local para `087cc6b793281236814c2505b867d9e9ae96836b`, a ponta de `auxiliary`, com mensagem de fast-forward para `origin/main`. O script retornou rc 1 pela divergência de PR e HEAD. O Git 2.43.0 documenta entradas múltiplas em `git help config`, na seção `branch.<name>.merge`. A fixture com duas entradas também confirmou `origin refs/heads/main` via `git for-each-ref --format='%(upstream:remotename) %(upstream:remoteref)' refs/heads/main`.

**Esperado.** Nos dois clones, consultar somente o PR 8 e avançar a base local até o commit recém-obtido de `refs/heads/main`. O script deve retornar rc 0. Preservar a recusa de leitura inconclusiva, os dois checkouts no caso da base ocupada e o uso do OID da própria invocação com fetch concorrente.

**Causa e reincidência.** F1 (`dd5c0593`) e R1 (`6efc78ae`) corrigiram a seleção da missão exata e distinguiram sua ausência de uma busca inconclusiva. R2 (`438d8adc`) fixou a origem do OID, e R4 (`82301cd7`) distinguiu ausência de erro de leitura da configuração. Todos tratam da procedência da evidência usada para escolher a missão e a base. Falta representar o upstream efetivo de `DEFAULT_BRANCH` quando a configuração contém mais de uma ref de mescla. Em `bin/sdd:15236`, `close_fetch_base` usa `git config --get`, que devolve `refs/heads/auxiliary` na fixture. `cmd_close` usa o OID desse fetch tanto para localizar o PR quanto para avançar `main`. Simplificar a escolha para que a consulta e o fast-forward partam da mesma identidade de upstream do Git e preservem a captura por ref temporária.

**Regressão e reteste.** O EXEC deve reproduzir o vermelho de F2 no bloco de fechamento de `tests/check-gates.sh`, com a asserção sobre upstream, PR e HEAD, e preservar os controles anteriores. A célula F2 exige a nova marca, a repetição da jornada de seleção exata e o controle da configuração ilegível. Em QA, executar a célula e repetir o script abaixo. F2 está `pending`.

**Reprodução.** Da raiz do kit, defina `qa_tmp=$(mktemp -d /tmp/sdd-l8b-qa-f2.XXXXXX)`, salve o bloco como `"$qa_tmp/close-merge-config.sh"` e rode `nice -n 10 timeout 100 bash "$qa_tmp/close-merge-config.sh"`. A saída deste turno está em `/tmp/sdd-l8b-qa-r5.BgDcVz/close-merge-config.log`.

```bash
#!/usr/bin/env bash
set -euo pipefail
source_root="$(pwd -P)"
mapfile -t git_vars < <(git rev-parse --local-env-vars)
unset "${git_vars[@]}"
box="$(mktemp -d /tmp/sdd-close-merge-config.XXXXXX)"
mkdir -p "$box/stub" "$box/home" "$box/kit"
cp -r "$source_root"/{agents,bin,commands,config,templates,tests} "$box/kit/"
runner="$box/kit/bin/sdd"
export HOME="$box/home" GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
export PATH="$box/stub:$PATH"
git config --global user.name Fixture
git config --global user.email fixture@example.com
git config --global commit.gpgsign false

origin="$box/origin"
id=20261228-close-upstream
mission="docs/handoffs/$id"
git init -qb main "$origin"
mkdir -p "$origin/.sdd"
printf '%s\n' PROJECT_NAME=close-upstream-fixture TEST_CMD=true DEFAULT_BRANCH=main JIRA_ENABLED=false > "$origin/.sdd/config.sh"
git -C "$origin" add -- .
git -C "$origin" commit -qm 'Preparar checkout antes da integração'
git -C "$origin" branch auxiliary
git clone -q -- "$origin" "$box/single"
git clone -q -- "$origin" "$box/multiple"

write_pr() {
  mkdir -p "$origin/$mission"
  printf '%s\n' '---' "pr_url: https://github.com/fixture/repo/pull/$1" '---' > "$origin/$mission/50-pr.md"
  git -C "$origin" add -- "$mission/50-pr.md"
  git -C "$origin" commit -qm "Registrar integração do PR $1"
}
write_pr 8
main_tip="$(git -C "$origin" rev-parse HEAD)"
git -C "$origin" switch -q auxiliary
write_pr 9
aux_tip="$(git -C "$origin" rev-parse HEAD)"

cat > "$box/stub/gh" <<'STUB'
#!/usr/bin/env bash
[[ "$1 $2" == 'pr view' ]] || exit 99
printf '%s\n' "$3" >> "$QA_PR_CALLS"
printf 'MERGED\n'
STUB
chmod +x "$box/stub/gh"
git -C "$box/multiple" config --add branch.main.merge refs/heads/auxiliary

printf 'Fixture: %s\nBase: %s\nAuxiliar: %s\n' "$box" "$main_tip" "$aux_tip"
failed=0
for variant in single multiple; do
  repo="$box/$variant"
  calls="$box/$variant.calls"
  : > "$calls"
  test ! -e "$repo/$mission"
  upstream="$(git -C "$repo" rev-parse --symbolic-full-name 'main@{upstream}')"
  test "$upstream" = refs/remotes/origin/main
  rc=0
  (cd "$repo" && QA_PR_CALLS="$calls" "$runner" close "$id") > "$box/$variant.log" 2>&1 || rc=$?
  tip="$(git -C "$repo" rev-parse HEAD)"
  pr="$(cat "$calls")"
  printf '%s: rc=%s upstream=%s HEAD=%s PR=%s\n' "$variant" "$rc" "$upstream" "$tip" "$pr"
  git -C "$repo" config --get-all branch.main.merge
  cat "$box/$variant.log"
  if [[ "$rc" -ne 0 || "$tip" != "$main_tip" || "$pr" != https://github.com/fixture/repo/pull/8 ]]; then
    failed=1
  fi
done
exit "$failed"
```

## Boot da próxima fase

EXEC começa pela seção F2 deste handoff e pelo Check de F2 em `checkpoint.md`. Rode o bloco de reprodução com um remoto local de duas refs e confirme o vermelho no sensor antes de simplificar a seleção da base. Preserve os cenários de R1, R2 e R4 no bloco de fechamento de `tests/check-gates.sh`.

Na volta, QA executa o Check de F2 e repete a reprodução no novo SHA. REVIEW recebe os retestes de R4, R5, F1 e F2 com o OID e a URL observados. DOCS leva `anatomy-proposal.md` para `45-docs.md` e registra as medições em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Zero decisões pendentes.

## Riscos e não-feitos

- O fechamento foi exercitado com remotos locais e stubs de PR e Jira. A integração real e a limpeza do TODO seguem a prova pós-merge da ADR 0025.
- Com `CODEX_TEST_LOOPBACK=on`, uma regressão de socket pode aparecer só no último gate de EXEC. A prova de loopback do lote usa o adaptador simulado.
- A campanha reserva a rodada integral de mutação para o final. A suíte do runner conferiu 1.080 âncoras de mutação no SHA avaliado.

## Achados fora de escopo

A divergência entre o quadro PLAN-AUTO e o extrato de aceite já consta no item **O aceite deixa as medições do PLAN-AUTO com status de rascunho** em `TODO.md`, registrado pela REVIEW r1.
