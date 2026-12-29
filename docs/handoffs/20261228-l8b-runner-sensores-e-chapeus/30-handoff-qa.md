---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: QA
status: done
sessao: 01a2c2a5-8965-7c13-be3d-95a77c9e1775
data: 2026-12-29 13:38
gate: "Em db2ecb83a8be0e9ecd60acb63bc8fb5c32298277, com árvore limpa, o runner registrou rc 0 e `suite green` em 23 etapas de `tests/run-all.sh` no log `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261229-132434-kjDdhn.log`. `nice -n 10 timeout -k 5 430 bash tests/check-gates.sh` retornou rc 0 com 731 asserções. R7 e F4 deram `0 1 1 1 1`. `timeout -k 5 420 bash /tmp/sdd-l8b-qa-revalidacao.lDSU0U/replay-close.sh` retornou rc 0. `sdd close` selecionou a missão exata no checkout atrasado, pediu o nome completo para entradas datadas incompletas ou sem correspondência e fez zero consultas à vizinha nesses casos. Com a base ocupada, a CLI listou as provas dos itens resolvidos nos controles e preservou os dois checkouts. Saídas em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/`."
qa_tested_head: db2ecb83a8be0e9ecd60acb63bc8fb5c32298277
---

# Handoff — QA — Runner, sensores e chapéus

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Duas jornadas de terminal passaram em `db2ecb83`. A seleção da missão e a listagem com a base ocupada foram revalidadas.
R7 e F4 deram `0 1 1 1 1`. A suíte do runner passou nas 23 etapas.
Zero achados novos, specs de navegador, incrementos corretivos ou decisões para o humano.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, com base `main` e sem upstream configurado.
- **Último commit avaliado** `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277` · `docs(handoff): registrar o checklist de documentação do L8b`.
- **Working tree** limpo durante as medições.
- **Suíte** `tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas no log do runner.
- **E2E** As duas jornadas usaram o terminal. `E2E_CMD` está vazio e `APP_URL` está ausente.

## O que foi feito

- `7780ce59`, `c056deb8` · Na seleção da missão, o ID completo encontrou o PR e o ticket exatos, inclusive com refspec restrito. O slug local `neighbor` foi aceito. O formato datado incompleto parou antes do fetch. O prefixo datado com formato válido e sem correspondência exata foi recusado após o fetch. As recusas preservaram HEAD e fizeram zero consultas à vizinha.
- `341938bf`, `124847e3` · Na listagem com a base ocupada, o sensor confirmou as duas provas de integração, inclusive com refspec restrito, e a preservação de branch, HEAD, índice e árvore dos dois checkouts. O controle com fetch recusado suprimiu a listagem e a busca por evidência em cache.
- `7780ce59` · Nas entradas da r4, as quatro anomalias de seleção fizeram um fetch cada, retornaram rc 1 com pedido do nome completo e fizeram zero consultas à vizinha. Os scripts de seleção da r4 conservam a expectativa anterior em parte dos casos e retornaram rc 1. O comparador confirmou as recusas e os controles segundo o contrato de R7. Nos quatro casos de listagem, os dois controles mostraram a prova e as duas anomalias a omitiram. Os quatro preservaram ambos os HEADs.
- `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277` · `nice -n 10 timeout -k 5 430 bash tests/check-gates.sh` confirmou I4, I5, F1–F4 e R7. `timeout -k 5 420 bash /tmp/sdd-l8b-qa-revalidacao.lDSU0U/replay-close.sh` confirmou as reproduções da CLI. O checkpoint tem 17 incrementos `done`. O registro `docs/qa/bugs/` tem cinco entradas `verified`, uma `fixed` e zero `open`. As reproduções de F1–F4 estão abaixo.
- `2c643c93` · No log da suíte do runner, a fixture do pool passou na comparação serial e paralela e confirmou a ausência de descritores de slot herdados em leitura normal.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | 17 incrementos `done` e seus Checks e commits. |
| `20-handoff-exec.md` | Consertos de R7 e F4, recuperação da suíte e recibos dos 13 itens do lote. |
| `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261229-132434-kjDdhn.log` | Suíte verde do runner no SHA avaliado. |
| `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/check-gates.log` | Saída do sensor com 731 asserções e retorno em `check-gates.rc`. |
| `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/close-cells.log` | Verificação das células I4, I5, F1–F4 e R7 sobre a saída do sensor. |
| `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/replay-close.log` | Retestes F1–F4. O comparador dos casos da r4 está em `replay-verdict.log`. |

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

**Reteste pós-F2.** Em `b9c761b711eb3a450e77a19f037bc5a3c58b09ac`, o sensor `nice -n 10 bash tests/check-gates.sh`
repetiu o Check de F1 com `0 1 1`. Na repetição por `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-final.8UwQEq/close-exact.sh`,
`stale` e `control` retornaram rc 0 e cada um consultou uma única vez
`https://github.com/fixture/repo/pull/8`. Ambos avançaram para `2db7358a8685a5f98ef259d2511e85a93bf1a9c0`,
a ponta de `refs/heads/main` da fixture. Saída em `/tmp/sdd-l8b-qa-final.8UwQEq/close-exact.log`.

