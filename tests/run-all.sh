#!/usr/bin/env bash
# The kit's suite. It is bash + markdown, so the "tests" are the kit's own sensors: the runner
# syntax, the template contract, the gate state machine, and the language of the kit surface.
#
# Usage: tests/run-all.sh [--with-mutation] [--list]
#   --with-mutation  also run the mutation catalogue (minutes; see the block below for why it is
#                    opt-in). `sdd health` is the one caller that asks for it.
#   --list           print the steps that WOULD run and exit 0, executing none of them.
#
# Steps run side by side, as many as tests/pool.sh gives (SDD_TEST_JOBS=1 is one at a time), and are
# printed whole and in the order of steps(), so the output does not say which way they ran.

set -uo pipefail
# Before anything runs git: the repository a git-driven caller hands this suite is cleared here,
# in the one definition every sensor sources too (tests/isolate-git.sh says why, issue #226).
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

# SDD_TPL_SELFTEST_CHILD IN THIS ENVIRONMENT IS REFUSED, never ignored, and the reason is `run()`
# below: it reads the step's exit status and NOTHING else. That variable is check-templates.sh's
# anti-recursion switch — set, that sensor skips every probe over its own primitives and still
# exits 0 when the template rules pass, a limit its own header declares. THIS FILE is the reader
# that limit was about, and it is TEST_CMD: every gate of every mission runs it, so a stale export
# in someone's shell bought `suite green` over a sensor that had proved nothing about itself.
# Measured (r3 finding #3 of `20260901-o-revisor-so-acha`): with the variable set, that step exits
# 0 with every `ok    self-test:` line missing, and run() counts it green.
#
# Same shape and same reason as check-mutation.sh's SDD_MUTANT guard: dying loudly beats a green
# nobody earned. It stands ABOVE the argument loop on purpose, so `--list` is refused too — that is
# what lets check-templates.sh probe this refusal without running the suite it belongs to.
if [ -n "${SDD_TPL_SELFTEST_CHILD:-}" ]; then
  echo "tests/run-all.sh: SDD_TPL_SELFTEST_CHILD is set in this environment — check-templates.sh would skip its own selftest and this suite would read the skip as green. Unset it: the variable is that sensor's anti-recursion mechanism, not a user option." >&2
  exit 1
fi

# Every test that runs bin/sdd could write to the autonomy ledger — check-dry-run already
# exercises the real escalation path. Without this, each suite run would inject fixture rows into
# the developer's ~/.sdd/autonomy-log.jsonl, and the judge would read fixtures as missions. The
# export lives here, at the top, so it holds for tests that do not exist yet.
. "$(dirname "${BASH_SOURCE[0]}")/pool.sh" || exit 1
SDD_TEST_STATE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-suite-state-XXXXXX")"
export SDD_STATE_DIR="$SDD_TEST_STATE"
trap 'rm -rf "$SDD_TEST_STATE"' EXIT

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fails=0

# The mutation catalogue is OPT-IN, and that is a decision with a measured reason.
#
# check-mutation.sh verifies each mutant by running THIS FILE inside a sandbox — every mutant times
# the nine behavioural sensors — and the result is a suite of minutes. Measured: a single gate run
# held the working tree for more than ten minutes. That stopped being a comfort problem the day it
# made a PHASE unsatisfiable: three REVIEW sessions in a row ended their turn with the words
# "waiting for the suite", and in a headless `claude -p` session ending the turn IS ending the
# session. Nobody wakes it up. US$ 104 of review bought no review.
#
# So the catalogue moves to `sdd health`, which is the command written to answer "does the kit
# still measure what it claims to?" — and the precedent is already in CLAUDE.md, with the same
# argument, for the backlog ratchet: it lives in `sdd health` and NOT in TEST_CMD on purpose,
# because a ceiling inside the suite fails the EXEC/QA/REVIEW gate of every mission in flight.
#
# NOTHING IS LOOSENED. Every assertion stays, and every one is still demanded. What changes is
# who asks, and when: the gates ask the fast question, `sdd health` asks the expensive one.
# The known cost of the trade — no CI in this repo, so the catalogue now runs only when a human
# types `sdd health` — is written down in TODO.md rather than left silent.
#
# No count is written here on purpose: the catalogue grows every mission, and CLAUDE.md records
# that a number written into prose is a use-by date. It arrived stale in this very file — three
# sites said 101 in the commit that took the catalogue to 102. The live number is the `score:`
# line of `tests/run-all.sh --with-mutation`.
WITH_MUTATION=0
# Prints the steps that WOULD run and exits, executing none of them. It exists so the composition
# above is assertable without paying for it: `--list` against `--list --with-mutation` is a
# differential over the REAL dispatch path — the same guards, the same conditionals — instead of a
# second hand-written list that rots the first time someone edits only one of them. Same shape as
# the `--check <file>` mode CLAUDE.md records for check-todo.sh, and for the same reason: a probe
# has to exercise the path, not just the function.
LIST_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --with-mutation) WITH_MUTATION=1 ;;
    --list)          LIST_ONLY=1 ;;
    # Refused by name, never ignored: an option silently dropped would let `sdd health` ask for the
    # catalogue, get a suite without it, and report `health went blind to the mutation` — blaming
    # check-mutation.sh for a typo in the caller.
    *) printf 'run-all.sh: unknown option: %s (want --with-mutation or --list)\n' "$arg" >&2; exit 2 ;;
  esac
