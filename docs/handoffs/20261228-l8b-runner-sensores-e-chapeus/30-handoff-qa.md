---
missao: 20261228-l8b-runner-sensores-e-chapeus
fase: QA
status: done
sessao: 01a2bee2-7937-71c1-b092-8c682caf610d
data: 2026-12-28 20:09
gate: 'Em 35156121c6011a1d7d646de3bc98adac6f2147ec, a execução de `tests/run-all.sh` pelo runner retornou rc 0 e `suite green` em 23 etapas. Saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-195240-rzceId.log`. `nice -n 10 bash /tmp/sdd-l8b-qa-close.8imxq9/close-review.sh` retornou rc 0 nos 17 controles de fechamento, incluindo recusa de fetch inconclusivo, base ocupada e fetch concorrente. A reprodução de F1 consultou apenas o PR 8 e avançou os dois checkouts da fixture até o commit remoto. `nice -n 10 bash /tmp/sdd-l8b-qa-close.8imxq9/approve-handoff-path.sh` aceitou os dois ADRs em um commit para cada grafia testada, incluindo `/20261228-approve-path/` com `HANDOFF_DIR=docs/handoffs/`. `nice -n 10 bash tests/check-todo.sh` retornou rc 0 com 300 probes. Na fixture, `bash tests/check-todo.sh --check TODO.md --baseline HEAD`, invocado com o caminho absoluto do sensor, mediu zero violações antes da remoção do link e uma nova depois. Saídas em `/tmp/sdd-l8b-qa-close.8imxq9`.'
qa_tested_head: 35156121c6011a1d7d646de3bc98adac6f2147ec
---

# Handoff — QA — Runner, sensores e chapéus

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal revalidadas e quatro achados da REVIEW retestados com êxito.
F1 permaneceu verde. Zero novos achados, specs de navegador, fixes ou decisões para o humano.

## Estado do repo

- **Branch** `feat/20261228-l8b-runner-sensores-e-chapeus`, sem upstream configurado. Base da missão `main`.
- **Commit avaliado** `35156121c6011a1d7d646de3bc98adac6f2147ec` · `docs(exec): fechar R3 e registrar as provas da rodada`.
- **Working tree** limpo durante as medições.
- **Suíte** `tests/run-all.sh` → rc 0, `suite green`, 23 etapas no gate de EXEC. Saída em `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-195240-rzceId.log`.
- **E2E** Jornada de terminal, com `E2E_CMD` vazio e `APP_URL` ausente.

## O que foi feito

- `dd5c0593` · F1 corrigiu a precedência da missão exata. A reprodução original foi repetida na árvore revisada.
- `6efc78ae` · R1 recusou o fechamento quando a busca exata ficou inconclusiva. A fixture confirmou zero consultas a PR ou Jira nessa condição e preservou o HEAD.
- `438d8adc` · R2 manteve o avanço da base no OID do próprio fetch, mesmo depois de um segundo fetch trocar `FETCH_HEAD` e a ref de acompanhamento.
- `4a00847a` · R3 detectou a perda de um link interno e aceitou os dois ADRs quando a missão foi informada com barra.

### Retestes no SHA `35156121c6011a1d7d646de3bc98adac6f2147ec`

| Jornada | Comando | Resultado |
|---|---|---|
| Fechar a missão após integração | `nice -n 10 bash /tmp/sdd-l8b-qa-close.8imxq9/close-review.sh` | rc 0 em 17 controles do bloco de fechamento de `tests/check-gates.sh`. A base ocupada produziu as duas provas de resolução e preservou os dois checkouts. O fetch recusado omitiu a lista e a busca inconclusiva recusou a missão vizinha. Com fetch concorrente, `sdd close` consultou o PR 8 e avançou ao OID do próprio fetch. |
| Aceitar a missão com dois ADRs | `nice -n 10 bash /tmp/sdd-l8b-qa-close.8imxq9/approve-handoff-path.sh` | O `adr check` e o `approve` retornaram rc 0 nas três fixtures. Cada aceite incluiu os dois ADRs, a aprovação da missão e o registro de âncoras em um só commit. Passaram o nome canônico, a barra no fim de `HANDOFF_DIR` e a combinação dela com barras no nome da missão. |
| Medir a perda de uma âncora no baseline | `nice -n 10 bash tests/check-todo.sh` e `bash tests/check-todo.sh --check TODO.md --baseline HEAD` com o sensor invocado por caminho absoluto na fixture | O sensor retornou rc 0 em 300 probes. Com a cadeia de links intacta, o Check direto retornou rc 0 e zero violações. Remover `src/entry.sh` manteve o TODO e o destino intactos e produziu rc 1, uma violação nova e zero herdadas. |

