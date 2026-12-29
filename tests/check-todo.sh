#!/usr/bin/env bash
# Shape sensor for a findings file (TODO.md) — the kit's own, and any target's that adopted the
# skeleton of templates/todo.md.
#
# The skeleton: exactly two `##` sections, each followed on the very next line by its marker —
# `<!-- sdd:open -->` (the findings) and then `<!-- sdd:decided -->` (one-line records of what was
# refuted, decided or accepted, which have no commit to close them). The heading text above each
# marker is free and written in OUTPUT_LANG; the markers are the contract, identical everywhere.
# The findings section runs from its marker to the next `##`, never to the end of the file.
#
# The file grew to 861 lines because two rules existed only as prose and nobody enforced them:
# a finding fits on a few lines, and a closed finding leaves. Prose alone lost that argument —
# the median item had reached 10 lines and 14 resolved items were still sitting in "Aberto".
#
# What it measures, per top-level item:
#   1. the item opens with `- [ ] **<title>**`
#   2. no ticked box: a closed finding is DELETED after its PR merges, never `- [x]`
#   3. a non-empty backticked token BEFORE the last ` — ` separator — the `file:line` anchor.
#      Position matters: every well-formed item ends with "found by `<agent>`", so "a backtick
#      somewhere" is satisfied by the attribution alone and an anchorless wish would pass.
#   4. a `(YYYY-MM-DD)` on the item's LAST content line — the found-by field the DOCS phase
#      audits every mission. Anchoring on the last line rather than anywhere in the body is
#      deliberate: a date buried mid-item is a measurement, not attribution. The line of rule 6 is
#      never that line: under it, rule 4 reads the last line that is not one, so the dates of the
#      returns cannot stand in for the found-by.
#   5. at most CAP content lines; the long analysis lives in the handoff the item cites. The cap
#      counts PHYSICAL lines, so it carries a width: no physical line of the findings section holds
#      more than WIDTH_CAP (120) CHARACTERS. Without it, 1794 characters on one line passed as one.
#      Characters and not bytes — mawk counts bytes, and a probe of accented text proves the rest.
#      One line is exempt (issue #257, lote 8): after the indent, ONE span in the anchor grammar,
#      the anchor of a file whose path alone outgrows the cap (117 characters, measured in a target
#      repo); its `(symbol)` goes on the next line. The grammar is `path:N` (or `:N-M`, `:N,M`),
#      the line REQUIRED — a whole-file anchor writes `:1` — and the path in printable ASCII with a
#      `.` or `/` and no `:`. DECLARED: that line has no width cap, and nothing measures that it is
#      the item's anchor rather than an anchor-shaped token; but no blank of any kind, a URL scheme
#      or a non-ASCII byte fits in the span, so no prose rides on it. A non-ASCII path loses the
#      exemption (fail-safe). A refused line that carries a path-shaped span is told that exit.
#      The line of rule 6 is the other exception, to both halves, each with its own reach: the
#      FIRST token line of an item, whatever its shape, is not a content line of the cap, and EVERY
#      token line that parses has no width cap.
#   6. at most ONE line of returns, `RECURRED <n>: <where> (YYYY-MM-DD)[; <where> (YYYY-MM-DD)]*`,
#      indented, and the item's LAST physical content line. It lists the times the finding came
#      BACK — from another project, mission or session — and only those: the first sighting stays
#      in the found-by. `<n>` is decimal with no leading zero, at least 1, and the number of
#      entries; `<where>` is `[A-Za-z0-9][A-Za-z0-9._/-]*` (ASCII, so no blank, no `#` and no
#      backtick); no `<where>` twice; the dates go oldest first, a tie allowed, with month 01-12 and
#      day 01-31 compared as strings, no calendar. Trailing blanks are tolerated. The token is
#      RECURRED_TOKEN below, a contract the issue mirror reads, English in every OUTPUT_LANG; any
#      other spelling (`Recurred`, a translation) is ordinary prose and counts toward the cap.
#      Exempt from the width only when the grammar holds: a line that opens with the token and a
#      blank and breaks it is held to 120 characters and refused by name. Either way such a line is
#      kept out of the body and of rule 4, and the FIRST one out of the cap too — the item already
#      fails on the RECURRED message, and counting the line again would only stack messages on the
#      same defect. Every token line after the first IS a content line of the cap: the message for
#      a second one carries no count, and it was the cap message, which does, that had to bound
#      them under `--baseline`. With two or more, only the last is parsed for the RECURRED
#      messages; the width still parses every one, so each that parses is exempt from it and each
#      that does not is held to 120. A `<where>` has no length limit. The messages name the line the
#      item OPENS on, as rules 1, 3, 4 and the cap do, so a `--baseline` key does not move when the
#      line of returns changes.
#   7. in a file that NUMBERS its items — one open item whose title opens with `**<digits>. ` — a
#      bare `#N` in the body of an open item is refused when N is the number of an item of the
#      file: to one reader it is item N, to another PR N (measured twice in magic_tutor). Bare means
#      the byte before the `#` is not an ASCII letter, a digit, `.`, `_`, `/` or `-` (glued to
#      `owner/repo#N`, a file), and the word before it, across blanks, is not `PR`, `PRs`, `issue`
#      or `issues` in any case — blanks and not one space, because a wrapped line reaches the body
#      joined with its indent. The message names the line the item OPENS on, like rules 1 to 6, and
#      the exits: `item N`, or `PR #N` / `owner/repo#N`. A file that numbers nothing — this kit's
#      own — is untouched. DECLARED: the numbers come from open items only, never from the decided
#      records; a `#N` inside a code span is read like any other.
#   8. under `--baseline <ref>` only, a bare `PR #N` or `PRs #N` of an open item — outside code
#      spans and fenced lines, the word `PR`/`PRs` with no letter, digit or `_` glued before it,
#      blanks or none before the `#` —
#      passes only when a commit subject of `git log HEAD <ref>` cites `#N` (`#7` never answers for
#      `#70`). A bare PR number is a merged pull request of THIS repository: the issue mirror links
#      it here. The message names the line the item opens on and the exit, `owner/repo#N`, also for
#      a pull request of this repository that has not merged. The ref's copy is scanned the same
#      way, so a number the ref already had is inherited. A shallow clone, or a log that cannot be
#      read, refuses nothing and says so in one `note` line. DECLARED: `issue #N` is not read; a
#      `#N` of another repository that matches a local PR passes; with no `--baseline` nothing of
#      this rule is read, so the kit's own suite, which checks TODO.md without it, never runs it.
#
# And per decided record: `- **<title>** — …`, one physical line, a code span after the title (the
# pointer to the evidence) and a `(YYYY-MM-DD)` at the end. Records are not counted as findings.
# A record carries no line of returns: one under it is refused as a continuation, because a decided
# finding that comes back goes to the owner, who decides whether to reopen it, and is not counted.
#
# What it deliberately does NOT measure: whether the prose is any good — human judgement on the
# diff. Whether the anchor still points at real code USED to sit in this sentence too, and 63 of 85
# anchors of this kit's own TODO.md rotted under it. It is measured now (ADR 0011), in the lint:
# the first path-shaped span AFTER the bold title must name a regular file of the CHECKED file's
# repository, and the span right after it, in parentheses — `path:N` (`symbol`), the DESIGNATED
# symbol, 4+ characters — must occur in that file within 10 lines of the anchored line — anywhere
# in it for a whole-file anchor (no line, or `:1`). It is the only span measured (ADR 0015 §2): any
# span of the head used to count, and one that occurs all over the file answered for a rotten
# anchor. "Of the repository" is judged on the RESOLVED file (`realpath -e` under the resolved
# base), so a `..` that climbs out and a symlink pointing out are refused like a missing file; a
# title with no closing `**` has no end, so its item has no anchor at all.
# `--anchors <file> [<prefix>]` reports the same rule alone, for re-anchoring in bulk.
#
# And what it deliberately REFUSES in the findings section: fenced blocks, bare list markers,
# lazy column-0 continuations, and every task-item shape that is not `- [ ] **<title>**` at
# column 0. (Indented code blocks are NOT detected — an earlier version of this line claimed they
# were. Inside an item they are absorbed as content; the line cap is what bounds them.)
# That is stricter than CommonMark on purpose. Six adversarial rounds proved that a sensor which
# tries to decide what is code and what is a finding will get it wrong in a new way every time —
# every fail-open this file ever had lived in that decision. Forbidding the construct is one rule
# that cannot desync, and it costs nothing real: no finding carries a code block, and the 8-line
# budget leaves no room for one. A sensor should refuse what it cannot safely parse, not guess.
#
# Every rule above is STRUCTURAL — punctuation, backticks, a date — never a Portuguese word.
# That is on purpose and it is the reason this file needs no entry in tests/lang-allowlist.txt
# and no exclusion from check-lang's surface(): TODO.md is content in OUTPUT_LANG, so a sensor
# keyed on the Portuguese words of the found-by field would both break in an English target repo
# and widen the exact coverage hole that TODO.md already records against check-lang's surface().
# The two section markers, the token of rule 6 and the four tracker words of rule 7 (PR, PRs,
# issue, issues) are the only WORDS this file reads, and they are English on purpose — the same
# rule that keeps status tokens English inside a pt-BR checkpoint.
# The previous version found the section by `^## Aberto`, a Portuguese heading, and was the one
# exception to this paragraph: in a target whose findings sat under another heading it read the
# whole file.
#
# Usage: tests/check-todo.sh                (selftest, then check TODO.md — what run-all.sh calls)
#        tests/check-todo.sh --selftest     (probes only)
#        tests/check-todo.sh --check <file> [--allow-empty] [--baseline <ref>]
#                                           (check one file, no selftest — used BY the selftest to
#                                            exercise the real reporting path without recursing, and
#                                            by anyone checking a target's TODO.md; --allow-empty
#                                            accepts zero findings, which the kit's own file never is;
#                                            --baseline fails only on the violations <ref>'s copy of
#                                            the file did not have, keyed by message and line text)
#        tests/check-todo.sh --count <file> (print the parser's item count, even when the lint
#                                            fails — for tools that mirror the findings elsewhere
#                                            and must prove their own parser agrees)
#        tests/check-todo.sh --findings-baseline <file> <baseline>
#                                           (require one matching todo-findings entry)
#        tests/check-todo.sh --resolved <file>
#                                           (valid RESOLVED by values outside code in open items:
#                                            line<TAB>hash[,hash…]<TAB>title)
#        tests/check-todo.sh --anchors <file> [<prefix>]
#                                           (measure the anchors only — ADR 0011 — of every open item,
#                                            or of those whose anchor starts with <prefix>; one
#                                            `FAIL  line …` per violation, then one summary line)
#        tests/check-todo.sh --projected-merge <base> <head> <repo-relative-file>
#                                           (measure anchors and duplicate open item numbers in
#                                            the clean merge of two local commits)
#
# Env: SDD_TODO_FILE overrides which file the no-arg form checks; SDD_TODO_CAP overrides the
#      per-item line budget (a positive integer; anything else exits 95).
#
# ── Known limits, stated so nobody re-discovers them as surprises ──────────────────────────────
# The selftest is this file's own harness, and a harness cannot fully test itself. Three one-line
# edits make every failure green: `return "$SELFTEST_RC"` -> `return 0`, dropping the `|| exit $?`
# from the default dispatch, and neutering an assertion body. That is not a hole this file can
# plug from the inside, and NOTHING OUTSIDE COVERS IT EITHER: `tests/check-mutation.sh` catalogues
# sabotages of `bin/sdd` only, and `tests/run-all.sh` skips this sensor under `SDD_MUTANT`. An
# earlier version of this comment claimed that catalogue as a safety net; it is not one, and
# saying so was the same label-instead-of-artifact failure the kit forbids everywhere else.
# What the selftest DOES defend is the rules that carry a probe — most of them, not all. Each
# probe asserts its own message; there is a floor on the probe count and a FAILS counter
# independent of `fail_rc`. Rules known to be unprobed are listed in TODO.md, not papered over.
#
# The two rules added last (the code-span-aware tail cut, and the box that lands on the line after
# its marker) went through their own adversarial pass: 13 degradations, 12 dead. The one SURVIVOR
# of that round was a probe, not a rule — the unticked-box fixture used an empty marker and
# asserted the loose word "bare", so the MARKER rule answered for it and the box rule could be
# narrowed to `[xX]` with the selftest still green. It reads the exact message now, over the link
# reference carrier, which only the box rule can catch.
#
# What survives, named rather than hidden — and stated as TWO edits, because "not reachable in one
# edit" is what this comment used to say and the r2 review of 20260818-lote-facil measured it to be
# false: replacing the bodies of assert_clean, assert_says and assert_rc with `return 0` left the
# file printing `88 probe(s), the sensor measures what it claims`, rc 0. The floors counted CALL
# SITES, and every call site was still there. The negative controls above close that; what is left
# needs two edits each, and each half alone turns the file red:
#   - lowering a floor AND deleting the probes it counts
#   - neutering a helper AND discarding the `cfail` verdict of its control
#   - deleting `selftest ||` from the dispatch AND the coupling in check_file that refuses it
#
# Not measured, on purpose: whether the prose is any good, and whether a finding is worth keeping.
# Both are human judgement on the diff. The anchor is measured (ADR 0011, lint and `--anchors`), and its
# limits are declared rather than hidden: only the FIRST anchor of an item is read, so a secondary
# `(+ other/path:N)` stays unmeasured; a whole-file anchor (`:1`) is weaker than a line anchor by
# design; and the designated symbol is the AUTHOR's choice — designate one that occurs everywhere
# (`local`, `printf`) and the distance is satisfied near almost any line. Designating moved that
# choice from the sensor's guess to a span a reviewer reads; the 4-character minimum narrows it,
# nothing here closes it. A target's items written before the slot are each one violation, which
# `--baseline <ref>` reads as inherited — only an item written without it after <ref> is new.
# A glob can never anchor: the refusal is spelled out although the quoted `-f` would refuse it
# anyway, because a sabotage that EXPANDS the glob is the one that would let it pass.
#
# ── Declared debt, admitted here instead of into the backlog (the D15 rule of CLAUDE.md) ────────
# A finding earns a TODO.md entry when the sensor CLAIMS to measure what it does not (fail-open)
# or when the defect has a consumer outside the kit's own suite. None below is either: each fails
# CLOSED or costs only cosmetics, and the only reader they inconvenience is whoever writes in this
# repo's own TODO.md.
# Written down is the point — declared debt is a limit, undeclared debt is the fail-open this whole
# header exists to refuse.
#
#   - TWO well-formed shapes are REFUSED. A code span opened with a DOUBLE backtick and carrying an
#     em-dash inside (the parity count reads ```` `` ```` as two delimiters), and a continuation line
#     that OPENS with `[x] ` — which is exactly what a finding ABOUT the box rule looks like, and
#     whose `flush()` then cascades three more false violations. Fixing the first means consuming
#     RUNS of backticks; the second means exempting the box while `initem` is on. Until then, write
#     around them: single backticks, and never start a continuation line with a bracketed letter.
#     Measured by sdd-reviewer in 20260818-lote-facil (2026-08-19).
#   - The ORDERED-LIST branch of the bare-marker rule has no probe of its own: dropping
#     `[0-9]+[.)]` from the class leaves the selftest green, because the bare-box rule catches the
#     item by another road. The redundancy is accidental rather than designed, and what it costs is
#     the specific message ("bare list marker") going quiet — never a violation going unreported.
#     Measured by sdd-reviewer in 20260818-lote-facil (2026-08-18).
#   - The in-awk marker comparison (`t == omark` under each `##`) accepts two loosenings that no
#     probe tells apart: `index(t, omark)` in place of the equality, and a leading `[ \t>]` allowed
#     before the marker. Both survive the selftest, and both only change the MESSAGE: the file is
#     already refused by has_open_marker (rc 99) or by another violation, so the run stays red. A
#     limit by the D15 rule, decided in the grill of 20260925-o-sensor-le-o-que-a-ancora-diz, and
#     the reason issue 70 calls them b4/b5 and closes the other five with probes.
#   - The 120-character WIDTH cap (rule 5) reads the open section only. A decided record has no
#     width cap, and that is a choice, not an oversight: the record must be ONE physical line (a
#     continuation is refused), so a cap there would force cutting the pointer or the date rather
#     than moving prose to a continuation. What bounds it is the format — title, one pointer, a
#     date — and three records of this repo's TODO.md run 178 to 249 characters under it. Found
#     by /codereview on feat/todo-esqueleto-neutro (2026-09-25).
#   - The found-by rule (tail_of) asks whether the tail HAS a code span, not whether it NAMES an
#     agent: a decoy span sitting later in the tail satisfies the presence check and names
#     nobody (the differential is in the comment beside that rule, in the awk program below). It
#     stays because it costs only cosmetics — the ok line never claims an agent — and practice
#     already accepts a found-by that is not an agent: 3 live items carry a prose tail (a session,
#     a triage) whose only span is a branch, a slug or a command. ⚠️ DECLARED LIMIT (D15), moved
#     here from TODO.md in 20261003-lote-3-a-catraca-desce.
#   - Rule 6 measures the SHAPE of the line of returns, never its truth. Nothing reads whether an
#     entry is a real return rather than a mission re-reading its own finding (the inflation the
#     design names as an anti-goal), whether it repeats the project or mission of the found-by,
#     whether a date is a real day (2026-02-31 passes) or no older than the first sighting. Two
#     `<where>` that differ only in case are two. A token line that parses has no width cap and no
#     limit on its entries, and a `<where>` has no length limit: the grammar admits no blank, but a
#     sentence joined by hyphens is one `<where>` and passes. Under `--baseline`, an item that
#     inherited a RECURRED message can have its token lines edited with no new violation while the
#     messages stay the same. The bound is the cap and the width: every token line after the first
#     counts as a content line, so the item holds at most CAP content lines plus ONE token line —
#     or, when it inherited a cap message, the number that message carries, which any added line
#     moves — and a token line that does not parse is held to 120 characters.
#     With two or more token lines only the last is parsed for the RECURRED messages; the others
#     answer to that bound, to the one-line message, and to the grammar only through the width:
#     each that parses has no width cap, each that does not is held to 120 characters. Each is
#     judgement on the diff or fails closed.
#     Decided in the design of docs/superpowers/specs/2026-10-23-reincidencia-no-todo-design.md
#     (2026-10-23); the bound was measured false in its task review (30 extra lines, rc 0) and is
#     the cap since then.
#
# TWO measured weaknesses, stated rather than hidden. The first is the header: nothing here
# models a fence, so a stray or unbalanced fence in the header — which makes GitHub render the
# whole findings section as a code block — is NOT detected. Four mechanisms tried to catch it and
# all four were worse than the gap: two failed silent, and the last also failed RED on an inline
# code span, on a nested example, and on the header showing the very shape rule 1 enforces.
# Detecting it correctly needs a CommonMark parser, which this file must not be. The blast radius
# is bounded and visible: the ticked-box rule never depended on fences, so no closed finding can
# hide behind one, and a file rendering as code is obvious to the first human who opens it.
#
# ⚠️ That last sentence was FALSE for two missions, and not because of fences: the ticked rule is
# per-line and demanded the marker and the `[x]` together, while GFM ticks a box whose marker line
# vanished from the AST. Two carriers did it and both are refused by name now, with the bare-box
# rule beside the ticked one. The claim above is true again, and it is worth remembering that it
# read as true while it was not.
#
# The one that used to be left: rule 3 asks for a backticked token before the last separator, so an
# item whose TITLE carries inline code satisfied it without an anchor — 45 of the 46 findings of
# that day would have passed with their `file:line` deleted. The anchor rule closes it: the anchor
# is looked for after the title and must name a real file, so a title span no longer stands in.
#
# The third used to live here — rule 4 splitting on the last ` — ` without knowing code spans, so
# an em-dash inside the attribution backticks misreported a well-formed item. Closed: last_sep()
# skips any separator sitting at an odd backtick depth. It was a false ALARM rather than a
# fail-open, and those cost the sensor the trust that makes it worth reading.
#
# DECLARED LIMITS (D15), moved here from TODO.md: (issue #556) `--baseline` does not say that an open
# item's title was swapped, which cuts it from its mirrored issue; the mirror's plan reports the pair
# as `RENAME?`. (issue #634) two open items anchored to the same symbol pass: nothing here looks for
# duplicates.
#
# Exit codes, one per cause, FIRST failure wins — a shared or last-write-wins code would leave
# the reader unable to tell which failure happened:
#    0  clean          1  the file has shape violations
#   89  no temp dir (the probes never ran)   90/91/92  a selftest probe failed
#   93  findings file not named, missing or unreadable   94  fewer items than the floor
#   95  SDD_TODO_CAP is not a positive integer   96  unknown option
#   97  the selftest was poisoned on purpose (a probe of the dispatch, never a real run)
#   98  the bare path reached check_file without the selftest
#   99  no `<!-- sdd:open -->` marker — the findings section is never guessed
#   88  --baseline <ref> is not a commit, or the file is outside a git repository

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

SELF="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TODO="${SDD_TODO_FILE:-$ROOT/TODO.md}"
CAP="${SDD_TODO_CAP:-8}"
# The width half of rule 5: a physical line of the findings section holds at most this many
# CHARACTERS. Not an env knob on purpose — the line cap is tunable per target, the shortcut is not.
WIDTH_CAP=120
# The token of rule 6, the line that counts the returns of a finding. A contract, English in every
# OUTPUT_LANG like the two markers below, and this declaration is read by the issue mirror
# (todo-to-github-issues) with `^RECURRED_TOKEN="([A-Z]+)"[ \t]*$`: keep it at column 0, in double
# quotes, alone on its line. The sensor hands it to awk as `rtok`, and the awk program never spells
# the word itself.
RECURRED_TOKEN="RECURRED"
# The section markers, like the kit tokens inside an item, are English on purpose. The heading
# above each one is content in OUTPUT_LANG (`## Aberto`, `## Open`,
# anything), so a sensor keyed on the heading text would work in one language and go quietly blind
# in every other one. That is what happened: the previous version located the section by
# `^## Aberto`, and in a target whose findings live under another heading it fell back to "the
# whole file is findings" and reported thousands of violations about prose it was never meant to
# read.
OPEN_MARKER='<!-- sdd:open -->'
DECIDED_MARKER='<!-- sdd:decided -->'
OPEN_MARKER_ERE='^<!-- sdd:open -->[[:space:]]*$'
# The item floor. 1 by default: a count of zero fails only when the open section still holds item
# lines (open_item_lines), which means the parser broke. An empty backlog passes — it is the state
# this sensor exists to reach, and the kit's own file reached it in batch 6, where "at least one
# item" failed the very run it existed to allow. `--check <file> --allow-empty` lowers it to 0 and
# skips the comparison, as a target with no findings yet always could.
FLOOR=1

# valid_cap <value> — a cap that is not a positive integer would be compared as a STRING by awk
# ("9" > "abc" is false), silently switching the line budget off. Zero is rejected too: it is a
# number, but it would fail every item and the error text promises "positive".
valid_cap() {
  case "${1:-}" in
    '' | *[!0-9]*) return 1 ;;
    *) [ "$1" -gt 0 ] 2>/dev/null || return 1 ;;
  esac
}

# todo_awk <file> <cap> <lint|count|anchors|resolved> — one parser, four views.
#
# The count shares this parser instead of getting its own `grep -c`: TODO.md documents its own
# format inside a ```md block whose example line is itself an unchecked item, so a grep counts one
# more than the parser sees. Two mechanisms answering the same question is how they drift.
#
# ── Why lint does not track fences ─────────────────────────────────────────────────────────────
# Six adversarial rounds, and every single fail-open lived in the fence logic: a one-way latch, a
# four-backtick block closing on an inner marker, an inline code span opening a phantom block, a
# closer carrying an info string, a 4-space indent that CommonMark calls a code block. The cause
# was never any of those — it was that this file had drifted into writing a CommonMark parser in
# awk, and markdown is genuinely hard.
#
# So it stopped. The findings section of TODO.md contains NO fenced block — the only one is the
# format example in the header — so the parser skips the header (everything above the open
# marker) wholesale and forbids fences after it. Nothing to desync, and every shape that used to hide behind a fence is now judged by
# a rule that never looks inside fences. The resolved view is read-only and skips their contents
# so an example in an invalid file cannot supply a resolution hash.
# unassignable <path> — the path as grep and awk must be handed it.
# A bare path shaped like `name=value` is eaten by awk as a variable ASSIGNMENT, and awk then
# reads stdin instead of the file — the sensor would happily lint whatever it was handed and
# report "ok". mawk has no `--` for operands, so the fix is to make the path un-assignable.
# `name=value` is a variable ASSIGNMENT to awk and `-` is stdin to both grep and awk; either way
# the file is never opened and the sensor reports about something else entirely. Shared by every
# reader of the file, because the marker lookup below is a second reader and would reopen the hole.
unassignable() {
  case "$1" in [A-Za-z_]*=* | -) printf './%s' "$1" ;; *) printf '%s' "$1" ;; esac
}

# has_open_marker <file> — does the file carry the open-section marker, alone on its line?
# Anchored at both ends: a marker QUOTED in prose (the seed explains it in its own preamble) is
# documentation, and an unanchored match would call that file sectioned.
has_open_marker() { grep -qE "$OPEN_MARKER_ERE" "$(unassignable "$1")" 2>/dev/null; }

# open_item_lines <file> — the item lines of the open section, counted by a reader INDEPENDENT of the
# parser: every line opening with `- [ ]` between the open marker and the decided marker (the whole
# file when it carries no open marker). The floor compares it with the parser's count. Fences are
# not skipped: the findings section refuses them in the lint, which runs before the floor, and the
# preamble's fenced example lies above the open marker. DECLARED (D15): with a correct parser the two
# counts agree, so the floor's FAIL has no content world — it decides which failure a broken parser
# produces (94, "did the format change?") instead of a green "0 finding(s)".
open_item_lines() {
  local marked=0
  has_open_marker "$1" && marked=1
  awk -v om="$OPEN_MARKER" -v dm="$DECIDED_MARKER" -v marked="$marked" '
    BEGIN { on = !marked }
    { l = $0; sub(/[ \t\r]+$/, "", l) }
    l == om { on = 1; next }
    l == dm { on = 0; next }
    on && /^- \[ \]/ { n++ }
    END { print n + 0 }' "$(unassignable "$1")"
}

