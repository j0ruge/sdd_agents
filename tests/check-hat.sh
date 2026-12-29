#!/usr/bin/env bash
# Sensor for the hat's boundary DECLARATIONS — the frontmatter of agents/sdd-*.md.
#
# Every hat carries four keys: `disallowedTools:` (tool NAMES it denies beyond HAT_DENY_BASE — a
# harness key, and the harness reads it), `permissionsDeny:` (permission RULES such as
# `Bash(git push:*)` — a kit key the runner passes on the CLI), `writes:` (globs of what the phase
# may have touched when it ends — a kit key) and `mcp:` (MCP servers it may see — a kit key; empty
# ⇒ --strict-mcp-config). The runner reads them with frontmatter() and applies them by flag
# (bin/sdd: hat_disallowed, hat_writes, hat_mcp); what this file measures is the DECLARATION,
# because a hat that declares nothing is a hat that gets everything, silently.
# Spec: docs/superpowers/specs/2026-09-03-a-fronteira-do-chapeu-design.md.
#
# Why two keys for one deny list, measured 2026-09-06 (Claude Code 2.1.263, five headless probes):
# `--agent` now honours the file's `disallowedTools:`, and the harness reads that key as tool
# names — `Bash(git push:*)` there removes `Bash` WHOLE from the session's tool list (the docs
# define the key as names plus `mcp__<server>` patterns; the rule syntax is the CLI's and the
# settings'). The first mission of the fourth window spent three TICKET sessions, US$ 3,39, in
# sessions that had no Bash at all. The same rule on the CLI flag keeps Bash and denies the push,
# so a rule lives in `permissionsDeny:` and never in `disallowedTools:`; R3 and R4 are that line.
#
# Rules, each with a selftest probe below:
#   R1  every agents/sdd-*.md carries the four keys (present; empty is a legal value)
#   R2  every `$name` in `writes:` is one of the placeholders the runner expands — an unknown one
#       would never match a path and the whole hat would read as "writes nowhere"
#   R3  every `disallowedTools:` item is a bare `Name` or an `mcp__server` / `mcp__server__*`
#       pattern — a `Name(pattern)` there strips `Name` from the session (see above), and a stray
#       quote or a bare `(` is a token the harness would neither deny nor refuse
#   R4  every `permissionsDeny:` item is `Name(pattern)` — a bare name there is a tool, not a
#       rule, and it belongs in `disallowedTools:` where the harness also enforces it
# Floor: at least 8 hats on disk, or the glob stopped matching and this sensor reads nothing.
#
# The declaration selftest exercises the reporting path through `--check <file>`.
# `tests/check-hat.sh selftest` returns 90 when a probe fails and 93 when the probe floor shrinks.
# The rename fixture exercises the runner's guard with both ends of a Git move.
#
# Usage: tests/check-hat.sh              (exit 0 = every hat declares its boundary)
#        tests/check-hat.sh --check <f>  (one file, exit 1 on any violation — the selftest's path)
#        tests/check-hat.sh selftest
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"
ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HAT_FLOOR=8
PLACEHOLDERS='HANDOFF_DIR|MISSION|TODO_FILE|QA_DOCS_PATH|E2E_DIR|ADR_DIR'
fails=0
pass() { printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { printf '  FAIL  %s\n' "$1" >&2; fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }
# That exit can land inside a probe function, before the `rm -rf "$box"` at its tail: measured on
# the health of 2026-09-25, each of the 14 mutants this sensor kills left its box in /tmp. Every box
# is registered here as well, and the EXIT trap removes whatever a stopped probe left behind.
PROBE_BOXES=()
trap 'rm -rf ${PROBE_BOXES[@]+"${PROBE_BOXES[@]}"}' EXIT

# fm_value <file> <key> — the frontmatter value, quotes stripped; prints the sentinel when absent
ABSENT='@absent@'
fm_value() {
  awk -v k="$2" -v absent="$ABSENT" '
    NR==1 && $0=="---" { inside=1; next }
    inside && $0=="---" { exit }
    inside {
      idx = index($0, ":"); if (idx == 0) next
      name = substr($0, 1, idx-1); gsub(/^[ \t]+|[ \t]+$/, "", name)
      if (name == k) { found = 1; val = substr($0, idx+1); gsub(/^[ \t]+|[ \t]+$/, "", val)
                       gsub(/^["'\'']|["'\'']$/, "", val); print val; exit }
    }
    END { if (!found) print absent }' "$1"
}

# check_file <agent file> — R1..R3 over one hat; prints one line per verdict, rc 1 on any FAIL
check_file() {
  local f="$1" name key v item bad=0
  name="$(basename "$f")"
  for key in disallowedTools permissionsDeny writes mcp; do
    v="$(fm_value "$f" "$key")"
    if [ "$v" = "$ABSENT" ]; then fail "R1 $name: no '$key:' in the frontmatter"; bad=1; fi
  done
  v="$(fm_value "$f" writes)"
  if [ "$v" != "$ABSENT" ]; then
    while IFS= read -r item; do
      [ -n "$item" ] || continue
      if ! grep -qE "^($PLACEHOLDERS)\$" <<< "$item"; then
        fail "R2 $name: writes: names '\$$item', not a placeholder the runner expands ($PLACEHOLDERS)"; bad=1
      fi
    done <<< "$(grep -oE '\$[A-Za-z_][A-Za-z0-9_]*' <<< "$v" | sed 's/^\$//' || true)"
  fi
  v="$(fm_value "$f" disallowedTools)"
  if [ "$v" != "$ABSENT" ] && [ -n "$v" ]; then
    while IFS= read -r item; do
      item="${item#"${item%%[![:space:]]*}"}"; item="${item%"${item##*[![:space:]]}"}"
      [ -n "$item" ] || continue
      if grep -qE '^[A-Za-z][A-Za-z0-9_]*\([^()"]+\)$' <<< "$item"; then
        fail "R3 $name: disallowedTools item '$item' is a permission rule — the harness reads this key as tool names and would strip '${item%%(*}' whole; move it to permissionsDeny:"; bad=1
      elif ! grep -qE '^[A-Za-z][A-Za-z0-9_]*(__\*)?$' <<< "$item"; then
        fail "R3 $name: disallowedTools item '$item' is not a tool name or an mcp__server pattern"; bad=1
      fi
    done <<< "$(tr ',' '\n' <<< "$v")"
  fi
  v="$(fm_value "$f" permissionsDeny)"
  if [ "$v" != "$ABSENT" ] && [ -n "$v" ]; then
    while IFS= read -r item; do
      item="${item#"${item%%[![:space:]]*}"}"; item="${item%"${item##*[![:space:]]}"}"
      [ -n "$item" ] || continue
      if ! grep -qE '^[A-Za-z][A-Za-z0-9_]*\([^()"]+\)$' <<< "$item"; then
        fail "R4 $name: permissionsDeny item '$item' is not Name(pattern) — a bare name is a tool and belongs in disallowedTools:"; bad=1
      fi
    done <<< "$(tr ',' '\n' <<< "$v")"
  fi
  [ "$bad" -eq 0 ] && pass "$name declares disallowedTools, permissionsDeny, writes and mcp"
  return "$bad"
}

selftest() {
  local box PROBES=0 FAILS=0
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-hat-selftest-XXXXXX")"
  trap 'rm -rf "$box"' RETURN
  # probe <description> <expected rc> <file body> [<needle>] — through --check, the reporting
  # path. The optional needle has to appear in what --check printed: a verdict alone cannot tell
  # the branch that NAMES the repair from the one that only refuses, and the R3 rule branch is
  # exactly that — drop it and `Bash(git push:*)` still fails, as "not a tool name", which sends
  # the reader to fix the spelling of the one item whose spelling is right (sabotage measured).
  probe() {
    local desc="$1" want="$2" body="$3" needle="${4-}" got out
    printf '%s\n' "$body" > "$box/sdd-probe.md"
    # Outside a mutant on purpose: this child measures the report a human reads, every rule named.
    out="$(env -u SDD_MUTANT "$ROOT/tests/check-hat.sh" --check "$box/sdd-probe.md" 2>&1)"; got=$?
    PROBES=$((PROBES + 1))
    local named=1
    if [ -n "$needle" ] && ! grep -qF -- "$needle" <<< "$out"; then named=0; fi
    if [ "$got" = "$want" ] && [ "$named" -eq 1 ]; then
      printf '  ok    %s\n' "$desc"
    else printf '  FAIL  %s (rc %s, wanted %s%s)\n' "$desc" "$got" "$want" \
           "${needle:+, and the output had to name: $needle}" >&2; FAILS=$((FAILS + 1)); fi
  }
  probe 'a hat with the four keys passes' 0 $'---\nname: x\ndisallowedTools: "Agent, Monitor"\npermissionsDeny: "Bash(git push:*), Bash(gh pr merge:*)"\nwrites: "$HANDOFF_DIR/$MISSION/**, $TODO_FILE"\nmcp: ""\n---\nbody'
  probe 'empty values are legal' 0 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R1: a hat without writes: fails' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nmcp: ""\n---\nbody'
  probe 'R1: a hat without mcp: fails' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: ""\n---\nbody'
  probe 'R1: a hat without disallowedTools: fails' 1 $'---\nname: x\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R1: a hat without permissionsDeny: fails — the key the rules moved to has to exist to be read' 1 $'---\nname: x\ndisallowedTools: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R2: a placeholder with a digit ($E2E_DIR) is read whole — a regex stopping at the digit read it as $E' 0 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: "$E2E_DIR/**"\nmcp: ""\n---\nbody'
  probe 'R2: an unknown placeholder fails' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: "$HANDOFFS/**"\nmcp: ""\n---\nbody'
  probe 'R2: $ADR_DIR is a placeholder the runner expands' 0 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: "$ADR_DIR/**"\nmcp: ""\n---\nbody'
  probe 'R3: a permission rule in disallowedTools fails — it would strip the tool whole (measured, 2.1.263)' 1 $'---\nname: x\ndisallowedTools: "Agent, Bash(git push:*)"\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R3: ...and the verdict names the repair, not a misspelling' 1 $'---\nname: x\ndisallowedTools: "Agent, Bash(git push:*)"\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody' "would strip 'Bash' whole; move it to permissionsDeny:"
  probe 'R3: an mcp__server__* pattern is a legal name' 0 $'---\nname: x\ndisallowedTools: "mcp__github, mcp__atlassian__*"\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R3: a stray quote in a deny item fails' 1 $'---\nname: x\ndisallowedTools: "Agent, \\"Monitor"\npermissionsDeny: ""\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R4: a bare name in permissionsDeny fails — a tool is not a rule' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: "Bash(git push:*), Agent"\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R4: a bare pattern without a tool name fails' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: "(git push:*)"\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'R4: a stray quote in a rule fails' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: "\\"Bash(git push:*)"\nwrites: ""\nmcp: ""\n---\nbody'
  probe 'negative control: a key AFTER the closing --- is body, not frontmatter' 1 $'---\nname: x\ndisallowedTools: ""\npermissionsDeny: ""\nwrites: ""\n---\nmcp: ""'
  if [ "$PROBES" -lt 17 ]; then printf '  probe floor shrank: %d < 17\n' "$PROBES" >&2; return 93; fi
  [ "$FAILS" -eq 0 ] || return 90
  printf '  ok    check-hat selftest: %d probes\n' "$PROBES"
}

# --- sdd boot: the boot prompt is an artifact, so it is asserted like one -----------------------
# Until 20260904-a-dieta-de-contexto `boot_prompt()` had ONE caller (`run_phase`), so the only way
# to see what a phase is told was to spend a session, and the only way to assert on it was to
# rebuild the prompt by hand — the fixture-from-memory that CLAUDE.md forbids and that has already
# cost this kit three gate bugs. `sdd boot` made the real thing readable, and these probes read it.
boot_probes() {
  local box out out2 mdir
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-boot-XXXXXX")"
  PROBE_BOXES+=("$box")
  mdir="$box/docs/handoffs/20260101-n"
  mkdir -p "$mdir" "$box/.sdd"
  ( cd "$box" && git init -q -b main . ) >/dev/null 2>&1
  printf 'PROJECT_NAME="n"\nDEFAULT_BRANCH="main"\nTEST_CMD="true"\nHANDOFF_DIR="docs/handoffs"\n' > "$box/.sdd/config.sh"
  : > "$mdir/00-missao.md"; : > "$mdir/01-plano.md"
  printf '| ID | Incremento | Check | Status | Commit |\n' > "$mdir/checkpoint.md"
  awk 'BEGIN{for(i=1;i<=30;i++) printf "- 2026-01-01 · I%d · NOTA_NUMERO_%02d\n", i, i}' > "$mdir/checkpoint-notas.md"
  out="$( cd "$box" && SDD_HOME="$ROOT" "$ROOT/bin/sdd" boot 20260101-n EXEC 2>&1 )" || true

  # BOTH terms, and neither alone is the assertion. "Ten notes" alone passes on a boot that inlines
  # the FIRST ten — the wrong end, and the one a tail written as `head` would give. "Not the first"
  # alone passes on a boot that inlines nothing at all.
  if [ "$(grep -c 'NOTA_NUMERO_' <<< "$out")" = 10 ] && grep -q 'NOTA_NUMERO_30' <<< "$out" \
       && ! grep -q 'NOTA_NUMERO_01' <<< "$out"; then pass "boot: exactly the last 10 notes are inlined, and not the first"
  else fail "boot: wanted 10 notes ending at 30 — got $(grep -c 'NOTA_NUMERO_' <<< "$out"), first present: $(grep -q 'NOTA_NUMERO_01' <<< "$out" && echo yes || echo no)"; fi
  if grep -q 'Do NOT read' <<< "$out"; then pass "boot: and the session is told not to open the notes file"
  else fail "boot: the do-not-read instruction is missing — inlining without it just adds a second copy"; fi

  # The differential, and the bug it was written against: the qualifier on item 3 was
  # unconditional for one commit, which made the prompt tell EVERY mission in flight that its notes
  # had moved while they sat in the very file item 3 sends it to read. A mission from before the
  # split has to come out of here indistinguishable from what it got yesterday.
  rm -f "$mdir/checkpoint-notas.md"
  out2="$( cd "$box" && SDD_HOME="$ROOT" "$ROOT/bin/sdd" boot 20260101-n EXEC 2>&1 )" || true
  if grep -qE '^  3\..*NOT in it' <<< "$out" && ! grep -qE '^  3\.' <<< "$(grep 'NOT in it' <<< "$out2")"; then
    pass "boot: item 3 claims the notes moved only when they did — a pre-split mission is not lied to"
  else fail "boot: item 3 qualifier is not conditional on the notes file"; fi
  # One grep and one alternation, not two greps joined by `||`: RULE 1 of check-pipefail.sh reads
  # the second `|` of a logical or as a pipe into `grep -q` and refuses the line. Declared limit,
  # written in that sensor's header — the shape below is the one the rule was built for anyway.
  if grep -qE 'NOTA_NUMERO_|Do NOT read' <<< "$out2"; then
    fail "boot: a pre-split mission got a notes block it has no file for"
  else pass "boot: and a pre-split mission gets no notes block at all"; fi
  # --- item 4: the runner resolves the handoff and inlines two sections of it ---
  # Three terms, and none of them is the assertion alone. "Names the file" alone passes on a boot
  # that names it and then inlines the whole thing; "inlines the TL;DR" alone passes on a boot that
  # inlines everything; "does not carry the ignored section" alone passes on a boot that inlines
  # nothing at all. The mutants BOOT_handoff_not_named and BOOT_handoff_whole_file both survived a
  # suite that had only the first two ideas in it.
  local out4
  { printf '## TL;DR\n\nINLINED_MARKER\n\n## Evidence\n\nNOT_INLINED_MARKER\n'; } \
    > "$mdir/20-handoff-exec.md"
  out4="$( cd "$box" && SDD_HOME="$ROOT" "$ROOT/bin/sdd" boot 20260101-n EXEC 2>&1 )" || true
  if grep -q '20-handoff-exec.md' <<< "$out4"; then pass "boot: item 4 names the handoff instead of leaving the session to find it"
  else fail "boot: the handoff is not named in the prompt"; fi
  if grep -q 'INLINED_MARKER' <<< "$out4"; then pass "boot: and inlines its TL;DR"
  else fail "boot: the TL;DR is not inlined"; fi
  if grep -q 'NOT_INLINED_MARKER' <<< "$out4"; then fail "boot: the whole handoff was inlined — the rest of the file is evidence, not boot"
  else pass "boot: and carries none of the sections it only points at"; fi

  # --- item 6: the templates of THIS phase, not the directory ---
  # Differential across two phases of the same mission, which is the only shape that separates
  # "names the phase's templates" from "names a fixed subset" or "names them all": the file each
  # one must have is the file the other must not.
  local out5
  out5="$( cd "$box" && SDD_HOME="$ROOT" "$ROOT/bin/sdd" boot 20260101-n REVIEW 2>&1 )" || true
  # The first term is not decoration: the fallback arm names the DIRECTORY and lists nothing, so
  # "review.md is absent" is true there too — the mutant BOOT_templates_whole_dir escaped a probe
  # that had only the absence in it. What separates the two worlds is that item 6 NAMES files.
  if grep -q 'templates this phase writes from' <<< "$out4" && grep -q 'checkpoint\.md' <<< "$out4" \
       && ! grep -q 'review\.md' <<< "$out4"; then pass "boot: item 6 names the EXEC templates and not the reviewer's"
  else fail "boot: EXEC item 6 is wrong — named: $(grep -c 'this phase writes from' <<< "$out4"), review.md: $(grep -c 'review\.md' <<< "$out4")"; fi
  if grep -q 'templates this phase writes from' <<< "$out5" && grep -q 'review\.md' <<< "$out5" \
       && ! grep -q 'pr-body\.md' <<< "$out5"; then pass "boot: and the REVIEW templates and not the publisher's"
  else fail "boot: REVIEW item 6 is wrong — named: $(grep -c 'this phase writes from' <<< "$out5"), pr-body.md: $(grep -c 'pr-body\.md' <<< "$out5")"; fi
  local qa_boot qa_rc=0
  qa_boot="$( cd "$box" && SDD_HOME="$ROOT" "$ROOT/bin/sdd" boot 20260101-n QA 2>&1 )" || qa_rc=$?
  if [ "$qa_rc" -eq 0 ] && grep -qF 'commit e2e specs for browser journey defects' <<< "$qa_boot" \
     && grep -qF 'give a fixable logic defect to the executor as an F<n>' <<< "$qa_boot" \
     && ! grep -qF 'a confirmed finding becomes an e2e spec' <<< "$qa_boot"; then
    pass "boot: QA close distinguishes browser journey specs from logic fixes"
  else
    fail "boot: QA close did not produce the browser journey and logic instructions with rc 0 (rc $qa_rc)"
  fi
  rm -rf "$box"
}

# --- the executor and the Agent tool ------------------------------------------------------------
# `Agent` is deliberately NOT in HAT_DENY_BASE, and the reason is a single hat: the reviewer's
# codereview skill dispatches subagents. The executor's prompt used to ask for them too, and
# `sdd census` measured `Agent=0` across 27 EXEC sessions of two missions — the phrase came out in
# 20260904-a-dieta-de-contexto and the executor now denies the tool by name.
#
# Differential on purpose. "The executor denies Agent" alone would stay green if someone closed the
# hole by putting Agent into HAT_DENY_BASE, which is the one fix that silently breaks the reviewer;
# "the reviewer allows Agent" alone would stay green if the executor's line rotted away. Only the
# pair says what the design actually is. The catalogue cannot reach either half — it sabotages
# bin/sdd and this lives in agents/*.md — so this probe is the whole sensor, and that limit is
# declared here rather than left silent. It covers every probe of this function, the two text
# probes of the executor added in 20261004-lote-4-a-catraca-zera included: each was proved by a
# sabotage pass over agents/sdd-executor.md, recorded in that mission's plan, not by the catalogue.
executor_agent_probes() {
  local ex="$ROOT/agents/sdd-executor.md" rv="$ROOT/agents/sdd-reviewer.md"
  if grep -qE '^disallowedTools:.*(^|[ ,"])Agent([,"]|$)' "$ex"; then pass "hat: the executor denies Agent — the census measured 0 uses in 27 EXEC sessions"
  else fail "hat: sdd-executor no longer denies Agent"; fi
  if grep -qE '^disallowedTools:.*(^|[ ,"])Agent([,"]|$)' "$rv"; then fail "hat: sdd-reviewer denies Agent — its codereview skill dispatches subagents and would break"
  else pass "hat: and the reviewer still may use it, which is why Agent is not in HAT_DENY_BASE"; fi
  if grep -qi 'subagent' "$ex"; then fail "hat: the executor prompt still asks for subagents while the tool is denied"
  else pass "hat: and the executor prompt no longer asks for what it cannot do"; fi
  # Issue 180: gate_EXEC reads 7–64 hex digits in the Commit cell, so an act outside git (an e-mail,
  # a KB page) needs a RECORD commit to point at; issue 218: a step after the merge or inside an
  # external window is not a row the executor can close. Both halves, because the planner is told
  # the same and the executor is who meets the legacy row the planner wrote before the rule.
  if grep -qF 'record-<ID>.md' "$ex" && grep -qF 'open questions for the human' "$ex"; then
    pass "hat: the executor commits a record for an act outside git, and hands a step it cannot close to the human"
  else fail "hat: sdd-executor no longer says how an act outside git reaches the Commit cell, or where a step it cannot close goes"; fi
  # Issue 194: the Red of an R<n> proves the finding, not the fix, and at least eight findings of
  # four missions were opened by the fix of the round before (3 code in this kit, 5 prose in
  # sales_quote). The step is read as a BLOCK, from its numbered heading to the next one, and each
  # of its three parts has to be inside it: the R<n> scope ON THE HEADING (the block names R<n>
  # again in its prose sentence, so a block-wide grep answered for a step that lost its scope —
  # sabotage measured), the sabotage note in checkpoint-notas.md (a name the file also uses in its
  # section 5, so a whole-file grep would answer for a step that lost it), and the re-read of the
  # whole paragraph for an R<n> of prose.
  local sab
  sab="$(awk '/^[0-9]+\. \*\*Sabotage/ { on = 1; print; next } on && /^[0-9]+\. \*\*/ { on = 0 } on' "$ex")"
  if grep -qF 'only in an `R<n>`' <<< "${sab%%$'\n'*}" && grep -qF 'checkpoint-notas.md' <<< "$sab" \
     && grep -qF 'whole paragraph' <<< "$sab"; then
    pass "hat: the executor sabotages the new line of an R<n>, notes it, and re-reads the paragraph of a prose fix"
  else fail "hat: sdd-executor lost the sabotage step of an R<n> (its scope, its note in checkpoint-notas.md, or the prose re-read)"; fi
  # Codex on sales_quote#416 (2026-10-07): the sabotage step came BEFORE the refactor, so a refactor
  # that rewrote the fix's lines committed code no sabotage had degraded. The order is read from the
  # numbered headings of the TDD section — Refactor, then Sabotage, then Commit — and the scope is read
  # from the IMPERATIVE, not from a slogan beside it (Codex on #243: "each line the fix added" left out
  # the lines the refactor changed and the ones the diff deletes, under a sentence that promised the
  # whole commit): every line the final diff adds or changes, and every line it deletes, put back.
  local nref nsab ncom
  nref="$(awk '/^[0-9]+\. \*\*Refactor/ { print NR; exit }' "$ex")"
  nsab="$(awk '/^[0-9]+\. \*\*Sabotage/ { print NR; exit }' "$ex")"
  ncom="$(awk '/^[0-9]+\. \*\*Commit/ { print NR; exit }' "$ex")"
  if [ -n "$nref" ] && [ -n "$nsab" ] && [ -n "$ncom" ] && [ "$nref" -lt "$nsab" ] && [ "$nsab" -lt "$ncom" ] \
     && grep -qF 'each line the final diff adds or changes' <<< "$sab" && grep -qF 'each line it deletes' <<< "$sab"; then
    pass "hat: the executor sabotages an R<n> after the refactor, every line the final diff adds, changes or deletes"
  else fail "hat: sdd-executor sabotages an R<n> before its refactor, or no longer every line the final diff adds, changes or deletes (Codex on sales_quote#416 and #243)"; fi
  # The TODO.md item on sabotage with no ceiling (dotp-remake 3.5c, 2026-10-31): the mutant M224
  # put the .NET engine in an endless decision loop, and the SIGKILL of exit 137 took the sabotage
  # script before its restore (the backup left, the mutant applied in the tree), the EXEC session and
  # the whole sdd run. That mission sabotaged its I<n> too (a mutant table per increment), so the
  # fence is a subsection of § 3 of its own, scoped to every sabotage the session runs, read as a
  # BLOCK from its heading to the next heading; step 4 points to it. Each ceiling is read on its
  # bullet, not as a word anywhere in the block (the verdict sentence also says "timeout" and
  # "memory ceiling"), and the memory ceiling carries examples of more than one stack, so a text that
  # only knows .NET reads red. An overrun is a KILLED mutant here, and the kit's own catalogue reads a
  # deadline as inconclusive (docs/failure-modes.md, "A suite step timed out"): there a slow machine
  # could buy a point; here the unmutated code passes under the same ceilings first, so an overrun is
  # the mutant's. The catalogue cannot reach these probes — the limit of this function, declared above.
  local s3 fence
  s3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$ex")"
  fence="$(awk '/^### Every sabotage run/ { on = 1; print; next } on && /^#/ { on = 0 } on' <<< "$s3")"
  if [ -n "$fence" ] && grep -qF 'not only the `R<n>` of step 4' <<< "$fence" \
     && grep -qE '^- \*\*its own process group\*\*' <<< "$fence" && grep -qE '^- \*\*a timeout\*\*' <<< "$fence" \
     && grep -qE '^- \*\*a memory ceiling the stack obeys\*\*' <<< "$fence" \
     && grep -qF 'DOTNET_GCHeapHardLimit' <<< "$fence" && grep -qF 'ulimit -v' <<< "$fence" \
     && grep -qF 'MemoryMax=' <<< "$fence" && grep -qF '*Every sabotage run has a ceiling*' <<< "$sab"; then
    pass "hat: the executor fences every sabotage run, not only an R<n>'s: its own process group, a timeout, a memory ceiling the stack obeys"
  else fail "hat: sdd-executor no longer fences every sabotage run (the scope beyond the R<n>, the process group, the timeout, or the memory ceiling with examples of more than one stack), or step 4 no longer points to the fence"; fi
  if grep -qF 'the **unmutated** code under the same ceilings' <<< "$fence" \
     && grep -qF 'counts as a killed mutant' <<< "$fence" \
     && grep -qF 'never depends on the child ending well' <<< "$fence" \
     && grep -qF '`finally`' <<< "$fence" && grep -qF '`trap … EXIT`' <<< "$fence"; then
    pass "hat: and an overrun counts as a killed mutant after an unmutated run under the same ceilings, and the restore never waits on the child"
  else fail "hat: sdd-executor no longer counts an overrun as a killed mutant (after the unmutated run under the same ceilings), or the restore depends on the child ending well again (a finally or a trap of the process that applied the mutant)"; fi
  # The review of the whole branch (item H, read by the hat): the paragraph on what an earlier
  # session left sat in § 3, after § 2 had already run TEST_CMD and called a red an earlier
  # increment's. The mutant a dead session left applied (dotp-remake 3.5c) makes TEST_CMD red, so
  # the paragraph is read in § 2, above that line, once in the file, and says such a red is not an
  # earlier increment's; what else the session found goes in checkpoint-notas.md, since only the
  # last increment writes the handoff. Read as a BLOCK, from its bold lead to the next blank line.
  local s2 left nleft ntest
  s2="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$ex")"
  left="$(awk '/^\*\*What an earlier session left/ { on = 1 } on && /^$/ { exit } on' <<< "$s2")"
  nleft="$(awk '/^\*\*What an earlier session left/ { print NR; exit }' <<< "$s2")"
  ntest="$(awk '/^Before touching anything, run `TEST_CMD`/ { print NR; exit }' <<< "$s2")"
  if [ -n "$left" ] && [ -n "$nleft" ] && [ -n "$ntest" ] && [ "$nleft" -lt "$ntest" ] \
     && [ "$(grep -c '^\*\*What an earlier session left' "$ex")" -eq 1 ] \
     && grep -qF 'is not an earlier increment' <<< "$left" && grep -qF 'checkpoint-notas.md' <<< "$left"; then
    pass "hat: the executor reads what an earlier session left before TEST_CMD, and a red the leftovers explain is not an earlier increment's"
  else fail "hat: sdd-executor reads what an earlier session left after TEST_CMD, calls a red the leftovers explain an earlier increment's, or no longer says where the finding goes before the last increment"; fi
  # The runner tells the session when it has just run the suite green on this commit
  # (green_suite_note). Read as a BLOCK, from the TEST_CMD line to the list under it: a hat that
  # still orders the run unconditionally beats the boot, and one that waives it without the two
  # conditions waives it over an edited tree.
  local base
  base="$(awk '/^Before touching anything, run `TEST_CMD`/ { on = 1 } on && /^- / { exit } on' <<< "$s2")"
  if grep -qF 'already ran green on this commit' <<< "$base" && grep -qF 'while the check it gives beside it holds' <<< "$base" \
     && grep -qF 'that run is this baseline' <<< "$base"; then
    pass "hat: the executor takes the green suite the boot names as its baseline, on the same commit with nothing uncommitted"
  else fail "hat: sdd-executor runs the suite the boot already names green, or waives it without checking the commit and the clean tree"; fi
  # The review of PR #391 (CodeRabbit): the same block said "undo what you did not write", with a
  # half-written file among the leftovers. While an increment is pending, gate_EXEC answers before
  # it looks at the tree, so a session opens over an uncommitted edit of the human's and was told to
  # throw it away, and uncommitted work has no other copy: the KAIZEN_LOG.md entry of 2026-08-14 on
  # the sensor of the sensor measured a `git checkout` that undid a sabotage and took the whole
  # implementation with it. Only a mutant its `.bak` confirms goes back, by `cp`; every other change
  # stays where it is, and a red one of them explains stops the line.
  if [ -n "$left" ] && grep -qF 'diff <file>.bak <file>' <<< "$left" \
     && grep -qF 'cp <file>.bak <file> && rm <file>.bak' <<< "$left" && grep -qF 'stays exactly as it is' <<< "$left" \
     && grep -qF 'never `git restore`' <<< "$left" && grep -qF 'mark your increment `blocked`' <<< "$left" \
     && ! grep -qF 'undo what you did not write' <<< "$left"; then
    pass "hat: the executor puts back only a mutant its .bak confirms, leaves every other change it did not write in place, and stops on a red one of them explains"
  else fail "hat: sdd-executor puts back a leftover no .bak confirms, tells the session to undo uncommitted changes whose owner it cannot tell, or no longer stops the line on a red one of them explains"; fi
  # L1 item D (TODO.md): an executor run as a subagent of a relay closed the last increment and came
  # back without 20-handoff-exec.md, and outside the runner no gate says so. Section 5 makes section 6
  # part of the same increment; section 7 makes the answer say whether the handoff was written.
  local s5 s7
  s5="$(awk '/^## 5\. /{s=1; next} s && /^## /{s=0} s' "$ex")"
  s7="$(awk '/^## 7\. /{s=1; next} s && /^## /{s=0} s' "$ex")"
  if grep -qF 'part of this same increment' <<< "$s5" && grep -qF '20-handoff-exec.md' <<< "$s5" \
     && grep -qF 'whether `20-handoff-exec.md` was written' <<< "$s7"; then
    pass "hat: the executor writes 20-handoff-exec.md in the increment that leaves no row pending, and its answer says whether it did"
  else fail "hat: sdd-executor no longer makes the handoff part of the increment that leaves no row pending, or its answer no longer says whether it was written"; fi
  # L1 item E (TODO.md): a mutant put back with mv keeps the old mtime, an incremental build (MSBuild,
  # make) does not recompile, and the unmutated run after it measures the last mutant's binary.
  if grep -qF 'cp <file>.bak <file> && rm <file>.bak' "$ex" && grep -qF 'keeps the old mtime' "$ex" \
     && ! grep -qF 'mv <file>.bak <file>' "$ex"; then
    pass "hat: the executor restores a mutant with cp and rm, so an incremental build sees a new mtime"
  else fail "hat: sdd-executor restores a mutant with mv, which keeps the old mtime, or no longer says why cp"; fi
}

# One hat promised a measurement nobody makes, and another was silent where its boundary needed a
# sentence; the next session reads a hat's promise as a fact and its silence as permission. Asserted
# HERE because neither half lives in bin/sdd, so the catalogue cannot reach it — the same limit as
# executor_agent_probes, declared the same way; the sabotage pass that proves each probe is in the
# plan of 20261004-lote-4-a-catraca-zera.
#   - issue 178: sdd-ticket said the runner confirms the issue "through acli"; gate_TICKET reads
#     10-ticket.md and never asks Jira (its own comment says why). Refuted on the sentence that
#     makes the runner or the gate the subject of acli — the hat legitimately names `acli
#     --from-json`, the skill's tool, and the `gate:` evidence key of 10-ticket.md carries the
#     skill's own read-back — and asserted on what the gate does, so dropping both passes nothing.
#   - issue 135: a drifted code comment has an owner — R<n>, a proposed-text row, or the TODO file —
#     and it is never the DOCS phase's own edit, which hat_guard_check would stop as hat-crossed.
hat_promise_probes() {
  local tk="$ROOT/agents/sdd-ticket.md" dc="$ROOT/agents/sdd-docs.md"
  if grep -qiE '(the runner|the gate|gate_TICKET)[^.]*acli' "$tk" || ! grep -qF 'never asks Jira' "$tk"; then
    fail "hat: sdd-ticket promises a Jira check the gate does not make, or no longer says that gate_TICKET reads only 10-ticket.md"
  else pass "hat: the ticket hat promises no Jira check the gate does not make"; fi
  if grep -qF 'A comment in the code belongs to the code' "$dc" && grep -qE 'R<n>.*batch' "$dc"; then
    pass "hat: the docs hat leaves a code comment to the code's own phase (R<n>, a proposed-text row, or the TODO file)"
  else fail "hat: sdd-docs no longer says who owns a drifted code comment"; fi
  # D17 of 20261012-a-rota-da-qa: resolve_mission refuses a mission id outside the grammar, so the
  # two places that name a new mission say it — the planner that writes the directory and the
  # command that delegates to it. The literal regex is what both carry.
  local pl="$ROOT/agents/sdd-planner.md" sp="$ROOT/commands/sdd-plan.md"
  if grep -qF '^[0-9]{8}-[a-z0-9-]+$' "$pl" && grep -qF '^[0-9]{8}-[a-z0-9-]+$' "$sp"; then
    pass "hat: the planner names the mission id grammar, and so does /sdd-plan"
  else fail "hat: sdd-planner or /sdd-plan no longer names the mission id grammar the runner refuses outside of"; fi
  # D20 adapted by D23: the planner writes K8 ✗ as the key (§ 3), and knows that naming the base
  # branch with the key present and not `skipped` is a pair gate_PLAN refuses (§ 8). Read by section.
  local p3 p8
  p3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$pl")"
  p8="$(awk '/^## 8\. /{s=1; next} s && /^## /{s=0} s' "$pl")"
  if grep -qF '`kaizen_log: skipped` in the frontmatter of `00-missao.md`; the K8 row alone dispenses nothing' <<< "$p3" \
     && grep -qF 'Naming the base branch itself (the `DEFAULT_BRANCH` of the target) is a decision too, and passes, unless' <<< "$p8" \
     && grep -qF '`kaizen_log: skipped` with the human, or give the mission its own branch' <<< "$p8"; then
    pass "hat: the planner knows a mission on the base branch cannot promise K8, and writes K8 ✗ as kaizen_log: skipped"
  else fail "hat: sdd-planner no longer writes K8 ✗ as kaizen_log: skipped, or no longer knows a mission on the base branch cannot promise K8"; fi
  # ADR 0018 §4 (D7, D16, D23): gate_DOCS demands the KAIZEN_LOG entry unless the plan's frontmatter
  # says `kaizen_log: skipped`, and the entry is a block with its own `## ` citing the whole id. The
  # hat reads the key in its § 3 table row; L4 marked the entry n/a over a K8 that promised it.
  local d3 d3row
  d3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$dc")"
  d3row="$(grep -E '^\| `KAIZEN_LOG\.md` \|' <<< "$d3" || true)"
  if grep -qF 'kaizen_log: skipped' <<< "$d3row" \
     && grep -qF 'opens with its own `## ` heading' <<< "$d3" \
     && grep -qF "cites the mission's id" <<< "$d3"; then
    pass "hat: the docs hat reads kaizen_log of the plan before it marks KAIZEN_LOG, and writes the entry as a block citing the id"
  else fail "hat: sdd-docs no longer reads kaizen_log of the plan before it marks KAIZEN_LOG, or no longer says the entry opens with its own heading and cites the whole id"; fi
  # ADR 0018 §1: the plan declares `qa: skipped` and the runner sends the phase straight to this
  # hat, with an interface; the hat CONFIRMS the declaration against the real diff and stops the line
  # with `blocked` when the diff reaches the user. The remedy names the handoff's removal: a blocked
  # handoff left in place is re-read by gate_QA, escalates after each session, and costs two more
  # launches before the close that rewrites it (Codex on PR #247). Read by § 2, the section the
  # runner's route leads to, so the paragraph moved elsewhere reads red.
  local qa="$ROOT/agents/sdd-qa.md" qs
  qs="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$qa")"
  if grep -qF 'When the plan declares `qa: skipped`' <<< "$qs" \
     && grep -qF 'status: blocked' <<< "$qs" \
     && grep -qF 'git mv --' <<< "$qs" \
     && grep -qF '29-qa-refutada-<sha>.md' <<< "$qs"; then
    pass "hat: sdd-qa confirms a declared qa: skipped against the diff, and blocks with the whole remedy when it reaches the user"
  else fail "hat: sdd-qa lost the blocked verdict or the command that archives the refuted handoff"; fi
  # ADR 0018 §2: after a done F<n> the runner routes the retest (QA:exec, then QA:close). Before the
  # route, the hat improvised it by calling the qa-* skills through the Skill tool, five times in
  # 2026-10; the sentence that forbids it lives in § 4, where the F<n> is born, read by section.
  local q4
  q4="$(awk '/^## 4\. /{s=1; next} s && /^## /{s=0} s' "$qa")"
  if grep -qF 'the runner sends the QA back to `qa-execution`' <<< "$q4" \
     && grep -qF 'this session never invokes the `qa-*` skills, not even through' <<< "$q4"; then
    pass "hat: sdd-qa leaves the retest to the runner and never invokes the qa-* skills itself"
  else fail "hat: sdd-qa no longer leaves the retest to the runner, or may invoke the qa-* skills itself"; fi
  # Item (f) of 20261012-a-rota-da-qa: the spec of a bug no agent here closes (`Closable by: human`
  # or `deferred`) used to stay red, take E2E_CMD down in gate_QA and spend QA_MAX_ITER on a bug
  # nobody could fix; L3 of sales_quote used test.fail() called after the preconditions, so a broken
  # setup still fails. Read in § 3, where the spec is born.
  local q3
  q3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$qa")"
  if grep -qF 'test.fail()' <<< "$q3" && grep -qF 'after the preconditions' <<< "$q3"; then
    pass "hat: sdd-qa writes the spec of a bug no agent closes with test.fail() after its preconditions"
  else fail "hat: sdd-qa no longer says how the spec of a bug no agent closes stays a sensor without taking E2E_CMD down (test.fail() after the preconditions)"; fi

  # Test ownership follows the defect. A browser can expose a logic failure, and the QA hat
  # also handles terminal journeys without an E2E suite.
  if grep -qF 'The executor writes the regression test in the TEST_CMD suite' <<< "$q3" \
     && grep -qF 'A logic failure found in a browser follows the same route' <<< "$q3" \
     && grep -qF 'confirmed defect of a browser journey' <<< "$q3" \
     && [ "$(fm_value "$qa" writes)" = '$HANDOFF_DIR/$MISSION/**, $QA_DOCS_PATH/**, $E2E_DIR/**' ]; then
    pass "hat: QA keeps browser journey specs and sends logic regression tests to the executor"
  else
    fail "hat: QA lost the distinction between browser specs and executor-owned logic tests or changed its write boundary"
  fi

  local ex_start ex_tdd
  ex_start="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$ROOT/agents/sdd-executor.md")"
  ex_tdd="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$ROOT/agents/sdd-executor.md")"
  if grep -qF 'For a feature increment, test the behavior in its Check' <<< "$ex_tdd" \
     && grep -qF 'For a defect fix, use the recorded reproduction' <<< "$ex_tdd"; then
    pass "hat: the executor uses the planned behavior for Red on a feature and the reproduction on a fix"
  else
    fail "hat: the executor does not distinguish a feature Check from a defect reproduction in Red"
  fi
  if grep -qF 'When no BUG record exists, including in a project with an interface' <<< "$q4" \
     && grep -qF 'entry labeled with its F<n> ID in `30-handoff-qa.md`' <<< "$q4" \
     && grep -qF 'command, input, observed result and expected result' <<< "$q4" \
     && grep -qF 'read the matching F<n> entry in 30-handoff-qa.md' <<< "$ex_start" \
     && grep -qF 'Use the BUG record named by the increment when it points to one.' <<< "$ex_start" \
     && ! grep -qF 'the bug is in the registry file the execution notes name' <<< "$ex_start"; then
    pass "hat: the logic fix carries a matching F increment and a reproducible handoff or registry entry"
  else
    fail "hat: QA and EXEC disagree on the record of a reproducible F increment"
  fi

  if grep -qF 'The Check **must** include both things' <<< "$q4" \
     && grep -qF 'Without an interface, the runner returns to `QA:close`' <<< "$q4" \
     && grep -qF 'repeat the affected terminal journey' <<< "$q4"; then
    pass "hat: a logic fix keeps regression and journey checks and returns terminal QA to its handoff"
  else
    fail "hat: a logic fix lost the regression and journey checks or the terminal QA retest"
  fi
}

