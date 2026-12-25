#!/usr/bin/env bash
# Sensor for the template contract.
#
# The templates are not decoration: the runner greps them (the handoff frontmatter, the checkpoint
# table, the mission's PLAN-AUTO gate). If a heading or a key disappears, the matching gate starts
# lying in silence. This test fails first, loudly and cheaply.
#
# NOTE on the regexes below: they are deliberately Portuguese. They assert the contract of
# templates/, which is mission CONTENT in this repo's OUTPUT_LANG (pt-BR), not kit surface. The
# prose of this file is English because the file itself IS kit surface. Both are correct, and the
# split is the whole point of OUTPUT_LANG: a target repo declaring another language gets its
# artifacts in that language, while the kit stays readable to everyone.
#
# The mutation catalogue cannot reach this file (it sabotages bin/sdd; this one reads templates/),
# so it carries a selftest — see the block above the first `echo`. It did NOT for two missions, and
# the paragraph that stood here claimed the REVIEW_FLOOR plus an adversarial pass stood in for one,
# "not reachable in one edit". The r2 review of 20260818-lote-facil measured that sentence to be
# false: ONE deleted line inside `review_check` printed `23 assertion(s)` and `template contract
# intact` over a zero-byte templates/review.md.
#
# What survives now, named rather than hidden, and stated as TWO edits because that is what was
# measured: deleting the `selftest` call AND the SELFTEST_RAN guard that follows it; or neutering
# check() AND the negative controls that would catch it. Each alone turns this file red.
#
# DECLARED LIMIT (D15), moved here from TODO.md (issue #543): a `templates/` that is itself a symlink
# is copied as the link, and the probes would then append to the original. This repo has none.
#
# DECLARED LIMIT, since the r2 finding of `20260901-o-revisor-so-acha`: a run with
# SDD_TPL_SELFTEST_CHILD set still EXITS 0 when the rules pass. It has to — the end-to-end probe
# reads its child's rc, and a red child there means templates/ is genuinely broken. What that run no
# longer buys is the word `intact` and the silence; it announces the skip on stderr and says so on
# its last stdout line, and both halves carry their own probe. So the residue is a reader who sets
# the variable, ignores two loud lines, and reads rc alone — not a sensor that certifies itself.
#
# THAT RESIDUE HAD A NAME, and r3 finding #3 of the same mission is who said it: `run()` in
# tests/run-all.sh reads the rc and nothing else, and that file is TEST_CMD, so the abstract
# "a reader" was every gate of every mission. It is closed at the source — run-all.sh now REFUSES
# to run with the variable in its environment, the shape check-mutation.sh already uses for
# SDD_MUTANT — and the refusal carries its own probe in the selftest below. What is left is a
# reader OUTSIDE this kit doing the same thing, which no sensor here can reach.
#
# The REVIEW routing probe below covers its specific contract in agents, docs and the prompt.
# The wider product-prose drift is owned by DOCS. refute() reads templates/ only, and
# check-lang.sh reads README.md and the docs/ surface for LANGUAGE and nothing else. The owner of
# that prose is the DOCS phase: its drift checklist (45-docs.md) walks the whole mission diff, and
# gate_DOCS refuses a row still pending. Measured not to fail open on 2026-10-04: the agent table
# of README.md names the 8 hats agents/ carries; config/schema.md is held against load_config()
# by `sdd health` (check 5, key-without-doc and doc-without-key); and the drifts on record were
# caught before the merge — 20260901-o-revisor-so-acha changed the reviewer contract in seven
# places, a QA journey caught the sixth and only the DOCS phase the seventh. Reopens when a
# contract drift reaches main.
#
# Usage: tests/check-templates.sh   (exit 0 = contract intact)

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Overridable for ONE reader: the selftest, which re-runs this very file over a doctored copy of
# templates/ to prove the whole path goes red — not just that a primitive does. `CDPATH=''` because
# the operand is relative and the bash that finds it through $CDPATH prints the resolved directory
# straight into the substitution (the CRITICAL of 20260817-eixo-do-juiz, RULE 2 of check-pipefail).
SELF_PATH="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
T="${SDD_TEMPLATES_DIR:-$ROOT/templates}"
fails=0

# Every grep this file performs, counted HERE and nowhere else. The counter used to live in the
# caller (`review_check` bumped it and then called check()), and the r2 review of 20260818-lote-facil
# measured what that bought: deleting the one line `check review.md "$1" "$2"` from the wrapper left
# this sensor printing `23 assertion(s)` and `template contract intact`, rc 0, over a
# `templates/review.md` of ZERO BYTES — the only carrier of the seven criteria gate_REVIEW cannot
# check itself. A floor over call sites counts intentions; a floor over this counts greps.
CHECKS_RUN=0
# The one writer of an ok line, with the prefix every other sensor of the suite prints: two spaces,
# `ok`, FOUR spaces. This file printed three for two missions — the only sensor that did — and
# the calibrate() of check-checkpoint.sh never saw it, because it read only `pass()` lines and this
# file had none (issue 151). Since issue 113 calibrate() reads every line that opens a quoted ok
# prefix, whatever prints it, and counts this file among the sixteen sensors either way.
pass() { printf '  ok    %s\n' "$*"; }
check() { # check <file> <regex> <description> [root, defaults to templates]
  local rc=0
  grep -qE "$2" "${4:-$T}/$1" || rc=1
  CHECKS_RUN=$((CHECKS_RUN + 1))
  if [ "$rc" -eq 0 ]; then
    pass "$1: $3"
  else
    printf '  FAIL %s: missing %s (regex: %s)\n' "$1" "$3" "$2" >&2
    fails=$((fails + 1))
  fi
}

# The mirror of check(), and the half of the contract check() cannot express: what a template must
# NOT carry. Prose left behind is invisible to every positive assertion in this file — the sections
# are all there, the gate parses, the sensor says `intact` — while the template goes on instructing
# the session to do the thing the mission deleted. Measured in `20260901-o-revisor-so-acha`: the
# round stopped fixing in I2, and templates/review.md kept telling the TL;DR to say "o que foi
# corrigido" and the finding that "virou correção" to reappear "com hash" in a section whose first
# sentence is "Esta rodada não conserta." — a template that argues with itself, aimed at the very
# first round to read it.
#
# grep rc is THREE-valued here and the case below reads all three: 1 (absent) is the only pass.
# `grep -q ... || rc=1` would have folded rc 2 into the pass and let a missing or unreadable file
# certify every refutation in this file — the fail-open check() pays a probe to avoid one line up.
#
# `-i`, and check() deliberately WITHOUT it: the two primitives want opposite directions. A heading
# is a byte contract the runner greps, so check() must refuse a capital that gate_REVIEW would not
# accept; a refutation is fail-safe when it is broader, and the r1 of `20260901-o-revisor-so-acha`
# measured the cost of the narrow version — `## O que foi corrigido` beside the new section, rc 0,
# `template contract intact`.
#
# Declared limit, MEASURED on GNU grep 3.11 and not reasoned about: `-i` folds ASCII in every
# locale, so the two spellings that matter here fold under `LC_ALL=C` too (`O que foi corrigido`
# and `Virou correção` both answer 0 — the differing letters are `O` and `V`). A spelling that
# capitalises the ACCENTED letter does not: `VIROU CORREÇÃO` answers 1 under `LC_ALL=C` and 0 under
# `C.UTF-8`. No probe covers that world — no template writes a heading in caps — so it is named
# here rather than denied, which is the shape `d4deb35`/`7cbc8e2` cost this repo to learn.
refute() { # refute <file> <regex> <description> — passes when the regex does NOT match
  local rc=0
  grep -qiE "$2" "$T/$1" 2>/dev/null || rc=$?
  CHECKS_RUN=$((CHECKS_RUN + 1))
  case "$rc" in
    1) pass "$1: does not carry $3" ;;
    0) printf '  FAIL %s: still carries %s (regex: %s)\n' "$1" "$3" "$2" >&2
       fails=$((fails + 1)) ;;
    *) printf '  FAIL %s: could not be read to refute %s (grep rc=%s)\n' "$1" "$3" "$rc" >&2
       fails=$((fails + 1)) ;;
  esac
}

# The two forbidden-prose regexes, ONE definition each. The rules at the bottom of this file apply
# them to the real `templates/review.md`; the selftest probe below applies the SAME two variables to
# a world that carries the capitalised spelling. A probe with its own hand-written copy would agree
# with a rule it never read — a constant wearing the clothes of a measurement, which is the failure
# this repo already paid for once in `check-kaizen.sh`.
FORBIDDEN_TLDR='o que foi corrigido'
FORBIDDEN_POINTER='virou correção'