todo_awk() {
  local marked f
  f="$(unassignable "$1")"
  # Whether the file is sectioned at all is decided here; WHERE each section begins is decided in
  # awk, by the marker under each `##`. Unmarked (a probe fixture) means the whole file is the
  # findings section — a path only the probes reach, because check_file refuses an unmarked file
  # (rc 99) before it ever asks the parser.
  marked=0
  has_open_marker "$f" && marked=1
  # LC_ALL=C: every awk reads this program the way mawk does, byte by byte. gawk in a UTF-8 locale
  # refuses the byte class of rule 5 at PARSE time ("Invalid collation character: /[\200/"), and
  # every run of this sensor died — measured with gawk 5.2.1 under C.UTF-8 (PR #167 review).
  LC_ALL=C awk -v cap="$2" -v wcap="$WIDTH_CAP" -v rtok="$RECURRED_TOKEN" -v mode="$3" -v marked="$marked" -v omark="$OPEN_MARKER" -v dmark="$DECIDED_MARKER" '
    # How many backticks occur in text. Byte-based like everything else here, and that is safe:
    # a backtick is ASCII, so no multibyte character can contain one as a byte.
    BEGIN { sect = marked ? 0 : 1 }   # 0 preamble, 1 open, 2 decided, 3 under a stray H2
    function backticks(text,   n, i, p) {
      n = 0; i = 1
      while ((p = index(substr(text, i), "`")) > 0) { n++; i = i + p }
      return n
    }
    # Byte offset of the last " — " separator that is NOT inside a code span, 0 when there is none.
    #
    # ⚠️ index()/substr(), never a regex with a negated em-dash class. The awk this repo runs is
    # mawk, BYTE-oriented whatever the locale: `[^—]` is the negated byte set {0xE2,0x80,0x94},
    # so any character from U+2000..U+2FFF in the tail — every curly quote, ellipsis, en-dash,
    # bullet and arrow — broke the match and the anchor rule failed OPEN on ordinary punctuation.
    #
    # ⚠️ The code-span test is a BACKTICK PARITY, not a code-span model — this file does not write
    # CommonMark parsers, and six adversarial rounds are why. An odd number of backticks before an
    # offset means the offset is inside a span; that is exactly the precondition, and it needs no
    # knowledge of fences, of multi-backtick delimiters or of nesting. Without it the cut landed
    # inside `a — b` and reported "the last field names no `<agent>`" on an item whose attribution
    # was perfectly well formed — a FALSE ALARM, which costs the reader the trust that makes the
    # sensor worth reading. An unclosed backtick makes every later separator read as "inside", so
    # the cut moves left and the item is reported malformed: the honest answer, since it is.
    function last_sep(text,   sep, i, p, last, at) {
      sep = " — "; last = 0; i = 1
      while ((p = index(substr(text, i), sep)) > 0) {
        at = i + p - 1
        if (backticks(substr(text, 1, at - 1)) % 2 == 0) last = at
        i = at + length(sep)
      }
      return last
    }
    # The anchor lives BEFORE the last separator, the agent name AFTER it. Position, not presence:
    # every well-formed item ends with "found by `<agent>`", so "a backtick somewhere" is satisfied
    # by the attribution alone and an anchorless wish would sail through. Checking both ends also
    # catches the item whose last field is not the attribution at all.
    function head_of(text,   last) { last = last_sep(text); return last == 0 ? "" : substr(text, 1, last - 1) }
    function tail_of(text,   last) { last = last_sep(text); return last == 0 ? "" : substr(text, last + length(" — ")) }
    # Every backticked span of text, each prefixed by a TAB. index()/substr() and never a negated
    # class, the mawk rule above. An unclosed backtick ends the walk: what follows is not a span.
    # A span whose only separation from the span before it is blanks and an opening parenthesis,
    # and which the closing parenthesis follows at once, is tagged with an \035 byte: that is the
    # slot of the format, the symbol the anchor designates. Both sides, because the left alone took
    # `(`sym` with no `)` and `(`sym` and more)` for a slot (PR #222). Which span it must follow is
    # decided by the caller, which knows the anchor; here only the adjacency is read, the one fact
    # the list of spans loses.
    function spans(text,   out, rest, p, q, gap, sp) {
      out = ""; rest = text
      while ((p = index(rest, "`")) > 0) {
        gap = substr(rest, 1, p - 1)
        rest = substr(rest, p + 1)
        if ((q = index(rest, "`")) == 0) break
        sp = substr(rest, 1, q - 1)
        if (gap ~ /^[ \t]*\($/ && substr(rest, q + 1, 1) == ")") sp = "\035" sp
        out = out "\t" sp
        rest = substr(rest, q + 1)
      }
      return out
    }
    # Rule 6, the line that counts the returns of a finding: the token, a blank, the number, a colon
    # and a blank, then entries of the shape WHERE (YYYY-MM-DD) separated by a semicolon and a blank.
    # Handed the line WITHOUT its indent. The answer is empty for a well-formed line, the message of
    # its FIRST violation otherwise, and not-recurred for a line that does not open with the token
    # and a blank, which is prose and never measured here. index() and substr() cut the line and
    # ASCII classes judge the pieces: no split, no match, no interval braces, the mawk rule above.
    # Trailing blanks are dropped, as at the end of every other line this program reads. A date is
    # judged by STRING comparison, month 01 to 12 and day 01 to 31, never by a calendar; the dates go
    # oldest first with a tie allowed, since two missions can meet the same finding on one day. The
    # number is checked last: an entry that does not parse leaves nothing to count.
    function recurred_err(s,   rest, p, n, k, q, e, where, d, mm, dd, prev, seen) {
      if (substr(s, 1, length(rtok) + 1) != rtok " ") return "not-recurred"
      sub(/[ \t]+$/, "", s)
      rest = substr(s, length(rtok) + 2)
      p = index(rest, ": ")
      n = (p > 0) ? substr(rest, 1, p - 1) : ""
      if (n !~ /^[1-9][0-9]*$/) return rtok " opens with \"" rtok " <n>: \""
      rest = substr(rest, p + 2); k = 0; prev = ""; seen = "\034"
      do {
        k++
        if ((q = index(rest, "; ")) > 0) { e = substr(rest, 1, q - 1); rest = substr(rest, q + 2) }
        else { e = rest; rest = "" }
        if (e !~ /^[A-Za-z0-9][A-Za-z0-9._\/-]* \([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)$/)
          return rtok " entry " k " is not <where> (YYYY-MM-DD)"
        where = substr(e, 1, length(e) - 13); d = substr(e, length(e) - 10, 10)
        mm = substr(d, 6, 2); dd = substr(d, 9, 2)
        if (mm < "01" || mm > "12" || dd < "01" || dd > "31")
          return rtok " entry " k " is not <where> (YYYY-MM-DD)"
        if (index(seen, "\034" where "\034") > 0)
          return rtok " names " where " twice: one entry per project and mission"
        if (d < prev) return rtok " dates go oldest first"
        seen = seen where "\034"; prev = d
      } while (q > 0)
      if (n + 0 != k) return rtok " says " n ", lists " k
      return ""
    }
    # Rule 7, the bare #N. A # followed by digits is bare unless the byte before it is an ASCII
    # letter, a digit, a dot, an underscore, a slash or a hyphen (glued to owner/repo, a file, a
    # word), or the word before it, across blanks, is PR, PRs, issue or issues in any case. Blanks
    # and not one space: a wrapped line reaches this body joined with its indent. ASCII classes
    # only, the mawk rule above. Each candidate keeps the line its item opens on and the number;
    # END judges them, because a citation can come before the item it names.
    function bare_scan(text, at,   i, p, o, num, c, w) {
      i = 1
      while ((p = index(substr(text, i), "#")) > 0) {
        o = i + p - 1; i = o + 1
        num = substr(text, o + 1)
        if (!match(num, /^[0-9]+/)) continue
        num = substr(num, 1, RLENGTH)
        c = (o > 1) ? substr(text, o - 1, 1) : ""
        if (c ~ /[A-Za-z0-9._\/-]/) continue
        w = substr(text, 1, o - 1)
        if (w ~ /[ \t]$/) {
          sub(/[ \t]+$/, "", w)
          if (match(w, /[A-Za-z]+$/)) {
            w = tolower(substr(w, RSTART, RLENGTH))
            if (w == "pr" || w == "prs" || w == "issue" || w == "issues") continue
          }
        }
        ncand++; cand_at[ncand] = at; cand_n[ncand] = num + 0
      }
    }
    function nomarker(at) {
      if (mode == "lint")
        print "  line " at ": an H2 with no section marker on the next line — the skeleton has two, each followed by " omark " or " dmark
      if (oseen || dseen) sect = 3
    }
    # Mask paired backtick runs with a non-blank byte so their neighbours cannot form a record.
    function mask_inline_code(text,   prose, delim) {
      while (match(text, /`+/)) {
        prose = prose substr(text, 1, RSTART - 1)
        delim = substr(text, RSTART, RLENGTH)
        text = substr(text, RSTART + RLENGTH)
        if (match(prose, /\\+$/) && RLENGTH % 2) { prose = prose "`"; delim = substr(delim, 2) }
        if (delim != "" && match(" " text, "[^`]" delim "([^`]|$)")) {
          prose = prose "\034"
          text = substr(text, RSTART + length(delim))
        } else prose = prose delim
      }
      return prose text
    }
    function emit_resolved(   end_title, title, text, hash, hashes, paragraphs, n, i) {
      if (substr(first, 1, 8) != "- [ ] **") return
      end_title = index(substr(first, 9), "**")
      if (end_title <= 1) return
      title = substr(first, 9, end_title - 1)
      n = split(substr(body, 9 + end_title + 1), paragraphs, "\n")
      for (i = 1; i <= n; i++) {
        text = mask_inline_code(paragraphs[i])
        while (match(text, /(^|[^[:alnum:]_])RESOLVED by([ \t]+|$)/)) {
          text = substr(text, RSTART + RLENGTH)
          hash = text; sub(/[ \t].*$/, "", hash)
          if (hash !~ /^[0-9a-f]+$/ || length(hash) < 7 || length(hash) > 64) return
          hashes = (hashes == "" ? hash : hashes "," hash)
        }
      }
      gsub(/\t/, " ", title)
      if (hashes != "") print start "\t" hashes "\t" title
    }
    function flush() {
      if (!initem) return
      items++
      if (mode == "resolved") emit_resolved()
      # The anchors view: one line per open item, its start line and the spans of its HEAD. The
      # tail is the attribution and names an agent, never code, so it is never a symbol. The spans
      # of the bold TITLE come first, each tagged with an \036 byte: they are symbols, never the
      # anchor, which the format puts right after the title. Untagged, a path-shaped span in a
      # title stood in for the anchor and left the real one unmeasured.
      if (mode == "anchors") {
        h = head_of(body); ttl = ""; rest = h
        # A title that never closes has no end: all of the head is title, and the item has no
        # anchor. Falling back to the whole head put a title path back in the anchor seat.
        if (substr(h, 1, 8) == "- [ ] **") {
          if ((q = index(substr(h, 9), "**")) > 0) { ttl = substr(h, 9, q - 1); rest = substr(h, 9 + q + 1) }
          else { ttl = substr(h, 9); rest = "" }
        }
        tt = spans(ttl); gsub(/\t/, "\t\036", tt)
        print start tt spans(rest)
      }
      # Rule 7 and the projection share the numbered open title grammar.
      if ((mode == "lint" || mode == "numbers") && first ~ /^- \[ \] \*\*[0-9]+\. /) {
        nn = substr(first, 9); sub(/\..*$/, "", nn)
        if (mode == "lint") itemno[nn + 0] = 1
        else {
          sub(/^0+/, "", nn); if (nn == "") nn = "0"
          key = "n" nn
          if (key in first_number)
            print "  line " start ": duplicate open item number " nn " (first at line " first_number[key] ")"
          else first_number[key] = start
        }
      }
      if (mode == "lint") {
        bare_scan(body, start)
        if (first !~ /^- \[ \] \*\*/)
          print "  line " start ": item does not open with `- [ ] **<title>**`"
        if (head_of(body) !~ /`[^`]+`/)
          print "  line " start ": no non-empty `file:line` anchor before the found-by tail"
        else if (tail_of(body) !~ /`[^`]+`/)
          print "  line " start ": the last field names no `<agent>` — the found-by must be the tail"
        # The found-by opens with PROSE — "found by", "descoberto por" — never with the span
        # itself. Skipping separators inside spans (above) has a second edge nobody asked for:
        # when the last content of an item IS a span, the cut lands on the separator BEFORE it
        # and the whole decoy span becomes the tail. That span carries a backtick pair, so the
        # check right above is satisfied, and an item naming no agent AT ALL reads well formed.
        # Measured: the naive cut used to land INSIDE such a span and reject the item by
        # accident, so removing the false alarm opened a real hole. Position again, not
        # presence — the same answer the anchor/tail split already gives, asked now of the
        # first token of the tail. All 43 items open this field with prose, none with a span.
        #
        # ⚠️ DECLARED LIMIT, and the sentence above used to read as though the hole were shut.
        # It is not: this rule reaches the span that IS the whole tail, and nothing else. A decoy
        # span sitting LATER in the same tail — prose, then the span, then more prose, then the
        # date — still satisfies the presence check above and still names no agent. Measured
        # differentially in the r2 review: the merge-base sensor REJECTED that shape (the naive
        # cut fell inside the span, leaving one lone backtick), this one accepts it, so it is a
        # regression of this mission and not the pre-existing weakness it was first filed as.
        # It is left open on purpose. Every syntactic rule tried against it invents violations
        # on the real file — requiring the span to be the last content before the date rejects
        # five well-formed items, because real found-by fields legitimately carry prose after
        # the agent name. Closing it needs the semantic re-derivation that 00-missao.md put out
        # of scope by name. Declared in the Declared debt block of this sensor header, with this
        # differential; the mirror weakness on head_of is declared in the header too.
        # ⚠️ No apostrophe and no backtick in this comment: the whole program is single-quoted
        # in the shell, so either one ends the quote and bash parses awk source as commands.
        else if (tail_of(body) ~ /^[ \t]*`/)
          print "  line " start ": the found-by tail opens with a code span — it names no `<agent>`, the cut fell before a trailing span"
        if (last !~ /\([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)/)
          print "  line " start ": last line carries no (YYYY-MM-DD) — the found-by field is the tail"
        if (nlines > cap)
          print "  line " start ": " nlines " content lines, cap is " cap
        # Rule 6. Its messages name the line the item opens on, like every message of this block:
        # that is the key --baseline reads, and it does not move when the line of returns changes.
        # The last date above was read from the last line that is NOT the line of returns, so its
        # dates never answer for the found-by.
        if (rseen > 1)
          print "  line " start ": one " rtok " line per item"
        if (rseen == 1 && !rlast)
          print "  line " start ": " rtok " is the last line of the item"
        if (rseen && (rerr = recurred_err(rline)) != "")
          print "  line " start ": " rerr
      }
      initem = 0
    }
    function leading_columns(line,   col, i, ch) {
      for (i = 1; i <= length(line); i++) {
        ch = substr(line, i, 1)
        if (ch == " ") col++
        else if (ch == "\t") col += 4 - col % 4
        else break
      }
      return col
    }
    function fence_delimiter(line,   edge) {
      if (sect != 1 && line !~ /^ ? ? ?(```|~~~)/) return ""
      edge = line; sub(/^[ \t>]*/, "", edge)
      if (!match(edge, /^(```+|~~~+)/)) return ""
      fence_info = substr(edge, RLENGTH + 1)
      return substr(edge, 1, RLENGTH)
    }
    { sub(/\r$/, "") }        # CRLF: a trailing \r used to defeat the end-of-line alternations
    # A fenced example can quote an entire section, including its heading and marker.
    mode == "resolved" && fence != "" {
      delim = fence_delimiter($0)
      if (index(delim, fence) == 1 && fence_info ~ /^[ \t]*$/) fence = ""
      next
    }
    # ── The line right under a `##` is judged FIRST, before any rule that says `next` ──────────
    # It used to sit after the rules for a bare CR, a ticked box, an empty list marker and a bare
    # box, and after `/^## /` itself, each of which ends the line with `next`. Two headings back to
    # back were the fail-open: the second one reassigned h2, the first was never judged, and the
    # file passed green (measured, rc 0). An H2 on the LAST line has no next line at all, so END
    # asks the same question of it (rc 0 too, before this).
    h2 && NR == h2 + 1 {
      h2 = 0; t = $0; sub(/[ \t]+$/, "", t)
      if (t == omark) {
        if (oseen) { if (mode == "lint") print "  line " NR ": a second open marker — the skeleton has one open section" }
        else if (dseen && mode == "lint") print "  line " NR ": the open section comes after the decided one — open first, decided last"
        oseen = 1; sect = 1; next
      }
      if (t == dmark) {
        if (dseen) { if (mode == "lint") print "  line " NR ": a second decided marker — the skeleton has one decided section" }
        else if (!oseen && mode == "lint") print "  line " NR ": the decided section comes before the open one — open first, decided last"
        dseen = 1; sect = 2; next
      }
      nomarker(NR - 1)
    }
    mode == "resolved" {
      # Below an item, two columns for the list marker plus four start an indented code block.
      # Its first line follows a paragraph break. Keep the break until prose resumes, and
      # skip any literal fence inside the code before considering it as an opener.
      if (initem && NF && substr(body, length(body), 1) == "\n" && leading_columns($0) >= 6) next
      delim = fence_delimiter($0)
      if (delim != "") {
        if (substr(delim, 1, 1) == "~" || fence_info !~ /`/) {
          if (leading_columns($0) < 2) flush()
          else if (initem && substr(body, length(body), 1) != "\n") body = body "\n"
          fence = delim
        }
        next
      }
    }
    # A BARE CR — one not followed by LF — is a line ending to CommonMark and to GitHub, and not
    # to awk or grep. Everything after it on the same physical line renders as its own line, so a
    # closed finding could ride behind one, invisible, with the run green. Refused by name rather
    # than parsed, like every other construct this file will not model.
    /\r/ {
      if (mode == "lint") print "  line " NR ": a bare CR — it is a line ending to the renderer, not to this parser"
      flush(); next
    }
    # ── The ticked-box rule runs over the WHOLE file, header included ──────────────────────────
    # It is the one rule that must not respect any skip. "The header" is not a fixed preamble — it
    # is everything above a heading an editor can move, so a section of archived findings parked
    # above `## Aberto` switched this rule off and the file passed green. A ticked box is never
    # legitimate anywhere here: the format example in the header uses `- [ ]`.
    /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[[xX]\]([ \t]|$)/ {
      if (mode == "lint")
        print "  line " NR ": ticked box — a closed finding is deleted after its PR merges, never [x]"
      flush(); next
    }
    # ── The box that lands on the line AFTER its marker, and the two carriers that put it there ─
    # The rule above is per-line and demands the marker and the `[x]` together. GFM does not: it
    # ticks the box when the first rendered block of the item is a paragraph opening with `[x] `,
    # and the line of the marker can vanish from the AST entirely. Two carriers do it — an empty
    # marker (`-` alone) and a link-reference definition (`- [ref]: https://…`, which emits no
    # node) — so a closed finding renders TICKED on GitHub while the run exits 0 on a file that
    # looks perfectly healthy. Measured against the merged sensor in the 12th adversarial round,
    # with the CommonMark AST as witness: in both carriers the first child of the item is a
    # paragraph whose first text is `[`, `x`, `]`, ` ` — the same shape as the item below it.
    #
    # Both rules run over the WHOLE file for the same reason the ticked rule does: "the header" is
    # not a fixed preamble but everything above a heading an editor can move, and the header skip
    # is precisely what let the first carrier through.
    #
    # Refused by name, never parsed. Deciding what a split item MEANS is the road this file has
    # already refused four times; deciding whether it belongs is a question with a short answer.
    /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]*$/ {
      if (mode == "lint") print "  line " NR ": a bare list marker — a finding is one line-start"
      flush(); next
    }
    # The second carrier is caught by the box itself rather than by the line that carried it: a
    # link-reference definition is only one of the shapes that can disappear from the AST, and the
    # box is what every one of them ends up pointing at. `[ ]` counts as well as `[x]` — GitHub
    # renders it as an OPEN task item, which is a finding the counter never saw.
    /^[ \t>]*\[[ xX]\]([ \t]|$)/ {
      if (mode == "lint") print "  line " NR ": a bare [ ]/[x] box — the marker it belongs to is on another line"
      flush(); next
    }
    # ── The skeleton: every `##` is followed, on the very next line, by its section marker ─────
    # Two sections and nothing else: the open findings, then the decided records. The heading
    # TEXT is never read — it is content in OUTPUT_LANG — and the marker is. An H2 without one is
    # refused wherever it sits; before the open marker it leaves the reader in the preamble, after
    # it the reader parks in a section whose contents nobody consumes.
    /^## / { flush(); h2 = NR; next }
    # (The line right under it is judged at the top of the program, before any rule that says
    # `next`: see the pending-H2 rule there, and nomarker() in END for an H2 on the last line.)
    # A marker that does not sit right under a `##` names no heading. Refused rather than guessed:
    # a blank line between the two is the likeliest cause, and the message says where to look.
    { t = $0; sub(/[ \t]+$/, "", t) }
    t == omark || t == dmark {
      if (mode == "lint") print "  line " NR ": a section marker with no `##` on the line above — it names the heading it sits under"
      flush(); next
    }
    # ── Header: NOTHING here models a fence, and that is the fourth and final answer ───────────
    # Four mechanisms tried to know where the header example begins and ends — a global toggle, a
    # bounded toggle, a parity count, and the closer-matching in between. All four failed, and the
    # last two failed BOTH ways: the parity count went silent on mixed `~~~`/``` markers and went
    # red on an inline `` ```code``` `` span, on a nested example, and on the header showing the
    # very shape rule 1 enforces. Counting is not a fence model either; only a CommonMark parser
    # is, and this file proved at length that it must not be one.
    #
    # So the header is judged by CONTENT alone: an item-shaped line whose TITLE POSITION opens
    # with a `<placeholder>` is documentation, anything else item-shaped is a finding in the wrong
    # place. No fence knowledge is needed for that, and the ticked-box rule never needed any.
    #
    # ⚠️ The anchor on that test is the whole rule. Loosened to "carries a `<` anywhere", it hid
    # every header finding that merely QUOTES a placeholder — measured: 288 of 18720 header shapes
    # rendered as a task item and went invisible, all 288 carrying a `<`, none without one. The
    # widening was meant to accept a header example written as `- [ ] **<what>** — …`; anchoring
    # to the title position accepts that and nothing else.
    sect == 0 && /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \]/ {
      if ($0 !~ /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \][ \t]*(\*\*)?</ && mode == "lint")
        print "  line " NR ": a finding above the findings section"
      next
    }
    sect == 0                 { next }
    # ── The decided section: one line per record, a pointer, a date ────────────────────────────
    # A refuted, decided or accepted finding has no commit that closes it, so `git log -S` never
    # finds it again and the next QA round files it anew. The record stays, and it stays SHORT:
    # the analysis lives wherever its pointer points, which is why a continuation is refused.
    sect == 2 {
      if (!NF || /^#/ || /^>/) next
      if (/^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \]/) {
        if (mode == "lint") print "  line " NR ": a decided record carries no box — a decided finding is not open"
        next
      }
      if (/^[ \t]/) {
        if (mode == "lint") print "  line " NR ": a decided record is one line — the analysis lives where its pointer points"
        next
      }
      if (/^([-*+]|[0-9]+[.)])[ \t]/) {
        if ($0 !~ /^- \*\*[^*]+\*\* — /) {
          if (mode == "lint") print "  line " NR ": a decided record opens with `- **<title>** — `"
          next
        }
        rest = $0; sub(/^- \*\*[^*]+\*\* — /, "", rest)
        if (rest !~ /`[^`]+`/ && mode == "lint")
          print "  line " NR ": a decided record points at its evidence — no code span after the title"
        if ($0 !~ /\([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)[ \t]*$/ && mode == "lint")
          print "  line " NR ": a decided record ends with (YYYY-MM-DD)"
        next
      }
      if (mode == "lint") print "  line " NR ": prose at column 0 in the decided section"
      next
    }
    # Under an H2 the skeleton does not have, the H2 itself was already reported; a finding parked
    # there is named too, because it is invisible to the count and to every consumer.
    sect == 3 {
      if (/^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \]/ && mode == "lint")
        print "  line " NR ": a finding under an H2 the skeleton does not have"
      next
    }
    # Rule 5 counts PHYSICAL lines, so it needs a width or one long line is a free pass. Counted in
    # CHARACTERS: under LC_ALL=C (see the call) length() counts bytes in every awk, so the UTF-8
    # continuation bytes (0x80-0xBF) are dropped from a copy first, and every character then weighs
    # one. No `next`: the line still goes on to the whitelist below.
    # A line that is ONE span in the anchor grammar, once the indent is off, is exempt (issue #257):
    # it is an anchor too long to share a line. The grammar is the one the anchor rule parses —
    # `path:N`, `path:N-M`, `path:N,M,…` —, with the line REQUIRED (a whole-file anchor writes `:1`)
    # and the path spelt in a POSITIVE class of printable ASCII minus `:` and the backtick. "A dot
    # or a slash with no space" exempted a URL, a TAB-separated sentence and a no-break space (its
    # bytes are not a space, and a negated class admits them): Codex on PR #267. A refused line that
    # carries a path-shaped span is told that exit. ASCII classes only, safe in mawk.
    # The line of returns (rule 6) is exempt too, and only when recurred_err accepts it: its grammar
    # lets no blank into an entry (a sentence joined by hyphens still passes as one WHERE, declared
    # in the header), while a line that merely opens with the token is held to the width like any
    # other. This is the one exemption that asks for the grammar, and it asks every token line;
    # rule 4 sets aside any line that opens with the token, and the cap the first one of an item
    # (see the item rules).
    sect == 1 && mode == "lint" {
      w = $0; gsub(/[\200-\277]/, "", w)
      if (length(w) > wcap) {
        a = $0; sub(/^[ \t]+/, "", a)
        if (a !~ /^`[!-9;-_a-~]*[.\/][!-9;-_a-~]*:[0-9]+([-,][0-9,-]*)?`[ \t]*$/ && recurred_err(a) != "") {
          m = "  line " NR ": " length(w) " characters on one physical line, cap is " wcap " — the long analysis lives in the handoff"
          if ($0 ~ /`[^` ]*[.\/][^` ]*`/)
            m = m " — a line holding only the anchor `path:N` is exempt: write it alone and (`symbol`) on the next line"
          print m
        }
      }
    }
    # ── Findings section: a WHITELIST. Item, indented continuation, heading, block quote, blank ─
    # Everything else at column 0 is refused. Seven rounds of fail-open came from trying to decide
    # what an unfamiliar construct MEANT; this decides only whether it belongs, which is a question
    # with a short and stable answer. It also closes what the cap could not: a body written at
    # column 0 is not item content in markdown, so 90 lines of de-indented prose used to report
    # "all within 8 lines" — the very regression this sensor exists to stop, passing green.
    /^[ \t>]*(```|~~~)/ {
      if (mode == "lint") print "  line " NR ": a fenced block in the findings section"
      flush(); next
    }
    /^- \[ \]/ {
      flush(); initem = 1; start = NR
      first = $0; body = $0; last = $0; nlines = 1; rseen = 0; rlast = 0; rline = ""; next
    }
    # Every OTHER shape GitHub renders as an unchecked task item. The ticked rule was wide and this
    # one was `^[-*+] \[ \]` — column 0, one space — so the same line was "a closed finding" when
    # ticked and nothing at all when open: 195 of 270 open shapes skipped every rule and the count.
    /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \]/ {
      if (mode == "lint")
        print "  line " NR ": a finding must open with `- [ ] **<title>**` at column 0"
      flush(); next
    }
    # Keep one paragraph separator per blank run. Wrapped lines still join with spaces.
    mode == "resolved" && initem && !NF { if (substr(body, length(body), 1) != "\n") body = body "\n"; next }
    # Rule 6 holds the line of returns OUT of the item: it never reaches the anchor or the found-by
    # cut, the FIRST one is not one of the content lines the cap counts, and none is ever the last
    # line rule 4 reads, which stays the last line that is not one. That holds for any line that
    # opens with the token and a blank, well formed or not: a malformed one is refused by name in
    # flush(), so the item fails either way, and counting it again would only pile messages on the
    # same defect. Every token line AFTER the first is a content line of the cap. The message for a
    # second one carries no count, so under --baseline an item that inherited it kept the same key
    # while token lines piled up without end, none of them seen by the cap (task review of the
    # mission that added rule 6, reproduced with 30 prose lines, rc 0); the cap message carries the
    # number, and it bounds them. rlast says whether the line of returns is still the last one seen;
    # any other line clears it.
    initem && NF && /^[ \t]/  {
      r = $0; sub(/^[ \t]+/, "", r)
      if (substr(r, 1, length(rtok) + 1) == rtok " ") { if (++rseen > 1) nlines++; rlast = 1; rline = r; next }
      body = body " " $0; last = $0; nlines++; rlast = 0; next
    }
    # Refused like everything else off the whitelist, but named for what it is: calling an
    # indented line "prose at column 0" sends the reader to look for something that is not there.
    NF && /^[ \t]/ {
      if (mode == "lint") print "  line " NR ": an indented line that belongs to no finding"
      next
    }
    /^#/                      { flush(); next }
    /^>/                      { flush(); next }
    NF {
      if (mode == "lint") print "  line " NR ": prose at column 0 in the findings section"
      flush(); next
    }
    # The second section is not optional: without it a refuted finding has nowhere to go and the
    # next session files it again. `dseen` was recorded and never read, so a file holding only the
    # open section passed --check (PR #167 review). Only a marked file is held to it — unmarked is
    # the whole-file mode of the probes, and the CLI refuses it (rc 99) before the parser runs.
    END {
      flush(); if (h2) nomarker(h2)
      # A file that numbers no item has no key in itemno, so the rule cannot act there.
      if (mode == "lint")
        for (k = 1; k <= ncand; k++)
          if (cand_n[k] in itemno)
            print "  line " cand_at[k] ": a bare #" cand_n[k] " names item " cand_n[k] " of this file — write `item " cand_n[k] "`, or `PR #" cand_n[k] "` / `owner/repo#" cand_n[k] "` when it is not the item"
      if (marked && !dseen && mode == "lint")
        print "  line " NR ": no decided section — the skeleton ends with a `##` whose next line is " dmark
      if (mode == "numbers" && (!oseen || !dseen))
        print "  line " NR ": cannot identify the open and decided sections"
      if (mode == "count") print items + 0
    }
  ' "$f"
}

lint_todo()   { todo_awk "$1" "$2" lint; }
count_items() { todo_awk "$1" 1 count; }

# --- selftest ---------------------------------------------------------------------------------
# Probes are COUNTED, never hand-written into the summary: the previous version carried "14
# probe(s)" as prose, which had already drifted from the real number by the time it was read.
PROBES=0
PROBES_SKIPPED=0
FAILS=0
SELFTEST_RC=0
# Set by selftest() at its end, read by check_file: see the coupling there. It is the state
# that makes `selftest ||` undeletable from the bare dispatch.
SELFTEST_RAN_IN_PROC=0
# 1 only on the explicit `--check <file>` path, which names its file and makes no claim about the
# parser, so it is exempt from that coupling.
EXPLICIT_MODE=0

# FAILS is bumped by the assertions THEMSELVES, independently of fail_rc, and cross-checked at the
# end by direct assignment. fail_rc was a single point of failure: neutering it to `return 0` let
# the selftest print six failures and then "the sensor measures what it claims", exit 0, and take
# the whole suite green with it — run-all.sh reads the exit status, not the text.
fail_rc() { [ "$SELFTEST_RC" -eq 0 ] && SELFTEST_RC="$1"; return 0; }

assert_clean() { # <file> <cap> <label>
  PROBES=$((PROBES + 1))
  local out; out="$(lint_todo "$1" "$2")"
  [ -z "$out" ] && return 0
  printf '  SELFTEST FAIL  %s — expected no violation, got:\n%s\n' "$3" "$out" >&2
  FAILS=$((FAILS + 1)); fail_rc 90
}

# Asserts the SPECIFIC message, not merely "something was printed". Six probes used to assert
# only non-emptiness, so a rule could be silently answered by a neighbour's message — killing the
# ticked-box branch left the probe green while the operator was told the title was malformed.
assert_says() { # <file> <cap> <substring> <label>
  PROBES=$((PROBES + 1))
  local out; out="$(lint_todo "$1" "$2")"
  case "$out" in *"$3"*) return 0 ;; esac
  printf '  SELFTEST FAIL  %s — expected a violation saying "%s", got: %s\n' \
    "$4" "$3" "${out:-<nothing>}" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# rule_begin / rule_end — one `ok    rule: ` line per rule, printed only when that rule's OWN
# probes ran AND passed.
#
# It is an assertion, not a caption. The floor is the half that bites: deleting a rule's probes
# leaves the parser change with nothing measuring it, and without a per-rule floor the global
# PROBES floor absorbs the loss the moment any other rule grows a probe. The FAILS comparison is
# the other half — a rule whose probes went red does not get to print a green line about itself,
# and the selftest has already said so on stderr.
RULE_MARK_PROBES=0
RULE_MARK_FAILS=0
# Counted, so that deleting a rule_end CALL SITE cannot buy silence. Without this the per-rule
# floor guards the probes and nothing guards the report: the sensor would stay green while saying
# one rule fewer than it ran, which is the shape of every quiet regression in this suite.
RULES_REPORTED=0
RULES_FLOOR=20
rule_begin() { RULE_MARK_PROBES="$PROBES"; RULE_MARK_FAILS="$FAILS"; }
rule_end() { # rule_end <floor> <text>
  local n=$((PROBES - RULE_MARK_PROBES))
  if [ "$n" -lt "$1" ]; then
    printf '  SELFTEST FAIL  the rule "%s" ran %d probe(s), expected at least %d — probes deleted\n' \
      "$2" "$n" "$1" >&2
    FAILS=$((FAILS + 1)); fail_rc 92; return 0
  fi
  [ "$FAILS" -eq "$RULE_MARK_FAILS" ] || return 0
  printf '  ok    rule: %s (%d probe(s))\n' "$2" "$n"
  RULES_REPORTED=$((RULES_REPORTED + 1))
}

# assert_rc <expected> <label> <args...> — for the exit paths. Defined at file scope beside the
# other assertions: it lived inside selftest() and every call above its definition died with
# "command not found", which bash reports on stderr while the run carries on.
assert_rc() {
  PROBES=$((PROBES + 1))
  local want="$1" label="$2"; shift 2
  "$@" >/dev/null 2>&1
  local got=$?
  [ "$got" -eq "$want" ] && return 0
  printf '  SELFTEST FAIL  %s — expected rc %s, got %s\n' "$label" "$want" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 92
}

# with_decided <file> → the path of a copy of <file> that closes with the decided section, written
# beside it (an anchor resolves against the file's own repository). Most fixtures below write only
# the open section, because the ITEM rules are what they measure; the skeleton wants both, and a
# file without the decided one is refused (PR #167 review). A probe that expects a CLEAN verdict,
# an exact count or rc 0/94 over such a fixture hands the parser this copy. The fixture itself stays
# as written: several are extended afterwards, and a decided section in the middle would move what
# follows it into the wrong section.
with_decided() {
  local out="${1%.md}.decided.md"
  { cat -- "$1"; printf '\n## Decidido\n<!-- sdd:decided -->\n'; } > "$out"
  printf '%s' "$out"
}

# --- negative controls over the assertion helpers themselves ------------------------------------
# The three helpers above are the ONLY thing standing between a broken parser and a green run, and
# the r2 review of 20260818-lote-facil measured that nothing stood behind them: replacing the body
# of `assert_clean`, `assert_says` and `assert_rc` with `return 0` — while still bumping PROBES —
# left this file printing `88 probe(s), the sensor measures what it claims`, rc 0. The floors count
# CALL SITES, and every call site was still there; nothing probed the VERDICT inside the helper.
#
# So each helper is run against a world whose answer is known, and the ground truth for that world
# is taken from `lint_todo` itself rather than assumed — a control over a fixture that turned out
# to be clean would be vacuous in exactly the direction being tested. The counters are saved and
# restored, so the controls cost the report nothing.
helper_selfcheck() {
  local box bad good msg cfail=0
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-todo-helperprobe-XXXXXX")"
  if [ -z "$box" ] || [ ! -d "$box" ]; then
    printf '  SELFTEST FAIL  could not create a temp dir for the helper controls\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 89; return 0
  fi
  cat > "$box/bad.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] a finding with no bold title, no anchor and no date
EOF
  cat > "$box/good.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with every field in place** — `bin/sdd:42` (`bsym`) — matters, in one clause.
  Direction: what to do about it. — found by `sdd-qa` in mission `20260816-probe` (2026-08-16)

## Decidido
<!-- sdd:decided -->
EOF
  # Ground truth from the parser itself, never assumed: a control over a fixture that turned out
  # clean would be vacuous in exactly the direction being tested.
  bad="$(lint_todo "$box/bad.md" 8)"; good="$(lint_todo "$box/good.md" 8)"
  if [ -z "$bad" ] || [ -n "$good" ]; then
    printf '  SELFTEST FAIL  the helper controls are vacuous: the bad world lints clean or the good one does not\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 89; rm -rf "$box"; return 0
  fi

  # Each control reads the helper's own MESSAGE from a subshell. That is the whole design: a first
  # draft let the helpers bump FAILS for real and restored the counters afterwards — and the
  # restore threw away the verdict it had just recorded, so all three neutered helpers passed. In
  # a subshell the counters cannot be perturbed, so there is nothing to restore and no way to lose
  # the answer. `say()` is not used: the controls must not print unless something is wrong.
  msg="$(assert_clean "$box/bad.md" 8 '<negative control>' 2>&1)"
  case "$msg" in *'expected no violation'*) ;; *) cfail=$((cfail + 1))
    printf '  SELFTEST FAIL  assert_clean accepted a file that lints dirty — the helper is a no-op and every probe using it proves nothing\n' >&2 ;; esac

  msg="$(assert_says "$box/bad.md" 8 'a substring no message contains' '<negative control>' 2>&1)"
  case "$msg" in *'expected a violation saying'*) ;; *) cfail=$((cfail + 1))
    printf '  SELFTEST FAIL  assert_says accepted a message that does not contain what it asked for — the helper is a no-op\n' >&2 ;; esac

  msg="$(assert_rc 77 '<negative control>' true 2>&1)"
  case "$msg" in *'expected rc 77, got 0'*) ;; *) cfail=$((cfail + 1))
    printf '  SELFTEST FAIL  assert_rc accepted rc 0 where it demanded 77 — the helper is a no-op\n' >&2 ;; esac

  # And the other direction, or a helper that fails on EVERY world would pass the three above.
  msg="$(assert_clean "$box/good.md" 8 '<positive control>' 2>&1)$(assert_says "$box/bad.md" 8 'does not open with' '<positive control>' 2>&1)$(assert_rc 0 '<positive control>' true 2>&1)"
  [ -z "$msg" ] || { cfail=$((cfail + 1))
    printf '  SELFTEST FAIL  a helper accused a world it should accept — a rule that refuses everything distinguishes nothing: %s\n' "$msg" >&2; }

  [ "$cfail" -eq 0 ] || { FAILS=$((FAILS + cfail)); fail_rc 90; }
  rm -rf "$box"
  HELPER_CONTROLS_RAN=1
}