# Each approval and publication path must reach the same recipe at the point where it acts.
docker_plan_probes() {
  local link='plan-only.md#docker-checks-in-codex' approval plan worker run publisher merge recipe
  approval="$(awk '/^## When the artifacts exist/{s=1; next} s && /^## /{exit} s' "$ROOT/commands/sdd-plan.md")"
  plan="$(awk '/^## 6\. Close the PLAN-AUTO gate/{s=1; next} s && /^## /{exit} s' "$ROOT/agents/sdd-planner.md")"
  worker="$(awk '/^### `approve`$/{s=1; next} s && /^### /{exit} s' "$ROOT/commands/sdd-worker.md")"
  run="$(awk '/^### `run`$/{s=1; next} s && /^### /{exit} s' "$ROOT/commands/sdd-worker.md")"
  merge="$(awk '/^### `merge`$/{s=1; next} s && /^### /{exit} s' "$ROOT/commands/sdd-worker.md")"
  publisher="$(awk '/^### 2\. Check before pushing/{s=1; next} s && /^### /{exit} s' "$ROOT/agents/sdd-publisher.md")"
  recipe="$(awk '/^### Docker checks in Codex$/{s=1; next} s && /^### /{exit} s' "$ROOT/docs/plan-only.md")"
  if grep -qF "$link" <<< "$approval" && grep -qF 'before accepting the plan' <<< "$approval" \
     && grep -qF "$link" <<< "$plan" && grep -qF 'leave approval empty' <<< "$plan" \
     && grep -qF 'measure and record the results before approval' <<< "$plan" \
     && grep -qF "$link" <<< "$worker" && grep -qF 'Before calling `sdd approve`' <<< "$worker" \
     && grep -qF "$link" <<< "$run" && grep -qF 'verify the chosen environment before launching' <<< "$run" \
     && grep -qF 'timeout 5s docker version' <<< "$recipe" \
     && grep -qF -- '--sandbox-check "$docker_probe"' <<< "$recipe"; then
    pass 'docker plan: Codex approval and run use the same bounded host and sandbox probes'
  else
    fail 'docker plan: Codex approval or run lacks the bounded Docker readiness check'
  fi
  if grep -qF "$link" <<< "$publisher" && grep -qF "$link" <<< "$merge" \
     && grep -qF 'Record the host integration run and the sandbox gate on the same SHA' <<< "$publisher" \
     && grep -qF 'Recheck both when the head changes' <<< "$publisher" \
     && grep -qF 'verify the same-head evidence' <<< "$merge" && grep -qF 'Return to publication' <<< "$merge" \
     && grep -qF 'same SHA' <<< "$recipe" && grep -qF '`local/ci`' <<< "$recipe" \
     && grep -qF 'each new PR head' <<< "$recipe"; then
    pass 'docker plan: host-only integration and TEST_CMD are checked together before success or merge'
  else
    fail 'docker plan: publisher or merge lacks same-head proof for host-only integration'
  fi
}

