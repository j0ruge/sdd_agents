#!/usr/bin/env bash
# The operator's increment waits without a model session, then releases EXEC in order.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sdd-operator-increment-XXXXXX")" || exit 1
trap 'rm -rf -- "$WORK"' EXIT

sdd_fixture_plain_kit "$ROOT" "$WORK/fixture-kit" || exit 1
SDD="$WORK/fixture-kit/bin/sdd"
export SDD_STATE_DIR="$WORK/state" SDD_FIXTURE_LAUNCHES="$WORK/launches" PHASE_ENGINE=claude
export SDD_FIXTURE_PAGER="$WORK/pager"
export SDD_PHASE_PROGRESS=off
unset SDD_MCP_CONFIG SDD_DELEGATED_MISSION_CAP_USD SDD_DELEGATED_RUN_GRANT SDD_DELEGATED_CAMPAIGN_DIR
unset BUDGET_MISSION_USD ADR_CHECK

fails=0
pass() { printf '  ok    %s\n' "$1"; }
fail() {
  printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
  fails=$((fails + 1))
  [ -z "${SDD_MUTANT:-}" ] || exit 1
}
assert_eq() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "$2" "$3"; fi; }

mkdir -p "$WORK/path" "$WORK/repo" || exit 1
: > "$SDD_FIXTURE_LAUNCHES"
cat > "$WORK/path/claude" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
if [ "${1:-}" = --version ]; then printf 'fixture version\n'; exit 0; fi
m=docs/handoffs/20260101-operator-increment
checkpoint="$m/checkpoint.md"
id="$(awk -F '|' '$5 ~ /^ pending $/ && !seen { print $2; seen=1 }' "$checkpoint" | tr -d ' ')"
printf '%s\n' "$id" >> "$SDD_FIXTURE_LAUNCHES"
case "$id" in
  I1|I3)
    printf '%s\n' 'Fixture result' > "$m/record-$id.md"
    git add -- "$m/record-$id.md"
    git commit -qm "fixture: execute $id"
    sha="$(git rev-parse HEAD)"
    sed -i "/^| $id | /s/| pending | — |/| done | $sha |/" "$checkpoint"
    git add -- "$checkpoint"
    git commit -qm "fixture: mark $id done"
    ;;
esac
printf '%s\n' '{"type":"system","subtype":"init","tools":["Bash"],"mcp_servers":[]}' \
  '{"type":"result","subtype":"success","num_turns":1,"total_cost_usd":0.5}'
STUB
cat > "$WORK/path/gh" <<'STUB'
#!/usr/bin/env bash
[ "$*" = "auth status" ]
STUB
chmod +x "$WORK/path/claude" "$WORK/path/gh" || exit 1
export PATH="$WORK/path:$PATH"

cd -- "$WORK/repo" || exit 1
git init -qb main && git config user.name Fixture && git config user.email fixture@example.invalid \
  && git config commit.gpgsign false \
  && git commit --allow-empty -qm 'fixture: base' && git switch -qc fixture || exit 1
"$SDD" install > "$WORK/install.log" 2>&1 || { cat "$WORK/install.log"; exit 1; }
cat > .sdd/config.sh <<'CONFIG'
PROJECT_NAME="operator-increment-fixture"
DEFAULT_BRANCH="main"
HANDOFF_DIR="docs/handoffs"
JIRA_ENABLED=false
TEST_CMD=true
E2E_CMD=""
ON_ESCALATION_CMD='printf "%s\n" "$SDD_REASON" > "$SDD_FIXTURE_PAGER"'
CONFIG
MISSION=20260101-operator-increment
m="docs/handoffs/$MISSION"
mkdir -p "$m" || exit 1
cat > "$m/00-missao.md" <<'MISSION'
---
missao: 20260101-operator-increment
branch: fixture
aprovacao: auto
adr: none
---
# Fixture
MISSION
cat > "$m/01-plano.md" <<'PLAN'
# Fixture plan

I2 is normally a 45-minute benchmark. For the fixture the operator
runs a local printf once and checks the saved value.
PLAN
cat > "$m/checkpoint.md" <<'CHECKPOINT'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Record the earlier work about [operator] | printf '[operator]' → [operator] | pending | — |
| I2 | [operator] Run a fixture benchmark | true → 0 | pending | — |
| I3 | Record the next increment | true → 0 | pending | — |
CHECKPOINT
git add -A && git commit -qm 'fixture: approved mission' || exit 1
fixture_start="$(git rev-parse HEAD)" || exit 1

invoke() {
  RUN_RC=0
  timeout 25 "$SDD" "$@" > "$WORK/runner.log" 2>&1 || RUN_RC=$?
}