projected_probe() {
  local want="$1" base="$2" head="$3" file="$4" expected="$5" out rc=0
  PROBES=$((PROBES + 1))
  out="$(bash "$SELF" --projected-merge "$base" "$head" "$file" 2>&1)" || rc=$?
  if [ "$rc" -ne "$want" ] || [[ "$out" != *"$expected"* || "$out" != *"$base"* || "$out" != *"$head"* ]]; then
    printf '  SELFTEST FAIL  projected merge expected rc %s and %s for %s + %s, got rc %s: %s\n' \
      "$want" "$expected" "$base" "$head" "$rc" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
}

projected_fixture() {
  local repo="$1" file='notes/team TODO.md' root base anchor numbered linked before after
  mkdir -p "$repo/notes" "$repo/src" && cd -- "$repo" && git init -q &&
    git config user.name 'Fixture' && git config user.email fixture@example.invalid &&
    git config --local commit.gpgsign false || return 92
  {
    printf '%s\n' '## Open' '<!-- sdd:open -->' '' '### First' ''
    seq 1 10 | sed 's/^/> Context /'
    printf '%s\n' '' '### Second' '' '## Decided' '<!-- sdd:decided -->' \
      '- **85. A decided entry** — `evidence.md` (2026-11-30)'
  } > "$file"
  seq 1 40 | sed '20s/.*/target_symbol/' > src/code.sh
  printf '%s\n' 'src/code.sh export-ignore' > .gitattributes
  git add . && git commit -qm root && root="$(git rev-parse HEAD)" || return 92

  sed -i '/^### First$/a\- [ ] **85. First entry** — `src/code.sh:1` (`target_symbol`) — relates to issue #85.\n  Direction: keep it. — found by `sdd-qa` in mission `20261130-probe` (2026-11-30)' "$file"
  seq 1 16 | sed 's/^/padding /' | cat - src/code.sh > src/shifted && mv src/shifted src/code.sh
  git add . && git commit -qm base && base="$(git rev-parse HEAD)" || return 92
  assert_rc 0 'base TODO passes on its own tree' bash "$SELF" --check "$file"

  git checkout -q --detach "$root" || return 92
  sed -i '/^### Second$/a\- [ ] **A line anchor** — `src/code.sh:20` (`target_symbol`) — relates to issue #85.\n  Direction: keep it. — found by `sdd-qa` in mission `20261130-probe` (2026-11-30)' "$file"
  git commit -qam anchor && anchor="$(git rev-parse HEAD)" || return 92
  assert_rc 0 'line anchor passes on its own tree' bash "$SELF" --check "$file"

  mv -- src/code.sh src/target.sh && ln -s -- target.sh src/code.sh &&
    git add -- src/code.sh src/target.sh && git commit -qm linked &&
    linked="$(git rev-parse HEAD)" || return 92
  assert_rc 0 'local anchors follow an internal symlink' bash "$SELF" --anchors "$file"

  git checkout -q --detach "$root" || return 92
  sed -i '/^### Second$/a\- [ ] **85. Second entry** — `src/code.sh:1` (`target_symbol`) — matters.\n  Direction: keep it. — found by `sdd-qa` in mission `20261130-probe` (2026-11-30)' "$file"
  git commit -qam numbered && numbered="$(git rev-parse HEAD)" || return 92
  assert_rc 0 'numbered TODO passes on its own tree' bash "$SELF" --check "$file"

  printf 'staged\n' > staged.txt && git add staged.txt && printf 'unstaged\n' > staged.txt || return 92
  before="$(git symbolic-ref -q HEAD || git rev-parse HEAD) $(sha256sum .git/index staged.txt "$file" src/code.sh)" || return 92
  cd notes || return 92
  projected_probe 0 "$root" "$root" "$file" '0 measured, 0 off target'
  projected_probe 0 "$root" "$anchor" "$file" '1 measured, 0 off target'
  projected_probe 1 "$root" "$linked" "$file" 'For a symlink alias, cite the regular target file directly in the TODO.'
  projected_probe 0 "$root" "$anchor" "././$file/" '1 measured, 0 off target'
  projected_probe 1 "$root" "$anchor" './../TODO.md' 'expected a repository-relative TODO path'
  projected_probe 0 "$root" "$numbered" "$file" '1 measured, 0 off target'
  projected_probe 1 "$base" "$anchor" "$file" 'anchor `src/code.sh:20` is off target'
  projected_probe 1 "$base" "$numbered" "$file" 'duplicate open item number 85'
  projected_probe 1 "$anchor" "$numbered" "$file" 'merge conflict'
  projected_probe 1 "$root" "$anchor" 'notes/missing.md' 'missing.md'
  projected_probe 1 "$root" 'missing-commit' "$file" 'not a commit'
  cd .. || return 92
  after="$(git symbolic-ref -q HEAD || git rev-parse HEAD) $(sha256sum .git/index staged.txt "$file" src/code.sh)" || return 92
  assert_rc 0 'projection leaves HEAD, the index and working files unchanged' test "$before" = "$after"
}

