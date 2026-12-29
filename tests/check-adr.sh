#!/usr/bin/env bash
# Sensor for ADR traceability — `sdd adr new` allocates the id, `sdd adr check` reads the link.
#
# What it measures. The kit gained two verbs on 2026-09-17 because nothing anywhere allocated an
# ADR number: a note declared "ADR 0030" in prose on 2026-08-25 and the real `docs/adr/0030-…` of
# the pilot target was accepted for a different decision the next day. This file asserts that the
# allocator never hands the same number out twice and never overwrites a file, and that the check
# reads the link back in both directions instead of trusting the prose.
#
# Rules, each with a probe below:
#   R1  ADR_CHECK is admitted POSITIVELY — off|warn|block and nothing else, rc 2 on anything else
#   R2  ADR_DIR is a REPO-RELATIVE directory, decided as a PROPERTY and never as a list of refused
#       values: it is substituted into a hat's `writes:` glob, so `/` expands `$ADR_DIR/**` to
#       `/**`, and `../x` puts the glob — and the allocator — outside the repository entirely
#  R30  ...and the allocator honours the same refusal: nothing is written above REPO_ROOT, while a
#       nested relative directory, trailing slash and all, stays legal
#  R31  an ADR link points INSIDE ADR_DIR. A name is not a namespace, and an id is only unique
#       inside the namespace that allocates it
#  R32  a declaration that fails leaves NO half pair: the reservation is rolled back and the id
#       stays free, so a retry does not advance past it
#   R3  `sdd adr` with no verb prints the usage and exits 2 — never a silent no-op
#   R4  a legal mode names itself and counts what is on disk
#   R5  a mission with no `adr:` key, or an empty one, FAILS — absence is the defect in the scope
#       of the mission the kit is running right now, and information in every other scope
#   R6  `adr: none` passes: deciding nothing architectural is a decision, written down
#   R7  `adr: TBD` and the untouched template placeholder are the SAME state — information with no
#       `--phase`, a refusal with one. Read as two states, the mission that never touched the line
#       would pass the gate the written TBD fails
#   R8  a path is a path: the file name carries the id (NNNN-slug.md) and the file exists
#   R9  the ADR points BACK at the mission. One direction proves nothing — an `adr:` pointing at a
#       real file is satisfied by EVERY real file, which is exactly the vault note of 2026-08-25
#  R11  ADR_DIR holds one file per id, and every name reads as NNNN-slug.md
#  R12  the repo scope runs the FULL mission check on every mission that declares a path, and
#       COUNTS the ones that declare none — absence fails in the running mission and nowhere else,
#       or a check would be red on the day a repo installed the kit. The count is TWO numbers and
#       not one: `adr: none` is a decision the PLAN gate accepts, absent/empty/TBD is what
#       ADR_CHECK=block refuses, and the undecided number reaching zero is the signal that step 3
#       of README.md's adoption path is done
#  R13  a SpecKit spec that declares an ADR gets the same two-way check, back-link included — in
#       EITHER dialect, because adr_declare picks the dialect from what is on disk and a reader
#       that knew only the prose half counted a file it had just written as undeclared
#  R14  a bare `ADR NNNN` with no file is a FAILURE inside SPEC_DIR and a COUNT in a handoff
#  R15  SPEC_DIR empty scans NOTHING — it never falls back to the repo root
#  R16  an unfilled `sdd adr new` stub is counted
#  R17  an empty ADR_DIR allocates 0001, and a gap is NEVER reused — a reused number would point
#       an already-written citation at a different decision, the same defect inverted
#  R18  `--dry-run` prints the path and creates nothing
#  R19  a slug is lower-case letters, digits and hyphens
#  R20  `--spec` writes BOTH sides, in whichever of the two layouts the file is in, and ADDS the
#       `adr:` key when the mission has none — frontmatter_write() leaves an absent key absent by
#       design, so without this half every mission planned before the key existed would get one
#       side of the link and no complaint
#  R21  `--spec` REFUSES a spec that already declares a path: choosing between two ADRs is a human
#       decision, and silently overwriting the link would be the kit making it
#  R22  the reservation refuses an existing path and keeps its bytes (O_EXCL)
#  R23  under `block` an undecided `adr:` stalls at PLAN — and the reason NAMES `sdd adr new`
#  R24  `adr: none` derives EXEC: deciding nothing architectural is a decision, written down
#  R25  EXEC asks the one thing PLAN cannot — DRIFT. An ADR on disk when the human approved the
#       plan and gone now stops the line
#  R28  `$ADR_DIR` is a placeholder the RUNNER expands — check-hat.sh asserts it is on the list of
#       legal names, which is a different claim from "hat_expand substitutes it"
#  R27  `warn` leaves exactly one `degraded` row of kind `adr-check` per run, written on the way
#       past the gate and BEFORE the session; `--dry-run` writes none, and `off` writes none
#  R26  off, warn and block are three states of ONE fixture, asserted differentially; and a bogus
#       ADR_CHECK refuses at the gate instead of quietly degrading to off
#  R10  both dialects are read by the same rule (`Spec:` here, `- **Spec**:` in the pilot target)
#  R29  `--phase` is scoped to `--mission` and is REFUSED without it — only adr_check_mission reads
#       it, so accepted and discarded it printed a whole-repo report that read as an answer about
#       a phase
#  R35  `**Spec:** <path>` — the bold closing AFTER the colon — is the same key as `**Spec**:`
#  R36  a path in a code span is the path it carries, not a value that opens with a backtick
#  R37  a value that is not a path (no `/`, or nothing after the colon) says "not a path", and
#       never "points somewhere else" nor "has no 'Spec:' line" — the sentence names the defect
#       the reader can act on (issue #50)
#  R38  a declaration whose `chmod --reference` fails SAYS so, naming the file, in both rewrite
#       sites — the declaration still lands, and the spec no longer goes 0600 in silence (#199);
#       and one whose chmod WORKS says nothing and keeps the mode, or "warn always" passes
#
# Declared limits (D15 of CLAUDE.md — debt written is a limit, debt kept quiet is the fail-open):
#   - The pilot target keeps a LOCAL namespace at `specs/023/adr/001-…`, outside ADR_DIR. This
#     sensor does not see it and `sdd adr check` does not either. Unifying or declaring it is that
#     repo's decision, not the kit's.
#   - `docs/superpowers/{specs,plans}` of this repo are not laid out as `<SPEC_DIR>/*/spec.md`, so
#     the spec scan never reaches them. Recorded in KAIZEN_LOG.md.
#   - adr_mode also refuses an EMPTY ADR_DIR, and that arm has no probe. The world it guards could
#     not be built from the config: `load_config` defaults with `: "${ADR_DIR:=docs/adr}"`, and the
#     colon form fires on the empty value too, so a repo cannot reach the runner with ADR_DIR
#     unset. It stays because it decides WHICH failure a direct caller gets, and because the
#     spelling of that default is not this file's to change — `sdd health` extracts the key list
#     from exactly that regex. Which world went unbuilt is named here rather than claimed absent:
#     CLAUDE.md pays for the difference with a regression.
#   - There is NO `--check <file>` mode, and the absence is deliberate rather than owed. The
#     canonical selftest exists for sensors the mutation catalogue cannot reach: check-lang.sh and
#     check-pipefail.sh cannot scan themselves, and check-todo.sh, check-checkpoint.sh,
#     check-templates.sh and check-hat.sh measure MARKDOWN, so no sabotage of bin/sdd could make
#     them die. This one is the other case — it has no parser of its own; every assertion drives
#     `bin/sdd` as a subprocess, so the catalogue reaches it through the `mut_ADR_*` entries. What
#     a selftest would have bought is bought below by a PROBE FLOOR and a NEGATIVE CONTROL: the
#     assertion primitive is run against a world of known answer and required to say so, which is
#     what caught check-templates.sh certifying a zero-byte template with "23 assertion(s)".
#
# The adversarial sabotage pass (CLAUDE.md: a selftest green proves the rules that have probes).
# Every rule here was degraded to a looser version and the file required to go red:
#   R1 → accepting any non-empty ADR_CHECK: red (probe 1).
#   R1 → `case` written as `*) : ;;` with the refusal removed: red (probe 1).
#   R2 → dropping the ADR_DIR arm of adr_mode: red (probe 2).
#   R2 → widening the arm to `''|.` so it no longer names the root: red (probe 2).
#   R3 → `*) : ;;` on the verb: red (probe 3), and the rc is what catches it, not the text.
#   R4 → printing the mode without reading ADR_DIR: red (probe 4), which is also what keeps
#        `sdd health` check 7 (`var-never-read ADR_DIR`) honest in the same commit as the key.
#   R5 → the absent-key arm returning 0: red.
#   R7 → `TBD` falling into the `none` arm: red. → the `--phase` arm never firing: red.
#   R12 → the two counters merged back into one: red, on BOTH lines of the pair.
#   R13 → adr_spec_link reading only the prose dialect: red on the frontmatter pair, and the
#        failing half is what catches it — the info count alone also drops when the reader skips
#        the file for an unrelated reason.
#   R29 → the guard replaced by `:`: red, and it is the SENTENCE that catches it, not the rc —
#        rc 1 is also what a real violation returns.
#   R30 → adr_dir_ok accepting any non-empty component: red on BOTH halves — the refusal and the
#        "nothing written above REPO_ROOT" pair, because a guard that refuses and still writes
#        satisfies the rc alone.
#   R31 → the ADR_DIR comparison replaced by `false`: red, and the differential neighbour is what
#        keeps it from passing on a reader that refuses every link it is given.
#   R32 → the rollback replaced by `:`: red — three terms (rc, the unchanged listing, and the
#        message naming the freed id), because a rollback that deleted the wrong file satisfies two.
#   R8 → the name pattern test replaced by `false`: red. → the `-f` test replaced by `false`: red.
#   R9 → the back-link comparison replaced by `false`: red. → the missing-`Spec:` arm never
#        firing: red. Both are also catalogue entries (mut_ADR_backlink_blind,
#        mut_ADR_number_mismatch_blind), which is what proves them from outside this file.
#  R10 → narrowing ADR_LINK_PRE to the bold dialect alone: red.
#  R35 → ADR_LINK_POST back to one optional `**` before the colon: red (mut_ADR_link_bold_colon_blind).
#  R36 → the backtick strip in adr_link replaced by `:`: red (mut_ADR_link_backtick_kept).
#  R37 → the `*/*` arm widened to `*`: red on BOTH probes, the bare word and the empty value
#        (mut_ADR_link_not_path_generic). → `&& [ "$ADR_LINK_NO" -eq 0 ]` dropped, so an empty
#        value reads as a missing line: red, and it is the absence of "has no 'Spec:' line" in the
#        empty-value probe that catches it, not the rc — both arms return 1.
#  R38 → each `|| warn` of adr_declare back to `|| true`: red, each on its own probe
#        (mut_ADR_declare_chmod_silent_frontmatter, mut_ADR_declare_chmod_silent_speckit). → the
#        warning fired on every declaration: red on the "works" probe of that site's layout, and
#        ONLY there (mut_ADR_declare_chmod_warns_always_frontmatter, ..._speckit). → the prefix
#        swapped for frontmatter_write's: red on the two shim probes. → the chmod dropped: red on
#        all four.
#  R11 → the duplicate-id arm replaced by `false`: red. → the name arm replaced by `false`: red.
#  R12 → the whole mission branch replaced by `:`: red — and it SURVIVED the first sweep, because
#        no probe drove a mission with a declared path through the repo scope. The probe that
#        closes it is the one naming 20260101-decl.
#  R13 → the spec's adr_check_link call replaced by `:`: red. → the no-ADR-line counter: red.
#  R14 → the handoff counter replaced by `:`: red. → `ADR [0-9]{4}` → `ADR NEVER` inside
#        adr_check_repo: red (also mut_ADR_bare_number_blind).
#  R15 → `[ -n "$SPEC_DIR" ]` replaced by `true`: red — and it SURVIVED the first sweep too, for a
#        reason worth writing down: the fixture kept its spec at `specs/001-thing/spec.md`, one
#        level below what the fallback `find "$root/" -mindepth 2 -maxdepth 2` reaches, so the
#        probe was asserting the shape of the fixture and not the presence of the guard. It plants
#        the spec at `thing/spec.md` now.
#  R16 → the stub counter replaced by `:`: red.
#  R17 → `max` taking every id instead of the largest: red. → the allocator always returning 1: red.
#  R18 → the `--dry-run` arm never firing: red.
#  R19 → the slug pattern widened to `.`: red.
#  R20 → `frontmatter_has` replaced by `true`, so the absent key is never inserted: red.
#        → adr_declare() returning early, so the SpecKit line is never written: red.
#  R21 → the already-declares arm never firing: red.
#  R22 → `( set -C; … )` replaced by a plain `>`: red (also mut_ADR_alloc_no_excl).
#  R23 → `adr_gate_verdict plan` replaced by `:`: red (also mut_PLAN_adr_check_ignored).
#        → `TBD|<*` moved off the arm so TBD lands in `none`: red (mut_PLAN_adr_tbd_accepted).
#        → GATE_WHY carrying no reason: red. → `$phase` not passed down: red.
#  R25 → `adr_gate_verdict exec` replaced by `:`: red (also mut_EXEC_adr_drift_blind).
#  R26 → warn behaving like block: red. → block behaving like warn: red. → a bogus mode degrading
#        to satisfied: red.
#  R27 → `autonomy_degraded_row "adr-check"` replaced by `:`: red (also mut_RUN_adr_warn_silent).
#        → `[ "$mode" != off ] || return 0` removed, so `off` arms the marker: red. That early
#        return had NO probe when it was written, and the gap was declared here until this
#        differential closed it — which is the discipline, not an accident.
#
#  R28 → the `$ADR_DIR` substitution removed from hat_expand: red. It was NOT red before this
#        probe — check-hat.sh and check-preflight.sh both stayed green, because the only hat that
#        declares `$ADR_DIR` is the planner and PLAN never runs through run_phase. That is why
#        sdd-docs now declares it too: DOCS does, so the hat guard can see it.
#
# ⚠️ THREE rules in cmd_run survive every sabotage, and the honest thing is to name the world that
# could not be built rather than to claim it does not exist — CLAUDE.md paid for that difference
# with a regression (a DRY_RUN guard deleted as "unbreakable", restored in the review of the same
# PR). All three were MEASURED, not assumed, and all three decide WHICH failure a future defect
# produces, which is the D15 category that keeps a rule with its absence declared:
#
#   the one-shot `[ "$adr_degraded_logged" = 0 ]`. Removing it still writes exactly ONE row here,
#     because the EXEC pre-check is entered at most once per run in every world this fixture can
#     reach: under warn the row goes out, and the lap then either escalates on the spot or moves
#     on to QA. The world where it repeats is real — QA or REVIEW writes an F<n>/R<n> increment
#     and current_phase hands EXEC back — and it needs real sessions, which no probe here may
#     spend. That is the world I could not build. (Its sibling, degraded_logged for
#     review-to-draft, HAS a witness in check-autonomy.sh because REVIEW→PR→REVIEW re-enters.)
#   the `[ "$DRY_RUN" != "1" ]` guard. Measured: `sdd run --dry-run` over this same fixture never
#     reaches the site at all — 0 mentions of ADR_CHECK=warn in its output, 0 rows with the guard
#     and 0 without. It stays because the kit has already deleted one DRY_RUN guard on exactly
#     this reasoning and had to put it back.
#   `GATE_ADR_WARN_WHY=""` on entry. The marker is armed and read within ONE derivation of ONE
#     mission, so there is no second reader to inherit a stale value. It stays because a marker
#     that re-derives its contract instead of inheriting it is what CLAUDE.md demands of every new
#     one, and because the world where it matters is the same unreachable one as the one-shot: a
#     second EXEC lap whose mission became clean in between.
#   -- → the last line of adr_check_repo replaced by `return 0`: red — and it SURVIVED the first
#        sweep because cmd_adr read ADR_FAILS a second time. Two readers of one fact means either
#        one can be sabotaged while the other answers, and NEITHER is catchable; cmd_adr reads the
#        rc now, which is what makes that line load-bearing.
#   -- → adr_fail() no longer counting: red, and it has to be, or every rule above reports a
#        violation the command then exits 0 on.
#
# Usage: tests/check-adr.sh             (exit 0 = allocator and link check behave)
#        tests/check-adr.sh selftest    (the negative control alone; 90 = it did not go red)
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDD="$ROOT/bin/sdd"
PROBES=0
fails=0