# --- /sdd-plan: the approval is the human's answer to a YES/NO question -------------------------
# The human asked for it in the grill of 20261004-lote-4-a-catraca-zera: approving a plan used to
# mean reading "sdd approve <mission>" off the screen and typing it. `sdd approve` reads its `y`
# from stdin and cannot tell who typed it, so the guarantee lives in the command's prose, and this
# probe is the whole sensor for it: the catalogue sabotages bin/sdd, never commands/*.md. It reads
# the section, not the file, so a rule moved out of "When the artifacts exist" is a rule lost.
command_approval_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" sec
  sec="$(awk '/^## When the artifacts exist/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  # The plan is SHOWN before the question (CodeRabbit review of PR #222): a YES to a plan nobody put
  # in front of the human approves what the relay summarised, not what the gates will run.
  if grep -qF 'first show the human what they are approving' <<< "$sec" \
     && grep -q 'AskUserQuestion' <<< "$sec" \
     && grep -qE '^ *- \*\*YES\*\* .*sdd approve <mission>' <<< "$sec" \
     && grep -qE '^ *- \*\*NO\*\*' <<< "$sec" \
     && grep -qF "Only the human's answer to that question approves" <<< "$sec"; then
    pass "command: /sdd-plan asks the human YES or NO before it runs sdd approve"
  else
    fail "command: /sdd-plan no longer shows the plan and asks YES or NO before sdd approve, or lost the rule that only the human's answer approves"
  fi
  # Lote 7 (D4, D5 (h), D8, D22, items (a) and (b) of 20261012-a-rota-da-qa). The human asked to READ
  # the plan before the YES/NO, rendered like a superpowers plan; the re-run of --check/--red is
  # what caught the stale red measurement of L4, and the question covers the all-met case.
  # D22's recipe is executed against fixtures in test_planner_contract.py. This probe still
  # checks that the relay runs it before accepting the plan and renders the resulting count.
  # `--red <checkpoint>` and not a bare `--red`: the section names the flag in other sentences, and
  # the sabotage pass measured a bare match surviving the removal of the command itself.
  if grep -qF 'check-checkpoint.sh --check <checkpoint>' <<< "$sec" \
     && grep -qF -- '`--red <checkpoint>`' <<< "$sec" \
     && grep -qF 'Goal' <<< "$sec" && grep -qF 'Architecture' <<< "$sec" \
     && grep -qF 'Tech Stack' <<< "$sec" && grep -qF '**Files:**' <<< "$sec"; then
    pass "command: /sdd-plan renders the plan and re-runs --check and --red before the YES or NO"
  else
    fail "command: /sdd-plan no longer renders the plan (Goal, Architecture, Tech Stack, Files) or re-runs --check and --red before the YES or NO"
  fi
  if grep -qF 'or says that all of them are ✅' <<< "$sec" \
     && grep -qF 'Run the D22 reader before accepting the plan, including under `auto`' <<< "$sec" \
     && grep -qF '`N (recommended) of M`, from the D22 reader above.' <<< "$sec"; then
    pass "command: /sdd-plan names every unmet criterion, or says all are met, and counts the recommended answers"
  else
    fail "command: /sdd-plan no longer covers the all-met case in the question, or lost the D22 check and count before acceptance"
  fi
  # Item (a): relayed to the planner as "never write aprovacao:", the old warning suppressed an
  # `auto` in L2. It forbids PROSE in the field; `auto` is a value the gate accepts.
  if grep -qF 'forbids approval prose in `aprovacao:`, never `auto`' <<< "$sec"; then
    pass "command: /sdd-plan forbids approval prose in aprovacao, never auto"
  else
    fail "command: /sdd-plan no longer says its warning forbids approval prose in aprovacao, never the auto value"
  fi
  # Item K: in dotp-remake 3.5e the owner wrote mid-grill "pick the recommended ones and I approve
  # the plan", and the relay ran sdd approve without the question, after showing the plan and
  # measuring --check and --red. Following the text asked a redundant question; not following it
  # skipped a mandatory step in silence. The early approval is the human's own word, never an
  # agent's; it still shows (steps 1 and 2 ran) and it has three stops. Each piece is its own literal.
  if grep -qF 'An approval given before the plan' <<< "$sec" \
     && grep -qF 'in their own words and in this session' <<< "$sec" \
     && grep -qF 'counts as the `YES` of this question only after steps 1 and 2 ran' <<< "$sec" \
     && grep -qF 'when a measure fails' <<< "$sec" \
     && grep -qF 'when a PLAN-AUTO criterion is ✗' <<< "$sec" \
     && grep -qF 'when the plan left the scope the human approved' <<< "$sec" \
     && grep -qF 'An approval relayed by an agent is never this case' <<< "$sec"; then
    pass "command: /sdd-plan says what an approval given before the plan still shows, and what stops it"
  else
    fail "command: /sdd-plan no longer says that an approval the human wrote before the plan still waits for the measures and the rendered plan, or what stops it (a failed measure, a ✗ criterion, a plan outside the approved scope)"
  fi
}

# --- /sdd-plan: what the relay commits, and what it holds back -----------------------------------
# Two gaps measured in the grill of 20261006-lote-5-o-que-o-lote-4-deixou, both living only in the
# command's prose — so, like command_approval_probes above, this probe is their whole sensor:
#   - `sdd approve` commits the mission directory and the adr: file, never the two paths
#     HAT_WRITES_BASE opens to every hat ($TODO_FILE and tests/health-baseline.txt). Two findings
#     registered during that grill were still ` M TODO.md` after the approval, the ratchet unmoved.
#   - the planner ends EVERY turn with a question, so a relay message that answers nothing makes it
#     ask again — and the second asking came back with the recommended option of question 5
#     swapped, after the human had answered the first. The relay holds such a message for the next
#     answer, and hands an answer back by the option's text, which survives a reordering.
# Read by section, for the reason command_approval_probes gives: a rule moved out of its section is
# a rule lost.
command_relay_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" art relay
  art="$(awk '/^## When the artifacts exist/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  relay="$(awk '/^## Relaying the grill to the human/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  # The two paths are demanded INSIDE the status command, not anywhere in the section: the section
  # names tests/health-baseline.txt three times, and the sabotage pass measured a presence check
  # surviving the removal of the one occurrence that is the instruction. `todo-findings` is the
  # ratchet line the commit must move; `commit nothing` is the branch the relay must not commit on.
  if grep -qF 'What `sdd approve` does not commit' <<< "$art" \
     && grep -qE 'git status --porcelain -- .*<TODO_FILE> tests/health-baseline\.txt' <<< "$art" \
     && grep -qF 'todo-findings' <<< "$art" \
     && grep -qE '^ *- \*\*Anywhere else\*\* .*commit nothing' <<< "$art"; then
    pass "command: /sdd-plan commits what sdd approve leaves behind"
  else
    fail "command: /sdd-plan no longer says who commits the TODO_FILE findings and the ratchet that sdd approve leaves uncommitted"
  fi
  if grep -qF "by the option's text, never by its position" <<< "$relay" \
     && grep -qF 'Nothing else resumes the planner while a question is pending' <<< "$relay"; then
    pass "command: /sdd-plan holds a relay message until the next answer"
  else
    fail "command: /sdd-plan lets a message that answers nothing resume the planner, or relays an answer by its position"
  fi
  # Issue #264: a message sent to a planner that had already handed back resumes it, and its next
  # hand-back supersedes the one the relay holds. The relay waits for that one and shows only it.
  if grep -qF 'resumed a planner that had already handed back' <<< "$relay" \
     && grep -qF 'never show the superseded hand-back' <<< "$relay"; then
    pass "command: /sdd-plan waits for the new hand-back when a relay message resumed a planner that had already answered"
  else
    fail "command: /sdd-plan lets the relay show a hand-back that a resumed planner superseded"
  fi
  # Item (i) of 20261012-a-rota-da-qa: 30 min announced, ~2h55 real in L4, and the human asked midway
  # whether all was well. The relay holds the planner to a re-estimate at twice the announced time.
  if grep -qF 'twice the estimate' <<< "$relay" && grep -qF 'a new estimate' <<< "$relay"; then
    pass "command: /sdd-plan re-estimates long work that runs past twice the estimate"
  else
    fail "command: /sdd-plan no longer re-estimates long work that runs past twice the estimate"
  fi
}

