---
name: sdd-worker
description: Report the status of an SDD campaign or a standalone mission, its next action and budget, orchestrate a signed campaign, or resume its planner.
---

For a status-only request, follow [Status reports](../../commands/sdd-worker.md#status-reports)
and return without advancing the campaign. Resolve the link from the real path of this
file when the skill is symlinked. If the mission has no campaign, find it as described in
[Status of a standalone mission](#status-of-a-standalone-mission).

Resolve the installed `sdd` or `sdd-worker` with `command -v` and `readlink -f`. The parent of
its `bin/` directory is the SDD kit.

## Status of a standalone mission

For a status request about one mission, find its worktree and run `sdd status <mission> --no-gates`
there. A campaign directory is optional. Report the recorded increments and any `CHECKOUT-OWNER`
for that mission. If the owner is active, follow its log before considering another run. The
snapshot does not evaluate gates. Confirm PR publication or merge separately in GitHub when relevant.

## Campaigns

Read the kit's `commands/sdd-worker.md` in full and follow it. Read the target repository's
instructions before running a campaign.

Use the campaign directory the user supplied, or identify it from the repository. The campaign
declares the harness. A Codex campaign uses the Codex planner relay in the mission worktree and
launches the selected backend with `PHASE_ENGINE=codex`. Follow the signed terms, including
permission to proceed when the actual USD charge is unavailable. Answer the human's questions
and stop at the command's escalation points.

Use the `run` act's shared launch block for either harness and for a permitted restart. It runs
preflight in the mission worktree before starting a runner.
Follow its post-launch lookahead block before waiting on that PID. Pass the recoverable
owner request only when verified for this campaign. Resume the reserved relay from the
same worktree and use the command's post-merge revalidation before approving its draft.

## Codex preflight for the kit itself

Require `PHASE_ENGINE=codex sdd preflight` to exit successfully and report
`TEST_CMD ran green` in the mission worktree. A green host suite can miss sandbox
restrictions on loopback, writable paths, and inherited Git identity.

When a suite fix touches a mutation fixture, run the affected `tests/check-mutation.sh --only`
case through `bin/sdd-codex --sandbox-check`. Require a green unsabotaged control and a
caught mutant. For the ledger guard, the control repository must stay outside `/tmp`
even when the catalogue runs the sensor from a copy under `/tmp`.