selftest() {
  local box
  # The bare-dispatch probe below re-enters this file with no arguments, which is the path that
  # runs `selftest || exit $?; check_file`. Answering here — before any probe — is what keeps that
  # from recursing, and makes the poisoned run report a rc no clean world produces.
  case "${SDD_TODO_SELFTEST_POISON:-}" in
    '') ;;
    *)
      printf '  SELFTEST FAIL  poisoned on purpose, so a probe can prove the bare dispatch runs the selftest\n' >&2
      return 97 ;;
  esac
  HELPER_CONTROLS_RAN=0
  helper_selfcheck
  [ "$HELPER_CONTROLS_RAN" -eq 1 ] || {
    printf '  SELFTEST FAIL  the helper controls did not run — the assertions below are unmeasured\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 89; }
  # An unchecked mktemp leaves $box empty, and every probe below then writes to /<name>.md —
  # the run would fail as "probe rejected" when the real cause was "no tmpdir".
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-todo-selftest-XXXXXX")"
  if [ -z "$box" ] || [ ! -d "$box" ]; then
    printf '  SELFTEST FAIL  could not create a temp dir — the probes never ran\n' >&2
    return 89
  fi
  trap 'rm -rf "$box"' RETURN
  # The files the fixtures' anchors name. Since the anchor rule entered the lint (ADR 0011), every
  # fixture that goes through `--check` must anchor a real file and cite a symbol it carries —
  # the rule is never switched off for the selftest, because a switch is a fail-open with a name.
  # Its own git repo, so the base of resolution is the box wherever TMPDIR happens to live.
  git -C "$box" init -q 2>/dev/null
  mkdir -p "$box/bin"
  seq 1 60 | sed 's/^/bsym /' > "$box/bin/sdd"
  printf 'fsym\n' > "$box/f.sh"
  printf 'xsym\n' > "$box/x.sh"
  # --- shapes that must pass ---
  cat > "$box/good.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with every field in place** — `bin/sdd:42` (`bsym`) — matters, in one clause.
  Direction: what to do about it. — found by `sdd-qa` in mission `20260816-probe` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/good.md")" 8 "a well-formed item"

  cat > "$box/fenced.md" <<'EOF'
Format:

```md
- [ ] <what> — `file:line` — <why> — found by `<agent>` in mission `<slug>` (YYYY-MM-DD)
```

## Aberto
<!-- sdd:open -->

- [ ] **Real item** — `bin/sdd:1` — matters. — found by `humano` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/fenced.md")" 8 "the format example inside a fenced block"

  # The footnote's INDENTED second line is what makes this probe discriminate: without the
  # column-0 terminator the item stays open across the blank line, absorbs that line, and the date
  # rule blames the finding above. A one-line footnote proves nothing — column-0 lines are never
  # absorbed anyway — and the earlier version of this probe was exactly that, so the rule it was
  # meant to guard could be deleted with the selftest still green.
  { cat "$box/good.md"
    printf '\nA closing note that belongs to the file, not to any item.\n'
    printf '  and its indented continuation, which is part of no finding.\n'; } \
    > "$box/footnote.md"
  assert_says "$box/footnote.md" 8 'prose at column 0' "a column-0 footnote after the last item"

  # --- the item code block: seven probes for the state the parser lacked until round 4 ---
  #
  # ── Fences in the findings section: ONE rule, and the probes that killed a dozen ─────────────
  # Six rounds of fail-open lived in fence tracking. There is none now: the header (everything up
  # to the open marker) is skipped wholesale, and after it any fence at all is a violation. These
  # probes are the shapes that each used to be its own bypass — a four-backtick block quoting a
  # three-backtick one, a backtick fence "closed" by a tilde, an inline span mistaken for an
  # opener, a fence indented past CommonMark's limit, a closer carrying an info string, and a
  # fence that never closes. Every one of them is now the same single answer.
  local shape
  for shape in '```sh' '````md' '~~~md' '   ```' '```code``` inline' '```x'; do
    { printf '## Aberto\n<!-- sdd:open -->\n\n'
      printf -- '- [ ] **Good** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n\n'
      printf '%s\n' "$shape"
      printf -- '- [x] **a closed finding that used to hide below this**\n'; } > "$box/fence.md"
    assert_says "$box/fence.md" 8 'fenced block in the findings section' "a fence shaped $shape"
    assert_says "$box/fence.md" 8 'ticked box' "the ticked box below a fence shaped $shape"
  done

  # An item may not carry one either, and the box below it stays visible — the shape that exited 0
  # through four different generations of fence tracking.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **T** — `f:1` — why. — found by `x` (2026-08-16)\n'
    printf '  ```\n'
    printf -- '- [x] **A CLOSED FINDING that GitHub renders ticked**\n'
    printf '  ```\n'; } > "$box/boxinfence.md"
  assert_says "$box/boxinfence.md" 8 'ticked box' "a column-0 ticked box between an item fence pair"
  assert_rc 1 "a ticked box between an item fence pair must fail the file" \
    bash "$SELF" --check "$box/boxinfence.md"

  # Every shape GitHub renders as a checked box, and each one used to be its own bypass: the three
  # bullet characters, both ordered delimiters, a tab or a run of spaces as the gap, any indent,
  # inside a block quote, uppercase, a bare box, and one ending in CRLF. A per-line rule is what
  # finally covered them; per-item checking never could.
  { printf -- '+ [x] **closed, plus bullet**\n'
    printf -- '1. [x] **closed, ordered with a dot**\n'
    printf -- '1) [x] **closed, ordered with a paren**\n'
    printf -- '   - [x] **closed, indented three spaces**\n'
    printf -- '- [X] **closed, uppercase**\n'
    printf -- '-  [x] **closed, two spaces before the box**\n'
    printf -- '-\t[x] **closed, tab before the box**\n'
    printf -- '> - [x] **closed, inside a block quote**\n'
    printf -- '* [x]\n'
    printf -- '- [x]\r\n'
    printf -- '- [ ] **Good** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n'; } \
    > "$box/allboxes.md"
  PROBES=$((PROBES + 1))
  if [ "$(lint_todo "$box/allboxes.md" 8 | grep -c 'ticked box')" != "10" ]; then
    printf '  SELFTEST FAIL  the ten ticked-box shapes are not all reported: %s\n' \
      "$(lint_todo "$box/allboxes.md" 8 | grep -c 'ticked box')" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  fi

  # The leading `^` is what keeps an inline `- [x]` inside an item's prose from being read as a
  # closed finding, and the trailing `([ \t]|$)` is what keeps a `[x](link)` from matching. Both
  # were unprobed, and dropping either one is invisible without these two.
  printf -- '- [ ] **A** — `bin/sdd:1` — it keys on - [x] markers. — found by `x` (2026-08-16)\n' \
    > "$box/inlinebox.md"
  assert_clean "$box/inlinebox.md" 8 "an inline - [x] inside item prose"
  { printf -- '- [x](https://example.com/spec) see the linked spec\n\n'
    printf -- '- [ ] **Good** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n'; } > "$box/link.md"
  assert_says "$box/link.md" 8 'prose at column 0' "a markdown link whose text is x"

  # A ticked box ABOVE `## Aberto`. The header skip exists to spare the format example, and it
  # made the file's most important rule depend on where an editor puts a heading: a section of
  # archived findings parked above it switched rule 2 off entirely, with the run green.
  { printf '## Resolvido\n'
    printf -- '- [x] **closed A** — `f:1` — w. — by `x` (2026-08-16)\n'
    printf -- '- [x] **closed B**\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Open** — `bin/sdd:42` — w. — by `x` (2026-08-16)\n'; } > "$box/archived.md"
  assert_says "$box/archived.md" 8 'ticked box' "a ticked box in a section above ## Aberto"

  # And an ITEM above the heading. Round 7 moved only the ticked rule out of the header skip, so
  # seven other rules and the count still went blind to anything an editor parked above it: the
  # same anchorless, dateless, 41-line finding was four violations below the heading and silence
  # above it, with the reported count short by one.
  { printf '## Triagem\n'
    printf -- '- [ ] a wish with no title, no anchor and no date\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/aboveitem.md"
  assert_says "$box/aboveitem.md" 8 'above the findings section' "an item parked above ## Aberto"

  # ...and the format example, which IS an item-shaped line in the header, must NOT be. It is
  # recognised by content — a `<placeholder>` where a title belongs — because recognising it by
  # fence needed a toggle, and every fence toggle this file ever had desynced.
  { printf 'Format:\n\n```md\n'
    printf -- '- [ ] <what> — `file:line` — <why> — by `<agent>` (YYYY-MM-DD)\n'
    printf '```\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/template.md"
  assert_clean "$(with_decided "$box/template.md")" 8 "the format example in the header"

  # A bare CR is a line ending to GitHub and not to awk: a closed finding could ride behind one on
  # the same physical line, invisible, with the run green. Refused by name.
  printf -- '## Aberto\n<!-- sdd:open -->\n\n- [ ] **Item** — `f:1` — w. — by `x` (2026-08-16)\r- [x] **hidden**\n' \
    > "$box/barecr.md"
  assert_says "$box/barecr.md" 8 'a bare CR' "a closed finding hidden behind a bare CR"

  # The header example may be written in the shape rule 1 enforces, or nested in an indented
  # fence; keying the test to a `<` at byte 7 failed both. A third spelling — a worked example
  # with concrete values and NO placeholder — is still reported, and that is the convention rather
  # than a gap: telling documentation from a misplaced finding without modelling fences is exactly
  # what the placeholder is for. Stated here because the earlier version of this comment claimed
  # three cases and the code covered two.
  { printf 'Format:\n\n```md\n'
    printf -- '- [ ] **<what>** — `file:line` — <why> — by `<agent>` (YYYY-MM-DD)\n'
    printf '```\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/template2.md"
  assert_clean "$(with_decided "$box/template2.md")" 8 "a header example written in the enforced shape"

  # A finding parked in the header that merely QUOTES a placeholder is still a finding. Loosening
  # the template test to "carries a `<` anywhere" hid 288 of the 18720 header shapes that render
  # as a task item — every one of them carrying a `<`, none without.
  { printf -- '- [ ] **`gate_DOCS` fails when the text quotes `<preencher>`** — `bin/sdd:394` —\n'
    printf '  the sentinel matches an innocent mention. — by `humano` (2026-08-16)\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/quotesplaceholder.md"
  assert_says "$box/quotesplaceholder.md" 8 'above the findings section' \
    "a header finding that quotes a placeholder"

  # The `flush()` on the block-quote branch is load-bearing and was unprobed: the only quote probe
  # put the quote BEFORE any item, where flushing is a no-op. With an item open, a quote ends it —
  # CommonMark puts the paragraph after it outside the list — and without the flush the item
  # swallows that paragraph and its defects go unreported, rc 0.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A finding with no anchor and no date**\n\n'
    printf '> a note in the section\n\n  — by `x` (2026-08-16)\n'; } > "$box/quoteflush.md"
  # Asserting the DATE message, not the anchor one: without the flush the indented line below the
  # quote is absorbed as continuation and carries the date, so the anchor message fires either way
  # and the probe would prove nothing. Only the date message discriminates.
  assert_says "$box/quoteflush.md" 8 'no (YYYY-MM-DD)' "a block quote must end the item before it"

  # The tail rule's "non-empty" half had no probe — the head's did. An empty pair must not count
  # as naming an agent.
  printf -- '## Aberto\n<!-- sdd:open -->\n\n- [ ] **T** — `f:1` — why. — found by `` (2026-08-16)\n' \
    > "$box/emptytail.md"
  assert_says "$box/emptytail.md" 8 'last field names no' "an empty backtick pair in the tail"

  # A blank line must NOT close an item: findings are written in multiple paragraphs, and closing
  # on blank would turn every one of them red.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A multi-paragraph finding** — `f:1` — first paragraph.\n\n'
    printf '  Second paragraph. — found by `x` (2026-08-16)\n'; } > "$box/multipara.md"
  assert_clean "$(with_decided "$box/multipara.md")" 8 "a finding written in two paragraphs"

  # And the `NF` guard on the continuation rule: a whitespace-only line must not become the item's
  # last line, or the date rule blames a finding that carries its date correctly.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A finding** — `f:1` — why. — found by `x` (2026-08-16)\n'
    printf '   \n'; } > "$box/wsline.md"
  assert_clean "$(with_decided "$box/wsline.md")" 8 "a whitespace-only line after the last item"

  # The violation COUNT in the failure report is asserted, not just the messages: setting it to a
  # constant used to survive the whole selftest.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f.sh:1` (`fsym`) — fine. — by `x` (2026-08-16)\n'
    printf -- '1. [ ] one\n-  [ ] two\n> - [ ] three\n'; } > "$box/countable.md"
  # Herestring, never `| grep -q`: under `pipefail` a matching `grep -q` closes the pipe, the
  # upstream stage dies of SIGPIPE and the pipeline returns 141 — so the probe would report a
  # failure exactly when the assertion HOLDS. The trap this repo documents, walked into while
  # writing the probe that asserts the count.
  PROBES=$((PROBES + 1))
  local countout; countout="$(bash "$SELF" --check "$(with_decided "$box/countable.md")" 2>&1)"
  if ! grep -q '^3 shape violation(s)' <<< "$countout"; then
    printf '  SELFTEST FAIL  the reported violation count is not 3\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # The section opens at the FIRST open marker; a second one is reported and does not move the
  # boundary back. Taking the last one would put a whole section of findings back inside the
  # header, and a mention of the marker in prose is documentation, never a boundary.
  # A ticked box would not discriminate here — that rule reads the whole file. A malformed ITEM
  # does: judged in the section it gets the anchor and date rules, judged as header it gets one
  # "above the findings section" and its real defects go unreported.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A finding with no anchor and no date**\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/twoheadings.md"
  assert_says "$box/twoheadings.md" 8 'no non-empty' "a malformed item between two ## Aberto headings"
  { printf 'Header prose mentioning the Aberto section before it exists.\n\n'
    printf -- '- [ ] not a finding, just header prose\n\n## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/looseheading.md"
  assert_says "$box/looseheading.md" 8 'above the findings section' "a heading word mentioned in header prose"


  # An indented line with no finding open is refused like everything off the whitelist, but it is
  # named for what it is: calling it "prose at column 0" sends the reader to the wrong place.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n\n### Section\n  an orphan indented line\n'; } \
    > "$box/orphanindent.md"
  assert_says "$box/orphanindent.md" 8 'belongs to no finding' "an indented line outside any item"

  # Free prose at column 0 is refused, and that is what bounds a body written WITHOUT indentation.
  # Markdown says those paragraphs are not item content, so the cap never saw them: three findings
  # trailed by 30 de-indented lines each reported "all within 8 lines" — 101 lines passing green,
  # the exact regression this sensor exists to stop.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **I** — `f:1` — w. — by `x` (2026-08-16)\n\n'
    printf 'a de-indented paragraph that markdown does not fold into the item\n'; } \
    > "$box/deindented.md"
  assert_says "$box/deindented.md" 8 'prose at column 0' "a de-indented body paragraph"

  # CommonMark ends a paragraph at a heading, a thematic break, a block quote, an HTML block and a
  # list start. An earlier rule called all five "a lazy continuation" and named the wrong line, so
  # deleting one blank line before a `###` section heading turned the suite red on a good file.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'
    printf '### A heading right after it\n'; } > "$box/interrupt.md"
  assert_clean "$(with_decided "$box/interrupt.md")" 8 "a heading interrupting an item with no blank line"

  # The section header of the real file is a 14-line block quote, so `>` has to be on the
  # whitelist — without it the whole preamble reads as prose at column 0 and every run fails.
  { printf '## Aberto\n<!-- sdd:open -->\n\n> The lifecycle rule, stated where the findings live.\n'
    printf '> Second line of it.\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/quoted.md"
  assert_clean "$(with_decided "$box/quoted.md")" 8 "a block quote in the findings section"

  # The bare-marker rule tolerates the trailing space editors actually leave behind.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n\n- \n  [x] **closed**\n'; } \
    > "$box/markerspace.md"
  assert_says "$box/markerspace.md" 8 'bare list marker' "a bare marker with a trailing space"

  # A list marker alone on its line with the box below it is one rendered, ticked item that no
  # per-line rule can see. Refused rather than parsed.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n\n-\n  [x] **closed, split marker**\n'; } \
    > "$box/splitmarker.md"
  assert_says "$box/splitmarker.md" 8 'bare list marker' "a list marker with its box on the next line"

  # The open shapes. The ticked rule was wide and the item-start rule was narrow, so the same line
  # was "a closed finding" when ticked and nothing at all when open.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'
    printf -- '1. [ ] a vague wish\n-  [ ] another, two spaces\n> - [ ] one in a quote\n'; } \
    > "$box/openshapes.md"
  PROBES=$((PROBES + 1))
  if [ "$(lint_todo "$box/openshapes.md" 8 | grep -c 'must open with')" != "3" ]; then
    printf '  SELFTEST FAIL  the three off-pattern open shapes are not all reported: %s\n' \
      "$(lint_todo "$box/openshapes.md" 8 | grep -c 'must open with')" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  fi

  # A lazy continuation folds into the item in markdown and used to count as zero lines, so a
  # 41-line finding written that way reported "within 8 lines".
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'
    printf 'a lazy continuation at column 0\n'; } > "$box/lazy.md"
  assert_says "$box/lazy.md" 8 'prose at column 0' "a column-0 continuation with no blank line"

  # And the legitimate shape it must not be confused with: a footnote AFTER a blank line.
  { printf '## Aberto\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n\n'
    printf 'A closing note.\n  and its indented continuation.\n'; } > "$box/footnote2.md"
  assert_says "$box/footnote2.md" 8 'prose at column 0' "a column-0 footnote after a blank line"

  assert_rc 93 "--check with an empty argument must not fall back to TODO.md" \
    bash "$SELF" --check ''

  # The DISPATCH, and not just the functions it dispatches to. `''` is the branch the suite uses —
  # `selftest || exit $?; check_file "$TODO"` — and r2 measured that deleting the `selftest ||`
  # half of it went unnoticed: `check_file` alone answers 0 over a healthy TODO.md and the run
  # looks identical. The poison makes the selftest report 97, a code no clean world produces, and
  # the two probes are a pair: the first pays the floor — proving the poison is armed at all —
  # before the second concludes anything about the path from it.
  #
  # These two do NOT close the deletion itself, and pretending otherwise is the failure this round
  # exists to stop: delete `selftest ||` and the probes below never run, because they live inside
  # the function that was just unhooked. What closes it is the coupling in check_file (see there) —
  # missing state, not one more assertion that the same edit could take with it.
  # Guarded on the poison being ABSENT, and that guard is not decoration: it is what makes the
  # recursion impossible by construction rather than by the branch these probes are testing. An
  # adversarial pass deleted that branch and the suite HUNG — the child ran the full selftest,
  # which spawned another child in the same world, forever. A sensor that hangs is worse than one
  # that lies, and this repo has just spent three REVIEW sessions on suites that never returned.
  if [ -z "${SDD_TODO_SELFTEST_POISON:-}" ]; then
    assert_rc 97 "the poison is armed: --selftest reports it" \
      env SDD_TODO_SELFTEST_POISON=1 bash "$SELF" --selftest
    assert_rc 97 "the bare dispatch runs the selftest and propagates its rc" \
      env SDD_TODO_SELFTEST_POISON=1 bash "$SELF"
  else
    PROBES_SKIPPED=$((PROBES_SKIPPED + 2))
  fi

  # `+8` passes bash's `[ -gt 0 ]` but explodes in `$((10#+8))`; `08` passes both and then dies in
  # `printf %d` as an invalid octal, announcing a cap it never enforced. The digit class and the
  # base-10 normalisation are each the only thing standing between those and a broken run.
  PROBES=$((PROBES + 1))
  if valid_cap '+8' || valid_cap '8 ' || valid_cap ' 8'; then
    printf '  SELFTEST FAIL  valid_cap accepts a signed or space-padded value\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  PROBES=$((PROBES + 1))
  if [ "$(SDD_TODO_CAP=08 bash "$SELF" --check "$(with_decided "$box/good.md")" 2>&1 | grep -oE 'within [0-9]+ lines')" \
       != "within 8 lines" ]; then
    printf '  SELFTEST FAIL  a leading-zero cap is not normalised to base 10\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # A file literally named `-` is stdin to both grep and awk: the file is never opened and the
  # sensor reports about whatever it was handed.
  PROBES=$((PROBES + 1))
  printf -- '## Aberto\n<!-- sdd:open -->\n\n- [x] **closed**\n' > "$box/-"
  printf -- '- [ ] **A** — `f:1` — w. — by `x` (2026-08-16)\n' > "$box/innocent.md"
  ( cd "$box" && bash "$SELF" --check - < innocent.md >/dev/null 2>&1 )
  if [ "$?" -ne 1 ]; then
    printf '  SELFTEST FAIL  a file named - was read from stdin instead of opened\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # Which message an off-pattern bullet gets is a decision, so it is asserted: `* [ ] **T**` is
  # not an item that opens badly, it is a line that is not a finding opener at all.
  printf -- '* [ ] **A title with the wrong bullet** — `f:1` — w. — by `x` (2026-08-16)\n' \
    > "$box/starbullet.md"
  assert_says "$box/starbullet.md" 8 'must open with' "an item opened with a * bullet"

  # A path shaped like `name=value` is a variable ASSIGNMENT to awk, which then reads stdin — the
  # sensor would lint whatever it was handed and report "ok" about a file it never opened.
  PROBES=$((PROBES + 1))
  printf -- '## Aberto\n<!-- sdd:open -->\n\n- [x] **closed**\n' > "$box/weird=path.md"
  printf -- '- [ ] **A** — `f:1` — w. — by `x` (2026-08-16)\n' > "$box/innocent.md"
  ( cd "$box" && bash "$SELF" --check 'weird=path.md' < innocent.md >/dev/null 2>&1 )
  if [ "$?" -ne 1 ]; then
    printf '  SELFTEST FAIL  an awk-assignment-shaped path was read from stdin, not from the file\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # The date rule is anchored to the LAST content line, and nothing proved it: a date in the title
  # with none in the tail used to be the difference between this rule and "a date anywhere".
  { printf -- '- [ ] **Dated title (2026-08-16)** — `bin/sdd:1` — why it matters.\n'
    printf '  A closing line with no attribution at all.\n'; } > "$box/titledate.md"
  assert_says "$box/titledate.md" 8 'no (YYYY-MM-DD)' "a date in the title but not in the tail"

  # The line number in every message comes from `start`; zeroing it left every probe green because
  # no assertion ever read one.
  { printf 'Filler prose.\n\n'
    printf -- '- [ ] **No date here** — `bin/sdd:1` — why it matters. — by `x`\n'; } > "$box/lineno.md"
  assert_says "$box/lineno.md" 8 'line 3:' "the reported line number points at the item"

  PROBES=$((PROBES + 1))
  if [ "$(count_items "$box/fenced.md")" != "1" ]; then
    printf '  SELFTEST FAIL  the count saw %s item(s) where the parser sees 1\n' \
      "$(count_items "$box/fenced.md")" >&2
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  # --- shapes that must fail, each by its OWN message ---
  printf -- '- [ ] plain title, no bold — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n' \
    > "$box/nobold.md"
  assert_says "$box/nobold.md" 8 'does not open with' "no bold title"

  # Bold LATER on the line is not a title. Without this probe the rule degrades to "has ** on the
  # first line" and both the selftest and the real file stay green.
  printf -- '- [ ] no title, just prose with some **bold** later — `bin/sdd:1` — why. — by `x` (2026-08-16)\n' \
    > "$box/latebold.md"
  assert_says "$box/latebold.md" 8 'does not open with' "bold not at the opening"

  printf -- '- [ ] **No anchor at all** — a vague wish. — found by `sdd-qa` in mission `m` (2026-08-16)\n' \
    > "$box/noanchor.md"
  assert_says "$box/noanchor.md" 8 'anchor before the found-by tail' "attribution backticks only"

  printf -- '- [ ] **Empty anchor** — `` — why. — found by `sdd-qa` in mission `m` (2026-08-16)\n' \
    > "$box/emptyanchor.md"
  assert_says "$box/emptyanchor.md" 8 'anchor before the found-by tail' "an empty backtick pair"

  # The tail carries a curly quote. Under mawk — the awk this repo actually runs — a regex with a
  # negated em-dash class is a negated BYTE class, so every character encoded with 0xE2 (’ “ ” …
  # – • → ★) broke the split and the rule degraded to "a backtick anywhere". Failing open on
  # ordinary punctuation, and invisible without this probe.
  # \u2019 written as an escape, not pasted: the character IS the trigger, so spelling it out
  # keeps the probe honest about what it exercises (and keeps shellcheck's SC1112 quiet).
  printf -- '- [ ] **No anchor, curly quote in tail** — a wish. — found by `sdd-qa` in the team\u2019s mission (2026-08-16)\n' \
    > "$box/utf8tail.md"
  assert_says "$box/utf8tail.md" 8 'anchor before the found-by tail' "a curly quote in the found-by tail"

  # No separator at all means no region an anchor could live in; the attribution alone must not
  # satisfy the rule.
  printf -- '- [ ] **A vague wish** with no separator whatsoever, found by `sdd-qa` (2026-08-16)\n' \
    > "$box/nosep.md"
  assert_says "$box/nosep.md" 8 'anchor before the found-by tail' 'an item with no em-dash separator'

  # The head rule alone could not see this: a stray field after the attribution pushes the agent
  # name INTO the head, whose backticks then satisfy the anchor rule. Head and tail must both
  # carry one — anchor before the last separator, agent after it.
  { printf -- '- [ ] **A vague wish with no anchor at all**\n'
    printf '  — found by `sdd-qa` in mission `20260816-probe`\n'
    printf '  — revisit after the merge (2026-08-16)\n'; } > "$box/tailless.md"
  assert_says "$box/tailless.md" 8 'last field names no' "an attribution that is not the tail"

  # A closed finding is deleted at ANY depth: written as a nested list item it used to be plain
  # body text, invisible to the ticked-box rule while GitHub still rendered it checked.
  { printf -- '- [ ] **Item with a nested closed finding** — `bin/sdd:1` — why.\n'
    printf '  - [x] **closed, hidden as a child**\n'
    printf '  — found by `x` (2026-08-16)\n'; } > "$box/nested.md"
  assert_says "$box/nested.md" 8 'ticked box' "a ticked box nested under an open item"

  printf -- '- [ ] **No date tail** — `bin/sdd:1` — why it matters. — found by `x`\n' \
    > "$box/nodate.md"
  assert_says "$box/nodate.md" 8 'no (YYYY-MM-DD)' "no date at all"

  # A parenthesis that is not a date. Without this the rule degrades to "the last line has a (
  # somewhere" and nothing notices.
  printf -- '- [ ] **Paren but no date** — `bin/sdd:1` — why. — found by `x` (see the handoff)\n' \
    > "$box/parennodate.md"
  assert_says "$box/parennodate.md" 8 'no (YYYY-MM-DD)' "a paren that is not a date"

  # GitHub renders `- [X]` and `* [x]` as checked too; keying the rule to the lowercase dash form
  # let a closed finding hide from the sensor entirely.
  printf -- '- [x] **Ticked box** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n' \
    > "$box/ticked.md"
  assert_says "$box/ticked.md" 8 'ticked box' "a ticked box"
  printf -- '- [X] **Ticked, uppercase** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n' \
    > "$box/tickedupper.md"
  assert_says "$box/tickedupper.md" 8 'ticked box' "an uppercase X box"
  printf -- '* [x] **Ticked, asterisk bullet** — `bin/sdd:1` — why. — found by `x` (2026-08-16)\n' \
    > "$box/tickedstar.md"
  assert_says "$box/tickedstar.md" 8 'ticked box' "an asterisk bullet"

  { printf -- '- [ ] **Nine content lines** — `bin/sdd:1` — why it matters here.\n'
    for i in 2 3 4 5 6 7 8; do printf '  filler line %s\n' "$i"; done
    printf '  — found by `x` in mission `m` (2026-08-16)\n'; } > "$box/toolong.md"
  assert_says "$box/toolong.md" 8 'content lines, cap is 8' "nine lines under a cap of eight"

  # A heading after an item must end it. No probe covered this, so deleting the heading rule
  # passed the selftest; the real file only caught it by accident, having headings mid-file.
  { cat "$box/good.md"; printf '\n### Another section\n'; } > "$box/heading.md"
  assert_clean "$(with_decided "$box/heading.md")" 8 "a heading after an item"

  # --- the knobs ---
  PROBES=$((PROBES + 1))
  # Herestring, not `lint_todo … | grep -q`: under `pipefail` a matching `grep -q` closes the pipe,
  # the upstream stage dies of SIGPIPE and the pipeline returns 141 — the repo's signature bug,
  # documented in CLAUDE.md. Shellcheck's SC2143 asks for the pipe; it is wrong for this file.
  local capout; capout="$(lint_todo "$box/toolong.md" 9)"
  if grep -q 'content lines' <<< "$capout"; then
    printf '  SELFTEST FAIL  the cap is not honoured — 9 lines still failed under cap 9\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  PROBES=$((PROBES + 1))
  if ! valid_cap 8 || valid_cap abc || valid_cap '' || valid_cap 1x || valid_cap 0 || valid_cap 00; then
    printf '  SELFTEST FAIL  valid_cap does not separate positive integers from typos and zero\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # End-to-end: the number the sensor REPORTS must be the number the parser SEES. Proving
  # count_items() alone is fence-aware is not enough — the defect this closes was the caller
  # reaching for a `grep -c` beside the parser, which no probe on the function could ever notice.
  # Invoked through `bash "$SELF"` so a checkout without the exec bit (tarball, zip,
  # core.fileMode=false) does not turn into a bogus "the count is wrong" diagnosis.
  { printf 'Format:\n\n```md\n- [ ] <what> — `f:1` — <why> — by `<a>` (YYYY-MM-DD)\n```\n\n## Aberto\n<!-- sdd:open -->\n\n'
    for i in $(seq 1 21); do
      printf -- '- [ ] **Item %s** — `bin/sdd:%s` (`bsym`) — matters. — found by `x` (2026-08-16)\n' "$i" "$i"
    done; } > "$box/counted.md"
  PROBES=$((PROBES + 1))
  local reported
  reported="$(SDD_TODO_CAP=8 bash "$SELF" --check "$(with_decided "$box/counted.md")" 2>&1 |
    grep -oE '[0-9]+ finding' | grep -oE '[0-9]+')"
  if [ "$reported" != "21" ]; then
    printf '  SELFTEST FAIL  the sensor reports %s finding(s) where the parser sees 21 — the count\n' \
      "${reported:-<none>}" >&2
    printf '                 is not coming from the parser\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # An unreadable file must not read as an empty one: awk prints nothing, and an empty count in a
  # numeric test is a `[` syntax error that falls THROUGH, so the run used to end in "ok, 0
  # finding(s)" with rc 0 — the sensor failing open on the file it exists to guard.
  # PROBES is incremented INSIDE the guard: as root, or on a filesystem that ignores mode bits,
  # the probe cannot run, and counting it anyway would let the summary claim a probe that did not.
  printf 'x\n' > "$box/unreadable.md"
  if chmod 000 "$box/unreadable.md" 2>/dev/null && [ ! -r "$box/unreadable.md" ]; then
    PROBES=$((PROBES + 1))
    # shellcheck disable=SC2034
    bash "$SELF" --check "$box/unreadable.md" >/dev/null 2>&1
    [ "$?" -eq 93 ] || {
      printf '  SELFTEST FAIL  an unreadable findings file did not exit 93\n' >&2
      FAILS=$((FAILS + 1)); fail_rc 92
    }
    chmod 644 "$box/unreadable.md" 2>/dev/null
  else
    # As root, or on a filesystem that ignores mode bits, this probe CANNOT run. Counting the skip
    # keeps the floor honest in both worlds: the earlier floor simply failed the whole suite in a
    # container, blaming "an assertion stopped firing" for an environment difference.
    PROBES_SKIPPED=$((PROBES_SKIPPED + 1))
  fi

  # ── the tail cut, and the code spans it used to cut inside ───────────────────────────────────
  # `last_sep` takes the LAST " — " in the item and calls everything after it the found-by field.
  # A code span in the attribution carrying an em-dash — a mission slug, a flag, a quoted message
  # — moves that cut INSIDE the span, and a perfectly well-formed item is reported as malformed.
  # It is a fail-open's mirror image: a false alarm, which costs the reader the trust that makes
  # the sensor worth reading at all.
  rule_begin
  cat > "$box/tailspan.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding whose attribution carries an em-dash in backticks** — `bin/sdd:42` — why it
  matters, in one clause. — found by `sdd-qa` in mission `a — b` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/tailspan.md")" 8 "an em-dash inside the attribution's code span"

  # TWO spans carrying a separator, and the scan has to walk past both. A loop that stopped at the
  # first one it had to skip would answer with a cut further left and call the item malformed for
  # a different reason — the same false alarm wearing another message.
  #
  # Note what this probe does NOT claim. The false alarm has exactly one direction: an em-dash
  # span BEFORE the last legitimate separator changes nothing, because the head keeps an earlier
  # complete span either way. A first draft here asserted the head side too and was red against
  # the FIXED parser — the fixture it used was genuinely malformed (its anchor sat in the tail),
  # so it was measuring the anchor rule and calling it the tail rule.
  cat > "$box/twospans.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with two em-dash spans in its tail** — `bin/sdd:42` — why it matters, in one
  clause. — found by `a — b` in mission `c — d` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/twospans.md")" 8 "two code spans carrying separators in the tail"

  # The rule must still BITE, or "ignore code spans" is just "stop checking". A tail with no code
  # span at all is still an item that never names its agent.
  cat > "$box/tailspan-bad.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with an em-dash in a span and no agent** — `bin/sdd:42` — because `a — b`
  matters — found by nobody at all (2026-08-16)
EOF
  assert_says "$box/tailspan-bad.md" 8 'last field names no' \
    "a code span earlier in the line does not excuse an agentless tail"

  # And the degenerate case: EVERY separator inside a span leaves no cut at all, which is the
  # same answer as an item with no separator — malformed, said out loud.
  cat > "$box/allspan.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding whose only separators hide in one span** — `a — b — c` (2026-08-16)
EOF
  assert_says "$box/allspan.md" 8 'no non-empty' \
    "an item whose every separator sits inside a code span"

  # The hole the span-skip opened, and the reason this rule has six probes and not four. The item
  # below names NO agent anywhere; its last content is a quoted phrase that happens to carry an
  # em-dash. The cut lands on the separator before that span, the span becomes the whole tail, and
  # its backtick pair satisfies "the tail names an agent". Before the span-skip existed the cut
  # fell INSIDE the span and the item was rejected — by accident, but rejected. Verified against
  # the merge-base copy of this sensor, which says `last field names no`; without this probe the
  # regression is invisible and an unattributed finding hides behind any trailing quoted phrase.
  cat > "$box/decoyspan.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with a decoy span and no attribution** — `bin/sdd:42` — `emdash — inside decoy span` (2026-08-16)
EOF
  assert_says "$box/decoyspan.md" 8 'opens with a code span' \
    "a trailing decoy span is not an attribution"

  # The same shape spread over a continuation line: the span opens on one physical line and closes
  # on the next, so a rule reading single lines instead of the joined body would miss it.
  cat > "$box/decoyspan-multi.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding with a decoy span across two lines** — `bin/sdd:42` — why it matters, in one
  clause. — `emdash — inside decoy span` (2026-08-16)
EOF
  assert_says "$box/decoyspan-multi.md" 8 'opens with a code span' \
    "a trailing decoy span split across lines is not an attribution either"

  # The `[ \t]*` in the rule, which had no probe of its own. The separator ends a physical line
  # and the decoy span opens the next, so the joined tail starts with the continuation indent
  # rather than with the backtick. Dropping the tolerance — a one-character edit to `/^`/` —
  # left the whole selftest green in the r2 adversarial pass while this shape, which is ordinary
  # authoring and not a contrivance, walked through unattributed.
  cat > "$box/decoyspan-indent.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A finding whose decoy span opens the continuation line** — `bin/sdd:42` — why it matters —
  `emdash — inside decoy span` (2026-08-16)
EOF
  assert_says "$box/decoyspan-indent.md" 8 'opens with a code span' \
    "a decoy span opening an indented continuation line is not an attribution"
  rule_end 7 'the found-by tail is cut outside the code spans, not inside them'

  # ── the box that lands on the line after its marker ──────────────────────────────────────────
  # Rule 2 (ticked box) is a per-line regex demanding the marker and the `[x]` on the SAME source
  # line. GFM does not ask for that: it ticks the box when the item's first rendered block is a
  # paragraph opening with `[x] `, and the marker's own line can vanish from the AST entirely —
  # an empty marker, or a link-reference definition, which emits no node. The result is a closed
  # finding rendering with a ticked box on GitHub while this sensor exits 0, on a file that looks
  # perfectly healthy. Measured against the merged sensor in the 12th adversarial round
  # (docs/handoffs/20260816-todo-enxuto/r12-caixa-partida.md), with the CommonMark AST as witness.
  #
  # Refused by name, like every other construct this file will not model — it is not a parser.
  rule_begin
  cat > "$box/splitmarker.md" <<'EOF'
# TODO

-
  [x] **a closed finding hiding behind an empty marker**

## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/splitmarker.md" 8 'bare list marker' \
    "an empty list marker above the findings section"

  cat > "$box/linkrefbox.md" <<'EOF'
# TODO

- [ref]: https://example.com
  [x] **a closed finding hiding behind a link reference**

## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/linkrefbox.md" 8 'bare [ ]/[x] box' \
    "a link-reference definition carrying the box on the next line"

  # The unticked twin. GitHub renders it as an OPEN task item, so it is a finding the count never
  # saw — the same hole the ticked rule had, one character away.
  #
  # ⚠️ The carrier here is the LINK REFERENCE, not the empty marker, and the asserted message is
  # the box rule's own. Written the other way — an empty marker, asserting the loose word "bare" —
  # the probe was answered by the MARKER rule and passed with the box rule narrowed to `[xX]`.
  # It survived the adversarial pass that way: a probe reading a message its neighbour also prints
  # measures the neighbour. Same defect this suite fixed in assert_says six probes at a time.
  cat > "$box/splitopen.md" <<'EOF'
# TODO

- [ref]: https://example.com
  [ ] **an open finding the counter never saw**

## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/splitopen.md" 8 'bare [ ]/[x] box' \
    "an unticked box that lands on the line after its marker"

  # The SAME carrier with an uppercase tick, and the reason it is a probe of its own: the box
  # rule's class is `[ xX]`, the ticked-box rule two screens up already probes its own `X` with
  # tickedupper.md, and this branch — the one that catches a CLOSED finding hidden on a split
  # line — had none. Narrowing the class to `[ x]` left the whole selftest green in the r2
  # adversarial pass while a `[X]` carrier walked straight through, which is the fail-open this
  # sensor exists to make impossible. GitHub renders `[X]` ticked; so must this.
  cat > "$box/splitopenupper.md" <<'EOF'
# TODO

- [ref]: https://example.com
  [X] **a closed finding hiding behind an uppercase tick on the split line**

## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/splitopenupper.md" 8 'bare [ ]/[x] box' \
    "an uppercase-ticked box that lands on the line after its marker"

  # The bare marker rule stopped being header-only. It was already refused INSIDE the findings
  # section; making it whole-file is what closes the carrier, and this probe is what keeps the
  # findings-section half from being deleted as a duplicate of the new one.
  cat > "$box/splitinside.md" <<'EOF'
## Aberto
<!-- sdd:open -->

-
  [x] **a closed finding inside the findings section**

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/splitinside.md" 8 'bare list marker' \
    "an empty list marker inside the findings section"

  # And the shapes that must NOT be swept up. A `[` opening ordinary prose is not a box, and the
  # well-formed item — whose own line carries `- [ ] ` — is not a bare box either.
  cat > "$box/notabox.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why it matters. See
  [the handoff](docs/handoffs/x.md) for the analysis. — found by `x` in mission `y` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/notabox.md")" 8 "a markdown link opening a continuation line is not a box"

  # One probe per piece of the box pattern `^[ \t>]*\[[ xX]\]([ \t]|$)`, because the r2 adversarial
  # pass loosened each and the selftest stayed green (issue #76, measured again on 8033a79). The
  # `>`: a GFM block quote carries list items, so a split box inside one renders ticked — dropping
  # the `>` let it through in silence, the fail-open direction.
  cat > "$box/quotedbox.md" <<'EOF'
# TODO

> - [ref]: https://example.com
>   [x] **a closed finding hiding behind a link reference inside a block quote**

## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why — found by `x` in mission `y` (2026-08-16)
EOF
  assert_says "$box/quotedbox.md" 8 'bare [ ]/[x] box' \
    "a box that lands on the line after its marker inside a block quote"

  # The final boundary: `[x]glued` is text to GitHub, not a task box. Without `([ \t]|$)` the rule
  # invents a violation on it — the direction the next editor answers by deleting the rule.
  cat > "$box/gluedbox.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why it matters, and the next line opens with a
  [x]glued token that renders as text. — found by `x` in mission `y` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/gluedbox.md")" 8 "a [x] glued to the next word is not a box"

  # The class: only ` `, `x` and `X` tick or open a box. Widened to any character, `[a] ` — a
  # label in prose — reads as a box too.
  cat > "$box/labelbox.md" <<'EOF'
## Aberto
<!-- sdd:open -->

- [ ] **A well-formed item** — `bin/sdd:42` — why it matters, and the next line opens with a
  [a] label that is prose. — found by `x` in mission `y` (2026-08-16)
EOF
  assert_clean "$(with_decided "$box/labelbox.md")" 8 "a bracketed letter that is not x is not a box"
  rule_end 9 'a box landing on the line after its marker is refused, not rendered'

  # Every exit path carries a probe, or the code that names it is decoration: mutating any of
  # these `exit`/`return` values used to survive the whole selftest.
  # ── The skeleton: sections are found by their MARKER, never by the heading text ─────────────
  # The heading above each marker is content in OUTPUT_LANG. These probes write it in two
  # languages and expect the same verdict, and every refusal is asserted by its own message.
  rule_begin
  cat > "$box/skel-en.md" <<'EOF'
# TODO

## Open
<!-- sdd:open -->

### Missing sensors

- [ ] **A well-formed finding** — `bin/sdd:42` — why it matters, in one clause.
  — found by `sdd-qa` in mission `20260924-probe` (2026-09-24)

## Decided — do not reopen
<!-- sdd:decided -->