**Reteste pós-R6.** Em `f33d70a277b9f65679f65c6346f6b39cf554301c`, o Check de F1 deu `0 1 1`.
`nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r6.AUwGmL/close-exact.sh` retornou rc 0. `stale` e `control` consultaram só o PR 8 e avançaram até a ponta remota `6584870454fdde7071877dc487e1c3766b2bd6b0`.

**Reteste pós-F3.** Em `0222e3b0943c64b5db10ab993eb02c93430a6cbb`, o Check de F1 deu `0 1 1`. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.TGwT76/close-exact.sh` confirmou rc 0 em `stale`
e `control`, cada qual com uma consulta ao PR 8 e fast-forward para `ae86eed492aab4395cb993754a0a0fc99a593416`,
a ponta de `refs/heads/main` da fixture. Saída em `/tmp/sdd-l8b-qa-close.TGwT76/close-exact.log`.

**Reteste pós-R7.** Em `edb385cb7d770f2370132d04a9ed4be6656c530b`, `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-exact.sh` confirmou rc 0 nos dois clones atrasados. Cada um consultou só o PR 8 e avançou para `994a9673c69d06cd9754857f1ad372a93316546b`, a ponta de `refs/heads/main`. As marcas da célula F1 no log da suíte dão `0 1 1`. Saída em `/tmp/sdd-l8b-qa-r7.zkIDjf/close-exact.log`.

**Reteste pós-F4.** Em `c02745bd26beb1c372ae9646e42fd5a778db2382`, o Check de F1 deu `0 1 1`. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-exact.sh` retornou rc 0. `stale` e `control` consultaram apenas o PR 8 e avançaram para `c8ad580ed8b76379ad055c28be48ae3105f91c6e`, a ponta de `main` na fixture. Saída em `/tmp/sdd-l8b-qa-f4.yHiO2A/close-exact.log`.

**Reteste da árvore revisada.** Em `d64fa745a48fbe34c93452579ea540b509f56c71`, o Check deu `0 1 1`. Os dois clones atrasados retornaram rc 0, consultaram apenas o PR 8 e avançaram à ponta da base. Saída em `/tmp/sdd-l8b-qa-close-final.uLZg0m/close-exact.log`.

