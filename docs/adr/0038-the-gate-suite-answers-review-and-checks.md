# ADR 0038 — The green suite of a gate answers REVIEW, and records do not reopen QA

- **Status**: accepted (—, 2026-12-24)
- **Spec**: docs/handoffs/20261224-l9a-menos-voltas-e-menos-espera/00-missao.md
- **Amends**: 0029, the paragraph that lets the producer of a full suite attest it to the
  reviewer ("During a review invocation, …"). The proof block and its verification leave; the
  session is told what the runner measured, and every gate still runs the suite itself. Also amends
  decision 1 of `docs/handoffs/20261215-l6d-qa-pos-review/00-missao.md` (`adr: none`): a short list
  of record files no longer reopens QA.

## Context

One fix lap of the kit was measured in `20261221-l8a-os-reincidentes`: 1 h 31 min, seven full
suites and four waves of Checks (EXEC 43 min, its gate 7.5 min, QA 11 min, its gate 8 min, REVIEW
21 min). Three repetitions in that lap prove nothing new, because they run on the commit a gate has
just measured, with nothing uncommitted.

- **The REVIEW suite.** ADR 0029 lets the producer of a green suite attest it to the reviewer, who
  verifies checkout, tree, commit, command and effective context. The mechanism holds about 160
  lines of `bin/sdd` and one test loop of nine worlds. In 38 gate suites from L7b to L8a it
  recorded no proof under Codex, and the L8a REVIEW ran the suite five extra times. Outside the kit
  the verb offers no proof at all (#614). A Claude Code command during the suite erases it, because the
  context snapshot includes the mtime of every `PATH` directory, and the harness touches one of
  them at every call (open finding, recurred once).
- **The Checks.** 20 of the 24 Checks of the L8a checkpoint start by running a whole sensor
  (`check-worker.sh` 456 s alone, `check-gates.sh` 229 s). QA and REVIEW run them again on the
  commit where the gate's suite has just run the same sensors.
- **QA reopened by records.** `qa_review_ahead_of` compares the whole tree outside the mission
  folder (decision 1 of L6d). In L8a a finding written to `TODO.md` and the DOCS texts reopened QA
  twice, 684 s and 1 629 s, with no new code to test.

PR #645 already tells EXEC and QA, in the boot prompt, that `TEST_CMD` ran green on the commit the
session opens on, with the log path. It is a statement, never a gate.

## Decision

1. **REVIEW reads the same note.** `green_suite_note` answers REVIEW as it answers EXEC and QA:
   the commit, the log, and the two commands that tell the session whether the statement still
   holds. `sdd-worker review-suite` keeps running the suite and prints the same note, in any
   repository whose log directory is ignored.
2. **The proof mechanism of ADR 0029 is deleted**, with its subcommands, its capture in
   `run_check_cmd` and its test worlds. Validity is: green, the same commit, nothing uncommitted.
   The effective context is no longer compared.
3. **QA is not reopened by a positive list of records**: `$TODO_FILE`,
   `tests/health-baseline.txt`, `README.md`, `CONTEXT.md`, `KAIZEN_LOG.md` and the first level of
   `docs/*.md`. Every other path outside the mission folder still reopens it, a new path included.
4. **No gate changes.** `gate_EXEC`, `gate_QA`, `gate_REVIEW` and `review-ci` run `TEST_CMD`
   themselves, as before.

## Alternatives refused

- **Repair the proof block** (compare names and contents instead of directory mtimes, open the
  Codex sandbox from outside). It keeps the mechanism and its test worlds to say what one note says,
  and the reviewer's suite was never what the merge depends on.
- **Let the Checks read the suite log.** Built in this mission and removed before the merge. A
  reader that projects a Check cell onto a slice of the log needed eleven fixes in seven hours, and
  most of them uncovered another way for a Check to pass on evidence the live run would not give:
  sensor order, files a sensor writes, state an earlier step prepares, output mixed between steps.
  Checks run for real. A simpler design is an open finding in `TODO.md`.
- **Reuse in EXEC.** The executor measures before it commits, over a dirty tree.
- **Reuse across the round's commit.** In the kit the suite reads the mission folder (the
  checkpoint sensor reads every checkpoint, the language census every tracked document), so a
  suite on the code commit does not prove the published head.
- **Exclude every hat's write scope from the QA comparison**, or all of `docs/`. `docs/`
  subfolders are read by tests in four target repositories, and `CHANGELOG.md` is product in one.
- **A list of what reopens QA.** A path nobody listed would stop reopening it. The list says what
  is ignored, so a new path reopens by omission.

## Consequences

- The reviewer no longer has a second, independent suite run in the same invocation. The gate's
  run is the only one on that commit, and it is the one the merge already depended on.
- Ignored files are not looked at: a suite that depends on one can be quoted over a changed input.
  The same limit already holds for the note of PR #645.
- Neither is a change `git status` does not show: a file mode under `core.filemode false`, line
  endings under `core.autocrlf`. ADR 0029 compared those inputs, and the test worlds that measured
  it leave with the proof.
- A document that teaches a wrong command, or a `README.md` a product shows, is no longer walked by
  QA when it changes after the verdict. The suite still runs at every gate.
- QA and REVIEW still repeat the sensors their Checks name, on the commit the suite just measured.
