#!/usr/bin/env bash
# Sensor for the runner's state machine.
#
# The whole kit rests on one bet: the current phase is DERIVED from the artifacts on disk, and no
# gate can be satisfied by model text. This test builds a fixture repo, makes the artifacts appear
# one at a time, and asserts which phase the runner derives at each step — including the cases
# where the gate MUST fail (done with no commit, grade B, Pending matrix row, open bug in the
# registry).
#
# Usage: tests/check-gates.sh   (exit 0 = state machine correct)

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-gates-XXXXXX")"
MISSION="20260101-fixture"
MDIR=""
fails=0
# load_config keeps an exported EFFORT_* when the file sets none, and the close regime below reads
# `unset:-` and `effort=settings` off a fixture with no EFFORT_* in its config: under
# `EFFORT_TICKET=xhigh` this sensor came out with 2 FAIL (r3 of 20261120-l2-o-sdd-plan-e-o-planner),
# the third reader of the class d48f7c9 closed in check-dry-run.sh and check-autonomy.sh. Same
# spelling: cleared by prefix, so a phase key the runner adds later is cleared with no list to edit;
# armed first, so dropping the clear turns the close pair red on every machine.
export EFFORT_TICKET=xhigh
while IFS= read -r effort_var; do unset "$effort_var"; done < <(compgen -v EFFORT_)
unset REVIEW_MAX_ITER

# The Jidoka assertion below runs a REAL (non-dry) `sdd run`, which writes an autonomy ledger row
# on the blocked-increment path. run-all.sh already exports SDD_STATE_DIR for every test it runs,
# but a standalone `tests/check-gates.sh` does not inherit that. Belt and braces, same reason
# check-autonomy.sh does not depend on run-all.sh's export holding.
#
# A directory OF ITS OWN, not "$FIX/state": $FIX becomes the git working tree below (`cd "$FIX" &&
# git init`), and a state/ subdirectory living inside it would be untracked noise in a fixture
# whose whole point is to model a clean, gate-passing repo.
SDD_STATE_FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-gates-state-XXXXXX")"
export SDD_STATE_DIR="$SDD_STATE_FIX"
CLOSE_REMOTE_DIR=""
SHA256_FIX=""
trap 'stop_page_server 2>/dev/null; rm -rf "$FIX" "$SDD_STATE_FIX" ${CLOSE_REMOTE_DIR:+"$CLOSE_REMOTE_DIR"} ${SHA256_FIX:+"$SHA256_FIX"} ${NORUN_DIR:+"$NORUN_DIR"}' EXIT

sdd_fixture_plain_kit "$ROOT" "$SDD_STATE_FIX/fixture-kit" || exit 1
SDD="$SDD_STATE_FIX/fixture-kit/bin/sdd"

pass() { printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }

# assert_eq <description> <expected> <got>. For the blocks that compose several terms into one
# string — "this arm fired AND the other did not AND the artifact was written" — so a red names the
# term that went wrong instead of only that something did.
assert_eq() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "$2" "$3"; fi }

# assert_phase <description> <expected phase>
assert_phase() {
  local desc="$1" want="$2" got
  got="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
  if [ "$got" = "$want" ]; then pass "$desc → $want"; else fail "$desc" "$want" "$got"; fi
}

# assert_why <description> <phase> <regex expected in the reason>
#
# The regexes below match GATE_WHY, which is runner surface and therefore English — except where
# they match a CONTRACT token (`aprovacao`, `versao`, an artifact file name, a status from a
# third-party skill). Never widen one of these to `.*` to make it pass: an assertion that cannot
# fail is indistinguishable from one that passes, which is what check-mutation.sh exists to catch.
assert_why() {
  local desc="$1" ph="$2" re="$3" got
  got="$( cd "$FIX" && "$SDD" why "$MISSION" "$ph" 2>&1 )"
  # Herestring, never `printf | grep -q` — see the note on assert_why_absent below, and
  # tests/check-pipefail.sh, which is what stops the pipe form from coming back.
  if grep -qE "$re" <<< "$got"; then pass "$desc"
  else fail "$desc" "reason matching /$re/" "$got"; fi
}

# assert_why_absent <description> <phase> <regex that must NOT appear in the reason>
#
# The other half of assert_why, and the reason it exists: when two branches of the runner produce
# DIFFERENT reasons for the same phase, asserting only the expected text leaves the assertion
# unable to say WHICH branch ran — it just fails silently on the other one. Demanding the absence
# of the wrong branch's marker is what makes the pair distinguish them (house rule: the text of
# the right branch AND the absence of the other's marker).
#
# Herestring, never `printf | grep -q`: under `pipefail` the pipe returns 141 when grep FINDS and
# exits before printf finishes writing, so a negative assertion over a long reason would read
# "absent" for the very input that contains it.
assert_why_absent() {
  local desc="$1" ph="$2" re="$3" got
  got="$( cd "$FIX" && "$SDD" why "$MISSION" "$ph" 2>&1 )"
  if grep -qE "$re" <<< "$got"; then fail "$desc" "reason WITHOUT /$re/" "$got"
  else pass "$desc"; fi
}

# ---------------------------------------------------------------------------
echo "== fixture at $FIX =="
# `|| exit`: without `set -e`, a failing `cd` would go on to run `git init`, `sed -i` and
# `git commit` in the REAL repo of whoever ran the test.
cd "$FIX" || exit 1

# No test may spend tokens or network. The real `sdd run` below is only safe because the `blocked`
# Jidoka escapes BEFORE any `run_phase`; if that order breaks, the runner would call claude for
# real. The stub makes that impossible by construction.
mkdir -p "$FIX/.stub"
# The stub also leaves one line in .stub/sessions per call, and THAT is what a "no session spent"
# assertion reads. Its stderr goes to the session log that run_phase writes, never to the output of
# `sdd run`, so the seven sites that grepped the output for the marker below were green whether a
# session ran or not (issue #84: a run_phase put in front of the Jidoka escalation passed them all).
# One writer, called here and again where the close block restores it.
write_claude_stub() {
  cat > "$FIX/.stub/claude" <<'STUB'
#!/usr/bin/env bash
printf 'session\n' >> "${0%/*}/sessions"
echo "ERROR: the test invoked the real claude — the escalation path did not escape before the session" >&2
exit 97
STUB
  chmod +x "$FIX/.stub/claude"
  touch "$FIX/.stub/sessions"
}
# stub_sessions — how many sessions the stub has opened so far; read before and after a run.
stub_sessions() { wc -l < "$FIX/.stub/sessions"; }
write_claude_stub
PATH="$FIX/.stub:$PATH"

git init -q -b main
git config user.email "fixture@example.com"
git config user.name "Fixture"
echo "content" > file.txt
git add -A && git commit -qm "init"

"$SDD" install >/dev/null
cat > .sdd/config.sh <<'EOF'
PROJECT_NAME="fixture"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
EOF
MDIR="$FIX/docs/handoffs/$MISSION"
mkdir -p "$MDIR" "$FIX/docs/qa/reports" "$FIX/docs/qa/bugs"

echo "== the read-only status index =="
# Two distinct mtimes arm the same change in stat data without changing any bytes. The
# plain status must rewrite the index first, or the query below has nothing to prove.
NG_INDEX_REPO="$SDD_STATE_FIX/index-repo"
if ! mkdir -p "$NG_INDEX_REPO/.sdd" "$NG_INDEX_REPO/docs/handoffs/$MISSION" \
  || ! cp .sdd/config.sh "$NG_INDEX_REPO/.sdd/config.sh" \
  || ! git init -qb main "$NG_INDEX_REPO" \
  || ! git -C "$NG_INDEX_REPO" add -f .sdd/config.sh \
  || ! git -C "$NG_INDEX_REPO" -c user.name=Fixture -c user.email=fixture@example.com commit -qm "index fixture"; then
  fail "SENSOR-BROKEN: cannot prepare the status index fixture" "a clean committed checkout" "setup failed"
  exit 1
fi
NG_INDEX="$NG_INDEX_REPO/.git/index"
touch -d '2 minutes ago' "$NG_INDEX_REPO/.sdd/config.sh"
NG_IX0="$(stat -c '%i' "$NG_INDEX")"
if ! NG_WITNESS="$(env -u GIT_OPTIONAL_LOCKS git -C "$NG_INDEX_REPO" status --porcelain)" \
  || ! NG_IX1="$(stat -c '%i' "$NG_INDEX")" \
  || [ -z "$NG_IX0" ] || [ "$NG_IX0" = "$NG_IX1" ] || [ -n "$NG_WITNESS" ]; then
  fail "SENSOR-BROKEN: plain status does not rewrite the index of the clean fixture" \
    "a different inode and no changes" "$NG_IX0 → ${NG_IX1:-missing}; status '${NG_WITNESS:-}'"
  exit 1
fi
touch -d '1 minute ago' "$NG_INDEX_REPO/.sdd/config.sh"
NG_INDEX_RC=0
NG_INDEX_OUT="$(CDPATH='' cd "$NG_INDEX_REPO" && env -u GIT_OPTIONAL_LOCKS "$SDD" status "$MISSION" --no-gates 2>&1)" \
  || NG_INDEX_RC=$?
assert_eq "sdd status --no-gates reads the tree without rewriting the index of the checkout" \
  "rc:0 read:1 inode:$NG_IX1" \
  "rc:$NG_INDEX_RC read:$(grep -cF 'no gate was evaluated' <<< "$NG_INDEX_OUT") inode:$(stat -c '%i' "$NG_INDEX")"

echo "== dash-prefixed mission arguments =="
DASH_REPO="$SDD_STATE_FIX/dash-repo"
DASH_L_MISSION=20261020-lote-de-consertos
DASH_N_MISSION=20261020-narracao
DASH_HANDOFFS="$DASH_REPO/docs/handoffs"
if ! mkdir -p "$DASH_REPO/.sdd" "$DASH_HANDOFFS/$DASH_L_MISSION" "$DASH_HANDOFFS/$DASH_N_MISSION" \
  || ! cp .sdd/config.sh "$DASH_REPO/.sdd/config.sh" \
  || ! touch "$DASH_HANDOFFS/$DASH_L_MISSION/checkpoint.md" "$DASH_HANDOFFS/$DASH_L_MISSION/checkpoint-notas.md" \
          "$DASH_HANDOFFS/$DASH_N_MISSION/00-missao.md" \
  || ! git init -qb main "$DASH_REPO" \
  || ! git -C "$DASH_REPO" config user.name Fixture \
  || ! git -C "$DASH_REPO" config user.email fixture@example.com \
  || ! git -C "$DASH_REPO" add -f .sdd/config.sh docs/handoffs \
  || ! git -C "$DASH_REPO" commit -qm "dash argument fixture"; then
  fail "SENSOR-BROKEN: cannot prepare the dash argument fixture" "a clean committed checkout with two matching missions" "setup failed"
  exit 1
fi
dash_head_before="$(git -C "$DASH_REPO" rev-parse HEAD)" || exit 1
dash_tree_before="$(git -C "$DASH_REPO" status --porcelain)" || exit 1
dash_not_refused=""
dash_resolved=""
for dash_cmd in why phase boot census approve close note-manual; do
  dash_args=(-l)
  case "$dash_cmd" in
    phase) dash_args=(-n) ;;
    boot|note-manual) dash_args+=("EXEC") ;;
  esac
  dash_rc=0
  dash_out="$(CDPATH='' cd "$DASH_REPO" &&
    SDD_STATE_DIR="$SDD_STATE_FIX/dash-state" "$SDD" "$dash_cmd" "${dash_args[@]}" </dev/null 2>&1)" || dash_rc=$?
  if [ "$dash_rc" -eq 0 ] || ! grep -qF -- "'${dash_args[0]}' is an option, not a mission — see 'sdd help'" <<< "$dash_out"; then
    dash_not_refused+=" $dash_cmd (rc $dash_rc)"
  fi
  if [[ "$dash_out" == *"$DASH_L_MISSION"* || "$dash_out" == *"$DASH_N_MISSION"* ]]; then
    dash_resolved+=" $dash_cmd"
  fi
done
dash_head_after="$(git -C "$DASH_REPO" rev-parse HEAD)" || exit 1
dash_tree_after="$(git -C "$DASH_REPO" status --porcelain)" || exit 1
assert_eq "a mission argument that starts with a dash is refused by name in why, phase, boot, census, approve, close and note-manual" \
  "" "$dash_not_refused"
assert_eq "the refusal of a dash argument resolves no mission, with a folder whose name contains it on disk" \
  "head:$dash_head_before tree:$dash_tree_before mentions:" \
  "head:$dash_head_after tree:$dash_tree_after mentions:$dash_resolved"

# --- PLAN ------------------------------------------------------------------
# The artifact file names, the frontmatter keys and the checkpoint header below are CONTRACT and
# stay exactly as templates/ ships them — they are what the runner parses, and this repo's
# OUTPUT_LANG is pt-BR.
echo "== PLAN phase =="
assert_phase "mission with no artifact at all" "PLAN"

# `branch: main` — the branch the fixture stands on, the one value on which ensure_mission_branch
# does nothing. With JIRA off, gate_PLAN refuses a mission that names no branch (probed below).
cat > "$MDIR/00-missao.md" <<'EOF'
---
missao: 20260101-fixture
branch: main
aprovacao:
---
# Mission
EOF
: > "$MDIR/01-plano.md"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
EOF
assert_phase "artifacts exist but 'aprovacao' is empty" "PLAN"
assert_why   "PLAN explains the missing approval" "PLAN" "aprovacao"
# And it names the command that ends the wait. An empty `aprovacao:` is the state EVERY plan a
# human approves starts in — the common stall, not the exotic one — and until this assertion the
# reason handed the human the shape to type into the frontmatter BY HAND, which is the exact
# failure `sdd approve` was built to end. The sibling branch of the very same gate (the kaizen-born
# refusal, three lines below it in bin/sdd) already names the remedy, and its comment states the
# rule the two must share: "naming a remedy obliges the remedy to work". A rule applied to one of
# two neighbouring branches is a rule the runner does not have.
#
# The mission NAME is demanded, not the bare verb: `sdd approve` with no argument resolves the
# LATEST mission, which on a repo with several open missions is the wrong one. The one thing a
# stalled human must be able to do is copy the line.
assert_why   "the unapproved plan is told which command approves it" "PLAN" "sdd approve $MISSION"

sed -i 's/^aprovacao:.*/aprovacao: auto/' "$MDIR/00-missao.md"
assert_phase "plan approved (auto) with a pending increment" "EXEC"
# The other half, and the reason the pair is not decoration: a reason that carried the remedy
# unconditionally would satisfy the assertion above while telling an already-approved plan to
# approve itself again. Same fixture, one `sed` apart, so no regime of fixture satisfies both by
# accident — whichever side a regression breaks, the other is standing next to it.
assert_why_absent "and an approved plan is not told to approve itself again" "PLAN" "sdd approve"

# Gap 2 of portability: with JIRA off nobody fills `branch:`. The TICKET phase that wrote it is
# skipped, ensure_mission_branch reads empty or `<…>` as a no-op, and every phase commits wherever
# the human happens to stand — the `main` of a new repo, by omission. gate_PLAN refuses it, the
# mirror of `versao:` with JIRA on, and names the owner of the field: the planner, with the human.
# assert_eq over phase AND reason, one outcome, because a refusal that named no remedy would read
# as an instruction to guess.
plan_branch_verdict() {   # plan_branch_verdict <regex the reason must match> — prints "<phase> <0|1>"
  local ph why
  ph="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
  why="$( cd "$FIX" && "$SDD" why "$MISSION" PLAN 2>&1 )"
  printf '%s %s\n' "$ph" "$(grep -cE "$1" <<< "$why")"
}
sed -i '/^branch:/d' "$MDIR/00-missao.md"
assert_eq "JIRA off with no branch stalls PLAN and names the fix" "PLAN 1" \
  "$(plan_branch_verdict "has no mission branch \('branch: <empty>'\).*write the branch name into 00-missao\.md")"
sed -i 's/^missao: 20260101-fixture$/missao: 20260101-fixture\nbranch: <nome da branch de trabalho>/' "$MDIR/00-missao.md"
assert_eq "the branch placeholder is refused like an empty branch" "PLAN 1" \
  "$(plan_branch_verdict "has no mission branch \('branch: <nome da branch de trabalho>'\)")"
# With JIRA on the same mission goes on: the TICKET phase is the one that writes the branch, and
# refusing here would stall every Jira repo at a field that is not yet anybody's to fill.
sed -i '/^branch:/d' "$MDIR/00-missao.md"
sed -i 's/^JIRA_ENABLED=false/JIRA_ENABLED=true/' .sdd/config.sh
sed -i 's/^aprovacao: auto$/aprovacao: auto\nversao: 0.1.0/' "$MDIR/00-missao.md"
assert_phase "JIRA on leaves an empty branch to the TICKET phase" "TICKET"
sed -i '/^versao:/d' "$MDIR/00-missao.md"
sed -i 's/^JIRA_ENABLED=true/JIRA_ENABLED=false/' .sdd/config.sh
# ...and an explicit branch is a decision, whatever its name — the default branch included.
sed -i 's/^missao: 20260101-fixture$/missao: 20260101-fixture\nbranch: main/' "$MDIR/00-missao.md"
assert_phase "an explicit branch opens the PLAN gate" "EXEC"

# JIRA on with no version stalls at PLAN — a version label is a human decision.
sed -i 's/^JIRA_ENABLED=false/JIRA_ENABLED=true/' .sdd/config.sh
assert_phase "JIRA_ENABLED=true with no 'versao:' in 00-missao" "PLAN"
assert_why   "PLAN explains the missing version" "PLAN" "versao"
sed -i 's/^JIRA_ENABLED=true/JIRA_ENABLED=false/' .sdd/config.sh

# --- TICKET ----------------------------------------------------------------
echo "== TICKET phase =="
# With JIRA on the branch is the TICKET phase's to write, so the fixture's own `branch: main` steps
# aside for this block and comes back at its end.
sed -i '/^branch: main$/d' "$MDIR/00-missao.md"
sed -i 's/^JIRA_ENABLED=false/JIRA_ENABLED=true/' .sdd/config.sh
sed -i 's/^aprovacao: auto/aprovacao: auto\nversao: 0.1.0/' "$MDIR/00-missao.md"
printf 'PROJECT=FX\nBOARD=1\n' > .jira-project
assert_phase "JIRA on and no 10-ticket.md" "TICKET"
assert_why   "TICKET reports the missing file" "TICKET" "10-ticket.md"

printf -- '---\nfase: TICKET\nstatus: done\nissue: FX-1\n---\n' > "$MDIR/10-ticket.md"
assert_phase "an issue with no sprint does not pass (a card in the backlog is invisible work)" "TICKET"
assert_why   "TICKET reports the missing sprint" "TICKET" "ACTIVE SPRINT|sprint"

printf -- '---\nfase: TICKET\nstatus: done\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$MDIR/10-ticket.md"
assert_phase "an issue in the active sprint passes" "EXEC"

# The status enum, positively (issue #205): with issue and sprint both filled, only `done` passes.
# `BLOCKED` is the hat MEANING to stop the line in the wrong case; a missing line is a handoff
# nobody finished. Both read as `done` while the gate only looked for the literal `blocked`.
printf -- '---\nfase: TICKET\nstatus: BLOCKED\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$MDIR/10-ticket.md"
assert_phase "TICKET: a status outside done|blocked does not pass" "TICKET"
assert_why   "...and the reason names the invalid status" "TICKET" "invalid status 'BLOCKED'"
printf -- '---\nfase: TICKET\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$MDIR/10-ticket.md"
assert_phase "TICKET: a missing status line does not pass" "TICKET"

# With JIRA on, the branch is BORN in the TICKET phase (the `ticket` skill creates it) and used to
# stay in 10-ticket.md alone. `ensure_mission_branch` reads only 00-missao.md, so every later phase
# ran on whatever branch the human happened to be standing on, guarding a name that was never
# there — the SQ-97 shape, where five phases committed into another PR's branch.
#
# The write-back is the TICKET SESSION's job, never the gate's: a gate that wrote would break
# `moved2`, the fingerprint that answers "did the session move the disk". So the gate takes the
# half it can verify — if 10-ticket.md declares a branch, 00-missao.md must declare the same one,
# and not the placeholder.
#
# Three worlds, and the middle one is what the assertion is named after.
printf -- '---\nfase: TICKET\nstatus: done\nissue: FX-1\nsprint: Sprint 1\nbranch: feature/FX-1\n---\n' \
  > "$MDIR/10-ticket.md"
sed -i 's|^versao: 0.1.0|versao: 0.1.0\nbranch: <nome da branch de trabalho>|' "$MDIR/00-missao.md"
assert_phase "TICKET refuses a branch that never reached 00-missao.md" "TICKET"
assert_why   "TICKET names the artifact the branch has to reach" "TICKET" "00-missao"

# A DIFFERENT branch is the same defect wearing a filled-in field: 00-missao.md declares a name,
# `ensure_mission_branch` honours it, and the mission runs somewhere the ticket never created.
sed -i 's|^branch: <nome da branch de trabalho>|branch: feature/OTHER|' "$MDIR/00-missao.md"
assert_phase "TICKET refuses a 00-missao.md declaring another branch" "TICKET"

# And the other side: written back, the phase passes. Without it the two assertions above are
# satisfied by a gate that refuses every TICKET whatever is on disk.
sed -i 's|^branch: feature/OTHER|branch: feature/FX-1|' "$MDIR/00-missao.md"
assert_phase "the branch written back to 00-missao.md passes" "EXEC"

# back to the no-JIRA state for the rest of the test. The TICKET's `branch:` line goes too: left
# behind, the `sdd run` invocations further down would check a branch out inside the fixture. What
# comes back is the fixture's own `branch: main`, the one value on which ensure_mission_branch does
# nothing — and which gate_PLAN demands with JIRA off.
sed -i 's/^JIRA_ENABLED=true/JIRA_ENABLED=false/' .sdd/config.sh
sed -i 's/^branch: feature\/FX-1$/branch: main/' "$MDIR/00-missao.md"
rm -f .jira-project "$MDIR/10-ticket.md"
if [ "$(grep '^branch:' "$MDIR/00-missao.md")" != "branch: main" ]; then
  fail "the TICKET block leaves the fixture on its own branch" "exactly one 'branch: main' in 00-missao.md" \
       "$(grep '^branch:' "$MDIR/00-missao.md" | tr '\n' ' ')"
else
  pass "the TICKET block leaves the fixture on its own branch"
fi

# --- EXEC ------------------------------------------------------------------
echo "== EXEC phase =="
sed -i 's/| I1 | slice one | `true` → 0 | pending | — |/| I1 | slice one | `true` → 0 | done | — |/' \
  "$MDIR/checkpoint.md"
assert_phase "increment 'done' with NO commit does not pass" "EXEC"
assert_why   "EXEC reports a label with no artifact" "EXEC" "with no commit|not an artifact|label"

sed -i 's/| I1 | slice one | `true` → 0 | done | — |/| I1 | slice one | `true` → 0 | done | deadbeef |/' \
  "$MDIR/checkpoint.md"
assert_phase "increment 'done' with a nonexistent commit does not pass" "EXEC"
assert_why   "EXEC reports a phantom commit" "EXEC" "does not exist in the repository"

echo "change" >> file.txt
git add -A && git commit -qm "feat: slice one"

# ORPHAN commit: it exists in the object database but left the history after an amend. It is the
# case `git cat-file -e` lets through — it only asks whether the object exists. Without checking
# reachability, a checkpoint quoting the pre-amend hash satisfies the gate while pointing outside
# the history, and the commit can still vanish at gc with the gate green. Measured by sdd-qa in
# mission 20260814-dry-run-completo, with a real amend.
ORPHAN_HASH="$(git rev-parse --short HEAD)"
git commit -q --amend -m "feat: slice one (amended)"
REAL_HASH="$(git rev-parse --short HEAD)"
sed -i "s/deadbeef/$ORPHAN_HASH/" "$MDIR/checkpoint.md"
if git cat-file -e "${ORPHAN_HASH}^{commit}" 2>/dev/null; then
  pass "fixture: the orphan commit is STILL in the object database (that is what fools the naive gate)"
else
  fail "orphan commit fixture" "object still in the database" "object already collected"
fi
assert_phase "orphan commit (exists but outside the history) does not pass" "EXEC"
assert_why   "EXEC reports a commit outside the history" "EXEC" "NOT in the history|reachable"

sed -i "s/$ORPHAN_HASH/$REAL_HASH/" "$MDIR/checkpoint.md"
assert_phase "real commit but no 20-handoff-exec.md" "EXEC"
assert_why   "EXEC reports the missing handoff" "EXEC" "20-handoff-exec"

printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: handoff"
assert_phase "handoff written, suite green" "QA"

# --- the TL;DR cap, port 1 of 3 -----------------------------------------------
# Since 20260904-a-dieta-de-contexto the boot inlines `## TL;DR` verbatim into every session of the
# NEXT phase, so a TL;DR that grows is a cost multiplied by every turn of that phase. The cap is
# enforced by the gate of the phase that WRITES the file — the agent that fails it is the agent
# allowed to fix it, which is what keeps this from spinning the line instead of stopping it.
#
# Both sides, and neither alone is the assertion: "21 fails" alone passes on a gate that refuses
# every TL;DR there is, and "20 passes" alone passes on a gate that counts nothing at all.
{ printf -- '---\nfase: EXEC\nstatus: done\n---\n## TL;DR\n'; awk 'BEGIN{for(i=1;i<=21;i++) print "l" i}'; } > "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: a TL;DR over the cap"
assert_phase "a TL;DR over the cap fails the EXEC gate" "EXEC"
assert_why   "EXEC names the count and the cap" "EXEC" "TL;DR is 21 lines"
{ printf -- '---\nfase: EXEC\nstatus: done\n---\n## TL;DR\n'; awk 'BEGIN{for(i=1;i<=20;i++) print "l" i}'; } > "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: a TL;DR exactly at the cap"
assert_phase "and exactly at the cap it passes" "QA"

# A RED suite fails the gate. It looks too obvious to test, and that is exactly why nobody tested
# it: the fixture runs `TEST_CMD="true"`, which cannot fail, so a gate that discarded the suite's
# rc would go unnoticed forever. Measured by the `EXEC_ignores_TEST_CMD` mutation, which survived
# green before this assertion existed.
sed -i 's|^TEST_CMD="true"|TEST_CMD="false"|' .sdd/config.sh
assert_phase "a red TEST_CMD fails the EXEC gate" "EXEC"
assert_why   "EXEC reports the red suite" "EXEC" "TEST_CMD failed"
sed -i 's|^TEST_CMD="false"|TEST_CMD="true"|' .sdd/config.sh
assert_phase "TEST_CMD green again hands the mission back to QA" "QA"

# A TEST_CMD that did NOT RUN is not a red suite (item 5 of L3, 20261121-l3-gates-do-fim-da-linha).
# A worktree is born without ignored paths: `.venv/bin/python` does not exist there, the shell exits
# 127, and the gate read it as a suite that failed. Two worlds, 127 (a relative path the tree
# misses) and 126 (a file with no execute bit), and each reason is read for what it must say AND
# for what it must not: `TEST_CMD failed` is the other branch, and a `.log` would make the reason
# unstable from lap to lap, so no_work_check could never stop the second lap over the same tree.
# Read over a CLEAN tree (norun_why_clean): over a dirty one gate_EXEC keeps the dirty-tree
# stop with a sentence of its own (Codex P2 on PR #458), which the `sdd run` pair further down
# counts. gate_QA and gate_REVIEW have no dirty-tree stop, and read norun_why's dirty tree alike.
# DECLARED LIMIT: norun_ok reads the strerror word, which the reason keeps only while the shell's
# line fits in 200 bytes (test_cmd_red_why), so under a long enough path of the kit copy or of TMPDIR its two
# readers, this one and the gate_QA/gate_REVIEW pair, go red, closed (measured in r3 of L3).
NORUN_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sdd-norun-XXXXXX")"
printf '#!/bin/sh\nexit 0\n' > "$NORUN_DIR/noexec"; chmod 644 "$NORUN_DIR/noexec"
norun_why() { # norun_why <TEST_CMD> <PHASE> — the reason, with TEST_CMD swapped and put back
  local w
  sed -i "s|^TEST_CMD=\"true\"|TEST_CMD=\"$1\"|" .sdd/config.sh
  # LC_ALL=C: the shell that eval's the TEST_CMD translates its strerror, and the line read below
  # is the English one.
  w="$( cd "$FIX" && LC_ALL=C "$SDD" why "$MISSION" "$2" 2>&1 )" || true
  sed -i "s|^TEST_CMD=.*|TEST_CMD=\"true\"|" .sdd/config.sh
  printf '%s' "$w"
}
norun_why_clean() { # norun_why_clean <TEST_CMD> <PHASE> — norun_why with the swap COMMITTED, and the way back too
  local w
  sed -i "s|^TEST_CMD=\"true\"|TEST_CMD=\"$1\"|" .sdd/config.sh
  git add .sdd/config.sh && git commit -qm "chore: TEST_CMD swapped over a clean tree" >/dev/null
  w="$( cd "$FIX" && LC_ALL=C "$SDD" why "$MISSION" "$2" 2>&1 )" || true
  sed -i "s|^TEST_CMD=.*|TEST_CMD=\"true\"|" .sdd/config.sh
  git add .sdd/config.sh && git commit -qm "chore: TEST_CMD put back" >/dev/null
  printf '%s' "$w"
}
norun_ok() { # norun_ok <reason> <rc> <the line the log carries> — 0 when the reason is the right one
  grep -qF "TEST_CMD did not run (rc $2: " <<< "$1" && grep -qF "$3" <<< "$1" \
    && grep -qF 'this tree misses what the command names' <<< "$1" \
    && ! grep -qF 'TEST_CMD failed' <<< "$1" && ! grep -qF '.log' <<< "$1"
}
nr127="$(norun_why_clean '.venv/bin/python -m pytest' EXEC)"
nr126="$(norun_why_clean "$NORUN_DIR/noexec" EXEC)"
if norun_ok "$nr127" 127 'No such file or directory' && norun_ok "$nr126" 126 'Permission denied' \
   && grep -qF 'the suite never started' <<< "$nr127" && ! grep -qF 'DIRTY' <<< "$nr127$nr126"; then
  pass "gate_EXEC says the TEST_CMD did not run when it exits 126 or 127, and names what the tree misses"
else
  fail "gate_EXEC says the TEST_CMD did not run when it exits 126 or 127, and names what the tree misses" \
    "TEST_CMD did not run (rc 127: … No such file …) and (rc 126: … Permission denied …), 'never started', no 'TEST_CMD failed', no .log, no DIRTY" \
    "127: $nr127 ‖ 126: $nr126"
fi
assert_phase "TEST_CMD put back after the did-not-run worlds hands the mission back to QA" "QA"
# A TEST_CMD that STARTED and then hit a missing command also exits 127 (`echo x; no_such_cmd`), and
# "the suite never started" would be false about it (finding #1 of r1). The reason still cites no
# .log, so no_work_check can stop the second lap over the same tree. Read over a CLEAN tree: that
# suite ran against the tree, so over a dirty one the dirty-tree stop answers (the pair below).
nr127s="$(norun_why_clean 'echo the suite started; sdd_r1_no_such_command' EXEC)"
if grep -qF 'rc 127: ' <<< "$nr127s" && grep -qF 'after it printed output' <<< "$nr127s" \
   && ! grep -qF 'never started' <<< "$nr127s" && ! grep -qF 'TEST_CMD failed' <<< "$nr127s" \
   && ! grep -qF '.log' <<< "$nr127s" && ! grep -qF 'DIRTY' <<< "$nr127s"; then
  pass "gate_EXEC does not say the suite never started for a TEST_CMD that printed output before it exited 127"
else
  fail "gate_EXEC does not say the suite never started for a TEST_CMD that printed output before it exited 127" \
    "rc 127, 'after it printed output', no 'never started', no 'TEST_CMD failed', no .log, no DIRTY" "$nr127s"
fi
# The other half (CodeRabbit 4654284448 on PR #458): the same suite over a DIRTY tree — the config
# edit of norun_why is not committed — keeps the dirty-tree stop, with the dirty-tree sentence. A
# suite that did not run keeps the stop too, with a sentence of its own (Codex P2 on PR #458): the
# `sdd run` pair of the dirty-tree differential, further down, counts that one.
nr127sd="$(norun_why 'echo the suite started; sdd_r1_no_such_command' EXEC)"
if grep -qF 'TEST_CMD failed (echo the suite started; sdd_r1_no_such_command) over a DIRTY working tree' <<< "$nr127sd" \
   && ! grep -qF 'after it printed output' <<< "$nr127sd"; then
  pass "gate_EXEC keeps the dirty-tree stop for a TEST_CMD that started and then exited 127"
else
  fail "gate_EXEC keeps the dirty-tree stop for a TEST_CMD that started and then exited 127" \
    "'TEST_CMD failed (…) over a DIRTY working tree', no 'after it printed output'" "$nr127sd"
fi
# A 127 with NO output is no shell refusing to start anything — bash always writes its message, and
# the log takes stderr — so it is the suite's own exit status, read as a red suite with its log
# (CodeRabbit 4654284445 on PR #458). Over a clean tree, so the dirty-tree stop cannot answer for it.
nr127z="$(norun_why_clean 'exit 127' EXEC)"
if grep -qE 'TEST_CMD failed \(exit 127\) — see [^ ]*gate-exec-test-[^ ]*\.log$' <<< "$nr127z" \
   && ! grep -qF 'did not run' <<< "$nr127z" && ! grep -qF 'DIRTY' <<< "$nr127z"; then
  pass "gate_EXEC reads a TEST_CMD that exited 127 with no output as a red suite, citing its log"
else
  fail "gate_EXEC reads a TEST_CMD that exited 127 with no output as a red suite, citing its log" \
    "'TEST_CMD failed (exit 127) — see …gate-exec-test-….log', no 'did not run', no DIRTY" "$nr127z"
fi
assert_phase "TEST_CMD put back after the started and silent worlds hands the mission back to QA" "QA"

# Jidoka: a `blocked` increment escalates ON THE SPOT, without burning a session.
# `sdd run` decides that before invoking claude, so this test spends no tokens.
#
# assert_jidoka <description> — one real `sdd run`, demanding the escalation happen ON THE SPOT.
#
# `exit 3` + "BLOCKED in EXEC" is NOT enough, and believing it was is what let the bug below hide:
# budget exhaustion escalates with the very same rc and the very same message prefix. The two
# discriminators are what make this assertion measure the Jidoka and not its impostor:
#   - "The line stopped on purpose" comes only from the blocked-increment branch;
#   - the claude stub's marker must be ABSENT — that is what "no session spent" means, and the
#     stub planted at the top of this file was only reporting it, never asserted, until now.
assert_jidoka() {
  local desc="$1" out rc s0 s1
  s0="$(stub_sessions)"
  out="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; rc=$?
  s1="$(stub_sessions)"
  if [ "$rc" -eq 3 ] \
     && grep -q "The line stopped on purpose" <<< "$out" \
     && [ "$s1" = "$s0" ]; then
    pass "$desc"
  else
    fail "$desc" "exit 3, the Jidoka branch, and no session spent" \
         "exit $rc, $s0 -> $s1 stub session(s): $(tail -3 <<< "$out")"
  fi
}

cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.jidoka.bak"
sed -i "s/| done | $REAL_HASH |/| blocked | — |/" "$MDIR/checkpoint.md"
rm -f "$MDIR/20-handoff-exec.md"
assert_jidoka "a 'blocked' increment escalates on the spot (exit 3, no session spent)"

# SAME Jidoka, on a checkpoint big enough to reach the failure regime — the assertion above cannot
# see the bug that matters. The runner reads the statuses into a variable and then tests it; while
# that test is a PIPE (`printf … | grep -qx`), `grep -q` exits on the match, `printf` dies of
# SIGPIPE and, under `pipefail`, the pipeline returns 141 — so the `if` reads "no blocked" WHILE
# blocked exists, and the line does NOT stop. `ckstatus` gets one status line per table row, and
# the knob is the rows that come AFTER the `blocked` one — what arms the race is how many bytes are
# left for `printf` to write once `grep` has already matched and exited, never how big the
# checkpoint is. Measured, and this is the whole point: with the `blocked` line at the END of a
# 1.1 MB checkpoint the pre-fix runner stopped CORRECTLY — `printf` has already written everything
# by the time `grep` matches, so its exit kills nothing and there is no SIGPIPE. Put the same line
# near the BEGINNING of the same file and the bug burned 2 sessions.
# Here the `blocked` row sits near the top and every filler row follows it, so on this fixture
# row count and rows-after-blocked coincide: measured, the miss starts between 4000 and 5000 rows,
# and 20000 keeps the assertion deep in the failure regime with margin for a different pipe buffer.
# The rows are generated here on purpose — versioning ~1 MB of fixture would be paying in the repo
# for what a loop produces in milliseconds.
awk 'BEGIN { for (i = 1; i <= 20000; i++) printf "| P%d | filler row | `true` → 0 | pending | — |\n", i }' \
  >> "$MDIR/checkpoint.md"
assert_jidoka "a 'blocked' increment escalates in a checkpoint bigger than the pipe buffer"

mv "$MDIR/checkpoint.jidoka.bak" "$MDIR/checkpoint.md"
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"

# The OTHER Jidoka of the same phase, and the one that costs money when it is missing. A phase that
# dies mid-way leaves the tree uncommitted; the suite runs against changes nobody approved and comes
# back red; every increment still reads `done`, so EXEC is re-derived and another session opens
# against the same wall. `state_fingerprint` reads HEAD, the mission listing and the checkpoint's
# md5 — never the working tree — so `attempts` starts at zero on every `sdd run`. Measured at about
# US$ 25 a lap, with no end condition.
#
# DIFFERENTIAL, one `echo` apart: the same red suite on a clean tree is the ORDINARY case and must
# still open a session. Without that half, a runner that escalated on every red suite would satisfy
# the dirty half — and would end the line on the most common situation there is.
git add -A && git commit -qm "chore: handoff back"
sed -i 's|^TEST_CMD="true"|TEST_CMD="false"|' .sdd/config.sh
git add -A && git commit -qm "chore: red suite, clean tree"
if [ -z "$( cd "$FIX" && git status --porcelain )" ]; then
  pass "fixture: the tree really is clean before the differential"
else
  fail "dirty-tree fixture" "a clean tree" "$( cd "$FIX" && git status --porcelain )"
fi
# "A session was spent" is counted in the ARTEFACT the runner leaves behind: one line per
# `run_phase` in the mission journal. NOT by grepping the stub's marker out of `sdd run`'s output —
# run_phase redirects the session's stdout AND stderr into its log file, so the marker never
# reaches the terminal and an assertion reading for it there is green whether a session ran or not.
# (The neighbouring assert_jidoka has that shape; recorded in TODO.md.)
#
# And not by counting `EXEC-*.json` files either. That was once a correctness argument — the name
# was `<PHASE>-%Y%m%d-%H%M%S.json`, so two sessions inside one SECOND landed on one path and the
# second destroyed the first (BUG-20260821-session-log-overwritten-in-the-same-second, now fixed:
# the name carries the session id, and check-autonomy.sh holds that property under a frozen clock).
# It stays an argument about the INSTRUMENT: the journal is append-only and is what the kaizen
# judge reads, so counting it measures the record rather than a directory listing beside it.
phase_sessions_spent() { # phase_sessions_spent <PHASE>
  grep -c "  $1  agent=" "$FIX/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true
}
sessions_spent() { phase_sessions_spent EXEC; }
n_before="$(sessions_spent)"
out_clean="$( cd "$FIX" && "$SDD" run "$MISSION" --max-phases 1 2>&1 )"; rc_clean=$?
n_clean="$(sessions_spent)"
if [ "$n_clean" -gt "$n_before" ]; then
  pass "a red suite over a CLEAN tree still opens a session (the ordinary case)"
else
  fail "red suite, clean tree" "a new EXEC session log" \
       "exit $rc_clean, $n_before → $n_clean log(s): $(tail -3 <<< "$out_clean")"
fi

echo "work nobody committed" >> file.txt
out_dirty="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; rc_dirty=$?
n_dirty="$(sessions_spent)"
if [ "$rc_dirty" -eq 3 ] \
   && grep -q "DIRTY working tree" <<< "$out_dirty" \
   && [ "$n_dirty" -eq "$n_clean" ]; then
  pass "a dirty tree with every increment done escalates (exit 3, no session spent)"
else
  fail "a dirty tree with every increment done escalates (exit 3, no session spent)" \
       "exit 3, the dirty-tree branch, and no new session log" \
       "exit $rc_dirty, $n_clean → $n_dirty log(s): $(tail -3 <<< "$out_dirty")"
fi
# The escalation has to be the DIRTY one and not the budget one, which shares rc 3 and the
# "BLOCKED in EXEC" prefix — the discriminator the neighbouring assert_jidoka already insists on.
if grep -q "session(s) without satisfying the gate" <<< "$out_dirty"; then
  fail "the escalation is the dirty-tree branch, not budget exhaustion" \
       "no budget-exhaustion text" "$(grep -m1 'session(s) without' <<< "$out_dirty")"
else
  pass "the escalation is the dirty-tree branch, not budget exhaustion"
fi
# The same dirty tree with a TEST_CMD the shell could not start (Codex P2 on PR #458): a log of one
# line holds the shell's message alone, and cannot tell a command that never started from one that
# ran a silent first step and then stopped (`printf x > f; no_such_cmd`). The did-not-run reading is
# a heuristic, so over a dirty tree the stop holds too, and its sentence says the two are not told
# apart. Counted like the pair above: exit 3, no session, and the sentence of THIS branch.
sed -i 's|^TEST_CMD="false"|TEST_CMD=".venv/bin/python -m pytest"|' .sdd/config.sh
out_norun_dirty="$( cd "$FIX" && LC_ALL=C "$SDD" run "$MISSION" 2>&1 )"; rc_norun_dirty=$?
n_norun_dirty="$(sessions_spent)"
sed -i 's|^TEST_CMD=.*|TEST_CMD="false"|' .sdd/config.sh
if [ "$rc_norun_dirty" -eq 3 ] && [ "$n_norun_dirty" -eq "$n_dirty" ] \
   && grep -qF 'TEST_CMD did not run (rc 127: ' <<< "$out_norun_dirty" \
   && grep -qF 'or stopped at its first step, over a DIRTY working tree' <<< "$out_norun_dirty" \
   && ! grep -qF 'the suite never started' <<< "$out_norun_dirty"; then
  pass "a dirty tree with a TEST_CMD that did not run escalates too (exit 3, no session spent)"
else
  fail "a dirty tree with a TEST_CMD that did not run escalates too (exit 3, no session spent)" \
       "exit 3, 'did not run (rc 127: …), or stopped at its first step, over a DIRTY working tree', no 'never started', no new session" \
       "exit $rc_norun_dirty, $n_dirty → $n_norun_dirty log(s): $(tail -3 <<< "$out_norun_dirty")"
fi
git checkout -- file.txt
sed -i 's|^TEST_CMD="false"|TEST_CMD="true"|' .sdd/config.sh
git add -A && git commit -qm "chore: green again"

# An invalid checkpoint status fails loudly, not in silence.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.bak"
sed -i "s/| done | $REAL_HASH |/| completed | $REAL_HASH |/" "$MDIR/checkpoint.md"
assert_phase "a status outside the enum fails" "EXEC"
assert_why   "EXEC reports the invalid status" "EXEC" "invalid status"
mv "$MDIR/checkpoint.bak" "$MDIR/checkpoint.md"

# `doing` is still to execute. An increment somebody left mid-flight has not advanced, and the
# commit cell already carries a reachable SHA — exactly the row a session that died after its
# commit and before its last checkpoint edit leaves behind. Read as closed, the gate passes and
# the line moves to QA over unfinished work. The rule had no probe until 2026-10-02 (TODO.md):
# degrading checkpoint_tally to count `pending` alone left the whole suite green.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.doing.bak"
sed -i "s/| done | $REAL_HASH |/| doing | $REAL_HASH |/" "$MDIR/checkpoint.md"
if grep -qF "| doing | $REAL_HASH |" "$MDIR/checkpoint.md"; then
  pass "fixture: the only increment really reads doing"
else
  fail "doing fixture" "a doing row with a reachable hash" "$(grep -m1 '^| I1' "$MDIR/checkpoint.md")"
fi
assert_phase "an increment left doing keeps the phase in EXEC" "EXEC"
assert_why   "an increment left doing is still to execute" "EXEC" "1 of 1 increment\(s\) still to execute"
mv "$MDIR/checkpoint.doing.bak" "$MDIR/checkpoint.md"

# GFM makes the leading pipe OPTIONAL (CodeRabbit review of PR #222): a row written
# `I2 | … | pending | —` right below a row renders as one more row of the same table, and
# checkpoint_rows read only the `|`-led lines — the pending increment vanished from
# checkpoint_tally and the gate passed over it to QA. The control is the same line below a BLANK
# line, which ends the table: a paragraph, and no increment of anything.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.pipeless.bak"
pipeless_row='I2 | slice two, no leading pipe | `true` → 0 | pending | —'
awk -v row="$pipeless_row" -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print row }' \
  "$MDIR/checkpoint.pipeless.bak" > "$MDIR/checkpoint.md"
if [ "$(awk -v h="| done | $REAL_HASH |" 'seen { print; exit } index($0, h) { seen = 1 }' "$MDIR/checkpoint.md")" = "$pipeless_row" ]; then
  pass "fixture: a pending row with no leading pipe sits right below the done row"
else
  fail "pipe-less fixture" "$pipeless_row" "$(cat "$MDIR/checkpoint.md")"
fi
assert_phase "a pending row with no leading pipe keeps the phase in EXEC" "EXEC"
assert_why   "the pipe-less pending row is counted as still to execute" "EXEC" "1 of 2 increment\(s\) still to execute"
awk -v row="$pipeless_row" -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print ""; print row }' \
  "$MDIR/checkpoint.pipeless.bak" > "$MDIR/checkpoint.md"
assert_phase "the same line below a blank line is a paragraph, not an increment" "QA"
mv "$MDIR/checkpoint.pipeless.bak" "$MDIR/checkpoint.md"

# A `|`-led row with FEWER than five cells (issue #224) is a row of the table too: GFM renders the
# missing cells empty. checkpoint_rows dropped every line under six fields, so `| I2 | … | pending |`
# vanished from checkpoint_tally and the gate passed over it to QA — the failure c71913c closed
# for the row with no leading pipe, by another shape. Read as it renders, its Status is empty and
# the gate refuses it by name. The control is a NARROW table below the checkpoint's own, past a
# blank line: GFM counts a table's columns by its header, so its rows are no increments — and
# target checkpoints carry such tables (35 lines in four of them, measured 2026-10-06).
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.short.bak"
short_row='| I2 | slice two, three cells | pending |'
awk -v row="$short_row" -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print row }' \
  "$MDIR/checkpoint.short.bak" > "$MDIR/checkpoint.md"
if [ "$(awk -v h="| done | $REAL_HASH |" 'seen { print; exit } index($0, h) { seen = 1 }' "$MDIR/checkpoint.md")" = "$short_row" ]; then
  pass "fixture: a pending row with three cells sits right below the done row"
else
  fail "short-row fixture" "$short_row" "$(cat "$MDIR/checkpoint.md")"
fi
assert_phase "a pending row with fewer than five cells keeps the phase in EXEC" "EXEC"
assert_why   "the row with fewer than five cells is refused by name" "EXEC" "increment I2 has no Status"
awk -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print ""; print "| File | sha256 |"; print "|---|---|"; print "| db.sql.gz | abc123 |" }' \
  "$MDIR/checkpoint.short.bak" > "$MDIR/checkpoint.md"
assert_phase "a narrow table below the checkpoint's is no increment" "QA"
# And a short row with NO leading pipe either (7th Codex review of PR #237): GFM makes that pipe
# optional and renders the missing cells empty, so it is read and refused by name like the `|`-led
# one. It used to be skipped — DECLARED, so prose glued to the table that quotes a pipe stayed out —
# and gate_EXEC passed over the pending increment it carried. The human ruled for reading it as it
# renders: that prose IS a row of the table in GFM, and a refusal by name, cured by a blank line,
# is the failure that shows. The differential: glued, the prose is a row; below a blank line, a
# paragraph.
short_bare='I2 | slice two, bare and short | pending |'
awk -v row="$short_bare" -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print row }' \
  "$MDIR/checkpoint.short.bak" > "$MDIR/checkpoint.md"
assert_phase "a pending row with no leading pipe and fewer than five cells keeps the phase in EXEC" "EXEC"
assert_why   "the bare row with fewer than five cells is refused by name" "EXEC" "increment I2 has no Status"
awk -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print "Never a `|` in the Check cell." }' \
  "$MDIR/checkpoint.short.bak" > "$MDIR/checkpoint.md"
assert_phase "prose glued to the table that quotes a pipe is a row of it, as GFM renders it" "EXEC"
awk -v h="| done | $REAL_HASH |" '{ print } index($0, h) { print ""; print "Never a `|` in the Check cell." }' \
  "$MDIR/checkpoint.short.bak" > "$MDIR/checkpoint.md"
assert_phase "the same prose below a blank line is a paragraph, no increment" "QA"
mv "$MDIR/checkpoint.short.bak" "$MDIR/checkpoint.md"

# A literal pipe inside a Check cell is spelled `\|` in GFM, and a raw split on "|" cuts the row
# there — every column after it shifts one to the left, so the Status column is read out of the
# CHECK cell. The increment is `done` and the gate answers "invalid status", naming a status the
# author never wrote. gate_REVIEW learned this the expensive way (its comment carries the measured
# row); the checkpoint parser had not.
#
# The answer is taken BEFORE the escape is introduced and compared to the answer after it: a
# differential, not a literal. No fixture regime satisfies both sides by accident, and whichever
# side a regression breaks, the other is standing right next to it.
plain_answer="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.pipe.bak"
# `@` as the delimiter, never `|`: with `s|…|…|` the `|` of the replacement CLOSES the expression
# and the escape never reaches the file. `\\` is what spells one literal backslash in a sed
# replacement, so the cell ends up carrying `\|` — the GFM escape, which is the point.
sed -i 's@`true` → 0@`printf a\\|b` → 0@' "$MDIR/checkpoint.md"
# The probe dies loud if it sabotaged nothing: an assertion about an escaped pipe on a fixture that
# has none would be green forever, pointing at the right thing by accident. `-F`, because in a BRE
# `\|` is alternation and `grep 'a\|b'` would match the untouched row too.
if grep -qF '`printf a\|b` → 0' "$MDIR/checkpoint.md"; then
  pass "fixture: the Check cell really carries an escaped pipe"
else
  fail "escaped-pipe fixture" 'a Check cell containing \|' "$(grep -m1 '^| I1' "$MDIR/checkpoint.md")"
fi
assert_phase "a Check cell with an escaped pipe keeps its status readable" "QA"
escaped_answer="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
if [ "$plain_answer" = "$escaped_answer" ]; then
  pass "the escaped pipe changes nothing about which phase is due"
else
  fail "the escaped pipe changes nothing about which phase is due" "$plain_answer" "$escaped_answer"
fi
mv "$MDIR/checkpoint.pipe.bak" "$MDIR/checkpoint.md"

# The same formatter, on the checkpoint. `|:---|:---:|` is what prettier and markdownlint write,
# and a separator cell that starts or ends with a colon is not matched by the `/^-+$/` skip: the
# separator becomes a ROW, its ID is `:---` and its Status is `:---:` — outside the enum. gate_EXEC
# then refuses the phase with "invalid status" on a checkpoint whose every increment is done.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.colon.bak"
sed -i 's@^|---|---|---|---|---|$@|:---|:---|:---:|:---:|:---|@' "$MDIR/checkpoint.md"
if grep -qF '|:---|:---|:---:|:---:|:---|' "$MDIR/checkpoint.md"; then
  pass "fixture: the checkpoint separator really carries alignment colons"
else
  fail "alignment-colon fixture" "a separator row with colons" "$(sed -n '2p' "$MDIR/checkpoint.md")"
fi
assert_phase "an alignment-colon separator is not an increment" "QA"
mv "$MDIR/checkpoint.colon.bak" "$MDIR/checkpoint.md"

# A Commit cell fenced in backticks — `` `abc1234` `` — renders exactly like the bare hash, and an
# executor wrote one in 20260921-amep-backend-0-1-0 (issue #55). checkpoint_rows trimmed spaces
# but not backticks, so gate_EXEC handed `` `abc1234` `` to `git cat-file` and answered "does not
# exist": the phase stayed EXEC with nothing left to execute and the runner bought sessions for it.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.tick.bak"
sed -i "s/| done | $REAL_HASH |/| done | \`$REAL_HASH\` |/" "$MDIR/checkpoint.md"
if grep -qF "| done | \`$REAL_HASH\` |" "$MDIR/checkpoint.md"; then
  pass "fixture: the commit cell really carries backticks"
else
  fail "backticked commit fixture" "a done row with a backticked hash" "$(grep -m1 '| done |' "$MDIR/checkpoint.md")"
fi
assert_phase "a backticked commit cell is read as the SHA it carries" "QA"
# Padding INSIDE the backticks renders the same (CommonMark drops it), and the trim used to run
# before the backticks came off — the cell reached the shape check as ' abc1234 ' (CodeRabbit on
# PR #57).
sed -i "s/| done | \`$REAL_HASH\` |/| done | \` $REAL_HASH \` |/" "$MDIR/checkpoint.md"
if grep -qF "| done | \` $REAL_HASH \` |" "$MDIR/checkpoint.md"; then
  pass "fixture: the commit cell really carries spaces inside the backticks"
else
  fail "padded backtick fixture" "a done row with a padded backticked hash" "$(grep -m1 '| done |' "$MDIR/checkpoint.md")"
fi
assert_phase "a backticked commit cell with padding inside is read as the SHA it carries" "QA"
mv "$MDIR/checkpoint.tick.bak" "$MDIR/checkpoint.md"

# A 64-digit id is a SHA SHAPE (sha256 repositories write them): it must reach the existence check
# and be told "does not exist", never "is not a SHA" (Codex on PR #57).
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.sha256.bak"
SHA256_LIKE="$(printf 'ab%.0s' $(seq 32))"
sed -i "s/| done | $REAL_HASH |/| done | $SHA256_LIKE |/" "$MDIR/checkpoint.md"
if grep -qF "| done | $SHA256_LIKE |" "$MDIR/checkpoint.md" && [ "${#SHA256_LIKE}" -eq 64 ]; then
  pass "fixture: the commit cell really carries a 64-digit id"
else
  fail "sha256-shape fixture" "a done row with a 64-hex id" "$(grep -m1 '| done |' "$MDIR/checkpoint.md")"
fi
assert_why        "a 64-digit id has a SHA shape and reaches the existence check" "EXEC" "does not exist"
assert_why_absent "...and is not refused as a non-SHA" "EXEC" "is not a SHA"
mv "$MDIR/checkpoint.sha256.bak" "$MDIR/checkpoint.md"

# A Commit cell that has no SHA shape at all — words around the hash — used to be told it "does
# not exist", which sends whoever reads it looking for a lost commit instead of at the cell.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.notsha.bak"
sed -i "s/| done | $REAL_HASH |/| done | commit $REAL_HASH |/" "$MDIR/checkpoint.md"
if grep -qF "| done | commit $REAL_HASH |" "$MDIR/checkpoint.md"; then
  pass "fixture: the commit cell really carries words around the hash"
else
  fail "not-a-SHA fixture" "a done row with 'commit <hash>'" "$(grep -m1 '| done |' "$MDIR/checkpoint.md")"
fi
assert_phase "a commit cell that is not a SHA fails the EXEC gate" "EXEC"
assert_why   "a commit cell that is not a SHA gets its own reason" "EXEC" "is not a SHA"
assert_why_absent "the not-a-SHA reason is not the does-not-exist reason" "EXEC" "does not exist"
mv "$MDIR/checkpoint.notsha.bak" "$MDIR/checkpoint.md"

# An EMPTY cell must not move the columns after it. gate_EXEC's loop read checkpoint_rows with
# `IFS=$'\t' read`, and a tab is IFS whitespace: two in a row COLLAPSE, so an empty Check cell put
# the Status in the Commit variable. checkpoint_tally splits with awk, which does not collapse —
# two readings of one file, one count. Measured both ways (issue #146): an empty Check over a
# `done` row with a real SHA read "invalid status '<sha>'" (a refusal the author never earned), and
# over a `done` row whose Commit cell said `pending` the loop saw a valid `pending`, the tally saw
# `done`, and the gate PASSED a label with no artifact.
#
# DIFFERENTIAL first: the same increment with and without its Check cell must get the same answer.
filled_answer="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.empty.bak"
sed -i "s@| \`true\` → 0 | done | $REAL_HASH |@|  | done | $REAL_HASH |@" "$MDIR/checkpoint.md"
if grep -qF "| slice one |  | done | $REAL_HASH |" "$MDIR/checkpoint.md"; then
  pass "fixture: the Check cell really is empty"
else
  fail "empty Check fixture" "a done row with an empty Check cell" "$(grep -m1 '^| I1' "$MDIR/checkpoint.md")"
fi
empty_answer="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "an empty Check cell changes nothing about which phase is due" \
  "$filled_answer" "$empty_answer"
assert_eq "...and that agreement is not vacuous — the filled checkpoint is past EXEC" "QA" "$filled_answer"
assert_why_absent "an empty Check cell does not shift the Status into the Commit column" "EXEC" "invalid status"
# The other direction, the one that fails OPEN: the loop must still see the `done` and judge the
# Commit cell, or a word in it passes as an artifact.
sed -i "s@|  | done | $REAL_HASH |@|  | done | pending |@" "$MDIR/checkpoint.md"
if grep -qF "| slice one |  | done | pending |" "$MDIR/checkpoint.md"; then
  pass "fixture: an empty Check cell before a done row whose Commit says pending"
else
  fail "empty Check, bad commit fixture" "| slice one |  | done | pending |" "$(grep -m1 '^| I1' "$MDIR/checkpoint.md")"
fi
assert_phase "a done row with an empty Check cell still has its Commit cell judged" "EXEC"
assert_why   "...and the Commit cell is refused for what it is" "EXEC" "Commit cell 'pending' is not a SHA"
mv "$MDIR/checkpoint.empty.bak" "$MDIR/checkpoint.md"

# The same collapse lived in the two other loops over checkpoint_rows: `sdd status`'s increment
# table and `sdd approve`'s listing. An empty Title cell (the column before Check) shifted the
# Check into the title, the Status into the Check and the SHA into the Status, so the table drew
# a `done` increment with the pending mark and no commit. Asserted through --no-gates, which
# prints the table without deriving a phase — this is about the reader, not the gate.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.notitle.bak"
sed -i "s@| I1 | slice one | @| I1 |  | @" "$MDIR/checkpoint.md"
if grep -qF "| I1 |  | \`true\` → 0 | done | $REAL_HASH |" "$MDIR/checkpoint.md"; then
  pass "fixture: the Title cell really is empty"
else
  fail "empty Title fixture" "a done row with an empty Title cell" "$(grep -m1 '^| I1' "$MDIR/checkpoint.md")"
fi
NT_OUT="$( cd "$FIX" && "$SDD" status "$MISSION" --no-gates 2>&1 )"
assert_eq "an empty Title cell leaves the status table reading done, with its commit" "1" \
  "$(grep -cE "^    ✓ I1 +${REAL_HASH:0:8}\$" <<< "$NT_OUT")"
assert_eq "...and an empty Title cell changes nothing about which phase is due" \
  "$filled_answer" "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
mv "$MDIR/checkpoint.notitle.bak" "$MDIR/checkpoint.md"

# --- QA --------------------------------------------------------------------
# The QA gate has TWO contracts, because there are two kinds of project.
#
# Project WITH an interface: the qa-report/qa-execution skills run and the proof is their dated
# report. Project WITHOUT one: those skills are never even called (`qa_substep` goes straight to
# sdd-qa), so demanding their report would make the gate unsatisfiable precisely when QA did the
# work and found something — there the proof is the `gate:` field of the handoff itself.
echo "== QA phase — project WITH an interface =="
sed -i 's|^E2E_CMD=""|E2E_CMD="true"\nAPP_URL="http://example.invalid"|' .sdd/config.sh
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
assert_phase "QA handoff with no report in docs/qa/reports/" "QA"
assert_why   "QA reports the missing report" "QA" "no report in"

# --- the TL;DR cap, port 2 of 3 ------------------------------------------------
# One probe per port, the rule this file already follows for the escalations: a port added without
# one is a port whose removal no assertion notices. The pair is also a restore check — the second
# half proves the fixture went back to the world the block below it assumes.
{ printf -- '---\nfase: QA\nstatus: done\n---\n## TL;DR\n'; awk 'BEGIN{for(i=1;i<=21;i++) print "l" i}'; } > "$MDIR/30-handoff-qa.md"
assert_why   "QA refuses a TL;DR over the cap, ahead of everything else it checks" "QA" "TL;DR is 21 lines"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
assert_why   "and back under the cap QA goes back to reporting the missing report" "QA" "no report in"

# PROVENANCE: ~/.claude/skills/qa-execution/assets/report-template.md:6, verbatim (only the
# `<ISO timestamp>` was made concrete). The `**Status:**` does NOT open the line and the enum
# legend comes in the comment — the two things the gate measures, and the two a fixture written
# from memory loses. That is how bug 1 was born (~US$ 15 a round in the SQ-97 pilot).
cat > "$FIX/docs/qa/reports/2026-01-01-fixture.md" <<'EOF'
# QA Run Report — 2026-01-01 — fixture
- **Started:** 2026-01-01T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pending |
EOF
assert_phase "report still open (in-progress)" "QA"
assert_why   "QA reports the unclosed report" "QA" "closed"

sed -i 's/\*\*Status:\*\* in-progress/**Status:** closed/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
assert_phase "report closed but with a Pending row in the matrix" "QA"
assert_why   "QA reports the Pending matrix" "QA" "Pending"
# COUNTED, because no-work's form (a) compares reasons word for word: a walk that settles one of
# two Pending rows must change the sentence, or the next lap reads as "nothing changed".
assert_why   "QA counts the Pending rows (one)" "QA" "still has 1 'Pending' row\\(s\\)"
sed -i 's/^| 1 | CH-one | Pending |$/&\n| 2 | CH-two | Pending |/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
if grep -qxF '| 2 | CH-two | Pending |' "$FIX/docs/qa/reports/2026-01-01-fixture.md"; then
  pass "fixture: the matrix really carries a second Pending row"
else
  fail "second Pending row fixture" "| 2 | CH-two | Pending |" "$(grep -c Pending "$FIX/docs/qa/reports/2026-01-01-fixture.md") Pending line(s)"
fi
assert_why   "QA counts the Pending rows (two)" "QA" "still has 2 'Pending' row\\(s\\)"
sed -i '/^| 2 | CH-two | Pending |$/d' "$FIX/docs/qa/reports/2026-01-01-fixture.md"

sed -i 's/| 1 | CH-one | Pending |/| 1 | CH-one | Pass |/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
# PROVENANCE: ~/.claude/skills/qa-report/assets/bug-template.md:1-3, verbatim. The legend
# `<!-- open | fixed | ... -->` is the detail that matters: it contains the word `open` even when
# the Status is `wont-fix`, so a gate grepping `Status.*open` would block a human decision not to
# fix. Without the legend in the fixture, that loosening passes green.
cat > "$FIX/docs/qa/bugs/BUG-20260101-test.md" <<'EOF'
# BUG-20260101-test: something broke
- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->
EOF
assert_phase "bug with Status: open in the registry" "QA"
assert_why   "QA reports the open bug" "QA" "Status: open|bug\(s\) with Status"

sed -i 's/\*\*Status:\*\* open/**Status:** wont-fix/' "$FIX/docs/qa/bugs/BUG-20260101-test.md"
assert_phase "wont-fix is a human decision and does not block" "REVIEW"

# Anchor 3 reads the bug's GENRE, and the unknown genre blocks.
#
# Why the genre exists at all: no agent in the pipeline may write the `Status:` line — that tree
# belongs to the qa-report/qa-execution skills (agents/sdd-qa.md, "Rules that are not negotiable"), and
# sdd-executor does not know the registry exists. So for a bug whose fix is a PRODUCT decision
# there was no path from `open` to anything else, while Anchor 3 blocked the phase for it all the
# same. Measured in 20260825-frete-cif-fob: 7 of the 12 QA sessions were in that loop, US$ 73,32.
# `Closable by: agent` still blocks, because for THAT bug the F<n> cycle does close.
#
# One file rewritten three times, so nothing but the genre line differs between the regimes. The
# `<!-- agent | human -->` legend is in every regime ON PURPOSE: the word `human` then exists in
# EVERY bug file on the machine, so an anchor like `.*human` would fail open and switch Anchor 3
# off for the whole registry — the same trap bin/sdd:587-588 already records for `closed`. With
# the legend in the fixture, that loosening turns the differential red.
GENRE_BUG="$FIX/docs/qa/bugs/BUG-20260102-genre.md"
write_genre_bug() { # write_genre_bug <the `Closable by:` line, or '' for a bug older than the field> [<body>]
  { printf '# BUG-20260102-genre: needs a call nobody in the pipeline can make\n'
    printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
    if [ -n "$1" ]; then printf -- '%s\n' "$1"; fi
    if [ -n "${2:-}" ]; then printf -- '%s\n' "$2"; fi
  } > "$GENRE_BUG"
}
# The human's decision, in the bug's own body: what agents/sdd-qa.md § 5.1 and ADR 0009 demand
# before `deferred` may be written, and what gate_QA reads since #232 (bug_decision_recorded).
GENRE_DECIDED=$'\n## Decision\n\n2026-01-02, the repo owner: mission 20260201-other pays for this fix.'

write_genre_bug '- **Closable by:** human <!-- agent | human -->'
genre_phase_human="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
genre_why_human="$(   cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"

write_genre_bug '- **Closable by:** agent <!-- agent | human -->'
genre_phase_agent="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
genre_why_agent="$(   cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"

# DIFFERENTIAL, and not two separate "the gate passed" / "the gate failed" assertions: "passed" is
# shared with every healthy regime, so on its own it distinguishes nothing (house rule, CLAUDE.md
# — an assertion whose reading a wrong branch also produces is not measuring the branch). The two
# regimes are compared against EACH OTHER, on one registry that differs by one word.
genre_reasons=same
[ "$genre_why_human" != "$genre_why_agent" ] && genre_reasons=differ
assert_eq "genre differential: human-closable passes, agent-closable blocks, reasons differ" \
  "REVIEW|QA|differ" "$genre_phase_human|$genre_phase_agent|$genre_reasons"

# The other half of the rule: the absence of the wrong branch's marker. Without it the pair above
# is satisfied by ANY two different reasons — two unrelated failures would read `differ` too.
# `grep -cF`: the marker carries `(s)`, and a BRE would read those parentheses as literal only by
# luck of the dialect.
assert_eq "only the agent-closable regime carries the blocking marker" "0|1" \
  "$( grep -cF 'with Status: open in the registry' <<< "$genre_why_human" )|$( grep -cF 'with Status: open in the registry' <<< "$genre_why_agent" )"

# Fail-safe, and the reason the default is not permissive: every bug file that already exists in
# every target repo predates this field. A missing genre reading as `human` would switch Anchor 3
# off for the entire legacy registry at once (decision 3 of the grill).
write_genre_bug ''
assert_phase "an open bug with no genre field still blocks (fail-safe for the legacy registry)" "QA"

# The genre is the WHOLE WORD, and the anchor above has no right-hand boundary — so every value that
# merely STARTS with `human` was read as the genre `human` and stopped blocking. `humano` is the
# pt-BR spelling, and this repo declares OUTPUT_LANG=pt-BR: the very translation the contract
# forbids was the one that slipped through. agents/sdd-qa.md's Language section states the opposite
# in so many words — "a translated genre is a genre the gate cannot read, and it reads as absent,
# which blocks" — so the gate was failing OPEN against its own written promise, in the PERMISSIVE
# direction that decision 3 of the grill exists to refuse. (`humans`, `humanoid` and `human-ish`
# went the same way; `Human` and `HUMAN` did not, the match being case-sensitive.)
#
# DIFFERENTIAL, on ONE LETTER: the exact genre must pass and the near-miss must block, compared
# against each other. "humano blocks" alone is satisfied by a gate that blocks everything — the
# over-broad fix — and "human passes" alone is the assertion three blocks up. The exact regime keeps
# the `<!-- agent | human -->` legend, so a fix that anchors the end of the line without allowing
# the legend after the value turns this half red instead of passing quietly.
write_genre_bug '- **Closable by:** human <!-- agent | human -->'
genre_exact="$(  cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** humano <!-- agent | human -->'
genre_prefix="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is the whole word: 'human' passes, the near-miss 'humano' still blocks" \
  "REVIEW|QA" "$genre_exact|$genre_prefix"

# ...and the genre is read from the FIELD, not from wherever the two words happen to appear. `grep
# -q` is true for ANY line of the file, so a bug whose own field says `agent` — the blocking
# default — stopped blocking as soon as its body QUOTED the human line, in a fenced block, a repro
# or a diff. Not a contrived body: `agents/sdd-qa.md` § 5.1 prints that exact line for the agent to
# copy, so a bug filed ABOUT the genre field is the likely first victim, and a registry bug is
# prose written by a skill that quotes freely.
#
# The asymmetry is what makes it a defect rather than a quirk. Its sibling anchor, `Status: open`,
# matches anywhere in the file too — but there anywhere-matching is CONSERVATIVE (it can only make
# a bug block). This is the first anchor in the gate where anywhere-matching is PERMISSIVE, and
# `bin/sdd:631-637` calls the anchor "strict about it" while being strict only against the
# enum-legend trap.
#
# DIFFERENTIAL against the genuine article: the field decides, so a real `human` FIELD passes and a
# `human` MENTION under an `agent` field does not. Asserting only that the quoting bug blocks would
# also be satisfied by a gate that blocks everything, which is the over-broad fix.
{ printf '# BUG-20260102-genre: filed about the genre field itself\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
  printf '\nThe template line this bug is about reads:\n\n```md\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
  printf '```\n'
} > "$GENRE_BUG"
genre_quoted="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is the FIELD: a bug that merely quotes the human line still blocks" \
  "REVIEW|QA" "$genre_exact|$genre_quoted"

# ...and "the FIELD" means the file's OWN field, not the first thing SHAPED like one. The fix above
# landed as `grep -m1`, and "the first field-shaped line IS the field" holds only while nothing
# above the header is shaped like the field. The regime right above breaks that itself the moment
# its repro block moves: same `Closable by: agent` field, same fenced `human` line, only the ORDER
# changed, and the gate went back to answering `registry clean` with an agent-closable bug open.
# It shipped as a declared limit in bin/sdd and in the EXEC handoff; a declared limit is still a
# fail-open, and every looseness in THIS anchor is permissive. Reproduced and closed in the REVIEW
# round of 20260826-o-laco-da-qa.
#
# DIFFERENTIAL on ORDER ALONE, plus the passing control: the two quoting fixtures carry byte-equal
# metadata and a byte-equal fenced quote, and differ only in which comes first — so a gate that
# blocked everything would take `genre_exact` red with it, and a gate that read position instead of
# the field would take the block above red. Neither half alone measures the rule.
{ printf '# BUG-20260102-genre: filed about the genre field, repro pasted first\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf '\nSteps to reproduce — the registry line that triggers it:\n\n```md\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
  printf '```\n\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_quoted_above="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is the file's OWN field: a quote ABOVE it does not become the genre" \
  "REVIEW|QA" "$genre_exact|$genre_quoted_above"

# The residue the two regimes above left declared (issue 63): a quote parked above the header and
# NOT fenced — bare prose opening with `- **Closable by:** human` — still read as the field, because
# the extractor took the first field-shaped line outside a fence. The genre is now read from the
# HEADER: the first `Closable by:` after the first unfenced `Status:`, inside the same contiguous
# block of `- **X:**` lines. A field before the Status, or below the block, is absent — and absent
# blocks, the safe side. Differential against `genre_exact`, as above.
{ printf '# BUG-20260102-genre: bare prose quoting the human line above the header\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
  printf '\nThat line is what this bug is about. The header:\n\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_prose_above="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is read from the Status block: an unfenced quote above the header does not become the genre" \
  "REVIEW|QA" "$genre_exact|$genre_prose_above"
{ printf '# BUG-20260102-genre: a legacy header with no genre field\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Severity:** Medium\n'
  printf '\nA later paragraph quotes the template line, unfenced:\n\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_later_block="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is read from the Status block: a field-shaped line in a later block does not become the genre" \
  "REVIEW|QA" "$genre_exact|$genre_later_block"
# A WHOLE header quoted inside a fence above the real one. Green before the fix too — and it is the
# regime that keeps the fence rule measured once the genre is read from the Status block: without
# it, dropping the fence handling leaves every other regime above blocking, since the quoted
# `Status:` line is what opens the block.
{ printf '# BUG-20260102-genre: the repro quotes a whole header\n'
  printf '\nThe header that triggers it:\n\n```md\n'
  printf -- '- **Status:** open\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
  printf '```\n\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_fenced_header="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a whole header quoted inside a fence above the real one does not become the genre" \
  "REVIEW|QA" "$genre_exact|$genre_fenced_header"
# ...and that fence closes only on its OWN delimiter (#239), the CommonMark rule gate_DOCS already
# read: one FENCE_AWK for the three readers since then. A `~~~` inside a backtick fence, or a run
# shorter than the opening one, toggled the fence off, and the quoted header below it became the genre.
for genre_fence_rule in tilde shorter; do
  case "$genre_fence_rule" in
    tilde)   genre_fence_open='```md\n~~~\n';  genre_fence_close='```'
             genre_fence_name='a ~~~ inside a backtick fence does not close it' ;;
    shorter) genre_fence_open='````md\n```\n'; genre_fence_close='````'
             genre_fence_name='a shorter run does not close a longer fence' ;;
  esac
  { printf '# BUG-20260102-genre: the repro quotes a whole header\n'
    printf '\nThe header that triggers it:\n\n'"$genre_fence_open"
    printf -- '- **Status:** open\n'
    printf -- '- **Closable by:** human <!-- agent | human -->\n'
    printf '%s\n\n' "$genre_fence_close"
    printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
    printf -- '- **Closable by:** agent <!-- agent | human -->\n'
  } > "$GENRE_BUG"
  assert_eq "fence: $genre_fence_name — a quoted header does not become the genre" \
    "REVIEW|QA" "$genre_exact|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
done
# The control of the pair: a CLOSED fence quoting an agent header, the real human header below it.
# Every fenced world above expects a block, so a fence that never closes would pass them all; here
# it hides the real header, the genre goes absent, and the bug blocks.
{ printf '# BUG-20260102-genre: the repro quotes an agent header\n'
  printf '\nThe header that triggers it:\n\n```md\n'
  printf -- '- **Status:** open\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
  printf '```\n\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
} > "$GENRE_BUG"
assert_eq "fence: after a closed fence quoting an agent header the real human header is the genre" \
  "REVIEW|REVIEW" "$genre_exact|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"

# Four more rules of the same anchor, one regime each. All four were found by an adversarial
# sabotage pass in the REVIEW round of 20260826-o-laco-da-qa: each was degraded in turn and
# `./tests/run-all.sh` stayed GREEN, which by the house rule makes them rules without a probe. In
# THIS anchor that is never neutral — bin/sdd's own comment calls it "the first anchor in the gate
# where a loose match is PERMISSIVE, so every looseness here fails OPEN" — so each was a fail-open
# waiting for a bug body shaped that way. They are separate regimes and not one because they fail
# open INDEPENDENTLY: a single fixture would let three of them rot behind the fourth.
#
# Every one keeps `$genre_exact` as the passing control, for the same reason as the blocks above:
# a gate that blocked everything satisfies "it blocks" and would take the control red instead.

# (a) The genre is LOWERCASE. check-gates.sh asserted this in a COMMENT — "`Human` and `HUMAN` did
# not, the match being case-sensitive" — and nothing measured it: turning `grep -qE` into `grep
# -qiE` left the whole suite green while `Human` and `HUMAN` went from blocking to passing. A
# comment that states a measured property is not a measurement — the same rule this repo already
# applies to a comment claiming parity between two programs, where only a differential assertion
# counts as proof. This is the assertion that comment was standing in for.
write_genre_bug '- **Closable by:** Human <!-- agent | human -->'
genre_case="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the genre is lowercase: the capitalised 'Human' reads as absent and still blocks" \
  "REVIEW|QA" "$genre_exact|$genre_case"

# (b) The FIRST field-shaped line outside a fence wins, and the extractor stops there. Without the
# `exit`, every unfenced field-shaped line is printed and the match runs over a MULTI-LINE
# `genre_line` — so `grep -q`, true for any line it is given, goes back to answering "human" for a
# file whose own field says `agent`. That is the very defect the F1 increment closed, re-entering
# through the extractor instead of through the matcher.
{ printf '# BUG-20260102-genre: two field-shaped lines, neither fenced\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
  printf '\nA later paragraph repeats the line without fencing it:\n\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_second="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the FIRST unfenced field wins: a second field-shaped line later does not override it" \
  "REVIEW|QA" "$genre_exact|$genre_second"

# (c) BOTH fence spellings. GFM fences with ``` or with ~~~, and the extractor has to know both:
# knowing only ``` leaves a ~~~-fenced quote counting as an ordinary line, which puts the defect
# straight back for any bug filed with the other spelling. The quote is a WHOLE header above the
# real one: since issue 63 the blank line under the Status line closed the header block before the
# old body ever reached its fence, so it blocked with or without the fence — the sabotage pass of
# #239 found a FENCE_AWK that knew only backticks leaving it green.
{ printf '# BUG-20260102-genre: the repro is fenced with tildes\n'
  printf '\nSteps to reproduce:\n\n~~~md\n'
  printf -- '- **Status:** open\n'
  printf -- '- **Closable by:** human <!-- agent | human -->\n'
  printf '~~~\n\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_tilde="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a ~~~ fence hides the quote just as a \`\`\` fence does" \
  "REVIEW|QA" "$genre_exact|$genre_tilde"

# (d) The field starts at COLUMN ZERO. An indented `- **Closable by:** human` is a nested list
# item or an indented code block — body, never the header — and admitting leading whitespace lets
# any of them become the genre. Strict here for the same reason ABSENT blocks: in this anchor the
# loose reading is the permissive one.
#
# ⚠️ DECLARED REDUNDANCY, and this assertion is a PROPERTY probe rather than a rule probe — said
# out loud because the difference is exactly what the sabotage pass is for. The column-zero rule is
# enforced TWICE: once by the awk extractor's `/^-/` and once by the matcher's own `^\-`. Degrading
# either ALONE leaves the bug blocking, so neither has a probe of its own here. Measured, all four
# corners, on this very fixture:
#
#     awk strict + grep strict -> BLOCKS      awk LOOSE + grep strict -> BLOCKS
#     awk strict + grep LOOSE  -> BLOCKS      awk LOOSE + grep LOOSE  -> PASSES
#
# So the assertion is not vacuous — it is red in the one world where the property is actually
# gone — but nobody should read it as pinning the awk anchor. By the D15 admission rule a
# redundancy that is WRITTEN DOWN stops being debt; an unwritten one is the fail-open the rule
# exists to separate from it. If a later change removes one of the two anchors, this assertion
# will still pass, and that is the cost being declared here.
{ printf '# BUG-20260102-genre: the quote is indented, not fenced\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf '\nQuoted inside a nested list:\n\n'
  printf -- '  - **Closable by:** human <!-- agent | human -->\n'
  printf '\n'
  printf -- '- **Closable by:** agent <!-- agent | human -->\n'
} > "$GENRE_BUG"
genre_indented="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the field starts at column zero: an indented quote does not become the genre" \
  "REVIEW|QA" "$genre_exact|$genre_indented"

# --- the THIRD genre: `deferred`, visible and not blocking -------------------------------------
# Two values forced two different questions into one answer. ADR 0006 modelled "who CAN close" —
# agent or human — and on SQ-129 the question was "who PAYS": a human decided four bugs (383df146,
# a `## Decisao` section in each body) that an agent CAN close and that mission would not pay for.
# Neither value fitted. `agent` put all four back in front of the gate of a mission in flight;
# `human` is the value that never blocks, so it became the hiding place — and the swap back turned
# into a manual increment of the next mission. ADR 0009 amends 0006 with the third answer.
#
# The objection 0006 raised against narrowing this anchor was that debt "ages out of sight". The
# answer here is VISIBILITY, not silence: `deferred` skips the count exactly as `human` does, and
# the reason NAMES every deferred bug on every evaluation.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' "$GENRE_DECIDED"
genre_phase_deferred="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
genre_why_deferred="$(   cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"

# ⭐ DIFFERENTIAL against `human`, on one word of one line, and the two terms are what make it
# mean anything. SAME verdict — deferred does not block, which is the whole point — and a
# DIFFERENT reason, because a value that behaved exactly like `human` would be `human` with extra
# steps, and the debt would age out of sight just as ADR 0006 warned. The name of the bug is the
# difference: it appears in the deferred reason and in no other regime.
assert_eq "deferred passes and the reason names the bug, where human passes silently" \
  "REVIEW|REVIEW|named:1|human-named:0" \
  "$genre_phase_human|$genre_phase_deferred|named:$( grep -cF 'BUG-20260102-genre' <<< "$genre_why_deferred" )|human-named:$( grep -cF 'BUG-20260102-genre' <<< "$genre_why_human" )"
# ...and it is not the BLOCKING reason wearing a new coat: the marker two assertions above read
# (`with Status: open in the registry`) must be absent, or "deferred passes" would be satisfied by
# a gate that failed and said so politely.
assert_eq "the deferred reason is the passing one, not the blocking one reworded" "0" \
  "$( grep -cF 'with Status: open in the registry' <<< "$genre_why_deferred" )"

# The three blindages are INHERITED, not re-granted — the extractor did not change and the matcher
# gained one alternative. Inherited is a claim, though, and this file's rule is that a claim about
# behaviour is written as an assertion. Each of the three fail-opens the anchor already paid for,
# re-run with the NEW value; `$genre_exact` stays the passing control so a gate that blocked
# everything takes it red instead of passing these quietly. Each carries the human's DECISION
# (#232): without it the deferred arm blocks on its own and these worlds would stop measuring the
# genre — measured, QA_bug_genre_deferred_prefix went uncaught until they carried it.
write_genre_bug '- **Closable by:** deferredly <!-- agent | human | deferred -->' "$GENRE_DECIDED"
genre_deferred_prefix="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "deferred is the whole word too: the near-miss 'deferredly' still blocks" \
  "REVIEW|QA" "$genre_exact|$genre_deferred_prefix"
{ printf '# BUG-20260102-genre: filed about the deferred genre, repro fenced\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** agent <!-- agent | human | deferred -->\n'
  printf '\nThe line this bug is about reads:\n\n```md\n'
  printf -- '- **Closable by:** deferred <!-- agent | human | deferred -->\n'
  printf '```\n'
  printf -- '%s\n' "$GENRE_DECIDED"
} > "$GENRE_BUG"
genre_deferred_fenced="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a fenced 'deferred' quote does not become the genre either" \
  "REVIEW|QA" "$genre_exact|$genre_deferred_fenced"
{ printf '# BUG-20260102-genre: the deferred repro is pasted above the metadata\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf '\nSteps to reproduce:\n\n```md\n'
  printf -- '- **Closable by:** deferred <!-- agent | human | deferred -->\n'
  printf '```\n\n'
  printf -- '- **Closable by:** agent <!-- agent | human | deferred -->\n'
  printf -- '%s\n' "$GENRE_DECIDED"
} > "$GENRE_BUG"
genre_deferred_above="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a 'deferred' quote ABOVE the field does not become the genre either" \
  "REVIEW|QA" "$genre_exact|$genre_deferred_above"

# #232: `deferred` is the human's decision, and the decision has to be WRITTEN in the bug's body —
# a `## Decision` / `## Decisao` section, which agents/sdd-qa.md § 5.1 and ADR 0009 demanded and
# nothing read. Measured on sales_quote (20261005-mascaras-ncm-e-painel): a qa-execution session
# deferred a bug "because the fix lives in the TODO", with no decision, and the gate passed it. The
# field alone is a label; the section is the artifact. Without it the bug counts as `agent`.
#
# DIFFERENTIAL on one paragraph: the same bug, the same `deferred` field, with and without the
# section. "undecided blocks" alone is satisfied by a gate that blocks every deferred bug — the
# over-broad fix the passing half takes red — and the third term demands the BLOCKING reason name
# the bug as undecided, or the operator reads "an agent could close it" and nothing about why the
# deferral did not count.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' "$GENRE_DECIDED"
genre_decided="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->'
genre_undecided="$(     cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
genre_why_undecided="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
assert_eq "deferred with no '## Decision' section counts as agent: it blocks, and the reason names it" \
  "REVIEW|QA|named:1" \
  "$genre_decided|$genre_undecided|named:$( grep -cF "with no dated '## Decision' section in the body count as agent: BUG-20260102-genre" <<< "$genre_why_undecided" )"
# The pt-BR headings the targets write, measured on 2026-10-06: sales_quote spells it with a tilde
# (`## Decis\303\243o`, octal bytes, 17 headings in 4 shapes: alone, `— <date>`, `(<date>, <who>)`,
# and a qualifier before the date); lighthouse_project writes `## Decisao`. The tilde is written as
# octal bytes: mawk reads bytes, and the match is the ASCII PREFIX `## Decis` for exactly that reason.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decis\303\243o \342\200\224 2026-08-26\n\nThe repo owner: another mission pays.')"
genre_decided_tilde="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decisao\n\n2026-09-22, the repo owner.')"
genre_decided_ascii="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the pt-BR decision headings count: the tilde spelling with a date, and '## Decisao', both pass" \
  "REVIEW|REVIEW" "$genre_decided_tilde|$genre_decided_ascii"
# A heading QUOTED inside a fence is not the decision, the same rule the genre field already obeys:
# a bug filed about this very rule pastes the heading in its repro. `$genre_decided` is the passing
# control, so a gate that blocked every deferred bug turns this red instead of passing it. The quoted
# section carries a date, so the fence is the only thing refusing it: undated, a reader that stopped
# tracking fences would still block on the missing date and the probe would prove nothing.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\nThe template reads:\n\n```md\n## Decision\n\n2026-01-02, the repo owner.\n```')"
genre_decision_fenced="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a '## Decision' heading inside a fence is not the decision: the bug blocks" \
  "REVIEW|QA" "$genre_decided|$genre_decision_fenced"
# ...and that fence closes only on its OWN delimiter (#239): a `~~~` inside a backtick fence, or a
# run shorter than the opening one, toggled it off, and the quoted dated heading counted.
for decision_fence_rule in tilde shorter; do
  case "$decision_fence_rule" in
    tilde)   decision_fence_open='```md\n~~~\n';  decision_fence_close='```'
             decision_fence_name='a ~~~ inside a backtick fence does not close it' ;;
    shorter) decision_fence_open='````md\n```\n'; decision_fence_close='````'
             decision_fence_name='a shorter run does not close a longer fence' ;;
  esac
  write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
    "$(printf '\nThe template reads:\n\n'"$decision_fence_open"'## Decision\n\n2026-01-02, the repo owner.\n'"$decision_fence_close")"
  assert_eq "fence: $decision_fence_name — a quoted dated decision does not count" \
    "REVIEW|QA" "$genre_decided|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
done
# The control: a CLOSED example fence, then the real dated decision. A fence that never closes
# swallows the decision and the bug blocks.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\nThe template reads:\n\n```md\nthe example\n```')$GENRE_DECIDED"
assert_eq "fence: after a closed example fence the real dated decision counts — the bug passes" \
  "REVIEW|REVIEW" "$genre_decided|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
# ...and in a file written with CRLF line endings (final review of batch 6): the closing line is the run
# and a CR, and a close that demanded nothing but blanks after the run never came — the fence ran to the
# end of the file, swallowed the real decision, and a decided bug blocked. The loose toggle closed there.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\nThe template reads:\n\n```md\nthe example\n```')$GENRE_DECIDED"
sed -i 's/$/\r/' "$GENRE_BUG"
assert_eq "a bug written with CRLF line endings closes its example fence — the real dated decision counts" \
  "REVIEW|REVIEW|1" "$genre_decided|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c $'\r$' "$GENRE_BUG" | grep -c '^[1-9]')"
# Two more rules of FENCE_AWK that only these worlds measure (the sabotage pass of #239): a fence
# opened with tildes hides what it quotes, and a closing line indented by a few blanks still closes
# (CommonMark lets the closing fence carry up to three) — read with its blanks, it never closed and
# swallowed the real decision.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\nThe template reads:\n\n~~~md\n## Decision\n\n2026-01-02, the repo owner.\n~~~')"
assert_eq "a ~~~ fence hides a quoted dated decision just as a backtick fence does" \
  "REVIEW|QA" "$genre_decided|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\nThe template reads:\n\n```md\nthe example\n  ```')$GENRE_DECIDED"
assert_eq "an example fence whose closing line is indented still closes — the real dated decision counts" \
  "REVIEW|REVIEW" "$genre_decided|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
# `## Decisions for a Human` is the qa-execution skill's heading for questions still OPEN
# (~/.claude/skills/qa-execution/assets/report-template.md) — the opposite of a decision, and it
# starts with the same eight bytes. The plural is refused by name. Dated, here and in the pt-BR pair
# below, for the fence world's reason: the name is then the only thing refusing it.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decisions for a Human\n\n- Should the fix wait for the next mission? (asked 2026-10-06)')"
genre_decision_pending="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a '## Decisions for a Human' heading is a pending question, not the decision: the bug blocks" \
  "REVIEW|QA" "$genre_decided|$genre_decision_pending"
# The same question in pt-BR (final review of 20261006-lote-5-o-que-o-lote-4-deixou): a pt-BR session
# translates that heading, and `## Decis\303\265es pendentes` or `## Decisoes pendentes` open
# with the same eight bytes. Without them in the refusal the plural read as decided and `deferred`
# passed — the fail-open #232 closed, by another spelling. Octal bytes, as in the tilde world above.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decis\303\265es pendentes\n\n- Does another mission pay for it? (2026-10-06)')"
genre_decision_pending_tilde="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decisoes pendentes\n\n- Does another mission pay for it? (2026-10-06)')"
genre_decision_pending_ascii="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "the pt-BR plural decision headings are pending questions too: with or without the tilde, the bug blocks" \
  "REVIEW|QA|QA" "$genre_decided|$genre_decision_pending_tilde|$genre_decision_pending_ascii"
# A decision section with no DATE is a heading, not the decision (Codex review of PR #237): agents/
# sdd-qa.md § 5.1 and ADR 0009 demand the section carry the date and who decided, and a bare
# `## Decision`, or one whose only text is the deferral itself, passed as decided. The date is the
# half of that contract a reader can measure (`YYYY-MM-DD`, in the heading or under it, outside any
# fence); who decided is not, and stays the session's duty. Measured on 2026-10-06: the 18 decision
# sections the targets wrote (17 in sales_quote, 1 in lighthouse_project) all carry one. Three worlds
# against the decided control — the bare heading, the undated text, and a date that lives only in a
# LATER section: the section ends at the next level-2 heading, or any date below would vouch for it.
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' "$(printf '\n## Decision')"
genre_decision_bare="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decision\n\nThe repo owner: another mission pays.')"
genre_decision_undated="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' \
  "$(printf '\n## Decision\n\nThe repo owner: another mission pays.\n\n## Evidence\n\nSeen again on 2026-10-01.')"
genre_decision_date_below="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "a decision section with no date is not the decision: bare, undated, or dated only in a later section, the bug blocks" \
  "REVIEW|QA|QA|QA" "$genre_decided|$genre_decision_bare|$genre_decision_undated|$genre_decision_date_below"

# TWO deferred bugs at once, which is the only regime that exercises the JOIN. Every probe above
# holds exactly one, and `deferred_names="${deferred_names:+$deferred_names, }${bugname%.md}"` is
# the one line that has to put a `, ` between two names and no comma before the first — a defect
# there (doubled separator, leading comma, one name winning) is invisible at N=1.
#
# The join is asserted as ONE alternation over both orderings rather than as two `grep -c` terms,
# because the registry is walked in `grep -rl` order, which is the filesystem's and not ours:
# demanding a fixed order would make this assertion a statement about readdir. Both orderings
# name the property — two names, one separator, nothing between them — and neither is satisfied
# by a reason that merely contains both names somewhere.
GENRE_BUG2="$FIX/docs/qa/bugs/BUG-20260103-genre-two.md"
write_genre_bug '- **Closable by:** deferred <!-- agent | human | deferred -->' "$GENRE_DECIDED"
{ printf '# BUG-20260103-genre-two: a second bug the same human decided\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** deferred <!-- agent | human | deferred -->\n'
  printf -- '%s\n' "$GENRE_DECIDED"
} > "$GENRE_BUG2"
genre_why_two="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
assert_eq "two deferred bugs are counted as two and joined by ', ' — the N>1 regime" \
  "count:1 joined:1" \
  "count:$( grep -cF '2 deferred (visible, not blocking)' <<< "$genre_why_two" ) joined:$( grep -cE 'BUG-20260102-genre, BUG-20260103-genre-two|BUG-20260103-genre-two, BUG-20260102-genre' <<< "$genre_why_two" )"
rm -f "$GENRE_BUG2"

rm -f "$GENRE_BUG"

# The QA site of latest_matching(), which the r10 fixture below does NOT cover: that one pins the
# REVIEW glob (`40-review-r*.md`), and for three rounds the runner comment claimed on top of it
# that "version order keeps the dated names in the order plain sort gave them, so the qa call sites
# are unaffected". That is a "X answers the same as Y" claim, which this repo requires to be a
# DIFFERENTIAL assertion — and the claim was simply false. Measured on two same-day reports:
#
#   plain sort | tail -1  ->  2026-01-01-fixture.md
#   sort -V    | tail -1  ->  2026-01-01-fixture-final.md
#
# because filevercmp special-cases the `.md` suffix and compares the stems, where plain sort
# compares `-` (0x2D) against `.` (0x2E) and puts `-final` FIRST. Drop the suffix and the two
# orders agree again, which is exactly why reading the code convinced three sessions in a row.
# The QA reports are named `<YYYY-MM-DD>-<scope>.md` by the qa-execution skill, so a same-day pair
# is the ordinary multi-round shape, not a corner case.
#
# The fixture is the smallest one that separates the two orders at THIS call site: the older name
# is the closed/Pass report, the version-ordered pick is a second one still in-progress. A
# lexicographic runner reads the green report and advances to REVIEW; the version-ordering runner
# stays in QA naming the report that actually is not done.
cat > "$FIX/docs/qa/reports/2026-01-01-fixture-final.md" <<'EOF'
# QA Run Report — 2026-01-01 — fixture final round
- **Started:** 2026-01-01T18:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pending |
EOF
assert_phase "two reports the same day: the pick is by version, not by alphabet" "QA"
assert_why   "QA quotes the version-ordered report" "QA" "2026-01-01-fixture-final\.md"
# `2026-01-01-fixture\.md` and not a looser stem: the version-ordered name is
# `2026-01-01-fixture-final.md`, which does NOT contain `2026-01-01-fixture.md`, so this pattern
# fires on the lexicographic pick and only on it. The first draft anchored on `…fixture\.md is`
# and stayed green under the broken runner — an absence assertion that distinguishes nothing.
assert_why_absent "the lexicographic pick is not the file the gate read" "QA" "2026-01-01-fixture\.md"
rm -f "$FIX/docs/qa/reports/2026-01-01-fixture-final.md"
assert_phase "with the later report gone the gate advances again" "REVIEW"

# --- WHOSE report: the mission's, not the newest in the tree ----------------------------------
# Anchor 1 used to pick `latest_matching reports/*.md`, and nothing tied that file to the mission.
# Measured in the judge's window: in SQ-146 the newest report was SQ-143's, the sub-step answered
# `close` and the QA skills never ran; in LH-4 the handoff's own `gate:` says the report it closed
# on was an older mission's. The rule (ADR 0013): the report belongs to the mission when the
# mission branch ADDED it (merge-base..HEAD) or it is new in the tree; an empty range (a mission on
# the base, or already merged) keeps the answer every block above this one measured.
#
# Everything above ran ON the base, which is the empty range — the fallback proved by the whole
# QA block staying green. Here the fixture lands on main and a mission branch is cut from it.
# A SECOND, older base report lands with it: the rename-limit world below needs two edited renames
# of base reports in one change, and it is older, so every "newest" above and below is unchanged.
cp "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$FIX/docs/qa/reports/2026-01-00-fixture-older.md"
git add -A && git commit -qm "chore: the QA fixture lands on the base" >/dev/null
git checkout -q -b missao/qa-report-owner
# The branch EDITS the base report instead of adding one: a mission that touches another
# mission's report does not become its owner. Held twice since review r4: the read never lists an
# edit (`--diff-filter=AR`), and a path the base already has is never new.
printf '<!-- touched on the mission branch -->\n' >> "$FIX/docs/qa/reports/2026-01-01-fixture.md"
git add -A && git commit -qm "chore: the mission edits the base report" >/dev/null
qa_owner_why="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
qa_owner_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
# The refusal says "is not one this branch added", and not "was added before the branch": the
# second is true of this fixture and false of a report git ignores, which is also refused here.
assert_eq "QA gate refuses a closed report added before the mission branch" "QA|1" \
  "$qa_owner_phase|$(grep -c 'is not one this branch added' <<< "$qa_owner_why")"
# The new reason names the file it refused, so the human reads which report was someone else's.
assert_why "the refusal names the report that belongs to the base" "QA" "the newest, 2026-01-01-fixture\.md"
# RENAMING another mission's report does not make it this mission's either (review r2 of the
# codereview fixes, reproduced in a scratch repo): with rename detection off, `git mv` of the base
# report is a delete plus an ADD, and the add read as the mission's own — ADR 0013's fail-open back
# through a rename. Ownership follows the rename chain instead: a rename carries it only from a
# path the mission already owned. The newer name makes the renamed file the pick if it counted.
# Detection switched OFF in the config for both reads, as a user's may be: the runner asks for it
# explicitly (`-M`, `--find-renames`), and a runner that left it to the config reads D + A here.
git config diff.renames false; git config status.renames false
git mv "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$FIX/docs/qa/reports/2026-01-09-fixture-renamed.md"
assert_eq "a report of the base renamed in the index is not the mission's" "QA|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'is not one this branch added' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )")"
git commit -qm "chore: the mission renames the base report" >/dev/null
assert_eq "a report of the base renamed in a commit is not the mission's" "QA|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'is not one this branch added' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )")"
git reset -q --hard HEAD~1
git config --unset diff.renames; git config --unset status.renames
# A staged COPY is a new path, as the log reads it (`-M` without `-C` shows it as an add): with
# status.renames=copies in the user's config, the mission's new report staged beside an edit of the
# base one reads `C new old`, and it was refused (review r3, reproduced). Owned, like the log.
git config status.renames copies
printf '<!-- touched again -->\n' >> "$FIX/docs/qa/reports/2026-01-01-fixture.md"
cp "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$FIX/docs/qa/reports/2026-01-02-fixture-copied.md"
git add -A
# FLOOR: the copy arm is only measured if git really prints `C` for it here.
copy_status="$(git status --porcelain -z -uall --find-renames -- docs/qa/reports/ | tr '\0' '\n')"
assert_eq "git stages the mission's new report as a copy here, so the probe below measures that arm" "1" \
  "$(grep -c '^C.*2026-01-02-fixture-copied\.md$' <<< "$copy_status")"
assert_phase "a report git stages as a copy is the mission's, as the log would read it" "REVIEW"
git reset -q --hard
git config --unset status.renames

# FOUR MORE ROADS to another mission's report, each reproduced by review r4 of the codereview fixes:
# the mission has no report of its own here, so every one must still read "not one this branch
# added". What they share is the state the function now keeps: the mission's commits are HEAD --not
# the local AND remote base, and a path the base already has is never new.
qa_refused() { # qa_refused <assertion name>
  assert_eq "$1" "QA|1" \
    "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'is not one this branch added' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )")"
}
# (a) The base moved on upstream, the branch PULLED it, and the local base stayed where the ticket
#     flow left it: merge-base(local, HEAD)..HEAD held every report merged upstream since.
QA_REMOTE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-qa-remote-XXXXXX")"
git init -q --bare "$QA_REMOTE/origin.git"
git remote add origin "$QA_REMOTE/origin.git"
git push -q origin main 2>/dev/null
git clone -q -b main "$QA_REMOTE/origin.git" "$QA_REMOTE/peer" 2>/dev/null
cat > "$QA_REMOTE/peer/docs/qa/reports/2026-01-05-fixture-upstream.md" <<'EOF'
# QA Run Report — 2026-01-05 — another mission, merged upstream
- **Started:** 2026-01-05T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git -C "$QA_REMOTE/peer" add -A
git -C "$QA_REMOTE/peer" -c user.email=peer@example.com -c user.name=peer commit -qm "another mission's report"
git -C "$QA_REMOTE/peer" push -q origin main 2>/dev/null
git fetch -q origin
git merge -q --no-edit origin/main >/dev/null
qa_refused "a report another mission merged upstream, pulled into the branch, is not the mission's"
git reset -q --hard HEAD~1
git remote remove origin
rm -rf "$QA_REMOTE"
# (b) Deleted and brought back (a revert): the add is of a path the base already has.
git rm -q "$FIX/docs/qa/reports/2026-01-01-fixture.md"
git commit -qm "chore: the mission deletes the base report" >/dev/null
git revert --no-edit HEAD >/dev/null
qa_refused "a report of the base deleted and restored in commits is not the mission's"
git reset -q --hard HEAD~2
# (c) Untracked by `git rm --cached`: `D ` plus `??` for a path the base already has.
git rm -q --cached "$FIX/docs/qa/reports/2026-01-01-fixture.md"
qa_refused "a report of the base untracked in the index is not the mission's"
git reset -q
# (b') and (c') The same two shapes with the report GONE from the base tip: the base deleted it
#     after the fork. No tip holds the path, so tip_add_carries_mission answers 0 and the merge-base
#     test is the ONLY guard. In (b) and (c) above the tip test refuses too — since 79b6f93 it asks
#     for the mission's progress, which the base commit that added this report does not move — so
#     blinding the merge-base test there changed nothing, and QA_report_log_base_blind and
#     QA_report_tree_base_blind survived the first catalogue of PR #222. main comes back at the end:
#     every world below reads the base as it was.
qa_base_tip="$(git rev-parse main)"
git checkout -q main
git rm -q "$FIX/docs/qa/reports/2026-01-01-fixture.md"
git commit -qm "chore: the base deletes its report after the fork" >/dev/null
git checkout -q missao/qa-report-owner
git rm -q "$FIX/docs/qa/reports/2026-01-01-fixture.md"
git commit -qm "chore: the mission deletes the base report" >/dev/null
git revert --no-edit HEAD >/dev/null
qa_refused "a report of the base, gone from the base tip, deleted and restored in commits is not the mission's"
git reset -q --hard HEAD~2
git rm -q --cached "$FIX/docs/qa/reports/2026-01-01-fixture.md"
qa_refused "a report of the base, gone from the base tip, untracked in the index is not the mission's"
git reset -q
git branch -q -f main "$qa_base_tip"
# (d) A NEW file with the base report's name, one directory down: owned, but not a direct child of
#     reports/ — a `-e` in place of `-ef` read it as the base report beside it.
mkdir -p "$FIX/docs/qa/reports/archive"
cp "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$FIX/docs/qa/reports/archive/2026-01-01-fixture.md"
git add -A && git commit -qm "chore: the mission archives a copy one directory down" >/dev/null
qa_refused "a mission file one directory below reports/ does not stand in for the base report"
git reset -q --hard HEAD~1
# (e) The base PULLED from a remote the local base TRACKS under another name (`upstream`, no
#     `origin`): the upstream ref is a base ref too (review r5).
QA_REMOTE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-qa-remote-XXXXXX")"
git init -q --bare "$QA_REMOTE/up.git"
git remote add upstream "$QA_REMOTE/up.git"
git push -q upstream main 2>/dev/null
git branch -q --set-upstream-to=upstream/main main
git clone -q -b main "$QA_REMOTE/up.git" "$QA_REMOTE/peer" 2>/dev/null
cp "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$QA_REMOTE/peer/docs/qa/reports/2026-01-05-fixture-upstream.md"
git -C "$QA_REMOTE/peer" add -A
git -C "$QA_REMOTE/peer" -c user.email=peer@example.com -c user.name=peer commit -qm "another mission's report"
git -C "$QA_REMOTE/peer" push -q origin main 2>/dev/null
git fetch -q upstream
git merge -q --no-edit upstream/main >/dev/null
qa_refused "a report pulled from the remote the base tracks, under any name, is not the mission's"
git reset -q --hard HEAD~1
git branch -q --unset-upstream main
git remote remove upstream
rm -rf "$QA_REMOTE"
# (f) Two base reports renamed WITH edits in one change, past a rename limit of 1 in the user's
#     config: git skips detection and reads two adds, which counted (review r5). Both reads pin the
#     limit to 0. FLOOR: an unpinned status really reads adds here, or the world measures nothing.
git config diff.renameLimit 1; git config status.renameLimit 1
git mv "$FIX/docs/qa/reports/2026-01-00-fixture-older.md" "$FIX/docs/qa/reports/2026-01-10-fixture-a.md"
git mv "$FIX/docs/qa/reports/2026-01-01-fixture.md" "$FIX/docs/qa/reports/2026-01-11-fixture-b.md"
printf '<!-- edited -->\n' >> "$FIX/docs/qa/reports/2026-01-10-fixture-a.md"
printf '<!-- edited -->\n' >> "$FIX/docs/qa/reports/2026-01-11-fixture-b.md"
git add -A
limit_status="$(git status --porcelain -z -uall --find-renames -- docs/qa/reports/ | tr '\0' '\n')"
assert_eq "an unpinned status reads the two edited renames as adds here, so the world is measured" "2" \
  "$(grep -c '^A ' <<< "$limit_status")"
qa_refused "two base reports renamed with edits, past the user's rename limit, in the index"
git commit -qm "chore: the mission renames two base reports with edits" >/dev/null
qa_refused "two base reports renamed with edits, past the user's rename limit, in a commit"
git reset -q --hard HEAD~1
git config --unset diff.renameLimit; git config --unset status.renameLimit
# (g) NOTHING TO MEASURE AGAINST ⇒ the answer from before the rule: no base ref resolves, or none
#     shares history with HEAD (a shallow clone, unrelated histories). Replaying the whole history
#     instead read every report ever added as the mission's (review r5). The witness is a report
#     git IGNORES: the old answer (the newest file on disk) reads it, a replay never sees it.
printf 'docs/qa/reports/2026-01-12-fixture-ignored.md\n' >> "$FIX/.git/info/exclude"
cat > "$FIX/docs/qa/reports/2026-01-12-fixture-ignored.md" <<'EOF'
# QA Run Report — 2026-01-12 — fixture ignored
- **Started:** 2026-01-12T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
cp .sdd/config.sh "$SDD_STATE_FIX/qa-nobase-config.sh"
sed -i 's/^DEFAULT_BRANCH=.*/DEFAULT_BRANCH="no-such-base"/' .sdd/config.sh
assert_why "with no base ref that resolves, QA reads the tree as before" "QA" \
  "report 2026-01-12-fixture-ignored\.md is not 'closed'"
qa_orphan="$(git commit-tree "$(git mktree < /dev/null)" -m "an unrelated history")"
git branch -q qa-orphan-base "$qa_orphan"
sed -i 's/^DEFAULT_BRANCH=.*/DEFAULT_BRANCH="qa-orphan-base"/' .sdd/config.sh
assert_why "with a base that shares no history with HEAD, QA reads the tree as before" "QA" \
  "report 2026-01-12-fixture-ignored\.md is not 'closed'"
cp "$SDD_STATE_FIX/qa-nobase-config.sh" .sdd/config.sh
git branch -q -D qa-orphan-base
rm -f "$FIX/docs/qa/reports/2026-01-12-fixture-ignored.md"
sed -i '/2026-01-12-fixture-ignored/d' "$FIX/.git/info/exclude"
# (h) A report that landed on the base AFTER the fork, brought from the base tip: new to the
#     merge-base, so it counted (the residue ADR 0013 declared; reproduced in a scratch repo by the
#     lote-4 gemba). The question is structural since ADR 0015 §3: the base commit that ADDED the
#     path carries THIS mission's handoff dir? Another mission's squash carries ITS own dir, and
#     the mission's own squash, read from its branch after a fetch, carries this one — the world
#     right below is the control, and the two differ in nothing else.
qa_tip_main="$(git rev-parse main)"
git checkout -q main
mkdir -p "$FIX/docs/handoffs/20260102-other"
printf 'other mission\n' > "$FIX/docs/handoffs/20260102-other/checkpoint-notas.md"
cat > "$FIX/docs/qa/reports/2026-01-13-fixture-other.md" <<'EOF'
# QA Run Report — 2026-01-13 — another mission, squash-merged after the fork
- **Started:** 2026-01-13T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "another mission (squash)" >/dev/null
git checkout -q missao/qa-report-owner
git checkout main -- docs/qa/reports/2026-01-13-fixture-other.md
qa_refused "another mission's report staged from the base tip is not the mission's"
git commit -qm "chore: the mission brings another mission's report from the base tip" >/dev/null
qa_tip_other_floor="$(git cat-file -e main:docs/qa/reports/2026-01-13-fixture-other.md && echo tip)/$(git cat-file -e "$(git merge-base HEAD main):docs/qa/reports/2026-01-13-fixture-other.md" 2>/dev/null && echo base || echo new)"
qa_tip_other="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
git reset -q --hard HEAD~1
git branch -q -f main "$qa_tip_main"
# The control: THIS mission's own report, squash-merged into the base and read from the branch.
# The squash carries the mission's handoff dir, as every squash of a mission does (its checkpoint
# moves with every increment; 9 of 9 sdd-mission reports on sales_quote's develop, 2026-10-04).
printf 'own squash\n' >> "$MDIR/checkpoint-notas.md"
cat > "$FIX/docs/qa/reports/2026-01-14-fixture-own.md" <<'EOF'
# QA Run Report — 2026-01-14 — the mission's own, squash-merged
- **Started:** 2026-01-14T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "chore: the mission's own report" >/dev/null
git checkout -q main
git merge -q --squash missao/qa-report-owner >/dev/null
git commit -qm "the mission (squash)" >/dev/null
git checkout -q missao/qa-report-owner
qa_tip_own_floor="$(git cat-file -e main:docs/qa/reports/2026-01-14-fixture-own.md && echo tip)/$(git cat-file -e "$(git merge-base HEAD main):docs/qa/reports/2026-01-14-fixture-own.md" 2>/dev/null && echo base || echo new)"
qa_tip_own="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
git reset -q --hard HEAD~1
git branch -q -f main "$qa_tip_main"
# FLOOR: both reports sit at the base tip AND are new to the merge-base, or neither world asks the
# question the rule is about.
assert_eq "both reports sit at the base tip and are new to the merge-base, so the worlds ask the tip question" \
  "tip/new tip/new" "$qa_tip_other_floor $qa_tip_own_floor"
# ⭐ DIFFERENTIAL: one shape, one question apart. Refusing every report at the tip passes the first
# half and fails the second; asking nothing passes the second and fails the first.
assert_eq "a report from the base tip counts only when the commit that added it carries this mission dir" \
  "QA|REVIEW" "$qa_tip_other|$qa_tip_own"
# (i) Another mission's squash that ALSO touches this mission's directory (Codex review of PR #222):
#     lote 4 backfilled `adr:` into fourteen missions' 00-missao.md in one commit, and a commit of
#     that shape carrying its own report passed "touches <HANDOFF_DIR>/<mission>/". What moves with
#     the mission's own squash is its PROGRESS — checkpoint.md and checkpoint-notas.md —, never its
#     approved intent, which is what another mission's edit reaches. The control is the (h) world
#     right above, whose own squash moves checkpoint-notas.md.
git checkout -q main
mkdir -p "$FIX/docs/handoffs/20260102-other"
printf 'other mission\n' > "$FIX/docs/handoffs/20260102-other/checkpoint-notas.md"
printf '<!-- adr: backfilled by another mission -->\n' >> "$MDIR/00-missao.md"
cat > "$FIX/docs/qa/reports/2026-01-15-fixture-backfill.md" <<'EOF'
# QA Run Report — 2026-01-15 — another mission, whose squash also edits this mission's intent
- **Started:** 2026-01-15T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "another mission (squash) that backfills this mission's 00-missao.md" >/dev/null
# FLOOR: the commit that added the report touches this mission's dir, and not its progress files.
qa_tip_backfill_floor="$(git diff-tree --no-commit-id -r --name-only HEAD -- "docs/handoffs/$MISSION/" | sed "s@^docs/handoffs/$MISSION/@@" | tr '\n' ' ')"
git checkout -q missao/qa-report-owner
git checkout main -- docs/qa/reports/2026-01-15-fixture-backfill.md
git commit -qm "chore: the mission brings that report from the base tip" >/dev/null
assert_eq "the backfill commit touches this mission's 00-missao.md and none of its progress files" \
  "00-missao.md " "$qa_tip_backfill_floor"
qa_refused "another mission's report whose squash also edited this mission's 00-missao.md is not the mission's"
git reset -q --hard HEAD~1
git branch -q -f main "$qa_tip_main"
# (j) #225, ADR 0016 §1: another mission's commit that adds ITS report and ALSO edits THIS mission's
#     checkpoint — the fail-open ADR 0015 §3 declared. "Touches the progress files" is a question
#     about which paths the commit moved, and this commit moves the right one. What it cannot do is
#     leave the checkpoint as a version the mission itself wrote: the mission's own squash leaves the
#     blob of the branch tip it squashed, and another mission's edit leaves a blob no commit of this
#     branch ever had. The controls are (h) above and (k) below.
git checkout -q main
mkdir -p "$FIX/docs/handoffs/20260102-other"
printf 'other mission\n' > "$FIX/docs/handoffs/20260102-other/checkpoint-notas.md"
printf '<!-- edited by another mission -->\n' >> "$MDIR/checkpoint.md"
cat > "$FIX/docs/qa/reports/2026-01-16-fixture-intruder.md" <<'EOF'
# QA Run Report — 2026-01-16 — another mission, whose squash also edits this mission's checkpoint
- **Started:** 2026-01-16T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "another mission (squash) that also edits this mission's checkpoint" >/dev/null
# FLOOR: the commit that added the report moves this mission's checkpoint, so the old question
# ("does it touch the progress files?") answers yes and only the new one can refuse it.
qa_tip_intruder_floor="$(git diff-tree --no-commit-id -r --name-only HEAD -- "docs/handoffs/$MISSION/" | sed "s@^docs/handoffs/$MISSION/@@" | tr '\n' ' ')"
git checkout -q missao/qa-report-owner
git checkout main -- docs/qa/reports/2026-01-16-fixture-intruder.md
git commit -qm "chore: the mission brings that report from the base tip" >/dev/null
assert_eq "the intruder commit adds its report and moves this mission's checkpoint.md" \
  "checkpoint.md " "$qa_tip_intruder_floor"
qa_refused "another mission's report whose squash also edited this mission's checkpoint is not the mission's"
git reset -q --hard HEAD~1
git branch -q -f main "$qa_tip_main"
# (k) The control that pins WHICH of the branch's blobs count: the mission's own squash, read after
#     the branch moved its checkpoint once more (a note written after the merge). The squash left
#     the blob of the tip it squashed, which is no longer HEAD's — any commit of the branch counts,
#     not only the newest. Asking HEAD alone would take from a merged mission its own report.
printf 'own squash, then a later note\n' >> "$MDIR/checkpoint-notas.md"
cat > "$FIX/docs/qa/reports/2026-01-17-fixture-own-later.md" <<'EOF'
# QA Run Report — 2026-01-17 — the mission's own, squash-merged, read after a later note
- **Started:** 2026-01-17T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "chore: the mission's own report" >/dev/null
git checkout -q main
git merge -q --squash missao/qa-report-owner >/dev/null
git commit -qm "the mission (squash)" >/dev/null
git checkout -q missao/qa-report-owner
printf 'a note written after the squash\n' >> "$MDIR/checkpoint-notas.md"
git add -A && git commit -qm "chore: the mission writes a note after its squash" >/dev/null
qa_tip_own_later="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
git reset -q --hard HEAD~2
git branch -q -f main "$qa_tip_main"
assert_eq "the mission's own squash still counts after the branch moved its checkpoint again" \
  "REVIEW" "$qa_tip_own_later"
# (l) Which commits may vouch for a blob: the MISSION's (`HEAD --not <base refs>`), never HEAD's
#     whole history. Another mission edits this checkpoint, then writes it back to the version the
#     base had before the fork while adding its own report: that blob IS in HEAD's history (the fork
#     point holds it) and in no commit of the mission. FLOOR: the fork point really holds the blob
#     the intruder left, or the world measures nothing.
git checkout -q main
printf '<!-- edited by another mission -->\n' >> "$MDIR/checkpoint.md"
git add -A && git commit -qm "another mission edits this mission's checkpoint" >/dev/null
git checkout "$(git merge-base main missao/qa-report-owner)" -- "docs/handoffs/$MISSION/checkpoint.md"
cat > "$FIX/docs/qa/reports/2026-01-18-fixture-restorer.md" <<'EOF'
# QA Run Report — 2026-01-18 — another mission, whose squash restores this mission's checkpoint
- **Started:** 2026-01-18T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "another mission (squash) that writes this checkpoint back to the fork's version" >/dev/null
qa_tip_restorer_floor="$( [ "$(git rev-parse "HEAD:docs/handoffs/$MISSION/checkpoint.md")" = "$(git rev-parse "$(git merge-base HEAD missao/qa-report-owner):docs/handoffs/$MISSION/checkpoint.md")" ] && echo fork-blob )/$(git diff-tree --no-commit-id -r --name-only HEAD -- "docs/handoffs/$MISSION/" | sed "s@^docs/handoffs/$MISSION/@@" | tr '\n' ' ')"
git checkout -q missao/qa-report-owner
git checkout main -- docs/qa/reports/2026-01-18-fixture-restorer.md
git commit -qm "chore: the mission brings that report from the base tip" >/dev/null
assert_eq "the restoring commit leaves the fork point's blob of this mission's checkpoint.md" \
  "fork-blob/checkpoint.md " "$qa_tip_restorer_floor"
qa_refused "a checkpoint blob from before the fork does not vouch for another mission's report"
git reset -q --hard HEAD~1
git branch -q -f main "$qa_tip_main"

# PROVENANCE: ~/.claude/skills/qa-execution/assets/report-template.md:6, as the fixture above.
# First UNCOMMITTED — the skill may leave the report in the tree when the gate reads it — then
# committed: the two halves of "the mission wrote it".
cat > "$FIX/docs/qa/reports/2026-01-02-fixture-mine.md" <<'EOF'
# QA Run Report — 2026-01-02 — fixture mine
- **Started:** 2026-01-02T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
qa_owner_why="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
qa_owner_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "QA gate accepts a closed report the mission wrote and has not committed yet" "REVIEW|0" \
  "$qa_owner_phase|$(grep -c 'is not one this branch added' <<< "$qa_owner_why")"
# The two index states between untracked and committed (review r4): intent-to-add is ` A`, a
# staged add is `A `, and each is the mission's.
git add -N "$FIX/docs/qa/reports/2026-01-02-fixture-mine.md"
assert_phase "QA gate accepts the mission's report marked intent-to-add" "REVIEW"
git add "$FIX/docs/qa/reports/2026-01-02-fixture-mine.md"
assert_phase "QA gate accepts the mission's report staged and not committed" "REVIEW"
git add -A && git commit -qm "chore: the mission's own report" >/dev/null
qa_owner_why="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
qa_owner_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "QA gate accepts the closed report the mission branch added" "REVIEW|0" \
  "$qa_owner_phase|$(grep -c 'is not one this branch added' <<< "$qa_owner_why")"
# A rename in the WORK TREE: a plain `mv` plus `git add -N` is ` R new old` (review r6) — the mission's
# own report, renamed, and still the mission's.
mv "$FIX/docs/qa/reports/2026-01-02-fixture-mine.md" "$FIX/docs/qa/reports/2026-01-02-fixture-mine-wt.md"
git add -N "$FIX/docs/qa/reports/2026-01-02-fixture-mine-wt.md"
assert_eq "git reads the rename in the work tree as ' R' here, so the probe below measures that arm" "1" \
  "$(git status --porcelain -z -uall --find-renames -- docs/qa/reports/ | tr '\0' '\n' | grep -c '^ R .*2026-01-02-fixture-mine-wt\.md$')"
assert_phase "QA gate accepts the mission's report renamed in the work tree" "REVIEW"
git reset -q --hard
# Four rules that held with nothing measuring them (review r4). Each world below leaves the
# mission's closed report as the right answer, so a runner that broke the rule reads another file.
# (e) Only `.md` is a report: a newer `.txt` of the mission's under reports/ is not the pick.
printf 'notes\n' > "$FIX/docs/qa/reports/2026-01-09-notes.txt"
git add -A && git commit -qm "chore: the mission leaves notes under reports/" >/dev/null
assert_phase "a mission file under reports/ that is not .md is not a report" "REVIEW"
git reset -q --hard HEAD~1
# (f) QA_DOCS_PATH spelled `./docs/qa/`: git answers `docs/qa/reports/…`, the reader builds
#     `./docs/qa//reports/…`, and the two name the same file (`-ef`, not string equality).
printf 'QA_DOCS_PATH="./docs/qa/"\n' >> .sdd/config.sh
git add -A && git commit -qm "chore: QA_DOCS_PATH spelled ./docs/qa/" >/dev/null
assert_phase "QA_DOCS_PATH spelled ./docs/qa/ reads the mission's report the same" "REVIEW"
git reset -q --hard HEAD~1
# (g) A skewed clock: the report added at 10:00, renamed on a commit whose clock reads 05:00, and a
#     side branch from the add dated 20:00 merged back. Date order replays the rename BEFORE the
#     add, and the mission's own renamed report was lost; parents first (`--topo-order`) it is not.
#     Still `in-progress`, and newer, so the gate says which file it read.
qa_skew_base="$(git rev-parse HEAD)"
cat > "$FIX/docs/qa/reports/2026-01-06-fixture-skew.md" <<'EOF'
# QA Run Report — 2026-01-06 — fixture skew
- **Started:** 2026-01-06T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A
GIT_AUTHOR_DATE=2026-01-06T10:00:00 GIT_COMMITTER_DATE=2026-01-06T10:00:00 git commit -qm "skew: add" >/dev/null
git checkout -q -b qa-skew-side
printf 'side\n' > "$FIX/skew-side.txt"; git add -A
GIT_AUTHOR_DATE=2026-01-06T20:00:00 GIT_COMMITTER_DATE=2026-01-06T20:00:00 git commit -qm "skew: side" >/dev/null
git checkout -q missao/qa-report-owner
git mv "$FIX/docs/qa/reports/2026-01-06-fixture-skew.md" "$FIX/docs/qa/reports/2026-01-07-fixture-skew-renamed.md"
GIT_AUTHOR_DATE=2026-01-06T05:00:00 GIT_COMMITTER_DATE=2026-01-06T05:00:00 git commit -qm "skew: rename" >/dev/null
GIT_AUTHOR_DATE=2026-01-06T21:00:00 GIT_COMMITTER_DATE=2026-01-06T21:00:00 git merge -q --no-edit qa-skew-side >/dev/null
assert_why "QA gate reads the mission's report renamed on a skewed clock" "QA" \
  "report 2026-01-07-fixture-skew-renamed\.md is not 'closed'"
git reset -q --hard "$qa_skew_base"
git branch -q -D qa-skew-side
# (h) A SIGNED commit with log.showSignature on: porcelain `git log` put the signature text ahead of
#     the first field and the report vanished; plumbing reads no user config. FLOOR first — the
#     world is only measured if the signature really reaches stdout here.
if ! command -v ssh-keygen >/dev/null 2>&1; then
  fail "signed-commit floor" "ssh-keygen on PATH" "absent — the log.showSignature world was NOT measured"
else
  QA_SIGN="$SDD_STATE_FIX/qa-sign"; mkdir -p "$QA_SIGN"
  ssh-keygen -t ed25519 -N '' -q -f "$QA_SIGN/key"
  printf '%s %s\n' "$(git config user.email)" "$(cat "$QA_SIGN/key.pub")" > "$QA_SIGN/allowed"
  git config gpg.format ssh; git config user.signingkey "$QA_SIGN/key.pub"
  git config gpg.ssh.allowedSignersFile "$QA_SIGN/allowed"; git config log.showSignature true
  cat > "$FIX/docs/qa/reports/2026-01-08-fixture-signed.md" <<'EOF'
# QA Run Report — 2026-01-08 — fixture signed
- **Started:** 2026-01-08T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
  git add -A && git commit -S -qm "chore: the mission's report in a signed commit" >/dev/null
  assert_eq "the signature reaches porcelain stdout here, so the world below is measured" "1" \
    "$(git log -1 --format= 2>/dev/null | grep -c 'signature')"
  assert_why "QA gate reads a report added in a signed commit, with log.showSignature on" "QA" \
    "report 2026-01-08-fixture-signed\.md is not 'closed'"
  git reset -q --hard HEAD~1
  for k in gpg.format user.signingkey gpg.ssh.allowedSignersFile log.showSignature; do git config --unset "$k"; done
fi

# THREE SPELLINGS git gives the mission's own report, each of which read as "not the mission's"
# before the codereview of 2026-09-28 (both halves of the first reproduced in a scratch repo there):
#
# 1. an UNCOMMITTED report with a space in its name. `git status --porcelain` quotes that path
#    (`?? "docs/qa/reports/a b.md"`), the quoted name does not end in `.md`, and the report was
#    skipped. Written NEWER than the committed one and still `in-progress`, so the gate says which
#    file it read: the right runner refuses on THIS report, and one that cannot see it falls back to
#    the older, closed one and passes.
cat > "$FIX/docs/qa/reports/2026-01-03-fixture walk.md" <<'EOF'
# QA Run Report — 2026-01-03 — fixture walk
- **Started:** 2026-01-03T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
assert_why "QA gate reads an uncommitted report with a space in its name" "QA" \
  "report 2026-01-03-fixture walk\.md is not 'closed'"
rm -f "$FIX/docs/qa/reports/2026-01-03-fixture walk.md"
# 2. a STAGED rename of the mission's report. `git status` detects the rename and prints `R`, which is
#    neither `??` nor `A`; the path it came from no longer exists. Nothing counted.
git mv "$FIX/docs/qa/reports/2026-01-02-fixture-mine.md" "$FIX/docs/qa/reports/2026-01-04-fixture-moved.md"
assert_phase "QA gate accepts the mission's report renamed in the index" "REVIEW"
# 3. the same rename COMMITTED. `git log` detects it too, so the commit shows `R` and
#    `--diff-filter=A` drops it; the add it came from names a path that is gone.
git commit -qm "chore: the mission renames its report" >/dev/null
assert_phase "QA gate accepts the mission's report renamed in a commit" "REVIEW"
#    3b. renamed again, to a name that sorts FIRST. Every name the report ever had stays owned, and
#    `-ef` is what drops the ones gone from disk: string equality kept them, and the newest by
#    version was a path that no longer exists. Every rename above sorts later, which is why
#    QA_report_path_spelled_literally survived the first catalogue of PR #222 — since 52de46e the
#    `./docs/qa/` world of (f) reaches the reader canonical, so only this one tells the two apart.
git mv "$FIX/docs/qa/reports/2026-01-04-fixture-moved.md" "$FIX/docs/qa/reports/2026-01-01-fixture-moved-back.md"
git commit -qm "chore: the mission renames its report to an earlier name" >/dev/null
assert_phase "QA gate accepts the mission's report renamed to a name that sorts first" "REVIEW"
git reset -q --hard HEAD~1
# 4. a COMMITTED name git quotes (a `"`): `git log` prints `"…\"…"`, which is no path on disk, and
#    the branch's own report was refused as "not one this branch added". `-z` quotes nothing. Newer
#    and still `in-progress`, so the gate says which file it read, as in 1.
cat > "$FIX/docs/qa/reports/2026-01-05-fixture \"q\".md" <<'EOF'
# QA Run Report — 2026-01-05 — fixture quoted
- **Started:** 2026-01-05T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
EOF
git add -A && git commit -qm "chore: the mission commits a report with a quote in its name" >/dev/null
assert_why "QA gate reads a committed report whose name git quotes" "QA" \
  "report 2026-01-05-fixture \"q\"\.md is not 'closed'"
# Back to the world the blocks below assume: on the base, the fixture as it was before this block.
git checkout -q main
git branch -q -D missao/qa-report-owner
assert_phase "back on the base the fallback reads the tree as before" "REVIEW"

echo "== QA phase — the e2e is red, and WHOSE fault it is =="
# A red e2e says nothing about whose fault it is: a dead app, a stopped database, a missing
# browser binary and a genuine assertion failure all leave the same non-zero rc. Before this
# block the runner read every one of them as "QA still has work to do" and bought another opus
# session — measured at US$ 14.16 on the SQ-111 mission of 2026-08-27, plus US$ 7.61 for the
# lap that reopened a mission whose PR was already open.
#
# FLOOR FIRST, and deliberately NOT written with the runner's own app_probe: a floor that reuses
# the function under test measures the runner with the runner. The fixture checks the transport and
# fails by name if it cannot find a refused port, instead of certifying a block that proved nothing.
. "$ROOT/tests/app-probe-fixture.sh"
# BELOW the ephemeral range, and that is what makes the floor hold for the whole block. The floor
# proves the port refuses ONCE; the assertions under it then run several `sdd` invocations over
# minutes against that one measurement. Drawn from 49152-59171 the port sat INSIDE the kernel's
# `ip_local_port_range` (32768-60999 by default), so it could be handed out mid-block and the
# assertions would flip for a reason that has nothing to do with the runner. 20000-29999 is under
# that floor. DECLARED LIMIT: a machine that lowered `ip_local_port_range` past 20000, or that
# starts a real listener there mid-block, is back in the old window — the search loop below only
# re-measures at the start, and re-measuring per assertion would buy a smaller window at the price
# of a floor nobody can read.
dead_port=$(( 20000 + $$ % 10000 ))
floor_ok=1
if ! app_fixture_begin "$SDD_STATE_FIX/app-probe-bin"; then
  fail "app transport" "a loopback socket or an offline fixture" "could not prepare either transport"
  floor_ok=0
elif ! command -v timeout >/dev/null 2>&1; then
  fail "dead-app floor" "timeout(1) on PATH" "timeout is missing — the app-down block was NOT measured"
  floor_ok=0
else
  tries=0
  while ! port_is_free "$dead_port"; do
    dead_port=$(( dead_port + 1 )); tries=$(( tries + 1 ))
    if [ "$tries" -ge 20 ]; then
      fail "dead-app floor" "a refused port on 127.0.0.1" \
           "20 consecutive ports were all listening — the block would certify nothing"
      floor_ok=0; break
    fi
  done
fi

if [ "$floor_ok" = "1" ]; then
  pass "dead-app floor: 127.0.0.1:$dead_port refuses connections"

  # ⭐ THE DIFFERENTIAL PAIR. Same closed APP_URL on both sides; only E2E_CMD moves. The red half
  # alone would pass under a runner that probes unconditionally; the green half alone would pass
  # under a runner that never probes. Neither half is the assertion — the pair is.
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  sed -i 's|^E2E_CMD=.*|E2E_CMD="false"|' .sdd/config.sh
  assert_phase "e2e red over a dead app does not advance" "QA"
  assert_why   "the reason names the address nothing is listening on" "QA" \
               "nothing is listening at 127\.0\.0\.1:$dead_port"
  assert_why_absent "an app that WAS probed is not reported as unprobed" "QA" "no verdict on"

  status_run="  run: sdd run $MISSION"
  status_app_help="  start the app (or stop the one on its port), then 'sdd status $MISSION' again — 'sdd run' now would only escalate app-down"
  status_qa_closed="  QA is closed on disk (30-handoff-qa.md: done); its e2e cannot be re-verified now"
  status_down="$(cd "$FIX" && "$SDD" status "$MISSION" 2>&1)"
  if grep -qxF "$status_app_help" <<< "$status_down" && ! grep -q '^  run: sdd run ' <<< "$status_down"; then
    pass "sdd status with the e2e red and the app down names starting the app, never sdd run"
  else
    fail "sdd status with the e2e red and the app down names starting the app, never sdd run" "$status_app_help" "$status_down"
  fi
  assert_eq "sdd status with the app down says the QA is closed on disk when 30-handoff-qa.md is done" "1" \
    "$(grep -xcF "$status_qa_closed" <<< "$status_down")"

  # Without the handoff QA refuses before running the e2e, so there is no app verdict to report.
  mv "$MDIR/30-handoff-qa.md" "$SDD_STATE_FIX/status-qa.md"
  status_no_qa="$(cd "$FIX" && "$SDD" status "$MISSION" 2>&1)"
  mv "$SDD_STATE_FIX/status-qa.md" "$MDIR/30-handoff-qa.md"
  assert_eq "sdd status with no QA handoff reports the missing artifact and no app verdict" "1|1|0|0" \
    "$(grep -c '^  next phase: QA — missing 30-handoff-qa.md$' <<< "$status_no_qa")|$(grep -xcF "$status_run" <<< "$status_no_qa")|$(grep -xcF "$status_qa_closed" <<< "$status_no_qa")|$(grep -xcF "$status_app_help" <<< "$status_no_qa")"

  # The table can mark the app down even when an earlier phase is the one due.
  mv "$MDIR/20-handoff-exec.md" "$SDD_STATE_FIX/status-exec.md"
  status_exec="$(cd "$FIX" && "$SDD" status "$MISSION" 2>&1)"
  mv "$SDD_STATE_FIX/status-exec.md" "$MDIR/20-handoff-exec.md"
  assert_eq "sdd status does not let a later QA refusal replace the advice for EXEC" "1|1|0" \
    "$(grep -c '^  next phase: EXEC — ' <<< "$status_exec")|$(grep -xcF "$status_run" <<< "$status_exec")|$(grep -xcF "$status_app_help" <<< "$status_exec")"

  # The green half, and it is what protects the `example.invalid` fixture above — that one sits
  # beside a GREEN E2E_CMD, and a runner that probed before the gate would block it for a machine
  # state that never mattered. A false BLOCKED costs a person; the loop only costs money.
  sed -i 's|^E2E_CMD=.*|E2E_CMD="true"|' .sdd/config.sh
  assert_phase "a dead app does NOT block a green e2e" "REVIEW"

  # Parser regimes, each read through `sdd why` so the assertion exercises the PATH and not just
  # the function — the lesson check-todo.sh's --check mode paid for.
  sed -i 's|^E2E_CMD=.*|E2E_CMD="false"|' .sdd/config.sh
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/path?q=1#frag\"|" .sdd/config.sh
  assert_why "path, query and fragment are stripped" "QA" "at 127\.0\.0\.1:$dead_port"
  # A placeholder pair on loopback — nothing listens there and nothing is a credential — with an
  # `@` INSIDE the password, because the LAST `@` is the separator: a fixture without one would
  # pass a parser that cut at the first.
  sed -i "s|^APP_URL=.*|APP_URL=\"http://user:CHANGE@ME@127.0.0.1:$dead_port/\"|" .sdd/config.sh
  assert_why "userinfo is stripped, and the last @ is the separator" "QA" "at 127\.0\.0\.1:$dead_port"
  sed -i "s|^APP_URL=.*|APP_URL=\"http://[::1]:$dead_port/\"|" .sdd/config.sh
  assert_why "an IPv6 literal reads as an address" "QA" "at \[::1\]:$dead_port"
  # Query and fragment WITHOUT a path, one fixture each: with a path in front of them the `/` strip
  # swallows both before their own strips ever run, so `/path?q=1#frag` above measures the path
  # alone — neutralising either of the other two strips survived it. Measured in the review round
  # of 20260828-o-gate-sabe-que-o-app-caiu, and each of the three now has its own mutant.
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port?q=1\"|" .sdd/config.sh
  assert_why "a query with no path is stripped" "QA" "at 127\.0\.0\.1:$dead_port"
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port#frag\"|" .sdd/config.sh
  assert_why "a fragment with no path is stripped" "QA" "at 127\.0\.0\.1:$dead_port"
  # Address only, NOT the verdict: port 80 may well be open on the machine running this, and both
  # the up and the down sentence carry the label. Machine-independent by construction.
  sed -i 's|^APP_URL=.*|APP_URL="http://127.0.0.1/"|' .sdd/config.sh
  assert_why "http with no port defaults to 80" "QA" "127\.0\.0\.1:80"

  # ⭐ THE CASE PAIR, and it is two assertions because the fix is two decisions. The scheme is
  # case-insensitive (RFC 3986 §3.1), so `HTTP://` has to reach an address — a parser that reads
  # it literally sends the majority-adjacent spelling to `unknown`, where NOTHING fails and
  # nothing warns and the escalation simply stops existing. That is the first half.
  sed -i "s|^APP_URL=.*|APP_URL=\"HTTP://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  assert_why "an uppercase scheme reads as an address" "QA" "at 127\.0\.0\.1:$dead_port"
  # The second half, and it is what stops the cheap fix: folding the whole URL to lower case would
  # also pass the line above, and would then fold the HOST — which rides into the sentence the
  # operator reads and goes looking for. Asserted on a name that cannot resolve, so this measures
  # the LABEL and never the verdict: all three arms carry it, exactly like the port-80 case above.
  sed -i "s|^APP_URL=.*|APP_URL=\"HTTPS://EXAMPLE.INVALID:$dead_port/\"|" .sdd/config.sh
  assert_why "and the host keeps the case the operator wrote" "QA" "EXAMPLE\.INVALID:$dead_port"

  # The one-sided contract: what the probe cannot decide, it never escalates.
  sed -i 's|^APP_URL=.*|APP_URL=""|' .sdd/config.sh
  assert_why        "an empty APP_URL is not probed" "QA" "no verdict on"
  assert_why_absent "an empty APP_URL never claims a dead app" "QA" "nothing is listening"
  status_unknown="$(cd "$FIX" && "$SDD" status "$MISSION" 2>&1)"
  assert_eq "sdd status with the e2e red and no app verdict still names sdd run" "1|0" \
    "$(grep -xcF "$status_run" <<< "$status_unknown")|$(grep -xcF "$status_app_help" <<< "$status_unknown")"
  sed -i 's|^APP_URL=.*|APP_URL="not a url"|' .sdd/config.sh
  assert_why        "an unparseable APP_URL is not probed" "QA" "no verdict on"
  assert_why_absent "an unparseable APP_URL never claims a dead app" "QA" "nothing is listening"

  # --- the app answers, but it is NOT this product (APP_EXPECT) --------------------------------
  # LH-4, 2026-09-27: two products on http://localhost:5173, and a red e2e over the wrong one read
  # as "the app answering". With APP_EXPECT declared and absent from the page the gate names it and
  # arms the same marker as a dead app (the escalation itself is asserted in check-autonomy.sh).
  # DIFFERENTIAL on one config line: the same page with an APP_EXPECT it carries is `up`.
  page_dir="$FIX/.page"; mkdir -p "$page_dir"
  printf '<!doctype html><title>Other Product</title><p>not the fixture</p>\n' > "$page_dir/index.html"
  start_page_server "$page_dir"
  if [ -z "$PAGE_PORT" ]; then
    fail "wrong-app floor" "an HTTP endpoint for the fixture" \
         "the fixture did not provide an HTTP endpoint — the wrong-app world was NOT measured"
  else
    sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$PAGE_PORT/\"|" .sdd/config.sh
    printf 'APP_EXPECT="Fixture Product"\n' >> .sdd/config.sh
    assert_why "QA gate names the wrong app at APP_URL when the e2e is red" "QA" \
               "app at 127\.0\.0\.1:$PAGE_PORT is not this product"
    sed -i 's|^APP_EXPECT=.*|APP_EXPECT="Other Product"|' .sdd/config.sh
    assert_why "the same page carrying APP_EXPECT reads as the app answering" "QA" \
               "with the app answering at 127\.0\.0\.1:$PAGE_PORT"
    status_up="$(cd "$FIX" && "$SDD" status "$MISSION" 2>&1)"
    assert_eq "sdd status with the e2e red and the app answering still names sdd run" "1|0|0" \
      "$(grep -xcF "$status_run" <<< "$status_up")|$(grep -xcF "$status_app_help" <<< "$status_up")|$(grep -xcF "$status_qa_closed" <<< "$status_up")"
    sed -i '/^APP_EXPECT=/d' .sdd/config.sh

    # --- the history of each red e2e case (item 10 of L3) -----------------------------------
    # Only on the `up` arm: with the app down every case falls, and the history would say nothing.
    # PROVENANCE: the failed block is copied from the end of
    # /home/joruge/repos/sales_quote/.sdd/logs/20260830-o-rascunho-fantasma-do-mount/gate-qa-e2e-20260830-172116-xrg0TF.log
    # (the blank line before the counter is part of it), and the `✓` line of a case that PASSED
    # from …/20261018-silencios-do-formulario-e-dos-dialogos/gate-qa-e2e-20261018-183347-pPGzue.log.
    # The title of both is Portuguese text in the real log: here each line is cut after the second
    # ` › ` and `title` is written in its place (tests/check-lang.sh), since the parser never reads it.
    # Every evaluation of the gate writes a new gate-qa-e2e-*.log, and the script has made over a
    # hundred before this world: only THOSE are removed (pipeline.log lives beside them and other
    # assertions read it), and the red world is evaluated ONCE, since a second evaluation would
    # count the log of the first.
    hist_red=$'\n  1 failed\n    [chromium] › e2e/sq113-copia-de-itens-persiste.spec.ts:121:7 › title\n  88 passed (5.0m)'
    hist_green=$'  ✓  172 [chromium] › e2e/sq113-copia-de-itens-persiste.spec.ts:121:7 › title\n\n  4 skipped\n  168 passed (9.2m)'
    hist_now=$'\n  2 failed\n    [chromium] › e2e/sq113-copia-de-itens-persiste.spec.ts:121:7 › title\n    [chromium] › e2e/sq98-vocabulario-do-pagamento.spec.ts:101:7 › title\n  87 passed (5.0m)'
    hist_seed() {   # <name suffix> <content>: one earlier e2e gate log of another mission
      mkdir -p "$FIX/.sdd/logs/20200101-another-mission"
      printf '%s\n' "$2" > "$FIX/.sdd/logs/20200101-another-mission/gate-qa-e2e-20200101-$1.log"
    }
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    hist_seed 100000-aaaaaa "$hist_red"; hist_seed 100100-bbbbbb "$hist_red"
    hist_seed 100200-cccccc "$hist_green"
    printf '%s\n' "$hist_now" > "$page_dir/e2e.out"
    sed -i 's|^E2E_CMD=.*|E2E_CMD="cat .page/e2e.out; false"|' .sdd/config.sh
    hist_got="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
    hist_1='sq113-copia-de-itens-persiste\.spec\.ts:121 already failed in 2 of the last 3 e2e gate logs'
    hist_2='sq98-vocabulario-do-pagamento\.spec\.ts:101 never failed in the last 3 e2e gate logs'
    if grep -qE "with the app answering at 127\.0\.0\.1:$PAGE_PORT" <<< "$hist_got" \
       && grep -qE "$hist_1" <<< "$hist_got" && grep -qE "$hist_2" <<< "$hist_got"; then
      pass "gate_QA says how often each red e2e case already failed in the earlier e2e gate logs"
    else
      fail "gate_QA says how often each red e2e case already failed in the earlier e2e gate logs" \
           "/$hist_1/ and /$hist_2/ on the up arm" "$hist_got"
    fi
    # The other half: a log with no failed block adds nothing (the reason is today's, ending in the
    # log), and a case that only ever PASSED before counts as never failed — the `✓` line carries
    # the same file:line outside any block.
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    hist_seed 100000-aaaaaa "$hist_red"
    printf 'Running 89 tests using 1 worker\n  89 passed (5.0m)\n' > "$page_dir/e2e.out"
    hist_none="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    hist_seed 100200-cccccc "$hist_green"
    printf '%s\n' "$hist_red" > "$page_dir/e2e.out"
    hist_passed="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
    if grep -qE 'is in the log\. See [^ ]*gate-qa-e2e-[^ ]*\.log$' <<< "$hist_none" \
       && ! grep -q 'e2e gate logs' <<< "$hist_none" \
       && grep -qE 'sq113-copia-de-itens-persiste\.spec\.ts:121 never failed in the last 1 e2e gate logs' <<< "$hist_passed"; then
      pass "gate_QA adds nothing for a log with no failed block, and counts no case that passed"
    else
      fail "gate_QA adds nothing for a log with no failed block, and counts no case that passed" \
           "today's reason with no block, and 'never failed in the last 1' over a passed case" \
           "$hist_none"$'\n---\n'"$hist_passed"
    fi
    # A project with no name (CodeRabbit 4654284439 on PR #458): Playwright writes the
    # `[<project>] › ` prefix only for a named project. PROVENANCE: formatTestTitle in
    # /home/joruge/repos/sales_quote/node_modules/playwright/lib/reporters/base.js (playwright
    # 1.58.2), `const projectTitle = projectName ? \`[${projectLabel}${projectName}] › \` : ""`, and
    # the summary of the same file indents each case of the `N failed` block by four spaces — the
    # lines of hist_red with the prefix cut, since no log on this machine has an unnamed project.
    hist_red_bare=$'\n  1 failed\n    e2e/sq113-copia-de-itens-persiste.spec.ts:121:7 › title\n  88 passed (5.0m)'
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    hist_seed 100000-aaaaaa "$hist_red_bare"
    printf '%s\n' "$hist_red_bare" > "$page_dir/e2e.out"
    hist_bare="$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
    assert_eq "gate_QA reads the failed block of a Playwright project with no name" "1" \
      "$(grep -cE 'sq113-copia-de-itens-persiste\.spec\.ts:121 already failed in 1 of the last 1 e2e gate logs' <<< "$hist_bare")$(grep -q 'e2e gate logs' <<< "$hist_bare" || printf ' — %s' "$hist_bare")"
    # The log this evaluation wrote is left out by file identity (CodeRabbit 4654284443 on PR #458):
    # `/<mission>`, which the CLI accepts, keeps `logs//<id>/` in the path the gate holds, find
    # prints `logs/<id>/`, and the spelling test counted the current failure as an earlier one —
    # `2 of the last 2` over one earlier log.
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    hist_seed 100000-aaaaaa "$hist_red"
    printf '%s\n' "$hist_red" > "$page_dir/e2e.out"
    hist_slash="$( cd "$FIX" && "$SDD" why "/$MISSION" QA 2>&1 )"
    assert_eq "gate_QA leaves the log it just wrote out of the history when the mission is named with a leading slash" "1|0" \
      "$(grep -cE 'sq113-copia-de-itens-persiste\.spec\.ts:121 already failed in 1 of the last 1 e2e gate logs' <<< "$hist_slash")|$(grep -c 'of the last 2' <<< "$hist_slash")"
    find "$FIX/.sdd/logs" -name 'gate-qa-e2e-*.log' -delete
    rm -rf "$FIX/.sdd/logs/20200101-another-mission" "$page_dir/e2e.out"
    sed -i 's|^E2E_CMD=.*|E2E_CMD="false"|' .sdd/config.sh
    stop_page_server
  fi
fi
app_fixture_end

# Restore what the next block's sed expects to find.
sed -i 's|^E2E_CMD=.*|E2E_CMD="true"|; s|^APP_URL=.*|APP_URL="http://example.invalid"|' .sdd/config.sh
assert_phase "the fixture is back where the next block starts" "REVIEW"

# --- freshness: the handoff is rewritten after the last done F<n> (ADR 0018 §2) ----------------
# A fix increment changes the code the QA judged; a 30-handoff-qa.md committed before it says the F
# is pending, and it is the file the DOCS phase and the PR body read. Rewritten is the same question
# qa_substep asks of the report (qa_fix_ahead_of), and the reason says "not rewritten", never "no
# commit": after a revert there IS a commit, and the handoff is the one from before the fix. Only the
# checkpoint and the handoff are committed — the modified config belongs to the blocks around.
fresh_base="$(git rev-parse HEAD)"
git add "$MDIR/30-handoff-qa.md" && git commit -q --allow-empty -m "chore: the QA handoff before the fix"
printf '| F1 | the fix | `true` → 0 | pending | — |\n' >> "$MDIR/checkpoint.md"
assert_why_absent "freshness: a pending F<n> demands nothing of the handoff" "QA" "was not rewritten after"
git commit -q --allow-empty -m "fix: F1"
fresh_fix="$(git rev-parse --short HEAD)"
sed -i "s/^| F1 | the fix | \`true\` → 0 | pending | — |\$/| F1 | the fix | \`true\` → 0 | done | $fresh_fix |/" "$MDIR/checkpoint.md"
git add "$MDIR/checkpoint.md" && git commit -q -m "chore: F1 is done"
if [ "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )" = QA ] \
   && grep -qF '30-handoff-qa.md was not rewritten after F1' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"; then
  pass "freshness: with an interface, a handoff committed before a done F<n> holds QA and names the fix"
else
  fail "freshness: with an interface, a handoff committed before a done F<n> holds QA and names the fix" \
       "phase QA and a reason naming F1" "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
fi
printf -- '\nThe fixed bug was retested after F1.\n' >> "$MDIR/30-handoff-qa.md"
git add "$MDIR/30-handoff-qa.md" && git commit -q -m "chore: the QA handoff rewritten after the fix"
assert_phase "freshness: the handoff committed after the fix lets QA pass" "REVIEW"
# Codex on PR #247 (10th round): the rewrite reverted brings the handoff back to the bytes of before
# the fix, under a commit that came after it.
git revert --no-edit HEAD >/dev/null
assert_phase "freshness: a handoff rewrite reverted after the fix holds QA again" "QA"
# Back to the world before the block: mixed reset (the config stays modified), the checkpoint from
# HEAD; the handoff in the tree is already the bytes the block started from.
git reset -q "$fresh_base"
git checkout -q -- "$MDIR/checkpoint.md"
assert_phase "the fixture is back where the next block starts, after the freshness worlds" "REVIEW"

# The closing handoff and the journey report can be at different points in the review history.
review_qa_fails="$fails"
review_qa_base="$(git rev-parse HEAD)"
review_report=docs/qa/reports/2030-01-01-review.md
review_note="$MDIR/review-qa-fixture.md"
review_handoff="$MDIR/30-handoff-qa.md"
cp "$review_handoff" "$SDD_STATE_FIX/review-qa-handoff.md"
cp docs/qa/reports/2026-01-01-fixture.md "$review_report"
git add -- "$review_report" && git commit -qm 'chore: the report before review corrections'
review_tested="$(git rev-parse HEAD)"
printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "$review_handoff"
git add -- "$review_handoff" && git commit -qm 'chore: the legacy skipped verdict before the review'
review_legacy="$(git rev-parse HEAD)"
printf -- '---\nfase: QA\nstatus: done\nqa_tested_head: %s\ngate: the journey passed\n---\n' \
  "$review_tested" > "$review_handoff"
git add -- "$review_handoff" && git commit -qm 'chore: QA records the tree it walked'

printf 'Review evidence\n' > "$review_note"
git add -- "$review_note" && git commit -qm 'docs: update a mission note'
printf '| R1 | A mission note | `true` → 0 | done | %s |\n' "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"
assert_phase 'a review correction limited to the handoff keeps the QA verdict' REVIEW
review_alias="$(cd "$FIX" && "$SDD" why "/$MISSION" QA 2>&1)"
assert_eq 'a leading slash preserves the verdict for a handoff-only correction' \
  'QA: report 2030-01-01-review.md closed, registry clean, suites green' "$review_alias"

printf 'New product behavior\n' > review-behavior.txt
git add -- review-behavior.txt && git commit -qm 'fix: change the tested behavior'
assert_why 'a later source change makes the verdict stale even when the recorded R only touched the handoff' \
  QA '30-handoff-qa.md was not revalidated after R1'
printf 'Implementation evidence\n' >> "$review_note"
git add -- "$review_note" && git commit -qm 'docs: record the review correction'
printf '| R2 | Change behavior and record it | `true` → 0 | done | %s |\n' \
  "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"
assert_phase 'a multi-commit review correction reopens QA' QA
assert_why 'QA identifies the review correction after the tested tree' QA '30-handoff-qa.md was not revalidated after R2'

printf -- '- The close still cites the old tested commit.\n' >> "$review_handoff"
git add -- "$review_handoff" && git commit -qm 'chore: rewrite the close with the old tested commit'
assert_why 'rewriting a handoff with the old tested head does not refresh QA' QA '30-handoff-qa.md was not revalidated after R2'

git checkout "$review_legacy" -- "$review_handoff"
git commit -qm 'chore: restore the legacy skipped verdict'
assert_why 'a restored legacy skip is rechecked with the latest outstanding review correction' QA '30-handoff-qa.md was not revalidated after R2'

record_review_close() {
  printf -- '---\nfase: QA\nstatus: done\nqa_tested_head: %s\ngate: the close reviewed the new tree\n---\n' \
    "$(git rev-parse HEAD)" > "$review_handoff"
  git add -- "$review_handoff" && git commit -qm 'chore: record the tree covered at QA close'
}
record_review_close
assert_why 'a fresh close cannot certify an old journey report' QA '2030-01-01-review.md was not retested after R2'
printf -- '- Review correction retested\n' >> "$review_report"
git add -- "$review_report" && git commit -qm 'chore: retest the corrected journey'
record_review_close
assert_phase 'the updated handoff and report restore the QA verdict' REVIEW
review_alias="$(cd "$FIX" && "$SDD" why "/$MISSION" QA 2>&1)"
assert_eq 'a leading slash recognizes the updated QA evidence' \
  'QA: report 2030-01-01-review.md closed, registry clean, suites green' "$review_alias"

printf 'A later change after the correction was retested\n' >> review-behavior.txt
git add -- review-behavior.txt && git commit -qm 'fix: update the candidate after the retest'
assert_why 'a product commit after a completed retest makes the prior close stale' \
  QA '30-handoff-qa.md was not revalidated after R2'
record_review_close
assert_why 'another close still needs a report covering the newer candidate' QA '2030-01-01-review.md was not retested after R2'
printf -- '- The follow-up change was retested\n' >> "$review_report"
git add -- "$review_report" && git commit -qm 'chore: retest the latest candidate'
record_review_close
assert_phase 'retesting and closing on the latest candidate restores REVIEW' REVIEW

# Commit only gitlinks here. The gate compares the recorded product tree without needing a
# submodule checkout, even when the target hides submodules in its ordinary diffs.
git update-index --add --cacheinfo "160000,$review_tested,review-dependency"
git commit -qm 'fix: include a product submodule in the candidate'
printf -- '- The product submodule was assessed\n' >> "$review_report"
git add -- "$review_report" && git commit -qm 'chore: test the candidate with a product submodule'
record_review_close
assert_phase 'QA accepts the tested submodule revision' REVIEW
git update-index --cacheinfo "160000,$review_legacy,review-dependency"
git commit -qm 'fix: update the product submodule'
git config diff.ignoreSubmodules all
assert_why 'QA sees a submodule commit regardless of diff display settings' \
  QA '30-handoff-qa.md was not revalidated after R2'
git config --unset diff.ignoreSubmodules

assert_eq 'QA revalidation follows the reviewed tree' "$review_qa_fails" "$fails"
assert_eq 'QA revalidation compares the full candidate' "$review_qa_fails" "$fails"

printf -- '- The updated submodule was retested\n' >> "$review_report"
git add -- "$review_report" && git commit -qm 'chore: retest the updated submodule'
record_review_close
printf 'Review follow-up\n' >> "$review_note"
git add -- "$review_note" && git commit -qm 'docs: record a review follow-up'
printf '| R3 | Record the follow-up | `true` → 0 | done | %s |\n' \
  "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"

review_todo='review-records/findings.md'
review_records=("$review_todo" tests/health-baseline.txt README.md CONTEXT.md KAIZEN_LOG.md docs/review-record.md)
review_records_fails="$fails"
for review_path in "${review_records[@]}"; do
  mkdir -p -- "$(dirname -- "$review_path")"
  printf 'Post-verdict record\n' >> "$review_path"
  git add -- "$review_path" && git commit -qm "docs: update $review_path"
  TODO_FILE="$review_todo" assert_phase "a change to $review_path preserves the QA verdict" REVIEW
done
assert_eq 'QA revalidation ignores the records written after its verdict' "$review_records_fails" "$fails"

review_candidate_fails="$fails"
for review_path in docs/adr/x.md agents/x.md review-behavior.txt CHANGELOG.md README.md/nested.sh; do
  if [ "$review_path" = README.md/nested.sh ]; then
    git mv -- README.md "$review_note.archive"
  fi
  mkdir -p -- "$(dirname -- "$review_path")"
  printf 'Candidate change\n' >> "$review_path"
  git add -- "$review_path" && git commit -qm "fix: change $review_path after QA"
  TODO_FILE="$review_todo" assert_why "a change to $review_path reopens QA" \
    QA '30-handoff-qa.md was not revalidated after R3'
  git revert --no-edit HEAD >/dev/null
  TODO_FILE="$review_todo" assert_phase "reverting $review_path restores the QA verdict" REVIEW
done
assert_eq 'QA revalidation still follows docs subfolders, agents and code' "$review_candidate_fails" "$fails"

git restore --source="$review_qa_base" --staged --worktree -- "${review_records[@]}"
git reset -q "$review_qa_base"
git checkout -q -- "$MDIR/checkpoint.md"
cp "$SDD_STATE_FIX/review-qa-handoff.md" "$review_handoff"
rm -f -- "$review_report" "$review_note" review-behavior.txt

echo "== QA phase — project WITHOUT an interface =="
# With no E2E_CMD and no APP_URL the docs/qa/ tree is never created by anyone. Here the gate
# measures the handoff: `status: done` only passes together with the evidence of the journey.
sed -i 's|^E2E_CMD="true"|E2E_CMD=""|; s|^APP_URL=.*||' .sdd/config.sh
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
assert_phase "no interface, 'done' with no evidence does not pass" "QA"
assert_why   "QA asks for the journey evidence" "QA" "evidence of the journey|no interface"

# The template's own fill-in is not evidence (issue #103). templates/handoff.md ships a `gate:` line
# wrapped in angle brackets, and a handoff copied without touching it passed this gate with "journey
# walked without a browser interface" — the hole I3 closed in gate_REVIEW, alive one gate earlier.
# One placeholder() judges both gates now. The line is COPIED from the template, never retyped, so
# this world moves when the template does; the floor proves the copy landed.
TMPL_GATE="$(grep '^gate: <' "$ROOT/templates/handoff.md" || true)"
[ "$(grep -c . <<< "$TMPL_GATE")" = 1 ] \
  || fail "template gate: fixture" "exactly one 'gate: <…>' line in templates/handoff.md" "${TMPL_GATE:-none}"
printf -- '---\nfase: QA\nstatus: done\n%s\n---\n' "$TMPL_GATE" > "$MDIR/30-handoff-qa.md"
assert_phase "no interface, the template's untouched gate: line is not evidence" "QA"
assert_why   "...and the reason says it is still a placeholder" "QA" "gate:. .*still a placeholder"
printf -- '---\nfase: QA\nstatus: done\ngate: TODO\n---\n' > "$MDIR/30-handoff-qa.md"
assert_phase "no interface, a bare fill-in word in gate: is not evidence either" "QA"

printf -- '---\nfase: QA\nstatus: done\ngate: "1 journey walked in the CLI; 1 finding became F1"\n---\n' \
  > "$MDIR/30-handoff-qa.md"
assert_phase "no interface, 'done' WITH evidence passes" "REVIEW"

# The status enum, positively (issue #205): the gate read `skipped` and `blocked` and let every
# other value through as `done`. Three worlds over the evidence that just passed, one per way a
# loosening could come back: the template's literal (COPIED, like TMPL_GATE above — a "contains
# done" match accepts it), `BLOCKED` (a case-blind match reads it as the stop and a done-by-default
# reads it as success), and no status line at all (an `''` arm). The read happens before the
# interface split, so one branch measures both.
TMPL_STATUS="$(grep '^status: <' "$ROOT/templates/handoff.md" || true)"
[ "$(grep -c . <<< "$TMPL_STATUS")" = 1 ] \
  || fail "template status: fixture" "exactly one 'status: <…>' line in templates/handoff.md" "${TMPL_STATUS:-none}"
QA_EVIDENCE='gate: "1 journey walked in the CLI; 1 finding became F1"'
printf -- '---\nfase: QA\n%s\n%s\n---\n' "$TMPL_STATUS" "$QA_EVIDENCE" > "$MDIR/30-handoff-qa.md"
assert_phase "QA: the template's untouched status: line does not pass" "QA"
assert_why   "...and the reason names the invalid status" "QA" "30-handoff-qa.md has invalid status '<done"
printf -- '---\nfase: QA\nstatus: BLOCKED\n%s\n---\n' "$QA_EVIDENCE" > "$MDIR/30-handoff-qa.md"
assert_phase "QA: a status outside done|blocked|skipped does not pass" "QA"
printf -- '---\nfase: QA\n%s\n---\n' "$QA_EVIDENCE" > "$MDIR/30-handoff-qa.md"
assert_phase "QA: a missing status line does not pass" "QA"
assert_why   "...and the reason names the empty status" "QA" "invalid status ''"
printf -- '---\nfase: QA\nstatus: done\n%s\n---\n' "$QA_EVIDENCE" > "$MDIR/30-handoff-qa.md"
assert_phase "QA: back to 'done' with evidence, the world passes again" "REVIEW"

# The freshness reads before the interface split, so the walk sdd-qa does itself is held the same
# way: the same handoff, committed before a done F<n>, holds QA here too.
fresh_base="$(git rev-parse HEAD)"
git add "$MDIR/30-handoff-qa.md" && git commit -q --allow-empty -m "chore: the QA handoff before the fix"
git commit -q --allow-empty -m "fix: F1"
printf '| F1 | the fix | `true` → 0 | done | %s |\n' "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"
git add "$MDIR/checkpoint.md" && git commit -q -m "chore: F1 is done"
if [ "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )" = QA ] \
   && grep -qF '30-handoff-qa.md was not rewritten after F1' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"; then
  pass "freshness: without an interface, the same handoff holds QA too"
else
  fail "freshness: without an interface, the same handoff holds QA too" \
       "phase QA and a reason naming F1" "$( cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
fi
git reset -q "$fresh_base"
git checkout -q -- "$MDIR/checkpoint.md"
assert_phase "QA: the world before the freshness check passes again" "REVIEW"

# ...and the deferred debt is named HERE too. The registry loop in gate_QA runs on both branches —
# it reads $QA_DOCS_PATH/bugs/ without asking whether the repo has an interface — but the sentence
# that names the deferred bugs used to live inside `if [ -n "$report" ]`, and only the interface
# branch ever assigns `report`. So the one channel ADR 0009 offers against ADR 0006's "debt ages
# out of sight" went silent in exactly the repo that has no other channel, and no probe covered it:
# every genre assertion above runs with E2E_CMD and APP_URL set. The bug registry is durable across
# missions while this config is not, so "a repo with no interface has no docs/qa/ tree" is an
# assumption, never a guarantee.
#
# DIFFERENTIAL on the branch, not just on the name: the second term demands the no-interface
# sentence be the one that carried it. Asserting only `named:1` would be satisfied by a runner that
# fell through to the interface branch, which is the other way this could go wrong.
NOIF_BUG="$FIX/docs/qa/bugs/BUG-20260104-noif.md"
printf -- '# Offline bug\n- **Status:** open\n- **Closable by:** agent\n' > "$NOIF_BUG"
assert_why "no interface: an open technical bug still holds QA after the journey" \
  "QA" "1 bug\(s\) with Status: open"
sed -i 's/Status:\*\* open/Status:** verified/' "$NOIF_BUG"
assert_phase "no interface: a recorded verified retest lets QA pass" "REVIEW"
{ printf '# BUG-20260104-noif: decided by a human, another mission pays\n'
  printf -- '- **Status:** open <!-- open | fixed | verified | wont-fix | invalid -->\n'
  printf -- '- **Closable by:** deferred <!-- agent | human | deferred -->\n'
  printf -- '%s\n' "$GENRE_DECIDED"
} > "$NOIF_BUG"
noif_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
noif_why="$(   cd "$FIX" && "$SDD" why "$MISSION" QA 2>&1 )"
assert_eq "no interface: deferred still does not block, and the reason still names it" \
  "REVIEW named:1 branch:1" \
  "$noif_phase named:$( grep -cF '1 deferred (visible, not blocking): BUG-20260104-noif' <<< "$noif_why" ) branch:$( grep -cF 'without a browser interface' <<< "$noif_why" )"
rm -f "$NOIF_BUG"
assert_phase "no interface, the registry is clean again" "REVIEW"
# The QA half of the did-not-run reason (item 5 of L3): here gate_QA reaches the suite, so the
# reason it gives for a TEST_CMD that cannot start is read now; the REVIEW half is read where
# gate_REVIEW reaches it, and the assertion is written there.
norun_qa="$(norun_why '.venv/bin/python -m pytest' QA)"
assert_phase "QA: TEST_CMD put back after the did-not-run world" "REVIEW"

# skipped short-circuits everything
cp "$MDIR/30-handoff-qa.md" "$MDIR/30.bak"
printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "$MDIR/30-handoff-qa.md"
assert_phase "qa: skipped skips the whole phase" "REVIEW"
# The reason says what the runner read (the handoff's status), never a property of the diff it did
# not measure: the old text claimed "diff has no user-visible change", which only the session that
# wrote the handoff ever judged.
assert_why "the skipped reason names the handoff that declares it" "QA" \
  "30-handoff-qa.md declares status: skipped"
assert_why_absent "the skipped reason no longer claims a property of the diff" "QA" "user-visible"
mv "$MDIR/30.bak" "$MDIR/30-handoff-qa.md"

# --- REVIEW ----------------------------------------------------------------
echo "== REVIEW phase =="
# PROVENANCE of the three tables below: skills/codereview/references/report-template.md:152-172
# (chewiesoft-marketplace plugin, contract v1.13.0+). They are the 7 real criteria plus the
# `**Overall**` row, in the skill's order — not an invented sample. A 3-row fixture does not
# exercise the parser the way the real report does. Criterion names and grades belong to the
# skill and are never translated.
cat > "$MDIR/40-review-r1.md" <<'EOF'
# Review r1
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | B | one HIGH |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | A | clean |
| **Overall** | **B** | |
EOF
assert_phase "a review graded B does not pass" "REVIEW"
assert_why   "REVIEW reports the exact grade" "REVIEW" "Security = B"

# --- the TL;DR cap, port 3 of 3 ------------------------------------------------
# `## Fim` closes the section on purpose: without a following `## ` heading the count would run to
# the end of the file and this assertion would be about a number nobody chose. `### Overall Grade`
# does NOT close it — `^## ` wants a space in the third column — which is exactly the kind of thing
# a fixture written from memory gets wrong.
cp "$MDIR/40-review-r1.md" "$MDIR/40.bak"
{ printf '## TL;DR\n'; awk 'BEGIN{for(i=1;i<=21;i++) print "l" i}'; printf '## Fim\n'; cat "$MDIR/40.bak"; } > "$MDIR/40-review-r1.md"
assert_why   "REVIEW refuses a TL;DR over the cap" "REVIEW" "TL;DR is 21 lines"
mv "$MDIR/40.bak" "$MDIR/40-review-r1.md"
assert_why   "and back under the cap REVIEW goes back to reporting the grade" "REVIEW" "Security = B"

# L1 of the 2026-09-03 audit: Grade A is required on every criterion, except the rows named in
# REVIEW_PROSE_CRITERIA (Documentation, Overall — graded on the mission's own prose), which pass at
# REVIEW_PROSE_MIN_GRADE (B). Measured on
# 20260902-o-rascunho-legado-fala-cru: four rounds, ~US$ 133, zero functional findings, every round
# blocked on `Documentation = B`, each prose fix writing new prose for the next round to grade. The
# floor is a config key and the list is a config key, so both are probed both ways below.
review_with() { # review_with <Security grade> <Documentation grade> — r1 in the template's shape
  cat > "$MDIR/40-review-r1.md" <<EOF
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | $1 | measured |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | $2 | two docstrings still generalise |
| **Overall** | **B** | prose only |
EOF
}
review_with A B
git add -A && git commit -qm "chore: r1 with Documentation at B"
assert_phase "Documentation at B, A everywhere a sensor exists: the round is over" "DOCS"
review_with A C
git add -A && git commit -qm "chore: r1 with Documentation at C"
assert_phase "Documentation at C is below the floor and does not pass" "REVIEW"
assert_why   "REVIEW names the criterion, the grade and the floor" "REVIEW" "Documentation = C.*REVIEW_PROSE_MIN_GRADE=B"
review_with A B
printf 'REVIEW_PROSE_CRITERIA="Overall"\n' >> .sdd/config.sh
git add -A && git commit -qm "chore: Documentation no longer tolerated"
assert_phase "taking Documentation out of REVIEW_PROSE_CRITERIA makes its B fail again" "REVIEW"
assert_why   "and the reason names the strict rule" "REVIEW" "Documentation = B.*outside REVIEW_PROSE_CRITERIA"
sed -i '/^REVIEW_PROSE_CRITERIA=/d' .sdd/config.sh
# The tolerated set is named POSITIVELY: a row the config does not know is strict, so a renamed
# criterion or a typo cannot buy the floor. Found by the check-autonomy fixture whose only row is
# `Correctness | B`, which a first draft (naming the strict six instead) let through.
cat > "$MDIR/40-review-r1.md" <<'EOF'
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Securlty | B | a typo in the name would have bought the floor |
| Documentation | A | clean |
EOF
git add -A && git commit -qm "chore: a criterion nobody knows, at B"
assert_phase "a criterion name the config does not know stays strict at B" "REVIEW"
assert_why   "and is named as such" "REVIEW" "Securlty = B.*outside REVIEW_PROSE_CRITERIA"
review_with A C
printf 'REVIEW_PROSE_MIN_GRADE="C"\n' >> .sdd/config.sh
git add -A && git commit -qm "chore: floor lowered to C"
assert_phase "REVIEW_PROSE_MIN_GRADE=C lowers the floor and the C passes" "DOCS"
sed -i '/^REVIEW_PROSE_MIN_GRADE=/d' .sdd/config.sh
review_with A —
git add -A && git commit -qm "chore: Documentation not analysed"
assert_phase "a '—' on a tolerated criterion still fails: not analysed is not a grade" "REVIEW"
# The grade as the author wrote it (yokoten of issue #50): a cell in code spans is the grade it
# carries. The rationale column already dropped backticks; the grade dropped only `*`, so `` `A` ``
# failed as "Security = `A`" and bought a paid round. The pair is differential — a normaliser that
# accepted anything would pass the first line and fail the second.
review_with '`A`' B
git add -A && git commit -qm "chore: r1 with a backticked A"
assert_phase "a backticked grade is read as the grade it carries" "DOCS"
review_with '`B`' B
git add -A && git commit -qm "chore: r1 with a backticked B"
assert_phase "a backticked grade below A still fails" "REVIEW"
assert_why   "...and the reason reads it as the bare grade" "REVIEW" "Security = B "
review_with B A
git add -A && git commit -qm "chore: back to Security at B"

# The REVIEW⇄EXEC loop, in both directions. Since `20260901-o-revisor-so-acha` a round that found
# something does not fix it in place: it writes an `R<n>` row into the SAME checkpoint table and
# ends. Nothing in the runner had to learn about the prefix — `current_phase()` walks
# `PLAN TICKET EXEC QA REVIEW …` and returns the first red gate, so a pending row fails `gate_EXEC`
# two phases before `gate_REVIEW` is ever read. That is the route the QA's `F<n>` already takes; the
# assertions below pin it for the reviewer's rows too, because a checkpoint parser taught to
# recognise `I`/`F` would silently strand every round of every future mission.
#
# Three worlds, each catching a defect the others cannot (issue #111: this comment used to say the
# second is what keeps the first from being vacuous, and the realistic sabotage measured otherwise).
#   - a PENDING R1 must hand the ball to EXEC: the one a parser blind to `R<n>` fails;
#   - a DONE R1 must hand it back to REVIEW: the one a runner that never leaves EXEC fails. It stays
#     green under the blind parser — the review is at B, so REVIEW is derived whether the row is
#     read or not;
#   - a DONE R1 whose commit is not in the history must keep it in EXEC: the second world that fails
#     under the blind parser, and the only one that shows a done R row is READ and not skipped.
cp "$MDIR/checkpoint.md" "$MDIR/checkpoint.rn.bak"
printf '%s\n' '| R1 | finding #1 of r1 becomes an increment | `true` → 0 | pending | — |' >> "$MDIR/checkpoint.md"
assert_phase "a review graded B with a pending R1 hands the ball to EXEC" "EXEC"

git add -A && git commit -qm "chore: r1 with a pending R1"
R1_HASH="$(git rev-parse --short HEAD)"
sed -i "s@| R1 | finding #1 of r1 becomes an increment | \`true\` → 0 | pending | — |@| R1 | finding #1 of r1 becomes an increment | \`true\` → 0 | done | $R1_HASH |@" \
  "$MDIR/checkpoint.md"
# Dies loud if it sabotaged nothing: a `sed` whose pattern rotted would leave the row `pending` and
# the assertion below would then be measuring the line above it a second time.
if grep -qF "| R1 | finding #1 of r1 becomes an increment | \`true\` → 0 | done | $R1_HASH |" "$MDIR/checkpoint.md"; then
  pass "fixture: the R1 row really closed with a commit that is in the history"
else
  fail "R1-done fixture" "an R1 row marked done with a real hash" "$(grep '^| R1' "$MDIR/checkpoint.md")"
fi
assert_phase "and once R1 is done the ball comes back to REVIEW" "REVIEW"
sed -i "s@| done | $R1_HASH |@| done | deadbee |@" "$MDIR/checkpoint.md"
if grep -qF '| R1 | finding #1 of r1 becomes an increment | `true` → 0 | done | deadbee |' "$MDIR/checkpoint.md"; then
  pass "fixture: the R1 row is done with a commit that is not in the history"
else
  fail "R1-unreachable fixture" "an R1 row marked done with the hash deadbee" "$(grep '^| R1' "$MDIR/checkpoint.md")"
fi
assert_phase "a done R1 whose commit is not in the history keeps the ball in EXEC" "EXEC"
mv "$MDIR/checkpoint.rn.bak" "$MDIR/checkpoint.md"

# The `—` with "Not analyzed" is what the skill emits on a focused review
# (report-template.md:156): a partial review is not a review, and the gate fails it. Copied from
# there, wording included.
cat > "$MDIR/40-review-r2.md" <<'EOF'
# Review r2
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | — | Not analyzed (focused review on runner) |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | A | clean |
| **Overall** | **A** | |
EOF
assert_phase "a '—' criterion (not analysed) fails too" "REVIEW"

# A real report has sections AFTER the grade table, at a HIGHER level (`##`). The parser used to
# stop only at `###`, kept reading the following tables and failed an all-A report on finding a
# `Commit` column. The fixture reproduces that shape on purpose — what matters here is the
# heading LEVEL, not the words in the headings.
cat > "$MDIR/40-review-r3.md" <<'EOF'
# Review r3
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | A | clean |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | A | clean |
| **Overall** | **A** | nothing left open |

## Grading Scale

- **A**: No CRITICAL/HIGH findings; at most minor MEDIUM/LOW items.

---

## Fixes this round

| Commit | What |
|---|---|
| abc1234 | fixes the test |

## Findings recorded in the findings file

| ID | Severity | Destination |
|---|---|---|
| R1-03 | MEDIUM | TODO.md |
EOF
assert_phase "an earlier r<N> without the Overall Grade section does not matter: the last one counts" "REVIEW"
assert_why   "REVIEW reports a dirty tree before approving" "REVIEW" "tree dirty|working tree"

# The round the gate reads is the LATEST BY VERSION, not the last name in the alphabet. With a
# lexicographic order `r10` sorts between `r1` and `r2`, so from the tenth round on the gate would
# read `r3` — an old review, already approved — and let the mission through while the round that
# actually ran sits on disk unread. REVIEW_MAX_ITER is 3 today, which is exactly why this has to
# be a sensor and not a comment: the day someone raises the ceiling the bug arrives silently.
#
# The fixture is the smallest one that separates the two orders: r10 is the ONLY failing report
# among r1/r2/r3/r10, so a lexicographic runner picks r3, finds it all-A and advances to DOCS,
# while a version-ordering runner stays in REVIEW naming r10. Grade C, not the B of r1: the reason
# has to name a grade no other fixture in this file can produce.
cat > "$MDIR/40-review-r10.md" <<'EOF'
# Review r10
### Overall Grade

| Criterion | Grade | Rationale |
|-----------|-------|-----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | C | injection left open |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | A | clean |
| **Overall** | **C** | one HIGH left open |
EOF
git add -A && git commit -qm "chore: review r10"
assert_phase "the tenth round counts, not the third: r10 > r3 by version" "REVIEW"
assert_why   "REVIEW quotes the grade of the version-ordered pick" "REVIEW" "40-review-r10\.md: Security = C"
assert_why_absent "the lexicographic pick (r3) is not the file the gate read" "REVIEW" "40-review-r3\.md"

# r10 turns green and the phase advances — proving the gate advances BECAUSE of r10, not despite
# it. Without this second half the assertion above would also pass on a runner that simply never
# leaves REVIEW.
sed -i 's/^| Security | C |.*/| Security | A | clean |/;s/^| \*\*Overall\*\* .*/| **Overall** | **A** | nothing left open |/' \
  "$MDIR/40-review-r10.md"
git add -A && git commit -qm "chore: review"

# The dirty-tree refusal of gate_REVIEW is SCOPED to what the round writes (issue 115): its report,
# checkpoint.md and checkpoint-notas.md. Unscoped, a dirty tree a LATER phase left — a DOCS session
# that died with a new doc on disk — sent the mission back to REVIEW and bought a whole new round.
# Three worlds, each undone before the next; the original assertion below is the control that the
# fixture came back clean.
mkdir -p docs/guide && : > docs/guide/new.md; printf '# Docs\n' > "$MDIR/45-docs.md"
assert_phase "a dirty tree a later phase left does not send the mission back to REVIEW" "DOCS"
assert_why_absent "and the reason REVIEW gives is not the dirty-tree refusal" "REVIEW" \
  "working tree dirty after the review"
rm -rf docs/guide "$MDIR/45-docs.md"
# World 2 is the one that kills an EMPTY scope from the right side: without it, a gate that looked
# at nothing at all would pass world 1 too.
printf '\n' >> "$MDIR/checkpoint.md"
assert_phase "a dirty checkpoint.md the review left still holds REVIEW" "REVIEW"
assert_why "and the reason REVIEW gives is the dirty-tree refusal" "REVIEW" "working tree dirty after the review"
git checkout -- "$MDIR/checkpoint.md"
printf -- '- nota\n' > "$MDIR/checkpoint-notas.md"
assert_phase "a dirty checkpoint-notas.md the review appended still holds REVIEW" "REVIEW"
rm -f "$MDIR/checkpoint-notas.md"
# World 4: the scope also carries HAT_WRITES_BASE, which the reviewer's hat declares it writes
# (principle 5 sends its out-of-scope finding to TODO_FILE). A round that registered a finding and
# died before committing it is the round's own dirt, and it holds REVIEW like the three above.
printf 'x\n' >> TODO.md
assert_phase "a dirty TODO_FILE the review wrote still holds REVIEW" "REVIEW"
assert_why "and the reason REVIEW gives for TODO_FILE is the dirty-tree refusal" "REVIEW" \
  "working tree dirty after the review"
git checkout -- TODO.md
assert_phase "last review all Grade A, suite green, clean tree" "DOCS"

# The separator row prettier and markdownlint actually write. GFM spells column alignment with
# colons — `|:---|:---:|---:|` — and the `/^-+$/` skip does not match a cell that starts or ends
# with one, so the separator became a criterion: `: = ---` , a grade no reviewer wrote, on a
# criterion named `:`. REVIEW then loops to its ceiling with a GATE_WHY naming no criterion at all,
# and every round costs a session. Nothing in the kit writes these colons — a formatter run over
# the target repo does, which is why no fixture had them until now.
cat > "$MDIR/40-review-r11.md" <<'EOF'
# Review r11
### Overall Grade

| Criterion | Grade | Rationale |
|:----------|:-----:|:----------|
| Code Quality (Zen) | A | clean |
| Type Safety | A | clean |
| Error Handling | A | clean |
| Security | A | clean |
| Performance | A | clean |
| Test Coverage | A | clean |
| Documentation | A | clean |
| **Overall** | **A** | nothing left open |
EOF
git add -A && git commit -qm "chore: review r11, formatter-aligned"
assert_phase "an alignment-colon separator row is not a criterion" "DOCS"
assert_why_absent "and the reason does not name the separator as a criterion" "REVIEW" "^:|= ---|:---"

# --- the REVIEW ceiling counts rounds in total, not per invocation ----------
# `attempts` is a `local -A` of cmd_run, born with the PROCESS. REVIEW_MAX_ITER therefore only ever
# capped ONE `sdd run`: three rounds, escalate — and the next `sdd run` handed out three more, for
# ever, on the most expensive phase in the kit. The rounds are on disk as `40-review-r<N>.md`, which
# is where the whole kit derives its state from.
#
# The fixture already carries r1, r2, r3, r10 and r11. Make r11 red so REVIEW is derived again.
sed -i 's/^| Security | A | clean |/| Security | C | injection left open |/;s/^| \*\*Overall\*\* .*/| **Overall** | **C** | one HIGH left open |/' \
  "$MDIR/40-review-r11.md"
git add -A && git commit -qm "chore: review r11 red again"
assert_phase "fixture: REVIEW is the derived phase again" "REVIEW"

review_sessions_spent() { phase_sessions_spent REVIEW; }
for review_settings in default zero; do
  rv_before="$(review_sessions_spent)"
  if [ "$review_settings" = default ]; then
    out_uncapped="$( cd "$FIX" && "$SDD" run "$MISSION" --max-phases 1 2>&1 )"
  else
    out_uncapped="$( cd "$FIX" && REVIEW_MAX_ITER=0 "$SDD" run "$MISSION" --max-phases 1 2>&1 )"
  fi
  rv_after="$(review_sessions_spent)"
  if [ "$rv_after" -gt "$rv_before" ] && ! grep -qF 'rounds IN TOTAL' <<< "$out_uncapped"; then
    pass "uncapped REVIEW ($review_settings) opens a session after round 11"
  else
    fail "uncapped REVIEW ($review_settings) opens a session after round 11" \
         'a new REVIEW session without a round-ceiling stop' "$rv_before → $rv_after log(s): $(tail -3 <<< "$out_uncapped")"
  fi
done

# Renumbering an unchanged failing report must not buy another uncapped session.
mkdir -p "$FIX/.git/review-bin"
cat > "$FIX/.git/review-bin/claude" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
for round in 12 13 14; do
  report="$SDD_TEST_REVIEW_DIR/40-review-r$round.md"
  [ ! -e "$report" ] || continue
  if [ "$SDD_TEST_REVIEW_KIND" = missing-table ]; then
    printf '# Review without a grade table\n' > "$report"
  else
    cp -- "$SDD_TEST_REVIEW_DIR/40-review-r11.md" "$report"
  fi
  git add -- "$report"
  git commit -qm "fixture: another unchanged review"
  exit 0
done
exit 98
STUB
chmod +x "$FIX/.git/review-bin/claude"
for review_kind in same-grade missing-table; do
  rv_expected=1
  # The first report changes the reason from a bad grade to a missing table.
  [ "$review_kind" != missing-table ] || rv_expected=2
  rv_before="$(review_sessions_spent)"
  rv_rc=0
  rv_stalled="$(cd "$FIX" && PATH="$FIX/.git/review-bin:$PATH" SDD_TEST_REVIEW_DIR="$MDIR" \
    SDD_TEST_REVIEW_KIND="$review_kind" REVIEW_MAX_ITER=0 BUDGET_MISSION_USD=0 \
    "$SDD" run "$MISSION" --max-phases "$((rv_expected + 1))" 2>&1)" || rv_rc=$?
  rv_after="$(review_sessions_spent)"
  desc="uncapped REVIEW stops when only the report number moves ($review_kind)"
  if [ "$rv_rc" -eq 3 ] && [ "$((rv_after - rv_before))" -eq "$rv_expected" ] &&
     grep -qF 'BLOCKED in REVIEW — no work a session could do' <<< "$rv_stalled"; then
    pass "$desc"
  else
    fail "$desc" "$rv_expected new REVIEW session(s), then rc 3 for no work" \
      "rc $rv_rc, $rv_before → $rv_after sessions: $(tail -4 <<< "$rv_stalled")"
  fi
  rm -f -- "$MDIR/40-review-r12.md" "$MDIR/40-review-r13.md" "$MDIR/40-review-r14.md"
  git add -A -- "$MDIR" && git commit -qm 'fixture: restore the red review round'
done

printf 'REVIEW_MAX_ITER=3\n' >> .sdd/config.sh
git add -- .sdd/config.sh && git commit -qm "chore: configure a positive review ceiling"
rv_before="$(review_sessions_spent)"
out_rv="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; rc_rv=$?
rv_after="$(review_sessions_spent)"
if [ "$rc_rv" -eq 3 ] && [ "$rv_after" -eq "$rv_before" ] \
   && grep -q "rounds IN TOTAL" <<< "$out_rv"; then
  pass "a fresh sdd run refuses round N+1 past REVIEW_MAX_ITER (exit 3, no session spent)"
else
  fail "a fresh sdd run refuses round N+1 past REVIEW_MAX_ITER (exit 3, no session spent)" \
       "exit 3, the disk-derived ceiling, and no new REVIEW session log" \
       "exit $rc_rv, $rv_before → $rv_after log(s): $(tail -3 <<< "$out_rv")"
fi

# The headline and the sentence that makes it true travel on the SAME channel. With the ceiling
# derived from disk the count in the headline is `0` — this invocation opened no session, because
# the ceiling refused before it could — so read alone it looks like a runner bug. `bad` writes to
# stderr and `dim` to stdout: with the note on `dim`, `sdd run 2>/dev/null` kept the sentence and
# dropped the headline, and `sdd run >file` kept the headline and dropped the sentence.
#
# `2>&1 >/dev/null` and not `2>&1`: the order matters and it is the whole assertion. stderr is
# pointed at the capture FIRST, then stdout is thrown away, so what comes back is stderr ALONE.
# Every other assertion in this file merges the two and is green whichever channel each half took
# — this is the only one that can tell them apart, which is why the note above it says so.
err_rv="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 >/dev/null )"
if grep -q "BLOCKED in REVIEW" <<< "$err_rv" && grep -q "rounds IN TOTAL" <<< "$err_rv"; then
  pass "the ceiling note rides the same channel as the headline it explains"
else
  fail "the ceiling note rides the same channel as the headline it explains" \
       "stderr alone carrying BOTH the headline and the 'rounds IN TOTAL' sentence" \
       "stderr alone: $(tail -3 <<< "$err_rv")"
fi
# And the other half, or the assertion above is satisfied by a runner that shouts everything on
# stderr and leaves stdout empty: the navigation hint is NOT an escalation line and stays on stdout.
out_only_rv="$( cd "$FIX" && "$SDD" run "$MISSION" 2>/dev/null )"
if grep -q "shows the full state" <<< "$out_only_rv"; then
  pass "and the navigation hint stays on stdout, where it was"
else
  fail "and the navigation hint stays on stdout, where it was" \
       "stdout alone carrying the 'sdd status' hint" "stdout alone: $(tail -3 <<< "$out_only_rv")"
fi

# The differential, one config key apart: with the ceiling above the rounds on disk, the SAME state
# spends a session. Without it, a runner that escalated on every derived REVIEW would pass the
# assertion above while making the phase unreachable.
printf 'REVIEW_MAX_ITER=99\n' >> .sdd/config.sh
git add -A && git commit -qm "chore: raise the review ceiling"
out_rv2="$( cd "$FIX" && "$SDD" run "$MISSION" --max-phases 1 2>&1 )"; rc_rv2=$?
if [ "$(review_sessions_spent)" -gt "$rv_after" ]; then
  pass "with REVIEW_MAX_ITER above the rounds on disk the same state opens a session"
else
  fail "the ceiling is what refuses, not the phase itself" "a new REVIEW session log" \
       "exit $rc_rv2: $(tail -3 <<< "$out_rv2")"
fi

# And `--phase REVIEW` is a human asking for one specific round with their eyes on it: the
# disk-derived ceiling does not apply to the forced path, or the round that unblocks the mission
# could never be run.
sed -i '/^REVIEW_MAX_ITER=99$/d' .sdd/config.sh
git add -A && git commit -qm "chore: back to the default ceiling"
rv3="$(review_sessions_spent)"
out_rv3="$( cd "$FIX" && "$SDD" run "$MISSION" --phase REVIEW 2>&1 )"; rc_rv3=$?
if [ "$(review_sessions_spent)" -gt "$rv3" ]; then
  pass "--phase REVIEW still runs the round a human asked for"
else
  fail "--phase REVIEW still runs the round a human asked for" "a new REVIEW session log" \
       "exit $rc_rv3: $(tail -3 <<< "$out_rv3")"
fi

# Back to green so the phases below carry on from DOCS.
sed -i 's/^| Security | C |.*/| Security | A | clean |/;s/^| \*\*Overall\*\* .*/| **Overall** | **A** | nothing left open |/' \
  "$MDIR/40-review-r11.md"
git add -A && git commit -qm "chore: review r11 green"
assert_phase "with the ceiling fixture gone the mission is back at DOCS" "DOCS"
sed -i '/^REVIEW_MAX_ITER=3$/d' .sdd/config.sh
git add -- .sdd/config.sh && git commit -qm "chore: restore the default review setting"

# --- the Rationale column ---------------------------------------------------
#
# DIFFERENTIAL, and it has to be: the extractor read `crit = f[2]; grade = f[3]` and never touched
# `f[4]`, so a table with `A` on every row and the literal `PREENCHER` on every justification
# bought a green gate. Not a hypothesis — the live instance is
# docs/handoffs/20260818-lote-facil/40-review-r1.md, whose own `gate:` field records that the round
# left `PREENCHER` in all seven rationales. An `A` that no sentence supports is exactly the label
# this repo refuses to accept in place of an artifact.
#
# The nine worlds below differ ONLY in the Rationale column and in the `gate:` frontmatter — same
# file name, same criteria, same grades, same tree state. Asserting one of them alone would not say
# WHICH column the gate read: a runner that never leaves REVIEW satisfies the refusing worlds, and
# one that reads nothing at all satisfies the accepting ones. The pair is what distinguishes them.
#
# The two accepting worlds are not decoration either. World 5 is the near miss the refusal must
# NOT eat (a real sentence that happens to contain `<A>`): the rule targets the WHOLE cell being a
# placeholder, never the presence of the character. World 6 carries `clean`, `n/a` and `—`, which
# are the codereview skill's own terse rationales (report-template.md:154-156) — refusing them
# would make the gate contradict the skill it parses, which is the SQ-97 gate_DOCS bug again.
i3_bad=0
# Counted, never written in prose. The failure line used to say "the 6 worlds above" while nine ran
# below it, and it stayed 6 as the block grew — the same class CLAUDE.md names with `44 caught of
# 44`: a number in a rubric with no command beside it expires quietly. Every `_phase` helper in this
# file now increments its own tally, so the sentence can only be wrong if the tally is.
i3_worlds=0
i3_rows=("Code Quality (Zen)" "Type Safety" "Error Handling" "Security" "Performance" "Test Coverage" "Documentation")

write_r11() { # write_r11 <rationale on every row> [gate: frontmatter value] — latest round by version
  # The literal @empty@ writes the key with NO value at all. That is a third world, not a spelling
  # of the second: an omitted argument means the key is ABSENT (six rounds on disk in this repo are
  # like that, and the gate leaves them alone), while `gate:` written and left blank is a round
  # claiming a seal it never filled. frontmatter() cannot tell them apart on its own — it prints
  # the same empty string for both — so the fixture has to be able to build both.
  local rat="$1" gate="${2-}" c
  {
    if [ "$gate" = '@empty@' ]; then printf -- '---\nfase: REVIEW\nrodada: 11\ngate:\n---\n\n'
    elif [ -n "$gate" ]; then printf -- '---\nfase: REVIEW\nrodada: 11\ngate: %s\n---\n\n' "$gate"; fi
    printf '# Review r11\n\n### Overall Grade\n\n'
    printf '| Criterion | Grade | Rationale |\n|-----------|-------|-----------|\n'
    for c in "${i3_rows[@]}"; do printf '| %s | A | %s |\n' "$c" "$rat"; done
    printf '| **Overall** | **A** | %s |\n' "$rat"
  } > "$MDIR/40-review-r11.md"
}

commit_r11() { git add -A && git commit -qm "chore: review r11" >/dev/null; }

i3_phase() { # i3_phase <world> <expected phase>
  local world="$1" want="$2" got
  i3_worlds=$((i3_worlds + 1))
  got="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
  [ "$got" = "$want" ] && return 0
  printf '         world "%s": expected phase %s, got %s\n' "$world" "$want" "$got" >&2
  i3_bad=$((i3_bad + 1))
}

i3_why() { # i3_why <world> <regex the reason MUST match> <regex it must NOT match>
  local world="$1" want="$2" absent="$3" got
  got="$( cd "$FIX" && "$SDD" why "$MISSION" REVIEW 2>&1 )"
  if ! grep -qE "$want" <<< "$got"; then
    printf '         world "%s": reason did not match /%s/ — got: %s\n' "$world" "$want" "$got" >&2
    i3_bad=$((i3_bad + 1))
  fi
  # Herestring, never `printf | grep -q` — see the note on assert_why_absent above.
  if grep -qE "$absent" <<< "$got"; then
    printf '         world "%s": reason still carries /%s/, so the gate did not stop at the table — got: %s\n' \
      "$world" "$absent" "$got" >&2
    i3_bad=$((i3_bad + 1))
  fi
}

# 1. filled in — the control. Without it every refusal below would also pass on a gate that
#    refuses everything, and the assertion would be measuring nothing.
write_r11 "reproduced before the fix and green after it"; commit_r11
i3_phase "a real justification on every row" "DOCS"

# 2. the live instance: `A` everywhere, `PREENCHER` everywhere. `assert_why_absent` in spirit —
#    demanding the ABSENCE of the dirty-tree/suite markers is what proves the gate stopped at the
#    table instead of arriving at the same verdict by a different road.
write_r11 "PREENCHER"; commit_r11
i3_phase "the whole Rationale column left as PREENCHER" "REVIEW"
i3_why   "PREENCHER" "Code Quality \(Zen\).*placeholder Rationale" "tree dirty|working tree|TEST_CMD"

# 3. the template shipped unfilled. Copied from templates/review.md, whose Rationale cells are
#    `<…>` — the shape a round that started from the template and never filled it in still has.
write_r11 "<…>"; commit_r11
i3_phase "the template placeholder left between angle brackets" "REVIEW"

# 4. ONE empty cell among seven real ones — the cheapest way to inflate a grade, and the row the
#    reason has to name is the empty one, never the first.
write_r11 "measured, nothing open"
sed -i 's/^| Test Coverage | A | .* |$/| Test Coverage | A |  |/' "$MDIR/40-review-r11.md"; commit_r11
i3_phase "a single empty Rationale among filled ones" "REVIEW"
i3_why   "one empty cell" "Test Coverage.*placeholder Rationale \(<empty>\)" "Code Quality"

# 5. the near miss. A refusal keyed on the CHARACTER instead of the whole cell would eat this.
write_r11 "refuted: the reviewer read <A> as a grade and it is prose"; commit_r11
i3_phase "a real sentence that merely contains angle brackets" "DOCS"

# 6. the skill's own terse rationales, which mean measured-and-nothing-to-say.
write_r11 "clean"
sed -i 's/^| Security | A | clean |$/| Security | A | — |/;s/^| Performance | A | clean |$/| Performance | A | n\/a |/' \
  "$MDIR/40-review-r11.md"; commit_r11
i3_phase "clean, n/a and — are the skill's terse rationales, not placeholders" "DOCS"

# 7-9. the other half of the seal: the `gate:` frontmatter, which templates/review.md ships as an
#      unfilled `<…>`. Same rule, one implementation — the field is fed INTO the same awk. The
#      ABSENT world is the one that keeps this from rewriting history: 6 of the 30 rounds on disk
#      in this repo carry no `gate:` at all, and every world above already exercises it.
write_r11 "measured, nothing open" "<the evidence this round closed>"; commit_r11
i3_phase "the gate: frontmatter left as the template shipped it" "REVIEW"
i3_why   "gate: placeholder" "gate:. frontmatter is still a placeholder" "tree dirty|working tree|TEST_CMD"

write_r11 "measured, nothing open" "PREENCHER"; commit_r11
i3_phase "the gate: frontmatter left as PREENCHER" "REVIEW"

write_r11 "measured, nothing open" "tests/run-all.sh: suite green, 559 assertions, tree clean"; commit_r11
i3_phase "a gate: frontmatter carrying real evidence closes the round" "DOCS"

# 10. the false RED, which is the same defect as a false green wearing the other coat. GFM writes a
#     literal pipe inside a cell as `\|`, and the extractor splits the row on every `|` byte: the
#     cell below was cut at the escape, the stump `TODO\` normalised into a refused fill-in word,
#     and a fully justified round was blocked with a reason that is not true. A gate that refuses
#     everything passes every world above this one; only this world tells the two apart.
#     ⚠️ The cell has to OPEN with the escaped pipe. Written first as "the `TODO\|` list …", the
#     stump left behind was `the TODO\`, which normalises to THETODO and is not a fill-in word — the
#     world went green against the unfixed runner and measured nothing. Caught by the sabotage pass,
#     which is the whole reason this repo runs one.
write_r11 '`TODO\|` list references removed; assertions now target the function. Green.'
commit_r11
i3_phase "a Rationale quoting a shell pipeline is a real justification" "DOCS"

# 11. and the evidence the refusal QUOTES has to be the bytes on disk. `awk -v x=…` runs the value
#     through awk's escape processing before the program sees it, so a `gate:` carrying a regex
#     arrived mangled and the refusal echoed text the file does not contain. Measured side by side
#     on mawk 1.3.4: `-v` turns this value into `<a<TAB>b>`, ENVIRON hands it over byte for byte.
write_r11 "measured, nothing open" '<a\tb>'; commit_r11
i3_phase "a gate: placeholder is refused whatever escapes it carries" "REVIEW"
i3_why   "gate: escapes survive verbatim" 'placeholder \(<a\\tb>\)' "tree dirty|working tree|TEST_CMD"

# 12. the PARITY of that escape, and this world exists because the FIRST rejoin got it wrong. `\\`
#     is how GFM spells a literal backslash, so a cell ending in one sits against a REAL delimiter;
#     asking merely "does this field end in a backslash" glued two columns into one. Measured
#     against the runner one commit earlier, which passes the same row: it was reported as
#     `Escaping (\| A = Confirmed …`, a Grade-A round blocked by a criterion nobody wrote. World 10
#     alone could never see it — it only carries an ODD run — so the fix of this round had made the
#     defect this round's second pass found, which is the loop CLAUDE.md says to break by asking
#     what state is missing. The missing state was the COUNT of the backslashes.
write_r11 "measured, nothing open"
sed -i 's/^| Code Quality (Zen) | A | measured, nothing open |$/&\n| Escaping (\\\\| A | measured, nothing open |/' \
  "$MDIR/40-review-r11.md"
commit_r11
i3_phase "a cell ending in an escaped backslash sits against a REAL delimiter" "DOCS"

if [ "$i3_bad" -eq 0 ]; then
  pass "gate_REVIEW: a placeholder Rationale does not buy an A"
else
  fail "gate_REVIEW: a placeholder Rationale does not buy an A" \
       "the $i3_worlds worlds above agreeing" "$i3_bad disagreement(s), listed above"
fi

# --- the seal that one keystroke used to win ---------------------------------
#
# The rule above shipped with two holes, both found by walking the journey it created:
#
#   (a) `gate_field != "" && placeholder(gate_field)` cannot tell a key that is ABSENT from a key
#       written and left BLANK — frontmatter() prints the same empty string for both. So the
#       comment three lines above it in bin/sdd claimed "present-but-unfilled is the case that
#       lies, and it is the one refused" while `gate:` with nothing after it walked straight
#       through. A gate whose comment is ahead of its code is the failure mode this repo pays for.
#
#   (b) placeholder() compared the WHOLE cell by equality, so a single character of punctuation
#       bought the A: `TODO:` — which is what a model actually writes, more often than the bare
#       `TODO` the list knew — plus `TBD.`, `-`, `?`, `WIP` and `FILL ME`.
#
# The refusing worlds and the accepting ones are BOTH load-bearing, and the accepting ones more so
# here than anywhere else in this file: the fix for (b) is a rule about punctuation, and mawk is
# byte-oriented. The skill's own terse rationale `—` is E2 80 94, three bytes that no character
# class sees as one — a rule spelled with [[:punct:]] or a negated class strips it away and turns
# the blessed cell into an empty one. World `—` below is that probe, and it is the reason this
# block exists as a pair instead of a list of refusals.
f3_bad=0
# Counted and not written in prose — see the note on i3_worlds above. This block's hand-written 11
# happened to be right the day it was written, which is the only state a hand-written count is ever
# in; the two beside it had already drifted to 6 while nine and eight worlds ran under them.
f3_worlds=0

# Twins of i3_phase/i3_why, counting into their own variable ON PURPOSE. Sharing the counter would
# make one broken world redden BOTH assertions, and the report would name a rule that never broke.
f3_phase() { # f3_phase <world> <expected phase>
  local world="$1" want="$2" got
  f3_worlds=$((f3_worlds + 1))
  got="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
  [ "$got" = "$want" ] && return 0
  printf '         world "%s": expected phase %s, got %s\n' "$world" "$want" "$got" >&2
  f3_bad=$((f3_bad + 1))
}

f3_why() { # f3_why <world> <regex the reason MUST match> <regex it must NOT match>
  local world="$1" want="$2" absent="$3" got
  got="$( cd "$FIX" && "$SDD" why "$MISSION" REVIEW 2>&1 )"
  if ! grep -qE "$want" <<< "$got"; then
    printf '         world "%s": reason did not match /%s/ — got: %s\n' "$world" "$want" "$got" >&2
    f3_bad=$((f3_bad + 1))
  fi
  if grep -qE "$absent" <<< "$got"; then
    printf '         world "%s": reason still carries /%s/, so the gate did not stop at the seal — got: %s\n' \
      "$world" "$absent" "$got" >&2
    f3_bad=$((f3_bad + 1))
  fi
}

# (a) the unfilled seal. The Rationale column is real prose in this world, so the ONLY thing that
#     can stop the round is the blank `gate:` — and the reason has to say so, naming <empty>.
write_r11 "measured, nothing open" '@empty@'; commit_r11
f3_phase "gate: written and left blank" "REVIEW"
f3_why   "gate: written and left blank" "gate:. frontmatter is still a placeholder \(<empty>\)" \
         "tree dirty|working tree|TEST_CMD"

# The control for (a), and the one that keeps this from rewriting history: ABSENT is not blank.
write_r11 "measured, nothing open"; commit_r11
f3_phase "no gate: field at all, as six rounds on disk in this repo" "DOCS"

# (b) the punctuated fill-ins. `TODO:` first: it is the spelling the equality test missed.
write_r11 "TODO:"; commit_r11
f3_phase "TODO with a colon" "REVIEW"
f3_why   "TODO with a colon" "Code Quality \(Zen\).*placeholder Rationale \(TODO:\)" \
         "tree dirty|working tree|TEST_CMD"

write_r11 "TBD."; commit_r11
f3_phase "TBD with a full stop" "REVIEW"

write_r11 "WIP"; commit_r11
f3_phase "WIP is an admission the criterion is unfinished" "REVIEW"

write_r11 "FILL ME"; commit_r11
f3_phase "FILL ME, the fill-in written as two words" "REVIEW"

# The last two words of the list, and the only two that had no world: taking either out of the
# gate left this file green (issue #106, measured on 8033a79), while taking out WIP turned it red.
write_r11 "FIXME"; commit_r11
f3_phase "FIXME, the marker left for a later fix" "REVIEW"

write_r11 "XXX"; commit_r11
f3_phase "XXX, the marker that says look here" "REVIEW"

# A cell that is only punctuation says nothing at all. `-` is ONE keystroke from the `—` two
# worlds below, which is why the pair has to be measured and not reasoned about. There is no
# second world for `?` or `.`: they die to the very same sabotage as this one, and a probe that
# no distinct degradation can turn red on its own is decoration.
write_r11 "-"; commit_r11
f3_phase "a bare ASCII hyphen" "REVIEW"

# The same rule reaching the other half of the seal — one definition, fed into the same awk. If
# the two halves ever grow separate spellings, this world is what notices.
write_r11 "measured, nothing open" "TBD."; commit_r11
f3_phase "the gate: frontmatter carrying a punctuated fill-in" "REVIEW"

# --- the near misses the refusal must NOT eat --------------------------------
#
# THE probe of this block: mawk is byte-oriented, `—` is E2 80 94, and every rule that strips
# punctuation would strip it byte by byte into the empty cell the gate refuses. The codereview
# skill ships it as a terse rationale (report-template.md:154-156); eating it would make the gate
# contradict the skill it parses, which is the SQ-97 gate_DOCS bug for the third time.
write_r11 "—"; commit_r11
f3_phase "the em dash survives a rule written about punctuation" "DOCS"

# The second of the skill's three terse rationales, and the one with a character in it that a
# stripping rule is most likely to eat. `clean` is not repeated here: it survives by the very
# mechanism this world measures, and world 6 of the block above already holds it.
write_r11 "n/a"; commit_r11
f3_phase "n/a survives it too, slash and all" "DOCS"

# Punctuation is not the offence — being nothing BUT a fill-in is. A real sentence that happens to
# end in a full stop is what separates the two, and without it the rule could refuse every
# well-punctuated review in the repo and this block would still be green.
write_r11 "reproduced before the fix, green after it."; commit_r11
f3_phase "a real sentence that ends in punctuation" "DOCS"

if [ "$f3_bad" -eq 0 ]; then
  pass "gate_REVIEW: an unfilled gate field and a punctuated fill-in do not buy an A"
else
  fail "gate_REVIEW: an unfilled gate field and a punctuated fill-in do not buy an A" \
       "the $f3_worlds worlds above agreeing" "$f3_bad disagreement(s), listed above"
fi

# Back to the state the DOCS section inherits: r10 is the latest round again, all Grade A.
rm -f "$MDIR/40-review-r11.md"
git add -A && git commit -qm "chore: drop the r11 fixture" >/dev/null
assert_phase "with the Rationale fixture gone the mission is back at DOCS" "DOCS"

# A newest round that declares `status: blocked` arms the marker cmd_run stops on (item 6 of
# 20261121-l3-gates-do-fim-da-linha): an all-A round that said blocked passed as done. The witness
# is the same round with `status: done`, which passes; the reason opens with the round's name, the
# prefix historic_rounds reads. check-autonomy.sh proves the marker stops the line.
write_r11 "clean" "tests/run-all.sh: suite green"
sed -i 's/^rodada: 11$/rodada: 11\nstatus: done/' "$MDIR/40-review-r11.md"; commit_r11
rbk_done="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
sed -i 's/^status: done$/status: blocked/' "$MDIR/40-review-r11.md"; commit_r11
rbk_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
rbk_why="$( cd "$FIX" && "$SDD" why "$MISSION" REVIEW 2>&1 )"
rm -f "$MDIR/40-review-r11.md"
git add -A && git commit -qm "chore: drop the blocked r11" >/dev/null
if [ "$rbk_done" = DOCS ] && [ "$rbk_phase" = REVIEW ] \
   && grep -qF '40-review-r11.md: status: blocked' <<< "$rbk_why"; then
  pass "gate_REVIEW arms the blocked marker on a round that declares status blocked"
else fail "gate_REVIEW arms the blocked marker on a round that declares status blocked" \
  "DOCS with status done, REVIEW and '40-review-r11.md: status: blocked' with status blocked" \
  "$rbk_done / $rbk_phase — $rbk_why"; fi
assert_phase "with the blocked round gone the mission is back at DOCS" "DOCS"

# The delta round (ADR 0023, mission 20261119-l1b-a-rodada-delta). `sdd review-base` and the REVIEW
# boot prompt read ONE judgement, review_base_line: from the second round on, the round reviews
# base=<the reviewed_head: of the round before>..HEAD; a missing or invalid key and merges of
# unverified provenance make the round full, with the reason on the line (ADR 0037). Every world writes r12, the
# latest round by version, with the frontmatter of write_r11 and reviewed_head: as its LAST key.
write_r12() { # write_r12 <reviewed_head value | @absent@>
  local rh="$1" c
  # Each world is a NEW round: review_head_ok reads the commit that ADDED the round (R1), so a
  # rewrite in place would leave every world judged against the first write.
  if [ -f "$MDIR/40-review-r12.md" ]; then
    git rm -q "$MDIR/40-review-r12.md" && git commit -qm "chore: drop review r12" >/dev/null
  fi
  {
    printf -- '---\nfase: REVIEW\nrodada: 12\ngate: %s\n' 'tests/run-all.sh: suite green, 559 assertions, tree clean'
    [ "$rh" = '@absent@' ] || printf 'reviewed_head: %s\n' "$rh"
    printf -- '---\n\n# Review r12\n\n### Overall Grade\n\n'
    printf '| Criterion | Grade | Rationale |\n|-----------|-------|-----------|\n'
    for c in "${i3_rows[@]}"; do printf '| %s | A | clean |\n' "$c"; done
    printf '| **Overall** | **A** | clean |\n'
  } > "$MDIR/40-review-r12.md"
  git add -A && git commit -qm "chore: review r12" >/dev/null
}
review_base_of() { ( cd "$FIX" && "$SDD" review-base "$MISSION" 2>&1 ) || true; }

review_base_literal_rounds() (
  set -e
  local control="$SDD_STATE_FIX/kit a" literal="$SDD_STATE_FIX/kit [a]"
  local repo mission_dir="docs/handoffs/$MISSION"
  local control_head r2_head r10_head absent neighbor latest census

  for repo in "$control" "$literal"; do
    mkdir -p "$repo/.sdd" "$repo/$mission_dir"
    cp "$FIX/.sdd/config.sh" "$repo/.sdd/config.sh"
    cd "$repo"
    git init -qb main
    git config user.email fixture@example.com
    git config user.name Fixture
    git commit -qm "init ${repo##*/}" --allow-empty
  done

  cd "$control"
  control_head="$(git rev-parse HEAD)"
  printf -- '---\nreviewed_head: %s\n---\n' "$control_head" > "$mission_dir/40-review-r11.md"
  git add -- "$mission_dir"
  git commit -qm "review r11"
  neighbor="$("$SDD" review-base "$MISSION")"

  cd "$literal"
  printf '## TL;DR\n\nActive handoff.\n' > "$mission_dir/20-handoff-exec.md"
  printf '## TL;DR\n\nRefuted handoff.\n' > "$mission_dir/29-qa-refutada-fixture.md"
  absent="$("$SDD" review-base "$MISSION")"
  census="$("$SDD" census "$MISSION")"
  r2_head="$(git rev-parse HEAD)"
  printf -- '---\nreviewed_head: %s\n---\n' "$r2_head" > "$mission_dir/40-review-r2.md"
  git add -- "$mission_dir"
  git commit -qm "review r2"
  r10_head="$(git rev-parse HEAD)"
  printf -- '---\nreviewed_head: %s\n---\n' "$r10_head" > "$mission_dir/40-review-r10.md"
  git add -- "$mission_dir"
  git commit -qm "review r10"
  latest="$("$SDD" review-base "$MISSION")"

  if [[ "$neighbor" == "base=$control_head — 40-review-r11.md "* &&
        "$absent" == 'full — no earlier round' &&
        "$latest" == "base=$r10_head — 40-review-r10.md "* ]] &&
     grep -qE '^  boot bill .* 20-handoff-exec\.md [1-9][0-9]*B' <<< "$census"; then
    printf 'r10, neighboring checkout, absent round and active handoff\n'
  else
    printf 'expected r10 at %s\nneighbor: %s\nabsent: %s\nliteral: %s\n' "$r10_head" "$neighbor" "$absent" "$latest"
    grep '^  boot bill' <<< "$census"
  fi
)

rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"; rb_out="$(review_base_of)"
if [[ "$rb_out" == "base=$rb_head "* ]] && grep -qF '40-review-r12.md' <<< "$rb_out"; then
  pass "review-base: a round with reviewed_head: answers base=<that sha>"
  assert_eq "latest round uses the literal checkout directory" \
    "r10, neighboring checkout, absent round and active handoff" "$(review_base_literal_rounds)"
else fail "review-base: a round with reviewed_head: answers base=<that sha>" "base=$rb_head … 40-review-r12.md" "$rb_out"; fi

write_r12 '@absent@'; rb_out="$(review_base_of)"
if [[ "$rb_out" == full* ]] && grep -qF '40-review-r12.md has no reviewed_head:' <<< "$rb_out"; then
  pass "review-base: a round without reviewed_head: answers full and names it"
else fail "review-base: a round without reviewed_head: answers full and names it" "full — 40-review-r12.md has no reviewed_head:" "$rb_out"; fi

write_r12 'zzz'; rb_out="$(review_base_of)"
if [[ "$rb_out" == full* ]] && grep -qF 'is no commit' <<< "$rb_out"; then
  pass "review-base: a reviewed_head: that is no commit answers full"
else fail "review-base: a reviewed_head: that is no commit answers full" "full — … is no commit" "$rb_out"; fi

rb_orphan="$(git commit-tree "$(git hash-object -t tree /dev/null)" -m orphan)"
write_r12 "$rb_orphan"; rb_out="$(review_base_of)"
if [[ "$rb_out" == full* ]] && grep -qF 'not an ancestor of HEAD' <<< "$rb_out"; then
  pass "review-base: a reviewed_head: the HEAD does not carry answers full"
else fail "review-base: a reviewed_head: the HEAD does not carry answers full" "full — … not an ancestor of HEAD" "$rb_out"; fi

# A round git does not carry is no base (CodeRabbit on PR #452): a session that wrote it and died
# leaves it on disk, the gate refuses the tree, and the retry would review only the delta from a
# head no finished round read. Three worlds — the round modified after its commit, untracked, and
# untracked under an ignore rule —, and the same round committed is the witness that answers base=.
# Each world proves first that git sees the round as it says (a probe of the wrong state is mute).
rb_rel="docs/handoffs/$MISSION/40-review-r12.md"
rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
rb_cm="$(review_base_of)"
printf '\nnota\n' >> "$MDIR/40-review-r12.md"
rb_st="$(git status --porcelain -- "$MDIR/40-review-r12.md")"; rb_mod="$(review_base_of)"
git checkout -q -- "$MDIR/40-review-r12.md"
git rm -q --cached "$MDIR/40-review-r12.md" && git commit -qm "chore: untrack review r12" >/dev/null
rb_st="$rb_st|$(git status --porcelain -- "$MDIR/40-review-r12.md")"; rb_unt="$(review_base_of)"
printf '%s\n' "$rb_rel" >> .git/info/exclude
rb_st="$rb_st|$(git status --porcelain --untracked-files=all --ignored -- "$MDIR/40-review-r12.md")"
rb_ign="$(review_base_of)"
sed -i '$d' .git/info/exclude; rm -f "$MDIR/40-review-r12.md"
rb_want='full — 40-review-r12.md is not committed'
if [ "$rb_st" = " M $rb_rel|?? $rb_rel|!! $rb_rel" ] \
   && [[ "$rb_cm" == "base=$rb_head "* ]] && [ "$rb_mod" = "$rb_want" ] && [ "$rb_unt" = "$rb_want" ] \
   && [ "$rb_ign" = "$rb_want" ]; then
  pass "delta base: a round git does not carry — modified, untracked or ignored — answers full and names it"
else fail "delta base: a round git does not carry — modified, untracked or ignored — answers full and names it" \
  "status ' M …|?? …|!! …', committed base=$rb_head …, then '$rb_want' three times" \
  "status '$rb_st'; committed '$rb_cm'; modified '$rb_mod'; untracked '$rb_unt'; ignored '$rb_ign'"; fi

# The query writes nothing (r3 of 20261119-l1b-a-rodada-delta): `sdd review-base` runs without the
# checkout lock, and the git status of rule 2 took index.lock and rewrote the index under any
# session committing in the same checkout. The world is a committed round whose stat git recorded
# no longer matches the file (an older mtime, same bytes); the witness is that a plain git status
# on that same state, run AFTER the query, does rewrite the index — a probe of a state git would not
# refresh is mute. The index is read by inode, mtime and size: git writes it by lock and rename.
# Both runs drop GIT_OPTIONAL_LOCKS (r4 of l1b): exported by the caller, it kept the plain git status
# from writing, so the witness went red over a correct kit, and it kept the query from writing too,
# so a kit that dropped the variable passed. tests/isolate-git.sh does not clear it: it is not in
# `git rev-parse --local-env-vars`.
rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
touch -d '1 minute ago' "$MDIR/40-review-r12.md"
rb_ix0="$(LC_ALL=C stat -c '%i %.9Y %s' .git/index)"; rb_out="$( unset GIT_OPTIONAL_LOCKS; review_base_of )"
rb_ix1="$(LC_ALL=C stat -c '%i %.9Y %s' .git/index)"
env -u GIT_OPTIONAL_LOCKS git status --porcelain --untracked-files=all --ignored -- "$MDIR/40-review-r12.md" >/dev/null
rb_ix2="$(LC_ALL=C stat -c '%i %.9Y %s' .git/index)"
if [ "$rb_ix0" = "$rb_ix1" ] && [ "$rb_ix1" != "$rb_ix2" ] && [[ "$rb_out" == "base=$rb_head "* ]]; then
  pass "delta base: the query leaves the index as it found it, where a plain git status rewrites it"
else fail "delta base: the query leaves the index as it found it, where a plain git status rewrites it" \
  "index '$rb_ix0' before and after the query, a different one after git status, and base=$rb_head …" \
  "before '$rb_ix0', after the query '$rb_ix1', after git status '$rb_ix2'; query '$rb_out'"; fi

# A git status that fails proves nothing committed either (rule 2 of review_base_line, r3 of
# 20261119-l1b-a-rodada-delta): read as an empty answer, the round on disk would be a base. The
# world is a committed round with a good reviewed_head: and a git first on the PATH that fails
# exactly the status of rule 2 (`-C <root> status --porcelain --untracked-files=all --ignored …`)
# and hands every other call to the real git; the witnesses are that it does both, and that the
# same world without it answers base=.
rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
mkdir -p "$FIX/.git/l1b-statusstub"
cat > "$FIX/.git/l1b-statusstub/git" <<STUB
#!/usr/bin/env bash
if [ "\${3:-}" = status ] && [ "\${4:-}" = --porcelain ] && [ "\${5:-}" = --untracked-files=all ] && [ "\${6:-}" = --ignored ]; then echo "fatal: stub: the status of the round fails" >&2; exit 128; fi
exec "$(command -v git)" "\$@"
STUB
chmod +x "$FIX/.git/l1b-statusstub/git"
rb_rc=0; "$FIX/.git/l1b-statusstub/git" -C "$FIX" status --porcelain --untracked-files=all --ignored -- "$MDIR" >/dev/null 2>&1 || rb_rc=$?
rb_cm="$(review_base_of)"; rb_out="$(PATH="$FIX/.git/l1b-statusstub:$PATH" review_base_of)"
rb_want='full — git status cannot say whether 40-review-r12.md is committed'
if [ "$rb_rc" -eq 128 ] && [ "$("$FIX/.git/l1b-statusstub/git" -C "$FIX" rev-parse HEAD)" = "$(git rev-parse HEAD)" ] \
   && [[ "$rb_cm" == "base=$rb_head "* ]] && [ "$rb_out" = "$rb_want" ]; then
  pass "delta base: a git status that fails answers full and names the round, where git answering gives base="
else fail "delta base: a git status that fails answers full and names the round, where git answering gives base=" \
  "stub rc 128 and the HEAD; base=$rb_head … without it; '$rb_want' under it" \
  "stub rc $rb_rc; without it '$rb_cm'; under it '$rb_out'"; fi

rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
git update-ref refs/remotes/origin/main "$rb_head"
git checkout -q -b l1b-side
echo side > l1b-side.txt; git add -A && git commit -qm "chore: side" >/dev/null
git checkout -q main
git merge -q --no-edit --no-ff l1b-side >/dev/null
git branch -q -D l1b-side
rb_merge="$(git rev-parse --short HEAD)"; rb_out="$(review_base_of)"
git update-ref -d refs/remotes/origin/main "$rb_head"
assert_eq "review-base: a foreign merge after the reviewed head answers full and names the merge"   "full — merge $rb_merge is outside origin/main after 40-review-r12.md" "$rb_out"

review_base_merge_graphs() (
  set -e
  local repo="$SDD_STATE_FIX/review-merge-graphs" mission_dir="docs/handoffs/$MISSION"
  local reviewed round tree upstream trunk topic official later foreign one two mixed_first octopus
  local foreign_first foreign_last short boot

  mkdir -p "$repo/.sdd" "$repo/$mission_dir"
  sed 's@^DEFAULT_BRANCH=.*@DEFAULT_BRANCH=release/main@' "$FIX/.sdd/config.sh" > "$repo/.sdd/config.sh"
  cd "$repo"
  git init -qb main
  git config user.email fixture@example.com
  git config user.name Fixture
  git commit -qm fork --allow-empty
  reviewed="$(git rev-parse HEAD)"
  git switch -qc mission
  printf -- '---\nreviewed_head: %s\n---\n' "$reviewed" > "$mission_dir/40-review-r12.md"
  git add . && git commit -qm 'review r12'
  round="$(git rev-parse HEAD)"
  tree="$(git rev-parse 'HEAD^{tree}')"

  node() { git commit-tree "$tree" "$@"; }
  verdict() {
    local line
    git switch -q --detach "$2"
    line="$("$SDD" review-base "$MISSION")"
    printf '%s: %s\n' "$1" "$line"
  }

  trunk="$(node -p "$reviewed" -m trunk)"
  topic="$(node -p "$reviewed" -m 'topic on the base')"
  upstream="$(node -p "$trunk" -p "$topic" -m 'internal merge on the base')"
  official="$(node -p "$upstream" -m 'official base tip')"
  later="$(node -p "$official" -m 'later official base tip')"
  foreign="$(node -p "$reviewed" -m 'foreign tip')"
  one="$(node -p "$round" -p "$official" -m 'integrate base')"
  two="$(node -p "$one" -p "$later" -m 'integrate base again')"
  foreign_first="$(node -p "$round" -p "$foreign" -m 'Merge branch main')"
  mixed_first="$(node -p "$foreign_first" -p "$official" -m 'integrate base last')"
  foreign_last="$(node -p "$one" -p "$foreign" -m 'Merge branch main')"
  octopus="$(node -p "$round" -p "$official" -p "$later" -m octopus)"
  git update-ref refs/heads/release/main "$official"

  verdict 'linear' "$round"
  short="$(git rev-parse --short "$one")"
  verdict 'uncertain' "$one"
  git update-ref refs/remotes/origin/release/main "$later"
  git update-ref refs/heads/release/main "$foreign"
  verdict 'one' "$one"
  verdict 'two' "$two"
  boot="$("$SDD" boot "$MISSION" REVIEW)"
  if grep -qF "/codereview:codereview base=$reviewed" <<< "$boot" &&
    grep -qxF "git show --remerge-diff $one" <<< "$boot" &&
    grep -qxF "git show --remerge-diff $two" <<< "$boot" &&
    ! grep -qxF "git show --remerge-diff $upstream" <<< "$boot"; then
    printf 'runner briefing: both mission junctions\n'
  else
    printf 'runner briefing: %s\n' "$(grep -E 'FULL round|DELTA round|remerge-diff' <<< "$boot")"
  fi
  verdict 'foreign first' "$mixed_first"
  verdict 'foreign last' "$foreign_last"
  verdict 'octopus' "$octopus"
  git() {
    if [ "${3:-}" = rev-list ] && [ "${4:-}" = --first-parent ]; then return 128; fi
    command git "$@"
  }
  (export -f git; verdict 'walk failure' "$two")
  unset -f git

  printf -- '---\nreviewed_head: %s\n---\n' "$official" > "$mission_dir/40-review-r12.md"
  git add . && git commit -qm 'review of second-parent history'
  verdict 'off first parent' HEAD
  printf -- '---\nreviewed_head: %s\n---\n' "$foreign" > "$mission_dir/40-review-r12.md"
  git add . && git commit -qm 'review of divergent head'
  verdict 'divergent' HEAD
  printf '%s\n' "$reviewed" > .git/shallow
  verdict 'shallow' "$two"

  local prefix="base=$reviewed — 40-review-r12.md reviewed this head; its findings are the open ones"
  cat > "$1" <<WANT
linear: $prefix
uncertain: full — merge $short cannot be verified against origin/release/main after 40-review-r12.md
one: $prefix — integration merges: $one
two: $prefix — integration merges: $one $two
runner briefing: both mission junctions
foreign first: full — merge $(git rev-parse --short "$foreign_first") is outside origin/release/main after 40-review-r12.md
foreign last: full — merge $(git rev-parse --short "$foreign_last") is outside origin/release/main after 40-review-r12.md
octopus: full — merge $(git rev-parse --short "$octopus") has more than two parents after 40-review-r12.md
walk failure: full — cannot read first-parent history after 40-review-r12.md
off first parent: full — the reviewed_head: of 40-review-r12.md is outside the first-parent chain of HEAD
divergent: full — the reviewed_head: of 40-review-r12.md ($(git rev-parse --short "$foreign")) is not an ancestor of HEAD
shallow: full — cannot verify complete history after 40-review-r12.md
WANT
)
rb_expected="$SDD_STATE_FIX/review-merge-expected"
rb_out="$(review_base_merge_graphs "$rb_expected")"
rb_graph_rc=$?
if [ "$rb_graph_rc" -eq 0 ]; then
  assert_eq 'review base distinguishes official and foreign merges' "$(cat "$rb_expected")" "$rb_out"
else
  fail 'review base distinguishes official and foreign merges' 'completed Git fixture' "rc $rb_graph_rc: $rb_out"
fi

# The REVIEW boot prompt reads the same judgement (I2). r12 is written after the merge, so the merge
# is outside its interval. The round's name alone proves nothing — item 4 of the boot already names
# the latest handoff, which is this r12 — so the probe reads a literal only the delta line has.
rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
rb_out="$( ( cd "$FIX" && "$SDD" boot "$MISSION" REVIEW 2>&1 ) || true )"
if grep -qF "/codereview:codereview base=$rb_head" <<< "$rb_out" \
   && grep -qF 'read 40-review-r12.md for the findings it left open' <<< "$rb_out"; then
  pass "the REVIEW boot prompt of a delta round carries base= and names the round"
else fail "the REVIEW boot prompt of a delta round carries base= and names the round" "/codereview:codereview base=$rb_head … read 40-review-r12.md for the findings it left open" "$(grep -F 'round' <<< "$rb_out" || true)"; fi

# gate_REVIEW checks the key the round wrote (I3, review_head_ok): a key that is present and wrong
# is refused, an absent one passes (the rounds before the key). Each world gives exactly ONE ok line
# that starts with `gate_REVIEW: reviewed_head` — the phase of a refusal is asserted under another
# phrase. The refusals run before the suite, so their reasons name the round, not TEST_CMD.
write_r12 'zzz'
assert_why "gate_REVIEW: reviewed_head that is no sha is refused, naming the round" REVIEW "40-review-r12\.md: reviewed_head 'zzz' is no commit"
assert_phase "r12 with a wrong reviewed_head (zzz): the mission stays at REVIEW" "REVIEW"

write_r12 "$rb_orphan"
assert_why "gate_REVIEW: reviewed_head the HEAD does not carry is refused" REVIEW "40-review-r12\.md: reviewed_head [0-9a-f]+ is not an ancestor of HEAD"

rb_head="$(git rev-parse HEAD)"
echo outside > l1b-outside.txt; git add -A && git commit -qm "chore: code after the reviewed head" >/dev/null
write_r12 "$rb_head"
assert_why "gate_REVIEW: reviewed_head with code changed before the round commit is refused" REVIEW "40-review-r12\.md: l1b-outside\.txt changed between reviewed_head"

# The round's commit is read with no signature output (CodeRabbit on PR #452): under
# log.showSignature=true, git log prints the verification of a signed commit before its %H line,
# the capture carried both, git diff refused the pair, its error was discarded, and the empty list
# passed the round over l1b-outside.txt. The world signs the round's commit with a throwaway ssh
# key (no allowed-signers file, so git prints "No signature" for it) and turns the config on in the
# fixture repo; the witness is that git log there really prints more than the hash.
ssh-keygen -q -t ed25519 -N '' -C fixture -f "$FIX/.git/l1b-sig" </dev/null >/dev/null 2>&1
git -c gpg.format=ssh -c user.signingkey="$FIX/.git/l1b-sig" commit -q --amend --no-edit -S >/dev/null 2>&1
git config log.showSignature true
rb_sig="$(git log -1 --diff-filter=A --format=%H -- "$MDIR/40-review-r12.md" 2>/dev/null || true)"
if [ "$(wc -l <<< "$rb_sig")" -gt 1 ] && [ "$(tail -1 <<< "$rb_sig")" = "$(git rev-parse HEAD)" ]; then
  pass "fixture: under log.showSignature=true git log prints more than the hash of the signed round commit"
else fail "fixture: under log.showSignature=true git log prints more than the hash of the signed round commit" \
  "a signature line, then $(git rev-parse HEAD)" "$rb_sig"; fi
assert_why "gate_REVIEW: the round's commit is read with no signature output, and the range still refuses" REVIEW "40-review-r12\.md: l1b-outside\.txt changed between reviewed_head"
git config --unset log.showSignature

write_r12 '@absent@'
assert_phase "gate_REVIEW: reviewed_head absent still passes, as the rounds before the key" "DOCS"

rb_head="$(git rev-parse HEAD)"; write_r12 "$rb_head"
assert_phase "gate_REVIEW: reviewed_head the round read, with only its own files after it, passes" "DOCS"

# The REVIEW half of the did-not-run reason (item 5 of L3): a round at A with a valid reviewed_head:,
# so gate_REVIEW reaches the suite. The QA half was read where gate_QA reaches it (norun_qa).
norun_review="$(norun_why "$NORUN_DIR/noexec" REVIEW)"
if norun_ok "$norun_qa" 127 'No such file or directory' && norun_ok "$norun_review" 126 'Permission denied'; then
  pass "gate_QA and gate_REVIEW say the same of a TEST_CMD that did not run"
else
  fail "gate_QA and gate_REVIEW say the same of a TEST_CMD that did not run" \
    "TEST_CMD did not run (rc …) in both, no 'TEST_CMD failed', no .log" "QA: $norun_qa ‖ REVIEW: $norun_review"
fi
assert_phase "gate_REVIEW: TEST_CMD put back after the did-not-run world" "DOCS"

# A path git quotes is still the path (r3 of 20261119-l1b-a-rodada-delta): under core.quotePath, the
# default, git diff --name-only prints a non-ASCII name between quotes with octal escapes, the glob
# of the reviewer's writes: does not match it, and the gate refused a round the hat guard
# (hat_diff_names, which turns the option off) accepted. The world is a non-ASCII note inside the
# mission folder, committed between the reviewed head and the round. The fixture sets the option
# true, so a global false cannot disarm the world, and the witness is that a plain git diff there
# prints the note quoted. The name is built from its bytes, so this file stays ASCII.
rb_na="$MDIR/notes-$(printf '\303\274').md"
git config core.quotePath true
rb_head="$(git rev-parse HEAD)"
printf 'note\n' > "$rb_na"; git add -A && git commit -qm "docs: a non-ASCII note in the mission folder" >/dev/null
write_r12 "$rb_head"
rb_q="$(git diff --name-only "$rb_head" HEAD)"
if grep -qF 'notes-\303\274.md"' <<< "$rb_q"; then
  pass "fixture: a plain git diff prints the non-ASCII note quoted, with octal escapes"
else fail "fixture: a plain git diff prints the non-ASCII note quoted, with octal escapes" '"…/notes-\303\274.md"' "$rb_q"; fi
assert_phase "gate_REVIEW: a non-ASCII path inside the reviewer's writes: in the range passes" "DOCS"
git config --unset core.quotePath
git rm -q "$rb_na" && git commit -qm "chore: drop the non-ASCII note" >/dev/null

# A range diff that fails refuses the round, fail closed (CodeRabbit on PR #452): its error was
# discarded, the path loop read nothing, and a round the gate could not read passed. The world is a
# git first on the PATH that fails exactly the range diff of review_head_ok (`-C <root>
# -c core.quotePath=false diff --name-only …`) and hands every other call to the real git; the
# witness is that it does both.
mkdir -p "$FIX/.git/l1b-gitstub"
cat > "$FIX/.git/l1b-gitstub/git" <<STUB
#!/usr/bin/env bash
if [ "\${3:-}" = -c ] && [ "\${4:-}" = core.quotePath=false ] && [ "\${5:-}" = diff ] && [ "\${6:-}" = --name-only ]; then echo "fatal: stub: the range diff fails" >&2; exit 128; fi
exec "$(command -v git)" "\$@"
STUB
chmod +x "$FIX/.git/l1b-gitstub/git"
rb_rc=0; "$FIX/.git/l1b-gitstub/git" -C "$FIX" -c core.quotePath=false diff --name-only HEAD HEAD >/dev/null 2>&1 || rb_rc=$?
if [ "$rb_rc" -eq 128 ] && [ "$("$FIX/.git/l1b-gitstub/git" -C "$FIX" rev-parse HEAD)" = "$(git rev-parse HEAD)" ]; then
  pass "fixture: the git stub fails the range diff and answers every other call"
else fail "fixture: the git stub fails the range diff and answers every other call" "rc 128 and the HEAD" "rc $rb_rc"; fi
PATH="$FIX/.git/l1b-gitstub:$PATH" assert_why "gate_REVIEW: a range diff that fails refuses the round, naming it" REVIEW "40-review-r12\.md: git diff cannot list what changed between reviewed_head"

# R1 (r1 of 20261119-l1b-a-rodada-delta): a later phase may touch the round together with code it
# owns — sdd-docs writes the mission folder and docs/** in one commit. The round's commit is the one
# that ADDED it, so that later commit is outside the interval and the green gate stays green.
printf 'nota da DOCS\n' >> "$MDIR/40-review-r12.md"; echo doc > l1b-doc.txt
git add -A && git commit -qm "docs: touch the round and a doc" >/dev/null
assert_phase "gate_REVIEW: reviewed_head reads the commit that added the round, not a later one that touched it" "DOCS"

rm -f "$MDIR/40-review-r12.md" l1b-outside.txt l1b-doc.txt
git add -A && git commit -qm "chore: drop the r12 fixture" >/dev/null
assert_phase "with the r12 fixture gone the mission is back at DOCS" "DOCS"

# The round must cover both ends of a rename. The fixture verifies that Git recognizes the move.
review_rename_case() {
  local from="$1" to="$2" outside="$3" reviewed names outcome rc=0
  printf 'fixture text\n' > "$from" && git add -- "$from" &&
    git commit -qm 'add review rename fixture' || return 1
  reviewed="$(git rev-parse HEAD)" || return 1
  git mv -- "$from" "$to" && git commit -qm 'move review rename fixture' || return 1
  names="$(git -c diff.renames=true diff --name-status "$reviewed" HEAD)" || return 1
  test "$names" = "$(printf 'R100\t%s\t%s' "$from" "$to")" || return 1
  write_r12 "$reviewed" || return 1
  if [ -n "$outside" ]; then
    outcome="$(cd "$FIX" && "$SDD" why "$MISSION" REVIEW 2>&1)"
    [[ "$outcome" == *"$outside changed between reviewed_head"* ]] || rc=1
  else
    outcome="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
    test "$outcome" = DOCS || rc=1
  fi
  git rm -q -- "$to" && git commit -qm 'drop review rename fixture' || return 1
  return "$rc"
}

review_rename_in=0
review_rename_out=0
review_rename_inside=0
review_rename_dir="${MDIR#"$FIX/"}"
git config diff.renames true || exit 1
review_rename_case l7b-review-in.txt "$review_rename_dir/l7b-review-in.txt" l7b-review-in.txt && review_rename_in=1
review_rename_case "$review_rename_dir/l7b-review-out.txt" l7b-review-out.txt l7b-review-out.txt && review_rename_out=1
review_rename_case "$review_rename_dir/l7b-review-a.txt" "$review_rename_dir/l7b-review-b.txt" '' && review_rename_inside=1
git config --unset diff.renames || exit 1
assert_eq "review checks both paths of a renamed fixture file" 'in:1 out:1 inside:1' \
  "in:$review_rename_in out:$review_rename_out inside:$review_rename_inside"
git rm -q -- "$MDIR/40-review-r12.md" && git commit -qm 'drop rename review round' || exit 1

# Code committed after the round reopens REVIEW (ADR 0024, decision 4; mission
# 20261121-l3-gates-do-fim-da-linha). The fixture's main is the DEFAULT_BRANCH, where the
# `--not <base>` of review_later_code_ok empties every range and no world could turn red, so these
# worlds run on a mission branch of their own, one world per reset of it, and come back to main.
# The assertion above (reviewed_head reads the commit that ADDED the round) stays on main: it
# commits code after r12 and passes only because that code is in the base.
l3_main="$(git rev-parse HEAD)"
git checkout -q -b missao/l3-later
l3_start="$(git rev-parse HEAD)"
l3_world() { # l3_world <reviewed_head value | @head@ | @absent@> — r12 on l3_start
  git reset -q --hard "$l3_start"
  if [ "$1" = '@head@' ]; then write_r12 "$(git rev-parse HEAD)"; else write_r12 "$1"; fi
}
l3_phase() { ( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 ) || true; }
l3_why() { ( cd "$FIX" && "$SDD" why "$MISSION" REVIEW 2>&1 ) || true; }
l3_code() { echo "$1" > l3-code.txt; git add -A && git commit -qm "feat: code after the round" >/dev/null; }

l3_world '@head@'; l3_code one
l3_sha="$(git rev-parse --short HEAD)"; l3_p="$(l3_phase)"; l3_w="$(l3_why)"
if [ "$l3_p" = REVIEW ] \
   && grep -qF "40-review-r12.md: l3-code.txt changed in $l3_sha, committed after the round" <<< "$l3_w" \
   && ! grep -qF 'changed between' <<< "$l3_w"; then
  pass "gate_REVIEW reopens the phase for code committed after the round, and names the commit and the path"
else fail "gate_REVIEW reopens the phase for code committed after the round, and names the commit and the path" \
  "REVIEW and '40-review-r12.md: l3-code.txt changed in $l3_sha, committed after the round', never 'changed between'" \
  "$l3_p — $l3_w"; fi

# Four worlds that pass: (1) later commits only in the mission folder and in README.md, which the
# REVIEW and DOCS hats write; (2) a merge of the base whose code is already in the base; (3) a
# round with no reviewed_head followed by code; (4) the mission already merged, its HEAD in the base.
l3_seen=""
l3_world '@head@'
printf 'later\n' > "$MDIR/l3-notes.md"; printf 'readme\n' >> README.md
git add -A && git commit -qm "docs: the mission folder and the README" >/dev/null
l3_seen+="1:$(l3_phase) "
l3_world '@head@'
git checkout -q main; echo base > l3-base.txt; git add -A && git commit -qm "feat: code on the base" >/dev/null
git checkout -q missao/l3-later; git merge -q --no-ff --no-edit main >/dev/null
l3_seen+="2:$(l3_phase) "
git update-ref refs/heads/main "$l3_main"
l3_world '@absent@'; l3_code three
l3_seen+="3:$(l3_phase) "
l3_world '@head@'; l3_code four
git update-ref refs/heads/main HEAD
l3_seen+="4:$(l3_phase)"
git update-ref refs/heads/main "$l3_main"
assert_eq "gate_REVIEW passes later commits in what the REVIEW and DOCS hats write, a merge of the base, a merged mission and a round with no reviewed_head" \
  "1:DOCS 2:DOCS 3:DOCS 4:DOCS" "$l3_seen"

git checkout -q main; git branch -q -D missao/l3-later
assert_eq "fixture: the later-code worlds leave main where they found it" "$l3_main" "$(git rev-parse HEAD)"

# SHA-256 (CodeRabbit on PR #452): a repository made with --object-format=sha256 writes 64-hex
# commit ids, which rev-parse, merge-base and diff accept, and the shape guards of review_base_line
# and review_head_ok read that real commit as "no commit". The world is real — git builds it since
# 2.29, and preflight asks for 2.31+ —: a repository of its own with the fixture's config, a commit
# (the head the round read), code after it, and the round naming that head. review-base answers
# base=<the 64 hex>, and the gate reaches the range rule, which only a value the shape and the
# existence checks let through can reach.
SHA256_FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-gates-sha256-XXXXXX")"
s256_head=""
if ( cd "$SHA256_FIX" && git init -q --object-format=sha256 -b main \
     && git config user.email fixture@example.com && git config user.name Fixture \
     && mkdir -p .sdd "docs/handoffs/$MISSION" && cp "$FIX/.sdd/config.sh" .sdd/config.sh \
     && echo one > code.txt && git add -A && git commit -qm init ) >/dev/null 2>&1; then
  s256_head="$(git -C "$SHA256_FIX" rev-parse HEAD)"
  echo two > "$SHA256_FIX/code.txt"; git -C "$SHA256_FIX" commit -qam "code after the reviewed head"
  {
    printf -- '---\nfase: REVIEW\nrodada: 1\nreviewed_head: %s\n---\n\n# Review r1\n\n### Overall Grade\n\n' "$s256_head"
    printf '| Criterion | Grade | Rationale |\n|---|---|---|\n'
    for c in "${i3_rows[@]}" Overall; do printf '| %s | A | clean |\n' "$c"; done
  } > "$SHA256_FIX/docs/handoffs/$MISSION/40-review-r1.md"
  git -C "$SHA256_FIX" add -A && git -C "$SHA256_FIX" commit -qm "review r1"
fi
s256_base="$( ( cd "$SHA256_FIX" && "$SDD" review-base "$MISSION" 2>&1 ) || true )"
s256_why="$( ( cd "$SHA256_FIX" && "$SDD" why "$MISSION" REVIEW 2>&1 ) || true )"
if [ "${#s256_head}" -eq 64 ] && [[ "$s256_base" == "base=$s256_head — 40-review-r1.md "* ]]; then
  pass "delta base: the 64-hex reviewed_head of a SHA-256 repository is a base"
else fail "delta base: the 64-hex reviewed_head of a SHA-256 repository is a base" \
  "a 64-hex head (got ${#s256_head} digits) and base=$s256_head — 40-review-r1.md …" "$s256_base"; fi
if [ "${#s256_head}" -eq 64 ] && grep -qF '40-review-r1.md: code.txt changed between reviewed_head' <<< "$s256_why" \
   && ! grep -qF 'is no commit' <<< "$s256_why"; then
  pass "gate_REVIEW: a 64-hex reviewed_head of a SHA-256 repository reaches the range rule"
else fail "gate_REVIEW: a 64-hex reviewed_head of a SHA-256 repository reaches the range rule" \
  "a 64-hex head and '40-review-r1.md: code.txt changed between reviewed_head …', never 'is no commit'" "$s256_why"; fi

# --- DOCS ------------------------------------------------------------------
echo "== DOCS phase =="
# The gate reads the Status COLUMN of the table, not the loose word: a 45-docs.md that names
# TODO.md — which sdd-docs is REQUIRED to do — must not fail because of that.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✗ | pending |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: partial docs"
assert_phase "drift checklist with a ✗ item" "DOCS"
assert_why   "DOCS reports the area with a pending Status, quoting the value" "DOCS" "Status '✗'"
assert_why   "DOCS counts the pending areas (one)" "DOCS" "has 1 area\\(s\\) pending"
# Two ✗ rows: the count must move, or a session that fixed one of them would leave the reason
# word for word as it was and no-work's form (a) would stop the next DOCS lap (Codex on PR #57).
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✗ | pending |\n| libs | CONTEXT | ⏳ | pending |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: two pending docs areas"
assert_why   "DOCS counts the pending areas (two)" "DOCS" "has 2 area\\(s\\) pending"
assert_why   "...and still quotes the FIRST pending Status" "DOCS" "the first with Status '✗'"

printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✅ | commit abc1234 |\n| libs | — | n/a | internal refactor |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
# A COMPLETE 45-docs.md left uncommitted — the DOCS session that died before its commit. gate_DOCS
# refuses it (issue 115, decision 8): with only the REVIEW half of the fix this would read PR, and
# the mission would ride to the PR over a dirty tree.
assert_phase "an uncommitted 45-docs.md holds DOCS, it does not ride to PR" "DOCS"
assert_why "DOCS names the uncommitted 45-docs.md" "DOCS" "45-docs.md is not committed"
git add -A && git commit -qm "chore: docs"
assert_phase "drift checklist complete" "PR"
assert_why   "PR reports the missing 50-pr.md" "PR" "50-pr.md"

docs_marker='<!-- sdd:docs-checklist -->'
cp "$MDIR/45-docs.md" "$SDD_STATE_FIX/docs-unmarked.md"
{
  printf '## Drift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| example | README | ✅ | example |\n\n'
  printf '%s\n\n' "$docs_marker"
  sed -n '/^|---/s/.*/| :--- | --- | :---: | ---/; /^|/p' "$SDD_STATE_FIX/docs-unmarked.md"
} > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist"
assert_why "DOCS reads the checklist directly under its marker" "DOCS" "drift checklist complete"
assert_phase "a populated marked checklist advances to PR" "PR"
sed 's/| example | README | ✅ |/| example | README | pend |/' "$MDIR/45-docs.md" > "$SDD_STATE_FIX/docs-pending-example.md"
cp "$MDIR/45-docs.md" "$SDD_STATE_FIX/docs-marked.md"
cp "$SDD_STATE_FIX/docs-pending-example.md" "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: pending example beside a marked DOCS checklist"
assert_why "DOCS reads a pending row in any Status table, even beside the marked one" "DOCS" "Status 'pend'"

sed '/^| :---/d' "$SDD_STATE_FIX/docs-marked.md" > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist without separator"
assert_why "DOCS refuses a marked checklist without a separator" "DOCS" "no drift table the gate can read"
assert_phase "a missing marked checklist separator holds DOCS" "DOCS"

printf '%s\n' '## Drift checklist' '' "$docs_marker" '| Area | Doc | Status | Evidence |' > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist truncated after header"
assert_why "DOCS refuses a marked checklist that ends at the header" "DOCS" "no drift table the gate can read"

printf '%s\n' '|---|---|---|---|' >> "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist with no data rows"
assert_why "DOCS refuses a marked checklist without data rows" "DOCS" "no drift table the gate can read"
assert_phase "a marked checklist without data rows holds DOCS" "DOCS"

printf '%s\n' '| Guide | README | | Missing status |' >> "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist with an empty status"
assert_why "DOCS reports a blank status in a marked data row as pending" "DOCS" "Status '\(empty\)'"

printf '%s\n' '## Drift checklist' '' "$docs_marker" '| Area | Doc | Status | Evidence |' '|---|---|---|---|' '' '| Guide | README | pend | Below a blank line |' > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist with a blank line before its rows"
assert_why "DOCS refuses a marked checklist whose rows sit below a blank line" "DOCS" "no drift table the gate can read"

printf '%s\n' '## Drift checklist' '' '| Area | Doc | Status | Evidence |' '|---|---|---|---|' > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: legacy DOCS checklist with no data rows"
assert_why "DOCS preserves the legacy result for an unmarked checklist without data rows" "DOCS" "drift checklist complete"

for separator in '| text | --- | --- | --- |' '|---|---|---|'; do
  sed "s/^| :---.*/$separator/" "$SDD_STATE_FIX/docs-marked.md" > "$MDIR/45-docs.md"
  git add -- "$MDIR/45-docs.md" && git commit -qm "chore: malformed marked DOCS separator"
  assert_why "DOCS refuses malformed marked separator $separator" "DOCS" "no drift table the gate can read"
done

{
  printf '## Drift checklist\n\n%s\n| Area | Doc | Status | Evidence |\n\n' "$docs_marker"
  sed -n '/^|/p' "$SDD_STATE_FIX/docs-unmarked.md"
} > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: valid table after incomplete marked DOCS checklist"
assert_why "DOCS never searches for a replacement after an invalid marked separator" "DOCS" "no drift table the gate can read"

sed '/^|---/d' "$SDD_STATE_FIX/docs-unmarked.md" > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: legacy DOCS checklist without separator"
assert_why "DOCS keeps the legacy reading without a marker" "DOCS" "drift checklist complete"

printf '%s\n\n~~~md\n%s\n~~~\n' "$docs_marker" "$docs_marker" > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: duplicate DOCS checklist markers"
assert_why "DOCS reports duplicate checklist markers even inside examples" "DOCS" "has multiple sdd:docs-checklist markers"

{
  printf '## Drift checklist\n\n%s\n\nRead this first.\n\n' "$docs_marker"
  sed -n '/^|/p' "$SDD_STATE_FIX/docs-unmarked.md"
} > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: DOCS checklist separated from its marker"
assert_why "DOCS reports an unreadable checklist after its marker" "DOCS" "no drift table the gate can read"

{
  printf '## Drift checklist\n\n%s\n| Area | Doc | Estado | Evidence |\n\n' "$docs_marker"
  sed -n '/^|/p' "$SDD_STATE_FIX/docs-unmarked.md"
} > "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS header without a Status column"
assert_why "DOCS never searches past a marked header without a Status column" "DOCS" "no drift table the gate can read"

bare_bullet_checks=0
boundary_checks=0
while read -r variant expected_phase expected_reason; do
  {
    case "$variant" in
      legacy-list|legacy-complete)
        example_status=✅
        [ "$variant" != legacy-complete ] || example_status=pend
        printf '%s\n' '- ~~~md' '  | Area | Doc | Status | Evidence |' '  |---|---|---|---|' \
          "  | Example | README | $example_status | Example |" '  ~~~' ''
        ;;
      boundary-*)
        case "$variant" in
          boundary-setext) printf '%s\n' 'Example' '===' ;;
          boundary-comment) printf '%s\n' '<!-- a comment' '   end -->' ;;
          boundary-blank) printf '%s\n' '___' '' ;;
          boundary-bare-item) printf '%s\n' 'Example' '===' '-' ;;
          *) printf '%s\n' '___' ;;
        esac
        item='2. '
        [ "$variant" != boundary-bare-item ] || item='  '
        example_status=✅
        [ "$variant" != boundary-pending-example ] || example_status=pend
        printf '%s~~~md\n' "$item"
        [ "$variant" != boundary-marker ] || printf '   %s\n' "$docs_marker"
        printf '%s\n' '   | Area | Doc | Status | Evidence |' '   |---|---|---|---|' "   | Example | README.md | $example_status | Example |" ''
        [ "$variant" = boundary-bare-item ] || printf '%s\n' '   ~~~' ''
        ;;
      duplicate-list) printf '%s\n' '- ~~~md' "  $docs_marker" '  ~~~' '' ;;
      duplicate-nested) printf '%s\n' '- Example' '' '  - ~~~md' "    $docs_marker" '    ~~~' '' ;;
      duplicate-bare-bullet-*|bullet-with-text|clean-bare-bullet|bare-bullet-in-paragraph)
        item='-'
        example="$docs_marker"
        case "$variant" in
          duplicate-bare-bullet-plus) item='+' ;;
          duplicate-bare-bullet-star) item='*' ;;
          bullet-with-text) item='- Example' ;;
          clean-bare-bullet) example='Example.' ;;
          bare-bullet-in-paragraph) printf '%s\n' 'A paragraph'; item='+' ;;
        esac
        printf '%s\n' "$item" '    ~~~md' "    $example" '    ~~~' ''
        ;;
      duplicate-bare-ordered|duplicate-ordered-with-text|clean-bare-ordered|bare-ordered-in-paragraph)
        item='10.'
        example="$docs_marker"
        case "$variant" in
          duplicate-ordered-with-text) item='10. Example' ;;
          clean-bare-ordered) example='Example.' ;;
          bare-ordered-in-paragraph) printf '%s\n' 'A paragraph'; item='1.' ;;
        esac
        printf '%s\n' "$item" '    ~~~md' "    $example" '    ~~~' ''
        ;;
      duplicate-indented|lone-indented) printf '%s\n' "    $docs_marker" '' ;;
      duplicate-list-item) printf '%s\n' "- $docs_marker" '' ;;
      duplicate-quote) printf '%s\n' '> ~~~md' "> $docs_marker" '> ~~~' '' ;;
      duplicate-mention|lone-mention) printf '%s\n' "The marker is $docs_marker in this kit." '' ;;
      lone-suffix) printf '%s\n' "$docs_marker is the marker syntax." '' ;;
    esac
    case "$variant" in
      legacy-list|legacy-plain|boundary-setext|boundary-comment|boundary-rule|boundary-blank|boundary-bare-item|boundary-marker)
        sed 's/✅/pend/' "$SDD_STATE_FIX/docs-unmarked.md"
        ;;
      legacy-complete|lone-*|boundary-*) cat "$SDD_STATE_FIX/docs-unmarked.md" ;;
      *) cat "$SDD_STATE_FIX/docs-marked.md" ;;
    esac
  } > "$MDIR/45-docs.md"
  git add -- "$MDIR/45-docs.md" && git commit -qm "test: prepara checklist DOCS $variant"
  case "$variant" in
    legacy-list) label='DOCS ignores legacy checklist examples fenced in lists' ;;
    duplicate-nested) label='DOCS refuses a duplicate checklist marker in a nested list fence' ;;
    duplicate-bare-ordered) label='DOCS refuses a duplicate marker in a fence after a bare ordered list marker' ;;
    *) label="DOCS checklist list fence control: $variant" ;;
  esac
  docs_phase="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
  docs_reason="$(cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1)"
  if [ "$variant" = duplicate-bare-ordered ]; then
    assert_eq 'a duplicate marker after a bare ordered list marker holds DOCS → DOCS' "$expected_phase" "$docs_phase"
  fi
  if [[ "$docs_phase" == "$expected_phase" && "$docs_reason" == *"$expected_reason"* ]]; then
    pass "$label"
    if [[ "$variant" == duplicate-bare-bullet-* ]]; then
      bare_bullet_checks=$((bare_bullet_checks + 1))
    fi
    if [[ "$variant" == boundary-* ]]; then
      boundary_checks=$((boundary_checks + 1))
    fi
  else
    fail "$label" "$expected_phase, $expected_reason" "$docs_phase, $docs_reason"
  fi
done <<'CASES'
legacy-list DOCS Status 'pend'
legacy-plain DOCS Status 'pend'
legacy-complete DOCS Status 'pend'
boundary-rule DOCS Status 'pend'
boundary-setext DOCS Status 'pend'
boundary-comment DOCS Status 'pend'
boundary-bare-item DOCS Status 'pend'
boundary-blank DOCS Status 'pend'
boundary-marker DOCS Status 'pend'
boundary-pending-example DOCS Status 'pend'
boundary-complete PR drift checklist complete
duplicate-list DOCS has multiple sdd:docs-checklist markers
duplicate-nested DOCS has multiple sdd:docs-checklist markers
duplicate-bare-ordered DOCS has multiple sdd:docs-checklist markers
duplicate-ordered-with-text DOCS has multiple sdd:docs-checklist markers
clean-bare-ordered PR drift checklist complete
bare-ordered-in-paragraph DOCS has multiple sdd:docs-checklist markers
duplicate-indented DOCS has multiple sdd:docs-checklist markers
duplicate-list-item DOCS has multiple sdd:docs-checklist markers
duplicate-quote DOCS has multiple sdd:docs-checklist markers
duplicate-mention DOCS has multiple sdd:docs-checklist markers
lone-indented PR drift checklist complete
lone-mention PR drift checklist complete
lone-suffix PR drift checklist complete
duplicate-bare-bullet-dash DOCS has multiple sdd:docs-checklist markers
duplicate-bare-bullet-plus DOCS has multiple sdd:docs-checklist markers
duplicate-bare-bullet-star DOCS has multiple sdd:docs-checklist markers
bullet-with-text DOCS has multiple sdd:docs-checklist markers
clean-bare-bullet PR drift checklist complete
bare-bullet-in-paragraph DOCS has multiple sdd:docs-checklist markers
CASES
assert_eq 'DOCS holds the phase for duplicate checklist markers in bare bullet items' 3 "$bare_bullet_checks"
if [ "$boundary_checks" -eq 8 ]; then
  pass 'DOCS reads the legacy checklist after list fences at block boundaries'
else
  fail 'DOCS reads the legacy checklist after list fences at block boundaries' '8 block boundaries' "$boundary_checks"
fi

# R8 starts each world with a green example and a separate marked checklist.
closed_checklist_fails=0
while read -r variant expected_phase expected_reason; do
  {
    printf '%s\n\n' '## Drift checklist'
    example_status=✅
    case "$variant" in list-fenced-marker|rule-fenced-marker) example_status=pend ;; esac
    printf '%s\n' '| Area | Doc | Status | Evidence |' '|---|---|---|---|' "| Example | README | $example_status | Example |"
    printf '\n'
    case "$variant" in
      marker-prefix) printf '   %s\n' "$docs_marker" ;;
      marker-suffix) printf '%s \t\r\n' "$docs_marker" ;;
      marker-code) printf '    %s\n' "$docs_marker" ;;
      marker-tab) printf '\t%s\n' "$docs_marker" ;;
      marker-spelling) printf '%s\n' '<!-- sdd:docs-checklist  -->' ;;
      list-fenced-marker) printf '%s\n' '- ~~~md' $'\tAn example.' "  $docs_marker" ;;
      list-dedent-marker) printf '%s\n' '1. ~~~md' '   An unclosed example.' '' "$docs_marker" ;;
      list-body-dedent-marker) printf '%s\n' '- Example' '  ~~~md' '  An unclosed example.' '' "$docs_marker" ;;
      paragraph-ordered-marker) printf '%s\n' 'A paragraph' '2. ~~~md' "   $docs_marker" ;;
      rule-fenced-marker) printf '%s\n' '- - -' '  ~~~md' "$docs_marker" ;;
      *) printf '%s\n' "$docs_marker" ;;
    esac
    case "$variant" in
      duplicate-status) printf '%s\n' '| Area | **Status** | Status | Evidence |' ;;
      escaped-header) printf '%s\n' '| Area \| Subarea | Doc | Status | Evidence |' ;;
      indented-header) printf '%s\n' '    | Area | Doc | Status | Evidence |' ;;
      list-fenced-marker) printf '%s\n' '  | Area | Doc | Status | Evidence |' ;;
      *) printf '%s\n' '| Area | Doc | Status | Evidence |' ;;
    esac
    if [ "$variant" = list-fenced-marker ]; then
      printf '%s\n' '  |---|---|---|---|' '  | Guide | README | ✅ | Applied |'
    else
      printf '%s\n' '|---|---|---|---|' '| Guide | README | ✅ | Applied |'
    fi
    case "$variant" in
      dash) printf '%s\n' '| Tests | README | - | Awaiting |' ;;
      dashes) printf '%s\n' '|---|---|---|---|' ;;
      missing-pipe) printf '%s\n' 'Tests | README | pend | Awaiting |' ;;
      split) printf '\n \t\n   | Tests | README | pend | Awaiting |\n' ;;
      comment) printf '%s\n' '<!-- more rows -->' '| Tests | README | pend | Awaiting |' ;;
      adjacent) printf '%s\n' '| Checks | Status |' '|---|---|' '| Tests | pend |' ;;
      paired-backslashes) printf '%s\n' '| Tests \\| ✅ | pend | Awaiting |' ;;
      escaped-pending) printf '%s\n' '| Tests \| More | ✅ | pend | Awaiting |' ;;
      duplicate-status) printf '%s\n' '| Tests | pend | ✅ | Awaiting |' ;;
      # Only a table under a marker the reader recognizes refuses the short row.
      marker-*) printf '%s\n' '| Tests | README | ✅ |' ;;
      list-fenced-marker|rule-fenced-marker) printf '\n  ~~~\n' ;;
      list-dedent-marker|list-body-dedent-marker|paragraph-ordered-marker) printf '%s\n' '| Tests | README | pend | Awaiting |' ;;
      short-row) printf '%s\n' '| Tests | README | ✅ |' ;;
      wide-row) printf '%s\n' '| Tests | README | ✅ | extra | pend |' ;;
      indented-row) printf '\t| Tests | README | ✅ | Indented |\n' ;;
      no-trailing-pipe) printf '%s\r\n' '| Guide | README | ✅ | Applied without a trailing pipe' ;;
      escaped-valid) printf '%s\n' '   | Guide \| Tools | README | ✅ | Applied \|' ;;
      escaped-header|indented-header) ;;
      section) printf '\n## Other table\n\n| Area | Status |\n|---|---|\n| Example | ✅ |\n' ;;
      paragraph) printf '\nAnother table follows.\n\n| Area | Status |\n|---|---|\n| Example | pend |\n' ;;
    esac
  } > "$MDIR/45-docs.md"
  git add -- "$MDIR/45-docs.md" && git commit -qm "chore: marked DOCS checklist $variant"
  docs_phase="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
  docs_reason="$(cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1)"
  if [[ "$docs_phase" != "$expected_phase" || "$docs_reason" != *"$expected_reason"* ]]; then
    fail "closed DOCS checklist: $variant" "$expected_phase, $expected_reason" "$docs_phase, $docs_reason"
    closed_checklist_fails=$((closed_checklist_fails + 1))
  fi
done <<'CASES'
dash DOCS Status '-'
dashes DOCS Status '---'
missing-pipe DOCS no drift table the gate can read
split DOCS no drift table the gate can read
comment DOCS no drift table the gate can read
adjacent DOCS no drift table the gate can read
paired-backslashes DOCS Status 'pend'
escaped-pending DOCS Status 'pend'
duplicate-status DOCS no drift table the gate can read
marker-prefix DOCS no drift table the gate can read
marker-suffix DOCS no drift table the gate can read
marker-code PR drift checklist complete
marker-tab PR drift checklist complete
marker-spelling PR drift checklist complete
list-fenced-marker DOCS Status 'pend'
list-dedent-marker DOCS Status 'pend'
list-body-dedent-marker DOCS Status 'pend'
paragraph-ordered-marker DOCS Status 'pend'
rule-fenced-marker DOCS Status 'pend'
short-row DOCS no drift table the gate can read
wide-row DOCS no drift table the gate can read
indented-row DOCS no drift table the gate can read
indented-header DOCS no drift table the gate can read
no-trailing-pipe PR drift checklist complete
escaped-valid PR drift checklist complete
escaped-header PR drift checklist complete
section PR drift checklist complete
paragraph DOCS Status 'pend'
CASES
if [ "$closed_checklist_fails" -eq 0 ]; then
  pass "DOCS refuses a marked checklist that is not one closed table"
fi

cp "$SDD_STATE_FIX/docs-unmarked.md" "$MDIR/45-docs.md"
git add -- "$MDIR/45-docs.md" && git commit -qm "chore: restore unmarked DOCS fixture"

# --- a mission on the base branch cannot promise the K8 entry (D20, adapted by D23) -------------
# A mission whose branch: is the base commits on the base, and the range the K8 anchor reads is
# empty by construction. Here the fixture stands on main with `branch: main` and no key, and goes on:
# that is the declared residue the rest of the suite already exercises. With the key present and
# anything but `skipped`, gate_PLAN refuses where the human is, and gate_DOCS refuses too for a
# forced --phase, which skips the derivation (sdd why reads gate_DOCS directly, the same road).
sed -i 's/^branch: main$/&\nkaizen_log:/' "$MDIR/00-missao.md"
assert_phase "base-branch: a mission on the base branch that promises the KAIZEN_LOG entry is held at PLAN" "PLAN"
assert_why   "base-branch: a forced DOCS on that mission is refused too" "DOCS" "names the base branch"
sed -i 's/^kaizen_log:$/kaizen_log: skipped/' "$MDIR/00-missao.md"
assert_phase "base-branch: the same mission with kaizen_log: skipped goes on" "PR"
git checkout -- "$MDIR/00-missao.md"

# --- K8 against the DOCS phase: the KAIZEN_LOG entry the plan promised (ADR 0018 §4) -----------
# In L4 of sales_quote the K8 row promised the KAIZEN_LOG entry to the DOCS phase, the 45-docs.md
# marked it n/a, and the operator wrote it by hand after the PR: gate_DOCS never read the plan. Now,
# unless the frontmatter of 00-missao.md says the literal `kaizen_log: skipped` (D23), the mission
# branch has to add an ENTRY: a `## ` block whose heading and one line citing the mission's whole id
# are both new in the diff of each merge-base to HEAD (D16). The base already cites the mission, as
# it does for every mission born of the kaizen loop, twice on one line (world 5 needs it) and with
# a line that does not cite it (worlds 2 and 4 use it). Each world is one commit on k8_start and goes
# back with a hard reset — never accumulate them: world 3 followed by world 4 is the declared residue,
# and it passes. Worlds 1–12 touch only KAIZEN_LOG.md; 13–19 only 00-missao.md.
k8_main_before="$(git rev-parse HEAD)"
k8_old_entry() {
  printf '## 2026-01-01 — The verdict\n\n'
  printf 'Verdict in `docs/handoffs/%s/05-verdict.md`; plan in `docs/handoffs/%s/01-plano.md`.\n' "$MISSION" "$MISSION"
  printf 'Another line of the verdict.\n'
}
k8_base_log() { printf '# KAIZEN_LOG\n\n---\n\n'; k8_old_entry; printf '\n---\n'; }
k8_with_new() { printf '# KAIZEN_LOG\n\n---\n\n## %s\n\n%s\n\n---\n\n' "$1" "$2"; k8_old_entry; printf '\n---\n'; }
k8_base_log > KAIZEN_LOG.md
git add -A && git commit -qm "chore: the base KAIZEN_LOG already cites the mission"
git checkout -q -b missao/k8-entry
# The mission's branch, never `main`: with I12, a mission whose branch: is the base and whose
# frontmatter has the key without `skipped` is refused for the base BEFORE the anchor, and worlds
# 14, 15 and 18 would read DOCS for the wrong reason.
sed -i 's|^branch: main$|branch: missao/k8-entry|' "$MDIR/00-missao.md"
printf '\n## Checklist kaizen (`kaizen-software`)\n\n| # | Item | Status | Note |\n|---|---|---|---|\n| K8 | KAIZEN_LOG record | ✅ | |\n' \
  >> "$MDIR/00-missao.md"
git add -A && git commit -qm "chore: the mission promises K8"
k8_start="$(git rev-parse HEAD)"
k8_world() { # k8_world <builder> — one commit on k8_start
  git reset -q --hard "$k8_start"
  "$@"
  if [ -n "$(git status --porcelain)" ]; then git add -A && git commit -qm "chore: a K8 world"; fi
}
k8_more_cite() { k8_base_log | sed "s/^Another line of the verdict\.\$/&\nSee also \`$MISSION\`./"; }
k8_world :
assert_phase "kaizen-log: a base that already cites the mission is not the entry" "DOCS"
assert_why   "K8 names the missing KAIZEN_LOG entry" "DOCS" "adds no KAIZEN_LOG.md entry of its own"
k8_w2() { k8_base_log | sed 's/^Another line of the verdict\.$/Another line of the verdict, rewritten./' > KAIZEN_LOG.md; }
k8_world k8_w2
assert_phase "kaizen-log: a one-line edit with no new entry keeps DOCS blocked" "DOCS"
k8_w3() { k8_base_log | sed 's/^## 2026-01-01 — The verdict$/## 2026-01-01 — The verdict (renamed)/' > KAIZEN_LOG.md; }
k8_world k8_w3
assert_phase "kaizen-log: renaming an old heading is not a new entry" "DOCS"
k8_w4() { k8_more_cite > KAIZEN_LOG.md; }
k8_world k8_w4
assert_phase "kaizen-log: another line citing the mission in an old entry is not a new entry" "DOCS"
k8_w5() { k8_base_log | sed 's/; plan in /;\nplan in /' > KAIZEN_LOG.md; }
k8_world k8_w5
assert_phase "kaizen-log: splitting an old line that cites the mission twice is not a new entry" "DOCS"
k8_w6() { k8_with_new '2026-01-02 — Batch' 'An entry with no citation.' | sed "s/^Another line of the verdict\.\$/&\nSee also \`$MISSION\`./" > KAIZEN_LOG.md; }
k8_world k8_w6
assert_phase "kaizen-log: a new entry that does not cite the mission keeps DOCS blocked" "DOCS"
k8_w7() {
  k8_base_log | awk -v c="See \`$MISSION\`." '{ print } /^Another line of the verdict\.$/ { print "```"; print "## 2026-01-02 — example"; print c; print "```" }' > KAIZEN_LOG.md
}
k8_world k8_w7
assert_phase "kaizen-log: a heading inside a code fence is not an entry" "DOCS"
k8_w8() {
  { printf '# KAIZEN_LOG\n\n## 2026-01-02 — Batch\n\n---\n\n'
    printf 'Verdict in `docs/handoffs/%s/05-verdict.md`; plan in `docs/handoffs/%s/01-plano.md`.\n' "$MISSION" "$MISSION"
    printf 'Another line of the verdict.\nMission `%s`: before 1, after 2.\n\n---\n' "$MISSION"
  } > KAIZEN_LOG.md
}
k8_world k8_w8
assert_phase "kaizen-log: a new entry written over a deleted old heading lets DOCS pass" "PR"
k8_w9() { k8_with_new '2026-01-02 — Batch' "See \`$MISSION-extra\`, \`${MISSION}s\` and \`revisita-$MISSION\`." > KAIZEN_LOG.md; }
k8_world k8_w9
assert_phase "kaizen-log: a new entry citing only longer ids that contain the mission keeps DOCS blocked" "DOCS"
k8_w10() { k8_with_new '2026-01-02 — Batch' "See \`$MISSION-extra\`, \`${MISSION}s\` and \`revisita-$MISSION\`; plan in docs/handoffs/$MISSION/01-plano.md." > KAIZEN_LOG.md; }
k8_world k8_w10
assert_phase "kaizen-log: the same entry citing the mission itself after the longer ids lets DOCS pass" "PR"
# The id at column 1 and with no backtick: the world of the mawk trap (`substr(s, 0, 1)`).
k8_w11() { k8_with_new '2026-01-02 — Batch' "$MISSION: before 1, after 2." > KAIZEN_LOG.md; }
k8_world k8_w11
assert_phase "kaizen-log: a new entry that cites the mission lets DOCS pass" "PR"
# D17: the K8 reader looks for the id, never the argument with its slash — `/<mission>` is a form
# resolve_mission accepts, and with the raw argument cites_id would look for `/<id>` and miss.
assert_eq "mission-id: a slash before the mission argument still finds the K8 entry" PR \
  "$(cd "$FIX" && "$SDD" phase "/$MISSION" 2>&1)"
git revert --no-edit HEAD >/dev/null
assert_phase "kaizen-log: an entry written and then reverted in the mission branch holds DOCS" "DOCS"
# The key worlds: only the literal `kaizen_log: skipped` in the frontmatter dispenses the entry.
k8_key() { sed -i "s|^branch: \(.*\)\$|branch: \1\n$1|" "$MDIR/00-missao.md"; }
k8_real() { sed -i "s/^| K8 | KAIZEN_LOG record | ✅ | |\$/| K8 | KAIZEN_LOG record | $1 | |/" "$MDIR/00-missao.md"; }
k8_w13() { k8_key 'kaizen_log: skipped'; k8_real '✗'; }
k8_world k8_w13
assert_phase "kaizen-log: kaizen_log: skipped in the frontmatter dispenses the entry" "PR"
k8_world k8_key 'kaizen_log: Skipped'
assert_phase "kaizen-log: a misspelt kaizen_log: Skipped demands the entry" "DOCS"
k8_world k8_key 'kaizen_log:'
assert_phase "kaizen-log: an empty kaizen_log demands the entry" "DOCS"
k8_w16() { printf 'kaizen_log: skipped\n' >> "$MDIR/00-missao.md"; }
k8_world k8_w16
assert_phase "kaizen-log: kaizen_log: skipped in the body is not the frontmatter" "DOCS"
k8_world k8_key 'kaizen_log: skipped '
assert_phase "kaizen-log: a trailing space after skipped is trimmed like any frontmatter value" "PR"
k8_world k8_key 'kaizen_log: skipped\r'
assert_phase "kaizen-log: a trailing carriage return after skipped demands the entry" "DOCS"
# World 19: no Markdown form of the K8 row dispenses the entry without the key (D23). The 13 forms of
# the 16th round of PR #247, measured on a real CommonMark parser: the D19 reader said "no" in all of
# them, and 9 of those were not the template's ✗ row as the parser renders it. Each builder starts
# from k8_start, and a world counts as built only when its marking line is in the file.
K8_T1='| # | Item | Status | Note |'; K8_T2='|---|---|---|---|'; K8_T3='| K8 | KAIZEN_LOG record | ✗ | |'
k8_del() { sed -i '/^| K8 | KAIZEN_LOG record | ✅ | |$/d' "$MDIR/00-missao.md"; }
k8_add() { printf '%s\n' "$@" >> "$MDIR/00-missao.md"; }
k8_m_template_x()   { k8_real '✗'; }
k8_m_indent_3()     { k8_del; k8_add '' '   Example:' '' "   $K8_T1" "   $K8_T2" "   $K8_T3"; }
k8_m_indent_4()     { k8_del; k8_add '' '    Example:' '' "    $K8_T1" "    $K8_T2" "    $K8_T3"; }
k8_m_indent_tab()   { k8_del; k8_add '' $'\tExample:' '' $'\t'"$K8_T1" $'\t'"$K8_T2" $'\t'"$K8_T3"; }
k8_m_para_glued()   { k8_del; k8_add '' 'Example:' "$K8_T1" "$K8_T2" "$K8_T3"; }
k8_m_list_table()   { k8_del; k8_add '' '- item' '' "  $K8_T1" "  $K8_T2" "  $K8_T3"; }
k8_m_html_comment() { k8_del; k8_add '' 'Example:' '' '<!--' "$K8_T1" "$K8_T2" "$K8_T3" '-->'; }
k8_m_html_details() { k8_del; k8_add '' '<details>' "$K8_T1" "$K8_T2" "$K8_T3" '</details>'; }
k8_m_lazy_quote()   { k8_del; k8_add '' '> Note:' "$K8_T1" "$K8_T2" "$K8_T3"; }
k8_m_list_html()    { k8_del; k8_add '' '- <!--' "  $K8_T1" "  $K8_T2" "  $K8_T3" '  -->'; }
k8_m_bold_k8()      { k8_real '✗'; k8_add '' "$K8_T1" "$K8_T2" '| **K8** | example | ✅ | |'; }
k8_m_code_k8()      { k8_real '✗'; k8_add '' "$K8_T1" "$K8_T2" '| `K8` | example | ✅ | |'; }
k8_m_quote_k8()     { k8_real '✗'; k8_add '' "> $K8_T1" "> $K8_T2" '> | K8 | example | ✅ | |'; }
K8_MW=(template_x indent_3 indent_4 indent_tab para_glued list_table html_comment html_details lazy_quote list_html bold_k8 code_k8 quote_k8)
K8_MARK=("$K8_T3" "   $K8_T3" "    $K8_T3" $'\t'"$K8_T3" 'Example:' "  $K8_T3" '<!--' '<details>' '> Note:' '- <!--' '| **K8** |' '| `K8` |' '> | K8 | example')
k8_built=0; k8_docs=0; k8_missed=""
for k8_i in "${!K8_MW[@]}"; do
  k8_world "k8_m_${K8_MW[$k8_i]}"
  grep -qF -- "${K8_MARK[$k8_i]}" "$MDIR/00-missao.md" || continue
  k8_built=$((k8_built + 1))
  if [ "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )" = DOCS ]; then k8_docs=$((k8_docs + 1))
  else k8_missed+="${k8_missed:+,}${K8_MW[$k8_i]}"; fi
done
assert_eq "kaizen-log: no Markdown form of K8 in the checklist dispenses the entry without the key" \
  "13 13 -" "$k8_built $k8_docs ${k8_missed:--}"
# The branch the mission declares, read from another branch (ADR 0024, decision 5). In the
# warehouse_explorer_web the same mission read `✓` from master and `·` from a later branch with a
# commit of its own: K8 measured HEAD, not the branch: of 00-missao.md. World A: the declared branch
# has no entry and a later branch brings one — refused, naming the declared branch; its inverse
# passes. World B: the declared branch already in the base, then gone, read from a later branch with
# a commit of its own and no entry — an empty range, so it passes. Each world goes back to k8_start.
k8_later() { # k8_later <builder> — missao/k8-later on the current commit, one commit of <builder>
  git checkout -q -B missao/k8-later
  "$@"
  git add -A && git commit -qm "chore: a later branch"
}
k8_side() { printf 'later\n' > later.txt; }
k8_entry() { k8_w11; }
git reset -q --hard "$k8_start"
k8_later k8_entry
k8_a_ph="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
k8_a_why="$(cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1)"
k8_a_named=0
grep -qF 'the mission branch (missao/k8-entry) adds no KAIZEN_LOG.md entry of its own' <<< "$k8_a_why" && k8_a_named=1
git checkout -q missao/k8-entry
k8_world k8_w11
k8_later k8_side
k8_a_inv="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
assert_eq "K8 measures the branch the mission declares when HEAD is on another branch, and names it" \
  "DOCS 1 PR" "$k8_a_ph $k8_a_named $k8_a_inv"
git checkout -q missao/k8-entry
git reset -q --hard "$k8_start"
git checkout -q main
git merge -q --ff-only missao/k8-entry
git checkout -q missao/k8-entry
k8_later k8_side
k8_b_in="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
git checkout -q main
git reset -q --hard "$k8_start^"
git branch -q -D missao/k8-entry
git checkout -q missao/k8-later
k8_b_gone="$(cd "$FIX" && "$SDD" phase "$MISSION" 2>&1)"
assert_eq "K8 reads an empty range when the declared branch is gone or already in the base" \
  "PR PR" "$k8_b_in $k8_b_gone"
git checkout -q -b missao/k8-entry "$k8_start"
git branch -q -D missao/k8-later
git reset -q --hard "$k8_start"
git checkout -q main
git branch -q -D missao/k8-entry
git reset -q --hard "$k8_main_before"
assert_phase "the fixture is back where the next block starts, after the K8 worlds" "PR"

# Same formatter, other gate. Here the alignment colons land in the Status COLUMN of the separator
# row, so the skip lets `:---:` through as a Status value and gate_DOCS fails a drift checklist
# with nothing pending in it — the phase refused for a row the author never wrote.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|:------|:----|:------:|:---------|\n| runner | README | ✅ | commit abc1234 |\n| libs | — | n/a | internal refactor |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs, formatter-aligned"
assert_phase "a formatter-aligned drift checklist is still complete" "PR"
assert_why_absent "gate_DOCS does not read the separator row as a Status" "DOCS" ":---"
# The Status as the author wrote it (yokoten of issue #50): `✅` in a code span or `**n/a**` in bold
# is the value it carries, and a pending value keeps being pending however it is dressed.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | `✅` | commit abc1234 |\n| libs | — | **n/a** | internal refactor |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with dressed Status cells"
assert_phase "a backticked or bold Status in the drift checklist is read as its value" "PR"
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | `✗` | pending |\n| libs | — | **n/a** | internal refactor |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a backticked pending Status"
assert_phase "a backticked pending Status is still pending" "DOCS"
assert_why   "...and it is counted as one pending area" "DOCS" "has 1 area\\(s\\) pending"
# ...and a cell that is ONLY markup is not an empty cell: stripped to nothing it used to be skipped,
# so `**` alone passed the gate as if the row were not there (review r1 of this mission). Pending.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✅ | commit abc1234 |\n| libs | — | ** | pending |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a markup-only Status"
assert_phase "a Status cell that is only markup is still pending" "DOCS"
assert_why   "...and it is quoted as written" "DOCS" "Status '\*\*'"

# --- ⛔: the path the harness refuses becomes proposed text (ADR 0013) -------------------------
# The DOCS hat no longer writes `.claude/rules/` — headless `claude -p` refuses Edit/Write there,
# and in SQ-145/SQ-146 the session routed around it through python in Bash. The honest session of
# LH-4 left a `⛔` with the text to apply, and this gate failed every Status that was not ✅/n/a, so
# the phase had no way out. Now a `⛔` passes when the section under `<!-- sdd:proposed -->` NAMES
# its document — per row: the marker alone is the promise with nothing behind it — and the pass
# says so out loud, naming what waits for the human in the PR.
docs_blocked_table='# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✅ | commit abc1234 |\n| rules | `.claude/rules/x.md` | ⛔ | the harness refused Edit there |\n\n'
printf "$docs_blocked_table"'## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append:\n\n> the rule the mission changed\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a proposed ⛔"
assert_why   "DOCS gate passes a ⛔ row that carries proposed text, and names it" "DOCS" \
             'wait for a human.*\.claude/rules/x\.md'
assert_phase "a ⛔ row with its proposed text lets the phase advance" "PR"
printf "$docs_blocked_table"'Nothing else to say.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a bare ⛔"
docs_why="$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )"
assert_eq "DOCS gate refuses a ⛔ row without the proposed-text marker" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text' <<< "$docs_why")"
# The marker is there and the section proposes text — for ANOTHER document. What this separates is
# "has a marker" from "has a proposal for this row", which is the whole promise.
printf "$docs_blocked_table"'## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/other.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs proposing text for another document"
docs_why="$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )"
assert_eq "DOCS gate refuses a ⛔ row whose document is absent from the proposed section" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: \.claude/rules/x\.md' <<< "$docs_why")"
# The section ENDS at the next `## ` heading: a document named only below it was not proposed.
printf "$docs_blocked_table"'## Proposed text\n<!-- sdd:proposed -->\n\nNothing yet.\n\n## Findings\n\n`.claude/rules/x.md` came up in review.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs naming the document only past the section"
assert_phase "a document named only after the proposed section ends is not a proposal" "DOCS"
# EVERY marked section is read, and a `## ` inside a code fence does not end one: proposed text for
# a rules file is markdown, and it carries headings. Read as the end of the section, the second
# document looked unproposed, and the refusal told the session to do what it had already done —
# DOCS spinning on the very ⛔ this gate was opened for.
docs_two_table='# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n| rules | `.claude/rules/y.md` | ⛔ | refused |\n\n'
printf "$docs_two_table"'## Proposed text for x\n<!-- sdd:proposed -->\n\n`.claude/rules/x.md`: the line.\n\n## Proposed text for y\n<!-- sdd:proposed -->\n\n`.claude/rules/y.md`: the line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with two proposed sections"
assert_why   "DOCS gate reads every section marked as proposed text" "DOCS" \
             'wait for a human.*\.claude/rules/x\.md, \.claude/rules/y\.md'
printf "$docs_two_table"'## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append:\n\n```md\n## Contracts\nthe rule\n```\n\nIn `.claude/rules/y.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a fenced heading inside the proposal"
assert_why   "a heading inside a code fence does not end the proposed section" "DOCS" \
             'wait for a human.*\.claude/rules/y\.md'
# The marker is a LINE of its own, outside a code fence (codereview of 2026-09-28, reproduced on the
# gate's awk). Matched anywhere, the marker QUOTED in the ⛔ row's own Evidence cell — the agent is
# taught that exact string — opened a "section" that ran to the next heading, and a sentence below
# the table naming the document read as its proposal: a ⛔ passed with no text behind it.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | text under `<!-- sdd:proposed -->` below |\n\nThe `.claude/rules/x.md` row waits for the human.\n\n## Findings\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs quoting the marker in a cell"
assert_eq "a marker quoted inside a table cell opens no proposed section" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: \.claude/rules/x\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# ...and a marker line INSIDE a code fence is an example of the format, not the section: a session
# that shows the shape it was taught must not have that example count as its proposal.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## How a proposal looks\n\n```md\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n```\n\n## Findings\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with the marker inside a fence"
assert_eq "a marker inside a code fence opens no proposed section" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: \.claude/rules/x\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# ...and the fence closes only on its OWN delimiter (Codex on PR #176): a line of the same character,
# at least as long, with nothing after it. Toggling on any fence line let each of the three lines
# below "close" the example, and the marker example past it read as the section. One world per rule.
for docs_fence_rule in tilde shorter info; do
  case "$docs_fence_rule" in
    tilde)   docs_fence_open='```md\n~~~\n';     docs_fence_close='```' ;;
    shorter) docs_fence_open='````md\n```\n';    docs_fence_close='````' ;;
    info)    docs_fence_open='```md\n```bash\n'; docs_fence_close='```' ;;
  esac
  printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## How a proposal looks\n\n'"$docs_fence_open"'<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n'"$docs_fence_close"'\n\n## Findings\n' > "$MDIR/45-docs.md"
  git add -A && git commit -qm "chore: docs with a fence only its own delimiter closes ($docs_fence_rule)"
  assert_eq "a fence is not closed by a line that is not its own delimiter: $docs_fence_rule" "DOCS|1" \
    "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: \.claude/rules/x\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
done
# The control of the loop: a CLOSED example fence, then the real section. A fence that never closes
# swallows the real marker and the ⛔ is refused.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## How a proposal looks\n\n```md\n## Proposed text\nthe example\n```\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a closed example fence above the real proposal"
assert_phase "fence: after a closed example fence the real proposal counts" "PR"
# A ⛔ is a boundary, and a document the DOCS hat writes itself is not one (codereview of
# 2026-09-28): with its proposal in place, `README.md` passed as "waiting for a human" — the drift
# the session owed, handed to the PR. Refused, and the reason says it is the hat's to write.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | `README.md` | ⛔ | skipped |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `README.md`, rewrite "Usage".\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a ⛔ on a document the hat writes"
assert_eq "a ⛔ on a document the DOCS hat writes itself is refused" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'the DOCS hat writes itself: README\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# ...but `.claude/` stays a boundary even when the project puts a path of it back in the hat's
# `writes:` — HAT_WRITES_EXTRA="sdd-docs: .claude/napkin.md" is config/schema.md's own example. The
# harness still refuses Edit/Write there, so refusing the ⛔ would push the session to the Bash
# route this ⛔ exists to replace. The control of the pair above: the same shape, and it passes.
cp .sdd/config.sh "$SDD_STATE_FIX/docs-writable-base.sh"
printf 'HAT_WRITES_EXTRA="sdd-docs: .claude/napkin.md"\n' >> .sdd/config.sh
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| napkin | `.claude/napkin.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/napkin.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a ⛔ under .claude/ that the project lets the hat write"
assert_why "a ⛔ under .claude/ passes even inside the hat's writes:" "DOCS" \
           'wait for a human.*\.claude/napkin\.md'
cp "$SDD_STATE_FIX/docs-writable-base.sh" .sdd/config.sh
git add -A && git commit -qm "chore: config without the extra again"
# ONE ⛔ row may name several documents, and each is judged on its own (review r2 of the codereview
# fixes — cells like this are in this repo's own 45-docs.md files). Read as one string, the mixed
# cell matched no glob and handed README.md to the human; and the proposal had to hold the literal
# pair rather than name each document.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | `README.md`, `.claude/rules/x.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `README.md` and `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with one ⛔ cell naming a writable and a refused document"
assert_eq "a ⛔ cell naming a document the hat writes is refused for that document" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'the DOCS hat writes itself: README\.md —' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md`, `.claude/rules/y.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with one ⛔ cell naming two documents, one proposed"
assert_eq "a ⛔ cell naming two documents needs a proposal for each" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: \.claude/rules/y\.md —' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# A ⛔ row has to NAME a document: `—` (or an empty cell) matched any em-dash in the proposal, and
# an empty pattern matches every line — a ⛔ with nothing behind it passed.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | — | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nSomething — anything.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a ⛔ that names no document"
assert_eq "a ⛔ row that names no document is never proposed" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# ...nor an EMPTY cell, zero-length or blank (review r3 of the codereview fixes): split over "" is 0
# fields in mawk, the ⛔ row printed no document at all, and gate_DOCS passed over it.
for docs_empty_cell in '' '   '; do
  printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules |%s| ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nSomething.\n' "$docs_empty_cell" > "$MDIR/45-docs.md"
  git add -A && git commit -qm "chore: docs with a ⛔ whose document cell is empty" >/dev/null
  assert_eq "a ⛔ row with an empty document cell ('$docs_empty_cell') is refused as unnamed" "DOCS|1" \
    "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no proposed text: (no document)' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
done
# Shapes of the table that held with nothing measuring them (review r4 of the codereview fixes).
# ⛔ followed by VS16 (U+FE0F) is the same value, as some editors write it.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔\357\270\217 | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a ⛔ written with VS16" >/dev/null
assert_why "a ⛔ followed by VS16 is the same ⛔" "DOCS" 'wait for a human.*\.claude/rules/x\.md'
# A stray trailing comma in the cell is not a second, unnamed document.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md`, | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a trailing comma in the ⛔ cell" >/dev/null
assert_why "a trailing comma in a ⛔ cell names no extra document" "DOCS" 'wait for a human.*\.claude/rules/x\.md'
# The header cell is read as written, markup stripped: `**Status**` is the Status column.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | **Status** | Evidence |\n|---|---|---|---|\n| runner | README | ✗ | pending |\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a bold Status header" >/dev/null
assert_eq "a bold Status header is the Status column, and its ✗ is pending" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'has 1 area(s) pending' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# A table the gate cannot read is refused, never read as "nothing pending": a header written
# `Estado` answered "drift checklist complete" over a ✗.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Estado | Evidence |\n|---|---|---|---|\n| runner | README | ✗ | pending |\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs whose table has no Status column" >/dev/null
assert_eq "a drift table with no Status column is refused, not read as complete" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'no drift table the gate can read' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# An EMPTY Status cell is pending: every row needs ✅, a justified n/a or a ⛔.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README |  | forgot |\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with an empty Status cell" >/dev/null
assert_eq "an empty Status cell is pending" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c "Status '(empty)'" <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# A Status that is the LAST column of a header written without a trailing pipe is still the column.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status\n|---|---|---\n| runner | README | ✗\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs whose Status is the last column, no trailing pipe" >/dev/null
assert_eq "a Status in the last column without a trailing pipe is read, and its ✗ is pending" "DOCS|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'has 1 area(s) pending' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" DOCS 2>&1 )")"
# ...and a ✗ beside a proposed ⛔ is still today's pending reason, counted without the ⛔.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✗ | pending |\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\n`.claude/rules/x.md`: the line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs with a ✗ and a proposed ⛔"
assert_why   "a ✗ beside a proposed ⛔ is still pending, and the ⛔ is not counted" "DOCS" \
             "has 1 area\\(s\\) pending .*Status '✗'"
# Back to the formatter-aligned table the next block was written against.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|:------|:----|:------:|:---------|\n| runner | README | ✅ | commit abc1234 |\n| libs | — | n/a | internal refactor |\n\nFindings recorded in TODO.md for this mission.\n' \
  > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: docs, formatter-aligned again"

# The catalogue already exercises the checklist with individual fixtures. Skip the generated
# corpus under SDD_MUTANT, where it would repeat once for every mutant that reaches this point.
if [ -z "${SDD_MUTANT:-}" ]; then
  if generated_docs="$(python3 -B "$ROOT/tests/check-docs-checklist.py" "$SDD" 2>&1)"; then
    printf '%s\n' "$generated_docs"
    pass "generated DOCS checklists let no pending row through"
  elif [ "$?" -eq 77 ]; then
    printf '%s\n' '  skip  generated DOCS checklists (markdown_it unavailable)'
  else
    fail "generated DOCS checklists let no pending row through" "no pending escape and a live control" "$generated_docs"
  fi
fi

# --- the mutation catalogue's stamp -----------------------------------------
#
# Since 4c86712 the catalogue is OPT-IN: TEST_CMD does not run it, and this repo has no CI. That
# left it with no owner, and the bill arrived between PR #12 and PR #13 — a fix rotted the anchor
# of one mutation, every gate ran the fast suite and answered green, and `main` carried a score
# with a live survivor for days, until a human happened to type `sdd health`.
#
# gate_PR does NOT run the catalogue. Holding the working tree for twenty minutes inside a gate is
# precisely what 4c86712 undid, after it made the REVIEW phase unsatisfiable headless. It demands
# the EVIDENCE that the catalogue ran green over THIS content: a stamp `sdd health` writes and
# that nothing else in the kit writes.
#
# EIGHT worlds in the tally, two pairs, a triple and one, and none of them is decoration:
#   SCOPE   (1, 2) the requirement exists only where tests/check-mutation.sh does. World 1 is what
#           keeps every target repo — none of which has that file — behaving exactly as before, and
#           without it worlds 2-6 are all satisfied by a gate that refuses everything.
#   CONTENT (3, 4) the stamp keys on the CONTENT of the measured directories, never on the clock
#           and never on HEAD: the PR phase commits handoff markdown, which would move HEAD and
#           throw away a stamp that is still perfectly valid.
#   MEANING (5, 6, 7) the stamp means the CATALOGUE was green over this content, not that the
#           command ran — and only the catalogue's own verdict takes it away (ADR 0021 §4). A red
#           suite over a key already measured is the skip, red, and the stamp stays; `--full` over
#           a score carrying a survivor removes it. Without them, a `sdd health` that stamped
#           unconditionally satisfies worlds 1-4. World 7b, right after 7, is the other half of
#           "only the verdict takes it away", with an assertion of its own: a green catalogue over
#           the key 7 took away writes it again, because the removal is a verdict and never a lock.
#   WINDOW  (8) the green has to be about the content that is still here. The real catalogue runs
#           for twenty to fifty minutes and the phase that starts it is a phase that commits, so a
#           key read only after the run would stamp whatever the tree happens to be at the end.
# Nine worlds follow the tally, each with an assertion of its own. Seven are about the KEY and the
# place of its stamp, and not about where the demand applies: PARTIAL ROOT (9), RATCHET (10),
# IGNORED (11), DELETED (12), UNREADABLE (13), AGENTS (11b) and A LINKED WORKTREE (14) — the key is
# the tracked content of the five paths minus the backlog ratchet (ADR 0014, increments I3 and I4;
# agents/ since ADR 0015 §1), and its stamp is a file in the git common dir every worktree of the
# clone shares (ADR 0021). The other two: 8b, right after the tally, is the WINDOW inside the skip
# (ADR 0021 §3), and 9b the stop of `sdd run` over a stamp no health can write (#228). Inside the
# tally's run, 1b (the ⛔ rows reach the PR body), 4b (the stamp is not headless) and 7b carry
# assertions of their own as well.
#
# The key is NEVER computed here. A second spelling of that algorithm would agree with the first by
# construction and measure nothing, so world 3 drives the real WRITER instead: a LIVE copy of the
# runner inside the fixture, with a stub suite standing in for the twenty-minute catalogue. Live
# for the same reason check-health.sh copies it live — the copy is what carries the sabotage of
# mut_PR_stamp_blind into the fixture, and a runner frozen into this file would make the mutation
# invisible while the catalogue went on crediting protection that does not exist.
#
# ⚠️ The stub's VERDICT lives outside the measured directories, in a control file under .sdd/logs/,
# and that is the whole reason worlds 5-7 and 8b measure anything. The first version of this block
# flipped the suite to red by REWRITING tests/run-all.sh — which moved the content key at the same
# time, so the answer that followed could not tell what the verdict did from what the new content
# did. The control file changes the answer while every hashed byte stands still: world 6 is a red
# suite over the SAME key (so it is a skip, and the stamp stays), world 7 a survivor over it (so the
# removal is the sole suspect), world 8b a skip whose suite moves the tree. What this block does NOT
# measure since ADR 0021 is the SUITE half of `catalogue_green` — a red suite over a clean score inside
# a catalogue run, which must stamp nothing: world 6 no longer runs the catalogue. That half is held
# by the red half of `skip: only the catalogue's verdict takes a key away …` in check-health.sh, and
# by mut_HEALTH_red_suite_stamps.
i4_bad=0
# Counted and not written in prose — see the note on i3_worlds above.
i4_worlds=0
i4_home="$SDD_STATE_FIX/health-home"; mkdir -p "$i4_home"
# The size the stand-in catalogue below has to have, READ OFF THE RUNNER and never typed here.
# cmd_health no longer takes the score line's word for the catalogue's size: it weighs the `of N`
# against the mut_*() definitions on disk and refuses anything under its own floor, because
# `score: 0 caught, 0 known gap(s), of 0` used to be stamped as green. So a stand-in that merely
# EXISTS is no longer a kit whose catalogue can be certified — worlds 3, 5 and 7 would be asking
# for a stamp the writer is right to withhold, and this assertion would report a stamp property it
# never got to measure. Derived, so a floor that moves in bin/sdd moves this fixture with it.
I4_FLOOR="$(sed -nE 's/^readonly MUTATION_CATALOGUE_FLOOR=([0-9]+)$/\1/p' "$ROOT/bin/sdd")"
[ -n "$I4_FLOOR" ] \
  || fail "SENSOR-BROKEN: the stamp fixture reads the runner's catalogue floor" \
          "a 'readonly MUTATION_CATALOGUE_FLOOR=<n>' line in bin/sdd" "nothing — the stand-in catalogue below would be sized by an empty string"
I4_SCORE_GREEN="score: $I4_FLOOR caught, 0 known gap(s), of $I4_FLOOR"
I4_SCORE_SURVIVOR="score: $(( I4_FLOOR - 1 )) caught, 0 known gap(s), of $I4_FLOOR"

i4_phase() { # i4_phase <world> <expected phase>
  local world="$1" want="$2" got
  i4_worlds=$((i4_worlds + 1))
  got="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
  [ "$got" = "$want" ] && return 0
  printf '         world "%s": expected phase %s, got %s\n' "$world" "$want" "$got" >&2
  i4_bad=$((i4_bad + 1))
}

i4_why() { # i4_why <world> <regex the reason MUST match> <regex it must NOT match>
  local world="$1" want="$2" absent="$3" got
  got="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
  if ! grep -qE "$want" <<< "$got"; then
    printf '         world "%s": reason did not match /%s/ — got: %s\n' "$world" "$want" "$got" >&2
    i4_bad=$((i4_bad + 1))
  fi
  # Herestring, never `printf | grep -q` — see the note on assert_why_absent above.
  if grep -qE "$absent" <<< "$got"; then
    printf '         world "%s": reason still carries /%s/, so the gate stopped before the stamp — got: %s\n' \
      "$world" "$absent" "$got" >&2
    i4_bad=$((i4_bad + 1))
  fi
}

# The WRITER, run for real out of the fixture's own copy. HOME is redirected because
# health_provenance reads the skills of whoever is running the suite, and a sensor whose verdict
# depends on the developer's machine is not a sensor. rc is ignored on purpose: the fixture kit has
# no config/schema.md and no baseline, so `sdd health` legitimately fails several other checks —
# what is under test is the stamp, which the command writes right after the catalogue's verdict.
# The options are handed on: world 7 asks for `--full`, the catalogue over a key already measured,
# and world 7b for the same run again over the key 7 took away.
i4_health() { ( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health "$@" >/dev/null 2>&1 ) || true; }

# WHERE the stamps of <repo> live: one file per key measured green, in the git common directory
# the main checkout and every linked worktree of one clone share (ADR 0021). Spelled here from the
# ADR and never borrowed from bin/sdd, so a writer that moves the place is contradicted by this
# fixture instead of followed by it. Prints NOTHING and returns 1 outside a git checkout, so no
# caller can turn an unanswered question into `rm -rf /sdd-mutation/stamps`.
#
# ⚠️ The one-shot `--path-format=absolute` is the fast path, not the only one. A git older than
# 2.31, where the flag was born (Ubuntu 20.04 ships 2.25), does not refuse it: rev-parse echoes it
# back and exits 0, so the answer is two lines, the flag and then a common dir still relative. That
# answer names no place, and the place is then resolved from git's plain answer, which is relative
# to where git ran: cd into <repo>, then into that answer (`.git` at a root, `../.git` in a
# subdirectory, absolute from a linked worktree), then `pwd -P`. Both cds carry an emptied CDPATH,
# or the environment would pick where they land and echo the path into the capture. Refused on that
# path, each with rc 1 and nothing printed: a git that fails, an empty answer (`cd ""` stays put, so
# the working tree of <repo> would pass for the place), a cd that cannot land, and a resolved path
# that spans two lines, which on that git cannot be told from a leak. So what is printed is always
# ONE absolute path. The first spelling only refused the old answer, and the i4_place guard below
# reported SENSOR-BROKEN on those gits while the writer resolved its stamps right (Codex P2 on PR
# #330). The old-git probe right after that guard holds every refusal and the agreement.
fixture_stamps() { # fixture_stamps <repo>
  local common
  common="$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
  case "$common" in
    /*) ;;
    *)  common="$(git -C "$1" rev-parse --git-common-dir 2>/dev/null)" || return 1
        [ -n "$common" ] || return 1
        common="$(CDPATH='' cd "$1" && CDPATH='' cd "$common" && pwd -P)" || return 1
        case "$common" in *$'\n'*) return 1 ;; esac ;;
  esac
  printf '%s/sdd-mutation/stamps\n' "$common"
}
# Takes every stamp of <repo> away, so what is on disk afterwards was written by the run that follows.
fixture_unstamp() { local d; d="$(fixture_stamps "$1")" || return 0; rm -rf "${d:?}"; }
# Whether <repo> carries any stamp at all. Asked right after fixture_unstamp and one run, so a file
# there can only have been written by that run.
fixture_stamped() { local d; d="$(fixture_stamps "$1")" || return 1; [ -n "$(ls -A "$d" 2>/dev/null)" ]; }
# The question every `absent` half below rests on, asked ONCE before any world reads a stamp (review
# r1 of mission 20261026-health-pula-catalogo, finding #3). fixture_stamped says "not stamped" both
# when the place holds no stamp AND when fixture_stamps could not name the place — a $FIX outside
# git, or a git that gives no answer for it — so the absent halves of worlds 8, 8b, 9, 12 and 13, and
# tree_stamped "$TREE_PLAIN" further down, would pass over a question nobody answered. A git older
# than 2.31 is not one of those: fixture_stamps resolves its answer the old way, and the probe right
# below holds that. The form of the wt_dirty guard of world 14, plus the `ok` half. One git answers
# for every fixture of this file, all of them `git init` checkouts, so the place of $FIX resolving
# is the place of each of them resolving.
i4_place="$(fixture_stamps "$FIX" || true)"
case "$i4_place" in
  /*) pass "stamp: the fixture resolves the git common dir before a world reads a stamp" ;;
  *)  fail "SENSOR-BROKEN: stamp: the fixture resolves the git common dir before a world reads a stamp" \
           "an absolute <git-common-dir>/sdd-mutation/stamps for \$FIX (\$FIX a checkout, and a git that answers)" \
           "'$i4_place' — every absent half below would measure nothing" ;;
esac

# The old-git path of fixture_stamps, measured and not trusted (Codex P2 on PR #330). The guard
# above runs on the suite's own git, so on a 2.31 or later a broken fallback stays green here and
# comes back as SENSOR-BROKEN only on the gits it exists for. A shim stands in for such a git, in
# the form of the pre-2.31 pair in tests/check-autonomy.sh: rev-parse echoes any --path-format=*
# back and hands the rest to the git it found, and I4_OLDGIT_PLAIN makes the PLAIN rev-parse answer
# nothing (mute), fail with an answer on stdout (fail), or name a directory that is not there (gone).
# Every call runs from `/`, so a relative answer resolves only through the cd into <repo>, never
# through this file's cwd, which is $FIX itself.
#
# i4_old prints <rc>:<plain questions the shim heard>:<answer>. The middle field is INTERCEPTION:
# a 1 says the call got past the flagged question and reached the fallback, so no refusal below can
# be the first `|| return 1` answering for a fallback that never ran. `armed` is the FLOOR: the shim
# answers the flagged question in two lines, the flag first, or a modern git answering for it would
# leave every other term measuring nothing. `same` and `sub` are the AGREEMENT with the suite's git,
# at the root of $FIX and in $MDIR, whose answer is `../../../.git`. `nl` is a repo whose path holds
# a newline, `mute`, `fail` and `gone` gits that give no place: each must name no place.
i4_oldgit="$SDD_STATE_FIX/oldgit"; mkdir -p "$i4_oldgit"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$(command -v git)"
  cat <<'SHIM'
is_rp=0; for a in "$@"; do [ "$a" = rev-parse ] && is_rp=1; done
if [ "$is_rp" = 1 ]; then
  [ -z "${I4_OLDGIT_TRACE:-}" ] || printf '%s\n' "$*" >> "$I4_OLDGIT_TRACE"
  keep=(); echoed=()
  for a in "$@"; do case "$a" in --path-format=*) echoed+=("$a") ;; *) keep+=("$a") ;; esac; done
  if [ "${#echoed[@]}" -gt 0 ]; then printf '%s\n' "${echoed[@]}"; exec "$real" "${keep[@]}"; fi
  case "${I4_OLDGIT_PLAIN:-}" in
    mute) exit 0 ;;
    fail) printf '.git\n'; exit 128 ;;
    gone) printf '.git-gone\n'; exit 0 ;;
  esac
fi
exec "$real" "$@"
SHIM
} > "$i4_oldgit/git"
chmod +x "$i4_oldgit/git"
i4_nl="$SDD_STATE_FIX/nl"$'\n'"repo"; git init -q "$i4_nl" >/dev/null 2>&1
# stderr is dropped: `gone` makes the cd of the fallback say why it could not land, and that line
# is the refusal working, not noise to read in the suite's log.
i4_old() { # i4_old <I4_OLDGIT_PLAIN mode, '' for none> <dir>
  local out rc
  : > "$i4_oldgit/trace"
  out="$( cd / && PATH="$i4_oldgit:$PATH" I4_OLDGIT_PLAIN="$1" I4_OLDGIT_TRACE="$i4_oldgit/trace" \
          fixture_stamps "$2" 2>/dev/null )"; rc=$?
  printf '%s:%s:%s' "$rc" "$(grep -c -- 'rev-parse --git-common-dir$' "$i4_oldgit/trace")" "$out"
}
assert_eq "stamp: on a git older than 2.31 the fixture names the SAME place, and no place for a git that gives none" \
  "armed same sub nl mute fail gone" \
  "$( a="$( PATH="$i4_oldgit:$PATH" git -C "$FIX" rev-parse --path-format=absolute --git-common-dir 2>/dev/null )"
      if [ "$(grep -c . <<< "$a")" = 2 ] && [ "$(head -1 <<< "$a")" = --path-format=absolute ]; then t=armed
      else t="unarmed:$a"; fi
      new="$( cd / && fixture_stamps "$FIX" )"
      o="$(i4_old '' "$FIX")";  if [ -n "$new" ] && [ "$o" = "0:1:$new" ]; then s=same; else s="split:$o|$new"; fi
      o="$(i4_old '' "$MDIR")"; if [ -n "$new" ] && [ "$o" = "0:1:$new" ]; then u=sub;  else u="sub:$o|$new"; fi
      o="$(i4_old '' "$i4_nl")"; if [ "$o" = "1:1:" ]; then l="nl"; else l="nl:$o"; fi
      o="$(i4_old mute "$FIX")"; if [ "$o" = "1:1:" ]; then m=mute; else m="mute:$o"; fi
      o="$(i4_old fail "$FIX")"; if [ "$o" = "1:1:" ]; then f=fail; else f="fail:$o"; fi
      o="$(i4_old gone "$FIX")"; if [ "$o" = "1:1:" ]; then g=gone; else g="gone:$o"; fi
      printf '%s %s %s %s %s %s %s' "$t" "$s" "$u" "$l" "$m" "$f" "$g" )"

# What the stub suite will answer next. It is written into .sdd/logs/, which is gitignored AND
# outside the five measured directories — so changing the catalogue's verdict changes not one byte
# of the content key. See the ⚠️ above: that separation is what the assertion rests on.
i4_verdict() { # i4_verdict <exit code> <the score line> [move-the-tree]
  printf '%s\n%s\n%s\n' "$1" "$2" "${3-}" > "$FIX/.sdd/logs/stub-verdict"
}

# The stub suite. Written ONCE, and its bytes never change again: it reads its own verdict from the
# control file above, so tests/ stays fixed across every world below.
#
# The scratch file it can append to lives INSIDE tests/ and is TRACKED — the content key is the
# working-tree content of the tracked files of the five measured paths (ADR 0014, increment I4), so
# an ignored file there would move nothing. World 8 restores it with `git checkout` right after
# the run, so the working tree is clean again and the mission does not fall back to the REVIEW
# gate instead of reaching PR. That combination is the whole of world 8.
#
# The score line is answered ONLY under --with-mutation, the flag that makes the real suite run the
# catalogue (tests/run-all.sh): a skip calls the fast suite, which never prints `score:`, and a stub
# that printed it always let a skip that had come to need the line close its worlds here while every
# real skip went blind (QA-2 of mission 20261026-health-pula-catalogo).
i4_write_suite() {
  cat > "$FIX/tests/run-all.sh" <<EOF
#!/usr/bin/env bash
# Stub for the twenty-minute catalogue. cmd_health reads the score line off this stdout and the
# suite's verdict off this exit code; both come from a control file OUTSIDE the hashed paths.
if [ "\${1:-}" = --with-mutation ]; then sed -n 2p "$FIX/.sdd/logs/stub-verdict"; fi
if [ "\$(sed -n 3p "$FIX/.sdd/logs/stub-verdict")" = move-the-tree ]; then
  printf 'written while the catalogue was running\n' >> "$FIX/tests/scratch.tracked"
fi
exit "\$(sed -n 1p "$FIX/.sdd/logs/stub-verdict")"
EOF
  chmod +x "$FIX/tests/run-all.sh"
}

# gate_PR asks `gh` whether the PR is real, and no test may touch the network.
cat > "$FIX/.stub/gh" <<'STUB'
#!/usr/bin/env bash
# Answers the first question gate_PR asks: `gh pr view <url> --json url,state,headRefOid` — the url,
# the state (OPEN) and the head, which is the fixture's HEAD at the time of the call.
[ "${1:-}" = "pr" ] && [ "${2:-}" = "view" ] || { echo "unexpected gh call: $*" >&2; exit 9; }
printf '%s\nOPEN\n' "${3:-}"
git rev-parse HEAD
STUB
chmod +x "$FIX/.stub/gh"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\n---\n# PR\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: the PR artifact and the gh stub" >/dev/null

# 1. SCOPE — a repo with no catalogue. The gate is exactly the gate it always was, which is the
#    world every target repo lives in.
i4_phase "a repo with no tests/check-mutation.sh closes as it always did" "DONE"

# 1b. ⛔ CARRIED — the ⛔ rows of 45-docs.md reach the human in the PR body or not at all (ADR 0013;
#     codereview of 2026-09-28). gate_DOCS proves each has a proposal on disk; only the publisher's
#     prompt carried it into the PR, so a body without it merged with the rule change unapplied and
#     nothing red. The gh stub now also answers `--json state,body`, from control files under .sdd/logs/
#     (gitignored: writing it moves no tracked byte). Own assertions, outside the i4 tally: that one
#     is named for the stamp.
cp "$MDIR/45-docs.md" "$SDD_STATE_FIX/docs-before-pr.md"
mkdir -p "$FIX/.sdd/logs"
cat > "$FIX/.stub/gh" <<STUB
#!/usr/bin/env bash
# Answers what gate_PR asks: \`--json url,state,headRefOid\` (is the PR real, in which state, at which
# head?) and, when 45-docs.md carries ⛔ rows, \`--json state,body --jq '.state, .body'\` (the state
# line, then the body). The head is the fixture's HEAD at the time of the call, unless pr-head pins
# another; the state is OPEN unless pr-state says otherwise.
[ "\${1:-}" = "pr" ] && [ "\${2:-}" = "view" ] || { echo "unexpected gh call: \$*" >&2; exit 9; }
# Every call is logged, one line each, so the KIT block can count the reads of the body.
printf '%s\\n' "\$*" >> "$FIX/.sdd/logs/gh-calls"
case " \$* " in
  *" --json url,state,headRefOid "*)
    printf '%s\\n' "\${3:-}"
    cat "$FIX/.sdd/logs/pr-state" 2>/dev/null || printf 'OPEN\\n'
    cat "$FIX/.sdd/logs/pr-head" 2>/dev/null || git -C "$FIX" rev-parse HEAD ;;
  *" --json state,body "*)
    [ -e "$FIX/.sdd/logs/pr-body-fails" ] && exit 4
    # pr-body-state answers this call alone: the PR that merged between the two calls.
    cat "$FIX/.sdd/logs/pr-body-state" 2>/dev/null || cat "$FIX/.sdd/logs/pr-state" 2>/dev/null || printf 'OPEN\n'
    cat "$FIX/.sdd/logs/pr-body" 2>/dev/null || true ;;
  *) printf '%s\n' "\${3:-}" ;;
esac
STUB
chmod +x "$FIX/.stub/gh"
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: a ⛔ reaches the PR phase" >/dev/null
printf '## Decisions for a human\n\n- [ ] something else entirely\n' > "$FIX/.sdd/logs/pr-body"
assert_eq "gate_PR refuses a PR whose body does not carry a ⛔ of 45-docs.md" "PR|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'does not carry the ⛔ proposal(s) of 45-docs.md: \.claude/rules/x\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )")"
printf '## Decisions for a human\n\n- [ ] ⛔ `.claude/rules/x.md` — apply before the merge:\n  > append a line\n' > "$FIX/.sdd/logs/pr-body"
assert_phase "gate_PR passes once the body carries every ⛔" "DONE"
cp "$MDIR/45-docs.md" "$SDD_STATE_FIX/docs-before-duplicate.md"
printf '\n%s\n\n%s\n' "$docs_marker" "$docs_marker" >> "$MDIR/45-docs.md"
assert_why "gate_PR also refuses duplicate DOCS checklist markers" "PR" "has multiple sdd:docs-checklist markers"
cp "$SDD_STATE_FIX/docs-before-duplicate.md" "$MDIR/45-docs.md"
# ...and a body gh could not READ is said as such: "does not carry" would describe a body nobody saw.
touch "$FIX/.sdd/logs/pr-body-fails"
assert_eq "gate_PR says it could not read the body, never that the body lacks the ⛔" "PR|1|0" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'could not read the body of PR' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )")|$(grep -c 'does not carry' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )")"
rm -f "$FIX/.sdd/logs/pr-body-fails"
# The name has to sit on a line that carries ⛔ — the template's checklist item. Named only under
# "what changed", the proposal reaches no item the human ticks (review r2 of the codereview fixes).
printf '## What changed\n\n- `.claude/rules/x.md` gets a line\n\n## Decisions for a human\n\n- [ ] ⛔ `.claude/rules/other.md` — apply\n' > "$FIX/.sdd/logs/pr-body"
assert_eq "gate_PR refuses a ⛔ document named only outside a ⛔ line of the body" "PR|1" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$(grep -c 'does not carry the ⛔ proposal(s) of 45-docs.md: \.claude/rules/x\.md' <<< "$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )")"
# A MERGED PR is not read: a body edited after the merge would derive a finished mission back to PR
# and buy a publisher session on it.
printf 'MERGED\n' > "$FIX/.sdd/logs/pr-state"
assert_phase "gate_PR does not re-read the body of a merged PR" "DONE"
# ...and does not even ask for it: the body read below answers MERGED too, so the phase alone cannot
# tell the first call's skip from the second's; the stub's log can.
rm -f "$FIX/.sdd/logs/gh-calls"
( cd "$FIX" && "$SDD" why "$MISSION" PR >/dev/null 2>&1 ) || true
assert_eq "gate_PR asks gh for no body of a merged PR" "0" \
  "$(grep -c 'state,body' "$FIX/.sdd/logs/gh-calls" 2>/dev/null || true)"
rm -f "$FIX/.sdd/logs/pr-state"
# The PR merged BETWEEN the two calls (CodeRabbit 4654284464 on PR #458): the first answers OPEN, the
# body read answers MERGED. A finished mission, so the ⛔ the body lacks refuses nothing; the state
# line is no body text either.
printf 'MERGED\n' > "$FIX/.sdd/logs/pr-body-state"
prbm_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
prbm_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
rm -f "$FIX/.sdd/logs/pr-body-state"
assert_eq "gate_PR skips the blocked-row and kit checks when the body read says the PR merged after the first call" \
  "DONE|0" "$prbm_phase|$(grep -c 'does not carry' <<< "$prbm_why")"
cp "$SDD_STATE_FIX/docs-before-pr.md" "$MDIR/45-docs.md"
rm -f "$FIX/.sdd/logs/pr-body"
git add -A && git commit -qm "chore: docs without a ⛔ again" >/dev/null

# 1d. HEAD — the PR has to carry what the mission closed (ADR 0024, decisions 1 and 2; items 1 and 2
#     of 20261121-l3-gates-do-fim-da-linha). gate_PR reads the head of the PR in the same gh call that
#     confirms it, and compares it with mission_tip; and a verified_head: in 50-pr.md is the sha the
#     publisher ran step 2 on, which the head has to carry with nothing but the mission folder after it.
PRH_HEAD="$(git rev-parse HEAD)"
PRH_OLD="$(git rev-parse HEAD~1)"
printf '%s\n' "$PRH_OLD" > "$FIX/.sdd/logs/pr-head"
prh_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
prh_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
rm -f "$FIX/.sdd/logs/pr-head"
if [ "$prh_phase" = PR ] && grep -qF "is at ${PRH_OLD:0:7}, and the mission is at ${PRH_HEAD:0:7}" <<< "$prh_why" \
   && grep -qF "git push" <<< "$prh_why"; then
  pass "gate_PR refuses a pull request whose head is not the head of the mission, and names both"
else fail "gate_PR refuses a pull request whose head is not the head of the mission, and names both" \
  "PR, 'is at ${PRH_OLD:0:7}, and the mission is at ${PRH_HEAD:0:7}', 'git push'" "$prh_phase — $prh_why"; fi
# verified_head: before a commit of code, refused naming the path; after it, with only the mission
# folder committed since, passed — the differential pair, so neither half passes by the regime.
cp "$MDIR/50-pr.md" "$SDD_STATE_FIX/50-pr-before-verified.md"
PRV_BEFORE="$(git rev-parse HEAD)"
printf 'code committed after the checks\n' > "$FIX/later-code.txt"
git add -A && git commit -qm "feat: code after the checks of step 2" >/dev/null
PRV_AFTER="$(git rev-parse HEAD)"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\nverified_head: %s\n---\n# PR\n' "$PRV_BEFORE" > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md verified before the code" >/dev/null
prv_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
prv_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\nverified_head: %s\n---\n# PR\n' "$PRV_AFTER" > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md verified after the code" >/dev/null
prv_phase2="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
# The same world named `/<mission>`, which the CLI accepts and keeps literal (CodeRabbit 4654284463
# on PR #458): the prefix of the mission folder carried `//`, git prints single slashes, and the
# commit of 50-pr.md read as outside the folder.
prv_phase_ls="$( cd "$FIX" && "$SDD" phase "/$MISSION" 2>&1 )"
prv_why_ls="$( cd "$FIX" && "$SDD" why "/$MISSION" PR 2>&1 )"
assert_eq "gate_PR admits a later commit in the mission folder when the mission is named with a leading slash" \
  "DONE" "$prv_phase_ls$( [ "$prv_phase_ls" = DONE ] || printf ' — %s' "$prv_why_ls" )"
# A ref that moves is no verified_head (CodeRabbit 4654284456 on PR #458): `HEAD` resolves to the
# head itself, the range from the head to the head is empty, and later-code.txt — committed after
# PRV_BEFORE, the checks' real sha — passed. Refused by name, as review_head_ok refuses a
# reviewed_head: that is no hex sha.
cp "$MDIR/50-pr.md" "$SDD_STATE_FIX/50-pr-verified-after.md"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\nverified_head: HEAD\n---\n# PR\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md names a ref as verified_head" >/dev/null
prv_ref_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
prv_ref_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
assert_eq "gate_PR refuses a verified_head that is a ref and not a sha" "PR|1" \
  "$prv_ref_phase|$(grep -c "verified_head 'HEAD', which is no commit sha" <<< "$prv_ref_why")"
# A tracked file MOVED into the mission folder after the checks (CodeRabbit 4654284461 on PR #458):
# with rename detection the diff listed only the destination, inside the folder, and the path the
# file left outside it went unread. Same commit as the record, the shape a publisher lap would take.
PRV_MV="$(git rev-parse HEAD)"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\nverified_head: %s\n---\n# PR\n' "$PRV_MV" > "$MDIR/50-pr.md"
git mv "$FIX/later-code.txt" "$MDIR/later-code.txt"
git add -A && git commit -qm "chore: later-code.txt moved into the mission folder after the checks" >/dev/null
prv_mv_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
prv_mv_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
git mv "$MDIR/later-code.txt" "$FIX/later-code.txt"
cp "$SDD_STATE_FIX/50-pr-verified-after.md" "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: later-code.txt back at the root, 50-pr.md verified after the code" >/dev/null
assert_eq "gate_PR reads the path a file left when it moved into the mission folder after verified_head" "PR|1" \
  "$prv_mv_phase|$(grep -c "50-pr.md: later-code.txt changed between verified_head ${PRV_MV:0:7} and the head" <<< "$prv_mv_why")"
# The same world with HANDOFF_DIR written with a trailing slash (finding #2 of r1): the prefix of the
# mission folder carried `//`, the commit of 50-pr.md read as outside it, and the publisher rewrote
# verified_head on every lap.
sed -i 's|^HANDOFF_DIR="docs/handoffs"$|HANDOFF_DIR="docs/handoffs/"|' "$FIX/.sdd/config.sh"
prv_slash_cfg="$(grep -c '^HANDOFF_DIR="docs/handoffs/"$' "$FIX/.sdd/config.sh" || true)"
prv_phase3="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
prv_why3="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
sed -i 's|^HANDOFF_DIR="docs/handoffs/"$|HANDOFF_DIR="docs/handoffs"|' "$FIX/.sdd/config.sh"
cp "$SDD_STATE_FIX/50-pr-before-verified.md" "$MDIR/50-pr.md"
rm -f "$FIX/later-code.txt"
git add -A && git commit -qm "chore: 50-pr.md without verified_head again" >/dev/null
if [ "$prv_phase" = PR ] && grep -qF "later-code.txt changed between verified_head ${PRV_BEFORE:0:7} and the head" <<< "$prv_why" \
   && grep -qF '50-pr.md' <<< "$prv_why" && [ "$prv_phase2" = DONE ]; then
  pass "gate_PR refuses a verified_head that does not cover the head, and passes when only the mission folder changed after it"
else fail "gate_PR refuses a verified_head that does not cover the head, and passes when only the mission folder changed after it" \
  "PR naming later-code.txt and ${PRV_BEFORE:0:7}, then DONE" "$prv_phase — $prv_why — then $prv_phase2"; fi
assert_eq "gate_PR admits a later commit in the mission folder when HANDOFF_DIR ends in a slash" \
  "1|DONE" "$prv_slash_cfg|$prv_phase3$( [ "$prv_phase3" = DONE ] || printf ' — %s' "$prv_why3" )"
# No verified_head passes (the records older than the key); a MERGED PR is not compared at all.
prn_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf 'MERGED\n' > "$FIX/.sdd/logs/pr-state"
printf '%s\n' "$PRH_OLD" > "$FIX/.sdd/logs/pr-head"
prm_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
rm -f "$FIX/.sdd/logs/pr-state" "$FIX/.sdd/logs/pr-head"
assert_eq "gate_PR passes a 50-pr.md with no verified_head, and does not read the head of a merged pull request" \
  "DONE|DONE" "$prn_phase|$prm_phase"
# A head gh answered with no readable state and sha is its own refusal: "is at" would be a sentence
# about a head nobody read.
printf 'garbage\n' > "$FIX/.sdd/logs/pr-state"
printf 'not-a-sha\n' > "$FIX/.sdd/logs/pr-head"
pru_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
pru_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
rm -f "$FIX/.sdd/logs/pr-state" "$FIX/.sdd/logs/pr-head"
assert_eq "gate_PR says it could not read the head, never that the head differs" "PR|1|0" \
  "$pru_phase|$(grep -c 'could not read the head of PR' <<< "$pru_why")|$(grep -c 'is at' <<< "$pru_why")"

# Follow the QA hat's recovery command in a copy of the live PR fixture.
refuted_qa_recovery() (
  local recovery mission_dir artifact archive base_blob archive_blob blocked reopened boot after_qa
  local outcome absent_why full_text body truncated whole review
  recovery="$(mktemp -d "$SDD_STATE_FIX/refuted-qa-XXXXXX")" || return 1
  cp -a -- "$FIX/." "$recovery/" || return 1
  python3 -I - "$recovery/.stub/gh" "$FIX" "$recovery" <<'PY' || return 1
from pathlib import Path
import sys

stub = Path(sys.argv[1])
stub.write_text(stub.read_text().replace(*sys.argv[2:]))
PY
  cd -- "$recovery" || return 1
  export PATH="$recovery/.stub:$PATH"
  mission_dir="docs/handoffs/$MISSION"
  artifact="$mission_dir/30-handoff-qa.md"
  local qa_prompt="$ROOT/agents/sdd-qa.md"
  local expected
  expected="$(printf '%s\n' '- kit: preserve the whole finding' \
    '  The first continuation identifies the failure.' \
    '  The second continuation explains the recovery.')"
  cp -- "$artifact" .sdd/logs/refuted-qa-before.md || return 1
  cp -- .sdd/config.sh .sdd/logs/refuted-config-before.sh || return 1
  printf '\nE2E_CMD=true\nQA_DOCS_PATH=".sdd/refuted-qa"\n' >> .sdd/config.sh
  sed -i '2i qa: skipped' "$mission_dir/00-missao.md" || return 1
  {
    printf -- '---\nfase: QA\nstatus: blocked\n---\n\n# Blocked QA\n\n'
    printf '## TL;DR\nA stale refutation appears only in the archive.\n\n'
    printf '%s\n\n' "$expected"
    printf '%s\n' '- A separate finding about the target stays in the same archive.'
  } > "$artifact"
  git add -- "$mission_dir/00-missao.md" "$artifact" && git commit -qm "test: refuted QA has a tracked finding" || return 1
  base_blob="$(git rev-parse "HEAD:$artifact")" || return 1
  blocked="$("$SDD" why "$MISSION" QA 2>&1 || true)"
  archive="$mission_dir/29-qa-refutada-$(git rev-parse HEAD).md"
  local recipe expected_recipe
  recipe="$(awk '
    /^When the plan declares / { section=1 }
    section && /^Under the declaration / { exit }
    section && /^   ```bash$/ { capture=1; next }
    capture && /^   ```$/ { exit }
    capture { sub(/^   /, ""); print }
  ' "$qa_prompt")"
  expected_recipe='sha=$(git rev-parse HEAD) &&
  archive="29-qa-refutada-$sha.md" &&
  test ! -e "$archive" && test ! -L "$archive" &&
  git mv -- 30-handoff-qa.md "$archive"'
  if [ "$recipe" = "$expected_recipe" ]; then
    [ ! -e "$archive" ] && [ ! -L "$archive" ] && git mv -- "$artifact" "$archive" || return 1
  elif [ -z "$recipe" ] && grep -qF 'delete this handoff' "$qa_prompt" \
       && grep -qF 'git rm docs/handoffs/<mission>/30-handoff-qa.md' "$qa_prompt"; then
    git rm -q -- "$artifact" || return 1
  else
    printf 'unknown QA recovery recipe\n'
    return 1
  fi
  sed -i '/^qa: skipped$/d' "$mission_dir/00-missao.md" || return 1
  git add -- "$mission_dir/00-missao.md" && git commit -qm "test: apply the QA recovery recipe" || return 1
  archive_blob="$(git rev-parse --verify "HEAD:$archive" 2>/dev/null || true)"
  reopened="$("$SDD" phase "$MISSION" 2>&1)"
  local why
  why="$("$SDD" why "$MISSION" QA 2>&1 || true)"
  boot="$("$SDD" run "$MISSION" --dry-run --phase QA 2>&1)"
  cp -- .sdd/logs/refuted-config-before.sh .sdd/config.sh || return 1

  local context
  mkdir -p .sdd/logs/refuted-later-handoffs || return 1
  for review in "$mission_dir"/40-review-r*.md "$mission_dir/45-docs.md" "$mission_dir/50-pr.md"; do
    [ -f "$review" ] && mv -- "$review" .sdd/logs/refuted-later-handoffs/ || return 1
  done
  context="$("$SDD" boot "$MISSION" QA 2>&1)"
  cp -- .sdd/logs/refuted-qa-before.md "$artifact" || return 1
  git add -- "$artifact" && git commit -qm "test: a fresh QA proves the fixture" || return 1
  after_qa="$("$SDD" phase "$MISSION" 2>&1)"
  mv -- .sdd/logs/refuted-later-handoffs/*.md "$mission_dir/" || return 1

  printf '# Pull request\n' > .sdd/logs/pr-body
  outcome="$("$SDD" phase "$MISSION" 2>&1)"
  absent_why="$("$SDD" why "$MISSION" PR 2>&1 || true)"
  if [ -f "$archive" ]; then
    full_text="$(awk '/^- kit:/{inside=1} inside && /^$/{exit} inside{print}' "$archive")"
    printf '# Pull request\n\n%s\n' "$full_text" > .sdd/logs/pr-body
    body="$(gh pr view https://github.com/fixture/repo/pull/1 --json state,body | sed '1d')"
    whole="$("$SDD" phase "$MISSION" 2>&1)"
    printf '# Pull request\n\n%s\n' "$(sed '$d' <<< "$full_text")" > .sdd/logs/pr-body
    truncated="$("$SDD" phase "$MISSION" 2>&1)"
    local truncated_text
    truncated_text="$(gh pr view https://github.com/fixture/repo/pull/1 --json state,body | sed '1d')"
    if grep -qF '30-handoff-qa.md has status: blocked' <<< "$blocked" &&
       [ "$archive_blob" = "$base_blob" ] && [ "$reopened" = QA ] &&
       grep -qF 'missing 30-handoff-qa.md' <<< "$why" &&
       grep -qF 'QA:plan' <<< "$boot" &&
       grep -qF 'From 20-handoff-exec.md' <<< "$context" &&
       ! grep -qF 'A stale refutation appears only in the archive.' <<< "$context" &&
       [ "$after_qa" = REVIEW ] &&
       [ "$outcome" = PR ] && grep -qF 'carries 0 of the 1 kit: line(s)' <<< "$absent_why" &&
       [ "$body" = "$(printf '# Pull request\n\n%s' "$expected")" ] && [ "$whole" = DONE ] &&
       [ "$truncated" = DONE ] && [ "$truncated_text" != "$body" ]; then
      printf 'reopened with the whole item\n'
      return 0
    fi
  fi
  printf 'archive=%s; QA=%s; QA reason=%s; QA after replacement=%s; PR without item=%s; PR reason=%s\n' \
    "${archive_blob:-missing}" "$reopened" "$why" "$after_qa" "$outcome" "$absent_why"
)
refuted_qa_result="$(refuted_qa_recovery)"
assert_eq "refuted QA reopens and its archived kit item reaches the PR whole" \
  "reopened with the whole item" "$refuted_qa_result"


# 1e. KIT — every `- kit:` line of the handoffs travels in the PR body (item 8 of
#     20261121-l3-gates-do-fim-da-linha): a finding about the kit born in a target repo reaches the
#     human there, or is lost. Two real lines in 20-handoff-exec.md, one more inside a fence and one
#     inside a quote, which do not count: if they did, the gate would ask for 4.
cp "$MDIR/20-handoff-exec.md" "$SDD_STATE_FIX/exec-before-kit.md"
printf '\n## Achados fora de escopo\n\n- kit: the first finding about the kit\n  - kit: the second one, nested\n\n```md\n- kit: an example inside a fence\n```\n\n> - kit: an example inside a quote\n' >> "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: the handoff carries two kit lines" >/dev/null
printf '## Out of scope\n\n- kit: the first finding about the kit\n' > "$FIX/.sdd/logs/pr-body"
pk1_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
pk1_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf '## Out of scope\n\n- kit: the first finding about the kit\n- [ ] kit: the second one, nested\n' > "$FIX/.sdd/logs/pr-body"
pk2_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
if [ "$pk1_phase" = PR ] && grep -qF 'carries 1 of the 2 kit: line(s) of the handoffs' <<< "$pk1_why" \
   && grep -qF 'gh api -X PATCH' <<< "$pk1_why" && [ "$pk2_phase" = DONE ]; then
  pass "gate_PR refuses a body with fewer kit lines than the handoffs of the mission, and counts none in a quote or a fence"
else fail "gate_PR refuses a body with fewer kit lines than the handoffs of the mission, and counts none in a quote or a fence" \
  "PR, 'carries 1 of the 2 kit: line(s) of the handoffs', then DONE" "$pk1_phase — $pk1_why — then $pk2_phase"; fi
# The body is counted by the same fence rule (CodeRabbit 4654284466 on PR #458): one real line and a
# `- kit:` example inside a code block of the body pay for one finding, not two.
printf '## Out of scope\n\n- kit: the first finding about the kit\n\n```md\n- kit: an example inside a fence\n```\n' > "$FIX/.sdd/logs/pr-body"
pkf_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
pkf_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
assert_eq "gate_PR counts no kit line inside a fence of the PR body" "PR|1" \
  "$pkf_phase|$(grep -c 'carries 1 of the 2 kit: line(s) of the handoffs' <<< "$pkf_why")"
# ONE read of the body for the ⛔ rows and the kit lines together, and none without either: the
# differential pair, counted on the gh stub's log.
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| rules | `.claude/rules/x.md` | ⛔ | refused |\n\n## Proposed text\n<!-- sdd:proposed -->\n\nIn `.claude/rules/x.md`, append a line.\n' > "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: a ⛔ beside the kit lines" >/dev/null
printf -- '- [ ] ⛔ `.claude/rules/x.md` — apply\n- kit: the first finding about the kit\n- kit: the second one, nested\n' > "$FIX/.sdd/logs/pr-body"
rm -f "$FIX/.sdd/logs/gh-calls"
( cd "$FIX" && "$SDD" why "$MISSION" PR >/dev/null 2>&1 ) || true
pkb_both="$(grep -c 'state,body' "$FIX/.sdd/logs/gh-calls" 2>/dev/null || true)"
cp "$SDD_STATE_FIX/docs-before-pr.md" "$MDIR/45-docs.md"
git add -A && git commit -qm "chore: the kit lines alone" >/dev/null
rm -f "$FIX/.sdd/logs/gh-calls"
( cd "$FIX" && "$SDD" why "$MISSION" PR >/dev/null 2>&1 ) || true
pkb_kit="$(grep -c 'state,body' "$FIX/.sdd/logs/gh-calls" 2>/dev/null || true)"
cp "$SDD_STATE_FIX/exec-before-kit.md" "$MDIR/20-handoff-exec.md"
rm -f "$FIX/.sdd/logs/pr-body"
git add -A && git commit -qm "chore: no ⛔ and no kit lines again" >/dev/null
rm -f "$FIX/.sdd/logs/gh-calls"
( cd "$FIX" && "$SDD" why "$MISSION" PR >/dev/null 2>&1 ) || true
pkn_none="$(grep -c 'state,body' "$FIX/.sdd/logs/gh-calls" 2>/dev/null || true)"
pkn_view="$(grep -c 'url,state,headRefOid' "$FIX/.sdd/logs/gh-calls" 2>/dev/null || true)"
assert_eq "gate_PR reads the body once for the blocked rows and the kit lines, and not at all without either" \
  "1|1|0|1" "${pkb_both:-0}|${pkb_kit:-0}|${pkn_none:-0}|${pkn_view:-0}"

# 1c. BLOCKED — a 50-pr.md that declares `status: blocked` (the publisher stopped on a conflict with
#     the base) arms the marker cmd_run stops on, BEFORE the pr_url is read: a blocked 50-pr.md has
#     no PR, and refusing it for the missing pr_url bought a second publisher session (item 6 of
#     20261121-l3-gates-do-fim-da-linha). The reason names the way out — a merge of the base, never
#     a rebase (item 7). check-autonomy.sh proves the marker stops the line; this proves the reason.
cp "$MDIR/50-pr.md" "$SDD_STATE_FIX/50-pr-before-blocked.md"
printf -- '---\nfase: PR\nstatus: blocked\n---\n# PR\n\nconflict with the base\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md declares blocked" >/dev/null
pb_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
pb_phase="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
cp "$SDD_STATE_FIX/50-pr-before-blocked.md" "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md is done again" >/dev/null
if [ "$pb_phase" = PR ] && grep -qF '50-pr.md has status: blocked' <<< "$pb_why" \
   && grep -qF "git merge origin/main" <<< "$pb_why" && grep -qF 'never rebase' <<< "$pb_why" \
   && ! grep -qF 'pr_url' <<< "$pb_why"; then
  pass "gate_PR arms the blocked marker on a 50-pr.md that declares status blocked, and names the merge of the base"
else fail "gate_PR arms the blocked marker on a 50-pr.md that declares status blocked, and names the merge of the base" \
  "PR, '50-pr.md has status: blocked', 'git merge origin/main', 'never rebase', no pr_url" "$pb_phase — $pb_why"; fi
assert_phase "and with status done again the PR closes as before" "DONE"

# 2. SCOPE — the catalogue is here and nothing on disk says it ever ran green. Demanding the
#    ABSENCE of the earlier requirements' markers is what proves the gate reached the stamp
#    instead of arriving at the same refusal by the 50-pr.md road.
mkdir -p "$FIX/tests"
{
  cat <<'CAT'
#!/usr/bin/env bash
# Stand-in for the kit's mutation catalogue. Its EXISTENCE is what gate_PR scopes on — the artifact,
# chosen over the identity of the repository because the stamp describes a catalogue, wherever one
# is.
#
# The mut_*() lines below are the second thing read of this file, and by the OTHER end of the
# mechanism: cmd_health counts them to decide whether the score line it was handed describes a
# catalogue that could have measured anything. They are generated, one per unit of the runner's own
# floor, so this file stays a coherent kit rather than a catalogue claiming a size nothing backs.
CAT
  i4_n=0
  while [ "$i4_n" -lt "${I4_FLOOR:-0}" ]; do
    printf 'mut_FIXTURE_%d() { :; }\n' "$i4_n"
    i4_n=$(( i4_n + 1 ))
  done
  printf 'exit 0\n'
} > "$FIX/tests/check-mutation.sh"
chmod +x "$FIX/tests/check-mutation.sh"
git add -A && git commit -qm "chore: the repo grows a mutation catalogue" >/dev/null
i4_phase "the catalogue is here and nothing says it ran green" "PR"
i4_why   "no stamp at all" "sdd health" "50-pr\.md|does not confirm"

# 3. CONTENT — the writer runs. From here on the fixture is also a small kit: bin/sdd live, plus a
#    stub suite, which is all cmd_health needs to reach its verdict on the catalogue.
mkdir -p "$FIX/bin" "$FIX/.sdd/logs"
cp "$ROOT/bin/sdd" "$FIX/bin/sdd"
cp "$ROOT/bin/sdd-coordination.py" "$FIX/bin/sdd-coordination.py"
i4_write_suite
# All FIVE measured paths, each holding a file: mutation_stamp_key refuses a root missing any one of
# them (ADR 0014, increment I3; agents/ since ADR 0015 §1), so a fixture with only bin/ and tests/
# would never be stamped and every world below would be measuring that refusal instead of what it
# names. A file in each, and not an empty directory, because git does not track an empty directory.
mkdir -p "$FIX/templates" "$FIX/config" "$FIX/agents"
printf 'fixture template\n' > "$FIX/templates/fixture.md"
printf 'fixture config\n' > "$FIX/config/fixture.conf"
printf -- '---\nname: fixture-hat\n---\n# A hat\n' > "$FIX/agents/fixture-hat.md"
printf 'scratch\n' > "$FIX/tests/scratch.tracked"
git add -A && git commit -qm "chore: a kit inside the fixture, so the writer can run" >/dev/null
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
i4_phase "sdd health over a green catalogue stamps this content" "DONE"

# 3b. CONTENT, the other direction — HEAD moves and the measured content does not. This is the half
#     the block's header CLAIMED and no world measured: keying on `git rev-parse HEAD` would throw
#     the stamp away on the very commit the PR phase makes on its way to this gate, costing a second
#     twenty-to-fifty-minute run per mission for markdown no mutant reads. Measured while this world
#     was missing: with mutation_stamp_key rewritten to hash HEAD, worlds 1-7 all stayed GREEN and
#     only world 8 went red — and world 8's own sentence blames "a tree that moved DURING the run",
#     so the one world that noticed misnamed the cause. Claimed-and-unmeasured is the whole subject
#     of this mission; a sensor is allowed to say only what it tests.
printf '\n<!-- handoff prose: the PR phase commits markdown on its way to this gate -->\n' >> "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: HEAD moves, and not one measured byte with it" >/dev/null
i4_phase "a commit outside the measured directories leaves the stamp standing" "DONE"

# 4. CONTENT — one line into a measured directory and the stamp no longer describes what is here.
#    A stamp keyed on the clock, on HEAD or on nothing at all would still be accepted.
printf '\n# one more line, so the measured content is not the content that was stamped\n' \
  >> "$FIX/tests/check-mutation.sh"
git add -A && git commit -qm "chore: the catalogue changes after the stamp" >/dev/null
i4_phase "a stamped repo whose tests/ moved is unstamped again" "PR"
i4_why   "stale stamp" "sdd health" "50-pr\.md|does not confirm"

# 4b. THE STAMP IS NOT HEADLESS (#142, #198; ADR 0015 §1). The PR is open, every other requirement
#     is met and only the stamp is stale: `sdd run` stops with rc 2 and opens NO session — the
#     claude stub counts them —, naming the command and the order. Differential, so neither half
#     can pass by accident: with 50-pr.md carrying no pr_url the stamp is NOT the only refusal, and
#     the same run must buy the publisher's session and say nothing about the stamp. Own assertions,
#     outside the i4 tally, which is named for the scope of the demand.
stamp_s0="$(stub_sessions)"
stamp_out="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; stamp_rc=$?
stamp_s1="$(stub_sessions)"
assert_eq "run stops at the stamp: rc 2, no session, the stop names './bin/sdd health'" "2|0|1|1" \
  "$stamp_rc|$(( stamp_s1 - stamp_s0 ))|$(grep -c 'the stamp is not headless' <<< "$stamp_out")|$(grep -c "run './bin/sdd health' once" <<< "$stamp_out")"
# Kept for world 9b, which compares the remedy of an impossible stamp against THIS stale one.
stale_stop_out="$stamp_out"
# #227: forced from the CLI, the same stop writes no `- intervention:` note — the lap opens no
# session, and a note there was an intervention `sdd autonomy --by-mission` counted in a run that did
# nothing. Counts: rc · sessions bought · the stop · notes gained in the mission directory.
pr_notes() { grep -Rhc '^- intervention:' "$MDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}'; }
stamp_n0="$(pr_notes)"; stamp_s0="$(stub_sessions)"
stamp_out="$( cd "$FIX" && "$SDD" run --phase PR "$MISSION" 2>&1 )"; stamp_rc=$?
stamp_s1="$(stub_sessions)"
assert_eq "run --phase PR stops at the stamp and writes no intervention note" "2|0|1|+0" \
  "$stamp_rc|$(( stamp_s1 - stamp_s0 ))|$(grep -c 'the stamp is not headless' <<< "$stamp_out")|+$(( $(pr_notes) - stamp_n0 ))"
# The projection stops where the run would — the stop sits above the dry-run branch, like PLAN's.
stamp_s0="$(stub_sessions)"
stamp_out="$( cd "$FIX" && "$SDD" run --dry-run "$MISSION" 2>&1 )"; stamp_rc=$?
stamp_s1="$(stub_sessions)"
assert_eq "run stops at the stamp under --dry-run too: rc 2, no session" "2|0|1" \
  "$stamp_rc|$(( stamp_s1 - stamp_s0 ))|$(grep -c 'the stamp is not headless' <<< "$stamp_out")"
cp "$MDIR/50-pr.md" "$SDD_STATE_FIX/50-pr-before-stamp-stop.md"
printf -- '---\nfase: PR\n---\n# PR\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md loses its pr_url" >/dev/null
stamp_s0="$(stub_sessions)"
stamp_out="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; stamp_rc=$?
stamp_s1="$(stub_sessions)"
assert_eq "run stops at the stamp only when the stamp is the only refusal" "yes|0" \
  "$( [ "$stamp_s1" -gt "$stamp_s0" ] && echo yes || echo no )|$(grep -c 'the stamp is not headless' <<< "$stamp_out")"
cp "$SDD_STATE_FIX/50-pr-before-stamp-stop.md" "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: 50-pr.md gets its pr_url back" >/dev/null

# 5. MEANING — stamp the new content, so world 6 has a key to skip over and world 7 one to take away.
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
i4_phase "health over the new content stamps it in turn" "DONE"

# 6. MEANING — the SUITE comes back red, over content that did not move by a single byte. The key
#    is in the set, so health skips the catalogue, runs the fast suite, goes red — and the stamp
#    stays (ADR 0021 §4). With the key equal the red comes from outside it (TODO.md, docs/) or from
#    the machine, gate_REVIEW already refuses a red TEST_CMD before gate_PR is read, and one red
#    in one worktree may not cost every checkout of the same content the catalogue again.
i4_verdict 1 "$I4_SCORE_GREEN"; i4_health
i4_phase "a red suite over a measured key leaves the stamp standing — only the catalogue's verdict takes it away" "DONE"

# 7. MEANING — and the verdict that DOES take it away. `--full` runs the catalogue over the key
#    world 6 left standing, the suite is green and the score carries a live survivor: `103 caught …
#    of 104` is not a hypothesis, it is what this repo's base branch carried for days. The removal
#    is the catalogue's own answer about this content, which is why it is the one that counts.
#    The place is listed first, for world 7b: the key this run takes away is the name that leaves it.
restamp_dir="$(fixture_stamps "$FIX" || true)"
restamp_before="$(ls -A "$restamp_dir" 2>/dev/null || true)"
i4_verdict 0 "$I4_SCORE_SURVIVOR"; i4_health --full
i4_phase "a score with a live survivor takes the stamp away" "PR"

# 7b. MEANING — the removal is a verdict and never a lock (review r1 of mission
#     20261026-health-pula-catalogo, finding #4). The catalogue measures the same content green
#     again — the survivor's test fixed elsewhere, or the score found wrong — and the key world 7
#     took away is written back. A writer that refused a key once removed, by a tombstone or by a
#     stamp file it no longer overwrites, would shut gate_PR on that content in every checkout of
#     the clone for good, and worlds 1-7 would all stay green over it. Read off the stamp itself and
#     never off the phase: the key is the one name world 7's run took out of the place, and it has
#     to be there again with itself on its first line, which is what mutation_stamp_valid compares.
#     Own assertion, outside the i4 tally. Counts: keys world 7 took away · first line of that file.
restamp_key="$(grep -vxF -e "$(ls -A "$restamp_dir" 2>/dev/null)" <<< "$restamp_before" || true)"
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health --full
assert_eq "stamp: a green catalogue after a removal stamps the key again" "1|$restamp_key" \
  "$(grep -c . <<< "$restamp_key")|$(head -n 1 -- "$restamp_dir/$restamp_key" 2>/dev/null)"

# 8. WINDOW — the catalogue is green AND the measured tree moves while it runs. The real run takes
#    twenty to fifty minutes, and the phase that types `sdd health` is the phase that also commits,
#    so this is the widest window in the kit for a tree to shift under a measurement. A key read
#    only AFTER the run would describe exactly what is on disk when the command ends, so the stamp
#    would fit, the gate would open, and the green would belong to content that was never measured.
#    ⚠️ The PHASE alone no longer distinguishes, and that is measured: the scratch file is tracked
#    and restored before the gate (ADR 0014, increment I4), so a stamp written over the MOVED key
#    stops matching the moment the restore puts the key back, and the gate answers PR whether the
#    refusal ran or not — mut_HEALTH_stamp_window_blind survived the catalogue (531 of 532). So the
#    property is read where it lives, BEFORE the restore: no stamp file on disk, and health saying
#    why. The stamps are taken away first — world 7b has just written one back —, so their absence
#    is this run's answer and never a leftover of the worlds before it.
fixture_unstamp "$FIX"
i4_verdict 0 "$I4_SCORE_GREEN" move-the-tree
window_health="$( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health 2>&1 )" || true
window_stamp=absent; fixture_stamped "$FIX" && window_stamp=written
window_said="$(grep -c 'the measured tree moved WHILE the catalogue was running' <<< "$window_health" || true)"
i4_worlds=$((i4_worlds + 1))
if [ "$window_stamp|$window_said" != "absent|1" ]; then
  printf '         world "a tree that moved DURING the run is refused by health itself": expected absent|1 (stamp|refusal named), got %s|%s\n' \
    "$window_stamp" "$window_said" >&2
  i4_bad=$((i4_bad + 1))
fi
git -C "$FIX" checkout -- tests/scratch.tracked
i4_phase "a tree that moved DURING the run is not stamped by the green it did not take part in" "PR"

if [ "$i4_bad" -eq 0 ]; then
  pass "gate_PR: the mutation stamp is demanded only where the catalogue lives"
else
  fail "gate_PR: the mutation stamp is demanded only where the catalogue lives" \
       "the $i4_worlds worlds above agreeing" "$i4_bad disagreement(s), listed above"
fi

# 8b. WINDOW, inside the skip (ADR 0021 §3: the skip refuses the window too). The key is stamped, so
#     health skips the catalogue, and the tree moves while the FAST suite runs: health has to say so,
#     keep the key it skipped over — a skip is no verdict of the catalogue — and stamp nothing for the
#     moved content. World 8 cannot see this: it takes every stamp away first, so its run is a
#     catalogue run. Own assertion, outside the i4 tally. Counts: the window named for the suite ·
#     the key skipped over still stamped · stamps other than it.
fixture_unstamp "$FIX"
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
skipwin_dir="$(fixture_stamps "$FIX" || true)"
skipwin_key="$(ls -A "$skipwin_dir" 2>/dev/null || true)"
i4_verdict 0 "$I4_SCORE_GREEN" move-the-tree
skipwin_health="$( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health 2>&1 )" || true
skipwin_kept=gone; [ -n "$skipwin_key" ] && [ -f "$skipwin_dir/$skipwin_key" ] && skipwin_kept=kept
skipwin_other="$(find "$skipwin_dir" -mindepth 1 -maxdepth 1 ! -name "${skipwin_key:-}" 2>/dev/null | grep -c . || true)"
git -C "$FIX" checkout -- tests/scratch.tracked
i4_verdict 0 "$I4_SCORE_GREEN"
assert_eq "stamp: a tree that moved while the suite of a skip ran is refused by name, and the key it skipped over stays the only stamp" \
  "1|kept|0" \
  "$(grep -c 'the measured tree moved WHILE the suite was running' <<< "$skipwin_health" || true)|$skipwin_kept|$skipwin_other"

# 9. PARTIAL ROOT — one of the five measured paths is gone and the other four are all there. Own
#    assertion, outside the i4 tally: the tally is named for the scope of the demand, and this is a
#    property of the KEY. The guard used to refuse only a root where all four were absent, so a root
#    missing config/ was hashed over the three that remained, `sdd health` stamped that partial
#    listing, and gate_PR — reading the same partial listing — answered DONE: a stamp certifying a
#    tree the catalogue was never run against as a whole. The stamp is taken away first, so its
#    absence afterwards is the answer of THIS run and never a leftover of world 8.
rm -rf "${FIX:?}/config"
git add -A && git commit -qm "chore: the kit loses one of its measured paths" >/dev/null
fixture_unstamp "$FIX"
i4_verdict 0 "$I4_SCORE_GREEN"
# i4_health discards the output; here the output is half of what is measured, so the same call is
# made with it captured (same HOME redirection, rc ignored for the same reason).
partial_health="$( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health 2>&1 )" || true
partial_stamp=absent; fixture_stamped "$FIX" && partial_stamp=written
assert_eq "stamp-key: a root missing one of the measured paths is never stamped" "PR|absent" \
  "$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$partial_stamp"
# And neither end refuses in silence. gate_PR used to send the operator to `sdd health` blindly,
# and `sdd health` over this root removed the stamp without a word: a refusal whose named remedy
# answers nothing. Both now name the missing path, and the gate no longer prints the generic
# "no green mutation catalogue" sentence, whose remedy cannot work here. Counts, so a red names the
# term: gate names config/ · gate keeps the generic sentence · health names config/.
partial_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
assert_eq "gate_PR and sdd health both name the measured path a partial root is missing" "1|0|1" \
  "$(grep -c 'no mutation stamp is possible for this tree: config/ missing at ' <<< "$partial_why")|$(grep -c 'no green mutation catalogue' <<< "$partial_why")|$(grep -c 'nothing was stamped: config/ missing at' <<< "$partial_health")"
# 9b. AN IMPOSSIBLE STAMP STOPS WITH ITS OWN REMEDY (#228). The stop above the session is the same
#     rc 2, but the order it printed — every review bot, one batch, then './bin/sdd health' — sent the
#     human to a command that refuses this tree in other words. DIFFERENTIAL against the stale world
#     of 4b, on the marker gate_PR publishes and never on its prose: the stale stop keeps the order
#     and does not say "fix first"; the impossible one says "fix first" and drops the order. Counts:
#     rc · sessions bought · order · fix-first, stale world then impossible world.
imp_s0="$(stub_sessions)"
imp_out="$( cd "$FIX" && "$SDD" run "$MISSION" 2>&1 )"; imp_rc=$?
imp_s1="$(stub_sessions)"
assert_eq "run stops at an impossible stamp with the remedy that can work, and a stale stamp keeps the review-bot order" \
  "stale:1:0|impossible:2|0|0|1" \
  "stale:$(grep -c 'wait for every review bot' <<< "$stale_stop_out"):$(grep -c 'fix what the reason above names first' <<< "$stale_stop_out")|impossible:$imp_rc|$(( imp_s1 - imp_s0 ))|$(grep -c 'wait for every review bot' <<< "$imp_out")|$(grep -c 'fix what the reason above names first' <<< "$imp_out")"
mkdir -p "$FIX/config"
printf 'fixture config\n' > "$FIX/config/fixture.conf"
git add -A && git commit -qm "chore: the measured path comes back" >/dev/null

# 10. RATCHET — registering a finding moves TODO.md and one line of tests/health-baseline.txt, and
#     nothing a mutant's fate depends on (ADR 0014, increment I4; #117). The key used to hash every
#     file under tests/, the ratchet included, so principle 5 threw the stamp away and bought
#     another twenty-minute `sdd health` before this gate. The stamp is written first and read back
#     as DONE, so the second DONE is about the commit and never about a stamp that was never there.
#     `*.log` joins the fixture's .gitignore here for world 11, committed before the stamp.
printf 'todo-findings 1\n' > "$FIX/tests/health-baseline.txt"
printf '# TODO\n' > "$FIX/TODO.md"
printf '*.log\n' >> "$FIX/.gitignore"
git add -A && git commit -qm "chore: the fixture kit carries a backlog and its ratchet" >/dev/null
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
ratchet_before="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf 'todo-findings 2\n' > "$FIX/tests/health-baseline.txt"
printf -- '- [ ] a finding, registered\n' >> "$FIX/TODO.md"
git add -A && git commit -qm "chore: a finding is registered, and the ratchet moves with it" >/dev/null
assert_eq "stamp-key: a commit touching only the backlog ratchet and TODO.md leaves the stamp standing" \
  "DONE|DONE" "$ratchet_before|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"

# 11. IGNORED — junk git ignores, inside a measured directory (#119). `find` used to hash it, so a
#     `tests/debug.log` left by a run moved the key; a tracked-only listing never sees it. The
#     witness that git really ignores it is half the answer: an untracked file it does NOT ignore
#     no longer sends the mission back to REVIEW — since issue 115 gate_REVIEW reads only the
#     round's own files — so what the witness guards today is that the file really is ignored.
#     Stamped again first and read back as DONE, so the answer never inherits world 10's.
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
ignored_before="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf 'debug output\n' > "$FIX/tests/debug.log"
ignored_witness=tracked; git -C "$FIX" check-ignore -q tests/debug.log && ignored_witness=ignored
assert_eq "stamp-key: an ignored file inside a measured directory does not move the key" \
  "DONE|DONE|ignored" "$ignored_before|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )|$ignored_witness"
rm -f "$FIX/tests/debug.log"

# 11b. AGENTS — a commit touching only agents/ moves the key (#67; ADR 0015 §1). The runner reads
#      every hat out of agents/<hat>.md (hat_field: `writes:`, `disallowedTools:`, `mcp:`), and
#      check-hat.sh, check-autonomy.sh and check-kaizen.sh copy the real agents/ into their
#      fixtures, so the catalogue's verdict is a function of it. The key used to read only bin/,
#      tests/, templates/ and config/, and a stamp written before a hat edit stayed valid over
#      content no catalogue had run against. Stamped again first and read back as DONE, so the PR
#      afterwards is about the commit and never about a stamp that was not there.
i4_verdict 0 "$I4_SCORE_GREEN"; i4_health
agents_before="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
printf 'one more line of the hat, after the stamp\n' >> "$FIX/agents/fixture-hat.md"
git add -A && git commit -qm "chore: only agents/ moves" >/dev/null
assert_eq "stamp-key: a commit touching only agents/ moves the key" "DONE|PR" \
  "$agents_before|$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"

# 12. DELETED — a tracked file gone from the working tree, not committed. The listing names it and
#     its `md5sum` fails; the key is then EMPTY, never the digest of the files that remain — a
#     partial digest would be stamped by `sdd health` (before == after) and certify a tree the
#     catalogue never ran against as a whole. Both ends name the file, so the refusal carries a
#     remedy. Own assertion, outside the `stamp-key:` family the increment's Check counts. Counts:
#     stamp · gate names the file · health names the file.
fixture_unstamp "$FIX"; rm -f "$FIX/tests/scratch.tracked"
i4_verdict 0 "$I4_SCORE_GREEN"
deleted_health="$( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health 2>&1 )" || true
deleted_stamp=absent; fixture_stamped "$FIX" && deleted_stamp=written
deleted_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
assert_eq "gate_PR and sdd health both name a tracked file deleted from the working tree, and nothing is stamped" \
  "absent|1|1" \
  "$deleted_stamp|$(grep -c 'no mutation stamp is possible for this tree: .*deleted from the working tree: tests/scratch\.tracked' <<< "$deleted_why")|$(grep -c 'nothing was stamped: .*deleted from the working tree: tests/scratch\.tracked' <<< "$deleted_health")"
git -C "$FIX" checkout -- tests/scratch.tracked

# 13. UNREADABLE — a tracked entry that is there and cannot be hashed: here a symlink whose target
#     is gone (a submodule or a skip-worktree entry is the same case). `ls-files -d` does not list
#     it, so without a reason of its own the gate fell back to the generic sentence and health to
#     "hold no file" — two remedies that cannot work. Own assertion. Counts: stamp · gate names it ·
#     health names it.
ln -s no-such-target "$FIX/tests/broken-link"
git add -A && git commit -qm "chore: a tracked symlink whose target is gone" >/dev/null
fixture_unstamp "$FIX"
i4_verdict 0 "$I4_SCORE_GREEN"
unreadable_health="$( cd "$FIX" && HOME="$i4_home" NO_COLOR=1 "$FIX/bin/sdd" health 2>&1 )" || true
unreadable_stamp=absent; fixture_stamped "$FIX" && unreadable_stamp=written
unreadable_why="$( cd "$FIX" && "$SDD" why "$MISSION" PR 2>&1 )"
assert_eq "gate_PR and sdd health both name a tracked file that cannot be read, and nothing is stamped" \
  "absent|1|1" \
  "$unreadable_stamp|$(grep -c 'no mutation stamp is possible for this tree: a tracked file under .* could not be read' <<< "$unreadable_why")|$(grep -c 'nothing was stamped: a tracked file under .* could not be read' <<< "$unreadable_health")"
git rm -q "$FIX/tests/broken-link" && git commit -qm "chore: the broken symlink goes" >/dev/null

# 14. A LINKED WORKTREE — the stamp lives in the git common directory (ADR 0021). Kit work runs in
#     one linked worktree per mission (ADR 0016 §2), and a stamp kept per checkout under .sdd/logs/
#     was born missing in every new worktree and died with `git worktree remove`: the #327 catalogue
#     measured a key the main checkout never saw. So the health of a linked worktree has to open
#     gate_PR in the main checkout of the same clone, and the old file — written by hand, with the
#     RIGHT key — has to open nothing, because nobody reads it any more. The worktree is a checkout
#     of the committed $FIX, so its content and its key are the $FIX's, and its stub suite reads the
#     same verdict file by absolute path. The key of the second half is the recipe of
#     docs/failure-modes.md, used only to forge the old file: a wrong recipe would make that half
#     pass for the wrong reason, so it is checked against the name of the stamp the worktree wrote
#     whenever there is one. `--detach`, so the fixture keeps no branch the sections below never
#     asked for. Own assertion, outside the i4 tally. Counts: phase after the worktree's health ·
#     phase with only the old file.
wt_dirty="$(git -C "$FIX" status --porcelain 2>&1)"
[ -z "$wt_dirty" ] \
  || fail "SENSOR-BROKEN: the linked-worktree world starts from a committed fixture" \
          "an empty git status, so the worktree carries the content and the key of \$FIX" "$wt_dirty"
WT="$SDD_STATE_FIX/kit-wt"
git -C "$FIX" worktree add -q --detach "$WT" >/dev/null 2>&1 \
  || fail "SENSOR-BROKEN: the linked-worktree world could not add a worktree of the fixture" "a worktree at $WT" "none"
fixture_unstamp "$FIX"
i4_verdict 0 "$I4_SCORE_GREEN"
( cd "$WT" && HOME="$i4_home" NO_COLOR=1 ./bin/sdd health >/dev/null 2>&1 ) || true
wt_after="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
wt_written="$(ls -A "$(fixture_stamps "$FIX" || true)" 2>/dev/null || true)"
fixture_unstamp "$FIX"
wt_key="$( CDPATH='' cd "$FIX" && git ls-files -z -c -- bin tests templates config agents ':(exclude)tests/health-baseline.txt' \
           | LC_ALL=C sort -zu | xargs -0 -r md5sum | md5sum | cut -d' ' -f1 )"
[ -z "$wt_written" ] || [ "$wt_written" = "$wt_key" ] \
  || fail "SENSOR-BROKEN: the forged old stamp carries the key bin/sdd computes" \
          "the recipe of docs/failure-modes.md answering $wt_written" "$wt_key"
printf '%s\n' "$wt_key" > "$FIX/.sdd/logs/mutation-stamp"
wt_old="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
rm -f "$FIX/.sdd/logs/mutation-stamp"
git -C "$FIX" worktree remove --force "$WT" >/dev/null 2>&1 || true
assert_eq "stamp: gate_PR reads the key a linked worktree stamped, and the old .sdd/logs/mutation-stamp alone opens nothing" \
  "DONE|PR" "$wt_after|$wt_old"

# --- the two ends of the stamp, and the tree they have to agree on ----------
#
# The block above proves WHAT the stamp means. This one proves WHERE it lives, which is a separate
# property and the one the writer got wrong. cmd_health stamped $SDD_HOME — the tree the running
# bin/sdd sits in — while gate_PR scopes, keys and reads under $REPO_ROOT, the git toplevel of the
# working directory. Those are the same tree only when the kit is invoked out of the very checkout
# being worked on. Put `sdd` on the PATH, which README.md documents as the install, then stand in a
# worktree or a second clone of the kit: the writer answers about one tree and the reader asks
# about the other, so nothing ever stamps the tree the gate is asking about. gate_PR is then
# unsatisfiable FOREVER, and the remedy its own sentence names re-measures the wrong tree at twenty
# to fifty minutes a lap — a refusal with no reachable remedy, which is worse than the label it
# replaced.
#
# Every world of the block above invokes the bin/sdd of the checkout it stands in — $FIX, or world
# 14's worktree of it —, so SDD_HOME == REPO_ROOT holds by construction in every one of them and
# none of them can see this. The three below are the worlds
# where the two DIVERGE: a second kit, living outside the fixture and never the working directory,
# is the one whose bin/sdd runs.
#
# THREE worlds, and the last two are not decoration — they are the half that says the answer is
# "the tree the gate measures", not "always the working directory". A cmd_health that simply
# followed the cwd would leave every target repo, and every operator standing outside a git
# checkout, with no stamped kit at all.
tree_bad=0
tree_worlds=0
tree_note() { # tree_note <world> <what disagreed>
  printf '         world "%s": %s\n' "$1" "$2" >&2
  tree_bad=$((tree_bad + 1))
}
tree_stamped() { fixture_stamped "$1"; }

# The INSTALLED kit: a second checkout, outside the fixture, whose bin/sdd is the one on the PATH.
# It carries a catalogue and a stub suite of its own, so that a `sdd health` which measures THIS
# tree can still reach a verdict without the twenty-minute run — otherwise worlds 2 and 3 would be
# measuring an absent suite instead of the fallback.
TREE_KIT="$SDD_STATE_FIX/kit-install"
mkdir -p "$TREE_KIT/bin" "$TREE_KIT/tests" "$TREE_KIT/templates" "$TREE_KIT/config" \
  "$TREE_KIT/agents" "$TREE_KIT/.sdd/logs"
cp "$ROOT/bin/sdd" "$TREE_KIT/bin/sdd"
cp "$ROOT/bin/sdd-coordination.py" "$TREE_KIT/bin/sdd-coordination.py"
# The five measured paths, each with a file — a kit missing one is never stamped (world 9 above).
printf 'installed template\n' > "$TREE_KIT/templates/fixture.md"
printf 'installed config\n' > "$TREE_KIT/config/fixture.conf"
printf 'installed hat\n' > "$TREE_KIT/agents/fixture-hat.md"
cat > "$TREE_KIT/tests/run-all.sh" <<EOF
#!/usr/bin/env bash
# Stub for the installed kit's own catalogue: always green, always this score.
printf '%s\n' "$I4_SCORE_GREEN"
EOF
chmod +x "$TREE_KIT/tests/run-all.sh"
{
  printf '#!/usr/bin/env bash\n'
  # Sized off the runner's floor, for the reason I4_FLOOR spells out above: a catalogue under it is
  # one cmd_health is right to refuse, and worlds 2 and 3 would then be asking for a stamp that no
  # correct writer would ever produce.
  tree_n=0
  while [ "$tree_n" -lt "${I4_FLOOR:-0}" ]; do
    printf 'mut_INSTALL_%d() { :; }\n' "$tree_n"
    tree_n=$(( tree_n + 1 ))
  done
  printf 'exit 0\n'
} > "$TREE_KIT/tests/check-mutation.sh"
chmod +x "$TREE_KIT/tests/check-mutation.sh"
# A git checkout, committed: the key is the TRACKED content of the five paths, and a root that is
# not a git checkout gets no key at all (ADR 0014, increment I4) — an installed kit that is a plain
# copy is never stamped. .sdd/ stays out of the commit; the stamp lands in its .git/ (ADR 0021).
printf '.sdd/\n' > "$TREE_KIT/.gitignore"
( cd "$TREE_KIT" && git init -q -b main && git config user.email "fixture@example.com" \
    && git config user.name "Fixture" && git add -A && git commit -qm "chore: the installed kit" ) >/dev/null
# A directory under no git repository at all, for world 3 below — the installed kit can no longer
# play that part, because it is a checkout now.
TREE_NOWHERE="$SDD_STATE_FIX/no-repo"
mkdir -p "$TREE_NOWHERE"

# A plain git repo with no catalogue: the world every target repo of the kit lives in.
TREE_PLAIN="$SDD_STATE_FIX/plain-repo"
mkdir -p "$TREE_PLAIN"
( cd "$TREE_PLAIN" && git init -q -b main ) >/dev/null 2>&1

# Runs the INSTALLED kit's health from <cwd>, after taking every stamp away — so what is on disk
# afterwards was written by THIS run and never inherited from the block above.
tree_health() { # tree_health <cwd>
  # One call, one world — counted here for the reason the note on i3_worlds gives.
  tree_worlds=$((tree_worlds + 1))
  fixture_unstamp "$FIX"; fixture_unstamp "$TREE_KIT"; fixture_unstamp "$TREE_PLAIN"
  ( cd "$1" && HOME="$i4_home" NO_COLOR=1 "$TREE_KIT/bin/sdd" health >/dev/null 2>&1 ) || true
}

# The control file still says `move-the-tree` from world 8, and a run that moves the tree is right
# to stamp nothing at all — which would make every world below pass for the wrong reason.
i4_verdict 0 "$I4_SCORE_GREEN"

# 1. The kit runs from the PATH while the working directory is a kit worktree. The tree the gate
#    measures is $FIX; the tree the runner's own file sits in is $TREE_KIT. Only one of them can be
#    the one that gets stamped, and it has to be the one the gate reads.
tree_health "$FIX"
tree_stamped "$FIX" \
  || tree_note "sdd from the PATH, standing in a kit worktree" \
               "the tree gate_PR measures was not stamped — the gate has no reachable remedy"
tree_stamped "$TREE_KIT" \
  && tree_note "sdd from the PATH, standing in a kit worktree" \
               "the installed kit was stamped instead, and it is not the tree the gate asks about"
tree_got="$( cd "$FIX" && "$SDD" phase "$MISSION" 2>&1 )"
[ "$tree_got" = "DONE" ] \
  || tree_note "sdd from the PATH, standing in a kit worktree" \
               "expected phase DONE after health, got $tree_got"

# 2. The same install, standing in a repo with no catalogue — a target repo. The kit itself is what
#    gets measured and stamped, exactly as before, and the target repo is left alone: it has no
#    catalogue, so gate_PR asks it for nothing and a stamp there would certify a tree nobody ran.
tree_health "$TREE_PLAIN"
tree_stamped "$TREE_KIT" \
  || tree_note "sdd from the PATH, standing in a target repo" \
               "the installed kit was not stamped — the fallback every target repo depends on is gone"
tree_stamped "$TREE_PLAIN" \
  && tree_note "sdd from the PATH, standing in a target repo" \
               "the target repo was stamped, and nothing ever measured it"

# 3. And the other half of that fallback: no git repository at all under the working directory.
#    A resolution that read the cwd without asking whether it is a kit would stamp nothing here.
tree_health "$TREE_NOWHERE"
tree_stamped "$TREE_KIT" \
  || tree_note "sdd invoked from outside any git repository" \
               "the installed kit was not stamped, so health has no tree to measure at all"

# 4. A kit installed as a PLAIN COPY — no .git — used from a target repo: the $SDD_HOME fallback of
#    world 2, minus the checkout. The stamp keys on tracked content, so nothing may be stamped; and
#    no gate can demand a stamp there, so health only WARNS (ADR 0014, increment I4). Own assertion,
#    outside the tree tally: the tally is about which tree is stamped, this is about a tree that
#    never can be. The fixture kit fails other health checks of its own (no schema, no baseline), so
#    the "not counted as a failure" half reads the output — no 'nothing was stamped' line — and the
#    rc half is check-health.sh's `stamp:` assertion, over a fixture that is otherwise healthy.
TREE_COPY="$SDD_STATE_FIX/kit-copy"
cp -r "$TREE_KIT" "$TREE_COPY"
rm -rf "${TREE_COPY:?}/.git"
copy_out="$( cd "$TREE_PLAIN" && HOME="$i4_home" NO_COLOR=1 "$TREE_COPY/bin/sdd" health 2>&1 )" || true
copy_stamp=absent; [ -n "$(find "$TREE_COPY" \( -name sdd-mutation -o -name mutation-stamp \) -print 2>/dev/null)" ] && copy_stamp=written
assert_eq "sdd health over a plain-copy kit install warns, stamps nothing, and counts no failure for it" \
  "absent|1|0" \
  "$copy_stamp|$(grep -c 'is not a git checkout — no gate can demand a mutation stamp here; none written' <<< "$copy_out")|$(grep -c 'nothing was stamped' <<< "$copy_out")"

if [ "$tree_bad" -eq 0 ]; then
  pass "gate_PR: the stamp is read from the tree whose content the gate measures"
else
  fail "gate_PR: the stamp is read from the tree whose content the gate measures" \
       "the $tree_worlds worlds above agreeing" "$tree_bad disagreement(s), listed above"
fi

# Back to the state the sections below inherit: no catalogue, no kit copy, no PR artifact — the
# fixture is a plain target repo again, sitting at PR with 50-pr.md missing.
# `${FIX:?}` and not `$FIX`: with the fixture variable empty this line is `rm -rf /bin /tests` on
# the machine of whoever ran the suite. The same family check-health.sh records in its own header,
# where an unguarded `rm -rf` reached `/kit` for real.
fixture_unstamp "$FIX"
rm -rf "${FIX:?}/bin" "${FIX:?}/tests" "${FIX:?}/templates" "${FIX:?}/config" "${FIX:?}/.stub/gh" "${MDIR:?}/50-pr.md"
git add -A && git commit -qm "chore: drop the stamp fixture" >/dev/null
assert_phase "with the stamp fixture gone the mission is back at PR" "PR"
assert_why   "and back to the reason it had before" "PR" "50-pr.md"

# --- the base branch warning -----------------------------------------------
echo "== base branch warning =="
# The warning lived in ONE place, cmd_preflight — and preflight is OPTIONAL, while `sdd run` is
# one of the two doors that open a session which COMMITS. Start the pipeline from `main` and every
# phase commits straight into the base branch, with nothing on screen saying so.
#
# DIFFERENTIAL on purpose. A single fixture standing on `main` cannot tell "warns on the base
# branch" from "always warns" — both produce the same line, and the second is a warning that means
# nothing. So the SAME fixture is read twice, one checkout apart, and the two runs are compared to
# each other: the line present on `main`, absent off it, and everything else byte-identical.
#
# The rc is asserted too, and EQUAL on both sides rather than just 0: the expensive regression here
# is not the warning disappearing, it is the warning becoming a `die` — that would lock the kaizen
# loop out of its own repo the first time a human forgot to branch.
#
# `no_uuid` is what makes the byte comparison possible at all: run_phase prints one fresh
# `session: <uuid>` per projected phase, so two runs of the same fixture never match literally. The
# substitution is anchored on the UUID SHAPE and nothing else — widening it to `session:.*` would
# also erase a phase changing its agent or its model, which is half of what this comparison is for.
# The session's git label (`GIT_REFLOG_ACTION=sdd:<step>:<sid8>`, issue #51) carries the same fresh
# id cut to 8 hex, so it is normalised by ITS shape too — the step stays, only the hex goes.
no_uuid() { sed -E 's/[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}/<uuid>/g; s/(GIT_REFLOG_ACTION=sdd:[A-Za-z:]+:)[0-9a-f]{8}/\1<sid8>/g'; }

# The two streams are captured APART and only then joined, in a fixed order. Not tidiness: it is
# what lets the assertion below read stderr alone. A `2>&1` capture cannot tell `warn` (stderr,
# yellow, prefixed) from `dim` (stdout, quiet) — measured, all three sensors of this mission stayed
# green on that degradation — and a warning nobody sees on the error stream is back to being
# decoration, which is the exact defect this increment closes.
BASE_ERR="$SDD_STATE_FIX/base-branch-main.err"
FEAT_ERR="$SDD_STATE_FIX/base-branch-feature.err"
BASE_RAW="$( cd "$FIX" && "$SDD" run --dry-run "$MISSION" 2>"$BASE_ERR" )"; BASE_RC=$?
git checkout -q -b missao/base-branch-fixture
FEAT_RAW="$( cd "$FIX" && "$SDD" run --dry-run "$MISSION" 2>"$FEAT_ERR" )"; FEAT_RC=$?
git checkout -q main
git branch -q -D missao/base-branch-fixture
# The rc is read from the bare command above, never from a pipeline: `$?` after `cmd | sed` is the
# pipeline's, and this assertion is about the runner's own exit code.
BASE_OUT="$(no_uuid <<< "$BASE_RAW"$'\n'"$(cat "$BASE_ERR")")"
FEAT_OUT="$(no_uuid <<< "$FEAT_RAW"$'\n'"$(cat "$FEAT_ERR")")"

# Herestrings everywhere below, never `printf … | grep -q`: under `pipefail` that form returns 141
# when grep FINDS the match, which inverts the logic for large inputs only. See check-pipefail.sh.
FEAT_WARN="$(grep -c 'you are on the base branch' <<< "$FEAT_OUT")"

# Reads the ERROR stream, and that is deliberate: presence and severity in one assertion, so the
# only way to satisfy it is the `warn` the runner is supposed to print.
if grep -q 'you are on the base branch' "$BASE_ERR"; then
  pass "the base branch warning reaches sdd run"
else
  fail "the base branch warning reaches sdd run" \
       "the warning on the STDERR of a dry run standing on main" \
       "stderr: $(tr '\n' '|' < "$BASE_ERR" | head -c 200)"
fi

if [ "$FEAT_WARN" -eq 0 ]; then
  pass "and it is silent off the base branch (not a warning that always fires)"
else
  fail "and it is silent off the base branch (not a warning that always fires)" \
       "no warning on branch missao/base-branch-fixture" "$(tail -5 <<< "$FEAT_OUT")"
fi

# THE half that separates "the warning was added" from "the warning changed the run": strip the
# warned line from the base-branch output and the two runs have to be the same text. A `sdd run`
# that started behaving differently — an extra gate, a phase skipped, an early return — would pass
# the two assertions above and die here.
if [ "$(grep -v 'you are on the base branch' <<< "$BASE_OUT")" = "$FEAT_OUT" ]; then
  pass "and the warning is the ONLY difference between the two runs"
else
  fail "and the warning is the ONLY difference between the two runs" \
       "identical output once the warned line is removed" \
       "$(diff <(grep -v 'you are on the base branch' <<< "$BASE_OUT") <(printf '%s\n' "$FEAT_OUT") | head -5)"
fi

if [ "$BASE_RC" = "$FEAT_RC" ] && [ "$BASE_RC" -eq 0 ]; then
  pass "and it is a warn and never a die: same rc on both branches ($BASE_RC)"
else
  fail "the warning does not change the rc of sdd run" \
       "the same rc on both branches, and 0" "main=$BASE_RC feature=$FEAT_RC"
fi

# On the same base branch, only the pending branch assignment makes the warning premature.
TW="20260109-ticket-branch-warning"
TW_DIR="$FIX/docs/handoffs/$TW"
mkdir -p "$TW_DIR"
cat > "$TW_DIR/00-missao.md" <<'EOF'
---
missao: 20260109-ticket-branch-warning
versao: 0.1.0
branch: <working branch>
aprovacao: auto
adr: none
kaizen_log: skipped
---
# Mission fixture
EOF
: > "$TW_DIR/01-plano.md"
cat > "$TW_DIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | one slice | `true` → `0` | pending | — |
EOF
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' .sdd/config.sh
TW_WARNING='commits straight into it'
TW_PHASE="$( cd "$FIX" && "$SDD" phase "$TW" )"
TW_PENDING="$( cd "$FIX" && "$SDD" run --dry-run "$TW" 2>&1 )"; TW_PENDING_RC=$?
# Retry has no dry run. An unapproved plan reaches the warning site but stops before a session.
sed -i 's/^aprovacao: auto$/aprovacao:/' "$TW_DIR/00-missao.md"
TW_RETRY="$( cd "$FIX" && "$SDD" retry "$TW" 2>&1 )"; TW_RETRY_RC=$?
sed -i 's/^aprovacao:$/aprovacao: auto/' "$TW_DIR/00-missao.md"
TW_FORCED="$( cd "$FIX" && "$SDD" run --phase EXEC --dry-run "$TW" 2>&1 )"; TW_FORCED_RC=$?
TW_FORCED_TICKET="$( cd "$FIX" && "$SDD" run --phase TICKET --dry-run "$TW" 2>&1 )"; TW_FORCED_TICKET_RC=$?
TW_OVERRIDE="$( cd "$FIX" && "$SDD" run --budget-override --dry-run "$TW" 2>&1 )"; TW_OVERRIDE_RC=$?
assert_eq "sdd run warns on the base before a forced EXEC even when TICKET is pending" "0|1|1" \
  "$TW_FORCED_RC|$(grep -cF 'DRY RUN: phase EXEC ---' <<< "$TW_FORCED")|$(grep -cF "$TW_WARNING" <<< "$TW_FORCED")"
assert_eq "sdd run warns on the base before a forced TICKET" "0|1|1" \
  "$TW_FORCED_TICKET_RC|$(grep -cF 'DRY RUN: phase TICKET ---' <<< "$TW_FORCED_TICKET")|$(grep -cF "$TW_WARNING" <<< "$TW_FORCED_TICKET")"
assert_eq "sdd run warns that a budget override can commit on the base before TICKET" "0|1|1" \
  "$TW_OVERRIDE_RC|$(grep -cF 'DRY RUN: phase TICKET ---' <<< "$TW_OVERRIDE")|$(grep -cF "$TW_WARNING" <<< "$TW_OVERRIDE")"
if [ "$TW_PHASE" = TICKET ] && [ "$TW_PENDING_RC" -eq 0 ] \
   && ! grep -qF "$TW_WARNING" <<< "$TW_PENDING" \
   && [ "$TW_RETRY_RC" -eq 1 ] && grep -qF 'PLAN is interactive' <<< "$TW_RETRY" \
   && [ "$(grep -cF "$TW_WARNING" <<< "$TW_RETRY")" = 1 ]; then
  pass "sdd run on the base branch is silent about committing into it while the branch field is the placeholder and the TICKET is still to run"
else
  fail "sdd run on the base branch is silent about committing into it while the branch field is the placeholder and the TICKET is still to run" \
       "TICKET is next, projection succeeds silently, retry warns once before its PLAN refusal" \
       "phase $TW_PHASE; run rc $TW_PENDING_RC, warnings $(grep -cF "$TW_WARNING" <<< "$TW_PENDING"); retry rc $TW_RETRY_RC, warnings $(grep -cF "$TW_WARNING" <<< "$TW_RETRY")"
fi

printf -- '---\nfase: TICKET\nstatus: done\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$TW_DIR/10-ticket.md"
TW_FILE="$( cd "$FIX" && "$SDD" run --dry-run "$TW" 2>&1 )"; TW_FILE_RC=$?
rm -f "$TW_DIR/10-ticket.md"
sed -i 's/^branch: <working branch>$/branch: main/' "$TW_DIR/00-missao.md"
TW_BASE="$( cd "$FIX" && "$SDD" run --dry-run "$TW" 2>&1 )"; TW_BASE_RC=$?
# Both controls must restore the warning, relative to the otherwise identical pending case.
if [ "$TW_FILE_RC" -eq 0 ] && [ "$TW_BASE_RC" -eq 0 ] \
   && ! grep -qF "$TW_WARNING" <<< "$TW_PENDING" \
   && grep -qF "$TW_WARNING" <<< "$TW_FILE" && grep -qF "$TW_WARNING" <<< "$TW_BASE"; then
  pass "sdd run on the base branch still warns once 10-ticket.md exists, and when the mission declares the base itself"
else
  fail "sdd run on the base branch still warns once 10-ticket.md exists, and when the mission declares the base itself" \
       "both projections succeed, and the warning is restored by either a handoff or the explicit base" \
       "warnings pending/file/base: $(grep -cF "$TW_WARNING" <<< "$TW_PENDING")/$(grep -cF "$TW_WARNING" <<< "$TW_FILE")/$(grep -cF "$TW_WARNING" <<< "$TW_BASE"); rc file/base: $TW_FILE_RC/$TW_BASE_RC"
fi
rm -f "$TW_DIR/00-missao.md" "$TW_DIR/01-plano.md" "$TW_DIR/checkpoint.md"
rmdir "$TW_DIR"
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' .sdd/config.sh

# --- sdd approve -----------------------------------------------------------
echo "== sdd approve =="
# Closing the PLAN gate used to mean typing `aprovacao: humano-YYYY-MM-DD` into the frontmatter by
# hand, in the exact shape gate_PLAN greps. Two failure modes, both cheap to hit: the human gets
# the format wrong and the gate stays shut with no explanation, or the human delegates the edit to
# the session — and the session is precisely who may not decide.
#
# A SECOND mission, not the fixture walked above: that one is approved (`auto`) and already at PR,
# and an approve test needs the one state it no longer has — an empty `aprovacao:`. The frontmatter
# below carries a `/` (in `branch:`) and an `&` (in `titulo:`) on purpose: the write has to be a
# surgical rewrite of ONE key, and a naive `sed 's/^aprovacao:.*/…/'` over the whole file is one
# careless replacement away from eating either character.
#
# Frontmatter KEYS are contract and stay exactly as templates/missao.md ships them. The section
# HEADINGS are not: `sdd approve` prints the whole body instead of parsing headings, so the fixture
# spells them in English — templates/check-templates.sh owns the pt-BR heading contract, and
# tests/check-lang.sh (which scans this file) owns the rule that kit surface carries no Portuguese.
# `titulo:` deliberately differs from the body's own heading: grepping it in the output is then
# proof the frontmatter key was READ, not that the body happened to contain the words.
# Ordinary draft fixtures use the current risk contract so each probe reaches its own approval check.
approval_fixture_risks() {
  local dir="$1"
  if ! grep -q '^risk_links:' "$dir/00-missao.md"; then
    sed -i '2i risk_links: v1' "$dir/00-missao.md"
  fi
  printf '\n' >> "$dir/01-plano.md"
  sed -n '1p;3p' "$ROOT/templates/risk-links.pt-BR.txt" >> "$dir/01-plano.md"
}

AM="20260102-approve"
AMDIR="$FIX/docs/handoffs/$AM"
mkdir -p "$AMDIR"
cat > "$AMDIR/00-missao.md" <<'EOF'
---
missao: 20260102-approve
titulo: portas & barras — a/b
data: 2026-01-02
versao:
branch: missao/20260102-approve
aprovacao:
adr: docs/adr/0001-approve-fixture.md
ddd: n/a
---

# Mission fixture

## Gate PLAN-AUTO

| # | Criterion | Status | Evidence |
|---|---|---|---|
| a | grill clean | ✅ | criterio-a-evidencia |

## Open questions for the human

pendencia-fixture-unica

aprovacao: humano-YYYY-MM-DD is the shape gate_PLAN greps, quoted here in the body on purpose
EOF
printf '# Plano\n' > "$AMDIR/01-plano.md"
cat > "$AMDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia-de-fixture | `true` → 0 | pending | — |
EOF
approval_fixture_risks "$AMDIR"
# The three artifacts are left UNTRACKED on purpose, and it buys two things for free. First, the
# real first-approval state: nothing says the planner committed, and `git commit -- <path>` refuses
# a path git has never heard of — the command has to stage it. Second, the commit's blast radius
# below checks that the whole mission directory belongs in the approval commit.
#
# The `adr:` above names a file that is also left UNTRACKED, and that is the only shape in which
# leaving it out of the commit is visible: committed and intact, it would add nothing to the diff.
# The value is relative to the repo root, the way adr_check_link reads it. ADR_CHECK is off in this
# fixture (the starter default), so a fixture ADR with no `Spec:` line does not shut gate_PLAN.
#
# Since item G of TODO.md the file is written by `sdd adr new` itself, never by a printf here: its
# `- **Status**: proposed (…)` line is the spelling the approve turns into `accepted`, and a fixture
# typed by hand would agree with a spelling the runner may no longer write. The witness below says
# the line is there before the approve runs, so the assertion in section 3 cannot pass on a file
# that never said `proposed`.
mkdir -p "$FIX/docs/adr"
( cd "$FIX" && "$SDD" adr new --slug approve-fixture >/dev/null 2>&1 ) || true
APPROVE_ADR_BORN="$(grep -c '^- \*\*Status\*\*: proposed (' "$FIX/docs/adr/0001-approve-fixture.md" 2>/dev/null)" || true

approval_external_probe() (
  local repo="$SDD_STATE_FIX/approval-external" mission="docs/handoffs/$AM"
  local adr=docs/adr/0001-approve-fixture.md sibling="$mission"$'-other/new\nfile'
  local head index mission_blob adr_blob out rc answer path failed=0
  mkdir -p "$repo/.sdd" "$repo/$mission" "$repo/docs/adr" "${repo}/${sibling%/*}" \
    && cp "$FIX/.sdd/config.sh" "$repo/.sdd/" \
    && cp "$AMDIR/"*.md "$repo/$mission/" \
    && cp "$FIX/$adr" "$repo/$adr" && cd "$repo" \
    && git init -qb main || exit 90
  printf 'rename source\n' > 'rename source.txt'
  printf 'delete source\n' > deleted.txt
  printf '/ignored.txt\n' > .gitignore
  git add -A && git -c user.name=Fixture -c user.email=fixture@example.com commit -qm 'approval fixture' \
    && git config user.name Fixture && git config user.email fixture@example.com \
    && git mv 'rename source.txt' "$mission/renamed.txt" && rm deleted.txt || exit 91
  printf 'staged\n' > 'staged file.txt'
  printf 'untracked\n' > "$sibling"
  printf 'ignored\n' > ignored.txt
  git add -- 'staged file.txt' || exit 92
  head="$(git rev-parse HEAD)" && index="$(git hash-object .git/index)" \
    && mission_blob="$(git hash-object "$mission/00-missao.md")" \
    && adr_blob="$(git hash-object "$adr")" || exit 93

  for answer in eof yes; do
    rc=0
    if [ "$answer" = eof ]; then
      out="$("$SDD" approve "$AM" </dev/null 2>&1)" || rc=$?
    else
      out="$("$SDD" approve "$AM" <<< y 2>&1)" || rc=$?
    fi
    printf '%s: rc=%s, HEAD=%s, index=%s, approval=%s, ADR=%s\n%s\n' \
      "$answer" "$rc" "$(git rev-parse HEAD)" "$(git hash-object .git/index)" \
      "$(grep -m1 '^aprovacao:' "$mission/00-missao.md")" \
      "$(grep -m1 '^- \*\*Status\*\*:' "$adr")" "$out"
    if [ "$rc" -ne 1 ] || [ "$(git rev-parse HEAD)" != "$head" ] \
      || [ "$(git branch --show-current)" != main ] || [ "$(git hash-object .git/index)" != "$index" ] \
      || [ "$(git hash-object "$mission/00-missao.md")" != "$mission_blob" ] \
      || [ "$(git hash-object "$adr")" != "$adr_blob" ] \
      || ! grep -qF 'external changes' <<< "$out" || [[ "$out" == *ignored.txt* ]]; then
      failed=1
    fi
    for path in 'staged file.txt' "$sibling" deleted.txt 'rename source.txt'; do
      grep -qxF "  $(printf '%q' "$path")" <<< "$out" || failed=1
    done
  done
  [ "$failed" -eq 0 ] || return "$failed"

  # The checkout may change the inventory even when the approved artifacts still match.
  git reset -q --hard HEAD && rm -- "$sibling" || exit 94
  printf '#!/usr/bin/env bash\nprintf "checkout output\\n" > checkout-output.txt\n' > .git/hooks/post-checkout
  chmod +x .git/hooks/post-checkout || exit 95
  rc=0
  out="$("$SDD" approve "$AM" <<< y 2>&1)" || rc=$?
  printf 'after checkout: rc=%s\n%s\n' "$rc" "$out"
  [ "$rc" -eq 1 ] && grep -qxF '  checkout-output.txt' <<< "$out" \
    && [ "$(git branch --show-current)" = "missao/$AM" ] && [ "$(git rev-parse HEAD)" = "$head" ] \
    && [ "$(git hash-object "$mission/00-missao.md")" = "$mission_blob" ] \
    && [ "$(git hash-object "$adr")" = "$adr_blob" ]
)

if APPROVE_EXTERNAL_OUT="$(approval_external_probe)"; then
  pass "approval refuses external changes before writing"
else
  fail "approval refuses external changes before writing" \
       "both input modes refuse without writes, and changes after checkout also stop approval" \
       "$APPROVE_EXTERNAL_OUT"
fi

approval_adr_set_probe() (
  local variant="$1" mission_arg="$2"
  local repo="$SDD_STATE_FIX/approval-adr-set-$variant" dir="docs/handoffs/$AM"
  local spec="$dir/00-missao.md" first=docs/adr/0001-first.md second=docs/adr/0002-second.md
  local out rc head first_blob second_blob spec_blob index kind touched
  mkdir -p "$repo/.sdd" "$repo/$dir" || exit 90
  cp "$FIX/.sdd/config.sh" "$repo/.sdd/" && cp "$AMDIR/"*.md "$repo/$dir/" && cd "$repo" || exit 90
  printf '\nADR_CHECK=block\n' >> .sdd/config.sh
  sed -i 's/^adr:.*/adr: TBD/' "$spec"
  git init -qb main && git config user.name Fixture && git config user.email fixture@example.com || exit 91
  git add -A && git commit -qm 'approval ADR set fixture' || exit 91
  head="$(git rev-parse HEAD)"
  "$SDD" adr new --slug first --spec "$spec" || exit 92
  rc=0
  out="$("$SDD" adr new --slug second --spec "$spec" 2>&1)" || rc=$?
  [[ $rc -ne 0 && $out == *'already declares'* && ! -e $second ]] || { printf '%s\n' "$out"; exit 92; }
  "$SDD" adr new --slug second || exit 92
  sed -i "s#^adr:.*#adr: $first, $second#" "$spec"
  sed -i "s#\*\*Spec\*\*: TBD#**Spec**: $dir/01-plano.md#" "$second"
  rc=0
  out="$("$SDD" approve "$mission_arg" <<< y 2>&1)" || rc=$?
  [[ $rc -eq 1 && $out == *"$second"*'points somewhere else'* ]]     || { printf 'wrong second backlink (rc %s): %s\n' "$rc" "$out"; exit 1; }
  [[ $(git rev-parse HEAD) == "$head" ]] && grep -qx 'aprovacao:' "$spec"     && grep -qF -- '- **Status**: proposed (' "$first" \
    && grep -qF -- '- **Status**: proposed (' "$second" || exit 1
  sed -i "s#$dir/01-plano.md#$spec#" "$second"

  for kind in staged untracked checkout anchor; do
    case "$kind" in
      staged) printf 'outside\n' > docs/adr/0003-extra.md; git add -- docs/adr/0003-extra.md ;;
      untracked) printf 'outside\n' > docs/adr/0003-extra.md ;;
      checkout)
        printf '#!/usr/bin/env bash\nprintf "outside\\n" > docs/adr/0003-extra.md\n' > .git/hooks/post-checkout
        chmod +x .git/hooks/post-checkout ;;
      anchor)
        printf '\n## Contexto verificado\n\n<!-- sdd:plan-anchors-v1 -->\nsdd:plan-anchor %s:3\n<!-- /sdd:plan-anchors-v1 -->\n'           "$second" >> "$dir/01-plano.md" ;;
    esac
    first_blob="$(git hash-object "$first")"
    second_blob="$(git hash-object "$second")"
    spec_blob="$(git hash-object "$spec")"
    index="$(git hash-object .git/index)"
    rc=0
    out="$("$SDD" approve "$mission_arg" <<< y 2>&1)" || rc=$?
    printf '%s (rc %s): %s\n' "$kind" "$rc" "$out"
    [[ $rc -eq 1 && $(git rev-parse HEAD) == "$head" && $(git hash-object "$first") == "$first_blob"       && $(git hash-object "$second") == "$second_blob" && $(git hash-object "$spec") == "$spec_blob"       && ! -e $dir/04-ancoras-aprovadas.json ]] || exit 1
    case "$kind" in
      staged|untracked)
        [[ $(git hash-object .git/index) == "$index" && $out == *'0003-extra.md'*'external changes'* ]] || exit 1
        if [[ $kind == staged ]]; then git reset -q HEAD -- docs/adr/0003-extra.md || exit 1; fi
        rm -- docs/adr/0003-extra.md ;;
      checkout)
        [[ $(git branch --show-current) == "missao/$AM" && $out == *'0003-extra.md'*'external changes'* ]] || exit 1
        rm -- .git/hooks/post-checkout docs/adr/0003-extra.md ;;
      anchor)
        [[ $out == *"$second:3:"*'ADR status line'* ]] || exit 1
        git restore -- "$dir/01-plano.md" ;;
    esac || exit 1
  done

  out="$("$SDD" approve "$mission_arg" <<< y 2>&1)" || { printf '%s\n' "$out"; exit 1; }
  touched="$(git show --format= --name-only HEAD)"
  [[ $touched == "$first"$'\n'"$second"$'\n'"$spec"$'\n'"$dir/04-ancoras-aprovadas.json" ]] || exit 1
  for kind in "$first" "$second"; do
    out="$(git show "HEAD:$kind")" && grep -qF -- '- **Status**: accepted (' <<< "$out" || exit 1
  done
  out="$("$SDD" adr check --mission "$AM" --phase exec 2>&1)"     && [[ $out == *"adr: $first — and that ADR points back"* && $out == *"adr: $second — and that ADR points back"* ]] || exit 1
  git rm -q -- "$second" || exit 1
  out="$("$SDD" why "$AM" EXEC 2>&1)"
  [[ $out == *"$second"*'does not exist'* ]] || { printf '%s\n' "$out"; exit 1; }
)

if APPROVE_ADR_SET_OUT="$(approval_adr_set_probe canonical "$AM")"; then
  pass "approval covers the declared ADR set"
else
  fail "approval covers the declared ADR set" \
       "both linked ADRs accepted together, and invalid links, out-of-scope changes and mutable anchors refused" \
       "$APPROVE_ADR_SET_OUT"
fi

if APPROVE_ADR_ALIAS_OUT="$(approval_adr_set_probe slash "/$AM")"; then
  pass "approval accepts slash-prefixed mission names with declared ADRs"
else
  fail "approval accepts slash-prefixed mission names with declared ADRs" \
       "the slash form applies the same ADR link and scope checks and accepts both linked ADRs" \
       "$APPROVE_ADR_ALIAS_OUT"
fi

plan_risk_probe() (
  local mission=20260102-risk-links dir out row approval rc plan crlf markup opening closing
  local -a format=()
  mapfile -t format < "$ROOT/templates/risk-links.pt-BR.txt" || exit 90
  dir="$FIX/docs/handoffs/$mission"
  plan="$dir/01-plano.md"
  mkdir -p "$dir" || exit 90
  trap 'rm -rf "$dir"' EXIT
  sed -e "s/$AM/$mission/g" -e 's/^aprovacao:$/aprovacao: auto/' -e '/^risk_links:/d' \
    "$AMDIR/00-missao.md" > "$dir/00-missao.md"
  printf '| ID | Increment | Check | Status | Commit |\n|---|---|---|---|---|\n' > "$dir/checkpoint.md"
  printf '| I1 | fixture | `echo ok` → `ok` | pending | — |\n' >> "$dir/checkpoint.md"
  cp "${SDD_MUTATION_FIXTURE_ROOT:-$ROOT}/docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele/01-plano.md" "$plan" || exit 90
  out="$("$SDD" why "$mission" PLAN 2>&1)"
  [[ $out == *'plan approved (auto)'* ]] || { printf 'legacy: %s\n' "$out"; exit 1; }

  bash "$ROOT/tests/check-checkpoint.sh" --risks "$dir" || exit 1
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  [[ $rc -eq 1 && $out == *'must declare risk_links: v1'* ]] \
    || { printf 'strict validator without marker, rc %s: %s\n' "$rc" "$out"; exit 1; }

  sed -i 's/^aprovacao: auto$/aprovacao:/' "$dir/00-missao.md"
  approval="$(git hash-object "$dir/00-missao.md")"
  rc=0
  out="$("$SDD" approve "$mission" 2>&1 <<< n)" || rc=$?
  [[ $rc -eq 1 && $out == *'risk links:'* && $out == *'risk_links: v1'* &&
     $out != *'approve this plan'* && $(git hash-object "$dir/00-missao.md") == "$approval" ]] \
    || { printf 'missing marker before approval, rc %s: %s\n' "$rc" "$out"; exit 1; }

  sed -i '/^aprovacao:/s/$/ auto/; /^aprovacao:/a risk_links: v1' "$dir/00-missao.md"
  for row in I99 I1-extra 'adiado →' I1 'adiado → 20270101-follow--up' 'adiado → 20270101-follow-up'; do
    printf '%s\n\n%s\n|---|---|---|---|\n| fixture | low | verify | %s |\n' \
      "${format[0]}" "${format[1]}" "$row" > "$plan"
    out="$("$SDD" why "$mission" PLAN 2>&1)"
    case "$row" in
      I1|*follow--up|*follow-up) [[ $out == *'plan approved (auto)'* ]] ;;
      *) [[ $out == *'01-plano.md:5:'* && $out == *"$row"* ]] ;;
    esac || { printf '%s: %s\n' "$row" "$out"; exit 1; }
  done
  printf '| second risk | low | verify | I99 |\n' >> "$plan"
  out="$("$SDD" why "$mission" PLAN 2>&1)"
  [[ $out == *'01-plano.md:6:'* && $out == *I99* ]] || { printf 'second risk: %s\n' "$out"; exit 1; }
  sed -i '$d' "$plan"
  sed -i 's/`echo ok` → `ok`/manual check/' "$dir/checkpoint.md"
  sed -i 's/adiado → 20270101-follow-up/I1/' "$plan"
  out="$("$SDD" why "$mission" PLAN 2>&1)"
  [[ $out == *'01-plano.md:5:'* && $out == *'I1'* && $out == *'executable Check'* ]] \
    || { printf 'malformed Check: %s\n' "$out"; exit 1; }

  printf '| ID | Increment | Check | Status | Commit |\n|---|---|---|---|---|\n' > "$dir/checkpoint.md"
  printf '%s\n' '| I1 | fixture | `echo ok\|again` → `ok` | pending | — |' >> "$dir/checkpoint.md"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  [[ $rc -eq 1 && $out == *'01-plano.md:5:'* && $out == *'checkpoint.md row I1'* &&
     $out == *'including escaped pipes'* && $out != *'must name exactly one increment'* ]] \
    || { printf 'escaped pipe in linked Check, rc %s: %s\n' "$rc" "$out"; exit 1; }

  printf '%s\n\n%s\n' "${format[0]}" "${format[2]}" > "$plan"
  out="$("$SDD" why "$mission" PLAN 2>&1)"
  [[ $out == *'plan approved (auto)'* ]] || { printf 'no risks: %s\n' "$out"; exit 1; }

  for markup in fenced comment; do
    if [ "$markup" = fenced ]; then opening='   ````markdown'; closing='   ````'
    else opening='<!--'; closing='-->'; fi
    printf '%s\n' "$opening" "${format[0]}" "${format[2]}" '## Next section' "$closing" > "$plan"
    rc=0
    out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
    [[ "$rc" == 1 && $out == *'missing risk rows or explicit no-risks declaration'* ]] \
      || { printf 'hidden risk declaration in %s, rc %s: %s\n' "$markup" "$rc" "$out"; exit 1; }
    printf '%s\n' '' "${format[0]}" '' "${format[2]}" >> "$plan"
    bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" || exit 1
  done

  printf '%s\n\n%s\n|---|---|---|---|\n| fixture | low | verify | I1 |\n' \
    "${format[0]}" "${format[1]}" > "$plan"
  printf '%s\n' '```markdown' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' \
    '| I1 | fixture | `echo ok` → `ok` | pending | — |' '```' > "$dir/checkpoint.md"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  [[ "$rc" == 1 && $out == *"link 'I1' must name exactly one increment"* ]] \
    || { printf 'fenced Check accepted, rc %s: %s\n' "$rc" "$out"; exit 1; }
  printf '%s\n' '~~~markdown' '    ~~~' "${format[0]}" "${format[2]}" '~~~' > "$plan"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  [[ "$rc" == 1 && $out == *'missing risk rows or explicit no-risks declaration'* ]] \
    || { printf 'literal fence accepted a risk example, rc %s: %s\n' "$rc" "$out"; exit 1; }
  printf '%s\n' '    ~~~literal' '' "${format[0]}" "${format[2]}" > "$plan"
  bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" || exit 1
  printf '%s\n' 'A heading' '===' '2. Example list' '   ~~~markdown' \
    '   example' '    ~~~' '' "${format[0]}" "${format[2]}" > "$plan"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  if [ "$rc" != 0 ]; then printf 'Setext plus list refused actual risk declaration, rc %s: %s\n' "$rc" "$out"; exit 1; fi
  printf '%s\n' 'Notes `` literal' 'and <!-- here ``' '' "${format[0]}" "${format[2]}" > "$plan"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  if [ "$rc" != 0 ]; then printf 'multiline code span hid the risk declaration, rc %s: %s\n' "$rc" "$out"; exit 1; fi
  printf '%s\n' 'Notes <!--' "${format[0]}" "${format[2]}" > "$plan"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  if [ "$rc" != 0 ]; then printf 'ATX heading did not end the inline context, rc %s: %s\n' "$rc" "$out"; exit 1; fi
  printf '%s\n' "${format[0]}" 'Notes <!--' "${format[2]}" '-->' > "$plan"
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$dir" 2>&1)" || rc=$?
  [[ "$rc" == 1 && $out == *'missing risk rows or explicit no-risks declaration'* ]] \
    || { printf 'inline comment accepted a risk example, rc %s: %s\n' "$rc" "$out"; exit 1; }
  printf '%s\n\n%s\n' "${format[0]}" "${format[2]}" > "$plan"

  crlf="$dir/crlf"
  mkdir "$crlf" || exit 90
  awk '{ printf "%s\r\n", $0 }' "$dir/00-missao.md" > "$crlf/00-missao.md"
  cp "$plan" "$crlf/01-plano.md" || exit 90
  bash "$ROOT/tests/check-checkpoint.sh" --risks-required "$crlf" || exit 1
  mv "$crlf/01-plano.md" "$crlf/plan-evidence.md" || exit 90
  rc=0
  out="$(bash "$ROOT/tests/check-checkpoint.sh" --risks "$crlf" 2>&1)" || rc=$?
  [[ $rc -ne 0 && $out == *01-plano.md* ]] || { printf 'CRLF plan diagnostic rc %s: %s\n' "$rc" "$out"; exit 1; }

  printf '%s\n\n%s |\n|---|---|---|\n| fixture | low | verify |\n' \
    "${format[0]}" "${format[1]% |* |}" > "$plan"
  sed -i 's/^aprovacao: auto$/aprovacao:/' "$dir/00-missao.md"
  approval="$(git hash-object "$dir/00-missao.md")"
  rc=0
  out="$("$SDD" approve "$mission" 2>&1 <<< y)" || rc=$?
  [[ $rc -ne 0 && $out == *'01-plano.md:3:'* && $out == *'link column'* \
     && $(git hash-object "$dir/00-missao.md") == "$approval" ]] \
    || { printf 'approve rc %s: %s\n' "$rc" "$out"; exit 1; }
)

if RISK_LINKS_OUT="$(plan_risk_probe)"; then
  pass "new plans bind each risk to a check or a destination"
else
  fail "new plans bind each risk to a check or a destination" \
       "the gate checks exact IDs and deferrals, and approve refuses a missing link column" "$RISK_LINKS_OUT"
fi

post_switch_risk_probe() (
  local scratch mission=20260102-risk-at-destination branch dir dest rc=0 out
  scratch="$(mktemp -d "${TMPDIR:-/tmp}/sdd-risk-at-destination-XXXXXX")" || exit 90
  trap 'rm -rf -- "$scratch"' EXIT
  cd -- "$scratch" || exit 90
  branch="missao/$mission"
  dir="docs/handoffs/$mission"
  git init -qb main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config commit.gpgsign false &&
    mkdir -p .sdd "$dir" || exit 90
  printf 'PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nJIRA_ENABLED=false\nTEST_CMD=true\n' > .sdd/config.sh
  printf -- '---\nmissao: %s\nbranch: %s\naprovacao:\nrisk_links: v1\n---\n# Draft fixture\n' \
    "$mission" "$branch" > "$dir/00-missao.md"
  {
    sed -n '1p;2p' "$ROOT/templates/risk-links.pt-BR.txt"
    printf '|---|---|---|---|\n| fixture | low | verify | I1 |\n'
  } > "$dir/01-plano.md"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' \
    '| I1 | fixture | `echo ok` → `ok` | pending | — |' > "$dir/checkpoint.md"
  git add . && git commit -qm 'fixture: reviewed draft' &&
    git switch -qc "$branch" || exit 90
  sed -i 's/| I1 |/| I2 |/' "$dir/checkpoint.md"
  git commit -qam 'fixture: destination has another Check' && dest="$(git rev-parse HEAD)" &&
    git switch -q main || exit 90
  out="$("$SDD" approve "$mission" 2>&1 <<< y)" || rc=$?
  printf 'after checkout: rc %s, branch %s\n%s\n' "$rc" "$(git branch --show-current)" "$out"
  [[ "$rc" == 1 && $out == *"link 'I1' must name exactly one increment"* ]] &&
    [ "$(git branch --show-current)" = "$branch" ] && [ "$(git rev-parse HEAD)" = "$dest" ] &&
    [ -z "$(git status --porcelain)" ] && grep -qx 'aprovacao:' "$dir/00-missao.md"
)

if POST_SWITCH_RISK_OUT="$(post_switch_risk_probe)"; then
  pass "approval revalidates linked Checks in the destination branch"
else
  fail "approval revalidates linked Checks in the destination branch" \
       "a changed Check is refused after branch switch and approval remains empty" "$POST_SWITCH_RISK_OUT"
fi

# --- 1. the preview, and `n` as a real no-op.
#
# The refusal runs FIRST and on the SAME fixture the acceptance will run on: that is what makes the
# pair differential. A command that wrote the approval unconditionally — ignoring the answer — would
# satisfy every assertion about the written value below and die here, and a command that never
# wrote anything would die there. Neither half alone can tell the two apart.
#
# The preview is asserted in the same breath because refusing is only a decision if the human was
# shown what they were refusing: the title, the PLAN-AUTO evidence, the increments and the open
# questions. Approving blind is the manual edit with extra steps.
#
# Herestring, never `printf 'n' | sdd approve`: under `pipefail` that pipe returns 141 the moment
# the command stops reading, which would read as a failing runner. See check-pipefail.sh.
APPROVE_HEAD_0="$(git rev-parse HEAD)"
APPROVE_N_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 <<< "n" )"; APPROVE_N_RC=$?
# A bare Enter is the OTHER no, and the one the prompt's shape promises: `[y/N]` says out loud that
# the default is no. Feeding only "n" and "y" leaves that promise untested — an adversarial pass
# added `""` to the accept list and every clause here stayed green while a stray newline approved a
# plan in the human's name. It is the kit's only gate of human consent; the empty answer is the arm
# a careless `read` reaches first.
APPROVE_EMPTY_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 <<< "" )"; APPROVE_EMPTY_RC=$?
APPROVE_N_PHASE="$( cd "$FIX" && "$SDD" phase "$AM" 2>&1 )"
if [ "$APPROVE_N_RC" -eq 0 ] \
   && [ "$APPROVE_EMPTY_RC" -eq 0 ] \
   && ! grep -q 'approved: aprovacao' <<< "$APPROVE_EMPTY_OUT" \
   && grep -q 'portas & barras' <<< "$APPROVE_N_OUT" \
   && grep -q 'criterio-a-evidencia' <<< "$APPROVE_N_OUT" \
   && grep -q 'fatia-de-fixture' <<< "$APPROVE_N_OUT" \
   && grep -q 'pendencia-fixture-unica' <<< "$APPROVE_N_OUT" \
   && grep -qx 'aprovacao:' "$AMDIR/00-missao.md" \
   && [ "$(git rev-parse HEAD)" = "$APPROVE_HEAD_0" ] \
   && [ "$APPROVE_N_PHASE" = "PLAN" ]; then
  pass "sdd approve shows title, PLAN-AUTO, increments and open questions — and 'n' changes nothing"
else
  fail "sdd approve shows title, PLAN-AUTO, increments and open questions — and 'n' changes nothing" \
       "the four sections on screen, rc 0, frontmatter untouched, no commit, still PLAN" \
       "rc $APPROVE_N_RC, phase $APPROVE_N_PHASE, approval line '$(grep -m1 '^aprovacao:' "$AMDIR/00-missao.md")': $(tail -3 <<< "$APPROVE_N_OUT")"
fi

# --- 1b. no answer at all is not a "no" (issue #52).
#
# With stdin closed — a harness with no terminal, an empty pipe — `read` fails before a single
# character arrives, and the command used to print "not approved" with rc 0, exactly what a human
# who typed N gets. A caller could not tell "the human said no" from "nobody was asked". rc 66 is
# EX_NOINPUT, the sysexits family of the 75 the kit already answers for CHECKOUT-BUSY.
#
# Differential in the same outcome: the bare Enter (an answer, and a no) keeps rc 0 with "not
# approved", so the 66 is proven to belong to "no line at all" and not to "an empty answer".
APPROVE_EOF_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 </dev/null )"; APPROVE_EOF_RC=$?
APPROVE_EOF_PHASE="$( cd "$FIX" && "$SDD" phase "$AM" 2>&1 )"
APPROVE_ENTER_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 <<< "" )"; APPROVE_ENTER_RC=$?
if [ "$APPROVE_EOF_RC" -eq 66 ] \
   && grep -q 'no answer reached the prompt' <<< "$APPROVE_EOF_OUT" \
   && ! grep -q 'not approved' <<< "$APPROVE_EOF_OUT" \
   && grep -qx 'aprovacao:' "$AMDIR/00-missao.md" \
   && [ "$(git rev-parse HEAD)" = "$APPROVE_HEAD_0" ] \
   && [ "$APPROVE_EOF_PHASE" = "PLAN" ] \
   && [ "$APPROVE_ENTER_RC" -eq 0 ] \
   && grep -q 'not approved' <<< "$APPROVE_ENTER_OUT"; then
  pass "sdd approve with no answer at all exits 66 and writes nothing"
else
  fail "sdd approve with no answer at all exits 66 and writes nothing" \
       "rc 66, 'no answer reached the prompt', no 'not approved', nothing written, still PLAN; Enter still rc 0 'not approved'" \
       "rc $APPROVE_EOF_RC, phase $APPROVE_EOF_PHASE, Enter rc $APPROVE_ENTER_RC: $(tail -3 <<< "$APPROVE_EOF_OUT")"
fi

# --- 2. `y` writes humano-<today>, never `auto`, and the gate opens.
#
# `auto` is asserted ABSENT and not merely "humano- present": the two values share the gate's happy
# path, so a command that wrote `auto` would close the gate just the same and every rc-reading
# assertion would stay green — while the artifact now claims the PLAN-AUTO table was all ✅ when a
# human in fact typed y. House rule: the text of the right branch AND the absence of the other's
# marker.
#
# Everything except the FIRST `aprovacao:` line — the one in the frontmatter, the only line the
# write is allowed to touch. `grep -v '^aprovacao:'` would have been the obvious filter and is the
# wrong one: it also hides the copy the fixture body carries at column 0, which is precisely what a
# whole-file `sed 's/^aprovacao:.*/…/'` would rewrite. The filter that hides the defect from the
# assertion is the filter that makes the assertion decorative.
approval_stripped() { awk '!seen && /^aprovacao:/ { seen=1; next } { print }' "$1"; }
APPROVE_FILE_BEFORE="$(approval_stripped "$AMDIR/00-missao.md")"
# The mode rides along because the byte comparison below reads CONTENT and never metadata, and the
# write goes through a `mktemp` (0600) plus a `chmod --reference`. Drop that chmod and the approved
# artifact comes out readable only by whoever approved it — git tracks the exec bit alone, so the
# one property version control cannot show is the one nothing was measuring.
APPROVE_MODE_BEFORE="$(stat -c %a "$AMDIR/00-missao.md")"
APPROVE_DAY_0="$(date +%F)"
APPROVE_Y_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 <<< "y" )"; APPROVE_Y_RC=$?
APPROVE_DAY_1="$(date +%F)"
APPROVE_MODE_AFTER="$(stat -c %a "$AMDIR/00-missao.md")"
APPROVE_LINE="$(grep -m1 '^aprovacao:' "$AMDIR/00-missao.md")"
APPROVE_PHASE="$( cd "$FIX" && "$SDD" phase "$AM" 2>&1 )"
if [ "$APPROVE_Y_RC" -eq 0 ] \
   && { [ "$APPROVE_LINE" = "aprovacao: humano-$APPROVE_DAY_0" ] \
        || [ "$APPROVE_LINE" = "aprovacao: humano-$APPROVE_DAY_1" ]; } \
   && ! grep -q 'aprovacao:.*auto' "$AMDIR/00-missao.md" \
   && [ "$(approval_stripped "$AMDIR/00-missao.md")" = "$APPROVE_FILE_BEFORE" ] \
   && [ "$APPROVE_MODE_AFTER" = "$APPROVE_MODE_BEFORE" ] \
   && [ "$APPROVE_PHASE" != "PLAN" ]; then
  pass "sdd approve answered 'y' writes humano-<today>, never 'auto', and opens the PLAN gate"
else
  fail "sdd approve answered 'y' writes humano-<today>, never 'auto', and opens the PLAN gate" \
       "aprovacao: humano-$APPROVE_DAY_0, the rest of the file byte-identical, phase off PLAN" \
       "rc $APPROVE_Y_RC, phase $APPROVE_PHASE, line '$APPROVE_LINE', diff: $(diff <(printf '%s\n' "$APPROVE_FILE_BEFORE") <(approval_stripped "$AMDIR/00-missao.md") | head -4), out: $(tail -2 <<< "$APPROVE_Y_OUT")"
fi

# --- 2b. and it lands on the branch the plan declares (#156).
#
# The approve was the one door that commits and never read `branch:`: standing on `main`, it put
# `chore(missao)` into the base branch with the plan left behind as `??`. It now calls the SAME
# ensure_mission_branch the run calls, after the `y` and before the write. Three terms: HEAD is on
# the declared branch, the tip of `main` did not move, and the line before the question ANNOUNCES
# the switch instead of warning about the base branch — zero warnings, because an unconditional
# warn_if_on_base_branch would satisfy the first two terms and cry wolf on every approve.
APPROVE_Y_BRANCH="$(git branch --show-current)"
APPROVE_Y_MAIN="$(git rev-parse main)"
APPROVE_Y_WARN_N="$(grep -c 'you are on the base branch' <<< "$APPROVE_Y_OUT")"
APPROVE_Y_SAY_AT="$(awk '/approving switches to the branch/ { print NR; exit }' <<< "$APPROVE_Y_OUT")"
APPROVE_Y_ASK_AT="$(awk '/approve this plan/ { print NR; exit }' <<< "$APPROVE_Y_OUT")"
if [ "$APPROVE_Y_BRANCH" = "missao/20260102-approve" ] \
   && [ "$APPROVE_Y_MAIN" = "$APPROVE_HEAD_0" ] \
   && [ "$APPROVE_Y_WARN_N" -eq 0 ] \
   && [ -n "$APPROVE_Y_SAY_AT" ] && [ -n "$APPROVE_Y_ASK_AT" ] && [ "$APPROVE_Y_SAY_AT" -lt "$APPROVE_Y_ASK_AT" ]; then
  pass "sdd approve with JIRA off lands on the declared branch"
else
  fail "sdd approve with JIRA off lands on the declared branch" \
       "HEAD on missao/20260102-approve, main unmoved, the switch announced before the question, no base-branch warning" \
       "branch '$APPROVE_Y_BRANCH', main moved: $([ "$APPROVE_Y_MAIN" = "$APPROVE_HEAD_0" ] && echo no || echo yes), $APPROVE_Y_WARN_N warning(s), announced at ${APPROVE_Y_SAY_AT:-<none>}, asked at ${APPROVE_Y_ASK_AT:-<none>}"
fi

# --- 3. the commit: the mission directory, the conventional message, and no second one.
#
# `sdd approve` is the first thing in the runner that commits, so its blast radius is the assertion,
# from both sides (#156). It has to carry the WHOLE mission directory plus the file `adr:` names —
# exactly four paths here — because a plan approved with 01-plano.md and checkpoint.md left as `??`
# is a plan no commit carries, and its checkpoint.md half is one the next gate_REVIEW refuses as a
# dirty tree (since issue 115 that gate reads the round's files, checkpoint.md among them, and no
# longer 01-plano.md). The second call has to be a no-op even with an external edit — a human who
# runs it twice, or
# a script that retries, must not stack a second `chore(missao)` commit onto an approved plan; it is
# run while still ON the mission branch, because on `main` the directory no longer exists.
#
# The subject is ENGLISH with the pt-BR `missao` scope kept, and that is a deliberate departure from
# the pt-BR wording the grill wrote down in 00-missao.md (decision 2). Two reasons, both structural:
# the runner is kit surface installed into repos declaring any OUTPUT_LANG, and here it is the only
# writer — there is no session to write the message in the target language. tests/check-lang.sh
# measures that rule over bin/sdd, and the grill's phrasing carries one of its stopwords, so the
# original subject cannot be spelled in the runner at all. Recorded in the checkpoint notes.
APPROVE_SUBJECT="$(git log -1 --format=%s)"
# Captured into variables and read with herestrings below, never `git … | grep -q`: that pipe
# returns 141 when grep FINDS the line, and both assertions here are positive ones.
APPROVE_TOUCHED="$(git show --name-only --format= HEAD)"
APPROVE_STATUS="$(git status --porcelain)"
APPROVE_FILES="$(grep -c . <<< "$APPROVE_TOUCHED")"
# The mission directory's blast radius, next to the commit's. `frontmatter_write` mktemps INSIDE it,
# so a `cp` where the `mv` belongs leaves `00-missao.md.aBc123` sitting beside the artifacts —
# swept into the next `git add -A`, and read by every glob that walks that directory. The porcelain
# check above says what IS dirty and cannot say what else appeared.
#
# A glob and not `ls | grep -c .`: shellcheck refuses that pipe (SC2010) and the lint step is part
# of the suite, so the original spelling was red on arrival. The two count the same thing here —
# measured, 4 for the clean directory and 5 with a `00-missao.md.aBc123` beside it — and with no
# `nullglob` an empty directory leaves the pattern unexpanded at 1, which is not 3 either: the
# degradation this guards against keeps failing, and it fails closed.
APPROVE_DIR_ENTRIES=( "$AMDIR"/* )
APPROVE_DIR_N="${#APPROVE_DIR_ENTRIES[@]}"
APPROVE_HEAD_1="$(git rev-parse HEAD)"
echo "unrelated change after approval" >> file.txt
APPROVE_AGAIN_OUT="$( cd "$FIX" && "$SDD" approve "$AM" 2>&1 <<< "y" )"; APPROVE_AGAIN_RC=$?
if [ "$APPROVE_SUBJECT" = "chore(missao): plan $AM approved by the human" ] \
   && [ "$APPROVE_FILES" -eq 5 ] \
   && [ "$APPROVE_DIR_N" -eq 4 ] \
   && grep -qx "docs/handoffs/$AM/00-missao.md" <<< "$APPROVE_TOUCHED" \
   && grep -qx "docs/handoffs/$AM/01-plano.md" <<< "$APPROVE_TOUCHED" \
   && grep -qx "docs/handoffs/$AM/04-ancoras-aprovadas.json" <<< "$APPROVE_TOUCHED" \
   && jq -e '.anchors == []' "$AMDIR/04-ancoras-aprovadas.json" >/dev/null \
   && grep -qx "docs/handoffs/$AM/checkpoint.md" <<< "$APPROVE_TOUCHED" \
   && grep -qx "docs/adr/0001-approve-fixture.md" <<< "$APPROVE_TOUCHED" \
   && [ -z "$APPROVE_STATUS" ] \
   && grep -qF 'is already approved' <<< "$APPROVE_AGAIN_OUT" \
   && [ "$APPROVE_AGAIN_RC" -eq 0 ] \
   && [ "$(git rev-parse HEAD)" = "$APPROVE_HEAD_1" ]; then
  pass "sdd approve commits the mission directory and nothing else"
else
  fail "sdd approve commits the mission directory and nothing else" \
       "exactly the four mission artifacts, including the empty anchor receipt, and the declared ADR in the commit, and an already approved no-op" \
       "subject '$APPROVE_SUBJECT', $APPROVE_FILES file(s): ${APPROVE_TOUCHED//$'\n'/ · }, rc2 $APPROVE_AGAIN_RC, status: ${APPROVE_STATUS//$'\n'/ · }, second call: $(tail -2 <<< "$APPROVE_AGAIN_OUT")"
fi
# --- 3b. and the ADR it commits is accepted (item G of TODO.md).
#
# `sdd adr new` writes `proposed`, and the approve only put the file in its commit: in dotp-remake
# ADR 0012 stayed `proposed` until the REVIEW r1 of 3.4b found it and the DOCS phase edited it by
# hand. The approval commit now carries the status line as `accepted` — read from the COMMIT, not
# the tree, since the commit is the claim — and nothing else of the file changes. The control is a
# second mission whose ADR a human wrote `accepted`: it reaches its commit byte for byte. The first
# world is section 2's approve over the ADR `sdd adr new` wrote above (APPROVE_ADR_BORN).
APPROVE_ADR_COMMITTED="$(git show HEAD:docs/adr/0001-approve-fixture.md 2>/dev/null)" || true
APPROVE_ADR_STATUS="$(grep '^- \*\*Status\*\*:' <<< "$APPROVE_ADR_COMMITTED")" || true
git checkout -q -- file.txt
git checkout -q main
AC="20260103-approve-accepted"
mkdir -p "$FIX/docs/handoffs/$AC"
# On `main` the first mission's directory exists only on its branch, so it is read from there.
AC_MISSAO="$(git show "missao/$AM:docs/handoffs/$AM/00-missao.md" 2>/dev/null)" || true
sed -e "s/^missao: .*/missao: $AC/" -e "s|^branch: .*|branch: missao/$AC|" -e 's/^aprovacao: .*/aprovacao:/' \
    -e 's|^adr: .*|adr: docs/adr/0009-hand-accepted.md|' <<< "$AC_MISSAO" > "$FIX/docs/handoffs/$AC/00-missao.md"
printf '# Plano\n' > "$FIX/docs/handoffs/$AC/01-plano.md"
git show "missao/$AM:docs/handoffs/$AM/checkpoint.md" > "$FIX/docs/handoffs/$AC/checkpoint.md" 2>/dev/null || true
approval_fixture_risks "$FIX/docs/handoffs/$AC"
# `mkdir -p` again: docs/adr/ held only the first ADR, which now lives on that mission's branch, so
# git removed the directory with it when the checkout came back to main.
mkdir -p "$FIX/docs/adr"
printf '# ADR 0009 — hand accepted\n\n- **Status**: accepted (—, 2026-01-01)\n- **Spec**: TBD\n\nbody\n' \
  > "$FIX/docs/adr/0009-hand-accepted.md"
cp "$FIX/docs/adr/0009-hand-accepted.md" "$SDD_STATE_FIX/hand-accepted.expected"
AC_RC=0; AC_OUT="$( cd "$FIX" && "$SDD" approve "$AC" 2>&1 <<< "y" )" || AC_RC=$?
AC_SAME=no
# `-s` on the expected file first: a control whose ADR was never written would compare nothing.
[ -s "$SDD_STATE_FIX/hand-accepted.expected" ] && git show HEAD:docs/adr/0009-hand-accepted.md 2>/dev/null \
  | cmp -s - "$SDD_STATE_FIX/hand-accepted.expected" && AC_SAME=yes
AC_SUBJECT="$(git log -1 --format=%s)"
if [ "$APPROVE_ADR_BORN" = 1 ] \
   && grep -qx -- '- \*\*Status\*\*: accepted (—, [0-9-]*)' <<< "$APPROVE_ADR_STATUS" \
   && ! grep -qF 'proposed' <<< "$APPROVE_ADR_STATUS" \
   && [ "$(grep -c . <<< "$APPROVE_ADR_STATUS")" -eq 1 ] \
   && [ "$AC_RC" -eq 0 ] && [ "$AC_SUBJECT" = "chore(missao): plan $AC approved by the human" ] && [ "$AC_SAME" = yes ]; then
  pass "sdd approve turns the proposed ADR that adr: names into accepted, in the approval commit"
else
  fail "sdd approve turns the proposed ADR that adr: names into accepted, in the approval commit" \
       "the ADR sdd adr new wrote is proposed before, accepted in the approval commit; a hand-accepted ADR reaches its commit byte for byte" \
       "born proposed: ${APPROVE_ADR_BORN:-?}; committed status: '${APPROVE_ADR_STATUS:-<none>}'; control rc $AC_RC, subject '$AC_SUBJECT', byte for byte: $AC_SAME; out: $(tail -2 <<< "$AC_OUT")"
fi
git checkout -q main
# --- 3c. and it never rewrites an ADR outside the checkout (CodeRabbit on PR #391).
#
# The adr: value is read relative to the repo root, and nothing kept it there: `../x.md` and a path
# through a directory that is a symlink out of the tree both pass `[ -f ]`, so adr_accept rewrote
# the Status line of a file in another directory, after the approval was written, and the `git add`
# that refused the path came too late. With ADR_CHECK=off the PLAN gate does not read adr: either.
# Two worlds, each a mission of its own over a `proposed` ADR in a sibling directory of the repo:
# the traversal and the symlinked parent. The ADR stays byte for byte, the approval commit carries
# the mission and not the path, and the warning names the value.
OUTADR="$FIX.outside-adr"
mkdir -p "$OUTADR"
printf '# ADR 0010 — outside\n\n- **Status**: proposed (—, 2026-01-01)\n- **Spec**: TBD\n\nbody\n' \
  > "$OUTADR/0010-outside.md"
cp "$OUTADR/0010-outside.md" "$OUTADR.expected"
out_world() { # out_world <mission> <adr: value> → "rc:<n> same:<yes|no> committed:<n> warned:<0|1> subject:<0|1>"
  local m="$1" v="$2" rc=0 out same=no
  mkdir -p "$FIX/docs/handoffs/$m"
  case "$v" in
    docs/handoffs/*) ln -s "$OUTADR" "$FIX/docs/handoffs/$m/adr-out" ;;
  esac
  sed -e "s/^missao: .*/missao: $m/" -e "s|^branch: .*|branch: missao/$m|" -e 's/^aprovacao: .*/aprovacao:/' \
      -e "s|^adr: .*|adr: $v|" <<< "$AC_MISSAO" > "$FIX/docs/handoffs/$m/00-missao.md"
  printf '# Plano\n' > "$FIX/docs/handoffs/$m/01-plano.md"
  git show "missao/$AM:docs/handoffs/$AM/checkpoint.md" > "$FIX/docs/handoffs/$m/checkpoint.md" 2>/dev/null || true
  approval_fixture_risks "$FIX/docs/handoffs/$m"
  out="$( cd "$FIX" && "$SDD" approve "$m" 2>&1 <<< "y" )" || rc=$?
  # `-s` first: an expected file never written would compare nothing.
  [ -s "$OUTADR.expected" ] && cmp -s "$OUTADR/0010-outside.md" "$OUTADR.expected" && same=yes
  printf 'rc:%s same:%s committed:%s warned:%s subject:%s' "$rc" "$same" \
    "$(git show --name-only --format= HEAD | grep -cF '0010-outside')" \
    "$(grep -qF "adr: $v resolves outside the checkout" <<< "$out" && echo 1 || echo 0)" \
    "$([ "$(git log -1 --format=%s)" = "chore(missao): plan $m approved by the human" ] && echo 1 || echo 0)"
  cp "$OUTADR.expected" "$OUTADR/0010-outside.md"
  git checkout -q main 2>/dev/null || true
}
OUT_DOTDOT="$(out_world 20260103-approve-adr-dotdot "../${OUTADR##*/}/0010-outside.md")"
OUT_LINK="$(out_world 20260103-approve-adr-link docs/handoffs/20260103-approve-adr-link/adr-out/0010-outside.md)"
rm -f "$OUTADR.expected"
rm -rf "$OUTADR"
assert_eq "sdd approve leaves an ADR that resolves outside the checkout as it is, says so, and commits the mission without it" \
  "dotdot rc:0 same:yes committed:0 warned:1 subject:1 · link rc:0 same:yes committed:0 warned:1 subject:1" \
  "dotdot $OUT_DOTDOT · link $OUT_LINK"
# Back to `main` for every block below: the directories and the ADRs leave with the branches they
# now live on.
git checkout -q main

# --- 3a. and it stops sending the human to a gate that is still shut.
#
# `cmd_approve` asked gate_PLAN ONCE, at the top, and bailed only on `missing *`. Every other
# reason the gate can hold — and it can hold several that approving does not touch — was carried
# straight past the commit into `next: sdd run`. The reproduction is literally the pilot's config:
# JIRA_ENABLED=true with `versao:` still a placeholder. Approve writes the approval, commits, says
# "next: sdd run", and the very next `sdd why` refuses for `versao:`. Every new reason gate_PLAN
# learns inherits the defect for free, which is why the fix re-ASKS the gate instead of adding a
# second condition here.
#
# DIFFERENTIAL, and it has to be: an "improvement" that simply deleted the `next:` line would satisfy
# the shut half and break nothing else in this file. The two outputs are compared against each other
# — the same command, one gate open and one shut — so neither arm can be reached by accident.
SHUT="20260103-approve-shut"
SHUTDIR="$FIX/docs/handoffs/$SHUT"
mkdir -p "$SHUTDIR"
cat > "$SHUTDIR/00-missao.md" <<'EOF'
---
missao: 20260103-approve-shut
titulo: the gate holds for a reason approving does not touch
data: 2026-01-03
versao: <versao>
branch: missao/20260103-approve-shut
aprovacao:
ddd: n/a
---

# Mission fixture
EOF
printf '# Plano
' > "$SHUTDIR/01-plano.md"
cat > "$SHUTDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
EOF
approval_fixture_risks "$SHUTDIR"
SHUT_CONFIG_HEAD="$(git rev-parse HEAD)"
sed -i 's/^JIRA_ENABLED=false/JIRA_ENABLED=true/' .sdd/config.sh
git add -f -- .sdd/config.sh && git commit -qm 'fixture: enable Jira before approval' || exit 1
SHUT_OUT="$( cd "$FIX" && "$SDD" approve "$SHUT" 2>&1 <<< "y" )"; SHUT_RC=$?
SHUT_LINE="$(grep -m1 '^aprovacao:' "$SHUTDIR/00-missao.md")"
SHUT_WHY="$( cd "$FIX" && "$SDD" why "$SHUT" 2>&1 )"

# Composed into one string so the red names which term went wrong. Four terms, and each is a
# different way the fix could be wrong: the approval still has to be WRITTEN (a fix that refused to
# approve would be worse than the bug), the next step must be absent, the gate's own reason must be
# on screen, and the OPEN case must still print the next step.
shut_got="$(printf 'rc=%s written=%s next=%s reason=%s open_still_says_next=%s' \
  "$SHUT_RC" \
  "$([ -n "$SHUT_LINE" ] && [[ $SHUT_LINE == aprovacao:\ humano-* ]] && echo yes || echo NO)" \
  "$(grep -q "next: sdd run" <<< "$SHUT_OUT" && echo printed || echo absent)" \
  "$(grep -q "versao:" <<< "$SHUT_OUT" && echo named || echo MISSING)" \
  "$(grep -q "next: sdd run" <<< "$APPROVE_Y_OUT" && echo yes || echo NO)")"
assert_eq "approve with the gate still shut prints the gate's reason, not 'next: sdd run'" \
  "rc=0 written=yes next=absent reason=named open_still_says_next=yes" "$shut_got"
# The floor under the whole block: the reason really is one approving cannot fix, so the arm being
# measured is the arm the comment names. Read from `sdd why`, the reader that owns the question.
assert_eq "and the reason really is one approving does not touch" \
  "versao" "$(grep -qF 'versao' <<< "$SHUT_WHY" && printf 'versao')"
# Back to `main`, and the directory goes with the branch. `branch:` here is real, so the approve
# switched to missao/20260103-approve-shut and committed the directory THERE (the trigger is the
# field, not JIRA_ENABLED). A `rm -rf` would leave tracked deletions behind, and every block below
# would then run on this branch with a dirty tree.
git checkout -q main
git reset -q --keep "$SHUT_CONFIG_HEAD" || exit 1

# --- 3b. the declared branch already exists and carries ANOTHER plan.
#
# A mission of its own: the branch of $AM exists after 2b, so it cannot be the world where the
# branch is taken. The destination carries plan A, the tree carries plan B, and the human answers
# `y`. The approve refuses with ensure_mission_branch's own `die`, and refuses BEFORE writing: the
# approval would otherwise sit in a 00-missao.md the branch never got, and the frontmatter must
# still read `aprovacao:` empty. Both tips and the current branch are unmoved. The rc alone is
# shared with every other `die` here, so the sentence the switch dies with is demanded too.
TK="20260104-approve-taken"
TKDIR="$FIX/docs/handoffs/$TK"
tk_mission() {
  mkdir -p "$TKDIR"
  cat > "$TKDIR/00-missao.md" <<'EOF'
---
missao: 20260104-approve-taken
titulo: fixture — the declared branch already carries another plan
aprovacao:
branch: missao/20260104-approve-taken
---
# Mission
EOF
  printf '# Plano %s\n' "$1" > "$TKDIR/01-plano.md"
  cat > "$TKDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
  approval_fixture_risks "$TKDIR"
}
git checkout -q -b missao/20260104-approve-taken
tk_mission A
git add -- "docs/handoffs/$TK" && git commit -qm "fixture: plan A on the declared branch" >/dev/null
git checkout -q main
tk_mission B
TK_MAIN_0="$(git rev-parse main)"
TK_BRANCH_0="$(git rev-parse missao/20260104-approve-taken)"
TK_OUT="$( cd "$FIX" && "$SDD" approve "$TK" 2>&1 <<< "y" )"; TK_RC=$?
TK_CURRENT="$(git branch --show-current)"
if [ "$TK_RC" -ne 0 ] \
   && grep -q 'differ or are missing on the destination branch' <<< "$TK_OUT" \
   && grep -qx 'aprovacao:' "$TKDIR/00-missao.md" \
   && [ "$TK_CURRENT" = "main" ] \
   && [ "$(git rev-parse main)" = "$TK_MAIN_0" ] \
   && [ "$(git rev-parse missao/20260104-approve-taken)" = "$TK_BRANCH_0" ]; then
  pass "sdd approve refuses a declared branch that carries another plan"
else
  fail "sdd approve refuses a declared branch that carries another plan" \
       "rc != 0 with 'differ or are missing on the destination branch', aprovacao: still empty, still on main, both tips unmoved" \
       "rc $TK_RC, on '$TK_CURRENT', line '$(grep -m1 '^aprovacao:' "$TKDIR/00-missao.md")', out: $(tail -2 <<< "$TK_OUT")"
fi
rm -rf "$TKDIR"

# --- 3c. Approval points to the checkout from which TICKET will cut the branch.
#
# Use a configured base other than main. The placeholder and empty field both leave the branch
# to TICKET. A refusal leaves the plan and Git alone. An explicit yes beside the warning still
# commits the whole mission on the current branch.
git checkout -qb approve-integration || exit 1
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/; s/^DEFAULT_BRANCH="main"$/DEFAULT_BRANCH="approve-integration"/' .sdd/config.sh
git add -f -- .sdd/config.sh && git commit -qm 'fixture: enable Jira on a custom approval base' || exit 1
PH="20260105-approve-placeholder"
PHDIR="$FIX/docs/handoffs/$PH"
mkdir -p "$PHDIR"
cat > "$PHDIR/00-missao.md" <<'EOF'
---
missao: 20260105-approve-placeholder
titulo: fixture — the branch is not named yet
aprovacao:
versao: 0.1.0
branch: <tipo>/<chave>-<slug>
---
# Mission
EOF
printf '# Plano\n' > "$PHDIR/01-plano.md"
cat > "$PHDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$PHDIR"
PH_PATH="docs/handoffs/$PH"
PH_ARTIFACTS=("$PHDIR/00-missao.md" "$PHDIR/01-plano.md" "$PHDIR/checkpoint.md")
ph_plan_content() {
  sed 's/^aprovacao: .*/aprovacao:/' "$PHDIR/00-missao.md" | git hash-object --stdin
  git hash-object "$PHDIR/01-plano.md" "$PHDIR/checkpoint.md"
}
PH_HEAD_0="$(git rev-parse HEAD)"
PH_BASE_BEFORE="$(git status --porcelain --untracked-files=all)"
PH_BASE_CONTENT="$(git hash-object "${PH_ARTIFACTS[@]}")"
PH_BASE_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "n" )"; PH_BASE_RC=$?
if [ "$PH_BASE_RC" -eq 0 ] && grep -qF 'not approved' <<< "$PH_BASE_OUT" \
   && ! grep -qE 'you are on the base branch|TICKET cuts from' <<< "$PH_BASE_OUT"; then
  pass "approval on the configured base is quiet when TICKET will cut the branch"
else
  fail "approval on the configured base is quiet when TICKET will cut the branch" \
       "rc 0 after n and no branch warning" "rc $PH_BASE_RC, $PH_BASE_OUT"
fi
assert_eq "declining approval on the configured base preserves the plan and git state" \
  "$PH_HEAD_0 approve-integration $PH_BASE_BEFORE $PH_BASE_CONTENT" \
  "$(git rev-parse HEAD) $(git branch --show-current) $(git status --porcelain --untracked-files=all) $(git hash-object "${PH_ARTIFACTS[@]}")"

git checkout -qb approve-side || exit 1
sed -i 's/^branch: .*/branch:/' "$PHDIR/00-missao.md"
PH_BEFORE="$(git status --porcelain --untracked-files=all)"
PH_SIDE_CONTENT="$(git hash-object "${PH_ARTIFACTS[@]}")"
PH_SIDE_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "n" )"; PH_SIDE_RC=$?
PH_WARN_AT="$(awk '/warn .*approve-side.*approve-integration.*TICKET cuts from.*may not carry this plan/ { print NR; exit }' <<< "$PH_SIDE_OUT")"
PH_ASK_AT="$(awk '/approve this plan/ { print NR; exit }' <<< "$PH_SIDE_OUT")"
if [ "$PH_SIDE_RC" -eq 0 ] && grep -qF 'not approved' <<< "$PH_SIDE_OUT" \
   && [ "$(grep -cF 'TICKET cuts from' <<< "$PH_SIDE_OUT")" -eq 1 ] \
   && [ -n "$PH_WARN_AT" ] && [ -n "$PH_ASK_AT" ] && [ "$PH_WARN_AT" -lt "$PH_ASK_AT" ]; then
  pass "approval off the base warns before the prompt where TICKET cuts and why the plan is at risk"
else
  fail "approval off the base warns before the prompt where TICKET cuts and why the plan is at risk" \
       "rc 0 after n and one warning before the prompt naming both branches and the risk" "rc $PH_SIDE_RC, $PH_SIDE_OUT"
fi
assert_eq "declining approval leaves the tip, branch and pending artifacts alone" \
  "$PH_HEAD_0 approve-side $PH_SIDE_CONTENT $PH_BEFORE" \
  "$(git rev-parse HEAD) $(git branch --show-current) $(git hash-object "${PH_ARTIFACTS[@]}") $(git status --porcelain --untracked-files=all)"

PH_CODEX_OUT="$( PHASE_ENGINE=codex "$SDD" approve "$PH" 2>&1 <<< "n" )"; PH_CODEX_RC=$?
assert_eq "Codex approval does not promise a branch cut by TICKET" "0 1 0" \
  "$PH_CODEX_RC $(grep -cF 'not approved' <<< "$PH_CODEX_OUT") $(grep -cF 'TICKET cuts from' <<< "$PH_CODEX_OUT")"

printf -- '---\nstatus: done\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$PHDIR/10-ticket.md"
PH_ASSIGNED_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "n" )"; PH_ASSIGNED_RC=$?
assert_eq "approval with an existing TICKET handoff does not warn about the cut" "0 1 0" \
  "$PH_ASSIGNED_RC $(grep -cF 'not approved' <<< "$PH_ASSIGNED_OUT") $(grep -cF 'TICKET cuts from' <<< "$PH_ASSIGNED_OUT")"
rm "$PHDIR/10-ticket.md"

sed -i 's/^branch:$/branch: approve-side/' "$PHDIR/00-missao.md"
PH_DECLARED_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "n" )"; PH_DECLARED_RC=$?
assert_eq "approval on the declared mission branch has no TICKET warning or switch announcement" "0 1 0" \
  "$PH_DECLARED_RC $(grep -cF 'not approved' <<< "$PH_DECLARED_OUT") $(grep -cE 'TICKET cuts from|approving switches to the branch' <<< "$PH_DECLARED_OUT")"

sed -i 's/^branch: approve-side$/branch: <tipo>/' "$PHDIR/00-missao.md"
PH_SIDE_CONTENT="$(ph_plan_content)"
PH_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "y" )"; PH_RC=$?
PH_CURRENT="$(git branch --show-current)"
PH_TOUCHED="$(git show --name-only --format= HEAD)"
PH_PARENT="$(git rev-parse HEAD~1 2>/dev/null || true)"
if [ "$PH_RC" -eq 0 ] \
   && [ "$PH_CURRENT" = "approve-side" ] \
   && [ "$PH_PARENT" = "$PH_HEAD_0" ] \
   && [ "$(git rev-parse approve-integration)" = "$PH_HEAD_0" ] \
   && [ "$(grep -c . <<< "$PH_TOUCHED")" -eq 4 ] \
   && grep -qx "docs/handoffs/$PH/00-missao.md" <<< "$PH_TOUCHED" \
   && grep -qx "docs/handoffs/$PH/01-plano.md" <<< "$PH_TOUCHED" \
   && grep -qx "docs/handoffs/$PH/04-ancoras-aprovadas.json" <<< "$PH_TOUCHED" \
   && grep -qx "docs/handoffs/$PH/checkpoint.md" <<< "$PH_TOUCHED" \
   && grep -q '^aprovacao: humano-' "$PHDIR/00-missao.md"; then
  pass "approval with a placeholder branch and yes commits the whole directory on the current branch"
else
  fail "approval with a placeholder branch and yes commits the whole directory on the current branch" \
       "rc 0, one commit with all four artifacts on approve-side, configured base unmoved" \
       "rc $PH_RC, on '$PH_CURRENT', files: ${PH_TOUCHED//$'\n'/ · }, out: $PH_OUT"
fi
assert_eq "approval on the current branch commits the original plan and checkpoint" \
  "$PH_SIDE_CONTENT 0" "$(ph_plan_content) $(git diff --quiet HEAD -- "$PHDIR"; printf '%s' "$?")"
PH_CODEX_WHY="$( PHASE_ENGINE=codex "$SDD" why "$PH" PLAN 2>&1 )"
assert_eq "the approved placeholder still requires a real mission branch for Codex" "1" \
  "$(grep -cF 'Codex requires a real mission branch in 00-missao.md' <<< "$PH_CODEX_WHY")"

PH_SIDE_HEAD="$(git rev-parse HEAD)"
git checkout -q approve-integration && mkdir -p "$PHDIR" || exit 1
git show "$PH_SIDE_HEAD:$PH_PATH/00-missao.md" | sed 's/^aprovacao: .*/aprovacao:/' > "$PHDIR/00-missao.md" || exit 1
git show "$PH_SIDE_HEAD:$PH_PATH/01-plano.md" > "$PHDIR/01-plano.md" || exit 1
git show "$PH_SIDE_HEAD:$PH_PATH/checkpoint.md" > "$PHDIR/checkpoint.md" || exit 1
PH_BASE_CONTENT="$(ph_plan_content)"
PH_BASE_OUT="$( PHASE_ENGINE=claude "$SDD" approve "$PH" 2>&1 <<< "y" )"; PH_BASE_RC=$?
if [ "$PH_BASE_RC" -eq 0 ] \
   && [ "$(git branch --show-current)" = approve-integration ] \
   && [ "$(git show -s --format=%P HEAD)" = "$PH_HEAD_0" ] \
   && [ "$(git rev-parse approve-side)" = "$PH_SIDE_HEAD" ] \
   && [ "$(ph_plan_content)" = "$PH_BASE_CONTENT" ] \
   && [ "$(git ls-files -- "${PH_ARTIFACTS[@]}" | wc -l)" -eq 3 ] \
   && git diff --quiet HEAD -- "$PHDIR" \
   && grep -q '^aprovacao: humano-' "$PHDIR/00-missao.md" \
   && ! grep -qE 'you are on the base branch|TICKET cuts from' <<< "$PH_BASE_OUT"; then
  pass "approval on the configured base commits the plan there without a warning"
else
  fail "approval on the configured base commits the plan there without a warning" \
       "rc 0 on approve-integration, original parent and plan, side tip preserved, no warning" \
       "rc $PH_BASE_RC, $PH_BASE_OUT"
fi
git checkout -q main || exit 1

# --- 4. the mission whose frontmatter has no `aprovacao:` key at all.
#
# Deliberately NOT prefixed `sdd approve `: that string is I1's Check in checkpoint.md, and an
# assertion that inflates it turns a contract into a coincidence.
#
# TWO guards of `cmd_approve` are written for this state and NEITHER had a fixture that reached it,
# because all five approve fixtures above ship the key inside the frontmatter:
#
#   - the `inside &&` scope of frontmatter_write, which is what keeps the write inside the first
#     `---` block. The fixture above carries a body copy of `aprovacao:` on purpose, but the
#     frontmatter copy always comes FIRST and `!written` stops there, so the scope guard is never
#     the thing that decides. Measured: deleting `inside && ` left check-gates.sh at 82 `ok`, rc 0,
#     and the whole suite green — while the command silently rewrote mission prose.
#   - the read-back before the commit, which exists precisely because an absent key makes
#     frontmatter_write a no-op by design, and committing that would be an approval approving
#     nothing.
#
# The probe is the FILE BYTES, not the rc: with the key absent both the scoped and the unscoped
# write end at the same `die` (frontmatter() cannot see a body line either way), so rc 1 and "no
# commit" are shared by the defect and the fix. What separates them is whether the body survived.
# The rc and HEAD ride along anyway, as the read-back guard's own half: drop that `die` and this
# assertion fails on the commit that should not exist.
NK="20260102-nokey"
NKDIR="$FIX/docs/handoffs/$NK"
mkdir -p "$NKDIR"
cat > "$NKDIR/00-missao.md" <<'EOF'
---
missao: 20260102-nokey
titulo: a mission whose frontmatter never declared the key
---

# Mission fixture

aprovacao: quoted in the body and nowhere else — the write must not reach this line
EOF
printf '# Plano\n' > "$NKDIR/01-plano.md"
cat > "$NKDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia-de-fixture | `true` → 0 | pending | — |
EOF
approval_fixture_risks "$NKDIR"
NK_BEFORE="$(cat "$NKDIR/00-missao.md")"
NK_HEAD_0="$(git rev-parse HEAD)"
NK_OUT="$( cd "$FIX" && "$SDD" approve "$NK" 2>&1 <<< "y" )"; NK_RC=$?
NK_AFTER="$(cat "$NKDIR/00-missao.md")"
NK_DIR_ENTRIES=( "$NKDIR"/* )
if [ "$NK_RC" -eq 1 ] \
   && [ "$NK_AFTER" = "$NK_BEFORE" ] \
   && [ "${#NK_DIR_ENTRIES[@]}" -eq 3 ] \
   && [ "$(git rev-parse HEAD)" = "$NK_HEAD_0" ] \
   && grep -q "aprovacao" <<< "$NK_OUT"; then
  pass "approve refuses a mission whose frontmatter has no aprovacao: key, and never touches the body"
else
  fail "approve refuses a mission whose frontmatter has no aprovacao: key, and never touches the body" \
       "rc 1, the file byte-identical, three files in the directory, HEAD unmoved" \
       "rc $NK_RC, changed: $(diff <(printf '%s\n' "$NK_BEFORE") <(printf '%s\n' "$NK_AFTER") | head -4), ${#NK_DIR_ENTRIES[@]} file(s): $(tail -2 <<< "$NK_OUT")"
fi

# --- 5. the mission whose plan is not on disk at all ------------------------
#
# `cmd_approve` opens by asking gate_PLAN and dying when the reason starts with `missing `. Until
# this fixture NO world reached that guard: all five approve missions above ship the three
# artifacts, so replacing the `die` with a no-op left this file green — and the command went on to
# print a preview, write `aprovacao: humano-<today>` and commit it, over a mission that is one
# file. The next `sdd run` then opens an EXEC session with no plan and no increments to execute.
#
# THE rc IS NOT THE ASSERTION. `die` ends in rc 1 and so does half this file; what separates the
# guard from its absence is that the artifact and HEAD are untouched, and that the refusal NAMES
# the file that is missing. The name is load-bearing rather than cosmetic: the guard exists to
# hand the human gate_PLAN's OWN diagnosis, and a die that reworded it — or that fired on some
# other reason — would leave the human hunting for which of the three artifacts to write. The
# whole `sdd approve` block is built on GATE_WHY being read and never restated.
#
# Deliberately a SIXTH mission and not a `rm` on one of the five: they are walked in order, and
# assertion 3 reads the directory of $AM as its own blast radius.
NP="20260102-noplan"
NPDIR="$FIX/docs/handoffs/$NP"
mkdir -p "$NPDIR"
cat > "$NPDIR/00-missao.md" <<'EOF'
---
missao: 20260102-noplan
titulo: a mission whose plan was never written
aprovacao:
---

# Mission fixture
EOF
NP_BEFORE="$(cat "$NPDIR/00-missao.md")"
NP_HEAD_0="$(git rev-parse HEAD)"
# `y` on purpose, and it is what makes the world adversarial: the human is answering YES, so the
# only thing between this mission and an approval is the guard under test.
NP_OUT="$( cd "$FIX" && "$SDD" approve "$NP" 2>&1 <<< "y" )"; NP_RC=$?
NP_AFTER="$(cat "$NPDIR/00-missao.md")"
NP_DIR_ENTRIES=( "$NPDIR"/* )
if [ "$NP_RC" -eq 1 ] \
   && [ "$NP_AFTER" = "$NP_BEFORE" ] \
   && [ "${#NP_DIR_ENTRIES[@]}" -eq 1 ] \
   && [ "$(git rev-parse HEAD)" = "$NP_HEAD_0" ] \
   && grep -q '01-plano.md' <<< "$NP_OUT" \
   && ! grep -q 'aprovacao: humano-' "$NPDIR/00-missao.md"; then
  pass "covered: approve refuses a mission whose plan is not on disk, naming the missing artifact"
else
  fail "covered: approve refuses a mission whose plan is not on disk, naming the missing artifact" \
       "rc 1 naming 01-plano.md, the file byte-identical, one file in the directory, HEAD unmoved" \
       "rc $NP_RC, ${#NP_DIR_ENTRIES[@]} file(s), changed: $(diff <(printf '%s\n' "$NP_BEFORE") <(printf '%s\n' "$NP_AFTER") | head -4), out: $(tail -2 <<< "$NP_OUT")"
fi

# --- the declared mission branch -------------------------------------------
echo "== the declared mission branch =="
# `branch:` shipped in templates/missao.md from the start and NOTHING in the runner ever read it.
# The plan declared where the mission's commits belong and the human was the only one honouring it,
# by hand, before every run. In the SQ-97 pilot that hand-off failed once and five phases committed
# into someone else's branch — 16 commits and a `rebase --onto` to undo.
#
# These three assertions run a REAL (non-dry) `sdd run`, for the same reason assert_jidoka does and
# with the same safety: the mission below carries a `blocked` increment, so the runner escalates
# before reaching any `run_phase`, and the claude stub at the top of this file turns a broken
# ordering into a loud failure instead of a spent token. Checking a branch out is a mutation of the
# working tree, which is exactly what `--dry-run` promises not to do — so the first assertion is a
# PAIR, projection against real run, and the guard cannot be deleted without one half dying.
BM="20260103-branch"
BMDIR="$FIX/docs/handoffs/$BM"
mkdir -p "$BMDIR"
: > "$BMDIR/01-plano.md"
# `blocked`, so `sdd run` escalates on the spot: the branch decision happens before the gates, and
# this fixture only ever needs the runner to get that far.
cat > "$BMDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | one slice | `true` → 0 | blocked | — |
EOF
# branch_mission <value of the `branch:` key> — the ONE thing that varies between the cases below.
#
# printf and not a heredoc, because one of the callers passes a value read out of
# templates/missao.md: an unquoted heredoc expands `$` and backticks, so the day someone writes a
# backtick into that placeholder this fixture would EXECUTE it. Quoting the delimiter would kill
# the expansion and the parameter with it.
#
# The optional second argument is one more frontmatter line — case 3 needs `versao:` for its JIRA-on
# world, and nothing else passes it.
branch_mission() {
  printf -- '---\nmissao: %s\naprovacao: auto\nbranch: %s\n%s---\n# Mission fixture\n' \
    "$BM" "$1" "${2:+$2$'\n'}" > "$BMDIR/00-missao.md"
}

# The line the runner prints when it really does switch. It is asserted PRESENT here and ABSENT in
# case 3, and the pair is the point: a lone absence assertion is satisfied by a runner that never
# announces anything at all, which is how a "silent no-op" check goes vacuous without a word. Both
# halves read the same variable so neither can drift into measuring a different line.
BRANCH_LINE='branch: .* → '

# --- 1. the declared branch exists: check it out — and never in a dry run.
git branch missao/20260103-existing
branch_mission "missao/20260103-existing"
git add "$BMDIR/00-missao.md" "$BMDIR/01-plano.md" "$BMDIR/checkpoint.md"
git commit -qm "branch fixture: mission carried by both branches"
git branch -f missao/20260103-existing HEAD
git checkout -q main
BR_DRY_OUT="$( cd "$FIX" && "$SDD" run --dry-run "$BM" 2>&1 )"; BR_DRY_RC=$?
BR_DRY_AT="$(git branch --show-current)"
BR_RUN_S0="$(stub_sessions)"
BR_RUN_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_RUN_RC=$?
BR_RUN_S1="$(stub_sessions)"
BR_RUN_AT="$(git branch --show-current)"
# The switch has to reach the TRAIL as well as the working tree. pipeline.log is where a human (and
# the kaizen judge) reconstructs what a run did, and a checkout is the single event most likely to
# be asked about afterwards — "which branch did phase three commit into?". Asserted here rather
# than in its own case because it is the same event: a switch nobody recorded is half a switch.
BR_LOG="$FIX/.sdd/logs/$BM/pipeline.log"
BR_LOG_LINES="$(grep -c 'BRANCH  main -> missao/20260103-existing' "$BR_LOG" 2>/dev/null || true)"
if [ "$BR_DRY_AT" = "main" ] \
   && [ "$BR_RUN_AT" = "missao/20260103-existing" ] \
   && [ "$BR_DRY_RC" = "$BR_RUN_RC" ] \
   && [ "$BR_LOG_LINES" = "1" ] \
   && grep -qF "branch: main → missao/20260103-existing" <<< "$BR_RUN_OUT" \
   && ! grep -qE "$BRANCH_LINE" <<< "$BR_DRY_OUT" \
   && [ "$BR_RUN_S1" = "$BR_RUN_S0" ]; then
  pass "branch declared and already there: sdd run checks it out, logs it, and a dry run does neither"
else
  fail "branch declared and already there: sdd run checks it out, logs it, and a dry run does neither" \
       "still on main after the projection, on missao/20260103-existing after the run, same rc, one BRANCH line" \
       "dry: $BR_DRY_AT (rc $BR_DRY_RC) · run: $BR_RUN_AT (rc $BR_RUN_RC) · BRANCH lines: $BR_LOG_LINES: $(tail -2 <<< "$BR_RUN_OUT")"
fi

# --- 2. the declared branch does not exist: created from the CURRENT branch, not from the base.
#
# The distinction is the whole assertion, and a fixture standing on `main` could not make it: both
# behaviours would produce the same tip. So the run starts from a branch carrying a commit that
# exists NOWHERE else, and the new branch has to carry it too. `main` is asserted NOT to contain it
# in the same breath — that is what keeps the check from passing on a fixture where every branch
# happens to share a tip. The direction matters because the plan's own commit lives on the branch
# the human is standing on when they run: cutting from the base would leave it behind.
git checkout -q -b missao/20260103-source
echo "a commit that lives only off the base branch" > branch-source-marker.txt
git add branch-source-marker.txt
git commit -qm "branch fixture: a commit that exists only off main"
BR_SOURCE_TIP="$(git rev-parse HEAD)"
branch_mission "missao/20260103-created"
BR_NEW_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_NEW_RC=$?
BR_NEW_AT="$(git branch --show-current)"
BR_NEW_TIP="$(git rev-parse HEAD)"
BR_MAIN_HAS_SOURCE=0
git merge-base --is-ancestor "$BR_SOURCE_TIP" main 2>/dev/null && BR_MAIN_HAS_SOURCE=1
if [ "$BR_NEW_AT" = "missao/20260103-created" ] \
   && [ "$BR_NEW_TIP" = "$BR_SOURCE_TIP" ] \
   && [ "$BR_MAIN_HAS_SOURCE" -eq 0 ] \
   && [ "$BR_NEW_RC" = "$BR_RUN_RC" ]; then
  pass "branch declared and absent: created from the CURRENT branch, never from the base"
else
  fail "branch declared and absent: created from the CURRENT branch, never from the base" \
       "on missao/20260103-created, tip $BR_SOURCE_TIP (a commit main does not have)" \
       "at $BR_NEW_AT, tip $BR_NEW_TIP, main-has-source $BR_MAIN_HAS_SOURCE, rc $BR_NEW_RC: $(tail -2 <<< "$BR_NEW_OUT")"
fi

# --- 3. the two silent no-ops: the placeholder, and a run already on the declared branch.
#
# templates/missao.md ships a `<...>` placeholder in `branch:` while the name is still unknown, and
# it is not a branch name: git rejects both the `<` and the spaces. A runner that tried would `die`
# and take the whole pipeline with it — so the branch COUNT is asserted alongside the name, because
# "no switch happened" and "no branch was created" are two different failures and only one of them
# shows up in `--show-current`.
#
# The value is READ from the template instead of spelled here, and that bought two things the day
# it was written. The plan for this increment quoted a placeholder the kit does not ship — reading
# the file is what caught it — and a literal would have frozen today's wording into a sensor that
# keeps passing after the template moves on. It also keeps this file free of the Portuguese that
# tests/check-lang.sh forbids on kit surface: the template is artifact prose in OUTPUT_LANG, a
# sensor is not.
#
# The second half is what keeps the same-branch short-circuit honest. Dropping it breaks nothing
# visible: `git checkout` onto the branch you are already on succeeds. What it produces is a run
# that ANNOUNCES a switch that never happened and appends a BRANCH line to pipeline.log every lap
# — a false entry in the audit trail, which is the one thing this repo's gates exist to refuse. So
# both no-ops are asserted SILENT, not merely harmless, and the announcement line is the probe.
# awk with index()/substr() and never a negated class: the awk of this house is mawk, which negates
# BYTES, and a placeholder carrying a curved quote or a dash would silently fall out of the match.
BR_PLACEHOLDER="$(awk '/^branch: / { print substr($0, index($0, ":") + 2); exit }' "$ROOT/templates/missao.md")"
# Without this the whole case degrades in silence: an empty value is a DIFFERENT no-op (the empty
# guard, not the placeholder guard), so a template that stopped shipping a `<...>` here would leave
# the assertion passing while measuring nothing at all.
case "$BR_PLACEHOLDER" in
  '<'*) ;;
  *) fail "SENSOR-BROKEN: the placeholder case reads templates/missao.md" \
          "a <...> placeholder in the template's branch: key" "'$BR_PLACEHOLDER'" ;;
esac
# The placeholder is a legal state in ONE world only: with JIRA on, where the TICKET phase is the
# one that fills it. With JIRA off gate_PLAN refuses it (gap 2 of portability), so this regime
# runs with JIRA on, `versao:` filled and a 10-ticket.md in the active sprint that declares no
# branch of its own — the gates then reach the same `blocked` Jidoka as case 1, and the rc still
# compares. Back to JIRA off right after, for the same-branch half and everything below.
sed -i 's/^JIRA_ENABLED=false/JIRA_ENABLED=true/' .sdd/config.sh
printf -- '---\nfase: TICKET\nstatus: done\nissue: FX-1\nsprint: Sprint 1\n---\n' > "$BMDIR/10-ticket.md"
branch_mission "$BR_PLACEHOLDER" "versao: 0.1.0"
BR_PH_BEFORE="$(git branch --show-current)"
BR_PH_LIST_BEFORE="$(git branch --list)"
BR_PH_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_PH_RC=$?
BR_PH_AFTER="$(git branch --show-current)"
BR_PH_LIST_AFTER="$(git branch --list)"
sed -i 's/^JIRA_ENABLED=true/JIRA_ENABLED=false/' .sdd/config.sh
rm -f "$BMDIR/10-ticket.md"
# Herestrings, never `git branch --list | grep -c`: this file runs under `pipefail` and the house
# rule is one form for all of them, so nobody has to work out which pipes are safe.
BR_PH_N_BEFORE="$(grep -c . <<< "$BR_PH_LIST_BEFORE")"
BR_PH_N_AFTER="$(grep -c . <<< "$BR_PH_LIST_AFTER")"
branch_mission "$BR_PH_AFTER"
BR_SAME_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_SAME_RC=$?
BR_SAME_AT="$(git branch --show-current)"
if [ "$BR_PH_AFTER" = "$BR_PH_BEFORE" ] \
   && [ "$BR_PH_N_AFTER" = "$BR_PH_N_BEFORE" ] \
   && [ "$BR_PH_RC" = "$BR_RUN_RC" ] \
   && ! grep -qE "$BRANCH_LINE" <<< "$BR_PH_OUT" \
   && [ "$BR_SAME_AT" = "$BR_PH_AFTER" ] \
   && [ "$BR_SAME_RC" = "$BR_RUN_RC" ] \
   && ! grep -qE "$BRANCH_LINE" <<< "$BR_SAME_OUT"; then
  pass "branch already there or still a placeholder: both no-ops, and both silent about switching"
else
  fail "branch already there or still a placeholder: both no-ops, and both silent about switching" \
       "on $BR_PH_BEFORE both times, $BR_PH_N_BEFORE branches, rc $BR_RUN_RC, no switch announced" \
       "placeholder: $BR_PH_AFTER, $BR_PH_N_AFTER branches, rc $BR_PH_RC · same-branch: $BR_SAME_AT, rc $BR_SAME_RC · announced: $(grep -cE "$BRANCH_LINE" <<< "$BR_PH_OUT$BR_SAME_OUT")"
fi
git checkout -q main

# --- 4. git refusing the checkout stops the line — a die, never a warn.
#
# Deliberately NOT prefixed `branch `: the checkpoint's Check for this increment counts the three
# cases the plan named, and this is a fourth the adversarial pass demanded. Degrading the `die`
# into a `warn` survived every other assertion here — and it is the worst survivor of the set,
# because a warned run GOES ON: the whole pipeline then commits into whatever branch git left the
# tree on, which is the exact SQ-97 failure this increment exists to close.
#
# The refusal is manufactured the way it actually happens: a tracked file changed on the target
# branch and dirty in the working tree. git will not clobber it, and the runner must not guess on
# top of a tree git already refused.
#
# Two discriminators, because the rc alone cannot tell a die from a warn — a warned run escalates
# on the blocked increment with rc 3, and rc 1 is also what a dozen other `die`s return:
#   - "BLOCKED in EXEC" must be ABSENT. That marker is proof the run went on, which is the whole
#     defect. Its absence is what says the line stopped HERE.
#   - git's own words must be present. `file.txt` is the probe rather than the English sentence
#     around it: git localises that sentence and the kit's preflight measures the GNU userland,
#     never the locale — but the file it refuses to clobber is named in every language, and no
#     paraphrase written in this runner would contain it.
git checkout -q -b missao/20260103-refused
echo "content that lives only on the refused branch" > file.txt
git commit -qam "branch fixture: a conflicting change to a tracked file"
git checkout -q main
branch_mission "missao/20260103-refused"
git add "$BMDIR/00-missao.md" "$BMDIR/01-plano.md"
git commit -qm "branch fixture: source declares the refused branch"
git checkout -q missao/20260103-refused
git checkout -q main -- "$BMDIR/00-missao.md" "$BMDIR/01-plano.md"
git add "$BMDIR/00-missao.md" "$BMDIR/01-plano.md"
git commit -qm "branch fixture: destination carries the approved artifacts"
git checkout -q main
echo "an uncommitted local change to that very same file" > file.txt
BR_DIE_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_DIE_RC=$?
BR_DIE_AT="$(git branch --show-current)"
if [ "$BR_DIE_RC" -eq 1 ] \
   && [ "$BR_DIE_AT" = "main" ] \
   && grep -q "missao/20260103-refused" <<< "$BR_DIE_OUT" \
   && grep -q "git said:" <<< "$BR_DIE_OUT" \
   && grep -q "file\.txt" <<< "$BR_DIE_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$BR_DIE_OUT"; then
  pass "refused checkout stops the line: rc 1 carrying git's own words, and the run never goes on"
else
  fail "refused checkout stops the line: rc 1 carrying git's own words, and the run never goes on" \
       "rc 1, still on main, git's message quoted, and no phase escalation after it" \
       "rc $BR_DIE_RC at $BR_DIE_AT: $(tail -3 <<< "$BR_DIE_OUT")"
fi
git checkout -q -- file.txt
git branch -q -D missao/20260103-refused

# --- 4b. a declared name git would read as an OPTION is refused before git sees it.
#
# Deliberately NOT prefixed `branch `, for the reason case 4 gives: the checkpoint's Check counts
# the three cases the plan named. This is the second one the adversarial pass demanded, and it is
# the only path in this function that can DESTROY work.
#
# `git checkout -f` is a legal command: it returns 0, switches to nothing, and throws away every
# uncommitted change in the tree. So a `branch: -f` reaching the checkout unfiltered discards the
# human's work, succeeds, and has the runner announce a switch that never happened — the SQ-97
# class with data loss on top, produced by the very function written to close it.
#
# It takes a REF to get there, and that is why this fixture builds one instead of just writing `-f`
# into the frontmatter: a name git refuses to CREATE (`git checkout -b -- '-f'` → "not a valid
# branch name") already dies on the other path, so a fixture without the ref measures nothing.
# `git update-ref` accepts `refs/heads/-f` and `git check-ref-format` calls it valid — measured —
# so the ref-exists path is reachable, and it is the dangerous one.
#
# The probe is the DIRTY FILE, not the rc: a die and a survived `checkout -f` both leave the tree on
# main, and only one of them still has the human's uncommitted line in it. `BLOCKED in EXEC` rides
# along as the "the run went on" marker, exactly as in case 4.
# Commit the approved artifacts before pointing the ref at HEAD. If the ref carries their older
# bytes, the integrity guard stops for a different reason and this fixture never measures `-*`.
branch_mission "-f"
git add "$BMDIR/00-missao.md" "$BMDIR/01-plano.md"
git commit -qm "branch fixture: option-shaped target carries approved artifacts"
git update-ref "refs/heads/-f" HEAD
BR_OPT_APPROVED_MATCH=no
if [ "$(git hash-object --no-filters "$BMDIR/00-missao.md")" = "$(git rev-parse --verify "refs/heads/-f:docs/handoffs/$BM/00-missao.md")" ] \
   && [ "$(git hash-object --no-filters "$BMDIR/01-plano.md")" = "$(git rev-parse --verify "refs/heads/-f:docs/handoffs/$BM/01-plano.md")" ]; then
  BR_OPT_APPROVED_MATCH=yes
fi
printf 'an uncommitted line the human has not saved anywhere else\n' > file.txt
BR_OPT_S0="$(stub_sessions)"
BR_OPT_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_OPT_RC=$?
BR_OPT_S1="$(stub_sessions)"
BR_OPT_AT="$(git branch --show-current)"
BR_OPT_FILE="$(cat file.txt)"
if [ "$BR_OPT_RC" -eq 1 ] \
   && [ "$BR_OPT_APPROVED_MATCH" = "yes" ] \
   && [ "$BR_OPT_AT" = "main" ] \
   && [ "$BR_OPT_FILE" = "an uncommitted line the human has not saved anywhere else" ] \
   && grep -q "starts with '-'" <<< "$BR_OPT_OUT" \
   && grep -q "git would read it as an option" <<< "$BR_OPT_OUT" \
   && ! grep -qE "$BRANCH_LINE" <<< "$BR_OPT_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$BR_OPT_OUT" \
   && [ "$BR_OPT_S1" = "$BR_OPT_S0" ]; then
  pass "a declared name git would read as an option is refused, and the dirty tree survives it"
else
  fail "a declared name git would read as an option is refused, and the dirty tree survives it" \
       "raw-identical approved artifacts, rc 1 with the option-shaped-name diagnosis, still on main, the uncommitted line intact, no switch announced and no phase or session after it" \
       "artifacts $BR_OPT_APPROVED_MATCH, rc $BR_OPT_RC at $BR_OPT_AT, file.txt now '$BR_OPT_FILE': $(tail -3 <<< "$BR_OPT_OUT")"
fi
git update-ref -d "refs/heads/-f"
git checkout -q -- file.txt

# --- 4c. the ORDER of the two guards in `sdd run`, which is a decision and not an accident.
#
# Deliberately NOT prefixed `branch `, for the reason cases 4 and 4b give: the checkpoint's Check
# counts the three cases the plan named.
#
# `cmd_retry` got this witness when it was written (case 5 of the `retry ` family below); `cmd_run`
# — the door nearly every invocation goes through — did not, and the gap was measured: swapping the
# two calls left check-gates.sh at 82 `ok`, rc 0, and the whole suite green. It survived because the
# base-branch pair for `sdd run` uses a fixture that declares NO branch, and a mission with no
# declared branch cannot tell the two orders apart.
#
# What the wrong order produces is a FALSE warning: the human is told the pipeline is about to
# commit into the base branch by a runner that is, in the very next line, moving them off it. A
# warning that cries wolf is how people learn to skip reading the true ones.
#
# Self-contained differential, both halves on the SAME command, the SAME fixture and the SAME
# warning text, so no fixture regime can satisfy it by accident: a `branch:` naming the base itself
# leaves the run standing on it and the warning MUST appear exactly once (an EMPTY one no longer
# can: with JIRA off gate_PLAN refuses it before the run gets that far); a declared branch moves it off and
# the warning MUST NOT appear at all. Asserting only the absence would be satisfied by a runner that
# never warns; asserting only the presence, by one that always does. The branch the run ENDS on is
# what proves the checkout really happened first, rather than not at all.
git checkout -q main
BASE_WARN='you are on the base branch'
branch_mission "main"
BR_ORD_BASE_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_ORD_BASE_RC=$?
BR_ORD_BASE_AT="$(git branch --show-current)"
BR_ORD_BASE_N="$(grep -c "$BASE_WARN" <<< "$BR_ORD_BASE_OUT" || true)"
branch_mission "missao/20260103-order"
BR_ORD_OFF_OUT="$( cd "$FIX" && "$SDD" run "$BM" 2>&1 )"; BR_ORD_OFF_RC=$?
BR_ORD_OFF_AT="$(git branch --show-current)"
BR_ORD_OFF_N="$(grep -c "$BASE_WARN" <<< "$BR_ORD_OFF_OUT" || true)"
if [ "$BR_ORD_BASE_AT" = "main" ] \
   && [ "$BR_ORD_BASE_N" = "1" ] \
   && [ "$BR_ORD_OFF_AT" = "missao/20260103-order" ] \
   && [ "$BR_ORD_OFF_N" = "0" ] \
   && [ "$BR_ORD_BASE_RC" = "$BR_ORD_OFF_RC" ]; then
  pass "run order: the base-branch warning follows the checkout, and never precedes it"
else
  fail "run order: the base-branch warning follows the checkout, and never precedes it" \
       "warned once while it stays on main, silent once the declared branch takes it off, same rc" \
       "on main: $BR_ORD_BASE_AT warned $BR_ORD_BASE_N× (rc $BR_ORD_BASE_RC) · declared: $BR_ORD_OFF_AT warned $BR_ORD_OFF_N× (rc $BR_ORD_OFF_RC)"
fi
git checkout -q main
git branch -q -D missao/20260103-order

# --- 5. the SECOND call site: `sdd retry` honours the declared branch too.
#
# One definition, two doors that open a session which commits. Deleting the call in cmd_retry left
# all four assertions above green — the function still existed, still worked, and was simply never
# reached by the other door, which is precisely how a single definition drifts back into two
# behaviours. So the second site gets its own witness.
#
# Prefixed neither `branch ` nor `retry `: those two strings are the Checks of this increment and
# of the next one in checkpoint.md, and an assertion that quietly inflates a sibling's count turns
# a contract into a coincidence.
#
# The mission below stands at PLAN, and that is what makes a REAL `sdd retry` free: the runner
# refuses a headless PLAN and dies before `run_phase`, so the branch decision — which happens
# earlier still — is observable with no session spent. "PLAN is interactive" is asserted as the
# stopping point, so a future reordering that moved the checkout after the session would fail here
# instead of quietly spending tokens.
RM="20260104-retry-branch"
RMDIR="$FIX/docs/handoffs/$RM"
mkdir -p "$RMDIR"
cat > "$RMDIR/00-missao.md" <<'EOF'
---
missao: 20260104-retry-branch
aprovacao:
branch: missao/20260104-retry
---
# Mission fixture
EOF
BR_RETRY_S0="$(stub_sessions)"
BR_RETRY_OUT="$( cd "$FIX" && "$SDD" retry "$RM" 2>&1 )"; BR_RETRY_RC=$?
BR_RETRY_S1="$(stub_sessions)"
BR_RETRY_AT="$(git branch --show-current)"
if [ "$BR_RETRY_AT" = "missao/20260104-retry" ] \
   && [ "$BR_RETRY_RC" -eq 1 ] \
   && grep -q "PLAN is interactive" <<< "$BR_RETRY_OUT" \
   && [ "$BR_RETRY_S1" = "$BR_RETRY_S0" ]; then
  pass "sdd retry is the other call site: it honours the declared branch before it stops at PLAN"
else
  fail "sdd retry is the other call site: it honours the declared branch before it stops at PLAN" \
       "on missao/20260104-retry, rc 1 at the interactive-PLAN refusal, no session spent" \
       "at $BR_RETRY_AT, rc $BR_RETRY_RC: $(tail -2 <<< "$BR_RETRY_OUT")"
fi
git checkout -q main
git branch -q -D missao/20260104-retry

# --- 6. the branch that does not carry the mission: the checkout is not the end of the decision.
#
# Every assertion above runs on a fixture whose mission files are UNTRACKED, and in that regime
# `git checkout` physically cannot remove them — so five assertions agreed about a property none of
# them could see. This one commits the artifacts first, which is what `sdd approve` now does to
# 00-missao.md, and then declares a branch cut BEFORE they existed. The house calls this the fixture
# regime instead of the property (CLAUDE.md): the family was green in the only regime where the
# question could not be asked.
#
# What the runner did with that: read the plan on branch A, switch to branch B, and go on with
# MISSION_DIR pointing at a path that is no longer there — announcing the switch as a success and
# then telling the human the mission was never planned. The expensive variant is worse and needs no
# new fixture to imagine: B carrying an OLDER copy of the plan spends real sessions executing a
# plan nobody approved.
#
# The probe is the DIE plus git's `--show-current`, and the marker of the run going on
# (`sdd-planner`, the PLAN advice) must be ABSENT: rc 1 alone cannot tell a stopped line from a
# line that stopped later for its own reasons.
OM="20260109-orphan"
OMDIR="$FIX/docs/handoffs/$OM"
git branch missao/20260109-orphan          # cut BEFORE the mission exists — the ticket-skill flow
mkdir -p "$OMDIR"
printf -- '---\nmissao: %s\naprovacao: humano-2026-01-09\nbranch: missao/20260109-orphan\n---\n# Mission fixture\n' \
  "$OM" > "$OMDIR/00-missao.md"
: > "$OMDIR/01-plano.md"
cp "$BMDIR/checkpoint.md" "$OMDIR/checkpoint.md"
( cd "$FIX" && git add -A && git commit -qm "fixture: a mission whose declared branch predates it" ) >/dev/null
BR_ORPH_OUT="$( cd "$FIX" && "$SDD" run "$OM" 2>&1 )"; BR_ORPH_RC=$?
BR_ORPH_AT="$(git branch --show-current)"
( cd "$FIX" && git checkout -q main )
if [ "$BR_ORPH_RC" -eq 1 ] \
   && [ "$BR_ORPH_AT" = "main" ] \
   && grep -q "missao/20260109-orphan" <<< "$BR_ORPH_OUT" \
   && grep -q "main" <<< "$BR_ORPH_OUT" \
   && grep -q "00-missao.md" <<< "$BR_ORPH_OUT" \
   && grep -q "01-plano.md" <<< "$BR_ORPH_OUT" \
   && ! grep -q "sdd-planner" <<< "$BR_ORPH_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$BR_ORPH_OUT"; then
  pass "a destination missing both plan artifacts is refused before the checkout"
else
  fail "a destination missing both plan artifacts is refused before the checkout" \
       "rc 1 on main naming both branches and both missing artifacts, with no phase after it" \
       "rc $BR_ORPH_RC, ended at $BR_ORPH_AT: $(tail -3 <<< "$BR_ORPH_OUT")"
fi
git branch -q -D missao/20260109-orphan

# --- 7. both plan artifacts are immutable across an existing-branch switch.
#
# The branch field agreeing is necessary but not sufficient: two branches can carry the same
# mission identity and branch name while 01-plano.md differs. The old runner checked only the
# field after checkout, so it opened the session against the destination's stale plan. The first
# control also proves that checkpoint progress is deliberately outside this equality contract.
PM="20260110-plan-integrity"
PMDIR="$FIX/docs/handoffs/$PM"
PTARGET="missao/20260110-plan-integrity"
mkdir -p "$PMDIR"
printf -- '---\nmissao: %s\naprovacao: auto\nbranch: %s\n---\n# Mission v1\n' \
  "$PM" "$PTARGET" > "$PMDIR/00-missao.md"
printf '# Approved plan v1\n' > "$PMDIR/01-plano.md"
cat > "$PMDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | source progress | `true` → 0 | blocked | — |
EOF
git add "$PMDIR"
git commit -qm "branch fixture: approved plan on source"
git branch "$PTARGET"
git checkout -q "$PTARGET"
sed -i 's/source progress/destination progress/' "$PMDIR/checkpoint.md"
git commit -qam "branch fixture: independent checkpoint progress"
git checkout -q main

PI_OK_S0="$(stub_sessions)"
PI_OK_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_OK_RC=$?
PI_OK_S1="$(stub_sessions)"
PI_OK_AT="$(git branch --show-current)"
if [ "$PI_OK_RC" -eq 3 ] \
   && [ "$PI_OK_AT" = "$PTARGET" ] \
   && grep -qF "branch: main → $PTARGET" <<< "$PI_OK_OUT" \
   && grep -q "BLOCKED in EXEC" <<< "$PI_OK_OUT" \
   && [ "$PI_OK_S1" = "$PI_OK_S0" ]; then
  pass "identical mission and plan switch even when checkpoint progress differs"
else
  fail "identical mission and plan switch even when checkpoint progress differs" \
       "rc 3 on $PTARGET after a real switch and the blocked checkpoint, with no session" \
       "rc $PI_OK_RC at $PI_OK_AT: $(tail -3 <<< "$PI_OK_OUT")"
fi
git checkout -q main

# The same switch with HANDOFF_DIR written with a trailing slash. MISSION_DIR then carries `//`,
# and `git rev-parse <branch>:<path>` refuses a doubled separator — the approved plan used to read
# as missing on the destination and the switch was refused (CodeRabbit on PR #48).
sed -i 's|^HANDOFF_DIR="docs/handoffs"$|HANDOFF_DIR="docs/handoffs/"|' "$FIX/.sdd/config.sh"
if grep -qx 'HANDOFF_DIR="docs/handoffs/"' "$FIX/.sdd/config.sh"; then
  pass "fixture: HANDOFF_DIR really carries a trailing slash"
else
  fail "trailing-slash fixture" 'HANDOFF_DIR="docs/handoffs/"' "$(grep HANDOFF_DIR "$FIX/.sdd/config.sh")"
fi
PI_SL_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_SL_RC=$?
PI_SL_AT="$(git branch --show-current)"
sed -i 's|^HANDOFF_DIR="docs/handoffs/"$|HANDOFF_DIR="docs/handoffs"|' "$FIX/.sdd/config.sh"
if [ "$PI_SL_RC" -eq 3 ] && [ "$PI_SL_AT" = "$PTARGET" ] \
   && grep -qF "branch: main → $PTARGET" <<< "$PI_SL_OUT"; then
  pass "a trailing slash in HANDOFF_DIR does not make the approved plan look missing"
else
  fail "a trailing slash in HANDOFF_DIR does not make the approved plan look missing" \
       "rc 3 on $PTARGET after the switch" "rc $PI_SL_RC at $PI_SL_AT: $(tail -3 <<< "$PI_SL_OUT")"
fi
git checkout -q main

# The slash above no longer reaches ensure_mission_branch: since 52de46e load_config strips it from
# HANDOFF_DIR, so that probe measures the normalization. The `//` still arrives through the MISSION
# argument, which resolve_mission takes verbatim when it names a directory: `/<mission>` makes
# MISSION_DIR `<base>//<mission>`. Without this world RUN_branch_double_slash survived the first
# catalogue of PR #222.
PI_LS_OUT="$( cd "$FIX" && "$SDD" run "/$PM" 2>&1 )"; PI_LS_RC=$?
PI_LS_AT="$(git branch --show-current)"
if [ "$PI_LS_RC" -eq 3 ] && [ "$PI_LS_AT" = "$PTARGET" ] \
   && grep -qF "branch: main → $PTARGET" <<< "$PI_LS_OUT"; then
  pass "a leading slash in the mission argument does not make the approved plan look missing"
else
  fail "a leading slash in the mission argument does not make the approved plan look missing" \
       "rc 3 on $PTARGET after the switch" "rc $PI_LS_RC at $PI_LS_AT: $(tail -3 <<< "$PI_LS_OUT")"
fi
git checkout -q main

# The target now carries the old plan and main receives the approved replacement. `--phase` is
# intentional: if the integrity guard misses, it writes an intervention before anything else.
# Refusal therefore has three observable effects: no checkout, no note and no session.
printf '# Approved plan v2\n' > "$PMDIR/01-plano.md"
git add "$PMDIR/01-plano.md"
git commit -qm "branch fixture: newer approved plan on source"
PI_NOTE_BEFORE="$(grep -Rhc 'intervention:' "$PMDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}')"
PI_HEAD_BEFORE="$(git rev-parse HEAD)"
PI_OLD_S0="$(stub_sessions)"
PI_OLD_OUT="$( cd "$FIX" && "$SDD" run "$PM" --phase EXEC 2>&1 )"; PI_OLD_RC=$?
PI_OLD_S1="$(stub_sessions)"
PI_OLD_AT="$(git branch --show-current)"
PI_NOTE_AFTER="$(grep -Rhc 'intervention:' "$PMDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}')"
PI_HEAD_AFTER="$(git rev-parse HEAD)"
if [ "$PI_OLD_RC" -eq 1 ] \
   && [ "$PI_OLD_AT" = "main" ] \
   && [ "$PI_HEAD_AFTER" = "$PI_HEAD_BEFORE" ] \
   && [ "$PI_NOTE_AFTER" = "$PI_NOTE_BEFORE" ] \
   && grep -q "main" <<< "$PI_OLD_OUT" \
   && grep -q "$PTARGET" <<< "$PI_OLD_OUT" \
   && grep -q "01-plano.md" <<< "$PI_OLD_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$PI_OLD_OUT" \
   && [ "$PI_OLD_S1" = "$PI_OLD_S0" ]; then
  pass "a stale destination plan is refused before checkout, intervention or session"
else
  fail "a stale destination plan is refused before checkout, intervention or session" \
       "rc 1 on main at the same HEAD, no new intervention, naming both branches and 01-plano.md" \
       "rc $PI_OLD_RC at $PI_OLD_AT, head $PI_HEAD_BEFORE -> $PI_HEAD_AFTER, notes $PI_NOTE_BEFORE -> $PI_NOTE_AFTER: $(tail -3 <<< "$PI_OLD_OUT")"
fi

# The other file gets its own witness. Keeping 01-plano.md byte-identical prevents a partial guard
# that compares only the plan from satisfying the branch family by accident.
git checkout -q "$PTARGET"
git checkout -q main -- "$PMDIR/01-plano.md"
sed -i 's/# Mission v1/# Mission changed on destination/' "$PMDIR/00-missao.md"
git add "$PMDIR/00-missao.md" "$PMDIR/01-plano.md"
git commit -qm "branch fixture: destination mission bytes diverge"
git checkout -q main
PI_MISSION_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_MISSION_RC=$?
PI_MISSION_AT="$(git branch --show-current)"
if [ "$PI_MISSION_RC" -eq 1 ] \
   && [ "$PI_MISSION_AT" = "main" ] \
   && grep -q "00-missao.md" <<< "$PI_MISSION_OUT" \
   && ! grep -q "01-plano.md" <<< "$PI_MISSION_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$PI_MISSION_OUT"; then
  pass "destination mission bytes are compared independently from the plan"
else
  fail "destination mission bytes are compared independently from the plan" \
       "rc 1 on main naming only 00-missao.md, before the blocked phase" \
       "rc $PI_MISSION_RC at $PI_MISSION_AT: $(tail -3 <<< "$PI_MISSION_OUT")"
fi

# Rebuild an identical target, then let git's post-checkout hook alter the plan after the precheck.
# This deterministic race proves the second validation is real; without it the run reaches EXEC.
git branch -D "$PTARGET" >/dev/null
git branch "$PTARGET"
cat > "$FIX/.git/hooks/post-checkout" <<EOF
#!/usr/bin/env bash
if [ "\$(git branch --show-current)" = "$PTARGET" ]; then
  printf '# Plan changed during checkout\\n' > "$PMDIR/01-plano.md"
fi
EOF
chmod +x "$FIX/.git/hooks/post-checkout"
PI_RACE_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_RACE_RC=$?
PI_RACE_AT="$(git branch --show-current)"
if [ "$PI_RACE_RC" -eq 1 ] \
   && [ "$PI_RACE_AT" = "$PTARGET" ] \
   && grep -q "main" <<< "$PI_RACE_OUT" \
   && grep -q "$PTARGET" <<< "$PI_RACE_OUT" \
   && grep -q "01-plano.md" <<< "$PI_RACE_OUT" \
   && ! grep -q "BLOCKED in EXEC" <<< "$PI_RACE_OUT"; then
  pass "mission and plan are revalidated after checkout before the run continues"
else
  fail "mission and plan are revalidated after checkout before the run continues" \
       "rc 1 on $PTARGET naming both branches and 01-plano.md, before the blocked phase" \
       "rc $PI_RACE_RC at $PI_RACE_AT: $(tail -3 <<< "$PI_RACE_OUT")"
fi
rm -f "$FIX/.git/hooks/post-checkout"
git checkout -q -- "$PMDIR/01-plano.md"
git checkout -q main
git branch -q -D "$PTARGET"

# Clean filters and EOL conversion must not disguise the bytes approved by the caller.
# Both artifacts receive independent pre-checkout and post-checkout witnesses.
for PI_ARTIFACT in 00-missao.md 01-plano.md; do
  # Attributes are repository-relative; absolute patterns never select a path.
  printf 'docs/handoffs/%s/%s filter=hide-instruction\n' "$PM" "$PI_ARTIFACT" > "$FIX/.gitattributes"
  git config filter.hide-instruction.clean "sed '/^Instruction:/d'"
  git add .gitattributes && git commit -qm "branch fixture: filtering hides an instruction"
  git branch "$PTARGET"
  printf 'Instruction: approved source intent\n' >> "$PMDIR/$PI_ARTIFACT"
  PI_RAW="$(git hash-object --no-filters "$PMDIR/$PI_ARTIFACT")"
  PI_FILTERED="$(git hash-object "$PMDIR/$PI_ARTIFACT")"
  PI_BLOB="$(git rev-parse "$PTARGET:docs/handoffs/$PM/$PI_ARTIFACT")"
  assert_eq "filter hides source bytes independently: $PI_ARTIFACT" 'yes/yes' \
    "$([ "$PI_RAW" != "$PI_BLOB" ] && echo yes)/$([ "$PI_FILTERED" = "$PI_BLOB" ] && echo yes)"
  PI_FILTER_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_FILTER_RC=$?
  if [ "$PI_FILTER_RC" -eq 1 ] && [ "$(git branch --show-current)" = main ] \
     && grep -q 'the working tree was not changed' <<< "$PI_FILTER_OUT" \
     && grep -q "$PI_ARTIFACT" <<< "$PI_FILTER_OUT" \
     && [ "$(git hash-object --no-filters "$PMDIR/$PI_ARTIFACT")" = "$PI_RAW" ]; then
    pass "raw source mismatch refuses before checkout: $PI_ARTIFACT"
  else
    fail "raw source mismatch refuses before checkout: $PI_ARTIFACT" \
      'rc 1 on main, unchanged raw bytes and pre-checkout refusal' "rc $PI_FILTER_RC: $PI_FILTER_OUT"
  fi
  sed -i '/^Instruction:/d' "$PMDIR/$PI_ARTIFACT"
  git checkout -q main
  git branch -q -D "$PTARGET"
  git branch "$PTARGET"
  PI_RAW="$(git hash-object --no-filters "$PMDIR/$PI_ARTIFACT")"
  PI_BLOB="$(git rev-parse "$PTARGET:docs/handoffs/$PM/$PI_ARTIFACT")"
  assert_eq "raw source matches destination before filtered checkout race: $PI_ARTIFACT" "$PI_BLOB" "$PI_RAW"
  cat > "$FIX/.git/hooks/post-checkout" <<HOOK
#!/usr/bin/env bash
printf 'Instruction: changed after checkout\\n' >> "$PMDIR/$PI_ARTIFACT"
HOOK
  chmod +x "$FIX/.git/hooks/post-checkout"
  PI_FILTER_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_FILTER_RC=$?
  if [ "$PI_FILTER_RC" -eq 1 ] && [ "$(git branch --show-current)" = "$PTARGET" ] \
     && grep -q 'no longer match the approved source' <<< "$PI_FILTER_OUT" \
     && grep -q "$PI_ARTIFACT" <<< "$PI_FILTER_OUT" \
     && [ "$(git hash-object --no-filters "$PMDIR/$PI_ARTIFACT")" != "$PI_RAW" ] \
     && [ "$(git hash-object "$PMDIR/$PI_ARTIFACT")" = "$PI_BLOB" ]; then
    pass "filtered drift stops after checkout: $PI_ARTIFACT"
  else
    fail "filtered drift stops after checkout: $PI_ARTIFACT" \
      'rc 1 on target, raw drift hidden by clean filter, post-checkout refusal' "rc $PI_FILTER_RC: $PI_FILTER_OUT"
  fi
  rm -f "$FIX/.git/hooks/post-checkout"
  sed -i '/^Instruction:/d' "$PMDIR/$PI_ARTIFACT"
  git checkout -q main
  git branch -q -D "$PTARGET"
done
printf 'docs/handoffs/%s/01-plano.md text\n' "$PM" > "$FIX/.gitattributes"
git add .gitattributes && git commit -qm "branch fixture: EOL conversion is not byte equality"
git branch "$PTARGET"
sed -i 's/$/\r/' "$PMDIR/01-plano.md"
PI_EOL_RAW="$(git hash-object --no-filters "$PMDIR/01-plano.md")"
PI_EOL_BLOB="$(git rev-parse "$PTARGET:docs/handoffs/$PM/01-plano.md")"
assert_eq 'EOL conversion hides CRLF source bytes' 'yes/yes' \
  "$([ "$PI_EOL_RAW" != "$PI_EOL_BLOB" ] && echo yes)/$([ "$(git hash-object "$PMDIR/01-plano.md")" = "$PI_EOL_BLOB" ] && echo yes)"
PI_EOL_OUT="$( cd "$FIX" && "$SDD" run "$PM" 2>&1 )"; PI_EOL_RC=$?
if [ "$PI_EOL_RC" -eq 1 ] && [ "$(git branch --show-current)" = main ] \
   && grep -q 'the working tree was not changed' <<< "$PI_EOL_OUT"; then
  pass 'CRLF source differs from LF destination before checkout'
else
  fail 'CRLF source differs from LF destination before checkout' 'rc 1, main unchanged' "rc $PI_EOL_RC: $PI_EOL_OUT"
fi
sed -i 's/\r$//' "$PMDIR/01-plano.md"
git checkout -q main
git branch -q -D "$PTARGET"
git rm -q .gitattributes && git commit -qm "branch fixture: remove conversion attributes"
git config --unset filter.hide-instruction.clean

# --- the fourth door: sdd retry warns about the base branch ----------------
echo "== sdd retry on the base branch =="
# `sdd retry` opens a session that COMMITS, exactly like the three doors that already warn
# (cmd_preflight, cmd_run, cmd_kaizen). It was the one that did not: a retry fired from `main`
# redid a phase and committed it straight into the base branch with nothing on screen saying so.
#
# DIFFERENTIAL, and for the same reason as the `sdd run` pair above: a single fixture standing on
# `main` cannot tell "warns on the base branch" from "always warns", and the second is a warning
# that means nothing. The SAME fixture is read twice, one checkout apart, and the two runs are
# compared to each other.
#
# The mission declares NO `branch:` key, which is what keeps this pair measuring the warning
# instead of the checkout: with a branch declared, ensure_mission_branch would move the retry off
# `main` before the warning could fire, and the two cases would stop being one checkout apart. The
# branch each run ENDS on is asserted on both sides, so a fixture that grew a `branch:` key would
# fail here rather than quietly turn both halves into the same case.
#
# It stands at PLAN, and that is what makes a REAL `sdd retry` free: the runner refuses a headless
# PLAN and dies before `run_phase`, so the warning — which happens earlier — is observable with no
# session spent. The claude stub turns a reordering that broke that into a loud failure.
RW="20260105-retry-warn"
RWDIR="$FIX/docs/handoffs/$RW"
mkdir -p "$RWDIR"
cat > "$RWDIR/00-missao.md" <<'EOF'
---
missao: 20260105-retry-warn
aprovacao:
---
# Mission fixture
EOF
# Captured APART and only then joined, like the `sdd run` pair: a `2>&1` capture cannot tell `warn`
# (stderr) from `dim` (stdout), and a warning nobody sees on the error stream is decoration again.
RW_BASE_ERR="$SDD_STATE_FIX/retry-warn-main.err"
RW_FEAT_ERR="$SDD_STATE_FIX/retry-warn-feature.err"
RW_BASE_S0="$(stub_sessions)"
RW_BASE_RAW="$( cd "$FIX" && "$SDD" retry "$RW" 2>"$RW_BASE_ERR" )"; RW_BASE_RC=$?
RW_BASE_S1="$(stub_sessions)"
RW_BASE_AT="$(git branch --show-current)"
git checkout -q -b missao/20260105-retry-warn
RW_FEAT_RAW="$( cd "$FIX" && "$SDD" retry "$RW" 2>"$RW_FEAT_ERR" )"; RW_FEAT_RC=$?
RW_FEAT_AT="$(git branch --show-current)"
git checkout -q main
git branch -q -D missao/20260105-retry-warn
RW_BASE_OUT="$(no_uuid <<< "$RW_BASE_RAW"$'\n'"$(cat "$RW_BASE_ERR")")"
RW_FEAT_OUT="$(no_uuid <<< "$RW_FEAT_RAW"$'\n'"$(cat "$RW_FEAT_ERR")")"

# Reads the ERROR stream: presence and severity in one assertion, so the only way to satisfy it is
# the `warn` the runner is supposed to print. The rc and the PLAN refusal ride along because the
# expensive regression here is not a missing line, it is the guard turning into a `die` — that
# would lock a human out of retrying the moment they forgot to branch.
#
# EXACTLY one, never "at least one". The adversarial pass duplicated the call inside cmd_retry and
# a presence check stayed green: the differential half below strips every copy of the line before
# comparing, so a runner shouting the same warning twice satisfied both halves. A warning that
# repeats is how people learn to skip reading them, which is the failure this door exists to avoid.
RW_BASE_WARN="$(grep -c 'you are on the base branch' <<< "$RW_BASE_OUT")"
if grep -q 'you are on the base branch' "$RW_BASE_ERR" \
   && [ "$RW_BASE_WARN" -eq 1 ] \
   && [ "$RW_BASE_RC" -eq 1 ] \
   && [ "$RW_BASE_AT" = "main" ] \
   && grep -q "PLAN is interactive" <<< "$RW_BASE_OUT" \
   && [ "$RW_BASE_S1" = "$RW_BASE_S0" ]; then
  pass "retry warns on the base branch too — on stderr, and still a warn and not a die"
else
  fail "retry warns on the base branch too — on stderr, and still a warn and not a die" \
       "the warning on STDERR, rc 1 at the interactive-PLAN refusal, still on main" \
       "rc $RW_BASE_RC at $RW_BASE_AT, warned $RW_BASE_WARN× · stderr: $(tr '\n' '|' < "$RW_BASE_ERR" | head -c 200)"
fi

# The other half. The byte comparison is what separates "the warning was added" from "the warning
# changed the retry": strip the warned line from the base-branch output and the two runs have to be
# the same text, at the same rc. A retry that started behaving differently on one of the two
# branches — an early return, a phase resolved elsewhere — passes the assertion above and dies here.
RW_FEAT_WARN="$(grep -c 'you are on the base branch' <<< "$RW_FEAT_OUT")"
if [ "$RW_FEAT_WARN" -eq 0 ] \
   && [ "$RW_FEAT_AT" = "missao/20260105-retry-warn" ] \
   && [ "$RW_BASE_RC" = "$RW_FEAT_RC" ] \
   && [ "$(grep -v 'you are on the base branch' <<< "$RW_BASE_OUT")" = "$RW_FEAT_OUT" ]; then
  pass "retry is silent off it, and the warning is the ONLY difference between the two retries"
else
  fail "retry is silent off it, and the warning is the ONLY difference between the two retries" \
       "no warning on missao/20260105-retry-warn, same rc, identical output once the line is removed" \
       "at $RW_FEAT_AT (rc $RW_FEAT_RC, base rc $RW_BASE_RC), warned $RW_FEAT_WARN×: $(diff <(grep -v 'you are on the base branch' <<< "$RW_BASE_OUT") <(printf '%s\n' "$RW_FEAT_OUT") | head -5)"
fi

# --- and the ORDER of the two guards, which is a decision and not an accident.
#
# Deliberately NOT prefixed `retry `: that string is this increment's Check in checkpoint.md, and
# an assertion that inflates it turns a contract into a coincidence. This is the third case, born
# of the adversarial pass — moving the call ABOVE ensure_mission_branch left the pair above green,
# because a mission that declares no branch cannot tell the two orders apart.
#
# What the wrong order produces is a FALSE warning: the human is told the pipeline is about to
# commit into the base branch by a runner that is, in the very next line, moving them off it. A
# warning that cries wolf is how people learn to skip reading them — the same reason the guard
# stays silent on a detached HEAD.
#
# The absence is only meaningful because the presence half exists above, on the same command and
# the same warning text: on its own, "no warning here" is satisfied by a runner that never warns at
# all. The branch the retry ENDS on is what says the checkout really happened first.
RWO="20260105-retry-order"
RWODIR="$FIX/docs/handoffs/$RWO"
mkdir -p "$RWODIR"
cat > "$RWODIR/00-missao.md" <<'EOF'
---
missao: 20260105-retry-order
aprovacao:
branch: missao/20260105-retry-order
---
# Mission fixture
EOF
RWO_OUT="$( cd "$FIX" && "$SDD" retry "$RWO" 2>&1 )"; RWO_RC=$?
RWO_AT="$(git branch --show-current)"
if [ "$RWO_AT" = "missao/20260105-retry-order" ] \
   && [ "$RWO_RC" -eq 1 ] \
   && grep -q "PLAN is interactive" <<< "$RWO_OUT" \
   && ! grep -q 'you are on the base branch' <<< "$RWO_OUT"; then
  pass "and the warning follows the checkout: a retry being moved off the base branch is not warned"
else
  fail "and the warning follows the checkout: a retry being moved off the base branch is not warned" \
       "on missao/20260105-retry-order, rc 1 at the PLAN refusal, and no base-branch warning" \
       "at $RWO_AT, rc $RWO_RC: $(tail -3 <<< "$RWO_OUT")"
fi
git checkout -q main
git branch -q -D missao/20260105-retry-order

# --- a kaizen-born plan never approves itself ------------------------------
echo "== kaizen-born plans =="
# `aprovacao: auto` means one thing and one thing only: the PLAN-AUTO table was all ✅ *with the
# human in the room*, which is the premise sdd-planner writes it under. A plan born of `sdd kaizen`
# had no human in the room — the kit planned its own next change — so `auto` there is a machine
# certifying its own homework. agents/sdd-kaizen.md already orders the born plan to ship with
# `aprovacao:` EMPTY, and gate_KAIZEN refuses to hand one over with the field filled; but nothing
# stopped the born plan from filling it in later, and gate_PLAN — the gate `sdd run` actually asks
# — read `auto` without ever looking at where the plan came from. Prose on one side, a gate blind
# to it on the other: the kit could approve itself and run.
#
# The marker is `05-verdict.md` sitting in the mission directory, and it is not a convention
# invented here: gate_KAIZEN finds the verdict and takes `dirname` as the born plan's home
# (bin/sdd:2441), so the two files are siblings by construction. Provenance of the frontmatter
# below: docs/handoffs/20260816-kit-como-alvo/05-verdict.md, the verdict the kit's own second
# kaizen lap wrote — read from there, not remembered. It is spelled out instead of `cp`ed because
# the gate reads the file's NAME and nothing inside it, and a copy would make this sensor depend on
# one mission directory surviving in the repo forever.
#
# THREE cases on ONE fixture, and the shape is what makes them differential. Only one thing changes
# between case 1 and case 2 (the verdict file appears) and only one between 2 and 3 (the approval
# becomes a human's), so no assertion can be satisfied by a fixture that happens to sit in the
# right regime: whichever half a regression breaks, the other half is standing right next to it.
#
# Neither slug below contains the words the assertions grep for, and that is not tidiness. The
# refusal names the mission (`run 'sdd approve <mission>'`), so a fixture called `…-kaizen-born`
# put the probe's own needle into the runner's output: degrading the message to drop "kaizen-born"
# left the assertion green, because the mission NAME was still carrying it. The probe must only be
# satisfiable by the gate's own words.
KM="20260106-selfapproved"
KMDIR="$FIX/docs/handoffs/$KM"
mkdir -p "$KMDIR"
cat > "$KMDIR/00-missao.md" <<'EOF'
---
missao: 20260106-selfapproved
branch: main
aprovacao: auto
---
# Mission fixture
EOF
: > "$KMDIR/01-plano.md"
cat > "$KMDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | one slice | `true` → 0 | pending | — |
EOF
# A SIBLING mission, planner-written and approved `auto`, that never gets a verdict of its own. It
# is read in case 2 — after the verdict below exists — and it is what pins the marker to THE
# MISSION instead of to the repo. The adversarial pass built the version that asks
# `ls $HANDOFF_DIR/*/05-verdict.md`, which reads identically on the case-1 fixture and then refuses
# every `auto` plan in any repo that has ever run `sdd kaizen` — the kit's own, for one. It
# survived every other assertion here.
KS="20260106-planner-written"
KSDIR="$FIX/docs/handoffs/$KS"
mkdir -p "$KSDIR"
printf -- '---\nmissao: %s\naprovacao: auto\nbranch: main\n---\n# Mission fixture\n' "$KS" > "$KSDIR/00-missao.md"
: > "$KSDIR/01-plano.md"
cp "$KMDIR/checkpoint.md" "$KSDIR/checkpoint.md"

# --- 1. the control: the very same `auto`, with no verdict beside it, runs.
#
# It goes FIRST and on the fixture the refusal will use, because it is the only thing that says the
# new branch discriminates instead of just refusing. A gate that turned every `auto` away would
# satisfy every assertion about the refusal below and die here — and it would brick the ordinary
# planner-written mission, which is most of them.
KB_OK_PHASE="$( cd "$FIX" && "$SDD" phase "$KM" 2>&1 )"
KB_OK_WHY="$( cd "$FIX" && "$SDD" why "$KM" PLAN 2>&1 )"
if [ "$KB_OK_PHASE" = "EXEC" ] \
   && grep -q 'plan approved' <<< "$KB_OK_WHY" \
   && ! grep -q 'kaizen-born' <<< "$KB_OK_WHY"; then
  pass "kaizen-born: 'auto' with no verdict beside it is an ordinary approved plan and still runs"
else
  fail "kaizen-born: 'auto' with no verdict beside it is an ordinary approved plan and still runs" \
       "phase EXEC and a PLAN reason that approves without mentioning kaizen-born" \
       "phase $KB_OK_PHASE, why: $KB_OK_WHY"
fi

# --- 2. the verdict appears: the same file, the same `auto`, and now the gate shuts.
#
# The reason is read, not just the rc: `auto` is on gate_PLAN's happy path, so a refusal that came
# out of some OTHER branch (a missing artifact, an unparseable checkpoint) would leave the phase at
# PLAN exactly the same way and this assertion could not tell which one ran. Hence the pair — the
# new branch's own words present AND the happy path's marker absent.
#
# `sdd approve <mission>` is demanded inside the reason on purpose. A gate that shuts without
# naming the way out sends the human back to hand-editing frontmatter, which is the failure the
# approve command was built to end: the refusal has to carry its own remedy or it is just a wall.
cat > "$KMDIR/05-verdict.md" <<'EOF'
---
verdict: indeterminado
kit_sha_judged: dd80cb9
date: 2026-01-06
---
# Verdict fixture
EOF
#
# The sibling is read in the same breath, and only now that a verdict exists somewhere in the tree:
# it is the witness that the marker is the mission's own file and not "this repo does kaizen".
KB_NO_PHASE="$( cd "$FIX" && "$SDD" phase "$KM" 2>&1 )"
KB_NO_WHY="$( cd "$FIX" && "$SDD" why "$KM" PLAN 2>&1 )"
KB_SIB_PHASE="$( cd "$FIX" && "$SDD" phase "$KS" 2>&1 )"
if [ "$KB_NO_PHASE" = "PLAN" ] \
   && grep -q 'kaizen-born' <<< "$KB_NO_WHY" \
   && grep -q "sdd approve $KM" <<< "$KB_NO_WHY" \
   && ! grep -q 'plan approved' <<< "$KB_NO_WHY" \
   && [ "$KB_SIB_PHASE" = "EXEC" ]; then
  pass "kaizen-born: the verdict beside it turns 'auto' into a refusal that names sdd approve"
else
  fail "kaizen-born: the verdict beside it turns 'auto' into a refusal that names sdd approve" \
       "phase PLAN and a reason citing kaizen-born and 'sdd approve $KM', never 'plan approved' — and the sibling mission still at EXEC" \
       "phase $KB_NO_PHASE, sibling $KB_SIB_PHASE, why: $KB_NO_WHY"
fi

# --- 3. and the way out really is a way out: the human's own approval passes, verdict and all.
#
# Without this the branch could be `[ -f 05-verdict.md ]` alone and everything above would still be
# green — a kaizen-born mission would then be unrunnable FOREVER, `sdd approve` included, and the
# kit's own improvement loop would have no terminating state at all. What is refused is a machine
# certifying itself, never the presence of a verdict.
#
# The value is written the way cmd_approve writes it (`humano-<date>`) and not some other legal
# string, so this case also pins the two halves of the mission together: the gate has to accept
# exactly what the command produces.
sed -i 's/^aprovacao: auto/aprovacao: humano-2026-01-06/' "$KMDIR/00-missao.md"
KB_HUMAN_PHASE="$( cd "$FIX" && "$SDD" phase "$KM" 2>&1 )"
KB_HUMAN_WHY="$( cd "$FIX" && "$SDD" why "$KM" PLAN 2>&1 )"
if [ "$KB_HUMAN_PHASE" = "EXEC" ] \
   && grep -q 'plan approved (humano-2026-01-06)' <<< "$KB_HUMAN_WHY" \
   && ! grep -q 'kaizen-born' <<< "$KB_HUMAN_WHY"; then
  pass "kaizen-born: the human's own approval opens the gate with the verdict still sitting there"
else
  fail "kaizen-born: the human's own approval opens the gate with the verdict still sitting there" \
       "phase EXEC and a PLAN reason approving 'humano-2026-01-06' without mentioning kaizen-born" \
       "phase $KB_HUMAN_PHASE, why: $KB_HUMAN_WHY"
fi

# --- the remedy the refusal names has to work ------------------------------
echo "== the remedy the kaizen-born refusal names =="
# gate_PLAN refuses a kaizen-born `auto` and names ONE way out: `run 'sdd approve <mission>'`.
# cmd_approve reads `auto` as "already approved — nothing to do" and returns 0 without writing.
# The two sets are not merely overlapping, they are nested: the gate refuses only when the value is
# `auto`, and `auto` is exactly what makes approve bail. Every plan the gate stops is a plan the
# named remedy declines to fix, so the instruction never works — not sometimes, never. What is left
# is hand-typing `humano-YYYY-MM-DD` into the frontmatter, which is the failure `sdd approve` was
# built to end and which the refusal's own comment says it exists to avoid.
#
# The assertion above this one already reaches the approved state — with `sed -i`. That is why the
# seam went unmeasured: simulating the remedy proves the GATE accepts what the command would write,
# never that the COMMAND gets there. This one invokes the remedy the runner prints.
#
# Found by sdd-qa walking the journey in mission 20260816-portas-do-humano: `sdd why`, `sdd status`
# and `sdd run` each print the instruction, and all three loop forever.
QM="20260107-named-remedy"
QMDIR="$FIX/docs/handoffs/$QM"
mkdir -p "$QMDIR"
# The slug carries neither "already" nor the words the probe looks for below: a fixture whose name
# satisfies the probe hands the runner the needle (the I4 notes paid for that lesson once).
cat > "$QMDIR/00-missao.md" <<'EOF'
---
missao: 20260107-named-remedy
branch: main
titulo: fixture — a machine-approved plan with a verdict beside it
aprovacao: auto
---
# Mission
EOF
: > "$QMDIR/01-plano.md"
cat > "$QMDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$QMDIR"
printf -- '---\nmissao: %s\n---\n# Verdict\n' "$QM" > "$QMDIR/05-verdict.md"
( cd "$FIX" && git add -A && git commit -qm "fixture: a kaizen-born plan carrying auto" ) >/dev/null

# The SIBLING that keeps the fix honest: `auto` with no verdict beside it is a legacy
# planner-written plan, already approved, and `sdd approve` must go on declining it. Without this
# half the cheapest way to satisfy the assertion above is to drop `auto` from the bail case
# altogether — which would rewrite every legitimate `auto` into `humano-<today>` on contact,
# erasing the PLAN-AUTO provenance the value carries. What is being demanded is that approve act on
# the kaizen-born condition, not that it stop recognising approval.
QN="20260107-planner-auto"
QNDIR="$FIX/docs/handoffs/$QN"
mkdir -p "$QNDIR"
sed -e "s/$QM/$QN/" -e 's/^titulo:.*/titulo: fixture — an ordinary plan the planner approved/' \
    -e '/^risk_links:/d' "$QMDIR/00-missao.md" > "$QNDIR/00-missao.md"
: > "$QNDIR/01-plano.md"
cp "$QMDIR/checkpoint.md" "$QNDIR/checkpoint.md"
( cd "$FIX" && git add -A && git commit -qm "fixture: a planner-written plan approved auto" ) >/dev/null

QM_WHY="$( cd "$FIX" && "$SDD" why "$QM" PLAN 2>&1 )"
QM_DAY_0="$(date +%F)"
QM_OUT="$( cd "$FIX" && "$SDD" approve "$QM" 2>&1 <<< "y" )"; QM_RC=$?
QM_DAY_1="$(date +%F)"
QM_LINE="$(grep -m1 '^aprovacao:' "$QMDIR/00-missao.md")"
QM_PHASE="$( cd "$FIX" && "$SDD" phase "$QM" 2>&1 )"
QN_HEAD_0="$( cd "$FIX" && git rev-parse HEAD )"
QN_OUT="$( cd "$FIX" && "$SDD" approve "$QN" 2>&1 <<< "y" )"
QN_LINE="$(grep -m1 '^aprovacao:' "$QNDIR/00-missao.md")"
QN_HEAD_1="$( cd "$FIX" && git rev-parse HEAD )"
# The refusal is asserted FIRST: without it a runner that simply stopped refusing kaizen-born plans
# would satisfy every clause below, and this assertion would quietly become a test of nothing.
# `already approved` is demanded ABSENT on one side and PRESENT on the other for the same reason the
# `auto` check exists above — the bail path and the write path both return 0, so rc alone cannot
# tell them apart.
# The announcement clause was added by sdd-executor closing F1, after a sabotage pass found it was
# the one degradation that survived: stripping the warning left `sdd approve` silently replacing a
# committed `aprovacao: auto` with `humano-<today>`, and every clause below stayed green. Overwriting
# a value the artifact carries is exactly what this command was built NOT to do quietly — the human
# is told which of the two `auto`s this is before being asked. Demanded present on the kaizen-born
# side and ABSENT on the verdict-less one, so a runner that simply warns at every approve fails too.
if grep -q 'kaizen-born' <<< "$QM_WHY" \
   && [ "$QM_RC" -eq 0 ] \
   && { [ "$QM_LINE" = "aprovacao: humano-$QM_DAY_0" ] \
        || [ "$QM_LINE" = "aprovacao: humano-$QM_DAY_1" ]; } \
   && ! grep -q 'already approved' <<< "$QM_OUT" \
   && grep -q 'born of sdd kaizen' <<< "$QM_OUT" \
   && [ "$QM_PHASE" != "PLAN" ] \
   && [ "$QN_LINE" = "aprovacao: auto" ] \
   && grep -q 'already approved' <<< "$QN_OUT" \
   && grep -q 'you are on the base branch' <<< "$QM_OUT" \
   && ! grep -q 'you are on the base branch' <<< "$QN_OUT" \
   && ! grep -q 'born of sdd kaizen' <<< "$QN_OUT" \
   && [ "$QN_HEAD_1" = "$QN_HEAD_0" ]; then
  pass "approve resolves the refusal that names it, and still declines an 'auto' with no verdict"
else
  fail "approve resolves the refusal that names it, and still declines an 'auto' with no verdict" \
       "PLAN refused for kaizen-born, then the born plan announced and 'aprovacao: humano-$QM_DAY_0' written and the phase off PLAN — while the verdict-less sibling stays 'aprovacao: auto', unannounced and uncommitted" \
       "why: $QM_WHY | rc $QM_RC, phase $QM_PHASE, line '$QM_LINE', out: $(tail -2 <<< "$QM_OUT") | sibling line '$QN_LINE', sibling out: $(tail -1 <<< "$QN_OUT")"
fi

# --- approve is a door that commits, so it says which branch it is on ------
echo "== approve on the base branch =="
# warn_if_on_base_branch has ONE definition and its comment enumerates "the four doors that can end
# up committing": preflight, run, retry, kaizen. `sdd approve` commits — it is the fifth, written in
# the same mission that closed the silence for the fourth, and it is the only one that does not
# warn. Approving while standing on `main` drops a `chore(missao)` commit straight into the base
# branch without a word, which is the class this mission exists to end.
#
# A warning and never a `die`: the plan legitimately lives on the base branch before the mission
# branch is cut (ensure_mission_branch cuts it FROM there), so refusing would break the ordinary
# flow. The pair is what keeps it honest — a guard that always fires teaches people to skip reading
# it, and is indistinguishable from a banner.
#
# `n` on both calls: the warning fires before the question, so the pair measures the warning alone
# and leaves the fixture's history untouched.
QW="20260108-door-that-commits"
QWDIR="$FIX/docs/handoffs/$QW"
mkdir -p "$QWDIR"
cat > "$QWDIR/00-missao.md" <<'EOF'
---
missao: 20260108-door-that-commits
titulo: fixture — approving from the base branch
aprovacao:
branch:
---
# Mission
EOF
: > "$QWDIR/01-plano.md"
cat > "$QWDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$QWDIR"
( cd "$FIX" && git add -A && git commit -qm "fixture: a plan waiting for approval" ) >/dev/null

( cd "$FIX" && git checkout -q main )
QW_ON_BASE="$( cd "$FIX" && "$SDD" approve "$QW" 2>&1 <<< "n" )"
( cd "$FIX" && git checkout -q -b off-base-for-approve )
QW_OFF_BASE="$( cd "$FIX" && "$SDD" approve "$QW" 2>&1 <<< "n" )"
QW_BRANCH="$( cd "$FIX" && git branch --show-current )"
# A third invocation, back on the base branch, with the increment table made unparseable. The
# branch is the ONLY thing this guard may depend on, and the pair above cannot say so: a sabotage
# pass moved the call inside the `if [ -n "$rows" ]` arm and every clause stayed green, because the
# fixture happened to satisfy the unrelated condition. That is how a guard ends up firing for the
# missions that need it least — and a half-written checkpoint is exactly the mission most likely to
# be approved in a hurry, from wherever the human is standing.
( cd "$FIX" && git checkout -q main )
printf 'this file carries no parseable increment row\n' > "$QWDIR/checkpoint.md"
QW_NOROWS="$( cd "$FIX" && "$SDD" approve "$QW" 2>&1 <<< "n" )"
QW_NOROWS_N="$(grep -c 'you are on the base branch' <<< "$QW_NOROWS")"
( cd "$FIX" && git checkout -q -- "docs/handoffs/$QW/checkpoint.md" )
# WHERE in the output, not merely whether: the clause below was added by sdd-executor closing F2,
# after a sabotage pass found it was the one degradation the pair alone could not see. Moving the
# call to just after `read -r ans` keeps both greps green and tells the human which branch they
# were standing on AFTER they already answered — a guard that arrives late is not a guard, it is a
# receipt, and the SQ-97 class this mission exists to end is precisely being told after the fact.
# The prompt carries no trailing newline, so a warning printed after it lands ON the prompt line
# and the comparison is strict: equal line numbers are the late warning, not an early one.
#
# awk with `exit` rather than `grep -n | head -1`: one process, no pipe, so nothing here can return
# 141 under `pipefail` when the match is found before the writer finishes (a house lesson, in
# CLAUDE.md). Both numbers are demanded non-empty — a missing warning would otherwise arrive as an
# empty string and compare its way to a pass.
#
# Counted, not just present, for the reason the `retry ` pair states: with "at least one" a guard
# that fires early AND again after the answer passes, and the late copy is the crying wolf the
# definition's own comment says it must never become. Exactly one on the base branch, exactly none
# off it.
QW_WARN_N="$(grep -c 'you are on the base branch' <<< "$QW_ON_BASE")"
QW_WARN_OFF_N="$(grep -c 'you are on the base branch' <<< "$QW_OFF_BASE")"
QW_WARN_AT="$(awk '/you are on the base branch/ { print NR; exit }' <<< "$QW_ON_BASE")"
QW_ASK_AT="$(awk '/approve this plan/ { print NR; exit }' <<< "$QW_ON_BASE")"
if [ "$QW_WARN_N" -eq 1 ] \
   && [ "$QW_WARN_OFF_N" -eq 0 ] \
   && [ "$QW_NOROWS_N" -eq 1 ] \
   && [ -n "$QW_WARN_AT" ] && [ -n "$QW_ASK_AT" ] && [ "$QW_WARN_AT" -lt "$QW_ASK_AT" ]; then
  pass "approve warns about the base branch it is about to commit into, and is silent off it"
else
  fail "approve warns about the base branch it is about to commit into, and is silent off it" \
       "exactly one warning on main and BEFORE the [y/N] question, none on $QW_BRANCH, one again with an unparseable checkpoint" \
       "on main: $QW_WARN_N warning(s), at line ${QW_WARN_AT:-<none>}, question at line ${QW_ASK_AT:-<none>}, $(tail -2 <<< "$QW_ON_BASE") | off base: $QW_WARN_OFF_N warning(s), $(tail -2 <<< "$QW_OFF_BASE") | no rows: $QW_NOROWS_N warning(s), $(tail -1 <<< "$QW_NOROWS")"
fi

# --- frontmatter_write: what it must not trust (#81) -----------------------
echo "== frontmatter_write =="
# Two worlds of their own, each with `branch: <placeholder>`, so that a change in which branch the
# approve lands on never moves these probes: they measure the writer, not the door.
#
# 1. A symlinked 00-missao.md. Writing THROUGH the link would put the approval outside the commit
# (the target lives outside the mission directory); REPLACING it — what `mv -f` over the link did,
# measured — turns the link into a regular file, leaves the real target with an empty `aprovacao:`
# and commits the type change. Both are wrong, so the writer refuses: the link stays a link, the
# target stays unapproved, and HEAD does not move.
FL="20260109-linked-mission"
FLDIR="$FIX/docs/handoffs/$FL"
mkdir -p "$FLDIR" "$FIX/elsewhere"
cat > "$FIX/elsewhere/real-missao.md" <<'EOF'
---
missao: 20260109-linked-mission
titulo: fixture — a mission file that is a link
aprovacao:
risk_links: v1
branch: <placeholder>
---
# Mission
EOF
ln -s ../../../elsewhere/real-missao.md "$FLDIR/00-missao.md"
: > "$FLDIR/01-plano.md"
cat > "$FLDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$FLDIR"
( cd "$FIX" && git add -A && git commit -qm "fixture: a linked mission file" ) >/dev/null
FL_HEAD_0="$( cd "$FIX" && git rev-parse HEAD )"
FL_OUT="$( cd "$FIX" && "$SDD" approve "$FL" 2>&1 <<< "y" )"; FL_RC=$?
FL_TARGET_LINE="$(grep -m1 '^aprovacao:' "$FIX/elsewhere/real-missao.md")"
FL_HEAD_1="$( cd "$FIX" && git rev-parse HEAD )"
# The fixture is asserted to BE a link before anything is concluded from it: a probe whose world
# did not get built would read "refused" off an unrelated failure.
if [ "$FL_RC" -ne 0 ] \
   && grep -q 'symbolic link' <<< "$FL_OUT" \
   && grep -q "00-missao.md" <<< "$FL_OUT" \
   && [ -L "$FLDIR/00-missao.md" ] \
   && [ "$FL_TARGET_LINE" = "aprovacao:" ] \
   && [ "$FL_HEAD_1" = "$FL_HEAD_0" ] \
   && [ -z "$( cd "$FIX" && git status --porcelain -- "docs/handoffs/$FL" elsewhere )" ]; then
  pass "sdd approve refuses a symlinked 00-missao.md and writes nothing"
else
  fail "sdd approve refuses a symlinked 00-missao.md and writes nothing" \
       "rc != 0 naming the symbolic link, the link still a link, the target still 'aprovacao:', HEAD unmoved" \
       "rc $FL_RC, link: $([ -L "$FLDIR/00-missao.md" ] && echo yes || echo no), target '$FL_TARGET_LINE', HEAD moved: $([ "$FL_HEAD_1" = "$FL_HEAD_0" ] && echo no || echo yes), out: $(tail -2 <<< "$FL_OUT")"
fi

# 2. A chmod that fails. `chmod --reference` is GNU; a userland without it (or a filesystem that
# refuses the mode) left the approved artifact 0600 from the mktemp, and `2>/dev/null || true` said
# nothing. The approval is still written — losing the mode is not worth losing the human's `y` —
# but the output has to say so, naming the file. The shim is first on PATH for THIS call only (the
# mould is the `$FIX/.bsd` of check-preflight.sh), and the floor proves the shim is armed.
FC="20260110-chmod-fails"
FCDIR="$FIX/docs/handoffs/$FC"
mkdir -p "$FCDIR" "$FIX/.nochmod"
cat > "$FCDIR/00-missao.md" <<'EOF'
---
missao: 20260110-chmod-fails
titulo: fixture — a chmod that refuses
aprovacao:
branch: <placeholder>
---
# Mission
EOF
: > "$FCDIR/01-plano.md"
cat > "$FCDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | fatia de fixture | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$FCDIR"
printf '#!/bin/sh\nexit 1\n' > "$FIX/.nochmod/chmod"
/bin/chmod +x "$FIX/.nochmod/chmod"
( cd "$FIX" && printf '.nochmod/\n' >> .git/info/exclude && git add -A && git commit -qm "fixture: a plan whose chmod fails" ) >/dev/null
FC_ARMED=no; PATH="$FIX/.nochmod:$PATH" chmod +x "$FCDIR/01-plano.md" 2>/dev/null || FC_ARMED=yes
FC_OUT="$( cd "$FIX" && PATH="$FIX/.nochmod:$PATH" "$SDD" approve "$FC" 2>&1 <<< "y" )"; FC_RC=$?
FC_LINE="$(grep -m1 '^aprovacao:' "$FCDIR/00-missao.md")"
if [ "$FC_ARMED" = yes ] \
   && [ "$FC_RC" -eq 0 ] \
   && [[ "$FC_LINE" == "aprovacao: humano-"* ]] \
   && grep -q 'warn.*could not keep the mode of .*00-missao.md' <<< "$FC_OUT"; then
  pass "frontmatter_write warns when it cannot keep the mode"
else
  fail "frontmatter_write warns when it cannot keep the mode" \
       "the shim armed, rc 0, 'aprovacao: humano-…' written, and a warning naming 00-missao.md" \
       "armed $FC_ARMED, rc $FC_RC, line '$FC_LINE', out: $(tail -3 <<< "$FC_OUT")"
fi

# 3. The listing the human approves from. It reads checkpoint_rows like gate_EXEC and `sdd status`,
# and an empty Title cell used to shift every column after it (issue #146): the Check landed in
# the title and the Commit placeholder in the status, so the human was asked to approve an
# increment listed as `—`. Answered `n`, so nothing is written — what is under test is the listing.
FT="20260111-empty-title"
FTDIR="$FIX/docs/handoffs/$FT"
mkdir -p "$FTDIR"
cat > "$FTDIR/00-missao.md" <<'EOF'
---
missao: 20260111-empty-title
titulo: fixture — an increment with an empty Title cell
aprovacao:
branch: <placeholder>
---
# Mission
EOF
: > "$FTDIR/01-plano.md"
cat > "$FTDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 |  | `true` → `0` | pending | — |
EOF
approval_fixture_risks "$FTDIR"
( cd "$FIX" && git add -A && git commit -qm "fixture: a plan with an empty Title cell" ) >/dev/null
FT_OUT="$( cd "$FIX" && "$SDD" approve "$FT" 2>&1 <<< "n" )"
assert_eq "an empty Title cell leaves the approve listing reading the increment's own status" "1" \
  "$(grep -cE '^    I1 +pending$' <<< "$FT_OUT")"

# --- sdd close: the artifact decides, never the exit code ------------------
# `cmd_close` printed `ok <issue> closed` off `[ "$rc" -eq 0 ]` — the exit code of the session it
# had just asked to close the issue. That rc is SHARED between two branches: the session that
# closed the issue exits 0, and so does the session that only ASKED whether to close it. Measured
# on 2026-08-25 in the M2 pilot — `ok SQ-108 closed` printed over an issue sitting in "Em
# andamento". It is the shape principle 1 of CLAUDE.md refuses (gate = artifact, never label), and
# the pattern that is right is one screen up in gate_PR, which re-reads the live PR.
#
# The nine regimes below are DIFFERENTIAL pairs: each demands the text of the branch it is in AND
# the absence of the other branch's marker. A message that carried both would satisfy either half
# alone, which is how an assertion stops distinguishing anything.
#
# `session-spent` is a term of most of them and not decoration. The verification query is also the
# PRE-CHECK, so where it runs decides whether a verdict this command cannot reach costs a paid
# session: an assertion that only read the rc would be equally green with the whole check moved
# below the session, which is the shape the first round of this work shipped.
#
# They run LAST on purpose — the claude stub planted at the top of this file exists to turn any
# real session into a loud failure, and this block has to replace it with one that answers. The
# fixture is put BACK at the end of the block rather than left mutated, so "runs last" stops being
# a load-bearing assumption a future author can break silently by appending below.
echo "== sdd close: the artifact decides =="

CLOSE_CTL="$FIX/.sdd/logs/close-ctl"           # the acli stub's answers, one per invocation
CLOSE_MARK="$FIX/.sdd/logs/close-session-ran"  # the claude stub's marker: a session WAS spent
CLOSE_RCFILE="$FIX/.sdd/logs/close-session-rc" # what the claude stub exits with
CLOSE_ACLI_LOG="$FIX/.sdd/logs/close-acli-calls"
CLOSE_JOURNAL="$FIX/.sdd/logs/$MISSION/pipeline.log"
mkdir -p "$FIX/.sdd/logs/$MISSION"

# The close session, reproduced: it spends a session, leaves a marker so "was a session spent?" is
# ASSERTED and not assumed, exits with whatever the control file says — and never closes anything.
CLOSE_ARGV="$FIX/.sdd/logs/close-session-argv"
cat > "$FIX/.stub/claude" <<STUB
#!/usr/bin/env bash
: > "$CLOSE_MARK"
printf '%s\\n' "\$@" > "$CLOSE_ARGV"
printf '%s\\n' "\${CLAUDE_CODE_EFFORT_LEVEL-unset}" > "$CLOSE_ARGV.env"
exit "\$(cat "$CLOSE_RCFILE" 2>/dev/null || echo 0)"
STUB
chmod +x "$FIX/.stub/claude"

# cmd_close asks `gh` once before it spends anything. Only the combined query carries a PR head.
printf 'MERGED\n' > "$FIX/.sdd/logs/close-pr-state"
cat > "$FIX/.stub/gh" <<'STUB'
#!/usr/bin/env bash
[ "${1:-}" = "pr" ] && [ "${2:-}" = "view" ] || { echo "unexpected gh call: $*" >&2; exit 9; }
if [ -n "${CLOSE_PR_CALLS:-}" ]; then printf '%s\n' "${3:-}" >> "$CLOSE_PR_CALLS"; fi
[ -z "${CLOSE_EXPECTED_PR:-}" ] || [ "${3:-}" = "$CLOSE_EXPECTED_PR" ] || exit 9
cat .sdd/logs/close-pr-state
if [ "${4:-}" = --json ] && [ "${5:-}" = state,headRefOid ] && [ -f .sdd/logs/close-pr-head ]; then
  cat .sdd/logs/close-pr-head
fi
STUB
chmod +x "$FIX/.stub/gh"

# PROVENANCE — every byte below is stdout captured live on 2026-08-25 from the real Jira this repo
# tickets against, never written from memory (CLAUDE.md: a fixture and the gate that reads it
# written by the same hand agree with each other instead of measuring anything):
#
#   acli jira workitem search --jql "key = SQ-108 AND statusCategory = Done" \
#        --fields "key,status" --json
#
# `done` is that command's stdout for a CLOSED issue — which is why the fixture mission carries the
# real key SQ-108: renaming it to something tidier would make this a fixture written from memory.
# `notdone` is the same command against an OPEN issue (SQ-98): `[]`, and **rc 0 in both cases** —
# the exit code discriminates nothing, and the SHAPE of the answer is the only witness there is.
#
# The captured bytes live in tests/fixtures/ rather than in a heredoc here, and that is not tidying:
# a Jira status name is LOCALIZED — this instance answers in pt-BR — so inlining it would put
# Portuguese into a file check-lang.sh scans as English kit surface — and the only ways out of that
# would be to edit the capture until the scan goes quiet, which is a fixture written from memory
# wearing a fixture's clothes. tests/fixtures/ is captured third-party DATA, never kit logic; the
# header of check-lang.sh names the category.
#
# DECLARED LIMIT, because this is the fourth third-party fixture in the kit and the first with no
# drift sensor: `health_provenance` pins the other three against the skill file each was captured
# from, and there is no installed file to diff a CLI's stdout against. If acli renames `key` or
# moves it under `fields`, `close_query`'s `.[]?.key` stops matching, `sdd close` answers "still
# open" over every real close, and every regime below stays green on the frozen bytes. What IS
# pinned here is the shape the runner depends on — the assertion right below — so a fixture edited
# until the tests pass fails instead. Re-capture with the command above when acli majors.
cp "$ROOT/tests/fixtures/acli-workitem-search-done.json" "$FIX/.stub/acli-done.json"
assert_eq "close: the captured acli fixture still has the shape close_query reads" \
  "array:true key:SQ-108 status:1" \
  "array:$(jq -r 'type == "array"' "$FIX/.stub/acli-done.json") key:$(jq -r '.[0].key' "$FIX/.stub/acli-done.json") status:$(jq -r '[.[0].fields.status.statusCategory.key == "done"] | length' "$FIX/.stub/acli-done.json")"

# Same provenance, same day: the failure text, captured by pointing HOME at an empty directory so
# the tool had no credentials. It came back on **rc 1** — the plan for this work had assumed rc 0,
# and the live probe said otherwise. Both are exercised below and the reason is structural: the
# runner captures with `|| true`, so a non-JSON answer arriving with a success rc is a world the
# code manufactures for itself no matter which code the tool actually picked.
printf '%s\n' "✗ Error: unauthorized: use 'acli [product] auth login' to authenticate" \
  > "$FIX/.stub/acli-unauth.txt"

# One verdict per INVOCATION, and the sequence is the whole point: `cmd_close` asks twice — once
# before the session and once after — and the two answers have to be settable independently or the
# regimes cannot tell "refused before spending anything" from "asked, spent, then refused". Runs
# past the end of the list repeat the last line, so a one-word sequence still means "always this".
cat > "$FIX/.stub/acli" <<STUB
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$CLOSE_ACLI_LOG"
n=\$(wc -l < "$CLOSE_ACLI_LOG")
v="\$(sed -n "\${n}p" "$CLOSE_CTL" 2>/dev/null)"
[ -n "\$v" ] || v="\$(tail -1 "$CLOSE_CTL" 2>/dev/null)"
case "\$v" in
  done)    cat "$FIX/.stub/acli-done.json" ;;
  notdone) printf '[]\n' ;;
  error0)  cat "$FIX/.stub/acli-unauth.txt"; exit 0 ;;
  *)       cat "$FIX/.stub/acli-unauth.txt"; exit 1 ;;
esac
STUB
chmod +x "$FIX/.stub/acli"

CLOSE_ISSUE="SQ-108"
printf -- '---\nfase: TICKET\nissue: %s\n---\n# TICKET\n' "$CLOSE_ISSUE" > "$MDIR/10-ticket.md"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/1\n---\n# PR\n' > "$MDIR/50-pr.md"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$FIX/.sdd/config.sh"

# has <text> <ERE> -> 1|0. A term of a composed assertion, so a red names WHICH half moved instead
# of only reporting that something did.
has() { if grep -qE "$2" <<< "$1"; then printf 1; else printf 0; fi }
spent() { if [ -e "$CLOSE_MARK" ]; then printf 1; else printf 0; fi }
acli_calls() { if [ -e "$CLOSE_ACLI_LOG" ]; then wc -l < "$CLOSE_ACLI_LOG" | tr -d ' '; else printf 0; fi }

# close_run <acli verdict sequence, space-separated> <session rc> — CALLED, never substituted: it
# publishes its results in globals, and a `$(close_run …)` would run it in a subshell where every
# one of those assignments dies with the substitution. That is a scar this repo already carries
# (CLAUDE.md, the one-shot guard of autonomy_kit_stamp), and it is why the two outputs come back as
# CLOSE_RC_OUT/CLOSE_OUT.
CLOSE_RC_OUT=0
CLOSE_OUT=""
close_run() {
  rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG" "$CLOSE_JOURNAL"
  # Herestring into `tr`, never `printf … | tr`: this file runs under `pipefail`, where the pipe
  # form is the family check-pipefail.sh exists to keep out.
  tr ' ' '\n' <<< "$1" > "$CLOSE_CTL"
  printf '%s\n' "$2" > "$CLOSE_RCFILE"
  CLOSE_RC_OUT=0
  CLOSE_OUT="$( cd "$FIX" && "$SDD" close "$MISSION" 2>&1 )" || CLOSE_RC_OUT=$?
}

# 1. No acli on the machine. Fail-closed and BEFORE the session: a verdict this command cannot
#    reach is not a reason to spend a budget first and then admit it. `session-spent:0` is the
#    whole point of the regime — without it the guard could sit after the session and still pass.
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
printf 'done\n' > "$CLOSE_CTL"
printf '0\n' > "$CLOSE_RCFILE"
C1_RC=0
C1_OUT="$( cd "$FIX" && SDD_ACLI_BIN=/nonexistent/acli "$SDD" close "$MISSION" 2>&1 )" || C1_RC=$?
assert_eq "close: with no acli reachable it fails before spending a session, and says what to run by hand" \
  "rc:1 acli:1 jql:1 auth:1 session-spent:0" \
  "rc:$C1_RC acli:$(has "$C1_OUT" 'acli') jql:$(has "$C1_OUT" 'statusCategory = Done') auth:$(has "$C1_OUT" 'auth') session-spent:$(spent)"

# 2. The pre-check sits BELOW the JIRA gate, and only this regime says so. Regime 9 cannot: it
#    leaves acli reachable, so a pre-check lifted above `JIRA_ENABLED` would still find one and
#    stay quiet. Measured on 2026-08-25 by lifting it: every close regime stayed green while
#    `sdd close` began dying with rc 1 on every JIRA-less repo with no acli installed — a repo that
#    tickets nothing has no business needing a Jira CLI.
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$FIX/.sdd/config.sh"
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
C2_RC=0
C2_OUT="$( cd "$FIX" && SDD_ACLI_BIN=/nonexistent/acli "$SDD" close "$MISSION" 2>&1 )" || C2_RC=$?
assert_eq "close: with JIRA off an absent acli is nobody's business — the pre-check is below the gate" \
  "rc:0 nothing:1 acli-error:0 session-spent:0" \
  "rc:$C2_RC nothing:$(has "$C2_OUT" 'nothing to close') acli-error:$(has "$C2_OUT" 'cannot reach') session-spent:$(spent)"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$FIX/.sdd/config.sh"

# 3. THE INCIDENT. The session exits 0 having only asked for confirmation; the issue is still open.
close_run "notdone notdone" 0
assert_eq "close: a session that exits 0 having only ASKED does not get to call the issue closed" \
  "rc:1 confirms:0 refuses:1 session-spent:1 journal:1" \
  "rc:$CLOSE_RC_OUT confirms:$(has "$CLOSE_OUT" 'JIRA confirms') refuses:$(has "$CLOSE_OUT" 'does not confirm') session-spent:$(spent) journal:$(has "$(cat "$CLOSE_JOURNAL" 2>/dev/null || true)" 'verified=false')"

# 4. Confirmed by the issue itself — open before the session, Done after it.
close_run "notdone done" 0
assert_eq "close: with the issue actually Done it says closed, and the journal records what confirmed it" \
  "rc:0 confirms:1 refuses:0 session-spent:1 journal:1" \
  "rc:$CLOSE_RC_OUT confirms:$(has "$CLOSE_OUT" 'JIRA confirms') refuses:$(has "$CLOSE_OUT" 'does not confirm') session-spent:$(spent) journal:$(has "$(cat "$CLOSE_JOURNAL" 2>/dev/null || true)" 'verified=true')"

# 5. The artifact outranks the exit code in BOTH directions — a session that fell over after
#    closing the issue closed the issue. Without this regime the fix could be "trust rc AND the
#    JQL", which is a second label added to the first rather than the artifact deciding.
close_run "notdone done" 1
assert_eq "close: a session that failed but left the issue Done is a close, and the rc is reported not obeyed" \
  "rc:0 confirms:1 refuses:0 rc-shown:1" \
  "rc:$CLOSE_RC_OUT confirms:$(has "$CLOSE_OUT" 'JIRA confirms') refuses:$(has "$CLOSE_OUT" 'does not confirm') rc-shown:$(has "$CLOSE_OUT" 'exited 1')"

# 6. Prose where JSON was expected, under BOTH exit codes — the expired-auth world the fixture in
#    .stub/acli-unauth.txt was captured from. It is refused at the PRE-CHECK, so `session-spent:0`
#    is the term that matters: `command -v` cannot see expired auth, so a pre-check that only asked
#    whether the binary exists spent the whole budget on the one unreachable case that happens.
close_run "error1" 0
C6_RC1="$CLOSE_RC_OUT"; C6_OUT1="$CLOSE_OUT"; C6_SPENT1="$(spent)"
close_run "error0" 0
assert_eq "close: an acli answering prose is refused BEFORE the session, whichever exit code it picks" \
  "rc1:1 json1:1 confirms1:0 spent1:0 rc0:1 json0:1 confirms0:0 spent0:0" \
  "rc1:$C6_RC1 json1:$(has "$C6_OUT1" 'did not answer JSON') confirms1:$(has "$C6_OUT1" 'JIRA confirms') spent1:$C6_SPENT1 rc0:$CLOSE_RC_OUT json0:$(has "$CLOSE_OUT" 'did not answer JSON') confirms0:$(has "$CLOSE_OUT" 'JIRA confirms') spent0:$(spent)"

# 7. Reachable before the session, gone after it — auth expiring mid-session is the ordinary way.
#    THREE outcomes, not two: "I asked and JIRA said no" and "I could not ask" both fall closed, but
#    a human told the session merely asked for confirmation goes and reads the wrong log. The
#    `still-open:0` term is the half that makes this regime distinguish anything.
close_run "notdone error1" 0
assert_eq "close: acli that dies after the session is UNVERIFIED, not 'the session only asked'" \
  "rc:1 unverified:1 still-open:0 confirms:0 session-spent:1 journal:1" \
  "rc:$CLOSE_RC_OUT unverified:$(has "$CLOSE_OUT" 'UNVERIFIED') still-open:$(has "$CLOSE_OUT" 'is still open') confirms:$(has "$CLOSE_OUT" 'JIRA confirms') session-spent:$(spent) journal:$(has "$(cat "$CLOSE_JOURNAL" 2>/dev/null || true)" 'reachable=false')"

# 7b. r3 finding #2: the CONTENT of the pointer, not the marker. The assertion above reads
#     `UNVERIFIED` and `is still open` — both untouched by the fix that made these messages useful —
#     so the fix itself had no sensor: reverting `see $close_logs` to `see $logfile` left the whole
#     suite green, rc 0. The `summary:` term alone would be that same green, because `$logfile` was
#     always named; the two terms that decide anything are `raw:` and `err:`. They matter because
#     since this arm streams, `$logfile` is the DISTILLED summary — 0 bytes in exactly the case a
#     human opens it for, a session that died before its terminal `result` — and the two files that
#     do carry the evidence are the ones a message has to name.
assert_eq "close names the raw stream and the stderr beside the summary" \
  "summary:1 raw:1 err:1" \
  "summary:$(has "$CLOSE_OUT" '.json') raw:$(has "$CLOSE_OUT" 'raw stream:') err:$(has "$CLOSE_OUT" 'stderr:')"

# 8. Already Done before anything is spent. The pre-check is the verification query, so this costs
#    ONE acli call and no session — it used to cost a whole one to learn the issue was shut. The
#    `acli-calls:1` term is what pins that: a second call would mean the query ran after a session
#    that this regime says never happened.
close_run "done" 0
assert_eq "close: an issue already Done is confirmed without spending a session at all" \
  "rc:0 already:1 confirms:1 session-spent:0 acli-calls:1 journal:1" \
  "rc:$CLOSE_RC_OUT already:$(has "$CLOSE_OUT" 'already Done') confirms:$(has "$CLOSE_OUT" 'JIRA confirms') session-spent:$(spent) acli-calls:$(acli_calls) journal:$(has "$(cat "$CLOSE_JOURNAL" 2>/dev/null || true)" 'session=none')"

# 8b. The prompt carries the AUTHORIZATION. `sdd close` is post-merge and is typed by a human:
#     the permission has already been given by the act of running the command. The `ticket` skill
#     nevertheless writes, twice in its own SKILL.md, that it must confirm with a developer before
#     transitioning — so the bare `/ticket close <issue>` opened a session that stopped to ask a
#     human who is not in the room, burned US$ 0,86 and 43 s, and closed nothing. Measured
#     2026-09-16. Repeating the session repeats the question, which is why the fix is the prompt
#     and not a retry.
#
#     ⚠️ WHAT THIS PROVES, AND WHERE THE OTHER HALF WAS MEASURED. The argv is the RUNNER's side of
#     the boundary: it says the sentence left this repo and reached the process. It cannot say the
#     harness delivers prose that follows a slash command to the model, and that risk was real —
#     an expansion keeping only the command would drop every word. Measured outside this suite on
#     2026-09-18, because no stub can answer it: a real `claude -p` carrying `/ticket close ZZZ-0`
#     on its first line and an instruction four lines down obeyed the instruction (US$ 0,0475,
#     haiku, one turn). The fallback that measurement made unnecessary is `--append-system-prompt`.
#     Same helper and same control word as regime 4, which is the cheapest regime that actually
#     spends a session: the issue is open before it and Done after it.
rm -f "$CLOSE_ARGV"
close_run "notdone done" 0
CLOSE_ARGV_TEXT="$(cat "$CLOSE_ARGV" 2>/dev/null || echo "")"
CLOSE_JOURNAL_UNSET="$(grep -F '  CLOSE  ' "$CLOSE_JOURNAL" 2>/dev/null || echo "")"
assert_eq "close: the prompt tells the session the human already authorised it, and no dev is here to ask" \
  "slash:1 authorised:1 nobody:1 dont-ask:1" \
  "slash:$(has "$CLOSE_ARGV_TEXT" '/ticket close') authorised:$(has "$CLOSE_ARGV_TEXT" 'already authorised') nobody:$(has "$CLOSE_ARGV_TEXT" 'no developer') dont-ask:$(has "$CLOSE_ARGV_TEXT" 'without asking')"

# The close session is the one `claude -p` of the pipeline that does not go through run_phase, so
# EFFORT_TICKET has to be threaded into it by hand — the same key the TICKET phase reads. Both halves
# in one assertion: the run above had no EFFORT_* configured and carried no flag; this one has the
# key set and must carry it. One argv line per argument, so `--effort` is followed by its value.
# And the variable a parent session hands down must not reach it: CLAUDE_CODE_EFFORT_LEVEL outranks
# the settings, so an inherited one would silently override what the target configured. Exported
# on purpose, the way a terminal inside an interactive session has it.
printf 'EFFORT_TICKET="low"\n' >> "$FIX/.sdd/config.sh"
rm -f "$CLOSE_ARGV" "$CLOSE_ARGV.env"
export CLAUDE_CODE_EFFORT_LEVEL=max
close_run "notdone done" 0
unset CLAUDE_CODE_EFFORT_LEVEL
sed -i '/^EFFORT_TICKET=/d' "$FIX/.sdd/config.sh"
CLOSE_JOURNAL_SET="$(grep -F '  CLOSE  ' "$CLOSE_JOURNAL" 2>/dev/null || echo "")"
assert_eq "close: an inherited CLAUDE_CODE_EFFORT_LEVEL does not reach the close session" \
  "unset" "$(cat "$CLOSE_ARGV.env" 2>/dev/null || echo missing)"
assert_eq "close: EFFORT_TICKET reaches the close session as --effort, and nothing is passed without it" \
  "unset:- set:low" \
  "unset:$(grep -A1 -xF -- '--effort' <<< "$CLOSE_ARGV_TEXT" | sed -n 2p | grep . || echo -) set:$(grep -A1 -xF -- '--effort' "$CLOSE_ARGV" 2>/dev/null | sed -n 2p)"
# The stream does not carry the effort, so the journal is the only record of what the close session
# ran at (config/schema.md, "Effort per phase"). Same two runs, same field as the phase line:
# `settings` when the key is empty, the value when it is set. The CLOSE row is read from each run's
# own journal (close_run removes it first), so neither half can pass on the other's line.
assert_eq "close: the CLOSE journal row records the effort the session ran at" \
  "unset:settings set:low" \
  "unset:$(grep -oE ' effort=[^ ]*' <<< "$CLOSE_JOURNAL_UNSET" | cut -d= -f2 | grep . || echo -) set:$(grep -oE ' effort=[^ ]*' <<< "$CLOSE_JOURNAL_SET" | cut -d= -f2 | grep . || echo -)"

# The close session gets the kit's read-only rule too (ADR 0019 §1): it is the third door that
# assembles a `claude -p`, and it does not go through run_phase, so tests/check-dry-run.sh — which
# reads the projected argv of every PHASE — cannot see it. Same three things in one verdict, read
# off the argv of the unset-effort run above (one argument per line): the first argument after the
# --allowedTools value is `Read(/<physical SDD_HOME>/templates/**)`; every further argument of that
# list is a `Read(` rule (never Edit/Write); and no line is `--add-dir`, which would read the kit
# and also let the session WRITE it. SDD_HOME is physical (`cd -P`, as _resolve_self computes it),
# never $ROOT, which is logical. Lines are matched WHOLE, and the scan starts at the `--model` line:
# the prompt rides before it, and a prompt line must not answer for the flags. An argv the stub
# never wrote reads `no-allowedTools`, so a session that was not spent cannot pass.
close_kit_home="$(CDPATH='' cd -P "${SDD%/bin/sdd}" && pwd)"
close_rules_of() { # <argv, one per line> → ok|no-allowedTools|no-rule|not-read-only:<arg>|add-dir
  want="Read(/$close_kit_home/templates/**)" awk '
    { a[NR] = $0 }
    END {
      k = 0; for (i = 1; i <= NR; i++) if (a[i] == "--model") { k = i; break }
      v = "no-allowedTools"
      for (i = k; k && i <= NR; i++) if (a[i] == "--allowedTools") {
        v = (a[i + 2] == ENVIRON["want"]) ? "ok" : "no-rule"
        for (j = i + 2; j <= NR && substr(a[j], 1, 2) != "--"; j++)
          if (index(a[j], "Read(") != 1) v = "not-read-only:" a[j]
        break
      }
      for (i = k; k && i <= NR; i++) if (a[i] == "--add-dir") v = "add-dir"
      print v
    }
  ' <<< "$1"
}
assert_eq "close: the session may read the kit templates, and only read them" \
  "ok" "$(close_rules_of "$CLOSE_ARGV_TEXT")"

# CLOSE_HOME is READ from the fixture's own config, never written twice: a literal here and a
# literal in the heredoc at the top of this file would be two spellings of one fact, and the day
# someone changes the fixture's DEFAULT_BRANCH the assertion below would go on checking the old
# name and pass by agreeing with itself.
CLOSE_HOME="$(sed -n 's/^DEFAULT_BRANCH="\(.*\)"$/\1/p' "$FIX/.sdd/config.sh")"
[ -n "$CLOSE_HOME" ] || { echo "check-gates: could not read DEFAULT_BRANCH from the fixture config" >&2; exit 1; }

# 8c. THE MISSION BRANCH IS NOT WHERE THE NEXT MISSION STARTS. `sdd close` is post-merge: the work
#     is in the default branch and the mission branch is spent. Leaving the session standing on it
#     is how the next thing typed lands on a ref nobody will merge again — measured on the
#     lighthouse_project close of 2026-09-22, which ended on `LH-1_amep-backend-0-1-0` with the
#     merge already in `develop`.
#
#     Asserted on the CHEAPEST verified arm (`done`, regime 8), because the return belongs to the
#     verdict and not to the session: an issue already Done spends nothing and still has to land
#     the human back home. Regime 8d covers the arm that does spend one, so the two exits cannot
#     drift apart — a fix applied to only one of them is exactly what this pair refuses.
#     The fixture tree is committed first, because THE REAL ONE IS CLEAN HERE: `sdd install`
#     guarantees `.sdd/logs/` is gitignored in every repo, so the logs this command writes are
#     invisible to git and a post-merge tree has nothing pending. A fixture left dirty would send
#     every one of these regimes down the dirty arm and prove only that arm, twice.
git -C "$FIX" add -A >/dev/null 2>&1
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q -m "fixture: clean tree before the close" >/dev/null 2>&1 || true
git -C "$FIX" checkout -q -b LH-9_fixture-branch
close_run "done" 0
assert_eq "close: a verified close leaves the tree back on the default branch, and says so" \
  "rc:0 branch:$CLOSE_HOME said:1" \
  "rc:$CLOSE_RC_OUT branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) said:$(has "$CLOSE_OUT" "$CLOSE_HOME")"

# 8d. The same, on the arm that spends a session. Two exits, one behaviour.
git -C "$FIX" add -A >/dev/null 2>&1
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q -m "fixture: clean again" >/dev/null 2>&1 || true
git -C "$FIX" checkout -q -b LH-10_fixture-branch
close_run "notdone done" 0
assert_eq "close: the arm that spends a session comes home too" \
  "rc:0 branch:$CLOSE_HOME" \
  "rc:$CLOSE_RC_OUT branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD)"

# 8e. A DIRTY TREE IS NOT A REASON TO MOVE HEAD. The close already succeeded; throwing away
#     uncommitted work for branch hygiene is the worse trade, and `ensure_mission_branch` argues
#     the same thing one screen up in bin/sdd ("guessing on top of a tree git already refused is
#     how a working tree gets destroyed"). So: stay, warn, and NAME the branch you stayed on —
#     a silent non-move reads exactly like a move that worked.
git -C "$FIX" add -A >/dev/null 2>&1
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q -m "fixture: clean before the dirty case" >/dev/null 2>&1 || true
git -C "$FIX" checkout -q -b LH-11_dirty-branch
printf 'uncommitted work\n' > "$FIX/human-draft.txt"
close_run "done" 0
assert_eq "close: with a dirty tree it stays put, warns, and does not destroy the work" \
  "rc:0 branch:LH-11_dirty-branch kept:1 warned:1" \
  "rc:$CLOSE_RC_OUT branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) kept:$([ -e "$FIX/human-draft.txt" ] && printf 1 || printf 0) warned:$(has "$CLOSE_OUT" 'uncommitted')"
rm -f "$FIX/human-draft.txt"
git -C "$FIX" checkout -q "$CLOSE_HOME"

# 8f/8g/8h. HOME WITH THE MERGE IN IT. Coming back to the default branch left it where the session
# found it — BEHIND the PR that was just merged: in SQ-145 the local `develop` stayed behind, in
# SQ-146 the close session ran `git pull` on its own, and the next mission was cut from a stale base
# either way (finding 7 of the judge's window). Now the close fetches and fast-forwards, and never
# forces. A LOCAL bare remote and a peer clone that pushes stand in for GitHub; 8c/8d/8e above ran
# with no remote at all, and they are the control for "no upstream".
close_fixture_git() {
  local operation="$1" rc=0
  shift
  git "$@" || rc=$?
  if [ "$rc" -ne 0 ]; then
    printf 'check-gates: close fixture: %s failed\n' "$operation" >&2
  fi
  return "$rc"
}

peer_merges() {  # peer_merges <message> — the remote default branch moves one commit
  close_fixture_git 'peer commit' -C "$CLOSE_REMOTE_DIR/peer" \
    -c user.email=peer@example.com -c user.name=peer commit -q --allow-empty -m "$1" || return
  close_fixture_git 'peer push' -C "$CLOSE_REMOTE_DIR/peer" push -q origin "$CLOSE_HOME"
}
peer_tip() { git -C "$CLOSE_REMOTE_DIR/peer" rev-parse HEAD; }

close_first_remote_merge() {
  close_fixture_git init init -q --bare "$CLOSE_REMOTE_DIR/origin.git" || return
  close_fixture_git 'remote add' -C "$FIX" remote add origin "$CLOSE_REMOTE_DIR/origin.git" || return
  close_fixture_git push -C "$FIX" push -q -u origin "$CLOSE_HOME" || return
  close_fixture_git clone clone -q -b "$CLOSE_HOME" "$CLOSE_REMOTE_DIR/origin.git" "$CLOSE_REMOTE_DIR/peer" || return
  close_fixture_git checkout -C "$FIX" checkout -q -b LH-12_ff-branch || return
  peer_merges "the PR is merged on the remote" || return
  close_run "done" 0
}

# Run the same preparation as the fast-forward case with real Git failures.
# The close stub leaves a marker if preparation ever reaches the measurement.
probe_close_fixture_failure() (
  export LC_ALL=C
  FIX="$SDD_STATE_FIX/close-$1/source"
  CLOSE_REMOTE_DIR="$SDD_STATE_FIX/close-$1/remote"
  mkdir -p "$CLOSE_REMOTE_DIR" &&
    git init -q -b "$CLOSE_HOME" "$FIX" &&
    git -C "$FIX" -c user.email=fixture@example.com -c user.name=fixture \
      commit -q --allow-empty -m seed || return 1
  if [ "$1" = push ]; then
    CLOSE_HOME="${CLOSE_HOME}-missing"
  else
    mkdir "$CLOSE_REMOTE_DIR/peer" &&
      touch "$CLOSE_REMOTE_DIR/peer/occupied" || return 1
  fi
  close_run() { printf 'close invoked\n'; }
  close_first_remote_merge
)

assert_close_fixture_failure() {
  local operation="$1" git_error="$2" out failed=0
  out="$(probe_close_fixture_failure "$operation" 2>&1)" || failed=1
  assert_eq "close fixture reports $operation failure before running close" \
    "failed:1 operation:1 git:1 close:0" \
    "failed:$failed operation:$(has "$out" "^check-gates: close fixture: $operation failed$") git:$(has "$out" "$git_error") close:$(has "$out" '^close invoked$')"
}

assert_close_fixture_failure push '^error: src refspec .* does not match any$'
assert_close_fixture_failure clone '^fatal: destination path .* already exists and is not an empty directory\.$'

CLOSE_REMOTE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/sdd-close-remote-XXXXXX")" || exit 1
close_first_remote_merge || exit 1
assert_eq "close: fast-forwards the default branch to its upstream" \
  "rc:0 branch:$CLOSE_HOME tip:remote said:1" \
  "rc:$CLOSE_RC_OUT branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) tip:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$(peer_tip)" ] && echo remote || echo stale) said:$(has "$CLOSE_OUT" 'fast-forwarded')"

# Diverged: a local commit the remote never saw, then the remote moves. Nothing is forced — the
# local sha stays exactly where it was — and the human is told.
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q --allow-empty -m "local only"
CLOSE_LOCAL_SHA="$(git -C "$FIX" rev-parse "$CLOSE_HOME")"
git -C "$FIX" checkout -q -b LH-13_diverged-branch
peer_merges "the remote moves on" || exit 1
close_run "done" 0
assert_eq "close: a diverged default branch is warned, never forced" \
  "rc:0 branch:$CLOSE_HOME sha:kept warned:1" \
  "rc:$CLOSE_RC_OUT branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) sha:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$CLOSE_LOCAL_SHA" ] && echo kept || echo moved) warned:$(has "$CLOSE_OUT" 'diverged')"
git -C "$FIX" reset -q --hard "origin/$CLOSE_HOME"

# Already on the default branch, behind: the old early return skipped everything, and this is the
# case where the session had nowhere to come back from and still owes the merge.
peer_merges "another merge while the session stood on the base" || exit 1
close_run "done" 0
assert_eq "close: already on the default branch it still fast-forwards" \
  "rc:0 tip:remote said:1" \
  "rc:$CLOSE_RC_OUT tip:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$(peer_tip)" ] && echo remote || echo stale) said:$(has "$CLOSE_OUT" 'fast-forwarded')"

# 8i/8j/8k/8l. The four ways home stays where it is, each one SAID (codereview of 2026-09-28: the
# three regimes above were the only ones measured). Every one starts with the remote a merge ahead,
# so a runner that forgot the refusal and moved anyway reads `sha:moved`.
# 8i. Dirty ON the default branch: the early return used to skip it; now it must not fast-forward
#     under uncommitted work, and says so.
peer_merges "a merge the dirty base must not take" || exit 1
CLOSE_LOCAL_SHA="$(git -C "$FIX" rev-parse "$CLOSE_HOME")"
printf 'uncommitted work on the base\n' > "$FIX/human-draft.txt"
close_run "done" 0
assert_eq "close: dirty on the default branch it does not fast-forward, and says so" \
  "rc:0 sha:kept kept:1 warned:1" \
  "rc:$CLOSE_RC_OUT sha:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$CLOSE_LOCAL_SHA" ] && echo kept || echo moved) kept:$([ -e "$FIX/human-draft.txt" ] && printf 1 || printf 0) warned:$(has "$CLOSE_OUT" 'not fast-forwarding')"
rm -f "$FIX/human-draft.txt"
# 8j. The fetch fails (an origin that is not there): warned, and no fast-forward to a stale ref.
close_fixture_git 'remote set-url' -C "$FIX" remote set-url origin "$CLOSE_REMOTE_DIR/nowhere.git" || exit 1
close_run "done" 0
assert_eq "close: a fetch that fails is warned, and nothing moves" \
  "rc:0 sha:kept warned:1" \
  "rc:$CLOSE_RC_OUT sha:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$CLOSE_LOCAL_SHA" ] && echo kept || echo moved) warned:$(has "$CLOSE_OUT" 'could not fetch')"
close_fixture_git 'remote set-url' -C "$FIX" remote set-url origin "$CLOSE_REMOTE_DIR/origin.git" || exit 1
# 8k. No timeout(1) on PATH: an unbounded fetch could hang the close, so it is SKIPPED and said.
#     PATH is every directory the suite has, as symlinks, minus timeout — the no-curl recipe of
#     check-preflight.sh. The stubs come first because $FIX/.stub leads PATH.
close_notimeout="$SDD_STATE_FIX/close-notimeout-bin"; mkdir -p "$close_notimeout"
IFS=: read -r -a close_path_dirs <<< "$PATH"
for close_d in "${close_path_dirs[@]}"; do
  [ -d "$close_d" ] || continue
  for close_f in "$close_d"/*; do
    close_n="${close_f##*/}"
    [ "$close_n" = timeout ] && continue
    [ -x "$close_f" ] && [ ! -e "$close_notimeout/$close_n" ] && ln -s "$close_f" "$close_notimeout/$close_n"
  done
done
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG" "$CLOSE_JOURNAL"
printf 'done\n' > "$CLOSE_CTL"; printf '0\n' > "$CLOSE_RCFILE"
CLOSE_RC_OUT=0
CLOSE_OUT="$( cd "$FIX" && PATH="$close_notimeout" "$SDD" close "$MISSION" 2>&1 )" || CLOSE_RC_OUT=$?
assert_eq "close: with no timeout(1) the fetch is skipped and said, never run unbounded" \
  "rc:0 sha:kept warned:1" \
  "rc:$CLOSE_RC_OUT sha:$([ "$(git -C "$FIX" rev-parse "$CLOSE_HOME")" = "$CLOSE_LOCAL_SHA" ] && echo kept || echo moved) warned:$(has "$CLOSE_OUT" 'no timeout\(1\) to bound the fetch')"
git -C "$FIX" remote remove origin
# 8l. No upstream at all (`git remote remove` takes the branch's tracking config with it): said as
#     such, and never as a divergence.
close_run "done" 0
assert_eq "close: with no upstream it says so, and never calls it a divergence" \
  "rc:0 said:1 diverged:0" \
  "rc:$CLOSE_RC_OUT said:$(has "$CLOSE_OUT" 'no upstream, nothing to fast-forward') diverged:$(has "$CLOSE_OUT" 'diverged')"

# 9. Control. With JIRA off the command asks nothing of anyone — and the two `:0` terms are the
#    half that matters: a guard that ran acli anyway would still print "nothing to close".
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$FIX/.sdd/config.sh"
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
C9_RC=0
C9_OUT="$( cd "$FIX" && "$SDD" close "$MISSION" 2>&1 )" || C9_RC=$?
assert_eq "close: with JIRA off nothing is asked of anyone — no session, no acli, no verdict" \
  "rc:0 nothing:1 session-spent:0 acli-calls:0" \
  "rc:$C9_RC nothing:$(has "$C9_OUT" 'nothing to close') session-spent:$(spent) acli-calls:$(acli_calls)"

# 9b. WITH JIRA OFF THE CLOSE STILL COMES HOME (#182). The early return sat ABOVE
#     close_return_home, so a JIRA-less repo answered "nothing to close", rc 0, and stayed on the
#     spent mission branch — the return only the JIRA arm reached. Same tree recipe as 8c: committed
#     first, so the clean-tree arm is the one measured. The `:0` terms keep "no acli, no session".
git -C "$FIX" add -A >/dev/null 2>&1
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q -m "fixture: clean before the JIRA-off close" >/dev/null 2>&1 || true
git -C "$FIX" checkout -q -b LH-14_nojira-branch
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
C9B_RC=0
C9B_OUT="$( cd "$FIX" && "$SDD" close "$MISSION" 2>&1 )" || C9B_RC=$?
assert_eq "close: with JIRA off the tree goes back to the default branch" \
  "rc:0 branch:$CLOSE_HOME nothing:1 session-spent:0 acli-calls:0" \
  "rc:$C9B_RC branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) nothing:$(has "$C9B_OUT" 'nothing to close') session-spent:$(spent) acli-calls:$(acli_calls)"

# 9c. ...and the trip home is post-merge there too: a PR that is not MERGED is refused with the
#     JIRA arm's own sentence, and the branch does not move. `gh` answers OPEN for this one regime.
printf 'OPEN\n' > "$FIX/.sdd/logs/close-pr-state"
git -C "$FIX" checkout -q -b LH-15_nojira-open-pr
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
C9C_RC=0
C9C_OUT="$( cd "$FIX" && "$SDD" close "$MISSION" 2>&1 )" || C9C_RC=$?
assert_eq "close: with JIRA off an unmerged PR is still refused" \
  "rc:1 refused:1 branch:LH-15_nojira-open-pr session-spent:0 acli-calls:0" \
  "rc:$C9C_RC refused:$(has "$C9C_OUT" "is 'OPEN', not MERGED") branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) session-spent:$(spent) acli-calls:$(acli_calls)"
git -C "$FIX" checkout -q "$CLOSE_HOME"

# 9d. WITHOUT A pr_url NOTHING WAS CHECKED, SO NOTHING IS CLAIMED (CodeRabbit on PR #196). The merge
#     check above the JIRA fork runs only when 50-pr.md names a PR; with no pr_url it is skipped, and
#     the trip home said "the mission branch is merged and spent" all the same — a merge nobody
#     verified, handed to the human as a fact. The trip still happens (a mission that never reached
#     a PR has a spent branch too); only the sentence changes. DIFFERENTIAL on purpose: 9b's verified
#     close must still carry the claim, or deleting the sentence everywhere would pass. `gh` still
#     answers OPEN from 9c, so rc 0 here also proves it was never asked.
printf -- '---\nfase: PR\n---\n# PR\n' > "$MDIR/50-pr.md"
git -C "$FIX" add -A >/dev/null 2>&1
git -C "$FIX" -c user.email=fix@example.com -c user.name=fixture commit -q -m "fixture: a 50-pr.md with no pr_url" >/dev/null 2>&1 || true
git -C "$FIX" checkout -q -b LH-16_nojira-no-pr-url
rm -f "$CLOSE_MARK" "$CLOSE_ACLI_LOG"
C9D_RC=0
C9D_OUT="$( cd "$FIX" && "$SDD" close "$MISSION" 2>&1 )" || C9D_RC=$?
assert_eq "close: without a pr_url the trip home claims no merge it did not check" \
  "rc:0 branch:$CLOSE_HOME verified-claims:1 unverified-claims:0 unverified-says:1" \
  "rc:$C9D_RC branch:$(git -C "$FIX" rev-parse --abbrev-ref HEAD) verified-claims:$(has "$C9B_OUT" 'merged and spent') unverified-claims:$(has "$C9D_OUT" 'merged and spent') unverified-says:$(has "$C9D_OUT" 'merge was not verified')"
git -C "$FIX" checkout -q "$CLOSE_HOME"

# 9e. The local upstream brings in the findings file and the first fix in a fast-forward. The PR
#     head and the unrelated fix are on separate lines of history, neither merged into the base.
printf 'MERGED\n' > "$FIX/.sdd/logs/close-pr-state"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/7\n---\n# PR\n' > "$MDIR/50-pr.md"
printf 'TODO_FILE="close-findings.md"\n' >> "$FIX/.sdd/config.sh"
git -C "$FIX" add -A && git -C "$FIX" commit -qm "fixture: configure the close listing" || exit 1
CLOSE_START="$(git -C "$FIX" rev-parse HEAD)" || exit 1
CLOSE_TREE="$(git -C "$FIX" rev-parse 'HEAD^{tree}')" || exit 1
CLOSE_SQUASH_FIX="$(git -C "$FIX" commit-tree "$CLOSE_TREE" -p "$CLOSE_START" -m 'fixture: fix on the PR branch')" || exit 1
CLOSE_PR_HEAD="$(git -C "$FIX" commit-tree "$CLOSE_TREE" -p "$CLOSE_SQUASH_FIX" -m 'fixture: merged PR head')" || exit 1
CLOSE_OTHER_FIX="$(git -C "$FIX" commit-tree "$CLOSE_TREE" -p "$CLOSE_START" -m 'fixture: unrelated fix')" || exit 1
printf '%s\n' "$CLOSE_PR_HEAD" > "$FIX/.sdd/logs/close-pr-head"
git -C "$FIX" checkout -qb close-resolved-base &&
  git -C "$FIX" commit -q --allow-empty -m 'fixture: fix on the upstream base' || exit 1
CLOSE_BASE_FIX="$(git -C "$FIX" rev-parse HEAD)" || exit 1
cat > "$FIX/close-findings.md" <<EOF
# Findings
## Open
<!-- sdd:open -->
- [ ] **Base finding** — RESOLVED by $CLOSE_BASE_FIX
- [ ] **Squash finding** — RESOLVED by $CLOSE_SQUASH_FIX
- [ ] **Partial finding** — RESOLVED by $CLOSE_BASE_FIX and RESOLVED by $CLOSE_OTHER_FIX
- [ ] **Unresolved finding**
- [ ] **Quoted resolution example** — \`RESOLVED by $CLOSE_BASE_FIX as an example\`
## Decided
<!-- sdd:decided -->
EOF
CLOSE_SUM="$(md5sum "$FIX/close-findings.md")" || exit 1
# The open-PR lines only arrive with the fast-forward. The handoff is tracked too but historical.
printf '%s\n' 'Roadmap: PR #7 aberto' 'Other PR: PR #70 aberto' 'Similar word: PR #7 opened' > "$FIX/docs/roadmap.md"
printf '%s\n' 'Log: PR #7 open' > "$FIX/KAIZEN_LOG.md"
printf '%s\n' 'Handoff history: PR #7 aberto' > "$MDIR/close-pr-history.md"
git -C "$FIX" add close-findings.md docs/roadmap.md KAIZEN_LOG.md "$MDIR/close-pr-history.md" &&
  git -C "$FIX" commit -qm "fixture: backlog and PR references on the upstream base" &&
  git -C "$FIX" checkout -q "$CLOSE_HOME" &&
  git -C "$FIX" branch -q --set-upstream-to=close-resolved-base "$CLOSE_HOME" || exit 1
close_run "done" 0
CLOSE_NO_JIRA_OUT="$CLOSE_OUT"
CLOSE_BASE_ROW="close-findings.md:4  Base finding  ($CLOSE_BASE_FIX: in $CLOSE_HOME)"
CLOSE_SQUASH_ROW="close-findings.md:5  Squash finding  ($CLOSE_SQUASH_FIX: in the head of the merged PR)"
assert_eq "sdd close lists the open item whose RESOLVED by hash is an ancestor of the base, with file, line, title and proof" \
  "rc:0 ff:1 header:1 proof:1" \
  "rc:$CLOSE_RC_OUT ff:$(has "$CLOSE_OUT" 'fast-forwarded') header:$(grep -Fxc '2 finding(s) in close-findings.md can go — their RESOLVED by is merged:' <<< "$CLOSE_OUT") proof:$(grep -Fxc -- "$CLOSE_BASE_ROW" <<< "$CLOSE_OUT")"
assert_eq "sdd close lists the item whose hash is an ancestor of the head of the mission PR it saw MERGED, the squash case" \
  "1" "$(grep -Fxc -- "$CLOSE_SQUASH_ROW" <<< "$CLOSE_OUT")"
CLOSE_NO_JIRA_SUM="$(md5sum "$FIX/close-findings.md")" || exit 1
assert_eq "sdd close lists the real resolution and omits its quoted example" \
  "rc:0 base:1 example:0 unchanged:1" \
  "rc:$CLOSE_RC_OUT base:$(grep -Fxc -- "$CLOSE_BASE_ROW" <<< "$CLOSE_OUT") example:$(has "$CLOSE_OUT" 'Quoted resolution example') unchanged:$([ "$CLOSE_SUM" = "$CLOSE_NO_JIRA_SUM" ] && echo 1 || echo 0)"

# The base is checked out in a stale primary checkout. Only the remote has the integrated TODO
# and the second mission's PR handoff. The first close must leave both worktrees where they are.
close_checkout_snapshot() {
  local index
  index="$(git -C "$1" rev-parse --path-format=absolute --git-path index)" || return 1
  GIT_OPTIONAL_LOCKS=0 git -C "$1" rev-parse --abbrev-ref HEAD &&
    git -C "$1" rev-parse HEAD &&
    sha256sum "$index" &&
    GIT_OPTIONAL_LOCKS=0 git -C "$1" status --porcelain --untracked-files=all &&
    GIT_OPTIONAL_LOCKS=0 git -C "$1" diff HEAD --binary
}
close_cross_home="$CLOSE_REMOTE_DIR/cross-home"
close_cross_work="$CLOSE_REMOTE_DIR/cross-mission"
close_cross_peer="$CLOSE_REMOTE_DIR/cross-peer"
close_cross_stale="$CLOSE_REMOTE_DIR/cross-stale"
close_cross_remote="fixture/origin"
close_cross_ref="refs/heads/close-cross-base"
close_cross_id="20260102-remote-close"
git clone -qs --no-checkout -b close-resolved-base "$FIX" "$close_cross_home" &&
  git -C "$close_cross_home" checkout -qb "$CLOSE_HOME" "$CLOSE_START" &&
  git -C "$close_cross_home" remote add "$close_cross_remote" "$CLOSE_REMOTE_DIR/origin.git" &&
  git -C "$close_cross_home" config "branch.$CLOSE_HOME.remote" "$close_cross_remote" &&
  git -C "$close_cross_home" config "branch.$CLOSE_HOME.merge" "$close_cross_ref" &&
  git -C "$close_cross_home" worktree add -qb close-cross-mission "$close_cross_work" "$CLOSE_START" &&
  git -C "$close_cross_home" worktree add -q --detach "$close_cross_peer" close-resolved-base || exit 1
close_cross_pr="docs/handoffs/$close_cross_id/50-pr.md"
close_cross_neighbor="docs/handoffs/$close_cross_id-neighbor/50-pr.md"
close_cross_unpublished="docs/handoffs/20260102-remote/50-pr.md"
mkdir -p "$close_cross_peer/${close_cross_neighbor%/*}" &&
  cp "$MDIR/50-pr.md" "$close_cross_peer/$close_cross_neighbor" &&
  cp "$MDIR/10-ticket.md" "$close_cross_peer/${close_cross_neighbor%/*}/10-ticket.md" &&
  git -C "$close_cross_peer" add -- "${close_cross_neighbor%/*}" &&
  git -C "$close_cross_peer" -c user.name=Fixture -c user.email=fixture@example.com commit -qm 'fixture: add the neighboring mission' || exit 1
close_cross_neighbor_tip="$(git -C "$close_cross_peer" rev-parse HEAD)" || exit 1
mkdir -p "$close_cross_peer/${close_cross_pr%/*}" &&
  mkdir -p "$close_cross_peer/${close_cross_unpublished%/*}" &&
  printf -- '---\npr_url: invalid\n---\n' > "$close_cross_peer/$close_cross_unpublished" &&
  printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/8\n---\n' > "$close_cross_peer/$close_cross_pr" &&
  printf -- '---\nissue: FIX-8\n---\n' > "$close_cross_peer/${close_cross_pr%/*}/10-ticket.md" &&
  git -C "$close_cross_peer" add -- "${close_cross_pr%/*}" "$close_cross_unpublished" &&
  git -C "$close_cross_peer" -c user.name=Fixture -c user.email=fixture@example.com commit -qm 'fixture: integrate the remote mission' &&
  git -C "$close_cross_peer" push -q "$CLOSE_REMOTE_DIR/origin.git" "HEAD:$close_cross_ref" || exit 1
close_cross_tip="$(git -C "$close_cross_peer" rev-parse HEAD)" || exit 1
git clone -q --no-checkout -b "${close_cross_ref##*/}" "$CLOSE_REMOTE_DIR/origin.git" "$close_cross_stale" &&
  git -C "$close_cross_stale" checkout -qb "$CLOSE_HOME" "$close_cross_neighbor_tip" &&
  git -C "$close_cross_stale" branch -q --set-upstream-to="origin/${close_cross_ref##*/}" || exit 1
for close_cross_checkout in "$close_cross_home" "$close_cross_work" "$close_cross_stale"; do
  mkdir -p "$close_cross_checkout/.sdd/logs" &&
    printf 'MERGED\n' > "$close_cross_checkout/.sdd/logs/close-pr-state" &&
    printf '%s\n' "$CLOSE_PR_HEAD" > "$close_cross_checkout/.sdd/logs/close-pr-head" || exit 1
done
close_cross_home_before="$(close_checkout_snapshot "$close_cross_home")" || exit 1
close_cross_work_before="$(close_checkout_snapshot "$close_cross_work")" || exit 1
close_cross_want="$CLOSE_BASE_ROW"$'\n'"$CLOSE_SQUASH_ROW"
close_cross_fails="$fails"

close_cross_rc=0
close_cross_out="$(cd "$close_cross_work" && CLOSE_EXPECTED_PR=https://github.com/fixture/repo/pull/7 "$SDD" close "$MISSION" 2>&1)" || close_cross_rc=$?
assert_eq "close lists exactly the two proofs when the base is checked out elsewhere" \
  "rc:0 occupied:1 fetched:$close_cross_tip
$close_cross_want" \
  "rc:$close_cross_rc occupied:$(has "$close_cross_out" 'could not return') fetched:$(git -C "$close_cross_work" rev-parse --verify "refs/remotes/$close_cross_remote/${close_cross_ref##*/}" 2>/dev/null)
$(grep '^close-findings[.]md:' <<< "$close_cross_out")"
assert_eq "close preserves the primary checkout and the mission worktree" \
  "$close_cross_home_before"$'\n'"$close_cross_work_before" \
  "$(close_checkout_snapshot "$close_cross_home")"$'\n'"$(close_checkout_snapshot "$close_cross_work")"

git -C "$close_cross_home" remote set-url "$close_cross_remote" "$CLOSE_REMOTE_DIR/nowhere.git" || exit 1
close_cross_rc=0
close_cross_out="$(cd "$close_cross_work" && "$SDD" close "$MISSION" 2>&1)" || close_cross_rc=$?
assert_eq "close refuses to list cached findings after a failed fetch" "rc:0 fetch:1 rows:0" \
  "rc:$close_cross_rc fetch:$(has "$close_cross_out" 'could not fetch') rows:$(has "$close_cross_out" '^close-findings[.]md:')"
close_cross_rc=0
close_cross_out="$(cd "$close_cross_home" && "$SDD" close "$close_cross_id" 2>&1)" || close_cross_rc=$?
assert_eq "close cannot look up a missing mission from a cached ref" "rc:1 fetch:1 missing:1 rows:0" \
  "rc:$close_cross_rc fetch:$(has "$close_cross_out" 'could not fetch') missing:$(has "$close_cross_out" 'not found') rows:$(has "$close_cross_out" '^close-findings[.]md:')"
git -C "$close_cross_home" remote set-url "$close_cross_remote" "$CLOSE_REMOTE_DIR/origin.git" || exit 1

# The remote still serves the base when the refspec tracks only a different branch.
git -C "$close_cross_home" config "remote.$close_cross_remote.fetch" \
  "+refs/heads/aux:refs/remotes/$close_cross_remote/aux" || exit 1
close_cross_rc=0
close_cross_out="$(cd "$close_cross_work" && CLOSE_EXPECTED_PR=https://github.com/fixture/repo/pull/7 "$SDD" close "$MISSION" 2>&1)" || close_cross_rc=$?
assert_eq "close lists resolved findings with an unmapped upstream across worktrees" \
  "rc:0 occupied:1 base:1
$close_cross_want
$close_cross_home_before
$close_cross_work_before" \
  "rc:$close_cross_rc occupied:$(has "$close_cross_out" 'could not return') base:$(has "$close_cross_out" "reading resolved findings from fetched '$CLOSE_HOME' \(${close_cross_tip:0:12}\)")
$(grep '^close-findings[.]md:' <<< "$close_cross_out")
$(close_checkout_snapshot "$close_cross_home")
$(close_checkout_snapshot "$close_cross_work")"
git -C "$close_cross_home" config "remote.$close_cross_remote.fetch" \
  "+refs/heads/*:refs/remotes/$close_cross_remote/*" || exit 1

close_cross_rc=0
close_cross_out="$(cd "$close_cross_home" && CLOSE_EXPECTED_PR=https://github.com/fixture/repo/pull/8 "$SDD" close "$close_cross_id" 2>&1)" || close_cross_rc=$?
assert_eq "close finds the exact remote mission and fast-forwards the stale primary checkout" \
  "rc:0 tip:$close_cross_tip
$close_cross_want" \
  "rc:$close_cross_rc tip:$(git -C "$close_cross_home" rev-parse HEAD)
$(grep '^close-findings[.]md:' <<< "$close_cross_out")"
if [ "$fails" = "$close_cross_fails" ]; then pass "close reads the fetched base across worktrees"; fi

close_cross_calls="$CLOSE_REMOTE_DIR/close-stale.calls"
close_stale_run() {
  : > "$close_cross_calls"
  close_cross_rc=0
  close_cross_out="$(cd "${2:-$close_cross_stale}" && CLOSE_PR_CALLS="$close_cross_calls" \
    "$SDD" close "$1" 2>&1)" || close_cross_rc=$?
}
close_cross_neighbor_url=https://github.com/fixture/repo/pull/7
close_dated_fails="$fails"
git -C "$close_cross_stale" remote set-url origin "$CLOSE_REMOTE_DIR/nowhere.git" || exit 1
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_cross_stale/.sdd/config.sh"
printf 'done\n' > "$CLOSE_CTL"
: > "$CLOSE_ACLI_LOG"
close_stale_run "$close_cross_id"
assert_eq "close rejects the neighboring mission after a failed exact fetch" \
  "rc:1 fetch:1 unresolved:1 pr: jira:0 tip:$close_cross_neighbor_tip" \
  "rc:$close_cross_rc fetch:$(has "$close_cross_out" 'could not fetch') unresolved:$(has "$close_cross_out" 'remote lookup is inconclusive.*use the full mission name') pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_cross_stale" rev-parse HEAD)"
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$close_cross_stale/.sdd/config.sh"
close_stale_run 'neighbor'
assert_eq "close keeps a unique local slug available when the upstream is unreachable" \
  "rc:0 calls:$close_cross_neighbor_url" "rc:$close_cross_rc calls:$(cat "$close_cross_calls")"
close_stale_run "$close_cross_id-neighbor"
assert_eq "close uses a local exact match when the upstream is unreachable" \
  "rc:0 calls:$close_cross_neighbor_url" "rc:$close_cross_rc calls:$(cat "$close_cross_calls")"
git -C "$close_cross_stale" branch -q --unset-upstream "$CLOSE_HOME" || exit 1
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_cross_stale/.sdd/config.sh"
: > "$CLOSE_ACLI_LOG"
close_stale_run "$close_cross_id-neigh"
assert_eq "close refuses a dated abbreviation when no upstream is configured" \
  "rc:1 full:1 pr: jira:0 tip:$close_cross_neighbor_tip" \
  "rc:$close_cross_rc full:$(has "$close_cross_out" 'use the full mission name') pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_cross_stale" rev-parse HEAD)"
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$close_cross_stale/.sdd/config.sh"
git -C "$close_cross_stale" remote set-url origin "$CLOSE_REMOTE_DIR/origin.git" &&
  git -C "$close_cross_stale" branch -q --set-upstream-to="origin/${close_cross_ref##*/}" || exit 1

CLOSE_EXPECTED_PR=https://github.com/fixture/repo/pull/8 close_stale_run '20260102-remote'
assert_eq "close refuses an exact fetched mission without a usable PR handoff" \
  "rc:1 handoff:1 calls: tip:$close_cross_neighbor_tip" \
  "rc:$close_cross_rc handoff:$(has "$close_cross_out" 'valid pr_url') calls:$(cat "$close_cross_calls") tip:$(git -C "$close_cross_stale" rev-parse HEAD)"

close_lookup_stub="$CLOSE_REMOTE_DIR/lookup-failure"
close_lookup_git="$(command -v git)" || exit 1
mkdir -p "$close_lookup_stub" || exit 1
cat > "$close_lookup_stub/git" <<'STUB'
#!/usr/bin/env bash
if [ "${3:-}" = for-each-ref ] && [ "${@: -1}" = "${CLOSE_LOOKUP_NO_ENUM:-}" ]; then exit 128; fi
if [ "${3:-}" = config ] && [ -n "${CLOSE_LOOKUP_CONFIG:-}" ] &&
   [ "${@: -1}" = "$CLOSE_LOOKUP_KEY" ]; then
  exec "$CLOSE_LOOKUP_GIT" -c "include.path=$CLOSE_LOOKUP_CONFIG" "$@"
fi
if [ "${3:-}" = fetch ] && [ -n "${CLOSE_LOOKUP_FETCHES:-}" ]; then
  printf 'fetch\n' >> "$CLOSE_LOOKUP_FETCHES"
fi
if [ "${3:-}" = ls-tree ] && [[ "${@: -1}" == ":(literal)$CLOSE_LOOKUP_PATH" ]]; then exit 128; fi
exec "$CLOSE_LOOKUP_GIT" "$@"
STUB
chmod +x "$close_lookup_stub/git" || exit 1

close_lookup_config="$CLOSE_REMOTE_DIR/malformed-config"
close_lookup_fetches="$CLOSE_REMOTE_DIR/lookup-fetch.calls"
printf '[branch\n' > "$close_lookup_config"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_cross_stale/.sdd/config.sh"
close_lookup_fails="$fails"
for close_lookup_key in remote merge; do
  : > "$CLOSE_ACLI_LOG"
  : > "$close_lookup_fetches"
  LC_ALL=C PATH="$close_lookup_stub:$PATH" CLOSE_LOOKUP_GIT="$close_lookup_git" \
    CLOSE_LOOKUP_CONFIG="$close_lookup_config" CLOSE_LOOKUP_FETCHES="$close_lookup_fetches" \
    CLOSE_LOOKUP_KEY="branch.$CLOSE_HOME.$close_lookup_key" close_stale_run "$close_cross_id"
  assert_eq "close stops before fetch and queries when reading the upstream $close_lookup_key fails" \
    "rc:1 config:1 unresolved:1 fetch:0 pr: jira:0 tip:$close_cross_neighbor_tip" \
    "rc:$close_cross_rc config:$(has "$close_cross_out" 'bad config line') unresolved:$(has "$close_cross_out" 'remote lookup is inconclusive') fetch:$(wc -l < "$close_lookup_fetches") pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_cross_stale" rev-parse HEAD)"
done
if [ "$fails" = "$close_lookup_fails" ]; then pass "close rejects an inconclusive upstream configuration lookup"; fi

close_empty_fails="$fails"
for close_empty_variant in remote merge first-merge; do
  close_empty_key="branch.$CLOSE_HOME.${close_empty_variant#first-}"
  close_empty_original="$(git -C "$close_cross_stale" config --get "$close_empty_key")" || exit 1
  git -C "$close_cross_stale" config "$close_empty_key" '' || exit 1
  if [ "$close_empty_variant" = first-merge ]; then
    git -C "$close_cross_stale" config --add "$close_empty_key" "$close_empty_original" || exit 1
  fi
  : > "$CLOSE_ACLI_LOG"
  : > "$close_lookup_fetches"
  PATH="$close_lookup_stub:$PATH" CLOSE_LOOKUP_GIT="$close_lookup_git" \
    CLOSE_LOOKUP_FETCHES="$close_lookup_fetches" close_stale_run "$close_cross_id"
  assert_eq "close stops before fetch and queries with an empty $close_empty_variant" \
    "rc:1 unresolved:1 fetch:0 pr: jira:0 tip:$close_cross_neighbor_tip" \
    "rc:$close_cross_rc unresolved:$(has "$close_cross_out" 'remote lookup is inconclusive') fetch:$(wc -l < "$close_lookup_fetches") pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_cross_stale" rev-parse HEAD)"
  git -C "$close_cross_stale" config --replace-all "$close_empty_key" "$close_empty_original" || exit 1
done
if [ "$fails" = "$close_empty_fails" ]; then pass "close rejects empty configured upstream values"; fi
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$close_cross_stale/.sdd/config.sh"

PATH="$close_lookup_stub:$PATH" CLOSE_LOOKUP_GIT="$close_lookup_git" \
  CLOSE_LOOKUP_PATH="${close_cross_pr%/*}" CLOSE_EXPECTED_PR=https://github.com/fixture/repo/pull/9 \
  close_stale_run "$close_cross_id"
assert_eq "close refuses to use an abbreviation when the fetched tree cannot be inspected" \
  "rc:1 inspect:1 calls: tip:$close_cross_neighbor_tip" \
  "rc:$close_cross_rc inspect:$(has "$close_cross_out" 'could not inspect') calls:$(cat "$close_cross_calls") tip:$(git -C "$close_cross_stale" rev-parse HEAD)"

close_cross_exact_url=https://github.com/fixture/repo/pull/8
close_r6_acli="$CLOSE_REMOTE_DIR/r6-acli"
cat > "$close_r6_acli" <<'STUB'
#!/usr/bin/env bash
[ "$1 $2 $3 $4" = 'jira workitem search --jql' ] || exit 9
printf '%s\n' "$5" >> "$CLOSE_R6_JIRA_CALLS"
case "$5" in
  'key = FIX-8 AND statusCategory = Done') printf '%s\n' '[{"key":"FIX-8"}]' ;;
  'key = SQ-108 AND statusCategory = Done') printf '%s\n' '[{"key":"SQ-108"}]' ;;
  *) exit 9 ;;
esac
STUB
chmod +x "$close_r6_acli" || exit 1

close_selection_fails="$fails"
for close_variant in unmapped missing-local broken-local no-remote no-merge local; do
  close_variant_repo="$CLOSE_REMOTE_DIR/close-$close_variant"
  git clone -q --no-checkout -b "${close_cross_ref##*/}" "$CLOSE_REMOTE_DIR/origin.git" "$close_variant_repo" &&
    git -C "$close_variant_repo" checkout -qb "$CLOSE_HOME" "$close_cross_neighbor_tip" &&
    git -C "$close_variant_repo" branch -q --set-upstream-to="origin/${close_cross_ref##*/}" &&
    git -C "$close_variant_repo" config remote.origin.fetch '+refs/heads/aux:refs/remotes/origin/aux' &&
    git -C "$close_variant_repo" update-index --assume-unchanged .sdd/config.sh &&
    sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_variant_repo/.sdd/config.sh" &&
    mkdir -p "$close_variant_repo/.sdd/logs" &&
    printf 'MERGED\n' > "$close_variant_repo/.sdd/logs/close-pr-state" || exit 1

  close_variant_rc=0 close_variant_pr="$close_cross_exact_url" close_variant_jira=FIX-8
  close_variant_no_enum='' close_variant_full=0
  case "$close_variant" in
    missing-local|broken-local)
      git -C "$close_variant_repo" checkout -qb close-working &&
        git -C "$close_variant_repo" update-ref -d "refs/heads/$CLOSE_HOME" || exit 1
      if [ "$close_variant" = broken-local ]; then
        printf 'invalid ref\n' > "$close_variant_repo/.git/refs/heads/$CLOSE_HOME" || exit 1
        close_variant_rc=1 close_variant_pr='' close_variant_jira='' close_variant_full=1
      else
        close_variant_no_enum="refs/heads/$CLOSE_HOME"
      fi ;;
    no-remote|no-merge)
      git -C "$close_variant_repo" config --unset "branch.$CLOSE_HOME.${close_variant#no-}" || exit 1
      close_variant_rc=1 close_variant_pr='' close_variant_jira='' close_variant_full=1 ;;
    local)
      git -C "$close_variant_repo" config "branch.$CLOSE_HOME.remote" . || exit 1
      close_variant_rc=1 close_variant_pr='' close_variant_jira='' close_variant_full=1 ;;
  esac
  close_variant_query=''
  if [ -n "$close_variant_jira" ]; then close_variant_query="key = $close_variant_jira AND statusCategory = Done"; fi
  close_variant_tip="$close_cross_neighbor_tip"
  if [ "$close_variant" = unmapped ]; then close_variant_tip="$close_cross_tip"; fi
  close_variant_calls="$CLOSE_REMOTE_DIR/close-variant-jira.calls"
  : > "$close_variant_calls"
  PATH="$close_lookup_stub:$PATH" CLOSE_LOOKUP_GIT="$close_lookup_git" \
    CLOSE_LOOKUP_NO_ENUM="$close_variant_no_enum" SDD_ACLI_BIN="$close_r6_acli" \
    CLOSE_R6_JIRA_CALLS="$close_variant_calls" close_stale_run "$close_cross_id" "$close_variant_repo"
  assert_eq "close selects by upstream configuration ($close_variant)" \
    "rc:$close_variant_rc full:$close_variant_full pr:$close_variant_pr jira:$close_variant_query tip:$close_variant_tip" \
    "rc:$close_cross_rc full:$(has "$close_cross_out" 'use the full mission name') pr:$(cat "$close_cross_calls") jira:$(cat "$close_variant_calls") tip:$(git -C "$close_variant_repo" rev-parse HEAD)"
done
if [ "$fails" = "$close_selection_fails" ]; then pass "close distinguishes an unmapped upstream from no upstream"; fi

close_stale_run "/$close_cross_id/"
assert_eq "close resolves the exact fetched mission before local abbreviations" \
  "rc:0 tip:$close_cross_tip calls:$close_cross_exact_url" \
  "rc:$close_cross_rc tip:$(git -C "$close_cross_stale" rev-parse HEAD) calls:$(cat "$close_cross_calls")"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_cross_stale/.sdd/config.sh"
: > "$CLOSE_ACLI_LOG"
close_stale_run "$close_cross_id-neigh"
assert_eq "close refuses a dated abbreviation after confirming exact absence on the base" \
  "rc:1 full:1 pr: jira:0 tip:$close_cross_tip" \
  "rc:$close_cross_rc full:$(has "$close_cross_out" 'use the full mission name') pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_cross_stale" rev-parse HEAD)"
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$close_cross_stale/.sdd/config.sh"
if [ "$fails" = "$close_dated_fails" ]; then pass "close requires the full mission name for a dated name"; fi

close_incomplete_fails="$fails"
close_date="${close_cross_id%%-*}"
close_incomplete_repo="$CLOSE_REMOTE_DIR/close-no-remote"
# Keep the neighboring mission as the only candidate for partial dates in this checkout.
mkdir -p "$close_incomplete_repo/close-handoffs" &&
  cp -r "$close_incomplete_repo/${close_cross_neighbor%/*}" "$close_incomplete_repo/close-handoffs/" &&
  printf 'HANDOFF_DIR=close-handoffs\n' >> "$close_incomplete_repo/.sdd/config.sh" || exit 1
for close_incomplete in "$close_date" "$close_date-" "${close_date:4}" "${close_date:0:1}"; do
  : > "$CLOSE_ACLI_LOG"
  close_stale_run "$close_incomplete" "$close_incomplete_repo"
  assert_eq "close refuses incomplete date input ($close_incomplete)" \
    "rc:1 full:1 pr: jira:0 tip:$close_cross_neighbor_tip" \
    "rc:$close_cross_rc full:$(has "$close_cross_out" 'use the full mission name') pr:$(cat "$close_cross_calls") jira:$(acli_calls) tip:$(git -C "$close_incomplete_repo" rev-parse HEAD)"
done
if [ "$fails" = "$close_incomplete_fails" ]; then pass "close rejects incomplete date-prefixed names before local lookup"; fi

close_stale_run 'remote-close'
assert_eq "close rejects an ambiguous abbreviation before looking up a PR" \
  "rc:1 ambiguous:1 calls:" "rc:$close_cross_rc ambiguous:$(has "$close_cross_out" 'is ambiguous') calls:$(cat "$close_cross_calls")"

# The competing ref contains the same mission with a different PR and is also a valid fast-forward.
close_race_repo="$CLOSE_REMOTE_DIR/close-race"
close_multi_repo="$CLOSE_REMOTE_DIR/close-multiple-merge-refs"
close_race_stub="$CLOSE_REMOTE_DIR/competing-fetch"
close_race_tmp="$CLOSE_REMOTE_DIR/race-tmp"
close_race_calls="$CLOSE_REMOTE_DIR/race-pr.calls"
close_race_fetches="$CLOSE_REMOTE_DIR/race-fetch.calls"
close_race_tracking="refs/remotes/origin/${close_cross_ref##*/}"
mkdir -p "$close_race_stub" "$close_race_tmp" || exit 1
printf -- '---\npr_url: https://github.com/fixture/repo/pull/9\n---\n' > "$close_cross_peer/$close_cross_pr"
git -C "$close_cross_peer" add -- "$close_cross_pr" &&
  git -C "$close_cross_peer" -c user.name=Fixture -c user.email=fixture@example.com commit -qm 'fixture: competitor has another PR' &&
  git -C "$CLOSE_REMOTE_DIR/origin.git" fetch -q "$close_cross_peer" HEAD:refs/heads/close-competitor || exit 1
close_race_other="$(git -C "$close_cross_peer" rev-parse HEAD)" || exit 1
for close_checkout in "$close_race_repo" "$close_multi_repo"; do
  git clone -q --no-checkout -b "${close_cross_ref##*/}" "$CLOSE_REMOTE_DIR/origin.git" "$close_checkout" &&
    git -C "$close_checkout" checkout -qb "$CLOSE_HOME" "$close_cross_neighbor_tip" &&
    git -C "$close_checkout" branch -q --set-upstream-to="origin/${close_cross_ref##*/}" &&
    mkdir -p "$close_checkout/.sdd/logs" &&
    printf 'MERGED\n' > "$close_checkout/.sdd/logs/close-pr-state" &&
    printf '%s\n' "$CLOSE_PR_HEAD" > "$close_checkout/.sdd/logs/close-pr-head" || exit 1
done

git -C "$close_multi_repo" config --add "branch.$CLOSE_HOME.merge" refs/heads/close-competitor || exit 1
close_multi_upstream="$(git -C "$close_multi_repo" rev-parse --symbolic-full-name "$CLOSE_HOME@{upstream}")" || exit 1
close_multi_calls="$CLOSE_REMOTE_DIR/multiple-merge-refs.calls"
: > "$close_multi_calls"
close_multi_rc=0
close_multi_out="$(cd "$close_multi_repo" && CLOSE_PR_CALLS="$close_multi_calls" CLOSE_EXPECTED_PR='' \
  "$SDD" close "$close_cross_id" 2>&1)" || close_multi_rc=$?
assert_eq "close follows the upstream with multiple configured merge refs" \
  "rc:0 upstream:$close_race_tracking pr:$close_cross_exact_url tip:$close_cross_tip ff:1" \
  "rc:$close_multi_rc upstream:$close_multi_upstream pr:$(cat "$close_multi_calls") tip:$(git -C "$close_multi_repo" rev-parse HEAD) ff:$(has "$close_multi_out" 'fast-forwarded')"

# Replace both shared fetch results before close can read the OID.
cat > "$close_race_stub/git" <<'STUB'
#!/usr/bin/env bash
if [ "${3:-}" = fetch ]; then
  "$CLOSE_LOOKUP_GIT" "$@" || exit $?
  "$CLOSE_LOOKUP_GIT" -C "$2" fetch --quiet --no-tags origin \
    "+refs/heads/close-competitor:$CLOSE_RACE_TRACKING" || exit $?
  "$CLOSE_LOOKUP_GIT" -C "$2" rev-parse --verify FETCH_HEAD >> "$CLOSE_RACE_FETCHES"
  exit $?
fi
exec "$CLOSE_LOOKUP_GIT" "$@"
STUB
chmod +x "$close_race_stub/git" || exit 1
: > "$close_race_calls"
: > "$close_race_fetches"
close_race_rc=0
close_race_out="$(cd "$close_race_repo" && PATH="$close_race_stub:$PATH" TMPDIR="$close_race_tmp" \
  CLOSE_LOOKUP_GIT="$close_lookup_git" CLOSE_RACE_TRACKING="$close_race_tracking" \
  CLOSE_RACE_FETCHES="$close_race_fetches" CLOSE_PR_CALLS="$close_race_calls" CLOSE_EXPECTED_PR='' \
  "$SDD" close "$close_cross_id" 2>&1)" || close_race_rc=$?
assert_eq "close uses the base fetched by this invocation with competing fetches" \
  "rc:0 races:$close_race_other tracking:$close_race_other pr:$close_cross_exact_url tip:$close_cross_tip ff:1" \
  "rc:$close_race_rc races:$(cat "$close_race_fetches") tracking:$(git -C "$close_race_repo" rev-parse "$close_race_tracking") pr:$(cat "$close_race_calls") tip:$(git -C "$close_race_repo" rev-parse HEAD) ff:$(has "$close_race_out" 'fast-forwarded')"
assert_eq "close removes its temporary fetch ref and reservation" \
  "refs: files:" \
  "refs:$(git -C "$close_race_repo" for-each-ref --format='%(refname)' refs/sdd/close) files:$(find "$close_race_tmp" -name 'sdd-close-*' -print)"

git -C "$FIX" branch -q --unset-upstream "$CLOSE_HOME" || exit 1
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$FIX/.sdd/config.sh"
git -C "$FIX" add -A && git -C "$FIX" commit -qm "fixture: enable JIRA for the same listing" || exit 1
close_run "done" 0
assert_eq "sdd close lists the resolved items with and without JIRA, and deletes nothing" \
  "rc:0 done:1 session:0 listing:match bytes:kept" \
  "rc:$CLOSE_RC_OUT done:$(has "$CLOSE_OUT" 'already Done') session:$(spent) listing:$(
    if [ "$(grep '^close-findings[.]md:' <<< "$CLOSE_OUT")" = "$CLOSE_BASE_ROW"$'\n'"$CLOSE_SQUASH_ROW" ]; then echo match; else echo differs; fi
  ) bytes:$(
    if [ "$CLOSE_NO_JIRA_SUM" = "$CLOSE_SUM" ] && [ "$(md5sum "$FIX/close-findings.md")" = "$CLOSE_SUM" ]; then echo kept; else echo changed; fi
  )"

CLOSE_STALE_HEADER='2 line(s) still give PR #7 as open:'
CLOSE_STALE_RE='still give PR|^docs/roadmap[.]md:[0-9]+:|^KAIZEN_LOG[.]md:[0-9]+:|Handoff history'
assert_eq "sdd close lists the tracked lines that still give the merged PR as open, outside the handoff directory" \
  "rc:0 header:1 roadmap:1 log:1 excluded:0 jira:1 unchanged:1" \
  "rc:$CLOSE_RC_OUT header:$(grep -Fxc "$CLOSE_STALE_HEADER" <<< "$CLOSE_NO_JIRA_OUT") roadmap:$(grep -Fxc 'docs/roadmap.md:1: Roadmap: PR #7 aberto' <<< "$CLOSE_NO_JIRA_OUT") log:$(grep -Fxc 'KAIZEN_LOG.md:1: Log: PR #7 open' <<< "$CLOSE_NO_JIRA_OUT") excluded:$(has "$CLOSE_NO_JIRA_OUT" 'Other PR|Similar word|Handoff history') jira:$(grep -Fxc "$CLOSE_STALE_HEADER" <<< "$CLOSE_OUT") unchanged:$(git -C "$FIX" diff --quiet HEAD && echo 1 || echo 0)"

printf 'draft\n' > "$FIX/close-draft.txt"
close_run "done" 0
CLOSE_DIRTY_OUT="$CLOSE_OUT"
rm "$FIX/close-draft.txt"
printf '%040d\n' 0 > "$FIX/.sdd/logs/close-pr-head"
close_run "done" 0
CLOSE_MISSING_HEAD_OUT="$CLOSE_OUT"
printf 'OPEN\n' > "$FIX/.sdd/logs/close-pr-state"
close_run "done" 0
CLOSE_OPEN_PR="rc:$CLOSE_RC_OUT list:$(has "$CLOSE_OUT" "$CLOSE_STALE_RE")"
printf 'MERGED\n' > "$FIX/.sdd/logs/close-pr-state"
sed -i 's@/pull/7$@/pull/8@' "$MDIR/50-pr.md"
git -C "$FIX" add "$MDIR/50-pr.md" && git -C "$FIX" commit -qm "fixture: select a merged PR with no stale reference" || exit 1
close_run "done" 0
CLOSE_NO_MATCH="rc:$CLOSE_RC_OUT list:$(has "$CLOSE_OUT" "$CLOSE_STALE_RE")"
sed -i 's@/pull/8$@/pull/7x@' "$MDIR/50-pr.md"
git -C "$FIX" add "$MDIR/50-pr.md" && git -C "$FIX" commit -qm "fixture: use a PR URL without a numeric suffix" || exit 1
close_run "done" 0
CLOSE_BAD_URL="rc:$CLOSE_RC_OUT list:$(has "$CLOSE_OUT" "$CLOSE_STALE_RE")"
printf -- '---\nfase: PR\n---\n# PR\n' > "$MDIR/50-pr.md"
git -C "$FIX" add -A && git -C "$FIX" commit -qm "fixture: close without a verified PR" || exit 1
close_run "done" 0
assert_eq "sdd close lists no item whose hash passes neither proof, and none without RESOLVED by" \
  "rc:0 listed:2 invalid:0 dirty:0 missing-head:1 unverified:1" \
  "rc:$CLOSE_RC_OUT listed:$(grep -c '^close-findings[.]md:' <<< "$CLOSE_NO_JIRA_OUT") invalid:$(has "$CLOSE_NO_JIRA_OUT" 'Partial finding|Unresolved finding') dirty:$(has "$CLOSE_DIRTY_OUT" '^close-findings[.]md:') missing-head:$([ "$(grep '^close-findings[.]md:' <<< "$CLOSE_MISSING_HEAD_OUT")" = "$CLOSE_BASE_ROW" ] && echo 1 || echo 0) unverified:$([ "$(grep '^close-findings[.]md:' <<< "$CLOSE_OUT")" = "$CLOSE_BASE_ROW" ] && echo 1 || echo 0)"
assert_eq "sdd close says nothing about open-PR lines when none is left, or when the merge was not verified" \
  "control:1 dirty:0 open:[rc:1 list:0] no-match:[rc:0 list:0] bad-url:[rc:0 list:0] no-url:[rc:0 list:0]" \
  "control:$(grep -Fxc "$CLOSE_STALE_HEADER" <<< "$CLOSE_MISSING_HEAD_OUT") dirty:$(has "$CLOSE_DIRTY_OUT" "$CLOSE_STALE_RE") open:[$CLOSE_OPEN_PR] no-match:[$CLOSE_NO_MATCH] bad-url:[$CLOSE_BAD_URL] no-url:[rc:$CLOSE_RC_OUT list:$(has "$CLOSE_OUT" "$CLOSE_STALE_RE")]"

# The colliding branches point to a valid proof, but the underlying objects do not.
CLOSE_OTHER_PR_FIX="$(git -C "$FIX" commit-tree "$CLOSE_TREE" -p "$CLOSE_OTHER_FIX" -m 'fixture: second unrelated fix')" || exit 1
CLOSE_REF_BASE="$(git -C "$FIX" rev-parse --short=12 "$CLOSE_OTHER_FIX")" || exit 1
CLOSE_REF_PR="$(git -C "$FIX" rev-parse --short=12 "$CLOSE_OTHER_PR_FIX")" || exit 1
CLOSE_SHORT_BASE="$(git -C "$FIX" rev-parse --short=12 "$CLOSE_BASE_FIX")" || exit 1
CLOSE_SHORT_PR="$(git -C "$FIX" rev-parse --short=12 "$CLOSE_SQUASH_FIX")" || exit 1
git -C "$FIX" branch "$CLOSE_REF_BASE" "$CLOSE_BASE_FIX" &&
  git -C "$FIX" branch "$CLOSE_REF_PR" "$CLOSE_PR_HEAD" &&
  git -C "$FIX" branch 000000000000 "$CLOSE_BASE_FIX" &&
  git -C "$FIX" tag -a close-proof-tag "$CLOSE_BASE_FIX" -m 'fixture: tag is not a commit id' || exit 1
CLOSE_TAG="$(git -C "$FIX" rev-parse --short=12 refs/tags/close-proof-tag)" || exit 1
printf '%s\n' "$CLOSE_PR_HEAD" > "$FIX/.sdd/logs/close-pr-head"
printf -- '---\nfase: PR\npr_url: https://github.com/fixture/repo/pull/7\n---\n# PR\n' > "$MDIR/50-pr.md"
cat > "$FIX/close-findings.md" <<EOF
# Findings
## Open
<!-- sdd:open -->
- [ ] **Short base proof** — RESOLVED by $CLOSE_SHORT_BASE
- [ ] **Short squash proof** — RESOLVED by $CLOSE_SHORT_PR
- [ ] **Malformed finding** — RESOLVED by $CLOSE_SHORT_BASE and RESOLVED by ${CLOSE_SHORT_PR}x
- [ ] **Base ref collision** — RESOLVED by $CLOSE_REF_BASE
- [ ] **PR ref collision** — RESOLVED by $CLOSE_REF_PR
- [ ] **Ref only** — RESOLVED by 000000000000
- [ ] **Tag object** — RESOLVED by $CLOSE_TAG
## Decided
<!-- sdd:decided -->
EOF
git -C "$FIX" add close-findings.md "$MDIR/50-pr.md" &&
  git -C "$FIX" commit -qm "fixture: separate abbreviated object ids from refs" || exit 1
close_run "done" 0
assert_eq "sdd close omits a finding with any malformed resolution token" \
  "rc:0 control:1 malformed:0" \
  "rc:$CLOSE_RC_OUT control:$(has "$CLOSE_OUT" 'Short base proof') malformed:$(has "$CLOSE_OUT" 'Malformed finding')"
assert_eq "sdd close does not use a ref as proof for an abbreviated resolution hash" \
  "rc:0 base:1 squash:1 collisions:0 ref-only:0 tag:0" \
  "rc:$CLOSE_RC_OUT base:$(grep -Fxc "close-findings.md:4  Short base proof  ($CLOSE_SHORT_BASE: in $CLOSE_HOME)" <<< "$CLOSE_OUT") squash:$(grep -Fxc "close-findings.md:5  Short squash proof  ($CLOSE_SHORT_PR: in the head of the merged PR)" <<< "$CLOSE_OUT") collisions:$(has "$CLOSE_OUT" 'Base ref collision|PR ref collision') ref-only:$(has "$CLOSE_OUT" 'Ref only') tag:$(has "$CLOSE_OUT" 'Tag object')"
git -C "$FIX" branch -q -D "$CLOSE_REF_BASE" "$CLOSE_REF_PR" 000000000000 &&
  git -C "$FIX" tag -d close-proof-tag >/dev/null || exit 1
printf -- '---\nfase: PR\n---\n# PR\n' > "$MDIR/50-pr.md"

# Reuse the base proof without a PR or JIRA. Only the paragraph boundary separates
# the two uses of the same hash, and the real close must leave the file untouched.
sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$FIX/.sdd/config.sh"
CLOSE_FIXTURE_DATE="$(date '+%Y-%m-%d %H:%M')" || exit 1
CLOSE_FIXTURE_DATE="${CLOSE_FIXTURE_DATE%% *}"
cat > "$FIX/close-findings.md" <<EOF
# Findings
## Open
<!-- sdd:open -->
- [ ] **Plain proof** — \`.sdd/config.sh:1\` (\`DEFAULT_BRANCH\`) — RESOLVED by $CLOSE_SHORT_BASE
  — found by \`sdd-reviewer\` ($CLOSE_FIXTURE_DATE)
- [ ] **Example in another paragraph** — \`.sdd/config.sh:1\` (\`DEFAULT_BRANCH\`) — stray backtick \`

  \`RESOLVED by $CLOSE_SHORT_BASE as an example\` is not a record.
  — found by \`sdd-reviewer\` ($CLOSE_FIXTURE_DATE)
- [ ] **Proof in another paragraph** — \`.sdd/config.sh:1\` (\`DEFAULT_BRANCH\`) — stray backtick \`

  RESOLVED by $CLOSE_SHORT_BASE — another stray backtick \`

  — found by \`sdd-reviewer\` ($CLOSE_FIXTURE_DATE)
## Decided
<!-- sdd:decided -->
EOF
cp "$FIX/close-findings.md" "$SDD_STATE_FIX/close-paragraph-backlog" || exit 1
git -C "$FIX" add close-findings.md "$MDIR/50-pr.md" .sdd/config.sh &&
  git -C "$FIX" commit -qm "fixture: separate TODO paragraphs for the base proof" || exit 1
close_run "done" 0
assert_eq "sdd close distinguishes example and proof in separate TODO paragraphs" \
  "rc:0 unchanged:1
close-findings.md:4  Plain proof  ($CLOSE_SHORT_BASE: in $CLOSE_HOME)
close-findings.md:10  Proof in another paragraph  ($CLOSE_SHORT_BASE: in $CLOSE_HOME)" \
  "rc:$CLOSE_RC_OUT unchanged:$(if cmp -s "$FIX/close-findings.md" "$SDD_STATE_FIX/close-paragraph-backlog"; then echo 1; else echo 0; fi)
$(grep '^close-findings[.]md:' <<< "$CLOSE_OUT")"

# Stretch one boundary inside the last finding without changing any proof line number.
awk '{ print } /^- \[ \] \*\*Proof in another paragraph\*\*/ {
  for (i = 1; i < 1000000; i++) print ""
}' "$SDD_STATE_FIX/close-paragraph-backlog" > "$SDD_STATE_FIX/close-long-gap" || exit 1
cp "$SDD_STATE_FIX/close-long-gap" "$FIX/close-findings.md" &&
  git -C "$FIX" add close-findings.md &&
  git -C "$FIX" commit -qm "fixture: stretch one TODO paragraph boundary" || exit 1
CLOSE_GAP_ADDED=$(( $(wc -l < "$SDD_STATE_FIX/close-long-gap") - $(wc -l < "$SDD_STATE_FIX/close-paragraph-backlog") ))
CLOSE_LONG_RC=0
CLOSE_LONG_OUT="$(cd "$FIX" && timeout -k 2s 10s "$SDD" close "$MISSION" 2>&1)" || CLOSE_LONG_RC=$?
assert_eq "sdd close lists the same proof after consecutive blank TODO lines" \
  "rc:0 added:999999 unchanged:1
$(grep '^close-findings[.]md:' <<< "$CLOSE_OUT")" \
  "rc:$CLOSE_LONG_RC added:$CLOSE_GAP_ADDED unchanged:$(if cmp -s "$FIX/close-findings.md" "$SDD_STATE_FIX/close-long-gap"; then echo 1; else echo 0; fi)
$(grep '^close-findings[.]md:' <<< "$CLOSE_LONG_OUT")"

sed -i '/^TODO_FILE="close-findings.md"$/d; s/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' "$FIX/.sdd/config.sh"
git -C "$FIX" rm -q close-findings.md docs/roadmap.md KAIZEN_LOG.md "$MDIR/close-pr-history.md" && git -C "$FIX" add -A &&
  git -C "$FIX" commit -qm "fixture: put the close listing inputs back" || exit 1

# The fixture goes back the way it was found. "This block runs last" was the previous version's
# only defence, and it is not one a sensor can hold: a future author appending below would inherit
# a `gh` that answers MERGED to everything and a `claude` that returns success without doing
# anything, and would never see why their new assertion passed. Restoring costs four lines.
rm -f "$MDIR/10-ticket.md" "$MDIR/50-pr.md" "$FIX/.stub/gh" "$FIX/.stub/acli" "$CLOSE_JOURNAL" "$CLOSE_ARGV" "$CLOSE_ARGV.env"
write_claude_stub

echo "== sdd status --no-gates =="
# The cheap answer to "where am I". `sdd status` derives the phase, and deriving the phase IS the
# gate loop — `current_phase()` runs every gate, and a gate runs TEST_CMD and E2E_CMD. Measured
# on 2026-09-16 in a real target: two waits of 120 s apiece, spent to be told which phase the
# mission was in. The flag is ADDITIVE and says so: it does not pretend to measure what it does
# not measure, and it never prints a next phase.
#
# THE PROPERTY IS AN ARTIFACT, NOT A CLOCK. The plan for this increment asked for `< 1 s`, and a
# wall-clock threshold here would be vacuous in both directions: this fixture runs `TEST_CMD="true"`
# and an empty E2E_CMD, so BOTH halves answer in well under a second and the assertion would pass
# with the flag doing nothing at all. A TEST_CMD that leaves a mark behind is the same question
# asked of the disk — it goes red the moment --no-gates runs one gate, and it cannot be satisfied
# by a fast machine.
NO_GATES_MARK="$SDD_STATE_FIX/test-cmd-calls"
: > "$NO_GATES_MARK"
# An explicit branch, never `grep -c . f || echo 0`: on an EXISTING but empty file `grep -c`
# prints "0" AND exits 1 (no match), so the fallback fires too and the helper answers "0\n0" —
# a two-line value that turns every assertion built on it into a multi-line string whose failure
# report shows only its first line. Same reason check-autonomy.sh's `nrows` is written this way.
test_cmd_calls() { [ -s "$NO_GATES_MARK" ] || { echo 0; return; }; grep -c . "$NO_GATES_MARK"; }
sed -i "s|^TEST_CMD=\"true\"|TEST_CMD=\"echo call >> $NO_GATES_MARK\"|" .sdd/config.sh

: > "$NO_GATES_MARK"
NG_OUT="$( "$SDD" status "$MISSION" --no-gates 2>&1 )"; NG_RC=$?
NG_CALLS="$(test_cmd_calls)"

: > "$NO_GATES_MARK"
FULL_OUT="$( "$SDD" status "$MISSION" 2>&1 )"; FULL_RC=$?
FULL_CALLS="$(test_cmd_calls)"

sed -i "s|^TEST_CMD=.*|TEST_CMD=\"true\"|" .sdd/config.sh

# ⭐ DIFFERENTIAL, and the two halves are what make it mean anything. The flag half must run the
# suite ZERO times and name no next phase; the plain half must still do both, or the assertion
# would also pass on a `sdd status` that silently stopped deriving for everyone.
assert_eq "--no-gates runs no gate and names no next phase, where plain status still does both" \
  "rc:0 calls:0 next:0 · rc:0 calls:1 next:1" \
  "rc:$NG_RC calls:$NG_CALLS next:$(has "$NG_OUT" 'next phase') · rc:$FULL_RC calls:$FULL_CALLS next:$(has "$FULL_OUT" 'next phase')"

# What it does answer has to be worth the call, or the flag is just a faster way of learning
# nothing: the mission's own name, the increments off the checkpoint (through `checkpoint_rows`,
# the one reader — a second one would be the second definition this repo refuses), and a line
# saying in so many words that no phase was derived, so the absence of `next phase` above reads
# as a declaration rather than as a hole.
assert_eq "--no-gates still answers the mission, its increments and why there is no verdict" \
  "mission:1 increment:1 disclaimer:1" \
  "mission:$(has "$NG_OUT" "$MISSION") increment:$(has "$NG_OUT" 'increments:') disclaimer:$(has "$NG_OUT" 'no gate was evaluated')"

# An unknown option is refused rather than swallowed as a mission name — the shape `cmd_run`
# already keeps. Without the loop below, `sdd status --no-gate` (a typo) would be resolved as a
# MISSION and answer about the wrong thing, or about nothing, with rc 0.
NG_TYPO_RC=0
"$SDD" status "$MISSION" --no-gate >/dev/null 2>&1 || NG_TYPO_RC=$?
assert_eq "a misspelt status option is refused, never read as a mission name" "1" \
  "$( [ "$NG_TYPO_RC" -ne 0 ] && echo 1 || echo 0 )"

# Item I of TODO.md: the full page says it is about to run the suite. Measured in ui24_agent, 1 min
# 57 s of silence after the TICKET line, and a `timeout 60` read the wait as a hang. A mission of
# its own, one `done` row on HEAD, so gate_EXEC reaches TEST_CMD; the TEST_CMD reads the status
# output AS IT RUNS, so a line printed after the suite (or never) leaves the mark at 0 — order is
# asked of the disk, not of the clock. Then the same mission with the row `pending`: the gate
# returns before the suite and the line must not appear. `sdd why` runs the same gate and must stay
# quiet: the line belongs to the status page. And a mission that does not exist is told about the
# read that runs no gate.
AN="20260106-status-announce"
AN_DIR="$FIX/docs/handoffs/$AN"
AN_OUT="$SDD_STATE_FIX/announce-out"
AN_MARK="$SDD_STATE_FIX/announce-mark"
mkdir -p "$AN_DIR"
printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n|---|---|---|---|---|\n| I1 | slice one | `true` → 0 | done | %s |\n' \
  "$(git rev-parse --short HEAD)" > "$AN_DIR/checkpoint.md"
: > "$AN_MARK"
sed -i "s|^TEST_CMD=\"true\"|TEST_CMD=\"grep -c 'running TEST_CMD' $AN_OUT >> $AN_MARK; true\"|" .sdd/config.sh
"$SDD" status "$AN" > "$AN_OUT" 2>&1 || true
AN_SEEN="$(head -1 "$AN_MARK")"
AN_LINE="$(grep -n 'running TEST_CMD (grep -c' "$AN_OUT" | head -1 | cut -d: -f1)"
AN_EXEC="$(grep -nE 'EXEC {4}' "$AN_OUT" | head -1 | cut -d: -f1)"
AN_NAMED="$(grep -c "running TEST_CMD (grep -c 'running TEST_CMD' .*) for the EXEC gate" "$AN_OUT")" || true
AN_WHY="$("$SDD" why "$AN" EXEC 2>&1)" || true
sed -i "s|^TEST_CMD=.*|TEST_CMD=\"true\"|" .sdd/config.sh
sed -i 's/| done | [0-9a-f]* |$/| pending | — |/' "$AN_DIR/checkpoint.md"
AN_PENDING="$("$SDD" status "$AN" 2>&1)" || true
AN_MISSING="$("$SDD" status 20260107-no-such-mission 2>&1)" || true
rm -rf "$AN_DIR" "$FIX/.sdd/logs/$AN"
if [ "${AN_SEEN:-0}" -ge 1 ] && [ -n "$AN_LINE" ] && [ -n "$AN_EXEC" ] && [ "$AN_LINE" -lt "$AN_EXEC" ] \
   && [ "${AN_NAMED:-0}" -ge 1 ] && ! grep -q 'running TEST_CMD' <<< "$AN_WHY" \
   && ! grep -q 'running TEST_CMD' <<< "$AN_PENDING" && grep -qE 'EXEC {4}' <<< "$AN_PENDING" \
   && grep -qF "not found in docs/handoffs/" <<< "$AN_MISSING" && grep -qF -- "--no-gates" <<< "$AN_MISSING"; then
  pass "sdd status names the TEST_CMD before the gate that runs it, and a missing mission is told about --no-gates"
else
  fail "sdd status names the TEST_CMD before the gate that runs it, and a missing mission is told about --no-gates" \
       "the line seen by the suite itself, above the EXEC row, naming the command; none in sdd why or with a pending row; --no-gates in the not-found message" \
       "seen by the suite: ${AN_SEEN:-<none>}; line ${AN_LINE:-<none>} vs EXEC row ${AN_EXEC:-<none>}; named: ${AN_NAMED:-0}; in why: $(grep -c 'running TEST_CMD' <<< "$AN_WHY"); with pending: $(grep -c 'running TEST_CMD' <<< "$AN_PENDING"); missing: $(tail -1 <<< "$AN_MISSING")"
fi

# Item H of TODO.md, first half: the leftovers of a session that died with the runner. The journal
# line of a session is written when it ENDS, so a host that froze left pipeline.log at `PHASE` and a
# `<PHASE>-<stamp>-<sid8>.stream.jsonl` that no line cites (dotp-remake, session 7e4567fd, 10 entries
# uncommitted); and the next `sdd run` opened a session over that tree with no word. A repository of
# its own, because the fixture above is never clean (.stub/ is untracked) and the control needs a
# clean tree: one stream no journal line closed, one a line closed by its `log=` file name, and one
# modified tracked file. Both faces have to name the first, never the second, and the dirty path; the
# clean control prints neither header. Then the face that runs without the lock, while a live owner
# holds the checkout (a full status blocked in its own TEST_CMD): the newest stream is in course.
LM="20260108-status-leftovers"
LO="$SDD_STATE_FIX/leftovers"
LO_LOGS="$LO/.sdd/logs/$LM"
mkdir -p "$LO/.sdd" "$LO/docs/handoffs/$LM"
( cd "$LO" && git init -q -b main && git config user.email "fixture@example.com" && git config user.name "Fixture" )
printf '%s\n' 'PROJECT_NAME="leftovers"' 'DEFAULT_BRANCH="main"' 'TEST_CMD="true"' 'E2E_CMD=""' \
  'HANDOFF_DIR="docs/handoffs"' 'QA_DOCS_PATH="docs/qa"' 'JIRA_ENABLED=false' > "$LO/.sdd/config.sh"
printf '.sdd/logs/\n' > "$LO/.gitignore"
printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n|---|---|---|---|---|\n| I1 | slice one | `true` → 0 | pending | — |\n' \
  > "$LO/docs/handoffs/$LM/checkpoint.md"
echo content > "$LO/tracked.txt"
( cd "$LO" && git add -A && git commit -qm init )
LO_FULL0="$( cd "$LO" && "$SDD" status "$LM" 2>&1 )" || true
LO_NG0="$( cd "$LO" && "$SDD" status "$LM" --no-gates 2>&1 )" || true
mkdir -p "$LO_LOGS"
: > "$LO_LOGS/EXEC-20260108-100000-aaaa1111.stream.jsonl"
: > "$LO_LOGS/EXEC-20260108-090000-bbbb2222.stream.jsonl"
printf '%s  EXEC  agent=sdd-executor  session=bbbb2222  rc=0  log=%s\n' "2026-01-08T09:10:00+00:00" \
  "$LO_LOGS/EXEC-20260108-090000-bbbb2222.json" > "$LO_LOGS/pipeline.log"
echo changed >> "$LO/tracked.txt"
LO_FULL="$( cd "$LO" && "$SDD" status "$LM" 2>&1 )" || true
LO_NG="$( cd "$LO" && "$SDD" status "$LM" --no-gates 2>&1 )" || true
lo_terms() {
  printf 'orphan:%s%s closed:%s dirty:%s%s next:%s' \
    "$(has "$1" '^  leftovers of a session that never closed:$')" "$(has "$1" '^    EXEC-20260108-100000-aaaa1111\.stream\.jsonl$')" \
    "$(has "$1" '^    EXEC-20260108-090000-bbbb2222\.stream\.jsonl')" "$(has "$1" '^  uncommitted paths:$')" "$(has "$1" '^     M tracked\.txt$')" \
    "$(has "$1" "the next 'sdd run' opens its session over this tree")"
}
assert_eq "sdd status names a stream no journal line closed and the paths left dirty, on both faces" \
  "full orphan:11 closed:0 dirty:11 next:1 · no-gates orphan:11 closed:0 dirty:11 next:1 · clean orphan:00 closed:0 dirty:00 next:0 / orphan:00 closed:0 dirty:00 next:0" \
  "full $(lo_terms "$LO_FULL") · no-gates $(lo_terms "$LO_NG") · clean $(lo_terms "$LO_FULL0") / $(lo_terms "$LO_NG0")"
# The live owner. The row is `done` on HEAD so gate_EXEC reaches the TEST_CMD, which waits for a file
# (30 s at most, so a probe that died before releasing it does not hang the suite).
sed -i "s/| pending | — |\$/| done | $( cd "$LO" && git rev-parse --short HEAD ) |/" "$LO/docs/handoffs/$LM/checkpoint.md"
sed -i 's/^TEST_CMD=.*/TEST_CMD='"'"'i=0; while [ ! -e release ] \&\& [ $i -lt 300 ]; do sleep 0.1; i=$((i+1)); done'"'"'/' "$LO/.sdd/config.sh"
( cd "$LO" && exec "$SDD" status "$LM" >/dev/null 2>&1 ) &
LO_BG=$!
LO_LIVE=""
for _ in $(seq 100); do
  LO_LIVE="$( cd "$LO" && "$SDD" status "$LM" --no-gates 2>&1 )" || true
  grep -q 'CHECKOUT-OWNER' <<< "$LO_LIVE" && break
  sleep 0.1
done
# Help is read before the admission (CodeRabbit and Codex on PR #391): with the checkout held,
# `sdd run --help` answered CHECKOUT-BUSY (rc 75) instead of the usage. Read inside the same window,
# so the owner seen above is the one it would have waited on.
LO_HELP_RC=0; LO_HELP="$( cd "$LO" && "$SDD" run "$LM" --help 2>&1 )" || LO_HELP_RC=$?
touch "$LO/release"
wait "$LO_BG" 2>/dev/null || true
assert_eq "sdd status --no-gates calls the newest stream in course while a live owner holds the checkout" \
  "owner:1 in-course:1 orphan:0" \
  "owner:$(has "$LO_LIVE" 'CHECKOUT-OWNER') in-course:$(has "$LO_LIVE" '^    EXEC-20260108-100000-aaaa1111\.stream\.jsonl \(in course\)$') orphan:$(has "$LO_LIVE" '^  leftovers of a session that never closed:$')"
assert_eq "sdd run --help prints the usage while a live owner holds the checkout, never CHECKOUT-BUSY" \
  "owner:1 rc:0 usage:1 busy:0" \
  "owner:$(has "$LO_LIVE" 'CHECKOUT-OWNER') rc:$LO_HELP_RC usage:$(has "$LO_HELP" '^sdd — runner for the autonomous development agent pipeline$') busy:$(has "$LO_HELP" 'CHECKOUT-BUSY')"
rm -rf "$LO"

# D17 of 20261012-a-rota-da-qa: the mission id is a grammar the runner checks in resolve_mission,
# ^[0-9]{8}-[a-z0-9-]+$, and that is what makes the whole-id boundary of the K8 reader exact
# (CodeRabbit on PR #247: a mission `foo` was satisfied by an entry citing only `foo.bar` or `foo` plus U+00E9).
# Each world gets its own directory, created and removed here; the refusal names the grammar.
mid_refused() { # mid_refused <dir name> [locale] → "rc:<0|1> named:<0|1>"
  local out rc=0
  mkdir -p "$FIX/docs/handoffs/$1"
  if [ -n "${2:-}" ]; then out="$(LC_ALL="$2" "$SDD" status "$1" --no-gates 2>&1)" || rc=$?
  else out="$("$SDD" status "$1" --no-gates 2>&1)" || rc=$?; fi
  rm -rf "${FIX:?}/docs/handoffs/$1"
  printf 'rc:%s named:%s\n' "$( [ "$rc" -ne 0 ] && echo 1 || echo 0 )" "$( grep -qF 'is not <YYYYMMDD>-<slug>' <<< "$out" && echo 1 || echo 0 )"
}
assert_eq "mission-id: an id with a dot is refused by name" "rc:1 named:1" "$(mid_refused "$MISSION.v2")"
# The poison has to be ARMED: under a locale where `[a-z]` reaches U+00E9 (MID_E, spelled in octal
# bytes because tests/ is English surface), a range class would let the
# id through. Without one on this machine the refusal still runs, and the ok line says so.
MID_E=$'\303\251'
mid_loc=""
while IFS= read -r mid_l; do
  if LC_ALL="$mid_l" bash -c '[[ $1 =~ ^[a-z]$ ]]' _ "$MID_E" 2>/dev/null; then mid_loc="$mid_l"; break; fi
done < <(locale -a 2>/dev/null || true)
if [ -n "$mid_loc" ]; then
  assert_eq "mission-id: an id with a non-ASCII letter is refused where [a-z] reaches it ($mid_loc)" \
    "rc:1 named:1" "$(mid_refused "${MISSION}${MID_E}" "$mid_loc")"
else
  assert_eq "mission-id: an id with a non-ASCII letter is refused where [a-z] reaches it (no locale armed the poison here)" \
    "rc:1 named:1" "$(mid_refused "${MISSION}${MID_E}")"
fi
assert_eq "mission-id: an id with a prefix before the date is refused" "rc:1 named:1" "$(mid_refused "sq$MISSION")"
mid_rc=0
mid_out="$("$SDD" status "$MISSION/" --no-gates 2>&1)" || mid_rc=$?
assert_eq "mission-id: a slash after the mission argument still resolves" "rc:0 named:1" \
  "rc:$mid_rc named:$( grep -qF "$MISSION" <<< "$mid_out" && echo 1 || echo 0 )"

# #153: a green phase this machine's ledger holds no session of is the shape a phase done BY HAND
# leaves, and the full page names the command that records it. The fixture is already that world:
# its EXEC and REVIEW ran sessions in the blocks above, its QA and DOCS closed with none, PLAN is
# the human's by design and TICKET is skipped by JIRA_ENABLED=false — so the hint names QA and DOCS
# and nothing else. Then the DIFFERENTIAL: one `manual` row for QA (the shape autonomy_manual_row
# writes, the repo copied off a session row of this ledger) takes QA off the page and leaves DOCS.
hint_of() { grep -c "sdd note-manual $MISSION $2\$" <<< "$1"; }
UNREC_LEDGER="$SDD_STATE_FIX/autonomy-log.jsonl"
unrec_repo="$(jq -rn --arg m "$MISSION" 'first(inputs | select(.event == "session" and .mission == $m) | .repo)' "$UNREC_LEDGER")"
assert_eq "the full page names the green phases with no session of the mission, and no other" \
  "QA:1 DOCS:1 EXEC:0 REVIEW:0 PLAN:0 TICKET:0 PR:0 no-gates:0" \
  "QA:$(hint_of "$FULL_OUT" QA) DOCS:$(hint_of "$FULL_OUT" DOCS) EXEC:$(hint_of "$FULL_OUT" EXEC) REVIEW:$(hint_of "$FULL_OUT" REVIEW) PLAN:$(hint_of "$FULL_OUT" PLAN) TICKET:$(hint_of "$FULL_OUT" TICKET) PR:$(hint_of "$FULL_OUT" PR) no-gates:$(grep -c 'sdd note-manual' <<< "$NG_OUT")"
cp "$UNREC_LEDGER" "$SDD_STATE_FIX/unrec-ledger.bak"
jq -cn --arg repo "$unrec_repo" --arg m "$MISSION" \
  '{v: 1, ts: "2026-01-01T10:00:00-03:00", event: "manual", run_id: "u1", invocation: "note-manual",
    kit_sha: null, kit_dirty: null, kit_rev: null, kit_rev_dirty: null, project: "fixture",
    repo: $repo, mission: $m, phase: "QA"}' >> "$UNREC_LEDGER"
UNREC_OUT="$( "$SDD" status "$MISSION" 2>&1 )"
cp "$SDD_STATE_FIX/unrec-ledger.bak" "$UNREC_LEDGER"
assert_eq "a manual row of the phase takes it off the page, and only it" "repo:1 QA:1>0 DOCS:1>1" \
  "repo:$( [ -n "$unrec_repo" ] && echo 1 || echo 0 ) QA:$(hint_of "$FULL_OUT" QA)>$(hint_of "$UNREC_OUT" QA) DOCS:$(hint_of "$FULL_OUT" DOCS)>$(hint_of "$UNREC_OUT" DOCS)"
# #229: the ledger is per MACHINE, so a mission run on another computer has no session row here, and
# every green phase used to be asked "done by hand?" — a human following the hint would record as
# manual a phase a session ran. No session of the mission in this repo's ledger is "ran elsewhere",
# and the page asks nothing. The world keeps the three rows a looser test would count: one of
# another mission in this repo, one session of THIS mission from another checkout (identity is
# repo + mission, the select above), and one `manual` row of this mission here — the row the hint
# itself makes the human write, which must not re-open the question for every other phase. The
# green count is the witness that the gates answered the same in both worlds.
jq -c --arg repo "$unrec_repo" --arg m "$MISSION" 'select((.repo == $repo and .mission == $m) | not)' \
  "$SDD_STATE_FIX/unrec-ledger.bak" > "$UNREC_LEDGER"
jq -cn --arg repo "$unrec_repo" --arg m "$MISSION" \
  '{v: 1, ts: "2026-01-01T10:00:00-03:00", event: "manual", run_id: "u2", invocation: "note-manual",
    kit_sha: null, kit_dirty: null, kit_rev: null, kit_rev_dirty: null, project: "fixture",
    repo: $repo, mission: "20990101-another-mission", phase: "QA"},
   {v: 1, ts: "2026-01-01T10:00:00-03:00", event: "session", run_id: "u3", invocation: "run",
    kit_sha: null, kit_dirty: null, kit_rev: null, kit_rev_dirty: null, project: "fixture",
    repo: "/elsewhere/another-checkout", mission: $m, phase: "QA"},
   {v: 1, ts: "2026-01-01T10:00:00-03:00", event: "manual", run_id: "u4", invocation: "note-manual",
    kit_sha: null, kit_dirty: null, kit_rev: null, kit_rev_dirty: null, project: "fixture",
    repo: $repo, mission: $m, phase: "QA"}' >> "$UNREC_LEDGER"
ELSEWHERE_OUT="$( "$SDD" status "$MISSION" 2>&1 )"
elsewhere_rows="$(jq -r --arg repo "$unrec_repo" --arg m "$MISSION" 'select(.repo == $repo and .mission == $m) | .event' "$UNREC_LEDGER" | sort | uniq -c | awk '{ printf "%s%s:%s", (NR > 1 ? "," : ""), $2, $1 }')"
cp "$SDD_STATE_FIX/unrec-ledger.bak" "$UNREC_LEDGER"
assert_eq "a mission with no session in this machine's ledger ran elsewhere, and the page asks nothing" \
  "rows:manual:1 hints:2>0 green:$(grep -c '✓' <<< "$FULL_OUT")" \
  "rows:$elsewhere_rows hints:$(grep -c 'sdd note-manual' <<< "$FULL_OUT")>$(grep -c 'sdd note-manual' <<< "$ELSEWHERE_OUT" || true) green:$(grep -c '✓' <<< "$ELSEWHERE_OUT")"

# ---------------------------------------------------------------------------
# HAT_WRITES_EXTRA — the project's exception to the hat's writes:, and its guard.
#
# The hat's frontier is a constant of the KIT (`writes:` in agents/<hat>.md); the obligation that
# crosses it belongs to the PROJECT. Measured on the pilot target 2026-09-17: a QA session of
# 759 s / US$ 11,32 died in BLOCKED for touching .github/workflows/e2e-staging.yml — which that
# repo's own rules demand when a spec is added — and a DOCS of 916 s / US$ 6,24 for 18 correct
# lines in .claude/napkin.md. The third occurrence was patched LITERALLY (796e334 put PRODUCT.md
# into every project's writes:), which is the list that grows one name per project.
#
# The key WIDENS a permission, and its value is dropped into hat_path_allowed's `case "$f" in $g)`
# — a shell GLOB. So every looseness in the guard fails OPEN, the same way `ADR_DIR=*` built the
# pattern `*/**` and widened a hat to most of the repo (CWE-863, PR #45). These probes are the
# guard's, and they are written against the REFUSALS: a key that is ignored outright passes the
# acceptance probe below and fails every one of these.
# The base config is SNAPSHOT and restored, never sed-edited in place. `sed -i '/^HAT_WRITES_EXTRA=/d'`
# deletes one LINE, and one of the values below is deliberately two lines long — it left the
# orphan `sdd-docs: docs/gotchas/**"` behind in config.sh, and the acceptance probes further down
# then measured a fixture nobody had written. A probe whose cleanup is narrower than its write
# contaminates every assertion after it, and the contamination reads as a failure of THOSE.
# The snapshot lives outside the fixture's git tree: $FIX is a working tree, and a stray file in
# .sdd/ is untracked noise in a fixture whose whole point is to model a clean repo.
HWX_CFG_BASE="$SDD_STATE_FIX/hwx-config-base.sh"
cp .sdd/config.sh "$HWX_CFG_BASE"
hwx_set() { # hwx_set <value> — the key alone on its own line, over a pristine config
  cp "$HWX_CFG_BASE" .sdd/config.sh
  [ -n "$1" ] && printf 'HAT_WRITES_EXTRA=%s\n' "$1" >> .sdd/config.sh
  return 0
}
# hwx_probe <value> — "rc|1" when the run died AND the message named <needle>, over one call.
hwx_probe() {
  local value="$1" needle="$2" out rc=0
  hwx_set "$value"
  out="$( "$SDD" status "$MISSION" --no-gates 2>&1 )" || rc=$?
  printf '%s|%s\n' "$( [ "$rc" -ne 0 ] && echo died || echo lived )" \
                   "$( grep -cF -- "$needle" <<< "$out" | head -1 )"
}

# Traversal. `..` is the spelling that took ADR_DIR outside the repository, and here it would hand
# a hat a path above the checkout.
#
# The needle is the VALUE (`../x`) and never the bare `..`, which is what it used to be. The die
# message all four path refusals share ends "...relative, no '..', and no metacharacter except a
# trailing '/**'" — so `grep -cF -- '..'` counted the BOILERPLATE and answered 1 for every one of
# them. Measured, three values through the same probe: `../x`, `/etc/passwd` and `docs/*` all
# returned `died|1`, so the half of this assertion that claims "the reason names it" was satisfied
# by text that names nothing. Had the message stopped echoing `$_hwx_path`, it would still have
# passed. The other three assertions below were always right for this reason; this one now matches
# them.
assert_eq "HAT_WRITES_EXTRA with ../ is refused, and the reason names it" "died|1" \
  "$( hwx_probe '"sdd-qa: ../x"' '../x' )"
# Absolute. hat_path_allowed compares against paths git reports RELATIVE to the root, so an
# absolute glob matches nothing — but it is refused for being meaningless rather than tolerated
# for being harmless: the next reader would take silence for support.
assert_eq "an absolute path is refused" "died|1" \
  "$( hwx_probe '"sdd-qa: /etc/passwd"' '/etc/passwd' )"
# The metacharacter, which is the whole reason this guard exists. `docs/*` is not a path, it is a
# pattern, and the runner would hand it to `case` verbatim.
assert_eq "a metacharacter outside the /** suffix is refused" "died|1" \
  "$( hwx_probe '"sdd-qa: docs/*"' 'docs/*' )"
# ...and `**` is only the LAST component. `docs/**/x` reads as a named directory to a human and as
# a two-star glob to the shell.
assert_eq "** in the middle is refused — the suffix is the last component or nothing" "died|1" \
  "$( hwx_probe '"sdd-qa: docs/**/x"' 'docs/**/x' )"
# The hat has to EXIST. A typo would otherwise sit in the config declaring an exception for nobody,
# and the operator would read the still-blocked run as the key not working.
assert_eq "a hat the kit has no agents/<hat>.md for is refused by name" "died|1" \
  "$( hwx_probe '"sdd-nope: a.md"' 'sdd-nope' )"

# An entry with NO `:` at all. The parser yields an empty hat for it by construction and
# load_config refuses it in a clause of its own — and this is a DIFFERENTIAL, not a "died" probe,
# because the two clauses sit three lines apart and the wrong one answering looks identical from
# the outside. It caught exactly that: the parser emitted `<hat>\t<path>`, and `read` discards
# leading IFS *whitespace* even under a one-character IFS, so a line whose first field was empty
# arrived shifted — the path landed in the hat, the empty-hat clause became UNREACHABLE, and the
# operator who forgot the colon was told the kit has no `agents/docs/foo.md.md`. The separator is
# US (0x1f) now; this pair is what stops it going back to a tab.
hwx_nocolon="$( hwx_probe '"docs/foo.md"' 'no hat before' )"
hwx_nocolon_other="$( hwx_probe '"docs/foo.md"' 'the kit has no agents' )"
assert_eq "an entry with no ':' is refused by the empty-hat clause, not by the hat-not-found one" \
  "died|1|died|0" "$hwx_nocolon|$hwx_nocolon_other"

# An entry that names a hat and then NO path — `sdd-qa:`, or a list of nothing but commas and
# spaces. The parser drops empty items, so such an entry used to emit no pair at all and the
# validator had nothing to look at: rc 0, no warning, and an exception that declared nothing. Same
# silence the hat-not-found clause refuses by name, and the same cost — the operator reads the
# still-blocked phase as the key not working. Three spellings, because "the list is empty" and
# "the list is punctuation" reach the parser by different paths.
assert_eq "an entry that lists no path is refused, and the reason names the hat" "died|1" \
  "$( hwx_probe '"sdd-qa:"' "entry for hat 'sdd-qa' lists no path" )"
assert_eq "...and a list of nothing but commas and spaces is the same entry" "died|1" \
  "$( hwx_probe '"sdd-qa:  ,  , "' "entry for hat 'sdd-qa' lists no path" )"
# The SECOND hat is the one that is empty here, so a validator that only ever looked at the first
# entry would pass this and fail nothing else in the block.
assert_eq "...and it is caught on the second hat too, not only the first" "died|1" \
  "$( hwx_probe '"sdd-qa: a.md; sdd-docs:"' "entry for hat 'sdd-docs' lists no path" )"

# A NEWLINE. Legal shell, the natural way to spell a long list across two lines in a config file,
# and the parser cannot see past one: its `read -r -a` consumes a single line. Both callers share
# that parser, so nothing contradicted anything — the run was ACCEPTED with rc 0 and the second
# hat's exception silently absent, which is the confusion the hat-must-exist clause above exists to
# prevent. Refused on the same floor. Measured before the fix: rc 0, line 1 applied, line 2 gone.
assert_eq "a newline in the key is refused — hats are separated by ';', not by lines" "died|1" \
  "$( hwx_probe '"sdd-qa: .claude/napkin.md
sdd-docs: docs/gotchas/**"' 'contains a newline' )"

# ⭐ The POSITIVE control, and the half that makes the five refusals mean something: a guard that
# refuses everything satisfies every one of them. And it reads the BOUNDARY the projection prints
# rather than only an exit code — "the run lived" is shared with a key that was parsed, validated
# and then dropped on the floor, so on its own it distinguishes nothing.
hwx_writes() { # hwx_writes <phase> — the `writes=` the dry-run projects for that phase
  sed -nE 's/^.*boundary:.* writes=(.*) \| mcp=.*$/\1/p' <<< "$( "$SDD" run "$MISSION" --dry-run --phase "$1" 2>&1 )"
}
hwx_set '"sdd-qa: .github/workflows/e2e-staging.yml, .claude/napkin.md; sdd-docs: docs/gotchas/**"'
hwx_qa="$(hwx_writes QA)"; hwx_docs="$(hwx_writes DOCS)"
# Three terms, and the third is the one the design turns on: the QA hat gained ITS two paths, the
# DOCS hat gained ITS one — and the QA hat did NOT gain the DOCS one. The sum is per hat. Without
# the last term a `hat_writes` that appends the whole key to every hat reads green here, and the
# key would hand every phase every other phase's exception.
assert_eq "the measured shape is accepted, and each hat gains only its own paths" \
  "qa-ci:1 qa-napkin:1 docs-gotchas:1 qa-got-docs:0" \
  "qa-ci:$( grep -cF '.github/workflows/e2e-staging.yml' <<< "$hwx_qa" ) qa-napkin:$( grep -cF '.claude/napkin.md' <<< "$hwx_qa" ) docs-gotchas:$( grep -cF 'docs/gotchas/**' <<< "$hwx_docs" ) qa-got-docs:$( grep -cF 'docs/gotchas/**' <<< "$hwx_qa" )"
# A hat whose own writes: is EMPTY means "writes anywhere" (sdd-executor), and the key must never
# NARROW that: summing an entry there would turn the widest hat in the pipeline into the narrowest
# — the one regression a key that exists to WIDEN must not cause. Refusing the entry instead would
# make the key a trap. So it is accepted and ignored, and the projection still says `<anywhere>`.
hwx_set '"sdd-executor: x.md"'
assert_eq "an entry for a hat that already writes anywhere neither refuses nor narrows" "<anywhere>" \
  "$(hwx_writes EXEC)"
hwx_set ''

# ---------------------------------------------------------------------------
# READ_EXTRA — the directories THIS project's phases read beyond the repo (a skill's references,
# ADR 0019 §2), and its guard. kit_read_rules turns each entry into `Read(/<dir>/**)`, so the value
# is dropped into a permission rule the harness reads as a gitignore-style pattern: `*`, `?` and the
# brackets are globs there, and a `(` or `)` would close the rule early. The key WIDENS a permission
# (read-only), so every looseness here fails OPEN — the HAT_WRITES_EXTRA lesson above.
#
# ONE assertion over every refusal, each value carrying the bad entry SECOND, after a valid one, so
# a validator that looks at the first entry only is red too. Each needle is the message's own
# `entry '<value>'`, never a fragment the boilerplate could carry. The last term is the positive
# control, and the half that makes the refusals mean something: a guard that refuses everything
# satisfies all of them. Its directories do not exist — a missing directory is the preflight's
# warning, never a death (a plugin missing on another machine must not stop the line).
rx_probe() { # rx_probe <value> <needle> — "died|<n>" or "lived|<n>", over one call
  local out rc=0
  cp "$HWX_CFG_BASE" .sdd/config.sh
  printf 'READ_EXTRA=%s\n' "$1" >> .sdd/config.sh
  out="$( "$SDD" status "$MISSION" --no-gates 2>&1 )" || rc=$?
  cp "$HWX_CFG_BASE" .sdd/config.sh
  printf '%s|%s' "$( [ "$rc" -ne 0 ] && echo died || echo lived )" "$( grep -cF -- "$2" <<< "$out" | head -1 )"
}
rx_got=""
for rx_case in 'relative:rx/rel' 'tilde:~/.claude/skills/x' 'dotdot:/rx/../etc' 'dot:/rx/./x' \
               'root:/' 'empty:/rx//x' 'trailing:/rx/x/' 'star:/rx/a*b' 'qmark:/rx/a?b' \
               'lbracket:/rx/a[b' 'rbracket:/rx/a]b' 'lparen:/rx/a(b' 'rparen:/rx/a)b' \
               'backslash:/rx/a\b' 'brace:/rx/a{b'; do
  rx_bad="${rx_case#*:}"
  rx_got="$rx_got ${rx_case%%:*}:$(rx_probe "\"/rx/ok $rx_bad\"" "READ_EXTRA entry '$rx_bad'")"
done
rx_got="$rx_got newline:$(rx_probe '"/rx/ok
/rx/b"' 'READ_EXTRA contains a newline')"
rx_got="$rx_got ok:$(rx_probe '"/rx/home/.claude/skills/qa-report /rx/home/.claude/plugins/cache/mk-1/codereview"' 'READ_EXTRA')"
assert_eq "READ_EXTRA that is not a literal absolute directory is refused, and the reason names it" \
  " relative:died|1 tilde:died|1 dotdot:died|1 dot:died|1 root:died|1 empty:died|1 trailing:died|1 star:died|1 qmark:died|1 lbracket:died|1 rbracket:died|1 lparen:died|1 rparen:died|1 backslash:died|1 brace:died|1 newline:died|1 ok:lived|0" \
  "$rx_got"

# ---------------------------------------------------------------------------
# The PATH keys — TODO_FILE, HANDOFF_DIR, QA_DOCS_PATH, E2E_DIR — become `writes:` globs through
# hat_expand, and hat_path_allowed matches those as shell GLOBS (issue 127). Raw, a value fails both
# ways: `./TODO.md` matches no path git reports, a false hat-crossed that stops a target's line, and
# `TODO_FILE='*'` matches bin/sdd — and HAT_WRITES_BASE hands $TODO_FILE to EVERY hat. load_config
# normalises a leading `./` and a trailing `/`, and refuses what is not a literal path inside the
# repo, naming the key: `HANDOFF_DIR=../handoffs` already died before, for another reason
# (resolve_mission), so the needle is the key's name and not the death alone.
pk_set() { # pk_set <KEY> <value> — one path key, over a pristine config
  cp "$HWX_CFG_BASE" .sdd/config.sh
  printf '%s=%s\n' "$1" "$2" >> .sdd/config.sh
}
pk_probe() { # pk_probe <KEY> <value> — "died|<n>": the run died, and <n> lines name `KEY=`
  local out rc=0
  pk_set "$1" "$2"
  out="$( "$SDD" status "$MISSION" --no-gates 2>&1 )" || rc=$?
  printf '%s|%s\n' "$( [ "$rc" -ne 0 ] && echo died || echo lived )" \
                   "$( grep -cF -- "$1=" <<< "$out" | head -1 )"
}
pk_norm() { # pk_norm <KEY> <bare value> <phase> — "bare:<n> dotted:<n>" in the projected writes=
  local w
  pk_set "$1" "./$2/"
  w="$(hwx_writes "$3")"
  printf 'bare:%s dotted:%s\n' "$( grep -cE "(^|, )$2(/|,|$)" <<< "$w" )" "$( grep -cF "./$2" <<< "$w" )"
}
assert_eq "path key TODO_FILE: ./<x> is normalized before it becomes a writes: glob" "bare:1 dotted:0" \
  "$( pk_norm TODO_FILE TODO.md REVIEW )"
assert_eq "path key HANDOFF_DIR: ./<x> is normalized before it becomes a writes: glob" "bare:1 dotted:0" \
  "$( pk_norm HANDOFF_DIR docs/handoffs REVIEW )"
assert_eq "path key QA_DOCS_PATH: ./<x> is normalized before it becomes a writes: glob" "bare:1 dotted:0" \
  "$( pk_norm QA_DOCS_PATH docs/qa QA )"
assert_eq "path key E2E_DIR: ./<x> is normalized before it becomes a writes: glob" "bare:1 dotted:0" \
  "$( pk_norm E2E_DIR e2e QA )"
assert_eq "path key TODO_FILE: a glob is refused by name" "died|1" "$( pk_probe TODO_FILE "'*'" )"
assert_eq "path key HANDOFF_DIR: a climb out with .. is refused by name" "died|1" \
  "$( pk_probe HANDOFF_DIR '../handoffs' )"
assert_eq "path key QA_DOCS_PATH: a metacharacter is refused by name" "died|1" \
  "$( pk_probe QA_DOCS_PATH "'docs/q?a'" )"
assert_eq "path key E2E_DIR: an absolute path is refused by name" "died|1" "$( pk_probe E2E_DIR /srv/e2e )"
hwx_set ''

# ---------------------------------------------------------------------------
echo
if [ "$fails" -eq 0 ]; then
  echo "state machine correct"
  exit 0
fi
echo "$fails assertion(s) failed" >&2
exit 1
