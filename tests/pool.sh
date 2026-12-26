#!/usr/bin/env bash
# How many sensors run at the same time, and the one ceiling every caller on the machine shares.
# Sourced by tests/run-all.sh (the steps of the suite) and tests/check-checkpoint.sh (the Checks of
# --red and --green); run by nobody. Both were one at a time, and both run in the same session: two
# ceilings of six would be twelve.
#
# SDD_TEST_JOBS=<1..99>  how many at once, whatever the machine; 1 is the serial run. Everything the
#                        pool starts gets 1, so a suite nested in a sensor stays serial.
# SDD_TEST_SLOTS=<dir>   where the slots live. Sensors that probe the pool name one of their own.
#
# A slot is an flock on a file, held by the process that owns the sensor, so the kernel frees it
# however that process ends. The default directory is in /tmp and not under TMPDIR: two sessions with
# a TMPDIR of their own still share it. DECLARED LIMIT: a caller INSIDE a slot that asks for more
# than 1 over the same directory can wait for itself; the step deadline is what ends it.

# pool_init — publishes POOL_JOBS and POOL_SLOTS, and empties POOL_PIDS. rc 2 when SDD_TEST_JOBS is
# not a number it takes.
# Unasked, it is a third of the cores, six at most: six is what the suite was measured at with no
# false red. One at a time, said on stderr, when memory or disk is short, or cannot be read. The
# floors: one sensor was seen at 156 MB (2026-12-23), and 1 GiB for each of six leaves room for the
# ones nobody measured; the disk floor keeps the fixtures from being what fills it.
pool_init() {
  local cores mem disk short=''
  POOL_PIDS=()
  POOL_JOBS=1; POOL_SLOTS="${SDD_TEST_SLOTS:-/tmp/.sdd-test-slots-$(id -u)}"
  # A mutant runs inside the catalogue's own pool of jobs.
  [ -z "${SDD_MUTANT:-}" ] || return 0
  case "${SDD_TEST_JOBS:-}" in
    1) return 0 ;;
    [2-9]|[1-9][0-9]) POOL_JOBS="$SDD_TEST_JOBS" ;;
    '')
      cores="$(nproc 2>/dev/null)" || cores=''
      mem="$(LC_ALL=C free -m 2>/dev/null | awk '/^Mem:/ { print $7 }')" || mem=''
      disk="$(df -BM --output=avail "${TMPDIR:-/tmp}" 2>/dev/null | awk 'NR == 2 { print $1 + 0 }')" || disk=''
      [[ "$cores" =~ ^[0-9]+$ ]] || cores=1
      POOL_JOBS=$((cores / 3))
      if [ "$POOL_JOBS" -gt 6 ]; then POOL_JOBS=6; fi
      if [ "$POOL_JOBS" -lt 2 ]; then POOL_JOBS=1; return 0; fi
      if [[ ! "$mem" =~ ^[0-9]+$ ]] || [ "$mem" -lt 6144 ]; then short="${mem:-unknown} MiB of memory available, 6144 wanted"
      elif [[ ! "$disk" =~ ^[0-9]+$ ]] || [ "$disk" -lt 5120 ]; then short="${disk:-unknown} MiB of disk free, 5120 wanted"
      fi ;;
    *) printf 'SDD_TEST_JOBS=%s: want a number from 1 to 99\n' "$SDD_TEST_JOBS" >&2; return 2 ;;
  esac
  if [ -z "$short" ]; then
    # /tmp is shared: a directory of another user, or a link to anywhere, is not where the slots go.
    if ! command -v flock >/dev/null 2>&1; then short='flock is not installed'
    else
      mkdir -m 700 -- "$POOL_SLOTS" 2>/dev/null || true
      # Written to and not only looked at: a sandbox shows the directory and refuses the file, and a
      # caller waiting for a slot it can never open would wait for ever.
      if [ ! -d "$POOL_SLOTS" ] || [ -L "$POOL_SLOTS" ] || [ ! -O "$POOL_SLOTS" ] ||
         ! ( : >> "$POOL_SLOTS/slot.1" ) 2>/dev/null; then
        short="$POOL_SLOTS is not a directory this user can write to"
      fi
    fi
  fi
  [ -n "$short" ] || return 0
  POOL_JOBS=1
  printf '  (tests run one at a time: %s)\n' "$short" >&2
}

