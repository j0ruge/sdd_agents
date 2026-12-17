#!/usr/bin/env bash
set -euo pipefail

script_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# The historic I18 check and this close use the same nominal comparison.
# shellcheck disable=SC1091
source "$script_dir/../20261121-l5-saida-humana-e-contrato-do-runner/check-i18.sh"

increment_commit() {
  local id="$1" checkpoint="$2" hash
  hash="$(awk -F '\174' -v id="$id" '
    $2 == " " id " " && $5 == " done " {
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", $6)
      print $6
    }
  ' "$checkpoint")" || return 1
  [[ "$hash" =~ ^[0-9a-f]{7,64}$ ]] || return 1
  git rev-parse --verify "$hash^{commit}" >/dev/null || return 1
  git merge-base --is-ancestor "$hash" HEAD || return 1
  printf '%s\n' "$hash"
}

resolution_merge() {
  local stamp="$1" base="$2" candidates merge first_parent
  candidates="$(git rev-list --first-parent --merges "$base" "^$stamp")" || return 1
  while IFS= read -r merge; do
    [ -n "$merge" ] || continue
    first_parent="$(git rev-parse "$merge^1")" || return 1
    if git merge-base --is-ancestor "$stamp" "$merge" &&
       ! git merge-base --is-ancestor "$stamp" "$first_parent"; then
      git merge-base --is-ancestor "$merge" HEAD || return 1
      printf '%s\n' "$merge"
      return 0
    fi
  done <<< "$candidates"
  return 1
}

archived_resolution_pairs() {
  local stamp="$1" base="$2" expected="$3" archive="$4" merge
  merge="$(resolution_merge "$stamp" "$base")" || return 1
  git show "$merge:TODO.md" > "$archive.md" || return 1
  resolution_pairs "$archive.md" > "$archive.tsv" || return 1
  verify_resolution_pairs "$expected" "$archive.md" "$archive.tsv" ''
}

archived_l7b_resolution_pairs() {
  local stamp="$1" expected="$2" archive="$3" base
  for base in 'main@{upstream}' refs/remotes/origin/main refs/heads/main; do
    if git rev-parse -q --verify "$base^{commit}" >/dev/null &&
       archived_resolution_pairs "$stamp" "$base" "$expected" "$archive"; then
      return 0
    fi
  done
  return 1
}

expected_l7b_titles() {
  cat <<'TITLES'
I1	O probe do processo deixado pelo TEST_CMD falha de forma intermitente
I2	O fixture de fast-forward do close esconde falhas na criação do remoto
I3	Dois leitores de "o que mudou" listam com detecção de rename, e um `git mv` esconde o caminho que saiu
I4	Duas alocações concorrentes de ADR reservam o mesmo número em worktrees distintos
I5	O Check I18 do L5 conta resoluções de fora da missão
TITLES
}

check_l7b_resolutions() {
  local checkpoint="$script_dir/checkpoint.md" id title hash stamp archive='' missing=0
  scratch="$(mktemp -d -t sdd-l7b-resolutions-XXXXXX)"
  trap 'rm -rf -- "$scratch"' EXIT
  # Keep the temporary visible to the EXIT trap after this function returns.
  resolution_pairs TODO.md > "$scratch/current.tsv"
  while IFS=$'\t' read -r id title; do
    hash="$(increment_commit "$id" "$checkpoint")" || {
      printf 'Missing verified commit for %s\n' "$id" >&2
      return 1
    }
    printf '%s\t%s\n' "$hash" "$title"
    if [ "$(open_resolution_title_count "$title" TODO.md)" -eq 0 ]; then missing=1; fi
  done < <(expected_l7b_titles) > "$scratch/expected.tsv"

  if [ "$missing" -ne 0 ]; then
    stamp="$(increment_commit I6 "$checkpoint")" || return 1
    archived_l7b_resolution_pairs "$stamp" "$scratch/expected.tsv" "$scratch/archived" || {
      printf 'The L7b resolution commit has no verified integration in the current history\n' >&2
      return 1
    }
    archive="$scratch/archived.tsv"
  fi
  verify_resolution_pairs "$scratch/expected.tsv" TODO.md "$scratch/current.tsv" "$archive"
  wc -l < "$scratch/expected.tsv"
}

fixture_todo() {
  printf '## Open\n<!-- sdd:open -->\n\n'
  if [ "$1" != missing ]; then
    printf -- '- [ ] **Rename fixture** — test body\n'
    if [ -n "$1" ]; then printf '  RESOLVED by %s\n' "$1"; fi
  fi
  printf '\n## Decided\n<!-- sdd:decided -->\n'
}