**Reteste em `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277`.** O Check deu `0 1 1`. Os dois clones atrasados retornaram rc 0, consultaram só o PR 8 e avançaram à ponta da base. Saída em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/close-exact.log`.

### F2 — Simplificar e refazer a seleção da base em `sdd close`

**Jornada.** Em dois clones atrasados, executar `sdd close 20261228-close-upstream` com o upstream de `main` apontando para `origin/main`. No segundo clone, acrescentar `refs/heads/auxiliary` como segunda entrada de `branch.main.merge`. Ambas as refs contêm a missão exata, com PRs distintos. O stub responde `MERGED` nos dois casos e registra a URL consultada.

**Observado em `b0bd893f38a8a3cff76941e20f3b78c51f5186c0`.** O Git informou `refs/remotes/origin/main` por `git rev-parse --symbolic-full-name 'main@{upstream}'` nos dois clones. Com uma entrada, o comando retornou rc 0, consultou apenas o PR 8 e avançou para `7c5c54fbace547678f036f03875d51b685a60c4b`, a ponta de `main`. Com duas entradas, retornou rc 0, consultou apenas o PR 9 e avançou a `main` local para `087cc6b793281236814c2505b867d9e9ae96836b`, a ponta de `auxiliary`, com mensagem de fast-forward para `origin/main`. O script retornou rc 1 pela divergência de PR e HEAD. O Git 2.43.0 documenta entradas múltiplas em `git help config`, na seção `branch.<name>.merge`. A fixture com duas entradas também confirmou `origin refs/heads/main` via `git for-each-ref --format='%(upstream:remotename) %(upstream:remoteref)' refs/heads/main`.

**Esperado.** Nos dois clones, consultar somente o PR 8 e avançar a base local até o commit recém-obtido de `refs/heads/main`. O script deve retornar rc 0. Preservar a recusa de leitura inconclusiva, os dois checkouts no caso da base ocupada e o uso do OID da própria invocação com fetch concorrente.

**Causa e reincidência.** F1 (`dd5c0593`) e R1 (`6efc78ae`) corrigiram a seleção da missão exata e distinguiram sua ausência de uma busca inconclusiva. R2 (`438d8adc`) fixou a origem do OID, e R4 (`82301cd7`) distinguiu configuração ausente de erro de leitura. Todos tratam da procedência da evidência usada para escolher a missão e a base. Ao abrir F2, faltava representar o upstream efetivo de `DEFAULT_BRANCH` quando a configuração contém mais de uma ref de mescla. Em `bin/sdd:15236`, `close_fetch_base` usava `git config --get`, que devolvia `refs/heads/auxiliary` na fixture. `cmd_close` usava o OID desse fetch tanto para localizar o PR quanto para avançar `main`. O conserto em `22aa9320` obtém do Git o remoto e a ref do upstream na mesma consulta e preserva a captura do OID por ref temporária.

**Reprodução.** Da raiz do kit, defina `qa_tmp=$(mktemp -d /tmp/sdd-l8b-qa-f2.XXXXXX)`, salve o bloco como `"$qa_tmp/close-merge-config.sh"` e rode `nice -n 10 timeout 100 bash "$qa_tmp/close-merge-config.sh"`. A saída da reprodução anterior ao conserto está em `/tmp/sdd-l8b-qa-r5.BgDcVz/close-merge-config.log`.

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

**Reteste concluído.** Em `b9c761b711eb3a450e77a19f037bc5a3c58b09ac`, `nice -n 10 bash tests/check-gates.sh`
retornou rc 0 e o Check de F2 deu `0 1 1 1`. A configuração ilegível foi recusada antes
do fetch e de consultas a PR ou Jira. Os controles de base ocupada e fetch concorrente passaram.
Saída em `/tmp/sdd-l8b-qa-final.8UwQEq/check-gates.log`.

Com `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-final.8UwQEq/close-merge-config.sh`, `single` e `multiple` retornaram rc 0,
informaram `refs/remotes/origin/main` e consultaram uma única vez cada
`https://github.com/fixture/repo/pull/8`. Ambos avançaram para `e1d50bfca358e828962b218edc664b2509e5f484`,
a ponta de `refs/heads/main`. A ponta de `auxiliary` era `0e4e4ca43f963a0ec8a38204ff499b4abd72ef69`.
Saída em `/tmp/sdd-l8b-qa-final.8UwQEq/close-merge-config.log`. O checkpoint registra F2 como `done`, com o conserto `22aa9320`.
A reprodução de F2 está nesta seção e o registro `docs/qa/bugs/` tem zero bugs `open`.

**Reteste pós-R6.** Em `f33d70a277b9f65679f65c6346f6b39cf554301c`, o Check de F2 deu `0 1 1 1`.
`nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-r6.AUwGmL/close-merge-config.sh` retornou rc 0. Com uma ou duas entradas válidas, os clones consultaram só o PR 8 e avançaram até `0d376fa8caf25f21585b2949d78af12400d29708`, a ponta de `refs/heads/main` da fixture.

**Reteste pós-F3.** Em `0222e3b0943c64b5db10ab993eb02c93430a6cbb`, o Check de F2 deu `0 1 1 1`.
`env -u GIT_CONFIG_GLOBAL nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.TGwT76/close-merge-config.sh` retornou rc 0. Os dois clones informaram `refs/remotes/origin/main`, consultaram apenas o PR 8 e avançaram
ao OID `ef6e7f84b9a0f7934818567e3aec2efcb9ab10d8` de `main`. O comando deixa a fixture gravar a configuração Git
global no seu `HOME` descartável. Saída em `/tmp/sdd-l8b-qa-close.TGwT76/close-merge-config-retest.log`.

**Reteste pós-R7.** Em `edb385cb7d770f2370132d04a9ed4be6656c530b`, `env -u GIT_CONFIG_GLOBAL nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-close.TGwT76/close-merge-config.sh` confirmou rc 0 com uma e duas refs de mescla. Cada clone consultou só o PR 8 e avançou para `8d195b848efa930918e164a6ed91a617f8a08b0e`, a ponta de `main`. As marcas da célula F2 no log da suíte dão `0 1 1 1`. Saída em `/tmp/sdd-l8b-qa-r7.zkIDjf/close-merge-config.log`.

**Reteste pós-F4.** Em `c02745bd26beb1c372ae9646e42fd5a778db2382`, o Check de F2 deu `0 1 1 1`. `nice -n 10 timeout 100 bash /tmp/sdd-l8b-qa-f4.yHiO2A/close-merge-config.sh` retornou rc 0. Com uma ou duas refs de mescla, ambos os clones consultaram apenas o PR 8 e avançaram para `be689dddcc0e5c253b0a458d08b99aa98c349e01`, a ponta de `refs/heads/main`. A fixture gravou a configuração global do Git em arquivo descartável. Saída em `/tmp/sdd-l8b-qa-f4.yHiO2A/close-merge-config.log`.

