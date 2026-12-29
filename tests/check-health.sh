#!/usr/bin/env bash
# Sensor for `sdd health` — the kit's own health command.
#
# Until this file existed, NO sensor of the suite ran cmd_health. The two hits of
# `grep -l 'sdd health' tests/*.sh` were both COMMENTS. The one command written to answer "does
# the kit still measure what it claims to?" was the only one of the runner nobody asked that
# about — and it has already bitten: two of its checks were born with the logic inverted by
# pipefail and were caught by hand, by a human reading the file, not by anything that runs.
#
# What this file measures is that cmd_health's checks DISCRIMINATE — not that they run, but that
# they say different things about different worlds:
#
#   1. the ratchet fails on a finding outside the baseline    (the debt may not grow in silence)
#   2. the ratchet fails on a stale baseline line             (the list may not become folklore)
#   3. the two failures accuse DIFFERENT things — differential, and the reason 1 and 2 are not
#      enough on their own: a ratchet that refused every world with one sentence would satisfy
#      both while distinguishing nothing. No fixture regime satisfies this one by accident,
#      because it compares two outputs against EACH OTHER.
#   4. provenance fails when the fixture diverges from an installed skill — also differential:
#      the same kit, the same fixture, one matching skill template and one diverged.
#   5. the green fixture reaches `kit healthy` — the FLOOR against vacuity. Without it, 1-4 are
#      all satisfied by a fixture that is red for some reason of its own, and this file would
#      claim to have measured what it never measured.
#   6. a baseline off by one on the TODO.md finding count fails in BOTH directions at once — the
#      backlog ratchet, which is the whole point of the mission that added it. One edit, two
#      complaints: the emitted count is outside the baseline AND the baseline's count is stale.
#   7. the count check dies when the suite prints no finding count, and is the SOLE author of that
#      failure. Without it the contract could rot on the check-todo.sh side and cmd_health would
#      go blind in silence — the failure mode the `score:` check above was already written
#      against, and the one it still has (TODO.md: it dies of `set -e` before it can say so).
#   8-11. the four silent aborts, prefixed `abort:` — cmd_health may not DIE where it was written
#      to speak. Each demands the sentence of the right branch AND that a check after the site
#      still appears; see the block header down the file for why the rc alone proves nothing.
#      ⚠️ DECLARED LIMIT (D15), not a backlog item: the CATALOGUE carries FIVE mut_HEALTH_* aimed
#      at this family, not four. The fifth, mut_HEALTH_ratchet_eats_verdict, has no assertion of
#      its own — it dies in assertion 11's fixture, which produces the other defect as a side
#      effect. Both mutants are caught, so nothing fails open; what is short by one is this
#      header, and this header is what a reader uses to map mutant onto assertion. Re-derive
#      before trusting either number: `grep -c '^mut_HEALTH_' tests/check-mutation.sh`.
#      The stub suite's `stub-argv.txt` is removed before every run (health_run and
#      health_run_keep), so the argv read after a run is the argv of that run. It used to be a
#      declared limit — overwritten, never removed — that held only while cmd_health had one path
#      to the suite; the skip of assertion 21 is the second path, and with it a leftover file would
#      answer for a call that never happened.
#   12. the ratchet policy is written where the next mission meets it — CLAUDE.md and TODO.md. The
#      one rule here that no mut_HEALTH_* can reach, since none of them can make a document say
#      less, so it carries probes of its own over all three of its layers.
#   13. the OTHER two provenance comparisons, prefixed `covered:` — the qa-execution report and the
#      codereview grade table. Assertion 4 reaches one of the three; these two sat permanently on
#      the `skipped` branch, so either could have been `if true` with this file fully green.
#   14. the `score:` line's TWO numbers are COMPARED, not merely parsed. The check used to ask only
#      for `0 known gap` and never that `caught == of`, so a catalogue with a live mutant read as
#      `ok` — in the command that, since the catalogue left TEST_CMD, is its only caller.
#   15. `--list` prints STEPS and nothing else, and a TEST_CMD carrying `--list` is refused. Two
#      ends of one hole: a mode that exits 0 having run nothing, whose output is indistinguishable
#      from a suite that passed. Prefixed `surface:` because both ends are about what the suite
#      LOOKS like from outside.
#   16. the catalogue's SIZE is judged too, and an empty or narrowed one does not become a green
#      stamp. `of 0` satisfies assertion 14's `caught == of` perfectly — an empty loop printing the
#      greenest line the command has — and it used to reach `kit healthy` and write the stamp that
#      opens gate_PR.
#   17. inside a mutant the SUITE stops at its first red step, and the step that killed the mutant
#      last time runs first (SDD_MUTANT_FIRST); outside one every step runs, in order. Prefixed
#      `surface:` — the catalogue reads only the suite's rc, so these are about what that rc costs.
#   18. inside a mutant every SENSOR stops at its first red assertion: a CENSUS over the steps
#      `SDD_MUTANT=1 run-all.sh --list` prints, calling each failure primitive with SDD_MUTANT set,
#      unset and empty (floor 9, five known worlds measured first), plus the two sensors that call
#      their own primitive on purpose asserted to do it outside the mutant. Prefixed `surface:`.
#   19. a kit that is not a git checkout is warned about and never stamped, and health stays green:
#      the stamp keys on tracked content and no gate can demand one there (ADR 0014, increment I4).
#      Prefixed `stamp:`.
#   20. the suite and the catalogue clear the repository a git-driven caller hands them: a BAIT repo
#      aimed at by GIT_DIR and GIT_INDEX_FILE stays as it was through the suite and through
#      `check-mutation.sh --only`, and both refuse a git that names no GIT_DIR (issue #226). Run
#      outside a mutant only, because no mutant reaches tests/. Prefixed `surface:`.
#   21. a key already measured green runs the suite WITHOUT the catalogue and names `--full`;
#      `--full` runs it anyway and is refused beside `--release`; a red suite over a measured key
#      fails health and keeps the key, and under `--full` only the catalogue's verdict (a survivor)
#      takes it away; a linked worktree skips over the key its main checkout measured (ADR 0021).
#      Every other world runs over NO stamp (health_run clears the place), so each one stays a
#      first measurement. Prefixed `skip:`.
#   ⚠️ DECLARED LIMIT (D15), moved here from TODO.md in 20261003-lote-3-a-catraca-desce: no rule refuses
#      the NEXT `sdd health` invocation of a fixture that forgets to pin its `cd`, and the
#      caller's cwd picks the measured tree (the comment above health_run says why that is
#      load-bearing). Measured not to fail open today: every invocation pins it — 13 sites in the
#      two bash spellings, each inside `( cd "$X" && … )`: `"$X/bin/sdd" health`, 11 lines of
#      `grep -n 'sdd" health' tests/*.sh` once this comment is left out, and `./bin/sdd health`,
#      the 2 lines of `grep -n '\./bin/sdd health' tests/*.sh` that run it rather than quote it
#      (world 14 of check-gates.sh and the linked-worktree `skip:` world of this file; the others
#      are assertion text and comments). The Python driver of check-coordination.sh is a third
#      spelling, pinned by `cwd=repo` and left out of the count. And since #112 a run that
#      wanders into the real catalogue dies at its step deadline (run-all.sh, step_timeout), red
#      and named; inside a mutant that is rc 124, read as TIMED-OUT (inconclusive), never as caught.
#
# Usage: tests/check-health.sh   (exit 0 = cmd_health discriminates)
#
# ---------------------------------------------------------------------------
# Three things about the fixture, each of which cost something to learn:
#
# RECURSION. cmd_health runs `tests/run-all.sh` out of its own $SDD_HOME, and run-all.sh runs
# this file. A fixture pointed at the real kit would be run-all → check-health → sdd health →
# run-all, forever, on the machine of whoever typed `tests/run-all.sh`. That is why the fixture
# carries a STUB suite that prints the canonical lines and exits 0.
#
# THE RUNNER IS COPIED LIVE, never frozen into this file. It is that copy which carries the
# sabotage of `mut_HEALTH_*` into the fixture; a bin/sdd written out here would make every HEALTH
# mutation invisible while the catalogue went on crediting protection that does not exist. Which
# is the precise defect this whole sensor exists to make impossible one level up.
#
# THE BASELINE IS CALIBRATED, never written by hand. The findings cmd_health emits are read off
# the real bin/sdd and the real config/schema.md, so a hand-written baseline here would turn any
# legitimate drift of those two files into a RED SUITE — and the ratchet living inside TEST_CMD
# is the one thing decision 1 of this mission's plan forbids: it would fail the EXEC/QA/REVIEW
# gate of every mission in flight, including the one that just registered the drift. calibrate()
# reads the baseline off cmd_health's OWN first-run output instead, which keeps this file
# hermetic against everything except the properties it is asserting.
# ---------------------------------------------------------------------------

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# `|| exit 90` and not a bare assignment: with mktemp failed, WORK is EMPTY and FIX becomes the
# absolute path `/kit` — a non-empty string, so the `${FIX:?}` guard in reset_home() below is
# satisfied and `rm -rf /kit/home` runs for real on any machine where / is writable. The guard
# was written against exactly this and cannot see it, because it tests the symptom and not the
# cause. Raised in the r1 review; the SENSOR-BROKEN rc is used before broken() is defined.
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sdd-health-XXXXXX")" \
  || { printf '  SENSOR-BROKEN  mktemp -d failed — no fixture, so no verdict\n' >&2; exit 90; }
FIX="$WORK/kit"

# run-all.sh already exports SDD_STATE_DIR for everything it runs, but a standalone
# `tests/check-health.sh` does not inherit that. Belt and braces, the same reason check-gates.sh
# gives: nothing here may drop a fixture row into the developer's real autonomy ledger.
export SDD_STATE_DIR="$WORK/state"
mkdir -p "$SDD_STATE_DIR"
trap 'rm -rf "$WORK"' EXIT

fails=0
pass() { printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }

# SENSOR-BROKEN is not an assertion failure. It means the fixture stopped modelling the world, so
# every verdict below would be a verdict about nothing — counting it as one red assertion among
# five would let four green ones drown it out. It exits, the way the HARNESS-BROKEN control run
# of check-mutation.sh does, and for the same reason.
broken() { printf '  SENSOR-BROKEN  %s\n' "$1" >&2; exit 90; }

# The verdict-relevant lines of an output, flattened onto one line for a FAIL report. It carries
# the suite/score/gates lines too, and not only the ratchet's: the `abort:` assertions are ABOUT
# what the run stopped saying, so a digest that dropped those would report the silence as silence.
digest() { grep -E 'suite (green|red)|blind|gates have a mutation|baseline|provenance|finding count|kit healthy|check\(s\) failed|diverged from the skill|grade table has a criterion|mutation: |survivor|TEST_CMD|stamp' <<< "$1" | tr '\n' ' '; }

# Exercise the same command as checkpoint replay with a nominal findings file and baseline data.
cat > "$WORK/review-todo.md" <<'TODO' || broken "cannot write the review findings fixture"
## Open
<!-- sdd:open -->

- [ ] **First finding** — example.
- [ ] **Second finding** — example.

## Decided
<!-- sdd:decided -->

- [ ] **Historical finding** — example.
TODO
REVIEW_BASELINE="$WORK/review-baseline.txt"
REVIEW_CURRENT='todo-findings 2'
REVIEW_STALE='todo-findings 1'
REVIEW_VALID='  ok    findings baseline matches the open count'
REVIEW_INVALID="  FAIL  expected one $REVIEW_CURRENT in $REVIEW_BASELINE"

probe_review_r3() {
  local expected_rc="$1" expected_output="$2" baseline="$3" rc=0 out
  printf '%s\n' "$baseline" > "$REVIEW_BASELINE" || broken "cannot write the review baseline fixture"
  out="$(bash "$ROOT/tests/check-todo.sh" --findings-baseline "$WORK/review-todo.md" "$REVIEW_BASELINE" 2>&1)" || rc=$?
  [ "$rc" = "$expected_rc" ] && [ "$out" = "$expected_output" ] && return 0
  printf '         baseline: %q\n         result (rc %s): %s\n' "$baseline" "$rc" "$out" >&2
  return 1
}

if probe_review_r3 1 "$REVIEW_INVALID" "$REVIEW_CURRENT"$'\n'"$REVIEW_STALE" &&
   probe_review_r3 1 "$REVIEW_INVALID" "$REVIEW_STALE" &&
   probe_review_r3 1 "$REVIEW_INVALID" "$REVIEW_CURRENT"$'\n'"$REVIEW_CURRENT" &&
   probe_review_r3 1 "$REVIEW_INVALID" '# no live entry'; then
  pass "review Check rejects conflicting todo-findings entries"
else
  fail "review Check rejects conflicting todo-findings entries" \
       "R3 rejects mixed, obsolete, duplicate and missing entries" "see baseline above"
fi
if probe_review_r3 0 "$REVIEW_VALID" "$REVIEW_CURRENT" &&
   probe_review_r3 0 "$REVIEW_VALID" "$REVIEW_CURRENT   # backlog count" &&
   probe_review_r3 0 "$REVIEW_VALID" "$REVIEW_CURRENT"$'\t\n'"  # $REVIEW_STALE"; then
  pass "review Check accepts todo-findings with a trailing comment"
else
  fail "review Check accepts todo-findings with a trailing comment" \
       "R3 accepts the current count with comments or trailing whitespace" "see baseline above"
fi
if [ "$fails" = 0 ]; then
  pass "review Check validates findings baseline from fixture files"
fi

# ---------------------------------------------------------------------------
# The fixture
# ---------------------------------------------------------------------------

# How many mutants the catalogue the fixture carries actually DEFINES, counted off the very file
# build_fixture copies into $FIX/tests/ — never written by hand.
#
# It became load-bearing when cmd_health stopped reading the `score:` line alone: the check now
# compares the `of N` it was handed against the catalogue on disk, so a stub score of an invented
# size is no longer a world this fixture can stand in. It IS the world assertion 16 refuses — a
# catalogue reporting a size nothing on disk backs — and leaving it as the default would stage that
# defect permanently under every other assertion in this file.
#
# `|| true` because `grep -c` returns 1 precisely when it counts zero, and this file runs under
# `set -o pipefail`; the floor below is what turns that zero into a sentence instead of a fixture
# that quietly models a kit with no catalogue.
CATALOG_DEFINED="$(grep -cE '^mut_[A-Za-z0-9_]+\(\) \{' "$ROOT/tests/check-mutation.sh" || true)"
[ "${CATALOG_DEFINED:-0}" -ge 8 ] \
  || broken "the kit's catalogue defines ${CATALOG_DEFINED:-0} mutant(s), expected at least 8 (one per gate) — either tests/check-mutation.sh stopped spelling its mutants 'mut_<slug>() {' or the fixture would model a kit whose catalogue measures nothing, and every score world below would be a world about nothing"

# The stub suite's score line. Only the SHAPE used to be the contract cmd_health read; since the
# catalogue floor it also has to be a size the fixture's own tests/check-mutation.sh backs, which
# is why this is derived and no longer the invented `of 3` it was born as.
STUB_SCORE="score: $CATALOG_DEFINED caught, 0 known gap(s), of $CATALOG_DEFINED"

# The stub suite's TODO.md finding count — the SECOND line cmd_health reads off the suite's own
# stdout, emitted for real by tests/check-todo.sh. Same reasoning as STUB_SCORE, and the same
# reason it is a contract and not a recount: bin/sdd reads this number, tests/check-todo.sh
# writes it, and nobody re-derives it. The value here is deliberately not the real TODO.md's.
STUB_TODO_COUNT=7

# The TEST_CMD of the fixture kit's own .sdd/config.sh — the THIRD thing cmd_health reads that the
# fixture owns, beside the stub suite's two lines. It is deliberately the real spelling and not an
# invented one: the property under test is whether a `--list` rides along, and a value that could
# never plausibly appear in a config would make the passing world a straw man.
STUB_TEST_CMD='tests/run-all.sh'

reset_home() {
  rm -rf "${FIX:?}/home"
  # The plugins cache directory is part of the fixture and NOT decoration: health_provenance
  # reads the codereview template through `find "$HOME/.claude/plugins/cache" … | sort -V | tail`,
  # and `find` on a missing directory returns 1, which under the runner's own `set -o pipefail`
  # + `set -e` aborts `sdd health` mid-run — three ok lines, rc 1, not one word said. So the
  # fixture models a machine that HAS the directory, which is every machine the kit runs on
  # today. The defect itself is real and is recorded in TODO.md; it is not this file's to fix,
  # and papering over it here would be a lie only if it went unwritten.
  mkdir -p "$FIX/home/.claude/plugins/cache"
}

build_fixture() {
  # templates/ and agents/ too, each holding a file: the mutation stamp's key refuses a root missing
  # any of its five measured paths (ADR 0014, increment I3; agents/ since ADR 0015 §1), so without
  # them no world here could ever be stamped and the stamp assertions would be measuring that
  # refusal. A file and not an empty directory, because git does not track an empty directory.
  mkdir -p "$FIX/bin" "$FIX/tests" "$FIX/config" "$FIX/templates" "$FIX/agents"
  printf 'fixture template\n' > "$FIX/templates/fixture.md"
  printf 'fixture hat\n' > "$FIX/agents/fixture-hat.md"
  reset_home

  # LIVE copy — see the header. This is the file mut_HEALTH_* sabotages.
  cp "$ROOT/bin/sdd" "$FIX/bin/sdd"
  cp "$ROOT/bin/sdd-coordination.py" "$FIX/bin/sdd-coordination.py"

  # What cmd_health reads out of its own $SDD_HOME, and nothing else:
  #   config/schema.md        checks 4 and 6 (documented key <-> load_config default)
  #   tests/check-mutation.sh check 3 (every gate has a mutation)
  #   tests/check-gates.sh    check 7 (fixture provenance)
  cp "$ROOT/config/schema.md" "$FIX/config/schema.md"
  # Findings the FIXTURE OWNS. calibrate() needs at least two findings against an empty baseline —
  # assertion 1 drops one and the rest of the baseline still has to hold — and until this line those
  # two were whatever debt the KIT happened to be carrying at the time. That is a sensor whose floor
  # is satisfied by the bug it is measuring: paying the debt off (the runner started reading
  # `E2E_DIR`) took the count to 1 and this file reported SENSOR-BROKEN for a kit that had just got
  # healthier. Two documented-only keys keep calibration independent of the findings-count mutant.
  # These keys are reserved for the fixture so they cannot collide with normal configuration.
  printf '| `%s` | no | — | Planted by tests/check-health.sh: documented on purpose, implemented nowhere. |\n' \
    'SDD_FIXTURE_ONLY_KEY' 'SDD_FIXTURE_SECOND_KEY' >> "$FIX/config/schema.md"
  cp "$ROOT/tests/check-mutation.sh" "$ROOT/tests/check-gates.sh" "$FIX/tests/"

  #   .sdd/config.sh          the TEST_CMD check — the suite the GATES will run, which is not the
  #                           same file as the suite cmd_health runs itself
  set_test_cmd "$STUB_TEST_CMD"

  write_stub_suite with-count

  # A git checkout, committed HERE and before any health run: the stamp keys on the TRACKED content
  # of the five measured paths and refuses a root that is not a git checkout (ADR 0014, increment
  # I4), so a plain directory would never be stamped. What the stub suite writes DURING a run
  # (tests/stub-argv.txt) and the baseline set_baseline writes are left untracked — the first is
  # outside the key because it is untracked, the second because the key excludes the ratchet — so
  # neither moves the key while the catalogue runs. home/ is the redirected HOME, not the kit.
  printf 'home/\n' > "$FIX/.gitignore"
  ( cd "$FIX" && git init -q -b main && git config user.email "fixture@example.com" \
      && git config user.name "Fixture" && git add -A && git commit -qm "chore: the fixture kit" ) >/dev/null \
    || broken "the fixture kit could not be made a git checkout — no world here could be stamped"
}

# The stub suite. Three switches, all defaulting to the healthy world: assertion 7 needs a suite
# that prints everything except the finding count, assertion 9 one that prints everything except
# the score, and assertion 8 one that is simply RED. Each has to be the ONLY thing that changes
# between the two worlds it compares — hence one writer with switches, not four heredocs drifting
# apart. The defaults are what keeps the existing two calls reading as they did.
# The fourth switch is the score LINE itself, defaulting to STUB_SCORE so every existing call reads
# as it did. Assertion 14 needs two worlds that differ in nothing but the two numbers of that line,
# and a second heredoc here is exactly the drift this one writer was created to prevent.
# The score is printed ONLY under --with-mutation, the one flag that makes the real suite run the
# catalogue (tests/run-all.sh): the fast suite a skip calls never prints `score:`, and a stub that
# printed it always let a skip that had come to need the line read green here and go blind on every
# real skip (QA-2 of mission 20261026-health-pula-catalogo; mut_HEALTH_skip_needs_score).
write_stub_suite() { # write_stub_suite <with-count|no-count> [with-score|no-score] [exit code] [score line]
  local count_line="" score_line="" rc="${3:-0}" score="${4:-$STUB_SCORE}"
  [ "$1" = "with-count" ] \
    && count_line="printf '  ok    %d finding(s), all within 8 lines, carrying anchor + date, every anchor on target\\n' $STUB_TODO_COUNT"
  [ "${2:-with-score}" = "with-score" ] \
    && score_line="if [ \"\${1:-}\" = --with-mutation ]; then printf '%s\\n' '$score'; fi"

  cat > "$FIX/tests/run-all.sh" <<EOF
#!/usr/bin/env bash
# Stub suite. See the RECURSION note in tests/check-health.sh: the real one runs that file, which
# runs this command, which would run the real one.
#
# It records its own argv, and that file is the whole evidence of the "surface:" assertion below:
# what cmd_health ACTUALLY passed, read off the call itself. A grep over bin/sdd would certify the
# TEXT of an invocation rather than the invocation — green for a call that moved, or that a second
# code path bypasses. Written by the stub because the stub is the only witness standing where the
# argument arrives.
printf '%s\n' "\$*" > "$FIX/tests/stub-argv.txt"
printf '%s\n' "\${SDD_MUTATION_REUSE:-unset}" > "$FIX/tests/stub-reuse.txt"
$score_line
$count_line
exit $rc
EOF
  chmod +x "$FIX/tests/run-all.sh"
}

set_baseline() { printf '%s\n' "$1" > "$FIX/tests/health-baseline.txt"; }

# The fixture kit's own config. Only the one key: cmd_health reads TEST_CMD and nothing else out
# of this file, and a fuller copy would invite the next editor to keep it in sync with the real
# one for no reason — the same argument STUB_SCORE carries.
set_test_cmd() { # set_test_cmd <the TEST_CMD value>
  mkdir -p "$FIX/.sdd"
  printf 'TEST_CMD="%s"\n' "$1" > "$FIX/.sdd/config.sh"
}

# The qa-report skill template cmd_health compares its check-gates.sh fixture against.
install_bug_skill() { # install_bug_skill <status line>
  local dir="$FIX/home/.claude/skills/qa-report/assets"
  mkdir -p "$dir"
  printf '%s\n' '# BUG-<n> — <title>' '' "$1" > "$dir/bug-template.md"
}

# The qa-execution report template — health_provenance's FIRST comparison, and one of the two
# nothing ever installed. Same decision as install_bug_skill and for the same reason: the content
# is DERIVED from the check-gates.sh fixture, never typed here. A template written from memory is
# the exact defect provenance exists to catch, and this sensor would end up confirming the
# assumption instead of measuring it.
install_report_skill() { # install_report_skill <the '- **Started:**' line>
  local dir="$FIX/home/.claude/skills/qa-execution/assets"
  mkdir -p "$dir"
  printf '%s\n' '# QA execution report' '' "$1" > "$dir/report-template.md"
}

# The codereview grade table — the THIRD comparison, and the one no mut_HEALTH_* could reach: it
# is a loop of a different shape from the other two. The path spells out what health_provenance's
# `find -path '*/codereview/*/references/report-template.md'` matches, and mirrors the real cache
# layout (…/<marketplace>/codereview/<version>/skills/codereview/references/). The table itself is
# the check-gates.sh fixture's own, read off the file — see GRADE_TABLE below.
install_codereview_skill() { # install_codereview_skill <extra table row, or "">
  local dir="$FIX/home/.claude/plugins/cache/fixture-marketplace/codereview/1.13.0/skills/codereview/references"
  mkdir -p "$dir"
  {
    printf '%s\n' "$GRADE_TABLE"
    [ -n "$1" ] && printf '%s\n' "$1"
    printf '\n## Grading Scale\n'
  } > "$dir/report-template.md"
}

# Same fixture with the table's HEADING renamed. The rows are all still there and all still match
# the check-gates.sh fixture — what changes is the one line health_provenance's awk anchors on, so
# the criteria loop runs zero times. This is the shape of real skill drift (a column renamed in an
# upstream template), and the only kind of divergence that used to make the check say `all 3
# fixtures match` about a table it never read.
install_codereview_skill_renamed_heading() {
  local dir="$FIX/home/.claude/plugins/cache/fixture-marketplace/codereview/1.13.0/skills/codereview/references"
  mkdir -p "$dir"
  {
    sed 's/^| Criterion | Grade/| Aspect | Score/' <<< "$GRADE_TABLE"
    printf '\n## Grading Scale\n'
  } > "$dir/report-template.md"
}

clear_skills() { reset_home; }

HEALTH_OUT=""
HEALTH_RC=0
# Runs the fixture's `sdd health` and PUBLISHES the result in HEALTH_OUT / HEALTH_RC.
#
# Published in globals and CALLED, never read as `x="$(health_run)"`: a function read through a
# command substitution runs in a subshell, and every global it assigns dies with the
# substitution — `bash -n` does not say so and the linter does not either. The house rule, and
# the runner's own run_phase / LAST_PHASE_* shape.
#
# The working directory is PINNED to the fixture, and that is load-bearing rather than tidiness:
# `sdd health` now measures the checkout the operator is standing in when that checkout carries a
# catalogue, so an unpinned invocation asks about whatever tree the caller happened to be in. Run
# from this repo it would measure THIS repo and spend twenty to fifty minutes on the real
# catalogue; run from inside a check-mutation.sh sandbox — which is a copy of the kit, catalogue
# included — it would recurse into a second catalogue for every mutant. Measured, not feared: both
# happened on the first run after the resolution changed. $FIX is a git checkout carrying a
# catalogue, so the runner measures it — and when a world removes the catalogue, the fallback is
# its own $SDD_HOME, which IS the fixture too. A sensor whose answer depends on
# the caller's cwd is not a sensor, the same reason HOME is redirected on the line below.
#
# Every run starts from NO stamp, so every world here is a first measurement and the catalogue
# runs: `sdd health` skips the catalogue over a key already measured green (ADR 0021 §3), and the
# fixture keeps one content key across most worlds, so a stamp left by the world before would turn
# the next one into a skip and answer for a run that never happened. The place is spelled from
# the ADR — the fixture is a main checkout, so its common dir is its own .git — and never borrowed
# from bin/sdd. The stub's argv file goes too, so what is read after a run was written BY that run:
# cmd_health has two paths to the suite now, and a leftover would answer for the one not taken.
# Only the `skip:` worlds call health_run_keep, which keeps the stamps and passes its arguments on.
health_run() {
  rm -rf "${FIX:?}/.git/sdd-mutation/stamps"
  health_run_keep
}
health_run_keep() { # health_run_keep [health option...]
  rm -f "${FIX:?}/tests/stub-argv.txt" "$FIX/tests/stub-reuse.txt"
  HEALTH_OUT="$( cd "$FIX" && HOME="$FIX/home" NO_COLOR=1 "$FIX/bin/sdd" health "$@" 2>&1 )"
  HEALTH_RC=$?
}

# A target that cannot be a real finding whatever the runner grows: every check-id is emitted with
# a key that exists in load_config, and this one never will. Used twice — as the seed calibrate()
# needs and as the stale line of assertion 2.
STALE='var-never-read SDD_NOT_A_REAL_KEY'

# Writes the fixture's baseline from cmd_health's own first-run output — see the header.
CALIBRATED=""
calibrate() {
  # SEEDED with the impossible line, never emptied. `known` is read through
  # `grep -vE '^[[:space:]]*(#|$)' "$bl"`, and grep over a file with no live line returns 1 —
  # which under the runner's `set -e` + `set -o pipefail` aborts `sdd health` at the very first
  # line of health_ratchet, silently. Same family as the `find` in health_provenance, same TODO
  # entry. The seed comes back out as a stale-baseline complaint, which calibration ignores: it
  # reads only the finding side.
  set_baseline "$STALE"
  health_run
  CALIBRATED="$(sed -n 's/.*finding outside the baseline: //p' <<< "$HEALTH_OUT")"

  # Anti-vacuity floor. With no findings at all, assertion 1 would have no line to drop and
  # assertion 5 would be green over a baseline of nothing — five assertions about an empty world.
  # Two, not one: assertion 1 drops a line and still needs the rest of the baseline to hold.
  local n; n="$(grep -c . <<< "$CALIBRATED")"
  [ "$n" -ge 2 ] || broken "the fixture emitted $n finding(s) against an empty baseline, expected at least 2 — did cmd_health stop calling health_finding, or did the fixture stop carrying config/schema.md? Output: $(digest "$HEALTH_OUT")"

  set_baseline "$CALIBRATED"
}

build_fixture
calibrate

check_mutation_reuse_mode() {
  local default full alias skip default_rc full_rc alias_rc skip_rc
  SDD_MUTATION_REUSE='' health_run
  default="$(cat "$FIX/tests/stub-reuse.txt")"; default_rc="$HEALTH_RC"
  SDD_MUTATION_REUSE=1 health_run_keep --full
  full="$(cat "$FIX/tests/stub-reuse.txt")"; full_rc="$HEALTH_RC"
  rm -rf "${FIX:?}/.git/sdd-mutation/stamps"
  SDD_MUTATION_REUSE=1 health_run_keep --with-mutation
  alias="$(cat "$FIX/tests/stub-reuse.txt")"; alias_rc="$HEALTH_RC"
  SDD_MUTATION_REUSE=1 health_run_keep
  skip="$(cat "$FIX/tests/stub-reuse.txt")"; skip_rc="$HEALTH_RC"
  if [ "$default:$full:$alias:$skip:$default_rc:$full_rc:$alias_rc:$skip_rc" = '0:0:1:0:0:0:0:0' ]; then
    pass 'reuse: health requires an explicit opt-in on a new key and disables reuse for full and stamped runs'
  else
    fail 'reuse: unexpected options reaching the suite' '0:0:1:0:0:0:0:0' \
      "$default:$full:$alias:$skip:$default_rc:$full_rc:$alias_rc:$skip_rc"
  fi
}
check_mutation_reuse_mode
case "${1:-}" in
  --mutation-reuse-selftest) [ "$fails" -eq 0 ]; exit $? ;;
esac

# ---------------------------------------------------------------------------
# 1 + 2 — the ratchet, in both directions
# ---------------------------------------------------------------------------
DROPPED="$(head -1 <<< "$CALIBRATED")"
set_baseline "$(grep -vxF "$DROPPED" <<< "$CALIBRATED")"
health_run
OUT_NEW="$HEALTH_OUT"; RC_NEW="$HEALTH_RC"

if [ "$RC_NEW" -ne 0 ] && grep -qF "finding outside the baseline: $DROPPED" <<< "$OUT_NEW"; then
  pass "the ratchet fails on a finding outside the baseline"
else
  fail "the ratchet fails on a finding outside the baseline" \
       "rc != 0 and 'finding outside the baseline: $DROPPED'" \
       "rc $RC_NEW · $(digest "$OUT_NEW")"
fi

set_baseline "$CALIBRATED
$STALE"
health_run
OUT_STALE="$HEALTH_OUT"; RC_STALE="$HEALTH_RC"

if [ "$RC_STALE" -ne 0 ] && grep -qF "stale baseline: '$STALE' is no longer a finding" <<< "$OUT_STALE"; then
  pass "the ratchet fails on a stale baseline line"
else
  fail "the ratchet fails on a stale baseline line" \
       "rc != 0 and \"stale baseline: '$STALE' is no longer a finding\"" \
       "rc $RC_STALE · $(digest "$OUT_STALE")"
fi

# ---------------------------------------------------------------------------
# 3 — differential: the two refusals are not the same refusal
#
# Both halves are asserted in BOTH directions — the phrase that must be there and the sibling's
# phrase that must NOT. Reading only "the right words appeared" would stay green the day both
# branches start shouting both sentences, which is exactly a ratchet that has stopped telling the
# two worlds apart while still failing them.
# ---------------------------------------------------------------------------
NEW_SAYS_NEW=0;   grep -q 'finding outside the baseline' <<< "$OUT_NEW"   && NEW_SAYS_NEW=1
NEW_SAYS_STALE=0; grep -q 'stale baseline'               <<< "$OUT_NEW"   && NEW_SAYS_STALE=1
STALE_SAYS_STALE=0; grep -q 'stale baseline'             <<< "$OUT_STALE" && STALE_SAYS_STALE=1
STALE_SAYS_NEW=0; grep -q 'finding outside the baseline' <<< "$OUT_STALE" && STALE_SAYS_NEW=1

