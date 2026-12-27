---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: QA
status: done
sessao: 01a2b6a2-5f8c-7e02-b071-f0c7c96c7571
data: 2026-12-27 05:38
gate: Em b5d59bc39407819cb544103b175d49c41a310973 com árvore limpa, `tests/run-all.sh` devolveu rc 0, `suite green` e 1.080 âncoras válidas em `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-052551-Fke1Vx.log`. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` devolveu rc 0, com I1 e I2 em `0 1` e F1, R1 e R2 em `0 1 1`. O bloco de reteste focal abaixo devolveu rc 0 em 52 s. `sdd run 20260101-fixture --max-phases 3` fez uma execução de gate e dois reúsos no kit, e três execuções em outro clone. `sdd run` e `sdd retry` compartilharam uma cópia íntegra e a disputa pelo mesmo checkout devolveu rc 75. A origem destacada editada abriu duas sessões com zero `KIT-TOUCHED`. O `sdd run` da cópia manual limpa abriu uma sessão e o da cópia suja devolveu rc 1 com zero sessões. `sdd-worker review-ci` executou uma vez no HEAD publicado da fixture e obteve `local/ci success`. A sonda de delegação confirmou teto de US$ 40 e posse do checkout na cópia gerenciada em `run` e `retry`.
qa_tested_head: b5d59bc39407819cb544103b175d49c41a310973
---

# Handoff — QA — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Cinco jornadas de terminal revalidadas no HEAD após R2.
O único achado de QA foi F1, já corrigido e retestado. O reúso, a publicação simulada e a autorização delegada passaram.
Zero achados novos, zero specs de navegador, zero novos incrementos e zero decisões de QA para o humano.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`, sem upstream configurado.
- **Último commit avaliado** `b5d59bc39407819cb544103b175d49c41a310973`, com árvore e índice limpos. Inclui R2 em `28fce735`.
- **Suíte** `tests/run-all.sh` pelo gate de EXEC, rc 0, `suite green` e 1.080 âncoras de mutação válidas. [Log da suíte](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-052551-Fke1Vx.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. As jornadas do kit passam pelo terminal.

## O que foi feito

Em `b5d59bc39407819cb544103b175d49c41a310973`, `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` devolveu rc 0. O leitor usou a saída de `bash tests/check-autonomy.sh` da suíte verde desse SHA para conferir os cinco Checks. O reteste focal abaixo reexecutou as sondas com o runner desse mesmo HEAD em repositórios descartáveis.

- **I1** · `cab0ca90`. Em 2 s, `sdd run 20260101-fixture --max-phases 3` devolveu rc 0 e fechou EXEC, QA e REVIEW. QA e REVIEW reutilizaram a única execução do gate, medida em `29bdf2a0339845963ed6401abaf9d6dee36ea9c5`. Outro clone executou três vezes, sem reúso. O controle com alteração fora da missão fez duas medições. A sequência verde → vermelho → commit documental fez três. O E2E simulado com o mesmo comando fez a chamada própria e acionou `app-down`, rc 3.
- **I2 e R1** · `66d9ef91` e `05a8119d`. Editar a origem, em branch ou destacada, abriu duas sessões e produziu zero `KIT-TOUCHED`. O rc 3 veio da parada esperada da fixture por falta de progresso. `run` e `retry` concorrentes usaram uma cópia limpa em `64630dd39738d91bd8e0a9f9a14c5dca62e928a8`. Outro comando no mesmo checkout devolveu `CHECKOUT-BUSY` e rc 75. Agente ligado divergente, link quebrado e cópia gerenciada suja ou redirecionada não admitiram sessão. A alteração da cópia em uso acionou `KIT-TOUCHED`. O `close` devolveu rc 0, com zero sessões sem Jira e uma com Jira simulado.
- **F1** · `61538a05`. A cópia manual limpa abriu EXEC. A suja foi recusada antes da sessão. F1 e R1 corrigem a distinção entre uma origem editável e uma cópia destacada já selecionada. O reteste confirmou os dois estados e a guarda da cópia gerenciada em uso. Reprodução e resultados na entrada F1.
- **Publicação** · `28fce735` (R2). A sessão REVIEW executou sua própria suíte em `f5dde09ac9fdc689f9e3ff5ded5df673c591e16e`. O `sdd-worker review-ci` simulado fez uma nova execução no HEAD publicado da fixture, `00f3faf4717b6ba3fb4eb41eac2abfdb08f7c785`, entre `local/ci pending` e `local/ci success`, com rc 0. O controle de publisher aceitou a diferença documental e recusou o commit com alteração externa.
- **Delegação** · `28fce735` (R2). `python3 -B tests/check-worker-admission.py "$PWD" grant` devolveu rc 0. O stub confirmou uma sessão por comando na cópia gerenciada, com a regra de leitura dos templates e a posse do checkout. O teto reduzido de US$ 60 para US$ 40 foi aplicado em `run` e `retry`. Autorização renovada durante o gate e teto ausente ou divergente foram recusados, com zero sessões.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1, I2, F1, R1 e R2 em `done`, todos com Check verde. |
| [Log do gate de EXEC](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-052551-Fke1Vx.log) | Suíte verde no HEAD avaliado e saída dos sensores. |
| [check-autonomy.sh](../../../tests/check-autonomy.sh) e [check-worker-admission.py](../../../tests/check-worker-admission.py) | Sondas das jornadas e da autorização delegada. |
| Entrada F1 abaixo | Reprodução original e retestes. O F1 do checkpoint aponta para esta entrada. |

### F1 — Cópia manual suja admite sessão de projeto

O caso usa um worktree vinculado e destacado criado manualmente, uma forma de instalação já usada pela campanha e prevista no passo 3 de I2. Antes da correção, o ramo de `kit_pin_project` que selecionava a cópia manual retornava antes de conferir a árvore. A edição local de `TODO.md` chegava à sessão EXEC. O commit `61538a05` passou a verificar essa árvore antes de admitir a corrida.

Rode o bloco em Bash a partir da raiz da branch. A fixture usa o runner do HEAD, dois projetos descartáveis, um ledger privado e Claude simulado. Todos os arquivos de teste ficam no diretório temporário impresso.

```bash
set -euo pipefail
lab="$(mktemp -d /tmp/sdd-qa-l9b-XXXXXX)"
printf 'Laboratório: %s\n' "$lab"
runner_head="$(git rev-parse HEAD)"
mkdir -p "$lab"/{kit,home,stub,state,skills}
git archive HEAD bin agents commands config templates .gitignore TODO.md | tar -x -C "$lab/kit"
source tests/isolate-git.sh
source <(sed -n '/^kitguard_world() {/,/^}/p' tests/check-autonomy.sh)
export HOME="$lab/home" SDD_STATE_DIR="$lab/state" SDD_SKILLS_ROOT="$lab/skills" PATH="$lab/stub:$PATH"
export MISSION=20260101-fixture QA_CALLS="$lab/calls"
git -C "$lab/kit" init -q -b main
git -C "$lab/kit" add -A
git -C "$lab/kit" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm 'Prepara o kit da reprodução'
git -C "$lab/kit" worktree add -qd "$lab/manual" HEAD
sed -n '/^STREAM_SAMPLE=/,/^EOF$/p' tests/check-autonomy.sh | sed 's/\$OUTSIDE/\$lab/' > "$lab/sample.sh"
source "$lab/sample.sh"
export STREAM_SAMPLE
cat > "$lab/stub/claude" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$PWD" >> "$QA_CALLS"
cat "$STREAM_SAMPLE"
STUB
chmod +x "$lab/stub/claude"
printf 'runner=%s\n' "$runner_head"
for sample in clean dirty; do
  kitguard_world "$lab/$sample" "$lab/kit"
  : > "$QA_CALLS"
  if [ "$sample" = dirty ]; then
    printf '\nRegistro local em edição.\n' >> "$lab/manual/TODO.md"
  fi
  printf '%s status=[%s] sha=%s\n' "$sample" "$(git -C "$lab/manual" status --porcelain)" "$(git -C "$lab/manual" rev-parse HEAD)"
  rc=0
  (cd "$lab/$sample" && timeout -k 5 30 "$lab/manual/bin/sdd" run "$MISSION" --max-phases 1) > "$lab/$sample.log" 2>&1 || rc=$?
  printf '%s rc=%s sessoes=%s\n' "$sample" "$rc" "$(wc -l < "$QA_CALLS")"
  grep -E 'session:|EXEC|error:' "$lab/$sample.log" | tail -6
done
jq -c 'select(.event == "session") | {kit_sha, runner_sha, kit_dirty, repo}' "$SDD_STATE_DIR/autonomy-log.jsonl"
```

- **Observado antes da correção.** Com o runner em `71fa3f8c30136a02c0698bd242c246066cf7c96a`, a cópia manual manteve o SHA `e9a798f90586eea0efe1f079985030f6bce65aa3`. A versão limpa devolveu rc 0, uma sessão e `kit_dirty=false`. Após a edição local de `TODO.md`, o Git mostrou ` M TODO.md` e o mesmo comando devolveu rc 0, abriu EXEC e registrou `kit_dirty=true`.
- **Esperado.** A cópia limpa abre uma sessão pela instalação escolhida, sem cópia adicional. A cópia suja devolve rc 1 e diagnóstico com o caminho e o motivo, com zero chamadas ao provedor e zero sessões no ledger. A edição local é preservada.
- **Reteste da QA.** O bloco acima rodou em 1 s no HEAD limpo `ed09c43bd14d99cb934faa06d198e42b9bf9bc58`. Com a cópia manual limpa no SHA `6f13810d495b1fe17b84a768ad66c378a8348f03`, `timeout -k 5 30 "$lab/manual/bin/sdd" run "$MISSION" --max-phases 1` devolveu rc 0, uma chamada ao provedor simulado e uma sessão EXEC no ledger, com `kit_sha=6f13810`, `runner_sha=6f13810` e `kit_dirty=false`. Após editar `TODO.md`, a mesma cópia devolveu rc 1, apontou o caminho em `manual kit worktree at … has uncommitted changes` e produziu zero chamadas e zero sessões do segundo projeto. A edição local permaneceu e a lista do kit conteve apenas o checkout de origem e o worktree manual.
- **Sensor.** `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` respondeu rc 0 e `0 1 1` para F1. O achado foi registrado nesta entrada, conforme a referência do checkpoint.
- **Reteste após R2.** No HEAD limpo deste handoff, a sonda `kit_pin_probe branch` repetiu `sdd run` com `--max-phases 1` pela cópia manual. A cópia limpa em `cfe984a3beb0f59a90af6424b9aa9bcbd62fd161` abriu uma sessão em 1 s, com rc 0 e a lista de worktrees preservada. Com a edição local, a mesma cópia devolveu rc 1 em menos de 1 s, apontou o caminho no diagnóstico e produziu zero chamadas e zero sessões no segundo projeto. O sensor conferiu que a edição local permaneceu. O Check de F1 obteve `0 1 1`.

### Reteste focal após R2

Rode o bloco em Bash a partir da raiz do repositório no SHA avaliado. Ele prepara os stubs em um diretório descartável e usa as funções das sondas que já integram a suíte. Resultado da QA em `b5d59bc39407819cb544103b175d49c41a310973` com árvore limpa: rc 0 em 52 s.

```bash
lab="$(mktemp -d /tmp/sdd-l9b-qa-close-XXXXXX)"
printf 'Laboratório: %s\n' "$lab"
timeout -k 10 150 nice -n 10 bash -s -- "$lab" <<'RETESTE'
set -euo pipefail
ROOT="$PWD"
printf 'HEAD avaliado: %s\n' "$(git rev-parse HEAD)"
OUTSIDE="$1"
export HOME="$OUTSIDE/home" TMPDIR="$OUTSIDE/tmp" SDD_STATE_DIR="$OUTSIDE/state"
export PATH="$OUTSIDE/stub:$PATH"
mkdir -p "$HOME" "$TMPDIR" "$SDD_STATE_DIR" "$OUTSIDE/stub"
unset TEMP TMP
source "$ROOT/tests/isolate-git.sh"
MISSION=20260101-fixture
LEDGER="$SDD_STATE_DIR/autonomy-log.jsonl"
sensor="$ROOT/tests/check-autonomy.sh"
rows() { jq -cr "$1" "$LEDGER"; }
pass() { printf '  ok    %s\n' "$1"; }
for utility in claude codex gh acli; do
  printf '#!/usr/bin/env bash\nexit 97\n' > "$OUTSIDE/stub/$utility"
  chmod +x "$OUTSIDE/stub/$utility"
done
source <(sed -n '/^STREAM_SAMPLE=/,/^EOF$/p' "$sensor")
source <(sed -n '/^kitguard_world() {/,/^}/p; /^suite_reuse_world() {/,/^}/p; /^suite_reuse_stub() {/,/^}/p; /^suite_reuse_review_ci() (/,/^)/p; /^suite_reuse_journey() {/,/^}/p; /^kit_pin_probe() (/,/^)/p' "$sensor")
source <(sed -n '/^suite_reuse_controls() {/,/^echo "== kit gates reuse/{ /^echo "== kit gates reuse/!p; }' "$sensor")
FAKEKIT="$OUTSIDE/seed"
mkdir -p "$FAKEKIT"
cp -R "$ROOT"/{agents,bin,commands,config,templates,.gitignore} "$FAKEKIT/"
git -C "$FAKEKIT" init -q -b main
git -C "$FAKEKIT" add -A
git -C "$FAKEKIT" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm 'Prepara a origem do kit'
suite_reuse_journey eligible 1 2 0 'EXEC=pass QA=pass REVIEW=pass' || exit 1
suite_reuse_journey project 3 0 0 'EXEC=pass QA=pass REVIEW=pass' || exit 1
suite_reuse_journey e2e 2 1 3 'EXEC=pass QA=fail' || exit 1
suite_reuse_controls
kit_pin_probe branch
kit_pin_probe detached
python3 -B "$ROOT/tests/check-worker-admission.py" "$ROOT" grant
printf 'Reteste focal concluído em %s s\n' "$SECONDS"
RETESTE
```

## Boot da próxima fase

REVIEW começa pelo [checkpoint](checkpoint.md), pela entrada F1 deste handoff e pelos resultados de R1 e R2 em [20-handoff-exec.md](20-handoff-exec.md). Confira a origem comum dos dois reúsos, a execução independente de `review-ci` e o teto delegado recebido na cópia gerenciada. Para reexecutar as cinco linhas, use o comando `--green` registrado no gate. A evidência desta QA corresponde ao `qa_tested_head`. O `review-ci` real mede o HEAD publicado do PR.

## Pendências / Decisions for a Human

Nenhuma decisão nova de QA.

## Riscos e não-feitos

- GitHub, Jira, o provedor e o app dos controles foram simulados. A publicação real e sua suíte no HEAD do PR pertencem à etapa de publicação.
- O reúso pode adiar a checagem de forma do checkpoint até a próxima suíte integral, conforme o risco aceito no plano.

## Achados fora de escopo

Nenhum achado adicional admitido.