done

# SDD_MUTANT_FIRST=<step name> — inside a mutant, the step that killed this mutant last time runs
# FIRST. The catalogue learns the name from each mutant's log (check-mutation.sh, KILLERS_FILE) and
# hands it back on the next run. Measured on 40 mutants of 583b3c3 (2026-09-25): the first red step
# ends the run, so a mutant only the preflight kills still paid templates, gates, dry-run, autonomy,
# kaizen and health before it — 4796 s of suite where its killing steps alone cost 2201 s.
# steps() is called twice: pass `first` runs the named step only, pass `rest` runs every other one.
# Both passes walk the SAME list, so the one step `rest` skips is the one `first` just ran: the SET
# of steps a mutant runs never changes — a name that matches nothing runs the whole suite in its
# usual order, a stale map costs time, and a survivor still runs every step (the `surface:` probes
# of check-health.sh assert all three). What the set does not settle is the ORDER: a sensor that
# went red only for running first would read a survivor as caught. That no step does was MEASURED
# — the kit with no sabotage, under SDD_MUTANT, each of its 13 steps named first: 13 of 13 green
# (2026-09-25) — and since issue 169 the catalogue asserts it on every run: one control per distinct
# killer of the map, that killer first, must be green or the score is refused (controls_verdict in
# check-mutation.sh). Outside a mutant the variable is ignored.
# (A FIRST_RAN flag guarding the skip was tried and removed with no probe to turn it red: no world
# was BUILT where the name matches in one pass and not the other, because every condition in
# steps() reads state set before both passes. A condition reading state that a step WRITES would be
# that world, and would need the flag back.)
PASS=all

