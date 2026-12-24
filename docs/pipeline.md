# Pipeline — state machine and gates

How `sdd` decides what to run, and what each phase has to deliver to the next.

## The core idea: there is no state file

The current phase is **derived** from the artifacts on disk. `sdd run <mission>` walks the gates in
canonical order and executes **the first phase whose gate is not satisfied**.

Three consequences that justify the whole design:

1. **Resume for free.** Session died from the network, an OOM or a context overflow? `sdd run`
   again resumes at the exact point — there is no state to reconcile.
2. **The state cannot lie.** There is no file saying "QA phase complete" that could disagree with
   the disk. The disk is the phase.
3. **The QA⇄EXEC loop falls out for free.** When `sdd-qa` writes fix increments into
   `checkpoint.md`, the EXEC gate goes back to failing, and since EXEC comes before QA in the
   order, the next turn of the loop lands there. No loop code was written for this.

And the rule that holds it all up: **success is never the model's answer.** Every gate is
re-evaluated by the runner — running the tests, checking the hash in the `git log`, reading the
report, calling `gh`. The text the session returns satisfies no gate.

## Checkout ownership

`main()` admits commands before sourcing config or running gates. `run` (including dry-run),
`retry`, `close`, executing `kaizen`, `approve`, `note-manual`, `install`, `adr new`, `preflight`,
full `status`, `phase`, `why`, `health` and `sdd-link-agents` all require an exclusive checkout
`flock`.
`health` owns the tree it actually measures: a kit cwd takes precedence over the installed kit;
a target cwd uses the installed kit. `adr new --repo <root>` owns the selected physical
checkout and reads its config; relative ADR/spec paths are resolved there. Admission and
dispatch share the option parser. `--spec` resolves an existing file physically inside that
checkout, including relative or absolute internal aliases. Paths outside it (also through a
symlink) are refused before config, ADR reservation or spec writes. External specs previously
accepted must be moved into the target checkout; no second checkout lock is acquired.
The linker enters the same CLI admission policy.

Competing commands return **75** and `CHECKOUT-BUSY` with checkout, public owner PID,
supervisor PID, command, requested mission and start time. `auto` means the mission was not
explicit at admission. Refusal creates no session, mission escalation, checkpoint note or hook
invocation. The lock is stable in the checkout's own Git directory, separate for each worktree;
non-Git kit copies use `.sdd/coordination/`. Symlinks resolve to the physical root. Neither
`SDD_STATE_DIR` nor the ledger's shared-repository identity selects this lock.

Help, version, `status --no-gates`, `census`, `autonomy`, `kaizen --series` and `adr check`
stay available. `status --no-gates` prints `CHECKOUT-OWNER` while an owner is active. These
queries evaluate no gates; commands that load config still execute that trusted shell file.
`boot` is NOT among them: it derives the phase, so it runs the gates (and `TEST_CMD`) and takes the
lock like any other command that can run the suite. `status --no-gates` reads the owner from `/proc`
and never takes the lock itself, so a monitor polling it cannot make a real `run` fail `CHECKOUT-BUSY`.
It also reads uncommitted paths with `GIT_OPTIONAL_LOCKS=0`, so polling does not take Git's
`index.lock` or rewrite the index while another process is committing.

A Python standard-library helper holds the kernel lock in a separate session and enables the
Linux child-subreaper facility before starting the Bash worker. The original CLI PID remains
the public owner. Killing that PID or the worker does not release the supervisor's lock.
Orphans are adopted even when they close descriptors, change process group/session or
double-fork. The supervisor waits for the kernel's `ECHILD` result, meaning every descendant
has exited and been reaped. Normal completion and errors keep waiting for surviving children, and
since #234 the wait is no longer silent: when the worker exits on its own and descendants are still
alive, the supervisor prints once, a second later, the pid and command line of each, and says the
command waits for them and the checkout stays held (`name_stragglers`, a read of `/proc` only). The
escalation hook names nothing — its 5 + 1 s deadline already bounds its family.
TERM/INT/HUP are forwarded through the launcher to the active descendant tree, including
foreground children and children created by other threads or sessions. Each selected process
is pinned with a pidfd after rechecking its start time and ancestry; no numeric-PID fallback is
used. Cancellation uses KILL after two seconds and still waits for actual termination before
releasing ownership. Processes that deliberately ignore a signal need not run a handler.
Linux 5.3+ with usable pidfd syscalls (including the sandbox/seccomp policy), a procfs that
enumerates task children (`CONFIG_PROC_CHILDREN` — without it an interrupt would reach nobody) and Python 3.9+
are required and checked before project config or sessions execute. The scan selects signal
recipients; only `ECHILD` proves the family has finished.

The JSON metadata is diagnostic operational data, never mission state. It records owner,
worker and supervisor PID/start time, boot identity, execution ID, checkout, command and time.
Only the kernel lock decides ownership. Old metadata is replaced after acquisition and cannot
block recovery. The lock file is never removed or replaced to clear a busy checkout.

An owned execution may call helpers such as `install --force`, `adr new` and `health`.
Reentry checks the live owner/worker/supervisor identities, caller ancestry and the supervisor's
actual locked descriptor in `/proc`; an inherited or copied environment variable alone grants
nothing. Helpers neither replace metadata nor release their parent's ownership. Starting
another `run`, `retry`, `close` or executing `kaizen` in that same checkout is refused, including
from an authenticated descendant. A helper for another checkout acquires its own lock without
waiting, so conflicting nested acquisitions fail instead of deadlocking.

This coordinates kit entrypoints, not arbitrary external writes. Killing the supervisor itself,
changing its files or lock namespace, privileged interference and work delegated to a
pre-existing external daemon are outside the guarantee. A background server that remains a
descendant keeps the checkout busy until it stops; an uninterruptible process also keeps the
lock until the kernel finishes it. No timeout authorizes a second writer.

## Canonical order

```
PLAN → TICKET → EXEC ⇄ QA → REVIEW ⇄ EXEC → DOCS → PR → (merge: human)
```

Both `⇄` are the **same** mechanism, and no loop code was ever written for either: the phase writes
a `pending` increment into `checkpoint.md` (`F<n>` from QA, `R<n>` from REVIEW since
`20260901-o-revisor-so-acha`), `gate_EXEC` goes back to failing, and EXEC comes earlier in the
order, so the derived phase lands there. The `⇄` after `REVIEW` is what makes the grade independent
— the round that re-grades did not write the fix.

## Who measures the gates

The gates measure the mission. What measures **the gates** is `tests/check-mutation.sh`: it
sabotages `bin/sdd` in a copy — one sabotage per gate, plus the three that already cost paid
sessions — and demands the suite go **red** on each one. An assertion that cannot fail is
indistinguishable from one that passes, and that is how three gate bugs crossed a green suite.

Two practical consequences for anyone working here:

- **a new gate arrives with a mutation.** `sdd health` fails a gate with no entry in the catalogue
  — not out of courtesy, but because it is the only way to know the new gate is measured.
- **a fixture imitating a third-party skill is copied from the source**, with the path in a
  provenance comment. A fixture written from memory agrees with the wrong gate forever; the
  mutation alone would only prove the gate measures the imagined format rigorously.

`sdd health` runs all of that in one go and answers "does the kit still measure what it says it
measures?". It belongs to the **kit**; `sdd preflight` belongs to the **target repo's
environment** — do not confuse them. Over content whose stamp key is already measured green (the
stamp, below) it **skips the catalogue** and runs the fast suite, the ratchet and every static check:
one line, `mutation: catalogue skipped — this content (key <key>) was measured green (<provenance>);
./bin/sdd health --full measures it again`, says so, and `--full` is the way back to the catalogue
(ADR 0021 §3). `--with-mutation` stays a synonym of the default; `--full` beside `--release` is
refused by name, because `--release` never runs the suite.

**When the line stops, the runner can page you.** Every escalation that ends the run with rc 3 —
`increment-blocked`, `operator-increment`, `dirty-tree`, `handoff-blocked`, `app-down`, `session-died`, `budget-exhausted`,
`no-progress`, `no-work`, `retry-gate-red`, `adr-check`, `hat-crossed`, `foreign-commit`, `kit-touched` — runs `ON_ESCALATION_CMD` from `.sdd/config.sh`, when set, with `SDD_REASON`, `SDD_PHASE`,
`SDD_MISSION`, `SDD_PROJECT` and `SDD_GATE_WHY` in its environment (a `notify-send`, an `ntfy`
curl, whatever reaches you). The ledger write is attempted first, so the hook can read its own
event when persistence succeeded; a write failure keeps the existing ledger warning and makes no
false durability claim. The projection never runs the hook. It has five seconds, receives TERM,
then KILL one second later; failure or timeout warns but leaves the escalation's rc unchanged.
A local subreaper applies that same deadline to the whole hook family, including background
children that escape with `setsid`; the checkout remains owned until they are reaped. Hooks
cannot leave a persistent background service behind. A hook whose whole family finishes early
returns promptly. If
`timeout(1)` is unavailable, the runner warns and skips the hook instead of running it without a
bound. L6 of the 2026-09-03
audit — before it the kit had zero notification sites, and the human learned the line had stopped
by watching `tail -F`. The key is documented in `config/schema.md`.

## The gates

### PLAN — the only one the runner does not execute

Planning is interactive by design: it is where the human takes part. The runner only checks and
instructs.

**Passes when:** `00-missao.md`, `01-plano.md` and `checkpoint.md` exist; the mission frontmatter
carries `aprovacao: auto` or `aprovacao: humano-<date>`; with `JIRA_ENABLED=true`, `versao:` is
filled in; and `checkpoint.md` has at least one parseable row.
The mission's id — the name of its directory under `HANDOFF_DIR` — is a grammar every command
checks in `resolve_mission`: `^[0-9]{8}-[a-z0-9-]+$` (eight digits, a hyphen, then lower-case ASCII
letters, digits and hyphens; slashes at the ends of the argument are ignored). Any other name is
refused, naming the directory to rename (D17 of `20261012-a-rota-da-qa`).
A mission whose `branch:` is `DEFAULT_BRANCH` and whose frontmatter carries `kaizen_log:` with
anything but `skipped` is refused too (`k8_base_refusal`, read again by `gate_DOCS` for a forced
`--phase`): on the base branch there is no range to read the `KAIZEN_LOG.md` entry in. Without the
key the mission passes, and its entry is not read (declared residue).
With `ADR_CHECK=block`, the mission's `adr:` is also a **decision**: a path to a real ADR whose
`Spec:` line points back at `00-missao.md`, or the literal `none`. Empty, `TBD` and the untouched
template placeholder all stall here, and the reason names `sdd adr new --slug <s> --spec <path>`.

**Why the ADR refusal lands in PLAN and nowhere else.** `TBD` means "the human has not decided
yet", and no agent in this kit may decide an architectural trade-off — PLAN is the one phase with a
human in the room, and the artifact's owner is `sdd-planner`. A gate demanding a decision from a
phase that has nobody to make it is the unsatisfiable gate principle 1 forbids: the class that
turned 7 of 12 QA sessions of one mission into US$ 73,32 of laps. Under `warn` the phase derives as
usual and the run leaves one `degraded` row of kind `adr-check` in the ledger; under `off` nothing
is asked at all. See [ADR 0008](adr/0008-adr-ids-are-allocated-and-links-are-checked.md).

**PLAN-AUTO:** `aprovacao: auto` means `sdd-planner` closed the six criteria (grill with nothing
open, checklists, self-containment, a Check per increment that is red at HEAD, the version, the
`adr:` decision) **with evidence**. The red is measured by the kit's
`tests/check-checkpoint.sh --red <checkpoint>`, which the planner runs and no gate does: it executes
each pending Check from the repo root and refuses one already green, one outside the strict form
`` `command` → `expected` ``, and one that prints nothing. Two modes only look or sample:
`--red <checkpoint> --list` prints the id and command of each pending Check and runs none, and
`--red <checkpoint> --only <id>[,<id>…]` runs the named ones and ends with a partial line, never
`every one red at HEAD` — only the whole run counts as measured (`commands/sdd-plan.md`). Closing the six is not the approval: under
`/sdd-plan` the planner leaves `aprovacao:` empty even with all of them ✅, and the human reads the
plan in the acceptance step and approves with `sdd approve`. The planner writes `auto` only when the
human asked for it in the grill — then the grill is the approval, because the human was present and
chose to skip the reading ([ADR 0018](adr/0018-the-qa-route-and-the-read-plan.md) §3). Any criterion
left open and the planner leaves `aprovacao` empty, and the runner stops asking for explicit approval.

Fenced examples and HTML comments supply no risk declarations or Check rows.
Inline comments close within their paragraph. A marker inside a code span stays literal,
including when the span crosses a line break.
New mission templates declare `risk_links: v1`. Every mitigation in the plan's risk table must
link to one exact checkpoint ID carrying an executable Check, or name a concrete deferred
mission. A plan without risks uses the explicit declaration from the template. The kit's
`tests/check-checkpoint.sh --risks <mission-directory>` checks structure without running Checks.
PLAN-AUTO and Codex draft materialization use the current template. For a new approval,
`sdd approve` uses the validator's `--risks-required` mode before confirmation and after changing
branches. That mode checks the marker and links together. If a linked checkpoint row has extra
columns, the diagnostic identifies the row and calls out the ban on pipes in Check cells, including
escaped pipes. Plans already approved without the marker retain their legacy format.