**Reteste da árvore revisada.** Em `d64fa745a48fbe34c93452579ea540b509f56c71`, o Check deu `0 1 1 1`. Com uma ou duas refs de mescla, os clones consultaram apenas o PR 8 e avançaram à ponta de `refs/heads/main`. Saída em `/tmp/sdd-l8b-qa-close-final.uLZg0m/close-merge-config.log`.

**Reteste em `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277`.** O Check deu `0 1 1 1`. Com uma ou duas refs de mescla, os clones retornaram rc 0, consultaram só o PR 8 e avançaram à mesma ponta de `main`. Saída em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/close-merge-config.log`.

### F3 — Simplificar e refazer a descoberta da base com configuração vazia

**Jornada.** Em um clone atrasado que já tem a missão vizinha, executar
`sdd close 20261228-close-empty-upstream`. A missão exata está no remoto. Os stubs associam
PR 8 e FIX-8 à missão exata, PR 7 e FIX-7 à vizinha. Todos os PRs estão `MERGED` e
todos os tickets estão `Done` na fixture.

**Observado em `f33d70a277b9f65679f65c6346f6b39cf554301c` com Git 2.43.0.** O leitor de configuração retornou rc 0
para a chave presente com valor vazio. O fechamento retornou rc 0, sem fetch e com HEAD
inalterado, mas consultou uma vez cada o PR 7 e o FIX-7 nos três casos abaixo. A reprodução
retornou rc 1. Com a configuração válida, houve um fetch, uma consulta ao PR 8 e outra ao
FIX-8 e avanço ao OID remoto. Quando as chaves estavam ausentes, o leitor retornou rc 1 e a
abreviação selecionou o PR 7 e o FIX-7, conforme o controle existente.

| Entrada explícita | Retorno do leitor | Consultas de `sdd close` |
|---|---|---|
| `branch.main.remote` vazio com `merge=refs/heads/main` | rc 0 e valor vazio para `remote` | PR 7 e FIX-7 |
| `branch.main.merge` vazio com `remote=origin` | rc 0 e valor vazio para `merge` | PR 7 e FIX-7 |
| Primeira ref de mescla vazia e segunda `refs/heads/main`, com `remote=origin` | rc 0 com primeira linha vazia para `merge` | PR 7 e FIX-7 |

**Esperado.** Nos três casos, rc 1, diagnóstico de busca inconclusiva, zero fetches,
zero consultas a PR ou Jira e HEAD preservado. Preservar a abreviação com chave ausente, a
seleção da primeira de duas refs válidas, a recusa de erro de leitura, a busca explícita com
mapeamento restrito e a leitura das resoluções com a base ocupada.

**Causa e reincidência.** R2 (`438d8adc`), R4 (`82301cd7`), F2 (`22aa9320`) e R6
(`124847e3`) tratam da procedência da evidência de base que governa a seleção da missão. Eles
fixaram, respectivamente, o OID da própria invocação, a distinção entre erro de leitura e
ausência, a primeira ref de mescla e a busca do par configurado fora do mapeamento.
Em `bin/sdd:15234`, `close_fetch_base` ainda entrega o mesmo retorno para chave ausente
e chave lida com valor vazio. Falta o estado de configuração presente e inválida.
Refazer a descoberta da base preservando o resultado da leitura até classificar o par,
com uma fronteira única entre ausência, destino determinado e busca inconclusiva.
A superfície do conserto é `close_fetch_base`. O Check reaproveita as jornadas existentes
de seleção e listagem e pede o sensor da nova entrada no mesmo `tests/check-gates.sh`.

**Reprodução.** Na raiz do kit, salve o bloco como `close-empty-upstream.sh` em um
diretório obtido com `qa_tmp=$(mktemp -d)` e rode
`nice -n 10 timeout 40 bash "$qa_tmp/close-empty-upstream.sh"`. A saída da execução está
em `/tmp/sdd-l8b-qa-r6.AUwGmL/close-empty-upstream.log`.

```bash
#!/usr/bin/env bash
set -euo pipefail
root=$(pwd -P)
mapfile -t git_vars < <(git rev-parse --local-env-vars)
unset "${git_vars[@]}"
export GIT_ALLOW_PROTOCOL=file GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
box=$(mktemp -d /tmp/sdd-close-empty-upstream.XXXXXX)
export GIT_COMMITTER_NAME=Fixture GIT_COMMITTER_EMAIL=fixture@example.test
export GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.test
mkdir -p "$box/stub" "$box/seed/.sdd" "$box/kit"
cp -r "$root"/{agents,bin,commands,config,templates,tests} "$box/kit/"
runner="$box/kit/bin/sdd"
export PATH="$box/stub:$PATH" SDD_ACLI_BIN="$box/stub/acli"
id=20261228-close-empty-upstream
write_mission() {
  local dir="$1/docs/handoffs/$2" number="$3"
  mkdir -p "$dir"
  printf '%s\n' '---' "pr_url: https://github.com/fixture/repo/pull/$number" '---' > "$dir/50-pr.md"
  printf '%s\n' '---' "issue: FIX-$number" '---' > "$dir/10-ticket.md"
}
git -C "$box/seed" init -qb main
printf '%s\n' PROJECT_NAME=close-fixture TEST_CMD=true DEFAULT_BRANCH=main JIRA_ENABLED=true > "$box/seed/.sdd/config.sh"
printf '%s\n' '.sdd/logs/' > "$box/seed/.gitignore"
write_mission "$box/seed" "$id-neighbor" 7
git -C "$box/seed" add .
git -C "$box/seed" commit -qm 'Registrar a missão vizinha'
git clone -q "$box/seed" "$box/remote"
write_mission "$box/remote" "$id" 8
git -C "$box/remote" add .
git -C "$box/remote" commit -qm 'Integrar a missão exata'
exact_tip=$(git -C "$box/remote" rev-parse HEAD)