A execução local de `nice -n 10 timeout 300 bash tests/check-gates.sh` retornou rc 124 depois de aprovar os dois grupos de aceite e antes de concluir o fechamento. O reteste isolado acima executou o bloco de fechamento do sensor. O log da suíte do runner no mesmo SHA tem as marcas esperadas em todos os Checks de F1 (`0 1 1`), R1 (`0 1 1 1`), R2 (`0 1 1 1`) e R3 (`0 1 0 1`).

`nice -n 10 bash tests/check-todo.sh --anchors TODO.md` confirmou 36 âncoras no alvo. `nice -n 10 bash tests/check-todo.sh --check TODO.md --baseline main` retornou zero violações novas e zero herdadas. A saída de `nice -n 10 bash tests/check-todo.sh --resolved TODO.md` coincidiu com os 13 títulos e consertos de `20-handoff-exec.md`. Cada marcador também apareceu no respectivo `git show <recibo>:TODO.md`, com ancestralidade confirmada do conserto ao recibo e do recibo ao HEAD. O leitor aceitou as 10 linhas de `checkpoint.md` com `--check` e os vínculos com `--risks`.

### QA inicial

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

## Artefatos

| Arquivo | O que contém |
|---|---|
| `checkpoint.md` | F1 e R1–R3 em `done`, com os SHAs e Checks de regressão. |
| `checkpoint-notas.md` | Registro desta revalidação e da execução isolada do fechamento. |
| `30-handoff-qa.md` | Reprodução de F1 e resultados dos retestes. |
| `.sdd/logs/20261228-l8b-runner-sensores-e-chapeus/gate-exec-test-20261228-195240-rzceId.log` | Suíte verde no SHA avaliado. |
| `/tmp/sdd-l8b-qa-close.8imxq9/` | Scripts e saídas das fixtures, além dos logs dos sensores locais. |

O registro `docs/qa/bugs/` contém cinco bugs `verified` e um `fixed`. F1 está vinculado à reprodução abaixo.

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

## Boot da próxima fase

REVIEW parte da tabela de retestes deste handoff e das linhas F1 e R1–R3 do `checkpoint.md`. Confira o vínculo entre cada condição do fechamento, o PR consultado e o OID usado, e compare a prova da âncora perdida com o aceite de dois ADRs. Os arquivos `tests/check-gates.sh` e `tests/check-todo.sh` têm os controles permanentes exercitados aqui.

Em DOCS, leve `anatomy-proposal.md` para `45-docs.md` e use os 13 recibos verificados e as medições do lote em `KAIZEN_LOG.md`.

## Pendências / Decisions for a Human

Zero decisões pendentes.

## Riscos e não-feitos

- O fechamento foi exercitado com remotos descartáveis e stubs de `gh` e Jira. A integração real e a limpeza do TODO seguem a prova pós-merge da ADR 0025.
- A prova de loopback usa o adaptador simulado. Com `CODEX_TEST_LOOPBACK=on`, uma regressão de socket local pode aparecer só no gate do último incremento.
- A rodada integral de mutação está reservada ao fim da campanha. A suíte do runner validou 1.080 âncoras de mutação.

## Achados fora de escopo

A divergência entre o quadro PLAN-AUTO e o extrato de aceite continua no item **O aceite deixa as medições do PLAN-AUTO com status de rascunho** em `TODO.md`, registrado pela REVIEW r1.
