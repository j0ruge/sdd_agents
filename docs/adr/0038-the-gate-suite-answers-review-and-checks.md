# ADR 0038 — The green suite of a gate answers REVIEW and the Checks, and records do not reopen QA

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
3. **A green suite leaves a receipt.** When `TEST_CMD` ends green over a clean tree, the runner
   writes the commit in `<log>.head`. For the exact commands `tests/run-all.sh` and
   `bash tests/run-all.sh`, the receipt has the form `<head> tests/run-all.sh`. Other commands
   leave a commit-only receipt and their green suite note remains available. A red suite leaves
   no receipt.
4. **A Check in the merged-output form may read that log.** `tests/check-checkpoint.sh --green …
   --suite-log <log>` answers `x=$(bash tests/check-S.sh 2>&1)` with the part of the log that
   belongs to that sensor when the receipt names `HEAD` and the `tests/run-all.sh` producer,
   the tree is clean, the log ends in `suite green`, and the suite runs the sensor as a plain
   step whose header appears once and is
   followed, as the next header line of the log, by the unique header of the next step of the
   suite. The last step in the suite file ends at the final `suite green` line and must have no
   intervening header. A header-shaped line a sensor prints itself would otherwise cut the part short, and a Check that
   expects a zero would pass on what is left. The receipt, `HEAD` and the tree are read once,
   before any Check of that call runs. The reader validates the entire cell before preparing a
   projection. It accepts contiguous captures with complete slices, followed by literal `grep -c`
   counts of captured output and an optional `echo` of variables. Even a single capture requires
   a suite that records `sdd:suite-order-v1 serial` before the first step. The first capture must
   match the first declared and logged step. The audited kit dispatcher and its two sourced
   helpers allow one specific exception: the checkpoint sensor can follow the two read-only
   syntax checks. This exception requires the reviewed contents of all three files and both
   syntax headers exactly once in order before the sensor. Any additional captures must follow
   consecutive steps in capture order. For other producers, the reader accepts only literal
   setup declarations and plain sensor calls before a capture. An unrecognized command requires
   live execution even when it leaves no header. Earlier or concurrent commands can prepare
   inputs the Check would not see during live execution.
   The reader evaluates the counts before scheduling live Checks.
   Counting lines in a file requires live execution because the sensor
   can update the file before the count.
   Other cells and projections that differ from the expected value follow the same live execution
   path, sharing sensor runs when enabled.
   A red verdict always comes from a real run. The output names what the log answered,
   and in a mission-aware replay the evidence record of such a Check says `suite`, with the commit
   and the log, never `executed`. A later round does not reuse that record.
5. **QA is not reopened by a positive list of records**: `$TODO_FILE`,
   `tests/health-baseline.txt`, `README.md`, `CONTEXT.md`, `KAIZEN_LOG.md` and the first level of
   `docs/*.md`. Every other path outside the mission folder still reopens it, a new path included.
6. **No gate changes.** `gate_EXEC`, `gate_QA`, `gate_REVIEW` and `review-ci` run `TEST_CMD`
   themselves, as before.

## Alternatives refused

- **Repair the proof block** (compare names and contents instead of directory mtimes, open the
  Codex sandbox from outside). It keeps the mechanism and its test worlds to say what one note says,
  and the reviewer's suite was never what the merge depends on.
- **Reuse for every Check form.** The log holds each sensor's merged output. A Check that reads
  stdout alone, or drops stderr, could read a line the real run would not print.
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
- The session passes the log path. A forged path deceives only the session that forged it, since
  no gate reads the answer.
- A sensor answered from the log ran under the suite's environment, in the Codex sandbox when the
  runner uses Codex. That is why an answer that differs from the expected value is run again.
- A document that teaches a wrong command, or a `README.md` a product shows, is no longer walked by
  QA when it changes after the verdict. The suite still runs at every gate.
- Sensors the suite runs behind a guard or with arguments (`check-checkpoint.sh`, `check-todo.sh`,
  `check-lang.sh`, `check-pipefail.sh`, `check-mutation.sh`) always run for real.
- The gain depends on Checks being written in the merged-output form. The planner, reviewer and QA
  hats and the checkpoint template ask for it; nothing refuses the other forms.