- **A refuted finding** — measured, and the behaviour is intended — `docs/adr/0001.md` (2026-09-24)
EOF
  assert_clean "$box/skel-en.md" 8 "the skeleton with English headings"
  sed -e 's/^## Open$/## Aberto/' -e 's/^## Decided .*$/## Decidido/' "$box/skel-en.md" > "$box/skel-pt.md"
  assert_clean "$box/skel-pt.md" 8 "the same skeleton with Portuguese headings"
  # The count sees the finding and never the decided record: a record is not open work.
  PROBES=$((PROBES + 1))
  if [ "$(count_items "$box/skel-pt.md")" != "1" ]; then
    printf '  SELFTEST FAIL  the count saw %s item(s) in a skeleton with one finding and one record\n' \
      "$(count_items "$box/skel-pt.md")" >&2
    FAILS=$((FAILS + 1)); fail_rc 90
  fi
  # A marker QUOTED in the preamble is documentation — the seed explains its own markers — and
  # must neither open a section nor be reported as an orphan.
  { printf '# TODO\n\n> Each section carries `<!-- sdd:open -->` or `<!-- sdd:decided -->` below it.\n\n'
    tail -n +3 "$box/skel-en.md"; } > "$box/skel-quoted.md"
  assert_clean "$box/skel-quoted.md" 8 "a marker quoted inside preamble prose"
  { cat "$box/skel-en.md"; printf '\n## Notes\n\nfree text\n'; } > "$box/skel-strayafter.md"
  assert_says "$box/skel-strayafter.md" 8 'an H2 with no section marker' "an H2 without a marker after the sections"
  { printf '# TODO\n\n## Plan\n\nsome roadmap prose\n\n'; tail -n +3 "$box/skel-en.md"; } > "$box/skel-strayabove.md"
  assert_says "$box/skel-strayabove.md" 8 'an H2 with no section marker' "an H2 without a marker in the preamble"
  { cat "$box/skel-en.md"
    printf '\n## Backlog\n\n- [ ] **Parked** — `f:1` — why. — found by `x` (2026-09-24)\n'; } > "$box/skel-parked.md"
  assert_says "$box/skel-parked.md" 8 'under an H2 the skeleton does not have' "a finding parked under a stray H2"
  # The section ENDS at the next `##`: the same finding-shaped line is a finding above it and a
  # refused record below it. Without the boundary the open section would run to the end of the file.
  { cat "$box/skel-en.md"; printf -- '- [ ] **Late** — `f:1` — why. — found by `x` (2026-09-24)\n'; } \
    > "$box/skel-boundary.md"
  assert_says "$box/skel-boundary.md" 8 'a decided record carries no box' "the open section ends at the next H2"
  { printf '## Decided\n<!-- sdd:decided -->\n\n## Open\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A** — `f:1` — why. — found by `x` (2026-09-24)\n'; } > "$box/skel-order.md"
  assert_says "$box/skel-order.md" 8 'comes before the open one' "the decided section above the open one"
  # The second section is not optional (PR #167 review): `dseen` was recorded and never read, and a
  # file holding only the open section passed --check. Refused by the parser AND by the CLI, the
  # path the review reproduced.
  sed '/^## Decided/,$d' "$box/skel-en.md" > "$box/skel-nodecided.md"
  assert_says "$box/skel-nodecided.md" 8 'no decided section' "a file with the open section alone"
  assert_rc 1 "a file with the open section alone fails --check" bash "$SELF" --check "$box/skel-nodecided.md"
  { cat "$box/skel-en.md"; printf '\n## Open again\n<!-- sdd:open -->\n'; } > "$box/skel-dupopen.md"
  assert_says "$box/skel-dupopen.md" 8 'a second open marker' "two open markers"
  { printf '## Open\n\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **A** — `f:1` — why. — found by `x` (2026-09-24)\n'; } > "$box/skel-orphan.md"
  assert_says "$box/skel-orphan.md" 8 'with no `##` on the line above' "a blank line between the H2 and its marker"
  # The line under a `##` is judged before any rule that ends a line with `next`. Two headings back
  # to back, a heading on the last line and a heading over a bare box were all green, or all silent
  # about the heading, while the judgement sat below those rules (measured, rc 0 for the first two).
  { printf '## Plan\n'; tail -n +3 "$box/skel-en.md"; } > "$box/skel-backtoback.md"
  assert_says "$box/skel-backtoback.md" 8 'line 1: an H2 with no section marker' "two H2 back to back"
  { cat "$box/skel-en.md"; printf '\n## Tail\n'; } > "$box/skel-lastline.md"
  assert_says "$box/skel-lastline.md" 8 'an H2 with no section marker' "an H2 on the last line"
  { printf '## Plan\n[ ]\n\n'; cat "$box/skel-en.md"; } > "$box/skel-overbox.md"
  assert_says "$box/skel-overbox.md" 8 'line 1: an H2 with no section marker' "an H2 over a line another rule ends"
  { printf '## Plan\n- [x] done\n\n'; cat "$box/skel-en.md"; } > "$box/skel-overticked.md"
  assert_says "$box/skel-overticked.md" 8 'line 1: an H2 with no section marker' "an H2 over a ticked box"
  { printf '## Plan\n-\n\n'; cat "$box/skel-en.md"; } > "$box/skel-overmarker.md"
  assert_says "$box/skel-overmarker.md" 8 'line 1: an H2 with no section marker' "an H2 over a bare list marker"
  { printf '## Plan\nfoo\rbar\n\n'; cat "$box/skel-en.md"; } > "$box/skel-overcr.md"
  assert_says "$box/skel-overcr.md" 8 'line 1: an H2 with no section marker' "an H2 over a bare CR"
  rule_end 19 'the sections are found by their marker, never by the heading text'

  # ── An unmarked file is refused by the CLI, never guessed ─────────────────────────────────────
  rule_begin
  { printf '## Aberto\n\n'
    printf -- '- [ ] **A** — `f:1` — why. — found by `x` (2026-09-24)\n'; } > "$box/unmarked.md"
  assert_rc 99 "--check on a file with a heading and no marker must exit 99" \
    bash "$SELF" --check "$box/unmarked.md"
  assert_rc 99 "--count on a file with no marker must exit 99" \
    bash "$SELF" --count "$box/unmarked.md"
  { printf 'See the `<!-- sdd:open -->` marker in the seed.\n\n'
    printf -- '- [ ] **A** — `f:1` — why. — found by `x` (2026-09-24)\n'; } > "$box/quotedonly.md"
  assert_rc 99 "a marker quoted in prose does not section the file" \
    bash "$SELF" --check "$box/quotedonly.md"
  printf '## Open\r\n<!-- sdd:open --> \r\n\r\n- [ ] **A** — `f.sh:1` (`fsym`) — fine. — found by `x` (2026-09-24)\r\n' \
    > "$box/crlfmarker.md"
  assert_rc 0 "a CRLF file with trailing space after the marker is sectioned" \
    bash "$SELF" --check "$(with_decided "$box/crlfmarker.md")"
  rule_end 4 'a file without the open marker is refused by the CLI, never guessed'

  # ── The decided records: one line, a pointer, a date ─────────────────────────────────────────
  rule_begin
  { printf '## Open\n<!-- sdd:open -->\n\n## Decided\n<!-- sdd:decided -->\n\n> Records only.\n\n### Refuted\n\n'
    printf -- '- **`gate_QA` reads another mission** — refuted: the glob is scoped — `bin/sdd:614` (2026-09-24)\n'
    printf -- '- **Accepted risk** — a trade-off, written down — `docs/adr/0009.md` (2026-09-24)\n'; } \
    > "$box/decided-ok.md"
  assert_clean "$box/decided-ok.md" 8 "well-formed decided records with a quote and an H3"
  sed 's/^- \*\*Accepted risk\*\*/- [ ] **Accepted risk**/' "$box/decided-ok.md" > "$box/decided-box.md"
  assert_says "$box/decided-box.md" 8 'a decided record carries no box' "a box in the decided section"
  { cat "$box/decided-ok.md"; printf '  and a second line of analysis\n'; } > "$box/decided-wrap.md"
  assert_says "$box/decided-wrap.md" 8 'a decided record is one line' "a decided record that wraps"
  { cat "$box/decided-ok.md"; printf -- '- plain record — `x` (2026-09-24)\n'; } > "$box/decided-nobold.md"
  assert_says "$box/decided-nobold.md" 8 'a decided record opens with' "a decided record without a bold title"
  # The pointer must come AFTER the title: a title carrying its own code span is not evidence.
  { cat "$box/decided-ok.md"; printf -- '- **`gate` is fine** — decided, and nothing says where (2026-09-24)\n'; } \
    > "$box/decided-nopointer.md"
  assert_says "$box/decided-nopointer.md" 8 'points at its evidence' "a code span only in the title"
  { cat "$box/decided-ok.md"; printf -- '- **Undated** — decided — `docs/x.md`\n'; } > "$box/decided-nodate.md"
  assert_says "$box/decided-nodate.md" 8 'ends with (YYYY-MM-DD)' "a decided record with no date"
  { cat "$box/decided-ok.md"; printf 'a loose paragraph\n'; } > "$box/decided-prose.md"
  assert_says "$box/decided-prose.md" 8 'prose at column 0 in the decided section' "prose in the decided section"
  rule_end 7 'a decided record is one line carrying a pointer and a date'

  # ── The CLI: --allow-empty for a target with no findings yet, --count for mirrors ─────────────
  rule_begin
  printf '# TODO\n\n## Open\n<!-- sdd:open -->\n\n## Decided\n<!-- sdd:decided -->\n' > "$box/seedlike.md"
  assert_rc 0 "--allow-empty accepts a sectioned file with no findings" \
    bash "$SELF" --check "$box/seedlike.md" --allow-empty
  PROBES=$((PROBES + 1))
  if ! grep -q '^  ok    0 finding(s)' <<< "$(bash "$SELF" --check "$box/seedlike.md" --allow-empty 2>&1)"; then
    printf '  SELFTEST FAIL  --allow-empty did not report "ok    0 finding(s)" — sdd health reads that line\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  assert_rc 96 "an unknown flag after --check <file> must exit 96" \
    bash "$SELF" --check "$box/seedlike.md" --bogus
  # The count answers over a file that FAILS its lint: countable.md carries one finding and three
  # refused shapes. A count that waited for a clean file would hide the drift it exists to show.
  PROBES=$((PROBES + 1))
  if [ "$(bash "$SELF" --count "$box/countable.md" 2>/dev/null)" != "1" ]; then
    printf '  SELFTEST FAIL  --count did not print 1 over a file that fails its lint: %s\n' \
      "$(bash "$SELF" --count "$box/countable.md" 2>&1)" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  assert_rc 93 "--count on a missing file must exit 93" bash "$SELF" --count "$box/does-not-exist.md"
  # A mode given NO file names the missing argument (retro of batch 5, 2026-10-07): the empty name
  # printed "findings file missing or unreadable: " with nothing after the colon — the shape of a
  # file that vanished — and the caller went looking for a file instead of an argument. The rc stays
  # 93, the contract callers read; the rc is shared, so each side requires its own text AND the
  # absence of the other's.
  cli_says() { # cli_says <present> <absent> <label> <args...> — rc 93, from /
    PROBES=$((PROBES + 1))
    local present="$1" absent="$2" label="$3" out got; shift 3
    out="$(cd / && bash "$SELF" "$@" 2>&1)"; got=$?
    if [ "$got" -eq 93 ] && [[ "$out" == *"$present"* ]] && [[ "$out" != *"$absent"* ]]; then return 0; fi
    printf '  SELFTEST FAIL  %s — expected rc 93 with "%s" and without "%s", got rc %s: %s\n' \
      "$label" "$present" "$absent" "$got" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  }
  # Controls over cli_says itself (Codex review of PR #242): it is the only judge of the four probes
  # below and bumps PROBES on its own, so a body neutered to `return 0` left this rule green. As in
  # helper_selfcheck, each control reads the helper's MESSAGE from a subshell, where the counters
  # cannot move: one world per check it makes (the text, the absence, the rc), and one it must pass.
  local cmsg cfail=0
  cmsg="$(cli_says 'no findings file named' 'zzz' '<control>' --count "$box/does-not-exist.md" 2>&1)"
  case "$cmsg" in *'SELFTEST FAIL'*) ;; *) cfail=$((cfail + 1)) ;; esac
  cmsg="$(cli_says 'missing or unreadable' 'findings file' '<control>' --count "$box/does-not-exist.md" 2>&1)"
  case "$cmsg" in *'SELFTEST FAIL'*) ;; *) cfail=$((cfail + 1)) ;; esac
  cmsg="$(cli_says '1' 'zzz' '<control>' --count "$box/countable.md" 2>&1)"
  case "$cmsg" in *'got rc 0'*) ;; *) cfail=$((cfail + 1)) ;; esac
  cmsg="$(cli_says 'missing or unreadable' 'no findings file named' '<control>' --count "$box/does-not-exist.md" 2>&1)"
  [ -z "$cmsg" ] || cfail=$((cfail + 1))
  [ "$cfail" -eq 0 ] || { FAILS=$((FAILS + cfail)); fail_rc 90
    printf '  SELFTEST FAIL  cli_says missed %d of its 4 controls — the helper no longer judges what it reports\n' "$cfail" >&2; }
  cli_says 'no findings file named' 'missing or unreadable' "--count with no file names the argument" --count
  cli_says 'no findings file named' 'missing or unreadable' "--anchors with no file names the argument" --anchors
  cli_says 'no findings file named' 'missing or unreadable' "--check '' names the argument" --check ''
  cli_says 'missing or unreadable' 'no findings file named' "a named file that is absent is still missing" \
    --count "$box/does-not-exist.md"
  rule_end 9 'the CLI answers --count, names a missing file argument, and --allow-empty lowers the floor to zero'

  # ── Rule 5 has no shortcut: a physical line of the findings section holds at most 120 chars ──
  # The line cap counts PHYSICAL lines, so before this rule a whole analysis joined onto one line
  # passed as "1 line" — measured, 1794 characters answered `ok 1 finding(s), all within 8 lines`.
  # Characters, never bytes: mawk's length() counts bytes, and the accented probe below is the one
  # that proves the difference (120 characters, well over 120 bytes, must pass).
  rule_begin
  rep() { local s='' i; for ((i = 0; i < $2; i++)); do s+="$1"; done; printf '%s' "$s"; }
  long_item() { # <fill> <count> — one well-formed item on one physical line, 72 + <count> chars
    printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Accent** — `x.sh:1` (`xsym`) — %s — found by `sdd-qa` (2026-08-16)\n' \
      "$(rep "$1" "$2")"
  }
  long_item 'e' 49 > "$box/line121.md"
  assert_says "$box/line121.md" 8 '121 characters on one physical line, cap is 120' "a 121-character line is refused"
  assert_rc 1 "a 121-character line fails --check" bash "$SELF" --check "$box/line121.md"
  long_item $'\xc3\xbc' 48 > "$box/line120acc.md"
  # Witness that the fixture is what it claims: 120 characters, more than 120 bytes. A fixture that
  # drifted to plain ASCII would pass under a byte count and prove nothing.
  PROBES=$((PROBES + 1))
  if [ "$(sed -n 4p "$box/line120acc.md" | LC_ALL=C.UTF-8 wc -m)" -ne 121 ] \
    || [ "$(sed -n 4p "$box/line120acc.md" | LC_ALL=C wc -c)" -le 121 ]; then
    printf '  SELFTEST FAIL  the accented fixture is not 120 characters over more than 120 bytes\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  assert_rc 0 "120 accented characters (over 120 bytes) pass --check" bash "$SELF" --check "$(with_decided "$box/line120acc.md")"
  long_item 'e' 1728 > "$box/line1800.md"
  assert_says "$box/line1800.md" 8 '1800 characters on one physical line, cap is 120' "the 1800-character item is refused"
  { printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Short head** — `x.sh:1` — fine.\n'
    printf '  %s — found by `sdd-qa` (2026-08-16)\n' "$(rep 'e' 130)"; } > "$box/longcont.md"
  assert_says "$box/longcont.md" 8 'line 5: 165 characters on one physical line' "a long continuation line is refused"
  # The byte class this rule strips with is legal only in the C locale: gawk under C.UTF-8 refuses
  # it at PARSE time and every run of the sensor died (PR #167 review, reproduced with gawk 5.2.1).
  # The machine that runs this suite has mawk, which never complains, so the probe does not wait for
  # gawk: an `awk` first on PATH that refuses to run outside LC_ALL=C witnesses the locale the parser
  # is handed, whatever the caller exported.
  mkdir -p "$box/awkshim"
  printf '#!/usr/bin/env bash\n[ "${LC_ALL-}" = C ] || { echo "awk under LC_ALL=${LC_ALL-unset}" >&2; exit 2; }\nexec %q "$@"\n' \
    "$(command -v awk)" > "$box/awkshim/awk"
  chmod +x "$box/awkshim/awk"
  assert_rc 0 "the parser runs under LC_ALL=C whatever the caller's locale" \
    env LC_ALL=C.UTF-8 PATH="$box/awkshim:$PATH" bash "$SELF" --check "$(with_decided "$box/line120acc.md")"
  rule_end 7 'a physical line of the open section holds at most 120 characters'

  # ── Issue #257: a line holding only the anchor is exempt from the width cap ──────────────────
  # A real anchor outgrew the cap: a test file of a target repo sits at 117 characters, and with
  # `:420`, the backticks and the indent its line is 125. The anchor parser already reads the
  # `(symbol)` on the next physical line, so the only exempt line is ONE span in the anchor grammar
  # (`path:N`, printable ASCII). The path below keeps the real one's length, with one word of the
  # target's language swapped for an English one of the same length.
  rule_begin
  local lp='packages/backend/src/modules/sales-quote/infrastructure/__tests__/prisma-quoting-repository-query.integration.test.ts'
  mkdir -p "$box/${lp%/*}"
  { seq 1 419 | sed 's/^/l /'; printf 'sanity_perf_case\n'; seq 421 430 | sed 's/^/l /'; } > "$box/$lp"
  local wx='is exempt: write it alone and (`symbol`) on the next line'
  anchor_only() { # <anchor line> — one finding whose second physical line is <anchor line>
    printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Long anchor** —\n%s\n  (`sanity_perf_case`) — one second ceiling.\n  — found by `sdd-qa` in mission `y` (2026-10-15)\n' "$1"
  }
  anchor_only "  \`$lp:420\`" > "$box/w1.md"
  assert_rc 0 "a 125-character line holding only the anchor passes --check" \
    bash "$SELF" --check "$(with_decided "$box/w1.md")"
  anchor_only "  \`$lp:420\` (\`sanity_perf_case\`)" > "$box/w2.md"
  assert_says "$box/w2.md" 8 'line 5: 146 characters on one physical line' "the anchor line with its symbol is not exempt"
  anchor_only "  \`$(rep 'e' 60)/ $(rep 'e' 56):420\`" > "$box/w3.md"
  assert_says "$box/w3.md" 8 'line 5: 126 characters on one physical line' "a lone path-shaped span with a blank inside is not exempt"
  anchor_only "  \`$(rep 'e' 118):420\`" > "$box/w4.md"
  assert_says "$box/w4.md" 8 'line 5: 126 characters on one physical line' "a lone span with no path shape is not exempt"
  anchor_only "  see the case at \`$lp:420\`" > "$box/w5.md"
  assert_says "$box/w5.md" 8 "$wx" "a long line ending on a path span is not exempt, and names the exemption"
  # Absence, with the needle W5 just proved present as its witness: a misspelt needle would make
  # this probe pass over any message. The span it carries has no path shape.
  anchor_only "  \`xsym\` $(rep 'e' 123)" > "$box/w6.md"
  PROBES=$((PROBES + 1))
  local w6; w6="$(lint_todo "$box/w6.md" 8)"
  case "$w6" in
    *"$wx"*|'') printf '  SELFTEST FAIL  a long line with no path span is refused without the exemption — got: %s\n' \
                  "${w6:-<nothing>}" >&2
                FAILS=$((FAILS + 1)); fail_rc 91 ;;
    *'line 5: 132 characters on one physical line'*) ;;
    *) printf '  SELFTEST FAIL  a long line with no path span is not refused at its width — got: %s\n' "$w6" >&2
       FAILS=$((FAILS + 1)); fail_rc 91 ;;
  esac
  # The exempt span is the ANCHOR grammar, not "a dot or a slash" (Codex on PR #267): each probe
  # below passed the looser rule with rc 0. A URL, a path with no line, and prose behind a blank
  # the old class let through — a TAB, and a no-break space, whose bytes a NEGATED class admits.
  anchor_only "  \`https://example.com/$(rep 'e' 110).html\`" > "$box/w7.md"
  assert_says "$box/w7.md" 8 'line 5: 139 characters on one physical line' "a lone URL span is not exempt"
  anchor_only "  \`$lp\`" > "$box/w8.md"
  assert_says "$box/w8.md" 8 "$wx" "a lone path span with no :N is not exempt, and names the exemption"
  anchor_only "  \`$(rep 'e' 60)/x$(printf '\t')$(rep 'e' 60).md:420\`" > "$box/w9.md"
  assert_says "$box/w9.md" 8 'line 5: 134 characters on one physical line' "a TAB inside the anchor span voids the exemption"
  anchor_only "  \`$(rep 'e' 60)/x"$'\302\240'"$(rep 'e' 60).md:420\`" > "$box/w10.md"
  assert_says "$box/w10.md" 8 'line 5: 134 characters on one physical line' "a no-break space inside the anchor span voids the exemption"
  anchor_only "  \`https://example.com/$(rep 'e' 106).html:420\`" > "$box/w11.md"
  assert_says "$box/w11.md" 8 'line 5: 139 characters on one physical line' "a URL span with a line is not exempt: the path holds no colon"
  rule_end 11 'a line holding only the anchor is exempt from the width cap'

  # ── Issue 70: every sabotage it listed turns this selftest red ─────────────────────────────────
  # Each probe below was written against the mutant it names, applied to a scratch copy, and seen
  # red there before it was seen green here. The survivors it closes, one per probe:
  #   (a) the violation count replaced by the constant 3 — the only count probe HAD exactly 3;
  #   (c) the flush() of the ticked-box branch dropped — 5 violations quietly became 3;
  #   (d) `${2-$TODO}` loosened to `${2:-$TODO}` — the empty-argument probe only bit where a
  #       TODO.md happened to exist beside the sensor;
  #   b1/b2 the open-marker regex losing its `^` or its `[[:space:]]*$` — an indented, quoted or
  #       trailed marker then counted as the section, rc 0 where rc 99 is the honest answer.
  rule_begin
  { printf '## Open\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f.sh:1` (`fsym`) — fine. — by `x` (2026-08-16)\n'
    printf -- '1. [ ] one\n-  [ ] two\n'; } > "$box/countable2.md"
  PROBES=$((PROBES + 1))
  if ! grep -q '^2 shape violation(s)' <<< "$(bash "$SELF" --check "$(with_decided "$box/countable2.md")" 2>&1)"; then
    printf '  SELFTEST FAIL  the reported violation count is not 2 over a file with two violations\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  { printf '## Open\n<!-- sdd:open -->\n\n'
    printf -- '- [ ] no title here\n- [x] **closed**\n  and a tail — found by `x` (2026-08-16)\n'; } > "$box/tickflush.md"
  PROBES=$((PROBES + 1))
  if ! grep -q '^5 shape violation(s)' <<< "$(bash "$SELF" --check "$(with_decided "$box/tickflush.md")" 2>&1)"; then
    printf '  SELFTEST FAIL  a ticked box between an item and its tail no longer closes the item (not 5 violations)\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  assert_says "$box/tickflush.md" 8 'line 4: last line carries no (YYYY-MM-DD)' "the ticked box closes the item above it"
  assert_says "$box/tickflush.md" 8 'line 6: an indented line that belongs to no finding' "the tail after a ticked box belongs to no item"
  # An EXISTING, healthy file behind SDD_TODO_FILE: the loosened default would check it and answer
  # 0, while the empty argument must still be refused. Pointing at a missing file would not
  # discriminate — both spellings then answer 93.
  assert_rc 93 "--check '' is refused even when the default file exists and is healthy" \
    env SDD_TODO_FILE="$box/good.md" bash "$SELF" --check ''
  { printf '## Open\n  <!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/mark-indented.md"
  { printf '## Open\n> <!-- sdd:open -->\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/mark-quoted.md"
  { printf '## Open\n<!-- sdd:open --> x\n\n'
    printf -- '- [ ] **Good** — `f:1` — w. — by `x` (2026-08-16)\n'; } > "$box/mark-trailed.md"
  local m
  for m in mark-indented mark-quoted mark-trailed; do
    assert_rc 99 "--count refuses a file whose only open marker is $m" bash "$SELF" --count "$box/$m.md"
    assert_rc 99 "--check refuses a file whose only open marker is $m" bash "$SELF" --check "$box/$m.md"
  done
  rule_end 11 'the selftest goes red under every sabotage issue 70 listed'

  # ── The anchor names a file of the CHECKED repo, and its designated symbol sits near its line ──
  # ADR 0011. The fixture is a git repo of its own, and every probe runs from `/`: the base of
  # resolution is the checked file's repository, never the cwd and never this kit's $ROOT — probe 7
  # plants a path that exists ONLY in the kit, which is the one world that tells the two apart.
  rule_begin
  local ar="$box/anchorrepo"
  mkdir -p "$ar/src" && git -C "$ar" init -q 2>/dev/null
  { for i in $(seq 1 40); do
      if [ "$i" -eq 20 ]; then printf 'frobnicate_widget() { :; }\n'; else printf '# filler line %d\n' "$i"; fi
    done; } > "$ar/src/code.sh"
  anchor_item() { # anchor_item <file name> <head after the title> — one item in a TODO.md of $ar
    printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Anchor probe** — %s — by `x` (2026-08-16)\n' "$2" > "$ar/$1"
  }
  anchors_says() { # anchors_says <rc> <substring> <label> <args...> — the real --anchors path, from /
    PROBES=$((PROBES + 1))
    local want="$1" sub="$2" label="$3" out got; shift 3
    out="$(cd / && bash "$SELF" --anchors "$@" 2>&1)"; got=$?
    [ "$got" -eq "$want" ] && case "$out" in *"$sub"*) return 0 ;; esac
    printf '  SELFTEST FAIL  %s — expected rc %s and "%s", got rc %s: %s\n' "$label" "$want" "$sub" "$got" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  }
  anchor_item ok.md '`src/code.sh:20` (`frobnicate_widget`) — calls it, cites `docs/none.md`'
  anchors_says 0 '  ok    anchors: 1 measured, 0 off target' "an anchor on target passes" "$ar/ok.md"
  anchors_says 0 '  ok    anchors: 0 measured, 0 off target' "a prefix that matches nothing measures nothing" "$ar/ok.md" other/
  anchor_item off.md '`src/code.sh:31` (`frobnicate_widget`) — calls it'
  anchors_says 1 'anchor `src/code.sh:31` is off target — nearest `frobnicate_widget` is at line 20' \
    "eleven lines off is off target" "$ar/off.md"
  anchors_says 1 '  FAIL  anchors: 1 measured, 1 off target' "an off-target anchor is counted" "$ar/off.md"
  anchor_item nofile.md '`src/missing.sh:5` (`frobnicate_widget`) — calls it'
  anchors_says 1 'anchor `src/missing.sh` names no file of this repository' "a missing file is refused" "$ar/nofile.md"
  anchor_item nosym.md '`src/code.sh:20` (`unheard_of_symbol`) — calls it'
  anchors_says 1 'anchor `src/code.sh:20` — the designated symbol `unheard_of_symbol` does not occur in src/code.sh' \
    "a symbol the file does not carry is refused" "$ar/nosym.md"
  anchor_item whole.md '`src/code.sh:1` (`frobnicate_widget`) — calls it'
  anchors_says 0 '0 off target' "a whole-file anchor passes with the symbol anywhere" "$ar/whole.md"
  anchor_item glob.md '`src/*.sh:20` (`frobnicate_widget`) — calls it'
  anchors_says 1 'anchor `src/*.sh` names no file of this repository' "a glob is not an anchor" "$ar/glob.md"
  # The kit's own file, cited from a repo that does not have it. Witness first: a path that did not
  # exist under $ROOT either would make this probe vacuous.
  PROBES=$((PROBES + 1))
  [ -f "$ROOT/tests/check-todo.sh" ] || { FAILS=$((FAILS + 1)); fail_rc 92
    printf '  SELFTEST FAIL  the kit-only witness tests/check-todo.sh is not under $ROOT\n' >&2; }
  anchor_item kitonly.md '`tests/check-todo.sh:1` (`selftest`) — calls it'
  anchors_says 1 'anchor `tests/check-todo.sh` names no file of this repository' \
    "a file that exists only in the kit is not a file of the checked repo" "$ar/kitonly.md"
  # The title is not where the anchor lives: a path-shaped span in it (`src/code.sh` here, a real file)
  # used to become the whole-file anchor and let the off-target one right after it go unmeasured.
  printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Title citing `src/code.sh` and `frobnicate_widget`** — `src/code.sh:35` (`frobnicate_widget`) — why. — by `x` (2026-08-16)\n' > "$ar/titlepath.md"
  anchors_says 1 'anchor `src/code.sh:35` is off target' "a path in the title does not stand in for the anchor" "$ar/titlepath.md"
  # The LINT path, not only the report mode: `--check` (and the bare run over TODO.md) applies the
  # same rule, so an off-target anchor fails the suite that gates the phase. Probed through the CLI,
  # because a rule the report mode knows and check_file does not call is the shape this file forbids.
  PROBES=$((PROBES + 1))
  local lintout lintrc
  lintout="$(cd / && bash "$SELF" --check "$ar/off.md" 2>&1)"; lintrc=$?
  if [ "$lintrc" -ne 1 ] || ! grep -qF 'line 4: anchor `src/code.sh:31` is off target — nearest `frobnicate_widget` is at line 20' <<< "$lintout"; then
    printf '  SELFTEST FAIL  --check does not apply the anchor rule — rc %s: %s\n' "$lintrc" "$lintout" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  PROBES=$((PROBES + 1))
  if ! (cd / && bash "$SELF" --check "$(with_decided "$ar/ok.md")" >/dev/null 2>&1); then
    printf '  SELFTEST FAIL  --check refuses an anchor that is on target\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # "Of this repository" is a promise about the FILE, not about the spelling: a `..` that climbs out
  # of the checked repo, and a symlink whose target lives outside it, both name a regular file that
  # `-f` accepts. Planted beside the fixture repo, carrying the symbol, so only the escape is wrong.
  mkdir -p "$box/outside" && printf 'escaped_symbol\n' > "$box/outside/x.sh"
  ln -sf "$box/outside/x.sh" "$ar/src/link.sh"
  anchor_item climb.md '`../outside/x.sh:1` (`escaped_symbol`) — cites it'
  anchors_says 1 'anchor `../outside/x.sh` names no file of this repository' "a .. that leaves the repo is refused" "$ar/climb.md"
  anchor_item symlink.md '`src/link.sh:1` (`escaped_symbol`) — cites it'
  anchors_says 1 'anchor `src/link.sh` names no file of this repository' "a symlink out of the repo is refused" "$ar/symlink.md"
  # A title that never closes has no end, so nothing after it can be told apart from it: every span
  # is the title's, and the item has no anchor. The fallback to "the whole head" put a title path
  # back in the anchor's seat — the hole the title tag exists to close.
  printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Open `src/code.sh` — `src/missing.sh:3` — `frobnicate_widget` — by `x` (2026-08-16)\n' > "$ar/unclosed.md"
  anchors_says 1 'anchor `<none>` names no file of this repository' "a title with no closing ** has no anchor" "$ar/unclosed.md"
  printf '## Open\n\n- [ ] **No marker** — `src/code.sh:20` (`frobnicate_widget`) — w. — by `x` (2026-08-16)\n' > "$ar/nomark.md"
  anchors_says 99 'marker' "--anchors refuses a file without the open marker" "$ar/nomark.md"
  rule_end 17 'an anchor names a file of the checked repo and its designated symbol sits within 10 lines'

  # ── The anchor DESIGNATES one symbol, and only that symbol is measured (ADR 0015 §2) ──────────
  # `path:N` (`symbol`): the span right after the anchor, wrapped in parentheses. Any other span of
  # the item used to answer for the anchor, and one that occurs all over the file answered for a
  # rotten one — bin/sdd:1198 passed through a `gate_EXEC` in a comment, with the symbol the item
  # meant 53 lines away, and the `nearest` hint then carried the rot into the next re-anchoring.
  # Same fixture repo as above: `frobnicate_widget` at line 20, `# filler line N` everywhere else.
  rule_begin
  anchor_item noslot.md '`src/code.sh:20` — calls `frobnicate_widget`'
  anchors_says 1 'anchor `src/code.sh:20` designates no symbol' \
    "an anchor without the (symbol) slot is refused, even with the symbol right on its line" "$ar/noslot.md"
  # The witness first: the decoy must sit ON the anchored line, or the probe below proves nothing.
  PROBES=$((PROBES + 1))
  [ "$(sed -n 31p "$ar/src/code.sh")" = '# filler line 31' ] || { FAILS=$((FAILS + 1)); fail_rc 92
    printf '  SELFTEST FAIL  the decoy `filler line` is not on line 31 of the fixture\n' >&2; }
  anchor_item decoy.md '`src/code.sh:31` (`frobnicate_widget`) — cites `filler line`'
  anchors_says 1 'anchor `src/code.sh:31` is off target — nearest `frobnicate_widget` is at line 20' \
    "a span that occurs near the line no longer answers for the designated one, and the hint names it" "$ar/decoy.md"
  anchor_item later.md '`src/code.sh:20` — calls it (`frobnicate_widget`)'
  anchors_says 1 'anchor `src/code.sh:20` designates no symbol' \
    "a parenthesised span is the slot only right after the anchor" "$ar/later.md"
  printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Slot on the next line** — `src/code.sh:20`\n  (`frobnicate_widget`) — why. — by `x` (2026-08-16)\n' > "$ar/wrapped.md"
  anchors_says 0 '1 measured, 0 off target' "the slot may wrap to the continuation line" "$ar/wrapped.md"
  anchor_item short.md '`src/code.sh:20` (`fro`) — calls it'
  anchors_says 1 'anchor `src/code.sh:20` designates `fro`, shorter than 4 characters' \
    "a 3-character designated symbol does not count" "$ar/short.md"
  # The slot CLOSES: `)` right after the symbol, as `(` sits right before it. Read from the left
  # alone, a slot that never closed and one holding prose after the symbol both passed (PR #222).
  anchor_item noclose.md '`src/code.sh:20` (`frobnicate_widget` — calls it'
  anchors_says 1 'anchor `src/code.sh:20` designates no symbol' \
    "a slot that never closes designates nothing" "$ar/noclose.md"
  anchor_item trailing.md '`src/code.sh:20` (`frobnicate_widget` and more) — calls it'
  anchors_says 1 'anchor `src/code.sh:20` designates no symbol' \
    "a slot holds the symbol and nothing after it" "$ar/trailing.md"
  rule_end 8 'an anchor designates one symbol, and only that symbol is measured'

  # ── --baseline <ref>: a target's TODO.md fails only on what the ref did not have (issue 217) ──
  # A target adopting the kit inherits violations it did not write; a run that is red on all of
  # them is a run nobody reads. The diff is KEYED, never counted, and never by line number: the key
  # is the message plus the text of the line it names. The fixture is a git repo of its own, with a
  # tag `notodo` (no TODO.md) and a tag `base` (one undated item), and every probe runs from `/`.
  rule_begin
  local bl="$box/baselinerepo"
  mkdir -p "$bl/src" && git -C "$bl" init -q 2>/dev/null
  { for i in $(seq 1 40); do
      if [ "$i" -eq 20 ]; then printf 'frobnicate_widget() { :; }\n'; else printf '# filler line %d\n' "$i"; fi
    done; } > "$bl/src/code.sh"
  bl_commit() { # bl_commit <tag> — commit the fixture's tree, in the house's shape, and tag it
    git -C "$bl" add -A && git -C "$bl" -c user.email=probe@sdd -c user.name=probe \
      -c commit.gpgsign=false commit -qm "$1" && git -C "$bl" tag "$1"
  }
  bl_todo() { # bl_todo <item line>... — the fixture's TODO.md, one open item per argument
    { printf '# TODO\n\n## Open\n<!-- sdd:open -->\n'
      for it in "$@"; do printf '\n%s\n' "$it"; done
      printf '\n## Decided\n<!-- sdd:decided -->\n'; } > "$bl/TODO.md"
  }
  baseline_says() { # baseline_says <rc> <substring> <label> <args after the file...> — from /
    PROBES=$((PROBES + 1))
    local want="$1" sub="$2" label="$3" out got; shift 3
    out="$(cd / && bash "$SELF" --check "$bl/TODO.md" "$@" 2>&1)"; got=$?
    [ "$got" -eq "$want" ] && case "$out" in *"$sub"*) return 0 ;; esac
    printf '  SELFTEST FAIL  %s — expected rc %s and "%s", got rc %s: %s\n' "$label" "$want" "$sub" "$got" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  }
  local undated='- [ ] **Undated finding** — `src/code.sh:20` (`frobnicate_widget`) — calls it — by `x`'
  local good='- [ ] **Good finding** — `src/code.sh:20` (`frobnicate_widget`) — calls it — by `x` (2026-10-03)'
  bl_commit notodo
  bl_todo "$undated"; bl_commit base
  bl_todo "$good" "$undated"
  baseline_says 0 'TODO.md: 0 new shape violation(s) against base (1 inherited)' \
    "a violation the ref had, moved down by an item above it, is inherited" --baseline base
  bl_todo "$undated" '- [ ] **Second undated** — `src/code.sh:20` (`frobnicate_widget`) — calls it — by `x`'
  baseline_says 1 'TODO.md: 1 new shape violation(s) against base (1 inherited)' \
    "a violation the ref did not have is new" --baseline base
  bl_todo "${undated/Undated finding/Dated now} (2026-10-03)" \
    '- [ ] **Second undated** — `src/code.sh:20` (`frobnicate_widget`) — calls it — by `x`'
  baseline_says 1 'TODO.md: 1 new shape violation(s) against base (0 inherited)' \
    "fixing one violation does not pay for a new one" --baseline base
  bl_todo "$undated"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against notodo (0 inherited)' \
    "a ref without the file has no baseline, so every violation is new" --baseline notodo
  baseline_says 88 'is not a commit' "a ref that is not a commit is refused, never read as empty" \
    --baseline no-such-ref
  baseline_says 96 '--baseline needs a ref' "--baseline without a ref is a usage error" --baseline
  # The ref's copy is read from a temp file, and a temp file's own directory is the wrong root for
  # its anchors: every anchor of the copy would name no file, and an inherited off-target anchor
  # would come back as new. The copy resolves against the repository of the file it is a copy of.
  bl_todo "$undated" '- [ ] **Off target** — `src/code.sh:35` (`frobnicate_widget`) — calls it — by `x` (2026-10-03)'
  bl_commit base2
  baseline_says 0 'TODO.md: 0 new shape violation(s) against base2 (2 inherited)' \
    "an off-target anchor the ref had is inherited: the copy resolves against the real repo" --baseline base2
  # A target adopting the designated symbol: its old items carry no slot. Each one is a violation the
  # ref had too, so it is inherited — even moved down by the new item above it, which is new.
  local legacy='- [ ] **Legacy finding** — `src/code.sh:20` — calls `frobnicate_widget` — by `x` (2026-10-03)'
  bl_todo "$legacy"; bl_commit legacy
  bl_todo '- [ ] **New finding** — `src/code.sh:20` — calls `frobnicate_widget` — by `x` (2026-10-04)' "$legacy"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against legacy (1 inherited)' \
    "an old item without the slot is inherited, a new one is not" --baseline legacy
  rule_end 8 'a --baseline run fails only on what the ref did not have'

  rule_begin
  local historical_blob marked marker_sha
  bl_todo "$good"; bl_commit anchor-base || return 92
  baseline_says 0 '0 new shape violation(s) against anchor-base (0 inherited)' \
    'the anchor is valid in the base and the working tree' --baseline anchor-base
  seq 1 40 | sed '35s/.*/frobnicate_widget/' > "$bl/src/code.sh"
  anchors_says 1 'nearest `frobnicate_widget` is at line 35' \
    'the working tree records the displacement without a TODO edit' "$bl/TODO.md"
  baseline_says 1 '1 new shape violation(s) against anchor-base (0 inherited)' \
    'moving the symbol makes a new violation' --baseline anchor-base
  mv -- "$bl/src/code.sh" "$bl/src/displaced.sh" || return 92
  baseline_says 1 'names no file of this repository' \
    'deleting the target makes a new violation' --baseline anchor-base
  printf 'replacement_symbol\n' > "$bl/src/code.sh"
  baseline_says 1 'the designated symbol `frobnicate_widget` does not occur' \
    'removing the symbol makes a new violation' --baseline anchor-base
  marker_sha="$(git -C "$bl" rev-parse --short anchor-base)" || return 92
  marked=${good/ — by/ RESOLVED by $marker_sha — by}
  bl_todo "$marked"
  baseline_says 1 'the designated symbol `frobnicate_widget` does not occur' \
    'a resolution marker still needs a valid anchor'
  marked=${marked/frobnicate_widget/replacement_symbol}
  bl_todo "${marked/:20/:1}"
  baseline_says 0 'every anchor on target' 'the replacement anchor passes with the resolution marker'
  baseline_says 88 'is not a commit' 'an invalid ref cannot supply the base tree' --baseline missing-anchor-ref
  printf '## Open\n<!-- sdd:open -->\n' > "$box/outside/external.md"
  ln -s -- "$box/outside/external.md" "$bl/external.md" || return 92
  assert_rc 88 'baseline refuses a TODO symlink leading outside its repository' \
    bash "$SELF" --check "$bl/external.md" --baseline anchor-base
  bl_todo "$good"
  bl_commit anchor-invalid || return 92
  baseline_says 0 '0 new shape violation(s) against anchor-invalid (1 inherited)' \
    'a symbol absent on both trees is still inherited' --baseline anchor-invalid
  printf 'frobnicate_widget\n' > "$box/outside/code.sh"
  ln -s -- "$box/outside/code.sh" "$bl/src/link.sh" || return 92
  bl_todo "${good/code.sh:20/link.sh:1}"
  bl_commit anchor-link || return 92
  mv -- "$bl/src/link.sh" "$box/unused-link.sh" || return 92
  baseline_says 0 '0 new shape violation(s) against anchor-link (1 inherited)' \
    'a historical symlink outside the repository is an absent target' --baseline anchor-link
  bl_todo "$good"
  historical_blob=$(git -C "$bl" rev-parse anchor-base:src/code.sh) || return 92
  historical_blob="$bl/.git/objects/${historical_blob:0:2}/${historical_blob:2}"
  mv -- "$historical_blob" "$bl/hidden-object" || return 92
  baseline_says 93 'could not read historical blob' \
    'an unreadable blob is a measurement failure' --baseline anchor-base
  mv -- "$bl/hidden-object" "$historical_blob" || return 92
  rule_end 12 'anchors use the relevant tree'
  git -C "$bl" cat-file blob anchor-base:src/code.sh > "$bl/src/code.sh" || return 92

  local link_fails="$FAILS" symlink_blob
  mkdir -p "$bl/src/links" || return 92
  ln -s -- ../code.sh "$bl/src/links/target.sh" || return 92
  ln -s -- links//target.sh "$bl/src/chain.sh" || return 92
  ln -s -- src "$bl/alias" || return 92
  ln -s -- "$bl" "$bl/absolute-alias" || return 92
  ln -s -- './code.sh/' "$bl/src/not-a-dir.sh" || return 92
  ln -s -- $'code.sh\n' "$bl/src/newline.sh" || return 92
  ln -s -- loop.sh "$bl/src/loop.sh" || return 92
  ln -s -- missing/code.sh "$bl/src/dangling.sh" || return 92
  ln -s -- /src/code.sh "$bl/absolute-outside.sh" || return 92
  ln -s -- ../../src/code.sh "$bl/src/escapes.sh" || return 92
  ln -s -- ../../../code.sh "$bl/src/links/escapes.sh" || return 92
  bl_todo "${good/code.sh:20/chain.sh:20}" \
    "${good/src\/code.sh:20/alias\/code.sh:20}" \
    "${good/src/absolute-alias\/src}" \
    "${good/code.sh:20/not-a-dir.sh:20}" \
    "${good/code.sh:20/newline.sh:20}" \
    "${good/code.sh:20/loop.sh:20}" \
    "${good/code.sh:20/dangling.sh:20}" \
    "${good/src\/code.sh:20/absolute-outside.sh:20}" \
    "${good/code.sh:20/escapes.sh:20}" \
    "${good/code.sh:20/links\/escapes.sh:20}"
  bl_commit internal-links || return 92
  baseline_says 0 '0 new shape violation(s) against internal-links (7 inherited)' \
    'only links that cannot reach a regular file are invalid in both trees' --baseline internal-links
  mv -- "$bl/src/chain.sh" "$box/removed-chain.sh" || return 92
  baseline_says 1 '1 new shape violation(s) against internal-links (7 inherited)' \
    'removing the chain makes its anchor violation new' --baseline internal-links
  mv -- "$bl/alias" "$box/removed-alias" || return 92
  baseline_says 1 '2 new shape violation(s) against internal-links (7 inherited)' \
    'a historical directory alias also leads to its committed target' --baseline internal-links
  mv -- "$bl/absolute-alias" "$box/removed-absolute-alias" || return 92
  baseline_says 1 '3 new shape violation(s) against internal-links (7 inherited)' \
    'a link to the repository root can reach tracked content in the commit' --baseline internal-links
  symlink_blob=$(git -C "$bl" rev-parse internal-links:src/chain.sh) || return 92
  symlink_blob="$bl/.git/objects/${symlink_blob:0:2}/${symlink_blob:2}"
  mv -- "$symlink_blob" "$box/hidden-link-object" || return 92
  baseline_says 93 'could not read historical blob' \
    'an unreadable link is a measurement failure' --baseline internal-links
  mv -- "$box/hidden-link-object" "$symlink_blob" || return 92
  if [ "$FAILS" -eq "$link_fails" ]; then
    printf '  ok    anchors detect the removal of a valid internal symlink\n'
  fi

  local deep_link_fails="$FAILS" deep_link_probes="$PROBES" deep_index next_link=code.sh
  for ((deep_index = 41; deep_index >= 1; deep_index--)); do
    ln -s -- "$next_link" "$bl/src/deep-$deep_index.sh" || return 92
    next_link="deep-$deep_index.sh"
  done
  ln -s -- . "$bl/hop" || return 92
  ln -s -- hop "$bl/repeat" || return 92
  ln -s -- growing.sh/child "$bl/src/growing.sh" || return 92
  bl_todo "${good/code.sh/$next_link}" "${good/src\/code.sh/repeat\/repeat\/src\/code.sh}" \
    "${good/code.sh/growing.sh}"
  bl_commit deep-links || return 92
  mv -- "$bl/src/growing.sh" "$box/removed-growing-link.sh" || return 92
  anchors_says 0 '1 measured, 0 off target' \
    'the working tree accepts the 41-link chain' "$bl/TODO.md" "src/$next_link"
  baseline_says 0 '0 new shape violation(s) against deep-links (1 inherited)' \
    'the base accepts the deep chain and repeated directory alias and stops the growing cycle' --baseline deep-links
  mv -- "$bl/src/$next_link" "$box/removed-deep-link.sh" || return 92
  baseline_says 1 '1 new shape violation(s) against deep-links (1 inherited)' \
    'removing the deep chain makes its anchor violation new' --baseline deep-links
  mv -- "$bl/repeat" "$box/removed-repeat-link" || return 92
  baseline_says 1 '2 new shape violation(s) against deep-links (1 inherited)' \
    'removing the reused directory alias also makes its anchor violation new' --baseline deep-links
  if [ "$FAILS" -eq "$deep_link_fails" ] && [ "$((PROBES - deep_link_probes))" -eq 4 ]; then
    printf '  ok    anchors detect the removal of a valid deep internal symlink chain\n'
  fi

  # ── Rule 8: under --baseline, a bare PR number of a new item names a merged PR of this repository ──
  # A bare `PR #N` reads as a pull request of THIS repository, and the issue mirror links it there.
  # Under --baseline a new item's `PR #N` passes only when a commit subject of the local history
  # (HEAD and the ref) cites `#N`; the exit is `owner/repo#N`. Same fixture repo, from `/`.
  rule_begin
  local prline='- [ ] **Cites a PR** — `src/code.sh:20` (`frobnicate_widget`) — fixed in PR #9 — by `x` (2026-10-03)'
  bl_todo "$good"
  git -C "$bl" add -A && git -C "$bl" -c user.email=probe@sdd -c user.name=probe \
    -c commit.gpgsign=false commit -qm 'Merge pull request #7 from x/y' && git -C "$bl" tag prbase
  bl_todo "$good" "${prline/PR #9/PR #7}"
  baseline_says 0 'TODO.md: 0 new shape violation(s) against prbase (0 inherited)' \
    "a bare PR number a commit subject cites passes" --baseline prbase
  bl_todo "$good" "$prline"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against prbase (0 inherited)' \
    "a bare PR number no commit subject cites is new" --baseline prbase
  baseline_says 1 'owner/repo#9' "the message names the exit owner/repo#N" --baseline prbase
  bl_todo "$good" "${prline/PR #9/PRs #9}"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against prbase (0 inherited)' \
    "the plural PRs #N is read too" --baseline prbase
  bl_todo "$good" "${prline/PR #9/PR #70}"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against prbase (0 inherited)' \
    "#7 in a subject does not answer for #70" --baseline prbase
  local spans="${prline/Cites a PR/Spans}"
  bl_todo "$good" "${spans/PR #9/\`PR #9\`, x/y#9, issue #9}"
  baseline_says 0 'TODO.md: 0 new shape violation(s) against prbase (0 inherited)' \
    "a PR number in a code span, owner/repo#N and issue #N pass" --baseline prbase
  bl_todo "$good" "${prline/PR #9/GPR #9, SPRs #9}"
  baseline_says 0 'TODO.md: 0 new shape violation(s) against prbase (0 inherited)' \
    "a word that only ends in PR is not the tracker word" --baseline prbase
  bl_todo "$good" "${prline/PR #9/PR#9}"
  baseline_says 1 'TODO.md: 1 new shape violation(s) against prbase (0 inherited)' \
    "PR#N with no blank is read like PR #N" --baseline prbase
  bl_todo "$good" "$prline"
  baseline_says 0 'ok    ' "with no --baseline nothing is read"
  git -C "$bl" add -A && git -C "$bl" -c user.email=probe@sdd -c user.name=probe \
    -c commit.gpgsign=false commit -qm 'add an item citing a PR' && git -C "$bl" tag prinherit
  bl_todo '- [ ] **Above it** — `src/code.sh:20` (`frobnicate_widget`) — calls it — by `x` (2026-10-04)' "$good" "$prline"
  baseline_says 0 'TODO.md: 0 new shape violation(s) against prinherit (1 inherited)' \
    "a bare PR number the ref already had is inherited" --baseline prinherit
  # A shallow clone has a history it cannot read: the rule refuses nothing, and says so once.
  local shallow="$box/shallowrepo" shout shrc
  git clone -q --depth 1 "file://$bl" "$shallow" 2>/dev/null
  bl_todo "$good" "${prline/PR #9/PR #11}"; cp "$bl/TODO.md" "$shallow/TODO.md"
  shout="$(cd / && bash "$SELF" --check "$shallow/TODO.md" --baseline HEAD 2>&1)"; shrc=$?
  PROBES=$((PROBES + 1))
  case "$shrc:$shout" in
    0:*'shallow'*'0 new shape violation(s) against HEAD'*) ;;
    *) printf '  SELFTEST FAIL  a shallow clone refuses no PR number and says so — rc %s: %s\n' "$shrc" "$shout" >&2
       FAILS=$((FAILS + 1)); fail_rc 91 ;;
  esac
  rule_end 11 'under --baseline a bare PR number in a new item passes only when a commit subject of the local history cites it'

  # ── Rule 6: the RECURRED line, measured, outside the cap and the width ─────────────────────────
  # A finding that comes back from another project, mission or session gains ONE line, the item's
  # last: `RECURRED <n>: <where> (YYYY-MM-DD)[; <where> (YYYY-MM-DD)]*`, the returns only — the first
  # sighting stays in the found-by. When it parses it counts neither toward the cap nor toward the
  # width, and rule 4 reads the line above it; when it does not parse it is exempt from no width and
  # is a violation of its own. Every label carries the name of its case. Each probe was seen red
  # against the sensor before the rule existed or against the sabotaged copy that its commit names.
  rule_begin
  rec_item() { # rec_item <content lines> [<line>...] — one finding of <content lines> (>= 2) physical
    # lines, anchored on a real file of $box and closed by its dated found-by, then each <line> as is
    local n="$1" i l; shift
    printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Recurring finding** — `bin/sdd:1` (`bsym`) — it matters.\n'
    for ((i = 2; i < n; i++)); do printf '  body line %d of the finding.\n' "$i"; done
    printf '  — found by `sdd-qa` in mission `y` (2026-10-15)\n'
    for l in "$@"; do printf '%s\n' "$l"; done
  }
  local rok='  RECURRED 1: magic_tutor (2026-10-20)' l
  # The clean shapes. The second item of the first fixture has a continuation line of its own, so
  # any RECURRED state the first item leaves behind would accuse it.
  { rec_item 8 "$rok"
    printf '\n- [ ] **Plain finding** — `bin/sdd:1` (`bsym`) — it never came back.\n'
    printf '  — found by `sdd-qa` in mission `y` (2026-10-15)\n'; } > "$box/rec-cap.md"
  assert_clean "$(with_decided "$box/rec-cap.md")" 8 "recurred-at-cap: 8 content lines plus RECURRED pass"
  # Six entries, two of them on the same day: oldest first allows a tie. Witness first, so a line
  # that drifted under the width would not pass for one the exemption carried.
  local rwide='  RECURRED 6: dotp-remake/3.2c (2026-10-19); magic_tutor/pr25 (2026-10-20); sales_quote/20261020-lote (2026-10-20); dotp-remake/3.4a (2026-10-22); dotp-remake/3.4b (2026-10-23); amep-core (2026-10-23)'
  PROBES=$((PROBES + 1))
  [ "${#rwide}" -eq 200 ] || { FAILS=$((FAILS + 1)); fail_rc 92
    printf '  SELFTEST FAIL  the recurred-wide fixture is %d characters, not 200\n' "${#rwide}" >&2; }
  rec_item 3 "$rwide" > "$box/rec-wide.md"
  assert_clean "$(with_decided "$box/rec-wide.md")" 8 "recurred-wide: a 200-character RECURRED line passes the width"
  # The found-by wraps, and its date sits on its SECOND line only: rule 4 must read the line right
  # above RECURRED, not the RECURRED itself and not the line where the found-by opens.
  { printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Wrapped found-by** — `bin/sdd:1` (`bsym`) — it matters.\n'
    for l in 2 3 4 5 6; do printf '  body line %d of the finding.\n' "$l"; done
    printf '  — found by the relay of `/sdd-plan` in the 3.2 of `dotp-remake` and by `retrofit-watch`\n'
    printf '  in `magic_tutor` (2026-10-20)\n'
    printf '  RECURRED 2: dotp-remake/3.4a (2026-10-22); dotp-remake/3.4b (2026-10-23)\n'; } > "$box/rec-wrap.md"
  assert_clean "$(with_decided "$box/rec-wrap.md")" 8 "recurred-wrapped-found-by: a found-by on two lines at the cap, then RECURRED"
  # Trailing blanks are tolerated, as at the end of every other line this file reads.
  rec_item 2 "$rok  " > "$box/rec-trail.md"
  assert_clean "$(with_decided "$box/rec-trail.md")" 8 "recurred-trailing-blank: blanks after the last entry"
  # The reporting path, not only the parser: an item at the cap plus RECURRED, through --check.
  rec_item 8 "$rok" > "$box/rec-path.md"
  PROBES=$((PROBES + 1))
  local recout; recout="$(bash "$SELF" --check "$(with_decided "$box/rec-path.md")" 2>&1)"
  if ! grep -q '^  ok    1 finding(s)' <<< "$recout"; then
    printf '  SELFTEST FAIL  recurred-check-path: --check does not pass an item at the cap plus RECURRED — got: %s\n' \
      "$recout" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # The refused shapes. Every message names the line the item opens on (line 4 here), which is
  # what --baseline keys it by.
  local ropen='line 4: RECURRED opens with "RECURRED <n>: "' rentry='RECURRED entry 1 is not <where> (YYYY-MM-DD)'
  rec_item 3 '  RECURRED 2: magic_tutor (2026-10-20)' > "$box/rec-count.md"
  assert_says "$box/rec-count.md" 8 'line 4: RECURRED says 2, lists 1' "recurred-count: the number disagrees with the entries"
  rec_item 3 '  RECURRED 1: dotp remake (2026-10-19)' > "$box/rec-blank.md"
  assert_says "$box/rec-blank.md" 8 "line 4: $rentry" "recurred-blank: a blank inside <where>"
  rec_item 3 '  RECURRED 1: magic_tutor#25 (2026-10-20)' > "$box/rec-hash.md"
  assert_says "$box/rec-hash.md" 8 "line 4: $rentry" "recurred-hash: a # inside <where>"
  rec_item 3 '  RECURRED 1: magic_tutor (2026-13-40)' > "$box/rec-baddate.md"
  assert_says "$box/rec-baddate.md" 8 "line 4: $rentry" "recurred-bad-date: month 13, day 40"
  # One bound of the date at a time, in the SECOND entry: 2026-13-40 breaks two bounds at once, so a
  # loosened month (or day) alone would still be caught by the other, and the probe would prove one.
  local rd
  for rd in 2026-00-10 2026-13-01 2026-10-00 2026-10-32; do
    rec_item 3 "  RECURRED 2: a (2026-10-01); b ($rd)" > "$box/rec-date.md"
    assert_says "$box/rec-date.md" 8 'line 4: RECURRED entry 2 is not <where> (YYYY-MM-DD)' \
      "recurred-bad-date-bound: the second entry dated $rd"
  done
  rec_item 3 '  RECURRED 1: -x (2026-10-20)' > "$box/rec-lead.md"
  assert_says "$box/rec-lead.md" 8 "line 4: $rentry" "recurred-where-lead: <where> opens with a letter or a digit"
  local ro
  for ro in 'RECURRED 01: a (2026-10-20)' 'RECURRED 0: a (2026-10-20)' 'RECURRED : a (2026-10-20)' 'RECURRED 1 a (2026-10-20)'; do
    rec_item 3 "  $ro" > "$box/rec-opens.md"
    assert_says "$box/rec-opens.md" 8 "$ropen" "recurred-opens: $ro"
  done
  rec_item 3 '  RECURRED 2: a (2026-10-22); b (2026-10-20)' > "$box/rec-order.md"
  assert_says "$box/rec-order.md" 8 'line 4: RECURRED dates go oldest first' "recurred-order: a newer date before an older one"
  rec_item 3 '  RECURRED 2: a (2026-10-20); a (2026-10-22)' > "$box/rec-dup.md"
  assert_says "$box/rec-dup.md" 8 'line 4: RECURRED names a twice: one entry per project and mission' \
    "recurred-dup: the same <where> twice"
  rec_item 3 "$rok" '  and a body line after it.' > "$box/rec-notlast.md"
  assert_says "$box/rec-notlast.md" 8 'line 4: RECURRED is the last line of the item' "recurred-not-last: a body line after RECURRED"
  # At the cap on purpose: the second token line is a content line, the ninth, while the first is
  # not. Its own message carries no count, so it is the cap that bounds how many can follow.
  rec_item 8 "$rok" '  RECURRED 1: dotp-remake/3.4b (2026-10-23)' > "$box/rec-two.md"
  assert_says "$box/rec-two.md" 8 'line 4: one RECURRED line per item' "recurred-two: two RECURRED lines"
  assert_says "$box/rec-two.md" 8 'line 4: 9 content lines, cap is 8' \
    "recurred-two-counts: the second RECURRED line is a content line of the cap"
  # The fail-open this rule could open: the dates of RECURRED answering for the found-by.
  { printf '## Open\n<!-- sdd:open -->\n\n- [ ] **Undated above** — `bin/sdd:1` (`bsym`) — it matters.\n'
    printf '  — found by `sdd-qa` in mission `y`\n%s\n' "$rok"; } > "$box/rec-rule4.md"
  assert_says "$box/rec-rule4.md" 8 'line 4: last line carries no (YYYY-MM-DD)' "recurred-rule4: RECURRED does not date the found-by"
  # Prose behind the token is not exempt from the width, and it is refused by name.
  local rprose; rprose="  RECURRED often; see the handoff $(rep 'e' 95)"$'\xe2\x80\xa6'
  rec_item 2 "$rprose" > "$box/rec-prose.md"
  assert_says "$box/rec-prose.md" 8 'line 6: 130 characters on one physical line' "recurred-prose-wide: no width exemption"
  assert_says "$box/rec-prose.md" 8 "$ropen" "recurred-prose-wide: refused by name"
  # A malformed line is refused by name and ONLY by name. Held out of the cap, of rule 4 and of the
  # found-by cut, it stacks no second message on the same defect: here an item at the cap whose bad
  # line carries a separator and a code span, which inside the body would become the found-by tail.
  rec_item 8 '  RECURRED see the handoff — `x.sh`' > "$box/rec-alone.md"
  PROBES=$((PROBES + 1))
  local ralone; ralone="$(lint_todo "$(with_decided "$box/rec-alone.md")" 8)"
  if [ "$ralone" != "  $ropen" ]; then
    printf '  SELFTEST FAIL  recurred-no-cascade: a malformed RECURRED line says more than its own message — got: %s\n' \
      "${ralone:-<nothing>}" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  fi
  # Another spelling of the token is prose: a ninth content line.
  rec_item 8 '  Recurred 1: magic_tutor (2026-10-20)' > "$box/rec-case.md"
  assert_says "$box/rec-case.md" 8 'line 4: 9 content lines, cap is 8' "recurred-wrong-case: Recurred is prose"
  { rec_item 2; printf '\n## Decided\n<!-- sdd:decided -->\n- **A decided record** — `bin/sdd:1` — refuted (2026-10-15)\n%s\n' "$rok"; } \
    > "$box/rec-decided.md"
  assert_says "$box/rec-decided.md" 8 'line 10: a decided record is one line' "recurred-under-decided: a decided record gains no RECURRED"
  # A target at the cap already (the TEST_CMD of magic_tutor runs --baseline): a RECURRED added to an
  # inherited 9-line item is no new violation, because the line does not count and the key, the
  # message plus the text of the line the item opens on, does not move. `(1 inherited)` is the
  # witness that the base really carried the violation.
  local rr="$box/recurrepo"
  mkdir -p "$rr/bin" && git -C "$rr" init -q 2>/dev/null && cp "$box/bin/sdd" "$rr/bin/sdd"
  rr_commit() { git -C "$rr" add -A && git -C "$rr" -c user.email=probe@sdd -c user.name=probe \
    -c commit.gpgsign=false commit -qm "$1"; }
  { rec_item 9; printf '\n## Decided\n<!-- sdd:decided -->\n'; } > "$rr/TODO.md"; rr_commit base
  { rec_item 9 "$rok"; printf '\n## Decided\n<!-- sdd:decided -->\n'; } > "$rr/TODO.md"; rr_commit recurred
  PROBES=$((PROBES + 1))
  local rrout rrrc
  rrout="$(cd / && bash "$SELF" --check "$rr/TODO.md" --baseline HEAD~1 2>&1)"; rrrc=$?
  if [ "$rrrc" -ne 0 ] || ! grep -qF 'TODO.md: 0 new shape violation(s) against HEAD~1 (1 inherited)' <<< "$rrout"; then
    printf '  SELFTEST FAIL  recurred-baseline-inherited: RECURRED on an inherited item is new — rc %s: %s\n' \
      "$rrrc" "$rrout" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # The case of the task review: an item that inherited `one RECURRED line per item` grows by prose
  # token lines put BETWEEN its two valid ones, so the last line, the one parsed, stays valid and
  # that message keeps its key. While no token line counted, this read `0 new shape violation(s)
  # against HEAD~1 (1 inherited)`, rc 0. Every token line after the first is a content line now:
  # 3 + 30 + 1 = 34, and the cap message, which carries the number, is the new violation.
  { rec_item 3 "$rok" '  RECURRED 1: dotp-remake/3.4b (2026-10-23)'; printf '\n## Decided\n<!-- sdd:decided -->\n'; } \
    > "$rr/TODO.md"; rr_commit two
  { rec_item 3 "$rok"
    for l in $(seq 1 30); do printf '  RECURRED free prose line %d of an analysis that belongs in the handoff\n' "$l"; done
    printf '  RECURRED 1: dotp-remake/3.4b (2026-10-23)\n\n## Decided\n<!-- sdd:decided -->\n'; } > "$rr/TODO.md"
  rr_commit grown
  PROBES=$((PROBES + 1))
  rrout="$(cd / && bash "$SELF" --check "$rr/TODO.md" --baseline HEAD~1 2>&1)"; rrrc=$?
  if [ "$rrrc" -ne 1 ] || ! grep -qF 'TODO.md: 1 new shape violation(s) against HEAD~1 (1 inherited)' <<< "$rrout" \
    || ! grep -qF 'line 4: 34 content lines, cap is 8' <<< "$rrout"; then
    printf '  SELFTEST FAIL  recurred-baseline-extra-lines: token lines added to an inherited item are no new violation — rc %s: %s\n' \
      "$rrrc" "$rrout" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  rule_end 32 'a RECURRED line is measured, and outside the cap and the width when it parses'

  # ── Rule 7: a bare #N that names an item, in a file that numbers its items (item C) ──────────
  # magic_tutor numbers its items (`**57. …**`) and cites PRs and issues as `#N` too, so a bare
  # `#57` reads as "item 57" to one reader and "PR 57" to another; twice a session wrote it meaning
  # the item. Item 56 cites #57 BEFORE item 57 exists in the file, so the numbers are collected over
  # the whole file and judged at the end. The clean worlds are the exits the message names (PR,
  # issue, owner/repo), a number no item has, and a file that numbers nothing — which is this kit's
  # own TODO.md, where `PR #378` and a loose `#257` keep passing.
  rule_begin
  printf '%s\n' '## Aberto' '<!-- sdd:open -->' '' \
    '- [ ] **56. A first numbered finding** — `bin/sdd:42` (`bsym`) — see #57 for the cause.' \
    '  — found by `sdd-qa` (2026-08-16)' \
    '- [ ] **57. A second numbered finding** — `bin/sdd:42` (`bsym`) — matters.' \
    '  — found by `sdd-qa` (2026-08-16)' \
    > "$box/num-bare.md"
  assert_says "$box/num-bare.md" 8 'line 4: a bare #57 names item 57 of this file' \
    "a bare #57 that names a later item of a numbered file"
  sed 's/see #57 for/see (#57) for/' "$box/num-bare.md" > "$box/num-paren.md"
  assert_says "$box/num-paren.md" 8 'a bare #57 names item 57' "a #57 after a parenthesis is still bare"
  sed 's/see #57 for/see #56 for/' "$box/num-bare.md" > "$box/num-self.md"
  assert_says "$box/num-self.md" 8 'a bare #56 names item 56' "a bare #N that names an earlier item, its own"
  local numvar
  for numvar in 'PR #57' 'PRs #57' 'issue #57' 'Issues #57' 'j0ruge/magic_tutor#57' 'see #999'; do
    sed "s|see #57|see $numvar|; s|see see|see|" "$box/num-bare.md" > "$box/num-ok.md"
    assert_clean "$(with_decided "$box/num-ok.md")" 8 "a numbered file citing \"$numvar\""
  done
  # Each byte of the glued class has its own world: a degraded class loses one of them in silence.
  for numvar in 'v1.#57' 'v_#57' 'v/#57' 'v-#57'; do
    sed "s|see #57|see $numvar|" "$box/num-bare.md" > "$box/num-glued.md"
    assert_clean "$(with_decided "$box/num-glued.md")" 8 "a #57 glued after \"${numvar%#57}\" is not bare"
  done
  sed 's/\*\*56\. /**/; s/\*\*57\. /**/' "$box/num-bare.md" > "$box/num-unnumbered.md"
  assert_clean "$(with_decided "$box/num-unnumbered.md")" 8 "a file that numbers no item lets a bare #57 pass"
  # Numbering is digits, a dot and a blank opening the title: a title that opens with a count is
  # not a number, and loosening the test to "a digit in the title" made this world red.
  sed 's/\*\*56\. /**56 /; s/\*\*57\. /**57 /' "$box/num-bare.md" > "$box/num-count.md"
  assert_clean "$(with_decided "$box/num-count.md")" 8 "titles opening with a count and no dot number nothing"
  # A # and a blank before the digits is no #N: the digits are read right after the #, and a match
  # left unanchored read the 57 of "# 570" as a citation of item 57.
  sed 's/see #57 for/see # 570 for/' "$box/num-bare.md" > "$box/num-blank.md"
  assert_clean "$(with_decided "$box/num-blank.md")" 8 "a # followed by a blank cites nothing"
  # The reporting path, not only the parser: `--check` over the refused world is rc 1, the rc of
  # every shape violation (measured before this rule existed), and over a clean one rc 0.
  assert_rc 1 "--check refuses a bare #N that names an item" bash "$SELF" --check "$(with_decided "$box/num-bare.md")"
  sed 's/see #57 for/see PR #57 for/' "$box/num-bare.md" > "$box/num-pr.md"
  assert_rc 0 "--check accepts the same file citing PR #57" bash "$SELF" --check "$(with_decided "$box/num-pr.md")"
  rule_end 18 'a bare #N that names an item is refused in a file that numbers its items'

  assert_rc 95 "a non-integer cap must exit 95" env SDD_TODO_CAP=abc bash "$SELF" --check "$box/good.md"
  assert_rc 95 "a zero cap must exit 95"        env SDD_TODO_CAP=0   bash "$SELF" --check "$box/good.md"
  assert_rc 96 "an unknown option must exit 96" bash "$SELF" --bogus
  assert_rc 93 "a missing file must exit 93"    bash "$SELF" --check "$box/does-not-exist.md"
  # An open section with no items is the state this sensor exists to reach, and the kit's own file
  # reached it in batch 6: it passes and says `0 finding(s)`, the line sdd health reads. The floor
  # compares the parser's count with an independent count of the open section's item lines.
  printf '# Heading\n\n## Aberto\n<!-- sdd:open -->\n' > "$box/noitems.md"
  assert_rc 0 "an open section with no items passes" bash "$SELF" --check "$(with_decided "$box/noitems.md")"
  PROBES=$((PROBES + 1))
  if ! grep -q '^  ok    0 finding(s)' <<< "$(bash "$SELF" --check "$(with_decided "$box/noitems.md")" 2>&1)"; then
    printf '  SELFTEST FAIL  an empty open section did not report "ok    0 finding(s)" — sdd health reads that line\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # ...and the independent count reads the OPEN section only: not the format example fenced in the
  # preamble, not a record of the decided section — three item-shaped lines, two of them findings. The
  # open marker carries a trailing blank, which the marker rule allows.
  printf '%s\n' '# Heading' '```md' '- [ ] **an example in the preamble**' '```' '## Aberto' "$OPEN_MARKER " '' \
    '- [ ] **one**' '- [ ] **two**' '' '## Decided' "$DECIDED_MARKER" '- [ ] **a record**' > "$box/rawcount.md"
  PROBES=$((PROBES + 1))
  if [ "$(open_item_lines "$box/rawcount.md")" != 2 ]; then
    printf '  SELFTEST FAIL  open_item_lines counted %s item line(s), want 2 — the floor would compare against the wrong section\n' \
      "$(open_item_lines "$box/rawcount.md")" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # A file with no section markers is all findings (the legacy shape): every item line counts.
  printf '%s\n' '# TODO' '' '- [ ] **one**' '- [ ] **two**' > "$box/rawunmarked.md"
  PROBES=$((PROBES + 1))
  if [ "$(open_item_lines "$box/rawunmarked.md")" != 2 ]; then
    printf '  SELFTEST FAIL  open_item_lines counted %s item line(s) in an unmarked file, want 2\n' \
      "$(open_item_lines "$box/rawunmarked.md")" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  # And an unclosed fence above every item must still say WHY, instead of the floor's generic
  # "did the format change?" — the linter runs first for exactly this case.

  rule_begin
  # The two misplaced boxes look open if the fence or the section guard stops working.
  cat > "$box/resolved.md" <<'EOF'
