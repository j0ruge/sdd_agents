# ADR 0039 — The Checks read what the green suite of the same commit printed

- **Status**: accepted (—, 2026-12-26)
- **Spec**: docs/handoffs/20261226-l9c-menos-codigo-e-menos-repeticao/00-missao.md
- **Amends**: 0038, the last consequence ("QA and REVIEW still repeat the sensors their Checks
  name"). Its refusal of a reader over the suite log stands, and so does its decision 4: every gate
  still runs `TEST_CMD` itself.

## Context

In r9 of `20261224-l9a-menos-voltas-e-menos-espera` the suite took 480 s and the ten Checks of the
same commit took another 446 s, most of it the same sensors again. The reader ADR 0038 refused cut
each sensor's part out of the aggregate log and needed eleven fixes in seven hours. The parallel path
of `tests/run-all.sh` already writes one log file per step, and `red_asks` already recognises the
sensor a Check cell starts with. A throwaway prototype of 110 lines over those two pieces applied
clean on `f9fd4a05`.

## Decision

1. In the kit only, `check-checkpoint.sh --green` answers a sensor from the file that step printed
   when the last full suite of this checkout was green, on this HEAD, with nothing uncommitted at its
   start and end, nor now. The Check's own expression is still evaluated over that output.
2. A normal full suite reserves a capture in a private directory per user and checkout under
   `/tmp`, then removes the other captures before it checks the tree or runs any steps. Even a
   serial suite can invalidate a capture whose owner is still checking the tree. When listing or
   removal fails, the suite leaves its reservation unpublished. The parallel green suite writes
   the `head` marker last. A suite running with `SDD_MUTANT` set to a nonempty value leaves the
   captures alone.
3. The replay needs a single capture in the directory, finished or not, and that one must carry a
   matching `head` marker and a readable sensor output. It runs the sensor when it cannot establish
   eligibility.
4. A step that timed out and passed on its one retry is not reused, because its file mixes the two
   attempts. The other steps of that suite are.

## Alternatives refused

- **Cut the aggregate log, or interpret more of the cell.** That is what ADR 0038 removed.
- **Keep the two attempts of a retried step apart.** It changes how logs are captured, to save one
  sensor run in a rare case.
- **Drop the whole proof when a step was retried.** One slow step would cost the full repetition.
- **Reuse across commits or checkouts, a service, or a new config key.** Beyond what was measured.

## Consequences

- A Check no longer gives a second, independent run of a sensor on that commit. The suite's run is
  the one the gates already depend on.
- What `git status` does not show stays unseen, as ADR 0038 already declares.
- The serial path (`SDD_TEST_JOBS=1`) publishes nothing, so its Checks run as before.
- Accepted limit: if the same user takes read and write off the directory after a suite validates it
  and before the reservation, and gives them back before that suite ends, neither the reservation nor
  the removal happens, and an older green capture of that commit can still answer.
- The output is disposable: it never decides a phase, and deleting it costs only time.