# Anti-vacuity. A file whose probes stop being dispatched prints exactly what a clean kit prints;
# the floor is what refuses that, and it is checked at the very bottom, after everything ran.
#
# One unit of PROBES is one assertion OUTCOME, and nothing else touches the counter: pass() and
# fail() are the only writers. Two blocks below used to bump it by hand AND then call pass/fail,
# so two probes counted twice and the floor was pinned to a number two higher than the assertions
# it was standing for — an instrument off by exactly the amount nobody could see.
PROBE_FLOOR=85

pass() { PROBES=$((PROBES + 1)); printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { PROBES=$((PROBES + 1))
         printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }

# A fixture repo per probe, thrown away at exit. Its own SDD_STATE_DIR for the same reason
# check-gates.sh carries one: a standalone run does not inherit run-all.sh's export, and a fixture
# under $TMPDIR must never reach the real autonomy ledger.
BOX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-adr-XXXXXX")"
STATE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-adr-state-XXXXXX")"
export SDD_STATE_DIR="$STATE"
trap 'rm -rf "$BOX" "$STATE"' EXIT

sdd_fixture_plain_kit "$ROOT" "$STATE/fixture-kit" || exit 1

# fixture <name> [config line]... — a git repo with the kit installed; prints its path.
#
# No test may spend tokens or reach the network. The stub on PATH makes that impossible by
# construction rather than by the assertion happening to escape before any session opens.
fixture() {
  local name="$1"; shift
  local d="$BOX/$name"
  mkdir -p "$d/.stub"
  cat > "$d/.stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
  chmod +x "$d/.stub/claude"
  ( cd "$d" \
      && git init -q -b main \
      && git config user.email "fixture@example.com" \
      && git config user.name "Fixture" \
      && echo content > file.txt \
      && git add -A && git commit -qm init \
      && "$SDD" install >/dev/null 2>&1 ) || return 1
  {
    printf 'PROJECT_NAME="fixture"\nDEFAULT_BRANCH="main"\nTEST_CMD="true"\nE2E_CMD=""\n'
    printf 'HANDOFF_DIR="docs/handoffs"\nQA_DOCS_PATH="docs/qa"\nJIRA_ENABLED=false\n'
    local line; for line in "$@"; do printf '%s\n' "$line"; done
  } > "$d/.sdd/config.sh"
  printf '%s\n' "$d"
}

# mission <fixture dir> <mission> <adr: value or @none@ for no key at all> — writes 00-missao.md.
#
# The frontmatter keys below are CONTRACT, exactly as templates/missao.md ships them: they are
# what the runner parses, and this repo's OUTPUT_LANG is pt-BR.
mission() {
  local d="$1" m="$2" v="$3"
  mkdir -p "$d/docs/handoffs/$m"
  {
    printf -- '---\n'
    printf 'missao: %s\n' "$m"
    printf 'aprovacao: humano-2026-01-01\n'
    # The branch every fixture stands on (`git init -b main`): with JIRA off gate_PLAN refuses a
    # mission that names none, and `main` is the one value on which ensure_mission_branch does nothing.
    printf 'branch: main\n'
    [ "$v" = '@none@' ] || printf 'adr: %s\n' "$v"
    printf -- '---\n\n# %s\n' "$m"
  } > "$d/docs/handoffs/$m/00-missao.md"
}

# adr_file <fixture dir> <NNNN-slug.md> <Spec: value, or @none@ for no back-link>
adr_file() {
  local d="$1" name="$2" spec="$3"
  mkdir -p "$d/docs/adr"
  {
    printf '# %s — fixture\n\n' "${name%%-*}"
    [ "$spec" = '@none@' ] || printf 'Spec: %s\n' "$spec"
    printf '\nDate: 2026-01-01 · Status: accepted\n'
  } > "$d/docs/adr/$name"
}

# run_adr <fixture dir> <args...> — PUBLISHES ADR_OUT and ADR_RC.
#
# CALLED, never `$(run_adr …)`: read through a command substitution the body runs in a subshell
# and both globals die with it — the autonomy_kit_stamp scar named in CLAUDE.md. One caller wants
# the rc and the text together, so the function publishes rather than returns.
ADR_OUT=""; ADR_RC=0
run_adr() {
  local d="$1"; shift
  ADR_OUT="$( cd "$d" && PATH="$d/.stub:$PATH" "$SDD" adr "$@" 2>&1 )"; ADR_RC=$?
}

# assert_adr <description> <fixture dir> <expected rc> <regex the output must match> <args...>
#
# BOTH terms, never the rc alone: rc 2 is shared by "bad configuration" and "no verb", so an
# assertion reading only the number cannot say which arm ran — the house rule that an rc shared
# between branches distinguishes nothing. The regex is never `.*`.
assert_adr() {
  local desc="$1" d="$2" want_rc="$3" re="$4"; shift 4
  run_adr "$d" "$@"
  if [ "$ADR_RC" = "$want_rc" ] && grep -qE "$re" <<< "$ADR_OUT"; then pass "$desc"
  else fail "$desc" "rc $want_rc and output matching /$re/" "rc $ADR_RC — $ADR_OUT"; fi
}

# --- the negative control ----------------------------------------------------------------------
# The assertion primitive run against a world whose answer is known, required to say so. Without
# it every "ok" below is a claim the file cannot support: check-templates.sh certified a zero-byte
# template with "23 assertion(s)" for two missions because its own counter could not go red.
selftest() {
  local d saved_fails="$fails" saved_probes="$PROBES"
  d="$(fixture selftest ADR_CHECK=\"off\")" || { printf '  SENSOR-BROKEN: the fixture did not build\n' >&2; return 90; }
  # A world whose answer is known: `sdd adr check` on a legal config exits 0. A primitive that
  # answered the refusal rc here would make every assertion below decoration.
  run_adr "$d" check
  if [ "$ADR_RC" != 0 ]; then
    printf '  SENSOR-BROKEN: a legal ADR_CHECK=off returned rc %s — the probes below measure nothing\n' "$ADR_RC" >&2
    return 90
  fi
  # ...and the other direction, so the control is not satisfied by a primitive that never agrees.
  run_adr "$d" ''
  if [ "$ADR_RC" != 2 ]; then
    printf '  SENSOR-BROKEN: an unknown verb did not return rc 2 — the rc this file reads is not the rc the runner writes\n' >&2
    return 90
  fi
  fails="$saved_fails"; PROBES="$saved_probes"
  printf '  ok    negative control: the rc this file reads distinguishes the two arms\n'
}

selftest || exit $?
[ "${1:-}" != "selftest" ] || exit 0

# --- R1/R2: the config is admitted positively ---------------------------------------------------
BOGUS="$(fixture bogus ADR_CHECK=\"bogus\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'ADR_CHECK=bogus is refused with rc 2' "$BOGUS" 2 'not one of off\|warn\|block' check

# `/` and not the empty string: the empty value cannot be reached through a config, because
# load_config defaults it with the colon form. `/` is reachable, and it is the same defect —
# hat_expand strips the trailing slash, so `$ADR_DIR/**` becomes `/**`.
ROOTDIR="$(fixture rootdir ADR_CHECK=\"warn\" ADR_DIR=\"/\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'ADR_DIR=/ is refused with rc 2 — it would expand the hat glob to /**' \
  "$ROOTDIR" 2 'ADR_DIR=/ is not a repo-relative directory' check

# R30: and the value that made `''|/` a LIST instead of a property. Measured 2026-09-17 (Codex
# review of PR #45): `ADR_DIR=../escaped` was accepted and `sdd adr new` wrote the file at
# $REPO_ROOT/../escaped/ — outside the repository, past hat_guard_check, which compares a session's
# writes against a glob this value builds.
ESCAPE="$(fixture escape ADR_CHECK=\"warn\" ADR_DIR=\"../escaped\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'ADR_DIR that climbs out with .. is refused — the guard decides the property, not a list' \
  "$ESCAPE" 2 'ADR_DIR=\.\./escaped is not a repo-relative directory' check
# ...and the allocator never reaches the filesystem. BOTH terms: a refusal that still wrote the
# file would satisfy the rc above on its own.
run_adr "$ESCAPE" new --slug escape
if [ "$ADR_RC" = 2 ] && [ ! -e "$ESCAPE/../escaped/0001-escape.md" ]; then
  pass '...and sdd adr new writes nothing outside the repo root'
else
  fail '...and sdd adr new writes nothing outside the repo root' \
    'rc 2 and no file above the repo root' \
    "rc $ADR_RC, escaped file present: $([ -e "$ESCAPE/../escaped/0001-escape.md" ] && echo yes || echo no)"
fi
# The neighbour that keeps the guard from being "refuse everything": a nested relative dir is legal,
# and a trailing slash stays legal because hat_expand and the R28 fixture both rely on it.
NESTED="$(fixture nested ADR_CHECK=\"warn\" ADR_DIR=\"docs/decisions/\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr '...while a nested relative ADR_DIR with a trailing slash is accepted' "$NESTED" 0 \
  '^  ok    ADR_CHECK=warn, 0 ADR\(s\) in docs/decisions$' check

# R33: a component is a LITERAL name. hat_expand drops ADR_DIR straight into `$ADR_DIR/**` and
# hat_path_allowed matches that as a shell GLOB, so `ADR_DIR=*` builds `*/**` and widens a hat's
# write scope to most of the repo — with hat_guard_check reading the same widened matcher, so it
# never notices. Measured 2026-09-17 (CodeRabbit on PR #45, CWE-863).
#
# The fixture is a real repo with real files in it, which is the point: the first version of the
# guard split the value with an unquoted `for comp in $d`, so `*` was pathname-expanded into the
# CWD's file names — every one of them legal — and the check passed while reading the directory the
# runner stood in instead of the value it was handed. A probe run in an empty directory would have
# agreed with the bug.
GLOBDIR="$(fixture globdir ADR_CHECK=\"warn\" ADR_DIR=\"*\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'ADR_DIR with a glob metacharacter is refused — it would widen a hat writes: glob' \
  "$GLOBDIR" 2 'ADR_DIR=\* is not a repo-relative directory' check
QDIR="$(fixture qdir ADR_CHECK=\"warn\" ADR_DIR=\"docs/ad?\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr '...and so is a single-character wildcard, which no list of refused values would name' \
  "$QDIR" 2 'is not a repo-relative directory' check

# R34: the SPELLING and the FILESYSTEM are different questions, and passing one implies nothing
# about the other. With docs/adr symlinked out of the tree the value is lexically perfect and the
# allocator still wrote outside REPO_ROOT — `ok docs/adr/0001-….md reserved`, bytes elsewhere.
SYMDIR="$(fixture symdir ADR_CHECK=\"warn\" ADR_DIR=\"docs/adr\")" || { echo "fixture failed" >&2; exit 1; }
mkdir -p "$SYMDIR/docs" "$BOX/outside-the-repo"
ln -s "$BOX/outside-the-repo" "$SYMDIR/docs/adr"
run_adr "$SYMDIR" new --slug via-symlink
# BOTH terms: the refusal AND the empty target. A guard that refused and still wrote would satisfy
# the rc on its own, which is the shape this file keeps finding in its own probes.
if [ "$ADR_RC" != 0 ] && [ -z "$(ls -A "$BOX/outside-the-repo" 2>/dev/null)" ]; then
  pass 'a symlinked ADR_DIR is refused and the allocator writes nothing outside the repo'
else
  fail 'a symlinked ADR_DIR is refused and the allocator writes nothing outside the repo' \
    'non-zero rc and an empty directory outside the repo' \
    "rc $ADR_RC, outside: [$(ls -A "$BOX/outside-the-repo" 2>/dev/null | tr '\n' ' ')] — $ADR_OUT"
fi

# --- R3: no verb is never a silent no-op --------------------------------------------------------
OFF="$(fixture off ADR_CHECK=\"off\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'sdd adr with no verb prints usage and exits 2' "$OFF" 2 '^usage: sdd adr new' ''

# --- R4: a legal mode names itself and reads ADR_DIR --------------------------------------------
mkdir -p "$OFF/docs/adr"
printf '# 0001 — one\n' > "$OFF/docs/adr/0001-one.md"
printf '# 0002 — two\n' > "$OFF/docs/adr/0002-two.md"
assert_adr 'off names the mode and counts what is on disk' \
  "$OFF" 0 '^  ok    ADR_CHECK=off, 2 ADR\(s\) in docs/adr$' check

# --- R29: --phase is scoped to --mission -------------------------------------------------------
# Only adr_check_mission reads the phase; the repo scan never receives it. Accepted and discarded,
# `--phase plan` printed a clean repo report and read as an answer about a phase nobody had asked
# about. BOTH terms: the rc AND the sentence, because rc 1 is also what a real violation returns.
assert_adr '--phase without --mission is refused, not silently discarded' "$OFF" 1 \
  '^error: sdd adr check: --phase is scoped to one mission' check --phase plan
# The neighbour that keeps the refusal from being "always refuse": with a mission it is legal.
mission "$OFF" 20260101-scoped none
assert_adr '...and the same flag with --mission is accepted' "$OFF" 0 \
  '^  ok    20260101-scoped: adr: none' check --phase plan --mission 20260101-scoped

# --- R5..R10: the mission scope --------------------------------------------------------------
M="$(fixture mission ADR_CHECK=\"warn\")" || { echo "fixture failed" >&2; exit 1; }

mission "$M" 20260101-nokey '@none@'
assert_adr 'mission without adr: fails and names 00-missao.md' "$M" 1 \
  'FAIL +docs/handoffs/20260101-nokey/00-missao\.md:[0-9]+ — no .adr:. key' \
  check --mission 20260101-nokey

mission "$M" 20260101-none none
assert_adr 'adr: none passes' "$M" 0 '^  ok    20260101-none: adr: none' check --mission 20260101-none

# The SAME fixture, asked twice, differing only in --phase: a differential assertion, so no
# regime of the fixture can satisfy it by accident and either side that moves turns it red.
mission "$M" 20260101-tbd TBD
assert_adr 'adr: TBD is info by default' "$M" 0 '^  info  20260101-tbd: adr: TBD' check --mission 20260101-tbd
assert_adr '...and the same mission FAILs with --phase plan' "$M" 1 \
  'FAIL .*00-missao\.md:[0-9]+ — .adr: TBD. is not a decision' check --mission 20260101-tbd --phase plan
# The untouched template placeholder has decided exactly as much as a written TBD. Read as two
# states, the mission that never touched the line would pass the gate the written TBD fails.
mission "$M" 20260101-ph '<none | TBD | docs/adr/NNNN-slug.md>'
assert_adr '...and so does the untouched template placeholder' "$M" 1 \
  'FAIL .*00-missao\.md:[0-9]+ — .adr: <none .* is not a decision' check --mission 20260101-ph --phase plan

mission "$M" 20260101-gone docs/adr/0009-gone.md
assert_adr 'adr: path to a missing file fails' "$M" 1 \
  'FAIL .*00-missao\.md:[0-9]+ — .adr: docs/adr/0009-gone\.md. points at a file that does not exist' \
  check --mission 20260101-gone

mission "$M" 20260101-title docs/adr/nine.md
assert_adr 'an adr: whose file name carries no number fails — the id is read from the NAME' "$M" 1 \
  'the id is read from the FILE NAME' check --mission 20260101-title

# The case of the vault note, which is what this whole mission is about: the ADR exists, the
# number is real, and it belongs to ANOTHER decision. One direction proves nothing — an `adr:`
# pointing at a real file is satisfied by every real file.
mission "$M" 20260101-else docs/adr/0010-else.md
adr_file "$M" 0010-else.md docs/handoffs/20260101-other/00-missao.md
assert_adr 'ADR whose Spec: points elsewhere fails' "$M" 1 \
  'FAIL +docs/adr/0010-else\.md:[0-9]+ — .Spec: docs/handoffs/20260101-other/00-missao\.md. points somewhere else' \
  check --mission 20260101-else

adr_file "$M" 0011-nolink.md '@none@'
mission "$M" 20260101-nolink docs/adr/0011-nolink.md
assert_adr 'ADR with no Spec: line at all fails' "$M" 1 \
  'FAIL +docs/adr/0011-nolink\.md:[0-9]+ — has no .Spec:. line' check --mission 20260101-nolink

mission "$M" 20260101-good docs/adr/0012-good.md
adr_file "$M" 0012-good.md docs/handoffs/20260101-good/00-missao.md
assert_adr 'ADR with the back-link passes rc 0' "$M" 0 \
  '^  ok    docs/handoffs/20260101-good/00-missao\.md: adr: docs/adr/0012-good\.md — and that ADR points back' \
  check --mission 20260101-good

# Each list member must be valid even when the other member is linked correctly.
ADR_SET_MISSION=20260101-adr-set
ADR_SET_FIRST=docs/adr/0051-set-first.md
ADR_SET_SECOND=docs/adr/0052-set-second.md
ADR_SET_SPEC="docs/handoffs/$ADR_SET_MISSION/00-missao.md"
adr_file "$M" "${ADR_SET_FIRST##*/}" "$ADR_SET_SPEC"
adr_file "$M" "${ADR_SET_SECOND##*/}" "$ADR_SET_SPEC"
for bad_member in '' " , $ADR_SET_SECOND" "$ADR_SET_SECOND," "$ADR_SET_FIRST" "./$ADR_SET_FIRST" \
  none TBD 'elsewhere/0052-set-second.md' 'docs/adr/../adr/0052-set-second.md' \
  'docs/adr/0053-set-absent.md'; do
  mission "$M" "$ADR_SET_MISSION" "$ADR_SET_FIRST, $bad_member"
  assert_adr "ADR set rejects member '$bad_member'" "$M" 1 '^  FAIL ' \
    check --mission "$ADR_SET_MISSION" --phase plan
done
mission "$M" "$ADR_SET_MISSION" "$ADR_SET_FIRST, $ADR_SET_SECOND"
adr_file "$M" "${ADR_SET_SECOND##*/}" '@none@'
assert_adr 'ADR set rejects a missing second back-link' "$M" 1 "FAIL +$ADR_SET_SECOND:.*Spec:" \
  check --mission "$ADR_SET_MISSION" --phase exec
adr_file "$M" "${ADR_SET_SECOND##*/}" "$ADR_SET_SPEC"
assert_adr 'ADR set accepts the second valid back-link' "$M" 0 "ok +$ADR_SET_SPEC: adr: $ADR_SET_SECOND" \
  check --mission "$ADR_SET_MISSION" --phase plan
for spelled_root in . "$M/"; do
  assert_adr "ADR set accepts --repo '${spelled_root/"$M"/<root>}'" "$M" 0 "ok +$ADR_SET_SPEC: adr: $ADR_SET_SECOND" \
    check --repo "$spelled_root" --mission "$ADR_SET_MISSION" --phase plan
done
ln -s "${ADR_SET_SECOND##*/}" "$M/docs/adr/0053-set-link.md" || exit 1
mission "$M" "$ADR_SET_MISSION" "$ADR_SET_FIRST, docs/adr/0053-set-link.md"
assert_adr 'ADR set rejects a linked member with a valid back-link' "$M" 1 '0053-set-link.md.*symbolic link' \
  check --mission "$ADR_SET_MISSION" --phase plan

# The other dialect, read by the same rule: the pilot target writes the link as a bold list item.
# Written twice, this file would go on passing the day one spelling stopped being understood.
mission "$M" 20260101-dialect docs/adr/0013-dialect.md
mkdir -p "$M/docs/adr"
printf '# ADR 0013 — fixture\n\n- **Status**: aceito\n- **Spec**: docs/handoffs/20260101-dialect/00-missao.md\n' \
  > "$M/docs/adr/0013-dialect.md"
assert_adr 'the `- **Spec**:` dialect is read by the same rule' "$M" 0 \
  '^  ok    docs/handoffs/20260101-dialect/00-missao\.md: adr: docs/adr/0013-dialect\.md' check --mission 20260101-dialect

# R35..R37 — the value as the author wrote it (issue #50). Both spellings below are idiomatic
# markdown, and before this rule the first read as the value `**` and the second as the path WITH
# its backticks: each failed with "points somewhere else … fix whichever side is wrong", when
# neither side pointed anywhere else.
mission "$M" 20260101-boldcolon docs/adr/0014-boldcolon.md
printf '# ADR 0014 — fixture\n\n- **Status**: aceito\n- **Spec:** docs/handoffs/20260101-boldcolon/00-missao.md\n' \
  > "$M/docs/adr/0014-boldcolon.md"
assert_adr 'the bold-colon Spec dialect is read by the same rule' "$M" 0 \
  '^  ok    docs/handoffs/20260101-boldcolon/00-missao\.md: adr: docs/adr/0014-boldcolon\.md — and that ADR points back' \
  check --mission 20260101-boldcolon
mission "$M" 20260101-tick docs/adr/0015-tick.md
printf '# ADR 0015 — fixture\n\n- **Status**: aceito\n- **Spec**: `docs/handoffs/20260101-tick/00-missao.md`\n' \
  > "$M/docs/adr/0015-tick.md"
assert_adr 'a backticked Spec path is read as the path it carries' "$M" 0 \
  '^  ok    docs/handoffs/20260101-tick/00-missao\.md: adr: docs/adr/0015-tick\.md — and that ADR points back' \
  check --mission 20260101-tick
# A value that is not a path says THAT, and never "points somewhere else": both arms return rc 1,
# so the rc distinguishes nothing — the assertion demands the right sentence AND the absence of
# the other arm's, in one outcome.
mission "$M" 20260101-notpath docs/adr/0016-notpath.md
printf '# ADR 0016 — fixture\n\n- **Status**: aceito\n- **Spec**: see-below\n' > "$M/docs/adr/0016-notpath.md"
run_adr "$M" check --mission 20260101-notpath
if [ "$ADR_RC" = 1 ] && grep -qE "FAIL +docs/adr/0016-notpath\.md:4 — the 'Spec:' line carries 'see-below', which is not a path" <<< "$ADR_OUT" \
   && ! grep -q 'points somewhere else' <<< "$ADR_OUT"; then
  pass 'a Spec line whose value is not a path says so, not that it points elsewhere'
else
  fail 'a Spec line whose value is not a path says so, not that it points elsewhere' \
    "rc 1, 'not a path' on line 4, and no 'points somewhere else'" "rc $ADR_RC — $ADR_OUT"
fi
# ...and the line that is THERE with nothing after the colon is the same defect, not a missing
# line: "has no 'Spec:' line" would send the reader looking for a line they can see.
mission "$M" 20260101-emptyspec docs/adr/0017-emptyspec.md
printf '# ADR 0017 — fixture\n\n- **Status**: aceito\n- **Spec**:\n' > "$M/docs/adr/0017-emptyspec.md"
run_adr "$M" check --mission 20260101-emptyspec
if [ "$ADR_RC" = 1 ] && grep -qE "FAIL +docs/adr/0017-emptyspec\.md:4 — the 'Spec:' line carries '<empty>', which is not a path" <<< "$ADR_OUT" \
   && ! grep -q "has no 'Spec:' line" <<< "$ADR_OUT"; then
  pass 'a Spec line with nothing after the colon is not a path either, and not a missing line'
else
  fail 'a Spec line with nothing after the colon is not a path either, and not a missing line' \
    "rc 1, '<empty>' on line 4, and no 'has no Spec: line'" "rc $ADR_RC — $ADR_OUT"
fi

# --- R11..R16: the repo scope -----------------------------------------------------------------
# A fixture of its own, because the repo scope reads EVERYTHING on disk and the mission fixture
# above is deliberately full of broken links.
R="$(fixture repo ADR_CHECK=\"warn\" SPEC_DIR=\"specs\")" || { echo "fixture failed" >&2; exit 1; }
adr_file "$R" 0001-one.md '@none@'
assert_adr 'a clean repo with no mission and no spec passes' "$R" 0 \
  '^  ok    ADR_CHECK=warn, 1 ADR\(s\) in docs/adr$' check

# Two files, one number. BOTH named in the verdict: the reader has to decide which of the two keeps
# it, and a message naming only the newcomer hides half the decision.
adr_file "$R" 0001-two.md '@none@'
assert_adr 'duplicate ADR number fails both files' "$R" 1 \
  'FAIL +docs/adr/0001-two\.md:[0-9]+ — id 0001 is already taken by 0001-one\.md' check
rm -f "$R/docs/adr/0001-two.md"

printf 'notes\n' > "$R/docs/adr/loose.md"
assert_adr 'a file in ADR_DIR whose name carries no id fails' "$R" 1 \
  'FAIL +docs/adr/loose\.md:[0-9]+ — the name does not read as NNNN-slug\.md' check
rm -f "$R/docs/adr/loose.md"

# d, the failing half: inside a spec tree a number is a CLAIM.
mkdir -p "$R/specs/001-thing"
printf '# Thing\n\nSee ADR 0042 for the rationale.\n' > "$R/specs/001-thing/spec.md"
assert_adr 'a bare ADR 0042 in a spec with no file fails' "$R" 1 \
  "FAIL +specs/001-thing/spec\\.md:3 — cites 'ADR 0042', and no file in docs/adr carries that id" check

# ...and the differential that gives the asymmetry teeth: the SAME sentence in a handoff is
# narrative and is COUNTED. Written as two separate assertions over two fixtures, either side could
# drift to match the other and both would stay green; compared here, whichever side moves goes red.
mission "$R" 20260101-prose none
printf '# Plan\n\nSee ADR 0042 for the rationale.\n' > "$R/docs/handoffs/20260101-prose/01-plano.md"
rm -f "$R/specs/001-thing/spec.md"
assert_adr 'a bare ADR 0042 in 01-plano.md is counted as info, not a failure' "$R" 0 \
  "^  info  1 bare 'ADR NNNN' citation\\(s\\) in handoff prose with no file in docs/adr$" check

# A spec that declares an ADR gets the two-way check a mission gets — including the vault case.
printf '# Thing\n\n**ADR**: docs/adr/0002-elsewhere.md\n' > "$R/specs/001-thing/spec.md"
adr_file "$R" 0002-elsewhere.md specs/999-other/spec.md
assert_adr 'a spec whose ADR points back at another spec fails' "$R" 1 \
  "FAIL +docs/adr/0002-elsewhere\\.md:[0-9]+ — 'Spec: specs/999-other/spec\\.md' points somewhere else, not at specs/001-thing/spec\\.md" check

adr_file "$R" 0002-elsewhere.md specs/001-thing/spec.md
assert_adr '...and passes once the ADR points back at it' "$R" 0 \
  '^  ok    specs/001-thing/spec\.md: ADR: docs/adr/0002-elsewhere\.md — and that ADR points back' check

mkdir -p "$R/specs/002-plain"
printf '# Other\n\nno decision here\n' > "$R/specs/002-plain/spec.md"
assert_adr 'spec.md without an ADR line is counted as info, rc 0' "$R" 0 \
  '^  info  1 spec\(s\) in specs carry no ADR line$' check

# A spec that opens with `---` declares through the frontmatter `adr:` key, because that is what
# adr_declare WRITES into it — the dialect is chosen from what is on disk. Read through the prose
# key alone, `sdd adr new --spec` said "now declares it" and `sdd adr check` counted the same file
# under "carry no ADR line" one command later: the two-way check never ran, and it came out as an
# info count instead of a FAIL. Reproduced 2026-09-17 against a real spec.md.
#
# The FAILING half first, and it is the load-bearing one: an assertion that only watched the info
# count drop to zero would also pass on a reader that skipped the file for some other reason. This
# one can only go green if the back-link check actually RAN on the frontmatter spec.
mkdir -p "$R/specs/003-front"
printf -- '---\ntitle: front\nadr: docs/adr/0005-front.md\n---\n\n# Front\n' > "$R/specs/003-front/spec.md"
adr_file "$R" 0005-front.md specs/999-nowhere/spec.md
assert_adr 'a frontmatter spec gets the two-way check — a wrong back-link fails it' "$R" 1 \
  "FAIL +docs/adr/0005-front\\.md:[0-9]+ — 'Spec: specs/999-nowhere/spec\\.md' points somewhere else, not at specs/003-front/spec\\.md" check

# ...and green once it points back, naming the key the FILE used and not the one the reader
# prefers. `adr:` here against `ADR:` on 001-thing two probes above is the differential: one
# spelling for both dialects would satisfy exactly one of the two lines.
adr_file "$R" 0005-front.md specs/003-front/spec.md
assert_adr '...and passes once the ADR points back, named in the dialect the file carries' "$R" 0 \
  '^  ok    specs/003-front/spec\.md: adr: docs/adr/0005-front\.md — and that ADR points back' check

# The repo scope hands every mission that DECLARES a path to the full mission scope, back-link and
# all. Without this the whole (b) branch could be replaced by `:` and nothing would notice — which
# is exactly what the sabotage pass found, and the reason this probe exists.
mission "$R" 20260101-decl docs/adr/0004-decl.md
adr_file "$R" 0004-decl.md docs/handoffs/20260101-other/00-missao.md
assert_adr 'the repo scope runs the full mission check on every mission that declares a path' "$R" 1 \
  "FAIL +docs/adr/0004-decl\\.md:[0-9]+ — 'Spec: docs/handoffs/20260101-other/00-missao\\.md' points somewhere else" check
adr_file "$R" 0004-decl.md docs/handoffs/20260101-decl/00-missao.md

# R31: the id is unique inside the NAMESPACE that allocates it, so the link has to point there.
# The name alone was the whole test, and a name is not a namespace: measured 2026-09-17 (Codex
# review of PR #45) a mission declaring `elsewhere/0001-x.md` passed BOTH directions while the scan
# counted 0 ADRs in ADR_DIR, so the next allocation minted a second 0001. That is this mission's own
# Gemba reproduced inside the mechanism built to end it.
mission "$R" 20260101-outside elsewhere/0001-x.md
mkdir -p "$R/elsewhere"
printf '# 0001 — x\n\nSpec: docs/handoffs/20260101-outside/00-missao.md\n' > "$R/elsewhere/0001-x.md"
assert_adr 'an ADR link outside ADR_DIR fails, however well it points back' "$R" 1 \
  "FAIL +docs/handoffs/20260101-outside/00-missao\\.md:[0-9]+ — 'adr: elsewhere/0001-x\\.md' is outside ADR_DIR \\(docs/adr\\)" check
# The differential: the SAME file, the same back-link, moved inside the namespace. Without it the
# assertion above also passes on a reader that refuses every link it is given.
rm -rf "$R/elsewhere"
mission "$R" 20260101-outside docs/adr/0006-inside.md
adr_file "$R" 0006-inside.md docs/handoffs/20260101-outside/00-missao.md
assert_adr '...and the same link inside ADR_DIR passes' "$R" 0 \
  '^  ok    docs/handoffs/20260101-outside/00-missao\.md: adr: docs/adr/0006-inside\.md — and that ADR points back' check

# SPEC_DIR empty scans NOTHING — never the repo root. The differential is the assertion: the same
# tree, one config line apart, has to stop naming the spec tree entirely.
RE="$(fixture repo_nospec ADR_CHECK=\"warn\")" || { echo "fixture failed" >&2; exit 1; }
# Planted at the depth the FALLBACK would reach — `find "$root/" -mindepth 2 -maxdepth 2` — and not
# at `specs/001-thing/spec.md`, which that fallback misses by one level. Measured: with the spec a
# level deeper the probe passed against a runner whose guard had been removed, so it was asserting
# the shape of the fixture rather than the presence of the guard.
mkdir -p "$RE/thing"
printf '# Thing\n\nSee ADR 0042 for the rationale.\n' > "$RE/thing/spec.md"
assert_adr 'SPEC_DIR empty scans no specs — an empty value must not fall back to the repo root' \
  "$RE" 0 '^  ok    ADR_CHECK=warn, 0 ADR\(s\) in docs/adr$' check

# The stub the allocator writes is information until somebody fills it in.
adr_file "$R" 0003-stub.md specs/001-thing/spec.md
printf '<!-- sdd adr new: body in OUTPUT_LANG=en -->\n' >> "$R/docs/adr/0003-stub.md"
assert_adr 'an unfilled sdd adr new stub is counted as info' "$R" 0 \
  "^  info  1 ADR\\(s\\) still carry the unfilled 'sdd adr new' stub$" check

# TWO counters, asserted DIFFERENTIALLY over one fixture that holds both states at once. Lumped
# into a single "counted and not failed" number, the repo scan answered a question ADR_CHECK=block
# does not ask: `adr: none` is a decision the PLAN gate ACCEPTS, absent/empty/TBD is what it
# REFUSES. Measured in this kit on 2026-09-17 — `sdd adr check` rc 0 and `sdd preflight` "no
# finding" over 14 missions the gate sends back to PLAN. Neither line alone is the assertion: the
# `none` count passes on a reader that calls everything decided, the undecided count on one that
# calls everything undecided. Together, whichever side moves goes red.
mission "$R" 20260101-nokey '@none@'
assert_adr 'a mission with no adr: key is counted as UNDECIDED, and the count names the gate' "$R" 0 \
  "^  info  1 mission\\(s\\) have no decided 'adr:' — absent, empty or TBD; ADR_CHECK=block refuses each of them" check
assert_adr '...while adr: none is counted apart from it, as a decision' "$R" 0 \
  "^  info  1 mission\\(s\\) declare 'adr: none' — a decision, written down$" check

# --- R17..R22: the allocator --------------------------------------------------------------------
N="$(fixture new ADR_CHECK=\"warn\")" || { echo "fixture failed" >&2; exit 1; }
assert_adr 'an empty ADR_DIR allocates 0001' "$N" 0 '^docs/adr/0001-first\.md$' new --slug first --dry-run
# ...and the dry run touched NOTHING. Both terms, and neither alone is the assertion: "prints the
# path" passes on a projection that also creates the file, and "creates nothing" passes on one
# that prints nothing at all.
if [ -e "$N/docs/adr" ] || [ -e "$N/.git/sdd-adr-allocation.lock" ]; then
  fail '--dry-run prints the path and creates nothing' 'no docs/adr or allocation lock' 'the directory or lock exists'
else pass '--dry-run prints the path and creates nothing'; fi

mkdir -p "$N/docs/adr"; : > "$N/docs/adr/0001-a.md"; : > "$N/docs/adr/0003-c.md"
assert_adr 'a gap is never reused (0001, 0003 allocate 0004)' "$N" 0 '^docs/adr/0004-d\.md$' new --slug d --dry-run

assert_adr_allocation() {
  local desc="$1" d="$2" id="$3" message="${4:-}" out err rc=0
  out="$(cd "$d" && PATH="$d/.stub:$PATH" "$SDD" adr new --slug y --dry-run 2>"$d/.adr-stderr")" || rc=$?
  err="$(< "$d/.adr-stderr")"
  if [ "$rc" = 0 ] && [ "$out" = "docs/adr/$id-y.md" ] &&
    { if [ -n "$message" ]; then grep -qxF -- "  info  $message" <<< "$err"
      else ! grep -qF 'is in use on' <<< "$err"
      fi; }; then
    pass "$desc"
  else
    fail "$desc" "rc 0, stdout docs/adr/$id-y.md, stderr: ${message:-no allocation source}" \
      "rc $rc, stdout: $out, stderr: $err"
  fi
}

adr_other_branch() {
  local d="$1"
  git -C "$d" switch -qc other &&
    adr_file "$d" 0007-x.md '@none@' &&
    git -C "$d" add docs/adr/0007-x.md &&
    git -C "$d" commit -qm 'ADR on other branch' &&
    git -C "$d" switch -q main
}

L="$(fixture alloc-local)" && adr_other_branch "$L" || exit 1
assert_adr_allocation 'an id used only on another local branch is never handed out again, and the answer names the ref' \
  "$L" 0008 'id 0007 is in use on refs/heads/other — allocating 0008'

FAR="$(fixture alloc-remote)" && adr_other_branch "$FAR" &&
  git -C "$FAR" update-ref refs/remotes/origin/far refs/heads/other &&
  git -C "$FAR" branch -D other >/dev/null || exit 1
assert_adr_allocation 'an id used only on a remote-tracking ref is never handed out again' \
  "$FAR" 0008 'id 0007 is in use on refs/remotes/origin/far — allocating 0008'

DIR_REF="$(fixture alloc-directory-ref)" && adr_other_branch "$DIR_REF" &&
  git -C "$DIR_REF" switch -q other &&
  mkdir "$DIR_REF/docs/adr/9999-directory.md" &&
  adr_file "$DIR_REF" 0008-executable.md '@none@' &&
  chmod +x "$DIR_REF/docs/adr/0008-executable.md" &&
  ln -s 0007-x.md "$DIR_REF/docs/adr/9998-link.md" &&
  printf 'nested\n' > "$DIR_REF/docs/adr/9999-directory.md/9997-nested.md" &&
  git -C "$DIR_REF" -c core.filemode=true add docs/adr &&
  git -C "$DIR_REF" commit -qm 'fixture: regular ADRs and non-file entries on the same ref' &&
  git -C "$DIR_REF" switch -q main || exit 1
assert_adr_allocation 'adr new does not count a directory named like an ADR on another ref' \
  "$DIR_REF" 0009 'id 0008 is in use on refs/heads/other — allocating 0009'

WT="$(fixture alloc-worktree)" || exit 1
OTHER_WT="$BOX/other worktree"
git -C "$WT" worktree add -qb other "$OTHER_WT" &&
  adr_file "$OTHER_WT" 0009-w.md '@none@' || exit 1
assert_adr_allocation 'an id used only on the disk of another worktree is never handed out again, and the answer names the worktree' \
  "$WT" 0010 "id 0009 is in use on $OTHER_WT — allocating 0010"

# Git before 2.36 refuses -z. Record both calls and delegate plain porcelain to real Git.
adr_file "$OTHER_WT" 0017-older.md '@none@' || exit 1
ADR_REAL_GIT="$(command -v git)" || exit 1
cat > "$WT/.stub/git" <<'STUB'
#!/usr/bin/env bash
case "${*:3}" in
  'worktree list --porcelain -z')
    printf 'nul\n' >> "${0%/*}/worktree-list.calls"
    exit 129
    ;;
  'worktree list --porcelain')
    printf 'lines\n' >> "${0%/*}/worktree-list.calls"
    ;;