# TODO
## Open
<!-- sdd:open -->
- [ ] **First finding** — `a.sh:1` (`alpha`) — fixed. RESOLVED by 012abcd
  Source: `handoff` — found by `sdd-qa` (2026-09-24)
- [ ] **Second finding** — `a.sh:2` (`alpha`) — fixed twice. RESOLVED by abcdef1
  ```text
  RESOLVED by 901abcd
  ```
  Source: `handoff` RESOLVED by 234abcd — found by `sdd-qa` (2026-09-24)
- [ ] **Full SHA-1** — RESOLVED by 0123456789abcdef0123456789abcdef01234567
- [ ] **Full SHA-256** — RESOLVED by 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
- [ ] **Oversize hash** — RESOLVED by 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0
- [ ] **Still open (RESOLVED by 7bcdef1 is an example)** — `a.sh:3` (`alpha`) — UNRESOLVED by 8bcdef1 or RESOLVED by abcdef1x.
~~~~md
~~~
- [ ] **Fenced example** — RESOLVED by 345abcd
~~~~
## Decided
<!-- sdd:decided -->
- **Decided record** — `a.sh:4` cites RESOLVED by 456abcd (2026-09-24)
- [ ] **Misplaced finding** — RESOLVED by 567abcd
EOF
  local resolved_out resolved_want
  resolved_want="$(printf '4\t012abcd\tFirst finding\n6\tabcdef1,234abcd\tSecond finding\n11\t%s\tFull SHA-1\n12\t%s\tFull SHA-256' \
    '0123456789abcdef0123456789abcdef01234567' '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef')"
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/resolved.md" 2>&1)" || [ "$resolved_out" != "$resolved_want" ]; then
    printf '  SELFTEST FAIL  --resolved expects exactly these open items:\n%s\n  got:\n%s\n' "$resolved_want" "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/noitems.md" 2>&1)" || [ -n "$resolved_out" ]; then
    printf '  SELFTEST FAIL  --resolved must exit 0 with no output for an empty backlog, got: %s\n' "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  assert_rc 99 "--resolved refuses a file without the open marker" bash "$SELF" --resolved "$box/rawunmarked.md"
  rule_end 3 '--resolved prints one line per open item that carries RESOLVED by'

  rule_begin
  cat > "$box/mixed-resolved.md" <<'EOF'
