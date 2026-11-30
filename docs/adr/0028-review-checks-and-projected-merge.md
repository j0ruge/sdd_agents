# ADR 0028 — Review the completed checks and verify the projected merge

- **Status**: accepted (—, 2026-11-30)
- **Spec**: docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/00-missao.md
- **Related**: ADR 0023, ADR 0024, ADR 0025

## Context

An incremental fix can change the evidence for an earlier completed check. The
review report needs to distinguish a check that was never replayed from one that
still passes. A clean integration can also shift backlog anchors or combine item
numbers that were valid on each branch alone.

## Decision

The reviewer inspects the mission checkpoint before executing its completed
checks once per round on the head under review. Record the head and the observed
results before assigning grades. Status and phase derivation remain read-only
with respect to checkpoint commands.

The publisher verifies the backlog in the tree projected from the selected base
and head. It records both commits and requires positive proof before a push.
If the relevant base or head changes, the responsible publisher or merger
repeats that proof. The build result, review receipt, and merge authorization
remain independent checks on the published head.

## Alternatives

- Replay the completed checks after every increment. This repeats the same
  suites before the review decision needs them.
- Move the projection into the worker readiness decision. That would widen the
  worker's contract beyond the publisher and merger handoff.

## Consequences

Review runs one additional measurement for completed checks per round. The
publisher checks the projected files together before writing to the forge. When
a proof is unavailable, its owner stops with the diagnostic instead of reusing
a verdict for another tree.