esac
exec "$ADR_REAL_GIT" "$@"
STUB
chmod +x "$WT/.stub/git" || exit 1
ADR_REAL_GIT="$ADR_REAL_GIT" assert_adr_allocation \
  'adr new names the other worktree and advances beyond its uncommitted id on older Git' \
  "$WT" 0018 "id 0017 is in use on $OTHER_WT — allocating 0018"
worktree_list_calls=
if [ -f "$WT/.stub/worktree-list.calls" ]; then
  worktree_list_calls="$(< "$WT/.stub/worktree-list.calls")"
fi
if [ "$worktree_list_calls" = $'nul\nlines' ]; then
  pass 'adr allocation falls back when git worktree list refuses NUL output'
else
  fail 'adr allocation falls back when git worktree list refuses NUL output' \
    'NUL request followed by the line-delimited fallback' "$worktree_list_calls"
fi

DISK="$(fixture alloc-disk)" || exit 1
adr_file "$DISK" 0003-c.md '@none@' &&
  git -C "$DISK" add docs/adr/0003-c.md &&
  git -C "$DISK" commit -qm 'ADR on disk and main' || exit 1
assert_adr_allocation 'a repository with a single ref and a single worktree allocates from the disk and names no other source' \
  "$DISK" 0004

assert_adr 'a slug that is not lower-case-and-hyphens is refused' "$N" 1 \
  "is not lower-case letters, digits and hyphens" new --slug 'Not A Slug'