if [ "$NEW_SAYS_NEW" -eq 1 ] && [ "$NEW_SAYS_STALE" -eq 0 ] \
   && [ "$STALE_SAYS_STALE" -eq 1 ] && [ "$STALE_SAYS_NEW" -eq 0 ]; then
  pass "the two ratchet failures accuse different things"
else
  fail "the two ratchet failures accuse different things" \
       "the extra-finding world says only 'finding outside the baseline' and the stale world says only 'stale baseline'" \
       "extra-finding world: new=$NEW_SAYS_NEW stale=$NEW_SAYS_STALE · stale world: new=$STALE_SAYS_NEW stale=$STALE_SAYS_STALE"
fi

# ---------------------------------------------------------------------------
# 4 — provenance, differential on the same kit
#
# The assertion the plan named "provenance fails when an installed skill is missing" is written
# here against DIVERGENCE, because a missing skill does not fail: health_provenance SKIPS it, by
# design, the way the linter step is skipped when the linter is absent. Divergence is the path
# that fails, and it is the one that cost the kit its most expensive bug — a fixture written from
# memory agrees with the wrong gate forever.
# ---------------------------------------------------------------------------
set_baseline "$CALIBRATED"
PROV_FIXTURE_LINE="$(grep -m1 -- '- \*\*Status:\*\* open' "$ROOT/tests/check-gates.sh")"
[ -n "$PROV_FIXTURE_LINE" ] \
  || broken "check-gates.sh no longer carries a '- **Status:** open' line — the provenance assertion would compare two empty strings and pass by vacuity"

install_bug_skill "$PROV_FIXTURE_LINE"
health_run
OUT_PROV_OK="$HEALTH_OUT"; RC_PROV_OK="$HEALTH_RC"

install_bug_skill "$PROV_FIXTURE_LINE  <!-- and one enum value the fixture never heard of -->"
health_run
OUT_PROV_BAD="$HEALTH_OUT"; RC_PROV_BAD="$HEALTH_RC"

if [ "$RC_PROV_BAD" -ne 0 ] && grep -q 'bug fixture diverged from the skill' <<< "$OUT_PROV_BAD" \
   && [ "$RC_PROV_OK" -eq 0 ] && ! grep -q 'diverged from the skill' <<< "$OUT_PROV_OK"; then
  pass "provenance fails when the fixture diverges from an installed skill"
else
  fail "provenance fails when the fixture diverges from an installed skill" \
       "the diverged template fails with 'bug fixture diverged from the skill' and the matching one does not" \
       "matching: rc $RC_PROV_OK · $(digest "$OUT_PROV_OK") // diverged: rc $RC_PROV_BAD · $(digest "$OUT_PROV_BAD")"
fi

# ---------------------------------------------------------------------------
# 13 — the other two provenance comparisons, which nothing ever reached
#
# health_provenance compares THREE fixtures against three installed skills, and until this
# assertion exactly one of them — the qa-report bug template of assertion 4 — had a fixture that
# got that far. The other two stayed permanently on the `skipped` branch, because no test in the
# repo ever installed a qa-execution report template or a codereview grade table: both comparisons
# could have read `if true` for a whole mission with every assertion in this file green. The
# catalogue says so in as many words — mut_HEALTH_provenance_blind is range-addressed to the one
# half that could honestly carry a mutation, and names the other two as an open finding.
#
# ONE assertion over FOUR worlds, because it is ONE property: a fixture that drifted from the
# skill it copies is reported, and one that matches is not. Each half is differential in BOTH
# directions — its own sentence present, the sibling comparison's sentence absent — so a
# provenance that started shouting every sentence in every world fails here instead of passing on
# the strength of the one it got right.
#
# The two worlds install ONE skill each rather than both at once, and that is what makes the
# absence half mean something: with both installed, "the grade-table sentence is absent" would be
# satisfied by a grade table that simply happens to match, not by a comparison that stayed quiet.
# ---------------------------------------------------------------------------
# The `- **Started:**` line as bin/sdd normalises it. `<ISO timestamp>` is the SKILL's own
# placeholder (qa-execution/assets/report-template.md), which is why normalising the fixture's
# concrete timestamp lands on the installed skill's line byte for byte — that equality is the
# contract, and the case below refuses to install a template that could never satisfy it.
PROV_REPORT_LINE="$(grep -m1 -- '- \*\*Started:\*\*' "$ROOT/tests/check-gates.sh" \
                    | sed 's/2026-01-01T10:00:00Z/<ISO timestamp>/')"
case "$PROV_REPORT_LINE" in
  *'<ISO timestamp>'*) : ;;
  *) broken "the check-gates.sh '- **Started:**' line no longer carries the timestamp bin/sdd normalises ('$PROV_REPORT_LINE') — the match world would install a template that can never agree, and the assertion would be red for the fixture instead of for the runner" ;;
esac

# The fixture's OWN grade table, copied out whole: header, separator, every criterion row and the
# `**Overall**` row, which is the shape the real plugin ships (report-template.md:163-172,
# chewiesoft-marketplace/codereview). Copied rather than re-derived so this file does not carry a
# second implementation of the runner's criterion parser — what is under test is whether cmd_health
# compares the criteria at all, not how they are spelled.
GRADE_TABLE="$(awk '/^\| Criterion \| Grade/ { t = 1 }
                    t && substr($0, 1, 1) != "|" { exit }
                    t { print }' "$ROOT/tests/check-gates.sh")"
# Anti-vacuity: with an empty (or one-row) table the runner's loop runs over nothing, `missing`
# stays empty, and the matching world would be green for having measured nothing at all.
GRADE_ROWS="$(grep -c . <<< "$GRADE_TABLE")"
[ "$GRADE_ROWS" -ge 5 ] \
  || broken "check-gates.sh no longer carries a grade table of at least 5 rows (got $GRADE_ROWS) — the criteria loop would run over nothing and the codereview half would pass by vacuity"

# A criterion check-gates.sh cannot contain: the divergence has to be a criterion the fixture does
# NOT cover, and any real one would be covered by construction.
UNKNOWN_CRITERION='Fixture Criterion Nobody Ever Graded'

clear_skills
set_baseline "$CALIBRATED"
install_report_skill "$PROV_REPORT_LINE"
health_run
OUT_REP_OK="$HEALTH_OUT"; RC_REP_OK="$HEALTH_RC"

clear_skills
install_report_skill "$PROV_REPORT_LINE  <!-- and one column the fixture never had -->"
health_run
OUT_REP_BAD="$HEALTH_OUT"; RC_REP_BAD="$HEALTH_RC"

clear_skills
install_codereview_skill ""
health_run
OUT_CR_OK="$HEALTH_OUT"; RC_CR_OK="$HEALTH_RC"

clear_skills
install_codereview_skill "| $UNKNOWN_CRITERION | A | fixture |"
health_run
OUT_CR_BAD="$HEALTH_OUT"; RC_CR_BAD="$HEALTH_RC"

clear_skills
install_codereview_skill_renamed_heading
health_run
OUT_CR_EMPTY="$HEALTH_OUT"; RC_CR_EMPTY="$HEALTH_RC"

if [ "$RC_REP_OK" -eq 0 ] && ! grep -q 'diverged from the skill' <<< "$OUT_REP_OK" \
   && [ "$RC_REP_BAD" -ne 0 ] \
   && grep -q 'report fixture diverged from the skill' <<< "$OUT_REP_BAD" \
   && ! grep -q 'grade table has a criterion' <<< "$OUT_REP_BAD" \
   && [ "$RC_CR_OK" -eq 0 ] && ! grep -q 'grade table has a criterion' <<< "$OUT_CR_OK" \
   && [ "$RC_CR_BAD" -ne 0 ] \
   && grep -qF "grade table has a criterion the fixture does not cover: '$UNKNOWN_CRITERION'" <<< "$OUT_CR_BAD" \
   && ! grep -q 'diverged from the skill' <<< "$OUT_CR_BAD"; then
  pass "covered: the report and the grade table are compared too, not only the bug fixture"
else
  fail "covered: the report and the grade table are compared too, not only the bug fixture" \
       "the matching worlds rc 0 and silent, the drifted report says only 'report fixture diverged from the skill', the drifted table says only 'grade table has a criterion the fixture does not cover: $UNKNOWN_CRITERION'" \
       "report match: rc $RC_REP_OK · $(digest "$OUT_REP_OK") // report drift: rc $RC_REP_BAD · $(digest "$OUT_REP_BAD") // table match: rc $RC_CR_OK · $(digest "$OUT_CR_OK") // table drift: rc $RC_CR_BAD · $(digest "$OUT_CR_BAD")"
fi

# The vacuous world, kept as its own assertion because it fails in the opposite direction from the
# one above: not "a criterion is missing" but "no criterion was read at all". With the heading
# renamed the `while` runs zero times, `missing` stays empty and `checked` goes up — so the old
# code answered `provenance: all 3 fixtures match the installed skills`, rc 0, about a table it
# had never read. That is precisely the drift this function exists to catch, certified as absent
# by the function itself. The `! grep` half is what makes it differential rather than a second
# spelling of the assertion above.
if [ "$RC_CR_EMPTY" -ne 0 ] \
   && grep -q 'grade table read as EMPTY' <<< "$OUT_CR_EMPTY" \
   && ! grep -q 'all 3 fixtures match' <<< "$OUT_CR_EMPTY" \
   && ! grep -q 'grade table has a criterion' <<< "$OUT_CR_EMPTY"; then
  pass "covered: a grade table whose heading was renamed reads as EMPTY, never as a match"
else
  fail "covered: a grade table whose heading was renamed reads as EMPTY, never as a match" \
       "rc != 0, saying the table read as empty, and never claiming all 3 fixtures match" \
       "rc $RC_CR_EMPTY · $(digest "$OUT_CR_EMPTY")"
fi

# The registry decides WHICH codereview is compared, never "the newest in the cache" (issue #114).
# Claude Code loads the plugin from the `installPath` installed_plugins.json pins; the cache keeps
# every version ever fetched beside it (ten on the machine where this was measured, nine orphaned).
# The old pick — `find … | sort -V | tail -1` — compared the fixture against a file the session
# never reads, and `sort -V` over the WHOLE path let a marketplace's name outrank a version.
# Three worlds over one cache: the pinned 1.13.0 carries a criterion the fixture does not cover,
# and a newer 1.19.0 beside it matches.
#   PIN  — the registry pins 1.13.0: the drift is found, though a newer matching file is there;
#   FREE — no registry: the fallback still reads the newest, 1.19.0, and matches — the differential
#          half, which proves the registry is what moved the verdict and not the cache;
#   GONE — the registry pins a version whose template is not on disk: refused out loud, never a
#          silent fallback to whatever the cache holds (that fallback IS the defect).
install_codereview_newer_match() {
  local dir="$FIX/home/.claude/plugins/cache/fixture-marketplace/codereview/1.19.0/skills/codereview/references"
  mkdir -p "$dir"
  { printf '%s\n' "$GRADE_TABLE"; printf '\n## Grading Scale\n'; } > "$dir/report-template.md"
}
install_codereview_registry() { # install_codereview_registry <version the registry pins>
  mkdir -p "$FIX/home/.claude/plugins"
  jq -n --arg ip "$FIX/home/.claude/plugins/cache/fixture-marketplace/codereview/$1" --arg v "$1" \
    '{version: 2, plugins: {"codereview@fixture-marketplace": [{scope: "user", installPath: $ip, version: $v}]}}' \
    > "$FIX/home/.claude/plugins/installed_plugins.json"
}
clear_skills
install_codereview_skill "| $UNKNOWN_CRITERION | A | fixture |"
install_codereview_newer_match
install_codereview_registry 1.13.0
health_run
OUT_CR_PIN="$HEALTH_OUT"; RC_CR_PIN="$HEALTH_RC"
clear_skills
install_codereview_skill "| $UNKNOWN_CRITERION | A | fixture |"
install_codereview_newer_match
health_run
OUT_CR_FREE="$HEALTH_OUT"; RC_CR_FREE="$HEALTH_RC"
clear_skills
install_codereview_newer_match
install_codereview_registry 1.14.0
health_run
OUT_CR_GONE="$HEALTH_OUT"; RC_CR_GONE="$HEALTH_RC"

if [ "$RC_CR_PIN" -ne 0 ] \
   && grep -qF "grade table has a criterion the fixture does not cover: '$UNKNOWN_CRITERION'" <<< "$OUT_CR_PIN" \
   && [ "$RC_CR_FREE" -eq 0 ] && ! grep -q 'grade table has a criterion' <<< "$OUT_CR_FREE" \
   && [ "$RC_CR_GONE" -ne 0 ] && grep -q 'the installed codereview has no references/report-template.md' <<< "$OUT_CR_GONE" \
   && ! grep -q 'all 3 fixtures match' <<< "$OUT_CR_GONE"; then
  pass "covered: the grade table is read from the codereview the registry pins, not the newest in the cache"
else
  fail "covered: the grade table is read from the codereview the registry pins, not the newest in the cache" \
       "pinned drift found (rc != 0); no registry → the newest matches (rc 0, silent); a pinned path with no template refused out loud" \
       "pin: rc $RC_CR_PIN · $(digest "$OUT_CR_PIN") // free: rc $RC_CR_FREE · $(digest "$OUT_CR_FREE") // gone: rc $RC_CR_GONE · $(digest "$OUT_CR_GONE")"
fi

# WHICH entry of the registry, when it lists more than one (Codex r3 #1 on PR #315). The registry is
# read through plugin_install_paths, the reader skill_findable shares, so the grade table and the
# preflight name one copy; this world pins what the table's reader asked jq for before it was shared
# — the FIRST `user`-scope install that names a path, under a `codereview@` key. Four keys, in
# order: one whose value is not a list (skipped, never the end of the read), one install with no
# installPath (never the path `null`), the pinned 1.13.0 with the criterion the fixture does not
# cover, and the newer 1.19.0 that matches (a second line, never glued to the first). Each of the
# three spoiled — the read stopped, `null` taken, both lines taken — reads the drift as absent.
clear_skills
install_codereview_skill "| $UNKNOWN_CRITERION | A | fixture |"
install_codereview_newer_match
mkdir -p "$FIX/home/.claude/plugins"
jq -n --arg ip "$FIX/home/.claude/plugins/cache/fixture-marketplace/codereview" \
  '{version: 2, plugins: {"codereview@z": "not-a-list", "codereview@a": [{scope: "user"}],
    "codereview@fixture-marketplace": [{scope: "user", installPath: ($ip + "/1.13.0")}],
    "codereview@b": [{scope: "user", installPath: ($ip + "/1.19.0")}]}}' \
  > "$FIX/home/.claude/plugins/installed_plugins.json"
health_run
OUT_CR_FIRST="$HEALTH_OUT"; RC_CR_FIRST="$HEALTH_RC"
if [ "$RC_CR_FIRST" -ne 0 ] \
   && grep -qF "grade table has a criterion the fixture does not cover: '$UNKNOWN_CRITERION'" <<< "$OUT_CR_FIRST" \
   && ! grep -q 'the installed codereview has no references/report-template.md' <<< "$OUT_CR_FIRST"; then
  pass "covered: the grade table reads the first user-scope codereview install that names a path, whatever else the registry lists"
else
  fail "covered: the grade table reads the first user-scope codereview install that names a path, whatever else the registry lists" \
       "rc != 0 with the pinned 1.13.0's drift found, and no pinned path refused" \
       "rc $RC_CR_FIRST · $(digest "$OUT_CR_FIRST")"
fi


# ---------------------------------------------------------------------------
# 5 — the floor: a kit with nothing wrong reaches `kit healthy`
# ---------------------------------------------------------------------------
clear_skills
set_baseline "$CALIBRATED"
health_run
OUT_GREEN="$HEALTH_OUT"; RC_GREEN="$HEALTH_RC"

if [ "$RC_GREEN" -eq 0 ] && grep -q 'kit healthy' <<< "$OUT_GREEN"; then
  pass "the green fixture reaches kit healthy"
else
  fail "the green fixture reaches kit healthy" \
       "rc 0 and 'kit healthy' — without this floor the four assertions above are satisfied by a fixture that is red for a reason of its own" \
       "rc $RC_GREEN · $(digest "$OUT_GREEN")"
fi

# Hold the clock still; record only synthetic reviews in the disposable kit's history.
REVIEW_BIN="$WORK/review-bin"
mkdir -p "$REVIEW_BIN"
REVIEW_NOW=1800000000
REVIEW_SUBJECT='chore(deps): conferir versões de terceiros'
cat > "$REVIEW_BIN/date" <<STUB
#!/usr/bin/env bash
if [ "\$*" = '+%s' ]; then echo "$REVIEW_NOW"; else exec "$(command -v date)" "\$@"; fi
STUB
cat > "$REVIEW_BIN/git" <<STUB
#!/usr/bin/env bash
for arg; do
  case "\$arg" in
    fetch|pull|ls-remote)
      echo "git \$arg" >> "$WORK/review-network"; exit 97 ;;
    --grep=*conferir*)
      case "\${REVIEW_READ:-}" in
        fail) exit 128 ;;
        malformed) printf 'bad-date\\t%s\\n' '$REVIEW_SUBJECT'; exit 0 ;;
      esac
      exec "$(command -v git)" -c grep.patternType=extended "\$@" ;;
  esac
done
exec "$(command -v git)" "\$@"
STUB
cat > "$REVIEW_BIN/curl" <<STUB
#!/usr/bin/env bash
echo unexpected >> "$WORK/review-network"
exit 97
STUB
cp "$REVIEW_BIN/curl" "$REVIEW_BIN/wget"
chmod +x "$REVIEW_BIN"/{date,git,curl,wget}

review_commit() {
  local when
  when="$(date -u -d "@$((REVIEW_NOW - $1))" +%FT%TZ)"
  GIT_AUTHOR_DATE="@$REVIEW_NOW +0000" GIT_COMMITTER_DATE="$when" \
    git -C "$FIX" commit --allow-empty -qm "$REVIEW_SUBJECT" ||
    broken "could not record the disposable dependency review"
}
review_health() {
  local expected_rc="$1" expected_notice="$2" head
  shift 2
  head="$(git -C "$FIX" rev-parse HEAD)"
  PATH="$REVIEW_BIN:$PATH" REVIEW_READ="${1:-}" health_run_keep
  [ "$HEALTH_RC" = "$expected_rc" ] &&
    [ "$(grep -cF 'Third-party version review' <<< "$HEALTH_OUT")" = "$expected_notice" ] &&
    [ "$(git -C "$FIX" rev-parse HEAD)" = "$head" ]
}

review_failures=''
review_health 0 1 || review_failures+=' missing'
review_commit "$((29 * 86400))"
review_health 0 0 || review_failures+=' 29d'
review_commit "$((30 * 86400))"
review_health 0 1 || review_failures+=' 30d'
review_output="$(grep -F 'Third-party version review' <<< "$HEALTH_OUT")"
review_commit "$((31 * 86400))"
review_health 0 1 || review_failures+=' 31d'
GIT_COMMITTER_DATE="@$REVIEW_NOW +0000" git -C "$FIX" commit --allow-empty -qm "Fixture review mention" \
  -m "$REVIEW_SUBJECT" || broken "could not record the disposable review mention"
review_health 0 1 || review_failures+=' subject-in-body'
review_commit -1
review_health 0 1 || review_failures+=' future'
review_commit 0
review_health 0 0 || review_failures+=' renewed'
review_health 0 1 fail || review_failures+=' git-error'
review_health 0 1 malformed || review_failures+=' invalid-date'
write_stub_suite with-count with-score 1
review_health 1 1 fail || review_failures+=' red-suite'
write_stub_suite with-count
for name in codereview ticket qa-report qa-execution grilling domain-modeling grill-with-docs \
            superpowers ponytail agent-browser markdown-it-py ShellCheck kaizen-software ddd; do
  if [ "$(grep -oFw -- "$name" <<< "$review_output" | wc -l)" != 1 ]; then
    review_failures+=" $name"
  fi
done
if [ -z "$review_failures" ] && [ ! -e "$WORK/review-network" ]; then
  pass "third party reminder only warns when due"
else
  fail "third party reminder only warns when due" "one offline advisory when due or unverified; health keeps its verdict" \
       "failed cases:$review_failures; network: $(cat "$WORK/review-network" 2>/dev/null || true)"
fi

# ---------------------------------------------------------------------------
# 6 — the backlog ratchet: a count off by one fails in BOTH directions, one edit
#
# This is the property the mission exists for, and it is asserted as a CONJUNCTION on purpose:
# demanding both sentences out of a single world is what makes the assertion survive a ratchet
# that learned to complain about only one side. The baseline is BUILT (the todo line stripped and
# a wrong one appended), never sed-ed out of the calibrated one — with a substitution, a runner
# that stopped emitting the count would leave a baseline with nothing to be stale about and the
# whole world would go green. Built this way the stale line is there whatever the runner does, so
# the missing half is the emitted finding, and the conjunction is what notices.
# ---------------------------------------------------------------------------
OFF_BY_ONE="$(grep -vE '^todo-findings ' <<< "$CALIBRATED")
todo-findings $(( STUB_TODO_COUNT - 1 ))"
set_baseline "$OFF_BY_ONE"
health_run

if [ "$HEALTH_RC" -ne 0 ] \
   && grep -qF "finding outside the baseline: todo-findings $STUB_TODO_COUNT" <<< "$HEALTH_OUT" \
   && grep -qF "stale baseline: 'todo-findings $(( STUB_TODO_COUNT - 1 ))' is no longer a finding" <<< "$HEALTH_OUT"; then
  pass "a baseline off by one fails both ways"
else
  fail "a baseline off by one fails both ways" \
       "rc != 0 and BOTH 'finding outside the baseline: todo-findings $STUB_TODO_COUNT' and \"stale baseline: 'todo-findings $(( STUB_TODO_COUNT - 1 ))'\"" \
       "rc $HEALTH_RC · $(digest "$HEALTH_OUT")"
fi

# ---------------------------------------------------------------------------
# 7 — the count is a contract between two files, and a broken contract has to say so
#
# THE BASELINE DROPS THE COUNT LINE FOR THIS WORLD ON PURPOSE, and that line of setup is the
# whole assertion. Keep it and the un-emitted finding leaves the baseline's own entry with no
# pair, so the STALE branch fails the run by itself and the `rc != 0` below is authored by
# somebody else entirely — the assertion would read a shared rc and conclude the count check
# works. Measured, not feared: with the count line in the baseline, downgrading this very
# `health_bad` to a `warn` survived every assertion in this file. Stripped, the count check is the
# only thing left that can fail this world, so the rc means what it says.
#
# The OUT_GREEN half is load-bearing for a different defect and was kept because sabotage broke
# it: a diagnostic that shouts the sentence in EVERY world, healthy ones included, fails only
# here — assertion 5 stays green, because a `warn` is not a failure.
# ---------------------------------------------------------------------------
write_stub_suite no-count
set_baseline "$(grep -vE '^todo-findings ' <<< "$CALIBRATED")"
health_run

if [ "$HEALTH_RC" -ne 0 ] \
   && grep -q 'did not print the TODO.md finding count' <<< "$HEALTH_OUT" \
   && ! grep -q 'did not print the TODO.md finding count' <<< "$OUT_GREEN"; then
  pass "the count check dies when the suite prints no finding count"
else
  fail "the count check dies when the suite prints no finding count" \
       "the count-less suite fails, saying so, and the world of assertion 5 never says the sentence" \
       "no-count: rc $HEALTH_RC · $(digest "$HEALTH_OUT") // green: rc $RC_GREEN · $(digest "$OUT_GREEN")"
fi

# A blind producer may not have its baseline line called stale.
#
# Note what the assertion above had to do to be written: it DELETES `todo-findings` from the
# baseline first. That was not hygiene, it was working around this defect — with the real baseline
# in place, the count-less world made `sdd health` say in one breath that it had gone blind to the
# backlog and that `todo-findings N` "is no longer a finding — delete the line". Deleting it
# removes the backlog ratchet's only anchor: destructive advice drawn from a measurement that had
# just declared itself impossible. Same world as above, real baseline, both halves demanded.
write_stub_suite no-count
set_baseline "$CALIBRATED"
health_run

if grep -q 'went blind to the backlog' <<< "$HEALTH_OUT" \
   && ! grep -q 'stale baseline' <<< "$HEALTH_OUT" \
   && grep -q "not judged: the check that produces it declared itself blind" <<< "$HEALTH_OUT"; then
  pass "a baseline line whose producer went blind is not called stale"
else
  fail "a baseline line whose producer went blind is not called stale" \
       "the blind sentence, no 'stale baseline', and the line said to be unjudged" \
       "rc $HEALTH_RC · $(digest "$HEALTH_OUT")"
fi

# ---------------------------------------------------------------------------
# 8-11 — the four silent aborts: `set -e` may not eat the rest of the run
#
# cmd_health captures what it reads with `out="$(cmd)"` under the runner's own `set -euo pipefail`.
# When cmd returns non-zero the script dies ON THE ASSIGNMENT, so the health_bad written on the
# next line is dead code and every check after it never runs: the operator gets the header, rc 1,
# and not one word about what went wrong. The command that exists to answer "does the kit still
# measure what it claims to?" was mute in four worlds — and A RED SUITE, the very case it was
# written to report, was one of them.
#
# EVERY ASSERTION HERE DEMANDS TWO HALVES, and the second is what makes it an assertion at all:
# the sentence of the right branch is said, AND something after the site still appears. `rc != 0`
# alone discriminates nothing, because health_bad also ends in rc 1 — an assertion reading only
# the rc stays green with the abort fully in place. Measured, not feared: that is exactly what the
# four probes of the planning session saw (rc 1 in all four, one line of output).
#
# The differential control is OUT_GREEN, the world of assertion 5: it must say none of it.
# ---------------------------------------------------------------------------

# Back to the world OUT_GREEN was read from, so each sabotage below is the ONLY thing standing
# between the fixture and `kit healthy`.
# The catalogue file is restored HERE and not at the end of the world that removes it: green_world
# is what every block below calls to mean "the fixture is back to what OUT_GREEN was read from",
# and a restore living in the block that broke it is one `return` away from leaving every later
# assertion measuring a kit with no catalogue — green, and about nothing.
green_world() { write_stub_suite with-count; clear_skills; set_baseline "$CALIBRATED"; set_test_cmd "$STUB_TEST_CMD"
                cp "$ROOT/tests/check-mutation.sh" "$FIX/tests/check-mutation.sh"; }

# The last line cmd_health prints when it walked the whole way, and the strongest `after` there
# is: reaching it means no check was skipped. Named once because three assertions read it — a
# wording drift would otherwise make three assertions vacuous one at a time and unnoticed.
VERDICT='check(s) failed'
# A check that lives after the suite capture AND after the score read — the "and it carried on"
# half of the two assertions whose site is at the top of cmd_health.
LATER='all 8 gates have a mutation'

green_world
write_stub_suite with-count with-score 1
health_run
OUT_SUITE_RED="$HEALTH_OUT"; RC_SUITE_RED="$HEALTH_RC"

if [ "$RC_SUITE_RED" -ne 0 ] \
   && grep -qF 'suite red' <<< "$OUT_SUITE_RED" \
   && grep -qF "$LATER" <<< "$OUT_SUITE_RED" \
   && grep -qF "$VERDICT" <<< "$OUT_SUITE_RED" \
   && ! grep -qF 'suite red' <<< "$OUT_GREEN"; then
  pass "abort: a red suite is said out loud and the run carries on"
else
  fail "abort: a red suite is said out loud and the run carries on" \
       "rc != 0 and 'suite red' and '$LATER' and '$VERDICT', with the green world saying none of it" \
       "rc $RC_SUITE_RED · $(digest "$OUT_SUITE_RED")"
fi

green_world
write_stub_suite with-count no-score
health_run
OUT_NO_SCORE="$HEALTH_OUT"; RC_NO_SCORE="$HEALTH_RC"

if [ "$RC_NO_SCORE" -ne 0 ] \
   && grep -qF 'health went blind to the mutation' <<< "$OUT_NO_SCORE" \
   && grep -qF "$LATER" <<< "$OUT_NO_SCORE" \
   && grep -qF "$VERDICT" <<< "$OUT_NO_SCORE" \
   && ! grep -qF 'went blind to the mutation' <<< "$OUT_GREEN"; then
  pass "abort: a suite with no score line is said out loud and the run carries on"
else
  fail "abort: a suite with no score line is said out loud and the run carries on" \
       "rc != 0 and 'health went blind to the mutation' and '$LATER' and '$VERDICT'" \
       "rc $RC_NO_SCORE · $(digest "$OUT_NO_SCORE")"
fi

# ---------------------------------------------------------------------------
# 14 — the score's TWO numbers are compared, not merely parsed
#
# `score: 103 caught, 0 known gap(s), of 104` is a catalogue with a mutant ALIVE — an assertion the
# suite does not have, protection the catalogue goes on crediting and nobody owns. The check asked
# only for `0 known gap` and NEVER that `caught == of`, so that line printed `ok` in the one command
# that opts the catalogue in. Not feared: the main branch carried exactly it between PR #12 and
# #13, for days, with every gate green, until a human typed `sdd health`.
#
# DIFFERENTIAL, and it has to be: a world alone distinguishes nothing, because `health_bad` and a
# crash share the rc, and because a check that refused EVERY score would satisfy the survivor half
# on its own. Two worlds differing in exactly two digits, compared against each other.
#
# The `$LATER`/`$VERDICT` half is the `abort:` family's, and it belongs here for the same reason:
# this branch sits at the same site, and a refusal that ate the rest of the run would be a second
# defect wearing the first one's clothes.
# ---------------------------------------------------------------------------
# DERIVED off CATALOG_DEFINED, and no longer the hand-written 104/103 pair this assertion was born
# with: the survivor world has to differ from the full one in the two numbers under test and in
# NOTHING ELSE, and since the catalogue floor a size the fixture's tests/check-mutation.sh does not
# back is refused one branch earlier. Left at 104, the full world would fail for the floor's reason
# and this assertion would report the survivor comparison it never made.
SCORE_FULL="score: $CATALOG_DEFINED caught, 0 known gap(s), of $CATALOG_DEFINED"
SCORE_SURVIVOR="score: $((CATALOG_DEFINED - 1)) caught, 0 known gap(s), of $CATALOG_DEFINED"

green_world
write_stub_suite with-count with-score 0 "$SCORE_FULL"
health_run
OUT_SCORE_FULL="$HEALTH_OUT"; RC_SCORE_FULL="$HEALTH_RC"

green_world
write_stub_suite with-count with-score 0 "$SCORE_SURVIVOR"
health_run
OUT_SCORE_SURV="$HEALTH_OUT"; RC_SCORE_SURV="$HEALTH_RC"

if [ "$RC_SCORE_FULL" -eq 0 ] \
   && grep -qF "mutation: $SCORE_FULL" <<< "$OUT_SCORE_FULL" \
   && grep -qF 'kit healthy' <<< "$OUT_SCORE_FULL" \
   && ! grep -qF 'survivor' <<< "$OUT_SCORE_FULL" \
   && [ "$RC_SCORE_SURV" -ne 0 ] \
   && grep -qF "mutation: $((CATALOG_DEFINED - 1)) of $CATALOG_DEFINED caught" <<< "$OUT_SCORE_SURV" \
   && grep -qF 'survivor' <<< "$OUT_SCORE_SURV" \
   && grep -qF "$LATER" <<< "$OUT_SCORE_SURV" \
   && grep -qF "$VERDICT" <<< "$OUT_SCORE_SURV"; then
  pass "mutation: a score whose caught differs from total is refused"
else
  fail "mutation: a score whose caught differs from total is refused" \
       "the full score reaches 'kit healthy' saying nothing of survivors; the 103-of-104 one fails naming BOTH numbers, and '$LATER' and '$VERDICT' still appear" \
       "full: rc $RC_SCORE_FULL · $(digest "$OUT_SCORE_FULL") // survivor: rc $RC_SCORE_SURV · $(digest "$OUT_SCORE_SURV")"
fi

# ---------------------------------------------------------------------------
# 16 — the catalogue's SIZE is judged, not only the agreement of its two numbers
#
# Assertion 14 made `caught == of` a requirement. `score: 0 caught, 0 known gap(s), of 0` satisfies
# it perfectly: `CATALOG=()` runs the loop zero times, `errors` stays 0, the suite exits 0, and
# cmd_health printed `ok`, set catalogue_green=1 and WROTE THE STAMP — so gate_PR opened over a
# catalogue that measured nothing at all. A catalogue merely NARROWED (`of 3`) does the same. Both
# reproduced in the QA phase of this mission, with the verdict's own parse extracted verbatim.
#
# It was the last count of cmd_health with no anti-vacuity floor, beside LINT_FLOOR, SURFACE_FLOOR,
# CAPTURE_FLOOR and REVIEW_FLOOR — and the emptiest possible loop printing the greenest possible
# line is this mission's own thesis, standing in the artifact the mission produced.
#
# THREE worlds, and the third is what makes the first two an assertion: a check that refused every
# score would satisfy the two refusals on its own, exactly as assertion 14's pair does. The green
# leg demands `kit healthy` AND the stamp line, because "does not become a green stamp" is the
# property, and a refusal that also stopped stamping the healthy world would be a second defect
# wearing the first one's clothes.
#
# The `$LATER`/`$VERDICT` half is the `abort:` family's, for the reason its own block gives: this
# branch sits at the same site as the two above it, and a refusal that ate the rest of the run
# would report as a refusal while blinding six checks.
# ---------------------------------------------------------------------------
CATALOG_FLOOR_DESC='mutation: a catalogue too small to have measured anything is refused'
SCORE_EMPTY='score: 0 caught, 0 known gap(s), of 0'
SCORE_NARROW='score: 3 caught, 0 known gap(s), of 3'
STAMPED='mutation stamp written'