Each increment's `Where` field names the writable paths and the responsible phase. For a protected
destination under `.claude/`, name the path and the person authorized to apply the proposal from
the PR. Name a file in the mission folder where EXEC can write and check the proposed text. The
[DOCS phase](#docs--drift-checklist) carries it into `45-docs.md` for publication in the PR. If an
authorized install updates a copy from a writable kit source, name the source and documented command.
For another protected destination, confirm an authorized route in the grill before assigning it.

**And that explicit approval is a command, not a hand edit.** `sdd approve <mission>` prints what is
being approved — the title, the PLAN-AUTO evidence, the increments, the open questions — asks
`[y/N]`, and only on an explicit yes switches to the branch `00-missao.md` declares, writes
`aprovacao: humano-<date>` and commits **the mission directory** — plus the file `adr:` names, when
it is a path, with the `proposed` status `sdd adr new` wrote turned into `accepted` (an ADR whose
status says anything else is committed as it is).
It never opens a session: approving is the one decision in the pipeline that has to come from
outside it. `N` and a bare Enter are answers and exit 0; when not a single character reaches the
prompt (stdin closed, an empty pipe, a harness with no terminal) it exits **66** (`EX_NOINPUT`) and
writes nothing, because rc 0 there read exactly like a human who typed N. Whenever the gate stalls on the field it names the command in its own reason, because a
refusal that does not carry its remedy sends the human back to typing `humano-YYYY-MM-DD` into the
frontmatter by hand — which is the failure the command exists to end.

Before asking for confirmation and again after entering the mission branch, the command checks
for changes outside the mission directory and its declared ADR. See [approval refusals in the
PLAN-only guide](plan-only.md#per-mission) for which paths are listed and how to retry.
The planner puts proposed TODO entries in the plan until the mission branch exists. The operator
presents them at approval and records them in the TODO on the mission branch. On YES, approval
enters or creates the declared branch. If Claude TICKET will cut it later, approval can stay on
the configured base. Elsewhere, approval warns before the prompt that TICKET may miss the plan.

**And `auto` is refused outright on a kaizen-born plan.** When `05-verdict.md` sits beside the
mission's artifacts, the plan came out of [the kaizen loop](#the-kaizen-loop) — the kit planning
its own next change, with no human in the room. The premise `auto` rests on is false there, so the
gate stalls the mission with `run 'sdd approve <mission>'` however the field got filled. The human
closes it with `sdd approve <mission>`, which switches to the branch `00-missao.md` declares
(`ensure_mission_branch`, the same definition `sdd run` uses), writes `humano-<date>` and commits
the whole mission directory there — plus the file `adr:` names, when it is a path. This is
`gate_KAIZEN`'s "the loop never approves its own plan" enforced a second time, at the gate
`sdd run` actually asks.

### TICKET — skipped when there is no JIRA

**Passes when:** `JIRA_ENABLED=false` (skip recorded), or `10-ticket.md` exists with `issue:`
**and** `sprint:` in the frontmatter — and, when it also carries `branch:`, `00-missao.md` declares
the **same** branch.

Requiring `sprint:` is deliberate: a card created in the backlog is invisible work for the team.
The `ticket` skill creates it straight into the active sprint and confirms it left the backlog.

`status: blocked` in `10-ticket.md` asks the operator to resolve the ticket hat's refusal.
The run stops at once when a session writes that status. If the handoff already declares it,
`sdd run` and `sdd retry` stop before opening a session. Explicit `--phase TICKET` also checks
the handoff with Jira disabled. The check runs before the `issue:` and
`sprint:` ones, because a blocked ticket has neither. Past it the enum is read **positively**: only
`done` passes, and any other value — `BLOCKED`, a missing `status:` line — is refused by name
(issue #205; it used to pass as `done` on a filled issue and sprint).

The `branch:` check exists because the runner honours `branch:` from `00-missao.md` and from
nowhere else. The session writes the name back and commits both files; a `10-ticket.md` that
declares a branch nobody copied over means every later phase runs on whatever branch the human is
standing on. `branch:` absent from `10-ticket.md` passes — that is every mission planned before the
field existed.

### EXEC — one session per increment

Every new `sdd approve` commits an anchor receipt. Plans marked `plan_anchors: v1`
require the local anchor block. A draft without the marker still needs the block
when its verified context cites local file lines. A draft without local line
references can carry an empty receipt.
Before opening the first EXEC session, the runner compares each approved line against the
current checkout, including local edits. A missing or changed line stops the session before
launch. The diagnostic shows the approved line number and short, printable excerpts drawn from
the approved Git object when their content is suitable for logs. It uses fingerprints for
unapproved or sensitive content and identifies the end of a file explicitly. It reports a new
line number when the original appears exactly once elsewhere in the file. Commit an intended
source change first, or restore the source if the edit was unintended. After repairing a
reference, refresh any required independent reading and confirm the revised plan with
`sdd approve --renew <mission>` for human approval. Use `sdd plan-anchors <mission>` for
`auto` and commit the refreshed receipt. After the first session starts, later increments
can change the files that the plan authorized. Previously approved plans keep their route.


**Passes when:** every row of `checkpoint.md` is `done`; each `done` has a hash that really exists
in the `git log` and is reachable from HEAD; `TEST_CMD` exits 0; and `20-handoff-exec.md` exists.
With `ADR_CHECK=block` it re-reads the mission's `adr:`, and what it asks for is **drift**: PLAN
already refused an undecided one, so what reaches here is a mission whose ADR was on disk when the
human approved the plan. This asks whether it still is — an ADR deleted or renamed after approval
stops the line instead of leaving the pipeline building against a decision that no longer exists.

**A `TEST_CMD` that did not run is not a red suite.** Exit 126 or 127 is the shell saying the
command could not start (no execute bit, no such file), and a linked worktree is born without the
ignored paths a command often names (`.venv`, `node_modules`). Since
`20261121-l3-gates-do-fim-da-linha` the reason says `TEST_CMD did not run (rc <rc>: <line>)`, with
the line of the log that says so (the English `No such file or directory`, `not found` or
`Permission denied`, or else the last non-empty line, since the shell translates its message), and
never cites the log: the log name changes every run, and a stable reason is what lets the second
lap over the same tree stop as `no-work` before it buys a session. It comes before the dirty-tree
sentence, which would be false for it, and over a clean tree it is the reason. Over a dirty tree it
still arms the dirty-tree stop: "did not run" is read from a log of one line, which a silent first
step followed by a missing command leaves too, so the reason says
`TEST_CMD did not run (rc <rc>: <line>), or stopped at its first step, over a DIRTY working tree`
and no session opens over the uncommitted changes. Two exits 126/127 are not that one: a log with more than one non-empty
line printed output before the shell's message, so the suite started — over a clean tree it says
so, and over a dirty tree the dirty-tree stop answers, since that suite ran against the tree; and
a log with no line at all carries no shell message, so it reads `TEST_CMD failed`, citing its log.
One definition (`test_cmd_red_why`) writes these reasons for `gate_EXEC`, `gate_QA` and
`gate_REVIEW`; any other non-zero exit still reads `TEST_CMD failed`.

**Jidoka:** any `blocked` increment escalates **on the spot** — no retry, no consuming the phase's
session budget. The executor marks `blocked` when the suite is red because of an earlier
increment. The reason is in the checkpoint's execution notes.

**Progress ≠ gate.** While increments remain, the gate failing is the **normal** case. The runner
tells the two apart by a state fingerprint (HEAD + artifacts + checkpoint hash): it changed ⇒ the
session moved forward, carry on; it did not change ⇒ the session did nothing, gets one retry with
the gate reason in the prompt and, if it still does not move, becomes `BLOCKED`.

⚠️ The fingerprint answers *did this session write anything*, which is enough to decide the retry
and **not** enough to grade the phase: a session that wrote and closed nothing looks exactly like
one that closed an increment. Since `20260829-o-incremento-que-andou` the ledger carries the
sharper fact — `pending_before`, photographed by `cmd_run`/`cmd_retry` before the session, and
`pending_after`, published by `gate_EXEC` after its validation — so a session that made the
increment move reads `advanced` even though its gate refused, which is what this paragraph says
the normal case is. Until then the judge read the pipeline's designed loop as waste: 46 of the 72
EXEC sessions in the real ledger. Field contract in [the autonomy ledger](#the-autonomy-ledger).

### QA — three sub-steps, one phase

The phase is **three sessions**, and the current sub-step is **derived from the artifacts**
(`qa_substep`), never from a counter:

| Sub-step | Who drives | When | Delivers |
|---|---|---|---|
| `QA:plan` | `/qa-report` skill (no kit agent) | there is no charter in `<QA_DOCS_PATH>/charters/` | charters, personas, journeys |
| `QA:exec` | `/qa-execution` skill (no kit agent) | there is a charter, but no `closed` report **of this mission** — or the mission's report was not rewritten after a done `F<n>` (the retest) | dated report + bug registry |
| `QA:close` | `sdd-qa` agent | report **of this mission** `closed` — or a project with no interface, or the plan declares `qa: skipped` | browser journey specs, fix increments, verified offline retests, `30-handoff-qa.md` |

The skills own `docs/qa/` on the interface route. A project with neither `E2E_CMD` nor `APP_URL`
goes straight to `QA:close`. It uses the existing registry when the fix names a bug.

The QA hat writes a failing browser journey spec in `E2E_DIR` when the journey itself is defective.
For a fixable logic defect, even when found through a browser, QA opens an `F<n>` with a
reproduction and the executor writes the regression in the `TEST_CMD` suite. The increment names
the BUG record when one exists, or the matching `F<n>` entry in `30-handoff-qa.md` with the
command, input, observed result and expected result. A finding without a BUG record can use the
handoff in either QA route. The Check covers both the regression and the affected journey.
After the fix, `QA:exec` retests from the named reproduction and updates the browser report.
On the terminal route, `QA:close` runs the regression Check and repeats the affected journey.
It records the tested SHA and result in the handoff. When both pass and a done `F<n>` names an
existing open technical bug, `sdd-qa` records the retest and marks that bug `verified` (§ 4 of the
QA agent). The gate also evaluates the configured test suite.

**Passes when:** `30-handoff-qa.md` exists and (`status: skipped` **or** `status: done` and all of the
conditions). `status: blocked` stops the line (`handoff-blocked`) before the TL;DR length check.
Unknown status values and missing status lines are refused by name. The conditions:

- **the handoff is fresh** (ADR 0018 §2), on both paths: no done `F<n>` after which
  `30-handoff-qa.md` was not rewritten — rewritten meaning bytes no version had up to the fix,
  brought by a commit that is not a merge (`qa_fix_ahead_of`, the same reader the retest route
  uses). A handoff from before the fix says the fix is pending, and the DOCS phase and the PR
  body read it. A completed review correction follows the
  [review revalidation rule](#review-corrections-and-qa-evidence) below;

- **the evidence of the journey walked**, which takes two forms depending on the project:
  - **with an interface** (`E2E_CMD` or `APP_URL` set) — the most recent report **the mission
    branch added** to `<QA_DOCS_PATH>/reports/` (in its own commits, `HEAD --not` the local and the
    remote `DEFAULT_BRANCH`, or new in the tree) is `**Status:** closed` and no row of the session
    matrix is still `Pending`. Three facts decide ownership: the commits are the mission's only when
    no copy of the base has them (a base pulled into the branch brings no report along); a path the
    merge-base's tree already has is never new (an edit, a revert, a `git rm --cached` of another
    mission's report grant nothing); and a rename carries ownership only from a report the mission
    already owned, replayed parents first. The commits are read with plumbing, which the display
    config does not reach, and both reads pin the rename limit. With **nothing to measure against**
    (no base ref, no merge-base, or HEAD has nothing the base lacks: a mission on the base branch, or
    one already merged, upstream included) the gate reads the most recent report in the tree, as
    before. A report another mission added upstream after the fork, brought in by checkout, squash
    or cherry-pick, is new to the merge-base; it counts only when the newest commit of the base tip
    that added it moves this mission's `checkpoint.md` or `checkpoint-notas.md`
    ([ADR 0015 §3](adr/0015-the-stamp-is-not-headless.md)) **and** leaves each of those files as a
    blob one of the mission's own commits wrote (`rev-list HEAD --not <base refs>`;
    [ADR 0016 §1](adr/0016-the-mission-checkpoint-and-the-kit-worktree.md), #225). Declared residue:
    it fails open when another mission writes this checkpoint byte for byte as a version the branch
    committed, and fails closed — visibly — when the squash's blob came from a merge commit of the
    branch or a forge edit never fetched. One
    function (`mission_qa_report`) answers for this anchor and for `qa_substep`, so the sub-step and
    the gate never disagree about which file is the mission's — the charter stays out, because it is
    durable doc that crosses cycles ([ADR 0013](adr/0013-o-relatorio-da-missao-e-o-texto-proposto.md));
  - **without an interface** (neither `E2E_CMD` nor `APP_URL`) — the `gate:` field of
    `30-handoff-qa.md` itself is filled in, and filled in means past the same `placeholder()` that
    `gate_REVIEW` applies: the template's `<…>` and the fill-in words are refused, one definition for
    both gates. Here the `qa-report`/`qa-execution` skills did not run
    as part of the phase, so demanding their dated report would require an artifact nobody
    produces, and the gate would be unsatisfiable precisely in the case where QA did the work and
    **found** something.
    ⚠️ **That is about what the gate DEMANDS, never about what may exist on disk.** A human can run
    `/qa-report` by hand and commit a `docs/qa/` tree in a project with no interface too. One did,
    on 2026-08-19, and an `sdd-qa` session read the older wording as licence and deleted it
    (`9f84cbc`). The offline path preserves that tree and records verified retests for linked
    technical bugs. The report stays optional. Anchor 3 below applies to both paths;
- no file in `<QA_DOCS_PATH>/bugs/` has a `**Status:** open` **that an agent could close** (true in
  both cases). Since `20260826-o-laco-da-qa` the anchor reads a second field of the same file,
  `- **Closable by:**`: `agent` blocks, `human` and `deferred` do not, and **absent blocks**. Absent
  is the fail-safe and not an oversight — every bug file written before the field existed lacks it,
  so a permissive default would switch this anchor off for a whole legacy registry in one step. The
  genre is read from the FIELD, not from wherever the words happen to appear in the body — the
  first `Closable by:` in the header block that opens with `Status:`, outside any fence — and
  matched as a whole lowercase word: `humano`, `humans`, `Human` and `deferredly` all read as
  absent, and block. `deferred` counts only with the human's decision written in the bug's body
  (#232): a level-2 heading opening with the ASCII prefix `## Decis` — `## Decision`, `## Decisao`
  and the tilde spelling — outside any fence, whose section carries a date (`YYYY-MM-DD`, on the heading line or under it, before the next level-2 heading; Codex review of PR #237). The plurals — `## Decisions for a Human` and the
  pt-BR `## Decisoes …`, with or without its tilde — are questions still open and do not count. Without the section the bug counts as `agent`: it
  blocks, and the reason names it (`… with no dated '## Decision' section in the body count as agent`);
- `TEST_CMD` exits 0 and `E2E_CMD` exits 0 (when set). When the e2e is red the runner asks the app
  (`app_probe`): nothing listening at `APP_URL`, or a 2xx page that does not carry `APP_EXPECT` — another
  product on the same port — stops the line as `app-down` (see the `kind` column), because no session
  may start or stop an environment. `sdd preflight` asks the same question before a mission starts.
  When the app answers, the reason also says, for each red case of the Playwright `N failed` block
  (up to five, keyed `<file>:<line>`), how many of the earlier `gate-qa-e2e-*.log` of this repo (the
  50 newest, every mission, this mission's own earlier runs included) had that `<file>:<line>` in
  their own failed block: `… already failed in 2 of the last 3 e2e gate logs`, or `never failed …`.
  It is a location match, not a cause: the test at that line may have been rewritten since, and
  whether the failure is the mission's stays the QA's call. The case line is read with or without
  the `[<project>] › ` prefix, which Playwright writes only for a named project. No failed block,
  another runner's format or no earlier log adds nothing (`e2e_red_history`).

`wont-fix` and `invalid` do **not** block: they are a recorded human decision, not a pending
defect. Neither does an `open` bug marked `Closable by: human`, or `Closable by: deferred` with the
decision written in its body. Before genre triage, a product decision held the phase for 7 of
12 QA sessions in `20260825-frete-cif-fob` (US$ 73,32 of US$ 144,88). The `sdd-qa` agent owns genre
triage on both routes. For verified retests, `qa-execution` updates `Status:` on the interface
route and `sdd-qa` updates linked bugs on the offline route (`agents/sdd-qa.md` § 4).

`deferred` is the third value, added by [ADR 0009](adr/0009-the-genre-gains-deferred-and-hats-gain-project-exceptions.md)
as an **amendment** to 0006 rather than a widening of this anchor's scope. `human` and `deferred`
answer two different questions: `human` is *who **can** close this* — nobody in this pipeline, the
fix waits on a policy, a person or an external system. `deferred` is *who **pays*** — an agent can,
and this mission will not, because a human decided so. Before it existed, `human` was the only
value that did not block, so it became the hiding place for the other question: measured on SQ-129,
where four decided bugs were marked `human`, a footer convention was invented to remember to change
them back, and the change back became a manual increment of the next mission.

The difference that makes `deferred` safe to have is **visibility**. `human` passes silently;
`deferred` passes **loudly** — the gate's own passing reason carries
`N deferred (visible, not blocking): BUG-a, BUG-b` on every evaluation, so `sdd status` says it
every time anybody asks — on **both** of the gate's passing branches, the one that read a dated
report and the one that read a journey walked without a browser interface. The registry is durable
across missions while a repo's `E2E_CMD` is not, so a repo with no interface can hold deferred bugs
too, and it is the repo with no other channel to hear about them.
That is the answer to the objection ADR 0006 raised when it refused to
narrow this anchor: debt that stops blocking must not stop being seen. The return from `deferred`
to `agent` is still a human's move, and it is no longer a silent one.

`sdd install` seeds `- **Closable by:** agent <!-- agent | human | deferred -->` into
`<QA_DOCS_PATH>/templates/bug.md`, below its `Status:` line, and `sdd preflight` fails when the
template lacks it. Without that, the field reaches disk only when `sdd-qa` marks a file by hand —
and in a fresh target every bug the skills write is born blocking, with a QA lap paid before anyone
works out why.

`qa: skipped` is a legitimate and expected answer: a diff with no user-visible change (refactor,
types, build, docs) has no journey to walk. Inventing a journey just to "have QA" is waste.

Who declares it and who confirms it (ADR 0018 §1): when the grill decides QA does not apply in a
project with an interface, `sdd-planner` writes `qa: skipped` in the frontmatter of `00-missao.md`
and the justification in the grill decisions. Only that literal changes the route: `qa_substep`
sends the phase straight to `QA:close`, and `sdd-qa` confirms the declaration against the real
diff. A change that reaches the user receives `status: blocked`, the files and the recovery
instructions. In the target repository, take `<sha>` from `git rev-parse HEAD` and use
`git mv --` to move `30-handoff-qa.md` to `29-qa-refutada-<sha>.md` in the same mission
directory. If the destination exists or the move fails, stop before editing the declaration.
After the move, remove `qa: skipped` from `00-missao.md`, commit both changes together
and run `sdd run <mission>`. The archive carries the blocked verdict and its findings into
the PR. Boot and census use the active handoff. The new QA verdict goes in `30-handoff-qa.md`.
In a checkout with older installed hats, run `sdd install --force` with authorization before
using the revised QA and publisher instructions. A diff with no user-facing change receives
`status: skipped`.

#### Review corrections and QA evidence

The QA closer records the assessed commit in `qa_tested_head`. After a done `R<n>`, the runner
compares the assessed tree with the current candidate. Changes restricted to this mission's handoff
folder can keep the existing verdict. A change beyond that folder reopens QA when the evidence is stale.
The comparison also covers later commits made after a successful retest and close.
A plan that declares `qa: skipped`, or a project without an interface, returns to `QA:close` to
reassess the verdict. With an active journey, `QA:exec` retests the affected journeys and updates
the mission's report before `QA:close` records the new verdict. The report supplies its own proof
of freshness, independently of the closing handoff.

### REVIEW — Grade A where a sensor exists, B tolerated on prose

**The round finds; the EXEC phase fixes.** Since `20260901-o-revisor-so-acha` `sdd-reviewer` is
read-only over the code. A dispensable LOW that preserves the criterion grade stays in the round
report, with the location, criterion and the reason that the grade and disposition hold. A LOW
of form belongs in `Deferred (form)`. The reviewer grades behavior findings by the Documentation
criteria and routes prose-only findings below A to `TODO_FILE`.

Put each required CRITICAL/HIGH fix in its own `R<n>` and group required cheap MEDIUM/LOW fixes
in one batch, with one Check per finding. A functional acceptance criterion can require a fix
with grade A. Route expensive or real out-of-scope findings to `TODO_FILE` and decisions that
need a human to the report's decisions section. The session commits the round report, the
checkpoint and `TODO_FILE` as applicable. A finding already open gains an entry on its `RECURRED`
line (`templates/todo.md`). An item already decided goes to the human.

Before grading any round, including a delta, the reviewer inspects the mission's checkpoint cells
and runs the kit's `tests/check-checkpoint.sh --green <checkpoint> --review <mission>` on the head
under review. The sensor validates the table and considers only `done` Checks. On a full review
it executes them all. On a delta it consults `sdd review-base` and reuses a green result only
when the reviewer has confirmed the complete input set and passed `--verified-inputs <head>:<ids>`
for that exact head. The declaration supplies the inputs to measure. Every committed passage must still match the
original execution. An altered input, an incomplete chain or an uncertain identity makes the
Check run from the checkpoint repository's root. If inspection cannot confirm an opt-in
declaration, use `--green <checkpoint>` to explicitly run every completed Check. Status, phase
derivation and static checkpoint scans execute no cells.

`--green` and `--red` run the Checks of a kit mission side by side, and so does `tests/run-all.sh`
with its steps. `tests/pool.sh` decides how many: a third of the cores, six at most, counted across
every suite and replay on the machine, and one at a time (it says so) when memory or disk is short.
The verdicts, their order, the evidence records and the exit code are those of the serial run.
`SDD_TEST_JOBS=<n>` sets the number, and `SDD_TEST_JOBS=1` is the serial run. The Checks of any other
project run one at a time unless that variable asks for more, because they may share a database, a
port or a build folder. A Check that writes to the tree is refused beside others, and where two
Checks share a sensor (below) even with one slot: see [failure modes](failure-modes.md#the-checks-or-the-suite-end-red-only-when-they-run-side-by-side).

`--green` also runs a sensor once for all the Checks that start with it, and names them: `one run of
tests/check-worker.sh answers I3, I5`. This holds inside one call, over a tree with nothing
uncommitted, and for cells that open with `<letter>=$(bash tests/check-<name>.sh)`, with or without
`2>&1` or `2>/dev/null`, followed by `;` or `&&`. Each cell still reads the whole output and the exit
code by itself. The other cells run whole, and so does one that names the same sensor twice, because
it compares two runs. A test that fails only now and then has fewer chances to show in one replay.
`SDD_TEST_JOBS=1` gives every Check a run of its own.

The sensor compares normalized stdout. A mismatch names the increment, expected and observed
output, and command rc. No `done` row means no measurement (rc 93). The reviewer records the
command, SHA, decision and reason for each Check, and preserves the sensor's evidence block
with the original execution identified on reuse. The reviewer records the suite result even
when a Check diverges. It can reuse a verified full run offered by the producer of the current
invocation. When proof is missing or fails verification, the reviewer runs the configured suite
in full. See [suite evidence verification](#review-suite-evidence). The executor fixes reported
drift or demonstrates in the `R<n>` commit that an updated expectation still proves the original property. The worker
runs `TEST_CMD` independently for `local/ci` on the published PR head.
For missions declaring `risk_links: v1`, the reviewer also compares every linked mitigation
with the assertions in its Check. Report inadequate coverage as a finding even if the link
passed the structural validator.

**`status: blocked` on the newest round stops the line** (`handoff-blocked`, rc 3, since
`20261121-l3-gates-do-fim-da-linha`), read before the TL;DR cap and the grades, with a reason that
opens with the round's name (`40-review-r<N>.md: status: blocked`). The word means a round that could
not be done or that waits for a human decision — never a round with findings, which is `done` with
its real grades (`templates/review.md`, `agents/sdd-reviewer.md` § 4). Only `blocked` is read; any
other value passes as before. A preexisting block stops the run before the review ceiling.
With the block cleared, the ceiling can still cause `budget-exhausted` or draft publication under `PUBLISH_ON_REVIEW_BLOCKED=draft`.

**From the second round on, the round reviews the delta (ADR 0023).** Each round writes the
`git rev-parse HEAD` it read as `reviewed_head:`, and `gate_REVIEW` refuses a value that is no
commit, one the `HEAD` does not carry, code changed between it and the round's commit, or a range
`git diff` cannot list (fail closed); a round without the key passes, as the older ones did. Code committed **after** the round reopens REVIEW (ADR 0024, decision 4): `review_later_code_ok` reads `rev-list <the commit that added the round>..HEAD --not <the base refs>`, and the first path a commit touches outside the `writes:` of the REVIEW and DOCS hats refuses, naming the path and the short sha; a merge of the base, a mission already in the base and a round without the key pass, and a `rev-list` or `diff-tree` that fails refuses. Declared limits: the DOCS `writes:` is admitted whole, and the resolution of a merge of the base is not read (`sdd-worker pr-ready` reads it). One function, `review_base_line`, reads the newest
round and answers `base=<sha> — <round> …` or `full — <reason>`. The REVIEW boot prompt carries
that line, so the session invokes `/codereview:codereview base=<sha>`, because the argument limits
the skill and a sentence does not. `sdd review-base <mission>` prints the same line without running a
gate or the suite, and without writing the index: it takes no lock, so its `git status` runs with
`GIT_OPTIONAL_LOCKS=0`. No earlier round, a `git status` that cannot say whether the round is
committed, a round git does not carry, no key, a wrong key or a merge after it makes the round full,
and the prompt says why. In a delta round, a finding in code the delta did not touch goes to the
`TODO_FILE`, never to an `R<n>`.

The delta boot also lists the full SHAs in the interval that are absent from the Commit cells of
completed `R<n>` rows. The runner resolves abbreviated cells through Git. The reviewer checks the
listed commits for workflow artifacts, intermediate changes in a fix, and changes to the reviewed
scope. The next round compares root causes, verified fixes, and comparable scope alongside grades.
A distinct finding can need another round at the same grade. A stop cites the persistent finding,
a regression reproduced in comparable scope, or the decision that prevents reassessment.

Nothing in the runner had to learn about the prefix. `current_phase()` walks
`PLAN TICKET EXEC QA REVIEW DOCS PR` and returns the first red gate, so a pending `R<n>` fails
`gate_EXEC` two phases before `gate_REVIEW` is read, `sdd-executor` closes it in TDD with a context
of its own, and the next round re-grades **without** having written the fix. It is the QA⇄EXEC loop
one phase later, and the `F<n>` of `20260829-o-incremento-que-andou` had already proved the route.

Two things were bought with that split, and only one of them is money. The reviewer used to grade
its own fixes — an `A` on r1 was the same session certifying its own work — and now the grade comes
from a round that did not write the patch. The money: while review and fix shared a session, 70–95%
of a round's cache-read was spent **after** the first edit (the whole review's exploration re-sent
every turn, and cache-read grows with turns², corr 0.94), and REVIEW was 38,9% of everything the
pipeline had ever spent — US$ 636,66 of US$ 1.635,48 over 27 sessions, more than EXEC's 92.

That figure is **dated 2026-09-01**, and the date is the point. This line and
`agents/sdd-reviewer.md` used to carry a higher share over a smaller total — the same gemba read a
few hours earlier in the same mission, internally consistent and simply older, because the ledger
grows under whoever is reading it. Both were true when written and neither said when; that is the
defect, and the fix is the date rather than a fresher number, which would rot the same way. The
older pair is not repeated here on purpose: the entry that exists to explain it is the one that
should carry it (`KAIZEN_LOG.md`, which also holds the reading this line is aligned to), and
`sdd autonomy --all-repos` recomputes today's.

Two readings change with it, both declared: **r1 grading `B` is the healthy round now**, not a
failure, and `REVIEW_MAX_ITER` counts rounds of **finding** — the normal mission uses two. The
`review loop` figure of `sdd autonomy --by-mission` is what measures the whole thing, REVIEW rows
plus the EXEC rows that come after the first one.

A REVIEW session that commits — or leaves dirty — a file outside its hat's `writes:` **stops the
line**: `HAT-CROSSED` in `.sdd/logs/<mission>/pipeline.log`, a `hat-crossed` row in the ledger after
the session's own row, rc 3, and the pager. The reviewer's `writes:` is the mission directory plus
`TODO_FILE` (principle 5) and, in the kit, `tests/health-baseline.txt`. A commit the session did
**not** make — one without its git label, see [the review scope guard](#the-review-scope-guard) —
stops the line too, as `foreign-commit`, and is never charged to the reviewer.

**Passes when:** the most recent `40-review-r<N>.md` carries the `### Overall Grade` section with
**A on every criterion**, except the rows named in `REVIEW_PROSE_CRITERIA` — `Documentation` and
`Overall`, graded on the mission's own prose — which pass at **`REVIEW_PROSE_MIN_GRADE`** (`B`) or
better; `TEST_CMD` exits 0; and the working tree is clean. The tolerated set is named positively,
so a row the config does not know (a renamed criterion, a typo) stays strict. Same table, same
`Rationale` rule, same ceiling.

The floor is L1 of the 2026-09-03 audit, and it is measured: `20260902-o-rascunho-legado-fala-cru`
spent four rounds and ~US$ 133 — 76% of the mission — with **zero functional findings**, every
round blocked on `Documentation = B`, because a prose fix writes new prose for the next round to
grade. A grade is a label the model writes; the gate keeps requiring A where the label has a sensor
behind it and stops buying rounds where it has only prose. A prose finding goes to `TODO_FILE`,
never to an `R<n>`.

Both the runner and the worker read one contiguous table under that heading. Blank lines or prose
may precede the table within the section. Once the table starts, the first non-table line ends
the read. Both require a row for each of the seven names in the template and for `Overall`, and
name any criteria missing from the table. A duplicate does not satisfy a different criterion.
A criterion graded `—` (not analysed) fails too: a partial review is not a review.

The gate reads the `Rationale` column as well, and a placeholder there fails the round: an empty
cell, the whole cell between angle brackets (the shape `templates/review.md` ships), a cell that is
nothing but punctuation (`-`, `?`, `...`, `…`), or one of the fill-in words `PREENCHER` / `TODO` /
`TBD` / `FIXME` / `XXX` / `WIP` / `FILL ME`. For two missions it read the `Grade` column and nothing
else, so `A` on every row with `PREENCHER` on every justification bought a green gate —
`docs/handoffs/20260818-lote-facil/40-review-r1.md:8` records exactly that in its own `gate:` field.

The fill-in words are matched as **words**, not as spellings: `TODO:`, `TBD.` and `FILL ME` are the
same claim as the bare ones, and comparing whole cells by equality let a single keystroke buy the
`A`. Punctuation is never the offence on its own — a real sentence that ends in a full stop is a
real sentence. The skill's terse rationales `clean`, `n/a` and `—` are not placeholders either.

The same rule covers the `gate:` frontmatter field — the other half of the seal — when the key is
**present**, whatever its value: written and left blank fails exactly like `<…>` does, and absent is
left alone (6 of the 30 rounds on disk here predate the field, and refusing them would rewrite
history instead of measuring this round). Present-and-blank was itself a hole for two commits,
because the reader that fetches the value cannot tell it from a key that was never written.

The round report starts from [`templates/review.md`](../templates/review.md). Until
`20260818-lote-facil` this was the one artifact in the kit with a gate and no template, and two
independent rounds derived the heading as `## Overall Grade` and collected `NO-TABLE` — the gate
reads the literal `^###[[:space:]]+Overall Grade`. `tests/check-templates.sh` derives its
assertions from that same regex rather than restating it.

The find→`R<n>`→fix→re-review loop happens **across** sessions: the round ends when the report is
committed, EXEC closes the increments, and the runner opens a fresh round. The default
`REVIEW_MAX_ITER=0` relies on the gate, progress checks and budgets. A new report with the same
failing reason does not count as progress. A positive `REVIEW_MAX_ITER` caps the total across
invocations. On reaching that ceiling, the runner returns
`BLOCKED`, or a draft PR when `PUBLISH_ON_REVIEW_BLOCKED=draft` — one of the two places the runner
lowers its **own** bar instead of stopping, and it records the fact once per run
(`event:"degraded"`, kind `review-to-draft`, in the ledger's field reference below). The other is
`ADR_CHECK=warn`, which derives EXEC with the mission's `adr:` unsatisfied and writes one
`adr-check` row per run — the instrument of a migration rather than of a failure.

### DOCS — drift checklist

**Passes when:** `45-docs.md` exists with the drift checklist and **no pending item** in it. The
gate reads the `Status` COLUMN of the table, locating it by header position: every row must be
`✅`, `n/a` or a `⛔` with its proposed text, and anything else fails, quoted verbatim in the reason.
Every area touched by the diff gets `✅` with a commit hash or `n/a` with a concrete justification.

**`⛔` is a path the harness refused** ([ADR 0013](adr/0013-o-relatorio-da-missao-e-o-texto-proposto.md)).
Headless `claude -p` denies `Edit`/`Write` under `.claude/`, and `.claude/rules/**` is out of the
`sdd-docs` hat's `writes:` — so a session that routes around the refusal through Bash stops the line
as `hat-crossed`. The honest answer is the text to apply: the row reads `⛔`, and the section after a
line holding only `<!-- sdd:proposed -->`, outside a code fence (up to the next `## ` heading outside
one), **names the row's document** — the second
column — with the text under it. A `⛔` is a boundary, so one on a document the DOCS hat writes itself
(`README.md`, `docs/**`) is refused first — `.claude/` excepted, since the harness refuses it even
when `HAT_WRITES_EXTRA` puts a path of it in `writes:`. The gate checks that name row by row (a bare marker, or a proposal
for another file, fails with `no proposed text: <document>`) and passes out loud:
`drift checklist complete — N ⛔ row(s) wait for a human to apply the proposed text in the PR:
<documents>`. It proves each `⛔` has a proposal naming its document, never that the text is right;
`sdd-publisher` carries it into the PR's decisions-for-a-human checklist, and the human judges and
applies it there.

Reading the column, and not the whole file, is deliberate: an earlier version grepped the file for
the word `TODO` and failed every `45-docs.md` that named `TODO.md` — which is exactly what
`sdd-docs` is required to do.

**The `KAIZEN_LOG.md` entry the plan promised** ([ADR 0018 §4](adr/0018-the-qa-route-and-the-read-plan.md)).
Unless the frontmatter of `00-missao.md` declares the literal `kaizen_log: skipped` (decided with the
human in the grill; the K8 row of the checklist is prose and dispenses nothing), the mission branch
must add an **entry** of its own: a `## ` block of `KAIZEN_LOG.md` whose heading and one line citing
the mission's whole id are both new in the diff of each merge-base to the head of the mission. That
head is the branch `00-missao.md` declares, not the one you are on (ADR 0024, decision 5): read
from a later branch, K8 still measures the declared branch, and the refusal names it
(`the mission branch (<branch>) adds no …`); a declared branch that is gone, or already in the
base, is an empty range. The base already cites
every mission born of the kaizen loop, so a new citation in an old entry, a renamed heading, a
heading inside a code fence, a longer id that contains the mission's and a reverted entry do not
count. No base, or an empty range (the mission on the base, or merged), gives the answer of before.
The owner is `sdd-docs` (`KAIZEN_LOG.md` is in its `writes:`), or an EXEC increment that wrote it.

### PR — confirmed by `gh`, not by the file

The PR body identifies the latest reviewed SHA and any later DOCS prose outside that review.
Its review-scope section reports unavailable evidence when the publisher cannot verify the SHA or the diff.

**Passes when:** `50-pr.md` exists with `pr_url:` **and** `gh pr view <url>` confirms the PR
exists. A file claiming a PR that does not exist fails — and it is good that it does.

**The PR has to carry what the mission closed** (ADR 0024, since `20261121-l3-gates-do-fim-da-linha`).
The same `gh` call reads the state and the head (`--json url,state,headRefOid`); a url confirmed with
no readable state and sha is its own refusal (`could not read the head of PR …`), never "the head
differs". An open or closed PR whose `headRefOid` is not `mission_tip` — `HEAD` when no branch is
declared or `HEAD` is on it, else the local or the `origin` ref of the declared branch, else nothing
and no comparison — is refused with both shas and `git push` as the way out. A `verified_head:` in
`50-pr.md`, the sha the publisher ran step 2 on, is refused when it is no commit sha (7 to 64
lowercase hex, the rule of `reviewed_head:`: a ref such as `HEAD` would resolve to the head itself),
when the head does not carry it, or when a path outside `<HANDOFF_DIR>/<mission>/` changed between
it and the head — listed with `--no-renames`, so a file moved into the folder still shows the path
it left; a diff git cannot list refuses too; absent, it passes. The owner is `sdd-publisher`, who commits
`50-pr.md` alone in the mission folder and pushes it, and on a lap runs step 2 again and rewrites the
sha. A **merged** PR is not compared.

**Every publisher push has its own projected TODO proof** (ADR 0028). In the target repository,
the publisher first verifies that the checked-out branch matches the mission's `branch:` and is
not the base. It then fetches the configured base from `origin`, pins the base and mission-head commits,
and runs the trusted kit's `check-todo.sh --projected-merge` with those SHAs and the configured
`TODO_FILE`, normalizing leading `./` and trailing slashes. The backlog and anchor paths must
be regular files in the projected tree. Cite the regular target directly for a symlink alias,
which `--anchors` can follow inside the checkout. Every push uses the measured head SHA.
A failed fetch or an unavailable or invalid projection leaves a local blocked handoff with the
diagnostic. The handoff records the proof before the record commit without changing what
`verified_head:` means. The last pre-push result identifies the actual pair sent, including the
record commit. If the base advances afterward, the person merging repeats the projection on the new pair.

Publishing requires support for `git merge-tree --write-tree` (Git 2.38+).
`sdd preflight` checks the Git command's supported options and fails if this one is missing.
That check does not replace the projected TODO proof before each push.

**`status: blocked` in `50-pr.md` stops the line** (`handoff-blocked`, rc 3, since
`20261121-l3-gates-do-fim-da-linha`), read **before** the `pr_url:`. A blocked handoff need not name a PR.
Refusing it for a missing url bought a second publisher session. Use the recorded reason to fix
the cause before removing the `status:` line and running `sdd run` again. For a textual conflict,
merge the base into the mission branch with `git merge origin/<DEFAULT_BRANCH>` and resolve the
conflict there. Do not rebase: the checkpoint and handoffs cite commits `gate_EXEC` looks up in
`HEAD`'s history. If the projected TODO has an invalid anchor or a repeated number, fix the
reported item and let the publisher check the new pair. Present, the enum is read
positively (`done` or `blocked`, any other value refused by name); absent, it passes.

**When `45-docs.md` carries `⛔` rows, the PR body has to name each of their documents on a line
that carries `⛔`** — the template's checklist item, read with `gh pr view <url> --json state,body`;
a name elsewhere in the body (under "what changed") is not an item the human applies. `gate_DOCS`
proves the proposal exists on disk; this is what proves it reached the human. The owner is
`sdd-publisher`: a lap refused here edits the body through the REST PATCH
(`gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -F body=@<file>`; `gh pr edit` fails on gh 2.45 and
leaves the body as it was), never opens a second PR. A body
gh cannot read is its own refusal, and a **merged** PR is not read at all — a body edited after the
merge would derive a finished mission back to PR. The rows come from `docs_checklist_rows`, the same
reader `gate_DOCS` decides on (one `⛔` cell naming several documents is one row per document), so
the two gates cannot disagree about which documents are `⛔`.

**When the handoffs carry `- kit:` lines, the PR body has to carry at least as many** (since
`20261121-l3-gates-do-fim-da-linha`). A finding about the kit born in a target repo travels on a
`- kit:` line of the handoff, and the PR body is where the human who carries it across reads it.
`mission_kit_lines` counts the lines of `<HANDOFF_DIR>/<mission>/[0-9][0-9]-*.md` — minus
`00-missao.md`, `01-plano.md` and `50-pr.md` — that open with blanks and `- kit:`, outside any fence;
the template's example lives in a quote (`> - kit:`) and does not count. This includes any
`29-qa-refutada-*.md` preserved during QA recovery. The publisher copies each item and its
indented continuation lines. The gate counts only each marker outside fences. The PR body
counts `- kit:` and `- [ ] kit:` lines by the same rule, so an example in a code
block of the body pays for no finding; fewer is refused with both numbers and the REST PATCH as
the way out. A count, never the text. The body is read **once** for the `⛔` rows and the `kit:`
lines, and not at all when there is neither; a body gh cannot read says that neither was checked.
Same owner, `sdd-publisher`; a **merged** PR is not read — by the first call, and again when the
body's own answer says `MERGED` (the PR merged between the two calls).

**In a repo that owns a mutation catalogue there is one more requirement, and it is checked last:**
the key of the current **tracked** content of `bin/ tests/ templates/ config/ agents/` minus the
ratchet `tests/health-baseline.txt` (ADR 0014) has to be among the stamps, so registering a finding
no longer invalidates it; a root missing one of the five paths, or not a git checkout, has no key
(`no mutation stamp is possible for this tree: <reason>`). The stamps are a set of keys measured
green, one file per key in `<git-common-dir>/sdd-mutation/stamps/<key>`, whose first line is the key
and whose `measured:`, `root:` and `score:` lines are provenance for people (ADR 0021). The main
checkout and every linked worktree of the clone read and write that one directory, so a key stamped
in a mission's worktree opens `gate_PR` over the same content in the main checkout, and
`git worktree remove` keeps it. One
definition answers "was this key measured green?" (`mutation_stamp_valid`), and `gate_PR`, line 6 of
`sdd health --release` and the skip of `sdd health` all ask it. `sdd health` writes a key when the
catalogue comes back green, suite and score, over a key that did not move during the run; nothing
else writes it. Only the catalogue's own verdict over the key **removes** it: a census that
disagrees, a gap, a survivor or a TIMED-OUT mutant. A red fast suite (in a skip, or as the control of
a catalogue run), a missing or unparseable score line and a tree that moved while it ran write
and remove nothing (ADR 0021 §4). The refusal names its own remedy —
`no green mutation catalogue for this content — run 'sdd health'` — because a gate that stops the
line without naming the command sends the operator to run the fast suite, watch it go green, and
conclude the runner is lying.

The requirement is scoped by **artifact** (`tests/check-mutation.sh` exists under this root?) and
never by the identity of the repository, so a target repo never meets it: the PR, and the `⛔`
items when there are any. It is checked last so the likeliest message stays the one it already
was. And the gate never *runs* the catalogue — holding the working tree for twenty minutes inside a
gate is what made the REVIEW phase unsatisfiable headless, which is why the catalogue is opt-in in
the first place. It asks for the receipt instead. Why a stamp rather than CI, and what was
discarded, is [ADR 0004](adr/0004-mutation-catalogue-owner-stamp-not-ci.md).

**The stamp is not headless** (ADR 0015 §1). When the PR is open and the stamp is the only thing
`gate_PR` misses, `sdd run` stops with **rc 2** and opens no session — PLAN's stop, not an
escalation: no ledger row, no pager. No session can write the stamp, and the order that makes one
`sdd health` enough is the human's: every review bot on the PR, their fixes in one batch,
`./bin/sdd health` once, then `sdd run <mission>` again. The publisher no longer runs it; the PR
body carries that order. `gate_PR` publishes the case as a marker (`GATE_PR_STAMP_WHY`) so the
runner never reads it out of the prose. When the stamp is not merely absent but **impossible** — the
key itself is refused (`no mutation stamp is possible for this tree: …`) — a second marker
(`GATE_PR_STAMP_IMPOSSIBLE`, the kind: `missing`, `deleted`, `untracked`, `unreadable`) changes the
remedy: fix what the reason names first, then `./bin/sdd health` once, then `sdd run` again. The
review-bot order would send the human to a `sdd health` that refuses this tree in other words (#228). `sdd retry PR` has no such stop — it is the human's hand.

## The mission's branch

`branch:` in `00-missao.md` was decorative until `ensure_mission_branch()`. The runner now reads it
**before the first gate** of every `sdd run` and every `sdd retry` — and, since 2026-10-02 (#156),
in `sdd approve` right after the `y` and before anything is written, so the approval commit (the
whole mission directory) lands on the mission's branch and never on the base — and puts the
pipeline on the branch the plan declares:

| `branch:` | What the runner does |
|---|---|
| the `<…>` placeholder the template ships, or empty | with `JIRA_ENABLED=true`, nothing — the TICKET phase creates the branch and writes it back; **with JIRA off, `gate_PLAN` refuses the mission** (nothing would ever create the branch, and every phase would commit wherever you stand) |
| the branch you are already on | nothing |
| a branch that exists | `git checkout <name>` |
| a branch that does not exist | `git checkout -b <name>` **from the branch you are standing on** — the one the plan's own commit lives on |

A name starting with `-` is refused by the runner itself, before git sees it: `git checkout -f` is
a legal command that returns 0, switches to nothing and throws away every uncommitted change.
Everything else git refuses — a space, `..`, a dirty tree the checkout would overwrite — becomes a
`die` carrying git's own message. Before an existing destination is checked out, its
`00-missao.md` **and** `01-plano.md` must be byte-identical to the source. Source and post-checkout
hashes use `--no-filters`: clean filters and EOL conversion cannot hide drift against the stored
destination blobs. Both artifacts are checked again
after checkout before any intervention or session. Checkpoint, notes and handoffs may differ: they
are progress, not approved intent. A missing or stale approved artifact stops the line and names
both branches and every divergent file. All of it before a single session is spent; what to do
about each is in
[`docs/failure-modes.md`](failure-modes.md#the-runner-refused-to-switch-to-the-declared-branch).

The failure this closes was measured: in the SQ-97 pilot five phases committed into another PR's
branch — 16 commits over somebody else's work, ~US$ 45 of `rebase --onto` to undo. Committing on
the wrong branch is loud now in **all five doors that can end up committing** — `sdd run`,
`sdd retry`, `sdd approve`, `sdd kaizen` and `sdd preflight`. An ordinary `sdd run` skips the
base-branch warning when Jira is enabled, `branch:` is empty or still the placeholder, and
`10-ticket.md` does not exist yet. Claude approval in that case warns when you are off the base.
`sdd retry`, `sdd run --phase`, and `sdd run --budget-override` can write an intervention note on
the base before TICKET assigns the branch, so they still warn. The warning has one definition, so
sabotaging it silences all five at once and the suite dies. The two call sites added last
(`sdd retry` and `sdd approve`) carry a mutation of their own, because for those two the defect
was the missing call, not the missing warning.

The branch checkout **never runs in `--dry-run`**. A checkout changes the working tree, which the
projection promises not to touch (below).

**How the branch created by TICKET gets here.** With `JIRA_ENABLED=true` the `ticket` skill creates
the branch, and the name used to land in `10-ticket.md` alone — nothing copied it into the field
this function reads, so `branch:` stayed at the placeholder and the guard was a no-op on the exact
path it was written for. The TICKET **session** now writes it back into `00-missao.md` and commits
both files; `gate_TICKET` takes the half a gate can take, refusing a `10-ticket.md` whose `branch:`
is filled in while `00-missao.md` still carries the placeholder or declares another name. The write
is the session's and never the gate's: a gate that wrote would corrupt `moved`/`moved2`, the
fingerprints that tell "the session moved the disk" from "the session did nothing".

## Dry-run — the projection

`sdd run <mission> --dry-run` answers *"what happens if I run this?"* before spending tokens. It
walks the canonical order and prints **every** phase whose gate is unsatisfied, each with its
model, agent, session id, the full `claude` command and the boot prompt.

The shared turn rule, also delivered to KAIZEN, explains the Claude Code Bash wait limits
(120000 ms by default, 600000 ms at most). For commands that exceed a single call, it tells the
session to track its own process by PID, keep output and exit status in separate temporary files
outside the repo, and collect the result in the same turn. A process that dies without recording
its status is a failure. For authorized removals, the rule says to verify the resolved path and
pass it literally in a Bash call separate from Git operations. The harness permissions still apply.

**It projects the present, it does not simulate the future.** The projection lists the gates
unsatisfied **today**. It does not try to guess that the EXEC phase would satisfy its own gate and
unblock QA. That is a deliberate choice: honest information is worth more than complete but
possibly wrong information — and a pipeline simulation that gets it wrong is worse than no
simulation.

That is why the projection **cannot** use `current_phase()`. Since the dry-run changes nothing on
disk, the unsatisfied gate stays unsatisfied and `current_phase()` would return the same phase
forever — an infinite loop. It advances through a cursor of its own over the `$PHASES` list
(`next_pending_phase()`).

Three cases where the projection stops early, and is meant to:

| Situation | What comes out | Exit |
|---|---|---|
| `PLAN` pending | the interactive instruction for the human; no phase projected | 2 |
| a `blocked` increment in the checkpoint | the Jidoka, with the reason; no phase projected | 3 |
| `--phase <PHASE>` | only the phase asked for — `--phase` forces, it does not project | 0 |

A confusing detail of vocabulary: the projection prints the **sub-step** (`QA:close`), while
`--phase` takes the name of the **phase** (`QA`). Copying `QA:close` into `--phase` does not work —
the sub-step is derived from the artifacts, never chosen on the command line.

### What the dry-run touches, and what it does not

The easy sentence — "the dry-run touches nothing" — is false, and `--help` does not use it. The
real guarantee is narrower, and it is this:

- **it spends no session:** no `claude` is invoked;
- **it does not touch the mission artifacts:** nothing is written to `docs/handoffs/<mission>/`;
- **it does not switch branches:** `ensure_mission_branch()` returns before touching git in a
  projection — see [the mission's branch](#the-missions-branch) for what it does outside one. A
  checkout is a mutation of the working tree, which is the half the dry-run does promise, and it is
  the loudest state change the runner makes: leaving it out of this list would make the list read
  as complete while the one thing a human fears from a projection went unmentioned;
- **it does not write to the journal:** the guard lives inside `pipeline_log_line()`, not in the
  callers. Three paths log before any session (checkpoint `blocked`, budget blown, two sessions
  with no progress) and a fourth added tomorrow would be born with the defect again; a single
  guard makes "the projection does not write to the journal" true by construction;
- **but the gates do run for real:** working out which phases are pending requires evaluating the
  gates, and `gate_EXEC`/`gate_QA`/`gate_REVIEW` run `TEST_CMD`. That writes
  `.sdd/logs/<mission>/gate-*-test-<ts>.log` — gitignored, memoized per process in
  `run_check_cmd`, but real. Anyone expecting zero cost in a repo with a slow suite needs to know
  this.

## After the PR

The **merge is human**, and it is the pipeline's only unconditional human gate. The "Decisions for
a Human" accumulated by the phases arrive as a section of the PR: they inform the merge decision,
without ever having blocked the automation.

After the merge, run `sdd close <mission>` as shown by `sdd run`, `sdd status` and the PR body
when the pipeline is complete. Run it even without JIRA to return to the base branch and
fast-forward it. With JIRA enabled, it also closes the issue with an automatic summary (the
`/ticket close` skill, model `MODEL_TICKET`). It refuses to run outside the right place, and
each refusal is deliberate:

| Condition | What happens |
|---|---|
| `50-pr.md` with a `pr_url:` whose PR is not `MERGED` | error, checked **before** the JIRA fork: `sdd close` is **post-merge**, with or without JIRA |
| `JIRA_ENABLED=false` | not an error — reports "nothing to close in JIRA", comes home (below) and exits 0 |
| no `issue:` in `10-ticket.md` | error: the TICKET phase did not run, there is nothing to close |
| `acli` not on `PATH` (or `SDD_ACLI_BIN` pointing at nothing) | error, **before** any session: the command will not report a close it could not see |
| `acli` answering anything but a JSON array — expired auth, an unknown spelling | error, **before** any session, and it prints the query to run by hand |
| the issue is already `Done` | reports it and exits 0, spending **no** session |

The verdict is the **artifact and never the session's exit code**, in both directions. That rc is
shared between two branches — the session that closed the issue exits 0, and so does the session
that only *asked* whether to close it — so `sdd close` goes back to JIRA and looks, exactly as
`gate_PR` re-reads the live PR. A session that fell over after closing the issue closed it; a
session that exited 0 without closing anything did not. When the tool stops answering *between* the
two questions, the answer is `UNVERIFIED` and not "still open": both fall closed, but they send a
human to different logs.

After a verified close — or straight away when `JIRA_ENABLED=false`, since 2026-10-02 (#182) — the
command **comes home with the merge** (`close_return_home`, one definition for both arms): it checks out `DEFAULT_BRANCH`
(unless the tree is dirty — then it stays and says so), fetches its upstream (`timeout 30`,
`GIT_TERMINAL_PROMPT=0`) and `merge --ff-only`, including when the session was already on the base.
The line says whether the branch moved (`fast-forwarded to origin/main (<sha>)` or
`already up to date`), and it calls the mission branch "merged and spent" only when the merge check
above saw the PR `MERGED`: with no `pr_url` in `50-pr.md` nothing was asked, so it says the merge
was not verified instead. No upstream, no network, no `timeout(1)` (the fetch is skipped, never run
unbounded) or a diverged branch each leave the sha where it was and **warn** — the close already
succeeded, and nothing is forced. Before this the base stayed behind the PR just merged, and the
next mission was cut from it (SQ-145, SQ-146).

Back on a clean base, `sdd close` lists findings in `TODO_FILE` whose `RESOLVED by` hashes are
all proven. It ignores examples in fenced code and in inline code, which can span a wrapped line
but not a blank line between paragraphs. A malformed value outside code excludes the entire
finding. Each row shows the file, line, title and proof for each hash.
A hash must identify a unique commit object, not a ref with the same spelling.
The commit must be an ancestor of the base or, after a squash, of the locally available head of
this mission's PR that the command confirmed as `MERGED`. Without a verified PR or a local head,
only base ancestry counts. The command lists findings for review and never edits the file.

On that same clean base, if it confirmed the PR as `MERGED` and its URL ends in a number, the
command also lists tracked text lines that still say `PR #N open` or `PR #N aberto` for that PR.
It reports each file, line number and text, skips the handoff directory, and makes no edits.
Without a verified merge or a matching line, it prints no such list.

`sdd close` is the only invocation of `claude` outside `run_phase()` besides the two `sdd preflight`
probes — none of them runs a phase. It carries the kit guard anyway, for the reason below, and
the kit's read-only rule (see "Permissions").

## ADR traceability

Nothing here allocated an ADR id until 2026-09-17, and a convention is only as good as the last
person who followed it: a note declared "ADR 0030" for one decision the day before the real
`docs/adr/0030-…` was accepted for another. [ADR 0008](adr/0008-adr-ids-are-allocated-and-links-are-checked.md)
is the decision; this is how to use it.

**Allocation.** `sdd adr new` takes the highest regular ADR file number visible in
`ADR_DIR` on disk, in local and remote-tracking branches, or on disk in another worktree of the
same repository. It allocates the next number without filling gaps and reports the source when
the maximum comes from outside the checkout. The exclusive create protects the destination file
in that checkout. It does not serialize concurrent allocations across worktrees or see branches
only present on another machine. See [ADR 0025](adr/0025-ids-across-refs-and-the-second-proof-of-a-resolution.md).

**One grammar, two dialects.** The rule is a KEY on a line, never a section:
`^(- )?(\*\*)?(ADR|Spec)(\*\*)?:`. That reads `Spec: <path>` and `- **Spec**: <path>` the same
way, so a repo already writing either keeps writing it. The **id comes from the file name** —
`NNNN-slug.md` — because the two dialects disagree about the title (`# 0007 — x` here,
`# ADR 0007 — x` elsewhere) and agree about the name.

**One pair, both directions.** The mission's frontmatter carries `adr: <path | none>`; the ADR
carries `Spec: <path back to 00-missao.md>`. A spec in a SpecKit tree carries `**ADR**: <path>`
instead, and the ADR points back at the `spec.md`. One direction proves nothing: an `adr:` pointing
at a real file is satisfied by *every* real file.

**Two scopes.**

| Command | Reads | Absence of `adr:` |
|---|---|---|
| `sdd adr check --mission <m>` | that mission alone | **fails** — it is the mission being run, and "nobody decided" is the defect |
| `sdd adr check` | `ADR_DIR`, every mission, and `<SPEC_DIR>/*/spec.md` | **counted**, never failed |

The asymmetry is deliberate. Every mission already on disk predates the mechanism, so a repo scope
that failed on absence would be red on the day a repo installed the kit — and a check that is red
from the first run is a check people turn off.

**Three modes**, in `ADR_CHECK`: `off` asks nothing; `warn` derives the phase and leaves one
`degraded` row of kind `adr-check` per run; `block` makes `gate_PLAN` refuse an undecided `adr:`
and `gate_EXEC` refuse one that drifted. The refusal lands in PLAN because PLAN is the only phase
with a human in the room — see [the PLAN gate](#plan--the-only-one-the-runner-does-not-execute).

**A bare `ADR NNNN` is read by where it is written.** In `<SPEC_DIR>` it is a *claim* — that tree
carries `**ADR**:` lines — so a number with no file behind it fails. In a handoff it is *narrative*
and is counted. A plan legitimately cites decisions that are not its own.

### Recipe: a CI job in the target repo

The kit ships no workflow of its own — it has no `.github/` by decision (ADR 0004), and a reusable
workflow cannot cross owners with a private repository. What a target adds is thin:

```yaml
# .github/workflows/adr.yml — in the TARGET repo, not in the kit
name: adr
on: [pull_request]
jobs:
  adr:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: install the kit
        run: |
          git clone --depth 1 "$SDD_REPO" "$RUNNER_TEMP/sdd"
          echo "$RUNNER_TEMP/sdd/bin" >> "$GITHUB_PATH"
        env:
          SDD_REPO: ${{ secrets.SDD_REPO_URL }}   # or a PATH entry, if the kit is vendored
      - run: sdd adr check
```

`sdd adr check` needs no session, no token and no network — it reads files and exits 0, 1 or 2. Run
it under `ADR_CHECK=warn` first and let it be informational; move the repo to `block` once it is
quiet.

### Recipe: a SpecKit hook

A repo driving its specs through SpecKit already has `.specify/extensions.yml`, where every hook
takes a free `condition:`. Two entries put the check where the work happens:

```yaml
hooks:
  before_plan:
    - run: sdd adr check --mission "$SDD_MISSION" --phase plan
  before_implement:
    - run: sdd adr check --mission "$SDD_MISSION" --phase exec
```

`--phase` is what turns `TBD` from a note into a refusal, so `before_plan` is where a spec is made
to decide and `before_implement` is where drift is caught.

⚠️ **`--phase` is scoped to `--mission` and is refused without it** — only the mission scope reads
the phase, and a whole-repo report printed in answer to a question about a phase is the flag that
does nothing. So the hook has to name the mission: substitute whatever identifier the tree carries
for `$SDD_MISSION`. If SpecKit gives the hook no such identifier, drop these two entries and keep
the CI recipe above — running them without `--mission` fails the hook before it validates anything,
which is worse than not running it.

### Declared limits

- A **local** ADR namespace beside a spec (`specs/<NNN-slug>/adr/001-…`) is reached by neither
  scope. Unifying it or declaring it is the repo's decision, not the kit's.
- A tree that is not laid out as `<SPEC_DIR>/<dir>/spec.md` is not scanned — `docs/superpowers/`
  in this repo, for one.
- `sdd adr check` speaks text and an exit code; there is no `--json` until something needs more
  than the rc (`TODO.md`).

## The kit guard

The kit is not the target repo, and a session running a mission for some other repo has no business
editing it. Measured on 2026-08-25: an EXEC session whose mission was another repo entirely
committed a kit finding straight into the kit's `main`, leaving its test suite red and outside any
review — and the autonomy rows of that very run then stamped the sha of the commit the run had just
made, recording a kit version that existed only because the run created it.

Around every session that can commit — the two in `sdd run`'s loop, `sdd retry`, and `sdd close` —
the runner samples the kit's `HEAD` plus its working-tree state before and after. A divergence
outside the documentation exception gets one `warn` and one `KIT-TOUCHED` line in
`.sdd/logs/<mission>/pipeline.log`, naming both stamps.
Since #233 the working-tree sample is the dirty tree **by path and content** (`kit_guard_tree`: one
`XY path` plus the md5 of the file and, since the Codex reviews of PR #237, its executable bit, or a
symlink's target text — the entry as git stores it — and the path's index entry, mode and blob, so
a staged change under an `MM` path is seen too; read with `GIT_OPTIONAL_LOCKS=0`), not just "dirty or clean":
before it, a kit already dirty when the phase opened could be edited again — a new file, or the
same ` M` file once more — and the guard compared `dirty` with `dirty` and said nothing. The reason
now says **what changed**: `— what changed: commits: <up to five, %h %s>; paths: <new paths, (content
changed), (mode changed), (index changed), (no longer dirty)>`, appended after the sentence so the ledger's 200-character cut keeps
the admission and the terminal's `BLOCKED` line carries the whole clause. The price, accepted: a
human who keeps the kit dirty and saves a file in it while a target's phase runs stops that line.

[ADR 0031](adr/0031-kit-guard-external-docs-fast-forward.md) defines the documentation exception.
The runner checks one external fast-forward entry in the kit's reflog, equal verified dirty trees,
and changes confined to `docs/`, `TODO.md` and `tests/health-baseline.txt` throughout the new history.
A side-branch synchronization must match its second parent outside that list when the second parent
already belonged to the starting history. Before continuation, the runner rechecks the ref and
working tree. It records the phase and both full SHAs in the `KIT-DOCS-FF` journal line and the
terminal warning. The terminal retains the pair when the journal append fails. The guard refreshes
its samples when the advance is verified. A failed dirty-tree read still stops the run.

Since `20260903-a-fronteira-do-chapeu` it **stops the line**: an unproven difference arms `KIT_TOUCHED_WHY`,
and `hat_crossed_escalation` — the one door it shares with the hat guard below — turns it into rc 3
and a `kit-touched` ledger row after the session's own row. The cost is named on both sides: a human
editing the kit in another terminal while a mission runs is a real false positive, and now it
costs one more `sdd run` (the run stops, the human reads, the run resumes) — the price the spec's
D6 accepts for a guard that was furrowed in `2d28d13`. Both `kit-touched` rows of the real ledger
were that false positive (one a human commit, one an uncommitted edit), so the row's `gate_why` says
only what the runner measured — the kit moved during the phase — and that who moved it was not
measured (issue #139). Two things it deliberately
does not do: it stays quiet when the mission's own repo *is* the kit (a kit mission edits the kit
for a living, and a warning on every phase of it teaches its only reader to scroll past), and it
arms nothing during `--dry-run`, because a projection opens no session for a change to be
attributed to.

Where the finding itself should go — the handoff, never a commit into the kit — is in
[`../CLAUDE.md`](../CLAUDE.md) and in the executor's own instructions.

## The review scope guard

The same idea one phase further on, and the same shape. Since the REVIEW session stopped fixing
what it finds, the only thing that can say a round honoured that contract is a measurement: the
contract travels in a boot prompt, and a prompt is a request.

`hat_guard_check` runs after every session with a hat, at the same three sites where the old
`review_scope_check` warned the REVIEW alone — `sdd run`'s first pass, its inline retry, and `sdd
retry`. It diffs the `HEAD` the session opened against with the one it left behind **and** reads
`git status --porcelain --untracked-files=all` as a **delta** against the snapshot `hat_guard_arm`
took before the session opened — the human's own untracked file is never the hat's crossing, while
a session that commits it is caught by the diff half — and every path outside the hat's `writes:` (the
frontmatter globs of `agents/<hat>.md`, expanded, plus `HAT_WRITES_BASE`: `TODO_FILE` and
`tests/health-baseline.txt`) gets one `warn`, one `HAT-CROSSED` line in
`.sdd/logs/<mission>/pipeline.log` naming the files, and arms `HAT_CROSSED_WHY`.
`hat_crossed_escalation` reads that marker — and the kit guard's `KIT_TOUCHED_WHY` — at six
doors, always after the session's ledger row: `sdd run`'s first pass, its inline retry, `sdd retry`,
`sdd close`, and, since `20261121-l4-preflight-health-e-sensores`, the judge session of
`sdd kaizen` and its retry; rc 3, a `hat-crossed` (or `kit-touched`) row, and the pager. The judge
gets the hat guard and not the kit guard: it runs in the kit, and writing there is its job. Its
projection (`--dry-run`) arms nothing.

**Whose commit it is** (issue #51, [ADR 0012](adr/0012-o-commit-tem-dono.md)). The diff half used
to read the whole window, so a human committing from another shell into the same checkout while a
phase ran was charged to the hat. Every session now runs under `GIT_REFLOG_ACTION=sdd:<step>:<sid8>`
(the 8 hex are the session's log file id), so its commits, amends, checkouts and resets land in the
reflog of `HEAD` carrying its label (measured on git 2.43: `<label>`, `<label>: …`, and
`<label> (start|pick|finish): …` for a rebase). `hat_guard_arm` records the newest reflog entry, and
`hat_guard_check` reads the entries written after it: an entry with the session's **exact** label is
the session's; an entry without it is **foreign**. Attribution never widens the **net** diff of the
phase: only the paths of `<HEAD before>..<HEAD now>` are attributed — a path a round trip touched and
put back is nobody's — and a net path no foreign entry explains is the session's, so *whether* the
line stops is exactly what the range diff said, and the reflog only picks the kind. The session's
paths are checked against `writes:` as before. A foreign move that changed a path outside `writes:`
still **stops the line** — a `FOREIGN-COMMIT` line naming each move (short sha and subject), a
`FOREIGN-REMEDY` line, rc 3, a `foreign-commit` row and the pager — and the remedy is the one that
fits: nothing may commit into this checkout while a phase runs; let it end, then `sdd run` again.
Widening `writes:` or `HAT_WRITES_EXTRA` would not fix it. A session that strips its own label
changes the kind and not the stop. When the reflog cannot account for the move — no reflog, the
recorded entry no longer right below the new ones, `HEAD` moved with no new entry, no label — the
guard falls back to the range diff, and every path is the session's.
⚠️ Declared limits: a git that wrote a reflog message of its own instead of the label would make the
session's move read as foreign (the line still stops, only the kind is wrong — no command measured
on git 2.43 does); the status half still charges a concurrent writer's *uncommitted* file to the hat;
a target-repo hook that reads `GIT_REFLOG_ACTION` to detect a rebase would see one in every session
git call; and the kit guard does not read the label.
Trailing slashes are stripped off `HANDOFF_DIR` before that comparison, because the allowlist is a
glob matched against what `git diff --name-only --no-renames` prints. Both ends of a rename
are checked against that glob. Both snapshots of the working tree use the same mode so the guard
can compare staged moves with the pre-existing paths. The key arrives from your
`.sdd/config.sh` exactly as you typed it — `HANDOFF_DIR="docs/handoffs/"` would otherwise make
every healthy round warn about its own report. The other side of that same match is git's: the
diff is taken with `-c core.quotePath=false`, because with git's default a tracked path holding
one byte outside ASCII comes back C-quoted and octal-escaped —
`"docs/handoffs/<mission>/relat\303\263rio.md"` for a report named in a repo whose `OUTPUT_LANG`
is pt-BR — and a string opening with `"` matches no arm. That flag buys back the non-ASCII name
and not every name: a path carrying a double quote, a backslash or a control character is still
quoted by git and would still be counted as outside the mission directory. The
`tests/health-baseline.txt` arm is
**unconditional**: it exists for the kit's own repo, and a target repo that happens to carry that
path has a reviewer's edit to it waved through. That is the allowlist's one fail-open, and it is
written down here and in the function's header rather than left to be discovered.

### The project's own exception: `HAT_WRITES_EXTRA`

`writes:` is the **kit's** constant — what a hat owns wherever the kit is installed. The obligation
that crosses it is often the **target's**: the repo whose own rules say that adding an e2e spec also
revises the case floor in its CI workflow, or that a gotcha belongs in `.claude/napkin.md`. Before
the key existed there were two moves and both were wrong — let the run die, or widen the hat in the
kit for **every** project that installs it. The second is what happened: `796e334` put `PRODUCT.md`
into every project's `writes:`, which is a list that grows one name per project. Measured on the
pilot target in 2026-09-17: a QA session of 759 s / US$ 11,32 and a DOCS of 916 s / US$ 6,24 stopped
in `BLOCKED` doing exactly what their own repo asked.

```sh
# .sdd/config.sh — `;` between hats, `:` between a hat and its list, `,` between paths
HAT_WRITES_EXTRA="sdd-qa: .github/workflows/e2e-staging.yml; sdd-docs: .claude/napkin.md"
```

`hat_writes` sums those paths for the hat that names them and **no other** — one project's
declaration never widens the rest of the pipeline. `load_config` refuses the whole run, before a
session is spent, when the value names a hat the kit does not ship, a hat it then lists no path for
(`sdd-qa:` alone declares nothing, so it is refused rather than accepted in silence), or a path that
is not literal and repo-relative: no `..`, nothing absolute, and no metacharacter except a trailing `/**` on a directory
that is **named** (a lone `**` is refused). The whole value is **one line** — hats are separated by
`;`, and a newline is refused too, because the parser reads a single line and a two-line value used
to lose everything after the first with rc 0 and no warning. That strictness is not taste — the value lands in
`hat_path_allowed`'s `case "$f" in $g)`, a shell **glob**, so a metacharacter that slipped through
would widen a hat the way `ADR_DIR=*` once did when it built the pattern `*/**` (CWE-863, PR #45).

By **path** and not by directory, because the measured occurrences say so: `.claude/rules/**` and
`.claude/napkin.md` are different decisions. ⚠️ The `sdd-docs` hat no longer declares
`.claude/rules/**` (the headless harness refuses it, and the DOCS answer is a `⛔` with proposed text —
see the DOCS gate above); an entry giving it back reopens the Bash route around the refusal, and is
the project's call. A hat whose own `writes:` is empty already writes
anywhere (`sdd-executor`); an entry naming it is accepted and **ignored**, and `sdd preflight` says
so rather than leaving its author believing a declaration is in force. When the guard does stop the
line, a `HAT-REMEDY` line beside the `HAT-CROSSED` one names this key — the operator of those three
occurrences had no way to learn the exception exists, which is why the repair they reached for was
the hat in the kit. Full grammar and guard in [`../config/schema.md`](../config/schema.md); the
decision and what it discarded in [ADR 0009](adr/0009-the-genre-gains-deferred-and-hats-gain-project-exceptions.md).

It **warns and records; it does not stop the line** — a reviewer that edited a file has already
spent the money, and refusing the session would throw away the round report with it. It reads
commits and not the working tree, and it says nothing when the diff cannot be computed, because a
guard that accuses on a question it could not answer is a guard nobody reads. ⚠️ That world is
**narrower than a `commit --amend`** over the head the session started from: measured, the
rewritten `<before>` leaves the graph but stays readable in the object database, so `git diff`
exits 0 with the right list and the guard arms correctly. The diff only becomes uncomputable once
something has since dropped that object — `git gc --prune=now`, after which `git diff` exits 128
with `bad object`.

`grep -c HAT-CROSSED .sdd/logs/<mission>/pipeline.log` answering `0` is what a healthy
mission looks like — **and also what a mission looks like when the guard never ran.** That number
alone does not tell the two apart. Bash parses this script's function definitions once, as it reads
the file, so a `sdd run` process that predates this guard runs the `bin/sdd` it parsed at startup:
a mission whose own EXEC phase lands the guard is measured by a runner in which the guard does not
exist. It is how `20260901-o-revisor-so-acha`, the mission that added it, measured itself.

There is a **third** reading of that `0`, and the runner says it out loud rather than leaving you
to guess: a journal it cannot write. `pipeline_log_line()` no longer lets a failed write stop the
run — an unwritable `pipeline.log` used to kill the runner at the redirection, which made "warns
and records; does not stop the line" false for both guards at once — so the run carries on, the
`warn` still reaches your terminal, and the line is simply lost. The first time it happens you get
one warning naming the file, once per journal and not once per line — **and only that warning.**
The `2>/dev/null` stands to the left of the append in both journal writers, because bash applies
redirections left to right and the right-hand spelling let the shell's own complaint about the
failed write escape to an fd 2 nobody had redirected yet: the one-shot was true of the runner's
intent and false in the channel you actually read, one raw line per write. The sensor is regime 8
of the scope guard's block in `tests/check-autonomy.sh`, which breaks the journal **and** the
ledger in one world, so neither writer can be fixed alone.

What can be computed after the fact is the round's own diff, and that is the evidence to cite:

```bash
git -c core.quotePath=false diff --name-only --no-renames <the head the REVIEW session opened with> HEAD
```

Every path there outside `<HANDOFF_DIR>/<mission>/`, `TODO_FILE` and `tests/health-baseline.txt` is
what the guard would have warned about. Closing the window for real — having `sdd run` compare the
hash of `bin/sdd` at entry against the one on disk, and warn or stop — is a behaviour change that
can fail a healthy mission in flight, so it is a human decision and not a limit this guard can lift
by itself.

## Models per phase

Opus where there is judgement (EXEC, QA, REVIEW, DOCS), Sonnet where the task is mechanical (PR,
TICKET), Fable in interactive planning — declared as `model: fable` in the frontmatter of
`agents/sdd-planner.md`, and passed by `/sdd-plan` in the subagent call, which otherwise inherits
the model of the session that calls it. The cost exception is **explicit in the config**, never
silent — `MODEL_PUBLISH="sonnet"` is there to be read and challenged.

Effort follows the same map, one `EFFORT_<PHASE>` key per `MODEL_<PHASE>`. Empty (the default)
leaves it to the human's settings; a value becomes `--effort` for that phase. Either way the phase
no longer inherits an effort variable from the shell that launched it, and the value lands in the
journal as `effort=` — the stream does not carry it. Keys and accepted values in
[`config/schema.md`](../config/schema.md#effort-per-phase).

## Language

The kit is English. The **artifacts** of a mission follow `OUTPUT_LANG` from the target repo's
`.sdd/config.sh`, which the runner passes into the boot prompt of every phase; empty, and the
runner says nothing about language and each session follows what the existing artifacts use.

The contract never moves: file names, frontmatter keys, status tokens
(`pending|doing|done|blocked|auto|skipped`), the enums owned by the `qa-report`/`qa-execution`
skills, and the `### Overall Grade` criteria of `codereview` are English in every repo, because
the runner greps them. The kit's own surface is guarded by `tests/check-lang.sh`.

## Permissions

The runner passes `--permission-mode acceptEdits` **and** `--allowedTools "$ALLOWED_TOOLS"`
(default `Bash`). Both are necessary: `acceptEdits` auto-approves file edits, but **not** `Bash` —
without the allowlist the session cannot run the suite nor commit, and the EXEC phase becomes
unsatisfiable by construction. `bypassPermissions` is never the kit's default.

Since the 2026-09-03 spec every phase also gets **the hat's boundary**: `--disallowedTools` with
`HAT_DENY_BASE` (the tools no phase used in 43 measured sessions — cron, worktree, remote trigger,
web search…) plus the `disallowedTools:` line of the phase's `agents/<hat>.md` (tool **names**)
plus its `permissionsDeny:` line (permission **rules**, `Bash(git push:*)`).
Claude receives `--strict-mcp-config` and the selected STDIO
definitions when the hat requests authorized names. The Codex adapter
applies the same selection, and the role prompt allows only those servers.
Each catalog entry can name exported variables needed by the server.
[Operator authorization](../config/schema.md#operator-mcp-authorization)

A deny beats an allow, so `Bash` stays allowed while `Bash(git push:*)` is denied to every hat but the
publisher. `sdd run --dry-run` prints a `boundary:` line per phase with exactly what will be
passed; `tests/check-dry-run.sh` asserts it.

Since `20261020-a-sessao-le-o-que-o-boot-manda` (ADR 0019 §1) every phase session also gets **one
read-only rule**: `kit_template_rules` prints `Read(/$SDD_HOME/templates/**)` (two slashes in its
literal spelling, because the path starts with one), `kit_read_rules` hands it first, and
`run_phase` hands each line of `kit_read_rules` as an argument of its own right after the
`--allowedTools` value. One definition, `dir_read_rules`, builds the rules of every directory:
the templates' and each `READ_EXTRA` entry's. The boot prompt orders every phase to
start from those templates, and under `acceptEdits --allowedTools Bash` the harness denies a `Read`
outside the target repo — measured in Claude Code 2.1.296 and 2.1.304. The rule reads and does not
write: a `Write` in the same directory stayed denied. `--add-dir` is not used, because it lets the
session write the kit too. The dry-run prints the rule in each phase's argv, and
`tests/check-dry-run.sh` asserts it per block, along with the absence of `--add-dir`. `sdd close`
does not go through `run_phase`, so it reads the same function by hand and hands the same lines to
its session; `tests/check-gates.sh` asserts that argv the same way. The templates' path is held to
the grammar `READ_EXTRA` is held to (below): the harness reads the rule as a pattern, so a kit at
`/opt/sdd*` would grant `/opt/sdd-secret/templates/**` too. A kit whose path the grammar refuses gets
no templates rule in any session — closed, never widened —, and `sdd preflight` fails once, naming
the path, with the remedy (move the kit to a literal path) and no probe session;
`tests/check-preflight.sh` asserts the refusal, the probe's argv and the phases' projection.

The **project** adds its own after the templates' rule (ADR 0019 §2): each entry of `READ_EXTRA`
(`config/schema.md`), the directories of the skills its phases depend on, becomes the same
read-only rule, and an entry that is a symlink also gets its resolved target's rule, because the
harness checks both paths — when the target's own name passes the same grammar; a target that does
not gets no rule, and a read there is a `DENIED` line. `load_config` refuses an entry that is not a
literal absolute directory, before any session; the kit itself grants nothing beyond its templates.
`tests/check-dry-run.sh` asserts the rules per block, with and without the key, and
`tests/check-gates.sh` each refusal.
`sdd preflight` warns, with no session, about an entry this machine does not have and about a skill
it finds that no rule covers, naming the entry to add — or, when only the skill's symlink target is
uncovered because the grammar refuses the target's name, naming that target and the remedy (move or
rename it) instead, since no entry reaches it. Each skill is looked up by the form its phase
invokes it by: plain (`ticket`, `qa-report`, `qa-execution`) in the skills directories first, and
`codereview:codereview`, the REVIEW's, in the harness's registry (`installed_plugins.json`) and
never in a plain directory. A plugin skill is the copy whose `installPath` the registry records
under the plugin's own key (`<plugin>@<marketplace>`, never another plugin that ships a skill of the
same name), else a copy from the cache: for `codereview:codereview` only when the registry records no
install of the plugin, and only from the plugin's own tree
(`…/plugins/cache/<marketplace>/codereview/<version>/skills/codereview`; another plugin's
`skills/codereview` never counts); for a skill invoked plain, the first directory of its name, also
when no recorded install holds it. A warning about a directory under the cache names that file,
since the cache may hold more than one copy. For
`codereview:codereview`, a registry that records the plugin with no install holding the skill is a
broken install, warned by name with the registry, the `installPath` and the remedy (reinstall the
plugin), and never replaced by a copy from the cache. The registry has one reader,
`plugin_install_paths`, which `sdd health` shares for the grade table, so the two name one copy;
`tests/check-preflight.sh` asserts each, and `tests/check-health.sh` the table's side.
Since `20261121-l4-preflight-health-e-sensores` the same sentences are said at launch by
`sdd run` and `sdd retry`, before any gate or session (`phase_skills_check`, one definition, two
voices): a broken install, and a skill found where no rule covers it, **stop** the line with `die`,
naming the `READ_EXTRA` entry to add — the warning of the preflight had gone unread three times,
and a REVIEW cost US$ 5,61 with 3 of its 5 agents stalled on the denied reads. Under `--dry-run` they warn and the
projection goes on. A skill not found, and one whose target the grammar refuses, stay warnings: no
entry fixes either. What to do is in
[`docs/failure-modes.md`](failure-modes.md#sdd-run-stops-at-launch-sdd-stops-before-any-session).
The kit's own suite runs with `SDD_SKILLS_ROOT` at an empty directory (`tests/isolate-git.sh`), so
its fixture runs never meet the machine's skills.

The interactive planner checks its own session's skill list. It prefers the split
`grilling` and `domain-modeling` skills, uses `grill-with-docs` when the full pair is not
listed, and follows its written contract for any part left uncovered. Preflight reports
the same alternatives from Claude's existing probe init list, or from Codex's active
skill directories. Cache copies do not count. Missing planner skills are advisory and
do not change the requirements for other phases. If Claude's probe does not provide a
skill list, preflight does not claim to have measured planner skill availability.

No argv assertion says whether the **harness** honours the rule, so `sdd preflight` asks (ADR 0019
§3). Next to the `Bash` probe it opens a second session, isolated: `--setting-sources ""` (no
settings at all), cwd in a `mktemp -d`, the harness environment unset as `run_phase` unsets it, and
an `--allowedTools` that carries the lines of `kit_template_rules` and nothing else. `ALLOWED_TOOLS`
stays off it: a broad `Read` there would read the template by itself and turn the probe green over
an empty or broken rule. The `READ_EXTRA` rules stay off it for the same reason: an entry that
covers the kit (`$HOME`, with `$SDD_HOME` below it, which the grammar accepts) reads the template by
itself, and the probe certified a templates rule that was sabotaged or broken (the Codex P3 in the
fifth round on PR #315); the entries keep the warnings above, which read `kit_read_rules` whole. A
`kit_template_rules` that printed nothing fails by name, with no session.
A kit whose path the grammar refuses never reaches the probe: it is named once, above, and there is
no rule to measure. It asks for a `Read` of
`$SDD_HOME/templates/handoff.md` and reads the stream, never the answer: one jq names the outcome of
that `Read` once, and a `case` sends it to its arm. In precedence order: the template in the result
line's `permission_denials` (matched by path) fails the preflight, with the remedy; a `tool_result`
without `is_error` for that `Read` is `ok`; a `tool_result` with `is_error` and no denial naming the
path fails, with the first line of the error, since the phases will meet the same error (the
template missing or unreadable, or a harness that reports a refusal only in the `tool_result`); a
session that answered and never tried is a warning; and a stream with no init line and no result
line jq can read fails too, naming the first line of the session's stderr, because a CLI that
refuses one of this probe's flags exits before its init line while it answers the `Bash` probe. An
outcome the `case` does not know fails as well, so no stream goes unnamed and none lands in an arm
by elimination. When the
`Bash` probe got no answer either, that is one cause and one failure: the template probe only warns
that it measured nothing. The isolation is
the point: with the settings loaded, an `additionalDirectories` or a `Read(*)` on the operator's
machine reads the template with no rule at all, and the probe would be green over a rule that does
nothing. `tests/check-preflight.sh` asserts the verdict both ways, every outcome in worlds of its
own (the stream with no init and no result in four), the precedence in two worlds of two outcomes,
the default on a sabotaged copy of the kit, and the argv of that session, the templates' rule as
its whole `--allowedTools` under an `ALLOWED_TOOLS` that carries `Read` — and, under an entry that
covers the kit, with a stub that answers as the harness would, the real kit's probe reading and a
copy with a broken templates rule denied, while the phases carry the templates' rule and the entry's.
Both preflight probes are capped in money (`--max-budget-usd 1` each) and not in time.

⚠️ **Two keys for one list, and the split is measured (2026-09-06, Claude Code 2.1.263).** The
harness reads the agent file's `disallowedTools:` as tool names — the documented contract, names
plus `mcp__<server>` patterns — so a permission rule written there removes the tool **whole**:
`Bash(git push:*)` in the frontmatter booted every phase without a shell (three TICKET sessions,
US$ 3,39, `no-progress`). On 2.1.259 the file was ignored in `-p` sessions and the flag carried
everything, which is what let the rules sit in the wrong key for two missions. Names go in
`disallowedTools:` (the harness enforces them too); rules go in `permissionsDeny:`, a kit key no
harness reads; `hat_disallowed` joins both onto the flag, where a rule is a permission and keeps
`Bash`. `tests/check-hat.sh` R3/R4 refuse the two mix-ups.

`sdd preflight` proves this by firing a real headless session **as the executor hat**, under the
flags `run_phase` composes for it minus the read rules (the isolated probe above proves those), and
reading three artifacts: `Bash` on the stream's `init` line, the marker in a `tool_result` of a
`Bash` call (never in the answer, which a model can repeat without running anything — that is a
failure of its own, and a stream `jq` cannot read is a third one), and a numeric
`total_cost_usd` and `num_turns` on the `result` line — the
keys `run_phase`, `sdd census`, `sdd close` and the mission budget read, so a CLI that renamed one
is caught before a session is paid for blind. "claude answers" does not cover this failure mode, and neither did
a probe without `--agent` — it was green on the day every hat had no shell.
The same stream, paid already, answers two more questions (since
`20261121-l4-preflight-health-e-sensores`), both only over an `init` line: the hooks every phase
loads, one line per event with the count, the exit codes and the bytes they put into every
session's context, and a warning by name for a hook that exits non-zero or does not report
`success` (never a failure: exit 2 is how a hook blocks); and the `init` line's `.skills`, the
harness's own list, where a skill a phase of this config invokes and the list lacks fails the
preflight. The directory search above stays for the `READ_EXTRA` coverage.

## Costs and logs

Every session becomes a line in `.sdd/logs/<mission>/pipeline.log` (phase, agent, model, session
id, exit code, duration, cost in USD) and two files alongside it, in the same
`.sdd/logs/<mission>/`. Before it, every phase `sdd run` **derives** gets a line of its own —
`<ts>  PHASE  <X>  reason="<the gate's sentence>"` — written before the session is paid for:
the session line says only `rc=0`, which reads as success over a session that had nothing to do
(issue #56, `20260922-o-motivo-da-fase`). A phase forced with `--phase` gets no `PHASE` line —
nothing was derived. Every call the harness **denied** the session gets one too, right above the
session line: `<ts>  DENIED  <X>  tool=<name>  path=<path>`, one per distinct pair of the result's
`permission_denials`, the `sdd close` session included (`DENIED  CLOSE`). The path is the call's
`file_path` or `path`; a call with neither (`Bash`, an MCP tool) gets the tool name alone, never
its input, and every space or control character in a path becomes `?`, so a path cannot add a
line or a `cost_usd=` field to the journal (ADR 0019). The ledger's `denials` stays the raw count.
The two files:

That journal is also where the **mission ceiling** is read. Before opening any phase the runner
sums the `cost_usd=` field of every session line (`?` counts as nothing) and compares it with
`BUDGET_MISSION_USD` (`150` by default, numeric zero = no ceiling): at or above it the run stops
with rc 3 and a `budget-exhausted` row whose `gate_why` names the mission ceiling, so the money that stops
the line is money already spent, never a session cut mid-way. On resumption, a `LEFTOVER-COST`
line after `LEFTOVER` warns that the subtotal may exclude spending from an interrupted session
whose cost never reached the journal. `sdd run --budget-override` and
`sdd retry --budget-override` go on for that one run, and the runner writes the `- intervention:`
note itself, once per run, right above the session the override buys — a lap the REVIEW ceiling or
the no-work guard stops after the lift writes none, and `sdd retry` writes its own note only below
the ceiling (#227, decision 11a of lote 5). The warning is still immediate; the note waits for the
session, so on the draft jump it names PR, the phase whose session was bought. Zero spellings such as `0.00` are equivalent; a positive fraction such as `0.50` is
still a real ceiling. The projection prints the sum and never stops there.
The override is unavailable for Codex or delegated campaign sessions.

- `<PHASE>-<ts>.stream.jsonl` — the session's whole event stream, one JSON object per line,
  written **as it happens**. This is what you `tail -f` to watch a headless phase that is still
  running, and what is left behind by one that was killed halfway. The runner asks the CLI for
  `--output-format stream-json --verbose`; the two flags are one flag, since the CLI refuses
  `stream-json` under `--print` without `--verbose`.
- `<PHASE>-<ts>.json` — the terminal `result` object of that stream, distilled at the end. It is
  byte for byte what the older `--output-format json` used to print, and it is what the runner
  reads the session's cost out of. A session killed mid-write leaves a half-finished last line in
  the stream; the distillation keeps every object that DID close, so the summary and the cost
  still land. The run is never taken down by its own log being ragged.

Plus `<PHASE>-<ts>.err` for the session's stderr. The journal is **ephemeral by contract**: `.sdd/logs/` is in the
`.gitignore` that `sdd install` writes, and the durable record of what happened is the committed
handoffs. If it moved back into the committed tree it would dirty `git status` — and a dirty tree
fails `sdd preflight`. (`gate_REVIEW` refuses only a dirty round report, `checkpoint.md`,
`checkpoint-notas.md` or backlog — `TODO_FILE` and `tests/health-baseline.txt`, the
`HAT_WRITES_BASE` every hat declares —, and `gate_DOCS` an uncommitted `45-docs.md`, since issue 115
scoped them.)
`--max-budget-usd` per session is a damage cap, not a budget.

`sdd census <mission>` reads those logs back: per phase, sessions, turns, cost, cache-read tokens,
MCP servers the sessions saw, permission denials, bytes re-read under `HANDOFF_DIR`, and every tool
by name with its count. It is the instrument the 2026-09-03 spec measured its "before" with (0
denials, 9 MCP servers, 104 tools in 43 sessions); the "after" of the hat's boundary is this command
on the first mission after it.

Session logs are local to the worktree. If the mission log directory is missing, the census shows
the path it checked and tells you to rerun the command from the worktree where the mission ran. It
still prints the boot bill and exits successfully.

### Context is not the bottleneck — measured, not assumed

One session per phase is also what keeps the context window off the critical path, and until the
SQ-97 pilot that was an article of faith rather than a number. Measured across its 6 sessions, on
`claude-opus-5`: peaks of **184k to 289k tokens**, and **zero compactions**.

The structure is what buys it. Because the phases are separate sessions, the heaviest one carries
289k instead of the ~1.4M a single session would have accumulated by the end. Nothing is trimming
anything — there is simply never enough context in one session to need trimming.

So `--autocompact` is a lever that exists and is **deliberately not used**: the runner never passes
it. If some future phase does start crowding its window, that is the knob to reach for, and the
numbers above are the baseline it has to be compared against. Reach for it on a measurement, never
on a hunch — the whole point of writing this down is that the next person does not have to guess.

### …but the bill is — and the boot is where it is paid

The paragraph above is true about the **window** and misleading about the **bill**, and the two
were conflated until 2026-09-04. Cache-read is 51-53% of what a mission costs, and `sdd census`
broke it down per file: on `20260901-o-revisor-so-acha` items 1-3 of the boot's reading order
were **72.6%** of every byte the mission re-read, and `checkpoint.md` alone was read **6.2 times
per EXEC session** — against a mechanical floor of 1 (in headless `claude -p`, `Edit` refuses a
file that was not `Read` first; in an interactive session it does not, which is why the floor was
measured and not assumed). Nothing was overflowing. Everything was being paid for again.

Since `20260904-a-dieta-de-contexto` the boot prompt **applies a budget** instead of pointing at
the mission whole:

| Item | Before | Now |
|---|---|---|
| 3 · `checkpoint.md` | the whole file, notes included (69% of it) | the table only; the notes live in `checkpoint-notas.md` (append-only) and the boot **inlines the last `BOOT_NOTES_TAIL=10`** and says not to open the file |
| 4 · the handoff | "the most recent handoff in `<dir>`" — resolved by the session, then read whole | **named** by the runner (`mission_latest_handoff`) with only `## TL;DR` (capped at 20 lines by the gate of the phase that writes it) and the boot section inlined |
| 6 · templates | the whole directory, seven files | the templates **this phase** writes from (`phase_templates`) |

The boot also carries what the runner has just measured. A gate that derives the phase runs
`TEST_CMD`, and the session used to open on the same commit and run it again. When that run was
green, with nothing uncommitted before it, and HEAD and the clean tree are still the same as the
prompt is written, the boot of EXEC and QA names the commit and the log (`green_suite_note`), and the
two hats take it as their baseline. It is a statement and not a gate: every gate still runs
`TEST_CMD` itself. REVIEW has its own contract ("Review suite evidence", below), a retry that
resumes a session gets another prompt, and ignored files are not looked at.

A mission started before the split keeps its notes inside `checkpoint.md` and is never migrated:
the presence of the sibling file is the whole switch. `sdd boot <mission> <PHASE>` prints the
prompt a phase would get, without a session — it derives the phase first, so its `Why this phase:`
line is the one the session would read, and that runs the gates (`TEST_CMD`, and `E2E_CMD` once
the derivation reaches QA), exactly like `sdd status` — and the `boot bill` line of `sdd census` is the
number the change is held to — **214 222 → 102 016 B at the worst point** of the same mission,
against a ceiling of 105 000 B fixed before any cut existed. What is deliberately not cut: the
target's own `CLAUDE.md` (the preflight's `context bill` line is a sensor, never a refusal).

## The autonomy ledger

Two records, different jobs. `.sdd/logs/<mission>/pipeline.log` is the **journal of one mission**,
ephemeral and local. `${SDD_STATE_DIR:-$HOME/.sdd}/autonomy-log.jsonl` is the **series across all
missions and all projects**, and it exists for one reader: the kaizen judge (`sdd kaizen`, driven
by the `sdd-kaizen` agent — see "The kaizen loop" below), which answers "did the last change to
the kit improve autonomy or hurt it?".

It is global, not per-repo, for two reasons. Maturity across projects cannot be measured in a
file that lives inside one project. And a file the runner writes BETWEEN phases inside the target
repo would sit untracked and fail `sdd preflight` — and `gate_REVIEW` too, until issue 115 scoped
it to the round's own files — the `pipeline.log` defect, which was fixed by making that journal
ephemeral, a way out this ledger does not have.

**The file is global; the READING is per repo.** Every reader — `sdd autonomy`, `sdd kaizen
--series`, and the reminder printed after a pipeline completes — admits only the rows whose `repo`
field equals the repo it is standing in, through one predicate (`ledger_row_is_local` in
`bin/sdd`) spliced into all of them. Without it the ledger was a namespace shared by accident: a
`sdd run` inside a `/tmp` fixture repo wrote three rows into the real ledger and the judge read
`66% waste · 2 mission(s)` where the truth was `0% · 1` — its own source of truth, contaminable
by any test. Three consequences worth knowing:

- what leaves is **counted, never dropped in silence**: `excluded.other_repo` in the series, and
  one `N row(s) excluded: born in another repo` line in the human table;
- a row with **no `repo` key** belongs to no project, so it leaves through a bucket of its own —
  `excluded.no_repo` in the series, one `N row(s) excluded: no repo field` line in the human table,
  and a fourth "no data" silence when the whole ledger is like that. Never `other_repo`: "born
  nowhere" and "born elsewhere" are different accusations. ⚠️ It used to be counted as local in
  **every** repo, on the claim that the readers named it anyway — false for a well-formed session
  row, because `is_unrecognized` asks `.event` and never `.repo`, so three of them cleared the
  judge's floor of 3 in silence. A row that is not an object at all is still admitted here and
  still dies loudly naming the file: hiding corruption is the one thing a filter must not do;
- read from **outside any git repository**, nothing in the ledger is yours: `sdd autonomy` refuses
  with rc 1 saying the rows exist under another repo, and `sdd kaizen --series` warns and returns
  the empty series. That is the safe direction — an empty series is `guard.sufficient: false` and
  supports only `indeterminado`, never somebody else's numbers read as a verdict about this kit.

**A worktree is not another repo.** Writer and readers resolve identity through the same
`ledger_repo_root`, and it derives from the **shared** `.git` (`git rev-parse --git-common-dir`,
normalized) — never `--show-toplevel`, which answers per worktree. Without that, a mission run
from `git worktree add` stamped a path no other checkout of the same repo had seen, and every
reader outside that worktree filed the rows under `other_repo`: the series went empty in the very
isolation workflow this kit recommends, and went empty quietly. ⚠️ Rows written **before** the
fix keep the old per-worktree path and keep landing in `other_repo`. That is history, not a bug —
the ledger is append-only and is never migrated.

**A checkout under the temp directory may not write the real ledger.**
[ADR 0005](adr/0005-judge-reads-every-repo-with-visible-composition.md), part 3. `autonomy_append`
refuses — `die`, rc 1 — when `SDD_STATE_DIR` is unset and the row's repo identity sits under
`$TMPDIR` or `/tmp`. Five of the seven repositories in the real ledger are fixtures and every one
of them sits under `/tmp`; all five came from **manual** exploratory runs that forgot the variable,
never from the suite, which has exported it from `tests/run-all.sh` since the beginning. The
mechanism existed and worked, so what leaked, leaked through discipline — and this repo closes that
kind of gap with an instrument rather than a reminder. Whoever hits the refusal is one environment
variable away from what they meant.

⚠️ Three limits, declared in the guard's own header rather than discovered later:

- it is a **path heuristic**. It knows `$TMPDIR` and `/tmp`. macOS hands out `/var/folders/…`,
  `/var/tmp` is a temp directory it does not know, and a fixture built anywhere else walks straight
  past it. It is a ratchet against the leak that actually happened, never a boundary — what covers
  the miss is the **composition** below, which makes a contaminating repo visible in the very
  series the judge reads. The two ship together and neither is sufficient alone;
- it refuses at the **first row**, which in a `sdd run` is written after the first session, so a
  mission that hits it has already paid for one (an escalation, which spends no session, is
  refused for free). Refusing earlier would mean a guard at every door that opens a session — the
  shape that guarantees the fifth door is born unguarded;
- a **worktree** under `/tmp` of a real repository keeps writing, on purpose: the identity is the
  shared `.git` of the repository and not the checkout the session runs in, so the isolation
  workflow this kit recommends is untouched.

**The judge reads every repo; the human's table still reads one.** Two commands, two questions,
one file. `sdd autonomy` asks *"what did THIS project cost"*, so per repo is its right default and
`--all-repos` is the door back to the cross-project question — this ledger is one file per machine
precisely so maturity can be compared BETWEEN projects. `sdd kaizen` asks the other question, and
[ADR 0005](adr/0005-judge-reads-every-repo-with-visible-composition.md) part 1 points it at the
whole ledger by default. `--all-repos` is still accepted there and is a **no-op**: scripts and
handoffs already carry it, and a flag that silently changed meaning would be worse than one that
stopped deciding in one of its two homes.

⚠️ [ADR 0003](adr/0003-judge-axis-evidence-from-target-repos.md) said verdict evidence comes from
real target repos — the kit's own axis degenerates by construction — and it stayed a **dead letter
for nine days** because it never said how the judge READS those rows: the per-repo default kept it
looking at exactly the one repo 0003 declared unusable, and excluded the evidence as `other_repo`.
Measured on `20260825-frete-cif-fob`, the first real target-repo mission on a frozen kit: 21
comparable rows, US$ 144.88, and the default reading saw **none of them**.

What makes the widening safe is not a filter. It is the **composition** published beside the
numbers (above), which turns contamination into something you SEE, plus the writer guard that stops
a checkout under `$TMPDIR` from entering the file at all. The two shipped together and neither is
sufficient alone.

⚠️ The **post-pipeline reminder** still reads per repo, and that is the right unit for it: it is
called from `sdd run` alone, `sdd run` has no `--all-repos` (it dies on any unknown `-*` option),
and the question it answers is what the run that just finished contributed. What changed with
ADR 0005 is its **sentence**: it used to tell the human that the judge would not count these rows,
which was true then and is false now, and it now points at `sdd kaizen` in the kit repo instead.

The **KAIZEN boot prompt** no longer carries a ledger option, and the reason is worth keeping.
`gate_KAIZEN` reads its half of the series by calling `kaizen_series` in-process, so every option
the invocation carried landed on it; the prompt hands the agent a *written* command line, so an
option landed there only if the runner wrote it. With one half flagged and the other not, the two
landed on different `latest` shas — and because the gate hunts for exactly the `kit_sha_judged:`
the prompt ordered the agent to write, the phase stopped being *wrong* and became **unsatisfiable**:
gate fails, runner retries once, second session writes the same sha, run ends in `BLOCKED in
KAIZEN — no-progress`. Two opus sessions for a blocked row. ADR 0001 splits the judge; what keeps
the split honest is both halves reading ONE series — and since ADR 0005 there is only one to read,
so the invariant holds by construction instead of by upkeep.

It records **facts, never a score**: phase, attempt, whether the session moved the disk, rc, cost,
the gate result and its reason. `ok|leve|refez` is a label, and a runner that labels its own work
is the "label instead of artifact" every gate here exists to forbid. The judge derives the label,
and can change its yardstick later without rewriting the past.

Every row carries `kit_sha` and `kit_dirty`, and since ADR 0014 also `kit_rev` and `kit_rev_dirty`.
That is the before/after axis: without it a change in the numbers gets attributed to the calendar
instead of to the kit change that caused it, and the judge cannot count missions per kit version to
answer "not enough data yet". The raw pair says where the kit's HEAD was; `kit_rev` says which
**behaviour** ran — a commit that only registers a finding (`TODO.md` + the ratchet) moves the first
and not the second, and used to split a measurement window by itself (window 2, `6323c6f`).

### Field reference

This is the whole interface the judge (`sdd kaizen --series`) is written against — every field a
row can carry, one row per field.

Before Codex launch receipts, the ledger had **five row shapes**: a *session* row (`event:"session"`), an *escalation* row — any row
that spent no session because something went wrong, `event:"blocked"` or `event:"degraded"` —,
since `20260831-a-rodada-que-andou`, a *recorded gate closure* (`event:"gate_pass"`), which also
spends no session but records the pipeline moving **forward** for free, and, since 2026-09-11, a
*recorded ticket closure* (`event:"close"`): `sdd close` buys a real paid session — same
`--allowedTools`, same `--permission-mode`, same `--max-budget-usd` as any phase — and until then it
was the one door that spent one and wrote nothing here, so every close the kit ever ran was
invisible to the judge that counts `launches` off this file. It is deliberately **not** a session
row wearing `phase: "CLOSE"`: CLOSE is not a phase, it has no gate and `current_phase()` never
derives it, so a row carrying `moved` and `gate` would enter the judge's arithmetic as a graded
phase that ran and said nothing. It is written **only** where a session was actually spent — the
arm that finds the issue already Done returns before `claude` is launched (its journal line says
`session=none`), and a closure nobody paid for is not a row. Since `20261004-lote-4-a-catraca-zera`
the fifth is a *phase recorded as done by hand* (`event:"manual"`): the gate closure's shape — the
`phase` it names, no `kind`, no `gate_why`, no money — written by `sdd note-manual` beside the
`- intervention:` note it commits to the checkpoint — on the mission branch, after which the human
is put back on the branch they stood on, and told when that mission branch is already merged into
the local base (the note will not reach it; a squash merge is not seen). The row is written in
every case, and since #230 the command's `ok` says what the note writer actually did (committed,
written but not committed, not written, or no `checkpoint.md` at all). No session ran, so it grades nothing: `sdd autonomy` gives it a
bucket of its own and `sdd kaizen --series` admits it without minting a version, a mission or a
cell from it. Escalation and gate-closure rows omit session-only fields such as `rc` and `turns`.
The gate closure records that the pipeline advanced without storing an individual gate reason.
It carries neither `kind` nor `gate_why`.

For Codex, `event: "codex_launch"` records an authorized attempt just before calling the
provider. This compact row carries the repository, mission, phase, engine and launch UUID,
not the run, invocation, project, or kit stamps of the final session row. The final `session` or
`codex_plan_usage` row has the same `launch_id`. The worker counts an unmatched launch as one
unknown cost and never counts a matched pair twice. Autonomy and the judge report these
receipts separately from graded pipeline sessions. The `codex-delegation`
escalation records a refusal before launch.

| Field | Type | Absent when | Meaning |
|---|---|---|---|
| `v` | integer | never | Schema version of the row, `1` today. Lets the reader tell "old shape" from "malformed" when a future field is added. |
| `ts` | string | never | `date -Iseconds` timestamp of when the row was written. |
| `event` | string enum: `session` \| `blocked` \| `degraded` \| `gate_pass` \| `close` \| `manual` \| `codex_launch` \| `codex_plan_usage` | never | A spent session, a no-session escalation, a no-session **gate closure**, a **ticket closure** (`close`), or a **phase done by hand** (`manual`, written by `sdd note-manual`), or a Codex pre-launch receipt (`codex_launch`). `blocked` means the line **stopped** (the runner returns 3 and a human has to act); `degraded` means the runner lowered its own bar and **carried on**. They are kept apart on purpose: reusing `blocked` for a degradation would have been cheaper — it inherits the `kit_sha` axis and the aggregation with no `jq` to touch — but it records "stopped" for a run that continued, and the ledger exists to record fact. `gate_pass` is the third value and the same argument one step further: a gate that closes without buying a session writes nothing, so every reader had to infer the closure from an **absence** — and `phase_label` inferred it wrong, stamping `refez` (the loudest friction signal in the rubric) on a phase that closed clean. Measured on window 2: the QA of `20260830-o-rascunho-fantasma-do-mount`, one session, `escalations: {}`, one launch for the whole mission, REVIEW/DOCS/PR all `ok` after it. It is written **only** from the derived branch of `cmd_run`'s loop, and only for a phase that bought a session in *this* run whose gate then failed — at most one per phase per run. `current_phase()` re-evaluates every gate on every derivation, so without that condition every resumed run would append a row per already-closed phase per lap. ⚠️ Declared limit: a phase whose session was paid for in run *N* and whose gate closes for free in run *N+1* gets no row; its `refez` corrects itself the first time the whole pattern happens inside one run. |
| `launch_id` | string | on rows other than a Codex launch or its matching session or planner usage row | Local UUID for a single provider invocation, distinct from the native thread ID even on a retry. |
| `engine`, `effort`, `session` | strings, with a nullable session ID | `engine` and `effort` are absent on legacy Claude session rows | A Codex session records the selected engine and effort and the native thread ID if observed. |
| `usage`, `estimated_cost_usd`, `estimate_basis` | object, number, object (nullable) | outside Codex session and planner usage rows | Observed token totals and the reference estimate, with its pricing assumptions or reason for absence. They do not change `cost_usd`. |
| `kind` | string enum: `increment-blocked` \| `operator-increment` \| `dirty-tree` \| `handoff-blocked` \| `app-down` \| `session-died` \| `budget-exhausted` \| `no-progress` \| `no-work` \| `retry-gate-red` \| `hat-crossed` \| `foreign-commit` \| `kit-touched` \| `review-to-draft` \| `adr-check` \| `codex-delegation` | on rows other than `blocked` and `degraded` | Which escalation path fired. `operator-increment` records an EXEC stop before opening a session when the first unfinished increment belongs to the operator. It is an ESCALATION-ONLY column: `autonomy_close_row()` writes no `kind`, and a recorded ticket closure escalates nothing, so the fourth event belongs in this clause rather than carrying a placeholder. `increment-blocked`, `dirty-tree` and `handoff-blocked` are deliberate Jidoka (they can be a *good* sign); `budget-exhausted` and `no-progress` are pure friction. `retry-gate-red` arrived in 2026-09-11 and is the narrowest of them: `sdd retry` is the human's hand on the phase, and when its single session leaves the gate still red the run ends on rc 3 — which it used to do in **silence**, with no row here and no `BLOCKED` line in the journal, so the loudest friction signal the rubric has reached the judge as one quiet session with a failing gate. It is deliberately not `no-progress`: that one claims two sessions moved nothing, and a retry spends one session which may well have moved the disk (`moved` rides on the session row beside it). A retry that reaches a validated operator-owned increment records `operator-increment`. Since 2026-09-03 `budget-exhausted` also fires from the **mission** ceiling (`BUDGET_MISSION_USD`, before a phase opens, `gate_why` starting with `mission budget:`), not only from the phase ceiling. `dirty-tree` is the oldest of the three and was **missing from this row** until `20260828-o-gate-sabe-que-o-app-caiu` went looking — the row that warns a kind can be added to the code and not to the table is the row that had one, which is exactly the open tail it describes. It fires from `cmd_run`'s EXEC pre-check and always names EXEC: a phase that died mid-way leaves the tree uncommitted, the suite then runs against changes nobody approved and comes back red, every increment still reads `done`, so EXEC is re-derived and another session opens against the same wall — about US$ 25 a lap, with no end condition, and no session may commit or discard on a human's behalf. `handoff-blocked` arrived with `20260826-o-laco-da-qa`: the phase's own handoff declares `status: blocked`, which already meant "the line stopped and a human has to act", so the runner escalates on that declaration instead of charging the phase a second session to prove the same thing. A preexisting block is recorded before admission by `sdd run` and `sdd retry`, with one event for the selected phase and zero sessions. When a session declares the block, `sdd run` records it after the first session or its inline retry. `app-down` is its environment-facing sibling: the e2e came back red **and** a TCP connect to `APP_URL` was refused — or it answered and its page does not carry `APP_EXPECT` (another product on the port, measured in LH-4) — so the line stops with the address named instead of charging QA a second opus session against a machine no session in this pipeline is allowed to start (bringing the environment up is the operator's job — see `config/schema.md`). Its two doors follow the initial run session and the inline retry. What it never does is fire on doubt: an empty `APP_URL`, a URL the runner cannot parse, a bash built without `/dev/tcp`, an absent `timeout(1)` and an error string it does not recognise all read as *unknown*, and *unknown* escalates nothing — the probe may turn a red into a **named** red, never a green into a red. `session-died` arrived with `20260918-a-sessao-morreu-e-o-gate-levou-a-culpa` and is the only kind in this column whose marker is armed by **`run_phase` itself** rather than by a gate — so it takes precedence over the gate result after a phase returns. It reads `session_error` (see its row above): the harness said why the session ended, and it was not the agent's doing. Before it, such a session reached the ledger as `no-progress` — the runner bought a blind retry that died the same way, and the two fruitless sessions were recorded as the pipeline spinning, so an expired credential was charged to the kit in D12/D16. Measured once, on 2026-09-16 in `sales_quote`: 35 turns and US$ 4,56, plus the retry, plus an operator who read the gate's own refusal as the last word on the screen and spent the afternoon closing five registry bugs that had nothing to do with it. For Claude, an error without a diagnostic was not classified as a session death — the 6 of 11 errored sessions that died with `result: null` carry `null` and escalate nothing, and so does the budget ceiling, which is the kit's **designed** loop. ⚠️ **Declared limit:** both doors in `cmd_run`'s loop read this marker. A Codex `sdd retry` also reads it before accepting the gate. Claude retries still end on `retry-gate-red` when their gate fails. `cmd_close` does not go through `run_phase` and does not arm the marker. `no-work` arrived with `20260922-o-motivo-da-fase` (ADR 0010) and can stop the line **before** a session. In `20260921-amep-backend-0-1-0` the runner opened EXEC sessions over a checkpoint whose every row was `done` but one Commit cell was unreadable (a hash fenced in backticks): each session found no `pending` row, made a no-op commit, the commit moved HEAD, and `state_fingerprint` read that as progress — US$ 1,94 in two sessions before a human killed the third, and no end short of `BUDGET_MISSION_USD`. It fires when the phase is EXEC and the gate that just refused did so over an **unreadable cell** (`done` with no commit, a Commit cell that is not a SHA, a SHA that does not exist or is outside HEAD's history, a status outside the enum) — classified by the gate's marker, never by the text of `gate_why` — and when the same **step** comes back derived with the **same** `gate_why` twice in a row (`phase_step`: QA's sub-step, the phase everywhere else — keyed on the phase, every QA with an interface stopped after `QA:plan`, because `gate_QA` says `missing 30-handoff-qa.md` after the plan and the walk alike), **except** on the lap after a session that ended on its per-session budget (`error_max_budget_usd`, the kit's designed loop): that session may have committed half an increment without reaching the row, and the next one is the one that finishes it. A reason that cites a log is excluded from that second form: a session halfway through fixing a red suite may leave the sentence as it was (today every such log path is unique per execution, so the exclusion has no probe — declared at `gate_why_cites_log`). Three doors: the first pass of `cmd_run` (derived laps only, the last refusal before the session, **below** the Jidoka pre-checks and the ceilings, which keep their own kinds and the draft degradation), its inline retry (before the retry is bought, the unreadable cell only) and `sdd retry` (before its `intervention:` note — no session is opened to attribute it to; the unreadable cell only). It is deliberately not `no-progress`, which claims two sessions left the disk unmoved; here the disk may well have moved, and no session was worth opening. ⚠️ **Declared limit:** `sdd kaizen` keeps its own `no-progress` loop and has no `no-work` door. `foreign-commit` arrived on 2026-09-26 with issue #51 (ADR 0012): a commit WITHOUT the session's git label (`GIT_REFLOG_ACTION`) landed in the reflog window of a hat session and changed a path outside that hat's `writes:`. Before it, the same commit — measured in `lighthouse_project`, a human fixing an ADR from another shell during the TICKET phase — was written as `hat-crossed`, and the judge read a human's commit as friction of the kit version. It stops the line all the same, from the six doors of `hat_crossed_escalation`, so it is friction of the ENVIRONMENT, not of the hat; a session that strips its own label lands here instead of in `hat-crossed`, which is the declared cost of attributing by an artifact the session can touch. ⚠️ This column is a **documented enum with an open tail**: the runtime readers do not validate it (`is_escalation` is defined over `.event` alone and both aggregations `group_by(.kind)` dynamically), so a new kind is admitted, counted and printed rather than filed as `unrecognized` — which means a kind added to the code and not to this row goes unnoticed by every sensor. Adding one is a contract change: code and this table in the same commit. Forced EXEC with an operator-owned checkpoint records `adr-check` as a blocked event when an ADR refusal prevents the ownership check. There are TWO `degraded` kinds. `review-to-draft` is the older: `PUBLISH_ON_REVIEW_BLOCKED=draft` and the review out of rounds, so Claude opens its publisher step and Codex returns a draft-only worker handoff (rc 2). **At most one `review-to-draft` row per `run_id`**. Claude redirects to draft PR at most once and keeps the normal PR guards and retry. If it returns to REVIEW with no review rounds left, it records `blocked` / `budget-exhausted` there without redirecting again. For Codex, use `sdd why <mission> PR` to verify the PR after the separately authorized worker act. Before that, the branch was re-entered every lap and wrote a row every lap — both readers agreeing on a wrong number, which is worse than one of them being wrong. `adr-check` is the second, and it arrived with `ADR_CHECK=warn`: the run reached EXEC with the mission's `adr:` unsatisfied, and derived the phase anyway. It is the instrument of a MIGRATION, not of a failure — a repo moving from `off` to `block` sits on `warn` until this row stops appearing — and without it "we are on warn and it is quiet" and "we are on warn and nobody is looking" would be the same sentence. **At most one per `run_id`**, written from `cmd_run`'s EXEC pre-check, on the way past the gate and before any session. ⚠️ Two declared limits, because the row is a count somebody will read: a lap that stops at the `blocked` Jidoka above it never reaches the line, and a run that never derives EXEC never writes one. So the row means "this run reached EXEC under `warn` with an unsatisfied `adr:`" — never "this repo is running `warn`". |
| `run_id` | string (uuid) | on Codex launch receipts | One per `cmd_run`/`cmd_retry` invocation. Groups the rows carrying `run_id` (Codex launch receipts link by `launch_id`) — "this mission needed N runs" is a `run_id` count. |
| `invocation` | string enum: `run` \| `retry` \| `close` \| `note-manual` | on Codex launch receipts | Which command opened the session: `sdd run`, `sdd retry` or — since 2026-09-11 — `sdd close`; or, on the `manual` row, the command that wrote it without opening one, `sdd note-manual` (since `20261004-lote-4-a-catraca-zera`). Answers "who opened the session", not "was this an in-loop retry" — that is `auto_retry`. ⚠️ **Declared limit: four values for five writers.** `sdd kaizen` also spends a session (phase `KAIZEN`, through `run_phase`) and stamps `invocation: "run"`, so this field cannot separate the judge's own sessions from a pipeline run — what separates them is `phase == "KAIZEN"`, which is exactly how both readers exclude the judge from the axis (`$meta`). Found as r3 finding #7 of the 2026-09-11 judge mission; not fail-open (no reader draws "who wrote it" off this field), so it is written here rather than in `TODO.md`, by the D15 rule. |
| `kit_sha` | string \| `null` | on Codex launch receipts | `null` when `$SDD_HOME` is not a git checkout. Short SHA of the kit's own HEAD when the row was written — the raw fact, kept as is. It is also what the kit guard (`kit_guard_check`) compares, together with `kit_dirty` and, since #233, the kit's dirty tree by path and content (`kit_guard_tree`, kept by the guard and never written to the ledger): the guard asks "did the kit move at all", and the incident it exists for (`2d28d13`) was a commit of `TODO.md`. On rows without `kit_rev` it is still the judge's axis. |
| `kit_dirty` | boolean \| `null` | on Codex launch receipts | `null` exactly when `kit_sha` is `null` (paired). `true` means **any** path of the kit's own working tree had uncommitted changes. |
| `kit_rev` | string \| `null` | on Codex launch receipts; absent on rows written before ADR 0014 | The **behaviour version**: short SHA (same `rev-parse --short` spelling as `kit_sha`) of the last first-parent commit that changed `KIT_BEHAVIOR_PATHS` (`bin agents templates config`) — the content a target-repo phase executes. `null` when `$SDD_HOME` is not a git checkout or no commit touched those paths. When present, it is the judge's axis instead of `kit_sha` (ADR 0014): two raw shas with the same `kit_rev` are one kit version. Both readers apply it through one printed jq definition (`ledger_kit_version_defs` in `bin/sdd`), and each slice of `sdd kaizen --series` lists the raw shas it covers as `kit_shas_raw`. Not retroactive — older rows are read on the raw axis. |
| `kit_rev_dirty` | boolean \| `null` | idem | `null` exactly when there is no git checkout. `true` means one of `KIT_BEHAVIOR_PATHS` had uncommitted changes (untracked files included) — on the judge's axis such a row is real but not comparable across versions. Dirt elsewhere (an unregistered `TODO.md` line) dirties `kit_dirty` only. |
| `runner_sha` | string \| `null` | absent on rows written before #129 | Short SHA of the kit's HEAD when the **process** that wrote the row was launched (`AUTONOMY_RUNNER_SHA`, taken once, at top level beside the other `AUTONOMY_*` globals, before `main` runs) — the runner actually executing, because `{ main "$@"; exit $?; }` keeps bash from reading the file again. `kit_sha` is read off the disk when the row is built, so in a run whose own commits move the kit (the kit's own missions: 22 of 35 `sdd run` of the kit stamped more than one `kit_sha`) it names a version the process never ran; `runner_sha` names the one it did. The first row of a run where the two differ also writes one `RUNNER` line in `pipeline.log` and warns once. Added at the ledger's one door (`autonomy_append`), so every writer carries it. `null` when `$SDD_HOME` is not a git checkout. A record, not an axis: no reader groups by it, and a reader that does tests `has("runner_sha")`. Launch-time dirt is not recorded (`kit_dirty` is the row's). |
| `project` | string | on Codex launch receipts | `PROJECT_NAME` from the target repo's `.sdd/config.sh`. |
| `repo` | string | never | Absolute path of the target repo — the directory holding the **shared** `.git`, as `ledger_repo_root` in `bin/sdd` resolves it (`git rev-parse --git-common-dir`, normalized). Can carry client-identifying paths, which is why the ledger stays in `$HOME` and is never committed. It is also the **only** field the readers filter on before anything else: see "The file is global; the READING is per repo" above. Compared verbatim, with no normalization at read time on either side, so a repo reached through a symlink is a different repo. |
| `mission` | string | never | The mission slug. |
| `campaign` | string or null | legacy rows and events without campaign attribution | Campaign captured from the mission frontmatter before a session, paid close or Codex launch. The Codex planner uses the campaign it was launched for. The worker uses this field with `repo` to retain spend after worktree removal. |
| `phase` | string | never | The pipeline phase (`EXEC`, `QA`, …). `PLAN` never appears — the interactive phase spends no session. |
| `step` | string | on escalation rows | The sub-step actually run (`QA:plan`, `QA:exec`, `QA:close`); equal to `phase` outside QA. |
| `step_after` | string \| `null` | on escalation rows; never absent on a session row, but `null` outside `QA` | The QA sub-step `phase_step QA` derives **after** the gate — where the session left the loop, as `step` is where it entered. Written at the three doors that write a QA session row (`cmd_run`'s first pass, its inline retry, `cmd_retry`), each behind its own phase guard. It exists because `gate_QA` refuses on its first line (`missing 30-handoff-qa.md`) every session before `close`, so a `QA:exec` that closed the report and one that did not leave the same `gate_why`: the second judge window read 7 of its 9 `churned` sessions off that sentence (`20260930-a-sub-etapa-que-andou`). |
| `agent` | string | on escalation rows | The kit agent that drove the session. Empty string (not absent) when a third-party skill drove it through the literal slash instead. |
| `model` | string | on escalation rows | The model configured for the phase. |
| `attempt` | integer \| `null` | on escalation rows | ⚠️ Not a session counter: `cmd_run`'s in-loop retry row carries the SAME `attempt` as the row right before it, so `(mission, phase, attempt)` is not a key. And `cmd_retry` always writes `1`, no matter how many times the human has already pushed the phase by hand. |
| `auto_retry` | boolean | on escalation rows | Whether this row is the runner's own automatic second attempt at the phase, inside one `sdd run` loop — never about which command opened the session (that is `invocation`). Renamed from `retry`: the old name next to `invocation:"retry"` read as its own negation, and both the obvious `jq` filters on the old name (`select(.retry==true)`, `select(.invocation=="retry")`) silently missed the other kind of retry. |
| `session` | string (uuid) or `null` | on escalation rows | ⚠️ On a Claude in-loop retry row this is the PARENT session's id, not the fork's: `run_phase` builds the retry with `--resume … --fork-session` and without `--session-id`, so the runner never learns the fork's own id. Two consecutive rows can therefore share one `session` value. A Codex row uses the provider thread ID, which may be null. |
| `rc` | integer \| `null` | on rows other than `session` and `close` | The process status recorded by the runner, which normalizes Codex to 1 if the adapter succeeds without a native thread ID. Present on `close` rows too, and there it decides **nothing**: it is one exit code shared by the session that closed the issue and the session that only asked about it, which is the label `cmd_close` stopped believing on 2026-08-25. |
| `issue` | string | on every shape but `close` | The ticket key the close session was launched against, read from `issue:` in `10-ticket.md`. |
| `verified` | boolean | on every shape but `close` | Whether JIRA itself reported the issue Done **after** the session ran — the artifact, queried a second time, and never the session's `rc`. `false` means the session ran and the issue is still open (or `acli` stopped answering), which is exactly the fact a human reading this file is looking for. |
| `dur_s` | integer \| `null` | on escalation rows | Wall-clock seconds the session took. Present on `close` rows too (see below). |
| `cost_usd` | number \| `null` | on escalation rows | The session's cost in USD, `null` (never the string `"?"`) when the session's JSON log carried no cost field. ⚠️ Present on `event:"close"` rows since 2026-09-11, together with `dur_s`, `turns`, `cache_read` and `harness`: `sdd close` buys a real paid session, and until r1 finding #7 of the 2026-09-11 judge mission the close row said which session was spent and nothing about the money — so D12 (US$ per merged PR) counted every close in the kit's history as free. They arrive as arguments and not through the `LAST_PHASE_*` globals, because `cmd_close` does not go through `run_phase`; empty maps to `null` through `tonumber?` and never to `0`, since unmeasured is not free. |
| `turns` | integer \| `null` | on rows other than `session` and `close`; `null` when the session's JSON log carried no `num_turns` | How many turns the session spent, from the same distilled `result` object `cost_usd` comes out of. The other half of what a session cost, and the half money alone cannot separate: a phase that got cheaper by spending **fewer turns** and one that got cheaper by luck read the same in dollars, and they ask for opposite next moves. Cache-read grows with turns² (corr 0.94 over the 28 real REVIEW rounds measured on 2026-09-01) and is about 30% of the bill, so the turn count is the lever the money is a shadow of. Added by `20260901-o-revisor-so-acha` to size the sessions of a REVIEW phase that no longer fixes in place; `null` on every row written before it, and no reader guesses it back from prose — unlike `pending_before` and `rounds_before`, the fact was never written anywhere else. No view reads this column — `sdd autonomy` and `sdd kaizen --series` aggregate money and outcome, never turns — so here it is a raw instrument for `jq`. The per-phase turn count a human reads is `sdd census <mission>`, which sums the same `num_turns` straight from the session logs in `.sdd/logs/` (gitignored, one checkout); this column, in `autonomy_log_path`, is the copy that outlives them. |
| `mcp_seen` | number \| null | on `event:"session"` rows | Claude counts undeclared servers in the observed `init` inventory. Codex counts unique calls to undeclared or unidentified servers. `null` records an unavailable inventory when there is no observed violation. Any value above 0 stops the line (`hat-crossed`). |
| `tools_leaked` | number \| null | idem | tools from the deny list still listed in `init` — the harness did not honour `--disallowedTools`. Above 0 stops the line. |
| `denials` | number \| null | idem | `permission_denials` of the result: how often the session asked for what its hat denies. Not an escalation — a fact about the hat's fit. |
| `harness` | string \| null | idem | `claude_code_version` of the `init` line — the machine the kit ran on. `null` = no init line. `sdd kaizen --series` lists the versions of each `kit_sha` slice; a bump inside a window is a confounder the judge can now see (2.1.259 → 2.1.263 took `Bash` from every hat on 2026-09-06, and no row said so). |
| `session_error` | string \| `null` | on escalation rows, on `event:"gate_pass"` rows, on `event:"close"` rows and on `event:"manual"` rows — only a row that SPENT a session can carry one | **Why the session died, when the harness said why.** Read by `run_phase` off the same distilled `result` object `cost_usd` and `turns` come out of, truncated to 200. The rule is written POSITIVELY and is narrow: `is_error == true` **and** `result` a non-empty string. Measured 2026-09-18 over the 11 sessions with `is_error: true` in the four target repos — 2 carry a cause (`subtype: "success"`, `"Failed to authenticate: OAuth session expired and could not be refreshed"`), 3 are `error_max_budget_usd` with `result: null` (the kit's **designed** loop, which must not stop the line) and 6 are `error_during_execution` with `result: null` (died, cause unknown). So a rule anchored on "an error subtype" would miss the first regime and fire on the second; only the pair separates all three. The 6 unknown deaths carry `null` here and escalate nothing — *unknown escalates nothing*, the same literal rule `app_probe` keeps. Written as `not <the budget ceiling>` the field would concede the **fourth** regime by omission the day the harness invents one. A non-`null` value here is what arms `kind: "session-died"` below; before `20260918-a-sessao-morreu-e-o-gate-levou-a-culpa` such a session reached the ledger as `kind: "no-progress"`, which this file classes as pure friction and D12/D16 read as the pipeline spinning — an expired token filed as the kit's own waste. Codex also records a fallback reason for a nonzero provider exit or a missing native ID. |
| `moved` | boolean | on escalation rows | ⚠️ The whole waste metric: `state_fingerprint` before ≠ after, and `state_fingerprint` is git HEAD + the mission directory listing + the checkpoint file's md5. `moved` alone no longer names a bucket: since `20260828-instrumento-honesto` both readers classify a comparable session as `advanced` (the gate passed — the gate is the artifact), `churned` (`moved:true` and the gate failed: the session wrote and the runner bought another lap) or `idle` (`moved:false` and the gate failed — the old `stalled`, under the name that says what it is). ⚠️ Since `20260829-o-incremento-que-andou` a session also reads `advanced` when `pending_after < pending_before` — **the increment moved**, which is the whole point of an EXEC session and something the gate cannot say, because `gate_EXEC` refuses by construction until the last increment. Both operands must be non-`null` for that arm to fire: `jq` sorts `null` below every number, so `null < 2` is true, and without the guard the session whose gate REFUSED the checkpoint (which publishes no `pending_after`) would have read as the highest progress in the ledger — a fail-open in the flattering direction. Declared limit, same place: the session that closes the last increment over a red suite reads `advanced` by the count while the lap it buys reads `churned` — the gate is the artifact of the NEXT lap. ⚠️ Since `20260831-a-rodada-que-andou` a **third** arm says the same about `REVIEW`, which is a loop by design too: a session reads `advanced` when `rounds_after > rounds_before` — **the round landed** — so an r1 that arrived with real findings and did not reach Grade A stops reading as churn. A separate arm and not a generalisation of the second, because the two counts move in **opposite directions**: `EXEC` counts what is still to do and goes down, `REVIEW` counts what has landed and goes up, and a single "the number changed" arm would call a checkpoint that *grew* (the fix increments QA writes) progress. It carries **one** non-`null` guard against EXEC's two, and the asymmetry is the operand order rather than an oversight: the possibly-`null` field sits on the LEFT of `>`, where `null > 2` is false, so `rounds_before != null` alone closes the hole — a redundant guard is removed here rather than probed. `waste = churned + idle`. ONE definition, `ledger_outcome_defs` in `bin/sdd`, spliced into `cmd_autonomy` and `kaizen_series`; `tests/check-autonomy.sh` and `tests/check-kaizen.sh` compare the two histograms over one file. |
| `pending_before` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `EXEC` and `QA` | How many increments the checkpoint still listed as `pending` or `doing` when the session opened — a PHOTOGRAPH, taken by `cmd_run`/`cmd_retry` before `run_phase`, because once the session has edited the checkpoint the question is unanswerable. `null` outside EXEC and QA: no other phase has an increment to advance or to write, and a `0` would enter the judge's arithmetic as a session that stood still. QA carries it since `20260930-a-sub-etapa-que-andou` (I3): a close that reproves a sanable bug writes an `F<n>` row, and the count **growing** on a QA row is the QA⇄EXEC loop the outcome rubric reads as `advanced`. QA rows written before that carry `null` and are not recovered. ⚠️ It is also `null` on every EXEC row written before `20260829-o-incremento-que-andou` added the three fields, and those rows are **not** left reading as churn: `historic_progress` in `ledger_outcome_defs` recovers the same fact from the prose `gate_why` already carried (`^N of M increment`), annotating `pending_after = N`, `increments_total = M`, `pending_before` = `M` minus what the previous EXEC row of the same `(repo, mission)` in FILE order left **done** (`increments_total - pending_after` when the row carries both, `N` when its prose is the pass sentence `N increment(s) done`, 0 when there is no row above), and `progress_source: "gate_why"`. One invariant since 2026-10-02 (issue #147), where two rules stood before (a changed `M` counted from `M`; a `gate: pass` cleared the memory) — both fell back to `M`, the largest value the field can take, and read a session that reopened work as `advanced`; adopting it moved 0 of the 608 rows of the real ledger. Each world has its fixture and its mutant in `check-autonomy.sh`/`check-mutation.sh`, and the guard is `.pending_before == null` and never `has("pending_before")` — `autonomy_session_row` builds the object with `tonumber? // null`, so the KEY is present on every row and `has()` would annotate nothing. A dated read path, never a migration: the ledger is append-only, no line is ever rewritten. `sdd autonomy` prints how many rows it read that way (`(N EXEC row(s) older than the pending fields read their progress from gate_why)`) and the path is deletable the day that number reaches zero. |
| `pending_after` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `EXEC` and `QA` | The same count as the gate saw it, from `GATE_EXEC_PENDING` — a VERDICT, not a photograph. On a QA row it is the runner's own `checkpoint_tally` after the session instead, because `gate_QA` publishes no count and the global is EXEC's. `gate_EXEC` publishes it only *after* its validation loop **and after the Jidoka refusal**, so a gate that is about to refuse leaves the pair `null` and the reader falls back to `moved`. Two refusals, not one, and each cost its own bug: (a) a checkpoint refused for a label with no artifact (`done` with no commit, a commit outside the history of HEAD); (b) a checkpoint carrying a `blocked` increment. ⚠️ (b) was published until 2026-08-30 and was a fail-open in the flattering direction — `checkpoint_tally` counts `pending|doing` and files `blocked` in a bucket of its own, so **giving up** on an increment lowers `pending` exactly as **finishing** it does, and the one session in the pipeline that *stopped the line* read `advanced` at `0% waste`. A real EXEC row of `20260825-cif-forma-pagamento` is that session; it reads honestly today only because it predates these fields. Blocking is not closing. Both orderings are assertions in `tests/check-autonomy.sh` (`a done without commit publishes no pending_after`, `a blocked increment publishes no pending_after`) with a mutant each. |
| `increments_total` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `EXEC` | Every row of the checkpoint table, `GATE_EXEC_TOTAL`. It grows when QA writes a fix increment, which is why the pair above is read as a difference within one row and never as a running total across rows. |
| `rounds_before` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `REVIEW` | How many `40-review-r<N>.md` files were on disk when the session opened, from `review_rounds_on_disk()` — a PHOTOGRAPH, taken by `cmd_run`/`cmd_retry` before `run_phase`, for the same reason as `pending_before`: once the reviewer has written the round, the question is unanswerable. ⚠️ Taken **outside** the `[ -z "$force_phase" ]` guard the round ceiling sits behind. `sdd run --phase REVIEW` is how a human asks for the one round that unblocks a mission, and a photograph taken inside that guard would write `null` on exactly those. ⚠️ It is also `null` on every REVIEW row written before `20260831-a-rodada-que-andou` added the three fields — 25 of 25 rows of the real ledger on the day it landed — and those are **not** left reading as churn: `historic_rounds` in `ledger_outcome_defs` recovers the same fact from the `gate_why` the row already carries, because `gate_REVIEW` has always written the round file's own name into it. Two spellings, both anchored: `^40-review-r<N>.md` gives `N`, and the fixed string `no 40-review-r<N>.md` gives **0** — the session landed no round file, which is a measurement and the reason the ledger's most expensive churned cell stays churned. `rounds_before` is the previous REVIEW row's recovered count for the same `(repo, mission)` in FILE order, seeded at 0, and the annotation carries `rounds_source: "gate_why"` so the reading is never mistaken for a measurement. ⚠️ It inherits **neither** of `historic_progress`'s two memory rules, and the second refusal is the load-bearing one: a passing gate does **not** clear the count, because `review_rounds_on_disk()` counts FILES and files are never deleted, so the count carries across a pass — copying EXEC's reset would read `1 > 0` as progress over a reopened phase whose session landed nothing. The guard is `.rounds_before == null` **and** `.rounds_after == null`: a row carrying only the second is not pre-schema, it is a row this runner wrote whose photograph went missing, and repairing it from prose would launder the very defect the non-`null` guard in `outcome` exists to catch. Declared limits: `rounds_max` is not recovered (it is config, absent from the prose), and the two refusals that name no file (`TEST_CMD failed`, `working tree dirty after the review`) are left where they were rather than guessed at — 1 row of 25. `sdd autonomy` prints how many rows it read that way (`(N REVIEW row(s) older than the round fields read their round from gate_why)`), counted over the **comparable** rows the table above it is made of, and the path is deletable the day that number reaches zero. |
| `rounds_after` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `REVIEW` | The rounds on disk once the phase has run, from `GATE_REVIEW_ROUNDS`. ⚠️ Published by `gate_REVIEW` as soon as the round file is **resolved**, not after the gate approves — deliberately asymmetric with `pending_after`, which waits for validation. EXEC's count is a verdict because the checkpoint is a label the executor writes about itself (`done` with no commit); the `N` of `40-review-r<N>.md` is **structural** — it is the file name, read by the same `latest_matching` the gate itself uses, and nobody self-declares it. Publishing at the resolve is exactly what lets an r1 that landed with real findings and did **not** reach Grade A count as a round that advanced, which is why these fields exist. No round file at all publishes `0`, not `null`: zero rounds on disk is a measurement. |
| `rounds_max` | integer \| `null` | on escalation rows; never absent on a session row, but `null` outside `REVIEW` | `REVIEW_MAX_ITER`, the ceiling the rounds run against, or zero for uncapped review. A third field and not decoration: without it, "3 of 3, the phase is out of budget" cannot be told from "3 of 10" — the reading `increments_total` exists to close for EXEC. |
| `gate` | string enum: `pass` \| `fail` | on escalation rows | The gate's verdict, evaluated right after the session ended — the row is born after the gate, never before it. |
| `gate_why` | string | on rows other than `session`, `blocked` and `degraded` | The gate reason on sessions. On blocked or degraded rows, the escalation reason. |

A **new `event` value has to be taught to both readers in the same commit**, or it trades one
blind spot for another: `kaizen_series`'s `select` counts anything it does not admit in
`excluded.unrecognized`, and `cmd_autonomy`'s `is_escalation` does the same for the human. A row
the runner itself wrote and its own reader files as "unrecognized" is the defect, just moved.

And admitting it is not enough either: a recognised row still has to be **accounted for**. The
human reader closes an arithmetic over **eight** buckets (comparable session, non-comparable
session, escalation, recorded gate closure, **ticket closure**, **phase done by hand**, **judge row** — the `sdd kaizen`
sessions that leave the axis but not the header — and unrecognized) and prints a line for each that
is non-empty, so a row nobody counts leaves the header total without leaving a trace — which is
`unrecognized` with the alarm switched off. `tests/check-autonomy.sh` closes that sum over all
eight. ⚠️ The number in this sentence has already rotted three times (r2 finding #6 and r3 finding #6 of the 2026-09-11 judge mission, plus the comment in `bin/sdd` beside the code):
a bucket added without the sentence is drift by construction, so count them off the `as $…`
bindings in `cmd_autonomy`, never off this line.

Admitting the row is **not enough** — a new escalation `event` also has to reach `phase_label`,
the rubric behind the `labels` histogram the judge is told to cite. The rubric groups by
`(mission, phase)` over the whole `kit_sha` slice, **not per run**: "the failing session in that
run already reads `refez`" stops being true the moment a later `sdd run` gets the phase past its
gate. That is why `blocked` is a clause of the rubric rather than being left to the sessions
around it — an escalation outlives the session that provoked it — and `degraded` is an escalation.
Both readers now share one `is_escalation` definition per program for exactly this reason: the
pair written out by hand in three places is how they came to disagree in the first place.

`gate_pass` reaches `phase_label` too, and by the **other** door: it is deliberately kept OUT of
`is_escalation` (a gate that closed is the opposite of the line stopping, and `escalations` is the
map the judge cites first) and instead relaxes the rubric's third clause, which used to ask "did the
last **session** pass its gate?" while meaning "did the **phase** close?". ⚠️ It is read as a
**position** and never as set membership. The ledger is append-only and the rubric groups over the
whole life of a `(repo, mission, phase)`, so "is there a closure anywhere in this group" let ONE
recorded closure outvote every failing session *after* it, for ever — and the runner cannot argue
back, because `gate_pass_logged` and `sessions` die with the process, so a phase that reopens and
stays red writes no second row. Reproduced end to end on a real `sdd run`: QA closes for free, the
REVIEW round reopens it, three more QA sessions fail at US$ 21 and none passes, and the rubric read
`leve` where it has to read `refez` — on one `kit_sha`, which is the *normal* case in a target repo.
The clause asks for the **last** of (sessions ∪ closures): a closure last means the phase closed, a
failing session last means it did not, and with no closure at all the expression is the old one term
for term. ⚠️ What it does *not* do
is turn the cell green: the surviving session is still churn on its own count, so the cascade lands
on `leve`. Trading a false `refez` for a false `ok` would be the same defect wearing the other sign.

⚠️ And it MODIFIES a cell — it never is the subject of one. The rubric grades one `(repo, mission,
phase)` group at a time inside one `kit_sha` slice, and a group holding nothing but a closure falls
through every arm of `phase_label` (no escalation, no retry, and `last | .gate` over no sessions is
`null`, so the third clause's second conjunct is false) straight onto the `else` — minting a
phantom `ok`, `sessions: 0`, for a phase the slice never saw. So `group_summary` keeps only the
groups that hold a session or an escalation, which removes nothing that was ever counted: before
`gate_pass` no session-less group could read `ok`, because an escalation-only group reads `refez`
off the first arm. Two worlds reach it and both are real — the closure and the session it explains
land on **different** `kit_sha` (every run in the repo that *builds* the kit: each session commits,
so the sha advances between the phase that failed and the lap that closes it), or the session was
written with a dirty kit and the closure clean, which files the session under `non_comparable` and
leaves the closure alone. ⚠️ **Declared limit**, the honest half: in the split-sha world the failing
session's own cell, one slice back, still reads `refez` — the closure is not in that slice and
cannot speak for it. Dropping the *cell* is not dropping the *row*: the closure is still admitted,
still counted in the fifth bucket, and `excluded.unrecognized` stays `0`.

`sdd autonomy` prints the human view. The judge reads the JSONL with `jq` — never that table.
Both readers group escalations on the **same axis**, `kit_sha`, and both drop a row with a dirty
kit or no sha into a counted-and-excluded bucket. Since ADR 0014 that axis is the **behaviour
version**: one printed jq definition (`ledger_kit_version_defs`, spliced into both readers right
after `historic_steps`) rewrites a row that carries `kit_rev` so that `kit_sha` holds `kit_rev`,
`kit_dirty` holds `kit_rev_dirty`, and the raw sha survives as `kit_sha_raw`; rows written before
the ADR pass through unchanged. Every `kit_sha` slice below is read on that axis, and each slice of
the series lists the raw shas it covers as `kit_shas_raw`. Two instruments over one file that report
different counts for the same period corrode the trust the whole loop runs on, and kit version is
the axis the ledger exists to measure — so a change to one reader's grouping belongs in the same
commit as the other's.

**`sdd autonomy --by-mission` regroups the same rows by mission** — the unit of "US$ per merged PR",
which is what a pilot has to report and what the kit_sha axis cannot answer. Same population, same
money: the two views sum to the same total, and a fixture in `tests/check-autonomy.sh` compares
them to each other so neither can be changed alone.

The US$ cell of **both** views is session money **plus the money the recorded closures cost**
(`cost_usd` on `event:"close"` rows). Recording that money and never spending it was the state
until this mission: a mission with a US$ 2 phase and a US$ 3 close reported `US$ 2.00`, in the one
view D12 reads US$-per-merged-PR off. A closure still grades nothing — it is absent from
`session(s)`, from the three outcomes, from `launch(es)` and from `reopened` — the distinction
`$closes` has drawn since it got a bucket of its own.
⚠️ The two views group ONE population by **different keys**, so a closure can be attributable in
one and orphaned in the other: a closure whose mission has a comparable session but whose `kit_sha`
has none lands on the `--by-mission` line and on no line of the table. Whatever matched no printed
line is carried as an explicit remainder on the closures bucket (`US$ N of it on no line above`),
which is what keeps the two totals equal whichever key they grouped by — and is asserted over a
fixture built for exactly that asymmetry, never over one where both views happen to agree.

Its extra cells are **`launch(es)`** and **`reopened`**, and they are the half cost alone cannot
show: a cheap mission and a mission that ran cheap because a human relaunched it three times print
the same number of dollars. `launch(es)` is the count of distinct `run_id` in the mission — every
`sdd run` or `sdd retry` a human typed. It is the number the D12 metric reads (D16, amended
2026-08-28): the fact, never `launches − 1` — "interventions = launches − 1" is the reading, and a
subtraction inside the instrument would print `0` on a mission abandoned after its first launch. It
**undercounts** by design: bringing the app up by hand between two launches is one new `run_id`,
not two. `reopened` counts sessions in a phase **below** one whose gate had already **passed**, in
the canonical phase order — the pipeline going backwards after it had gone forward. Not "the phase
index went down": that would count the designed loop (QA fails, opens a fix increment, EXEC runs
it), which `20260825-frete-cif-fob` did three times with QA refused, all of it the pipeline working
(reads 0); SQ-111 ran QA after PR had passed and reads 1. A phase outside the order (`KAIZEN`)
counts on neither side.

A third cell, **`review loop US$ X (N%)`**, arrived with `20260901-o-revisor-so-acha` and is the
metric that mission is judged by. It is the REVIEW sessions **plus** the EXEC sessions that come
after the first round — the `R<n>` increments a round writes and the executor runs — over the
mission's cost. Not the REVIEW rows alone: since the reviewer stopped fixing in place, summing the
phase would call a change that merely **moved** money into the phase next door a cut. The EXEC
sessions *before* the first round are the mission doing its own work and are not in it; DOCS and PR
after it are the pipeline moving on, not the review going round again. The cell is **absent** on a
mission that never reviewed, rather than `0%` — the same rule the `intervention note(s)` cell
follows, and for the same reason: a zero reads as a loop that cost nothing. One declared limit,
written beside the code that prints it: a QA that re-blocks *after* the first round puts its
EXEC sessions in the loop (nothing on the ledger tells an `R<n>` from an `F<n>`).

`launch(es)`, `reopened` and the review loop — numerator **and** percentage denominator — are drawn
over **every** local session of the mission, comparable or not: a launch that landed on a dirty kit
was a launch, and a round that did was still a round. Until 2026-09-11 the loop was drawn over
the comparable subset alone, which hid the EXEC sessions a non-comparable
round had sent back and, in the limit, made the cell **vanish** from a mission that had laced.
`reopened` reads a recorded closure (`event: "gate_pass"`) as the pass it is, so the answer no
longer depends on whether the phase cost money. `session(s)`, the outcomes and `US$` stay on the
comparable sessions, because that is the sum the sensor closes against the version table — so on a
mission with non-comparable rows the loop percentage is **not** a share of the `US$` printed beside
it, and the accounting paragraph is what says so. When the two populations differ for a printed mission, the accounting
paragraph says so once:
*(launches, reopened and the review loop are counted over every session of the mission, N of them non-comparable)*.
A mission whose sessions are all non-comparable does not appear — as before.

The `- intervention:` notes of `checkpoint.md` are **narrative**, not the count. Since 2026-09-03
the runner writes one itself, and commits it alone at once, whenever it is the runner that
receives the human's hand — `sdd run --phase X`, `sdd retry`, `--budget-override` — only on a lap
that opens a session, right above it (#227): a `--phase PLAN`, a `--phase PR` stopped at the stamp,
a retry the mission ceiling refuses and an override lifted on a lap that then stops write none, and
the draft jump's forced PR lap is the runner's hand, not the human's. The hand-written note stays for what the
runner cannot see (a fix by hand, a phase done by hand). They print as
`N intervention note(s)` between `reopened` and `US$` when the mission belongs to this repo and its
checkpoint is on disk, and not at all otherwise — no `?`, no zero: `?` existed so that no false
zero reached the official number, and the official number no longer comes from the file. Measured
before the change: the pilot missions carried 0, 1 and 0 notes; the one with three launches had
none. The marker stays **English and contract**, like `pending`/`done`/`blocked`; the text after
the colon follows `OUTPUT_LANG`, and the word in the middle of a sentence is prose and is not
counted.

**The accounting paragraph under the table is two paragraphs.** The first lists rows that were in
the header total and then left a bucket — add them to the table and you get the header. The second
is introduced by *"never part of the N counted above"* and lists rows the repo filter removed before
anything was counted (born in another repo; carrying no `repo` field). Printed together they invited
a subtraction that could not close: header 96, table 89 sessions, 7 non-comparable — correct — and
then "11 row(s) excluded: born in another repo" underneath.

## The kaizen loop

The ledger records; `sdd kaizen` closes. Run **in the kit repo** (it refuses anywhere else; a
linked worktree of the kit is the kit, compared by the same common-dir identity the ledger uses), it
judges the previous kit change and gives birth to the kit's next mission plan — detection without
closure is inventory, not improvement.

It does not run in the checkout the `sdd` on the PATH resolves into (ADR 0017): every target's
`sdd run` on the machine executes that checkout, and its kit guard stops them with `KIT-TOUCHED` when
a KAIZEN session commits there. The real run dies before any session and names the command — `git -C
<root> fetch && git -C <root> worktree add ../<repo>-kaizen --no-track -b kaizen/<YYYYMMDD>
origin/<DEFAULT_BRANCH>`, then `sdd kaizen` from there; `--dry-run` there warns with the same
sentence and projects, and `--series` reads as before. With no `sdd` on the PATH nothing is refused.

When `sdd run` finishes and reminds you about the judge, it shows how many open findings the kit
has, when it can count them. The judge uses one paid session and a second if its gate fails. The
reminder shows the kit's configured per-session cap when available, even when the run finished in
a different repository.

The judge is split in two (ADR 0001):

**The runner derives the numbers.** `sdd kaizen --series` prints a versioned JSON (`v: 1`) about
the repo it runs in — the file is global, the reading is not, see above: `latest` and `previous`
kit versions (by
**file order** of first appearance, never by sort — and a reappearing old sha rejoins its old
group; `sdd autonomy` orders its version table off the **same population**, the rows both the
table and the escalations block admit — comparable sessions and on-axis escalations — which the
series states once as `shas_in_file_order`, because two readers disagreeing about which version is
newest over one file is a defect and not a view. ⚠️ That predicate is written **positively**
(`session or escalation`) rather than as "not a gate closure", though the two agree on today's
population: a recorded closure must not mint a version — `latest` would point at a slice with
`sessions: 0`, `previous` would slide, and `gate_KAIZEN` derives its expected sha from
`latest.kit_sha`, so the gate would become unsatisfiable — and written positively a **fourth**
event has to opt in instead of minting one by omission. ⚠️ The parity is **not** total and the
gap is registered rather than claimed away: `comparable_row`, which partitions `$ok`, still admits
the closure, so a closure as the first row of a sha can still make the two readers name a different
`latest`. Today's writer cannot reach that state; the finding is open in `TODO.md` against
`comparable_row` in `bin/sdd`), each with missions, `missions_with_session` (the subset that bought an observation — the
guard below counts these, not the raw mission tally), sessions, `outcomes` (`{advanced, churned, idle}` — what the sessions did, the headline since
2026-08-28; the same three buckets appear in every `detail[]` entry), `advance_rate` (the
`advanced` share of those same sessions — one yardstick read twice, so it can never contradict the
tally beside it; it read "the share whose gate passed" until `20260829-o-incremento-que-andou`,
which is why a nine-session EXEC that advanced nine increments used to print `0.10`),
`moved_rate` (the share that wrote to the disk — kept, its name says what it
measures), cost, escalations
by kind, a per repo×mission×phase `detail` (each entry naming its `repo`), and a label per group:

- `refez` — an escalation, a human `sdd retry`, or the phase not having closed: the work was pushed
  again.
  ⚠️ The third clause asked "did the phase's last **session** fail its gate?" until
  `20260831-a-rodada-que-andou`, and that is only the same question while every gate that passes
  costs a session — which is false whenever the QA⇄EXEC fix loop closes a phase for free. It now
  reads the **last** of (sessions ∪ recorded closures), a position and never set membership; with
  no closure in the group the expression is the old one, term for term. Worked example and the
  declared limits are two sections up, under the third row shape.
- `leve` — an in-loop auto retry, **or any session of the phase whose `outcome` is not
  `advanced`** (`churned`: it wrote, the gate refused, and the increment did not move, so the
  runner bought a lap that produced nothing; `idle`: it did not even write): friction, absorbed.
  Three labels, not four — the magnitude lives in `outcomes`.
  ⚠️ The clause read **`.gate == "fail"`** until `20260829-o-incremento-que-andou`, and that is
  a different claim: `gate_EXEC` refuses by design until the LAST increment, so every EXEC of two
  or more increments was stamped `leve` for doing exactly what the pipeline asks. `frete-cif-fob`
  EXEC — seven sessions, five refusals — is the worked example: it read `ok` until 2026-08-28,
  `leve` from the churn clause, and reads `ok` again today, now because all seven sessions
  advanced an increment. The two `ok`s are not the same answer; only the second one was measured.
  ⚠️ `20260831-a-rodada-que-andou` carried the same reading one phase on, to `REVIEW`. The worked
  example is the most expensive cell of measurement window 2 (`kit_sha bf001fe`): the REVIEW of
  `20260830-a-tela-que-mente-o-pagamento`, US$ 47.81, `1 advanced · 1 churned`, stamped `leve` for
  running both rounds of the planned review-and-fix cycle — in the phase that consumes 41% of the
  slice's spend. It reads `ok` today because both of its rounds landed.
  ⚠️ `20260930-a-sub-etapa-que-andou` carried it to `QA`, which is a designed loop too:
  `qa_substep` routes `plan → exec → close` and `gate_QA` refuses with `missing 30-handoff-qa.md`
  until the close, so the `QA:exec` session that closed the report — exactly what it is asked to
  do — read `churned`. A QA row now carries `step_after` (the sub-step `phase_step QA` derives
  after the gate), and a session that moved the disk and whose sub-step advanced in
  `plan < exec < close` reads `advanced`; a sub-step that repeats or goes back stays `churned`.
  Rows older than the field recover `step_after` from the `step` of the NEXT QA session row of the
  same `(repo, mission)` **and the same run** (equal, non-null `run_id` — a row of another launch
  is not a witness of what this session did), never from `gate_why` (which reads the same with and without the report),
  and `sdd autonomy` counts them on screen (`QA row(s) older than step_after`). A QA close that
  wrote `F<n>` increments (`pending_after > pending_before`, both photographed on the QA row) is
  the QA⇄EXEC loop and reads `advanced` too — on new rows only: the old `gate_why` says the bugs
  *become* increments, not that the session wrote them. Measured on the real ledger, same rows,
  before × after: slice `5b98087` (window 2) `44 advanced · 9 churned` → `47 advanced · 6 churned`,
  and no other line of `--by-mission` moves besides the three missions that had a `QA:exec`.
  ⚠️ The `.auto_retry == true` arm looks subsumed by the outcome arm and is **not**: in the repo
  that builds the kit every session commits, so a failed first pass and its inline retry land on
  different `kit_sha` and are graded in different groups — a surviving retry alone in its group
  reads `advanced`, and without the arm its phase would read `ok`.
- `ok` — none of the above.

Each of `latest` and `previous` also carries a **`composition`**
([ADR 0005](adr/0005-judge-reads-every-repo-with-visible-composition.md), part 2): an array of
`{repo, missions, missions_with_session}`, one entry per repository that contributed to that
slice, sorted by `missions` descending and then by `repo`. It is what makes reading every repo
safe — a verdict resting on rows from a throwaway clone is a verdict about nothing, and under a
silent filter nobody could tell, so the mixture is published beside the numbers instead of guessed
at. `sdd kaizen` prints it to the human too, because a field nobody opens is available and not
seen.

⚠️ It is derived over the rows the guard **admits** — sessions *and* escalations — and never over
`event: session`. Three of the seven repositories in the real ledger contribute escalations only,
so a session-counted composition under-reports exactly the repos it exists to expose: the first
draft of ADR 0005 counted sessions, answered "four repos" over seven, and says so about itself.
Both numbers are published because the guard reads two, and each sum closes against its own field
— `sum(missions) == guard.missions_after_change`, `sum(missions_with_session) ==
guard.missions_with_session` — which is what makes the composition an explanation of the guard
rather than a second set of numbers standing beside it.

Plus a `guard` (`missions_after_change`, `missions_with_session`, `sessions`,
`floor` — the number of missions with a session a version needs, published because the runner also
says it out loud to the human and a second copy of it would drift the day it moves;
`sufficient: missions_with_session >= floor` **and** the slice ran on one harness version — a
mission that only escalated ran, and is counted as one, but bought the judge no observation and so
does not raise the floor;
`why`, the list of reasons it is false — `"floor"`, `"harness_mixed"`, empty exactly when
`sufficient` is true, because the boolean alone is shared between two states with nothing in
common but the word `false` and a reader that sees only the boolean waits for missions that cannot
help; `harness`, the harness versions the graded slice ran on — a verdict compares `kit_sha`
against `kit_sha` as if the machine stood still, and 2.1.263 reading `disallowedTools:` as names
stripped `Bash` from every phase, so a slice straddling that bump charges the harness to the kit.
The accepted compositions are enumerated positively (one version, or none for rows older than
2026-09-06 that carry no `harness` and are honestly silent rather than mixed), never as a refusal:
written `length > 1 | not`, the next composition nobody has thought of is admitted by omission;
`window_missions_stranded` and `window_broken`, the missions spent since the **last verdict**
(the last `KAIZEN` row — where the previous window closed is where this one opens) that landed on
a kit version other than the one being graded. Window 3 was one mission on `2e48a87` and then 24
kit commits, and nothing in the series said so: `degenerate_axis` speaks of the *slice* and never
of the declared window, so the rupture was read out of `git log` by a human. It does **not** veto —
a stranded mission makes the window smaller than it looks, it does not make the slice unanswerable,
and the two have different remedies;
`degenerate_axis`, true when the **last `floor`** kit versions in the slice — the same number, read
from the same owner, never a second copy of it — each bought exactly one
*mission* — the same unit the floor counts, never sessions — there is more than one of them, **and
no version anywhere in the history ever reached the floor** — that third clause is what separates
"this axis cannot work here" from a merely quiet stretch in a healthy repo) and an `excluded`
accounting with six reasons
(`non_comparable` dirty-kit rows, `unrecognized` rows,
`codex_telemetry` receipts for Codex launches and planning usage that are not graded sessions,
the `meta` rows the kaizen sessions
themselves write — the loop never lets its own sessions shift the axis it is judged on —
`other_repo`, the rows born somewhere else, and `no_repo`, the rows that name no project at all —
the field absent, `null`, or empty are one and the same answer).

**A mission is a mission of a repo, not a slug.** Every count above keys off `(repo, mission)`.
Under one repo that is a no-op; under `--all-repos` it is what keeps two projects that ran the same
dated slug on the same `kit_sha` from collapsing into one group — mission slugs are dated and
`sdd kaizen` itself mints `<today>-kaizen`, identical in every repo on the same day.
The series preserves `cost_usd` as the measured subtotal. Each version and phase cell also
reports `unknown_cost_sessions` for Codex sessions without billed USD. The human mission and
version tables mark those sessions beside the measured subtotal. A token-based estimate is
not added to that subtotal. The separate `close` event remains Claude-only: the Codex
runner refuses CLOSE before launching a session, and therefore emits no Codex closure cost.

The empty-ledger branch prints the same key set with
zeros: a consumer must never read `null` on one branch where the other gives a number.

**Every key, in one place.** The block below names each key the series prints, at every level, and
nothing else. `tests/check-kaizen.sh` reads this block — never the whole file, so it survives the
section moving elsewhere — and compares it with the keys of a fixture series in both directions: a
key renamed or added in the `jq` of `kaizen_series` without a word here, or a name here the series
no longer prints, turns the suite red. It measures names only: a key that keeps its name and
changes its unit or its meaning is not caught, and the sensor's comment says so.

<!-- sdd:series-fields -->
- top level: `v`, `latest`, `previous`, `guard`, `excluded`
- `latest` and `previous`, each a slice or null: `kit_sha`, `kit_shas_raw`, `missions`,
  `missions_with_session`, `composition`, `sessions`, `harness`, `outcomes`, `advance_rate`,
  `moved_rate`, `labels`, `escalations`, `cost_usd`, `unknown_cost_sessions`, `detail`
- a `composition` entry: `repo`, `missions`, `missions_with_session`
- a `detail` entry: `repo`, `mission`, `phase`, `label`, `sessions`, `outcomes`, `cost_usd`,
  `unknown_cost_sessions`
- `outcomes`, in a slice and in a `detail` entry: `advanced`, `churned`, `idle`
- `labels`: `ok`, `leve`, `refez`
- `escalations`: one key per escalation kind, holding its count — data, never a fixed name
- `guard`: `missions_after_change`, `missions_with_session`, `sessions`, `floor`, `sufficient`,
  `why`, `harness`, `window_missions_stranded`, `window_broken`, `degenerate_axis`
- `excluded`: `non_comparable`, `unrecognized`, `codex_telemetry`, `meta`, `other_repo`, `no_repo`
<!-- /sdd:series-fields -->

`degenerate_axis` exists because `sufficient: false` alone says two different things. In a target
repo it means "not enough missions yet", and waiting works. In the repo that **builds** the kit
every session commits, so the next one lands on a fresh `kit_sha`, each version holds exactly one
mission and the floor is unsatisfiable by construction — waiting never works, and `indeterminado`
there is the correct answer rather than a broken runner. `sdd kaizen` says so out loud, citing
[ADR 0003](adr/0003-judge-axis-evidence-from-target-repos.md); the floor does **not** loosen in
answer to it. One version with one mission is not degenerate: that axis has only just started.

⚠️ **The unit is missions, and it has to be**, because `sufficient` counts
`missions_with_session` and this field exists to explain *that* floor. Counting sessions made the
two disagree on the one row shape that separates them — a version whose two sessions belong to the
**same** mission, which is what an in-loop retry or a second `sdd run` over a phase that neither
commits nor dirties the kit tree produces. Measured: three versions, the newest holding two
sessions of one mission ⇒ `missions_with_session: 1`, `sufficient: false`, and yet
`degenerate_axis: false` with the sentence printed zero times. The human then reads a bare
`sufficient: false` and waits for missions that cannot help — the exact misreading this field was
built to end, and a single retry was enough to silence it. Zero is still not one: a version whose
rows are all escalations observed **nothing**, a different silence with a different remedy.

It reads the **last three** versions and not the whole history, for the same reason: the ledger is
append-only, so a single ancient `kit_sha` that once carried two missions would switch the
explanation off forever while every recent version sat at one mission each — and nothing about
today could ever switch it back on. Three is the guard floor, held as one definition in the `jq`
program so the window and the number it explains cannot drift apart.

The window alone was not enough, and the second clause is why. The field claims the axis **cannot
work here**, and a quiet stretch is not a broken axis: a repo whose history reached the floor twice
and then went three versions quiet read `true`, telling its human to stop waiting for missions that
were in fact arriving. So the whole history is consulted for one question only — did any version
ever reach the floor? Having reached it once is a permanent fact about a repository, which is why
latching the explanation off on *that* is right where latching it off on "some sha once carried two
missions" was wrong. In the repo that builds the kit no version ever reaches it, so the explanation
stays on.

**The agent gives the verdict.** The `sdd-kaizen` session runs the series as its source of truth
(citing, never recalculating), interprets the sha axis with `git log`, and writes
`docs/handoffs/<YYYYMMDD>-<slug>/05-verdict.md` with frontmatter `verdict:`
(`melhorou` | `piorou` | `indeterminado`), `kit_sha_judged:` and `date:`. When
`guard.sufficient` is false the verdict **is** `indeterminado` — the guard belongs to the runner.
Unless the verdict is `piorou`, the same session triages `TODO.md` and writes the born plan
beside the verdict: `00-missao.md` with `aprovacao:` **empty** (the loop never approves its own
plans), `01-plano.md`, `checkpoint.md`.

**The gate** (`gate_KAIZEN`, not part of the mission `PHASES`) re-evaluates from outside, like
every gate: it finds the verdict by `kit_sha_judged` content — never by newest file — and
requires the born plan with the empty `aprovacao:` beside it.

**The Jidoka:** `verdict: piorou` dispenses the plan and `sdd kaizen` exits 3 — the line stops
and the human decides (ADR 0002). Same convention as a `blocked` increment.

**The reminder:** when a target repo's pipeline completes, `sdd run` prints one dim line if the
current kit version has missions without a verdict yet — pull, not push: the human is the
kanban, and the line disappears once the verdict exists.

## The worker

For a signed Codex campaign without a terminal, see the
[headless launch and recovery procedure](../commands/sdd-worker.md#headless-launch-and-recovery).
Campaign ownership has its own scope in the common Git directory. If a stop request reports
`CHECKOUT-UNAVAILABLE`, inspect the reported environment or permission failure. When the owner
changes during the request, consult `show` before retrying.

The runner owns **one** mission: its phases, its gates, its ledger rows. The **campaign worker**
owns a queue of them — a session that plans, approves, runs, reviews and merges one
mission after another, inside a level of autonomy the owner signed
([ADR 0022](adr/0022-the-worker-is-a-session-orchestrator.md), which revises D1, D2 and D5 of the
worker roadmap of 2026-09-22 and sets its timer-fired tick aside). It is not the Bash worker of
[checkout ownership](#checkout-ownership), the process the coordination supervisor watches: one
word, two things, and `CONTEXT.md` keeps them apart.

Two files make it:

- `commands/sdd-worker.md` is the loop the session follows: before every act it asks the program,
  then acts through the commands that already exist (`/sdd-plan`, `sdd approve`, `sdd run`, `gh`),
  and appends one line to the campaign's `journal.md`. On a stop, it retains the verb's exit
  status and original diagnostic for the journal and pager, without taking a second reading.
  For a finished run it uses that invocation's log. The `sdd run stop:` diagnostic distinguishes
  `mission-ceiling` (dollars) from `phase-ceiling` (sessions or review rounds), while the ledger
  still records either as `budget-exhausted`. Missing or ambiguous evidence establishes neither
  ceiling. A run that exits with rc 3 has its own pager and is not paged again by the worker.
  An extra lot is proposed in a separate checkout and takes effect only when the queue and the
  owner's new signature land together. Before the mission merge, the session records the exact
  PR and head in the journal. After an interrupted request, it reconciles the intent against
  GitHub before advancing the queue. If the same PR is still open without a merge and its head
  changed, it closes the stale intent in the journal and returns to the gates and consent for
  the new head on the same lot. It records a confirmed merge before opening any follow-up
  PR, recovers that PR by its branch, and finishes its review and merge before asking `next` again.
  The command also writes the five stops, what no level grants, and how the session keeps its
  own context window for a whole night.
- `bin/sdd-worker` answers, from artifacts, the questions that used to be the model's reading and
  went wrong four times on record — a review receipt matched by the clock instead of the sha, a
  watcher whose `pgrep -f` matched itself, a bot out of quota read as "reviewed", a checker that
  read 20 of 21 units. It never launches the mission runner, opens a pull request or merges.
  Its write verbs sign terms, publish `local/ci`, or reply to and resolve verified bot threads.
  The session coordinates when to call them. Its sensor is `tests/check-worker.sh`, with the
  `mut_WORKER_*` entries of the mutation catalogue.

In worker planning, `/sdd-plan` and the Codex relay use the planner's original Ponytail review
to size each increment for one execution session. `01-plano.md` records the source and the
sizing decisions; `checkpoint.md` keeps an executable Check for each increment. The worker reads
both before approval and reports an unavailable skill according to the target's instructions.

### Codex campaigns

Set `harness: codex`, `plan_model: gpt-6.3-astra`, and `exec_model: gpt-6.2-sol`.
The relay's model and effort are `CODEX_PLAN_MODEL` and `CODEX_PLAN_EFFORT` in `.sdd/config.sh`;
keep `plan_model:` equal to the model.
Use the [Codex planner relay](plan-only.md#codex-planner), then run preflight and launch the
runner from the mission worktree with `PHASE_ENGINE=codex`. The preflight checks that Codex
can open a command inside its sandbox. Each phase reads its model and effort from
`CODEX_PHASE_MODEL`, `CODEX_MODEL_<PHASE>` and `CODEX_EFFORT_<PHASE>` (ADR 0034). By default
EXEC and DOCS use Sol at `medium`, and QA and REVIEW use Sol at `xhigh`, including the worker's
review rounds. The normal gates, checkout owner,
handoffs, and publisher's merge prerequisites apply.

Before each model session, `sdd-worker codex-run --mission <mission-dir> --phase <phase> [--model <model>]` verifies
the campaign's signed authority, including `allow_unknown_cost: true`. EXEC also passes
`--model` and checks the selection against the campaign. Unknown charges remain null
in the ledger. Budget output separates the known spend, the number of unknown charges, and any
reference estimate in USD. The estimate values the tokens at public Standard API rates. It
cannot verify a signed hard ceiling on ChatGPT subscription usage. The hard ceiling still
applies to the known charges. With incomplete billing, the normal budget total uses
`campaign known US$`. An inline Codex retry resumes the native thread ID recorded in its journal. A restarted
runner or explicit `sdd retry` starts a fresh phase session from the on-disk artifacts.
The adapter uses GNU `timeout` to enforce a one-hour wall-clock limit on each provider invocation, including PLAN.
An operator can lower it with `SDD_CODEX_MAX_TURN_SECONDS` (1–3600). A timed-out turn fails and
does not promote private commits. The time limit is not a token quota or a billing ceiling.

This route uses the existing role instructions in a Codex sandbox and checks the recorded edits
against the role's write scope. Most roles run offline. The QA proxy allows only the eligible
host in `APP_URL`. Preflight checks the host policy, not connectivity from the sandbox.
Model shell commands inherit only `PATH`, `HOME`, `LANG`, `LC_ALL`, `LC_CTYPE`, `TZ`, the
runner reflog label, and the private Git routing when applicable. Arbitrary operator and project
environment variables are not inherited. Repository test commands run without a model in the
same sandbox, with a minimal environment and a temporary home. Only the E2E check gets the eligible app host.
The runner loads the checkout configuration once and keeps it for that Codex invocation.
The writable profile mounts the real Git metadata and checkout control directory read-only.
Each writable turn gets a private Git store to make commits while editing the mission checkout.
After a successful turn the adapter imports and fast-forwards only the original branch,
checking that its old tip still matches. Other refs, including packed refs, are never writable
by the turn. The adapter requires an attached branch with no staged changes at turn start. It refuses sparse or
assume-unchanged entries before launching a model. It preserves local ignore rules and does not
copy remote credentials or executable Git settings. Uncommitted files remain in the checkout.
The private index and refs do not carry across turns. If publication is interrupted between the
ref and index updates, run `PHASE_ENGINE=codex sdd preflight` in the mission checkout before
restarting. It finishes the recorded index update only if the branch still matches the receipt.
If preflight cannot verify the prepared index, preserve the branch, the index, and the receipt
it names. Do not clear the lock or the receipt to retry. Inspect the recorded old and new refs
and the staged differences before deciding how to restore the expected index and retain any
work staged by the operator.
Other registered checkouts which do not contain the mission checkout are mounted read-only.

When the kit is its own target, the gate, autonomy and preflight tests use real loopback
connections when available. If the sandbox denies socket creation or binding, those tests
inject the TCP and HTTP replies and still check the runner's verdicts and escalations.
The ledger tests use a writable control outside `/tmp` and supply their own Git identity.

The TICKET role can reach Atlassian Cloud and requires a real mission branch before launch. At PR, the runner hands off to the
worker's separately authorized `pr` act. This keeps remote publication and merge out of a
Codex phase's shell permissions. The worker verifies the resulting PR through the existing gate.
The Codex preflight requires the Codex versions of the skills used by
the pipeline in an active skill directory. Codex CLI 0.172.0 keeps the existing checkout
`.agents/skills` tree read-only under its native workspace policy. The standalone Jira close session is Claude-only.

After worktree preflight and queue selection, the worker obtains the delegated run cap and
signature digest from `run-grant`. Admission and budget use the same signed copy. The selected
engine must match the campaign harness in that copy and the engine loaded by preflight and the runner. The runner
rechecks the live signed terms and expiry before each paid session, alongside the existing
Claude cap reload and Codex config, model and cost checks. A changed grant stops the launch until the worker
revalidates it in a new invocation. An assisted launch still requires approval of the same ask
and cap.

### A campaign directory

The Codex runtime guard discovers its campaign from the mission ID and then reads its delegation
from `docs/campaigns/<id>/` or `docs/superpowers/campaigns/<id>/` in the primary Git checkout. It
refuses ambiguous copies and ignores stale delegations in mission worktrees. The worker's user
commands that take a campaign directory still read the path the caller supplies.

The worker uses `git worktree list --porcelain -z` to read the inventory for budget, queue,
pager checks that use the inventory, and the `codex-plan` and `codex-run` guards. The
NUL separators preserve spaces and newlines in checkout paths. Only these reads require
Git 2.36+ (or a build with equivalent support). A failed listing stops the act, even
after partial output, and the diagnostic gives the command, its exit status and the
required capability. The separate Codex budget check still refuses a Git common
directory containing a newline as a ledger identity.

Any directory of the target repo — the convention is `docs/campaigns/<YYYYMMDD>-<slug>/`, and the
kit's own live under `docs/superpowers/campaigns/` — holding three files. No config key names it:
the campaign verbs take it as the first argument. `pr-grill`, `pr-ready`, `review-ci` and `review-findings`
take the mission directory, and the internal `codex-run` guard takes `--mission <dir>`. The
worker finds the repo root by `git -C <dir> rev-parse --show-toplevel`. `HANDOFF_DIR` comes
from that root's `.sdd/config.sh`,
read in a subshell that stands in the root, so a relative include resolves against its own
checkout. `ON_ESCALATION_CMD` and `BUDGET_MISSION_USD` are read the same way, but in the
`.sdd/config.sh` of the root and of each linked worktree that holds a mission of the campaign at the
root's `HANDOFF_DIR`, and of no other — the narrow set: `sdd run` runs a mission in its worktree and
reads that checkout's file (rule 6 of the effective level, and `budget`), and a worktree that holds
no mission of the campaign runs no `sdd run` of it, so its file, which sourcing would execute, is
never read. A worktree of the set whose `HANDOFF_DIR` is not the root's, the two compared as the
runner reads them (every leading `./` and every trailing `/` dropped), stops `budget`
(`no spend — …`), `next` (`unread: …`) and `level` (`unread: …`, for a signed level above
`assisted`; an `assisted` delegation reads no worktree), rc 1 and naming both files: the runner
there would look for its missions elsewhere.

- `campaign.md` (`templates/campaign.md`): frontmatter `campaign:` (the id, the directory's name),
  `title:`, `date:`, `harness:`, `plan_model:` and `exec_model:`; then the heading `## Lotes` over a
  table with one row per lot in queue order — `L<n>`, a title, a ceiling (`-` or a level name) and
  an item count —, and one `### L<n>` per lot with its items as `- [ ] <title>`. A `◆ ` right after
  the box marks an item whose open choice the planner makes and the pull request lists for the
  owner's acceptance.
- `delegation.md` (`templates/delegation.md`): only the frontmatter is read — `campaign:`, `level:`,
  `lots:` (`all`, or lots of the table of the `campaign.md` beside it, separated by spaces),
  `expires:` (`YYYY-MM-DD HH:MM`, local time),
  `budget_mission_usd:`, `budget_campaign_usd:`, optional `allow_unknown_cost:` and `signed:`.
  A value is the text after the first
  `: `, trailing blanks removed, no quotes; a `<…>` placeholder of the template is therefore
  illegible. The id is the directory's name: the `campaign:` of this file and of the `campaign.md`
  beside it are both read against it, `.`, a trailing slash and a symlink naming the directory
  itself, so a campaign renamed or copied under another name answers `assisted` until both files
  say the new name.
- `journal.md`: one line per event, append-only, its instant taken from `date`. No verb reads it;
  it is the trail of what the session did.

A lot finds its mission through the mission's own artifact: `00-missao.md` declares `campaign:` and
`lot:` in its frontmatter (two optional keys of `templates/missao.md`), and its `branch:` names the
pull request. There is no state file: the next act is derived from the queue, the missions and the
pull requests. A mission is found on disk, in the checkout of the campaign and in every linked
worktree of its repo, since a lot's mission runs in its own worktree until the merge; and after the
merge in the base, the tree of the upstream of the branch the campaign's checkout has checked out,
read through git (`for-each-ref`, `ls-tree`, `show`) as the last fetch left it. So a merged mission
whose worktree was removed while that checkout was behind is still the campaign's: `next` does not
plan its lot again and `budget` still counts its spend, and a mission on disk and in the base is one
mission. An upstream that is set and does not read stops `budget`, `level` and `next` with rc 1,
naming it — an upstream `[gone]` among them (as `%(upstream:track)` prints it: the remote branch
deleted after the merge and pruned by a fetch), whose ref `%(upstream)` still prints and whose
`git ls-tree` exits 128; a checkout on a detached HEAD or on a branch with no upstream reads no
base, and a mission merged after the last fetch is not in it until the next one.

### The ladder and the table of acts

Five cumulative levels, one definition in the program: `assisted` < `pr` < `plan` < `merge` < `full`.
A name outside the ladder is no level. The table of acts is the second definition, written
positively: an act is allowed because the table names a level at or below the effective one, never
because nothing refused it, and a word the table does not name is rc 2, never "allowed".

| Act | Lowest level that grants it |
|---|---|
| `run`, `pr`, `review` | `pr` |
| `plan` | `plan` |
| `merge`, `postmerge` | `merge` |
| `approve` | `full` |

Under `assisted` the session proposes each act and waits for the owner's yes.

**The effective level** (`sdd-worker level`) — the first rule that matches decides:

1. no `delegation.md` → `assisted — no delegation`;
2. illegible — one of the six keys missing or empty, a `campaign:` here or in the `campaign.md`
   beside it that is not the directory's name (no `campaign.md` included), a level off the ladder,
   a `lots:` that is neither `all` nor a list of lots the table of that `campaign.md` has (the
   template's `<all, ou L1 L2 …>` among them: its first word is no lot), an `expires:` that is not `YYYY-MM-DD HH:MM` or that the clock does not have (`date -d` has to
   give it back as written, so `2026-11-31 10:00` and `99:99` are refused), a ceiling that is not a
   number → `assisted — illegible`;
3. `signed:` empty → `assisted — unsigned`;
4. the digest in `signed:` differs from the one recomputed → `assisted — edited after signing`;
5. `expires:` not after now → `assisted — expired`;
6. above `assisted`, with `ON_ESCALATION_CMD` empty in the `.sdd/config.sh` of the campaign's
   checkout or of a linked worktree that holds a mission of the campaign, or no config at all →
   `assisted — no pager`, naming that file: the campaign's checkout first, then each of those
   worktrees, since `sdd run` runs a mission in its worktree and pages from that checkout's file
   (the set `budget` reads); a set that does not read — `git worktree list` fails, or a worktree of
   the set sets another `HANDOFF_DIR` — is `assisted — unread: …`, and `level` leaves rc 1;
7. with `--lot`: a lot outside `lots:`, or with no row in the table → `assisted — lot not covered`;
8. with `--lot`: a lot ceiling lower than the signed level → that level, `— capped by the lot`. A
   ceiling never raises the level, and one that is not a level caps the lot at `assisted`;
9. otherwise the signed level, `— signed until <expires>`.

Before granting a level above `assisted` in either of the last two cases, the worker checks the
clock again. A delegation that expires while the worker reads the checkouts returns
`assisted — expired`, even if the lot would otherwise cap the level.

Every rule reads ONE copy of the two files, made before the first: the digest is checked over the
copy and the level, the lots and the ceiling granted are read from it, so an edit landing while the
verb reads is never granted under the old signature, and the next call reads it as edited after
signing. A copy that cannot be made (no `TMPDIR` to make it in) is `assisted — unread: …`, rc 1.

**The lot of an act.** `allows` answers at the effective level of the act's lot, and the lot of an
act on a mission that exists — `run`, `pr`, `review`, `merge`, `postmerge`, and `approve`, which
`sdd approve` runs on a mission already planned — comes from the mission: `--mission <mission-dir>`
names the mission's folder, the one `pr-ready` reads, and the lot is the `lot:` of its
`00-missao.md`, never a word of the call. A `--lot` the session passed was a label:
`allows <campaign-dir> merge --lot L1` over the pull request of the `L6a`, capped at `plan`,
answered `allowed`. Only `plan`, which comes before the mission it makes, is asked with `--lot`. A
call with neither flag, with the other one, with an empty value, or with a folder that holds no
`00-missao.md` is rc 2, naming what the act takes; a mission whose `campaign:` is not the
campaign's, or whose `lot:` is empty, asks, `assisted`, naming its file, and so does one whose lot
is outside `lots:` or the table (`… — lot not covered: …, the lot: of <file>`): none is read as an
act with no lot, which would answer the signed level over every ceiling. The folder is read where
the call points: one outside the campaign's missions that declares its campaign and a lot is read
as a mission of that lot.

**The signature.** `sdd-worker delegate` prints what it grants: the six required `key: value` lines,
then `allow_unknown_cost` if nonempty, followed by `harness` and `exec_model` when it is `true`.
It finishes with one `ceiling <lot>: <ceiling>` line per row of the lots table of `campaign.md`, in
the order of the queue. It asks `Sign this delegation? [y/N] ` on stderr and reads one line of
stdin. Only `y` signs: it writes `signed: <YYYY-MM-DD HH:MM> <digest>`, the digest being the first
12 hex of the `sha256sum` of those lines, in that order, each ending in a newline — so a delegation
edited after signing is no delegation, and neither is one whose campaign lifted or lowered a lot's
ceiling, or gained or lost a lot, after it. A lot's ceiling is what keeps its approval from being
delegated, and it lives in a file the owner does not sign: the digest is what puts it under the
signature. A lot's title and count and its items are not signed, since the campaign strikes them as
it goes. It does not commit; its last line names the `git add` and `git commit` to
run. No character on stdin is rc 66 and writes nothing, the contract of `sdd approve`; an illegible
or already expired delegation is refused before the question, with rc 1. An edit saved while the
signature is being prepared and detected before the final move makes the command refuse (rc 1).
Finish editing before running the signing command. `level: assisted` may be
signed, and grants nothing.

**The clock.** One function gives the instant, `date '+%Y-%m-%d %H:%M'`. The seam `SDD_WORKER_NOW`
replaces it only when it is **later** than the real clock: it lets the sensor move time forward and
watch a delegation expire, and it never brings an expired one back.

### The worker verbs

A call of the wrong shape, an unknown verb or a directory that is not there prints the usage on
stderr and leaves rc 2 for ordinary calls. A Codex guard can refuse an unavailable directory with rc 1. The reason of an answer comes after ` — `.

| Call | Stdout | rc |
|---|---|---|
| `sdd-worker headless <campaign-dir>` | verified campaign supervisor and log path | 0 launched; 1 refused; 2 invalid arguments; 75 campaign lock held |
| `sdd-worker delegate <campaign-dir>` | the six keys and the lot ceilings, then `signed <file> — commit it: …` or `not signed — <reason>` | 0 signed, or the answer was not `y`; 1 illegible, expired, changed after it was shown (it signs the terms it showed) or while the signature was written, or a write that failed; 66 nothing on stdin |
| `sdd-worker level <campaign-dir> [--lot L<n>]` | `level <name> — <reason>` | 0; 1 on `assisted — unread: …`, when the checkouts of the campaign do not read or no copy of the terms can be made |
| `sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`, and `sdd-worker allows <campaign-dir> plan --lot L<n>` | `allowed <act> at <level>`, or `ask <act> needs <floor>, effective <level> — <reason>` | 0 allowed; 1 back to the owner, a mission of another campaign, with no `lot:` or with a lot not covered among them; 2 not an act, no flag or the flag the act does not take, or a folder with no `00-missao.md` (every act is of one lot, and the lot's ceiling is the act's) |
| `sdd-worker budget <campaign-dir>` | `campaign US$ <spent> of <ceiling> — <n> mission(s); mission cap US$ <cap>` | 0 below the campaign ceiling, with room for one run; 1 at or above it, with less of it left than the signed mission cap (`no room — …`), no ceiling or spend to read (`no spend — …`, the checkouts or the base that do not read among them), or `no mission cap — …` when the signed mission cap is zero or below one cent, or the config of the campaign's checkout or of a mission's worktree would beat it |
| `sdd-worker codex-plan <campaign-dir> --lot L<n>` | no output on success | 0 when signed Codex terms permit planning that lot and the strict ledger check passes; 1 on refusal (reason on stderr); 2 on a malformed call |
| `sdd-worker next <campaign-dir>` | `<act> <lot> <mission or -> — <reason>`, and `ahead plan <lot>` when the lot after a run or a review has no mission yet | 0; 1 on a `stop` line (`stop - - — unread: …` when the checkouts or the base do not read); 3 when `gh` did not answer |
| `sdd-worker pr-grill <mission-dir>` | numbered grill decisions from the committed mission, or no output when there are none | 0 rendered; 1 unreadable mission or choices; 2 invalid arguments |
| `sdd-worker pr-ready <mission-dir> <pr>` | `ready <full head sha>`, or `not-ready <item>: <reason>` | 0 ready; 1 not ready; 3 when `gh` did not answer |
| `sdd-worker review-suite <mission-dir> <head>` | admits the checkout, verifies the resolved mission directory, runs the full configured suite and may emit evidence after the final checkout check | 0 suite passed on that checkout; nonzero admission, suite or checkout check failed |
| `sdd-worker review-ci <mission-dir> <pr>` | suite output and `local/ci <head sha> <result> (TEST_CMD rc <code>)` after publication | 0 suite passed and status published; 1 refused or suite failed; 3 GitHub evidence unreadable or write unverified |
| `sdd-worker review-findings <mission-dir> <pr> [--resolve]` | review, thread and follow-up comment records as JSON lines, or a reason why findings remain | 0 complete inventory or no findings left after resolution; 1 refused or pending; 3 incomplete GitHub evidence or unverified write |

For Codex campaigns with incomplete billing the normal total starts with `campaign known US$`, also used after
`no room —`. When legible terms opt into `allow_unknown_cost: true` but lack a valid signature,
the budget reports `no cost exception — …`. An unapproved or unsupported unknown-cost row gives
`unknown cost — …` with a separate `billing — known US$` line. Both refusals leave rc 1 and are
distinct from reaching a known ceiling.
Delegated Codex planner turns also add launch and usage receipts to the campaign budget,
even before a mission file exists. Codex budget matches a recorded repository identity when
provided and retains older mission rows without a repository field.
Claude and legacy campaigns continue to sum the measured costs without applying the Codex
unknown-cost gate.

**`budget`** sums, with `jq` (never `awk`), the selected `cost_usd` rows in
`${SDD_STATE_DIR:-$HOME/.sdd}/autonomy-log.jsonl`. Session, paid close and Codex launch rows
record the campaign from the mission frontmatter captured before dispatch. Codex PLAN receipts
already carry it. An explicitly attributed row must match the Git repository and campaign even
if its mission is no longer on disk. Legacy rows without a campaign count only for discovered
missions, and never if they name another repository. Both paths select each row at most once.
The worker strips leading and trailing slashes from ledger mission names, matching the runner's
mission identity without relaxing repository or campaign attribution. For a delegated Codex phase,
the mission ceiling compares the exact ledger amounts to the configured mission cap, independently
of the cent-based campaign headroom and display.

The displayed mission count is the inventory, not the number of historical missions in the
ledger. The inventory reads folders under the repo's `HANDOFF_DIR` whose `00-missao.md` declares
that campaign, in the checkout, linked worktrees and the locally recorded upstream (a
`git worktree list --porcelain -z` that fails is `no spend — <the call> failed (rc <n>)` with
the required Git capability, and an upstream that does
not read is one of three lines: `no spend — the upstream of <checkout> does not read: git
for-each-ref failed (rc <n>)`, with no ref to name, when the branches do not list;
`no spend — the upstream <upstream> of <checkout> does not read: git ls-tree <upstream> failed
(rc <n>)`, or `git show <upstream>:<path>` in the place of the `ls-tree`, when its tree does not
read, an upstream `[gone]` among them; and `no spend — no copy of the upstream <upstream> of
<checkout> could be made under <TMPDIR>` — each rc 1, never a smaller sum). Money is counted in
cents: the sum and the ceiling each go through `* 100 | round` before
they are compared, so `0.10 + 0.70`, a binary `0.7999999999999999`, reaches a ceiling of `0.80`, and
both are printed from those cents. An absent ledger is zero spent. The mission cap it prints is the
signed `budget_mission_usd:` as written, never rounded (`%.2f` would print `0.004` as `0.00`, the
runner's no ceiling): the value the session passes to `sdd run` as `BUDGET_MISSION_USD`. The runner
sources the `.sdd/config.sh` of the checkout it runs in over that environment: a line there that
assigns the key wins (the starter assigns `150`). The session runs it in the mission's worktree,
and a worktree cut from a commit that still has the line keeps it after the owner deletes it in the
campaign's checkout. So `budget` reads the file of the campaign's checkout and of each worktree
that holds a mission of the campaign (the narrow set), each from its own checkout, the way the
runner does, with the signed cap exported so child processes started by the config also see it.
It answers `no mission cap — <file> sets
BUDGET_MISSION_USD=<value>, …`, rc 1, naming the first file whose value the runner would apply
above the signed cap or at zero (no ceiling), or would refuse — the runner takes digits and at most
one dot, so `1e2`, `+5` and a blank, which `jq` reads as numbers, are `… which sdd run refuses as no
number`; one at or below it is the stricter ceiling, and holds. A signed `budget_mission_usd:` of
zero is no ceiling for the runner too, and one below one cent is no cap the cents can hold: each
stops `budget` before any `.sdd/config.sh` is read, naming the delegation: `no mission cap —
<delegation.md> signs budget_mission_usd: 0, …`.

The worker runs preflight in the mission's worktree with the engine planned for launch. Only
launch receives the signed cap. A failed preflight starts no runner. For the kit under Codex,
preflight must also report `TEST_CMD ran green`. Before starting the PID, the worker rereads
the campaign budget, the selected run and the permission. Assisted consent remains valid only
for the same request, launch and cap.

Delegated Claude `sdd run` and `sdd retry` reread the cap after the gates and before opening a
session. The effective cap must be positive, fit the signed limit and leave room for the known
mission spend. A config that cannot be loaded stops the launch. Codex does not reload a
changed file in the existing runner. The worker only considers a new invocation for a verified
cap-only reduction, after rechecking permission, both budgets and preflight.
See the [worker's run procedure](../commands/sdd-worker.md#run).

For delegated Codex lookahead, the worker treats `ahead plan <lot>` as a suggestion unless a
resume handoff references the owner's written request for this campaign. The run procedure
checks the live checkout owner against the launch PID and rereads the queue, budget and
authority before starting the relay. A local fragment must still resolve to a unique ATX heading
outside code and raw HTML blocks, including comments. Headings are counted relative to their
list item, including those on the marker line. A fence lookalike inside raw HTML
does not hide headings after the block. Raw HTML stops at its item's end, even when it starts
on its parent's line. A custom tag can continue the outer item's paragraph, but a thematic break
ends it. During list scanning, only the start of each run of equal markers is tested for a thematic
break. A list fence cannot hide headings after its item ends.
A local file that changes during dispatch prevents the start without replacing the runner's verdict.
The primary Git directory binds one separate worktree and relay mission per campaign and lot before a draft exists.
The relay's first turn names the lot and points to `campaign.md` in the primary checkout,
even if the reserved worktree's base has no copy of the queue.
Concurrent and resumed workers reuse that identity, including when another worker creates
the reservation during a budget check. A checkout without a reservation or one that does not
match it is refused. The successor is only a draft until the predecessor merges, the updated
base and plan are checked and approval is authorized. Ancestry is tested against the base and
checkout head captured before those checks, and both commits must still match afterward.

**The campaign ceiling applies to known costs.** Below the ceiling, `budget` compares the remaining
cents after known spend with the signed mission cap. It rounds fractional cents in the cap up and
does not use `%.2f` or a binary product (`1.10 * 100` is `110.00000000000001`). If less than one mission
cap remains, it exits 1 on the line
`no room — campaign US$ <spent> of <ceiling> leaves US$ <left>, below the mission cap US$ <cap> …`,
or its `campaign known US$` form. Equal headroom permits the run, which could use all the remaining
known budget. The cap compared is the signed one, because what the runner applies never passes the signed
cap. A config above it stops `budget` first. The campaign may end with up to one mission cap unused.
Unknown Codex charges and reference estimates are not part of the sum. Neither are unattributed
mission costs or the spend of the orchestrating session and its subagents. A runner phase can
overshoot its own cap and the campaign ceiling, as described in Declared limits. `budget` does not
know the next act, so the stop applies before every act, including merge.

**`next`** walks the lots in table order and stops at the first one not merged: no mission → `plan`;
a mission whose `aprovacao:` the runner's `gate_PLAN` would not admit (only `auto` and `humano-…`
pass) → `approve`; approved, with no pull request on its `branch:` → `run`; an open pull request →
`review`; only closed ones → `stop … pull request closed without merge`; every lot merged →
`done - -`. The pull requests come from `gh pr list --head <branch> --state all --limit 1000
--json number,state,isCrossRepository`, run in the campaign's checkout. Only the repository's
own count: `--head` matches a branch's
name alone, and a pull request from a fork's branch of the same name (`isCrossRepository` true) is
never the lot's. The merge is read before the approval: a lot whose pull request merged is done even
when a copy of its mission left in an old worktree is not approved, and a mission that names a
branch is asked about even when it is not approved. Declared limit: `--head` matches a name, never
its use, so a merged pull request of an earlier use of the same branch name makes the lot done;
measured on 2026-11-19, 0 of 161 merged pull requests of the kit share a head name with another of
its 162 pull requests, so it stays a limit and not a fix. The measure is
`gh pr list --state all --limit 1000 --json state,headRefName --jq '. as $a | [.[] |
select(.state == "MERGED")] as $m | [$m[] | .headRefName as $h | select([$a[] |
select(.headRefName == $h)] | length > 1)] |
"\(length) of \($m | length) merged, \($a | length) in all"'`, run in the kit's checkout, which
printed `0 of 161 merged, 162 in all`. If any page fails, the answer is malformed, or the list
reaches the 1,000-entry limit before filtering forks, `next` returns rc 3 with no act. An
incomplete read never becomes "no pull request", which would send the session to run the lot
again. Two missions on one lot, an approved
mission with no branch, no `campaign.md`, a `campaign:` in it that is not the directory's name (an
empty one and the template's placeholder among them, both values named) and an empty queue stop,
with rc 1.

**`pr-ready`** reads the pull request head (`headRefOid`) and requires eight items on that one sha,
naming the first that fails:

1. `review`: the round is the one **committed at the head**, never a copy on disk: the mission
   folder holds nothing `git status` lists (modified, staged, untracked or ignored), and
   the local head check ties the round to the merge. The newest `40-review-r<N>.md` of the
   mission folder, by number, names `reviewed_head: <sha>` in its frontmatter; every `Grade` cell
   under `### Overall Grade`, the row split as `gate_REVIEW` splits it (a `\|` is a pipe of its
   cell), is exactly `A`, the header and the separator known by the shape of the line (the
   separator's every cell `:?-+:?`, the header the first row, its criterion `Criterion`), never by
   the grade; the table has a row for each of the eight names of the table of
   `templates/review.md` (the seven criteria and `Overall`: `REVIEW_CRITERIA` in both readers, held
   equal to the template by `tests/check-worker.sh`), found by the criterion cell with its `*` and
   backticks removed, never counted, so a round that leaves one out is not ready and the reason
   names it: an `A` in every row present is not an `A` in every criterion, and a row beyond the
   eight is held to `A` like the rest; no `Rationale` cell, and not the `gate:` of the
   frontmatter (absent included), is a fill-in by the rule
   `gate_REVIEW` applies (`placeholder`, copied into the worker and held equal to the runner's by
   `tests/check-worker.sh`); the reviewed head is an ancestor of the head (the head itself
   included); and every commit of `<reviewed_head>..<head>`, each against each parent, touches only
   paths under the mission folder (`git diff-tree -r -m`, no rename followed), so a change undone
   later and the resolution of a merge count;
2. `codex`: of the comments of `chatgpt-codex-connector[bot]`, read with `--paginate`, the newest
   one carrying `codex-review-state:v1` parses and is for the head, `completed`, with
   `has_unresolved_findings` false; a newest one that does not parse is not ready, never an older
   one read in its place. A receipt anybody else posts does not count. Another bot's absence
   neither blocks nor counts as a review, but any submitted review is checked below;
3. `findings`: no active `CHANGES_REQUESTED` for any reviewer, even with no inline comments,
   and no review body with an unhandled finding. An approval from another reviewer or a later
   plain comment does not clear a request. A later approval by the same reviewer or dismissal
   of the request in GitHub can clear it. A blank body or a whole-body acknowledgment such as
   `Approved.` or `Aprovado.` needs no disposition. An approval that also asks for a fix still counts
   as a finding.
   Other bot bodies require a disposition in the committed round with the review ID, the
   current fingerprint, an evidence commit in the head's history and an explanation. A new
   finding or edited body does not reuse an old disposition;
4. `threads`: every page was read and every review thread is resolved. Both inventory and
   readiness reject malformed comment metadata, even on a resolved thread. Only an already resolved
   thread may omit the comments field. A resolved thread with a disposition in the round still has to
   match the finding recorded there. A terminal CodeRabbit acknowledgment on a resolved thread
   can recover the exact prior finding only with the authenticated worker's original reply.
5. `mergeable`: the pull request is `OPEN` and `MERGEABLE`;
6. `head`: the local `HEAD` is that sha;
7. `local/ci`: the newest status on that sha in this context from the authenticated GitHub
   account used by the worker is `success`. The worker reads all status pages. Missing,
   pending, failed or unreadable evidence does not allow a merge, and neither does a success
   from a different account or sha;
8. `grill`: if the committed mission has numbered grill decisions, the PR body starts with
   the same section. The `pr` act publishes it using `sdd-worker pr-grill`. The gate compares the
   actual numbered decisions and their recorded answers, including repeated answers, ◆ choices,
   Markdown escapes and code blocks that belong to a choice. Root ordered choices can use either
   a dot or a closing parenthesis. Fenced examples outside the choices,
   including fences in list items, do not count. A list starting at a number other than 1 cannot
   interrupt a paragraph and hide the following section heading. Two real decision sections
   block publication and merge.

#### Review suite evidence

A REVIEW can reuse the full kit suite only from the runner's current boot or the worker's
`review-suite` result for that invocation. Evidence production is enabled for `sdd_agents` with
`TEST_CMD=tests/run-all.sh`. Other configurations run the configured suite without an offer.
The mission directory argument accepts a trailing
slash or `/.`. The reviewer verifies the producer's original log
against the same clean checkout, HEAD, configuration, command and execution environment.
Verification includes the actual bytes and modes of tracked files. Ignored files outside
`.sdd/logs` prevent a reusable proof.
Missing or changed evidence makes the reviewer run the full configured suite. The round's
`gate:` records the suite's rc and original producer and log when reused, independently of the
Check verdict. Runner gates revalidate after the phase.

The `review` act supplies this status with `sdd-worker review-ci <mission-dir> <pr>` after pushing
the finished round. It checks that the open PR head equals the clean local checkout, writes
`pending` to that sha, and runs the committed `TEST_CMD` in a temporary detached checkout of that
sha, with ignored inputs copied from the local checkout. When `/var/tmp` is unavailable, the kit's
ledger probe uses `SDD_MUTATION_FIXTURE_ROOT` for its external witness. The worker defaults it to the
original checkout. If that checkout is under `/tmp`, provide a writable directory outside `/tmp`.
Preflight and `review-ci` skip leading comments and refuse placeholders. For simple lists, the
classifier follows conditional execution before accepting a suite. If the suite
never completes or tracked content changes in the test checkout, the worker leaves `local/ci` pending.
It publishes `success` or `failure` from the suite's exit code only if the PR and original checkout
still match. A different sha requires a fresh run. Use the same
GitHub account to publish and verify the status. If GitHub refuses the write or its result cannot
be verified, the review act stops with a diagnostic.

The `ready <sha>` line is what the session passes to `gh pr merge --merge --match-head-commit`. The
method — a merge commit, never a squash — belongs to the command that merges, and
`commands/sdd-worker.md` writes it. The items are read one after the other, never at once, so
the session reads `pr-ready` again before granting the merge on that exact head. The grant reads
the mission identity from disk and the head with the same reader and rejects a different slug,
literal campaign ID or lot. In assisted mode the
owner's yes is for the exact campaign, lot, mission and repository-specific PR command including
its head sha. After the wait the merge procedure rechecks budget, authority and readiness and
requires a new yes if that request changes.

The `review` act runs `sdd-worker review-findings <mission-dir> <pr>` to collect the complete
review and thread inventory before the round. It records dispositions as
`review-disposition <review|thread|comment> <id> <fingerprint> <full-evidence-commit> <finding and evidence>`
in the round. `sdd-worker review-findings <mission-dir> <pr> --resolve` uses the round on the
clean, published PR head. For a single bot finding in an open thread with verified evidence, it
replies with the commit. Before resolving the thread, it fetches the thread again, verifies the
unchanged finding and the exact reply from the authenticated worker, and rechecks the open PR head.
The same checks apply when reusing a reply left by an interrupted attempt. It then reads the
resolution back. Before returning success, it checks the open PR head and fetches all review and
thread pages again, including when there were no threads to resolve. If the first inventory was
empty, the final check consults the committed history for any threads it now sees. Human or
ambiguous findings stay pending. The worker reads every comment page for longer threads and refuses incomplete or
inconsistent snapshots. A resolved thread with a worker reply keeps its original disposition and
reply checks. Each additional bot comment needs a disposition bound to its thread, exact comment
and evidence commit in the PR history. A historical thread or follow-up disposition identifies the
handled thread regardless of its comment count. Readiness requires current evidence and refuses a
known follow-up in the finding or reply position. Resolution checks these positions before posting or
resolving a thread. A follow-up recorded in the newest round but absent from GitHub stops readiness.
A later human comment in that thread still needs a reviewer.
An unreadable page or failed verification stops the act.
GitHub does not make the read and write atomic, so the merge act still reads the
evidence again immediately before merging.

**`reviewed_head:` is one key for two programs (ADR 0023).** Since `20261119-l1b-a-rodada-delta`
`templates/review.md` names it, the REVIEW rounds of `sdd run` write it, and `gate_REVIEW` checks it.
`pr-ready` still asks for more: every commit after it touches only the mission folder. The DOCS
phase writes outside that folder, so after a run `pr-ready` still waits until the session makes its
own round over the head. The owner's bar is higher than the pipeline's (every criterion A, no
tolerance for prose), and the worker's round is what applies it. For a mergeable PR, the review
act asks `sdd review-base <mission>` on the published head without merging the base just because
it advanced. A conflict takes the authorized integration route, then the act reads GitHub and
selects the scope again on the published head. Scope selection rejects untracked files even when
the local Git configuration hides them from its default status. Unknown mergeability or an
unreadable PR cannot start a round. A round `gate_REVIEW` passes may fail `pr-ready`; never the reverse on the grade
alone.

### Declared limits (ADR 0022)

- The signature proves an answer on stdin, not a person: an agent with a shell passes, the limit
  `sdd approve` has too.
- The ceilings read the ledger of this machine, and the spend of the orchestrating session and of
  its subagents is outside both.
- The campaign ceiling holds against the mission caps, not against the runner's overrun: the
  runner reads its spend before a phase opens, so a phase may spend past `BUDGET_MISSION_USD`, and
  the campaign past its ceiling by that much. The room `budget` keeps is one run's, and the loop
  launches one run at a time.
- `budget`, `level` above `assisted`, and `next` source the `.sdd/config.sh` of the campaign's
  checkout and of each linked worktree that holds a mission of the campaign, and of no other (the
  narrow set, the owner's choice in the r5): a worktree with none runs no `sdd run` of the
  campaign, and its file is never executed. Two consequences: a worktree whose branch carries a
  merged copy of a mission of the campaign holds one, and is read; and a worktree whose
  `HANDOFF_DIR` is not the root's keeps its missions where the root's does not look, so it is out
  of the set, its missions are not counted, and its file is not read.
- The base those verbs read is the upstream of the branch the campaign's checkout has checked out,
  as the last fetch left it, read at that checkout's `HANDOFF_DIR`; its `.sdd/config.sh` is never
  sourced, since no `sdd run` runs in it. A detached HEAD or a branch with no upstream reads no base,
  and a merged mission whose worktree was removed is then found nowhere until the checkout takes the
  base in; a branch whose upstream is not the base reads that branch's tree.
- Old ledger rows with no campaign cannot be attributed after the mission disappears from the
  worktrees and upstream. No historical rows are rewritten. If a legacy row also has no
  repository identity, a discoverable mission with the same id is the only available match.
- In a target whose `.sdd/config.sh` assigns `BUDGET_MISSION_USD` above the signed cap, or leaves
  `ON_ESCALATION_CMD` empty, the worker only fails closed (`no mission cap`, `assisted — no pager`):
  the file wins over the environment, and making the signed values win there needs the runner's
  config precedence, which ADR 0022 does not change.
- `pr-ready` reads its items one after the other: a status, a receipt, a thread, the PR body or the mergeability can
  change between two reads on the same sha, and `--match-head-commit` holds the sha only. A ready
  is good for the merge that follows it at once, never for one later.
- `sdd approve` under `full` still writes `humano-YYYY-MM-DD`; the trail is the campaign journal.
- Visual acceptance is never the worker's. Deleting a branch or a worktree, and pushing to the
  default branch, are in no level.
- A mission of the kit runs by `sdd run` in the mission's linked worktree, through the `sdd` on the
  PATH — the main checkout, which the mission does not edit; from the main checkout it stays
  forbidden. The kit's `gate_PR` leaves rc 2 when only the mutation stamp is missing, which the
  worker reads as it reads an rc 0: the pull request is open, and its `pr` act comes next.