# --spec, the two layouts, told apart by what is on disk rather than by a flag.
mission "$N" 20260101-tbd TBD
assert_adr '--spec replaces adr: TBD with the path it just reserved' "$N" 0 \
  '^  ok +docs/adr/0004-decided\.md reserved, and docs/handoffs/20260101-tbd/00-missao\.md now declares it$' \
  new --slug decided --spec docs/handoffs/20260101-tbd/00-missao.md
assert_adr '...and the pair it wrote satisfies the check it will be asked for' "$N" 0 \
  '^  ok    docs/handoffs/20260101-tbd/00-missao\.md: adr: docs/adr/0004-decided\.md — and that ADR points back' \
  check --mission 20260101-tbd

# frontmatter_write() rewrites an existing key and leaves an absent one absent — by design. So the
# absent case has a probe of its own, or `sdd adr new --spec` would silently write only one half of
# the link on every mission planned before the key existed.
mission "$N" 20260101-nokey '@none@'
assert_adr '--spec adds adr: to a mission that lacks the key entirely' "$N" 0 \
  'docs/handoffs/20260101-nokey/00-missao\.md now declares it' \
  new --slug nokey --spec docs/handoffs/20260101-nokey/00-missao.md
assert_adr '...and that mission passes the check too' "$N" 0 \
  '^  ok    docs/handoffs/20260101-nokey/00-missao\.md: adr: docs/adr/0005-nokey\.md — and that ADR points back' \
  check --mission 20260101-nokey