green_world
write_stub_suite with-count with-score 0 "$SCORE_EMPTY"
health_run
OUT_CAT_EMPTY="$HEALTH_OUT"; RC_CAT_EMPTY="$HEALTH_RC"

green_world
write_stub_suite with-count with-score 0 "$SCORE_NARROW"
health_run
OUT_CAT_NARROW="$HEALTH_OUT"; RC_CAT_NARROW="$HEALTH_RC"

# The FLOOR's own world, and it is not decoration: with the catalogue file gone, the size read off
# disk is 0 and `of 0` AGREES with it — the equality reads 0 == 0 and hands the emptiest possible
# run a green. Measured, not feared: with the floor clause removed and the equality kept, the two
# worlds above stay red and this one goes green, which is the whole reason it is here.
#
# REMOVED rather than emptied, because that arms a second thing in the same world: `grep -c` over a
# missing file prints NOTHING, so the size lands as the empty string, and an arithmetic test
# against it errors out to FALSE — every branch of the verdict skipped and the run walking into
# `ok`. Refusing an unreadable catalogue and refusing an empty one are one sentence here, and this
# world is what keeps both halves of it honest.
green_world
rm -f "$FIX/tests/check-mutation.sh"
[ ! -f "$FIX/tests/check-mutation.sh" ] \
  || broken "the fixture still carries a catalogue file — the floor world was never armed, and any verdict over it is a verdict about nothing"
write_stub_suite with-count with-score 0 "$SCORE_EMPTY"
health_run
OUT_CAT_GONE="$HEALTH_OUT"; RC_CAT_GONE="$HEALTH_RC"

green_world
health_run
OUT_CAT_REAL="$HEALTH_OUT"; RC_CAT_REAL="$HEALTH_RC"

if [ "$RC_CAT_EMPTY" -ne 0 ] \
   && grep -qF "the catalogue ran 0 of the $CATALOG_DEFINED" <<< "$OUT_CAT_EMPTY" \
   && ! grep -qF "$STAMPED" <<< "$OUT_CAT_EMPTY" \
   && grep -qF "$LATER" <<< "$OUT_CAT_EMPTY" \
   && grep -qF "$VERDICT" <<< "$OUT_CAT_EMPTY" \
   && [ "$RC_CAT_NARROW" -ne 0 ] \
   && grep -qF "the catalogue ran 3 of the $CATALOG_DEFINED" <<< "$OUT_CAT_NARROW" \
   && ! grep -qF "$STAMPED" <<< "$OUT_CAT_NARROW" \
   && [ "$RC_CAT_GONE" -ne 0 ] \
   && grep -qF 'the catalogue ran 0 of the 0 mutant(s)' <<< "$OUT_CAT_GONE" \
   && ! grep -qF "$STAMPED" <<< "$OUT_CAT_GONE" \
   && [ "$RC_CAT_REAL" -eq 0 ] \
   && grep -qF 'kit healthy' <<< "$OUT_CAT_REAL" \
   && grep -qF "$STAMPED" <<< "$OUT_CAT_REAL" \
   && ! grep -qF 'the catalogue ran' <<< "$OUT_CAT_REAL"; then
  pass "$CATALOG_FLOOR_DESC"
else
  fail "$CATALOG_FLOOR_DESC" \
       "'of 0' and 'of 3' both fail naming the size the catalogue defines ($CATALOG_DEFINED), a catalogue that is GONE fails on the floor at 0 of 0, none of the three writes the stamp, and '$LATER' and '$VERDICT' are still printed; the real size reaches 'kit healthy', stamps, and never says the sentence" \
       "empty: rc $RC_CAT_EMPTY · $(digest "$OUT_CAT_EMPTY") // narrowed: rc $RC_CAT_NARROW · $(digest "$OUT_CAT_NARROW") // gone: rc $RC_CAT_GONE · $(digest "$OUT_CAT_GONE") // real: rc $RC_CAT_REAL · $(digest "$OUT_CAT_REAL")"
fi

# ---------------------------------------------------------------------------
# 17 — the `score:` line is READ: its shape, and which one (issue #104)
#
# Two holes in the read that blocks 14 and 16 rely on, both measured on 8033a79 with this file green.
# The SHAPE branch: a `score:` present and unparseable has to fail, and with `elif false` in its
# place the three `[ "" -ne … ]` error out to false, the `else` credits the round and the run
# STAMPS. The LAST line: the catalogue's verdict is the last `score:` the suite prints, and
# `grep -m1` took the first — a green line above a red one stamped. One world each, and the green
# leg is block 16's real-size world, which reached `kit healthy` and stamped.
# ---------------------------------------------------------------------------
SCORE_DESC="mutation: a 'score:' line that does not parse, or a green one above the last, is refused"
SCORE_TWISTED="score: $CATALOG_DEFINED caught, 0 known gaps, of $CATALOG_DEFINED"
green_world
write_stub_suite with-count with-score 0 "$SCORE_TWISTED"
health_run
OUT_SCORE_TWIST="$HEALTH_OUT"; RC_SCORE_TWIST="$HEALTH_RC"
green_world
write_stub_suite with-count with-score 0 "$SCORE_FULL"$'\n'"$SCORE_SURVIVOR"
[ "$(bash "$FIX/tests/run-all.sh" --with-mutation 2>/dev/null | grep -c '^score: ' || true)" = 2 ] \
  || broken "the two-score stub was not armed — a verdict over it would be about one line, not two"
health_run
OUT_SCORE_TWO="$HEALTH_OUT"; RC_SCORE_TWO="$HEALTH_RC"
if [ "$RC_SCORE_TWIST" -ne 0 ] \
   && grep -qF "the 'score:' line no longer parses" <<< "$OUT_SCORE_TWIST" \
   && ! grep -qF "$STAMPED" <<< "$OUT_SCORE_TWIST" \
   && grep -qF "$LATER" <<< "$OUT_SCORE_TWIST" \
   && [ "$RC_SCORE_TWO" -ne 0 ] \
   && grep -qF "mutation: $((CATALOG_DEFINED - 1)) of $CATALOG_DEFINED caught" <<< "$OUT_SCORE_TWO" \
   && ! grep -qF "$STAMPED" <<< "$OUT_SCORE_TWO" \
   && grep -qF "$STAMPED" <<< "$OUT_CAT_REAL"; then
  pass "$SCORE_DESC"
else
  fail "$SCORE_DESC" \
       "the twisted line fails saying it no longer parses, the green-above-red pair fails on the LAST line's survivor, neither stamps, and the real-size world above still stamps" \
       "twisted: rc $RC_SCORE_TWIST · $(digest "$OUT_SCORE_TWIST") // two: rc $RC_SCORE_TWO · $(digest "$OUT_SCORE_TWO")"
fi

# A kit that is not a git checkout — an install made by plain copy, which is the $SDD_HOME every
# target repo falls back to. The stamp keys on TRACKED content (ADR 0014, increment I4), so there is
# nothing to key on and nothing may be stamped; and no gate can ever demand a stamp there (gate_PR
# reads it at $REPO_ROOT, always a git toplevel), so the refusal is a WARNING and not a failure — a
# failure would be a red line no remedy removes. `.git` is moved aside and back, so the world after
# this one is the checkout it always was. Differential floor: OUT_CAT_REAL above, the same fixture
# WITH its .git, was stamped.
NOGIT_DESC='stamp: a kit that is not a git checkout is warned about, never stamped, and health stays green'
green_world
mv "$FIX/.git" "$FIX/.git.aside"
health_run
OUT_NOGIT="$HEALTH_OUT"; RC_NOGIT="$HEALTH_RC"
mv "$FIX/.git.aside" "$FIX/.git"
if [ "$RC_NOGIT" -eq 0 ] \
   && grep -qF 'kit healthy' <<< "$OUT_NOGIT" \
   && grep -qF 'is not a git checkout — no gate can demand a mutation stamp here; none written' <<< "$OUT_NOGIT" \
   && ! grep -qF 'nothing was stamped:' <<< "$OUT_NOGIT" \
   && ! grep -qF "$STAMPED" <<< "$OUT_NOGIT" \
   && grep -qF "$STAMPED" <<< "$OUT_CAT_REAL"; then
  pass "$NOGIT_DESC"
else
  fail "$NOGIT_DESC" \
       "rc 0, 'kit healthy', the 'not a git checkout' warning, no 'nothing was stamped:', no '$STAMPED', and the same fixture with its .git stamped" \
       "rc $RC_NOGIT · $(digest "$OUT_NOGIT")"
fi

# ---------------------------------------------------------------------------
# 21 — the skip: a key already measured green runs the fast suite and not the catalogue
#
# `sdd health` used to run the whole catalogue on every call, even over content whose key was
# already measured green: 10 h 58 min for PR #327, a diff of TODO.md and the ratchet alone. Now a
# key in the set runs the suite WITHOUT --with-mutation and says so, `--full` forces the catalogue,
# and only the catalogue's own verdict takes a key away (ADR 0021 §3 and §4). Prefixed `skip:`.
#
# The skip is read off the CALL, as `surface:` reads it: the argv the stub suite recorded, and the
# file has to EXIST — a skip that stopped calling the suite would otherwise read as a skip.
#
# ⚠️ The key is the CONTENT: a red stub or a survivor score is a tracked file with other bytes, so
# its key is one no green run of this fixture ever writes. Those states get a stamp forged with the
# recipe docs/failure-modes.md gives the operator, and the recipe is trusted only because it
# answers the name of the stamp the runner itself wrote over the green content — a wrong recipe
# makes those worlds fail closed (no skip), never pass.
# ---------------------------------------------------------------------------
SKIP_LINE='catalogue skipped'
SKIP_STAMPS="$FIX/.git/sdd-mutation/stamps"
# What the stub suite was handed in the last run, or ABSENT when nothing called it.
stub_argv() { if [ -e "$FIX/tests/stub-argv.txt" ]; then cat "$FIX/tests/stub-argv.txt"; else printf 'ABSENT'; fi; }
fixture_key() { # fixture_key — the content key of $FIX as it stands, by the operator's recipe
  ( CDPATH='' cd "$FIX" && git ls-files -z -c -- bin tests templates config agents ':(exclude)tests/health-baseline.txt' \
      | LC_ALL=C sort -zu | xargs -0 -r md5sum | md5sum | cut -d' ' -f1 ) 2>/dev/null || true
}
forge_stamp() { # forge_stamp — a stamp for the CURRENT content of $FIX, in the runner's format; prints the key
  local key; key="$(fixture_key)"
  [ -n "$key" ] || return 1
  mkdir -p "$SKIP_STAMPS" && printf '%s\nmeasured: forged by tests/check-health.sh\n' "$key" > "$SKIP_STAMPS/$key" \
    && printf '%s\n' "$key"
}

# A skip is not a measurement, so it WRITES nothing: a skip that rewrote stamps/<key> would put a
# `measured:` of now over an empty `score:` line, and the next skip would announce a catalogue run
# that never happened (mut_HEALTH_skip_writes). The line is ONE, and it carries the provenance of
# the key it trusts, the `measured:` the runner wrote under the key (mut_HEALTH_skip_line_unsourced).
SKIP1_DESC='skip: a key measured green runs the suite without the catalogue, and the line names --full'
green_world
health_run
OUT_SKIP_MEASURE="$HEALTH_OUT"; ARGV_SKIP_MEASURE="$(stub_argv)"
KEY_WRITTEN="$(ls -A "$SKIP_STAMPS" 2>/dev/null || true)"
KEY_RECIPE="$(fixture_key)"
health_run_keep
OUT_SKIP="$HEALTH_OUT"; RC_SKIP="$HEALTH_RC"; ARGV_SKIP="$(stub_argv)"
SKIP_LINES="$(grep -F "$SKIP_LINE" <<< "$OUT_SKIP" || true)"
SKIP_LINES_N="$(grep -c . <<< "$SKIP_LINES" || true)"
if grep -qF "$STAMPED" <<< "$OUT_SKIP_MEASURE" \
   && grep -qF -- '--with-mutation' <<< "$ARGV_SKIP_MEASURE" \
   && ! grep -qF "$SKIP_LINE" <<< "$OUT_SKIP_MEASURE" \
   && [ "$ARGV_SKIP" != ABSENT ] && ! grep -qF -- '--with-mutation' <<< "$ARGV_SKIP" \
   && [ "$RC_SKIP" -eq 0 ] && grep -qF 'kit healthy' <<< "$OUT_SKIP" \
   && [ "$SKIP_LINES_N" = 1 ] && grep -qE "$SKIP_LINE.*\(measured: .*--full" <<< "$SKIP_LINES" \
   && ! grep -qF "$STAMPED" <<< "$OUT_SKIP"; then
  pass "$SKIP1_DESC"
else
  fail "$SKIP1_DESC" \
       "the first run measures and stamps (argv --with-mutation); the second calls the suite with no flag, rc 0, 'kit healthy', ONE line saying '$SKIP_LINE' with the key's '(measured: …' and naming --full, and '$STAMPED' nowhere" \
       "first: argv '$ARGV_SKIP_MEASURE' · $(digest "$OUT_SKIP_MEASURE") // second: rc $RC_SKIP, argv '$ARGV_SKIP', $SKIP_LINES_N skip line(s), '$STAMPED' said $(grep -cF "$STAMPED" <<< "$OUT_SKIP" || true)× · $(digest "$OUT_SKIP")"
fi

# --full over the key the world above left standing, then --full beside --release, which never runs
# the suite: refused by name, before anything is measured.
SKIP2_DESC='skip: --full runs the catalogue over a key already measured, and --full beside --release is refused'
health_run_keep --full
OUT_FULL="$HEALTH_OUT"; RC_FULL="$HEALTH_RC"; ARGV_FULL="$(stub_argv)"
health_run_keep --full --release
OUT_FULL_REL="$HEALTH_OUT"; RC_FULL_REL="$HEALTH_RC"; ARGV_FULL_REL="$(stub_argv)"
if [ -n "$KEY_WRITTEN" ] && [ -f "$SKIP_STAMPS/$KEY_WRITTEN" ] \
   && grep -qF -- '--with-mutation' <<< "$ARGV_FULL" \
   && ! grep -qF "$SKIP_LINE" <<< "$OUT_FULL" \
   && [ "$RC_FULL" -eq 0 ] && grep -qF "$STAMPED" <<< "$OUT_FULL" \
   && [ "$RC_FULL_REL" -ne 0 ] && [ "$ARGV_FULL_REL" = ABSENT ] \
   && grep -qF -- '--full measures the catalogue, and --release never runs the suite' <<< "$OUT_FULL_REL"; then
  pass "$SKIP2_DESC"
else
  fail "$SKIP2_DESC" \
       "--full over a stamped key calls the suite with --with-mutation, rc 0, stamps again; --full --release exits non-zero naming the clash, with no suite called" \
       "full: rc $RC_FULL, argv '$ARGV_FULL' · $(digest "$OUT_FULL") // full+release: rc $RC_FULL_REL, argv '$ARGV_FULL_REL' · $(head -3 <<< "$OUT_FULL_REL" | tr '\n' ' ')"
fi

# The red suite comes back over a key in the set. Health is red and says so with the command that
# reproduces what ran — the fast suite — and the key stays: with the key equal, the red comes from
# outside it or from the machine, and gate_REVIEW already refuses a red TEST_CMD (ADR 0021 §4).
SKIP3_DESC='skip: a red suite over a measured key fails health and keeps the key'
write_stub_suite with-count with-score 1
KEY_RED="$(forge_stamp || true)"
health_run_keep
OUT_SKIP_RED="$HEALTH_OUT"; RC_SKIP_RED="$HEALTH_RC"; ARGV_SKIP_RED="$(stub_argv)"
if [ -n "$KEY_WRITTEN" ] && [ "$KEY_WRITTEN" = "$KEY_RECIPE" ] \
   && [ -n "$KEY_RED" ] && [ "$KEY_RED" != "$KEY_WRITTEN" ] \
   && [ "$ARGV_SKIP_RED" != ABSENT ] && ! grep -qF -- '--with-mutation' <<< "$ARGV_SKIP_RED" \
   && [ "$RC_SKIP_RED" -eq 1 ] && grep -qF "$SKIP_LINE" <<< "$OUT_SKIP_RED" \
   && grep -qF 'suite red (rc 1) — run tests/run-all.sh to see it' <<< "$OUT_SKIP_RED" \
   && [ -f "$SKIP_STAMPS/$KEY_RED" ] && ! grep -qF "$STAMPED" <<< "$OUT_SKIP_RED"; then
  pass "$SKIP3_DESC"
else
  fail "$SKIP3_DESC" \
       "the recipe answers the key the runner wrote; over the red stub's own key the suite is called with no flag, rc 1, 'suite red (rc 1) — run tests/run-all.sh to see it', stamps/<that key> is still there, and '$STAMPED' nowhere" \
       "recipe '$KEY_RECIPE' vs written '$KEY_WRITTEN' · red key '$KEY_RED' $( [ -f "$SKIP_STAMPS/$KEY_RED" ] && echo kept || echo gone ) · rc $RC_SKIP_RED, argv '$ARGV_SKIP_RED' · $(digest "$OUT_SKIP_RED")"
fi

# Under --full the catalogue runs and judges the key: a survivor takes it away, and a red suite over
# a clean score does not — that red is about the suite, which the key does not describe. Nor does it
# WRITE one: a stamp is the catalogue green as a whole, the suite and the score (ADR 0021 §2), and
# this red half is the only world of the kit that asks whether a catalogue run over a red suite and
# a clean score stamps. The `abort:` world above runs that same catalogue, but reads only that the
# red is said and the run carries on, never $STAMPED; and world 6 of check-gates.sh is a skip since
# ADR 0021. So this is where that half is measured.
SKIP4_DESC="skip: only the catalogue's verdict takes a key away — a survivor does, a red suite over a clean score does not"
write_stub_suite with-count with-score 0 "$SCORE_SURVIVOR"
KEY_SURV="$(forge_stamp || true)"
SURV_BEFORE=gone; [ -n "$KEY_SURV" ] && [ -f "$SKIP_STAMPS/$KEY_SURV" ] && SURV_BEFORE=kept
health_run_keep --full
OUT_SURV="$HEALTH_OUT"; ARGV_SURV="$(stub_argv)"
SURV_AFTER=gone; [ -n "$KEY_SURV" ] && [ -f "$SKIP_STAMPS/$KEY_SURV" ] && SURV_AFTER=kept
write_stub_suite with-count with-score 1
KEY_RED_FULL="$(forge_stamp || true)"
health_run_keep --full
OUT_RED_FULL="$HEALTH_OUT"; ARGV_RED_FULL="$(stub_argv)"
RED_AFTER=gone; [ -n "$KEY_RED_FULL" ] && [ -f "$SKIP_STAMPS/$KEY_RED_FULL" ] && RED_AFTER=kept
if [ -n "$KEY_WRITTEN" ] && [ "$KEY_WRITTEN" = "$KEY_RECIPE" ] \
   && [ "$SURV_BEFORE|$SURV_AFTER|$RED_AFTER" = "kept|gone|kept" ] \
   && grep -qF -- '--with-mutation' <<< "$ARGV_SURV" && grep -qF 'survivor' <<< "$OUT_SURV" \
   && grep -qF -- '--with-mutation' <<< "$ARGV_RED_FULL" && grep -qF 'suite red' <<< "$OUT_RED_FULL" \
   && ! grep -qF "$STAMPED" <<< "$OUT_RED_FULL"; then
  pass "$SKIP4_DESC"
else
  fail "$SKIP4_DESC" \
       "kept|gone|kept (the survivor's key before and after --full, the red suite's key after --full), both runs calling the catalogue, and the red one writing no stamp" \
       "$SURV_BEFORE|$SURV_AFTER|$RED_AFTER · survivor: argv '$ARGV_SURV' · $(digest "$OUT_SURV") // red: argv '$ARGV_RED_FULL', '$STAMPED' said $(grep -cF "$STAMPED" <<< "$OUT_RED_FULL" || true)× · $(digest "$OUT_RED_FULL")"
fi

# The place is the git common directory (ADR 0021 §1): the key the main checkout measured is the
# key a linked worktree of the same clone skips over. The worktree checks out the committed $FIX, so
# its content and key are the main checkout's only while $FIX carries no edit to a tracked file of
# the five paths — asked first. Its stub writes the argv into $FIX by absolute path, which is why
# the file is removed between the two runs. It has no baseline (untracked), so its rc is not read.
SKIP5_DESC='skip: a linked worktree skips over the key its main checkout measured'
green_world
SKIP_DIRTY="$(git -C "$FIX" status --porcelain --untracked-files=no -- bin tests templates config agents 2>&1)"
[ -z "$SKIP_DIRTY" ] \
  || broken "the linked-worktree skip world starts from a fixture whose tracked content differs from its commit ($SKIP_DIRTY) — the worktree would carry another key"
health_run
OUT_WT_MAIN="$HEALTH_OUT"
SKIP_WT="$WORK/kit-wt"
git -C "$FIX" worktree add -q --detach "$SKIP_WT" >/dev/null 2>&1 \
  || broken "the linked-worktree skip world could not add a worktree of the fixture at $SKIP_WT"
rm -f "$FIX/tests/stub-argv.txt"
OUT_WT="$( cd "$SKIP_WT" && HOME="$FIX/home" NO_COLOR=1 ./bin/sdd health 2>&1 )" || true
ARGV_WT="$(stub_argv)"
git -C "$FIX" worktree remove --force "$SKIP_WT" >/dev/null 2>&1 || true
if grep -qF "$STAMPED" <<< "$OUT_WT_MAIN" \
   && [ "$ARGV_WT" != ABSENT ] && ! grep -qF -- '--with-mutation' <<< "$ARGV_WT" \
   && grep -qE "$SKIP_LINE.*--full" <<< "$OUT_WT"; then
  pass "$SKIP5_DESC"
else
  fail "$SKIP5_DESC" \
       "the main checkout stamps; the worktree's health calls the suite with no flag and says '$SKIP_LINE'" \
       "main: $(digest "$OUT_WT_MAIN") // worktree: argv '$ARGV_WT' · $(digest "$OUT_WT")"
fi

# The third site says nothing on its own — a machine with no plugins cache is not a defect, it is
# a machine, and health_provenance SKIPS what is not installed. So this one is written as a pure
# DIFFERENTIAL: the two worlds have to reach the SAME verdict, and the floor underneath (both
# reach `kit healthy`, and the line compared is not empty) is what stops two identical silences
# from satisfying it. Today they are not the same at all — the cacheless one dies inside `find`,
# three ok lines and out, because `find` on a missing directory returns 1 under pipefail.
green_world
health_run
OUT_CACHE="$HEALTH_OUT"; RC_CACHE="$HEALTH_RC"
rm -rf "$FIX/home/.claude/plugins"
health_run
OUT_NO_CACHE="$HEALTH_OUT"; RC_NO_CACHE="$HEALTH_RC"
PROV_WITH="$(grep 'provenance:' <<< "$OUT_CACHE")"
PROV_WITHOUT="$(grep 'provenance:' <<< "$OUT_NO_CACHE")"

if [ "$RC_CACHE" -eq 0 ] && [ "$RC_NO_CACHE" -eq 0 ] \
   && grep -qF 'kit healthy' <<< "$OUT_NO_CACHE" \
   && [ -n "$PROV_WITH" ] && [ "$PROV_WITH" = "$PROV_WITHOUT" ]; then
  pass "abort: a machine with no plugins cache reads the same as one with an empty cache"
else
  fail "abort: a machine with no plugins cache reads the same as one with an empty cache" \
       "both worlds rc 0 and 'kit healthy', and one same non-empty provenance line" \
       "with cache: rc $RC_CACHE '$PROV_WITH' // without: rc $RC_NO_CACHE '$PROV_WITHOUT' · $(digest "$OUT_NO_CACHE")"
fi

# The fourth site is the ratchet's own first line, and the one with no later CHECK to point at —
# the ratchet IS the last one. So the `after` half is the verdict itself, which is also why
# health_ratchet may not return non-zero: a function that fails under `set -e` eats the verdict
# just as thoroughly as an assignment does, and the operator loses the count of what failed.
green_world
set_baseline '# every line commented out, and not one live finding'
health_run
OUT_DEAD_BL="$HEALTH_OUT"; RC_DEAD_BL="$HEALTH_RC"

if [ "$RC_DEAD_BL" -ne 0 ] \
   && grep -qF 'finding outside the baseline' <<< "$OUT_DEAD_BL" \
   && grep -qF "$VERDICT" <<< "$OUT_DEAD_BL" \
   && ! grep -qF 'finding outside the baseline' <<< "$OUT_GREEN"; then
  pass "abort: a baseline with no live line is said out loud and the run carries on"
else
  fail "abort: a baseline with no live line is said out loud and the run carries on" \
       "rc != 0 and 'finding outside the baseline' and '$VERDICT', with the green world saying neither" \
       "rc $RC_DEAD_BL · $(digest "$OUT_DEAD_BL")"
fi

# ---------------------------------------------------------------------------
# 12 — the policy is written where the next mission walks into it
#
# The backlog ratchet is the one finding of cmd_health whose owner is not a TODO.md entry but the
# FILE, so the only thing that can tell the next session what the number means is prose. Prose
# nobody measures is how the count would drift back to being folklore with the mechanism still
# running — the failure this mission exists to end, one level up.
#
# STRUCTURAL, never a Portuguese word. TODO.md and CLAUDE.md are content in this repo's
# OUTPUT_LANG, and a rule keyed on their prose would break the day a target repo declares another
# one — the same reasoning that keeps tests/check-todo.sh out of tests/lang-allowlist.txt. What is
# demanded are the two literals the policy cannot be stated without: the check-id bin/sdd emits
# and the file that freezes it.
#
# BOTH halves, the way check-checkpoint.sh's own doc_rule demands both of its own. Measured, not
# assumed: TODO.md already carries `health-baseline.txt` in an unrelated finding, so the filename
# alone is satisfied today by a document that says nothing about the ratchet at all. The check-id
# alone is the mirror gap — it says what is emitted without saying that it is frozen.
#
# ⚠️ THIS IS THE ONE RULE IN THIS FILE THE MUTATION CATALOGUE CANNOT REACH. Every mut_HEALTH_*
# sabotages bin/sdd, and no sabotage of bin/sdd can make a document say less — the house rule for
# that is a probe of the sensor's own, so the rule carries four, and they run BEFORE the verdict.
# A doc_rule that had stopped discriminating would otherwise report a clean policy over documents
# it never read, which is the fail-open shape this repo pays the most for.
# ---------------------------------------------------------------------------
POLICY_ID='todo-findings'
POLICY_FILE='health-baseline.txt'
POLICY_DOCS='CLAUDE.md TODO.md'
POLICY_DESC='the ratchet policy is written where the next mission meets it'

doc_rule() { # doc_rule <path> — 0 when the document states the ratchet policy
  local path="$1"
  [ -r "$path" ] || return 1
  grep -qF -- "$POLICY_ID" "$path" && grep -qF -- "$POLICY_FILE" "$path"
}

# policy_silent <root> — the documents of POLICY_DOCS that do not state the policy, space-joined.
policy_silent() {
  local root="$1" d out=""
  for d in $POLICY_DOCS; do
    if ! doc_rule "$root/$d"; then
      if [ -z "$out" ]; then out="$d"; else out="$out $d"; fi
    fi
  done
  printf '%s' "$out"
}

# policy_report <root> — the VERDICT, over any root. Parameterised for one reason only: a probe
# has to be able to run this block, not just the function under it. The rule that probes measure
# the PATH and not only the parser was learned in check-todo.sh, where every probe proved the
# parser right while the caller counted with a grep that did not.
policy_report() {
  local silent; silent="$(policy_silent "$1")"
  if [ -z "$silent" ]; then
    pass "$POLICY_DESC"
    return 0
  fi
  fail "$POLICY_DESC" \
       "$POLICY_DOCS each carry the literals '$POLICY_ID' and '$POLICY_FILE'" \
       "silent in: $silent"
  return 1
}

# ── the probes ────────────────────────────────────────────────────────────────────────────────
# broken() and not fail(): a policy rule that stopped discriminating makes the verdict below a
# verdict about nothing, and one red assertion among eight would be outvoted by seven green ones.
# Same reasoning as every other SENSOR-BROKEN here.
#
# They drive the real verdict path over fabricated roots, one document at a time, because the
# THREE layers degrade separately: the two literals (doc_rule), which document is looked at
# (policy_silent), and whether a silent world is actually reported (policy_report). Dropping
# TODO.md from POLICY_DOCS leaves the real repo green today, since both documents state the
# policy — the probe with a silent TODO.md is the only thing that notices.
PROBE_ROOT="$WORK/policy"
mkdir -p "$PROBE_ROOT"
STATES="the ratchet freezes $POLICY_ID in tests/$POLICY_FILE"
QUIET='a document about something else entirely'

probe_policy() { # probe_policy <name> <expected silent list> <CLAUDE.md line> <TODO.md line>
  local name="$1" want="$2" got
  printf '%s\n' "$3" > "$PROBE_ROOT/CLAUDE.md"
  printf '%s\n' "$4" > "$PROBE_ROOT/TODO.md"
  got="$(policy_silent "$PROBE_ROOT")"
  [ "$got" = "$want" ] \
    || broken "policy probe '$name' reported silent:'$got', expected silent:'$want' — the rule stopped discriminating, so its verdict on the real documents means nothing"
}

probe_policy 'both silent'              'CLAUDE.md TODO.md'  "$QUIET"  "$QUIET"
probe_policy 'the check-id alone'       'CLAUDE.md'          "the ratchet emits $POLICY_ID"         "$STATES"
probe_policy 'the file name alone'      'CLAUDE.md'          "the baseline is tests/$POLICY_FILE"   "$STATES"
# ⚠️ There is no `a silent CLAUDE.md` / `a silent TODO.md` pair here, and their absence is a
# RESULT, not an oversight. Both were written, and the 14-degradation coverage matrix showed each
# of them was subsumed: every sabotage they caught was caught by something else in this block, so
# neither was ever the sole reason a degraded sensor went red. `both silent` carries the
# per-document rule on its own — its expected value names both files, so a document dropped from
# POLICY_DOCS shows up there. Removed rather than documented, the way check-health's own
# `1 check(s) failed` set was: a rule no single sabotage needs is decoration.

# An unreadable document is a rule with nowhere to live, never a rule that is satisfied. It gets
# a world of its OWN rather than being folded into the verdict probes below, and the coverage
# matrix is why: sharing one world with them left no sabotage that this rule alone could catch,
# and a rule no sabotage can isolate is decoration by this repo's own standard.
printf '%s\n' "$STATES" > "$PROBE_ROOT/TODO.md"; rm -f "$PROBE_ROOT/CLAUDE.md"
PROBE_GONE="$(policy_silent "$PROBE_ROOT")"
[ "$PROBE_GONE" = 'CLAUDE.md' ] \
  || broken "policy probe 'a document that does not exist' reported silent:'$PROBE_GONE', expected silent:'CLAUDE.md' — an unreadable document is a rule with nowhere to live, not a satisfied one"

# The verdict block itself, over BOTH worlds, on a document that exists. Run in a SUBSHELL so the
# output and the `fails` increment die with it. Without the silent world, the two lines that turn
# a silent document into a red run are the one layer no probe touches. Without the green world,
# a verdict that refused EVERY world would satisfy the silent one while distinguishing nothing —
# the anti-vacuity floor, and the only thing that catches `if false; then`.
printf '%s\n' "$QUIET" > "$PROBE_ROOT/CLAUDE.md"
PROBE_OUT="$( policy_report "$PROBE_ROOT" 2>&1 )"; PROBE_RC=$?
[ "$PROBE_RC" -ne 0 ] && grep -q 'silent in: CLAUDE.md' <<< "$PROBE_OUT" \
  || broken "the policy verdict reported rc $PROBE_RC over a world with a silent document — the rule discriminates and the report does not say so"
printf '%s\n' "$STATES" > "$PROBE_ROOT/CLAUDE.md"
PROBE_OUT="$( policy_report "$PROBE_ROOT" 2>&1 )"; PROBE_RC=$?
[ "$PROBE_RC" -eq 0 ] && grep -qF "  ok    $POLICY_DESC" <<< "$PROBE_OUT" \
  || broken "the policy verdict reported rc $PROBE_RC over a world where both documents state the policy — a rule that refuses every world distinguishes nothing"

# The live call is not here: both rule verdicts are issued from the counted list at the foot of
# this file. See the block there for why the two calls stopped being two statements.