# Measure the CLI, the checkout and the harness as independent witnesses.
waits_for_operator() {
  local description="$1" id="$2" before count context
  shift 2
  before="$(git hash-object "$m/checkpoint.md")"
  count="$(wc -l < "$SDD_FIXTURE_LAUNCHES")"
  invoke "$@"
  context="$(cat "$WORK/runner.log")"
  if [ "$RUN_RC" = 3 ] && [ "$(wc -l < "$SDD_FIXTURE_LAUNCHES")" = "$count" ] &&
     [ "$(git hash-object "$m/checkpoint.md")" = "$before" ] &&
     grep -Fq "increment $id is waiting for the operator" <<< "$context" &&
     grep -Fq '01-plano.md' <<< "$context" && grep -Fq "sdd run $MISSION" <<< "$context"; then
    pass "$description"
  else
    fail "$description" "rc 3, no session, unchanged checkpoint and a remedy for $id" \
      "rc $RUN_RC, $(wc -l < "$SDD_FIXTURE_LAUNCHES") launches (before $count): $context"
  fi
}

invoke run "$MISSION" --max-phases 1
assert_eq "one run executes I1 and then waits at the operator" '3 I1' "$RUN_RC $(cat "$SDD_FIXTURE_LAUNCHES")"
assert_eq "the previous session publishes progress before the operator wait" '3 2 3' \
  "$(jq -rs '[.[] | select(.event == "session" and .phase == "EXEC")] | .[-1]
    | "\(.pending_before) \(.pending_after) \(.increments_total)"' "$SDD_STATE_DIR/autonomy-log.jsonl")"
# The reader excludes dirty and unversioned kits. Supply a comparable copy of the measured rows.
progress_state="$WORK/progress"
mkdir "$progress_state" &&
  jq -c '.kit_sha = (.kit_sha // "0000000") | .kit_dirty = false | .kit_rev_dirty = false' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" > "$progress_state/autonomy-log.jsonl" || exit 1
if autonomy="$(SDD_STATE_DIR="$progress_state" "$SDD" autonomy --by-mission 2>&1)" &&
   grep -qF '1 session(s) · 1 advanced · 0 churned · 0 idle' <<< "$autonomy"; then
  pass "autonomy classifies the completed increment as advanced"
else
  fail "autonomy classifies the completed increment as advanced" "one advanced EXEC session" "$autonomy"
fi
if jq -se '.[-1] | .event == "blocked" and .kind == "operator-increment" and .phase == "EXEC"
    and (.gate_why | startswith("increment I2 is waiting for the operator."))' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" >/dev/null; then
  pass "the run records the operator wait as the last escalation"
else
  fail "the run records the operator wait as the last escalation" "blocked EXEC for operator-increment I2" \
    "no matching last row in the fixture ledger"
fi
i1="$(awk -F '|' '$2 ~ /^ I1 $/ && $5 ~ /^ done $/ {print $6}' "$m/checkpoint.md" | tr -d ' ')"
if [ -n "$i1" ] && git merge-base --is-ancestor "$i1" HEAD &&
   grep -qF '| I2 | [operator] Run a fixture benchmark | true → 0 | pending | — |' "$m/checkpoint.md"; then
  pass "I1 has reachable proof and I2 remains pending"
else
  fail "I1 has reachable proof and I2 remains pending" "reachable I1 and untouched I2" "$(cat "$m/checkpoint.md")"
fi
waits_for_operator "run waits at a pending operator increment" I2 run "$MISSION" --max-phases 1
waits_for_operator "forced EXEC waits at a pending operator increment" I2 run "$MISSION" --phase EXEC --max-phases 1
waits_for_operator "retry waits at a pending operator increment" I2 retry "$MISSION"
BUDGET_MISSION_USD=0.1 waits_for_operator "the operator turn takes precedence over the session ceiling" I2 run "$MISSION" --max-phases 1
BUDGET_MISSION_USD=0.1 waits_for_operator "forced EXEC waits even when the mission reached its ceiling" I2 run "$MISSION" --phase EXEC --max-phases 1
BUDGET_MISSION_USD=0.1 waits_for_operator "retry reports the operator instructions at the ceiling" I2 retry "$MISSION"

before_adr="$(wc -l < "$SDD_FIXTURE_LAUNCHES")"
sed -i 's|^adr: none$|adr: docs/adr/missing-operator.md|' "$m/00-missao.md" &&
  git add -- "$m/00-missao.md" && git commit -qm 'fixture: declare an absent ADR' || exit 1
ADR_CHECK=block invoke run "$MISSION" --phase EXEC --max-phases 1
if [ "$RUN_RC" = 3 ] && [ "$(wc -l < "$SDD_FIXTURE_LAUNCHES")" = "$before_adr" ] &&
   grep -Fq 'missing-operator.md' "$WORK/runner.log"; then
  pass "forced EXEC stops before session admission when the ADR is missing"
