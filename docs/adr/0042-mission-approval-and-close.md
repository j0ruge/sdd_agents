# ADR 0042 — One approval covers every declared ADR, and close reads the fetched base

- **Status**: accepted (—, 2026-12-28)
- **Spec**: docs/handoffs/20261228-l8b-runner-sensores-e-chapeus/00-missao.md
- **Amends**: 0008, only in how many ADRs one mission declares. 0025 §3, only in where the listing
  reads from when the base branch cannot be checked out.

## Context

- A plan with two ADRs in `expiry_guardian` needed three commits by hand, because `sdd approve`
  accepts only the one path in `adr:`.
- `sdd close` in `dotp-remake` listed no resolved findings, because another worktree held the base
  branch and the command gave up before reading `TODO.md`.
- Both cases depend on evidence the kit already records.

## Decision

1. `adr:` takes one or more explicit paths, separated by commas on the same line. One path and
   `none` keep their meaning.
2. Every declared ADR names this mission as its `Spec:` and passes the same checks of name,
   namespace, existence and link back. One failure refuses the whole approval before any write.
3. `sdd approve` accepts the mission and exactly the declared ADRs, in one commit.
4. `sdd adr new --spec` still refuses a mission that already declares an ADR. A second one is
   allocated without `--spec` and linked in both files by the planner.
5. When `sdd close` cannot return to the base branch, it lists the resolved findings from the commit
   it has just fetched for that base, named by its object id. Both proofs of 0025 §2 still apply.
   A failed fetch lists nothing.

## Alternatives refused

- **An `--append` option for `sdd adr new`.** One real case does not pay for a new option.
- **Accept every new file under the ADR directory.** The approval would carry undeclared decisions.
- **Force the checkout, or read the last known remote ref.** One touches another worktree, the other
  can present an old base as current.

## Consequences

- A runner older than this decision does not read a list in `adr:`.
- The listing no longer depends on which worktree holds the base. It never writes to that worktree
  and never removes a finding.