# ---------------------------------------------------------------------------
# surface: the mutation catalogue is opt-in, and `sdd health` is the one caller that opts in
#
# The catalogue used to ride inside TEST_CMD. Measured, on this machine, with nothing else on it:
# one gate's suite held the working tree for over ten minutes. That is not a comfort problem — it
# made a PHASE unsatisfiable. Three REVIEW sessions of 20260818-lote-facil in a row ended their
# turn with the words "waiting for the suite", and in a headless `claude -p` session ending the
# turn IS ending the session; nobody wakes it up. US$ 104 of review bought no review.
#
# So the catalogue moved to `sdd health`. NOTHING WAS LOOSENED — every assertion is still demanded,
# once, by the command whose whole job is asking whether the kit still measures what it claims to.
# What these three assertions hold shut is the pair of ways that sentence could quietly stop being
# true, and they are opposite ways:
#
#   1. the fast suite grows the catalogue back        → gates go back to ten minutes
#   3. `sdd health` stops asking for it               → NOBODY runs it, and the kit goes blind
#
# 3 is the expensive one and it is silent: `sdd health` would still print `suite green`, still find
# no `score:` line, and say `health went blind to the mutation` — accusing check-mutation.sh of a
# defect that lives in its own caller. 2 is what keeps 1 and 3 from being satisfiable by a
# degenerate `--list`: the two lists compared against EACH OTHER, differing by exactly one line.
#
# `^mutation: ` is a contract across two files, like the `score:` line already is: tests/run-all.sh
# names the step, this file reads the name. Reword either alone and the suite goes red.
#
# Rules 1 and 2 are OUT OF THE CATALOGUE'S REACH and that is structural, not an oversight:
# check-mutation.sh sabotages `$box/bin/sdd` and only that (line ~1393), so no mutant can degrade
# tests/run-all.sh. A mutant that turned the step on unconditionally would also be caught for the
# WRONG reason — inside the sandbox it would recurse into check-mutation.sh, whose twin guard kills
# the suite, proving the recursion guard rather than these rules. So they carry probes of their
# own, below, in this file's `broken()` idiom. Rule 3 IS reachable, and is the one that gets a
# catalogue entry (mut_HEALTH_suite_without_mutation).
# ---------------------------------------------------------------------------
SURFACE_MUTATION_STEP='^mutation: '

# Anti-vacuity only, and deliberately NOT the real step count. A `--list` that prints nothing would
# satisfy "the plain suite does not carry the mutation step" while measuring exactly nothing; this
# floor is what refuses that.
#
# It is not a shrink detector, and the comment that used to stand here said the shrink question was
# "already owned" by LINT_FLOOR and the surface floors of check-pipefail.sh and check-lang.sh. That
# was measured and is FALSE: all three count paths or files, none counts dispatched steps, and
# commenting out one `run` line took the suite from 14 steps to 13 with every one of them green.
# What owns it now is rule 5 below — every sensor file invoked exactly once — which needs no fourth
# hand-written number because both of its sides are derived.
SURFACE_FLOOR=10

surface_lists() { # surface_lists <run-all.sh> — PUBLISHES SURFACE_PLAIN / SURFACE_FULL
  # Published in globals and called, never read through `x="$(...)"`: the house rule, and the same
  # subshell trap health_run above carries the comment for.
  #
  # ⚠️ `env -u SDD_MUTANT`, and it is not defensive noise — without it this rule fails inside every
  # mutant AND inside the control, which is how it was found. This file is NOT guarded out of the
  # mutants, so it runs with SDD_MUTANT=1 exported; run-all.sh then lists only the nine behavioural
  # steps (below the floor) and skips the catalogue step in BOTH lists (so nothing is ever added).
  # check-mutation.sh's control run went red and died before printing `score:`, and `sdd health`
  # reported `went blind to the mutation` — accusing the catalogue of a defect that was here.
  # The property is about the composition of a NORMAL run, so the probe has to ask a normal one.
  SURFACE_FILE="$1"
  SURFACE_PLAIN="$( env -u SDD_MUTANT "$1" --list 2>/dev/null )"
  SURFACE_FULL="$(  env -u SDD_MUTANT "$1" --list --with-mutation 2>/dev/null )"
}

# 0 = rules 1 and 2 both hold over the published lists. ONE definition, read by the verdict on the
# real file AND by every probe below — a second copy for the probes would let the two drift, and
# the probes would then certify a rule nobody runs.
surface_rules_hold() {
  local n added removed
  n="$(grep -c . <<< "$SURFACE_PLAIN" || true)"
  [ "$n" -ge "$SURFACE_FLOOR" ] || return 1
  # Rule 1: the fast suite does not carry the step.
  ! grep -qE "$SURFACE_MUTATION_STEP" <<< "$SURFACE_PLAIN" || return 1
  # Rule 2: --with-mutation adds it, and adds ONLY it. `removed` is not decoration — without it a
  # degradation that SWAPS one step for the mutation step would satisfy "exactly one added".
  added="$(comm -13 <(sort <<< "$SURFACE_PLAIN") <(sort <<< "$SURFACE_FULL"))"
  removed="$(comm -23 <(sort <<< "$SURFACE_PLAIN") <(sort <<< "$SURFACE_FULL"))"
  [ -z "$removed" ] || return 1
  [ "$(grep -c . <<< "$added" || true)" -eq 1 ] || return 1
  grep -qE "$SURFACE_MUTATION_STEP" <<< "$added" || return 1
  # Rule 4: every sensor file is invoked EXACTLY ONCE by the suite, counted over the invocation
  # form `$ROOT/tests/<file>` and not the bare name — this file's prose names check-mutation.sh
  # seven times, and a rule that counts mentions counts comments. It answers two questions at once,
  # which is why the separate rule that used to sit here was deleted as subsumed rather than probed:
  #
  #   too FEW — a sensor quietly unhooked. Rules 1-3 read only `--list`, and nothing else in this
  #     repo counts dispatched steps: commenting out one `run` line left check-lang.sh,
  #     check-pipefail.sh and this file green over a suite of 13. Measured.
  #   too MANY — the catalogue invoked a SECOND time, beside run(). `--list` prints only what goes
  #     through run(), so that world reinstates the ten-minute regression with every assertion here
  #     printing `ok`. Reproduced end to end: the plain suite really executed the catalogue.
  #
  # Both sides are derived — the files on disk, the invocations in the file under test — so there
  # is no fourth hand-written number to fall behind.
  #
  # ONE sensor is invoked twice, and the rule names the difference instead of losing it:
  # check-mutation.sh runs as the catalogue (the ten-minute question, exactly once, under
  # --with-mutation) and as `--anchors` (seconds, in every run). Counted by OCCURRENCE, not by line,
  # so a second catalogue call on the anchors line is still one too many; and the anchors call is
  # required too — unhooking it is a sensor quietly leaving the suite, the "too FEW" case above.
  local f n_inv n_anchors
  for f in "$ROOT"/tests/check-*.sh; do
    if [ "$(basename -- "$f")" = check-mutation.sh ]; then
      n_inv="$(grep -oF '$ROOT/tests/check-mutation.sh' "$SURFACE_FILE" | wc -l || true)"
      n_anchors="$(grep -oF '$ROOT/tests/check-mutation.sh" --anchors' "$SURFACE_FILE" | wc -l || true)"
      [ "$n_anchors" -eq 1 ] && [ "$((n_inv - n_anchors))" -eq 1 ] || return 1
      continue
    fi
    n_inv="$(grep -c "\$ROOT/tests/$(basename -- "$f")" "$SURFACE_FILE" || true)"
    [ "$n_inv" -eq 1 ] || return 1
  done
  return 0
}

# --- the probes, and each one proves it sabotaged what it says it sabotaged -----------------
# A probe whose edit did not land concludes "the rule survives" over a file it never changed. Two
# rounds of this house have made exactly that mistake, so the anchor is CODE and a miss is loud.
SURF="$WORK/surface"
mkdir -p "$SURF/tests"
# run-all.sh sources tests/isolate-git.sh from its own directory (issue #226): a world without it
# would die on its first line and every probe below would measure that.
cp "$ROOT/tests/isolate-git.sh" "$ROOT/tests/pool.sh" "$SURF/tests/"

surface_degrade() { # surface_degrade <sed-expression> <what it should have changed>
  cp "$ROOT/tests/run-all.sh" "$SURF/tests/run-all.sh"
  sed -i "$1" "$SURF/tests/run-all.sh"
  cmp -s "$ROOT/tests/run-all.sh" "$SURF/tests/run-all.sh" \
    && broken "surface probe '$2' changed nothing — the anchor rotted, and a probe over an unedited file proves nothing"
  bash -n "$SURF/tests/run-all.sh" 2>/dev/null \
    || broken "surface probe '$2' left run-all.sh invalid — a rule cannot be measured against a file that will not parse"
  surface_lists "$SURF/tests/run-all.sh"
}

# The control FIRST: a degraded world means nothing if the pristine copy does not pass.
cp "$ROOT/tests/run-all.sh" "$SURF/tests/run-all.sh"
surface_lists "$SURF/tests/run-all.sh"
surface_rules_hold \
  || broken "the pristine copy of run-all.sh fails its own surface rules — the probes below would all be vacuous"

surface_degrade 's/^\[ -n "${SDD_MUTANT:-}" \] || \[ "$WITH_MUTATION" = 0 \] \\$/[ -n "${SDD_MUTANT:-}" ] \\/' 'mutation step unconditional'
surface_rules_hold \
  && broken "the surface rules passed a suite that runs the catalogue WITHOUT being asked — rule 1 is decoration"

surface_degrade 's/^    --with-mutation) WITH_MUTATION=1 ;;$/    --with-mutation) WITH_MUTATION=0 ;;/' '--with-mutation does nothing'
surface_rules_hold \
  && broken "the surface rules passed a suite where --with-mutation adds nothing — rule 2 is decoration"

surface_degrade 's/^  if \[ "$LIST_ONLY" = 1 \]; then printf .%s.n. "$1"; return 0; fi$/  if [ "$LIST_ONLY" = 1 ]; then return 0; fi/' 'a --list that prints nothing'
surface_rules_hold \
  && broken "the surface rules passed an empty --list — the anti-vacuity floor is decoration"

# --- probes that isolate ONE rule each ------------------------------------------------------
# The three above prove the COMPOSITION and nothing finer: an adversarial pass deleted the floor,
# rule 1 and the `removed` check one at a time and all three probes stayed green, because every
# world they build also violates rule 2's `added` grep. A probe that several rules answer proves
# only that at least one of them is awake. Each world below is answered by exactly one rule, so
# deleting that rule turns exactly one of them red.
#
# The floor: every top-level `run` commented out, guarded ones kept (6 steps, however many sensors
# land; cut at preflight it hit 10 with check-worker.sh). Rule 2 holds; only the floor refuses it.
surface_degrade 's/^run "/# run "/' 'a suite that lost steps'
surface_rules_hold \
  && broken "the surface rules passed a suite that quietly lost steps — the anti-vacuity floor answers no world of its own"

# Rule 1: a SECOND, unguarded catalogue step, listed by --list. Plain then carries `mutation: `
# while --with-mutation still adds exactly one matching step, so rule 2, the floor and `removed`
# are all satisfied. This is the world rule 1 exists for, and the first draft had none.
surface_degrade 's@^\[ -n "${SDD_MUTANT:-}" \] || \[ "$WITH_MUTATION" = 0 \] \\@run "mutation: an unguarded second caller" true\n&@' 'a second, unguarded mutation step'
surface_rules_hold \
  && broken "the surface rules passed a plain suite carrying a mutation step — rule 1 answers no world of its own"

# `removed`: a SWAP. With --with-mutation the gate sensor is not listed and the catalogue is, so
# exactly one step is added and it matches — a sensor silently leaves the suite and only the
# `removed` term notices.
surface_degrade 's@^run "gate state machine" "\$ROOT/tests/check-gates.sh"$@[ "$WITH_MUTATION" = 0 ] \&\& &@' 'a step that --with-mutation drops'
surface_rules_hold \
  && broken "the surface rules passed a suite that SWAPPED a step for the catalogue — the 'removed' term answers no world of its own"

# The `added` COUNT: --with-mutation brings a second step along with the catalogue. The added set
# still contains a `mutation: ` line, so the content grep is satisfied and only the count refuses.
surface_degrade 's@^\[ -n "${SDD_MUTANT:-}" \] || \[ "$WITH_MUTATION" = 0 \] \\@[ "$WITH_MUTATION" = 1 ] \&\& run "an extra step riding along" true\n&@' 'a second step added by --with-mutation'
surface_rules_hold \
  && broken "the surface rules passed a --with-mutation that adds two steps — the added count answers no world of its own"

# The `added` CONTENT: --with-mutation adds exactly one step, but not the catalogue. This is the
# cross-file half of `^mutation: ` — reword the step in run-all.sh and the name this file reads no
# longer finds it. Count, floor, `removed` and rule 4 are all satisfied here.
surface_degrade 's@^  || run "mutation: @  || run "catalogue: @' 'the mutation step renamed'
surface_rules_hold \
  && broken "the surface rules passed a --with-mutation that adds a step which is NOT the catalogue — the added-content grep answers no world of its own"

# The catalogue invoked a SECOND time, beside run(), where --list cannot see it. The fail-open an
# adversarial pass reproduced end to end: the plain suite really ran the catalogue.
surface_degrade 's@^printf ..n.$@if [ -z "${SDD_MUTANT:-}" ]; then "$ROOT/tests/check-mutation.sh" >/dev/null 2>\&1 || true; fi\n&@' 'a catalogue call outside run()'
surface_rules_hold \
  && broken "the surface rules passed a suite invoking the catalogue outside run() — --list cannot see it and rule 4 is decoration"

# Rule 4's two-call exception, from both sides. The cheap anchors step unhooked is a sensor
# leaving the suite; the catalogue riding along on the anchors LINE is one catalogue call too many,
# which a count by line would have read as the one allowed anchors call.
surface_degrade '/^  || run "catalogue anchors: /d' 'the anchors step unhooked'
surface_rules_hold \
  && broken "the surface rules passed a suite without the anchors step — rule 4's exception answers no world of its own"
surface_degrade 's@"\$ROOT/tests/check-mutation.sh" --anchors$@"$ROOT/tests/check-mutation.sh" --anchors; "$ROOT/tests/check-mutation.sh"@' 'the catalogue riding on the anchors line'
surface_rules_hold \
  && broken "the surface rules passed a catalogue call on the anchors line — rule 4 counts lines, not calls"

# Rule 5: one sensor quietly unhooked from the suite. Nothing else in this repo notices — measured
# on check-lang.sh, check-pipefail.sh and this file, all green over the 13-step suite.
# DELETED, not commented out: rule 5 counts invocations in the file text, so a `#` in front of the
# line leaves the invocation there and the probe would conclude over a world it did not build.
surface_degrade '/^run "gate state machine/d' 'a sensor unhooked from the suite'
surface_rules_hold \
  && broken "the surface rules passed a suite with a sensor unhooked — rule 5 is decoration and nothing owns the shrink question"

# --- the verdict, on the real file ----------------------------------------------------------
surface_lists "$ROOT/tests/run-all.sh"
if surface_rules_hold; then
  pass 'surface: the plain suite does not carry the mutation step, and --with-mutation adds only it'
else
  fail 'surface: the plain suite does not carry the mutation step, and --with-mutation adds only it' \
       "at least $SURFACE_FLOOR steps listed, none matching ${SURFACE_MUTATION_STEP}, and exactly one added by --with-mutation" \
       "plain: $(grep -c . <<< "$SURFACE_PLAIN" || true) step(s) · full: $(grep -c . <<< "$SURFACE_FULL" || true) step(s)"
fi

# Rule 3, read off the CALL and not off the text of bin/sdd. The stub records its own argv; this
# reads what cmd_health actually handed it.
green_world
health_run
SURFACE_ARGV="$(cat "$FIX/tests/stub-argv.txt" 2>/dev/null || true)"
# The two failing states are DIFFERENT and get different sentences. `printf '%s\n' "$*"` writes a
# bare newline for an empty argv and `$(...)` strips it, so "called with no arguments" and "never
# called" both arrive here as an empty string — and the default text accused the wrong one. That
# matters because `mut_HEALTH_suite_without_mutation`, the ONE defect this assertion exists for,
# lands in exactly the empty-argv branch: the operator was sent hunting for a deleted call when the
# real cause was a dropped flag. The file's existence is what tells them apart.
if grep -qF -- '--with-mutation' <<< "$SURFACE_ARGV"; then
  pass 'surface: cmd_health asks the suite for the mutation catalogue'
else
  if [ -e "$FIX/tests/stub-argv.txt" ]; then
    SURFACE_WHY="argv was '$SURFACE_ARGV' — the suite WAS called, without the flag; with no catalogue in TEST_CMD, nothing else runs it"
  else
    SURFACE_WHY="the stub suite was never called at all — cmd_health has no path to the suite"
  fi
  fail 'surface: cmd_health asks the suite for the mutation catalogue' \
       "the stub suite receives --with-mutation from cmd_health" \
       "$SURFACE_WHY"
fi

# ---------------------------------------------------------------------------
# surface: inside a mutant the suite stops at the FIRST red step; outside one it runs every step
#
# The catalogue reads the suite's rc and nothing else (run_mutant in check-mutation.sh): one red
# step is the whole verdict, and every step after it was paid for and read by no one. Measured on
# 2026-09-23: 389 mutants × the whole behavioural suite (~250 s) ÷ 8 jobs was 3h23 of `sdd health`.
# So under SDD_MUTANT the first red step ends the run. No verdict can change: a caught mutant is
# still caught, and a survivor has no red step, so it still runs everything. Outside a mutant
# nothing stops early — a human reading a red suite needs EVERY red step, not the first one.
#
# Measured over the REAL run-all.sh, copied into a world whose sensors are stubs: each stub appends
# its own name to a log, and the one named by FAILFAST_RED fails. DIFFERENTIAL — the same world in
# both modes, compared against each other — plus a green control, so a suite that stopped EVERY run
# early, or never stopped, cannot satisfy it by accident. The stubs are built from the sensors on
# disk, so a renamed red sensor leaves the mutant run green and the first assertion dies loudly.
#
# These worlds read the ORDER of the stubs' log, so outside a mutant they ask for one step at a time;
# the worlds that measure steps side by side come after the interrupt probes, with their own stubs.
# ---------------------------------------------------------------------------
FAILFAST="$WORK/failfast"
FAILFAST_RED=check-templates.sh
mkdir -p "$FAILFAST/bin" "$FAILFAST/tests"
printf '#!/usr/bin/env bash\n:\n' > "$FAILFAST/bin/sdd"
printf 'pass\n' > "$FAILFAST/bin/sdd-coordination.py"
cp "$ROOT/tests/run-all.sh" "$FAILFAST/tests/run-all.sh"
cp "$ROOT/tests/isolate-git.sh" "$ROOT/tests/pool.sh" "$FAILFAST/tests/"
for f in "$ROOT"/tests/check-*.sh; do
  cat > "$FAILFAST/tests/${f##*/}" <<'STUB'
#!/usr/bin/env bash
n="${0##*/}"
echo "$n" >> "$FAILFAST_LOG"
if [ "$n" = "${FAILFAST_SLOW:-}" ] &&
   { [ -z "${FAILFAST_RECOVER:-}" ] || [ "$(grep -cxF "$n" "$FAILFAST_LOG")" = 1 ]; }; then
  exec sleep 30
fi
[ "$n" != "${FAILFAST_124:-}" ] || exit 124
[ "$n" != "${FAILFAST_RED:-}" ]
STUB
done
chmod +x "$FAILFAST/bin/sdd" "$FAILFAST"/tests/*.sh
[ -x "$FAILFAST/tests/$FAILFAST_RED" ] \
  || broken "failfast probe: tests/$FAILFAST_RED is gone — the world has no red step to stop at"

failfast_run() { # failfast_run <mutant|plain> <red sensor or empty> [first step] — PUBLISHES FAILFAST_RC / FAILFAST_STEPS / FAILFAST_OUT
  local log="$WORK/failfast-$1-${2:-green}-${3:+first}.log"
  : > "$log"
  FAILFAST_RC=0
  # The suite's own stdout+stderr, kept the way run_mutant keeps a mutant's (`> "$box.log" 2>&1`):
  # it is the log the catalogue reads the killing step from.
  FAILFAST_OUT="$log.out"
  if [ "$1" = mutant ]; then
    env -u SDD_TPL_SELFTEST_CHILD SDD_MUTANT=1 SDD_MUTANT_FIRST="${3:-}" \
      SDD_MUTATION_WITNESS_ROOT="$WORK" FAILFAST_LOG="$log" FAILFAST_RED="$2" \
      "$FAILFAST/tests/run-all.sh" > "$FAILFAST_OUT" 2>&1 || FAILFAST_RC=$?
  else
    env -u SDD_TPL_SELFTEST_CHILD -u SDD_MUTANT SDD_TEST_JOBS=1 SDD_MUTANT_FIRST="${3:-}" FAILFAST_LOG="$log" FAILFAST_RED="$2" \
      "$FAILFAST/tests/run-all.sh" > "$FAILFAST_OUT" 2>&1 || FAILFAST_RC=$?
  fi
  FAILFAST_STEPS="$(cat "$log")"
}

failfast_run mutant "$FAILFAST_RED"
if [ "$FAILFAST_RC" = 1 ] && [ "$(tail -n 1 <<< "$FAILFAST_STEPS")" = "$FAILFAST_RED" ] \
   && [ "$(grep -c . <<< "$FAILFAST_STEPS" || true)" -ge 2 ]; then
  pass 'surface: inside a mutant the suite stops at the first red step'
else
  fail 'surface: inside a mutant the suite stops at the first red step' \
       "rc 1, at least one step before $FAILFAST_RED, and $FAILFAST_RED the LAST step run" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi

# The killer map of check-mutation.sh is read off this same log: killer_of takes the LAST step
# header run() printed. The header is WRITTEN in run-all.sh and PARSED in check-mutation.sh — one
# contract across two files, and nothing else reads it. Drift either side alone (a trailing space
# before the reset code is enough) and every killer reads empty: the map is rewritten with 0 lines,
# the catalogue stays green, and every later `sdd health` runs in the old order — 1h27 instead of
# the measured gain, said only by a `0 mutant(s) recorded` line inside an hour of log. So killer_of
# is SOURCED from the catalogue, never copied, and must name the red step of the run above, which
# printed several headers: "the last one" is measured too, not only "a header parses". The source
# is refused unless it is one short function, since an unterminated range would source the rest
# of the catalogue.
FAILFAST_RED_NAME='template contract'
grep -qxF "run \"$FAILFAST_RED_NAME\" \"\$ROOT/tests/$FAILFAST_RED\"" "$ROOT/tests/run-all.sh" \
  || broken "killer probe: run-all.sh has no step '$FAILFAST_RED_NAME' running tests/$FAILFAST_RED — the probe names nothing"
KILLER_OF_SRC="$(sed -n '/^killer_of() {$/,/^}$/p' "$ROOT/tests/check-mutation.sh")"
{ [ "$(tail -n 1 <<< "$KILLER_OF_SRC")" = '}' ] && [ "$(grep -c . <<< "$KILLER_OF_SRC")" -le 8 ]; } \
  || broken "killer probe: tests/check-mutation.sh has no short killer_of() { … } to read the log with"
eval "$KILLER_OF_SRC"
FAILFAST_KILLER="$(killer_of "$FAILFAST_OUT")"
if [ "$FAILFAST_RC" = 1 ] && [ "$FAILFAST_KILLER" = "$FAILFAST_RED_NAME" ]; then
  pass "surface: the catalogue's killer_of reads the red step off the suite's log, header by header"
else
  fail "surface: the catalogue's killer_of reads the red step off the suite's log, header by header" \
       "rc 1 and killer_of naming '$FAILFAST_RED_NAME', the last header run() printed" \
       "rc $FAILFAST_RC, killer_of read '${FAILFAST_KILLER:-nothing}' — run()'s header (run-all.sh) and killer_of's pattern (check-mutation.sh) drifted apart"
fi

failfast_run plain "$FAILFAST_RED"
if [ "$FAILFAST_RC" = 1 ] && grep -qxF "$FAILFAST_RED" <<< "$FAILFAST_STEPS" \
   && [ "$(tail -n 1 <<< "$FAILFAST_STEPS")" != "$FAILFAST_RED" ]; then
  pass 'surface: outside a mutant a red step does not stop the suite'
else
  fail 'surface: outside a mutant a red step does not stop the suite' \
       "rc 1, $FAILFAST_RED run, and steps run AFTER it" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi

failfast_run mutant ""
if [ "$FAILFAST_RC" = 0 ] && grep -qxF "$FAILFAST_RED" <<< "$FAILFAST_STEPS" \
   && [ "$(tail -n 1 <<< "$FAILFAST_STEPS")" != "$FAILFAST_RED" ]; then
  pass 'surface: inside a mutant with no red step the suite runs to the end'
else
  fail 'surface: inside a mutant with no red step the suite runs to the end' \
       "rc 0, and steps run after $FAILFAST_RED" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi

# SDD_MUTANT_FIRST: the step that killed a mutant last time runs first (check-mutation.sh learns
# the name). Four worlds, each DIFFERENTIAL against the green mutant run above, which is the order
# every other world is measured against. The unsound edits this must refuse: skipping a step that
# never ran (a name matching nothing would then drop nothing, but a stale name would), running the
# named step twice, and honouring the variable outside a mutant.
# The step named must NOT already be the first to run, and that is asserted, not assumed: with
# check-hat.sh first in the natural order, a run-all.sh that ignored SDD_MUTANT_FIRST altogether
# turned all four worlds green (measured, 2026-09-25) — "first" was the order's own accident.
FIRST_STEP_NAME='every hat declares its boundary'
FIRST_STEP_FILE=check-hat.sh
FIRST_ORDER="$FAILFAST_STEPS"
[ "$(grep -c . <<< "$FIRST_ORDER" || true)" -ge 3 ] \
  || broken "first-step probe: the green mutant run listed fewer than 3 steps — there is no order to reorder"
grep -qxF "$FIRST_STEP_FILE" <<< "$FIRST_ORDER" \
  || broken "first-step probe: $FIRST_STEP_FILE is not a step of the suite — the world names nothing"
[ "$(head -n 1 <<< "$FIRST_ORDER")" != "$FIRST_STEP_FILE" ] \
  || broken "first-step probe: $FIRST_STEP_FILE already runs first — 'first' would be the order's own accident"
grep -qxF "run \"$FIRST_STEP_NAME\" \"\$ROOT/tests/$FIRST_STEP_FILE\"" "$ROOT/tests/run-all.sh" \
  || broken "first-step probe: run-all.sh has no step '$FIRST_STEP_NAME' running tests/$FIRST_STEP_FILE — the world names nothing"
failfast_run mutant "$FIRST_STEP_FILE" "$FIRST_STEP_NAME"
if [ "$FAILFAST_RC" = 1 ] && [ "$FAILFAST_STEPS" = "$FIRST_STEP_FILE" ]; then
  pass 'surface: inside a mutant the step named by SDD_MUTANT_FIRST runs first, and alone when it is red'
else
  fail 'surface: inside a mutant the step named by SDD_MUTANT_FIRST runs first, and alone when it is red' \
       "rc 1 and $FIRST_STEP_FILE the only step run" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi
failfast_run mutant "" "$FIRST_STEP_NAME"
if [ "$FAILFAST_RC" = 0 ] && [ "$(head -n 1 <<< "$FAILFAST_STEPS")" = "$FIRST_STEP_FILE" ] \
   && [ "$(grep -cxF "$FIRST_STEP_FILE" <<< "$FAILFAST_STEPS" || true)" = 1 ] \
   && [ "$(sort <<< "$FAILFAST_STEPS")" = "$(sort <<< "$FIRST_ORDER")" ]; then
  pass 'surface: a survivor with SDD_MUTANT_FIRST still runs every step, the named one once'
else
  fail 'surface: a survivor with SDD_MUTANT_FIRST still runs every step, the named one once' \
       "rc 0, $FIRST_STEP_FILE first and once, and the same set of steps as the run without it" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi
failfast_run mutant "" 'a step this suite does not have'
if [ "$FAILFAST_RC" = 0 ] && [ "$FAILFAST_STEPS" = "$FIRST_ORDER" ]; then
  pass 'surface: an SDD_MUTANT_FIRST naming no step leaves the order and the steps untouched'
else
  fail 'surface: an SDD_MUTANT_FIRST naming no step leaves the order and the steps untouched' \
       "rc 0 and exactly the order of the run without it" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi
failfast_run plain "" ""
FIRST_PLAIN_ORDER="$FAILFAST_STEPS"; FIRST_PLAIN_RC="$FAILFAST_RC"
failfast_run plain "" "$FIRST_STEP_NAME"
# The rc is compared with the plain run's own, never with 0: outside a mutant the lint step runs over
# the stubs of this world, so the plain run is not green here — and it does not need to be.
if [ "$FAILFAST_RC" = "$FIRST_PLAIN_RC" ] && [ "$FAILFAST_STEPS" = "$FIRST_PLAIN_ORDER" ]; then
  pass 'surface: outside a mutant SDD_MUTANT_FIRST changes nothing'
else
  fail 'surface: outside a mutant SDD_MUTANT_FIRST changes nothing' \
       "rc $FIRST_PLAIN_RC and exactly the order of the plain run without it" \
       "rc $FAILFAST_RC, steps: $(tr '\n' ' ' <<< "$FAILFAST_STEPS")"
fi

# ---------------------------------------------------------------------------
# surface: every step of the suite runs under a deadline, and a step that outlives it is red BY NAME
#
# Before this, run() ran each step with no deadline at all: a broken rule that recursed, or a
# fixture waiting on a lock, was a suite that hung with no message — and the suite is TEST_CMD, so
# it was a gate that never answered (issue #112). The deadlines live in ONE table beside steps()
# (step_timeout in run-all.sh), and run() refuses a step the table does not name: the real suite
# going green is the census that every step carries one.
#
# Three worlds, each a copy of the FAILFAST world above with ONE edit, made by sed and refused
# loudly when the sed changed nothing (a probe that sabotaged nothing concludes nothing):
#   SLOW    the deadline of 'template contract' lowered to 1 s, and its stub sleeping 30 s;
#   CENSUS  the table line of 'dry-run projection' deleted;
#   the interrupt world is FAILFAST itself, its deadlines untouched, and a Ctrl-C sent to its group.
# ---------------------------------------------------------------------------
TIMEOUT_STEP_NAME='template contract'
TIMEOUT_STEP_FILE=check-templates.sh
# A sensor may exit 124 on its own, well inside its deadline: that is a red step, never a timeout,
# and the status alone cannot tell the two apart. The SLOW world carries one such stub too, and exactly ONE
# `timed out after` line is demanded — run() reading the rc alone would print two.
EARLY_124_FILE=check-gates.sh
CENSUS_STEP_NAME='dry-run projection'
CENSUS_STEP_FILE=check-dry-run.sh
timeout_world() { # timeout_world <dir> <sed expression> — a FAILFAST copy whose run-all.sh the sed changed, or broken
  rm -rf "$1"; cp -r "$FAILFAST" "$1"
  sed -i "$2" "$1/tests/run-all.sh"
  ! cmp -s "$ROOT/tests/run-all.sh" "$1/tests/run-all.sh" \
    || broken "timeout probe: the sed '$2' changed nothing in run-all.sh — the step table moved and the probe sabotages nothing"
}
timeout_run() { # timeout_run <dir> <slow sensor or empty> [sensor exiting 124 at once] [red sensor] — plain mode; PUBLISHES TIMEOUT_RC / TIMEOUT_STEPS / TIMEOUT_OUT
  local log="$1.log"
  : > "$log"; TIMEOUT_RC=0; TIMEOUT_OUT="$log.out"
  env -u SDD_TPL_SELFTEST_CHILD -u SDD_MUTANT -u SDD_MUTANT_FIRST SDD_TEST_JOBS=1 FAILFAST_LOG="$log" FAILFAST_RED="${4:-}" FAILFAST_SLOW="$2" FAILFAST_124="${3:-}" \
    "$1/tests/run-all.sh" > "$TIMEOUT_OUT" 2>&1 || TIMEOUT_RC=$?
  TIMEOUT_STEPS="$(cat "$log")"
}

timeout_world "$WORK/slow" "s/^\(  \"$TIMEOUT_STEP_NAME\")\) echo [0-9][0-9]* ;;\$/\1 echo 1 ;;/"
# The recovery world needs a green lint step as well as green sensors.
for helper in sdd-link-agents sdd-worker; do
  cp "$WORK/slow/bin/sdd" "$WORK/slow/bin/$helper" || broken "timeout probe: cannot stub $helper"
done
cp "$ROOT/tests/app-probe-fixture.sh" "$WORK/slow/tests/" || broken 'timeout probe: cannot copy the app fixture'
SLOW_T0=$SECONDS
timeout_run "$WORK/slow" "$TIMEOUT_STEP_FILE" "$EARLY_124_FILE"
SLOW_T=$((SECONDS - SLOW_T0))
if [ "$TIMEOUT_RC" = 1 ] && grep -qF "  ✗ $TIMEOUT_STEP_NAME timed out after 1 s" "$TIMEOUT_OUT" \
   && [ "$(grep -c 'timed out after' "$TIMEOUT_OUT" || true)" = 1 ] \
   && grep -qxF "$TIMEOUT_STEP_FILE" <<< "$TIMEOUT_STEPS" && grep -qxF "$EARLY_124_FILE" <<< "$TIMEOUT_STEPS" \
   && [ "$(tail -n 1 <<< "$TIMEOUT_STEPS")" != "$TIMEOUT_STEP_FILE" ] && [ "$SLOW_T" -lt 25 ]; then
  pass 'surface: a step that outlives its timeout is red and named, and the suite goes on'
else
  fail 'surface: a step that outlives its timeout is red and named, and the suite goes on' \
       "rc 1, ONE timeout line — '$TIMEOUT_STEP_NAME timed out after 1 s', none for $EARLY_124_FILE's own 124 —, steps run after $TIMEOUT_STEP_FILE, well under the stub's 30 s" \
       "rc $TIMEOUT_RC in ${SLOW_T}s, steps: $(tr '\n' ' ' <<< "$TIMEOUT_STEPS"), timeout line: $(grep -c 'timed out after' "$TIMEOUT_OUT" || true)"
fi

timeout_counts() { # timeout_counts <steps> <output> <sensor> — attempts and warnings
  printf '%s %s' "$(grep -cxF "$3" <<< "$1" || true)" "$(grep -cF 'retrying (2/2)' <<< "$2" || true)"
}

RETRY_SERIAL=1
if [ -z "${SDD_MUTANT:-}" ]; then
  RETRY_SERIAL=0
  while read -r world slow recover early red expected; do
    sensor="$TIMEOUT_STEP_FILE"
    [ "$early" = - ] || sensor="$EARLY_124_FILE"
    start=$SECONDS
    FAILFAST_RECOVER="${recover#-}" timeout_run "$WORK/slow" "${slow#-}" "${early#-}" "${red#-}"
    observed="$TIMEOUT_RC $(timeout_counts "$TIMEOUT_STEPS" "$(cat "$TIMEOUT_OUT")" "$sensor")"
    printf '  retry %s: rc, attempts, warnings = %s in %s s\n' "$world" "$observed" "$((SECONDS - start))"
    if [ "$observed" != "$expected" ] ||
       [ "$(grep -cxF "$CENSUS_STEP_FILE" <<< "$TIMEOUT_STEPS" || true)" != 1 ] ||
       { [ "$TIMEOUT_RC" = 1 ] && ! grep -qF '1 suite(s) failed' "$TIMEOUT_OUT"; }; then
      RETRY_SERIAL=1
      cat "$TIMEOUT_OUT"
    fi
  done <<CASES
green - - - - 0 1 0
recovered $TIMEOUT_STEP_FILE yes - - 0 2 1
expired $TIMEOUT_STEP_FILE - - - 1 2 1
retry-red $TIMEOUT_STEP_FILE yes - $TIMEOUT_STEP_FILE 1 2 1
red - - - $TIMEOUT_STEP_FILE 1 1 0
early-124 - - $EARLY_124_FILE - 1 1 0
CASES
fi

timeout_world "$WORK/census" "/^  \"$CENSUS_STEP_NAME\")/d"
timeout_run "$WORK/census" ""
if [ "$TIMEOUT_RC" = 1 ] && grep -qF "  ✗ $CENSUS_STEP_NAME declares no timeout" "$TIMEOUT_OUT" \
   && ! grep -qxF "$CENSUS_STEP_FILE" <<< "$TIMEOUT_STEPS" \
   && grep -qxF "$TIMEOUT_STEP_FILE" <<< "$TIMEOUT_STEPS"; then
  pass 'surface: every step of the suite carries a timeout'
else
  fail 'surface: every step of the suite carries a timeout' \
       "rc 1, '$CENSUS_STEP_NAME declares no timeout' printed, its sensor never run, the other steps still run" \
       "rc $TIMEOUT_RC, steps: $(tr '\n' ' ' <<< "$TIMEOUT_STEPS"), census line: $(grep -c 'declares no timeout' "$TIMEOUT_OUT" || true)"
fi

# The deadline must not steal the human's Ctrl-C. Without --foreground, timeout(1) moves the step
# into a process group of its own: the terminal's SIGINT would no longer reach it, and bash, waiting
# on the step, would hold the interrupt until the step ended on its own. The world is launched the
# way a terminal runs a job — a group of its own (setsid) with SIGINT at its default — and the
# interrupt goes to the whole GROUP, as the terminal sends it. `env --default-signal=INT` is not
# ceremony: a `&` of a non-interactive shell starts with SIGINT ignored (issue #157), and a probe
# born that way would measure nothing. The deadline is left at its real value, so only the
# interrupt can end the slow step inside the 10 s this waits.
# intr_leader <pid>: 0 when <pid> leads its own process group, 1 otherwise (gone included).
intr_leader() { [ "$(ps -o pgid= -p "$1" 2>/dev/null | tr -d ' ')" = "$1" ]; }
# intr_tree_kill <pid>: SIGKILL to <pid> and every descendant, by pid, deepest first — never to a
# group, since the control world shares this sensor's.
intr_tree_kill() {
  local c
  for c in $(pgrep -P "$1" 2>/dev/null || true); do intr_tree_kill "$c"; done
  kill -KILL "$1" 2>/dev/null || true
}
: > "$WORK/intr.log"
INTR_RC=0
FAILFAST_LOG="$WORK/intr.log" FAILFAST_RED='' FAILFAST_SLOW="$TIMEOUT_STEP_FILE" \
  setsid env -u SDD_MUTANT -u SDD_MUTANT_FIRST -u SDD_TPL_SELFTEST_CHILD --default-signal=INT SDD_TEST_JOBS=1 \
  "$FAILFAST/tests/run-all.sh" > "$WORK/intr.out" 2>&1 &
INTR_PID=$!
for _ in $(seq 1 200); do grep -qxF "$TIMEOUT_STEP_FILE" "$WORK/intr.log" && break; sleep 0.1; done
grep -qxF "$TIMEOUT_STEP_FILE" "$WORK/intr.log" \
  || broken "interrupt probe: the slow step never started in 20 s — there is nothing to interrupt"
# Read only now, once the suite is running a step: right after the `&` the child may not have
# called setsid() yet, and the read raced it (1 run in 4 died here as SENSOR-BROKEN).
INTR_SETSID_LEADER=0
intr_leader "$INTR_PID" || INTR_SETSID_LEADER=1
sleep 0.5
kill -INT -- "-$INTR_PID" 2>/dev/null || true
INTR_ENDED=0
for _ in $(seq 1 100); do kill -0 "$INTR_PID" 2>/dev/null || { INTR_ENDED=1; break; }; sleep 0.1; done
[ "$INTR_ENDED" = 1 ] || kill -KILL -- "-$INTR_PID" 2>/dev/null || true
wait "$INTR_PID" 2>/dev/null || INTR_RC=$?
if [ "$INTR_ENDED" = 1 ] && [ "$INTR_RC" != 0 ] \
   && [ "$(tail -n 1 "$WORK/intr.log")" = "$TIMEOUT_STEP_FILE" ]; then
  pass 'surface: an interrupt still stops the suite while a step runs'
else
  fail 'surface: an interrupt still stops the suite while a step runs' \
       "the suite gone within 10 s of the group's SIGINT, rc non-zero, no step run after $TIMEOUT_STEP_FILE" \
       "ended: $INTR_ENDED, rc $INTR_RC, steps: $(tr '\n' ' ' < "$WORK/intr.log")"
fi

# The negative control of the leader read: the same world launched WITHOUT setsid stays in the
# caller's group, and intr_leader has to say so — a read that answered "leader" for everything would
# pass the probe above and certify a Ctrl-C that goes elsewhere. It is read at the same point (the
# slow step running) and taken down by pid, its descendants first, never by a signal to the group,
# which is this sensor's own.
: > "$WORK/intr-ctl.log"
FAILFAST_LOG="$WORK/intr-ctl.log" FAILFAST_RED='' FAILFAST_SLOW="$TIMEOUT_STEP_FILE" \
  env -u SDD_MUTANT -u SDD_MUTANT_FIRST -u SDD_TPL_SELFTEST_CHILD SDD_TEST_JOBS=1 \
  "$FAILFAST/tests/run-all.sh" > "$WORK/intr-ctl.out" 2>&1 &
INTR_CTL_PID=$!
for _ in $(seq 1 200); do grep -qxF "$TIMEOUT_STEP_FILE" "$WORK/intr-ctl.log" && break; sleep 0.1; done
grep -qxF "$TIMEOUT_STEP_FILE" "$WORK/intr-ctl.log" \
  || broken "interrupt control: the slow step never started in 20 s — the leader read would measure nothing"
INTR_CTL_LEADER=0
intr_leader "$INTR_CTL_PID" || INTR_CTL_LEADER=1
intr_tree_kill "$INTR_CTL_PID"
wait "$INTR_CTL_PID" 2>/dev/null || true
if [ "$INTR_SETSID_LEADER" = 0 ] && [ "$INTR_CTL_LEADER" = 1 ]; then
  pass 'surface: the interrupt probe tells a suite in its own process group from one left in the caller group'
else
  fail 'surface: the interrupt probe tells a suite in its own process group from one left in the caller group' \
       "the setsid suite leads its own group (0), the one launched without setsid does not (1)" \
       "setsid: $INTR_SETSID_LEADER, without setsid: $INTR_CTL_LEADER"
fi

# ---------------------------------------------------------------------------
# surface: the suite runs its steps side by side, under one ceiling the machine shares
#
# One step at a time cost 25 to 35 min a run, about 48 runs in one lot, on a machine with 20 cores
# at a load of 2 (2026-12-23). tests/pool.sh owns how many run at once and the slots; run-all.sh
# owns the order and the verdict. What must not move: the set of steps, the printed order, the rc.
# So the main probe is DIFFERENTIAL, the same world one at a time and three at a time, compared
# byte by byte, and the witness is the log each stub writes at its start and at its end.
#
# Every world here has slots of its OWN (SDD_TEST_SLOTS): this sensor holds a slot of the real pool
# while the suite runs it, and a nested suite waiting for that same pool could wait for itself.
# Outside a mutant only, because no mutant reaches tests/.
# ---------------------------------------------------------------------------
if [ -z "${SDD_MUTANT:-}" ]; then
POOL="$WORK/pool"
cp -r "$FAILFAST" "$POOL"
for f in "$POOL"/tests/check-*.sh; do
  cat > "$f" <<'STUB'
#!/usr/bin/env bash
n="${0##*/}${1:+ $1}"
# Measure inherited descriptors in the process that reads them.
printf '+%s|%s|%s|%s|%s|%s\n' "$n" "${SDD_STATE_DIR:-unset}" "${SDD_TEST_JOBS:-unset}" \
  "$(awk '/^SigIgn:/ { print $2 }' /proc/self/status)" "$(find /proc/self/fd -lname '*/slot.*' | grep -c .)" \
  "$(nice)" >> "$POOL_LOG"