# pool_take [command…] — waits for a free slot and publishes its descriptor in POOL_FD, running the
# command between one try and the next. The caller starts the sensor in a subshell, which inherits the
# slot, records it in POOL_PIDS and closes its own copy; the subshell closes it again for the sensor
# itself: a daemon a sensor leaves behind must not keep the slot. A directory that vanished is made
# again (the ones already running are then not counted, and end). One that cannot be ends the program.
pool_take() {
  local i
  while :; do
    for ((i = 1; i <= POOL_JOBS; i++)); do
      if ! { exec {POOL_FD}>> "$POOL_SLOTS/slot.$i"; } 2>/dev/null; then
        ! mkdir -m 700 -- "$POOL_SLOTS" 2>/dev/null || continue 2
        printf '  ✗ no slot can be opened in %s — stopped\n' "$POOL_SLOTS" >&2
        pool_stop
        exit 1
      fi
      if flock -n "$POOL_FD"; then return 0; fi
      exec {POOL_FD}>&-
    done
    "$@"
    sleep 0.1
  done
}

# pool_child — what the subshell of a sensor does first. Start it as `( … ) &` and never as a simple
# command with `&`, which bash starts with SIGINT ignored (issue #157) and every sensor below inherits:
# a Ctrl-C would stop the caller and leave them running. The two callers' probes read the mask. The
# niceness leaves the machine to whoever is using it.
pool_child() {
  renice -n "$(($(nice) + 10))" -p "$BASHPID" >/dev/null 2>&1 || true
  export SDD_TEST_JOBS=1
}

pool_tree() { # pool_tree <pid> — it and every descendant, the deepest first
  local child
  for child in $(pgrep -P "$1" 2>/dev/null); do pool_tree "$child"; done
  printf '%s\n' "$1"
}

# pool_stop — ends the subshells in POOL_PIDS and everything below them, by pid: they share the group
# of whoever called this program. Two seconds to leave, then SIGKILL. Only what is still a child of this
# shell: the number of a step that ended may belong to somebody else's program by now.
pool_stop() {
  local pid _ shell=$BASHPID children
  local -a all=()
  children=" $(pgrep -P "$shell" | tr '\n' ' ')"
  for pid in ${POOL_PIDS[@]+"${POOL_PIDS[@]}"}; do
    [[ "$children" == *" $pid "* ]] || continue
    mapfile -t -O "${#all[@]}" all < <(pool_tree "$pid")
  done
  [ "${#all[@]}" -gt 0 ] || return 0
  kill -TERM "${all[@]}" 2>/dev/null || true
  for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 "${all[@]}" 2>/dev/null || return 0; sleep 0.2; done
  kill -KILL "${all[@]}" 2>/dev/null || true
}

# pool_kept <root> — private directory for this checkout's suite output.
pool_kept() {
  local base="/tmp/.sdd-suite-$EUID" root key kept
  root="$(CDPATH='' cd -- "$1" && pwd -P)" || return 1
  key="$(printf '%s' "$root" | sha256sum)" || return 1
  mkdir -m 700 -- "$base" 2>/dev/null || true
  [ -d "$base" ] && [ ! -L "$base" ] && [ -O "$base" ] && [ -w "$base" ] &&
    [ "$(stat -c %a -- "$base")" = 700 ] || return 1
  kept="$base/${key%% *}"
  [ ! -L "$kept" ] || return 1
  if [ -e "$kept" ]; then
    [ -d "$kept" ] && [ -O "$kept" ] && [ -w "$kept" ] &&
      [ "$(stat -c %a -- "$kept")" = 700 ] || return 1
  fi
  printf '%s\n' "$kept"
}

# Every suite writes into its own directory. The current pointer is replaced in one operation,
# so a suite that finishes late cannot publish its output as the one from a newer run.
pool_kept_run() {
  local name
  [ -f "$1/current" ] && [ ! -L "$1/current" ] &&
    IFS= read -r name < "$1/current" &&
    [[ "$name" =~ ^run\.[a-zA-Z0-9]{6}$ ]] &&
    [ -d "$1/$name" ] && [ ! -L "$1/$name" ] || return 1
  printf '%s/%s\n' "$1" "$name"
}

# A Git error leaves no proof of a clean commit.
pool_clean_commit() {
  local dirt
  dirt="$(GIT_OPTIONAL_LOCKS=0 git -C "$1" status --porcelain --untracked-files=all --ignore-submodules=none 2>/dev/null)" &&
    [ -z "$dirt" ] && git -C "$1" rev-parse --verify --quiet HEAD
}