else
  fail "forced EXEC stops before session admission when the ADR is missing" "rc 3 with the ADR diagnostic and no new session" \
    "rc $RUN_RC, $(wc -l < "$SDD_FIXTURE_LAUNCHES") launches (before $before_adr): $(cat "$WORK/runner.log")"
fi
mkdir -p "$WORK/unwritable/autonomy-log.jsonl" || exit 1
rm -f -- "$SDD_FIXTURE_PAGER" || exit 1
ADR_CHECK=warn PHASE_ENGINE=codex SDD_STATE_DIR="$WORK/unwritable" \
  waits_for_operator "Codex waits after an unwritable ADR warning receipt" I2 run "$MISSION" --phase EXEC --max-phases 1
assert_eq "the ADR warning leaves the operator pager available" "operator-increment" \
  "$(cat "$SDD_FIXTURE_PAGER" 2>/dev/null)"
grep -Fq 'ADR_CHECK=warn' "$WORK/runner.log" &&
  pass "the ADR warning is still printed when its receipt fails" ||
  fail "the ADR warning is still printed when its receipt fails" "the ADR warning" "$(cat "$WORK/runner.log")"
sed -i 's|^adr: docs/adr/missing-operator.md$|adr: none|' "$m/00-missao.md" &&
  git add -- "$m/00-missao.md" && git commit -qm 'fixture: restore the ADR declaration' || exit 1

rm -f -- "$SDD_FIXTURE_PAGER"
PHASE_ENGINE=codex SDD_STATE_DIR="$WORK/unwritable" \
  waits_for_operator "Codex waits when the escalation ledger is unavailable" I2 run "$MISSION" --phase EXEC --max-phases 1
assert_eq "the operator pager runs after the failed append" "operator-increment" "$(cat "$SDD_FIXTURE_PAGER" 2>/dev/null)"
grep -Fq 'could not write the autonomy ledger' "$WORK/runner.log" &&
  pass "the unavailable escalation ledger is reported" ||
  fail "the unavailable escalation ledger is reported" "a ledger warning" "$(cat "$WORK/runner.log")"

set_operator() {
  sed -i "s/^| I2 | .*/| I2 | [operator] Run a fixture benchmark | true → 0 | $1 | $2 |/" "$m/checkpoint.md" &&
    git add -- "$m/checkpoint.md" && git commit -qm 'fixture: update operator checkpoint' || exit 1
}
set_operator doing '—'
waits_for_operator "an in-progress operator increment keeps the runner waiting" I2 run "$MISSION" --max-phases 1
waits_for_operator "forced EXEC waits at an in-progress operator increment" I2 run "$MISSION" --phase EXEC --max-phases 1
waits_for_operator "retry waits at an in-progress operator increment" I2 retry "$MISSION"

sed -i 's/^\(| I1 | .* | done | \).* |$/\1wrong-sha |/' "$m/checkpoint.md"
git add -- "$m/checkpoint.md" && git commit -qm 'fixture: break the earlier completion evidence' || exit 1
before_invalid="$(wc -l < "$SDD_FIXTURE_LAUNCHES")"
invoke run "$MISSION" --phase EXEC --max-phases 1
if [ "$RUN_RC" = 3 ] && [ "$(wc -l < "$SDD_FIXTURE_LAUNCHES")" = "$before_invalid" ] &&
   grep -qF "increment I1: the Commit cell 'wrong-sha' is not a SHA" "$WORK/runner.log"; then
  pass "forced EXEC keeps the earlier evidence diagnostic before an operator's turn"
else
  fail "forced EXEC keeps the earlier evidence diagnostic before an operator's turn" \
    "rc 3, I1 named and no session" "rc $RUN_RC, $(cat "$WORK/runner.log")"
fi
sed -i "s/wrong-sha/$i1/" "$m/checkpoint.md"
git add -- "$m/checkpoint.md" && git commit -qm 'fixture: restore the earlier completion evidence' || exit 1

set_operator blocked '—'
before_blocked="$(wc -l < "$SDD_FIXTURE_LAUNCHES")"
invoke run "$MISSION" --phase EXEC --max-phases 1
assert_eq "a blocked operator increment keeps its existing Jidoka reason" "3 $before_blocked Jidoka" \
  "$RUN_RC $(wc -l < "$SDD_FIXTURE_LAUNCHES") $(grep -m1 -Fo 'Jidoka' "$WORK/runner.log")"