if [ "$n" = "${POOL_RECOVER:-}" ] && [ "$(grep -cF "+$n|" "$POOL_LOG")" = 1 ]; then
  printf '  ok    partial output of %s\n' "$n"
  exec sleep 30
fi
printf '  ok    out of %s\n' "$n"
printf '  ok    err of %s\n' "$n" >&2
# The subshell that writes the verdict is two above timeout. One at a time that pid would be this
# sensor's own, so the kill asks for the 1 the pool hands down.
if [ "$n" = "${POOL_ORPHAN:-}" ] && [ "${SDD_TEST_JOBS:-}" = 1 ]; then
  up="$(ps -o ppid= -p "$PPID" | tr -d ' ')"; kill -KILL "$(ps -o ppid= -p "$up" | tr -d ' ')"
fi
[ -z "${POOL_STUBBORN:-}" ] || trap '' TERM
if [ "$n" = "${POOL_WIPE:-}" ]; then
  rm -rf "$SDD_TEST_SLOTS"; [ -z "${POOL_WIPE_FILE:-}" ] || : > "$SDD_TEST_SLOTS"
fi
case " ${POOL_SLOW:-} " in *" $n "*) echo "$$" > "$POOL_LOG.pid"; exec sleep 30 ;; esac
[ "$n" = "${POOL_LONG:-}" ] && sleep 1 || sleep 0.1
printf -- '-%s\n' "$n" >> "$POOL_LOG"
[ "$n" != "${POOL_RED:-}" ]
STUB
done
# One step whose deadline is 1 s, so the timeout line is part of what is compared.
sed -i "s/^\(  \"$TIMEOUT_STEP_NAME\")\) echo [0-9][0-9]* ;;\$/\1 echo 1 ;;/" "$POOL/tests/run-all.sh"
# And one from the middle of the table with the longest of all, to see who starts first.
sed -i "s/^\(  \"$FIRST_STEP_NAME\")\) echo [0-9][0-9]* ;;\$/\1 echo 9999 ;;/" "$POOL/tests/run-all.sh"
[ "$(diff "$ROOT/tests/run-all.sh" "$POOL/tests/run-all.sh" | grep -c '^>' || true)" = 2 ] \
  || broken "pool probe: the deadlines of '$TIMEOUT_STEP_NAME' and '$FIRST_STEP_NAME' did not both move"

pool_env() { # pool_env <jobs> <log> <command…> — the environment every world of this block runs in
  local jobs="$1" log="$2"; shift 2
  env --default-signal=INT,QUIT -u SDD_TPL_SELFTEST_CHILD -u SDD_MUTANT -u SDD_MUTANT_FIRST SDD_TEST_JOBS="$jobs" \
    SDD_TEST_SLOTS="$WORK/pool-slots" POOL_LOG="$log" "$@"
}
pool_run() { # pool_run <jobs> <label> [run-all option] — PUBLISHES POOL_RC; log and output beside the label
  : > "$WORK/pool-$2.log"; POOL_RC=0
  pool_env "$1" "$WORK/pool-$2.log" "$POOL/tests/run-all.sh" ${3:+"$3"} > "$WORK/pool-$2.out" 2>&1 || POOL_RC=$?
}
# The most steps alive at one moment, read off the log: every start adds one, every end takes one.
pool_peak() { awk '/^\+/ { if (++now > max) max = now } /^-/ { now-- } END { print max + 0 }' "$@"; }
pool_names() { sed -n 's/^+\([^|]*\)|.*/\1/p' "$1" | sort; }

export POOL_RED=check-dry-run.sh POOL_SLOW="$TIMEOUT_STEP_FILE"
{ pool_run 1 serial; echo "$POOL_RC" > "$WORK/pool-serial.rc"; } &
POOL_SERIAL=$!
pool_run 3 three;  POOL_THREE_RC=$POOL_RC
wait "$POOL_SERIAL"; POOL_SERIAL_RC="$(cat "$WORK/pool-serial.rc")"
unset POOL_RED POOL_SLOW
grep -q 'timed out after 1 s' "$WORK/pool-serial.out" && grep -qF 'err of check-dry-run.sh' "$WORK/pool-serial.out" \
  || broken "pool probe: the serial world has no red step and no timeout — there is nothing to compare with"
if [ "$POOL_THREE_RC" = "$POOL_SERIAL_RC" ] && cmp -s "$WORK/pool-serial.out" "$WORK/pool-three.out" \
   && [ "$(pool_names "$WORK/pool-serial.log")" = "$(pool_names "$WORK/pool-three.log")" ]; then
  pass 'surface: side by side the suite prints what it prints one at a time, with the same steps and rc'
else
  fail 'surface: side by side the suite prints what it prints one at a time, with the same steps and rc' \
       "rc $POOL_SERIAL_RC, same attempt counts, and the output of the serial run byte by byte" \
       "rc $POOL_THREE_RC, $(diff "$WORK/pool-serial.out" "$WORK/pool-three.out" | head -n 6 | tr '\n' ' ')"
fi
# The timed-out stub never logs its end, so it counts as alive to the last: the peak is read on a
# world without it. The serial log, that step's start removed, has to read 1.
POOL_PEAK="$(pool_peak <(grep -vF "+$TIMEOUT_STEP_FILE|" "$WORK/pool-serial.log"))"
[ "$POOL_PEAK" = 1 ] || broken "pool probe: one at a time reads a peak of $POOL_PEAK — the log does not measure overlap"
pool_run 3 peak; POOL_PEAK_RC=$POOL_RC
POOL_PEAK="$(pool_peak "$WORK/pool-peak.log")"
if [ "$POOL_PEAK" -ge 2 ] && [ "$POOL_PEAK" -le 3 ]; then
  pass 'surface: steps do run side by side, and never more than SDD_TEST_JOBS'
else
  fail 'surface: steps do run side by side, and never more than SDD_TEST_JOBS' \
       "2 or 3 steps alive at the busiest moment" "$POOL_PEAK"
fi
# Two suites on one machine — a QA beside a REVIEW — share the slots: the ceiling is the machine's.
pool_env 3 "$WORK/pool-both.log" "$POOL/tests/run-all.sh" > /dev/null 2>&1 &
POOL_OTHER=$!
pool_env 3 "$WORK/pool-both.log" "$POOL/tests/run-all.sh" > /dev/null 2>&1 || true
wait "$POOL_OTHER" 2>/dev/null || true
POOL_PEAK="$(pool_peak "$WORK/pool-both.log")"
if [ "$(pool_names "$WORK/pool-both.log" | uniq -c | awk '$1 != 2' | grep -c . || true)" = 0 ] \
   && [ "$POOL_PEAK" -ge 2 ] && [ "$POOL_PEAK" -le 3 ]; then
  pass 'surface: two suites at once stay under one ceiling'
else
  fail 'surface: two suites at once stay under one ceiling' \
       "every step run by both, 2 or 3 alive at the busiest moment of the two together" \
       "peak $POOL_PEAK, steps not run twice: $(pool_names "$WORK/pool-both.log" | uniq -c | awk '$1 != 2' | tr '\n' ' ')"
fi
# What a step finds beside others. Its own state directory, or two would write one ledger. One at a
# time below it: a suite nested in a fixture would multiply the ceiling, or wait for the slot it sits
# in. The signals pool_env starts the suite with: a simple `&` ignores SIGINT, and hands that down. No slot
# in hand, or a daemon it leaves behind keeps the slot. And a low priority, so the machine stays with
# whoever is using it.
POOL_STEPS="$(grep -c '^+' "$WORK/pool-peak.log" || true)"
POOL_SIGNALS="$(env --default-signal=INT,QUIT awk '/^SigIgn:/ { print $2 }' /proc/self/status)"
POOL_FOUND="$(sed -n 's/^+[^|]*|[^|]*|//p' "$WORK/pool-peak.log" | sort -u)"
POOL_STATES="$(sed -n 's/^+[^|]*|\([^|]*\)|.*/\1/p' "$WORK/pool-peak.log" | sort -u | grep -c . || true)"
POOL_NICE=$(($(nice) + 10)); [ "$POOL_NICE" -le 19 ] || POOL_NICE=19
if [ "$POOL_STEPS" -gt 3 ] && [ "$POOL_STATES" = "$POOL_STEPS" ] && [ "$POOL_FOUND" = "1|$POOL_SIGNALS|0|$POOL_NICE" ]; then
  pass 'surface: beside others a step has a state directory of its own, one job, no slot, and SIGINT as it was'
else
  fail 'surface: beside others a step has a state directory of its own, one job, no slot, and SIGINT as it was' \
       "$POOL_STEPS state directories, and jobs|ignored signals|slots in hand|niceness = 1|$POOL_SIGNALS|0|$POOL_NICE" \
       "$POOL_STATES state directories, $(tr '\n' ' ' <<< "$POOL_FOUND")"
fi
if [ "$(pool_names <(grep '^+' "$WORK/pool-peak.log" | head -n 3) | grep -cxF "$FIRST_STEP_FILE" || true)" = 1 ]; then
  pass 'surface: the step with the longest deadline starts first'
else
  fail 'surface: the step with the longest deadline starts first' \
       "$FIRST_STEP_FILE, its deadline raised to 9999 s, among the first 3 started" \
       "$(grep '^+' "$WORK/pool-peak.log" | head -n 3 | cut -d'|' -f1 | tr '\n' ' ')"
fi
pool_run 0 refused
if [ "$POOL_RC" = 2 ] && [ ! -s "$WORK/pool-refused.log" ] && grep -qF 'SDD_TEST_JOBS=0' "$WORK/pool-refused.out"; then
  pass 'surface: a number of jobs the pool does not take is refused before any step'
else
  fail 'surface: a number of jobs the pool does not take is refused before any step' \
       "rc 2, the value named, no step run" "rc $POOL_RC, $(grep -c '^+' "$WORK/pool-refused.log" || true) step(s) run"
fi
# The catalogue brings its own pool of jobs, so it starts when no other step is alive.
POOL_LONG=check-hat-mcp.sh pool_run 3 catalogue --with-mutation
if [ "$(grep -n '^+check-mutation.sh|' "$WORK/pool-catalogue.log" | cut -d: -f1)" = \
     "$(($(grep -c . "$WORK/pool-catalogue.log") - 1))" ]; then
  pass 'surface: the mutation catalogue runs alone, after every other step ended'
else
  fail 'surface: the mutation catalogue runs alone, after every other step ended' \
       "its start the last but one line of the log, its end the last" \
       "$(tail -n 4 "$WORK/pool-catalogue.log" | tr '\n' ' ')"
fi
# A step killed from outside (the kernel short of memory) leaves no verdict, and that is red.
export POOL_ORPHAN=check-adr.sh
pool_run 3 orphan
unset POOL_ORPHAN
if grep -qF 'adr allocator and link check died without a verdict' "$WORK/pool-orphan.out" \
   && ! grep -qF 'died without a verdict' "$WORK/pool-peak.out" \
   && grep -qE 'suite\(s\) failed' "$WORK/pool-orphan.out"; then
  pass 'surface: a step killed before its verdict is red by name'
else
  fail 'surface: a step killed before its verdict is red by name' \
       "'adr allocator and link check died without a verdict' only in the world that kills it" \
       "orphan world: $(grep -E 'died|failed|green' "$WORK/pool-orphan.out" | tr '\n' ' ')"
fi
# The slots are files in /tmp, and a cleaner can take them away in the middle of a run. Made again, the
# run goes on; when they cannot be, it ends red and says why. Waiting for ever is what it must not do:
# two suites did, left behind by the first version of the interrupt probe below.
export POOL_WIPE="$FIRST_STEP_FILE"
POOL_WIPED=''
for POOL_CASE in gone blocked; do
  : > "$WORK/pool-$POOL_CASE.log"; POOL_RC=0
  [ "$POOL_CASE" = gone ] || export POOL_WIPE_FILE=1 POOL_SLOW="$FIRST_STEP_FILE"
  pool_env 3 "$WORK/pool-$POOL_CASE.log" timeout -k 5 20 "$POOL/tests/run-all.sh" > "$WORK/pool-$POOL_CASE.out" 2>&1 || POOL_RC=$?
  POOL_WIPED+="$POOL_CASE $POOL_RC $(grep -c '^+' "$WORK/pool-$POOL_CASE.log" || true) $(grep -cF 'no slot can be opened' "$WORK/pool-$POOL_CASE.out" || true),"
done
unset POOL_WIPE POOL_WIPE_FILE POOL_SLOW; rm -f "$WORK/pool-slots"
# The step that took the slots away sleeps 30 s: the end in red takes it along.
! kill "$(cat "$WORK/pool-blocked.log.pid")" 2>/dev/null || POOL_WIPED+=' and a step left running'
POOL_STARTED="$(cut -d' ' -f6 <<< "$POOL_WIPED")"
if [ "$POOL_WIPED" = "gone $POOL_PEAK_RC $POOL_STEPS 0,blocked 1 $POOL_STARTED 1," ] && [ "${POOL_STARTED:-99}" -lt "$POOL_STEPS" ]; then
  pass 'surface: slots that vanish in the middle of a run are made again, or end it in red'
else
  fail 'surface: slots that vanish in the middle of a run are made again, or end it in red' \
       "gone $POOL_PEAK_RC $POOL_STEPS 0,blocked 1 <fewer than $POOL_STEPS> 1, — as: world, rc, steps started, times it said why" "$POOL_WIPED"
fi

pool_race_wait() {
  local i file
  # 60 s: one suite waits here for another to end, beside whatever else the machine is running.
  for ((i = 0; i < 1200; i++)); do
    for file in "$@"; do [ ! -f "$file" ] || return 0; done
    sleep 0.05
  done
  printf 'race barrier not reached: %s\n' "$*" >&2
  return 1
}

# The real suite and Check reader share a clean Git fixture. The stubs and the witness count
# invocations independently of the reader's announcements and keep the outer pool out of it.
pool_reuse() (
  local tree="$WORK/pool-reuse-${1:-plain}" log="$WORK/reuse.log" out="$WORK/reuse.out"
  local table wrong kept='' cache base rc=0 calls world wanted
  local sensor="$TIMEOUT_STEP_FILE" neighbor=check-gates.sh
  cp -r "$POOL" "$tree" || exit 1
  cp "$ROOT/tests/check-checkpoint.sh" "$tree/tests/checkpoint-reader.sh" || exit 1
  cp "$tree/bin/sdd" "$tree/bin/sdd-link-agents" && cp "$tree/bin/sdd" "$tree/bin/sdd-worker" || exit 1
  CDPATH='' cd "$tree" || exit 1
  git init -q && git config user.name Fixture && git config user.email fixture@example.invalid &&
    git config core.hooksPath /dev/null || exit 1
  if [[ "${1:-}" = race || "${1:-}" = preparing ]]; then
    local -x RACE="$WORK/$1"
    mkdir -p "$RACE" || exit 1
    export -f pool_race_wait
    cat > "$tree/tests/check-dry-run.sh" <<'STUB'
#!/usr/bin/env bash
case "${RACE_ROLE:-}:${0##*/}" in
  newer:check-dry-run.sh)
    touch "$RACE/newer-sensor"
    pool_race_wait "$RACE/release-newer" || exit 88
    printf 'programmed failure in the newer suite\n'
    exit 1 ;;
  older:check-entrypoint.sh)
    touch "$RACE/older-sensor"
    pool_race_wait "$RACE/release-older-sensor" || exit 88 ;;