# --- /sdd-plan: a mission of the kit `sdd` runs from is written in a linked worktree (#235) -------
# The `sdd` on the PATH is the kit's main checkout, and kit_guard_check (bin/sdd) compares that
# checkout's HEAD and `git status --porcelain` around every phase of every target's run: an untracked
# 00-missao.md written there during a target's EXEC stopped the run with KIT-TOUCHED (rc 3),
# reproduced on a copy. A linked worktree, dirty or with commits, leaves the stamp as it was
# (measured: `89df2e5|false` before and after; the same file in the main checkout, `|true`). The
# rule lives in the command's prose and the catalogue never mutates commands/*.md, so this probe is
# its whole sensor — the shape of command_approval_probes above. It reads "Before anything else",
# not the file: a step moved below the delegation would create the worktree after the planner wrote.
# It also demands that `health`, `preflight` and `install` run as ./bin/sdd inside the worktree: the
# `sdd` on the PATH has its SDD_HOME in the main checkout and would install THAT checkout's agents/.
# The planner measures each increment against the disk the earlier ones leave (F8 of the drawer,
# closed by batch 6): an open item of TODO.md designates a symbol by `path:N` (`symbol`), and
# tests/check-todo.sh — in TEST_CMD — fails the commit whose increment moved that symbol more than 10
# lines; a count the plan writes in prose goes stale the same way. Paid twice: batch 4, and the
# planning of batch 6, whose four fixes edit exactly the four designated symbols. Read as the § 4
# SECTION, so the paragraph moved to another section reads red. The catalogue cannot reach it — the
# same limit as executor_agent_probes, declared the same way; the sabotage pass that proves each
# phrase and the section is in the notes of 20261008-lote-6-as-quatro-que-faltam.
planner_agent_probes() {
  local agent="$ROOT/agents/sdd-planner.md" sec
  sec="$(awk '/^## 4\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'against the disk the earlier ones leave' <<< "$sec" \
     && grep -qF 'tests/check-todo.sh --anchors' <<< "$sec" \
     && grep -qF 're-measured in the state after that increment' <<< "$sec"; then
    pass "hat: the planner measures each increment against the disk the earlier ones leave (TODO.md anchors and prose numbers)"
  else
    fail "hat: sdd-planner no longer measures each increment against the disk the earlier ones leave"
  fi
  # Lote 7 (20261012-a-rota-da-qa), one pair per section the rule lives in, read by section like the
  # one above. § 1, D8 in the form of D22: every answer is a whole line the acceptance step counts —
  # the four pieces are what the D22 reader needs, and each was removed by the sabotage pass. § 2,
  # item (g): L3 named a new file in Portuguese against the target's <CRITICAL>, caught only by a
  # bot after the PR. § 6, D4 and item (a): under /sdd-plan the human reads the plan and approves.
  local s1 s2 s6
  s1="$(awk '/^## 1\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  s2="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  s6="$(awk '/^## 6\. /{s=1; next} s && /^### /{s=0} s && /^## /{s=0} s' "$agent")"
  if grep -qF -- '- answer: (recommended)' <<< "$s1" \
     && grep -qF -- '- answer: (other: <the option they chose>)' <<< "$s1" \
     && grep -qF 'One line per answer' <<< "$s1" \
     && grep -qF 'never goes inside the parentheses or after the closing parenthesis' <<< "$s1"; then
    pass "hat: the planner marks each grill decision (recommended) or (other), one whole line per answer"
  else
    fail "hat: sdd-planner no longer marks each grill answer as a whole '- answer:' line the acceptance step can count"
  fi
  if grep -qF 'naming and language rules of the target' <<< "$s2" && grep -qF '.claude/rules/' <<< "$s2"; then
    pass "hat: the planner reads the naming rules of the target before it names a file"
  else
    fail "hat: sdd-planner no longer reads the naming and language rules of the target before it names a file"
  fi
  if grep -qF 'leave `aprovacao:` empty' <<< "$s6" && grep -qF 'only when the human asked for it in the grill' <<< "$s6"; then
    pass "hat: the planner leaves aprovacao empty under /sdd-plan unless the human asks for auto"
  else
    fail "hat: sdd-planner writes aprovacao: auto on its own again, instead of leaving it to the human who reads the plan"
  fi
  # Item D: § 1 forbids ending a turn with a live background task, the harness blocks a foreground
  # `sleep`, and the contract vetoed Monitor — what was left was a loop of wait calls (~60 in 19 min
  # in dotp-remake 3.6b). The planner is the one hat that may use Monitor; ScheduleWakeup stays
  # vetoed, so a key emptied or removed reads red too. It proves the FILE, not that a subagent can
  # call Monitor in the harness: that needs a real session (the pending list of 00-missao.md).
  local dis
  dis="$(fm_value "$agent" disallowedTools)"
  if [ "$dis" != "$ABSENT" ] && ! grep -qw 'Monitor' <<< "$dis" && grep -qw 'ScheduleWakeup' <<< "$dis" \
     && grep -qF 'wait for it with `Monitor` and an `until` loop' <<< "$s1" \
     && grep -qF 'never with a loop of wait calls' <<< "$s1"; then
    pass "hat: the planner may use Monitor, and waits on a live task with it"
  else
    fail "hat: sdd-planner vetoes Monitor again (or lost the ScheduleWakeup veto), or § 1 no longer says to wait on a live background task with Monitor and an until loop"
  fi
  # Item M: the installed grill-with-docs (mattpocock/skills @ 447ca70) carries
  # `disable-model-invocation: true`, so it is not in the list the model sees, and its body only says
  # to call grilling and domain-modeling. In dotp-remake 3.5e the planner did not find it and loaded
  # grilling alone until the relay pointed at domain-modeling. § 1 names the two the model can call;
  # an order to invoke grill-with-docs anywhere in the file reads red. KIT_THIRD_PARTY_SKILLS
  # (bin/sdd) is out of scope and keeps the package name.
  if grep -qF 'Skill(grilling)' <<< "$s1" && grep -qF 'Skill(domain-modeling)' <<< "$s1" \
     && ! grep -qE 'Invoke `?Skill\(grill-with-docs\)' "$agent"; then
    pass "hat: the planner invokes the grilling and domain-modeling skills, which the model can call"
  else
    fail "hat: sdd-planner orders Skill(grill-with-docs) again, which the model cannot invoke, or § 1 no longer names Skill(grilling) and Skill(domain-modeling)"
  fi
  # Codex review of PR #252: § 6 changed and two other copies of the same contract did not — the
  # template the planner copies said "all ✅ → auto", and the pipeline doc said a well-run grill is
  # the approval. A planner following either skips the reading the human asked for. The template is
  # pt-BR content, so its probe reads language-neutral tokens: the old arrow gone, the ADR and the
  # command present, inside the PLAN-AUTO section.
  local tpl="$ROOT/templates/missao.md" pipe="$ROOT/docs/pipeline.md" tsec psec
  tsec="$(awk '/^## Gate PLAN-AUTO/{s=1; next} s && /^## /{s=0} s' "$tpl")"
  psec="$(awk '/^\*\*PLAN-AUTO:\*\*/{s=1} s && /^$/{s=0} s' "$pipe")"
  if ! grep -qF '✅ → `aprovacao: auto`' <<< "$tsec" \
     && grep -qF 'ADR 0018 §3' <<< "$tsec" && grep -qF 'sdd approve' <<< "$tsec" \
     && ! grep -qF 'A well-run grill is the approval' <<< "$psec" \
     && grep -qF 'writes `auto` only when the' <<< "$psec" \
     && grep -qF 'leaves `aprovacao:` empty even with all of them ✅' <<< "$psec"; then
    pass "hat: the mission template and the pipeline doc say what § 6 says about aprovacao"
  else
    fail "hat: templates/missao.md or docs/pipeline.md went back to auto-approving an all-✅ plan, against § 6 of sdd-planner"
  fi
  # L1 (20261117-l1-a-prosa-do-chapeu), items A, B and C. A: § 8 called the base `main`, and a
  # target can have another DEFAULT_BRANCH, which is what k8_base_refusal compares. B: the relay
  # hands the planner's text on verbatim, so a hand-back in another language than OUTPUT_LANG is a
  # paraphrase the human never asked for. C: a Check that fixes the title of a new TODO_FILE item
  # forces a duplicate when an equivalent item opens between the plan and the execution.
  local s4 s8 slang
  s4="$(awk '/^## 4\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  s8="$(awk '/^## 8\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  slang="$(awk '/^## Language/{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'itself (the `DEFAULT_BRANCH` of the target) is a decision too, and passes, unless' <<< "$s8" \
     && ! grep -qF 'itself (`main`)' "$agent"; then
    pass "hat: the planner names the base branch by DEFAULT_BRANCH of the target, never by the literal main"
  else
    fail "hat: sdd-planner calls the base branch main again, instead of the DEFAULT_BRANCH of the target"
  fi
  if grep -qF 'every hand-back to the relay' <<< "$slang" && grep -qF 'OUTPUT_LANG' <<< "$s1"; then
    pass "hat: the planner writes every hand-back to the relay in OUTPUT_LANG"
  else
    fail "hat: sdd-planner no longer says that every hand-back to the relay goes in the OUTPUT_LANG of the target"
  fi
  if grep -qF 'an equivalent open item' <<< "$s4" && grep -qF 'RECURRED' <<< "$s4" \
     && grep -qF 'read the open items' <<< "$s4"; then
    pass "hat: a planner Check for a new TODO_FILE item also accepts a RECURRED entry on an equivalent open item"
  else
    fail "hat: sdd-planner writes a Check that fixes the title of a new TODO_FILE item again, with no RECURRED way out"
  fi
  # Lot L2, items 1, 12 and 15. Item 1: in lighthouse_project LH-5 a plan mitigated "the signature
  # change spreads through the test fixtures" with "the compiler lists them", and the backend's
  # `tsc --noEmit` excludes __tests__, so it said rc 0 with tests still on the old signature: § 2
  # runs the sensor a mitigation names, at PLAN, against what it protects. Item 12: in magic_tutor a
  # plan promised the EXEC gate for increments done outside sdd run, and `sdd why` answered that
  # 20-handoff-exec.md was missing: § 4 writes that step only when the grill decides the plan runs
  # outside sdd run, because under it the executor already writes the file. Item 15: the hat said
  # "Runs on Fable" and nothing carried the model, so the subagent inherited the session's (the
  # planner of L1b ran on Opus). This proves the FILE, not that the harness opens the subagent on
  # Fable: that needs a real session (the pending list of the mission).
  if grep -qF 'A mitigation that names a sensor' <<< "$s2" && grep -qF 'against what it protects' <<< "$s2"; then
    pass "hat: the planner runs at PLAN the sensor a risk mitigation names, against what the mitigation protects"
  else
    fail "hat: sdd-planner no longer runs at PLAN the sensor a risk mitigation names, against what the mitigation protects"
  fi
  if grep -qF 'executed outside `sdd run`' <<< "$s4" && grep -qF '20-handoff-exec.md' <<< "$s4" \
     && grep -qF 'promises no EXEC gate without it' <<< "$s4"; then
    pass "hat: a plan executed outside sdd run ends its last increment by writing 20-handoff-exec.md, and promises no EXEC gate without it"
  else
    fail "hat: sdd-planner no longer ends a plan executed outside sdd run by writing 20-handoff-exec.md, or promises the EXEC gate without it"
  fi
  local sthen
  sthen="$(awk '/^## Then/{s=1; next} s && /^## /{s=0} s' "$ROOT/commands/sdd-plan.md")"
  if [ "$(fm_value "$agent" model)" = fable ] && grep -qF 'plan_model:' <<< "$sthen" \
     && grep -qF 'as the model of the subagent call' <<< "$sthen"; then
    pass "hat: the planner declares its model in the frontmatter, and /sdd-plan passes the model when it delegates"
  else
    fail "hat: sdd-planner no longer declares model: fable in its frontmatter, or /sdd-plan no longer passes the model when it delegates"
  fi
}

# L1 (20261117-l1-a-prosa-do-chapeu), items F and G of TODO.md. F: the reviewer has neither Monitor
# nor ScheduleWakeup, and the harness blocks a long foreground sleep, so "poll it in this same turn"
# named no way to wait; the hat now gives one foreground loop under the 10 min Bash ceiling. G: a
# disposable copy outside the repo written by Write comes back denied under acceptEdits, and a test
# filter that matches nothing exits 0, which read as green. Read by section; the catalogue cannot
# reach it — the same limit as executor_agent_probes, and the Red is in the mission notes.
reviewer_agent_probes() {
  local agent="$ROOT/agents/sdd-reviewer.md" sdie s3
  sdie="$(awk '/^### Two ways this session dies/{s=1; next} s && /^##/{s=0} s' "$agent")"
  s3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  # The status has a file of its own (CodeRabbit on PR 446, at 4fc4ddd): a `rc=` line in the
  # command's output, or a last line with no newline, ended the wait early or never. Both files live
  # in a `mktemp -d` (r4 of the L1 post-merge): inside the repo they are paths outside `writes:`.
  if grep -qF "timeout 590 bash -c 'until [ -s <rcfile> ]; do sleep 5; done'" <<< "$sdie" \
     && grep -qF 'echo "$?" > <rcfile>' <<< "$sdie" && ! grep -qF 'until grep -q "^rc="' <<< "$sdie" \
     && grep -qF 'mktemp -d' <<< "$sdie" \
     && grep -qF 'Monitor' <<< "$sdie"; then
    pass "hat: the reviewer waits for a slow command in the foreground, under a ceiling below the Bash limit"
  else
    fail "hat: sdd-reviewer no longer says how to wait for a slow command without Monitor, in a foreground loop under the Bash ceiling"
  fi
  # R1 of the r1 review: 10 min is the Bash ceiling, not its default. Without the call's own
  # timeout raised, the loop above went to the background at 120 s (reproduced, 40-review-r1.md).
  if grep -qF '`timeout: 600000`' <<< "$sdie" && grep -qF '120 000 ms' <<< "$sdie"; then
    pass "hat: the reviewer runs the wait loop in a Bash call whose own timeout is raised to 600000 ms"
  else
    fail "hat: sdd-reviewer gives the wait loop without raising the Bash call's own timeout, so it goes to the background at 120 s"
  fi
  # CodeRabbit on PR 446: agents/*.md stay portable, so the 600000 is Claude Code's spelling of a
  # 10-min foreground limit; and a writer of rc= that died ends the wait as a failure, not a new wait.
  if grep -qF 'at least 10 min' <<< "$sdie" && grep -qF 'kill -0' <<< "$sdie"; then
    pass "hat: the reviewer's wait reads in any harness and stops when the writer of rc= is gone"
  else
    fail "hat: sdd-reviewer's wait names only the Claude Code parameter, or waits again after the writer of rc= died"
  fi
  if grep -qF 'heredoc' <<< "$s3" && grep -qF 'matches no test' <<< "$s3"; then
    pass "hat: the reviewer writes a probe outside the repo by heredoc, and a test filter that matches nothing is a failure"
  else
    fail "hat: sdd-reviewer no longer says to write a probe outside the repo by heredoc, or that a test filter matching nothing is a failure"
  fi
}

# L1 (20261117-l1-a-prosa-do-chapeu), item H of TODO.md: a KAIZEN_LOG.md entry that called its own
# lesson recurrent stayed in the log, and the next mission repeated it. The hat now sends such a
# lesson to a proposed rule (a ⛔ row, section 5) or makes the entry say why not. Read by section;
# the catalogue cannot reach it — the same limit as executor_agent_probes, Red in the mission notes.
docs_agent_probes() {
  local s3
  s3="$(awk '/^## 3\. /{s=1; next} s && /^## /{s=0} s' "$ROOT/agents/sdd-docs.md")"
  if grep -qF 'recurrent' <<< "$s3" && grep -qF '`⛔` row with its proposed text' <<< "$s3" \
     && grep -qF 'the reason it does not become a rule' <<< "$s3"; then
    pass "hat: the docs phase turns a lesson its own log calls recurrent into a proposed rule, or writes why not"
  else
    fail "hat: sdd-docs no longer sends a lesson its KAIZEN_LOG entry calls recurrent to a proposed rule, or to a written reason why not"
  fi
  # CodeRabbit on PR 446: gate_DOCS refuses a ⛔ row on a document the hat writes, and CLAUDE.md is
  # in its writes:, so the lesson for CLAUDE.md is written there, and the ⛔ is for a path outside.
  if grep -qF 'straight into `CLAUDE.md`' <<< "$s3" \
     && ! grep -qF 'for `.claude/rules/` or `CLAUDE.md`' <<< "$s3"; then
    pass "hat: the docs phase writes a recurrent lesson for CLAUDE.md itself, and keeps the ⛔ row for a path outside its writes:"
  else
    fail "hat: sdd-docs routes a recurrent lesson for CLAUDE.md through a ⛔ row, which gate_DOCS refuses on a document the hat writes"
  fi
}

# L1 (20261117-l1-a-prosa-do-chapeu), item I of TODO.md: a declared `qa: skipped` sends the phase
# straight to this session on both paths, but section 0 put the third case on the with-interface
# path only, and its table told the without-interface session to walk the journey. The hat now puts
# the case on both paths, pointing at section 2. Read by section, the old sentence refused too; the
# catalogue cannot reach it — the same limit as executor_agent_probes, Red in the mission notes.
qa_agent_probes() {
  local s0
  s0="$(awk '/^## 0\. /{s=1; next} s && /^## /{s=0} s' "$ROOT/agents/sdd-qa.md")"
  if grep -qF 'There is a third case, on **both** paths' <<< "$s0" && grep -qF 'never to walk' <<< "$s0" \
     && ! grep -qF 'on the **with interface** path: the plan declares' <<< "$s0"; then
    pass "hat: the qa hat sends a declared qa: skipped to the confirmation of section 2 on both paths"
  else
    fail "hat: sdd-qa no longer puts the declared qa: skipped case on both paths of section 0, pointing at the confirmation of section 2"
  fi
  local s6
  s6="$(awk '/^## 6\. /{s=1; next} s && /^## /{s=0} s' "$ROOT/agents/sdd-qa.md")"
  if grep -qF 'already ran green on this commit' <<< "$s6" && grep -qF 'cite that commit and log' <<< "$s6" \
     && grep -qF 'while the check it gives beside it holds' <<< "$s6"; then
    pass "hat: the qa hat cites the green suite the boot names instead of running it again, on the same commit with nothing uncommitted"
  else fail "hat: sdd-qa runs again the suite the boot already names green, or cites it without checking the commit and the clean tree"; fi
}

command_worktree_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" sec
  sec="$(awk '/^## Before anything else/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  if grep -qF 'readlink -f "$(command -v sdd)"' <<< "$sec" \
     && grep -qF 'case "$sdd" in "$root"/*)' <<< "$sec" \
     && grep -qF 'before writing any artifact' <<< "$sec" \
     && grep -qF 'git worktree add ../<repo>-<slug>' <<< "$sec" \
     && grep -qF 'take the worktree as the repository root for every step below' <<< "$sec" \
     && grep -qF 'run as `./bin/sdd`' <<< "$sec" \
     && grep -qF 'tell the human' <<< "$sec" \
     && grep -qF 'resolves outside this root, skip this step' <<< "$sec"; then
    pass "command: /sdd-plan moves a mission of the kit sdd runs from into a linked worktree before writing it"
  else
    fail "command: /sdd-plan no longer moves a mission of the kit sdd runs from into a linked worktree before writing it (the PATH check, the worktree, the root switch, ./bin/sdd inside it, or the line to the human)"
  fi
  # Its own pair, so a red names this flag: without it the branch tracks origin/<DEFAULT_BRANCH>, a
  # `git pull` in the worktree brings the base in silently, and `git status` counts ahead/behind
  # against it (measured with git 2.43.0 in the lote 8 worktree, 2026-10-15). Since #280 the same
  # literal also demands `-b <provisional>`, so the red names both causes: one literal, two flags.
  if grep -qF 'git worktree add ../<repo>-<slug> --no-track -b <provisional> origin/<DEFAULT_BRANCH>' <<< "$sec"; then
    pass "command: /sdd-plan cuts the mission branch with --no-track, so it never tracks the base"
  else
    fail "command: /sdd-plan cuts the mission branch without --no-track (the branch tracks the base) or without <provisional> (the recipe names the branch before the grill decides the id)"
  fi
}

# The same step says that nothing of the catalogue comes back BEFORE the worktree goes. Until
# 20261026-health-pula-catalogo it said the opposite (retro of batch 5; Codex on PR #242):
# `.sdd/cache/` and `.sdd/logs/` are ignored and per worktree, so `git worktree remove` deleted the
# killer map the mission's health taught and the stamp it wrote — 676 mutants against 619 in the
# main checkout, measured — and the human brought the map back, and the stamp when line 6 of
# `./bin/sdd health --release` was red. ADR 0021 moved both to `<git-common-dir>/sdd-mutation/`,
# which a linked worktree shares with the main checkout: the removal keeps them, and no copy goes
# in either. So the presence is read in the step, like the neighbour above, and the absence of the
# two old orders in the whole command: an order to bring them back, anywhere in it, sends the human
# after a file that is already there. Its own probe, so a red names this sentence and not the
# creation step's.
command_worktree_return_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" sec
  sec="$(awk '/^## Before anything else/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  if grep -qF 'outlive `git worktree remove`' <<< "$sec" \
     && grep -qF '`<git-common-dir>/sdd-mutation/`' <<< "$sec" \
     && ! grep -qF 'its killer map comes back to this checkout' "$cmd" \
     && ! grep -qF 'its stamp too when line 6' "$cmd"; then
    pass "command: /sdd-plan says the killer map and the stamp outlive git worktree remove"
  else
    fail "command: /sdd-plan no longer says the killer map and the stamp outlive git worktree remove in <git-common-dir>/sdd-mutation/, or still orders the map (or the stamp, when line 6 is red) back to the main checkout"
  fi
}

# --- /sdd-plan: the provisional branch and the planner's working directory (#280, #281) ----------
# #280: step 2 created the worktree "on the branch the mission will declare in `branch:`", but that
# name comes from the mission's id, and only the grill decides the id, after the worktree has to
# exist. In batches 9 and 10 the relay cut `fix/lote-N` and the planner renamed it with
# `git branch -m` once the id was decided. Without the rename, ensure_mission_branch (bin/sdd) checks
# out the declared branch from the provisional one and the provisional one is left behind.
# #281: the planner is a subagent and inherits this session's cwd, the main checkout. In batch 9 a
# relative `2>e` of the planner left `?? e` there at 08:02; a target's `sdd run` in flight would have
# stopped with KIT-TOUCHED (rc 3), since kit_guard_check compares that checkout's HEAD and
# `git status --porcelain`. "Then" makes the relay demand `cd <worktree> &&` of every command and
# compare both at every hand-back. Two pairs, so a red names which order went missing; each phrase is
# read in its own section, like the neighbours above, because a rule moved out of it is a rule lost.
command_branch_cwd_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" before_sec then_sec
  before_sec="$(awk '/^## Before anything else/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  then_sec="$(awk '/^## Then/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  if grep -qF 'on a provisional branch' <<< "$before_sec" \
     && grep -qF 'the directory keeps its provisional name' <<< "$before_sec" \
     && grep -qF 'git branch -m <provisional> <branch>' <<< "$then_sec" \
     && grep -qF 'while the branch has no upstream' <<< "$then_sec"; then
    pass "command: /sdd-plan cuts a provisional branch and has the planner rename it when the grill decides the id"
  else
    fail "command: /sdd-plan no longer cuts a provisional branch, or no longer has the planner rename it with git branch -m while it has no upstream"
  fi
  if grep -qF 'cd <worktree> &&' <<< "$then_sec" \
     && grep -qF 'git -C <main checkout> status --porcelain' <<< "$then_sec" \
     && grep -qF 'git -C <main checkout> rev-parse HEAD' <<< "$then_sec" \
     && grep -qF 'at every hand-back' <<< "$then_sec" \
     && grep -qF 'never delete or reset anything there yourself' <<< "$then_sec"; then
    pass "command: /sdd-plan keeps the planner out of the main checkout and compares that checkout at every hand-back"
  else
    fail "command: /sdd-plan no longer keeps the planner out of the main checkout (cd <worktree> &&), or no longer compares its status and HEAD at every hand-back without touching them"
  fi
}

# --- /sdd-plan: the sdd-planner agent type is not registered (item A, 10 returns) ----------------
# The harness reads the list of agent types when the session opens, so an agent installed later, or
# linked under a child of the directory the session opened in, is not there: `Agent type
# 'sdd-planner' not found` in magic_tutor, and in dotp-remake 3.2b and 3.2c with the link already in
# .claude/agents/. Both times a general agent read sdd-planner.md and ran the grill WITHOUT the hat's
# permissionsDeny — push and PR were vetoed in prose only. "Then" names the preferred way out (reopen
# at the target's root after the install) and the fallback (a general agent with the three vetoes
# written in its briefing, and one line to the human). Read in "Then", where the delegation lives:
# a way out moved to another section is read after the delegation has already failed.
command_planner_unregistered_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" then_sec
  then_sec="$(awk '/^## Then/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  if grep -qF "Agent type 'sdd-planner' not found" <<< "$then_sec" \
     && grep -qF 'not registered' <<< "$then_sec" \
     && grep -qF 'reopen the session at the repository root' <<< "$then_sec" \
     && grep -qF 'sdd install && sdd-link-agents' <<< "$then_sec" \
     && grep -qF 'permissionsDeny' <<< "$then_sec" \
     && grep -qF '`git push`, `gh pr create` and `gh pr merge`' <<< "$then_sec" \
     && grep -qF 'without the registered hat' <<< "$then_sec"; then
    pass "command: /sdd-plan names the way out when the sdd-planner agent type is not registered"
  else
    fail "command: /sdd-plan no longer names the way out when the sdd-planner agent type is not registered (reopen at the root after sdd install && sdd-link-agents, or a general agent with the three permissionsDeny vetoes in its briefing and a line to the human)"
  fi
}

# --- /sdd-plan: the reading of the checkout before anything is delegated (lot L2, items 11, 8, 7, 3) --
# Step 2 guarded only the checkout of the kit, and only inside a `sdd run`. In four targets the relay
# held the damage on its own: in dotp-remake 3.6d the tree carried 12 paths of a plan another session
# executed by hand, and the folder of 3.6d already existed, merged (item 11); in ui24_agent the
# checkout was on the branch of an open PR, and the mission would have been cut from it (item 8); in
# lighthouse_project a `sdd run` held the main checkout, the relay planned from a worktree and watched
# only what that run could not change (item 7); in dotp-remake 3.2c, with no worktree, the relay's own
# commit moved the HEAD the planner had measured, and the plan was right only because the new HEAD
# went with the next answer (item 3). One pair per item, so a red names which rule went missing; each
# literal is read in the section whose reader follows it, since a rule moved out of it is read too late.
command_before_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" before_sec then_sec
  before_sec="$(awk '/^## Before anything else/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  then_sec="$(awk '/^## Then/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  if grep -qF 'ls <HANDOFF_DIR>' <<< "$before_sec" \
     && grep -qF 'already covers the topic' <<< "$before_sec" \
     && grep -qF 'A dirty tree with no command holding the checkout' <<< "$before_sec"; then
    pass "command: /sdd-plan reads the tree and the missions on disk before it delegates, and stops on a dirty tree or a topic already planned"
  else
    fail "command: /sdd-plan no longer reads the tree and the missions on disk before it delegates (ls <HANDOFF_DIR>), or no longer stops on a dirty tree or on a topic a folder already covers"
  fi
  if grep -qF 'git branch --show-current' <<< "$before_sec" \
     && grep -qF 'ask the human which base the mission is cut from' <<< "$before_sec"; then
    pass "command: /sdd-plan compares the current branch with DEFAULT_BRANCH before the planner reads the repository, and asks for the base when they differ"
  else
    fail "command: /sdd-plan no longer compares the current branch with DEFAULT_BRANCH before the planner reads the repository, or no longer asks the human for the base when they differ"
  fi
  if grep -qF 'sdd status --no-gates <mission>' <<< "$before_sec" \
     && grep -qF 'sdd checkout-owner' <<< "$before_sec" \
     && grep -qF 'CHECKOUT-UNAVAILABLE' <<< "$before_sec" \
     && ! grep -qF 'pgrep -af' <<< "$before_sec" \
     && grep -qF 'CHECKOUT-OWNER' <<< "$before_sec" \
     && grep -qF 'outside the directory of the mission in flight' <<< "$then_sec"; then
    pass "command: /sdd-plan moves to a worktree when another command holds the checkout, and watches only what that run cannot change"
  else
    fail "command: /sdd-plan no longer moves to a worktree when another command holds the checkout (sdd checkout-owner, CHECKOUT-OWNER), or watches the main checkout without leaving out what that run changes"
  fi
  # CodeRabbit on #456, two rules. The exits are taken in order, so the topic one has to come before
  # the checkout-owner one: the folder of a mission in flight is in this checkout, and the worktree
  # cut from the base does not have it. And a run that holds the main checkout edits the product
  # there uncommitted, which nothing attributes: the relay names a changed tracked file and stops only
  # on a new untracked path. The order is read by line number, never by presence.
  local topic_at owner_at
  topic_at="$(awk -v p='already covers the topic' 'index($0, p) { print NR; exit }' <<< "$before_sec")"
  owner_at="$(awk -v p='**Another command holds the checkout**' 'index($0, p) { print NR; exit }' <<< "$before_sec")"
  if [ -n "$topic_at" ] && [ -n "$owner_at" ] && [ "$topic_at" -lt "$owner_at" ] \
     && grep -qF 'This exit comes' <<< "$before_sec"; then
    pass "command: /sdd-plan stops on a topic already planned before it takes the worktree route of a held checkout"
  else
    fail "command: /sdd-plan takes the worktree route of a held checkout before it looks for a folder that already covers the topic, whose mission in flight the worktree would not have"
  fi
  if grep -qF 'So do not stop on a tracked' <<< "$then_sec" \
     && grep -qF 'on a new untracked path (`??`) outside that directory' <<< "$then_sec"; then
    pass "command: /sdd-plan names a tracked file the run in the main checkout changed, and stops only on a new untracked path"
  else
    fail "command: /sdd-plan stops the grill on every uncommitted edit of the run that holds the main checkout, or no longer stops on the untracked path the planner leaves"
  fi
  if grep -qF 'When step 2 did not move you, record the same two' <<< "$then_sec" \
     && grep -qF 'send the new `HEAD` to the planner with the next answer' <<< "$then_sec"; then
    pass "command: /sdd-plan records status and HEAD at every hand-back without a worktree too, and sends its own commit to the planner with the next answer"
  else
    fail "command: /sdd-plan no longer records status and HEAD at every hand-back without a worktree, or no longer sends its own commit to the planner with the next answer"
  fi
}