invoke retry "$MISSION"
assert_eq "retry preserves the blocked operator increment's existing reason" "3 $before_blocked Jidoka" \
  "$RUN_RC $(wc -l < "$SDD_FIXTURE_LAUNCHES") $(grep -m1 -Fo 'Jidoka' "$WORK/runner.log")"
rm -f -- "$SDD_FIXTURE_PAGER" || exit 1
PHASE_ENGINE=codex SDD_STATE_DIR="$WORK/unwritable" invoke retry "$MISSION"
assert_eq "Codex retry preserves a blocked operator stop when the ledger is unavailable" "3 $before_blocked Jidoka increment-blocked" \
  "$RUN_RC $(wc -l < "$SDD_FIXTURE_LAUNCHES") $(grep -m1 -Fo 'Jidoka' "$WORK/runner.log") $(cat "$SDD_FIXTURE_PAGER" 2>/dev/null)"

mark_invalid() {
  local sha="$1" reason="$2" count context
  set_operator 'done' "$sha"
  count="$(wc -l < "$SDD_FIXTURE_LAUNCHES")"
  invoke run "$MISSION" --phase EXEC --max-phases 1
  context="$(cat "$WORK/runner.log")"
  if [ "$RUN_RC" = 3 ] && [ "$(wc -l < "$SDD_FIXTURE_LAUNCHES")" = "$count" ] && grep -Fq "$reason" <<< "$context"; then
    pass "forced EXEC refuses operator evidence: $reason"
  else
    fail "forced EXEC refuses operator evidence: $reason" "rc 3 before a session" "rc $RUN_RC, $context"
  fi
}
orphan="$(git commit-tree "$(git rev-parse 'HEAD^{tree}')" -m 'fixture: unreachable operator receipt')" || exit 1
mark_invalid '—' 'with no commit'
mark_invalid 'not-a-sha' 'is not a SHA'
mark_invalid '00000000' 'does not exist'
mark_invalid "$orphan" 'NOT in the history'

printf '%s\n' ok > "$WORK/operator-result"
if [ "$(cat "$WORK/operator-result")" != ok ]; then exit 1; fi
printf '# Operator result\n\nThe fixture command printed ok, rc 0.\n' > "$m/record-I2.md"
git add -- "$m/record-I2.md" && git commit -qm 'fixture: record the operator result' || exit 1
proof="$(git rev-parse HEAD)" || exit 1
set_operator 'done' "$proof"

sed -i 's/| I3 | Record the next increment |/| I3 | [operator] Record the next increment |/' "$m/checkpoint.md"
git add -- "$m/checkpoint.md" && git commit -qm 'fixture: consecutive operator rows' || exit 1
waits_for_operator "the next operator retains ownership after the first receipt" I3 run "$MISSION" --max-phases 1
sed -i 's/| I3 | \[operator\] Record the next increment |/| I3 | Record the next increment |/' "$m/checkpoint.md"
git add -- "$m/checkpoint.md" && git commit -qm 'fixture: regular increment after operator receipt' || exit 1
BUDGET_MISSION_USD=0.1 invoke run "$MISSION" --max-phases 1
assert_eq "the session ceiling still protects the regular increment after the operator" '3 I1' \
  "$RUN_RC $(cat "$SDD_FIXTURE_LAUNCHES")"
grep -Fq 'mission budget:' "$WORK/runner.log" &&
  pass "the regular increment names the budget refusal" ||
  fail "the regular increment names the budget refusal" "the mission budget diagnostic" "$(cat "$WORK/runner.log")"
invoke run "$MISSION" --max-phases 1
assert_eq "the runner resumes the next regular increment after the operator" '0 I1 I3' \
  "$RUN_RC $(paste -sd ' ' "$SDD_FIXTURE_LAUNCHES")"

# Replay the first gate from the unchanged starting point in this disposable repository.
git -C "$WORK/repo" reset --hard "$fixture_start" >/dev/null || exit 1
rm -f -- "$SDD_FIXTURE_PAGER" || exit 1
: > "$SDD_FIXTURE_LAUNCHES"
SDD_STATE_DIR="$WORK/retry-state" invoke retry "$MISSION"
assert_eq "retry raises the operator escalation after finishing an ordinary increment" '3 I1 operator-increment' \
  "$RUN_RC $(cat "$SDD_FIXTURE_LAUNCHES") $(cat "$SDD_FIXTURE_PAGER" 2>/dev/null)"
assert_eq "retry writes the operator category to the escalation ledger" 'blocked operator-increment' \
  "$(jq -rs '.[-1] | "\(.event) \(.kind)"' "$WORK/retry-state/autonomy-log.jsonl")"

[ "$fails" -eq 0 ] || exit 1
printf '  ok    operator increments wait before EXEC and release the next increment with evidence\n'
