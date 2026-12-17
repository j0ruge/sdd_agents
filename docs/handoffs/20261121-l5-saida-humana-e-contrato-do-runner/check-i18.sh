#!/usr/bin/env bash

resolution_root="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)" || exit 1
readonly RESOLUTION_TODO_SENSOR="$resolution_root/tests/check-todo.sh"

resolution_pairs() {
  bash "$RESOLUTION_TODO_SENSOR" --resolved "$1" | cut -f2-
}

resolved_hash_for_title() {
  TITLE="$1" awk -F '\t' '$2 == ENVIRON["TITLE"] { print $1 }' "$2"
}

open_resolution_title_count() {
  TITLE="$1" awk '
    /^[[:space:]]*<!-- sdd:open -->[[:space:]]*$/ { open=1; next }
    /^[[:space:]]*<!-- sdd:decided -->[[:space:]]*$/ { open=0; next }
    open && index($0, "- [ ] **" ENVIRON["TITLE"] "**") == 1 { count++ }
    END { print count + 0 }
  ' "$2"
}

verify_resolution_pairs() {
  local expected="$1" current_todo="$2" current_pairs="$3" archived_pairs="$4"
  local hash title open_count measured
  while IFS=$'\t' read -r hash title; do
    open_count="$(open_resolution_title_count "$title" "$current_todo")" || return 1
    case "$open_count" in
      1) measured="$(resolved_hash_for_title "$title" "$current_pairs")" || return 1 ;;
      0)
        if [ -z "$archived_pairs" ]; then
          printf 'Missing open item before its integration: %s\n' "$title" >&2
          return 1
        fi
        measured="$(resolved_hash_for_title "$title" "$archived_pairs")" || return 1
        ;;
      *) printf 'Duplicate open item: %s\n' "$title" >&2; return 1 ;;
    esac
    if [ "$measured" != "$hash" ]; then
      printf 'Expected resolution %s for %s\n' "$hash" "$title" >&2
      return 1
    fi
  done < "$expected"
}

check_i18() (
  set -euo pipefail
  local stamp=a033008c26edf305d02075c09447fea0f1ff63c2
  local reviewed=1591328ec9e1558c413838e1f8540a2d7518a6cd
  local integrated=8a56249f16143c1446e13751af36708ce7e5b064
  local scratch archived='' count
  scratch="$(mktemp -d -t sdd-l5-i18-XXXXXX)"
  trap 'rm -rf -- "$scratch"' EXIT

  git show "$stamp^:TODO.md" > "$scratch/before.md"
  git show "$stamp:TODO.md" > "$scratch/after.md"
  git show "$reviewed:TODO.md" > "$scratch/reviewed.md"
  resolution_pairs "$scratch/before.md" | LC_ALL=C sort > "$scratch/before.tsv"
  resolution_pairs "$scratch/after.md" | LC_ALL=C sort > "$scratch/after.tsv"
  LC_ALL=C comm -13 "$scratch/before.tsv" "$scratch/after.tsv" > "$scratch/expected.tsv"
  count="$(wc -l < "$scratch/expected.tsv")"
  if [ "$count" -ne 17 ] ||
     [ "$(cut -f2 "$scratch/expected.tsv" | LC_ALL=C sort -u | wc -l)" -ne 17 ]; then
    printf 'I18 requires 17 unique titles from %s\n' "$stamp" >&2
    return 1
  fi

  resolution_pairs "$scratch/reviewed.md" > "$scratch/reviewed.tsv"
  verify_resolution_pairs "$scratch/expected.tsv" "$scratch/reviewed.md" "$scratch/reviewed.tsv" ''
  resolution_pairs TODO.md > "$scratch/current.tsv"
  if git merge-base --is-ancestor "$integrated" HEAD; then
    git show "$integrated:TODO.md" > "$scratch/merged.md"
    resolution_pairs "$scratch/merged.md" > "$scratch/merged.tsv"
    archived="$scratch/merged.tsv"
  fi
  verify_resolution_pairs "$scratch/expected.tsv" TODO.md "$scratch/current.tsv" "$archived"
  printf '%d\n' "$count"
)

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  check_i18
fi