# --- /sdd-plan and the planner: the grill from both sides (lot L2, items 2, 9, 6, 13) ------------
# Four rules the relay held on its own. In dotp-remake 3.2c the session of the relay died with a
# question pending, the call came back "its outcome is unknown", and in the new session a SendMessage
# to the old planner's id came back `Resuming agent` with the grill intact (item 2). In ui24_agent a
# background suite of the planner ended after its hand-back, and the planner asked question 1 again
# with the human's answer already with the relay (item 9). In magic_tutor decision 7 came out
# `- answer: (recommended)` with `aprovacao: auto` before Q7 reached the human, and the status read
# `plan approved (auto)` (item 6). In dotp-remake 7b the owner's handoff ordered the grill answered
# with the recommended option, and no rule said when such an order holds (item 13). One pair per
# item, each literal read in the section whose reader follows it: the relay's in "Relaying the
# grill", the acceptance's in "When the artifacts exist", the planner's in § 1.
command_grill_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" agent="$ROOT/agents/sdd-planner.md" relay art s1
  relay="$(awk '/^## Relaying the grill to the human/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  art="$(awk '/^## When the artifacts exist/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  s1="$(awk '/^## 1\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'its outcome is unknown' <<< "$relay" \
     && grep -qF 'ask the human the pending question again' <<< "$relay" \
     && grep -qF 'resume the same planner by its id' <<< "$relay" \
     && grep -qF 'sdd-claude-planner/<mission>.id' <<< "$relay" \
     && grep -qF 'sdd-plan-codex recover <mission>' <<< "$relay" \
     && ! grep -qF 'tell the human in one line the id' <<< "$relay"; then
    pass "command: /sdd-plan resumes the same planner by id after the session of the relay died, and asks the pending question again"
  else
    fail "command: /sdd-plan no longer resumes the same planner by its id after the session of the relay died, or reads a call whose outcome is unknown as answered"
  fi
  if grep -qF 'A hand-back that repeats a question you already relayed' <<< "$relay" \
     && grep -qF 'repeat it unchanged and say that it is a repeat' <<< "$s1"; then
    pass "command: /sdd-plan and the planner treat a question repeated after a background job as one question, asked of the human once"
  else
    fail "command: /sdd-plan takes a question the planner repeated after a background job to the human again, or the planner no longer says that the repeat is one"
  fi
  if grep -qF 'exceeds the answers you handed back' <<< "$relay" \
     && grep -qF 'stop and send its line and reason back to the planner for correction' <<< "$relay" \
     && grep -qF 'only after the relay handed that answer back' <<< "$s1"; then
    pass "command: /sdd-plan counts the answer marks at every hand-back and stops on one it did not deliver, and the planner marks only an answer it received"
  else
    fail "command: /sdd-plan no longer counts the answer marks at every hand-back, or the planner marks an answer the relay never handed back"
  fi
  if grep -qF 'Grill answers delegated in writing' <<< "$relay" \
     && grep -qF 'only with the recommended option' <<< "$relay" \
     && grep -qF 'A question with no recommended option' <<< "$relay" \
     && grep -qF 'how many of the `M` were delegated' <<< "$art" \
     && grep -qF 'delegated in writing' <<< "$s1"; then
    pass "command: /sdd-plan answers a grill question for the human only under a written order of theirs, with the recommended option, and shows the delegated answers at the acceptance"
  else
    fail "command: /sdd-plan answers a grill question for the human without a written order of theirs or with another option than the recommended one, or no longer shows the delegated answers at the acceptance"
  fi
}

# --- /sdd-plan and the planner: the acceptance (lot L2, items 4, 5, 10) -------------------------
# Three gaps of the acceptance. In dotp-remake 3.3a the plan counted "22 MutableEvents.Add in 12
# files" and they were 10 files, caught only because the relay sampled it with grep -rc: the
# acceptance measured --check and --red again, never a fact of the verified context. A fact with no
# command beside it cannot be re-checked, and a recorded command nobody runs is still a label (item
# 4, both halves). In magic_tutor `sdd why` said `plan approved (auto)` with the mission folder
# untracked on main: `sdd approve` commits nothing under auto, and step 4 had no branch for it (item
# 5). In dotp-remake 3.5e step 4 read only three paths of git status, and a file the plan cites as
# existing was left uncommitted (item 10). Read by section: the relay's in "When the artifacts
# exist", the planner's half of item 4 in § 2, where the verified context is written.
command_acceptance_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" agent="$ROOT/agents/sdd-planner.md" art s2
  art="$(awk '/^## When the artifacts exist/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  s2="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'Re-run a sample of the commands the verified context records' <<< "$art" \
     && grep -qF 'at least three, or all of them when there are fewer' <<< "$art" \
     && grep -qF 'beside every count and every anchor, the command that measured it' <<< "$s2"; then
    pass "command: /sdd-plan re-runs a sample of the commands the verified context records, and the planner writes the command beside every count and anchor"
  else
    fail "command: /sdd-plan no longer re-runs a sample of the commands the verified context records, or the planner no longer writes the command beside every count and anchor"
  fi
  if grep -qF 'git switch -c <branch>' <<< "$art" \
     && grep -qF 'the next step is `sdd run <mission>`' <<< "$art"; then
    pass "command: /sdd-plan cuts the mission branch and commits the mission under auto, and names sdd run as the next step"
  else
    fail "command: /sdd-plan no longer cuts the mission branch and commits the mission under auto, or no longer names sdd run as the next step"
  fi
  # Finding 5 of the r3 of L2: the hat admits an empty or placeholder `branch:` under
  # JIRA_ENABLED=true (the TICKET phase creates the branch), and a relay that followed the auto
  # bullet as written would cut a branch named after the placeholder. The first fix sent it to
  # **Anywhere else**, which commits nothing, and left the plan untracked (r4 of the L2 chore, the
  # Codex P2 and CodeRabbit on #457): the bullet commits where it stands, as `sdd approve` does.
  if grep -qF 'or still the `<...>` placeholder names no branch to cut' <<< "$art" \
     && grep -qF 'switch to nothing, and commit the mission directory and every ADR file `adr:` names' <<< "$art" \
     && ! grep -qF 'switch to nothing and follow **Anywhere else**' <<< "$art"; then
    pass "command: /sdd-plan under auto cuts no branch from an empty or placeholder branch:, and commits the plan where it stands, as sdd approve does"
  else
    fail "command: /sdd-plan under auto cuts a branch named after an empty or placeholder branch:, or leaves the plan untracked"
  fi
  if grep -qF 'Then run `git status --porcelain` with no path' <<< "$art" \
     && grep -qF 'a file the plan depends on' <<< "$art"; then
    pass "command: /sdd-plan reads the whole git status after the approval, and commits on the mission branch a file the plan depends on"
  else
    fail "command: /sdd-plan reads only three paths of git status after the approval, or no longer commits on the mission branch a file the plan depends on"
  fi
  # Item 14 of lot L2: the --red of the acceptance ran its Checks beside the run of another mission
  # on the same machine, with no warning. The relay looks for a live run first, and a --red --only
  # (which ends with a line of its own, measured in check-checkpoint.sh) never closes the step.
  if grep -qF "pgrep -af '[b]in/sdd run'" <<< "$art" \
     && grep -qF 'postpone the `--red`' <<< "$art" \
     && grep -qF 'never counts as measured' <<< "$art"; then
    pass "command: /sdd-plan looks for a live sdd run before the --red of the acceptance, and never reads a partial --red as measured"
  else
    fail "command: /sdd-plan runs the --red of the acceptance without looking for a live sdd run, or reads a partial --red as measured"
  fi
}

# --- /sdd-plan and the planner: no question behind a live background task (item B, 3 returns) ---
# The harness tells the relay that a subagent stopped only when it stops with no live child in the
# background (probe of dotp-remake 3.5c). In magic_tutor Q3, Q4 and Q7 were the end of a planner
# turn with its subagents or a test still running: the relay received only the NEXT hand-back ("Q7
# is still waiting for the human's answer") and had to ask for the text twice. Three rules, each in
# the file whose reader follows it: (1) no question while a task of yours runs in the background,
# in both; (2) a pending question comes back whole, in the planner; (3) the relay that reads the
# number of a question it never relayed asks for the text first, in the command. Read by section —
# the relay's in "Relaying the grill", the planner's in § 1, where its subagent paragraph lives.
background_question_probes() {
  local cmd="$ROOT/commands/sdd-plan.md" agent="$ROOT/agents/sdd-planner.md" relay s1
  relay="$(awk '/^## Relaying the grill to the human/{s=1; next} s && /^## /{s=0} s' "$cmd")"
  s1="$(awk '/^## 1\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'no live child in the background' <<< "$relay" \
     && grep -qF 'still runs in the background' <<< "$relay" \
     && grep -qF 'ask the planner for the text before anything else' <<< "$relay" \
     && grep -qF 'still runs in the background' <<< "$s1" \
     && grep -qF 'comes back whole' <<< "$s1" \
     && grep -qF 'never as its number alone' <<< "$s1"; then
    pass "command: /sdd-plan and the planner leave no question behind a live background task"
  else
    fail "command: /sdd-plan or the planner lets a question end a turn while a background task of the planner still runs, lets a pending question come back as its number alone, or lets the relay go on without its text"
  fi
}

# --- the queue of finding PRs (item L) -------------------------------------------------------------
# Every finding PR moves the same ratchet line (`todo-findings` of tests/health-baseline.txt) and
# appends to the end of the same section of TODO.md, so each merge puts the next PR in conflict:
# four of PRs 381 and 386–389 conflicted on the ratchet, two on TODO.md, and PRs 378, 380 and 383
# again during the grill of 20261112-as-reincidentes-primeiro. The recipe of 9593497 passed every
# time and lived only in the history. The doc carries it; the header of TODO.md, read above the
# open marker, points at it. `--check TODO.md --baseline origin/main` is demanded in THAT order:
# measured, the other order is rc 96 (unknown option).
doc_finding_prs_probes() {
  local doc="$ROOT/docs/finding-prs.md" head
  head="$(awk '/<!-- sdd:open -->/{exit} 1' "$ROOT/TODO.md")"
  if [ -f "$doc" ] \
     && grep -qF 'git merge origin/main' "$doc" \
     && grep -qF 'tests/check-todo.sh --count TODO.md' "$doc" \
     && grep -qF 'todo-findings' "$doc" \
     && grep -qF 'tests/check-todo.sh --check TODO.md --baseline origin/main' "$doc" \
     && grep -qF -- '--match-head-commit' "$doc" \
     && grep -qF 'docs/finding-prs.md' <<< "$head"; then
    pass "doc: the queue of finding PRs has its recipe, and the TODO header points at it"
  else
    fail "doc: docs/finding-prs.md is missing or lost a step of the recipe (merge of origin/main, the recount, todo-findings, --check --baseline origin/main, --match-head-commit), or the TODO.md header no longer points at it"
  fi
}

# --- docs/plan-only.md: going back to sdd run (lot L2, item 12) ----------------------------------
# In magic_tutor the increments of a plan were done by another tool, outside sdd run, and `sdd why`
# answered "every increment done and the suite green, but 20-handoff-exec.md is missing": the relay
# wrote the handoff by hand. plan-only.md did not cover the way back. The section quotes the gate's
# own message, and that message is read in bin/sdd too, so a gate that changes it turns this red
# instead of leaving the doc quoting a sentence nobody prints.
doc_plan_only_probes() {
  local doc="$ROOT/docs/plan-only.md" msg sec
  msg='every increment done and the suite green, but 20-handoff-exec.md is missing'
  sec="$(awk '/^## Going back to `sdd run`$/{s=1; next} s && /^## /{s=0} s' "$doc")"
  if grep -qxF '## Going back to `sdd run`' "$doc" \
     && grep -qF "$msg" <<< "$sec" && grep -qF "$msg" "$ROOT/bin/sdd" \
     && grep -qF 'sdd why <mission> EXEC' <<< "$sec"; then
    pass "doc: plan-only.md says what gate_EXEC reads before a mission executed by hand goes back to sdd run"
  else
    fail "doc: plan-only.md has no section on going back to sdd run, or it lost the message gate_EXEC prints for a missing 20-handoff-exec.md, or sdd why <mission> EXEC"
  fi
}

# --- the operator docs (items J, K, L of 20261117-l1-a-prosa-do-chapeu) ---------------------------
# J: the README clone line called the repository PRIVATE, and it is public. K: the Symptom of the
# vanished `sdd run` searched with `grep 'bin/sdd run'`, which finds its own grep, and a wait loop on
# `pgrep -f 'sdd run <mission>'` matches the shell that waits, so it never ends; the section now
# finds it by `[b]in/sdd run`, waits by `tail --pid=` and names `pipeline complete` as the end.
# L: PR 391 nearly merged with a Major still open on the head while mergeable_state and a bot check
# were green; step 7 of the recipe counts the unresolved review threads first.
doc_operator_probes() {
  local readme="$ROOT/README.md" fm="$ROOT/docs/failure-modes.md" fp="$ROOT/docs/finding-prs.md" sec
  if grep -qxF '# git clone https://github.com/j0ruge/sdd_agents.git' "$readme" \
     && ! grep -qF 'PRIVATE' "$readme"; then
    pass "doc: the README shows the clone line without calling the repository private"
  else
    fail "doc: the README clone line is gone or the README calls the repository PRIVATE"
  fi
  sec="$(awk '/^## A `blocked` increment$/{on=1; next} /^## /{on=0} on' "$fm")"
  if grep -qF 'earlier' <<< "$sec" && grep -qF 'criterion' <<< "$sec" \
     && grep -qF 'checkpoint-notas.md' <<< "$sec" && grep -qF 'checkpoint.md' <<< "$sec" \
     && grep -qF 'decision' <<< "$sec" && grep -qF 'approved `01-plano.md`' <<< "$sec" \
     && grep -qF '`pending`' <<< "$sec" && grep -qiF 'commit' <<< "$sec" \
     && grep -qF 'sdd run <mission>' <<< "$sec"; then
    pass "doc: a blocked EXEC increment has a way out for a red suite or a plan decision"
  else
    fail "doc: a blocked EXEC increment has a way out for a red suite or a plan decision"
  fi
  sec="$(awk '/^## The `sdd run` process itself disappeared/{on=1; print; next} on && /^## /{on=0} on' "$fm")"
  if grep -qF 'foreground' <<< "$sec" && grep -qF 'setsid -f nohup sdd run <mission> > <log> 2>&1 < /dev/null &' <<< "$sec" \
     && grep -qF 'setsid -f nohup sdd run' "$readme" && grep -qF 'launcher' <<< "$sec" \
     && grep -qF 'cgroup' <<< "$sec"; then
    pass "doc: the detached launch recipe explains the fork and the limits of detachment"
  else
    fail "doc: the detached launch recipe explains the fork and the limits of detachment"
  fi
  if grep -qF 'git status' <<< "$sec" && grep -qF 'git diff' <<< "$sec" \
     && grep -qF 'git stash -u' <<< "$sec" && grep -qF 'git stash list' <<< "$sec" \
     && grep -qF 'git stash apply' <<< "$sec"; then
    pass "doc: interrupted work can be inspected, set aside and recovered"
  else
    fail "doc: interrupted work can be inspected, set aside and recovered"
  fi
  if [ -n "$sec" ] && grep -qF "pgrep -af '[b]in/sdd run" <<< "$sec" \
     && grep -qF 'tail --pid=' <<< "$sec" && grep -qF 'pipeline complete' <<< "$sec" \
     && ! grep -qF "grep 'bin/sdd run'" <<< "$sec"; then
    pass "doc: failure-modes.md finds a detached sdd run without matching the watcher, and says how to wait for its end"
  else
    fail "doc: the vanished-sdd-run section of failure-modes.md is missing, still greps for bin/sdd run, or lost the [b]in pgrep, the tail --pid= wait or the pipeline complete end"
  fi
  # CodeRabbit on PR 446: `sdd run --phase EXEC <mission>` puts options before the mission, and a
  # run killed before its first derivation leaves the last line of an older run in pipeline.log.
  if [ -n "$sec" ] && grep -qF "pgrep -af '[b]in/sdd run .*<mission>'" <<< "$sec" \
     && grep -qF 'writes no line of its own' <<< "$sec"; then
    pass "doc: failure-modes.md finds a detached sdd run with options before the mission, and warns the log's last line may be an older run's"
  else
    fail "doc: failure-modes.md misses a detached sdd run started with options before the mission, or reads the log's last line as this run's stop"
  fi
  # r3 of PR 446 and CodeRabbit at 4fc4ddd: a run forced with --phase writes no PHASE line, and a
  # run that lost the journal carries on with a one-shot warning, so its last line is not the stop.
  if [ -n "$sec" ] && grep -qF 'forced with `--phase`' <<< "$sec" \
     && grep -qF 'cannot be written' <<< "$sec"; then
    pass "doc: failure-modes.md says a run forced with --phase, or one that lost its journal, leaves a last line that is not its stop"
  else
    fail "doc: failure-modes.md reads the journal's last line as the stop of a run forced with --phase, or of one that lost its journal"
  fi
  if grep -qF 'reviewThreads' "$fp" && grep -qF 'isResolved' "$fp" && grep -qF 'unresolved: 0' "$fp"; then
    pass "doc: the finding-PR recipe merges only with zero unresolved review threads on the head, with the command beside it"
  else
    fail "doc: docs/finding-prs.md merges without counting the unresolved review threads on the head (reviewThreads, isResolved, unresolved: 0)"
  fi
}

detached_run_probe() {
  local recipe="$1" box launcher pid ppid sid
  case "$recipe" in
    'setsid -f nohup sdd run <mission> > <log> 2>&1 < /dev/null &'|\
    'setsid nohup sdd run <mission> > <log> 2>&1 < /dev/null &') ;;
    *) fail "help: detached launch recipe missing or unsupported by the fixture"; return ;;
  esac
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-detach-XXXXXX")" || { fail "detach: mktemp failed"; return; }
  PROBE_BOXES+=("$box")
  cat > "$box/sdd" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ "$*" == 'run fixture' && /proc/$$/fd/0 -ef /dev/null ]]
