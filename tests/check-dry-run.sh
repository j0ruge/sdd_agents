#!/usr/bin/env bash
# Sensor for the dry-run projection.
#
# `sdd run <mission> --dry-run` exists to answer "what will happen if I run this?" BEFORE spending
# tokens. Answering only for the first phase is answering half of it: the user never learns that
# QA, REVIEW, DOCS and PR would follow, nor which agent runs each one.
#
# This test builds a fixture repo stalled at EXEC and asserts that the dry-run projects the whole
# sequence of pending phases, in order, each with the right agent (or <none>, when the session is
# driven by a third-party skill through the literal slash) — and that it spends no session and
# touches no mission artifact and no tracked path. Not "nothing on disk": past EXEC's `pending`
# every gate that runs TEST_CMD writes its log under the gitignored .sdd/logs/, which is the
# contract docs/pipeline.md states for the dry-run — measured by the world "past EXEC's pending".
#
# Usage: tests/check-dry-run.sh   (exit 0 = projection correct)

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-dryrun-XXXXXX")"
MISSION="20260101-fixture"
fails=0
# Every key may arrive exported, and load_config keeps an exported value when the file sets none.
# The READ_EXTRA block below compares a run WITH the key against the runs without it, so a value in
# the caller's environment would be read as the runner adding rules nobody declared.
unset READ_EXTRA
# EFFORT_* too: the effort block asserts "no EFFORT_* configured", and a run launched as
# `EFFORT_EXEC=xhigh sdd run` handed its own gate a suite red on that line (L2, 2026-11-20). Cleared
# by prefix, so a phase key the runner adds later is cleared with no list to edit; armed first, so
# dropping the clear turns the effort block red on every machine, not only where a launch exports one.
export EFFORT_EXEC=xhigh EFFORT_QA=xhigh EFFORT_REVIEW=xhigh EFFORT_DOCS=xhigh EFFORT_PUBLISH=xhigh
while IFS= read -r effort_var; do unset "$effort_var"; done < <(compgen -v EFFORT_)

# This file exercises the REAL (non-dry) blocked-escalation path below, which writes an autonomy
# ledger row. run-all.sh already exports SDD_STATE_DIR for every test it runs, but a standalone
# `tests/check-dry-run.sh` does not inherit that — and standalone is exactly how this file gets
# run during manual verification. Without its own export here, that run injects fixture rows into
# the developer's real ~/.sdd/autonomy-log.jsonl. Belt and braces, same reason check-autonomy.sh
# does not depend on run-all.sh's export holding.
#
# A directory OF ITS OWN, not "$FIX/state": $FIX itself becomes the git working tree below (`cd
# "$FIX" && git init`), and this file asserts a CLEAN `git status --porcelain` at several points —
# a state/ subdirectory living inside that tree would show up as an untracked path and fail those
# assertions on its own.
SDD_STATE_FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-dryrun-state-XXXXXX")"
export SDD_STATE_DIR="$SDD_STATE_FIX"
trap 'rm -rf "$FIX" "$SDD_STATE_FIX"' EXIT

sdd_fixture_plain_kit "$ROOT" "$SDD_STATE_FIX/fixture-kit" || exit 1
SDD="$SDD_STATE_FIX/fixture-kit/bin/sdd"

pass() { printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }

# assert_eq <description> <expected> <got>
assert_eq() {
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "$2" "$3"; fi
}

# The (phase, agent) sequence the dry-run printed, one per line, in print order.
# A single assertion covers four things: which phases appear, in what order, how many times each,
# and which agent was announced in each block.
projected() {
  awk '
    /^--- DRY RUN: phase .* ---$/ { ph = $5; next }
    ph != "" && /agent:/ {
      for (i = 1; i <= NF; i++) if ($i == "agent:") { printf "%s=%s\n", ph, $(i + 1); ph = "" }
    }
  '
}

# Fingerprint of everything in the fixture except .git. The dry-run must not touch any of it.
# boundary_of <phase> — the `boundary:` line the projection prints under that phase's `agent:`
boundary_of() {
  awk -v want="$1" '
    /^--- DRY RUN: phase .* ---$/ { ph = $5; next }
    ph == want && /boundary:/ { sub(/^.*boundary:[ \t]*/, ""); print; exit }
  '
}
tree_snapshot() {
  ( cd "$FIX" && find . -path ./.git -prune -o -print | LC_ALL=C sort )
}

# ---------------------------------------------------------------------------
echo "== fixture at $FIX =="
# `|| exit`: `set -e` is off (we need `rc=$?` after the commands that fail on purpose), so a
# failing `cd` would go on to run `git init`, `sed -i` and `git commit` in the REAL repo of
# whoever ran the test. Failing here is cheap; corrupting the dev's repo is not.
cd "$FIX" || exit 1

# No test may spend tokens or network. The "real execution" path below depends on the `blocked`
# Jidoka escaping BEFORE any `run_phase` — if that order breaks, the runner would call claude for
# real. This stub makes that impossible by construction: instead of a paid session (or a hang in
# CI), the test fails loudly and cheaply.
mkdir -p "$FIX/.stub"
cat > "$FIX/.stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude — the escalation path did not escape before the session" >&2
exit 97
STUB
chmod +x "$FIX/.stub/claude"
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
# The runner's journal is ephemeral and lives outside the committed tree (`log_dir()` in bin/sdd).
PIPELINE_LOG="$FIX/.sdd/logs/$MISSION/pipeline.log"
mkdir -p "$MDIR"
# Artifact file names, frontmatter keys and the checkpoint header are CONTRACT: they stay exactly
# as templates/ ships them, because that is what the runner parses.
cat > "$MDIR/00-missao.md" <<'EOF'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
EOF
: > "$MDIR/01-plano.md"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: fixture mission"

# Sanity: without this, a badly built fixture would make the test pass or fail for the wrong
# reason.
here="$( "$SDD" phase "$MISSION" 2>&1 )"
assert_eq "fixture stalled at the EXEC phase" "EXEC" "$here"

# --- full projection -------------------------------------------------------
echo "== projection =="
before="$(tree_snapshot)"
out="$( "$SDD" run "$MISSION" --dry-run 2>&1 )"; rc=$?
after="$(tree_snapshot)"

assert_eq "dry-run exits 0" "0" "$rc"

want="$(printf '%s\n' \
  "EXEC=sdd-executor" \
  "QA:close=sdd-qa" \
  "REVIEW=sdd-reviewer" \
  "DOCS=sdd-docs" \
  "PR=sdd-publisher")"
got="$(printf '%s\n' "$out" | projected)"
assert_eq "projects EXEC→QA→REVIEW→DOCS→PR, in order, each with its agent" "$want" "$got"
echo "== every projected phase carries the hat's boundary =="
# The hat DECLARES, run_phase APPLIES, and the projection prints what it will pass from the SAME
# variables that go into the command — so this is where a dropped flag dies (the two RUN_*_dropped
# mutants). Spec: docs/superpowers/specs/2026-09-03-a-fronteira-do-chapeu-design.md § 5.1.
for ph in EXEC QA:close REVIEW DOCS PR; do
  b="$(printf '%s\n' "$out" | boundary_of "$ph")"
  assert_eq "$ph: the deny list starts with the base no phase ever used" "1" \
    "$(grep -c 'deny=CronCreate, CronDelete' <<< "$b")"
  assert_eq "$ph: MCP is strict when the hat declares none" "1" "$(grep -c 'mcp=<none: --strict-mcp-config>' <<< "$b")"
  cmd="$(awk -v want="$ph" '
    /^--- DRY RUN: phase .* ---$/ { ph = $5; next }
    ph == want && /^command:/ { getline; print; exit }
  ' <<< "$out")"
  assert_eq "$ph: the Claude command carries the strict MCP flag" "1" \
    "$(grep -cF -- ' --strict-mcp-config' <<< "$cmd")"
done
assert_eq "REVIEW denies the push the hat never needs" "1" \
  "$(printf '%s\n' "$out" | boundary_of REVIEW | grep -c 'Bash(git push:\*)')"
assert_eq "REVIEW writes only under the mission directory (plus the base)" "1" \
  "$(printf '%s\n' "$out" | boundary_of REVIEW | grep -c "writes=TODO.md, tests/health-baseline.txt, docs/handoffs/$MISSION/\*\*")"
assert_eq "EXEC writes anywhere" "1" "$(printf '%s\n' "$out" | boundary_of EXEC | grep -c 'writes=<anywhere>')"
assert_eq "DOCS denies the subagent it never used" "1" "$(printf '%s\n' "$out" | boundary_of DOCS | grep -c ', Agent, ListAgents, Skill')"
assert_eq "PR keeps push and gh pr create, denies merge" "1" \
  "$(printf '%s\n' "$out" | boundary_of PR | grep -c 'Bash(gh pr merge:\*)' )"
assert_eq "PR does not deny push" "0" "$(printf '%s\n' "$out" | boundary_of PR | grep -c 'git push')"

# TICKET has its gate satisfied (JIRA_ENABLED=false): a satisfied phase is not in the projection.
if grep -q '^--- DRY RUN: phase TICKET ---$' <<< "$out"; then
  fail "a phase with a satisfied gate does not appear in the projection" "no TICKET block" "TICKET block printed"
else
  pass "a phase with a satisfied gate (TICKET) does not appear in the projection"
fi

# --- nothing is executed, no mission artifact and no tracked path changes ----
echo "== the dry-run touches no artifact (fixture stalled before any TEST_CMD) =="
assert_eq "file tree identical before and after" "$before" "$after"
assert_eq "working tree still clean" "" "$(git status --porcelain)"
echo "== the projection does not accuse the human's dirty tree =="
# hat_guard_check reads `git status` since the 2026-09-03 spec, and the projection reaches it: a
# dry-run over a checkout with the human's own uncommitted edits must neither stop nor write a
# HAT-CROSSED line. The DRY_RUN return at the top of that function is the rule this probes.
printf 'wip\n' > "$FIX/src-wip.txt"
"$SDD" run "$MISSION" --dry-run --phase REVIEW >/dev/null 2>&1; rcd=$?
assert_eq "a dry-run over a dirty tree still exits 0" "0" "$rcd"
n_crossed="$(grep -c 'HAT-CROSSED' "$PIPELINE_LOG" 2>/dev/null)"
assert_eq "…and arms no HAT-CROSSED" "0" "${n_crossed:-0}"
rm -f "$FIX/src-wip.txt"
echo "== a & in a config path survives hat_expand =="
# bash 5.2 patsub_replacement: an unquoted replacement re-inserts the match on `&`, and every hat's
# writes: begins with $TODO_FILE (HAT_WRITES_BASE) — measured by the review of this branch.
# Since issue 127 load_config refuses an `&` in a path key, so a config can no longer carry one to
# here; the quoting is held to account by calling hat_expand DIRECTLY instead — sourced minus the
# last line, the way check-adr.sh probes it — for a value that reaches it by any other road.
cat > "$SDD_STATE_FIX/amp-probe.sh" <<'AMP'
set -uo pipefail
# shellcheck disable=SC1090
source <(sed '$d' "$1") >/dev/null 2>&1
set +e
declare -F hat_expand >/dev/null || { echo NOFUNC; exit 3; }
HANDOFF_DIR="docs/handoffs"; MISSION="m"; TODO_FILE="R&D/TODO.md"
QA_DOCS_PATH="docs/qa"; E2E_DIR="e2e"; ADR_DIR="docs/adr"
hat_expand "$HAT_WRITES_BASE"
AMP
assert_eq "hat: an & in TODO_FILE is expanded literally, not as the matched placeholder" \
  "R&D/TODO.md, tests/health-baseline.txt" "$(bash "$SDD_STATE_FIX/amp-probe.sh" "$SDD" 2>/dev/null)"