cat > "$box/stub/gh" <<'STUB'
#!/usr/bin/env bash
[[ "$1 $2" == 'pr view' ]] || exit 99
printf '%s\n' "$3" >> "$QA_PR"
printf '%s\n' MERGED
STUB
cat > "$box/stub/acli" <<'STUB'
#!/usr/bin/env bash
[[ "$1 $2 $3 $4" == 'jira workitem search --jql' ]] || exit 99
printf '%s\n' "$5" >> "$QA_JIRA"
case "$5" in
  'key = FIX-7 AND statusCategory = Done') printf '%s\n' '[{"key":"FIX-7"}]' ;;
  'key = FIX-8 AND statusCategory = Done') printf '%s\n' '[{"key":"FIX-8"}]' ;;
  *) exit 99 ;;
esac
STUB
chmod +x "$box/stub/gh" "$box/stub/acli"

printf 'Fixture: %s\n' "$box"
failed=0
for variant in valid absent empty-remote empty-merge empty-first-merge; do
  repo="$box/$variant"
  git clone -q "$box/seed" "$repo"
  git -C "$repo" remote set-url origin "$box/remote"
  before=$(git -C "$repo" rev-parse HEAD)
  case "$variant" in
    absent) git -C "$repo" branch --unset-upstream main ;;
    empty-remote) git -C "$repo" config branch.main.remote '' ;;
    empty-merge) git -C "$repo" config branch.main.merge '' ;;
    empty-first-merge)
      git -C "$repo" config branch.main.merge ''
      git -C "$repo" config --add branch.main.merge refs/heads/main
      ;;
  esac
  for key in remote merge; do
    cfg_rc=0
    cfg=$(git -C "$repo" config --get-all "branch.main.$key") || cfg_rc=$?
    printf '%s %s: rc=%s valor=%q\n' "$variant" "$key" "$cfg_rc" "$cfg"
  done
  : > "$box/$variant.pr"
  : > "$box/$variant.jira"
  : > "$box/$variant.trace"
  rc=0
  (cd "$repo" && GIT_TRACE="$box/$variant.trace" QA_PR="$box/$variant.pr" \
    QA_JIRA="$box/$variant.jira" "$runner" close "$id") > "$box/$variant.out" 2>&1 || rc=$?
  fetches=$(grep -c 'built-in: git fetch ' "$box/$variant.trace") || :
  pr=$(cat "$box/$variant.pr")
  jira=$(cat "$box/$variant.jira")
  after=$(git -C "$repo" rev-parse HEAD)
  printf '%s close: rc=%s fetches=%s PR=<%s> Jira=<%s> HEAD=%s→%s\n' \
    "$variant" "$rc" "$fetches" "$pr" "$jira" "$before" "$after"
  cat "$box/$variant.out"
  case "$variant" in
    valid)
      [[ "$rc:$fetches:$after" == "0:1:$exact_tip" && "$pr" == https://github.com/fixture/repo/pull/8 &&
        "$jira" == 'key = FIX-8 AND statusCategory = Done' ]] || exit 2 ;;
    absent)
      [[ "$rc:$fetches:$after" == "0:0:$before" && "$pr" == https://github.com/fixture/repo/pull/7 &&
        "$jira" == 'key = FIX-7 AND statusCategory = Done' ]] || exit 2 ;;
    *)
      [[ "$rc:$fetches:$after" == "1:0:$before" && -z "$pr" && -z "$jira" ]] || failed=1
      grep -qF 'remote lookup is inconclusive' "$box/$variant.out" || failed=1 ;;
  esac