run() { # run <name> <command...>
  # The list mode lives HERE, in the one function every step goes through, and not in a table
  # beside them: a step added tomorrow is listed without anyone remembering to list it.
  if [ "$LIST_ONLY" = 1 ]; then printf '%s\n' "$1"; return 0; fi
  case "$PASS" in
    first) [ "$1" = "$SDD_MUTANT_FIRST" ] || return 0 ;;
    rest)  [ "$1" != "$SDD_MUTANT_FIRST" ] || return 0 ;;
    beside) [ "$1" != "$STEP_NOW" ] || beside "$@"
            return 0 ;;
  esac
  local name="$1" limit attempt rc notice shell="$BASH"
  local -a timer=(timeout)
  printf '\n\033[1m▸ %s\033[0m\n' "$name"; shift
  # The census: a step step_timeout does not name is refused, red and by name, and never run. That
  # is what makes `suite green` mean "every step ran under a deadline" — a step added tomorrow
  # without a line in the table cannot slip in deadline-free.
  if ! limit="$(step_timeout "$name")"; then
    printf '\033[31m  ✗ %s declares no timeout in step_timeout (tests/run-all.sh) — refused, not run\033[0m\n' "$name" >&2
    fails=$((fails + 1))
  else
    if [ "$limit" != 0 ] && [ "${SDD_MUTANT:-}" = 1 ] && [ "${1##*/}" = check-entrypoint.sh ] \
       && [ "${SDD_MUTATION_WITNESS_ROOT:-}" -ef "$ROOT" ] \
       && [ -x /usr/bin/env ] && [ -x /usr/bin/timeout ] && [ -x /usr/bin/bash ]; then
      # Match the isolated witness in check-mutation.sh. Nested test suites keep their own environment.
      timer=(/usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C GIT_CONFIG_NOSYSTEM=1
             GIT_CONFIG_GLOBAL=/dev/null SDD_MUTANT=1 /usr/bin/timeout)
      shell=/usr/bin/bash
      set -- /usr/bin/bash "$@"
    fi
    notice="$SDD_TEST_STATE/timeout.${STEP_AT:-serial}"
    for attempt in 1 2; do
      rc=0
      # --foreground keeps the step in THIS process group, so the terminal's Ctrl-C still reaches it
      # and the suite stops (asserted: `surface: an interrupt still stops the suite while a step
      # runs`). Without it timeout(1) puts the step in a group of its own, the SIGINT never arrives,
      # and bash holds the interrupt until the step ends by itself. The price, declared: on expiry
      # only the step's top process is signalled, and its descendants may outlive it. The gates read
      # this suite's output from a file (run_check_cmd in bin/sdd), so a survivor holds no pipe open.
      if [ "$limit" = 0 ]; then
        "$@" || rc=$?
      else
        # Only timeout writes to the notice. The child restores the sensor's stderr and execs
        # it so the deadline still reaches its top process. -p skips startup files in this shim.
        {
          "${timer[@]}" --verbose --foreground --kill-after=10 "$limit" \
            "$shell" -p -c 'exec "$@" 2>&3 3>&-' bash "$@" 2>"$notice"
        } 3>&2 || rc=$?
      fi
      # A sensor can return 124 or 137 on its own. Require timeout's signal notice as well.
      if [ "$limit" != 0 ] && { [ "$rc" = 124 ] || [ "$rc" = 137 ]; } \
         && [ -s "$notice" ]; then
        if [ "$attempt" = 1 ] && [ -z "${SDD_MUTANT:-}" ]; then
          STEP_RETRIED=1
          printf '\033[33m  ! %s exceeded its %s s timeout, retrying (2/2)\033[0m\n' "$name" "$limit" >&2
          continue
        fi
        printf '\033[31m  ✗ %s timed out after %s s\033[0m\n' "$name" "$limit" >&2
        fails=$((fails + 1))
        # Inside a mutant a deadline is not a kill: the catalogue scores every rc it does not know as
        # caught, so it gets 124, its own number, read by rc_verdict (check-mutation.sh) as
        # INCONCLUSIVE — a slow machine never buys a point the sabotage did not earn. Asserted by
        # check-health.sh (`surface: inside a mutant a timeout is not a kill`).
        if [ -n "${SDD_MUTANT:-}" ]; then
          printf '\033[31m\033[1mstopped: a step timed out inside the mutant — inconclusive (rc 124)\033[0m\n' >&2
          exit 124
        fi
      elif [ "$rc" != 0 ]; then
        if [ "$limit" != 0 ] && [ -s "$notice" ]; then cat "$notice" >&2; fi
        printf '\033[31m  ✗ failed\033[0m\n' >&2; fails=$((fails + 1))
      fi
      break
    done
  fi
  # Inside a mutant the first red step IS the verdict: the catalogue reads this suite's rc and
  # nothing else, so every step after it was paid for and read by no one — 389 mutants × ~250 s ÷ 8
  # jobs was 3h23 of `sdd health` (2026-09-23). A survivor has no red step and still runs them all,
  # so no verdict moves. Outside a mutant the run goes on: a human needs every red step, not the
  # first. Both halves are asserted over this very file by check-health.sh (`surface: inside a
  # mutant the suite stops…`).
  if [ "$fails" -gt 0 ] && [ -n "${SDD_MUTANT:-}" ]; then
    printf '\033[31m\033[1mstopped at the first red step (SDD_MUTANT)\033[0m\n' >&2
    exit 1
  fi
}

# beside <name> <command...> — run() in the background, in the slot the caller just took, with its
# output and its verdict in files. A state directory of its own: one at a time, two steps never had
# the same ledger open. The verdict is the last thing written, so its absence is a step that died.
beside() {
  local at="$SDD_TEST_STATE/$STEP_AT" STEP_RETRIED=0
  mkdir -p "$at.state"
  (
    pool_child
    rc=0
    (
      PASS=all; fails=0; export SDD_STATE_DIR="$at.state"
      run "$@"
      # A retry keeps both attempts in the human log. Only single attempts are reusable.
      if [ "$STEP_RETRIED" = 0 ] && [ -n "$SENSOR_OUT" ] && [ "$#" -eq 2 ] &&
         [ "${2%/*}" = "$ROOT/tests" ] && [[ "${2##*/}" == check-*.sh ]]; then
        printf '%s\n' "${2##*/}" > "$at.sensor"
      fi
      exit "$fails"
    ) {POOL_FD}>&- || rc=$?
    echo "$rc" > "$at.rc"
  ) > "$at.log" 2>&1 < /dev/null &
  POOL_PIDS[STEP_AT]=$!
}

# steps_done — prints every finished step whose turn it is, in the order of steps(), and counts the red.
steps_done() {
  local at rc
  while [ "$STEP_NEXT" -lt "${#STEPS[@]}" ] && [ -n "${POOL_PIDS[STEP_NEXT]:-}" ]; do
    ! kill -0 "${POOL_PIDS[STEP_NEXT]}" 2>/dev/null || return 0
    at="$SDD_TEST_STATE/$STEP_NEXT"; rc=''
    cat "$at.log"
    if [ -n "$SENSOR_OUT" ] && [ -s "$at.sensor" ]; then
      # The first two lines are the suite's blank line and step header.
      tail -n +3 "$at.log" 2>/dev/null > "$SENSOR_OUT/$(cat "$at.sensor")" || SENSOR_OUT=''
    fi
    if [ -s "$at.rc" ]; then read -r rc < "$at.rc"; fi
    case "$rc" in
      0) ;;
      1) fails=$((fails + 1)) ;;
      *) printf '\033[31m  ✗ %s died without a verdict\033[0m\n' "${STEPS[STEP_NEXT]}" >&2; fails=$((fails + 1)) ;;
    esac
    STEP_NEXT=$((STEP_NEXT + 1))
  done
}

