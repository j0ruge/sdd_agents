---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: QA
status: done
sessao: 01a2b6c7-6af2-7d11-867d-ef3205f7c8bb
data: 2026-12-27 06:19
gate: `tests/run-all.sh` rc 0 no HEAD limpo f97cccaf970350ebd1e4af9661edb3b4727001f0, com `suite green` no log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-060611-QhFmif.log`. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` rc 0, cinco Checks verdes. O reteste focal abaixo devolveu rc 0 em 51 s. `sdd run 20260101-fixture --max-phases 3` fez uma execução e dois reúsos no kit e três execuções em outro clone. `sdd run` e `sdd retry` compartilharam uma cópia limpa, com rc 75 no checkout ocupado. `sdd run` pela cópia manual limpa abriu uma sessão e pela suja devolveu rc 1 com zero sessões. `sdd close` devolveu rc 0 nos dois ramos de Jira. `sdd-worker review-ci` mediu o HEAD publicado da fixture e obteve `local/ci success`. A sonda de delegação confirmou o teto de US$ 40 na cópia gerenciada. Em F2, o mesmo `sdd run` reutilizou duas vezes a suíte no projeto com instalação local sem Git, e a reprodução devolveu rc 1.
qa_tested_head: f97cccaf970350ebd1e4af9661edb3b4727001f0
---

# Handoff — QA — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Seis jornadas de terminal percorridas. As cinco jornadas de reteste e os cinco Checks concluídos passaram.
F1 continua verificado. A instalação local sem Git reproduziu um achado novo, encaminhado ao executor como F2.
Zero specs de navegador e zero decisões novas para o humano.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`, sem upstream configurado.
- **Commit avaliado** `f97cccaf970350ebd1e4af9661edb3b4727001f0`, com árvore e índice limpos. Inclui R2 em `28fce735` e a entrega de DOCS.
- **Suíte** `tests/run-all.sh` pelo gate de EXEC, rc 0, `suite green` e 1.080 âncoras de mutação válidas. [Log da suíte](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-060611-QhFmif.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente. A interface do kit nesta missão é o terminal.

## O que foi feito

No HEAD avaliado, `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md`
usou a saída de `check-autonomy.sh` da suíte de abertura. I1 e I2 devolveram `0 1` e F1, R1 e R2, `0 1 1`. O leitor devolveu rc 0.

- **I1** · `cab0ca90`. A corrida do kit devolveu rc 0 em 3 s, com uma execução de gate em `a87936e2968db91ae165b2def484fb403c4c0cd5` e dois reúsos que citaram esse SHA. Outro clone fez três execuções. Alteração fora da missão fez duas e a sequência verde, vermelho e commit documental fez três. O E2E simulado com comando idêntico teve chamada própria e acionou `app-down`, rc 3. F2 cobre a instalação sem Git dentro de um projeto.
- **I2 e R1** · `66d9ef91`, `05a8119d`. A edição da origem em branch e destacada permitiu duas sessões e zero `KIT-TOUCHED`. `run` e `retry` concorrentes compartilharam a cópia limpa em `e7e6616379ff9c67ad78d292d501994b710a94cc`. A disputa pelo mesmo checkout devolveu rc 75. Agente ligado divergente, link quebrado e cópia gerenciada suja ou redirecionada impediram a próxima sessão. A edição da cópia em uso acionou `KIT-TOUCHED`. `close` devolveu rc 0, com zero sessões sem Jira e uma com Jira simulado.
- **F1** · `61538a05`. O reteste no SHA avaliado abriu EXEC com a cópia manual limpa e recusou a mesma cópia após editar `TODO.md`. F1 e R1 corrigiram a classificação antes da admissão de corridas de projeto. F1 cobre o worktree manual vinculado e R1, a origem principal destacada. O estado ausente observado em F2 é a instalação simples sem Git em diretório de um projeto Git, na identificação do reúso em `run_check_cmd`.
- **Publicação** · `28fce735`. A sessão REVIEW mediu `2221d4fba2f477504c646ff502026b8d81e95b5e`. O `sdd-worker review-ci` simulado fez uma execução no HEAD publicado `dcaceb8b682201d446b7f9c4b92a5b0631690b8a`, entre `local/ci pending` e `local/ci success`, com rc 0. A prova do publisher aceitou o delta documental e recusou a alteração externa.
- **Delegação** · `28fce735`. `python3 -B tests/check-worker-admission.py "$PWD" grant </dev/null` devolveu rc 0 no reteste focal. O stub verificou a posse do checkout e a regra de leitura de templates na cópia gerenciada. `run` e `retry` abriram uma sessão cada com o teto reduzido de US$ 60 para US$ 40. Renovação durante o gate e teto ausente ou divergente produziram rc 1 e zero sessões.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | Cinco Checks em `done` e F2 em `pending`. |
| [Log do gate de EXEC](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-060611-QhFmif.log) | Suíte verde no commit avaliado, com a saída dos sensores. |
| [check-autonomy.sh](../../../tests/check-autonomy.sh) e [check-worker-admission.py](../../../tests/check-worker-admission.py) | Sondas das jornadas e da autorização delegada. |
| Entradas F1 e F2 abaixo | Reprodução, retestes de F1 e controle vermelho de F2. |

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

- **Reteste em `f97cccaf970350ebd1e4af9661edb3b4727001f0`.** O Check devolveu `0 1 1`. No bloco focal, `kit_pin_probe branch` repetiu `sdd run` pela cópia manual. Em `a14c0f8fa52a79bf99743feabae27c99d5fe5fbf`, a cópia limpa devolveu rc 0 com uma sessão e sem cópia adicional. Com `TODO.md` editado, a cópia devolveu rc 1, com zero chamadas, zero sessões no ledger e a edição preservada. F1 está registrado nesta entrada do handoff.

### Reteste focal após R2

Rode o bloco em Bash a partir da raiz do repositório no SHA avaliado. Ele prepara os stubs em um diretório descartável e usa as funções das sondas que já integram a suíte. Resultado da QA em `f97cccaf970350ebd1e4af9661edb3b4727001f0` com árvore limpa: rc 0 em 51 s.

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
python3 -B "$ROOT/tests/check-worker-admission.py" "$ROOT" grant </dev/null
printf 'Reteste focal concluído em %s s\n' "$SECONDS"
RETESTE
```