assert_adr '--spec refuses a spec that already declares a path — choosing between two ADRs is a human decision' \
  "$N" 1 "already declares 'docs/adr/0004-decided\.md'" \
  new --slug again --spec docs/handoffs/20260101-tbd/00-missao.md

# R32: a declaration that fails must leave NO half pair. The reservation is the only irreversible
# step and it happens first, so measured 2026-09-17 (Codex review of PR #45) a --spec whose
# frontmatter is opened and never closed left docs/adr/0001-*.md on disk pointing one way, and the
# retry advanced to 0002 — every attempt burning an id that adr_next_id will never hand out again.
mkdir -p "$N/specs/002-broken"
printf -- '---\ntitle: broken\n\n# the block is never closed\n' > "$N/specs/002-broken/spec.md"
BEFORE_IDS="$(ls "$N/docs/adr" 2>/dev/null | sort | tr '\n' ' ')"
run_adr "$N" new --slug doomed --spec specs/002-broken/spec.md
AFTER_IDS="$(ls "$N/docs/adr" 2>/dev/null | sort | tr '\n' ' ')"
# THREE terms, and none of them alone is the property: the rc says it refused, the listing says it
# reserved nothing, and the message says WHICH id stayed free. A rollback that removed the wrong
# file would satisfy the first two.
if [ "$ADR_RC" != 0 ] && [ "$AFTER_IDS" = "$BEFORE_IDS" ] && grep -q 'was NOT reserved, so the id stays free' <<< "$ADR_OUT"; then
  pass 'a failed declaration reserves nothing — no half pair, and the id stays free'