ps -o pid=,ppid=,sid= -p "$$" > process
printf '%s\n' 'fixture stdout'
printf '%s\n' 'fixture stderr' >&2
STUB
  chmod +x "$box/sdd" || { fail "detach: could not make the fixture executable"; return; }
  recipe="${recipe/<mission>/fixture}"
  recipe="${recipe/<log>/run.log}"
  # The stub inherits fd 3, so the capture ends after both the launcher and its stub exit.
  if launcher="$(
    cd "$box" || exit 1
    PATH="$box:$PATH" timeout -k 1 10 bash -c '
      set +m
      exec 3>&1
      '"$recipe"'
      launcher=$!
      wait "$launcher" || exit
      printf "%s\n" "$launcher"
    '
  )" && [ -s "$box/process" ] && read -r pid ppid sid < "$box/process" \
     && [[ "$ppid" =~ ^[0-9]+$ && "$pid" != "$launcher" && "$sid" == "$pid" ]] \
     && grep -qxF 'fixture stdout' "$box/run.log" && grep -qxF 'fixture stderr' "$box/run.log"; then
    pass "help: the published recipe forks from a shell without job control and redirects all streams"
  else
    fail "help: the published recipe failed to fork or redirect (launcher=${launcher:-?}, PID=${pid:-?}, PPID=${ppid:-?}, SID=${sid:-?})"
  fi
}

partial_work_probe() {
  local box stash
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-partial-XXXXXX")" || { fail "partial work: mktemp failed"; return; }
  PROBE_BOXES+=("$box")
  if (
    cd "$box" && git init -q && git config user.name fixture && git config user.email fixture@example.invalid \
      && printf '%s\n' base > tracked && git add tracked && git commit -qm base \
      && printf '%s\n' partial > tracked && printf '%s\n' new > fresh \
      && git stash -u -m 'partial fixture' >/dev/null && stash="$(git rev-parse 'stash@{0}')" \
      && [ -z "$(git status --porcelain)" ] && git stash apply -q "$stash" \
      && [ "$(cat tracked)" = partial ] && [ "$(cat fresh)" = new ]
  ); then
    pass "doc: an identified stash restores the tracked edit and the untracked file"
  else
    fail "doc: an identified stash did not restore the tracked edit and the untracked file"
  fi
}

# --- sdd help: the why entry says its gate runs the suite (TODO item N) ---------------------------
# `sdd why <m> EXEC` in magic_tutor was cut at the Bash tool's 2 min and could be read as a failed
# gate: the help said "print why that phase's gate did not pass" and nothing about the gate RUNNING
# TEST_CMD, which `sdd boot` already says. The probe reads the real `sdd help` output: the line that
# opens with `  sdd why ` plus its continuation lines (20 or more leading spaces).
help_probes() {
  local out blk recipe verb budget_help
  out="$("$ROOT/bin/sdd" help 2>&1)" || true
  blk="$(awk '/^  sdd why /{on=1; print; next} on && /^                    /{print; next} {on=0}' <<< "$out")"
  if [ -n "$blk" ] && grep -qF 'TEST_CMD' <<< "$blk" && grep -qF 'EXEC, QA or REVIEW' <<< "$blk"; then
    pass "help: sdd why says its gate runs TEST_CMD for EXEC, QA or REVIEW, as sdd boot does"
  else
    fail "help: the sdd why entry of sdd help does not say that its gate runs TEST_CMD for EXEC, QA or REVIEW"
  fi

  blk="$(awk '/^  sdd run <mission> /{on=1; print; next} on && /^                    /{print; next} {on=0}' <<< "$out")"
  if grep -qF 'setsid -f nohup sdd run <mission> > <log> 2>&1 < /dev/null &' <<< "$blk" \
     && grep -qF '.sdd/logs/<mission>/pipeline.log' <<< "$blk" \
     && grep -qF 'sdd status <mission> --no-gates' <<< "$blk"; then
    pass "help: sdd run shows its detached form and where to read the progress afterwards"
  else
    fail "help: sdd run shows its detached form and where to read the progress afterwards"
  fi
  recipe="$(awk '/^ +setsid /{sub(/^ +/, ""); print}' <<< "$blk")"
  detached_run_probe "$recipe"
  partial_work_probe

  for verb in run retry; do
    budget_help="$("$ROOT/bin/sdd" "$verb" --help 2>&1)" || budget_help=""
    if grep -qE "^  sdd $verb <mission> .*--budget-override" <<< "$budget_help" \
       && grep -qE '^  --budget-override .*intervention' <<< "$budget_help" \
       && grep -qF 'only when the override lifts the ceiling and a session opens' <<< "$budget_help" \
       && grep -qF 'Unavailable for Codex or delegated campaign sessions' <<< "$budget_help"; then
      pass "help: sdd $verb explains the budget override and when it records an intervention"
    else
      fail "help: sdd $verb explains the budget override and when it records an intervention"
    fi
  done

  blk="$(awk '/^  sdd close <mission> /{print; exit}' <<< "$out")"
  if grep -qF 'update the base' <<< "$blk" && grep -qF 'list TODO cleanup' <<< "$blk" \
     && grep -qF 'JIRA when enabled' <<< "$blk"; then
    pass "help: sdd close tells operators what it does with or without JIRA"
  else
    fail "help: sdd close tells operators what it does with or without JIRA"
  fi
}


# --- the publisher and the mutation stamp (#142, #198; ADR 0015 §1) ------------------------------
# The stamp is not headless. `sdd health` runs for twenty to fifty minutes; the publisher was told to
# run it inside its session, started it in the background and ended its turn waiting (a headless
# session that ends its turn has ended: US$ 1,46 for nothing), and when it did wait it stamped
# before the review bots had spoken (#196: health at 18:13, CodeRabbit at 18:27 with a finding in
# bin/sdd, the next run cut at 123 of 542 mutants). Since ADR 0015 the runner stops with rc 2 once
# the PR is open and the stamp is all its gate misses, so the publisher only opens the PR. Three
# probes, because each failure is its own: the order to run it is back; a stamp item is back in the
# pre-push list, which makes the publisher stop BEFORE the PR exists and the runner's stop is never
# reached; the PR body no longer carries the order the human follows. The catalogue reaches none of
# them — it sabotages bin/sdd and this lives in agents/*.md — so these probes are the whole sensor.
publisher_stamp_probes() {
  local pub="$ROOT/agents/sdd-publisher.md" pre
  if grep -qE 'run `\./bin/sdd health`' "$pub"; then fail "hat: the publisher is told to run ./bin/sdd health — the stamp is not headless"
  else pass "hat: the publisher never runs the stamp — it is not headless"; fi
  pre="$(awk '/^### 2\. /{on=1; next} /^### /{on=0} on' "$pub")"
  if [ -z "$pre" ]; then fail "hat: the publisher's pre-push section (### 2.) was not found — the probe would read nothing"
  elif grep -qiE '^- .*(stamp|check-mutation)' <<< "$pre"; then fail "hat: a stamp item is back in the publisher's pre-push list — it would stop before the PR exists"
  else pass "hat: and the stamp is no reason for the publisher to stop before the PR is open"; fi
  if grep -qE 'review bot.*one batch.*\./bin/sdd health.*sdd run' "$pub"; then pass "hat: and the PR body carries the order: bots, one batch of fixes, the stamp, sdd run"
  else fail "hat: the publisher's PR body lost the order before the merge"; fi
  # Item J: the "new sensors" bullet said "the tests and specs that start running in CI from this PR
  # onwards", and a target with no CI workflow got that promise in its PR body. The bullet — read
  # from its own marker to the next bullet, so a condition moved elsewhere reads red — claims CI
  # only when .github/workflows/ holds a workflow, and otherwise names where the suite ran, by
  # TEST_CMD. templates/pr-body.md carries the two fill-ins (check-templates.sh). Without a workflow
  # it never says the repository has no CI (CodeRabbit on PR #391): CI can live outside
  # .github/workflows/, and the absence of one directory is all the disk proves. The bullet is
  # joined into one line first, so a wrap between the words cannot hide the claim.
  local ns ns1
  ns="$(awk '/^- \*\*new sensors\*\*/{s=1; print; next} s && /^- \*\*/{s=0} s' "$pub")"
  ns1="$(tr -s ' \n' '  ' <<< "$ns")"
  if grep -qF '.github/workflows/' <<< "$ns" && grep -qF 'TEST_CMD' <<< "$ns" \
     && grep -qF 'only when' <<< "$ns" && ! grep -qiF 'has no CI' <<< "$ns1"; then
    pass "hat: the publisher claims CI only with a workflow on disk, and names TEST_CMD otherwise"
  else
    fail "hat: the publisher's new-sensors bullet promises CI without checking .github/workflows/ in the target, no longer names TEST_CMD when there is no workflow, or says the repository has no CI"
  fi
}

# What the PR body carries from the handoffs (items 8, 9 and 12 of 20261121-l3-gates-do-fim-da-linha).
# Each bullet of ### 4. is read from its own marker to the next bullet and joined into one line, so a
# rule moved to another bullet, or wrapped between its words, reads red. The kit lines are counted by
# gate_PR (check-gates.sh); the other two rules no gate can read, so the hat carries them.
publisher_body_probes() {
  local pub="$ROOT/agents/sdd-publisher.md" b
  bullet() { awk -v m="$1" 'index($0, "- **" m "**") == 1 {s=1; print; next} s && /^- \*\*/{s=0} s && /^$/{s=0} s' "$pub" | tr -s ' \n' '  '; }
  b="$(bullet 'out-of-scope findings')"
  if grep -qF 'TODO_FILE' <<< "$b" && grep -qF -- '- kit:' <<< "$b" && grep -qF 'including its continuation lines' <<< "$b" \
     && grep -qF 'counts one marker per item' <<< "$b" && grep -qF '29-qa-refutada-*.md' "$pub"; then
    pass "hat: the publisher carries every kit line of the handoffs into the body of the pull request, whole"
  else
    fail "hat: the publisher lost the archived kit items, their continuations, or the marker count"
  fi
  b="$(bullet 'how to verify')"
  if grep -qF "only what the reader's shell runs" <<< "$b" && grep -qF 'sdd preflight' <<< "$b" \
     && grep -qF "it runs TEST_CMD in the runner's environment" <<< "$b" && grep -qF '$SDD_HOME' <<< "$b"; then
    pass "hat: the publisher writes in how to verify only what the shell of the reader runs, and sends a TEST_CMD with a runner variable to sdd preflight"
  else
    fail "hat: the publisher's how-to-verify bullet lost 'only what the reader's shell runs', or the sdd preflight line for a TEST_CMD that cites a runner variable"
  fi
  b="$(bullet 'decisions for a human')"
  if grep -qF '00-missao.md' <<< "$b" && grep -qF -- '- [x]' <<< "$b" \
     && grep -qF 'the answer in one line and the file that gave it' <<< "$b" && grep -qF 'never disappears' <<< "$b"; then
    pass "hat: the publisher keeps a question of the plan that a later handoff answered, ticked and with the answer"
  else
    fail "hat: the publisher's decisions bullet lost the answered question of 00-missao.md, ticked with the answer and the file, kept in the list"
  fi
}

# The head the PR carries (ADR 0024, decisions 2 and 3; items 2 and 13 of
# 20261121-l3-gates-do-fim-da-linha). gate_PR reads verified_head: off 50-pr.md, and only the publisher
# can write it, commit the record where nothing but the mission folder moves, and push it; and the
# body of an open PR is edited through the REST PATCH, because `gh pr edit` fails on gh 2.45 and
# leaves the body as it was. Every line that still names `gh pr edit` has to be the one forbidding it.
publisher_head_probes() {
  local pub="$ROOT/agents/sdd-publisher.md" rec edits
  rec="$(awk '/^### 5\. /{on=1; next} /^### /{on=0} on' "$pub")"
  if [ -n "$rec" ] && grep -qF 'verified_head:' <<< "$rec" \
     && grep -qF 'in a commit that touches the mission directory alone' <<< "$rec" \
     && grep -qF 'publisher_checked_push' <<< "$rec"; then
    pass "hat: the publisher records verified_head, commits 50-pr.md alone in the mission folder and pushes it"
  else
    fail "hat: the publisher's ### 5. lost verified_head:, the commit of the mission directory alone, or the checked push after it"
  fi
  # The route of ### 4. for a PR that already exists (CodeRabbit 4654284452 on PR #458): gate_PR reads
  # verified_head: BEFORE the body, so a session that only fixes the body loses the lap. The paragraph
  # is read from its marker to the blank line and joined into one line, so a wrap reads the same.
  local again
  again="$(awk 'index($0, "**The PR already exists?**") == 1 {s=1} s && /^$/{s=0} s' "$pub" | tr -s ' \n' '  ')"
  if grep -qF 'verified_head:' <<< "$again" && grep -qF 'before the body' <<< "$again" \
     && grep -qF 'the way back of step 5' <<< "$again" && grep -qF 'only then fix the body' <<< "$again"; then
    pass "hat: the publisher's route for a PR that exists takes the way back of step 5 first when the reason names verified_head"
  else
    fail "hat: the publisher's route for a PR that exists lost that gate_PR checks verified_head: before the body, or the way back of step 5 before the body"
  fi
  # Code of the runner (a comment may say why the command is gone) and lines of the hat that name the
  # command without forbidding it, in the hat's own words.
  edits="$( { grep -F 'gh pr edit' "$ROOT/bin/sdd" | grep -vE '^[[:space:]]*#'
              grep -F 'gh pr edit' "$pub" | grep -vF 'never `gh pr edit`'; } || true)"
  if grep -qF 'gh api -X PATCH' "$pub" && grep -qF 'gh api -X PATCH' "$ROOT/bin/sdd" \
     && [ -z "$edits" ]; then
    pass "hat: the publisher and gate_PR edit the body of a pull request through the REST PATCH"
  else
    fail "hat: the publisher or gate_PR does not name 'gh api -X PATCH', or still sends the body to 'gh pr edit'"
  fi
}