# steps_beside — every step of steps(), side by side. The ones with the longest deadline start first
# (the table is 8 times the idle time, so it is also the order of size): started last, the longest
# step would run alone after all the others. A deadline of 0 is the catalogue, which brings its own
# pool of jobs and so waits for every other step and runs by itself.
steps_beside() {
  local limit
  local -a STEPS=() order=()
  local STEP_NEXT=0 STEP_AT STEP_NOW
  mapfile -t STEPS < <(LIST_ONLY=1; steps)
  mapfile -t order < <(for STEP_AT in "${!STEPS[@]}"; do
      limit="$(step_timeout "${STEPS[STEP_AT]}")" || limit=1
      printf '%s %s\n' "$limit" "$STEP_AT"
    done | sort -s -k1,1nr)
  trap 'pool_stop; exit 130' INT
  trap 'pool_stop; exit 143' TERM HUP
  PASS=beside
  for STEP_AT in "${order[@]}"; do
    limit="${STEP_AT% *}"; STEP_AT="${STEP_AT#* }"; STEP_NOW="${STEPS[STEP_AT]}"
    if [ "$limit" = 0 ]; then
      while [ "$STEP_NEXT" -lt "$STEP_AT" ]; do steps_done; sleep 0.1; done
    fi
    pool_take steps_done
    steps 2>/dev/null
    exec {POOL_FD}>&-
  done
  while [ "$STEP_NEXT" -lt "${#STEPS[@]}" ]; do steps_done; sleep 0.1; done
  trap - INT TERM HUP
}

# The deadline of every step, in seconds — ONE table, read by run() and steps_beside() (issue
# #112: before it the suite had no deadline anywhere, and a rule that recursed was a TEST_CMD that
# never answered). The rule: 8 times the step's idle time measured on 2026-10-02, with a floor of
# 60 s — the same `sdd health` took about 4 times longer under a load of ~28 than under ~4
# (2026-10-01). `0` means "no deadline of its own" and belongs to the catalogue alone: each mutant
# inside it already runs these very steps under these very deadlines. A name missing here is
# refused by run(), which is what `surface: every step of the suite carries a timeout` measures.
# Moving a number is a commit with an author, never a deadline someone forgot.
# Remeasured since, the rule unchanged: 'preflight and the install guard' was ~30 s on 2026-10-02 and
# took 73 s on 2026-10-21 (ADR 0019's worlds), under a load of 2.09 with another repo's `sdd run`
# alive, so its line is 8 × 73 ≈ 584, rounded up to 600 by the human's call. 'the worker answers
# from artifacts' was 38 s when it landed (KAIZEN_LOG.md) and got 120; remeasured idle on 2026-11-18
# (R9 of 20261117-o-worker-orquestrador, achado #36 of the r5), nothing of the kit running and a
# load of 1.1 to 2.0 on 20 cores: 66.0, 67.1, 67.0 and 67.9 s, so its line is 8 × 68 = 544, rounded
# up to 550. A lone run at 14:36 of the same day took 29 s: the clock of this machine moves.
# The ambiguous headless recovery fixture adds about 32 s on its own. The suite hit 550 s while
# finishing this step after adding that fixture, so allow 650 s for it and for timing variation.
# With the selective review fixture, the checkpoint sensor took 75.72 s in the Codex
# sandbox on 2026-12-06 after the suite timed out at 60 s. Eight times the measurement
# rounds up to 610 s.
# Since 2026-12-23 the steps run side by side, and the sensors had grown under numbers nobody moved:
# 'Codex campaign and planner' took 142 s of its 180, and 'the worker answers from artifacts' 455 s
# of its 650 (735 s with six copies of it at once). Every step that runs a sensor or the linter was
# measured again that day beside another `sdd run`, at most three at a time, and each line below 8
# times its time was raised to it. A false timeout buys the mission another phase; a real hang now costs up to an hour.
step_timeout() { # step_timeout <step name> — prints the deadline in seconds; rc 1 when the step has none
  case "$1" in
  "runner syntax (bash -n)") echo 60 ;;
  "coordination helper syntax") echo 60 ;;
  "entry point cannot fall through into itself") echo 60 ;;
  "lint: the runner and the whole suite") echo 680 ;;
  "language: no Portuguese prose on the kit surface") echo 60 ;;
  "no writer piped into grep -q (pipefail)") echo 60 ;;
  "findings file holds its shape") echo 70 ;;
  "checkpoint Checks cannot read a red assertion as green") echo 610 ;;
  "template contract") echo 60 ;;
  "gate state machine") echo 1830 ;;
  "dry-run projection") echo 180 ;;
  "autonomy ledger") echo 2310 ;;
  "kaizen series and gate") echo 240 ;;
  "sdd health discriminates") echo 680 ;;
  "preflight and the install guard") echo 1270 ;;
  "every hat declares its boundary") echo 120 ;;
  "the hat uses operator-authorized MCP servers") echo 230 ;;
  "operator increments wait before EXEC") echo 110 ;;
  "adr allocator and link check") echo 140 ;;
  "one checkout has one execution owner") echo 300 ;;
  "the worker answers from artifacts") echo 3650 ;;
  "Codex campaign and planner") echo 1140 ;;
  "catalogue anchors: every mutant still applies") echo 100 ;;
  "mutation: the suite dies when the runner is sabotaged") echo 0 ;;
  *) return 1 ;;
  esac
}

