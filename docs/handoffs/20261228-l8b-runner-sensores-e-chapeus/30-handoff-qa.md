---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: QA
status: done
sessao: 01a2be75-054e-7263-adf8-006ffe22337b
data: 2026-12-28 18:06
gate: 'No SHA c64edfa3c5c24c7a9fd79cb5c79db0cf2adbe3f8, o runner executou `tests/run-all.sh` com rc 0 e `suite green` em 23 etapas. Saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-175326-kHg2ht.log`. No mesmo SHA, `bash tests/check-gates.sh`, pelo Check de F1 em `checkpoint.md`, retornou rc 0 e as duas marcas esperadas (`0 1 1`). `nice -n 10 bash "$qa_tmp/close-exact.sh"` (seção F1) confirmou rc 0 em `stale` e `control`, uma única consulta ao PR 8 por caso e avanço por fast-forward até o tip remoto. Na QA inicial sobre ad6c58377d8355752cc18568eb17490bffea37bc, `nice -n 10 bash tests/check-preflight.sh` confirmou a retomada e a recusa de uma segunda falha, `nice -n 10 bash tests/check-worker.sh` confirmou o lançamento seletivo, `nice -n 10 bash tests/check-gates.sh` aprovou dois ADRs e listou duas provas com a base ocupada, `nice -n 10 bash tests/check-autonomy.sh` entregou a reincidência aos três chapéus, `nice -n 10 bash tests/check-health.sh` avisou a partir de 30 dias sem mudar o rc e `nice -n 10 bash tests/check-codex-runner.sh` confirmou os dois perfis. Os seis sensores retornaram rc 0.'
qa_tested_head: c64edfa3c5c24c7a9fd79cb5c79db0cf2adbe3f8
---

# Handoff — QA — Runner, sensores e chapéus

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

QA percorreu sete jornadas de terminal em seis sensores e repetiu o fechamento de F1.
O único achado virou F1, corrigido pelo EXEC e verificado neste reteste.
Zero specs de navegador e zero decisões para o humano.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream configurado. A base da missão é `main`.
- **Último commit avaliado** `c64edfa3c5c24c7a9fd79cb5c79db0cf2adbe3f8` — `docs(exec): registrar o F1 e devolver a missão à QA`.
- **Working tree** limpo durante as medições.
- **Suíte** `tests/run-all.sh` retornou rc 0 e `suite green` em 23 etapas no gate de EXEC. Saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-175326-kHg2ht.log`.
- **E2E** Jornada de terminal, com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `f35e2094` — QA registrou as jornadas iniciais e encaminhou o defeito de seleção de missão em F1.
- `dd5c0593` — EXEC corrigiu a precedência da busca e adicionou a regressão ao sensor de fechamento.
- `c64edfa3` — QA repetiu o Check e a jornada de F1 na árvore entregue pelo EXEC.

Jornadas da QA inicial no SHA `ad6c58377d8355752cc18568eb17490bffea37bc`. As fixtures usaram diretórios temporários, repositórios locais e stubs de integrações externas.

| Jornada | Comando | Observação |
|---|---|---|
| Retomar pelo estado em disco | `nice -n 10 bash tests/check-preflight.sh` | rc 0, 270 marcas `ok`. O primeiro lançamento recusou vermelho e sujeira. A retomada mostrou F1 e R2 nos casos correspondentes, com log e IDs. Os 36 arquivos gerados ficaram no checkout da fixture e a revisão recusou a árvore suja. Depois do conserto do F1 da fixture, a segunda falha manteve EXEC vermelho. No Codex, a cópia divergente gerou aviso. |
| Lançar pelo worker em Codex | `nice -n 10 bash tests/check-worker.sh` | rc 0, 212 marcas `ok`. A retomada autorizada chamou o runner uma vez. Aviso incompleto, missão divergente, scaffold e preflight com rc diferente de zero foram recusados. |
| Aceitar dois ADRs | `nice -n 10 bash tests/check-gates.sh` | rc 0, 697 marcas `ok` no sensor compartilhado com o fechamento. O aceite incluiu os dois ADRs num commit. O segundo `--spec` foi recusado. Os controles protegeram ambos os inventários, a âncora do segundo status e a exigência do segundo ADR em EXEC. |
| Fechar com a base ocupada | `nice -n 10 bash tests/check-gates.sh` | Na mesma execução, `sdd close` listou as duas provas da base obtida, preservou HEAD, branch, índice e arquivos dos dois checkouts da fixture e omitiu a lista após fetch recusado. O caso complementar com um nome local parecido reproduziu F1. |
| Receber a reincidência no boot | `nice -n 10 bash tests/check-autonomy.sh` | rc 0, 691 marcas `ok`. QA, REVIEW e EXEC receberam F1 e R1 da fixture no mesmo lugar. Entradas repetidas ou pendentes e arquivos de teste, documentação e handoff ficaram fora da lista. O contador de `TEST_CMD` ficou em zero com incremento aberto. |
| Conferir prazo no `health` | `nice -n 10 bash tests/check-health.sh` | rc 0, 95 marcas `ok`. Aos 29 dias houve silêncio, aos 30 e 31 houve aviso. Histórico ausente ou inválido também gerou aviso, mantendo o rc do health. A fixture confirmou renovação do prazo e zero consulta externa pelo lembrete. |
| Selecionar o perfil de loopback | `nice -n 10 bash tests/check-codex-runner.sh` | rc 0, 221 marcas `ok`. O adaptador simulado recebeu o perfil offline com a opção desligada e `127.0.0.1` com a opção ligada na configuração. O host de E2E da fixture permaneceu separado. |

A saída da suíte do runner também contém `anchors use the relevant tree (12 probe(s))` para I1 e `null discard keeps real merges guarded` para I2.

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | F1 em `done` no conserto `dd5c0593`, com Check para a regressão e a jornada. |
| `checkpoint-notas.md` | Encaminhamento de F1 e registro do reteste. |
| `30-handoff-qa.md` | Reprodução original e reteste de F1 abaixo. |

O registro em `docs/qa/bugs/` tem cinco itens `verified` e um `fixed`. F1 está vinculado à reprodução abaixo.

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

## Boot da próxima fase

REVIEW começa pelo Check e pelos resultados da seção F1, pela tabela de `checkpoint.md` e pelo diff de `dd5c0593`.
Confira a precedência da missão exata, os controles com fetch recusado e o fechamento com a base ocupada em `tests/check-gates.sh`.
Confira também os controles negativos dos seis Checks planejados em `01-plano.md` e a correspondência literal dos 13 recibos na tabela de `20-handoff-exec.md`.

Em DOCS, leve `anatomy-proposal.md` para `45-docs.md` e registre as medições em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Zero decisões pendentes.

## Riscos e não-feitos

- A prova de loopback usa o adaptador simulado para conferir o perfil escolhido. Com `CODEX_TEST_LOOPBACK=on`, uma regressão de socket local pode aparecer só no gate do último incremento.
- O fechamento foi exercitado com remotos Git descartáveis e um stub de `gh`. A integração e a limpeza do TODO seguem a prova pós-merge da ADR 0025.

## Achados fora de escopo

Zero achados fora de escopo.