esac
STUB
    # Hold the oldest capture before its first sensor log can be copied.
    cp "$tree/tests/check-dry-run.sh" "$tree/tests/check-entrypoint.sh" || exit 1
  fi
  table="$tree/checkpoint.md"; wrong="$tree/wrong.md"
  {
    printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n'
    printf '|---|---|---|---|---|\n'
    printf '| I1 | sensor | `o=$(bash tests/%s 2>&1); r=$?; n=$(grep -c '\''^  ok    .* of %s$'\'' <<< "$o"); echo "$r $n"` → `0 2` | done | abc1234 |\n' "$sensor" "$sensor"
    printf '| I2 | neighbor | `o=$(bash tests/%s 2>&1); r=$?; n=$(grep -c '\''^  ok    .* of %s$'\'' <<< "$o"); echo "$r $n"` → `0 2` | done | abc1234 |\n' "$neighbor" "$neighbor"
  } > "$table"
  sed '/^| I1 /s/ → `0 2`/ → `0 3`/' "$table" > "$wrong" || exit 1
  git add . && git commit -qm fixture && base="$(git rev-parse --verify HEAD)" || exit 1
  # shellcheck source=tests/pool.sh
  . "$tree/tests/pool.sh" || exit 1
  if declare -F pool_kept >/dev/null; then kept="$(pool_kept "$tree")" || exit 1; fi
  trap 'if [ -n "$kept" ]; then rm -rf -- "$kept"; fi' EXIT

  reuse_run() {
    : > "$log"; rc=0
    pool_env "${REUSE_JOBS:-3}" "$log" "$@" > "$out" 2>&1 || rc=$?
  }
  reuse_replay() {
    REUSE_JOBS="${2:-3}" reuse_run bash "$tree/tests/checkpoint-reader.sh" --green "$1"
    calls="$(pool_names "$log")"
    calls="$(grep -cxF "$sensor" <<< "$calls" || true) $(grep -cxF "$neighbor" <<< "$calls" || true)"
  }

  if [[ "${1:-}" = race || "${1:-}" = preparing ]]; then
    local older newer older_capture='' older_rc=0 newer_rc=0 replay
    local older_barrier=older-sensor newer_jobs=3
    if [ "$1" = preparing ]; then
      older_barrier='older-status'; newer_jobs=1
      reuse_run "$tree/tests/run-all.sh"
      [ "$rc" = 0 ] && cache="$(pool_kept_run "$kept")" &&
        [ "$(cat "$cache/head")" = "$base" ] || { cat "$out"; exit 1; }
      local -x RACE_GIT
      RACE_GIT="$(command -v git)" || exit 1
      mkdir "$RACE/bin" || exit 1
      cat > "$RACE/bin/git" <<'SHIM'
#!/usr/bin/env bash
if [ "${RACE_ROLE:-}" = older ] && [ "${3:-}" = status ] &&
   [ "${4:-}" = --porcelain ] && [ ! -e "$RACE/older-status" ]; then
  touch "$RACE/older-status"
  pool_race_wait "$RACE/release-older-sensor" || exit 88
fi
exec "$RACE_GIT" "$@"
SHIM
      chmod +x "$RACE/bin/git" || exit 1
      export PATH="$RACE/bin:$PATH"
    fi
    trap 'touch "$RACE/release-older-sensor" "$RACE/release-newer"; wait
          if [ -n "$kept" ]; then rm -rf -- "$kept"; fi' EXIT
    RACE_ROLE=older pool_env 3 "$RACE/older.log" timeout --foreground -k 3 150 "$tree/tests/run-all.sh" > "$RACE/older.out" 2>&1 &
    older=$!
    pool_race_wait "$RACE/$older_barrier" || { cat "$RACE/older.out"; exit 1; }
    if [ "$1" = race ]; then
      older_capture="$(pool_kept_run "$kept")" || exit 1
    else
      [ ! -e "$cache" ] && [ ! -e "$RACE/older-sensor" ] || exit 1
    fi
    RACE_ROLE=newer pool_env "$newer_jobs" "$RACE/newer.log" timeout --foreground -k 3 150 "$tree/tests/run-all.sh" > "$RACE/newer.out" 2>&1 &
    newer=$!
    pool_race_wait "$RACE/newer-sensor" || { cat "$RACE/newer.out"; exit 1; }
    touch "$RACE/release-older-sensor"
    wait "$older" || older_rc=$?
    touch "$RACE/release-newer"
    wait "$newer" || newer_rc=$?
    printf 'concurrent suites: older rc %s, newer rc %s\n' "$older_rc" "$newer_rc"
    [ "$older_rc $newer_rc" = '0 1' ] && grep -qF 'suite green' "$RACE/older.out" &&
      grep -qFx 'programmed failure in the newer suite' "$RACE/newer.out" &&
      [ "$(pool_clean_commit "$tree")" = "$base" ] || { cat "$RACE/older.out" "$RACE/newer.out"; exit 1; }

    POOL_RED="$sensor" reuse_replay "$table"
    replay="$rc $calls"
    cp "$out" "$RACE/parallel.out" || exit 1
    printf 'parallel replay: rc %s, calls %s\n' "$rc" "$calls"
    POOL_RED="$sensor" reuse_replay "$table" 1
    printf 'cold replay: rc %s, calls %s\n' "$rc" "$calls"
    [ "$replay" = '1 1 1' ] && [ "$rc $calls" = "$replay" ] &&
      grep -qF "I1: expected '0 2', got '1 2'" "$RACE/parallel.out" &&
      grep -qF "I1: expected '0 2', got '1 2'" "$out" &&
      grep -qF "I2 is green (prints '0 2', rc 0)" "$RACE/parallel.out" &&
      grep -qF "I2 is green (prints '0 2', rc 0)" "$out" || { cat "$RACE/parallel.out" "$out"; exit 1; }
    [ ! -e "$older_capture" ] || { printf 'the older capture is still there\n'; exit 1; }
    exit 0
  fi

  if [ "${1:-}" = retry ]; then
    local start=$SECONDS
    POOL_RECOVER="$sensor" reuse_run "$tree/tests/run-all.sh"
    calls="$(pool_names "$log")"
    wanted="$rc $(timeout_counts "$calls" "$(cat "$out")" "$sensor") $(grep -cxF "$neighbor" <<< "$calls" || true)"
    printf 'parallel recovered: rc, attempts, warnings, neighbor = %s in %s s\n' "$wanted" "$((SECONDS - start))"
    [ "$wanted" = '0 2 1 1' ] &&
      [ "$(grep -F "+$sensor|" "$log" | sort -u | wc -l)" = 1 ] &&
      grep -qF "$TIMEOUT_STEP_NAME exceeded its 1 s timeout, retrying (2/2)" "$out" &&
      grep -qxF "  ok    partial output of $sensor" "$out" || { cat "$out"; exit 1; }
    reuse_replay "$wrong"
    printf 'after recovery: rc %s, calls %s\n' "$rc" "$calls"
    [ "$rc $calls" = '1 1 0' ] && grep -qF "I1: expected '0 3', got '0 2'" "$out" &&
      grep -qF "I2 is green (prints '0 2', rc 0)" "$out" || { cat "$out"; exit 1; }

    POOL_RED="$sensor" reuse_run "$tree/tests/run-all.sh"
    calls="$(pool_names "$log")"
    [ "$rc $(timeout_counts "$calls" "$(cat "$out")" "$sensor")" = '1 1 0' ] || { cat "$out"; exit 1; }
    reuse_replay "$table"
    printf 'after ordinary failure: rc %s, calls %s\n' "$rc" "$calls"
    [ "$rc $calls" = '0 1 1' ] || { cat "$out"; exit 1; }
    exit 0
  fi

  if [ "${1:-}" = twin ]; then
    reuse_run "$tree/tests/run-all.sh"
    [ "$rc" = 0 ] && cp -r -- "$(pool_kept_run "$kept")" "$kept/run.twin00" || { cat "$out"; exit 1; }
    POOL_RED="$sensor" reuse_replay "$table"
    printf 'two captures: rc %s, calls %s\n' "$rc" "$calls"
    [ "$rc $calls" = '1 1 1' ] || { cat "$out"; exit 1; }
    exit 0
  fi

  if [ "${1:-}" = unreadable ]; then
    local mode unreadable='' parallel
    mkdir "$WORK/reuse-shim" || exit 1
    # The refusal comes from find itself: root would read a directory whatever its mode.
    cat > "$WORK/reuse-shim/find" <<'SHIM'
#!/usr/bin/env bash
if [ -n "${REUSE_UNREADABLE:-}" ] && [ "$1" = "$REUSE_UNREADABLE" ]; then
  [ ! -r "$1" ] || echo 'capture listing was denied while the directory stayed readable'
  exit 1
fi
exec /usr/bin/find "$@"
SHIM
    chmod +x "$WORK/reuse-shim/find" || exit 1
    for mode in intact unreadable; do
      reuse_run "$tree/tests/run-all.sh"
      [ "$rc" = 0 ] || { cat "$out"; exit 1; }
      POOL_RED="$sensor" reuse_replay "$table"
      printf '%s green control: rc %s, calls %s\n' "$mode" "$rc" "$calls"
      [ "$rc $calls" = '0 0 0' ] || { cat "$out"; exit 1; }

      : > "$kept/keep" || exit 1
      if [ "$mode" = unreadable ]; then unreadable="$kept"; fi
      REUSE_JOBS=1 REUSE_UNREADABLE="$unreadable" PATH="$WORK/reuse-shim:$PATH" \
        POOL_RED="$sensor" reuse_run "$tree/tests/run-all.sh"
      [ "$rc" = 1 ] && grep -qF "1 suite(s) failed" "$out" &&
        [ "$(pool_clean_commit "$tree")" = "$base" ] || { cat "$out"; exit 1; }
      [ -f "$kept/keep" ] || { printf 'unrelated file removed during invalidation\n'; exit 1; }
      if [ "$mode" = unreadable ]; then
        grep -qxF 'capture listing was denied while the directory stayed readable' "$out" || { cat "$out"; exit 1; }
      fi

      POOL_RED="$sensor" reuse_replay "$table"
      parallel="$rc $calls"
      grep -E 'I1: expected|I2 is green' "$out" > "$WORK/reuse-parallel"
      POOL_RED="$sensor" reuse_replay "$table" 1
      printf '%s after serial red: parallel %s; cold %s %s (rc and calls)\n' "$mode" "$parallel" "$rc" "$calls"
      [ "$parallel" = '1 1 1' ] && [ "$rc $calls" = "$parallel" ] &&
        cmp -s "$WORK/reuse-parallel" <(grep -E 'I1: expected|I2 is green' "$out") &&
        grep -qF "I1: expected '0 2', got '1 2'" "$out" &&
        grep -qF "I2 is green (prints '0 2', rc 0)" "$out" || { cat "$WORK/reuse-parallel" "$out"; exit 1; }
    done
    exit 0
  fi

  if [ "${1:-}" = checkout ]; then
    local other="$WORK/reuse-other"
    # A linked worktree shares the common Git directory and commit, but needs its own suite proof.
    git worktree add -q --detach "$other" "$base" || exit 1
    [ "$(pool_clean_commit "$tree")" = "$base" ] &&
      [ "$(pool_clean_commit "$other")" = "$base" ] || exit 1

    reuse_run "$tree/tests/run-all.sh"
    [ "$rc" = 0 ] || { cat "$out"; exit 1; }
    local -x POOL_RED="$sensor"
    reuse_replay "$table"
    printf 'source checkout: rc %s, calls %s\n' "$rc" "$calls"
    [ "$rc $calls" = '0 0 0' ] || { cat "$out"; exit 1; }

    reuse_replay "$other/checkpoint.md"
    printf 'other checkout: rc %s, calls %s\n' "$rc" "$calls"
    [ "$rc $calls" = '1 1 1' ] && grep -qF "I1: expected '0 2', got '1 2'" "$out" &&
      grep -qF "I2 is green (prints '0 2', rc 0)" "$out" || { cat "$out"; exit 1; }
    exit 0
  fi

  [ -z "${1:-}" ] || exit 1
  reuse_replay "$table"
  printf 'cold: rc %s, calls %s\n' "$rc" "$calls"
  [ "$rc $calls" = '0 1 1' ] || { cat "$out"; exit 1; }
  grep -F 'is green' "$out" > "$WORK/reuse-cold"
  reuse_run "$tree/tests/run-all.sh"
  [ "$rc" = 0 ] || { cat "$out"; exit 1; }
  reuse_replay "$table"
  printf 'warm: rc %s, calls %s\n' "$rc" "$calls"
  [ "$rc $calls" = '0 0 0' ] && cmp -s "$WORK/reuse-cold" <(grep -F 'is green' "$out") ||
    { cat "$out"; exit 1; }
  reuse_replay "$wrong"
  printf 'wrong expected value: rc %s, calls %s\n' "$rc" "$calls"
  [ "$rc $calls" = '1 0 0' ] && grep -qF "I1: expected '0 3', got '0 2'" "$out" ||
    { cat "$out"; exit 1; }

  for world in commit dirty red missing; do
    [ -z "$(git status --porcelain)" ] || exit 1
    reuse_run "$tree/tests/run-all.sh"
    cache="$(pool_kept_run "$kept")" || exit 1
    [ "$rc" = 0 ] && [ "$(cat "$cache/head")" = "$(git rev-parse HEAD)" ] &&
      [ -f "$cache/$sensor" ] && [ -f "$cache/$neighbor" ] || { cat "$out"; exit 1; }
    wanted='1 1 1'
    case "$world" in
      commit)
        git commit -q --allow-empty -m 'new HEAD' && [ "$(git rev-parse HEAD)" != "$base" ] || exit 1 ;;
      dirty)
        : > dirt
        [ "$(git status --porcelain)" = '?? dirt' ] || exit 1 ;;
      red)
        POOL_RED=check-dry-run.sh reuse_run "$tree/tests/run-all.sh"
        cache="$(pool_kept_run "$kept")" || exit 1
        [ "$rc" = 1 ] && [ ! -e "$cache/head" ] || { cat "$out"; exit 1; } ;;
      missing)
        mv -- "$cache/$sensor" "$WORK/reuse-missing" &&
          [ ! -e "$cache/$sensor" ] && [ -f "$cache/$neighbor" ] && [ -f "$cache/head" ] || exit 1
        wanted='1 1 0' ;;
    esac
    POOL_RED="$sensor" reuse_replay "$table"
    printf '%s: rc %s, calls %s\n' "$world" "$rc" "$calls"
    [ "$rc $calls" = "$wanted" ] && grep -qF "I1: expected '0 2', got '1 2'" "$out" &&
      grep -qF "I2 is green (prints '0 2', rc 0)" "$out" || { cat "$out"; exit 1; }
    if [ "$world" = dirty ]; then mv -- dirt "$WORK/reuse-dirt" || exit 1; fi
  done
)
if [ -z "${SDD_MUTANT:-}" ]; then
  REUSE_DESC='surface: green suite reuse passes one hit and four fallbacks'
  if REUSE_REPORT="$(pool_reuse 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$REUSE_REPORT")"
    pass "$REUSE_DESC"
  else
    fail "$REUSE_DESC" 'same clean verdict, 0 extra calls on reuse, 1 per fallback' "$REUSE_REPORT"
  fi
  RACE_DESC='surface: a newer red suite invalidates an older concurrent run'
  if RACE_REPORT="$(pool_reuse race 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$RACE_REPORT")"
    pass "$RACE_DESC"
  else
    fail "$RACE_DESC" 'older rc 0, newer rc 1, both replays rc 1 with one call per sensor' "$RACE_REPORT"
  fi
  PREPARING_DESC='surface: a newer serial red suite invalidates an older run still preparing its capture'
  if PREPARING_REPORT="$(pool_reuse preparing 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$PREPARING_REPORT")"
    pass "$PREPARING_DESC"
  else
    fail "$PREPARING_DESC" 'older rc 0, newer rc 1, both replays rc 1 with one call per sensor' "$PREPARING_REPORT"
  fi
  TWIN_DESC='surface: two suite captures at once answer no Check'
  if TWIN_REPORT="$(pool_reuse twin 2>&1)"; then
    printf '  %s\n' "$TWIN_REPORT"
    pass "$TWIN_DESC"
  else
    fail "$TWIN_DESC" 'rc 1 with one call per sensor' "$TWIN_REPORT"
  fi
  UNREADABLE_DESC='surface: an unreadable capture directory cannot preserve stale suite proof'
  if UNREADABLE_REPORT="$(pool_reuse unreadable 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$UNREADABLE_REPORT")"
    pass "$UNREADABLE_DESC"
    pass 'surface: capture listing failure is exercised regardless of read privileges'
  else
    fail "$UNREADABLE_DESC" 'green control reuses; after serial red, both replays fail with one call per sensor' "$UNREADABLE_REPORT"
  fi
  CHECKOUT_DESC='surface: a green suite cannot answer Checks of another checkout'
  if CHECKOUT_REPORT="$(pool_reuse checkout 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$CHECKOUT_REPORT")"
    pass "$CHECKOUT_DESC"
  else
    fail "$CHECKOUT_DESC" 'same clean SHA, source rc 0 with no calls, other rc 1 with one call per sensor' "$CHECKOUT_REPORT"
  fi
  RETRY_REUSE=0
  if RETRY_REPORT="$(pool_reuse retry 2>&1)"; then
    printf '  %s\n' "$(tr '\n' ';' <<< "$RETRY_REPORT")"
  else
    RETRY_REUSE=1
    printf '  retry reuse: %s\n' "$RETRY_REPORT"
  fi
fi

# An interrupt takes every running step with it, whoever receives it: the group (Ctrl-C at a
# terminal) or the suite's own pid alone (a supervisor's TERM). Three steps sleep 30 s; the bound is
# 10. In the HUP world they ignore SIGTERM, so only the SIGKILL that follows ends them.
pool_signal() { # pool_signal <INT|TERM|HUP> <group|pid> — PUBLISHES POOL_ENDED / POOL_LEFT / POOL_RC
  local log="$WORK/pool-$1-$2.log" shell pid target
  local -a left=()
  : > "$log"; POOL_ENDED=0; POOL_RC=0
  [ "$1" != HUP ] || local -x POOL_STUBBORN=1
  POOL_SLOW='check-autonomy.sh check-worker.sh check-gates.sh' pool_env 3 "$log" \
    setsid env --default-signal=INT "$POOL/tests/run-all.sh" > "$log.out" 2>&1 &
  shell=$!
  # The suite leads the session setsid made; $! is only the shell of this sensor that waits for it.
  for _ in $(seq 1 200); do
    pid="$(pgrep -P "$shell")" || true
    [ -z "$pid" ] || mapfile -t left < <(pgrep -s "$pid" -fx 'sleep 30')
    [ "${#left[@]}" -lt 3 ] || break
    sleep 0.1
  done
  [ "${#left[@]}" -ge 3 ] || broken "pool interrupt probe: ${#left[@]} slow step(s) alive, not 3 — there is nothing to interrupt"
  target="$pid"; [ "$2" = pid ] || target="-$pid"
  kill "-$1" -- "$target" 2>/dev/null || true
  for _ in $(seq 1 100); do kill -0 "$pid" 2>/dev/null || { POOL_ENDED=1; break; }; sleep 0.1; done
  wait "$shell" 2>/dev/null || POOL_RC=$?
  POOL_LEFT="$(pgrep -s "$pid" | grep -c . || true)"
  pkill -KILL -s "$pid" 2>/dev/null || true
}
for POOL_CASE in 'INT group' 'INT pid' 'TERM pid' 'HUP pid'; do
  # shellcheck disable=SC2086  # two words, two arguments
  pool_signal $POOL_CASE
  if [ "$POOL_ENDED" = 1 ] && [ "$POOL_RC" != 0 ] && [ "$POOL_LEFT" = 0 ]; then
    pass "surface: $POOL_CASE stops the suite and every step running beside it"
  else
    fail "surface: $POOL_CASE stops the suite and every step running beside it" \
         "the suite gone within 10 s, rc non-zero, none of its processes left" \
         "ended: $POOL_ENDED, rc $POOL_RC, $POOL_LEFT process(es) left"
  fi
done

# POOL_PIDS keeps the number of a step that ended, and the system may have given it to a program of
# somebody else's: here, one that is alive and is no child of the shell that stops the pool.
sleep 60 & POOL_OTHER=$!
POOL_GOT="$(timeout 20 bash -c '
  . "$1"; ( pool_child; exec sleep 61 ) & own=$!
  POOL_PIDS=("$2" "$own"); pool_stop; wait "$own" 2>/dev/null
  if kill -0 "$own" 2>/dev/null; then echo "own alive"; else echo "own gone"; fi' _ "$ROOT/tests/pool.sh" "$POOL_OTHER" 2>&1)" || true
if kill -0 "$POOL_OTHER" 2>/dev/null; then POOL_GOT+=', other alive'; else POOL_GOT+=', other gone'; fi
kill "$POOL_OTHER" 2>/dev/null || true; wait "$POOL_OTHER" 2>/dev/null || true
if [ "$POOL_GOT" = 'own gone, other alive' ]; then
  pass "surface: stopping the pool ends its own steps and no process that took the number of a finished one"
else
  fail "surface: stopping the pool ends its own steps and no process that took the number of a finished one" \
       'own gone, other alive' "$POOL_GOT"
fi

# How many at once is the machine's answer: a third of its cores, six at most, and one at a time,
# said, when memory or disk is short. The machine is three commands on PATH, faked here.
POOL_BIN="$WORK/pool-bin"; mkdir -p "$POOL_BIN"
printf '#!/bin/sh\necho "$POOL_CORES"\n' > "$POOL_BIN/nproc"
printf '#!/bin/sh\necho "               total        used        free      shared  buff/cache   available"\necho "Mem:           32000        1000        1000           1        1000       $POOL_MEM"\n' > "$POOL_BIN/free"
printf '#!/bin/sh\necho Avail\necho "$POOL_DISK"\n' > "$POOL_BIN/df"
chmod +x "$POOL_BIN"/*
pool_jobs() { # pool_jobs <cores> <MiB available> <MiB on disk> [VAR=value…] — "<jobs> <rc> <said: 0|1>"
  local out rc=0 cores="$1" mem="$2" disk="$3"; shift 3
  out="$(env -u SDD_TEST_JOBS -u SDD_MUTANT SDD_TEST_SLOTS="$WORK/pool-slots" PATH="$POOL_BIN:$PATH" \
    POOL_CORES="$cores" POOL_MEM="$mem" POOL_DISK="$disk" "$@" \
    bash -c '. "$1"; pool_init 2>"$2"; echo "$POOL_JOBS $?"' _ "$ROOT/tests/pool.sh" "$WORK/pool-said" 2>/dev/null)" || rc=$?
  [ "$rc" = 0 ] || out="broken $rc"
  if [ -s "$WORK/pool-said" ]; then printf '%s said' "$out"; else printf '%s' "$out"; fi
}
printf 'not a directory\n' > "$WORK/pool-file"; ln -s "$WORK" "$WORK/pool-link"; mkdir -m 500 "$WORK/pool-locked"
POOL_GOT="$(
  printf 'big %s\n'      "$(pool_jobs 20 16000 90000)"
  printf 'huge %s\n'     "$(pool_jobs 96 64000 90000)"
  printf 'eight %s\n'    "$(pool_jobs 8 16000 90000)"
  printf 'two %s\n'      "$(pool_jobs 2 16000 90000)"
  printf 'memory %s\n'   "$(pool_jobs 20 5000 90000)"
  printf 'disk %s\n'     "$(pool_jobs 20 16000 3000)"
  printf 'blind %s\n'    "$(pool_jobs 20 '' 90000)"
  printf 'asked %s\n'    "$(pool_jobs 2 16000 90000 SDD_TEST_JOBS=4)"
  printf 'one %s\n'      "$(pool_jobs 20 16000 90000 SDD_TEST_JOBS=1)"
  printf 'mutant %s\n'   "$(pool_jobs 20 16000 90000 SDD_MUTANT=1)"
  printf 'slots %s\n'    "$(pool_jobs 20 16000 90000 SDD_TEST_SLOTS="$WORK/pool-file")"
  printf 'link %s\n'     "$(pool_jobs 20 16000 90000 SDD_TEST_SLOTS="$WORK/pool-link")"
  printf 'locked %s\n'   "$(pool_jobs 20 16000 90000 SDD_TEST_SLOTS="$WORK/pool-locked")"
  printf 'zero %s\n'     "$(pool_jobs 20 16000 90000 SDD_TEST_JOBS=0)"
  printf 'word %s\n'     "$(pool_jobs 20 16000 90000 SDD_TEST_JOBS=many)"
)"
POOL_WANT='big 6 0
huge 6 0
eight 2 0
two 1 0
memory 1 0 said
disk 1 0 said
blind 1 0 said
asked 4 0
one 1 0
mutant 1 0
slots 1 0 said
link 1 0 said
locked 1 0 said
zero 1 2 said
word 1 2 said'
# Mode 500 does not stop root, who gets the slot and so the six.
if [ "$(id -u)" = 0 ]; then POOL_WANT="${POOL_WANT/locked 1 0 said/locked 6 0}"; fi
if [ "$POOL_GOT" = "$POOL_WANT" ]; then
  pass 'surface: the machine decides how many run at once, and a short one runs one at a time and says so'
else
  fail 'surface: the machine decides how many run at once, and a short one runs one at a time and says so' \
       "$(tr '\n' ',' <<< "$POOL_WANT")" "$(tr '\n' ',' <<< "$POOL_GOT")"
fi

# A step that leaves a folder in the checkout, even for a second, stops the `sdd run` another step
# has going: the kit guard reads this checkout through `git status` and answers kit-touched. One at
# a time the two never met. Side by side they did on the first measured run (2026-12-23,
# check-worker.sh against check-autonomy.sh). The folders stay here because a Codex sandbox gives
# the suite nowhere else outside /tmp to write, so .gitignore hides them and this reads the pair.
# DECLARED LIMIT: a template built through any other variable is not seen.
checkout_folders() { # checkout_folders <file>... — the names mktemp makes at the root of the checkout
  sed -nE '/mktemp/s@.*"(\$ROOT|\$\{ROOT\}|\$\{SDD_MUTATION_FIXTURE_ROOT[^}]*\})/([^"/]*)XXXXXX".*@\2x1@p' "$@" | sort -u
}
POOL_IGNORE="$WORK/ignore"; git init -q "$POOL_IGNORE"; cp "$ROOT/.gitignore" "$POOL_IGNORE/"
pool_ignored() { git -C "$POOL_IGNORE" -c core.excludesFile=/dev/null check-ignore -q "$1/file"; }
if pool_ignored .sdd-nobody-x1; then broken "checkout folder probe: .gitignore hides a name nobody declared"; fi
POOL_FOLDERS="$(checkout_folders "$ROOT"/tests/*.sh)"
[ "$(grep -c . <<< "$POOL_FOLDERS" || true)" -ge 2 ] \
  || broken "checkout folder probe: read '$POOL_FOLDERS', and the suite makes two such folders"
POOL_SEEN=""
while IFS= read -r f; do pool_ignored "$f" || POOL_SEEN+=" $f"; done <<< "$POOL_FOLDERS"
if [ -z "$POOL_SEEN" ]; then
  pass 'surface: no step shows the kit guard a folder it makes in the checkout'
else
  fail 'surface: no step shows the kit guard a folder it makes in the checkout' \
       "every folder a step makes at the root of the checkout ignored by .gitignore" "seen by git status:$POOL_SEEN"
fi
fi

# ---------------------------------------------------------------------------
# surface: the suite, the catalogue and every sensor clear the repository a git-driven caller hands
# them (#226)
#
# Inside a linked worktree, `git bisect run`, `git rebase --exec`, the pre-commit and pre-push hooks
# and a `!` alias all export an absolute GIT_DIR, and every fixture of every sensor trusts `cd` or
# `git -C` to aim git at a temporary repo — which GIT_DIR beats. Measured on 89df2e5: ONE
# `bash tests/check-hat.sh` under the GIT_DIR of a linked worktree wrote `core.bare = true` and a
# `user.email` into the config of the main repository.
#
# The world is a BAIT repository (one commit, one tag) and the FAILFAST suite with ONE stub swapped
# for what a fixture does: init, config, add, an empty commit and a tag, in a temp dir of its own.
# Every run below aims GIT_DIR and GIT_INDEX_FILE at the bait, as the pre-commit hook of a linked
# worktree does — the widest set a measured caller exports (GIT_WORK_TREE was measured from none, and
# with it set the catalogue's selftest dies before it tags anything, so the probe would read a
# crash as a clean bait):
#   armed     the stub ALONE must move the bait — with the poison unarmed, the two below prove nothing;
#   suite     the copied run-all.sh must leave the bait as it found it, AND the stub must have run
#             and tagged its OWN repo (git still worked — it just worked where it was told);
#   catalogue the real check-mutation.sh must leave it too. Its `--only` and `--touched` run a sensor
#             without run-all.sh, and its selftests tag a fixture repo in every mode before any
#             argument is judged — the `base` and `hat` tags of the 2026-10-05 incident. An unknown
#             slug is refused right after them, so the probe costs the selftests (~2 s) and no mutant;
#   alone     the real check-hat.sh, run ALONE (2 to 5 s): on 89df2e5 it wrote a `user.email` into the
#             bait and exited 0, never noticing — the sensor that reproduced the incident's config.
# One definition does the clearing, tests/isolate-git.sh, and the CENSUS asserts that run-all.sh and
# every tests/check-*.sh source it, in its one spelling, before the first line that runs git (a
# non-comment line with `git` as a word, a path ending in `/git`, or the variable GIT). Its negative
# control is a world of eight known answers (below): the census must name exactly the four wrong
# ones, or it is SENSOR-BROKEN — a census that names nobody there names nobody anywhere.
# The sourced file reads the list off `git rev-parse --local-env-vars`, and REFUSES a list that
# names no GIT_DIR — so each assertion also runs its entry point behind a git that answers that one
# question with nothing (a wrapper ahead on PATH, every other call handed to the real git) and
# demands rc 1, the refusal's sentence, and no step or selftest run.
# The census floor counts run-all.sh plus the sixteen sensors of 89df2e5; it moves with a new sensor.
# Outside a mutant only: apply_mutant sabotages bin/ and nothing here reads it, so inside one the
# verdict cannot move and each mutant would pay ~4 s to read it again.
# ---------------------------------------------------------------------------
GITENV_STUB=check-templates.sh
gitenv_bait() { # gitenv_bait <dir> — a fresh bait repo with one commit and one tag, built free of any inherited GIT_DIR
  rm -rf "$1"; mkdir -p "$1"
  ( unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
    cd "$1" && git init -q -b main . && printf 'bait\n' > README && git add README \
      && git -c user.email=bait@invalid -c user.name=bait -c commit.gpgsign=false commit -qm bait \
      && git tag bait ) >/dev/null 2>&1 \
    || broken "gitenv probe: the bait repository could not be built"
}
gitenv_print() { # gitenv_print <dir> — what a stray fixture could touch: config, HEAD, every ref, the index
  cat "$1/.git/config" "$1/.git/HEAD" 2>&1
  git --git-dir="$1/.git" for-each-ref --format='%(refname) %(objectname)' 2>&1
  cksum < "$1/.git/index" 2>&1
}
gitenv_poisoned() { # gitenv_poisoned <bait> <command...> — runs it the way a linked worktree's hook would
  local b="$1"; shift
  env -u SDD_MUTANT -u SDD_MUTANT_FIRST -u SDD_TPL_SELFTEST_CHILD \
    GIT_DIR="$b/.git" GIT_INDEX_FILE="$b/.git/index" "$@"
}
GITENV_SOURCE='. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"'
# ⚠️ DECLARED LIMIT (D15): like LINT_FLOOR, this floor is written by hand and nothing measures it.
# `GITENV_FLOOR=0` alone survives the sabotage pass — it bites only paired with a narrowed glob, two
# edits — and a floor a new sensor left behind keeps passing while it describes a smaller suite than
# the one the census reads. 17 -> 18 with tests/check-worker.sh (ADR 0022).
GITENV_FLOOR=21
gitenv_census() { # gitenv_census <tests dir> — PUBLISHES GITENV_SEEN (entry points read) and GITENV_MISSING (names not sourcing it before their first git)
  local f at
  GITENV_SEEN=0; GITENV_MISSING=""
  for f in "$1/run-all.sh" "$1"/check-*.sh; do
    [ -f "$f" ] || continue
    GITENV_SEEN=$((GITENV_SEEN + 1))
    # A line runs git when it names `git` as a word, a path ending in `/git` (`/usr/bin/git`,
    # "$ROOT/bin/git" — the `.` and the `-` on the right keep `/git.sh` and `/git-core` out), or the
    # variable GIT exactly ($GIT, ${GIT}, "$GIT", and the parameter under any modifier, ${GIT:-git},
    # ${GIT-git}, ${GIT:=git} — never $GIT_DIR nor $GITHUB; Codex on PR #244). ⚠️ DECLARED LIMITS (D15): a git run through a
    # variable of any other name ("$g" init) is undecidable in a line regex, like the variable operand
    # of `cd` in RULE 2 of check-pipefail.sh; this census does not see it. And a path through a `git`
    # directory (`$HOME/.config/git/config`) reads as a git run: fail closed, a sensor carrying one
    # above its source is named, and the line moves below the source.
    at="$(awk -v want="$GITENV_SOURCE" '
      $0 == want && !src { src = NR }
      !first && $0 !~ /^[[:space:]]*#/ &&
        ($0 ~ /(^|[^[:alnum:]_.\/-])git([^[:alnum:]_-]|$)/ || $0 ~ /\/git([^[:alnum:]_.-]|$)/ ||
         $0 ~ /[$]([{]GIT([^}[:alnum:]_][^}]*)?[}]|GIT([^[:alnum:]_]|$))/) { first = NR }
      END { print (src ? src : 0), (first ? first : 0) }' "$f")"
    # sourced nowhere, or sourced below a line that already ran git
    case "$at" in
      "0 "*) GITENV_MISSING="${GITENV_MISSING:+$GITENV_MISSING }${f##*/}" ;;
      *) [ "${at#* }" = 0 ] || [ "${at%% *}" -lt "${at#* }" ] \
           || GITENV_MISSING="${GITENV_MISSING:+$GITENV_MISSING }${f##*/}" ;;
    esac
  done
}
gitenv_mute() { # gitenv_mute <out> <command...> — runs it behind a git that names no repository variable; PUBLISHES GITENV_MUTE_RC
  GITENV_MUTE_RC=0
  env -u SDD_MUTANT -u SDD_MUTANT_FIRST -u SDD_TPL_SELFTEST_CHILD PATH="$WORK/gitenv-mute:$PATH" "${@:2}" \
    > "$1" 2>&1 || GITENV_MUTE_RC=$?
}
if [ -z "${SDD_MUTANT:-}" ]; then
  mkdir -p "$WORK/gitenv-mute"
  printf '#!/usr/bin/env bash\n[ "$*" != "rev-parse --local-env-vars" ] || exit 0\nexec %q "$@"\n' "$(command -v git)" \
    > "$WORK/gitenv-mute/git"
  chmod +x "$WORK/gitenv-mute/git"
  GITENV="$WORK/gitenv"
  rm -rf "$GITENV"; cp -r "$FAILFAST" "$GITENV"
  [ -f "$GITENV/tests/$GITENV_STUB" ] \
    || broken "gitenv probe: tests/$GITENV_STUB is gone — no step of the suite carries the fixture stub"
  printf '%s\n' '#!/usr/bin/env bash' \
    'echo "${0##*/}" >> "$FAILFAST_LOG"' \
    'box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-gitenv-fixture-XXXXXX")" || exit 1' \
    '( cd "$box" && git init -q . && git config user.email fixture@example.com && git config user.name Fixture \' \
    '    && printf "f\n" > f && git add f && git -c commit.gpgsign=false commit -qm fixture && git tag fixture ) >/dev/null 2>&1' \
    'git --git-dir="$box/.git" rev-parse -q --verify refs/tags/fixture >/dev/null 2>&1 && echo fixture-tagged >> "$FAILFAST_LOG"' \
    'rm -rf "$box"' > "$GITENV/tests/$GITENV_STUB"
  chmod +x "$GITENV/tests/$GITENV_STUB"

  gitenv_bait "$WORK/bait-armed"; GITENV_BEFORE="$(gitenv_print "$WORK/bait-armed")"
  : > "$WORK/gitenv-armed.log"
  gitenv_poisoned "$WORK/bait-armed" env FAILFAST_LOG="$WORK/gitenv-armed.log" \
    "$GITENV/tests/$GITENV_STUB" >/dev/null 2>&1 || true
  [ "$(gitenv_print "$WORK/bait-armed")" != "$GITENV_BEFORE" ] \
    || broken "gitenv probe: the fixture stub run ALONE left the bait intact — the poison is not armed, so an intact bait below would prove nothing"

  gitenv_bait "$WORK/bait-suite"; GITENV_BEFORE="$(gitenv_print "$WORK/bait-suite")"
  : > "$WORK/gitenv-suite.log"
  gitenv_poisoned "$WORK/bait-suite" env FAILFAST_LOG="$WORK/gitenv-suite.log" FAILFAST_RED= \
    "$GITENV/tests/run-all.sh" > "$WORK/gitenv-suite.out" 2>&1 || true
  GITENV_AFTER="$(gitenv_print "$WORK/bait-suite")"
  gitenv_mute "$WORK/gitenv-mute-suite.out" "$GITENV/tests/run-all.sh" --list
  if [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] && grep -qxF fixture-tagged "$WORK/gitenv-suite.log" \
     && [ "$GITENV_MUTE_RC" = 1 ] && grep -qF 'named no GIT_DIR' "$WORK/gitenv-mute-suite.out" \
     && ! grep -qxF 'template contract' "$WORK/gitenv-mute-suite.out"; then
    pass 'surface: the suite clears the repository a git-driven caller hands it'
  else
    fail 'surface: the suite clears the repository a git-driven caller hands it' \
         "the bait's config, HEAD, refs and index unchanged, the fixture stub's tag in its own repo, and a git naming no GIT_DIR refused (rc 1) before any step" \
         "bait $( [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] && echo intact || echo MOVED ), stub log: $(tr '\n' ' ' < "$WORK/gitenv-suite.log"), mute git: rc $GITENV_MUTE_RC"
  fi

  gitenv_bait "$WORK/bait-catalogue"; GITENV_BEFORE="$(gitenv_print "$WORK/bait-catalogue")"
  GITENV_RC=0
  gitenv_poisoned "$WORK/bait-catalogue" "$ROOT/tests/check-mutation.sh" --only NO_SUCH_SLUG_GITENV \
    > "$WORK/gitenv-catalogue.out" 2>&1 || GITENV_RC=$?
  GITENV_AFTER="$(gitenv_print "$WORK/bait-catalogue")"
  gitenv_mute "$WORK/gitenv-mute-catalogue.out" "$ROOT/tests/check-mutation.sh" --only NO_SUCH_SLUG_GITENV
  if [ "$GITENV_RC" = 2 ] && [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] \
     && grep -q '^  ok    touched: ' "$WORK/gitenv-catalogue.out" \
     && grep -qF "'NO_SUCH_SLUG_GITENV' is not a mutant of CATALOG" "$WORK/gitenv-catalogue.out" \
     && [ "$GITENV_MUTE_RC" = 1 ] && grep -qF 'named no GIT_DIR' "$WORK/gitenv-mute-catalogue.out" \
     && ! grep -q '^  ok    ' "$WORK/gitenv-mute-catalogue.out"; then
    pass 'surface: the catalogue clears the repository a git-driven caller hands it'
  else
    fail 'surface: the catalogue clears the repository a git-driven caller hands it' \
         "rc 2 refusing the unknown slug after its selftests ran, the bait's config, HEAD, refs and index unchanged, and a git naming no GIT_DIR refused (rc 1) before any selftest" \
         "rc $GITENV_RC, bait $( [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] && echo intact || echo MOVED ), selftest line: $(grep -c '^  ok    touched: ' "$WORK/gitenv-catalogue.out" || true), mute git: rc $GITENV_MUTE_RC"
  fi

  gitenv_bait "$WORK/bait-alone"; GITENV_BEFORE="$(gitenv_print "$WORK/bait-alone")"
  GITENV_RC=0
  gitenv_poisoned "$WORK/bait-alone" "$ROOT/tests/check-hat.sh" > "$WORK/gitenv-alone.out" 2>&1 || GITENV_RC=$?
  GITENV_AFTER="$(gitenv_print "$WORK/bait-alone")"
  if [ "$GITENV_RC" = 0 ] && [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] \
     && grep -q '^  ok    [0-9]* hat(s) declare their boundary' "$WORK/gitenv-alone.out"; then
    pass 'surface: a sensor run alone clears the repository a git-driven caller hands it'
  else
    fail 'surface: a sensor run alone clears the repository a git-driven caller hands it' \
         "tests/check-hat.sh green on its own, and the bait's config, HEAD, refs and index unchanged" \
         "rc $GITENV_RC, bait $( [ "$GITENV_AFTER" = "$GITENV_BEFORE" ] && echo intact || echo MOVED )"
  fi

  # The census's negative control first, over a world of known answers and NOT a copy of tests/ —
  # a copy would only work while the real tree is clean, and on a tree with no source line at all
  # the control itself would break before the assertion could name anyone. Seven sensors and a
  # suite: sourced then git, git only in a comment above the source, sourced with no git at all,
  # git BEFORE the source, git with no source, git run by PATH before the source, git run through
  # the variable GIT before the source, and — before the source — a line that only names GIT_DIR,
  # a `.git` directory and a `/git-core` path. The census must name exactly the four that run git
  # too early or never source it; the last file is built so that each loosening of the census
  # (the variable widened to GIT_DIR, the path without its `/`, the path without its right-hand
  # class) names it.
  GITENV_CW="$WORK/gitenv-census"; mkdir -p "$GITENV_CW"
  printf '%s\n' '#!/usr/bin/env bash' '# git is only named here' 'set -uo pipefail' "$GITENV_SOURCE" 'git status' > "$GITENV_CW/run-all.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' "$GITENV_SOURCE" 'out="$(git -C "$box" log)"' > "$GITENV_CW/check-good.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' "$GITENV_SOURCE" 'echo nothing' > "$GITENV_CW/check-nogit.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' '( cd "$box" && git init -q )' "$GITENV_SOURCE" > "$GITENV_CW/check-late.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' 'git init -q "$box"' > "$GITENV_CW/check-none.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' '/usr/bin/git init -q "$box"' "$GITENV_SOURCE" > "$GITENV_CW/check-abspath.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' '"$GIT" init -q "$box"' "$GITENV_SOURCE" > "$GITENV_CW/check-var.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' '"${GIT:-git}" init -q "$box"' "$GITENV_SOURCE" > "$GITENV_CW/check-default.sh"
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' '[ -z "${GIT_DIR:-}" ] || echo "$GIT_DIR" "$b/.git" /usr/lib/git-core/x' "$GITENV_SOURCE" > "$GITENV_CW/check-gitdir.sh"
  gitenv_census "$GITENV_CW"
  [ "$GITENV_MISSING" = 'check-abspath.sh check-default.sh check-late.sh check-none.sh check-var.sh' ] && [ "$GITENV_SEEN" = 9 ] \
    || broken "gitenv census: a world with check-abspath.sh (/usr/bin/git before the source), check-default.sh (\${GIT:-git} before the source), check-late.sh (git before the source), check-none.sh (no source) and check-var.sh (\$GIT before the source) — and check-gitdir.sh, which names GIT_DIR, .git and /git-core but runs no git — was read as '$GITENV_MISSING' over $GITENV_SEEN file(s) — the census measures nothing"
  pass 'surface: the gitenv census names a git run by path or by variable before the source'
  gitenv_census "$ROOT/tests"
  [ "$GITENV_SEEN" -ge "$GITENV_FLOOR" ] \
    || broken "gitenv census: $GITENV_SEEN entry point(s) read, the floor is $GITENV_FLOOR — the glob stopped reading the suite"
  if [ -z "$GITENV_MISSING" ]; then
    pass 'surface: every sensor sources tests/isolate-git.sh before its first git'
  else
    fail 'surface: every sensor sources tests/isolate-git.sh before its first git' \
         "run-all.sh and every tests/check-*.sh carry $GITENV_SOURCE above their first git line" \
         "missing or too late in: $GITENV_MISSING"
  fi
fi

# Inside a mutant a deadline is NOT a kill. The catalogue scores every rc it does not know as
# "caught", so a step that merely ran out of time — a loaded machine, a lock held by someone else —
# would be a point the sabotage never earned: the score would rise by the machine's slowness. So
# under SDD_MUTANT run() stops at the timed-out step with rc 124, its own number, and the catalogue
# reads 124 as INCONCLUSIVE (rc_verdict below). DIFFERENTIAL — the same SLOW world twice in mutant
# mode: the slow step alone answers 124 and stops there; a sensor that exits 124 on its own, well
# inside its deadline (EARLY_124_FILE keeps its real one),
# is a red step like any other and answers 1. Reading the rc alone gives 124
# to both.
timeout_mutant_run() { # timeout_mutant_run <slow sensor or empty> <sensor exiting 124 at once or empty> — PUBLISHES TIMEOUT_RC / TIMEOUT_STEPS / TIMEOUT_OUT
  local log="$WORK/slow-mutant.log"
  : > "$log"; TIMEOUT_RC=0; TIMEOUT_OUT="$log.out"
  env -u SDD_TPL_SELFTEST_CHILD -u SDD_MUTANT_FIRST SDD_MUTANT=1 FAILFAST_LOG="$log" FAILFAST_RED= FAILFAST_SLOW="$1" FAILFAST_124="$2" \
    "$WORK/slow/tests/run-all.sh" > "$TIMEOUT_OUT" 2>&1 || TIMEOUT_RC=$?
  TIMEOUT_STEPS="$(cat "$log")"
}
timeout_mutant_run "$TIMEOUT_STEP_FILE" ""
MUT_SLOW_RC="$TIMEOUT_RC"; MUT_SLOW_STEPS="$TIMEOUT_STEPS"; MUT_SLOW_OUT="$(cat "$TIMEOUT_OUT")"
timeout_mutant_run "" "$EARLY_124_FILE"
if [ "$MUT_SLOW_RC" = 124 ] && grep -qF "  ✗ $TIMEOUT_STEP_NAME timed out after 1 s" <<< "$MUT_SLOW_OUT" \
   && [ "$(tail -n 1 <<< "$MUT_SLOW_STEPS")" = "$TIMEOUT_STEP_FILE" ] \
   && [ "$TIMEOUT_RC" = 1 ] && ! grep -qF 'timed out after' "$TIMEOUT_OUT" \
   && [ "$(tail -n 1 <<< "$TIMEOUT_STEPS")" = "$EARLY_124_FILE" ] \
   && [ "$(timeout_counts "$MUT_SLOW_STEPS" "$MUT_SLOW_OUT" "$TIMEOUT_STEP_FILE")" = '1 0' ] \
   && [ "$(timeout_counts "$TIMEOUT_STEPS" "$(cat "$TIMEOUT_OUT")" "$EARLY_124_FILE")" = '1 0' ]; then
  RETRY_MUTANT=0
  pass 'surface: inside a mutant a timeout is not a kill'
else
  RETRY_MUTANT=1
  fail 'surface: inside a mutant a timeout is not a kill' \
       "slow step: rc 124, its timeout line, and the suite stopped there; a sensor's own 124: rc 1, no timeout line" \
       "slow: rc $MUT_SLOW_RC, steps: $(tr '\n' ' ' <<< "$MUT_SLOW_STEPS"); own 124: rc $TIMEOUT_RC, steps: $(tr '\n' ' ' <<< "$TIMEOUT_STEPS")"
fi

if [ -z "${SDD_MUTANT:-}" ]; then
  RETRY_DESC='surface: only a real timeout retries once outside mutants and skips reuse'
  if [ "$RETRY_SERIAL $RETRY_REUSE $RETRY_MUTANT" = '0 0 0' ]; then
    pass "$RETRY_DESC"
  else
    fail "$RETRY_DESC" 'serial, reuse and mutant checks all green' "$RETRY_SERIAL $RETRY_REUSE $RETRY_MUTANT"
  fi

  # A half-second exit across a wall-clock second used to look like a full second to SECONDS.
  # Run the real suite CLI and accept only samples that cross the boundary before the deadline.
  boundary="$WORK/early-boundary"
  cp -r "$WORK/slow" "$boundary" || broken 'cannot copy the deadline fixture'
  cat > "$boundary/tests/$TIMEOUT_STEP_FILE" <<'SENSOR'
#!/usr/bin/env bash
started=$EPOCHREALTIME
fraction=${started#*.}
printf 'boundary attempt\n'
if (( 10#$fraction >= 650000 && 10#$fraction < 900000 )); then
  sleep 0.5
  ended=$EPOCHREALTIME
  if [[ "${ended%.*}" != "${started%.*}" ]] &&
     (( 10#${ended/./} - 10#${started/./} < 800000 )); then
    printf 'boundary crossed before deadline\n'
  fi
fi
exit 124
SENSOR
  boundary_failed=0
  for mode in serial parallel mutant; do
    options=(SDD_TEST_JOBS=1)
    case "$mode" in
      parallel) options=(SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$boundary/slots") ;;
      mutant) options+=(SDD_MUTANT=1) ;;
    esac
    boundary_out="$boundary/$mode.out"
    for ((sample=0; sample<20; sample++)); do
      # Sweep launch phases because each dispatch mode reaches the sensor at a different offset.
      phase=$((sample % 10))
      phase_deadline=$((SECONDS + 2))
      while [[ "${EPOCHREALTIME#*.}" != "$phase"* ]] && [ "$SECONDS" -lt "$phase_deadline" ]; do
        sleep 0.015
      done
      boundary_rc=0
      env -u SDD_TPL_SELFTEST_CHILD -u SDD_MUTANT -u SDD_MUTANT_FIRST \
        "${options[@]}" "$boundary/tests/run-all.sh" > "$boundary_out" 2>&1 || boundary_rc=$?
      if grep -qFx 'boundary crossed before deadline' "$boundary_out"; then break; fi
    done
    boundary_attempts=$(grep -cxF 'boundary attempt' "$boundary_out" || true)
    printf '  own 124 %s: rc %s, %s attempt(s)\n' "$mode" "$boundary_rc" "$boundary_attempts"
    if [ "$boundary_rc $boundary_attempts" != '1 1' ] ||
       ! grep -qFx 'boundary crossed before deadline' "$boundary_out" ||
       ! grep -qF '✗ failed' "$boundary_out" ||
       grep -Eq 'retrying|timed out|inconclusive' "$boundary_out"; then
      boundary_failed=1
      cat "$boundary_out"
    fi
  done
  BOUNDARY_DESC='surface: a sensor exiting 124 before its deadline never retries'
  if [ "$boundary_failed" = 0 ]; then
    pass "$BOUNDARY_DESC"
  else
    fail "$BOUNDARY_DESC" 'one ordinary failure across the second boundary in each dispatch mode' 'see CLI logs above'
  fi
fi

# The other half lives in the catalogue: rc_verdict classifies a mutant's suite rc, and it is
# SOURCED from check-mutation.sh, never copied — the same guard as killer_of above, since an
# unterminated range would source the rest of the catalogue. DIFFERENTIAL over the rcs that matter:
# 124 inconclusive, 1 caught, 0 survived. A verdict that read 124 as caught passes the last two.
RC_VERDICT_SRC="$(sed -n '/^rc_verdict() {/,/^}$/p' "$ROOT/tests/check-mutation.sh")"
{ [ "$(tail -n 1 <<< "$RC_VERDICT_SRC")" = '}' ] && [ "$(grep -c . <<< "$RC_VERDICT_SRC")" -le 8 ]; } \
  || broken "verdict probe: tests/check-mutation.sh has no short rc_verdict() { … } to classify a mutant's rc"
eval "$RC_VERDICT_SRC"
RCV="$(rc_verdict 124) $(rc_verdict 1) $(rc_verdict 0)"
if [ "$RCV" = 'timed-out caught survived' ]; then
  pass "surface: the catalogue reads a timed-out mutant as inconclusive, never caught"
else
  fail "surface: the catalogue reads a timed-out mutant as inconclusive, never caught" \
       "rc_verdict 124 / 1 / 0 → 'timed-out caught survived'" "'$RCV'"
fi

# ---------------------------------------------------------------------------
# surface: inside a mutant every sensor stops at its FIRST red assertion
#
# The catalogue reads the suite's rc and nothing else, and a sensor that called fail() once has
# already decided that rc: everything it runs after is paid and read by no one. Measured on 24
# mutants of 8f2f2a9 (2026-09-25): the first FAIL lands, on the median, halfway through the killing
# sensor — 1328.7 s of sensor against 624.4 s up to the first FAIL. So each sensor that runs inside
# a mutant ends at its first fail() when SDD_MUTANT is set, AFTER printing it: the mutant's log still
# names what killed it, and killer_of reads the step off that log.
#
# A CENSUS, not a sample. The population is read off the suite itself — every step
# `SDD_MUTANT=1 run-all.sh --list` prints, joined to the tests/check-*.sh its `run` line executes —
# and every one of those files that defines a bash `fail() {` or a Python `def check(` is measured.
# Each definition is sourced (the killer_of guard: one short, closed block, or SENSOR-BROKEN) and
# called three times: under SDD_MUTANT=1 it must exit 1 with the FAIL already printed; with the
# variable unset, and set to the empty string, it must return with its counter up by one. A new
# sensor that runs inside mutants and forgets the clause turns this red, because the census walks
# the suite instead of a table somebody has to remember to extend.
# Outside the census, declared in CENSUS_EXEMPT below: check-entrypoint.sh and check-templates.sh run
# inside mutants with no single failure primitive (1 and 0 kills in the map of 2026-09-25, ~0.5 s
# each). Not measured here, and said: a fail() called inside a subshell would stop only the subshell — no such call
# exists today, and one would already lose its `fails` count; the census cannot see call sites.
# CENSUS_FLOOR is the nine of 2026-09-25 (autonomy, gates, kaizen, preflight, health, adr, hat,
# dry-run, coordination): the list or the join to tests/ that stops reading the suite fails loudly.
# ---------------------------------------------------------------------------
CENSUS_FLOOR=9
# The two declarations the walk needs, in code and not only in prose: the mutant steps that run no
# tests/check-*.sh, and the sensors that run inside mutants with no single failure primitive. A
# step or a sensor in neither list and with no primitive the census knows is SENSOR-BROKEN, never
# skipped — the promise above is kept by refusing what the walk cannot classify.
CENSUS_NOT_SENSORS=$'runner syntax (bash -n)\ncoordination helper syntax'
CENSUS_EXEMPT=$'check-entrypoint.sh\ncheck-templates.sh\ncheck-codex-runner.sh'
# census_join and census_file_of live in check-mutation.sh since issue 192 — its --touched mode joins
# a killer step to its sensor file by the same title the census reads — and are SOURCED from there,
# never copied: the killer_of guard, one short closed block or SENSOR-BROKEN, since an unterminated
# range would source the rest of the catalogue.
CENSUS_SRC="$(sed -n '/^census_join() {/,/^}$/p; /^census_file_of() {/,/^}$/p' "$ROOT/tests/check-mutation.sh")"
{ [ "$(tail -n 1 <<< "$CENSUS_SRC")" = '}' ] && [ "$(grep -c . <<< "$CENSUS_SRC")" -le 10 ]; } \
  || broken "census probe: tests/check-mutation.sh has no short census_join() and census_file_of() to join the suite with"
eval "$CENSUS_SRC"
declare -F census_join census_file_of >/dev/null \
  || broken "census probe: sourcing tests/check-mutation.sh defined no census_join or census_file_of"
census_kind_of() { # census_kind_of <step> <joined run-all> <tests dir> — skip | exempt <f> | bash <f> | py <f> | unknown <why>
  local f
  if grep -qxF -- "$1" <<< "$CENSUS_NOT_SENSORS"; then echo skip; return; fi
  f="$(census_file_of "$1" "$2")"
  if [ -z "$f" ]; then echo "unknown step '$1' joins to no tests/check-*.sh and is not declared a non-sensor"
  elif grep -q '^fail() {' "$3/$f"; then echo "bash $f"
  elif grep -q '^def check(' "$3/$f"; then echo "py $f"
  elif grep -qxF -- "$f" <<< "$CENSUS_EXEMPT"; then echo "exempt $f"
  else echo "unknown $f defines neither 'fail() {' nor 'def check(' and is not declared exempt"; fi
}
census_src() { # census_src <file> <bash|py> — the definition, printed only when short and closed
  local src n
  if [ "$2" = bash ]; then
    src="$(awk '/^fail\(\) \{/ { p = 1 } p { print; if ($0 ~ /\}[[:space:]]*$/) exit }' "$1")"
    n="$(grep -c . <<< "$src")"
    [ -n "$src" ] && [ "$n" -le 8 ] && [ "${src: -1}" = '}' ] || return 1
    # "Closed" is the parser's word, not the last character's: a line like `local m=${1}` ends
    # in `}` too, and the awk above would stop there.
    bash -n <<< "$src" 2>/dev/null || return 1
  else
    src="$(awk '/^def check\(/ { p = 1 } p { if ($0 ~ /^[[:space:]]*$/) exit; print }' "$1")"
    n="$(grep -c . <<< "$src")"
    [ -n "$src" ] && [ "$n" -le 16 ] || return 1
  fi
  printf '%s\n' "$src"
}
census_call() { # census_call <bash|py> <definition> <SDD_MUTANT value | UNSET> — "rc=<n> said=<n> back=<n>"
  local out rc=0 prog
  if [ "$1" = bash ]; then
    # PROBES is read by check-adr.sh's fail(), which the eval below defines. THIS file's fail() is
    # unset first and a failed eval is loud: otherwise the probe calls the outer fail(), which
    # carries the clause, and certifies a sensor that has none.
    # shellcheck disable=SC2034
    out="$( { fails=0; PROBES=0
               unset -f fail
               eval "$2" || { printf 'EVAL-BROKEN\n'; exit 97; }
               if [ "$3" = UNSET ]; then unset SDD_MUTANT; else export SDD_MUTANT="$3"; fi
               fail 'census probe' x y
               printf 'back=%s\n' "$fails"; } 2>&1 )" || rc=$?
  else
    prog="$(printf 'import os, sys\npassed = failed = 0\n%s\ncheck("census probe", False, "x")\nprint("back=%%d" %% failed)\n' "$2")"
    if [ "$3" = UNSET ]; then out="$(env -u SDD_MUTANT python3 -c "$prog" 2>&1)" || rc=$?
    else out="$(SDD_MUTANT="$3" python3 -c "$prog" 2>&1)" || rc=$?; fi
  fi
  printf 'rc=%s said=%s back=%s\n' "$rc" "$(grep -c 'FAIL  census probe' <<< "$out" || true)" \
         "$(grep -c '^back=1$' <<< "$out" || true)"
}
# The census measures itself first, on worlds whose answer is known (the negative control of
# CLAUDE.md). Each probe names the fail-open it closes: found by the final review of this branch,
# reproduced, and red here before the fix.
census_box="$WORK/census"
mkdir -p "$census_box"
# 1. A clause-less fail() reads as clause-less: census_call measures the definition it was handed.
census_noclause=$'fail() { printf \'  FAIL  %s\\n\' "$1" >&2\n         fails=$((fails + 1)); }'
[ "$(census_call bash "$census_noclause" 1)" = 'rc=0 said=1 back=1' ] \
  || broken "census: a fail() with no clause did not read as one — census_call measures something else"
# 2. A definition that does not parse never borrows THIS file's fail(), which carries the clause:
#    the eval failed, the group went on, and the outer fail() certified a sensor with no clause.
[ "$(census_call bash 'fail() { local m=${1}' 1)" != 'rc=1 said=1 back=0' ] \
  || broken "census: a definition that does not parse was certified — census_call fell back to this file's own fail()"
# 3. census_src refuses a fail() cut at an inner `}` (the line `local m=${1}` ends in one) instead
#    of handing out the first line as if it were the whole, closed definition.
printf 'fail() { local m=${1}\n  printf "  FAIL  %%s\\n" "$m" >&2\n  fails=$((fails + 1)); }\n' > "$census_box/check-cut.sh"
if census_src "$census_box/check-cut.sh" bash >/dev/null; then
  broken "census: census_src handed out a fail() cut at an inner } — it must refuse what does not parse"
fi
# 4. A `run` line wrapped with \ is joined to its file: the house style for a long title, and a
#    tenth sensor written that way was listed by --list and silently dropped by a one-line grep.
printf 'run "a wrapped step" \\\n  "$ROOT/tests/check-wrapped.sh"\nrun "one line" "$ROOT/tests/check-oneline.sh"\n' \
  > "$census_box/run-all.sh"
printf 'fail() { :; }\n' > "$census_box/check-wrapped.sh"
: > "$census_box/check-oneline.sh"
census_fixture="$(census_join "$census_box/run-all.sh")"
[ "$(census_file_of 'a wrapped step' "$census_fixture")" = check-wrapped.sh ] \
  || broken "census: a run line wrapped with \\ was not joined to its file"
# 5. The walk is exhaustive: a step it cannot join, and a joined file with no primitive that is
#    not declared exempt, are unknown — never skipped in silence. A declared non-sensor is skipped.
case "$(census_kind_of 'a step nobody declared' "$census_fixture" "$census_box")" in
  unknown\ *) : ;; *) broken "census: a listed step joined to no file was skipped instead of refused" ;; esac
case "$(census_kind_of 'one line' "$census_fixture" "$census_box")" in
  unknown\ *) : ;; *) broken "census: a sensor with no failure primitive, not declared exempt, was skipped" ;; esac
[ "$(census_kind_of 'a wrapped step' "$census_fixture" "$census_box")" = 'bash check-wrapped.sh' ] \
  || broken "census: a wrapped step with a fail() was not classified as bash"
[ "$(census_kind_of 'runner syntax (bash -n)' "$census_fixture" "$census_box")" = skip ] \
  || broken "census: a declared non-sensor step was not skipped"

CENSUS_RUNALL="$(census_join "$ROOT/tests/run-all.sh")"
CENSUS_STEPS="$(SDD_MUTANT=1 "$ROOT/tests/run-all.sh" --list 2>/dev/null || true)"
census_n=0
while IFS= read -r census_step; do
  [ -n "$census_step" ] || continue
  census_class="$(census_kind_of "$census_step" "$CENSUS_RUNALL" "$ROOT/tests")"
  case "$census_class" in
    skip|exempt\ *) continue ;;
    unknown\ *) broken "census: ${census_class#unknown }" ;;
  esac
  census_kind="${census_class%% *}"; census_f="${census_class#* }"
  census_def="$(census_src "$ROOT/tests/$census_f" "$census_kind")" \
    || broken "census: $census_f defines its failure primitive, but not as one short closed block — refusing to source it"
  census_n=$((census_n + 1))
  census_in="$(census_call "$census_kind" "$census_def" 1)"
  census_out="$(census_call "$census_kind" "$census_def" UNSET)"
  census_empty="$(census_call "$census_kind" "$census_def" '')"
  if [ "$census_in" = 'rc=1 said=1 back=0' ] && [ "$census_out" = 'rc=0 said=1 back=1' ] \
     && [ "$census_empty" = 'rc=0 said=1 back=1' ]; then
    pass "surface: $census_f stops at its first FAIL inside a mutant, and only there"
  else
    fail "surface: $census_f stops at its first FAIL inside a mutant, and only there" \
         "SDD_MUTANT=1: rc=1 said=1 back=0 · unset and empty: rc=0 said=1 back=1" \
         "SDD_MUTANT=1: $census_in · unset: $census_out · empty: $census_empty"
  fi
done <<< "$CENSUS_STEPS"
[ "$census_n" -ge "$CENSUS_FLOOR" ] \
  || broken "census: $census_n sensor(s) with a failure primitive among the mutant steps, the floor is $CENSUS_FLOOR — the list or the join to tests/ stopped reading the suite"
# A sensor that calls its own failure primitive on purpose runs that call outside the mutant.
# The hat selftest runs its own --check as a child and demands the output NAME the broken rule: that
# child measures the report a human reads, so it runs outside the mutant, where fail() never stops.
if grep -qF 'out="$(env -u SDD_MUTANT "$ROOT/tests/check-hat.sh" --check' "$ROOT/tests/check-hat.sh"; then
  pass 'surface: the hat selftest measures its report outside a mutant'
else
  fail 'surface: the hat selftest measures its report outside a mutant' \
       'the selftest child of tests/check-hat.sh runs under env -u SDD_MUTANT' \
       'the child inherits SDD_MUTANT, and a probe whose rule is named second would read red'
fi
# The same rule, second instance: check-coordination.sh opens with a negative control that calls a
# red check() on purpose and needs it to RETURN, so it can read the accounting. Inside a mutant that
# call ends the sensor with its stdout redirected — rc 1 and not one FAIL line. Measured on this
# branch before the fix: `SDD_MUTANT=1 run-all.sh` red at "one checkout has one execution owner".
if grep -qF 'mutant = os.environ.pop("SDD_MUTANT", None)' "$ROOT/tests/check-coordination.sh"; then
  pass 'surface: the coordination negative control runs outside a mutant'
else
  fail 'surface: the coordination negative control runs outside a mutant' \
       'the negative control of tests/check-coordination.sh pops SDD_MUTANT around its red check()' \
       'the control inherits SDD_MUTANT, and the sensor exits 1 on the intact kit with nothing printed'
fi

# ---------------------------------------------------------------------------
# surface: `--list` prints STEPS ONLY, and a TEST_CMD carrying it is refused
#
# Two ends of ONE hole, which is why they share a sentence: `--list` exits 0 having executed
# nothing — that is the mode's contract and it is correct — and its output is indistinguishable
# from a suite that passed. A dozen plausible lines, rc 0, no run.
#
#   (a) THE LIST ITSELF leaked a line that is not a step. On a machine with no shellcheck,
#       run-all.sh printed `  (linter absent — skipped)` onto the LIST, in the middle of the step
#       names. Every consumer counting steps counted it, SURFACE_FLOOR above included — so the
#       anti-vacuity floor could be reached by a notice instead of by a step.
#   (b) `TEST_CMD="tests/run-all.sh --list"` in .sdd/config.sh makes gate_EXEC, gate_QA and
#       gate_REVIEW pass INSTANTLY, in every mission, with a log nobody would look at twice.
#       Nothing in the kit said a word. `sdd health` is where it gets said, because health is the
#       command whose whole job is asking whether the kit still measures what it claims to.
#
# (a) is measured over a world where the linter is genuinely out of reach, and the world is BUILT
# rather than found: `if command -v shellcheck` is degraded to `if false`, which is exactly what a
# machine without the tool executes. Poisoning $PATH was written first and thrown away — on this
# distribution shellcheck and the whole GNU userland share /usr/bin, so removing the directory
# that holds one removes grep, sed and comm from the sub-process too, and the probe would then be
# measuring a suite that cannot run rather than a suite with no linter.
# surface_degrade() carries the armed proof (a sed that changed nothing is loud), and the second
# leg is asserted here: the degraded list really lost the lint step, so the else branch really ran.
#
# (b) is DIFFERENTIAL, the shape no fixture regime satisfies by accident: the same kit, the same
# stub suite, two configs differing in one flag, and the two outputs compared against each other.
# The floor underneath it is that the clean world still reaches `kit healthy` — without it, a
# check that refused EVERY TEST_CMD would satisfy the refusing half while distinguishing nothing.
# ---------------------------------------------------------------------------
SURFACE_LIST_DESC='surface: --list prints steps only, and a TEST_CMD carrying it is refused'
# Cross-file contract, the same shape as SURFACE_MUTATION_STEP: run-all.sh names the step, this
# file reads the name. Reword either alone and the second leg of the armed proof goes red.
SURFACE_LINT_STEP='^lint: '

# 0 = every listed line is a STEP. `run()` lists with `printf '%s\n' "$1"`, so a step is a
# non-blank line with no leading whitespace, and nothing that goes through run() can be anything
# else. Anything the list carries that does not fit came from a printf that is not run()'s.
surface_steps_only() {
  ! grep -qE '^([[:space:]]|$)' <<< "$SURFACE_PLAIN"
}

surface_degrade 's@^  if command -v shellcheck >/dev/null 2>&1; then$@  if false; then  # the machine has no linter@' 'a machine with no linter'
grep -qE "$SURFACE_LINT_STEP" <<< "$SURFACE_PLAIN" \
  && broken "the no-linter world still lists the lint step — the branch this rule is about was never entered, so any verdict over it is a verdict about nothing"
SURFACE_NOT_STEP="$(grep -nE '^([[:space:]]|$)' <<< "$SURFACE_PLAIN" | tr '\n' ' ')"

# (b) — the differential, both worlds off the same green fixture.
green_world
set_test_cmd "$STUB_TEST_CMD"
health_run
OUT_TC_OK="$HEALTH_OUT"; RC_TC_OK="$HEALTH_RC"

green_world
set_test_cmd "$STUB_TEST_CMD --list"
health_run
OUT_TC_LIST="$HEALTH_OUT"; RC_TC_LIST="$HEALTH_RC"

green_world

if surface_steps_only \
   && [ "$RC_TC_OK" -eq 0 ] && grep -qF 'kit healthy' <<< "$OUT_TC_OK" \
   && ! grep -qF 'TEST_CMD carries --list' <<< "$OUT_TC_OK" \
   && [ "$RC_TC_LIST" -ne 0 ] \
   && grep -qF 'TEST_CMD carries --list' <<< "$OUT_TC_LIST" \
   && grep -qF "$VERDICT" <<< "$OUT_TC_LIST"; then
  pass "$SURFACE_LIST_DESC"
else
  fail "$SURFACE_LIST_DESC" \
       "the no-linter --list lists only steps; TEST_CMD='$STUB_TEST_CMD' reaches 'kit healthy' saying nothing of --list, and TEST_CMD='$STUB_TEST_CMD --list' fails naming it, with '$VERDICT' still printed" \
       "non-step line(s) in the no-linter list: ${SURFACE_NOT_STEP:-none} // clean: rc $RC_TC_OK $(digest "$OUT_TC_OK") // --list: rc $RC_TC_LIST $(digest "$OUT_TC_LIST")"
fi

# The spellings the space-only `case` let through (issue 118): a TAB before `--list`, and a quoted
# `"--list"`. run_check_cmd EVALS the value, so both reach the suite as a bare `--list`. Each world
# differs from the green one in the TEST_CMD alone, and each must fail naming the flag.
LIST_SPELL_DESC="health refuses a TAB or a quoted --list in the kit's TEST_CMD"
green_world
set_test_cmd "$STUB_TEST_CMD"$'\t'"--list"
health_run
OUT_TC_TAB="$HEALTH_OUT"; RC_TC_TAB="$HEALTH_RC"
green_world
set_test_cmd "$STUB_TEST_CMD \\\"--list\\\""
health_run
OUT_TC_QUOTE="$HEALTH_OUT"; RC_TC_QUOTE="$HEALTH_RC"
# The negative control, differential with the TAB world above: the same TAB, before a flag that
# merely STARTS with --list. Without it, a fix that refused any TAB-separated TEST_CMD would pass
# both assertions. Check 2b must reach its ok line and say nothing of --list.
green_world
set_test_cmd "$STUB_TEST_CMD"$'\t'"--listen-port"
health_run
OUT_TC_NEAR="$HEALTH_OUT"
green_world
if [ "$RC_TC_TAB" -ne 0 ] && grep -qF 'TEST_CMD carries --list' <<< "$OUT_TC_TAB" \
   && [ "$RC_TC_QUOTE" -ne 0 ] && grep -qF 'TEST_CMD carries --list' <<< "$OUT_TC_QUOTE" \
   && grep -qF 'TEST_CMD runs the suite (' <<< "$OUT_TC_NEAR" \
   && ! grep -qF 'TEST_CMD carries --list' <<< "$OUT_TC_NEAR"; then
  pass "$LIST_SPELL_DESC"
else
  fail "$LIST_SPELL_DESC" "both worlds fail naming 'TEST_CMD carries --list', and a TAB before --listen-port reaches 2b's ok" \
       "TAB: rc $RC_TC_TAB $(digest "$OUT_TC_TAB") // quoted: rc $RC_TC_QUOTE $(digest "$OUT_TC_QUOTE") // --listen-port: $(digest "$OUT_TC_NEAR")"
fi

# ---------------------------------------------------------------------------
# A kit config that does not parse is SAID, never read as a missing key (issue 116)
#
# Check 2b used to source the config with `>/dev/null 2>&1`, so an unclosed quote arrived EMPTY
# and the operator was told "declares no TEST_CMD" about a file that declares it on line 1 — the
# one diagnosis that sends them looking for the wrong defect. The world differs from the green one
# in a single missing quote, and the assertion demands the parse message AND the absence of the
# missing-key one: a check that printed both would still be lying in half its output.
# ---------------------------------------------------------------------------
PARSE_DESC='a kit config that does not parse is reported as not parsing, never as a missing TEST_CMD'
green_world
printf 'TEST_CMD="%s\n' "$STUB_TEST_CMD" > "$FIX/.sdd/config.sh"
health_run
OUT_PARSE="$HEALTH_OUT"; RC_PARSE="$HEALTH_RC"
green_world
if [ "$RC_PARSE" -ne 0 ] \
   && grep -qF 'does not parse' <<< "$OUT_PARSE" \
   && ! grep -qF 'declares no TEST_CMD' <<< "$OUT_PARSE"; then
  pass "$PARSE_DESC"
else
  fail "$PARSE_DESC" \
       "rc != 0, 'does not parse' in the output and no 'declares no TEST_CMD'" \
       "rc $RC_PARSE $(digest "$OUT_PARSE")"
fi

# ---------------------------------------------------------------------------
# guard: no capture in the `sdd health` region may abort the run
#
# The rule the four `abort:` assertions above cannot carry, and the reason it is written as a
# RULE and not as a fifth, sixth and seventh probe. `bin/sdd` runs under `set -euo pipefail`, so
# `x="$(cmd)"` kills the process AT THE ASSIGNMENT the moment `cmd` reports non-zero — and for
# `grep`, `find` and a `pipefail` pipeline, "non-zero" is simply "found nothing". Every
# `health_bad` written below such a line is dead code, and `sdd health` answers the one question
# it exists for by saying nothing at all.
#
# The mission 20260818-lote-facil closed FIVE of these one at a time and declared the family
# swept. The r2 review of that same mission then found ELEVEN more still live, in the same
# command, three of them reproduced end to end: renaming the gates made the run stop after check
# 2 without ever printing the `found 0 gates` its own comment promised; reformatting the key
# table of config/schema.md stopped it after check 4; and a skill that renamed the field
# `health_provenance` pins killed it in exactly the case that function exists to report.
#
# That is the lesson this block encodes: a per-site probe proves the sites that have a probe and
# says nothing about the twelfth. Enumerating the region instead makes the class unreinstatable —
# a future editor who writes a bare capture here fails the suite on the line they wrote, without
# anyone having to think of the world that would have exposed it. The mutation catalogue reaches
# it because it reads the runner that check-mutation.sh sabotages, not a copy frozen in here.
#
# FOUR properties, and the r2 review of this same mission measured that the first version had
# none of them. It knew ONE spelling — `x="$(cmd)"` — and every other way of writing a capture
# was invisible AND shrank the census in silence:
#
#   `x=$(cmd)`      no quotes. Aborts identically (measured: rc 1). Worse, it never contains the
#                   old `)"` terminator, so the open statement SWALLOWED the following lines until
#                   some later, guarded capture closed it — one guarded capture WASHING an
#                   unguarded one. Reproduced: rewriting the `gates` capture without quotes took
#                   the census from 16 to 15 and the rule went on printing `ok`.
#   `x=`cmd``       backticks. Same abort (measured: rc 1), no `$(` at all.
#   `x="$(`         the substitution opened at end of line: `[^(]` had nothing to match.
#   `x="$( (…) )"`  a real subshell, indistinguishable from arithmetic to the old exclusion.
#
# And the guard token was searched over the WHOLE accumulated statement, so a `|| true` inside a
# comment or a quoted string certified the capture beside it. The guard is now read in exactly the
# two places a guard can actually protect a capture, and both are ANCHORED — which is what leaves
# prose nowhere to sit:
#
#   inside, at the very end   `x="$(cmd || true)"` — the idiom this region uses everywhere. Only
#                             `|| true` and `|| :` count: under `set -o pipefail` the substitution
#                             reports its LAST stage, so a `|| true` in the middle of a pipeline
#                             guards nothing, and `|| anything_else` can itself report non-zero.
#   in the tail, at the start `x="$(cmd)" || rc=$?` — what the suite capture uses. Here ANY or-list
#                             counts, and that is not laxity: a command that is the left operand of
#                             `||` is exempt from errexit whatever the right operand does. Pinning
#                             the tail to the four spellings of the house style would accuse
#                             `x="$(cmd)" || health_bad "…"`, which cannot abort.
#
# Stripping a trailing comment before that test was written first and then DELETED: the anchors
# above already make it unreachable, an adversarial pass could not break it in any world, and this
# kit's rule for a rule the sabotage cannot break is to remove it, not to write a probe for it.
#
# The other direction matters as much: THREE shapes cannot abort at all, and a rule that fails on
# correct code is a rule the next author deletes. Measured on bash 5.2, `set -euo pipefail`:
# `if x="$(cmd)"; then` survives (the condition of `if` is exempt from errexit), and so does
# `local x="$(cmd)"` — the builtin's own status masks the substitution's. The split form the
# region actually uses, `local x; x="$(cmd)"`, aborts, and is censused.
#
# Joining by PAREN DEPTH was tried first and rejected: the region contains awk programs whose
# regexes carry unbalanced `)`, and a depth counter reads those as an unterminated statement. What
# replaces it is a per-spelling terminator plus a SPAN CAP, and the cap is what makes the parser
# fail closed: a statement this parser cannot see the end of is reported as `[unterminated]`
# instead of being allowed to eat its neighbours. Every shape below that this parser reads wrongly
# therefore lands on the loud side.
#
# Declared limits, none of them silent: a NESTED `$( … "$(…)" … )` closes on the inner `)"` and so
# reads as unguarded (loud, and there are none in the region); a here-doc BODY carrying an
# assignment would be censused as code (loud; the region has only `<<<` herestrings, checked); and
# two captures on one line are read as one.
#
# A fourth, same rubric — DECLARED LIMIT (D15), fail-CLOSED and therefore a limit and not a
# backlog item: the census does not tell CODE from COMMENT, so a capture written inside a `#`
# line of cmd_health counts. Measured on 2026-08-19 (the mission whose slug this comment may not
# spell — the language sensor owns this surface): a reproduction example
# pasted into a comment, in the shape `o="$( … )"`, became the 23rd capture and the two-handed
# ratchet turned the suite red. Nothing is certified wrongly — the failure is on the loud side —
# but it forbids documenting the trap with the command that demonstrates it, which is exactly how
# this house documents. Skipping a line whose first non-blank is `#` is a one-line change with a
# probe in both directions; until someone needs it, the workaround is to write the example with a
# broken spelling, and the cost is one sentence in a comment instead of one item in the backlog.
# ---------------------------------------------------------------------------
CAPTURE_DESC='guard: every capture in the `sdd health` region is protected from set -e'