# --- sdd census: the instrument reads the logs, never memory ------------------------------------
# PROVENANCE: the three lines below were captured on 2026-09-04 on Claude Code 2.1.260 with
#     claude -p 'Read docs/handoffs/x/00-missao.md with the Read tool, then reply with exactly: OK' \
#       --model haiku --max-turns 3 --output-format stream-json --verbose --permission-mode acceptEdits \
#       --allowedTools Bash --strict-mcp-config --setting-sources project,local --max-budget-usd 1
# in a scratch repo holding a 14-byte docs/handoffs/x/00-missao.md — one tool_use (Read), its
# tool_result, and the result object, pasted VERBATIM (the absolute scratch path inside them is
# the session's own; the census matches on the `docs/handoffs/` segment).
census_fixture() {   # census_fixture <dir> — a .sdd/logs/<mission> with one EXEC and one REVIEW session
  mkdir -p "$1"
  cat > "$1/EXEC-20260101-000000-aaaaaaaa.stream.jsonl" <<'EOF'
{"type":"assistant","message":{"model":"claude-haiku-4-5-20251001","id":"msg_011CehgTuNGVKVHAB6Mdhbnz","type":"message","role":"assistant","content":[{"type":"tool_use","id":"toolu_01KBzzjoMzuzrhMEeAJVgdh5","name":"Read","input":{"file_path":"/tmp/tmp.LlQXlVC5uE/docs/handoffs/x/00-missao.md"},"caller":{"type":"direct"}}],"stop_reason":null,"stop_sequence":null,"stop_details":null,"usage":{"input_tokens":10,"cache_creation_input_tokens":7094,"cache_read_input_tokens":13615,"cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":7094},"output_tokens":3,"service_tier":"standard","inference_geo":"not_available"},"diagnostics":null,"context_management":null},"parent_tool_use_id":null,"session_id":"7b70d796-37ea-4eb3-bf36-943bf898a9ce","uuid":"923a49ca-96a7-4c1a-ad89-9f3f292eb365","timestamp":"2026-09-04T03:22:16.818Z","request_id":"req_011CehgTspkFiXA6jkYbf5E4"}
{"type":"user","message":{"role":"user","content":[{"tool_use_id":"toolu_01KBzzjoMzuzrhMEeAJVgdh5","type":"tool_result","content":"1\thello handoff\n2\t"}]},"parent_tool_use_id":null,"session_id":"7b70d796-37ea-4eb3-bf36-943bf898a9ce","uuid":"1315de5c-ea53-40ad-baf2-5f0b6f1e8482","timestamp":"2026-09-04T03:22:16.850Z","tool_use_result":{"type":"text","file":{"filePath":"/tmp/tmp.LlQXlVC5uE/docs/handoffs/x/00-missao.md","content":"hello handoff\n","numLines":2,"startLine":1,"totalLines":2}}}
{"duration_api_ms":4264,"stop_reason":"end_turn","session_id":"7b70d796-37ea-4eb3-bf36-943bf898a9ce","total_cost_usd":0.0189534,"usage":{"input_tokens":18,"cache_creation_input_tokens":7314,"cache_read_input_tokens":34324,"output_tokens":175,"output_tokens_details":{"thinking_tokens":86},"server_tool_use":{"web_search_requests":0,"web_fetch_requests":0},"service_tier":"standard","cache_creation":{"ephemeral_1h_input_tokens":7314,"ephemeral_5m_input_tokens":0},"inference_geo":"not_available","iterations":[{"input_tokens":8,"output_tokens":44,"cache_read_input_tokens":20709,"cache_creation_input_tokens":220,"cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":220},"type":"message"}],"speed":"standard"},"modelUsage":{"claude-haiku-4-5-20251001":{"inputTokens":18,"outputTokens":175,"cacheReadInputTokens":34324,"cacheCreationInputTokens":7314,"webSearchRequests":0,"costUSD":0.0189534,"contextWindow":200000,"maxOutputTokens":32000,"thinkingTokens":86,"canonicalModel":"claude-haiku-4-5","provider":"firstParty","costBasis":"list"}},"permission_denials":[],"terminal_reason":"completed","fast_mode_state":"off","fast_mode_disabled_reason":"sdk_opt_in_required","subagent_stats":{"spawned":0,"requested":{"background":0,"foreground":0,"unset":0},"started_in_background":0,"max_depth":0,"spawned_by_subagents":0,"completed":0,"failed":0,"killed":{"parent":0,"user":0,"system":0},"refused":{"depth_limit":0,"concurrency_limit":0,"budget":0},"by_type":{}},"is_error":false,"num_turns":2,"subtype":"success","api_error_status":null,"result":"OK","ttft_ms":2131,"type":"result","duration_ms":4300,"uuid":"cec86581-6d23-4789-adb8-f7a0310790a8","ttft_stream_ms":1448,"time_to_request_ms":26,"first_content_frame_ms":1750,"queued_turn_count":0}
EOF
  cp "$1/EXEC-20260101-000000-aaaaaaaa.stream.jsonl" "$1/REVIEW-20260101-000100-bbbbbbbb.stream.jsonl"
  jq -c 'select(.type=="result")' "$1/EXEC-20260101-000000-aaaaaaaa.stream.jsonl" > "$1/EXEC-20260101-000000-aaaaaaaa.json"
  jq -c 'select(.type=="result") | .permission_denials = [{"tool_name":"Bash","tool_input":{"command":"git push"}}]' \
     "$1/EXEC-20260101-000000-aaaaaaaa.stream.jsonl" > "$1/REVIEW-20260101-000100-bbbbbbbb.json"
}
census_probes() {
  local box repo linked out missing empty logdir rc=0
  local mission=20260101-fixture
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-census-XXXXXX")"
  PROBE_BOXES+=("$box")
  repo="$box/main"
  linked="$box/linked"
  logdir="$repo/.sdd/logs/$mission"
  ( mkdir -p "$repo" && cd "$repo" && git init -q -b main && "$ROOT/bin/sdd" install >/dev/null 2>&1 \
      && printf 'PROJECT_NAME="census"\nDEFAULT_BRANCH="main"\nTEST_CMD="true"\nHANDOFF_DIR="docs/handoffs"\n' > .sdd/config.sh \
      && mkdir -p "docs/handoffs/$mission" && : > "docs/handoffs/$mission/00-missao.md" \
      && git add .sdd/config.sh "docs/handoffs/$mission/00-missao.md" \
      && git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm fixture \
      && git worktree add -qb linked "$linked" ) || { fail "census: could not set up the linked worktree"; return; }
  census_fixture "$linked/.sdd/logs/$mission"

  missing="$( cd "$repo" && "$ROOT/bin/sdd" census "$mission" 2>&1 )" || rc=$?
  if [ "$rc" -eq 0 ] && grep -qF "sdd census — $mission ($logdir)" <<< "$missing" \
     && grep -qE '^  boot bill' <<< "$missing" && ! grep -qE '^  [A-Z]+ +sessions ' <<< "$missing"; then
    pass "census: missing logs preserve the header, boot bill and successful exit"
  else fail "census: unexpected report for missing logs (rc $rc): $missing"; fi
  if grep -qF "No mission log directory at $logdir" <<< "$missing" \
     && grep -qF "Run 'sdd census $mission' again from the worktree where the mission ran" <<< "$missing"; then
    pass "census: missing logs name the path and where to rerun the command"
  else fail "census: missing logs did not identify the directory and where to rerun"; fi

  mkdir -p "$logdir"
  rc=0
  empty="$( cd "$repo" && "$ROOT/bin/sdd" census "$mission" 2>&1 )" || rc=$?
  if [ "$rc" -eq 0 ] && grep -qE '^  boot bill' <<< "$empty" \
     && ! grep -qE '^  [A-Z]+ +sessions |No mission log directory|where the mission ran' <<< "$empty"; then
    pass "census: an existing empty directory keeps the boot bill without missing-directory advice"
  else fail "census: unexpected report for empty logs (rc $rc): $empty"; fi

  if ! out="$( cd "$linked" && "$ROOT/bin/sdd" census "$mission" 2>&1 )"; then
    fail "census: could not read the linked worktree's logs: $out"
    return
  fi
  if grep -qE 'No mission log directory|where the mission ran' <<< "$out"; then
    fail "census: the worktree with logs received missing-directory advice"
  else pass "census: the worktree with logs receives no missing-directory advice"; fi
  if grep -qE '^  EXEC +sessions 1 +turns 2 ' <<< "$out"; then pass "census: EXEC counts its one session and its turns"
  else fail "census: EXEC row missing — got: $(head -3 <<< "$out" | tr '\n' '|' | cut -c1-160)"; fi
  if grep -qE '^  REVIEW .*denials 1' <<< "$out"; then pass "census: denials are summed off the result"
  else fail "census: REVIEW denials not 1"; fi
  if grep -qE 'tools: .*Read=1' <<< "$out"; then pass "census: the tool census names Read once"
  else fail "census: tool census missing Read=1"; fi
  if grep -qE '^  EXEC .*handoff_read [1-9][0-9]*B' <<< "$out"; then pass "census: bytes read under docs/handoffs are counted"
  else fail "census: handoff_read is 0 or absent"; fi
  # The aggregate one line up cannot say WHICH file, and a diet aimed at "1.4 MB somewhere under
  # docs/handoffs" is aimed at nothing. The capture holds exactly one Read of 00-missao.md, so
  # both terms are pinned: a break-down that lost the count would print reads 0, one that lost the
  # correlation between tool_use and tool_result would print bytes 0.
  if grep -qE '^ +file +00-missao\.md reads 1 bytes [1-9][0-9]*$' <<< "$out"; then pass "census: the per-file break-down names the file, its reads and its bytes"
  else fail "census: per-file line for 00-missao.md missing — got: $(grep -c ' file ' <<< "$out") file line(s)"; fi
  # `handoff_read` needs a session to have already run; the boot bill is the same question asked
  # of the disk, so a cut can be read before and after for free. Templates alone make it non-zero
  # in this box, which is what the assertion pins.
  # The EXPECTED number, computed here from the same templates the bill reads — not a wildcard.
  # `[1-9][0-9]*B` accepted both the honest answer and the one that folds PLAN into the maximum
  # (12 132 against 9 830), and the mutant CENSUS_templates_count_plan walked straight through it.
  # PLAN is excluded from the bill because it is the first phase: it has no predecessor handoff, so
  # summing its four templates with the worst handoff describes a boot that cannot happen.
  local want_t=0 t
  for t in checkpoint.md checkpoint-notas.md handoff.md; do
    [ -f "$ROOT/templates/$t" ] && want_t=$((want_t + $(wc -c < "$ROOT/templates/$t")))
  done
  if grep -qE "^  boot bill .*templates\(worst booting phase\) ${want_t}B  total [1-9][0-9]*B\$" <<< "$out"; then pass "census: the boot bill charges the heaviest BOOTING phase's templates, and PLAN is not one"
  else fail "census: templates term should be ${want_t}B (EXEC's set) — got: $(grep -o 'templates(worst booting phase) [0-9]*B' <<< "$out")"; fi
  # Differential, and the reason it exists: `latest=` is a four-stage pipeline under
  # `set -o pipefail`, and on a mission with no handoff yet EVERY stage exits non-zero for having
  # found nothing. Without the `|| true` inside the substitution the assignment kills sdd census
  # outright — so this pair asserts both that the empty world is survived AND that the non-empty
  # one is answered, which no single fixture can do.
  local out2
  # The bill measures the two sections the boot inlines, not the file, so the fixture has to carry
  # them: a 500-byte blob with no headings costs the boot nothing and would make every term zero.
  # The ignored section is deliberately LARGER than the inlined one: with both small, "counts the
  # sections" and "counts the whole file" land in the same range and an assertion cannot tell them
  # apart — the mutant BOOT_handoff_whole_file escaped exactly that way before this line grew.
  { printf '## TL;DR\n\n'; head -c 400 /dev/zero | tr '\0' 'h'
    printf '\n\n## Evidence\n\n'; head -c 3000 /dev/zero | tr '\0' 'z'; printf '\n'; } \
    > "$linked/docs/handoffs/$mission/20-handoff-exec.md"
  out2="$( cd "$linked" && "$ROOT/bin/sdd" census "$mission" 2>&1 )" || true
  if grep -qE '^  boot bill .*\(no handoff yet\) 0B' <<< "$out"; then pass "census: the boot bill survives a mission with no handoff yet"
  else fail "census: boot bill did not report an absent handoff"; fi
  if grep -qE '^  boot bill .*20-handoff-exec\.md [1-9][0-9]*B' <<< "$out2"; then pass "census: and names the most recent handoff once there is one"
  else fail "census: boot bill did not name 20-handoff-exec.md — got: $(grep '^  boot bill' <<< "$out2" | cut -c1-140)"; fi
  # The reason the resolution is `sort -V` and not the glob's own order, written as an assertion
  # instead of a comment: on text, r2 sorts ABOVE r10, and a mission that reached a two-digit
  # review round would have its boot measured against a handoff two rounds stale.
  local out3
  printf '## TL;DR\nx\n' > "$linked/docs/handoffs/$mission/40-review-r2.md"
  printf '## TL;DR\nxx\n' > "$linked/docs/handoffs/$mission/40-review-r10.md"
  out3="$( cd "$linked" && "$ROOT/bin/sdd" census "$mission" 2>&1 )" || true
  if grep -qE '^  boot bill .*40-review-r10\.md [1-9][0-9]*B' <<< "$out3"; then pass "census: and prefers r10 to r2 — version order, not text order"
  else fail "census: boot bill picked text order — got: $(grep '^  boot bill' <<< "$out3" | cut -c1-140)"; fi
  # "Most recent" and "heaviest" are different questions, and only the second one a target can be
  # held to: on a closed mission the most recent handoff is the smallest artifact there is. The
  # pair is differential on purpose — the line has to be ABSENT when the two points agree (out2,
  # where the only handoff is both) and PRESENT naming the heavier one when they disagree (out3,
  # where the newest is a 3-byte review round and the heaviest a 500-byte exec handoff). Neither
  # half alone separates "computes the worst point" from "always prints the last file again".
  if grep -qE '^  boot bill  worst point' <<< "$out2"; then fail "census: worst-point line printed when it repeats the first"
  else pass "census: no worst-point line when the heaviest handoff IS the most recent"; fi
  if grep -qE '^  boot bill  worst point  20-handoff-exec\.md 4[0-9][0-9]B  total [1-9][0-9]*B$' <<< "$out3"; then pass "census: the worst point costs the two inlined sections, not the whole handoff"
  else fail "census: worst point wrong — got: $(grep 'worst point' <<< "$out3" | cut -c1-140)"; fi
  rm -rf "$box"
}

# --- sdd health --release: the six lines of ADR 0007 read artifacts, never labels ---------------
# The probes read the verdict off the printed line: `ok` prefix = green, the same line without it
# = red. They never run the suite — line 6 reads the mutation stamp, the suite's own artifact.
rel_green() { grep -cE "ok[^ ]*[[:space:]]+line $2 ·" <<< "$1"; }   # rel_green <out> <n>
rel_red()   { grep -E "line $2 ·" <<< "$1" | grep -vcE "ok[^ ]*[[:space:]]+line $2 ·"; }
# The place line 6 reads the key from, <git common dir>/sdd-mutation/stamps (ADR 0021), spelled
# HERE and never sourced or copied from bin/sdd (git_common_dir_abs): a writer that moves the place
# is then contradicted by the green half of the line-6 probe instead of followed by it. Prints that
# place for <repo>, absolute, or NOTHING and rc 1.
#
# ⚠️ The one-shot `--path-format=absolute` is the fast path, not the only one (CodeRabbit Minor,
# outside the diff, on d426c68 of PR #330). A git older than 2.31, where the flag was born (Ubuntu
# 20.04 ships 2.25), echoes it back and exits 0, so its answer is two lines, the flag and a common
# dir still relative. The first spelling took that answer whole: mkdir read it as an option, no key
# was stored, and the green half went red on a git the writer serves right. It also read a git that
# FAILS as an empty answer, so the place became `/sdd-mutation/stamps` and the probe would write at
# the root. That answer is now resolved the old way, from git's plain answer, which is relative to
# where git ran: cd into <repo>, then into the answer (`.git` at a root, `../.git` in a
# subdirectory), then `pwd -P`, both cds with an emptied CDPATH. Refused there, with rc 1 and
# nothing printed: a git that fails, an empty answer (`cd ""` stays put, and the working tree would
# pass for the place), a cd that cannot land, and a path that spans two lines, which on that git
# cannot be told from a leak. On a refusal the caller fails line 6 by its own message and stores
# nothing. release_stamps_probes, after release_probes, holds the agreement, each refusal and that
# guard.
release_stamps() { # release_stamps <repo>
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
release_probes() {
  local box ledger out rc
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-release-XXXXXX")"
  PROBE_BOXES+=("$box")
  ledger="$box/state/autonomy-log.jsonl"; mkdir -p "$box/state"
  cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$ROOT/tests" "$box/"
  mkdir -p "$box/.sdd"
  # The forbidden word is BUILT here, never written whole: this file is on the surface line 5
  # greps, so a literal would be found in the sensor itself and the green probe could never pass.
  local forb; forb="$(printf 'acme%s' '_corp')"
  printf 'PROJECT_NAME="kit"\nDEFAULT_BRANCH="main"\nTEST_CMD="tests/run-all.sh"\nRELEASE_FORBIDDEN_WORDS="%s"\n' "$forb" > "$box/.sdd/config.sh"
  printf '# kit\n' > "$box/README.md"
  ( cd "$box" && git init -q -b main && git config user.email f@x && git config user.name f && git add -A && git commit -qm kit ) >/dev/null
  release() { ( cd "$box" && SDD_STATE_DIR="$box/state" "$box/bin/sdd" health --release 2>&1 ); }
  : > "$ledger"
  out="$(release)"; rc=$?
  if [ "$rc" = 1 ] && [ "$(grep -cE 'line [1-6] ·' <<< "$out")" -eq 6 ]; then pass "release: prints six lines and exits 1 while red"
  else fail "release: expected rc 1 and six verdict lines — got rc $rc: $(tr '\n' '|' <<< "$out" | cut -c1-240)"; fi
  if [ "$(rel_red "$out" 1)" = 1 ] && grep -qE 'line 1 ·.*0 of 2' <<< "$out"; then pass "release: line 1 red — 0 of 2 target repos in an empty ledger"; else fail "release: line 1 should be red with '0 of 2'"; fi
  if [ "$(rel_red "$out" 3)" = 1 ]; then pass "release: line 3 red with no target mission"; else fail "release: line 3 should be red on an empty ledger"; fi
  if [ "$(rel_red "$out" 5)" = 1 ] && grep -qE 'line 5 ·.*LICENSE' <<< "$out"; then pass "release: line 5 red and wants a LICENSE"; else fail "release: line 5 should name LICENSE"; fi
  # `sdd health --with-mutation` is a habit written in sixteen handoffs and in CLAUDE.md (ADR 0021);
  # the flag is a synonym of the default (the catalogue, skipped over a key already measured), so it
  # is accepted and never refused as an unknown option.
  out="$( cd "$box" && SDD_STATE_DIR="$box/state" "$box/bin/sdd" health --with-mutation --release 2>&1 )" || true
  if ! grep -q 'unknown option' <<< "$out" && grep -qE 'line 1 ·' <<< "$out"; then pass "health: --with-mutation is accepted as a synonym, not refused"
  else fail "health: --with-mutation should be accepted — got: $(head -2 <<< "$out" | tr '\n' '|' | cut -c1-160)"; fi
  # a ledger with two target repos, a PR in the second, and a last mission whose rows saw nothing
  cat > "$ledger" <<'EOF'
{"v":1,"ts":"2026-09-01T10:00:00-03:00","event":"session","run_id":"a","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"one","repo":"/repos/one","mission":"20260901-x","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":1,"cost_usd":1,"turns":3,"moved":true,"mcp_seen":9,"tools_leaked":0,"denials":0,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-01T11:00:00-03:00","event":"session","run_id":"a","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"one","repo":"/repos/one","mission":"20260901-x","phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"s1b","rc":0,"dur_s":1,"cost_usd":1,"turns":3,"moved":true,"mcp_seen":9,"tools_leaked":0,"denials":0,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-02T10:00:00-03:00","event":"session","run_id":"b","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"two","repo":"/repos/two","mission":"20260902-y","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":1,"cost_usd":1,"turns":3,"moved":true,"mcp_seen":0,"tools_leaked":0,"denials":0,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-02T11:00:00-03:00","event":"session","run_id":"b","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"two","repo":"/repos/two","mission":"20260902-y","phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":1,"cost_usd":1,"turns":3,"moved":true,"mcp_seen":0,"tools_leaked":0,"denials":0,"gate":"pass","gate_why":""}
EOF
  printf '%s\n' '{"v":1,"ts":"2026-09-03T10:00:00-03:00","event":"session","run_id":"t","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"tmp","repo":"/tmp/sdd-fixture-clone","mission":"20260903-t","phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"s9","rc":0,"dur_s":1,"cost_usd":1,"turns":3,"moved":true,"mcp_seen":0,"tools_leaked":0,"denials":0,"gate":"pass","gate_why":""}' >> "$ledger"
  printf 'MIT\n' > "$box/LICENSE"
  out="$(release)"
  if [ "$(rel_green "$out" 1)" = 1 ] && grep -qE 'line 1 ·.*2 of 2' <<< "$out"; then pass "release: line 1 green with two target repos — and a /tmp clone is not a third"; else fail "release: line 1 should be green with exactly 2 — $(grep 'line 1' <<< "$out")"; fi
  if [ "$(rel_green "$out" 3)" = 1 ]; then pass "release: line 3 green when the last mission saw nothing it did not declare"; else fail "release: line 3 should be green — $(grep 'line 3' <<< "$out")"; fi
  if [ "$(rel_green "$out" 4)" = 1 ]; then pass "release: line 4 green with a PR phase in the second repo"; else fail "release: line 4 should be green — $(grep 'line 4' <<< "$out")"; fi
  if [ "$(rel_green "$out" 5)" = 1 ]; then pass "release: line 5 green with a LICENSE and a clean surface"; else fail "release: line 5 should be green — $(grep 'line 5' <<< "$out")"; fi
  printf 'the client %s\n' "$forb" >> "$box/README.md"
  out="$(release)"
  if [ "$(rel_red "$out" 5)" = 1 ] && grep -qF "$forb" <<< "$(grep 'line 5 ·' <<< "$out")"; then pass "release: line 5 names the forbidden word it found"; else fail "release: line 5 should name the word — $(grep 'line 5' <<< "$out")"; fi
  # Line 6 asks the git common directory whether THIS content's key was measured green (ADR 0021):
  # red while only the old .sdd/logs/mutation-stamp carries the right key, because nobody reads that
  # file any more; green once the key is stored where every worktree of the clone reads it. The key
  # is the recipe of docs/failure-modes.md, and a recipe that drifted from bin/sdd leaves the green
  # half red — this probe cannot pass by storing the wrong key.
  local rkey rstamps red6 green6
  rkey="$( CDPATH='' cd "$box" && git ls-files -z -c -- bin tests templates config agents ':(exclude)tests/health-baseline.txt' \
           | LC_ALL=C sort -zu | xargs -0 -r md5sum | md5sum | cut -d' ' -f1 )"
  mkdir -p "$box/.sdd/logs"; printf '%s\n' "$rkey" > "$box/.sdd/logs/mutation-stamp"
  red6="$(rel_red "$(release)" 6)"
  rstamps="$(release_stamps "$box")" || { fail "release: line 6 has no place to store the key — git named no absolute common dir for the box, so no key was stored and line 6 went unmeasured"; return; }
  mkdir -p "$rstamps"; printf '%s\n' "$rkey" > "$rstamps/$rkey"
  green6="$(rel_green "$(release)" 6)"
  if [ "$red6|$green6" = "1|1" ]; then pass "release: line 6 reads the key from the git common dir — red before the key is stored, green after"
  else fail "release: line 6 reads the key from the git common dir — red before the key is stored, green after (expected red 1 and green 1, got red $red6 and green $green6)"; fi
  rm -rf "$box"
}

# The old-git path of release_stamps, measured and not trusted (CodeRabbit Minor on PR #330). The
# line-6 probe runs on the suite's own git, so on a 2.31 or later a broken fallback stays green there
# and comes back only on the gits it exists for. A shim stands in for such a git, in the form of the
# pre-2.31 pair in tests/check-autonomy.sh and of i4_oldgit in tests/check-gates.sh: rev-parse
# echoes any --path-format=* back and hands the rest to the git it found, and HAT_OLDGIT_PLAIN makes
# the PLAIN rev-parse answer nothing (mute), fail with an answer on stdout (fail), or name a
# directory that is not there (gone). Every call runs from `/`, so a relative answer resolves only
# through the cd into <repo>.
#
# rel_old prints <rc>:<plain questions the shim heard>:<answer>. The middle field is INTERCEPTION:
# a 1 says the call got past the flagged question and reached the fallback, so no refusal can be
# the first `|| return 1` answering for a fallback that never ran; outside any repo (`nogit`) it
# must be 0, that first refusal answering. `armed` is the FLOOR: the shim answers the flagged
# question in two lines, the flag first, or a modern git answering for it would leave every other
# term measuring nothing. `same` and `sub` are the AGREEMENT with the suite's git, at the root of a
# repo and two levels down (`../../.git`). `nl` is a repo whose path holds a newline: it, `mute`,
# `fail` and `gone` must name no place. `guard` runs release_probes again with release_stamps
# refusing, outside the mutant because it calls fail() on purpose: line 6 must fail by its own
# message, and neither the store nor the green half may run.
release_stamps_probes() {
  local d shim new o t s u l m f g n v
  d="$(mktemp -d "${TMPDIR:-/tmp}/sdd-relstamps-XXXXXX")"
  PROBE_BOXES+=("$d")
  shim="$d/oldgit"; mkdir -p "$shim" "$d/drv" "$d/nogit"
  { printf '#!/usr/bin/env bash\nreal=%q\n' "$(command -v git)"
    cat <<'SHIM'
is_rp=0; for a in "$@"; do [ "$a" = rev-parse ] && is_rp=1; done
if [ "$is_rp" = 1 ]; then
  [ -z "${HAT_OLDGIT_TRACE:-}" ] || printf '%s\n' "$*" >> "$HAT_OLDGIT_TRACE"
  keep=(); echoed=()
  for a in "$@"; do case "$a" in --path-format=*) echoed+=("$a") ;; *) keep+=("$a") ;; esac; done
  if [ "${#echoed[@]}" -gt 0 ]; then printf '%s\n' "${echoed[@]}"; exec "$real" "${keep[@]}"; fi
  case "${HAT_OLDGIT_PLAIN:-}" in
    mute) exit 0 ;;
    fail) printf '.git\n'; exit 128 ;;
    gone) printf '.git-gone\n'; exit 0 ;;
  esac
