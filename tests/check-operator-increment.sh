#!/usr/bin/env bash
# The operator's increment waits without a model session, then releases EXEC in order.
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDD="$ROOT/bin/sdd"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sdd-operator-increment-XXXXXX")"
trap 'rm -rf -- "$WORK"' EXIT
export SDD_STATE_DIR="$WORK/state" SDD_FIXTURE_LAUNCHES="$WORK/launches" PHASE_ENGINE=claude
export SDD_PHASE_PROGRESS=off
unset SDD_MCP_CONFIG SDD_DELEGATED_MISSION_CAP_USD SDD_DELEGATED_RUN_GRANT SDD_DELEGATED_CAMPAIGN_DIR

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
  '{"type":"result","subtype":"success","num_turns":1,"total_cost_usd":0}'
STUB
cat > "$WORK/path/gh" <<'STUB'
#!/usr/bin/env bash
[ "$*" = "auth status" ]
STUB
chmod +x "$WORK/path/claude" "$WORK/path/gh" || exit 1
export PATH="$WORK/path:$PATH"

cd -- "$WORK/repo" || exit 1
git init -qb main && git config user.name Fixture && git config user.email fixture@example.invalid \
  && git commit --allow-empty -qm 'fixture: base' && git switch -qc fixture || exit 1
"$SDD" install > "$WORK/install.log" 2>&1 || { cat "$WORK/install.log"; exit 1; }
cat > .sdd/config.sh <<'CONFIG'
PROJECT_NAME="operator-increment-fixture"
DEFAULT_BRANCH="main"
JIRA_ENABLED=false
TEST_CMD=true
E2E_CMD=""
ON_ESCALATION_CMD=""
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

invoke run "$MISSION" --max-phases 2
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
invoke run "$MISSION" --max-phases 1
assert_eq "the runner resumes the next regular increment after the operator" '0 I1 I3' \
  "$RUN_RC $(paste -sd ' ' "$SDD_FIXTURE_LAUNCHES")"

[ "$fails" -eq 0 ] || exit 1
printf '  ok    operator increments wait before EXEC and release the next increment with evidence\n'