# Prints one line per unguarded capture, `<line>: <text>`. Region is anchored on comment and
# function text, never on line numbers, so it does not rot at the first refactor. Besides the region,
# every `health_*()` body is censused wherever it is defined: the command runs its helpers, and
# `health_kit_root` sat outside the region, uncensused, until issue #69. Declared limit: a multi-line
# helper ends at the next line that STARTS with `}`, so a nested function's brace would end it early
# (none exist; fail-open only for the lines after that brace).
health_captures() {
  awk '
    function reset() { open = 0; acc = ""; kind = ""; safe = 0 }
    # `why` empty = the statement terminated and was read; otherwise it is reported as-is.
    function emit(pre_close, tail, why,   guarded) {
      total++
      if (why != "") { printf "%d: [%s] %s\n", start, why, substr(acc, 1, 110); reset(); return }
      if (safe) { safecnt++; reset(); return }
      guarded = 0
      if (pre_close ~ /\|\|[ \t]*(true|:)[ \t]*$/) guarded = 1
      if (tail ~ /^[ \t]*\|\|/) guarded = 1
      if (!guarded) printf "%d: %s\n", start, substr(acc, 1, 110)
      reset()
    }
    # Looks for the terminator of the open statement in `s` (an offset `off` into the raw line).
    # Returns 1 and calls emit() when it closes; 0 while the statement is still open.
    function close_try(line, from,   p, q, r) {
      if (kind == "dq") { p = index(substr(line, from), ")\""); if (p == 0) return 0
                          p = p + from - 1; emit(substr(line, 1, p - 1), substr(line, p + 2), ""); return 1 }
      if (kind == "bt") { p = index(substr(line, from), "`");   if (p == 0) return 0
                          p = p + from - 1; emit(substr(line, 1, p - 1), substr(line, p + 1), ""); return 1 }
      # bare `x=$(…)`: the last `)` on the line. There is no closing quote to anchor on, so the
      # guard can only be read from what precedes that paren and what follows it.
      q = 0; r = from
      while ((p = index(substr(line, r), ")")) > 0) { q = p + r - 1; r = q + 1 }
      if (q == 0) return 0
      emit(substr(line, 1, q - 1), substr(line, q + 1), ""); return 1
    }
    /^# Sensor of the KIT/ { inside = 1 }
    inside && /^cmd_status\(\) \{/ { if (open) emit("", "", "unterminated"); inside = 0; next }
    # A health_*() body is censused wherever it is defined (issue #69): `infn` runs from the
    # definition to the next line that starts with `}`, and a one-liner is censused on its own line.
    { solo = 0 }
    /^health_[A-Za-z0-9_]+\(\) \{/ { if ($0 ~ /\}[ \t]*$/) solo = 1; else infn = 1 }
    infn && /^\}/ { infn = 0; if (!inside) next }
    !inside && !infn && !solo { next }
    {
      line = $0
      if (open) {
        acc = acc " " line; span++
        # A new capture while one is open means the open one never terminated. Saying so is what
        # keeps a guarded capture from laundering the unguarded one above it.
        if (line ~ /[A-Za-z_][A-Za-z0-9_]*\+?=("?\$\(|"?`)/) { emit("", "", "unterminated") }
        else if (close_try(line, 1)) { next }
        else if (span > 12) { emit("", "", "unterminated") }
        else { next }
      }
      rest = line; base = 0
      while (match(rest, /[A-Za-z_][A-Za-z0-9_]*\+?=("?\$\(|"?`)/)) {
        tok = substr(rest, RSTART, RLENGTH); abs = base + RSTART; after = abs + RLENGTH
        # Arithmetic `$((n + 1))` is not a capture. Without this the HEALTH_FAILS and
        # checked/skipped counters all read as unguarded and the rule fails closed on correct
        # code — which is how a rule gets deleted. `$( (` with a space IS a subshell and stays in.
        if (tok ~ /\$\($/ && substr(line, after, 1) == "(") {
          base = after - 1; rest = substr(line, after); continue
        }
        pre = substr(line, 1, abs - 1); sub(/^[ \t]+/, "", pre); sub(/[ \t]+$/, "", pre)
        safe = 0
        # The condition of if/elif/while/until is exempt from errexit; `; then`/`; do` means the
        # capture is already in the BODY and is not exempt.
        if (pre ~ /^(if|elif|while|until)([ \t]|$)/ && pre !~ /(then|do)$/) safe = 1
        # `local x="$(cmd)"` cannot abort: the builtin reports its own status. The split form the
        # region uses — `local x; x="$(cmd)"` — leaves `x;` as the last word here and is censused.
        if (pre ~ /(^|[ \t])(local|declare|typeset|export|readonly)$/) safe = 1
        kind = (tok ~ /`$/) ? "bt" : ((tok ~ /"\$\($/) ? "dq" : "bare")
        start = FNR; acc = line; open = 1; span = 1
        if (!close_try(line, after)) { }
        break
      }
    }
    END { if (open) emit("", "", "unterminated"); printf "TOTAL %d %d\n", total, safecnt }
  ' "$1"
}

# Floor against vacuity, and it is the only thing standing between this rule and a silent pass:
# if either anchor rots the region is empty, `health_captures` reports nothing, and "no unguarded
# capture" is exactly what a clean kit looks like.
#
# It is a BIDIRECTIONAL ratchet at today's census, and no longer the loose 12 it was born with.
# Two measurements changed the shape. The first: 12 against 16 real captures let four of them
# vanish without a word — the same silence the rule exists to refuse. The second: an adversarial
# pass put the constant back to 12 and NOTHING went red, so the number was decoration.
#
# The comment this replaces argued for a floor over an equality, "so that adding a guarded capture
# does not fail the suite of the mission that added it". That reasoning is overridden on purpose,
# by this repo's own dominant convention: CLAUDE.md says growth is allowed and SILENT growth is
# not, and both `todo-findings` and `tests/lang-allowlist.txt` bite in both directions for exactly
# that reason. A mission that adds a capture to the health region is already editing this family;
# moving one number in the same commit is the record, and the failure message says so.
# 16 → 17: the `score:` check stopped asking a regex whether the line "looks green" and started
# READING its three numbers, so the health region gained the `score_nums` capture. This line is
# the record the ratchet demands.
# 17 → 18: check 2b reads the kit's own TEST_CMD out of .sdd/config.sh, so the region gained the
# `kit_test_cmd` capture — guarded in the tail, which is the form this ratchet was built to keep.
# 18 → 19: check 2c turns the catalogue's verdict into an artifact on disk, so the region gained
# the `stamp_key` capture. Guarded INSIDE, `|| true`, because an empty key is not a crash here: it
# is the branch that refuses to stamp, which is exactly what a root with nothing to measure earns.
# 19 → 20: the same key is now read a SECOND time, before the suite runs, so the stamp can refuse a
# tree that moved during the twenty-to-fifty-minute catalogue. Guarded identically.
# 20 → 21: the score's `of` is now weighed against the mutants tests/check-mutation.sh DEFINES, so
# the region gained the `defined` capture. `grep -c` returns 1 exactly when it counts zero, which
# is the emptied catalogue this very check exists to refuse — unguarded it would have killed the
# run on the line written to report it.
# 21 → 22: the tree the command measures stopped being the constant $SDD_HOME and became an answer
# — health_kit_root, so the writer stamps the tree gate_PR reads — and the region gained the `kit`
# capture. Guarded INSIDE with `|| true`, though the function it calls cannot fail: the ratchet
# counts every capture in the region, and a capture whose guard depends on the callee staying
# infallible is a guard that rots the day somebody adds a branch to it.
# 22 → 36: fourteen captures arrived without their line. The ratchet held the NUMBER at every step
# and nobody held the record, which is the half this ledger exists for — stated rather than
# reconstructed from memory; `git log -G'^CAPTURE_FLOOR=[0-9]' -- tests/check-health.sh` has each step.
# 36 → 37: check 2b decides whether the kit's .sdd/config.sh parses BEFORE reading TEST_CMD
# (issue 116, 932a1ba), so the region gained the `kit_cfg_diag` capture — guarded in the tail,
# `|| kit_cfg_rc=$?`, because rc 2 is the branch that says "does not parse", not a crash.
# 37 → 38: the census follows every health_*() body outside the region (issue #69), so it gained
# the `cwd_root` capture of health_kit_root — guarded inside, `|| true`, the spelling it always had.
# 38 → 40: health_provenance reads the codereview the registry pins (issue #114) — the `pinned`
# capture (jq over installed_plugins.json) and the pinned branch's `tpl` (find -quit under it),
# both guarded inside with `|| true`: a registry jq cannot read is a machine with no pin, and a
# pin with no template is refused by the line after, out loud, never by set -e.
# 40 → 45: the stamp moved to the git common directory (ADR 0021, mission 20261026-health-pula-catalogo,
# I1). Line 6 of --release lost its `stamp` capture (-1); the two helpers defined beside cmd_health
# gained five — mutation_stamp_dir's three `common` answers and mutation_stamp_valid's `dir` and
# `stamp`, all guarded with `|| return 1` — and check 2c gained `stamp_dir`, guarded inside with
# `|| true`, because a root with no common dir is the branch that says "could not be written".
# 45 → 43: the same mission's fix round 1 moved the resolution of the common dir out of the region,
# into git_common_dir_abs beside ledger_repo_root, its other reader; mutation_stamp_dir keeps ONE
# `common` capture, guarded with `|| return 1`, and its other two left with the code.
# 43 → 44: the skip (ADR 0021 §3, the same mission's I2). The line that announces it reads the
# provenance under the key's first line — the `stamp_prov` capture, guarded inside with `|| true`,
# because a stamp with no provenance is still a valid stamp. `stamp_dir` moved up beside the skip,
# which asks the same directory, and is counted once, where it now lives.
# 44 → 46: the dependency reminder reads the last review and the clock. Both captures clear
# their value on failure so an unverified date warns and the health checks still run.
CAPTURE_FLOOR=46

capture_report() {
  local out total safe offenders
  out="$(health_captures "$1/bin/sdd")"
  total="$(awk '/^TOTAL /{print $2}' <<< "$out")"
  safe="$(awk '/^TOTAL /{print $3}' <<< "$out")"
  offenders="$(grep -v '^TOTAL ' <<< "$out")"
  if [ -z "$total" ] || [ "$total" -lt "$CAPTURE_FLOOR" ]; then
    fail "$CAPTURE_DESC" \
         "at least $CAPTURE_FLOOR capture(s) censused in the health region" \
         "${total:-none} — either the region anchors rotted and this rule measured nothing, or a capture left: move CAPTURE_FLOOR in the same commit"
    return 1
  fi
  if [ "$total" -gt "$CAPTURE_FLOOR" ]; then
    fail "$CAPTURE_DESC" \
         "exactly $CAPTURE_FLOOR capture(s) — the ratchet bites in both directions" \
         "$total — a capture was added to the health region: move CAPTURE_FLOOR to $total in the same commit, so the growth is in a diff with an author"
    return 1
  fi
  if [ -n "$offenders" ]; then
    fail "$CAPTURE_DESC" \
         "every capture guarded by '|| true', '|| :', '|| return' or '|| rc=\$?'" \
         "$(tr '\n' ' ' <<< "$offenders")"
    return 1
  fi
  pass "$CAPTURE_DESC ($total censused, $safe of them unable to abort)"
  return 0
}

# Probes over the PARSER and over the CALLER, because this repo has already shipped a sensor
# whose probes proved the parser while the path from "a defect exists" to "the suite is red" had
# no probe at all. `capture_report` is invoked for real below on the live runner; here it is
# invoked on synthetic regions whose answer is known.
CAPPROBE="$WORK/capguard"; mkdir -p "$CAPPROBE/bin"
cap_world() { printf '# Sensor of the KIT\n%s\ncmd_status() {\n' "$1" > "$CAPPROBE/bin/sdd"; }
cap_offenders() { health_captures "$CAPPROBE/bin/sdd" | grep -cv '^TOTAL '; }
cap_total() { health_captures "$CAPPROBE/bin/sdd" | awk '/^TOTAL /{print $2}'; }
cap_safe()  { health_captures "$CAPPROBE/bin/sdd" | awk '/^TOTAL /{print $3}'; }
# Prints the offender lines themselves, so a probe can assert WHICH capture was accused and not
# merely that the count is right — a rule that reports the neighbour is a rule that measured
# nothing, and this file has already shipped one.
cap_lines() { health_captures "$CAPPROBE/bin/sdd" | grep -v '^TOTAL ' || true; }

cap_world '  x="$(grep foo bar)"'
[ "$(cap_offenders)" = 1 ] || broken "capture probe 'a bare capture' was not reported — the rule reads nothing"
cap_world '  x="$(grep foo bar || true)"'
[ "$(cap_offenders)" = 0 ] || broken "capture probe 'a guarded capture' was reported — the rule refuses correct code"
# The other half of the guard's `(true|:)`: removing the `:` used to leave this file green, because
# only `|| true` had a world (measured 2026-09-25 and again 2026-10-03). The total is asserted too, so
# a rule that stops SEEING the capture cannot pass for one that accepts it.
cap_world '  x="$(grep foo bar || :)"'
[ "$(cap_offenders)" = 0 ] && [ "$(cap_total)" = 1 ] \
  || broken "capture probe 'a capture guarded by || :' was reported or not censused — the colon spelling of the guard is not recognised"
cap_world '  x="$( cd . && ls )" || rc=$?'
[ "$(cap_offenders)" = 0 ] || broken "capture probe '|| rc=\$?' was reported — the guard the suite capture uses is not recognised"
# The continuation case, and the reason the join exists at all: written without it, the real
# `find` of health_provenance reads as unguarded and the rule fails closed on the live runner.
cap_world '  x="$(find /tmp -name z \
         2>/dev/null | tail -1 || true)"'
[ "$(cap_offenders)" = 0 ] || broken "capture probe 'guard on the continuation line' was reported — the statement join does not span lines"
cap_world '  x="$(find /tmp -name z \
         2>/dev/null | tail -1)"'
[ "$(cap_offenders)" = 1 ] || broken "capture probe 'unguarded across two lines' was not reported — the join swallows the defect with the statement"
# Arithmetic is not a capture. Unprobed, `[^(]` looks like a typo to the next reader and gets
# removed, and the rule then reports every counter in the region.
cap_world '  n=$((n + 1))
  HEALTH_FAILS=$((HEALTH_FAILS + 1))'
[ "$(cap_offenders)" = 0 ] && [ "$(cap_total)" = 0 ] \
  || broken "capture probe 'arithmetic expansion' was counted as a capture — the rule fails closed on every counter"
# The region is bounded at BOTH ends: text before the header and after cmd_status is invisible.
cap_world '  x="$(grep foo bar || true)"'
printf '  y="$(grep after censo)"\n' >> "$CAPPROBE/bin/sdd"
[ "$(cap_offenders)" = 0 ] || broken "capture probe 'after cmd_status' was censused — the region has no end anchor"
# A health_*() helper is part of what `sdd health` runs wherever it is DEFINED, and the census used
# to stop at the region's two anchors: health_kit_root sits before `# Sensor of the KIT`, and taking
# the `|| true` off its capture left this file green (issue #69, measured on 8033a79). The census
# follows every health_*() body to its closing brace, before the region and after it, the one-line
# form included — and nothing else: the other function and the loose lines below stay invisible.
printf '%s\n' 'health_early() {' '  x="$(grep foo bar)"' '}' 'other_early() {' '  z="$(grep not health)"' \
  '}' '# Sensor of the KIT' '  y="$(grep foo bar || true)"' 'cmd_status() {' '  w="$(grep after status)"' \
  '}' 'health_late() {' '  v="$(grep foo bar)"' '}' '  u="$(grep after the late helper)"' \
  'health_solo() { s="$(grep foo bar)"; }' '  t="$(grep after the one-liner)"' > "$CAPPROBE/bin/sdd"
[ "$(cap_total)" = 4 ] && [ "$(cap_lines | cut -d: -f1 | tr '\n' ' ')" = "2 13 16 " ] \
  || broken "capture probe 'health_*() outside the region' — expected lines 2, 13 and 16 accused and 4 censused, got [$(cap_lines | cut -d: -f1 | tr '\n' ' ')] of $(cap_total)"

# --- the five spellings r2 measured passing invisibly ------------------------------------------
# One probe per spelling, and each asserts the CENSUS too: the defect was never "no offender
# printed", it was "no offender printed AND the total silently shrank", which is what let a floor
# of 12 sit over sixteen real captures and notice nothing.
cap_world '  x=$(grep foo bar)'
[ "$(cap_offenders)" = 1 ] && [ "$(cap_total)" = 1 ] \
  || broken "capture probe 'unquoted \$( )' was not reported — measured: it aborts under set -e exactly like the quoted form (rc 1, bash 5.2)"
cap_world '  x=$(grep foo bar || true)'
[ "$(cap_offenders)" = 0 ] && [ "$(cap_total)" = 1 ] \
  || broken "capture probe 'unquoted and guarded' was reported — the rule refuses correct code in the spelling it just learned"
cap_world '  x=`grep foo bar`'
[ "$(cap_offenders)" = 1 ] && [ "$(cap_total)" = 1 ] \
  || broken "capture probe 'backtick' was not reported — measured: it aborts under set -e (rc 1)"
cap_world '  x=`grep foo bar || true`'
[ "$(cap_offenders)" = 0 ] \
  || broken "capture probe 'backtick, guarded' was reported — the rule refuses correct code"
cap_world '  x="$(
    grep foo bar)"'
[ "$(cap_offenders)" = 1 ] \
  || broken "capture probe 'substitution opened at end of line' was not reported — the opener regex demands a character that is not there"
cap_world '  x="$( (cd /tmp && ls) )"'
[ "$(cap_offenders)" = 1 ] \
  || broken "capture probe 'subshell \$( ( … ) )' was not reported — the arithmetic exclusion swallowed a real capture"

# The washing case, and the reason this rule stopped joining until `)"`. An unterminated capture
# used to keep the statement open and let the NEXT capture's guard certify it — one line of
# sabotage buying silence for two, and the second capture never counted at all. Both must be
# censused and the FIRST must be the one accused by name: a rule that reports the neighbour
# measured nothing. Written with an opener the parser genuinely cannot close on its own line,
# because that is the only shape that exercises the rule: a first draft used `x=$(a b)`, which
# closes on its own `)`, and the sabotage that deletes this rule survived it.
cap_world '  x="$(grep a b
  y="$(grep c d || true)"'
[ "$(cap_total)" = 2 ] && [ "$(cap_offenders)" = 1 ] && [[ "$(cap_lines)" == *'[unterminated]'* ]] \
  || broken "capture probe 'a guarded capture washing an unguarded one' — census $(cap_total), offenders $(cap_offenders): the open statement still eats its neighbour"
# Same shape one level down: the washing detector has to know every opener spelling too, or a
# backtick capture below an open statement buys the same silence.
cap_world '  x="$(grep a b
  y=`grep c d || true`'
[ "$(cap_total)" = 2 ] && [ "$(cap_offenders)" = 1 ] \
  || broken "capture probe 'a backtick capture washing an unguarded one' — census $(cap_total): the washing detector knows fewer spellings than the scanner"

# --- the guard token is read where a guard can actually protect ---------------------------------
# Searched over the whole statement, `|| true` written in PROSE certified the capture beside it.
cap_world '  x="$(grep foo bar)"  # or write || true here'
[ "$(cap_offenders)" = 1 ] \
  || broken "capture probe 'a comment mentioning || true' certified an unguarded capture — the token is still read outside code"
cap_world '  x="$(grep foo || true bar)"'
[ "$(cap_offenders)" = 1 ] \
  || broken "capture probe '|| true mid-pipeline' certified the capture — under pipefail the status is the LAST stage's, so a guard that is not at the end guards nothing"
# The tail accepts ANY or-list, and it is measured rather than assumed: a command that is the left
# operand of `||` is exempt from errexit whatever the right operand is. Pinning the tail to the
# house style would accuse this line, which cannot abort.
cap_world '  x="$(grep foo bar)" || health_bad "no score line"'
[ "$(cap_offenders)" = 0 ] \
  || broken "capture probe 'tail guarded by an or-list that is not || true' was accused — the rule refuses a shape that cannot abort"

# --- the three shapes that cannot abort ---------------------------------------------------------
# Measured on bash 5.2 under `set -euo pipefail`, each in its own script (probe3/probe4 of the r3
# round): `if x="$(false)"` and `local x="$(false)"` both survive; `local x; x="$(false)"` exits 1.
# They are counted in the census — they ARE captures in the region — and reported as unable to
# abort. A rule that fails on correct code is a rule the next author deletes.
cap_world '  if x="$(grep foo bar)"; then :; fi'
[ "$(cap_offenders)" = 0 ] && [ "$(cap_safe)" = 1 ] \
  || broken "capture probe 'if-condition' was accused — errexit exempts the condition of if, and the fix the message asks for would break the if"
cap_world '  local x="$(grep foo bar)"'
[ "$(cap_offenders)" = 0 ] && [ "$(cap_safe)" = 1 ] \
  || broken "capture probe 'local x=\$(…)' was accused — the builtin reports its own status and masks the substitution's"
cap_world '  local x; x="$(grep foo bar)"'
[ "$(cap_offenders)" = 1 ] && [ "$(cap_safe)" = 0 ] \
  || broken "capture probe 'local x; x=\$(…)' was excused — the SPLIT form is the one the region uses and it does abort"
cap_world '  if [ -z "$q" ]; then y="$(grep foo bar)"; fi'
[ "$(cap_offenders)" = 1 ] \
  || broken "capture probe 'capture in an if BODY' was excused as a condition — a '; then' ends the exemption"

# The span cap: a statement whose end this parser cannot see is reported, never dropped. The probe
# has to put a PLAUSIBLE terminator far below the opener — a first draft simply left the statement
# open to the end of the region, and the `END` fallback reported it with the cap deleted, so the
# sabotage that removes the cap survived. Here the far line closes the statement and carries a
# `|| true` right before it: without the cap the opener is read as guarded and vanishes.
cap_world '  x="$(grep foo bar
  # 1
  # 2
  # 3
  # 4
  # 5
  # 6
  # 7
  # 8
  # 9
  # 10
  # 11
  # 12
  # prose that happens to end like this || true)"'
[ "$(cap_offenders)" = 1 ] && [[ "$(cap_lines)" == *'[unterminated]'* ]] \
  || broken "capture probe 'a statement whose terminator is 14 lines away' was certified by it — the span cap does not fail closed"

# The floor, in the direction the r2 review measured as decoration: putting the constant back to
# the 12 it was born with must not be free. Asserted over the LIVE region, because that is the one
# whose census the number is supposed to track.
CAP_FLOOR_KEEP2="$CAPTURE_FLOOR"
CAPTURE_FLOOR=12
( capture_report "$ROOT" >/dev/null 2>&1 ) \
  && broken "the capture verdict passed with CAPTURE_FLOOR below the live census — the constant is decoration, which is what let 12 sit over sixteen captures"
CAPTURE_FLOOR="$CAP_FLOOR_KEEP2"

# And the caller: a world with an offender must make `fails` grow, and a world with none must
# not. Run in a subshell so the FAIL text and the increment die with it.
cap_world '  a="$(grep 1 f || true)"
  b="$(grep 2 f || true)"
  c="$(grep 3 f)"'
CAP_FLOOR_KEEP="$CAPTURE_FLOOR"
CAPTURE_FLOOR=3
( capture_report "$CAPPROBE" >/dev/null 2>&1 ) \
  && broken "the capture verdict passed a world holding an unguarded capture — the rule discriminates and the report does not say so"
cap_world '  a="$(grep 1 f || true)"
  b="$(grep 2 f || true)"
  c="$(grep 3 f || true)"'
( capture_report "$CAPPROBE" >/dev/null 2>&1 ) \
  || broken "the capture verdict refused a world where every capture is guarded — a rule that refuses every world distinguishes nothing"
# The floor itself, over the same clean world: a census below it is not a pass.
CAPTURE_FLOOR=99
( capture_report "$CAPPROBE" >/dev/null 2>&1 ) \
  && broken "the capture verdict passed a census below its own floor — the anti-vacuity floor is decoration"
CAPTURE_FLOOR="$CAP_FLOOR_KEEP"

# ---------------------------------------------------------------------------
# The rule verdicts over the LIVE kit, as a counted list and no longer as two statements dropped
# beside their own probes.
#
# Every rule above is probed; the CALL that puts each rule on the live runner was not, and an
# adversarial pass measured the cost: deleting the single line `capture_report "$ROOT"` left this
# file green — every probe still passing, `sdd health discriminates`, rc 0 — over a `bin/sdd` whose
# `gates` capture had had its `|| true` removed. That is the whole family this mission exists to
# make unreinstatable, certified as absent by the sensor written to find it.
#
# The catalogue does reach it (`mut_HEALTH_gates_capture_aborts` survives the deletion, measured),
# but since the catalogue left TEST_CMD it only runs when a human types `sdd health
# --with-mutation`. A composition this load-bearing may not wait for that, so it is made countable
# here — the shape CLAUDE.md records from check-entrypoint.sh: top-level calls a probe can count,
# a derived expectation that bites when one is deleted, and a tally that bites when the loop goes.
#
# What is NOT claimed, because the adversarial pass measured it: neutering the equality below, or
# pointing it at the list it is supposed to check, survives — and then deleting an entry is free
# again. Two edits, not one. The outer witness for that residue is the mutation catalogue, and it
# was measured rather than assumed: with the live call gone, `mut_HEALTH_gates_capture_aborts`
# survives (`bin/sdd` with its `gates` guard removed, this file green, rc 0), so the catalogue
# reports the gap. This comment says "two edits" and not "unreachable in one edit" on purpose —
# r2 measured the second sentence to be false where a sensor header claimed it.
RULE_REPORTS=(policy_report capture_report)
# The expected count is DERIVED and not written by hand. A hand-written floor was tried first and
# an adversarial pass set it to 0 for free — the same shape as the `CAPTURE_FLOOR=12` this round
# is here to fix, a constant guarding a list with nothing guarding the constant. Counting the
# `*_report()` definitions instead puts the two halves in independent places: a rule defined above
# and left out of the list below fails on the mismatch, in either direction. A helper that ends in
# `_report` and is not a rule verdict fails it too — loudly, which is the right side to fail on.
RULE_REPORTS_DECLARED="$(grep -c '^[a-z_]*_report() {' "${BASH_SOURCE[0]}" || true)"
[ "${#RULE_REPORTS[@]}" -eq "$RULE_REPORTS_DECLARED" ] \
  || broken "${#RULE_REPORTS[@]} rule verdict(s) listed but $RULE_REPORTS_DECLARED defined in this file — a rule was probed in here and never run against the live kit"
REPORTS_RUN=0
for _rule_report in "${RULE_REPORTS[@]}"; do
  "$_rule_report" "$ROOT" || true
  REPORTS_RUN=$((REPORTS_RUN + 1))
done
[ "$REPORTS_RUN" -eq "${#RULE_REPORTS[@]}" ] \
  || broken "$REPORTS_RUN of ${#RULE_REPORTS[@]} rule verdict(s) were issued — the loop that runs them is not running them"

# ---------------------------------------------------------------------------
echo
if [ "$fails" -eq 0 ]; then
  echo "sdd health discriminates"
  exit 0
fi
echo "$fails assertion(s) failed" >&2
exit 1