# == the worker templates ==
#
# bin/sdd-worker (mission 20261117-o-worker-orquestrador) reads three things the runner does not:
# the lots table of a campaign, the frontmatter of its delegation, and the two optional keys a
# mission declares to belong to one (campaign:, lot:). Every key it reads is read from the
# FRONTMATTER and nowhere else, so a regex prefixed `fm:` below greps the frontmatter only: a key
# written in the prose of the body satisfies no reader, and must satisfy no assertion either. The
# lots are read from one table, so a regex prefixed `lotes:` greps that table only.
#
# One ok line per template, not one per grep, and not through check(): each line is a sentence a
# Check of that mission greps by name (`^  ok    worker templates: `), and check() prints
# `<file>: <description>`. The group passes when every regex in it matches; the first one that
# does not is named on stderr. One CHECKS_RUN per assertion, like every other primitive here. The
# definitions live above the selftest, which runs each rule over worlds of known answer (R9 of the
# same mission); the rules run below, with the other templates.
#
# The frontmatter is read the way fm_value (bin/sdd-worker) reads it: a file whose opening `---` is
# never closed has none, so its lines are held until the closing one and printed only then (achado
# #26 of the r5: printed as they came, they satisfied every fm: key of a file the worker reads
# nothing from).
frontmatter_of() { # frontmatter_of <file> — the lines between the opening --- and the closing one
  awk 'NR == 1 { if ($0 != "---") exit; next }
       $0 == "---" { closed = 1; exit }
       { held = held $0 "\n" }
       END { if (closed) printf "%s", held }' "$1" 2>/dev/null
}
# The lots are read the way lots_table (bin/sdd-worker) reads them: the first table under the line
# `## Lotes`, which ends at its first line that is not a row, inside a section that ends at the next
# `## ` heading (achado #27 of the r5: grepped over the whole file, a table under another heading
# satisfied the rule, and the worker read no lot). Declared limit: the header is matched on any
# line of that table, while the reader takes its first line as the header; a table whose first
# line is something else and whose header comes later was not built.
lots_of() { # lots_of <file> — the first table under `## Lotes`, one line per row
  awk '$0 == "## Lotes" { sec = 1; next }
       !sec { next }
       /^## / { exit }
       substr($0, 1, 1) != "|" { if (tbl) exit; next }
       { tbl = 1; print }' "$1" 2>/dev/null
}
worker_tpl() { # worker_tpl <file> <description> <regex>... — `fm:` reads the frontmatter, `lotes:` the lots
  local f="$1" desc="$2" re fm lots miss=""
  shift 2
  fm="$(frontmatter_of "$T/$f")"
  lots="$(lots_of "$T/$f")"
  for re in "$@"; do
    case "$re" in
      fm:*) grep -qE "${re#fm:}" <<< "$fm" || { miss="$re"; break; } ;;
      lotes:*) grep -qE "${re#lotes:}" <<< "$lots" || { miss="$re"; break; } ;;
      *) grep -qE "$re" "$T/$f" 2>/dev/null || { miss="$re"; break; } ;;
    esac
  done
  CHECKS_RUN=$((CHECKS_RUN + 1))
  if [ -z "$miss" ] && [ "$#" -gt 0 ]; then
    pass "worker templates: $desc"
  else
    printf '  FAIL  worker templates: %s — %s does not match %s\n' "$desc" "$f" "${miss:-<no regex>}" >&2
    fails=$((fails + 1))
  fi
}
# The regexes of the two worker templates a reader stops on, ONE definition each: the rules below
# read them, and so do the controls of the selftest, for the reason FORBIDDEN_TLDR gives.
LOTS_HEADER='lotes:^\| Lot \| Título \| Ceiling \| Itens \|$'
LOTS_ROW='lotes:^\| L[0-9]+ \| '
CAMPAIGN_TPL=('fm:^campaign: ' 'fm:^title: ' 'fm:^date: ' 'fm:^harness: ' 'fm:^plan_model: '
  'fm:^exec_model: ' '^## Lotes$' "$LOTS_HEADER" "$LOTS_ROW")
DELEGATION_TPL=('fm:^campaign: ' 'fm:^level: ' 'fm:^lots: ' 'fm:^expires: ' 'fm:^budget_mission_usd: '
  'fm:^budget_campaign_usd: ' 'fm:^signed:$')

# --- selftest ----------------------------------------------------------------------------------
# The debt CLAUDE.md names for this file, paid. Four of the five sensors the mutation catalogue
# cannot reach carry a selftest; this one carried REVIEW_FLOOR and a declared adversarial pass
# instead, and the r2 review of 20260818-lote-facil measured what that was worth — the floor
# counted CALL SITES, so one deleted line certified a zero-byte `templates/review.md` with
# `23 assertion(s)` and `template contract intact`.
#
# Moving the count inside check() fixes that and moves the turtle one shell out: a check() whose
# grep is gone counts just the same, and every assertion in this file then passes over any world.
# Nothing but a NEGATIVE CONTROL closes it — running the assertion primitive against a world whose
# answer is known and demanding that it says so.
broken() { printf '  SENSOR-BROKEN  %s\n' "$1" >&2; exit 92; }