# TODO
## Open
<!-- sdd:open -->
- [ ] **Control** — RESOLVED by 012abcd and RESOLVED by abcdef1
- [ ] **Non-hexadecimal suffix** — RESOLVED by abcdef1 and RESOLVED by abcdef1x
- [ ] **Joined suffix** — RESOLVED by abcdef1-bad and RESOLVED by abcdef1
- [ ] **Missing value** — RESOLVED by abcdef1 and RESOLVED by
- [ ] **Too short** — RESOLVED by abcdef1 and RESOLVED by abcdef
- [ ] **Too long** — RESOLVED by abcdef1 and RESOLVED by 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0
## Decided
<!-- sdd:decided -->
EOF
  resolved_want="$(printf '4\t012abcd,abcdef1\tControl')"
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/mixed-resolved.md" 2>&1)" || [ "$resolved_out" != "$resolved_want" ]; then
    printf '  SELFTEST FAIL  --resolved must preserve only the fully valid item, got:\n%s\n' "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  rule_end 1 '--resolved refuses a mixed valid and malformed resolution item'

  rule_begin
  cat > "$box/inline-resolved.md" <<'EOF'
# TODO
## Open
<!-- sdd:open -->
- [ ] **Example only** — `RESOLVED by 012abcd as an example`
- [ ] **Real record** — `RESOLVED by abcdef1x` is an example. RESOLVED by 012abcd
- [ ] **Long delimiters** — ``a ` RESOLVED by abcdef1 example ``` b``
- [ ] **No joined proof** — RESOLVED by `an explanation` 012abcd and RESOLVED by abcdef1
- [ ] **Unpaired delimiter** — A literal ``` remains prose. RESOLVED by 012abcd
- [ ] **Escaped opener** — A literal \` marker. `RESOLVED by abcdef1 as an example`
- [ ] **Escaped run** — A literal \``RESOLVED by abcdef1 as an example`
- [ ] **Genuine malformed token** — `RESOLVED by abcdef1 as an example` RESOLVED by invalid and RESOLVED by 012abcd
- [ ] **Proof before span** — RESOLVED by abcdef1 `an example`
- [ ] **Even escapes** — \\`RESOLVED by abcdef1 as an example`
- [ ] **No unmatched join** — RESOLVED by ```012abcd and RESOLVED by abcdef1
## Decided
<!-- sdd:decided -->
EOF
  resolved_want="$(printf '5\t012abcd\tReal record\n8\t012abcd\tUnpaired delimiter\n12\tabcdef1\tProof before span')"
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/inline-resolved.md" 2>&1)" || [ "$resolved_out" != "$resolved_want" ]; then
    printf '  SELFTEST FAIL  --resolved must ignore inline examples and preserve real records, got:\n%s\n' "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  rule_end 1 '--resolved distinguishes inline examples from resolution records'

  rule_begin
  # Exercise an empty boundary and one with indentation but no content.
  awk 'NR == 8 { print " \t"; next } { print }' > "$box/paragraph-resolved.md" <<'EOF'
# TODO
## Open
<!-- sdd:open -->
- [ ] **Example in the next paragraph** — a stray backtick `

  `RESOLVED by abcdef1 as an example` is not a record.
- [ ] **Record in the next paragraph** — a stray backtick `

  RESOLVED by 012abcd — another stray backtick `
- [ ] **Wrapped span** — `an example
  RESOLVED by 012abcd as code` is not a record. RESOLVED by abcdef1
- [ ] **Wrapped record** — RESOLVED by
  012abcd
- [ ] **Split phrase** — RESOLVED

  by abcdef1
- [ ] **Incomplete record** — RESOLVED by abcdef1

  RESOLVED by

  012abcd
- [ ] **Records in two paragraphs** — RESOLVED by abcdef1

  RESOLVED by 012abcd
## Decided
<!-- sdd:decided -->
EOF
  resolved_want="$(printf '7\t012abcd\tRecord in the next paragraph\n10\tabcdef1\tWrapped span\n12\t012abcd\tWrapped record\n22\tabcdef1,012abcd\tRecords in two paragraphs')"
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/paragraph-resolved.md" 2>&1)" || [ "$resolved_out" != "$resolved_want" ]; then
    printf '  SELFTEST FAIL  --resolved expects these records from separate TODO paragraphs:\n%s\n  got:\n%s\n' "$resolved_want" "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  rule_end 1 '--resolved keeps inline code within its paragraph'

  rule_begin
  cat > "$box/block-resolved.md" <<'EOF'
# TODO
```markdown
## Open
<!-- sdd:open -->
- [ ] **Example in the preamble** — RESOLVED by 012abcd
```
## Open
<!-- sdd:open -->
- [ ] **Example inside an item** — still open.

      Some example code
      RESOLVED by abcdef1
      ```
- [ ] **Real record after indented code** — a valid finding.

      RESOLVED by 234abcd

  RESOLVED by
  345abcd
- [ ] **Example just after a fence** — still open.
  ```text
  Some example code
  ```
      RESOLVED by abcdef1
- [ ] **Phrase interrupted by a fence** — RESOLVED by
  ```text
  Some example code
  ```
  012abcd
- [ ] **Real record just after a fence** — a valid finding.
  ```text
  Some example code
  ```
  RESOLVED by abcdef1
## Scratch
```markdown
An example in an unmarked section.
```
- [ ] **Example outside the backlog** — RESOLVED by abcdef1
## Decided
<!-- sdd:decided -->
EOF
  resolved_want="$(printf '14\t345abcd\tReal record after indented code\n30\tabcdef1\tReal record just after a fence')"
  PROBES=$((PROBES + 1))
  if ! resolved_out="$(bash "$SELF" --resolved "$box/block-resolved.md" 2>&1)" || [ "$resolved_out" != "$resolved_want" ]; then
    printf '  SELFTEST FAIL  --resolved must ignore code blocks and keep the wrapped record, got:\n%s\n' "$resolved_out" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  rule_end 1 '--resolved distinguishes code blocks from resolution records'

  rule_begin
  cat > "$box/short-gap.expected" <<'EOF'
# TODO
## Open
<!-- sdd:open -->
- [ ] **Proof after a gap** — `a.sh:1` (`alpha`) — a stray backtick `

  RESOLVED by abcdef1 — another stray backtick `

  — found by `sdd-reviewer` (2026-09-24)
## Decided
<!-- sdd:decided -->
EOF
  # Expand the first paragraph boundary without moving the start line of the finding.
  awk 'NR == 5 { for (i = 1; i < 1000000; i++) print "" } { print }' \
    "$box/short-gap.expected" > "$box/long-gap.expected" || return 92
  if [ "$(wc -l < "$box/long-gap.expected")" -ne "$(( $(wc -l < "$box/short-gap.expected") + 999999 ))" ]; then
    printf '  SELFTEST FAIL  --resolved did not get the long blank run\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  local gap gap_rc
  resolved_want="$(printf '4\tabcdef1\tProof after a gap')"
  for gap in short long; do
    cp "$box/$gap-gap.expected" "$box/$gap-gap.md" || return 92
    PROBES=$((PROBES + 1))
    gap_rc=0
    resolved_out="$(timeout -k 2s 10s bash "$SELF" --resolved "$box/$gap-gap.md" 2>&1)" || gap_rc=$?
    if [ "$gap_rc" -ne 0 ] || [ "$resolved_out" != "$resolved_want" ] ||
       ! cmp -s "$box/$gap-gap.expected" "$box/$gap-gap.md"; then
      printf '  SELFTEST FAIL  --resolved needs the same proof and unchanged bytes for the %s blank run (rc %s), got: %s\n' \
        "$gap" "$gap_rc" "$resolved_out" >&2
      FAILS=$((FAILS + 1)); fail_rc 92
    fi
  done
  rule_end 2 '--resolved bounds work on consecutive blank lines'

  rule_begin
  local projected_cwd="$PWD" signing_config="$box/projected-signing.conf"
  git config --file "$signing_config" commit.gpgsign true &&
    git config --file "$signing_config" gpg.program false || return 92
  if ! GIT_CONFIG_GLOBAL="$signing_config" projected_fixture "$box/projected"; then
    printf '  SELFTEST FAIL  could not prepare the projected merge fixture\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi
  cd -- "$projected_cwd" || return 92
  rule_end 16 'projected merge checks anchors and item numbers'
  if [ "$FAILS" -eq "$RULE_MARK_FAILS" ]; then
    printf '  ok    projected merge checks anchors and item numbers\n'
  fi

  # Floor on the probe COUNT, for the same reason every other floor here exists: neutering all the
  # assert_* call sites made the summary print "0 probe(s)" and exit 0 — a selftest that ran
  # nothing reads exactly like a selftest that passed. The number moves only on purpose.
  if [ "$((PROBES + PROBES_SKIPPED))" -lt 258 ]; then
    printf '  SELFTEST FAIL  only %d probe(s) accounted for (%d ran, %d skipped), expected 258\n' \
      "$((PROBES + PROBES_SKIPPED))" "$PROBES" "$PROBES_SKIPPED" >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  if [ "$RULES_REPORTED" -lt "$RULES_FLOOR" ]; then
    printf '  SELFTEST FAIL  %d rule line(s) reported, expected %d — either a rule_end call site\n' \
      "$RULES_REPORTED" "$RULES_FLOOR" >&2
    printf '                 was deleted or one of the rules above went red\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 92
  fi

  # Direct assignment, deliberately NOT through fail_rc: two independent paths from "a probe
  # failed" to "the exit status is non-zero", so neutering either one alone still reddens the run.
  if [ "$FAILS" -ne 0 ] && [ "$SELFTEST_RC" -eq 0 ]; then SELFTEST_RC=92; fi

  SELFTEST_RAN_IN_PROC=1
  [ "$SELFTEST_RC" -eq 0 ] && printf '  ok    selftest: %d probe(s), the sensor measures what it claims\n' "$PROBES"
  return "$SELFTEST_RC"
}

# check_file <file> <cap> — the real check. Kept out of the top-level flow so the selftest can
# invoke it through `--check` without recursing into itself.
# require_marked_file <file> — the ONE guard the three entry points share (check_file, count_file,
# anchors_file): rc 93 when the file is not named, missing or unreadable, rc 99 when it carries no
# open marker.
# It was written three times and the copies had already drifted — only one printed the skeleton
# hint, only two refused an empty name.
require_marked_file() {
  local file="${1-}"
  # An empty name is a mode called with no file, or an unset variable — an ARGUMENT that is
  # missing, not a file. Same rc 93; its own sentence, since "missing or unreadable: " with nothing
  # after the colon sent the caller looking for a file (retro of batch 5).
  if [ -z "$file" ]; then
    printf '  FAIL  no findings file named — pass it after the mode (`--count TODO.md`, `--anchors TODO.md`); an empty name is never defaulted\n' >&2
    return 93
  fi
  if [ ! -f "$file" ] || [ ! -r "$file" ]; then
    printf '  FAIL  findings file missing or unreadable: %s\n' "$file" >&2
    return 93
  fi
  # Never guessed. The fallback that used to answer here — "no heading, so the whole file is
  # findings" — linted a target's entire narrative backlog and buried the real violations under
  # thousands of false ones. A file without the marker predates the skeleton; say so and stop.
  if ! has_open_marker "$file"; then
    printf '  FAIL  no %s marker in %s — the findings section is never guessed\n' "$OPEN_MARKER" "$file" >&2
    printf '        (skeleton: templates/todo.md of the sdd kit, one variant per OUTPUT_LANG)\n' >&2
    return 99
  fi
}

check_file() {
  local file="$1" cap="$2" n_items violations

  # The coupling that makes `selftest ||` undeletable from the bare dispatch, and it is STATE and
  # not an assertion on purpose. r2 measured the hole: drop the `selftest ||` half of the `''`
  # branch and check_file alone answers `ok 74 finding(s)`, rc 0, over a healthy TODO.md — the run
  # reads identical and every probe in this file has just been unhooked. An assertion could not
  # close that, because the assertions live inside the function the same edit removes; what closes
  # it is check_file refusing to speak on the bare path about a parser nothing measured.
  # `--check` is the explicit mode and is exempt: it names its file and makes no such claim.
  if [ "$EXPLICIT_MODE" -eq 0 ] && [ "$SELFTEST_RAN_IN_PROC" -eq 0 ]; then
    printf '  FAIL  the bare path reached check_file without running the selftest — the parser\n' >&2
    printf '        below is unmeasured, so its verdict on %s means nothing\n' "$(basename -- "$file")" >&2
    return 98
  fi

  # `-r`, not `-f`: an existing but unreadable file made awk print nothing, and "nothing" then
  # sailed through the floor as a `[` syntax error. Readability is checked where it can still be
  # reported honestly.
  #
  # This guard and the numeric check below OVERLAP on the unreadable case and each alone is enough
  # for it — so sabotaging either one alone survives the selftest, while sabotaging BOTH is caught.
  # That is redundancy, not decoration, and the distinction is worth naming because this file
  # deleted a rule for being decoration: the two cover different CAUSES that happen to meet here.
  # `-r` names the permission problem before awk runs; the numeric check catches any other way the
  # counter can come back non-numeric (awk killed, out of memory, a future parser bug). The probe
  # asserts the OUTCOME — unreadable file exits 93 — precisely so it does not care which one fires.
  require_marked_file "$file" || return $?

  n_items="$(count_items "$file")"
  case "$n_items" in
    '' | *[!0-9]*)
      printf '  FAIL  could not parse %s — the counter returned "%s"\n' "$file" "$n_items" >&2
      return 93 ;;
  esac

  # Lint BEFORE the floor, and the order is load-bearing: a stray unclosed fence above the first
  # item swallows every item, so the floor would fire first and answer "did the format change?"
  # when the parser knows the precise cause and has it ready to print.
  collect_violations "$file" "$cap" || return $?
  violations="$VIOLATIONS"
  if [ -n "$violations" ]; then
    printf '  FAIL  %s does not hold its shape:\n' "$(basename -- "$file")" >&2
    printf '%s\n' "$violations" >&2
    printf '\n%d shape violation(s)\n' "$(grep -c . <<< "$violations")" >&2
    return 1
  fi

  # Floor against a parser that lost the items: zero parsed while the open section still holds item
  # lines. It is never a headcount: this sensor exists to make the file SHRINK, and "at least one"
  # failed the run the day the cleanup finally worked (batch 6). The real defence against a parser
  # that stopped matching is the selftest, whose probes go red on every rule.
  local raw
  raw="$(open_item_lines "$file")"
  if [ "$n_items" -lt "$FLOOR" ] && [ "$raw" -gt 0 ]; then
    printf '  FAIL  no items parsed from %s, which holds %d item line(s) in its open section — did the format change?\n' "$file" "$raw" >&2
    return 94
  fi

  printf '  ok    %d finding(s), all within %d lines, carrying anchor + date, every anchor on target\n' "$n_items" "$cap"
  return 0
}

