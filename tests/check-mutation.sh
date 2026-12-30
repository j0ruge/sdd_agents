#!/usr/bin/env bash
# Sensor of the sensor: proves the suite MEASURES something.
#
# Sabotages the runner in a COPY and demands the suite go RED. An assertion that cannot fail is
# indistinguishable from one that passes — that is how three gate bugs of the SAME family crossed
# a green suite and only showed up in real use, at ~US$ 40 in re-run sessions (see KAIZEN_LOG).
# A fixture written from memory agrees with the wrong gate forever.
#
# WARNING: exporting SDD_MUTANT in your shell skips the linter AND the mutation for the whole
# suite — the variable is the anti-recursion mechanism, not a user option.
#
# Usage: tests/check-mutation.sh             (exit 0 = catalogue intact and every unlisted mutation caught)
#        tests/check-mutation.sh --anchors   (seconds, no suite run: every mutant still APPLIES and
#                                             leaves valid bash and Python — the fast suite runs this)
#        tests/check-mutation.sh --only <slug> [sensor.sh]
#                                            (minutes: ONE mutant against the suite, or against one
#                                             sensor in seconds — a HINT before a commit, never the
#                                             verdict; exit 0 = caught, 1 = not caught or no answer)
#        tests/check-mutation.sh --reuse-selftest
#                                            (probe the witness and its receipt in a temporary copy)
#        tests/check-mutation.sh --touched <rev> [--list]
#                                            (seconds to minutes: the mutants whose last killer, in
#                                             the map `sdd health` writes, is a sensor the diff of
#                                             tests/ against <rev> touched, each run against that
#                                             killer alone — a HINT before committing a sensor change,
#                                             never the verdict; --list prints the selection only;
#                                             exit 0 = every one still caught, 1 = one lost, 2 = no
#                                             map or no such revision)

set -uo pipefail
# The suite clearing it does not reach this file when a human calls it: `--only` and `--touched` run a
# sensor in the sandbox directly, never through run-all.sh, and the selftests below tag a fixture repo
# in every mode — the `base` and `hat` tags of the 2026-10-05 incident (tests/isolate-git.sh).
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

# Double guard against recursion: run-all.sh already does not call this script when SDD_MUTANT is
# set. If we got here with it set, the guard over there fell — dying loudly beats fork-bombing the
# machine of whoever ran the suite.
if [ -n "${SDD_MUTANT:-}" ]; then
  echo "check-mutation.sh is running INSIDE a mutant — the run-all.sh guard has fallen" >&2
  exit 1
fi

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# `--anchors` is the catalogue's cheap half. A mutant whose anchor a fix moved no longer mutates
# anything (rc 90) or mutates into invalid code (rc 91), and the full catalogue scores it the same
# as a survivor — measured on 2026-09-23: `sdd health` over main answered 387 of 389 after half an
# hour, `sdd health` names no culprit, and both were anchors today's merges had broken. Applying
# the 389 without running the suite found them in 20 seconds. So the fast suite asks this question
# on every gate, and the expensive one stays where 4c86712 put it.
ANCHORS_ONLY=0 ONLY_SLUG="" ONLY_SENSOR="" TOUCHED_REV="" TOUCHED_LIST=0 REUSE_SELFTEST=0
USAGE="want nothing, --anchors, --only <slug> [sensor.sh], --touched <rev> [--list], or --reuse-selftest"
case "${1:-}" in
  "") [ "$#" -le 1 ] || { echo "check-mutation.sh: unexpected argument '$2' ($USAGE)" >&2; exit 2; } ;;
  --anchors)
    [ "$#" -eq 1 ] || { echo "check-mutation.sh: --anchors takes no argument, got '$2' ($USAGE)" >&2; exit 2; }
    ANCHORS_ONLY=1 ;;
  --reuse-selftest)
    [ "$#" -eq 1 ] || { echo "check-mutation.sh: --reuse-selftest takes no argument" >&2; exit 2; }
    REUSE_SELFTEST=1 ;;
  --only)
    if [ "$#" -lt 2 ] || [ "$#" -gt 3 ] || [ -z "$2" ]; then
      echo "check-mutation.sh: --only takes a catalogue slug and at most one sensor ($USAGE)" >&2; exit 2
    fi
    ONLY_SLUG="$2" ONLY_SENSOR="${3:-}" ;;
  --touched)
    if [ "$#" -lt 2 ] || [ "$#" -gt 3 ] || [ -z "$2" ]; then
      echo "check-mutation.sh: --touched takes a revision or a range, and at most --list ($USAGE)" >&2; exit 2
    fi
    TOUCHED_REV="$2"
    case "${3:-}" in
      "") ;;
      --list) TOUCHED_LIST=1 ;;
      *) echo "check-mutation.sh: unknown option '$3' after --touched <rev> ($USAGE)" >&2; exit 2 ;;
    esac ;;
  *) echo "check-mutation.sh: unknown option '$1' ($USAGE)" >&2; exit 2 ;;
esac

# ---------------------------------------------------------------------------
# JOBS resolution
#
# The default derives from the machine instead of being the constant 4 it used to be: a 20-core
# box was pinned to 4 while a 2-core one was oversubscribed by the same constant. Capped at 16 —
# each mutant runs a whole copy of the suite, and past some point the copies fight for disk and
# memory instead of finishing sooner. The cap used to be 8 on that argument alone, never measured;
# measured on 2026-09-23 over one fixed sample of 40 mutants on a 20-core box, 8 -> 16 jobs made
# each mutant 20% slower (median 133 -> 160 s) and the pool nearly twice as fast (projected
# catalogue ~1h58 -> ~1h06). An explicit SDD_MUTATION_JOBS always wins; garbage in it is
# refused by name, never silently degraded (0 used to reach `i % JOBS` as a division by zero).
# ---------------------------------------------------------------------------
detect_cores() { # behaviour, not presence — the bin/sdd preflight pattern for the GNU userland
  nproc 2>/dev/null && return
  getconf _NPROCESSORS_ONLN 2>/dev/null && return
  sysctl -n hw.ncpu 2>/dev/null && return
  echo 4
}

resolve_jobs() { # resolve_jobs <env-value> <cores> — pure; prints JOBS or refuses by name
  local env_value="$1" cores="$2"
  if [ -n "$env_value" ]; then
    # ONE validation arm, deliberately. A first draft paired this case with a `[ -ge 1 ]` check
    # and the adversarial pass proved them redundant — either alone refuses everything, with the
    # same message. `0*` covers both the literal 0 and leading zeros ("08" is octal to bash
    # arithmetic and used to CRASH the old `i % JOBS`, so refusing it by name is the upgrade).
    case "$env_value" in
      0*|*[!0-9]*) echo "SDD_MUTATION_JOBS must be an integer >= 1 (got: $env_value)" >&2; return 1 ;;
    esac
    echo "$env_value"; return
  fi
  case "$cores" in *[!0-9]*|'') cores=4 ;; esac
  [ "$cores" -ge 1 ] || cores=1
  [ "$cores" -gt 16 ] && cores=16
  echo "$cores"
}

# The catalogue cannot reach this function — it lives in the harness, not in bin/sdd — so it
# carries its own probes, the CLAUDE.md rule for sensors the mutation cannot kill. Pure-function
# pairs only; detect_cores is machine-dependent and stays unprobed (the chain is trivial to read).
jobs_selftest() {
  local got
  got="$(resolve_jobs "" 20)"      && [ "$got" = 16 ] || { echo "  SELFTEST FAIL  cap: 20 cores resolved to '$got', expected 16" >&2; return 1; }
  got="$(resolve_jobs "" 2)"       && [ "$got" = 2 ]  || { echo "  SELFTEST FAIL  small box: 2 cores resolved to '$got', expected 2" >&2; return 1; }
  got="$(resolve_jobs "" 0)"       && [ "$got" = 1 ]  || { echo "  SELFTEST FAIL  floor: 0 cores resolved to '$got', expected 1" >&2; return 1; }
  got="$(resolve_jobs "" bogus)"   && [ "$got" = 4 ]  || { echo "  SELFTEST FAIL  garbage cores resolved to '$got', expected the 4 fallback" >&2; return 1; }
  got="$(resolve_jobs 1 20)"       && [ "$got" = 1 ]  || { echo "  SELFTEST FAIL  explicit env must win: got '$got', expected 1" >&2; return 1; }
  got="$(resolve_jobs 32 4)"       && [ "$got" = 32 ] || { echo "  SELFTEST FAIL  explicit env is not capped: got '$got', expected 32" >&2; return 1; }
  # Assert the MESSAGE, not just the rc: without the case arm, 'abc' is still refused — but by
  # `[ abc -ge 1 ]` erroring ("integer expression expected"), an accident sharing the same rc.
  got="$(resolve_jobs abc 20 2>&1)" && { echo "  SELFTEST FAIL  'abc' in the env was accepted" >&2; return 1; }
  case "$got" in *"must be an integer"*) : ;; *) echo "  SELFTEST FAIL  'abc' was refused by accident, not by name: $got" >&2; return 1 ;; esac
  resolve_jobs 0 20   >/dev/null 2>&1 && { echo "  SELFTEST FAIL  '0' in the env was accepted — it reaches i % JOBS as a division by zero" >&2; return 1; }
  resolve_jobs -1 20  >/dev/null 2>&1 && { echo "  SELFTEST FAIL  '-1' in the env was accepted" >&2; return 1; }
  return 0
}

if ! jobs_selftest; then
  echo "the JOBS resolution does not measure what it claims — refusing to schedule mutants with it" >&2
  exit 1
fi

JOBS="$(resolve_jobs "${SDD_MUTATION_JOBS:-}" "$(detect_cores)")" || exit 1
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sdd-mut-XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

# ---------------------------------------------------------------------------
# The killer map, the launch order and the pool are functions so each can carry probes of its own:
# the catalogue cannot reach the harness, the same rule as jobs_selftest above. Both selftests run
# on every invocation, --anchors included, so the fast suite measures them.
# ---------------------------------------------------------------------------
declare -A KILLER=() SECS=()

# load_killer_map <tsv> [seed] — fills KILLER[slug]=<step> and SECS[slug]=<seconds>. A line of two
# columns (the map before 2026-09-25) is read with no time; a time that is not digits is dropped,
# never guessed. A missing file is an empty map, and the catalogue runs in its usual order. With
# `seed`, a slug KILLER already holds keeps its whole line: the map read first wins.
load_killer_map() {
  local k v s
  [ -r "$1" ] || return 0
  while IFS=$'\t' read -r k v s; do
    [ -n "$k" ] && [ -n "$v" ] || continue
    [ "${2:-}" = seed ] && [ -n "${KILLER[$k]+set}" ] && continue
    KILLER["$k"]="$v"
    case "$s" in ''|*[!0-9]*) ;; *) SECS["$k"]="$s" ;; esac
  done < "$1"
}

# load_killer_maps — the map as its three readers (--only, --touched, the catalogue) see it, ADR 0021
# decision 5: KILLERS_FILE first, then LEGACY_KILLERS_FILE for the slugs it does not know. Outside
# git the two are one file (killers_paths), read twice to the same answer.
load_killer_maps() {
  load_killer_map "$KILLERS_FILE"
  load_killer_map "$LEGACY_KILLERS_FILE" seed
}

# launch_order — stdin: <slug> TAB <seconds or empty>, in catalogue order; stdout: the slugs in
# launch order. The ones with no recorded time come first (new mutants and survivors run the whole
# suite; a survivor the .sdd/cache seed knows has its old time instead, write_killer_map), in
# catalogue order; then the longest first, ties in catalogue order. A pool that starts its longest
# jobs last ends with one slot busy and the rest idle.
launch_order() {
  awk -F'\t' '{ s = ($2 ~ /^[0-9]+$/) ? $2 : 999999; printf "%s\t%d\t%s\n", s, NR, $1 }' \
    | LC_ALL=C sort -t "$(printf '\t')" -k1,1nr -k2,2n | cut -f3
}

# control_red <dir> — true once ANY control has written a rc that is not 0: the control run in the
# usual order (control.rc) or one of the controls by killer (control-first-<k>.rc, issue 169). No
# slug of CATALOG starts with `control`, so the glob never reads a mutant's rc.
control_red() {
  local f rc
  for f in "$1"/control*.rc; do
    [ -e "$f" ] || continue
    rc="$(cat "$f" 2>/dev/null || true)"
    if [ -n "$rc" ] && [ "$rc" != 0 ]; then return 0; fi
  done
  return 1
}

# control_verdict <dir> — 0 when the control came back green; otherwise prints why and returns 1.
# A control that wrote no rc at all (it died before) is not green either.
control_verdict() {
  local rc
  rc="$(cat "$1/control.rc" 2>/dev/null || true)"
  [ "$rc" = 0 ] && return 0
  printf 'HARNESS-BROKEN: the copy is not green even without sabotage (control rc %s)\n' "${rc:-none}"
  return 1
}

# controls_verdict <dir> — control_verdict, and then one control per distinct killer of the map
# (FIRSTS, issue 169): each has to be green with ITS killer run first. The map reorders every
# mutant's suite so its last killer runs first; a step that went red only for running first would
# read a survivor as caught, and the usual-order control cannot see that. A control that wrote no rc
# is not green. Report the failed control's output before the scratch directory is cleaned up.
controls_verdict() {
  local k rc why control=control
  if why="$(control_verdict "$1")"; then
    for ((k = 1; k <= ${#FIRSTS[@]}; k++)); do
      rc="$(cat "$1/control-first-$k.rc" 2>/dev/null || true)"
      [ "$rc" = 0 ] && continue
      control="control-first-$k"
      printf -v why "HARNESS-BROKEN: the copy is not green with '%s' run first (%s rc %s)" \
        "${FIRSTS[k-1]}" "$control" "${rc:-none}"
      break
    done
  fi
  [ -n "$why" ] || return 0
  if [ -s "$1/$control.log" ]; then
    fail "$why" "last lines from $control.log:"
    tail -n 20 -- "$1/$control.log" >&2
  else
    fail "$why" "no control output in $control.log"
  fi
  return 1
}

# control_run <dir> <control-fn> — runs the control in a subshell of its own and, if it came back
# without writing <dir>/control.rc (killed by the OOM killer or a signal, or an exit before the
# write), writes one that is not 0. Without it a dead control left control_red false for good, and
# the pool launched the whole catalogue before control_verdict said HARNESS-BROKEN (review of PR
# #170). Both paths below start the control through here.
control_run() {
  local crc=0
  ( "$2" ) || crc=$?
  [ -e "$1/control.rc" ] || echo "none (exit $crc)" > "$1/control.rc"
}

# run_pool <dir> <control-fn> <mutant-fn> <slug...> — the control run is the pool's FIRST job and
# the mutants start beside it. It holds a slot like any mutant: the slot is waited for BEFORE each
# launch, so JOBS=1 runs the control alone and then one mutant at a time (review of PR #170).
# Once the control is back red no further mutant is launched, and the
# ones already running are waited for, never killed: their sdd and coordination children have no
# process group of their own, and killing the subshell would orphan them. Publishes POOL_LAUNCHED.
# `wait -n` is bash 4.3+; the caller checks for it. The `jobs` at the top drops the status of any
# job that ended before the pool: a background job that exits before a bare `wait` keeps its status
# in the table, the next `wait -n` returns it at once (1 ms against 300, bash 5.2), and every such
# status is a slot counted free that never was. With the slot waited before each launch,
# pool_selftest's red control ends unconsumed (measured: the JOBS=1 probe red without this line),
# and that selftest runs in this same shell just before the catalogue.
run_pool() {
  local dir="$1" control="$2" mutant="$3" slug running=1
  shift 3
  jobs >/dev/null
  POOL_LAUNCHED=0
  control_run "$dir" "$control" &
  for slug in "$@"; do
    if [ "$running" -ge "$JOBS" ]; then wait -n; running=$((running - 1)); fi
    control_red "$dir" && break
    "$mutant" "$slug" &
    POOL_LAUNCHED=$((POOL_LAUNCHED + 1))
    running=$((running + 1))
  done
  wait
}

order_selftest() {
  local got f="$WORK/order-selftest.tsv"
  load_killer_map "$WORK/no-such-map.tsv"
  [ "${#KILLER[@]}" = 0 ] || { echo "  SELFTEST FAIL  a missing map was not an empty one" >&2; return 1; }
  printf 'b\tstep one\t10\nc\tstep two\t50\ne\tstep one\t10\nf\tstep two\tx\ng\tstep three\n' > "$f"
  load_killer_map "$f"
  [ "${KILLER[g]:-}" = 'step three' ] || { echo "  SELFTEST FAIL  a two-column line was not read: KILLER[g]='${KILLER[g]:-}'" >&2; return 1; }
  [ "${SECS[c]:-}" = 50 ] || { echo "  SELFTEST FAIL  a recorded time was not read: SECS[c]='${SECS[c]:-}'" >&2; return 1; }
  [ -z "${SECS[f]:-}" ] || { echo "  SELFTEST FAIL  a time that is not digits was kept: SECS[f]='${SECS[f]}'" >&2; return 1; }
  got="$(for s in a b c d e f g; do printf '%s\t%s\n' "$s" "${SECS[$s]:-}"; done | launch_order | tr '\n' ' ')"
  [ "$got" = 'a d f g c b e ' ] || { echo "  SELFTEST FAIL  launch order '$got', expected 'a d f g c b e '" >&2; return 1; }
  KILLER=(); SECS=()
  return 0
}

pool_selftest() {
  local JOBS=2 d="$WORK/pool-selftest" why
  mkdir -p "$d"
  st_control_red()   { echo 1 > "$d/control.rc"; }
  st_control_green() { echo 0 > "$d/control.rc"; }
  st_mutant()        { sleep 0.3; }
  rm -f "$d/control.rc"
  run_pool "$d" st_control_red st_mutant m1 m2 m3 m4 m5 m6 m7 m8
  [ "$POOL_LAUNCHED" -le "$JOBS" ] || { echo "  SELFTEST FAIL  red control: $POOL_LAUNCHED of 8 mutants launched, expected at most $JOBS" >&2; return 1; }
  why="$(control_verdict "$d")" && { echo "  SELFTEST FAIL  a red control was read as green" >&2; return 1; }
  case "$why" in *HARNESS-BROKEN*) : ;; *) echo "  SELFTEST FAIL  a red control was refused without saying HARNESS-BROKEN: $why" >&2; return 1 ;; esac
  rm -f "$d/control.rc"
  control_verdict "$d" >/dev/null && { echo "  SELFTEST FAIL  a control with no rc was read as green" >&2; return 1; }
  run_pool "$d" st_control_green st_mutant m1 m2 m3
  [ "$POOL_LAUNCHED" = 3 ] || { echo "  SELFTEST FAIL  green control: $POOL_LAUNCHED of 3 mutants launched" >&2; return 1; }
  control_verdict "$d" >/dev/null || { echo "  SELFTEST FAIL  a green control was refused" >&2; return 1; }
  # A control that dies before writing its rc (OOM, a signal) stops the launches like a red one:
  # found by review of PR #170, where it left control_red false and the pool ran the whole catalogue.
  st_control_dies() { exit 3; }
  rm -f "$d/control.rc"
  run_pool "$d" st_control_dies st_mutant m1 m2 m3 m4 m5 m6 m7 m8
  [ "$POOL_LAUNCHED" -le "$JOBS" ] || { echo "  SELFTEST FAIL  a control that died with no rc: $POOL_LAUNCHED of 8 mutants launched, expected at most $JOBS" >&2; return 1; }
  control_verdict "$d" >/dev/null && { echo "  SELFTEST FAIL  a control that died with no rc was read as green" >&2; return 1; }
  # JOBS=1 is one suite at a time, the control included: found by review of PR #170, where the
  # first mutant was launched beside the control before the slot was counted. The job planted
  # first ends before the call, and a pool that counted its status as a free slot overlaps too.
  st_control_slow() { sleep 0.3; echo 0 > "$d/control.rc"; }
  st_mutant_alone() {
    { [ -e "$d/control.rc" ] && ! compgen -G "$d/busy.*" >/dev/null; } || : > "$d/overlap"
    : > "$d/busy.$1"; sleep 0.1; rm -f "$d/busy.$1"
  }
  rm -f "$d/control.rc" "$d/overlap" "$d"/busy.*
  : & sleep 0.1
  JOBS=1 run_pool "$d" st_control_slow st_mutant_alone m1 m2 m3
  [ ! -e "$d/overlap" ] || { echo "  SELFTEST FAIL  JOBS=1 ran two suites at once" >&2; return 1; }
  [ "$POOL_LAUNCHED" = 3 ] || { echo "  SELFTEST FAIL  JOBS=1: $POOL_LAUNCHED of 3 mutants launched" >&2; return 1; }
  return 0
}

# controls_selftest — the controls by killer (issue 169), over stub boxes and stub mutants. Four
# worlds: (a) every control green, each run with ITS killer first; (b) the box of the second killer
# red, which the verdict refuses naming that killer and which stops the pool's launches; (c) a
# control that wrote no rc, which is not green; (d) the distinct killers of a map, each once, in a
# stable order. Defined here beside the other harness selftests and CALLED after the membership
# pass further down, because it prints through pass(), which is defined there; it runs in every
# mode, --anchors included. Locals shadow the globals for the functions it calls (bash scopes
# dynamically), so nothing it sets outlives it.
controls_selftest() {
  local WORK="$WORK/controls-selftest" JOBS=2 why k
  local -a FIRSTS=(stepA stepB)
  local -A KILLER=() SECS=()
  mkdir -p "$WORK"
  for k in 1 2; do
    mkdir -p "$WORK/control-first-$k/tests"
    { printf '#!/usr/bin/env bash
'
      printf 'printf %%s "${SDD_MUTANT_FIRST-unset}" > %q
' "$WORK/env-$k"
      printf 'echo "fixture %s"\n' "$k"
      printf 'exit "$(cat %q 2>/dev/null || echo 0)"
' "$WORK/exit-$k"
    } > "$WORK/control-first-$k/tests/run-all.sh"
    chmod +x "$WORK/control-first-$k/tests/run-all.sh"
  done
  cs_control_green() { echo 0 > "$WORK/control.rc"; }
  cs_mutant()        { sleep 0.3; }
  # (a)
  cs_control_green; run_job @first:1; run_job @first:2
  controls_verdict "$WORK" >/dev/null || { echo "  SELFTEST FAIL  controls: every control green, and the verdict refused" >&2; return 1; }
  [ "$(cat "$WORK/env-1" 2>/dev/null)|$(cat "$WORK/env-2" 2>/dev/null)" = 'stepA|stepB' ] \
    || { echo "  SELFTEST FAIL  controls: each box did not run with its own killer first (got '$(cat "$WORK/env-1" 2>/dev/null)|$(cat "$WORK/env-2" 2>/dev/null)')" >&2; return 1; }
  # (b)
  echo 1 > "$WORK/exit-2"; run_first_control 2
  printf 'fixture usual order\n' > "$WORK/control.log"
  why="$(controls_verdict "$WORK" 2>&1)" && { echo "  SELFTEST FAIL  controls: a red control with stepB first was read as green" >&2; return 1; }
  case "$why" in *"'stepB' run first"*) : ;; *) echo "  SELFTEST FAIL  controls: the refusal did not name the killer: $why" >&2; return 1 ;; esac
  if [[ "$why" != *'fixture 2'* || "$why" = *'fixture usual order'* ]]; then
    echo "  SELFTEST FAIL  controls: a red control must show its own output: $why" >&2
    return 1
  fi
  run_pool "$WORK" cs_control_green cs_mutant m1 m2 m3 m4 m5 m6 m7 m8
  [ "$POOL_LAUNCHED" -le "$JOBS" ] \
    || { echo "  SELFTEST FAIL  controls: a red control by killer still let $POOL_LAUNCHED of 8 mutants launch, expected at most $JOBS" >&2; return 1; }
  # (c)
  echo 0 > "$WORK/exit-2"; run_first_control 2; rm -f "$WORK/control-first-1.rc" "$WORK/control-first-1.log"
  why="$(controls_verdict "$WORK" 2>&1)" && { echo "  SELFTEST FAIL  controls: a control with no rc was read as green" >&2; return 1; }
  case "$why" in *'control-first-1 rc none'*'no control output'*) : ;; *) echo "  SELFTEST FAIL  controls: missing output went unreported: $why" >&2; return 1 ;; esac
  echo 1 > "$WORK/control.rc"
  why="$(controls_verdict "$WORK" 2>&1)" && { echo "  SELFTEST FAIL  controls: a red usual-order control was read as green" >&2; return 1; }
  case "$why" in *'control rc 1'*'fixture usual order'*) : ;; *) echo "  SELFTEST FAIL  controls: the usual-order output went unreported: $why" >&2; return 1 ;; esac
  # (d)
  KILLER=([x]=stepB [y]=stepA [z]=stepB)
  [ "$(distinct_killers | tr '\n' ' ')" = 'stepA stepB ' ] \
    || { echo "  SELFTEST FAIL  controls: distinct killers of {stepB, stepA, stepB} read '$(distinct_killers | tr '\n' ' ')', expected 'stepA stepB '" >&2; return 1; }
  return 0
}

# touched_selftest — the selection of --touched (issue 192), over a fixture git repo, a fixture map
# and the REAL run-all.sh, whose step titles are what a killer names. A commit range that touches
# check-hat.sh and run-all.sh selects the two hat mutants and not the gates one, names run-all.sh as
# a path the catalogue answers for, and counts the killer that joins nothing and the slug outside the
# map; a single revision reads the working tree too; an empty map and a revision that does not
# resolve are refused (rc 2), never "0 selected". Called beside controls_selftest, in every mode.
touched_selftest() {
  local d="$WORK/touched-selftest" repo rc=0
  local -A KILLER=([HAT_A]='every hat declares its boundary' [HAT_B]='every hat declares its boundary' \
                   [GATES_A]='gate state machine' [GONE_X]='a step that is gone') SECS=()
  local -a CATALOG=(HAT_A HAT_B GATES_A GONE_X UNMAPPED_Y)
  local RUNALL_JOINED; RUNALL_JOINED="$(census_join "$ROOT/tests/run-all.sh")"
  repo="$d/repo"; mkdir -p "$repo/tests"
  git -C "$repo" init -q 2>/dev/null
  printf 'a\n' > "$repo/tests/check-hat.sh"; printf 'a\n' > "$repo/tests/check-gates.sh"; printf 'a\n' > "$repo/tests/run-all.sh"
  git -C "$repo" add -A && git -C "$repo" -c user.email=probe@sdd -c user.name=probe -c commit.gpgsign=false commit -qm base \
    && git -C "$repo" tag base || { echo "  SELFTEST FAIL  touched: the fixture repo could not be built" >&2; return 1; }
  printf 'b\n' >> "$repo/tests/check-hat.sh"; printf 'b\n' >> "$repo/tests/run-all.sh"
  git -C "$repo" -c user.email=probe@sdd -c user.name=probe -c commit.gpgsign=false commit -qam hat && git -C "$repo" tag hat
  touched_select "$repo" base..hat >/dev/null 2>&1 || rc=$?
  [ "$rc" = 0 ] && [ "${TOUCHED_SLUGS[*]-}" = 'HAT_A HAT_B' ] \
    || { echo "  SELFTEST FAIL  touched: a diff of check-hat.sh selected '${TOUCHED_SLUGS[*]-}' (rc $rc), expected 'HAT_A HAT_B'" >&2; return 1; }
  [ "${TOUCHED_OTHER[*]-}" = 'tests/run-all.sh' ] \
    || { echo "  SELFTEST FAIL  touched: run-all.sh, which no mutant names as killer, was not named for the catalogue: '${TOUCHED_OTHER[*]-}'" >&2; return 1; }
  [ "$TOUCHED_NOJOIN|$TOUCHED_UNMAPPED" = '1|1' ] \
    || { echo "  SELFTEST FAIL  touched: killers that join nothing and slugs outside the map were counted '$TOUCHED_NOJOIN|$TOUCHED_UNMAPPED', expected '1|1'" >&2; return 1; }
  printf 'c\n' >> "$repo/tests/check-gates.sh"
  touched_select "$repo" hat >/dev/null 2>&1
  [ "${TOUCHED_SLUGS[*]-}" = 'GATES_A' ] \
    || { echo "  SELFTEST FAIL  touched: a single revision did not read the working tree: selected '${TOUCHED_SLUGS[*]-}', expected 'GATES_A'" >&2; return 1; }
  # A killer sensor the diff touched and the tree no longer has (deleted or renamed): its mutants
  # cannot run against it, so they are not selected and the path is named — never a control run
  # that dies on the missing file and blames the copy (final review of the branch).
  rm -f "$repo/tests/check-hat.sh"
  touched_select "$repo" base..hat >/dev/null 2>&1
  [ "${TOUCHED_SLUGS[*]-}|${TOUCHED_GONE[*]-}" = '|tests/check-hat.sh' ] \
    || { echo "  SELFTEST FAIL  touched: a deleted killer sensor selected '${TOUCHED_SLUGS[*]-}' and named gone '${TOUCHED_GONE[*]-}', expected nothing and 'tests/check-hat.sh'" >&2; return 1; }
  rc=0; touched_select "$repo" no-such-rev >/dev/null 2>&1 || rc=$?
  [ "$rc" = 2 ] || { echo "  SELFTEST FAIL  touched: a revision that does not resolve answered rc $rc, expected 2" >&2; return 1; }
  # A revision that looks like an OPTION is a revision, never an option to git (final review of the
  # branch): `--output=<file>` used to create the file and answer "0 selected", rc 0.
  rc=0; touched_select "$repo" "--output=$d/injected" >/dev/null 2>&1 || rc=$?
  { [ "$rc" = 2 ] && [ ! -e "$d/injected" ]; } \
    || { echo "  SELFTEST FAIL  touched: a revision spelled like an option answered rc $rc$([ -e "$d/injected" ] && echo ', and git wrote the file it named')" >&2; return 1; }
  KILLER=(); rc=0; touched_select "$repo" base..hat >/dev/null 2>&1 || rc=$?
  [ "$rc" = 2 ] || { echo "  SELFTEST FAIL  touched: an empty map answered rc $rc, expected 2 — never '0 selected'" >&2; return 1; }
  # The verdict, over rc files whose answer is known: a mutant its killer no longer catches is LOST,
  # named with the --only command that escalates it, and the run is red; every one caught is green.
  # The output is captured, never printed: its ok line is the one the real run prints.
  local out
  echo 1 > "$d/S1.rc"; echo 0 > "$d/S2.rc"; echo 2 > "$d/S3.rc"
  rc=0; out="$(touched_verdict "$d" S1 S2 2>&1)" || rc=$?
  { [ "$rc" = 1 ] && grep -qF -- '--only S2' <<< "$out" && grep -qF '1 of 2 selected' <<< "$out"; } \
    || { echo "  SELFTEST FAIL  touched: a lost mutant was not refused and named for --only (rc $rc): $out" >&2; return 1; }
  rc=0; out="$(touched_verdict "$d" S1 S3 2>&1)" || rc=$?
  { [ "$rc" = 0 ] && grep -qF 'touched: 2 of 2 selected mutant(s) still caught by their killer' <<< "$out"; } \
    || { echo "  SELFTEST FAIL  touched: two caught mutants did not read as 2 of 2 (rc $rc): $out" >&2; return 1; }
  return 0
}

# killers_selftest — where the killer map lives and how it is read and written (ADR 0021, decisions 1
# and 5), over a fixture repo with a linked worktree, a directory outside git and a shim of a git
# older than 2.31. (a) The root and the worktree resolve ONE map inside the git common dir, on the
# old git too, each with its own .sdd/cache map as the seed; a directory outside git keeps its
# .sdd/cache map. (b) The shared line wins over the seed's, and the seed fills the slugs the shared
# map does not know. (c) A write is a union read at write time: a slug of CATALOG takes this run's
# line or leaves the file, one outside it keeps the shared line or, failing it, the seed's; the seed
# is never rewritten. (d) The two names every reader uses were published for $ROOT before any mode
# reads them. KILLERS_FILE and LEGACY_KILLERS_FILE are locals below that, and every path (a)-(c)
# touches is under $WORK, so it never reads or writes the real map. Called beside touched_selftest,
# in every mode. Declared, not probed: that the --only, --touched and catalogue readers call
# load_killer_maps — they are mode code that runs after this, over the real map; the catalogue's
# `== killer map: N mutant(s) run their last killer first ==` line says what it read.
killers_selftest() {
  local real_map="$KILLERS_FILE" real_seed="$LEGACY_KILLERS_FILE"
  local d="$WORK/killers-selftest" repo wt plain common root_map got seed
  local KILLERS_FILE='' LEGACY_KILLERS_FILE=''
  local -A KILLER=() SECS=()
  local -a CATALOG=(A C)
  repo="$d/repo" wt="$d/wt" plain="$d/plain"
  mkdir -p "$repo" "$plain" "$d/oldgit" "$d/run"
  { git -C "$repo" init -q \
      && git -C "$repo" -c user.email=probe@sdd -c user.name=probe -c commit.gpgsign=false commit -q --allow-empty -m base \
      && git -C "$repo" worktree add -q "$wt"; } >/dev/null 2>&1 \
    || { echo "  SELFTEST FAIL  killers: the fixture repo and its linked worktree could not be built" >&2; return 1; }
  common="$(CDPATH='' cd "$repo/.git" && pwd -P)/sdd-mutation/killers.tsv"
  # (a)
  killers_paths "$repo"; root_map="$KILLERS_FILE"
  killers_paths "$wt"
  [ "$root_map|$KILLERS_FILE" = "$common|$common" ] \
    || { echo "  SELFTEST FAIL  killers: the root and its linked worktree resolved '$root_map' and '$KILLERS_FILE', expected one map in the git common dir, $common" >&2; return 1; }
  [ "$LEGACY_KILLERS_FILE" = "$wt/.sdd/cache/mutation-killers.tsv" ] \
    || { echo "  SELFTEST FAIL  killers: the worktree's seed resolved '$LEGACY_KILLERS_FILE', expected its own .sdd/cache map" >&2; return 1; }
  GIT_CEILING_DIRECTORIES="$d" killers_paths "$plain"
  [ "$KILLERS_FILE|$LEGACY_KILLERS_FILE" = "$plain/.sdd/cache/mutation-killers.tsv|$plain/.sdd/cache/mutation-killers.tsv" ] \
    || { echo "  SELFTEST FAIL  killers: a directory outside git resolved '$KILLERS_FILE' (seed '$LEGACY_KILLERS_FILE'), expected its own .sdd/cache map" >&2; return 1; }
  # The shim answers rev-parse the way a git older than 2.31 does — it echoes --path-format back and
  # exits 0 — and writes every rev-parse it answers to a trace, so the fallback is proven REACHED
  # (the plain --git-common-dir question), not only agreed with.
  { printf '#!/usr/bin/env bash\n'
    printf 'case " $* " in *" rev-parse "*) printf "%%s\\n" "$*" >> %q ;; esac\n' "$d/oldgit.trace"
    printf 'keep=(); echoed=()\n'
    printf 'for a in "$@"; do case "$a" in --path-format=*) echoed+=("$a") ;; *) keep+=("$a") ;; esac; done\n'
    printf 'for e in ${echoed[@]+"${echoed[@]}"}; do printf "%%s\\n" "$e"; done\n'
    printf 'exec %q "${keep[@]}"\n' "$(command -v git)"
  } > "$d/oldgit/git" && chmod +x "$d/oldgit/git"
  got="$( PATH="$d/oldgit:$PATH"; killers_paths "$repo"; printf '%s|' "$KILLERS_FILE"; killers_paths "$wt"; printf '%s' "$KILLERS_FILE" )"
  { [ "$got" = "$common|$common" ] && grep -qE 'rev-parse --git-common-dir$' "$d/oldgit.trace" 2>/dev/null; } \
    || { echo "  SELFTEST FAIL  killers: a git older than 2.31 resolved '$got' for the root and the worktree, expected '$common' twice through the fallback (trace: $(tr '\n' ';' < "$d/oldgit.trace" 2>/dev/null))" >&2; return 1; }
  # (b)
  killers_paths "$wt"
  mkdir -p "${KILLERS_FILE%/*}" "${LEGACY_KILLERS_FILE%/*}"
  printf 'A\tstep1\t10\n' > "$KILLERS_FILE"
  printf 'A\tstep9\t99\nB\tstep2\t20\n' > "$LEGACY_KILLERS_FILE"
  load_killer_maps
  got="${KILLER[A]:-}/${SECS[A]:-} ${KILLER[B]:-}/${SECS[B]:-}"
  [ "$got" = 'step1/10 step2/20' ] \
    || { echo "  SELFTEST FAIL  killers: shared {A step1 10} over the seed {A step9 99, B step2 20} read '$got', expected 'step1/10 step2/20'" >&2; return 1; }
  # (c) CATALOG=(A C): C killed by step3 in 30 s, A by nothing; the map before holds A and Z.
  printf 'A\tstep1\t10\nZ\tstep7\t70\n' > "$KILLERS_FILE"
  seed="$(cat "$LEGACY_KILLERS_FILE")"
  printf 'step3\n' > "$d/run/C.killer"; printf '30\n' > "$d/run/C.secs"
  write_killer_map "$d/run" \
    || { echo "  SELFTEST FAIL  killers: the union could not be written to $KILLERS_FILE" >&2; return 1; }
  got="$(LC_ALL=C sort "$KILLERS_FILE" 2>/dev/null | tr '\t\n' ' ;')"
  [ "$got" = 'B step2 20;C step3 30;Z step7 70;' ] \
    || { echo "  SELFTEST FAIL  killers: the write left '$got', expected 'B step2 20;C step3 30;Z step7 70;' — C from this run, A gone, Z from the shared map, B from the seed" >&2; return 1; }
  [ "$(cat "$LEGACY_KILLERS_FILE")" = "$seed" ] \
    || { echo "  SELFTEST FAIL  killers: the write rewrote the seed $LEGACY_KILLERS_FILE" >&2; return 1; }
  # (d)
  killers_paths "$ROOT"
  [ "$real_map|$real_seed" = "$KILLERS_FILE|$ROOT/.sdd/cache/mutation-killers.tsv" ] \
    || { echo "  SELFTEST FAIL  killers: the readers were handed '$real_map' (seed '$real_seed'), expected the resolution of $ROOT, '$KILLERS_FILE'" >&2; return 1; }
  return 0
}

if ! order_selftest; then
  echo "the killer map or the launch order does not measure what it claims — refusing to schedule mutants with it" >&2
  exit 1
fi
if (: & wait -n) 2>/dev/null && ! pool_selftest; then
  echo "the pool does not stop on a failed control or keep to its slots — refusing to schedule mutants with it" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Catalogue
#
# Mutation idiom: find the line by a UNIQUE anchor and touch only that line. If the anchor
# disappears in a refactor, the `cmp` below reports "did not apply" instead of scoring a point — a
# mutation that does not sabotage is the decorative assertion this file exists to hunt, one level
# up. Anchor on CODE, never on prose: prose gets translated, code does not.
#
# Name: mut_<GATE>_<slug> for a gate — `sdd health` greps exactly that prefix to demand one
# mutation per gate, so changing it there blinds health. Everything else is named after the
# COMMAND or helper it sabotages (RUN_, PRE_, RETRY_, APPROVE_, AUTONOMY_, FRONTMATTER_): the
# prefix is where to look when a mutant survives, and "not a gate" is not a place.
# ---------------------------------------------------------------------------

# An approval from a different draft cannot certify this plan. A missing proof must hold PLAN.
mut_PLAN_readback_ignored() {
  sed -i '/^gate_PLAN() {/,/^}/ s@^  plan_readback_ready || return 1$@  :@' "$1"
}

mut_RUN_codex_turn_limit_unpassed() {
  sed -i 's/^      --max-turn-seconds "\$CODEX_MAX_TURN_SECONDS")$/      )/' "$1"
}

# A new approval with no frontmatter marker skips the anchor receipt.
mut_APPROVE_plan_anchor_marker_opt_out() {
  sed -i '/^plan_anchor_action() {$/a\  if [ "$1" = record ] \&\& ! frontmatter_has "$MISSION_DIR/00-missao.md" plan_anchors; then return 0; fi' "$1"
}

# Approval still records the local anchors, but the launch stops consulting them.
mut_EXEC_plan_anchor_drift_ignored() {
  sed -i '/^plan_anchor_action() {$/a\  [ "$1" = record ] || return 0' "$1"
}

mut_PLAN_empty_approval() {   # accepts an empty `aprovacao:` — an unapproved plan becomes runnable
  sed -i 's/^    auto)          : ;;/    auto)          : ;;\n    "")            : ;;/' "$1"
}

# Blinds the kit to where the plan came from: `aprovacao: auto` next to a 05-verdict.md passes
# again, so a plan the kit wrote about itself certifies its own homework and `sdd run` spends a
# whole pipeline on it. Anchored on the marker's filename inside the condition — the one token that
# cannot survive a rewrite of this branch, and the only thing gate_KAIZEN and gate_PLAN agree on.
#
# It sabotages the DEFINITION, which since the F1 fix is shared: the predicate answers "no" to both
# readers at once, so gate_PLAN stops refusing AND cmd_approve goes back to reading the born plan's
# `auto` as an approval. That is the point — the two readers agreeing wrongly is the state this
# function exists to make impossible, and a mutant that killed only the gate's call would leave the
# other reader's assertion green and credit this entry for half a measurement.
mut_PLAN_kaizen_born_blind() {
  sed -i 's|^    && \[ -f "\$MISSION_DIR/05-verdict.md" \]$|    \&\& false|' "$1"
}

# Strips the remedy from the ORDINARY refusal: a plan whose `aprovacao:` is empty — the state every
# human-approved plan starts in, so the common stall and not the exotic one — is handed the SHAPE to
# type into the frontmatter and never the command that types it. No gate opens that should not and
# nothing fails; the runner simply goes back to sending the human to an editor, which is the failure
# `sdd approve` was built to end and which the sibling branch three lines below already refuses to
# commit. The expensive shape again: not a command that breaks, a door whose handle is invisible.
#
# ADDRESSED to the line rather than anchored on the bare command name: `sdd approve $MISSION`
# appears twice in gate_PLAN — here and in the kaizen-born refusal — and an unaddressed
# substitution would gut both while wearing this entry's name, when mut_PLAN_kaizen_born_blind
# already owns the other one. What has to die is the `unapproved plan is told` pair and only it, so
# every kaizen-born assertion stays green and the score credits this entry for the common stall.
mut_PLAN_remedy_unnamed() {
  sed -i '/00-missao.md has/ s@: run .sdd approve \$MISSION.@@' "$1"
}

# Gap 2 of portability: with JIRA off, the plan stops being asked for its branch. The TICKET phase
# that wrote `branch:` is skipped, ensure_mission_branch reads empty or `<…>` as a no-op, and every
# phase of a new repo commits into its `main` by omission — which is what this rule exists to end.
mut_PLAN_branch_unasked() {
  sed -i '/^gate_PLAN() {/,/^}/ s@^  if \[ "$JIRA_ENABLED" != "true" \].*; then$@  if false; then@' "$1"
}

# The gate stops checking that the branch born in this phase reached the artifact the runner reads.
# `ensure_mission_branch` looks at `branch:` in 00-missao.md and nowhere else, so a name recorded
# only in 10-ticket.md leaves every later phase running on whatever branch the human was standing
# on — the SQ-97 shape, five phases into another PR's branch. The fixture carries both worlds
# (placeholder ⇒ refuse, written back ⇒ pass), so a gate that simply refused every TICKET would
# not survive either.
mut_TICKET_branch_writeback_blind() {
  sed -i '/^gate_TICKET()/,/^}/ s@tbranch="\$(frontmatter "\$t" branch)"@tbranch=""@' "$1"
}

mut_TICKET_no_sprint() {      # stops requiring `sprint:` — a card in the backlog is invisible work
  sed -i "s|.*if ! grep -qiE '\^sprint:.*|  if false; then|" "$1"
}
# Issue #205, TICKET's half: past the `blocked` arm only `done` may read as success. Neutered, a
# `BLOCKED` ticket (or one with no status line) passes on its filled issue and sprint.
mut_TICKET_status_enum_open() {
  sed -i '/^gate_TICKET() {/,/^}/ s|^  if \[ "$st" != "done" \]; then$|  if false; then|' "$1"
}

mut_EXEC_done_without_commit() {  # accepts a 'done' increment with commit '—' — label becomes artifact
  sed -i 's|.*\[ "\$commit" = "—" \].*|        if false; then|' "$1"
}

mut_EXEC_orphan_commit() {    # back to `cat-file -e`: a loose object passes as a commit in history
  # RANGE-ADDRESSED because the unaddressed pattern also matched PROSE: the sentence explaining the
  # rule inside the TODO.md seed cmd_install writes (bin/sdd:1967). This file's own header forbids
  # exactly that — anchor on CODE, never on prose, because prose gets reworded and code does not.
  sed -i '/^gate_EXEC() {/,/^}/ s|.*git merge-base --is-ancestor.*|        if false; then|' "$1"
}

# The checkpoint parser goes back to a raw split on "|". A Check cell carrying the GFM escape `\|`
# shifts every column after it one to the left, so Status is read out of the CHECK cell and an
# increment written `done` is refused as `invalid status` — a phase blocked for a reason nobody
# wrote. Anchored on the FUNCTION range, which is what keeps it distinct from the
# `mut_REVIEW_escaped_pipe*` pair sabotaging the deliberately duplicated copy in gate_REVIEW.
mut_EXEC_escaped_pipe_blind() {
  sed -i '/^checkpoint_rows()/,/^}/ s|if (n > 0 && escaped_pipe(f\[n\]))|if (0)|' "$1"
}

# GFM's optional leading pipe (CodeRabbit review of PR #222): the row written without it is skipped
# again, and a pending increment vanishes from checkpoint_tally — gate_EXEC passes over it. Caught by
# `a pending row with no leading pipe keeps the phase in EXEC` in check-gates.sh.
mut_EXEC_pipeless_row_skipped() {
  sed -i '/^checkpoint_rows()/,/^}/ s@{ \$0 = "|" \$0 }@{ }@' "$1"
}
# The other direction: the blank line no longer ends the table, so a paragraph below it with five
# cells is read as an increment. Caught by the control beside it, `the same line below a blank line
# is a paragraph, not an increment`.
mut_EXEC_pipeless_reads_past_the_table() {
  sed -i '/^checkpoint_rows()/,/^}/ s@/\^\[ \\t\]\*\$/ { tbl = 0 }@/^[ \\t]*$/ { }@' "$1"
}

# Issue #224: a `|`-led row with fewer than five cells is dropped again, and the pending increment it
# carries vanishes from checkpoint_tally — gate_EXEC passes over it to QA. Caught by `a pending row
# with fewer than five cells keeps the phase in EXEC` in check-gates.sh.
mut_EXEC_short_row_skipped() {
  sed -i '/^checkpoint_rows()/,/^}/ s@if (n < 6) { if (!wide) next; @if (n < 6) { next; @' "$1"
}
# The other direction: every block counts as the checkpoint table, so a narrow table elsewhere in
# the file is padded into increments with no Status and gate_EXEC refuses a finished checkpoint.
# Caught by the control beside it, `a narrow table below the checkpoint's is no increment`.
mut_EXEC_short_row_reads_narrow_table() {
  sed -i '/^checkpoint_rows()/,/^}/ s@if (first) wide = (n >= 6)@if (first) wide = 1@' "$1"
}
# A short row with no leading pipe is skipped again (7th Codex review of PR #237), and the pending
# increment it carries goes past gate_EXEC to QA. Caught by `a pending row with no leading pipe and
# fewer than five cells keeps the phase in EXEC` in check-gates.sh — and by the glued-prose half of
# its differential, which the human ruled a row as GFM renders it.
mut_EXEC_short_bare_row_skipped() {
  sed -i '/^checkpoint_rows()/,/^}/ s@if (n < 6) { if (!wide) next; @if (n < 6) { if (!wide || bare) next; @' "$1"
}
# The padded row is refused, but as `invalid status ''` — a status nobody wrote — instead of by the
# missing cell. Caught by `the row with fewer than five cells is refused by name`.
mut_GATE_EXEC_empty_status_unnamed() {
  sed -i "/^gate_EXEC() {/,/^}/ s@^      '') GATE_EXEC_CELL=1\$@      __never__) GATE_EXEC_CELL=1@" "$1"
}

# The reviewer's increments vanish from the checkpoint: checkpoint_rows skips every `R<n>` row, so a
# round that found something hands nothing to EXEC and the B review keeps the ball in REVIEW — the
# REVIEW⇄EXEC loop of `20260901-o-revisor-so-acha` silently cut. Issue #111 measured that only two
# of the three R1 worlds in check-gates.sh see it; this mutant keeps both from being deleted.
mut_EXEC_rows_blind_to_review_increments() {
  sed -i '/^checkpoint_rows()/,/^}/ s/|| f\[2\] == "") next$/|| f[2] == "" || f[2] ~ \/^R[0-9]\/) next/' "$1"
}

# The three faces of the same three-character blindness: the separator-row skip goes back to the
# bare dashes, so a GFM alignment row (`|:---|:---:|`, what prettier and markdownlint write) stops
# being skipped and becomes DATA. One mutant per gate, because each one fails differently and a
# single one would leave the other two enforcement points free to rot: EXEC reads `:---:` as a
# status, REVIEW grades a criterion called `:`, DOCS reads `:---:` as a pending Status.
mut_EXEC_alignment_colon_blind() {
  sed -i '/^checkpoint_rows()/,/^}/ s@f\[2\] ~ /\^:?-+:?\$/@f[2] ~ /^-+$/@' "$1"
}

mut_REVIEW_alignment_colon_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s@crit ~ /\^:?-+:?\$/@crit ~ /^-+$/@' "$1"
}

mut_DOCS_alignment_colon_blind() {
  sed -i '/^docs_checklist_rows() {/,/^}/ { /function separator/ s@:?-+:?@-+@g; }' "$1"
}

# ⛔ with proposed text (ADR 0013): the one pending value with a way out, and each half of "only
# with its proposed text" has its own mutant — the requirement, the per-row reading, the section's
# end, and the loud pass that names what waits for the human.
mut_DOCS_blocked_rows_pass_without_proposal() {   # a ⛔ passes with no proposal at all
  sed -i '/^gate_DOCS() {/,/^}/ s@if \[ -n "\$missing" \]; then@if false; then@' "$1"
}
mut_DOCS_proposal_not_per_row() {                 # the marker's existence stands in for every row
  sed -i "/^gate_DOCS() {/,/^}/ s@grep -qF -- \"\$doc\" <<< \"\$proposed\"@grep -qF -- '<!-- sdd:proposed -->' \"\$d\"@" "$1"
}
mut_DOCS_blocked_rows_unnamed() {                 # the pass stops naming the ⛔ documents
  sed -i '/^gate_DOCS() {/,/^}/ s@apply the proposed text in the PR: \$named"@apply the proposed text in the PR"@' "$1"
}
mut_DOCS_proposal_runs_past_heading() {           # the proposed section runs to the end of the file
  sed -i '/^gate_DOCS() {/,/^}/ s@^        on && !fence && /^## / { on = 0 }$@@' "$1"
}
mut_DOCS_proposal_first_section_only() {          # the first heading ends the reading: one section
  sed -i '/^gate_DOCS() {/,/^}/ s@^        on && !fence && /^## / { on = 0 }$@        on \&\& !fence \&\& /^## / { exit }@' "$1"
}
mut_DOCS_proposal_fence_blind() {                 # a `## ` inside a code fence ends the section
  sed -i '/^gate_DOCS() {/,/^}/ s@^        on && !fence && /^## / { on = 0 }$@        on \&\& /^## / { on = 0 }@' "$1"
}
mut_DOCS_doc_needs_no_name() {                    # `—` or an empty cell is a document name again
  sed -i '/^gate_DOCS() {/,/^}/ s@if \[\[ "\$doc" =~ \[\[:alnum:\]\] \]\] &&@if [ -n "$doc" ] \&\&@' "$1"
}
# The marker is a LINE outside a fence (codereview of 2026-09-28): one mutant per half.
mut_DOCS_marker_unanchored() {                    # the marker quoted in a table cell opens a section
  sed -i '/^gate_DOCS() {/,/^}/ s@/^\[\[:space:\]\]\*<!-- sdd:proposed -->\[\[:space:\]\]\*\$/@/<!-- sdd:proposed -->/@' "$1"
}
mut_DOCS_marker_in_fence() {                      # an example of the marker inside a fence counts
  sed -i '/^gate_DOCS() {/,/^}/ s@^        !fence && /^\[\[:space:\]\]\*<!-- sdd:proposed@        /^[[:space:]]*<!-- sdd:proposed@' "$1"
}
# The checklist marker and the proposal marker select different parts of the report.
mut_DOCS_checklist_marker_ignores_column() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@/\^ ? ? ?<!-- sdd:docs-checklist@/<!-- sdd:docs-checklist@' "$1"
}
mut_DOCS_checklist_marker_ignores_suffix() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@-->\[ \\t\]\*\\r?\$/@-->/@' "$1"
}
mut_DOCS_checklist_marker_requires_lf() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@-->\[ \\t\]\*\\r?\$/@-->[ \\t]*$/@' "$1"
}
mut_DOCS_checklist_marker_repeats_accepted() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/")" -gt 1 \]; then/")" -gt 99 ]; then/' "$1"
}
mut_DOCS_checklist_marker_repeats_whole_line_only() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/grep -cF -- /grep -cxF -- /' "$1"
}
mut_DOCS_checklist_marker_blank_breaks() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/^        if (blank) {$/        if (blank \&\& marked > 1) {/' "$1"
}
mut_DOCS_checklist_marker_searches_later() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/^            if (names != 1) broken = 1$/            if (names != 1) marked = 0/' "$1"
}
mut_DOCS_marked_checklist_separator_accepts_text() {
  sed -i '/^docs_checklist_rows() {/,/^}/ { /if (marked == 2 .*separator(text)) broken = 1/d; }' "$1"
}
mut_DOCS_marked_checklist_separator_width_ignored() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/(marked > 1 \&\& width != header_width)/(marked > 2 \&\& width != header_width)/' "$1"
}
mut_DOCS_checklist_marker_column_zero_only() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@/\^ ? ? ?<!-- sdd:docs-checklist@/^<!-- sdd:docs-checklist@' "$1"
}
mut_DOCS_checklist_marker_suffix_exact() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@-->\[ \\t\]\*\\r?\$/@-->\\r?$/@' "$1"
}
mut_DOCS_marked_checklist_blank_not_recorded() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/if (marked == 4) marked = 5/if (0) marked = 5/' "$1"
}
mut_DOCS_marked_checklist_split_accepted() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/^          if (row) broken = 1$/          if (0) broken = 1/' "$1"
}
mut_DOCS_checklist_rows_before_marker_dropped() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/{ marked = 1; col = 0; next }/{ marked = 1; col = 0; out = ""; next }/' "$1"
}
mut_DOCS_checklist_list_table_ignored() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/^      { text = \$0; sub([^;]*;/      { text = $0;/' "$1"
}
mut_DOCS_checklist_reads_first_table_only() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/^      !row { col = 0; next }$/      !row { if (col) exit; next }/' "$1"
}
mut_DOCS_marked_checklist_blank_inside_accepted() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/if (marked == 2 || marked == 3) broken = 1/if (0) broken = 1/' "$1"
}
mut_DOCS_marked_checklist_without_rows_accepted() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/(marked \&\& marked < 4)/(marked \&\& marked < 3)/' "$1"
}
mut_DOCS_marked_checklist_row_prefix_optional() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@\$0 !~ /\^ ? ? ?\\|/ || @@' "$1"
}
mut_DOCS_marked_checklist_row_width_ignored() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/(marked > 1 \&\& width != header_width)/(marked == 2 \&\& width != header_width)/' "$1"
}
mut_DOCS_marked_checklist_duplicate_status_accepted() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/if (names != 1) broken = 1/if (names < 1) broken = 1/' "$1"
}
mut_DOCS_marked_checklist_dash_status_skipped() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/after_header { after_header = 0; if (separator(text)) next }/{ if (separator(text) || fields[col] ~ \/^[ \\t]*:?-+:?[ \\t]*$\/) next }/' "$1"
}
mut_DOCS_marked_checklist_escaped_pipe_split() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/if (n > 0 && escaped_pipe(fields\[n\]))/if (0)/' "$1"
}
mut_DOCS_marked_checklist_backslash_parity_ignored() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/(length(s) - length(t)) % 2/length(s) - length(t)/' "$1"
}
mut_DOCS_marked_checklist_trailing_pipe_required() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s/return n - (fields\[n\] == "")/return n - 1/' "$1"
}
mut_DOCS_checklist_duplicate_reason_lost() {
  sed -i '/^gate_DOCS() {/,/^}/ s@^  if \[\[ "\$rows" == M.*; then$@  if false; then@' "$1"
}
mut_PR_checklist_duplicates_pass() {
  sed -i '/^gate_PR() {/,/^}/ { /^[[:space:]]*M\\|.*GATE_WHY=/d; }' "$1"
}
mut_WORKER_checklist_duplicates_pass() {
  sed -i '/^def docs_issue():/,/^try:/ { /if record.startswith("M|"):/,+1d; }' "$(dirname "$1")/sdd-worker"
}

# The fence closes only on its own delimiter (Codex on PR #176): one mutant per condition. Since
# #239 the conditions live ONCE, in FENCE_AWK, and each of these sabotages the three readers at
# once — caught by the gate_DOCS loop ("...not its own delimiter: tilde|shorter|info") and by the
# `fence: ` worlds of the two bug readers. The range is the awk function inside the string.
mut_FENCE_closes_on_other_char() {                # a ~~~ closes a ``` example
  sed -i '/^function fence_line(/,/^}/ s@else if (ch == fch && len >= flen@else if (len >= flen@' "$1"
}
mut_FENCE_closes_on_shorter() {                   # a ``` closes a ```` example
  sed -i '/^function fence_line(/,/^}/ s@else if (ch == fch && len >= flen && @else if (ch == fch \&\& @' "$1"
}
mut_FENCE_closes_with_info() {                    # a ```bash closes a ``` example
  sed -i '/^function fence_line(/,/^}/ s@ && l ~ /^\[ \\t\]\*(`+|~+)\[ \\t\\r\]\*\$/) fence = 0@) fence = 0@' "$1"
}
mut_FENCE_crlf_never_closes() {                   # a closing line ending in CR closes nothing
  sed -i '/^function fence_line(/,/^}/ s@(`+|~+)\[ \\t\\r\]\*\$/) fence = 0@(`+|~+)[ \\t]*$/) fence = 0@' "$1"
}
# Each reader keeps its own CALL of the fragment (decision 3 of #239): handed back the loose toggle
# it carried before, it alone reads a `~~~` inside a backtick fence as the close again.
mut_DOCS_fence_loose() {                          # gate_DOCS toggles on any fence line again
  sed -i '/^gate_DOCS() {/,/^}/ s@^        { fence_line(\$0) }$@        /^[[:space:]]*(```|~~~)/ { fence = !fence }@' "$1"
}
# A ⛔ is a boundary (codereview of 2026-09-28): one mutant for the refusal, one for its exception.
mut_DOCS_blocked_writable_passes() {              # a ⛔ on README.md waits for a human again
  sed -i '/^gate_DOCS() {/,/^}/ s@ && hat_path_allowed "\$doc" "\$writes"; then@ \&\& false; then@' "$1"
}
mut_DOCS_blocked_cell_not_split() {               # a ⛔ cell naming two documents reads as one name
  sed -i '/^docs_checklist_rows() {/,/^}/ s@nd = split(doc, docs, ",")@nd = split(doc, docs, "^$")@' "$1"
}
mut_DOCS_blocked_empty_cell_vanishes() {          # a ⛔ with an empty document cell prints no row
  sed -i '/^docs_checklist_rows() {/,/^}/ s@^          if (tag == "B" \&\& !printed) .*@          printed = printed@' "$1"
}
# Shapes of the drift table that held with nothing measuring them (review r4): one mutant each.
mut_DOCS_vs16_blind() {                           # ⛔ followed by VS16 reads as a pending Status
  sed -i '/^docs_checklist_rows() {/,/^}/ s@ || cell == "⛔\\357\\270\\217") {@) {@' "$1"
}
mut_DOCS_trailing_comma_is_a_name() {             # a stray comma in a ⛔ cell names an empty document
  sed -i '/^docs_checklist_rows() {/,/^}/ s@if (one != "") { out@if (1) { out@' "$1"
}
mut_DOCS_header_last_column_blind() {             # a Status in the last column, no trailing pipe, is missed
  sed -i '/^docs_checklist_rows() {/,/^}/ s@^        for (i = 2; i <= width; i++) {$@        for (i = 2; i < width; i++) {@' "$1"
}
mut_DOCS_header_markup_blind() {                  # a `**Status**` header is not the Status column
  sed -i '/^docs_checklist_rows() {/,/^}/ s@"", cell); gsub(/\[\*`\]/, "", cell)$@"", cell)@' "$1"
}
mut_DOCS_no_status_column_complete() {            # a table with no Status column reads as complete
  sed -i '/^docs_checklist_rows() {/,/^}/ s@if (!found || broken || @if (broken || @' "$1"
}
mut_DOCS_empty_status_skipped() {                 # an empty Status cell is skipped as done
  sed -i '/^docs_checklist_rows() {/,/^}/ s@^        if (cell == "") { out = @        if (cell == "" \&\& raw == "") next; if (cell == "") { out = @' "$1"
}
mut_DOCS_blocked_claude_refused() {               # a ⛔ on .claude/ inside writes: is refused too
  sed -i '/^gate_DOCS() {/,/^}/ s@ && \[\[ "\$doc" != .claude/\* \]\] && @ \&\& @' "$1"
}

# The gate stops telling "the suite is red" from "the suite is red over work nobody committed", so
# cmd_run's second Jidoka never fires and the runner opens another EXEC session against the same
# uncommitted tree — about US$ 25 a lap, with no end condition, because state_fingerprint does not
# read the working tree and `attempts` restarts on every `sdd run`. `:` and not the whole branch, so
# the GATE_WHY and the `return 1` stay: a mutant that also stopped failing would be caught by the
# older red-suite assertion instead, and would score this point for the wrong reason.
mut_EXEC_dirty_tree_as_red() {
  sed -i '/^gate_EXEC()/,/^}/ s@^      GATE_EXEC_DIRTY=1$@      :@' "$1"
}

# checkpoint_rows stops stripping backticks from the Commit cell. `` `abc1234` `` renders exactly like
# the bare hash, and the gate hands it to `git cat-file`, which answers "does not exist": the phase
# stays EXEC with nothing left to execute, and the runner buys sessions for it (issue #55).
mut_GATE_EXEC_backtick_kept() {
  sed -i '/^checkpoint_rows() {/,/^}/ { /^      gsub(\/`\/, "", f\[6\])$/d }' "$1"
}

# The not-a-SHA branch of gate_EXEC goes: `commit abc1234` falls through to `git cat-file` and is
# told it "does not exist", which sends the reader after a lost commit instead of at the cell.
mut_GATE_EXEC_not_a_sha_silent() {
  sed -i '/^gate_EXEC() {/,/^}/ s@^        if ! \[\[ "\$commit" =~ .*\]\]; then$@        if false; then@' "$1"
}

# cmd_run stops writing the PHASE line: the journal goes back to saying only `rc=0` once the
# session ends, which reads as success over a session that had nothing to do (issue #56).
mut_RUN_phase_reason_unlogged() {
  sed -i '/^cmd_run() {/,/^}/ s@^        pipeline_log_line .*  PHASE  \$phase  reason=.*$@        :@' "$1"
}

# cmd_run goes back to deriving through a command substitution. The reason dies with the subshell
# (the PHASE line carries `reason=""`) and so does the run_check_cmd memo, so the parent's own
# gate_EXEC runs TEST_CMD again over the same epoch.
mut_RUN_derive_in_subshell() {
  sed -i '/^cmd_run() {/,/^}/ { /^      derive_phase$/d; s@^      phase="\$CURRENT_PHASE"$@      phase="$(current_phase)"@ }' "$1"
}

# The boot prompt stops saying why the phase was opened. The session is back to looking for "the
# first pending" with no reason in hand, which is how the no-op commit of issue #54 was born.
# Since item H of TODO.md the leftovers block rides on the same line; the mutant drops the reason
# and keeps the block, which is what it always sabotaged.
mut_BOOT_reason_dropped() {
  sed -i '/^boot_prompt() {/,/^}/ s@^\$why_line\$leftover_block\$(green_suite_note "\$step")\$(fix_places_note "\$step")$@$leftover_block$(green_suite_note "$step")$(fix_places_note "$step")@' "$1"
}

# The boot stops naming the suite the gate has just run green, and EXEC and QA run it again.
mut_BOOT_green_suite_dropped() {
  sed -i '/^boot_prompt() {/,/^}/ s@^\$why_line\$leftover_block\$(green_suite_note "\$step")\$(fix_places_note "\$step")$@$why_line$leftover_block$(fix_places_note "$step")@' "$1"
}

# The boot loses the advisory, or counts a place one fix item touched as repeated.
mut_BOOT_fix_places_dropped() {
  sed -i '/^boot_prompt() {/,/^}/ s@\$why_line\$leftover_block\$(green_suite_note "\$step")\$(fix_places_note "\$step")$@$why_line$leftover_block$(green_suite_note "$step")@' "$1"
}

mut_BOOT_fix_places_single_counts() {
  sed -i '/^fix_places_note() {/,/^}/ s@^        if (count\[place\] >= 2) {$@        if (count[place] >= 1) {@' "$1"
}

# A red suite is named green: the session starts on a broken tree and is told it has a baseline.
mut_BOOT_green_suite_red_counts() {
  sed -i 's@^  if \[ "\$rc" = 0 \] && \[ -n "\$clean_before" \] &&@  if [ -n "$clean_before" ] \&\&@' "$1"
}

# A suite that ran over uncommitted work and put the tree back is named as a suite of the commit.
mut_BOOT_green_suite_dirty_before() {
  sed -i 's@GREEN_SUITE_HEAD="" clean_before="\$(clean_head)"; fi$@GREEN_SUITE_HEAD="" clean_before="$(git -C "$REPO_ROOT" rev-parse HEAD)"; fi@' "$1"
}

# The reader no longer compares: a suite that moved HEAD, or left the tree dirty, is still quoted.
mut_BOOT_green_suite_uncompared() {
  sed -i '/^green_suite_note() {/,/^}/ s@ && \[ "\$(clean_head)" = "\$GREEN_SUITE_HEAD" \] || return 0$@ || return 0@' "$1"
}

# Every phase reads it, even phases that do not use the suite as their baseline.
mut_BOOT_green_suite_every_phase() {
  sed -i '/^green_suite_note() {/,/^}/ s@^  case "\$1" in EXEC|QA|QA:\*|REVIEW) ;; \*) return 0 ;; esac$@  :@' "$1"
}

# REVIEW loses the note and repeats the suite that just ran green.
mut_BOOT_green_suite_review_dropped() {
  sed -i '/^green_suite_note() {/,/^}/ s@EXEC|QA|QA:\*|REVIEW)@EXEC|QA|QA:*)@' "$1"
}

# The worker runs the suite but no longer passes the note to the reviewer.
mut_RUN_review_suite_note_dropped() {
  sed -i '/^review_suite_produce() {/,/^}/ s@^  green_suite_note REVIEW$@  :@' "$1"
}

# Door 1 of no-work goes: cmd_run derives EXEC over an unreadable cell and buys the session, whose
# no-op commit moves HEAD and buys the next — the incident of issues #54/#55, to the budget ceiling.
mut_RUN_no_work_door1_blind() {
  sed -i '/^cmd_run() {/,/^}/ s@^      if no_work_escalation "\$phase"; then return 3; fi$@      :@' "$1"
}

# Door 3 of no-work goes: `sdd retry` writes its intervention note and opens a fresh session over a
# checkpoint cell no session can read.
mut_RETRY_no_work_blind() {
  sed -i '/^cmd_retry() {/,/^}/ s@^  if no_work_escalation "\$phase"; then return 3; fi$@  :@' "$1"
}

# gate_EXEC stops arming the cell marker: every refusal still happens with its own reason, but the
# no-work guard, which reads the MARKER and never the text, is blind at every door.
mut_EXEC_cell_marker_never_armed() {
  sed -i '/^gate_EXEC() {/,/^}/ s@GATE_EXEC_CELL=1@GATE_EXEC_CELL=0@g' "$1"
}

# Form (a) of no-work never matches: a no-op commit moves HEAD, the lap is bought again with the
# same reason, and the loop runs until the phase ceiling — the incident's pending-row variant.
mut_RUN_no_work_same_reason_blind() {
  sed -i '/^no_work_check() {/,/^}/ s@\[ "\$prev" = "\$why" \]@[ "$prev" = "#never" ]@' "$1"
}

# Door 2 of no-work goes: `sdd run --phase EXEC` over an unreadable cell buys the inline retry after
# a first session that moved nothing, and the pair ends as no-progress two sessions later.
mut_RUN_no_work_door2_blind() {
  sed -i '/^cmd_run() {/,/^}/ s@^    if no_work_escalation "\$phase"; then return 3; fi$@    :@' "$1"
}

# Form (a) keyed on the phase instead of the step — the key the human rejected on 2026-09-22: QA
# with an interface says "missing 30-handoff-qa.md" after QA:plan and QA:exec alike, so every
# healthy QA stops as no-work before its walk.
mut_RUN_no_work_keyed_on_phase() {
  sed -i '/^cmd_run() {/,/^}/ s@^      step="\$(phase_step "\$phase")"$@      step="$phase"@' "$1"
}

# Form (a) reads the lap after a session cut by its budget: a session that committed half an
# increment and hit `error_max_budget_usd` makes the next lap "the same reason twice", and the line
# stops as no-work over a run that was progressing.
mut_RUN_no_work_after_budget_cut() {
  sed -i '/^cmd_run() {/,/^}/ s@ \&\& \[ "\$SESSION_BUDGET_CUT" != "1" \]@@' "$1"
}

mut_EXEC_ignores_TEST_CMD() { # discards the suite's rc — the gate stops measuring TEST_CMD
  sed -i 's|.*run_check_cmd "\$TEST_CMD" "gate-exec-test".*|  if false; then|' "$1"
}

# Item 5 of L3 (20261121-l3-gates-do-fim-da-linha): the arm of rc 126/127 reads red again — a
# TEST_CMD that never started is reported as a suite that failed, and a worktree with no .venv
# buys sessions against a suite that never ran.
mut_RUN_test_cmd_not_run_reads_red() {
  sed -i '/^test_cmd_red_why()/,/^}/ s|GATE_WHY="TEST_CMD did not run|GATE_WHY="TEST_CMD failed|' "$1"
}
# CodeRabbit 4654284445 and 4654284448 on PR #458: a 126/127 with no output at all reads as a suite
# that did not run again (no shell message is no evidence of one), and a suite that STARTED and then
# stopped on a command skips the dirty-tree stop again, buying a session over the same dirty tree.
mut_RUN_test_cmd_silent_reads_not_run() {
  sed -i '/^test_cmd_red_why()/,/^}/ s|^      if \[ "\${printed:-0}" -gt 0 \]; then$|      if true; then|' "$1"
}
mut_RUN_test_cmd_started_skips_dirty() {
  sed -i '/^test_cmd_red_why()/,/^}/ { /GATE_WHY="TEST_CMD stopped on a command/ { n; s|^          return 1$|          return 0| } }' "$1"
}
# Codex P2 on PR #458: a suite read as did-not-run skips the dirty-tree stop again (a log of one
# line is a heuristic, and a silent first step leaves the same line), so a session opens over the
# dirty tree; and the sentence of that stop forgets the two readings cannot be told apart.
mut_RUN_test_cmd_not_run_skips_dirty() {
  sed -i '/^gate_EXEC()/,/^}/ s|^      \[ -z "\$exec_dirty" \] \|\| GATE_EXEC_DIRTY=1$|      :|' "$1"
}
mut_RUN_test_cmd_not_run_dirty_unsaid() {
  sed -i '/^test_cmd_red_why()/,/^}/ s|^        if \[ "\${1:-}" = dirty \]; then$|        if false; then|' "$1"
}

# Historical bug 1 (SQ-97 pilot, ~US$ 15 a round): the skill emits
# `- **Started:** <ts> · **Status:** in-progress`, and the gate required `**Status:**` to OPEN the
# line. It never matched; the runner re-ran qa-execution forever.
mut_QA_status_line_start() {
  sed -i "s|.*grep -qE '\^\[\[:space:\]\]\*-\.\*\\\\\*\\\\\*Status.*|  grep -qE '^\\\\*\\\\*Status:\\\\*\\\\*[[:space:]]*closed' \"\$report\"|" "$1"  # sdd-pipefail-waiver: sed s|…|…| delimiter, not a pipe
}

# Loose enum: the `closed` has to come right after `**Status:**`. With `.*closed` the template
# legend (`<!-- in-progress | closed -->`) matches, and a report still IN PROGRESS passes.
mut_QA_status_enum_loose() {
  sed -i "s|.*grep -qE '\^\[\[:space:\]\]\*-\.\*\\\\\*\\\\\*Status.*|  grep -qE '\\\\*\\\\*Status:\\\\*\\\\*.*closed' \"\$report\"|" "$1"  # sdd-pipefail-waiver: sed s|…|…| delimiter, not a pipe
}

# Issue #205: the handoff's `status:` enum. Past the `blocked` arm, only `done` and `skipped`
# can pass the freshness checks. With this guard disabled, the template's literal
# `<done | blocked | skipped>`, `BLOCKED` and a missing line all pass the guard as `done`.
mut_QA_handoff_status_enum_open() {
  sed -i '/^gate_QA() {/,/^}/ s|^  if \[ "$st" != "done" \] \&\& \[ "$st" != "skipped" \]; then$|  if false; then|' "$1"
}

# Same family, in the bug registry: with `.*open` the legend
# `<!-- open | fixed | verified | wont-fix | invalid -->` matches, and a `wont-fix` bug (a human
# decision, not a blocker) starts blocking the phase.
mut_QA_bug_enum_loose() {
  sed -i "s|\[\[:space:\]\]+open'|.*open'|" "$1"
}

mut_QA_matrix_pending() {     # ignores a 'Pending' matrix row — an unwalked journey passes
  # Anchored on the `if grep -qE` line alone: since the Pending rows are COUNTED for the reason
  # (PR #57 review), a second line carries the same regex, and the unanchored spelling turned both
  # into `if false; then` — invalid bash, which the catalogue scored as a survivor.
  sed -i '/^gate_QA() {/,/^}/ s|^    if grep -qE .*Pending\[\[:space:\]\]\*.*|    if false; then|' "$1"
}

mut_QA_bug_open() {           # ignores a bug with Status: open in the registry
  sed -i 's|.*\[ "\$openbugs" -gt 0 \].*|  if false; then|' "$1"
}

# WHOSE report (ADR 0013): the QA report the mission branch ADDED, not the newest in the tree. One
# mutant per reader and one per half of the rule. Measured in SQ-146, where the newest report was
# SQ-143's and the QA skills never ran.
mut_QA_report_not_mission_bound() {           # Anchor 1 back on the newest report in the tree
  sed -i '/^gate_QA() {/,/^}/ s@report="\$(mission_qa_report)"@report="$(latest_matching "$REPO_ROOT/$QA_DOCS_PATH/reports" "*.md")"@' "$1"
}
mut_QA_substep_report_not_mission_bound() {   # the sub-step back on the newest report in the tree
  sed -i '/^qa_substep() {/,/^}/ s@report="\$(mission_qa_report)"@report="$(latest_matching "$qa/reports" "*.md")"@' "$1"
}
# The route of a `qa: skipped` the plan declares (ADR 0018 §1): one mutant per half. Ignored, the
# sub-step answers exec with an interface again; loose, any value of the key skips a real QA, which
# only the misspelt control of check-dry-run.sh can see.
mut_QA_substep_skipped_ignored() {            # the declared skipped no longer routes to close
  sed -i '/^qa_substep() {/,/^}/ { /qa)" = skipped \]/d; }' "$1"
}
mut_QA_substep_skipped_loose() {              # any value of the qa: key routes to close
  sed -i '/^qa_substep() {/,/^}/ s@qa)" = skipped \]@qa)" != "" ]@' "$1"
}
# The retest (ADR 0018 §2): one mutant per half of "rewritten after the fix" and one for the path the
# sub-step reads; each dies on the world of check-dry-run.sh its comment names.
mut_QA_substep_retest_ignored() {             # a done F<n> no longer sends QA back to exec
  sed -i '/^qa_substep() {/,/^}/ { /qa_fix_ahead_of "\${report#/d; }' "$1"
}
mut_QA_fix_ahead_any_order() {                # any commit of the history carries the bytes (merge worlds)
  sed -i '/^qa_rewritten_after() {/,/^}/ s@--ancestry-path --parents "\$c\.\.HEAD"@--parents HEAD@' "$1"
}
mut_QA_fix_ahead_counts_merges() {            # the merge that brought the bytes counts as the rewrite
  sed -i '/^qa_rewritten_after() {/,/^}/ s@\[ "\$(wc -w <<< "\$rest")" -eq 1 \]; return$@return 0@' "$1"
}
mut_QA_fix_ahead_old_content_ok() {           # a pre-fix version restored after the fix reads as new
  sed -i '/^qa_rewritten_after() {/,/^}/ { /^  while read -r x; do$/,/--full-history/d; }' "$1"
}
mut_QA_fix_ahead_any_carrier() {              # past the merge, a later carrier of the bytes counts
  sed -i '/^qa_rewritten_after() {/,/^}/ s@\[ "\$(wc -w <<< "\$rest")" -eq 1 \]; return$@[ "$(wc -w <<< "$rest")" -eq 1 ] || continue; return 0@' "$1"
}
# K8 against the DOCS phase (ADR 0018 §4): one mutant per decision of the entry reader and per half
# of the key. Each was sabotaged on the prototype over this fixture's base and changed the phase in
# exactly the worlds of check-gates.sh its comment names (the `kaizen-log:` assertions).
mut_DOCS_k8_ignored() {                       # worlds 1–7, 9, 12, 14–16, 18, 19
  sed -i '/^gate_DOCS() {/,/^}/ s@^  if \[ "\$(frontmatter "\$MISSION_DIR/00-missao.md" kaizen_log)" != skipped \]; then$@  if false; then@' "$1"
}
mut_DOCS_k8_presence_is_enough() {            # the empty tree as the base: every line is new
  sed -i '/^gate_DOCS() {/,/^}/ s@-U1000000 "\$k8_b" "\$k8_tip"@-U1000000 4b825dc642cb6eb9a060e54bf8d69288fbee4904 "$k8_tip"@' "$1"
}
mut_DOCS_k8_reads_deleted_lines() {           # world 8: a deleted `-## ` splits the block
  sed -i '/^gate_DOCS() {/,/^}/ s@t != " " && t != "+" { next }@t != " " \&\& t != "+" \&\& t != "-" { next }@' "$1"
}
mut_DOCS_k8_heading_not_new() {               # worlds 4–7: a new citation in an old entry counts
  sed -i '/^gate_DOCS() {/,/^}/ s@t == "+" && hnew && cites_id@t == "+" \&\& cites_id@' "$1"
}
mut_DOCS_k8_cite_not_new() {                  # world 3: a renamed heading over an old citation counts
  sed -i '/^gate_DOCS() {/,/^}/ s@t == "+" && hnew && cites_id@hnew \&\& cites_id@' "$1"
}
mut_DOCS_k8_block_not_reset() {               # world 6: "new" leaks from one entry into the next
  sed -i '/^gate_DOCS() {/,/^}/ s@!fence && l ~ /^## / { hnew = (t == "+") }@!fence \&\& l ~ /^## / \&\& t == "+" { hnew = 1 }@' "$1"
}
mut_DOCS_k8_fence_blind() {                   # world 7: a heading inside a code fence opens a block
  sed -i '/^gate_DOCS() {/,/^}/ s@!fence && l ~ /^## /@l ~ /^## /@' "$1"
}
mut_DOCS_k8_cite_no_left_boundary() {         # world 9: `revisita-<id>` cites the mission
  sed -i '/^gate_DOCS() {/,/^}/ s@substr(s, p - 1, 1) !~ /\[A-Za-z0-9_-\]/ && @@' "$1"
}
mut_DOCS_k8_cite_no_right_boundary() {        # world 9: `<id>-extra` and `<id>s` cite the mission
  sed -i '/^gate_DOCS() {/,/^}/ s@ && substr(s, p + length(m), 1) !~ /\[A-Za-z0-9_-\]/@@' "$1"
}
mut_DOCS_k8_reads_head_off_branch() {         # the K8 head goes back to HEAD: a later branch is measured
  sed -i '/^gate_DOCS() {/,/^}/ s@^    k8_tip="\$(mission_tip)"$@    k8_tip="$(git -C "$REPO_ROOT" rev-parse HEAD)"@' "$1"
}
mut_DOCS_k8_gone_branch_refused() {           # an empty mission tip falls back to HEAD instead of skipping
  sed -i '/^gate_DOCS() {/,/^}/ s@^    \[ -z "\$k8_tip" \] || mapfile@    k8_tip="${k8_tip:-HEAD}"; mapfile@' "$1"
}
mut_DOCS_k8_cite_first_only() {               # world 10: the whole id after three longer ones is missed
  sed -i '/^gate_DOCS() {/,/^}/ s@while ((i@if ((i@' "$1"
}
mut_DOCS_k8_cite_unpadded() {                 # world 11: the mawk trap, an id at column 1 is refused
  sed -i '/^gate_DOCS() {/,/^}/ { /^ *s = " " s$/d; }' "$1"
}
mut_DOCS_k8_key_ignored() {                   # worlds 13 and 17: the key never dispenses
  sed -i '/^gate_DOCS() {/,/^}/ s@kaizen_log)" != skipped \]; then@kaizen_log)" != skipped ] || true; then@' "$1"
}
mut_DOCS_k8_key_loose() {                     # worlds 14 and 18: any non-empty value dispenses
  sed -i '/^gate_DOCS() {/,/^}/ s@kaizen_log)" != skipped \]; then@kaizen_log)" = "" ]; then@' "$1"
}
# D17: the mission id grammar of resolve_mission, the slashes mission_id strips, and the K8 reader
# that looks for the id instead of the argument.
mut_RUN_mission_id_unchecked() {              # any directory name resolves as a mission (mission-id: 1–3)
  sed -i '/^resolve_mission() {/,/^}/ { /=~ \$MISSION_ID_RE \]\] || die/d; }' "$1"
}
mut_RUN_mission_id_slashes_kept() {           # `/<mission>` and `<mission>/` keep their slashes (4, 5)
  sed -i '/^mission_id() {/,/^}/ { /^  while \[\[ \$id == /d; }' "$1"
}
mut_DOCS_k8_mission_arg_raw() {               # the K8 reader looks for `/<id>` (mission-id: 5)
  sed -i '/^gate_DOCS() {/,/^}/ s@SDD_K8_MISSION="\$(mission_id "\$MISSION")"@SDD_K8_MISSION="$MISSION"@' "$1"
}
# D20 adapted by D23: the base-branch refusal, one mutant per reader and one for the residue.
mut_PLAN_base_branch_k8_ignored() {           # gate_PLAN lets the base-branch promise through (base-branch: 1)
  sed -i '/^gate_PLAN() {/,/^}/ { /why="\$(k8_base_refusal)"/d; }' "$1"
}
mut_DOCS_base_branch_k8_ignored() {           # a forced DOCS lets it through (base-branch: 2)
  sed -i '/^gate_DOCS() {/,/^}/ { /k8_why="\$(k8_base_refusal)"/d; }' "$1"
}
mut_PLAN_base_branch_refuses_silence() {      # a plan WITHOUT the key is refused on the base: the whole suite
  sed -i '/^k8_base_refusal() {/,/^}/ { /^  frontmatter_has "\$m" kaizen_log || return 0$/d; }' "$1"
}
mut_QA_handoff_freshness_ignored() {          # a handoff older than the last done F<n> passes gate_QA
  sed -i '/^gate_QA() {/,/^}/ s@^  if \[ -n "\$ahead" \]; then$@  if false; then@' "$1"
}
mut_QA_fix_ahead_reads_the_directory() {      # the whole reports/ directory instead of the mission's report
  sed -i '/^qa_substep() {/,/^}/ s@qa_fix_ahead_of "\${report#"\$REPO_ROOT"/}"@qa_fix_ahead_of "$QA_DOCS_PATH/reports/"@' "$1"
}
mut_QA_review_records_reopen() {
  sed -i '/^qa_review_ahead_of() {/,/^}/ s@^[[:space:]]*candidate_scope+=(.*@        :@' "$1"
}
mut_QA_review_docs_subtree_ignored() {
  sed -i '/^qa_review_ahead_of() {/,/^}/ s@docs/\*\.md@docs/**@' "$1"
}
# The report is the mission's by three facts (review r4 of the codereview fixes rewrote the reader
# around them): the mission's COMMITS are HEAD --not the local and remote base; a NEW path is absent
# from the base tree; OWNERSHIP follows the rename chain. One mutant per rule and per read. The old
# `--diff-filter=AMR` mutant is gone: an edit of a base report is a path the base already has, so
# that sabotage changed nothing any world could see — the rule is held by the base-tree check, and
# the revert and `rm --cached` worlds are what kill its mutants.
mut_QA_report_ignores_untracked() {           # the report the skill left uncommitted stops counting
  sed -i '/^mission_qa_report() {/,/^}/ s@status --porcelain -z -uall@status --porcelain -z -uno@' "$1"
}
mut_QA_report_range_no_origin() {             # a base pulled from origin brings its reports along
  sed -i '/^mission_base_refs() {/,/^}/ s# "origin/\$DEFAULT_BRANCH"; do#; do#' "$1"
}
mut_QA_report_range_no_upstream() {           # a base pulled from the remote it tracks brings its reports
  sed -i '/^mission_base_refs() {/,/^}/ s# "\$DEFAULT_BRANCH@{upstream}"##' "$1"
}
mut_QA_report_no_base_fallback() {            # nothing to measure against: the whole history is the mission's
  sed -i '/^mission_qa_report() {/,/^}/ s%if \[ "\${#bases\[@\]}" -eq 0 \] \\$%if false \\%' "$1"
}
mut_QA_report_log_renamelimit_configurable() {    # diff.renameLimit reaches the replay again
  sed -i '/^mission_qa_report() {/,/^}/ s@ -c diff.renameLimit=0 diff-tree@ diff-tree@' "$1"
}
mut_QA_report_status_renamelimit_configurable() { # status.renameLimit reaches the tree read again
  sed -i '/^mission_qa_report() {/,/^}/ s@ -c status.renameLimit=0 status@ status@' "$1"
}
mut_QA_report_log_base_blind() {              # a commit that adds back a base report makes it the mission's
  sed -i '/^mission_qa_report() {/,/^}/ s#&& ! path_in_commits "\$a" \${bases\[@\]+"\${bases\[@\]}"}; then#; then#' "$1"
}
mut_QA_report_tree_base_blind() {             # an untracked or staged base report becomes the mission's
  sed -i "/^mission_qa_report() {/,/^}/ { /'?? '\\*|A?' '\\*|' A '\\*)/{n; s@if ! path_in_commits@if true || path_in_commits@} }" "$1"
}
mut_QA_report_staged_add_ignored() {          # the mission's report staged and not committed stops counting
  sed -i "/^mission_qa_report() {/,/^}/ s@'?? '\\*|A?' '\\*|' A '\\*)@'?? '*|' A '*)@" "$1"
}
mut_QA_report_intent_to_add_ignored() {       # the mission's report marked intent-to-add stops counting
  sed -i "/^mission_qa_report() {/,/^}/ s@'?? '\\*|A?' '\\*|' A '\\*)@'?? '*|A?' '*)@" "$1"
}
mut_QA_report_subdir_same_name() {            # a file one directory down stands in for the base report
  sed -i '/^mission_qa_report() {/,/^}/ s@\[ "\$REPO_ROOT/\$p" -ef "\$dir/\${p##\*/}" \]@[ -e "$dir/${p##*/}" ]@' "$1"
}
mut_QA_report_path_spelled_literally() {      # `./docs/qa/` no longer names the file git answers with
  sed -i '/^mission_qa_report() {/,/^}/ s@\[ "\$REPO_ROOT/\$p" -ef "\$dir/\${p##\*/}" \]@[ "$REPO_ROOT/$p" = "$dir/${p##*/}" ]@' "$1"
}
mut_QA_report_any_extension() {               # a .txt under reports/ becomes a report
  sed -i '/^mission_qa_report() {/,/^}/ s@^    case "\$p" in \*\.md) ;; \*) continue ;; esac$@    :@' "$1"
}
mut_QA_report_date_order() {                  # commits replayed by date: a skewed clock puts a rename first
  sed -i '/^mission_qa_report() {/,/^}/ s@rev-list --reverse --topo-order HEAD@rev-list --reverse HEAD@' "$1"
}
mut_QA_report_porcelain_log() {               # the commits read by porcelain, which honours log.showSignature
  sed -i '/^mission_qa_report() {/,/^}/ s@diff-tree --stdin -r -M -z --no-commit-id --name-status@log --stdin --no-walk=unsorted -M -z --format= --name-status@' "$1"
}
mut_QA_report_log_renames() {                 # the mission's report renamed in a commit stops counting
  sed -i '/^mission_qa_report() {/,/^}/ s@then owned\["\$b"\]=1; fi ;;@then :; fi ;;@' "$1"
}
mut_QA_report_status_renames() {              # the mission's report renamed in the index stops counting
  sed -i '/^mission_qa_report() {/,/^}/ s@&& \[ -n "\${owned\[\$b\]+x}" \]; then owned\["\${st:3}"\]=1; fi ;;@\&\& [ -n "${owned[$b]+x}" ]; then :; fi ;;@' "$1"
}
mut_QA_report_worktree_rename_ignored() {     # the mission's report renamed in the work tree stops counting
  sed -i "/^mission_qa_report() {/,/^}/ s@R?' '\\*|' R '\\*)@R?' '*)@" "$1"
}
mut_QA_report_log_rename_owns_any() {         # a base report renamed in a commit becomes the mission's
  sed -i '/^mission_qa_report() {/,/^}/ s@ && \[ -n "\${owned\[\$a\]+x}" \]; then owned\["\$b"\]@; then owned["$b"]@' "$1"
}
mut_QA_report_status_rename_owns_any() {      # a base report renamed in the index becomes the mission's
  sed -i '/^mission_qa_report() {/,/^}/ s@ && \[ -n "\${owned\[\$b\]+x}" \]; then owned\["\${st:3}"\]@; then owned["${st:3}"]@' "$1"
}
mut_QA_report_log_no_rename_detection() {     # diff-tree without -M: a base report renamed reads as an add
  sed -i '/^mission_qa_report() {/,/^}/ s@diff-tree --stdin -r -M -z@diff-tree --stdin -r -z@' "$1"
}
mut_QA_report_status_renames_configurable() { # the status leaves rename detection to status.renames
  sed -i '/^mission_qa_report() {/,/^}/ s@ -uall --find-renames @ -uall @' "$1"
}
mut_QA_report_status_copy_refused() {         # the mission's report staged as a copy stops counting
  sed -i '/^mission_qa_report() {/,/^}/ s@ || break ;&$@ || break ;;@' "$1"
}
# The two `-z` mutants below kill the WHOLE NUL parser, not only the quoted names: without `-z` the
# read yields one token and nothing is owned, so the first probe to die is a generic one (review r5).
# The quoting probes (the space, the `"`) are what the `-z` exists for; the parser is what dies first.
mut_QA_report_status_quoted() {               # without -z the tree read collapses (a space was the reason)
  sed -i '/^mission_qa_report() {/,/^}/ s@status --porcelain -z -uall@status --porcelain -uall@' "$1"
}
mut_QA_report_log_quoted() {                  # without -z the commit replay collapses (a `"` was the reason)
  sed -i '/^mission_qa_report() {/,/^}/ s@diff-tree --stdin -r -M -z --no-commit-id@diff-tree --stdin -r -M --no-commit-id@' "$1"
}
# The fallback is what keeps a mission on the base (or already merged) reading the tree as before.
# Without it a clean base has no candidate at all, and the QA block ON the base turns red.
mut_QA_report_no_fallback() {
  sed -i '/^mission_qa_report() {/,/^}/ s@|| \[ -z "\$(git -C "\$REPO_ROOT" rev-list -n 1 HEAD --not@|| [ -z "x$(git -C "$REPO_ROOT" rev-list -n 1 HEAD --not@' "$1"
}

# #179, ADR 0015 §3: a report at the base tip counts only when the base commit that ADDED it
# carries THIS mission's handoff dir. Widened to ANY mission's dir, another mission's squash — which
# carries its own — passes for this one's, and the fail-open of ADR 0013 is back.
mut_QA_report_tip_any_mission() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s@-- "\$HANDOFF_DIR/\$MISSION/checkpoint.md" "\$HANDOFF_DIR/\$MISSION/checkpoint-notas.md" 2>/dev/null@-- "$HANDOFF_DIR/" 2>/dev/null@' "$1"
}
# Widened back to ANY file of this mission's dir (Codex review of PR #222): another mission's squash
# that edits this one's 00-missao.md — lote 4 backfilled fourteen — passes for this mission's own.
# Caught by `another mission's report whose squash also edited this mission's 00-missao.md …`.
mut_QA_report_tip_any_file_of_mission() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s@-- "\$HANDOFF_DIR/\$MISSION/checkpoint.md" "\$HANDOFF_DIR/\$MISSION/checkpoint-notas.md" 2>/dev/null@-- "$HANDOFF_DIR/$MISSION/" 2>/dev/null@' "$1"
}
# The other direction: refusing every report the base tip holds, without asking who added it, is
# the shape ADR 0013 refused — it takes from a squash-merged mission its own report.
mut_QA_report_tip_refused_outright() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s@^    add=""$@    return 1@' "$1"
}
# #225, ADR 0016 §1: every progress file the adding commit moved must be left as a blob one of the
# MISSION's commits wrote. UNCHECKED drops the comparison: another mission's commit that also edits
# this checkpoint passes for this mission's own again — the fail-open ADR 0015 §3 declared. Dies on
# `another mission's report whose squash also edited this mission's checkpoint is not the mission's`.
mut_QA_report_tip_blob_unchecked() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s@\[ -n "\${mine\["\$blob \$p"\]+x}" \] || return 1@:@' "$1"
}
# NEWEST_ONLY: only the newest commit of the mission that moved the checkpoint vouches — HEAD's
# blob, in effect. A note written after the squash then takes from a merged mission its own
# report. Dies on `the mission's own squash still counts after the branch moved its checkpoint again`.
mut_QA_report_tip_blob_newest_only() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s|rev-list HEAD --not "\$@" --|rev-list -n 1 HEAD --not "$@" --|' "$1"
}
# `|` and not `@` as the delimiter in these two: the text being matched carries `"$@"`.
# WHOLE_HISTORY: every commit of HEAD vouches, the base's before the fork included, so another
# mission that writes this checkpoint back to the fork's version passes. Dies on `a checkpoint blob
# from before the fork does not vouch for another mission's report`.
mut_QA_report_tip_blob_whole_history() {
  sed -i '/^tip_add_carries_mission() {/,/^}/ s|rev-list HEAD --not "\$@" --|rev-list HEAD --|' "$1"
}

# Anchor 3 goes back to counting EVERY open bug, whatever its genre. That is the state the kit was
# in until 20260826-o-laco-da-qa: a bug whose fix is a product decision blocked the QA phase, and
# no agent in the pipeline was allowed to write the `Status:` line that would unblock it — 7 of
# the 12 QA sessions of 20260825-frete-cif-fob spent US$ 73,32 on a gate none of them could pass.
#
# Anchored on the CODE line and not on `.*Closable by.*human.*`: the comment above that line in
# bin/sdd carries the same words, and a mutant that rewrites a comment applies (so it clears the
# rc-90 cmp guard) while sabotaging nothing. The `^    if grep` prefix and the `then continue; fi`
# suffix are what make the anchor hit exactly one line.
mut_QA_bug_genre_ignored() {
  sed -i 's|^    if grep -qE .*Closable by.*then continue; fi$|    if false; then continue; fi|' "$1"
}

# The two halves of the same line, one mutant each, because they fail open independently and a
# single mutant would let either half rot while the other kept the catalogue green. Both were live
# defects found by the QA phase of 20260826-o-laco-da-qa against the very increment that added the
# genre, and both answered `registry clean, suites green` with an agent-closable bug open.
#
# Same anchoring discipline as the mutant above, and it is not theoretical here: the comment block
# in bin/sdd spells out `humano`, `human-ish` and "the genre is read from the FIELD" in prose. A
# `.*human.*` anchor would rewrite comment lines, clear the rc-90 cmp guard and sabotage nothing.
# `human(` and `genre_line` were each measured to occur on the CODE line only.

# The right-hand boundary goes: every value that merely STARTS with `human` is read as the genre
# again. Caught by the one-letter differential `human` × `humano` — the pt-BR spelling, which is
# the translation this repo's own OUTPUT_LANG makes likely and the agent contract forbids.
#
# Delimiter is `@` and not `|`: the text being matched IS an alternation, so a `|`-delimited script
# would end at the first `[[:space:]]` and sed would reject it. The brackets are escaped for the
# same reason — unescaped, `[[:space:]]` is a character class to sed, not the literal it must match.
mut_QA_bug_genre_prefix() {
  sed -i 's@human(\[\[:space:\]\]|\$)@human@' "$1"
}

# The field extraction goes: the genre is matched against the whole FILE again, so a bug whose own
# field says `agent` stops blocking as soon as its body quotes the human line — which agents/sdd-qa.md
# § 5.1 prints verbatim for the agent to copy.
mut_QA_bug_genre_anywhere() {
  sed -i 's|<<< "\$genre_line"|"\$bugfile"|' "$1"
}

# The fence state goes: the extractor stops knowing it is inside a ```/~~~ block, so the first
# line merely SHAPED like the field wins again — and a bug whose repro is pasted above its own
# metadata reads its genre out of the quote. Third half of the same line, and it fails open
# independently of the other two, which is why it gets its own mutant rather than riding theirs:
# with the fence tracking gone, both regimes above still block (their real field comes first). Since
# issue 63 the genre is read from the Status block, and the quote-ABOVE regime blocks with or
# without the fence (its blank line closes the block); what dies now is `a whole header quoted
# inside a fence above the real one`, whose quoted Status line would open the block.
#
# Since #239 the fence is FENCE_AWK's, and the extractor skips the inside of a fence with its own
# `fence { next }` line, the CODE line this mutant deletes inside gate_QA — the prose beside it says
# "SKIPS fenced blocks" and "the fence is STATE", neither of which is that line. Same anchoring
# discipline as the three mutants above, and for the same measured reason: a mutant that rewrites
# only a comment applies, clears the rc-90 `cmp -s` guard, and certifies a protection nobody measured.
mut_QA_bug_genre_fenced() {
  sed -i '/^gate_QA() {/,/^}/ s|^      fence { next }$||' "$1"
}
# LOOSE: the extractor's call of FENCE_AWK goes back to the toggle it carried before #239, so a `~~~`
# inside a backtick fence, or a shorter run, closes it and the quoted header becomes the genre.
mut_QA_bug_genre_fence_loose() {
  sed -i '/^gate_QA() {/,/^}/ s@^      { fence_line(\$0) }$@      /^[[:space:]]*(```|~~~)/ { fence = !fence }@' "$1"
}

# Issue 63, the two halves of "the genre is read from the Status block", one mutant each because
# they fail open independently. OUTSIDE_HEADER drops the condition that a Closable line counts only
# after the Status opened the block: bare prose quoting the human line above the header becomes the
# genre again. Caught by `an unfenced quote above the header does not become the genre` in
# check-gates.sh. HEADER_UNBOUNDED drops the end of the block: a legacy header with no genre reads
# a field-shaped line from a later paragraph. Caught by `a field-shaped line in a later block does
# not become the genre`. Each anchor matches the code line only.
mut_QA_bug_genre_outside_header() {
  sed -i 's|^      inheader \&\& /^-|      /^-|' "$1"
}
mut_QA_bug_genre_header_unbounded() {
  sed -i 's|{ if (inheader) exit }|{ }|' "$1"
}

# The THIRD genre, and TWO mutants because its two halves fail open independently of each other
# and of the human arm's. ADR 0009 amends 0006: `deferred` is a bug a human has decided and that
# another mission will pay for — it skips the count like `human` and, unlike `human`, gets NAMED
# in the reason, which is the visibility 0006 asked for when it refused to narrow this anchor.
#
# Same anchoring discipline as the four above. The deferred grep is the only line ending in bare
# `then` (the human one ends `then continue; fi`), so QA_bug_genre_ignored's anchor and this one
# do not collide — measured, one match each.
mut_QA_bug_genre_deferred_blocks() {   # the third genre goes: a decided bug blocks the gate again
  sed -i 's|^    if grep -qE .*Closable by.*deferred.*then$|    if false; then|' "$1"
}
# The right-hand boundary of the deferred arm goes, the way QA_bug_genre_prefix takes the human
# arm's. `@` and not `|` as the delimiter, for that mutant's reason: the text being matched IS an
# alternation.
mut_QA_bug_genre_deferred_prefix() {
  sed -i 's@deferred(\[\[:space:\]\]|\$)@deferred@' "$1"
}
# The deferred tail goes back INSIDE the interface arm, which is where it was written and where it
# was wrong: the registry loop runs on both branches of gate_QA, but only the interface branch ever
# assigns `report`, so a repo with no E2E_CMD and no APP_URL counted its deferred bugs and then
# said nothing about them — the one channel ADR 0009 offers against "debt ages out of sight", shut
# in the repo that has no other. Dies on check-gates' "no interface: deferred still does not block,
# and the reason still names it", which is the only assertion that runs the genre through that arm.
mut_QA_bug_genre_deferred_unseen_no_interface() {
  sed -i 's|^  if \[ "$deferred" -gt 0 \]; then$|  if [ "$deferred" -gt 0 ] \&\& [ -n "${report:-}" ]; then|' "$1"
}
# The comma between two deferred names goes. Invisible at N=1, which is every other probe in the
# genre block — the N>1 regime is the only one that can see it, and it exists for this.
mut_QA_bug_genre_deferred_join() {
  sed -i 's|{deferred_names:+$deferred_names, }|{deferred_names:+$deferred_names }|' "$1"
}

# #232: `deferred` counts only with the human's decision written in the bug's body — a `## Decis…`
# section outside any fence, dated (bug_decision_recorded). Eight mutants, because the rule fails
# open in seven independent ways and closed in one. UNDECIDED drops the check: the label alone passes again,
# the state the sales_quote finding measured. Dies on `deferred with no '## Decision' section counts
# as agent` in check-gates.sh.
mut_QA_bug_deferred_undecided() {
  sed -i '/^gate_QA() {/,/^}/ s|^      if ! bug_decision_recorded "\$bugfile"; then$|      if false; then|' "$1"
}
# UNNAMED: the undecided bug still blocks, but the reason stops saying why the deferral did not
# count — the operator reads "an agent could close it" about a bug whose field says deferred. Dies
# on the `named:` term of the same assertion.
mut_QA_bug_deferred_undecided_unnamed() {
  sed -i '/^gate_QA() {/,/^}/ s|^    if \[ "\$undecided" -gt 0 \]; then$|    if false; then|' "$1"
}
# FENCED: the decision reader stops skipping the inside of a fence, so a bug that QUOTES the heading
# in a repro reads as decided. Ranged on its own function, as QA_bug_genre_fenced is on gate_QA: the
# two readers carry the same `fence { next }` line, and each mutant sabotages one of them.
mut_QA_bug_deferred_decision_fenced() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s|^    fence { next }$||' "$1"
}
# LOOSE: the decision reader's call of FENCE_AWK goes back to the toggle it carried before #239, so a
# `~~~` inside a backtick fence, or a shorter run, closes it and the quoted dated heading counts.
mut_QA_bug_deferred_decision_fence_loose() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s@^    { fence_line(\$0) }$@    /^[[:space:]]*(```|~~~)/ { fence = !fence }@' "$1"
}
# PLURAL: `## Decisions for a Human` — the qa-execution skill's heading for questions still open —
# reads as the decision again, through the shared eight-byte prefix.
mut_QA_bug_deferred_decision_plural() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s@/^## Decis/ \&\& !/^## Decis(ions|oes|\\303\\265es)/@/^## Decis/@' "$1"
}
# The pt-BR half of the plural refusal (final review of the lote 5): only the English plural is
# refused again, so `## Decis\303\265es pendentes` and `## Decisoes pendentes` read as the decision
# and a deferred bug with only an open question passes. Dies on `the pt-BR plural decision headings
# are pending questions too` in check-gates.sh.
mut_QA_bug_deferred_decision_plural_english_only() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s@!/^## Decis(ions|oes|\\303\\265es)/@!/^## Decisions/@' "$1"
}
# ENGLISH_ONLY, the fail-closed direction: the whole English word instead of the ASCII prefix, and
# every pt-BR heading the targets wrote (tilde or `## Decisao`) stops counting. Dies on `the pt-BR
# decision headings count`.
mut_QA_bug_deferred_decision_english_only() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s|/^## Decis/ \&\& |/^## Decision/ \&\& |' "$1"
}
# UNDATED (Codex review of PR #237): the heading alone is the decision again, bare or carrying only
# the deferral. Dies on the bare and undated terms of `a decision section with no date is not the
# decision` in check-gates.sh.
mut_QA_bug_deferred_decision_undated() {
  sed -i '/^bug_decision_recorded() {/,/^}/ s|^    insec \&\& /\[0-9\]\[0-9\]\[0-9\]\[0-9\]-\[0-9\]\[0-9\]-\[0-9\]\[0-9\]/ {|    insec {|' "$1"
}
# UNBOUNDED: the section never ends, so a date anywhere below the heading — a later `## Evidence` —
# vouches for an undated decision. Dies on the date-below term of the same assertion.
mut_QA_bug_deferred_decision_unbounded() {
  sed -i '/^bug_decision_recorded() {/,/^}/ { /^    \/\^## \/ { insec = 0 }$/d; }' "$1"
}

# Historical bug 3 (SQ-97 pilot, ~US$ 10): the parser exited only at `###`, kept swallowing the
# report's following tables and failed an all-Grade-A review for finding a `Commit` column.
# The probe is never called: the gate falls back to the ONE sentence every red e2e used to get,
# where a dead app, a stopped database, a missing browser binary and a genuinely broken assertion
# were indistinguishable — and `cmd_run` then read `moved=true` and bought another opus session.
# US$ 14,16 for one such QA on the SQ-111 mission of 2026-08-27.
#
# Caught in TWO places, which is what says the probe reaches both consumers: the reason a human
# reads (check-gates.sh, "the reason names the address nothing is listening on") and the
# escalation a run produces (check-autonomy.sh, the app-down pair). Neither alone would say the
# other still worked.
mut_QA_e2e_red_never_probed() {
  sed -i 's@^    probe="$(app_probe "$APP_URL" "$APP_EXPECT")"$@    probe="unknown|the probe was never called"@' "$1"
}

# THE FAIL-OPEN, and the most dangerous edit in this family: `unknown` starts arming the marker.
# The probe is one-sided by construction — it may turn a red into a NAMED red and never a green
# into a red — and this is the single line that breaks that promise. Its blast radius is every
# repo the kit has ever been installed in: an empty APP_URL, a URL the parser cannot read, a bash
# with no /dev/tcp, an error string worded differently by another kernel — all of them land in
# `unknown`, so all of them would begin stopping the line for a machine nobody asked about.
#
# Caught by the CONTROL half of check-autonomy.sh's pair, never by the positive half: the control
# is the same fixture with `APP_URL=""`, which under this mutant escalates `app-down` on the first
# session instead of reaching `no-progress` on the second. A catalogue entry aimed at the positive
# half would have scored nothing here.
mut_QA_app_down_on_unknown() {
  sed -i '/^    case "$state" in$/,/^    esac$/ s@^      \*)$@      *) GATE_APP_DOWN=1;@' "$1"
}

# APP_EXPECT (20260928-os-achados-da-janela, finding 3): two products on one port both "answer", and
# in LH-4 the QA session opened against the other one. One mutant per half: the probe that never
# says `wrong`, and the gate arm that names it without arming the escalation.
mut_APP_expect_ignored() {       # the page is read and the verdict thrown away — `wrong` never born
  sed -i "/^app_probe() {/,/^}/ s@printf 'wrong|@printf 'up|@" "$1"
}
mut_APP_expect_status_ignored() {  # a redirect or an error page without the literal reads `wrong`
  sed -i "/^app_probe() {/,/^}/ s@^      2??) printf 'wrong@      *) printf 'wrong@" "$1"
}
mut_QA_wrong_app_not_armed() {   # the wrong-app arm of gate_QA names it and escalates nothing
  sed -i '/^gate_QA() {/,/^}/ { /^      wrong)$/,/;;/ s@GATE_APP_DOWN=1@: GATE_APP_DOWN left unarmed@ }' "$1"
}

# THE FIX THAT IS WIDER THAN THE DEFECT: the app is probed whatever the e2e answered, so the gate
# refuses over an app it never needed. A repo whose e2e brings its own server up, or whose APP_URL
# only answers while the suite runs, would be blocked for a machine state that never mattered —
# and a false BLOCKED costs a person, where the loop only costs money.
#
# It takes TWELVE assertions red, measured, and that breadth is the point rather than a bonus:
# probing unconditionally refuses every QA fixture whose e2e is green. The one named here is
# `a dead app does NOT block a green e2e` in check-gates.sh, because it is the only one that is
# red for THIS reason and not merely as collateral — which is why that fixture keeps a dead
# APP_URL beside a GREEN E2E_CMD instead of the tidy pairing of both red.
mut_QA_probe_ignores_e2e_rc() {
  sed -i 's@^  if \[ -n "$E2E_CMD" \] && ! run_check_cmd "$E2E_CMD" "gate-qa-e2e"; then$@  if [ -n "$E2E_CMD" ]; then@' "$1"
}

# The parser stops defaulting the port, so `http://host/` — the spelling most `.sdd/config.sh`
# files carry — becomes unreadable and every one of them silently degrades to `unknown`. Silently
# is the word that earns this its own entry: nothing fails, nothing warns, the escalation simply
# stops existing for the majority spelling of the key.
#
# Caught by `http with no port defaults to 80` in check-gates.sh, which asserts the ADDRESS and
# never the verdict — port 80 may well be open on the machine running the suite.
#
# The arms are NEUTRALISED rather than the line DELETED: it is the whole body of an `if`, and
# removing it leaves a mutant that does not parse. Every sensor kills that on sight, which scores
# a point for the shell and none for the assertions the catalogue exists to measure.
mut_QA_hostport_no_default_port() {
  sed -i 's@^    case "$scheme" in http) port=80 ;; https) port=443 ;; esac$@    case "$scheme" in http) : ;; https) : ;; esac@' "$1"
}

# The scheme goes back to being matched LITERALLY, so `HTTP://` stops being a URL. Its own entry
# and not a variant of the one above, because the two silences are different sizes: no-default-port
# loses the majority spelling of the key, this one loses a spelling that is equally legal and that
# no reader would think to check. Both degrade to `unknown`, where nothing fails and nothing warns.
#
# Caught by `an uppercase scheme reads as an address` in check-gates.sh, and by that one ALONE —
# the sibling below is aimed at the other half of the same fix, and neither can score the other's
# point. One mutant per half of the assertion.
mut_QA_hostport_case_blind() {
  sed -i 's@^  case "${url,,}" in$@  case "$url" in@' "$1"
}

# The CHEAP fix, and the reason the case pair is a pair: fold the whole URL instead of taking the
# remainder by offset. It passes `an uppercase scheme reads as an address` perfectly — and folds
# the HOST with it, so the address in the sentence is no longer the one the operator wrote and
# went looking for. Mutating the `https` arm only, which is the arm the host assertion drives.
#
# Caught by `and the host keeps the case the operator wrote` in check-gates.sh.
mut_QA_hostport_folds_host() {
  sed -i 's@^    https://\*) scheme=https; rest="${url:8}" ;;$@    https://*) scheme=https; rest="${url,,}"; rest="${rest:8}" ;;@' "$1"
}

# The three STRIPS the parser runs before it reads the port — fragment, then query, then path — each
# with its own mutant, and the ORDER is why. With a path in the URL the `/` strip swallows the query
# and the fragment before their own strips ever run, so the one fixture that carried all three
# (`/path?q=1#frag`) measured the path alone: neutralising either of the other two strips SURVIVED
# it, found in the review round of 20260828-o-gate-sabe-que-o-app-caiu by sabotaging the parser by
# hand. check-gates.sh now carries one fixture per component, each the last thing in its URL, and
# each mutant below names the one that kills it. Every survivor degrades to `unknown` — the port
# comes out with the leftover glued to it, fails the digits check, and the escalation silently
# stops existing for a URL the operator wrote correctly.

# Caught by `path, query and fragment are stripped` — and by every fixture with a trailing `/`,
# which is most of them; over-determined, and the point is the last three words of its name.
mut_QA_hostport_keeps_path() {
  sed -i 's@^  rest="${rest%%/\*}"$@  : # path kept@' "$1"
}

# Caught by `a query with no path is stripped`, and by that one ALONE: every other fixture either
# has no query or has a path in front of it.
mut_QA_hostport_keeps_query() {
  sed -i 's@^  rest="${rest%%\\?\*}"$@  : # query kept@' "$1"
}

# Caught by `a fragment with no path is stripped`, alone, for the same reason.
mut_QA_hostport_keeps_fragment() {
  sed -i 's@^  rest="${rest%%#\*}"$@  : # fragment kept@' "$1"
}

# The userinfo goes back to riding into the address. The bare `host:port` arm splits the host at
# the FIRST colon and the port at the LAST, so `user:CHANGE@ME@127.0.0.1:port` comes out as host
# `user` with a perfectly valid port — it is the HOST that is wrong, and the label carries it:
# `user:port` where the assertion demands `127.0.0.1:port`. Caught by `userinfo is stripped, and
# the last @ is the separator` — the one fixture with an `@` in it. `|` as the delimiter, because
# the anchor CONTAINS the `@` every other mutation here delimits with. (The first draft of this
# comment claimed an unparseable port; the round-2 review ran the mutant and the sandbox said host.)
mut_QA_hostport_keeps_userinfo() {
  sed -i 's|^  rest="${rest##\*@}"$|  : # userinfo kept|' "$1"
}

# The bracketed-with-port arm is gone, so `[::1]:port` falls through to the bare `host:port` arm,
# which splits the host at the FIRST colon and the port at the LAST: host `[`, and the port intact.
# Again the HOST is what comes out wrong, and the label says `[:port` where the assertion demands
# `[::1]:port`. Caught by `an IPv6 literal reads as an address`, the one bracketed fixture. The
# replacement is still a case arm, one no host can equal, so the mutant parses and the point goes
# to the assertion rather than to the shell.
mut_QA_hostport_no_ipv6() {
  sed -i 's@^    \\\[\*\\]:\*) host="${rest#\\\[}"; host="${host%%\\]:\*}"; port="${rest##\*\\]:}" ;;$@    "no-bracketed-port-arm") : ;;@' "$1"
}

# L3 item 10: the up arm of gate_QA says how often each red e2e case already failed before.
mut_QA_e2e_history_uncounted() {      # the history is no longer added to the reason
  sed -i 's@^        \[ -z "\$hist" \] || GATE_WHY=@        true || GATE_WHY=@' "$1"
}
mut_QA_e2e_history_counts_passed() {  # the count reads the whole log, not the failed block
  sed -i '/^e2e_red_history() {/,/^}/ s@e2e_failed_keys "\$f"; done)"$@grep -oE "› [^ ]+:[0-9]+:[0-9]+" "$f" | sed -E "s/^› //; s/:[0-9]+$//" | sort -u; done)"@' "$1"
}
# CodeRabbit on PR #458. 4654284439: a case line must open with `[<project>]` again, and a project
# with no name — which Playwright writes with no prefix — yields no key. 4654284443: this log is left
# out by spelling again, and `/<mission>` counts the current failure as an earlier one.
mut_QA_e2e_unnamed_project_dropped() {
  sed -i '/^e2e_failed_keys() {/,/^}/ s@^    inb && /\^    \[\^ \]/ {$@    inb \&\& /^    \\[/ {@' "$1"
}
mut_QA_e2e_current_log_by_spelling() {
  sed -i '/^e2e_red_history() {/,/^}/ s@\[ "\$f" -ef "\$log" \]@[ "$f" = "$log" ]@' "$1"
}

mut_REVIEW_stops_at_h3() {
  sed -i '/^gate_REVIEW() {/,/^}/ s@if (table) exit; next@if ($0 ~ /^###[[:space:]]/) exit; next@' "$1"
}

# The complete template must still reach the grade verdict when every required name is present.
mut_REVIEW_required_names_unseen() {
  sed -i '/^gate_REVIEW() {/,/^}/ s@if (!(want\[k\] in seen))@if (1)@' "$1"
}

mut_REVIEW_accepts_B() {      # any grade passes — the gate stops requiring Grade A
  sed -i 's|if (grade != "A")|if (grade == "ZZZ")|' "$1"
}

# L1 of the 2026-09-03 audit: A on every criterion, a floor on the rows graded on prose. Two mutants
# for the two halves — every row read as prose (Security at B falls to the floor and passes), and
# the floor forgotten (Documentation at C passes). tests/check-gates.sh probes both letters both ways.
mut_REVIEW_every_row_as_prose() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (crit in prose) {|if (1) {|' "$1"
}
mut_REVIEW_floor_ignored() {
  sed -i '/^gate_REVIEW()/,/^}/ s#rank(grade) < rank(floor)#0#' "$1"
}

# Historical bug 4 (reproduced 2026-08-19, in the planning session of the mission that fixed it —
# the slug is not spelled out here because tests/ is English surface): the extractor took
# `crit = f[2]; grade = f[3]` and never touched `f[4]`, so `A` on every row with the literal
# `PREENCHER` on every justification bought a green gate. The live instance is
# docs/handoffs/20260818-lote-facil/40-review-r1.md:8, which records it in its own `gate:` field —
# a round that did not close, certified by the one sensor of the mission's quality.
# Addressed to the body of gate_REVIEW: an unaddressed `s|if (placeholder|` would be the same
# family as the two mutations already logged in TODO.md for sabotaging a second site in silence.
mut_REVIEW_placeholder_rationale_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (placeholder(rat))|if (0)|' "$1"
}

# The other half of the same seal, and a SECOND mutant on purpose: one sabotage per site. With
# only the Rationale mutant above, the `gate:` branch could be deleted whole and the catalogue
# would still read 100% — the exact vacuity this file exists to refuse.
mut_REVIEW_gate_field_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (gate_present \&\& placeholder(gate_field))|if (0)|' "$1"
}

# The three below are the sites the seal used to be won at, one keystroke each. They are separate
# mutants because they are separate decisions: whether the field was WRITTEN, whether the cell is
# nothing but punctuation, and whether a fill-in still counts as one with a colon glued to it.
# Folding them into the mutant above would let two of the three be deleted in silence.

# The defect in its pure form: back to testing the VALUE instead of the presence, so `gate:` with
# nothing after it reads exactly like a file that never had the field and walks through.
mut_REVIEW_blank_gate_field_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (gate_present \&\& placeholder(gate_field))|if (gate_field != "" \&\& placeholder(gate_field))|' "$1"
}

# A cell that is only punctuation stops saying nothing: `-`, `?` and `.` buy the A again.
# The two halves of the GFM pipe escape, one sabotage each, on the same enforcement point — the
# same shape as the gate_field pair below: fully disabled, and subtly-wrong-condition.
mut_REVIEW_escaped_pipe_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (n > 0 && escaped_pipe(f\[n\]))|if (0)|' "$1"
}

mut_REVIEW_escaped_pipe_parity_blind() {
  sed -i '/^gate_REVIEW()/,/^}/ s|if (n > 0 && escaped_pipe(f\[n\]))|if (n > 0 \&\& f[n] ~ /\\\\$/)|' "$1"
}

mut_REVIEW_punctuation_only_blind() {
  sed -i '/^PLACEHOLDER_AWK=/,/^placeholder() {/ s|if (u !~ /\[\[:alnum:\]\]/) return 1|if (0) return 1|' "$1"
}

# The word stops being compared as a word, which is the equality test that `TODO:` beat.
mut_REVIEW_punctuated_fillin_blind() {
  sed -i '/^PLACEHOLDER_AWK=/,/^placeholder() {/ s|w = u; gsub(/\[^\[:alnum:\]\]/, "", w)|w = u|' "$1"
}

# The second caller of the shared placeholder() (issue #103): gate_QA, in a project with no
# interface, stops refusing the template's untouched `gate: <…>` as evidence of a journey.
mut_QA_gate_placeholder_accepted() {
  sed -i '/^gate_QA()/,/^}/ s|^    if placeholder "\$evidence"; then$|    if false; then|' "$1"
}

mut_DOCS_pending_status() {   # accepts an area with Status '✗' in the drift checklist
  sed -i '/^gate_DOCS() {/,/^}/ s|^  if \[ "\$pending_n" -gt 0 \]; then$|  if false; then|' "$1"
}

# Yokoten of #50: the grade as the author wrote it. Back to stripping `*` alone, `` `A` `` fails
# as "Security = `A`" and the round is paid for a code span.
mut_REVIEW_backtick_grade_kept() {
  sed -i '/^gate_REVIEW()/,/^}/ s@gsub(/\[\*`\]/, "", grade)@gsub(/\\*/, "", grade)@' "$1"
}

# ...and the Status of the drift checklist: `✅` in a code span or **n/a** in bold counts as pending.
mut_DOCS_backtick_status_kept() {
  sed -i '/^docs_checklist_rows()/,/^}/ s@^        raw = cell; gsub(/\[\*`\]/, "", cell)$@        raw = cell@' "$1"
}

# Review r1, finding 5: a Status cell that is ONLY markup (`**`) strips to nothing and is skipped
# as an empty cell — the row passes the gate as if it were not there. It used to be pending.
mut_DOCS_markup_only_status_skipped() {
  sed -i '/^docs_checklist_rows() {/,/^}/ s@^        if (cell == "") { out = @        if (cell == "" \&\& raw != "") next; if (cell == "") { out = @' "$1"
}

# Issue 115, decision 8 of 20261003-lote-3-a-catraca-desce. The dirty-tree refusal of gate_REVIEW
# goes back to the WHOLE tree: a new doc a dead DOCS session left on disk sends the mission back to
# REVIEW for a round it never needed. Caught by `a dirty tree a later phase left does not send the
# mission back to REVIEW` in check-gates.sh — and the world beside it, a dirty checkpoint.md that
# still holds REVIEW, is what refuses the opposite sabotage, an empty scope.
mut_REVIEW_dirty_unscoped() {
  sed -i '/^gate_REVIEW() {/,/^}/ s|git status --porcelain --untracked-files=all -- .*)" \]; then$|git status --porcelain)" ]; then|' "$1"
}

# The scope forgets HAT_WRITES_BASE (decision of 2026-10-04): the backlog finding a round wrote and
# died before committing stops holding REVIEW, and the next phase inherits a dirty TODO_FILE no one
# owns. Caught by `a dirty TODO_FILE the review wrote still holds REVIEW` in check-gates.sh.
mut_REVIEW_dirty_scope_misses_base() {
  sed -i '/^gate_REVIEW() {/,/^}/ s|^    review_scope+=("\$REPO_ROOT/\$p")$|    :|' "$1"
}

# The other half: gate_DOCS stops refusing its own uncommitted 45-docs.md, and a DOCS session that
# died before its commit rides to PR over a dirty tree. Caught by `an uncommitted 45-docs.md holds
# DOCS, it does not ride to PR` in check-gates.sh.
mut_DOCS_uncommitted_passes() {
  sed -i '/^gate_DOCS() {/,/^}/ s|^  if \[ -n "\$(cd "\$REPO_ROOT" \&\& git status --porcelain --untracked-files=all -- "\$d")" \]; then$|  if false; then|' "$1"
}

mut_PR_no_artifact() {        # a missing 50-pr.md stops failing — a "complete" mission with no PR
  sed -i 's|GATE_WHY="missing 50-pr.md"; return 1|GATE_WHY="missing 50-pr.md"; return 0|' "$1"
}

# The gate stops looking at the stamp, so a mission closes over a mutation catalogue nobody ran.
# It is the state the kit was actually in between PR #12 and PR #13: the fast suite green, the
# catalogue carrying a live survivor, and every gate agreeing that the mission was finished.
# Addressed to the body of gate_PR — an unaddressed `s|if \[ -f "$REPO_ROOT/tests|` would be the
# same family as the two mutations already logged in TODO.md for sabotaging a second site in
# silence, since the runner tests other files by that shape elsewhere.
mut_PR_stamp_blind() {
  sed -i '/^gate_PR()/,/^}/ s|if has_mutation_catalogue "\$REPO_ROOT"; then|if false; then|' "$1"
}

# The PR body stops being read for the ⛔ rows of 45-docs.md (codereview of 2026-09-28): the rule
# change reaches the human only if the publisher remembered, and a body without it merges green.
mut_PR_blocked_docs_not_carried() {
  sed -i '/^gate_PR()/,/^}/ s@grep -qF -- "\$doc" <<< "\$blocked_body" || carried_missing@true || carried_missing@' "$1"
}
mut_PR_blocked_docs_anywhere() {        # the ⛔ document counts wherever the body names it (review r2)
  sed -i '/^gate_PR()/,/^}/ s@grep -F .⛔. <<< @grep -F "" <<< @' "$1"
}
mut_PR_merged_rechecked() {             # a merged PR's body is read again, and a finished mission reopens
  sed -i '/^  local docs=() kit_n=0 kit_k=0 blocked_body$/,/^}/ s@^  if \[ "\$pr_live_state" != MERGED \]; then$@  if true; then@' "$1"
}
mut_PR_body_unread_is_missing() {       # a body gh could not read is reported as one lacking the ⛔
  sed -i '/^gate_PR()/,/^}/ s@^      if \[ "\$body_rc" -ne 0 \]; then$@      if false; then@' "$1"
}

# The key stops being a function of the CONTENT alone and starts following HEAD as well. Deliberately
# ADDITIVE and not a swap: a key that is only HEAD is already refused by the window world, which would
# have made this mutation say nothing about the world it is here for. Keyed on content AND HEAD, the
# only world that can tell is the commit that moves HEAD and not one measured byte — the very commit
# the PR phase makes on its way to the gate. `git -C` and not a `cd`, so the mutated runner carries no
# relative `cd` for check-pipefail's RULE 2 to read.
mut_PR_stamp_key_follows_head() {
  sed -i '/^mutation_stamp_key() {/,/^}/ s@md5sum <<< "$listing"@md5sum <<< "$listing$(git -C "$1" rev-parse HEAD 2>/dev/null)"@' "$1"
}

# The per-path guard of the key becomes a no-op: a root missing one of the five measured paths is
# hashed over the four that remain, `sdd health` stamps that partial listing and gate_PR accepts it.
# Only the all-absent case stays refused (by the empty-listing guard below it), which is
# exactly the guard the key had before ADR 0014, increment I3. World 9 of check-gates.sh catches it.
mut_PR_stamp_key_partial_listing() {
  sed -i '/^mutation_stamp_key() {/,/^}/ s@\[ -z "\$MUTATION_STAMP_MISSING" \] || return 1@:@' "$1"
}

# gate_PR goes back to the generic sentence for an unkeyable root: "run 'sdd health'", a remedy that
# cannot work there because health refuses to stamp that root. World 9 of check-gates.sh reads it.
mut_PR_partial_root_blind_remedy() {
  sed -i '/^gate_PR() {/,/^}/ s@if \[ -n "\$MUTATION_STAMP_WHY" \]; then@if false; then@' "$1"
}

# cmd_health refuses the unkeyable root in silence again — the stamp is removed and nothing is said,
# so the remedy gate_PR names answers nothing. World 9 of check-gates.sh reads the health output.
mut_HEALTH_unstampable_silent() {
  sed -i '/^cmd_health() {/,/^}/ s@health_bad "nothing was stamped: \$MUTATION_STAMP_WHY@: "nothing was stamped: $MUTATION_STAMP_WHY@' "$1"
}

# The config is read once again, before the loop (#129): a TEST_CMD fixed on disk mid-run is never
# the one the next lap's gate runs, which is SQ-141's four EXEC sessions. Caught by `config: the next
# lap runs the edited TEST_CMD, …` (block 3c of the kit-guard regimes in check-autonomy.sh).
mut_RUN_config_not_reloaded() {
  sed -i '/^cmd_run() {/,/^}/ s@^      config_reload$@      :@' "$1"
}
# The reload forgets to unset: a key deleted from the file survives from the previous read. Same
# assertion, its `deleted-hook` term — the file's ON_ESCALATION_CMD pages after it was deleted.
mut_RUN_config_reload_keeps_deleted() {
  sed -i '/^config_reload() {/,/^}/ s@^    else unset "\$k"; fi$@    fi@' "$1"
}
# The reload forgets the environment: a key the caller exported is unset on lap two. Same assertion,
# its `env-hook` term — the exported ON_ESCALATION_CMD no longer pages.
mut_RUN_config_reload_drops_env() {
  sed -i '/^config_reload() {/,/^}/ s@if \[ -n "\${CONFIG_ENV_VALUES\[\$k\]+x}" \]; then@if false; then@' "$1"
}
# The reload forgets that a key can be readonly: the run dies on bash's own `unset` error instead of
# a sentence naming the key. Caught by `config: a readonly key stops the run with a sentence that
# names it, …` in check-autonomy.sh, its `named:`/`raw:` terms.
mut_RUN_config_reload_readonly_raw() {
  sed -i '/^config_reload() {/,/^}/ s@if \[ -n "\${!k+x}" \] && ! ( unset "\$k" ) 2>/dev/null; then@if false; then@' "$1"
}

# The stamp stop goes away (#142, #198; ADR 0015 §1): with the PR open and only the stamp missing,
# `sdd run` buys a publisher session that cannot write the stamp. Caught by `run stops at the stamp:
# rc 2, no session, the stop names './bin/sdd health'` (world 4b of check-gates.sh).
mut_RUN_stamp_stop_missing() {
  sed -i '/^cmd_run() {/,/^}/ s@if \[ -n "\$GATE_PR_STAMP_WHY" \]; then@if false; then@' "$1"
}
# gate_PR arms the stamp marker on ENTRY instead of beside the stamp refusals, so `sdd run` stops "at
# the stamp" over a PR that is not even open — the half of world 4b that a missing stop cannot reach.
# Caught by `run stops at the stamp only when the stamp is the only refusal` in check-gates.sh.
mut_PR_stamp_marker_always() {
  sed -i '/^gate_PR() {/,/^}/ s@^  GATE_PR_STAMP_WHY=""$@  GATE_PR_STAMP_WHY="armed on entry"@' "$1"
}
# #228 back, from both sides. The impossible-stamp marker is never armed, so a tree no `sdd health`
# can stamp is sent to the review-bot order and to './bin/sdd health' all the same; or the stop
# always takes the impossible branch, so a merely stale stamp loses the order that makes one run
# enough. Caught by `run stops at an impossible stamp with the remedy that can work, and a stale stamp
# keeps the review-bot order` (world 9b of check-gates.sh) — its impossible half and its stale half.
mut_PR_stamp_impossible_unmarked() {
  sed -i '/^gate_PR() {/,/^}/ { /^        GATE_PR_STAMP_IMPOSSIBLE="\$MUTATION_STAMP_WHY_KIND"$/d; }' "$1"
}
mut_RUN_stamp_remedy_always_impossible() {
  sed -i '/^cmd_run() {/,/^}/ s@if \[ -n "\$GATE_PR_STAMP_IMPOSSIBLE" \]; then@if true; then@' "$1"
}

# agents/ falls out of the key again (#67; ADR 0015 §1): a commit that edits only a hat leaves the
# stamp valid over content the catalogue never ran against, though the runner reads every hat out of
# agents/<hat>.md. Caught by `stamp-key: a commit touching only agents/ moves the key` (world 11b of
# check-gates.sh), the only world that edits agents/ alone.
mut_PR_stamp_key_ignores_agents() {
  sed -i 's@^readonly MUTATION_STAMP_PATHS=(bin tests templates config agents)$@readonly MUTATION_STAMP_PATHS=(bin tests templates config)@' "$1"
}

# The ratchet's exclusion vanishes from the pathspec: tests/health-baseline.txt is hashed again, and
# every finding registered under principle 5 throws the stamp away (#117; ADR 0014, increment I4).
# World 10 of check-gates.sh catches it. Addressed by the pathspec's own block, which is top level.
mut_PR_stamp_key_keeps_baseline() {
  sed -i '/^MUTATION_STAMP_PATHSPEC=(/,/^readonly MUTATION_STAMP_PATHSPEC$/ s@^  MUTATION_STAMP_PATHSPEC+=(":(exclude)\$_stamp_exclude")$@  :@' "$1"
}

# The listing reads untracked files too, ignored ones included (`--others` with no
# `--exclude-standard`): a `tests/debug.log` moves the key again (#119). World 11 of check-gates.sh.
mut_PR_stamp_key_reads_ignored() {
  sed -i '/^mutation_stamp_key() {/,/^}/ s@git ls-files -z -c --@git ls-files -z -c --others --@' "$1"
}

# A failed `md5sum` (a tracked file deleted from the working tree) keeps the PARTIAL listing instead
# of emptying it: `sdd health` stamps the digest of the files that remain. World 12 of check-gates.sh.
mut_PR_stamp_key_partial_on_deleted() {
  sed -i '/^mutation_stamp_key() {/,/^}/ s@md5sum 2>/dev/null )" || listing=""@md5sum 2>/dev/null )" || true@' "$1"
}

# The reason stops naming a tracked file deleted from the working tree: the gate falls back to the
# generic sentence and health to "hold no file", and neither names the file to restore. World 12.
mut_PR_stamp_why_deleted_blind() {
  sed -i '/^mutation_stamp_why() {/,/^}/ s@^    if \[ -n "\$deleted" \]; then$@    if false; then@' "$1"
}

# cmd_health counts a plain-copy kit install as a FAILURE again: the not-git reason falls through to
# health_bad, a red line no gate needs and no remedy removes. check-health.sh's `stamp:` assertion and
# the plain-copy tree world of check-gates.sh read it.
mut_HEALTH_not_git_counts_failure() {
  sed -i '/^cmd_health() {/,/^}/ s@if \[ "\$MUTATION_STAMP_WHY_KIND" = not-git \]; then@if false; then@' "$1"
}

# The catch-all reason goes silent: a tracked entry that cannot be hashed (a broken symlink, a
# submodule) sends the gate back to the generic sentence and health to "hold no file". World 13.
mut_PR_stamp_why_unreadable_blind() {
  sed -i '/^mutation_stamp_why() {/,/^}/ s@^      MUTATION_STAMP_WHY="a tracked file under@      : "a tracked file under@' "$1"
}

# The reason stops saying the root is not a git checkout: health tells the operator to commit files
# in a directory git cannot commit to. check-health.sh's `stamp:` assertion reads it.
mut_PR_stamp_why_not_git_blind() {
  sed -i '/^mutation_stamp_why() {/,/^}/ s@^  elif ! git -C "\$1" rev-parse --is-inside-work-tree >/dev/null 2>&1; then$@  elif false; then@' "$1"
}

# The WRITER goes back to answering about the tree its own file sits in, whatever tree the operator
# is standing in and whatever tree the gate is about to ask for. With `sdd` on the PATH — the
# install README.md documents — over a worktree or a second clone of the kit, the stamp lands in
# one tree while gate_PR keys, scopes and reads under the other: a gate unsatisfiable forever whose
# own remedy re-measures the wrong tree at twenty to fifty minutes a lap.
#
# Sabotaging the CONDITION and not deleting the branch: what has to be measured is that the working
# directory can win, not that an `if` is present. Addressed to the body of health_kit_root, the
# family two mutations already in TODO.md got wrong by leaving the address off.
mut_HEALTH_stamp_tree_blind() {
  sed -i '/^health_kit_root() {/,/^}/ s|if \[ -n "\$cwd_root" \] \&\& has_mutation_catalogue "\$cwd_root"; then|if false; then|' "$1"
}

# The WRITER's half of the same seal, and a second mutant for the same reason the `gate:` branch of
# gate_REVIEW got one: with only the reader sabotaged, this whole comparison could be deleted and
# the catalogue would go on reading 100%. One sabotage per site.
# The stamp stops asking whether the measured tree moved WHILE the catalogue ran — a window twenty
# to fifty minutes wide, opened by the very phase that also commits, at the end of which the key
# would describe whatever is on disk rather than what was measured. Re-anchored by ADR 0021 §4: the
# window is now the FIRST question of check 2c, because no verdict below it is about this content.
mut_HEALTH_stamp_window_blind() {
  sed -i '/^cmd_health()/,/^}/ s|^  if \[ "\$stamp_key" != "\$stamp_key_before" \]; then$|  if false; then|' "$1"
}

# The stamps go back to living per checkout (ADR 0021): the git dir of the checkout instead of the
# common dir every linked worktree of the clone shares, so what a mission worktree measured never
# reaches the main checkout and dies with `git worktree remove`. Every world run inside one checkout
# still agrees with itself. Caught by `stamp: gate_PR reads the key a linked worktree stamped, …`
# in check-gates.sh (world 14), which reads PR|PR.
mut_PR_stamp_dir_per_worktree() {
  sed -i '/^mutation_stamp_dir() {/,/^}/ s@^  common="\$(git_common_dir_abs "\$1")" || return 1$@  common="$(git -C "$1" rev-parse --path-format=absolute --absolute-git-dir 2>/dev/null)" || return 1@' "$1"
}
# The question stops being about THIS key: any file in the stamps directory answers yes, so a key
# measured green once keeps every later content stamped. World 4 of check-gates.sh (`a stamped repo
# whose tests/ moved is unstamped again`) reads DONE, inside `gate_PR: the mutation stamp is demanded
# only where the catalogue lives`; the first assertion to die in a run is world 4b's `run stops at
# the stamp: rc 2, …`, and 11b's `stamp-key: a commit touching only agents/ moves the key` dies too.
mut_PR_stamp_valid_any_key() {
  sed -i '/^mutation_stamp_valid() {/,/^}/ s@^  stamp="\$(head -n 1 -- "\$dir/\$2" 2>/dev/null)" || return 1$@  [ -n "$(ls -A "$dir" 2>/dev/null)" ] || return 1; stamp="$2"@' "$1"
}
# Line 6 of `sdd health --release` stops asking the stamps and says green for any content. Caught
# by `release: line 6 reads the key from the git common dir — red before the key is stored, green
# after` in check-hat.sh, its red half.
mut_HEALTH_release_line6_blind() {
  sed -i '/^health_release() {/,/^}/ s@if mutation_stamp_valid "\$kit" "\$key"; then line 6 ok@if true; then line 6 ok@' "$1"
}

# THE SKIP (ADR 0021 §3, mission 20261026-health-pula-catalogo, I2). Seven sabotages, one per rule
# the skip added to cmd_health; each names the `skip:` assertion of check-health.sh that kills it.
#
# The skip is never taken: every call pays the whole catalogue again, the 10 h 58 min of PR #327 over
# a key already measured. `skip: a key measured green runs the suite without the catalogue…` and
# `skip: a linked worktree skips…` read --with-mutation in the argv the stub recorded.
mut_HEALTH_skip_never() {
  sed -i '/^cmd_health() {/,/^}/ s@^  if \[ "\$full" != 1 \] && mutation_stamp_valid "\$kit" "\$stamp_key_before"; then$@  if false; then@' "$1"
}
# `--full` is parsed and then ignored: a stamp the operator distrusts can no longer be measured
# again, short of an `rm` inside .git/. `skip: --full runs the catalogue over a key already
# measured…` reads no --with-mutation in the argv; world 7 of check-gates.sh skips and reads DONE.
mut_HEALTH_full_ignored() {
  sed -i '/^cmd_health() {/,/^}/ s@^  if \[ "\$full" != 1 \] && mutation_stamp_valid@  if mutation_stamp_valid@' "$1"
}
# `--full` beside `--release` is accepted, and the request to measure is dropped in silence for a
# scoreboard that never runs the suite. `skip: --full runs the catalogue … and --full beside
# --release is refused` reads no refusal.
mut_HEALTH_full_with_release_accepted() {
  sed -i '/^cmd_health() {/,/^}/ s@^  if \[ "\$full" = 1 \] && \[ "\$release" = 1 \]; then$@  if false; then@' "$1"
}
# The skip skips the SUITE too: rc 0 and nothing run, so a red fast suite — TODO.md, docs/, the
# machine — reads as a skip and never as red. `skip: a red suite over a measured key fails health…`
# reads the argv file absent and no 'suite red'. Braced, so `cd` keeps its `&&` and only the call
# is guarded; `2>\&1`, because a bare `&` in a sed replacement is the whole match.
mut_HEALTH_skip_without_suite() {
  sed -i '/^cmd_health() {/,/^}/ s@tests/run-all.sh \${suite_flag:+"\$suite_flag"} 2>&1 )@{ [ "$skip" = 1 ] || tests/run-all.sh ${suite_flag:+"$suite_flag"} 2>\&1; } )@' "$1"
}
# The old rule comes back inside the skip: a red fast suite over a key already measured is counted
# as the catalogue's verdict and takes the key away, so a red that comes from outside the key costs
# every checkout of the same content the catalogue again. `skip: a red suite over a measured key
# fails health and keeps the key` finds the key gone; so does world 6 of check-gates.sh (PR).
mut_HEALTH_skip_red_drops_key() {
  sed -i '/^cmd_health() {/,/^}/ s@^    ok "mutation: catalogue skipped@    [ "$rc" -eq 0 ] || catalogue_against=suite; ok "mutation: catalogue skipped@' "$1"
}
# The same old rule inside a catalogue run: a red suite over a CLEAN score takes the key away. Only
# a catalogue run reaches this line, so the skip's own world does not see it; `skip: only the
# catalogue's verdict takes a key away …`, its `--full` with rc 1 half, finds the key gone.
mut_HEALTH_red_suite_drops_key() {
  sed -i '/^cmd_health() {/,/^}/ s@if \[ "\$rc" -eq 0 \]; then catalogue_green=1; fi@if [ "$rc" -eq 0 ]; then catalogue_green=1; else catalogue_against=suite; fi@' "$1"
}
# A survivor stops speaking against the key: the catalogue says `103 caught … of 104` over this
# content and the stamp stays, opening gate_PR over a live mutant. `skip: only the catalogue's
# verdict takes a key away — a survivor does …` finds the key kept; world 7 of check-gates.sh reads DONE.
mut_HEALTH_survivor_keeps_key() {
  sed -i '/^cmd_health() {/,/^}/ s@^      catalogue_against=survivor$@      :@' "$1"
}
# The SUITE half of the write rule goes blind (I2 fix round 1): a catalogue run whose suite came back
# red over a clean score is stamped as green, against ADR 0021 §2 (the suite AND the score), and
# from then on every health over that content skips the catalogue. Caught by `skip: only the
# catalogue's verdict takes a key away …`, whose `--full` with rc 1 half demands that nothing is stamped.
mut_HEALTH_red_suite_stamps() {
  sed -i '/^cmd_health() {/,/^}/ s@if \[ "\$rc" -eq 0 \]; then catalogue_green=1; fi@catalogue_green=1@' "$1"
}
# The skip stops asking whether the tree moved while its suite ran (I2 fix round 1): health stays
# green over a fast suite that measured content no longer here. The catalogue path keeps its window,
# so world 8 stays green; caught by `stamp: a tree that moved while the suite of a skip ran …` in
# check-gates.sh (world 8b).
mut_HEALTH_skip_window_blind() {
  sed -i '/^cmd_health() {/,/^}/ s@^  if \[ "\$stamp_key" != "\$stamp_key_before" \]; then$@  if [ "$skip" != 1 ] \&\& [ "$stamp_key" != "$stamp_key_before" ]; then@' "$1"
}
# The skip WRITES the stamp (final review of the mission): `catalogue_green=1` on the line that
# takes the skip, and check 2c rewrites stamps/<key> on every skip, with a `measured:` of now and an
# empty `score:` line, so the next skip's line announces a catalogue measurement that never
# happened. No false stamp opens, since the key was already valid; what lies is the provenance.
# Caught by `skip: a key measured green runs the suite without the catalogue…` and by `skip: a red
# suite over a measured key fails health and keeps the key`, both demanding that nothing is stamped.
mut_HEALTH_skip_writes() {
  sed -i '/^cmd_health() {/,/^}/ s@^    skip=1; suite_flag=""; measuring=suite$@    skip=1; suite_flag=""; measuring=suite; catalogue_green=1@' "$1"
}
# The line of the skip stops carrying the provenance of the key it trusts (final review of the
# mission): it still says the catalogue was skipped, and no longer when, where or over which score
# that key was measured. Caught by `skip: a key measured green runs the suite without the
# catalogue…`, which demands ONE skip line, and that line carrying `(measured: `.
mut_HEALTH_skip_line_unsourced() {
  sed -i '/^cmd_health() {/,/^}/ s@ was measured green\${stamp_prov:+ (\$stamp_prov)}; @ was measured green; @' "$1"
}
# The skip starts to need a `score:` line (QA-2 of the mission): the shape a refactor of the score
# chain writes without meaning to. The fast suite the skip calls never prints `score:` — only
# --with-mutation does (tests/run-all.sh) — so with this every real skip falls to `health went
# blind to the mutation`, rc 1 over a green suite. It lived while the stubs printed `score:` with no
# flag; now that the stub of check-health.sh answers the score only under --with-mutation, as the
# real suite does, it is caught by `skip: a key measured green runs the suite without the
# catalogue…`, and by the red-suite and the linked-worktree `skip:` worlds, which no longer read
# the skip line.
mut_HEALTH_skip_needs_score() {
  sed -i '/^cmd_health() {/,/^}/ s@^  if \[ "\$skip" = 1 \]; then$@  if [ "$skip" = 1 ] \&\& [ -n "$score_line" ]; then@' "$1"
}

# Not a gate, and the only decorative-assertion bug that really happened (TODO.md): the inverted
# guard makes the PROJECTION (`--dry-run`) write to the journal while the real path goes mute — a
# read command dirtying the working tree, and an audit trail lying in both directions.
# RANGE-ADDRESSED, and not for tidiness: that guard is written byte-for-byte identically in
# ensure_mission_branch (bin/sdd:2062), and `sed` without `g` still substitutes once per LINE, so
# the unaddressed form flipped BOTH. A slug scored green by a dry-run assertion tripping over the
# branch guard says nothing about the journal, which is the property this entry is named for.
mut_RUN_inverted_journal() {
  sed -i '/^pipeline_log_line() {/,/^}/ s|\[ "\$DRY_RUN" = "1" \] && return 0|[ "$DRY_RUN" = "0" ] \&\& return 0|' "$1"
}

# Not a gate, and BUG-20260821-session-log-overwritten-in-the-same-second put back: the phase log
# name goes back to carrying second-resolution time alone. Two sessions of one phase inside one
# second — which is precisely what the runner's own inline retry produces — then land on one path,
# and the earlier transcript is destroyed while the journal goes on naming it. Filed Data-Loss
# because the runner tells the operator which file to read and then deletes it.
#
# It sabotages the DISCRIMINATOR and not the whole name, so a mutant that still writes a readable,
# dated file stays indistinguishable from the fix by everything except the property that matters.
# Caught by check-autonomy.sh, which freezes the clock for exactly the two formats a log name is
# built from rather than waiting for the two sessions to fall inside one real second.
mut_RUN_phase_log_time_only() {
  sed -i 's|${phase}-$(date +%Y%m%d-%H%M%S)-${sid:0:8}.json|${phase}-$(date +%Y%m%d-%H%M%S).json|' "$1"
}

# The same defect one function over, and the half that needs its own mutant: run_check_cmd names the
# TEST_CMD log — the file GATE_WHY sends the operator to read — and `invalidate_checks` empties the
# memo after every phase, so one `sdd run` executes the check command once per gate evaluation. The
# fix is `mktemp` rather than a counter because EVERY caller reads the phase as `"$(current_phase)"`
# and a command substitution is a subshell: a counter incremented in there dies with the fork and
# the parent reuses the number. Reverting to the timestamp puts all of them back on one path.
mut_RUN_check_log_time_only() {
  sed -i 's|logfile="$(mktemp "$(log_dir)/${label}-$(date +%Y%m%d-%H%M%S)-XXXXXX.log")"|logfile="$(log_dir)/${label}-$(date +%Y%m%d-%H%M%S).log"|' "$1"
}

# Not a gate: the six mission phases stop being handed a resolvable path to the artifact templates,
# and only KAIZEN keeps one. `cmd_install` copies agents, config, the handoff root and a seeded
# findings file — never templates/ — so the relative `templates/review.md` the agents used to cite
# resolves to nothing in a target repo. The bill is exact rather than vague: templates/review.md
# holds the `### Overall Grade` contract gate_REVIEW parses, so the session invents a shape, the
# gate answers NO-TABLE, and REVIEW_MAX_ITER × the phase budget buys a BLOCKED.
#
# Anchored on the ITEM the prompt lists and not on the prose beside it: the number is what the
# projection reads, and prose gets rewritten.
mut_RUN_templates_kaizen_only() {
  # Re-anchored in 20260904-a-dieta-de-contexto: item 6 stopped being a literal line and became
  # `$item6`, built by phase_templates() — the same sabotage ("the boot names no template at all")
  # now lands on the variable's one site in the heredoc, which is the shape the old anchor rotted
  # into. CATALOGUE-BROKEN caught it in the first health run of that mission, as designed. Still
  # caught by "the artifact templates reach every phase" in check-dry-run.sh.
  sed -i 's|^  6\. \$item6$|  6. (nothing)|' "$1"
}

# The same loss, reached by the door the entry above cannot see. `mut_RUN_templates_kaizen_only`
# deletes the line, so all six phases lose the path at once and any ONE of them going red is enough
# to score it caught — which says nothing about whether the sixth was ever read. TICKET is the phase
# that can hide: it is the only one with a branch of its own immediately before the shared boot
# block, so a short circuit there takes the path away from TICKET and from nothing else, and the
# five-phase projection goes on answering yes. Caught by exactly one assertion in the suite, the
# TICKET line of check-dry-run.sh — which is the whole reason that line exists.
mut_RUN_templates_ticket_short_circuit() {
  sed -i 's|^  \[ "\$PHASE_ENGINE" = claude \] \&\& \[ -n "\$slash" \] \&\& printf|  if [ "$step" = TICKET ]; then printf "ticket\\n"; return 0; fi\n&|' "$1"
}

# Not a gate, and the fail-open shape in pure form: every DEFAULT_BRANCH "exists on origin",
# including the ones that name no branch at all. The key is the base of `gh pr create` in the PR
# phase — the LAST phase — so a wrong value is discovered after EXEC, QA, REVIEW and DOCS have all
# been paid for. The pilot's target declares `DEFAULT_BRANCH="develop"` and the value has already
# been got wrong once.
#
# Anchored on the CONDITION, which is what makes the mutant a fail-open rather than a crash: the
# two other arms simply become unreachable and the preflight goes on answering ok.
mut_PRE_default_branch_unchecked() {
  sed -i 's@if ( cd "$REPO_ROOT" \&\& git rev-parse --verify --quiet "refs/remotes/origin/$DEFAULT_BRANCH" >/dev/null ); then@if true; then@' "$1"
}

# Not a gate: the preflight goes back to judging TEST_CMD by its SPELLING alone. `test_cmd_looks_noop`
# knows `true`, `:`, `echo`, `printf`, `exit` and three "list the tests" flags, and certifies every
# other value on sight — so a repo whose `npm test` dies on an uninstalled dependency passes green
# and then gate_EXEC, running the same command for real, refuses for ever at one EXEC session per
# lap. The sabotage leaves the verdict printed and only removes the EXECUTION, which is why
# check-preflight.sh asserts it with a witness file instead of with the wording.
mut_PRE_testcmd_never_run() {
  sed -i 's@run_check_cmd "$TEST_CMD" "preflight-test" || test_rc=$?@test_rc=0@' "$1"
}

# The preflight line about a git older than 2.31 (issue #75), whose three moving parts had no
# assertion. Silenced, an old git is never told the ledger takes the slow path; inverted, a modern
# git is warned about itself and never told it speaks the flag.
mut_PRE_path_format_warn_silent() {
  sed -i '/^cmd_preflight()/,/^}/ s@^    warn "this git does not know@    : "this git does not know@' "$1"
}
mut_PRE_path_format_probe_inverted() {
  sed -i '/^cmd_preflight()/,/^}/ s@grep -c [.] )" = 1 \]; then@grep -c . )" = 99 ]; then@' "$1"
}
mut_PRE_merge_tree_unchecked() {
  sed -i '/^  if .*git merge-tree --write-tree -h/c\  if true; then' "$1"
}
# The same warning's sentence about the KIT's stamps and killer map, unscoped again: the shape the
# fix wave 291d9af shipped, where a target repo on a git older than 2.31 was told about a
# tests/check-mutation.sh it does not have (QA-1 of mission 20261026-health-pula-catalogo).
# Anchored on the scope question inside cmd_preflight, so gate_PR's own has_mutation_catalogue is
# never touched. Caught by "an old git in a repo without the catalogue is not told about the
# mutation stamps or the killer map" in check-preflight.sh.
mut_PRE_path_format_kit_note_unscoped() {
  sed -i '/^cmd_preflight()/,/^}/ s@^    if has_mutation_catalogue "$REPO_ROOT"; then$@    if true; then@' "$1"
}
# The other side of the same scope: the sentence is never said, not even in the kit, where it is
# true — the shape of a fix that deleted it everywhere instead of scoping it; the assertion that
# kills the mutant above stays green over this one. Caught by the positive control of
# check-preflight.sh, "an old git in a repo that carries the catalogue is still told the stamps and
# the killer map share the fallback".
mut_PRE_path_format_kit_note_never() {
  sed -i '/^cmd_preflight()/,/^}/ s@^    if has_mutation_catalogue "$REPO_ROOT"; then$@    if false; then@' "$1"
}

# Not a gate: `sdd approve` goes back to announcing the next step unconditionally, the way it did
# when the gate was asked once at the top and only `missing *` could stop the command. Everything
# else gate_PLAN holds for — a kaizen-born plan, an unparseable checkpoint, `versao:` unfilled with
# JIRA on — was carried past the commit into `next: sdd run`, and the very next `sdd why` refused.
# The reproduction is a config and not a corner case: it is what the pilot's target repo ships.
#
# Anchored on the re-ASK, which is what makes the mutant the original defect rather than a new one:
# the approval is still written and still committed, and only the second opinion disappears.
mut_RUN_approve_next_unconditional() {
  sed -i 's@^  if gate_PLAN; then$@  if true; then@' "$1"
}

# Not a gate, and the sharper of the two shapes this key can fail in: the boot prompt goes on
# NAMING E2E_DIR and hands over the default instead of the configured value. `sdd-qa` commits its
# new specs to `<E2E_DIR>/`, so a repo that moved its specs is told to write them where they used
# to be — and because the default (`e2e`) is the convention most repos already follow, the session
# lands in the right place most of the time, which is what kept the key unread for so long.
#
# It is also what the assertion in check-dry-run.sh is shaped for: a fixture on the default value
# would be green here, so that fixture declares a directory the default cannot produce and demands
# the configured one AND the absence of the default.
mut_RUN_e2e_dir_hardcoded() {
  sed -i 's@E2E_DIR=\\"$E2E_DIR\\"@E2E_DIR=\\"e2e\\"@' "$1"
}

# Not a gate: the accounting paragraph goes back to ONE list, and the two lines that were bound
# before the repo filter sit among the ones that were in the header total. A reader adding it up
# then cannot make it close — measured on the real ledger: header 96, table 89 sessions, 7
# non-comparable (89 + 7 = 96), and underneath "11 row(s) excluded: born in another repo", inviting
# 96 - 11. Deleting those two lines would have closed the arithmetic and broken the older invariant
# that what leaves has to be NAMED, so the fix is the sentence and the sentence is what this removes.
mut_RUN_autonomy_exclusions_undeclared() {
  sed -i 's@then \["  never part of the \\($local_total) counted above — these left before the header:"\] + $outside@then $outside@' "$1"
}

# Not a gate: --by-mission counts the marker anywhere on the line instead of at its start, so the
# census becomes a word-frequency meter — "no intervention was needed here" in a note counts as an
# intervention. It is the D12 number a pilot reports, and inflating it turns the one signal that
# separates "ran cheap" from "ran cheap because a human did half of it" into noise.
mut_RUN_intervention_anywhere() {
  sed -i "s@'\^\[\[:space:\]\]\*-\[\[:space:\]\]\*intervention:'@'intervention'@" "$1"
}

# Not a gate: the target repo declares OUTPUT_LANG and the runner swallows the request in silence.
# It is the typical failure mode of a config key — the key exists, the schema promises it, and
# nobody reads it (`E2E_DIR`, frozen in health-baseline; the five keys that promised a lint, a
# build and a `docker compose up` were removed rather than frozen).
mut_RUN_ignores_output_lang() {
  sed -i 's|.*if \[ -n "\$OUTPUT_LANG" \]; then.*|  if false; then|' "$1"
}

# The REVIEW ceiling goes back to living in memory only. `attempts` is a `local -A` of cmd_run, born
# with the process, so `REVIEW_MAX_ITER` caps one `sdd run` and the next one hands out a fresh set
# of rounds — no ceiling at all across invocations, on the most expensive phase in the kit. The
# helper answering 0 for every mission is the exact shape of that regression: present, called, and
# blind. It sabotages the ONE definition rather than the call site, so a second reader added later
# is covered by the same mutant.
mut_RUN_review_ceiling_in_memory() {
  sed -i '/^review_rounds_on_disk()/,/^}/ s@^  last="\$(latest_matching .*)"$@  last=""@' "$1"
}

# Not a gate: the per-phase damage cap collapses back into one number. Every session gets the
# global, so REVIEW — the phase that costs the most — dies mid-round on the ceiling meant for a PR
# body, and the money is spent with nothing on disk. The failure mode is the resolver that exists,
# is called, and answers the same thing whatever it is asked, which no assertion reading a single
# phase can tell apart from a working one. Anchored on the FUNCTION range, so a case arm that
# moves does not rot it.
mut_RUN_budget_single_ceiling() {
  # `@` as the delimiter, not `|`: with `s|…|…|` the alternation `\|` reads as an escaped
  # DELIMITER, the pattern matches nothing, and the sabotage lands nowhere. Caught by the
  # `cmp` guard in run_mutant (rc 90) — the reason that guard exists.
  sed -i '/^phase_budget_usd()/,/^}/ s@"\$BUDGET_\(EXEC\|QA\|REVIEW\)_USD"@"$BUDGET_PER_PHASE_USD"@' "$1"
}

# Not a gate: the ledger the kaizen judge reads. The projection starts writing, and rows for
# sessions that never happened enter the arithmetic that decides whether the kit graduates.
mut_RUN_autonomy_ignores_dry_run() {
  sed -i 's|  if \[ "\$DRY_RUN" = "1" \]; then return 0; fi|  if false; then return 0; fi|' "$1"
}

# The reader treats a row with no `moved` field (an older schema) as "did not move" instead of
# excluding it. Old history gets its waste inflated, and every later change looks like progress —
# the failure mode is a judge that congratulates the kit for nothing.
mut_RUN_autonomy_null_moved_as_zero() {
  sed -i 's|and (has("moved"))|and true|' "$1"
}

# Task 2 review measured this one by hand (Minor 6): up to check-autonomy.sh's moved-sensor
# scenario, no test in the repo ever made a session actually change the disk — every `claude`
# stub was dead (rc 1) or dry, so `moved` was always "false" and this exact no-op scored a point
# for nothing. It matters now because waste is defined as sessions that did NOT move the disk: a
# regression here both escalates BLOCKED on phases that were genuinely progressing and records
# every session as waste, with the suite green throughout.
mut_RUN_moved_never_true() {
  sed -i 's|    \[ "\$before" != "\$after" \] && moved="true"|    true|' "$1"
}

# Not a gate: the one-shot guard on the "kit is not a git checkout" warning. It reads cosmetic and
# is not — the flag only holds because `autonomy_kit_stamp` publishes AUTONOMY_KIT_STAMP as a
# global instead of being read through `$( )`, which ran the whole body, and its assignment, in a
# SUBSHELL that reset the flag on every call. This mutation restores that exact behaviour by other
# means: the warning goes back to firing once per ledger row, and a guard nobody can see failing is
# the decorative assertion this file exists to hunt.
mut_RUN_autonomy_sha_warn_repeats() {
  sed -i 's|    AUTONOMY_SHA_WARNED=1|    AUTONOMY_SHA_WARNED=0|' "$1"
}

# The KAIZEN gate goes blind to WHICH kit sha a verdict judged: any verdict file satisfies it.
# check-kaizen.sh plants a stale verdict for an older sha with a complete born plan beside it —
# under this sabotage the pending-verdict scenario returns 0 ("already judged") instead of
# escalating, and an old judgement silently covers every future kit change.
mut_KAIZEN_gate_blind() {
  sed -i 's|if \[ "\$(frontmatter "\$f" kit_sha_judged)" = "\$expected" \]|if [ -f "$f" ]|' "$1"
}

# ADR 0003 becomes an orphan: the runner stops naming the record that decides its own guard floor.
# The document survives on disk, so the shape assertion stays green and only the citation half of
# check-kaizen.sh goes red — which is the point. A decision record no code names is a label, and a
# label is what every gate in this kit refuses to accept as evidence. `g` because the citation is
# expected to appear at more than one site (the floor comment, the explanation printed to the
# human): stripping only the first would leave the assertion green and measure nothing.
mut_KAIZEN_adr_0003_orphan() {
  sed -i 's|ADR 0003|ADR|g' "$1"
}

# The runner goes blind to a degenerate axis: the predicate answers false everywhere, so
# `guard.degenerate_axis` is false in every repo and the explanation never prints. The human in the
# kit repo reads `sufficient: false` and goes hunting for the missions that would satisfy it — which
# no number of missions in THIS repo ever will, because each one commits and lands on a fresh sha
# (ADR 0003). Sabotaging the PREDICATE and not the printer measures both halves at once: the field
# and the sentence come from one source, and a mutant that killed only the print would leave the
# derived number free to drift from what the human is told. `@` as the delimiter because the pattern
# carries the jq pipe.
mut_KAIZEN_degenerate_axis_blind() {
  sed -i 's@| ($window | length) > 1@| false@' "$1"
}

# The window goes back to the WHOLE history, which is what it was until r2 of mission
# 20260817-eixo-do-juiz. The ledger is append-only, so one ancient kit_sha that once bought two
# sessions turns the structural explanation off forever while every recent version sits at one
# session each — the field stops working and nothing says so.
mut_KAIZEN_degenerate_axis_all_history() {
  sed -i 's@| ($order\[(if $n > guard_floor then $n - guard_floor else 0 end):\]) as $window@| $order as $window@' "$1"
}

# The window loses its second clause and goes back to judging a QUIET STRETCH as a broken axis. The
# field says "the axis cannot work here", so a repo whose own history reached the floor — twice —
# and then went three versions quiet reads `degenerate_axis: true`, and the runner tells its human
# to stop waiting for missions that are in fact arriving. The field then errs at exactly the
# distinction it exists to make, and it feeds the judge prompt.
# ⚠️ The anchor is `$best_reach`, not the `all($order[]; …)` this clause was first written as: the
# reach test was regrouped into one `group_by` to stop being O(versions × rows), and the old anchor
# stopped matching. It failed the honest way — CATALOGUE-BROKEN, rc 90 — which is the harness guard
# doing its job, and the same trap the apostrophe in `mut_LEDGER_repo_root_common_parent` sprang.
mut_KAIZEN_degenerate_axis_reach_blind() {
  sed -i 's@        and $best_reach < guard_floor;@        ;@' "$1"
}

# `gate_KAIZEN` goes back to dropping the rc of the series read. errexit is OFF inside every gate
# (each caller invokes it as `gate_KAIZEN || gate_rc=$?`), so an unreadable ledger arrives as the
# empty string and the gate reports "no verdict for kit  yet" — corruption spelled exactly like
# pending work, which sends the runner on to spend an opus session judging a file nobody can parse.
# The reader beside it dies loudly over the same file; this half guessed, and guessed expensively.
# The window goes back to counting SESSIONS instead of MISSIONS, and stops agreeing with the floor
# it explains. A version whose two sessions belong to one mission — an in-loop auto retry — still
# contributes one mission, so `missions_with_session` stays 1 and the floor stays unsatisfiable; the
# session count of 2 nevertheless turns the field `false` and takes the sentence with it. The human
# reads a bare `sufficient: false` and waits for missions that cannot help.
mut_KAIZEN_degenerate_axis_session_unit() {
  sed -i 's@and all($window\[\]; . as $sha | ($rows | missions_on($sha)) == 1)@and all($window[]; . as $sha | ($rows | map(select(.kit_sha == $sha and .event == "session")) | length) == 1)@' "$1"
}

# The window sorts its versions and stops meaning "recent". `shas_in_file_order` is what makes the
# window recency rather than alphabetical, and a `sort` slipped inside this one consumer is
# invisible: the latest/previous pair keeps its own probe, so only the window goes blind. An ancient
# version whose sha happens to sort last is dragged into the window and silences the explanation
# forever — N8 all over again, and by construction with nothing saying so.
mut_KAIZEN_degenerate_axis_window_sorted() {
  sed -i 's@| ($rows | shas_in_file_order) as $order@| ($rows | shas_in_file_order | sort) as $order@' "$1"
}

# The composition goes back to counting SESSIONS — the error the first draft of ADR 0005 made and
# left written inside itself, where it answered "four repos" over a ledger holding seven. A repo
# that only ESCALATED on this kit version vanishes from the published mixture, so the field
# under-reports exactly the repos it exists to expose, and every number it still prints is
# plausible. That is the shape the assertion has to survive: not an empty field, a wrong one.
#
# Caught by `composition: a repo that only ESCALATED is still in it` in check-kaizen.sh, and by
# the sum assertion beside it — the `missions` half stops closing against
# guard.missions_after_change the moment escalation-only missions leave.
# The harness stops being read and `sufficient` goes back to the floor alone — the fail-open the
# I5 of the 2026-09-11 judge mission closed (the backlog item it came from is gone, which is why
# this comment no longer cites a line number), where a slice that ran on 2.1.259 AND 2.1.263 is
# graded as if the machine had stood
# still. The bump that stripped Bash from every phase would enter the kit's "piorou" on this path.
mut_KAIZEN_guard_harness_blind() {
  sed -i 's@sufficient: (($observed >= guard_floor) and $harness_ok),@sufficient: ($observed >= guard_floor),@' "$1"
}

# `why` collapses back to the bare boolean the branch above cannot be told from: a reader that sees
# only `sufficient: false` waits for missions that cannot help, because the machine — not the
# mission count — is what made the slice unanswerable.
mut_KAIZEN_guard_why_silent() {
  sed -i 's@why: (\[(if $observed >= guard_floor then empty else "floor" end),@why: ([(if true then empty else "floor" end),@' "$1"
}

# The window opens at the start of the FILE instead of at the last verdict, so missions the
# previous window already spent and closed are counted as stranded by this one. `window_broken`
# then reads `true` over a whole history and stops separating anything.
mut_KAIZEN_window_ignores_verdict() {
  sed -i 's@| (\[range(0; ($all | length)) | select($all\[.\].phase == "KAIZEN")\] | last) as $meta_at@| null as $meta_at@' "$1"
}

# The rupture goes blind: `window_broken` is hardcoded false, which is the answer window 3 got out
# of `degenerate_axis` while one mission sat on `2e48a87` and the kit moved 24 commits past it.
mut_KAIZEN_window_break_blind() {
  sed -i 's@window_broken: ($stranded > 0),@window_broken: false,@' "$1"
}

mut_KAIZEN_composition_session_unit() {
  sed -i 's@composition: ($graded | group_by(.repo // "")@composition: ($graded | map(select(.event == "session")) | group_by(.repo // "")@' "$1"
}

# The human stops being shown the mixture. The series keeps the field, so every JSON assertion in
# check-kaizen.sh stays green and only the terminal goes quiet — which is exactly the difference
# between a fact that is AVAILABLE and a fact that is SEEN, and the second is the one ADR 0005
# part 1 rests on. A composition nobody reads is the silent filter it replaced, wearing a schema.
mut_KAIZEN_composition_unprinted() {
  sed -i '/^  kaizen_composition_note$/d' "$1"
}

# Issue 98: a key of the series renamed in the jq and nowhere else. The key of a detail entry's cost
# has no other reader in the suite — check-kaizen.sh and check-autonomy.sh both answered rc 0 over
# this rename before the key sensor existed — so the judge would read `null` for a phase's cost while
# docs/pipeline.md went on naming `cost_usd`. What dies is the sensor that reads the
# sdd:series-fields block of docs/pipeline.md against the keys the series prints.
mut_KAIZEN_series_key_renamed() {
  sed -i '/^kaizen_series() {/,/^}/ s/^                      cost_usd: (map/                      cost: (map/' "$1"
}

mut_KAIZEN_series_rc_dropped() {
  sed -i 's@  series="$(kaizen_series)" || series_rc=$?@  series="$(kaizen_series 2>/dev/null)"; series_rc=0; series="${series:-{\\}}"@' "$1"
}

# Issue 213, the two halves of the series' refusal of a row that parses and cannot be read, one
# mutant each because they fail open independently (the AUTONOMY_* pair is the same split in
# cmd_autonomy, and each pair matches only its own site). SHAPE_NOT_ASKED: a row that is not an
# object is counted as `unrecognized` again and the series answers rc 0 — caught by `series: a row
# that is not an object is refused with rc 1` in check-kaizen.sh. JQ_STDERR_SWALLOWED: the refusal
# of a field jq cannot read names the file but no longer quotes jq — caught by `series: a field jq
# cannot read is refused with rc 1, naming the file, quoting jq`.
mut_KAIZEN_series_shape_not_asked() {
  sed -i "s@^  if \[ -s \"\$file\" \] && ! jq -e -s 'all(type == \"object\")' \"\$file\" >/dev/null 2>&1; then\$@  if false; then@" "$1"
}
mut_KAIZEN_series_jq_stderr_swallowed() {
  sed -i "s@^  ' < \"\$file\" 2>\"\$jq_err\" @  ' < \"\$file\" 2>/dev/null @" "$1"
}

# The mission identity loses the repo and goes back to the bare slug. A no-op until --all-repos
# existed; with it, two projects that ran the same dated slug on the same kit_sha collapse into one
# group — missions_with_session drops, guard.sufficient can flip, and one project `refez` swallows
# another project clean `ok`. Both readers are sabotaged by the one anchor pair below on purpose:
# the two spellings are one mechanism, and check-autonomy.sh compares the readers to each other.
mut_KAIZEN_mission_key_slug_only() {
  sed -i 's@def mission_key: \[(.repo // ""), (.mission // "")\];@def mission_key: [(.mission // "")];@g' "$1"
}

# The repo identity goes back to the PARENT of the shared .git — the first spelling of the worktree
# fix, and the one that silently merged repositories: every submodule of one parent answers
# `/parent/.git/modules`, and every bare repo beside another answers the directory that holds them.
# Nothing is excluded and nothing is reported (`other_repo: 0`), which is the contamination the
# filter exists to name, arriving through a different door.
#
# ⚠️ This anchor has now moved TWICE with the same function, and both moves were the honest
# failure — CATALOGUE-BROKEN, rc 90 — rather than a mutant quietly measuring nothing. The first
# time the anchor held `CDPATH=''` and had to be double-quoted, because an apostrophe cannot
# survive inside a single-quoted shell string (`''` there closes the quote and reopens it, so sed
# received `CDPATH= cd`). The second time `ledger_repo_root` dropped the two `cd`s entirely for
# `--path-format=absolute`, and the whole anchored line ceased to exist. It is single-quoted again
# now that no apostrophe is in it. The lesson both times: a mutant anchored on a line a refactor
# can delete has to be re-derived WITH that refactor, in the same commit. A third move, the same
# lesson: the resolution left for git_common_dir_abs (shared with the mutation stamp, ADR 0021), so
# this anchor and `_toplevel`'s are the identity's call to it, addressed to ledger_repo_root.
mut_LEDGER_repo_root_common_parent() {
  sed -i '/^ledger_repo_root() {/,/^}/ s@^  gitdir="\$( git_common_dir_abs "\$start" )" || return 0$@  printf "%s" "$( dirname "$( git_common_dir_abs "$start" )" )"; return 0@' "$1"
}

# The ENVIRONMENT gets to answer "which repo is this" again. This mutant puts back the exact
# spelling `ledger_repo_root` carried before the `--path-format=absolute` rewrite, minus the
# `CDPATH=''` guards: a RELATIVE common dir (`.git` at a checkout root) fed to a bare `cd`, which
# bash resolves through $CDPATH and whose find it echoes into the capture. A dotfiles checkout in
# the path collapses every repository on the machine into one identity — writer and readers
# agreeing, `other_repo: 0`, nothing said — and `CDPATH=.` alone puts a second LINE in the field.
#
# ⚠️ It is deliberately NOT a sabotage that fails with a clean environment. With $CDPATH unset this
# mutant behaves EXACTLY like the healthy function, in every repo shape, which is the point: the
# only thing that can catch it is the poisoned-CDPATH differential pair in check-autonomy.sh, and
# the pair carries its own floor proving the poison is armed. A mutant that any assertion could
# catch would prove nothing about the two that were written for this.
# ⚠️ BOTH spellings, in one mutant, and that is the whole repair of this entry.
#
# It sabotaged only the FAST path, and `75c9d2a` made that a no-op: the shape guard empties a
# poisoned value and the pre-2.31 FALLBACK — which carries its own `CDPATH=''` — then resolves it
# correctly. Sane and mutant answered BYTE FOR BYTE the same, rc 0 both, so the entry sat in the
# catalogue certifying a protection nothing was measuring. Reported as `is NOT caught`, which is
# the catalogue doing its job on itself.
#
# Splitting it in two was the other direction the finding offered, and it is the wrong one HERE:
# a fast-path-only mutant stays neutralised by the fallback no matter which entry it lives under.
# The property being defended is "no `cd` in this function reads CDPATH", and that property has
# two sites, so the sabotage has two sites. Both live in git_common_dir_abs since it was extracted
# for the mutation stamp too (ADR 0021), so the first sed is addressed there and ends in `return 1`.
mut_LEDGER_repo_root_cdpath_leak() {
  sed -i '/^git_common_dir_abs() {/,/^}/ s@^  gitdir="\$( git -C "\$start" rev-parse --path-format=absolute --git-common-dir 2>/dev/null )" || return 1$@  local rel; rel="$( git -C "$start" rev-parse --git-common-dir 2>/dev/null )"; gitdir="$( cd "$start" \&\& cd "$rel" \&\& pwd -P 2>/dev/null )" || return 1@' "$1"
  sed -i 's@CDPATH='"''"' cd "\$start" && CDPATH='"''"' cd "\$common"@cd "$start" \&\& cd "$common"@' "$1"
}

# The bare test goes back to asking about the ENTRY POINT instead of the repository, and one
# repository gets two identities. `rev-parse --is-bare-repository` answers for the path git was
# entered through: a bare repo living in a directory named `.git` says `true` read from itself and
# `false` read from a linked worktree of itself, so the cosmetic `/.git` strip fires on the second
# reading only — `/x/.git` and `/x` for one repo, which makes every row written from the worktree
# foreign to every row written from the repo. The sibling of the collapse above and the same class
# of silence: both readings are non-empty and plausible, so nothing warns.
mut_LEDGER_bare_by_entry_point() {
  sed -i 's@git -C "$start" config --bool --get core.bare 2>/dev/null@git -C "$start" rev-parse --is-bare-repository 2>/dev/null@' "$1"
}

# The writer takes the real ledger back from a throwaway checkout — the leak ADR 0005 part 3
# closed, restored exactly as it was. Nothing fails and nothing is malformed: a `sdd run` in a
# /tmp fixture simply lands its rows in ~/.sdd again, and the judge reads them as missions. Five
# of the seven repositories in the real ledger got there this way.
#
# The `if` and not the body of `ledger_repo_is_temp`: emptied, the function would still be defined
# and still be called, and this way the mutant proves it is the CALL that refuses rather than the
# predicate merely existing. Caught by the four-regime block in check-autonomy.sh, whose A and D
# arms go red while B and C — the two that write — stay green, so it cannot be killed by a runner
# that simply refuses everything.
mut_LEDGER_tmp_repo_allowed() {
  sed -i 's@    if ledger_repo_is_temp "$guard_repo"; then@    if false; then@' "$1"
}

# The Jidoka dies: `verdict: piorou` no longer stops the line. The outcome falls through to the
# born-plan branch and exits 0 — a kit change that made autonomy WORSE reads as a green light,
# which is the exact failure ADR 0002 exists to forbid.
mut_KAIZEN_jidoka_dead() {
  sed -i 's|if \[ "\$GATE_KAIZEN_VERDICT" = "piorou" \]; then|if false; then|' "$1"
}

# The approved-plan protection dies EVERYWHERE: this sed hits all three identical bailout guards
# in cmd_kaizen at once (a deliberate exception to the one-line idiom — the three sites are one
# mechanism, and sabotaging any subset is caught by the same scenarios). A filled `aprovacao:`
# then flows into fix-it sessions that can blank a human's approval, and a retry-written approval
# gets misreported as a no-progress escalation.
mut_KAIZEN_approved_bailout_dead() {
  sed -i 's|if \[ -n "\$GATE_KAIZEN_APPROVED" \]; then|if false; then|' "$1"
}

# The rubric's strongest signal is dropped: phases with an escalation, a human retry or a failing
# last gate label as "ok". The judge would congratulate the kit precisely on the missions where
# the human had to push the work again. RUN_ prefix and not KAIZEN_: kaizen_series is a helper the
# runner reads, not the gate — the naming rule in the header comment holds.
mut_RUN_refez_dropped() {
  sed -i 's|then "refez"|then "ok"|' "$1"
}

# The guard floor goes back to counting every mission on the axis, escalations included: three
# missions that stopped the line without spending a single session free the judge to rule
# `melhorou` on a kit version it observed nothing of. Same RUN_ prefix and same reason as the
# mutation above — the floor lives in kaizen_series, a helper; KAIZEN_guard_ignored is the one
# that sabotages the gate that READS it, and the pair covers producer and consumer.
mut_RUN_guard_counts_escalations() {
  sed -i 's@missions_with_session: (\$sess @missions_with_session: (\$rows @' "$1"
}

# The guard stops guarding: gate_KAIZEN accepts `melhorou`/`piorou` written over an insufficient
# series. The whole point of the runner-owned guard (boot prompt: "the guard belongs to the
# runner") dies silently — a verdict label alone starts satisfying the gate, which is the
# label-instead-of-artifact failure principle 1 exists to forbid.
mut_KAIZEN_guard_ignored() {
  sed -i 's|if \[ "\$sufficient" != "true" \] && \[ "\$verdict" != "indeterminado" \]; then|if false; then|' "$1"
}

# Not a gate, and the most expensive false negative the runner can produce: the Jidoka goes back
# to a PIPE. Under `pipefail` `grep -q` exits on the match, `printf` dies of SIGPIPE and the
# pipeline returns 141, so the `if` reads "no blocked" while a blocked increment EXISTS — and the
# runner burns the whole phase budget against the wall it already knew was there. Note this is the
# sabotage that a SMALL fixture cannot see: the race is decided by the size of the text, which is
# why check-gates.sh asserts it on a 20000-row checkpoint.
mut_RUN_jidoka_pipefail() {
  sed -i 's@grep -qx "blocked" <<< "$ckstatus"@printf "%s\\n" "$ckstatus" | grep -qx "blocked"@' "$1"  # sdd-pipefail-waiver: this payload IS the bug, deliberately
}

# The Jidoka spends a session BEFORE it escalates: a `blocked` increment still exits 3 with the right
# words, so every check of rc and message stays green — only counting the sessions the stub opened
# tells the difference. Issue #84 measured the old marker grep green under exactly this sabotage.
mut_RUN_jidoka_spends_session() {
  sed -i '/^cmd_run()/,/^}/ s|^\(    if \[ "\$phase" = "EXEC" \] \&\& grep -qx "blocked" <<< "\$ckstatus"; then\)$|\1 run_phase "$phase" \|\| true;|' "$1"
}

# Not a gate, and the third Jidoka: a handoff that declares `status: blocked` goes back to being
# an ordinary gate failure, decided by the fingerprint heuristic. The runner then charges a phase
# NOBODY can satisfy for proving its own unsatisfiability twice — and when the session commits
# something honest, `moved=true` buys another lap instead of two. Measured in
# 20260825-frete-cif-fob: 7 of the 12 QA sessions in that loop, US$ 73,32 of US$ 144,88.
#
# TWO mutants, one per DOOR, because since F2 the escalation is one body called from two places in
# cmd_run's loop — the first pass and the inline retry — and the doors fail open INDEPENDENTLY. A
# single mutant would let one of them rot with the catalogue green, which is the same argument that
# split QA_bug_genre_prefix from QA_bug_genre_anywhere one increment ago.
#
# The BODY (handoff_blocked_escalation) deliberately gets no mutant of its own, and this is a
# DECLARED limit, not an oversight: it is reached only through these two doors, so neutralising it
# is indistinguishable from neutralising both at once — strictly weaker evidence than the pair
# below, each of which kills exactly the assertion that names its door.
#
# The anchor is the WHOLE code line, `^…$`, inside a RANGE delimited by the two code lines that
# bracket each door. The range is what makes the two anchors distinguishable at all: since F2 the
# doors are the same text, so an unranged `s|…|…|` would rewrite BOTH and neither mutant would
# isolate anything. And it stays anchored on CODE — `handoff_blocked_escalation` appears in the
# comments beside each door and all over the contract above the body, and a loose
# `.*handoff_blocked_escalation.*` would rewrite prose, pass the `cmp -s` guard and sabotage
# nothing: a mutant certifying a protection nobody measures, the class already paid for by
# mut_LEDGER_repo_root_cdpath_leak and again by mut_QA_bug_genre_ignored.

# Door 1: the first pass. Without it a handoff that declares `status: blocked` goes back to being
# an ordinary gate failure, decided by the fingerprint heuristic. The runner then charges a phase
# NOBODY can satisfy for proving its own unsatisfiability twice — and when the session commits
# something honest, `moved=true` buys another lap instead of two. Measured in
# 20260825-frete-cif-fob: 7 of the 12 QA sessions in that loop, US$ 73,32 of US$ 144,88.
#
# ⚠️ The RANGE was re-anchored in the REVIEW round of 20260826-o-laco-da-qa, when door 1 moved
# ABOVE the `--max-phases` ceiling (it used to answer that flag first and return 0 on a `blocked`
# handoff). Its old range — `gate_rc -eq 0` … `moved = "true"` — no longer contains the door, so
# the mutant would have become a silent NO-OP; the rc-90 `cmp -s` guard would have caught it, but
# only after the fact. The new range brackets the door with the first pass's OWN session row
# (`$gate_rc`, which the retry spells `$gate_rc2` — that is what makes it unique) and the
# `phases_run` line the door now precedes. Both were measured to occur exactly once.
# ⚠️ Re-anchored in 20260829-o-incremento-que-andou: the row call now carries three more arguments
# on a continuation line, so the range starts on `"$GATE_WHY" \` — a line that ENDS in a backslash.
# The plan listed the outcome mutants to re-anchor and forgot these two; the stamp caught it (rc 90).
mut_RUN_blocked_not_escalated() {
  sed -i '/^      "\$( \[ "\$gate_rc" -eq 0 \] && echo pass || echo fail )" "\$GATE_WHY" \\$/,/^    phases_run=\$((phases_run + 1))$/ s|^    if handoff_blocked_escalation "\$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}
#
# The ORDER of door 1 against the `--max-phases` ceiling deliberately gets no mutant of its own,
# and this is a declared limit rather than an oversight. A mutant for it would have to MOVE a
# block rather than neutralise a line, which in sed/perl means a multi-line rewrite whose anchor
# rots on the next edit of either block — and a rotted mutant that still applies is the class this
# catalogue has already paid for twice. The rule has a durable probe where it belongs, in
# tests/check-autonomy.sh: `a --max-phases ceiling does not turn a blocked handoff into rc 0`,
# differential against the increment-blocked sibling under the same flag, and it runs in TEST_CMD
# on every gate rather than only when the catalogue is asked for.

# Door 2: the inline retry. Without it the marker OUTLIVES the lap — `current_phase` runs in a
# subshell and cannot clear the parent's copy, and every gate but gate_QA leaves it alone — so the
# next lap runs gate_EXEC with the marker still set and door 1 fires for EXEC: the runner prints
# "the phase's handoff declares 'status: blocked'" over a 20-handoff-exec.md that says `done`,
# swallows the retry EXEC was owed, and writes {phase: EXEC, kind: handoff-blocked} into the ledger
# the kaizen judge reads. So this one is caught twice over, by the session COUNT and by the phase
# NAME, which is why check-autonomy.sh spends two assertions on it and not one.
mut_RUN_blocked_retry_not_escalated() {
  sed -i '/^    if \[ "\$gate_rc2" -eq 0 \]; then$/,/^    if \[ "\$moved2" = "false" \]; then$/ s|^    if handoff_blocked_escalation "\$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}

# gate_TICKET reads `blocked` and does not arm the marker — the shape until 2026-09-06, when a
# blocked ticket spun to `no-progress` at one dead session per lap. The range keeps it off gate_QA's
# identical line. check-autonomy's "a blocked ticket escalates on the first session" reads
# `3|2|blocked|no-progress` on the blocked half and dies.
mut_RUN_ticket_blocked_not_armed() {
  sed -i '/^gate_TICKET() {$/,/^}$/ s|^    GATE_HANDOFF_BLOCKED=1$|    GATE_HANDOFF_BLOCKED=0|' "$1"
}

# The two setters of 20261121-l3-gates-do-fim-da-linha (item 6), on the same mould: the arm still
# refuses, with the same reason, and the marker stays 0 — so the run buys the second session and
# lands on `no-progress`. Caught by the REVIEW and PR pairs of tests/check-autonomy.sh.
mut_RUN_pr_blocked_not_armed() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^      GATE_HANDOFF_BLOCKED=1$|      GATE_HANDOFF_BLOCKED=0|' "$1"
}
mut_RUN_review_blocked_not_armed() {
  sed -i '/^gate_REVIEW() {$/,/^}$/ s|^    GATE_HANDOFF_BLOCKED=1$|    GATE_HANDOFF_BLOCKED=0|' "$1"
}
# gate_PR reads the head of the PR (ADR 0024; I3 of 20261121-l3-gates-do-fim-da-linha): the
# comparison with mission_tip always agrees; verified_head: is never read; a MERGED PR is compared
# too; and a head gh answered unreadably passes on to the comparison.
mut_PR_head_unread() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^    if \[ -n "\$tip" \] \&\& \[ "\$pr_head" != "\$tip" \]; then$|    if [ -n "$tip" ] \&\& false; then|' "$1"
}
mut_PR_verified_head_unchecked() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^    if \[ -n "\$tip" \] \&\& frontmatter_has "\$p" verified_head; then$|    if false; then|' "$1"
}
# The head guard ALONE (CodeRabbit 4654284475 on PR #458): the range ends at the locals of the body
# block, so the second `!= MERGED` — the body's, which PR_merged_rechecked owns — is left as it is,
# and no body assertion can kill this mutant for the head's sake.
mut_PR_merged_head_read() {
  sed -i '/^gate_PR() {$/,/^  local docs=() kit_n=0 kit_k=0 blocked_body$/ s|^  if \[ "\$pr_live_state" != MERGED \]; then$|  if true; then|' "$1"
}
# CodeRabbit on PR #458, three rules of the verified_head: check. 4654284456: a ref that moves
# (`HEAD`) is resolved again, and the range from the head to the head passes. 4654284461: rename
# detection comes back, and a file moved into the mission folder hides the path it left.
# 4654284463: the prefix reads the mission argument raw, and `/<mission>` refuses the publisher's
# own commit.
mut_PR_verified_head_ref_admitted() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^      if \[\[ "\$vh" =~ \^\[0-9a-f\]{7,64}\$ \]\]; then$|      if true; then|' "$1"
}
mut_PR_verified_head_renames_hidden() {
  sed -i '/^gate_PR() {$/,/^}$/ s| diff --no-renames --name-only "\$vc" "\$tip"| diff --name-only "$vc" "$tip"|' "$1"
}
mut_PR_verified_head_mission_arg_raw() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^      mdir_rel="\$HANDOFF_DIR/\$(mission_id "\$MISSION")/"$|      mdir_rel="$HANDOFF_DIR/$MISSION/"|' "$1"
}
# CodeRabbit on PR #458, the body block. 4654284464: the state line of the body read is no longer
# read, and a PR that merged between the two calls is refused for a body nobody edits any more.
# 4654284466: the body is counted with no fence rule, and an example in a code block pays for a
# finding the body dropped.
mut_PR_body_merged_state_ignored() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^      if \[ "\$body_state" != MERGED \]; then$|      if true; then|' "$1"
}
mut_PR_body_kit_lines_counted_in_fence() {
  sed -i '/^gate_PR() {$/,/^}$/ { /^            fence { next }$/d }' "$1"
}
# Item 4 of 20261121-l3-gates-do-fim-da-linha (ADR 0024, decision 4): code committed after the round
# reopens REVIEW. Three mutants, one per rule of review_later_code_ok: the function passes every
# round; the DOCS writes: leaves the admitted paths (the world of the README.md commit catches it);
# the --not of the base refs goes away (the merge of the base and the merged mission catch it).
mut_REVIEW_later_code_unread() {
  sed -i '/^review_later_code_ok() {$/,/^}$/ s|^  frontmatter_has "\$round" reviewed_head \|\| return 0$|  return 0|' "$1"
}
mut_REVIEW_later_docs_writes_counted() {
  sed -i '/^review_later_code_ok() {$/,/^}$/ s|^  if \[ -n "\$gr" \] \&\& \[ -n "\$gd" \]; then globs="\$gr, \$gd"; else globs=""; fi$|  if [ -n "$gr" ]; then globs="$gr"; else globs=""; fi|' "$1"
}
mut_REVIEW_later_merged_mission_refused() {
  sed -i '/^review_later_code_ok() {$/,/^}$/ s| --not \${bases\[@\]+"\${bases\[@\]}"}||' "$1"
}

mut_PR_head_unreadable_passes() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^  if \[ -z "\$pr_live_state" \] \|\| ! \[\[ "\$pr_head" =~ ^\[0-9a-f\]{40,64}\$ \]\]; then$|  if false; then|' "$1"
}

# The kit lines of the handoffs (item 8 of 20261121-l3-gates-do-fim-da-linha). Without the
# comparison a body that dropped a finding about the kit merges and the finding is lost; with a quote
# counted, the template's own example (`> - kit:`) would owe the body a phantom line.
mut_PR_kit_lines_uncounted() {
  sed -i '/^gate_PR() {$/,/^}$/ s|^          if \[ "\${kit_k:-0}" -lt "\$kit_n" \]; then$|          if false; then|' "$1"
}
mut_PR_kit_lines_counted_in_quote() {
  sed -i '/^mission_kit_lines() {$/,/^}$/ s|^    /\^\[ \\t\]\*- kit:/ { n++ }$|    /^[ \\t>]*- kit:/ { n++ }|' "$1"
}
# The other half of "counts none in a quote or a fence" (finding #4 of r1 of L3): without the fence
# rule a `- kit:` line inside a code block of a handoff owes the body a line nobody wrote.
mut_PR_kit_lines_counted_in_fence() {
  sed -i '/^mission_kit_lines() {$/,/^}$/ { /^    fence { next }$/d }' "$1"
}

# Door 1 of the app-down escalation, and the sibling of RUN_blocked_not_escalated above in every
# respect: same range, same neutralisation, and the line substituted is textually distinct so
# neither mutant can apply to the other's door.
#
# Without it a dead app costs the SECOND session too and then lands on `no-progress` — the row the
# kaizen judge reads says "two sessions moved nothing" about a machine that was never up, which
# names neither the cause nor anyone who could act on it.
mut_RUN_app_down_not_escalated() {
  sed -i '/^      "$( \[ "$gate_rc" -eq 0 \] && echo pass || echo fail )" "$GATE_WHY" \\$/,/^    phases_run=$((phases_run + 1))$/ s|^    if app_down_escalation "$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}

# Door 2: the inline retry, and it is not symmetry. The marker is a global, `current_phase` runs in
# a subshell and cannot clear the parent's copy, and every gate but gate_QA leaves it alone — so
# without this door the marker outlives the LAP: the run carries on (the retry did move the disk),
# the next lap derives EXEC, and door 1 fires there, printing an APP_URL diagnosis over a phase
# that never ran an e2e and writing {phase: EXEC, kind: app-down} into the ledger. Measured on a
# copy while this was being written: `QA|app-down` became `EXEC|app-down`, the exact shape the
# handoff-blocked sibling paid for one house along.
mut_RUN_app_down_retry_not_escalated() {
  sed -i '/^    if \[ "$gate_rc2" -eq 0 \]; then$/,/^    if \[ "$moved2" = "false" \]; then$/ s|^    if app_down_escalation "$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}

# The death of a session, and the three properties that make it a Jidoka rather than a louder
# warning. Anchored on CODE and never on a line number, and each one is a HALF of an assertion
# whose other half is the budget-ceiling control — so a mutant that survived here would mean the
# control had stopped discriminating, not that the door is redundant.
#
# Door 1 — the first pass. Without it the runner reads the gate's own refusal as the last word,
# buys the retry that dies the same way, and files the pair as `no-progress`: an expired
# credential recorded as the pipeline spinning, which is what D12/D16 count as the kit's waste.
mut_RUN_session_died_not_escalated() {
  sed -i '/^      "$( \[ "$gate_rc" -eq 0 \] && echo pass || echo fail )" "$GATE_WHY" \\$/,/^    phases_run=$((phases_run + 1))$/ s|^    if session_died_escalation "$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}

# Door 2 — the inline retry, and it is not symmetry either. A token expires at a moment, and the
# moment falls between two sessions of one phase as readily as before the first. Without this
# door that run falls through to `moved2 == false` and writes the same `no-progress`, now bought
# at two sessions instead of one.
# ⚠️ ANCHORED ON THE WHOLE RETRY REGION, not on the gate-pass branch. The first spelling of this
# mutant opened its range at `if [ "$gate_rc2" -eq 0 ]; then`, which was below the door at the
# time. r1 of PR #46 moved the door ABOVE that branch and the range stopped containing it: the
# sed became a no-op and the mutant would have been scored a SURVIVOR — the same rotted-anchor
# failure `e29bee2` paid for one mission ago, arriving by the same route (a review fix moving the
# line the anchor was built around). The range now opens at the retry's own `local` declaration,
# which is the region's first line and cannot be crossed by a door moving inside it.
mut_RUN_session_died_retry_not_escalated() {
  sed -i '/^    local after2 moved2="false" gate_rc2=0$/,/^    if \[ "$moved2" = "false" \]; then$/ s|^    if session_died_escalation "$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}

# PLACEMENT, which is a different property from presence and cost a real defect to learn. r1 of
# PR #46 found the retry door sitting BELOW the gate-pass branch: a retry the environment killed
# whose gate happened to pass `continue`d into the next lap, the death was swallowed, and the run
# bought two more sessions against the same dead environment before blocking in the WRONG phase
# under the WRONG kind. Measured on the fixture, `3|EXEC|session-died|2` became
# `3|QA|no-progress|4`.
#
# Expressed as a GUARD rather than as a move of the line, and that is deliberate: "below the
# gate-pass branch" and "does not fire when the gate passed" are the same defect, and the guard
# spelling is one `s|…|…|` with no embedded newline — a multi-line `a\` here cannot be sourced by
# every shell that reads this catalogue, and a mutant that fails to load is scored a survivor.
mut_RUN_session_died_retry_door_below_gate_pass() {
  sed -i '/^    local after2 moved2="false" gate_rc2=0$/,/^    if \[ "$moved2" = "false" \]; then$/ s|^    if session_died_escalation "$phase"; then return 3; fi$|    if [ "$gate_rc2" -ne 0 ] \&\& session_died_escalation "$phase"; then return 3; fi|' "$1"
}

# The rule itself, and this is the expensive half to get wrong. Widening it to "any is_error"
# makes `error_max_budget_usd` stop the line — and that is REVIEW_MAX_ITER seen from down here,
# the kit's designed loop. With the two `result` clauses gone, `.result` is null on those
# sessions and `jq -r` prints the string "null", which is non-empty, so the marker arms: the
# fail-open wearing the shape of the fix. Four assertions die on it, all through the control.
mut_RUN_session_died_fires_without_cause() {
  sed -i 's@and (((.result // "") | type) == "string")@and true@; s@and ((.result // "") != "")@and true@' "$1"
}

# NOT IN THIS CATALOGUE, AND SAID OUT LOUD: the `SESSION_DIED_WHY=""` at the top of run_phase has
# no mutant, because removing it was MEASURED on a copy and the whole suite stayed green. The
# setter assigns on every real session and the doors are only reachable after one, so no fixture
# in this repo leaves a stale value where a door can read it. The line stays — it decides WHICH
# failure a future door produces — with its missing probe declared at the line itself. Registering
# a mutant nothing can catch would put a permanent survivor in the score.

# `sdd close` is post-merge and typed by a human, so the prompt says the authorization is already
# given. Reverted to the bare slash command, the session stops to ask a developer who is not in
# the room: US$ 0,86 and 43 s for nothing, measured 2026-09-16, and repeating it repeats the
# question. The assertion reads the stub's argv, so this mutant dies on the runner's own side of
# the boundary.
mut_RUN_close_prompt_bare() {
  sed -i 's@claude -p "$close_prompt"@claude -p "/ticket close $issue"@' "$1"
}

# `sdd status --no-gates` exists because deriving the phase IS the gate loop — a suite and an e2e
# for the question "where am I". Parsed as a no-op the flag still answers, and answers well, which
# is exactly why the assertion behind this mutant counts TEST_CMD invocations off the disk instead
# of timing the command: on this fixture both halves are fast and only the counter can tell them
# apart.
mut_STATUS_no_gates_runs_gates() {
  sed -i 's@--no-gates) no_gates=1 ;;@--no-gates) no_gates=0 ;;@' "$1"
}

mut_STATUS_leftovers_rewrites_index() {
  sed -i '/^session_leftovers() {/,/^}/ s/GIT_OPTIONAL_LOCKS=0 hat_status_lines/hat_status_lines/' "$1"
}

mut_STATUS_app_down_names_run() {
  sed -i '/^cmd_status() {/,/^}/ s/^    if \[ "\$next" = "QA" \] .*"\$GATE_APP_DOWN".*; then$/    if false; then/' "$1"
}

mut_STATUS_app_down_closed_unsaid() {
  sed -i '/^cmd_status() {/,/^}/ s/^        dim "  QA is closed on disk .*$/        :/' "$1"
}

mut_RUN_complete_close_unnamed() {
  sed -i '/^cmd_run() {/,/^}/ s/^      post_merge_hint$/      :/' "$1"
}

mut_STATUS_complete_close_unnamed() {
  sed -i '/^cmd_status() {/,/^}/ s/^    post_merge_hint$/    :/' "$1"
}

# The dry-run sensor checks both the boundary description and the actual Claude argv.
# The operator's MCP projection still requires the strict flag to suppress ambient servers.
mut_RUN_strict_mcp_dropped() {
  sed -i '/^run_phase() {/,/^}/ s/ --strict-mcp-config$//' "$1"
}
mut_RUN_disallowed_dropped() {
  sed -i '/^run_phase() {/,/^}/ s|^  disallowed="\$(hat_disallowed "\$pstep")"$|  disallowed="$ALLOWED_TOOLS"|' "$1"
}

# hat_guard_check goes blind: it still resets the marker and returns, so the door has nothing to
# read. check-autonomy.sh's "commits a code file stops the line" dies.
mut_RUN_hat_guard_blind() {
  sed -i '/^hat_guard_check() {/,/^}/ s|^  \[ -n "\$globs" \] \|\| return 0$|  return 0|' "$1"
}
# One probe per door, the rule this file's CLAUDE.md states for every port: a door removed is a
# lap the marker survives, and only the probe of THAT door notices. Range-addressed so each sed
# touches exactly one of the four identical lines.
mut_RUN_hat_door1_missing() {   # `0,/re/`: the FIRST door in file order, and only it (a range that re-opened deleted door 2 too)
  sed -i '0,/^    if hat_crossed_escalation "\$phase"; then return 3; fi$/ s||    :|' "$1"
}
mut_RUN_hat_door2_missing() {   # between the retry's gate_failed line and its gate-pass branch — where door 2 lives now
  sed -i '/^    gate_failed\["\$phase"\]="\$( \[ "\$gate_rc2" -eq 0 \]/,/^    if \[ "\$gate_rc2" -eq 0 \]; then$/ s|^    if hat_crossed_escalation "\$phase"; then return 3; fi$|    :|' "$1"
}
mut_RUN_hat_retry_door_missing() {
  sed -i '/^cmd_retry() {/,/^}/ s|^  if hat_crossed_escalation "\$phase"; then return 3; fi$|  :|' "$1"
}
mut_RUN_hat_close_door_missing() {
  sed -i '/^cmd_close() {/,/^}/ s|^  if hat_crossed_escalation "\$phase"; then return 3; fi$|  :|' "$1"
}
# The five findings the review of this branch turned into rules, one mutant each, each anchored on
# the line that IS the rule:
#  · the status half back to line mode — a name with a space is C-quoted and reads as outside
mut_RUN_hat_status_not_nul() {
  sed -i '/^hat_status_lines() {/,/^}/ s| status --porcelain -z --untracked-files=all | status --porcelain --untracked-files=all |' "$1"
}
#  · the replacement unquoted — `&` in TODO_FILE re-inserts the placeholder
mut_RUN_hat_expand_unquoted() {
  sed -i 's|^  s="\${s//\\\$TODO_FILE/"\$TODO_FILE"}"$|  s="${s//\\$TODO_FILE/$TODO_FILE}"|' "$1"
}
#  · the missing mirror ignored — the harness refuses the --agent and the run pays a no-progress
mut_RUN_hat_missing_mirror_ignored() {
  sed -i '/^run_phase() {/,/^}/ s|^  if \[ "\$PHASE_ENGINE" = claude \] && \[ -n "\$agent" \] && \[ ! -f "\$REPO_ROOT/.claude/agents/\$agent.md" \]; then$|  if false; then|' "$1"
}
#  · the close session armed but never checked
mut_RUN_hat_close_unchecked() {
  sed -i '/^cmd_close() {/,/^}/ s|^  hat_guard_check "\$phase" "\$close_before"$|  :|' "$1"
}

# Issue #51, part 2 (ADR 0012): whose commit it is. Every entry of the window read as the session's,
# the human's commit from another shell is the hat's crossing again — `hat-crossed`, and the two
# wrong remedies the #51 operator reached for. The differential of regimes 10-12 in
# check-autonomy.sh reads `foreign-commit` on one world and `hat-crossed` on the other.
mut_RUN_foreign_blamed_on_hat() {
  sed -i '/^hat_reflog_window() {/,/^}/ s@^    if \[ "$subj" = "$label" \] || \[\[ "$subj" == "$label:"\* \]\] || \[\[ "$subj" == "$label ("\* \]\]; then$@    if true; then@' "$1"
}

# Review r1 of the same mission, finding 1: the window summed entry by entry is WIDER than the net
# diff. A reviewer that checks another branch out and comes back touched every path the two
# branches differ in, and put it all back — summed, a false `hat-crossed` with the wrong remedy, the
# accusation #51 exists to end. Caught by `a round trip through another branch inside the window is
# not a crossing`.
mut_RUN_window_not_netted() {
  sed -i '/^hat_reflog_window() {/,/^}/ s@^  net="$(hat_diff_names "$before" "$head_now")"$@  net="$own_all$foreign_all"@' "$1"
}

# Finding 2: a rebase the session makes writes `<label> (start|pick|finish): …` (git 2.43). Without
# the third arm it reads as foreign — the session's own label printed under "without its label",
# with the concurrent-writer remedy. Caught by `a rebase the session makes is its own move`.
mut_RUN_rebase_read_as_foreign() {
  sed -i '/^hat_reflog_window() {/,/^}/ s@ || \[\[ "$subj" == "$label ("\* \]\]; then$@; then@' "$1"
}

# ...and the foreign commit that is armed but never stops: the door reads the other two markers
# only, the run goes on over a commit nobody in the pipeline made, and the fail-safe that keeps a
# session from stripping its own label to cross its hat for free is gone.
mut_RUN_foreign_not_stopped() {
  sed -i '/^hat_crossed_escalation() {/,/^}/ s@^  elif \[ -n "$FOREIGN_COMMIT_WHY" \]; then@  elif false; then@' "$1"
}

# With nothing recorded (no reflog), the window reads "zero entries of the session" instead of
# falling back to the range diff: every commit in the phase — the session's included — goes
# unexamined, and a repo without a reflog silently loses the hat guard. Caught by `without a reflog
# the guard blames the session as before`.
mut_RUN_reflog_fallback_blind() {
  sed -i '/^hat_reflog_window() {/,/^}/ s@^  \[ -n "$label" \] && \[ -n "$HAT_REFLOG_TOP" \] || return 1$@  [ -n "$label" ] \&\& [ -n "$HAT_REFLOG_TOP" ] || return 0@' "$1"
}
# The kit guard back to a warning: the marker is never armed, so KIT-TOUCHED is a line and not a
# stop — the 2d28d13 world. KG1's "rc:3 kind:kit-touched" dies.
# HAT_WRITES_EXTRA — the project's exception. THREE mutants and not one, because the three fail
# open INDEPENDENTLY: a key nothing reads, a guard that admits traversal, and a guard that admits
# a metacharacter are three different holes, and one mutant for "the key" would let two of them rot
# while staying green. The second and third matter most: this key WIDENS a permission and its value
# is dropped into hat_path_allowed's `case "$f" in $g)`, a shell GLOB — the direction `ADR_DIR=*`
# took when it built `*/**` and handed a hat most of the repo (CWE-863, PR #45).
# The qa bug template's genre field. Anchor 3 blocks on an ABSENT `Closable by:` and nothing but
# the installer ever writes that field into the template the qa-report skill copies from — so a
# fresh target discovers the contract by paying a QA lap for it. Two mutants, because the seeder
# and the check fail open independently: a seeder that stopped inserting leaves preflight red (the
# operator at least hears about it), while a check that stopped asking leaves a repo silently
# shipping blocking bugs.
# cmd_install goes back to reading $QA_DOCS_PATH — a variable it never loads, because it does not
# call load_config — instead of the $inst_qadocs it sources itself. A repo whose QA tree is not at
# docs/qa then gets the default seeded (or nothing), while cmd_preflight checks the configured
# path and keeps naming `sdd install --force` as the remedy: the two commands point at each other
# over different files and the pair never converges.
mut_INSTALL_bug_template_wrong_qa_path() {
  sed -i 's|^  local bugtpl="$REPO_ROOT/$inst_qadocs/templates/bug.md"$|  local bugtpl="$REPO_ROOT/${QA_DOCS_PATH:-docs/qa}/templates/bug.md"|' "$1"
}
mut_INSTALL_bug_template_not_seeded() {
  sed -i 's%^    sed -i "0,/.*bugtpl"$%    :%' "$1"
}
mut_PREFLIGHT_bug_template_blind() {
  sed -i 's%^    _fail "qa bug template lacks.*%    :%' "$1"
}
mut_RUN_hat_extra_ignored() {   # the sum never happens: the key parses, validates, and is dropped
  sed -i '/^hat_writes() {/,/^}/ s|^  extra="\$(hat_writes_extra_for "\$hat")"$|  extra=""|' "$1"
}
# `#` and not `|` as the s/// delimiter: the line this one matches CONTAINS `|` (the `''|.|..`
# alternation), and a `|` delimiter closes the command three characters in. The sed then failed
# with "unknown option to `s'" and changed nothing — a mutant the catalogue would have gone on
# reporting as caught. Found by proving the mutant on a copy before adding it, the rite the r1 of
# PR #46 paid for.
mut_RUN_hat_extra_unguarded() {   # traversal admitted — `../x` hands a hat a path above the checkout
  sed -i "/^hat_extra_path_ok() {/,/^}/ s#^      ''|\.|\.\.) return 1 ;;\$#      '') return 1 ;;#" "$1"
}
mut_RUN_hat_extra_glob_chars() {   # a metacharacter outside the `/**` tail admitted — `docs/*` is a pattern, not a path
  sed -i '/^hat_extra_path_ok() {/,/^}/ s|^      \*\[!A-Za-z0-9\._-\]\*) return 1 ;;$|      :) return 1 ;;|' "$1"
}
# The field separator goes back to a TAB at all four sites — emitter and three readers — which is
# how it was written. `read` discards leading IFS *whitespace* even under a one-character IFS, and
# tab is that whitespace, so a line whose first field is EMPTY arrives shifted one to the left. An
# entry with no `:` is precisely the line whose hat is empty by construction, so load_config's
# `[ -n "$_hwx_hat" ]` clause became unreachable and the operator who forgot the colon was told the
# kit has no `agents/docs/foo.md.md`. Global on purpose: a separator is a contract between an
# emitter and its readers, and flipping one side would be a different (louder) defect.
mut_RUN_hat_extra_empty_hat_shifted() {
  sed -i 's|x1f|t|g' "$1"
}
# The newline clause goes. The parser's `read -r -a` sees one LINE, so a two-line value — legal
# shell, and the natural way to spell a long list in a config file — took its first line and
# dropped the rest with rc 0 and no warning; both callers share the parser, so nothing contradicted
# anything and the operator read the still-blocked phase as the key not working.
# The pathless entry goes back to being dropped by the parser, so the validator never sees it and
# `HAT_WRITES_EXTRA="sdd-qa:"` is accepted in silence — an exception declaring nothing, which is
# what the hat-not-found clause beside it exists to refuse.
mut_RUN_hat_extra_pathless_admitted() {
  # `@` and not `|` as the delimiter: the line being matched contains `||`, and the first of those
  # pipes ended the pattern — the sed died with "unknown option to `s'" and the mutant changed
  # NOTHING while reporting a clean run. The catalogue would have carried a protection nobody had.
  sed -i 's@^    \[ "\$emitted" = 1 \].*@    :@' "$1"
}
mut_RUN_hat_extra_newline_admitted() {
  sed -i 's|) die "HAT_WRITES_EXTRA contains a newline|) : "HAT_WRITES_EXTRA contains a newline|' "$1"
}
# The path refusal stops naming the value it refused. The gate still dies, so a probe that asserts
# only "it died" stays green — which is what the traversal assertion did while its needle was the
# bare `..`, a string the message's own boilerplate ("relative, no '..'") contains for every one of
# the four path refusals. This mutant is the reason that needle is now the value.
mut_RUN_hat_extra_path_unnamed() {
  sed -i "s|HAT_WRITES_EXTRA path '\$_hwx_path' (hat \$_hwx_hat)|HAT_WRITES_EXTRA path (hat \$_hwx_hat)|" "$1"
}
mut_RUN_kit_touched_silent() {
  sed -i '/^kit_guard_check() {/,/^}/ s|^    KIT_TOUCHED_WHY="the kit at |    : "the kit at |' "$1"
}
# Issue #139: the runner measures that the kit moved, never who moved it. One mutant puts the old
# accusation back in the row; the other sends every reading to the hat remedy, which tells a human
# who was working on the kit to undo their own work.
mut_RUN_kit_touched_accuses_session() {
  sed -i '/^kit_guard_check() {/,/^}/ s|— who edited it was not measured: a session of this mission, or someone working on the kit in parallel"$|— a session committing outside its mission'"'"'s repo"|' "$1"
}
mut_RUN_kit_touched_remedy_generic() {
  sed -i '/^hat_crossed_escalation() {/,/^}/ s|^  elif \[ "$kind" = "kit-touched" \]; then$|  elif false; then|' "$1"
}

# The init line goes unread: mcp_seen/tools_leaked are always "" (null in the row), and a
# session that saw the human's Jira is indistinguishable from one that saw nothing. Dies on
# "an MCP server the hat did not declare … stop the line".
mut_RUN_init_blind() {
  sed -i '/^hat_init_facts() {/,/^}/ s|^  \[ -n "\$init" \] \|\| return 0$|  return 0|' "$1"
}

# The harness version is fetched from the init line and dropped: every session row reads
# `harness: null`, the way it did until 2026-09-06, when a 2.1.259 -> 2.1.263 bump inside a window
# took Bash from every hat and no row said so. check-autonomy's "the harness version is read off
# the init line into the row" dies on the fixture's own value.
mut_RUN_harness_blind() {
  sed -i 's|^  LAST_PHASE_HARNESS="$( jq -r '"'"'.claude_code_version // .codex_cli_version // ""'"'"' <<< "$init" 2>/dev/null )" \|\| LAST_PHASE_HARNESS=""$|  LAST_PHASE_HARNESS=""|' "$1"
}

# The row carries the version and the slice the judge reads does not: `sdd kaizen --series`
# answers an empty list for every version. Its sibling is the mutant above; what this one
# isolates is the READER. "series: the slice lists the harness versions its sessions ran on" dies.
mut_RUN_series_harness_blind() {
  sed -i 's|^         harness: ($sess \| map(.harness // empty) \| unique),$|         harness: [],|' "$1"
}

# The context bill goes silent. The target's CLAUDE.md plus its .claude/rules/ is ~73% of the fixed
# prefix every turn of every phase carries, and it is the one term the kit deliberately does not
# cut — so making it VISIBLE is the entire contribution, and a preflight that stopped printing it
# would leave a repo whose rulebook doubled to find out from an invoice. Caught by "the context
# bill is reported" in check-preflight.sh.
mut_PREFLIGHT_context_bill_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s@^    ok "context bill: @    : "@' "$1"
}

# The `[ -f "$cb" ] || continue` guard comes off the loop. On a repo with no .claude/rules/ the
# glob stays literal, `wc -c` fails on a path that does not exist, and under `set -o pipefail` the
# arithmetic that consumes it takes the WHOLE preflight down — on the repo shape most targets have.
# It is the `guard:` class CLAUDE.md names, here in the preflight rather than in health. Caught by
# "the context bill is reported" in check-preflight.sh, whose fixture has neither file.
mut_PREFLIGHT_context_bill_unguarded() {
  sed -i '/^cmd_preflight() {/,/^}/ s@^      \[ -f "$cb" \] || continue$@      :@' "$1"
}

# The auth probe of preflight, back to its 2026-09-05 shape: no --agent, so the session it fires
# is not the one run_phase fires, and a hat that boots without Bash reads green. check-preflight's
# flag-sensitive stub B answers WITH Bash when nobody asks as the hat, so "a hat that boots without
# Bash is named by the probe" dies.
mut_PREFLIGHT_hat_probe_without_agent() {
  sed -i 's|^    if \[ -n "\$hat" \] && \[ -f "\$REPO_ROOT/.claude/agents/\$hat.md" \]; then probe_agent=(--agent "\$hat"); fi$|    probe_agent=()|' "$1"
}

# The init line is fetched and never read: the branch that names a hat without Bash is gone, and
# the marker in the answer buys the green again. Same stub B; "and the marker in the answer does
# not buy a green over a missing tool" dies.
mut_PREFLIGHT_bash_in_init_unchecked() {
  sed -i 's|^    elif \[ -n "\$probe_init" \] && ! jq -e '"'"'.tools // \[\] \| index("Bash") != null'"'"' <<< "\$probe_init" >/dev/null 2>&1; then$|    elif false; then|' "$1"
}

# Issue 87, the money keys of the probe's result line, one mutant per half. MONEY_KEYS_UNCHECKED: the
# probe stops asking, and a CLI that renamed `total_cost_usd` would blind the mission budget with
# preflight green — caught by `a result line with the cost key renamed is named by preflight` in
# check-preflight.sh. NUM_TURNS_UNCHECKED: only the cost is asked, and the rename of `num_turns`
# goes unseen — caught only by `a result line without num_turns is named by preflight`, which is why
# it has a mutant of its own rather than riding the first.
mut_PREFLIGHT_money_keys_unchecked() {
  sed -i 's/^      if jq -e '"'"'(\.total_cost_usd | type) == "number" and (\.num_turns | type) == "number"'"'"' <<< "\$probe_result" >\/dev\/null 2>&1; then$/      if true; then/' "$1"
}
mut_PREFLIGHT_num_turns_unchecked() {
  sed -i 's/^\(      if jq -e '"'"'(\.total_cost_usd | type) == "number"\) and (\.num_turns | type) == "number"\('"'"' <<< "\$probe_result"\)/\1\2/' "$1"
}

# ADR 0019 §3, the third door: the template probe of preflight, one mutant per thing it owes.
# TEMPLATE_READ_UNCHECKED: the refusal is printed by the ok arm, so a harness that denies the kit's
# read rule leaves preflight green — caught by "preflight fails when the kit rule alone cannot read
# the templates" (check-preflight.sh), whose needles carry the arm's prefix. The others change only
# what the session is HANDED, and the argv assertions own them, since the stub answers whatever the
# fixture says: READS_SETTINGS loads the user's settings again (where an additionalDirectories reads
# the template with no rule) — "the template probe runs with no settings and carries the kit rule";
# the verdict goes red too, only because the stub recognises the probe by its empty
# --setting-sources. ALLOWLIST_WIDENED puts "$ALLOWED_TOOLS" back in front of the rules, where a
# broad `Read` of the target answers for them (Codex P3 on PR #315) — both argv assertions, the one
# above (`rule:no-rule`) and "the template probe carries only the kit read rules, never
# ALLOWED_TOOLS", with `[Bash Read]` first. RULE_DROPPED stops calling kit_template_rules: since R3
# the probe then fails by name and opens no session, so the verdict, the refusal's sentence and both
# argv assertions go red (`no-argv`); the no-rule assertion stays green there, since its copy fails
# by the same guard. EMPTY_UNGUARDED drops that guard, and the probe opens a session whose
# --allowedTools takes the next flag for its value — caught only on the sensor's sabotaged copy of
# the kit, by "a kit_template_rules that prints no rule fails the template probe by name, with no
# session", `named:0 … session:1`. READS_EVERY_RULE hands the probe kit_read_rules whole again, the
# shape before R7 (Codex P3 in the fifth round on PR #315): a READ_EXTRA entry that covers the kit
# reads the template in place of the templates' rule — caught by "the template probe carries the
# templates rule alone, never a READ_EXTRA rule that covers the kit", `covering:probe=` with the
# entry's rule second, and `sabotaged:…ok=1` over a broken templates rule. Measured one by one on a
# copy of the kit.
mut_PRE_template_read_unchecked() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          _fail "a session with NO settings and the kit read rules alone|          ok "a session with NO settings and the kit read rules alone|' "$1"
}
mut_PRE_template_probe_reads_settings() {
  sed -i '/^cmd_preflight() {/,/^}/ s|--setting-sources "" --allowedTools ${tpl_rules|--setting-sources "user,project,local" --allowedTools ${tpl_rules|' "$1"
}
mut_PRE_template_probe_allowlist_widened() {
  sed -i '/^cmd_preflight() {/,/^}/ s|--setting-sources "" --allowedTools ${tpl_rules|--setting-sources "" --allowedTools "$ALLOWED_TOOLS" ${tpl_rules|' "$1"
}
mut_PRE_template_probe_rule_dropped() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^    mapfile -t tpl_rules < <(kit_template_rules)$|    :|' "$1"
}
mut_PRE_template_probe_reads_every_rule() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^    mapfile -t tpl_rules < <(kit_template_rules)$|    mapfile -t tpl_rules < <(kit_read_rules)|' "$1"
}
mut_PRE_template_probe_empty_unguarded() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^    elif \[ "${#tpl_rules\[@\]}" -eq 0 \]; then$|    elif false; then|' "$1"
}
# Codex P2 in the second round on PR #315, one mutant per arm R4 gave the template probe's verdict.
# SILENT_UNNAMED: the `_fail` of the no-session arm becomes a no-op, the shape before R4 — a stream with no init
# line and no result line ends the chain saying nothing, and preflight is green over a rule it never
# measured; caught by "a template probe that emits no init and no result fails by name, and a dead
# CLI fails once" (check-preflight.sh), `empty:named=0` and `garbage:named=0`. DEAD_COUNTED_TWICE:
# the exception of the dead CLI comes off, and a CLI that answers neither probe fails twice for one
# cause — the same assertion, `dead:fails=2`.
mut_PRE_template_probe_silent_unnamed() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^            _fail "the template probe got no init line and no result line it could read|            : "the template probe got no init line and no result line it could read|' "$1"
}
mut_PRE_template_probe_dead_counted_twice() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          if \[ -n "\$probe_silent" \]; then$|          if false; then|' "$1"
}
# Codex P2 in the fourth round on PR #315: the verdict names the outcome of the Read once, and one
# mutant per rule R6 gave it. ERROR_WARNED: the errored arm prints a warning instead of a failure, so
# a Read that came back with an error leaves preflight green again, only louder than before R6 —
# caught by "the template probe names the outcome of its Read once, and a Read that comes back with
# an error fails by name" (check-preflight.sh), `string:arm=none,…,more=0`. DEFAULT_GREEN: the
# default of the `case` prints `ok`, so an outcome the classifier prints and no arm knows reads as
# the rule working — caught only on the sensor's sabotaged copy of the kit, by "an outcome the
# template probe's verdict does not know fails by name, never green", `arm:none … more:0`.
# ERROR_OVER_READ: the precedence is inverted below `read`, and a Read retried after an error is an
# error — the first assertion, `retried=errored`. ERROR_OVER_DENIED: inverted above `denied`, and the
# real denied stream, whose tool_result carries is_error too, is an error with no denial — the first
# assertion, `denied=errored`, and "preflight fails when the kit rule alone cannot read the
# templates", whose denial needle no longer prints.
mut_PRE_template_outcome_error_warned() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          _fail "the template probe'"'"'s Read of|          warn "the template probe'"'"'s Read of|' "$1"
}
# L4 item 12: read_rules_cover matches off the stream again, leaving kit_read_rules writing into a
# pipe with no reader at the first covering rule.
mut_PRE_read_rules_cover_stream_read() {
  sed -i '/^read_rules_cover() {/,/^}/ { s|^  for rule in \${rules\[@\]+"\${rules\[@\]}"}; do$|  while IFS= read -r rule; do|; s|^  done$|  done < <(kit_read_rules)| }' "$1"
}
# L4 item 11: the dirty-tree failure names no path again.
mut_PRE_dirty_paths_unnamed() {
  sed -i '/^cmd_preflight() {/,/^}/ { /head -n 10 <<< "\$_pf_dirty"/d }' "$1"
}
# L4 item 11: the exclude file is named even when a tracked path is dirty.
mut_PRE_dirty_exclude_always_named() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^    if \[ -z "\$resume_mission" \] && ! grep -qv '"'"'^?? '"'"' <<< "\$_pf_dirty"; then$|    if [ -z "$resume_mission" ]; then|' "$1"
}
# L4 item 6: the Bash probe's ok reads the answer again, not the Bash tool_result.
mut_PRE_bash_probe_reads_answer() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^    elif \[ "\$probe_ran" = ran \] && \[ -n "\$probe_init" \]; then$|    elif grep -q '"'"'sdd-preflight-ok'"'"' <<< "$probe_answer" \&\& [ -n "$probe_init" ]; then|' "$1"
}
# L4 item 6: any tool_use counts as the Bash call, whatever its name.
mut_PRE_bash_probe_any_tool_result() {
  sed -i '/^cmd_preflight() {/,/^}/ s|select(.type == "tool_use" and .name == "Bash") \| .id \] as \$ids$|select(.type == "tool_use") \| .id ] as $ids|' "$1"
}
# L4 item 6: the ok claims the tool list with no init line behind it.
mut_PRE_bash_probe_tool_list_blind() {
  sed -i '/^cmd_preflight() {/,/^}/ s|executes commands (a Bash tool_result carried the marker; no init line, so the tool list was not read)|executes commands (OAuth + Bash in the tool list + permission)|' "$1"
}
# L4 item 15: the hooks and the skills the probe session's init line carries.
mut_PRE_hooks_unlisted() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          dim "  ---  hooks the probe session ran — |          : "  ---  hooks the probe session ran — |' "$1"
}
mut_PRE_hook_failure_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s/| select(.exit_code != 0 or .outcome != "success")$/| select(false)/' "$1"
}
mut_PRE_skill_absent_from_init_warned() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          _fail "skill \$sk_init, which the|          warn "skill $sk_init, which the|' "$1"
}
mut_PRE_skill_init_blind() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^      if jq -e '"'"'(.skills \| type) == "array"'"'"' <<< "\$probe_init" >/dev/null 2>&1; then$|      if true; then|' "$1"
  sed -i '/^cmd_preflight() {/,/^}/ s|^    if \[ -n "\$probe_init" \]; then$|    if true; then|' "$1"
}
mut_PRE_todo_shape_unmeasured() {
  sed -i '/^cmd_preflight() {/,/^}/ s|warn "the shape of TODO_FILE was not measured|: "the shape of TODO_FILE was not measured|' "$1"
}
mut_PRE_todo_shape_fails() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^        warn "TODO_FILE does not hold its shape|        _fail "TODO_FILE does not hold its shape|' "$1"
}
mut_PRE_todo_optin_always_named() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          \*check-todo.sh\*) ;;$|          *check-todo.sh-never*) ;;|' "$1"
}
mut_PRE_todo_preamble_stale_silent() {
  sed -i '/^todo_preamble_say() {/,/^}/ s|^    stale) warn "the preamble of|    stale) : "the preamble of|' "$1"
}
mut_PRE_todo_preamble_author_warned() {
  sed -i '/^todo_preamble_say() {/,/^}/ s|^    author) dim "  the preamble of|    author) warn "the preamble of|' "$1"
}
mut_INSTALL_todo_preamble_unchecked() {
  sed -i '/^cmd_install() {/,/^}/ s|^    todo_preamble_say "\$inst_todo"|    : todo_preamble_say "$inst_todo"|' "$1"
}
# L5 item 4: install keeps an untouched seed, accepts a partial match, or preflight stays silent.
mut_INSTALL_seed_other_lang_kept() {
  sed -i '/^cmd_install() {/,/^}/ s/^  elif other_seed=.*todo_other_language_seed.*; then$/  elif false; then/' "$1"
}
mut_INSTALL_seed_edited_replaced() {
  sed -i '/^todo_other_language_seed() {/,/^}/ s@ = "\$blob" ]; then@ = "$(head -c "$(wc -c < "$candidate")" "$1" | git hash-object --stdin)" ]; then@' "$1"
}
mut_PRE_seed_other_lang_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s/^      warn "\$TODO_FILE is still the untouched seed/      : "$TODO_FILE is still the untouched seed/' "$1"
}
# L4 item 7: sdd run and sdd retry stop before the session the harness will deny a skill.
mut_RUN_skill_uncovered_not_stopped() {
  sed -i '/^cmd_run() {/,/^}/ s|then phase_skills_check run; fi$|then phase_skills_check preflight; fi|' "$1"
}
mut_RETRY_skill_uncovered_not_stopped() {
  sed -i '/^cmd_retry() {/,/^}/ s|then phase_skills_check run; fi$|then phase_skills_check preflight; fi|' "$1"
}
mut_RUN_skill_broken_not_stopped() {
  sed -i '/^phase_skills_check() {/,/^}/ s|^        _skill_stop "skill \$sk is not where the harness loads it|        warn "skill $sk is not where the harness loads it|' "$1"
}
mut_RUN_skill_dry_run_stops() {
  sed -i '/^phase_skills_check() {/,/^}/ s|^    if \[ "\$voice" = "run" \] && \[ "\${DRY_RUN:-0}" != "1" \]; then|    if [ "$voice" = "run" ]; then|' "$1"
}
mut_RUN_skill_missing_stops() {
  sed -i '/^phase_skills_check() {/,/^}/ s|^    warn "skills not found:|    _skill_stop "skills not found:|' "$1"
}
mut_PRE_test_cmd_stragglers_unnamed() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          warn "TEST_CMD left a process running after it exited:|          : "TEST_CMD left a process running after it exited:|' "$1"
}
mut_PRE_test_cmd_stragglers_print_args() {
  sed -i '/^test_cmd_stragglers() {/,/^}/ s|comm="\$(cat "/proc/\$pid/comm" 2>/dev/null|comm="$(tr "\\0" " " < "/proc/$pid/cmdline" 2>/dev/null|' "$1"
}
mut_PRE_lint_absent_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^  if has_mutation_catalogue "\$REPO_ROOT" \&\& ! command -v shellcheck|  if false \&\& ! command -v shellcheck|' "$1"
}
mut_RUN_kit_off_branch_silent() {
  sed -i '/^kit_stale_check() {/,/^}/ s|^    warn "the kit at \$home is a checkout of branch|    : "the kit at $home is a checkout of branch|' "$1"
}
mut_RUN_kit_behind_silent() {
  sed -i '/^kit_stale_check() {/,/^}/ s|^    warn "the kit at \$home is \$behind commit(s) behind|    : "the kit at $home is $behind commit(s) behind|' "$1"
}
mut_RUN_kit_reads_target_branch() {
  sed -i '/^kit_stale_check() {/,/^}/ s|^  def="\${def#origin/}"$|  def="${DEFAULT_BRANCH:-${def#origin/}}"|' "$1"
}
mut_KAIZEN_hat_guard_first_door_dropped() {
  sed -i '/^cmd_kaizen() {/,/^}/ { /^  autonomy_session_row "KAIZEN" "1" "false"/,/^  if \[ "\$gate_rc" -eq 0 \]; then$/ s|^  if hat_crossed_escalation "\$phase"; then return 3; fi$|  :| }' "$1"
}
mut_KAIZEN_hat_guard_retry_door_dropped() {
  sed -i '/^cmd_kaizen() {/,/^}/ { /^  autonomy_session_row "KAIZEN" "1" "true"/,/^  if \[ "\$gate_rc" -eq 0 \]; then$/ s|^  if hat_crossed_escalation "\$phase"; then return 3; fi$|  :| }' "$1"
}
mut_KAIZEN_hat_guard_unarmed() {
  sed -i '/^cmd_kaizen() {/,/^}/ s|^  hat_guard_arm$|  :|' "$1"
}
# The setter of the marker, at the first door (r1 #6 of the L4): the two doors and the arm had a
# mutant each, the read between them none.
mut_KAIZEN_hat_guard_check_dropped() {
  sed -i '/^cmd_kaizen() {/,/^}/ s#^  hat_guard_check "\$phase" "\${before%%|\*}"$#  :#' "$1"
}
mut_RUN_agent_missing_worktree_names_install() {
  sed -i '/^run_phase() {/,/^}/ s|^    if repo_is_linked_worktree "\$REPO_ROOT"; then$|    if false; then|' "$1"
}
mut_PRE_template_outcome_default_green() {
  sed -i '/^cmd_preflight() {/,/^}/ s|^          _fail "the template probe'"'"'s verdict got an outcome it does not know|          ok "the template probe'"'"'s verdict got an outcome it does not know|' "$1"
}
mut_PRE_template_outcome_error_over_read() {
  sed -i '/^cmd_preflight() {/,/^}/ s#^            elif any(\$results\[\]; .is_error != true) then "read"$#            elif any($results[]; .is_error != true) and (any($results[]; .is_error == true) | not) then "read"#' "$1"
}
mut_PRE_template_outcome_error_over_denied() {
  sed -i '/^cmd_preflight() {/,/^}/ s#\.tool_input\.file_path == \$p) then "denied"$#.tool_input.file_path == $p) and (any($results[]; .is_error == true) | not) then "denied"#' "$1"
}

# ADR 0019 §2, what the phases will not be able to read — the two warnings of preflight, and the four
# rules that decide them. A warning that goes quiet fails OPEN: the target meets the denial in a run
# already paid for. MISSING_SILENT: the READ_EXTRA entry absent from this machine is no longer named —
# caught by "preflight warns about a READ_EXTRA directory that does not exist, and only about it"
# (check-preflight.sh), `absent:0`. UNDECLARED_SILENT: a skill found and covered by no rule is never
# named — caught by "preflight names a skill it finds that READ_EXTRA does not declare, with the entry
# to add", `warned=0`. Both measured one by one on a copy of the kit.
mut_PRE_read_extra_missing_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s#^      || warn "READ_EXTRA names \$_rx_dir, which does not exist.*$#      || :#' "$1"
}
mut_PRE_undeclared_skill_silent() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^    if read_rules_cover "\$SKILL_FOUND_DIR" && read_rules_cover "\$sk_real"; then continue; fi$#    continue#' "$1"
}
# COVER_UNSLASHED: a rule covers what merely BEGINS with its directory, so `…/ticket` covers
# `…/ticket-x` — caught by "a plugin skill is covered by the directory above its version, and never
# by a sibling that shares a prefix", `sibling:…warned=0`. COVER_UNRESOLVED: the target of a
# symlinked skill is never held to the rules, and the parent above the link reads as enough, which
# the harness denies (p10 of ADR 0019) — caught by "a skill reached through a symlink is covered only
# with its target, and a skill in the repo needs no entry", `above:…warned=0`.
mut_PRE_skill_cover_unslashed() {
  sed -i '/^read_rules_cover() {/,/^}/ s#^    case "\$p" in "\$dir"|"\$dir"/\*) return 0 ;; esac$#    case "$p" in "$dir"*) return 0 ;; esac#' "$1"
}
mut_PRE_skill_cover_unresolved() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^    sk_real="\$(readlink -f -- "\$SKILL_FOUND_DIR" 2>/dev/null)" || sk_real="\$SKILL_FOUND_DIR"$#    sk_real="$SKILL_FOUND_DIR"#' "$1"
}
# The entry the warning hands over. ENTRY_VERSIONED: the plugin's entry keeps its version directory,
# which the next update orphans and which never covers the plugin directory the cache walk names —
# the warning would outlive its own advice. Caught first by the undeclared-skill assertion, where the
# plugin directory found gets a second copy of its name (`…/codereview/codereview`), and then by the
# plugin-below one, `bare:…entry=…/2.0.0`.
# ENTRY_HOME_UNWRITTEN: the entry comes back absolute under $HOME, and the tracked .sdd/config.sh would
# name the user — caught by the undeclared-skill assertion, whose entry is spelled `$HOME/…`.
mut_PRE_skill_entry_versioned() {
  sed -i '/^skill_read_entry() {/,/^}/ s#entry="\$entry/\${rel%%/\*}" ;;$#entry="$entry/${rel%%/*}"; rel="${rel\#*/}"; entry="$entry/${rel%%/*}" ;;#' "$1"
}
mut_PRE_skill_entry_home_unwritten() {
  sed -i '/^skill_read_entry() {/,/^}/ { /^    case "\$entry" in "\$home"\/\*) entry=/ s/.*/    :/ }' "$1"
}
# TARGET_REFUSED_UNDECLARED: the declared skill whose symlink target the grammar refuses falls back
# to the undeclared warning, which hands back the very entry already declared — the loop with no way
# out of r1 #1 of the final review. Caught by "a declared skill whose symlink target the grammar
# refuses is named as such, never as undeclared" (check-preflight.sh), `decl:refused=0,…,add=1`.
mut_PRE_skill_target_refused_undeclared() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^    if read_rules_cover "\$SKILL_FOUND_DIR" && ! read_extra_dir_ok "\$sk_real"; then$#    if false; then#' "$1"
}
# CACHE_REGISTRY_UNNAMED: the warning about a skill found under the plugin cache stops saying the
# cache may hold more than one copy and that installed_plugins.json names the one the harness loads
# (r1 #2 of the final review). Caught by "a skill found in the plugin cache is warned with
# installed_plugins.json named, since the cache may hold more than one copy" (check-preflight.sh),
# `cache:copies=0,file=0,which=0`.
mut_PRE_skill_cache_registry_unnamed() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^\(        denied its references outside the repo (a DENIED line in the journal)\.\)\$sk_cache In #\1 In #' "$1"
}
# REGISTRY_IGNORED: skill_findable skips every copy installed_plugins.json records — the plain form
# falls back to the first copy `find` meets in directory order, and since Codex r7 the plugin form
# reads the install as broken; either way the warning stops naming the copy the harness loads (r1 #2
# of the final review). Caught by "the copy installed_plugins.json records is the one held to the
# rules, and an unreadable registry falls back to the cache" (check-preflight.sh), `bare:where=0`.
mut_PRE_skill_registry_ignored() {
  sed -i '/^skill_findable() {/,/^}/ s#^    \[ -d "\$p/skills/\$name" \] || continue$#    continue#' "$1"
}
# Codex r3 #1 on PR #315: the registry counts only under the key of the plugin named after the skill
# (plugin_install_paths, the reader skill_findable and health_provenance share). REGISTRY_ANY_PLUGIN:
# the key filter comes off, and the first user-scope install of ANY plugin that ships a
# `skills/<name>` is the copy held to the rules — caught by "a plugin skill is looked up in the
# registry only under its own plugin key, never another plugin" (check-preflight.sh), `other:where=0`.
# REGISTRY_PREFIX_UNBOUNDED: the prefix loses its `@`, and `codereview-x@mk` reads as codereview's —
# the same assertion, `prefix:where=0` alone. The grade table's world in check-health.sh lists one
# plugin only, so neither moves it; the preflight's worlds are the ones that list two.
mut_PRE_registry_any_plugin() {
  sed -i '/^plugin_install_paths() {/,/^}/ s#to_entries\[\] | select(.key | startswith($k)) | .value\[\]?#to_entries[] | .value[]?#' "$1"
}
mut_PRE_registry_prefix_unbounded() {
  sed -i '/^plugin_install_paths() {/,/^}/ s#--arg k "\${2:-}@"#--arg k "${2:-}"#' "$1"
}
# Codex r7 on PR #315: the skill is looked up by the FORM its phase invokes it by. All seven are
# caught by check-preflight.sh. PLUGIN_FORM_PLAIN_DIRS_FIRST: skill_findable reads the plain skills
# directories for `<plugin>:<skill>` too, ahead of the registry, and a plain `<root>/skills/codereview`
# is taken for the copy REVIEW loads (#1) — caught by "a skill the phase invokes as plugin:skill is
# looked up in the plugin registry before any plain skills directory", `bare:cr=0/1`.
# PLUGIN_FORM_ASKED_PLAIN: the preflight asks for `codereview` plain, so the plain path runs — caught
# by the same assertion, and by "preflight asks for each third-party skill in the form a phase
# invokes it, read off the hats and phase_slash", whose two sides then differ.
# BROKEN_INSTALL_TO_CACHE: a registry that records the plugin with no install holding the skill falls
# through to the cache, which hands back a stale copy (#2) — caught by "a recorded plugin install that
# lacks the skill is warned as broken, never replaced by a cache copy", `broken:broken=0,…,stale=2`.
# BROKEN_INSTALL_UNNAMED: the broken install reads as a skill not found, and its own warning, with the
# registry, the installPath and the remedy, never prints — the same assertion, `broken=0,any=0`.
# BROKEN_REASON_NOT_RESET: SKILL_BROKEN_WHY keeps the last broken skill's reason, and `ticket`, missing
# after it, is warned as broken too — the same assertion, `reset:broken=1,any=2`. Defined and not
# reset, never deleted: with no assignment at all `set -u` kills the first miss, a red that measures
# the unbound variable and not the reset.
# PLAIN_FORM_MARKED_BROKEN: the broken install is no longer the plugin form's alone, and `ticket`, whose
# own key records an install without the skill, stops reaching the cache — `plain:any=1`.
# BROKEN_REPORTED_PRESENT: the "present" line prints with a broken install among the skills —
# `broken:…,present=1`.
mut_PRE_plugin_form_plain_dirs_first() {
  sed -i '/^skill_findable() {/,/^}/ s#^  if \[ "\$plugin" = "\$form" \]; then$#  if :; then#' "$1"
}
mut_PRE_plugin_form_asked_plain() {
  sed -i '/^phase_skills_wanted() {/,/^}/ s#^  SKILLS_WANTED=(codereview:codereview)#  SKILLS_WANTED=(codereview)#' "$1"
}
mut_PRE_broken_install_to_cache() {
  sed -i '/^skill_findable() {/,/^}/ s#^  if \[ "\$plugin" != "\$form" \] && \[ -n "\$recorded" \]; then$#  if false; then#' "$1"
}
mut_PRE_broken_install_unnamed() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^      if \[ -n "\$SKILL_BROKEN_WHY" \]; then$#      if false; then#' "$1"
}
mut_PRE_broken_reason_not_reset() {
  sed -i '/^skill_findable() {/,/^}/ s#^  SKILL_FOUND_DIR=""; SKILL_BROKEN_WHY=""$#  SKILL_FOUND_DIR=""; : "${SKILL_BROKEN_WHY:=}"#' "$1"
}
mut_PRE_plain_form_marked_broken() {
  sed -i '/^skill_findable() {/,/^}/ s#^  if \[ "\$plugin" != "\$form" \] && \[ -n "\$recorded" \]; then$#  if [ -n "$recorded" ]; then#' "$1"
}
mut_PRE_broken_reported_present() {
  sed -i '/^phase_skills_check() {/,/^}/ s#^  elif \[ -z "\$broken_skills" \] && \[ "\$voice" = "preflight" \]; then$#  elif [ "$voice" = "preflight" ]; then#' "$1"
}
# Codex r8 on PR #315: with no install of the plugin recorded, the plugin form walks the cache only
# under its own plugin's tree, `<root>/plugins/cache/<marketplace>/<plugin>/<version>/skills/<skill>`.
# All six are caught by "a plugin skill missing from the registry is looked for in the cache only
# under its own plugin tree" (check-preflight.sh). PLUGIN_CACHE_BY_NAME: the plugin form goes back to
# the walk by name, and another plugin's `skills/codereview` is the REVIEW's — `other:…named=2,…
# missing=0`. PLUGIN_CACHE_ANY_PLUGIN: the tree takes any plugin's name — the same, `named=2`.
# PLUGIN_CACHE_ANY_SKILL: any skill below the plugin's version stands for the one asked for —
# `hollow:missing=0`. PLUGIN_CACHE_MARKETPLACE_FIXED: the marketplace is one name and not any
# component, and the codereview tree under `mk2` is missed — `both:where=0,…missing=1`, and first
# R9's "a recorded plugin install that lacks the skill…", `nokey:where=0`, whose copy is `old-mk`'s.
# PLUGIN_CACHE_UNCHECKED: the glob's match is never held to `-d`, and the unmatched pattern itself is
# published as the skill found — `other:…missing=0`, and first every world with no codereview tree,
# which hands `…/plugins/cache/*/codereview` over as an entry to add. PLUGIN_CACHE_FALLS_THROUGH: the
# plugin form, missing from its own tree, goes on to the walk by name below it — `other:…named=2`.
mut_PRE_plugin_cache_by_name() {
  sed -i '/^skill_findable() {/,/^}/ s#^  if \[ "\$plugin" != "\$form" \]; then$#  if false; then#' "$1"
}
mut_PRE_plugin_cache_any_plugin() {
  sed -i '/^skill_findable() {/,/^}/ s#^    for p in "\$root/plugins/cache"/\*/"\$plugin"/\*/skills/"\$name"; do$#    for p in "$root/plugins/cache"/*/*/*/skills/"$name"; do#' "$1"
}
mut_PRE_plugin_cache_any_skill() {
  sed -i '/^skill_findable() {/,/^}/ s#^    for p in "\$root/plugins/cache"/\*/"\$plugin"/\*/skills/"\$name"; do$#    for p in "$root/plugins/cache"/*/"$plugin"/*/skills/*; do#' "$1"
}
mut_PRE_plugin_cache_marketplace_fixed() {
  sed -i '/^skill_findable() {/,/^}/ s#^    for p in "\$root/plugins/cache"/\*/"\$plugin"/\*/skills/"\$name"; do$#    for p in "$root/plugins/cache"/mk/"$plugin"/*/skills/"$name"; do#' "$1"
}
mut_PRE_plugin_cache_unchecked() {
  sed -i '/^skill_findable() {/,/^}/ s#^      \[ -d "\$p" \] || continue$#      :#' "$1"
}
mut_PRE_plugin_cache_falls_through() {
  sed -i '\#^    for p in "\$root/plugins/cache"/\*/"\$plugin"/\*/skills/"\$name"; do$#,/^  fi$/ s#^    return 1$#    :#' "$1"
}
# Codex r3 #2 on PR #315, the preflight's half: a kit whose path the grammar of the read rules refuses
# is named once and the template probe is not opened. KIT_PATH_UNNAMED: the refusal never fires —
# the probe's own arm for an empty rule list speaks for the cause with the wrong reason, with
# READ_EXTRA empty or not, since R7 the probe carries no entry's rule; caught by "a kit path
# the read-rule grammar refuses gets no template rule, and preflight names it" (check-preflight.sh),
# `empty:named=0,…,r3=1`. KIT_PATH_PROBE_OPENED: the refusal is named but the probe's chain forgets
# it, and lands on the scratch arm, whose warning says the rule was not measured for a reason that is
# not this one — the same assertion, `skip=0`.
mut_PRE_kit_path_unnamed() {
  sed -i '/^cmd_preflight() {/,/^}/ s#^  if \[ "\$PHASE_ENGINE" = claude \] && ! read_extra_dir_ok "\$SDD_HOME/templates"; then$#  if false; then#' "$1"
}
mut_PRE_kit_path_probe_opened() {
  sed -i '/^cmd_preflight() {/,/^}/ s#^    if \[ -n "\$kit_tpl_refused" \]; then$#    if false; then#' "$1"
}

# Item 6 goes back to pointing at the whole templates directory: seven files, 22 480 B, in every
# session of every phase, when a phase writes one or two artifacts. The fifth lever of the diet is
# undone and the boot bill goes on reporting the cut, because the fallback arm it lands in is the
# one written for an UNKNOWN phase. Caught by "item 6 names the EXEC templates and not the
# reviewer's" in check-hat.sh.
mut_BOOT_templates_whole_dir() {
  sed -i '/^phase_templates() {/,/^}/ s@^    EXEC)         printf@    EXECX)        printf@' "$1"
}

# PLAN comes back into the worst-phase maximum, and the bill starts describing a boot that cannot
# happen: PLAN is the first phase, it has no predecessor handoff, and its four templates are what
# it is about to WRITE. Summed with the worst handoff — the term immediately above — the line
# invents the most expensive session of the mission out of two halves that never meet, and
# over-reports by 2 302 B on 20260901-o-revisor-so-acha. Caught by the boot-bill total assertions
# in check-hat.sh, whose fixture has a PLAN-only template set heavier than every other phase's.
mut_CENSUS_templates_count_plan() {
  sed -i '/^census_boot_bill() {/,/^}/ s@^    \[ "$ph" = "PLAN" \] && continue$@    :@' "$1"
}

# One per port, the rule this repo applies to every guard that lives in its callers: a port whose
# removal no assertion notices is a port that will be removed. The three gates are the three phases
# whose hat WRITES a handoff — EXEC, QA and REVIEW — and each probe pairs the refusal with the
# reason the gate goes back to giving once the file is under the cap.
mut_GATE_tldr_uncapped_EXEC() {
  sed -i 's@^  handoff_tldr_ok "$MISSION_DIR/20-handoff-exec.md" || return 1$@  :@' "$1"
}
mut_GATE_tldr_uncapped_QA() {
  sed -i 's@^  handoff_tldr_ok "$h" || return 1$@  :@' "$1"
}
mut_GATE_tldr_uncapped_REVIEW() {
  sed -i 's@^  handoff_tldr_ok "$last" || return 1$@  :@' "$1"
}

# Item 4 goes back to "the most recent handoff in <dir>" — a lookup the SESSION performs and then
# pays for by opening the whole file, which is the 49 641 B this increment removed. Nothing is
# inlined, so the next phase boots on a name it has to resolve itself.
mut_BOOT_handoff_not_named() {
  sed -i '/^boot_prompt() {/,/^}/ s@^  hf="$(mission_latest_handoff)"$@  hf=""@' "$1"
}

# The boot inlines the WHOLE handoff instead of its two sections: the cut is undone silently, the
# boot bill goes back to counting the file, and the target of the mission is missed with every
# assertion about naming still green. Caught by the worst-point line in check-hat.sh, which counts
# what the boot ingests and not what it points at.
mut_BOOT_handoff_whole_file() {
  sed -i '/^handoff_boot_sections() {/,/^}/ s@keep = (index($0, "## TL;DR") == 1 || index($0, "## Boot da pr") == 1)@keep = 1@' "$1"
}

# The boot stops inlining the notes: the session is told the notes are elsewhere and never shown
# one, so it either works blind or opens the file the prompt just forbade — the worst of both
# layouts. Caught by "exactly the last 10 notes are inlined, and not the first" in check-hat.sh.
mut_BOOT_notes_not_inlined() {
  sed -i '/^boot_notes_tail() {/,/^}/ s@\[ -f "$nfile" \] || return 0@[ -f "$nfile" ] || return 0; return 0@' "$1"
}

# The tail becomes a head: ten notes are inlined, but the ten OLDEST — the session boots with the
# history of the mission and none of what just happened. A probe that only counted ten would call
# this green, which is why the check-hat assertion pins the END of the range too.
mut_BOOT_notes_head_not_tail() {
  sed -i '/^boot_notes_tail() {/,/^}/ s@| tail -n "$BOOT_NOTES_TAIL"@| head -n "$BOOT_NOTES_TAIL"@' "$1"
}

# The qualifier on item 3 goes unconditional — the shape the code actually had for one commit
# during 20260904-a-dieta-de-contexto. Every mission from BEFORE the split is then told its
# execution notes are not in checkpoint.md while they sit in the very file item 3 sends it to
# read. Caught by "item 3 claims the notes moved only when they did" in check-hat.sh.
mut_BOOT_ck_note_unconditional() {
  sed -i 's@^  local notes_block="" notes_tail="" ck_note=""$@  local notes_block="" notes_tail="" ck_note=" — the execution notes are NOT in it"@' "$1"
}

# The runner writes its `- intervention:` note into checkpoint.md even on a mission that has the
# sibling file — the note lands in a file whose notes section no longer exists, so the awk falls
# through to its END arm and appends it after the fix-increments table. The narrative of what the
# human did splits across two files by accident. Caught by "the interventions are counted in the
# sibling notes file" in check-autonomy.sh.
mut_RUN_intervention_ignores_notes_file() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ s@^    target="$nf"$@    target="$ck"@' "$1"
}

# #193 back: the intervention note creates its temporary BEFORE choosing the branch, so the append
# branch (the sibling notes file) leaks one empty `sdd-ck-*` per note and dies on a TMPDIR that is
# not there. Caught by "the intervention note leaves no temporary file behind" and "the notes-file
# path writes the note with an unwritable TMPDIR" in check-autonomy.sh.
mut_RUN_intervention_tmp_before_branch() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ s@^  if \[ "$target" = "$nf" \]; then$@  tmp="$(mktemp "${TMPDIR:-/tmp}/sdd-ck-XXXXXX")"; if [ "$target" = "$nf" ]; then@' "$1"
}

# R1 of the r1 back: the rewrite chain ends in `|| rm -f "$tmp"` again, so a refused `mv` is
# swallowed, the branch reads as a success and the warning claims "intervention noted" over a note
# that was never written. Caught by "the intervention note never claims a note it could not write"
# in check-autonomy.sh.
mut_RUN_intervention_claims_unwritten_note() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ s@ > "$tmp" \&\& mv "$tmp" "$ck"; then$@ > "$tmp" \&\& mv "$tmp" "$ck" || rm -f "$tmp"; then@' "$1"
}

# The symlink guard of frontmatter_write goes no-op: `mv -f` replaces the link with a regular
# file again, the real target keeps an empty `aprovacao:` and the approve commits the type change
# (#81). Caught by "sdd approve refuses a symlinked 00-missao.md and writes nothing" in
# check-gates.sh.
mut_FRONTMATTER_writes_over_link() {
  sed -i '/^frontmatter_write_target() {/,/^}/ s@^  if \[ -L "$file" \]; then$@  if false; then@' "$1"
}

# The chmod warning goes back to silence: an artifact left 0600 by the mktemp says nothing again
# (#81). Caught by "frontmatter_write warns when it cannot keep the mode" in check-gates.sh.
mut_FRONTMATTER_chmod_silent() {
  sed -i '/^frontmatter_write() {/,/^}/ s@^    || warn "frontmatter_write: could not keep the mode of .*$@    || true@' "$1"
}

# The reader goes back to one world: `sdd autonomy --by-mission` counts interventions only in
# checkpoint.md, so every mission written after the split reports ZERO no matter how many times a
# human had to step in — and zero is the answer this report reserves for "a human never did".
# Caught by "the interventions are counted in the sibling notes file" in check-autonomy.sh.
mut_AUTONOMY_intervention_one_world() {
  sed -i 's@^      for nsrc in "$ck" "$nf"; do$@      for nsrc in "$ck"; do@' "$1"
}

# The per-file break-down goes blind: every phase prints its aggregate and not one `file` line, so
# `sdd census` is back to answering "1.4 MB somewhere under docs/handoffs" — the number a context
# diet cannot be aimed with. The match is degraded rather than the printf deleted, because what
# has to be measured is the correlation, not the presence of an output line. Caught by "the
# per-file break-down names the file, its reads and its bytes" in check-hat.sh.
mut_CENSUS_per_file_blind() {
  sed -i '/^census_files() {/,/^}/ s@| select($ref | contains($hds))@| select($ref | contains("never/"))@' "$1"
}

# Items 1 and 2 of the boot stop being excluded from the search for item 4, so on a mission that
# has produced no handoff yet the bill reports `00-missao.md` AS the most recent handoff and
# counts its bytes twice. The lie is the shape a boot bill can least afford: it inflates the
# "before" of a diet with a file the cut will never touch. Caught by "the boot bill survives a
# mission with no handoff yet" in check-hat.sh.
mut_CENSUS_boot_bill_counts_the_plan() {
  sed -i '/^mission_latest_handoff() {/,/^}/ s@\[1-9\]\[0-9\]-\*\.md@[0-9][0-9]-*.md@' "$1"
}

# Version order becomes the glob's own lexicographic order — the exact defect the `sort -V` was
# written against, and one that only appears on a mission that reached a two-digit review round:
# `40-review-r2.md` sorts ABOVE `40-review-r10.md` on text, so the bill measures a handoff two
# rounds stale and every cut is compared against the wrong "before". Caught by "and prefers
# r10 to r2 — version order, not text order" in check-hat.sh.
mut_CENSUS_boot_bill_lexicographic() {
  sed -i '/^latest_matching() {/,/^}/ s@| sort -V | tail -1 || true@| sort | tail -1 || true@' "$1"
}

# The worst point stops being computed and becomes the last file again: the comparison that keeps
# the heaviest handoff is inverted, so the loop keeps the LIGHTEST. A diet is then measured at the
# point that flatters it most — on a closed mission, against `50-pr.md`, the smallest artifact the
# mission produced. Caught by "the worst point names the heaviest handoff, not the newest" in
# check-hat.sh, and the differential half above keeps a mutant from passing by printing nothing.
mut_CENSUS_boot_bill_worst_inverted() {
  sed -i '/^census_boot_bill() {/,/^}/ s@\[ "$b" -le "$worst_b" \] ||@[ "$b" -ge "$worst_b" ] ||@' "$1"
}

# The session row stops carrying cache-read. It is HALF a mission's bill (51-53%, measured
# 2026-09-03) and .sdd/logs/ is gitignored, so with this field gone the ledger is once more unable
# to tell a mission that got cheaper by RE-READING LESS from one that got cheaper by luck — which
# is the single thing the context diet is asking the judge to verify. Renamed rather than deleted
# so the jq stays valid and the failure is the missing FACT, never a syntax error. Caught by "a
# session row carries the cache-read tokens the session burned" in check-autonomy.sh.
mut_AUTONOMY_cache_read_dropped() {
  sed -i '/^autonomy_session_row() {/,/^}/ s@cache_read: ($cache_read@cache_readx: ($cache_read@' "$1"
}

# The review-loop cell's zero guard (issue #110): `$whole > 0` loosened to `>= 0` divides by zero on
# a mission whose sessions all cost null, and jq takes the whole --by-mission down with it.
mut_AUTONOMY_review_loop_zero_guard() {
  sed -i '/^cmd_autonomy()/,/^}/ s@(if \$whole > 0 and@(if $whole >= 0 and@' "$1"
}

# The census stops reading tool_use names — the line that turns the "before" of the 2026-09-03
# spec into a command prints "(none)" for every phase. check-hat.sh's "the tool census names
# Read once" dies.
mut_CENSUS_tools_blind() {
  sed -i '/^cmd_census() {/,/^}/ s|select(.type == "tool_use") \| .name'"'"' "\${streams\[@\]}"|select(.type == "never") \| .name'"'"' "${streams[@]}"|' "$1"
}

# Release line 3 goes green whatever the ledger says — the one line THIS mission closes, read as
# a label. check-hat.sh's "line 3 red with no target mission" dies.
mut_HEALTH_release_line3_blind() {
  sed -i '/^health_release() {/,/^}/ s|^    none)    line 3 bad "no target mission in the ledger yet" ;;$|    none)    line 3 ok "no target mission in the ledger yet" ;;|' "$1"
}

# The snapshot is never taken: the human's own untracked file reads as the hat's crossing, and the
# first REVIEW of a mission stops on a file the reviewer never touched. Dies on "a file the human
# left untracked BEFORE the session is not the hat's crossing".
mut_RUN_hat_guard_ignores_prior_dirt() {
  sed -i '/^hat_guard_arm() {/,/^}/ s|^  HAT_STATUS_BEFORE="\$(hat_status_lines "\$REPO_ROOT" --no-renames)"$|  HAT_STATUS_BEFORE=""|' "$1"
}
# The habit is refused again: `sdd health --with-mutation` dies as an unknown option. Dies on
# check-hat.sh's "--with-mutation is accepted as a synonym".
mut_HEALTH_with_mutation_refused() {
  sed -i '/^cmd_health() {/,/^}/ s|^      --with-mutation) : ;;$|      --with-mutation-gone) : ;;|' "$1"
}

# L3 of the 2026-09-03 audit: the turn rule ("never end the turn with a task still running") is ONE
# definition in boot_prompt(), read by the general heredoc and by KAIZEN's. Dropping the reader from
# the general heredoc leaves KAIZEN with the rule and the five projected phases without it — the
# dry-run probe counts hits per phase and dies at "5 5" vs "5 0". Anchored on the reader line, not on
# the definition: deleting the definition would leave `$turn_rule` expanding to nothing in BOTH
# heredocs, which is the same red by a different road, and the road is what a mutant names.
mut_RUN_turn_rule_dropped() {
  perl -0pi -e 's/\$turn_rule\n\n(Write the artifacts to disk and commit\. The runner re-evaluates the gate from outside — it runs)/$1/' "$1"
}
# #234: the turn rule loses its background paragraph — a session no longer told that what it starts
# with `nohup … &` holds `sdd run` and the checkout, nor that the human's app is not its to restart.
# The closing quote stays, so the runner still parses. Caught by "every projected phase is told a
# background process holds the run, …" (check-dry-run.sh), at "5 0 0".
mut_RUN_turn_rule_background_dropped() {
  sed -i '/^boot_prompt() {/,/^}/ { /^A process you start in the background/,/^start — the app under test is the human/d; s@^What you started for your own check, stop before you end the turn\."$@"@ }' "$1"
}
# Item (j) of 20261012-a-rota-da-qa: the turn rule loses its clock line — a phase no longer told that
# a timestamp it writes comes from `date`. The line has its own physical line and the closing quote
# lives on the next one, so the runner still parses. Caught by "every projected phase is told that
# a timestamp it writes comes from date" (check-dry-run.sh), at "5 0".
mut_RUN_turn_rule_no_clock() {
  sed -i '/^boot_prompt() {/,/^}/ { /never from a log you read/d; }' "$1"
}

# L5 of the 2026-09-03 audit: the phase session is opened through `env -u <harness vars>`, one
# definition (HARNESS_ENV_UNSET) read by run_phase. Opening `claude` directly is the runner of
# 2026-08-30, whose sessions the harness killed as children of the interactive one. The dry-run
# prints the command per phase and tests/check-dry-run.sh counts the prefix: 5 expected, 0 found.
mut_RUN_harness_env_inherited() {
  sed -i 's|^  local -a cmd=(env "${HARNESS_ENV_UNSET\[@\]}" "GIT_REFLOG_ACTION=$LAST_PHASE_GIT_LABEL" claude -p "$prompt"$|  local -a cmd=(claude -p "$prompt"|' "$1"
}

# ADR 0019 §1: the phase session loses the kit's read-only rule — run_phase stops appending the
# lines of kit_read_rules after the --allowedTools value, and every phase is back to a Read of
# $SDD_HOME/templates/ that the harness denies (measured in 2.1.296 and 2.1.304). Scoped to
# run_phase, so the other doors that read the same function are not what this mutant measures.
# Caught by "every phase may read the kit templates, and only read them" (check-dry-run.sh), which
# reads the projected argv per block: five `no-rule`.
mut_RUN_templates_read_rule_dropped() {
  sed -i '/^run_phase() {/,/^}/ s|^    --allowedTools "$ALLOWED_TOOLS" ${read_rules\[@\]+"${read_rules\[@\]}"}$|    --allowedTools "$ALLOWED_TOOLS"|' "$1"
}

# ADR 0019 §1, the second door: the `sdd close` session loses the kit's read-only rule — cmd_close
# stops appending the lines of kit_read_rules after its --allowedTools value. It does not go through
# run_phase, so the mutant above cannot reach it and check-dry-run.sh cannot see it. Scoped to
# cmd_close. Caught by "close: the session may read the kit templates, and only read them"
# (check-gates.sh), which reads the close session's argv: `no-rule`.
mut_RUN_close_templates_read_rule_dropped() {
  sed -i '/^cmd_close() {/,/^}/ s|--allowedTools "$ALLOWED_TOOLS" ${close_read_rules\[@\]+"${close_read_rules\[@\]}"} \\$|--allowedTools "$ALLOWED_TOOLS" \\|' "$1"
}

# CodeRabbit on PR #315: a door's list of read rules goes back to the bare `"${list[@]}"`, which
# bash 4.0 to 4.3 abort on under `set -u` when the list is empty (a kit path the grammar refuses,
# READ_EXTRA empty), and the kit accepts bash 4. One mutant per door — run_phase, sdd close, the
# template probe. Under bash 5 the bare form expands an empty list to nothing, so no behaviour on
# this machine tells the two apart; each is caught by "every read-rule array reaches claude through
# an expansion that set -u accepts on bash 4.0 too" (check-dry-run.sh), `<list>: bare expansion`.
mut_RUN_read_rules_bare_expansion() {
  sed -i '/^run_phase() {/,/^}/ s|^    --allowedTools "$ALLOWED_TOOLS" ${read_rules\[@\]+"${read_rules\[@\]}"}$|    --allowedTools "$ALLOWED_TOOLS" "${read_rules[@]}"|' "$1"
}
mut_RUN_close_read_rules_bare_expansion() {
  sed -i '/^cmd_close() {/,/^}/ s|--allowedTools "$ALLOWED_TOOLS" ${close_read_rules\[@\]+"${close_read_rules\[@\]}"} \\$|--allowedTools "$ALLOWED_TOOLS" "${close_read_rules[@]}" \\|' "$1"
}
mut_PRE_template_probe_rules_bare_expansion() {
  sed -i '/^cmd_preflight() {/,/^}/ s|--setting-sources "" --allowedTools ${tpl_rules\[@\]+"${tpl_rules\[@\]}"} \\$|--setting-sources "" --allowedTools "${tpl_rules[@]}" \\|' "$1"
}
# The two rules of that scan the three above cannot measure alone, each in a world bash 5 runs the
# same argv. BESIDE_GUARDED: run_phase's own line, guarded, gains a second use of the list spelled
# bare, a zero-length slice — the three above go red through the scan's "no expansion of it found"
# line as well, so only this one is red by the bare rule alone (a bare pattern that never matches
# leaves the three red and this one green). LIST_UNSCANNED: run_phase fills its list with
# `readarray`, the same builtin under another name the scan does not look for, and expands it bare;
# the scan finds two lists, and only its floor of three says so. Both caught by the same assertion.
mut_RUN_read_rules_bare_beside_guarded() {
  sed -i '/^run_phase() {/,/^}/ s|^    --allowedTools "$ALLOWED_TOOLS" ${read_rules\[@\]+"${read_rules\[@\]}"}$|& "${read_rules[@]:0:0}"|' "$1"
}
mut_RUN_read_rules_list_unscanned() {
  sed -i -e '/^run_phase() {/,/^}/ s|^  mapfile -t read_rules < <(kit_read_rules)$|  readarray -t read_rules < <(kit_read_rules)|' \
    -e '/^run_phase() {/,/^}/ s|^    --allowedTools "$ALLOWED_TOOLS" ${read_rules\[@\]+"${read_rules\[@\]}"}$|    --allowedTools "$ALLOWED_TOOLS" "${read_rules[@]}"|' "$1"
}

# ADR 0019 §2: kit_read_rules stops reading READ_EXTRA — the key is validated and then dropped, and
# every phase is back to a skill's references the harness denies, with a config that says otherwise.
# Caught by "READ_EXTRA reaches every phase as a read-only rule, symlink resolved" (check-dry-run.sh):
# the run with the key prints the templates' rule alone.
mut_RUN_read_extra_ignored() {
  sed -i '/^kit_read_rules() {/,/^}/ s|^    dir_read_rules "\$dir"$|    :|' "$1"
}

# Codex P3 in the fifth round on PR #315: kit_read_rules stops composing kit_template_rules, so the
# phases lose the templates' rule while the preflight's probe, which reads kit_template_rules alone,
# still has it. Caught by "every phase may read the kit templates, and only read them"
# (check-dry-run.sh), five `no-rule` — and by R7's `phases=0/5` behind it.
mut_RUN_read_rules_templates_dropped() {
  sed -i '/^kit_read_rules() {/,/^}/ { /^  kit_template_rules$/d }' "$1"
}

# The resolved target's rule goes: a symlinked skill keeps the rule of the path asked for only, and
# the harness, which checks the resolved path too, denies it (measured in 2.1.304, ADR 0019).
# Caught by the same assertion: `target` missing after `link`.
mut_RUN_read_extra_symlink_unresolved() {
  sed -i '/^dir_read_rules() {/,/^}/ { /^    printf .*"\$real"$/ s/.*/    :/ }' "$1"
}

# The resolved target is emitted unchecked: a name the machine chose, `odd[1]`, enters a rule the
# harness reads as a bracket expression. Caught by the same assertion: a rule for `odd[1]` appears.
mut_RUN_read_extra_target_unchecked() {
  sed -i '/^dir_read_rules() {/,/^}/ s| [&][&] read_extra_dir_ok "\$real"; then$|; then|' "$1"
}

# Codex r3 #2 on PR #315: the templates' own path is emitted unchecked again, so a kit under
# `/opt/sdd*` grants `/opt/sdd-secret/templates/**` to every session. Caught by "a kit path the
# read-rule grammar refuses gets no template rule, and preflight names it" (check-preflight.sh),
# `projection:…kit=5` alone: the preflight's refusal reads the grammar on its own and still skips the
# probe, so only the phases' projection shows the rule — which is why the assertion reads it.
mut_RUN_kit_path_unchecked() {
  sed -i '/^dir_read_rules() {/,/^}/ { /^  read_extra_dir_ok "\$dir" || return 0$/d }' "$1"
}

# The guard of READ_EXTRA, one mutant per refusal class — the key WIDENS a permission, so a refusal
# that turns into an acceptance fails open. All four caught by "READ_EXTRA that is not a literal
# absolute directory is refused, and the reason names it" (check-gates.sh), each in its own term.
# A relative entry is accepted: `relative:lived|0`.
mut_RUN_read_extra_relative_accepted() {
  sed -i '/^read_extra_dir_ok() {/,/^}/ s|^  case "\$p" in /\*) ;; \*) return 1 ;; esac$|  case "$p" in /*) ;; *) ;; esac|' "$1"
}
# `..` as a component is accepted (`.` and the empty one still refused): `dotdot:lived|0`.
mut_RUN_read_extra_dotdot_accepted() {
  sed -i "/^read_extra_dir_ok() {/,/^}/ s/^      ''|\.|\.\.) return 1 ;;\$/      ''|.) return 1 ;;/" "$1"
}
# The character rule goes, and every glob and parenthesis reaches the rule: `star:lived|0` and on.
mut_RUN_read_extra_metachar_accepted() {
  sed -i '/^read_extra_dir_ok() {/,/^}/ { /^      \*\[!A-Za-z0-9._-\]\*) return 1 ;;$/d }' "$1"
}
# A newline is accepted, and the parser's one `read` drops the second line with rc 0: `newline:lived|0`.
mut_RUN_read_extra_newline_accepted() {
  sed -i '/^load_config() {/,/^}/ { /die "READ_EXTRA contains a newline/d }' "$1"
}

# ADR 0019, the journal half: run_phase stops naming what the harness denied its session — the
# journal_denials call after hat_init_facts goes, and a phase that could not read the templates or
# a skill's references is back to an `ok`-looking journal. Scoped to run_phase, so the close door
# below is not what this mutant measures. Caught by "every tool call the harness denied is named in
# the journal" (check-autonomy.sh): start:0 campos:0 bash:0.
mut_RUN_denials_not_journaled() {
  sed -i '/^run_phase() {/,/^}/ { /^  journal_denials "\$phase" "\$logfile"$/d }' "$1"
}

# The same call removed from the other door: cmd_close reads its session through the same
# hat_init_facts and names nothing the harness refused it. The mutant above cannot reach it.
# Caught by "close: every tool call the harness denied is named in the journal" (check-autonomy.sh).
mut_RUN_close_denials_not_journaled() {
  sed -i '/^cmd_close() {/,/^}/ { /^  journal_denials "\$phase" "\$logfile"$/d }' "$1"
}

# The path the session chose reaches the journal raw: a newline writes a line of its own and a
# space a field of its own, and mission_cost_usd sums every `cost_usd=<number>` field it finds.
# Caught by "denied: a path the session chose cannot forge a field or a line of the journal"
# (named:1 forged-fields:2), and first by the line count beside it: the newline makes lines:7.
mut_RUN_denials_path_unsanitized() {
  sed -i '/^journal_denials() {/,/^}/ s|^      def safe: tostring .*;$|      def safe: tostring;|' "$1"
}

# The path loses its `path=` key, so a path that IS `cost_usd=<number>` becomes that field whole —
# no space or newline needed. Caught by the same assertion as the mutant above, through the one
# forged path the sanitising alone cannot neutralise.
mut_RUN_denials_path_unprefixed() {
  sed -i '/^journal_denials() {/,/^}/ s|"  path=\\(\.\[1\])"|"  \\(.[1])"|' "$1"
}

# Every denial becomes a line, repeats included: a model that asked twice for one file writes it
# twice, and a REVIEW that retries the same reference fills the journal with copies. Caught by
# "denied: a call denied twice is one journal line, and the ledger still counts every denial".
mut_RUN_denials_not_distinct() {
  sed -i '/^journal_denials() {/,/^}/ s|if any(\.\[\]; \. == \$d) then \. else \. + \[\$d\] end|. + [$d]|' "$1"
}

# Issue #51, part 1: the phase session no longer carries its git label. Its commits land in the
# reflog as `commit: …`, which is exactly what a concurrent writer's look like — so the guard that
# reads the label (hat_guard_check) would read the session's own work as someone else's. The
# projection prints no label (check-dry-run.sh) and the stub records an empty one (check-autonomy.sh).
mut_RUN_git_label_unexported() {
  sed -i 's|^  local -a cmd=(env "${HARNESS_ENV_UNSET\[@\]}" "GIT_REFLOG_ACTION=$LAST_PHASE_GIT_LABEL" claude -p "$prompt"$|  local -a cmd=(env "${HARNESS_ENV_UNSET[@]}" claude -p "$prompt"|' "$1"
}

# ...and the close session, which opens its own `claude` outside run_phase and so is a door of its
# own: without the label there, the close's commits read as foreign in the one session per mission
# that runs after the merge.
mut_RUN_close_git_label_unexported() {
  sed -i '/^cmd_close() {/,/^}/ s@ "GIT_REFLOG_ACTION=$LAST_PHASE_GIT_LABEL" claude -p "$close_prompt"@ claude -p "$close_prompt"@' "$1"
}

# L4 of the 2026-09-03 audit: the `- intervention:` note is written by the runner at two doors —
# `sdd run --phase` and `sdd retry` — and never by the projection. One mutant per door, by the
# rule of CLAUDE.md (a door added without a probe is a door whose removal no assertion notices),
# and a third for the DRY_RUN guard of the helper: a projection that writes the note dirties the
# tree it promised not to touch. The probes are in tests/check-autonomy.sh (retry block and the
# `--phase` block right after it), each reading count AND cleanliness as a pair.
mut_RUN_intervention_unwritten_on_phase() {
  sed -i '/^cmd_run() {/,/^}/ s|^      checkpoint_note_intervention "sdd run --phase $cli_lap (the starting phase was forced from the CLI)" "$cli_lap"$|      :|' "$1"
}
# #227 back: the CLI's note goes to the top of the lap it forced, ahead of the stops that open no
# session — PLAN and the stamp return 2 — so `sdd autonomy --by-mission` counts an intervention in a
# run that did nothing. Caught by `sdd run --phase PLAN stops before any session and writes no note`
# in check-autonomy.sh and `run --phase PR stops at the stamp and writes no intervention note` in
# check-gates.sh; the `--phase EXEC` note stays exactly one.
mut_RUN_intervention_before_the_stop() {
  sed -i '/^cmd_run() {/,/^}/ s|^    cli_lap="$cli_phase"; cli_phase=""$|    cli_lap="$cli_phase"; cli_phase=""; [ -n "$cli_lap" ] \&\& checkpoint_note_intervention "sdd run --phase $cli_lap (the starting phase was forced from the CLI)" "$cli_lap"; cli_lap=""|' "$1"
}
# The runner's own forced lap (PUBLISH_ON_REVIEW_BLOCKED=draft) is read as the CLI's: every forced
# lap that opens a session writes the note. Caught by `the draft jump is the runner's hand: its
# forced PR lap writes no intervention note` in check-autonomy.sh.
mut_RUN_intervention_on_runner_forced_lap() {
  sed -i '/^cmd_run() {/,/^}/ s|^    cli_lap="$cli_phase"; cli_phase=""$|    cli_lap="$force_phase"; cli_phase=""|' "$1"
}
# Decision 11a: the retry's note goes back above the mission ceiling, so a retry the ceiling refuses
# commits an intervention into a run that bought nothing. Caught by `sdd retry stopped by the
# mission ceiling writes no intervention note and commits nothing` in check-autonomy.sh.
mut_RUN_intervention_retry_before_the_ceiling() {
  sed -i '/^cmd_retry() {/,/^}/ { /^  checkpoint_note_intervention "sdd retry (the phase was relaunched from the CLI with a fresh session)" "\$phase"$/d; s|^  if mission_budget_blown "\$phase"; then return 3; fi$|  checkpoint_note_intervention "sdd retry (the phase was relaunched from the CLI with a fresh session)" "$phase"\n&|; }' "$1"
}
mut_RUN_intervention_unwritten_on_retry() {
  sed -i 's|^  checkpoint_note_intervention "sdd retry (the phase was relaunched from the CLI with a fresh session)" "$phase"$|  :|' "$1"
}
mut_RUN_intervention_written_on_dry_run() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ s|^  \[ "$DRY_RUN" = "1" \] && return 0$|  :|' "$1"
}

# L6 of the 2026-09-03 audit: ON_ESCALATION_CMD runs on every rc 3 through the one door every
# blocked row takes (autonomy_blocked_row), after the durable write, with a bounded lifetime and
# never on a projection. Each mutant changes one part of that boundary.
mut_RUN_escalation_hook_silent() {
  sed -i 's|^\(autonomy_blocked_row()  { autonomy_escalation_row .*;\) escalation_hook "$1" "$2" "$3"; }$|\1 }|' "$1"
}
mut_RUN_escalation_hook_on_dry_run() {
  sed -i '/^escalation_hook() {/,/^}/ s|^  \[ "$DRY_RUN" = "1" \] && return 0$|  :|' "$1"
}
# Issue #94: a projection past EXEC's `pending` runs TEST_CMD for real, and its log is the one write
# the dry-run contract allows — under the gitignored .sdd/logs/. Sending it to the repo root leaves
# an untracked file in the target's tree from a command that promised to touch none; only the
# "past EXEC's pending" world of check-dry-run.sh reaches the regime where a gate logs at all.
mut_RUN_gate_log_in_tree() {
  sed -i '/^run_check_cmd() {/,/^}/ s|logfile="$(mktemp "$(log_dir)/${label}-|logfile="$(mktemp "$REPO_ROOT/${label}-|' "$1"
}
mut_RUN_escalation_hook_before_ledger() {
  sed -i 's|^\(autonomy_blocked_row()  { \)\(autonomy_escalation_row .*;\) \(escalation_hook .*;\) }$|\1\3 \2 }|' "$1"
}
mut_RUN_escalation_hook_timeout_short() {
  sed -i '/^escalation_hook() {/,/^}/ s|sdd-coordination.py" hook 5 1|sdd-coordination.py" hook 1 1|' "$1"
}
mut_RUN_escalation_hook_without_timeout_guard() {
  sed -i '/^escalation_hook() {/,/^}/ s|^  if ! command -v timeout >/dev/null 2>&1; then$|  if false; then|' "$1"
}

# L2 of the 2026-09-03 audit: the mission ceiling. The probes read each side separately: both
# command doors, numeric zero, a positive fraction, override intervention and projection.
mut_RUN_mission_budget_ignored() {
  sed -i 's|^    if mission_budget_blown "$phase"; then return 3; fi$|    if false; then return 3; fi|' "$1"
}
mut_RUN_mission_budget_ignored_on_retry() {
  sed -i 's|^  if mission_budget_blown "$phase"; then return 3; fi$|  if false; then return 3; fi|' "$1"
}
mut_RUN_mission_budget_zero_is_a_ceiling() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^  if LC_ALL=C awk -v c="$ceiling" '\''BEGIN { exit !((c + 0) == 0) }'\''; then return 1; fi$|  if LC_ALL=C awk -v c="$ceiling" '\''BEGIN { exit !((c + 0) == -1) }'\''; then return 1; fi|' "$1"
}
mut_RUN_mission_budget_fractional_disabled() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^  if LC_ALL=C awk -v c="$ceiling" .*|  case "$ceiling" in 0\|0.*) return 1 ;; esac|' "$1"
}
mut_RUN_mission_budget_override_unnoted() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^      BUDGET_OVERRIDE_NOTE="sdd $AUTONOMY_INVOCATION --budget-override .*$|      :|' "$1"
}
# Decision 11a (#227's neighbour), one mutant per door and per half. The override's note is
# PUBLISHED by mission_budget_blown and WRITTEN by the door that buys the session:
# - written at the lift again, so a lap the no-work door stops after the lift commits a note into
#   a run that bought nothing — caught by `--budget-override on a lap that stops before any session
#   writes no note`;
# - never written by cmd_run, or by cmd_retry — caught by `--budget-override on a lap that opens a
#   session writes exactly one note` (and `--budget-override goes on, …, once`), and by `sdd retry
#   --budget-override buys its session and writes the retry note and the override note`;
# - kept after it is written, or published on every lift — caught by `--budget-override over two
#   sessions of one run writes one note, not one per session`.
mut_RUN_budget_override_noted_at_the_lift() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^      BUDGET_OVERRIDE_NOTE="\(.*\)"$|      checkpoint_note_intervention "\1" "$phase"|' "$1"
}
mut_RUN_budget_override_unwritten_on_run() {
  sed -i '/^cmd_run() {/,/^}/ s|^    budget_override_note_write "$phase"$|    :|' "$1"
}
mut_RUN_budget_override_unwritten_on_retry() {
  sed -i '/^cmd_retry() {/,/^}/ s|^  budget_override_note_write "$phase"$|  :|' "$1"
}
mut_RUN_budget_override_note_kept() {
  sed -i '/^budget_override_note_write() {/,/^}/ { /^  BUDGET_OVERRIDE_NOTE=""$/d; }' "$1"
}
# The pending note reset at the entry of its setter, the contract every other marker of this file
# keeps: the draft jump's PR lap calls mission_budget_blown again before the session the REVIEW
# lap's override bought, and the note is lost. Caught by `--budget-override lifted on the draft
# jump's REVIEW lap is written above the PR session it bought`.
mut_RUN_budget_override_note_reset_on_entry() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^  local phase="$1" spent ceiling="$BUDGET_MISSION_USD" measurement reached$|&\n  BUDGET_OVERRIDE_NOTE=""|' "$1"
}
mut_RUN_budget_override_not_one_shot() {
  sed -i '/^mission_budget_blown() {/,/^}/ { /^      BUDGET_OVERRIDE_NOTED=1$/d; }' "$1"
}
mut_RUN_mission_budget_stops_projection() {
  sed -i '/^mission_budget_blown() {/,/^}/ s|^  if \[ "$DRY_RUN" = "1" \]; then$|  if false; then|' "$1"
}
#
# The RESET at the entry of gate_QA (`GATE_APP_DOWN=0`, its only setter) deliberately gets no mutant
# either, and this too is a DECLARED limit rather than an oversight. Measured in the review round of
# 20260828-o-gate-sabe-que-o-app-caiu: with both doors intact, the first lap that arms the marker
# leaves the process through door 1 with rc 3, and `current_phase` walks the gates in a subshell
# whose copy dies with it — so no second gate_QA call in one process ever finds the marker stale. A
# mutant deleting the reset SURVIVES on its own; it dies only in the company of a door mutant, which
# is strictly weaker evidence than the pair above. The same holds, unmeasured, for the sibling reset
# of GATE_HANDOFF_BLOCKED one house up. The world in which the reset decides anything is a third
# door or a second setter — the contract above the marker in bin/sdd names both — and that world is
# the one its author builds, together with the probe that this comment could not.

# Not a gate, and the exact bug I2 closed: `force_phase="PR"; continue` sat ABOVE both writers, so
# the runner lowering its own bar — the single most interesting autonomy event a mission can
# produce — reached neither the journal nor the ledger. The series showed failing REVIEW sessions
# followed by a PR phase and nothing saying why, and the judge reads the series.
#
# It is also the guard on the reachability of an expensive fixture: check-autonomy.sh has to
# satisfy PLAN/TICKET/EXEC/QA and keep the disk MOVING to reach the draft branch at all. If a
# future change makes that fixture stop arriving there, this mutation stops being caught and the
# score says so — instead of a whole block of assertions passing over a branch nobody ran.
mut_RUN_degraded_row_dropped() {
  sed -i 's|autonomy_degraded_row "review-to-draft"|: "review-to-draft"|' "$1"
}

# Not a gate, and the other half of the same writer: the one-shot guard dies and the branch writes
# a row on EVERY lap. `force_phase="PR"` does not end the run — PR's gate fails, `current_phase`
# hands REVIEW back with the budget still blown, and the branch is re-entered. One degradation,
# three rows in both readers, against the "exactly one" of the mission's metric. This is the
# CARDINALITY of the record, which RUN_degraded_row_dropped (the writer's existence) cannot see:
# that one stays caught with the guard sabotaged, and this one stays caught with the writer intact.
#
# It is also what keeps check-autonomy.sh's degradation fixture in the REPEATING regime. The
# assertion it kills was green for two commits over a stub that moved the disk once, asserting a
# property of the fixture and not of the code — the third such vacuity of this mission.
mut_RUN_degraded_repeats() {
  sed -i 's|if \[ "\$degraded_logged" = "0" \]; then|if true; then|' "$1"
}

# Not a gate (RUN_ per the naming rule above — `cmd_autonomy` is a reader, not a gate): the human's
# escalation table loses the kit_sha axis and goes back to counting `.kind` over the whole ledger.
# The series keeps slicing per version, so the two instruments over the SAME file start reporting
# different escalation counts for the same period with nothing explaining the divergence — and kit
# version is the axis the ledger exists to measure. The `on_axis` filter is left ALONE on purpose:
# a mutant that sabotages both halves would stop distinguishing which one the assertions measure.
mut_RUN_escalations_no_axis() {
  sed -i 's|group_by(.kit_sha, .kind)|group_by(.kind)|' "$1"
}

# Not a gate: `phase_label` goes back to knowing only `blocked`, so a mission where the runner
# lowered its own bar reads `ok` in the judge's label histogram as soon as a later `sdd run` gets
# REVIEW past its gate — the rubric groups by (mission, phase) over the whole kit_sha slice, not
# per run. It sabotages ONLY phase_label's use of the shared predicate; the `escalations` map and
# the admission filter keep theirs, so what dies is the label and nothing else, and this mutant
# cannot be confused with RUN_degraded_row_dropped (the row's existence) or RUN_refez_dropped
# (the `refez` value itself, which stays reachable through the other two clauses).
mut_RUN_degraded_label_blind() {
  sed -i 's@if (map(select(is_escalation)) | length) > 0@if (map(select(.event == "blocked")) | length) > 0@' "$1"
}

# Not a gate (RUN_ per the naming rule above — latest_matching is a helper): the file picker goes
# back to a lexicographic `sort`, and `r10` sorts between `r1` and `r2`. From the tenth review
# round on, gate_REVIEW stops reading the round that just ran and reads `r3` — a review that was
# already all-A when it was approved, so the gate PASSES and the mission walks past a report
# nobody read. It is the sabotage that fails OPEN, and the one a fixture of three rounds cannot
# see: with REVIEW_MAX_ITER at 3 the two orders agree, which is exactly why check-gates.sh has to
# spend a fourth fixture on `r10`. Reuse the mutation scoped to the handoff picker, which
# keeps the version sort in health_skills intact.
# An overdue operator increment reaches the model when admission ignores its owner.
mut_RUN_operator_turn_bypass() {
  sed -i '/^exec_operator_wait() {/,/^}/ s@^  \[ -n "\$GATE_EXEC_OPERATOR" \] || return 1$@  return 1@' "$1"
}

mut_RUN_sort_lexi() {
  mut_CENSUS_boot_bill_lexicographic "$1"
}

# Turns the existence guard into a tautology, so `sdd install` walks into the sed again with a
# half-copied kit: 0-byte .sdd/config.sh on disk, and the next install reporting it as preserved.
# It is a sabotage that fails OPEN in the half that matters — rc stays non-zero either way,
# because sed's own rc is what killed the install before the guard existed. Only the assertions
# that read the branch's own text and the ABSENCE of the file can see it, which is the whole point
# of spending a mutation here. Anchors on `-f ` + the path: the `sed` line below feeds the same
# path with no `-f`, and is deliberately left alone.
mut_RUN_install_no_guard() {
  sed -i 's@-f "$SDD_HOME/config/starter.conf"@-n "always-there"@' "$1"
}

# Not a gate: the install guard against a linked agent copy (#173) turns into a no-op, and `cp`
# goes back to following the link — through it under --force, into GNU cp's refusal on a dangling one.
mut_RUN_install_writes_through_link() {
  sed -i '/^cmd_install()/,/^}/ s@if \[ -L "$target" \]; then@if false; then@' "$1"
}

# Not a gate: the ledger readers go back to asking "can this row be attributed to a kit version?"
# in two spellings — `.kit_dirty == false` for sessions, `.kit_dirty != true` for escalations and
# for the judge. This is the EXACT pre-fix text, and it is why the mutant needs two edits: reverting
# `on_axis` alone would drag `comparable` lax with it (a wrong single definition), which is a
# different defect from the fork. What dies here is the differential assertion in check-autonomy —
# the twin rows with kit_dirty:null and a sha filled, where the escalation table grants a version
# the session table denies. Every row the runner writes today satisfies both spellings, so no
# fixture in the ordinary regime can tell this mutant from the fix.
mut_RUN_on_axis_forked() {
  # The on_axis half is RANGE-ADDRESSED and the comparable half needs no address: the first
  # definition is repeated verbatim in kaizen_series (bin/sdd:3777), a different consumer with its
  # own assertions, and mutating the judge's axis as a side effect of measuring the reader's would
  # let check-kaizen.sh score this slug for the wrong program.
  sed -i \
    -e '/^cmd_autonomy() {/,/^}/ s@def on_axis: .kit_dirty == false and .kit_sha != null;@def on_axis: .kit_dirty != true and .kit_sha != null;@' \
    -e 's@def comparable: .event == "session" and on_axis and (has("moved"));@def comparable: .event == "session" and .kit_dirty == false and (.kit_sha != null) and (has("moved"));@' \
    "$1"
}

# Not a gate: the LOOP half of the self-degradation, the other half of the pair whose RECORD half
# RUN_degraded_repeats owns. Puts the bare `force_phase="PR"; continue` back on the second entry,
# so the runner goes REVIEW→PR→REVIEW again with the REVIEW budget still blown — and, the part that
# actually misinforms, finally escalates as `budget-exhausted` in **PR**, a phase that was never
# over budget. The one-shot guard is left ALONE, so the ledger still shows exactly one `degraded`
# row and this mutant cannot be confused with RUN_degraded_repeats (which sabotages the guard and
# leaves the ending intact): what dies here is the number of laps, the number of PR sessions and
# the phase the run blames, and nothing else. Anchors on the second-entry warn — the first-entry
# one lives inside the guard and says something different, so the sed cannot hit both.
mut_RUN_degraded_spins() {
  sed -i 's@warn "  the draft PR did not satisfy its gate either — the run ends here"@force_phase="PR"; continue@' "$1"
}

# Not a gate: the streaming session. `--output-format stream-json` WITHOUT `--verbose` is refused
# by the CLI at argument validation ("When using --print, --output-format=stream-json requires
# --verbose") — rc 1, empty stdout, no model ever reached. It is the rarest kind of sabotage in
# this catalogue: no stub in the suite can see it, because a stub ignores its flags and answers
# anyway, so every behavioural fixture stays green while every REAL mission dies on its first
# phase. What kills it is the dry-run projection, the one place the suite reads the true argv.
mut_RUN_stream_no_verbose() {
  sed -i 's@--output-format stream-json --verbose@--output-format stream-json@' "$1"
}

# Not a gate either, and the other half of the pair: the stream is written but never distilled, so
# $logfile holds the WHOLE session instead of its terminal `result` object. jq then answers once
# per line, `tonumber?` refuses the multi-line string, and every session's cost lands in the ledger
# as null — the judge summing money it can no longer see, with the suite green. Anchors on the call
# site rather than on stream_summary's body: the body is one jq filter whose plausible degradations
# (`select(true)`, `head -1`) are indistinguishable from the fix on a one-result stream, so
# sabotaging it there would score a point no assertion could ever have earned.
mut_RUN_stream_summary_unfiltered() {
  sed -i 's@stream_summary "$streamfile" > "$logfile"@cp "$streamfile" "$logfile"@' "$1"
}

# Not a gate, and the third of the streaming trio: the `|| true` that keeps jq's exit status inside
# stream_summary comes off. jq answers 5 on the first unparseable line, a session killed mid-write
# ends in exactly one, and under `set -euo pipefail` that 5 walks out of the function and aborts the
# bare call in run_phase — the entire run gone with rc 5, no journal line, no ledger row, no gate,
# and nothing printed. Sabotaging the `|| true` and not the `2>/dev/null` beside it is the point:
# the stderr redirect only hides jq's complaint, while the status is what kills.
#
# Anchored on the whole jq line and NOT on the bare `| tail -1 || true`: latest_matching() ends in
# those same five tokens for its own reason (`ls` failing on no match), so the short anchor would
# sabotage two unrelated functions in one mutant and the point it scored would name neither.
mut_RUN_stream_summary_fatal() {
  sed -i "s@jq -c 'select(.type == \"result\")' \"\$1\" 2>/dev/null | tail -1 || true@jq -c 'select(.type == \"result\")' \"\$1\" 2>/dev/null | tail -1@" "$1"
}

# The journal stops naming an unknown cost, half one of two: an answer that carries no money makes
# jq print its own `null`, and the run files that word in the money column as if the CLI had said
# it. The ledger cannot notice — `($cost | tonumber? // null)` maps "?", "null" and "" to the same
# null — so this is a defect only the human reading pipeline.log ever meets, which is exactly the
# kind this catalogue keeps letting through. Caught by the `covered:` cost assertion of
# check-autonomy.sh and by nothing else in that file.
mut_RUN_cost_absent_unlabelled() {
  sed -i 's@ // "?"@@' "$1"
}

# Half two, and a separate entry because it is a separate guard for a separate shape: a session with
# no terminal `result` leaves an EMPTY summary, jq exits 0 having printed nothing, and the `|| echo
# "?"` above it never fires because nothing failed. The journal line came out `cost_usd=  log=…`,
# an unlabelled hole where every other row says `?`. Replaced by `true` rather than deleted, so the
# shape of the function is untouched and only the fallback dies.
mut_RUN_cost_empty_unlabelled() {
  sed -i 's@^  \[ -n "$cost" \] || cost="?"$@  true@' "$1"
}

# `--max-phases` stops stopping. The option still parses and still counts; the run simply keeps
# going and opens every session the pipeline has left — the human who asked for ONE session to look
# at the result gets the whole pipeline instead. The branch is left whole and only its condition
# dies, so the mutant is a runner that reads the flag and ignores it, which is what a regression
# here would actually look like.
mut_RUN_max_phases_ignored() {
  sed -i 's@^    if \[ "$max_phases" -gt 0 \] && \[ "$phases_run" -ge "$max_phases" \]; then$@    if false; then@' "$1"
}

# The watcher's exit status overwrites the session's. The tempting one-liner — `wait` without the
# `|| true`, or with its status kept — and the phase then reports how the WATCHER died instead of
# how the session did: journal and ledger record a green phase for a failed one.
#
# Deliberately NOT the `tee` shape the run_phase comment refuses: that one is already killed by
# the stream witness (a pipe under stdout is not the stream file), so a mutant built on it would
# score a point for an assertion that predates this fix and prove nothing about the rc rule.
mut_RUN_progress_eats_rc() {
  sed -i 's@wait "$watcher" 2>/dev/null || true; fi@wait "$watcher" 2>/dev/null; rc=$?; fi@' "$1"
}

# The observer never starts, so the terminal goes back to the banner and nothing else — the exact
# defect this fix exists to end, and one that hides well because every artifact downstream stays
# correct. Anchored on the call site and not on the `auto` arm of progress_wanted: that arm needs
# a tty, no test has one, and a mutant nothing can reach scores a permanent free point.
mut_RUN_progress_dead() {
  sed -i 's@  if progress_wanted; then stream_watch "$streamfile" & watcher=$!; fi@  watcher=""@' "$1"
}

# Not a gate: the entry point goes back to the bare `main "$@"` it shipped with for its whole life,
# so bash can return from the last command and ask this file for more input. It is the sabotage
# that changes NOTHING observable in any ordinary run — every command still works, every rc is
# still right — and only bites the day something appends to bin/sdd while it is executing, which
# is precisely what the EXEC phase does to it. No behavioural fixture can see it without editing a
# running runner, so what has to catch it is the form assertion in check-entrypoint.sh; if that
# assertion is ever loosened into "the guard appears somewhere", this mutant survives and says so.
# The delimiter is `|` and not the `@` every other mutation here uses: the anchor CONTAINS `"$@"`,
# so an `@` delimiter closes the expression in the middle of the entry point and sed dies with
# "unterminated `s' command". Cheap to write, and it would have read as anchor rot (rc 90).
mut_RUN_entrypoint_unguarded() {
  sed -i 's|^{ main "$@"; exit $?; }$|main "$@"|' "$1"
}

# Not a gate: the ledger goes back to being one namespace shared by accident — every reader sees
# every repo on the machine, which is how a `sdd run` in a /tmp fixture repo once moved the judge's
# own numbers to `66% waste · 2 mission(s)` where the truth was `0% · 1`.
#
# It sabotages the DEFINITION and not any one call site, and that is the whole point: the predicate
# is spliced into cmd_autonomy, kaizen_series and (through the series) the post-pipeline reminder.
# Sabotaging one call would measure one call; sabotaging the definition measures that all of them
# really go through it. What dies is the pair of differential assertions — the series read from two
# repos in check-kaizen.sh, the human table read from two repos in check-autonomy.sh — and neither
# can survive it, because both compare two readings of ONE file against each other.
mut_RUN_ledger_no_repo_filter() {
  sed -i 's@def ledger_row_is_local: if ledger_row_no_repo then false elif (type == "object" and has("repo")) then .repo == $repo else true end;@def ledger_row_is_local: true;@' "$1"
}

# Not a gate: a row with no `repo` key goes back to being local in EVERY repo, and the bucket that
# names it goes back to reading 0. The judge's floor is then movable by rows nobody can attribute
# to any project — three of them cleared `sufficient` in fixture — and nothing in the output says a
# row was even admitted. The expensive shape again: not a number missing, a number moved with no
# reason printed beside it.
#
# It sabotages `ledger_row_no_repo` and NOT `ledger_row_is_local`, which is what keeps it distinct
# from the two entries above: the repo filter itself stays honest (the two-repo differentials stay
# green), so what has to die is the pair that reads the same three sessions with and without the
# key. Emptying the definition kills the counter and the exclusion at once, because both go
# through it — the single-definition discipline, measured.
mut_LEDGER_no_repo_counted_as_local() {
  sed -i 's@def ledger_row_no_repo: type == "object" and ((\.repo // "") == "");@def ledger_row_no_repo: false;@' "$1"
}

# Not a gate: `--all-repos` is still accepted, still documented, and does nothing — the shape of
# dead flag that is worst to have, because the human asks the cross-project question, gets an
# answer, and the answer is about one repo. The complement of the mutation above: that one opens
# the filter that must stay shut by default, this one welds shut the door that must open on demand.
#
# `g` because the flag is parsed in TWO commands (cmd_autonomy and cmd_kaizen) and the differential
# pair reads one of them each: killing only the first would leave the judge's half green and
# measure half a flag. It sabotages the SETTERS and not `ledger_row_is_local`, which is the whole
# point of there being one predicate — a mutant that emptied the predicate would be indistinguishable
# from mut_RUN_ledger_no_repo_filter and would score the same point twice.
mut_AUTONOMY_all_repos_ignored() {
  sed -i 's@LEDGER_ALL_REPOS=1@LEDGER_ALL_REPOS=0@g' "$1"
}

# Issue #206: two refusals, two remedies. The shape question asked on its own, and jq's own words
# when a FIELD fails — before, any failure of the program was blamed on a row that is not an object.
mut_AUTONOMY_jq_stderr_swallowed() {
  sed -i "s|^  ' \"\$file\" 2>\"\$jq_err\")\" \|\| jq_rc=\$?$|  ' \"\$file\" 2>/dev/null)\" \|\| jq_rc=\$?|" "$1"
}
mut_AUTONOMY_shape_not_asked() {
  sed -i "s|^  jq -e -s 'all(type == \"object\")' \"\$file\" >/dev/null 2>&1 \\\\$|  true \\\\|" "$1"
}

# Not a gate: the ledger's repo identity goes back to `git rev-parse --show-toplevel`, which
# answers per WORKTREE. Nothing fails, nothing is malformed — a mission run from `git worktree add`
# simply stamps a path no other checkout of the same repo recognizes, and every reader files those
# rows under `other_repo`. The judge's series goes empty in the isolation workflow this kit itself
# recommends, and it goes empty QUIETLY, which is the shape of defect the repo filter exists to
# forbid: a number that moved with nothing saying why.
#
# It sabotages the ONE definition and not the call sites, like mut_RUN_ledger_no_repo_filter: the
# writer and the three readers all resolve identity here, so emptying the body is what proves they
# really share it. Reverting only the writer (or only the reader) would leave the two sides
# agreeing on the OLD identity — the differential pair reads 3-own/0-foreign either way, and the
# mutant would survive while measuring nothing.
#
# Re-anchored with the `--path-format=absolute` rewrite: it used to replace the `common=` line,
# which that rewrite deleted.
# The shape guard drops, and a git older than 2.31 gets to name the repository. The guard lives in
# git_common_dir_abs, the one resolution ledger_repo_root and mutation_stamp_dir both read (ADR
# 0021). `rev-parse` ECHOES an option it does not know and still exits 0, so the answer is two
# lines — the flag, then the relative common dir — and neither the `|| return 1` after the capture
# (rc is 0) nor `-n` (not empty) refuses it. Caught
# by the pre-2.31 differential pair of check-autonomy.sh, which reads the identity back out of the
# runner under a shim and demands it be the repo or nothing, never the flag. The `case` and its
# `esac` go together: removing the opener alone leaves invalid bash, which is a harness failure and
# not a capture. Re-anchored by issue #72, which left the guard ONE arm (the first byte): the arm
# that emptied an absolute two-line answer is gone, so this mutant now covers the only arm left.
mut_LEDGER_repo_root_shape_blind() {
  perl -0pi -e 's@  case "\$gitdir" in\n    /\*\) ;;\n    \*\)  gitdir="" ;;\n  esac\n@@' "$1"
}

# Issue #73: the runner stops consulting the git on the PATH — the only way a pre-2.31 git reaches
# ledger_repo_root. The modern git then answers both questions and agrees with itself, so every
# identity assertion stays green; only the shim's trace (`seen fell`) shows nobody asked it.
# Issue #72, the other direction: the arm that emptied an absolute answer spanning two lines comes
# back. The only such answer is a repo whose PATH holds a newline, and emptying it is the "not a
# repo" sentinel for a repo that is one — the round-trip world of check-autonomy.sh reads its own
# row as "no data". The shape guard lives in git_common_dir_abs, which ledger_repo_root calls.
mut_LEDGER_repo_root_newline_emptied() {
  sed -i '/^git_common_dir_abs() {/,/^}/ s@^    /\*) ;;$@    /*) [ "$gitdir" = "${gitdir%%$'"'"'\\n'"'"'*}" ] || gitdir="" ;;@' "$1"
}
mut_LEDGER_repo_root_bypasses_shim() {
  sed -i 's@^  local start="${REPO_ROOT:-$PWD}" gitdir$@  local start="${REPO_ROOT:-$PWD}" gitdir PATH="/usr/bin:/bin:$PATH"@' "$1"
}

mut_LEDGER_repo_root_toplevel() {
  sed -i '/^ledger_repo_root() {/,/^}/ s@^  gitdir="\$( git_common_dir_abs "\$start" )" || return 0$@  printf "%s" "$( git -C "$start" rev-parse --show-toplevel 2>/dev/null )"; return 0@' "$1"
}

# Not a gate: the preflight goes back to asking whether the agent copy EXISTS, which is what it did
# for its whole life while printing "N kit agent(s) checked" — a label over a comparison that never
# happened. The harness loads the copy, so with this in place the kit source can be corrected and
# every agent keeps running the old text, green in everything (2132cf5 did exactly that).
#
# It sabotages the `cmp -s` arm only, leaving the "not installed" arm intact: an absent copy still
# fails, so any assertion that merely counts preflight failures or reads its rc survives. What dies
# is the differential pair in check-preflight.sh — one fixture read twice, one byte apart — plus
# the stale message itself. `elif` → `elif false &&` keeps the branch syntactically alive so the
# mutant is valid bash and the sabotage is precisely the comparison, nothing else.
mut_PRE_agent_presence_only() {
  sed -i 's@elif ! cmp -s "$a" "$copy"; then@elif false \&\& ! cmp -s "$a" "$copy"; then@' "$1"
}

# Issue #83: the "N kit agent(s) checked" line is the one the operator reads, and no fixture saw it
# — it printed under a preflight-wide `fails -eq 0` that every offline fixture misses. Now counted
# per block; one mutant per way the line can lie: silent, miscounted, printed under a failure, and
# back on the preflight-wide counter (silent again whenever anything ELSE is red).
mut_PRE_agents_checked_silent() {
  sed -i 's@then ok "$n kit agent(s) checked"; fi$@then :; fi@' "$1"
}
mut_PRE_agents_checked_miscounted() {
  sed -i '/^  local a name copy n=0 fails_before_agents=/,/kit agent(s) checked/ s@^    n=$((n + 1))$@    n=$((n + 2))@' "$1"
}
mut_PRE_agents_checked_despite_fail() {
  sed -i 's@\&\& \[ "$fails" -eq "$fails_before_agents" \]; then ok@; then ok@' "$1"
}
mut_PRE_agents_checked_preflight_wide() {
  sed -i 's@\[ "$fails" -eq "$fails_before_agents" \]; then ok "$n kit agent@[ "$fails" -eq 0 ]; then ok "$n kit agent@' "$1"
}

# The missing-command hint is advisory, but must name a remedy that works in the current repo.
mut_PRE_sdd_plan_missing_silent() {
  sed -i '/^cmd_preflight() {/,/^}/ s@^  if \[ ! -f "\$REPO_ROOT/.claude/commands/sdd-plan.md" \] \&\&$@  if false \&\&@' "$1"
}
mut_PRE_sdd_plan_kit_names_link_agents() {
  sed -i '/^cmd_preflight() {/,/^}/ s@^    if \[ "\$REPO_ROOT" = "\$SDD_HOME" \]; then$@    if false; then@' "$1"
}

# The preflight stops asking whether TEST_CMD would run anything at all. A `true` left behind while
# the config was being wired up then passes preflight, and after it gate_EXEC, gate_QA and
# gate_REVIEW pass instantly, in every mission, for ever — each phase certifying itself against a
# run that never happened, through the one key the whole pipeline trusts.
# It is caught by the MESSAGE half of check-preflight.sh's no-op assertion, and only that half.
# This comment used to claim a second sabotage for free — that blinding the heuristic also killed
# the "a TEST_CMD the heuristic already refused is not executed at all" witness, so that assertion
# needed no mutant of its own. It did not: the block ran `TEST_CMD="true"`, and a builtin that
# writes nothing leaves `ran=0` in the blinded world exactly as in the correct one. The witness was
# a constant, and this entry was the reason nobody looked. The value there is now a script that
# marks the witness when run, and the execution half has its own entry below.
mut_PRE_testcmd_noop_blind() {
  sed -i '/^cmd_preflight()/,/^}/ s@if test_cmd_looks_noop "\$TEST_CMD"; then@if false; then@' "$1"
}

# The refusal that refuses in words and runs the command anyway. `_fail` counts and returns, so the
# "runs nothing" sentence still reaches the terminal untouched and every wording assertion in
# check-preflight.sh stays green — the execution is the ONLY observable, and `$PROBE/witness` is the
# only place it is observable from. Sabotaging the arm rather than the heuristic is what separates
# the two halves: mut_PRE_testcmd_noop_blind above kills the message, this one leaves it alone.
mut_PRE_testcmd_noop_runs_anyway() {
  sed -i '/^cmd_preflight()/,/^}/ s@if test_cmd_looks_noop "\$TEST_CMD"; then@if test_cmd_looks_noop "$TEST_CMD"; then run_check_cmd "$TEST_CMD" "preflight-test" || true;@' "$1"
}

# The listing predicate stops normalising — issue 118, one mutant per half. Without the whitespace
# half a TAB before `--list` is certified; without the quote half `"--list"` is. Both reach the
# suite as a bare `--list` through run_check_cmd's eval. Caught by `a TAB or a quoted --list is
# refused like a spaced one` in check-preflight.sh (each half answers for its own world) and by
# `health refuses a TAB or a quoted --list in the kit's TEST_CMD` in check-health.sh.
mut_PRE_testcmd_list_unnormalised() {
  sed -i '/^test_cmd_lists_only() {/,/^}/ s@^  tc="\${tc//\[\[:space:\]\]/ }"$@  :@' "$1"
}
mut_PRE_testcmd_list_unquoted() {
  sed -i '/^test_cmd_lists_only() {/,/^}/ s@^  tc="\${tc//\[\\"\\'"'"'\]/}"$@  :@' "$1"
}
# The third half, from the PR #167 review: without it `--list; true` is certified, because the
# operator glues itself to the flag and the padded match never sees ` --list `. Caught by `a
# --list ended by a shell operator is refused like a spaced one` in check-preflight.sh.
mut_PRE_testcmd_list_unseparated() {
  sed -i '/^test_cmd_lists_only() {/,/^}/ s@^  tc="\${tc//\[;&|()<>\]/ }"$@  :@' "$1"
}

# config_read_key stops telling a config that does not EVALUATE from an absent one — the source's
# failure falls through, the unset variable reads as rc 1 and install buys the defaults in silence
# (PR #167 review). Caught by `install says a config that does not evaluate does not load, instead
# of using defaults in silence` in check-preflight.sh.
mut_PRE_config_eval_blind() {
  sed -i '/^config_read_key() {/,/^}/ s@^  if \[ "\$rc" -ne 0 \]; then$@  if false; then@' "$1"
}

# The greenfield warn stops being narrow — issue 53. With the root check skipped, a failing TEST_CMD
# whose runner merely CITES its manifest is excused although the manifest is right there — a
# malformed package.json makes npm name it. Caught by `a manifest the runner cites while it exists
# (malformed) is still a fail` in check-preflight.sh.
mut_PRE_greenfield_warn_always() {
  sed -i '/^test_cmd_missing_manifest() {/,/^}/ s@\[ ! -e "\$REPO_ROOT/\$manifest" \] || return 1@:@' "$1"
}
# The other guard of the same excuse: the runner no longer has to SAY its manifest is missing. Then
# `npm --prefix sub test` with a red suite under sub/, and any red suite of a known runner in a repo
# whose manifest lives elsewhere, is excused. Caught by `a red suite whose runner never said its
# manifest is missing still fails` in check-preflight.sh.
mut_PRE_greenfield_warn_without_evidence() {
  sed -i '/^test_cmd_missing_manifest() {/,/^}/ s@\[ -n "\$log" \] && grep -qE "\$evidence" "\$log" 2>/dev/null || return 1@:@' "$1"
}

# The Node TEST_CMD rule has four owners, one mutant each. install goes back to a bare `npm test`
# whatever the package.json declares — the defect a Codex review of warehouse_explorer_api PR #7
# surfaced, measured in four of six Node repos.
mut_PRE_node_install_bare() {
  sed -i 's@then test_cmd="\$(node_test_cmd)"@then test_cmd="npm test"@' "$1"
}

# The preflight half goes blind: the helper still runs, it just never names a missing script.
mut_PRE_node_outside_blind() {
  sed -i '/^node_scripts_outside_test_cmd()/,/^}/ s@|| printf .%s . "\$s"@|| true@' "$1"
}

# The composed value goes to sed unescaped, and `&&` turns into the matched text twice.
mut_PRE_node_sed_unescaped() {
  sed -i 's@-e "s|<TEST_CMD>|\$test_cmd_sed|g"@-e "s|<TEST_CMD>|$test_cmd|g"@' "$1"
}

# The whole-word match degrades to a substring, and `build:prod` starts standing in for `build`.
mut_PRE_node_outside_substring() {
  sed -i '/^node_scripts_outside_test_cmd()/,/^}/ s@grep -qE "(^|\[^\[:alnum:\]_:-\])\${s}(\[^\[:alnum:\]_:-\]|\\\$)"@grep -qF "$s"@' "$1"
}

# A package.json the kit could not read goes back to reading as "declares no gate script": install
# loses the cause of the pending TEST_CMD, and preflight stays silent about the unread manifest.
mut_PRE_node_manifest_unread_blind() {
  sed -i '/^node_manifest_unread()/,/^}/ s@^    || { printf .package.json does not parse as JSON.; return 0; }$@    || return 0@' "$1"
}

# The jq-absent branch goes: an unread manifest is still said, but blamed on the JSON.
mut_PRE_node_manifest_jq_missing_blind() {
  sed -i '/^node_manifest_unread()/,/^}/ s@  if ! command -v jq >/dev/null 2>&1; then printf .jq is not installed.; return 0; fi@  :@' "$1"
}

# Only TEST_CMD stays escaped: a branch carrying `&` comes out of the starter as the matched text.
mut_RUN_install_branch_unescaped() {
  sed -i 's@    branch_sed="\$(sed_replacement "\$branch")"@    branch_sed="$branch"@' "$1"
}

# Not a gate: the base branch warning goes back to being decoration. The body is emptied while the
# function keeps existing and keeps returning 0, so every call site stays syntactically valid and
# nothing else about the runs changes — which is exactly the shape of the defect this closes, a
# warning that only ever reached cmd_preflight while `sdd run` and `sdd kaizen` opened committing
# sessions in silence.
#
# It sabotages the DEFINITION, for the same reason mut_RUN_ledger_no_repo_filter does: killing the
# call in cmd_run leaves check-kaizen.sh green and killing the one in cmd_kaizen leaves
# check-gates.sh green, so a per-call-site sabotage would measure one door. Emptying the body kills
# the presence half of BOTH differential pairs at once, and only that proves all three doors really
# go through the one function.
mut_RUN_base_branch_warn_dead() {
  sed -i 's@^  \[ -n "\$branch" \] && \[ -n "\$DEFAULT_BRANCH" \] && \[ "\$branch" = "\$DEFAULT_BRANCH" \] || return 0$@  return 0@' "$1"
}

# Treat the pending branch assignment as if TICKET were not going to create it.
mut_RUN_base_warning_before_ticket() {
  sed -i '/^ticket_will_cut_branch() {/,/^}/ s@^  \[ "\$JIRA_ENABLED" = true \]@  false@' "$1"
}

# Not a gate: `sdd approve` keeps working, keeps asking, keeps committing — and writes `auto`
# instead of `humano-<date>`. The gate opens either way, so nothing that reads an rc can see it,
# and every downstream reader (the handoffs, the kaizen judge, a human doing archaeology on the
# history) is now told the plan cleared PLAN-AUTO on its own when in fact a human typed y. The
# expensive shape: not a command that fails, a command that lies in a committed artifact.
#
# It sabotages the single definition of the value rather than the write call, and that is what
# makes it survivable enough to be interesting: the command's own read-back guard compares against
# the same variable, so the mutant passes its self-check and reaches `git commit`. Splitting the
# literal across the write and the verify would leave a mutant that merely dies, which measures
# nothing. What has to die is the assertion demanding `humano-` AND the absence of `auto`.
mut_RUN_approve_writes_auto() {
  sed -i 's@^  local approved_as; approved_as="humano-\$(date +%F)"$@  local approved_as; approved_as="auto"@' "$1"
}

# `sdd approve` goes back to reading a kaizen-born `auto` as an approval already given — the exact
# state the kit shipped in between increment I4 and this fix, and the one sdd-qa walked: gate_PLAN
# refuses the plan and names this command, the command answers "already approved — nothing to do",
# and the two loop forever with no exit but the hand-edited frontmatter the command exists to end.
# Nothing fails, nothing warns; the runner simply prints an instruction that cannot be obeyed.
#
# The SECOND deliberate exception to "sabotage the definition, never the call site", for the same
# reason mut_RETRY_base_branch_warn_dead is the first: the defect this increment closes IS a reader
# that does not consult the shared condition, and mut_PLAN_kaizen_born_blind already empties the
# definition for both readers at once. Sabotaging the body again would measure that entry's ground
# twice and leave the approve door borrowing its coverage from a neighbour. What has to die here is
# `approve resolves` and only it — the gate keeps refusing, so every kaizen-born assertion above it
# stays green and the score credits this entry for the remedy alone.
#
# Addressed to cmd_approve's body: `plan_approves_itself` is read in two functions, and an
# unaddressed substitution would be a sabotage of the gate wearing this entry's name. The range
# ends at the first column-zero `}`, which is cmd_approve's own — every line of the body is
# indented.
mut_RUN_approve_bails_on_kaizen_born() {
  sed -i '/^cmd_approve() {/,/^}/ s@^      if ! plan_approves_itself; then$@      if true; then@' "$1"
}

# `sdd approve` stops refusing a mission whose plan is not on disk: the guard still asks gate_PLAN
# and still tests the reason, it simply does nothing about it. The command then previews, writes
# `aprovacao: humano-<today>` and commits — an approval of a mission that is one file, with the
# next `sdd run` opening an EXEC session over no plan and no increments.
#
# `:` and not a deletion: the `then` needs a body, and a mutant that dies of bash scores a point
# for a door that was never opened. Range-addressed to cmd_approve because `die "$GATE_WHY"` is
# also how cmd_kaizen refuses an unreadable ledger, and an unaddressed sed would sabotage the two
# commands at once. Caught by the `covered:` assertion of check-gates.sh and by nothing else —
# measured, and unsurprising: every other approve fixture ships the three artifacts, so gate_PLAN
# never answers `missing ` for them.
mut_RUN_approve_no_plan_blind() {
  sed -i '/^cmd_approve() {/,/^}/ s@; then die "$GATE_WHY"; fi@; then :; fi@' "$1"
}

# `sdd approve` reads "no character arrived" as a no again (issue #52): rc 0 and "not approved", the
# answer a human who typed N gets, so a harness with no terminal and a human refusal look the same
# to every caller. Addressed to cmd_approve; `return 66` is its only one.
mut_RUN_approve_eof_silent() {
  sed -i '/^cmd_approve() {/,/^}/ s@^    return 66$@    info "  not approved — nothing was written"; return 0@' "$1"
}

# The runner stops reading the `branch:` field — the state the kit lived in until this mission, and
# the one that let five phases of the SQ-97 pilot commit into another PR's branch. It is a no-op
# that costs nothing and breaks nothing on screen: the run goes on, the gates pass, and every
# commit lands wherever the human happened to be standing.
#
# It blanks the READ rather than the checkout, which keeps the mutant honest in two ways. The whole
# function still runs, so an assertion that merely reached the code would stay green; and the
# empty-value no-op is the one path left alive, so the placeholder assertion survives on purpose —
# what has to die is the pair that proves the declared branch is honoured, checked out when it
# exists and cut from the CURRENT branch when it does not.
#
# The dry-run guard would have been the obvious anchor and is the wrong one: pipeline_log_line
# carries a byte-identical line, so a `sed` on it sabotages two functions at once and the score
# would credit this entry for whatever the other one broke.
#
# Since #156 the read lives in mission_branch_declared, the one definition ensure_mission_branch
# and cmd_approve both call, so the range is that function's and blanking it also takes the
# approve's switch: the approve pair (`lands on the declared branch`, `refuses a declared branch`)
# dies alongside the run's. Which door still calls the function is what the per-door entries say
# (mut_RETRY_branch_switch_dead, mut_APPROVE_skips_mission_branch).
mut_RUN_branch_switch_dead() {
  sed -i '/^mission_branch_declared() {/,/^}/ s@^  want="\$(frontmatter "\$MISSION_DIR/00-missao.md" branch)"$@  want=""@' "$1"
}

# Lets a declared branch name that git reads as an OPTION through to the checkout. The case arm
# stays in the file, it simply stops matching — so the function still looks guarded to a reader, and
# `branch: -f` becomes `git checkout -f`: a legal command that returns 0, switches to nothing and
# DISCARDS every uncommitted change in the tree. The run then goes on, on the branch the human was
# already standing on, with the `ok` line announcing a switch that never happened. It is the only
# path in this function that destroys work rather than merely landing in the wrong place.
#
# The pattern is what gets sabotaged rather than the `die`, because a mutant that turned the die
# into a `return 0` would make the whole field a no-op and kill three other assertions with it —
# this entry has to be credited for the option-shaped name and nothing else.
# The destination-presence guard is disabled while the post-check remains intact. The run still
# stops, but only after changing branches: the property is refusal BEFORE checkout, because a
# failed invocation may not replace the operator's working tree.
mut_RUN_branch_orphan_blind() {
  sed -i '/^  if ( cd "$REPO_ROOT" && git show-ref/,/^  else$/ s@^    \[ -z "$mismatches" \] \\$@    true \\@' "$1"
}

# Compares only 00-missao.md before checkout. A destination with the same branch field and an old
# 01-plano.md then reaches the checkout — the reproduced defect this stage closes.
mut_RUN_branch_plan_integrity_blind() {
  sed -i 's@^    for artifact in 00-missao.md 01-plano.md; do$@    for artifact in 00-missao.md; do@' "$1"
}

# The symmetric partial guard: 01-plano.md agrees, but other bytes of 00-missao.md changed. Keeping
# it separate proves neither approved input borrows coverage from the other.
mut_RUN_branch_mission_integrity_blind() {
  sed -i 's@^    for artifact in 00-missao.md 01-plano.md; do$@    for artifact in 01-plano.md; do@' "$1"
}

# Drops the second comparison. The post-checkout hook in check-gates changes the plan after the
# destination passed the first comparison, so only this validation can stop the run.
mut_RUN_branch_postcheck_blind() {
  sed -i 's@^    || die "after switching from @    || : "after switching from @' "$1"
}

mut_RUN_branch_option_name() {
  sed -i 's@^    -\*) die "the branch@    -x-that-never-matches*) die "the branch@' "$1"
}

# `sdd retry` goes back to being the silent door: the function still exists, still warns for the
# other three, and this one call site simply is not there — which is the exact state the kit lived
# in until this increment. Nothing on screen changes except the missing line, and the phase gets
# redone and committed into whatever branch the human was standing on.
#
# The ONE deliberate exception to "sabotage the definition, never the call site" in this catalogue.
# The defect this increment closes IS an absent call site, and mut_RUN_base_branch_warn_dead
# already empties the definition — so a second sabotage of the body would measure the same thing
# twice and this door would keep its own coverage from a neighbour's entry. What has to die is the
# `retry ` pair in check-gates.sh, and only the pair: the three other doors stay warning, so every
# assertion about them stays green and the score credits this entry for nothing but the fourth.
#
# The sed is ADDRESSED to cmd_retry's body so it does not also silence cmd_run.
mut_RETRY_base_branch_warn_dead() {
  sed -i '/^cmd_retry() {/,/^}/ s@^  warn_if_on_base_branch$@  :@' "$1"
}

# `sdd approve` goes back to being the silent fifth door: it still prints the plan, still asks, and
# still commits — into whatever branch the human is standing on, saying nothing. The state the kit
# shipped in between increment I1, which created this door, and the fix that closed it; sdd-qa
# walked it and found a `chore(missao)` commit dropped into the base branch without a word.
#
# The THIRD deliberate exception to "sabotage the definition, never the call site", and the same one
# mut_RETRY_base_branch_warn_dead declares: the defect this increment closes IS an absent call site,
# and mut_RUN_base_branch_warn_dead already empties the body for every door at once. A second
# sabotage of the definition would measure that entry's ground a third time and leave this door
# borrowing its coverage from a neighbour. What has to die is the `approve warns` pair and only it —
# the other four keep warning, so every assertion about them stays green.
#
# ADDRESSED to cmd_approve's body: after this fix the line `  warn_if_on_base_branch` appears five
# times, and an unaddressed substitution would gut all five while wearing this entry's name. The
# range ends at the first column-zero `}`, which is cmd_approve's own — every line of the body is
# indented, including the awk program and the two `-m` arguments of the commit.
#
# Since #156 the call sits in the `else` arm (empty or placeholder `branch:`), four spaces deep; the
# fixture that kills it (`QW`, `branch:` empty) still walks that arm. A blank line would leave the
# `else` empty, which bash refuses, so the call becomes `:`.
mut_APPROVE_base_branch_warn_dead() {
  sed -i '/^cmd_approve() {/,/^}/ s@^    warn_if_on_base_branch$@    :@' "$1"
}

# The approve stops entering the declared branch (#156) — the call stays in the source as a no-op,
# so the rest of the command, the directory commit included, runs exactly as written and lands
# wherever the human stands. Per door, like mut_RETRY_branch_switch_dead: the field read is
# mut_RUN_branch_switch_dead's, and it cannot say which door still calls the function. Addressed
# to cmd_approve, the line is byte-identical in cmd_run and cmd_retry.
mut_APPROVE_skips_mission_branch() {
  sed -i '/^cmd_approve() {/,/^}/ s@^  ensure_mission_branch$@  :@' "$1"
}

# The approve commit shrinks back to 00-missao.md alone (#156): the plan and the checkpoint are left
# as `??` for the next gate_REVIEW to refuse as a dirty tree. The commit then carries one path (two
# with the ADR), never the four the approve probe demands.
mut_APPROVE_commits_only_missao() {
  sed -i '/^cmd_approve() {/,/^}/ s@^  local -a paths=( "\$mission_rel" )$@  local -a paths=( "$rel" )@' "$1"
}

# The file `adr:` names leaves the approval commit: the decision the plan rests on stays untracked
# on the branch the plan now lives on. Only visible because the approve fixture leaves its ADR
# UNTRACKED — committed and intact, leaving it out would change nothing in the diff.
mut_APPROVE_adr_file_left_out() {
  sed -i '/^cmd_approve() {/,/^}/ s@^    paths+=( "\$adr_value" )$@    :@' "$1"
}

# The ORDER of the two guards in cmd_run, not their presence. Both calls stay — the warning simply
# moves ahead of the checkout, which is the shape a future editor arrives at honestly, following the
# "ahead of anything that could scroll it away" rule the other four doors state. What it produces is
# a human told the pipeline will commit into the base branch by a runner that moves them off it one
# line later. `cmd_retry` has had this entry since it was written; cmd_run went without, and the gap
# was measured (the swap left the whole suite green) by the REVIEW round of 20260816-portas-do-humano.
#
# Range-addressed to cmd_run: `ensure_mission_branch` now appears twice in the file and
# `warn_if_on_base_branch` five times, so an unaddressed sed would credit this entry for breaking
# somebody else's call site.
mut_RUN_branch_order_swap() {
  sed -i '/^cmd_run() {/,/^}/ {
    /^  ensure_mission_branch$/d
    s/^  if .*ticket_will_cut_branch; then warn_if_on_base_branch; fi$/&\n  ensure_mission_branch/
  }' "$1"
}

# frontmatter_write stops being scoped to the frontmatter block and rewrites the first line shaped
# like the key ANYWHERE in the file. A mission body legitimately quotes its own frontmatter — this
# repo's own 00-missao.md does — so the mutant silently rewrites committed prose. Sabotaging the
# DEFINITION and not a call site: there is one caller today, and the property belongs to the writer.
mut_FRONTMATTER_write_unscoped() {
  sed -i 's/^    inside && !written {$/    !written {/' "$1"
}

# Not a gate: `--all-repos` keeps working EVERYWHERE except in the one line the agent is handed.
# The gate reads its series in-process under the flag, the prompt tells the agent to run the bare
# `--series`, and the two halves land on different `latest` shas — so no `kit_sha_judged:` the
# agent can write is the one the gate hunts for. Nothing is malformed and no number is wrong: the
# PHASE is unsatisfiable, the runner retries once, and `BLOCKED in KAIZEN — no-progress` buys a
# blocked row with two opus sessions (BUG-1, sdd-qa, mission 20260817-eixo-do-juiz).
#
# It sabotages the propagation and NOT the setters: `AUTONOMY_all_repos_ignored` already welds the
# setters shut, and a mutant that killed those again would score the same point twice while leaving
# this half unmeasured. Killing only `ledger_flags` keeps the gate's reading flagged and the
# prompt's bare — which is precisely the split, and precisely what the differential pair in
# check-kaizen.sh reads. The control half of that pair (no flag ⇒ both bare) stays green here, as
# it must: a "fix" that hardcoded the flag into the prompt is the mutant this one does not cover.
# The judge goes back to reading only the repo it stands in — the dead letter ADR 0003 was for nine
# days. Nothing fails and nothing is malformed: `sdd kaizen` in the kit repo simply looks at the one
# repo 0003 declared unusable, files every real target repo's rows under `other_repo`, and can only
# ever answer `indeterminado`. Measured on 20260825-frete-cif-fob: 21 comparable rows excluded, and
# three missions planned on a frozen sha that would all have come back indeterminate.
#
# ⚠️ RANGE-ADDRESSED to the head of cmd_kaizen, and the address is load-bearing:
# `LEDGER_ALL_REPOS=1` is also the `--all-repos)` arm of two option loops, so an unaddressed sed
# would sabotage three sites while claiming one — the defect the r2 review of 20260818-lote-facil
# found twice in this very catalogue.
#
# It REPLACES mut_KAIZEN_prompt_series_unflagged, which anchored on the `ledger_flags` machinery
# that propagated the flag from the invocation into the agent's written command line. That
# machinery is gone: with one reading the gate and the prompt cannot land on different series, so
# the defect it reproduced is structurally unreachable and a mutant for it would SURVIVE while
# measuring nothing. This one reproduces the defect that took its place.
mut_KAIZEN_series_default_per_repo() {
  sed -i '/^cmd_kaizen() {/,/^  local series_only=0$/ s@^  LEDGER_ALL_REPOS=1$@  LEDGER_ALL_REPOS=0@' "$1"
}

# The ratchet of `sdd health` stops being a ratchet and becomes a one-way gate: a NEW finding
# still fails, a baseline line that stopped being a finding no longer does. The debt list turns
# into folklore — it can only grow, and every line anyone ever pays off stays in the file
# describing a world that no longer exists. Nothing breaks, nothing is malformed, and the command
# still prints a green "ratchet: N known debt(s)"; the number is simply about nothing.
#
# Caught by tests/check-health.sh, which until this mission had no ancestor: cmd_health was the
# only command of the runner no sensor ran. It kills assertion 2 (the stale line) and assertion 3
# (the differential) and leaves assertion 1 alive — and that PAIR is the point. A one-way ratchet
# that still refused the other direction with the same sentence would satisfy assertions 1 and 2
# while distinguishing nothing; the survivor is what proves the differential measures.
#
# Anchored on the herestring of the second loop, which is the only thing that tells the two loops
# apart: they are the same three lines otherwise, and the first reads `<<< "$known"`.
#
# The `@` delimiter is not a taste: with sed's usual `|`, the substitution opens with the literal
# text `s|grep -q`, and tests/check-pipefail.sh reads that as a writer piped into `grep -q` — the
# SIGPIPE bug it exists to forbid. It was right to: a human reading `|grep -q` sees a pipe too.
# The two guards the r2 review of 20260818-lote-facil added to the family the mission thought it
# had closed. `sdd health` runs under `set -euo pipefail`, so a capture whose command reports
# non-zero — and for grep, "no match" IS non-zero — kills the runner AT THE ASSIGNMENT, leaving
# every health_bad below it as dead code. The mission fixed five sites one at a time; eleven more
# were still live, three of them reproduced end to end. Both mutants below are caught by the
# `guard:` rule of check-health.sh, which censuses the whole region instead of probing one site.
#
# ⚠️ Both carry a RANGE ADDRESS and neither may lose it: `| sort -u || true)"` occurs three times
# in cmd_health alone, so an unaddressed `sed` would sabotage two extra sites in silence — the
# defect this same review round found twice in the pre-existing catalogue.
mut_HEALTH_gates_capture_aborts() {
  sed -i '/# --- 4. every gate has a mutation/,/# --- 5. drift load_config/ s@| sort -u || true)"@| sort -u)"@' "$1"
}

# The provenance line read, which is the site where the silence cost the most: `-f "$tpl"` proves
# the file is there and nothing about the LINE, so a skill that renamed the field it pins killed
# the run in exactly the case health_provenance exists to report.
mut_HEALTH_provenance_line_aborts() {
  sed -i '/# qa-execution report: the Status line/,/# registry bug: the Status line/ s@"\$tpl" || true)"@"$tpl")"@' "$1"
}

mut_HEALTH_ratchet_one_way() {
  sed -i 's@grep -qxF "\$line" <<< "\$HEALTH_FINDINGS"@true@' "$1"
}

# The blind exemption removed: a check that declared itself unable to measure has its baseline line
# judged anyway, and the ratchet tells the operator to DELETE the backlog ratchet's only anchor.
# Destructive advice out of a measurement that did not happen — worse than saying nothing, which is
# why it is a mutant and not a comment. Caught by "a baseline line whose producer went blind is not
# called stale" in check-health.sh.
mut_HEALTH_stale_judges_the_blind() {
  sed -i 's@if grep -qxF "${line%% \*}" <<< "$HEALTH_BLIND"; then@if false; then@' "$1"
}

# The grade-table criteria loop passes by never iterating: with the skill's heading renamed the
# `while` runs zero times, `missing` stays empty, `checked` goes up, and the summary announces
# `all 3 fixtures match` about a table it never read. The exact drift health_provenance exists to
# catch, certified as absent by health_provenance itself.
mut_HEALTH_provenance_empty_table() {
  sed -i 's@if \[ "$n_crit" -eq 0 \]; then@if false; then@' "$1"
}

# Fixture provenance always agrees. `sdd health` goes on reporting "provenance: N fixture(s) match
# the installed skills" while comparing nothing — which is the exact shape of the most expensive
# bug in the kit's history, now inside the instrument built to catch it. A fixture written from
# memory agrees with the wrong gate forever, and this check is the only thing that ever notices.
#
# It sabotages the COMPARISON and not the skill lookup: a mutant that hid the template would be
# SKIPPED by design (missing skill ⇒ skipped, like the absent linter), so it would fail nothing
# and score a point for a door that was never open.
# ⚠️ ADDRESSED BY RANGE, and the range is the whole point. `if [ "$line" = "$fix" ]; then checked`
# is byte for byte the same line in the qa-execution branch and in the qa-report one, so a bare
# `sed` sabotages BOTH and this single entry silently becomes two — the "one mutation, one line"
# discipline of this file broken, and, worse, a dedicated entry for the qa-execution comparison
# made impossible to ever score, because this one would already be killing it. Caught in the r1
# review of 20260817-catraca-do-backlog. The two entries below are the other two comparisons,
# which used to be an open TODO.md finding for exactly this reason: no fixture installed the skills
# they read, so neither could honestly carry a mutation. Now that both have one, the range here
# earns its keep three times over.
mut_HEALTH_provenance_blind() {
  sed -i '/# registry bug: the Status line/,/# codereview grade table/ s|    if \[ -n "\$line" \] && \[ "\$line" = "\$fix" \]; then checked|    if true; then checked|' "$1"
}

# The FIRST of the three comparisons goes blind: the qa-execution report fixture agrees with any
# template the skill ships. Range-addressed for the same reason as the entry above and against the
# same byte-identical line — this one takes the half BEFORE the qa-report branch.
#
# Caught by the `covered:` assertion of check-health.sh and by nothing else, measured one mutant at
# a time: assertion 4 reads the qa-report comparison, which this leaves untouched, and every other
# assertion in that file runs with no skill installed at all.
mut_HEALTH_report_provenance_blind() {
  sed -i '/# qa-execution report: the Status line/,/# registry bug: the Status line/ s|    if \[ -n "\$line" \] && \[ "\$line" = "\$fix" \]; then checked|    if true; then checked|' "$1"
}

# The THIRD comparison goes blind: the codereview grade table may grow a criterion the gate fixture
# never covers and `sdd health` says nothing. It is not a `$line = $fix` twin — it is a loop that
# collects the uncovered criteria and then judges — so it needs its own sabotage, and the verdict
# is where it goes: the loop keeps running and the finding is simply never spoken. Left as an `if`
# with both branches whole, so the `else` that counts the fixture as checked still runs and the
# mutant reports "provenance: 1 fixture(s) checked" exactly like a healthy kit.
mut_HEALTH_grade_table_blind() {
  sed -i 's@    elif \[ -n "$missing" \]; then@    elif false; then@' "$1"
}

# The backlog ratchet goes blind: `sdd health` still runs the whole TODO.md check, still refuses a
# suite that prints no count — and then records nothing. The debt is free to grow in silence
# again, which is the entire defect the mission that added this check exists to close.
#
# ⚠️ It is caught by the STALE-BASELINE half of the ratchet, not by the new-finding half, and that
# is correct: with nothing emitted there is no finding to be outside the baseline — it is the
# baseline's own line that loses its pair. Written down because the shape invites a future session
# to "fix" the mutation, believing it aims at the wrong branch. Concretely: assertion 6 of
# check-health.sh builds a baseline carrying a wrong count on purpose and demands BOTH sentences
# out of that one world, so the mutant satisfies half a conjunction and fails it.
#
# The line is replaced, never deleted: it is the whole body of an `else`, and an `else` with no
# body is a syntax error — the mutant would die of bash, scoring a point for a door never opened.
mut_HEALTH_todo_count_blind() {
  sed -i 's@^    health_finding "todo-findings .*@    true@' "$1"
}

# ─── the five silent aborts of cmd_health ─────────────────────────────────────────────────────
# One family, five entries, and the split is deliberate: each restores ONE site to the bare form
# that used to be there, so the score stops crediting one guard for the other four. They are the
# cheapest mutants in the catalogue to write and the ones that would hurt most to lose — every
# single one of them was a REAL defect measured against the real runner, not an invented one, and
# the shape they restore is the shape a future session writes by default.
#
# All five are range-addressed or anchored on the guard's own text, never on a line number: the
# bare form `x="$(cmd)"` is the most common line in this file, and an unaddressed sed would
# sabotage half the runner and score five points for one door.

# `sdd health` goes back to dying on the suite capture. A RED SUITE — the one case the command
# exists to report — prints the header, rc 1, and nothing else: `set -e` kills the assignment
# before health_bad can say a word, and checks 2 through 8 never run at all.
#
# ⚠️ Caught by the `abort: a red suite` assertion of check-health.sh and by NOTHING ELSE, because
# rc 1 is what a reporting health_bad returns too. Every other assertion in that file reads a
# green stub suite, so this mutant leaves them all alive — which is the point of the split.
mut_HEALTH_suite_capture_aborts() {
  sed -i '/^cmd_health() {/,/^}/ s@" || rc=$?@"; rc=$?@' "$1"
}

# The `score:` read goes back to killing the run when it matches nothing. The branch below it
# still carries the sentence "health went blind to the mutation" — it simply becomes unreachable,
# so the kit's mutation score can silently stop being printed and `sdd health` reports it as a
# crash instead of as the contract breach it is.
mut_HEALTH_score_read_aborts() {
  sed -i "s@grep '^score: ' <<< \"\$out\" | tail -n 1 || true@grep '^score: ' <<< \"\$out\" | tail -n 1@" "$1"
}

# The two halves of issue #104. The shape branch neutered: a `score:` present and unparseable walks
# past the three `[ "" -ne … ]` (each errors out to false) into `ok` and the stamp. The first line
# read instead of the last: a green `score:` above the catalogue's red verdict stamps.
mut_HEALTH_score_shape_branch_blind() {
  sed -i '/^cmd_health()/,/^}/ s@^  elif \[ -z "\$score_nums" \]; then$@  elif false; then@' "$1"
}
mut_HEALTH_score_reads_first_line() {
  sed -i "s@grep '^score: ' <<< \"\$out\" | tail -n 1 || true@grep '^score: ' <<< \"\$out\" | head -n 1 || true@" "$1"
}

# `sdd health` goes back to certifying a catalogue with a mutant ALIVE. The comparison loses its
# second operand, so `score: 103 caught, 0 known gap(s), of 104` — one assertion the suite does not
# have — walks straight into `ok`, exactly as the pre-mission form did, and the operator reads
# `kit healthy` over a hole.
#
# Not an invented defect: that line sat on main between PR #12 and #13, for days, because f6ecf73
# rotted the anchor of mut_HEALTH_grade_table_blind and every gate ran only the fast suite. Since
# 4c86712 the catalogue is opt-in and this command is its ONLY caller, so `ok` here is the entire
# verdict on the catalogue.
#
# Range-addressed to the body of cmd_health, per the header of the five above: `[ "$caught" -ne
# "$total" ]` is a shape this file would rather not chase across the whole runner.
# Caught by `mutation: a score whose caught differs from total is refused` in check-health.sh and
# by nothing else — every other world in that file reads a stub score whose two numbers agree.
mut_HEALTH_mutation_survivor_blind() {
  sed -i '/^cmd_health() {/,/^}/ s@elif \[ "$caught" -ne "$total" \]; then@elif [ "$caught" -ne "$caught" ]; then@' "$1"
}

# `sdd health` goes back to certifying a catalogue that ran NOTHING. With the size comparison gone,
# `score: 0 caught, 0 known gap(s), of 0` satisfies everything left — no gap, and `caught == of` —
# so an empty `CATALOG=()` reaches `ok`, sets catalogue_green, WRITES THE STAMP, and opens gate_PR
# over a loop that ran zero times. A catalogue merely narrowed does the same, one entry at a time.
#
# The sabotage is a condition that is false for every score a catalogue can print, and NOT the
# deletion of the branch: what has to be measured is the comparison, not the presence of an `if`.
# Range-addressed to the body of cmd_health for the reason the mutant above gives.
# Caught by `mutation: a catalogue too small to have measured anything is refused` in
# check-health.sh, and by nothing else — every other world there reads a score whose size the
# fixture's own tests/check-mutation.sh backs.
mut_HEALTH_catalogue_floor_blind() {
  sed -i '/^cmd_health() {/,/^}/ s@if \[ "$total" -ne "$defined" \] || \[ "$defined" -lt "$MUTATION_CATALOGUE_FLOOR" \]; then@if [ "$total" -lt 0 ]; then@' "$1"
}

# `sdd health` stops asking the suite for the catalogue — and since the catalogue left TEST_CMD,
# health is the ONLY caller that asks. Nobody else runs it; there is no CI in this repo.
#
# The expensive part is how quietly it fails. health still prints `suite green`, still finds no
# `score:` line, and still says `health went blind to the mutation` — a sentence that reads as an
# accusation against check-mutation.sh for a defect living in this very line. An operator would go
# looking in the wrong file while the whole catalogue sat unrun.
#
# Caught by `surface: cmd_health asks the suite for the mutation catalogue` in check-health.sh,
# which reads the argv the stub suite RECORDED rather than the text of this call.
# ⚠️ `2>\&1` and not `2>&1`: an unescaped `&` in a sed REPLACEMENT means "the whole match", so the
# naive form expands to `2>tests/run-all.sh --with-mutation 2>&11` — still valid bash, so `bash -n`
# passes it and the harness accepts the mutant. It killed the assertion, but as garbage killing ten
# of them, not as this defect killing one. Red for the wrong reason is the one verdict this
# catalogue may never take: it certifies an assertion that was never the thing measuring.
# Re-anchored and ADDRESSED to the body of cmd_health by ADR 0021 §3: the flag now rides in
# `suite_flag`, empty in the skip, and the one call drops the variable — the catalogue lost in the
# path that is meant to run it. `skip: --full runs the catalogue …` reads the same empty argv.
mut_HEALTH_suite_without_mutation() {
  sed -i '/^cmd_health() {/,/^}/ s@tests/run-all.sh \${suite_flag:+"\$suite_flag"} 2>&1 )@tests/run-all.sh 2>\&1 )@' "$1"
}

# Provenance goes back to dying on a machine that has no plugins cache. `find` on a missing
# directory returns 1, pipefail carries it, and the assignment takes the runner down three ok
# lines in — no provenance, no ratchet, no verdict. Not a hypothetical machine: any box where the
# codereview plugin was never installed.
# `sdd health` goes blind to a TEST_CMD that only LISTS the suite. `tests/run-all.sh --list` exits
# 0 having executed nothing — correct for the mode, fatal as TEST_CMD: gate_EXEC, gate_QA and
# gate_REVIEW would each pass instantly, in every mission, against a run that never happened, and
# the log left behind is a dozen plausible step names. Health is where that gets said, because
# nothing else in the kit reads TEST_CMD as anything but a command to obey.
#
# The call to the shared predicate is blinded rather than deleted, and the if/elif keeps its arms:
# a mutant that removed the branch outright would also remove the `ok` line, and half the
# assertions in check-health.sh would go red for a missing sentence instead of for the blindness.
# (Re-anchored in 20260925-o-sensor-le-o-que-a-ancora-diz: the `case` this used to degrade became
# a call to test_cmd_lists_only, the one definition the preflight shares.)
#
# Range-addressed to the body of cmd_health, per the header of the entries above. Caught by
# `surface: --list prints steps only, and a TEST_CMD carrying it is refused` in check-health.sh —
# by its (b) half, whose two worlds differ in exactly this flag.
mut_HEALTH_testcmd_list_blind() {
  sed -i '/^cmd_health() {/,/^}/ s@if test_cmd_lists_only "\$kit_test_cmd"; then@if false; then@' "$1"
}

# Check 2b goes back to reading a config that does not parse as a missing key — issue 116. The
# parse verdict is skipped rather than deleted, so the value read below still runs and lands EMPTY,
# which is exactly the old "declares no TEST_CMD" about a file that declares it. Range-addressed to
# cmd_health. Caught by `a kit config that does not parse is reported as not parsing, never as a
# missing TEST_CMD` in check-health.sh.
mut_HEALTH_config_parse_blind() {
  sed -i '/^cmd_health() {/,/^}/ s@if \[ "\$kit_cfg_rc" -eq 2 \]; then@if false; then@' "$1"
}

mut_HEALTH_provenance_find_aborts() {
  sed -i 's@ | sort -V | tail -1 || true)"@ | sort -V | tail -1)"@' "$1"
}

# Issue #114: the grade table is read from the codereview the registry pins. One mutant stops
# reading the registry (the newest file in the cache wins again, and the PIN world reads a match);
# the other keeps the pin but lets a pinned path without its template pass in silence (the GONE
# world goes rc 0 — the quiet fallback that is the defect).
mut_HEALTH_provenance_reads_cache_newest() {
  sed -i '/^health_provenance() {/,/^}/ s@^  if \[ -f "$reg" \] && command -v jq >/dev/null 2>&1; then$@  if false; then@' "$1"
}
mut_HEALTH_provenance_pinned_miss_silent() {
  sed -i '/^health_provenance() {/,/^}/ s@^    \[ -n "$tpl" \] || health_bad "the installed codereview has no @    [ -n "$tpl" ] || : "the installed codereview has no @' "$1"
}

# The ratchet goes back to dying on a baseline with no live line. An empty baseline is not an
# error — it means nothing is known debt, so everything is new — but the bare form made it a
# silent crash after the provenance line, saying neither `kit healthy` nor how many checks failed.
mut_HEALTH_baseline_read_aborts() {
  sed -i '/^health_ratchet() {/,/^}/ s@ || true)"@)"@' "$1"
}

# The SAME silence one call frame up, and the reason this is a fifth entry and not part of the one
# above: the site is not a capture at all. As an `&&` chain the last statement returns the status
# of its first failing test, so a ratchet that FOUND something returns 1 — and `set -e` kills
# cmd_health on the call, one line before its own `N check(s) failed`. It eats the verdict on the
# path that WORKS, and every assertion that reads only `rc != 0` stays green through it, since
# cmd_health's own `return 1` would have produced the same rc.
#
# TWO substitutions and not one, because the `fi` has to go with the `if`: left behind it is a
# syntax error, the mutant dies of bash (rc 91) and the harness scores a point for a door that was
# never opened. Deleted rather than replaced with a `true` — a `true` at the end of the function
# would pin the return status to 0 and quietly UNDO the very defect this entry exists to restore.
mut_HEALTH_ratchet_eats_verdict() {
  sed -i '/^health_ratchet() {/,/^}/ {
      s@^  if \[ "$new_findings" -eq 0 \] && \[ "$stale" -eq 0 \]; then@  [ "$new_findings" -eq 0 ] \&\& [ "$stale" -eq 0 ] \&\&@
      /^  fi$/d
    }' "$1"
}

# `sdd retry` loses the checkout and goes back to committing wherever the human happens to stand.
# ONE definition, three call sites: `mut_RUN_branch_switch_dead` above sabotages the FIELD READ
# (mission_branch_declared), so it kills the function for every door at once and can never say which
# of them still calls it. This one leaves the function whole and removes the CALL — the shape a
# refactor arrives at honestly — so the score stops crediting cmd_run's coverage to cmd_retry.
#
# Range-addressed to cmd_retry: the line is byte-identical in cmd_run, and an unaddressed `d` would
# delete both, sabotaging the door this entry is not about.
mut_RETRY_branch_switch_dead() {
  sed -i '/^cmd_retry() {/,/^}/ { /^  ensure_mission_branch$/d }' "$1"
}

# An existing mission branch can have a different harness. Reading only the original checkout
# skips the destination's Codex admission even though the branch and approved plan are correct.
mut_RETRY_branch_config_stale() {
  sed -i '/^cmd_retry() {/,/^}/ s/^    config_reload$/    :/' "$1"
}

# The ghost UUID comes back (the bug fixed in `032c09c`): an in-loop retry runs with `--resume …
# --fork-session` and WITHOUT `--session-id`, so the `$sid` generated at the top of the call was
# never handed to claude — recording it leaves the retry row pointing at a session that identifies
# nothing, and neither reader can tie the retry back to the session it forked from.
#
# The DRY-RUN copy of the same assignment is left ALONE — it carries four leading spaces and this
# one two — so a mutant cannot break the projection and the ledger at once, and this entry is
# credited for the recorded id and nothing else.
mut_RUN_ghost_session_id() {
  sed -i 's|^  LAST_PHASE_SID="$session"$|  LAST_PHASE_SID="$sid"|' "$1"
}

# `sdd retry` stops measuring whether its session changed the disk. `mut_RUN_moved_never_true` above
# anchors on the FOUR-space copy inside cmd_run's loop; cmd_retry and cmd_kaizen carry their own at
# two spaces, and the retry's was uncovered — measured, not assumed: the RUN_ sabotage leaves
# "sdd retry that changed the disk records moved:true" green. Waste is defined as sessions that did
# NOT move the disk, so a retry stuck on `moved:false` files every redone phase as waste and feeds
# the judge a mission that never progressed.
#
# Range-addressed to cmd_retry: the two-space form is byte-identical in cmd_kaizen.
mut_RETRY_moved_never_true() {
  sed -i '/^cmd_retry() {/,/^}/ { s|^  \[ "$before" != "$after" \] && moved="true"$|  true| }' "$1"
}

# The THIRD copy of the same line, and the last one that had no mutation: `sdd kaizen` stops
# measuring whether the judge's session changed the disk. Same argument as the retry entry above,
# with one extra edge — the kaizen row is the ONLY session row a kit repo writes about itself, so a
# judge stuck on moved:false teaches the next verdict that its own loop never progresses.
#
# Range-addressed to cmd_kaizen: the two-space form is byte-identical in cmd_retry, and an
# unaddressed sed would sabotage both doors and credit this entry for the other's coverage.
mut_KAIZEN_moved_never_true() {
  sed -i '/^cmd_kaizen() {/,/^}/ { s|^  \[ "$before" != "$after" \] && moved="true"$|  true| }' "$1"
}

# Issue #78: the RETRY's twin. `moved2` is ledger-only in cmd_kaizen (it steers no branch), so a
# neutered assignment read the default `false` in every world the file had — the regime matched the
# default. The mirror world of check-kaizen.sh makes the retry the session that writes. Range-
# addressed for the same reason as above: the two-space line is cmd_kaizen's alone, but the
# four-space one in cmd_run is the same text.
mut_KAIZEN_moved2_never_true() {
  sed -i '/^cmd_kaizen() {/,/^}/ { s|^  \[ "$after" != "$after2" \] && moved2="true"$|  true| }' "$1"
}

# Issue #97: cmd_run's retry ROW. Its `moved2` steers the loop and is guarded there; the field the
# row carries had no world where it is true, so a literal `false` left run-all green. The ceiling
# world of check-autonomy.sh is the one where the retry commits.
mut_RUN_retry_row_moved_false() {
  sed -i '/^cmd_run() {/,/^}/ s|^    autonomy_session_row "$phase" "${attempts\[$phase\]}" "true" "$moved2" \\$|    autonomy_session_row "$phase" "${attempts[$phase]}" "true" "false" \\|' "$1"
}

# The post-pipeline nudge goes silent: missions pile up on a kit sha nobody judged and `sdd run`
# stops saying so, which is how the kaizen loop stalls without anybody noticing it stalled. Every
# OTHER assertion about the reminder asserts its ABSENCE (empty ledger, verdict already on disk), so
# the whole family stays green with the reminder deleted — a set of assertions that can only pass.
# The `dim` becomes a `:` carrying the same string, so the computation above it still runs and a
# reader still sees a line here.
mut_KAIZEN_reminder_dead() {
  sed -i 's|^  dim "  autonomy series: |  : "  autonomy series: |' "$1"
}

# The reminder goes back to believing every repo is the kit, so a target project is sent to
# `sdd kaizen` in the kit — a judge that reads a different set of numbers entirely. The human opens
# the kit, runs the command, and is told something about the kit's own missions that has nothing to
# do with the run that just finished. The pair of assertions it dies on is differential, so a
# mutant that forced the OTHER branch instead would be caught by the same fixture.
mut_KAIZEN_reminder_wrong_repo() {
  sed -i '/^kaizen_reminder()/,/^}/ s@if \[ -n "\$kit_id" \] && \[ "\$kit_id" = "\$here_id" \]; then@if true; then@' "$1"
}
# The reminder goes back to comparing TOPLEVELS, the spelling 188ca87 removed from the kaizen door
# and left here: a linked worktree of the kit has a toplevel of its own, so a run finished in one is
# told it stands in a target repo. Caught by the differential pair `reminder: a linked worktree of
# the kit answers with the kit sentence` / `and not with the target-repo sentence` in check-kaizen.sh.
mut_KAIZEN_reminder_per_worktree() {
  sed -i '/^kaizen_reminder()/,/^}/ s@kit_id="\$( REPO_ROOT="\$SDD_HOME" ledger_repo_root )"; here_id="\$( ledger_repo_root )"@kit_id="$( git -C "$SDD_HOME" rev-parse --show-toplevel )"; here_id="$REPO_ROOT"@' "$1"
}

# The pointer still appears, but without the kit backlog or the cost of acting on it.
mut_KAIZEN_reminder_backlog_unsaid() {
  sed -i '/^kaizen_reminder()/,/^}/ s@\${backlog}\${cost}@${cost}@' "$1"
}
mut_KAIZEN_reminder_cost_unsaid() {
  sed -i '/^kaizen_reminder()/,/^}/ s@\${backlog}\${cost}@${backlog}@' "$1"
}

# The checkout every target's `sdd run` executes is refused to the judge (#236, ADR 0017): one mutant
# per rule of the door, each caught by its `kaizen door: ` world in check-kaizen.sh. ADMITTED: the
# real run opens its session there again. SILENT: the projection stops saying what the real run
# would do. PREFIX: the trailing slash goes, and a sibling `<root>-kaizen` is taken for the checkout.
# NO_SDD: with no `sdd` on the PATH, the helper answers "this is it".
mut_KAIZEN_shared_checkout_admitted() {
  sed -i '/^cmd_kaizen() {/,/^}/ s@else die "\$shared_why"; fi@else :; fi@' "$1"
}
mut_KAIZEN_shared_checkout_projection_silent() {
  sed -i '/^cmd_kaizen() {/,/^}/ s@then warn "a real run here would refuse: \$shared_why"; else@then :; else@' "$1"
}
# The remedy creates a branch that tracks the base again. Caught by check-kaizen.sh.
mut_KAIZEN_remedy_tracks_the_base() {
  sed -i '/^cmd_kaizen() {/,/^}/ s@worktree add \$q_wt --no-track -b kaizen/@worktree add $q_wt -b kaizen/@' "$1"
}
mut_KAIZEN_shared_checkout_prefix() {
  sed -i '/^kit_checkout_targets_run() {/,/^}/ s@case "\$p" in "\$REPO_ROOT"/\*)@case "$p" in "$REPO_ROOT"*)@' "$1"
}
mut_KAIZEN_shared_checkout_unquoted() {          # the named command splits a root with a space
  sed -i '/^cmd_kaizen() {/,/^}/ s@q_root="\$(printf '"'"'%q'"'"' "\$REPO_ROOT")"@q_root="$REPO_ROOT"@' "$1"
}
mut_KAIZEN_shared_checkout_no_sdd() {
  sed -i '/^kit_checkout_targets_run() {/,/^}/ s@p="\$(command -v sdd 2>/dev/null)" || return 1@p="$(command -v sdd 2>/dev/null)" || return 0@' "$1"
}

# The kaizen door goes back to comparing TOPLEVELS (issue 121): a linked worktree of the kit has its
# own, and the kit's `sdd` run from one refuses as if it stood in a target. Caught by `kit-repo
# guard: a linked worktree of the kit answers like the main checkout` in check-kaizen.sh.
mut_KAIZEN_kit_door_per_worktree() {
  sed -i 's@^  \[ -n "\$kit_id" \] && \[ "\$kit_id" = "\$here_id" \] \\$@  [ "$kit_root" = "$REPO_ROOT" ] \\@' "$1"
}
# The door opens for anyone: run from a target project, kaizen judges the kit and gives birth to the
# plan in the wrong repo. The door had no mutant before issue 121. Caught by `sdd kaizen refuses to
# run outside the kit repo (rc 1)` in check-kaizen.sh.
mut_KAIZEN_kit_door_open() {
  sed -i 's@^  \[ -n "\$kit_id" \] && \[ "\$kit_id" = "\$here_id" \] \\$@  true \\@' "$1"
}

# `sdd kaizen` stops being idempotent: with the verdict already on disk the gate passes, the outcome
# is repeated — and then the command falls THROUGH and opens a session anyway. Re-running it to
# re-read a verdict is the ordinary human move, and it would quietly cost an opus session every
# time, on a judge with nothing new to judge.
#
# Range-addressed from the gate call: `return "$out_rc"` appears six times inside cmd_kaizen, so an
# unaddressed sed would collapse every bailout of the command into this one mutant and the entry
# would be credited for whichever of them the suite noticed first. The `return` is REPLACED by a `:`
# carrying the same expansion, never deleted: the branch stays syntactically whole and what dies is
# the early exit alone.
mut_KAIZEN_already_judged_spends() {
  sed -i '/^  gate_KAIZEN || gate_rc=\$?$/,+4 { s|^    return "$out_rc"$|    : "$out_rc"| }' "$1"
}

# The other half of the pair `mut_RUN_degraded_row_dropped` opens: the runner lowering its own bar
# still reaches the judge's ledger and disappears from the HUMAN's trail. `pipeline.log` is where a
# human reconstructs what a headless run did, and a REVIEW that ended in a draft PR would read there
# as a phase that simply stopped. The `continue` bug the pair closes skipped BOTH writers, so each
# needs its own sabotage or one of them is credited for the other's coverage.
mut_RUN_degraded_journal_dropped() {
  sed -i 's|^          pipeline_log_line "$(date -Iseconds)  DEGRADED  |          : "$(date -Iseconds)  DEGRADED  |' "$1"
}

# `cmd_autonomy`'s own `is_escalation` forgets `degraded`, so the human reader files a row the runner
# itself wrote under "unrecognized" while the judge goes on counting it — two instruments over ONE
# file reporting different escalation counts for the same period, with nothing on screen explaining
# the divergence. That is the exact failure the single-definition rule was written for, reappearing
# inside one of the definitions it created.
#
# Range-addressed to cmd_autonomy: kaizen_series holds a byte-identical definition, and three
# neighbours have to stay distinguishable from this one — `mut_RUN_escalations_no_axis` (the axis of
# the same table), `mut_RUN_degraded_label_blind` (kaizen_series' phase_label) and
# `mut_KAIZEN_series_escalations_dropped` below (kaizen_series' admission filter).
mut_AUTONOMY_is_escalation_blind() {
  sed -i '/^cmd_autonomy() {/,/^}/ { s|^    def is_escalation: .event == "blocked" or .event == "degraded";$|    def is_escalation: .event == "blocked";| }' "$1"
}

# The series stops ADMITTING escalations: `blocked` and `degraded` rows fall out of `$all`, so every
# event saying a mission stopped or the runner lowered its bar leaves the judge's numbers — and lands
# in the unrecognized bucket instead, a count that reads "the ledger is corrupt" about rows the
# runner wrote correctly.
#
# It sabotages the ADMISSION and not the definition, which is what keeps it apart from
# `mut_AUTONOMY_is_escalation_blind` above (the reader's predicate) and `mut_RUN_degraded_label_blind`
# (phase_label's use of this same program's predicate): each of the three stays caught with the other
# two intact, and each names a different consumer of the escalation pair.
# ⚠️ RE-ANCHORED on 2026-08-31, on the OPERAND and no longer on the whole line. The old spelling
# pinned `and (.event == "session" or is_escalation)))) as $all` end to end, so the day the
# admission learned a third event (`gate_pass`) it stopped matching — a silent no-op that the
# catalogue's own rc-90 `cmp -s` guard reports as CATALOGUE-BROKEN, but only after a full round.
# Same class, same mission, same fix as `mut_AUTONOMY_progress_ignored` two increments earlier:
# anchor on the smallest fragment that still names the sabotage.
mut_KAIZEN_series_escalations_dropped() {
  sed -i 's|"session" or is_escalation or is_gate_pass|"session" or is_gate_pass|' "$1"
}

# The blocked line goes back to counting LAPS OF THE LOOP and calling them sessions. `attempts`
# rises on the lap that escalates — which opens no session at all — and on every later lap the
# REVIEW->PR->REVIEW degradation takes, so the last line a human reads when a run ends said
# `3 sessions` over a ledger holding one REVIEW session.
#
# It restores the historical defect exactly, rather than emptying the counter: a mutant that merely
# stopped feeding `sessions` would print `0` and be caught by arithmetic, where this one prints a
# plausible number that is simply about something else — the shape the assertion has to survive.
# The phase ceiling counts LAPS again — the historical defect, restored line for line. `attempts`
# rises once per lap, before the first run_phase of that lap, and the retry inside the lap opens a
# second session without touching it, so a budget of N buys up to 2N sessions: QA's
# `QA_MAX_ITER * 3` = 9 is a ceiling of 18, and nothing anywhere says so. Measured on
# 20260825-frete-cif-fob — 9 laps, 3 of them buying a retry, 12 sessions, US$ 11.27.
#
# NOT the same line as mut_RUN_blocked_counts_laps below, and the pair is the point: that one
# restores the confusion in the HEADLINE, where it misreports a number; this one restores it in the
# DECISION, where it buys sessions. Caught by the alternating-stub block in check-autonomy.sh,
# whose fixture spends 8 sessions instead of 4 under it — and whose witness assertion stays green,
# which is what says the fixture really was in the regime that tells the two units apart.
mut_RUN_qa_ceiling_counts_laps() {
  sed -i 's@\[ "${sessions\[$phase\]:-0}" -ge "$budget" \] \&\& over_ceiling=1@[ "${attempts[$phase]}" -gt "$budget" ] \&\& over_ceiling=1@' "$1"
}

mut_RUN_blocked_counts_laps() {
  sed -i 's@${sessions\[$phase\]:-0} session(s) without satisfying@${attempts[$phase]} session(s) without satisfying@' "$1"
}

# The sentence that makes the blocked headline true goes back to the OTHER channel. `bad` writes to
# stderr and `dim` to stdout, so on `dim` the escalation arrived in halves: `2>/dev/null` kept the
# explanation and lost `BLOCKED in REVIEW`, `>file` kept `0 session(s)` and lost the sentence saying
# why that zero is correct. It restores the historical defect exactly — the line is still PRINTED,
# and still says the same words, which is what makes it invisible to every assertion in the suite
# that merges the two channels with `2>&1`. Only the stderr-alone pair in check-gates.sh dies here.
mut_RUN_ceiling_note_other_channel() {
  sed -i 's@\[ -n "$ceiling_note" \] && bad "  $ceiling_note"@[ -n "$ceiling_note" ] \&\& dim "  $ceiling_note"@' "$1"
}

# The exclusion accounting goes back to one blank line between every two of its lines: a paragraph
# about where the rows went, printed as unrelated asides. Anchored on the `join` of the array that
# collects them — the token that only exists because the strings are ONE output now.
#
# The leading newline is left ALONE and only the separator doubles, so the blank that divides the
# block from the table survives: the mutant reproduces the defect and nothing else, and an
# assertion that passed on "there is a blank line somewhere" would not notice it.
#
# ⚠️ The anchor lost its leading `]` when the paragraph was split into in-scope and out-of-scope
# halves: the array now ends in a parenthesised expression, not a bracket. That change reported
# itself as `did not apply` — the rc-90 arm of run_mutant, which is why a rotted anchor is
# CATALOGUE-BROKEN here and not a silent point.
mut_AUTONOMY_exclusions_split() {
  sed -i 's@| select(length > 0) | "\\n" + join("\\n"))@| select(length > 0) | "\\n" + join("\\n\\n"))@' "$1"
}

# The one voice of the guard floor a human reads out loud writes its own copy of the number again,
# under the comment that swears it does not. Nothing breaks and no count moves — the sentence goes
# on being true until the floor changes, and then it is the only reader still saying the old value.
#
# The `$floor` in the anchor is what keeps it honest: it is the interpolation itself, so the mutant
# cannot apply to a runner that never derived the number, and `cmp` reports "did not apply" instead
# of scoring a point for sabotaging prose.
mut_KAIZEN_axis_note_own_floor() {
  sed -i 's@The floor of $floor missions per kit version@The floor of 3 missions per kit version@' "$1"
}

# The exclusion paragraph loses the blank line that divides it from the TABLE and is printed glued
# to the last version row — the opposite over-correction to `mut_AUTONOMY_exclusions_split` above,
# and the one a hand fixing that defect reaches for first (delete every newline and the blanks
# between the lines go away too).
#
# It exists because that half of the claim has no other catcher: the split mutant leaves the
# leading newline alone, and D5 next door counts CONSECUTIVE blanks, so an accounting welded onto
# the table satisfies it. Without this entry the "one blank above" term would be a rule with no
# probe — decoration, by this repo's own rubric.
# ⚠️ Same re-anchoring as its twin above, and for the same reason.
mut_AUTONOMY_exclusions_glued() {
  sed -i 's@| select(length > 0) | "\\n" + join("\\n"))@| select(length > 0) | join("\\n"))@' "$1"
}

# The series stops PUBLISHING the floor, so `.guard.floor` reads null and the sentence the human
# hears has nothing left to quote. It is the other half of `mut_KAIZEN_axis_note_own_floor`: that
# one puts a second copy of the number back, this one removes the first — either way the floor stops
# having exactly one owner with exactly one voice.
#
# Caught twice on purpose, and that is not a duplicate point: check-kaizen.sh compares the guard KEY
# SETS of the two producers (the jq program and the empty-ledger printf), so this mutation also
# proves the empty series never silently drifts out of step with the real one.
mut_KAIZEN_guard_floor_unpublished() {
  sed -i '/^               floor: guard_floor,$/d' "$1"
}

# The kit-integrity guard goes blind: the comparison that decides whether the kit moved is replaced
# by a term that is true for every possible pair, so the guard returns before it can say anything.
# NOT the deletion of the `warn` and NOT the deletion of the branch — what has to be measured is
# the COMPARISON, and a mutant that removed the message would still leave a guard that decided.
#
# Caught by the three regimes in check-autonomy.sh that make a session write into a fake kit: the
# incident, the inline retry and `sdd retry`. It survives the two control regimes on purpose —
# a guard that has gone quiet is invisible to any world where nothing should have been said.
mut_RUN_kit_touched_blind() {
  sed -i '/^kit_guard_check() {/,/^}/ s@\[ "$kit_after" = "$KIT_GUARD_BEFORE" \] && \[ "$unreadable" = 0 \] && return 0@[ true ] \&\& [ "$unreadable" = 0 ] \&\& return 0@' "$1"
}

# The guard stops excluding the kit's OWN missions and starts warning on every phase of every kit
# mission. It is the opposite defect to the one above and it is not a smaller one: a warning that
# fires on runs where it is meaningless teaches its only reader to scroll past it, and the run it
# finally matters on goes by unread. That is the failure this kit has already paid for once, in the
# `crying wolf` note the base-branch warning in check-gates.sh carries.
#
# The comparison is redirected rather than deleted, so the mutant leaves a guard that still decides
# something — just never the thing it was written to decide.
mut_RUN_kit_guard_cries_wolf() {
  sed -i 's@\[ "$kit_root" = "$REPO_ROOT" \] && return 0@[ "$kit_root" = "/nowhere" ] \&\& return 0@' "$1"
}

# `sdd close` goes back to believing the session's exit code — the historical defect, restored
# verbatim rather than approximated. The session that closed the issue exits 0 and so does the one
# that merely ASKED whether to close it, so this mutant is not "a check removed": it is the verdict
# replaced by a term that cannot tell the two branches apart, which is what it looked like on
# 2026-08-25 when `ok SQ-108 closed` printed over an issue in "Em andamento".
#
# The post-session query still RUNS — only its answer is dropped. A mutant that deleted the call
# would also be caught, and by the wrong thing: the acli-call count of the already-Done regime.
#
# Caught by `close: a session that exits 0 having only ASKED …` in check-gates.sh, and by the
# artifact-wins regime from the other side: with the rc back in charge, the (rc≠0, Done) world
# stops being a close.
mut_RUN_close_believes_rc() {
  sed -i 's@^  local verified="$CLOSE_VERIFIED"$@  local verified=false; if [ "$rc" -eq 0 ]; then verified=true; fi@' "$1"
}

# The pre-check stops being able to refuse. The reachability verdict is still COMPUTED and still
# journalled — only the branch that acts on it is neutered — so what dies is precisely the property
# the pre-check exists for: a paid session opened over a JIRA this command could never have read.
#
# Caught by `close: an acli answering prose is refused BEFORE the session …`, on the
# `session-spent` term of both exit codes. The regimes that read the verdict AFTER the session stay
# green, which is the point: they never measured where the question was asked.
mut_RUN_close_precheck_blind() {
  sed -i 's@\[ "$CLOSE_REACHABLE" = true \] || die@[ true ] || die@' "$1"
}

# An issue that is already Done goes back to costing a session to discover. The query still runs and
# still answers; the short-circuit is what goes. This is the cheapest defect in the family and the
# easiest to reintroduce by tidying, because nothing about the OUTCOME changes — the command still
# ends up printing that the issue is closed. Only the bill moves.
#
# Caught by `close: an issue already Done is confirmed without spending a session at all`, on both
# `session-spent` and `acli-calls`: with the branch dead the query runs a second time after the
# session, and one call becomes two.
mut_RUN_close_already_done_spends() {
  sed -i 's@^  if \[ "$CLOSE_VERIFIED" = true \]; then$@  if false; then@' "$1"
}

# "I asked and JIRA said no" and "I could not ask" collapse back into one sentence. Both still fall
# closed — the rc does not move — so a suite that only read exit codes would score this as caught
# while the human sent to read a session log for an acli that died learns nothing.
#
# Caught by `close: acli that dies after the session is UNVERIFIED, not 'the session only asked'`,
# and specifically by its `still-open:0` term, which is the half that makes the regime distinguish
# two branches instead of asserting that one of them exists.
mut_RUN_close_unverified_conflated() {
  sed -i 's@^  if \[ "$CLOSE_REACHABLE" != true \]; then$@  if false; then@' "$1"
}

# `sdd close` loses its kit guard. It is the one session-opening door that is not a phase, so no
# call site of cmd_run or cmd_retry covers it — deleting this line leaves every other kit-guard
# regime green.
#
# The CHECK and not the arm: an arm left behind with no check is the same silence, and this way the
# mutant also proves the check is what reports rather than the arm being decorative.
mut_RUN_close_unguarded() {   # range-addressed since the close door reads $phase like every other
  sed -i '/^cmd_close() {/,/^}/ { /^  kit_guard_check "\$phase"$/d; }' "$1"
}

# The projection arms the kit guard again — the shape the first round of this work shipped and
# defended in a comment. Nothing about the guard's decision changes; what returns is
# `autonomy_kit_stamp` being reached during a dry run, and with it that function's warning about
# ledger rows a projection never writes.
#
# Caught by `kit-guard: the projection arms nothing …` in check-autonomy.sh, on its `dry-warn`
# term. The `real-warn` half of that same assertion stays green, which is what stops the mutant from
# being killable by simply deleting the warning.
mut_RUN_kit_guard_arms_projection() {
  sed -i '/^  if \[ "$DRY_RUN" = "1" \]; then KIT_GUARD_BEFORE=""; return 0; fi$/d' "$1"
}

# #233 back: the guard compares the stamp alone, and `<sha>|true` -> `<sha>|true` is equal — a kit
# already dirty when the phase opened is edited again in silence. The tree term is neutralised, the
# stamp term left whole, so what dies is the half #233 added. Caught by `kit-guard: a kit already
# dirty and edited again stops the line …` in check-autonomy.sh (its edit half goes silent).
mut_RUN_kit_guard_tree_blind() {
  sed -i '/^kit_guard_check() {/,/^}/ s|^  \[ "$tree_after" = "$KIT_GUARD_TREE_BEFORE" \] \&\& |  [ true ] \&\& |' "$1"
}
# The tree keeps the porcelain and drops the content: a NEW dirty path is still seen, the SAME path
# edited again gives the identical ` M TODO.md` line and is not. Caught by the same assertion, whose
# session edits the file that was already dirty.
mut_RUN_kit_guard_tree_no_content() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|print substr($0, 1, 3) enc(p) "\\t" ((p in h) ? h\[p\] : "-")|print substr($0, 1, 3) enc(p) "\\t-"|' "$1"
}
# The arm forgets the tree it sampled: the human's own dirt, there before the phase, reads as the
# session's and every phase over a dirty kit stops. Caught by the benign half of the same assertion
# (`kind:no-progress` becomes `kind:kit-touched`).
mut_RUN_kit_guard_tree_unarmed() {
  sed -i '/^kit_guard_arm() {/,/^}/ s|^  KIT_GUARD_TREE_BEFORE="$KIT_GUARD_TREE"$|  KIT_GUARD_TREE_BEFORE=""|' "$1"
}
# The reason stops saying what moved: back to the two stamps alone, and the human goes looking in the
# kit (#233, sales_quote). Caught by `kit-guard: the BLOCKED line names the commit the kit gained …`
# and the `named` term of the already-dirty assertion.
mut_RUN_kit_touched_says_nothing_changed() {
  sed -i '/^kit_guard_check() {/,/^}/ { /^    KIT_TOUCHED_WHY="${KIT_TOUCHED_WHY:+/d; }' "$1"
}
# The three rules of kit_guard_changes that only the reason shows (final review of
# 20261006-lote-5-o-que-o-lote-4-deixou, findings 6 and 8): a path dirty before the phase and clean
# after drops out of the clause; it comes back in awk's hash order; the key stops at the FIRST tab
# and `notes<TAB>draft.md` reads as `notes`. The stop survives all three — the trees still differ —
# so each is caught by the `named` term of `kit-guard: a kit path dirty before the phase and clean
# after is named whole, in git's order` in check-autonomy.sh, never by its rc or kind.
mut_RUN_kit_guard_no_longer_dirty_silent() {
  sed -i '/^kit_guard_changes() {/,/^}/ s|for (i = 1; i <= m; i++) if (!(ord\[i\] in seen)) { out = out sep ord\[i\] " (no longer dirty)"; sep = ", " }||' "$1"
}
mut_RUN_kit_guard_no_longer_dirty_hash_order() {
  sed -i '/^kit_guard_changes() {/,/^}/ s|for (i = 1; i <= m; i++) if (!(ord\[i\] in seen)) { out = out sep ord\[i\] |for (p in was) if (!(p in seen)) { out = out sep p |' "$1"
}
mut_RUN_kit_guard_key_first_tab() {
  sed -i '/^kit_guard_changes() {/,/^}/ s#match(l, /\\t\[^\\t\]\*\$/) ? RSTART : length(l) + 1#index(l, "\\t")#' "$1"
}
# The executable bit of an already-dirty path (Codex review of PR #237): the tree drops it again,
# and a phase that flips the bit alone compares equal — silent. Caught by `kit-guard: a kit path
# already dirty whose executable bit alone changes stops the line …` (its kind and named terms).
mut_RUN_kit_guard_tree_no_mode() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|((p in h) ? h\[p\] : "-") ((p in ex) ? "+x" : "")|((p in h) ? h[p] : "-")|' "$1"
}
# The stop survives, the reason says `(content changed)` about a file whose content did not change.
# Caught by the `named` term of the same assertion.
mut_RUN_kit_guard_mode_reads_as_content() {
  sed -i '/^kit_guard_changes() {/,/^}/ s|(md5(was\[p\]) != md5($0) ? " (content changed)" : (wt(was\[p\]) != wt($0) ? " (mode changed)" : " (index changed)"))|" (content changed)"|' "$1"
}
# The INDEX entry of an already-dirty path (4th Codex review of PR #237). DROPPED, the tree is the
# worktree alone again and a session that replaces only the staged blob of an `MM` path compares
# equal — silent; caught by `kit-guard: a session that replaces only the staged blob …`. The MODE
# dropped from the entry keeps the blob and loses the other half of what git stores there; caught by
# `kit-guard: a session that flips only the staged mode …`. Both in check-autonomy.sh, by their kind
# and named terms.
mut_RUN_kit_guard_tree_no_index() {
  sed -i '/^kit_guard_tree() {/,/^}/ s| ((p in ix) ? "@" ix\[p\] : "")||' "$1"
}
mut_RUN_kit_guard_index_no_mode() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|e = f\[1\] ":" f\[2\]|e = f[2]|' "$1"
}
# The stop survives and the reason names the wrong place: a staged change read as the executable bit
# (`(mode changed)`), or — the worktree digest keeping the index entry — as the file's content.
# Caught by the `named` term of the same two assertions.
mut_RUN_kit_guard_index_reads_as_mode() {
  sed -i '/^kit_guard_changes() {/,/^}/ s|(wt(was\[p\]) != wt($0) ? " (mode changed)" : " (index changed)")|" (mode changed)"|' "$1"
}
mut_RUN_kit_guard_index_reads_as_content() {
  sed -i '/^kit_guard_changes() {/,/^}/ s|function wt(l,  d) { d = substr(l, cut(l) + 1); sub(/@\.\*\$/, "", d); return d }|function wt(l,  d) { d = substr(l, cut(l) + 1); return d }|' "$1"
}
# A dirty kit name that begins with `-` (5th Codex review of PR #237): without the `--`, md5sum reads
# it as an option and refuses the whole batch, every dirty path reads `-`, and an edit goes unseen.
# Caught by `kit-guard: a kit path whose name begins with a dash …` in check-autonomy.sh.
mut_RUN_kit_guard_md5_options() {
  sed -i '/^kit_guard_tree() {/,/^}/ s/| xargs -0 -r md5sum -- 2>\/dev\/null )"/| xargs -0 -r md5sum 2>\/dev\/null )"/' "$1"
}
# An ESCAPED md5sum record (6th Codex review of PR #237), its two rules: the name KEPT escaped
# (`back\\slash.md` never meets the status line's `back\slash.md`), and the leading `\` KEPT (the
# digest and the name both shift one byte). Either way the file reads `-` and an edit goes unseen.
# Caught by `kit-guard: a kit path with a backslash in its name …` in check-autonomy.sh.
mut_RUN_kit_guard_md5_escape_kept() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|h\[esc ? unesc(substr(r, 35)) : substr(r, 35)\]|h[substr(r, 35)]|' "$1"
}
mut_RUN_kit_guard_md5_escape_prefix() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|if (esc) r = substr(r, 2)|if (0) r = substr(r, 2)|' "$1"
}
# A name holding a newline is ONE path (#240): the status reaches the kit guard NUL-terminated and
# every name is published encoded the way md5sum escapes one, once, on the printed line. UNENCODED:
# enc() hands the name back as is — the newline splits the tree line in two. Z_NEWLINE: the `-z` mode of hat_status_lines prints `\n` again, and the NUL-reading array
# gets one garbled entry. Both caught by `kit-guard: a dirty name holding a newline is one path …`
# (2l); unencoded, the backslash regime (2j) reads its name undoubled too.
mut_RUN_kit_guard_name_unencoded() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|    function enc(s,  o, i, c) { o = ""|    function enc(s,  o, i, c) { return s; o = ""|' "$1"
}
mut_RUN_hat_status_z_newline() {
  sed -i '/^hat_status_lines() {/,/^}/ s|if \[ "\$z" = 1 \]; then printf|if false; then printf|' "$1"
}
# A symlink in the kit tree (3rd Codex review of PR #237): UNHASHED, it reads `-` before and after
# whatever the session points it at; FOLLOWED, its digest is the file behind it again, and a link
# retargeted to an identical file compares equal. Both silent; both caught by `kit-guard: an
# already-dirty symlink retargeted to an identical file stops the line …` in check-autonomy.sh.
mut_RUN_kit_guard_link_unhashed() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|if \[ -L "\$SDD_HOME/\$path" \]; then|if false; then|' "$1"
}
mut_RUN_kit_guard_link_followed() {
  sed -i '/^kit_guard_tree() {/,/^}/ s|$(readlink -- "\$SDD_HOME/\$path" \| md5sum|$(cat -- "\$SDD_HOME/\$path" \| md5sum|' "$1"
}

# ---------------------------------------------------------------------------
# ADR 0014 — the behaviour version the ledger row carries.
# ---------------------------------------------------------------------------
# kit_rev goes back to being the raw HEAD: the log loses its pathspec, so a commit of TODO.md alone
# moves the judge's axis again — the exact shape that split window 2 (6323c6f). Caught by
# `kit_rev: a kit commit outside the behaviour paths moves kit_sha and leaves kit_rev …` in
# check-autonomy.sh; the "inside" world stays green, which is why there are two.
mut_RUN_kit_rev_is_head() {
  sed -i '/^autonomy_kit_stamp() {/,/^}/ s|--format=%H HEAD -- "${KIT_BEHAVIOR_PATHS\[@\]}"|--format=%H HEAD|' "$1"
}

# kit_rev_dirty goes back to reading the whole tree: an unregistered finding in TODO.md would push
# every row of a mission off the judge's axis. Caught by `kit_rev: dirt outside the behaviour paths
# dirties kit_dirty and not kit_rev_dirty`.
mut_RUN_kit_rev_dirty_whole_tree() {
  sed -i '/^autonomy_kit_stamp() {/,/^}/ s|status --porcelain -- "${KIT_BEHAVIOR_PATHS\[@\]}"|status --porcelain|' "$1"
}

# The kit guard starts comparing the behaviour version instead of the raw pair — the narrowing the
# grill refused (decision 5): the incident the guard exists for (2d28d13) was a commit of TODO.md,
# which does not move kit_rev. Caught by regime 1 of the kit-guard block in check-autonomy.sh, which
# goes silent.
mut_RUN_kit_guard_reads_rev() {
  sed -i -e '/^kit_guard_arm() {/,/^}/ s|"$AUTONOMY_KIT_STAMP"|"$AUTONOMY_KIT_REV"|' \
    -e '/^kit_guard_check() {/,/^}/ s|"$AUTONOMY_KIT_STAMP"|"$AUTONOMY_KIT_REV"|' "$1"
}

# The judge stops applying the behaviour version and groups by the raw HEAD again: a commit that
# only registers a finding splits the window, as it did to window 2 (6323c6f). Caught by
# `kit-version: three missions straddling a commit outside the behaviour paths are one slice` and
# `kit-version: the slice names the raw shas it covers` in check-kaizen.sh.
mut_KAIZEN_kit_version_ignored() {
  sed -i '/^kaizen_series() {/,/^}/ s@| historic_steps | kit_version_rows) as $raw@| historic_steps) as $raw@' "$1"
}

# The human window stops applying it while the judge keeps it: the two readers group one file two
# ways. Caught by `kit-version: the human table reads the same versions as the judge`.
mut_AUTONOMY_kit_version_ignored() {
  sed -i '/^cmd_autonomy() {/,/^}/ s@^    | kit_version_rows$@    | .@' "$1"
}

# The shared definition keeps the raw kit_dirty: an unregistered TODO.md line pushes a row off the
# axis although no behaviour path was dirty. Caught by `kit-version: dirt outside the behaviour paths
# keeps a row comparable, dirt inside excludes it`.
mut_KAIZEN_kit_rev_dirty_ignored() {
  sed -i '/^ledger_kit_version_defs() {/,/^}/ s@, kit_dirty: .kit_rev_dirty}@}@' "$1"
}


# The fail-safe flips to fail-open: a row with kit_rev but kit_rev_dirty null is read as CLEAN and
# stays on the axis. Caught by `kit-rev-dirty: a row with kit_rev but no kit_rev_dirty falls off the
# axis` in check-kaizen.sh.
mut_KAIZEN_kit_rev_dirty_failopen() {
  sed -i '/^ledger_kit_version_defs() {/,/^}/ s@kit_dirty: .kit_rev_dirty}@kit_dirty: (.kit_rev_dirty // false)}@' "$1"
}
# ---------------------------------------------------------------------------
# 20260828-instrumento-honesto — what a session DID, one definition in two readers.
# ---------------------------------------------------------------------------
# The shared definition falls back to the OLD yardstick under the new names: `moved` alone decides,
# and a session that wrote and failed its gate reads `advanced`. Both readers inherit it, so the
# parity assertion stays green — which is exactly why check-autonomy.sh also pins the histogram of
# a known fixture: `churned` has to come out 2 there, and this reads 0.
#
# ⚠️ RE-ANCHORED on 2026-08-29 (20260829-o-incremento-que-andou, I2), when the definition grew its
# progress arm. The old anchor still described a line that no longer exists, so the mutant would
# have applied nothing and the harness would have refused it with rc 90 — a no-op that reads as a
# catalogue failure, not as a silent gap. Same sabotage, new spelling of the same line.
# ⚠️ RE-ANCHORED on 2026-08-31, and the shape is the point: `def outcome: .*end;` rather than the
# definition written out arm by arm. The old spelling quoted the whole two-arm body, so the round
# arm added for REVIEW one increment earlier made it a silent no-op — and a mutation that no longer
# mutates scores nothing while reading exactly like a mutation that does. `.*` is safe here because
# the definition is emitted by a printf of its own and carries exactly one `end;`; the greedy match
# therefore cannot run past it into a neighbour.
mut_AUTONOMY_outcome_reads_moved_only() {
  sed -i 's@def outcome: .*end;@def outcome: if .moved == true then "advanced" else "idle" end;@' "$1"
}

# The series grows a LOCAL copy of the yardstick on the OLD rule — the "same spelling in both
# programs" that CLAUDE.md measures as not-parity. Each reader is then internally consistent and
# only the comparison between the two goes red (5.7), plus the exact histogram of the series
# fixture (5.9).
#
# It SHADOWS rather than replaces: the splice stays and the local copy is appended after it, so a
# later `def outcome:` wins for every use below (jq keeps the last definition). The first spelling
# deleted the splice outright and carried its own copy of everything it had to keep alive —
# outcome_tally then, historic_progress from 2026-08-29 — and that is a mutant that re-arms itself
# as a compile-error mutant every time ledger_outcome_defs grows a def. Measured: with
# historic_progress added and the copy left alone, `kaizen --series` stopped compiling and this
# mutant killed ten assertions across two files by CRASHING, not by the divergence it exists to
# reproduce — the exact accident the outcome_tally sentence had already warned about once. Shadowing
# reproduces the same divergence and cannot go stale. Held in a variable so the single quotes it
# needs can sit inside a double-quoted sed script.
mut_KAIZEN_outcome_inlined_old() {
  local copy="\"\$(ledger_outcome_defs)\"'def outcome: if .moved == true then \"advanced\" else \"idle\" end; def outcome_tally: map(outcome) | reduce .[] as \$o ({advanced: 0, churned: 0, idle: 0}; .[\$o] += 1);'"
  sed -i "/^kaizen_series() {/,/^}/ { s@\"\\\$(ledger_outcome_defs)\"@${copy}@ }" "$1"
}

# waste goes back to counting idle alone — the old approximation under the new name, and the
# window prints 16% on a fixture whose churn is a third of its sessions.
mut_AUTONOMY_waste_idle_only() {
  sed -i 's@((\$t\.churned + \$t\.idle) \* 100 / \$n)@($t.idle * 100 / $n)@' "$1"
}

# The rubric loses the churn clause: a phase of seven sessions and five refusals that ended up
# passing reads `ok` to the judge again. Caught by the m6 group of the series fixture and by the
# labels literal beside it.
#
# ⚠️ RE-ANCHORED on 2026-08-29 (20260829-o-incremento-que-andou, I4), when the clause stopped
# reading `.gate` and started reading `outcome`. The old anchor described a line that no longer
# exists: the mutant would have applied nothing and the harness would have refused it with rc 90.
# Same sabotage — the phase keeps only the auto-retry arm and every churned session stops counting
# — under the new spelling of the same clause.
mut_KAIZEN_churn_reads_ok() {
  sed -i 's@(.auto_retry == true or outcome != "advanced")@(.auto_retry == true)@' "$1"
}

# `unique` leaves `launches`: three rows of one run read as three launches, and the intervention
# count the D12 metric reads becomes a session count with a new name.
mut_AUTONOMY_launches_counts_rows() {
  sed -i 's@def launches: map(.run_id) | unique | length;@def launches: map(.run_id) | length;@' "$1"
}

# `reopened` advances its high-water mark on ANY session, passed or not — "the phase index went
# down", the definition the spec refused: frete-cif-fob (EXEC after a REFUSED QA, three times)
# would read 3 where the truth is 0. Caught by the fail twin of the reopen pair.
mut_AUTONOMY_reopened_ignores_gate() {
  sed -i 's@(if \$i != null and (\$r.gate == "pass" or (\$r | is_gate_pass)) then .maxpass@(if $i != null then .maxpass@' "$1"
}

# `reopened` goes blind to the RECORDED CLOSURE again: only a pass that bought a session counts, so
# the same pipeline history answers 0 or 1 depending on whether the phase cost money — the defect
# `20260831-a-rodada-que-andou` measured and this mission closed. Caught by `reopened reads the same
# history whether the closure was free or paid, and counts BOTH` in check-autonomy.sh, which reads
# `free:0 paid:2` under this mutant where it demands `free:2 paid:2`; the paid half is deliberately
# blind to it and is what proves the free half is not measuring an empty file.
mut_AUTONOMY_reopened_closure_blind() {
  sed -i 's@(\$r.gate == "pass" or (\$r | is_gate_pass))@$r.gate == "pass"@' "$1"
}

# launches and reopened drawn over the COMPARABLE sessions of the mission instead of every local
# one. Measured on SQ-111 itself: its three run_ids all appear in comparable rows, so there the
# mutant reads `3 launch(es) · 0 reopened` where the truth is `3 · 1` — launches survives,
# reopened does not, because the post-PR QA row that motivated `reopened` is the one row
# `comparable` refuses. The `2 → 1` numbers belong to the population FIXTURE instead, whose
# second launch is the dirty row itself: caught by the population pair, whose comparable
# population is exactly the clean rows — launches 2 → 1 and reopened 1 → 0.
mut_AUTONOMY_reopened_comparable_only() {
  sed -i 's@| (\.\[0\] | mission_key | history_of) as \$every$@| . as $every@' "$1"
}

# I4, DOOR 1 of 2. `sdd close` goes back to spending a paid session and writing nothing to the
# ledger — the state `docs/pipeline.md` has promised against since the file existed, and the reason
# every close in the kit history was invisible to the judge that counts `launches`. Removing the
# CALL and not the constructor is deliberate: the defect this increment closes IS an absent call
# site, and emptying `autonomy_close_row` would let a future writer delete the call while the
# mutant still died on the body. Caught by the four `close ...` assertions of check-autonomy.sh —
# measured under the sabotage, not counted by hand: `close writes one row naming the issue, the
# session it spent and its own invocation` (reads `rows:0` where it demands `rows:1`), `close
# writes a row that is not a session row wearing a CLOSE label`, `close row carries cost_usd, and
# the turns, cache and harness beside it`, and `close writes its row even when the hat guard fires,
# and still stops the line`.
mut_RUN_close_writes_no_row() {
  # Anchored on the CALL and never on its argument list: the r1 of the 2026-09-11 judge mission
  # gave the row four more arguments (the money), the old anchor spelled all four of the original
  # ones, and the mutant went CATALOGUE-BROKEN — an anchor that rots is a mutant that stops
  # measuring while the score still says 300. `.*` over the arguments so the next one costs nothing.
  sed -i 's@^  autonomy_close_row .*$@  :@' "$1"
}

# R6 of the 2026-09-11 judge mission, and the regression it exists to keep buried: `cmd_close` sends
# the session's stderr back INTO the `.jsonl` it then parses. `jq` aborts on the first non-JSON line
# rather than skipping it, so one ordinary notice ahead of the stream empties `stream_summary` and
# `hat_init_facts` both, the `2>/dev/null || echo ""` guards swallow the rc, and cost, turns, cache
# and harness go back to `null` — r1 finding #7 undone with a green sensor on top of it. It is a
# fail-open, which is why the mutant is narrow: it changes the redirection and nothing else, and the
# assertion that must die is the only one in the file whose stub writes to stderr. Measured under
# the sabotage rather than counted by hand: `close keeps stderr out of the stream it parses, so a
# noisy session still carries its money` reads `armed:false pure:false null null` where it demands
# `armed:true pure:true 0.0362104 2.1.260` — and it is the ONLY assertion of the whole suite that
# moves, which is the point: every clean-stub world stays green, exactly as it did before the fix.
mut_RUN_close_stderr_into_stream() {
  sed -i 's@) > "\$streamfile" 2>"\$errfile" || rc=\$?@) > "$streamfile" 2>\&1 || rc=$?@' "$1"
}

# I4, DOOR 2 of 2, and a DIFFERENT door of the same promise: `sdd retry` goes back to returning 3
# in silence — the human relaunched the phase, the gate stayed red, the line stopped, and neither
# the journal nor the ledger said so. The pair is one mutant per door, the shape CLAUDE.md spells
# out, and neither kills the other: this sed touches cmd_retry only, and the close mutant above
# leaves every escalation site alone. Caught by `sdd retry that leaves the gate red escalates: a
# ledger row and a journal line` in check-autonomy.sh, which reads `kind: journal:+0` under this
# mutant where it demands `kind:retry-gate-red journal:+1`.
# r3 finding #1, and the mutant is the whole point of the fix: sabotage ONE of the two readers and
# demand that the assertion whose title says "both readers" goes red. `def is_close` is written
# twice in bin/sdd — cmd_autonomy first (the human reader), kaizen_series second (the judge) — and
# the perl below slurps the file and substitutes WITHOUT /g, so only the first, the human's, moves.
# Before the fix this mutant scored nothing: the human reader ran from a repo the close row was not
# born in, `ledger_row_is_local` discarded it as `other_repo`, and the command never reached the arm
# that could print `unrecognized`. Caught by `both readers admit the close row instead of filing it
# as unrecognized` in check-autonomy.sh, alongside the two neighbours that already measured the
# human reader — three FAILs, and the middle one is the one this mutant exists for.
mut_RUN_close_admission_human_reader_only() {
  perl -0pi -e 's/def is_close: \.event == "close";/def is_close: .event == "zzzz";/' "$1"
}

# r3 finding #2: the messages of `cmd_close` go back to naming the DISTILLED summary alone. Since
# that arm streams, `$logfile` holds 0 bytes in exactly the case a human opens it for — a session
# that died before its terminal `result` — so the two files carrying the evidence lose their only
# mention. The fix shipped with no sensor at all (reverting it left the whole suite green, rc 0);
# caught now by `close names the raw stream and the stderr beside the summary` in check-gates.sh,
# whose `raw:` and `err:` terms are the two that move — `summary:` was always true, under both
# shapes, which is why it is a floor and not the measurement.
mut_RUN_close_logs_summary_only() {
  sed -i 's/see \$close_logs/see $logfile/g' "$1"
}

# r3 finding #4: `autonomy_no_data` goes back to naming three of the four commands that write the
# ledger, which is how the sentence told a human "you have never run those" over a file the judge's
# own loop had already written into. The comment beside it declares the rule "writer added to the
# runner ⇒ writer added to this sentence" and had nothing behind it. Caught by `autonomy_no_data
# names every writer the runner has` in check-autonomy.sh, which harvests the names from the OUTPUT
# rather than grepping them one by one, so a writer invented moves the term as well as one dropped.
mut_RUN_no_data_drops_a_writer() {
  sed -i "s/'sdd close' and 'sdd kaizen'/'sdd close'/" "$1"
}

mut_RETRY_gate_red_silent() {
  sed -i 's@^  autonomy_blocked_row "retry-gate-red" "\$phase" "\$GATE_WHY"$@  :@' "$1"
}

# The guard on the narrative cell goes: `intervention note(s)` is printed for ANY mission whose slug
# has a checkpoint in this repo, so under --all-repos a foreign mission that merely shares the slug
# borrows this repo notes. The map is keyed by slug alone — built from this repo rows — and the row
# repo is the only thing standing between the two. Caught by `a mission of another repo never
# borrows the notes of a same-slug mission of this one` in check-autonomy.sh, which reads "2 1 1"
# under this mutant where it demands "2 1 0".
mut_AUTONOMY_notes_borrowed_across_repos() {
  sed -i 's@if \$r == \$repo and (\$interventions | has(\$m)) then@if ($interventions | has($m)) then@' "$1"
}

# ---------------------------------------------------------------------------
# 20260829-o-incremento-que-andou — the row says whether the increment advanced.
# ---------------------------------------------------------------------------
# The three increment fields leave the row: the writer keeps its `--arg`s (jq accepts unused ones,
# so this compiles and the harness cannot dismiss it as broken) and simply stops emitting them.
# Every EXEC row is then back to carrying only the gate verdict and `moved`, which is the state
# that read 46 of 72 real EXEC rows as `churned` when about 5 of them were. Caught by `an EXEC row
# carries pending_before, pending_after and increments_total` in check-autonomy.sh, which reads
# "null null null" against the "2 1 2" it demands.
mut_LEDGER_progress_not_written() {
  sed -i '\%pending_before: ($pbefore%d; \%pending_after: ($pafter%d; \%increments_total: ($itotal%d' "$1"
}

# runner_sha reads the DISK again (#129): the field says the HEAD the row was written at, which is
# kit_sha under another name — the run that moved the kit under itself is back to naming a version
# it never ran. Caught by `ledger: every row carries the launch-time runner, beside a kit_sha read off
# the moved disk` (kit-guard regime 3b of check-autonomy.sh), whose runner term then lists two shas.
mut_LEDGER_runner_sha_reads_disk() {
  sed -i '/^autonomy_append() {/,/^}/ s@--arg r "\$AUTONOMY_RUNNER_SHA"@--arg r "$(git -C "$SDD_HOME" rev-parse --short HEAD 2>/dev/null)"@' "$1"
}
# The kit moved under the run and the journal says nothing: the rows carry both shas, and the human
# watching `tail -F` is not told. Same assertion, its journal term.
mut_LEDGER_runner_moved_silent() {
  sed -i '/^autonomy_append() {/,/^}/ s@^    pipeline_log_line "\$(date -Iseconds)  RUNNER  @    : "$(date -Iseconds)  RUNNER  @' "$1"
}

# The one count of increment status stops distinguishing `done`: every row is pending, so the
# session that closed an increment reports the same number before and after itself. It is the
# quiet half of the defect — the fields are all there, all populated, and all saying nothing moved
# — and it sabotages gate_EXEC's own "N of M" sentence in the same stroke, which is the point of
# the helper being ONE reading rather than two. Caught by the same assertion, which reads "2 2 2".
mut_EXEC_tally_counts_done() {
  sed -i '/^checkpoint_tally()/,/^}/ s@\$4 == "pending" || \$4 == "doing"@$4 != ""@' "$1"
}

# `doing` stops counting as pending, and an increment somebody left mid-flight reads as closed:
# gate_EXEC answers `1 increment(s) done, suite green` over a checkpoint whose only row says
# `doing`, and `sdd status` moves on to QA. The rule lived in checkpoint_tally's header and in
# gate_EXEC's own sentence, and the whole suite stayed green without it (TODO.md, 2026-08-30).
# Caught by `an increment left doing keeps the phase in EXEC` in check-gates.sh (QA against the
# EXEC it demands), with `...is still to execute` beside it naming the gate's own sentence.
mut_EXEC_tally_doing_is_done() {
  sed -i '/^checkpoint_tally()/,/^}/ s@\$4 == "pending" || \$4 == "doing"@$4 == "pending"@' "$1"
}

# CK_SEP goes back to a TAB — the state before issue #146. The awk and cut readers still split one
# tab per column, but the three bash loops read with a tab IFS, which COLLAPSES two in a row: an
# empty Check cell moves the Status into the Commit variable, and gate_EXEC passes a `done` whose
# Commit cell says `pending` while checkpoint_tally counts it as done. ONE line, because the
# separator has ONE definition: a mutant that rewrote each reader would half-apply the day a
# reader left its anchors, and score `caught` for breaking every reader instead of for the
# collapse. Caught by `an empty Check cell changes nothing about which phase is due` in
# check-gates.sh (EXEC against the QA the filled checkpoint gets), with the status and approve
# listings beside it.
mut_EXEC_checkpoint_split_collapses() {
  sed -i 's@^CK_SEP=.*@CK_SEP="$(printf "\\t")"@' "$1"
}

# The phase guard at cmd_run's door 1 goes, and GATE_EXEC_PENDING — which outlives its gate by
# design, one screen up the same function — follows the run into the next phase: the QA session
# opened after a PASSING EXEC gate is born claiming an increment QA never had, and `waste` falls
# for free across every mission in the ledger.
#
# ⚠️ The obvious fixture does NOT catch this, and finding that out is why the mutant exists.
# `current_phase` runs as `$(...)`, so the gate_EXEC it evaluates on every lap sets those globals
# in a subshell that dies at once — the run→REVIEW fixture cannot reach the leak at all, and a
# sabotage pass against it came back green. The only sequence that reaches it is an EXEC gate
# passing in the PARENT shell followed by another lap, which is the block `the EXEC counts do not
# follow the run into the next phase` builds. Caught by `a non-EXEC row carries none of EXEC's counts`
# there, and by nothing else.
mut_LEDGER_progress_leaks_across_phases() {
  sed -i 's@^    if \[ "\$phase" = "EXEC" \]; then exec_after="\$GATE_EXEC_PENDING"; exec_total="\$GATE_EXEC_TOTAL"; fi$@    exec_after="$GATE_EXEC_PENDING"; exec_total="$GATE_EXEC_TOTAL"@' "$1"
}

# The publication climbs back ABOVE the Jidoka refusal — where it sat until 2026-08-30, and where
# `checkpoint_tally`'s own bucketing turns it into flattery: the helper counts `pending|doing` and
# files `blocked` apart, so GIVING UP on an increment lowers `pending` exactly as FINISHING it
# does. The session that STOPPED THE LINE is then the one row in the ledger reading
# `pending_before 2 · pending_after 1` ⇒ `advanced`, `0% waste`. Not a hypothesis: a real EXEC row
# of `20260825-cif-forma-pagamento` is that session, and it reads honestly today only because it
# predates the fields. Caught by `a blocked increment publishes no pending_after` in
# check-autonomy.sh, which reads "2 1 2" against the "2 null null" it demands — and by nothing
# else, the witness `and the refusal that produced it is the Jidoka one` staying green beside it to
# prove the fixture still reaches the Jidoka arm rather than some other refusal.
mut_EXEC_blocked_publishes_count() {
  sed -i '/^gate_EXEC() {/,/^}/ s@^    GATE_WHY="\$blocked increment@    GATE_EXEC_PENDING="$pending"; GATE_EXEC_TOTAL="$total"; GATE_WHY="$blocked increment@' "$1"
}

# The inline retry goes back to seeding its `pending_before` from `exec_after` ALONE — the spelling
# that shipped until 2026-08-30. `exec_after` is empty whenever the first pass's gate refused
# BEFORE publishing (a `done` with no commit, or the Jidoka arm above), so the retry row is born
# with `pending_before: null`; and that null is not inert, because `historic_progress` annotates
# any EXEC row whose `pending_before` is null and whose `gate_why` carries the `N of M` prose. A
# row written by TODAY's runner then falls down the compatibility path built for rows written
# before the fields existed, is handed a `pending_before` of M, and reads `advanced` over a retry
# that advanced nothing — flattery again, and the third member of the family the two mutants above
# already cover. It also made `sdd autonomy` count a minutes-old row in its "older than the pending
# fields" disclosure, which is the very number that says when that path may be deleted.
# Caught by `the inline retry records the count it started from` in check-autonomy.sh (it reads
# "true null 1 2" against the "true 1 1 2" it demands) and by the reader-side witness beside it,
# `and no row this runner wrote is read as one that predates the fields`. The floor
# `the pass before the retry is the one that published nothing` stays green under the mutation,
# which is what proves the fixture still reaches the inline retry at all.
# ⚠️ RE-ANCHORED on 2026-08-31, on the FALLBACK alone. The old spelling pinned the whole argument
# line and ended it with `$`, so the REVIEW round arguments appended to the same call one increment
# earlier — which put a `\` continuation where the anchor demanded end-of-line — turned it into a
# silent no-op. The fallback is what this mutation is about; the arguments beside it are not.
mut_RUN_retry_pending_before_null() {
  sed -i 's@"\${exec_after:-\$exec_before}"@"$exec_after"@' "$1"
}

# The writer keeps filling the three fields and the reader stops looking at them: `outcome` goes
# back to the gate-only yardstick, which is the state that read 46 of 72 real EXEC rows as churn
# and printed `100% waste` over 49 of 107 kit versions. Both readers inherit it through the one
# splice, so parity stays green and only the histogram of a known fixture moves — caught by `a
# session that advanced its increment reads advanced, not churned` in check-autonomy.sh, which
# reads `1 advanced · 4 churned · 1 idle` against the `3 · 2 · 1` it demands.
# ⚠️ Anchored on the ARM and not on the whole `def outcome:` line, which is how it was written on
# 2026-08-29. The line grew a third arm on 2026-08-31 (the REVIEW round) and the full-line anchor
# stopped matching — a silent no-op that the rc-90 `cmp -s` guard would have caught, but only after
# a full catalogue run. One arm, one anchor: the line will grow again.
mut_AUTONOMY_progress_ignored() {
  sed -i 's@ elif (.pending_before != null and .pending_after != null and .pending_after < .pending_before and .moved != false) then "advanced"@@' "$1"
}

# The null guard on the progress arm goes, and jq's own ordering does the rest: `null` sorts below
# every number, so `.pending_after < .pending_before` is TRUE for a row whose gate REFUSED the
# checkpoint and published nothing. The session that got told "increment I3 is done with no commit"
# then reads as the loudest progress in the ledger. Fails open in the direction the whole rewrite
# exists to stop — flattery — which is why the guard is asserted from both sides. Caught by `a gate
# that published no pending_after is not an increment that advanced` in check-autonomy.sh, which
# reads `1 1` (the 4·1·1 histogram and 33% waste) against the `0 0` it demands.
mut_AUTONOMY_progress_null_blind() {
  sed -i 's@(.pending_before != null and .pending_after != null and .pending_after < .pending_before and .moved != false)@(.pending_after < .pending_before and .moved != false)@' "$1"
}

# The dated recovery of the pre-2026-08-29 rows becomes the identity: both readers stop looking at
# `gate_why` and 49 of the 72 real EXEC rows fall back to the `moved` arm, which is the state that
# had the human window reading `churned` over the whole history it exists to explain. Spliced from
# ONE definition, so both readers lose it together and the parity assertion stays green — only the
# differential between the two spellings of one history moves. Caught by `the historical path and
# the fields agree on one history` in check-autonomy.sh, which reads `1 advanced · 4 churned · 1
# idle · 83% waste` against the `3 · 2 · 1 · 50%` the same history prints through the fields.
mut_AUTONOMY_historic_progress_dropped() {
  sed -i 's@def historic_progress: reduce .*| .out;@def historic_progress: .;@' "$1"
}

# The memory keeps the PENDING count instead of the total DONE — the shape the two rules of grill
# decision 3 had before issue #147, without their two patches. `M - pending` is nonsense from the
# second row on: `3 of 4` then `2 of 4` reads 4 - 3 = 1 before and 2 after, and the session that
# closed an increment reads churn. Caught by `the historical path and the fields agree on one
# history` in check-autonomy.sh, and by `a growing total is a fix increment, not churn` (m4).
mut_AUTONOMY_historic_memory_keeps_pending() {
  sed -i 's@\.seen\[\$k\] = (\$row\.increments_total - \$row\.pending_after)@.seen[$k] = $row.pending_after@' "$1"
}

# The memory is ignored and every recovered row is measured against M — the inference the memory
# exists to replace. A session that left `3 of 4` where the row above left it reads `advanced`.
# Caught by `the historical path and the fields agree on one history` in check-autonomy.sh, and by
# the m5 and m14 assertions of the memory block.
mut_AUTONOMY_historic_memory_ignored() {
  sed -i 's@(\$p\.m - (\.seen\[\$k\] // 0)) as \$before@$p.m as $before@' "$1"
}

# A PASSING gate stops writing its total to the memory, so a session after the close is measured
# against the count from BEFORE the close: `3 of 4`, pass, `1 of 5` reads 5 - 1 = 4 before and 1
# after, and the session that left QA's fix increment open reads `advanced`. Only the m14 world
# catches it — m5 reopens with M unchanged, where the stale memory happens to agree. Caught by `a
# passing gate leaves its total done in the memory, so a fix increment is counted from it`.
mut_AUTONOMY_historic_pass_keeps_memory() {
  sed -i 's@elif ((\$r\.gate_why // "") | test("^\[0-9\]+ increment@elif false and (($r.gate_why // "") | test("^[0-9]+ increment@' "$1"
}

# A PASSING gate writes 0 — the reset of grill decision 3, which handed the next session M, the
# largest value the field can take. The flattering reading the m5 assertion used to DEMAND: a
# session that reopened three increments after the close reads `advanced`. Caught by `a session
# that reopens work after a passing gate is churn, not progress` (m5), and by the m14 assertion.
mut_AUTONOMY_historic_pass_clears_memory() {
  sed -i 's@capture("^(?<t>\[0-9\]+) increment") | \.t | tonumber)@0)@' "$1"
}

# The pair writes the memory when only `pending_after` is there: `increments_total - pending_after`
# on a row without the total is `null - 1`, and jq kills the reader — `sdd autonomy` dies on a
# ledger holding one row that is data. Caught by `a ledger of fix-loop rows is data (rc 0)`.
mut_AUTONOMY_historic_memory_partial_row() {
  sed -i 's@elif \$row\.pending_after != null and \$row\.increments_total != null then \.seen@elif $row.pending_after != null then .seen@' "$1"
}

# Any row whose prose opens with `N increment` writes N — the Jidoka refusal too, whose N counts the
# BLOCKED increments. `2 of 4`, `1 increment(s) 'blocked'`, `2 of 4` then reads 4 - 1 = 3 before
# and 2 after, and the session that left the checkpoint where it found it reads `advanced`. Caught
# by `the Jidoka sentence is not a pass, and writes nothing to the memory` (m15).
mut_AUTONOMY_historic_done_any_count() {
  sed -i 's@test("^\[0-9\]+ increment\\\\(s\\\\) done")@test("^[0-9]+ increment")@' "$1"
}

# The guard that keeps the dated path off rows that carry the fields goes, and the path re-derives
# `pending_before` from prose for rows that were MEASURED. No number a human reads moves on today's
# ledger — the prose and the fields say the same thing — but the disclosure sentence does, and that
# sentence is the deletion signal: it is what says when this compatibility path has no rows left to
# serve. A path that keeps claiming rows it never needed never comes out. Caught by `the historical
# path never touches a row that carries the fields` (4 instead of 2) and by `a ledger written
# entirely in the new schema prints no historical sentence` (1 instead of 0).
mut_AUTONOMY_historic_annotates_new_rows() {
  sed -i 's@$k != null and $r.pending_before == null and@$k != null and@' "$1"
}

# The progress arm stops asking whether the session moved the disk, so an INFERRED count is allowed
# to outrank the one thing the runner measured directly about that session. It only bites on the
# recovered path — a measured pair with `moved: false` cannot exist, because closing an increment
# edits the checkpoint and `state_fingerprint` hashes it — and there it is the flattering direction
# once more: the first EXEC row of a mission whose earlier increments ran outside the runner reads
# `1 of 5`, the empty memory hands it a `pending_before` of 5, and the session that never touched
# the disk reads `advanced` at `0% waste`. Caught by `a recovered count never credits a session
# that wrote nothing` in check-autonomy.sh (m11 reads `1 advanced · 0 idle` against the
# `0 advanced · 1 idle` it demands), with the witness `and the row it declined to credit is one the
# path did read` staying green beside it to prove the path still reaches that row at all. (The m11
# world was a pass followed by `1 of 5` until 2026-10-02; since the pass writes the memory, that
# world reads `pending_before` 1 and no longer reaches this guard.)
mut_AUTONOMY_progress_outranks_moved() {
  sed -i 's@and .pending_after < .pending_before and .moved != false)@and .pending_after < .pending_before)@' "$1"
}

# The rubric goes back to reading the GATE VERDICT instead of what the session did — the exact
# spelling 20260828 shipped, and the one that read `leve` over every EXEC phase of two or more
# increments, because gate_EXEC refuses once per increment by design. Note this is NOT
# `churn_reads_ok` loosened: that one drops the clause and calls churn `ok`, this one keeps the
# clause at full strength and merely aims it at the wrong fact, so it is stricter than the truth
# rather than laxer. A mutant that only ever over-reports is still a mutant: `leve` on a clean
# designed loop is what makes the judge open a remedy for a phase that has nothing wrong with it.
# Caught by `a designed loop reads ok, and advance_rate counts the increments that advanced`
# (m7 reads `leve 0.7` against the `ok 0.7` it demands).
mut_KAIZEN_label_reads_gate() {
  sed -i 's@(.auto_retry == true or outcome != "advanced")@(.auto_retry == true or .moved == false or .gate == "fail")@' "$1"
}

# The headline goes back to counting gates, leaving `outcomes` beside it counting sessions: the
# judge then reads `advance_rate: 0.10` one line under `advanced: 9` and has to guess which of the
# two its own prompt means. Its own mutant and not a rider on the label above, because the two are
# separate reads of one yardstick and the day one of them was written by hand is the day they
# disagreed. Caught by the same assertion (`ok 0.5` against `ok 0.7`) and by `advance_rate reads
# what the sessions did and moved_rate reads the disk` (`0.5 0.9`).
mut_KAIZEN_advance_rate_reads_gate() {
  sed -i 's@($sess | map(select(outcome == "advanced")) | length) / ($sess | length)@($sess | map(select(.gate == "pass")) | length) / ($sess | length)@' "$1"
}

# The two arms of the `leve` clause, each removable on its own — and both WERE removable green
# until 20260829, because the one fixture that named them (m1/QA) carries an idle session and an
# in-loop auto retry at the same time and cannot say which one labelled it. That is the fail-open
# shape this file exists to refuse: an assertion whose name promises an arm it never measured.
#
# `label_auto_retry_blind` drops the arm that reads "this phase needed a second try". It looks
# subsumed by `outcome != "advanced"` and is not: in the repo that BUILDS the kit every session
# commits, so the failing first pass and its in-loop retry land on different kit_sha and are graded
# in different groups — the surviving retry row advanced, and alone in its group it would read `ok`.
# `label_idle_blind` narrows the outcome arm to churn, so a session that produced NOTHING stops
# marking the phase. Both caught by `each arm of the leve clause stands alone`, which grades three
# isolated phases on one line and so cannot be satisfied by trading one arm for another.
#
# ⚠️ Four mutants now anchor on the same clause text (these two, `churn_reads_ok` and
# `label_reads_gate`); an edit to it re-anchors all four, and the harness says so with rc 90 rather
# than by going quiet.
mut_KAIZEN_label_auto_retry_blind() {
  sed -i 's@(.auto_retry == true or outcome != "advanced")@(outcome != "advanced")@' "$1"
}

# ---------------------------------------------------------------------------
# 20260831-a-rodada-que-andou — the row says whether the REVIEW round advanced.
# ---------------------------------------------------------------------------
# The photograph is never taken, so `rounds_before` is `null` on every REVIEW row and the arm that
# reads "the round advanced" can never fire — REVIEW goes back to the gate-only yardstick that read
# the most expensive cell of window 2 (`US$ 47.81`, `1 advanced · 1 churned`) as churn over a phase
# that is a LOOP BY DESIGN. Caught by `the REVIEW row carries rounds_before, rounds_after and
# rounds_max` in check-autonomy.sh, which reads "REVIEW fail null 1 3" against the "REVIEW fail
# 0 1 3" it demands.
#
# ONE mutant and not two: the other way to get this wrong is to take the photograph INSIDE the
# `[ -z "$force_phase" ]` guard the round ceiling sits behind, where `sdd run --phase REVIEW` — the
# way a human forces the round that unblocks a mission — writes `null`. The fixture runs exactly
# that path, so the same assertion reads the same "null 1 3" for both spellings; a second mutant
# would buy no information and cost a full suite run.
mut_RUN_review_rounds_photo_missing() {
  sed -i 's@^    if \[ "\$phase" = "REVIEW" \]; then review_before="\$(review_rounds_on_disk)"; fi$@    :@' "$1"
}

# The phase guard at cmd_run's door 1 goes, and GATE_REVIEW_ROUNDS — which outlives its gate by
# design, one screen up the same function — follows the run into the next phase: the DOCS session
# opened after a PASSING REVIEW gate is born claiming a review round DOCS never had.
#
# ⚠️ Same trap as its EXEC sibling, and it was walked again rather than assumed. `current_phase`
# runs as `$(...)`, so the gate_REVIEW it evaluates on every lap sets the global in a subshell that
# dies at once, and the `--phase REVIEW` fixture cannot reach the leak at all — a sabotage pass
# against it came back green, 258 assertions, no failure. The only sequence that reaches it is a
# REVIEW gate passing in the PARENT shell followed by another lap, which is the block `a REVIEW
# round that passed does not follow the run into the next phase` builds. Caught by `a non-REVIEW row
# carries the three round fields as null` there, and by nothing else.
mut_LEDGER_rounds_leak_across_phases() {
  sed -i 's@^    if \[ "\$phase" = "REVIEW" \]; then review_after="\$GATE_REVIEW_ROUNDS"; review_max="\$GATE_REVIEW_MAX"; fi$@    review_after="$GATE_REVIEW_ROUNDS"; review_max="$GATE_REVIEW_MAX"@' "$1"
}

# `step_after` (20260930-a-sub-etapa-que-andou) is written at THREE doors, each with its own phase
# guard, and one mutant per door: a door without a mutant is one whose removal no assertion notices.
# DOOR 1, cmd_run's first pass: the derivation after the session goes and the QA row is born with
# `step_after: null` — the gate_why-only reading that called the report-closing `QA:exec` churn.
# Caught by `a QA row carries the step the session left behind` in check-autonomy.sh.
mut_RUN_qa_step_after_missing() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then step_after="\$(phase_step QA)"; fi$@    :@' "$1"
}

# DOOR 2, the inline retry. Caught by `the inline retry carries the sub-step its own session left
# behind` in check-autonomy.sh, which reads `true QA:exec null`.
mut_RUN_qa_step_after_retry_missing() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then step_after2="\$(phase_step QA)"; fi$@    :@' "$1"
}

# DOOR 3, cmd_retry. Caught by `a QA row written by sdd retry carries step_after too`.
mut_RUN_qa_step_after_cmd_retry_missing() {
  sed -i 's@^  if \[ "\$phase" = "QA" \]; then step_after="\$(phase_step QA)"; fi$@  :@' "$1"
}

# The phase guard of door 1 goes and every row gets a sub-step: an EXEC row would carry `QA:close`,
# a field no reader asked for and one the sub-step arm keys on. Caught by `a non-QA row carries
# step_after as null` in check-autonomy.sh.
mut_LEDGER_step_after_unguarded() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then step_after="\$(phase_step QA)"; fi$@    step_after="$(phase_step QA)"@' "$1"
}

# The QA sub-step arm (20260930-a-sub-etapa-que-andou) goes whole: the writer keeps filling
# `step_after` and the reader stops looking, so the `QA:exec` that closed the report reads churn
# again — 7 of the 9 churned sessions of window 2. Caught by `a QA sub-step that advanced reads
# advanced` in check-kaizen.sh, which reads `leve {"advanced":1,"churned":1,"idle":0}`.
mut_KAIZEN_qa_step_arm_blind() {
  sed -i 's@ elif ((.step_after | step_rank) != null and (.step | step_rank) != null and (.step_after | step_rank) > (.step | step_rank) and .moved != false) then "advanced"@@' "$1"
}

# The direction of the sub-step arm becomes "did not go back": a QA session that ended on the
# SAME sub-step it started reads as progress, and the arm turns into "QA is always advanced".
# Caught by `the same QA row with no sub-step advance reads churned` — the differential twin of
# the assertion above, one field apart.
mut_KAIZEN_qa_step_rank_inverted() {
  sed -i 's@(.step_after | step_rank) > (.step | step_rank)@(.step_after | step_rank) >= (.step | step_rank)@' "$1"
}

# The rank guard on `step` goes, and jq's ordering flatters: `2 > null` is TRUE, so a row whose
# starting step the rank does not know reads as an advance. Caught by `a QA step the rank does not
# know is not a sub-step that advanced`.
mut_KAIZEN_qa_step_unguarded() {
  sed -i 's@ and (.step | step_rank) != null and (.step_after | step_rank) >@ and (.step_after | step_rank) >@' "$1"
}

# The `.moved != false` half of the sub-step arm goes: a session that wrote nothing is credited
# with the sub-step an earlier one reached. Caught by `a QA session that wrote nothing did not
# advance the sub-step`.
mut_KAIZEN_qa_step_moved_blind() {
  sed -i 's@(.step_after | step_rank) > (.step | step_rank) and .moved != false)@(.step_after | step_rank) > (.step | step_rank))@' "$1"
}

# The QA pending pair (20260930-a-sub-etapa-que-andou, I3) is photographed at THREE doors, one
# mutant per door and one per end of door 1. DOOR 1, the photograph BEFORE the session goes: the
# QA row is born with `pending_before: null` and the QA⇄EXEC arm's null guard refuses it — the
# close that wrote `F1` reads churn again. Caught first by `a non-EXEC row carries none of EXEC's
# counts` (`QA null 0 true`), and by `a QA row carries the pending count before and after its
# session` (`QA true null 1 true`) in check-autonomy.sh — measured, both red.
mut_RUN_qa_pending_photo_missing() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then exec_before="\$(checkpoint_tally | cut -f1)"; fi$@    :@' "$1"
}

# DOOR 1, the END of the photograph goes. Caught by the same two assertions (`QA true 0 null true`).
mut_RUN_qa_pending_after_missing() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then exec_after="\$(checkpoint_tally | cut -f1)"; fi$@    :@' "$1"
}

# DOOR 2, the inline retry's end. Caught first by `and so does the inline retry of that same
# non-EXEC phase`, and by `the inline retry of a QA session photographs its checkpoint too`.
mut_RUN_qa_pending_retry_missing() {
  sed -i 's@^    if \[ "\$phase" = "QA" \]; then exec_after2="\$(checkpoint_tally | cut -f1)"; fi$@    :@' "$1"
}

# DOOR 3, cmd_retry's photograph. Caught by `a QA row written by sdd retry photographs its
# checkpoint too`, which reads `retry null 0`.
mut_RUN_qa_pending_cmd_retry_missing() {
  sed -i 's@^  if \[ "\$phase" = "QA" \]; then exec_before="\$(checkpoint_tally | cut -f1)"; fi$@  :@' "$1"
}

# The QA⇄EXEC arm goes whole: the writer keeps photographing and the reader stops looking, so the
# close that wrote fix increments reads churn. Caught by `a QA close that wrote fix increments is
# the designed loop` in check-autonomy.sh.
mut_KAIZEN_qa_fix_loop_blind() {
  sed -i 's@ elif (.phase == "QA" and .pending_before != null and .pending_after != null and .pending_after > .pending_before and .moved != false) then "advanced"@@' "$1"
}

# The phase scope of the same arm goes: on EXEC a pending count that GREW — the opposite of
# progress — reads advanced. Caught by `an EXEC row whose pending grew is still churn`, the
# differential twin of the assertion above, one field apart.
mut_KAIZEN_qa_fix_loop_unscoped() {
  sed -i 's@elif (.phase == "QA" and .pending_before != null and .pending_after != null and .pending_after > .pending_before@elif (.pending_before != null and .pending_after != null and .pending_after > .pending_before@' "$1"
}

# The key of the EXEC dated path loses its repo half, and under --all-repos two missions of the same
# slug in two repos share one memory of the total done: the second repo's first row, `3 of 4`, is
# measured against the first repo's `3 of 4` — 4 - 1 = 3 before, 3 after — and a session that
# advanced reads churn. The `ledger_repo_root`/CDPATH class: contamination between repos, silently.
# Caught by `the historical memory of one repo never measures a row of another` in
# check-autonomy.sh (issue #149).
mut_AUTONOMY_historic_key_slug_only() {
  sed -i 's@$r.phase == "EXEC" then (\[($r.repo // ""), ($r.mission // "")\] | tostring)@$r.phase == "EXEC" then ([($r.mission // "")] | tostring)@' "$1"
}

# The key of the QA dated path loses its repo half, and two missions of the same slug in two repos
# start sharing a "next row": this repo's last QA:exec reads the QA:close of ANOTHER repo and turns
# `advanced`. The class the EXEC sibling's key carried without a probe until issue #149; here it
# was born with one. Caught by `the next QA row of the same slug in ANOTHER repo is not this row's next
# row` in check-kaizen.sh.
mut_KAIZEN_historic_steps_key_slug_only() {
  sed -i 's@$r.phase == "QA" then (\[($r.repo // ""), ($r.mission // "")\] | tostring)@$r.phase == "QA" then ([($r.mission // "")] | tostring)@' "$1"
}

# The guard of the QA dated path goes from "the KEY is absent" to "the value is null", and the path
# starts REPAIRING rows this runner wrote whose photograph went missing — the shape
# mut_RUN_qa_step_after_missing produces, which this one would launder in every reader. Here the
# EXEC sibling's `== null` spelling is the wrong one on purpose: the writer puts the key on EVERY
# row, so absence and pre-schema are the same set. Caught by `a QA row the writer wrote with
# step_after null is not recovered from the next row`.
mut_KAIZEN_historic_steps_launders_null() {
  sed -i 's@(if ($r | has("step_after") | not) and .next\[$k\] != null@(if $r.step_after == null and .next[$k] != null@' "$1"
}

# The QA dated path stops asking whether the next row is of the SAME run, and the QA:exec that a
# human (or an interactive session) closed between two runs reads `advanced` — the advance credited
# to a session that left the report open. Finding #1 of r1 of 20260930-a-sub-etapa-que-andou,
# reproduced there on a two-row ledger. Caught by `a QA row older than step_after is not recovered
# from the next row of another run` in check-kaizen.sh.
mut_KAIZEN_historic_steps_crosses_runs() {
  sed -i 's@ and $r.run_id != null and .next\[$k\].run_id == $r.run_id then@ then@' "$1"
}

# The same guard loses its non-null half, and two rows that carry no `run_id` at all count as one
# run: an unknown run is never a witness. Caught by `a QA row with no run_id is not recovered from a
# next row with no run_id either` in check-kaizen.sh.
mut_KAIZEN_historic_steps_null_run_is_a_run() {
  sed -i 's@ and $r.run_id != null and .next\[$k\].run_id == $r.run_id then@ and .next[$k].run_id == $r.run_id then@' "$1"
}

# The human window stops applying the QA dated path, and every QA:exec of window 2 reads `churned`
# again on `sdd autonomy` while the judge keeps reading `advanced` — the two readers telling two
# histories out of one file. Caught by `a QA row older than step_after that advanced reads advanced
# from the next row` and the parity pair of the same block.
mut_AUTONOMY_historic_steps_blind() {
  sed -i 's@^    | historic_steps$@    | .@' "$1"
}

# The judge's twin of the mutant above. Caught by `the human window and the judge recover the QA
# sub-step alike` — the differential, which no one-sided fixture satisfies by accident.
# ⚠️ RE-ANCHORED on 2026-10-01 (ADR 0014, increment I2): `kit_version_rows` now
# follows historic_steps in the same chain, and the old spelling stopped applying (rc 90).
mut_KAIZEN_historic_steps_series_blind() {
  sed -i 's@| historic_progress | historic_rounds | historic_steps | kit_version_rows) as $raw@| historic_progress | historic_rounds | kit_version_rows) as $raw@' "$1"
}

# The writer keeps filling the three round fields (I1) and the reader stops looking at them: REVIEW
# goes back to the gate-only yardstick that read the most expensive cell of window 2 — US$ 47.81,
# `1 advanced · 1 churned` — as churn over a phase that is a LOOP BY DESIGN. Spliced from ONE
# definition, so both readers lose it together and the parity assertion stays green; only the
# histogram of a known fixture moves. Caught by `a REVIEW round that advanced reads advanced, never
# churned` in check-kaizen.sh, which reads `leve {"advanced":1,"churned":1,"idle":0}` — letter for
# letter the window-2 cell — against the `ok {"advanced":2,...}` it demands.
mut_LEDGER_outcome_rounds_blind() {
  sed -i 's@ elif (.rounds_before != null and .rounds_after > .rounds_before and .moved != false) then "advanced"@@' "$1"
}

# The non-null guard on the round arm goes, and jq's ordering does the rest: `null` sorts below
# every number, so `2 > null` is TRUE and a REVIEW row whose `rounds_before` photograph was never
# taken reads as the loudest progress in the ledger. Fails open in the direction of flattery, the
# same way its EXEC sibling would. It is also what makes mut_RUN_review_rounds_photo_missing
# detectable at all — that mutant produces exactly this row shape, so with the guard gone the two
# defects would cancel and neither would move a number. Caught by `a REVIEW row with no round
# before it is not a round that advanced` in check-kaizen.sh, which reads `ok
# {"advanced":2,"churned":0,"idle":0}` against the `leve {"advanced":1,"churned":1,...}` it demands.
mut_LEDGER_outcome_rounds_unguarded() {
  sed -i 's@(.rounds_before != null and .rounds_after > .rounds_before and .moved != false)@(.rounds_after > .rounds_before and .moved != false)@' "$1"
}

# The DIRECTION of the round arm becomes "the number changed", and a round file that DISAPPEARED
# reads as progress. It is the mutation that says why this is a third arm and not a generalisation
# of the EXEC one: the two counts move in opposite directions — EXEC counts what is still to do and
# goes DOWN, REVIEW counts what has landed and goes UP — so a single "it moved" arm would also call
# a checkpoint that GREW progress, which is QA writing fix increments. Caught by `a REVIEW round
# count that went DOWN is not a round that advanced` in check-kaizen.sh.
mut_LEDGER_outcome_rounds_undirected() {
  sed -i 's@.rounds_after > .rounds_before and .moved != false@.rounds_after != .rounds_before and .moved != false@' "$1"
}

# The `.moved` half of the round arm goes, and a session that wrote NOTHING gets credited with a
# round an earlier session landed. Found by the sabotage pass rather than by the plan: written
# without it the suite stayed green, because no fixture had reached that world — the shape CLAUDE.md
# demands of a new rule before it is called probed. Caught by `a REVIEW session that wrote nothing
# did not advance the round` in check-kaizen.sh, which reads `ok {"advanced":2,"churned":0,"idle":0}`
# against the `leve {"advanced":1,"churned":0,"idle":1}` it demands.
mut_LEDGER_outcome_rounds_moved_blind() {
  sed -i 's@and .rounds_after > .rounds_before and .moved != false) then "advanced"@and .rounds_after > .rounds_before) then "advanced"@' "$1"
}

# The dated REVIEW path stops annotating, so the round arm one screen up serves only rows written
# from 2026-08-31 on. Measured on the real ledger that day: 25 REVIEW rows, ZERO carrying
# `rounds_before` — the arm would move nothing at all and the whole REVIEW history would stay on the
# `moved` arm reading `churned`. Caught by five assertions in check-autonomy.sh, the headline being
# `a pre-schema REVIEW row recovers its round from gate_why`.
mut_LEDGER_historic_rounds_blind() {
  sed -i 's@(if $n == null then $r else@(if true then $r else@' "$1"
}

# Half the guard goes and the path starts REPAIRING rows this runner wrote whose photograph went
# missing — which is precisely the shape mut_RUN_review_rounds_photo_missing produces, so this
# mutation would launder that one and leave it scoring a point for nothing. Same measured harm the
# EXEC sibling paid for once (a retry born with `pending_before: null` read `advanced` off a
# fabricated count) and fixed at the writer. Caught by `a REVIEW row whose photograph went missing
# is not repaired from prose` in check-autonomy.sh.
mut_LEDGER_historic_rounds_repairs_photo() {
  sed -i 's@$r.rounds_before == null and $r.rounds_after == null@$r.rounds_before == null@' "$1"
}

# `no 40-review-r<N>.md` — the session landed NO round file — starts recovering 1 instead of 0, and
# the one row shape that genuinely spun reads as the loudest progress in the ledger. Not academic:
# it is exactly the row the most expensive cell of window 2 is made of (the REVIEW of
# 20260830-a-tela-que-mente-o-pagamento, US$ 47.81). Caught by `a REVIEW session that landed no
# round file did not advance a round`.
mut_LEDGER_historic_rounds_no_file_is_a_round() {
  sed -i 's@then 0 else null end) else null end) as $n@then 1 else null end) else null end) as $n@' "$1"
}

# The memory dies and every recovered row is measured against a seed of 0, so any round file at all
# reads as a round that advanced. It kills both REVIEW memory properties at once — the count
# carrying across a passing gate (since issue #147 the EXEC sibling carries its memory across a pass
# too), and the memory being fed by rows that carry the fields. The reset edit a future reader is
# likelier to make (`elif $r.gate == "pass" then .seen[$k] = null`) was measured separately on
# 2026-08-31 and dies on the same first assertion, so it is not a second entry here. Caught by `a
# passing REVIEW gate does NOT clear the round the next session is measured against` and `the round
# memory is fed by the rows that carry the fields too`.
mut_LEDGER_historic_rounds_memory_blind() {
  sed -i 's@{rounds_before: (.seen\[$k\] // 0)@{rounds_before: (0)@' "$1"
}

# The disclosure sentence goes back to counting the bare annotation instead of the comparable rows,
# and starts naming rows no bucket on screen shows. It is a soft fail-open with a sharp consequence:
# the sentence is the DELETION SIGNAL for the dated path, and a number nobody can reconcile with the
# table is no basis for deciding to delete anything. Measured on the real ledger before the fix —
# "2 rows" over a table of one session. Caught by `the EXEC sentence counts only the rows the table
# is made of`; its REVIEW twin is the same binding two lines down.
mut_AUTONOMY_historic_sentence_before_comparability() {
  sed -i 's@type == "object" and comparable and .progress_source@type == "object" and .progress_source@' "$1"
}

# ONE mutant per SIDE of the parity, because one would let the other half rot with the catalogue
# green — the same argument that split every other pair in this file. Both are caught by the
# `differential:` block of check-kaizen.sh and by nothing else: no assertion that reads a single
# reader against a hard-coded number can see two readers disagreeing with each OTHER.
#
# Side A — the human window forgets to take the judge own sessions off the axis, so a `sdd kaizen`
# row (mission `<date>-kaizen`, phase KAIZEN, a real row from a real writer) is counted as an
# observation of the version it was judging, and in the kit repo — where it lands on a sha of its
# own — it MINTS a version the judge series never heard of. Measured before the fix: the last line
# of the table read `bbbbbbb` while `.latest.kit_sha` read `ccccccc`, over one file.
# ⚠️ The anchor moved on 2026-09-15: the two hand-written spellings of "this row is the judge
# observing" became ONE `is_meta`, and this sed went on naming the old one — which the catalogue
# reports as CATALOGUE-BROKEN (rc 90) and not as a survivor, because a mutation that does not apply
# is a rotted anchor, not a missing assertion. Anchored on the REMOVAL and not on the definition:
# the definition has its own mutant (`AUTONOMY_meta_ignores_event`), and one per side is what keeps
# the other half from rotting green.
mut_AUTONOMY_meta_row_on_the_axis() {
  sed -i 's@^    | map(select(is_meta | not))$@    | map(select(true))@' "$1"
}

# Side B — the judge counts missions over every row of the slice again, so a mission whose only
# trace on this version is a `gate_pass` enters `missions` and the ADR 0005 `composition` without
# leaving a cell for the judge to read, and the two numbers of the judge stop reconciling with each
# other. `guard.sufficient` reads `missions_with_session` and does NOT move — which is exactly what
# kept the defect quiet for a whole window.
mut_KAIZEN_missions_count_ungraded_rows() {
  sed -i 's@^    def graded_row: .event == "session" or is_escalation;$@    def graded_row: true;@' "$1"
}

mut_KAIZEN_label_idle_blind() {
  sed -i 's@(.auto_retry == true or outcome != "advanced")@(.auto_retry == true or outcome == "churned")@' "$1"
}

# The runner stops RECORDING that a phase closed without buying a session, and every reader is back
# to inferring the closure from an absence — which is how `phase_label` came to stamp `refez`, the
# loudest friction signal in the rubric, on a QA phase that closed clean (window 2, the QA of
# 20260830-o-rascunho-fantasma-do-mount). Caught by `it carries the run, the mission and the kit
# stamp` in check-autonomy.sh, and by nothing else: the two assertions beside it die here too, but
# each of them has another owner below.
mut_RUN_gate_pass_row_missing() {
  sed -i '/^    gate_pass_logged\["\$ph"\]=1$/,+1d' "$1"
}

# The writer stops asking whether the phase's own session FAILED its gate, so a phase that closed
# with the session it paid for gets a row saying it closed for free. Not merely noise: the row would
# be written for every phase of every run that ever passed a gate, and the ledger is append-only by
# contract. Caught by `a phase that closed WITH its own session gets no row` in check-autonomy.sh,
# and by nothing else — the fixture's EXEC phase is exactly that shape.
mut_RUN_gate_pass_ignores_own_session() {
  sed -i 's@^    if \[ "\${gate_failed\[\$ph\]:-0}" -eq 0 \]; then continue; fi$@    :@' "$1"
}

# The writer moves OUT of the derived branch of cmd_run's loop, and starts speaking about a
# derivation that never happened. The one path that reaches it is `PUBLISH_ON_REVIEW_BLOCKED=draft`:
# the runner gives up on a REVIEW whose gate is still failing, sets `force_phase="PR"`, and the
# mutant then records that REVIEW closed cleanly — the loudest possible lie in a ledger built to
# hold what the runner measured. Caught by `the phase the runner gave up on records no gate closure`
# in check-autonomy.sh, and by nothing else.
mut_RUN_gate_pass_off_the_derived_branch() {
  # Re-anchored after 20260922-o-motivo-da-fase split the derived branch over several lines: the
  # writer now ALSO runs on the two branches that do not derive (the dry-run cursor and --phase /
  # the draft jump), which is what moving it out of the derived branch meant on the one-line form.
  sed -i '/^cmd_run() {/,/^}/ s@^\(    \(el\)\{0,1\}if \[ -n "\$\(dry_next\|force_phase\)" \]; then phase=.*prev_why=""\)$@\1; gate_pass_rows "$phase"@' "$1"
}

# The human reader files a row the runner itself wrote under "unrecognized" — the same defect the
# `degraded` event bought once already, and the same sentence: an operator told the runner emitted
# something it does not understand. It also breaks the five-bucket arithmetic, because the row then
# leaves the header total through a bucket whose name is a lie about it. Caught by `the human reader
# does not call the recorded closure unrecognized` in check-autonomy.sh, and by nothing else.
mut_LEDGER_gate_pass_unrecognized() {
  sed -i 's@def is_unrecognized: (is_session or is_escalation or is_gate_pass or is_close or is_manual or is_codex_telemetry) | not;@def is_unrecognized: (is_session or is_escalation or is_codex_telemetry) | not;@' "$1"
}

# The close row goes back to being ADMITTED but never NAMED: it enters the header total (the shell
# `total=` counts every local row) and leaves no line, so a human adding the printed buckets to the
# table lands one short of the header with nothing saying why. It is `unrecognized` with the alarm
# switched off — r1 finding #1 of the 2026-09-11 judge mission, measured as header 2
# against buckets 1. The counterpart mutant above moves the row into the WRONG bucket out loud;
# this one removes it from the arithmetic in silence, which is the quieter half of the same defect.
# Caught by `the buckets still sum to the header total (a close row)` and by `it names the closure
# instead, so nothing leaves the accounting in silence` in check-autonomy.sh, and by nothing else.
mut_LEDGER_close_bucket_unnamed() {
  sed -i '/ticket closure(s) recorded/d' "$1"
}

# `window_missions_stranded` goes back to the subtraction of unique counts. It answers the same
# number as the positive spelling on every window whose missions sit on ONE sha each — which is why
# both fixtures the field was born with (`winbroken`, `winwhole`) pass under it — and it answers
# ZERO on the one window the field exists for: a mission with rows on both shas is counted in each
# term and cancels itself out, so half the evidence of the verdict was bought on another kit
# version and the field that reveals exactly that says `broken: false`. Fail-open, and the judge
# reads the boolean. Caught by `guard: a mission straddling the kit change is stranded` in
# check-kaizen.sh, and by nothing else — the two older window assertions survive it by construction.
mut_LEDGER_stranded_by_subtraction() {
  sed -i 's@| ($window_rows | map(select(.kit_sha != ($shas\[-1\] // null))) | map(mission_key) | unique | length) as $stranded@| (($window_rows | map(mission_key) | unique | length) - ($window_rows | map(select(.kit_sha == ($shas[-1] // null))) | map(mission_key) | unique | length)) as $stranded@' "$1"
}

# The same defect one filter over — r1 finding #2 of the 2026-09-11 judge mission. The judge's own
# rows leave the AXIS (a row `sdd kaizen` wrote ABOUT a version is not an observation OF it), but
# they are LOCAL, so the shell `total=` had already counted them into the header. Deleting the line
# that names them puts the count back out of the arithmetic's reach: header 2, buckets 1, and
# nothing on screen saying where the row went. Caught by `the buckets still sum to the header total
# (a judge KAIZEN row)` and by `and it is named where the arithmetic can reach it` in
# check-autonomy.sh, and — measured, not assumed — also by the `differential: ...and the meta row is
# excluded by NAME on both sides` anti-vacuity floor in check-kaizen.sh, which pins the same
# sentence from the judge's side. Three assertions, two sensors, and nothing else.
mut_LEDGER_meta_bucket_unnamed() {
  sed -i '/row(s) written by the judge excluded from the axis/d' "$1"
}

# The OTHER half of that finding, and a mutant of its own because it breaks a different sentence:
# $local_total is what the "never part of the N counted above" line quotes to introduce the rows
# that truly left before the header ($foreign, $norepo). Dropping the judge rows from it makes that
# line name a number the header never printed — over a three-row ledger it read "never part of the
# 1" under a header of "2 row(s)", a subtraction no reader can make. Caught by `the outside group
# quotes the header total, judge row included`, and by nothing else.
mut_LEDGER_meta_off_the_local_total() {
  sed -i 's@| (length + $meta) as $local_total@| (length) as $local_total@' "$1"
}

# The JUDGE stops admitting the row, and it lands in `excluded.unrecognized` — the bucket the judge
# is told to read as a bug in the kit itself, so the runner ends up accusing itself of a row it
# wrote on purpose. Measured before the admission existed: `unrecognized: 1` over a ledger of four
# sessions and one recorded closure.
#
# ⚠️ It is ALSO the owner of the rubric assertions, and that is measured rather than assumed: the
# plan named a separate `phase_label` mutant for them, and the sabotage pass showed its kills are a
# strict SUBSET of this one's (both take the label off `refez`; only this one moves `unrecognized`).
# A mutant that kills nothing another does not is the redundancy CLAUDE.md says to remove rather
# than to write a probe for, so it is not in this catalogue.
# ⚠️ This comment used to end "caught by <two assertions> and by nothing else", and the claim was
# already false when it was written: the sabotage strips TWO events at once, so it kills ten
# assertions across check-kaizen.sh and check-autonomy.sh, not two. Measured while closing r1
# finding #9 of the 2026-09-11 judge mission — the same class of hand-written claim the three
# stale phrases of that finding were. The exclusivity it wanted belongs to the narrow mutants
# below, which strip ONE event and were measured one sabotage at a time.
mut_LEDGER_gate_pass_not_admitted() {
  sed -i 's@and (.event == "session" or is_escalation or is_gate_pass or is_close or is_manual)@and (.event == "session" or is_escalation)@' "$1"
}

# --- the three NARROW close mutants -----------------------------------------
# r1 finding #8 of the 2026-09-11 judge mission. Every mutant above that touches `is_close` strips
# it TOGETHER with `is_gate_pass`, so the assertions that killed them were killing the `gate_pass`
# half and saying nothing about the closure — and check-kaizen.sh had no close fixture at all. Three
# mutants, one per DEFINITION the closure passes through, because the three read three different
# populations and one regime certified the other two by silence (measured: the first draft of the
# fixture, with the close row sharing mission and sha with the sessions, survived all three).

# The closure leaves the judge's admission list ALONE, without `is_gate_pass` for company: the row
# the runner wrote on purpose lands in `excluded.unrecognized`, which agents/sdd-kaizen.md tells the
# judge to read as a bug in the kit itself. Caught by `guard: a close row is recognized, never
# counted as unrecognized` and `guard: a close row mints no version and no mission` in
# check-kaizen.sh, and by nothing else.
mut_KAIZEN_close_not_admitted() {
  sed -i 's@and (.event == "session" or is_escalation or is_gate_pass or is_close or is_manual)@and (.event == "session" or is_escalation or is_gate_pass or is_manual)@' "$1"
}

# `graded_row` admits the closure, so a mission whose ONLY row in the graded slice is its `sdd close`
# becomes a mission the slice bought and a detail cell with `sessions: 0` — the phantom clean grade
# that `LEDGER_gate_pass_mints_a_cell` already refuses for the sibling event, here through the door
# the closure opens. Only visible on the GRADED sha: off it, the row is not in the slice at all.
# Caught by `guard: a close row mints no version and no mission` and the floor beside it, in
# check-kaizen.sh, and by nothing else.
mut_KAIZEN_close_mints_a_mission() {
  sed -i 's@def graded_row: .event == "session" or is_escalation;@def graded_row: .event == "session" or is_escalation or is_close;@' "$1"
}

# `shas_in_file_order` admits the closure, so a `sdd close` written on a sha no session ever touched
# COINS A VERSION: `latest` slides onto a slice with zero sessions, `previous` slides one down, and
# `gate_KAIZEN` derives its expected sha from `latest.kit_sha` — a verdict already on disk stops
# satisfying the gate. That is the reachable world in the repo that builds the kit, where the sha
# advances between the session and the closure. Caught by `guard: a close row mints no version and
# no mission` in check-kaizen.sh, and by nothing else.
mut_KAIZEN_close_mints_a_version() {
  sed -i 's@def shas_in_file_order: map(select(.event == "session" or is_escalation))@def shas_in_file_order: map(select(.event == "session" or is_escalation or is_close))@' "$1"
}

# #153, the sixth event, in its two readers. Reader one forgets it: the row the runner wrote on
# purpose reads as a stray.
mut_AUTONOMY_manual_unrecognized() {
  sed -i 's@ or is_close or is_manual or is_codex_telemetry) | not;@ or is_close or is_codex_telemetry) | not;@' "$1"
}
# Reader two forgets it: `excluded.unrecognized` goes to 1, the field the judge reads as a kit bug.
mut_KAIZEN_manual_not_admitted() {
  sed -i 's@or is_gate_pass or is_close or is_manual)))) as \$all@or is_gate_pass or is_close)))) as $all@' "$1"
}
# The two ways a non-session row mints, each owned by one regime of the check-kaizen differential:
# a version (`latest` slides onto a sha no session touched) and a mission (counted in `missions`).
mut_KAIZEN_manual_mints_version() {
  sed -i 's@def shas_in_file_order: map(select(.event == "session" or is_escalation))@def shas_in_file_order: map(select(.event == "session" or is_escalation or is_manual))@' "$1"
}
mut_KAIZEN_manual_counts_mission() {
  sed -i 's@def graded_row: .event == "session" or is_escalation;@def graded_row: .event == "session" or is_escalation or is_manual;@' "$1"
}

# #153, the writer: `sdd note-manual` writes the note and NOT the row, and the phase done by hand is
# back to "never happened" for every reader of the ledger.
mut_RUN_manual_row_missing() {
  sed -i '/^cmd_note_manual() {/,/^}/ s@^  autonomy_manual_row "\$phase"$@  :@' "$1"
}
# The final review of the lot, reproduced: the writer moves the checkout to the mission branch and
# LEAVES the human there — on a merged mission, the spent branch. Caught by `note-manual returns
# the human to the branch they stood on, …` in check-autonomy.sh, its two `branch:` terms.
mut_RUN_manual_stays_on_mission_branch() {
  sed -i '/^cmd_note_manual() {/,/^}/ s@if \[ -n "\$home" \] && \[ "\$now" != "\$home" \]; then@if false; then@' "$1"
}
# The same footgun from a DETACHED HEAD (Codex review of PR #222): no branch name to go back to, so
# the commit is the way home. Caught by `note-manual from a detached HEAD returns the human to that
# commit, …` in check-autonomy.sh, its `branch:` and sha terms.
mut_RUN_manual_stays_when_detached() {
  sed -i '/^cmd_note_manual() {/,/^}/ s@elif \[ -z "\$home" \] && \[ -n "\$home_sha" \] && \[ -n "\$now" \]; then@elif false; then@' "$1"
}
# A merged mission is not told that its note lands where the base never looks. Same assertion, its
# first `warn:` term — the second world, one commit ahead, is the one that must stay silent.
mut_RUN_manual_merged_silent() {
  sed -i '/^cmd_note_manual() {/,/^}/ s@if \[ "\$merged" = 1 \]; then@if false; then@' "$1"
}
# #230: the `ok` stops reading what the writer published and claims the note again, over a mission
# with no checkpoint. Caught by `note-manual's ok says what the note writer did, …` in
# check-autonomy.sh, its first world (claimed:1, said:0).
mut_RUN_manual_ok_unread() {
  sed -i '/^cmd_note_manual() {/,/^}/ s@^  noted="\$CHECKPOINT_NOTE"$@  noted=committed@' "$1"
}
# The writer stops publishing one value, and the `ok` falls to the generic arm. Each is caught by
# its own world of the same assertion: no checkpoint, the refused rewrite, the plain commit.
mut_RUN_ck_note_none_unpublished() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ s@\[ -f "\$ck" \] || { CHECKPOINT_NOTE=none; return 0; }@[ -f "$ck" ] || return 0@' "$1"
}
mut_RUN_ck_note_failed_unpublished() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ { /^    CHECKPOINT_NOTE=failed$/d }' "$1"
}
mut_RUN_ck_note_committed_unpublished() {
  sed -i '/^checkpoint_note_intervention() {/,/^}/ { /^    CHECKPOINT_NOTE=committed$/d }' "$1"
}
# The command leaves the admission list and falls to the unlocked arm: it commits under a run.
mut_COORD_note_manual_unlocked() {
  sed -i 's@    boot|note-manual|install|@    boot|install|@' "$1"
}

# #153, the page: it reads sessions only, and a phase already recorded by hand is suggested forever.
mut_STATUS_manual_row_ignored() {
  sed -i '/^status_unrecorded() {/,/^}/ s@and (.event == "session" or .event == "manual"))@and (.event == "session"))@' "$1"
}
# #229, the machine: a mission this machine never opened a session of ran elsewhere, and the page
# goes back to asking "done by hand?" of every phase it passed. Caught by `a mission with no session
# in this machine's ledger ran elsewhere, and the page asks nothing` in check-gates.sh.
mut_STATUS_elsewhere_asked() {
  sed -i '/^status_unrecorded() {/,/^}/ { /^  grep -qxF + <<< "\$seen" || return 0$/d }' "$1"
}
# Presence read off the manual row too, not only a session: the row the hint makes the human write
# re-opens the question for every other phase. Same assertion, its manual-row world.
mut_STATUS_presence_counts_manual() {
  sed -i '/^status_unrecorded() {/,/^}/ s@| (.phase // empty), (select(.event == "session") | "+")@| (.phase // empty), "+"@' "$1"
}

# The rubric goes back to letting a recorded closure be the SUBJECT of a cell instead of a modifier
# of one. A group holding nothing but the closure falls through every arm of `phase_label` — no
# escalation, no retry, and `last | .gate` over an empty list is null, so the second conjunct of the
# third clause is false — and the `else` mints a phantom `ok`: a clean grade, `sessions: 0`,
# `cost_usd: 0`, for a phase the slice never saw, in the histogram the judge is told to cite first.
# It is reachable on EVERY run of the repo that builds the kit (each session commits, so the closure
# carries a `kit_sha` the failing session never had) and on any run whose failing session was
# written with a dirty kit. Anchored on the `select` and not on the `group_by` line above it, which
# this mission has already had to re-anchor three times: the smallest fragment that still names the
# sabotage. Caught by `a closure alone in a slice mints no cell` and `and the session that shares
# the slice is still graded` in check-kaizen.sh, and by nothing else.
# The closure goes back to being asked as SET MEMBERSHIP instead of as a position — the form the
# mission shipped and the review reproduced end to end. The ledger is append-only and the rubric
# groups over the whole life of a (repo, mission, phase), so one recorded closure then outvotes
# every failing session AFTER it, for ever: QA closes for free, the REVIEW round reopens it, three
# more QA sessions fail at US$ 21 and none passes, and the rubric reads `leve` where it has to read
# `refez`. All on one kit_sha, which is the normal case in a target repo. Caught by `a closure does
# not outvote the sessions that came after it` in check-kaizen.sh, and by nothing else — the two
# floors beside it stay green under this sabotage, which is what makes it the owner of that one.
mut_LEDGER_gate_pass_membership_not_position() {
  sed -i 's@| (.event == "session" and .gate != "pass")))@| .gate) != "pass" and (map(select(is_gate_pass)) | length) == 0)@' "$1"
  sed -i 's@or ((map(select(.event == "session" or is_gate_pass)) | last$@or ((map(select(.event == "session")) | last@' "$1"
}

mut_LEDGER_gate_pass_mints_a_cell() {
  sed -i 's@| map(select((map(select(.event == "session" or is_escalation)) | length) > 0))@@' "$1"
}

# The other half of the same sentence, one level up from the cell: the version AXIS. Unfiltered,
# `shas_in_file_order` lets a closure mint a `kit_sha` that observed nothing — and in the repo that
# BUILDS the kit that is the normal case, because every session commits and the sha advances
# between the phase whose gate failed and the lap that closes it for free. `latest` then points at
# a slice with zero sessions, `previous` slides back one, and `guard.degenerate_axis` flips, which
# silences the one sentence that explains why `indeterminado` is correct here. Downstream
# `gate_KAIZEN` derives its expected sha from `latest.kit_sha`, so a verdict already written stops
# satisfying its gate — a phase no session can satisfy. Caught by the DIFFERENTIAL assertion
# `a closure on a sha of its own changes nothing about the axis` in check-kaizen.sh; the floor
# beside it stays green under this sabotage, which is what makes that one the owner.
# The closure counted as a SESSION in the per-cell tally: a phase that bought one session is
# reported as two, in the very cell the judge cites first. It survived until r2 because the
# assertion that says "the recorded fact moves the label and NOTHING else" compared ten hand-picked
# SLICE-level keys and left `.latest.detail` out entirely — an assertion affirming more than it
# measured. Caught by that same assertion now that `detail` is in its shape.
mut_LEDGER_gate_pass_counted_as_session() {
  sed -i 's@sessions: (map(select(.event == "session")) | length),@sessions: (map(select(.event == "session" or is_gate_pass)) | length),@' "$1"
}

mut_LEDGER_gate_pass_mints_a_version() {
  sed -i 's@map(select(.event == "session" or is_escalation))$@map(select(true))@' "$1"
}

# `sdd retry` is the third writer of the six count fields and the last one without an assertion.
# Unguarded, its REVIEW photograph runs for every phase — and `review_rounds_on_disk` prints `0`
# rather than nothing, so the row is never merely odd: on a mission with a round already on disk a
# `sdd retry DOCS` is born claiming `rounds_before: 1`, a count that phase never had, feeding the
# judge's `rounds_after > rounds_before` arithmetic. The anchor is the comment line above the guard
# because the guard itself is byte-identical to cmd_run's (bin/sdd:4361), and a `perl -0` without
# /g would have silently sabotaged the sibling and concluded about the wrong function. Caught by
# `and its row carries all six count fields as null` in check-autonomy.sh.
mut_RUN_retry_photographs_every_phase() {
  perl -0pi -e 's/# sit outside of: the photograph belongs here for the same reason it belongs in cmd_run\.\n  if \[ "\$phase" = "REVIEW" \]; then review_before="\$\(review_rounds_on_disk\)"; fi/# sit outside of: the photograph belongs here for the same reason it belongs in cmd_run.\n  review_before="\$(review_rounds_on_disk)"/' "$1"
}

# The EXEC half of the same door, and it fails in the same direction: `checkpoint_tally` always
# tallies, so an unguarded photograph writes `pending_before: 0` onto a non-EXEC row — a zero that
# reads as "a session that ran and advanced nothing" instead of "this phase has no increments".
# Same assertion owns it, because the assertion reads all six fields at once: one row, one contract.
mut_RUN_retry_exec_photographs_every_phase() {
  perl -0pi -e 's/  if \[ "\$phase" = "EXEC" \]; then exec_before="\$\(checkpoint_tally \| cut -f1\)"; fi\n  # `sdd retry REVIEW`/  exec_before="\$(checkpoint_tally | cut -f1)"\n  # `sdd retry REVIEW`/' "$1"
}

# The inline retry stops overwriting the first pass's gate verdict. The retry that PASSES then
# leaves `gate_failed[$phase]` at 1, and the next lap's gate_pass_rows writes a `gate_pass` row
# claiming the phase closed WITHOUT a session — about a phase that closed with the very retry
# sitting one row above it in the same ledger. Permanent, in an append-only file, and it feeds both
# `phase_label` and the `$closed` count. Every other inline-retry fixture in the suite ends on a
# retry that FAILS, where this sabotage is invisible; caught by `the phase whose inline retry
# passed gets no closure row` in check-autonomy.sh, and by nothing else.
mut_RUN_inline_retry_keeps_the_failed_verdict() {
  perl -0pi -e 's/    gate_failed\["\$phase"\]="\$\( \[ "\$gate_rc2" -eq 0 \] && echo 0 \|\| echo 1 \)"\n//' "$1"
}

# ---------------------------------------------------------------------------
# 20260901-o-revisor-so-acha — the row says how many turns it spent, and the
# mission line says what the review LOOP cost.
# ---------------------------------------------------------------------------
# `turns` leaves the row. The writer keeps its `--arg` (jq accepts unused ones, so this compiles
# and the harness cannot dismiss it as broken) and simply stops emitting the field, which is the
# exact shape `mut_LEDGER_progress_not_written` sabotages one screen up. Every row is then back to
# money alone — and money alone cannot tell a phase that got cheaper by spending fewer turns from
# one that got cheaper by luck, which is the whole reason the field exists. Caught by `a session
# row carries the turns the session spent` in check-autonomy.sh, which reads `null` against the
# `7` its stub put in the stream.
mut_LEDGER_turns_not_written() {
  sed -i '/^      turns: (\$turns/d' "$1"
}

# The frontier of the review loop goes: every EXEC session of the mission joins it, not just the
# ones AFTER the first round. The cell then reports work the review never caused — on the fixture,
# US$ 20.00 (91%) where the honest reading is 16.00 (73%) — and the metric of this very mission
# would congratulate itself for the EXEC sessions that built the thing. Caught by `the review loop
# counts REVIEW and the EXEC sessions after it, never the EXEC before` in check-autonomy.sh, whose
# other half (the twin ledger with no round at all) is blind to this one on purpose: it pins the
# opposite direction.
mut_AUTONOMY_review_loop_counts_every_exec() {
  sed -i 's@(\.value\.phase == "EXEC" and \.key > \$fr)@.value.phase == "EXEC"@' "$1"
}

# The frontier of the review loop goes back onto the COMPARABLE subset: a non-comparable round has
# no REVIEW row to index, `$fr` reads null and the whole cell VANISHES from a mission that laced —
# the metric the janela-4 verdict quotes, sub-reporting exactly what it exists to count. Caught by
# `the review loop cell is the same whether the round was comparable or not` in check-autonomy.sh
# (`dirty:none` against `dirty:review loop US$ 16.00 (80%)`), and by its twin `a mission that laced
# on a dirty kit still prints the cell`.
mut_AUTONOMY_review_loop_frontier_comparable() {
  sed -i 's@(\$every | map(\.phase) | index("REVIEW")) as \$fr@(map(.phase) | index("REVIEW")) as $fr@' "$1"
}

# The percentage denominator goes back to the comparable `$cost` while the numerator stays on every
# session: two populations in one fraction, which is how a cell reads 160%. NOT cosmetic — the
# number is a share, and a share of the wrong whole is a wrong number, not a rounding. Caught by
# `the review loop cell is the same whether the round was comparable or not`, which reads
# `dirty:review loop US$ 16.00 (160%)` under this mutant.
mut_AUTONOMY_review_loop_denominator_split() {
  sed -i '/^cmd_autonomy()/,/^}/ s@if \$whole > 0 and (\$every | codex_unknown_cost_count) == 0 then " (\\((\$loop \* 100 / \$whole) | round)%)"@if $cost > 0 and ($every | codex_unknown_cost_count) == 0 then " (\\(($loop * 100 / $cost) | round)%)"@' "$1"
}

# Not a gate: the REVIEW session is told to fix in place again. The whole contract of this mission
# travels in ONE sentence of the boot prompt — nothing in `gate_REVIEW`, `current_phase()` or the
# checkpoint parser changed, so this line is the entire mechanism, and a runner that lost it goes on
# passing every gate while paying for the loop the split removed. The agent file would still say
# "you do not fix", which is the expensive shape: two instructions disagreeing inside one session.
# Caught by `the REVIEW boot prompt sends findings to R increments and never fixes in-session` in
# check-dry-run.sh, whose second half reads the ABSENCE of this exact sentence.
#
# Anchored on the FUNCTION range and not on the indentation of the arm: `phase_agent` and
# `phase_model` carry a `REVIEW)` line each, one of them a keystroke away from this one, and a
# whitespace-anchored pattern that drifted would sabotage the wrong arm while still looking applied.
mut_RUN_review_fixes_inline() {
  sed -i '/^phase_task()/,/^}/ s@^\( *REVIEW).*printf .%s.n. \).*$@\1"review and fix, INSIDE this session, until every criterion is Grade A" ;;@' "$1"
}

# Not a gate either: the guard that says whether the sentence above was OBEYED goes blind. The
# mutant returns on the function's own first line, so all three call sites keep calling it and the
# runner keeps working — it just never notices a reviewer that fixed in place. That is the whole
# failure mode this instrument exists for: the contract lives in a prompt, and a prompt is a
# request, so the only thing that can say a round honoured it is the journal line.
#
# `return 0` in place of the phase test, and not a deleted call site: a deleted call would measure
# one of the three doors, and each door already has a probe of its own (the sabotage pass that found
# the cmd_retry door missing one is written up in check-autonomy.sh). This kills the DEFINITION, so
# it is the four regimes together that answer. Caught by `a REVIEW session that edited code outside
# the mission directory is logged REVIEW-EDITED-CODE` — since the hat's boundary, its successor `a REVIEW session that edited code outside its writes: is logged HAT-CROSSED, and the line stops`, plus the `hat:` probes.
mut_RUN_review_scope_blind() {   # since the hat's boundary: every path reads as inside its hat
  sed -i '/^hat_path_allowed() {/,/^}/ s@^  \[ -n "\$globs" \] || return 0$@  return 0@' "$1"
}

# The guard above, still firing, still logging — and now NOISE. `$HANDOFF_DIR` goes back to being
# matched verbatim, which is how it was written until the QA of 20260901-o-revisor-so-acha
# reproduced it: the key arrives from the target repo's config exactly as a human typed it, and
# `docs/handoffs/` makes the allowlist pattern `docs/handoffs//<mission>/*`, matching no path git
# ever prints. Every healthy round then reports its OWN report as code, which is worse than a
# silent guard: a warning that fires when nothing is wrong teaches its only reader to scroll past
# the one time something is. Caught by `a trailing slash in HANDOFF_DIR does not turn a healthy
# round into a warning` in check-autonomy.sh — the regime whose config carries the slash.
#
# Anchored on the FUNCTION range, like its siblings: the same trim is spelled elsewhere in this
# runner, and a pattern that drifted would sabotage a path expression somewhere else while still
# looking applied. Re-anchored in 20261003-lote-3-a-catraca-desce (issue 127): the slash is trimmed
# ONCE, where load_config normalises the path keys, and hat_expand substitutes the value as it is —
# with the trim still in hat_expand this mutant was not caught.
mut_RUN_review_scope_handoff_dir_verbatim() {   # since issue 127: load_config keeps the slash
  sed -i '/^load_config() {/,/^}/ s@^    while \[ "\${_pv%/}" != "\$_pv" \]; do _pv="\${_pv%/}"; done$@    :@' "$1"
}

# The path keys go back to raw (issue 127): load_config validates them and then hands the CALLER's
# spelling to the rest of the runner, so `./TODO.md` becomes the writes: glob `./TODO.md`, which
# matches no path git reports — a false hat-crossed on the target's line. Caught by the `path key
# <KEY>: ./<x> is normalized` assertions of check-gates.sh.
mut_RUN_config_path_keys_raw() {
  sed -i '/^load_config() {/,/^}/ s|^    printf -v "\$_pk" .%s. "\$_pv"$|    :|' "$1"
}

# The path keys go unvalidated: `TODO_FILE='*'` builds the glob `*` in HAT_WRITES_BASE and every hat
# may write bin/sdd — the fail-open of issue 127. Caught by the four `path key <KEY>: ... is refused
# by name` assertions of check-gates.sh.
mut_RUN_config_path_keys_unvalidated() {
  sed -i '/^load_config() {/,/^}/ s|^    adr_dir_ok "\$_pv" \\$|    true \\|' "$1"
}

# The same noise, reached from the OTHER side of the same match — and this time it is git writing
# the string, not a human writing the config key. Dropping `-c core.quotePath=false` restores git's
# default, under which a tracked path holding one byte outside ASCII comes back C-quoted and
# octal-escaped; it opens with a `"`, matches no arm of the allowlist, and an artifact the round
# wrote inside its OWN mission directory — a report named in pt-BR, in a repo whose OUTPUT_LANG is
# pt-BR — is reported as code on a healthy round. Caught by `a mission-directory file whose name is
# not ASCII is not flagged HAT-CROSSED` in check-autonomy.sh — regime 6, whose fixture pins
# core.quotePath on so the venom does not depend on the reader's ~/.gitconfig.
#
# Anchored on the FUNCTION range for its sibling's reason: `git -C "$REPO_ROOT" diff` is a shape
# this runner writes in several places, and a pattern that drifted would sabotage one of those
# while still looking applied. Since issue #51 the range is hat_diff_names, the ONE definition both
# halves of the guard read — the reflog window (which regime 6 now walks) and the range-diff
# fallback — so sabotaging it sabotages both, and neither can keep the flag while the other loses it.
mut_RUN_review_scope_quotepath_default() {   # since the hat's boundary: the diff half of hat_guard_check
  sed -i '/^hat_diff_names() {/,/^}/ s@ -c core\.quotePath=false diff --name-only @ diff --name-only @' "$1"
}

mut_RUN_hat_rename_detection() {
  sed -i '/^hat_diff_names() {/,/^}/ s|diff --name-only --no-renames|diff --name-only|' "$1"
}
mut_RUN_hat_staged_rename_before() {
  sed -i '/^hat_guard_arm() {/,/^}/ s@hat_status_lines "\$REPO_ROOT" --no-renames@hat_status_lines@' "$1"
}

mut_RUN_hat_staged_rename_after() {
  sed -i '/^hat_guard_check() {/,/^}/ s@hat_status_lines "\$REPO_ROOT" --no-renames@hat_status_lines@' "$1"
}

# The guard above, firing correctly — and taking the runner down with it. `pipeline_log_line` ends
# in a redirection, and under `set -e` a redirection that fails kills the shell where it happens:
# with `.sdd/logs/<mission>/pipeline.log` unwritable (a chmod, a read-only mount, a full disk), the
# journal call that three pages of this kit describe as "warns and records; stops nothing" becomes
# the place the run dies. This restores that: the write goes back to being unguarded and the
# announcement branch is left unreachable, which is byte for byte the world measured before the fix
# — `sdd run` died on run_phase's OWN session line, one caller before the scope guard, rc 1 and no
# ledger row. Caught by `the scope guard warns without stopping the line when the pipeline log
# cannot be written` in check-autonomy.sh — regime 7, whose floor `armed:1` proves the venom is on.
#
# Anchored on the FUNCTION range like the scope guard's siblings: `mkdir -p "$(dirname …)"` is a
# shape this runner writes in several places, and a pattern that drifted would sabotage one of
# those while still looking applied.
mut_RUN_journal_write_stops_the_line() {
  # ⚠️ The anchor moved with r3 finding #1: `2>/dev/null` now stands to the LEFT of the `>>`, and
  # this pattern was written against the old order. It ROTTED silently — sed matched nothing, the
  # mutant applied nothing — and was caught by re-applying every catalogue entry after the edit,
  # never by reading it. A neighbour's anchor is what a line rewrite breaks first.
  sed -i '/^pipeline_log_line()/,/^}/ s@ 2>/dev/null >> "\$PIPELINE_LOG" || {@ >> "$PIPELINE_LOG"; true || {@' "$1"
}

# r3 finding #1 of `20260901-o-revisor-so-acha`. `2>/dev/null` goes back to the RIGHT of the `>>`,
# which is where it was written: bash applies redirections LEFT TO RIGHT, so the failed `open` of
# the append complains to an fd 2 that has not been redirected yet. The curated one-shot still
# fires — what comes back beside it is the shell's own `Permission denied`, once per line, in the
# operator's channel. Caught by `neither journal writer leaks a raw redirection error when its file
# cannot be written` in check-autonomy.sh, regime 8, whose floors `jarmed:1 larmed:1` prove the
# venom is on and whose `journal:1 ledger:1` prove both writers were reached.
#
# TWO ENTRIES AND NOT ONE, because the assertion is one and speaks about BOTH writers: a single
# mutant reverting both halves would score the same point for either of them, and half a fix would
# still look caught. This pair is the "one mutant per half of the assertion" rule — measured, they
# report `raw:2` and `raw:1` respectively, so the two halves are told apart by the sensor as well.
#
# Anchored on the FUNCTION range like the scope guard's siblings: `printf '%s\n'` followed by an
# appending redirection is a shape this runner writes in several places, and a pattern that drifted
# would sabotage one of those while still looking applied.
mut_RUN_journal_raw_redirection_error() {
  sed -i '/^pipeline_log_line()/,/^}/ s@ 2>/dev/null >> "\$PIPELINE_LOG" || {@ >> "$PIPELINE_LOG" 2>/dev/null || {@' "$1"
}

mut_RUN_ledger_raw_redirection_error() {
  sed -i '/^autonomy_append()/,/^}/ s@ 2>/dev/null >> "\$file" || {@ >> "$file" 2>/dev/null || {@' "$1"
}

# The `$meta` split goes back to reading the phase alone, so a row carrying `phase:"KAIZEN"` with an
# event this reader does not know is filed as a legitimate judge session and leaves the list before
# `is_unrecognized` can see it — while `kaizen_series`, which derives its own $meta from rows already
# admitted BY EVENT, files the same row under `excluded.unrecognized`. Two readers, one file,
# opposite answers, with the human view hiding the malformed row. Caught by "the two readers classify
# the malformed judge row the same way" in check-autonomy.sh.
mut_AUTONOMY_meta_ignores_event() {
  sed -i 's@^    def is_meta: type == "object" and .phase == "KAIZEN" and (is_unrecognized | not);$@    def is_meta: type == "object" and .phase == "KAIZEN";@' "$1"
}

# The by-mission cell goes back to summing comparable sessions alone, so the money `sdd close`
# recorded on the close row is never spent by the view D12 reads US$-per-merged-PR off. Caught by
# "the mission line spends the same closure money" in check-autonomy.sh.
mut_AUTONOMY_mission_drops_close_money() {
  sed -i '/| ((map(.cost_usd \/\/ 0) | add)$/,/| \$closerows | map(select(mission_key == \$k)) | map(.cost_usd \/\/ 0) | add \/\/ 0)) as \$cost$/ s@^                 + ((.\[0\] | mission_key) as \$k$@                 + (0 as $k@' "$1"
}

# The kit_sha cell drops the same term, so the two groupings of one population disagree about the
# money — the divergence the header comment of cmd_autonomy names check-autonomy.sh as the guard
# against. Caught by "the version line spends the closure money" in check-autonomy.sh.
mut_AUTONOMY_version_drops_close_money() {
  sed -i 's@^                  | \$closerows | map(select(.kit_sha == \$k)) | map(.cost_usd \/\/ 0) | add \/\/ 0)) as \$cost$@                  | [] | map(.cost_usd // 0) | add // 0)) as $cost@' "$1"
}

# The remainder is pinned to zero, so a closure whose mission (or kit_sha) has no comparable session
# has its money land on no line at all in the view that cannot attribute it — `unrecognized` with the
# alarm switched off, in dollars, and the two views stop totalling the same number. Caught by "the
# money adds up the same however the rows are grouped (a closure on neither key)" in check-autonomy.sh.
mut_AUTONOMY_close_remainder_silent() {
  sed -i 's@^    | (\$close_total - \$close_attributed) as \$close_unattributed$@    | 0 as $close_unattributed@' "$1"
}

# `any(. == $k)` goes back to `index($k)`, which on an array-of-arrays searches for a SUBSEQUENCE and
# answers null for a key that is plainly present — so every closure reads as unattributed on the
# by-mission side, printed on the line AND claimed as a remainder beside it. A real regression,
# introduced and measured while the remainder was being written: US$ 8.00 against US$ 5.00. Caught by
# "the money adds up the same however the rows are grouped (a closure on neither key)".
mut_AUTONOMY_close_key_subsequence() {
  sed -i 's@^       then (\$closerows | map(select(mission_key as \$k | \$printed_missions | any(. == \$k))))$@       then ($closerows | map(select(mission_key as $k | $printed_missions | index($k) != null)))@' "$1"
}

# --- ADR traceability -------------------------------------------------------------------------
# The back-link is the half of the pair that tells the RIGHT ADR from any real one: an `adr:`
# pointing at an existing file is satisfied by EVERY existing file, which is precisely the vault
# note that started this mission — the number was real and belonged to another decision. Blind,
# `sdd adr check` certifies a mission wired to somebody else's ADR.
mut_ADR_backlink_blind() {
  sed -i '/^adr_check_link() {/,/^}/ s@if \[ "$ADR_LINK_VALUE" != "$rel" \]; then@if false; then@' "$1"
}

# The id is read from the FILE NAME and never from the title, because the two dialects on disk
# disagree about the title and agree about the name. With the pattern gone, `adr: docs/adr/notes.md`
# reads as a legal ADR and the number the whole mechanism exists to allocate stops being required.
mut_ADR_number_mismatch_blind() {
  sed -i '/^adr_check_link() {/,/^}/ s@if ! grep -qE "$ADR_FILE_RE" <<< "$base"; then@if false; then@' "$1"
}

# A bare `ADR NNNN` inside a SpecKit spec is a CLAIM — that tree carries `**ADR**:` lines, so a
# spec citing a number asserts that number is the decision behind it. Blind, the check certifies a
# spec built on an ADR that does not exist, which is the vault note of 2026-08-25 with the file
# missing instead of taken. The same citation in a handoff stays a COUNT, and the probe pair that
# holds the asymmetry is differential — whichever side drifts turns red.
mut_ADR_bare_number_blind() {
  sed -i '/^adr_check_repo() {/,/^}/ s@ADR \[0-9\]{4}@ADR NEVER@g' "$1"
}

# `set -C` is O_EXCL, and it is the one line in this whole family that MAKES a state instead of
# reporting on one: create-and-truncate as a single syscall, so two writers racing for the same
# number get one file and one error rather than two files and a silent overwrite. Without it
# `sdd adr new` truncates whatever already carries the path it picked — an accepted decision
# replaced by an empty stub, and no gate anywhere reads the bytes of an ADR.
mut_ADR_alloc_no_excl() {
  sed -i '/^adr_reserve() {/,/^}/ s@( set -C; : > "$1" )@( : ; : > "$1" )@' "$1"
}

# Without these reads, an unmerged ref or an uncommitted file in another worktree can hold the
# same number the allocator hands out. The source message explains why the next id jumped.
mut_ADR_alloc_refs_unread() {
  sed -i '/^adr_next_id() {/,/^}/ s@< <(git -C "\$root" for-each-ref .*$@< <(:)@' "$1"
}
mut_ADR_alloc_worktrees_unread() {
  sed -i '/^adr_next_id() {/,/^}/ s@< <(git -C "\$root" worktree list .*$@< <(:)@' "$1"
}
mut_ADR_alloc_source_unnamed() {
  sed -i '/^adr_new() {/,/^}/ s@^    adr_info "id .* >&2$@    :@' "$1"
}

# PLAN is the ONE phase that can refuse an undecided `adr:`, because it is the one phase with a
# human in the room. Blind, `block` is a config key that reads as set and asks nothing — the label
# without the artifact behind it, which is what principle 1 of CLAUDE.md forbids.
mut_PLAN_adr_check_ignored() {
  sed -i '/^gate_PLAN() {/,/^}/ s@^  adr_gate_verdict plan || return 1$@  :@' "$1"
}

# `TBD` and `none` are NOT the same state: `none` is a decision written down, `TBD` is the absence
# of one. Collapsed, every mission the planner left mid-grill walks past the gate that exists to
# catch exactly that — and the untouched template placeholder walks past with it.
# The anchor is the case ARM of adr_check_mission, which reads in bin/sdd exactly as:
#     TBD|\<*)
# — a literal `TBD`, the alternation bar, a backslash-escaped `<` and a `*`, closing paren. Every
# other mutant in this block anchors on ordinary code; this one cannot, so the fragment is written
# out here. Reformat that arm and the anchor stops matching — loudly, through the `cmp` guard in
# run_mutant, never silently, but the reader still needs to know what to preserve.
mut_PLAN_adr_tbd_accepted() {
  sed -i '/^adr_check_mission() {/,/^}/ s@^    TBD|\\<\*)$@    never-matches)@' "$1"
}

# EXEC asks the one thing PLAN cannot: the ADR was on disk when the human approved the plan and is
# not on disk now. Blind, an ADR deleted or renamed after approval leaves the pipeline running
# against a decision that no longer exists, and nothing anywhere reads it again.
mut_EXEC_adr_drift_blind() {
  sed -i '/^gate_EXEC() {/,/^}/ s@^  if ! adr_gate_verdict exec; then$@  if false; then@' "$1"
}

# `warn` that says nothing is `off` with a config key that reads as set — the label without the
# artifact, which principle 1 of CLAUDE.md refuses. The row is the only thing that makes a repo's
# migration countable: without it, "we are on warn and it is quiet" and "we are on warn and nobody
# is looking" are the same sentence.
mut_RUN_adr_warn_silent() {
  sed -i '/^cmd_run() {/,/^}/ s@^        autonomy_degraded_row "adr-check" "EXEC" .*@        :@' "$1"
}

# adr_declare picks the dialect from what is on DISK and adr_spec_link is the reader of the same
# rule. Blind to the frontmatter half, `sdd adr new --spec` writes `adr:` into a spec.md, says "now
# declares it", and the scan counts that very file under "carry no ADR line" — the two-way check
# never runs, and it comes out as an `info` instead of a FAIL. Measured 2026-09-17, which is why
# the probe that catches this is the FAILING half of the pair and not the count.
mut_ADR_spec_dialect_blind() {
  sed -i '/^adr_spec_link() {/,/^}/ s@^  if \[ "$(head -n 1 "$f" 2>/dev/null)" = '"'"'---'"'"' \] && frontmatter_has "$f" adr; then$@  if false; then@' "$1"
}

# The two counters are the migration instrument: `adr: none` is a decision ADR_CHECK=block ACCEPTS
# and absent/empty/TBD is what it REFUSES. Lumped back into one number, `sdd adr check` answers a
# question the gate does not ask — rc 0 and "counted and not failed" over a corpus the PLAN gate
# sends back to PLAN, which is how this kit flipped its own key and nothing said so.
mut_ADR_undecided_lumped() {
  sed -i '/^adr_check_repo() {/,/^}/ s@^        none) n_none=$((n_none + 1)); continue ;;$@        none) n_undecided=$((n_undecided + 1)); continue ;;@' "$1"
}

# `--phase` is read by adr_check_mission alone. Accepted and discarded, `sdd adr check --phase plan`
# prints a whole-repo report that reads as an answer about a phase — a flag that does nothing is the
# one nobody notices, and the rc it returns is shared with a real violation.
mut_ADR_phase_scope_ignored() {
  sed -i 's@^      \[ -z "$phase" \] || \[ -n "$mission" \] \\$@      [ -z "$phase" ] || [ -n "$phase" ] \\@' "$1"
}

# --- ADR: the four the Codex review of PR #45 found -------------------------------------------
# ADR_DIR builds a hat's `writes:` glob, so it decides where a session may write. Back to a LIST of
# refused values, `../escaped` is accepted and the allocator writes above REPO_ROOT, past
# hat_guard_check — the guard that named only `/` while the property was "stays inside the repo".
mut_ADR_dir_escapes_repo() {
  sed -i "/^adr_dir_ok() {/,/^}/ s@^      ''|\.|\.\.) return 1 ;;\$@      '') return 1 ;;@" "$1"
}

# An id is unique inside the namespace that allocates it. Checking only the basename, a link to
# `elsewhere/0001-x.md` satisfies both directions while the scan counts zero ADRs in ADR_DIR — and
# the next allocation mints a second 0001. This mission's own Gemba, inside the mechanism.
mut_ADR_link_outside_namespace() {
  sed -i '/^adr_check_link() {/,/^}/ s@^  if \[ "$dir" != "${ADR_DIR%/}" \]; then$@  if false; then@' "$1"
}

# The reservation is the only irreversible step and it runs first, so a failed declaration has to
# undo it. Without the rollback the ADR stays on disk pointing one way and the retry advances the
# id — every attempt burning a number adr_next_id will never hand out again.
mut_ADR_no_rollback_on_declare_fail() {
  sed -i '/^adr_new() {/,/^}/ s@^  trap .adr_allocation_rollback .* EXIT$@  :@' "$1"
}

mut_ADR_rollback_removes_published() {
  sed -i '/^adr_allocation_rollback() {/,/^}/ s@^    if adr_spec_link "\$spec".*return 0; fi$@    :@' "$1"
}

mut_ADR_alloc_unlocked() {
  sed -i '/^adr_new() {/,/^}/ s@flock -x "\$adr_lock_fd"@true@' "$1"
}
mut_ADR_alloc_worktree_lock() {
  sed -i '/^adr_new() {/,/^}/ s@>>"\$common/sdd-adr-allocation.lock"@>>"$root/.sdd/adr-allocation.lock"@' "$1"
}
mut_ADR_alloc_shared_lock() {
  sed -i '/^adr_new() {/,/^}/ s@flock -x "\$adr_lock_fd"@flock -s "$adr_lock_fd"@' "$1"
}

# The preflight exists to answer "will the phases run here?" before a session is paid for. Reading
# $ADR_CHECK raw instead of through the shared validator, it certifies `ADR_CHECK=bogus` with
# `no finding` and ends `preflight ok`, while gate_PLAN refuses the same value with rc 2.
mut_ADR_preflight_skips_validation() {
  sed -i '/^cmd_preflight() {/,/^}/ s@^  adr_mode >/dev/null 2>&1 || adr_rc=$?$@  adr_rc=0@' "$1"
}

# ADR_DIR goes into `$ADR_DIR/**` and hat_path_allowed reads that as a shell GLOB. Without the
# character allowlist, `ADR_DIR=*` builds `*/**` and widens a hat's write scope to most of the
# repo — and hat_guard_check, reading the same matcher, never notices. CWE-863.
mut_ADR_dir_glob_chars() {
  sed -i '/^adr_dir_ok() {/,/^}/ s@^      \*\[!A-Za-z0-9._-\]\*) return 1 ;;$@      @' "$1"
}

# The spelling and the filesystem are different questions. Without the physical containment check,
# a symlinked component of ADR_DIR puts the allocator outside REPO_ROOT while every lexical test
# passes — `ok docs/adr/0001-….md reserved`, bytes somewhere else entirely.
mut_ADR_dir_symlink_escape() {
  sed -i '/^adr_new() {/,/^}/ s@^  adr_dir_contained "$root" "${ADR_DIR%/}" \\$@  true \\@' "$1"
}

# --- ADR: the value as the author wrote it (issue #50) ----------------------------------------
# `**Spec:** <path>` closes the bold AFTER the colon. With ADR_LINK_POST reading only the `**` before
# it, the value comes out as `**` and every such ADR fails the back-link with "points somewhere
# else" — a paid round for a spelling nobody got wrong.
mut_ADR_link_bold_colon_blind() {
  sed -i '/^ADR_LINK_POST=/ s@:(\\\*\\\*)?\[@:[@' "$1"
}

# A path in a code span is the path it carries. Kept, the backticks travel into the comparison and
# `` `docs/…/00-missao.md` `` is "somewhere else" than the mission it names.
mut_ADR_link_backtick_kept() {
  sed -i '/^adr_link() {/,/^}/ s@^  ADR_LINK_VALUE="${ADR_LINK_VALUE#\\`}"; ADR_LINK_VALUE="${ADR_LINK_VALUE%\\`}"$@  :@' "$1"
}

# "Not a path" before the comparison. Widened to every value, a bare word or an empty value falls
# through to "points somewhere else … fix whichever side is wrong", when only one side is a claim.
mut_ADR_link_not_path_generic() {
  sed -i '/^adr_check_link() {/,/^}/ s@^    \*/\*) ;;$@    *) ;;@' "$1"
}

# The chmod of adr_declare goes back to `|| true`, one mutant per rewrite site: a userland without
# `chmod --reference` leaves the spec 0600 behind the temporary and the declaration says nothing
# (issue #199). Caught by R38 of check-adr.sh — the frontmatter probe for the first, the `**ADR**:`
# probe for the second.
mut_ADR_declare_chmod_silent_frontmatter() {
  sed -i '/^adr_declare() {/,/^}/ s@^      || warn "adr_declare: could not keep the mode of .*$@      || true@' "$1"
}
mut_ADR_declare_chmod_silent_speckit() {
  sed -i '/^adr_declare() {/,/^}/ s@^    || warn "adr_declare: could not keep the mode of .*$@    || true@' "$1"
}
# The other direction: the warning fires on EVERY declaration, the chmod that worked included — one
# mutant per rewrite site, like the pair above, so each site's "works" probe proves it is load-
# bearing on its own. The shim probes stay green (they only ask that the warning appear); the
# probe of a chmod that WORKS on that site's layout is the one that dies, which is why R38 has them.
mut_ADR_declare_chmod_warns_always_frontmatter() {
  sed -i '/^adr_declare() {/,/^}/ s@^    chmod --reference="\$spec" "\$tmp" 2>/dev/null \\$@    { chmod --reference="$spec" "$tmp" 2>/dev/null; false; } \\@' "$1"
}
mut_ADR_declare_chmod_warns_always_speckit() {
  sed -i '/^adr_declare() {/,/^}/ s@^  chmod --reference="\$spec" "\$tmp" 2>/dev/null \\$@  { chmod --reference="$spec" "$tmp" 2>/dev/null; false; } \\@' "$1"
}

# Gap 3 of portability: the TEST_CMD inherits the runner's stdin again. A bare `vitest` reads a
# terminal as "interactive" and turns watch mode on, and the gate hangs with no rc from any `sdd run`
# typed at a terminal. Caught by the preflight probe that FEEDS a line and demands it never arrive.
mut_RUN_check_cmd_stdin_inherited() {
  sed -i '/^run_check_cmd() {/,/^}/ s@ ) </dev/null >"$logfile" 2>&1 || rc=$?$@ ) >"$logfile" 2>\&1 || rc=$?@' "$1"
}

# Each coordination mutant changes executable code, and check-coordination.sh asserts the
# corresponding refusal/lifetime result before releasing its deterministic child barrier.
mut_COORD_admission_missing() {
  sed -i 's%^  coordination_enter "$@" || admission=$?$%  COORDINATION_ADMITTED=1%'  "$1"
}

mut_COORD_busy_no_gates_unnamed() {
  sed -i '/^main() {/,/^}/ s/^      printf .*sdd status <mission> --no-gates reads the mission off the disk.*$/      :/' "$1"
}

mut_COORD_linker_unlocked() {
  sed -i '/^coordination_enter() {/,/^}/ s@|link-agents|plan-anchors)@|plan-anchors)@' "$1"
}

mut_COORD_health_wrong_tree() {
  sed -i 's@root="$(health_kit_root)"@root="$(git rev-parse --show-toplevel)"@' "$1"
}

mut_COORD_worktrees_share_lock() {
  sed -i '/^coordination_paths()/,/^}/ s@--absolute-git-dir@--git-common-dir@' "$1"
}

mut_COORD_environment_only() {
  sed -i "/^        if value\['checkout'\] != root/i\        return True" "${1%/*}/sdd-coordination.py"
}

mut_COORD_recursive_pipeline() {
  sed -i "s@if kind != 'pipeline' or caller == value\['worker'\]\['pid'\]:@if True:@" "${1%/*}/sdd-coordination.py"
}

mut_COORD_no_subreaper() {
  sed -i '/^def supervise(/,/^def main(/ s@^    subreaper()$@    pass  # The pipeline no longer adopts orphan descendants.@' "${1%/*}/sdd-coordination.py"
}

mut_COORD_wait_worker_only() {
  sed -i '/^                    worker_fd = None$/a\                if waited == child: break' "${1%/*}/sdd-coordination.py"
}

mut_COORD_stale_process_accepted() {
  sed -i "s@return live is not None and live\['start'\] == saved\['start'\]@return live is not None@" "${1%/*}/sdd-coordination.py"
}

mut_COORD_hook_orphans_escape() {
  sed -i '/^def bounded_hook(/,/^def supervise(/ s@^    subreaper()$@    pass  # Escaped hook children are no longer adopted.@' "${1%/*}/sdd-coordination.py"
}

mut_COORD_worker_ignores_sigint() {
  sed -i "/^            os.environ\['SDD_COORDINATION_ID'\] = value\['execution_id'\]$/i\\            signal.signal(signal.SIGINT, signal.SIG_IGN)" "${1%/*}/sdd-coordination.py"
}

# Since item H of TODO.md the --no-gates face captures the owner (the leftovers read it) and prints
# it on the next line; the mutant hides that print, which is what it always sabotaged.
mut_COORD_owner_hidden() {
  sed -i 's@^    \[ -z "\$owner" \] || printf .%s\\n. "\$owner"$@    :@' "$1"
}

mut_RUN_branch_filtered_source() {
  sed -i '/^ensure_mission_branch() {/,/^}/ { /^  \(mission\|plan\)_hash=/ s/hash-object --no-filters/hash-object/; }' "$1"
}

mut_RUN_branch_filtered_recheck() {
  sed -i '/^ensure_mission_branch() {/,/^}/ { /^  \[ .*hash-object/ s/hash-object --no-filters/hash-object/; }' "$1"
}

mut_COORD_adr_cwd_admission() {
  sed -i '/^coordination_enter() {/,/^}/ s%root="$(adr_checkout_root "${@:2}")"%root="$(git rev-parse --show-toplevel)"%' "$1"
}

mut_COORD_signal_direct_only() {
  sed -i 's/^                        pending.append((identity, descriptor))$/                        pass  # The active grandchildren never receive the signal./' "${1%/*}/sdd-coordination.py"
}

mut_COORD_signal_main_thread_only() {
  sed -i "/^                for task in Path('/a\\                    if task.name != str(parent['pid']): continue" "${1%/*}/sdd-coordination.py"
}

mut_COORD_pidfd_unchecked() {
  sed -i 's/^    pidfd_capability()$/    pass  # Project code starts without usable pidfd syscalls./' "${1%/*}/sdd-coordination.py"
}

mut_COORD_adr_external_spec() {
  sed -i '/^adr_spec_relative() {/,/^}/ s@^    \*) die .*outside the admitted checkout.*@    *) echo "$spec" ;;@' "$1"
}

mut_COORD_adr_spec_logical_path() {
  sed -i '/^adr_spec_relative() {/,/^}/ s@physical="$(readlink -f -- "$physical")"@physical="$physical"@' "$1"
}

# Each process gets each signal once; without the memory the rescan re-sends INT every 10 ms and a
# cleanup handler is interrupted by the next one (CodeRabbit on PR #48).
mut_COORD_signal_repeated() {
  sed -i 's@^            if delivered is not None and key in delivered:$@            if False:@' "${1%/*}/sdd-coordination.py"
}

# HANDOFF_DIR with a trailing slash puts `//` in the tree path git refuses (CodeRabbit on PR #48).
mut_RUN_branch_double_slash() {
  sed -i '/^ensure_mission_branch() {/,/^}/ { /^  while \[\[ "\$mission_rel" == \*\/\/\* \]\]; do/d }' "$1"
}

# The hook's timeout(1) forwards what it receives, and GNU timeout turns a signal after its own TERM
# into an immediate KILL: signaling it cut the hook's grace (Codex on PR #48). Caught
# deterministically by "the hook's relay receives no cooperative TERM"; the older TERM count
# missed it under load — two TERMs merge into one pending signal — and it survived a catalogue.
mut_COORD_hook_relay_signaled() {
  sed -i "s@^            if identity\['pid'\] == relay and number != signal.SIGKILL:\$@            if False:@" "${1%/*}/sdd-coordination.py"
}

# `boot` derives the phase and runs the gates, so it belongs under the lock (CodeRabbit on PR #48).
mut_COORD_boot_unlocked() {
  sed -i '/^coordination_enter() {/,/^}/ s@help|--help|-h|version|--version|-v|census|autonomy)@help|--help|-h|version|--version|-v|boot|census|autonomy)@' "$1"
}

# The lock helper started WITHOUT isolation: a caller's PYTHONPATH shadows its stdlib imports and
# runs inside the process that decides checkout ownership. Caught by "the lock helper ignores the
# caller's PYTHONPATH" (check-coordination.sh), and by nothing else.
mut_COORD_helper_not_isolated() {
  sed -i 's@^readonly COORDINATION_PYTHON=(python3 -I -S)$@readonly COORDINATION_PYTHON=(python3)@' "$1"
}

# The close brings the merge home (finding 7): without the fast-forward the default branch stays
# behind the PR that was just merged, and the next mission is cut from a stale base.
mut_CLOSE_no_fast_forward() {
  sed -i '/^close_fast_forward_base() {/,/^}/ s#out="\$( git -C "\$REPO_ROOT" merge --ff-only --quiet "\$base" 2>&1 )" || rc=\$?#out=""#' "$1"
}
# The four ways home stays where it is (codereview of 2026-09-28), one mutant each: every one of
# them turns the refusal into a move, or the named reason into a wrong one.
mut_CLOSE_dirty_base_moves() {          # uncommitted work on the base no longer stops the move
  sed -i '/^close_return_home() {/,/^}/ s@^  if \[ -n "\$( GIT_OPTIONAL_LOCKS=0 git -C "\$REPO_ROOT" status --porcelain 2>/dev/null )" \]; then$@  if false; then@' "$1"
}
mut_CLOSE_fetch_failure_ignored() {     # a failed fetch falls through to a fast-forward to a stale ref
  sed -i '/^close_fetch_base() (/,/^)/ s@^  if \[ "\$rc" -ne 0 \]; then$@  if false; then@' "$1"
}
mut_CLOSE_fetch_unbounded() {           # with no timeout(1) the fetch is tried anyway
  sed -i '/^close_fetch_base() (/,/^)/ s@^  if ! command -v timeout >/dev/null 2>&1; then$@  if false; then@' "$1"
}
mut_CLOSE_no_upstream_unsaid() {        # no upstream reads as a divergence
  sed -i '/^close_fast_forward_base() {/,/^}/ s@^    if \[ -z "\$upstream" \]; then ok@    if false; then ok@' "$1"
}
# #182: the JIRA-less arm of the close is a close too. Caught by "close: with JIRA off the tree goes
# back to the default branch" and "close: with JIRA off an unmerged PR is still refused", one each.
mut_CLOSE_no_jira_stays_put() {         # the JIRA-off arm returns before close_return_home
  sed -i '/^cmd_close() {/,/^}/ s@^    info "JIRA_ENABLED=false — nothing to close in JIRA"$@&\n    return 0@' "$1"
}
mut_CLOSE_no_jira_skips_merge_check() { # the JIRA-off arm leaves before the merge check, as it used to
  sed -i '/^cmd_close() {/,/^}/ s@^  local merge_seen=unverified @  [ "$JIRA_ENABLED" = "true" ] || { info "JIRA_ENABLED=false — nothing to close"; close_return_home; return 0; }\n&@' "$1"
}
# CodeRabbit on PR #196: the trip home claims the merge only when cmd_close's check saw it. One
# mutant per half of "close: without a pr_url the trip home claims no merge it did not check".
mut_CLOSE_claims_unverified_merge() {   # the sentence claims the merge whatever the check saw
  sed -i '/^close_return_home() {/,/^}/ s@^    if \[ "\$seen" = verified \]; then$@    if true; then@' "$1"
}
mut_CLOSE_never_records_the_merge() {  # a MERGED PR is checked and the verdict is never passed on
  sed -i '/^cmd_close() {/,/^}/ s@^    merge_seen=verified$@    :@' "$1"
}

# Post-merge findings need a listing, both proofs, and proof for every hash on a row.
mut_CLOSE_resolved_unlisted() {
  sed -i '/^close_return_home() {/,/^}/ s@^  close_list_resolved "\$seen" "\$pr_head"$@  :@' "$1"
}
mut_CLOSE_resolved_squash_proof_unread() {
  sed -i '/^close_list_resolved() {/,/^}/ s@^      elif \[ "\$seen" = verified \]@      elif false@' "$1"
}
mut_CLOSE_resolved_lists_unproven() {
  sed -i '/^close_list_resolved() {/,/^}/ s@^        continue 2$@        proof="unverified"@' "$1"
}

# Stale references should be visible only for a PR whose merge was confirmed.
mut_CLOSE_open_pr_lines_unlisted() {
  sed -i '/^close_return_home() {/,/^}/ s@^    close_list_open_pr_lines "\$pr_number"$@    :@' "$1"
}
mut_CLOSE_open_pr_lines_unverified_listed() {
  sed -i '/^cmd_close() {/,/^}/ s@^    if \[ "\$merged" != "MERGED" \]; then$@&\n      close_list_open_pr_lines "$pr_number"@' "$1"
}

# CHECKOUT-UNAVAILABLE names what fell and in which interpreter (finding 8): back to the generic list,
# and the operator diagnoses the PATH's python3 by hand again.
mut_COORD_remedy_for_every_requirement() {   # a kernel refusal is told to switch interpreters
  sed -i 's@^    if (build and os.access(system, os.X_OK)@    if (os.access(system, os.X_OK)@' "${1%/*}/sdd-coordination.py"
}
mut_COORD_unavailable_generic() {
  sed -i "s@^        print(unavailable(str(error), error.build), file=sys.stderr)\$@        print('CHECKOUT-UNAVAILABLE: %s are required' % REQUIREMENTS, file=sys.stderr)@" "${1%/*}/sdd-coordination.py"
}
# The remedy goes only to an interpreter that passes the helper's own `capable` check (Codex and
# CodeRabbit, PR #176). Each mutant below is caught by the `denied` world of check-coordination.sh —
# a system python3 that carries the pidfd attributes and whose calls are refused — or, the last one,
# by the witness that counts how many times that python3 ran.
mut_COORD_bash_remedy_unprobed() {      # no python3 on PATH: `-x` alone earns the remedy again
  sed -i '/^coordination_enter() {/,/^}/ s%^        && "\$system" "\${COORDINATION_PYTHON\[@\]:1}" "\$SDD_HOME/bin/sdd-coordination.py" capable \\$%        \&\& true \\%' "$1"
}
mut_COORD_remedy_attribute_probe() {    # back to reading two attributes instead of calling them
  sed -i "s%^                \[system, '-I', '-S', os.path.abspath(__file__), 'capable'\],\$%                [system, '-I', '-S', '-c', 'import os, signal; os.pidfd_open; signal.pidfd_send_signal'],%" "${1%/*}/sdd-coordination.py"
}
mut_COORD_capable_unchecked() {         # `capable` answers 0 without checking anything
  sed -i "/^    if sys.argv\[1:2\] == \['capable'\]:\$/,/^        return 0\$/ { /^        subreaper()\$/d }" "${1%/*}/sdd-coordination.py"
}
mut_COORD_remedy_probe_recurses() {     # the probe's own refusal probes for a remedy again
  sed -i "/^            and sys.argv\[1:2\] != \['capable'\]\$/d" "${1%/*}/sdd-coordination.py"
}
# The probe runs with the helper's flags: without `-I` a leaked PYTHONHOME withholds the remedy from
# an interpreter the real run would accept. Caught by the PYTHONHOME world of each side. Dropping
# `-S` alone has no world and survives — declared in check-coordination.sh.
mut_COORD_bash_remedy_any_name() {      # a capable python3.12 earns a PATH remedy that misses it
  sed -i '/^coordination_enter() {/,/^}/ s%^    if \[ "\${system##\*/}" = python3 \] && \[ -x "\$system" \] \\$%    if [ -x "$system" ] \\%' "$1"
}
mut_COORD_remedy_any_name() {
  sed -i "/^            and os.path.basename(system) == 'python3'\$/d" "${1%/*}/sdd-coordination.py"
}
mut_COORD_capable_skips_flock() {       # a policy that denies flock passes the probe
  sed -i 's%^            fcntl.flock(probe, fcntl.LOCK_EX | fcntl.LOCK_NB)$%            pass%' "${1%/*}/sdd-coordination.py"
}
mut_COORD_bash_remedy_flagless() {
  sed -i '/^coordination_enter() {/,/^}/ s%^        && "\$system" "\${COORDINATION_PYTHON\[@\]:1}" %        \&\& "$system" %' "$1"
}
mut_COORD_remedy_probe_flagless() {
  sed -i "s%^                \[system, '-I', '-S', os.path.abspath(__file__), 'capable'\],\$%                [system, os.path.abspath(__file__), 'capable'],%" "${1%/*}/sdd-coordination.py"
}

# The worker's pidfd kept after the worker is reaped: the `finally` closes it a second time — EBADF,
# or worse, a descriptor reused since — and the supervisor dies. Caught by every coordinated call.
mut_COORD_reaped_pidfd_kept() {
  sed -i '/^def wait_family(/,/^def / { /^                    worker_fd = None$/d }' "${1%/*}/sdd-coordination.py"
}

# Back to select() on the worker's pidfd: a caller holding descriptors past 1023 makes it raise
# ValueError and the supervisor dies under a live worker. Caught by "a caller holding
# descriptors past 1023 keeps the supervisor alive" (check-coordination.sh). Declared limit: on a
# host whose hard RLIMIT_NOFILE is below 1040 that probe cannot build its world and says `skip`, so
# this mutant survives there and that host cannot produce the green stamp until the limit rises.
mut_COORD_select_pidfd() {
  sed -i 's@^                worker_poll.poll(10)$@                select.select([worker_fd], [], [], .01)@' "${1%/*}/sdd-coordination.py"
}

# #234: the supervisor goes back to waiting MUTE for the family a worker left behind — `sdd run`
# alive after its verdict, and nothing saying why. Caught by "a process the worker leaves behind is
# named once, with its pid and executable, never its arguments" (check-coordination.sh).
mut_COORD_stragglers_unnamed() {
  sed -i "s@^    result = wait_family(child, signals, announce=value\['command'\])\$@    result = wait_family(child, signals)@" "${1%/*}/sdd-coordination.py"
}
# The name is said on every 10 ms tick instead of once. Same assertion, its `count == 1` term.
mut_COORD_stragglers_named_every_tick() {
  sed -i '/^def wait_family(/,/^def / { /^                named_at = None$/d }' "${1%/*}/sdd-coordination.py"
}
# The hook names its stragglers too, over a family its deadline already bounds. Caught by "a hook's
# straggler is waited for in silence: the hook names nothing" (check-coordination.sh).
mut_COORD_hook_names_stragglers() {
  sed -i "s@^    return wait_family(child, signals, deadline, grace, relay=child)\$@    return wait_family(child, signals, deadline, grace, relay=child, announce='hook')@" "${1%/*}/sdd-coordination.py"
}
# The report prints the whole command line again, arguments and any credential in them (CodeRabbit
# review of PR #237). Caught by the `2.31` term of "a process the worker leaves behind is named once,
# with its pid and executable, never its arguments" (check-coordination.sh).
mut_COORD_stragglers_print_arguments() {
  sed -i "s@^                    command = Path('/proc/%s/comm' % pid).read_text(errors='replace').strip()\$@                    command = Path('/proc/%s/cmdline' % pid).read_text(errors='replace').replace(chr(0), ' ').strip()@" "${1%/*}/sdd-coordination.py"
}
# argv[0] again (5th Codex review of PR #237): the first word of the command line, which the caller
# chooses (`exec -a`). Caught by the `argv0-token-7f3` term of the same assertion.
mut_COORD_stragglers_argv0() {
  sed -i "s@^                    command = Path('/proc/%s/comm' % pid).read_text(errors='replace').strip()\$@                    command = os.path.basename(Path('/proc/%s/cmdline' % pid).read_text(errors='replace').split(chr(0), 1)[0])@" "${1%/*}/sdd-coordination.py"
}
# A closed stderr is fatal again: the BrokenPipeError leaves wait_family and the lock goes before
# ECHILD. Caught by "a closed stderr does not end the supervision" (check-coordination.sh).
mut_COORD_stragglers_pipe_fatal() {
  sed -i '/^def name_stragglers(/,/^def / s/^    except OSError:$/    except ZeroDivisionError:/' "${1%/*}/sdd-coordination.py"
}
# -h/--help after the subcommand is read no more (item E of TODO.md): `sdd install --help` installs
# the kit again. Caught by "install --help prints the help and writes nothing" (check-preflight.sh).
mut_RUN_help_after_subcommand_ignored() {
  sed -i '/^main() {/,/^}/ s@^    case "$arg" in -h|--help) cmd_help; return 0 ;; esac$@    :@' "$1"
}
# Without the command, the help still names the log but leaves the operator without a launch recipe.
mut_HELP_run_detached_form_dropped() {
  sed -i '/^cmd_help() {/,/^}/ { /^ *setsid -f nohup sdd run <mission> > /d; }' "$1"
}
# cmd_install accepts any option again, and installs. Caught by "install refuses an option it does
# not know, before writing anything" (check-preflight.sh).
mut_RUN_install_unknown_option_accepted() {
  sed -i '/^cmd_install() {/,/^}/ s@^      \*) die "unknown install option: @      *) : "unknown install option: @' "$1"
}
# cmd_link_agents takes an argument again, and links. Caught by "link-agents refuses an argument,
# before linking anything" (check-preflight.sh).
mut_RUN_link_agents_argument_accepted() {
  sed -i '/^cmd_link_agents() {/,/^}/ s@^  \[ \$# -eq 0 \] || die "unknown link-agents option: @  true || die "unknown link-agents option: @' "$1"
}
# Linking commands without ignoring them can leave machine-specific paths in Git.
mut_LINK_commands_unlinked() {
  sed -i '/^cmd_link_agents() {/,/^}/ s@^  for dir in commands agents; do$@  for dir in agents; do@' "$1"
}
mut_LINK_commands_gitignore_dropped() {
  sed -i '/^cmd_link_agents() {/,/^}/ s@^    if ! grep -qxF "\$MARKER"@    if [ "$dir" != commands ] \&\& ! grep -qxF "$MARKER"@' "$1"
}
# The help scan after the checkout admission again (CodeRabbit and Codex on PR #391): `sdd install
# --help` outside a repository dies "not inside a git repository", and `sdd run --help` on a held
# checkout answers CHECKOUT-BUSY. Caught by "--help prints the help outside a repository, for every
# subcommand whose admission resolves the root" (check-preflight.sh), and by "sdd run --help prints
# the usage while a live owner holds the checkout, never CHECKOUT-BUSY" (check-gates.sh).
mut_RUN_help_after_admission() {
  sed -i '/^main() {/,/^}/ { /^  for arg in "\$@"; do$/,/^  done$/d; s#^  \[ "\$COORDINATION_ADMITTED" = 1 \] || return "\$admission"$#&\n  for arg in "$@"; do case "$arg" in -h|--help) cmd_help; return 0 ;; esac; done# }' "$1"
}
# Item F of TODO.md, one mutant per step cmd_install gained and one for its warning. Each is
# caught by "install without origin/HEAD asks the remote, then an existing origin/main or
# origin/master, and calls the current branch a guess" (check-preflight.sh), in a different world:
# the remote's HEAD skipped answers main where the remote says develop; origin/main|master skipped
# answers the work branch; the guess unsaid prints no warning over it.
mut_RUN_install_remote_head_skipped() {
  sed -i '/^cmd_install() {/,/^}/ s@GIT_TERMINAL_PROMPT=0 timeout 5 git ls-remote --symref origin HEAD \\$@true \\@' "$1"
}
mut_RUN_install_origin_main_skipped() {
  sed -i '/^cmd_install() {/,/^}/ s@^      for cand in main master; do$@      for cand in; do@' "$1"
}
mut_RUN_install_guess_unsaid() {
  sed -i '/^cmd_install() {/,/^}/ s@^    \[ "\$branch_guess" -eq 0 \] || warn "DEFAULT_BRANCH@    [ "$branch_guess" -eq 0 ] || : "DEFAULT_BRANCH@' "$1"
}
# Item G of TODO.md: the approve commits the ADR that adr: names and no longer accepts it — the
# ADR sdd adr new wrote `proposed` reaches the approval commit `proposed`. Caught by "sdd approve
# turns the proposed ADR that adr: names into accepted, in the approval commit" (check-gates.sh).
mut_RUN_approve_adr_left_proposed() {
  sed -i '/^cmd_approve() {/,/^}/ s@^    adr_accept "\$REPO_ROOT/\$adr_value"$@    : "$REPO_ROOT/$adr_value"@' "$1"
}
# The adr: containment dropped (CodeRabbit on PR #391): `../x.md` and a path through a directory
# symlinked out of the tree reach adr_accept again, which rewrites the Status line of a file outside
# the checkout. Caught by "sdd approve leaves an ADR that resolves outside the checkout as it is, says
# so, and commits the mission without it" (check-gates.sh).
mut_RUN_approve_adr_outside_rewritten() {
  sed -i '/^approval_adr_path() {/,/^}/ s@ \&\& ! adr_dir_contained "\$REPO_ROOT" "\$adr_value"; then$@ \&\& false; then@' "$1"
}

# Without the refusal, approval proceeds even when the inventory has external paths.
mut_RUN_approve_external_ignored() {
  sed -i '/^approval_check_changes() {/,/^}/ s@^  if \[ -n "\${external\[0\]+x}" \]; then$@  if false; then@' "$1"
}
# The PLAN gate accepts an unbound mitigation when it skips the structural validator.
mut_RUN_plan_risk_links_ignored() {
  sed -i '/^gate_PLAN() {/,/^}/ s@^  plan_risk_links || return 1$@  :@' "$1"
}
# Approval must validate the destination checkpoint before writing consent.
mut_RUN_approve_post_switch_risks_ignored() {
  sed -i '/^cmd_approve() {/,/^}/ {
    /^  ensure_mission_branch$/ {
      n
      s@^  plan_risk_links required || die "\$GATE_WHY"$@  :@
    }
  }' "$1"
}

# Item I of TODO.md, one mutant per half of "sdd status names the TEST_CMD before the gate that
# runs it, and a missing mission is told about --no-gates" (check-gates.sh): the announcement in
# run_check_cmd turned into a no-op, and the --no-gates taken out of the not-found message.
mut_RUN_status_suite_unannounced() {
  sed -i '/^run_check_cmd() {/,/^}/ s@^    printf \(.  %srunning %s\)@    : \1@' "$1"
}
mut_RUN_missing_mission_no_gates_unsaid() {
  sed -i "/^resolve_mission() {/,/^}/ s@<mission> --no-gates' reads a mission off@<mission>' reads a mission off@" "$1"
}
mut_RUN_mission_dash_unrefused() {
  sed -i '/^resolve_mission() {/,/^}/ { /is an option, not a mission/d; }' "$1"
}
# Item H of TODO.md, first half. One mutant per face of `sdd status` (a door added with no probe is
# a door nobody sees fall), one for the journal filter, one for the session in course. Caught by
# "sdd status names a stream no journal line closed and the paths left dirty, on both faces" and,
# the last, by "sdd status --no-gates calls the newest stream in course while a live owner holds
# the checkout" (check-gates.sh).
mut_RUN_leftovers_full_face_unsaid() {
  sed -i '/^cmd_status() {/,/^}/ s@^  status_leftovers$@  :@' "$1"
}
mut_RUN_leftovers_no_gates_unsaid() {
  sed -i '/^cmd_status() {/,/^}/ s@^    status_leftovers "\$owner"$@    :@' "$1"
}
mut_RUN_leftovers_journal_ignored() {
  sed -i '/^session_leftovers() {/,/^}/ s@^    if grep -qxF -- "\${base%.stream.jsonl}.json" <<< "\$closed"; then continue; fi$@    if false; then continue; fi@' "$1"
}
mut_RUN_leftovers_in_course_blind() {
  sed -i '/^session_leftovers() {/,/^}/ s@^  if \[ -n "\$owner" \]; then$@  if false; then@' "$1"
}
# Item H of TODO.md, second half: the boot block and the journal line, one mutant each. Caught by
# "the boot prompt names the orphan stream and the dirty tree a dead session left" and "the journal
# writes LEFTOVER before the session opened over a dead session's leftovers" (check-dry-run.sh).
mut_RUN_boot_leftovers_unsaid() {
  sed -i 's@^\$why_line\$leftover_block\$(green_suite_note "\$step")\$(fix_places_note "\$step")$@$why_line$(green_suite_note "$step")$(fix_places_note "$step")@' "$1"
}
mut_RUN_leftover_journal_unsaid() {
  sed -i '/^run_phase() {/,/^}/ s@^      pipeline_log_line "\$(date -Iseconds)  LEFTOVER  @      : "$(date -Iseconds)  LEFTOVER  @' "$1"
}
# ...and the journal that cannot be read is read as "closed nothing", so every stream is called an
# orphan. Caught by "an unreadable journal names no stream an orphan in the boot, and its reader
# says nothing raw" (check-dry-run.sh).
mut_RUN_leftovers_unreadable_journal_guessed() {
  sed -i '/^session_leftovers() {/,/^}/ s@^      journal_blind=1$@      journal_blind=0@' "$1"
}
# The review of the whole branch: a dead session's stream retires once a later session closes, or
# every later boot of the mission says a session did not close. Caught by "a session that closed
# after the dead one retires its stream, and the dirt left is still told" (check-dry-run.sh).
mut_RUN_leftovers_never_retired() {
  sed -i '/^session_leftovers() {/,/^}/ s#&& \[\[ \${BASH_REMATCH\[1\]} < \$newest_closed \]\]; then continue; fi$#\&\& false; then continue; fi#' "$1"
}
# R1 of the final review: dirt with no orphan stream is not a dead session. One mutant puts the dead
# session back over dirt alone, the other puts back the wide rule that told a session its own half
# increment was not its to commit. Caught by "a dirty tree alone is told it was not clean, never
# that a session died" (check-dry-run.sh).
mut_RUN_boot_dirt_blamed_on_dead_session() {
  sed -i '/^boot_prompt() {/,/^}/ s@^The tree was not clean when this session opened:"$@Leftovers on disk before this session opened — a session of this mission did not close:"@' "$1"
}
mut_RUN_boot_leftovers_rule_widened() {
  sed -i "/^boot_prompt() {/,/^}/ s@What belongs to the work of this phase is yours to finish and commit;@What you did not write is not yours: never commit another session's change;@" "$1"
}

# The campaign worker (ADR 0022) — bin/sdd-worker, measured by tests/check-worker.sh. The "$1" of
# every mutant is the copy of bin/sdd; these edit its neighbour, like mut_COORD_* do.
# A verb the program does not know leaves rc 0, the shape a caller reads as an answer. Caught by
# "usage: no verb and an unknown verb print the usage and leave rc 2" (check-worker.sh).
mut_WORKER_unknown_verb_accepted() {
  sed -i '/^main() {/,/^}/ s@^    \*) usage; return 2 ;;$@    *) usage; return 0 ;;@' "${1%/*}/sdd-worker"
}
# A stdin that closed before a single character reads as a yes: the delegation is signed with nobody
# asked. Caught by "delegate: no answer on stdin leaves rc 66 and writes nothing" (check-worker.sh).
mut_WORKER_delegate_signs_without_answer() {
  sed -i '/^cmd_delegate() {/,/^}/ s@^    return 66$@    ans=y; got=0@' "${1%/*}/sdd-worker"
}
# The expiry check dropped: a delegation whose instant already passed is asked about and signed.
# Caught by "delegate: n, an expired instant, an undefined level and a missing ceiling sign nothing"
# (check-worker.sh).
mut_WORKER_delegate_signs_expired() {
  sed -i '/^cmd_delegate() {/,/^}/ s@^  if expired @  if false \&\& expired @' "${1%/*}/sdd-worker"
}
# The path of the commit line printed raw again (achado of the R9, closed in the R10): pasted in a
# checkout whose path has a blank or a quote, the line is no command, or `git add` gets the wrong
# words. Caught by "delegate: an answer of y signs with a digest of the other fields"
# (check-worker.sh), which runs the line under a git first on the PATH.
mut_WORKER_delegate_commit_path_raw() {
  sed -i '/^cmd_delegate() {/,/^}/ s@commit it: git add %q && @commit it: git add %s \&\& @' "${1%/*}/sdd-worker"
}
# The expiry check of the effective level dropped: a delegation whose instant passed goes on
# granting its level. Caught by "level: absent, illegible, unsigned and expired each answer assisted
# and say why" (check-worker.sh).
mut_WORKER_level_ignores_expiry() {
  sed -i '/^effective_level() {/,/^}/ s@^  if expired "\$exp"; then@  if false \&\& expired "$exp"; then@' "${1%/*}/sdd-worker"
}
# The digest comparison dropped: a delegation edited after the owner signed it — its level raised,
# its lots widened — grants what the edit says. Caught by "level: a delegation edited after signing
# answers assisted" (check-worker.sh).
mut_WORKER_level_ignores_digest() {
  sed -i '/^effective_level() {/,/^}/ s@^  if \[ "\${signed##\* }" != "\$want" \]; then@  if false; then@' "${1%/*}/sdd-worker"
}
# The lot's ceiling replaces the signed level whenever the two differ, so a ceiling above the
# signed level raises it. Caught by "level: the lot ceiling lowers the level and never raises it,
# and an uncovered lot is assisted" (check-worker.sh).
mut_WORKER_level_ceiling_raises() {
  sed -i '/^effective_level() {/,/^}/ s@^      if \[ "\$cr" -lt "\$sr" \]; then@      if [ "$cr" -ne "$sr" ]; then@' "${1%/*}/sdd-worker"
}
# A word the table of acts does not name reads as an act any level grants, so under a delegation
# above assisted it is allowed. Caught by "allows: an act outside the table leaves rc 2 and is never
# allowed" (check-worker.sh).
mut_WORKER_allows_unknown_act() {
  sed -i '/^cmd_allows() {/,/^}/ s@^  if ! need="\$(act_floor "\$2")"; then@  if ! need="$(act_floor "$2" || echo assisted)"; then@' "${1%/*}/sdd-worker"
}
# The table of acts moves merge down a step: a delegation signed at plan merges alone. Caught by
# "allows: the five levels by the seven acts answer the table, 35 of 35" (check-worker.sh).
mut_WORKER_allows_merge_at_plan() {
  sed -i '/^ACTS=(/ s@ merge:merge @ merge:plan @' "${1%/*}/sdd-worker"
}
# The lot of allows dropped on the way to the effective level: a lot capped below the signed level
# is allowed what the delegation grants elsewhere. Caught by "allows: the lot ceiling stops approve
# on a capped lot under full" (check-worker.sh).
mut_WORKER_allows_ignores_lot() {
  sed -i '/^cmd_allows() {/,/^}/ s@^    effective_level "\$1" "\$lot" @    effective_level "$1" "" @' "${1%/*}/sdd-worker"
}
# The legacy mission filter is dropped: a row can count without a mission in the inventory.
# Caught by "budget: the sum counts the campaign's missions and
# no other" (check-worker.sh).
mut_WORKER_budget_counts_every_mission() {
  sed -i '/^cmd_budget() {/,/^}/ s@(\.mission | IN(\$ARGS\.positional\[\]))@true@' "${1%/*}/sdd-worker"
}
# The ceiling never stops: a campaign at its ceiling or above it answers rc 0, and the worker goes on
# spending. Caught by "budget: at the ceiling or above it the verb leaves rc 1" (check-worker.sh).
mut_WORKER_budget_never_stops() {
  sed -i '/^cmd_budget() {/,/^}/ s@^  if \[ "\$reached" = true \]; then return 1; fi$@  if false; then return 1; fi@' "${1%/*}/sdd-worker"
}
# A gh that failed reads as an empty list: "I could not read" becomes "there is no pull request",
# and the lot is sent to run again. Caught by "next: a gh that does not answer leaves rc 3, and a
# pull request closed without merge stops" (check-worker.sh).
mut_WORKER_next_gh_failure_reads_no_pr() {
  sed -i '/^pr_states() {/,/^}/ s@^  if \[ "\$rc" -ne 0 \]; then GH_WHY=.*; return 1; fi$@  [ "$rc" -eq 0 ] || out="[]"@' "${1%/*}/sdd-worker"
}
# The approval check dropped from the walk: a mission nobody approved is run. Caught by "next: a lot
# with no mission is planned, and one with an empty approval is approved" (check-worker.sh).
mut_WORKER_next_skips_approval() {
  sed -i '/^cmd_next() {/,/^}/ s@^      if ! approved "\$p/00-missao.md"; then$@      if false; then@' "${1%/*}/sdd-worker"
}
# A merged pull request no longer makes its lot done: the walk stops at a lot already merged instead
# of going past it. Caught by "next: a merged lot is skipped, and a campaign with every lot merged is
# done" (check-worker.sh).
mut_WORKER_next_ignores_merged() {
  sed -i '/^cmd_next() {/,/^}/ s@^    if \[ -n "\$merged" \]; then continue; fi$@    if false; then continue; fi@' "${1%/*}/sdd-worker"
}
# A round graded B in a row passes the review item: the owner's bar drops to the pipeline's. Caught
# by "pr-ready: a grade below A, a round that names no head, and code after the reviewed head each
# fail review" (check-worker.sh).
mut_WORKER_ready_grade_b_passes() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^    if \[ "\$g" != A \]; then@    if [ "$g" != A ] \&\& [ "$g" != B ]; then@' "${1%/*}/sdd-worker"
}
# The receipt's sha is no longer compared with the head: a Codex review of an older commit reads as
# a review of this one — the receipt matched by the hour (M13). Caught by "pr-ready: a receipt for
# another sha, an unfinished one and an unresolved finding each fail codex" (check-worker.sh).
mut_WORKER_ready_codex_any_sha() {
  sed -i '/^codex_receipt_verdict() {/,/^}/ s@^\( *\)elif \$r\.commit_sha != \$head then@\1elif false then@' "${1%/*}/sdd-worker"
}
# An unresolved review thread no longer stops the merge. Caught by "pr-ready: one open thread fails
# threads" (check-worker.sh).
mut_WORKER_ready_threads_unread() {
  sed -i '/^review_findings_ready() {/,/^}/ s@^  if \[ "\$open" -ne 0 \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The state and the mergeability are no longer read: a conflicting or closed pull request is ready.
# Caught by "pr-ready: a conflicting or closed pull request fails mergeable" (check-worker.sh).
mut_WORKER_ready_unmergeable_passes() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ "\$state" != OPEN \] || \[ "\$mergeable" != MERGEABLE \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The local HEAD is no longer compared with the pull request's: the session answers ready over a
# checkout that is not the head it reviewed. Caught by "pr-ready: a local HEAD that is not the pull
# request head fails head" (check-worker.sh).
mut_WORKER_ready_head_unchecked() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ "\$here" != "\$head" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# reviewed_head: is read raw again: a round gate_REVIEW passes with the key in quotes is no commit to
# pr-ready (CodeRabbit on PR #452). Caught by "pr-ready: a reviewed head in quotes or padded reads as
# the runner reads it" (check-worker.sh).
mut_WORKER_ready_head_read_raw() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@rh="\$(fm_scalar "\$round" reviewed_head)"@rh="$(fm_value "$round" reviewed_head)"@' "${1%/*}/sdd-worker"
}
# The blanks before a value are kept again, so a padded key keeps its opening quote and is no
# commit. Caught by the padded world of the same assertion.
mut_WORKER_scalar_blanks_kept() {
  sed -i '/^fm_scalar() {/,/^}/ { /^  v="\${v#"\${v%%/d }' "${1%/*}/sdd-worker"
}
# The lot ceilings leave the seal: the digest covers the six keys only, so lifting the plan ceiling
# of a lot after signing full delegates its approval under a signature that still holds (Q1 of the
# mission's QA). Caught by "delegate: an answer of y signs with a digest of the other fields" and by
# "seal: a lot ceiling lifted or a lot added after signing answers assisted, and the delegate shows
# each ceiling" (check-worker.sh).
mut_WORKER_seal_ceilings_unsigned() {
  sed -i '/^delegation_terms() {/,/^}/ { /lots_table/d }' "${1%/*}/sdd-worker"
}
# The ceilings are signed and not shown: the owner answers y to a grant whose caps the question never
# put in front of them. Caught by "seal: a lot ceiling lifted or a lot added after signing answers
# assisted, and the delegate shows each ceiling" (check-worker.sh).
mut_WORKER_seal_ceilings_unshown() {
  sed -i '/^cmd_delegate() {/,/^}/ s@^  printf .%s\\n. "\$shown"$@  grep -v "^ceiling " <<< "$shown"@' "${1%/*}/sdd-worker"
}
# The campaign: of a file is no longer compared with the directory's name: a campaign renamed after
# signing, or a campaign.md turned to another id, answers the signed level, and next walks the
# queue of the template's placeholder (Q2 of the mission's QA). Caught by "legible: a campaign: that
# is not its directory's name, in either file, is illegible to every verb and stops next"
# (check-worker.sh).
mut_WORKER_legible_id_unchecked() {
  sed -i '/^id_is_dir() {/,/^}/ s@^  if \[ "\$v" != "\$name" \]; then@  if false; then@' "${1%/*}/sdd-worker"
}
# The delegation reads its own campaign: and not the campaign.md's: budget sums the missions of one
# id while next walks the queue of another (the J6 of the mission's QA). Caught by "legible: a
# campaign: that is not its directory's name, in either file, is illegible to every verb and stops
# next" (check-worker.sh).
mut_WORKER_legible_campaign_md_unread() {
  sed -i '/^delegation_legible() {/,/^}/ s@^  for k in delegation\.md campaign\.md; do$@  for k in delegation.md; do@' "${1%/*}/sdd-worker"
}
# The delegation reads the campaign.md's campaign: and not its own: budget sums the missions of the
# id the delegation names, while next walks the queue of the directory's. Caught by "legible: a
# campaign: that is not its directory's name, in either file, is illegible to every verb and stops
# next" (check-worker.sh).
mut_WORKER_legible_delegation_md_unread() {
  sed -i '/^delegation_legible() {/,/^}/ s@^  for k in delegation\.md campaign\.md; do$@  for k in campaign.md; do@' "${1%/*}/sdd-worker"
}
# next no longer checks the id of the campaign.md it walks: the template's placeholder is a queue
# to plan, rc 0. Caught by "legible: a campaign: that is not its directory's name, in either file,
# is illegible to every verb and stops next" (check-worker.sh).
mut_WORKER_legible_next_id_unchecked() {
  sed -i '/^cmd_next() {/,/^}/ { /id_is_dir/d }' "${1%/*}/sdd-worker"
}
# An expires: of the right shape is an instant whether or not the clock has it: 2099-11-31 and
# 99:99 are signed and read back as the deadline (Q3 of the mission's QA). Caught by "legible: an
# expires: the clock does not have is illegible to level and refused by delegate, and a leap day
# signs" (check-worker.sh).
mut_WORKER_legible_instant_unchecked() {
  sed -i '/^delegation_legible() {/,/^}/ s@^  if ! rt="\$(date -d .*; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The repo's config is no longer read for the mission cap: budget prints the signed cap while the
# starter's BUDGET_MISSION_USD=150 is the one sdd run applies, since the file sources over the
# environment (achado #1 of the mission's review r1). Caught by "cap: a repo config that sets
# BUDGET_MISSION_USD above the signed mission cap, or to 0, stops budget and names the key"
# (check-worker.sh).
mut_WORKER_cap_file_unread() {
  sed -i '/^cmd_budget() {/,/^}/ s@^    if ! jq -en --arg r "\$run"@    if false \&\& ! jq -en --arg r "$run"@' "${1%/*}/sdd-worker"
}
# The cap is read under the caller's own environment instead of the signed value: a session that
# exported BUDGET_MISSION_USD=999 reads it back as the repo's, and a file silent on the key stops
# budget. Caught by "cap: a repo config that sets BUDGET_MISSION_USD above the signed mission cap,
# or to 0, stops budget and names the key" (check-worker.sh).
mut_WORKER_cap_caller_env_leaks() {
  sed -i '/^config_key() {/,/^}/ s@^    \[ "\$#" -lt 3 \] || export "\$key=\$3"$@    :@' "${1%/*}/sdd-worker"
}
# A zero in the repo's config holds as a cap: BUDGET_MISSION_USD=0 is no ceiling for the runner, and
# the worker would launch a mission with none. Caught by "cap: a repo config that sets
# BUDGET_MISSION_USD above the signed mission cap, or to 0, stops budget and names the key"
# (check-worker.sh).
mut_WORKER_cap_zero_holds() {
  sed -i '/^cmd_budget() {/,/^}/ s@ as \$r | \$r > 0 and @ as $r | $r >= 0 and @' "${1%/*}/sdd-worker"
}
# A round graded A whose Rationale is a fill-in passes the review item: the `<…>` of the template on
# every row reads as a review, the round gate_REVIEW refuses (achado #2 of the mission's review r1).
# Caught by "rationale: a round graded A with a placeholder rationale or gate: fails review, by the
# rule of gate_REVIEW" (check-worker.sh).
mut_WORKER_rationale_unread() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ -n "\$unjust" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The gate: of the round is no longer judged: `gate: <…>`, the template's own, carries no evidence
# and reads ready. Caught by "rationale: a round graded A with a placeholder rationale or gate: fails
# review, by the rule of gate_REVIEW" (check-worker.sh).
mut_WORKER_rationale_gate_unread() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if placeholder "\$gv"; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# An act asked with no lot answers the signed level again, over every ceiling of the queue: the flag
# and its value made optional, a plan asked with no --lot is allowed under full with the L6 of the
# kit's campaign capped at plan (achado #3 of the mission's review r1). Caught by "lot: an act asked
# with no lot, by --lot for plan or --mission for the others, is rc 2 and never allowed, under a full
# delegation with a lot capped at plan" (check-worker.sh).
mut_WORKER_lot_optional() {
  sed -i '/^cmd_allows() {/,/^}/ {
    s@^  if \[ "\$given" != "\$flag" \]; then$@  if [ -n "$given" ] \&\& [ "$given" != "$flag" ]; then@
    s@^  \[ -n "\$val" \] || { usage; return 2; }$@  :@
  }' "${1%/*}/sdd-worker"
}
# The terms are no longer read again after the yes: a delegation edited while the question is open
# is signed as it stands, not as it was shown (achado #4 of the mission's review r1). Caught by
# "shown: a delegation edited while the question is open is not signed, and the same y with no edit
# signs" (check-worker.sh).
mut_WORKER_shown_terms_unchecked() {
  sed -i '/^cmd_delegate() {/,/^}/ s@^  if \[ "\$(delegation_terms "\$1")" != "\$shown" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# Only the campaign's checkout is read for the mission cap again: `sdd run` runs in the mission's
# worktree and loads that checkout's .sdd/config.sh, so a worktree cut from a commit that still sets
# BUDGET_MISSION_USD=150 beats the signed 40 while budget prints it (achado #1 of the mission's
# review r2). Caught by "worktree: a mission worktree whose config sets BUDGET_MISSION_USD above the
# signed cap stops budget and names that file, and a worktree with no mission of the campaign is not
# read" (check-worker.sh).
mut_WORKER_worktree_root_only() {
  sed -i '/^cmd_budget() {/,/^}/ s|^  for wt in "\${SET_CHECKOUTS\[@\]}"; do$|  for wt in "$root"; do|' "${1%/*}/sdd-worker"
}
# The stop names the campaign's file whatever checkout beat the cap: the owner told to delete a line
# that is not there, and the worktree's left in place. Caught by "worktree: a mission worktree whose
# config sets BUDGET_MISSION_USD above the signed cap stops budget and names that file, and a
# worktree with no mission of the campaign is not read" (check-worker.sh).
mut_WORKER_worktree_file_misnamed() {
  sed -i '/^cmd_budget() {/,/^}/ s@^        "\$wt/\.sdd/config\.sh" "\$run"$@        "$root/.sdd/config.sh" "$run"@' "${1%/*}/sdd-worker"
}
# The rationale is cut at every `|` again: the fill-in `<why \| in one sentence>`, which
# gate_REVIEW refuses, is judged by `<why \` and reads as a sentence (achado #2 of the mission's
# review r2). Caught by "pipe: a grade row holding an escaped pipe is read as gate_REVIEW splits it,
# so a fill-in rationale with one fails review" (check-worker.sh).
mut_WORKER_pipe_cut_raw() {
  sed -i '/^round_unjustified() {/,/^}/ s@^      n = cells(\$0, c)$@      n = split($0, c, "|")@' "${1%/*}/sdd-worker"
}
# The grade is cut at every `|` again: a criterion holding `\|` moves its B out of the Grade column
# and leaves an A there, a round gate_REVIEW refuses read as graded A. Caught by "pipe: a grade row
# holding an escaped pipe is read as gate_REVIEW splits it, so a fill-in rationale with one fails
# review" (check-worker.sh).
mut_WORKER_pipe_grades_cut_raw() {
  sed -i '/^round_grades() {/,/^}/ s@^      n = cells(\$0, c)$@      n = split($0, c, "|")@' "${1%/*}/sdd-worker"
}
# The rejoin asks "does the piece end in a backslash" instead of the parity of the run: `\\|`, a
# literal backslash against a real delimiter, glues two cells, and an A row reads its rationale as
# the grade. Caught by "pipe: a grade row holding an escaped pipe is read as gate_REVIEW splits it,
# so a fill-in rationale with one fails review" (check-worker.sh).
mut_WORKER_pipe_parity_lost() {
  sed -i "/^GRADE_ROW_AWK='\$/,/^'\$/ s@return (length(s) - length(t)) % 2 }@return (length(s) - length(t)) > 0 }@" "${1%/*}/sdd-worker"
}
# A signed mission cap of zero, which the runner reads as no ceiling, is no longer stopped at the
# delegation: the stop falls to the loop over the configs and accuses a .sdd/config.sh that does
# not set the key (achado #3 of the mission's review r2). Caught by "zero: a signed mission cap of
# zero stops budget naming the delegation, never a config that does not set it" (check-worker.sh).
mut_WORKER_zero_signed_unchecked() {
  sed -i '/^cmd_budget() {/,/^}/ s@^  if ! \[\[ "\$mcap" =~ \[1-9\] \]\]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# Only the campaign's checkout is read for the pager again: `sdd run` runs in the mission's worktree
# and pages from that checkout's .sdd/config.sh, so a worktree that leaves ON_ESCALATION_CMD empty
# stops the line with rc 3 and nobody is told, while level answers the signed pr (achado #1 of the
# mission's review r3). Caught by "pager: a mission worktree whose config leaves ON_ESCALATION_CMD
# empty lowers the level to assisted and names that file, and a worktree with no mission of the
# campaign is not read" (check-worker.sh).
mut_WORKER_pager_root_only() {
  sed -i '/^effective_level() {/,/^}/ s|^    for wt in "\${SET_CHECKOUTS\[@\]}"; do$|    for wt in "$root"; do|' "${1%/*}/sdd-worker"
}
# The stop names the campaign's file whatever checkout has no pager: the owner told to write a
# pager that is already there, and the worktree's left empty. Caught by "pager: a mission worktree
# whose config leaves ON_ESCALATION_CMD empty lowers the level to assisted and names that file, and a
# worktree with no mission of the campaign is not read" (check-worker.sh).
mut_WORKER_pager_file_misnamed() {
  sed -i '/^effective_level() {/,/^}/ s@ is empty in \$wt/\.sdd/config\.sh"; return 0$@ is empty in $root/.sdd/config.sh"; return 0@' "${1%/*}/sdd-worker"
}
# The separator is known by its grade cell again, not by every cell: a criterion graded `---` is
# skipped as a separator, and the round reads as graded A with no grade for it (achado #8 of the
# mission's review r5). Caught by "sep: the header and the separator are known by the shape of the
# line, so a criterion graded --- is read and is not A" (check-worker.sh).
mut_WORKER_sep_by_grade() {
  sed -i "/^GRADE_ROW_AWK='\$/,/^'\$/ s@^  for (i = 2; i <= last; i++) if (trim(f\[i\]) !~ /^:?-+:?\$/) sep = 0\$@  if (trim(f[3]) !~ /^:?-+:?\$/) sep = 0@" "${1%/*}/sdd-worker"
}
# The header is any row whose criterion reads `Criterion`, not only the first: a criterion row so
# named, graded B, is skipped. Caught by "sep: the header and the separator are known by the shape
# of the line, so a criterion graded --- is read and is not A" (check-worker.sh).
mut_WORKER_sep_header_anywhere() {
  sed -i "/^GRADE_ROW_AWK='\$/,/^'\$/ s@^  if (rows_seen == 1 \&\& trim(c) == \"Criterion\") return 0\$@  if (trim(c) == \"Criterion\") return 0@" "${1%/*}/sdd-worker"
}
# The rationale reader skips a row by its criterion cell again: `| --- | A | --- |`, graded A by the
# grade reader, has its fill-in rationale never read. Caught by "sep: the header and the separator
# are known by the shape of the line, so a criterion graded --- is read and is not A" (check-worker.sh).
mut_WORKER_sep_unjustified_by_criterion() {
  sed -i '/^round_unjustified() {/,/^}/ s@^      if (!graded(c, n)) next$@      if (trim(c[2]) ~ /^:?-+:?$/) next@' "${1%/*}/sdd-worker"
}
# The mission folder is no longer checked for what git has not committed: a round on disk graded A
# authorizes the merge of a head whose round grades B (achado #18 of the mission's review r5).
# Caught by "committed: a mission folder with a change not committed, staged, untracked or ignored
# fails review" (check-worker.sh).
mut_WORKER_committed_unchecked() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ -n "\$dirty" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# An ignored file of the mission folder is no longer seen: a round the repo's ignore rules hide is
# read from the disk and never carried by the head. Caught by "committed: a mission folder with a
# change not committed, staged, untracked or ignored fails review" (check-worker.sh).
mut_WORKER_committed_ignored_unseen() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@ status --porcelain --untracked-files=all --ignored -- \. @ status --porcelain --untracked-files=all -- . @' "${1%/*}/sdd-worker"
}

mut_WORKER_pr_ready_rewrites_index() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s/GIT_OPTIONAL_LOCKS=0 \(git -C "\$dir" -c core\.quotePath=false status\)/\1/' "${1%/*}/sdd-worker"
}
# The reviewed head no longer has to be an ancestor of the head: a round over a commit the pull
# request dropped reads as a review of this history, while Git errors still block. Caught
# by "range: a commit after the reviewed head that touches code, a merge resolution and a reviewed
# head the pull request does not carry each fail review" (check-worker.sh).
mut_WORKER_range_ancestry_unchecked() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  anc=0; git .* || anc=\$?$@&; [ "$anc" -ne 1 ] || anc=0@' "${1%/*}/sdd-worker"
}
# Each commit of the range is judged by the diff between the two ends again: a change to code made
# after the round and reverted before the head is never seen (achado #10 of the mission's review r5).
# Caught by "range: a commit after the reviewed head that touches code, a merge resolution and a
# reviewed head the pull request does not carry each fail review" (check-worker.sh).
mut_WORKER_range_endpoints_only() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@ diff-tree -r -m --no-commit-id --name-only "\$c" @ diff --no-renames --name-only "$rh" "$head" @' "${1%/*}/sdd-worker"
}
# A merge commit of the range is read with no diff, as git shows one by default: the resolution of
# a merge whose two parents touch the mission folder alone changes code unseen. Caught by "range: a
# commit after the reviewed head that touches code, a merge resolution and a reviewed head the pull
# request does not carry each fail review" (check-worker.sh).
mut_WORKER_range_merge_unseen() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@ diff-tree -r -m --no-commit-id @ diff-tree -r --no-commit-id @' "${1%/*}/sdd-worker"
}
# The receipt's payload is matched before the newest is chosen again: a newest receipt cut short
# drops out, and an older receipt for the head decides (achado #11 of the mission's review r5).
# Caught by "receipt: the newest comment of the bot with the marker is the receipt, and one that does
# not parse fails codex" (check-worker.sh).
mut_WORKER_receipt_parsed_first() {
  sed -i '/^codex_receipt_verdict() {/,/^}/ s@| \.body | select(contains("codex-review-state:v1"))\]@| .body | select(test("codex-review-state:v1 \\\\{.*\\\\} -->"))]@' "${1%/*}/sdd-worker"
}
# Every comment of the bot is a receipt, the marker no longer asked for: a remark of the bot after
# its receipt for the head reads as a receipt that does not parse. Caught by "receipt: the newest
# comment of the bot with the marker is the receipt, and one that does not parse fails codex"
# (check-worker.sh).
mut_WORKER_receipt_any_comment() {
  sed -i '/^codex_receipt_verdict() {/,/^}/ s@| \.body | select(contains("codex-review-state:v1"))\]@| .body]@' "${1%/*}/sdd-worker"
}

mut_WORKER_ready_ignores_junction_results() {
  sed -i '/^review_junctions_ready()/,/^}/ s|if ! grep -Fqx -- "$junction" <<< "$results"; then|if false; then|' "${1%/*}/sdd-worker"
}

# Every worktree of the repo joins the set again, whether or not it holds a mission of the
# campaign: budget and level execute the .sdd/config.sh of a branch where no `sdd run` of the
# campaign runs, and its cap, pager and HANDOFF_DIR decide the answer (achado #3 of the mission's
# review r5). Caught by "narrow: budget, level, allows and next read the config of the campaign's
# checkout and of the worktrees that hold a mission of it, and of no other" (check-worker.sh).
mut_WORKER_narrow_every_checkout() {
  sed -i '/^campaign_set() {/,/^}/ s@^    if \[ -n "\$held" \] && \[ "\$wt" != "\$root" \]; then$@    if [ "$wt" != "$root" ]; then@' "${1%/*}/sdd-worker"
}
# A git worktree list that failed reads as a list with the campaign's checkout alone: budget sums
# fewer missions, level reads fewer pagers, next plans a lot in flight again (achado #24 of the
# mission's review r5). Caught by "listed: a git worktree list that fails, before or after printing,
# stops budget, level and next with rc 1 naming the call, and allows asks" (check-worker.sh).
mut_WORKER_listed_failure_swallowed() {
  sed -i '/^checkouts_of() {/,/^}/ s@^  if \[ "\$rc" -ne 0 \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# budget goes on past a set that did not read, over the campaign's checkout alone: zero missions
# and rc 0 where the listing failed. Caught by "listed: a git worktree list that fails, before or
# after printing, stops budget, level and next with rc 1 naming the call, and allows asks"
# (check-worker.sh).
mut_WORKER_listed_budget_goes_on() {
  sed -i '/^cmd_budget() {/,/^}/ s@^  if ! campaign_set "\$root" "\$campaign"; then printf .no spend — %s\\n. "\$SET_WHY"; return 1; fi$@  campaign_set "$root" "$campaign" || :@' "${1%/*}/sdd-worker"
}
# The sum is compared with the ceiling as binary floats again, not in cents: 0.10 + 0.70 sums to
# 0.7999999999999999 and never reaches a ceiling of 0.80 (achado #4 of the mission's review r5).
# Caught by "spend: the spend reaches its ceiling in cents, the mission cap is printed as signed and
# refused below one cent, and a config value the runner refuses stops budget" (check-worker.sh).
mut_WORKER_spend_float_compare() {
  sed -i '/^cmd_budget() {/,/^}/ s@| "\\(\$spent) \\(\$ceiling) \\(\$spent >= \$ceiling) @| "\\($spent) \\($ceiling) \\(. >= ($cap | tonumber)) @' "${1%/*}/sdd-worker"
}
# The mission cap is printed with two decimals again, not as signed: 0.015 reaches `sdd run` as
# 0.01 or 0.02, and 0.004 as 0.00, the runner's no ceiling (achado #5 of the mission's review r5).
# Caught by "spend: the spend reaches its ceiling in cents, the mission cap is printed as signed and
# refused below one cent, and a config value the runner refuses stops budget" (check-worker.sh).
mut_WORKER_spend_cap_rounded() {
  sed -i '/^cmd_budget() {/,/^}/ s| "\${#ms\[@\]}" "\$mcap"$| "${#ms[@]}" "$(LC_ALL=C printf %.2f "$mcap")"|' "${1%/*}/sdd-worker"
}
# A signed mission cap below one cent holds again: 0.004 is a cap the cents of the campaign cannot
# hold, and `%.2f` used to print it as the runner's no ceiling (achado #5 of the mission's review
# r5). Caught by "spend: the spend reaches its ceiling in cents, the mission cap is printed as signed
# and refused below one cent, and a config value the runner refuses stops budget" (check-worker.sh).
mut_WORKER_spend_below_cent_holds() {
  sed -i '/^cmd_budget() {/,/^}/ s@^  if \[\[ "\$mcap" =~ ^0+\\\.00 \]\]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The runner's grammar of BUDGET_MISSION_USD is no longer applied to the config: 1e2, +5 or a
# blank, which jq reads as numbers and the runner refuses, hold as a cap (achado #21 of the
# mission's review r5). Caught by "spend: the spend reaches its ceiling in cents, the mission cap is
# printed as signed and refused below one cent, and a config value the runner refuses stops budget"
# (check-worker.sh).
mut_WORKER_spend_grammar_unchecked() {
  sed -i '/^cmd_budget() {/,/^}/ s@^      \*\[!0-9\.\]\* | \. | \*\.\*\.\*)$@      __no_value_is_this__)@' "${1%/*}/sdd-worker"
}
# The config is sourced from the cwd of the caller again: a relative include in a worktree's file
# reads the caller's checkout, or nothing, and the cap and pager of the worktree are missed
# (achado #38 of the mission's review r5). Caught by "cwd: a config is sourced from its own
# checkout, and a HANDOFF_DIR in the set other than the campaign checkout's stops budget, level and
# next naming the file" (check-worker.sh).
mut_WORKER_cwd_caller_cwd() {
  sed -i -e '/^config_key() {/,/^}/ s@^  ( set +eu; CDPATH=.. cd -- "\$1" || exit 0$@  ( set +eu@' \
    -e '/^config_key() {/,/^}/ s@^    \. \./\.sdd/config\.sh > /dev/null@    . "$cfg" > /dev/null@' "${1%/*}/sdd-worker"
}
# A HANDOFF_DIR in a worktree of the set other than the root's is no longer read: the runner there
# looks for its missions where the worker does not, and budget, level and next answer as if it
# agreed (achado #37 of the mission's review r5). Caught by "cwd: a config is sourced from its own
# checkout, and a HANDOFF_DIR in the set other than the campaign checkout's stops budget, level and
# next naming the file" (check-worker.sh).
mut_WORKER_cwd_handoff_dir_unchecked() {
  sed -i '/^campaign_set() {/,/^}/ s@^      if \[ "\$whd" != "\$hd" \]; then$@      if false; then@' "${1%/*}/sdd-worker"
}
# The lots: of a delegation is no longer read against the table: the template's own value, whose
# words L1 and L2 the asked lot finds, signs, and a full delegation left with it approves the
# uncapped L1 (achado #1 of the mission's review r5). Caught by "lots: a lots: that is not all or a
# list of the table's lots, the template's own among them, is illegible to every verb"
# (check-worker.sh).
mut_WORKER_lots_unchecked() {
  sed -i '/^delegation_legible() {/,/^}/ s@^  if \[ "\$v" != all \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The word all is taken among other words: `all L1` reads as a list whose words are all lots, and
# signs. Caught by "lots: a lots: that is not all or a list of the table's lots, the template's own
# among them, is illegible to every verb" (check-worker.sh).
mut_WORKER_lots_all_among_words() {
  sed -i '/^delegation_legible() {/,/^}/ s#^      for l in \${table\[@\]+"\${table\[@\]}"}; do#      for l in all ${table[@]+"${table[@]}"}; do#' "${1%/*}/sdd-worker"
}
# A pull request from a fork is counted as the lot's again: one merged from a branch of the same
# name makes the lot done while it never ran (achado #6 of the mission's review r5). Caught by
# "fork: a pull request from a fork is not the lot's, and an answer that does not say whose it is
# is not read" (check-worker.sh).
mut_WORKER_fork_counted() {
  sed -i '/^pr_states() {/,/^}/ s@then \.\[\] | select(\.isCrossRepository == false) | @then .[] | @' "${1%/*}/sdd-worker"
}
# An element that does not say whose it is is read as a fork's: an answer off the contract hides
# the repository's own merged pull request, and the lot is sent to run again. Caught by "fork: a
# pull request from a fork is not the lot's, and an answer that does not say whose it is is not
# read" (check-worker.sh).
mut_WORKER_fork_field_unchecked() {
  sed -i '/^pr_states() {/,/^}/ s@ and (\.isCrossRepository | type) == "boolean")$@)@' "${1%/*}/sdd-worker"
}
# The merge is read only for a mission every copy of which is approved, the old order: a stale copy
# in an old worktree stops the campaign on approve over a lot merged long ago (achado #7 of the
# mission's review r5). Caught by "stale: a lot whose pull request merged is done though a stale
# copy is not approved, and the merge is read before approve" (check-worker.sh).
mut_WORKER_stale_merge_after_approval() {
  sed -i '/^cmd_next() {/,/^}/ s@^    if \[ -n "\$branch" \]; then$@    if [ -n "$branch" ] \&\& [ -z "$pend" ]; then@' "${1%/*}/sdd-worker"
}
# The file is no longer compared with the copy the signature was written from: an edit saved
# between the copy and the move is lost under the move, and the file is signed (achado #23 of the
# mission's review r5). Caught by "kept: an edit saved while the signature is written is kept and
# nothing is signed, and a write that fails says so" (check-worker.sh).
mut_WORKER_kept_unchecked() {
  sed -i '/^delegation_write_signed() {/,/^}/ s@^  if ! cmp -s "\$seen" "\$f"; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The effective level reads the campaign's files again instead of its one copy: an edit landing
# after the digest is granted under the old signature (achado #25 of the mission's review r5).
# Caught by "once: the level, the lots and the ceilings a verb authorizes are the ones whose digest
# it checked" (check-worker.sh).
mut_WORKER_once_reads_live() {
  sed -i '/^effective_level() {/,/^}/ s@^  src="\$TERMS_COPY"$@  src="$dir"@' "${1%/*}/sdd-worker"
}
# The review item no longer asks for a row of every criterion: a round whose grade table carries
# the bold Overall row alone, graded A, is ready (achado #1 of the mission's review r6).
# Caught by "criteria: a round that leaves out the row of a criterion fails review and names it, an A
# in every row present is not an A in every criterion" (check-worker.sh).
mut_WORKER_criteria_unchecked() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ -n "\$missing" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The criteria are counted, not found: a round with one criterion written twice in place of another
# carries eight rows and reads as graded on every criterion.
# Caught by "criteria: a round that leaves out the row of a criterion fails review and names it, an A
# in every row present is not an A in every criterion" (check-worker.sh).
mut_WORKER_criteria_counted() {
  sed -i -e '/^round_missing() {/,/^}/ s@ seen\[trim(k)\] = 1$@ rows++@' \
    -e '/^round_missing() {/,/^}/ s@if (!(want\[i\] in seen))@if (i > rows)@' "${1%/*}/sdd-worker"
}
# The criteria reader no longer stops at the next heading: a criterion row moved below the grade
# table, into the findings, counts as graded.
# Caught by "criteria: a round that leaves out the row of a criterion fails review and names it, an A
# in every row present is not an A in every criterion" (check-worker.sh).
mut_WORKER_criteria_past_heading() {
  sed -i "/^GRADE_TABLE_AWK='\$/,/^'\$/ s/if (table) exit; next/next/" "${1%/*}/sdd-worker"
}
# The base is no longer read: a mission merged into it whose worktree was removed, with the
# campaign's checkout behind, is found nowhere, next plans its lot again and budget forgets its
# spend (achado #2 of the mission's review r6). Caught by "gone: a merged mission whose worktree was
# removed is found in the base, counted once, and a base that does not read stops budget, level and
# next" (check-worker.sh).
mut_WORKER_gone_base_unread() {
  sed -i '/^campaign_set() {/,/^}/ s@^  if ! base_copies "\$root" "\$hd" "\$id"; then SET_WHY="\$BASE_WHY"; return 1; fi$@  BASE_DIRS=()@' "${1%/*}/sdd-worker"
}
# A base that does not read is read as a base with no mission: an upstream whose ref is gone, or a
# git that fails on it, leaves the set on disk alone, a smaller sum and a lot planned again, in
# silence. Caught by "gone: a merged mission whose worktree was removed is found in the base, counted
# once, and a base that does not read stops budget, level and next" (check-worker.sh).
mut_WORKER_gone_failure_swallowed() {
  sed -i '/^campaign_set() {/,/^}/ s@^  if ! base_copies "\$root" "\$hd" "\$id"; then SET_WHY="\$BASE_WHY"; return 1; fi$@  base_copies "$root" "$hd" "$id" || :@' "${1%/*}/sdd-worker"
}
# The act names the temporary copy of the base it read, a file that goes when the verb exits, in
# place of `<upstream>:<path>`. Caught by "gone: a merged mission whose worktree was removed is found
# in the base, counted once, and a base that does not read stops budget, level and next"
# (check-worker.sh).
mut_WORKER_gone_copy_shown() {
  sed -i '/^cmd_next() {/,/^}/ s@^  \[ -z "\${BASE_COPY:-}" \] || act=.*$@  :@' "${1%/*}/sdd-worker"
}
# The comment of cmd_next stops declaring that a merged pull request of an earlier use of the same
# branch name makes the lot done (achado #5 of the mission's review r6): the limit is kept, and
# silent. Caught by "reuse: cmd_next and docs/worker.md declare that a merged pull request of an
# earlier use of the branch name makes the lot done, with the measure" (check-worker.sh).
mut_WORKER_reuse_limit_dropped() {
  sed -i '/^# a merged pull request of an earlier use of the same branch name makes the lot done/d' "${1%/*}/sdd-worker"
}
# Skipping the review body check clears a finding with no disposition.
# Caught by "review findings have verified dispositions" (check-worker.sh).
mut_WORKER_body_disposition_unchecked() {
  sed -i '/^review_findings_ready() {/,/^}/ s@^    if ! jq -e .*review_disposition_proof .*; then$@    if false; then@' "${1%/*}/sdd-worker"
}
# A reply that always says Fixed loses the disposition's verified outcome.
mut_WORKER_reply_forces_fixed() {
  sed -i '/^review_reply_body() {/,/^}/ s@"${outcome\^}"@Fixed@' "${1%/*}/sdd-worker"
}
# A reply that uses CodeRabbit's edited fingerprint fails to prove the earlier finding.
mut_WORKER_reply_uses_edited_fingerprint() {
  sed -i '/^cmd_review_findings() {/,/^}/ s@^    body="$(review_reply_body "\$proof")"$@    body="$(review_reply_body "${proof% *} $(jq -r .fingerprint <<< "$record")")"@' "${1%/*}/sdd-worker"
}
# An edited worker reply can hide a recorded follow-up if its ID does not select the thread.
mut_WORKER_comment_claim_ignored() {
  sed -i '/^review_findings_ready() {/,/^}/ s@^      any(.*\$claims\.comment.*) or$@      false or@' "${1%/*}/sdd-worker"
}
# A published claim keeps a resolved thread's follow-ups under verification.
mut_WORKER_historical_claims_ignored() {
  sed -i '/^review_historical_claims() {/,/^}/ s@^  if \[ "\$3" = "\[\]" \]; then$@  if true; then@' "${1%/*}/sdd-worker"
}
# A known follow-up cannot stand in for the original finding or the worker reply.
mut_WORKER_displaced_followup_ignored() {
  sed -i '/^review_followup_positions() {/,/^}/ s@^  if \[ -n "\$displaced_comment" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The worker must check a known follow-up's position before any remote write.
mut_WORKER_prewrite_followup_position_ignored() {
  sed -i '/^cmd_review_findings() {/,/^}/ s@^    review_followup_positions .* || return .*@    :@' "${1%/*}/sdd-worker"
}
# An initial empty inventory cannot stand in for verified historical claims.
mut_WORKER_empty_history_reused() {
  sed -i '/^cmd_review_findings() {/,/^}/ s@^    if \[ "\$GH_THREADS" = "\[\]" \]; then history=""; fi$@    :@' "${1%/*}/sdd-worker"
}
# A follow-up recorded in the current round needs a matching comment in the inventory.
mut_WORKER_missing_comment_ignored() {
  sed -i '/^review_findings_ready() {/,/^}/ s@^  if \[ -n "\$missing_comment" \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# Without the status verdict, an untested head can merge.
# Caught by "merge requires local ci on the tested head" (check-worker.sh).
mut_WORKER_local_ci_ignored() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s@^  if \[ "\$ci" != success \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# Skipping the grill check lets the PR body misstate a committed decision.
# Caught by "merge binds answers and consent to head" (check-worker.sh).
mut_WORKER_grill_body_unchecked() {
  sed -i '/^cmd_pr_ready() {/,/^}/ s/^  pr_grill_ready .*$/  :/' "${1%/*}/sdd-worker"
}
# The campaign ceiling is read between acts again (achado #3 of the mission's review r6): with
# 9.50 left of 200 and a mission cap of 40, budget answers rc 0 and the next run may end past the
# ceiling. Caught by "ceiling: budget stops on a no room line when what is left of the campaign
# ceiling, in cents, is below the signed mission cap, opens at an equal one, and the command,
# docs/worker.md, the template and cmd_budget write the rule" (check-worker.sh).
mut_WORKER_ceiling_room_unchecked() {
  sed -i '/^cmd_budget() {/,/^}/ s@^  if \[ "\$reached" != true \] && \[ "\$short" = true \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# The mission cap made cents by a rounded binary product: 0.014 becomes one cent, which the one cent
# left holds, and the run capped there may spend 0.004 past the ceiling. Caught by "ceiling: …"
# (check-worker.sh), the world sub.
mut_WORKER_ceiling_cap_rounded() {
  sed -i '/^cmd_budget() {/,/^}/ s@^         | (\$m | split("\.") | .* as \$mission$@         | ($m | tonumber * 100 | round) as $mission@' "${1%/*}/sdd-worker"
}
# What is left compared with the cap as binary floats, not in cents: 1.40 less 0.10 + 0.20 is
# 1.0999999999999999, below a cap of 1.10, and a run that fits is refused (and 8.51 less 8.50 is
# below 0.01). Caught by "budget: at the ceiling or above it the verb leaves rc 1" and by
# "ceiling: …", the world binary (check-worker.sh).
mut_WORKER_ceiling_float_compare() {
  sed -i '/^cmd_budget() {/,/^}/ s@ \\(\$ceiling - \$spent < \$mission)"@ \\(($cap | tonumber) - . < ($m | tonumber))"@' "${1%/*}/sdd-worker"
}
# The current Codex accounting can leave actual USD unknown. A normal signed delegation
# without the extra term must not give the runner permission to spend under that exception.
mut_WORKER_codex_unknown_cost_unchecked() {
  sed -i '/^codex_cost_consent() {/,/^}/ s@^  if \[ "\$(fm_value "\$LEVEL_SIGNED_TERMS" allow_unknown_cost)" != true \]; then$@  if false; then@' "${1%/*}/sdd-worker"
}
# Estimated API usage belongs to the separate subtotal. Treating it as actual spend makes
# the signed ceiling claim that it covers billing the harness did not report.
mut_WORKER_codex_estimate_billed() {
  sed -i 's@row.get("cost_usd") for row in rows@(row.get("cost_usd") if row.get("cost_usd") is not None else row.get("estimated_cost_usd")) for row in rows@' "${1%/*}/sdd-worker"
}
# A left equal to the mission cap stops: the run that would end the campaign at its ceiling exactly
# is refused. Caught by "budget: at the ceiling or above it the verb leaves rc 1" (the boundary
# leaves one cent, the cap of 0.01) and by "ceiling: …", the world equal (check-worker.sh).
mut_WORKER_ceiling_equal_stops() {
  sed -i '/^cmd_budget() {/,/^}/ s@ \\(\$ceiling - \$spent < \$mission)"@ \\($ceiling - $spent <= $mission)"@' "${1%/*}/sdd-worker"
}
# The cap compared is the last one a .sdd/config.sh of the set assigns, not the signed one: 12.5
# in the config fits the 20.00 left under a signed 40, and budget opens a run the rule says it
# stops. Caught by "ceiling: …" (check-worker.sh), the world strict.
mut_WORKER_ceiling_effective_compared() {
  sed -i '/^cmd_budget() {/,/^}/ s@--arg m "\$mcap" --arg scope@--arg m "$run" --arg scope@' "${1%/*}/sdd-worker"
}
# The comment of cmd_budget stops writing the no room line (decision 2 of the owner on the
# mission's review r6): the rule is kept, and its line goes unsaid. Caught by "ceiling: …"
# (check-worker.sh), the item cmd_budget rule.
mut_WORKER_ceiling_rule_dropped() {
  sed -i '/^# `no room — campaign US\$ <spent> of <ceiling>/d' "${1%/*}/sdd-worker"
}
# The lot of every act read from the call again, the flag the session passed deciding how: `merge
# --lot L1` over the pull request of the L6a capped at plan is allowed at merge (decision 3 of the
# owner on the mission's review r6). Caught by "derived: …" (check-worker.sh), the reproduction.
mut_WORKER_derived_lot_label() {
  sed -i '/^cmd_allows() {/,/^}/ s#^  for e in "\${LOT_ACTS\[@\]}"; do \[ "\$e" != "\$2" \] || by=lot; done$#  [ "$given" != --lot ] || by=lot#' "${1%/*}/sdd-worker"
}
# The campaign of the mission unchecked: a mission of another campaign on L1 is read as a mission of
# this one, and merge is allowed. Caught by "derived: …" (check-worker.sh), the world another
# campaign.
mut_WORKER_derived_campaign_unchecked() {
  sed -i '/^cmd_allows() {/,/^}/ s@^    elif \[ "\$mc" != "\$id" \]; then$@    elif false; then@' "${1%/*}/sdd-worker"
}
# A mission whose lot: is empty is read as no lot, which answers the signed level over every ceiling.
# Caught by "derived: …" (check-worker.sh), the world no lot.
mut_WORKER_derived_no_lot_as_none() {
  sed -i '/^cmd_allows() {/,/^}/ s@^    elif \[ -z "\$lot" \]; then$@    elif false; then@' "${1%/*}/sdd-worker"
}
# The file that named the lot left out of the reason of a lot not covered: the owner reads a lot and
# not where it came from. Caught by "derived: …" (check-worker.sh), the worlds of the template's lot,
# of L2 and of L9.
mut_WORKER_derived_from_unnamed() {
  sed -i '/^cmd_allows() {/,/^}/ s@^    effective_level "\$1" "\$lot" "\${mf:+the lot: of \$mf}"$@    effective_level "$1" "$lot"@' "${1%/*}/sdd-worker"
}
# plan taken out of the acts asked by lot: a plan, whose mission does not exist yet, can no longer be
# asked at all. Caught by "allows: the five levels by the seven acts answer the table, 35 of 35" and
# by "derived: …" (check-worker.sh).
mut_WORKER_derived_plan_by_mission() {
  sed -i 's@^LOT_ACTS=(plan)$@LOT_ACTS=()@' "${1%/*}/sdd-worker"
}
# A folder with no 00-missao.md read as a mission: it asks, as a mission of another campaign,
# instead of naming the file as the usage error it is. Caught by "derived: …" (check-worker.sh), the
# worlds no 00-missao.md and no folder.
mut_WORKER_derived_missing_file_asks() {
  sed -i '/^cmd_allows() {/,/^}/ s@^    if \[ ! -f "\$mf" \]; then$@    if false; then@' "${1%/*}/sdd-worker"
}
# campaign_set compares the HANDOFF_DIR of a worktree of the set as written again, and the runner
# reads it normalised (load_config): `././docs/handoffs//` there and `docs/handoffs` in the campaign
# checkout are one folder to the runner, and budget and level stop on them with rc 1, `no spend` and
# `assisted — unread` (P2 of the Codex on PR #414). Caught by "spelling: …" (check-worker.sh).
mut_WORKER_handoff_dir_unnormalized() {
  sed -i '/^campaign_set() {/,/^}/ { /^      dir_normalise whd$/d }' "${1%/*}/sdd-worker"
}

# The delta round (ADR 0023): review_base_line is the one judgement `sdd review-base` and the REVIEW
# boot prompt read. Each mutant drops one of its rules; caught by the "review-base: …" assertions
# of check-gates.sh (rules 3–6) and by the query probe of check-coordination.sh (the lock).
mut_RUN_review_base_absent_as_base() {
  sed -i '/^review_base_line()/,/^}/ s|if \[ "$v" = "$FRONTMATTER_ABSENT" \]; then|if false; then|' "$1"
}
mut_RUN_review_base_commit_unchecked() {
  sed -i '/^review_base_line()/,/^}/ s|\[ -n "$sha" \] \|\| { printf "full|[ -n "$v" ] \|\| { printf "full|' "$1"
}
mut_RUN_review_base_ancestry_unchecked() {
  sed -i '/^review_base_line()/,/^}/ s|if \[ "$rc" -ne 0 \]; then|if false; then|' "$1"
}
mut_RUN_review_base_merge_ignored() {
  sed -i '/^review_base_line()/,/^}/ s|if git -C "$REPO_ROOT" merge-base --is-ancestor "$integrated" "$official" 2>/dev/null; then|if true; then|' "$1"
}
# A round git does not carry is a base again: the retry of a session that wrote its round and died
# reviews only the delta from a head no finished round read (CodeRabbit on PR #452). Caught by
# "delta base: a round git does not carry …" (check-gates.sh), which reads all three worlds.
mut_RUN_review_base_uncommitted_round() {
  sed -i '/^review_base_line()/,/^}/ s|^\( *\)if \[ -n "$st" \]; then$|\1if false; then|' "$1"
}
# The ignore rules hide the round again: an ignored round on disk reads as committed. Caught by the
# ignored world of the same assertion.
mut_RUN_review_base_ignored_round_unseen() {
  sed -i '/^review_base_line()/,/^}/ s| status --porcelain --untracked-files=all --ignored -- "$last" | status --porcelain --untracked-files=all -- "$last" |' "$1"
}
# The status of rule 2 takes git's optional locks again: the query, admitted without the checkout
# lock, takes index.lock and rewrites the index (r3 of 20261119-l1b-a-rodada-delta). Caught by
# "delta base: the query leaves the index as it found it, …" (check-gates.sh).
mut_RUN_review_base_status_locks_index() {
  sed -i '/^review_base_line()/,/^}/ s|st="$(GIT_OPTIONAL_LOCKS=0 git -C "$REPO_ROOT" status |st="$(git -C "$REPO_ROOT" status |' "$1"
}
# A git status that fails is discarded: the empty answer reads as a committed round, and the round
# on disk becomes a base (r3 of 20261119-l1b-a-rodada-delta). Caught by "delta base: a git status
# that fails answers full and names the round, …" (check-gates.sh), under a git stub that fails
# exactly that status.
mut_RUN_review_base_status_failure_committed() {
  sed -i '/^review_base_line()/,/^}/ s|--ignored -- "$last" 2>/dev/null)"; then|--ignored -- "$last" 2>/dev/null \|\| true)"; then|' "$1"
}
# The shape is capped at 40 hex again: the 64-hex head of a SHA-256 repository reads as no commit,
# and every round there is full (CodeRabbit on PR #452). Caught by "delta base: the 64-hex
# reviewed_head of a SHA-256 repository is a base" (check-gates.sh).
mut_RUN_review_base_sha256_refused() {
  sed -i '/^review_base_line()/,/^}/ s|\^\[0-9a-f\]{7,64}\$|^[0-9a-f]{7,40}$|' "$1"
}
mut_RUN_review_prompt_delta_dropped() {
  sed -i '/^phase_extra()/,/^}/ s|^    review_delta_prompt ;;$|    ;;|' "$1"
}
mut_COORD_review_base_locked() {
  sed -i '/^coordination_enter()/,/^}/ s/^    boot|note-manual|/    review-base|boot|note-manual|/' "$1"
}
# review_head_ok is the gate's half (I3): each rule has its world in check-gates.sh.
mut_REVIEW_head_sha_unchecked() {
  sed -i '/^review_head_ok()/,/^}/ s|if \[ -z "$sha" \]; then|if false; then|' "$1"
}
mut_REVIEW_head_ancestry_unchecked() {
  sed -i '/^review_head_ok()/,/^}/ s|if ! git -C "$REPO_ROOT" merge-base --is-ancestor "$sha" HEAD 2>/dev/null; then|if false; then|' "$1"
}
mut_REVIEW_head_range_unchecked() {
  sed -i '/^review_head_ok()/,/^}/ s|if ! hat_path_allowed "$p" "$globs"; then|if false; then|' "$1"
}
mut_REVIEW_head_reads_last_touch() {
  sed -i '/^review_head_ok()/,/^}/ s| log -1 --diff-filter=A --format=%H -- "$round"| log -1 --format=%H -- "$round"|' "$1"
}
mut_REVIEW_head_absent_refused() {
  sed -i '/^review_head_ok()/,/^}/ s|frontmatter_has "$round" reviewed_head \|\| return 0|frontmatter_has "$round" reviewed_head \|\| return 1|' "$1"
}
# The commit of the round is read with the repo's log.showSignature again: a signed round's capture
# carries the verification line, the range diff fails, and the round is refused for the wrong
# reason (CodeRabbit on PR #452). Caught by "gate_REVIEW: the round's commit is read with no
# signature output, and the range still refuses" (check-gates.sh), which names l1b-outside.txt.
mut_REVIEW_head_signature_shown() {
  sed -i '/^review_head_ok()/,/^}/ s| -c log.showSignature=false log -1 | log -1 |' "$1"
}
# A range diff that fails is discarded again, as before the fix: the loop reads nothing and the
# round passes, fail open. Caught by "gate_REVIEW: a range diff that fails refuses the round, naming
# it" (check-gates.sh), under a git stub that fails exactly that diff.
mut_REVIEW_head_diff_failure_passes() {
  sed -i '/^review_head_ok()/,/^}/ s|"$sha" "$rc_commit" 2>/dev/null)"; then|"$sha" "$rc_commit" 2>/dev/null \|\| true)"; then|' "$1"
}
# The range is listed with git's default quoting again: a non-ASCII name inside the reviewer's
# writes: comes back quoted, matches no glob, and the round is refused (r3 of
# 20261119-l1b-a-rodada-delta). Caught by "gate_REVIEW: a non-ASCII path inside the reviewer's
# writes: in the range passes" (check-gates.sh), and by the range-diff stub, which fails the spelling
# with the option only.
mut_REVIEW_head_range_quoted() {
  sed -i '/^review_head_ok()/,/^}/ s| -c core.quotePath=false diff --name-only --no-renames "$sha" "$rc_commit"| diff --name-only --no-renames "$sha" "$rc_commit"|' "$1"
}
mut_REVIEW_head_rename_detection() {
  sed -i '/^review_head_ok()/,/^}/ s|diff --name-only --no-renames|diff --name-only|' "$1"
}
# The gate's shape is capped at 40 hex again: a SHA-256 repository's round is refused as no commit.
# Caught by "gate_REVIEW: a 64-hex reviewed_head of a SHA-256 repository reaches the range rule".
mut_REVIEW_head_sha256_refused() {
  sed -i '/^review_head_ok()/,/^}/ s|\^\[0-9a-f\]{7,64}\$|^[0-9a-f]{7,40}$|' "$1"
}

CATALOG=(
  REVIEW_head_sha_unchecked
  REVIEW_head_ancestry_unchecked
  REVIEW_head_range_unchecked
  REVIEW_head_reads_last_touch
  REVIEW_head_absent_refused
  REVIEW_head_sha256_refused
  REVIEW_head_signature_shown
  REVIEW_head_diff_failure_passes
  REVIEW_head_range_quoted
  REVIEW_head_rename_detection
  COORD_review_base_locked
  RUN_review_base_absent_as_base
  RUN_review_base_commit_unchecked
  RUN_review_base_ancestry_unchecked
  RUN_review_base_merge_ignored
  RUN_review_base_uncommitted_round
  RUN_review_base_ignored_round_unseen
  RUN_review_base_status_locks_index
  RUN_review_base_status_failure_committed
  RUN_review_base_sha256_refused
  RUN_review_prompt_delta_dropped
  COORD_adr_external_spec
  COORD_adr_spec_logical_path
  COORD_signal_repeated
  COORD_boot_unlocked
  COORD_hook_relay_signaled
  COORD_helper_not_isolated
  COORD_reaped_pidfd_kept
  COORD_unavailable_generic
  COORD_remedy_for_every_requirement
  COORD_bash_remedy_unprobed
  COORD_remedy_attribute_probe
  COORD_capable_unchecked
  COORD_remedy_probe_recurses
  COORD_capable_skips_flock
  COORD_bash_remedy_any_name
  COORD_remedy_any_name
  COORD_bash_remedy_flagless
  COORD_remedy_probe_flagless
  CLOSE_no_fast_forward
  CLOSE_dirty_base_moves
  CLOSE_fetch_failure_ignored
  CLOSE_fetch_unbounded
  CLOSE_no_upstream_unsaid
  CLOSE_no_jira_stays_put
  CLOSE_no_jira_skips_merge_check
  CLOSE_claims_unverified_merge
  CLOSE_never_records_the_merge
  CLOSE_resolved_unlisted
  CLOSE_resolved_squash_proof_unread
  CLOSE_resolved_lists_unproven
  CLOSE_open_pr_lines_unlisted
  CLOSE_open_pr_lines_unverified_listed
  COORD_select_pidfd
  COORD_stragglers_unnamed
  COORD_stragglers_named_every_tick
  COORD_hook_names_stragglers
  COORD_stragglers_print_arguments
  COORD_stragglers_argv0
  COORD_stragglers_pipe_fatal
  RUN_branch_double_slash
  COORD_admission_missing
  COORD_busy_no_gates_unnamed
  COORD_linker_unlocked
  COORD_health_wrong_tree
  COORD_worktrees_share_lock
  COORD_environment_only
  COORD_recursive_pipeline
  COORD_no_subreaper
  COORD_wait_worker_only
  COORD_stale_process_accepted
  COORD_owner_hidden
  COORD_hook_orphans_escape
  COORD_worker_ignores_sigint
  RUN_branch_filtered_source
  RUN_branch_filtered_recheck
  COORD_adr_cwd_admission
  COORD_signal_direct_only
  COORD_signal_main_thread_only
  COORD_pidfd_unchecked
  AUTONOMY_meta_ignores_event
  AUTONOMY_mission_drops_close_money
  AUTONOMY_version_drops_close_money
  AUTONOMY_jq_stderr_swallowed
  AUTONOMY_shape_not_asked
  AUTONOMY_close_remainder_silent
  AUTONOMY_close_key_subsequence
  PLAN_readback_ignored
  RUN_codex_turn_limit_unpassed
  APPROVE_plan_anchor_marker_opt_out
  EXEC_plan_anchor_drift_ignored
  PLAN_empty_approval
  PLAN_kaizen_born_blind
  PLAN_remedy_unnamed
  PLAN_branch_unasked
  TICKET_no_sprint
  TICKET_branch_writeback_blind
  TICKET_status_enum_open
  EXEC_done_without_commit
  EXEC_orphan_commit
  EXEC_ignores_TEST_CMD
  RUN_test_cmd_not_run_reads_red
  RUN_test_cmd_silent_reads_not_run
  RUN_test_cmd_started_skips_dirty
  RUN_test_cmd_not_run_skips_dirty
  RUN_test_cmd_not_run_dirty_unsaid
  EXEC_escaped_pipe_blind
  EXEC_pipeless_row_skipped
  EXEC_pipeless_reads_past_the_table
  EXEC_short_row_skipped
  EXEC_short_row_reads_narrow_table
  EXEC_short_bare_row_skipped
  GATE_EXEC_empty_status_unnamed
  EXEC_rows_blind_to_review_increments
  EXEC_alignment_colon_blind
  EXEC_dirty_tree_as_red
  GATE_EXEC_backtick_kept
  GATE_EXEC_not_a_sha_silent
  RUN_phase_reason_unlogged
  RUN_derive_in_subshell
  BOOT_reason_dropped
  BOOT_fix_places_dropped
  BOOT_fix_places_single_counts
  BOOT_green_suite_dropped
  BOOT_green_suite_red_counts
  BOOT_green_suite_dirty_before
  BOOT_green_suite_uncompared
  BOOT_green_suite_every_phase
  BOOT_green_suite_review_dropped
  RUN_no_work_door1_blind
  RETRY_no_work_blind
  EXEC_cell_marker_never_armed
  RUN_no_work_same_reason_blind
  RUN_no_work_door2_blind
  RUN_no_work_keyed_on_phase
  RUN_no_work_after_budget_cut
  REVIEW_alignment_colon_blind
  DOCS_alignment_colon_blind
  DOCS_blocked_rows_pass_without_proposal
  DOCS_proposal_not_per_row
  DOCS_blocked_rows_unnamed
  DOCS_proposal_runs_past_heading
  DOCS_proposal_first_section_only
  DOCS_proposal_fence_blind
  DOCS_doc_needs_no_name
  DOCS_marker_unanchored
  DOCS_marker_in_fence
  DOCS_checklist_marker_ignores_column
  DOCS_checklist_marker_ignores_suffix
  DOCS_checklist_marker_requires_lf
  DOCS_checklist_marker_repeats_accepted
  DOCS_checklist_marker_repeats_whole_line_only
  DOCS_checklist_marker_blank_breaks
  DOCS_checklist_marker_searches_later
  DOCS_marked_checklist_separator_accepts_text
  DOCS_marked_checklist_separator_width_ignored
  DOCS_checklist_marker_column_zero_only
  DOCS_checklist_marker_suffix_exact
  DOCS_marked_checklist_blank_not_recorded
  DOCS_marked_checklist_split_accepted
  DOCS_checklist_rows_before_marker_dropped
  DOCS_checklist_list_table_ignored
  DOCS_checklist_reads_first_table_only
  DOCS_marked_checklist_blank_inside_accepted
  DOCS_marked_checklist_without_rows_accepted
  DOCS_marked_checklist_row_prefix_optional
  DOCS_marked_checklist_row_width_ignored
  DOCS_marked_checklist_duplicate_status_accepted
  DOCS_marked_checklist_dash_status_skipped
  DOCS_marked_checklist_escaped_pipe_split
  DOCS_marked_checklist_backslash_parity_ignored
  DOCS_marked_checklist_trailing_pipe_required
  DOCS_checklist_duplicate_reason_lost
  PR_checklist_duplicates_pass
  WORKER_checklist_duplicates_pass
  FENCE_closes_on_other_char
  FENCE_closes_on_shorter
  FENCE_closes_with_info
  FENCE_crlf_never_closes
  DOCS_fence_loose
  DOCS_blocked_writable_passes
  DOCS_blocked_cell_not_split
  DOCS_blocked_empty_cell_vanishes
  DOCS_vs16_blind
  DOCS_trailing_comma_is_a_name
  DOCS_header_last_column_blind
  DOCS_header_markup_blind
  DOCS_no_status_column_complete
  DOCS_empty_status_skipped
  DOCS_blocked_claude_refused
  QA_status_line_start
  QA_status_enum_loose
  QA_bug_enum_loose
  QA_handoff_status_enum_open
  QA_matrix_pending
  QA_bug_open
  QA_report_not_mission_bound
  QA_substep_report_not_mission_bound
  QA_substep_skipped_ignored
  QA_substep_skipped_loose
  QA_substep_retest_ignored
  QA_fix_ahead_any_order
  QA_fix_ahead_counts_merges
  QA_fix_ahead_old_content_ok
  QA_fix_ahead_any_carrier
  QA_fix_ahead_reads_the_directory
  QA_handoff_freshness_ignored
  QA_review_records_reopen
  QA_review_docs_subtree_ignored
  DOCS_k8_ignored
  DOCS_k8_presence_is_enough
  DOCS_k8_reads_deleted_lines
  DOCS_k8_heading_not_new
  DOCS_k8_cite_not_new
  DOCS_k8_block_not_reset
  DOCS_k8_fence_blind
  DOCS_k8_cite_no_left_boundary
  DOCS_k8_cite_no_right_boundary
  DOCS_k8_reads_head_off_branch
  DOCS_k8_gone_branch_refused
  DOCS_k8_cite_first_only
  DOCS_k8_cite_unpadded
  DOCS_k8_key_ignored
  DOCS_k8_key_loose
  RUN_mission_id_unchecked
  RUN_mission_id_slashes_kept
  DOCS_k8_mission_arg_raw
  PLAN_base_branch_k8_ignored
  DOCS_base_branch_k8_ignored
  PLAN_base_branch_refuses_silence
  QA_report_ignores_untracked
  QA_report_range_no_origin
  QA_report_range_no_upstream
  QA_report_no_base_fallback
  QA_report_log_renamelimit_configurable
  QA_report_status_renamelimit_configurable
  QA_report_log_base_blind
  QA_report_tree_base_blind
  QA_report_staged_add_ignored
  QA_report_intent_to_add_ignored
  QA_report_subdir_same_name
  QA_report_path_spelled_literally
  QA_report_any_extension
  QA_report_date_order
  QA_report_porcelain_log
  QA_report_log_renames
  QA_report_status_renames
  QA_report_worktree_rename_ignored
  QA_report_log_rename_owns_any
  QA_report_status_rename_owns_any
  QA_report_log_no_rename_detection
  QA_report_status_renames_configurable
  QA_report_status_copy_refused
  QA_report_status_quoted
  QA_report_log_quoted
  QA_report_no_fallback
  QA_report_tip_any_mission
  QA_report_tip_any_file_of_mission
  QA_report_tip_refused_outright
  QA_report_tip_blob_unchecked
  QA_report_tip_blob_newest_only
  QA_report_tip_blob_whole_history
  QA_bug_genre_ignored
  QA_bug_genre_prefix
  QA_bug_genre_anywhere
  QA_bug_genre_fenced
  QA_bug_genre_fence_loose
  QA_bug_genre_outside_header
  QA_bug_genre_header_unbounded
  QA_bug_genre_deferred_blocks
  QA_bug_genre_deferred_prefix
  QA_bug_genre_deferred_unseen_no_interface
  QA_bug_genre_deferred_join
  QA_bug_deferred_undecided
  QA_bug_deferred_undecided_unnamed
  QA_bug_deferred_decision_fenced
  QA_bug_deferred_decision_fence_loose
  QA_bug_deferred_decision_plural
  QA_bug_deferred_decision_plural_english_only
  QA_bug_deferred_decision_english_only
  QA_bug_deferred_decision_undated
  QA_bug_deferred_decision_unbounded
  QA_e2e_red_never_probed
  QA_app_down_on_unknown
  APP_expect_ignored
  QA_wrong_app_not_armed
  APP_expect_status_ignored
  QA_probe_ignores_e2e_rc
  QA_hostport_no_default_port
  QA_hostport_case_blind
  QA_hostport_folds_host
  QA_hostport_keeps_path
  QA_hostport_keeps_query
  QA_hostport_keeps_fragment
  QA_hostport_keeps_userinfo
  QA_hostport_no_ipv6
  QA_e2e_history_uncounted
  QA_e2e_history_counts_passed
  QA_e2e_unnamed_project_dropped
  QA_e2e_current_log_by_spelling
  REVIEW_stops_at_h3
  REVIEW_required_names_unseen
  REVIEW_accepts_B
  REVIEW_every_row_as_prose
  REVIEW_floor_ignored
  REVIEW_placeholder_rationale_blind
  REVIEW_gate_field_blind
  REVIEW_blank_gate_field_blind
  REVIEW_escaped_pipe_blind
  REVIEW_escaped_pipe_parity_blind
  REVIEW_punctuation_only_blind
  REVIEW_punctuated_fillin_blind
  QA_gate_placeholder_accepted
  DOCS_pending_status
  REVIEW_backtick_grade_kept
  DOCS_backtick_status_kept
  DOCS_markup_only_status_skipped
  REVIEW_dirty_unscoped
  REVIEW_dirty_scope_misses_base
  DOCS_uncommitted_passes
  PR_no_artifact
  PR_stamp_blind
  PR_blocked_docs_not_carried
  PR_body_unread_is_missing
  PR_blocked_docs_anywhere
  PR_merged_rechecked
  PR_stamp_key_follows_head
  PR_stamp_key_partial_listing
  PR_partial_root_blind_remedy
  HEALTH_unstampable_silent
  PR_stamp_key_keeps_baseline
  PR_stamp_key_ignores_agents
  RUN_stamp_stop_missing
  PR_stamp_marker_always
  PR_stamp_impossible_unmarked
  RUN_stamp_remedy_always_impossible
  RUN_config_not_reloaded
  RUN_config_reload_keeps_deleted
  RUN_config_reload_drops_env
  RUN_config_reload_readonly_raw
  PR_stamp_key_reads_ignored
  PR_stamp_key_partial_on_deleted
  PR_stamp_why_deleted_blind
  PR_stamp_why_not_git_blind
  HEALTH_not_git_counts_failure
  PR_stamp_why_unreadable_blind
  HEALTH_stamp_window_blind
  HEALTH_stamp_tree_blind
  PR_stamp_dir_per_worktree
  PR_stamp_valid_any_key
  HEALTH_release_line6_blind
  HEALTH_skip_never
  HEALTH_full_ignored
  HEALTH_full_with_release_accepted
  HEALTH_skip_without_suite
  HEALTH_skip_red_drops_key
  HEALTH_red_suite_drops_key
  HEALTH_survivor_keeps_key
  HEALTH_red_suite_stamps
  HEALTH_skip_window_blind
  HEALTH_skip_writes
  HEALTH_skip_line_unsourced
  HEALTH_skip_needs_score
  RUN_inverted_journal
  RUN_phase_log_time_only
  RUN_check_log_time_only
  RUN_templates_kaizen_only
  RUN_templates_ticket_short_circuit
  PRE_default_branch_unchecked
  PRE_testcmd_never_run
  PRE_path_format_warn_silent
  PRE_path_format_probe_inverted
  PRE_merge_tree_unchecked
  PRE_path_format_kit_note_unscoped
  PRE_path_format_kit_note_never
  RUN_approve_next_unconditional
  RUN_e2e_dir_hardcoded
  RUN_autonomy_exclusions_undeclared
  RUN_intervention_anywhere
  RUN_ignores_output_lang
  RUN_budget_single_ceiling
  RUN_review_ceiling_in_memory
  RUN_review_suite_note_dropped
  RUN_autonomy_ignores_dry_run
  RUN_autonomy_null_moved_as_zero
  RUN_moved_never_true
  RUN_autonomy_sha_warn_repeats
  RUN_jidoka_pipefail
  RUN_jidoka_spends_session
  RUN_blocked_not_escalated
  RUN_blocked_retry_not_escalated
  RUN_ticket_blocked_not_armed
  RUN_pr_blocked_not_armed
  PR_head_unread
  PR_verified_head_unchecked
  PR_merged_head_read
  PR_head_unreadable_passes
  PR_kit_lines_uncounted
  PR_kit_lines_counted_in_quote
  PR_kit_lines_counted_in_fence
  PR_verified_head_ref_admitted
  PR_verified_head_renames_hidden
  PR_verified_head_mission_arg_raw
  PR_body_merged_state_ignored
  PR_body_kit_lines_counted_in_fence
  REVIEW_later_code_unread
  REVIEW_later_docs_writes_counted
  REVIEW_later_merged_mission_refused
  RUN_review_blocked_not_armed
  RUN_app_down_not_escalated
  RUN_app_down_retry_not_escalated
  RUN_session_died_not_escalated
  RUN_session_died_retry_not_escalated
  RUN_session_died_retry_door_below_gate_pass
  RUN_session_died_fires_without_cause
  RUN_close_prompt_bare
  STATUS_no_gates_runs_gates
  STATUS_leftovers_rewrites_index
  STATUS_app_down_names_run
  STATUS_app_down_closed_unsaid
  RUN_complete_close_unnamed
  STATUS_complete_close_unnamed
  RUN_strict_mcp_dropped
  RUN_disallowed_dropped
  RUN_hat_guard_blind
  RUN_hat_door1_missing
  RUN_hat_door2_missing
  RUN_hat_retry_door_missing
  RUN_hat_close_door_missing
  INSTALL_bug_template_not_seeded
  INSTALL_bug_template_wrong_qa_path
  PREFLIGHT_bug_template_blind
  RUN_hat_extra_ignored
  RUN_hat_extra_unguarded
  RUN_hat_extra_glob_chars
  RUN_hat_extra_empty_hat_shifted
  RUN_hat_extra_newline_admitted
  RUN_hat_extra_pathless_admitted
  RUN_hat_extra_path_unnamed
  RUN_kit_touched_silent
  RUN_kit_touched_accuses_session
  RUN_kit_touched_remedy_generic
  RUN_init_blind
  RUN_harness_blind
  RUN_series_harness_blind
  CENSUS_tools_blind
  CENSUS_per_file_blind
  BOOT_notes_not_inlined
  BOOT_handoff_not_named
  BOOT_handoff_whole_file
  BOOT_templates_whole_dir
  PREFLIGHT_context_bill_silent
  PREFLIGHT_context_bill_unguarded
  PREFLIGHT_hat_probe_without_agent
  PREFLIGHT_bash_in_init_unchecked
  PREFLIGHT_money_keys_unchecked
  PREFLIGHT_num_turns_unchecked
  PRE_template_read_unchecked
  PRE_template_probe_reads_settings
  PRE_template_probe_allowlist_widened
  PRE_template_probe_rule_dropped
  PRE_template_probe_reads_every_rule
  PRE_template_probe_empty_unguarded
  PRE_template_probe_rules_bare_expansion
  PRE_template_probe_silent_unnamed
  PRE_template_probe_dead_counted_twice
  PRE_template_outcome_error_warned
  PRE_template_outcome_default_green
  PRE_read_rules_cover_stream_read
  PRE_dirty_paths_unnamed
  PRE_dirty_exclude_always_named
  PRE_bash_probe_reads_answer
  PRE_bash_probe_any_tool_result
  PRE_bash_probe_tool_list_blind
  PRE_hooks_unlisted
  PRE_hook_failure_silent
  PRE_skill_absent_from_init_warned
  PRE_skill_init_blind
  PRE_todo_shape_unmeasured
  PRE_todo_shape_fails
  PRE_todo_optin_always_named
  PRE_todo_preamble_stale_silent
  PRE_todo_preamble_author_warned
  INSTALL_todo_preamble_unchecked
  INSTALL_seed_other_lang_kept
  INSTALL_seed_edited_replaced
  PRE_seed_other_lang_silent
  RUN_skill_uncovered_not_stopped
  RETRY_skill_uncovered_not_stopped
  RUN_skill_broken_not_stopped
  RUN_skill_dry_run_stops
  RUN_skill_missing_stops
  PRE_test_cmd_stragglers_unnamed
  PRE_test_cmd_stragglers_print_args
  PRE_lint_absent_silent
  RUN_kit_off_branch_silent
  RUN_kit_behind_silent
  RUN_kit_reads_target_branch
  RUN_agent_missing_worktree_names_install
  KAIZEN_hat_guard_first_door_dropped
  KAIZEN_hat_guard_retry_door_dropped
  KAIZEN_hat_guard_unarmed
  KAIZEN_hat_guard_check_dropped
  PRE_template_outcome_error_over_read
  PRE_template_outcome_error_over_denied
  PRE_read_extra_missing_silent
  PRE_undeclared_skill_silent
  PRE_skill_cover_unslashed
  PRE_skill_cover_unresolved
  PRE_skill_entry_versioned
  PRE_skill_entry_home_unwritten
  PRE_skill_target_refused_undeclared
  PRE_skill_cache_registry_unnamed
  PRE_skill_registry_ignored
  PRE_registry_any_plugin
  PRE_registry_prefix_unbounded
  PRE_plugin_form_plain_dirs_first
  PRE_plugin_form_asked_plain
  PRE_broken_install_to_cache
  PRE_broken_install_unnamed
  PRE_broken_reason_not_reset
  PRE_plain_form_marked_broken
  PRE_broken_reported_present
  PRE_plugin_cache_by_name
  PRE_plugin_cache_any_plugin
  PRE_plugin_cache_any_skill
  PRE_plugin_cache_marketplace_fixed
  PRE_plugin_cache_unchecked
  PRE_plugin_cache_falls_through
  PRE_kit_path_unnamed
  PRE_kit_path_probe_opened
  CENSUS_templates_count_plan
  GATE_tldr_uncapped_EXEC
  GATE_tldr_uncapped_QA
  GATE_tldr_uncapped_REVIEW
  BOOT_notes_head_not_tail
  BOOT_ck_note_unconditional
  CENSUS_boot_bill_counts_the_plan
  CENSUS_boot_bill_lexicographic
  CENSUS_boot_bill_worst_inverted
  HEALTH_release_line3_blind
  RUN_hat_guard_ignores_prior_dirt
  HEALTH_with_mutation_refused
  RUN_hat_status_not_nul
  RUN_hat_expand_unquoted
  RUN_hat_missing_mirror_ignored
  RUN_hat_close_unchecked
  RUN_foreign_blamed_on_hat
  RUN_foreign_not_stopped
  RUN_reflog_fallback_blind
  RUN_window_not_netted
  RUN_rebase_read_as_foreign
  RUN_turn_rule_dropped
  RUN_turn_rule_background_dropped
  RUN_turn_rule_no_clock
  RUN_harness_env_inherited
  RUN_templates_read_rule_dropped
  RUN_close_templates_read_rule_dropped
  RUN_read_rules_bare_expansion
  RUN_close_read_rules_bare_expansion
  RUN_read_rules_bare_beside_guarded
  RUN_read_rules_list_unscanned
  RUN_read_extra_ignored
  RUN_read_rules_templates_dropped
  RUN_read_extra_symlink_unresolved
  RUN_read_extra_target_unchecked
  RUN_kit_path_unchecked
  RUN_read_extra_relative_accepted
  RUN_read_extra_dotdot_accepted
  RUN_read_extra_metachar_accepted
  RUN_read_extra_newline_accepted
  RUN_denials_not_journaled
  RUN_close_denials_not_journaled
  RUN_denials_path_unsanitized
  RUN_denials_path_unprefixed
  RUN_denials_not_distinct
  RUN_git_label_unexported
  RUN_close_git_label_unexported
  RUN_intervention_unwritten_on_phase
  RUN_intervention_before_the_stop
  RUN_intervention_on_runner_forced_lap
  RUN_intervention_retry_before_the_ceiling
  RUN_intervention_unwritten_on_retry
  RUN_intervention_written_on_dry_run
  RUN_escalation_hook_silent
  RUN_escalation_hook_on_dry_run
  RUN_gate_log_in_tree
  RUN_escalation_hook_before_ledger
  RUN_escalation_hook_timeout_short
  RUN_escalation_hook_without_timeout_guard
  RUN_mission_budget_ignored
  RUN_mission_budget_ignored_on_retry
  RUN_mission_budget_zero_is_a_ceiling
  RUN_mission_budget_fractional_disabled
  RUN_mission_budget_override_unnoted
  RUN_budget_override_noted_at_the_lift
  RUN_budget_override_unwritten_on_run
  RUN_budget_override_unwritten_on_retry
  RUN_budget_override_note_kept
  RUN_budget_override_not_one_shot
  RUN_budget_override_note_reset_on_entry
  RUN_mission_budget_stops_projection
  RUN_degraded_row_dropped
  RUN_degraded_repeats
  RUN_escalations_no_axis
  RUN_degraded_label_blind
  RUN_sort_lexi
  RUN_operator_turn_bypass
  RUN_install_no_guard
  RUN_install_writes_through_link
  RUN_on_axis_forked
  KAIZEN_gate_blind
  KAIZEN_jidoka_dead
  KAIZEN_guard_ignored
  KAIZEN_approved_bailout_dead
  RUN_refez_dropped
  RUN_guard_counts_escalations
  RUN_degraded_spins
  RUN_stream_no_verbose
  RUN_stream_summary_unfiltered
  RUN_stream_summary_fatal
  RUN_cost_absent_unlabelled
  RUN_cost_empty_unlabelled
  RUN_max_phases_ignored
  RUN_progress_eats_rc
  RUN_progress_dead
  RUN_entrypoint_unguarded
  RUN_ledger_no_repo_filter
  PRE_agent_presence_only
  PRE_agents_checked_silent
  PRE_agents_checked_miscounted
  PRE_agents_checked_despite_fail
  PRE_agents_checked_preflight_wide
  PRE_sdd_plan_missing_silent
  PRE_sdd_plan_kit_names_link_agents
  PRE_testcmd_noop_blind
  PRE_testcmd_noop_runs_anyway
  PRE_testcmd_list_unnormalised
  PRE_testcmd_list_unquoted
  PRE_testcmd_list_unseparated
  PRE_config_eval_blind
  PRE_greenfield_warn_always
  PRE_greenfield_warn_without_evidence
  PRE_node_install_bare
  PRE_node_outside_blind
  PRE_node_sed_unescaped
  PRE_node_outside_substring
  PRE_node_manifest_unread_blind
  PRE_node_manifest_jq_missing_blind
  RUN_install_branch_unescaped
  RUN_base_branch_warn_dead
  RUN_base_warning_before_ticket
  RUN_approve_writes_auto
  RUN_approve_bails_on_kaizen_born
  RUN_approve_no_plan_blind
  RUN_approve_eof_silent
  RUN_branch_switch_dead
  RUN_branch_option_name
  RUN_branch_orphan_blind
  RUN_branch_plan_integrity_blind
  RUN_branch_mission_integrity_blind
  RUN_branch_postcheck_blind
  RETRY_base_branch_warn_dead
  APPROVE_base_branch_warn_dead
  APPROVE_skips_mission_branch
  APPROVE_commits_only_missao
  APPROVE_adr_file_left_out
  RUN_branch_order_swap
  FRONTMATTER_write_unscoped
  KAIZEN_adr_0003_orphan
  KAIZEN_degenerate_axis_blind
  AUTONOMY_all_repos_ignored
  LEDGER_repo_root_shape_blind
  LEDGER_repo_root_bypasses_shim
  LEDGER_repo_root_newline_emptied
  LEDGER_repo_root_toplevel
  LEDGER_no_repo_counted_as_local
  KAIZEN_series_default_per_repo
  KAIZEN_degenerate_axis_all_history
  KAIZEN_mission_key_slug_only
  LEDGER_repo_root_common_parent
  LEDGER_repo_root_cdpath_leak
  LEDGER_bare_by_entry_point
  LEDGER_tmp_repo_allowed
  KAIZEN_degenerate_axis_reach_blind
  KAIZEN_degenerate_axis_session_unit
  KAIZEN_degenerate_axis_window_sorted
  KAIZEN_series_rc_dropped
  KAIZEN_series_shape_not_asked
  KAIZEN_series_jq_stderr_swallowed
  KAIZEN_composition_session_unit
  KAIZEN_composition_unprinted
  KAIZEN_series_key_renamed
  HEALTH_gates_capture_aborts
  HEALTH_provenance_line_aborts
  HEALTH_ratchet_one_way
  HEALTH_stale_judges_the_blind
  HEALTH_provenance_empty_table
  HEALTH_provenance_blind
  HEALTH_report_provenance_blind
  HEALTH_grade_table_blind
  HEALTH_todo_count_blind
  HEALTH_suite_capture_aborts
  HEALTH_score_read_aborts
  HEALTH_score_shape_branch_blind
  HEALTH_score_reads_first_line
  HEALTH_mutation_survivor_blind
  HEALTH_catalogue_floor_blind
  HEALTH_testcmd_list_blind
  HEALTH_config_parse_blind
  HEALTH_suite_without_mutation
  HEALTH_provenance_find_aborts
  HEALTH_provenance_reads_cache_newest
  HEALTH_provenance_pinned_miss_silent
  HEALTH_baseline_read_aborts
  HEALTH_ratchet_eats_verdict
  RETRY_branch_switch_dead
  RETRY_branch_config_stale
  RUN_ghost_session_id
  RETRY_moved_never_true
  KAIZEN_moved_never_true
  KAIZEN_moved2_never_true
  RUN_retry_row_moved_false
  KAIZEN_reminder_dead
  KAIZEN_reminder_wrong_repo
  KAIZEN_reminder_per_worktree
  KAIZEN_reminder_backlog_unsaid
  KAIZEN_reminder_cost_unsaid
  KAIZEN_shared_checkout_admitted
  KAIZEN_shared_checkout_projection_silent
  KAIZEN_remedy_tracks_the_base
  KAIZEN_shared_checkout_prefix
  KAIZEN_shared_checkout_no_sdd
  KAIZEN_shared_checkout_unquoted
  KAIZEN_kit_door_per_worktree
  KAIZEN_kit_door_open
  KAIZEN_already_judged_spends
  RUN_degraded_journal_dropped
  AUTONOMY_is_escalation_blind
  KAIZEN_series_escalations_dropped
  RUN_qa_ceiling_counts_laps
  RUN_blocked_counts_laps
  RUN_ceiling_note_other_channel
  AUTONOMY_exclusions_split
  AUTONOMY_exclusions_glued
  KAIZEN_axis_note_own_floor
  KAIZEN_guard_floor_unpublished
  KAIZEN_guard_harness_blind
  KAIZEN_guard_why_silent
  KAIZEN_window_break_blind
  KAIZEN_window_ignores_verdict
  RUN_close_believes_rc
  RUN_close_precheck_blind
  RUN_close_already_done_spends
  RUN_close_unverified_conflated
  RUN_close_unguarded
  RUN_kit_touched_blind
  RUN_kit_guard_cries_wolf
  RUN_kit_guard_arms_projection
  RUN_kit_guard_tree_blind
  RUN_kit_guard_tree_no_content
  RUN_kit_guard_tree_unarmed
  RUN_kit_touched_says_nothing_changed
  RUN_kit_guard_no_longer_dirty_silent
  RUN_kit_guard_no_longer_dirty_hash_order
  RUN_kit_guard_key_first_tab
  RUN_kit_guard_tree_no_mode
  RUN_kit_guard_mode_reads_as_content
  RUN_kit_guard_tree_no_index
  RUN_kit_guard_index_no_mode
  RUN_kit_guard_index_reads_as_mode
  RUN_kit_guard_index_reads_as_content
  RUN_kit_guard_md5_options
  RUN_kit_guard_md5_escape_kept
  RUN_kit_guard_md5_escape_prefix
  RUN_kit_guard_name_unencoded
  RUN_hat_status_z_newline
  RUN_kit_guard_link_unhashed
  RUN_kit_guard_link_followed
  RUN_kit_rev_is_head
  RUN_kit_rev_dirty_whole_tree
  RUN_kit_guard_reads_rev
  KAIZEN_kit_version_ignored
  AUTONOMY_kit_version_ignored
  KAIZEN_kit_rev_dirty_ignored
  KAIZEN_kit_rev_dirty_failopen
  AUTONOMY_outcome_reads_moved_only
  KAIZEN_outcome_inlined_old
  AUTONOMY_waste_idle_only
  KAIZEN_churn_reads_ok
  AUTONOMY_launches_counts_rows
  AUTONOMY_reopened_ignores_gate
  AUTONOMY_reopened_closure_blind
  AUTONOMY_reopened_comparable_only
  RUN_close_writes_no_row
  RUN_close_stderr_into_stream
  RUN_close_admission_human_reader_only
  RUN_close_logs_summary_only
  RUN_no_data_drops_a_writer
  RETRY_gate_red_silent
  AUTONOMY_notes_borrowed_across_repos
  LEDGER_progress_not_written
  LEDGER_runner_sha_reads_disk
  LEDGER_runner_moved_silent
  EXEC_tally_counts_done
  EXEC_tally_doing_is_done
  EXEC_checkpoint_split_collapses
  LEDGER_progress_leaks_across_phases
  EXEC_blocked_publishes_count
  RUN_retry_pending_before_null
  AUTONOMY_progress_ignored
  AUTONOMY_cache_read_dropped
  AUTONOMY_review_loop_zero_guard
  AUTONOMY_intervention_one_world
  RUN_intervention_ignores_notes_file
  RUN_intervention_tmp_before_branch
  RUN_intervention_claims_unwritten_note
  FRONTMATTER_writes_over_link
  FRONTMATTER_chmod_silent
  AUTONOMY_progress_null_blind
  AUTONOMY_historic_progress_dropped
  AUTONOMY_historic_memory_keeps_pending
  AUTONOMY_historic_memory_ignored
  AUTONOMY_historic_pass_keeps_memory
  AUTONOMY_historic_pass_clears_memory
  AUTONOMY_historic_done_any_count
  AUTONOMY_historic_memory_partial_row
  AUTONOMY_historic_key_slug_only
  AUTONOMY_historic_annotates_new_rows
  AUTONOMY_progress_outranks_moved
  KAIZEN_label_reads_gate
  KAIZEN_advance_rate_reads_gate
  KAIZEN_label_auto_retry_blind
  KAIZEN_label_idle_blind
  AUTONOMY_meta_row_on_the_axis
  KAIZEN_missions_count_ungraded_rows
  RUN_review_rounds_photo_missing
  LEDGER_rounds_leak_across_phases
  RUN_qa_step_after_missing
  RUN_qa_step_after_retry_missing
  RUN_qa_step_after_cmd_retry_missing
  LEDGER_step_after_unguarded
  KAIZEN_qa_step_arm_blind
  KAIZEN_qa_step_rank_inverted
  KAIZEN_qa_step_unguarded
  KAIZEN_qa_step_moved_blind
  RUN_qa_pending_photo_missing
  RUN_qa_pending_after_missing
  RUN_qa_pending_retry_missing
  RUN_qa_pending_cmd_retry_missing
  KAIZEN_qa_fix_loop_blind
  KAIZEN_qa_fix_loop_unscoped
  KAIZEN_historic_steps_key_slug_only
  KAIZEN_historic_steps_launders_null
  KAIZEN_historic_steps_crosses_runs
  KAIZEN_historic_steps_null_run_is_a_run
  AUTONOMY_historic_steps_blind
  KAIZEN_historic_steps_series_blind
  LEDGER_outcome_rounds_blind
  LEDGER_outcome_rounds_unguarded
  LEDGER_outcome_rounds_undirected
  LEDGER_outcome_rounds_moved_blind
  LEDGER_historic_rounds_blind
  LEDGER_historic_rounds_repairs_photo
  LEDGER_historic_rounds_no_file_is_a_round
  LEDGER_historic_rounds_memory_blind
  AUTONOMY_historic_sentence_before_comparability
  RUN_gate_pass_row_missing
  RUN_gate_pass_ignores_own_session
  RUN_gate_pass_off_the_derived_branch
  LEDGER_gate_pass_unrecognized
  LEDGER_close_bucket_unnamed
  LEDGER_stranded_by_subtraction
  LEDGER_meta_bucket_unnamed
  LEDGER_meta_off_the_local_total
  LEDGER_gate_pass_not_admitted
  KAIZEN_close_not_admitted
  KAIZEN_close_mints_a_mission
  KAIZEN_close_mints_a_version
  AUTONOMY_manual_unrecognized
  KAIZEN_manual_not_admitted
  KAIZEN_manual_mints_version
  KAIZEN_manual_counts_mission
  RUN_manual_row_missing
  RUN_manual_ok_unread
  RUN_ck_note_none_unpublished
  RUN_ck_note_failed_unpublished
  RUN_ck_note_committed_unpublished
  RUN_manual_stays_on_mission_branch
  RUN_manual_stays_when_detached
  RUN_manual_merged_silent
  COORD_note_manual_unlocked
  STATUS_manual_row_ignored
  STATUS_elsewhere_asked
  STATUS_presence_counts_manual
  LEDGER_gate_pass_mints_a_cell
  LEDGER_gate_pass_counted_as_session
  LEDGER_gate_pass_mints_a_version
  LEDGER_gate_pass_membership_not_position
  RUN_retry_photographs_every_phase
  RUN_retry_exec_photographs_every_phase
  RUN_inline_retry_keeps_the_failed_verdict
  LEDGER_turns_not_written
  AUTONOMY_review_loop_counts_every_exec
  AUTONOMY_review_loop_frontier_comparable
  AUTONOMY_review_loop_denominator_split
  RUN_review_fixes_inline
  RUN_review_scope_blind
  RUN_review_scope_handoff_dir_verbatim
  RUN_config_path_keys_raw
  RUN_config_path_keys_unvalidated
  RUN_review_scope_quotepath_default
  RUN_hat_rename_detection
  RUN_hat_staged_rename_before
  RUN_hat_staged_rename_after
  RUN_journal_write_stops_the_line
  RUN_journal_raw_redirection_error
  RUN_ledger_raw_redirection_error
  ADR_backlink_blind
  ADR_spec_dialect_blind
  ADR_undecided_lumped
  ADR_phase_scope_ignored
  ADR_dir_escapes_repo
  ADR_link_outside_namespace
  ADR_no_rollback_on_declare_fail
  ADR_rollback_removes_published
  ADR_preflight_skips_validation
  ADR_dir_glob_chars
  ADR_dir_symlink_escape
  ADR_number_mismatch_blind
  ADR_bare_number_blind
  ADR_alloc_no_excl
  ADR_alloc_unlocked
  ADR_alloc_worktree_lock
  ADR_alloc_shared_lock
  ADR_alloc_refs_unread
  ADR_alloc_worktrees_unread
  ADR_alloc_source_unnamed
  ADR_link_bold_colon_blind
  ADR_link_backtick_kept
  ADR_link_not_path_generic
  ADR_declare_chmod_silent_frontmatter
  ADR_declare_chmod_silent_speckit
  ADR_declare_chmod_warns_always_frontmatter
  ADR_declare_chmod_warns_always_speckit
  RUN_check_cmd_stdin_inherited
  PLAN_adr_check_ignored
  PLAN_adr_tbd_accepted
  EXEC_adr_drift_blind
  RUN_adr_warn_silent
  RUN_help_after_subcommand_ignored
  HELP_run_detached_form_dropped
  RUN_install_unknown_option_accepted
  RUN_link_agents_argument_accepted
  LINK_commands_unlinked
  LINK_commands_gitignore_dropped
  RUN_help_after_admission
  RUN_install_remote_head_skipped
  RUN_install_origin_main_skipped
  RUN_install_guess_unsaid
  RUN_approve_adr_left_proposed
  RUN_approve_adr_outside_rewritten
  RUN_approve_external_ignored
  RUN_plan_risk_links_ignored
  RUN_approve_post_switch_risks_ignored
  RUN_status_suite_unannounced
  RUN_missing_mission_no_gates_unsaid
  RUN_mission_dash_unrefused
  RUN_leftovers_full_face_unsaid
  RUN_leftovers_no_gates_unsaid
  RUN_leftovers_journal_ignored
  RUN_leftovers_in_course_blind
  RUN_boot_leftovers_unsaid
  RUN_leftover_journal_unsaid
  RUN_leftovers_unreadable_journal_guessed
  RUN_leftovers_never_retired
  RUN_boot_dirt_blamed_on_dead_session
  RUN_boot_leftovers_rule_widened
  WORKER_unknown_verb_accepted
  WORKER_delegate_signs_without_answer
  WORKER_delegate_signs_expired
  WORKER_delegate_commit_path_raw
  WORKER_level_ignores_expiry
  WORKER_level_ignores_digest
  WORKER_level_ceiling_raises
  WORKER_allows_unknown_act
  WORKER_allows_merge_at_plan
  WORKER_allows_ignores_lot
  WORKER_budget_counts_every_mission
  WORKER_budget_never_stops
  WORKER_codex_unknown_cost_unchecked
  WORKER_codex_estimate_billed
  WORKER_next_gh_failure_reads_no_pr
  WORKER_next_skips_approval
  WORKER_next_ignores_merged
  WORKER_ready_grade_b_passes
  WORKER_ready_codex_any_sha
  WORKER_ready_threads_unread
  WORKER_ready_unmergeable_passes
  WORKER_ready_head_unchecked
  WORKER_ready_head_read_raw
  WORKER_scalar_blanks_kept
  WORKER_seal_ceilings_unsigned
  WORKER_seal_ceilings_unshown
  WORKER_legible_id_unchecked
  WORKER_legible_campaign_md_unread
  WORKER_legible_delegation_md_unread
  WORKER_legible_next_id_unchecked
  WORKER_legible_instant_unchecked
  WORKER_cap_file_unread
  WORKER_cap_caller_env_leaks
  WORKER_cap_zero_holds
  WORKER_rationale_unread
  WORKER_rationale_gate_unread
  WORKER_lot_optional
  WORKER_shown_terms_unchecked
  WORKER_worktree_root_only
  WORKER_worktree_file_misnamed
  WORKER_pipe_cut_raw
  WORKER_pipe_grades_cut_raw
  WORKER_pipe_parity_lost
  WORKER_zero_signed_unchecked
  WORKER_pager_root_only
  WORKER_pager_file_misnamed
  WORKER_sep_by_grade
  WORKER_sep_header_anywhere
  WORKER_sep_unjustified_by_criterion
  WORKER_committed_unchecked
  WORKER_committed_ignored_unseen
  WORKER_pr_ready_rewrites_index
  WORKER_range_ancestry_unchecked
  WORKER_range_endpoints_only
  WORKER_range_merge_unseen
  WORKER_receipt_parsed_first
  WORKER_receipt_any_comment
  WORKER_ready_ignores_junction_results
  WORKER_narrow_every_checkout
  WORKER_listed_failure_swallowed
  WORKER_listed_budget_goes_on
  WORKER_spend_float_compare
  WORKER_spend_cap_rounded
  WORKER_spend_below_cent_holds
  WORKER_spend_grammar_unchecked
  WORKER_cwd_caller_cwd
  WORKER_cwd_handoff_dir_unchecked
  WORKER_lots_unchecked
  WORKER_lots_all_among_words
  WORKER_fork_counted
  WORKER_fork_field_unchecked
  WORKER_stale_merge_after_approval
  WORKER_kept_unchecked
  WORKER_once_reads_live
  WORKER_criteria_unchecked
  WORKER_criteria_counted
  WORKER_criteria_past_heading
  WORKER_gone_base_unread
  WORKER_gone_failure_swallowed
  WORKER_gone_copy_shown
  WORKER_reuse_limit_dropped
  WORKER_body_disposition_unchecked
  WORKER_reply_forces_fixed
  WORKER_reply_uses_edited_fingerprint
  WORKER_comment_claim_ignored
  WORKER_historical_claims_ignored
  WORKER_displaced_followup_ignored
  WORKER_prewrite_followup_position_ignored
  WORKER_empty_history_reused
  WORKER_missing_comment_ignored
  WORKER_local_ci_ignored
  WORKER_grill_body_unchecked
  WORKER_ceiling_room_unchecked
  WORKER_ceiling_cap_rounded
  WORKER_ceiling_float_compare
  WORKER_ceiling_equal_stops
  WORKER_ceiling_effective_compared
  WORKER_ceiling_rule_dropped
  WORKER_derived_lot_label
  WORKER_derived_campaign_unchecked
  WORKER_derived_no_lot_as_none
  WORKER_derived_from_unnamed
  WORKER_derived_plan_by_mission
  WORKER_derived_missing_file_asks
  WORKER_handoff_dir_unnormalized
)

# Mutations that are NOT caught today, each with the increment that closes it. Ratchet in both
# directions: an uncaught one outside the list fails, and a listed gap that STARTED being caught
# fails too (the list has to shrink, never become a permanent excuse).
KNOWN_GAPS=()

# ---------------------------------------------------------------------------
pass()  { printf '  ok    %s\n' "$1"; }
fail()  { printf '  FAIL  %s\n         %s\n' "$1" "$2" >&2; }

in_gap_list() { # in_gap_list <slug>
  local x
  for x in ${KNOWN_GAPS[@]+"${KNOWN_GAPS[@]}"}; do
    [ "$x" = "$1" ] && return 0
  done
  return 1
}

sandbox() { # sandbox <target-dir> — the whole kit the suite needs, and nothing more
  mkdir -p "$1" || return 1
  # `agents/` earned its place here the day check-preflight.sh started asserting that a drifted
  # .claude/agents/ copy fails: its fixture runs `sdd install`, and with no agents/ to install from
  # there is no copy to drift — the assertions would pass vacuously in every sandbox while the
  # control run stayed green. It is NOT copied for check-lang.sh, which reads it too but is guarded
  # out of the mutants; adding it here does not make that guard removable.
  cp -r "$ROOT/bin" "$ROOT/tests" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$1/" || return 1
  # `CLAUDE.md` and `TODO.md` earned their place the day check-health.sh started demanding that the
  # backlog-ratchet policy be written in both: that rule resolves them from its OWN kit root, which
  # inside a sandbox is the sandbox. Absent, the rule has nowhere to live and REFUSES — correctly,
  # since "skip the document that is missing" is the fail-open this repo forbids — so the control
  # run went red and every mutant would have scored by vacuity. Measured, not feared: that is how
  # this line was born. Two files, and they keep the sandbox a faithful kit instead of making a
  # documentation rule optional. `README.md` and `CONTEXT.md` joined them the same way: the docs
  # probe of check-worker.sh reads both from its own kit root, and without them the control run of
  # `--only WORKER_unknown_verb_accepted check-worker.sh` went red on that probe — measured in
  # 20261117-o-worker-orquestrador, I10. Read, never mutated: out of the stamp key.
  cp "$ROOT/CLAUDE.md" "$ROOT/TODO.md" "$ROOT/README.md" "$ROOT/CONTEXT.md" "$1/" || return 1
  # `docs/adr` and NOT `docs`: check-kaizen.sh asserts the runner still names ADR 0003, and the
  # sabotage that strips the citation has to be able to kill it INSIDE a mutant. Three small files,
  # against a `docs/` tree whose handoffs are megabytes. The sensors that traverse the tree
  # (check-todo.sh, check-checkpoint.sh) are guarded out under SDD_MUTANT.
  mkdir -p "$1/docs" || return 1
  cp -r "$ROOT/docs/adr" "$1/docs/" || return 1
  # `docs/pipeline.md`, one file and not the tree, for the same reason: check-kaizen.sh compares the
  # sdd:series-fields block of it with the keys the series prints (issue 98), and the mutant that
  # renames a key in kaizen_series has to die INSIDE a sandbox. Without the file the control run
  # went red on "one series-fields block" — measured, the first --only of that mutant. Like docs/adr
  # it is read whatever the mutant is, never mutated, so it stays out of the stamp key.
  # check-hat.sh also checks three operator guides in the sandbox itself.
  # check-worker.sh reads the dedicated guide and follows its links from the pipeline manual.
  cp "$ROOT/docs/pipeline.md" "$ROOT/docs/worker.md" "$ROOT/docs/finding-prs.md" "$ROOT/docs/plan-only.md" \
    "$ROOT/docs/failure-modes.md" "$1/docs/" || return 1
  # `commands/`, the fifth entry born the same way: check-hat.sh asserts that /sdd-plan shows the
  # plan and asks YES or NO before `sdd approve`, reading commands/sdd-plan.md from its own kit root.
  # Absent here, the control run went red on that probe (`awk: cannot open`) and `sdd health` read
  # HARNESS-BROKEN before a single mutant ran — measured on the first health of PR #222, which no
  # fast step could have seen: `--anchors` copies only bin/. Read, never mutated: out of the stamp key.
  cp -r "$ROOT/commands" "$1/" || return 1
  # `.gitignore`, the sixth, the same way: check-autonomy.sh builds its fake kit with the kit's real
  # ignore rules (regime 2c — an editor's swap file is not the kit), copied from its own kit root.
  # Absent here, that `cp` failed in silence, the swap file reached `git status`, the control went
  # red on 2c and every --only against check-autonomy.sh answered HARNESS-BROKEN — measured on PR
  # #237, before its `sdd health`, with the regime born in the final review of the same branch.
  # Read, never mutated: out of the stamp key.
  cp "$ROOT/.gitignore" "$1/" || return 1
  # check-autonomy.sh also copies the kit's hunk-header drivers into its fixture.
  cp "$ROOT/.gitattributes" "$1/" || return 1
  # ⚠️ DECLARED LIMIT, paid twice now: NOTHING compares the `"$ROOT/…"` paths the sensors read with
  # the list copied above. A sensor that starts reading a new file from its own kit root breaks this
  # sandbox in silence until a control run goes red — `commands/` was found by the first health of
  # PR #222, `.gitignore` by an `--only` before the health of PR #237. The cheap finder is that
  # control: after teaching a sensor a new kit file, run `--only <a mutant that sensor kills>` once.
}

# run_mutant <slug> — writes $WORK/<slug>.rc and $WORK/<slug>.log
# apply_mutant <function> <box> — rc 0 when the mutation LANDED on <box>/bin and left valid bash
# and Python; 90 when it changed nothing (its anchor moved), 91 when it broke the syntax. ONE
# definition for the two callers — run_mutant below and the --anchors mode — so the fast answer and
# the catalogue's can never disagree about what "the mutant applies" means. It takes the FUNCTION,
# not the slug, so the --anchors controls need no `mut_` name: `sdd health` counts every
# `^mut_…() {` as a mutant the catalogue must have run.
apply_mutant() {
  local fn="$1" box="$2"
  "$fn" "$box/bin/sdd"
  if diff -qr "$ROOT/bin" "$box/bin" >/dev/null; then
    echo "the mutation did not apply — did its runtime anchor change?" > "$box.log"
    return 90
  fi
  if ! bash -n "$box/bin/sdd" 2>"$box.log"; then
    echo "the mutant is not valid bash" >> "$box.log"
    return 91
  fi
  # Parsed only when this mutant changed it: one python3 per mutant was 389 interpreter starts, and
  # behind a pyenv shim (~2.5 s each) that turned the seconds-long --anchors into 4m47s on every gate
  # (Codex on PR #58). The --anchors controls include an invalid-Python mutant, so skipping the parse
  # where it IS needed turns them red.
  if ! cmp -s "$ROOT/bin/sdd-coordination.py" "$box/bin/sdd-coordination.py" \
     && ! python3 -c 'import ast, pathlib, sys; ast.parse(pathlib.Path(sys.argv[1]).read_text())' \
          "$box/bin/sdd-coordination.py" 2>>"$box.log"; then
    echo "the mutant is not valid Python" >> "$box.log"
    return 91
  fi
  # bin/sdd-worker the same way, parsed only when this mutant changed it: a mutant that left it
  # unparseable would die in check-worker.sh at the first call and score `caught` for a crash.
  if ! cmp -s "$ROOT/bin/sdd-worker" "$box/bin/sdd-worker" \
     && ! bash -n "$box/bin/sdd-worker" 2>>"$box.log"; then
    echo "the mutant is not valid bash" >> "$box.log"
    return 91
  fi
  return 0
}

# The entry point witness runs with the same fixed shell environment every time.
# Its source and the sourced helper are pinned to the versions whose inputs were
# audited. A changed script needs a new audit before its verdict can be reused.
mutation_witness() { # mutation_witness <sandbox>
  (
    cd -- "$1" || return 2
    /usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C GIT_CONFIG_NOSYSTEM=1 \
      GIT_CONFIG_GLOBAL=/dev/null SDD_MUTANT=1 \
      /usr/bin/timeout --foreground --kill-after=10 60 /usr/bin/bash ./tests/check-entrypoint.sh
  )
}

run_mutation_suite() { # run_mutation_suite <sandbox> <first-step>
  SDD_MUTANT=1 SDD_MUTANT_FIRST="$2" SDD_MUTATION_WITNESS_ROOT="$1" "$1/tests/run-all.sh"
}

mutation_witness_caught() { # mutation_witness_caught <log> (the caller checks rc 1)
  grep -Fxq "$WITNESS_FAILURE" "$1"
}

mutation_witness_system() {
  local tool out path
  local -a binaries=() libraries=()
  [ -z "${BASH_ENV:-}${ENV:-}${LD_PRELOAD:-}${LD_LIBRARY_PATH:-}" ] || return 1
  # This first profile is limited to fixed Linux userland tools and their libraries.
  # Locale and Git configuration are fixed by mutation_witness above.
  for tool in bash basename cat dirname env git grep id mkdir mktemp rm timeout wc; do
    path="/usr/bin/$tool"
    [ -f "$path" ] && [ -x "$path" ] || return 1
    binaries+=("$path")
    out="$(/usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C /usr/bin/ldd "$path")" || return 1
    [[ "$out" != *"not found"* ]] || return 1
    out="$(/usr/bin/awk '$1 ~ /^\// {print $1} $2 == "=>" && $3 ~ /^\// {print $3}' <<< "$out")" || return 1
    [ -n "$out" ] || return 1
    while read -r path; do
      libraries+=("$path")
    done <<< "$out"
  done
  [ "${#libraries[@]}" -gt 0 ] || return 1
  {
    printf '%s\n' "${binaries[@]}" "${libraries[@]}" | LC_ALL=C sort -u |
      xargs -r -d '\n' sha256sum &&
      uname -sr && id -u
  } || return 1
}

mutation_witness_key() { # mutation_witness_key <sandbox> <observed-system>
  local box="$1" system="$2" path files
  [ -n "$system" ] || return 1
  (
    cd -- "$box" || return 1
    for path in tests/check-entrypoint.sh tests/isolate-git.sh tests/run-all.sh bin/sdd; do
      [ -f "$path" ] && [ ! -L "$path" ] && [ -r "$path" ] || return 1
    done
    sha256sum --check --status <<'HASHES' || return 1
0dc87a6d0e8a79a53d1d391b5ec3b929a28b898f7dbb4c25eb34165a7c9f0e0b  tests/check-entrypoint.sh
265bb35122f9774cfc8376c7e3371310d2bbdd79f6929056fd28a02fee002a0e  tests/isolate-git.sh
HASHES
    files="$(sha256sum bin/sdd tests/run-all.sh tests/check-mutation.sh &&
             stat -c '%a %n' bin/sdd tests/run-all.sh tests/check-mutation.sh \
               tests/check-entrypoint.sh tests/isolate-git.sh)" || return 1
    digest="$(sha256sum <<< "$system $files")" || return 1
    printf '%s\n' "${digest%% *}"
  )
}

mutation_receipt_hit() { # mutation_receipt_hit <file> <slug> <witness-key>
  local receipt="$1" slug="$2" key="$3"
  local size revision observation
  local -a lines=()
  [ -f "$receipt" ] && [ ! -L "$receipt" ] && [ -s "$receipt" ] || return 1
  size="$(stat -c '%s' -- "$receipt")" && [ "$size" -le 1024 ] || return 1
  mapfile -t lines < "$receipt" || return 1
  [ "${#lines[@]}" = 6 ] && [[ "${lines[3]}" =~ ^[0-9a-f]{40}(-|[0-9a-f]{24}-)[a-zA-Z0-9_.-]+$ ]] || return 1
  revision="${lines[3]%%-*}"
  git -C "$ROOT" cat-file -e "$revision^{commit}" 2>/dev/null || return 1
  observation="$receipt.observations/${lines[3]}"
  cmp -s -- "$receipt" <(mutation_receipt_body "$slug" "$key" "${lines[3]}" "$observation")
}

mutation_receipt_body() { # mutation_receipt_body <slug> <witness-key> <execution-id> <observation>
  local slug="$1" key="$2" origin="$3" dir="$4" file size
  for file in suite.log witness.log; do
    [ -f "$dir/$file" ] && [ ! -L "$dir/$file" ] || return 1
    size="$(stat -c '%s' -- "$dir/$file")" && [ "$size" -le 32768 ] || return 1
    mutation_witness_caught "$dir/$file" || return 1
  done
  [ "$(killer_of "$dir/suite.log")" = "$WITNESS_STEP" ] || return 1
  printf '%s\n' 'sdd-mutation-witness-v2 caught' "$slug" "$key" "$origin"
  ( cd -- "$dir" && sha256sum -- suite.log witness.log )
}

mutation_receipt_write() { # mutation_receipt_write <file> <slug> <witness-key> <execution-id> <suite-log> <witness-log>
  local receipt="$1" origin="$4" tmp observation
  [[ "$origin" =~ ^[0-9a-f]{40}(-|[0-9a-f]{24}-)[a-zA-Z0-9_.-]+$ ]] || return 1
  mkdir -p -- "$receipt.observations" || return 1
  # Create both original logs before publishing the pointer to their hashes.
  observation="$receipt.observations/$origin"
  mkdir -m 700 -- "$observation" || return 1
  cp -- "$5" "$observation/suite.log" && cp -- "$6" "$observation/witness.log" || return 1
  tmp="$(mktemp -- "$receipt.tmp.XXXXXXXX")" || return 1
  if mutation_receipt_body "$2" "$3" "$origin" "$observation" > "$tmp" \
     && mv -fT -- "$tmp" "$receipt"; then
    return 0
  fi
  rm -f -- "$tmp"
  return 1
}

reuse_selftest() {
  local slug=RUN_entrypoint_unguarded box="$WORK/reuse" receipt="$WORK/receipt"
  local before after system origin rc=0 suite_rc=0
  origin="$(git -C "$ROOT" rev-parse HEAD)" || return 1
  system="$(mutation_witness_system)" || return 1
  sandbox "$box" || return 1
  if mutation_witness "$box" > "$WORK/witness.log" 2>&1; then
    apply_mutant "mut_$slug" "$box" || return 1
  else
    echo "  FAIL  reuse: the original witness control did not pass" >&2
    return 1
  fi
  mutation_witness "$box" > "$WORK/witness.log" 2>&1 || rc=$?
  run_mutation_suite "$box" "$WITNESS_STEP" > "$WORK/witness-suite.log" 2>&1 || suite_rc=$?
  before="$(mutation_witness_key "$box" "$system")" || return 1
  [ "$rc:$suite_rc" = 1:1 ] && mutation_witness_caught "$WORK/witness.log" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$before" || return 1
  mutation_receipt_write "$receipt" "$slug" "$before" "$origin-fixture" \
    "$WORK/witness-suite.log" "$WORK/witness.log" || return 1
  mutation_receipt_hit "$receipt" "$slug" "$before" || return 1
  ! mutation_receipt_hit "$receipt" "different-mutant" "$before" || return 1
  after="$(mutation_witness_key "$box" "$system different-context")" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$after" || return 1
  printf '\nAn agent prose edit for the paired control.\n' >> "$box/agents/sdd-executor.md"
  after="$(mutation_witness_key "$box" "$system")" || return 1
  [ "$after" = "$before" ] && mutation_receipt_hit "$receipt" "$slug" "$after" || return 1
  chmod a-x "$box/bin/sdd" || return 1
  after="$(mutation_witness_key "$box" "$system")" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$after" || return 1
  printf '\n# A changed runner input for the paired control.\n' >> "$box/bin/sdd"
  after="$(mutation_witness_key "$box" "$system")" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$after" || return 1
  mutation_receipt_write "$receipt" "$slug" "$before" "$(printf '%040d' 0)-missing" \
    "$WORK/witness-suite.log" "$WORK/witness.log" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$before" || return 1
  mutation_receipt_write "$receipt" "$slug" "$before" "$origin-evidence" \
    "$WORK/witness-suite.log" "$WORK/witness.log" || return 1
  mv -- "$receipt.observations/$origin-evidence/witness.log" "$WORK/missing-witness" || return 1
  ! mutation_receipt_hit "$receipt" "$slug" "$before" || return 1
  printf 'malformed receipt\n' > "$receipt"
  ! mutation_receipt_hit "$receipt" "$slug" "$before" || return 1
  printf '\n' >> "$box/tests/check-entrypoint.sh"
  ! mutation_witness_key "$box" "$system" >/dev/null || return 1
  pass 'reuse: an observed witness survives an agent edit; changed sensor, chmod and bad records require execution'

  PROOF_DIR="$WORK/proofs"
  PROOF_SYSTEM="$system"
  KILLER["$slug"]="$WITNESS_STEP"
  SDD_EP_FORCE_FAIL=invalid-stage run_mutant "$slug"
  [ "$(cat "$WORK/$slug.rc")" = 1 ] && [ -s "$WORK/$slug.proof" ] \
    && [ ! -e "$WORK/$slug.reused" ] || return 1
  local original
  original="$(cat "$WORK/$slug.proof")" || return 1
  [ ! -e "$PROOF_DIR/$slug/$original" ] || return 1
  publish_mutation_receipts "$origin-fixture" "$slug" || return 1
  mv -- "$WORK/$slug" "$WORK/cold-mutant" || return 1
  rm -f -- "$WORK/$slug.proof" || return 1
  REUSE_PROVEN=1
  run_mutant "$slug"
  [ "$(cat "$WORK/$slug.rc")" = 1 ] && [ -s "$WORK/$slug.reused" ] \
    && [ ! -e "$WORK/$slug.proof" ] || return 1
  REUSE_PROVEN=0
  mv -- "$WORK/$slug" "$WORK/reused-mutant" || return 1
  rm -f -- "$WORK/$slug.reused" || return 1
  run_mutant "$slug"
  [ ! -e "$WORK/$slug.reused" ] && [ -s "$WORK/$slug.proof" ] || return 1
  pass 'reuse: the catalogue reuses a prior kill and the integral path executes it again'
}

WITNESS_SLUG=RUN_entrypoint_unguarded
WITNESS_STEP='entry point cannot fall through into itself'
WITNESS_FAILURE='  FAIL  bin/sdd: the entry point is `main "$@"`'
PROOF_DIR='' PROOF_SYSTEM='' REUSE_PROVEN=0
run_mutant() {
  # Two `local`s on purpose (SC2318): collapsed into one, the `$slug` on the right expands BEFORE
  # this line's own assignment lands, so it reads the caller's global — correct today only by the
  # coincidence that the loop variable happens to share the name. Rename the loop variable and
  # every mutant silently shares `$WORK/`, one box for all of them.
  local slug="$1"
  local box="$WORK/$slug" arc=0 key='' rc=0 proof_rc=0
  if ! sandbox "$box"; then
    echo 99 > "$box.rc"
    return
  fi
  apply_mutant "mut_$slug" "$box" || arc=$?
  if [ "$arc" -ne 0 ]; then echo "$arc" > "$box.rc"; return; fi
  if [ "$slug" = "$WITNESS_SLUG" ] && [ -n "$PROOF_DIR" ]; then
    key="$(mutation_witness_key "$box" "$PROOF_SYSTEM")" || key=''
    if [ -n "$key" ] && [ "$REUSE_PROVEN" = 1 ] && [ "${KILLER[$slug]:-}" = "$WITNESS_STEP" ] \
       && mutation_receipt_hit "$PROOF_DIR/$slug/$key" "$slug" "$key"; then
      printf '%s\n' "$key" > "$box.reused" || return 1
      printf '%s\n' "$WITNESS_STEP" > "$box.killer" || return 1
      printf '%s\n' "${SECS[$slug]:-}" > "$box.secs" || return 1
      echo 1 > "$box.rc"
      return
    fi
  fi
  local t0=$SECONDS
  run_mutation_suite "$box" "${KILLER[$slug]:-}" > "$box.log" 2>&1 || rc=$?
  echo "$((SECONDS - t0))" > "$box.secs"
  echo "$rc" > "$box.rc"
  # A timed-out mutant names no killer: the step that ran out of time did not kill it.
  [ "$rc" -eq 0 ] || [ "$rc" -eq 124 ] || killer_of "$box.log" > "$box.killer"
  # Train only on the named failure from a real suite run and a matching isolated
  # witness. Publication is deferred until the parent accepts the suite controls.
  if [ -n "$key" ] && [ "$rc" -eq 1 ] && [ "$(cat "$box.killer")" = "$WITNESS_STEP" ] \
     && mutation_witness_caught "$box.log"; then
    mutation_witness "$box" > "$box.witness.log" 2>&1 || proof_rc=$?
    if [ "$proof_rc" -eq 1 ] && mutation_witness_caught "$box.witness.log" \
       && [ "$(mutation_witness_key "$box" "$PROOF_SYSTEM")" = "$key" ]; then
      printf '%s\n' "$key" > "$box.proof"
    fi
  fi
}

publish_mutation_receipts() { # publish_mutation_receipts <execution-id> <slug> ...
  local origin="$1" slug key
  shift
  for slug in "$@"; do
    [ -s "$WORK/$slug.proof" ] || continue
    key="$(cat "$WORK/$slug.proof")" || return 1
    [[ "$key" =~ ^[0-9a-f]{64}$ ]] || return 1
    mkdir -p -- "$PROOF_DIR/$slug" &&
      mutation_receipt_write "$PROOF_DIR/$slug/$key" "$slug" "$key" "$origin" \
        "$WORK/$slug.log" "$WORK/$slug.witness.log" || return 1
  done
}

# The controls by killer (issue 169). FIRSTS holds the distinct killers of the map, one control
# each, run in a sandbox of its own with that killer first — the order the map hands the mutants it
# killed. They ride the pool as pseudo-jobs named `@first:<k>`, ahead of the mutants; a red one stops
# the launches as a red control does (control_red reads every control*.rc), and controls_verdict
# refuses the score. They never score: the scoring loop reads CATALOG, never ORDER.
FIRSTS=()
run_first_control() { # run_first_control <k> — writes $WORK/control-first-<k>.rc and .log
  local box="$WORK/control-first-$1" rc=0
  [ -d "$box" ] || sandbox "$box"
  run_mutation_suite "$box" "${FIRSTS[$1-1]}" > "$WORK/control-first-$1.log" 2>&1 || rc=$?
  echo "$rc" > "$WORK/control-first-$1.rc"
}
run_job() { # run_job <slug | @first:<k>> — the pool's one job function
  case "$1" in @first:*) run_first_control "${1#@first:}" ;; *) run_mutant "$1" ;; esac
}
distinct_killers() { # the distinct steps of KILLER, one per line, sorted — a function so a selftest measures it
  printf '%s\n' ${KILLER[@]+"${KILLER[@]}"} | LC_ALL=C sort -u | sed '/^$/d'
}

# The join from a step title to the tests/check-*.sh its `run` line executes. check-health.sh sources
# these two for its census of the suite (issue 192 moved them here, where --touched needs them too);
# keep each one short and closed, the guard it reads them with.
census_join() { # census_join <run-all.sh> — the file with every `\`-continued line joined onto one
  sed -e ':a' -e '/\\$/N; s/[[:space:]]*\\\n[[:space:]]*/ /; ta' "$1"
}
census_file_of() { # census_file_of <step title> <joined run-all> — the tests/check-*.sh it runs
  local hits
  hits="$(grep -F -- "run \"$1\" \"\$ROOT/tests/check-" <<< "$2" \
          | sed -n 's|.*"\$ROOT/tests/\(check-[a-z-]*\.sh\)".*|\1|p')" || true
  printf '%s' "${hits%%$'\n'*}"
}

# touched_select <repo> <rev> — the slice of the catalogue a diff of tests/ calls for (issue 192).
# CALLED, never read through $( ), because it publishes:
#   TOUCHED_SLUGS     the slugs, in CATALOG order, whose killer step runs a touched sensor file
#   TOUCHED_SENSORS   the touched files some mutant names as killer
#   TOUCHED_OTHER     the touched tests/ paths no mutant names as killer — the catalogue answers for them
#   TOUCHED_GONE      touched killer sensors the tree no longer has — their mutants are not selected
#   TOUCHED_NOJOIN    killer steps of the map that join to no tests/check-*.sh
#   TOUCHED_UNMAPPED  slugs of CATALOG with no line in the map
#   TOUCHED_FILE_OF   slug → the sensor file its killer runs, for every selected slug
# <rev> goes to `git diff` verbatim: one revision is compared with the working tree, a range with
# its other end. Reads KILLER (load_killer_maps) and RUNALL_JOINED (census_join of run-all.sh). An
# empty map and a revision that does not resolve are refused with rc 2, said — "0 selected, rc 0"
# would read as "nothing of yours to check" when the truth is "nothing to check WITH".
touched_select() {
  local repo="$1" rev="$2" paths p step f slug
  local -A step_file=() sensor_set=() hit=()
  TOUCHED_SLUGS=(); TOUCHED_SENSORS=(); TOUCHED_OTHER=(); TOUCHED_GONE=(); TOUCHED_NOJOIN=0; TOUCHED_UNMAPPED=0
  TOUCHED_FILE_OF=()
  if [ "${#KILLER[@]}" -eq 0 ]; then
    echo "check-mutation.sh: --touched has no killer map to read (${TOUCHED_MAP:-$KILLERS_FILE}) — \`sdd health\` writes it; until then --only <slug> [sensor.sh] runs one mutant" >&2
    return 2
  fi
  # `--end-of-options`: a revision spelled like an option stays a revision (final review of the
  # branch measured `--output=<file>` writing the file and answering "0 selected").
  if ! paths="$(git -C "$repo" diff --name-only --end-of-options "$rev" -- tests/ 2>/dev/null)"; then
    echo "check-mutation.sh: --touched '$rev' resolves to no revision or range of $repo" >&2
    return 2
  fi
  while IFS= read -r step; do
    [ -n "$step" ] || continue
    f="$(census_file_of "$step" "$RUNALL_JOINED")"
    if [ -n "$f" ]; then step_file["$step"]="$f"; sensor_set["$f"]=1; else TOUCHED_NOJOIN=$((TOUCHED_NOJOIN + 1)); fi
  done < <(distinct_killers)
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    f="${p#tests/}"
    if [ -z "${sensor_set[$f]:-}" ]; then TOUCHED_OTHER+=("$p")
    elif [ ! -f "$repo/$p" ]; then TOUCHED_GONE+=("$p")
    else TOUCHED_SENSORS+=("$f"); hit["$f"]=1; fi
  done <<< "$paths"
  for slug in "${CATALOG[@]}"; do
    step="${KILLER[$slug]:-}"
    if [ -z "$step" ]; then TOUCHED_UNMAPPED=$((TOUCHED_UNMAPPED + 1)); continue; fi
    f="${step_file[$step]:-}"
    if [ -n "$f" ] && [ -n "${hit[$f]:-}" ]; then TOUCHED_SLUGS+=("$slug"); TOUCHED_FILE_OF["$slug"]="$f"; fi
  done
  return 0
}
declare -A TOUCHED_FILE_OF=()

# touched_verdict <dir> <slug...> — reads <dir>/<slug>.rc of each selected mutant through rc_verdict,
# the catalogue's own reading. A mutant its killer no longer catches is LOST: named, with the --only
# command that escalates it to the whole suite. rc 0 only when every one is still caught. It does not
# rewrite the killer map and prints no `score:` — that is the catalogue's, and only sdd health's.
touched_verdict() {
  local dir="$1" slug rc k=0 n=0
  shift
  for slug in "$@"; do
    n=$((n + 1))
    rc="$(cat "$dir/$slug.rc" 2>/dev/null || echo 99)"
    case "$(rc_verdict "$rc")" in
      caught) k=$((k + 1)) ;;
      survived)  fail "touched: $slug is NOT caught by ${TOUCHED_FILE_OF[$slug]:-its killer} any more" \
                      "escalate: tests/check-mutation.sh --only $slug" ;;
      broken)    fail "CATALOGUE-BROKEN: $slug — its anchor no longer applies" \
                      "fix the anchor; tests/check-mutation.sh --anchors names every one" ;;
      timed-out) fail "TIMED-OUT: $slug — inconclusive, never caught" "escalate: tests/check-mutation.sh --only $slug" ;;
      missing)   fail "touched: $slug produced no result" "escalate: tests/check-mutation.sh --only $slug" ;;
    esac
  done
  if [ "$k" -eq "$n" ]; then
    pass "touched: $k of $n selected mutant(s) still caught by their killer"
    return 0
  fi
  printf '  FAIL  touched: %d of %d selected mutant(s) still caught by their killer\n' "$k" "$n" >&2
  return 1
}

# rc_verdict <suite rc> → how the catalogue reads a mutant's rc: broken (90/91, the mutant never
# applied), survived (0), missing (99, no rc written), timed-out (124, a step outlived its deadline
# inside the mutant — run-all.sh's own number, issue #112) or caught. Its own function so that
# check-health.sh can SOURCE it, as it does killer_of: 124 read as caught would let a slow machine
# raise the score.
rc_verdict() {
  case "$1" in
    90|91) echo broken ;; 0) echo survived ;; 99) echo missing ;; 124) echo timed-out ;; *) echo caught ;;
  esac
}

# killer_of <suite log> → the name of the step that killed the mutant: the LAST step header the
# suite printed (`run()` prints `\033[1m▸ <name>\033[0m` before each step, and under SDD_MUTANT the
# first red step ends the run). Anchored at the start of the line, ESC included, so a `▸` quoted
# inside a sensor's own output is never read as a step. Empty when there is none.
killer_of() {
  sed -n "s/^"$'\033'"\[1m▸ \(.*\)"$'\033'"\[0m\$/\1/p" "$1" | tail -n 1
}

# The killer map: <slug> TAB <step name> TAB <seconds>, learned from the last catalogue and handed
# back to each mutant as SDD_MUTANT_FIRST, so the step that killed it runs first (see the note
# above PASS in run-all.sh: over 40 mutants of 583b3c3 the suite summed 4796/4828 s before, 1959 s
# after). It is an ORDER hint and nothing else — a stale or garbled line costs time and changes no
# step a mutant runs, because run-all.sh still runs every step of a mutant the named one did not kill.
# That the ORDER moves no verdict is asserted since issue 169: one control per distinct killer of
# the map, that killer first, has to come back green or the score is refused.
# The seconds are the mutant's own suite time; the pool reads them to launch the longest first.
#
# It lives in the git common dir, <common>/sdd-mutation/killers.tsv (ADR 0021): the main checkout
# and every linked worktree of the clone read and write that one file, so `git worktree remove`
# takes nothing a catalogue learned, and it sits outside every worktree — outside the directories of
# mutation_stamp_key too, so learning it never invalidates a stamp. The checkout's own
# .sdd/cache/mutation-killers.tsv, where the map lived before, is the SEED: read for the slugs the
# shared map does not know, never written. A root outside git keeps its map there, as before.
#
# killers_paths <root> — PUBLISHES KILLERS_FILE (the map read first, and the only one a write
# touches) and LEGACY_KILLERS_FILE (the seed, <root>/.sdd/cache/mutation-killers.tsv); outside git
# the two are one file. CALLED, never read through $( ), because it publishes two names. The common
# dir counts only as an ABSOLUTE answer: a git older than 2.31, where --path-format was born, echoes
# the flag back and exits 0, and that two-line answer is refused. It is then resolved the old way: cd
# into <root>, then into git's plain answer (relative at a root, absolute from a linked worktree),
# then pwd -P. That is the fallback bin/sdd's git_common_dir_abs takes for the stamps (its old-git
# pair is in tests/check-autonomy.sh), copied because this file never sources bin/sdd, so an old git
# does not split the map from the stamps. killers_selftest reaches this fallback through a shim of
# the old git, for a root and its linked worktree, and proves it reached it by the shim's trace.
killers_paths() { # killers_paths <root>
  local common
  LEGACY_KILLERS_FILE="$1/.sdd/cache/mutation-killers.tsv"
  KILLERS_FILE="$LEGACY_KILLERS_FILE"
  common="$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 0
  case "$common" in
    /*) ;;
    *) common="$(git -C "$1" rev-parse --git-common-dir 2>/dev/null)" && [ -n "$common" ] || return 0
       common="$(CDPATH='' cd "$1" && CDPATH='' cd "$common" && pwd -P)" && [ -n "$common" ] || return 0 ;;
  esac
  KILLERS_FILE="$common/sdd-mutation/killers.tsv"
}

# write_killer_map <dir> — rewrites KILLERS_FILE, atomically, as a union read NOW and not when the
# run started, since another worktree's catalogue may have written it meanwhile: a slug of CATALOG
# takes this run's line from <dir>/<slug>.killer and .secs, and leaves the shared file when it has
# none; every other slug keeps the line load_killer_maps reads for it, the shared map's or, failing
# it, the seed's — another branch's catalogue holds mutants this one does not. The seed is never
# written. rc 1 when the map could not be written, and no tmp file outlives the call.
# Declared, not closed. A slug that left the shared file comes BACK on the next read wherever the
# seed (.sdd/cache/mutation-killers.tsv) knows it, with the seed's old line, because the seed is
# read for every slug the shared map does not know (ADR 0021, decision 5). So in a checkout with a
# seed that knows it, a survivor (a known gap included) or a TIMED-OUT mutant is not launched first
# with the ones that have no recorded time (launch_order) but by its old time, and it runs its old
# killer first: time, never a verdict, for as long as that seed is there. A slug no catalogue lists
# any more keeps its line for good, and a killer step only such a line names adds one control by
# killer, run in the usual order (run-all.sh runs a name that matches nothing that way): time, never
# a verdict. Two catalogues writing at the same instant keep the last mv (ADR 0021).
write_killer_map() { # write_killer_map <dir>
  local dir="$1" slug k
  local -A KILLER=() SECS=() listed=()
  load_killer_maps
  for slug in "${CATALOG[@]}"; do listed["$slug"]=1; done
  if mkdir -p "${KILLERS_FILE%/*}" 2>/dev/null \
     && { for slug in "${CATALOG[@]}"; do
            [ -s "$dir/$slug.killer" ] || continue
            printf '%s\t%s\t%s\n' "$slug" "$(cat "$dir/$slug.killer")" "$(cat "$dir/$slug.secs" 2>/dev/null || true)"
          done
          for k in ${KILLER[@]+"${!KILLER[@]}"}; do
            [ -n "${listed[$k]+set}" ] || printf '%s\t%s\t%s\n' "$k" "${KILLER[$k]}" "${SECS[$k]:-}"
          done | LC_ALL=C sort; } > "$KILLERS_FILE.tmp.$$" \
     && mv -f "$KILLERS_FILE.tmp.$$" "$KILLERS_FILE"; then
    return 0
  fi
  rm -f "$KILLERS_FILE.tmp.$$"
  return 1
}

KILLERS_FILE='' LEGACY_KILLERS_FILE=''
killers_paths "$ROOT"

# ---------------------------------------------------------------------------
# The catalogue's own size and membership, checked before ANY mode runs (issue #105). They lived
# inside --anchors only, so the full mode — the one `sdd health` runs and the one this file's usage
# line promises means "catalogue intact" — printed `score: 0 caught, 0 known gap(s), of 0` and exited
# 0 over `CATALOG=()`, after a whole control run. cmd_health has its own floor on that line, but the
# runner also tells the operator to run the catalogue by hand, and there nothing stood in the way.
# Here an emptied, unparsed or partly unlisted catalogue is refused in every mode, in a second.
# ---------------------------------------------------------------------------
CATALOGUE_FLOOR=420
if [ "${#CATALOG[@]}" -lt "$CATALOGUE_FLOOR" ]; then
  fail "SENSOR-BROKEN: the catalogue lists ${#CATALOG[@]} mutant(s), below the floor of $CATALOGUE_FLOOR" \
       "an emptied or unparsed catalogue would report every anchor intact and score nothing as caught"
  exit 1
fi
# A mutant DEFINED but never LISTED is dead code that no loop here runs, and the fast suite used
# to stay green over it: four `mut_PRE_node_*` sat outside CATALOG for a whole branch, and only
# `sdd health` — an hour in — would have said "ran 397 of the 401 defined". The definitions are
# read with health's own spelling (`^mut_…() {`).
catalogue_orphans() { # catalogue_orphans <defined, one per line> <listed, one per line>
  comm -23 <(sort -u <<< "$1") <(sort -u <<< "$2")
}
# The same spelling is NOT the same population: health counts every definition (`grep -c`), and
# the orphan check above de-duplicates both sides. A mutant defined twice — four were, pasted by an
# insert script in PR #203 — left this check green while cmd_health would have read "ran 563 of
# the 567 defined" and refused to stamp, fifty minutes in (CodeRabbit on PR #203). A name listed
# twice in CATALOG breaks the same equality from the other side. Both are refused here.
catalogue_dups() { sort <<< "$1" | uniq -d; } # catalogue_dups <names, one per line>
if [ "$(catalogue_orphans $'a\nb' 'a')" != b ] || [ -n "$(catalogue_orphans 'a' $'a\nb')" ] \
   || [ "$(catalogue_dups $'a\nb\na')" != a ] || [ -n "$(catalogue_dups $'a\nb')" ]; then
  fail "SENSOR-BROKEN: catalogue_orphans or catalogue_dups misread a world whose answer is known" \
       "expected 'b' orphaned from {a, b} vs {a} and nothing the other way round, and 'a' twice in {a, b, a}"
  exit 1
fi
defined_names="$(sed -nE 's/^mut_([A-Za-z0-9_]+)\(\) \{.*/\1/p' "$ROOT/tests/check-mutation.sh")"
dups="$(catalogue_dups "$defined_names")$(catalogue_dups "$(printf '%s\n' "${CATALOG[@]}")")"
if [ -n "$dups" ]; then
  fail "CATALOGUE-BROKEN: mutant(s) defined or listed more than once — sdd health counts every definition and every entry, so its census would disagree with this catalogue" \
       "$(tr '\n' ' ' <<< "$dups")"
  exit 1
fi
orphans="$(catalogue_orphans "$defined_names" "$(printf '%s\n' "${CATALOG[@]}")")"
if [ -n "$orphans" ]; then
  fail "CATALOGUE-BROKEN: mutant(s) defined but absent from CATALOG — nothing runs them" \
       "$(tr '\n' ' ' <<< "$orphans")"
  exit 1
fi
pass "the catalogue lists ${#CATALOG[@]} mutants (floor $CATALOGUE_FLOOR), every mut_* defined in this file among them, each once"
if controls_selftest; then
  pass "controls: one control per distinct killer of the map, that killer first — a red or missing one refuses the score (selftest)"
else
  echo "the controls by killer do not measure what they claim — refusing to score mutants with them" >&2
  exit 1
fi
if touched_selftest; then
  pass "touched: the diff selects the mutants its sensors killed (selftest)"
else
  echo "the --touched selection does not measure what it claims — refusing to run with it" >&2
  exit 1
fi
if killers_selftest; then
  pass "killers: the map lives in the git common dir a linked worktree shares, the .sdd/cache map seeds it and the shared line wins, and a write keeps the slugs outside this catalogue (selftest)"
else
  echo "the killer map is not resolved, read or written the way every worktree shares it — refusing to run with it" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# --anchors: apply every mutant to a copy of bin/ and stop there — no suite, no control run.
#
# Only bin/ is copied, because a mutant only ever edits bin/ (apply_mutant's own diff reads bin/
# alone). Before the loop, the two failure answers are proved on a world whose answer is known —
# a mutation that changes nothing must read 90, one that breaks the syntax must read 91 — or a
# broken apply_mutant would certify every anchor. The floor and the orphan check that refuse an
# emptied or partly unlisted catalogue run above, for every mode: an empty loop reports "0 broken"
# here and "0 of 0" in the full mode, forever.
# ---------------------------------------------------------------------------
if [ "$ANCHORS_ONLY" = 1 ]; then
  anchor_box() { mkdir -p "$1"; cp -r "$ROOT/bin" "$1/"; }
  anchor_control_noop()       { :; }
  anchor_control_intact()     { printf '# a mutation that lands and stays valid\n' >> "$1"; }
  anchor_control_invalid()    { printf 'if\n' >> "$1"; }
  anchor_control_invalid_py() { printf 'def\n' >> "${1%/*}/sdd-coordination.py"; }
  anchor_control_invalid_worker() { printf 'if\n' >> "${1%/*}/sdd-worker"; }
  anchor_one() { # anchor_one <name> <function> — writes <box>.rc like run_mutant, for the same scoring
    local box="$WORK/$1" arc=0
    anchor_box "$box"
    apply_mutant "$2" "$box" || arc=$?
    echo "$arc" > "$box.rc"
  }
  # anchor_verdict <name=function>... — rc 1 when any entry no longer applies, naming each one. The
  # SAME function scores the control catalogue below and the real one, so the failing path — pool,
  # scoring, verdict — is exercised end to end, not only apply_mutant (Codex on PR #58).
  anchor_verdict() {
    local entry rc running=0 broken=0
    for entry in "$@"; do
      anchor_one "${entry%%=*}" "${entry#*=}" &
      running=$((running + 1))
      if [ "$running" -ge "$JOBS" ]; then wait -n 2>/dev/null || wait; running=$((running - 1)); fi
    done
    wait
    for entry in "$@"; do
      rc="$(cat "$WORK/${entry%%=*}.rc" 2>/dev/null || echo 99)"
      [ "$rc" = 0 ] && continue
      fail "CATALOGUE-BROKEN: ${entry%%=*} (rc $rc)" "$(cat "$WORK/${entry%%=*}.log" 2>/dev/null || echo 'no result')"
      broken=$((broken + 1))
    done
    [ "$broken" -eq 0 ]
  }
  for ctl in noop:90 invalid:91 invalid_py:91 invalid_worker:91; do
    anchor_box "$WORK/_control_${ctl%%:*}"
    crc=0; apply_mutant "anchor_control_${ctl%%:*}" "$WORK/_control_${ctl%%:*}" || crc=$?
    if [ "$crc" != "${ctl##*:}" ]; then
      fail "SENSOR-BROKEN: apply_mutant answered $crc for a ${ctl%%:*} mutation" \
           "expected ${ctl##*:} — every anchor verdict below would be unfounded"
      exit 1
    fi
  done
  pass "apply_mutant tells a mutation that changes nothing (90) and one that breaks bash or Python (91)"
  # End to end: a catalogue of one intact mutant and one that changes nothing must be REFUSED.
  if ! anchor_verdict "_verdict_alone=anchor_control_intact" >/dev/null 2>&1; then
    fail "SENSOR-BROKEN: the anchors verdict refused a catalogue whose one mutant applies cleanly" \
         "every run would be red whatever the anchors say"
    exit 1
  fi
  if anchor_verdict "_verdict_ok=anchor_control_intact" "_verdict_broken=anchor_control_noop" >/dev/null 2>&1; then
    fail "SENSOR-BROKEN: the anchors verdict passed a catalogue carrying a mutant that changes nothing" \
         "the scoring path would certify every broken anchor"
    exit 1
  fi
  pass "the verdict refuses a catalogue with one broken anchor (pool, scoring and verdict exercised)"
  entries=()
  for slug in "${CATALOG[@]}"; do entries+=("$slug=mut_$slug"); done
  # ⚠️ The one line the controls above cannot assert on: `if anchor_verdict` sabotaged into `if true`
  # is this sensor's last line, and the catalogue does not mutate tests/ — declared, not claimed.
  if anchor_verdict "${entries[@]}"; then
    pass "anchors: all ${#CATALOG[@]} mutants still apply and leave valid code"
    exit 0
  fi
  printf 'mutant(s) no longer apply — fix their anchors before the catalogue scores them as survivors\n' >&2
  exit 1
fi

# Mutation copies live under /tmp, but the ledger's control repository must live
# outside it. In the offline sandbox the original checkout can supply this directory.
export SDD_MUTATION_FIXTURE_ROOT="$ROOT"

# The control of the catalogue: the whole suite on an unsabotaged copy (see CONTROL run below).
# Defined here because --only, the next block, runs the same control before reading its one mutant.
# CONTROL_FIRST is the step it runs first: empty — the usual order, said explicitly and never
# inherited from the environment — except under --only, whose control runs in its mutant's order.
CONTROL_FIRST=''
run_control() {
  local rc=0
  run_mutation_suite "$WORK/control" "${CONTROL_FIRST:-}" > "$WORK/control.log" 2>&1 || rc=$?
  echo "$rc" > "$WORK/control.rc"
}

# ---------------------------------------------------------------------------
# --only <slug> [sensor.sh]: ONE mutant of the catalogue, in a copy — the question a session asks
# before it commits a gate ("does the suite catch my mutant?"), answered in minutes against the
# whole suite, or in seconds against one sensor, instead of the catalogue's hour. Every PR that
# added a gate rebuilt a throwaway helper for it (13 runs of one in PR #200).
#
# It reuses sandbox, apply_mutant, run_mutant, control_verdict and rc_verdict, so it cannot
# disagree with the catalogue about what applies, what a rc means or what a red control is.
# Without a sensor it IS the catalogue's run for that slug: run_mutant, beside run_control.
#
# It is a HINT, and the last line says so. One sensor alone runs with no step deadline (run-all.sh
# gives each step one) and is not one of the steps run-all.sh skips inside a mutant, so it can catch
# a mutant the suite would let through — or the reverse. Only `sdd health` runs the catalogue, and
# only the catalogue stamps. The control is not optional: on a copy that is red with no sabotage,
# every mutant reads caught, which is exactly the vacuity the catalogue's own control exists for.
#
# Not run by the suite, by choice: the only probe that would prove it end to end is a sensor run
# per call, and run-all.sh would then invoke this file a third time (check-health.sh counts the
# invocations). What it shares with the catalogue is measured there; its own branches are not.
# ---------------------------------------------------------------------------
# only_sensor <box> <name> [sensor] — one sensor, under the SDD_MUTANT a mutant's suite runs with
# (so it stops at its first red, as it would inside the catalogue); <name>.rc and .log in $WORK. The
# sensor defaults to --only's. With a DEADLINE, because a mutant can make a sensor hang and
# run-all.sh's per-step deadline is not in this path (CodeRabbit on PR #203). 720 s is run-all.sh's
# largest step deadline; SDD_ONLY_DEADLINE overrides it. A run that reaches the deadline is written
# as 124 whatever `timeout` returned — 137 after the KILL would otherwise read as caught — and
# rc_verdict reads 124 as timed-out: inconclusive, never caught, exactly as inside the catalogue.
# Shared by --only <slug> <sensor> and --touched since issue 192.
only_sensor() {
  local rc=0 t0=$SECONDS
  SDD_MUTANT=1 timeout -k 10 "$ONLY_DEADLINE" bash "$1/tests/${3:-$ONLY_SENSOR}" > "$WORK/$2.log" 2>&1 || rc=$?
  [ $((SECONDS - t0)) -lt "$ONLY_DEADLINE" ] || rc=124
  echo "$rc" > "$WORK/$2.rc"
}
only_deadline() { # sets ONLY_DEADLINE, or exits 2 naming the bad value
  ONLY_DEADLINE="${SDD_ONLY_DEADLINE:-720}"
  case "$ONLY_DEADLINE" in
    ''|0*|*[!0-9]*) echo "check-mutation.sh: SDD_ONLY_DEADLINE must be a whole number of seconds >= 1 (got: $ONLY_DEADLINE)" >&2; exit 2 ;;
  esac
}

if [ "$REUSE_SELFTEST" = 1 ]; then
  reuse_selftest || { echo "  FAIL  mutation witness reuse selftest" >&2; exit 1; }
  exit 0
fi

if [ -n "$ONLY_SLUG" ]; then
  known=0
  for slug in "${CATALOG[@]}"; do [ "$slug" = "$ONLY_SLUG" ] && { known=1; break; }; done
  if [ "$known" = 0 ] || ! declare -F "mut_$ONLY_SLUG" >/dev/null; then
    echo "check-mutation.sh: '$ONLY_SLUG' is not a mutant of CATALOG (give the slug, without the mut_ prefix)" >&2
    exit 2
  fi
  case "$ONLY_SENSOR" in
    "") ;;
    check-mutation.sh) echo "check-mutation.sh: --only cannot run the catalogue inside a mutant" >&2; exit 2 ;;
    */*) echo "check-mutation.sh: the sensor is a file name under tests/, like check-gates.sh (got '$ONLY_SENSOR')" >&2; exit 2 ;;
    check-*.sh) [ -f "$ROOT/tests/$ONLY_SENSOR" ] \
                  || { echo "check-mutation.sh: tests/$ONLY_SENSOR does not exist" >&2; exit 2; } ;;
    *) echo "check-mutation.sh: the sensor is a file name under tests/, like check-gates.sh (got '$ONLY_SENSOR')" >&2; exit 2 ;;
  esac
  sandbox "$WORK/control"
  box="$WORK/$ONLY_SLUG"
  if [ -z "$ONLY_SENSOR" ]; then
    what="the suite"
    load_killer_maps
    echo "== --only $ONLY_SLUG: control and mutant, each a whole suite run (minutes) =="
    CONTROL_FIRST="${KILLER[$ONLY_SLUG]:-}"
    run_control &
    run_mutant "$ONLY_SLUG"
    wait
  else
    what="$ONLY_SENSOR"
    only_deadline
    echo "== --only $ONLY_SLUG: control and mutant against $ONLY_SENSOR alone =="
    only_sensor "$WORK/control" control &
    sandbox "$box"
    arc=0; apply_mutant "mut_$ONLY_SLUG" "$box" || arc=$?
    if [ "$arc" -eq 0 ]; then only_sensor "$box" "$ONLY_SLUG"; else echo "$arc" > "$box.rc"; fi
    wait
  fi
  if ! why="$(control_verdict "$WORK")"; then
    fail "$why" "$what on an unsabotaged copy says nothing about the mutant — see $WORK/control.log"
    tail -20 "$WORK/control.log" >&2
    exit 1
  fi
  pass "control: $what is green on an unsabotaged copy"
  rc="$(cat "$box.rc" 2>/dev/null || echo 99)"
  case "$(rc_verdict "$rc")" in
    caught)
      killer="$(cat "$box.killer" 2>/dev/null || true)"
      pass "$ONLY_SLUG — $what dies (rc $rc)${killer:+, first red step: $killer}" ;;
    survived)
      fail "$ONLY_SLUG is NOT caught by $what" "it stayed green with the runner sabotaged — an assertion is missing" ;;
    broken)
      fail "CATALOGUE-BROKEN: $ONLY_SLUG" "$(cat "$box.log" 2>/dev/null || echo 'no log')" ;;
    timed-out)
      fail "TIMED-OUT: $ONLY_SLUG — a step outlived its timeout inside the mutant; inconclusive" "$(tail -5 "$box.log")" ;;
    missing)
      fail "$ONLY_SLUG produced no result" "the mutant died before writing its rc" ;;
  esac
  echo "hint only — \`sdd health\` runs the whole catalogue, and only it writes the mutation stamp"
  [ "$(rc_verdict "$rc")" = caught ]
  exit $?
fi

# ---------------------------------------------------------------------------
# --touched <rev> [--list]: the mutants whose last killer is a sensor the diff touched (issue 192).
# The map is the one `sdd health` writes, seeded like every reader's; SDD_KILLERS_FILE overrides
# both HERE and nowhere else, because the full catalogue WRITES the map and an override there would
# overwrite a fixture.
# ---------------------------------------------------------------------------
if [ -n "$TOUCHED_REV" ]; then
  TOUCHED_MAP="${SDD_KILLERS_FILE:-$KILLERS_FILE}"
  if [ -n "${SDD_KILLERS_FILE:-}" ]; then load_killer_map "$TOUCHED_MAP"; else load_killer_maps; fi
  RUNALL_JOINED="$(census_join "$ROOT/tests/run-all.sh")"
  touched_select "$ROOT" "$TOUCHED_REV" || exit $?
  {
    echo "== touched $TOUCHED_REV: ${#TOUCHED_SENSORS[@]} sensor file(s) of the diff killed ${#TOUCHED_SLUGS[@]} mutant(s) of the map =="
    for p in ${TOUCHED_OTHER[@]+"${TOUCHED_OTHER[@]}"}; do
      printf '  note  %s: no mutant of the map names it as killer — the catalogue answers for it (sdd health)\n' "$p"
    done
    for p in ${TOUCHED_GONE[@]+"${TOUCHED_GONE[@]}"}; do
      printf '  note  %s: a killer sensor the tree no longer has — its mutants cannot run against it; the catalogue answers for them\n' "$p"
    done
    [ "$TOUCHED_NOJOIN" -eq 0 ] \
      || printf '  note  %d killer step(s) of the map join to no tests/check-*.sh — --only <slug> runs one of theirs\n' "$TOUCHED_NOJOIN"
    [ "$TOUCHED_UNMAPPED" -eq 0 ] \
      || printf '  note  %d mutant(s) of CATALOG have no line in the map — --only <slug> runs one, and sdd health maps them\n' "$TOUCHED_UNMAPPED"
  } >&2
  if [ "$TOUCHED_LIST" = 1 ]; then
    printf '%s\n' ${TOUCHED_SLUGS[@]+"${TOUCHED_SLUGS[@]}"}
    exit 0
  fi
  if [ "${#TOUCHED_SLUGS[@]}" -eq 0 ]; then
    echo "  note  the diff selects no mutant of the map — nothing for --touched to run; the catalogue answers for the rest"
    exit 0
  fi
  # Each selected mutant against its KILLER alone, in the pool; the control of every touched sensor
  # runs first, on the copy with no sabotage, and a red one stops the launches (control_red reads
  # every control*.rc). The estimate is the map's seconds — each a whole killer-first suite, so an
  # upper bound for one sensor — over JOBS.
  only_deadline
  est=0
  for slug in "${TOUCHED_SLUGS[@]}"; do est=$((est + ${SECS[$slug]:-0})); done
  echo "== touched: ${#TOUCHED_SLUGS[@]} mutant(s) against their killer, at most ~$(( (est + JOBS - 1) / JOBS )) s at $JOBS job(s) (the map's seconds over JOBS) =="
  sandbox "$WORK/control"
  touched_control() {
    local f rc max=0
    for f in "${TOUCHED_SENSORS[@]}"; do
      only_sensor "$WORK/control" "control-$f" "$f"
      rc="$(cat "$WORK/control-$f.rc")"
      [ "$rc" = 0 ] || max="$rc"
    done
    echo "$max" > "$WORK/control.rc"
  }
  touched_mutant() {
    local box="$WORK/$1" arc=0
    sandbox "$box"
    apply_mutant "mut_$1" "$box" || arc=$?
    if [ "$arc" -eq 0 ]; then only_sensor "$box" "$1" "${TOUCHED_FILE_OF[$1]}"; else echo "$arc" > "$box.rc"; fi
  }
  if (: & wait -n) 2>/dev/null; then
    run_pool "$WORK" touched_control touched_mutant "${TOUCHED_SLUGS[@]}"
  else
    control_run "$WORK" touched_control; POOL_LAUNCHED=0
    if ! control_red "$WORK"; then
      for slug in "${TOUCHED_SLUGS[@]}"; do touched_mutant "$slug"; POOL_LAUNCHED=$((POOL_LAUNCHED + 1)); done
    fi
  fi
  for f in "${TOUCHED_SENSORS[@]}"; do
    rc="$(cat "$WORK/control-$f.rc" 2>/dev/null || true)"
    if [ "$rc" != 0 ]; then
      fail "HARNESS-BROKEN: $f is not green on the copy with no sabotage (rc ${rc:-none})" \
           "it says nothing about the mutants it killed — see $WORK/control-$f.log"
      exit 1
    fi
  done
  pass "control: each of the ${#TOUCHED_SENSORS[@]} touched sensor(s) is green on an unsabotaged copy"
  # Exactly the selection, never more: the verdict reads only the selected rcs, so a run that went
  # back to the whole catalogue would still answer right — at the catalogue's cost, an hour, for a
  # mode that exists to take seconds.
  if [ "$POOL_LAUNCHED" != "${#TOUCHED_SLUGS[@]}" ]; then
    fail "HARNESS-BROKEN: --touched launched $POOL_LAUNCHED mutant(s) for a selection of ${#TOUCHED_SLUGS[@]}" \
         "the run and the selection disagree"
    exit 1
  fi
  touched_verdict "$WORK" "${TOUCHED_SLUGS[@]}"; trc=$?
  echo "hint only — \`sdd health\` runs the whole catalogue, and only it writes the mutation stamp"
  exit "$trc"
fi

# ---------------------------------------------------------------------------
# CONTROL run — the copy has to be green with NO sabotage at all.
#
# Without it, a broken copy (a future test reading agents/ or docs/, for instance) would leave
# EVERY mutant red and the score would read 100% while measuring exactly nothing — the same
# vacuity the mutation exists to catch, now inside the measuring device itself.
#
# It is the pool's FIRST job, and the mutants start beside it: run alone first, it cost ~3.9 min
# of an otherwise idle pool (2026-09-25). No score is written before its rc is read below, so no
# verdict can come from a red control; a red or dead control stops further launches (run_pool,
# control_run). `wait -n` is bash 4.3+; without it the control runs first and the mutants go in
# barriers of JOBS — a declared degradation, never a silent one.
# ---------------------------------------------------------------------------
echo "== control (the first job of the pool) =="
sandbox "$WORK/control"

if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  PROOF_SYSTEM="$(mutation_witness_system 2>/dev/null)" || PROOF_SYSTEM=''
  [ -z "$PROOF_SYSTEM" ] || PROOF_DIR="${KILLERS_FILE%/*}/witnesses"
fi
[ "${SDD_MUTATION_REUSE:-0}" != 1 ] || REUSE_PROVEN=1

load_killer_maps
echo "== killer map: ${#KILLER[@]} mutant(s) run their last killer first, ${#SECS[@]} with a recorded time =="
mapfile -t ORDER < <(for slug in "${CATALOG[@]}"; do printf '%s\t%s\n' "$slug" "${SECS[$slug]:-}"; done | launch_order)
# One control per distinct killer of the map, that killer first, ahead of every mutant (issue 169).
# An empty map is zero of them. NOT probed here, and declared: these lines and the verdict call
# below — the selftest drives the functions, and the proof of the wiring is the line the next
# `sdd health` prints, `the kit copy is green with no sabotage, in the usual order and with each of
# the N killer(s) of the map first`.
mapfile -t FIRSTS < <(distinct_killers)
first_jobs=()
for k in ${FIRSTS[@]+"${!FIRSTS[@]}"}; do first_jobs+=("@first:$((k + 1))"); done
ORDER=(${first_jobs[@]+"${first_jobs[@]}"} "${ORDER[@]}")
echo "== controls by killer: ${#FIRSTS[@]} distinct killer(s) of the map, each run first once =="

# ---------------------------------------------------------------------------
# A pool, not batches: the old `[ i % JOBS -eq 0 ] && wait` was a barrier every JOBS mutants, so
# each batch cost its slowest member while the finished slots sat idle. `wait -n` frees a slot as
# soon as ANY mutant exits. Safe because run_mutant shares nothing — each writes its own
# $WORK/<slug>.rc/.log/.secs and the scoring loop below reads the catalogue in order afterwards.
# The launch order is launch_order's: no recorded time first, then the longest first.
if (: & wait -n) 2>/dev/null; then
  echo "== mutants (pool of $JOBS, longest first) =="
  run_pool "$WORK" run_control run_job "${ORDER[@]}"
else
  echo "== mutants (batches of $JOBS — this bash has no 'wait -n': the control runs first) =="
  control_run "$WORK" run_control
  if ! control_red "$WORK"; then
    i=0
    for slug in "${ORDER[@]}"; do
      run_job "$slug" &
      i=$((i + 1))
      [ $((i % JOBS)) -eq 0 ] && wait
    done
    wait
  fi
fi

controls_verdict "$WORK" || exit 1
pass "the kit copy is green with no sabotage, in the usual order and with each of the ${#FIRSTS[@]} killer(s) of the map first"

caught=0; gaps=0; errors=0; reused=0
for slug in "${CATALOG[@]}"; do
  rc="$(cat "$WORK/$slug.rc" 2>/dev/null || echo 99)"
  case "$(rc_verdict "$rc")" in
    broken)
      fail "CATALOGUE-BROKEN: $slug" "$(cat "$WORK/$slug.log")"; errors=$((errors + 1)) ;;
    timed-out)
      fail "TIMED-OUT: $slug — a step outlived its timeout inside the mutant; inconclusive, never caught" \
           "$(tail -5 "$WORK/$slug.log")"
      errors=$((errors + 1)) ;;
    survived)
      # The suite stayed GREEN with the runner sabotaged: nobody measures this sabotage.
      if in_gap_list "$slug"; then
        printf '  warn  %s — known gap, the suite does not catch it (yet)\n' "$slug"
        gaps=$((gaps + 1))
      else
        fail "$slug is NOT caught" "the suite stayed green with the runner sabotaged — an assertion is missing"
        errors=$((errors + 1))
      fi ;;
    missing)
      fail "$slug produced no result" "the mutant died before writing its rc"
      errors=$((errors + 1)) ;;
    caught)
      if in_gap_list "$slug"; then
        fail "$slug is in KNOWN_GAPS but is ALREADY caught" \
             "gap closed — drop it from the list, or it becomes a permanent excuse"
        errors=$((errors + 1))
      else
        if [ -s "$WORK/$slug.reused" ]; then
          pass "$slug — reused kill (rc $rc)"
          reused=$((reused + 1))
        else
          pass "$slug — the suite dies (rc $rc)"
        fi
        caught=$((caught + 1))
      fi ;;
  esac
done

if [ -n "$PROOF_DIR" ] && [ "$errors" -eq 0 ] && [ "$gaps" -eq 0 ]; then
  proof_origin="$(git -C "$ROOT" rev-parse HEAD)-${WORK##*/}"
  if ! publish_mutation_receipts "$proof_origin" "$WITNESS_SLUG"; then
    echo "  warn  a mutation witness could not be retained"
  fi
fi
printf '== mutant suites reused: %d of %d ==\n' "$reused" "${#CATALOG[@]}"

# Rewritten as a union (write_killer_map): this run's line for every slug of CATALOG, the line the
# map already had for every other. A map that cannot be written is said and costs the next run its
# speed, never this run's verdict.
if write_killer_map "$WORK"; then
  echo "== killer map: $(grep -c . "$KILLERS_FILE" || true) mutant(s) recorded in ${KILLERS_FILE#"$ROOT"/} =="
else
  printf '  warn  the killer map could not be written to %s — the next catalogue runs in the usual order\n' "$KILLERS_FILE" >&2
fi

echo
# `cmd_health` in bin/sdd greps this exact line. The two sides are one contract across two files:
# change the wording here and the health check goes blind, which is why it fails on a missing
# line instead of passing in silence.
printf 'score: %d caught, %d known gap(s), of %d\n' "$caught" "$gaps" "${#CATALOG[@]}"
if [ "$errors" -eq 0 ]; then exit 0; fi
printf '%d problem(s) in the catalogue\n' "$errors" >&2
exit 1