done
exit "$failed"
```

**Validade do bloco acima.** Ele registra a regra anterior a R7. Desde R7, a variante `absent` retorna rc 1 sem consultar PR ou Jira, e o bloco para nela com rc 2. Para repetir as variantes vazias na regra atual, troque a expectativa de `absent` por `"1:0:$before"` com `-z "$pr"` e `-z "$jira"`.

**Reteste concluído.** Em `0222e3b0943c64b5db10ab993eb02c93430a6cbb`, após o conserto `02948f9c`,
o Check de F3 deu `0 1 1 1`. A reprodução `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-close.TGwT76/close-empty-upstream.sh`
retornou rc 0 nos cinco casos.

| Entrada | Resultado no reteste |
|---|---|
| Configuração válida | rc 0, um fetch, PR 8, FIX-8 e avanço a `301228af51e0d5069263f40bdd200757a16e3a35`, a ponta da base remota. |
| Chaves ausentes | rc 0, zero fetches, PR 7, FIX-7 e HEAD preservado. |
| Remoto vazio | rc 1, busca inconclusiva, zero fetches, zero consultas a PR ou Jira e HEAD preservado. |
| Ref de mescla vazia | rc 1, busca inconclusiva, zero fetches, zero consultas a PR ou Jira e HEAD preservado. |
| Primeira ref de mescla vazia e segunda válida | rc 1, busca inconclusiva, zero fetches, zero consultas a PR ou Jira e HEAD preservado. |

Saídas em `/tmp/sdd-l8b-qa-close.TGwT76/close-empty-upstream.log` e `/tmp/sdd-l8b-qa-close.TGwT76/check-gates.log`.
F3 está `done` no checkpoint com reprodução nesta seção. O registro de QA tem zero bugs `open`.

**Reteste pós-R7.** Em `edb385cb7d770f2370132d04a9ed4be6656c530b`, `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-empty-upstream-r7.sh` retornou rc 0. Os três valores vazios foram recusados com zero fetches e zero consultas, com HEAD preservado. O controle com as chaves ausentes passou a exigir o nome completo, conforme R7. O controle válido consultou o PR 8 e o FIX-8 e avançou à ponta remota. As marcas da célula F3 no log da suíte dão `0 1 1 1`. Saída em `/tmp/sdd-l8b-qa-r7.zkIDjf/close-empty-upstream-r7.log`.

**Reteste pós-F4.** Em `c02745bd26beb1c372ae9646e42fd5a778db2382`, o Check de F3 deu `0 1 1 1`. `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-r7.zkIDjf/close-empty-upstream-r7.sh` retornou rc 0. As três configurações vazias e o caso sem upstream foram recusados com HEAD preservado, zero fetches e zero consultas. O controle com upstream válido consultou somente o PR 8 e o FIX-8 e avançou à ponta remota. Saída em `/tmp/sdd-l8b-qa-f4.yHiO2A/close-empty-upstream.log`.

**Reteste da árvore revisada.** Em `d64fa745a48fbe34c93452579ea540b509f56c71`, o Check deu `0 1 1 1`. Os três casos de valor vazio e o caso sem upstream preservaram HEAD e retornaram rc 1 antes de fetch, PR ou Jira. O controle válido buscou a base, consultou o PR 8 e o FIX-8 e avançou à ponta obtida. Saída em `/tmp/sdd-l8b-qa-close-final.uLZg0m/close-empty-upstream.log`.

**Reteste em `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277`.** O Check deu `0 1 1 1`. Os três casos de valor vazio e o caso sem upstream preservaram HEAD e retornaram rc 1 antes de fetch, PR ou Jira. O controle válido buscou a base, consultou PR 8 e FIX-8 e avançou à ponta obtida. Saída em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/close-empty-upstream.log`.

### F4 — Simplificar e refazer a classificação de nomes datados em `sdd close`

**Jornada e entrada.** Em um checkout sem upstream cuja única missão é
`20261228-close-r7-neighbor`, execute `sdd close 20261228-` e
`sdd close 20261228`. Os stubs registram cada consulta e respondem `MERGED` para
o PR 7 e `Done` para o FIX-7.

**Observado em `edb385cb7d770f2370132d04a9ed4be6656c530b`.** As duas entradas retornaram rc 0, consultaram
uma vez cada o PR 7 e o FIX-7 e chegaram ao caminho de fechamento da missão vizinha. O
HEAD permaneceu em `982dc42cb02c35ebd30e51d04f9ee185beaff027`. O controle
`20261228-close-r7`, com parte do slug datado, retornou rc 1, pediu o nome completo e
fez zero consultas. O ID completo da vizinha e o slug sem data `neighbor` retornaram
rc 0 e consultaram apenas o PR 7 e o FIX-7.

