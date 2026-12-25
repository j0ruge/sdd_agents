---
missao: 20261224-l9a-menos-voltas-e-menos-espera
data: 2026-12-24
---

# Plano — Menos voltas e menos espera

> **Teste de autocontenção:** uma sessão nova, sem nenhuma memória da conversa que gerou este
> plano, lendo apenas `00-missao.md` + `01-plano.md` + `checkpoint.md`, consegue executar?
> Se a resposta for "só se souber X", **X vai escrito aqui**.

## Contexto verificado (não re-descobrir)

Tudo medido em 2026-12-24 na raiz do worktree ligado `/home/joruge/repos/sdd_agents-l9a`, sobre o
commit `27063132`. O número de linha vale para esse commit; cada incremento confere o símbolo antes
de editar, porque os incrementos anteriores movem linhas.

**Base e ambiente**

- Base e branch — `git log -1 --format='%h %s'` → `27063132 Merge pull request #647 from j0ruge/chore/postmerge-646`; `git branch --show-current` → `feat/l9a-menos-voltas-e-menos-espera`.
- Config do kit — `grep -nE '^(PROJECT_NAME|TEST_CMD|E2E_CMD|TODO_FILE|ADR_CHECK|JIRA_ENABLED|OUTPUT_LANG)=' .sdd/config.sh` → `2:PROJECT_NAME="sdd_agents"`, `6:TEST_CMD="tests/run-all.sh"`, `7:E2E_CMD=""`, `11:TODO_FILE="TODO.md"`, `32:ADR_CHECK="block"`, `71:JIRA_ENABLED=false`, `77:OUTPUT_LANG="pt-BR"`.
- Ferramentas — `git --version` → `git version 2.43.0`; `python3 --version` → `Python 3.12.3`; `python3 -c 'import markdown_it; print(markdown_it.__version__)'` → `3.0.0`.
- `docs/adr/*.md` é superfície em inglês, e a pasta da missão é pt-BR — `sed -n 68p tests/check-lang.sh` → `  '.claude/agents/sdd-*.md' 'commands/*.md' 'docs/*.md' 'docs/adr/*.md' README.md config/schema.md`; `grep -n '^LANG_DECLARED=' tests/check-lang.sh` → `74:LANG_DECLARED=(docs/handoffs/ docs/qa/ docs/superpowers/)`.

**A suíte e o aviso do #645**