fi
exec "$real" "$@"
SHIM
  } > "$shim/git"
  chmod +x "$shim/git"
  git init -q "$d/repo" >/dev/null 2>&1; mkdir -p "$d/repo/a/b"
  git init -q "$d/nl"$'\n'"repo" >/dev/null 2>&1
  # stderr is dropped: `gone` makes the cd of the fallback say why it could not land, and that line
  # is the refusal working, not noise to read in the suite's log.
  rel_old() { # rel_old <HAT_OLDGIT_PLAIN mode, '' for none> <dir>
    local out rc
    : > "$shim/trace"
    out="$( cd / && PATH="$shim:$PATH" HAT_OLDGIT_PLAIN="$1" HAT_OLDGIT_TRACE="$shim/trace" \
            release_stamps "$2" 2>/dev/null )"; rc=$?
    printf '%s:%s:%s' "$rc" "$(grep -c -- 'rev-parse --git-common-dir$' "$shim/trace")" "$out"
  }
  o="$( PATH="$shim:$PATH" git -C "$d/repo" rev-parse --path-format=absolute --git-common-dir 2>/dev/null )"
  if [ "$(grep -c . <<< "$o")" = 2 ] && [ "$(head -1 <<< "$o")" = --path-format=absolute ]; then t=armed
  else t="unarmed:$o"; fi
  new="$( cd / && release_stamps "$d/repo" )"
  o="$(rel_old '' "$d/repo")";     if [ -n "$new" ] && [ "$o" = "0:1:$new" ]; then s=same; else s="split:$o|$new"; fi
  o="$(rel_old '' "$d/repo/a/b")"; if [ -n "$new" ] && [ "$o" = "0:1:$new" ]; then u=sub;  else u="sub:$o|$new"; fi
  o="$(rel_old '' "$d/nl"$'\n'"repo")"; if [ "$o" = "1:1:" ]; then l="nl"; else l="nl:$o"; fi
  o="$(rel_old mute "$d/repo")";   if [ "$o" = "1:1:" ]; then m=mute; else m="mute:$o"; fi
  o="$(rel_old fail "$d/repo")";   if [ "$o" = "1:1:" ]; then f=fail; else f="fail:$o"; fi
  o="$(rel_old gone "$d/repo")";   if [ "$o" = "1:1:" ]; then g=gone; else g="gone:$o"; fi
  o="$(GIT_CEILING_DIRECTORIES="$d" rel_old '' "$d/nogit")"; if [ "$o" = "1:0:" ]; then n=nogit; else n="nogit:$o"; fi
  o="$( unset SDD_MUTANT
        release_stamps() { : > "$d/drv/asked"; return 1; }
        TMPDIR="$d/drv" release_probes 2>&1 )"
  if [ -e "$d/drv/asked" ] && [ "$(grep -c '^  FAIL  release: line 6 has no place to store the key' <<< "$o")" = 1 ] \
     && [ "$(grep -c 'release: line 6 reads the key from the git common dir' <<< "$o")" = 0 ]; then v=guard
  else v="guard:$(grep -E 'line 6|FAIL|mkdir' <<< "$o" | tr '\n' '|' | cut -c1-240)"; fi
  if [ "$t $s $u $l $m $f $g $n $v" = "armed same sub nl mute fail gone nogit guard" ]; then
    pass "release: on a git older than 2.31 the line-6 probe stores the key in the SAME place, and a git that names no place fails line 6 by its own message"
  else
    fail "release: on a git older than 2.31 the line-6 probe stores the key in the SAME place, and a git that names no place fails line 6 by its own message (expected 'armed same sub nl mute fail gone nogit guard', got '$t $s $u $l $m $f $g $n $v')"
  fi
  rm -rf "$d"
}

case "${1:-}" in
  selftest) selftest; exit $? ;;
  --check)  check_file "$2"; exit $? ;;
esac

n=0
for f in "$ROOT"/agents/sdd-*.md; do
  [ -e "$f" ] || continue
  n=$((n + 1))
  check_file "$f" || true
done
if [ "$n" -lt "$HAT_FLOOR" ]; then
  printf '  hat surface shrank: %d agents/sdd-*.md, expected at least %d — did something move?\n' "$n" "$HAT_FLOOR" >&2
  exit 93
fi
census_probes
executor_agent_probes
planner_agent_probes
reviewer_agent_probes
docs_agent_probes
# ADR 0023, decision 9: the reviewer hat names the delta round's argument and where a finding in code
# the delta did not touch goes. Read off section 2 only, so a word elsewhere in the hat does not count.
reviewer_delta_probes() {
  local agent="$ROOT/agents/sdd-reviewer.md" sec
  sec="$(awk '/^## 2\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'base=' <<< "$sec" && grep -qF 'never to an R<n>' <<< "$sec"; then
    pass "reviewer hat: a delta round sends a finding outside the delta to the TODO_FILE"
  else
    fail "reviewer hat: a delta round sends a finding outside the delta to the TODO_FILE"
  fi
}

# Items 6 and 7 of 20261121-l3-gates-do-fim-da-linha. The publisher stopped on a conflict names the
# way out, a merge of the base, never a rebase: the checkpoint and the handoffs cite commit hashes
# gate_EXEC looks up in the history of HEAD. The paragraph is read from its own bold lead to the next
# blank line and joined into one line, so a wrap cannot hide the words. The reviewer writes
# `status: blocked` only for a round that could not be done: gate_REVIEW now stops the line on it.
blocked_way_out_probes() {
  local pub="$ROOT/agents/sdd-publisher.md" rev="$ROOT/agents/sdd-reviewer.md" par sec
  par="$(awk '/^\*\*Conflict with the base/{s=1} s && /^$/{exit} s' "$pub" | tr -s ' \n' '  ')"
  if grep -qF 'status: blocked' <<< "$par" && grep -qF 'git merge origin/<DEFAULT_BRANCH>' <<< "$par" \
     && grep -qF 'never `git rebase`' <<< "$par"; then
    pass "hat: the publisher names the merge of the base as the way out of a conflict, never a rebase"
  else
    fail "hat: the publisher names the merge of the base as the way out of a conflict, never a rebase"
  fi
  sec="$(awk '/^## 4\. /{s=1; next} s && /^## /{s=0} s' "$rev")"
  if grep -qF '`status: blocked` is only for a round that could not be done or that waits for a human decision, never for a round that has findings: that one is `done`, with its real grades' <<< "$sec"; then
    pass "hat: the reviewer writes status blocked only for a round that could not be done, never for one with findings"
  else
    fail "hat: the reviewer writes status blocked only for a round that could not be done, never for one with findings"
  fi
}

# Item 4 of 20261121-l3-gates-do-fim-da-linha (ADR 0024, decision 4). gate_REVIEW now reopens the
# phase for code committed after the round, and the reviewer reads it in section 4, in the paragraph
# of reviewed_head:, on one physical line.
reviewer_later_code_probes() {
  local rev="$ROOT/agents/sdd-reviewer.md" sec
  sec="$(awk '/^## 4\. /{s=1; next} s && /^## /{s=0} s' "$rev")"
  if grep -qF 'Code committed after the round reopens REVIEW: the gate reads the commits after the one that added the round, and a path outside what this hat and the DOCS hat write refuses it' <<< "$sec"; then
    pass "hat: the reviewer is told that code committed after the round reopens REVIEW"
  else
    fail "hat: the reviewer is told that code committed after the round reopens REVIEW"
  fi
}

# Item 4 of 20261121-l4-preflight-health-e-sensores (decision 7). `sdd kaizen` now runs the hat
# guard around both judge sessions, so the judge is told, on one physical line of section 7, what
# it may write besides its own writes: the base every hat sums, the findings file and the ratchet.
judge_base_probes() {
  local agent="$ROOT/agents/sdd-kaizen.md" sec
  sec="$(awk '/^## 7\. /{s=1; next} s && /^## /{s=0} s' "$agent")"
  if grep -qF 'the base every hat may write adds the findings file (`$TODO_FILE`) and the ratchet (`tests/health-baseline.txt`): any other path stops the line as `hat-crossed`' <<< "$sec"; then
    pass "hat: the judge names the base every hat may write, the findings file and the ratchet"
  else
    fail "hat: the judge names the base every hat may write, the findings file and the ratchet"
  fi
}

judge_sweep_probes() {
  local sweep
  sweep="$(awk '/^\*\*The triage is also the sweep\.\*\*/ { p=1 } p && !NF { exit } p { printf "%s ", $0 }' "$ROOT/agents/sdd-kaizen.md")"
  if grep -qE 'git merge-base --is-ancestor <hash> main.*git merge-base --is-ancestor <hash> <PR head>.*gh pr view <PR> --json state,headRefOid.*MERGED' <<< "$sweep"; then
    pass "kaizen: the sweep of the judge names both proofs of a resolution"
  else
    fail "kaizen: the sweep of the judge names both proofs of a resolution"
  fi
}

checkpoint_and_todo_prose_probes() {
  local planner executor desc
  planner="$(awk '/^## 4\. /{s=1; next} s && /^## /{exit} s' "$ROOT/agents/sdd-planner.md")"
  executor="$(awk '/^## 4\. /{s=1; next} s && /^## /{exit} s' "$ROOT/agents/sdd-executor.md")"
  desc='prose: the planner and the executor state the anchor rule and the width cap as the sensors measure them'
  if grep -qF '(`2>&1` or any other spelling), each `grep` that' <<< "$planner" \
     && grep -qF 'reads the merged output anchors on `^  ok    `' <<< "$planner" \
     && grep -qF "'^ *✓ '" <<< "$planner" \
     && grep -qF 'A `grep -c` that expects only zeros owes' <<< "$planner" \
     && grep -qF 'no anchor when the Check prints only the counts' <<< "$planner" \
     && grep -qF '120-character width cap exempts a well-formed `RECURRED`' <<< "$executor" \
     && grep -qF 'or an indented line carrying only the anchor' <<< "$executor"; then
    pass "$desc"
  else
    fail "$desc"
  fi
}

# This measures the instructions where each role makes the decision. QA checks their meaning
# and compares the localized rule with the English source.
hat_section() {
  awk -v heading="$2" '
    index($0, heading) == 1 { inside=1; next }
    inside && /^## / { exit }
    inside { print }
  ' "$1"
}

prose_has() {
  local prose="$1" pattern
  shift
  for pattern in "$@"; do
    grep -qE -- "$pattern" <<< "$prose" || return 1
  done
}

simplicity_and_admission_probes() {
  local path section prose roles=0 entries=0 rules=0
  while read -r path section; do
    prose="$(hat_section "$ROOT/agents/sdd-$path.md" "$section" | tr '\n' ' ' | tr -s ' ')"
    if prose_has "$prose" 'existing (kit )?(solution|probe)' 'disposable prototype' \
        'smallest (change|fix)' '([Aa]void generalizing|unrelated changes to) shared functions|shared functions unneeded' \
        '[Bb]efore a third fix to the same part, stop[^.]*redesign' '(both earlier|the first two) (attempts|fixes)'; then
      roles=$((roles + 1))
    fi
  done <<'ROLES'
planner ## 2.
executor ## 3.
qa ## 4.
reviewer ## 3.
ROLES

  while read -r path section; do
    prose="$(hat_section "$ROOT/$path" "$section" | tr '\n' ' ' | tr -s ' ')"
    if prose_has "$prose" '[Aa]pply \*\*Finding admission\*\*' 'templates/todo\.md' \
        'first occurrence' 'campaign notes' 'handoff'; then
      entries=$((entries + 1))
    fi
  done <<'ENTRIES'
agents/sdd-planner.md ## 2.
agents/sdd-executor.md ## 4.
agents/sdd-qa.md ## 7.
agents/sdd-reviewer.md ## 3.
agents/sdd-docs.md ## 2.
agents/sdd-kaizen.md ## 5.
commands/sdd-plan.md ## When the artifacts exist
ENTRIES

  prose="$(sed -n '/^> \*\*Finding admission\./,/^>$/p' "$ROOT/templates/todo.md" | cut -c3- | tr '\n' ' ' | tr -s ' ')"
  if prose_has "$prose" 'Ignore findings with no impact on a real project' \
      'security failure, data loss,? or a (sensor or )?gate that approves what it did not measure' \
      'File these exceptions at the first occurrence' 'worked around.*stopped no run.*gave no wrong verdict' \
      'campaign notes.*handoff' 'comes back.*RECURRED' 'RECURRED.*already open' \
      'written kit step.*will again cost another project'; then
    rules=$((rules + 1))
  fi

  local desc='hat: four roles apply KISS and seven entry points filter findings'
  if [ "$roles $entries $rules" = '4 7 1' ]; then
    pass "$desc"
  else
    fail "$desc (simplicity $roles/4, admission $entries/7, common rule $rules/1)"
  fi
}

# A target can have an ADR with the same number. The qualifier belongs on the citation's
# own line, including when the citation is the label of a Markdown link.
check_adr_citations() {
  awk '
    {
      rest = $0
      while (match(rest, /(^|[^[:alnum:]_])ADR [0-9][0-9][0-9][0-9]/)) {
        citation = substr(rest, RSTART, RLENGTH)
        sub(/^[^[:alnum:]_]/, "", citation)
        tail = substr(rest, RSTART + RLENGTH)
        # Keep the last digit to preserve the word boundary for the next match.
        rest = substr(rest, RSTART + RLENGTH - 1)
        if (tail ~ /^[[:alnum:]_]/) continue
        if (match(tail, /^ ?§[0-9]+/)) {
          citation = citation substr(tail, 1, RLENGTH)
          tail = substr(tail, RLENGTH + 1)
        }
        if (tail !~ /^ (of the sdd kit|do kit sdd)([^[:alnum:]_]|$)/) {
          printf "%s:%d: bare %s\n", FILENAME, FNR, citation
          failed = 1
        }
      }
    }
    END { if (failed) exit 1 }
  ' "$@"
}

adr_citation_probes() {
  local f box fixture out expected rc=0 scan_desc fixture_desc
  local -a files=()
  scan_desc='adr citation: no hat, template or command cites a kit ADR by its bare number'
  fixture_desc='adr citation: a bare ADR number in a fixture hat is refused by name'
  for f in "$ROOT"/agents/*.md "$ROOT"/templates/*.md "$ROOT"/commands/*.md; do
    [ "$f" != "$ROOT/agents/sdd-kaizen.md" ] || continue
    files+=("$f")
  done
  if out="$(check_adr_citations "${files[@]}" 2>&1)"; then pass "$scan_desc"
  else fail "$scan_desc"$'\n'"$out"; fi

  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-hat-adr-XXXXXX")" || { fail "$fixture_desc (mktemp failed)"; return; }
  PROBE_BOXES+=("$box")
  fixture="$box/sdd-fixture.md"
  cat > "$fixture" <<'EOF'
(ADR 0018 §3).
(ADR 0018 §3 of the sdd kit) and (ADR 0021).
(ADR 0018 §3 do kit sdd).
[ADR 0011 of the sdd kit](docs/adr/0011.md) and [ADR 0011 do kit sdd](docs/adr/0011.md).
(ADR 0023
of the sdd kit).
EOF
  expected="$(printf '%s:1: bare ADR 0018 §3\n%s:2: bare ADR 0021\n%s:5: bare ADR 0023\n' "$fixture" "$fixture" "$fixture")"
  out="$(check_adr_citations "$fixture" 2>&1)" || rc=$?
  if [ "$rc" -eq 1 ] && [ "$out" = "$expected" ]; then pass "$fixture_desc"
  else fail "$fixture_desc (rc $rc)"$'\n'"$out"; fi
}

hat_rename_case() (
  local REPO_ROOT="$1" from="$2" to="$3" outside="$4" mode="${5:-committed}" before names
  # The guard reads these values from its caller.
  # shellcheck disable=SC2034
  local DRY_RUN=0 LAST_PHASE_STEP=REVIEW LAST_PHASE_GIT_LABEL=sdd:REVIEW:0123abcd
  # shellcheck disable=SC2034
  local LAST_PHASE_MCP_SEEN=0 LAST_PHASE_TOOLS_LEAKED=0
  # Load just the real guard and its Git readers. This fixture supplies the hat's writes.
  # shellcheck disable=SC1090
  source <(sed -n '/^hat_guard_arm() {/,/^}/p; /^hat_reflog_lines() {/,/^}/p; /^hat_diff_names() {/,/^}/p; /^hat_reflog_window() {/,/^}/p; /^hat_status_lines() {/,/^}/p; /^hat_path_allowed() {/,/^}/p; /^hat_guard_check() {/,/^}/p' "$ROOT/bin/sdd")
  phase_hat() { printf 'sdd-reviewer\n'; }
  hat_writes() { printf 'allowed/*\n'; }
  warn() { :; }
  pipeline_log_line() { :; }

  git init -q "$REPO_ROOT" && cd -- "$REPO_ROOT" || return 1
  git config core.logAllRefUpdates true && git config diff.renames true &&
    git config commit.gpgsign false &&
    git config user.name fixture && git config user.email fixture@example.com &&
    mkdir -p allowed && printf 'fixture text\n' > "$from" &&
    git add -- "$from" && git commit -qm 'add rename fixture' || return 1
  before="$(git rev-parse HEAD)" || return 1
  if [ "$mode" != pre-existing ]; then hat_guard_arm; fi
  git mv -- "$from" "$to" || return 1
  if [ "$mode" = committed ]; then
    GIT_REFLOG_ACTION="$LAST_PHASE_GIT_LABEL" git commit -qm 'move rename fixture' || return 1
    names="$(git diff --name-status "$before" HEAD)" || return 1
  else
    names="$(git diff --cached --name-status)" || return 1
  fi
  if [ "$mode" = pre-existing ]; then hat_guard_arm; fi
  test "$names" = "$(printf 'R100\t%s\t%s' "$from" "$to")" || return 1

  hat_guard_check REVIEW "$before"
  if [ "$mode" = committed ]; then test -n "$HAT_WINDOW_OWN" || return 1; fi
  test -z "$FOREIGN_COMMIT_WHY" || return 1
  if [ -n "$outside" ]; then
    [[ "$HAT_CROSSED_WHY" == *"touched 1 path(s) outside its writes: $outside" ]]
  else
    test -z "$HAT_CROSSED_WHY"
  fi
)

hat_rename_probes() {
  local box desc='hat checks both paths of a renamed fixture file' in_result=0 out_result=0 inside_result=0
  box="$(mktemp -d -t sdd-hat-rename-XXXXXX)" || { fail "$desc (mktemp failed)"; return; }
  PROBE_BOXES+=("$box")
  hat_rename_case "$box/in" outside.txt allowed/note.txt outside.txt && in_result=1
  hat_rename_case "$box/out" allowed/note.txt outside.txt outside.txt && out_result=1
  hat_rename_case "$box/inside" allowed/note.txt allowed/other.txt '' && inside_result=1
  if [ "$in_result $out_result $inside_result" = '1 1 1' ]; then
    pass "$desc"
  else
    fail "$desc (in=$in_result, out=$out_result, inside=$inside_result)"
  fi
}

hat_staged_rename_probes() {
  local box
  box="$(mktemp -d -t sdd-hat-staged-rename-XXXXXX)" || { fail 'staged rename fixture unavailable'; return; }
  PROBE_BOXES+=("$box")
  if hat_rename_case "$box/staged" outside.txt allowed/note.txt outside.txt staged; then
    pass 'hat checks both paths of a staged rename'
  else
    fail 'hat checks both paths of a staged rename'
  fi
  if hat_rename_case "$box/pre-existing" outside.txt allowed/note.txt '' pre-existing; then
    pass 'hat separates pre-existing staged renames from session changes'
  else
    fail 'hat separates pre-existing staged renames from session changes'
  fi
}

hat_rename_probes
hat_staged_rename_probes
qa_agent_probes
hat_promise_probes
command_approval_probes
docker_plan_probes
command_relay_probes
command_worktree_probes
command_worktree_return_probes
command_branch_cwd_probes
command_planner_unregistered_probes
command_before_probes
command_grill_probes
command_acceptance_probes
background_question_probes
doc_finding_prs_probes
doc_plan_only_probes
doc_operator_probes
publisher_stamp_probes
publisher_head_probes
publisher_body_probes
boot_probes
help_probes
release_probes
release_stamps_probes
reviewer_delta_probes
blocked_way_out_probes
reviewer_later_code_probes
judge_base_probes
judge_sweep_probes
checkpoint_and_todo_prose_probes
simplicity_and_admission_probes
adr_citation_probes
selftest || exit $?
if [ "$fails" -eq 0 ]; then printf '  ok    %d hat(s) declare their boundary\n' "$n"; exit 0; fi
printf '%d hat check(s) failed\n' "$fails" >&2
exit 1
