# Reprodução dos pilotos da L5e

Os bundles recuperam exatamente as árvores medidas e usam pré-requisitos presentes no histórico do PR. Execute os pilotos em clones descartáveis fora de `/tmp`, com o mesmo shell e ambiente durante cada comparação. Os recibos abaixo foram extraídos dos resultados locais e conservam os SHAs e os hashes dos originais.

```bash
repository="$(git rev-parse --show-toplevel)"
artifacts="$repository/docs/handoffs/20261130-sdd-delta-checks/pilots"
(cd "$artifacts" && sha256sum -c SHA256SUMS)
pilot="$(mktemp -d "$PWD/../sdd-l5e-pilots.XXXXXX")"
for id in i1 i3; do
  git clone --shared --no-checkout -- "$repository" "$pilot/$id"
  git -C "$pilot/$id" bundle verify "$artifacts/$id.bundle"
  git -C "$pilot/$id" fetch "$artifacts/$id.bundle" "HEAD:refs/heads/pilot-$id"
done
```

## I1

O instrumento está no commit `e0f69ebc`. A primeira árvore do bundle é `dfb71a30d130f9693bf44803fbbd40baa2d62cee`. A segunda é `6de9a41eefe34bb2951a7f3b9904113c07767d9c`. Os comandos abaixo renovam a prova da primeira rodada para o ambiente do clone e reaplicam a segunda árvore. Os commits gerados pela renovação têm novos SHAs.

```bash
mkdir "$pilot/instrument"
git -C "$repository" archive e0f69ebc -- bin/sdd bin/sdd-coordination.py \
  tests/check-checkpoint.sh tests/isolate-git.sh | tar -x -C "$pilot/instrument"
(
  cd "$pilot/i1"
  mission=20261126-l5c-o-runner-as-notas-e-o-turno
  checkpoint="docs/handoffs/$mission/checkpoint.md"
  report="docs/handoffs/$mission/40-review-r1.md"
  instrument="$pilot/instrument/tests/check-checkpoint.sh"
  git switch --detach dfb71a30d130f9693bf44803fbbd40baa2d62cee
  "$instrument" --green "$checkpoint" --review "$mission" > "$pilot/i1-first.log" 2>&1
  git show "adb2bf77484f54ea2c2ebb489359093cc1abd497:$report" > "$pilot/i1-round.md"
  awk '/^<!-- sdd:review-evidence-v1 -->$/{exit}{print}' "$pilot/i1-round.md" > "$report"
  {
    printf '%s\n' '<!-- sdd:review-evidence-v1 -->'
    sed -n '/^<!-- sdd:check-evidence /p' "$pilot/i1-first.log"
    printf '%s\n' '<!-- /sdd:review-evidence-v1 -->'
  } >> "$report"
  git add -- "$report"
  git -c user.name=Pilot -c user.email=pilot@example.invalid commit -m 'Regenerar prova de I1' -- "$report"
  git -c user.name=Pilot -c user.email=pilot@example.invalid cherry-pick 6de9a41eefe34bb2951a7f3b9904113c07767d9c
  "$instrument" --green "$checkpoint" > "$pilot/i1-full.log" 2>&1
  "$instrument" --green "$checkpoint" --review "$mission" > "$pilot/i1-selective.log" 2>&1
  bash tests/run-all.sh > "$pilot/i1-suite.log" 2>&1
)
```

No par original, o controle executou 10 Checks e o replay seletivo executou 9. R1 e R2 executaram nos dois caminhos. As duas suítes retornaram 0. Os comandos, os hashes dos cinco logs e a comparação por Check estão no [registro de I1](../record-I1.md#medições).

## I3

O bundle traz o HEAD `eb472acf676865bfccffb0989c61cfb9fa5ef972`. O script publicado mantém as três invocações e mede uma nova identidade do ambiente antes de comparar os vereditos.

```bash
(
  cd "$pilot/i3"
  git switch --detach eb472acf676865bfccffb0989c61cfb9fa5ef972
  unset CODEX_TOOL_CALL_ID CODEX_SESSION_ID CODEX_THREAD_ID
  context="$(bin/sdd _review-suite-context claude)"
  for mode in reused control-producer control-reviewer; do
    bash "$artifacts/pilot-paired.sh" "$PWD" "$mode" "$context" > "$pilot/$mode.log" 2>&1
  done
)
```

| Trecho | rc produtor | rc Check | rc suíte da REVIEW | Tempo total (ms) | SHA-256 do log original |
|---|---|---|---|---:|---|
| Reúso | 0 | 0 | 0 | 1.800.504 | `0080f10a5093aed180d9e2336f5328f9424c7c756018a350aad09c417e196ce6` |
| Produtor de controle | 0 | — | — | 1.797.397 | `68a6d1df101bc0a8b7a37684462f79cca5e047a34f875f199dad7323603e2db9` |
| Revisor de controle | — | 0 | 0 | 1.699.352 | `41f30be8ac26cc90712840c11ddeddedcdaba52a23de41e0c5713a288653d3c2` |

Os três recibos terminaram no SHA do bundle com a identidade `3e46107eab607f7ed4c9c3dc9a2f7fe8a42ca38f67e7b9625fa3b7ba3e348245`. A calibração e a ordem estão no [registro de I3](../record-I3.md#comparação-real-após-isolar-a-fixture).

## Recibos históricos da REVIEW

Os logs brutos das rodadas r16, r17 e r20 têm guarda local. Seus recibos abaixo registram os dois comandos, que podem ser executados em cada SHA indicado.

```bash
bash tests/check-checkpoint.sh --green docs/handoffs/20261130-sdd-delta-checks/checkpoint.md
bash tests/run-all.sh
```

| Rodada e HEAD | Replay integral | Suíte |
|---|---|---|
| [r16](../40-review-r16.md) `5e9af2812eea2f38cb661cf7a51621111ce98016` | rc 0, 18 Checks, 3.103 s. SHA-256 `35ab9965c0e94ec7b45b6da8b24c177be99362a0af3ba5be48b732ed2697b262` | rc 0, 21 etapas, 1.307 s. SHA-256 `4268f1502cf277d9220330acf22aed49f31c49033214ac4f1462a402892b7319` |
| [r17](../40-review-r17.md) `c5a2966ad524b08c7cf865ac30e55afe2a3617b3` | rc 0, 19 Checks, 2.884 s. SHA-256 `40e4a2f2247d1268703d0beabbff719eabc8cf36c4234e52db3b658bca2c49fa` | rc 0, 21 etapas, 1.316 s. SHA-256 `79f5c537c7b450857572d70cf1f1d8e7450aacc5bfb33a8de7a28cf14bb21c03` |
| [r20](../40-review-r20.md) `9a75e625e13920df10eb0c6dc10c74bac9e1305a` | rc 0, 8 Checks. SHA-256 `bedc2846b0ce5dd92edc38c48fb6d4dbb231742f428479ffbe8990d8534f6e17` | rc 0, 21 etapas, 1.274 s. SHA-256 `b708bc35356f8e25361edde6c6a1b2eb553b11cad228d97aa144f097a1803332` |