selftest() {
  local box T_KEEP="$T" fails_keep="$fails" run_keep="$CHECKS_RUN"
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-tpl-selftest-XXXXXX")" || broken "no tmpdir — the probes never ran"
  [ -n "$box" ] && [ -d "$box" ] || broken "no tmpdir — the probes never ran"
  T="$box"
  printf 'hello\n' > "$box/probe.md"

  check probe.md '^hello' 'a regex that matches' >/dev/null 2>&1
  [ "$fails" -eq "$fails_keep" ] \
    || broken "check() counted a failure over a regex that DOES match — a rule that refuses every world distinguishes nothing"

  check probe.md '^nope' 'a regex that does not match' >/dev/null 2>&1
  [ "$fails" -eq "$((fails_keep + 1))" ] \
    || broken "check() stayed silent over a regex that does NOT match — the assertion primitive is a no-op and every ok line in this file is decoration"

  # A missing file is the zero-byte template's neighbour, and it must accuse rather than crash.
  check absent.md '^anything' 'a file that is not there' >/dev/null 2>&1
  [ "$fails" -eq "$((fails_keep + 2))" ] \
    || broken "check() stayed silent over a file that does not exist"

  # refute() gets the same treatment, and it needs it more: a primitive whose pass is the SILENCE
  # of a grep degrades into a no-op without changing a single line of output. Neutered, every
  # `does not carry` line below becomes a claim about a grep nobody ran.
  refute probe.md '^nope' 'a regex that does not match' >/dev/null 2>&1
  [ "$fails" -eq "$((fails_keep + 2))" ] \
    || broken "refute() counted a failure over a regex that does NOT match — a refutation that refuses every world refutes nothing"

  refute probe.md '^hello' 'a regex that DOES match' >/dev/null 2>&1
  [ "$fails" -eq "$((fails_keep + 3))" ] \
    || broken "refute() stayed silent over prose that IS there — the forbidden-prose rules are decoration"

  # rc 2, the fail-open that the case in refute() exists to close: no file, no verdict.
  refute absent.md '^anything' 'a file that is not there' >/dev/null 2>&1
  [ "$fails" -eq "$((fails_keep + 4))" ] \
    || broken "refute() passed over a file it could not read — an unreadable template refutes everything for free"

  # r1 of `20260901-o-revisor-so-acha`, finding #2: both forbidden-prose rules were case-sensitive,
  # so the old section `## O que foi corrigido` — capital O, the very heading the comment beside the
  # rules says it fears — could be reintroduced BESIDE the new one and this sensor still printed
  # `template contract intact` and exited 0. Reproduced before this probe was written: that section
  # appended to the real template left `bash tests/check-templates.sh` at rc 0.
  #
  # The probe reads the SAME two variables the rules read; a hand-written copy of the regex would
  # agree with a rule it never saw. The world carries the spelling in the shape the defect had — a
  # heading and a sentence, not a bare lowercase phrase.
  printf '## O que foi corrigido\n\nO achado #3 Virou correção nesta rodada, com hash.\n' \
    > "$box/capitalised.md"
  refute capitalised.md "$FORBIDDEN_TLDR"    'the capitalised TL;DR field' > "$box/cap1.out" 2>&1
  refute capitalised.md "$FORBIDDEN_POINTER" 'the capitalised pointer'     > "$box/cap2.out" 2>&1
  # Counting the failures is NOT enough, and this is the fail-open the first draft of this probe
  # carried: refute() bumps `fails` for rc 0 (prose is there) AND for rc 2 (file unreadable), so a
  # world whose printf never landed would satisfy a counter and prove nothing. The floor is the
  # WORDING of the branch — `still carries` is the rc-0 line and nothing else prints it.
  grep -q 'still carries' "$box/cap1.out" && grep -q 'still carries' "$box/cap2.out" \
    || broken "the forbidden-prose rules read past the capitalised spelling — '## O que foi corrigido' can be shipped beside the new section and this sensor still says the template contract is intact"
  printf '  ok    self-test: the forbidden-prose rules catch the capitalised spelling too\n'

  # And the counter the floor reads counts GREPS, not calls: eight probes above, eight counted.
  [ "$CHECKS_RUN" -eq "$((run_keep + 8))" ] \
    || broken "CHECKS_RUN moved by $((CHECKS_RUN - run_keep)) over 8 checks — the floor is counting something other than the greps it performed"

  # The probes above measure the PRIMITIVE. The finding was about the SENSOR: `rc 0` over a
  # templates/ that ships both sections. A rule rewritten to inline its own case-sensitive literal
  # would leave every probe above green, because none of them runs the rules. So this one re-runs
  # the whole file over a doctored copy — the `--check <file>` shape CLAUDE.md names, with an env
  # guard instead of a flag so the child does not selftest itself into a recursion.
  mkdir "$box/tests" && cp -r "$T_KEEP" "$box/tpl" && cp -r "$ROOT/agents" "$box/agents" &&
    ln -s "$ROOT/commands" "$box/commands" &&
    ln -s "$ROOT/tests/isolate-git.sh" "$ROOT/tests/check-todo.sh" "$box/tests/" &&
    cp "$SELF_PATH" "$box/tests/check-templates.sh" \
    || broken "could not build the template and agent copies — the end-to-end probe never ran"
  local ctl_rc=0 poison_rc=0 poison_out
  # Negative control FIRST, and it is not ceremony — the sabotage pass measured what it buys. With
  # the control deleted and the copy replaced by an empty directory, the poison run still finds its
  # own `>>`-appended heading, the case below reads `still carries`, and this whole sensor exits 0
  # over a probe that never touched templates/ at all. Control back in: rc 92. So the probe that
  # would otherwise certify itself is the one thing the control refuses.
  #
  # When the control IS red the honest answer is "I cannot tell which", and the two candidates are far apart
  # — templates/ is genuinely broken, or this probe is decoration — so the child's own complaint is
  # replayed instead of swallowed. Measured: without this, a real forbidden-prose regression exits
  # 92 quoting the control and never names the line the reader has to fix.
  SDD_TPL_SELFTEST_CHILD=1 SDD_TEMPLATES_DIR="$box/tpl" bash "$box/tests/check-templates.sh" > "$box/ctl.out" 2>&1 || ctl_rc=$?
  if [ "$ctl_rc" -ne 0 ]; then
    printf '  --- what the end-to-end child said about the real templates/ ---\n' >&2
    cat "$box/ctl.out" >&2
    broken "the end-to-end child is red (rc=$ctl_rc) over an untouched copy of templates/ — either templates/ is genuinely broken (its complaint is above, and the rules further down say the same) or this probe would have 'caught' the poison by failing at everything"
  fi
  # r2 of `20260901-o-revisor-so-acha`, finding #1 (HIGH), and it is about the env guard at the
  # bottom of this file rather than about any rule below it. That branch used to answer the
  # recursion problem by setting `SELFTEST_RAN=1` — the exact value the vacuity guard at the end
  # reads — so `SDD_TPL_SELFTEST_CHILD=1 bash tests/check-templates.sh` printed
  # `template contract intact` at rc 0 having run ZERO probes over its own primitives. Reproduced
  # before these two probes were written: rc 0, one `template contract intact`, zero `self-test:`
  # lines. The comment that stood by the guard argued a flag would be worse because "a human could
  # pass it", while the Check of the R5 line in this repo's own checkpoint.md was teaching a human
  # to pass THIS one. An env var was never harder to type — only harder to see.
  #
  # `ctl.out` IS that world, and that is why it is read back instead of built again: the control run
  # above is a top-level run of this file with the variable set, over an untouched copy of
  # templates/. A second fixture would be a hand-written copy of a world the child never saw.
  #
  # Floor first, and it is not ceremony: `grep -q` over an empty file answers "absent", so the
  # second probe would pass for free over a child that never printed anything — the vacuity this
  # whole block exists to refuse. Measured: pointed at an empty file, the floor goes red instead.
  grep -q '^== templates/missao.md ==' "$box/ctl.out" \
    || broken "the skipped child printed none of the rules — the two probes below would be reading an empty world, and both would pass"
  grep -q 'template contract intact' "$box/ctl.out" \
    && broken "a run with SDD_TPL_SELFTEST_CHILD set certifies the template contract while skipping every probe above it — the environment buys the clean bill of health the selftest exists to earn"
  printf '  ok    self-test: the probes cannot be skipped from the environment\n'

  # Half two, and it needs its own probe because it has its own sabotage: the first probe only
  # demands that the word `intact` is gone. Silence would satisfy it, and silence is how a reader
  # fails to notice that this run proved nothing about itself. The two carriers are deliberately
  # different strings — this token prints on stderr and fires even when the rules FAIL, while the
  # terminal stdout line only replaces `intact` on the clean run — so neither probe can pass on the
  # other one's evidence.
  grep -q 'SELF-TEST SKIPPED' "$box/ctl.out" \
    || broken "the skipped child said nothing about having skipped — a reader cannot tell a run that proved its primitives from one that proved nothing"
  printf '  ok    self-test: skipping the probes is announced, never silent\n'

  # THE RESIDUE OF THE TWO PROBES ABOVE HAD A CONSUMER, and this closes it. r3 of
  # `20260901-o-revisor-so-acha`, finding #3: the limit this file's header declares — "a reader who
  # sets the variable, ignores two loud lines, and reads rc alone" — was not hypothetical. `run()`
  # in tests/run-all.sh reads the exit status and NOTHING else, and that file is TEST_CMD, so a
  # stale export in a shell bought `suite green` over a sensor that had proved nothing about
  # itself, at every gate of every mission. Measured before this probe was written:
  # `SDD_TPL_SELFTEST_CHILD=1 bash tests/check-templates.sh` ⇒ rc 0, zero `self-test:` lines, and
  # `run-all.sh --list` exiting 0 with all 14 steps. The fix is over there, in run-all.sh's own
  # shape for SDD_MUTANT; this is the probe that it exists.
  #
  # `--list` AND NOT A REAL RUN, for two reasons that both matter. Cost is the small one. The big
  # one is recursion: this file is a step of that suite, so a probe that ran the suite for real
  # would fork-bomb the machine of whoever deleted the refusal — the exact edit this probe exists
  # to catch. `--list` executes no step, so the sabotaged world is merely green and reported,
  # never a bomb.
  #
  # THE CLEAN `--list` IS THE FLOOR, and it is not ceremony: without it a run-all.sh broken for any
  # other reason would exit non-zero with the variable set too, and this probe would read someone
  # else's failure as the refusal. The floor demands the same command answer 0 when the environment
  # is clean, so what is measured is the DIFFERENCE the variable makes. The refusal is demanded BY
  # NAME as well as by rc, for the same reason: a suite that died of anything else also exits 1.
  local list_rc=0 refuse_rc=0 refuse_out
  bash "$ROOT/tests/run-all.sh" --list >/dev/null 2>&1 || list_rc=$?
  [ "$list_rc" -eq 0 ] \
    || broken "tests/run-all.sh --list is red (rc=$list_rc) with a clean environment — the probe below would read that failure as the refusal it is trying to measure"
  refuse_out="$(SDD_TPL_SELFTEST_CHILD=1 bash "$ROOT/tests/run-all.sh" --list 2>&1)" || refuse_rc=$?
  if [ "$refuse_rc" -eq 0 ]; then
    broken "tests/run-all.sh runs with SDD_TPL_SELFTEST_CHILD in its environment — this sensor would skip every probe above, exit 0 anyway, and run() reads nothing but that rc: the suite every gate calls would report green over a self-test that never happened"
  fi
  grep -q 'SDD_TPL_SELFTEST_CHILD' <<< "$refuse_out" \
    || broken "tests/run-all.sh exited non-zero with the variable set but never named it (rc=$refuse_rc) — a suite that died of something else is not a refusal, and the reader has nothing to unset"
  printf '  ok    self-test: the suite refuses to run with the selftest skip variable set\n'

  printf '\n## O que foi corrigido\n\n| Achado | Hash |\n|---|---|\n' >> "$box/tpl/review.md"
  # Keep the field and proposal prefixes so a prefix-only assertion misses the incomplete guidance.
  sed -i \
    -e 's/^\*\*Onde:\*\*.*/**Onde:** `<arquivos>`/' \
    -e 's/^Para um destino protegido em `\.claude\/`,.*/Para um destino protegido em `.claude\/`, registre o caminho./' \
    -e 's/^No EXEC, registre o texto proposto .*/No EXEC, registre o texto proposto em um arquivo da missão./' \
    -e '/^A DOCS leva o texto proposto /d' -e '/^Se a instalação for autorizada,/d' \
    -e '/^Para outro destino protegido,/d' "$box/tpl/plano.md" &&
    sed -i \
      -e '/^  Check the active harness /d' \
      -e 's/^  For a protected `\.claude\/` destination,.*/  For a protected `.claude\/` destination, name the path./' \
      -e 's/^  Name a proposal file .*/  Name a proposal file in the mission folder for EXEC to write the exact text./' \
      -e '/^  DOCS takes the proposal /d' -e '/^  An authorized install /d' \
      -e '/^  For another protected destination,/d' "$box/agents/sdd-planner.md" &&
    sed -i '/^When the plan names a protected `\.claude\/` destination,/d' "$box/agents/sdd-docs.md" \
    || broken "could not alter the protected-path instructions in the plan and agent copies"
  poison_out="$(SDD_TPL_SELFTEST_CHILD=1 SDD_TEMPLATES_DIR="$box/tpl" bash "$box/tests/check-templates.sh" 2>&1)" \
    || poison_rc=$?
  case "$poison_rc:$poison_out" in
    0:*) broken "a templates/review.md shipping '## O que foi corrigido' beside the new section exits 0 — the very rc the r1 of 20260901-o-revisor-so-acha reproduced" ;;
    *"still carries the TL;DR field"*) : ;;
    *) broken "the doctored templates/ turned this sensor red (rc=$poison_rc) but not through the forbidden-prose rule — a red for the wrong reason is not a measurement" ;;
  esac
  printf '  ok    self-test: templates/ shipping the old section beside the new one turns this sensor red\n'
  [ "$poison_rc" -eq 1 ] || broken "the doctored templates returned $poison_rc instead of 1"
  local plan_rule
  for plan_rule in \
      'plano.md: missing the Where field names writable paths and owners' \
      'plano.md: missing plan preserves protected harness paths' \
      'plano.md: missing EXEC can check the proposal before DOCS' \
      'plano.md: missing DOCS carries the proposal to the PR' \
      'plano.md: missing authorized installs name the editable source and command' \
      'plano.md: missing the plan raises other permission questions in the grill' \
      'agents/sdd-planner.md: missing planner checks the harness and phase boundaries' \
      'agents/sdd-planner.md: missing planner names the authorized owner' \
      'agents/sdd-planner.md: missing planner points the Check to an EXEC deliverable' \
      'agents/sdd-planner.md: missing planner sends the proposal through DOCS to publication' \
      'agents/sdd-planner.md: missing planner names the authorized source and installation command' \
      'agents/sdd-planner.md: missing planner raises other permission questions in the grill' \
      'agents/sdd-docs.md: missing DOCS takes up the proposal named in the plan'; do
    grep -qF "FAIL $plan_rule (" <<< "$poison_out" \
      || broken "the copies with incomplete protected-path instructions did not report: $plan_rule"
  done
  pass 'self-test: protected-path assertions reject incomplete instructions'

  # The worker templates (R9 of 20261117-o-worker-orquestrador, achados #26 and #27 of the r5).
  # Each rule of worker_tpl runs over worlds whose answer is known: the real template copied, which
  # has to pass, and that copy with one thing changed, which has to fail naming the regex the
  # reader stops at — a wording only that branch prints. Every world is proved built before it is
  # read: a doctoring that stopped matching would hand the control an unchanged copy.
  tpl_world() { # tpl_world <file under the box> <the regex it must name, or - for a pass> <regex>...
    local f="$1" want="$2" before="$fails"
    shift 2
    worker_tpl "$f" control "$@" > "$box/tpl.out" 2>&1
    if [ "$want" = - ]; then
      [ "$fails" -eq "$before" ] && grep -qxF '  ok    worker templates: control' "$box/tpl.out"
    else
      [ "$fails" -eq "$((before + 1))" ] \
        && grep -qxF "  FAIL  worker templates: control — $f does not match $want" "$box/tpl.out"
    fi
  }
  cp "$T_KEEP/delegation.md" "$box/deleg.md"
  awk 'NR > 1 && $0 == "---" && !cut { cut = 1; next } { print }' "$T_KEEP/delegation.md" > "$box/deleg-open.md"
  [ "$(grep -cx -- '---' "$box/deleg-open.md")" = 1 ] \
    || broken "the world with no closing --- was not built: deleg-open.md keeps another delimiter line"
  tpl_world deleg.md - "${DELEGATION_TPL[@]}" \
    || broken "worker_tpl refused templates/delegation.md as it is — the control below would read any failure as the rule's"
  tpl_world deleg-open.md 'fm:^campaign: ' "${DELEGATION_TPL[@]}" \
    || broken "a delegation.md with no closing --- is not refused at its first fm: key, and fm_value (bin/sdd-worker) reads none of them"
  printf '  ok    worker templates: a frontmatter with no closing --- holds no key, as fm_value reads it\n'

  # The lots: the first table under `## Lotes`, as lots_table reads it. Five worlds, each the
  # template with one edit: another heading between `## Lotes` and the table (the reader stops at
  # it), the heading spelt `## Lotes antigos` with an empty `## Lotes` at the end, the table moved
  # above the heading, another table first under the heading, and a blank line between the
  # separator and the rows (the reader's table ends there). camp-near is the only world that refuses
  # the exact heading of lots_of, camp-above its `!sec` and camp-cut its `## ` bound (the end of the
  # table is refused by camp-first and by camp-split), so the list of worlds is the composition,
  # and a world dropped from it is a line no probe holds.
  # Declared limit: the two positive controls have no world of their own. A worker_tpl that refuses
  # a whole template is red by the rule below and by the wording each negative control demands;
  # they stay because they say which of the two failed.
  cp "$T_KEEP/campaign.md" "$box/camp.md"
  awk '{ print } $0 == "## Lotes" { print ""; print "## Outra seção" }' "$T_KEEP/campaign.md" > "$box/camp-cut.md"
  awk '$0 == "## Lotes" { print "## Lotes antigos"; next } { print } END { print ""; print "## Lotes" }' \
    "$T_KEEP/campaign.md" > "$box/camp-near.md"
  awk '$0 == "## Lotes" { held = 1; next } held == 1 && /^\|/ { tbl = 1 }
       held == 1 && tbl && !/^\|/ { print "## Lotes"; print ""; held = 2 } { print }' \
    "$T_KEEP/campaign.md" > "$box/camp-above.md"
  awk '{ print } $0 == "## Lotes" { print ""; print "| Nota |"; print "|---|"; print "| x |" }' \
    "$T_KEEP/campaign.md" > "$box/camp-first.md"
  awk '{ print } /^\|---\|/ && !cut { cut = 1; print "" }' "$T_KEEP/campaign.md" > "$box/camp-split.md"
  { grep -qx '## Outra seção' "$box/camp-cut.md" \
      && [ "$(tail -n 1 "$box/camp-near.md")" = '## Lotes' ] && grep -qx '## Lotes antigos' "$box/camp-near.md" \
      && [ "$(grep -nx '## Lotes' "$box/camp-above.md" | cut -d: -f1)" -gt "$(grep -n '^| Lot |' "$box/camp-above.md" | cut -d: -f1)" ] \
      && grep -qx '| Nota |' "$box/camp-first.md" \
      && [ "$(awk 'p { print "<" $0 ">"; exit } /^\|---\|/ { p = 1 }' "$box/camp-split.md")" = '<>' ]; } 2>/dev/null \
    || broken "a world of the lots control was not built — the probe below would read an unchanged copy"
  tpl_world camp.md - "${CAMPAIGN_TPL[@]}" \
    || broken "worker_tpl refused templates/campaign.md as it is — the controls below would read any failure as the rule's"
  for w in camp-cut camp-near camp-above camp-first; do
    tpl_world "$w.md" "$LOTS_HEADER" "${CAMPAIGN_TPL[@]}" \
      || broken "$w.md is not refused at the lots header, and lots_table (bin/sdd-worker) reads no lot in it"
  done
  tpl_world camp-split.md "$LOTS_ROW" "${CAMPAIGN_TPL[@]}" \
    || broken "camp-split.md is not refused at the lots row, with no row in the first table under ## Lotes, where lots_table reads none"
  printf '  ok    worker templates: a lot row counts only in the first table under ## Lotes, as lots_table reads it\n'

  rm -rf "$box"
  T="$T_KEEP"; fails="$fails_keep"; CHECKS_RUN="$run_keep"
  SELFTEST_RAN=1
}
SELFTEST_RAN=0
SELFTEST_SKIPPED=0
# The child spawned by the end-to-end probe skips the selftest — it exists to answer one question
# ("does this file go red over that templates/?") and running the probes again would recurse.
#
# What it must NOT do is write SELFTEST_RAN, and that is finding #1 (HIGH) of the r2 of
# `20260901-o-revisor-so-acha`. This branch used to set exactly the value the vacuity guard at the
# end of this file reads, so the variable bought `template contract intact` at rc 0 over zero
# probes. The comment that stood here defended the env var over a flag because "a human could pass"
# a flag — and the R5 Check in this repo's own checkpoint.md had a human passing this variable as a
# shortcut. Skipping is therefore its own state now, and the two states are read separately below.
#
# It still exits 0 when the rules pass, and that is a DECLARED limit rather than an oversight: the
# control run reads the child's rc, and a red child there means "templates/ is genuinely broken".
# What the run loses is the word `intact` and the silence — never the exit code the parent needs.
# The one reader that limit could still fool inside this kit — run-all.sh, which is TEST_CMD and
# reads the rc alone — refuses to start with this variable set (r3 finding #3); see the header.
if [ -n "${SDD_TPL_SELFTEST_CHILD:-}" ]; then
  SELFTEST_SKIPPED=1