else
  fail 'a failed declaration reserves nothing — no half pair, and the id stays free' \
    "rc non-zero, ADR_DIR unchanged ($BEFORE_IDS), and the message naming the freed id" \
    "rc $ADR_RC, after: ($AFTER_IDS) — $ADR_OUT"
fi
# ...and the id really is still free: the NEXT allocation takes the number the failed one would
# have burned. Without this the probe above passes on a runner that deletes the file and advances
# the counter anyway.
mkdir -p "$N/specs/003-ok"; printf '# OK\n\nbody\n' > "$N/specs/003-ok/spec.md"
run_adr "$N" new --slug recovered --spec specs/003-ok/spec.md
if [ "$ADR_RC" = 0 ] && grep -qE 'docs/adr/[0-9]{4}-recovered\.md reserved' <<< "$ADR_OUT"; then
  pass '...and the next allocation is not pushed past the id the failure would have burned'
else
  fail '...and the next allocation is not pushed past the id the failure would have burned' \
    'rc 0 and a reserved NNNN-recovered.md' "rc $ADR_RC — $ADR_OUT"
fi

adr_race_wait() {
  local attempt mark
  for ((attempt = 0; attempt < 300; attempt++)); do
    for mark in "$@"; do
      [ ! -s "$mark" ] || return 0
    done
    sleep 0.02
  done
  return 1
}

adr_race_case() (
  local mode="$1" first second sync shim gate first_pid second_pid
  local first_spec=docs/handoffs/20260103-first/00-missao.md
  local second_spec=docs/handoffs/20260104-second/00-missao.md
  first="$(fixture "adr-race-$mode" ADR_CHECK=off)" || return 1
  second="$BOX/adr-race-$mode-linked"
  sync="$BOX/adr-race-$mode-sync"
  shim="$sync/bin"
  git -C "$first" worktree add -q --detach "$second" HEAD &&
    mkdir -p "$second/.sdd" "$shim" &&
    cp "$first/.sdd/config.sh" "$second/.sdd/config.sh" || return 1
  mission "$first" 20260103-first '@none@'
  mission "$second" 20260104-second '@none@'
  if [ "$mode" = rollback ]; then
    printf -- '---\nmissao: 20260103-first\n' > "$first/$first_spec"
  elif [ "$mode" = abort ]; then
    mission "$first" 20260103-first TBD
  fi

  mkfifo "$sync/release" || return 1
  exec {gate}<>"$sync/release" || return 1
  cat > "$shim/adr-race-command" <<'STUB'
#!/usr/bin/env bash
tool="${0##*/}"
pause_first() {
  printf 'ready\n' > "$ADR_RACE_SYNC/first-ready"
  local release
  read -rt 15 release <> "$ADR_RACE_SYNC/release" && [ "$release" = continue ]
}
case "$ADR_RACE_ROLE:$ADR_RACE_MODE:$tool" in
  first:allocate:mkdir)
    if [ "$*" = "-p $ADR_RACE_FIRST/docs/adr" ]; then pause_first || exit 92; fi ;;
  first:rollback:mktemp|first:abort:mktemp)
    if [ "$*" = "$ADR_RACE_FIRST/$ADR_RACE_SPEC.XXXXXX" ]; then
      pause_first || exit 92
      [ "$ADR_RACE_MODE" != abort ] || exit 1
    fi ;;
  first:published:mv)
    if [ "$#" -eq 3 ] && [ "$3" = "$ADR_RACE_FIRST/$ADR_RACE_SPEC" ]; then
      PATH="$ADR_RACE_PATH" "$tool" "$@" || exit 92
      pause_first || exit 92
      kill -TERM "$PPID"
      exit 0
    fi ;;
  second:*:flock)
    # A separate nonblocking attempt proves the first allocator holds the same lock.
    rc=0
    PATH="$ADR_RACE_PATH" flock -n -E 73 "$@" || rc=$?
    if [ "$rc" -ne 73 ]; then
      printf 'fixture: expected contention on the second allocator, got rc %s\n' "$rc" >&2
      exit 93
    fi
    printf 'waiting\n' > "$ADR_RACE_SYNC/second-lock"
    ;;
esac
PATH="$ADR_RACE_PATH" exec "$tool" "$@"
STUB
  chmod +x "$shim/adr-race-command" || return 1
  for command in mkdir mktemp flock mv; do ln -s adr-race-command "$shim/$command" || return 1; done

  export ADR_RACE_SYNC="$sync" ADR_RACE_MODE="$mode" ADR_RACE_FIRST="$first"
  export ADR_RACE_SPEC="$first_spec" ADR_RACE_PATH="$PATH"
  (cd -- "$first" && ADR_RACE_ROLE=first PATH="$shim:$PATH" timeout -k 2 25 \
    "$SDD" adr new --slug first --spec "$first_spec" > "$sync/first.log" 2>&1
    printf '%s\n' "$?" > "$sync/first.rc") &
  first_pid=$!
  if ! adr_race_wait "$sync/first-ready" "$sync/first.rc" ||
     [ ! -s "$sync/first-ready" ]; then
    wait "$first_pid"
    cat "$sync/first.log" >&2
    return 1
  fi
  (cd -- "$second" && ADR_RACE_ROLE=second PATH="$shim:$PATH" timeout -k 2 25 \
    "$SDD" adr new --slug second --spec "$second_spec" > "$sync/second.log" 2>&1
    printf '%s\n' "$?" > "$sync/second.rc") &
  second_pid=$!
  if ! adr_race_wait "$sync/second-lock" "$sync/second.rc" "$sync/first.rc"; then
    printf 'continue\n' >&"$gate"
    wait "$first_pid" "$second_pid"
    return 1
  fi
  printf 'continue\n' >&"$gate"
  wait "$first_pid" "$second_pid"

  local first_rc second_rc first_link second_link first_back second_back
  first_rc="$(cat "$sync/first.rc")"; second_rc="$(cat "$sync/second.rc")"
  first_link="$(sed -n 's/^adr: //p' "$first/$first_spec")"
  second_link="$(sed -n 's/^adr: //p' "$second/$second_spec")"
  first_back=no; second_back=no
  if [ -f "$first/$first_link" ] && grep -qF -- "- **Spec**: $first_spec" "$first/$first_link"; then first_back=yes; fi
  if [ -f "$second/$second_link" ] && grep -qF -- "- **Spec**: $second_spec" "$second/$second_link"; then second_back=yes; fi
  if [ "$mode" = rollback ] || [ "$mode" = abort ]; then
    test -z "$(find "$first/docs/adr" -maxdepth 1 -type f -print -quit)" || first_back=left-file
    if [ "$mode" = rollback ]; then
      grep -qF 'the id stays free' "$sync/first.log" || first_back=no-rollback-diagnostic
    else
      grep -qF 'frontmatter_write: could not create a temporary beside' "$sync/first.log" ||
        first_back=no-rollback-diagnostic
    fi
  fi
  printf 'first:%s,%s,%s second:%s,%s,%s\n' \
    "$first_rc" "$first_link" "$first_back" "$second_rc" "$second_link" "$second_back"
)


adr_race_allocated="$(adr_race_case allocate)" || adr_race_allocated='fixture failed'
adr_race_expected='first:0,docs/adr/0001-first.md,yes second:0,docs/adr/0002-second.md,yes'
if [ "$adr_race_allocated" = "$adr_race_expected" ]; then
  pass 'concurrent worktrees reserve distinct consecutive ADR ids'
else
  fail 'concurrent worktrees reserve distinct consecutive ADR ids' "$adr_race_expected" "$adr_race_allocated"
fi