**Esperado.** Para as três formas datadas sem correspondência exata, rc 1, pedido do
nome completo, zero consultas a PR ou Jira e HEAD preservado. `docs/pipeline.md:1097`
exige correspondência exata para nome datado e reserva a resolução local por slug
para entradas sem data.

**Causa e reincidência.** F1 (`dd5c0593`), R1 (`6efc78ae`), R4 (`82301cd7`) e
R7 (`7780ce59`) tratam da mesma classe de erro na seleção. Uma busca sem confirmação
exata acaba escolhendo uma missão vizinha por correspondência parcial. Em `bin/sdd:15364`,
`cmd_close` usa a gramática de ID completo para decidir a rota. Falta representar a
entrada datada incompleta, que hoje cai em `resolve_mission` e é tratada como slug.
Simplificar a seleção em `cmd_close` para que a classificação da entrada decida a rota
uma vez. A entrada com data só pode fechar por correspondência exata. Preservar os
controles já cobertos de nome exato local e remoto, slug sem data, configuração
inconclusiva e listagem com a base ocupada. R2, F2, R6 e F3 tratam da origem do OID ou da
configuração da base. A reprodução de F4 usa somente a resolução local e começará pelo
sensor existente em `tests/check-gates.sh`.

**Reprodução.** Na raiz do kit, defina `qa_tmp=$(mktemp -d)`, salve o bloco
em `"$qa_tmp/close-incomplete-date.sh"` e execute
`nice -n 10 timeout 40 bash "$qa_tmp/close-incomplete-date.sh"`. O script retorna
rc 1 com o defeito e rc 0 quando as três recusas e os dois controles passam.
A saída desta execução está em `/tmp/sdd-l8b-qa-r7.zkIDjf/close-incomplete-date.log`.

```bash
#!/usr/bin/env bash
set -euo pipefail
root=$(pwd -P)
mapfile -t git_vars < <(git rev-parse --local-env-vars)
unset "${git_vars[@]}"
export GIT_ALLOW_PROTOCOL=file GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 LC_ALL=C
box=$(mktemp -d)
mkdir -p "$box/kit"
cp -r "$root"/{agents,bin,commands,config,templates,tests} "$box/kit/"
runner="$box/kit/bin/sdd"
repo="$box/repo"
mission=20261228-close-r7-neighbor
dir="$repo/docs/handoffs/$mission"
mkdir -p "$repo/.sdd" "$dir" "$box/stub"
git -C "$repo" init -qb main
git -C "$repo" config user.name Fixture
git -C "$repo" config user.email fixture@example.test
printf '%s\n' PROJECT_NAME=close-date-fixture TEST_CMD=true DEFAULT_BRANCH=main JIRA_ENABLED=true > "$repo/.sdd/config.sh"
printf '%s\n' '.sdd/logs/' > "$repo/.gitignore"
printf '%s\n' '---' 'pr_url: https://github.com/fixture/repo/pull/7' '---' > "$dir/50-pr.md"
printf '%s\n' '---' 'issue: FIX-7' '---' > "$dir/10-ticket.md"
git -C "$repo" add .
git -C "$repo" commit -qm 'Registrar a única missão local da data'
cat > "$box/stub/gh" <<'GH'
#!/usr/bin/env bash
[[ "$1 $2" == 'pr view' ]] || exit 99
printf '%s\n' "$3" >> "$QA_PR"
printf 'MERGED\n'
GH
cat > "$box/stub/acli" <<'ACLI'
#!/usr/bin/env bash
[[ "$1 $2 $3 $4 $5" == 'jira workitem search --jql key = FIX-7 AND statusCategory = Done' ]] || exit 99
printf '%s\n' "$5" >> "$QA_JIRA"
printf '%s\n' '[{"key":"FIX-7"}]'
ACLI
chmod +x "$box/stub/gh" "$box/stub/acli"
export PATH="$box/stub:$PATH" SDD_ACLI_BIN="$box/stub/acli" SDD_STATE_DIR="$box/state"
export QA_PR="$box/pr" QA_JIRA="$box/jira"
before=$(git -C "$repo" rev-parse HEAD)
printf 'Fixture %s, HEAD inicial %s\n' "$repo" "$before"
failed=0
for input in "$mission" neighbor 20261228-close-r7 20261228- 20261228; do
  : > "$QA_PR"
  : > "$QA_JIRA"
  rc=0
  (cd "$repo" && "$runner" close "$input") > "$box/out" 2>&1 || rc=$?
  pr=$(cat "$QA_PR")
  jira=$(cat "$QA_JIRA")
  after=$(git -C "$repo" rev-parse HEAD)
  printf '%s: rc=%s PR=<%s> Jira=<%s> HEAD=%s\n' "$input" "$rc" "$pr" "$jira" "$after"
  cat "$box/out"
  [[ "$before" == "$after" ]] || exit 2
  case "$input" in
    "$mission"|neighbor)
      [[ "$rc" == 0 && "$pr" == https://github.com/fixture/repo/pull/7 &&
        "$jira" == 'key = FIX-7 AND statusCategory = Done' ]] || exit 2 ;;
    *)
      if [[ "$rc" != 1 || -n "$pr" || -n "$jira" ]] ||
        ! grep -Fq 'use the full mission name' "$box/out"; then
        failed=1
      fi ;;
  esac
done
exit "$failed"
```

