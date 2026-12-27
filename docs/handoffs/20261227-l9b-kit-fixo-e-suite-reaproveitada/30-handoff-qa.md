---
missao: 20261227-l9b-kit-fixo-e-suite-reaproveitada
fase: QA
status: done
sessao: 01a2b62f-ff85-7f63-83a5-86cc316b306d
data: 2026-12-27 03:37
gate: No HEAD limpo 71fa3f8c30136a02c0698bd242c246066cf7c96a, `bash tests/run-all.sh` rc 0 com suite green no log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-032051-CNZU7N.log`. `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` rc 0, I1 e I2 com `0 1` cada a partir da suíte. `nice -n 10 bash tests/check-autonomy.sh` rc 0, I1 com uma execução real e dois reúsos. I2 com duas sessões após edição da origem, uma cópia limpa compartilhada e recusa das cópias inválidas do cache. A reprodução com `sdd run 20260101-fixture --max-phases 1` admitiu uma sessão em cópia manual suja. F1 pendente.
qa_tested_head: 71fa3f8c30136a02c0698bd242c246066cf7c96a
---

# Handoff — QA — Kit fixo por corrida e suíte reaproveitada

> Escrito no fim de cada fase. A próxima fase é uma **sessão nova sem memória**: se algo que ela
> precisa saber não está aqui (ou nos artefatos linkados), está perdido.

## TL;DR

Três jornadas de terminal percorridas. As sondas de I1 e I2 passaram, com um achado adicional na admissão de cópia manual.
Uma sessão EXEC abriu com a cópia suja. F1 está `pending` para o executor. Zero specs de navegador e zero decisões de QA para o humano.

## Estado do repo

- **Branch:** `feat/20261227-l9b-kit-fixo-e-suite-reaproveitada`, sem upstream configurado.
- **Último commit avaliado:** `71fa3f8c30136a02c0698bd242c246066cf7c96a`, com árvore e índice limpos.
- **Suíte:** `bash tests/run-all.sh`, rc 0, `suite green` e 1.080 âncoras de mutação válidas. A medição veio do gate de EXEC no SHA acima. Log `.sdd/logs/20261227-l9b-kit-fixo-e-suite-reaproveitada/gate-exec-test-20261227-032051-CNZU7N.log`.
- **E2E:** `E2E_CMD` vazio e `APP_URL` ausente. A interface do kit nesta missão é o terminal.

## O que foi feito

- `71fa3f8c30136a02c0698bd242c246066cf7c96a` — `nice -n 10 bash tests/check-checkpoint.sh --green docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/checkpoint.md` respondeu rc 0 e confirmou `0 1` para I1 e I2 usando o resultado da suíte. `nice -n 10 bash tests/check-autonomy.sh` executou as jornadas de novo e saiu com rc 0.
- `cab0ca90` — I1, jornada EXEC → QA → REVIEW da fixture. Os três gates passaram em 3 s (rc 0) com uma suíte real em `7e5881d67607c93cd68e74c2a6296f31f07ca0f7` e dois reúsos que citaram esse SHA. A sessão REVIEW fez sua própria execução. Outro clone fez três execuções e zero reúsos em 3 s (rc 0). Conteúdo externo exigiu nova execução. O controle verde → vermelho → commit documental fez três medições, com rc 1 na intermediária. O E2E simulado com o mesmo texto do TEST_CMD fez chamada própria, falhou e levou a `app-down` (rc 3 em 2 s).
- `66d9ef91` — I2, jornada do projeto com cópia gerenciada. A edição da origem abriu duas sessões em `1d2413dcbdae76ca9bb7518cb90f8ddab3b67a0d`, sem `KIT-TOUCHED` (rc 3 em 2 s pela parada esperada da fixture). `retry` e `run` concorrentes usaram uma só cópia limpa em `a263017fac8cf6b56457f9740a14dd555aecd36d` (rc 3 em ambos). A disputa pelo mesmo checkout devolveu `CHECKOUT-BUSY` (rc 75). A cópia gerenciada suja ou redirecionada e o agente ligado divergente ou quebrado admitiram zero novas sessões. A edição da cópia ativa disparou `KIT-TOUCHED` após uma sessão. O `close` devolveu rc 0 com zero sessões sem Jira e com uma sessão no Jira simulado.
- `71fa3f8c30136a02c0698bd242c246066cf7c96a` — Jornada do projeto com worktree manual. O controle limpo e a variante suja abriram uma sessão EXEC cada. A evidência da variante suja é o F1 abaixo.

## Artefatos

| Arquivo | O que contém |
|---|---|
| [checkpoint.md](checkpoint.md) | F1 em `pending`, com Check sobre o sensor e a jornada de terminal. |
| [checkpoint-notas.md](checkpoint-notas.md) | Registro acrescentado com a referência da reprodução. |

### F1 — Cópia manual suja admite sessão de projeto

O caso usa um worktree destacado criado manualmente, uma forma de instalação já usada pela campanha e contemplada no passo 3 de I2. O `kit_pin_project` em `bin/sdd:14750` retorna logo após marcar `PINNED_PROJECT_KIT=1` quando o HEAD está destacado fora do cache. A validação de limpeza antes da sessão está no caminho da cópia gerenciada. A ADR 0040 exige recusar uma cópia que não pode ser verificada.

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

- **Observado.** Com o runner em `71fa3f8c30136a02c0698bd242c246066cf7c96a`, a fixture manteve `e9a798f90586eea0efe1f079985030f6bce65aa3`. A cópia limpa devolveu rc 0, uma sessão e `kit_dirty=false`. Após a edição não commitada de `TODO.md`, o status mostrou ` M TODO.md` e o mesmo comando devolveu rc 0, abriu EXEC e registrou `kit_dirty=true`.
- **Esperado.** A cópia manual suja deve receber rc 1 e diagnóstico com caminho e motivo, com zero chamadas do provedor e zero sessões no ledger. A cópia limpa deve seguir com uma sessão pela instalação escolhida, sem criar uma cópia adicional.
- **Passagem para EXEC.** Estender a fixture existente de seleção do kit em `tests/check-autonomy.sh` para andar pelo mesmo `run` nos dois estados. Demonstrar o vermelho no estado atual e depois validar a limpeza no ramo da instalação manual antes da admissão. Concentrar a correção nesse ramo. As duas marcas de sucesso esperadas estão no Check de F1.
- **Reteste.** Pendente. Após o commit de F1, rodar o Check e repetir a jornada acima a partir do HEAD da correção.

## Boot da próxima fase

EXEC começa pela reprodução de F1 e pela célula correspondente de [checkpoint.md](checkpoint.md). Depois de F1 concluído, QA verifica o sensor e repete a chamada nas cópias limpa e suja antes de atualizar este handoff.

Para REVIEW, as medidas de I1 separam a suíte dos gates da execução própria da sessão REVIEW. Em I2, o caminho que exigiu F1 foi o worktree manual. O caminho do cache passou pelos controles de origem, agente ligado, cópia alterada e concorrência.

## Pendências / Decisions for a Human

Nenhuma decisão nova de QA.

## Riscos e não-feitos

- F1 segue aberto até o executor verificar a cópia manual antes de abrir sessão e a QA repetir a jornada.
- Claude, GitHub, Jira e o app dos controles foram simulados. A evidência cobre comportamento do runner no terminal.
- A suíte integral citada mede o HEAD avaliado. O checkpoint com a linha F1 passou em `tests/check-checkpoint.sh --check`.

## Achados fora de escopo

Nenhum achado adicional admitido.
