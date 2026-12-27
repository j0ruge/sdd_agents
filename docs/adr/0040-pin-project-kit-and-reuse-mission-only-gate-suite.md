# ADR 0040 — A project runs a pinned kit, and a gate reuses a green suite over mission records

- **Status**: accepted (—, 2026-12-27)
- **Spec**: docs/handoffs/20261227-l9b-kit-fixo-e-suite-reaproveitada/00-missao.md
- **Amends**: 0038, decision 4 ("every gate still runs `TEST_CMD` itself"), and the line of 0039
  that keeps it. Both stand outside the one case below.

## Context

- In `20261226-l9c-menos-codigo-e-menos-repeticao`, 9 of the 18 gate suites ran after commits that
  touched only the mission folder: about 4,065 s of a nine-hour run.
- In December the ledger holds 21 `kit-touched` stops, all in one target. In 20 of them the kit's
  commit had not moved: only its uncommitted tree had. Target runs execute the kit's main checkout.
- The kit already runs from a detached worktree when one is made by hand. Ten targets read their
  hats through symlinks to the main checkout, so the runner's copy alone does not pin them.

## Decision

1. **In a mission of the kit**, the EXEC, QA and REVIEW gates accept the last green `TEST_CMD` of the
   same `sdd run` process when the tree is clean, the measured commit is an ancestor of `HEAD`, and
   only that mission's folder differs. The proof keeps the commit it was measured on, and the
   output names it. Any doubt runs the suite. A red result is never reused.
2. The end-to-end command, the application probe, the publisher's `verified_head` and `review-ci`
   keep their own measurements. `review-ci` runs the whole suite on the head that is merged.
3. **In a target**, each real `sdd run`, `sdd retry` and `sdd close` executes a detached worktree of
   the kit at the commit the kit is on when the command starts. The copy is made once per clone and
   commit, and reused. Uncommitted kit changes stay out, and one line says so.
4. A copy that cannot be made or verified stops the command before a session. A kit that is not a Git
   checkout keeps running in place, with today's warning and an empty `kit_sha`.
5. Before each session that loads a hat through a symlink, its content must equal the copy's. A
   difference stops the run. The target's links are left as they are.
6. The kit guard watches the copy that runs. The judge's axis (ADR 0014) does not change.

## Alternatives refused

- **Reuse in targets too.** Their suites may read mission files the kit does not know about. The one
  target with recent logs takes about 32 s per suite.
- **A cache across runs.** It needs an invalidation of its own.
- **Ignore every document in the comparison.** Some documents are product.
- **Run from the main checkout when the copy fails.** It breaks the promise the copy makes.
- **Pin a whole mission.** The next command could not pick up a fix without new state.
- **Rewrite the target's links, or remove old copies automatically.** The first edits a project. The
  second needs to know every run that still uses a copy.

## Consequences

- A malformed checkpoint may surface only in the next full suite, at the latest in `review-ci`.
- Editing or updating a linked hat in the main checkout still stops a run of those ten targets.
- Each kit version used leaves a copy of about 20 MB until someone removes it by hand.
- `git status` does not show ignored files, a limit ADR 0038 already declares.