**Reteste pós-F4.** Em `c02745bd26beb1c372ae9646e42fd5a778db2382`, o Check de F4 deu `0 1 1 1 1`. Com o conserto `c056deb8`, `nice -n 10 timeout 40 bash /tmp/sdd-l8b-qa-f4.yHiO2A/close-incomplete-date.sh` retornou rc 0. `20261228-close-r7`, `20261228-` e `20261228` retornaram rc 1, pediram `use the full mission name` e fizeram zero consultas a PR ou Jira. O ID completo e o slug `neighbor` retornaram rc 0 e consultaram só o PR 7 e o FIX-7. Os cinco casos preservaram HEAD. O sensor também confirmou a recusa do fragmento da data e do dígito isolado, a seleção exata com e sem fetch restrito e a listagem das duas provas com a base ocupada. Saídas em `/tmp/sdd-l8b-qa-f4.yHiO2A/close-incomplete-date.log` e `/tmp/sdd-l8b-qa-f4.yHiO2A/check-gates.log`.

**Reteste da árvore revisada.** Em `d64fa745a48fbe34c93452579ea540b509f56c71`, o Check deu `0 1 1 1 1`. A entrada `20261228-close-r7`, a data com hífen e a data isolada retornaram rc 1, pediram o nome completo e fizeram zero consultas a PR ou Jira. O ID local completo e `neighbor` retornaram rc 0 e consultaram só o PR 7 e o FIX-7. Os cinco casos preservaram HEAD. O sensor também verificou o fragmento da data e o dígito isolado. Saída em `/tmp/sdd-l8b-qa-close-final.uLZg0m/close-incomplete-date.log`.

**Reteste em `db2ecb83a8be0e9ecd60acb63bc8fb5c32298277`.** O Check deu `0 1 1 1 1`. O prefixo datado com slug parcial, a data com hífen e a data isolada pediram o nome completo, com rc 1 e zero consultas. O ID completo local e `neighbor` consultaram só PR 7 e FIX-7, com rc 0. Os cinco casos preservaram HEAD. Saída em `/tmp/sdd-l8b-qa-revalidacao.lDSU0U/close-incomplete-date.log`.

## Boot da próxima fase

Confira `qa_tested_head` e as células R7 e F4 de `checkpoint.md`. Da raiz do checkout, `nice -n 10 timeout -k 5 430 bash tests/check-gates.sh` executa os dois controles.
As reproduções da CLI estão nos blocos das seções F1 a F4 deste handoff, a executar da raiz do kit, com a ressalva do bloco de F3. A versão combinada usada nesta sessão ficou só em `/tmp` e não é necessária. As seções **Conserto da REVIEW r4 — R7** e **Retorno da QA — F4** de `20-handoff-exec.md` registram o contrato e os casos corrigidos.
Para a publicação, consulte o checklist e a proposta para a rule protegida em `45-docs.md` e o extrato `04-extrato-de-aceite.md`. `bash bin/sdd why 20261228-l8b-runner-sensores-e-chapeus DOCS` informa o veredito do gate de documentação.

## Pendências / Decisions for a Human

Zero decisões pendentes.

## Riscos e não-feitos

- PR, Jira e remotos foram simulados localmente. A integração real e a limpeza do TODO dependem da prova pós-merge da ADR 0025.
- O limite aceito em R7 permite que uma quebra de linha na configuração Git ou uma troca de upstream durante o comando direcione o fetch a outra base. Com a base ocupada, a listagem é informativa e pode atribuir a prova a um commit de outra ref, conforme `docs/pipeline.md` e o registro decidido em `TODO.md`.
- No limite aceito após REVIEW r7, uma falha de `find /proc/self/fd` pode fazer a fixture do pool contar zero slots sem concluir a medição. A leitura válida detecta o slot herdado, conforme o registro decidido em `TODO.md`.
- Com `CODEX_TEST_LOOPBACK=on`, uma regressão de socket pode aparecer só no último gate de EXEC. A prova de loopback do lote usa o adaptador simulado.
- A campanha reserva a mutação integral para o final. A suíte do runner conferiu as 1.080 âncoras de mutação.

## Achados fora de escopo

Zero achados novos. O `TODO.md` já registra a divergência do quadro PLAN-AUTO, a intermitência das jornadas de planejamento do worker e a busca de referências sem recibo verificável.
