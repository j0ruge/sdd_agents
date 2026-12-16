# ADR 0033 — Keep operator-owned work out of EXEC sessions

- **Status**: accepted (—, 2026-12-16)
- **Spec**: docs/handoffs/20261216-l6j-incremento-longo/00-missao.md

## Context

A mission can include a benchmark that takes longer than the
executor's command window. The operator has the time and access
to run it. The existing checkpoint already records work order,
status and the Git commit that carries evidence.

## Decision

The planner starts the title of an operator-owned increment with
`[operator]` and a space. The plan records the command, its expected
duration and the fast Check for the result. The table keeps its
existing columns and status tokens.

EXEC uses the first pending or in-progress row in table order. A
validated operator-owned row produces a stop with exit code 3
before a session opens. The message points the operator to the
increment in `01-plano.md`. The forced EXEC path and retry honor the
same ownership. The blocked-row and invalid-checkpoint diagnoses
retain their precedence. Forced EXEC stops with the ADR diagnostic
when ADR drift prevents the ownership check for a marked checkpoint.
An operator wait reports the handoff before the session budget and
when the previous session meets a run's phase limit. A dry run has
no session or ledger effects.

The operator runs the documented command and Check, commits a
`record-<ID>.md` with the observed result, and saves `done` with that
commit's SHA. The existing Git validation checks the SHA on resumption.
Review can repeat the fast Check against the saved evidence.

## Alternatives

- Keep ownership in a separate declaration keyed by ID. That adds
  another structure to reconcile with the table when work is reordered.
- Add a status for operator work. That couples responsibility to progress
  and expands the status enum at each consumer.
- Read or raise a harness timeout during dispatch. That would make the
  planner's ownership decision depend on the environment at execution.

## Consequences

The planner declares the boundary before execution, the operator can
resume with the usual sdd command, and the executor keeps its existing
tool restrictions. Checkpoint evidence and check results remain in
the mission's repository.
