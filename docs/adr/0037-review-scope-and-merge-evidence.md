# ADR 0037 — A merge of the official base keeps the round a delta, and a merge waits for the proposed documentation

- **Status**: accepted (—, 2026-12-21)
- **Spec**: docs/handoffs/20261221-l8a-os-reincidentes/00-missao.md
- **Amends**: 0023 §2 and §3. A merge in `<reviewed_head>..HEAD` no longer makes the round full by
  itself: its origin decides. Also completes 0013 §5, which proves that a `⛔` proposal reached the
  pull request and says nothing about who applied it.

## Context

Two decisions of the review and merge flow came back from the field more than once. Both are open
findings with a `RECURRED` line in `TODO.md` (issues #553 and #555).

- **The round after a merge of the base.** ADR 0023 makes any merge after `reviewed_head:` a full
  round. In j0ruge/dotp-remake#72 the full round would read 70 files and 5 814 lines, and the delta
  35 files and 1 520 lines. The worker chose the delta against the verb, and nothing recorded the
  choice. The same answer came back in JRC-Brasil/expiry_guardian#65. The code a merge of the base
  brings in went through the review of its own pull request. What nobody has reviewed is the
  junction.
- **The `⛔` row nobody applied.** `gate_DOCS` accepts a proposed text for a path the harness
  refuses, and `gate_PR` checks that the pull request names the document. `pr-ready` answered
  `ready` on j0ruge/dotp-remake#72 with three `⛔` rows still to apply. The owner had them applied
  after the merge, by word, in that session.

## Decision

1. **The origin of the merge decides the scope.** `review_base_line` walks the merges made on the
   mission's first-parent chain since `reviewed_head:`. When every one of them provably brings in
   the configured official base, it answers `base=<reviewed_head>`. A merge of any other branch, an
   ambiguous topology or an unreadable history answers `full`, and the reason names the merge when
   there is one to name. Git objects prove the origin, never the text of a merge message.
2. **The junctions are part of the delta round.** The runner's briefing and the worker's `review`
   act carry the SHA of each eligible merge. The reviewer reads `git show --remerge-diff <merge>`
   for each one, an empty result included, and records it in the round.
3. **`pr-ready` waits for the proposed documentation.** For every `⛔` row of the mission's
   `45-docs.md`, read at the head of the pull request, each proposed excerpt has to be found in the
   place it names, in the document at that same head. Otherwise the answer is not `ready`, and it
   lists every document still pending.
4. **The proposal and the document say the same thing.** When the approved wording changes, the
   proposal in `45-docs.md` changes with it. The gate compares text and does not judge equivalence.
5. **The two answers stay independent.** A valid delta round does not release a merge, and an
   applied proposal does not replace a round. The integration proof of ADR 0028 and the suite
   evidence of ADR 0029 keep their own conditions.

## Alternatives refused

- **Delta for the merge of any branch.** Code from another branch may have had no review at all.
- **Full round for every merge**, the rule of ADR 0023. It pays again for code already reviewed,
  and the worker had started to work around it without leaving a trace.
- **Let the owner defer one proposal** with a line in the pull request, or **carry every pending
  proposal to the post-merge act**. Both merge a document known to be wrong, and the second depends
  on an act nothing checks. The owner has used the post-merge path once, so the pull request of
  this mission lists this choice for his acceptance.
- **Accept an equivalent wording** recorded in the pull request. Equivalence is a judgment, and the
  gate would be reading a label.

## Consequences

- A round after a merge of the base costs what the delta costs, plus the reading of the junctions.
  The diff the review tool receives still includes what the base brought in, so the briefing has to
  point the reviewer at the mission's changes and at the junctions.
- A mission with a `⛔` row merges later: someone allowed to write the protected path applies the
  text on the branch first. A change outside the mission directory still asks for a new round.
- A proposal written before this decision may not say where its text goes. `pr-ready` names the
  document and asks for the place, and does not guess it.
- When the origin of a merge cannot be proved, the round is full. The error costs time, not review.