adr_race_rolled_back="$(adr_race_case rollback)" || adr_race_rolled_back='fixture failed'
adr_race_aborted="$(adr_race_case abort)" || adr_race_aborted='fixture failed'
adr_race_expected='first:1,,no second:0,docs/adr/0001-second.md,yes'
adr_race_abort_expected='first:1,TBD,no second:0,docs/adr/0001-second.md,yes'
if [ "$adr_race_rolled_back" = "$adr_race_expected" ] && [ "$adr_race_aborted" = "$adr_race_abort_expected" ]; then
  pass 'waiting allocator reuses the id after spec rollback'
else
  fail 'waiting allocator reuses the id after spec rollback' \
    "$adr_race_expected / $adr_race_abort_expected" "$adr_race_rolled_back / $adr_race_aborted"
fi


adr_race_published="$(adr_race_case published)" || adr_race_published='fixture failed'
adr_race_expected='first:143,docs/adr/0001-first.md,yes second:0,docs/adr/0002-second.md,yes'
if [ "$adr_race_published" = "$adr_race_expected" ]; then
  pass 'an interrupted allocator keeps an ADR already linked from its spec'
else
  fail 'an interrupted allocator keeps an ADR already linked from its spec' "$adr_race_expected" "$adr_race_published"
fi

LOCK_DENIED="$(fixture adr-lock-denied ADR_CHECK=off)" || exit 1
printf '#!/bin/sh\nexit 1\n' > "$LOCK_DENIED/.stub/flock"
chmod +x "$LOCK_DENIED/.stub/flock" || exit 1
run_adr "$LOCK_DENIED" new --slug refused
if [ "$ADR_RC" -eq 1 ] && [[ "$ADR_OUT" == *'could not acquire the allocation lock'* ]] &&
   [ ! -e "$LOCK_DENIED/docs/adr" ]; then
  pass 'a lock acquisition failure stops before writing an ADR'
else
  fail 'a lock acquisition failure stops before writing an ADR' 'rc 1, lock diagnostic, no ADR directory' \
    "rc $ADR_RC, $ADR_OUT"
fi

# The SpecKit layout: no frontmatter, so the link is a `**ADR**:` line.
mkdir -p "$N/specs/001-x"; printf '# X\n\n**Status**: Draft\n' > "$N/specs/001-x/spec.md"
assert_adr '--spec writes a **ADR**: line into a spec with no frontmatter' "$N" 0 \
  'specs/001-x/spec\.md now declares it' new --slug speckit --spec specs/001-x/spec.md

# R38: a chmod that fails is SAID. Both layouts rewrite the spec through a mktemp beside it, which
# is born 0600, and `chmod --reference` puts the original mode back — GNU only, so a userland
# without it (or a filesystem that refuses the mode) left the spec or the 00-missao.md 0600 behind
# `2>/dev/null || true`, without a word (issue #199). The declaration still lands — losing the mode
# is not worth losing the link — but the output names the file, as frontmatter_write already does.
# The shim is the fixture's own `.stub/chmod`, first on run_adr's PATH, and the floor proves it is
# armed. One probe per rewrite site: the key inserted into a frontmatter, and the `**ADR**:` line.
C="$(fixture chmodfail ADR_CHECK=\"off\")" || { fail 'chmod fixture' 'a fixture dir' 'none'; C=""; }
if [ -n "$C" ]; then
  printf '#!/bin/sh\nexit 1\n' > "$C/.stub/chmod"; /bin/chmod +x "$C/.stub/chmod"
  C_ARMED=no; PATH="$C/.stub:$PATH" chmod +x "$C/file.txt" 2>/dev/null || C_ARMED=yes
  if [ "$C_ARMED" = yes ]; then pass 'the chmod shim is armed — a chmod through that PATH fails'
  else fail 'the chmod shim is armed — a chmod through that PATH fails' 'a failing chmod' 'chmod succeeded'; fi
  mission "$C" 20260102-chmod '@none@'
  assert_adr 'a key inserted into a frontmatter whose mode cannot be kept says so, naming the file' "$C" 0 \
    'warn +adr_declare: could not keep the mode of .*docs/handoffs/20260102-chmod/00-missao\.md' \
    new --slug kept --spec docs/handoffs/20260102-chmod/00-missao.md
  mkdir -p "$C/specs/004-chmod"; printf '# C\n\n**Status**: Draft\n' > "$C/specs/004-chmod/spec.md"
  assert_adr 'an **ADR**: line written into a spec whose mode cannot be kept says so, naming the file' "$C" 0 \
    'warn +adr_declare: could not keep the mode of .*specs/004-chmod/spec\.md' \
    new --slug keptspec --spec specs/004-chmod/spec.md
  # ...and the declaration still LANDS: the warning is the only thing a failed chmod changes. The
  # `adr_declare:` prefix in the two regexes above pins WHICH function spoke: both fixtures reach
  # adr_declare's own rewrites (no `adr:` key, no frontmatter), never frontmatter_write, so the
  # prefix guards against a message swapped for frontmatter_write's wording — red on both.
  if grep -qE '^adr: docs/adr/[0-9]{4}-kept\.md$' "$C/docs/handoffs/20260102-chmod/00-missao.md" \
     && grep -qE '^\*\*ADR\*\*: docs/adr/[0-9]{4}-keptspec\.md$' "$C/specs/004-chmod/spec.md"; then
    pass '...and both declarations still land despite the failed chmod'
  else
    fail '...and both declarations still land despite the failed chmod' \
      'adr: <path> in the mission and **ADR**: <path> in the spec' \
      "$(grep -m1 '^adr:' "$C/docs/handoffs/20260102-chmod/00-missao.md") / $(grep -m1 'ADR' "$C/specs/004-chmod/spec.md")"
  fi
  # The other half of the pair — the right branch AND the absence of the other's marker: the same
  # two layouts with a chmod that WORKS say nothing about the mode, and keep it. Without this, a
  # runner that warned on every declaration would satisfy every assertion above.
  rm -f "$C/.stub/chmod"
  mission "$C" 20260102-chmodok '@none@'
  mkdir -p "$C/specs/005-chmodok"; printf '# K\n\n**Status**: Draft\n' > "$C/specs/005-chmodok/spec.md"
  /bin/chmod 0644 "$C/docs/handoffs/20260102-chmodok/00-missao.md" "$C/specs/005-chmodok/spec.md"
  for C_CASE in "docs/handoffs/20260102-chmodok/00-missao.md okmission" "specs/005-chmodok/spec.md okspec"; do
    C_FILE="${C_CASE%% *}"; C_SLUG="${C_CASE##* }"
    run_adr "$C" new --slug "$C_SLUG" --spec "$C_FILE"
    C_MODE="$(stat -c %a "$C/$C_FILE" 2>/dev/null || echo '?')"
    if [ "$ADR_RC" = 0 ] && grep -q 'now declares it' <<< "$ADR_OUT" \
       && ! grep -q 'could not keep the mode' <<< "$ADR_OUT" && [ "$C_MODE" = 644 ]; then
      pass "a chmod that works says nothing and keeps the mode ($C_FILE)"
    else
      fail "a chmod that works says nothing and keeps the mode ($C_FILE)" \
        'rc 0, now declares it, no mode warning, mode 644' "rc $ADR_RC, mode $C_MODE — $ADR_OUT"
    fi
  done
fi

# --- the reservation primitive -----------------------------------------------------------------
# DETERMINISTIC, and not a race. Two processes fighting for the same number would assert a
# scheduling accident: green on a fast machine, red under load, and red means nothing either way.
# What O_EXCL promises is testable without a second process — an existing path is refused and its
# bytes are untouched — and that is what is asserted here.
#
# `sed '$d'` drops the last line, which is `{ main "$@"; exit $?; }`: sourced whole, bin/sdd would
# run main and take this file with it. The `declare -F` control is what keeps the probe from
# passing because the source silently did nothing.
cat > "$BOX/reserve-probe.sh" <<'RESERVE'
set -uo pipefail
sdd="$1"; victim="$2"
# shellcheck disable=SC1090
source <(sed '$d' "$sdd") >/dev/null 2>&1
set +e
declare -F adr_reserve >/dev/null || { echo NOFUNC; exit 3; }
adr_reserve "$victim" && { echo RESERVED_AN_EXISTING_PATH; exit 4; }
exit 0
RESERVE
printf 'original bytes\n' > "$BOX/victim.md"
# Captured ONCE, output kept. The probe distinguishes three worlds by marker — NOFUNC (the source
# silently did nothing), RESERVED_AN_EXISTING_PATH (O_EXCL is gone), and a silent rc 0 — and both
# call sites used to throw that text away, then RE-RUN the probe just to recover an rc they had
# already had. A red run said "probe rc 3" and left the reader to re-invoke it by hand.
RESERVE_OUT="$(bash "$BOX/reserve-probe.sh" "$SDD" "$BOX/victim.md" 2>&1)"; RESERVE_RC=$?
if [ "$RESERVE_RC" = 0 ] && [ "$(cat "$BOX/victim.md")" = 'original bytes' ]; then
  pass 'the reservation primitive refuses an existing path and keeps its bytes'
else
  fail 'the reservation primitive refuses an existing path and keeps its bytes' \
    'rc 0 from the probe and the file unchanged' \
    "probe rc $RESERVE_RC ${RESERVE_OUT:+(}${RESERVE_OUT}${RESERVE_OUT:+)}, content: $(cat "$BOX/victim.md")"
fi

# --- R23..R26: the gates ------------------------------------------------------------------------
# Through `sdd phase` and `sdd why`, which is the only way to assert on a gate: the runner derives
# the phase from the artifacts, so a probe that called gate_PLAN directly would be asserting on a
# function rather than on what the pipeline does.
#
# ONE fixture for all of them, config lines apart, so the off/warn/block triple is DIFFERENTIAL.
# Three fixtures would let any one of them drift to match the others and all three stay green;
# here, whichever mode moves turns red next to the two that did not.
G="$(fixture gates ADR_CHECK=\"block\")" || { echo "fixture failed" >&2; exit 1; }
GM=20260101-gate
mkdir -p "$G/docs/handoffs/$GM"
{ printf -- '---\nmissao: %s\naprovacao: auto\nbranch: main\n---\n\n# Mission\n' "$GM"; } > "$G/docs/handoffs/$GM/00-missao.md"
: > "$G/docs/handoffs/$GM/01-plano.md"
{ printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n'
  printf -- '|---|---|---|---|---|\n'
  printf '| I1 | slice one | `true` → 0 | pending | — |\n'; } > "$G/docs/handoffs/$GM/checkpoint.md"

# adr_phase <fixture> <mission> — PUBLISHES ADR_OUT/ADR_RC from `sdd phase`. CALLED, never `$( )`
# at the call site for the same reason run_adr is.
sdd_at() {
  local d="$1"; shift
  ADR_OUT="$( cd "$d" && PATH="$d/.stub:$PATH" "$SDD" "$@" 2>&1 )"; ADR_RC=$?
}
assert_at() {   # assert_at <desc> <fixture> <regex> <args...>
  local desc="$1" d="$2" re="$3"; shift 3
  sdd_at "$d" "$@"
  if grep -qE "$re" <<< "$ADR_OUT"; then pass "$desc"
  else fail "$desc" "output matching /$re/" "$ADR_OUT"; fi
}
assert_at_absent() {   # the other half: rc and text are shared between branches, absence is not
  local desc="$1" d="$2" re="$3"; shift 3
  sdd_at "$d" "$@"
  if grep -qE "$re" <<< "$ADR_OUT"; then fail "$desc" "output WITHOUT /$re/" "$ADR_OUT"
  else pass "$desc"; fi
}

