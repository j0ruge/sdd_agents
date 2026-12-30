# TODO

Findings that **do not fit the current mission** — recorded, never lost, never a scope detour.
Format and lifecycle: `templates/todo.md` of the sdd kit (one variant per `OUTPUT_LANG`); the shape
is measured by the kit's `tests/check-todo.sh --check TODO.md --allow-empty`.

> **Skeleton.** Two `##`, in this order, each followed on the next line by its marker:
> `<!-- sdd:open -->` for the findings, `<!-- sdd:decided -->` for what must not be reopened. The
> heading text is free and follows `OUTPUT_LANG`; the marker never changes. No other `##`. Inside
> the open section, `###` categories are free (theme, who unblocks, "Blocking", "Needs a
> decision"). Long analysis and roadmaps live in `docs/`; the item points there with `Source:`.
>
> **Open finding** — about 6 lines (cap 8), the box always empty, the attribution on the last line,
> or on the one above the `RECURRED`. A number that changes goes in the body, never in the title:
> the title is the key of the issue mirror, and a measure in it changes the key at every measure.
>
> ```md
> - [ ] **<title>** — `<file:line>` (`<symbol>`) — <why it matters>. Direction: <what to do>.
>   Source: `<docs/…>` — found by `<agent>` in mission `<slug>` (YYYY-MM-DD)
> ```
>
> **The anchor is measured.** The first path after the title names a file of this repository, and
> the `<symbol>` in parentheses right after it is **mandatory**: a code span of 4+ characters that
> occurs in that file within 10 lines of the line — anywhere in it for `:1` or no line. It is the
> only span measured, and the one an off-target report names. No physical line of the open section
> passes 120 characters, except a well-formed `RECURRED` or an indented line carrying only the anchor.
> ([ADR 0011 of the sdd kit](https://github.com/j0ruge/sdd_agents/blob/main/docs/adr/0011-ancora-do-todo-carrega-simbolo.md))
>
> **A bare `#N` in a file that numbers.** When an open item's title opens with `**<N>. `, the
> file numbers its items, and a bare `#N` in a body that matches the number of an item is
> refused: to one reader it is item N, to another PR N. Write `item N`, or `PR #N`, `issue #N`
> or `owner/repo#N` for what is not the item. In a file that numbers nothing, a `#N` passes.
> A bare `PR #N` is a merged pull request of this repository: under `--baseline`, a new item's
> `PR #N` passes only when a commit subject cites `#N`. Anything else, an open PR of this
> repository included, goes as `owner/repo#N`.
>
> **Finding admission.** Ignore findings with no impact on a real project, except for a
> security failure, data loss, or a sensor or gate that approves what it did not measure. File these
> exceptions at the first occurrence when the failure is reachable in real use. For other
> admissible findings, look for the first occurrence in the campaign notes or, outside a campaign,
> in the mission handoff. A nuisance worked around on the spot that stopped no run and gave no
> wrong verdict stays there in full the first time. If it comes back, file it with `RECURRED` or
> add an entry to `RECURRED` on the equivalent item already open.
> File a written kit step that will again cost another project a review round, a suite run or manual
> commits at the first occurrence.
>
> A failure reproduced only by manually injecting an error with no demonstrated path in real use
> stays as a limit in the report or handoff. Record the injected condition, the evidence and the
> limit there. Keep this case out of TODO, `R<n>` and `F<n>`. A simulation of a demonstrated
> real-use condition still counts as reproduction.
>
> **Decided record** — one physical line, no box, pointing at the evidence:
>
> ```md
> - **<title>** — <what was decided and why> — `<ADR | handoff | test>` (YYYY-MM-DD)
> ```
>
> **Lifecycle.** Fixed by a commit: the body gets `RESOLVED by <hash>` (a kit token, the same in
> every language). The item is **deleted**, never ticked, once every hash passes one of two proofs.
> Either `git merge-base --is-ancestor <hash> <DEFAULT_BRANCH>` exits 0, or
> `git merge-base --is-ancestor <hash> <PR head>` exits 0 and
> `gh pr view <PR> --json state,headRefOid` reports `MERGED` for that head at the time of the check.
> Find the PR with `gh pr list --search <hash> --state merged --json number,headRefOid`.
> An emptied subsection keeps its heading. Refuted, decided, won't-fix or accepted risk: there
> is nothing to commit, so it leaves the open section and becomes a decided record in the same
> commit. A duplicate is deleted, naming the survivor; one that came from another project or
> mission is first folded into the survivor's `RECURRED` line, as a new entry (below). Before
> filing, read the decided records and the open findings: a decided one does not come back, and an
> open one gains an entry on its `RECURRED` line.
> If the fix removes or moves the anchored symbol, point the anchor at the replacement text or
> symbol in the fix commit. Open items carrying `RESOLVED by` still have their anchors checked.
>
> **Where `RESOLVED by` goes.** At the end of the body's last line, or inside the `Source:` line
> before `— found by`; never on a line of its own, which on an item at the cap becomes its 9th line
> (`9 content lines, cap is 8`), nor after the found-by, which has to be the last field, nor on the
> `RECURRED` line. With no room in the 120 characters, shorten the body.
>
> **Recurrence.** A finding that comes back (another project, mission or session) gains an entry,
> never a new item. The entries sit on one line, `RECURRED <n>: <where> (YYYY-MM-DD); …` (a kit
> token, the same in every language), indented two spaces like the rest of the item. On the first
> return it is appended as the item's new last line, under the found-by, which keeps its text and
> so moves to the line above it; on the next ones the return is one more entry on that line, and
> `<n>` goes up by one. The first sighting stays in the found-by, and `<n>` counts the returns.
> Oldest first, one entry per project and mission: a return from a project and mission already
> listed, or from those of the found-by itself, adds nothing. `<where>` holds ASCII letters, digits
> and `._/-`, opens with a letter or digit, has no blank, backtick or `#`, and names the return as
> `<project>/<mission>` (`dotp-remake/3.4b`), `<project>/pr<N>` (`magic_tutor/pr25`) or, with
> neither mission nor PR, `<project>/<YYYYMMDD>` of the session's day, with `-2`, `-3`… for the next
> sessions of that day (`magic_tutor/20261020-2`); a bare `<project>` only for that project's first
> return with neither. Well formed, the line counts toward neither the cap nor the width. A finding
> that is among the decided records gains no line: tell the human, who decides whether to reopen it.

## Open
<!-- sdd:open -->

## Decided — do not reopen
<!-- sdd:decided -->
