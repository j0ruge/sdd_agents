# ADR 0028 — Review the completed checks and verify the projected merge

- **Status**: accepted (—, 2026-11-30)
- **Spec**: docs/handoffs/20261126-l5c-o-runner-as-notas-e-o-turno/00-missao.md
- **Related**: ADR 0023, ADR 0024, ADR 0025

[ADR 0029](0029-selective-review-check-replay.md) amends the per-round Check replay decision
below and preserves the projected merge decision.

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

From the target repository, use the trusted kit's sensor with the two local
commit SHAs and the repository-relative `TODO_FILE`:

```bash
bash "$SDD_HOME/tests/check-todo.sh" --projected-merge "$base_sha" "$head_sha" "$TODO_FILE"
```

The sensor uses `git merge-tree --write-tree` in a temporary object store and
reads regular file blobs directly, without executing scripts or checkout filters
from the projection. The branch, index, and working files stay unchanged. The
backlog and its anchor targets must be present as regular files in that tree.
An open item number is the decimal prefix of a bold title such as `85. Title`.
Body references and decided records do not reserve numbers. Conflicts and
unavailable measurements return nonzero, as do anchor drift and repeated open
item numbers. The result identifies the pair so it can be reproduced.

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