assert_at 'block: a mission with no adr: key stalls at PLAN' "$G" '^PLAN$' phase "$GM"
# ...and the reason NAMES the command that ends the stall. A refusal that does not is an
# instruction to hand-edit frontmatter, which is the failure the allocator exists to end — the
# same rule gate_PLAN's approval branch already carries.
assert_at 'block: ...and the reason names sdd adr new' "$G" "sdd adr new --slug" why "$GM" PLAN

sed -i 's@^aprovacao: auto@aprovacao: auto\nadr: TBD@' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'block: adr: TBD stalls at PLAN' "$G" '^PLAN$' phase "$GM"
sed -i 's@^adr: TBD@adr: <none | TBD | docs/adr/NNNN-slug.md>@' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'block: the untouched template placeholder stalls at PLAN too' "$G" '^PLAN$' phase "$GM"

sed -i 's@^adr: .*@adr: none@' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'block: adr: none derives EXEC — deciding nothing is a decision, written down' "$G" '^EXEC$' phase "$GM"

# Drift, which is the one thing EXEC asks that PLAN cannot: the ADR was on disk when the human
# approved the plan and is not on disk now.
adr_file "$G" 0001-gate.md "docs/handoffs/$GM/00-missao.md"
sed -i 's@^adr: none@adr: docs/adr/0001-gate.md@' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'block: a mission whose ADR is on disk derives EXEC' "$G" '^EXEC$' phase "$GM"
rm -f "$G/docs/adr/0001-gate.md"
assert_at 'block: ADR file removed after approval makes EXEC refuse' "$G" 'points at a file that does not exist' why "$GM" EXEC
adr_file "$G" 0001-gate.md "docs/handoffs/$GM/00-missao.md"

# The differential. Same mission, same disk, one config line apart.
sed -i 's@^adr: .*@adr: TBD@' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'block: TBD refuses, and the refusal is the ADR one' "$G" '^PLAN: adr: ' why "$GM" PLAN
sed -i 's@^ADR_CHECK="block"@ADR_CHECK="warn"@' "$G/.sdd/config.sh"
assert_at 'warn: the SAME mission derives EXEC' "$G" '^EXEC$' phase "$GM"
assert_at_absent 'warn: ...and PLAN says nothing about the adr:' "$G" '^PLAN: adr: ' why "$GM" PLAN
sed -i 's@^ADR_CHECK="warn"@ADR_CHECK="off"@' "$G/.sdd/config.sh"
sed -i '/^adr: /d' "$G/docs/handoffs/$GM/00-missao.md"
assert_at 'off: a mission with no adr: key at all derives EXEC' "$G" '^EXEC$' phase "$GM"

# A config the runner cannot read must stop the gate, not be silently treated as off.
sed -i 's@^ADR_CHECK="off"@ADR_CHECK="bogus"@' "$G/.sdd/config.sh"
assert_at 'a bogus ADR_CHECK refuses at the gate instead of degrading to off' "$G" \
  '^PLAN: ADR_CHECK=bogus is not one of off\|warn\|block' why "$GM" PLAN

# --- R27: warn leaves a trail ------------------------------------------------------------------
# Through the DETERMINISTIC dirty-tree Jidoka, which escapes before any run_phase — so this drives a
# real `sdd run` and spends nothing. The stub `claude` on PATH makes that a property of the fixture
# and not of the assertion happening to escape in time.
#
# A ledger of its own per fixture: rows from a throwaway checkout are what the judge reads as
# missions (ADR 0005), and the runner refuses to write the real one from under $TMPDIR anyway.
W="$(fixture warnrun ADR_CHECK=\"warn\")" || { echo "fixture failed" >&2; exit 1; }
WM=20260101-warn
WLEDGER="$BOX/warn-state"
mkdir -p "$WLEDGER" "$W/docs/handoffs/$WM"
{ printf -- '---\nmissao: %s\naprovacao: auto\nbranch: main\nadr: TBD\n---\n\n# Mission\n' "$WM"; } > "$W/docs/handoffs/$WM/00-missao.md"
: > "$W/docs/handoffs/$WM/01-plano.md"
( cd "$W" && git add -A && git commit -qm "mission" ) >/dev/null 2>&1
WSHA="$( cd "$W" && git rev-parse --short HEAD )"
{ printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n'
  printf -- '|---|---|---|---|---|\n'
  # The Commit cell is read VERBATIM by gate_EXEC — no backticks around the sha. With them the
  # gate reports "points at commit '`abc1234`', which does not exist" and the run escalates for
  # the wrong reason, which is how this fixture first behaved: rc 3 with no dirty-tree row at all.
  printf '| I1 | slice one | `true` → 0 | done | %s |\n' "$WSHA"; } > "$W/docs/handoffs/$WM/checkpoint.md"
: > "$W/docs/handoffs/$WM/20-handoff-exec.md"
( cd "$W" && git add -A && git commit -qm "increment" ) >/dev/null 2>&1
# TEST_CMD red over a dirty tree is the dirty-tree Jidoka: rc 3, and no session.
sed -i 's@^TEST_CMD=.*@TEST_CMD="false"@' "$W/.sdd/config.sh"
printf 'uncommitted\n' > "$W/dirty.txt"

# run_ledger <fixture> <state dir> <extra sdd args...> — PUBLISHES ADR_RC and the ledger path.
LEDGER_FILE=""
run_ledger() {
  local d="$1" st="$2"; shift 2
  rm -f "$st/autonomy-log.jsonl"
  ( cd "$d" && PATH="$d/.stub:$PATH" SDD_STATE_DIR="$st" "$STATE/fixture-kit/bin/sdd" run "$@" ) >/dev/null 2>&1
  ADR_RC=$?
  LEDGER_FILE="$st/autonomy-log.jsonl"
}
# rows_of <kind> — how many degraded rows of that kind the last run wrote
# Captured and defaulted, never `grep -c … || true` and never `… || echo 0`. On a MISSING file
# grep -c prints nothing (the empty string compared against "0" fails with a blank in the "got"
# column); on a file with no match it prints 0 AND exits 1, so an `|| echo 0` appends a SECOND
# line and the comparison sees "0\n0". Both spellings were tried here, in that order.
rows_of() {
  local n; n="$(grep -c "\"kind\":\"$1\"" "$LEDGER_FILE" 2>/dev/null)" || n=0
  printf '%s\n' "${n:-0}"
}

run_ledger "$W" "$WLEDGER" "$WM"
# THREE terms, and none of them is the assertion alone. "rc 3" passes on a run that escalated for
# any reason; "one adr-check row" passes on a run that wrote it and then never reached the Jidoka;
# "before the dirty-tree row" is what says the warning was written on the way past the gate rather
# than as part of the escalation.
if [ "$ADR_RC" = 3 ] && [ "$(rows_of adr-check)" = 1 ] && [ "$(rows_of dirty-tree)" = 1 ] \
     && [ "$(grep -n '"kind":"adr-check"' "$LEDGER_FILE" | cut -d: -f1)" -lt \
          "$(grep -n '"kind":"dirty-tree"' "$LEDGER_FILE" | cut -d: -f1)" ]; then
  pass 'warn: one degraded adr-check row per run, before the session'
else
  fail 'warn: one degraded adr-check row per run, before the session' \
    'rc 3, exactly one adr-check row, and it precedes the dirty-tree row' \
    "rc $ADR_RC, adr-check $(rows_of adr-check), dirty-tree $(rows_of dirty-tree)"
fi

# The two differentials. Same fixture, same disk: one flag apart and one config line apart, so no
# regime of the fixture satisfies them by accident and whichever side moves turns red.
run_ledger "$W" "$WLEDGER" "$WM" --dry-run
if [ "$(rows_of adr-check)" = 0 ]; then pass 'warn: --dry-run writes no adr-check row — a projection opens no session to attribute one to'
else fail 'warn: --dry-run writes no adr-check row' '0 rows' "$(rows_of adr-check)"; fi

sed -i 's@^ADR_CHECK="warn"@ADR_CHECK="off"@' "$W/.sdd/config.sh"
run_ledger "$W" "$WLEDGER" "$WM"
if [ "$ADR_RC" = 3 ] && [ "$(rows_of adr-check)" = 0 ]; then
  pass 'off writes no degraded row — the same run, the same disk, one config line apart'
else fail 'off writes no degraded row' 'rc 3 and 0 adr-check rows' "rc $ADR_RC, $(rows_of adr-check) row(s)"; fi

# --- R28: $ADR_DIR is a placeholder the RUNNER expands ------------------------------------------
# Two different claims, and check-hat.sh only makes the first: that `$ADR_DIR` is on the list of
# names a hat may use. Whether hat_expand actually SUBSTITUTES it is this file's question, and
# nothing else asks it — the planner is the only hat that declares `$ADR_DIR`, and PLAN never goes
# through run_phase, so no hat guard would ever notice. Measured: removing the substitution line
# left check-hat.sh and check-preflight.sh both green.
#
# Sourced minus the last line, like the reservation probe: this is a pure string function and a
# fixture repo would prove nothing about it that a direct call does not.
cat > "$BOX/expand-probe.sh" <<'EXPAND'
set -uo pipefail
sdd="$1"
# shellcheck disable=SC1090
source <(sed '$d' "$sdd") >/dev/null 2>&1
set +e
declare -F hat_expand >/dev/null || { echo NOFUNC; exit 3; }
HANDOFF_DIR="docs/handoffs"; MISSION="m"; TODO_FILE="TODO.md"
QA_DOCS_PATH="docs/qa"; E2E_DIR="e2e"; ADR_DIR="decisions/"
hat_expand '$ADR_DIR/**'
EXPAND
EXPANDED="$(bash "$BOX/expand-probe.sh" "$SDD" 2>/dev/null)"
# BOTH terms. "decisions/**" alone passes on a function that happens to strip the dollar; "no
# literal $ADR_DIR left" alone passes on one that deletes the placeholder altogether — which is
# the shape that would expand a hat's glob to `/**`.
if [ "$EXPANDED" = 'decisions/**' ]; then
  pass 'hat_expand substitutes $ADR_DIR, trailing slash trimmed — an unexpanded one would read as /**'
else
  fail 'hat_expand substitutes $ADR_DIR, trailing slash trimmed — an unexpanded one would read as /**' \
    'decisions/**' "${EXPANDED:-<nothing>}"
fi

# --- verdict ------------------------------------------------------------------------------------
if [ "$PROBES" -lt "$PROBE_FLOOR" ]; then
  printf '  FAIL  probe floor shrank to %d, expected at least %d — did a block stop being dispatched?\n' \
    "$PROBES" "$PROBE_FLOOR" >&2
  exit 93
fi
if [ "$fails" -eq 0 ]; then printf '  ok    adr traceability: %d probes\n' "$PROBES"; exit 0; fi
printf '  FAIL  %d probe(s) failed\n' "$fails" >&2
exit 1