# collect_violations <file> <cap> — every shape violation of <file>, the lint's and the anchor
# rule's, one `  line N: <msg>` per line. Publishes VIOLATIONS and is CALLED, never read through
# `$( )`: anchor_scan publishes in globals, which die with a command substitution. The anchor rule
# (ADR 0011) is in here and not only in `--anchors`: a mission that moves code under an anchor goes
# red in the same suite run that gates its phase. check_file and baseline_file share it, so the two
# can never disagree about what a violation is.
collect_violations() {
  VIOLATIONS="$(lint_todo "$1" "$2")"
  anchor_scan "$1" "" lint || return $?
  if [ -n "$ANCHOR_VIOLATIONS" ]; then
    VIOLATIONS="${VIOLATIONS:+$VIOLATIONS$'\n'}$ANCHOR_VIOLATIONS"
  fi
}

# count_file <file> — prints the parser's item count and nothing else, even over a file that fails
# its lint. A caller that mirrors the findings elsewhere (an issue tracker, a dashboard) compares
# its own parser against this number; asking it to first make the file clean would hide exactly
# the drift the comparison exists to catch. The readability and marker refusals still apply: a
# number about a file that was never opened, or never sectioned, would be a guess.
count_file() {
  local file="$1" n
  require_marked_file "$file" || return $?
  n="$(count_items "$file")"
  case "$n" in '' | *[!0-9]*)
    printf '  FAIL  could not parse %s — the counter returned "%s"\n' "$file" "$n" >&2
    return 93 ;;
  esac
  printf '%s\n' "$n"
}

# Check the selected findings file and baseline as data for checkpoint replay.
check_findings_baseline() {
  local file="$1" baseline="$2" count verdict
  count="$(count_file "$file")" || return $?
  if [ ! -f "$baseline" ]; then
    printf '  FAIL  cannot read findings baseline: %s\n' "$baseline" >&2
    return 2
  fi
  verdict="$(awk -v expected="todo-findings $count" -f "$ROOT/tests/check-findings-baseline.awk" < "$baseline")" ||
    return $?
  if [ "$verdict" != 1 ]; then
    printf '  FAIL  expected one todo-findings %s in %s\n' "$count" "$baseline" >&2
    return 1
  fi
  printf '  ok    findings baseline matches the open count\n'
}

# ── The anchor rule (ADR 0011) ────────────────────────────────────────────────────────────────
# ANCHOR_REACH is the distance, in lines, the designated symbol may sit from the anchored line;
# ANCHOR_SYMBOL_MIN the shortest span that may be designated — a two-letter span occurs near almost
# any line and would satisfy the rule by accident.
ANCHOR_REACH=10
ANCHOR_SYMBOL_MIN=4
ANCHOR_BASE_OVERRIDE=''
ANCHOR_COMMIT=''

historical_tree_entry() {
  git -C "$1" ls-tree --format='%(objectmode) %(objectname)' "$2" -- ":(literal)$3" || return 93
}

# historical_file_oid <root> <commit> <path> — an absent or non-regular entry has no blob to scan.
historical_file_oid() {
  local root="$1" commit="$2" path entry
  path="$(realpath -ms -- "$root/$3")" || return 93
  [[ "$path" == "$root/"* ]] || return 0
  entry="$(historical_tree_entry "$root" "$commit" "${path#"$root/"}")" || return $?
  case "$entry" in 100644\ * | 100755\ *) printf '%s\n' "${entry#* }" ;; esac
}

historical_blob() {
  git -C "$1" cat-file blob "$2" || {
    printf '  FAIL  could not read historical blob %s in %s\n' "$2" "$1" >&2
    return 93
  }
}

# Resolve each component in the commit. Link targets are paths in that same tree, and a
# parent component can only move within it. A final slash still requires a directory.
historical_anchor_oid() {
  local root="$1" commit="$2" pending="$3" parent='' part path entry link depth=0 i
  local -a active_links suffix_lengths
  while [ -n "$pending" ]; do
    # Once only the saved suffix remains, that link's target has finished expanding.
    # The same directory link can then appear again in the suffix without forming a cycle.
    while ((depth > 0 && ${#pending} <= suffix_lengths[depth - 1])); do
      depth=$((depth - 1))
    done
    part="${pending%%/*}"
    if [[ "$pending" == */* ]]; then
      pending="${pending#*/}"
      pending="${pending:-.}"
    else
      pending=''
    fi
    case "$part" in
      ''|.) continue ;;
      ..)
        [ -n "$parent" ] || return 0
        parent="${parent%"${parent##*/}"}"
        parent="${parent%/}"
        continue ;;
    esac
    path="${parent:+$parent/}$part"
    entry="$(historical_tree_entry "$root" "$commit" "$path")" || return $?
    case "$entry" in
      040000\ *) parent="${parent:+$parent/}$part" ;;
      120000\ *)
        for ((i = 0; i < depth; i++)); do
          [ "${active_links[i]}" != "$path" ] || return 0
        done
        active_links[depth]="$path"
        suffix_lengths[depth]="${#pending}"
        depth=$((depth + 1))
        link="$(historical_blob "$root" "${entry#* }" && printf .)" || return $?
        link="${link%.}"
        case "$link" in
          "$root"|"$root"/*) parent=''; link=".${link#"$root"}" ;;
          /*|'') return 0 ;;
        esac
        pending="$link${pending:+/$pending}" ;;
      100644\ *|100755\ *)
        [ -n "$pending" ] || printf '%s\n' "${entry#* }"
        return 0 ;;
      *) return 0 ;;
    esac
  done
}

# anchor_base <file> — the repository the anchors of <file> are resolved against: the toplevel of
# the git checkout holding it, else its own directory. NEVER $ROOT: in a target repo the kit's tree
# would answer about the wrong files, and a file that exists only in the kit would pass. `git -C`
# and no `cd`, so no CDPATH can print into the substitution.
#
# ANCHOR_BASE_OVERRIDE wins when set. The baseline's temporary copy resolves against its repo;
# the projected file resolves against the root of its materialized tree, not against its directory.
anchor_base() {
  [ -z "$ANCHOR_BASE_OVERRIDE" ] || { printf '%s\n' "$ANCHOR_BASE_OVERRIDE"; return 0; }
  local dir; dir="$(dirname -- "$1")"
  git -C "$dir" rev-parse --show-toplevel 2>/dev/null || (CDPATH='' cd -- "$dir" && pwd)
}

# anchor_scan <file> [<prefix>] [lint] — measures the FIRST anchor of every open item of <file> whose
# anchor starts with <prefix> (all items without one). With `lint`, an item whose head carries no
# span AT ALL is left to rule 3 of the lint, which already names it ("no non-empty anchor"): the
# same defect reported twice would move every violation count the lint prints. Publishes, never prints — it is CALLED,
# never read through `$( )`, because globals set in a command substitution die with it:
#   ANCHOR_MEASURED    items measured
#   ANCHOR_VIOLATIONS  one `  line <L>: anchor `…` …` per violation, the lint's own shape
# The caller has already refused an unreadable or unmarked file.
anchor_scan() {
  local file="$1" prefix="${2-}" lint="${3-}" base breal target line start anchor ai i path n sp sym hits hit best dist rows
  # Every loop over these reads `${a[@]+"${a[@]}"}`: under `set -u`, bash 4.0-4.3 calls an EMPTY
  # array unbound and aborts, and the kit promises bash 4+ (bin/sdd reads its probe_agent the same
  # way). An item whose head carries no span at all is exactly an empty `sp_list` (PR #167 review).
  local -a sp_list
  ANCHOR_MEASURED=0; ANCHOR_VIOLATIONS=''
  rows="$(todo_awk "$file" 1 anchors)" || {
    printf '  FAIL  could not parse anchors in %s\n' "$file" >&2; return 93; }
  base="$(anchor_base "$file")"
  if [ -z "$ANCHOR_COMMIT" ]; then
    breal="$(realpath -e -- "$base" 2>/dev/null)" || breal="$base"
  fi
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    start="${line%%$'\t'*}"
    IFS=$'\t' read -r -a sp_list <<< "${line#"$start"}"
    if [ "$lint" = lint ]; then
      anchor=''; for sp in ${sp_list[@]+"${sp_list[@]}"}; do [ -z "${sp#$'\036'}" ] || { anchor=1; break; }; done
      [ -n "$anchor" ] || continue
    fi
    # The anchor: the first span shaped like a path — a `/` or a `.`, no space. A span that is not
    # (`frontmatter`, `sdd health`) is prose, skipped and never an anchor. Read by INDEX, because
    # the designated symbol is the span right after it.
    anchor=''; ai=-1
    for i in ${sp_list[@]+"${!sp_list[@]}"}; do
      sp="${sp_list[i]#$'\035'}"
      [ -n "$sp" ] || continue
      case "$sp" in $'\036'* | *' '*) continue ;; */* | *.*) anchor="$sp"; ai="$i"; break ;; esac
    done
    case "$anchor" in "$prefix"*) ;; *) [ -z "$prefix" ] || continue ;; esac
    ANCHOR_MEASURED=$((ANCHOR_MEASURED + 1))
    if [ -z "$anchor" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`<none>\` names no file of this repository — no span of the head is a path"$'\n'
      continue
    fi
    # `path:N`, `path:N-M`, `path:N,M,…`: the first number is the line. No number, or 1, is a
    # whole-file anchor.
    path="$anchor"; n=0
    if [[ "$anchor" =~ ^(.+):([0-9]+)([-,][0-9,-]*)?$ ]]; then path="${BASH_REMATCH[1]}"; n="${BASH_REMATCH[2]}"; fi
    # A glob or an absolute path names no file OF THIS REPOSITORY, whatever a shell would expand it
    # to. `-f` below is quoted and would refuse the glob anyway; the case is the rule said aloud.
    case "$path" in /* | *'*'* | *'?'* | *'['*)
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$path\` names no file of this repository"$'\n'; continue ;;
    esac
    # "Of this repository" is about the FILE: resolved, it must sit under the resolved base. `-f`
    # alone follows a `..` out of the repo and a symlink whose target lives elsewhere.
    if [ -n "$ANCHOR_COMMIT" ]; then
      target="$(historical_anchor_oid "$base" "$ANCHOR_COMMIT" "$path")" || return $?
    else
      target="$(realpath -e -- "$base/$path" 2>/dev/null)" || target=''
      case "$target" in "$breal"/*) [ -f "$target" ] || target='' ;; *) target='' ;; esac
    fi
    if [ -z "$target" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$path\` names no file of this repository"$'\n'
      continue
    fi
    # The designated symbol (ADR 0015 §2): the span right after the anchor, opened by a parenthesis
    # — `path:N` (`symbol`). It is the ONLY span measured, and the only one the hint names. Any
    # other span of the item used to count, and a span that occurs all over the file answered for a
    # rotten anchor: bin/sdd:1198 passed through a `gate_EXEC` in a comment while the symbol the
    # item meant sat 53 lines away, and a re-anchoring that followed the hint carried the rot on.
    sym=''
    case "${sp_list[ai + 1]-}" in $'\035'?*) sym="${sp_list[ai + 1]#$'\035'}" ;; esac
    if [ -z "$sym" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$anchor\` designates no symbol — write \`$anchor\` (\`<symbol>\`), the span the line holds"$'\n'
      continue
    fi
    if [ "${#sym}" -lt "$ANCHOR_SYMBOL_MIN" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$anchor\` designates \`$sym\`, shorter than $ANCHOR_SYMBOL_MIN characters — it occurs near any line"$'\n'
      continue
    fi
    best=''
    hits="$(
      if [ -n "$ANCHOR_COMMIT" ]; then
        historical_blob "$base" "$target"
      else
        cat -- "$target"
      fi | { grep -nF -- "$sym" || [ "$?" -eq 1 ]; } | cut -d: -f1
    )" || return 93
    for hit in $hits; do
      if [ "$n" -le 1 ]; then best=0; break; fi
      dist=$((hit > n ? hit - n : n - hit))
      if [ -z "$best" ] || [ "$dist" -lt "$(( best > n ? best - n : n - best ))" ]; then best="$hit"; fi
    done
    if [ -z "$best" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$anchor\` — the designated symbol \`$sym\` does not occur in $path"$'\n'
    elif [ "$n" -gt 1 ] && [ $(( best > n ? best - n : n - best )) -gt "$ANCHOR_REACH" ]; then
      ANCHOR_VIOLATIONS+="  line $start: anchor \`$anchor\` is off target — nearest \`$sym\` is at line $best"$'\n'
    fi
  done <<< "$rows"
  ANCHOR_VIOLATIONS="${ANCHOR_VIOLATIONS%$'\n'}"
}

# anchors_file <file> [<prefix>] — the report mode. The same refusals as count_file, then the
# measurement, then ONE summary assertion in the house shape: `ok` on stdout, `FAIL` on stderr.
anchors_file() {
  local file="${1-}" m=0
  require_marked_file "$file" || return $?
  anchor_scan "$file" "${2-}" || return $?
  if [ -n "$ANCHOR_VIOLATIONS" ]; then
    m="$(grep -c . <<< "$ANCHOR_VIOLATIONS")"
    sed 's/^  /  FAIL  /' <<< "$ANCHOR_VIOLATIONS" >&2
    printf '  FAIL  anchors: %d measured, %d off target\n' "$ANCHOR_MEASURED" "$m" >&2
    return 1
  fi
  printf '  ok    anchors: %d measured, 0 off target\n' "$ANCHOR_MEASURED"
}

projected_merge() (
  local base_ref="$1" head_ref="$2" file="$3" base head objects format scratch projection rc=0 tree
  local entry path mode oid diagnostics anchor_report
  if ! base="$(git --no-replace-objects rev-parse --verify --end-of-options "${base_ref}^{commit}" 2>/dev/null)" ||
     ! head="$(git --no-replace-objects rev-parse --verify --end-of-options "${head_ref}^{commit}" 2>/dev/null)"; then
    printf '  FAIL  projected merge base=%s head=%s: base or head is not a commit of this repository\n' \
      "$base_ref" "$head_ref" >&2
    return 1
  fi
  projection_failure() { printf '  FAIL  projected merge base=%s head=%s: %s\n' "$base" "$head" "$1" >&2; }
  # Use the same relative-path spelling accepted for TODO_FILE by load_config.
  while [ "${file#./}" != "$file" ]; do file="${file#./}"; done
  while [ "${file%/}" != "$file" ]; do file="${file%/}"; done
  case "/$file/" in *'//'* | *'/../'* | *'/./'*)
    projection_failure "expected a repository-relative TODO path: $file"; return 1 ;; esac
  objects="$(git rev-parse --path-format=absolute --git-path objects)" &&
    format="$(git rev-parse --show-object-format)" &&
    scratch="$(mktemp -d "${TMPDIR:-/tmp}/sdd-projected-todo-XXXXXX")" || {
      projection_failure 'could not prepare a temporary repository'; return 1; }
  trap 'rm -rf -- "$scratch"' EXIT

  # A scratch object store keeps merge objects out of the checkout and uses no local merge drivers.
  export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_ATTR_NOSYSTEM=1
  local -a projection_git=(git --git-dir="$scratch/repo")
  git init -q --bare --template= --object-format="$format" "$scratch/repo" &&
    printf '%s\n' "$objects" > "$scratch/repo/objects/info/alternates" &&
    mkdir -- "$scratch/tree" || { projection_failure 'could not initialize the temporary repository'; return 1; }

  projection="$("${projection_git[@]}" merge-tree --write-tree "$base" "$head" 2>&1)" || rc=$?
  case "$rc" in
    0) tree="${projection%%$'\n'*}" ;;
    1) projection_failure "merge conflict: $projection"; return 1 ;;
    *) projection_failure "git merge-tree failed (rc $rc): $projection"; return 1 ;;
  esac

  # Raw blobs avoid checkout filters and archive attributes. Never follow links from the projection.
  "${projection_git[@]}" ls-tree -rz "$tree" > "$scratch/entries" || {
    projection_failure 'could not list the projected tree'; return 1; }
  while IFS= read -r -d '' entry; do
    path="${entry#*$'\t'}"
    case "/$path/" in *'//'* | *'/../'* | *'/./'*)
      projection_failure "invalid path in the projected tree: $path"; return 1 ;; esac
    read -r mode _ oid <<< "${entry%%$'\t'*}"
    case "$mode" in 100644 | 100755) ;; *) continue ;; esac
    if [[ "$path" == */* ]]; then
      mkdir -p -- "$scratch/tree/${path%/*}" || {
        projection_failure "could not prepare directory for: $path"; return 1; }
    fi
    "${projection_git[@]}" cat-file blob "$oid" > "$scratch/tree/$path" || {
        projection_failure "could not read projected file: $path"; return 1; }
  done < "$scratch/entries"

  ANCHOR_BASE_OVERRIDE="$scratch/tree"
  rc=0
  anchor_report="$(anchors_file "$scratch/tree/$file" 2>&1)" || rc=$?
  if [ "$rc" -gt 1 ]; then
    projection_failure "could not measure projected TODO: $file"; printf '%s\n' "$anchor_report" >&2; return 1
  fi
  diagnostics="$(todo_awk "$scratch/tree/$file" 1 numbers)" || {
    projection_failure "could not parse projected item numbers: $file"; return 1; }
  if [ "$rc" -ne 0 ] || [ -n "$diagnostics" ]; then
    projection_failure "TODO check failed for $file"
    if [ "$rc" -ne 0 ]; then
      printf '%s\n' "$anchor_report" >&2
      printf '%s\n' '  Each TODO anchor path must name a regular file in the projected merge.' \
        '  For a symlink alias, cite the regular target file directly in the TODO.' >&2
    fi
    [ -z "$diagnostics" ] || printf '%s\n' "$diagnostics" >&2
    return 1
  fi
  printf '  ok    projected merge base=%s head=%s: no duplicate open item numbers in %s; %s\n' \
    "$base" "$head" "$file" "${anchor_report#*anchors: }"
)

# violation_keys <file> <violations> — one key per violation: the message (the text after
# `line N: `) and the text of line N of <file>, joined by \x1f. Never the number: an item added
# above an inherited violation moves it down, and a key carrying the number would call it new.
violation_keys() {
  local -a L
  local v n msg text
  mapfile -t L < "$1"
  while IFS= read -r v; do
    [ -n "$v" ] || continue
    if [[ "$v" =~ ^\ \ line\ ([0-9]+):\ (.*)$ ]]; then
      n="${BASH_REMATCH[1]}"; msg="${BASH_REMATCH[2]}"; text=''
      [ "$n" -ge 1 ] && [ "$n" -le "${#L[@]}" ] && text="${L[n-1]}"
    else
      msg="$v"; text=''
    fi
    printf '%s\x1f%s\n' "$msg" "$text"
  done <<< "$2"
}

# pr_scan <file> <cited> — rule 8, read only under --baseline: one `  line <L>: …` per bare `PR #N`
# (or `PRs #N`) of an open item that <cited>, the space-padded set of numbers the commit subjects
# cite, does not hold. <L> is the line the item OPENS on, so the --baseline key does not move.
# Code spans are cut first (backtick parity, as the lint does) and fenced lines are skipped; the
# word before the `#` is `PR` or `PRs` with a non-letter before it, so `x/y#9` and `issue #9` pass.
pr_scan() {
  LC_ALL=C awk -v cited="$2" -v omark="$OPEN_MARKER" -v dmark="$DECIDED_MARKER" '
    BEGIN { sect = 0; fence = 0; start = 0 }
    index($0, omark) == 1 { sect = 1; next }
    index($0, dmark) == 1 || /^## / { sect = 0; next }
    sect != 1 { next }
    /^[ \t>]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    /^[ \t>]*([-*+]|[0-9]+[.)])[ \t]+\[ \]/ { start = NR; delete said }
    start == 0 { next }
    {
      text = ""; rest = $0
      while ((p = index(rest, "`")) > 0) {
        text = text substr(rest, 1, p - 1)
        rest = substr(rest, p + 1)
        q = index(rest, "`"); if (q == 0) { rest = ""; break }
        rest = substr(rest, q + 1)
      }
      text = " " text rest
      while (match(text, /[^A-Za-z0-9_]PRs?[ \t]*#[0-9]+/)) {
        m = substr(text, RSTART, RLENGTH); text = substr(text, RSTART + RLENGTH)
        n = m; sub(/^.*#/, "", n)
        if (index(cited, " " n " ") == 0 && !(n in said)) {
          said[n] = 1
          print "  line " start ": bare PR #" n " is cited by no commit subject of the local history — a bare PR number is a merged pull request of this repository; write owner/repo#" n " for any other, also for a pull request of this repository that has not merged"
        }
      }
    }
  ' "$1"
}

# pr_cited <top> <ref> — publishes PR_CITED, the space-padded set of `#N` the commit subjects of HEAD
# and <ref> cite, and PR_UNREAD, the reason the history cannot be read (a shallow clone, a log that
# fails), empty when it can. CALLED, never read through `$( )`.
pr_cited() {
  local subjects
  PR_CITED=' '; PR_UNREAD=''
  if [ "$(git -C "$1" rev-parse --is-shallow-repository 2>/dev/null)" != false ]; then
    PR_UNREAD="$1 is a shallow clone (or its depth cannot be read)"; return 0
  fi
  if ! subjects="$(git -C "$1" log --format=%s HEAD "$2" -- 2>/dev/null)"; then
    PR_UNREAD="the history of $1 cannot be read"; return 0
  fi
  PR_CITED=" $(grep -oE '#[0-9]+' <<< "$subjects" | tr -d '#' | sort -u | tr '\n' ' ')"
}

# baseline_file <file> <cap> <ref> — the --baseline verdict. The ref's copy of the file is read from
# git into a temp file and collected exactly as the file itself is; then the two lists are compared
# as MULTISETS of keys, so each inherited violation pays for one current one and no more. A ref
# without the file, or a copy without the open marker, is an empty baseline — every violation is
# new, the closed direction. A ref that is not a commit is refused (rc 88), never read as empty: an
# empty baseline there would turn a typo into "everything is new" and a red run nobody can act on.
baseline_file() (
  local file="$1" cap="$2" ref="$3" dir top rel real commit oid copy base_v k i n_items new=0 inherited=0 newlines=''
  local -a cur_v cur_k
  local -A base_count
  if [ ! -f "$file" ] || [ ! -r "$file" ]; then require_marked_file "$file"; return $?; fi
  dir="$(dirname -- "$file")"
  top="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || top=''
  real="$(realpath -e -- "$file")" || return 93
  if [ -z "$top" ] || [[ "$real" != "$top/"* ]]; then
    printf '  FAIL  --baseline: %s is outside a git repository, so it has no ref to compare with\n' "$file" >&2
    return 88
  fi
  require_marked_file "$file" || return $?
  if ! commit="$(git -C "$top" rev-parse --verify -q --end-of-options "${ref}^{commit}" 2>/dev/null)"; then
    printf '  FAIL  --baseline: %s is not a commit of %s\n' "$ref" "$top" >&2
    return 88
  fi
  rel="$(git -C "$dir" rev-parse --show-prefix 2>/dev/null)" || return 93
  rel+="$(basename -- "$file")"
  oid="$(historical_file_oid "$top" "$commit" "$rel")" || return $?
  copy="$(mktemp "${TMPDIR:-/tmp}/sdd-todo-baseline-XXXXXX")" || {
    printf '  FAIL  --baseline: could not create a temp file\n' >&2; return 89; }
  trap 'rm -f -- "$copy"' EXIT
  base_v=''
  if [ -n "$oid" ]; then historical_blob "$top" "$oid" > "$copy" || return 93; fi
  if has_open_marker "$copy"; then
    ANCHOR_BASE_OVERRIDE="$top" ANCHOR_COMMIT="$commit" collect_violations "$copy" "$cap" || return $?
    base_v="$VIOLATIONS"
  fi
  # Rule 8 rides on the same keys: the ref's copy is scanned too, so a PR number it had is inherited.
  pr_cited "$top" "$commit"
  if [ -n "$PR_UNREAD" ]; then
    printf '  note  --baseline: %s, so no bare PR number is measured\n' "$PR_UNREAD"
  elif has_open_marker "$copy"; then
    k="$(pr_scan "$copy" "$PR_CITED")"
    [ -z "$k" ] || base_v="${base_v:+$base_v$'\n'}$k"
  fi
  while IFS= read -r k; do
    [ -n "$k" ] || continue
    base_count["$k"]=$(( ${base_count["$k"]:-0} + 1 ))
  done < <(violation_keys "$copy" "$base_v")
  collect_violations "$file" "$cap" || return $?
  if [ -z "$PR_UNREAD" ]; then
    k="$(pr_scan "$file" "$PR_CITED")"
    [ -z "$k" ] || VIOLATIONS="${VIOLATIONS:+$VIOLATIONS$'\n'}$k"
  fi
  # Two arrays in step: the violations and their keys, both skipping empty lines the same way.
  mapfile -t cur_v < <(grep . <<< "$VIOLATIONS")
  mapfile -t cur_k < <(violation_keys "$file" "$VIOLATIONS")
  for i in ${cur_v[@]+"${!cur_v[@]}"}; do
    k="${cur_k[i]}"
    if [ "${base_count["$k"]:-0}" -gt 0 ]; then
      base_count["$k"]=$(( base_count["$k"] - 1 )); inherited=$((inherited + 1))
    else
      new=$((new + 1)); newlines+="${cur_v[i]}"$'\n'
    fi
  done
  if [ "$new" -gt 0 ]; then
    printf '  FAIL  %s: %d new shape violation(s) against %s (%d inherited):\n' \
      "$(basename -- "$file")" "$new" "$ref" "$inherited" >&2
    printf '%s' "$newlines" >&2
    return 1
  fi
  # The floor, as in check_file: --allow-empty lowers it here too, so the flag is never inert.
  n_items="$(count_items "$file")"
  case "$n_items" in '' | *[!0-9]*)
    printf '  FAIL  could not parse %s — the counter returned "%s"\n' "$file" "$n_items" >&2
    return 93 ;;
  esac
  if [ "$n_items" -lt "$FLOOR" ] && [ "$(open_item_lines "$file")" -gt 0 ]; then
    printf '  FAIL  no items parsed from %s, which holds item line(s) in its open section — did the format change?\n' "$file" >&2
    return 94
  fi
  printf '  ok    %s: 0 new shape violation(s) against %s (%d inherited)\n' \
    "$(basename -- "$file")" "$ref" "$inherited"
  return 0
)

if ! valid_cap "$CAP"; then
  printf '  FAIL  SDD_TODO_CAP must be a positive integer, got: %s\n' "$CAP" >&2
  exit 95
fi
# Normalised to base 10 right after validation: `08` is a valid positive integer to valid_cap and
# to awk, but bash `printf %d` reads a leading zero as octal and dies on the 8 — the sensor then
# announced a cap it had not enforced and leaked a shell error next to an "ok".
CAP=$((10#$CAP))

case "${1:-}" in
  --selftest) selftest; exit $? ;;
  # `${2-$TODO}` and not `${2:-$TODO}`: an EMPTY argument is a caller passing an unset variable,
  # and defaulting it to TODO.md answered "ok" about a file the caller never named.
  --check)
    EXPLICIT_MODE=1
    CHECK_FILE="${2-$TODO}"; BASELINE=''
    shift; [ "$#" -gt 0 ] && shift
    # The flags after the file, read in a loop: a typo here must not silently check with the kit's
    # floor, nor silently skip it.
    while [ "$#" -gt 0 ]; do
      case "$1" in
        --allow-empty) FLOOR=0; shift ;;
        --baseline)
          [ "$#" -ge 2 ] && [ -n "$2" ] || { printf '  FAIL  --baseline needs a ref\n' >&2; exit 96; }
          BASELINE="$2"; shift 2 ;;
        *) printf '  FAIL  unknown option after --check <file>: %s\n' "$1" >&2; exit 96 ;;
      esac
    done
    if [ -n "$BASELINE" ]; then baseline_file "$CHECK_FILE" "$CAP" "$BASELINE"; exit $?; fi
    check_file "$CHECK_FILE" "$CAP"; exit $? ;;
  --count)    count_file "${2-}"; exit $? ;;
  --findings-baseline)
    [ "$#" -eq 3 ] && [ -n "$2" ] && [ -n "$3" ] ||
      { printf '  FAIL  --findings-baseline needs a findings file and a baseline\n' >&2; exit 96; }
    check_findings_baseline "$2" "$3"; exit $? ;;
  --resolved)
    [ "$#" -le 2 ] || { printf '  FAIL  too many arguments to --resolved\n' >&2; exit 96; }
    require_marked_file "${2-}" || exit $?
    todo_awk "$2" 1 resolved; exit $? ;;
  --anchors)
    [ "$#" -le 3 ] || { printf '  FAIL  too many arguments to --anchors\n' >&2; exit 96; }
    anchors_file "${2-}" "${3-}"; exit $? ;;
  --projected-merge)
    [ "$#" -eq 4 ] && [ -n "$2" ] && [ -n "$3" ] && [ -n "$4" ] || {
      printf '  FAIL  usage: --projected-merge <base> <head> <repo-relative-file>\n' >&2; exit 96; }
    projected_merge "$2" "$3" "$4"; exit $? ;;
  '')         selftest || exit $?; check_file "$TODO" "$CAP"; exit $? ;;
  *)          printf '  FAIL  unknown option: %s (see the usage header)\n' "$1" >&2; exit 96 ;;
esac