- A suíte tem 23 passos — `bash tests/run-all.sh --list` seguido de `wc -l` → `23`.
- Cabeçalho de passo e linha final — `grep -nE "1m▸ %s|suite green.033" tests/run-all.sh` → `121:  printf '\n\033[1m▸ %s\033[0m\n' "$name"; shift` e `530:if [ "$fails" -eq 0 ]; then printf '\033[32m\033[1msuite green\033[0m\n'; exit 0; fi`. As duas linhas levam escapes ANSI no log.
- 15 sensores rodam como passo simples, numa linha `run "<nome>" "$ROOT/tests/check-S.sh"` — `grep -cE '^run "[^"]+" "\$ROOT/tests/check-[a-z-]+\.sh"$' tests/run-all.sh` → `15`. Ficam fora dessa forma, por guarda ou argumento: `check-lang.sh`, `check-pipefail.sh`, `check-todo.sh`, `check-checkpoint.sh` e `check-mutation.sh`.
- A ordem dos passos no log é a ordem em que as linhas `run "<nome>"` estão escritas — `sed -n 11p tests/run-all.sh` → `# printed whole and in the order of steps(), so the output does not say which way they ran.`; `diff <(awk 'NR>=298 && NR<=513' tests/run-all.sh | grep -oE 'run "[^"]+"' | sed -E 's/^run "//; s/"$//' | head -23) <(bash tests/run-all.sh --list); echo $?` → `0` (são 24 ocorrências nesse trecho; a última é o catálogo inteiro, que o `--list` sem flag não traz). O catálogo já lê o cabeçalho de passo pela linha inteira, com o ESC, para um `▸` da saída de um sensor não contar — `grep -n '^killer_of()' tests/check-mutation.sh` → `9702`. E o runner imprime `▸` nas próprias mensagens — `grep -n '^step()' bin/sdd` → `84` (`printf '%s▸%s %s\n' "$C_BLUE" "$C_RESET" "$*"`): a saída de um sensor que mostra a do runner pode trazer esse sinal.
- Prazo de cada passo, que é 8 vezes o tempo ocioso — `grep -nE '"(gate state machine|autonomy ledger|the worker answers from artifacts|Codex campaign and planner)"\)' tests/run-all.sh` → `277:  "gate state machine") echo 1830 ;;`, `279:  "autonomy ledger") echo 2310 ;;`, `288:  "the worker answers from artifacts") echo 3650 ;;`, `289:  "Codex campaign and planner") echo 1140 ;;`. Sozinhos: `check-gates.sh` 229 s, `check-autonomy.sh` 289 s, `check-worker.sh` 456 s, `check-codex-runner.sh` 142 s.
- O aviso do #645 — `grep -nE '^(run_check_cmd|clean_head|green_suite_note)\(\)' bin/sdd` → `1018:run_check_cmd() {`, `1183:clean_head() {`, `1197:green_suite_note() { # green_suite_note <step>`. Só três passos o leem: `sed -n 1198p bin/sdd` → `  case "$1" in EXEC|QA|QA:*) ;; *) return 0 ;; esac`. Ele já imprime o caminho do log (`its output:`).
- Onde o runner marca a suíte verde — `sed -n 1093p bin/sdd` → `  if [ "$rc" = 0 ] && [ -n "$clean_before" ]; then GREEN_SUITE_HEAD="$clean_before" GREEN_SUITE_LOG="$logfile"; fi`. O log sai de `mktemp` em `.sdd/logs/<missão>/`, com a saída mesclada (`>"$logfile" 2>&1`).
- O boot chama o aviso num lugar só — `grep -n 'green_suite_note "\$step"' bin/sdd` → `4417:$why_line$leftover_block$(green_suite_note "$step")`.
- Cinco mutantes ancoram nessas linhas — `grep -nE '^mut_BOOT_green_suite_[a-z_]+\(\)' tests/check-mutation.sh` → `920`, `925`, `930`, `935`, `940` (`dropped`, `red_counts`, `dirty_before`, `uncompared`, `every_phase`). O `every_phase` casa a linha inteira do `case` acima; o `red_counts` casa o começo da linha 1093.
- As sondas do aviso — `grep -nE '^(nowork_world|green_note)\(\)' tests/check-autonomy.sh` → `7838:nowork_world() {`, `7945:green_note() { # green_note <dir> <phase> — "<note lines> <names HEAD> <the log it names exists>"`; a que hoje nega o aviso à REVIEW: `grep -n 'a phase that has another contract' tests/check-autonomy.sh` → `7961:assert_eq "a phase that has another contract or runs no suite is told nothing" "0 0 no-log|0 0 no-log" \`.

**O mecanismo antigo de prova da suíte (o que o I1 apaga)**

- Censo — `for f in bin/sdd bin/sdd-worker tests/check-codex-runner.sh tests/check-worker.sh tests/check-autonomy.sh tests/check-mutation.sh; do printf '%s=%s ' "$f" "$(grep -cE 'review_suite|review-suite|REVIEW_SUITE|sdd:review-measurement' "$f")"; done` → `bin/sdd=37 bin/sdd-worker=4 tests/check-codex-runner.sh=27 tests/check-worker.sh=27 tests/check-autonomy.sh=1 tests/check-mutation.sh=0`. Nenhum mutante cita o mecanismo.
- No `bin/sdd` — `grep -nE 'review_suite|review-suite|REVIEW_SUITE' bin/sdd` lista as linhas 1000 (globais `_REVIEW_SUITE_*`), 1072 a 1090 (captura dentro do `run_check_cmd`), 1178 (`invalidate_checks`), 1194 (comentário), 6645 (`prompt+="$(review_suite_offer runner)"`), 11542 e 12317 (`local review_suite_capture=1` no `cmd_run` e no `cmd_retry`; há um terceiro, na linha `local` da própria `review_suite_produce`: `grep -n 'review_suite_capture' bin/sdd` → `1072`, `11542`, `12317`, `15589`), 14564 e 14635 a 14637 e 14684 (despacho dos subcomandos `_review-suite-*`) e 15452 a 15619 (as funções).
- As funções — `grep -nE '^review_suite_[a-z]+\(\)' bin/sdd` → `15452:review_suite_context() (`, `15527:review_suite_snapshot() {`, `15533:review_suite_observe() {`, `15544:review_suite_offer() {`, `15559:review_suite_use() (`, `15587:review_suite_produce() {`. Só a `review_suite_produce` fica.
- A `review_suite_produce` só grava log e oferece a prova no kit — `sed -n 15608,15609p bin/sdd` → `  if [ "$PROJECT_NAME" != sdd_agents ] || [ "$TEST_CMD" != tests/run-all.sh ] ||` e `     ! git -C "$REPO_ROOT" check-ignore -q -- "$(log_dir)/review-test.log"; then`. Fora dele roda `eval "$TEST_CMD"` sem log (é a #614).
- Subcomando que não existe sai com erro — `grep -n 'unknown command' bin/sdd` → `14689:    *) die "unknown command: $subcmd (see 'sdd help')" ;;`. É o que um chapéu de revisor antigo recebe ao chamar o `_review-suite-use` depois do I1.
- No worker — `grep -nE 'review_suite|review-suite' bin/sdd-worker` → `69` (linha de uso), `1630:cmd_review_suite() {`, `1639` (chama `sdd _review-suite-produce "$mission_dir" "$2"` e imprime o que ele devolve na stdout) e `2727` (despacho).
- Na prosa — `grep -nE 'review_suite|review-suite|suite evidence|reaproveitada' agents/sdd-reviewer.md commands/sdd-worker.md docs/worker.md docs/pipeline.md README.md templates/review.md .claude/rules/anatomia-do-agente.md` → `agents/sdd-reviewer.md:65`, `:66`, `:83`, `:84`, `:219`; `commands/sdd-worker.md:655`, `:671`; `docs/worker.md:288`, `:499`, `:502`; `docs/pipeline.md:539`, `:1591`, `:2203`; `README.md:275`; `templates/review.md:26`. A rule cita o mecanismo sem essas palavras: `grep -n 'O boot da REVIEW pode carregar' .claude/rules/anatomia-do-agente.md` → `227`.
- O bloco de medida do revisor fica entre os marcadores `<!-- sdd:review-measurement -->` de `agents/sdd-reviewer.md`, e o `tests/check-codex-runner.sh` o extrai e executa — `grep -n 'sdd:review-measurement' tests/check-codex-runner.sh` → `107`. O `tests/check-worker.sh` também: `grep -nE '^review_suite_checkout_drift\(\)|sdd:review-measurement|for drift in mode bytes input' tests/check-worker.sh` → `2551`, `2555`, `2558`. A função (linhas 2551 a 2584) tira o bloco de `agents/sdd-reviewer.md` e o roda com `eval` em três mundos de desvio que o `git status` não mostra (modo, bytes e insumo, sob `core.filemode false` e `core.autocrlf true` — `grep -n 'core.filemode false' tests/check-worker.sh` → `2651`), e espera `suite_source` igual a `executed`. Quem a chama é a linha 2667, logo depois do `_review-suite-use`, e o resultado entra nos três rótulos impressos da linha 2772 em diante, o último deles `worker rejects suite proof after checkout mode or byte drift`.
- Os mundos da `exact_review_integration` contam as suítes por um arquivo só, o `$GHFX/events` — `grep -nE 'export GHFX="\$BOX/ghfx/(exact-review|review-suite-paths)"' tests/check-worker.sh` → `2595` e `2723`. A suíte da fixture acrescenta o `HEAD` a esse arquivo (`grep -nF 'git rev-parse HEAD >> "$GHFX/events"' tests/check-worker.sh` → `1736`; o `tests/run-all.sh` da fixture termina em `exec bash src/test-ci.sh`, linha 2612), e a linha 2684 exige o arquivo igual ao commit revisado, uma linha só: `[ "$(cat "$GHFX/events")" = "$reviewed" ] || return 1`. A `review_suite_equivalent_paths` (linha 2721) roda num subshell, com o `GHFX` próprio da linha 2723, e zera o arquivo antes de cada medida (linha 2727).
- O chapéu do revisor ainda carrega o mecanismo — `grep -cE 'review_suite|_review-suite-use|sdd:review-suite' agents/sdd-reviewer.md` → `5`.
- Os nove mundos que testam a prova — `grep -n 'for world in valid missing' tests/check-codex-runner.sh` → `632:  for world in valid missing log mode command head dirty tool failing; do`; o rótulo final: `grep -n 'review reuses only a verified full suite' tests/check-codex-runner.sh` → `675:  printf '  ok    review reuses only a verified full suite on the same head\n'`.
- Um link que os sensores conferem — `grep -n 'worker.md#review-suite-evidence' tests/check-worker.sh docs/pipeline.md` → `tests/check-worker.sh:5276` e `docs/pipeline.md:2203`. Manter o título `#### Review suite evidence` de `docs/worker.md` e a âncora poupa mexer nos dois.

**O ato `review` do worker (#640)**

- A ordem escrita hoje — `grep -n 'review-ci <mission-dir> <pr>. in its worktree' commands/sdd-worker.md` → `682`: commit e push da rodada, `review-ci`, `review-findings --resolve`, `@codex review`, espera do recibo (linhas 680 a 697). A mesma ordem em `docs/worker.md` — `grep -n 'supplies this status with' docs/worker.md` → `513`.
- Como as sondas leem o texto do comando — `grep -n "pass 'command: the review act passes the line of sdd review-base" tests/check-worker.sh` → `4554`: a seção `### \`review\`` é extraída com `awk` e lida com `grep -qF`, uma frase por linha de markdown.
- O `review-findings --resolve` não lê o `local/ci`; quem o exige é o `pr-ready` — contando `local/ci` no corpo de cada função do `bin/sdd-worker` (`awk '/^cmd_review_findings\(\)/{s=1} s&&/^}/{exit} s' bin/sdd-worker` seguido de `grep -c 'local/ci'`) → `0` na `cmd_review_findings` e `3` na `cmd_pr_ready`.
- Um commit que só registra a disposição também move o head — `git show --stat --format='%h %s' c19feeaf` → `c19feeaf docs(review): disposições dos achados do CodeRabbit no #647` e `1 file changed, 12 insertions(+)`, só no `40-review-r9.md` do L8a. O `local/ci` foi publicado no head da rodada e de novo nesse commit — `gh api repos/j0ruge/sdd_agents/commits/<sha>/statuses --jq '[.[] | select(.context=="local/ci") | .state] | join(",")'` → `success,pending` para `b496894b` (a rodada r9) e para `c19feeaf`: duas suítes para uma rodada.
- Os commits de disposição não são iguais para o merge: o `pr-ready` recusa todo commit posterior ao `reviewed_head` que toque caminho fora da pasta da missão — `grep -n 'after the reviewed head %s, outside %s' bin/sdd-worker` → `2351` (o laço vai da linha 2344 à 2354 e lê cada commit com `git diff-tree`; o prefixo é o da pasta da missão — `grep -nF 'prefix="$(git -C "$dir" rev-parse --show-prefix)"' bin/sdd-worker` → `2320`). O comando já o diz — `grep -n 'a commit after it outside the mission' commands/sdd-worker.md` → `679`. O `c19feeaf` acima mudou só a pasta da missão; um commit de disposição que toque o `TODO.md`, a catraca ou o diário da campanha pede rodada nova.

**O caminho Codex**

- O teto do turno — `grep -nE '^MAX_TURN_SECONDS|^def turn_timeout|SDD_CODEX_MAX_TURN_SECONDS' bin/sdd-codex` → `40:MAX_TURN_SECONDS = 3600`, `54:def turn_timeout():`, `59` a `61`: lê `SDD_CODEX_MAX_TURN_SECONDS`, aceita `[1-9][0-9]{0,3}` e recusa valor acima de 3 600. A expressão só casa de um a quatro dígitos — `python3 -B -c 'import re; print(bool(re.fullmatch(r"[1-9][0-9]{0,3}", "14400")), bool(re.fullmatch(r"[1-9][0-9]{0,4}", "14400")))'` → `False True`.
- O runner lança o adaptador das fases num lugar — `grep -n 'bin/sdd-codex" --model' bin/sdd` → `6711`; o `env` dessa linha começa em `6710` (`cmd=(env "${HARNESS_ENV_UNSET[@]}" …`). O PLAN do Codex passa por `bin/sdd-plan-codex` e fica como está.
- O runner não cita o teto hoje — `grep -c 'SDD_CODEX_MAX_TURN_SECONDS' bin/sdd` → `0`: um valor herdado no ambiente chega ao adaptador sem conferência, e é o adaptador que o recusa fora da faixa — `sed -n 60p bin/sdd-codex` → `    if not re.fullmatch(r"[1-9][0-9]{0,3}", value) or int(value) > MAX_TURN_SECONDS:`. O adaptador lê os argumentos com `argparse` — `grep -n 'argparse.ArgumentParser' bin/sdd-codex` → `702`.
- O `tests/check-codex-runner.sh` troca o adaptador por um falso, que grava os argumentos — `grep -nE 'cat > "\$KIT/bin/sdd-codex"|>> "\$FIX/provider"$' tests/check-codex-runner.sh` → `54` e `74`. A asserção da linha 309 casa a linha de argumentos inteira, até `--hat sdd-executor`. O valor que chega ao `timeout` de verdade se mede no `tests/check-codex-adapter.py` — `grep -n 'deadline' tests/check-codex-adapter.py` → `109`, `165`, `166`, `621`, `622`: o parâmetro `deadline` do `run_hat` põe `SDD_CODEX_MAX_TURN_SECONDS` no ambiente, o teste é o `test_model_turn_has_a_wall_clock_deadline`, e a pasta temporária dele já vai na frente do `PATH` (linha 154).
- O modelo de chave de config a copiar — `grep -n 'CODEX_TEST_LOOPBACK' bin/sdd` → `151`, `185`, `187` (`die "CODEX_TEST_LOOPBACK must be off or on"`), `189`, `1027`, `15574`; `grep -n 'CODEX_TEST_LOOPBACK' config/schema.md config/starter.conf` → `config/schema.md:52` (a linha da tabela de chaves), `config/schema.md:281` e `config/starter.conf:23`; as sondas dela em `tests/check-codex-runner.sh` vão de 422 a 443. Essa chave vale só pelo arquivo — `sed -n 151p bin/sdd` → `  unset CODEX_TEST_LOOPBACK`, antes do `source`. Medido num repositório de rascunho (`git init` e um `.sdd/config.sh` de uma linha), com `<worktree>/bin/sdd status --no-gates x`: `CODEX_TEST_LOOPBACK=maybe` no arquivo → `error: CODEX_TEST_LOOPBACK must be off or on`, rc 1; o mesmo valor só no ambiente, com o arquivo sem a chave → a saída de sem valor nenhum, `error: PROJECT_NAME is empty in <arquivo>`. A validação da chave roda antes da conferência do `PROJECT_NAME`.
- As chaves que o `sdd health` e o `config_reload` conhecem saem do próprio `load_config` — `grep -n '^health_default_keys()' bin/sdd` → `8923`: toda `: "${CHAVE:=…}"` dentro do `load_config` (linha 143) entra sozinha.
- A doc do teto — `grep -n 'SDD_CODEX_MAX_TURN_SECONDS' docs/worker.md` → `74`.
- O helper de sonda do sensor — `grep -n '^assert()' tests/check-codex-runner.sh` → `216`: imprime `  ok    <rótulo>` na stdout e sai com 1 na primeira falha. Os três testes Python rodam no fim — `grep -n 'python3 ' tests/check-codex-runner.sh` → `787`, `788`, `789`.
- O recibo do plano — `grep -n '^def normalized_checkpoint' bin/sdd-plan-readback.py` → `48`; `sed -n 56p bin/sdd-plan-readback.py` → `        if re.match(r"^[ \t]*\|[ \t]*[FR][0-9]+[ \t]*\|", line):`. Ele pula a linha `F`/`R` e conserva a linha em branco de antes. A impressão digital sai de `python3 bin/sdd-plan-readback.py snapshot <pasta>`, no campo `fingerprint` do JSON. O `verify` (a ação `check`, que o `gate_PLAN` chama) aceita uma lista de impressões — `sed -n 122p bin/sdd-plan-readback.py` → `    expected = [fingerprint(artifacts), fingerprint(artifacts, legacy=True)]`, mais a da `--ticket-assigned`. Medido com o código de hoje, em três cópias desta pasta fora do repositório (`base`; `a`, com uma linha `| F1 | … |` posta logo antes de `## Insumos dos Checks da REVIEW`, depois da linha em branco que já existia; `b`, com uma linha em branco e a mesma linha acrescentadas no fim do `checkpoint.md`): `python3 -B bin/sdd-plan-readback.py snapshot <cópia>` → o `fingerprint` de `a` é igual ao de `base`, e o de `b` é diferente. O caso `a` vale hoje; o `b` é o do L8a. Uma regra só de normalização não serve aos dois: descartar a linha em branco de antes da `F1` quebraria o `a`. Caso misto, medido do mesmo jeito em mais três cópias: `c` (a `F1` de `a` e a linha em branco com uma `F2` de `b`, as duas no mesmo arquivo) tem hoje a impressão de `b`, diferente da de `base`; `bv` e `cv` são `b` e `c` sem as linhas em branco que vêm logo antes de uma linha `F<n>`, que é a variante do I2 simulada com o `fingerprint` do próprio kit: `bv` dá a impressão de `base`, e `cv` outra (`407727ec…`). O caso misto não bate com nenhuma das duas variantes.

**O sensor de Checks**

- Onde o `--green` reparte um sensor — `grep -nE '^(SENSOR_RE=|red_asks\(\)|red_wave\(\)|red_beside\(\))' tests/check-checkpoint.sh` → `2256`, `2257`, `2268`, `2294`. A `red_beside` roda cada sensor uma vez para `$dir/sensor<k>.out` e `.rc`, e troca `$(sensor)` por `$(cat out; exit rc)` nos Checks que começam por ele. Ela só é chamada num lugar — `grep -n 'red_beside || return 1' tests/check-checkpoint.sh` → `2445` —, dentro da condição da linha 2442 (`sed -n 2442p tests/check-checkpoint.sh` → `  if [ "$mode" != list ] && { [ -n "${SDD_TEST_JOBS:-}" ] || red_same_repo "$top" "$ROOT"; }; then`) e só com `SDD_TEST_JOBS` diferente de 1. Um repositório de fixture sem `SDD_TEST_JOBS` não passa por ela, e dentro da suíte todo passo roda com `SDD_TEST_JOBS=1` (`grep -n 'export SDD_TEST_JOBS=1' tests/pool.sh` → `91`). Lá dentro ela ainda volta cedo em três linhas — `grep -nE '^  if \[ "\$(POOL_JOBS|\{#cells)' tests/check-checkpoint.sh` → `2298`, `2327`, `2335`: um slot fora do `--green`, um slot e nada repartido, e uma célula só. As sondas de hoje que precisam dela põem `SDD_TEST_JOBS=3` à mão — `grep -n 'SDD_TEST_JOBS=3' tests/check-checkpoint.sh` → `3021`, `3115`, `3128`, `3133`, `3138`.
- A gramática do `--green` é posicional — `grep -n -- '--green)' tests/check-checkpoint.sh` → `4963`.
- O replay da REVIEW é sempre o da missão — `grep -n 'check_command=(' agents/sdd-reviewer.md` → `74:check_command=("$kit/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission")`. Nesse modo cada Check deixa um registro `sdd:check-evidence`, com dois valores de decisão — `grep -n 'review_emit "\$mission" "\$id"' tests/check-checkpoint.sh` → `2488` (`reused`) e `2507` (`executed`). No laço do `red_one`, uma linha cuja resposta já veio pronta nos vetores `BESIDE_OUT` e `BESIDE_RC` não roda de novo e sai como `executed`. Quem lê o registro numa rodada seguinte é a `review_record` — `grep -n '^review_record()' tests/check-checkpoint.sh` → `2079` —, que aceita os dois valores por nome (linhas 2105 e 2107) e não responde nada para outro. Nenhum outro programa lê o registro — `grep -c 'check-evidence' bin/sdd bin/sdd-worker` → `0` nos dois.
- Os pisos do selftest — `grep -nE '^(PROBE_FLOOR|RULE_FLOOR)=' tests/check-checkpoint.sh` → `2593:PROBE_FLOOR=495`, `2605:RULE_FLOOR=12`. São justos: sonda ou regra nova move o número.
- As formas que o `--check` aceita, medidas num checkpoint de rascunho: `grep -c '^  ok    <rótulo>$' <<< "$o"` passa; `grep -Fxc '  ok    <rótulo>' <<< "$o"` é recusado (`0 of 1 pattern(s) anchored`); `atualizado:` no futuro é recusado.
- Quem já pede a forma mesclada — `grep -n '2>&1' templates/checkpoint.md agents/sdd-planner.md agents/sdd-reviewer.md agents/sdd-qa.md` → `templates/checkpoint.md:18`, `:28`, `:33`, `:94`; `agents/sdd-planner.md:198`, `:204`; `agents/sdd-reviewer.md:76`, `:87`, `:194`, `:234`. Nenhum diz que é essa a forma que a suíte responde. O `agents/sdd-qa.md` não cita a forma.
- No L8a ninguém a usou — `grep -cE '^\| [IFR][0-9]+ \|' docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md` → `24`; dessas, começam por um sensor (`\| \`[a-z]=\$\(bash tests/check-`) → `20`; com `2>&1` → `0`.

**A QA e o registro**

- A comparação — `grep -n '^qa_review_ahead_of()' bin/sdd` → `3533`; `sed -n 3548p bin/sdd` → `      scope=":(top,exclude,literal)$handoff_path"`; `sed -n 3554p bin/sdd` → `         "${diff_command[@]}" "$base" HEAD -- . "$scope"; then`. O `[ -z "$scope" ]` da linha 3541 também serve de marca de primeira volta do laço.
- O pathspec que a lista usa, medido num repositório de rascunho com git 2.43.0: `git diff --quiet HEAD~1 HEAD -- . ':(top,exclude,literal)README.md' ':(top,exclude,glob)docs/*.md'` → rc 0 quando só mudam `README.md` e `docs/a.md`, rc 1 quando muda `docs/sub/b.md`.
- Três chamadores, todos por `$( )` — `grep -n 'qa_review_ahead_of "' bin/sdd` → `2051`, `2100`, `3591` (o handoff de fechamento com o `qa_tested_head`, e o relatório da jornada duas vezes). A lista vale para os três.
- A regra em prosa — `grep -n 'The QA closer records the assessed commit' docs/pipeline.md` → `481`.
- As sondas de hoje — `grep -n "QA revalidation" tests/check-gates.sh` → `2365` e `2366` (`follows the reviewed tree`, `compares the full candidate`); o bloco dessas sondas vai da linha 2280 (`review_qa_fails="$fails"` na 2281) à 2366 e usa os helpers `assert_phase` e `assert_why`.

**Fechar a classe**

- No L8a, 16 itens de conserto feitos, 11 na mesma função — com `K=docs/handoffs/20261221-l8a-os-reincidentes/checkpoint.md`, `grep -E '^\| [FR][0-9]+ \|' $K` seguido de `grep -cE '\| done \| [0-9a-f]{7,} \|$'` → `16`; e, para o commit de cada uma dessas linhas, contando os que têm `git show -U0 --format= <sha> -- bin/sdd` com alguma linha `^@@.*docs_checklist_rows` → `11`.
- O kit não tem `.gitattributes` — `ls .gitattributes` → erro, o arquivo não existe; `git check-attr diff -- bin/sdd` → `bin/sdd: diff: unspecified`. Com `diff=bash` e `diff=python` o cabeçalho de hunk passa a nomear a função. Nada em `bin/` nem em `tests/` lê cabeçalho de hunk — `grep -rlE '\^@@' bin tests` → nenhuma linha.
- A cópia em que o catálogo de mutação roda os sensores não é repositório git e não leva `.gitattributes` — `grep -n '^sandbox()' tests/check-mutation.sh` → `9248`; a função vai até a linha 9300 e copia uma lista fixa, sem `git init` (`grep -n 'cp "\$ROOT/.gitignore"' tests/check-mutation.sh` → `9294`; `grep -c 'gitattributes' tests/check-mutation.sh` → `0`). Fora de um repositório, `git check-attr diff -- bin/sdd` → `fatal: not a git repository (or any of the parent directories): .git`, rc 128 (medido numa pasta de rascunho). O comentário da linha 9295 manda, depois de ensinar a um sensor um arquivo novo do kit, rodar uma vez `--only` de um mutante que esse sensor mata.
- Três mutantes casam a linha 4417 inteira — `grep -nF 'leftover_block\$(green_suite_note' tests/check-mutation.sh` → `916`, `921`, `7370` (`mut_BOOT_reason_dropped`, `mut_BOOT_green_suite_dropped` e `mut_RUN_boot_leftovers_unsaid`). Uma chamada acrescentada a essa linha desfaz as três âncoras.
- O leitor que a prova geradora mede — `grep -n '^docs_checklist_rows()' bin/sdd` → `2574`. As sondas da checklist no sensor — `grep -n "DOCS reads the legacy checklist after list fences" tests/check-gates.sh` → `3983` e `3985`.
- O gerador usado no L8a está copiado nesta pasta como `insumo-gerador-l8a.py` (88 linhas, comentários em português; recebe `<bin/sdd> <N> <semente>` e compara a `docs_checklist_rows` com o `markdown_it`). Medido com ele: 2 500 documentos em 2,3 s (11,4 s de CPU), nenhum pendente escapou, 53 recusas a mais; em 18 500 documentos, 0 escapes e 386 recusas a mais. Ele cria a pasta de trabalho ao lado do próprio arquivo e não a apaga — `grep -n 'mkdtemp' docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/insumo-gerador-l8a.py` → `58:D=tempfile.mkdtemp(prefix='fz-',dir=os.path.dirname(os.path.abspath(__file__)))`, e `grep -c 'rmtree'` no mesmo arquivo → `0`.
- O formato da linha de `skip` — `grep -n "'  skip  " tests/check-worker.sh` → `8257`.

**O `TODO.md`**

- 47 achados abertos na base, todos no alvo — `bash tests/check-todo.sh --check TODO.md` → `  ok    47 finding(s), all within 8 lines, carrying anchor + date, every anchor on target`; a catraca: `grep '^todo-findings' tests/health-baseline.txt` → `todo-findings 47`. O número sobe se o relay registrar as entradas propostas abaixo; esta missão não o move.
- Itens abertos citam 19 linhas do `bin/sdd` acima da 1092 (de `bin/sdd:2574` a `bin/sdd:15540`), e quatro deles ancoram no parágrafo do ato `review` que o I1 reescreve: `commands/sdd-worker.md:673`, `:680` (`Fix what the round finds`), `:682` (`review-ci <mission-dir> <pr>`) e `:696` (`wait for its receipt`). Um item ancora ao lado da linha do adaptador que o I2 edita: `bin/sdd:6713` (`[ "$hat" = sdd-qa ]`). Outros ancoram em arquivos que o I3 edita: `tests/check-checkpoint.sh:248` e `:1107`, `agents/sdd-planner.md:322` e `:357`.
- Item com `RESOLVED by` continua medido pela regra da âncora. Medido num repositório de rascunho: com o símbolo apagado, `bash tests/check-todo.sh --check TODO.md` passa de 1 para 2 violações e diz `the designated symbol \`alpha_function\` does not occur in a.sh`. Apagar o símbolo sem reancorar reprova o passo `findings file holds its shape` da suíte.
- Os sete itens que esta missão resolve estão abertos, pelo título exato — `grep -cE '^- \[ \] \*\*(Fora do kit, o|Um comando do Claude Code durante|O ato .review. roda|O tempo máximo de um turno|O recibo do plano recusa|O reaproveitamento da suíte|A QA é reaberta pelo registro)' TODO.md` → `7`. Os títulos inteiros estão na tabela da seção Incrementos.

<!-- sdd:plan-anchors-v1 -->
sdd:plan-anchor .claude/rules/anatomia-do-agente.md:227
sdd:plan-anchor README.md:275
sdd:plan-anchor agents/sdd-planner.md:198
sdd:plan-anchor agents/sdd-planner.md:322
sdd:plan-anchor agents/sdd-reviewer.md:65
sdd:plan-anchor agents/sdd-reviewer.md:74
sdd:plan-anchor agents/sdd-reviewer.md:76
sdd:plan-anchor bin/sdd:84
sdd:plan-anchor bin/sdd:143
sdd:plan-anchor bin/sdd:151
sdd:plan-anchor bin/sdd:1018
sdd:plan-anchor bin/sdd:1072
sdd:plan-anchor bin/sdd:1093
sdd:plan-anchor bin/sdd:1183
sdd:plan-anchor bin/sdd:1197
sdd:plan-anchor bin/sdd:1198
sdd:plan-anchor bin/sdd:2574
sdd:plan-anchor bin/sdd:3533
sdd:plan-anchor bin/sdd:3541
sdd:plan-anchor bin/sdd:3548
sdd:plan-anchor bin/sdd:3554
sdd:plan-anchor bin/sdd:3819
sdd:plan-anchor bin/sdd:4417
sdd:plan-anchor bin/sdd:6645
sdd:plan-anchor bin/sdd:6710
sdd:plan-anchor bin/sdd:6711
sdd:plan-anchor bin/sdd:6713
sdd:plan-anchor bin/sdd:8923
sdd:plan-anchor bin/sdd:11542
sdd:plan-anchor bin/sdd:12317
sdd:plan-anchor bin/sdd:15452
sdd:plan-anchor bin/sdd:15540
sdd:plan-anchor bin/sdd:15587
sdd:plan-anchor bin/sdd:15589
sdd:plan-anchor bin/sdd:15608
sdd:plan-anchor bin/sdd-codex:40
sdd:plan-anchor bin/sdd-codex:54
sdd:plan-anchor bin/sdd-codex:60
sdd:plan-anchor bin/sdd-codex:702
sdd:plan-anchor bin/sdd-plan-readback.py:48
sdd:plan-anchor bin/sdd-plan-readback.py:56
sdd:plan-anchor bin/sdd-plan-readback.py:122
sdd:plan-anchor bin/sdd-worker:69
sdd:plan-anchor bin/sdd-worker:1630
sdd:plan-anchor bin/sdd-worker:1639
sdd:plan-anchor bin/sdd-worker:2320
sdd:plan-anchor bin/sdd-worker:2344
sdd:plan-anchor bin/sdd-worker:2351
sdd:plan-anchor bin/sdd-worker:2354
sdd:plan-anchor commands/sdd-worker.md:655
sdd:plan-anchor commands/sdd-worker.md:673
sdd:plan-anchor commands/sdd-worker.md:679
sdd:plan-anchor commands/sdd-worker.md:682
sdd:plan-anchor config/schema.md:52
sdd:plan-anchor config/schema.md:281
sdd:plan-anchor config/starter.conf:23
sdd:plan-anchor docs/pipeline.md:539
sdd:plan-anchor docs/pipeline.md:2203
sdd:plan-anchor docs/worker.md:74
sdd:plan-anchor docs/worker.md:288
sdd:plan-anchor docs/worker.md:499
sdd:plan-anchor docs/worker.md:513
sdd:plan-anchor templates/checkpoint.md:18
sdd:plan-anchor templates/review.md:26
sdd:plan-anchor tests/check-autonomy.sh:7838
sdd:plan-anchor tests/check-autonomy.sh:7945
sdd:plan-anchor tests/check-autonomy.sh:7961
sdd:plan-anchor tests/check-checkpoint.sh:248
sdd:plan-anchor tests/check-checkpoint.sh:2079
sdd:plan-anchor tests/check-checkpoint.sh:2105
sdd:plan-anchor tests/check-checkpoint.sh:2107
sdd:plan-anchor tests/check-checkpoint.sh:2256
sdd:plan-anchor tests/check-checkpoint.sh:2294
sdd:plan-anchor tests/check-checkpoint.sh:2298
sdd:plan-anchor tests/check-checkpoint.sh:2327
sdd:plan-anchor tests/check-checkpoint.sh:2335
sdd:plan-anchor tests/check-checkpoint.sh:2442
sdd:plan-anchor tests/check-checkpoint.sh:2445
sdd:plan-anchor tests/check-checkpoint.sh:2488
sdd:plan-anchor tests/check-checkpoint.sh:2507
sdd:plan-anchor tests/check-checkpoint.sh:2593
sdd:plan-anchor tests/check-checkpoint.sh:2605
sdd:plan-anchor tests/check-checkpoint.sh:4963
sdd:plan-anchor tests/check-codex-adapter.py:154
sdd:plan-anchor tests/check-codex-adapter.py:166
sdd:plan-anchor tests/check-codex-adapter.py:621
sdd:plan-anchor tests/check-codex-runner.sh:54
sdd:plan-anchor tests/check-codex-runner.sh:74
sdd:plan-anchor tests/check-codex-runner.sh:107
sdd:plan-anchor tests/check-codex-runner.sh:216
sdd:plan-anchor tests/check-codex-runner.sh:309
sdd:plan-anchor tests/check-codex-runner.sh:632
sdd:plan-anchor tests/check-codex-runner.sh:675
sdd:plan-anchor tests/check-codex-runner.sh:787
sdd:plan-anchor tests/check-gates.sh:2365
sdd:plan-anchor tests/check-gates.sh:2366
sdd:plan-anchor tests/check-gates.sh:3983
sdd:plan-anchor tests/check-lang.sh:68
sdd:plan-anchor tests/check-lang.sh:74
sdd:plan-anchor tests/check-mutation.sh:916
sdd:plan-anchor tests/check-mutation.sh:920
sdd:plan-anchor tests/check-mutation.sh:921
sdd:plan-anchor tests/check-mutation.sh:925
sdd:plan-anchor tests/check-mutation.sh:940
sdd:plan-anchor tests/check-mutation.sh:7370
sdd:plan-anchor tests/check-mutation.sh:9248
sdd:plan-anchor tests/check-mutation.sh:9294
sdd:plan-anchor tests/check-mutation.sh:9295
sdd:plan-anchor tests/check-mutation.sh:9702
sdd:plan-anchor tests/check-worker.sh:1736
sdd:plan-anchor tests/check-worker.sh:2551
sdd:plan-anchor tests/check-worker.sh:2555
sdd:plan-anchor tests/check-worker.sh:2558
sdd:plan-anchor tests/check-worker.sh:2595
sdd:plan-anchor tests/check-worker.sh:2612
sdd:plan-anchor tests/check-worker.sh:2651
sdd:plan-anchor tests/check-worker.sh:2667
sdd:plan-anchor tests/check-worker.sh:2684
sdd:plan-anchor tests/check-worker.sh:2721
sdd:plan-anchor tests/check-worker.sh:2723
sdd:plan-anchor tests/check-worker.sh:2727
sdd:plan-anchor tests/check-worker.sh:2772
sdd:plan-anchor tests/check-worker.sh:4554
sdd:plan-anchor tests/check-worker.sh:5276
sdd:plan-anchor tests/check-worker.sh:8257
sdd:plan-anchor tests/pool.sh:91
sdd:plan-anchor tests/run-all.sh:11
sdd:plan-anchor tests/run-all.sh:121
sdd:plan-anchor tests/run-all.sh:298
sdd:plan-anchor tests/run-all.sh:513
sdd:plan-anchor tests/run-all.sh:530
<!-- /sdd:plan-anchors-v1 -->

**Armadilhas**

- **O kit que roda a missão não é o que ela edita.** O `sdd` do PATH é o checkout principal. As mudanças desta missão só valem para a missão seguinte; as fases dela rodam sem `--suite-log` e sem o aviso na REVIEW, e isso é esperado. Dentro do worktree, `health`, `preflight` e `install` rodam por `./bin/sdd`.
- **Nada se escreve no worktree enquanto uma suíte ou um sensor dele roda.** O `check-autonomy.sh` e o `--red`/`--green` do `check-checkpoint.sh` comparam a árvore antes e depois.
- **`check-mutation.sh --anchors` antes de todo commit em `bin/`** (13 s): `bash tests/check-mutation.sh --anchors`. Mutante novo se prova com `bash tests/check-mutation.sh --only <slug> tests/check-<sensor>.sh`.
- **`shellcheck -S warning` nos arquivos de `bin/` e `tests/` tocados**, antes do commit; o lint só roda na suíte inteira.
- **Mexeu em `agents/*.md`:** rode `./bin/sdd install --force` no worktree, no mesmo commit. O espelho `.claude/agents/` não se edita à mão.
- **`.claude/rules/anatomia-do-agente.md` é caminho protegido** em sessão headless. Cada incremento acrescenta a sua seção `## I<n> — <título>` em `proposta-anatomia-do-agente.md`, nesta pasta, com o texto exato a pôr na rule (o parágrafo novo e o que ele substitui). A DOCS leva a proposta ao `45-docs.md`; o worker ou o dono a aplica no PR.
- **O mundo que oscila.** Até o I1 entrar, o laço da linha 632 do `tests/check-codex-runner.sh` falha quando o PATH traz a pasta `rm-guard` do Claude Code (o mtime dela muda a cada comando; item aberto "Um comando do Claude Code durante o `review-suite`…"). O I1 apaga o laço.
- **`mawk` é byte a byte, `printf … | grep -q` inverte sob `pipefail`, função lida por `$(f)` perde as globais, e `cd` relativo dentro de `$(…)` leva `CDPATH=''`.** Estão no `CLAUDE.md` do kit; valem para tudo que entrar no `bin/sdd`.
- **Um sensor novo ou arquivo novo em `tests/` mexe em censo.** Rode `bash tests/check-health.sh` e `bash tests/check-lang.sh` sozinhos antes da suíte.

## Arquitetura da mudança

Nada novo vira gate. Todo gate continua rodando o `TEST_CMD`; o que muda é o que a sessão repete
depois dele. Três contratos:

1. **Um aviso para três fases.** A `green_suite_note` responde também à REVIEW, e a
   `review_suite_produce` imprime o mesmo aviso para o worker entregar ao revisor. O bloco de prova
   da ADR 0029 some do runner, do worker, do chapéu do revisor e dos testes.
2. **Um recibo ao lado do log.** Quando o `run_check_cmd` marca a suíte verde sobre árvore limpa,
   grava o commit em `<log>.head`. É o único escritor, e suíte vermelha não grava.
3. **O sensor de Checks lê o log.** Com `--suite-log <log>`, para cada sensor pedido na forma
   `x=$(bash tests/check-S.sh 2>&1)`: se o recibo nomeia o `HEAD`, a árvore está limpa, o log termina
   em `suite green`, a suíte roda o sensor como passo simples, o cabeçalho dele aparece uma vez e a linha de
   cabeçalho seguinte é a do próximo passo da suíte, a resposta é o trecho do log entre os dois, com
   rc 0. Um Check cuja resposta
   assim obtida não bate com o esperado roda de verdade: o vermelho sempre vem de uma execução real.
   O resto roda como hoje.
   A regra vale em todo caminho do `--green`: no kit, num repositório de fixture e com
   `SDD_TEST_JOBS=1`. Um Check respondido pelo log nunca é dado como executado: a saída o nomeia
   e, no replay da REVIEW, o registro leva a decisão `suite`.

O aviso de mesmo lugar, a prova geradora, a lista da QA, a chave do teto e a linha em branco do
recibo são mudanças locais, descritas nos incrementos. O ato `review` do worker muda só de ordem, em
prosa.

## Incrementos

A tabela executável vive em `checkpoint.md` (é ela que o runner lê). Aqui fica o **porquê** de
cada fatia — o detalhe que não cabe numa célula.

**Revisão de tamanho (Ponytail).** Skill original `DietrichGebert/ponytail`, lida de
`/home/joruge/.claude/plugins/cache/ponytail/ponytail/5.4.0/skills/ponytail` (o registro de plugins
aponta o marketplace `ponytail` para esse repositório). O rascunho tinha oito incrementos; ficaram
cinco:

- **Juntados:** o aviso na REVIEW, a retirada do mecanismo, o `review-suite` fora do kit e a ordem
  do ato `review` viraram o I1, porque mexem nos mesmos parágrafos de `commands/sdd-worker.md` e
  `docs/worker.md` e nos mesmos sensores; o recibo do plano e o teto do turno viraram o I2, dois
  consertos pequenos provados pelo mesmo sensor; o aviso de mesmo lugar e a prova geradora viraram o
  I4, as duas metades do item "fechar a classe".
- **Cortados:** o vigia de silêncio (as sessões mortas estavam trabalhando); uma linha nova no
  aviso do boot para o `--suite-log` (os chapéus já dizem, e o aviso já traz o caminho do log); a
  opção `--only` no `--green` (medir todos os Checks feitos custa segundos quando a suíte os
  responde); o reúso entre o commit do código e o da rodada; o reúso na EXEC; a regra de entrada do
  `TODO.md` nos chapéus (L8g).
- **Ordem:** o que apaga vem primeiro, e tira da suíte o mundo que oscila antes de as outras
  sessões rodarem.
- **Mantido separado:** o I5, porque muda o que reabre a QA e tem de poder ser revertido sozinho.

**Em todo incremento:** antes do commit, `bash tests/check-todo.sh --anchors TODO.md`, e reancore no
mesmo commit o item aberto cuja linha ou símbolo se moveu, sem mudar título nem escopo. Depois do
commit do conserto, escreva `RESOLVED by <hash>` no corpo de cada item que o incremento resolve
(regras em `templates/todo.pt-BR.md`), em commit posterior, para o hash já existir. A catraca
`todo-findings` não se move: os itens saem no chore pós-merge. Os Checks desta missão medem o
comportamento e não leem o `TODO.md`, então continuam valendo depois da retirada; por isso a receita
de fechamento de item do chapéu do planner não foi usada.

| Item do `TODO.md` (título exato) | Resolvido por |
|---|---|
| Fora do kit, o `review-suite` não deixa bloco de evidência, e o revisor roda a suíte de novo | I1 |
| Um comando do Claude Code durante o `review-suite` apaga a prova, e o verbo não avisa | I1 |
| O reaproveitamento da suíte na REVIEW nunca funcionou com o Codex | I1 |
| O ato `review` roda o `review-ci` antes da resposta dos bots, e a disposição dela refaz a suíte | I1 |
| O recibo do plano recusa um checkpoint que só ganhou uma linha em branco antes do `F<n>` | I2 |
| O tempo máximo de um turno do Codex é fixo no código, e o config não o muda | I2 |
| A QA é reaberta pelo registro que ela mesma, a REVIEW ou a DOCS escreve | I5 |

### I1 — A REVIEW lê o aviso simples, o mecanismo antigo sai e o ato `review` espera os bots

**O quê:** (a) a `green_suite_note` responde também a `REVIEW`; (b) saem do `bin/sdd` as globais
`_REVIEW_SUITE_*`, a captura dentro do `run_check_cmd`, o acréscimo ao prompt da REVIEW, os três
`review_suite_capture=1` (linhas 11542, 12317 e 15589, o último na linha `local` da própria
`review_suite_produce`), os subcomandos `_review-suite-context`, `-observe` e `-use` e as
funções `review_suite_context`, `_snapshot`, `_observe`, `_offer` e `_use`; (c) a
`review_suite_produce` perde a condição `PROJECT_NAME`/`TEST_CMD`, conserva a guarda do
`git check-ignore` e termina imprimindo `green_suite_note REVIEW` na stdout; sem diretório de logs
ignorado ela roda a suíte sem log, como hoje, e diz na stderr por que não saiu aviso; (d) o bloco de
medida do `agents/sdd-reviewer.md` deixa de ter o vetor `review_suite` e o ramo `_review-suite-use`,
e o chapéu deixa de citar o bloco `sdd:review-suite`. No lugar deles o bloco lê duas variáveis que
o revisor preenche com o commit e o log do aviso, `suite_note_head` e `suite_note_log`, vazias sem
aviso: com `suite_note_head` igual ao `HEAD` revisado e o `git status` do aviso sem saída, grava
`suite_source=reused` (o valor que o ramo da prova já gravava), registra na rodada a suíte do runner com o commit e o log, e não roda o
`TEST_CMD`; em qualquer outro caso roda a suíte e grava `executed`, como hoje. O aviso vem do boot
ou do worker;
(e) a prosa que descreve a prova muda para o aviso simples; (f) no ato `review`, a ordem passa a
ser: commit e push da rodada; pedir `@codex review` e esperar as revisões dos bots no head publicado; ler os
achados. Um conserto de código volta ao começo da rodada, sem `review-ci`. Uma disposição que vira commit também
move o head, e há dois casos, porque o `pr-ready` recusa todo commit posterior ao `reviewed_head`
que toque caminho fora da pasta da missão. O commit que muda só a pasta da missão (a rodada
reescrita, como o `c19feeaf` do #647) é empurrado, ganha o seu `@codex review` e a sua espera, e os
achados são lidos de novo, ainda sem `review-ci` (no #647 foi esse commit que comprou a segunda
suíte da rodada). O que toca qualquer caminho fora dela (o `TODO.md`, a catraca
`tests/health-baseline.txt`, o diário da campanha no branch do PR) volta ao começo da rodada, como
um conserto de código, também sem `review-ci`: a rodada nova lê o head que já o carrega. Com tudo disposto, `review-findings --resolve`
e a espera da resposta dos bots. Só então, com o head parado (o recibo do Codex está nesse head e
nenhum achado espera disposição), o `review-ci`, uma vez, no head que vai ser mergeado. Depois
dele nada é empurrado: o `pr-ready` lê o recibo do Codex e o `local/ci` no mesmo head.
**Onde:** fase EXEC — `bin/sdd`, `bin/sdd-worker` (linha de uso), `agents/sdd-reviewer.md` e o
espelho por `./bin/sdd install --force`, `commands/sdd-worker.md`, `docs/worker.md`,
`docs/pipeline.md`, `README.md`, `templates/review.md`, `docs/adr/0029-selective-review-check-replay.md`
(só a linha `- **Amended by**: [0038](0038-the-gate-suite-answers-review-and-checks.md) …` no
cabeçalho, no molde da linha 9 da ADR 0023), `tests/check-autonomy.sh`,
`tests/check-codex-runner.sh`, `tests/check-worker.sh`, `tests/check-mutation.sh`, `TODO.md` e
`docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/proposta-anatomia-do-agente.md` (seção
`## I1`, com o parágrafo novo do § 3 da rule no lugar do que começa em "O boot da REVIEW pode
carregar"). Caminho protegido: `.claude/rules/anatomia-do-agente.md`, aplicado no PR pelo worker ou
pelo dono.
**Como (TDD):** primeiro as sondas, vermelhas. No `tests/check-autonomy.sh`, a asserção da linha
7961 vira uma comparação só, com o rótulo `the REVIEW session reads the green suite note too`: a
REVIEW recebe `1 1 log` e a DOCS continua com `0 0 no-log`, no mesmo `assert_eq`. Ao lado, o censo
`the runner carries no REVIEW suite evidence mechanism`: zero ocorrências de
`review_suite_(context|snapshot|observe|offer|use)`, `_review-suite-(context|observe|use)`,
`_REVIEW_SUITE_` e `review_suite_capture` no `bin/sdd`, com um controle que prova que o `grep` acha
a `review_suite_produce`. O mesmo rótulo cobre o chapéu: zero ocorrências de `review_suite`,
`_review-suite-use` e `sdd:review-suite` em `agents/sdd-reviewer.md` (hoje 5), com o controle de que
o `grep` acha ali o marcador `sdd:review-measurement`. Com o chapéu intocado o rótulo não sai, e a
célula do Check fica vermelha. No `tests/check-worker.sh`,
`worker review-suite prints the green suite note in any repo`: num alvo de fixture que não é o `sdd_agents` e cujo `TEST_CMD` não é
`tests/run-all.sh`, a stdout do verbo traz o aviso com o `HEAD` e um log que existe; e
`command: the review act waits for the bots before review-ci`, lida da seção `### \`review\`` do
comando: quatro frases, cada uma numa linha só de markdown, e a ordem delas pelo número da linha
dentro da seção. A primeira manda pedir `@codex review` logo depois do push da rodada; a segunda
diz que o commit de disposição que muda só a pasta da missão (a frase diz "only the mission
folder") é empurrado e ganha o seu `@codex review` antes do `review-ci`; a terceira diz que a
disposição que toca qualquer caminho fora da pasta da missão volta ao começo da rodada, como um
conserto de código; a quarta manda rodar o `review-ci` uma vez, no head que vai ser mergeado,
depois do recibo do Codex, e vem depois das outras três. O mesmo texto vai a `docs/worker.md`.
As sondas que afirmavam o bloco `sdd:review-suite` saem ou passam a
afirmar o aviso. A `review_suite_checkout_drift` (linhas 2551 a 2584) vira o mundo dos dois lados do
bloco de medida, tirado de `agents/sdd-reviewer.md` e rodado com `eval` como hoje: com
`suite_note_head` igual ao `HEAD` revisado e a árvore limpa, o `TEST_CMD` da fixture não roda (a
testemunha que ele deixa não aparece) e `suite_source` sai `reused`, com `suite_rc` 0; com as duas
variáveis vazias, roda uma vez e sai `executed`; e dois controles rodam a suíte: aviso de outro
commit e árvore suja. Esses lados rodam a
suíte da fixture de verdade, então a função roda num subshell com um `GHFX` próprio
(`export GHFX="$BOX/ghfx/review-measurement"`, com o `mkdir -p`) e zera `$GHFX/events` antes de
cada lado, no molde da `review_suite_equivalent_paths` (linhas 2721 a 2727). Com o `GHFX` da
`exact_review_integration` (linha 2595), cada suíte acrescentaria uma linha ao arquivo que a linha
2684 exige igual ao commit revisado. A testemunha de cada lado é esse arquivo: vazio quando o aviso
vale, uma linha com o `HEAD` nos outros três. Os três mundos de desvio de hoje (modo, bytes, insumo) saem com a identidade
que mediam: são mudanças que o `git status` não mostra, e o aviso simples não as vê (limite da
decisão 4, escrito na ADR 0038). O rótulo que afirmava a prova antiga sai com eles:
`worker rejects suite proof after checkout mode or byte drift`. O mundo novo responde por um rótulo
próprio, que não está na célula do Check e é cobrado pela suíte do `gate_EXEC`:
`reviewer measurement runs the suite unless the green suite note names the reviewed head`.
No `tests/check-codex-runner.sh` sai o laço dos nove mundos da linha 632 com o que
só ele usa, e o trecho que executa o bloco de medida do revisor acompanha o bloco novo. O adaptador falso desse
sensor deixa de ler o bloco `sdd:review-suite` e de montar o vetor: preenche as duas variáveis
com o commit e o log do aviso que vem no prompt. Mutantes: o
`mut_BOOT_green_suite_every_phase` passa a casar a linha nova do `case`, e entram
`mut_BOOT_green_suite_review_dropped` (a REVIEW sai do `case`) e
`mut_RUN_review_suite_note_dropped` (a `review_suite_produce` deixa de imprimir o aviso). Os três
itens do `TODO.md` ancorados em `review_suite_observe`, `review_suite_context` e na linha 15540
passam a apontar para a `review_suite_produce`. O incremento tira cerca de 25 linhas do `bin/sdd`
antes da linha 6700 e cerca de 135 no fim: toda âncora de item aberto acima da linha 1092 sai do
alvo e é reancorada no mesmo commit. No parágrafo reescrito de `commands/sdd-worker.md`, conserve as
frases `Fix what the round finds` e `wait for its receipt`, que são símbolo de outros itens abertos,
ou reancore esses itens.
**Check:** a célula I1 do `checkpoint.md` → `1 1 1 1 1`. Antes, no HEAD: `0 0 0 0`, vermelho (`tests/check-checkpoint.sh --red`, 2026-12-24).
**Sensor durável:** as quatro sondas da célula e o mundo dos dois lados do bloco de medida, que rodam
na suíte, e os três mutantes no catálogo.
**Reversível por:** `git revert` dos commits do incremento. Um chapéu antigo ainda instalado num
alvo chama o `_review-suite-use`, que deixa de existir: o runner responde `unknown command` com rc
diferente de zero, e o bloco antigo cai no ramo que roda a suíte inteira.

### I2 — Recibo do plano e teto do turno do Codex

**O quê:** (a) o `verify` do `bin/sdd-plan-readback.py` (a ação `check`, que o `gate_PLAN` chama)
aceita, para cada impressão digital que hoje aceita (a normal, a `legacy` e a `--ticket-assigned`),
também a variante em que o `normalized_checkpoint` descarta as linhas em branco que vêm logo antes
de uma linha `F<n>` ou `R<n>` descartada. A impressão principal, a do `snapshot` e do `record`, não
muda: todo recibo já gravado continua valendo, e nenhum checkpoint aceito hoje deixa de ser. Limite
declarado no comentário do `verify`: o caso misto (uma `F1` colada no título seguinte, depois de
uma linha em branco que já existia, e uma `F2` depois de uma linha em branco nova, no mesmo
arquivo) não bate com nenhuma das duas variantes e é recusado. Falha fechado; o remédio é tirar a
linha em branco nova ou gravar o recibo de novo. (b) a
chave `CODEX_MAX_TURN_SECONDS` no `.sdd/config.sh`, default 3600, inteiro de 1 a 14400, validada no
`load_config` ao lado do `CODEX_TEST_LOOPBACK` (antes da conferência do `PROJECT_NAME`), com um
`die` que nomeia a chave. **Contrato: vale só o arquivo.** A chave leva o `unset` antes do
`source`, como o `CODEX_TEST_LOOPBACK`, e a variável de mesmo nome no ambiente é ignorada: subir o
teto pede um diff com autor no config rastreado. O ambiente só baixa. O `run_phase` entrega o valor
ao adaptador por argumento, `--max-turn-seconds <n>`, na linha que monta o comando; o
`bin/sdd-codex` usa a flag como teto (3600 sem ela, 14400 no máximo) e continua lendo
`SDD_CODEX_MAX_TURN_SECONDS`, que vale de 1 até o teto em vigor e é recusada acima dele, como hoje.
A expressão da linha 60 (`[1-9][0-9]{0,3}`) só casa até quatro dígitos e recusaria 14400: ela
muda para admitir cinco (`[1-9][0-9]{0,4}`), na flag e na variável, e quem decide a faixa é a
comparação numérica com o teto em vigor.
Sem a flag nada muda: o PLAN do Codex (`bin/sdd-plan-codex`), o `--preflight` e a sonda do sandbox
ficam em 3600, e a frase de `docs/worker.md` diz isso.
**Onde:** fase EXEC — `bin/sdd-plan-readback.py`, `bin/sdd` (`load_config` e a linha do
adaptador em `run_phase`), `bin/sdd-codex` (o `argparse`, `MAX_TURN_SECONDS`, a `turn_timeout` e as
duas chamadas dela), `config/schema.md`,
`config/starter.conf`, `docs/worker.md` (linhas 73 e 74), `tests/check-codex-runner.sh`,
`tests/check-codex-adapter.py` (o teste do prazo), `tests/test_planner_contract.py` se algum teste
afirmar a forma antiga, `tests/check-mutation.sh`, `TODO.md` e a seção `## I2` da proposta da rule
(§ 6, "O caminho Codex da campanha").
**Como (TDD):** dois `assert` novos no `tests/check-codex-runner.sh`, postos antes do bloco dos
testes Python.
`plan readback ignores a blank line before fix rows`: numa pasta de plano de fixture com recibo
gravado (`snapshot`, e depois `record <pasta> <fingerprint>` com `APTO` e uma linha de prova na
stdin; a missão da fixture precisa de `plan_readback: v1` no frontmatter e da seção
`## Gate PLAN-AUTO` com uma linha `| c |`), `python3 -B bin/sdd-plan-readback.py check <pasta>`
sai 0 depois de acrescentar uma linha em branco e uma linha `| F1 | … |` no fim do
`checkpoint.md`. Três controles no mesmo `assert`: uma `F1` posta depois de uma linha em branco que
já existia e colada no título seguinte continua aceita (vale hoje e não pode deixar de valer); uma
linha em branco acrescentada sem linha de conserto depois é recusada; e uma célula de Check de um
`I<n>` editada é recusada. O `normalized_checkpoint` sem o parâmetro novo fica como está, então a
impressão do `snapshot` não muda. `Codex turn limit follows CODEX_MAX_TURN_SECONDS` mede o que o
runner entrega ao adaptador, lido dos argumentos que o adaptador falso grava em `$FIX/provider`:
com a chave em 7200 no config da fixture, `--max-turn-seconds 7200`; sem a chave, 3600; com
`CODEX_MAX_TURN_SECONDS=7200` só no ambiente e nada no arquivo, 3600 (o controle do `unset`); e
`0`, `14401` e `abc` no arquivo fazem o runner morrer nomeando a chave. O argumento novo aparece em
toda asserção que casa a linha de argumentos inteira (a da linha 309): ajuste-as no mesmo commit.
O valor que chega ao `timeout` de verdade é do adaptador e se mede no
`tests/check-codex-adapter.py`, que o sensor já roda no fim: um `timeout` falso na pasta temporária
que já vai na frente do `PATH` grava os argumentos e executa o resto. Com a flag em 7200 o
`timeout` recebe 7200; sem a flag, 3600; com a flag em 7200 e 600 no ambiente, 600; 9000 no
ambiente com a flag em 7200 é recusado; a flag `0` ou `14401` é recusada; com a flag em 14400 o
`timeout` recebe 14400, e com 14400 também no ambiente, 14400 (o caso de cinco dígitos, que a
expressão de hoje recusa); e 14401 no ambiente com a flag em 14400 é recusado. Mutante:
`mut_RUN_codex_turn_limit_unpassed` (o runner deixa de passar o valor).
**Check:** a célula I2 → `1 1 1`. Antes, no HEAD: `0 0`, vermelho (`tests/check-checkpoint.sh --red`, 2026-12-24).
**Sensor durável:** os dois `assert` e os testes do adaptador, na suíte, e o mutante.
**Reversível por:** `git revert`; a chave ausente volta ao default de 3600.

### I3 — Os Checks leem a suíte verde do gate

**O quê:** (a) o `run_check_cmd` grava o commit em `<log>.head` na mesma condição em que arma o
`GREEN_SUITE_HEAD`; (b) `tests/check-checkpoint.sh --green` aceita `--suite-log <log>` como último
par de argumentos, depois de qualquer forma de hoje, e aplica a regra do item 3 da arquitetura; o
nome do passo de cada sensor sai do `tests/run-all.sh` da raiz do checkpoint, pela linha
`run "<nome>" "$ROOT/tests/check-S.sh"`, e o commit e a árvore são os dessa raiz; o cabeçalho é
lido pela linha inteira, com os escapes, como o `killer_of` do catálogo já faz, e o trecho de um
sensor só vale quando a primeira linha nessa forma depois do cabeçalho dele é o cabeçalho do passo
seguinte (a próxima ocorrência de `run "<nome>"` no arquivo, que é a ordem do `--list`) e esse
também aparece uma vez só no log; para o último passo escrito, quando nenhuma linha nessa forma vem
antes da linha final `suite green`. Sem isso um `▸` impresso pelo próprio sensor cortaria o trecho,
e um Check de ausência (`grep -c` → `0`) passaria sobre a metade que sobrou; a saída diz,
no formato da linha `one run of … answers …`, quais itens a suíte respondeu e de qual commit. A
regra não mora na `red_beside`, que só é chamada no repositório do kit ou com `SDD_TEST_JOBS` posto
e diferente de 1 e ainda volta cedo em três linhas: é uma passada própria do `red_one`, antes dessa
chamada, e vale em todo repositório e com qualquer `SDD_TEST_JOBS`, inclusive 1, porque ler o log
não roda nada lado a lado. Ela entrega a resposta das linhas que o log responde com o esperado nos
vetores `BESIDE_OUT` e `BESIDE_RC`, que o laço já lê, e marca cada uma; a `red_beside` e o laço
deixam essas linhas como estão, e a linha que o log não responde, ou cuja resposta não bate, roda
como hoje. As condições do commit (o recibo nomeia o `HEAD`, a árvore está limpa, o log
termina em `suite green`) são conferidas uma vez, no começo da passada, antes de qualquer Check
desta chamada rodar: o log responde pelo commit como a suíte o mediu. Um Check que rode depois, no
laço, e suje a árvore não desfaz o que o log já respondeu; só as linhas que rodam de verdade
depois dele veem a árvore que ele deixou, como hoje. É limite declarado no cabeçalho do sensor. No replay da REVIEW (`--review <missão>`), a linha respondida pelo log sai no registro
`sdd:check-evidence` com a decisão `suite` e o motivo nomeando o commit e o log, nunca `executed`:
nada rodou nessa chamada. A `review_record` não responde nada para uma decisão que não conhece,
então a rodada seguinte não reaproveita esse registro: lê o log de novo ou roda. Uma linha que a
rodada anterior já responde continua `reused`; (c) no
bloco de medida do chapéu do revisor, o `check_command` ganha `--suite-log "$suite_note_log"`
quando a variável do I1 não está vazia (quem confere o recibo é o sensor, não o chapéu);
o chapéu da QA, quando o boot traz o aviso e os Checks a confirmar estão na forma mesclada, mede com `"$kit/tests/check-checkpoint.sh" --green <checkpoint>
--suite-log <log>` e, fora disso, roda o Check de regressão como hoje; os dois escrevem `R<n>` e
`F<n>` na forma mesclada; o chapéu do revisor e o `templates/review.md` passam a dizer os três
estados de um Check na rodada: rodou, foi reaproveitado de uma rodada, ou foi respondido pela suíte
do gate, com o commit e o log;
o chapéu do planner e o `templates/checkpoint.md` dizem que é essa a forma que a suíte responde. Limite declarado no cabeçalho do sensor: só responde onde os Checks rodam
`bash tests/check-S.sh` e a suíte é um `tests/run-all.sh` com um cabeçalho por passo, que hoje é o
kit; num alvo sem essa forma tudo roda de verdade.
**Onde:** fase EXEC — `bin/sdd` (uma linha no `run_check_cmd`), `tests/check-checkpoint.sh`,
`agents/sdd-reviewer.md`, `agents/sdd-qa.md`, `agents/sdd-planner.md` (e `./bin/sdd install
--force`), `templates/checkpoint.md`, `templates/review.md` (a frase da
linha 31, sem asserção nova), `docs/pipeline.md` (o parágrafo do replay de Checks),
`tests/check-autonomy.sh`, `tests/check-hat.sh`, `tests/check-templates.sh`,
`tests/check-mutation.sh`, `TODO.md` se alguma âncora se mover, e a seção `## I3` da proposta da
rule (§ 4).
**Como (TDD):** no selftest do `tests/check-checkpoint.sh`, um grupo de sondas que só imprime a
linha `rule: --green --suite-log answers a merged-output sensor from the green suite of this commit`
quando todas passam (e o `RULE_FLOOR` e o `PROBE_FLOOR` sobem com elas). O mundo: um repositório de
fixture com um `tests/run-all.sh` de dois passos simples, sensores que deixam uma testemunha
quando rodam, um log com os cabeçalhos e a linha final nos escapes ANSI de verdade, e o recibo. Verde: o
Check sai certo e a testemunha não existe (sonda `notran`). Cada controle roda o sensor de verdade
(sonda `ran`): recibo de outro commit, sem recibo, árvore suja, log sem `suite green` no fim, sensor
fora da forma de passo simples, cabeçalho duas vezes no log, Check na forma `$(bash S)` sem `2>&1`,
trecho do log cuja resposta não bate com o esperado, cabeçalho do passo seguinte duas vezes no log,
e um sensor que imprime no meio da própria saída uma linha na forma de cabeçalho, com um Check de
ausência (`grep -c` → `0`) sobre uma linha que ele imprime depois dela: o sensor roda e o Check sai
vermelho, onde o trecho cortado daria zero. O mundo verde responde pelos dois passos: o primeiro
fechado pelo cabeçalho do segundo, o último pela linha final. O mundo verde roda quatro vezes, e o log
responde nas quatro: sem `SDD_TEST_JOBS` (o repositório de fixture não passa pela `red_beside`),
com `SDD_TEST_JOBS=1` (é como todo passo roda dentro da suíte), com `SDD_TEST_JOBS=3`, e com um
checkpoint de uma linha só. Com `--review`, o registro da linha respondida traz
`"decision":"suite"` e nenhum `executed`, e uma segunda rodada sobre esse relatório não a dá
como `reused`. No `tests/check-autonomy.sh`, um mundo `green_note`: `a green suite leaves its commit beside its log`
— o arquivo `<log>.head` do log que o aviso nomeia contém o `HEAD`; com suíte vermelha ou árvore
suja antes dela, nenhum `.head` novo aparece. No `tests/check-hat.sh`:
`hat: the planner, the reviewer and the QA write Checks in the form the suite log answers`, lida por
seção de cada chapéu; a do revisor lê também a frase dos três estados.
No `tests/check-templates.sh`:
`check checkpoint.md '<regex>' 'the merged-output Check form is the one the suite log answers'`. Mutante: `mut_RUN_green_suite_receipt_dropped`; o
`mut_BOOT_green_suite_red_counts` tem de continuar aplicando e passar a ser pego também pela sonda
do recibo.
**Check:** a célula I3 → `1 1 1 1 1`. Antes, no HEAD: `0 0 0 0`, vermelho (`tests/check-checkpoint.sh --red`, 2026-12-24).
**Sensor durável:** o grupo de sondas do selftest, a sonda do recibo, as duas de prosa e o mutante.
O `check-checkpoint.sh` mede markdown e o catálogo não o alcança: a passada de sabotagem do grupo
novo (afrouxar cada condição e exigir o selftest vermelho) é parte do incremento.
**Reversível por:** `git revert`; sem `--suite-log` o sensor se comporta como hoje, e um `.head`
órfão em `.sdd/logs/` é ignorado pelo git.

### I4 — Aviso de mesmo lugar e prova geradora do leitor da DOCS

**O quê:** (a) uma função definida perto do fim do `bin/sdd`, ao lado da `review_suite_produce`
(ali ela não desloca a âncora de nenhum item aberto), chamada no `boot_prompt` logo depois da
`green_suite_note`, na mesma linha 4417 (em linha própria, o prompt sem aviso ganharia uma linha
vazia), que só responde a `REVIEW`, `QA` e `QA:*`: para cada linha `F<n>` ou `R<n>`
feita com commit que existe, lê `git show -U0 --format=` fora da pasta da missão, de `*.md` e de arquivo de teste
(`tests/`, `__tests__/`, `e2e/`, `*.test.*`, `*.spec.*`, `test_*.py`), junta os ids por par arquivo
e cabeçalho de hunk, e imprime até cinco lugares com dois ou mais ids, cada um com os ids, do mais
tocado ao menos. O texto diz que o nome vem do cabeçalho de hunk e é aproximado, e pede que, antes
de abrir outro item ali, o relatório diga que classe os consertos anteriores têm em comum e que
estado falta. Sem lugar repetido, o prompt fica byte a byte igual ao de antes. É aviso: nenhum gate
o lê. (b) `.gitattributes` na raiz do kit: `diff=bash` para `*.sh`, `bin/sdd`, `bin/sdd-worker` e
`bin/sdd-link-agents`; `diff=python` para `*.py`, `bin/sdd-codex`, `bin/sdd-plan-codex` e
`bin/sdd-worker-ahead` (medido pelo shebang de cada um). A `sandbox()` do
`tests/check-mutation.sh` passa a copiar o `.gitattributes`, numa linha ao lado da do `.gitignore`:
a cópia do catálogo não é repositório git e não leva o arquivo, e sem ele a sonda deixaria o
controle vermelho (`HARNESS-BROKEN`) no `--only` e no `sdd health`.
(c) `tests/check-docs-checklist.py`, em inglês, portado do `insumo-gerador-l8a.py` desta pasta, com semente fixa e 2 500 documentos; o
`tests/check-gates.sh` o chama, com `python3 -B`, junto das sondas da checklist da DOCS. O porte
cria a pasta de trabalho fora do repositório (`tempfile.TemporaryDirectory()`, sem `dir=`) e a
apaga ao sair: o insumo a cria ao lado do próprio arquivo e não a apaga, o que sujaria `tests/` no
meio da suíte e derrubaria os sensores que comparam a árvore. Sob `SDD_MUTANT` a prova não
roda: o catálogo só lê o rc, e a prova rodaria uma vez por mutante que passa pelo
`check-gates.sh`; o limite fica declarado no comentário da chamada. (d) o crédito no `README.md`,
numa linha só da tabela "Skills and tools the kit uses": `markdown-it-py`, de Chris Sewell
(Executable Books Project), MIT, `https://github.com/executablebooks/markdown-it-py`, como o leitor de referência
opcional da prova; confira autor e licença em `/usr/share/doc/python3-markdown-it/copyright`.
**Onde:** fase EXEC — `bin/sdd`, `.gitattributes`, `tests/check-docs-checklist.py`,
`tests/check-gates.sh`, `tests/check-autonomy.sh`, `tests/check-mutation.sh` (os dois mutantes novos,
os três padrões da linha 4417 e a `sandbox()`), `README.md`,
`docs/pipeline.md` (uma frase sobre o aviso, no trecho do boot), `TODO.md` se alguma âncora se
mover, e a seção `## I4` da proposta da rule (§ 3).
**Como (TDD):** no `tests/check-autonomy.sh`, um mundo de fixture com `.gitattributes` e um arquivo
de shell de duas funções: dois commits de conserto na mesma função e um terceiro em outra. A sonda
`REVIEW and QA are told the places two or more fix items touched` compara de uma vez: o boot da
REVIEW e o da QA nomeiam o arquivo, a função e os dois ids; a função tocada uma vez não aparece; um
arquivo de teste e um `.md` tocados por dois consertos não aparecem; o boot da EXEC e o da DOCS não
trazem o aviso; e, sem linha de conserto, o prompt é igual ao de antes. A sonda
`the kit names bash and python functions in its hunk headers` mede num repositório temporário,
nunca no kit: `git init` numa pasta do `mktemp`, o `.gitattributes` copiado de
`$ROOT/.gitattributes`, e dois arquivos de fixture nos caminhos `bin/sdd` (shell, duas funções) e
`bin/sdd-codex` (Python, duas funções), com dois commits.
Lá dentro `git check-attr diff` responde `bash` e `python`, e o cabeçalho de hunk do
`git diff` de cada arquivo nomeia a função mexida. Assim ela lê o arquivo de verdade do kit e roda
igual na cópia do catálogo. No `tests/check-gates.sh`: com `markdown_it` instalado,
`generated DOCS checklists let no pending row through` só sai se nenhum pendente escapou, se o número de
documentos que o leitor de referência aceitou passou de um piso escrito no arquivo, e se o controle
viu ao menos um escape rodando o gerador contra uma cópia do `bin/sdd`, posta na mesma pasta temporária,
com o leitor afrouxado por uma linha de `sed` (com menos documentos, o bastante para o escape
aparecer sempre; anote o número nas notas). As recusas a mais saem numa linha de informação, fora da linha `ok`. Sem `markdown_it`,
a sonda imprime `  skip  …` e a suíte segue verde. Mutantes: `mut_BOOT_fix_places_dropped` (a
chamada some do boot) e `mut_BOOT_fix_places_single_counts` (um id só já conta). A chamada nova
muda a linha 4417, que é a âncora inteira de três mutantes (`mut_BOOT_reason_dropped`,
`mut_BOOT_green_suite_dropped` e `mut_RUN_boot_leftovers_unsaid`, linhas 916, 921 e 7370 do
`tests/check-mutation.sh`): o padrão `sed` dos três é atualizado no mesmo commit, cada um
conservando a chamada nova e sabotando só o que sabotava, e
`bash tests/check-mutation.sh --anchors` tem de sair verde. Com a sonda do `.gitattributes` pronta,
rode uma vez
`bash tests/check-mutation.sh --only <slug de mut_BOOT_fix_places_dropped> tests/check-autonomy.sh`:
o controle tem de sair verde na cópia do catálogo, e o mutante, pego.
**Check:** a célula I4 → `1 1 1 1 1`. Antes, no HEAD: `0 0 0 0`, vermelho (`tests/check-checkpoint.sh --red`, 2026-12-24).
**Sensor durável:** as três sondas e os dois mutantes. A prova geradora custa cerca de 2 s e 11 s de
CPU por suíte.
**Reversível por:** `git revert`; o `.gitattributes` só muda o texto do cabeçalho de hunk.

### I5 — A QA não reabre pelo próprio registro

**O quê:** a comparação da `qa_review_ahead_of` deixa de olhar, além da pasta da missão, uma lista
escrita positivamente e num lugar só: `$TODO_FILE`, `tests/health-baseline.txt`, `README.md`,
`CONTEXT.md`, `KAIZEN_LOG.md` (pathspec `literal`) e `docs/*.md` do primeiro nível (pathspec
`glob`). Todo outro caminho continua reabrindo a QA, inclusive um caminho novo.
**Onde:** fase EXEC — `bin/sdd` (`qa_review_ahead_of`; o `scope` vira uma lista, e a marca de
primeira volta do laço deixa de ser o `[ -z "$scope" ]`), `tests/check-gates.sh`,
`tests/check-mutation.sh`, `docs/pipeline.md` (o parágrafo que começa em "The QA closer records the
assessed commit", linha 481), `TODO.md` e a seção
`## I5` da proposta da rule (§ 4, a frase "Um `R<n>` concluído reabre a QA quando a árvore muda
fora da pasta de handoff").
**Como (TDD):** leia primeiro o bloco das linhas 2280 a 2366 do `tests/check-gates.sh`. Duas
sondas novas, vermelhas antes: `QA revalidation ignores the records written after its verdict` —
depois do veredito, um `R<n>` feito seguido de commits que só tocam os seis caminhos da lista deixa
o gate da QA verde; e `QA revalidation still follows docs subfolders, agents and code` — a mesma
fixture com mais um commit, uma vez em `docs/adr/x.md`, uma em `agents/x.md`, uma num arquivo de
código e uma em `CHANGELOG.md`, reabre a QA em cada uma das quatro, com o motivo `was not
revalidated after R<n>`. As duas sondas de hoje (`follows the reviewed tree`, `compares the full
candidate`) continuam verdes. Mutantes: `mut_QA_review_records_reopen` (a lista some) e
`mut_QA_review_docs_subtree_ignored` (o `glob` vira `docs/**`).
**Check:** a célula I5 → `1 1 1`. Antes, no HEAD: `0 0`, vermelho (`tests/check-checkpoint.sh --red`, 2026-12-24).
**Sensor durável:** as duas sondas e os dois mutantes.
**Reversível por:** `git revert` do incremento, sozinho: a QA volta a comparar a árvore inteira.

Para um destino protegido em `.claude/`, registre o caminho e quem pode aplicar a proposta no PR.
No EXEC, registre o texto proposto em um arquivo da missão e use esse arquivo no Check.
A DOCS leva o texto proposto a `45-docs.md` para publicação no PR.

**Não-feitos, e para onde foram:** o vigia de silêncio e a regra de entrada do `TODO.md` (entradas
propostas abaixo); o reúso da suíte entre o commit do código e o da rodada (medida: 443 s por
corrida, três corridas no PR #647); o reúso na EXEC; `--review` e `--verified-inputs`; o L9b.

**Entradas propostas para o `TODO.md`** (o relay registra, move a catraca e espelha):

- **Uma sessão calada só é vista quando o teto de duração a mata** — `bin/sdd-codex:54`
  (`turn_timeout`) — o lote L9a previa encerrar a sessão depois de 30 min sem evento. Medido no
  ledger: em 551 sessões do Codex o maior silêncio foi de 6,5 min, e as 12 mortas pelo relógio
  tinham registro 0 s antes do corte. Ficou só o teto configurável (`CODEX_MAX_TURN_SECONDS`).
  Direção: reabrir só se uma sessão calada de verdade aparecer no ledger — found by `sdd-planner`
  na missão `20261224-l9a-menos-voltas-e-menos-espera` (2026-12-24)
- **A regra de entrada do `TODO.md` ficou pela metade nos chapéus** — `agents/sdd-executor.md:176`
  (`TODO_FILE`) — sete lugares ainda mandam registrar todo achado fora de escopo: executor § 4,
  QA § 7, revisor, DOCS, planner § 2, kaizen § 5 e o `commands/sdd-plan.md`. Nada diz onde a missão
  seguinte procura a primeira ocorrência de um achado visto uma vez, e a QA e o revisor só escrevem
  na pasta da missão. Apontado pelo CodeRabbit no PR #647. Direção: lote L8g, com a rota das notas
  da campanha — found by `sdd-planner` na missão `20261224-l9a-menos-voltas-e-menos-espera`
  (2026-12-24)

## Riscos e não-feitos

| Risco | Probabilidade | Mitigação | Vínculo |
|---|---|---|---|
| Com a REVIEW no aviso, uma fase que não roda suíte passa a recebê-lo | baixa | a sonda compara a REVIEW e a DOCS na mesma asserção: a DOCS continua sem aviso | I1 |
| Sobra no runner um pedaço do mecanismo antigo que ainda grava ou lê a prova | média | censo de zero ocorrências dos nomes apagados, com controle de que o grep acha o nome que fica | I1 |
| O chapéu do revisor fica com o mecanismo antigo e o Check sai verde | média | o censo do mesmo rótulo cobre o chapéu, com controle de que o grep acha o marcador do bloco de medida | I1 |
| Uma disposição vira commit depois do `review-ci` e compra outra suíte, ou toca caminho fora da pasta da missão depois da rodada e o `pr-ready` recusa o merge | média | a sonda do comando lê, antes da frase do `review-ci`, a frase da disposição só na pasta da missão e a da que toca caminho fora dela | I1 |
| O recibo do plano passa a aceitar uma mudança de verdade, ou recusa um checkpoint que vale hoje | baixa | o mesmo `assert` exige a recusa de uma linha em branco sem conserto depois e de um Check editado, e o aceite da linha de conserto colada no título seguinte | I2 |
| O teto do Codex aceita valor fora da faixa, não chega ao adaptador ou sobe pelo ambiente | média | a sonda mede o argumento entregue ao adaptador, o valor do ambiente ignorado e as três recusas que nomeiam a chave; o teste do adaptador mede o `timeout` | I2 |
| O log da suíte responde verde a um Check que rodaria vermelho | média | a regra só sai com os dez controles rodando o sensor de verdade, o do Check de ausência cortado por um cabeçalho do próprio sensor incluído, e resposta que não bate roda de novo | I3 |
| O recibo é gravado para suíte vermelha ou sobre árvore suja | baixa | a sonda do recibo exige nenhum `.head` novo nos dois casos | I3 |
| Um Check respondido pelo log sai como executado, ou a regra só roda dentro da `red_beside` | média | a regra só sai com o mundo verde respondido nos quatro caminhos e com a decisão `suite` no registro, que a rodada seguinte não reaproveita | I3 |
| A prova geradora reprova a suíte por erro do oráculo, ou passa sem medir nada | média | a linha `ok` exige zero escapes, o piso de documentos aceitos e o controle sabotado com escape | I4 |
| A sonda do `.gitattributes` deixa vermelho o controle do catálogo de mutação | média | a sonda mede num repositório temporário, com a cópia do arquivo que a cópia do catálogo passa a levar | I4 |
| A lista da QA deixa passar código novo sem reteste | média | a sonda reabre a QA para subpasta de `docs/`, `agents/`, código e `CHANGELOG.md` | I5 |

## Verificação end-to-end

Com os cinco incrementos `done`, na raiz do worktree:

1. `bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md` → cada Check imprime o esperado.
2. `bash tests/run-all.sh` → a última linha é `suite green`; `bash tests/check-mutation.sh --anchors` → verde.
3. `bash tests/check-todo.sh --check TODO.md` → verde, com todas as âncoras no alvo; `bash tests/check-todo.sh --resolved TODO.md` → os sete títulos da tabela acima.
4. O censo do I1, à mão: `grep -cE 'review_suite_(context|snapshot|observe|offer|use)|_REVIEW_SUITE_|review_suite_capture' bin/sdd` → `0`, e `grep -cE 'review_suite|_review-suite-use|sdd:review-suite' agents/sdd-reviewer.md` → `0`.

O que a QA percorre, por linha de comando (o kit não tem interface), sempre pelo `./bin/sdd` e
pelos `tests/` do worktree, e sem tocar o checkout principal:

- Numa pasta de rascunho fora do repositório, com `git init` e um `.sdd/config.sh` de uma linha, `CODEX_MAX_TURN_SECONDS=0`: `<worktree>/bin/sdd status --no-gates x` → `error:` nomeando a chave, rc 1. Com o arquivo sem a chave e `CODEX_MAX_TURN_SECONDS=0` só no ambiente, a saída é a mesma de sem a variável (`error: PROJECT_NAME is empty in …`): o ambiente não entra. É o contrato do I2, não um defeito: a variável no ambiente do worktree não mata nada.
- Numa cópia temporária desta pasta inteira, fora do repositório, com o `03-leitura-independente.md`: `python3 -B bin/sdd-plan-readback.py check <cópia>` → rc 0 de saída; rc 0 depois de acrescentar uma linha em branco e uma linha `| F1 | … |` no fim do `checkpoint.md`; rc 0 com a `F1` posta depois da linha em branco que já existia, colada no título seguinte; e rc diferente de 0 depois de editar uma célula de Check.
- Com a árvore limpa, `./bin/sdd boot 20261224-l9a-menos-voltas-e-menos-espera REVIEW`. O comando deriva a fase, então roda a suíte uma vez (é a única suíte que a QA desta missão roda). O prompt traz o aviso com o commit e o log, e `<log>.head` contém o `HEAD`. Se responder `CHECKOUT-BUSY`, registre e use as sondas do sensor como evidência, sem insistir.
- Com esse log, `time bash tests/check-checkpoint.sh --green docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/checkpoint.md --suite-log <log>`: cada Check imprime o esperado, a saída nomeia os itens que a suíte respondeu, e o tempo vai para o handoff.

O "antes" desse tempo é o `--green` sem o log, que a REVIEW desta missão roda de qualquer jeito (o
runner do PATH ainda não lhe dá o aviso): o revisor anota a duração na rodada. Os dois tempos são a
medida unitária da entrada do `KAIZEN_LOG.md`.

A medida de campo da seção Métrica do `00-missao.md` é da primeira missão que rodar sobre o kit
mergeado; a entrada do `KAIZEN_LOG.md` desta missão leva o antes (a volta do R8), as linhas que
saíram do `bin/sdd` e os dois tempos acima, e diz que o depois de campo está pendente.