# Every step of the suite, in order. A function only so it can be walked twice (see PASS above);
# the body stays at column 0 so the steps read, and are anchored by the probes, as they always were.
steps() {
run "runner syntax (bash -n)" bash -n "$ROOT/bin/sdd"
run "coordination helper syntax" python3 -c 'import ast, pathlib, sys; ast.parse(pathlib.Path(sys.argv[1]).read_text())' "$ROOT/bin/sdd-coordination.py"

# Beside the syntax check because it measures the same thing — bin/sdd as a FILE — and needs no
# fixture. Deliberately NOT guarded by SDD_MUTANT: it is the only thing that catches
# mut_RUN_entrypoint_unguarded, and it reads nothing the mutation sandbox does not copy.
run "entry point cannot fall through into itself" "$ROOT/tests/check-entrypoint.sh"

# The lint surface: the runner PLUS every suite script. For a long time it was bin/sdd alone,
# which left ~2400 lines of tests/ unlinted — and the linter was right about them: SC2318 in
# check-mutation.sh had `local slug="$1" box="$WORK/$slug"` reading the CALLER's global `slug`,
# correct only by the coincidence that the loop variable shares the name. Rename the loop variable
# and every mutant silently shares one sandbox. A sensor that never opens the file cannot see that.
#
# The floor is the anti-vacuity guard, same reason as the one in check-pipefail.sh: a glob that
# stops matching, or a list someone narrows back to bin/sdd, leaves the linter reporting "clean"
# over files it never read — the failure mode where the sensor claims to have measured what it did
# not. The floor moves only on purpose, in a commit that says why.
#
# DECLARED LIMIT (ADR 0015 §4): this floor is anti-vacuity, not a tracker of the surface. It equals
# the real count only because the house moves it with every new sensor (CLAUDE.md, the four places
# a sensor enters); nothing measures that it did, so a sensor that lands without moving it leaves
# slack, and the floor goes on passing one file short. Measured: no lag in 105 commits. Its sibling
# in check-lang.sh lagged in 57 of 124 and was derived instead (census() there).
#
# Mind the wording of any comment here: a line whose first word after `#` is the linter's own name
# is parsed as a DIRECTIVE, and an unparseable one is an ERROR (SC1073/SC1072) — this very block
# tripped it while being written. Keep that token out of the leading position.
#
# An adversarial pass degraded each rule below on its own and demanded a red for each. Dying as
# they should: the list narrowed to the runner alone, a glob that matches nothing, `-S error`, and
# the SC2318 itself put back into check-mutation.sh. The two that SURVIVE are named rather than
# hidden, and neither is a one-edit hole — alone, neither changes a single file the linter opens:
#   - zeroing LINT_FLOOR (harmless until someone ALSO narrows the list)
#   - neutering the probe's verdict (harmless until someone ALSO weakens LINT_SEVERITY)
# Confirmed by running each pair: two edits, and only two, put this step back to sleep.
# ONE definition of the severity, read by the real scan AND by the probe below — the house rule
# about an enum read in more than one place. Written twice, raising it to `error` would silence
# SC2318 in the scan while the probe went on asserting `warning` and stayed green: a sensor
# certifying a threshold nobody runs at. The risk table of this mission forbade lowering `-S`;
# this is what makes the ban a sensor instead of a sentence.
#
# The floor moved 12 → 13 when tests/check-entrypoint.sh landed, 13 → 14 for
# tests/check-checkpoint.sh, 14 → 15 for tests/check-health.sh, 15 → 16 for tests/check-hat.sh
# and 16 → 17 for tests/check-adr.sh. It is kept AT the real count on purpose: left behind it would
# still pass, and would go on describing a surface one file smaller than the one it reads — the
# label-instead-of-artifact shape this whole mission is about, and the limit declared above.
# Checkout coordination adds its sensor and the alternate linker: 17 -> 19 Bash paths.
# tests/isolate-git.sh, sourced by every sensor and run by none (issue #226): 19 -> 20.
# The campaign worker (ADR 0022) adds its program and its sensor: 20 -> 22.
# The app fixture and the MCP sensor raise the measured surface to 25.
# tests/pool.sh, sourced by this file and by check-checkpoint.sh: 26 -> 27.
LINT_SEVERITY=warning
LINT_FLOOR=27

lint_surface() {
  local files=("$ROOT/bin/sdd" "$ROOT/bin/sdd-link-agents" "$ROOT/bin/sdd-worker") f
  for f in "$ROOT"/tests/*.sh; do [ -f "$f" ] && files+=("$f"); done

  # Anti-vacuity, half 1 — the LIST. Catches the glob that stops matching and the list narrowed
  # back to the runner alone.
  if [ "${#files[@]}" -lt "$LINT_FLOOR" ]; then
    printf '  lint surface shrank to %d path(s), expected at least %d — did something move?\n' \
      "${#files[@]}" "$LINT_FLOOR" >&2
    return 1
  fi

  # Anti-vacuity, half 2 — the SEVERITY. A full file list linted at a threshold that reports
  # nothing is the same green as linting nothing at all. The probe carries a real SC2318, the very
  # defect this extended surface was born to catch, and it is demanded BY CODE rather than by
  # exit status alone: a probe rejected for a missing shebang would also exit non-zero, and would
  # prove the linter runs while proving nothing about what it still sees.
  local box out rc
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-lint-probe-XXXXXX")"
  printf '%s\n' '#!/usr/bin/env bash' 'f() { local a="$1" b="$a"; echo "$b"; }' > "$box/probe.sh"
  out="$(shellcheck -S "$LINT_SEVERITY" "$box/probe.sh" 2>&1)"; rc=$?
  rm -rf "$box"
  if [ "$rc" -eq 0 ] || ! grep -q 'SC2318' <<< "$out"; then
    printf '  the linter no longer flags a known SC2318 at -S %s — severity weakened, or the\n  linter is a stub? (rc %d)\n' \
      "$LINT_SEVERITY" "$rc" >&2
    return 1
  fi

  shellcheck -S "$LINT_SEVERITY" "${files[@]}"
}

# Inside a mutant (SDD_MUTANT=1) only the BEHAVIOURAL sensors run. The linter stays out because a
# mutant caught by the linter proves nothing about the gates — the assertion the mutation wants is
# "the gate noticed", not "the linter complained".
if [ -z "${SDD_MUTANT:-}" ]; then
  if command -v shellcheck >/dev/null 2>&1; then
    # timeout(1) executes programs, never shell functions: the function goes to a child bash, with
    # the three globals it reads.
    export -f lint_surface; export ROOT LINT_SEVERITY LINT_FLOOR
    run "lint: the runner and the whole suite" bash -c lint_surface
    export -nf lint_surface
  else
    # STDERR, and the redirect is the assertion `surface: --list prints steps only` in
    # check-health.sh. `--list` promises "the steps that WOULD run"; this notice is not a step, and
    # on stdout it landed in the MIDDLE of the list, where every consumer counting steps counted
    # it — SURFACE_FLOOR, the anti-vacuity floor of that same rule, included. A floor a notice can
    # satisfy is not a floor. It stays printed, in both modes, because a list that silently drops
    # the lint step without saying why is the other half of the same lie.
    printf '\n  (linter absent — skipped)\n' >&2
  fi
fi

# check-lang reads paths (docs/, README.md, .claude/agents/) that the mutation sandbox does not
# copy —
# inside a mutant it would fail for a missing file, not for language, and the mutant would score a
# point for the wrong reason. Same guard as the linter, for the same reason.
[ -n "${SDD_MUTANT:-}" ] || run "language: no Portuguese prose on the kit surface" \
  "$ROOT/tests/check-lang.sh"

# Guarded for a reason of its OWN, and the sharpest one in this file: mut_RUN_jidoka_pipefail
# INJECTS `printf … | grep -q` into the mutant's bin/sdd. Unguarded, this sensor would kill that
# mutant on sight and the catalogue would score a point for "the linter complained" — stealing it
# from the 20000-row fixture in check-gates.sh that is the only thing actually proving the runner
# still notices a blocked increment. A sensor that makes an expensive behavioural fixture
# redundant has not added coverage, it has hidden the loss of some.
[ -n "${SDD_MUTANT:-}" ] || run "no writer piped into grep -q (pipefail)" \
  "$ROOT/tests/check-pipefail.sh"

# Same guard and same reason as check-lang above: the mutation sandbox copies TODO.md (and
# CLAUDE.md), but of docs/ only docs/adr, and never README.md — and TODO.md anchors into both
# README.md and docs/pipeline.md. Inside a mutant the anchor rule would fail for a missing file,
# not for shape, and the mutant would score a point for the wrong reason (measured on a copy of
# that shape: `anchor README.md names no file of this repository`). It also tests no gate, so
# it could never score a legitimate one.
[ -n "${SDD_MUTANT:-}" ] || run "findings file holds its shape" "$ROOT/tests/check-todo.sh"

# Same guard and same two reasons as check-todo above: it reads docs/handoffs/, which the mutation
# sandbox does not copy, and it tests no gate, so it could never score a legitimate mutant point.
# What it DOES cover is the Check column of every checkpoint — the increment's own sensor, which
# the QA phase measured answering "the assertion exists" where the mission's metric promised
# "the assertion passed".
[ -n "${SDD_MUTANT:-}" ] || run "checkpoint Checks cannot read a red assertion as green" \
  "$ROOT/tests/check-checkpoint.sh"

# ⚠️ DECLARED LIMIT (D15), moved here from TODO.md in 20261003-lote-3-a-catraca-desce: a step guarded
# out of the mutant is a blind spot of the catalogue for whatever only it would catch. The bet
# has lost once already: check-preflight.sh grew an assertion on runner behaviour, and the line
# that skipped it hid the only sensor of RUN_install_no_guard. Measured not to fail open today:
# none of the four guarded sensors (check-lang, check-pipefail, check-todo, check-checkpoint)
# runs bin/sdd as a runner — the one invocation, in check-pipefail.sh, is probe text inside a
# heredoc — the linter only reads it, and a mutant that only they would kill comes out as a
# NAMED survivor, never as a pass (KNOWN_GAPS=() is empty, and the catalogue ratchets both
# ways). Guarding a step that runs bin/sdd reopens it.

run "template contract" "$ROOT/tests/check-templates.sh"
run "gate state machine" "$ROOT/tests/check-gates.sh"
run "dry-run projection" "$ROOT/tests/check-dry-run.sh"
run "autonomy ledger" "$ROOT/tests/check-autonomy.sh"
run "kaizen series and gate" "$ROOT/tests/check-kaizen.sh"

# Deliberately NOT guarded by SDD_MUTANT, unlike the four above. It exists precisely to die inside
# mut_HEALTH_ratchet_one_way and mut_HEALTH_provenance_blind, so guarding it would leave those two
# entries scoring points nothing had measured — the vacuity the catalogue exists to hunt, one
# level up. It reads nothing the mutation sandbox does not copy: bin/sdd, config/schema.md,
# tests/check-mutation.sh and tests/check-gates.sh, all of them into a fixture of its own, and
# the fixture's suite is a stub (the real one is THIS file, and running it here would recurse).
run "sdd health discriminates" "$ROOT/tests/check-health.sh"

# This one used to be guarded like the three above, on the reasoning "preflight is not a gate, so
# it can never score a point inside a mutant". That stopped being true the day the file also
# started asserting the `sdd install` starter.conf guard: it now measures RUNNER BEHAVIOUR, and
# mut_RUN_install_no_guard is caught here or nowhere. The guard was the sensor's own blind spot —
# it kept the mutant green while the sabotage worked, which is the failure the catalogue exists to
# find. The second half of the old reason was never true either — and has since gone the other way:
# the file now drifts an installed agent copy on purpose, so the mutation sandbox has to carry
# `agents/` or this sensor passes vacuously in every mutant. sandbox() copies it, and says why.
# Cost of letting it in, measured: 0.14 s per run, ~0.6 s of wall clock across the whole pool.
run "preflight and the install guard" "$ROOT/tests/check-preflight.sh"
run "every hat declares its boundary" "$ROOT/tests/check-hat.sh"
run "the hat uses operator-authorized MCP servers" "$ROOT/tests/check-hat-mcp.sh"
run "operator increments wait before EXEC" "$ROOT/tests/check-operator-increment.sh"

# Deliberately NOT guarded by SDD_MUTANT, for the reason the two steps above carry: the fifteen
# `mut_ADR_*`/`mut_PLAN_adr_*`/`mut_EXEC_adr_*`/`mut_RUN_adr_*` entries of the catalogue are caught
# HERE or nowhere — every assertion in that file drives bin/sdd as a subprocess, which is exactly
# what a mutant sabotages. Guarded, those entries would score points nothing had measured. It
# reads only what sandbox() copies: bin/, templates/ and agents/ through `sdd install`, into a
# fixture of its own under $TMPDIR with its own SDD_STATE_DIR.
run "adr allocator and link check" "$ROOT/tests/check-adr.sh"
run "one checkout has one execution owner" "$ROOT/tests/check-coordination.sh"

# Deliberately NOT guarded by SDD_MUTANT, for the reason the adr step carries: its verb assertions
# drive bin/sdd-worker as a subprocess, and the `mut_WORKER_*` entries of the catalogue are caught
# HERE or nowhere. It reads bin/, templates/, commands/, config/schema.md, docs/pipeline.md, docs/worker.md,
# README.md and CONTEXT.md, every one copied by sandbox().
run "the worker answers from artifacts" "$ROOT/tests/check-worker.sh"
run "Codex campaign and planner" "$ROOT/tests/check-codex-runner.sh"

# The catalogue's cheap half, in seconds and on every run: every mutant still APPLIES and leaves
# valid bash and Python. A fix that moves a line a mutant anchors used to surface only at the end of
# a `sdd health` of three hours, scored as a survivor and unnamed (2026-09-23: 387 of 389, both broken
# anchors). Guarded by SDD_MUTANT for the recursion reason below — check-mutation.sh dies when born
# inside a mutant, and a red step there would make every mutant read as caught.
[ -n "${SDD_MUTANT:-}" ] \
  || run "catalogue anchors: every mutant still applies" "$ROOT/tests/check-mutation.sh" --anchors

# Sensor of the sensor. TWO conditions, and they answer different questions — collapsing them into
# one would reopen something the other was holding shut:
#
#   SDD_MUTANT   recursion. Every mutant runs this same suite; check-mutation.sh has the twin guard
#                and dies if it is born with SDD_MUTANT set. This one is about correctness and can
#                never be lifted.
#   WITH_MUTATION cost. The opt-in described at the top of this file. This one is about who pays.
#
# Dropping the first because the second "already covers it" is the tempting edit and the wrong one:
# `sdd health` asks for --with-mutation, and inside its sandbox that would recurse.
[ -n "${SDD_MUTANT:-}" ] || [ "$WITH_MUTATION" = 0 ] \
  || run "mutation: the suite dies when the runner is sabotaged" "$ROOT/tests/check-mutation.sh"
return 0
}

if [ -n "${SDD_MUTANT:-}" ] && [ -n "${SDD_MUTANT_FIRST:-}" ] && [ "$LIST_ONLY" = 0 ]; then
  PASS=first; steps
  PASS=rest; steps
elif [ "$LIST_ONLY" = 1 ]; then
  steps
else
  pool_init || exit 2
  SENSOR_OUT=''
  # Order invalidation and selection before the steps start, even for a serial or dirty run.
  if [ -z "${SDD_MUTANT:-}" ] && kept="$(pool_kept "$ROOT")" &&
     { mkdir -m 700 -- "$kept" 2>/dev/null || [ -d "$kept" ]; } &&
     { exec {kept_fd}< "$kept"; } 2>/dev/null; then
    previous=''
    if flock "$kept_fd" 2>/dev/null && { previous="$(pool_kept_run "$kept")" || previous=''; } &&
       [ "$POOL_JOBS" -gt 1 ] && started_at="$(pool_clean_commit "$ROOT")" &&
       capture="$(mktemp -d "$kept/run.XXXXXX")" &&
       printf '%s\n' "${capture##*/}" 2>/dev/null > "$capture/current" &&
       mv -fT -- "$capture/current" "$kept/current" 2>/dev/null; then
      SENSOR_OUT="$capture"
    else
      rm -f -- "$kept/current"
    fi
    if [ -n "$previous" ] && [ "$previous" != "$SENSOR_OUT" ]; then rm -rf -- "$previous"; fi
    exec {kept_fd}<&-
  fi
  if [ "$POOL_JOBS" -gt 1 ]; then
    steps_beside
    if [ "$fails" -eq 0 ] && [ -n "$SENSOR_OUT" ] &&
       [ "$(pool_clean_commit "$ROOT")" = "$started_at" ]; then
      printf '%s\n' "$started_at" 2>/dev/null > "$SENSOR_OUT/head.tmp" &&
        mv -fT -- "$SENSOR_OUT/head.tmp" "$SENSOR_OUT/head" 2>/dev/null
    fi
  else steps; fi
fi

# Before the verdict, not after: a list that ended in `suite green` would be claiming a run that
# never happened — the label-instead-of-artifact shape this kit exists to refuse.
[ "$LIST_ONLY" = 1 ] && exit 0

printf '\n'
if [ "$fails" -eq 0 ]; then printf '\033[32m\033[1msuite green\033[0m\n'; exit 0; fi
printf '\033[31m\033[1m%d suite(s) failed\033[0m\n' "$fails" >&2
exit 1
