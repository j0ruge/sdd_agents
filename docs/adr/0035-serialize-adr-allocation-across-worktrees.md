# ADR 0035 — Serialize ADR allocation across linked worktrees

- **Status**: accepted (—, 2026-12-16)
- **Spec**: docs/handoffs/20261216-l7b-sensores-e-provas/00-missao.md

- **Amends**: 0008 and 0025, allocation of an ADR identifier.

## Context

The allocator finds the maximum ADR number across refs and linked worktrees.
The final file creation is exclusive for its path. Two callers can read the
same maximum before either creates a file. Different slugs or worktrees
then let both reserve the same number. The L5 review reproduced this with
two real calls synchronized after reading the maximum.

## Decision

Serialize real allocations that share a Git common directory. Acquire an
exclusive lock on a stable file in that directory before reading the maximum.
Hold its descriptor until the ADR and its optional spec link are written, or
until a declaration failure rolls back the reservation. A waiting caller
reads the maximum again while holding the lock. Keep exclusive creation at
the destination as an additional file integrity check.

A dry run reads the available state and prints a proposed path without
taking the reservation lock. Outside a Git repository the allocator keeps
its local file reservation. A Git repository where the allocation lock
cannot be opened or acquired reports the error before creating an ADR.

## Consequences

Two valid calls in linked worktrees succeed with distinct numbers. A
waiting caller can use the candidate number of a failed declaration once
its reservation has been removed. The guarantee covers checkouts that
share the same Git common directory. The kernel releases the lock when
the process closes its descriptor or exits. The file's stable identity
lets all waiters coordinate on the same lock.

A lock keyed by the destination path would leave callers with different
slugs in separate critical sections. A queue would require additional
state and cleanup after an interrupted caller.