### F2 — Instalação sem Git dentro do projeto reutiliza a suíte dos gates

**Causa.** Em `bin/sdd:1063`, `run_check_cmd` compara o diretório Git comum do projeto com
o de `SDD_HOME`. Ao executar `git -C "$SDD_HOME" rev-parse --git-common-dir` em uma cópia
simples dentro do projeto, o Git sobe até a raiz do projeto. A igualdade resultante habilita o
reúso de I1. O ledger reconhece a ausência de Git na instalação e registra `kit_sha=null` e
`runner_sha=null` nas três sessões. O registro de SHA usa a validação em `kit_head_short`, em
`bin/sdd:4599`.

**Entrada.** Em Bash, na raiz do checkout, rode o bloco com os sensores da branch. A mesma
jornada usa duas instalações sem `.git`, uma fora do projeto e outra em `.sdd/local-kit`.
O provedor é simulado. O contador grava cada execução de gate e seu SHA fora da árvore.

```bash
set -euo pipefail
ROOT="$PWD"
OUTSIDE="$(mktemp -d /tmp/sdd-l9b-qa-plain-XXXXXX)"
printf 'Laboratório: %s\n' "$OUTSIDE"
printf 'HEAD avaliado: %s\n' "$(git rev-parse HEAD)"
export TMPDIR="$OUTSIDE/tmp" SDD_STATE_DIR="$OUTSIDE/state"
unset TEMP TMP
mkdir -p "$TMPDIR" "$SDD_STATE_DIR" "$OUTSIDE/stub"
source tests/isolate-git.sh
export PATH="$OUTSIDE/stub:$PATH"
MISSION=20260101-fixture
LEDGER="$SDD_STATE_DIR/autonomy-log.jsonl"
sensor=tests/check-autonomy.sh
source <(sed -n '/^STREAM_SAMPLE=/,/^EOF$/p; /^suite_reuse_world() {/,/^}/p; /^suite_reuse_stub() {/,/^}/p' "$sensor")
for layout in external nested; do
  kit="$OUTSIDE/$layout-kit"
  target="$OUTSIDE/$layout-project"
  suite_reuse_world "$kit" "$target" project
  suite_reuse_stub "$target"
  install="$OUTSIDE/external-copy"
  if [ "$layout" = nested ]; then
    install="$target/.sdd/local-kit"
    printf '%s\n' '/.sdd/local-kit/' >> "$target/.git/info/exclude"
  fi
  mkdir -p "$install"
  cp -R "$kit"/{bin,agents,commands,config,templates} "$install/"
  test ! -e "$install/.git"
  test -z "$(git -C "$target" status --porcelain --untracked-files=all --ignore-submodules=none)"
  printf 'layout=%s project_common=%s install_common=%s\n' "$layout" \
    "$(git -C "$target" rev-parse --path-format=absolute --git-common-dir)" \
    "$(git -C "$install" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || printf ausente)"
  : > "$LEDGER"
  rc=0
  (cd "$target" && HOME="$target.home" timeout -k 5 30 "$install/bin/sdd" run "$MISSION" --max-phases 3) \
    > "$target.output" 2>&1 || rc=$?
  calls="$(wc -l < "$target.calls")"
  reuse="$(grep -cF 'reusing TEST_CMD from ' "$target.output" || true)"
  gates="$(jq -r 'select(.event == "session") | "\(.phase)=\(.gate)"' "$LEDGER" | paste -sd ' ')"
  printf 'layout=%s rc=%s calls=%s reuse=%s gates=%s\n' "$layout" "$rc" "$calls" "$reuse" "$gates"
  cat "$target.calls"
  grep -F 'reusing TEST_CMD from ' "$target.output" || true
  jq -c 'select(.event == "session") | {phase, kit_sha, runner_sha}' "$LEDGER"
  test "$rc:$gates" = '0:EXEC=pass QA=pass REVIEW=pass'
  if [ "$layout" = external ]; then test "$calls:$reuse" = '3:0'; else test "$calls:$reuse" = '3:0' || exit 1; fi
done
```