closure_fixture() (
  local dir="$1" recorded="$2" result="$3" expected current stamp integrated earlier
  git init -q -b main "$dir" && cd -- "$dir" || return 1
  git config user.name fixture && git config user.email fixture@example.com &&
    git config commit.gpgsign false || return 1
  expected="$dir/.git/expected.tsv"
  current="$dir/.git/current.tsv"
  printf '0123456\tRename fixture\n' > "$expected"
  fixture_todo missing > TODO.md
  git add TODO.md && git commit -qm 'seed resolution fixture' &&
    git checkout -qb feature || return 1

  fixture_todo "$recorded" > TODO.md
  git add TODO.md && git commit -qm 'mark resolution fixture' || return 1
  stamp="$(git rev-parse HEAD)" || return 1
  if resolution_merge "$stamp" refs/heads/main >/dev/null 2>&1; then return 1; fi
  if [ "$result" = pass ]; then
    resolution_pairs TODO.md > "$current" && verify_resolution_pairs "$expected" TODO.md "$current" '' || return 1
    local wrong
    for wrong in '' deadbeef missing; do
      fixture_todo "$wrong" > TODO.md
      resolution_pairs TODO.md > "$current" || return 1
      if verify_resolution_pairs "$expected" TODO.md "$current" '' 2>/dev/null; then return 1; fi
    done
    fixture_todo "$recorded" > TODO.md
  fi

  git checkout -q main && git merge --no-ff -qm 'integrate resolution fixture' feature || return 1
  integrated="$(git rev-parse HEAD)" && earlier="$(git rev-parse HEAD^1)" || return 1
  git checkout -q --detach HEAD &&
    git config remote.integration.url "$dir" &&
    git config remote.integration.fetch '+refs/heads/*:refs/remotes/integration/*' &&
    git config branch.main.remote integration &&
    git config branch.main.merge refs/heads/project &&
    git update-ref refs/remotes/integration/project "$integrated" &&
    git update-ref refs/heads/main "$earlier" || return 1
  fixture_todo missing > TODO.md
  if archived_l7b_resolution_pairs "$stamp" "$expected" "$dir/.git/archived" 2>/dev/null; then
    [ "$result" = pass ] && resolution_pairs TODO.md > "$current" &&
      verify_resolution_pairs "$expected" TODO.md "$current" "$dir/.git/archived.tsv"
  else
    [ "$result" = fail ]
  fi
)

closure_selftest() (
  # The native adapter exports Git routing for the real checkout.
  # shellcheck disable=SC1091
  source "$(dirname -- "$RESOLUTION_TODO_SENSOR")/isolate-git.sh"
  local fixture
  fixture="$(mktemp -d -t sdd-l7b-resolution-test-XXXXXX)"
  trap 'rm -rf -- "$fixture"' EXIT
  closure_fixture "$fixture/valid" 0123456 pass &&
    closure_fixture "$fixture/wrong" deadbeef fail &&
    closure_fixture "$fixture/unmarked" '' fail
)

closure_git_routing_selftest() (
  # Build a separate repository that must retain its HEAD, config and refs.
  # shellcheck disable=SC1091
  source "$(dirname -- "$RESOLUTION_TODO_SENSOR")/isolate-git.sh"
  local fixture bait before_sha
  fixture="$(mktemp -d -t sdd-l7b-git-routing-XXXXXX)"
  trap 'rm -rf -- "$fixture"' EXIT
  bait="$fixture/bait"
  git init -q -b main "$bait"
  printf 'original index entry\n' > "$bait/tracked.txt"
  git -C "$bait" add -- tracked.txt
  git -C "$bait" -c user.name=fixture -c user.email=fixture@example.com \
    -c commit.gpgsign=false commit -qm 'seed routing fixture'
  before_sha="$(git -C "$bait" rev-parse HEAD)"
  git -C "$bait" for-each-ref > "$fixture/before.refs"
  cp "$bait/.git/config" "$fixture/before.config"
  cp "$bait/.git/index" "$fixture/before.index"

  GIT_DIR="$bait/.git" GIT_COMMON_DIR="$bait/.git" GIT_WORK_TREE="$bait" \
    GIT_INDEX_FILE="$bait/.git/index" closure_selftest

  test "$(git -C "$bait" rev-parse HEAD)" = "$before_sha"
  git -C "$bait" for-each-ref > "$fixture/after.refs"
  cmp -s "$fixture/before.refs" "$fixture/after.refs"
  cmp -s "$fixture/before.config" "$bait/.git/config"
  cmp -s "$fixture/before.index" "$bait/.git/index"
  test -z "$(GIT_OPTIONAL_LOCKS=0 git -C "$bait" status --porcelain)"
  printf '  ok    resolution selftest isolates inherited Git routing\n'
)

case "${1:-}" in
  '') ( check_l7b_resolutions ) ;;
  --selftest) closure_selftest ;;
  --selftest-git-routing) closure_git_routing_selftest ;;
  *) exit 2 ;;
esac
