# ADR 0036 — Validate approved plan anchors before first execution

- **Status**: accepted (—, 2026-12-17)
- **Spec**: docs/handoffs/20261217-l7c-contrato-do-planner/00-missao.md

## Context

A planner records local file and line references in the verified context.
The first executor can start after those references have drifted. A passing
checkpoint shape check and a green preflight do not establish that a cited
line still contains the evidence the owner accepted.

The plan and the first execution can run in different Git states. The approval
already has a commit boundary, and the initial execution has a boundary before
the runner opens a provider session. Both can reuse those boundaries.

## Decision

For a new approval, record the Git commit used for the review of the local
anchors and bind the record to the accepted plan. Measure the declared anchors
against that commit and the checkout presented for approval. Reject an
unreadable or invalid reference and a path outside the checkout. Every new
human approval records a receipt, including drafts without the frontmatter
marker. A draft that cites local file lines must declare its anchors. A draft
with no local line references can record an empty receipt. An approval made
under the previous contract retains its existing behavior.

Before starting the first EXEC session, read the expected line from the
approved Git object and compare it with the line in the execution checkout.
The comparison also covers working-tree edits and uses the same line content
for LF and CRLF checkouts. Reject a missing or changed
line before opening a provider session. Use the worktree and the path actually
selected by the runner. A retry that would open the first EXEC applies the same
check. Once EXEC has started under that approval, later increments can change
the files they were approved to edit. The first initialization event is
recorded in the Git common directory before the runner writes that event to
the stream. The record belongs to the mission and the Git commit that
recorded its approval. LF and CRLF represent the same receipt text.
Later increments can use it after the stream moves.
A failure to store the initialization receipt stops the provider and records
the failed session before blocking EXEC. An anchor on a proposed ADR status
line or the mission approval field must move to a stable line before approval.

The diagnostic identifies the path and line, and reports a replacement
position only when the expected line has one occurrence. It displays approved, printable
text suitable for logs and uses fingerprints for new or sensitive content. It reports the
end of a file separately from a blank line. After repairing a reference, the
relay refreshes any required independent reading. The owner reviews the
revised plan with `sdd approve --renew <mission>` for human approval. The
executor receives the references that passed the renewed gate.

## Consequences

An edit elsewhere in a file can pass when the approved anchor stays on the
same line. An insertion above an anchor can require an updated plan even when
the original text still exists. The comparison needs no copy of the whole
file, and the approval record can be audited through Git.

Comparing entire files would interrupt work on unrelated changes. Moving an
anchor automatically would let a session act on a reference the owner never
approved. A notice alone would leave the executor to resolve that ambiguity.