**Observado em `f97cccaf970350ebd1e4af9661edb3b4727001f0`.** Os dois `sdd run` devolveram rc 0, com
`EXEC=pass QA=pass REVIEW=pass`. A instalação externa executou os três gates, sem reúso. A
instalação interna executou o comando de gate uma vez, em `3456a511ad2d7a67db3cf66a12eb701b525869d2`,
e reutilizou esse resultado para dois SHAs posteriores de QA e REVIEW. Nos dois casos o ledger
registrou os SHAs de kit e runner nulos. O bloco devolveu rc 1 na comparação final `1:2` com `3:0`.

**Esperado e direção para EXEC.** Exigir identidade Git própria do kit antes de habilitar o
reúso. Limitar o conserto à identificação de elegibilidade em `run_check_cmd`. Use
`suite_reuse_world` e `suite_reuse_stub` em `tests/check-autonomy.sh` para criar o teste de regressão
e medir o vermelho antes do conserto. Repita as duas jornadas de terminal com três execuções
reais e zero reúsos em cada, mantendo os três gates verdes, e a jornada do kit com uma execução
e dois reúsos. As marcas do Check só saem se seus respectivos percursos passarem.

## Boot da próxima fase

EXEC começa pela entrada F2 e pelo [checkpoint](checkpoint.md). Registre o vermelho e o verde da
sonda dos dois projetos antes de devolver o incremento para QA. Depois, REVIEW pode conferir
os dois reúsos de I1, a execução independente do `review-ci` e o teto delegado na cópia gerenciada.
A proposta da regra protegida e a exceção dos agentes Claude ligados seguem para o PR.
O publisher precisa registrar o SHA que mediu e `sdd-worker review-ci <pasta-da-missão> <pr>` precisa
medir o próprio HEAD publicado. A trilha L8b deve reconhecer o conserto do journal em `66d9ef91`.

## Pendências / Decisions for a Human

Nenhuma decisão nova de QA.

## Riscos e não-feitos

- GitHub, Jira, provedor e app dos controles foram simulados. A publicação real e a medição no HEAD do PR pertencem à etapa de publicação.
- O reúso pode adiar a checagem de forma do checkpoint até a próxima suíte integral, conforme o risco aceito no plano.
- A evidência da suíte corresponde à árvore limpa anterior a este registro. F2 permanece pendente.

## Achados fora de escopo

A execução literal da receita anterior reproduziu o item **O reteste focal de QA perde a duração
impressa**. O rc foi 0 e faltou o rodapé. A receita deste handoff isola o stdin da sonda de
delegação e verifica o rodapé. O registro original é da mesma missão. [TODO.md](../../../TODO.md)
