# Changelog

## 2026-12-22

- Preserve the selected mission, the PR procedure arguments, and the full runner stop line
  when Claude Code renders the worker command with arguments.

## 2026-12-20

- Document the status lookup for a standalone mission. The mission worktree shows checkpoint
  progress and a live owner even when there is no campaign directory.

## 2026-11-28

- Run preflight in the mission worktree before launching the runner. In an authorized Codex
  campaign with a recoverable written owner request, start one successor plan in a separate
  worktree before waiting for the runner. Resume the same relay and revalidate after merge
  before approving the draft.
- Require the suite result on the tested PR head and verified review dispositions before
  merge. Preserve campaign spend attributed to missions whose worktrees were removed.

## 2026-11-26

- Locate new Codex campaigns and owner signatures in the primary checkout,
  where the paid-session guard reads both files.
- Check the effective pager in the campaign and mission checkouts before
  asking for a signature, because an unsigned delegation hides missing pagers.

## 2026-11-25

- Record the required Codex preflight evidence for missions of the kit. The host
  suite passed while the real preflight failed on sockets, writable paths, and
  Git identity. The corrected fixtures passed the integrated preflight.
- Verify affected mutation controls in the same sandbox. With
  `tests/check-mutation.sh --only LEDGER_tmp_repo_allowed check-autonomy.sh`,
  the control now stays outside `/tmp` and the mutant is caught.