else
  selftest
fi

publisher_push_probe() (
  local hat="$ROOT/agents/sdd-publisher.md" box base head result wants route expected_branch actual_branch
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-publisher-XXXXXX")" || return 1
  trap 'rm -rf -- "$box"' EXIT
  awk '/^```bash publisher-checked-push$/ { read_block=1; next }
       read_block && /^```$/ { exit }
       read_block' "$hat" > "$box/sequence"
  if [ ! -s "$box/sequence" ]; then
    echo 'publisher has no executable pre-push sequence' >&2
    return 1
  fi
  for route in '### 3.' '### 4.' '### 5.'; do
    awk -v route="$route" 'index($0, route " ") == 1 { active=1; next }
         /^### / { active=0 }
         active && /`publisher_checked_push`/ { found=1 }
         END { exit !found }' "$hat" || { echo "missing checked push in $route" >&2; return 1; }
  done
  [ "$(grep -Fc 'git push' "$hat")" -eq 1 ] || return 1

  local SDD_HOME="$ROOT" DEFAULT_BRANCH=main MISSION_BRANCH=mission TODO_FILE='notes/team TODO.md'
  export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
  git init -q --template= -b "$DEFAULT_BRANCH" "$box/base" &&
    git -C "$box/base" config user.name Fixture &&
    git -C "$box/base" config user.email fixture@example.invalid &&
    mkdir -- "$box/base/notes" &&
    cp -- "$ROOT/templates/todo.md" "$box/base/$TODO_FILE" &&
    printf 'anchor_symbol\n' > "$box/base/anchor.txt" &&
    git -C "$box/base" add . &&
    git -C "$box/base" commit -qm root &&
    git clone -q --template= -b "$DEFAULT_BRANCH" "$box/base" "$box/mission" &&
    git -C "$box/mission" remote set-url --push origin "$box/no-push" &&
    cd -- "$box/mission" &&
    git config user.name Fixture &&
    git config user.email fixture@example.invalid &&
    git switch -qc mission &&
    sed -i '/^<!-- sdd:open -->$/a\- [ ] **Publish a checked finding** — `anchor.txt:1` (`anchor_symbol`) — keeps evidence.' "$TODO_FILE" &&
    git add -- "$TODO_FILE" &&
    git commit -qm implementation || return 1

  git() {
    case "$1" in
      fetch) printf 'fetch\n' >> "$box/trace" ;;
      push) printf 'push %s %s\n' "$2" "$3" >> "$box/trace"; return ;;
    esac
    command git "$@"
  }
  bash() {
    printf 'measure %s %s %s %s %s\n' "$@" >> "$box/trace"
    command bash "$@"
  }
  # shellcheck disable=SC1091
  . "$box/sequence" || return 1
  if [ "${1:-}" = branch ]; then
    git branch other || return 1
    for route in other main --detach mission; do
      git switch -q "$route" || return 1
      case "$route" in
        main) expected_branch=main ;;
        mission) expected_branch='' ;;
        *) expected_branch="$MISSION_BRANCH" ;;
      esac
      actual_branch="$(git symbolic-ref --quiet HEAD)" || actual_branch='<detached HEAD>'
      : > "$box/trace"
      result="$(MISSION_BRANCH="$expected_branch" publisher_checked_push 2>&1)" && {
        printf 'publisher accepted branch fixture %s\n' "$route" >&2
        return 1
      }
      [[ "$result" == *'status: blocked'* &&
         "$result" == *"Expected the mission branch '${expected_branch:-<unset>}'"* &&
         "$result" == *"found '$actual_branch'"* && ! -s "$box/trace" ]] ||
        { printf 'branch fixture %s did not stop before fetch: %s\n' "$route" "$result" >&2; return 1; }
    done
    return 0
  fi
  for route in initial record retry; do
    base="$(git -C "$box/base" rev-parse HEAD)" && head="$(git rev-parse HEAD)" || return 1
    : > "$box/trace"
    if [ "$route" = retry ]; then
      result="$(publisher_checked_push --proof-only 2>&1)" || { printf '%s\n' "$result" >&2; return 1; }
      wants="$(printf 'fetch\nmeasure %s --projected-merge %s %s %s\n' "$SDD_HOME/tests/check-todo.sh" "$base" "$head" "$TODO_FILE")"
      [[ "$result" == *"projected merge base=$base head=$head"* && "$(cat "$box/trace")" == "$wants" ]] ||
        { printf 'proof-only retry did not stop before push: %s\n%s\n' "$result" "$(cat "$box/trace")" >&2; return 1; }
      : > "$box/trace"
    fi
    result="$(publisher_checked_push 2>&1)" || { printf '%s\n' "$result" >&2; return 1; }
    wants="$(printf 'fetch\nmeasure %s --projected-merge %s %s %s\npush origin %s:refs/heads/mission\n' \
      "$SDD_HOME/tests/check-todo.sh" "$base" "$head" "$TODO_FILE" "$head")"
    [[ "$result" == *"projected merge base=$base head=$head"* && "$result" == *"1 measured, 0 off target"* &&
       "$(cat "$box/trace")" == "$wants" ]] ||
      { printf 'wrong order or pair in %s: %s\n%s\n' "$route" "$result" "$(cat "$box/trace")" >&2; return 1; }
    git -C "$box/base" commit --allow-empty -qm "base after $route" &&
      git commit --allow-empty -qm "head after $route" || return 1
  done

  git -C "$box/base" rm -q -- anchor.txt &&
    git -C "$box/base" commit -qm 'remove anchor target' &&
    base="$(git -C "$box/base" rev-parse HEAD)" && head="$(git rev-parse HEAD)" || return 1
  : > "$box/trace"
  if result="$(publisher_checked_push 2>&1)"; then return 1; fi
  wants="$(printf 'fetch\nmeasure %s --projected-merge %s %s %s\n' "$SDD_HOME/tests/check-todo.sh" "$base" "$head" "$TODO_FILE")"
  [[ "$result" == *'status: blocked'* && "$result" == *"base=$base head=$head"* &&
     "$result" == *'anchor `anchor.txt` names no file'* && "$(cat "$box/trace")" == "$wants" ]] ||
    { printf 'failed projection did not block push: %s\n%s\n' "$result" "$(cat "$box/trace")" >&2; return 1; }

  git remote set-url origin "$box/missing" || return 1
  : > "$box/trace"
  if result="$(publisher_checked_push 2>&1)"; then return 1; fi
  [[ "$result" == *'status: blocked'* && "$result" == *'fetch'* && "$(cat "$box/trace")" == fetch ]] ||
    { printf 'failed fetch reused a stale base: %s\n%s\n' "$result" "$(cat "$box/trace")" >&2; return 1; }
)

if [ "$SELFTEST_SKIPPED" -eq 0 ]; then
  if publisher_push_probe; then
    pass 'publisher verifies the projected todo before each push'
  else
    printf '  FAIL publisher verifies the projected todo before each push\n' >&2
    fails=$((fails + 1))
  fi
  if publisher_push_probe branch; then
    pass 'publisher refuses an unexpected branch before push'
  else
    printf '  FAIL publisher refuses an unexpected branch before push\n' >&2
    fails=$((fails + 1))
  fi
fi

echo "== templates/missao.md =="
for k in missao titulo data versao branch aprovacao ddd adr qa kaizen_log; do
  check missao.md "^${k}:" "frontmatter key '${k}'"
done
check missao.md '^## Problema \(Gemba\)'      "section 'Problema (Gemba)'"
check missao.md '^## Métrica'                 "section 'Métrica'"
check missao.md '^## Resultado esperado'      "section 'Resultado esperado'"
check missao.md '^## Fora de escopo'          "section 'Fora de escopo'"
check missao.md '^## Gate PLAN-AUTO'          "section 'Gate PLAN-AUTO'"
check missao.md '^## Checklist kaizen'        "kaizen checklist"
check missao.md '^## Checklist DDD'           "DDD checklist"
check missao.md '^## Decisões do grill'       "grill decisions"
check missao.md '^## Pendências para o humano' "open questions for the human"
for c in a b c d e f; do
  check missao.md "^\| ${c} \|" "PLAN-AUTO criterion '${c}'"
done
# Criterion d is asserted twice on purpose: the loop above proves the row exists, this proves it
# names the run that measures it (issue 92). "Executable" alone let a Check born green close
# PLAN-AUTO; the row now asks for the red, and cites the kit's --red by name.
check missao.md '^\| d \|.*tests/check-checkpoint\.sh --red' "PLAN-AUTO criterion d cites the --red run"
check missao.md '^risk_links: v1$' "new missions declare the risk-link format"
check missao.md '^\| d \|.*tests/check-checkpoint\.sh --risks' "PLAN-AUTO records the risk-link validation"

echo "== templates/plano.md =="
check plano.md '^## Contexto verificado'      "section 'Contexto verificado'"
check plano.md 'comando que mediu'            "the verified context records the command beside each measured fact"
check plano.md '^## Arquitetura da mudança'   "section 'Arquitetura da mudança'"
check plano.md '^## Incrementos'              "section 'Incrementos'"
check plano.md '^\*\*Onde:\*\* `<caminhos editáveis e fase responsável>`$' \
  "the Where field names writable paths and owners"
check plano.md '^Para um destino protegido em `[.]claude/`, registre o caminho e quem pode aplicar a proposta no PR[.]$' \
  "plan preserves protected harness paths"
check plano.md '^No EXEC, registre o texto proposto em um arquivo da missão e use esse arquivo no Check[.]$' \
  "EXEC can check the proposal before DOCS"
check plano.md '^A DOCS leva o texto proposto a `45-docs[.]md` para publicação no PR[.]$' \
  "DOCS carries the proposal to the PR"
check plano.md '^Se a instalação for autorizada, indique a fonte editável e o comando documentado[.]$' \
  "authorized installs name the editable source and command"
check plano.md '^Para outro destino protegido, confirme uma rota autorizada no grill antes de atribuir o incremento[.]$' \
  "the plan raises other permission questions in the grill"
check agents/sdd-planner.md '^  Check the active harness and the write scope \(`writes:`\) of the phase before assigning a destination[.]$' \
  "planner checks the harness and phase boundaries" "$ROOT"
check agents/sdd-planner.md '^  For a protected `[.]claude/` destination, name the path and who can apply the proposal from the PR[.]$' \
  "planner names the authorized owner" "$ROOT"
check agents/sdd-planner.md '^  Name a proposal file in the mission folder for EXEC to write the exact text and point the Check there[.]$' \
  "planner points the Check to an EXEC deliverable" "$ROOT"
check agents/sdd-planner.md '^  DOCS takes the proposal into `45-docs[.]md` for publication in the PR[.]$' \
  "planner sends the proposal through DOCS to publication" "$ROOT"
check agents/sdd-planner.md '^  An authorized install from a writable kit source uses that source and the documented install command[.]$' \
  "planner names the authorized source and installation command" "$ROOT"
check agents/sdd-planner.md '^  For another protected destination, confirm an authorized route in the grill before assigning the increment[.]$' \
  "planner raises other permission questions in the grill" "$ROOT"
check agents/sdd-docs.md '^When the plan names a protected `[.]claude/` destination, review the proposal file written by EXEC[.]$' \
  "DOCS takes up the proposal named in the plan" "$ROOT"
check plano.md '\*\*Check:\*\*'               "per-increment 'Check' field"
check plano.md '\*\*Sensor durável:\*\*'      "per-increment 'Sensor durável' field"
check plano.md '^## Riscos e não-feitos'      "section 'Riscos e não-feitos'"
check plano.md '^\| Risco \| Probabilidade \| Mitigação \| Vínculo \|$' "risk table carries the exact link column"
check plano.md 'adiado → 20270101-proxima-missao' "deferred risks name a destination mission"
check plano.md 'Sem riscos\.' "a plan can explicitly declare no risks"
check plano.md 'O comando e o esperado ficam no Check' "the checkpoint owns the executable proof"
check risk-links.pt-BR.txt '^## Riscos e não-feitos$' "the validator reads the plan's risk heading"
check risk-links.pt-BR.txt '^\| Risco \| Probabilidade \| Mitigação \| Vínculo \|$' "the validator reads the plan's link column"
check risk-links.pt-BR.txt '^Sem riscos\.$' "the validator reads the explicit no-risks declaration"
check plano.md '^## Verificação end-to-end'   "section 'Verificação end-to-end'"

echo "== templates/checkpoint.md =="
check checkpoint.md '^> .*forma que o log da suíte responde.*o=\$\(bash tests/check-x\.sh 2>&1\)' \
  'the merged-output Check form is the one the suite log answers'
check checkpoint.md '^\| ID \| Incremento \| Check \(comando → esperado\) \| Status \| Commit \|' \
  "exact table header (the runner parses by column position)"
check checkpoint.md 'pending'                 "status token 'pending'"
check checkpoint.md '`done`'                  "status token 'done'"
check checkpoint.md '`blocked`'               "status token 'blocked'"
# The section MOVED in 20260904-a-dieta-de-contexto and this assertion moved with it, to the
# templates/checkpoint-notas.md block below. What stays here is the pointer, and it is asserted for
# a reason that is not tidiness: the split is what makes writing a note cost zero reads, and a
# checkpoint template that silently stopped naming the sibling would send the next planner back to
# one file — the whole 67 KB, re-read on every session that updates the table.
check checkpoint.md 'checkpoint-notas\.md'    "pointer to the sibling notes file"
# The sensor is cited in the form a TARGET repo can run (issue 212). `tests/check-checkpoint.sh`
# lives only in the kit, so a template that names it bare, and says it reads "this repo's"
# checkpoints, sends every adopting repo to a path it does not have: 13 checkpoints of sales_quote
# carried that text, and that repo has no such file.
check checkpoint.md 'tests/check-checkpoint\.sh --check' \
  "the checkpoint sensor cited in its --check form, the one a target repo can run"
check checkpoint.md '^> .*✓.*grep -c.*só zeros.*dispensa a âncora' \
  "the anchor rule names the pass mark of a test runner and the count that expects only zeros"
refute checkpoint.md 'checkpoints deste repo' \
  "the claim that the sensor reads only this repo's checkpoints"
# The Commit cell is 7–64 hex digits and nothing else (gate_EXEC), so the act that happens OUTSIDE
# git still needs a commit to point at — the record of it (issue 180). Measured before the rule:
# the I5 of lighthouse_project's 20260922-email-mvp-diretores wrote `KB (sem commit de código)` in
# the cell, and its `sdd status` points at EXEC for good. The step after the merge or inside an
# external window has no row at all (issue 218): 20260918-a-excecao-do-chapeu-e-o-genero-diferido
# kept its yokoten `pending` forever. Both assertions pin the rule in full, with the routing — a
# template that kept the bold title and lost where the step goes would teach half of it.
check checkpoint.md '\*\*Ato fora do git deixa um commit de registro\.\*\*' \
  "an act outside git commits a record"
check checkpoint.md 'O passo vai para `## Pendências para o humano` do `00-missao\.md`' \
  "a step after the merge or in an external window leaves the table"
# The qualifier is IN the regex, and it is the whole assertion. `20260901-o-revisor-so-acha` widened
# this section from `(QA)` to `(QA e REVIEW)` — the R<n> increments the review round now writes live
# beside the QA's F<n> — and a regex that stopped at `de fix` served the heading it replaced exactly
# as well as the one it names, while the description beside it swore to pin the new one. Measured in the
# QA phase of that same mission: reverting the template's heading to `(QA)` left this sensor at rc 0,
# printing `template contract intact` over a template that had lost the contract. Same reasoning and
# same shape as `## O que virou incremento` below — a heading that REPLACED another is asserted by
# its new name in full, or the sensor certifies the old one.
check checkpoint.md '^## Incrementos de fix \(QA e REVIEW\)' \
  "section 'Incrementos de fix (QA e REVIEW)'"

echo "== templates/checkpoint-notas.md =="
# The heading the runner's old-world awk still matches, now in the file that owns it. The
# `intervention:` marker is contract (English, lower-case, opening the line) and is asserted as
# such: `sdd autonomy` counts `^[[:space:]]*-[[:space:]]*intervention:` in BOTH files, and a
# template that stopped shipping the form would leave the narrative to memory.
check checkpoint-notas.md '^## Notas de execução'  "section 'Notas de execução'"
check checkpoint-notas.md 'intervention:'          "the intervention: marker, contract and lower-case"
check checkpoint-notas.md 'Append-only'            "the append-only rule, which is the whole point of the split"

echo "== templates/handoff.md =="
for k in missao fase status sessao data gate; do
  check handoff.md "^${k}:" "frontmatter key '${k}'"
done
check handoff.md '^## TL;DR'                  "section 'TL;DR'"
check handoff.md '^## Estado do repo'         "section 'Estado do repo'"
check handoff.md '^## O que foi feito'        "section 'O que foi feito'"
check handoff.md '^## Artefatos'              "section 'Artefatos'"
check handoff.md '^## Boot da próxima fase'   "section 'Boot da próxima fase'"
check handoff.md '^## Pendências / Decisions for a Human' "open-questions section"
check handoff.md '^## Riscos e não-feitos'    "section 'Riscos e não-feitos'"
check handoff.md '^## Achados fora de escopo' "section 'Achados fora de escopo'"
# Item 3 of 20261121-l3-gates-do-fim-da-linha: the gate: field cited outputs the evidence folder of
# the phase did not keep, so nobody could open or rerun them. A measure is cited with its whole
# command and the sha it ran on, or by the path that holds the output.
check handoff.md '^gate: <.*o comando inteiro e o sha em que rodou' \
  "the gate field cites a measure with its command and the sha it ran on, or the path that holds the output"
# The handoff is the ONLY carrier a kit finding has when the mission's repo is not the kit — the
# session is forbidden to write into the kit's own TODO.md, so a template that lost this line would
# leave the instruction pointing at a slot that does not exist.
#
# Anchored INSIDE the blockquote (`^> - kit: `) and never on a bare `^- kit: `, and the difference
# is a bug this repo already paid for one commit earlier: `cd49351` moved the `- intervention:`
# example of checkpoint.md into its quote because a bullet that opens the line gets counted verbatim
# by whatever comes to tally it, so every instantiated artifact was born owing a phantom. Nothing
# greps handoffs for `kit:` today; the triage is the stated plan, and an anchor on the bare form
# would pin the countable shape in place for it to find. The quote marker is what separates the
# EXAMPLE from a real finding written below it.
check handoff.md '^> - kit: ' "kit-finding slot in 'Achados fora de escopo'"

echo "== templates/pr-body.md =="
check pr-body.md '^> Depois do merge: `sdd close <missão>`\.$' "names sdd close as the step after the merge"
check pr-body.md '^## O que mudou'            "section 'O que mudou'"
check pr-body.md '^## Como verificar'         "section 'Como verificar'"
check pr-body.md '^## Evidências'             "section 'Evidências'"
check pr-body.md '^### Escopo da REVIEW$' "PR body discloses the review scope"
check pr-body.md '^SHA revisado — .*reviewed_head:.*SHA revisado indisponível' "the reviewed SHA has an unavailable case"
check pr-body.md '^Prosa da DOCS posterior à REVIEW — .*Nenhuma prosa posterior.*Escopo da prosa indisponível' "the prose scope distinguishes later changes, absence and unavailable evidence"
check pr-body.md 'reviewed_head: pertence ao histórico do HEAD publicado\. Compare as duas árvores' "the publisher must verify the reviewed SHA and compare the trees"
check pr-body.md 'Use Nenhuma prosa posterior só com uma comparação verificável' "a verified diff is required to report no later prose"
check pr-body.md 'Quando faltar o SHA ou falhar a comparação, informe a evidência indisponível' "a failed comparison is reported as unavailable evidence"
check sdd-publisher.md '^ *- \*\*review scope\*\* — fill `Escopo da REVIEW`' "the publisher carries the review scope" "$ROOT/agents"
check sdd-worker.md '^Fill `Escopo da REVIEW` in the PR body' "the campaign publisher carries the review scope" "$ROOT/commands"
check pr-body.md '^## Plano'                  "section 'Plano'"
check pr-body.md '^## Pendências \(Decisions for a Human\)' "open-questions section"
check pr-body.md '^## Achados fora de escopo' "section 'Achados fora de escopo'"
check pr-body.md '^## Riscos e não-feitos'    "section 'Riscos e não-feitos'"
# Item J of TODO.md: the line said "(rodam no CI a partir deste PR)" as a fixed sentence, and a
# target without a CI workflow got a PR body promising what never runs. The line is now a fill-in
# of two alternatives, CI or the local suite by TEST_CMD; the publisher picks by the disk
# (agents/sdd-publisher.md, probed in check-hat.sh). The regex demands both alternatives on the
# one line, so the old fixed promise cannot satisfy it. And the local fill-in says where the suite
# ran, never that the repository has no CI (CodeRabbit on PR #391): no workflow in
# .github/workflows/ does not prove there is none, since CI can live elsewhere.
check pr-body.md '^\*\*Sensores novos\*\* \(<rodam no CI a partir deste PR \| rodam na suíte local, pelo `<TEST_CMD>`>\):$' "the new-sensors line promises CI only as one of two fill-ins, and never claims there is no CI"
# Items 8, 9 and 12 of 20261121-l3-gates-do-fim-da-linha: the body has a place for every `- kit:` line
# of the handoffs (gate_PR counts them), for a question of the plan a later handoff answered (ticked,
# with the answer), and for the `sdd preflight` line of a TEST_CMD that cites a runner variable. Three
# literals on three different lines, and check() reads one regex: so this one is written by hand.
# The third is the sentence of the "Como verificar" comment, never the bare command: another section
# that cites `sdd preflight` would leave that rule with no probe (finding #5 of r1 of L3).
CHECKS_RUN=$((CHECKS_RUN + 1))
if grep -qF -- '- kit: <o item completo do handoff>' "$T/pr-body.md" \
   && grep -qF -- '  <continuações do mesmo achado, se houver>' "$T/pr-body.md" \
   && grep -qF -- '- [x] <pendência do plano já respondida> — <a resposta em uma linha>' "$T/pr-body.md" \
   && grep -qF 'a linha do gate é `sdd preflight`' "$T/pr-body.md"; then
  pass "pr-body.md: the body has a place for the kit lines, the answered question and the preflight line"
else
  printf '  FAIL pr-body.md: missing the place for the kit lines, the answered question or the preflight line\n' >&2
  fails=$((fails + 1))
fi

# == templates/review.md ==
#
# The review round report was the ONE artifact with a gate and no template. gate_REVIEW reads it
# with a literal `^###[[:space:]]+Overall Grade` (bin/sdd) and answers NO-TABLE when the heading
# is written at any other level — which two independent review sessions did, both writing `##`,
# because there was nothing to copy from. A template is what stops a third from deriving it again.
#
# These assertions are DERIVED from the gate rather than restated beside it: the heading regex and
# the column names are what the awk in gate_REVIEW actually reads. Note the `###` in the check
# below is the whole point — a `##` here would ship the exact defect the template exists to stop.
# REVIEW_ASSERTIONS counts GREPS PERFORMED, never passes, and `fails` alone decides the verdict —
# one mechanism per question. A first draft counted only the assertions that held, which duplicated
# the `fails` accounting: an adversarial pass neutered the duplicate and the sensor went on
# printing an `ok rule:` line about a template that had just failed fourteen checks. The second
# draft counted CALL SITES, in the wrapper, and failed open on a zero-byte template (see check()).
# It is a delta over CHECKS_RUN so that the number belongs to this block and not to the file.
# The TODO.md seed ships one variant per OUTPUT_LANG (templates/todo.<lang>.md, English as
# templates/todo.md). The prose differs by language and must; the skeleton must not, because the
# shape sensor and the agents read every variant the same way. So each variant carries the two
# markers and the English tokens RESOLVED by and RECURRED (rule 6 of tests/check-todo.sh), has the
# same structural lines in the same order as the English one, and passes the shape sensor itself —
# the seed is the first file a target owns, and a seed that fails its own sensor would teach the
# wrong shape on day one. RECURRED is matched as `RECURRED <n>: `, the opening of the grammar its
# paragraph gives: the bare word also sits in the sentences around that paragraph, and it kept the
# check green with the paragraph deleted.
todo_shape() { # the lines a parser or the eye navigates by, one token each; prose is free
  sed -nE -e 's/^(#+) .*/\1/p' \
          -e '/^<!-- sdd:[a-z]+ -->$/p' \
          -e 's/^> (```).*/fence/p' \
          -e 's/^> - \[ \] \*\*<.*/open-example/p' \
          -e 's/^> - \*\*<.*/decided-example/p' "$1"
}
echo "== templates/todo*.md =="
for v in "$T"/todo.md "$T"/todo.*.md; do
  [ -e "$v" ] || continue
  vn="$(basename "$v")"
  check "$vn" '^<!-- sdd:open -->$'    "the open-section marker, alone on its line"
  check "$vn" '^<!-- sdd:decided -->$' "the decided-section marker, alone on its line"
  check "$vn" 'RESOLVED by'           "the kit token for a finding fixed by a commit"
  check "$vn" 'RECURRED <n>: '        "the kit token for a finding seen again, in the grammar of its paragraph"
  lifecycle="$(awk '/^> \*\*(Lifecycle|Ciclo de vida)\.\*\*/ { p=1 } p && /^>$/ { exit } p { printf "%s ", $0 }' "$v")"
  CHECKS_RUN=$((CHECKS_RUN + 1))
  if grep -qE 'git merge-base --is-ancestor <hash> <DEFAULT_BRANCH>.*git merge-base --is-ancestor <hash> <(PR head|head do PR)>.*gh pr view <PR> --json state,headRefOid.*MERGED.*gh pr list --search <hash> --state merged' <<< "$lifecycle"; then
    pass "$vn: the lifecycle names both proofs of a resolution"
  else
    printf '  FAIL %s: the lifecycle names both proofs of a resolution\n' "$vn" >&2
    fails=$((fails + 1))
  fi
  CHECKS_RUN=$((CHECKS_RUN + 1))
  if [ "$(todo_shape "$v")" = "$(todo_shape "$T/todo.md")" ] && [ -n "$(todo_shape "$v")" ]; then
    pass "$vn: the same skeleton as todo.md, line for line"
  else
    printf '  FAIL %s: its skeleton differs from todo.md —\n%s\n' "$vn" \
      "$(diff <(todo_shape "$T/todo.md") <(todo_shape "$v"))" >&2
    fails=$((fails + 1))
  fi
  CHECKS_RUN=$((CHECKS_RUN + 1))
  if bash "$ROOT/tests/check-todo.sh" --check "$v" --allow-empty >/dev/null 2>&1; then
    pass "$vn: passes the shape sensor with zero findings"
  else
    printf '  FAIL %s: fails tests/check-todo.sh --check --allow-empty\n' "$vn" >&2
    fails=$((fails + 1))
  fi
done
check todo.pt-BR.md '^## ' "the pt-BR variant this repo's OUTPUT_LANG seeds from"
check todo.md '120 characters.*RECURRED.*indented line carrying only the anchor' \
  "the width cap exempts the line that carries only the anchor"
check todo.pt-BR.md '120 caracteres.*RECURRED.*linha recuada só com a âncora' \
  "the width cap exempts the line that carries only the anchor"
check todo.md       'A number that changes goes in the body, never in the title' "a number that changes goes in the body, never in the title"
check todo.pt-BR.md 'vai no corpo, nunca no t'                                    "a number that changes goes in the body, never in the title"
check todo.md       'A bare `PR #N` is a merged pull request of this repository'  "a bare PR number is said to be a merged pull request of this repository"
check todo.pt-BR.md 'Um `PR #N` solto é um pull request já mergeado deste reposit' "a bare PR number is said to be a merged pull request of this repository"

echo "== the worker templates =="
worker_tpl campaign.md "campaign.md carries the lots table and the harness and model keys" \
  "${CAMPAIGN_TPL[@]}"
worker_tpl delegation.md "delegation.md carries level, lots, expires, both ceilings and an empty signed" \
  "${DELEGATION_TPL[@]}"
worker_tpl missao.md "missao.md offers the optional campaign and lot keys" \
  'fm:^campaign: ' 'fm:^lot: '

REVIEW_MARK="$CHECKS_RUN"
REVIEW_ASSERTIONS=0
REVIEW_FAILS_BEFORE="$fails"
check agents/sdd-reviewer.md '^For each mitigation linked to an increment, compare the property promised' \
  "review tests mitigation coverage, not only the risk link" "$ROOT"
check agents/sdd-reviewer.md '^finding and reflect it in the grade\.' \
  "review grades a mitigation whose Check does not prove it" "$ROOT"
check agents/sdd-reviewer.md '^Before grading every round, including DELTA, inspect the Check cells' \
  "the reviewer inspects the cells before grading full and delta rounds" "$ROOT"
check agents/sdd-reviewer.md 'tests/check-checkpoint[.]sh --green ' \
  "the reviewer replays completed checks" "$ROOT"
check agents/sdd-reviewer.md '^Record the command, result and `reviewed_head:`' \
  "the reviewer records the replay evidence on the reviewed head" "$ROOT"

review_check() { # review_check <regex> <description> — check(), counted for the floor below
  check review.md "$1" "$2"
}

echo "== templates/review.md =="
for k in missao fase rodada status sessao data gate; do
  review_check "^${k}:" "frontmatter key '${k}'"
done
check agents/sdd-reviewer.md '^Compare the open findings by root cause and reviewed scope' \
  "the reviewer compares the findings in their actual scopes" "$ROOT"
review_check '^Compare os achados em aberto pela causa e pelo escopo' \
  "the round records findings and scope alongside grades"
review_check '^### Overall Grade' "the '### Overall Grade' heading gate_REVIEW greps, at level 3"
review_check '^\| Criterion \| Grade \| Rationale \|' "the exact table header the gate parses"
review_check '^\| \*\*Overall\*\* \|'  "the '**Overall**' row"
# The seven required names are checked in the template as well as in the readers.
# English on purpose, in a pt-BR template: the names belong to the codereview skill, not to us.
for c in 'Code Quality (Zen)' 'Type Safety' 'Error Handling' 'Security' 'Performance' \
         'Test Coverage' 'Documentation'; do
  review_check "^\| ${c//(/\\(}" "the '${c}' criterion row"
done
review_check '^## TL;DR'               "section 'TL;DR'"
review_check '^## Pendências / Decisions for a Human' "section 'Pendências / Decisions for a Human'"
review_check '^## Achados da rodada'   "section 'Achados da rodada'"
review_check 'check-checkpoint[.]sh --green' "the round records the replay of completed Checks"
review_check '^## O que foi refutado'  "section 'O que foi refutado'"
review_check '^## Achados fora de escopo' "section 'Achados fora de escopo'"
# Item 3 of the same mission, the same rule on the other half of the seal (see handoff.md above).
review_check '^gate: <.*o comando inteiro e o sha em que rodou' \
  "the gate field cites a measure with its command and the sha it ran on, or the path that holds the output"
# Item 6 of 20261121-l3-gates-do-fim-da-linha: gate_REVIEW stops the line on `status: blocked`, so
# the template says what the word means — 53 of the 55 rounds on disk already wrote `done` for a
# round with findings, and the two that wrote `blocked` had to carry on.
review_check '^status: <done \| blocked — blocked só para a rodada que não pôde ser feita ou que espera decisão humana; rodada com achados é done, com a nota real>' \
  "status blocked is the round that could not be done, never the round with findings"
# Since `20260901-o-revisor-so-acha` the round does not fix: every finding that must be fixed is
# written into the checkpoint as an `R<n>` increment and the EXEC phase closes it. The section is
# what the reviewer copies the row shape from, and a round that lost it has nowhere to record the
# increments it wrote — the ball never goes back to EXEC and the finding dies in the prose.
# The qualifier is IN the regex, for the reason its sibling in checkpoint.md spells out at length:
# a regex that stops at `de conserto` serves a heading the description does not name, while the
# description swears to pin `(R<n>)`. Measured in the r1 of this same mission (finding #5): with the
# qualifier removed from the template this file printed `ok   review.md: section 'Incrementos de
# conserto (R<n>)'` and exited 0 — the sensor asserting it measured what it did not. The qualifier
# is not decoration in the heading either: it is where the reviewer reads the row ID from.
review_check '^## Incrementos de conserto \(R<n>\)' "section 'Incrementos de conserto (R<n>)'"
# And the section it replaced, asserted by its NEW name. `## O que foi corrigido` is what a round
# that fixed in place wrote; keeping the old heading beside the new one would let a template ship
# both and a session pick either, which is how a contract stops being one. That heading is refuted
# below, by the TL;DR rule and not by an anchored rule of its own: `-i` makes `o que foi corrigido`
# match inside `## O que foi corrigido`, so a `^## [Oo] que foi corrigido` rule could not be broken
# by any world the TL;DR rule does not already refuse. Measured, then not written — this repo asks
# for the probe before the deletion, and here the probe says the second rule would be decoration.
review_check '^## O que virou incremento' "section 'O que virou incremento'"
# The other half of the same contract, and the half the sections above cannot see. Both headings
# can be present and correct while the PROSE between them still sends the round back to fixing:
# the TL;DR asking what it corrected, and the findings table promising the fixed one reappears
# "com hash" in a section that opens with "Esta rodada não conserta." and has no hash column. That
# is what shipped in I2 and what the QA phase caught reading the template as a reviewer would.
# Anchored on the words the prose used, not on a whole sentence: a rewrite that keeps the
# instruction keeps the words, and a rewrite that drops the instruction has no reason to keep them.
refute review.md "$FORBIDDEN_TLDR" \
  "the TL;DR field 'o que foi corrigido' — a round that does not fix has no correction to summarise"
refute review.md "$FORBIDDEN_POINTER" \
  "the pointer sending a finding that 'virou correção' to a next section with a hash column"

# The floor is what turns "no assertion failed" into "the assertions ran". Deleting the loops above
# would otherwise leave this file green while measuring nothing about the file it names — the
# vacuity every sensor in this suite carries a floor against.
REVIEW_ASSERTIONS=$((CHECKS_RUN - REVIEW_MARK))
# 23 → 24 in `20260901-o-revisor-so-acha`, with the `## Incrementos de conserto` section, then
# 24 → 26 in the F1 of the same mission, with the two `refute` rules above, then 26 → 27 in the I2
# of `20261121-l3-gates-do-fim-da-linha`, with the `status:` rule, then 27 → 28 in the I8 of the
# same mission, with the `gate:` rule, then 28 → 32 in L5c I2, with the Check replay contract,
# 32 → 34 in L5c R2 for mitigation coverage, and 34 → 36 in L6e I1 for findings and scope.
# A floor left behind
# still PASSES while describing a smaller surface than the one it reads, which is the same
# fail-open as a floor of zero — recounted in the commit that adds the rule, never later.
REVIEW_FLOOR=36
if [ "$REVIEW_ASSERTIONS" -lt "$REVIEW_FLOOR" ]; then
  printf '  FAIL review.md: only %d assertion(s) ran, expected at least %d — a clean report over\n' \
    "$REVIEW_ASSERTIONS" "$REVIEW_FLOOR" >&2
  printf '       a rule that never ran is what this floor exists to refuse\n' >&2
  fails=$((fails + 1))
elif [ "$fails" -ne "$REVIEW_FAILS_BEFORE" ]; then
  # An assertion above failed and check() has already said which. No ok line: a sensor whose two
  # verdicts share a stream cannot be read by a grep, and this one IS read by a grep.
  :
else
  printf '  ok    rule: the review template carries the heading and table gate_REVIEW parses, and none of the prose the round no longer honours (%d assertion(s))\n' \
    "$REVIEW_ASSERTIONS"
fi

review_floor_probe() (
  local box child rc=0
  box="$(mktemp -d "${TMPDIR:-/tmp}/sdd-review-floor-XXXXXX")" || return 1
  trap 'rm -rf -- "$box"' EXIT
  mkdir "$box/tests" &&
    ln -s "$ROOT/agents" "$ROOT/commands" "$ROOT/templates" "$box/" &&
    ln -s "$ROOT/tests/isolate-git.sh" "$ROOT/tests/check-todo.sh" "$box/tests/" || return 1
  child="$box/tests/check-templates.sh"
  cp "$SELF_PATH" "$child" || return 1
  ulimit -v 524288 || return 1
  export SDD_TPL_SELFTEST_CHILD=1
  timeout -k 2 30 bash "$child" > "$box/control" 2>&1 &&
    grep -qE '^  ok    rule: the review template .* \(36 assertion\(s\)\)$' "$box/control" || { cat "$box/control" >&2; return 1; }
  sed -e '/^check agents\/sdd-reviewer\.md .*For each mitigation linked/,+1d' \
      -e '/^check agents\/sdd-reviewer\.md .*finding and reflect it in the grade/,+1d' \
      "$SELF_PATH" > "$child" || return 1
  timeout -k 2 30 bash "$child" > "$box/reduced" 2>&1 || rc=$?
  if [ "$rc" -ne 1 ] || ! grep -qF 'FAIL review.md: only 34 assertion(s) ran, expected at least 36' "$box/reduced"; then
    tail -10 "$box/reduced" >&2
    return 1
  fi
)

if [ "$SELFTEST_SKIPPED" -eq 0 ]; then
  if review_floor_probe; then
    pass 'review template floor notices missing assertions'
  else
    printf '  FAIL review template floor notices missing assertions\n' >&2
    fails=$((fails + 1))
  fi
fi

# REVIEW routing is carried by separate entry points. Exercise each old instruction
# while the other copies continue to describe the current contract.
review_routing_probe() {
  python3 -I - "$ROOT" <<'PY'
from pathlib import Path
import sys
import tempfile

root = Path(sys.argv[1])
source = "agents/sdd-reviewer.md"
mirror = ".claude/agents/sdd-reviewer.md"
cases = (
    (
        "destinations", source,
        "### Where each finding goes\n", "### The shape of the row\n",
        (
            "| Dispensable LOW that preserves the criterion grade |",
            "record the location, criterion and why the grade and disposition hold",
            "| Required cheap MEDIUM/LOW fixes |",
            "functional acceptance criterion requires a fix even when its grade is A",
            "`Deferred (form)`",
        ),
        "| MEDIUM/LOW, cheap |",
    ),
    (
        "final rules", source,
        "## Rules that are not negotiable\n", None,
        (
            "A dispensable LOW that preserves the criterion grade stays in the round report",
            "Group required cheap MEDIUM/LOW fixes",
        ),
        "the cheap MEDIUM/LOW become one batch",
    ),
    (
        "REVIEW chapter", "docs/pipeline.md",
        "### REVIEW — Grade A where a sensor exists, B tolerated on prose\n", "### DOCS — drift checklist\n",
        (
            "A dispensable LOW that preserves the criterion grade stays in the round report",
            "required cheap MEDIUM/LOW fixes",
            "criterion and the reason",
        ),
        "one batch row for the cheap MEDIUM/LOW",
    ),
    (
        "review template", "templates/review.md",
        "## Incrementos de conserto (R<n>)\n", "## O que virou incremento\n",
        (
            "consertos MEDIUM/LOW baratos requeridos",
            "LOW dispensável que preserva a nota",
            "`Deferred (form)`",
        ),
        "MEDIUM/LOW baratos → **um**",
    ),
    (
        "checkpoint template", "templates/checkpoint.md",
        "## Incrementos de fix (QA e REVIEW)\n", None,
        (
            "consertos MEDIUM/LOW baratos requeridos",
            "LOW dispensável que preserva a nota",
        ),
        "os MEDIUM/LOW baratos entram",
    ),
    (
        "review glossary", "CONTEXT.md",
        "| **Laço REVIEW⇄EXEC** |", "\n",
        (
            "MEDIUM/LOW baratos requeridos num lote",
            "LOW dispensável que preserva a nota fica no relatório",
        ),
        "MEDIUM/LOW baratos num lote por rodada",
    ),
    (
        "review prompt", "bin/sdd",
        "Drive the FINDING loop inside this session", "\nEOF\n",
        (
            "Documentation LOW of form stays in the round report",
            "A prose-only finding that lowers Documentation goes to TODO_FILE",
        ),
        "a finding that is prose alone goes to the TODO_FILE",
    ),
)

def section(text, heading, following):
    begin = text.index(heading) + len(heading)
    end = len(text) if following is None else text.index(following, begin)
    return begin, end

def failures(tree):
    problems = []
    for label, name, heading, following, required, obsolete in cases:
        text = (tree / name).read_text()
        try:
            begin, end = section(text, heading, following)
        except ValueError:
            problems.append(f"{name} [{label}]: missing section")
            continue
        body = " ".join(text[begin:end].split())
        if obsolete in body:
            problems.append(f"{name} [{label}]: unconditional routing survives")
        missing = [phrase for phrase in required if phrase not in body]
        if missing:
            problems.append(f"{name} [{label}]: missing {'; '.join(missing)}")
    if (tree / source).read_bytes() != (tree / mirror).read_bytes():
        problems.append(f"{mirror}: installed reviewer differs from its source")
    return problems

control = failures(root)
if control:
    sys.exit("\n".join(control))

paths = {case[1] for case in cases} | {mirror}
contents = {name: (root / name).read_bytes() for name in paths}
with tempfile.TemporaryDirectory(prefix="sdd-review-routing-") as directory:
    parent = Path(directory)
    for index, case in enumerate((*cases, None)):
        tree = parent / str(index)
        for name, data in contents.items():
            path = tree / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        if case is None:
            with (tree / mirror).open("a") as copy:
                copy.write("\n")
            expected = f"{mirror}: installed reviewer differs from its source"
        else:
            label, name, heading, following, _, obsolete = case
            path = tree / name
            text = path.read_text()
            _, end = section(text, heading, following)
            separator = " " if following == "\n" else "\n"
            changed = text[:end] + separator + obsolete + separator + text[end:]
            path.write_text(changed)
            if name == source:
                (tree / mirror).write_text(changed)
            expected = f"{name} [{label}]: unconditional routing survives"
        actual = failures(tree)
        if actual != [expected]:
            sys.exit(f"negative control for {expected}: got {actual}")
PY
}

if [ "$SELFTEST_SKIPPED" -eq 0 ]; then
  if review_routing_probe; then
    pass 'review routing rejects unconditional LOW batching'
  else
    printf '  FAIL review routing contract or negative control\n' >&2
    fails=$((fails + 1))
  fi
fi

echo
# The last composition this file can assert about itself: probes that never ran are probes that
# prove nothing, and deleting the `selftest` call is one line. Deleting THIS as well is a second
# edit — stated as two edits and not as "unreachable in one", because r2 measured that stronger
# sentence to be false where a sensor header claimed it.
#
# THREE states, not two, since the r2 finding: ran, skipped-and-said-so, and neither. Folding the
# middle one back into the first is what the environment used to buy for free.
if [ "$SELFTEST_SKIPPED" -eq 1 ]; then
  printf '  SELF-TEST SKIPPED  SDD_TPL_SELFTEST_CHILD is set, so the probes over this file own\n' >&2
  printf '                     assertion primitives did NOT run. This run says nothing about\n' >&2
  printf '                     whether the rules above are able to fail at all.\n' >&2
elif [ "$SELFTEST_RAN" -ne 1 ]; then
  broken "the selftest never ran — every ok line above is a claim about an assertion primitive nothing checked"
fi
if [ "$fails" -eq 0 ]; then
  # The word `intact` is earned by the probes, so the run that skipped them does not get to print
  # it. Same rc, because the end-to-end control above reads the rc and nothing else.
  if [ "$SELFTEST_SKIPPED" -eq 1 ]; then
    echo "template rules checked, self-test NOT run — this run proved nothing about itself"
    exit 0
  fi
  echo "template contract intact"
  exit 0
fi
echo "$fails check(s) failed" >&2
exit 1