# --- the phase session is projected as a STREAM ----------------------------
# `--output-format stream-json` and `--verbose` are ONE flag, not two. Without the second, the
# streaming format is not a degraded session, it is NO session: the CLI refuses at argument
# validation with
#     Error: When using --print, --output-format=stream-json requires --verbose
# (measured against Claude Code 2.1.233 on 2026-08-16), rc 1 and an empty stdout. Every phase of
# every mission would die before the model was ever reached, and the ledger would fill with rc-1
# rows that read as a model which keeps failing.
#
# No stub in this suite can see that: a stub ignores the flags it is handed and answers anyway.
# The dry-run projection is the ONLY place the whole suite reads the real argv, which is why the
# assertion lives in this file instead of next to the streaming assertions in check-autonomy.sh.
#
# `tr -s ' '` first, and it is not cosmetic: the projection prints the argv with `printf '  %q'`,
# so every element arrives prefixed by TWO spaces. A pattern written with the single spaces a
# human types matches NOTHING — before the fix and after it alike, which is an assertion frozen
# red, the mirror image of one frozen green. This very block was written that way and caught by
# demanding the red name the right cause.
echo "== the phase session is projected as a stream =="
argv="$(tr -s ' ' <<< "$out")"
blocks="$(grep -c -- '^--- DRY RUN: phase ' <<< "$argv")"
# Anti-vacuity. The next assertion compares two counts, and 0 == 0 would pass on a projection that
# printed nothing at all — the failure mode where the sensor certifies what it never read.
assert_eq "the projection has the five phase blocks the assertions below count over" "5" "$blocks"
assert_eq "every projected phase asks for stream-json WITH --verbose" "$blocks" \
  "$(grep -c -- '--output-format stream-json --verbose' <<< "$argv")"
# L5 of the 2026-09-03 audit. Measured 2026-08-30: two `sdd run` launched from inside an
# interactive Claude session were killed mid-phase with no human action — the nested `claude -p`
# inherited CLAUDE_CODE_CHILD_SESSION and the messaging socket and became a child of the
# interactive session, which the harness tears down as a tree. The incantation lived at the human's
# terminal; it now lives in run_phase(), once, and every projected command carries it.
# The last two names are the effort a parent session would hand down. Measured 2026-09-24 from a
# Bash inside an interactive session: CLAUDE_EFFORT read `medium`, then `xhigh` right after the
# human changed the session's effort — so a phase launched from there ran at whatever the parent
# happened to be on. CLAUDE_CODE_EFFORT_LEVEL is the documented one, and it outranks both the
# settings and `/effort`. Unsetting them is what makes a phase's effort the kit's (EFFORT_<PHASE>)
# or the human's settings, and never the launching shell's — asserted in its own block below.
assert_eq "every projected phase opens claude with the harness env unset (env -u, one definition)" "$blocks" \
  "$(grep -c -- 'env -u CLAUDECODE -u CLAUDE_CODE_CHILD_SESSION -u CLAUDE_CODE_MESSAGING_SOCKET -u CLAUDE_CODE_MESSAGING_TOKEN -u CLAUDE_PID -u CLAUDE_CODE_SESSION_ID -u CLAUDE_CODE_BRIDGE_SESSION_ID -u CLAUDE_CODE_EFFORT_LEVEL -u CLAUDE_EFFORT GIT_REFLOG_ACTION=sdd:[A-Za-z:]*:[0-9a-f]\{8\} claude -p' <<< "$argv")"
# Issue #51: the session's git moves carry its label in the reflog (GIT_REFLOG_ACTION), which is
# how hat_guard_check tells the session's commits from a concurrent writer's. The label names the
# INVOCATION: its 8 hex are the session id the same block prints, never a shape that merely fits.
# `env` takes assignments only AFTER its options, so the label sits between the last -u and claude.
labelled="$(awk '
  /^--- DRY RUN: phase / { sid = "" }
  # Anchored on the shape of the header line: the boot prompt rides inside the command line, and its
  # prose says "in this session: …" — an unanchored ` session: ` read the prompt as the id.
  / agent: .* session: [0-9a-f-]+$/ { s = $0; sub(/.* session: /, "", s); sid = substr(s, 1, 8) }
  sid != "" && index($0, "GIT_REFLOG_ACTION=sdd:") {
    l = $0; sub(/.*GIT_REFLOG_ACTION=sdd:/, "", l); sub(/ .*/, "", l)
    if (substr(l, length(l) - 8) == ":" sid) n++
    sid = ""
  }
  END { print n + 0 }' <<< "$argv")"
assert_eq "every projected phase labels its git moves with the session" "$blocks" "$labelled"

# --- the artifact templates reach every phase, not only KAIZEN --------------
# The agents are told to start from `templates/review.md`, `templates/handoff.md` and the rest —
# and `cmd_install` copies the agents, the config, the handoff root and a seeded findings file,
# but NOT templates/. In a target repo that relative path resolves to nothing. The one place the
# kit ever hands over a resolvable path is the KAIZEN branch of boot_prompt; the six mission
# phases were given none.
#
# The price is not a vague "worse output": `templates/review.md` is where the `### Overall Grade`
# contract gate_REVIEW parses lives. With no template the session invents a shape, the gate answers
# NO-TABLE, and REVIEW_MAX_ITER × the phase budget is spent arriving at BLOCKED.
#
# Read per BLOCK and named per phase, so a red says WHICH phase lost the path instead of "a count
# fell". Restricted to the `  │ ` prompt block on purpose: the argv line above it prints the whole
# prompt back through `%q`, so an unrestricted grep would answer "present" for a runner that never
# put the path in the prompt at all.
echo "== the artifact templates reach every phase =="
templates_in_prompt() {
  awk '
    /^--- DRY RUN: phase .* ---$/ { if (ph != "") print ph "=" seen; ph = $5; seen = "NO"; next }
    ph != "" && /^  │ / && /\/templates\// { seen = "yes" }
    END { if (ph != "") print ph "=" seen }
  '
}
want_tmpl="$(printf '%s\n' \
  "EXEC=yes" \
  "QA:close=yes" \
  "REVIEW=yes" \
  "DOCS=yes" \
  "PR=yes")"
assert_eq "every projected phase is handed a resolvable templates path in its boot prompt" \
  "$want_tmpl" "$(printf '%s\n' "$out" | templates_in_prompt)"
# The sixth phase is asserted where its fixture already lives — see `== TICKET boots one driver ==`
# below, which is the one block that can turn JIRA on. Named here so the count above reads as five
# of six by DESIGN and not as the phase nobody remembered.

# The other half, the house rule: the text of the right branch AND the absence of the wrong one.
# A runner that ADDED the streaming flags without removing the old one satisfies the assertion
# above while handing the CLI two conflicting --output-format values.
assert_eq "and no phase is left on the single-blob format" "0" \
  "$(grep -c -- '--output-format json' <<< "$argv")"

