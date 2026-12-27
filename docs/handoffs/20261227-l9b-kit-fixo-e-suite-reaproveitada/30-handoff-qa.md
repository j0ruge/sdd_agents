---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: QA
status: done
sessao: 01a2b657-1048-7243-bdc6-4c4827d18512
data: 2026-12-27 04:14
gate: No HEAD limpo ed09c43bd14d99cb934faa06d198e42b9bf9bc58, o gate de EXEC executou `tests/run-all.sh` com rc 0, `suite green` e 1.080 âncoras de mutação válidas no log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-040332-nIhF6r.log`. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` devolveu rc 0 e confirmou I1 e I2 com `0 1` e F1 com `0 1 1` pela saída de `bash tests/check-autonomy.sh` da suíte. No reteste independente de F1, `timeout -k 5 30 "$lab/manual/bin/sdd" run "$MISSION" --max-phases 1` devolveu rc 0, uma chamada e uma sessão EXEC com a cópia limpa. Com a cópia suja, devolveu rc 1, nomeou a cópia no diagnóstico e registrou zero chamadas e zero sessões.
qa_tested_head: ed09c43bd14d99cb934faa06d198e42b9bf9bc58
---

# Handoff — QA — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal cobertas. Um achado de lógica virou F1 e passou no reteste independente.
A cópia manual limpa abriu EXEC. A suja foi recusada antes de chamar o provedor.
Zero specs de navegador, zero novos incrementos e zero decisões de QA para o humano.

## Estado do repo

- **Branch** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`, sem upstream configurado.
- **Último commit avaliado** `ed09c43bd14d99cb934faa06d198e42b9bf9bc58`, com árvore e índice limpos.
- **Suíte** `tests/run-all.sh` executada pelo gate de EXEC no SHA avaliado, rc 0, `suite green` e 1.080 âncoras de mutação válidas. [Log da suíte](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-040332-nIhF6r.log)
- **E2E** `E2E_CMD` vazio e `APP_URL` ausente na configuração. As jornadas do projeto passam pelo terminal.

## O que foi feito

- `ed09c43bd14d99cb934faa06d198e42b9bf9bc58` — `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` devolveu rc 0 com os três Checks verdes. O leitor confirmou I1 e I2 com `0 1` e F1 com `0 1 1` usando a saída de `bash tests/check-autonomy.sh` da suíte desse commit. A suíte integral rodou uma vez, no gate de EXEC.
- `cab0ca90` — I1 implementou o reúso. Na suíte do HEAD avaliado, a jornada EXEC → QA → REVIEW terminou em 1 s, rc 0, com os três gates verdes. Uma execução mediu `eff2863bfc480ce51a9d2e377757d3b92490396c`. Os dois reúsos citaram o SHA e o log de origem. A sessão REVIEW fez uma chamada própria. Outro clone fez três execuções e zero reúsos. O controle verde → vermelho → commit documental fez três medições. O E2E simulado com o mesmo comando fez a chamada própria, falhou e acionou `app-down`, rc 3.
- `66d9ef91` — I2 fixou a versão do kit. Na suíte do HEAD avaliado, a jornada de projeto com alteração na origem abriu duas sessões em `e71f78baa9c26e5e0c0c8c87560452c7fa20946c`, sem parada pela alteração da origem. O rc 3 veio da parada esperada da fixture. `run` e `retry` concorrentes usaram uma só cópia limpa no SHA `6ba89e40d9e5cbad7a3235285ccfd48a81d409d8`. A disputa pelo mesmo checkout devolveu rc 75. Cópia gerenciada suja ou redirecionada e agente ligado divergente admitiram zero sessões. Editar a cópia ativa acionou `KIT-TOUCHED`. O `close` devolveu rc 0 com zero sessões sem Jira e uma sessão com o Jira simulado.
- `61538a05` — F1 passou a conferir a árvore do worktree vinculado e destacado antes da admissão. A QA repetiu o caminho manual com dois projetos descartáveis e o runner de `ed09c43bd14d99cb934faa06d198e42b9bf9bc58`. Resultado e reprodução na entrada F1.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | I1, I2 e F1 em `done`. O Check de F1 exige as duas asserções do sensor. |
| [checkpoint-notas.md](checkpoint-notas.md) | Registro acrescentado com o reteste independente de F1. |
| [tests/check-autonomy.sh](../../../tests/check-autonomy.sh) | Sondas das três jornadas de terminal. |
| [Log do gate de EXEC](../../../.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-040332-nIhF6r.log) | Suíte verde no HEAD avaliado e saída das três jornadas automatizadas. |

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

## Boot da próxima fase

REVIEW começa pelos Checks de [checkpoint.md](checkpoint.md) e pela entrada F1 deste handoff. Em I1, confira a origem dos dois reúsos e a chamada própria da sessão REVIEW. Em I2, confira a seleção da cópia gerenciada e a guarda de agentes ligados. F1 fecha a admissão da cópia manual com o par limpa e suja. O resultado desta QA mede o SHA em `qa_tested_head`. A medição final de `review-ci` é a do HEAD publicado.

## Pendências / Decisions for a Human

Nenhuma decisão nova de QA.

## Riscos e não-feitos

- GitHub, Jira, o provedor e o app dos controles foram simulados pelas fixtures. O reteste independente de F1 usou dois projetos descartáveis e Claude simulado.
- O reúso pode adiar a checagem de forma do checkpoint até a próxima suíte integral, conforme o risco aceito no plano. A prova deste handoff corresponde ao HEAD avaliado.

## Achados fora de escopo

Nenhum achado adicional admitido.
