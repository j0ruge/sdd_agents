---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: QA
status: done
sessao: 01a2be3f-eff0-7f41-acf6-5c3c9ab2e807
data: 2026-12-28 17:30
gate: No commit ad6c58377d8355752cc18568eb17490bffea37bc, `tests/run-all.sh` → rc 0, `suite green`, saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-165401-NGjFc2.log`. `nice -n 10 bash tests/check-preflight.sh` → rc 0, retomada por F/R, 36 caminhos preservados e segunda falha recusada. `nice -n 10 bash tests/check-worker.sh` → rc 0, lançamento seletivo por evidência da missão. `nice -n 10 bash tests/check-gates.sh` → rc 0, dois ADRs num commit e duas provas listadas com a base em outro worktree. `nice -n 10 bash tests/check-autonomy.sh` → rc 0, reincidência nos três boots e zero chamadas de TEST_CMD com incremento aberto. `nice -n 10 bash tests/check-health.sh` → rc 0, o aviso aparece a partir de 30 dias e preserva o resultado. `nice -n 10 bash tests/check-codex-runner.sh` → rc 0, perfis offline e 127.0.0.1 confirmados no adaptador simulado. `nice -n 10 bash /tmp/sdd-l8b-qa.AFrhiG/close-exact.sh` (bloco da seção F1) → a fixture com missão vizinha consultou o PR 7 e retornou rc 1, enquanto o controle consultou o PR 8 e retornou rc 0. Defeito encaminhado como F1.
qa_tested_head: ad6c58377d8355752cc18568eb17490bffea37bc
---

# Handoff — QA — Runner, sensores e chapéus

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Sete jornadas de terminal em seis sensores, todos com rc 0. A reprodução adicional de `sdd close` confirmou um defeito de seleção de missão.
Um achado virou `F1` para o EXEC. Foram produzidas zero specs de navegador e encaminhadas zero decisões ao humano.

## Estado do repo

- **Branch:** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream configurado. A base da missão é `main`.
- **Último commit avaliado:** `ad6c58377d8355752cc18568eb17490bffea37bc` (`ad6c5837`), `docs(checkpoint): registrar o conserto do teste de retomada`.
- **Working tree:** limpo durante as medições.
- **Suíte:** `tests/run-all.sh` → rc 0, `suite green`. Baseline do runner no SHA avaliado, registrada em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-165401-NGjFc2.log`.
- **E2E:** rota de terminal com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

`ad6c58377d8355752cc18568eb17490bffea37bc` foi a árvore das medições abaixo. As fixtures usaram diretórios temporários, repositórios locais e respostas simuladas para integrações externas.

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
| `checkpoint.md` | F1 em `pending`, com Check para a regressão e para a jornada entre worktrees. |
| `checkpoint-notas.md` | Uma entrada de QA que aponta para a reprodução de F1. |
| `30-handoff-qa.md` | Evidência das jornadas e reprodução autônoma de F1. |

O registro existente em `docs/qa/bugs/` tem cinco itens `verified` e um `fixed`. Nenhum F concluído apontava para um bug `open` a retestar.

### F1 — Priorizar a missão exata no fechamento

**Jornada.** No checkout atrasado, rodar `sdd close 20261228-close-exact` depois de integrar essa missão na base remota. Nesse checkout já existe `20261228-close-exact-neighbor`, cujo PR simulado está `OPEN`. O PR da missão exata está `MERGED`.

**Observado.** No SHA `ad6c58377d8355752cc18568eb17490bffea37bc`, a execução `stale` chamou `gh pr view` uma única vez para `pull/7`, emitiu `is 'OPEN', not MERGED` e retornou rc 1 com HEAD preservado. No controle, em que o checkout atrasado antecede a missão vizinha, o mesmo comando consultou apenas `pull/8`, retornou rc 0 e atualizou a base local por fast-forward.

**Esperado.** Com a missão exata disponível na base recém-obtida, a execução `stale` consulta somente `pull/8`, retorna rc 0 e atualiza a base local por fast-forward. Conservar a resolução de abreviações inequívocas, a recusa das ambíguas e os controles de fetch recusado.

**Localização.** Em `bin/sdd:397`, `resolve_mission` aplica a correspondência parcial local antes de chamar `close_find_fetched_mission`, reservada ao caso de zero correspondências. A correção pertence à resolução de `sdd close`. A ordem dos demais comandos que usam `resolve_mission` fica fora do incremento.

**Reprodução.** Da raiz do kit, salve o bloco como `/tmp/sdd-close-exact.sh` e rode `nice -n 10 bash /tmp/sdd-close-exact.sh`.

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

**Reteste pendente.** Usar a fixture de `tests/check-gates.sh` para escrever primeiro a regressão `close resolves the exact fetched mission before local abbreviations`. Medir a consulta ao PR correto e o rc do fechamento. Repetir a jornada `close reads the fetched base across worktrees`. Com a medição atual, a célula lê `0 0 1`. O resultado exigido após o conserto é `0 1 1`.

## Boot da próxima fase

EXEC começa pela seção F1 deste arquivo e pela fixture de fechamento de `tests/check-gates.sh`. Reproduza a escolha do PR vizinho, observe a regressão vermelha e faça o menor ajuste no lookup de `sdd close`. Rode o Check da linha F1 e repita o fechamento da missão exata no checkout atrasado. Ao receber F1 em `done`, QA deve repetir o sensor e a jornada, atualizar o resultado de F1 e registrar o novo `qa_tested_head`.

Em REVIEW, confira os controles negativos dos seis Checks planejados e a correspondência literal dos 13 recibos com os títulos. Em DOCS, a proposta de `anatomy-proposal.md` segue para `45-docs.md`, com as medições em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Zero decisões pendentes.

## Riscos e não-feitos

- A prova de loopback cobre o perfil escolhido pelo runner no adaptador simulado. A janela documentada permanece até a suíte final de EXEC com loopback efetivo.
- F1 segue aberto até a regressão e a repetição da jornada passarem no SHA do conserto.

## Achados fora de escopo

Zero achados fora de escopo.
