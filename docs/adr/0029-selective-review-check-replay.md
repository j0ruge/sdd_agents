# ADR 0029 — Replay only checks with changed or unverified evidence

- **Status**: accepted (—, 2026-12-06)
- **Spec**: docs/handoffs/20261130-sdd-delta-checks/00-missao.md
- **Related**: ADR 0023, ADR 0024, ADR 0027, ADR 0028
- **Amended by**: [0038](0038-the-gate-suite-answers-review-and-checks.md) §1 and §2 replace
  the full suite proof with the green suite note.

## Context

The L5c second review spent 1,298 seconds replaying ten completed Checks and
1,244 seconds running the 21-step suite. Two Checks were new. A useful reduction
must preserve the verdict of every required Check and keep the published-head
integration proof independent.

## Decision

Amend the per-round Check replay in ADR 0028. Each round still inspects its
completed Checks and records the decision for each ID on its reviewed head.
Full review and explicit replay run every completed Check. In a delta review,
use the base selected by ADR 0023. Reuse a green result only when the round
identifies the original execution and verifies the contract, complete input
set and all intermediate passages against it. Compare whole files, including
path, type, mode and contents, and require the effective environment and
trusted instrument to match where relevant. Execute every Check whose evidence
or equivalence is uncertain. Keep phase derivation and status read-only.

During a review invocation, the runner or worker that completed the configured
full suite may attest its observed green result to that invocation's reviewer.
The reviewer verifies the same checkout, clean tree, commit, command and
effective context before reuse. The producer must identify the actual completed
execution. A transient memoization hit, caller-supplied result, partial run or
result from a different checkout, head or context cannot attest it. When the
proof is absent or invalid, run the full suite. Record the suite result even
when a Check fails, and preserve that Check's failure in the review.

The projected merge requirements of ADR 0028 and the freshness and integration
requirements of ADR 0024 and ADR 0027 continue to apply. The worker runs the
full suite independently on the published head for `local/ci` and verifies
that status and the required review receipt on that exact head.

## Alternatives

- Keep replaying every completed Check and repeat the full suite in the
  reviewer. Use these runs as the controls in the paired pilots.
- Reuse proof by path, function name or a suite command cache key alone.
  Those identities cannot verify the execution context or complete inputs.
- Reuse the review's suite result for integration. Integration needs its own
  execution on the exact head published for merge.

## Consequences

Existing checkpoints and rounds can take the full execution path. The opt-in
proof adds evidence to existing review records. A live pilot must show the
same verdict, execute the two new L5c Checks and avoid one real previous Check.
A separate paired pilot must show the same verdict and avoid at least one
repeat full suite invocation. A pilot that cannot prove its required gain
leaves the affected increment blocked for the owner.
