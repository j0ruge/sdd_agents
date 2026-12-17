#!/usr/bin/env bash
set -euo pipefail
unset GIT_DIR GIT_WORK_TREE GIT_REFLOG_ACTION
cd -- "$1"
mode="$2"
case "$mode" in reused|control-producer|control-reviewer) ;; *) exit 2 ;; esac
out="$PWD/.sdd/logs/20261206-piloto-i3"
mkdir -p "$out"
mission=20261206-piloto-i3
dir="docs/handoffs/$mission"
head="$(git rev-parse HEAD)"
context="$(bin/sdd _review-suite-context claude)"
if [ -n "${3:-}" ] && [ "$context" != "$3" ]; then
  printf 'Context changed before the pilot: expected %s; found %s\n' "$3" "$context" >&2
  exit 91
fi
clock_ns() { python3 -c 'import time; print(time.monotonic_ns())'; }
round_start="$(clock_ns)"
printf 'mode=%s checkout=%s start_head=%s context=%s\n' "$mode" "$PWD" "$head" "$context"
review_suite=()
if [ "$mode" != control-reviewer ]; then
  started="$(clock_ns)"
  rc=0
  bin/sdd-worker review-suite "$dir" "$head" > "$out/$mode.offer" 2> "$out/$mode.producer" || rc=$?
  printf 'producer_rc=%s duration_ms=%s end_head=%s\n' "$rc" "$((($(clock_ns)-started)/1000000))" "$(git rev-parse HEAD)"
  cat "$out/$mode.producer"
  [ "$rc" = 0 ] || exit "$rc"
  offer="$(sed '/^<!-- /d' "$out/$mode.offer")"
  [ -n "$offer" ] || exit 90
  eval "$offer"
  printf 'producer_log=%s producer_head=%s producer_context=%s\n' "${review_suite[4]}" "${review_suite[2]}" "${review_suite[5]}"
fi
if [ "$mode" != control-producer ]; then
  started="$(clock_ns)"
  check_rc=0
  tests/check-checkpoint.sh --green "$dir/checkpoint.md" --review "$mission" > "$out/$mode.checks" 2>&1 || check_rc=$?
  printf 'check_rc=%s duration_ms=%s\n' "$check_rc" "$((($(clock_ns)-started)/1000000))"
  cat "$out/$mode.checks"
  [ "$check_rc" = 0 ] || exit "$check_rc"
  started="$(clock_ns)"
  suite_rc=0
  if [ "$mode" = reused ]; then
    bin/sdd _review-suite-use "$mission" "${review_suite[@]}" > "$out/$mode.reviewer" || suite_rc=$?
  else
    tests/run-all.sh </dev/null > "$out/$mode.reviewer" 2>&1 || suite_rc=$?
  fi
  printf 'suite_rc=%s duration_ms=%s end_head=%s\n' "$suite_rc" "$((($(clock_ns)-started)/1000000))" "$(git rev-parse HEAD)"
  [ "$suite_rc" = 0 ] || exit "$suite_rc"
  grep -Fc 'suite green' "$out/$mode.reviewer"
fi
end_context="$(bin/sdd _review-suite-context claude)"
if [ -n "${3:-}" ] && [ "$context" != "$3" ]; then
  printf 'Context changed before the pilot: expected %s; found %s\n' "$3" "$context" >&2
  exit 91
fi
printf 'elapsed_ms=%s end_context=%s end_head=%s\n' "$((($(clock_ns)-round_start)/1000000))" "$end_context" "$(git rev-parse HEAD)"
[ "$context" = "$end_context" ] && [ "$head" = "$(git rev-parse HEAD)" ]
