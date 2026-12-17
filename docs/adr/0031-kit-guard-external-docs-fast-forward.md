# ADR 0031 — Warn on a verified external documentation fast-forward of the kit

- **Status**: accepted (—, 2026-12-16)
- **Spec**: docs/handoffs/20261216-l6g-kit-guard-docs/00-missao.md

## Context

The kit guard compares the HEAD and dirty paths of the kit before and after a
target session. Issue #311 records two interrupted target runs after the
operator fast-forwarded the kit to the integrations of PRs #246 and #254.
The new commits were within documentation and backlog paths. Both histories
contain side-branch merges that imported changes already present in the
starting main branch.

A separate target run stopped when an already-dirty campaign journal changed
again. The guard reported the path even though the abbreviated SHA and dirty
flag were the same at both samples. Preserve that detection.

## Decision

Admit an external documentation fast-forward only when all of these facts are
verified.

1. Both dirty-tree samples were read successfully and agree, including file
   content, mode, symlink targets and index entries.
2. The kit HEAD reflog advanced by exactly one entry from its recorded anchor
   to the new full HEAD. The old HEAD is an ancestor of the new HEAD. The
   event is a Git `merge <ref>: Fast-forward` with a known session label
   available for comparison and a subject outside that label. The label
   attributes an action under the runner's contract. It cannot identify a
   person.
3. Changes on the new history are confined to `docs/`, `TODO.md` and
   `tests/health-baseline.txt`. Inspect each newly reachable commit,
   including the first-parent advances and side branches. Use
   `KIT_BEHAVIOR_PATHS` as a veto. Check both ends of a rename as path
   changes. A permitted merge on the main line matches the policy against
   its first parent.
4. A side-branch merge with two parents may import changes already on the
   base. If its first-parent difference exceeds the allowed paths, its
   second parent must be an ancestor of the starting HEAD and its result
   must match that parent outside the allowed paths. Still inspect the
   new commits on the side branch.

Recheck the full HEAD, reflog and dirty tree after reading the history.
Read staged renames as a deletion and an addition so the tree retains
both paths. Check the full HEAD again after the final tree sample.

Emit one warning and a `KIT-DOCS-FF` journal line with the phase and both
full SHAs. The warning gives the same pair if the journal cannot append.
Refresh the guard samples together and continue. A change to local dirt,
a session-labelled move, a different reflog operation, unverified history
or a query failure takes the existing `KIT-TOUCHED` path. Another process
can change the kit after the final observation.

## Alternatives

- Compare the starting and final trees. That loses changes introduced
  and reverted between the two samples.
- Check only the first parent of each side merge. This blocks both
  historical documentation integrations even when the first-parent
  difference consists of changes already on the base.
- Admit any path outside the behaviour roots or multiple reflog entries.
  The two incidents use a single fast-forward and the three approved
  paths. The narrower exception keeps the existing decision for other
  changes.

## Consequences

The guard retains its existing dirty-tree and session protection. The new
journal line has the Git operation and the full SHAs as evidence. The
autonomy sensor measures a permitted integration and the preserved stops,
including the mid-history change and revert. A missing or inconclusive
sample leaves the previous stop available.

The kit's behaviour identity and the ledger schema retain their existing
meaning. The reflog window is a measurement within the current guard,
whose snapshots cover the start and end of a session.