# --- every phase may read the kit templates, and only read them -------------
# The boot prompt above orders every phase to start from $SDD_HOME/templates/, and under
# `--permission-mode acceptEdits --allowedTools Bash` the harness DENIES a Read outside the target
# repo — measured 2026-10-20 in Claude Code 2.1.296 and again in 2.1.304 (ADR 0019): the session
# either reads it through Bash, works from memory, or stops. The runner appends a read-only rule,
# `Read(/<physical SDD_HOME>/templates/**)`, as arguments of their own right after the
# `--allowedTools` value. `--add-dir` would read too, and would also let the session WRITE the kit.
#
# Per block, so a red names the phase. Three things in one verdict: the first argument after the
# value is the rule; every further argument of the list is a `Read(` rule (never Edit/Write); and
# the line carries no --add-dir. The path is the PHYSICAL kit home, as _resolve_self computes it
# (`cd -P`), never $ROOT, which is logical. The argv is printed through `%q`, so the rule is
# compared escaped — and read through ENVIRON, because `awk -v` would eat the backslashes.
# The scan starts at the LAST `--model` field: the boot prompt rides on the same line, word by word
# inside its `$'…'`, and a prompt that ever said "--add-dir" must not answer for the flags.
echo "== every phase may read the kit templates, and only read them =="
kit_home_phys="$(CDPATH='' cd -P "${SDD%/bin/sdd}" && pwd)"
read_rules_of() { # read_rules_of <argv> — <phase>=ok|no-rule|not-read-only:<arg>|add-dir per block
  want="$(printf '%q' "Read(/$kit_home_phys/templates/**)")" awk '
    /^--- DRY RUN: phase .* ---$/ { blk = $5; next }
    blk != "" && / claude -p / {
      k = 0; for (i = 1; i <= NF; i++) if ($i == "--model") k = i
      v = "no-allowedTools"
      for (i = k; k && i <= NF; i++) if ($i == "--allowedTools") {
        v = ($(i + 2) == ENVIRON["want"]) ? "ok" : "no-rule"
        for (j = i + 2; j <= NF && substr($j, 1, 2) != "--"; j++)
          if (index($j, "Read\\(") != 1) v = "not-read-only:" $j
        break
      }
      for (i = k; k && i <= NF; i++) if ($i == "--add-dir") v = "add-dir"
      print blk "=" v; blk = ""
    }
  ' <<< "$1"
}
assert_eq "every phase may read the kit templates, and only read them" \
  "$(printf '%s\n' EXEC=ok QA:close=ok REVIEW=ok DOCS=ok PR=ok)" "$(read_rules_of "$argv")"

# --- READ_EXTRA: the project declares the skill directories, read-only ------
# A skill keeps its references under ~/.claude/, outside the target repo, and the kit cannot know
# where (ADR 0019 §2). The project declares the directories in READ_EXTRA; kit_read_rules turns each
# into the same read-only rule as the templates' and, when `readlink -f` differs, adds the resolved
# target's rule too — the harness checks the path asked for AND the resolved one (a symlinked skill
# needed both rules, 2.1.304). It also measures the resolved branch of the templates' rule, which is
# the same line of kit_read_rules and had no fixture that symlinks.
#
# Three entries, four rules expected: a real directory, a symlink to a real one, and a symlink to
# a directory whose name is not literal. The last one keeps its own rule (its name IS literal) and
# gets no rule for its target: `odd[1]` is a bracket expression to the harness, and its rule would
# grant `odd1/` while still denying `odd[1]/`. The whole list is compared, in order, so a target
# emitted unchecked is a red here too.
#
# A DIFFERENTIAL over two runs: with the key, the templates' rule and the four; without it (the
# projection at the top of this file), the templates' rule alone. A runner that stamps the same
# rules on every run satisfies neither half. The value is written `$SDD_RX_FIX/…` in the config and
# the variable is exported, the way a target writes `$HOME/…`: what load_config validates and
# kit_read_rules prints is the EXPANDED value. The fixture root is physical (`cd -P`), or a TMPDIR
# behind a symlink would add a resolved rule to every entry.
echo "== READ_EXTRA reaches every phase as a read-only rule, symlink resolved =="
rx_root="$(CDPATH='' cd -P "$SDD_STATE_FIX" && pwd)/rx"
mkdir -p "$rx_root/real" "$rx_root/target" "$rx_root/odd[1]"
# RELATIVE targets, the way `ln -s` is usually typed: a plain `readlink` answers `target`, which is
# no absolute path, and only `readlink -f` gives the rule the harness checks.
ln -s target "$rx_root/link"
ln -s 'odd[1]' "$rx_root/oddlink"
rx_rules_of() { # rx_rules_of <argv> — <phase>=<every argument after the --allowedTools value> per block
  awk '
    /^--- DRY RUN: phase .* ---$/ { blk = $5; next }
    blk != "" && / claude -p / {
      k = 0; for (i = 1; i <= NF; i++) if ($i == "--model") k = i
      v = ""
      for (i = k; k && i <= NF; i++) if ($i == "--allowedTools") {
        for (j = i + 2; j <= NF && substr($j, 1, 2) != "--"; j++) v = v (v == "" ? "" : " ") $j
        break
      }
      print blk "=" v; blk = ""
    }
  ' <<< "$1"
}
rx_want() { # rx_want <dir>... — the five blocks, each carrying the templates rule then one per dir
  local ph d line
  for ph in EXEC QA:close REVIEW DOCS PR; do
    line="$(printf '%q' "Read(/$kit_home_phys/templates/**)")"
    for d in "$@"; do line="$line $(printf '%q' "Read(/$d/**)")"; done
    printf '%s=%s\n' "$ph" "$line"
  done
}
case "$rx_root" in
  /*[!A-Za-z0-9._/-]*) fail "the READ_EXTRA fixture root is a literal path" "letters, digits, . _ - and /" "$rx_root" ;;
esac
# shellcheck disable=SC2016 # the config must carry the variable, not its value
printf 'READ_EXTRA="$SDD_RX_FIX/real $SDD_RX_FIX/link $SDD_RX_FIX/oddlink"\n' >> .sdd/config.sh
rx_argv="$(tr -s ' ' <<< "$( SDD_RX_FIX="$rx_root" "$SDD" run "$MISSION" --dry-run 2>&1 )")"
sed -i '/^READ_EXTRA=/d' .sdd/config.sh
assert_eq "READ_EXTRA reaches every phase as a read-only rule, symlink resolved" \
  "$(rx_want "$rx_root/real" "$rx_root/link" "$rx_root/target" "$rx_root/oddlink")
---
$(rx_want)" \
  "$(rx_rules_of "$rx_argv")
---
$(rx_rules_of "$argv")"

# --- the read-rule lists survive `set -u` on bash 4.0 to 4.3 ----------------
# A door's list of read rules may be EMPTY: a kit path the grammar refuses, with READ_EXTRA empty
# (R5). Under `set -u`, bash 4.0 to 4.3 abort on `"${list[@]}"` of an empty array with `unbound
# variable`, and the kit accepts bash 4 (the version check at the top of bin/sdd). So every door
# expands its list through the `+` guard cmd_preflight already gives probe_agent, and the bare form
# is refused here wherever it reaches the runner (CodeRabbit on PR #315).
#
# STATIC, and that is a limit, not a choice: the world in which the bare form fails — a bash 4.0
# to 4.3 running the runner over an empty list — was not built, because this machine has bash 5.2
# only, which expands an empty list to nothing under either spelling; no dry-run here can go red on
# it. Discover lists filled by either `mapfile -t` or `readarray -t` so new call sites are picked up
# automatically. Comments are read too, so a comment that spells a
# list bare is red, which is the safe side. Loud when the scan reads nothing: fewer than the three
# lists (run_phase, the template probe, sdd close), or a list of which neither spelling is found,
# is red by name, never a vacuous green.
echo "== every read-rule array reaches claude through an expansion that set -u accepts on bash 4.0 too =="
rule_expansions="$(awk '
  { line[NR] = $0 }
  match($0, /(mapfile|readarray) -t [A-Za-z_][A-Za-z0-9_]* < <\([a-z_]+_rules\)/) {
    split(substr($0, RSTART, RLENGTH), fields, " ")
    lists[fields[3]] = 1
  }
  END {
    for (n in lists) {
      found++; guarded = 0; bare = 0
      g = "${" n "[@]+\"${" n "[@]}\"}"; b = "${" n "[@]"
      for (i = 1; i <= NR; i++) {
        t = line[i]
        while ((p = index(t, g)) > 0) { guarded++; t = substr(t, 1, p - 1) substr(t, p + length(g)) }
        if (index(t, b) > 0) { bare++; print n ": bare expansion at bin/sdd:" i }
      }
      if (guarded + bare == 0) print n ": no expansion of it found, guarded or bare, so the site this scan reads is gone"
    }
    if (found < 3) print "only " found + 0 " read-rule list(s) found, want 3 (run_phase, the template probe, sdd close)"
  }
' "$ROOT/bin/sdd" | sort)"
assert_eq "every read-rule array reaches claude through an expansion that set -u accepts on bash 4.0 too" \
  "" "$rule_expansions"

# --- the damage cap is per phase -------------------------------------------
# One global ceiling priced every phase as if they cost the same. They do not: a REVIEW round with
# the `codereview` skill and a QA walk are the expensive ones, and a PR body assembled from
# finished handoffs is mechanical. A single number is therefore either too low for REVIEW (the
# session dies mid-round and the money is spent with nothing to show) or too high for PR (the cap
# stops capping anything).
#
# Read off the REAL argv of the projection, which is the only place in this suite where the flags
# the CLI would receive are visible — a stub answers regardless of what it was handed.
budget_of() {
  awk -v want="$1" '
    /^--- DRY RUN: phase .* ---$/ { blk = $5; next }
    blk == want {
      for (i = 1; i <= NF; i++) if ($i == "--max-budget-usd") { print $(i + 1); exit }
    }
  ' <<< "$argv"
}

echo "== the damage cap is per phase =="
# The headline pair: the most expensive phase and the cheapest, in ONE assertion, so a resolver
# that echoes the same number for everything cannot satisfy it whatever that number is.
assert_eq "REVIEW carries --max-budget-usd 40 while PR carries 15" \
  "40 15" "$(budget_of REVIEW) $(budget_of PR)"
# And the rest of the case arm, so the two keys that are neither the global nor REVIEW are covered
# by something. DOCS falls through to the global on purpose: it is one write of documentation.
assert_eq "EXEC and QA carry their own ceiling, DOCS falls back to the global" \
  "25 25 15" "$(budget_of EXEC) $(budget_of QA:close) $(budget_of DOCS)"

# --- the effort is the kit's, per phase ------------------------------------
# The runner pinned `--model` per phase and never `--effort`, so a phase ran at whatever effort the
# machine resolved: the human's `effortLevel`, a per-model `modelSettings` entry, or an effort
# variable inherited from the shell that launched `sdd run` — and the stream never says which
# (`per_turn_effort_active:true` is all it carries). EFFORT_<PHASE> mirrors MODEL_<PHASE>: empty
# means "the human's settings decide", a value is passed as `--effort` to that phase alone.
#
# Read off the REAL argv, like the budget above: a stub answers whatever it is handed.
effort_of() { # effort_of <argv> <phase> — the value after --effort in that block, or "-" when absent
  awk -v want="$2" '
    /^--- DRY RUN: phase .* ---$/ { blk = $5; next }
    blk == want && / claude -p / {
      for (i = 1; i <= NF; i++) if ($i == "--effort") { print $(i + 1); found = 1; exit }
    }
    END { if (!found) print "-" }
  ' <<< "$1"
}

echo "== the effort is the kit's, per phase =="
# The default half: no EFFORT_* in the config ⇒ no phase is handed a flag. Five blocks read, so a
# resolver that stamps one value everywhere cannot pass by accident.
assert_eq "with no EFFORT_* configured, no phase carries --effort" \
  "- - - - -" \
  "$(effort_of "$argv" EXEC) $(effort_of "$argv" QA:close) $(effort_of "$argv" REVIEW) $(effort_of "$argv" DOCS) $(effort_of "$argv" PR)"

# The configured half, in ONE assertion: a set key reaches its own phase, the PR phase answers to
# EFFORT_PUBLISH (the same name MODEL_PUBLISH uses), and an unset key leaves its phase alone.
printf 'EFFORT_EXEC="xhigh"\nEFFORT_PUBLISH="low"\n' >> .sdd/config.sh
effort_argv="$(tr -s ' ' <<< "$( "$SDD" run "$MISSION" --dry-run 2>&1 )")"
assert_eq "EFFORT_EXEC reaches EXEC, EFFORT_PUBLISH reaches PR, and an unset key adds nothing" \
  "xhigh - low" \
  "$(effort_of "$effort_argv" EXEC) $(effort_of "$effort_argv" REVIEW) $(effort_of "$effort_argv" PR)"

# A value the CLI would reject — or accept and misuse — fails in load_config, before any session
# is paid for. `ultracode` is the tempting one: `claude --effort` takes it, but it is a session
# setting that orchestrates workflows, not an effort level, and a headless phase must not start one.
sed -i '/^EFFORT_/d' .sdd/config.sh
printf 'EFFORT_REVIEW="ultracode"\n' >> .sdd/config.sh
bad_out="$( "$SDD" run "$MISSION" --dry-run 2>&1 )"; bad_rc=$?
sed -i '/^EFFORT_/d' .sdd/config.sh
assert_eq "an effort outside low|medium|high|xhigh|max|auto stops the run and names the key and the value" \
  "rc:nonzero key:1 value:1" \
  "rc:$([ "$bad_rc" -ne 0 ] && echo nonzero || echo zero) key:$(grep -c 'EFFORT_REVIEW' <<< "$bad_out") value:$(grep -c "'ultracode'" <<< "$bad_out")"

# --- the REVIEW session is told which hat it wears -------------------------
# Since `20260901-o-revisor-so-acha` the reviewer FINDS and the executor FIXES. The whole contract
# travels in the boot prompt — `phase_task REVIEW` plus `phase_extra REVIEW` — and the projection is
# the only place in this suite where that prompt is readable as text: every other path either stubs
# the session away or reads the artifact the session left behind.
#
# Both halves are asserted, and the second is the load-bearing one. A runner that ADDED the sentence
# about `R<n>` increments while leaving `review and fix, INSIDE this session` in place satisfies a
# presence-only assertion and still orders the session to do exactly what this mission removed —
# the same shape as `--output-format json` surviving next to the streaming flags above.
prompt_of() { # prompt_of <phase> — the "  │ " boot-prompt block the projection prints for <phase>
  awk -v want="$1" '
    /^--- DRY RUN: phase .* ---$/ { blk = $5; next }
    blk == want && /^  │ / { print }
  ' <<< "$out"
}
echo "== the REVIEW boot prompt carries the contract of the phase =="
review_prompt="$(prompt_of REVIEW)"
# Anti-vacuity: with an empty block the `grep -q` below answers "the old sentence is absent" and the
# assertion passes while having read nothing at all — the fail-open this floor exists to refuse.
if [ -n "$review_prompt" ]; then
  pass "the projection prints a REVIEW boot prompt for the assertion below to read"
else
  fail "the projection prints a REVIEW boot prompt" "a non-empty prompt block" "nothing"
fi
if grep -q 'R<n> increment' <<< "$review_prompt"; then
  if grep -q 'review and fix, INSIDE' <<< "$review_prompt"; then
    fail "the REVIEW boot prompt sends findings to R increments and never fixes in-session" \
         "no order to fix in-session" "the prompt still says 'review and fix, INSIDE'"
  else
    pass "the REVIEW boot prompt sends findings to R increments and never fixes in-session"
  fi
else
  fail "the REVIEW boot prompt sends findings to R increments and never fixes in-session" \
       "a prompt naming the R<n> increment the finding becomes" "no mention of an R<n> increment"
fi
# ADR 0023: the fixture mission has no round on disk, so review_base_line answers "full — no earlier
# round" and the prompt has to say so — the delta world is in check-gates.sh, which writes rounds.
if grep -qF 'FULL round (no earlier round)' <<< "$review_prompt"; then
  pass "the REVIEW boot prompt of a first round orders a full review and says why"
else
  fail "the REVIEW boot prompt of a first round orders a full review and says why" \
       "a line 'This is a FULL round (no earlier round): …'" "no FULL round line"
fi

echo "== the turn rule reaches every phase, from one definition =="
# Measured 2026-09-02 (20260902-o-rascunho-legado-fala-cru, phase PR): two sdd-publisher sessions
# ended the turn "waiting for the background task to finish". In `claude -p` ending the turn ends
# the session, so the disk never moved, and the rule saying exactly that lived in ONE of the seven
# agents (sdd-reviewer.md). It now lives in boot_prompt(), once — L3 of the 2026-09-03 audit — and
# this probe reads it in EVERY projected phase instead of in the one that already had it. Counted
# per phase and compared as a pair, so "5 phases, 4 hits" fails by name rather than by absence.
# #234 rides the same definition: a process the session starts in the background joins the
# pipeline's family and holds `sdd run` and the checkout until it dies (measured on sales_quote, a QA
# that relaunched the human's backend with `nohup … &`), and a process it did not start is not its
# to stop. Two phrases, one per half, counted per phase like the rule they extend.
turn_phases=0; turn_hits=0; bg_hits=0; own_hits=0; date_hits=0
while IFS= read -r ph; do
  [ -n "$ph" ] || continue
  turn_phases=$((turn_phases + 1))
  ph_prompt="$(prompt_of "$ph")"
  if grep -q 'Never end the turn with a command' <<< "$ph_prompt"; then
    turn_hits=$((turn_hits + 1))
  fi
  if grep -q "joins the pipeline's family" <<< "$ph_prompt"; then
    bg_hits=$((bg_hits + 1))
  fi
  if grep -q 'Never stop or restart a process you did not' <<< "$ph_prompt"; then
    own_hits=$((own_hits + 1))
  fi
  if grep -q 'comes from .date' <<< "$ph_prompt"; then
    date_hits=$((date_hits + 1))
  fi
done <<< "$(awk '/^--- DRY RUN: phase .* ---$/ { print $5 }' <<< "$out")"
assert_eq "the turn rule is in the boot prompt of every projected phase (one definition, five readers)" \
  "5 5" "$turn_phases $turn_hits"
assert_eq "every projected phase is told a background process holds the run, and one it did not start is not its own" \
  "5 5 5" "$turn_phases $bg_hits $own_hits"
# Item (j) of 20261012-a-rota-da-qa: in L4 the 10-ticket.md said 12:10 for a session at 17:03 and the
# 45-docs.md 18:10 for one at 18:02 — no hat and no boot said a timestamp comes from the clock.
assert_eq "every projected phase is told that a timestamp it writes comes from date" \
  "5 5" "$turn_phases $date_hits"

# --- OUTPUT_LANG reaches the boot prompt -----------------------------------
# Anchored on the VALUE of the key, never on the prose of the prompt: the runner text is English
# and the artifacts may be in any language, and an assertion tied to the prose would die at the
# first translation. An assertion that only survives its own commit is not a sensor — it is
# decoration with an expiry date.
echo "== OUTPUT_LANG =="
# Reuses the projection above: it is the SAME invocation, with the key absent from the fixture
# config.
if grep -q 'pt-BR' <<< "$out"; then
  fail "with no OUTPUT_LANG the prompt says nothing about language" "no mention of a language" "pt-BR mentioned"
else
  pass "with no OUTPUT_LANG the prompt says nothing about language (the state of every installed repo)"
fi

echo 'OUTPUT_LANG="pt-BR"' >> .sdd/config.sh
out_lang="$( "$SDD" run "$MISSION" --dry-run 2>&1 )"
if grep -q 'pt-BR' <<< "$out_lang"; then
  pass "with OUTPUT_LANG the boot prompt carries the requested language"
else
  fail "with OUTPUT_LANG the boot prompt carries the requested language" \
       "prompt quoting pt-BR" "prompt with no language mention"
fi
# Restores the fixture byte for byte: the clean-working-tree assertions below depend on it.
sed -i '/^OUTPUT_LANG=/d' .sdd/config.sh
assert_eq "the fixture comes back clean after the language test" "" "$(git status --porcelain)"

# --- --phase still prints only the phase asked for -------------------------
echo "== --phase <PHASE> =="
out1="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
# QA is three sessions derived from the artifacts (plan → walk → close). This fixture has no
# interface to walk (E2E_CMD and APP_URL empty), so the sub-step is `close`: sdd-qa judges whether
# the diff is user-visible and, when it is not, writes `qa: skipped`.
assert_eq "--phase QA prints only the current sub-step" "QA:close=sdd-qa" "$(printf '%s\n' "$out1" | projected)"

# --- the QA sub-step changes with the existence of an interface ------------
echo "== QA sub-step derived from the artifacts =="
# With E2E_CMD set and no charter in the tree, the cycle starts at planning — driven by the
# qa-report skill through the literal slash, hence with no kit agent.
sed -i 's|^E2E_CMD=""|E2E_CMD="true"|' .sdd/config.sh
out2="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a project WITH an interface and no charters starts at QA:plan (qa-report skill)" \
  "QA:plan=<none>" "$(printf '%s\n' "$out2" | projected)"
# The dry-run prints the prompt with the "  │ " prefix, so the anchor includes the first line of
# the block — that is where the slash has to be to expand headless.
if grep -q '│ /qa-report docs/qa' <<< "$out2"; then
  pass "the boot prompt starts with the literal /qa-report slash"
else
  fail "QA:plan boot" "prompt starting with /qa-report" "$(grep -m1 '│' <<< "$out2" || echo empty)"
fi
# With a charter AND a closed report, the cycle moves on to closing (sdd-qa). This assertion
# exists because the "report closed" anchor used to live duplicated in the gate and in the
# sub-step: fixed in one place only, the gate accepted it while the sub-step kept ordering another
# execution — the runner re-ran qa-execution indefinitely, at US$ 15 a round. Measured in the
# SQ-97 pilot.
mkdir -p docs/qa/charters docs/qa/reports
printf '# CH-one\n' > docs/qa/charters/CH-one.md
printf -- '# QA Run Report\n- **Started:** 2026-01-01T10:00:00Z · **Status:** closed <!-- in-progress | closed -->\n' \
  > docs/qa/reports/2026-01-01-fixture.md
out3="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "with a charter and a closed report the sub-step is close (no re-execution)" \
  "QA:close=sdd-qa" "$(printf '%s\n' "$out3" | projected)"

# S11 had a legacy bug registry but no browser config. QA:close retested a done fix,
# while only QA:exec was allowed to record the result. The two routes reach the same hat
# for closing, so the prompt must grant the offline responsibility only on that route.
offline_retest_instruction='Record a passing offline retest as verified in the linked bug'
assert_eq "only the offline QA close prompt assigns the registry retest to sdd-qa" "1 0" \
  "$(out="$out1" prompt_of QA:close | grep -cF "$offline_retest_instruction") $(out="$out3" prompt_of QA:close | grep -cF "$offline_retest_instruction")"

# And a report that is still OPEN has to order execution again — otherwise the assertion above
# would pass by vacuity, approving anything.
sed -i 's/\*\*Status:\*\* closed/**Status:** in-progress/' docs/qa/reports/2026-01-01-fixture.md
out4="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "an in-progress report goes back to the exec sub-step" \
  "QA:exec=<none>" "$(printf '%s\n' "$out4" | projected)"

# A plan that declares `qa: skipped` (the grill decided QA does not apply) goes straight to
# sdd-qa, which confirms the diff and writes the handoff: with an interface, the sub-step used to
# answer exec here, and the only way to `skipped` was the operator's ritual by hand. Same world as
# above (charter, report still open), so the answer moves only by the key. The control keeps the
# key literal: any other spelling is the route of today, because a loose reading would skip a
# real QA and fail open.
sed -i 's/^aprovacao: auto$/&\nqa: skipped/' "$MDIR/00-missao.md"
out4s="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a plan that declares qa: skipped goes straight to QA:close with an interface" \
  "QA:close=sdd-qa" "$(printf '%s\n' "$out4s" | projected)"
sed -i 's|^E2E_CMD="true"|E2E_CMD=""|' .sdd/config.sh
out4s_offline="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "an offline QA skip carries no registry retest instruction" \
  "0" "$(out="$out4s_offline" prompt_of QA:close | grep -cF "$offline_retest_instruction")"
sed -i 's|^E2E_CMD=""|E2E_CMD="true"|' .sdd/config.sh
sed -i 's/^qa: skipped$/qa: Skipped/' "$MDIR/00-missao.md"
out4m="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a misspelt qa: Skipped keeps the route of today" \
  "QA:exec=<none>" "$(printf '%s\n' "$out4m" | projected)"
git checkout -q -- "$MDIR/00-missao.md"

# And a closed report that the MISSION BRANCH did not add orders execution too: it is some other
# mission's QA (measured in SQ-146, where the sub-step answered `close` on SQ-143's report and the
# QA skills never ran). Charter and report land on the base, a mission branch is cut with one
# commit, and the sub-step must not close. The dry-run does not switch branches, so the checkout is
# done here by hand. Only docs/qa is committed: the modified config (E2E_CMD) is the next block's.
sed -i 's/\*\*Status:\*\* in-progress/**Status:** closed/' docs/qa/reports/2026-01-01-fixture.md
git add docs/qa && git commit -qm "chore: a closed report on the base" >/dev/null
git checkout -q -b missao/dry-run-report-owner
git commit -q --allow-empty -m "chore: the mission's first commit"
out5="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a report from before the mission branch does not close the QA sub-step" \
  "QA:exec=<none>" "$(printf '%s\n' "$out5" | projected)"
git checkout -q main
git branch -q -D missao/dry-run-report-owner

# --- the retest: a done F<n> after the closed report sends QA back to exec (ADR 0018 §2) ---------
# A fix increment changes the code the walk judged; until the mission's report is REWRITTEN after
# the fix, the walk did not see it. Rewritten is two facts at once: the bytes HEAD has are no
# version the report had up to the fix, and the first commit after the fix that carries them is
# not a merge. Each world below holds one half against one sabotage (the mutants name the world).
# Every report here is `closed`: an open one sends the sub-step to exec by itself, and the assertion
# would pass by the regime of the fixture, never by the rule it names.
# In main the range is empty, so mission_qa_report reads the newest report (sort -V on the name).
retest_base="$(git rev-parse HEAD)"
RETEST_REPORT=docs/qa/reports/2026-01-02-retest.md
f1_row() { # f1_row <status> <commit> — the one F1 row of the fixture checkpoint, uncommitted
  sed -i '/^| F1 | /d' "$MDIR/checkpoint.md"
  printf '| F1 | the fix | `true` → 0 | %s | %s |\n' "$1" "$2" >> "$MDIR/checkpoint.md"
}
qa_step() { "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 | projected; }
printf -- '# QA Run Report\n- **Started:** 2026-01-02T10:00:00Z · **Status:** closed <!-- in-progress | closed -->\n' \
  > "$RETEST_REPORT"
git add docs/qa && git commit -qm "chore: the mission's report, first closed version"
retest_v1="$(git rev-parse HEAD)"
printf -- '- journey A walked\n' >> "$RETEST_REPORT"
git add docs/qa && git commit -qm "chore: the mission's report, second closed version"
git commit -q --allow-empty -m "fix: F1"
retest_fix="$(git rev-parse --short HEAD)"
f1_row "pending" "—"
assert_eq "a pending fix increment does not reopen the walk" "QA:close=sdd-qa" "$(qa_step)"
f1_row "done" "$retest_fix"
out_r3="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a fix increment done after the closed report sends QA back to exec for the retest" \
  "QA:exec=<none>" "$(printf '%s\n' "$out_r3" | projected)"
# The boot of that projection carries the retest in the task: an empty block refuses, like the
# REVIEW block above, because a grep over nothing answers "absent" for every sentence.
retest_boot="$(out="$out_r3" prompt_of QA:exec)"
if [ -n "$retest_boot" ] && grep -qF 'retest the fixed bugs' <<< "$retest_boot"; then
  pass "the retest boot tells the session to retest the fixed bugs"
else
  fail "the retest boot tells the session to retest the fixed bugs" \
       "a QA:exec boot block quoting 'retest the fixed bugs'" "${retest_boot:-no QA:exec boot block}"
fi
if grep -qF "retest the affected journey from the matching entry in 30-handoff-qa.md" <<< "$retest_boot"; then
  pass "the browser retest boot can replay an F increment that points to the QA handoff"
else
  fail "the browser retest boot can replay an F increment that points to the QA handoff" \
       "a QA:exec instruction naming the matching entry in 30-handoff-qa.md" "$retest_boot"
fi
# A version from before the fix, restored by an ordinary commit after it: new commit, old bytes.
git checkout -q "$retest_v1" -- "$RETEST_REPORT"
git commit -qm "chore: the first version of the report comes back"
assert_eq "a pre-fix version restored after the fix is not the retest" "QA:exec=<none>" "$(qa_step)"
git revert --no-edit HEAD >/dev/null
# A report a merge brings in after the fix: cut before the fix, named to order AFTER the mission's
# report, so with the empty range it becomes the one the sub-step reads.
MERGED_REPORT=docs/qa/reports/2026-01-03-merged.md
git checkout -q -b missao/dry-run-retest-merge "$retest_fix~1"
printf -- '# QA Run Report\n- **Started:** 2026-01-03T10:00:00Z · **Status:** closed <!-- in-progress | closed -->\n' \
  > "$MERGED_REPORT"
git add docs/qa && git commit -qm "chore: a report on a branch cut before the fix"
git checkout -q main
git merge -q --no-ff --no-edit missao/dry-run-retest-merge >/dev/null
assert_eq "a report a merge brings in after the fix is not the retest" "QA:exec=<none>" "$(qa_step)"
printf -- '- the fixed bug retested\n' >> "$MERGED_REPORT"
git add docs/qa && git commit -qm "chore: the report rewritten after the fix"
assert_eq "a report committed after the fix closes the retest" "QA:close=sdd-qa" "$(qa_step)"
# Codex on PR #247 (10th round): the edit reverted brings the bytes back to what the merge wrote.
git revert --no-edit HEAD >/dev/null
assert_eq "a report edit reverted after the fix is not the retest" "QA:exec=<none>" "$(qa_step)"
# Codex on PR #247 (12th round): a merge changes the report, an ordinary edit follows and is
# reverted. A commit with no merge touched the path and the bytes differ from the fix's, yet the
# only change left came from the merge.
git checkout -q missao/dry-run-retest-merge
printf -- '# QA Run Report\n- **Started:** 2026-01-03T10:00:00Z · **Status:** closed <!-- in-progress | closed -->\nB\n' \
  > "$MERGED_REPORT"
git add docs/qa && git commit -qm "chore: the branch changes the report to B"
git checkout -q main
git merge -q --no-ff --no-edit missao/dry-run-retest-merge >/dev/null
printf -- '- one more line\n' >> "$MERGED_REPORT"
git add docs/qa && git commit -qm "chore: an edit after the merge"
git revert --no-edit HEAD >/dev/null
assert_eq "a report a merge changed after the fix is not the retest, even after an edit and its revert" \
  "QA:exec=<none>" "$(qa_step)"
git branch -q -D missao/dry-run-retest-merge
# CodeRabbit on PR #247: the path read is the MISSION's report, never the directory. On a mission
# branch the report the branch added is the mission's; an ordinary commit after the fix that edits a
# base report (another mission's: editing gives no ownership) touches reports/ and is not the retest.
git checkout -q -b missao/dry-run-retest-owner
printf -- '# QA Run Report\n- **Started:** 2026-01-04T10:00:00Z · **Status:** closed <!-- in-progress | closed -->\n' \
  > docs/qa/reports/2026-01-04-mission.md
git add docs/qa && git commit -qm "chore: the mission's own report"
git commit -q --allow-empty -m "fix: F1 on the mission branch"
f1_row "done" "$(git rev-parse --short HEAD)"
printf -- '- touched by this branch\n' >> docs/qa/reports/2026-01-01-fixture.md
git add docs/qa && git commit -qm "chore: an edit to another mission's report"
assert_eq "another mission's report touched after the fix is not the retest" "QA:exec=<none>" "$(qa_step)"
git checkout -q main
git branch -q -D missao/dry-run-retest-owner
git checkout -q -- "$MDIR/checkpoint.md"
# Mixed reset to the commit before the world: the working tree keeps the modified config, and the
# report files the world left behind go with docs/qa below.
git reset -q "$retest_base"

review_route_fails="$fails"
review_route_base="$(git rev-parse HEAD)"
review_route_report=docs/qa/reports/2030-01-01-review.md
review_route_note="$MDIR/review-qa-fixture.md"
cp docs/qa/reports/2026-01-01-fixture.md "$review_route_report"
git add -- "$review_route_report" && git commit -qm 'chore: close the report before review corrections'
printf 'Review evidence\n' > "$review_route_note"
git add -- "$review_route_note" && git commit -qm 'docs: update a mission note'
printf '| R1 | A mission note | `true` → 0 | done | %s |\n' "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"
assert_eq 'a handoff-only correction keeps QA at close' 'QA:close=sdd-qa' "$(qa_step)"
aliased_route="$( "$SDD" run "/$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq 'a leading slash keeps the handoff-only correction at QA close' 'QA:close=sdd-qa' \
  "$(projected <<< "$aliased_route")"

git mv -- "$review_route_note" review-route.txt
git commit -qm 'fix: move a file out of the mission directory'
assert_eq 'a later source change reopens QA with only the handoff correction recorded' 'QA:exec=<none>' "$(qa_step)"
printf '| R2 | A path moves beyond the handoff | `true` → 0 | done | %s |\n' \
  "$(git rev-parse --short HEAD)" >> "$MDIR/checkpoint.md"
review_route_out="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq 'a path moved out of the mission directory reopens the walk' 'QA:exec=<none>' \
  "$(projected <<< "$review_route_out")"
review_route_boot="$(out="$review_route_out" prompt_of QA:exec)"
assert_eq 'the walk after a review fix retests the affected journeys' '1' \
  "$(grep -cF 'retest the affected journeys' <<< "$review_route_boot")"

sed -i '/^aprovacao:/a qa: skipped' "$MDIR/00-missao.md"
assert_eq 'a plan that skips QA rechecks its decision at close' 'QA:close=sdd-qa' "$(qa_step)"
sed -i '/^qa: skipped$/d' "$MDIR/00-missao.md"
printf -- '- Review correction retested\n' >> "$review_route_report"
git add -- "$review_route_report" && git commit -qm 'chore: retest the corrected journey'
assert_eq 'a retest after the review correction restores QA close' 'QA:close=sdd-qa' "$(qa_step)"
printf 'A follow-up change after the retest\n' >> review-route.txt
git add -- review-route.txt && git commit -qm 'fix: change the candidate after the review retest'
assert_eq 'a new candidate after a completed retest reopens QA' 'QA:exec=<none>' "$(qa_step)"
git revert --no-edit HEAD >/dev/null
assert_eq 'restoring the assessed tree keeps the completed retest' 'QA:close=sdd-qa' "$(qa_step)"
assert_eq 'review corrections reopen the affected QA route' "$review_route_fails" "$fails"
assert_eq 'review freshness uses the normalized candidate' "$review_route_fails" "$fails"
assert_eq 'review freshness rechecks the candidate after a retest' "$review_route_fails" "$fails"

git reset -q "$review_route_base"
git checkout -q -- "$MDIR/checkpoint.md"
rm -f -- "$review_route_report" review-route.txt

# Mixed reset: the index and HEAD go back, the working tree keeps the modified config.
git reset -q HEAD~1
rm -rf docs/qa/charters docs/qa/reports

# --- E2E_DIR reaches the session that writes into it -----------------------
# `: "${E2E_DIR:=e2e}"` was the ONLY occurrence of the key in the whole runner: no gate consulted
# it and no prompt carried it, while agents/sdd-qa.md tells the session to commit its new specs to
# `<E2E_DIR>/`. Changing the key therefore did not change where the specs land, and the coincidence
# between the default (`e2e`) and the convention most repos already follow is exactly what hid it:
# a session that guesses right is indistinguishable from a session that was told.
#
# So the fixture sets a value the default CANNOT produce. An assertion written against `e2e` would
# be green on a runner that hardcoded the string and never read the key at all — the same shape as
# a fixture whose regime happens to satisfy the property by accident.
echo "== E2E_DIR reaches the boot prompt =="
sed -i '/^E2E_DIR=/d' .sdd/config.sh
printf 'E2E_DIR="tests/browser"\n' >> .sdd/config.sh
out_dir="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
in_prompt() { grep -c "^  │ .*$1" <<< "$2" ; }
assert_eq "the QA prompt names E2E_DIR, with the value the config declared and not the default" \
  "1 0" "$(in_prompt 'E2E_DIR="tests/browser"' "$out_dir") $(in_prompt 'E2E_DIR="e2e"' "$out_dir")"
sed -i '/^E2E_DIR=/d' .sdd/config.sh

sed -i 's|^E2E_CMD="true"|E2E_CMD=""|' .sdd/config.sh

# The other half, and the one that keeps the line from becoming noise: a project with no interface
# writes no specs, so a key about where specs go has nothing to say to it. Same reason E2E_CMD
# itself is guarded on that line. Without this, the fix would push a `E2E_DIR="e2e"` nobody asked
# for into the boot prompt of every phase of every backend repo.
out_nodir="$( "$SDD" run "$MISSION" --dry-run --phase QA 2>&1 )"
assert_eq "a project with no interface is not told about a spec directory it has no specs for" \
  "0" "$(in_prompt 'E2E_DIR' "$out_nodir")"

# --- TICKET boots ONE driver, not two --------------------------------------
# `phase_agent`'s own invariant, written above it in bin/sdd: an agent and a slash are two system
# prompts fighting over one session, which is noise and not reinforcement. Every other phase obeys
# it — the QA sub-steps driven by a skill answer `<none>`. TICKET declared BOTH: the `sdd-publisher`
# agent AND a prepended `/ticket open`. The slash is what goes: the `ticket` skill has no
# `disable-model-invocation`, so it does not need to be the first line of the prompt to load, and
# agents/sdd-ticket.md already instructs the session to invoke it.
#
# Differential, and both halves are needed: the agent alone would pass on a runner that also kept
# the slash, and the absent slash alone would pass on a runner that booted TICKET with no driver at
# all.
echo "== TICKET boots one driver =="
sed -i 's|^JIRA_ENABLED=false|JIRA_ENABLED=true|' .sdd/config.sh
printf 'PROJECT=FX\nBOARD=1\n' > .jira-project
outt="$( "$SDD" run "$MISSION" --dry-run --phase TICKET 2>&1 )"
assert_eq "TICKET boots the agent without a prepended slash" \
  "TICKET=sdd-ticket" "$(printf '%s\n' "$outt" | projected)"
if grep -q '│ /ticket open' <<< "$outt"; then
  fail "the TICKET boot prompt does not open with a slash" \
       "no '/ticket open' first line" "$(grep -m1 '│' <<< "$outt")"
else
  pass "the TICKET boot prompt does not open with a slash"
fi
# The sixth phase of the templates-path assertion above. TICKET shares the boot prompt's `cat <<EOF`
# with the other five, which is exactly why it needs its own line: a TICKET-specific early return
# or override — and TICKET is the one phase with a branch of its own right before that block — would
# take the path away here and nowhere else, and the five-phase projection would go on saying yes.
assert_eq "and TICKET, the sixth phase, is handed the same resolvable templates path" \
  "TICKET=yes" "$(printf '%s\n' "$outt" | templates_in_prompt)"
sed -i 's|^JIRA_ENABLED=true|JIRA_ENABLED=false|' .sdd/config.sh
rm -f .jira-project
assert_eq "the fixture comes back clean after the TICKET test" "" "$(git status --porcelain)"

# KAIZEN has its own prompt branch and only projects from a kit checkout.
kaizen_kit="$SDD_STATE_FIX/kit"
kaizen_out="$(
  mkdir -p "$kaizen_kit" &&
    cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$kaizen_kit/" &&
    CDPATH='' cd "$kaizen_kit" &&
    git init -q -b main &&
    git add -A &&
    git -c user.name=Fixture -c user.email=fixture@example.com commit -qm "init kit fixture" &&
    ./bin/sdd install >/dev/null &&
    SDD_STATE_DIR="$SDD_STATE_FIX/kaizen" ./bin/sdd kaizen --dry-run 2>&1
)"; kaizen_rc=$?
if [ "$kaizen_rc" -ne 0 ]; then
  fail "the KAIZEN fixture projects without opening a session" "rc 0" "rc $kaizen_rc: $kaizen_out"
fi

turn_out="$out"$'\n'"$out2"$'\n'"$out_r3"$'\n'"$outt"$'\n'"$kaizen_out"
turn_rule_gaps() {
  local ph block witness
  for ph in EXEC QA:plan QA:exec QA:close REVIEW DOCS PR TICKET KAIZEN; do
    block="$(out="$turn_out" prompt_of "$ph")"
    for witness; do
      if ! grep -Fq -- "$witness" <<< "$block"; then
        printf '%s missing %s\n' "$ph" "$witness"
        break
      fi
    done
  done
}
assert_eq "phase prompts carry bash timeout rules" "" "$(turn_rule_gaps \
  '120000 ms by default' '600000 ms at most' 'may exceed 2 min' 'may exceed 10 min' \
  'mktemp -d' '> <output> 2>&1' '> <rcfile>' '$!' 'timeout: 600000' 'timeout 590' \
  'kill -0 <pid>' 'in this same turn' 'status file is still empty or missing' \
  'read both the output and exit status')"
assert_eq "phase prompts require literal removal targets" "" "$(turn_rule_gaps \
  'authorized removal, resolve and verify the path first' 'inspected literal path' \
  'separate from Git operations' 'as the removal target')"

# --- the projection must not write to the mission journal ------------------
# Found by the QA phase of mission 20260814-dry-run-completo: with a `blocked` increment, the
# dry-run escapes through the `cmd_run` Jidoka BEFORE reaching the DRY_RUN block, and that path
# calls `pipeline_log_line` with no guard. Result: a projection — a read command the user runs
# precisely so as NOT to change anything — records a BLOCKED event that never happened in the
# mission's `pipeline.log`, lying in the audit trail. Worse in a freshly installed target repo:
# `sdd install` only puts `.sdd/logs/` in `.gitignore`, so the `pipeline.log` lands as untracked
# and dirties the working tree — and an untracked `pipeline.log` fails `sdd preflight` (not
# `gate_REVIEW` any more: since issue 115 it reads only the round's own files).
# A projection command must not be able to knock down another phase's gate.
echo "== the projection does not write to the mission journal (blocked increment) =="
sed -i 's/| pending |/| blocked |/' "$MDIR/checkpoint.md"
git add -A && git commit -qm "fixture: blocked increment"

before_b="$(tree_snapshot)"
out3="$( "$SDD" run "$MISSION" --dry-run 2>&1 )"; rc3=$?
after_b="$(tree_snapshot)"

# Escalating is the right and honest behaviour: "run this and the line stops". A regression guard
# — this already passed before the finding.
assert_eq "dry-run of a blocked mission escalates with exit 3" "3" "$rc3"
# The exit code alone does not prove the user was TOLD the reason. Without this assertion,
# breaking the escalation message went unnoticed here (verified by mutation: changing the text of
# `bad "BLOCKED in EXEC — …"` left this whole file green) — and that message is exactly what
# answers "what happens if I run this?", the question the dry-run exists to answer.
if grep -q 'BLOCKED in EXEC' <<< "$out3"; then
  pass "the projection EXPLAINS the escalation (the 'BLOCKED in EXEC' message)"
else
  fail "dry-run escalation message" "output containing 'BLOCKED in EXEC'" \
    "$(printf '%s\n' "$out3" | tail -3 | tr '\n' ' ')"
fi
# The Red of the finding: the projection must leave no trace on disk, not even on the escalation
# path. The journal lives in `.sdd/logs/<mission>/` (it moved in 53cf63a — it used to be `$MDIR`,
# inside the committed tree, where it dirtied `git status` and knocked down `gate_REVIEW`). This
# assertion has to point at where the runner WRITES today: pointed at the old path it becomes
# decoration — verified by mutation, with the F1 bug reintroduced it stayed green.
assert_eq "a blocked projection does not write the pipeline.log" "" \
  "$( [ -e "$PIPELINE_LOG" ] && echo "pipeline.log created" || true )"
assert_eq "tree identical before and after (blocked path)" "$before_b" "$after_b"
# CAREFUL reading this line: it is NOT the discriminator for F1. `.sdd/logs/` is in the
# `.gitignore` that `sdd install` writes, so `git status --porcelain` is blind to the
# `pipeline.log` — with the F1 bug reintroduced it stays green (verified by mutation). The two
# assertions above are what catch F1. This one guards something different and complementary: that
# the projection dirtied no TRACKED path, which is what would knock down `gate_REVIEW` and
# `sdd preflight`.
assert_eq "the projection dirtied no tracked file (blocked path)" "" "$(git status --porcelain)"

# --- the other side of the guard: the REAL path still writes ---------------
# Every assertion above states that the projection does NOT write. None stated that a real run
# DOES — so inverting the guard (`= "1"` becoming `!= "1"`) would kill the mission journal in
# silence, with the suite green. Writing for real would normally require a `run_phase`, which
# would call claude; the `blocked` escalation path is the exception: it logs and returns 3 BEFORE
# any session, so the real path can be exercised without spending tokens or network.
echo "== the real (non-dry) path still writes to the journal =="
# Deleting first is what makes the assertion causal instead of circumstantial: without it, a
# journal left behind by the projection (exactly what happens if the guard is inverted) would make
# the `[ -e ]` pass for the wrong reason. Verified by mutation — it is what happened in the first
# version of this section, which reported "ok" with the guard inverted.
rm -f "$PIPELINE_LOG"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc4=$?
assert_eq "a real run of a blocked mission escalates with exit 3" "3" "$rc4"
assert_eq "the real path WRITES the pipeline.log in .sdd/logs/<mission>/" "exists" \
  "$( [ -e "$PIPELINE_LOG" ] && echo exists || echo "absent" )"
assert_eq "the recorded event is the BLOCKED one" "1" \
  "$(grep -c 'BLOCKED' "$PIPELINE_LOG" 2>/dev/null || echo 0)"
# The journal is ephemeral by contract: `.sdd/logs/` is in the `.gitignore` that `sdd install`
# writes. If it comes back inside the committed tree, it dirties the working tree and knocks down
# `gate_REVIEW`.
assert_eq "the journal stays OUTSIDE the committed tree" "" "$(git status --porcelain)"
assert_eq "no pipeline.log in docs/handoffs/" "0" \
  "$(find docs/handoffs -name 'pipeline.log' 2>/dev/null | wc -l | tr -d ' ')"

# Now that the journal EXISTS, the F1 assertion gets stronger: the projection must neither create
# nor MODIFY the journal. `tree_snapshot` compares names, not content — only the md5 catches a
# write into a file that already existed, which is the case for any mission that has run for real
# once.
md5_before="$(md5sum "$PIPELINE_LOG" | cut -d' ' -f1)"
"$SDD" run "$MISSION" --dry-run >/dev/null 2>&1
md5_after="$(md5sum "$PIPELINE_LOG" | cut -d' ' -f1)"
assert_eq "the projection does not MODIFY a pre-existing pipeline.log" "$md5_before" "$md5_after"

sed -i 's/| blocked |/| pending |/' "$MDIR/checkpoint.md"

# --- past EXEC's pending: the gates run TEST_CMD for real ----------------------
# Every world above stalls at gate_EXEC's `pending > 0`, which returns BEFORE the gate reaches
# TEST_CMD — so none of them saw the regime where a projection writes something. Past it, each gate
# that runs TEST_CMD leaves .sdd/logs/<mission>/gate-*-test-*.log: accepted and gitignored, and the
# contract docs/pipeline.md states (no session, no mission artifact, no branch switch — the gates
# run for real). This world measures THAT contract, which the old name ("does not touch the disk")
# promised more than; a fixture past EXEC refutes the old promise.
echo "== past EXEC's pending, the projection still touches no mission artifact =="
mdir_md5() { ( cd "$MDIR" && find . -type f -exec md5sum {} + | LC_ALL=C sort ); }
sed -i "s/| pending | — |/| done | $(git rev-parse --short HEAD) |/" "$MDIR/checkpoint.md"
git commit -qam "fixture: I1 done"
art_before="$(mdir_md5)"; snap_before="$(tree_snapshot)"
"$SDD" run "$MISSION" --dry-run >/dev/null 2>&1; rcp=$?
art_after="$(mdir_md5)"; snap_after="$(tree_snapshot)"
new_paths="$(LC_ALL=C comm -13 <(printf '%s\n' "$snap_before") <(printf '%s\n' "$snap_after"))"
gate_log_re="^\./\.sdd/logs/$MISSION/gate-[a-z]+-test-[0-9]{8}-[0-9]{6}-[A-Za-z0-9]+\.log$"
assert_eq "past EXEC: the dry-run still exits 0" "0" "$rcp"
# The witness that this IS the regime the world is named after: with no gate log, the dry-run
# stopped before any TEST_CMD again and the three assertions below would be the ones above.
n_logs="$(grep -cE "$gate_log_re" <<< "$new_paths")"
if [ "${n_logs:-0}" -ge 1 ]; then pass "past EXEC: a gate ran TEST_CMD ($n_logs gate log(s) written)"
else fail "past EXEC: a gate ran TEST_CMD (the world reaches the regime it names)" ">= 1 gate log" "${n_logs:-0}"; fi
assert_eq "past EXEC: every new path is a gate log under .sdd/logs/" "" "$(grep -vE "$gate_log_re" <<< "$new_paths")"
assert_eq "past EXEC: the mission's artifacts are byte-identical" "$art_before" "$art_after"
assert_eq "past EXEC: no tracked path changed" "" "$(git status --porcelain)"
git reset -q --hard HEAD~1

# --- the boot names what a dead session left (item H of TODO.md, second half) ------------------
# In the 3.5c of dotp-remake a session died during the sabotage step and left the mutant applied,
# with its `.bak`, and the next EXEC session was opened over that tree with no word about it. A
# repository of its own, because the fixture above is asserted clean and this one must not be: one
# stream no journal line closed and one modified tracked file. DIFFERENTIAL: the prompt over the
# leftovers against the prompt over the clean tree, which must differ ONLY by added lines — every
# probe above compares whole prompts, and the clean one has to stay what it was. Then a real lap
# (the stub above answers 97 instead of a session): the journal gets a LEFTOVER line before the
# session opens.
echo "== the boot names what a dead session left =="
LB="$SDD_STATE_FIX/leftover-boot"
LBM="20260109-boot-leftovers"
mkdir -p "$LB/docs/handoffs/$LBM"
( cd "$LB" && git init -q -b main && git config user.email "fixture@example.com" && git config user.name "Fixture" \
  && echo content > tracked.txt && "$SDD" install >/dev/null 2>&1 )
printf '%s\n' 'PROJECT_NAME="leftovers"' 'DEFAULT_BRANCH="main"' 'TEST_CMD="true"' 'E2E_CMD=""' \
  'HANDOFF_DIR="docs/handoffs"' 'QA_DOCS_PATH="docs/qa"' 'JIRA_ENABLED=false' \
  'BUDGET_MISSION_USD=150' > "$LB/.sdd/config.sh"
printf -- '---\nmissao: %s\nbranch: main\naprovacao: auto\n---\n# Mission\n' "$LBM" > "$LB/docs/handoffs/$LBM/00-missao.md"
: > "$LB/docs/handoffs/$LBM/01-plano.md"
printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n|---|---|---|---|---|\n| I1 | slice one | `true` → 0 | pending | — |\n' \
  > "$LB/docs/handoffs/$LBM/checkpoint.md"
( cd "$LB" && git add -A && git commit -qm init )
LB_CLEAN="$( cd "$LB" && "$SDD" boot "$LBM" EXEC 2>&1 )" || true
mkdir -p "$LB/.sdd/logs/$LBM"
: > "$LB/.sdd/logs/$LBM/EXEC-20260109-100000-cccc3333.stream.jsonl"
echo changed >> "$LB/tracked.txt"
LB_LEFT="$( cd "$LB" && "$SDD" boot "$LBM" EXEC 2>&1 )" || true
LB_DIFF="$(diff <(printf '%s\n' "$LB_CLEAN") <(printf '%s\n' "$LB_LEFT"))" || true
lb_has() { if grep -qE "$2" <<< "$1"; then printf 1; else printf 0; fi }
assert_eq "the boot prompt names the orphan stream and the dirty tree a dead session left" \
  "clean:0 removed:0 stream:1 dirty:1 look:1" \
  "clean:$(lb_has "$LB_CLEAN" 'did not close') removed:$(lb_has "$LB_DIFF" '^[<|]') stream:$(lb_has "$LB_DIFF" '^> .*EXEC-20260109-100000-cccc3333\.stream\.jsonl') dirty:$(lb_has "$LB_DIFF" '^> .* M tracked\.txt') look:$(lb_has "$LB_DIFF" '^> .*git status.*git diff')"
# Dirt with no orphan stream is not a dead session (R1, from the final review of this branch): a
# session the budget cut, a human's untracked file or an uncommitted install leave the same tree.
# The block then says the tree was not clean, never that a session died, and the rule it gives is
# the narrow one the plan asked for: what belongs to this phase is the session's to finish and
# commit, a .bak or an applied mutant it did not write never is. With the orphan back, the block
# still names the dead session.
mv "$LB/.sdd/logs/$LBM/EXEC-20260109-100000-cccc3333.stream.jsonl" "$SDD_STATE_FIX/cccc3333.aside"
LB_DIRT="$( cd "$LB" && "$SDD" boot "$LBM" EXEC 2>&1 )" || true
mv "$SDD_STATE_FIX/cccc3333.aside" "$LB/.sdd/logs/$LBM/EXEC-20260109-100000-cccc3333.stream.jsonl"
assert_eq "a dirty tree alone is told it was not clean, never that a session died" \
  "dirt-only died:0 not-clean:1 dirty:1 yours:1 foreign:0 · with-orphan died:1 yours:1" \
  "dirt-only died:$(lb_has "$LB_DIRT" 'did not close') not-clean:$(lb_has "$LB_DIRT" '^The tree was not clean when this session opened') dirty:$(lb_has "$LB_DIRT" '^ +M tracked\.txt') yours:$(lb_has "$LB_DIRT" 'belongs to the work of this phase is yours to finish and commit') foreign:$(lb_has "$LB_DIRT" "another session's change") · with-orphan died:$(lb_has "$LB_LEFT" 'did not close') yours:$(lb_has "$LB_LEFT" 'belongs to the work of this phase is yours to finish and commit')"
# The lap is witnessed (the review of this branch): `first-is-before-session` alone prints 1 for a
# journal that never opened a session too, so the lap's rc and its one session line are terms of
# the same assertion. The stub's lap returns 0 and leaves one EXEC line that names a session.
LB_LOG="$LB/.sdd/logs/$LBM/pipeline.log"
printf '%s\n' \
  '2026-01-09T09:00:00Z  QA  session=aaaa1111  cost_usd=12.40  log=QA-20260109-090000-aaaa1111.json' \
  '2026-01-09T09:30:00Z  DOCS  session=bbbb2222  cost_usd=?  log=DOCS-20260109-093000-bbbb2222.json' > "$LB_LOG"
: > "$LB/.sdd/logs/$LBM/DOCS-20260109-093000-bbbb2222.stream.jsonl"
LB_BUDGET_BEFORE="$( cd "$LB" && "$SDD" run "$LBM" --dry-run --max-phases 1 2>&1 )" || true
LB_RC=0
( cd "$LB" && "$SDD" run "$LBM" --max-phases 1 >/dev/null 2>&1 ) || LB_RC=$?
LB_JOURNAL="$(cat "$LB_LOG" 2>/dev/null)" || true
assert_eq "the journal writes LEFTOVER before the session opened over a dead session's leftovers" \
  "lap-rc:0 sessions:1 leftover:1 first-is-before-session:1" \
  "lap-rc:$LB_RC sessions:$(grep -cE '^[^ ]+  EXEC  .*  session=[^ ]' <<< "$LB_JOURNAL") leftover:$(grep -cE '^[^ ]+  LEFTOVER  EXEC  streams=1  dirty=1$' <<< "$LB_JOURNAL") first-is-before-session:$(awk '/  LEFTOVER  /{print (s ? 0 : 1); exit} /  EXEC  .*session=/{s=1}' <<< "$LB_JOURNAL")"
LB_COST_WARNING='^[^ ]+  LEFTOVER-COST  EXEC  .*subtotal may exclude unrecorded cost from interrupted sessions'
assert_eq "an orphan stream adds a cost warning immediately after its LEFTOVER row" "1 1" \
  "$(grep -cE "$LB_COST_WARNING" <<< "$LB_JOURNAL") $(awk -v warning="$LB_COST_WARNING" '
    previous && $0 ~ warning { count++ }
    { previous = /  LEFTOVER  EXEC  streams=1  dirty=1$/ }
    END { print count + 0 }
  ' <<< "$LB_JOURNAL")"
LB_BUDGET_AFTER="$( cd "$LB" && "$SDD" run "$LBM" --dry-run --max-phases 1 2>&1 )" || true
LB_BUDGET_LINE='mission budget: US$ 12.40 of 150 spent so far'
assert_eq "an orphan cost warning preserves the recorded subtotal and unknown cost fields" \
  $'1 1\ncost_usd=12.40\ncost_usd=?\ncost_usd=?' \
  "$(grep -cF "$LB_BUDGET_LINE" <<< "$LB_BUDGET_BEFORE") $(grep -cF "$LB_BUDGET_LINE" <<< "$LB_BUDGET_AFTER")
$(awk '{for (i=1; i<=NF; i++) if ($i ~ /^cost_usd=/) print $i}' <<< "$LB_JOURNAL")"
assert_eq "the mission budget schema documents the interrupted-session gap" "1" \
  "$(grep -cE '^\| `BUDGET_MISSION_USD`.*subtotal.*interrupted session' "$ROOT/config/schema.md")"
# A dead session's stream retires once a later session of the mission closes (the review of this
# branch): nothing ever writes the journal line of a session that died, so without the rule every
# later boot of the mission, every phase, said a session did not close. The lap above is that later
# session, told about the leftovers in its own boot: its stream is newer than the orphan and its line
# cites it. The dirt it did not commit is still told, as a tree that was not clean.
LB_AFTER="$( cd "$LB" && "$SDD" boot "$LBM" EXEC 2>&1 )" || true
assert_eq "a session that closed after the dead one retires its stream, and the dirt left is still told" \
  "died:0 stream:0 not-clean:1 dirty:1" \
  "died:$(lb_has "$LB_AFTER" 'did not close') stream:$(lb_has "$LB_AFTER" 'cccc3333') not-clean:$(lb_has "$LB_AFTER" '^The tree was not clean when this session opened') dirty:$(lb_has "$LB_AFTER" '^ +M tracked\.txt')"
LB_RC=0
( cd "$LB" && "$SDD" run "$LBM" --max-phases 1 >/dev/null 2>&1 ) || LB_RC=$?
assert_eq "a dirty tree with closed or retired streams adds no cost warning" \
  "0 2 1 $(grep -cE "$LB_COST_WARNING" <<< "$LB_JOURNAL")" \
  "$LB_RC $(grep -cE '^[^ ]+  EXEC  .*  session=[^ ]' "$LB_LOG") $(grep -cE '^[^ ]+  LEFTOVER  EXEC  streams=0  dirty=1$' "$LB_LOG") $(grep -cE "$LB_COST_WARNING" "$LB_LOG")"
# A journal that exists and cannot be read cannot say which streams it closed: the boot calls none
# of them an orphan (every one would be a guess, and the stub's session above DID close), keeps the
# dirty paths, and the reader's own complaint stays off stderr — regime 8 of check-autonomy.sh
# measures that channel for the two journal writers. `armed` is the floor: as root the mode is
# ignored and this would be the readable world under another name.
chmod 000 "$LB/.sdd/logs/$LBM/pipeline.log"
LB_ARMED=0
( : < "$LB/.sdd/logs/$LBM/pipeline.log" ) 2>/dev/null || LB_ARMED=1
LB_BLIND_ERR="$SDD_STATE_FIX/leftover-boot.err"
LB_BLIND="$( cd "$LB" && "$SDD" boot "$LBM" EXEC 2>"$LB_BLIND_ERR" )" || true
chmod 644 "$LB/.sdd/logs/$LBM/pipeline.log"
assert_eq "an unreadable journal names no stream an orphan in the boot, and its reader says nothing raw" \
  "armed:1 streams:0 dirty:1 raw:0" \
  "armed:$LB_ARMED streams:$(lb_has "$LB_BLIND" 'stream no journal line closed') dirty:$(lb_has "$LB_BLIND" '^ +M tracked\.txt') raw:$(grep -c 'pipeline\.log' "$LB_BLIND_ERR")"
rm -rf "$LB" "$LB_BLIND_ERR"

# --- the agent mirror missing: link-agents in a worktree, install --force in the main checkout ----
# L4 item 14. The mirrors `sdd link-agents` makes are ignored links of EACH checkout, so a linked
# worktree of an installed target starts without them, and the remedy there is `sdd link-agents`;
# in the main checkout with a mirror gone it is still `sdd install --force`. One repo, the mirrors
# ignored (as link-agents leaves them), two missions: one on main for the main checkout, one on the
# worktree's branch. The real run is stopped by the precondition before the stub claude is reached.
echo "== the remedy for a missing agent mirror depends on the checkout =="
AM="$SDD_STATE_FIX/am-main"; AW="$SDD_STATE_FIX/am-wt"
mkdir -p "$AM"
( cd "$AM" && git init -q -b main && git config user.email "fixture@example.com" \
    && git config user.name "Fixture" && "$SDD" install >/dev/null 2>&1 \
    && cp "$FIX/.sdd/config.sh" .sdd/config.sh \
    && printf '.claude/agents/sdd-*.md\n' >> .gitignore ) >/dev/null 2>&1
for am in main wt; do
  mkdir -p "$AM/docs/handoffs/20260101-am-$am"
  printf -- '---\nmissao: 20260101-am-%s\nbranch: %s\naprovacao: auto\n---\n# Mission\n' "$am" "$am" \
    > "$AM/docs/handoffs/20260101-am-$am/00-missao.md"
  : > "$AM/docs/handoffs/20260101-am-$am/01-plano.md"
  printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n|---|---|---|---|---|\n| I1 | slice | `true` → 0 | pending | — |\n' \
    > "$AM/docs/handoffs/20260101-am-$am/checkpoint.md"
done
( cd "$AM" && git add -A && git commit -qm "fixture" && git worktree add -q -b wt "$AW" ) >/dev/null 2>&1
rm -f "$AM/.claude/agents/sdd-executor.md"
am_mirror="main:$([ -f "$AM/.claude/agents/sdd-qa.md" ] && echo 1 || echo 0) wt:$(find "$AW/.claude/agents" -name 'sdd-*.md' 2>/dev/null | wc -l)"
AM_LINK="run 'sdd link-agents' here"; AM_INST="run 'sdd install --force'"
am_wt_dry="$( cd "$AW" && "$SDD" run 20260101-am-wt --dry-run 2>&1 )" || true
am_wt_run="$( cd "$AW" && "$SDD" run 20260101-am-wt 2>&1 )" || true
am_main_run="$( cd "$AM" && "$SDD" run 20260101-am-main 2>&1 )" || true
assert_eq "sdd run in a linked worktree with no agent mirror names sdd link-agents, in the stop and in the projection" \
  "mirror:main:1 wt:0 dry:1/0 run:1/0 claude:0" \
  "mirror:$am_mirror dry:$(grep -F -- 'agent sdd-executor is not installed' <<< "$am_wt_dry" | grep -cF -- "$AM_LINK")/$(grep -cF -- "$AM_INST" <<< "$am_wt_dry") run:$(grep -F -- 'agent sdd-executor is not installed' <<< "$am_wt_run" | grep -cF -- "$AM_LINK")/$(grep -cF -- "$AM_INST" <<< "$am_wt_run") claude:$(grep -c 'invoked the real claude' <<< "$am_wt_run$am_main_run")"
assert_eq "sdd run in a main checkout with no agent mirror still names sdd install --force" \
  "1/0" "$(grep -F -- 'agent sdd-executor is not installed' <<< "$am_main_run" | grep -cF -- "$AM_INST")/$(grep -cF -- "$AM_LINK" <<< "$am_main_run")"
git -C "$AM" worktree remove --force "$AW" >/dev/null 2>&1; rm -rf "$AM" "$AW"

echo "== the delta REVIEW identifies commits without a completed review increment =="
# A dependency change and an R1 fix enter the same delta. The checkpoint uses the
# short SHA of the fix, so the projection must resolve it before comparing full SHAs.
delta_base="$(git rev-parse HEAD)" || exit 1
printf -- '---\nreviewed_head: %s\n---\n\n# Review r1\n' "$delta_base" \
  > "$MDIR/40-review-r1.md" || exit 1
git add -- "$MDIR/40-review-r1.md" && git commit -qm "fixture: review r1" || exit 1
printf 'dependency=2\n' > dependency.txt &&
  git add -- dependency.txt && git commit -qm "fixture: update a dependency" || exit 1
delta_unlinked="$(git rev-parse HEAD)" || exit 1
printf 'correction\n' >> file.txt &&
  git add -- file.txt && git commit -qm "fixture: fix the R1 finding" || exit 1
delta_fixed="$(git rev-parse HEAD)" || exit 1
delta_fixed_short="$(git rev-parse --short=7 "$delta_fixed")" || exit 1
printf '| R1 | review finding | `true` → 0 | done | `%s` |\n' "$delta_fixed_short" \
  >> "$MDIR/checkpoint.md" || exit 1
git add -- "$MDIR/checkpoint.md" && git commit -qm "fixture: link the R1 correction" || exit 1
delta_rc=0
delta_out="$("$SDD" run "$MISSION" --dry-run --phase REVIEW 2>&1)" || delta_rc=$?
assert_eq "delta boot lists commits without a recorded review increment" \
  "rc:0 delta:1 independent:1 linked:0" \
  "rc:$delta_rc delta:$(grep -cF -- "  │ This is a DELTA round. Invoke /codereview:codereview base=$delta_base" <<< "$delta_out") independent:$(grep -cFx -- "  │ - $delta_unlinked" <<< "$delta_out") linked:$(grep -cFx -- "  │ - $delta_fixed" <<< "$delta_out")"

# --- scope hygiene: no function reads the caller's local --------------------
# `pstep` is `local` to `run_phase`. Bash dynamic scoping means EVERY function it calls can see
# that local — so another function referencing `$pstep` "works", but only by coincidence of who
# calls it. Under `set -u`, called from anywhere else, the expansion fails INSIDE a `$( )`: the
# variable comes out empty, the function returns 0 and the phase runs with no agent — no visible
# error, exactly the silent failure mode this kit exists to prevent.
# Neither `bash -n` nor the linter catches this (the name IS assigned in the file, in run_phase),
# which is why the sensor is here.
echo "== runner scope hygiene =="
offenders="$(awk '
  /^[a-zA-Z_][a-zA-Z0-9_]*\(\)[[:space:]]*\{/ { fn = substr($1, 1, index($1, "(") - 1) }
  /pstep/ && fn != "run_phase" { print fn "():" NR }
' "$ROOT/bin/sdd")"
assert_eq "only run_phase references \$pstep (the caller's local does not leak)" "" "$offenders"

# ---------------------------------------------------------------------------
echo
if [ "$fails" -eq 0 ]; then
  echo "dry-run projection correct"
  exit 0
fi
echo "$fails assertion(s) failed" >&2
exit 1
