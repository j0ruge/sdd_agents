#!/usr/bin/env bash
# Sensor for the Check cells of every mission checkpoint.
#
# The checkpoint's Check is the increment's own sensor: the runner never reads it, a human does,
# and the mission's metric quotes it verbatim as the proof that the increment works. So a Check
# that cannot fail is the same defect this kit hunts everywhere else — a label wearing an
# artifact's clothes.
#
# One shape produces it, and this mission shipped three of them before QA measured it. Every
# behavioural sensor in tests/ prints its assertions through the same pair:
#
#     pass() { printf '  ok    %s\n' "$1"; }                       -> stdout
#     fail() { printf '  FAIL  %s\n ...' "$1" ... >&2; }           -> stderr, SAME text
#
# A Check that merges the two streams and greps the bare assertion text therefore answers
# "the assertion exists", never "the assertion passed":
#
#     o=$(bash tests/check-kaizen.sh 2>&1); grep -c 'a row from another repo ...' <<< "$o"
#     -> 1 with the assertion green, and 1 with it red. Measured, not reasoned about.
#
# The fix is the anchor: `grep -c '^  ok    a row from another repo ...'`, which only the stdout
# side can satisfy. That is the rule this file enforces.
#
# What it measures, per row of every checkpoint table under docs/handoffs/ plus the template:
#   1. the row opens with its `|` and hands the runner exactly five columns when split on a raw
#      `|`. GFM makes the leading pipe optional and the runner reads such a row since PR #222, but
#      a reader of `|`-led lines skipped it whole, so it is refused here by name. A RAW pipe inside a
#      cell shifts Status and Commit one place and gate_EXEC starts reading a fragment of the
#      command as a status token. It is also what keeps rule 2 from failing open: with the columns
#      shifted, the Check cell this file reads is a truncation and the anchor rule would stop
#      applying in silence.
#      This rule is deliberately STRICTER than the runner and does not mirror it. `checkpoint_rows`
#      in bin/sdd rejoins GFM's `\|` by backslash parity, so an escaped pipe no longer breaks a
#      mission — but it stays refused HERE, in the kit's own checkpoints, because a Check needing a
#      pipe has a herestring form that is plainly better, and because the rejoin is a safety net for
#      what target repos write, not a licence for what this repo writes. Stricter and loud is the
#      one direction that costs nothing: the row fails, it never passes unmeasured.
#   2. a Check cell that merges stderr into stdout (`2>&1`, or any other spelling: `&>f`, `>&f`,
#      `2<&1`…, read by r2_merges, issue #269) AND greps must carry the `^  ok    ` anchor on
#      every grep that reads the merged output. Both halves of the precondition matter: without
#      a merge there is no FAIL text in the stream to confuse, and without `grep` nothing is being
#      read. Which grep reads it is rule2()'s answer (issue #258): the one whose herestring is a
#      variable a clean `NAME=$(… 2>&1)` captured, so a grep of a file owes nothing. A cell the
#      reader cannot follow keeps the cell rule: every grep anchored. A test runner's pass mark at
#      the start of the pattern (`'^ *✓ '`, issue #249) anchors like the ok prefix, on both paths.
#      And a counting grep (`-c`) of a pair `command` → `expected` whose expected value is only
#      zeros owes no anchor, on both paths (issue #272): it is green only when no line matches, so
#      never over a FAIL line its pattern matches — as long as the pair prints only its counts,
#      one zero per counting grep, so a grep that fails leaves it a word short (PR #274, round 2).
#      r2_greps decides it, pair by pair.
#   3. the rule is written where the next mission will meet it — templates/checkpoint.md and
#      agents/sdd-planner.md — so a checkpoint born tomorrow does not have to rediscover it.
#      Contract in three places, the house rule from CLAUDE.md.
#   4. the anchor it enforces IS the prefix the suite's sensors print, derived from every line of
#      theirs that opens a quoted ok prefix (a `pass()`, an inline `printf`, an `echo`, a Python
#      `print(`), counted per sensor file, rather than restated. See calibrate() for why that is
#      not decoration.
#   5. a path the Check tests with `test -e|-f|-s` (or the `[`/`[[` forms) is one its repository keeps:
#      `git check-ignore`, asked of the repo the checkpoint lives in, never of the cwd. An ignored
#      path is green on the machine that wrote it and red on a fresh clone (issue 211, measured in
#      a target repo; the kit's own checkpoints test no path today).
#   6. no row is `done` below a `blocked` one. The runner stops the line at the first blocked row,
#      so a done below it was closed outside the runner, past the stop (issue 216; no case in any
#      checkpoint when the rule was born, so it entered green).
#   7. the `atualizado:` of the frontmatter is no later than the clock (`date '+%Y-%m-%d %H:%M'`),
#      in --check and in the scan. The hour of an artifact comes from `date` run in the same batch;
#      one in the future is an hour written from memory. DECLARED LIMITS: only the form the
#      template gives (`YYYY-MM-DD HH:MM`) is read — the placeholder, a missing field and any
#      other form pass unread — and an invented hour IN THE PAST is not measurable from the file.
#
# What it deliberately does NOT measure: whether the expected value beside the arrow is the right
# one, whether the Check actually exercises the increment, or whether a Check with no grep at all
# is strong. All three are human judgement on the diff. Rule 2 stops the one regression that rots
# in silence, which is the half prose already lost twice.
#
# One narrower question about the expected value IS answered, but never by the scan and never by
# run-all.sh: `--red <checkpoint>` runs the Check of every `pending` row and refuses the one that
# is already green at HEAD (issue 92). It executes text a model wrote, so it is a tool the planner
# runs with the human present before closing PLAN-AUTO — never a gate, and the runner never calls
# it. gate_PLAN cannot run it either: derive_phase calls gate_PLAN on every derivation, so with
# I1 done its Check turns green and the mission would fall back to PLAN — an unsatisfiable gate.
# What --red proves is "not green", never "red for the right reason": `cmd; echo $?` printing 127
# for a command that does not exist yet is red to it. The planner writes that before into the plan,
# where a person reads it. A Check that prints NOTHING is refused, whatever its rc: the form
# `test -f x && echo yes` has no before to write down, and a command that was never found (rc 127)
# looks exactly like one that ran and said no. Only the strict form `command` → `expected` runs —
# one pair per cell; two pairs, or prose after the arrow, are refused as unmeasurable.
# Before grading, the reviewer inspects the cells and asks for `--green <checkpoint>` explicitly.
# It validates the table before running only `done` Checks. Like --red, it compares normalized
# stdout, not the shell status. A Check that needs a command's rc must include it in stdout.
# DECLARED LIMITS of --red, both measured on I0 and I6 of 20260918-a-excecao-do-chapeu-e-o-genero-
# diferido at its plan commit (79dd4df). The expected is compared with the WHOLE stdout, blanks
# folded: a Check whose expected is only the tail of what it prints (`sdd adr check …; echo rc=$?`
# → `rc=0`, over an ok line) reads red here and green to a person — the planner writes the noise to
# /dev/null. And a Check that reads OUTSIDE its repository (`~/repos/<other>/…`) is measured against
# today's world, not HEAD's: I6 read green in 2026-10 and red on the day it was planned.
#
# Every rule is STRUCTURAL — a pipe count, a shell token, an anchor literal — never a Portuguese
# word, for the same reason as check-todo.sh: the files it reads are mission content in the target
# repo's OUTPUT_LANG, so a rule keyed on prose would break in an English repo and would measure
# the writer's vocabulary instead of the Check's power.
#
# Usage: tests/check-checkpoint.sh              (selftest, then scan the kit — what run-all calls)
#        tests/check-checkpoint.sh --selftest   (probes only)
#        tests/check-checkpoint.sh --check <f>  (one checkpoint, no selftest, no floors — used BY
#                                                the selftest to exercise the real reporting path
#                                                without recursing)
#        tests/check-checkpoint.sh --scan <dir> (scan one tree, no selftest — likewise, so the
#                                                floors and the doc assertions get probed too)
#        tests/check-checkpoint.sh --calibrate <dir>
#                                               (derive the ok prefix from a tree of sensors and
#                                                compare it to the anchor — likewise)
#        tests/check-checkpoint.sh --red <checkpoint>
#                                               (run the Check of every pending row from the root of
#                                                the checkpoint's repository; refuse one already green,
#                                                one outside the strict form, one that prints nothing.
#                                                Run by the planner, never by run-all.sh)
#        tests/check-checkpoint.sh --red <checkpoint> --list
#                                               (run no Check: print `  <id>  <command>` for every
#                                                pending row, so the relay sees what --red would
#                                                open; the same refusals of shape, rc 93 with no
#                                                pending row. Run by the planner, never by run-all.sh)
#        tests/check-checkpoint.sh --red <checkpoint> --only <id>[,<id>…]
#                                               (run only the named pending Checks, under the same
#                                                refusals; an id that is no pending row is refused
#                                                before any Check runs. The last line says
#                                                `<k> of <n> … — a partial measure`, never `every one
#                                                red at HEAD`, even when the list names them all.
#                                                Run by the planner, never by run-all.sh)
#        tests/check-checkpoint.sh --green <checkpoint> [--review <mission> [--verified-inputs <head>:<ids>]] [--suite-log <log>]
#                                               (run only done Checks from the checkpoint's repository
#                                                root; report drift with expected and actual stdout
#                                                and the shell rc; rc 93 when there is no done row.
#                                                One run of a sensor answers every Check that starts
#                                                with it; with SDD_TEST_JOBS=1 each runs its own
#                                                unless answered by the suite log)
#
# With --suite-log, the checkpoint repository must be clean and <log>.head must bind its commit
# to the tests/run-all.sh producer. A receipt with only the commit requires a live Check.
# The log must end in suite green. Only `x=$(bash tests/check-S.sh 2>&1)` and plain, unambiguous
# steps in the checkout's tests/run-all.sh are replayed. The whole row must be a projection:
# contiguous sensor captures, then literal grep counts of captured output and optionally an echo
# of their results. The first capture must match the first declared and logged serial suite step.
# Any further captures must follow consecutive steps. Unknown source commands before a capture
# or before its closing boundary require live execution. File counts also require a live run
# because the sensor can update the file.
# Other rows and divergent projections enter the same live scheduler, including sensor sharing.
# The initial tree is sampled once before any Check runs.
#
#        tests/check-checkpoint.sh {--risks|--risks-required} <mission-directory>
#                                               (validate links without running Checks; required also demands the marker)
#
# ── Known limits, stated so nobody re-discovers them as surprises ──────────────────────────────
#    - (issue #565, D15) the table reader counts a row written inside an HTML block such as `<pre>`.
#      That adds an increment to measure and never hides one.
# NOT measured: a Check that reads a sensor WITHOUT merging stderr and greps for the assertion
# text on stdout alone. That one is already correct — FAIL never reaches the stream it reads —
# but it is correct by the redirection it omits rather than by the anchor, so a later edit adding
# `2>&1` for convenience turns it blind and this file catches it only from that moment on.
#
# NOT measured either: a grep spelled `rg` or `awk /.../`. `egrep` is read as `grep -E` and `fgrep`
# as `grep -F`, never anchored: the cell rule counted both by substring while the reader saw
# neither, and refused an anchored `egrep` the base accepted (Codex on PR #267, fourth round). A
# grep's words are read the way bash hands them over (r2_word, issue #270), which is as much of a
# shell parser as the rule needs: every generalisation tried on the neighbouring sensors by regex
# fired on legitimate lines first.
#
# DECLARED LIMITS of rule 2's reader (issue #258), both CLOSED: a merged variable assigned again in
# the same cell stays tainted, so a grep of the new value still owes the anchor; and a herestring
# that is not exactly one variable (`<<< "$o$p"`) sends the whole cell back to the cell rule. The
# capture pass honours quotes, nested parens and `\` escapes and nothing else of the shell grammar:
# every shape it does not follow reads as a leak of the stream, and the cell keeps the cell rule. A
# name it never sees written — `${!v}`, a nameref (`declare`, `typeset`, `local`), an `eval` — keeps
# the cell rule too: the three read the stream with no rule at all until the final review of lote 8.
# One grep is anchored by r2_grep_anchored, on both paths, over the WORDS r2_grep_at reads (issue
# #270, lote 9): each word's value with quotes and escapes removed and its glued parts joined, so a
# quoted option is the option it spells (`'-v'`, `"-F"`) and an anchor written with escapes
# (`^\ \ ok…`) anchors. A redirection and its target are no word, and none of grep's argv: a target
# named like an anchor was a pattern to the reader before (`2>'^  ok    x'`, found by its sabotage
# pass). An escaped `\$'` is a literal dollar before a plain quote, and anchors since lote 9: it was
# refused with the ANSI-C quote. Over the words, the argv is read as GNU grep 3.11's getopt_long
# reads it (r2_argv), by a table copied from the binary (R2_LONG and its neighbours): an option
# anywhere before `--`, a long one by any prefix that resolves (`--fixed`, `--inv`, `--reg=`; Codex
# on PR #267, fourth round), an option's argument glued or in the next word; the patterns are the
# arguments of `-e`/`--regexp` or, with none, the first operand, and every other operand is a FILE.
# Only a pattern owes the anchor, and every pattern does. Refused, as unreadable: a letter or a name
# the table lacks, an ambiguous prefix, an argument missing or given to an option that takes none,
# and a `-X` matcher that is not literally one grep knows (grep refuses all four), and an option
# whose name or letters hold an expansion (the reader cannot see it). Four identities disarm the
# caret, refused with it: `F` (`-F`, `--fixed-strings`, `--fixed-regexp`, `-X fgrep`, the fgrep
# command: a literal caret; Codex on PR #267), `v` (every other line counts), `z` (one record, so
# `^` opens only the input and `.` crosses lines) and `f` (patterns from a file). A pattern holding
# an ANSI-C quote `$'…'` never anchors, since its `\n` hands grep a second pattern (the same PR,
# third round), and an operand holding one is refused, pattern or FILE: it is never decoded, and
# `$'-v'` is an option to grep (measured).
# DECLARED, lote 9: a word that opens with an expansion, or holds an unquoted one, a glob, a brace
# expansion or a leading `~`, never anchors (bash may split or rename it); a double-quoted pattern
# anchors on its literal prefix before the first expansion (`"^  ok    $k finding(s)"`, the shape
# two of the kit's checkpoints write), although the expansion could carry a newline or a `\|`.
# Decided, not open (lote 10; Codex on PR #274, round 5): refusing it would redden two closed
# checkpoints of the kit whose expansion is a count, and no text proves an expansion harmless; the
# decided record of TODO.md reopens it when a real Check writes one that could add a pattern. A
# word that opens with an expansion is an operand, although its value could be an option, and that
# fails OPEN: the kit's own control reads a FILE that way (`grep -c '^  ok    x' "$l"`, F1 of
# 2026-08-16). The table is GNU grep 3.11 with no POSIXLY_CORRECT in the environment: with it set,
# the options end at the first operand, and another grep (BSD, busybox, ugrep) reads its argv by
# its own rules. A grep's words are skipped once read, so a FILE or a matcher named `grep` is no
# second grep; a grep that runs inside one of those words is read by nobody, and when it reads the
# merged stream the cell falls back to the cell rule, whose count takes `grep` by substring and
# still owes it the anchor. That count is the closed side: a FILE named `grep` in a cell the reader
# cannot follow is one more grep to anchor.
#
# DECLARED LIMITS of the merge (issue #269, lote 9). r2_merges reads the text raw, so a `&>` or a
# `>&` inside quotes counts as a merge, and so does `>/dev/null 2>&1`, which sends both streams to
# the null device: both CLOSED. A merge through a third descriptor (`3>&1 2>&3`, or `2>&10` after an
# `exec 10>&1`) is not followed, and fails OPEN: `2>&` onto any descriptor but 1 merges nothing
# here (the substring test before it read `2>&10` as a merge by accident). The null device is the
# exact word `/dev/null` before a blank, `;`, `&`, `)`, a backtick or the end of the text; quoted
# (`"/dev/null"`) or as the head of a longer path it is a file, and a merge.
# The stderr redirected onto a path of the stdout (Codex on PR #274) is read for `/dev/stdout`,
# `/dev/fd/1` and descriptor 1 of any entry of /proc (`/proc/<anything with no blank>/fd/1`: self,
# thread-self, `$$`, a pid, a task; round 3), quotes removed, before a blank, `;`, `&`, `)`, `|`, a
# backtick or the end of the text. A pid that is not the stdout's still reads as a merge: CLOSED.
# Not followed, and OPEN: a target known only at run time (`2>$f`, `2>"$log"`), which no reader of
# the text decides; and any other path or spelling that resolves to the stdout (a symlink,
# `/dev/./stdout`, a backslash, `$'…'`). They and the rest of round 3's list are DECIDED, not open
# (lote 10): only the run time decides them, no Check of the 67 checkpoints measured writes one,
# and the decided record of TODO.md reopens them when a real Check does.
# A `2` after a digit (`12>/dev/stdout`) is another descriptor and merges nothing, while `12>&1`
# still reads as a merge (CLOSED). `2>|` and a `|` after the path reach no cell, because a `|`
# splits the row before rule 2 reads it, so their probes call r2_merges in process.
# A process substitution behind `2>`, `2>>`, `2>|` or `2<>` (`2> >(cat)`, blanks before the `>(`
# or none) merges too (Codex on PR #274, round 5; issue #278, lote 10; measured on bash 5.2.21):
# the process writes where the shell's stdout was, the capture included. Every `>(…)` there
# counts, even one that merges nothing (`>(cat >/dev/null)`, `>(cat >&2)`), and so does
# `2>>(cat)`, a syntax error: CLOSED. It is read on the raw text, the `2` after no digit
# (R2_PROCSUB_RE): a quote between the `2` and the `>(` leaves the stderr on another target.
#
# DECLARED LIMITS of the zero pair (issue #272, lote 9). The exemption is admitted positively: the
# grep's count has to be what its pair prints, and every condition r2_greps and r2_counts_zero name
# has to hold, the options by a list of what enters (R2_ZERO_OPTS). And the pair prints nothing else
# (Codex on PR #274, round 2): every command at the top of its command is a counting grep or one
# assignment (a name, `=` and one word), each ending at a `;`, a `&&`, a `||` or the span's end, and
# the expected value holds exactly one zero per counting grep. A grep that fails (`grep -c '['`)
# prints no count, so the pair's output is then a word short of it, and red. Nothing the pair holds
# runs a command either (round 3, r2_quiet): the value of each assignment, and each word and each
# redirection target of each counting grep, is `lit`, or free of `$`, backticks, `<(` and `>(`, or
# one name read whole, or one `$(…)` alone with no `/proc/`, `<(` or `>(` inside — `x=>(echo 0)`, a
# FILE `>(echo 0)` and `x=$(echo 0 >/proc/$$/fd/1)` printed the zero. And the grep counts the
# captured stream (round 4): its input is a herestring, the last redirection of descriptor 0, and
# the FILEs after its pattern (and after `--`) are none or one literal `-` — `grep -c x /dev/null
# <<< "$o"` counted the null device. Refused, CLOSED: a pair whose expected value mixes a count and
# a zero (`echo "$a $b"` → `3 0`: following the `$(…)` up to the `echo` would grow the reader again;
# decision 3 of that mission); a count captured and printed again (`echo "$(grep -c a <<< "$o")"` →
# `0`), which is no grep at the top of the command; every other command at the top — `echo`,
# `printf`, `cd` (it prints the directory CDPATH resolves), a command whose stdout goes to a file
# (`bash t.sh > out 2>&1`: telling that path from a spelling of the stdout is the open reading the
# merge paragraph above declares), a redirection or an assignment before the grep (`>f grep`,
# `LC_ALL=C grep`), a compound command, `exec` —; a command a lone `&` sends to the background (an
# assignment there never reaches the grep after it); and every value r2_quiet does not name,
# harmless or not (`${y:-0}`, `$((1+2))`, `"$(…)"`, text around a `$(…)`); and every other input,
# the stdin included (`/dev/stdin`, `- -`, a herestring on descriptor 3, a redirection after the
# herestring, a grep of a file, a strict cell's grep of nothing). A `||` reaches no cell (rule 1),
# so its probes call rule2 in process; a cell holds no newline, so none is read as an end. Not
# followed, and OPEN, as for every grep this rule reads: a name that renames grep before it (a PATH,
# or a function whose body is a subshell, `grep () (echo 0)`), which no Check of the kit or of the
# two target repos writes. The code spans are read backtick to backtick, as the cells write them; a
# span opened by two backticks reads as two empty ones (one Check cell of the corpus writes one, in
# its prose, around a literal).
#
# DECLARED LIMITS of the pass mark (issue #249, lote 8). Only U+2713 counts, the mark the two
# measured runners print (see PASS_MARK); `✔` (U+2714) and every fail mark do not. A runner that
# printed `✓` at the start of a FAILURE line would fool the rule, and none measured does. The
# runner's summary lines (`Tests  N passed`, ` N passed`) are no anchor by decision 5 of that
# mission: a list of phrases per runner is a list nobody keeps. Between the caret and the mark only
# blanks are read, each with or without a star (` *`), so `'^[[:space:]]*✓ '` or `'^\s*✓ '` is
# refused although it anchors — closed, and the message names the shape that passes. A star with
# no blank before it (`'^*✓ '`) is refused too: in an ERE or a PCRE it may quantify the caret away.
#
# NOT measured either: whether the anchor's assertion text matches an assertion that exists. A
# Check anchored on `^  ok    ` for a sentence no sensor ever prints returns 0 instead of 1 and
# fails honestly — wrong answer, not a silent green — which is the direction that costs nothing.
#
# DECLARED LIMITS of rule 5 (decision 9 of 20261003-lote-3-a-catraca-desce, and the final review
# of that branch for the last two). A Check that asserts the ABSENCE of an ignored path
# (`test -f x; echo $?` -> `1`) is refused all the same: a false positive, with no case in any
# checkpoint today. `git check-ignore` also reads the user's global ignore file
# (~/.config/git/ignore exists on the machine this rule was written on), so the verdict depends on
# the machine — exactly as the verdict of `git add` does, which is the step this rule stands in
# for. A Check that GENERATES an ignored artifact and then tests it (`<cmd> && test -f
# .sdd/cache/x`) is refused too, although it is green on every machine: the rule reads the test,
# not what ran before it. And a path is resolved against the repo's top level, so
# `cd app && test -f x` asks about `x`, not `app/x`. The four fail CLOSED or not at all; none
# certifies an ignored artifact. (`[[ -f x ]]` was the fifth, and it failed OPEN — read since.)
#
# This file MEASURES MARKDOWN, so tests/check-mutation.sh cannot reach it: that catalogue sabotages
# bin/sdd, and no sabotage of the runner would make this sensor die. Its guard is selftest(),
# which drives the real --check and --scan paths and exits 90/91/92 the moment detection stops
# working, plus four floors against vacuity. An adversarial pass degraded every rule on its own
# and demanded a red for each: 44 sabotages over four rounds, and the four survivors of the first
# three rounds all became probes (the widened anchor, the calibration comparison, and the two
# paths from scan_file's counters to scan()'s verdict — the last two meant every cell-rule probe
# was running through --check only). The one survivor left is named at the bottom of the selftest.
#
# Rule 3 (the pipe ban) added eight more in a later round, all dead: each half of the literal pair
# dropped on its own, pipe_rule always returning 0, each of the two call sites deleted, the doc
# floor lowered to zero, and the `ok rule:` line removed. That round also found PROBE_FLOOR sitting
# one below the real probe count — deleting a probe landed exactly on the floor and survived — so
# the floor is tight now and a deleted probe is caught. All eight DELETED something; the four that
# SHORTEN a literal instead (PIPE_MECH "aw", "awk" or "a", PIPE_ESCAPE '\') survived until issue
# #71 gave each literal a hand-written near-miss doc, and now die too.
#
# Rule 2's reader added 19 more (lote 8, 2026-10-15), all dead. Two of them first survived and
# became probes: the single quotes of the capture pass, whose absence let a `$(` inside quotes
# swallow a real merge into a file, and the `NAME="$(…)"` form.
#
# The pass mark added 18 more the same day, all dead. One first survived and became a probe: the
# cell rule's count taking every `'^` without asking the predicate.
#
# The final review of lote 8 reproduced two fail-opens (a name the reader never sees written, and a
# second pattern riding on one grep's anchor) and the fix added 18 more sabotages, all dead. Four
# first survived and became probes: the unquoted `-e` glued to its pattern, the herestring's operand
# read as a pattern and as an option, and the words past the herestring left unread.
# Codex on PR #267 reproduced a third, `-F` (and `-v` with it, declared until then): four more
# sabotages, one per spelling, all dead.
#
# The merge spellings (issue #269, lote 9) added 34 more, all dead: each branch of r2_merges, each
# terminator of the null device, each of its three call sites back to the `2>&1` literal, the
# `ok rule:` line and one probe deleted. Two first survived and became probes: the blank after the
# null device, and an operator at the first character of the text, which bash's offset -1 would
# read as preceded by the text's last character.
#
# The words (issue #270, lote 9) added 130 more, all dead: each branch of r2_dollar, r2_word,
# r2_grep_at, r2_grep_anchored and r2_glued_anchored, the `ok rule:` line, one probe, one line of
# the word table, and wd_tok's comparison and negative control. Two die by the suite's deadline
# (rc 124), not by a probe: with `<` or `>` read as no operator the reader stops advancing. One
# first survived and became a probe: the ANSI-C quote that no longer refused, which only a quoted
# word that is no pattern shows (`$'-v'`). Listing them first found four holes, closed the same way
# (R2_END in no probe, wd_tok without a negative control, a glued `dq` or `raw` pattern, a second
# `--regexp` in its own word), and a probe found one defect of the reader before any sabotage ran:
# an expansion left open inside double quotes ended its word one character in.
#
# The argv (issue #270, lote 9) added 73 more over two rounds, each anchored on code with its count:
# each branch of r2_long, r2_opt, r2_argv and r2_grep_anchored, each of the four disarming
# identities, the skip in r2_greps, the `F` that fgrep and `-X fgrep` imply, twelve entries of the
# table, gt_argv's comparison and negative control, the `ok rule:` line and one probe. In the last
# round 71 of 72 died; the live one is the probe floor lowered on its own, which no floor sees,
# being a minimum (the probe deleted beside it dies, rc 92). Two first survived: an option the
# reader cannot read after an `-e` had already given a pattern, which became a probe, and the reset
# of the ambiguity when the exact name wins, which no order of the table reaches, and was removed:
# the failure it decided is the closed one. Three members of the family were found while planning,
# not by a sabotage: `--fixed-regexp`, a hidden synonym of `-F`; `-z`, under which `.*` crosses
# lines; and `-X fgrep`, refused before by accident, the reader taking its `fgrep` for a second
# grep.
#
# The zero pair (issue #272, lote 9) added 84 more, each anchored on code with its count: the pair
# read for the whole cell, "only zeros" read as "some zero", each condition of the exemption dropped
# (the top, the redirected stdout, `-c`, `lit`, the first word and each way into it, the compound
# words), the list turned into "any option but `v`", every entry of R2_ZERO_OPTS dropped and seven
# admitted, the exemption on one path only (each path), each keyword dropped, read inside a capture,
# mid-word, as a prefix or up to a blank, each branch of r2_pairs and r2_zero_pair, zr_opts's
# comparison and negative control, the message, the four fixtures back to `0`, the `ok rule:` line
# and one probe. 83 died; the live one is the probe floor lowered on its own, a minimum. One first
# survived and changed a fixture: the backtick that opens a span was tested only behind a `;` of
# the prose between two pairs, which opened the command all by itself.
#
# Codex on PR #274 (round 1) reproduced one more merge, the stderr onto a path of the stdout
# (`o=$(sensor 2>/dev/stdout)`), which the cheap filter of r2_merges turned away. The fix added 39
# sabotages: each path, operator and terminator, the quotes, the `2` and the digit before it, the
# filter, mg_merges and its negative control, one probe of each kind. 37 died (one by the
# selftest's rc 91 alone). The two alive cannot die: the floor lowered on its own, a minimum, and
# the negative control's test forced false, which decides something only once mg_merges is broken.
# One first survived and moved a control: `1>/dev/stdout` alone never passed the filter, so `1>`
# read beside `2>` went unseen.
#
# Codex on PR #274 (round 2) reproduced a pair that printed a zero no grep counted: in `grep -c '['
# <<< "$o"; echo 0` → `0` the grep fails and prints nothing, the echo prints the `0`, and --check
# called the row non-blind. The exemption now reads the pair whole (r2_assign_at, r2_ends_clean and
# the zg/zb count of r2_greps), and the reader of compound words (cx) left: every compound command
# opens a command at the top, which is no assignment, so with the new rule deleting it left every
# probe green, and the one world where it still decided, `x=if`, it refused for nothing. A lone `&`
# was thought to refuse already, and did not: the grep before it stayed exempt (measured on
# a25cba6). 60 sabotages, each anchored on code with its count: 56 died (zk and zp left unreset by
# an unbound variable, their initialised variants by a probe). Alive: the floor lowered on its own,
# a minimum; the negative control's test forced false and zr_rule2's strict guard, which decide
# something only once the helper is broken; and the inline grep test put back, the same three lines
# r2_grep_word holds. Seven first survived. Six became probes: the assignment ending at a lone `&`,
# the anchored `-m 0` grep, the anchored count counted twice, the q of a file grep, the stale zp,
# and the grep word read unbounded, which had no probe at a25cba6 either. The stale zk changed a
# fixture: the grep inside the capture now ends at a `;`, as the closing paren had hidden it. On the
# targets 105 → 106: the R1 of breadcrumb-numero-cotacao (sales_quote) reads two counting greps
# against one `0`.
#
# Codex on PR #274 (round 3) reproduced two more. A stderr sent to `/proc/thread-self/fd/1` merges
# like `/proc/self/fd/1`, and the regex knew only the second: now descriptor 1 of any /proc entry is
# a merge, the closed side. And `x=>(echo 0)` was a pure assignment by its form (round 2) while its
# process substitution printed the zero; so did `x=$(echo 0 >/proc/$$/fd/1)`, and a FILE `>(echo 0)`
# of the counting grep itself. r2_quiet now names, positively, the words that run nothing, and both
# the value of an assignment and every word and target of a counting grep have to be one. On the 36
# targets the --check output stayed byte for byte the same (106). 34 sabotages, each anchored on
# code with its count: 31 died. Alive: the floor lowered on its own; the negative control's test of
# zr_quiet forced false; and `+` read as `*` in the /proc path, which adds only `/proc//fd/1`, a
# path that names no file. One first survived and became a word of zr_quiet: the shape test of (c),
# which alone tells `a$(echo 0))` from a capture.
#
# Codex on PR #274 (round 4) reproduced a grep that counts something else: `grep -c 'case' /dev/null
# <<< "$o"` reads the FILE and prints `0` whatever the capture holds, and the exemption took it for
# the capture's count. The counting grep now reads its herestring, the last redirection of
# descriptor 0, with no FILE but one `-` (R2_IN in r2_grep_at, R2_STDIN in r2_argv); `-r`, `-R`,
# `--include` and `-f`/`--file` were already off R2_ZERO_OPTS. Two fixtures moved to a herestring
# (the span that opens with the grep, and the exempt count of another variable). On the 36 targets
# the refusals stayed 106; R2 of 20260916-quatro-silencios-da-tela (sales_quote), refused already,
# went from 3 of 9 to 1 of 9: its two zero counts read source files. 18 sabotages, each anchored on
# code with its count (one puts the old span fixture back): 17 died; alive, the floor lowered on its
# own, a minimum. The round 2 sabotages the moved fixtures used to kill (the pair index, q) still
# die.
#
# Codex on PR #274 (round 5) reproduced one more merge, the stderr into a process substitution
# (`o=$(sensor 2> >(cat))`, issue #278), which the cheap filter let in and no test read. The fix
# (lote 10) added 16 sabotages, each anchored on code with its count: 13 died. Alive: the two floors
# lowered on their own, minimums; and the group's guard read as `-ge`, which decides something
# only once the rule is broken (measured: with the test deleted the `ok rule:` line prints under
# `-ge` and not under `-eq`, rc 90 both ways). The raw text became a control before any sabotage
# ran: `2>"" >(cat)` tells it from the quote-stripped one. On the 37 targets the --check output
# stayed byte for byte the same (106).
#
# Exit codes, one per cause, FIRST failure wins:
#    0  clean                        1  a checkpoint has violations
#   89  no temp dir (probes never ran)      90/91/92  a selftest probe failed
#   93  a floor was breached (the scan was vacuous, or --red/--green had no selected rows)
#   94  a checkpoint named on the command line is missing or unreadable
#   95  --red/--green: the checkpoint is not inside a git work tree, so there is no root to run from
#   96  unknown option (for --red, also an argument after the checkpoint that is no mode, and an
#       --only whose list is missing, empty, or holds an empty id, a space or a line break)

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"
# The Checks of a kit mission run side by side, as many as tests/pool.sh gives (red_beside, below).
. "$(dirname "${BASH_SOURCE[0]}")/pool.sh" || exit 1

SELF_PATH="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# The anchor, written ONCE and read by three things: the cell rule, the two doc assertions, and
# the probes. Written twice it would be the enum-in-three-places failure the house rule forbids —
# widen the cell rule to accept three spaces and the doc assertion would go on certifying four.
OK_ANCHOR='^  ok    '
# The pass mark of a test runner (issue #249): U+2713 and a blank, bytes e2 9c 93 20. It is the
# mark both runners measured in the target repos print before a case that passed — vitest 3.2.7
# (` ✓ ` passed, ` × ` failed, on stdout) and the Playwright list reporter (`  ✓   1 [chromium] › …`
# and `  ✘   8 …`, in lighthouse_project/.sdd/logs/). Read by r2_anchored alone, after `^` and
# blanks. The blank is part of it: a quantifier on the mark (`'^ ✓* x'`) matches every line that
# opens with a blank, `  FAIL  ` included.
PASS_MARK='✓ '

# Floors against vacuity. The first two catch a glob that stops matching or a parser that stops
# recognising rows; the third is the one that matters most, because rule 2 only APPLIES to a cell
# that merges stderr and greps. Break its precondition and the file reports "clean" over a rule it
# never ran once. They are minimums, not the real counts: missions add checkpoints, and a floor
# that had to be bumped every mission would be bumped without being read.
FILE_FLOOR=5
ROW_FLOOR=20
RULED_FLOOR=4

pass() { printf '  ok    %s\n' "$1"; }
# The FAIL text is deliberately NOT the pass text: this whole file exists because a sensor whose
# two verdicts share a sentence cannot be read by a grep.
fail() { printf '  FAIL  %s\n' "$1" >&2; }

# count_occ <needle> <haystack> — how many times needle occurs. Pure parameter expansion: no
# subprocess per cell, and no pipeline that could invert under pipefail.
count_occ() {
  local needle="$1" hay="$2" n=0
  [ -n "$needle" ] || { printf '0\n'; return 0; }
  while [ "${hay#*"$needle"}" != "$hay" ]; do
    n=$((n + 1)); hay="${hay#*"$needle"}"
  done
  printf '%d\n' "$n"
}

# ── rule 2's reader: which greps read the merged output (issue #258) ───────────────────────────
#
# A merge in the cell (any spelling, r2_merges) used to put EVERY grep of it under the anchor, the
# one that reads a file the sensor never wrote to included. The reader below asks the narrower
# question the rule is about: which grep reads the variable the merged output went into? A NAMED
# capture `NAME=$(…)` (or `NAME="$(…)"`) whose text merges and carries no `grep` taints NAME; a
# grep whose herestring is exactly `$NAME` or `${NAME}` (quoted or not) of a tainted name owes the
# anchor, and no other does.
#
# It is no shell parser, so it falls back to the cell rule — every grep anchored, which is closed —
# whenever it cannot follow the stream: a merge left outside the clean captures (a file, a `<(…)`,
# an anonymous `$(…)`, a capture that also greps), a tainted name read anywhere but a grep
# herestring, or a quote or a capture that never closes. Each fallback has a probe in the selftest.
# Results are published in R2_* and never through a command substitution (see the counters below).
# Byte-wise on purpose (`LC_ALL=C`): every character it acts on is ASCII, and indexing a UTF-8
# string costs a walk from its start.
R2_STRICT=0; R2_G=0; R2_A=0; R2_AA=0; R2_HSREFS=0; R2_END=-1; R2_HS=''; R2_RDOUT=0
R2_TAINTED=(); R2_WV=(); R2_WP=(); R2_WK=()
R2_W_V=''; R2_W_K=lit; R2_W_E=0; R2_X=0
# What stands for an expansion inside a word's value: U+0001, which no checkpoint cell writes.
R2_MARK=$'\001'
# Regexes live in variables: written inline, `[[ =~ ]]` would hand regcomp a backslash per quoted
# character, and inside a bracket expression that backslash is one more literal.
R2_VAR_RE='^[$]([A-Za-z_][A-Za-z0-9_]*)$'
R2_BRACED_RE='^[$][{]([A-Za-z_][A-Za-z0-9_]*)[}]$'
R2_NAME_RE='(^|[[:space:];&|(`!{])([A-Za-z_][A-Za-z0-9_]*)$'
R2_INDIRECT_RE='(^|[^A-Za-z0-9_])(eval|declare|typeset|local)([[:space:]]|$)'
R2_FD_ONE_RE='^0*1([^0-9]|$)'
R2_NULL_RE='^/dev/null([[:space:];&)`]|$)'
# The stderr onto a path of the stdout, read on the text with its quotes removed (PR #274).
R2_STDOUT_RE='[^0-9]2(>>|>[|]|<>|>)[[:blank:]]*(/dev/stdout|/dev/fd/1|/proc/[^[:space:]]+/fd/1)([[:space:];&)|`]|$)'
# The stderr into a process substitution, read on the raw text (issue #278).
R2_PROCSUB_RE='[^0-9]2(>>|>[|]|<>|>)[[:blank:]]*>[(]'
# A redirection operator with the descriptor before it, if any (`&>` takes none). POSIX matching is
# leftmost-longest, so `<<<` wins over `<`. A here-document's `<<` reads as two `<`, and `&>>` as `&>`
# and `>`: the same words, the same stdout.
R2_REDIR_RE='^([0-9]*)(<<<|<>|<&|<|>>|>&|>[|]|>)'

# r2_merges <text> — rc 0 when the text sends stderr where the stdout goes, in any spelling bash
# takes (issue #269: twelve besides `2>&1`, measured on bash 5.2.21). Called, never read through
# `$(…)`. The text is read raw, quotes not honoured, like the literal it replaced: a `&>` inside
# quotes counts, which is the closed side.
#   - `2>&` or `2<&` onto a descriptor merges when the descriptor is 1 (`1`, `01`, `1-`), and so
#     does a target that is no descriptor at all (`"1"`, `$one`): known only at run time;
#   - `&>` and `&>>` send both streams to their file, whatever its name (`&>1` writes a file `1`);
#     `>&` and `1>&` do the same when the target is no descriptor (`>&f`, never `>&2` or `>&-`);
#   - those four except into the null device, spelt exactly `/dev/null`: no grep reads it;
#   - `2>`, `2>>`, `2>|` or `2<>` onto a path of the stdout (`/dev/stdout`, `/dev/fd/1`, or
#     `/proc/<anything with no blank>/fd/1`), the `2` after no digit, quotes removed (R2_STDOUT_RE);
#   - the same four into a process substitution (`2> >(cat)`, blanks optional), the `2` after no
#     digit, on the raw text (R2_PROCSUB_RE, issue #278): every `>(…)` counts, the closed side.
# The leading blank makes the character before the operator safe to read at index 0. The case below
# is the cheap filter: it names an operator of every form, or the form escapes it (PR #274).
r2_merges() {
  local LC_ALL=C
  local t=" $1" n i j op w
  n="${#t}"
  case "$t" in *'>&'* | *'<&'* | *'&>'* | *'2>'* | *'2<>'*) ;; *) return 1 ;; esac
  [[ "${t//[\"\']/}" =~ $R2_STDOUT_RE ]] && return 0
  [[ "$t" =~ $R2_PROCSUB_RE ]] && return 0
  for ((i = 1; i + 1 < n; i++)); do
    op="${t:i:2}"
    case "$op" in '>&' | '<&' | '&>') ;; *) continue ;; esac
    j=$((i + 2))
    [ "$op" = '&>' ] && [ "${t:j:1}" = '>' ] && j=$((j + 1))
    while [[ "${t:j:1}" == [[:blank:]] ]]; do j=$((j + 1)); done
    w="${t:j}"
    if [ "$op" = '&>' ]; then
      [[ "$w" =~ $R2_NULL_RE ]] || return 0
    elif [[ "${w:0:1}" == [0-9-] ]]; then
      [ "${t:i-1:1}" = 2 ] && [[ "$w" =~ $R2_FD_ONE_RE ]] && return 0
    elif [ "${t:i-1:1}" = 2 ]; then
      return 0
    elif [ "$op" = '>&' ]; then
      [[ "$w" =~ $R2_NULL_RE ]] || return 0
    fi
  done
  return 1
}

# r2_close <text> <i> — the index of the `)` closing the `$(` whose `(` sits at i-1, with quotes
# and nested parens honoured; -1 when it never closes. Published in R2_END.
r2_close() {
  local LC_ALL=C
  local t="$1" i="$2" n="${#1}" c sq=0 st=P
  R2_END=-1
  while [ "$i" -lt "$n" ]; do
    c="${t:i:1}"
    if [ "$sq" -eq 1 ]; then
      [ "$c" = "'" ] && sq=0
      i=$((i + 1)); continue
    fi
    if [ "${st: -1}" = D ]; then
      case "$c" in
        '\') i=$((i + 2)); continue ;;
        '"') st="${st%?}" ;;
        '$') if [ "${t:i+1:1}" = '(' ]; then st="${st}P"; i=$((i + 2)); continue; fi ;;
      esac
      i=$((i + 1)); continue
    fi
    case "$c" in
      '\') i=$((i + 2)); continue ;;
      "'") sq=1 ;;
      '"') st="${st}D" ;;
      '(') st="${st}P" ;;
      ')') st="${st%?}"; if [ -z "$st" ]; then R2_END="$i"; return 0; fi ;;
    esac
    i=$((i + 1))
  done
  return 0
}

# r2_dollar <text> <i> — the `$` at i outside single quotes: R2_X is the index past the expansion it
# opens (`$(…)`, `${…}`, `$name`, `$1`, `$?`…), i+1 when it opens none (a literal dollar), and -1
# when the expansion never closes. `$'…'` and `$"…"` are the caller's: only an unquoted one is a quote.
r2_dollar() {
  local LC_ALL=C
  local t="$1" i="$2" n="${#1}" j depth=1 r
  case "${t:i+1:1}" in
    '(') r2_close "$t" $((i + 2)); R2_X=-1; [ "$R2_END" -lt 0 ] || R2_X=$((R2_END + 1)) ;;
    '{') j=$((i + 2))
         while [ "$j" -lt "$n" ]; do
           case "${t:j:1}" in
             '{') depth=$((depth + 1)) ;;
             '}') depth=$((depth - 1)); [ "$depth" -eq 0 ] && break ;;
           esac
           j=$((j + 1))
         done
         R2_X=-1; [ "$j" -ge "$n" ] || R2_X=$((j + 1)) ;;
    [A-Za-z_]) r="${t:i+1}"; r="${r%%[!A-Za-z0-9_]*}"; R2_X=$((i + 1 + ${#r})) ;;
    [0-9@*#?\$!-]) R2_X=$((i + 2)) ;;
    *) R2_X=$((i + 1)) ;;
  esac
}

# r2_word <text> <i> — the shell word that starts at i, read as bash hands it to the command: its
# value (R2_W_V: quotes and escapes removed, R2_MARK for each expansion), its class (R2_W_K) and the
# index past it (R2_W_E). It ends at an unquoted blank, `;`, `&`, `|`, newline, backtick or `)`, or
# at the `<` or `>` of a redirection. The classes, strongest first:
#   ansi  an ANSI-C quote `$'…'`, whose `\n` hands grep a second pattern (Codex on PR #267);
#   raw   an unquoted expansion (`$x`, `${x}`, `$(…)`), a glob (`*`, `?`, `[`), a brace expansion
#         (a `{` with `,` or `..` before its `}`), a leading `~`, a process substitution `<(…)`,
#         a bare `(…)`, or a quote or expansion that never closes: bash may split or rename it;
#   dq    an expansion inside double quotes (`"$x"`, `"${x}"`, `"$(…)"`, a backtick): one word,
#         whose value is known up to it;
#   lit   only literal parts: unquoted text with `\x` read as `x`, `'…'` verbatim, and the text of
#         `"…"` with `\$`, `` \` ``, `\"` and `\\` read as the character they escape.
r2_word() {
  local LC_ALL=C
  local t="$1" i="$2" s="$2" n="${#1}" c d v='' k=lit
  while [ "$i" -lt "$n" ]; do
    c="${t:i:1}"
    case "$c" in
      ' '|$'\t'|';'|'&'|'|'|$'\n'|'`'|')') break ;;
      '<'|'>')
        [ "${t:i+1:1}" = '(' ] || break
        r2_close "$t" $((i + 2)); v+="$R2_MARK"; [ "$k" = ansi ] || k=raw
        if [ "$R2_END" -lt 0 ]; then i="$n"; break; fi
        i=$((R2_END + 1)) ;;
      '\')
        d="${t:i+1:1}"; v+="${d:-\\}"; i=$((i + 2)) ;;
      "'")
        d="${t:i+1}"
        case "$d" in
          *"'"*) d="${d%%"'"*}"; v+="$d"; i=$((i + ${#d} + 2)) ;;
          *) v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; i="$n"; break ;;
        esac ;;
      '"')
        i=$((i + 1))
        while :; do
          if [ "$i" -ge "$n" ]; then v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; break 2; fi
          c="${t:i:1}"
          case "$c" in
            '"') i=$((i + 1)); break ;;
            '\') d="${t:i+1:1}"
                 case "$d" in
                   '$'|'`'|'"'|'\') v+="$d"; i=$((i + 2)) ;;
                   *) v+='\'; i=$((i + 1)) ;;
                 esac ;;
            '`') d="${t:i+1}"
                 case "$d" in
                   *'`'*) d="${d%%'`'*}"; v+="$R2_MARK"; [ "$k" = lit ] && k=dq; i=$((i + ${#d} + 2)) ;;
                   *) v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; break 2 ;;
                 esac ;;
            '$') r2_dollar "$t" "$i"
                 if [ "$R2_X" -lt 0 ]; then v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; i="$n"; break 2; fi
                 if [ "$R2_X" -eq $((i + 1)) ]; then v+='$'; else v+="$R2_MARK"; [ "$k" = lit ] && k=dq; fi
                 i="$R2_X" ;;
            *) v+="$c"; i=$((i + 1)) ;;
          esac
        done ;;
      '$')
        case "${t:i+1:1}" in
          "'") v+="$R2_MARK"; k=ansi; i=$((i + 2))
               while [ "$i" -lt "$n" ]; do
                 case "${t:i:1}" in '\') i=$((i + 2)) ;; "'") break ;; *) i=$((i + 1)) ;; esac
               done
               i=$((i + 1)) ;;
          '"') i=$((i + 1)) ;;
          *) r2_dollar "$t" "$i"
             if [ "$R2_X" -lt 0 ]; then v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; i="$n"; break; fi
             if [ "$R2_X" -eq $((i + 1)) ]; then v+='$'; else v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; fi
             i="$R2_X" ;;
        esac ;;
      '*'|'?'|'[')
        v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; i=$((i + 1)) ;;
      '{')
        d="${t:i+1}"; d="${d%%[[:blank:];&|)\`<>]*}"
        case "$d" in
          *'}'*) d="${d%%'}'*}" ;;
          *) d='' ;;
        esac
        case "$d" in
          *,*|*..*) v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; i=$((i + ${#d} + 2)) ;;
          *) v+='{'; i=$((i + 1)) ;;
        esac ;;
      '~')
        if [ "$i" -eq "$s" ]; then v+="$R2_MARK"; [ "$k" = ansi ] || k=raw; else v+='~'; fi
        i=$((i + 1)) ;;
      '(')
        r2_close "$t" $((i + 1)); v+="$R2_MARK"; [ "$k" = ansi ] || k=raw
        if [ "$R2_END" -lt 0 ]; then i="$n"; break; fi
        i=$((R2_END + 1)) ;;
      *) v+="$c"; i=$((i + 1)) ;;
    esac
  done
  R2_W_V="$v"; R2_W_K="$k"; R2_W_E="$i"
}

# r2_quiet <word> <class> — the shell word, as written, runs no command when bash expands it (PR
# #274, round 3), so nothing it holds prints to the stdout the pair is read from. Written by what
# enters: its class is `lit` (r2_word: literal parts only, a `$` inside single quotes too), or its
# text (a) holds no `$`, backtick, `<(` or `>(`; (b) is one name read whole, `$name` or `"$name"`;
# or (c) is one `$(…)` and nothing around it, whose text holds no `/proc/` (`>/proc/$$/fd/1` in a
# capture writes to the shell outside it), `<(` or `>(`, and is no arithmetic `$((…))`. The rest is
# the closed side: `${…}`, a second substitution or text around one, `"$(…)"`, a process
# substitution anywhere. r2_close publishes R2_END on the way: a caller reads its own after.
R2_QUIET_NAME_RE='^([$][A-Za-z_][A-Za-z0-9_]*|"[$][A-Za-z_][A-Za-z0-9_]*")$'
r2_quiet() {
  local w="$1"
  [ "$2" != lit ] || return 0
  case "$w" in *'$'* | *'`'* | *'<('* | *'>('*) ;; *) return 0 ;; esac
  [[ "$w" =~ $R2_QUIET_NAME_RE ]] && return 0
  case "$w" in '$(('*) return 1 ;; '$('*')') ;; *) return 1 ;; esac
  case "$w" in *'/proc/'* | *'<('* | *'>('*) return 1 ;; esac
  r2_close "$w" 2
  [ "$R2_END" -eq $((${#w} - 1)) ]
}

# r2_grep_at <text> <i> — the grep command whose words start at i, read the way bash hands them
# over: where it ends (R2_END: the first `;`, `&`, `|`, newline or backtick outside a word, or the
# `)` closing the paren it sits in), its words in order — each one's value (R2_WV), the literal
# prefix of that value before its first expansion (R2_WP) and its class (R2_WK, see r2_word) —, its
# herestring (R2_HS: the variable name when the operand is exactly one variable, `?` when it is
# anything else, empty when there is none), and whether a redirection sends grep's STDOUT elsewhere
# (R2_RDOUT: `>`, `>>`, `>|`, `>&`, `&>`, or any operator on descriptor 1). A redirection — its
# descriptor, its operator and its target, glued or in the next word — is no word: grep never sees
# it. R2_QUIET is 1 when every word and every target runs nothing (r2_quiet), and R2_IN is the last
# redirection of descriptor 0 (given, or implied by an operator that opens with `<`): `hs` for a
# herestring, `x` for any other. Called, never read through `$(…)`, like every reader here.
r2_grep_at() {
  local LC_ALL=C
  local t="$1" i="$2" n="${#1}" c fd op w d end="${#1}"
  R2_WV=(); R2_WP=(); R2_WK=(); R2_HS=''; R2_RDOUT=0; R2_QUIET=1; R2_IN=''
  while [ "$i" -lt "$n" ]; do
    c="${t:i:1}"
    case "$c" in
      ' '|$'\t') i=$((i + 1)); continue ;;
      ';'|'|'|$'\n'|'`'|')') end="$i"; break ;;
      '&') if [ "${t:i+1:1}" != '>' ]; then end="$i"; break; fi ;;
    esac
    fd=''; op=''
    if [ "${t:i:2}" = '&>' ]; then
      op='&>'
    elif [[ "${t:i}" =~ $R2_REDIR_RE ]]; then
      fd="${BASH_REMATCH[1]}"; op="${BASH_REMATCH[2]}"
      case "$fd$op" in '<'|'>') [ "${t:i+1:1}" = '(' ] && op='' ;; esac
    fi
    if [ -z "$op" ]; then
      r2_word "$t" "$i"
      r2_quiet "${t:i:R2_W_E-i}" "$R2_W_K" || R2_QUIET=0
      R2_WV+=("$R2_W_V"); R2_WP+=("${R2_W_V%%"$R2_MARK"*}"); R2_WK+=("$R2_W_K")
      i="$R2_W_E"; continue
    fi
    i=$((i + ${#fd} + ${#op}))
    while [[ "${t:i:1}" == [[:blank:]] ]]; do i=$((i + 1)); done
    r2_word "$t" "$i"
    r2_quiet "${t:i:R2_W_E-i}" "$R2_W_K" || R2_QUIET=0
    if [ "$op" = '<<<' ]; then
      w="${t:i:R2_W_E-i}"
      case "$w" in \"*\") w="${w#\"}"; w="${w%\"}" ;; esac
      if [[ "$w" =~ $R2_VAR_RE ]] || [[ "$w" =~ $R2_BRACED_RE ]]; then
        R2_HS="${BASH_REMATCH[1]}"
      else
        R2_HS='?'
      fi
    fi
    d="$fd"
    [ -n "$d" ] || case "$op" in '<'*) d=0 ;; esac
    if [[ "$d" =~ ^0+$ ]]; then
      if [ "$op" = '<<<' ]; then R2_IN=hs; else R2_IN=x; fi
    fi
    if [ -n "$fd" ]; then
      [[ "$fd" =~ ^0*1$ ]] && R2_RDOUT=1
    else
      case "$op" in '>'|'>>'|'>|'|'>&'|'&>') R2_RDOUT=1 ;; esac
    fi
    i="$R2_W_E"
  done
  R2_END="$end"
  return 0
}

# r2_refs <name> <text> — how many times `$name` or `${name…` occurs, the next character not one
# that would lengthen the name.
r2_refs() {
  local LC_ALL=C
  local name="$1" rest needle k=0
  for needle in "\$$name" "\${$name"; do
    rest="$2"
    while [ "${rest#*"$needle"}" != "$rest" ]; do
      rest="${rest#*"$needle"}"
      case "${rest:0:1}" in [A-Za-z0-9_]) ;; *) k=$((k + 1)) ;; esac
    done
  done
  R2_REFS="$k"
}
R2_REFS=0

# r2_bounded <text> <i> [len] — the `grep` at i (len characters, 4 unless `egrep`/`fgrep`) is a
# command word: what precedes it starts a command (or nothing does), and a blank or the end follows it.
r2_bounded() {
  local LC_ALL=C
  local p=' ' f="${1:$2+${3:-4}:1}"
  [ "$2" -gt 0 ] && p="${1:$2-1:1}"
  case "$f" in ''|' '|$'\t') ;; *) return 1 ;; esac
  case "$p" in ' '|$'\t'|$'\n'|';'|'&'|'|'|'('|'`'|'!'|'{') return 0 ;; esac
  return 1
}

# r2_anchored <literal> — the pattern opens with the ok prefix, or with `^`, blanks and the pass
# mark (issue #249). A blank may carry a star (` *`, the shape the FAIL message names); a star with
# no blank before it is no blank. Prefix tests on bytes, so it answers the same under `LC_ALL=C`
# and a UTF-8 locale: the mark is the same four bytes in both.
r2_anchored() {
  local rest
  case "$1" in "$OK_ANCHOR"*) return 0 ;; '^'*) ;; *) return 1 ;; esac
  rest="${1#^}"
  while :; do
    case "$rest" in ' *'*) rest="${rest#' *'}" ;; ' '*) rest="${rest# }" ;; *) break ;; esac
  done
  case "$rest" in "$PASS_MARK"*) return 0 ;; esac
  return 1
}

# ── the argv of GNU grep 3.11, ONE definition (issue #270, lote 9) ─────────────────────────────
# Copied from `/usr/bin/grep --help` and from getopt_long's own messages, GNU grep 3.11, measured
# on 2026-10-16: each letter alone as the last word (`option requires an argument`, `invalid
# option`), each long name alone and with `=v` (`requires an argument`, `doesn't allow an
# argument`), the 50 names the ambiguity messages of `--a` … `--z` list, and every prefix of every
# name run through the binary and compared with r2_long. Read by r2_argv, r2_long and r2_opt only.
#   R2_SHORT_ARG   the letters that take an argument: the rest of the word, or the next word;
#   R2_SHORT_NONE  the letters that take none; a digit is a context length (`-5`, `--context=5`);
#   R2_LONG        name:argument:identity. The argument is r (required: after `=`, or the next word
#                  whatever it is), o (optional: after `=` only, so `--color never` makes `never` an
#                  operand) or n (none: `=` refused). The identity is what getopt_long compares when
#                  a prefix names several options: the short letter when there is one, the name
#                  otherwise. `fixed-regexp` is a hidden synonym of `-F`, so `--fixed` resolves, and
#                  so does `--col` (color, colour);
#   R2_MATCHERS    the names `-X` takes, exactly; `-X fgrep` is `-F`.
# A letter or a name absent from it is refused: the closed side.
R2_SHORT_ARG='ABCdDefmX'
R2_SHORT_NONE='abcEFGhHiIlLnoPqrRsTuUvVwxyzZ0123456789'
R2_LONG=(
  after-context:r:A before-context:r:B binary-files:r:binary-files context:r:C devices:r:D
  directories:r:d exclude:r:exclude exclude-dir:r:exclude-dir exclude-from:r:exclude-from file:r:f
  group-separator:r:group-separator include:r:include label:r:label max-count:r:m regexp:r:e
  color:o:color colour:o:color
  basic-regexp:n:G binary:n:U byte-offset:n:b count:n:c dereference-recursive:n:R
  extended-regexp:n:E files-with-matches:n:l files-without-match:n:L fixed-regexp:n:F
  fixed-strings:n:F help:n:help ignore-case:n:i initial-tab:n:T invert-match:n:v
  line-buffered:n:line-buffered line-number:n:n line-regexp:n:x no-filename:n:h
  no-group-separator:n:no-group-separator no-ignore-case:n:no-ignore-case no-messages:n:s
  null:n:Z null-data:n:z only-matching:n:o perl-regexp:n:P quiet:n:q recursive:n:r silent:n:q
  text:n:a unix-byte-offsets:n:u version:n:V with-filename:n:H word-regexp:n:w
)
R2_MATCHERS=(grep egrep fgrep awk gawk posixawk perl)
R2_OPTS=' '; R2_PV=(); R2_PK=(); R2_PLIT=0; R2_LT=''; R2_LI=''

# r2_long <name> — the long option a name spells, as getopt_long resolves it: the exact name, or
# else a prefix whose candidates all share one identity (and one argument). R2_LT is its argument
# and R2_LI its identity; rc 1 when the name is unknown or the prefix ambiguous, which grep refuses.
r2_long() {
  local e nm hit='' amb=0
  for e in "${R2_LONG[@]}"; do
    nm="${e%%:*}"
    [ "${nm#"$1"}" != "$nm" ] || continue
    if [ "$nm" = "$1" ]; then hit="${e#*:}"; break; fi
    if [ -z "$hit" ]; then hit="${e#*:}"; elif [ "$hit" != "${e#*:}" ]; then amb=1; fi
  done
  [ -n "$hit" ] && [ "$amb" -eq 0 ] || return 1
  R2_LT="${hit%%:*}"; R2_LI="${hit#*:}"
}

# r2_opt <identity> <argument> <its class> — an option read with its argument: R2_OPTS gains the
# identity, an `e` adds its pattern, and an `X` takes only a name of R2_MATCHERS (rc 1 otherwise; a
# value that is not `lit` holds R2_MARK, and names none); `-X fgrep` adds `F` too.
r2_opt() {
  local m
  R2_OPTS+="$1 "
  case "$1" in
    e) R2_PV+=("$2"); R2_PK+=("$3") ;;
    X) for m in "${R2_MATCHERS[@]}"; do
         [ "$m" = "$2" ] || continue
         [ "$m" != fgrep ] || R2_OPTS+='F '
         return 0
       done
       return 1 ;;
  esac
  return 0
}

# r2_argv [identity] — grep's argv, read from the words r2_grep_at published the way getopt_long
# reads it: options anywhere before `--` (GNU grep permutes), a cluster letter by letter, a long
# option by its name or by any prefix r2_long resolves; `--` ends the options and a lone `-` is an
# operand. The identity given is the option the command name implies (`F` for fgrep). R2_OPTS gets
# the identity of every option read, each followed by a blank; R2_PV and R2_PK the value and class
# of every pattern: each argument of `-e`/`--regexp`, or, with none, the first operand (past an
# `-f` that one is a FILE to grep, and the `-f` disarms the grep whatever it is). Every other
# operand is a FILE. A word whose value opens with R2_MARK (an expansion) is an operand, a declared
# limit: its value could be an option. An ANSI-C word is never decoded, so an operand holding one
# is refused, pattern or FILE (`$'-v'` is an option to grep, measured); as an option's argument it
# is that argument. R2_PLIT is 1 when there is a pattern and every one is `lit`; R2_STDIN is 1 when
# the FILEs left are none or one literal `-`, so grep reads its standard input. rc 1 when the argv
# cannot be read.
r2_argv() {
  local LC_ALL=C
  local n="${#R2_WV[@]}" k=0 dd=0 j v w c
  local -a ov=() ow=()
  R2_OPTS=' '; R2_PV=(); R2_PK=(); R2_PLIT=0; R2_STDIN=0
  [ -z "${1-}" ] || R2_OPTS+="$1 "
  while [ "$k" -lt "$n" ]; do
    v="${R2_WV[k]}"; w="${R2_WK[k]}"; k=$((k + 1))
    if [ "$dd" -eq 0 ]; then
      case "$v" in
        --) dd=1; continue ;;
        --*)
          c="${v#--}"; c="${c%%=*}"
          r2_long "$c" || return 1
          if [ "${v#*=}" != "$v" ]; then
            [ "$R2_LT" != n ] || return 1
            r2_opt "$R2_LI" "${v#*=}" "$w" || return 1
          elif [ "$R2_LT" = r ]; then
            [ "$k" -lt "$n" ] || return 1
            r2_opt "$R2_LI" "${R2_WV[k]}" "${R2_WK[k]}" || return 1
            k=$((k + 1))
          else
            R2_OPTS+="$R2_LI "
          fi
          continue ;;
        -?*)
          for ((j = 1; j < ${#v}; j++)); do
            c="${v:j:1}"
            case "$R2_SHORT_ARG" in
              *"$c"*)
                if [ $((j + 1)) -lt "${#v}" ]; then
                  r2_opt "$c" "${v:j+1}" "$w" || return 1
                else
                  [ "$k" -lt "$n" ] || return 1
                  r2_opt "$c" "${R2_WV[k]}" "${R2_WK[k]}" || return 1
                  k=$((k + 1))
                fi
                continue 2 ;;
            esac
            case "$R2_SHORT_NONE" in *"$c"*) R2_OPTS+="$c " ;; *) return 1 ;; esac
          done
          continue ;;
      esac
    fi
    [ "$w" != ansi ] || return 1
    ov+=("$v"); ow+=("$w")
  done
  if [ "${#R2_PV[@]}" -eq 0 ] && [ "${#ov[@]}" -gt 0 ]; then
    R2_PV=("${ov[0]}"); R2_PK=("${ow[0]}"); ov=("${ov[@]:1}"); ow=("${ow[@]:1}")
  fi
  # The FILEs left are what grep reads: none, or one `-`, is its standard input. A value that is
  # exactly `-` holds no expansion, and an ANSI-C operand was refused above, so it is literal.
  case "${#ov[@]}" in
    0) R2_STDIN=1 ;;
    1) [ "${ov[0]}" != - ] || R2_STDIN=1 ;;
  esac
  [ "${#R2_PV[@]}" -gt 0 ] || return 0
  for w in "${R2_PK[@]}"; do [ "$w" = lit ] || return 0; done
  R2_PLIT=1
}

# r2_grep_anchored [identity] — the grep r2_grep_at just read is anchored: its argv reads
# (r2_argv, given the option its command name implies; R2_OPTS ends in `?` when it does not), no
# option disarms the caret, and it has a pattern and every pattern anchors. Disarm, by identity:
# `F` (`-F`, `--fixed-strings`, the hidden `--fixed-regexp`, `-X fgrep`, fgrep: the caret is a
# literal; Codex on PR #267), `v` (every other line counts), `z` (the input is one record, so `^`
# opens only it and `.` crosses lines) and `f` (patterns from a file). A pattern anchors when it is
# `lit` or `dq` and its value anchors: in a `dq` value R2_MARK stands where the literal prefix ends,
# and every anchor is a literal prefix, so the value anchors exactly when the prefix before the
# first expansion does (a declared limit: the expansion could carry a newline or a `\|`). An `ansi`
# or `raw` pattern never anchors (`$'…\n…'` hands grep two patterns; Codex on PR #267, third
# round). One definition for both paths: the final review of lote 8 measured a second pattern
# riding on the first one's anchor in each.
r2_grep_anchored() {
  local LC_ALL=C
  local k
  r2_argv "${1-}" || { R2_OPTS+='? '; return 1; }
  case "$R2_OPTS" in *' F '* | *' v '* | *' z '* | *' f '*) return 1 ;; esac
  [ "${#R2_PV[@]}" -gt 0 ] || return 1
  for k in "${!R2_PV[@]}"; do
    case "${R2_PK[k]}" in
      lit | dq) r2_anchored "${R2_PV[k]}" || return 1 ;;
      *) return 1 ;;
    esac
  done
  return 0
}

# The options that leave a counting grep's count alone (issue #272), ONE definition, written by
# what enters: a predicate of admission is written positively (CLAUDE.md), so an option the table
# gains tomorrow stays out until someone writes it here. In: the count itself; case and syntax
# (`-i`, `-y`, `--no-ignore-case`, `-E`, `-G`, `-P`, `-w`, `-x`); the pattern (`-e`); and what `-c`
# ignores or prints beside the count (`-s`, `-a`, `-h`, `-H`, `-n`, `-b`, `-o`, `-T`, `-U`, `-u`,
# `-Z`, `--label`, `--color`, `--line-buffered`). Out by omission, among the rest: `-v` (it counts
# every other line), `-q` (it prints nothing), `-m` (`-m 0` prints `0` whatever the input), the `-F`
# family, `-X`, `-f`, `-z`, `-l`, `-L`, `-r`, the context and the file filters.
R2_ZERO_OPTS=' c i y no-ignore-case E G P w x e s a h H n b o T U u Z label color line-buffered '

# r2_counts_zero — the grep r2_grep_at and r2_grep_anchored just read prints a count and nothing
# moves it: its stdout is not redirected (R2_RDOUT), it counts (`-c`), every option is on
# R2_ZERO_OPTS (an argv that does not read leaves a `?` in R2_OPTS, which the list never holds),
# every pattern is `lit` (R2_PLIT), no word or target of it runs a command (R2_QUIET; a FILE
# `>(echo 0)` prints the zero a failed grep never did, PR #274, round 3), and it counts the
# captured stream: its input is a herestring, the last redirection of descriptor 0 (R2_IN), and
# the FILEs left are none or one `-` (R2_STDIN; `grep -c x /dev/null <<< "$o"` counts the null
# device, round 4). Whether that count is what the pair prints is r2_greps' half.
r2_counts_zero() {
  local o
  local -a os=()
  [ "$R2_RDOUT" -eq 0 ] && [ "$R2_PLIT" -eq 1 ] && [ "$R2_QUIET" -eq 1 ] || return 1
  [ "$R2_IN" = hs ] && [ "$R2_STDIN" -eq 1 ] || return 1
  case "$R2_OPTS" in *' c '*) ;; *) return 1 ;; esac
  read -ra os <<< "$R2_OPTS"
  for o in ${os[@]+"${os[@]}"}; do
    case "$R2_ZERO_OPTS" in *" $o "*) ;; *) return 1 ;; esac
  done
  return 0
}

# r2_pairs <text> — the cell's pairs `command` → `expected` (issue #272). Its code spans are read
# backtick to backtick (a span holds no backtick); a span followed by `→` and the next span, blanks
# allowed around the arrow, is the command of a pair whose expected value is that next span.
# R2_CS and R2_CE hold the first index inside each command and the index of its closing backtick,
# and R2_CZ is 1 when its expected value is only zeros: at least one word, every word exactly `0`.
# R2_CN holds how many words that expected value has.
R2_CS=(); R2_CE=(); R2_CZ=()
r2_pairs() {
  local LC_ALL=C
  local t="$1" n="${#1}" i k g z x
  local -a b=() w=()
  R2_CS=(); R2_CE=(); R2_CZ=(); R2_CN=()
  for ((i = 0; i < n; i++)); do [ "${t:i:1}" != '`' ] || b+=("$i"); done
  for ((k = 0; k + 3 < ${#b[@]}; k += 2)); do
    g="${t:b[k+1]+1:b[k+2]-b[k+1]-1}"
    g="${g#"${g%%[![:blank:]]*}"}"; g="${g%"${g##*[![:blank:]]}"}"
    [ "$g" = '→' ] || continue
    read -ra w <<< "${t:b[k+2]+1:b[k+3]-b[k+2]-1}"
    z=0; [ "${#w[@]}" -eq 0 ] || z=1
    for x in ${w[@]+"${w[@]}"}; do [ "$x" = 0 ] || z=0; done
    R2_CS+=("$((b[k] + 1))"); R2_CE+=("${b[k+1]}"); R2_CZ+=("$z"); R2_CN+=("${#w[@]}")
  done
}

# r2_zero_pair <i> — the index i sits inside the command of a pair that expects only zeros; R2_ZK
# is that pair's index.
r2_zero_pair() {
  local k
  for k in ${R2_CS[@]+"${!R2_CS[@]}"}; do
    if [ "${R2_CZ[k]}" -eq 1 ] && [ "$1" -ge "${R2_CS[k]}" ] && [ "$1" -lt "${R2_CE[k]}" ]; then
      R2_ZK="$k"; return 0
    fi
  done
  return 1
}

# r2_grep_word <text> <i> — a grep starts at i: `grep`, `egrep` or `fgrep`, a command word as
# r2_bounded reads it. R2_GK is the length of the name. Like the two below, it runs only under
# r2_greps and its LC_ALL=C, so its indexes are the walker's.
r2_grep_word() {
  R2_GK=0
  if [ "${1:$2:4}" = grep ]; then R2_GK=4
  elif [ "${1:$2:5}" = egrep ] || [ "${1:$2:5}" = fgrep ]; then R2_GK=5; fi
  [ "$R2_GK" -gt 0 ] && r2_bounded "$1" "$2" "$R2_GK"
}

# r2_ends_clean <text> — the command r2_grep_at just read ends where the next command of the pair
# opens, or where the pair's command does: at a `;`, a `&&`, a `||` or the span's closing backtick
# (PR #274, round 2). Written by what enters: a lone `&` runs the command in the background, so a
# grep there is no count the pair waits for and an assignment there never reaches the grep after
# it; every other end is the closed side.
r2_ends_clean() {
  case "${1:R2_END:2}" in ';'* | '&&' | '||' | '`'*) return 0 ;; esac
  return 1
}

# r2_assign_at <text> <i> — the command at i is one assignment and nothing else (PR #274, round 2):
# a name and `=` open it, its value runs nothing (r2_quiet: `x=>(echo 0)` printed the zero, round
# 3), r2_grep_at reads one word there (a second word is a command the assignment only prefixes,
# `x=1 echo 0`), and it ends where r2_ends_clean says. It prints nothing.
R2_ASSIGN_RE='^[A-Za-z_][A-Za-z0-9_]*='
r2_assign_at() {
  local v
  [[ "${1:$2}" =~ $R2_ASSIGN_RE ]] || return 1
  r2_word "$1" "$2"
  v="${1:$2:R2_W_E-$2}"
  r2_quiet "${v#*=}" "$R2_W_K" || return 1
  r2_grep_at "$1" "$2"
  [ "${#R2_WV[@]}" -eq 1 ] && r2_ends_clean "$1"
}

# rule2 <check cell> — R2_STRICT=1 asks for the cell rule, where R2_AA of the cell's greps are
# anchored; otherwise R2_G greps read a merged variable and R2_A of them are anchored.
rule2() {
  local LC_ALL=C
  local t="$1" name refs=0
  R2_STRICT=0; R2_G=0; R2_A=0; R2_AA=0; R2_HSREFS=0; R2_TAINTED=()
  # A name the reader never sees written — `${!v}`, a nameref, an `eval` — reads the stream past it
  # (the final review of lote 8 reproduced all three), so the cell keeps the cell rule.
  case "$t" in *'${!'*) R2_STRICT=1 ;; esac
  [[ "$t" =~ $R2_INDIRECT_RE ]] && R2_STRICT=1
  [ "$R2_STRICT" -eq 1 ] || r2_captures "$t"
  r2_greps "$t"
  [ "$R2_STRICT" -eq 0 ] || return 0
  # Every read of a tainted name has to be one of those herestrings, or the stream went somewhere
  # this reader does not follow.
  for name in ${R2_TAINTED[@]+"${R2_TAINTED[@]}"}; do
    r2_refs "$name" "$t"; refs=$((refs + R2_REFS))
  done
  [ "$refs" -eq "$R2_HSREFS" ] || R2_STRICT=1
  return 0
}

# r2_captures <text> — pass 1, the captures. Each `$(` outside single quotes is skipped whole; the
# named clean ones taint their name (R2_TAINTED) and leave the residue. R2_STRICT=1 when a capture
# or a quote never closes, or when a merge (any spelling) is left outside the clean captures.
r2_captures() {
  local LC_ALL=C
  local t="$1" n="${#1}" i=0 c sq=0 dq=0 from=0 res='' pre inner name k
  while [ "$i" -lt "$n" ]; do
    c="${t:i:1}"
    if [ "$sq" -eq 1 ]; then
      [ "$c" = "'" ] && sq=0
      i=$((i + 1)); continue
    fi
    case "$c" in
      '\') i=$((i + 2)); continue ;;
      "'") [ "$dq" -eq 0 ] && sq=1 ;;
      '"') dq=$((1 - dq)) ;;
      '$')
        if [ "${t:i+1:1}" = '(' ]; then
          r2_close "$t" $((i + 2))
          if [ "$R2_END" -lt 0 ]; then R2_STRICT=1; return 0; fi
          inner="${t:i+2:R2_END-i-2}"
          pre="${t:0:i}"; name=''
          if [ "$dq" -eq 1 ]; then
            [ "${pre%=\"}" != "$pre" ] && pre="${pre%=\"}" && name=y
          else
            [ "${pre%=}" != "$pre" ] && pre="${pre%=}" && name=y
          fi
          if [ -n "$name" ] && [[ "$pre" =~ $R2_NAME_RE ]]; then
            name="${BASH_REMATCH[2]}"
          else
            name=''
          fi
          if [ -n "$name" ] && r2_merges "$inner" && [ "${inner#*grep}" = "$inner" ]; then
            case " ${R2_TAINTED[*]-} " in *" $name "*) ;; *) R2_TAINTED+=("$name") ;; esac
            k=$(( ${#pre} - ${#name} ))
            res="${res}${t:from:k-from}"
            from=$((R2_END + 1))
          fi
          i=$((R2_END + 1)); continue
        fi ;;
    esac
    i=$((i + 1))
  done
  res="${res}${t:from}"
  if [ "$sq" -eq 1 ] || [ "$dq" -eq 1 ] || r2_merges "$res"; then
    R2_STRICT=1
  fi
  return 0
}

# r2_greps <text> — pass 2, every grep outside quotes — `egrep` and `fgrep` too, read as `grep -E`
# and `grep -F` —, read where it stands and then skipped up to R2_END, so a word of its argv named
# `grep` (a FILE, the matcher of `-X fgrep`) is no second grep: R2_AA counts the anchored
# ones, R2_G those whose herestring is a tainted name, R2_A the anchored among these, R2_HSREFS the
# tainted reads they account for. A grep that does not anchor counts as anchored all the same, on
# both paths, when it is a counting grep of a pair that expects only zeros (issue #272,
# r2_zero_pair) and that pair prints its counts and nothing else (Codex on PR #274, round 2). Every
# command at the top of the pair's command — inside no `$(…)` or `(…)` (st), opening the span or
# after a `;`, a `&&` or a `||` (cs) — is a grep whose count nothing moves (r2_counts_zero) or one
# assignment (r2_assign_at), each ending where r2_ends_clean says, or the pair exempts nothing (zb);
# and the expected value holds one word for each of those greps (zg against R2_CN). A grep that
# fails prints no count, so the pair's output is then a word short of it, and red. Anything else at
# the top — a redirection or an assignment before the grep, a compound command, `exec`, `cd`, `echo`
# — is the closed side. A backtick opens a command: each span is its own.
r2_greps() {
  local LC_ALL=C
  local t="$1" n="${#1}" i=0 c sq=0 st='' name ok k cs=0 at zk zp q
  local -a zg=() zb=() pz=() pq=()
  r2_pairs "$t"
  for k in ${R2_CS[@]+"${!R2_CS[@]}"}; do zg+=(0); zb+=(0); done
  while [ "$i" -lt "$n" ]; do
    c="${t:i:1}"
    if [ "$sq" -eq 1 ]; then
      [ "$c" = "'" ] && sq=0
      i=$((i + 1)); continue
    fi
    if [ "${st: -1}" = D ]; then
      case "$c" in
        '\') i=$((i + 2)); continue ;;
        '"') st="${st%?}" ;;
        '$') if [ "${t:i+1:1}" = '(' ]; then st="${st}P"; i=$((i + 2)); continue; fi ;;
      esac
      i=$((i + 1)); continue
    fi
    case "$c" in
      ' '|$'\t') i=$((i + 1)); continue ;;
      '`') cs=1; i=$((i + 1)); continue ;;
      ';') cs=1; i=$((i + 1)); continue ;;
      '&') if [ "${t:i+1:1}" = '&' ]; then cs=1; i=$((i + 2)); continue; fi ;;
      '|') if [ "${t:i+1:1}" = '|' ]; then cs=1; i=$((i + 2)); continue; fi ;;
    esac
    at="$cs"; cs=0
    # A command at the top of a zero pair's command: a grep is read below, and anything else has
    # to be one assignment, or the pair prints what is no count (zb).
    zk=-1
    if [ -z "$st" ] && [ "$at" -eq 1 ] && r2_zero_pair "$i"; then
      zk="$R2_ZK"
      r2_grep_word "$t" "$i" || r2_assign_at "$t" "$i" || zb[zk]=1
    fi
    case "$c" in
      '\') i=$((i + 2)); continue ;;
      "'") sq=1 ;;
      '"') st="${st}D" ;;
      '(') st="${st}P" ;;
      ')') st="${st%?}" ;;
      g|e|f)
        if r2_grep_word "$t" "$i"; then
          r2_grep_at "$t" $((i + R2_GK))
          case "$c" in f) c=F ;; *) c='' ;; esac
          ok=0; zp=-1; q=0
          if r2_grep_anchored "$c"; then ok=1; fi
          if [ "$zk" -ge 0 ]; then
            if r2_counts_zero && r2_ends_clean "$t"; then
              zg[zk]=$((zg[zk] + 1)); [ "$ok" -eq 1 ] || zp="$zk"
            else
              zb[zk]=1
            fi
          fi
          R2_AA=$((R2_AA + ok))
          for name in ${R2_TAINTED[@]+"${R2_TAINTED[@]}"}; do
            [ "$R2_HS" = "$name" ] || continue
            R2_G=$((R2_G + 1)); R2_HSREFS=$((R2_HSREFS + 1)); R2_A=$((R2_A + ok)); q=1
            break
          done
          [ "$zp" -lt 0 ] || { pz+=("$zp"); pq+=("$q"); }
          i="$R2_END"; continue
        fi ;;
    esac
    i=$((i + 1))
  done
  # The exemption, once each pair is read whole: every command at its top a counting grep or an
  # assignment (zb), and one zero for each of those greps (zg), so a grep that prints no count
  # leaves the pair a word short of its expected value.
  for k in ${pz[@]+"${!pz[@]}"}; do
    [ "${zb[pz[k]]}" -eq 0 ] && [ "${zg[pz[k]]}" -eq "${R2_CN[pz[k]]}" ] || continue
    R2_AA=$((R2_AA + 1)); R2_A=$((R2_A + pq[k]))
  done
  return 0
}

# The scanned surface: every mission checkpoint plus the template they are all born from.
# Takes the root as an argument rather than reading the global, so the selftest can drive the real
# scan() path over a fixture tree — a floor without a probe is a wish.
surface() {
  ( cd "$1" && ls -1 docs/handoffs/*/checkpoint.md templates/checkpoint.md 2>/dev/null )
}

# Fence markers are interpreted relative to the active list, never after trimming away its indent.
MARKDOWN_EXAMPLES_AWK='
  function markdown_column(prefix, column,   i) {
    for (i = 1; i <= length(prefix); i++) {
      if (substr(prefix, i, 1) == "\t") column += 4 - column % 4
      else column++
    }
    return column
  }
  function markdown_break(text,   compact) {
    compact = text
    gsub(/[ \t]/, "", compact)
    return compact ~ /^(---+|[*][*][*]+|___+)$/
  }
  function markdown_atx(text) {
    return match(text, /^#+/) && RLENGTH <= 6 && substr(text, RLENGTH + 1) ~ /^([ \t]|$)/
  }
  function markdown_table_columns(line, delimiter,   cells, columns, i) {
    gsub(/\\[\\|]/, "x", line)
    gsub(/^[ \t\r]+|[ \t\r]+$/, "", line)
    sub(/^\|/, "", line)
    sub(/\|$/, "", line)
    columns = split(line, cells, /\|/)
    if (delimiter)
      for (i = 1; i <= columns; i++)
        if (cells[i] !~ /^[ \t]*:?-+:?[ \t]*$/) return 0
    return columns
  }
  function markdown_continuation(row, margin,   line, text, indent, delimiter, columns, delimiter_indent) {
    line = markdown_rows[row]
    sub(/\r$/, "", line)
    match(line, /^[ \t]*/)
    indent = markdown_column(substr(line, 1, RLENGTH), 0)
    text = substr(line, RLENGTH + 1)
    if (text == "") return ""
    # Indented code cannot interrupt a paragraph and list prose can omit its indentation.
    if (indent > margin + 3) return text
    if (markdown_atx(text) || text ~ /^(>|<!--|[-+*][ \t]|0*1[.)][ \t])/ ||
        text ~ /^(=+|-+)[ \t]*$/ || markdown_break(text) ||
        (indent < margin && text ~ /^[0-9]+[.)][ \t]/)) return ""
    if (match(text, /^(```+|~~~+)/) &&
        (substr(text, 1, 1) == "~" || substr(text, RLENGTH + 1) !~ /`/)) return ""
    delimiter = markdown_rows[row + 1]
    if (indent >= margin && index(text, "|") && index(delimiter, "|") &&
        delimiter ~ /^[ \t\r|:-]+$/) {
      match(delimiter, /^[ \t]*/)
      delimiter_indent = markdown_column(substr(delimiter, 1, RLENGTH), 0)
      # A lazy continuation cannot start a table by moving to an ancestor container.
      if (delimiter_indent >= margin && delimiter_indent <= margin + 3) {
        columns = markdown_table_columns(delimiter, 1)
        if (columns && columns == markdown_table_columns(text, 0)) return ""
      }
    }
    return text
  }
  function markdown_inline_end(text, width, margin,   row, closer, offset) {
    for (row = markdown_row; row <= NR; row++) {
      if (row != markdown_row) {
        if (margin < 0) return 0
        text = markdown_continuation(row, margin)
        if (text == "") return 0
      }
      if (!width) {
        closer = index(text, "-->")
        if (!closer) continue
        offset = closer + 2
      } else {
        offset = 0
        while (match(substr(text, offset + 1), /`+/)) {
          offset += RSTART - 1 + RLENGTH
          if (RLENGTH == width) break
        }
        if (RLENGTH != width) continue
      }
      inline_close_row = row
      inline_close_tail = length(text) - offset
      return 1
    }
    return 0
  }
  function markdown_inline_example(text, margin,   i, mark, width, excluded) {
    if (inline_close_row > markdown_row) return 1
    i = 1
    if (inline_close_row == markdown_row) {
      i = length(text) - inline_close_tail + 1
      excluded = 1
    }
    if (text ~ /^>/ || (!index(text, "`") && !index(text, "<!--"))) return excluded
    if (!excluded && (markdown_atx(text) || text ~ /^[|]/)) margin = -1
    for (; i <= length(text); i++) {
      mark = substr(text, i, 1)
      if (mark == "\\") { i++; continue }
      if (mark == "`") {
        match(substr(text, i), /^`+/)
        width = RLENGTH
        if (!markdown_inline_end(substr(text, i + width), width, margin)) {
          i += width - 1
          continue
        }
        if (inline_close_row > markdown_row) return excluded
        i = length(text) - inline_close_tail
      } else if (substr(text, i, 4) == "<!--" &&
                 markdown_inline_end(substr(text, i + 4), 0, margin)) {
        if (inline_close_row > markdown_row) return 1
        i = length(text) - inline_close_tail
      }
    }
    return excluded
  }
  function markdown_example(line,   text, indent, margin, prefix, item, width, n, run, mark, rest) {
    sub(/\r$/, "", line)
    match(line, /^[ \t]*/)
    indent = markdown_column(substr(line, 1, RLENGTH), 0)
    text = substr(line, RLENGTH + 1)
    if ((example_length || example_comment) && example_margin && text != "" && indent < example_margin) {
      example_length = 0; example_comment = 0
    }
    if (example_length) {
      if (indent >= example_margin && indent <= example_margin + 3 &&
          match(text, /^(```+|~~~+)/) && substr(text, 1, 1) == example_mark &&
          RLENGTH >= example_length && substr(text, RLENGTH + 1) ~ /^[ \t]*$/) example_length = 0
      return 1
    }
    if (example_comment) {
      if (index(text, "-->")) example_comment = 0
      return 1
    }
    if (inline_close_row >= markdown_row)
      return markdown_inline_example(text, example_depth ? example_list[example_depth] : 0)
    if (text == "") { example_paragraph = 0; return 0 }
    while (example_depth && indent < example_list[example_depth]) {
      example_depth--; example_paragraph = 0
    }
    margin = example_depth ? example_list[example_depth] : 0
    if (indent > margin + 3) return 1
    if (example_paragraph && text ~ /^(=+|-+)[\t ]*$/) {
      example_paragraph = 0
      return 0
    }
    while (!markdown_break(text) && match(text, /^([-+*]|[0-9]+[.)])[ \t]+/)) {
      n = RLENGTH
      prefix = substr(text, 1, n)
      item = prefix; sub(/[ \t]+$/, "", item)
      width = markdown_column(prefix, indent)
      if (length(item) > 10 || width - indent - length(item) > 4 || n == length(text) ||
          (example_paragraph && item ~ /^[0-9]/ && item !~ /^0*1[.)]$/)) break
      margin = width; indent = width
      example_list[++example_depth] = margin
      example_paragraph = 0
      text = substr(text, n + 1)
    }
    if (match(text, /^(```+|~~~+)/)) {
      n = RLENGTH
      run = substr(text, 1, n)
      rest = substr(text, n + 1)
      mark = substr(run, 1, 1)
      if (mark != "`" || rest !~ /`/) {
        example_mark = mark; example_length = n; example_margin = margin
        example_paragraph = 0
        return 1
      }
    }
    if (text ~ /^<!--/) {
      if (!index(substr(text, 5), "-->")) {
        example_comment = 1; example_margin = margin
      }
      example_paragraph = 0
      return 1
    }
    # Resolve spans within their paragraph before treating an inline marker as HTML.
    example_paragraph = !markdown_atx(text) && text !~ /^[|]/ && !markdown_break(text)
    return markdown_inline_example(text, margin)
  }
'

# rows_of <path> — one line per table row: "NF<TAB>ID<TAB>Status<TAB>Check cell".
#
# The row recognition is the raw `awk -F'|'` split, with NO rejoin of GFM's `\|` — deliberately
# stricter than checkpoint_rows() in bin/sdd, which does rejoin it. See rule 1 in the header for
# why: any pipe in a Check cell is refused in this repo's checkpoints, escaped or not. NF is
# emitted rather than checked here so the caller can tell "pipe inside a cell" from "not a table
# row at all".
#
# A row with no leading pipe, inside the table, is emitted with NF 0 so the callers refuse it by
# name: GFM makes that pipe optional, the runner reads the row since PR #222, and a reader of
# `|`-led lines alone skipped it whole — --check never saw it, --red answered 0 over a pending Check
# it never ran (CodeRabbit review). Below a blank line the same line is a paragraph and stays out.
#
# A row with FEWER than five cells is emitted too, with its NF under 6, so the callers refuse it by
# name (issue #224): GFM renders the missing cells empty, and dropped here it vanished from --check
# and --red alike. Only inside a table whose HEADER — the first line of the block — splits into six
# fields or more: GFM counts a table's columns by its header, and a narrow table elsewhere is no
# checkpoint table. Six fields is five cells, or four closed by the trailing pipe — DECLARED: that
# four-cell header reads as wide. A four-cell row closed the same way is refused all the same, by
# rule 1's column count (4 instead of 5) and not by the fewer-than-five message.
# A short line with no leading pipe is emitted too, with NF 0 (7th Codex review of PR #237): GFM
# renders it as a row, and the runner reads it since then — skipped on the guess that it was prose
# glued to the table, it carried a pending increment past both readers. Prose glued to the table
# that quotes a pipe is refused with it, as GFM renders it a row; a blank line cures it, and
# build_tree's template carries that blank line, as the real one does.
rows_of() {
  awk -F'|' "$MARKDOWN_EXAMPLES_AWK"'
    function checkpoint_record(   id, status, chk) {
      if ($0 ~ /^[ \t]*$/) tbl = 0
      bare = (tbl && /\|/ && !/^[ \t]*\|/)
      if (bare) $0 = "|" $0
      if ($0 ~ /^[ \t]*\|/) {
        if (!tbl) wide = (NF >= 6)
        tbl = 1
        if (NF < 6 && !wide) return
        id = $2; gsub(/^[ \t]+|[ \t]+$/, "", id)
        if (id == "ID" || id ~ /^-+$/ || id == "") return
        status = $5; gsub(/^[ \t]+|[ \t]+$/, "", status)
        if (status == "Status") return
        chk = $4; gsub(/^[ \t]+|[ \t]+$/, "", chk)
        # An empty Status prints as "-": a tab is IFS whitespace to the reader, so an empty field
        # would collapse and hand the Check cell over as the status.
        printf "%d\t%s\t%s\t%s\n", (bare ? 0 : NF), id, (status == "" ? "-" : status), chk
      }
    }
    { markdown_rows[NR] = $0 }
    END {
      for (markdown_row = 1; markdown_row <= NR; markdown_row++) {
        $0 = markdown_rows[markdown_row]
        if (markdown_example($0)) tbl = 0
        else checkpoint_record()
      }
    }' "$1"
}

# Counters published as globals and never through a command substitution: a function read as
# `x="$(f)"` runs in a subshell and every assignment it makes dies with it (CLAUDE.md).
N_FILES=0; N_ROWS=0; N_RULED=0; V_ANCHOR=0; V_COLS=0; N_PATHS=0; V_IGNORED=0; V_ORDER=0; V_CLOCK=0

reset_counters() {
  N_FILES=0; N_ROWS=0; N_RULED=0; V_ANCHOR=0; V_COLS=0; N_PATHS=0; V_IGNORED=0; V_ORDER=0; V_CLOCK=0
}

# scan_file <path> <label> — accumulates into the globals, prints one FAIL per violation.
scan_file() {
  local path="$1" label="$2" rows nf id st chk g a top p src bid=''
  rows="$(rows_of "$path")"
  N_FILES=$((N_FILES + 1))
  # The repo the checkpoint belongs to, resolved from ITS directory and never from the cwd: a
  # target repo ignores what the kit does not. `git -C`, never `cd` (CDPATH). Empty outside a repo,
  # and then rule 5 has nothing to ask.
  top="$(git -C "$(dirname -- "$path")" rev-parse --show-toplevel 2>/dev/null)" || top=''

  # Rule 7 — the frontmatter's atualizado is no later than the clock. Only the form the template
  # gives (YYYY-MM-DD HH:MM) is read; two strings of that form compare as text in time order.
  local upd now
  upd="$(frontmatter_updated "$path")"
  if [[ "$upd" =~ $CLOCK_RE ]]; then
    now="$(date '+%Y-%m-%d %H:%M')"
    if [[ "$upd" > "$now" ]]; then
      fail "$label: atualizado: $upd is later than the clock ($now) — the hour of an artifact comes from \`date\` run in the same batch, never from memory or a log"
      V_CLOCK=$((V_CLOCK + 1))
    fi
  fi

  while IFS=$'\t' read -r nf id st chk; do
    [ -n "$nf" ] || continue
    N_ROWS=$((N_ROWS + 1))

    # Rule 1 — the row opens with its pipe, and hands the runner five columns, or the cell below is
    # a truncation and rule 2 fails open. NF 0 is rows_of's mark for the missing leading pipe.
    if [ "$nf" -eq 0 ]; then
      fail "$label: row $id has no leading '|' — GFM renders it as a row and the runner counts it, but this repo's checkpoints open every row with the pipe"
      V_COLS=$((V_COLS + 1))
      continue
    fi
    if [ "$nf" -lt 6 ]; then
      fail "$label: row $id has fewer than five cells — GFM renders the missing ones empty, so the runner reads no Status in it; write all five"
      V_COLS=$((V_COLS + 1))
      continue
    fi
    if [ "$nf" -ne 7 ]; then
      fail "$label: row $id hands the runner $((nf - 2)) column(s) instead of 5 — a '|' inside a cell splits it. A raw pipe breaks gate_EXEC; the escape '\\|' the runner rejoins, but this repo's checkpoints use the herestring form instead"
      V_COLS=$((V_COLS + 1))
      continue
    fi

    # Rule 6 — no row closes below a blocked one; after rule 1, since a shifted row has no Status to
    # read. The runner stops the line at the first blocked row (increment-blocked, rc 3), so a done
    # below it was closed past the stop, outside the runner, and its Check may certify what the
    # blocked row never proved (issue 216).
    if [ "$st" = blocked ] && [ -z "$bid" ]; then
      bid="$id"
    elif [ "$st" = 'done' ] && [ -n "$bid" ]; then
      fail "$label: $id is done below $bid, which is blocked — the runner stops the line at a blocked row, so $id was closed past the stop and its Check may certify what $bid never proved"
      V_ORDER=$((V_ORDER + 1))
    fi

    # Rule 5 — a path the Check tests with `test -e|-f|-s` must be one git keeps. An ignored one is
    # green on the machine that wrote it and red on a fresh clone, and the increment closes `done`
    # over an artifact that never reaches the repo (issue 211).
    if [ -n "$top" ]; then
      while IFS= read -r p; do
        [ -n "$p" ] || continue
        N_PATHS=$((N_PATHS + 1))
        if src="$(git -C "$top" check-ignore -v -- "$p" 2>/dev/null)"; then
          fail "$label: the Check of $id tests '$p', which the repository ignores (${src%%$'\t'*}) — green over a file git never receives, red on a fresh clone"
          V_IGNORED=$((V_IGNORED + 1))
        fi
      done <<< "$(tested_paths "$chk")"
    fi

    # Rule 2 — precondition: the cell merges stderr into stdout, in any spelling (r2_merges), AND
    # greps. Either half missing and there is no FAIL text in the stream being read.
    r2_merges "$chk" || continue
    g="$(count_occ 'grep' "$chk")"
    [ "$g" -gt 0 ] || continue
    # Then the reader (issue #258): only a grep whose herestring reads the variable the merged
    # output went into owes the anchor. A cell it cannot follow keeps the cell rule below.
    rule2 "$chk"
    if [ "$R2_STRICT" -eq 0 ]; then
      g="$R2_G"; a="$R2_A"
      [ "$g" -gt 0 ] || continue
    else
      a="$R2_AA"
    fi
    N_RULED=$((N_RULED + 1))
    if [ "$a" -lt "$g" ]; then
      fail "$label: the Check of $id greps a sensor's merged output with $a of $g pattern(s) anchored on the ok prefix or on a pass mark ('^ *${PASS_MARK}') — FAIL prints the same text as ok, so this cell answers 'the assertion exists', never 'the assertion passed'; a counting grep (-c) whose pair expects only zeros owes none, when that pair runs only counting greps and assignments and expects one zero per grep"
      V_ANCHOR=$((V_ANCHOR + 1))
    fi
  done <<< "$rows"
}

# frontmatter_updated <path> — the value of `atualizado:` inside the leading `---` block, blanks and
# a CR trimmed; empty when the file opens no frontmatter or the block carries no such line.
CLOCK_RE='^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}$'
frontmatter_updated() {
  awk '
    { sub(/\r$/, "") }
    NR == 1 { if ($0 !~ /^---[ \t]*$/) exit; next }
    /^---[ \t]*$/ { exit }
    /^atualizado:/ { sub(/^atualizado:[ \t]*/, ""); sub(/[ \t]+$/, ""); print; exit }
  ' "$1"
}

# tested_paths <check cell> — the repo paths a `test -e|-f|-s <p>`, `[ … ]` or `[[ … ]]` names,
# one per line. Only a literal relative path is read: an absolute one or one under `~` is outside
# the repo, and anything carrying `$ * ? [ { < >` or a backtick is decided at run time, not here.
tested_paths() {
  local -a w
  local i t
  read -ra w <<< "$1"
  for ((i = 0; i + 2 < ${#w[@]}; i++)); do
    t="${w[i]}"; t="${t#\`}"; t="${t#(}"
    case "$t" in test|'['|'[[') ;; *) continue ;; esac
    case "${w[i+1]}" in -e|-f|-s) ;; *) continue ;; esac
    t="${w[i+2]}"
    while :; do
      case "$t" in *'`'|*';'|*')'|*'"'|*"'") t="${t%?}" ;; *) break ;; esac
    done
    t="${t#[\"\']}"
    case "$t" in ''|']'|/*|'~'*) continue ;; esac
    case "$t" in *[\$\*\?\[\{\<\>\`]*) continue ;; esac
    printf '%s\n' "$t"
  done
}

# doc_rule <path> <label> <assertion> — the rule has to be written where the next planner meets
# it. Both halves are demanded: the anchor alone could be a stray copy of a Check, and `2>&1`
# alone says nothing. Structural, so it survives a target repo writing its prose in any language.
doc_rule() {
  local path="$1" label="$2" desc="$3"
  if [ ! -r "$path" ]; then
    fail "$label is missing or unreadable — the rule has nowhere to live"
    return 1
  fi
  if grep -qF -- "$OK_ANCHOR" "$path" && grep -qF -- '2>&1' "$path"; then
    pass "$desc"
    return 0
  fi
  fail "$label never states the ok-anchor rule (wanted the literals '$OK_ANCHOR' and '2>&1') — the next checkpoint will be born blind"
  return 1
}

# pipe_rule <path> <label> — the twin of doc_rule for the OTHER rule a checkpoint has to be born
# knowing: no `|` inside a Check cell, not even escaped.
#
# It existed only as prose and as rule 1 of the scan, with nothing joining the two. Deleting the
# banner from templates/checkpoint.md AND from agents/sdd-planner.md left this file green, so the
# rule that cost a whole mission would be rediscovered by the next planner the expensive way —
# and rule 1 catches the violation only AFTER a checkpoint has been written with it, at which
# point gate_EXEC has already read a fragment of a command as a status token.
#
# Both literals are demanded and both are STRUCTURAL, for the same reason as doc_rule: the
# mechanism that cannot read the escape, and the escape itself. Either alone is half a rule — the
# mechanism without the escape lets the next planner write `\|` and believe GFM saves it, and the
# escape without the mechanism is a prohibition with no reason, which is the kind a later editor
# deletes as noise. Neither is a Portuguese word, so this survives a target repo writing its
# checkpoint prose in any language.
PIPE_MECH="awk -F'|'"
PIPE_ESCAPE='\|'
# One document per place the next planner meets the rule. A floor, not a headcount: it is what
# turns "both calls returned 0" into "both calls RAN", so deleting a call site cannot buy silence.
PIPE_DOC_FLOOR=2
# The third thing the next planner has to be born knowing (issue 92): the scan never runs a Check,
# so the only hand that measures the red is the planner's, and only if its hat names the run.
RED_DOC='check-checkpoint.sh --red'

pipe_rule() {
  local path="$1" label="$2"
  if [ ! -r "$path" ]; then
    fail "$label is missing or unreadable — the pipe ban has nowhere to live"
    return 1
  fi
  if grep -qF -- "$PIPE_MECH" "$path" && grep -qF -- "$PIPE_ESCAPE" "$path"; then
    return 0
  fi
  fail "$label never states the pipe ban (wanted the literals \"$PIPE_MECH\" and '$PIPE_ESCAPE') — the next Check cell splits into six columns and the runner reads a fragment of the command as a status token"
  return 1
}

scan() { # scan <root> — the full surface, floors and doc assertions included
  local root="$1" files f rc=0
  reset_counters
  files="$(surface "$root")"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    scan_file "$root/$f" "$f"
  done <<< "$files"

  if [ "$N_FILES" -lt "$FILE_FLOOR" ]; then
    fail "the surface shrank to $N_FILES checkpoint(s), expected at least $FILE_FLOOR — did docs/handoffs/ move?"
    return 93
  fi
  if [ "$N_ROWS" -lt "$ROW_FLOOR" ]; then
    fail "only $N_ROWS checkpoint row(s) recognised, expected at least $ROW_FLOOR — did the table shape change?"
    return 93
  fi
  if [ "$N_RULED" -lt "$RULED_FLOOR" ]; then
    fail "the anchor rule applied to $N_RULED cell(s), expected at least $RULED_FLOOR — a clean report over a rule that never ran is the failure this file exists to catch"
    return 93
  fi

  if [ "$V_ANCHOR" -eq 0 ]; then
    pass "no checkpoint Check reads a red assertion as green ($N_RULED cell(s) under the rule, $N_ROWS row(s) in $N_FILES file(s))"
  else
    rc=1
  fi
  if [ "$V_COLS" -eq 0 ]; then
    pass "every checkpoint row hands the runner five columns ($N_ROWS row(s))"
  else
    rc=1
  fi
  if [ "$V_IGNORED" -eq 0 ]; then
    pass "no checkpoint Check tests a path its repository ignores ($N_PATHS tested path(s))"
  else
    rc=1
  fi
  if [ "$V_ORDER" -eq 0 ]; then
    pass "no checkpoint row is done below a blocked one ($N_ROWS row(s))"
  else
    rc=1
  fi
  if [ "$V_CLOCK" -eq 0 ]; then
    pass "no checkpoint is dated after the clock ($N_FILES file(s))"
  else
    rc=1
  fi

  doc_rule "$root/templates/checkpoint.md" "templates/checkpoint.md" \
    "the checkpoint template teaches the ok-anchor rule" || rc=1
  doc_rule "$root/agents/sdd-planner.md" "agents/sdd-planner.md" \
    "the planner agent teaches the ok-anchor rule" || rc=1

  # ONE ok line for the pair, and it prints only when BOTH documents carry the rule: the mission
  # Check counts `^  ok    rule: ` and a line per document would answer 2 for a rule half taught.
  local taught=0
  pipe_rule "$root/templates/checkpoint.md" "templates/checkpoint.md" && taught=$((taught + 1))
  pipe_rule "$root/agents/sdd-planner.md" "agents/sdd-planner.md" && taught=$((taught + 1))
  if [ "$taught" -ge "$PIPE_DOC_FLOOR" ]; then
    pass "rule: the ban on '|' inside a Check cell is taught where the next planner meets it ($taught doc(s))"
  else
    rc=1
  fi

  if grep -qF -- "$RED_DOC" "$root/agents/sdd-planner.md" 2>/dev/null; then
    pass "the planner agent teaches the --red run before PLAN-AUTO"
  else
    fail "agents/sdd-planner.md never states the --red run (wanted the literal '$RED_DOC') — the next plan closes PLAN-AUTO over Checks nobody ran at HEAD"
    rc=1
  fi

  [ "$rc" -eq 0 ] || fail "$((V_ANCHOR + V_COLS + V_IGNORED + V_ORDER + V_CLOCK)) checkpoint violation(s)"
  return "$rc"
}

# calibrate <root> — the anchor this file enforces has to BE the prefix the suite's sensors really
# print, and that is DERIVED from their source rather than restated here.
#
# This assertion exists because an adversarial pass found the one survivor of every other rule:
# widening OK_ANCHOR to `ok` left the selftest green, since the probes BUILD their fixtures from
# OK_ANCHOR and a widened rule widens its own evidence in lockstep. Anything keyed on the value
# alone has that shape. What breaks the tie is a second, independent witness — the `pass()` line
# of every behavioural sensor — so a widened anchor no longer matches the thing it is an anchor
# FOR. It also catches the mirror failure, which is the one that will actually happen some day:
# the house changes the ok prefix and this file goes on enforcing the old one.
#
# It reads EVERY line that opens a quoted ok prefix — a `pass()`, an inline `printf`, an `echo`, a
# Python `print(` — and counts FILES, not lines. Reading only `pass()` lines saw 9 of the 16
# sensors (issue 113): the other seven print from those other shapes, and a sensor printing three
# spaces from one of them went unseen. The needles are built from variables: a literal quote-ok
# pattern in the `case` below would match its own line and report this very file.
#
# DECLARED LIMIT (ADR 0015 §4): this floor is anti-vacuity, not a tracker of the surface. It is 17
# because 17 sensors print the ok prefix today (the seventeenth is tests/check-worker.sh, ADR 0022),
# and an eighteenth that lands without moving it leaves one of slack; nothing measures that, so it
# is one of the places CLAUDE.md says every new sensor moves. No lag in 105 commits.
CALIBRATE_FLOOR=20
calibrate() {
  local root="$1" f line rest sp p seen='' seenf='' n=0 hit
  local sq="'" dq='"' ok='  ok'
  for f in "$root"/tests/*.sh; do
    [ -f "$f" ] || continue
    hit=0
    while IFS= read -r line; do
      case "$line" in *"$sq$ok "*|*"$dq$ok "*) ;; *) continue ;; esac
      rest="${line#*["$sq$dq"]"$ok"}"
      sp="${rest%%[! ]*}"
      p="$ok$sp"
      hit=1
      if [ -z "$seen" ]; then
        seen="$p"; seenf="$(basename -- "$f")"
      elif [ "$seen" != "$p" ]; then
        fail "the suite's sensors disagree about the ok prefix ('$seen' in $seenf, '$p' in $(basename -- "$f")) — no single anchor can be right for both"
        return 1
      fi
    done < "$f"
    n=$((n + hit))
  done
  if [ "$n" -lt "$CALIBRATE_FLOOR" ]; then
    fail "only $n sensor(s) declare an ok prefix, expected at least $CALIBRATE_FLOOR — the anchor was calibrated against almost nothing"
    return 1
  fi
  if [ "^$seen" != "$OK_ANCHOR" ]; then
    fail "this file enforces the anchor '$OK_ANCHOR' but the suite's sensors print '$seen' — one of the two moved, and the rule now certifies a prefix nobody writes"
    return 1
  fi
  pass "the ok anchor is the prefix the suite's sensors actually print ($n sensor(s))"
  return 0
}

check_one() { # check_one <path> — one checkpoint, no floors, no doc assertions
  local path="${1-}"
  if [ -z "$path" ] || [ ! -r "$path" ]; then
    fail "checkpoint not readable: ${path:-<none>}"
    return 94
  fi
  reset_counters
  scan_file "$path" "$(basename -- "$path")"
  if [ $((V_ANCHOR + V_COLS + V_IGNORED + V_ORDER + V_CLOCK)) -eq 0 ]; then
    pass "$(basename -- "$path"): $N_ROWS row(s), $N_RULED under the anchor rule, none blind"
    return 0
  fi
  return 1
}

# --- Explicit Check replay: --red for PLAN, --green for REVIEW ---------------------------------
#
# The scan above never runs a Check, on purpose (see the header). Replay runs only on request.
# The planner uses --red before closing PLAN-AUTO, with the human in the room. A Check that is
# already green before its increment exists cannot tell done from not done — measured once in the
# kit, I7 of 20260918-a-excecao-do-chapeu-e-o-genero-diferido, whose `105 finding(s)` was already
# printed at the plan commit because a RESOLVED item stays in TODO.md until the merge.
#
# Replay EXECUTES the cell, which a model wrote. That is why it is a tool and never a gate: neither
# the runner nor the suite runs mission Checks this way. Each cell runs in a FRESH `bash -c`, from
# the root of the repository the checkpoint lives in, with stdin closed — never `eval`: even inside
# $(…) an eval'd cell inherits this file's `set -uo pipefail` and functions, and `printf … | grep -q`
# answers differently under pipefail than in the shell the executor runs the Check in.

# red_norm <text> — every run of blanks, newlines included, folds into one space; ends trimmed.
# Applied to both sides, so `echo 1; echo 2` compares equal to `1 2`, the way a person reads it.
# `${w[@]+…}` and not a bare `"${w[*]}"`: a Check that printed nothing leaves `w` EMPTY, and bash
# 4.0-4.3 call an empty array unbound under `set -u` (issue #223, the idiom of check-todo.sh).
red_norm() {
  local s="${1//$'\n'/ }" w
  s="${s//$'\t'/ }"
  read -ra w <<< "$s"
  printf '%s' ${w[@]+"${w[*]}"}
}

# red_cell <cell> — splits the strict form `command` → `expected` into RED_CMD and RED_EXP. Globals,
# never a $(…) read: a function run in a substitution loses its assignments (CLAUDE.md). rc 1 for any
# other shape, one guard per way out, each with its probe: a cell that is not backtick, arrow,
# backtick (prose with no code span); a backtick left inside either half (two pairs in one cell, or
# prose after the arrow); an empty expected value. An empty COMMAND needs no guard of its own — it
# prints nothing, and the silent rule in red_one refuses it.
red_cell() {
  local c="$1" bt='`' sep='` → `'
  RED_CMD=''; RED_EXP=''
  case "$c" in "$bt"*"$sep"*"$bt") ;; *) return 1 ;; esac
  RED_CMD="${c#"$bt"}"; RED_CMD="${RED_CMD%%"$sep"*}"
  RED_EXP="${c#*"$sep"}"; RED_EXP="${RED_EXP%"$bt"}"
  case "$RED_CMD$RED_EXP" in *"$bt"*) return 1 ;; esac
  [ -n "$RED_EXP" ]
}

# Validate links without running the Check cells. REVIEW decides whether they prove the mitigation.
risk_links() {
  local dir="$1" marker links rows line link nf id chk matches cell linked_fields
  marker="$(awk '
    { sub(/\r$/, "") }
    NR == 1 && $0 == "---" { inside=1; next }
    !inside || $0 == "---" { exit }
    /^[ \t]*risk_links[ \t]*:/ {
      sub(/^[^:]*:[ \t]*/, ""); sub(/[ \t\r]+$/, ""); print "version:" $0
    }' "$dir/00-missao.md")" || return 1
  if [ -z "$marker" ]; then
    [ "$2" = --risks-required ] || return 0
    fail '00-missao.md must declare risk_links: v1 before approval'
    return 1
  fi
  if [ "$marker" != version:v1 ]; then
    fail '00-missao.md: risk_links must be declared once as v1'
    return 1
  fi

  local -a format=()
  mapfile -t format < "$ROOT/templates/risk-links.pt-BR.txt" || return 1
  if [ -z "${format[0]-}" ] || [ -z "${format[1]-}" ] || [ -z "${format[2]-}" ] || [ -n "${format[3]+x}" ]; then
    fail 'kit risk-link format must define a heading, table header and no-risks declaration'
    return 1
  fi
  links="$(awk -F'|' -v heading="${format[0]}" -v header_line="${format[1]}" -v none="${format[2]}" "$MARKDOWN_EXAMPLES_AWK"'
    BEGIN { split(header_line, labels, /\|/) }
    function trim(s) { gsub(/^[ \t]+|[ \t\r]+$/, "", s); return s }
    function reject(why) { print "01-plano.md:" markdown_row ": " why > "/dev/stderr"; bad=1; exit 1 }
    function risk_record(   i) {
      if ($0 == heading) {
        if (section) reject("duplicate risk section")
        section=markdown_row; inside=1; return
      }
      if (!inside) return
      if (/^##? /) { inside=0; return }
      if (/^[ \t]*$/) {
        if (header && !risks) reject("risk table has no rows")
        if (risks) ended=1
        return
      }
      if (!header && !risks && $0 == none) { risks=1; ended=1; return }
      if (ended) reject("unexpected content after the risk declaration")
      if (!header) {
        if (NF != 6) reject("risk table needs its link column (or declare no risks)")
        for (i=1; i<=6; i++) if (trim($i) != trim(labels[i]))
          reject("risk table needs its link column (or declare no risks)")
        header=1; return
      }
      if (NF != 6 || trim($1) != "" || trim($6) != "") reject("expected four risk columns with a link")
      if (!separator) {
        for (i=2; i<=5; i++) if (trim($i) !~ /^:?-+:?$/) reject("missing risk table separator")
        separator=1; return
      }
      if (trim($2) == "" || trim($4) == "") reject("risk and mitigation must not be empty")
      printf "%d\t%s\n", markdown_row, trim($5)
      risks++
    }
    { markdown_rows[NR] = $0 }
    END {
      for (markdown_row = 1; markdown_row <= NR; markdown_row++) {
        $0 = markdown_rows[markdown_row]
        sub(/\r$/, "")
        if (!markdown_example($0)) risk_record()
      }
      if (!bad && !risks) {
        printf "01-plano.md:%d: missing risk rows or explicit no-risks declaration\n", (section ? section : 1) > "/dev/stderr"
        exit 1
      }
    }' "$dir/01-plano.md")" || return 1
  [ -n "$links" ] || return 0
  rows="$(rows_of "$dir/checkpoint.md")" || return 1
  local deferred='^adiado → [0123456789]{8}-[abcdefghijklmnopqrstuvwxyz0123456789-]+$'
  while IFS=$'\t' read -r line link; do
    [[ $link =~ $deferred ]] && continue
    matches=0; cell=''; linked_fields=0
    while IFS=$'\t' read -r nf id _ chk; do
      if [ "$id" = "$link" ]; then
        matches=$((matches + 1))
        linked_fields="$nf"
        [ "$nf" != 7 ] || cell="$chk"
      fi
    done <<< "$rows"
    if [ "$matches" -eq 1 ] && [ "$linked_fields" -gt 7 ]; then
      fail "01-plano.md:$line: checkpoint.md row $link has extra columns. Check cells cannot contain pipes, including escaped pipes"
      return 1
    fi
    if [ -z "$link" ] || [ "$matches" -ne 1 ] || ! red_cell "$cell" ||
       [ -z "$(red_norm "$RED_CMD")" ] || [ -z "$(red_norm "$RED_EXP")" ] ||
       ! bash -n -c "$RED_CMD" 2>/dev/null; then
      fail "01-plano.md:$line: link '${link:-<empty>}' must name exactly one increment with an executable Check or a concrete deferred mission"
      return 1
    fi
  done <<< "$links"
}

# The reviewer checks the input closure before trusting an opt-in declaration.
review_declaration() {
  local path="$1" id="$2" declarations
  declarations="$(awk -v id="$id" "$MARKDOWN_EXAMPLES_AWK"'
    { markdown_rows[NR] = $0 }
    END {
      for (markdown_row = 1; markdown_row <= NR; markdown_row++) {
        $0 = markdown_rows[markdown_row]
        if (!example_length && !example_comment && inline_close_row < markdown_row) {
          if ($0 == "<!-- sdd:review-inputs-v1 -->") { active=1; sections++; continue }
          if ($0 == "<!-- /sdd:review-inputs-v1 -->") { active=0; ends++; continue }
          if (active && /^sdd:review-inputs / && $2 == id) {
            matches++
            for (i=3; i<=NF; i++) printf "%s%s", (i == 3 ? "" : " "), $i
          }
        }
        markdown_example($0)
      }
      if (active || sections != 1 || ends != 1 || matches != 1) exit 1
    }' "$path")" || return 1
  [ -n "$declarations" ] && printf '%s\n' "$declarations"
}

review_file() {
  local file="$1" mode sum
  [ -f "$file" ] && [ ! -L "$file" ] || return 1
  mode="$(stat -c '%a' -- "$file")" || return 1
  sum="$(sha256sum < "$file")" || return 1
  printf '%s\t%s\t%s\n' "$file" "$mode" "${sum%% *}"
}

review_tracked_file() {
  local path="$1" tree mode blob work
  [[ "$path" =~ ^[a-zA-Z0-9_.-]+(/[a-zA-Z0-9_.-]+)*$ ]] || return 1
  case "/$path/" in */../*|*/./*|*/.git/*) return 1 ;; esac
  tree="$(git ls-tree HEAD -- "$path")" || return 1
  [[ "$tree" == *$'\t'"$path" ]] || return 1
  read -r mode _ blob _ <<< "$tree"
  case "$mode" in 100644|100755) ;; *) return 1 ;; esac
  [ -f "$path" ] && [ ! -L "$path" ] || return 1
  work="$(git hash-object --no-filters -- "$path")" || return 1
  [ "$work" = "$blob" ] || return 1
  if [ "$mode" = 100755 ]; then [ -x "$path" ] || return 1
  else [ ! -x "$path" ] || return 1
  fi
  review_file "$path"
}

review_context() {
  local state status
  [ -z "${BASH_ENV:-}${ENV:-}${LD_PRELOAD:-}${LD_LIBRARY_PATH:-}" ] || return 1
  [ -z "$(export -pf)" ] || return 1
  state="$(GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all)" || return 1
  [ -z "$state" ] || return 1
  # Opt-in checks are independent of runner logs and per-session coordination metadata.
  state="$(GIT_OPTIONAL_LOCKS=0 git status --porcelain --untracked-files=all --ignored -- \
    . ':(top,exclude).sdd/logs')" || return 1
  [ -z "$state" ] || return 1
  # Nor of how many Checks run at once, which changes when they run and not what they read.
  status="$(env -u OLDPWD -u SHLVL -u _ -u GIT_REFLOG_ACTION -u SDD_COORDINATION_ID -u SDD_TEST_JOBS -u SDD_TEST_SLOTS -0 | LC_ALL=C sort -z | sha256sum)" || return 1
  printf 'environment\t%s\n' "${status%% *}"
  git config --null --list | sha256sum || return 1
  uname -srm && date '+%F' && umask || return 1
  review_tracked_file .sdd/config.sh || return 1
  review_file "$SELF_PATH" && review_file "$ROOT/tests/isolate-git.sh" && review_file "$ROOT/tests/pool.sh" &&
    review_file "$ROOT/bin/sdd" && review_file "$ROOT/bin/sdd-coordination.py" || return 1
}

review_identity() (
  local top="$1" declaration="$2" cell="$3" input tool physical common
  local -a inputs=()
  CDPATH='' cd -- "$top" || return 1
  common="$(review_context)" || return 1
  read -ra inputs <<< "$declaration"
  printf '%s\n' "$common" "$declaration" "$cell"
  for input in bash git awk basename dirname env sort sha256sum stat date uname jq sed ls tail readlink; do
    tool="$(type -P "$input")" && physical="$(readlink -f -- "$tool")" &&
      printf '%s\t%s\n' "$input" "$tool" && review_file "$physical" || return 1
  done
  for input in "${inputs[@]}"; do
    case "$input" in
      @*)
        [[ "${input#@}" =~ ^[a-zA-Z0-9_.-]+$ ]] || return 1
        tool="$(type -P "${input#@}")" && physical="$(readlink -f -- "$tool")" &&
          printf '%s\t%s\n' "$input" "$tool" && review_file "$physical" || return 1 ;;
      *) review_tracked_file "$input" || return 1 ;;
    esac
  done
)

# Only the trusted reader chooses the base. A report edited after creation loses its evidence.
review_begin() {
  local top="$1" path="$2" mission="$3" line relative report review_file_path name n
  REVIEW_ROUND=1; REVIEW_PREVIOUS=''; REVIEW_REASON='full review'
  REVIEW_HEAD="$(git -C "$top" rev-parse --verify HEAD)" || REVIEW_HEAD=''
  for review_file_path in "${path%/*}"/40-review-r*.md; do
    name="${review_file_path##*/}"
    if [[ "$name" =~ ^40-review-r([1-9][0-9]{0,5})\.md$ ]]; then
      n="$((BASH_REMATCH[1] + 1))"
      if [ "$n" -gt "$REVIEW_ROUND" ]; then REVIEW_ROUND="$n"; fi
    fi
  done
  line="$(CDPATH='' cd -- "$top" && "$ROOT/bin/sdd" review-base "$mission" --checkpoint "$path" 2>/dev/null)" ||
    { REVIEW_REASON='review base unavailable'; return 0; }
  if [[ "$line" == 'full — '* ]]; then return 0; fi
  if [[ ! "$line" =~ ^base=([0-9a-f]{40}|[0-9a-f]{64})\ —\ (40-review-r[1-9][0-9]{0,5}\.md)\  ]]; then
    REVIEW_REASON='review base unavailable'; return 0
  fi
  REVIEW_BASE="${BASH_REMATCH[1]}"; REVIEW_REPORT="${BASH_REMATCH[2]}"
  REVIEW_REASON='no valid previous report'
  report="${path%/*}/$REVIEW_REPORT"
  relative="${report#"$top"/}"
  review_report_added "$top" "$relative" "$REVIEW_BASE" "$REVIEW_HEAD" || return 0
  REVIEW_PREVIOUS="$(git -C "$top" show "$REVIEW_HEAD:$relative")" || REVIEW_PREVIOUS=''
  [ "$(review_report_head "$top" <<< "$REVIEW_PREVIOUS")" = "$REVIEW_BASE" ] || REVIEW_PREVIOUS=''
}

review_record() {
  local mission="$1" id="$2" head="$3" round="$4" want="$5" identity="$6" manifest="$7" records
  [ -n "$want" ] || return 1
  records="$(awk "$MARKDOWN_EXAMPLES_AWK"'
    { markdown_rows[NR] = $0 }
    END {
      for (markdown_row = 1; markdown_row <= NR; markdown_row++) {
        $0 = markdown_rows[markdown_row]
        if (!example_length && !example_comment && inline_close_row < markdown_row) {
          if ($0 == "<!-- sdd:review-evidence-v1 -->") { active=1; sections++; continue }
          if ($0 == "<!-- /sdd:review-evidence-v1 -->") { active=0; ends++; continue }
          if (active && sub(/^<!-- sdd:check-evidence /, "") && sub(/ -->$/, "")) { print; continue }
        }
        if (active) exit 1
        markdown_example($0)
      }
      if (active || sections != 1 || ends != 1) exit 1
    }')" || return 1
  jq -ers --arg mission "$mission" --arg id "$id" --arg head "$head" --argjson round "$round" \
    --rawfile want <(printf '%s' "$want") --arg identity "$identity" \
    --rawfile inputs <(printf '%s' "$manifest") '
    select(all(.[]; type == "object")) |
    map(select(.id == $id)) | select(length == 1) | .[0] |
    select(.v == 1 and .mission == $mission and .head == $head and .round == $round and
           .rc == 0 and .want == $want and .got == $want) |
    if .identity != $identity or .inputs != $inputs then "changed"
    elif .decision == "executed" and (has("origin_head") or has("origin_round") or has("previous_head") | not)
    then "executed"
    elif .decision == "reused" and
        (.origin_head | type == "string" and test("^([0-9a-f]{40}|[0-9a-f]{64})$")) and
        (.previous_head | type == "string" and test("^([0-9a-f]{40}|[0-9a-f]{64})$")) and
        (.origin_round | type == "number" and floor == . and . >= 1 and . < $round)
    then [.decision, .origin_head, .origin_round, .previous_head] | @tsv
    else empty end' <<< "$records" 2>/dev/null
}

review_report_head() {
  local top="$1" ref
  ref="$(awk '
    NR == 1 && $0 == "---" { front=1; next }
    front && $0 == "---" { closed=1; exit }
    front && /^[ \t]*reviewed_head[ \t]*:/ {
      count++
      sub(/^[ \t]*reviewed_head[ \t]*:[ \t]*/, "")
      sub(/[ \t]*$/, "")
      head=$0
    }
    END { if (!closed || count != 1) exit 1; print head }
  ')" || return 1
  ref="${ref#[\"\']}"
  ref="${ref%[\"\']}"
  [[ "$ref" =~ ^[0-9a-f]{7,64}$ ]] || return 1
  git -C "$top" rev-parse -q --verify "$ref^{commit}"
}

# A chain step must already exist at the next reviewed head and have one unchanged addition.
review_report_added() {
  local top="$1" path="$2" head="$3" next="$4" commits added merges
  [ "$head" != "$next" ] && git -C "$top" merge-base --is-ancestor "$head" "$next" || return 1
  merges="$(git -C "$top" rev-list --merges -n 1 "$head..$next")" || return 1
  [ -z "$merges" ] || return 1
  commits="$(git -C "$top" log --full-history --format=%H "$head..$REVIEW_HEAD" -- "$path")" || return 1
  [[ "$commits" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]] || return 1
  added="$(git -C "$top" diff-tree --no-commit-id --name-only --diff-filter=A -r "$commits" -- "$path")" || return 1
  [ "$added" = "$path" ] && git -C "$top" merge-base --is-ancestor "$commits" "$next"
}

review_prior() {
  local top="$1" path="$2" mission="$3" id="$4" want="$5" identity="$6" manifest="$7"
  local record decision origin round previous report="$REVIEW_PREVIOUS" head="$REVIEW_BASE" next relative
  local n="${REVIEW_REPORT#40-review-r}"
  n="${n%.md}"
  REVIEW_REASON='no previous green evidence'
  [ "$n" -eq "$((REVIEW_ROUND - 1))" ] || return 1
  REVIEW_ORIGIN_HEAD=''; REVIEW_ORIGIN_ROUND=''
  while :; do
    record="$(review_record "$mission" "$id" "$head" "$n" "$want" "$identity" "$manifest" <<< "$report")" ||
      return 1
    IFS=$'\t' read -r decision origin round previous <<< "$record"
    case "$decision" in
      changed) REVIEW_REASON='inputs changed'; return 1 ;;
      executed)
        if [ -n "$REVIEW_ORIGIN_HEAD" ]; then
          [ "$head" = "$REVIEW_ORIGIN_HEAD" ] && [ "$n" = "$REVIEW_ORIGIN_ROUND" ] || return 1
        fi
        REVIEW_ORIGIN_HEAD="$head"; REVIEW_ORIGIN_ROUND="$n"
        REVIEW_REASON="green evidence from $REVIEW_REPORT at $REVIEW_BASE"
        return 0 ;;
      reused)
        if [ -n "$REVIEW_ORIGIN_HEAD" ]; then
          [ "$origin" = "$REVIEW_ORIGIN_HEAD" ] && [ "$round" = "$REVIEW_ORIGIN_ROUND" ] || return 1
        fi
        REVIEW_ORIGIN_HEAD="$origin"; REVIEW_ORIGIN_ROUND="$round" ;;
      *) return 1 ;;
    esac
    REVIEW_REASON='incomplete or divergent reuse chain'
    next="$head"; n=$((n - 1))
    relative="${path%/*}/40-review-r$n.md"; relative="${relative#"$top"/}"
    report="$(git -C "$top" show "$next:$relative" 2>/dev/null)" || return 1
    head="$(review_report_head "$top" <<< "$report")" || return 1
    [ "$head" = "$previous" ] || return 1
    review_report_added "$top" "$relative" "$head" "$next" || return 1
  done
}

review_emit() {
  local mission="$1" id="$2" decision="$3" reason="$4" identity="$5" want="$6" got="$7" rc="$8" manifest="$9" json
  if ! json="$(printf '%s\0' "$manifest" "$want" "$got" | jq -Rsc \
    --arg mission "$mission" --arg id "$id" --arg head "$REVIEW_HEAD" \
    --argjson round "$REVIEW_ROUND" --arg decision "$decision" --arg reason "$reason" \
    --arg identity "$identity" --argjson rc "$rc" \
    --arg previous_head "${REVIEW_BASE:-}" --arg origin_head "${REVIEW_ORIGIN_HEAD:-}" --argjson origin_round "${REVIEW_ORIGIN_ROUND:-0}" \
    'split("\u0000") as [$inputs, $want, $got] |
      {v: 1, $mission, $id, $head, $round, $decision, $reason, $identity, $inputs, $want, $got, $rc} +
      (if $decision == "reused" then {$previous_head, $origin_head, $origin_round} else {} end)')"; then
    printf 'Check %s: could not record review evidence\n' "$id" >&2
    return 1
  fi
  printf '  %s %s: %s\n<!-- sdd:check-evidence %s -->\n' "$id" "$decision" "$reason" "$json"
}

# review_decide — whether a previous round already answers the Check of this row. Reads and writes the
# locals of red_one: declaration, identity, manifest, reason, reused. rc 1 when HEAD moved under it.
review_decide() {
  local measured_manifest
  reused=0; declaration=''; identity=''; manifest=''; reason='input coverage not verified by reviewer'
  [ "${verified%%:*}" = "$REVIEW_HEAD" ] && [[ ",${verified#*:}," == *",$id,"* ]] || return 0
  reason='no eligible declaration'
  declaration="$(review_declaration "$path" "$id")" || return 0
  reason='inputs or environment unverified'
  manifest="$(review_identity "$top" "$declaration" "$chk")" || { manifest=''; return 0; }
  identity="$(printf '%s\n' "$manifest" | sha256sum)"
  identity="${identity%% *}"
  if [ -n "$REVIEW_PREVIOUS" ] &&
     review_prior "$top" "$path" "$mission" "$id" "$want" "$identity" "$manifest"; then
    if measured_manifest="$(review_identity "$top" "$declaration" "$chk")" &&
       [ "$measured_manifest" = "$manifest" ]; then
      [ "$(git -C "$top" rev-parse --verify HEAD)" = "$REVIEW_HEAD" ] || return 1
      reused=1
    else
      identity=''; manifest=''
      REVIEW_REASON='inputs changed before reuse'
    fi
  fi
  reason="$REVIEW_REASON"
}

red_named() { # whether --only names the row red_one is on, compared whole
  local i
  for i in "${named[@]}"; do [ "$i" != "$id" ] || return 0; done
  return 1
}

red_run() { # red_run <command> — the one way a Check is run: from the root, stdout alone, no stdin
  CDPATH='' cd -- "$top" && bash -c "$1" 2>/dev/null < /dev/null
}

red_same_repo() { # red_same_repo <dir> <dir> — a linked worktree is the same repository
  local a b
  a="$(git -C "$1" rev-parse --git-common-dir 2>/dev/null)" && a="$(CDPATH='' cd -- "$1" && CDPATH='' cd -- "$a" && pwd -P)" &&
    b="$(git -C "$2" rev-parse --git-common-dir 2>/dev/null)" && b="$(CDPATH='' cd -- "$2" && CDPATH='' cd -- "$b" && pwd -P)" &&
    [ "$a" = "$b" ]
}

# red_tree — what a Check beside another may have read. DECLARED LIMIT: an ignored file, and the
# content of an untracked one, change without it noticing.
red_tree() {
  GIT_OPTIONAL_LOCKS=0 git -C "$top" rev-parse HEAD 2>/dev/null
  GIT_OPTIONAL_LOCKS=0 git -C "$top" status --porcelain --untracked-files=all
  GIT_OPTIONAL_LOCKS=0 git -C "$top" diff HEAD 2>/dev/null | sha256sum
}

# red_asks <command> — publishes in RED_ASKS the sensors a Check starts with, one or several in a row:
# `o=$(bash tests/check-worker.sh 2>&1); …`. One run of each can then answer every Check that asks for
# it. The form is closed on purpose: a `cd`, a variable or an option in front is another run, and a
# Check that names the same sensor twice compares two runs, so it asks for none. DECLARED LIMIT: a
# variable of one letter exported by the caller would reach the second sensor of a row.
SENSOR_RE='^[a-z]=\$\((bash (tests/check-[a-z0-9-]+\.sh)( 2>&1| 2>/dev/null)?)\)( &&|;) (.*)$'
red_asks() {
  local script
  RED_ASKS=(); RED_TAIL="$1"
  while [[ "$RED_TAIL" =~ $SENSOR_RE ]]; do
    RED_ASKS+=("${BASH_REMATCH[1]}"); script="${BASH_REMATCH[2]}"; RED_TAIL="${BASH_REMATCH[5]}"
    if [[ "$RED_TAIL" == *"$script"* ]]; then RED_ASKS=(); return 0; fi
  done
}

# red_wave <key>… — runs the commands of `jobs` under those keys, side by side when the pool has more
# than one slot, and leaves <key>.out and <key>.rc in $dir.
red_wave() {
  local key POOL_FD=''
  POOL_PIDS=()
  for key in "$@"; do
    if [ "$POOL_JOBS" -gt 1 ]; then pool_take; fi
    (
      pool_child
      out="$(if [ -n "$POOL_FD" ]; then exec {POOL_FD}>&-; fi; red_run "${jobs[$key]}")"; rc=$?
      printf '%s\n' "$out" > "$dir/$key.out" && echo "$rc" > "$dir/$key.rc"
    ) &
    POOL_PIDS+=("$!")
    if [ -n "$POOL_FD" ]; then exec {POOL_FD}>&-; else wait "$!"; fi
  done
  wait ${POOL_PIDS[@]+"${POOL_PIDS[@]}"}
}

# suite_ranges <run-all.sh> <log> — path, inclusive range and serial start flag per usable step.
# A literal prologue and plain sensor calls prove a generic prefix. The kit has a separate,
# audited prefix: the two syntax checks read files, then the checkpoint sensor runs in serial.
# Verify the dispatcher and both sourced helpers as a unit. An edit requires auditing the prefix
# before refreshing these checksums, since setup can change sensor inputs without a log header.
# Use the full ANSI header, as killer_of does in the mutation catalogue.
suite_ranges() {
  local preflight=0
  if (CDPATH='' cd -- "${1%/*}" && sha256sum --check --status 2>/dev/null <<'EOF'
4d68fe7a84f8cd23b05992262f3d209b80791401372ed277a4fe83fd73f14413  run-all.sh
b5f105934d9d0cdc567cce9ed686b49bffaefee9a589cdbd8d088aff0661a36b  pool.sh
f7954b0584a924314f0e4a855b2e20b66b5d49bcd0ded7a45654cffbcbcaa1c4  isolate-git.sh
EOF
  ); then
    preflight=2
  fi
  awk -v esc=$'\033' -v quote="'" -v preflight="$preflight" '
    BEGIN {
      prefix = esc "[1m▸ "; suffix = esc "[0m"
      green = esc "[32m" esc "[1msuite green" suffix
      prologue["set -euo pipefail"] = 1
      prologue["ROOT=\"$PWD\""] = 1
      prologue["echo \"sdd:suite-order-v1 serial\""] = 1
      prologue["run() { printf \"\\n\\033[1m▸ %s\\033[0m\\n\" \"$1\"; bash \"$2\"; }"] = 1
      footer_format = "\\n\\033[32m\\033[1msuite green\\033[0m\\n"
      footer["printf \"" footer_format "\""] = 1
      footer["printf " quote footer_format quote] = 1
      footer["printf \"\\nsuite green\\n\""] = 1
    }
    FILENAME == ARGV[1] {
      if ($0 ~ /^[ \t]*(#|$)/) next
      plain = ($0 ~ /^[ \t]*run "[^"$`\\]+" "\$ROOT\/tests\/check-[a-z0-9-]+\.sh"[ \t]*$/)
      # An unknown command can both change later inputs and add output to the open slice.
      # A literal verdict is safe only as the final command.
      if (after_footer || (!plain && (steps || !prologue[$0]) && !($0 in footer))) {
        delete sensors[steps]
        unproven = 1
      }
      after_footer = ($0 in footer)
      if (match($0, /(^[ \t]*|[|][|][ \t]*|&&[ \t]*)run "[^"]+"/)) {
        step = substr($0, RSTART, RLENGTH)
        sub(/^.*run "/, "", step); sub(/"$/, "", step)
        order[++steps] = step
        declared[step]++
        if ((!unproven && plain) || (preflight && steps == preflight + 1)) {
          sensor = $0
          sub(/^.*"\$ROOT\//, "", sensor); sub(/"[ \t]*$/, "", sensor)
          sensors[steps] = sensor
          occurrences[sensor]++
        }
      }
      next
    }
    {
      last = $0
      if (previous == "" && $0 == "sdd:suite-order-v1 serial") serial = 1
      if (index($0, prefix) != 1 || substr($0, length($0) - length(suffix) + 1) != suffix ||
          length($0) <= length(prefix) + length(suffix)) next
      step = substr($0, length(prefix) + 1, length($0) - length(prefix) - length(suffix))
      seen[step]++
      following[previous] = step
      end[previous] = FNR - 1
      start[step] = FNR + 1
      previous = step
    }
    END {
      if (last != green && last != "suite green") exit 1
      end[previous] = FNR - 1
      before = ""
      for (i = 1; i <= preflight; i++) {
        step = order[i]
        if (following[before] != step || seen[step] != 1) serial = 0
        before = step
      }
      for (i = 1; i <= steps; i++) {
        step = order[i]; sensor = sensors[i]
        if (!sensor || occurrences[sensor] != 1 || declared[step] != 1 || seen[step] != 1) continue
        if (i < steps) {
          next_step = order[i + 1]
          if (following[step] != next_step || seen[next_step] != 1) continue
        } else if (step != previous) continue
        printf "%s\t%d\t%d\t%d\n", sensor, start[step], end[step], (serial && i == preflight + 1 && following[before] == step)
      }
    }' "$1" "$2"
}

# Admit only counts of captured output with anchored literal patterns. A double-quoted pattern
# may end in a dollar anchor but cannot expand anything.
suite_count_tail() {
  local tail="$1"
  local single="'\\^[^']*'" double='"\^[^"$`\\]*\$?"'
  local source='<<< "\$[a-z]"'
  local count="grep -c ($single|$double) $source"
  local assign="^[a-z]=\\\$\\($count\\); (.*)$"
  local echo_counts='^echo "\$[a-z]( \$[a-z])*"$'
  while [[ "$tail" =~ $assign ]]; do
    tail="${BASH_REMATCH[2]}"
  done
  [[ "$tail" =~ ^$count$ || "$tail" =~ $echo_counts ]]
}

# Evaluate projections before scheduling live Checks. Only matching results are kept, so
# divergent projections can share a live sensor run with the other rows that need it.
red_suite() {
  local ranges dirt script first last nf id st chk n=0 cmd sensor key replay cleanup
  local starts_suite serial_start='' previous_last out rc got
  local -A available=() sliced=()
  [[ "$suite_log" == /* ]] || suite_log="$PWD/$suite_log"
  [ -f "$suite_log" ] && [ -r "$suite_log" ] && [ -f "$suite_log.head" ] || return 0
  suite_head="$(git -C "$top" rev-parse --verify HEAD 2>/dev/null)" || return 0
  [ "$(cat -- "$suite_log.head" 2>/dev/null)" = "$suite_head tests/run-all.sh" ] || return 0
  dirt="$(GIT_OPTIONAL_LOCKS=0 git -C "$top" status --porcelain --untracked-files=all --ignore-submodules=none)" || return 0
  [ -z "$dirt" ] || return 0
  [ -f "$top/tests/run-all.sh" ] || return 0
  ranges="$(suite_ranges "$top/tests/run-all.sh" "$suite_log")" || return 0
  [ -n "$ranges" ] || return 0
  suite_dir="$(mktemp -d "${TMPDIR:-/tmp}/sdd-suite-checks-XXXXXX")" || return 0
  printf -v cleanup 'rm -rf -- %q' "$suite_dir"
  # Capture the path before the function's locals go out of scope.
  # shellcheck disable=SC2064
  trap "$cleanup" EXIT
  suite_dir="$(realpath -e -- "$suite_dir")" || return 0
  while IFS=$'\t' read -r script first last starts_suite; do
    available["$script"]="$first,$last"
    if [ "$starts_suite" = 1 ]; then serial_start="$script"; fi
  done <<< "$ranges"
  while IFS=$'\t' read -r nf id st chk; do
    [ "${nf:-0}" -eq 7 ] && [ "$st" = "done" ] || continue
    n=$((n + 1))
    red_cell "$chk" || continue
    red_asks "$RED_CMD"
    [ "${#RED_ASKS[@]}" -gt 0 ] && suite_count_tail "$RED_TAIL" || continue
    # A preceding or concurrent suite step can change the inputs of even a single capture.
    [ "${RED_ASKS[0]}" = "bash $serial_start 2>&1" ] || continue
    cmd="$RED_CMD"; previous_last=''
    for sensor in "${RED_ASKS[@]}"; do
      key="${sensor#bash }"; script="${key% 2>&1}"
      if [ "$key" = "$script" ] || [ -z "${available[$script]:-}" ]; then continue 2; fi
      first="${available[$script]%,*}"; last="${available[$script]#*,}"
      if [ -n "$previous_last" ] && (( first != previous_last + 2 )); then continue 2; fi
      previous_last="$last"
      key="${script##*/}"
      if [ -z "${sliced[$key]:-}" ]; then
        : > "$suite_dir/$key" || continue 2
        if [ "$first" -le "$last" ]; then
          sed -n "${first},${last}p" -- "$suite_log" > "$suite_dir/$key" || continue 2
        fi
        sliced[$key]=1
      fi
      printf -v replay 'cat -- %q' "$suite_dir/$key"
      cmd=${cmd/"\$($sensor)"/"\$($replay)"}
    done
    out="$(red_run "$cmd")"; rc=$?
    got="$(red_norm "$out")"
    [ -n "$got" ] && [ "$got" = "$(red_norm "$RED_EXP")" ] || continue
    SUITE_OUT[n]="$out"; SUITE_RC[n]="$rc"
  done <<< "$rows"
}

# red_beside — runs beforehand every Check the loop of red_one will ask for, and leaves the answers in
# arrays by row number; the loop goes on deciding, judging and printing in table order. A row this pass
# leaves out is a row the loop runs itself. Two things save time here: Checks run side by side, and in
# --green one run of a sensor answers every Check that starts with it (red_asks), in this call alone and
# over a tree with nothing uncommitted. With one slot only the second is left, and every Check still
# runs here: one left to the loop would run after the shared answers and outside the look at the tree.
# In a review the evidence is decided here, before anything runs, because an identity taken after the
# Check would not see what the Check changed.
# A Check whose subshell died has no answer, nor has one whose sensor died: empty output and rc 137,
# which no mode reads as green.
red_beside() {
  local nf id st chk want declaration identity manifest reason reused n=0 dir before sensor key replay
  local -a cells=() sensors=() first=() second=()
  local -A asked=() numbered=() jobs=()
  if [ "$POOL_JOBS" -le 1 ] && [ "$mode" != green ]; then return 0; fi
  before="$(red_tree)"
  while IFS=$'\t' read -r nf id st chk; do
    [ "${nf:-0}" -eq 7 ] && [ "$st" = "$target" ] || continue
    n=$((n + 1))
    [ -z "${SUITE_RC[n]:-}" ] || continue
    if [ "$mode" = only ]; then red_named || continue; fi
    red_cell "$chk" || continue
    if [ -n "$mission" ]; then
      want="$(red_norm "$RED_EXP")"
      review_decide || true   # HEAD moved: red_tree says so below, and the loop of red_one before it
      DECIDED[n]=$reused; DECLARED[n]="$declaration"; IDENTITY[n]="$identity"
      MANIFEST[n]="$manifest"; REASON[n]="$reason"
      ORIGIN[n]="${REVIEW_ORIGIN_HEAD:-}:${REVIEW_ORIGIN_ROUND:-}"
      [ "$reused" = 0 ] || continue
    fi
    cells[n]="$RED_CMD"
    if [ "$mode" != green ]; then continue; fi
    red_asks "$RED_CMD"
    for sensor in ${RED_ASKS[@]+"${RED_ASKS[@]}"}; do
      if [ -z "${asked[$sensor]:-}" ]; then numbered[$sensor]="${#sensors[@]}"; sensors+=("$sensor"); asked[$sensor]="$id"
      else asked[$sensor]+=", $id"; fi
    done
  done <<< "$rows"
  if [[ "${asked[*]:-}" == *', '* ]] && [ -n "$(GIT_OPTIONAL_LOCKS=0 git -C "$top" status --porcelain --untracked-files=all)" ]; then
    printf '  (something is not committed, so each Check runs its own sensor)\n' >&2
    sensors=(); asked=()
  fi
  # With one slot and nothing to share, every row is left to the loop, which goes in table order and
  # decides the evidence there: the Checks before a row may change its inputs.
  if [ "$POOL_JOBS" -le 1 ] && [[ "${asked[*]:-}" != *', '* ]]; then DECIDED=(); return 0; fi
  # What runs first: the sensors, and beside them the Checks that start with none.
  for key in ${sensors[@]+"${!sensors[@]}"}; do jobs[sensor$key]="${sensors[key]}"; first+=("sensor$key"); done
  for n in ${cells[@]+"${!cells[@]}"}; do
    red_asks "${cells[n]}"
    if [ "${#sensors[@]}" -gt 0 ] && [ "${#RED_ASKS[@]}" -gt 0 ]; then second+=("$n")
    else jobs[$n]="${cells[n]}"; first+=("$n"); fi
  done
  if [ "${#cells[@]}" -le 1 ] || ! dir="$(mktemp -d "${TMPDIR:-/tmp}/sdd-checks-XXXXXX")"; then
    DECIDED=()
    return 0
  fi
  trap 'pool_stop; rm -rf "$dir"; exit 130' INT
  trap 'pool_stop; rm -rf "$dir"; exit 143' TERM HUP
  red_wave "${first[@]}"
  # Each Check that starts with a sensor now reads what the one run of it said, and its rc.
  for n in ${second[@]+"${second[@]}"}; do
    red_asks "${cells[n]}"; jobs[$n]="${cells[n]}"
    for sensor in "${RED_ASKS[@]}"; do
      key="${numbered[$sensor]}"
      if [ ! -s "$dir/sensor$key.rc" ]; then unset "jobs[$n]"; break; fi
      printf -v replay 'cat %q; exit %s' "$dir/sensor$key.out" "$(cat "$dir/sensor$key.rc")"
      jobs[$n]=${jobs[$n]/"\$($sensor)"/"\$($replay)"}
    done
  done
  first=()
  for n in ${second[@]+"${second[@]}"}; do if [ -n "${jobs[$n]:-}" ]; then first+=("$n"); fi; done
  red_wave ${first[@]+"${first[@]}"}
  for n in "${!cells[@]}"; do
    BESIDE_OUT[n]=''; BESIDE_RC[n]=137
    if [ -s "$dir/$n.rc" ]; then BESIDE_OUT[n]="$(cat "$dir/$n.out")"; BESIDE_RC[n]="$(cat "$dir/$n.rc")"; fi
  done
  trap - INT TERM HUP
  rm -rf "$dir"
  if [ "$(red_tree)" != "$before" ]; then
    fail "$label: the tree or HEAD changed while Checks ran side by side or shared a sensor, so no answer of theirs counts — run again, with SDD_TEST_JOBS=1 if a Check writes to the tree"
    return 1
  fi
  for sensor in ${sensors[@]+"${sensors[@]}"}; do
    if [[ "${asked[$sensor]}" == *', '* ]]; then printf '  one run of %s answers %s\n' "${sensor#bash }" "${asked[$sensor]}"; fi
  done
}

# red_one <checkpoint> [whole | list | only <id>[,<id>…]] — 0 every pending Check is red at HEAD (or
# listed, or the named ones red); 1 one is not; 93/94/95. The mode comes from red_args, which owns the
# argument grammar. `list` runs nothing; `only` runs the named Checks and ends with a line of its own,
# because `every one red at HEAD` is what the acceptance and PLAN-AUTO read, and a partial measure
# must never print it — not even when the list names every pending row.
# `green` is selected only by --green and verifies completed Checks under the same stdout contract.
red_one() {
  local path="${1-}" mode="${2-whole}" ids="${3-}" label top rows nf id st chk out rc got want
  local mission="${4-}" verified="${5-}" declaration manifest measured_manifest identity reason
  local REVIEW_HEAD REVIEW_ROUND REVIEW_REPORT REVIEW_BASE REVIEW_PREVIOUS REVIEW_REASON
  local REVIEW_ORIGIN_HEAD REVIEW_ORIGIN_ROUND
  local suite_log="${6-}" suite_head suite_dir='' sensor decision
  local -A SUITE_ASKED=()
  local n=0 k=0 bad=0 i p hit target=pending option=--red shown reused=0
  local -a named=() pend=() DECIDED=() DECLARED=() IDENTITY=() MANIFEST=() REASON=() ORIGIN=()
  local -a BESIDE_OUT=() BESIDE_RC=() SUITE_OUT=() SUITE_RC=()
  if [ -z "$path" ] || [ ! -r "$path" ]; then
    fail "checkpoint not readable: ${path:-<none>}"
    return 94
  fi
  label="$(basename -- "$path")"
  if [ "$mode" = green ]; then target='done'; option=--green; fi
  # The root is the checkpoint's repository, never the cwd — the same resolution as rule 5.
  top="$(git -C "$(dirname -- "$path")" rev-parse --show-toplevel 2>/dev/null)" || top=''
  if [ -z "$top" ]; then
    fail "$label is not inside a git work tree — $option runs each Check from the root of the checkpoint's repository, and there is none"
    return 95
  fi
  if [ "$mode" = green ]; then check_one "$path" >/dev/null || return $?; fi
  rows="$(rows_of "$path")" || return 1
  if [ "$mode" = green ]; then
    while IFS=$'\t' read -r nf id st chk; do
      [ -n "$nf" ] || continue
      case "$st" in
        pending|doing|blocked) ;;
        done)
          if ! red_cell "$chk"; then
            fail "$label: $id has a Check outside the strict form \`command\` → \`expected\` — no Check was run"
            bad=1
          fi ;;
        *) fail "$label: $id has invalid status '$st' — no Check was run"; bad=1 ;;
      esac
    done <<< "$rows"
    [ "$bad" -eq 0 ] || return 1
    if [ -n "$mission" ]; then
      path="$(realpath -e -- "$path")" || return 1
      review_begin "$top" "$path" "$mission"
    fi
  fi
  # --only checks its ids against the pending rows BEFORE any Check runs: an id that names no pending
  # row is a typo or a closed increment, and running the others first would open the very windows
  # the relay reached for --only to spare. Each id is compared WHOLE, as an element of an array and
  # never as a piece of a joined string: an id with a comma in it (`I1,I2`) is then a row no --only
  # list can name, and the selector below reads the same array (CodeRabbit on #456).
  if [ "$mode" = only ]; then
    while IFS=$'\t' read -r nf id st chk; do
      if [ -n "$nf" ] && [ "$nf" -eq 7 ] && [ "$st" = pending ]; then pend+=("$id"); fi
    done <<< "$rows"
    if [ "${#pend[@]}" -eq 0 ]; then
      fail "$label has no pending row — --red measured nothing"
      return 93
    fi
    IFS=, read -ra named <<< "$ids"
    for i in "${named[@]}"; do
      hit=0
      for p in "${pend[@]}"; do [ "$p" = "$i" ] && { hit=1; break; }; done
      if [ "$hit" -eq 0 ]; then
        fail "$label: --red --only names $i, which is not a pending row — no Check was run"
        bad=$((bad + 1))
      fi
    done
    [ "$bad" -eq 0 ] || return 1
  fi
  if [ -n "$suite_log" ]; then red_suite; fi
  # Side by side unasked only in the kit's own repository, whose Checks are sensors with fixtures of
  # their own. The Checks of another project may share a database, a port or a build folder.
  if [ "$mode" != list ] && { [ -n "${SDD_TEST_JOBS:-}" ] || red_same_repo "$top" "$ROOT"; }; then
    pool_init || return 96
    # Asked for one at a time, each Check runs whole and by itself, as the table says.
    if [ "${SDD_TEST_JOBS:-}" != 1 ]; then red_beside || return 1; fi
  fi
  while IFS=$'\t' read -r nf id st chk; do
    [ -n "$nf" ] || continue
    if [ "$nf" -eq 0 ]; then
      fail "$label: row $id has no leading '|' — --red refuses the row a reader of '|'-led lines would skip; run --check first"
      bad=$((bad + 1)); continue
    fi
    if [ "$nf" -lt 6 ]; then
      fail "$label: row $id has fewer than five cells — --red refuses the row a reader of six fields would skip; run --check first"
      bad=$((bad + 1)); continue
    fi
    if [ "$nf" -ne 7 ]; then
      fail "$label: row $id splits into $((nf - 2)) column(s) — --red cannot tell its Status from its Check; run --check first"
      bad=$((bad + 1)); continue
    fi
    [ "$st" = "$target" ] || continue
    n=$((n + 1))
    if [ "$mode" = only ]; then
      red_named || continue
      k=$((k + 1))
    fi
    if ! red_cell "$chk"; then
      fail "$label: $id has a Check outside the strict form \`command\` → \`expected\` — --red cannot run it, so nothing says it is red"
      bad=$((bad + 1)); continue
    fi
    # printf and never pass: a listed command is not a verdict, and must not wear the ok prefix a
    # mission Check anchors on.
    if [ "$mode" = list ]; then
      printf '  %s  %s\n' "$id" "$RED_CMD"
      continue
    fi
    want="$(red_norm "$RED_EXP")"
    if [ -n "$mission" ]; then
      if [ -n "${DECIDED[n]:-}" ]; then
        reused="${DECIDED[n]}"; declaration="${DECLARED[n]}"; identity="${IDENTITY[n]}"
        manifest="${MANIFEST[n]}"; reason="${REASON[n]}"
        REVIEW_ORIGIN_HEAD="${ORIGIN[n]%:*}"; REVIEW_ORIGIN_ROUND="${ORIGIN[n]#*:}"
      elif ! review_decide; then
        fail "$label: HEAD changed before reusing evidence for $id"
        return 1
      fi
      if [ "$reused" = 1 ]; then
        review_emit "$mission" "$id" reused "$reason" "$identity" "$want" "$want" 0 "$manifest" || return 1
        continue
      fi
    fi
    decision=executed
    if [ -n "${SUITE_RC[n]:-}" ]; then
      out="${SUITE_OUT[n]}"; rc="${SUITE_RC[n]}"
      decision=suite; reason="suite at $suite_head, $suite_log"; identity=''; manifest=''
      red_asks "$RED_CMD"
      for sensor in "${RED_ASKS[@]}"; do
        SUITE_ASKED[$sensor]="${SUITE_ASKED[$sensor]:+${SUITE_ASKED[$sensor]}, }$id"
      done
    fi
    if [ "$decision" = executed ]; then
      if [ -n "${BESIDE_RC[n]:-}" ]; then out="${BESIDE_OUT[n]}"; rc="${BESIDE_RC[n]}"
      else out="$(red_run "$RED_CMD")"; rc=$?; fi
    fi
    got="$(red_norm "$out")"
    if [ -n "$mission" ]; then
      # Decide eligibility before serialization can normalize distinct bytes to the same text.
      if [ -z "$got" ] || [ "$got" != "$want" ] ||
         { [ -n "$identity" ] &&
           { ! measured_manifest="$(review_identity "$top" "$declaration" "$chk")" ||
             [ "$measured_manifest" != "$manifest" ]; }; }; then
        identity=''; manifest=''
      fi
      if [ "$(git -C "$top" rev-parse --verify HEAD)" != "$REVIEW_HEAD" ]; then
        fail "$label: HEAD changed while measuring $id"
        return 1
      fi
      review_emit "$mission" "$id" "$decision" "$reason" "$identity" "$want" "$got" "$rc" "$manifest" || return 1
    fi
    if [ "$mode" = green ]; then
      if [ -n "$got" ] && [ "$got" = "$want" ]; then
        pass "$label: $id is green (prints '$got', rc $rc)"
      else
        shown="'$got'"
        if [ -z "$got" ]; then shown='<empty stdout>'; fi
        fail "$label: $id: expected '$want', got $shown (rc $rc)"
        bad=1
      fi
    elif [ -z "$got" ]; then
      fail "$label: $id printed nothing (rc $rc) — a Check has to print a value before the work exists, or its red cannot be written down as the before"
      bad=$((bad + 1))
    elif [ "$got" = "$want" ]; then
      fail "$label: $id is already green at HEAD — its Check prints '$got' before the increment exists, so it cannot tell done from not done"
      bad=$((bad + 1))
    else
      pass "$label: $id is red at HEAD (prints '$got', wants '$want')"
    fi
  done <<< "$rows"
  for sensor in ${SUITE_ASKED[@]+"${!SUITE_ASKED[@]}"}; do
    printf '  one run of %s answers %s (suite at %s, %s)\n' "${sensor#bash }" "${SUITE_ASKED[$sensor]}" "$suite_head" "$suite_log"
  done
  if [ "$n" -eq 0 ]; then
    fail "$label has no $target row — $option measured nothing"
    return 93
  fi
  [ "$bad" -eq 0 ] || return 1
  case "$mode" in
    green) pass "$label: $n done Check(s), every one green" ;;
    list) pass "$label: $n pending Check(s) listed, none run" ;;
    only) pass "$label: $k of $n pending Check(s) run, each red at HEAD; $((n - k)) not run — a partial measure" ;;
    *)    pass "$label: $n pending Check(s), every one red at HEAD" ;;
  esac
  return 0
}

# red_args --red <checkpoint> [--list | --only <id>[,<id>…]] — the argument grammar of --red, in one
# place. Two arguments are the whole run, unchanged. Anything else after the checkpoint is an unknown
# option, rc 96, as everywhere in this file: before the modes existed it was ignored, so a typo ran
# every Check. An empty list, an empty id in it and a missing list are one case, rc 96 too. So is a
# list with a space or a line break in it: red_one splits the list with `read`, which stops at the
# first line, and matches the run against the whole string, so `I1\nI2` ran 0 Checks and said ok
# (r1 of L2). The refusal does not echo the list, whose line break would split the message.
red_args() {
  local path="${2-}"
  case "$#" in 1|2) red_one "$path"; return $? ;; esac
  case "$3" in
    --list)
      if [ "$#" -ne 3 ]; then
        fail "unknown option after --red <checkpoint> --list: $4 (see the usage header)"
        return 96
      fi
      red_one "$path" list; return $? ;;
    --only)
      if [ "$#" -gt 4 ]; then
        fail "unknown option after --red <checkpoint> --only <ids>: $5 (see the usage header)"
        return 96
      fi
      case "${4-}" in
        -*) fail "unknown option after --red <checkpoint> --only: $4 (see the usage header)"
            return 96 ;;
        ''|,*|*,|*,,*)
            fail "--red --only needs a list of ids, comma-separated and none of them empty: '${4-}'"
            return 96 ;;
        *[[:space:]]*)
            fail "--red --only takes one argument of ids split by commas, with no space or line break in it"
            return 96 ;;
      esac
      red_one "$path" only "$4"; return $? ;;
  esac
  fail "unknown option after --red <checkpoint>: $3 (see the usage header)"
  return 96
}

# --- selftest ----------------------------------------------------------------------------------
#
# Anti-vacuity for the sensor itself. Nothing outside covers this file: check-mutation.sh only
# sabotages bin/sdd, and run-all.sh skips this sensor under SDD_MUTANT (it reads docs/, which the
# mutation sandbox does not copy). Every probe drives the real --check or --scan path in a CHILD
# PROCESS and asserts its own message, because rc 1 is shared by both violation causes and a probe
# reading the rc alone could not tell a column shift from a blind anchor.
PROBES=0
FAILS=0
SELFTEST_RC=0
# Tight, not a minimum with slack: at 27 against 28 real probes, deleting one probe left the count
# on the floor and the sabotage that named exactly that survived the adversarial pass. A floor one
# below the truth measures nothing it claims to.
PROBE_FLOOR=507

# FAILS is bumped by the assertions themselves, independently of fail_rc, and cross-checked at the
# end. A single rc setter is a single point of failure: neuter it and every failure prints and
# then exits 0.
fail_rc() { [ "$SELFTEST_RC" -eq 0 ] && SELFTEST_RC="$1"; return 0; }

# rule_ok <text> — the `ok    rule: ` line a probe group prints when none of its probes failed, and
# a count of them: a mission Check reads that line, and before the count deleting it left the
# selftest green (the sabotage pass of lote 8, 2026-10-15). Tight, like PROBE_FLOOR, and the same
# shape as rule_end in check-todo.sh.
RULE_LINES=0
RULE_FLOOR=25
rule_ok() { pass "rule: $1"; RULE_LINES=$((RULE_LINES + 1)); }

probe() { # probe <desc> <want_rc> <want_text|-> <target> [mode [arg…]]
  local desc="$1" want_rc="$2" want_txt="$3" target="$4" mode="${5---check}" out rc
  local -a extra=("${@:6}")
  PROBES=$((PROBES + 1))
  # `${extra[@]+…}`: bash 4.0-4.3 call an empty array unbound under `set -u` (issue #223).
  out="$( "$SELF_PATH" "$mode" "$target" ${extra[@]+"${extra[@]}"} 2>&1 )"; rc=$?
  if [ "$rc" -ne "$want_rc" ]; then
    printf 'SENSOR-BROKEN: %s — wanted rc %s, got %s\n%s\n' "$desc" "$want_rc" "$rc" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 90; return 0
  fi
  if [ "$want_txt" != '-' ] && ! grep -qF -- "$want_txt" <<< "$out"; then
    printf 'SENSOR-BROKEN: %s — rc was right but the message never said "%s"\n%s\n' \
      "$desc" "$want_txt" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 91; return 0
  fi
  return 0
}

# probe_on <desc> <want_rc> <how> <what> <target> <mode> [arg…] — the half probe() cannot say.
# probe() proves a text is PRESENT; this one asserts, on the same kind of child run and with the
# same accounting, one of: `line` (an exact whole line of the output), `last` (the last line,
# exactly), `absent` (the text appears nowhere), `ran` / `notran` (the witness file a fixture Check
# touches exists, or does not, after the run; removed before it, so an earlier run cannot answer).
probe_on() {
  local desc="$1" want_rc="$2" how="$3" what="$4" target="$5" mode="$6" out rc held=0
  shift 6
  PROBES=$((PROBES + 1))
  case "$how" in ran|notran) rm -f -- "$what" ;; esac
  out="$( "$SELF_PATH" "$mode" "$target" "$@" 2>&1 )"; rc=$?
  if [ "$rc" -ne "$want_rc" ]; then
    printf 'SENSOR-BROKEN: %s — wanted rc %s, got %s\n%s\n' "$desc" "$want_rc" "$rc" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 90; return 0
  fi
  case "$how" in
    line)   grep -qxF -- "$what" <<< "$out" && held=1 ;;
    last)   [ "${out##*$'\n'}" = "$what" ] && held=1 ;;
    absent) grep -qF -- "$what" <<< "$out" || held=1 ;;
    ran)    [ -e "$what" ] && held=1 ;;
    notran) [ -e "$what" ] || held=1 ;;
    *)      printf 'SENSOR-BROKEN: %s — probe_on has no assertion "%s"\n' "$desc" "$how" >&2
            FAILS=$((FAILS + 1)); fail_rc 90; return 0 ;;
  esac
  if [ "$held" -ne 1 ]; then
    printf 'SENSOR-BROKEN: %s — rc was right but "%s %s" did not hold\n%s\n' \
      "$desc" "$how" "$what" "$out" >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  fi
  return 0
}

# cp_head <file> <id> <check cell> — a one-row checkpoint fixture.
cp_head() {
  {
    printf '| ID | Incremento | Check (comando → esperado) | Status | Commit |\n'
    printf '|---|---|---|---|---|\n'
  } > "$1"
}

cp_row() { # cp_row <file> <id> <check cell> [status, default done]
  printf '| %s | slice | %s | %s | abc1234 |\n' "$2" "$3" "${4-done}" >> "$1"
}

# mg_merges <want rc> <text> — r2_merges's answer on one text. IN-PROCESS on purpose, like wd_tok:
# a `|` splits the row before rule 2 reads the cell (rule 1), so `2>|` and a `|` after the stdout's
# path reach r2_merges from no checkpoint today, and only a direct call shows whether they are read.
mg_merges() {
  local rc=0
  PROBES=$((PROBES + 1))
  r2_merges "$2" || rc=1
  [ "$rc" = "$1" ] && return 0
  printf 'SENSOR-BROKEN: r2_merges on "%s" — wanted rc %s, got %s\n' "$2" "$1" "$rc" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# wd_tok <text after the grep> <want> — the words r2_grep_at publishes, each as class[value|prefix]
# with R2_MARK shown as <M>, then the stdout mark, the herestring's name and the text from where the
# grep ends (R2_END, which the argv reader will skip to). IN-PROCESS on purpose,
# like the red_norm assertion below: the words are a contract the argv reader and the zero pair
# read (issue #270, #272), and until they do, a value no rule reads yet (an unescaped `\$` inside
# double quotes, the redirected stdout) reaches no verdict a child process could print.
wd_tok() {
  local got='' k t="grep$1"
  PROBES=$((PROBES + 1))
  r2_grep_at "$t" 4
  for k in ${R2_WV[@]+"${!R2_WV[@]}"}; do
    got+="${R2_WK[k]}[${R2_WV[k]//"$R2_MARK"/<M>}|${R2_WP[k]}]"
  done
  got+=" out=${R2_RDOUT-} hs=$R2_HS rest=${t:R2_END}"
  [ "$got" = "$2" ] && return 0
  printf 'SENSOR-BROKEN: the words of "grep%s" — wanted %s, got %s\n' "$1" "$2" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# gt_argv <text after the grep> <want> — what the argv reader publishes (R2_OPTS, each pattern as
# class[value] with R2_MARK shown as <M>, R2_PLIT) and r2_grep_anchored's rc. IN-PROCESS on purpose,
# like wd_tok: the identities and R2_PLIT are what the zero pair of issue #272 reads, and no verdict
# shows them yet.
gt_argv() {
  local got k rc=0 t="grep$1"
  PROBES=$((PROBES + 1))
  r2_grep_at "$t" 4
  r2_grep_anchored || rc=1
  got="opts=[${R2_OPTS-}] pats="
  for k in ${R2_PV[@]+"${!R2_PV[@]}"}; do
    got+="${R2_PK[k]}[${R2_PV[k]//"$R2_MARK"/<M>}]"
  done
  got+=" plit=${R2_PLIT-} rc=$rc"
  [ "$got" = "$2" ] && return 0
  printf 'SENSOR-BROKEN: the argv of "grep%s" — wanted %s, got %s\n' "$1" "$2" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# zr_opts <want> — the identities r2_counts_zero admits, each read beside `-c`, with a `lit`
# pattern, quiet words and the stdout left alone: every letter of the table, then every identity no
# letter spells, then the `?` of an argv that does not read. IN-PROCESS, like gt_argv: the list is
# one definition, and a child process shows only the identities its fixtures happen to write.
zr_opts() {
  local got='' id e k
  local -a all=()
  PROBES=$((PROBES + 1))
  for ((k = 0; k < ${#R2_SHORT_NONE}; k++)); do all+=("${R2_SHORT_NONE:k:1}"); done
  for ((k = 0; k < ${#R2_SHORT_ARG}; k++)); do all+=("${R2_SHORT_ARG:k:1}"); done
  for e in "${R2_LONG[@]}"; do
    id="${e##*:}"
    [ "${#id}" -gt 1 ] || continue
    case " ${all[*]} " in *" $id "*) ;; *) all+=("$id") ;; esac
  done
  all+=('?')
  for id in "${all[@]}"; do
    R2_OPTS=" c $id "; R2_PLIT=1; R2_RDOUT=0; R2_QUIET=1; R2_IN=hs; R2_STDIN=1
    if r2_counts_zero; then got+="${got:+ }$id"; fi
  done
  [ "$got" = "$1" ] && return 0
  printf 'SENSOR-BROKEN: the options a zero pair admits — wanted %s, got %s\n' "$1" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# zr_quiet <want> — the words r2_quiet admits out of ZR_QUIET_WORDS, each with the class r2_word
# gives it, shown as [word]. IN-PROCESS, like zr_opts: a backtick never reaches a word from a cell
# (it ends the code span), so only a direct call shows that a double-quoted one is refused, and the
# list reads every clause of the rule in one place (PR #274, round 3). The last word is a syntax
# error bash refuses to run; it is there because only the shape test of (c), and not r2_close, tells
# it from a capture.
ZR_QUIET_WORDS=(
  '3' 'if' '{a,b}' "'caso\$'" '$o' '"$o"' '$(bash t.sh 2>&1)'
  '"`echo 0`"' '>(echo 0)' '<(echo 0)' '$(echo 0 >/proc/$$/fd/1)' '${y:-0}' 'a$(echo 0)'
  '$(a)$(b)' '$((1+2))' '"$(echo 0)"' '$(cat <(echo 0))' '$(tee >(cat))' '$o$(echo 0)'
  '$(echo 0)$o' '"$o' 'a$(echo 0))'
)
zr_quiet() {
  local got='' w
  PROBES=$((PROBES + 1))
  for w in "${ZR_QUIET_WORDS[@]}"; do
    r2_word "$w" 0
    if r2_quiet "$w" "$R2_W_K"; then got+="[$w]"; fi
  done
  [ "$got" = "$1" ] && return 0
  printf 'SENSOR-BROKEN: the words r2_quiet admits — wanted %s, got %s\n' "$1" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# zr_rule2 <want> <cell> — rule 2's verdict on one cell that follows its capture, `<anchored> of
# <greps>` as the FAIL message writes it. IN-PROCESS on purpose, like mg_merges: a `|` splits the
# row before rule 2 reads the cell (rule 1), so a `||` reaches the zero pair from no checkpoint
# today, and only a direct call shows whether it is read as the end of a command (PR #274, round 2).
zr_rule2() {
  local got
  PROBES=$((PROBES + 1))
  rule2 "$2"
  got="$R2_A of $R2_G"
  [ "$R2_STRICT" -eq 0 ] || got='the cell rule'
  [ "$got" = "$1" ] && return 0
  printf 'SENSOR-BROKEN: rule 2 on "%s" — wanted %s, got %s\n' "$2" "$1" "$got" >&2
  FAILS=$((FAILS + 1)); fail_rc 91
}

# pipe_banner — the `|` ban in the shape both real documents write it: the mechanism that cannot
# read the GFM escape, and the escape itself. A function rather than a literal in each fixture, so
# the probes that isolate ONE half can be written by leaving one call out instead of by hand.
pipe_banner() {
  printf 'Never a `|` in the Check cell, not even escaped as `\\|` — the runner parses the table\n'
  printf "with a raw awk -F'|' that does not know the GFM escape.\n"
}

# A tree that satisfies every floor, so the probes can degrade ONE thing at a time and read the
# difference. 5 checkpoints, 21 rows, 4 of them under the anchor rule.
build_tree() { # build_tree <root>
  local root="$1" m i f
  mkdir -p "$root/templates" "$root/agents"
  for m in m1 m2 m3 m4; do mkdir -p "$root/docs/handoffs/$m"; done

  f="$root/docs/handoffs/m1/checkpoint.md"; cp_head "$f"
  cp_row "$f" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '${OK_ANCHOR}alpha holds' <<< \"\$o\"\` → \`1\`"
  cp_row "$f" I2 "\`o=\$(bash tests/check-b.sh 2>&1); grep -c '${OK_ANCHOR}beta holds' <<< \"\$o\"\` → \`1\`"
  cp_row "$f" I3 "\`bash tests/check-c.sh >/dev/null 2>&1; echo \$?\` → \`0\`"
  cp_row "$f" I4 "\`grep -c foo bin/sdd\` → \`0\`"
  cp_row "$f" I5 "\`bash tests/run-all.sh\` → verde"

  f="$root/docs/handoffs/m2/checkpoint.md"; cp_head "$f"
  cp_row "$f" I1 "\`o=\$(bash tests/check-d.sh 2>&1); grep -c '${OK_ANCHOR}gamma holds' <<< \"\$o\"\` → \`1\`"
  for i in 2 3 4 5 6; do cp_row "$f" "I$i" "\`bash tests/run-all.sh\` → verde"; done

  f="$root/docs/handoffs/m3/checkpoint.md"; cp_head "$f"
  cp_row "$f" I1 "\`o=\$(bash tests/check-e.sh 2>&1); grep -c \"${OK_ANCHOR}delta holds\" <<< \"\$o\"\` → \`1\`"
  for i in 2 3 4 5; do cp_row "$f" "I$i" "\`bash tests/run-all.sh\` → verde"; done

  f="$root/docs/handoffs/m4/checkpoint.md"; cp_head "$f"
  for i in 1 2 3 4 5; do cp_row "$f" "I$i" "\`bash tests/run-all.sh\` → verde"; done

  f="$root/templates/checkpoint.md"; cp_head "$f"
  cp_row "$f" I1 '`<comando>` → `<esperado>`'
  # The blank line the real template has: prose glued to the table is a row of it in GFM.
  printf '\n' >> "$f"
  printf 'A Check reading a sensor: `o=$(cmd 2>&1); grep -c '"'"'%s<assertion>'"'"' <<< "$o"`\n' \
    "$OK_ANCHOR" >> "$f"
  pipe_banner >> "$f"

  printf 'A Check reading a sensor merges `2>&1` and anchors on `%s`.\n' \
    "$OK_ANCHOR" > "$root/agents/sdd-planner.md"
  pipe_banner >> "$root/agents/sdd-planner.md"
  printf 'Before PLAN-AUTO, run the kit'"'"'s tests/check-checkpoint.sh --red <checkpoint>.\n' \
    >> "$root/agents/sdd-planner.md"
}

# Each scenario counts executions in a witness outside the checkout.
# beside_fixture <box> — Checks side by side, over a kit repository of its own with a linked worktree:
# what a mission of the kit looks like to the reviewer, whose sensor comes from another checkout.
# Differential like the suite's probe in check-health.sh: the same table one at a time and three at a
# time, the outputs compared. The slots are the fixture's own, since the suite runs this sensor
# inside a slot of the real pool. Every step ends in `|| exit 1`: errexit is off below an `if`.
beside_fixture() (
  local box="$1" kit="$1/kit" tree="$1/tree" other="$1/other" bin="$1/bin" log="$1/log" table bt nap signals
  local mission=20260101-beside dir pid where i rc=0 rc_one=0 peak_one=0
  local -a left=()
  dir="docs/handoffs/$mission"; table="$dir/checkpoint.md"; bt=$(printf '\140')
  mkdir -p "$kit/tests" "$kit/bin" "$kit/$dir" "$bin" "$box/tmp" || exit 1
  cp "$SELF_PATH" "$ROOT/tests/isolate-git.sh" "$ROOT/tests/pool.sh" "$kit/tests/" || exit 1
  cp "$ROOT/bin/sdd" "$ROOT/bin/sdd-coordination.py" "$kit/bin/" || exit 1
  # From a known state, or a caller that already ignores SIGINT would make both sides agree about
  # nothing.
  signals="$(env --default-signal=INT,QUIT awk '/^SigIgn:/ { print $2 }' /proc/self/status)"
  nap="echo +x >> '$log'; sleep 0.2; echo -x >> '$log'"
  CDPATH='' cd "$kit" || exit 1
  cp_head "$table"
  cp_row "$table" I1 "${bt}$nap; echo pass${bt} → ${bt}pass${bt}"
  cp_row "$table" I2 "${bt}$nap; echo no; exit 3${bt} → ${bt}pass${bt}"
  cp_row "$table" I3 "${bt}$nap; echo 1; echo 2${bt} → ${bt}1 2${bt}"
  cp_row "$table" I4 "${bt}$nap${bt} → ${bt}pass${bt}"
  cp_row "$table" I5 "${bt}$nap; echo later${bt} → ${bt}pass${bt}" pending
  cp_row "$table" I6 "${bt}$nap; echo later${bt} → ${bt}pass${bt}" pending
  cp_row "$table" I7 "${bt}awk '/^SigIgn:/ { print \$2 }' /proc/self/status${bt} → ${bt}$signals${bt}"
  cp_row "$table" I8 "${bt}find /proc/self/fd -lname '*/slot.*'; echo none${bt} → ${bt}none${bt}"
  { git init -q && git config user.name Fixture && git config user.email fixture@example.invalid &&
    git config core.hooksPath /dev/null && git add . && git commit -qm kit &&
    git worktree add -q --detach "$tree" && git init -q "$other"; } || exit 1
  mkdir -p "$other/$dir" && cp "$table" "$other/$table" || exit 1
  printf '#!/bin/sh\necho 20\n' > "$bin/nproc"
  printf '#!/bin/sh\necho header\necho "Mem: 1 1 1 1 1 16000"\n' > "$bin/free"
  printf '#!/bin/sh\necho Avail\necho 90000\n' > "$bin/df"
  chmod +x "$bin"/*
  peak() { awk '/^\+/ { if (++now > max) max = now } /^-/ { now-- } END { print max + 0 }' "$log"; }
  # replay <jobs, or - for the machine's own answer> <output> <checkpoint> <mode> [arg…] — PUBLISHES rc
  replay() {
    local jobs="$1" out="$2" path="$3" mode="$4"; shift 4
    local -a with=(SDD_TEST_JOBS="$jobs")
    if [ "$jobs" = - ]; then with=(-u SDD_TEST_JOBS PATH="$bin:$PATH"); fi
    : > "$log"; : > "$box/ran"; rc=0
    env --default-signal=INT,QUIT "${with[@]}" TMPDIR="$box/tmp" SDD_TEST_SLOTS="$box/slots" "$kit/tests/check-checkpoint.sh" "$mode" "$path" "$@" > "$out" 2>&1 || rc=$?
  }
  want() { # want <what it proves> <command…>
    local what="$1"; shift
    ! "$@" || return 0
    printf 'Checks side by side: not true that %s (rc %s, was %s; peak %s, was %s)\n' "$what" "$rc" "$rc_one" "$(peak)" "$peak_one"
    diff "$box/one" "$box/three" | head -n 12
    exit 1
  }
  both() { replay 1 "$box/one" "$tree/$table" "$@"; rc_one=$rc; peak_one="$(peak)"; replay 3 "$box/three" "$tree/$table" "$@"; }
  same() { cmp -s "$box/one" "$box/three" && [ "$rc_one" = "$rc" ] && [ "$peak_one" = 1 ] && [ "$(peak)" -ge 2 ] && [ "$(peak)" -le 3 ]; }
  both --green
  want 'one at a time the table has its red and its green' \
    [ "$rc_one $(grep -cE "I2: expected 'pass', got 'no' \(rc 3\)|I7 is green|I8 is green" "$box/one")" = '1 3' ]
  want 'done Checks print what they print one at a time' same
  both --green --review "$mission"
  want 'a review leaves one record for each done Check' [ "$(grep -c '^<!-- sdd:check-evidence ' "$box/one")" = 6 ]
  want 'a review prints what it prints one at a time' same
  both --red
  want 'pending Checks print what they print one at a time' same
  replay 3 "$box/three" "$tree/$table" --red --only I5
  want 'only the pending Check that was named runs' [ "$(grep -c '^+' "$log")" = 1 ]
  replay 3 "$box/three" "$tree/$table" --red --list
  want 'listing runs no Check' [ "$rc $(grep -c '^+' "$log")" = '0 0' ]

  # Unasked, only a checkpoint of the kit's own repository: the Checks of another project may share a
  # database, a port or a build folder, and nothing here can know.
  replay - "$box/three" "$tree/$table" --green
  want 'a mission in a worktree of the kit runs its Checks side by side' [ "$(peak)" -ge 2 ]
  replay - "$box/three" "$other/$table" --green
  want 'a mission of another repository runs its Checks one at a time' [ "$(peak)" = 1 ]
  replay 0 "$box/three" "$tree/$table" --green
  want 'a number of jobs the pool does not take is refused before any Check' \
    [ "$rc $(grep -c 'SDD_TEST_JOBS=0' "$box/three") $(peak)" = '96 1 0' ]

  # A Check that writes to the tree may have changed what the one beside it read. The table is already
  # a modified file, so the second way moves no line of `git status`, and the third leaves it clean.
  CDPATH='' cd "$tree" || exit 1
  for where in 'echo x > left-behind' "echo >> '$table'" 'git commit -q --allow-empty -m moved'; do
    cp_head "$table"
    cp_row "$table" I1 "${bt}$where; echo pass${bt} → ${bt}pass${bt}"
    replay 3 "$box/one" "$tree/$table" --green; rc_one=$rc; rm -f left-behind
    cp_row "$table" I2 "${bt}echo pass${bt} → ${bt}pass${bt}"
    replay 3 "$box/three" "$tree/$table" --green; rm -f left-behind
    want "a Check that does '$where' passes alone, and beside another is refused with the way out named" \
      [ "$rc_one $rc $(grep -c 'SDD_TEST_JOBS=1' "$box/one") $(grep -c 'SDD_TEST_JOBS=1' "$box/three")" = '0 1 0 1' ]
  done
  # Two above the Check is the subshell that writes its verdict.
  cp_head "$table"
  cp_row "$table" I1 "${bt}echo pass; kill -KILL \$(ps -o ppid= -p \$PPID); sleep 0.2${bt} → ${bt}pass${bt}"
  cp_row "$table" I2 "${bt}echo pass${bt} → ${bt}pass${bt}"
  replay 3 "$box/three" "$tree/$table" --green
  want 'a Check killed before its verdict is not green' \
    [ "$rc $(grep -c "I1: expected 'pass', got <empty stdout> (rc 137)" "$box/three")" = '1 1' ]

  # One run of a sensor answers every done Check that starts with it. The sensors write down each run;
  # what a Check compares two runs of, or runs in another way (I5, I6), it runs itself.
  runs() { printf '%s %s' "$(grep -c one "$box/ran")" "$(grep -c two "$box/ran")"; }
  said() { grep -v '^  one run of ' "$1"; }
  memory() { printf '#!/bin/sh\necho header\necho "Mem: 1 1 1 1 1 %s"\n' "$1" > "$bin/free"; }
  land() { git add . && git commit -qm "$1" || exit 1; }
  printf '%s\n' "echo one >> '$box/ran'" "$nap" "echo '  ok    one holds'" 'echo noise >&2' > tests/check-one.sh
  printf '%s\n' "echo two >> '$box/ran'" "$nap" "echo '  ok    two holds'" 'exit 3' > tests/check-two.sh
  cp_head "$table"
  # shellcheck disable=SC2016  # the cells carry their own expansions
  {
    cp_row "$table" I1 "$bt"'o=$(bash tests/check-one.sh) && grep -c "one holds" <<< "$o"'"$bt → ${bt}1$bt"
    cp_row "$table" I2 "$bt"'o=$(bash tests/check-one.sh); echo "$? $(grep -c noise <<< "$o")"'"$bt → ${bt}0 0$bt"
    cp_row "$table" I3 "$bt"'o=$(bash tests/check-one.sh) && t=$(bash tests/check-two.sh); echo "$? $o $t"'"$bt → ${bt}3 ok one holds ok two holds$bt"
    cp_row "$table" I4 "$bt"'o=$(bash tests/check-one.sh 2>&1); echo "$o"'"$bt → ${bt}ok one holds noise$bt"
    cp_row "$table" I5 "$bt"'a=$(bash tests/check-one.sh); b=$(bash tests/check-one.sh); echo "$a$b"'"$bt → ${bt}ok one holds ok one holds$bt"
    cp_row "$table" I6 "$bt"'cd . && o=$(bash tests/check-one.sh); echo "$o"'"$bt → ${bt}ok one holds$bt"
    cp_row "$table" I7 "$bt"'o=$(bash tests/check-two.sh); echo "$? wrong"'"$bt → ${bt}pass$bt"
    for i in 8 9; do cp_row "$table" "I$i" "$bt"'o=$(bash tests/check-one.sh); echo later'"$bt → ${bt}pass$bt" pending; done
  }
  land shared
  for i in '' "--review $mission"; do
    # shellcheck disable=SC2086  # the option and its value
    replay 1 "$box/one" "$tree/$table" --green $i; rc_one=$rc
    want "one at a time each Check runs its own sensor ($i)" \
      [ "$rc $(runs) $(grep -c '^  one run of ' "$box/one") $(grep -c '^  FAIL  ' "$box/one")" = '1 7 2 0 1' ]
    for where in 3 -; do
      memory 100
      # shellcheck disable=SC2086
      replay "$where" "$box/three" "$tree/$table" --green $i
      memory 16000
      want "a sensor that several Checks start with runs once ($where $i)" [ "$rc $(runs)" = '1 5 1' ]
      want "the replay names the Checks that one run answers ($where $i)" \
        [ "$(grep '^  one run of ' "$box/three")" = $'  one run of tests/check-one.sh answers I1, I2, I3\n  one run of tests/check-two.sh answers I3, I7' ]
      want "a shared run changes nothing the replay says ($where $i)" \
        cmp -s "$box/one" <(said "$box/three" | grep -v '^  (tests run one at a time: ')
      want "short of memory a sensor runs with no other beside it ($where $i)" [ "$where $(($(peak) > 1))" != '- 1' ]
    done
  done
  replay 3 "$box/three" "$tree/$table" --red
  want 'a pending Check runs its own sensor' [ "$rc $(runs)" = '0 2 0' ]
  echo x > left-behind
  replay 3 "$box/three" "$tree/$table" --green
  want 'over a change that is not committed each Check runs its own sensor, and the replay says so' \
    [ "$rc $(runs) $(grep -c 'not committed, so each Check runs its own sensor' "$box/three")" = '1 7 2 1' ]
  rm -f left-behind

  # What one run cannot answer: a sensor that wrote to the tree, and one killed before its verdict.
  # shellcheck disable=SC2016
  { cp_head "$table"
    for i in 1 2; do cp_row "$table" "I$i" "$bt"'o=$(bash tests/check-one.sh); grep -c FAIL <<< "$o"'"$bt → ${bt}0$bt"; done; }
  echo 'echo x > left-behind' > tests/check-one.sh; land writes
  replay 1 "$box/one" "$tree/$table" --green; rc_one=$rc; rm -f left-behind
  for where in 3 -; do
    memory 100; replay "$where" "$box/three" "$tree/$table" --green; memory 16000; rm -f left-behind
    want "a shared sensor that writes to the tree is refused with the way out named ($where)" \
      [ "$rc_one $rc $(grep -c 'SDD_TEST_JOBS=1' "$box/three")" = '0 1 1' ]
  done
  # shellcheck disable=SC2016
  echo 'kill -KILL $(ps -o ppid= -p $PPID); sleep 0.2' > tests/check-one.sh; land killed
  for where in 3 -; do
    memory 100; replay "$where" "$box/three" "$tree/$table" --green; memory 16000
    want "no Check of a sensor killed before its verdict is green, not even one that wants no line ($where)" \
      [ "$rc $(grep -c "expected '0', got <empty stdout> (rc 137)" "$box/three")" = '1 2' ]
  done

  # A Check with no sensor of its own that writes what the shared one reads: in table order it comes
  # first and both Checks after it are red. With one slot too, no answer may come from before the write.
  echo old > input; echo 'cat input' > tests/check-one.sh
  # shellcheck disable=SC2016
  { cp_head "$table"; cp_row "$table" I1 "${bt}echo new > input; echo pass${bt} → ${bt}pass${bt}"
    for i in 2 3; do cp_row "$table" "I$i" "$bt"'o=$(bash tests/check-one.sh); echo "$o"'"$bt → ${bt}old$bt"; done; }
  land input
  replay 1 "$box/one" "$tree/$table" --green; rc_one=$rc; git checkout -q input
  want 'in table order the Checks after the one that writes are red' [ "$rc $(grep -c "expected 'old', got 'new'" "$box/one")" = '1 2' ]
  for where in 3 -; do
    memory 100; replay "$where" "$box/three" "$tree/$table" --green; memory 16000; git checkout -q input
    want "a Check that writes beside a shared sensor is refused with the way out named ($where)" \
      [ "$rc $(grep -c 'SDD_TEST_JOBS=1' "$box/three")" = '1 1' ]
  done
  # Nothing to share and one slot: the table runs in its own order, as with SDD_TEST_JOBS=1.
  # shellcheck disable=SC2016
  { cp_head "$table"; cp_row "$table" I1 "${bt}echo new > input; echo pass${bt} → ${bt}pass${bt}"
    cp_row "$table" I2 "$bt"'o=$(bash tests/check-one.sh); echo "$o"'"$bt → ${bt}new$bt"; }
  land alone
  memory 100; replay - "$box/three" "$tree/$table" --green; memory 16000; git checkout -q input
  want 'with one slot and no sensor to share the Checks run in table order' [ "$rc" = 0 ]

  cp_head "$table"
  for i in 1 2 3; do cp_row "$table" "I$i" "${bt}exec sleep 30${bt} → ${bt}pass${bt}"; done
  for where in INT TERM; do
    TMPDIR="$box/tmp" SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$box/slots" setsid env --default-signal=INT \
      "$kit/tests/check-checkpoint.sh" --green "$tree/$table" > "$box/three" 2>&1 &
    pid=$!; left=()
    for i in $(seq 1 100); do
      mapfile -t left < <(pgrep -s "$pid" -fx 'sleep 30')
      [ "${#left[@]}" -lt 3 ] || break
      sleep 0.1
    done
    rc=0; kill "-$where" "$pid"; wait "$pid" 2>/dev/null || rc=$?
    i="$(pgrep -s "$pid" | grep -c .)"; pkill -KILL -s "$pid" 2>/dev/null
    want "$where stops the replay and the three Checks running" [ "${#left[@]} $((rc > 0)) $i" = '3 1 0' ]
  done
  want 'the answers leave no directory behind' [ -z "$(find "$box/tmp" -name 'sdd-checks-*')" ]
  exit 0
)

selective_review_fixture() (
  set -e
  local bt box="$1" repo="$1/repo" kit="$1/kit" witness="$1/witness" output="$1/output"
  local mission=20260101-replay dir checkpoint report base delta scenario quoted
  dir="docs/handoffs/$mission"
  checkpoint="$dir/checkpoint.md"
  report="$dir/40-review-r1.md"
  mkdir -p "$repo/$dir" "$repo/.sdd" "$kit/bin" "$kit/tests"
  cp "$SELF_PATH" "$ROOT/tests/isolate-git.sh" "$ROOT/tests/pool.sh" "$kit/tests/"
  cp "$ROOT/bin/sdd" "$ROOT/bin/sdd-coordination.py" "$kit/bin/"
  CDPATH='' cd "$repo"
  git init -q
  git config user.name Fixture
  git config user.email fixture@example.invalid
  git config core.hooksPath /dev/null
  printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD=true' > .sdd/config.sh
  printf 'pass\n' > stable
  printf 'first\n' > shared
  printf 'cat stable\n' > reader.sh
  printf 'cat shared >/dev/null\n' > shared-reader.sh
  bt=$(printf '\140')
  write_checkpoint() {
    cp_head "$checkpoint"
    cp_row "$checkpoint" I1 "${bt}echo I1 >> '$witness'; bash reader.sh${bt} → ${bt}pass${bt}"
    cp_row "$checkpoint" I2 "${bt}echo I2 >> '$witness'; bash shared-reader.sh; echo pass${bt} → ${bt}pass${bt}"
    cp_row "$checkpoint" I3 "${bt}echo I3 >> '$witness'; bash shared-reader.sh; echo pass${bt} → ${bt}pass${bt}"
    cp_row "$checkpoint" I5 "${bt}echo I5 >> '$witness'; echo pass${bt} → ${bt}pass${bt}" pending
    cp_row "$checkpoint" I6 "${bt}echo I6 >> '$witness'; echo pass${bt} → ${bt}pass${bt}"
    if [ "$1" = delta ]; then
      cp_row "$checkpoint" R1 "${bt}echo R1 >> '$witness'; echo pass${bt} → ${bt}pass${bt}"
    fi
    printf '\n%s\n' '<!-- sdd:review-inputs-v1 -->' 'sdd:review-inputs I1 reader.sh stable @cat' \
      'sdd:review-inputs I2 shared-reader.sh shared @cat' \
      'sdd:review-inputs I3 shared-reader.sh shared @cat' \
      'sdd:review-inputs I6 inputs/*' '<!-- /sdd:review-inputs-v1 -->' >> "$checkpoint"
  }
  measure() {
    local expected="$1" want_rc="$2" rc=0
    shift 2
    : > "$witness"
    "$kit/tests/check-checkpoint.sh" --green "$checkpoint" "$@" > "$output" 2>&1 || rc=$?
    if [ "$rc" != "$want_rc" ] || [ "$(cat "$witness")" != "$expected" ]; then
      printf 'selective review expected rc %s and [%s], got rc %s and [%s]\n' \
        "$want_rc" "$expected" "$rc" "$(cat "$witness")"
      cat "$output"
      return 1
    fi
  }
  measure_verified() {
    measure "$1" "$2" --review "$mission" --verified-inputs "$(git rev-parse HEAD):I1,I2,I3,I6,I7"
  }
  save_round() {
    printf -- '---\nreviewed_head: %s\n---\n\n<!-- sdd:review-evidence-v1 -->\n' "$base" > "$report"
    sed -n '/^<!-- sdd:check-evidence /p' "$output" >> "$report"
    printf '%s\n' '<!-- /sdd:review-evidence-v1 -->' >> "$report"
  }
  write_checkpoint first
  git add . && git commit -qm fixture
  base="$(git rev-parse HEAD)"
  measure_verified $'I1\nI2\nI3\nI6' 0 || exit 1
  grep -qF 'I1 executed: full review' "$output" || exit 1
  save_round
  git add "$report" && git commit -qm evidence
  printf 'second\n' > shared
  write_checkpoint delta
  git add . && git commit -qm delta
  delta="$(git rev-parse HEAD)"
  measure $'I1\nI2\nI3\nI6\nR1' 0 || exit 1
  measure $'I1\nI2\nI3\nI6\nR1' 0 --review "$mission" || exit 1
  grep -qF 'I1 executed: input coverage not verified by reviewer' "$output" || exit 1
  measure $'I1\nI2\nI3\nI6\nR1' 0 --review "$mission" --verified-inputs "$base:I1" || exit 1
  measure_verified $'I2\nI3\nI6\nR1' 0 || exit 1
  grep -qF 'I1 reused:' "$output" || exit 1
  grep -qF 'I2 executed: inputs changed' "$output" || exit 1
  grep -qF 'R1 executed: input coverage not verified by reviewer' "$output" || exit 1
  grep -qF 'I6 executed: inputs or environment unverified' "$output" || exit 1
  # What is reused, and every record, is the same whatever the number of Checks run at once.
  cp "$output" "$box/one"; : > "$witness"
  SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$box/slots" "$kit/tests/check-checkpoint.sh" --green "$checkpoint" \
    --review "$mission" --verified-inputs "$(git rev-parse HEAD):I1,I2,I3,I6,I7" > "$output" 2>&1 || exit 1
  cmp "$box/one" "$output" && [ "$(sort "$witness")" = $'I2\nI3\nI6\nR1' ] || exit 1
  # A Check may change what a later one declared, and the evidence is decided when its turn comes. With no
  # slot to be had they run one at a time too, but not in table order when two share a sensor: refused.
  cp_row "$box/row" I0 "${bt}echo I0 >> '$witness'; printf 'pass\n\n' > stable; echo pass${bt} → ${bt}pass${bt}"
  # shellcheck disable=SC2016  # the cells carry their own expansions
  for scenario in S1 S2; do cp_row "$box/row" "$scenario" "$bt"'o=$(bash tests/check-tiny.sh) && echo "$o"'"$bt → ${bt}pass$bt"; done
  sed -i "/^|---/r $box/row" "$checkpoint"
  mkdir tests && echo 'echo pass' > tests/check-tiny.sh
  git add . && git commit -qm 'A Check that changes the input of the next one'
  measure_verified $'I0\nI1\nI2\nI3\nI6\nR1' 0 || exit 1
  git checkout -q -- stable
  SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$box/none/slots" measure_verified $'I0\nI2\nI3\nI6\nR1' 1 || exit 1
  grep -qF 'run again, with SDD_TEST_JOBS=1 if a Check writes to the tree' "$output" || exit 1
  git checkout -q -- stable
  sed -i '/^| S2 /d' "$checkpoint"
  git add . && git commit -qm 'No two Checks share a sensor'
  SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$box/none/slots" measure_verified $'I0\nI1\nI2\nI3\nI6\nR1' 0 || exit 1
  git checkout -q -- stable
  # Nor is there anything to run it beside when it is the only one left to run.
  sed -i -E '/^\| (I[2356]|R1|S[12]) /d; /^sdd:review-inputs I[236] /d' "$checkpoint"
  git add . && git commit -qm 'One Check to run and one to reuse'
  SDD_TEST_JOBS=3 SDD_TEST_SLOTS="$box/slots" measure_verified $'I0\nI1' 0 || exit 1
  git checkout -q -- stable

  for scenario in cell expected declaration comment transitive rename config reader sensor pool environment missing ambiguous dirty; do
    git switch -q --detach "$delta"
    case "$scenario" in
      cell)        sed -i 's/bash reader.sh`/bash .\/reader.sh`/' "$checkpoint" ;;
      expected)    sed -i '/^| I1 /s/→ `pass`/→ `fresh`/' "$checkpoint" ;;
      declaration) printf 'extra\n' > extra
                   sed -i 's/I1 reader.sh stable @cat/I1 reader.sh stable extra @cat/' "$checkpoint" ;;
      comment)     sed -i '/^sdd:review-inputs I1/{i\Example text <!-- continued on the next line
a\--> End of the example.
}' "$checkpoint" ;;
      transitive)  printf 'pass\n\n' > stable ;;
      rename)      git mv stable moved
                   sed -i 's/reader.sh stable @cat/reader.sh moved @cat/' "$checkpoint"
                   printf 'cat moved\n' > reader.sh ;;
      config)      printf '# Changed configuration.\n' >> .sdd/config.sh ;;
      reader)      printf '\n' >> "$kit/bin/sdd" ;;
      sensor)      printf '\n' >> "$kit/tests/check-checkpoint.sh" ;;
      pool)        printf '\n' >> "$kit/tests/pool.sh" ;;
      environment) : ;;
      missing)     sed -i '/^<!-- sdd:check-evidence /d' "$report" ;;
      ambiguous)   sed -n '/^<!-- sdd:check-evidence /p' "$report" > "$box/duplicate"
                   cat "$box/duplicate" >> "$report" ;;
      dirty)       printf 'untracked\n' > untracked ;;
    esac
    if [ "$scenario" != dirty ]; then
      git add . && git commit -qm "$scenario" --allow-empty
    fi
    if [ "$scenario" = expected ]; then
      measure_verified $'I1\nI2\nI3\nI6\nR1' 1 || exit 1
      grep -qF "I1: expected 'fresh', got 'pass' (rc 0)" "$output" || exit 1
      sed -n 's/^<!-- sdd:check-evidence \(.*\) -->$/\1/p' "$output" |
        jq -es 'any(.[]; .id == "I1" and .want != .got and .identity == "" and .inputs == "")' \
        >/dev/null || exit 1
    elif [ "$scenario" = environment ]; then
      SELECTIVE_FIXTURE_CONTEXT=changed measure_verified $'I1\nI2\nI3\nI6\nR1' 0 || exit 1
    else
      measure_verified $'I1\nI2\nI3\nI6\nR1' 0 || exit 1
    fi
    case "$scenario" in
      reader) cp "$ROOT/bin/sdd" "$kit/bin/" ;;
      sensor) cp "$SELF_PATH" "$kit/tests/" ;;
      pool)   cp "$ROOT/tests/pool.sh" "$kit/tests/" ;;
    esac
  done
  rm -- untracked
  git switch -q --detach "$delta"
  cp_row "$checkpoint" I7 "${bt}echo I7 >> '$witness'; printf ' '${bt} → ${bt} ${bt}"
  sed -i '/^sdd:review-inputs I1/a sdd:review-inputs I7 stable' "$checkpoint"
  git add "$checkpoint" && git commit -qm 'Record an ordinary Check with blank output'
  measure_verified $'I2\nI3\nI6\nR1\nI7' 1 || exit 1
  grep -qF "I7: expected '', got <empty stdout> (rc 0)" "$output" || exit 1
  sed -n 's/^<!-- sdd:check-evidence \(.*\) -->$/\1/p' "$output" > "$box/blank-evidence"
  jq -es 'any(.[]; .id == "I7" and .decision == "executed") and
          all(.[]; .id != "I7" or .identity == "")' "$box/blank-evidence" >/dev/null || {
    fail 'selective review leaves blank output without reusable evidence'
    exit 1
  }
  pass 'selective review leaves blank output without reusable evidence'

  git switch -q --detach "$delta~2"
  git show "$delta^:$report" > "$report"
  quoted="$(git rev-parse --short "$base")"
  sed -i 's/^reviewed_head: .*/reviewed_head: "'"$quoted"'"/' "$report"
  git add "$report" && git commit -qm 'Record the abbreviated commit in quotes'
  git cherry-pick "$delta" >/dev/null
  measure_verified $'I2\nI3\nI6\nR1' 0 || exit 1
  local REVIEW_HEAD="$base" REVIEW_ROUND=2 large
  printf -v large '%0132000d' 1
  review_emit "$mission" I7 executed 'large measured output' '' 'short outcome' "$large" 0 '' > "$output"
  sed -n 's/^<!-- sdd:check-evidence \(.*\) -->$/\1/p' "$output" |
    jq -es 'length == 1 and .[0].id == "I7" and (.[0].got | length) == 132000' >/dev/null || exit 1
  {
    printf '%s\n' '<!-- sdd:review-evidence-v1 -->'
    review_emit "$mission" I7 executed 'large manifest' 'proof' 'pass' 'pass' 0 "$large"
    printf '%s\n' '<!-- /sdd:review-evidence-v1 -->'
  } | sed '/^  I7 /d' > "$output"
  [[ "$(review_record "$mission" I7 "$base" 2 pass proof "$large" < "$output")" == executed ]] || exit 1
  if (jq() { return 1; }; review_emit "$mission" I7 executed 'write failure' 'proof' 'pass' 'pass' 0 '') \
      > "$output" 2>/dev/null || [ -s "$output" ]; then exit 1; fi
  pass 'selective review accepts quoted commits and ignores Markdown examples'
)

suite_log_fixture() (
  local box="$1" repo="$1/repo" log="$1/suite log" witness="$1/ran" output="$1/output"
  local mission=20260101-suite dir table report sha bt a b both scenario jobs
  dir="docs/handoffs/$mission"; table="$dir/checkpoint.md"; report="$dir/40-review-r1.md"
  mkdir -p "$repo/$dir" "$repo/tests" "$box/tmp" || exit 1
  CDPATH='' cd "$repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null &&
    git config status.showUntrackedFiles no || exit 1
  mkdir -p .sdd
  printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD=true' > .sdd/config.sh
  printf "echo a >> '%s'\nprintf '  ok    first\\\\nlate\\\\n'\n" "$witness" > tests/check-a.sh
  printf "echo b >> '%s'\nprintf '  ok    second\\\\n'\n" "$witness" > tests/check-b.sh
  printf '%s\n' 'run "first [a]" "$ROOT/tests/check-a.sh"' 'run "last" "$ROOT/tests/check-b.sh"' > tests/run-all.sh
  bt=$(printf '\140')
  a='o=$(bash tests/check-a.sh 2>&1); grep -c "^  ok    first$" <<< "$o"'
  b='p=$(bash tests/check-b.sh 2>&1); grep -c "^  ok    second$" <<< "$p"'
  both='o=$(bash tests/check-a.sh 2>&1); p=$(bash tests/check-b.sh 2>&1); a=$(grep -c "^  ok    first$" <<< "$o"); b=$(grep -c "^  ok    second$" <<< "$p"); echo "$a $b"'
  publish() {
    git add -A && git commit --allow-empty -qm fixture && sha="$(git rev-parse HEAD)" &&
      printf '%s tests/run-all.sh\n' "$sha" > "$log.head" || exit 1
  }
  header() { printf '\n\033[1m▸ %s\033[0m\n' "$1"; }
  verdict() { printf '\n\033[32m\033[1msuite green\033[0m\n'; }
  green_log() {
    { printf '%s\n' 'sdd:suite-order-v1 serial'
      header 'first [a]'; printf '  ok    first\nlate\n'; header last
      printf '  ok    second\n'; verdict; } > "$log"
  }
  replay() {
    local what="$1" expected="$2" ran="$3" slots="$4" rc=0; shift 4
    local -a with=(-u SDD_TEST_JOBS)
    if [ "$slots" != - ]; then with=(SDD_TEST_JOBS="$slots"); fi
    : > "$witness"
    env "${with[@]}" TMPDIR="$box/tmp" SDD_TEST_SLOTS="$box/slots" \
      bash "$SELF_PATH" --green "$table" "$@" > "$output" 2>&1 || rc=$?
    if [ "$rc" != "$expected" ] || [ "$(cat "$witness")" != "$ran" ]; then
      printf 'suite log %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n' \
        "$what" "$expected" "$ran" "$rc" "$(cat "$witness")"
      cat "$output"
      exit 1
    fi
  }
  cp_head "$table"; cp_row "$table" I1 "${bt}$a${bt} → ${bt}1${bt}"; cp_row "$table" I2 "${bt}$b${bt} → ${bt}1${bt}"
  publish
  green_log
  for jobs in - 1 3; do
    replay "first step only with jobs=$jobs" 0 b "$jobs" --suite-log "$log"
    grep -qF "one run of tests/check-a.sh 2>&1 answers I1 (suite at $sha, $log)" "$output" &&
      ! grep -qF "one run of tests/check-b.sh 2>&1 answers I2 (suite at $sha, $log)" "$output" || exit 1
  done
  cp_head "$table"; cp_row "$table" I1 "${bt}$a${bt} → ${bt}1${bt}"
  printf '\n%s\n' '<!-- sdd:review-inputs-v1 -->' 'sdd:review-inputs I1 tests/check-a.sh @grep' \
    '<!-- /sdd:review-inputs-v1 -->' >> "$table"
  publish
  replay 'one row' 0 '' 3 --suite-log "$log"
  replay 'review evidence' 0 '' 1 --review "$mission" --verified-inputs "$sha:I1" --suite-log "$log"
  grep -qF '"decision":"suite"' "$output" && grep -qF "$sha, $log" "$output" &&
    ! grep -qF '"decision":"executed"' "$output" || exit 1
  {
    printf -- '---\nreviewed_head: %s\n---\n\n<!-- sdd:review-evidence-v1 -->\n' "$sha"
    sed -n '/^<!-- sdd:check-evidence /p' "$output"
    printf '%s\n' '<!-- /sdd:review-evidence-v1 -->'
  } > "$report"
  if review_record "$mission" I1 "$sha" 1 1 '' '' < "$report" >/dev/null; then
    printf '%s\n' 'suite log: a suite evidence record was accepted for selective reuse'
    exit 1
  fi
  publish
  replay 'a later round cannot reuse suite evidence' 0 a 1 --review "$mission" --verified-inputs "$sha:I1"
  grep -qF '"decision":"executed"' "$output" || exit 1
  {
    printf -- '---\nreviewed_head: %s\n---\n\n<!-- sdd:review-evidence-v1 -->\n' "$sha"
    sed -n '/^<!-- sdd:check-evidence /p' "$output"
    printf '%s\n' '<!-- /sdd:review-evidence-v1 -->'
  } > "$dir/40-review-r2.md"
  publish
  replay 'a previously executed Check keeps its reuse decision' 0 '' 1 \
    --review "$mission" --verified-inputs "$sha:I1" --suite-log "$log"
  grep -qF '"decision":"reused"' "$output" || { cat "$output"; exit 1; }
  for scenario in old legacy missing dirty unfinished duplicate successor plain unmerged mismatch unordered; do
    green_log
    case "$scenario" in
      old) printf '%s tests/run-all.sh\n' "$(git rev-parse HEAD^)" > "$log.head" ;;
      legacy) printf '%s\n' "$sha" > "$log.head" ;;
      missing) mv "$log.head" "$box/previous-head" ;;
      dirty) printf 'untracked\n' > dirt ;;
      unfinished) printf 'extra line\n' >> "$log" ;;
      duplicate) { header 'first [a]'; cat "$log"; } > "$box/extra"; cp "$box/extra" "$log" ;;
      successor) { header 'first [a]'; printf '  ok    first\n'; header last; header last; verdict; } > "$log" ;;
      plain) sed -i '1s/$/ extra/' tests/run-all.sh; publish ;;
      unmerged) sed -i 's/ 2>\&1//' "$table"; publish ;;
      mismatch) sed -i '/^  ok    first$/d' "$log" ;;
      unordered) sed -i '/^sdd:suite-order-v1 serial$/d' "$log" ;;
    esac
    replay "$scenario" 0 a 1 --suite-log "$log"
    case "$scenario" in
      dirty) mv dirt "$box/previous-dirt" ;;
      plain|unmerged) git checkout -q HEAD^ -- tests/run-all.sh "$table"; publish ;;
    esac
    printf '%s tests/run-all.sh\n' "$sha" > "$log.head"
  done
  cp_head "$table"; cp_row "$table" I1 "${bt}$both${bt} → ${bt}1 1${bt}"
  publish
  green_log
  replay 'all sensors in one row' 0 '' 1 --suite-log "$log"
  { header 'first [a]'; printf '  ok    first\n'; header last; printf '  ok    second\n'; header alien; verdict; } > "$log"
  replay 'only part of a row is available' 0 $'a\nb' 3 --suite-log "$log"
  cp_head "$table"
  cp_row "$table" I1 '`o=$(bash tests/check-a.sh 2>&1); a=$(grep -c "^  ok    first$" <<< "$o"); p=$(bash tests/check-b.sh 2>&1); b=$(grep -c "^  ok    second$" <<< "$p"); echo "$a $b"` → `1 1`'
  printf '%s\n' 'run "first [a]" "$ROOT/tests/check-a.sh"' > tests/run-all.sh
  publish
  { header 'first [a]'; printf '  ok    first\nlate\n'; verdict; } > "$log"
  for jobs in - 1 3; do
    replay "partial coverage after an intervening count with jobs=$jobs" 0 $'a\nb' "$jobs" \
      --review "$mission" --suite-log "$log"
    grep -qF '"decision":"executed"' "$output" &&
      ! grep -qF '"decision":"suite"' "$output" || { cat "$output"; exit 1; }
  done
  printf '%s\n' 'run "first [a]" "$ROOT/tests/check-a.sh"' 'run "last" "$ROOT/tests/check-b.sh"' > tests/run-all.sh
  cp_head "$table"
  cp_row "$table" I1 '`o=$(bash tests/check-a.sh 2>&1); grep -c "^late$" <<< "$o"` → `0`'
  publish
  { header 'first [a]'; printf '  ok    first\n'; header alien; printf 'late\n'; header last; verdict; } > "$log"
  replay 'an embedded header must not hide a later line' 1 a 1 --suite-log "$log"
  grep -qF "expected '0', got '1'" "$output" || exit 1
  cp_head "$table"
  cp_row "$table" I1 '`echo untracked > dirt; echo wrote` → `wrote`'
  cp_row "$table" I2 "${bt}$a${bt} → ${bt}1${bt}"
  publish
  green_log
  replay 'an earlier Check can only dirty the tree of later live runs' 0 '' 1 --suite-log "$log"
  [ -f dirt ] || exit 1
)

suite_projection_fixture() (
  local box="$1" group="$2" repo="$1/repo" witness="$1/ran" state="$1/state"
  local mission=20260101-projection dir table log sha cmd scenario option output rc
  local a='o=$(bash tests/check-a.sh 2>&1); n=$(grep -c "^  ok    first$" <<< "$o")'
  local b='p=$(bash tests/check-b.sh 2>&1); m=$(grep -c "^  ok    second$" <<< "$p")'
  local got expected_rc decision ran row slots want
  local -a cases=() args=()
  dir="docs/handoffs/$mission"; table="$dir/checkpoint.md"; log="$box/suite.log"
  mkdir -p "$repo/$dir" "$repo/tests" "$box/tmp" || exit 1
  CDPATH='' cd "$repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf "echo a >> %q\nprintf '  ok    first\\n'\n" "$witness" > tests/check-a.sh
  printf "echo b >> %q\nprintf '  ok    second\\n'\n" "$witness" > tests/check-b.sh
  case "$group" in
    ordered) cases=(order fallback file-order) ;;
    coverage) cases=(indirect literal duplicate integral empty literal-pattern expansion suffix file-count file-kind final-file-kind) ;;
    proof) cases=(proof-write); printf "%s\n" /proof.txt >> .git/info/exclude ;;
    *) exit 1 ;;
  esac
  for scenario in "${cases[@]}"; do
    cp_head "$table"
    {
      printf '%s\n' 'ROOT="$PWD"' 'run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }'
      printf '%s\n' 'echo "sdd:suite-order-v1 serial"'
      printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"'
      if [ "$scenario" = integral ]; then printf '%s\n' 'run "last" "$ROOT/tests/check-b.sh"'; fi
      printf '%s\n' 'printf "\n\033[32m\033[1msuite green\033[0m\n"'
    } > tests/run-all.sh
    : > proof.txt
    row=I1; expected_rc=0; got='1 1'; ran=$'a\nb'
    case "$scenario" in
      order)
        cp_row "$table" I1 '`echo ready > "$STATE"; echo ready` → `ready`'
        row=I2; expected_rc=1; got='1 0'; ran=a
        cmd="$a; "'if [ -s "$STATE" ]; then echo "$n 0"; else echo "$n 1"; fi' ;;
      fallback)
        expected_rc=1; got='1 0'; ran=$'a\nfim'
        cmd="$a; "'m=0; if [ -s "$STATE" ]; then m=1; fi; echo fim >> "$WITNESS"; echo ready > "$STATE"; echo "$n $m"' ;;
      file-order)
        row=I2; expected_rc=1; got='1 0'; ran=a
        # Counting the original content before I1 gives a false green.
        cmd="$a; "'m=$(grep -c "^ready$" proof.txt); echo "$n $m"'
        printf 'ready\n' > proof.txt
        cp_row "$table" I1 '`: > proof.txt; echo ready` → `ready`' ;;
      indirect) cmd="$a; "'script=check-b.sh; p=$(bash "tests/$script" 2>&1); m=$(grep -c "^  ok    second$" <<< "$p"); echo "$n $m"' ;;
      literal) cmd="$a; $b; "'echo "$n $m"' ;;
      duplicate)
        ran=$'a\na'
        cmd='o=$(bash tests/check-a.sh 2>&1); p=$(bash tests/check-a.sh 2>&1); n=$(grep -c "^  ok    first$" <<< "$o"); m=$(grep -c "^  ok    first$" <<< "$p"); echo "$n $m"' ;;
      integral) cmd='o=$(bash tests/check-a.sh 2>&1); p=$(bash tests/check-b.sh 2>&1); n=$(grep -c "^  ok    first$" <<< "$o"); m=$(grep -c "^  ok    second$" <<< "$p"); echo "$n $m"' ;;
      empty)
        ran=a; got=0
        cmd='o=$(bash tests/check-a.sh 2>&1) && grep -c "^  ok    absent$" <<< "$o"' ;;
      literal-pattern)
        ran=a; got=0
        cmd="o=\$(bash tests/check-a.sh 2>&1); grep -c '^  ok    tests/check-unrelated.sh\$' <<< \"\$o\"" ;;
      expansion)
        expected_rc=1; got='0 1'; ran=$'a\nfim'
        cmd='o=$(bash tests/check-a.sh 2>&1); n=$(grep -c "^  ok    $(echo fim >>$WITNESS; echo absent)" <<< "$o"); m=$(grep -c "^  ok    first$" <<< "$o"); echo "$n $m"' ;;
      suffix)
        ran=$'a\nfim'
        cmd="$a; "'m=$(grep -c "^  ok    first$" <<< "$o"); echo "$n $m"; echo fim >> "$WITNESS"' ;;
      file-count)
        ran=a; printf 'ready\n' > proof.txt
        cmd="$a; "'m=$(grep -c "^ready$" proof.txt); echo "$n $m"' ;;
      proof-write)
        expected_rc=1; got='1 0'; ran=a
        printf 'ready\n' > proof.txt
        printf '%s\n' 'printf "stale\n" > proof.txt' >> tests/check-a.sh
        cmd="$a; "'m=$(grep -c "^ready$" proof.txt); echo "$n $m"' ;;
      file-kind)
        ran=a; got=1
        cmd="$a; "'m=$(grep -c "^ready$" tests); echo "$n"'
        ;;
      final-file-kind)
        ran=a; got=0
        if [ ! -L tests/input ]; then ln -s /dev/null tests/input || exit 1; fi
        cmd='o=$(bash tests/check-a.sh 2>&1); grep -c "^ready$" tests/input' ;;
    esac
    case "$scenario" in
      empty|literal-pattern|final-file-kind) want=0 ;;
      file-kind) want=1 ;;
      *) want='1 1' ;;
    esac
    cp_row "$table" "$row" "\`$cmd\` → \`$want\`"
    git add -A && git commit -qm fixture && sha="$(git rev-parse HEAD)" || exit 1
    bash tests/run-all.sh > "$log" || exit 1
    if [ "$scenario" = empty ]; then
      printf 'sdd:suite-order-v1 serial\n\033[1m▸ first\033[0m\nsuite green\n' > "$log"
    fi
    printf '%s tests/run-all.sh\n' "$sha" > "$log.head"
    for option in live suite; do
      args=(); decision=executed; slots=1
      if [ "$option" = suite ]; then
        args=(--suite-log "$log")
        case "$scenario" in
          integral|empty|literal-pattern) decision=suite; ran='' ;;
          indirect|literal) slots=3 ;;
        esac
      fi
      if [ "$scenario" = file-order ]; then printf 'ready\n' > proof.txt; fi
      if [ "$scenario" = proof-write ]; then
        printf 'ready\n' > proof.txt || exit 1
      fi
      : > "$witness"; : > "$state"; rc=0
      output="$(CDPATH='' cd "$box" && STATE="$state" WITNESS="$witness" TMPDIR=tmp SDD_TEST_JOBS="$slots" SDD_TEST_SLOTS="$box/slots" \
        bash "$SELF_PATH" --green "$repo/$table" --review "$mission" "${args[@]}" 2>&1)" || rc=$?
      if [ "$rc" != "$expected_rc" ] || [ "$(cat "$witness")" != "$ran" ] ||
         ! grep -q "\"id\":\"$row\".*\"decision\":\"$decision\".*\"got\":\"$got\"" <<< "$output"; then
        printf 'suite projection %s %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n%s\n' \
          "$scenario" "$option" "$expected_rc" "$ran" "$rc" "$(cat "$witness")" "$output"
        exit 1
      fi
      if [ "$scenario" = proof-write ] && [ "$(cat proof.txt)" != stale ]; then
        printf 'suite projection %s: the sensor did not update the proof\n' "$option"
        exit 1
      fi
      if compgen -G "$box/tmp/sdd-suite-checks-*" >/dev/null; then
        printf 'suite projection %s %s: left temporary slices behind\n' "$scenario" "$option"
        exit 1
      fi
    done
  done
)

suite_provenance_fixture() (
  local box="$1" repo="$1/repo" witness="$1/ran" mission=20260101-provenance
  local dir table cmd sha note log output rc want_rc decision got pattern suite_ran check_ran
  dir="docs/handoffs/$mission"; table="$dir/checkpoint.md"
  mkdir -p "$repo/$dir" "$repo/tests" "$repo/.sdd" || exit 1
  CDPATH='' cd "$repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf '%s\n' '/.sdd/logs/' > .gitignore
  printf "echo a >> %q\nprintf '  ok    other\\\\n'\n" "$witness" > tests/check-a.sh
  printf "echo b >> %q\nprintf '  ok    first\\\\n'\n" "$witness" > tests/check-b.sh
  cat > tests/run-all.sh <<'SUITE'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$PWD"
echo "sdd:suite-order-v1 serial"
run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }
run "first" "$ROOT/tests/check-a.sh"
printf '\n\033[32m\033[1msuite green\033[0m\n'
SUITE
  sed 's/check-a\.sh/check-b.sh/' tests/run-all.sh > tests/ci.sh
  chmod +x tests/run-all.sh || exit 1

  for cmd in 'bash tests/ci.sh' 'bash tests/ci.sh # tests/run-all.sh' tests/run-all.sh 'bash tests/run-all.sh'; do
    want_rc=0 decision=suite got=1 pattern=other suite_ran=a check_ran=''
    if [[ "$cmd" == 'bash tests/ci.sh'* ]]; then
      want_rc=1 decision=executed got=0 pattern=first suite_ran=b check_ran=a
    fi
    printf 'PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nTEST_CMD="%s"\n' "$cmd" > .sdd/config.sh
    cp_head "$table"
    cp_row "$table" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '^  ok    ${pattern}$' <<< \"\$o\"\` → \`1\`"
    git add -A && git commit -qm fixture && sha="$(git rev-parse HEAD)" || exit 1
    : > "$witness"
    note="$(bash "$ROOT/bin/sdd-worker" review-suite "$dir" "$sha" 2>"$box/producer")" ||
      { cat "$box/producer"; exit 1; }
    log="$(sed -n 's/^  its output: //p' <<< "$note")"
    if [ ! -f "$log.head" ] || ! grep -qF "already ran green on this commit, $sha," <<< "$note" ||
       [ "$(cat "$witness")" != "$suite_ran" ]; then
      printf 'suite provenance %s: missing suite evidence or incorrect sensor run\n%s\n' "$cmd" "$note"
      exit 1
    fi

    : > "$witness"
    rc=0
    output="$(SDD_TEST_JOBS=1 bash "$SELF_PATH" --green "$table" --review "$mission" --suite-log "$log" 2>&1)" || rc=$?
    if [ "$rc" != "$want_rc" ] || [ "$(cat "$witness")" != "$check_ran" ] ||
       ! grep -qF "\"decision\":\"$decision\"" <<< "$output" || ! grep -qF "\"got\":\"$got\"" <<< "$output"; then
      printf 'suite provenance %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n%s\n' \
        "$cmd" "$want_rc" "$check_ran" "$rc" "$(cat "$witness")" "$output"
      exit 1
    fi
  done
)

suite_sensor_order_fixture() (
  local box="$1" repo="$1/repo" witness="$1/ran" mission=20260101-order
  local dir table scenario cell sha note log option rc output failed=0
  local producer_runs live_runs got want expected_rc evidence_rc decision ran initial
  local a='o=$(bash tests/check-a.sh 2>&1)' b='p=$(bash tests/check-b.sh 2>&1)'
  local count_b='grep -c "^  ok    second$" <<< "$p"'
  local counts='x=$(grep -c "^  ok    first$" <<< "$o"); y=$(grep -c "^  ok    second$" <<< "$p"); echo "$x $y"'
  local -a args
  shift
  dir="docs/handoffs/$mission"; table="$dir/checkpoint.md"
  mkdir -p "$repo/$dir" "$repo/tests" "$repo/.sdd" || exit 1
  CDPATH='' cd "$repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf '%s\n' '/.sdd/logs/' '/proof.txt' > .gitignore
  printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD="bash tests/run-all.sh"' > .sdd/config.sh
  printf 'echo b >> %q\nif grep -qx ready proof.txt; then echo "  ok    second"; else echo "  ok    other"; fi\n' \
    "$witness" > tests/check-b.sh
  for scenario in "$@"; do
    cell="$a; $b; $counts"; want='1 1'; producer_runs=$'b\na'; live_runs=$'a\nb'
    got='1 0'; expected_rc=1; evidence_rc=0
    printf 'echo a >> %q\necho "  ok    first"\n' "$witness" > tests/check-a.sh
    initial=ready
    case "$scenario" in
      prep*)
        producer_runs=$'prepare\na\nb'; initial=stale ;;
      control) producer_runs=$'a\nb'; got='1 1'; expected_rc=0 ;;
      control-one|dynamic-one) producer_runs=b; got=1; expected_rc=0 ;;
      *) printf '%s\n' 'echo stale > proof.txt' >> tests/check-a.sh ;;
    esac
    case "$scenario" in
      gap|prep-gap) producer_runs=$'a\nprepare\nb' ;;
      compatible) cell="$b; $a; $counts"; live_runs=$'b\na'; got='1 1'; expected_rc=0 ;;
      *-one) cell="$b; $count_b"; want=1; live_runs=b ;;
    esac
    if [[ "$scenario" == prep*-one ]]; then
      producer_runs=$'prepare\nb'; got=0; evidence_rc=1
    fi
    {
      printf '%s\n' 'set -euo pipefail' 'ROOT="$PWD"'
      if [ "$scenario" = buffered ]; then
        printf '%s\n' 'b=$(bash tests/check-b.sh)' 'a=$(bash tests/check-a.sh)' \
          'run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; case "$1" in first) echo "$a"; echo "sdd:suite-order-v1 serial";; last) echo "$b";; esac; }' \
          'run "first" "$ROOT/tests/check-a.sh"' 'run "last" "$ROOT/tests/check-b.sh"'
      else
        printf '%s\n' 'echo "sdd:suite-order-v1 serial"' \
          'run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }'
        case "$scenario" in
          prep|prep-one) printf '%s\n' 'run "prepare" "$ROOT/tests/reset.sh"' ;;
          prep-unlisted) printf '%s\n' 'run prepare "$ROOT/tests/reset.sh"' ;;
          prep-silent) printf '%s\n' 'run "prepare" "$ROOT/tests/reset.sh" >/dev/null' ;;
          prep-direct|prep-direct-one) printf '%s\n' 'bash "$ROOT/tests/reset.sh"' ;;
          prep-hidden|prep-hidden-one) printf '%s\n' 'run prepare "$ROOT/tests/reset.sh" >/dev/null' ;;
        esac
        if [ "$scenario" = dynamic-one ]; then
          printf '%s\n' 'run "$step_name" "$ROOT/tests/check-b.sh"'
        elif [[ "$scenario" == *-one ]]; then
          printf '%s\n' 'run "last" "$ROOT/tests/check-b.sh"'
        elif [ "$scenario" = prep-gap ]; then
          printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"' 'bash "$ROOT/tests/reset.sh"' \
            'run "last" "$ROOT/tests/check-b.sh"'
        elif [[ "$scenario" == prep* || "$scenario" == control ]]; then
          printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"' 'run "last" "$ROOT/tests/check-b.sh"'
        elif [ "$scenario" = gap ]; then
          printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"' 'run "reset" "$ROOT/tests/reset.sh"' \
            'run "last" "$ROOT/tests/check-b.sh"'
        else
          printf '%s\n' 'run "last" "$ROOT/tests/check-b.sh"' 'run "first" "$ROOT/tests/check-a.sh"'
        fi
      fi
      printf '%s\n' 'printf "\n\033[32m\033[1msuite green\033[0m\n"'
    } > tests/run-all.sh
    printf 'echo prepare >> %q\necho ready > proof.txt\n' "$witness" > tests/reset.sh
    cp_head "$table"
    cp_row "$table" I1 "\`$cell\` → \`$want\`"
    git add -A && git commit -qm fixture && sha="$(git rev-parse HEAD)" || exit 1
    printf '%s\n' "$initial" > proof.txt || exit 1
    : > "$witness"
    note="$(step_name='$step_name' bash "$ROOT/bin/sdd-worker" review-suite "$dir" "$sha" 2>"$box/producer")" ||
      { cat "$box/producer"; exit 1; }
    log="$(sed -n 's/^  its output: //p' <<< "$note")"
    if [ "$(cat "$log.head" 2>/dev/null)" != "$sha tests/run-all.sh" ] ||
       [ "$(cat "$witness")" != "$producer_runs" ]; then
      printf 'suite sensor order %s: incorrect producer evidence\n%s\n' "$scenario" "$note"
      exit 1
    fi
    for option in live suite; do
      args=(); decision=executed; ran="$live_runs"; rc=0
      if [ "$option" = suite ]; then
        args=(--suite-log "$log")
        case "$scenario" in
          compatible|control|control-one) decision=suite; ran='' ;;
        esac
      fi
      printf '%s\n' "$initial" > proof.txt || exit 1
      : > "$witness"
      output="$(SDD_TEST_JOBS=1 bash "$SELF_PATH" --green "$table" --review "$mission" "${args[@]}" 2>&1)" || rc=$?
      if [ "$rc" != "$expected_rc" ] || [ "$(cat "$witness")" != "$ran" ] ||
         ! grep -qF "\"decision\":\"$decision\"" <<< "$output" ||
         ! grep -qF "\"got\":\"$got\",\"rc\":$evidence_rc" <<< "$output"; then
        printf 'suite sensor order %s %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n%s\n' \
          "$scenario" "$option" "$expected_rc" "$ran" "$rc" "$(cat "$witness")" "$output"
        failed=1
      fi
    done
  done
  exit "$failed"
)

suite_step_boundary_fixture() (
  local box="$1" mission=20260101-step-boundary witness="$1/ran"
  local dir="docs/handoffs/$mission" table scenario note log sha mode rc output
  local got expected_rc decision ran failed=0
  local -a args
  table="$dir/checkpoint.md"
  mkdir -p "$box/repo/$dir" "$box/repo/tests" "$box/repo/.sdd" || exit 1
  CDPATH='' cd "$box/repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf '%s\n' '/.sdd/logs/' > .gitignore
  printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD="bash tests/run-all.sh"' > .sdd/config.sh
  printf 'ready\n' > producer-input.txt
  printf '%s\n' ':' > tests/check-b.sh
  cp_head "$table"
  cp_row "$table" I1 '`o=$(bash tests/check-a.sh 2>&1); grep -c "^  ok    ready$" <<< "$o"` → `1`'
  for scenario in producer-final producer-between sensor-final sensor-between; do
    printf 'echo a >> %q\necho "  info  the sensor ran"\n' "$witness" > tests/check-a.sh
    {
      printf '%s\n' 'set -euo pipefail' 'ROOT="$PWD"' 'echo "sdd:suite-order-v1 serial"'
      printf '%s\n' 'run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }'
      printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"'
      if [[ "$scenario" == producer-* ]]; then
        printf '%s\n' 'test "$(cat producer-input.txt)" = ready' 'echo "  ok    ready"'
      else
        printf '%s\n' 'echo "  ok    ready"' >> tests/check-a.sh
      fi
      if [[ "$scenario" == *-between ]]; then printf '%s\n' 'run "second" "$ROOT/tests/check-b.sh"'; fi
      printf '%s\n' 'printf "\n\033[32m\033[1msuite green\033[0m\n"'
    } > tests/run-all.sh
    git add -A && git commit -qm fixture && sha="$(git rev-parse HEAD)" || exit 1
    : > "$witness"
    note="$(bash "$ROOT/bin/sdd-worker" review-suite "$dir" "$sha" 2>"$box/producer")" ||
      { cat "$box/producer"; exit 1; }
    log="$(sed -n 's/^  its output: //p' <<< "$note")"
    if [ "$(cat "$log.head" 2>/dev/null)" != "$sha tests/run-all.sh" ] ||
       [ "$(cat "$witness")" != a ] || ! grep -Fxq '  ok    ready' "$log"; then
      printf 'suite step boundary %s: invalid producer evidence\n%s\n' "$scenario" "$note"
      exit 1
    fi
    for mode in live suite; do
      args=(); decision=executed; ran=a; got=0; expected_rc=1
      if [ "$mode" = suite ]; then args=(--suite-log "$log"); fi
      if [[ "$scenario" == sensor-* ]]; then
        got=1; expected_rc=0
        if [ "$mode" = suite ]; then decision=suite; ran=''; fi
      fi
      : > "$witness"; rc=0
      output="$(SDD_TEST_JOBS=1 bash "$SELF_PATH" --green "$table" --review "$mission" "${args[@]}" 2>&1)" || rc=$?
      if [ "$rc" != "$expected_rc" ] || [ "$(cat "$witness")" != "$ran" ] ||
         ! grep -qF "\"decision\":\"$decision\"" <<< "$output" ||
         ! grep -qF "\"got\":\"$got\",\"rc\":$expected_rc" <<< "$output"; then
        printf 'suite step boundary %s %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n%s\n' \
          "$scenario" "$mode" "$expected_rc" "$ran" "$rc" "$(cat "$witness")" "$output"
        failed=1
      fi
    done
  done
  exit "$failed"
)

suite_gate_preflight_fixture() (
  local box="$1" mission=20260101-gate-preflight
  local dir="docs/handoffs/$mission" table scenario file sha note log jobs decision want runs output rc replay_rc
  local witness="$box/ran"
  table="$dir/checkpoint.md"
  mkdir -p "$box/repo"/{.sdd,bin,tests,"$dir"} || exit 1
  CDPATH='' cd "$box/repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf '%s\n' '/.sdd/logs/' '/proof.txt' > .gitignore
  printf '%s\n' 'PROJECT_NAME=fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD="tests/run-all.sh"' > .sdd/config.sh
  for file in "$ROOT"/tests/*.sh "$ROOT"/bin/{sdd,sdd-worker,sdd-link-agents}; do
    printf '%s\n' '#!/usr/bin/env bash' ':' > "${file#"$ROOT"/}" || exit 1
    chmod +x "${file#"$ROOT"/}" || exit 1
  done
  printf '%s\n' 'pass' > bin/sdd-coordination.py
  printf '#!/usr/bin/env bash\necho checkpoint >> %q\nif grep -qx ready proof.txt; then echo "  ok    eligible"; fi\n' \
    "$witness" > tests/check-checkpoint.sh
  cp_head "$table"
  cp_row "$table" I1 '`o=$(bash tests/check-checkpoint.sh 2>&1); grep -c "^  ok    eligible$" <<< "$o"` → `1`'
  for scenario in serial parallel missing-syntax duplicate-syntax extra-syntax changed-runner changed-pool changed-isolation; do
    cp "$ROOT"/tests/{run-all,pool,isolate-git}.sh tests/ || exit 1
    jobs=1; decision=suite; want=1; runs=''; rc=0
    case "$scenario" in
      parallel) jobs=2; decision=executed; runs=checkpoint ;;
      *-syntax) decision=executed; runs=checkpoint ;;
      changed-*)
        case "$scenario" in
          changed-runner) file=tests/run-all.sh ;;
          changed-pool) file=tests/pool.sh ;;
          changed-isolation) file=tests/isolate-git.sh ;;
        esac
        sed -i '2i printf "ready\\n" > proof.txt' "$file" || exit 1
        decision=executed; want=0; runs=checkpoint; rc=1 ;;
    esac
    git add -A && git commit -qm fixture --allow-empty && sha="$(git rev-parse HEAD)" || exit 1
    printf 'ready\n' > proof.txt
    if [[ "$scenario" == changed-* ]]; then printf 'stale\n' > proof.txt; fi
    : > "$witness"
    note="$(SDD_TEST_JOBS="$jobs" SDD_TEST_SLOTS="$box/slots" bash "$ROOT/bin/sdd-worker" review-suite "$dir" "$sha" 2>"$box/producer")" ||
      { cat "$box/producer"; exit 1; }
    log="$(sed -n 's/^  its output: //p' <<< "$note")"
    if [ "$(cat "$log.head" 2>/dev/null)" != "$sha tests/run-all.sh" ] ||
       [ "$(cat "$witness")" != checkpoint ] || ! grep -Fxq '  ok    eligible' "$log"; then
      printf 'gate preflight %s: invalid producer evidence\n%s\n' "$scenario" "$note"
      exit 1
    fi
    if [[ "$scenario" == changed-* ]]; then printf 'stale\n' > proof.txt; fi
    case "$scenario" in
      missing-syntax) sed -i '/▸ runner syntax (bash -n)/d' "$log" || exit 1 ;;
      duplicate-syntax)
        awk '/▸ runner syntax \(bash -n\)/ { header = $0 } /suite green/ { print header } { print }' \
          "$log" > "$log.duplicate" && cp "$log.duplicate" "$log" || exit 1 ;;
      extra-syntax)
        awk '/▸ runner syntax \(bash -n\)/ { print "\033[1m▸ unexpected setup\033[0m" } { print }' \
          "$log" > "$log.extra" && cp "$log.extra" "$log" || exit 1 ;;
    esac
    : > "$witness"
    replay_rc=0
    output="$(SDD_TEST_JOBS=1 bash "$SELF_PATH" --green "$table" --review "$mission" --suite-log "$log" 2>&1)" || replay_rc=$?
    if [ "$replay_rc" != "$rc" ] || [ "$(cat "$witness")" != "$runs" ] ||
       ! grep -qF "\"decision\":\"$decision\"" <<< "$output" ||
       ! grep -qF "\"got\":\"$want\",\"rc\":$rc" <<< "$output"; then
      printf 'gate preflight %s: expected rc %s and runs [%s], got rc %s and runs [%s]\n%s\n' \
        "$scenario" "$rc" "$runs" "$replay_rc" "$(cat "$witness")" "$output"
      exit 1
    fi
  done
)

suite_projection_sharing_fixture() (
  local box="$1" mission=20260101-projection-sharing
  local table log="$1/suite.log" witness="$1/ran" sha scenario slots runs decision rc output records expected
  local -a args=()
  table="docs/handoffs/$mission/checkpoint.md"
  mkdir -p "$box/repo/$(dirname "$table")" "$box/repo/tests" || exit 1
  CDPATH='' cd "$box/repo" || exit 1
  git init -q -b main && git config user.name Fixture &&
    git config user.email fixture@example.invalid && git config core.hooksPath /dev/null || exit 1
  printf "echo a >> %q\nprintf '  ok    first\\n'\n" "$witness" > tests/check-a.sh
  {
    printf '%s\n' 'ROOT="$PWD"' 'echo "sdd:suite-order-v1 serial"' \
      'run() { printf "\n\033[1m▸ %s\033[0m\n" "$1"; bash "$2"; }'
    printf '%s\n' 'run "first" "$ROOT/tests/check-a.sh"' 'printf "\nsuite green\n"'
  } > tests/run-all.sh
  cp_head "$table"
  cp_row "$table" I1 '`o=$(bash tests/check-a.sh 2>&1); grep -c "^  ok    absent$" <<< "$o"` → `1`'
  cp_row "$table" I2 '`o=$(bash tests/check-a.sh 2>&1); grep -c "^  ok    other$" <<< "$o"` → `1`'
  cp_row "$table" I3 '`o=$(bash tests/check-a.sh 2>&1); grep -c "^  ok    absent$" <<< "$o"` → `0`'
  git add -A && git commit -qm fixture && sha="$(git rev-parse HEAD)" || exit 1
  bash tests/run-all.sh > "$log" || exit 1
  printf '%s tests/run-all.sh\n' "$sha" > "$log.head"
  for scenario in live suite serial; do
    args=(); slots=2; runs=a; decision=executed; rc=0
    if [ "$scenario" != live ]; then args=(--suite-log "$log"); decision=suite; fi
    if [ "$scenario" = serial ]; then slots=1; runs=$'a\na'; fi
    : > "$witness"
    output="$(SDD_TEST_JOBS="$slots" SDD_TEST_SLOTS="$box/slots" \
      bash "$SELF_PATH" --green "$table" --review "$mission" ${args[@]+"${args[@]}"} 2>&1)" || rc=$?
    records="$(sed -n 's/^<!-- sdd:check-evidence \(.*\) -->$/\1/p' <<< "$output" |
      jq -r '[.id, .decision, .got, .rc] | @tsv')" || exit 1
    printf -v expected 'I1\texecuted\t0\t1\nI2\texecuted\t0\t1\nI3\t%s\t0\t1' "$decision"
    if [ "$rc" != 1 ] || [ "$(cat "$witness")" != "$runs" ] || [ "$records" != "$expected" ]; then
      printf 'suite projection sharing %s: expected rc 1 and runs [%s], got rc %s and runs [%s]\n%s\n' \
        "$scenario" "$runs" "$rc" "$(cat "$witness")" "$output"
      exit 1
    fi
  done
)

selftest() {
  local box
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-checkpoint-probe-XXXXXX")" || return 89
  [ -d "$box" ] || return 89

  local blind="$box/blind.md" anchored="$box/anchored.md" nocaret="$box/nocaret.md"
  local thin="$box/thin.md" nogrep="$box/nogrep.md" nomerge="$box/nomerge.md"
  local piped="$box/piped.md" two="$box/two.md" onlyone="$box/onlyone.md"

  cp_head "$anchored"
  cp_row "$anchored" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '${OK_ANCHOR}alpha holds' <<< \"\$o\"\` → \`1\`"

  cp_head "$blind"
  cp_row "$blind" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c 'alpha holds' <<< \"\$o\"\` → \`1\`"

  cp_head "$nocaret"
  cp_row "$nocaret" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '  ok    alpha holds' <<< \"\$o\"\` → \`1\`"

  cp_head "$thin"
  cp_row "$thin" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '^  ok   alpha holds' <<< \"\$o\"\` → \`1\`"

  cp_head "$nogrep"
  cp_row "$nogrep" I1 "\`bash tests/check-a.sh >/dev/null 2>&1; echo \$?\` → \`0\`"

  # Greps, but reads a file the sensor wrote to stdout alone — no FAIL text in the stream. Note
  # the absence of a `|`: the runner's parser would split the cell on it, and the probe would then
  # be measuring rule 1 while claiming to measure rule 2's precondition.
  cp_head "$nomerge"
  cp_row "$nomerge" I1 "\`bash tests/check-a.sh > out.log; grep -c 'alpha holds' out.log\` → \`1\`"

  cp_head "$piped"
  printf '| I1 | slice | `o=$(bash tests/check-a.sh 2>&1); echo "$o" \\| grep -c x` | done | abc1234 |\n' \
    >> "$piped"

  cp_head "$two"
  cp_row "$two" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"; grep -c '${OK_ANCHOR}beta' <<< \"\$o\"\` → \`11\`"

  cp_head "$onlyone"
  cp_row "$onlyone" I1 "\`o=\$(bash tests/check-a.sh 2>&1); grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"; grep -c 'beta' <<< \"\$o\"\` → \`11\`"

  # ── the cell rule, one degradation at a time ──
  probe 'an anchored Check passes'            0 '1 under the anchor rule' "$anchored"
  probe 'a bare-text Check is caught'         1 "answers 'the assertion exists'" "$blind"
  probe 'dropping the caret is caught'        1 "answers 'the assertion exists'" "$nocaret"
  probe 'three spaces instead of four is caught' 1 "answers 'the assertion exists'" "$thin"
  probe 'no grep means the rule stays out'    0 '0 under the anchor rule' "$nogrep"
  probe 'no 2>&1 means the rule stays out'    0 '0 under the anchor rule' "$nomerge"
  probe 'a pipe inside the cell is caught'    1 'instead of 5' "$piped"
  probe 'two anchored greps pass'             0 '1 under the anchor rule' "$two"
  probe 'one of two greps unanchored is caught' 1 '1 of 2 pattern(s) anchored' "$onlyone"
  probe 'a checkpoint that does not exist'   94 'not readable' "$box/nowhere.md"

  # ── rule 2 reads the variable the merged output went into, not the whole cell (issue #258) ──
  # A grep that reads a file never sees FAIL text, so only the greps whose herestring reads a
  # variable captured with `2>&1` owe the anchor. Every shape the reader cannot follow falls back to
  # the cell rule, which is closed: each rc-1 probe below would pass on the reading path, so its rc
  # proves the fallback ran.
  local r2_p0="$PROBES" r2_f0="$FAILS" r2
  r2="$box/r2-file.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); a=\$(grep -c '${OK_ANCHOR}x' <<< \"\$o\"); b=\$(grep -c foo f); echo \"\$a \$b\"\` → \`1 0\`"
  probe 'a grep that reads a file owes no anchor beside one that reads the merged output' \
    0 '1 under the anchor rule' "$r2"
  r2="$box/r2-blind.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'beta' <<< \"\$o\"; grep -c '${OK_ANCHOR}x' f\` → \`1 1\`"
  probe 'the unanchored grep of the merged output is caught, whatever anchor another grep carries' \
    1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-loose.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`bash t.sh > out.log 2>&1; grep -c 'alpha' out.log\` → \`1\`"
  probe 'a merge outside a capture falls back to the cell rule' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-leak.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); echo \"\$o\" > f; grep -c x f\` → \`1\`"
  probe 'a merged variable read anywhere but a grep herestring falls back' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-inner.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`n=\$(grep -c x <<< \"\$(bash t.sh 2>&1)\"); echo \"\$n\"\` → \`1\`"
  probe 'a capture that merges and greps falls back' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-quoted.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 'a)b' 2>&1); grep -c '${OK_ANCHOR}a (b); c' <<< \"\$o\"; grep -c 'x;y' f\` → \`1 0\`"
  probe 'a paren or a semicolon inside quotes splits nothing' 0 '1 under the anchor rule' "$r2"
  r2="$box/r2-clean.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh \$(echo a) 2>&1); p=\$(cat f); grep -c '${OK_ANCHOR}a' <<< \"\$o\"; grep -c x <<< \"\$p\"\` → \`1 0\`"
  probe 'a variable captured without the merge owes no anchor, nested parens included' \
    0 '1 under the anchor rule' "$r2"
  r2="$box/r2-open.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1; grep -c x <<< \"\$o\"\` → \`1\`"
  probe 'a capture that never closes falls back' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-concat.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); p=a; grep -c '${OK_ANCHOR}x' <<< \"\$o\$p\"; grep -c y f\` → \`1 0\`"
  probe 'a herestring that concatenates the merged variable falls back' 1 '1 of 2 pattern(s) anchored' "$r2"
  r2="$box/r2-dq.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\"\$(bash t.sh 2>&1)\"; grep -c '${OK_ANCHOR}a' <<< \"\${o}\"; grep -c x f\` → \`1 0\`"
  probe 'a capture inside double quotes taints its name, and a braced read is a read' 0 '1 under the anchor rule' "$r2"
  # Without the single quotes the first `$(` opens a capture that swallows the real merge into a
  # file, and the unanchored grep of that file passes — the fail-open the sabotage pass found.
  r2="$box/r2-sq.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`echo ' o=\$('; bash t.sh > out 2>&1; echo ')'; grep -c x out\` → \`1\`"
  probe 'a $( inside single quotes opens no capture' 1 '0 of 1 pattern(s) anchored' "$r2"
  # The final review of lote 8 (2026-10-15) reproduced two fail-opens. A name the reader never sees
  # written — `${!v}`, a nameref, an `eval` — read the merged stream with no rule at all:
  r2="$box/r2-indirect.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); v=o; grep -c x <<< \"\${!v}\"\` → \`1\`"
  probe 'an indirect expansion falls back to the cell rule' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-nameref.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); declare -n r=o; grep -c x <<< \"\$r\"\` → \`1\`"
  probe 'a nameref falls back to the cell rule' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-eval.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); n=o; eval \"grep -c x <<< \\\${\$n}\"\` → \`1\`"
  probe 'an eval falls back to the cell rule' 1 '0 of 1 pattern(s) anchored' "$r2"
  # And one anchored pattern carried a second, blind one through the same grep, on both paths.
  r2="$box/r2-two-e.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -e '^ ✓ a' -e 'caso' <<< \"\$o\"\` → \`1\`"
  probe 'a second quoted -e rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-bare-e.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -e '^ ✓ a' -e caso <<< \"\$o\"\` → \`1\`"
  probe 'a second unquoted -e rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-regexp.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c --regexp='^ ✓ a' --regexp=caso <<< \"\$o\"\` → \`1\`"
  probe 'a second --regexp rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-file-f.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' -f pats.txt <<< \"\$o\"\` → \`1\`"
  probe 'patterns from -f ride on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-glued-e.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -e '^ ✓ a' -ecaso <<< \"\$o\"\` → \`1\`"
  probe 'a pattern glued to -e with no quote rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  # grep takes its options anywhere, the herestring's operand included: only that one word is skipped.
  r2="$box/r2-after-hs-e.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -e 'caso' <<< \"\$o\" -e '^ ✓ a'\` → \`1\`"
  probe 'an -e after the herestring is read too' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-after-hs-f.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' <<< \"\$o\" -f pats.txt\` → \`1\`"
  probe 'an -f after the herestring is read too' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-hs-anchor.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"${OK_ANCHOR}\$o\"\` → \`1\`"
  probe 'the herestring operand is no pattern, whatever it opens with' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-hs-anchor-sq.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< '${OK_ANCHOR}'\"\$o\"\` → \`1\`"
  probe 'a single-quoted part of the herestring operand is no pattern either' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-hs-option.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' <<< -e\$o\` → \`1\`"
  probe 'the herestring operand is no option either' 0 '1 under the anchor rule' "$r2"
  r2="$box/r2-after-hs-pat.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -c <<< \"\$o\" '${OK_ANCHOR}x'\` → \`1\`"
  probe 'an anchored pattern after the herestring anchors' 0 '1 under the anchor rule' "$r2"
  # Two options change what an anchored pattern means (Codex on PR #267): `-F` reads the caret as a
  # literal, so the count is 0 whether the case passed or failed; `-v` counts every other line.
  r2="$box/r2-fixed.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -cF '^ ✓ caso' <<< \"\$o\"\` → \`0\`"
  probe 'a -F pattern anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-fixed-long.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep --fixed-strings -c '^ ✓ caso' <<< \"\$o\"\` → \`0\`"
  probe 'a --fixed-strings pattern anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-invert.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep -vc '${OK_ANCHOR}x' <<< \"\$o\"\` → \`3\`"
  probe 'an inverted match anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-invert-long.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`bash t.sh > out 2>&1; grep --invert-match -c '${OK_ANCHOR}x' out\` → \`3\`"
  probe 'the cell rule refuses --invert-match too' 1 '0 of 1 pattern(s) anchored' "$r2"
  # GNU grep takes an unambiguous PREFIX of a long option as the option (Codex on PR #267, fourth
  # round, measured on grep 3.11): `--fixed` is `--fixed-strings`, `--inv` is `--invert-match`.
  r2="$box/r2-fixed-abbr.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep --fixed -c '^ ✓ caso' <<< \"\$o\"\` → \`0\`"
  probe 'an abbreviated --fixed-strings anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-invert-abbr.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep --inv -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`3\`"
  probe 'an abbreviated --invert-match anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-file-abbr.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(bash t.sh 2>&1); grep --file=pats.txt -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a --file= pattern rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-regexp-abbr.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c --reg='caso' -e '^ ✓ a' <<< \"\$o\"\` → \`1\`"
  probe 'an abbreviated --regexp counts as a pattern' 1 '0 of 1 pattern(s) anchored' "$r2"
  # The controls: a long option that is no prefix of those four, and the `--` that ends the options
  # (7 real Check cells write it), still let an anchored pattern anchor.
  r2="$box/r2-long-count.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep --count '^ ✓ pass' <<< \"\$o\"\` → \`1\`"
  probe 'a harmless long option leaves the anchor alone' 0 '1 under the anchor rule' "$r2"
  r2="$box/r2-dashdash.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -- '^ ✓ pass' <<< \"\$o\"\` → \`1\`"
  probe 'the -- that ends the options leaves the anchor alone' 0 '1 under the anchor rule' "$r2"
  # egrep is grep -E and fgrep is grep -F: read like the grep they spell, not left to the substring
  # count of the cell rule, which counted them while the reader did not (Codex, same round).
  r2="$box/r2-egrep.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); egrep -c '^ ✓ pass' <<< \"\$o\"\` → \`1\`"
  probe 'an anchored egrep anchors' 0 '1 under the anchor rule' "$r2"
  r2="$box/r2-egrep-blind.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); egrep -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe 'a blind egrep is refused' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-fgrep.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); fgrep -c '^ ✓ pass' <<< \"\$o\"\` → \`0\`"
  probe 'an fgrep anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-egrep-cell.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`npm test > out.log 2>&1; egrep -c '^ ✓ a' out.log\` → \`1\`"
  probe 'the cell rule reads an anchored egrep as anchored' 0 '1 under the anchor rule' "$r2"
  # An ANSI-C quote can hold a newline, and grep reads one pattern per line of its pattern (Codex on
  # PR #267, third round): the anchor of the first line rode for the second.
  r2="$box/r2-ansi.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c \$'^ ✓ pass\\ncaso' <<< \"\$o\"\` → \`0\`"
  probe 'an ANSI-C quoted pattern anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-ansi-glued.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✓ pass'\$'\\n''caso' <<< \"\$o\"\` → \`0\`"
  probe 'an ANSI-C piece glued to an anchored pattern anchors nothing' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-ansi-cell.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`npm test > out.log 2>&1; grep -c \$'^ ✓ a\\ncaso' out.log\` → \`1\`"
  probe 'the cell rule refuses an ANSI-C quoted pattern too' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-ansi-hs.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✓ pass' <<< \$'\\n'\"\$o\"\` → \`1\`"
  probe 'an ANSI-C quote in the herestring operand is no pattern' 0 '1 under the anchor rule' "$r2"
  # The flag is per grep: a refused ANSI-C row must not refuse the anchored row after it. Absence,
  # with I1's refusal as the witness that the needle is spelt right.
  r2="$box/r2-ansi-reset.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c \$'^ ✓ a\\ncaso' <<< \"\$o\"\` → \`0\`"
  cp_row "$r2" I2 "\`o=\$(npm test 2>&1); grep -c '^ ✓ b' <<< \"\$o\"\` → \`1\`"
  PROBES=$((PROBES + 1)); local out; out="$("$SELF_PATH" --check "$r2" 2>&1)"
  case "$out" in
    *'the Check of I2 '*|'') printf 'SENSOR-BROKEN: an ANSI-C row leaks its refusal into the next row\n%s\n' "$out" >&2
                            FAILS=$((FAILS + 1)); fail_rc 91 ;;
    *'the Check of I1 '*) ;;
    *) printf 'SENSOR-BROKEN: an ANSI-C row next to an anchored one is not refused\n%s\n' "$out" >&2
       FAILS=$((FAILS + 1)); fail_rc 91 ;;
  esac
  r2="$box/r2-two-anchored.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`o=\$(npm test 2>&1); grep -c -e '^ ✓ a' -e '^ ✓ b' <<< \"\$o\"\` → \`2\`"
  probe 'every -e anchored passes' 0 '1 under the anchor rule' "$r2"
  r2="$box/r2-loose-two-e.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`npm test > out.log 2>&1; grep -c -e '^ ✓ a' -e 'caso' out.log\` → \`1\`"
  probe 'the cell rule reads every pattern of a grep too' 1 '0 of 1 pattern(s) anchored' "$r2"
  r2="$box/r2-loose-echo.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`bash t.sh > out 2>&1; echo '${OK_ANCHOR}x'; grep -c 'y' out\` → \`1\`"
  probe 'the cell rule counts an anchor only inside a grep' 1 '0 of 1 pattern(s) anchored' "$r2"
  # The control the kit's own checkpoints hold (F1 of the 2026-08-16 mission): a quoted FILE beside
  # the anchored pattern is no pattern, and owes no anchor.
  r2="$box/r2-loose-file.md"; cp_head "$r2"
  cp_row "$r2" I1 "\`l=\$(mktemp); bash t.sh >\"\$l\" 2>&1; a=\$(grep -c '${OK_ANCHOR}x' \"\$l\"); echo \"\$a\"\` → \`1\`"
  probe 'a quoted file beside the anchored pattern owes nothing' 0 '1 under the anchor rule' "$r2"
  [ "$FAILS" -eq "$r2_f0" ] && \
    rule_ok "the anchor rule reads the variable the merged output went into, not the whole cell ($((PROBES - r2_p0)) probe(s))"

  # ── the pass mark of a test runner anchors like the ok prefix (issue #249) ──
  # `^`, blanks, then U+2713 and a blank: the mark vitest and Playwright print before a case that
  # passed, and that no failure line opens with. Each rc-1 probe is one step off that shape.
  local r3_p0="$PROBES" r3_f0="$FAILS" r3
  r3="$box/r3-vitest.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✓ src/a.test.ts > caso' <<< \"\$o\"\` → \`1\`"
  probe 'the vitest pass mark, one blank after the caret, anchors' 0 '1 under the anchor rule' "$r3"
  r3="$box/r3-playwright.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npx playwright test 2>&1); grep -c '^  ✓ ' <<< \"\$o\"\` → \`1\`"
  probe 'the Playwright pass mark, two blanks after the caret, anchors' 0 '1 under the anchor rule' "$r3"
  r3="$box/r3-tight.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the pass mark right after the caret anchors' 0 '1 under the anchor rule' "$r3"
  # The shape the FAIL message names, written literally: ` *` is still blanks before the mark.
  r3="$box/r3-blankstar.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ *✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the blank-star the message names anchors' 0 '1 under the anchor rule' "$r3"
  # A star with no blank before it may quantify the caret away in an ERE or a PCRE.
  r3="$box/r3-caretstar.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^*✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'a star right after the caret is caught' 1 '0 of 1 pattern(s) anchored' "$r3"
  r3="$box/r3-nocaret.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c ' ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'a pass mark without the caret is caught, and the message names both anchors' \
    1 '0 of 1 pattern(s) anchored on the ok prefix or on a pass mark' "$r3"
  r3="$box/r3-inside.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ x ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'a pass mark past the start of the pattern is caught' 1 '0 of 1 pattern(s) anchored' "$r3"
  r3="$box/r3-failmarks.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ × caso' <<< \"\$o\"; grep -c '^  ✘ caso' <<< \"\$o\"\` → \`1 1\`"
  probe 'the fail marks of vitest and Playwright anchor nothing' 1 '0 of 2 pattern(s) anchored' "$r3"
  r3="$box/r3-heavy.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✔ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the heavy check mark (U+2714), which no measured runner prints, is caught' \
    1 '0 of 1 pattern(s) anchored' "$r3"
  r3="$box/r3-blind.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe 'the bare case name of a runner is still caught' 1 '0 of 1 pattern(s) anchored' "$r3"
  # A quantifier on the mark matches every line that opens with a blank, `  FAIL  ` included: the
  # blank after the mark is what keeps one out.
  r3="$box/r3-star.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✓* caso' <<< \"\$o\"\` → \`1\`"
  probe 'a quantifier on the pass mark is caught' 1 '0 of 1 pattern(s) anchored' "$r3"
  # Copied from the source, with the mission slug and the test file renamed: row I1 of the LH-4
  # checkpoint under lighthouse_project/docs/handoffs/ (the mission of 2026-09-27), one of the 10
  # cells it refused before lote 8. It passes only with the reader (a grep of a file beside the
  # capture) and the mark together.
  r3="$box/r3-lh4.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`grep -c '^issue: LH-4\$' docs/handoffs/m/10-ticket.md\` → \`1\`; \`o=\$(npm run test -w packages/frontend 2>&1); grep -c '^ ✓ src/test/a.test.tsx > ' <<< \"\$o\"\` → \`7\`"
  probe 'a target Check that reads a file and the vitest mark passes' 0 '1 under the anchor rule' "$r3"
  # The cell rule counts the same anchors: a merge outside a capture keeps it, with either quote.
  r3="$box/r3-loose.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`npm test > out.log 2>&1; grep -c '^ ✓ a' out.log; grep -c \"^ ✓ b\" out.log\` → \`1 1\`"
  probe 'the cell rule counts the pass mark, in either quote' 0 '1 under the anchor rule' "$r3"
  r3="$box/r3-loose-blind.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`npm test > out.log 2>&1; grep -c ' ✓ a' out.log\` → \`1\`"
  probe 'the cell rule still catches a pass mark without the caret' 1 '0 of 1 pattern(s) anchored' "$r3"
  # A caret alone is no anchor on this path either: the sabotage pass found the count taking every
  # `'^` while the reader's predicate went unasked.
  r3="$box/r3-loose-caret.md"; cp_head "$r3"
  cp_row "$r3" I1 "\`bash t.sh > out.log 2>&1; grep -c '^  ok   a' out.log; grep -c '^ x ✓ b' out.log\` → \`1 1\`"
  probe 'the cell rule asks the same predicate of every caret' 1 '0 of 2 pattern(s) anchored' "$r3"
  [ "$FAILS" -eq "$r3_f0" ] && \
    rule_ok "a pass mark of a test runner at the start of a line anchors like the ok prefix ($((PROBES - r3_p0)) probe(s))"

  # ── every spelling that merges stderr into stdout puts the cell under the rule (issue #269) ──
  # Measured on bash 5.2.21: twelve spellings besides `2>&1` send the FAIL text where the stdout
  # goes, and the precondition read only that literal. A merge inside a capture taints its name;
  # one into a file (`&>f`, `>&f`) reaches the cell rule. The controls reach no grep: the null
  # device, a duplication onto another descriptor, a closed stderr. No expected value here is a
  # zero, so no fixture rides on the exemption of a pair that expects only zeros.
  local mg_p0="$PROBES" mg_f0="$FAILS" mg mg_g mg_k=0
  # A word after `2>&` or `2<&` is a descriptor known only at run time (`2<&$one` merges, measured).
  for mg_g in '2>& 1' '2>&1-' '2<&1' '2>&01' '2>&"1"' '2>&$one' '2<&$one'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-capture$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`o=\$(bash t.sh $mg_g); grep -c 'alpha' <<< \"\$o\"\` → \`1\`"
    probe "a capture merged with '$mg_g' owes the anchor" 1 '0 of 1 pattern(s) anchored' "$mg"
  done
  # `&>1` and `&>-` name files (measured: both streams land in them); only `>&` reads a digit or a
  # `-` as a descriptor. And the null device is the exact word, never a path that opens with it.
  for mg_g in '&>f' '&> f' '&>>f' '>&f' '>& f' '1>&f' '&>1' '&>/dev/null.log'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-file$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`bash t.sh $mg_g; grep -c 'alpha' f\` → \`1\`"
    probe "a merge into a file with '$mg_g' reaches the cell rule" 1 '0 of 1 pattern(s) anchored' "$mg"
  done
  # A new spelling taints the name the way `2>&1` does, so the grep of a file beside it owes nothing:
  # read only as a merge left outside the captures, the cell would fall back and refuse `b`.
  mg="$box/mg-taint.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`o=\$(bash t.sh 2<&1); a=\$(grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"); b=\$(grep -c 'beta' f); echo \"\$a \$b\"\` → \`1 0\`"
  probe "a capture merged with '2<&1' taints its name like '2>&1'" 0 '1 under the anchor rule' "$mg"
  # The same with the operator as the first character of the capture's text (`&>f cmd` is valid).
  mg="$box/mg-taint-head.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`o=\$(&>f bash t.sh; cat f); a=\$(grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"); b=\$(grep -c 'beta' g); echo \"\$a \$b\"\` → \`1 0\`"
  probe 'a merge at the first character of a capture taints its name' 0 '1 under the anchor rule' "$mg"
  # There is no character before it, so the last one of the text (`2`) is never read in its place:
  # `>&1` sends stdout onto itself, and `o` stays clean.
  mg="$box/mg-head-nothing.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`o=\$(>&1 bash t.sh 2); p=\$(bash u.sh 2>&1); a=\$(grep -c '${OK_ANCHOR}x' <<< \"\$p\"); b=\$(grep -c 'y' <<< \"\$o\"); echo \"\$a \$b\"\` → \`1 1\`"
  probe 'an operator at the first character reads no descriptor before it' 0 '1 under the anchor rule' "$mg"
  # `2>&3` and `2>&10` duplicate onto a third descriptor, which this reader does not follow (a
  # declared limit); `&> /dev/null` checks the blanks before the target are skipped.
  for mg_g in '&>/dev/null' '&> /dev/null' '>&2' '1>&2' '2>&-' '2>&3' '2>&10' '3>&1'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-none$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`bash t.sh $mg_g; grep -c 'alpha' f\` → \`1\`"
    probe "'$mg_g' merges nothing a grep reads" 0 '0 under the anchor rule' "$mg"
  done
  # The word after the null device ends at a `;` (above), a `&`, a backtick, a blank or a `)`, and
  # at the end of a capture's own text.
  mg="$box/mg-null-amp.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`bash t.sh &>>/dev/null&& grep -c 'alpha' f\` → \`1\`"
  probe "'&>>/dev/null' before a '&' merges nothing" 0 '0 under the anchor rule' "$mg"
  mg="$box/mg-null-tick.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`grep -c 'alpha' f\`; \`bash t.sh >&/dev/null\` → \`1\`"
  probe "'>&/dev/null' before a backtick merges nothing" 0 '0 under the anchor rule' "$mg"
  mg="$box/mg-null-blank.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`bash t.sh &>/dev/null && grep -c 'alpha' f\` → \`1\`"
  probe "'&>/dev/null' before a blank merges nothing" 0 '0 under the anchor rule' "$mg"
  # Modelled on the gates lighthouse_project silences inside a capture in its AMEP missions. The
  # capture is read by no grep, so it pins the null device only through the precondition.
  mg="$box/mg-null-lh.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`q=\$(npm run lint &>/dev/null && echo OK); o=\$(npm test 2>/dev/null); grep -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe 'a capture of gates silenced into the null device merges nothing' 0 '0 under the anchor rule' "$mg"
  mg="$box/mg-null-capture.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`o=\$(bash t.sh 2>&1); q=\$(bash u.sh &>/dev/null); grep -c '${OK_ANCHOR}x' <<< \"\$o\"; grep -c 'caso' <<< \"\$q\"\` → \`1 1\`"
  probe 'a capture silenced into the null device taints nothing' 0 '1 under the anchor rule' "$mg"
  # The stderr redirected onto a path of the stdout merges too (Codex on PR #274, round 1; measured
  # on bash 5.2.21): `/dev/stdout`, `/dev/fd/1` or `/proc/self/fd/1` behind `2>`, `2>>`, `2>|` or
  # `2<>`, blanks before the path, quotes around it. And descriptor 1 of any entry of /proc (round
  # 3): another thread's, the shell's own by `$$`, a pid, a task.
  for mg_g in '2>/dev/stdout' '2>>/dev/stdout' '2<>/dev/stdout' '2> /dev/stdout' '2>/dev/fd/1' \
    '2>/proc/self/fd/1' '2>"/dev/stdout"' "2>'/dev/fd/1'" '2>/proc/thread-self/fd/1' \
    '2>/proc/$$/fd/1' '2>/proc/1234/fd/1' '2>/proc/self/task/77/fd/1'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-capture$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`o=\$(bash t.sh $mg_g); grep -c 'alpha' <<< \"\$o\"\` → \`1\`"
    probe "a capture merged with '$mg_g' owes the anchor" 1 '0 of 1 pattern(s) anchored' "$mg"
  done
  # The path ends at a `)` (above), at the end of a capture's own text (the taint below), and at a
  # `;`, a blank, a `&` or a backtick.
  for mg_g in '2>/dev/stdout;' '2>/dev/stdout &&' '2>/dev/stdout&&'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-file$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`bash t.sh $mg_g grep -c 'alpha' f\` → \`1\`"
    probe "a merge onto the stdout with '$mg_g' reaches the cell rule" 1 '0 of 1 pattern(s) anchored' "$mg"
  done
  mg="$box/mg-stdout-tick.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`grep -c 'alpha' f\`; \`bash t.sh 2>/dev/stdout\` → \`1\`"
  probe "'2>/dev/stdout' before a backtick merges" 1 '0 of 1 pattern(s) anchored' "$mg"
  mg="$box/mg-stdout-taint.md"; cp_head "$mg"
  cp_row "$mg" I1 "\`o=\$(bash t.sh 2>/dev/stdout); a=\$(grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"); b=\$(grep -c 'beta' f); echo \"\$a \$b\"\` → \`1 0\`"
  probe "a capture merged with '2>/dev/stdout' taints its name, and the anchor holds" \
    0 '1 under the anchor rule' "$mg"
  # Any other path is a file or another stream: the stderr's own, a terminal, a descriptor spelt
  # with a zero (`/dev/fd/01` does not open, measured), a longer path. So is the stdout sent onto
  # itself, beside a `2>` that takes the text past the cheap filter, and a descriptor that only
  # ends in `2` (`12>`).
  for mg_g in '2>/dev/stderr' '2>/dev/fd/2' '2>/dev/tty' '2>/dev/fd/01' '2>/dev/stdout.log' \
    '1>/dev/stdout 2>/dev/null' '>/dev/stdout 2>/dev/null' '12>/dev/stdout' '2>/proc/self/fd/2' \
    '2>/proc/self/fd/10'; do
    mg_k=$((mg_k + 1)); mg="$box/mg-none$mg_k.md"; cp_head "$mg"
    cp_row "$mg" I1 "\`o=\$(bash t.sh $mg_g); grep -c 'alpha' <<< \"\$o\"\` → \`1\`"
    probe "'$mg_g' merges nothing a grep reads" 0 '0 under the anchor rule' "$mg"
  done
  # A `|` splits the row (rule 1), so `2>|` and the `|` after the path are read in process.
  mg_merges 0 'o=$(bash t.sh 2>|/dev/stdout)'
  mg_merges 0 'bash t.sh 2>/dev/stdout| grep -c alpha'
  mg_merges 1 'o=$(bash t.sh 2>|/dev/stdout.log)'
  # The negative control, as wd_tok's: mg_merges has to SAY a mismatch.
  local mg_fs="$FAILS" mg_rc="$SELFTEST_RC"
  mg_merges 1 'bash t.sh 2>&1' 2>/dev/null
  if [ "$FAILS" -eq "$mg_fs" ]; then
    printf 'SENSOR-BROKEN: mg_merges passed an answer it was not given — its probes measure nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$mg_fs"; SELFTEST_RC="$mg_rc"
  fi
  [ "$FAILS" -eq "$mg_f0" ] && \
    rule_ok "every spelling that merges stderr into stdout puts the cell under the anchor rule ($((PROBES - mg_p0)) probe(s))"

  # ── a process substitution that takes stderr is a merge (issue #278, lote 10) ──
  # Measured on bash 5.2.21 (Codex on PR #274, round 5): behind `2>`, `2>>`, `2>|` or `2<>`, blanks
  # before it or none, a `>(…)` writes where the shell's stdout was, the capture included. Every
  # `>(…)` there counts, even one that merges nothing (`>(cat >/dev/null)`) and `2>>(cat)`, a syntax
  # error: the closed side. The controls send no stderr into one: the stdout's own, descriptor 1, a
  # descriptor that ends in `2`, a `>(…)` that is only an argument, and a quote between the `2` and
  # the `>(`, which leaves the stderr on another target (measured: none of them reaches the capture).
  local ps_p0="$PROBES" ps_f0="$FAILS" ps ps_g ps_k=0
  for ps_g in '2> >(cat)' '2>> >(cat)' '2<> >(cat)' '2>  >(tee x)' '2> >(cat >/dev/null)' '2>>(cat)'; do
    ps_k=$((ps_k + 1)); ps="$box/ps-capture$ps_k.md"; cp_head "$ps"
    cp_row "$ps" I1 "\`o=\$(bash t.sh $ps_g); grep -c 'alpha' <<< \"\$o\"\` → \`1\`"
    probe "a capture merged with '$ps_g' owes the anchor" 1 '0 of 1 pattern(s) anchored' "$ps"
  done
  ps="$box/ps-file.md"; cp_head "$ps"
  cp_row "$ps" I1 "\`bash t.sh 2> >(cat); grep -c 'alpha' f\` → \`1\`"
  probe "a merge into '>(cat)' outside a capture reaches the cell rule" 1 '0 of 1 pattern(s) anchored' "$ps"
  ps="$box/ps-anchor.md"; cp_head "$ps"
  cp_row "$ps" I1 "\`o=\$(bash t.sh 2> >(cat)); grep -c '${OK_ANCHOR}alpha' <<< \"\$o\"\` → \`1\`"
  probe "a capture merged with '2> >(cat)' holds the anchor" 0 '1 under the anchor rule' "$ps"
  # A `|` splits the row (rule 1), so `2>|` is read in process.
  mg_merges 0 'o=$(bash t.sh 2>| >(cat))'
  for ps_g in '> >(cat)' '1> >(cat)' '12> >(cat)' '2>/dev/null >(cat)' '2>"" >(cat)'; do
    ps_k=$((ps_k + 1)); ps="$box/ps-none$ps_k.md"; cp_head "$ps"
    cp_row "$ps" I1 "\`o=\$(bash t.sh $ps_g); grep -c 'alpha' <<< \"\$o\"\` → \`1\`"
    probe "'$ps_g' merges nothing a grep reads" 0 '0 under the anchor rule' "$ps"
  done
  [ "$FAILS" -eq "$ps_f0" ] && \
    rule_ok "a process substitution that takes stderr counts as a merge ($((PROBES - ps_p0)) probe(s))"

  # ── each word of a grep is read by its value, quotes and escapes removed (issue #270, half 1) ──
  # grep receives what bash hands it: quotes and escapes gone, glued parts joined, redirections
  # taken out. The reader kept the quoted literals and the unquoted skeleton of the words apart, so
  # a quoted option (`'-v'`, `"-F"`) was no option, an option's quoted argument (`--label=…`) and a
  # redirection's target were patterns, and an anchor written with escapes was none. No expected
  # value here is a zero, so no fixture rides on the exemption of a pair that expects only zeros.
  local wd_p0="$PROBES" wd_f0="$FAILS" wd wd_t wd_w
  wd="$box/wd-sq-v.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep '-v' -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`3\`"
  probe 'a quoted -v is the option it spells' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-dq-f.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(npm test 2>&1); grep \"-F\" -c '^ ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'a double-quoted -F is the option it spells' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-sq-inv.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep '--inv' -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`3\`"
  probe 'a quoted --inv is the option it abbreviates' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-label.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep --label='${OK_ANCHOR}x' -H -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe "an option's glued argument is no pattern" 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-escaped.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c ^\\ \\ ok\\ \\ \\ \\ x <<< \"\$o\"\` → \`1\`"
  probe 'an anchor written with escapes anchors' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-glued.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c '^  ok'\"    x\" <<< \"\$o\"\` → \`1\`"
  probe 'an anchor written in glued parts anchors' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-redir.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' 2>/dev/null <<< \"\$o\"\` → \`1\`"
  probe 'a redirection beside an anchored pattern leaves it anchored' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-redir-blank.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' 2> /dev/null <<< \"\$o\"\` → \`1\`"
  probe 'a redirection whose target is the next word leaves it anchored' 0 '1 under the anchor rule' "$wd"
  # The kit's own shape (I20 of 20261003-lote-3-a-catraca-desce): the anchor is literal, the rest
  # expands. Decision 8 (a) of lote 9: a pattern that OPENS with an expansion is refused.
  wd="$box/wd-dq-tail.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c \"${OK_ANCHOR}\$k x\" <<< \"\$o\"\` → \`1\`"
  probe 'a literal anchor before an expansion inside double quotes anchors' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-dq-head.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c \"\$p\" <<< \"\$o\"\` → \`1\`"
  probe 'a quoted pattern that opens with an expansion anchors nothing' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-raw-head.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c \$p <<< \"\$o\"\` → \`1\`"
  probe 'an unquoted expansion anchors nothing' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-glob.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}'* <<< \"\$o\"\` → \`1\`"
  probe 'an unquoted glob glued to an anchor anchors nothing' 1 '0 of 1 pattern(s) anchored' "$wd"
  # A redirection's target is no word of grep's argv, whatever it is named.
  wd="$box/wd-redir-target.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' 2>'${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe "a redirection's target is no pattern" 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-redir-target-next.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' 2> '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe "a redirection's target in the next word is no pattern either" 1 '0 of 1 pattern(s) anchored' "$wd"
  # Read by value, the pattern glued to -e or to --regexp= is the pattern it is, quoted or not; the
  # base read the quoted ones, and refused `-ec` (whose pattern is `c`) by the shape of the word.
  # `five` holds an `f`, a `v` and an `e`: the letters of the pattern are no options of the cluster.
  wd="$box/wd-e-glued.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e'${OK_ANCHOR}five' <<< \"\$o\"\` → \`1\`"
  probe 'an anchored pattern glued to -e anchors' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-regexp-glued.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c --regexp='${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'an anchored pattern glued to --regexp= anchors' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-e-glued-dq.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e\"${OK_ANCHOR}\$k\" <<< \"\$o\"\` → \`1\`"
  probe 'a double-quoted pattern glued to -e anchors on its literal prefix' 0 '1 under the anchor rule' "$wd"
  wd="$box/wd-e-glued-raw.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e'${OK_ANCHOR}x'* <<< \"\$o\"\` → \`1\`"
  probe 'a glob glued to the pattern of -e anchors nothing' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-regexp-next-blind.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c --regexp '${OK_ANCHOR}x' --regexp caso <<< \"\$o\"\` → \`1\`"
  probe 'a second --regexp whose pattern is the next word rides on no anchor' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-regexp-glued-blind.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c --regexp=caso '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a blind pattern glued to --regexp= is refused beside an anchored word' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-regexp-next.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c --regexp '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a --regexp whose pattern is the next word anchors' 0 '1 under the anchor rule' "$wd"
  # An option the reader cannot see whole is refused: an expansion could spell `-F` or `--file`.
  wd="$box/wd-opt-name.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep --\"\$x\" -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a long option whose name is an expansion is refused' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-opt-letters.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c\$f '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a short cluster holding an expansion is refused' 1 '0 of 1 pattern(s) anchored' "$wd"
  wd="$box/wd-e-cluster.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -ec '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a pattern glued to -e inside a cluster is read, and owes the anchor' 1 '0 of 1 pattern(s) anchored' "$wd"
  # The value of an ANSI-C quote is not decoded, so an operand holding one is refused: grep receives
  # `-v` here, and the anchored word beside it would count every other line.
  wd="$box/wd-ansi-option.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep \$'-v' -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`3\`"
  probe 'an ANSI-C quoted operand is refused, whatever it spells' 1 '0 of 1 pattern(s) anchored' "$wd"
  # An escaped `\$` is a literal dollar, and the `'…'` after it a plain quote: no ANSI-C quote.
  wd="$box/wd-escaped-ansi.md"; cp_head "$wd"
  cp_row "$wd" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x'\\\$'y' <<< \"\$o\"\` → \`1\`"
  probe "an escaped dollar before a quote is no ANSI-C quote" 0 '1 under the anchor rule' "$wd"
  # The words themselves, read in-process (see wd_tok): text after `grep`, TAB, the words wanted.
  while IFS=$'\t' read -r wd_t wd_w; do
    wd_tok "$wd_t" "$wd_w"
  done <<'WORDS'
 -c 'a b'"c\$d"e\ f	lit[-c|-c]lit[a bc$de f|a bc$de f] out=0 hs= rest=
 "a\"b\\c\$d\e\`" "a$ b"	lit[a"b\c$d\e`|a"b\c$d\e`]lit[a$ b|a$ b] out=0 hs= rest=
 -c "a`b	lit[-c|-c]raw[a<M>|a] out=0 hs= rest=`b
 -c "${a	lit[-c|-c]raw[<M>|] out=0 hs= rest=
 -c "$(a	lit[-c|-c]raw[<M>|] out=0 hs= rest=
 "^x$k y" "${k}" "$(c d)" "`c`" "$1"	dq[^x<M> y|^x]dq[<M>|]dq[<M>|]dq[<M>|]dq[<M>|] out=0 hs= rest=
 $p ${p} $(c d) $1 '^'* ?x [x] ~/f a~ {a,b} {a..c} {a}	raw[<M>|]raw[<M>|]raw[<M>|]raw[<M>|]raw[^<M>|^]raw[<M>x|]raw[<M>x]|]raw[<M>/f|]lit[a~|a~]raw[<M>|]raw[<M>|]lit[{a}|{a}] out=0 hs= rest=
 $'z' "a"$'\n' \$'z' $'a\'b' c $"x" $ a$	ansi[<M>|]ansi[a<M>|a]lit[$z|$z]ansi[<M>|]lit[c|c]lit[x|x]lit[$|$]lit[a$|a$] out=0 hs= rest=
 {a b,c} {a,b	lit[{a|{a]lit[b,c}|b,c}]lit[{a,b|{a,b] out=0 hs= rest=
 ${a:-${b}}x $ab.c (x) y	raw[<M>x|]raw[<M>.c|]raw[<M>|]lit[y|y] out=0 hs= rest=
 -c (x	lit[-c|-c]raw[<M>|] out=0 hs= rest=
 -c <(x	lit[-c|-c]raw[<M>|] out=0 hs= rest=
 -c ${a	lit[-c|-c]raw[<M>|] out=0 hs= rest=
 a\	lit[a\|a\] out=0 hs= rest=
 -c x 2>/dev/null 2> e <f <<< "$o" -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=0 hs=o rest=
 -c x <<<${o} >o	lit[-c|-c]lit[x|x] out=1 hs=o rest=
 -c x <<< "$o$p" 1>f	lit[-c|-c]lit[x|x] out=1 hs=? rest=
 -c x &>/dev/null -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=1 hs= rest=
 -c x &>>f	lit[-c|-c]lit[x|x] out=1 hs= rest=
 -c x >&2 -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=1 hs= rest=
 -c x >>f	lit[-c|-c]lit[x|x] out=1 hs= rest=
 -c x >|f -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=1 hs= rest=
 -c x 01>f	lit[-c|-c]lit[x|x] out=1 hs= rest=
 -c x 2>&1 3>f 10>f 21>f 2>>e <&0 <>f <<w -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=0 hs= rest=
 -c x>f a2>g '2'>h 2>i	lit[-c|-c]lit[x|x]lit[a2|a2]lit[2|2] out=1 hs= rest=
 -c x <(bash t.sh 2>&1) >(cat)	lit[-c|-c]lit[x|x]raw[<M>|]raw[<M>|] out=0 hs= rest=
 -c 'a;b' "c|d" e; grep y	lit[-c|-c]lit[a;b|a;b]lit[c|d|c|d]lit[e|e] out=0 hs= rest=; grep y
 -c x && y	lit[-c|-c]lit[x|x] out=0 hs= rest=&& y
 -c x) y	lit[-c|-c]lit[x|x] out=0 hs= rest=) y
 -c x | y	lit[-c|-c]lit[x|x] out=0 hs= rest=| y
 -c x&& y	lit[-c|-c]lit[x|x] out=0 hs= rest=&& y
 -c x&>f -v	lit[-c|-c]lit[x|x]lit[-v|-v] out=1 hs= rest=
 -c x|y	lit[-c|-c]lit[x|x] out=0 hs= rest=|y
 -c x` y	lit[-c|-c]lit[x|x] out=0 hs= rest=` y
 -c ab'x	lit[-c|-c]raw[ab<M>|ab] out=0 hs= rest=
 -c "ab	lit[-c|-c]raw[ab<M>|ab] out=0 hs= rest=
WORDS
  # The two blanks a table line cannot hold: a TAB inside the text, and a newline that ends it.
  wd_tok $' -c\tx' 'lit[-c|-c]lit[x|x] out=0 hs= rest='
  wd_tok $' -c x\ny' $'lit[-c|-c]lit[x|x] out=0 hs= rest=\ny'
  # The negative control: wd_tok has to SAY a mismatch, or every line above passes unread. Its
  # failure is the expected one, so the counters it moved are put back; a silent wd_tok is the red.
  local wd_fs="$FAILS" wd_rc="$SELFTEST_RC"
  wd_tok ' -c x' 'lit[-c|-c] out=0 hs= rest=' 2>/dev/null
  if [ "$FAILS" -eq "$wd_fs" ]; then
    printf 'SENSOR-BROKEN: wd_tok passed words it was not given — its probes measure nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$wd_fs"; SELFTEST_RC="$wd_rc"
  fi
  [ "$FAILS" -eq "$wd_f0" ] && \
    rule_ok "each word of a grep is read by its value, quotes and escapes removed ($((PROBES - wd_p0)) probe(s))"

  # ── grep's argv is read as getopt_long reads it, and only a pattern owes the anchor (issue #270,
  # half 2) ──
  # The words know their value; the role of each one comes from GNU grep 3.11's own table (R2_LONG
  # and its neighbours): an option, an option's argument, a pattern or a FILE. A word in its own
  # place that was no pattern counted as one, so a FILE beside a blind `-e`, or an option's argument
  # in the next word, named like an anchor passed; three spellings that disarm the caret were never
  # read (`--fixed-regexp`, `-z`, `-X fgrep`), and a FILE or an argument named `grep` was one more
  # grep. Three rows of the plan's table are probes of the groups above and are not repeated:
  # `-ec` (wd-e-cluster), `--regexp '…'` (wd-regexp-next) and `--fixed` (r2-fixed-abbr). No
  # expected value is a zero.
  local gt_p0="$PROBES" gt_f0="$FAILS" gt gt_t gt_w
  gt="$box/gt-label-next.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep --label '${OK_ANCHOR}x' -H -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe "an option's argument in the next word is no pattern" 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-e-file.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e 'caso' '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'with an -e, every operand is a FILE, whatever it is named' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-fixed-regexp.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep --fixed-regexp -c '^ ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the hidden --fixed-regexp is -F' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-fixed-r.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep --fixed-r -c '^ ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'a prefix of --fixed-regexp is -F' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-z.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -cz '${OK_ANCHOR}a.*b' <<< \"\$o\"\` → \`1\`"
  probe 'a -z pattern anchors only the start of the whole input' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-null-data.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep --null-data -c '${OK_ANCHOR}a.*b' <<< \"\$o\"\` → \`1\`"
  probe 'a --null-data pattern anchors nothing either' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-x-fgrep.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep -X fgrep -c '^ ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the fgrep matcher of -X is -F, and no second grep' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-x-fgrep-glued.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep -Xfgrep -c '^ ✓ caso' <<< \"\$o\"\` → \`1\`"
  probe 'the fgrep matcher glued to -X is -F' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-x-egrep.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep -X egrep -c '^ ✓ a' <<< \"\$o\"\` → \`1\`"
  probe 'the egrep matcher of -X leaves the anchor alone' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-x-bad.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep -X nope -c '^ ✓ a' <<< \"\$o\"\` → \`1\`"
  probe 'a matcher grep does not know is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-x-dq.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(npm test 2>&1); grep -X \"\$m\" -c '^ ✓ a' <<< \"\$o\"\` → \`1\`"
  probe 'a matcher the reader cannot see is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-file-grep.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -- '${OK_ANCHOR}x' grep <<< \"\$o\"\` → \`1\`"
  probe 'a FILE named grep is no second grep' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-ambiguous.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep --e '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'an ambiguous prefix is refused, as grep refuses it' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-unknown.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -K -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a letter grep does not know is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-colo.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c --colo=never '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a prefix of two spellings of one option resolves' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-color-next.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c --color never '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'an optional argument takes no next word: that word is the pattern' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-ce.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -ce '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'the -e at the end of a cluster takes the next word' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-reg.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c --reg '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a prefix of --regexp takes the next word as the pattern' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-context.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -5 '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a digit is a context length' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-m-next.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -m 1 '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe "an option's argument in the next word is no FILE either" 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-dd-e.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -- -e <<< \"\$o\"\` → \`1\`"
  probe 'after --, a -e is the pattern' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-dd-v.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -- '${OK_ANCHOR}x' -v <<< \"\$o\"\` → \`1\`"
  probe 'after --, a -v is a FILE' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-dash.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c - '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a lone - is an operand, here the pattern' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-dq-first.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c \"\$p\" '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a pattern that opens with an expansion is not saved by an anchored FILE' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-count-twice.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c --count '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'a long option and its letter read twice are one option' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-none-eq.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep --count=1 '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'an argument to an option that takes none is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-null-exact.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c --null '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe 'an exact name wins over the longer names it is a prefix of' 0 '1 under the anchor rule' "$gt"
  gt="$box/gt-m-last.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' <<< \"\$o\" -m\` → \`1\`"
  probe 'a letter whose argument is missing is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-max-count-last.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' <<< \"\$o\" --max-count\` → \`1\`"
  probe 'a long option whose argument is missing is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-e-then-unknown.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e '${OK_ANCHOR}x' -K <<< \"\$o\"\` → \`1\`"
  probe 'an unreadable option after an anchored -e is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-f-beside-e.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c -e '${OK_ANCHOR}x' -f pats.txt <<< \"\$o\"\` → \`1\`"
  probe 'patterns from -f ride on no anchored -e' 1 '0 of 1 pattern(s) anchored' "$gt"
  # An ANSI-C quote is never decoded: an operand holding one may be an option to grep (`$'-v'`,
  # measured), so it is refused, pattern or FILE; as an option's argument it is that argument.
  gt="$box/gt-ansi-file.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' \$'-v' <<< \"\$o\"\` → \`1\`"
  probe 'an ANSI-C quoted FILE is refused' 1 '0 of 1 pattern(s) anchored' "$gt"
  gt="$box/gt-ansi-arg.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep --label=\$'x' -c '${OK_ANCHOR}x' <<< \"\$o\"\` → \`1\`"
  probe "an ANSI-C quoted argument of an option is no pattern" 0 '1 under the anchor rule' "$gt"
  # The words of a grep are skipped once read, and the grep a word of its argv runs is read by
  # nobody: the cell rule's count still owes it the anchor, the closed side.
  gt="$box/gt-nested.md"; cp_head "$gt"
  cp_row "$gt" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}x' <<< \"\$o\" \"\$(grep -l y <<< \"\$o\")\"\` → \`1\`"
  probe 'a grep inside a word of another grep still owes the anchor' 1 '1 of 2 pattern(s) anchored' "$gt"
  # What the argv reader publishes, read in-process (see gt_argv): text after `grep`, TAB, wanted.
  # The two long lines run every name and every letter of the table by its exact spelling.
  while IFS=$'\t' read -r gt_t gt_w; do
    gt_argv "$gt_t" "$gt_w"
  done <<'ARGV'
 -ci a -e '^  ok    x' --label=y -H	opts=[ c i e label H ] pats=lit[^  ok    x] plit=1 rc=0
 -X fgrep -c x	opts=[ X F c ] pats=lit[x] plit=1 rc=1
 -Xegrep -c '^  ok    x'	opts=[ X c ] pats=lit[^  ok    x] plit=1 rc=0
 -c "$p" x	opts=[ c ] pats=dq[<M>] plit=0 rc=1
 -m1 -e x -e"^  ok    $k" y	opts=[ m e e ] pats=lit[x]dq[^  ok    <M>] plit=0 rc=1
 -c -- -v x	opts=[ c ] pats=lit[-v] plit=1 rc=1
 -e a -e '^  ok    b' c	opts=[ e e ] pats=lit[a]lit[^  ok    b] plit=1 rc=1
 -c '^  ok    x' $f	opts=[ c ] pats=lit[^  ok    x] plit=1 rc=0
 --label $'x' -c '^  ok    x'	opts=[ label c ] pats=lit[^  ok    x] plit=1 rc=0
 -c --color=never --colour '^  ok    x'	opts=[ c color color ] pats=lit[^  ok    x] plit=1 rc=0
 -c $'^  ok    x'	opts=[ c ? ] pats= plit=0 rc=1
 --fi x	opts=[ ? ] pats= plit=0 rc=1
 -ce	opts=[ c ? ] pats= plit=0 rc=1
 -c	opts=[ c ] pats= plit=0 rc=1
 --after-context=1 --before-context=1 --binary-files=text --context=1 --devices=read --directories=read --exclude=a --exclude-dir=a --exclude-from=a --file=a --group-separator=a --include=a --label=a --max-count=1 --regexp=a --color --colour --basic-regexp --binary --byte-offset --count --dereference-recursive --extended-regexp --files-with-matches --files-without-match --fixed-regexp --fixed-strings --help --ignore-case --initial-tab --invert-match --line-buffered --line-number --line-regexp --no-filename --no-group-separator --no-ignore-case --no-messages --null --null-data --only-matching --perl-regexp --quiet --recursive --silent --text --unix-byte-offsets --version --with-filename --word-regexp	opts=[ A B binary-files C D d exclude exclude-dir exclude-from f group-separator include label m e color color G U b c R E l L F F help i T v line-buffered n x h no-group-separator no-ignore-case s Z z o P q r q a u V H w ] pats=lit[a] plit=1 rc=1
 -abcEFGhHiIlLnoPqrRsTuUvVwxyzZ0123456789 -A1 -B1 -C1 -d1 -D1 -e1 -f1 -m1 -Xgrep	opts=[ a b c E F G h H i I l L n o P q r R s T u U v V w x y z Z 0 1 2 3 4 5 6 7 8 9 A B C d D e f m X ] pats=lit[1] plit=1 rc=1
ARGV
  # The negative control, as wd_tok's: gt_argv has to SAY a mismatch.
  local gt_fs="$FAILS" gt_rc="$SELFTEST_RC"
  gt_argv ' -c x' 'opts=[ ] pats=lit[x] plit=1 rc=1' 2>/dev/null
  if [ "$FAILS" -eq "$gt_fs" ]; then
    printf 'SENSOR-BROKEN: gt_argv passed an argv it was not given — its probes measure nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$gt_fs"; SELFTEST_RC="$gt_rc"
  fi
  [ "$FAILS" -eq "$gt_f0" ] && \
    rule_ok "grep's argv is read as getopt_long reads it, and only a pattern owes the anchor ($((PROBES - gt_p0)) probe(s))"

  # ── a counting grep whose pair expects only zeros owes no anchor (issue #272) ──
  # A `grep -c` whose pair expects `0` turns green only when no line matches, so it is never green
  # over a FAIL line its pattern matches: the anchor buys it nothing. The cell is read as pairs
  # `command` → `expected`, and a grep of a command whose expected value is only zeros is exempt
  # when its count is what the pair prints: it opens a command at the top of the pair's command
  # (inside no `$(…)` or `(…)`), its stdout goes nowhere else, it counts (`-c`), every option it has
  # is on R2_ZERO_OPTS and every pattern is `lit` — and the pair prints nothing else: every other
  # command at its top is one assignment, and the expected value holds one zero per counting grep
  # (PR #274, round 2). Each rc-1 probe breaks one of those; the `-F`, fgrep and ANSI-C fixtures of
  # the groups above, which expect `0` too, stay refused by the list and by the `lit`.
  local zr_p0="$PROBES" zr_f0="$FAILS" zr zr_w zr_k=0
  # Copied from the source, row I8 of the LH-4 checkpoint under lighthouse_project/docs/handoffs/
  # (the mission of 2026-09-27): five pairs, and the build's count of a warning expects zero.
  zr="$box/zr-lh4.md"; cp_head "$zr"
  cp_row "$zr" I8 "\`o=\$(npm run test -w packages/frontend 2>&1); grep -c '^ ✓ src/test/em-ingles-admin.test.tsx > ' <<< \"\$o\"\` → \`3\`; \`grep -c '^ ✓ src/test/texto-cru-fora-do-dicionario.test.ts > ' <<< \"\$o\"\` → \`5\`; \`grep -c 'const PENDENTES: readonly string\\[\\] = \\[\\];' packages/frontend/src/test/texto-cru-fora-do-dicionario.test.ts\` → \`1\`; \`b=\$(npm run build -w packages/frontend 2>&1); grep -ci 'chunks larger than' <<< \"\$b\"\` → \`0\`; \`npm run lint -w packages/frontend && npm run typecheck && npm run knip -w packages/frontend && echo FG-OK\` → \`FG-OK\`"
  probe 'a count of a merged build warning whose pair expects zero owes no anchor' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-two-pairs.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(npm test 2>&1); grep -c '^ ✓ a' <<< \"\$o\"\` → \`3\`; \`b=\$(npm run build 2>&1); grep -ci 'chunks' <<< \"\$b\"\` → \`0\`"
  probe 'the zero pair beside an anchored pair owes no anchor' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-zeros.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"; grep -c 'b' <<< \"\$o\"\` → \`0 0\`"
  probe 'two counting greps of a pair that expects two zeros owe no anchor' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-mixed.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"; grep -c 'b' <<< \"\$o\"\` → \`3 0\`"
  probe 'a pair that expects a zero beside a count owes the anchor' 1 '0 of 2 pattern(s) anchored' "$zr"
  probe 'the message names what owes no anchor' 1 'a counting grep (-c) whose pair expects only zeros owes none, when that pair runs only counting greps and assignments and expects one zero per grep' "$zr"
  zr="$box/zr-ten.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`10\`"
  probe 'a count that ends in zero is no zero' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-blank.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \` \`"
  probe 'an expected value with no word is no zero' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-invert.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -vc 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'an inverted count counts every other line' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-quiet.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -qc 'caso' <<< \"\$o\"; echo 0\` → \`0\`"
  probe 'a quiet grep prints no count' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-max.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c -m 0 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a grep that stops at zero matches counts nothing' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-captured.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); n=\$(grep -c 'caso' <<< \"\$o\"); [ \"\$n\" -gt 0 ]; echo \$?\` → \`0\`"
  probe 'a count captured into a variable is not what the pair prints' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-redirected.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\" > /dev/null; echo 0\` → \`0\`"
  probe 'a count sent to the null device is not what the pair prints' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-no-count.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a grep without -c prints lines, no count' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-after-zero.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`true\` → \`0\`; \`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe 'a zero pair before the grep exempts nothing either' 1 '0 of 1 pattern(s) anchored' "$zr"
  # The pairs are the cell's own: a zero pair of one row exempts nothing in the next.
  zr="$box/zr-reset.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  cp_row "$zr" I2 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`1\`"
  probe "a zero pair of one row exempts nothing in the next" 1 'the Check of I2 greps' "$zr"
  zr="$box/zr-other-pair.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`1\`; \`true; echo \$?\` → \`0\`"
  probe 'the zero of another pair exempts nothing' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-unquoted.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → 0 matches"
  probe 'an expected value outside a code span makes no pair' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-prose.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` prints \`0\`"
  probe 'two code spans with no arrow between them make no pair' 1 '0 of 1 pattern(s) anchored' "$zr"
  # `$o` read outside a herestring sends the cell to the cell rule.
  zr="$box/zr-cell.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); p=\$o; grep -c 'caso' <<< \"\$p\"\` → \`0\`"
  probe 'the cell rule exempts the counting grep of a zero pair too' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-dq.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c \"\$p\" <<< \"\$o\"\` → \`0\`"
  probe 'a pattern the reader cannot see whole is no count it can vouch for' 1 '0 of 1 pattern(s) anchored' "$zr"
  # The top of the pair's command, each way into it: a grep that opens a span (prose before it, no
  # `;`), or follows `&&`.
  zr="$box/zr-span-head.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`bash u.sh\` → \`0\`; \`o=\$(bash t.sh 2>&1)\`, and \`grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a counting grep that opens the span of a zero pair owes no anchor' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-and.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1) && grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a counting grep after && owes no anchor' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-prefix.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); >/dev/null grep -c 'caso' <<< \"\$o\"; echo 0\` → \`0\`"
  probe 'a redirection before the grep sends its count elsewhere' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-group.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); { true; grep -c 'caso' <<< \"\$o\"; } > /dev/null; echo 0\` → \`0\`"
  probe 'a grep inside a group whose stdout goes elsewhere owes the anchor' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-subshell.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); (true; grep -c 'caso' <<< \"\$o\") > /dev/null; echo 0\` → \`0\`"
  probe 'a grep inside a subshell whose stdout goes elsewhere owes the anchor' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-for-paren.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); for((k=0;k<1;k++)); do true; grep -c 'caso' <<< \"\$o\"; done > /dev/null; echo 0\` → \`0\`"
  probe 'a loop glued to its parens is no assignment' 1 '0 of 1 pattern(s) anchored' "$zr"
  for zr_w in if while until for case select function coproc exec; do
    zr="$box/zr-kw-$zr_w.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); $zr_w x; grep -c 'caso' <<< \"\$o\"\` → \`0\`"
    probe "a grep past '$zr_w' owes the anchor" 1 '0 of 1 pattern(s) anchored' "$zr"
  done
  # The controls: a keyword and a brace expansion in the value of an assignment run nothing. The
  # reader that refused a keyword anywhere at the top (`x=if` too) decided nothing once every
  # command there had to be an assignment or a counting grep, and left (PR #274, round 2).
  zr="$box/zr-iffor.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); x=if; grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a keyword in the value of an assignment opens no compound command' 0 '1 under the anchor rule' "$zr"
  # A compound command inside a capture, or in another pair's command, leaves the top of this one.
  zr="$box/zr-kw-capture.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(for f in a; do bash t.sh; done 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a loop inside the capture leaves the top alone' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-kw-span.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`for f in a; do true; done\` → \`0\`; \`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe "a loop in another pair's command leaves this one alone" 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-brace.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); x={a,b}; grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a brace expansion in an assignment is no group' 0 '1 under the anchor rule' "$zr"
  # The pair prints its counts and nothing else (Codex on PR #274, round 2): a grep that fails
  # (`[` is no regex) prints no count, so a command after it that prints the zero turns the pair
  # green over a FAIL line its pattern matches. Every command at the top of the pair's command is a
  # counting grep or one assignment, each ending at `;`, `&&`, `||` or the span's end, and the
  # expected value holds one zero per counting grep — so a grep that prints nothing leaves the
  # output a word short, and the pair red.
  zr="$box/zr-echo.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\"; echo 0\` → \`0\`"
  probe 'an echo after the grep prints the zero a failed grep never did' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-printf.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"; printf 0\` → \`0\`"
  probe 'a printf after the grep prints the zero too' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-cd.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); cd x && grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a cd before the grep is no assignment' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-pwd.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); pwd; grep -c 'caso' <<< \"\$o\"\` → \`0\`"
  probe 'a command of one word is no assignment' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-path-eq.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\"; ./x=0\` → \`0\`"
  probe 'a program whose path holds a name and = is no assignment' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-assign-cmd.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\"; x=1 echo 0\` → \`0\`"
  probe 'an assignment before a command runs the command' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-bg.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\" & echo 0\` → \`0\`"
  probe 'a grep sent to the background ends no command the pair can count' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-two-one.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"; grep -c 'b' <<< \"\$o\"\` → \`0\`"
  probe 'one zero for two counting greps' 1 '0 of 2 pattern(s) anchored' "$zr"
  zr="$box/zr-one-two.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"\` → \`0 0\`"
  probe 'two zeros for one counting grep' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-inner.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); n=\$(true; grep -c 'a' <<< \"\$o\"; true); grep -c 'b' <<< \"\$o\"\` → \`0 0\`"
  probe 'a grep inside a capture is no count the pair prints' 1 '0 of 2 pattern(s) anchored' "$zr"
  zr="$box/zr-file.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`bash t.sh > out 2>&1; grep -c 'caso' out\` → \`0\`"
  probe 'a command whose stdout goes to a file is no assignment either' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-bg-assign.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\"; x=1 & echo 0\` → \`0\`"
  probe 'an assignment sent to the background hides the command after it' 1 '0 of 1 pattern(s) anchored' "$zr"
  # A grep at the top that is no counting grep prints what it likes: `-m 0` prints `0` whatever
  # the input, so its own anchor buys the other grep nothing.
  zr="$box/zr-own-zero.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\"; grep -c -m 0 '${OK_ANCHOR}a' <<< \"\$o\"\` → \`0\`"
  probe 'an anchored grep that prints a zero of its own leaves the other one its anchor' 1 '1 of 2 pattern(s) anchored' "$zr"
  # The exemption is counted once per grep, and only for the greps of the capture.
  zr="$box/zr-once.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '${OK_ANCHOR}a' <<< \"\$o\"\` → \`0\`; \`grep -c 'b' <<< \"\$o\"\` → \`1\`"
  probe 'an anchored count of a zero pair counts once' 1 '1 of 2 pattern(s) anchored' "$zr"
  zr="$box/zr-file-grep.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"\` → \`1\`; \`p=x; grep -c 'b' <<< \"\$p\"\` → \`0\`"
  probe 'an exempt count of another variable adds nothing to the greps of the capture' 1 '0 of 1 pattern(s) anchored' "$zr"
  zr="$box/zr-next.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\"\` → \`0\`; \`grep -c 'b' <<< \"\$o\"\` → \`1\`"
  probe 'the exemption of one grep passes to no grep after it' 1 '1 of 2 pattern(s) anchored' "$zr"
  # r2_grep_word reads a grep only as a command word, so the anchored pattern of a pgrep vouches
  # for nothing and its read of `$o` sends the cell to the cell rule. At a25cba6 the same test,
  # inline, had no probe, and dropping it left the selftest green.
  zr="$box/zr-pgrep.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); pgrep -c '${OK_ANCHOR}a' <<< \"\$o\"\` → \`1\`"
  probe 'a word that ends in grep is no grep' 1 '0 of 1 pattern(s) anchored' "$zr"
  # A word that runs a command prints to the stdout the pair is read from (PR #274, round 3): the
  # value of an assignment runs nothing (r2_quiet), and neither does any word or target of the
  # counting grep. Each fixture's grep fails, so the zero would be the command's.
  for zr_w in 'x=>(echo 0)' 'x=<(echo 0)' 'x=$(echo 0 >/proc/$$/fd/1)' 'x=${y:-0}' 'x=a$(echo 0)' \
    'x=$(a)$(b)' 'x=$((1+2))'; do
    zr_k=$((zr_k + 1)); zr="$box/zr-value$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); $zr_w; grep -c '[' <<< \"\$o\"\` → \`0\`"
    probe "the value of '$zr_w' is no quiet assignment" 1 '0 of 1 pattern(s) anchored' "$zr"
  done
  # A backtick inside a span opened by two reads as spans of its own, so the grep is in no pair.
  zr="$box/zr-value-tick.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`\` o=\$(bash t.sh 2>&1); x=\`echo 0\`; grep -c '[' <<< \"\$o\" \`\` → \`0\`"
  probe 'a command substitution in backticks exempts nothing' 1 '0 of 1 pattern(s) anchored' "$zr"
  for zr_w in '>(echo 0)' '<(echo 0 >/proc/$$/fd/1)'; do
    zr_k=$((zr_k + 1)); zr="$box/zr-file$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' <<< \"\$o\" $zr_w\` → \`0\`"
    probe "a FILE '$zr_w' of the counting grep runs a command" 1 '0 of 1 pattern(s) anchored' "$zr"
  done
  zr="$box/zr-label.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c --label=\"\$(echo 0 >/proc/\$\$/fd/1)\" '[' <<< \"\$o\"\` → \`0\`"
  probe "an option's argument of the counting grep runs a command" 1 '0 of 1 pattern(s) anchored' "$zr"
  # The values that run nothing: a literal, one name read whole (`p=$o` is above), and a `$` inside
  # single quotes, which is a literal.
  for zr_w in 'n=3' 'p="$o"'; do
    zr_k=$((zr_k + 1)); zr="$box/zr-quiet$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); $zr_w; grep -c 'caso' <<< \"\$o\"\` → \`0\`"
    probe "the value of '$zr_w' runs nothing" 0 '1 under the anchor rule' "$zr"
  done
  zr="$box/zr-dollar-lit.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso\$' <<< \"\$o\"\` → \`0\`"
  probe 'a dollar inside single quotes runs nothing' 0 '1 under the anchor rule' "$zr"
  zr="$box/zr-target.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c '[' < <(echo 0 >/proc/\$\$/fd/1) <<< \"\$o\"\` → \`0\`"
  probe 'a redirection target of the counting grep runs a command' 1 '0 of 1 pattern(s) anchored' "$zr"
  # Every clause of r2_quiet, in process, and its negative control.
  zr_quiet "[3][if][{a,b}]['caso\$'][\$o][\"\$o\"][\$(bash t.sh 2>&1)]"
  local zr_uf="$FAILS" zr_urc="$SELFTEST_RC"
  zr_quiet '[3]' 2>/dev/null
  if [ "$FAILS" -eq "$zr_uf" ]; then
    printf 'SENSOR-BROKEN: zr_quiet passed a list it was not given — its probe measures nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$zr_uf"; SELFTEST_RC="$zr_urc"
  fi
  # The grep reads the captured stream (Codex on PR #274, round 4): a FILE operand is its input,
  # and `grep -c 'caso' /dev/null <<< "$o"` prints `0` whatever `$o` holds. Its input is the
  # herestring, the last redirection of descriptor 0, and the FILEs left are none or one `-`.
  for zr_w in '/dev/null' 'tests/check-a.sh' '/dev/stdin' '- -' 'x -' "-e 'b' f"; do
    zr_k=$((zr_k + 1)); zr="$box/zr-input$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' $zr_w <<< \"\$o\"\` → \`0\`"
    probe "a counting grep of '$zr_w' reads no captured stream" 1 '0 of 1 pattern(s) anchored' "$zr"
  done
  for zr_w in '<<< "$o" < /dev/null' '3<<< "$o"' '<<< "$o" <> f'; do
    zr_k=$((zr_k + 1)); zr="$box/zr-input$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c 'caso' $zr_w\` → \`0\`"
    probe "'$zr_w' leaves the herestring out of the grep's input" 1 '0 of 1 pattern(s) anchored' "$zr"
  done
  zr="$box/zr-no-input.md"; cp_head "$zr"
  cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); p=\$o; grep -c 'caso'\` → \`0\`"
  probe 'a counting grep with no input of its own reads no captured stream' 1 '0 of 1 pattern(s) anchored' "$zr"
  for zr_w in "'caso' - <<< \"\$o\"" "-e 'caso' -- - <<< \"\$o\"" "'caso' 0<<< \"\$o\"" \
    "'caso' < /dev/null <<< \"\$o\""; do
    zr_k=$((zr_k + 1)); zr="$box/zr-input$zr_k.md"; cp_head "$zr"
    cp_row "$zr" I1 "\`o=\$(bash t.sh 2>&1); grep -c $zr_w\` → \`0\`"
    probe "'grep -c $zr_w' reads the captured stream" 0 '1 under the anchor rule' "$zr"
  done
  # `||` reaches no cell (rule 1), so its two probes are in-process: the command after it is one
  # of the pair's, and a grep may end at it.
  zr_rule2 '0 of 1' "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\" || echo 0\` → \`0\`"
  zr_rule2 '2 of 2' "\`o=\$(bash t.sh 2>&1); grep -c 'a' <<< \"\$o\" || grep -c 'b' <<< \"\$o\"\` → \`0 0\`"
  # The negative control, as zr_opts's: zr_rule2 has to SAY a mismatch.
  local zr_qf="$FAILS" zr_qrc="$SELFTEST_RC"
  zr_rule2 '1 of 1' "\`o=\$(bash t.sh 2>&1); grep -c 'caso' <<< \"\$o\"\` → \`1\`" 2>/dev/null
  if [ "$FAILS" -eq "$zr_qf" ]; then
    printf 'SENSOR-BROKEN: zr_rule2 passed a verdict it was not given — its probe measures nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$zr_qf"; SELFTEST_RC="$zr_qrc"
  fi
  # The list of options that leave the count alone, read in-process: every identity of the table,
  # each beside `-c`, and the ones the exemption admits, in the table's order.
  zr_opts 'a b c E G h H i n o P s T u U w x y Z e label color line-buffered no-ignore-case'
  # The negative control, as gt_argv's: zr_opts has to SAY a mismatch.
  local zr_fs="$FAILS" zr_rc="$SELFTEST_RC"
  zr_opts 'c' 2>/dev/null
  if [ "$FAILS" -eq "$zr_fs" ]; then
    printf 'SENSOR-BROKEN: zr_opts passed a list it was not given — its probe measures nothing\n' >&2
    FAILS=$((FAILS + 1)); fail_rc 91
  else
    FAILS="$zr_fs"; SELFTEST_RC="$zr_rc"
  fi
  [ "$FAILS" -eq "$zr_f0" ] && \
    rule_ok "a counting grep whose pair expects only zeros owes no anchor ($((PROBES - zr_p0)) probe(s))"
  # GFM makes the leading pipe optional, so a row written without it renders like the rest of the
  # table — and a reader of `|`-led lines skipped it whole (CodeRabbit review of PR #222). The
  # control is the same line below a blank line: a paragraph, which is no row and stays out.
  local bare="$box/bare.md" barepara="$box/barepara.md"
  cp_head "$bare"; cp_row "$bare" I1 '`bash tests/run-all.sh` → verde'
  printf 'I2 | slice | `bash tests/run-all.sh` → verde | pending | — |\n' >> "$bare"
  cp_head "$barepara"; cp_row "$barepara" I1 '`bash tests/run-all.sh` → verde'
  printf '\nI2 | slice | `bash tests/run-all.sh` → verde | pending | — |\n' >> "$barepara"
  probe 'a row with no leading pipe is caught, not skipped' 1 "row I2 has no leading '|'" "$bare"
  probe 'the same line below a blank line is a paragraph, not a row' 0 'barepara.md: 1 row(s)' "$barepara"
  # A `|`-led row with FEWER than five cells is a row too — GFM renders the missing cells empty —
  # and rows_of dropped every line under six fields, so --check never saw it (issue #224). The
  # control is a NARROW table below the checkpoint's, past a blank line: GFM counts a table's
  # columns by its header, and target checkpoints carry such tables, whose rows are no increments.
  local short="$box/short.md" narrow="$box/narrow.md" short_f0="$FAILS"
  cp_head "$short"; cp_row "$short" I1 '`bash tests/run-all.sh` → verde'
  printf '| I2 | slice | pending |\n' >> "$short"
  cp_head "$narrow"; cp_row "$narrow" I1 '`bash tests/run-all.sh` → verde'
  printf '\n| File | sha256 |\n|---|---|\n| db.sql.gz | abc123 |\n' >> "$narrow"
  probe 'a row with fewer than five cells is caught, not skipped' 1 'row I2 has fewer than five cells' "$short"
  # The same short row with no leading pipe (7th Codex review of PR #237): read as GFM renders it,
  # and refused — it used to be skipped on the guess that such a line is prose glued to the table.
  local shortbare="$box/shortbare.md"
  cp_head "$shortbare"; cp_row "$shortbare" I1 '`bash tests/run-all.sh` → verde'
  printf 'I2 | slice | pending |\n' >> "$shortbare"
  probe 'a bare row with fewer than five cells is caught, not skipped' 1 "row I2 has no leading '|'" "$shortbare"
  probe 'a narrow table below the checkpoint is no row of it' 0 'narrow.md: 1 row(s)' "$narrow"
  [ "$FAILS" -eq "$short_f0" ] && \
    rule_ok 'a row with fewer than five cells is refused by name, a narrow table is not'

  # ── the floors and the doc assertions, over real trees ──
  local full="$box/full" small="$box/small" fewrows="$box/fewrows" novoid="$box/novoid"
  build_tree "$full"
  probe 'a full clean tree passes' 0 \
    'no checkpoint Check reads a red assertion as green' "$full" --scan

  build_tree "$small"; rm -rf "$small/docs/handoffs/m4"
  probe 'the file floor bites' 93 'the surface shrank to' "$small" --scan

  build_tree "$fewrows"
  local f
  for f in "$fewrows"/docs/handoffs/m*/checkpoint.md; do
    head -n 3 "$f" > "$f.keep"; mv "$f.keep" "$f"
  done
  probe 'the row floor bites' 93 'checkpoint row(s) recognised' "$fewrows" --scan

  build_tree "$novoid"
  for f in "$novoid"/docs/handoffs/m*/checkpoint.md; do
    sed -i 's/2>&1//g' "$f"
  done
  probe 'the vacuity floor bites when no cell is under the rule' 93 \
    'the anchor rule applied to' "$novoid" --scan

  local notmpl="$box/notmpl" noagent="$box/noagent"
  # Only the ANCHOR half is removed — the template keeps its `2>&1`, and it keeps the pipe banner
  # too — so the probe isolates the half that matters instead of passing because the whole line
  # went away, or because a NEIGHBOURING doc rule fired. The asserted message names the rule:
  # both doc assertions open with "<label> never states", so a probe reading that prefix alone
  # could not tell the ok-anchor rule from the pipe ban.
  build_tree "$notmpl"
  cp_head "$notmpl/templates/checkpoint.md"
  cp_row "$notmpl/templates/checkpoint.md" I1 '`<comando>` → `<esperado>`'
  printf '\n' >> "$notmpl/templates/checkpoint.md"
  printf 'A Check reading a sensor: `o=$(cmd 2>&1); grep -c <assertion> <<< "$o"`\n' \
    >> "$notmpl/templates/checkpoint.md"
  pipe_banner >> "$notmpl/templates/checkpoint.md"
  probe 'a template that forgot the anchor rule is caught' 1 \
    'templates/checkpoint.md never states the ok-anchor rule' "$notmpl" --scan

  build_tree "$noagent"
  printf 'nothing here\n' > "$noagent/agents/sdd-planner.md"
  pipe_banner >> "$noagent/agents/sdd-planner.md"
  probe 'a planner that forgot the anchor rule is caught' 1 \
    'agents/sdd-planner.md never states the ok-anchor rule' "$noagent" --scan

  # The OTHER half of doc_rule, probed on its own: a doc that shows the anchor but never the
  # `2>&1` that makes it necessary states half a rule, and half a rule is how the next planner
  # writes `grep -c '^  ok  ...'` on a stream that never carried FAIL and calls it a Check.
  local halfdoc="$box/halfdoc"
  build_tree "$halfdoc"
  printf 'Anchor on `%s`.\n' "$OK_ANCHOR" > "$halfdoc/agents/sdd-planner.md"
  pipe_banner >> "$halfdoc/agents/sdd-planner.md"
  probe 'a doc stating the anchor without the merge is caught' 1 \
    'agents/sdd-planner.md never states the ok-anchor rule' "$halfdoc" --scan

  # ── the pipe ban, the rule that cost a whole mission and that no doc assertion cobrava ───────
  # It was taught in prose and measured in the scan, and NOTHING joined the two: deleting the
  # banner from templates/checkpoint.md and from the planner left this sensor green, so the next
  # checkpoint would be born not knowing a rule whose violation shifts the runner's columns and
  # still looks healthy. Same shape as doc_rule, one document at a time.
#
  # The sabotage strips the LITERALS the rule reads, never a phrase of the surrounding prose. It
  # used to delete lines matching `escaped as`, and rewording the banner (the day the runner
  # learned to rejoin `\|`) left that sed matching nothing: four probes went on "passing" while
  # sabotaging a file they had not touched. A probe that concludes about an unmodified world is the
  # false-green this whole file exists to refuse — anchor on what is measured, and the mismatch
  # shows up as the probe's own rc instead of as silence.
  strip_lit() { # strip_lit <file> <literal…> — remove every line carrying any of the literals
    local f="$1"; shift
    local lit
    for lit in "$@"; do
      grep -vF -- "$lit" "$f" > "$f.stripped" || true
      mv "$f.stripped" "$f"
    done
  }

  local notmplpipe="$box/notmplpipe" noagentpipe="$box/noagentpipe"
  build_tree "$notmplpipe"
  strip_lit "$notmplpipe/templates/checkpoint.md" "$PIPE_MECH" "$PIPE_ESCAPE"
  probe 'a template that forgot the pipe ban is caught' 1 \
    'templates/checkpoint.md never states the pipe ban' "$notmplpipe" --scan

  build_tree "$noagentpipe"
  strip_lit "$noagentpipe/agents/sdd-planner.md" "$PIPE_MECH" "$PIPE_ESCAPE"
  probe 'a planner that forgot the pipe ban is caught' 1 \
    'agents/sdd-planner.md never states the pipe ban' "$noagentpipe" --scan

  # Each half on its own. A doc naming the MECHANISM without the escape lets the next planner
  # write `\|` and believe GFM saves it — which is the exact mistake the banner exists to stop —
  # and a doc naming the escape without the mechanism gives a prohibition with no reason, which
  # is the kind a later editor deletes as noise.
  local mechonly="$box/mechonly" escapeonly="$box/escapeonly"
  build_tree "$mechonly"
  strip_lit "$mechonly/agents/sdd-planner.md" "$PIPE_ESCAPE"
  probe 'the mechanism without the escape is half a rule' 1 \
    'agents/sdd-planner.md never states the pipe ban' "$mechonly" --scan

  build_tree "$escapeonly"
  strip_lit "$escapeonly/agents/sdd-planner.md" "$PIPE_MECH"
  probe 'the escape without the mechanism is half a rule too' 1 \
    'agents/sdd-planner.md never states the pipe ban' "$escapeonly" --scan

  # Near misses: a doc one character short of each literal must still be refused. The round that
  # killed eight sabotages only DELETED things; SHORTENING a literal — PIPE_MECH="aw", "awk" or even
  # "a", PIPE_ESCAPE='\' — left this selftest green (issue #71, measured on 8033a79), because
  # strip_lit removes lines BY the variable and so follows any shorter literal. These two docs are
  # edited by hand, never derived from the variables: awk with no -F'|', a backslash with no pipe.
  local mechnear="$box/mechnear" escnear="$box/escnear"
  build_tree "$mechnear"
  sed -i "s/with a raw awk -F'|' that/with a raw awk that/" "$mechnear/agents/sdd-planner.md"
  probe "awk without its -F'|' is a near miss, not the mechanism" 1 \
    'agents/sdd-planner.md never states the pipe ban' "$mechnear" --scan
  build_tree "$escnear"
  sed -i 's/not even escaped as `\\|`/not even escaped with a backslash `\\`/' "$escnear/agents/sdd-planner.md"
  probe 'a backslash without the pipe is a near miss, not the escape' 1 \
    'agents/sdd-planner.md never states the pipe ban' "$escnear" --scan

  # And the ok line itself, which is what the mission Check counts: a pipe_rule that returned 0
  # without printing would leave the scan green and one assertion short, in silence.
  local pipeok="$box/pipeok"
  build_tree "$pipeok"
  probe 'a clean tree SAYS the pipe ban was found in both docs' 0 \
    'ok    rule:' "$pipeok" --scan

  # The --red run, taught where the next planner meets it (issue 92). The near miss is written by
  # hand, never derived from RED_DOC: a planner naming only the --check run must still be refused,
  # or a RED_DOC shortened to the script's name would pass on the --check sentence alone (#71).
  local nored="$box/nored" rednear="$box/rednear"
  build_tree "$nored"
  strip_lit "$nored/agents/sdd-planner.md" "$RED_DOC"
  probe 'a planner that forgot the --red run is caught' 1 \
    'agents/sdd-planner.md never states the --red run' "$nored" --scan
  build_tree "$rednear"
  sed -i 's/check-checkpoint[.]sh --red /check-checkpoint.sh --check /' "$rednear/agents/sdd-planner.md"
  probe 'a planner naming only the --check run is a near miss' 1 \
    'agents/sdd-planner.md never states the --red run' "$rednear" --scan
  build_tree "$rednear"
  sed -i 's/tests[/]check-checkpoint[.]sh --red /the --red mode on /' "$rednear/agents/sdd-planner.md"
  probe 'a planner naming --red without the script is a near miss' 1 \
    'agents/sdd-planner.md never states the --red run' "$rednear" --scan

  # ── the calibration, over trees of fake sensors ──
  # These probes do NOT derive their `pass()` lines from OK_ANCHOR: that independence is the whole
  # point, and building them from the variable would reproduce the survivor this rule was born to
  # kill.
  local cal="$box/cal" caldis="$box/caldis" calthin="$box/calthin" i
  mkdir -p "$cal/tests" "$caldis/tests" "$calthin/tests"
  # As many fake sensors as the floor asks for: a tree thinner than the floor answers "almost
  # nothing" before it can answer the question each probe asks.
  for i in $(seq 1 "$CALIBRATE_FLOOR"); do
    printf 'pass() { printf %s  ok    %%s\\n%s "$1"; }\n' "'" "'" > "$cal/tests/check-$i.sh"
    printf 'pass() { printf %s  ok    %%s\\n%s "$1"; }\n' "'" "'" > "$caldis/tests/check-$i.sh"
  done
  printf 'pass() { printf %s  ok  %%s\\n%s "$1"; }\n' "'" "'" > "$caldis/tests/check-4.sh"
  # Two FILES, each carrying as many ok lines as the floor asks for: a count of lines would reach
  # the floor here, and only a count of sensors refuses it.
  for i in 1 2; do
    for _ in $(seq 1 "$CALIBRATE_FLOOR"); do
      printf 'pass() { printf %s  ok    %%s\\n%s "$1"; }\n' "'" "'"
    done > "$calthin/tests/check-$i.sh"
  done
  probe 'the anchor matches what the sensors print' 0 \
    'the prefix the suite' "$cal" --calibrate
  probe 'sensors disagreeing about the prefix is caught' 1 \
    'disagree about the ok prefix' "$caldis" --calibrate
  probe 'calibrating against almost nothing is caught' 1 \
    'calibrated against almost nothing' "$calthin" --calibrate

  # The two shapes calibrate() was blind to while it read only `pass()` lines (issue 113): an ok
  # line printed by an `echo`, and one printed by an inline `printf` with no `pass()` at all. The
  # quote is passed as an argument, as above, so this file's own source carries no needle.
  local calecho="$box/calecho" calinline="$box/calinline"
  mkdir -p "$calecho/tests" "$calinline/tests"
  for i in $(seq 1 "$CALIBRATE_FLOOR"); do
    printf 'pass() { printf %s  ok    %%s\\n%s "$1"; }\n' "'" "'" > "$calecho/tests/check-$i.sh"
    printf 'printf %s  ok    inline\\n%s\n' "'" "'" > "$calinline/tests/check-$i.sh"
  done
  printf 'echo %s  ok   inline%s\n' '"' '"' > "$calecho/tests/check-echo.sh"
  probe 'an echo printing three spaces is caught as a disagreement' 1 \
    'disagree about the ok prefix' "$calecho" --calibrate
  probe 'sensors that print inline, with no pass(), are calibrated' 0 \
    'the prefix the suite' "$calinline" --calibrate

  # The comparison itself. Without this the other three calibration probes pass with the
  # anchor-versus-house test deleted: they only exercise disagreement and the floor, and the
  # agreeing tree agrees ON the anchor. A tree that agrees on something ELSE is the only fixture
  # that can tell "compared" from "did not compare".
  local calelse="$box/calelse"
  mkdir -p "$calelse/tests"
  for i in $(seq 1 "$CALIBRATE_FLOOR"); do
    printf 'pass() { printf %s  ok  %%s\\n%s "$1"; }\n' "'" "'" > "$calelse/tests/check-$i.sh"
  done
  probe 'a house prefix the anchor does not match is caught' 1 \
    'certifies a prefix nobody writes' "$calelse" --calibrate

  # ── the wiring from scan_file's counters to scan()'s verdict ──
  # Without these two, every cell-rule probe above runs through --check only, and scan() could
  # print its two ok lines unconditionally while the violations went on being counted into
  # nothing. That is exactly the shape this file exists to refuse, and the adversarial pass found
  # it: `if true; then pass ...` survived every other probe.
  local scanblind="$box/scanblind" scanpiped="$box/scanpiped"
  build_tree "$scanblind"
  cp_row "$scanblind/docs/handoffs/m4/checkpoint.md" I9 \
    "\`o=\$(bash tests/check-a.sh 2>&1); grep -c 'omega holds' <<< \"\$o\"\` → \`1\`"
  probe 'a blind cell makes the whole scan red' 1 \
    "answers 'the assertion exists'" "$scanblind" --scan

  build_tree "$scanpiped"
  printf '| I9 | slice | `o=$(bash tests/check-a.sh 2>&1); echo "$o" \\| grep -c x` | done | abc1234 |\n' \
    >> "$scanpiped/docs/handoffs/m4/checkpoint.md"
  probe 'a piped cell makes the whole scan red' 1 \
    'instead of 5' "$scanpiped" --scan

  # ── a Check that tests a path the repository ignores (issue 211) ──
  # The checkpoint lives in its own git repo, which ignores `*-review.md` — a pattern the kit does
  # not ignore, so a sensor that resolved the repo from its cwd instead of from the checkpoint's
  # directory would answer differently here than it does for a target repo.
  local ign="$box/ign" f
  mkdir -p "$ign/docs/handoffs/m"
  git -C "$ign" init -q
  printf '*-review.md\n' > "$ign/.gitignore"
  f="$ign/docs/handoffs/m/checkpoint.md"
  cp_head "$f"; cp_row "$f" I1 '`test -f docs/qa/reports/s8-review.md && echo yes` → `yes`'
  probe 'a Check that tests an ignored path is caught' 1 'which the repository ignores' "$f"
  cp_head "$f"; cp_row "$f" I1 '`test -f docs/qa/r1-report.md && echo yes` → `yes`'
  probe 'a Check that tests a path the repository keeps passes' 0 'none blind' "$f"
  cp_head "$f"; cp_row "$f" I1 '`[ -f docs/b-review.md ] && echo yes` → `yes`'
  probe 'the bracket form of test is read too' 1 'which the repository ignores' "$f"
  cp_head "$f"; cp_row "$f" I1 '`[[ -f docs/c-review.md ]] && echo yes` → `yes`'
  probe 'the double-bracket form of test is read too' 1 'which the repository ignores' "$f"

  # And the wiring to scan()'s verdict, over a full tree that is a repo of its own.
  local scanign="$box/scanign"
  build_tree "$scanign"
  git -C "$scanign" init -q
  printf '*-review.md\n' > "$scanign/.gitignore"
  cp_row "$scanign/docs/handoffs/m4/checkpoint.md" I6 '`test -f docs/x-review.md && echo yes` → `yes`'
  probe 'an ignored path makes the whole scan red' 1 \
    'which the repository ignores' "$scanign" --scan

  # ── a done row below a blocked one (issue 216) ──
  # The runner stops the line at the first blocked row, so a done below it was closed past the
  # stop, by hand. The Check is a plain one on purpose: the order is the only thing wrong here.
  local order="$box/order.md" orderok="$box/orderok.md" scanorder="$box/scanorder"
  cp_head "$order"
  cp_row "$order" I1 '`bash tests/run-all.sh` → verde' blocked
  cp_row "$order" I2 '`bash tests/run-all.sh` → verde'
  probe 'a done below a blocked row is caught' 1 'is done below I1, which is blocked' "$order"
  cp_head "$orderok"
  cp_row "$orderok" I1 '`bash tests/run-all.sh` → verde'
  cp_row "$orderok" I2 '`bash tests/run-all.sh` → verde' blocked
  probe 'a done above a blocked row passes' 0 'none blind' "$orderok"
  build_tree "$scanorder"
  cp_row "$scanorder/docs/handoffs/m4/checkpoint.md" I6 '`bash tests/run-all.sh` → verde' blocked
  cp_row "$scanorder/docs/handoffs/m4/checkpoint.md" I7 '`bash tests/run-all.sh` → verde'
  probe 'a done below a blocked row makes the whole scan red' 1 \
    'which is blocked' "$scanorder" --scan

  # ── an atualizado later than the clock (rule 7) ──
  # The frontmatter's hour is written by a model, and the house rule is that it comes from `date`
  # in the same batch; one in the future is the only invented hour a file can show by itself.
  # Each fixture carries a plain row, so the date is the only thing that can be wrong.
  local ck_p0="$PROBES" ck_f0="$FAILS" ck_f ck_tomorrow ck_now ck_yesterday scanclock="$box/scanclock"
  ck_tomorrow="$(date -d tomorrow '+%Y-%m-%d %H:%M')"
  ck_now="$(date '+%Y-%m-%d %H:%M')"
  ck_yesterday="$(date -d yesterday '+%Y-%m-%d %H:%M')"
  for ck_f in future now yesterday placeholder nofield otherform body; do
    : > "$box/ck-$ck_f.md"
  done
  printf -- '---\nmissao: m\natualizado: %s\n---\n\n' "$ck_tomorrow" > "$box/ck-future.md"
  printf -- '---\nmissao: m\natualizado: %s\n---\n\n' "$ck_now" > "$box/ck-now.md"
  printf -- '---\nmissao: m\natualizado: %s\n---\n\n' "$ck_yesterday" > "$box/ck-yesterday.md"
  printf -- '---\nmissao: m\natualizado: <YYYY-MM-DD HH:MM>\n---\n\n' > "$box/ck-placeholder.md"
  printf -- '---\nmissao: m\n---\n\n' > "$box/ck-nofield.md"
  printf -- '---\nmissao: m\natualizado: 2999-01-01\n---\n\n' > "$box/ck-otherform.md"
  printf -- '---\nmissao: m\n---\n\natualizado: %s\n\n' "$ck_tomorrow" > "$box/ck-body.md"
  for ck_f in future now yesterday placeholder nofield otherform body; do
    cp_head "$box/ck-$ck_f.tbl"; cp_row "$box/ck-$ck_f.tbl" I1 '`bash tests/run-all.sh` → verde'
    cat "$box/ck-$ck_f.tbl" >> "$box/ck-$ck_f.md"
  done
  probe 'an atualizado later than the clock is refused, naming the field and the value' 1 \
    "atualizado: $ck_tomorrow is later than the clock" "$box/ck-future.md"
  probe 'an atualizado equal to the clock passes' 0 'none blind' "$box/ck-now.md"
  probe 'an atualizado before the clock passes' 0 'none blind' "$box/ck-yesterday.md"
  probe 'the placeholder of the template passes' 0 'none blind' "$box/ck-placeholder.md"
  probe 'a checkpoint with no atualizado passes' 0 'none blind' "$box/ck-nofield.md"
  probe 'an atualizado in another form is not read (declared limit)' 0 'none blind' "$box/ck-otherform.md"
  probe 'an atualizado line below the frontmatter is not the field' 0 'none blind' "$box/ck-body.md"
  build_tree "$scanclock"
  { printf -- '---\natualizado: %s\n---\n\n' "$ck_tomorrow"
    cat "$scanclock/docs/handoffs/m4/checkpoint.md"; } > "$box/ck-scan.md"
  cp "$box/ck-scan.md" "$scanclock/docs/handoffs/m4/checkpoint.md"
  probe 'a checkpoint dated after the clock makes the whole scan red' 1 \
    'is later than the clock' "$scanclock" --scan
  [ "$FAILS" -eq "$ck_f0" ] && \
    rule_ok "an atualizado later than the clock is refused, in --check and in the scan, and one at or before it passes ($((PROBES - ck_p0)) probe(s))"
  # The same future hour in a file written with CRLF line ends (r1 #5 of the L4): without the CR
  # trimmed by frontmatter_updated the value stops matching CLOCK_RE, and the future passes in
  # silence. The whole file is converted, table included, so the CR is the only thing that differs.
  local cr_p0="$PROBES" cr_f0="$FAILS"
  sed 's/$/\r/' "$box/ck-future.md" > "$box/ck-crlf.md"
  probe 'an atualizado later than the clock is refused in a CRLF checkpoint' 1 \
    "atualizado: $ck_tomorrow is later than the clock" "$box/ck-crlf.md"
  [ "$FAILS" -eq "$cr_f0" ] && \
    rule_ok "an atualizado later than the clock is refused in a checkpoint with CRLF line ends ($((PROBES - cr_p0)) probe(s))"

  # ── --red: the Check run at HEAD, refused when it is already green (issue 92) ──
  # One fixture repository, one row per probe. Every refusal shares rc 1, so each probe asserts the
  # message of ITS cause; the two that pass read rc 0, which a sabotage running the wrong rows or
  # inverting the comparison cannot fake. The repo carries `rootmark` and the caller's cwd does not,
  # so the probe reading it proves where the Check ran.
  local red="$box/red" rf nogit="$box/nogit" red_p0="$PROBES" red_f0="$FAILS"
  mkdir -p "$red/docs/handoffs/m" "$nogit/docs/handoffs/m"
  git -C "$red" init -q
  printf 'here\n' > "$red/rootmark"
  rf="$red/docs/handoffs/m/checkpoint.md"
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → `1`' pending
  probe 'a Check already green at HEAD is refused' 1 'I1 is already green at HEAD' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 0` → `1`' pending
  probe 'a Check red at HEAD passes and says what it printed' 0 \
    "I1 is red at HEAD (prints '0', wants '1')" "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`bash tests/run-all.sh` → verde' pending
  probe 'prose after the arrow is outside the strict form' 1 'outside the strict form' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 'echo 1 → 1' pending
  probe 'a cell with no code span is outside the strict form' 1 'outside the strict form' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → `0`; `echo 2` → `0`' pending
  probe 'two pairs in one cell are outside the strict form' 1 'outside the strict form' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → ``' pending
  probe 'an empty expected value is outside the strict form' 1 'outside the strict form' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → `1`' 'done'; cp_row "$rf" I2 '`echo 0` → `1`' pending
  probe 'a done row is never run' 0 '1 pending Check(s), every one red at HEAD' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`false` → `0`' pending
  probe 'a Check that prints nothing is refused, whatever its rc' 1 'I1 printed nothing (rc 1)' "$rf" --red
  # A fresh shell, not a subshell of this one: under this file's `set -o pipefail` a Check's own
  # `printf … | grep -q` would answer differently from the shell the executor runs it in.
  cp_head "$rf"; cp_row "$rf" I1 '`shopt -qo pipefail; echo $?` → `0`' pending
  probe "a Check runs in a fresh shell, not under this sensor's options" 0 \
    "I1 is red at HEAD (prints '1', wants '0')" "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`cat rootmark` → `there`' pending
  probe "a Check runs from the root of the checkpoint's repository" 0 "prints 'here'" "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1; echo 2` → `1 2`' pending
  probe 'a multi-line output folds into one line before the comparison' 1 \
    'I1 is already green at HEAD' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1; echo noise >&2` → `1`' pending
  probe 'stderr is not part of what a Check prints' 1 'I1 is already green at HEAD' "$rf" --red
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → `1`' 'done'
  probe 'a checkpoint with no pending row measured nothing' 93 'has no pending row' "$rf" --red
  # A pending row with no leading pipe, whose Check is already green, below a red one: skipped, it
  # left --red answering 0 over a Check it never ran (CodeRabbit review of PR #222).
  cp_head "$rf"; cp_row "$rf" I1 '`echo 0` → `1`' pending
  printf 'I2 | slice | `echo 1` → `1` | pending | abc1234 |\n' >> "$rf"
  probe 'a pending row with no leading pipe is refused by --red, never skipped' 1 \
    "row I2 has no leading '|'" "$rf" --red
  # The same for a row with fewer than five cells (issue #224): skipped, --red answered 0.
  cp_head "$rf"; cp_row "$rf" I1 '`echo 0` → `1`' pending
  printf '| I2 | slice | `echo 1` → `1` | pending\n' >> "$rf"
  probe 'a pending row with fewer than five cells is refused by --red, never skipped' 1 \
    'row I2 has fewer than five cells' "$rf" --red
  cp_head "$nogit/docs/handoffs/m/checkpoint.md"
  cp_row "$nogit/docs/handoffs/m/checkpoint.md" I1 '`echo 0` → `1`' pending
  GIT_CEILING_DIRECTORIES="$box" probe 'a checkpoint outside any repository has no root to run from' \
    95 'not inside a git work tree' "$nogit/docs/handoffs/m/checkpoint.md" --red
  # The `[ "$FAILS" -eq "$red_f0" ] &&` guard is the one survivor of the sabotage pass, declared: on
  # its own it changes nothing observable — with any probe of the group broken the selftest rc is
  # already 90, and every reader of this sensor reads the rc. It stays so the rule line never
  # claims a group that just failed.
  [ "$FAILS" -eq "$red_f0" ] && \
    rule_ok "a Check already green at HEAD is refused by --red ($((PROBES - red_p0)) probe(s))"

  # ── --red --list and --red --only: the two modes a relay reaches for beside a live run (lot L2) ──
  # --list runs nothing and says what the --red would open; --only runs the Checks it names and
  # ends with a line that is NOT the whole run's, so a partial measure cannot pass for the one the
  # acceptance and PLAN-AUTO read. The fixture Checks touch a witness file at the repository root,
  # and the probes read the FILE for what ran, never the message: a sabotage that runs every Check
  # and prints the same lines is caught by the file. The first probe is the witness's own control.
  local rl_p0="$PROBES" rl_f0="$FAILS" w1="$red/ran-I1" w2="$red/ran-I2"
  local part1='  ok    checkpoint.md: 1 of 2 pending Check(s) run, each red at HEAD; 1 not run — a partial measure'
  cp_head "$rf"
  cp_row "$rf" I1 '`touch ran-I1; echo 0` → `1`' pending
  cp_row "$rf" I2 '`touch ran-I2; echo 0` → `1`' pending
  cp_row "$rf" I3 '`echo 1` → `1`' 'done'
  probe_on 'the whole --red runs every pending Check, so the witness file can say what ran' 0 \
    ran "$w2" "$rf" --red
  probe_on '--red --list prints the id and the command of a pending Check, as a line of its own' 0 \
    line '  I1  touch ran-I1; echo 0' "$rf" --red --list
  probe_on '--red --list runs no Check' 0 notran "$w1" "$rf" --red --list
  probe_on '--red --list ends with its own line, which is not a verdict on any Check' 0 \
    last '  ok    checkpoint.md: 2 pending Check(s) listed, none run' "$rf" --red --list
  probe_on '--red --list never lists a done row' 0 absent '  I3  ' "$rf" --red --list
  probe_on '--red --only runs the Check it names' 0 ran "$w1" "$rf" --red --only I1
  probe_on '--red --only never runs a Check it does not name' 0 notran "$w2" "$rf" --red --only I1
  probe_on '--red --only ends with the partial line' 0 last "$part1" "$rf" --red --only I1
  probe_on '--red --only naming every pending Check still ends with the partial line' 0 \
    last '  ok    checkpoint.md: 2 of 2 pending Check(s) run, each red at HEAD; 0 not run — a partial measure' \
    "$rf" --red --only I1,I2
  probe_on '--red --only naming every pending Check never says every one red at HEAD' 0 \
    absent 'every one red at HEAD' "$rf" --red --only I1,I2
  probe_on '--red --only counts a repeated id once' 0 last "$part1" "$rf" --red --only I1,I1
  probe '--red --only refuses, by name, an id that is no row' 1 'names I9, which is not a pending row' \
    "$rf" --red --only I9
  probe '--red --only refuses, by name, the id of a done row' 1 'names I3, which is not a pending row' \
    "$rf" --red --only I3
  probe_on '--red --only refuses an id that is no pending row before it runs any Check' 1 \
    notran "$w1" "$rf" --red --only I1,I9
  probe '--red --only with no list is refused' 96 'none of them empty' "$rf" --red --only
  probe '--red --only with an empty list is refused' 96 'none of them empty' "$rf" --red --only ''
  probe '--red --only with an empty id in its list is refused' 96 'none of them empty' \
    "$rf" --red --only I1,
  # A line break split the list in two before r1 of L2: the pre-pass read only its first line and
  # the run matched the whole string, so `I1\nI2` ran 0 Checks and ended with ok, rc 0. A space was
  # refused by name, rc 1, as an id that is no row. Both are now the grammar's refusal, before any
  # Check runs; the notran probe is the half the message cannot say.
  probe '--red --only with a line break in its list is refused' 96 'no space or line break' \
    "$rf" --red --only $'I1\nI2'
  probe_on '--red --only with a line break in its list runs no Check' 96 notran "$w1" \
    "$rf" --red --only $'I1\nI2'
  probe '--red --only with a space in its list is refused' 96 'no space or line break' \
    "$rf" --red --only 'I1, I2'
  probe '--red --only with a tab in its list is refused' 96 'no space or line break' \
    "$rf" --red --only $'I1\t'
  probe 'a third argument to --red that is no mode is refused' 96 'unknown option' "$rf" --red --all
  probe '--red --list takes no fourth argument' 96 'unknown option' "$rf" --red --list I1
  probe '--red --only takes no fifth argument' 96 'unknown option' "$rf" --red --only I1 --list
  probe 'the two modes together are refused' 96 'unknown option' "$rf" --red --only --list
  # An id is matched WHOLE, in the pre-pass and in the selector alike (CodeRabbit on #456). The
  # pre-pass used to join the pending ids with commas and look for the name between two of them, so
  # a pending row `I1,I2` made `--only I1` pass, and the selector, which matched the row against the
  # joined list, ran nothing: `0 of 1 pending Check(s) run`, rc 0. With `I1`, `I2` and `I1,I2` all
  # pending, `--only I1,I2` ran the third row too, which it never named.
  # Each fixture opens with the whole --red as the control of its notran probe (r3 of L2): the
  # Check of the row `I1,I2` can create ran-c, so a notran that holds says the selector skipped the
  # row, never that the witness could not be written.
  local rc_w="$red/ran-c"
  cp_head "$rf"
  cp_row "$rf" 'I1,I2' '`touch ran-c; echo 0` → `1`' pending
  cp_row "$rf" I3 '`touch ran-I3; echo 0` → `1`' pending
  probe_on 'the whole --red runs the pending row whose id holds a comma, so ran-c can say what ran' 0 \
    ran "$rc_w" "$rf" --red
  probe '--red --only refuses an id that only a pending id with a comma holds' 1 \
    'names I1, which is not a pending row' "$rf" --red --only I1
  probe_on '--red --only naming a piece of a pending id with a comma runs no Check' 1 notran "$rc_w" \
    "$rf" --red --only I1
  cp_head "$rf"
  cp_row "$rf" I1 '`touch ran-I1; echo 0` → `1`' pending
  cp_row "$rf" I2 '`touch ran-I2; echo 0` → `1`' pending
  cp_row "$rf" 'I1,I2' '`touch ran-c; echo 0` → `1`' pending
  probe_on 'beside I1 and I2, the whole --red still runs the pending row I1,I2' 0 \
    ran "$rc_w" "$rf" --red
  probe_on '--red --only never runs the pending row whose id joins two named ids with a comma' 0 \
    notran "$rc_w" "$rf" --red --only I1,I2
  # The strict-form refusal belongs to the Checks a mode reads: every pending one for --list, the
  # named ones for --only. The row-shape refusals come before the Status is read, so they hold for
  # every row in both modes, named or not.
  cp_head "$rf"
  cp_row "$rf" I1 '`touch ran-I1; echo 0` → `1`' pending
  cp_row "$rf" I2 '`bash tests/run-all.sh` → verde' pending
  probe '--red --list refuses a pending Check outside the strict form' 1 \
    'I2 has a Check outside the strict form' "$rf" --red --list
  probe_on '--red --list with a refusal never prints its last line' 1 \
    absent 'listed, none run' "$rf" --red --list
  probe_on '--red --only leaves alone a Check outside the strict form that it does not name' 0 \
    last "$part1" "$rf" --red --only I1
  probe '--red --only refuses a named Check outside the strict form' 1 \
    'I2 has a Check outside the strict form' "$rf" --red --only I2
  cp_head "$rf"
  cp_row "$rf" I1 '`touch ran-I1; echo 0` → `1`' pending
  cp_row "$rf" I2 '`echo 1` → `1`' pending
  probe '--red --only refuses a named Check already green at HEAD' 1 'I2 is already green at HEAD' \
    "$rf" --red --only I2
  probe_on '--red --only with a refusal never prints its last line' 1 \
    absent 'pending Check(s) run' "$rf" --red --only I1,I2
  cp_head "$rf"
  cp_row "$rf" I1 '`touch ran-I1; echo 0` → `1`' pending
  printf '| I2 | slice | `echo 0` → `1` | pending\n' >> "$rf"
  probe '--red --only refuses a short row it does not name' 1 'row I2 has fewer than five cells' \
    "$rf" --red --only I1
  probe '--red --list refuses a short row' 1 'row I2 has fewer than five cells' "$rf" --red --list
  cp_head "$rf"; cp_row "$rf" I1 '`echo 1` → `1`' 'done'
  probe '--red --list over no pending row measured nothing' 93 'has no pending row' "$rf" --red --list
  probe '--red --only over no pending row measured nothing' 93 'has no pending row' \
    "$rf" --red --only I1
  [ "$FAILS" -eq "$rl_f0" ] && \
    rule_ok "--red --list runs no Check, and --red --only never says every one red at HEAD ($((PROBES - rl_p0)) probe(s))"
  local green_f0="$FAILS" green_witness="$red/ran-check"
  cp_head "$rf"
  cp_row "$rf" I1 '`cat rootmark; exit 7` → `before`'
  cp_row "$rf" I2 '`touch ran-check; echo pending` → `pending`' pending
  cp_row "$rf" R1 '`touch ran-fix; echo fixed` → `fixed`'
  probe 'review reports what changed in a completed Check after a fix' 1 \
    "I1: expected 'before', got 'here' (rc 7)" "$rf" --green
  probe_on 'review leaves the pending Check untouched' 1 notran "$green_witness" "$rf" --green
  probe_on 'review still runs later completed Checks after a mismatch' 1 ran "$red/ran-fix" "$rf" --green
  cp_head "$rf"
  cp_row "$rf" I1 '`cat rootmark; printf "  again\n"; echo noise >&2; exit 7` → `here again`'
  cp_row "$rf" I2 '`touch ran-check; echo pending` → `pending`' pending
  probe_on 'review compares normalized stdout from the checkpoint repository and skips pending' 0 \
    notran "$green_witness" "$rf" --green
  probe 'review reports how many completed Checks matched' 0 '1 done Check(s), every one green' "$rf" --green
  printf '\n%s\n' '   ````markdown' >> "$rf"
  cp_row "$rf" I9 '`echo 1` → `1`'
  printf '%s\n' '   ```' >> "$rf"
  cp_row "$rf" R9 '`echo 1` → `1`'
  printf '%s\n' '   ````' '' '<!--' >> "$rf"
  cp_row "$rf" R8 '`echo 1` → `1`'
  printf '%s\n' '-->' >> "$rf"
  probe 'review ignores example rows in fences and comments' \
    0 '1 done Check(s), every one green' "$rf" --green
  printf '%s\n' '1. Example list' '' '    ~~~markdown' \
    '    | I9 | example | `echo one` → `one` | done | abc1234 |' '    ~~~' \
    '    <!--' '    | R9 | example | `echo two` → `two` | done | abc1234 |' '    -->' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'review ignores fenced and commented examples nested in a list' \
    0 '1 done Check(s), every one green' "$rf" --green
  printf '%s\n' '~~~markdown' '    ~~~' \
    '| I9 | example | `echo one` → `one` | done | abc1234 |' '~~~' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'an indented literal cannot close a root fence during replay' \
    0 'I1 is green' "$rf" --green
  probe_on 'a literal inside a root fence never selects the example row' \
    0 absent 'I9 is green' "$rf" --green
  printf '%s\n' '    ~~~literal' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'an indented literal cannot open a fence over actual Check rows' \
    0 '1 done Check(s), every one green' "$rf" --green
  printf '%s\n' 'A heading' '===' '2. Example list' '   ~~~markdown' \
    '   | I9 | example | `echo example` → `example` | done | abc1234 |' '    ~~~' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'review reads actual Check rows after a Setext heading and numbered list' \
    0 'I1 is green' "$rf" --green
  cp_head "$rf"; cp_row "$rf" I1 '`echo actual` → `actual`'
  printf '\n' >> "$rf"
  printf '%s\n' 'Notes <!--' \
    '| I9 | example | `echo example` → `example` | done | abc1234 |' '-->' >> "$rf"
  probe 'review continues to select the actual Check after an inline comment' \
    0 'I1 is green' "$rf" --green
  probe_on 'review never selects a Check inside a multiline inline comment' \
    0 absent 'I9 is green' "$rf" --green

  printf '%s\n' 'Notes `` literal ` and <!-- ``' 'Also \<!--' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'code spans and escaped comment markers leave actual Check rows visible' \
    0 '1 done Check(s), every one green' "$rf" --green
  printf '%s\n' 'Notes `` literal' 'and <!-- here ``' '' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'a multiline code span keeps its comment marker literal during replay' \
    0 '1 done Check(s), every one green' "$rf" --green
  printf '%s\n' 'Notes <!--' 'First note' '--> <!--' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps adjacent comments together through their closing lines' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' '- Notes <!--' '  First note' \
    '| I9 | example | Sample | done | abc1234 |' '  -->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps a lazy list continuation inside its paragraph' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' 'Notes <!--' '| Label | Example |' '| --- |' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps mismatched table columns inside the paragraph' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' 'Notes <!--' '    Indented note' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps an indented continuation inside its paragraph' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' 'Notes <!--' '| Topic | Description |' '    | --- | --- |' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps a code-indented delimiter inside its paragraph' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' 'Notes <!--' \
    '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' > "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  printf '%s\n' '-->' >> "$rf"
  probe 'static checkpoint reading sees the table when its delimiter starts in the same container' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' '- Notes <!--' '| Topic | Description |' '| --- | --- |' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps an unindented table lookalike inside list prose' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' 'Notes <!--' '####### Continued paragraph' \
    '| I9 | example | Sample | done | abc1234 |' '-->' '' > "$rf"
  printf '%s\n' '| ID | Increment | Check | Status | Commit |' '|---|---|---|---|---|' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  probe 'static checkpoint reading keeps seven hashes inside paragraph text' \
    0 '1 row(s)' "$rf" --check
  printf '%s\n' '- Notes <!--' \
    '  | ID | Increment | Check | Status | Commit |' '  |---|---|---|---|---|' > "$rf"
  printf '  ' >> "$rf"
  cp_row "$rf" I1 '`echo actual` → `actual`'
  printf '%s\n' '  -->' >> "$rf"
  probe 'static checkpoint reading sees a table that starts inside the active list item' \
    0 '1 row(s)' "$rf" --check
  cp_head "$rf"; cp_row "$rf" I1 '`false` → `before`'
  probe 'review refuses empty stdout and reports expected, actual and rc' 1 \
    "I1: expected 'before', got <empty stdout> (rc 1)" "$rf" --green
  cp_head "$rf"; cp_row "$rf" I2 '`echo pending` → `pending`' pending
  probe 'review distinguishes no completed Checks from a green measure' 93 'has no done row' "$rf" --green
  cp_head "$rf"; cp_row "$rf" I1 '`touch ran-check; echo here` → `here`'
  probe_on 'the static check does not run a completed Check' 0 notran "$green_witness" "$rf" --check
  printf 'I2 | slice | `echo here` → `here` | done | abc1234 |\n' >> "$rf"
  probe 'review refuses an unreadable row by name' 1 "row I2 has no leading '|'" "$rf" --green
  probe_on 'review validates the whole table before running any Check' 1 notran "$green_witness" "$rf" --green
  cp_head "$rf"; cp_row "$rf" I1 '`touch ran-check; echo here` → `here`'
  cp_row "$rf" I2 'echo here → here'
  probe 'review names a completed Check it cannot parse' 1 "I2 has a Check outside the strict form" "$rf" --green
  probe_on 'review refuses an unreadable completed Check before running any Check' 1 \
    notran "$green_witness" "$rf" --green
  cp_head "$rf"; cp_row "$rf" I1 '`echo here` → `here`' complete
  probe 'review refuses a row with an unknown status' 1 "I1 has invalid status 'complete'" "$rf" --green
  if [ "$FAILS" -eq "$green_f0" ]; then
    pass 'review replays completed checks and reports drift'
  fi

  # bash 4.0-4.3 call an EMPTY array unbound under `set -u`, and the kit promises bash 4+ (issue
  # #223): `"${w[*]}"` over a Check that printed nothing killed red_norm with `w[*]: unbound
  # variable` on stderr — measured in docker bash:4.3, the verdict right only because the dead
  # substitution left the same empty string. The bash 5 this suite runs on cannot reproduce it
  # (BASH_COMPAT=4.3 does not either), so the assertion reads the function: the guarded expansion
  # check-todo.sh already uses, or red.
  PROBES=$((PROBES + 1))
  case "$(declare -f red_norm)" in
    *'${w[@]+"${w[*]}"}'*)
      pass 'red_norm guards its empty array, which bash 4.0-4.3 call unbound under set -u' ;;
    *) printf 'SENSOR-BROKEN: red_norm expands its array unguarded — bash 4.0-4.3 call an empty one unbound under set -u\n' >&2
       FAILS=$((FAILS + 1)); fail_rc 90 ;;
  esac

  PROBES=$((PROBES + 1))
  if selective_review_fixture "$box/selective"; then
    pass 'selective review replays every check without valid input evidence'
  else
    fail 'selective review replays every check without valid input evidence'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if beside_fixture "$box/beside"; then
    pass 'Checks run side by side without changing what the replay says'
  else
    fail 'Checks run side by side without changing what the replay says'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_log_fixture "$box/suite"; then
    rule_ok '--green --suite-log answers a merged-output sensor from the green suite of this commit'
    rule_ok 'partial suite coverage reruns the whole Check and records execution'
  else
    fail 'rule: --green --suite-log answers a merged-output sensor from the green suite of this commit'
    fail 'rule: partial suite coverage reruns the whole Check and records execution'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_provenance_fixture "$box/provenance"; then
    rule_ok 'suite log provenance matches the compatible producer'
  else
    fail 'rule: suite log provenance matches the compatible producer'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_projection_fixture "$box/projection-order" ordered; then
    rule_ok 'suite replay respects ordered Check inputs and single execution'
  else
    fail 'rule: suite replay respects ordered Check inputs and single execution'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_projection_fixture "$box/projection-coverage" coverage; then
    rule_ok 'suite replay rejects indirect partial coverage'
  else
    fail 'rule: suite replay rejects indirect partial coverage'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_projection_fixture "$box/projection-proof" proof; then
    rule_ok 'suite replay reruns a Check that reads proof written by a sensor'
  else
    fail 'rule: suite replay reruns a Check that reads proof written by a sensor'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_sensor_order_fixture "$box/sensor-order" reversed buffered gap compatible; then
    rule_ok 'suite replay preserves sensor order with dependent captures'
  else
    fail 'rule: suite replay preserves sensor order with dependent captures'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_sensor_order_fixture "$box/sensor-prefix" prep prep-unlisted prep-silent control; then
    rule_ok 'suite replay rejects state prepared before captured sensors'
  else
    fail 'rule: suite replay rejects state prepared before captured sensors'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_sensor_order_fixture "$box/single-sensor-prefix" prep-one control-one; then
    rule_ok 'suite replay rejects state prepared before a single capture'
  else
    fail 'rule: suite replay rejects state prepared before a single capture'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_sensor_order_fixture "$box/unrecorded-prep" \
      prep-direct prep-hidden prep-direct-one prep-hidden-one prep-gap dynamic-one control control-one; then
    rule_ok 'suite replay rejects preparation outside recorded steps'
  else
    fail 'rule: suite replay rejects preparation outside recorded steps'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_step_boundary_fixture "$box/step-boundary"; then
    rule_ok 'suite replay rejects producer output between step boundaries'
  else
    fail 'rule: suite replay rejects producer output between step boundaries'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_gate_preflight_fixture "$box/gate-preflight"; then
    rule_ok 'the gate suite answers eligible Checks after its syntax preflight'
  else
    fail 'rule: the gate suite answers eligible Checks after its syntax preflight'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  PROBES=$((PROBES + 1))
  if suite_projection_sharing_fixture "$box/projection-sharing"; then
    rule_ok 'suite projection mismatches share a live sensor run'
  else
    fail 'rule: suite projection mismatches share a live sensor run'
    FAILS=$((FAILS + 1)); fail_rc 90
  fi

  rm -rf "$box"

  if [ "$PROBES" -lt "$PROBE_FLOOR" ]; then
    printf 'SENSOR-BROKEN: only %d probe(s) ran, expected at least %d — probes were deleted\n' \
      "$PROBES" "$PROBE_FLOOR" >&2
    fail_rc 92
  fi
  if [ "$RULE_LINES" -lt "$RULE_FLOOR" ]; then
    printf 'SENSOR-BROKEN: %d rule line(s) printed, expected %d — a group failed or its line was deleted\n' \
      "$RULE_LINES" "$RULE_FLOOR" >&2
    fail_rc 92
  fi
  if [ "$FAILS" -ne 0 ] && [ "$SELFTEST_RC" -eq 0 ]; then
    printf 'SENSOR-BROKEN: %d probe(s) failed but the rc setter stayed silent\n' "$FAILS" >&2
    SELFTEST_RC=92
  fi
  return "$SELFTEST_RC"
}
# The ONE survivor of the adversarial pass, named rather than hidden, and not reachable in one
# edit: neutering the probe bodies AND lowering PROBE_FLOOR to match. Measured, not assumed —
# each of the three near misses was paired with a real sabotage and died:
#   - probe()'s rc check alone neutered -> the message half still bites (rc 91)
#   - probe()'s message check alone neutered -> the rc half still bites (rc 90)
#   - fail_rc alone neutered -> the FAILS cross-check still bites (rc 92)

case "${1:-}" in
  --selftest) selftest; exit $? ;;
  # `${2-}` and not `${2:-}`: an EMPTY argument is a caller passing an unset variable, and it must
  # not default into a path that answers "ok" about a file nobody named.
  --risks|--risks-required)
              if [ "$#" -ne 2 ] || [ -z "$2" ]; then fail "$1 takes one mission directory"; exit 96; fi
              risk_links "$2" "$1"; exit $? ;;
  --check)    check_one "${2-}"; exit $? ;;
  --scan)     scan "${2-}"; exit $? ;;
  --calibrate) calibrate "${2-}"; exit $? ;;
  --red)      red_args "$@"; exit $? ;;
  --green)    suite_option=''; suite_at=$(($# - 1))
              if [ "$#" -ge 4 ] && [ "${!suite_at}" = --suite-log ] && [ -n "${!#}" ]; then
                suite_option="${!#}"
                set -- "${@:1:$#-2}"
              fi
              if [ "$#" -le 2 ]; then red_one "${2-}" green '' '' '' "$suite_option"; exit $?; fi
              if [ "$#" -ge 4 ] && [ "$3" = --review ] && [[ "$4" =~ ^[0-9]{8}-[a-z0-9-]+$ ]]; then
                if [ "$#" -eq 4 ]; then red_one "$2" green '' "$4" '' "$suite_option"; exit $?; fi
                if [ "$#" -eq 6 ] && [ "$5" = --verified-inputs ] &&
                   [[ "$6" =~ ^([0-9a-f]{40}|[0-9a-f]{64}):[IFR][0-9]+(,[IFR][0-9]+)*$ ]]; then
                  red_one "$2" green '' "$4" "$6" "$suite_option"; exit $?
                fi
              fi
              fail '--green takes a checkpoint, optional --review <mission> and optional --verified-inputs <head>:<ids> and optional trailing --suite-log <log>'; exit 96 ;;
  '')         selftest || exit $?
              rc=0
              calibrate "$ROOT" || rc=1
              scan "$ROOT" || rc=$?
              exit "$rc" ;;
  *)          fail "unknown option: $1 (see the usage header)"; exit 96 ;;
esac
