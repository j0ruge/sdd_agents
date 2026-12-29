# Failure modes

What breaks, how the kit reacts, and what **you** do. Ordered by expected frequency.

General rule before any diagnosis: run `sdd status <mission>` and `sdd why <mission>`.
The runner can tell you which gate it stopped at and why — do not guess.

---

## CHECKOUT-BUSY or an owner that died

**Symptom:** a gated or mutating command returns 75 and `CHECKOUT-BUSY`. This is an admission
refusal, so it does not trigger `ON_ESCALATION_CMD` or record a blocked mission/session.

**What you do:** run `sdd status <mission> --no-gates`. Its `CHECKOUT-OWNER` line identifies the
checkout, public owner, supervisor, command, requested mission and start time. Full `status`,
`phase` and `why` run gates and therefore also require ownership. Use an independent worktree
for independent work, or wait for the current execution and its descendants to finish.

The owner PID may already be dead while its supervisor still waits for a child. This includes
children that closed inherited descriptors, called `setsid` or double-forked. The lock releases
automatically after the last descendant exits, even after SIGKILL of the public owner/worker.
A server left in the background keeps ownership; since #234 the supervisor names it once, a second
after the worker exits (`sdd <command>: done, but 1 process it left running holds the checkout; …`,
then `pid <n>: <executable>` — the kernel's name for it, never its arguments nor its `argv[0]`, which
may carry a credential; `ps -o args= -p <n>` shows them on your own terminal), so you know which task to stop through its normal shutdown path. Do not delete the lock file or kill the supervisor to force entry: that defeats exclusion.
Stale JSON without a live lock is harmless and does not require manual cleanup.

**CHECKOUT-UNAVAILABLE:** coordinated execution requires Linux 5.3+ procfs, Python 3.9+ and kernel
`flock`/subreaper/pidfd support, with pidfd syscalls allowed by seccomp, and a procfs that
enumerates task children (`/proc/<pid>/task/<tid>/children`, `CONFIG_PROC_CHILDREN`). Admission probes these
before running config or a paid session.
The message names the failed requirement (`os.pidfd_open is missing from this Python build`,
`… was denied`, no task children enumeration, `Python 3.9+`) and the interpreter — the `python3` the
`PATH` resolved, its `sys.executable` and version — because the usual cause is not the kernel but a
`python3` earlier on the `PATH` (a uv/pyenv build without `os.pidfd_open`) while `/usr/bin/python3`
serves. When `/usr/bin/python3` passes the helper's own check (`sdd-coordination.py capable`:
version, the pidfd calls, task children, the subreaper, a `flock`) the refusal prints the remedy,
`PATH=/usr/bin:$PATH sdd <the same command>`; the runner only probes that interpreter, never uses it.
An interpreter that fails the check gets no remedy — a kernel or seccomp refusal gets none either,
because switching Pythons cannot fix it.
Otherwise install the required runtime or use a supported Linux environment. Help and version do not
need the supervisor. This is local coordination, not a filesystem permission boundary against
external tools or deliberate interference with the supervisor.

---

## The session cannot execute commands

**Symptom:** the EXEC phase commits nothing; the session log says *"This command requires
approval"* or *"command blocked"*. The gate fails with "1 of N increments still to execute"
forever.

**Cause:** `--permission-mode acceptEdits` auto-approves **file edits**, not `Bash`. Without
`--allowedTools`, the session reads but does not run the suite and does not `git add`.

**How the kit reacts:** `sdd preflight` catches this before any mission — it fires a real headless
session with the same flags and demands it execute a command.

**What you do:** check `ALLOWED_TOOLS` in `.sdd/config.sh` (default `Bash`). This was the first
structural defect the kit found in itself, in the fixture mission `20260814-dry-run-completo`.

---

## The phase cannot read what the boot names

**Symptom:** the mission journal carries `DENIED  <PHASE>  tool=Read  path=…` lines; a TICKET ends
`handoff-blocked` saying it could not read a template or the `ticket` skill's references; a REVIEW
grades without the references of the `codereview` skill. The `permission_denials` of the session's
`.json` names the same files.

**Cause:** the boot orders every phase to start from `$SDD_HOME/templates/`, and a skill keeps its
references under `~/.claude/` — both outside the target repo. Under `--permission-mode acceptEdits
--allowedTools Bash` the harness denies a `Read` outside the repo, and the session then reads it
through Bash, works from memory, or stops. Measured in the window of `bad6168`: 13 of 47 lighthouse
session logs and 4 of 23 jrc-libs ones; one TICKET stopped, and the operator unblocked it by hand.

**How the kit reacts:** every session the runner opens carries a read-only rule for the kit's
templates (`kit_template_rules`, which `kit_read_rules` hands first, ADR 0019 §1); `sdd preflight`
proves that rule in a session with no settings at all and the rule alone on its `--allowedTools`,
and fails when it does not read; and
every call the harness denied is one `DENIED` line in the journal, right above the session's own
line, so `tail -F` shows it without opening the session's `.json`.

**What you do:**
- **a template denied:** run `sdd preflight`. Its template probe says whether the kit's rule still
  reads under this harness; red there right after a harness bump means the rule's syntax changed
  (the ledger's session rows carry `harness:`). A `Read` in `ALLOWED_TOOLS` does not turn it green,
  nor does a `READ_EXTRA` entry that covers the kit (`$HOME`, say): the probe carries neither. A probe that fails with "got no init line and no result line"
  never measured the rule: the CLI refused one of the probe's flags, and the first line of its
  stderr, printed in the failure, names which one. A probe that fails with "came back with an
  error" did try the `Read`: the first line of the error, printed in the failure, says whether the
  template is missing or unreadable in the kit (restore the kit's checkout) or the harness refused
  it and reported the refusal only in the `tool_result`, which after a harness bump is the rule's
  syntax again. A failure that says "the kit's templates are at
  … a path the grammar of the read rules refuses" means the kit lives under a path with a space, a
  glob character or anything but letters, digits, `.`, `_` and `-` in a component: no session gets
  the templates' rule there, since a glob would widen it, and the probe is not opened. Move the kit
  to a literal path.
- **a skill's references denied:** declare the skill's directory in the target's `READ_EXTRA`,
  absolute and separated by spaces, written with `$HOME` (`config/schema.md`). The runner adds the
  rule of a symlinked entry's resolved target too; declare the skill's own directory (for a
  plugin, the parent without the version), never a parent above a symlink. `sdd preflight` names,
  before any run, each skill it finds that no entry covers, with the entry to add, and each entry
  this machine does not have. It looks each skill up by the form its phase invokes it by, so the
  REVIEW's `codereview:codereview` is never a plain `~/.claude/skills/codereview`: it holds the copy
  the registry records under the plugin's own key (`~/.claude/plugins/installed_plugins.json`,
  `codereview@<marketplace>`; another plugin that ships a `skills/codereview` does not count) and,
  with no install of the plugin recorded, a copy from the codereview plugin's own tree in the cache
  alone (`…/plugins/cache/<marketplace>/codereview/<version>/skills/codereview`); a warning about a
  directory under the plugin cache names that file: the cache may hold more than one copy. For
  `codereview:codereview`, a **broken install** (the registry records the plugin, and no
  `installPath` of it holds the skill, after a partial clean of the cache) is warned with the
  registry and the `installPath`, and never replaced by an older copy from the cache: reinstall the
  plugin. A declared skill whose symlink
  target has a name the grammar refuses (anything but letters, digits, `.`, `_` and `-`) is named
  as such, with no entry to add: no entry reaches that target, so move or rename it.
- **a denial under `/tmp`:** the session's own scratch, not something the boot named. Nothing to do.

**Do not:** put the kit in the settings' `additionalDirectories`, or `--add-dir` it: under
`acceptEdits` both let the session **write** the kit, and the kit guard only acts after the fact.
`Read(*)` in a target's settings reads, but it lets every phase read anything on the machine.

---

## `sdd run` stops at launch: "sdd stops before any session"

**Symptom:** `sdd run <mission>` or `sdd retry <mission>` exits 1 right after the mission line,
before switching branch, running a gate or opening a session, with a `fail` line that says
`skill <skill> is found in <dir>, and no read rule of the sessions covers it` (ending in
`READ_EXTRA entry to add: …`) or `skill <skill> is not where the harness loads it`, and then
`error: sdd stops before any session: N skill(s) a phase invokes would boot denied or absent`.

**Cause:** a phase of this config boots that skill (REVIEW's `codereview:codereview` in every
mission; `ticket` with `JIRA_ENABLED=true`; `qa-report` and `qa-execution` with an interface), and
the session would not get it. Uncovered: the skill is found, its references live outside the repo,
and no `READ_EXTRA` entry grants the read, so the harness denies them and the session is paid for
before the `DENIED` line says so. Broken: the plugin registry records an install that does not hold
the skill, so the phase boots without it. Both are the sentences `sdd preflight` warns with, from the
same definition (`phase_skills_check`).

**What you do:**
- **uncovered:** add the entry the line names to `READ_EXTRA` in the target's `.sdd/config.sh`
  (written with `$HOME`, as the line prints it), commit it, and launch again.
- **broken:** reinstall the plugin the line names.
- **to see the projection anyway:** `sdd run <mission> --dry-run` prints the same lines as warnings
  and goes on.

A skill the runner does not find, and one whose symlink target has a name the grammar refuses, stay
warnings: no entry fixes either, and the run goes on. The kit's own suite runs with
`SDD_SKILLS_ROOT` at an empty directory (`tests/isolate-git.sh`), so its fixture runs never meet the
machine's skills.

---

## A `blocked` increment

**Symptom:** `sdd run` exits with code 3 and "BLOCKED in EXEC" when it sees a `blocked` row. An
existing block stops a relaunch before a session opens. The block can also be recorded by an EXEC
session that already ran and reached a stopping criterion in the plan.

**Cause:** either the executor found the suite red because of an **earlier** increment, or the
current increment reached a plan criterion that calls for a decision by the project owner.

**What you do:** read the evidence in `checkpoint-notas.md`. For a legacy mission, read the
execution notes in `checkpoint.md`. If an earlier increment broke the suite, clear that failure
and verify the suite again. If the plan called for a decision, have the owner record it in the
approved `01-plano.md` and resolve the impediment accordingly. Set the blocked increment back to
`pending` and commit the recovery changes. If you edited the plan and it declares
`plan_readback: v1`, get a fresh independent reading of the revised artifacts.
For a revised human-approved plan with a readback or anchor receipt, run `sdd approve --renew <mission>`.
Verify PLAN with `sdd why <mission> PLAN` before resuming with `sdd run <mission>`.
See the [planner relay instructions](../commands/sdd-plan.md#when-the-artifacts-exist).

**Do not:** mark it `done` to get unstuck. The gate checks the hash in the `git log` and the real
suite; you would only lose the next session.

---

## An increment is waiting for the operator

`sdd run`, forced EXEC or an EXEC retry exits with code 3 and
names the operator's increment. The runner opens zero EXEC sessions.

The first unfinished checkpoint row starts with `[operator]` and a space.
The handoff takes precedence over the session budget and is reported
even when the previous session reaches `--max-phases`. When the ledger
append fails, the runner warns and still attempts the operator pager.
Forced EXEC stops at an ADR refusal that prevents the ownership check.
An ADR warning still leaves the validated operator wait in effect when
the warning receipt cannot be written. A retry that completes a regular
increment reports the operator handoff when the next row belongs to the
operator.

The planner uses the marker for work that exceeds the executor's command
window.

Run the command and Check in `01-plano.md`. Commit `record-<ID>.md` with
the result, save the row as `done` with that commit's SHA, and run
`sdd run <mission>`. The normal Check should read the saved result.

---

## PLAN will not pass: `adr:` under `ADR_CHECK=block`

**Symptom:** `sdd phase <mission>` keeps answering `PLAN`, and `sdd why <mission> PLAN` says
`adr: … — 'adr: TBD' is not a decision`, or names the untouched template placeholder, or says the
key is missing altogether.

**Cause:** the repo runs `ADR_CHECK=block`, and the mission's `adr:` is not a decision. This is the
gate working, and it stops HERE on purpose: PLAN is the only phase with a human in the room, and no
agent in this kit may decide an architectural trade-off on your behalf. A gate that demanded the
decision from EXEC would be unsatisfiable.

**What you do:** decide. If the mission takes an architectural trade-off, allocate the number with
the command — never by reading the directory and adding one — and then write the body:

```bash
sdd adr new --slug <short-kebab-slug> --spec docs/handoffs/<mission>/00-missao.md
```

If it takes none, write `adr: none`. That is a decision too, and it passes. Check yourself with
`sdd adr check --mission <mission> --phase plan`.

**Do not:** point `adr:` at an ADR that already belongs to another decision to get moving. The gate
reads the ADR's `Spec:` line back and will say so — and if it did not, you would have created
exactly the collision the mechanism exists to prevent.

---

## EXEC refuses: the ADR drifted

**Symptom:** the mission passed PLAN days ago and now `sdd why <mission> EXEC` says
`adr: … points at a file that does not exist`, or that the ADR's `Spec:` points somewhere else.

**Cause:** drift. The ADR was on disk when the human approved the plan and is not on disk now —
renamed, deleted, or its `Spec:` line rewritten. EXEC re-reads what PLAN accepted, which is the one
thing PLAN cannot ask.

**What you do:** restore the file, or repair whichever side of the pair is wrong, then `sdd run`.
`sdd adr check` names the file and the line.

**Do not:** drop the repo to `warn` to get past it. That converts a broken link into one ledger row
per run and the pipeline goes on building against a decision that no longer exists.

---

## A handoff that declares `status: blocked`

**Symptom** — `sdd run` and `sdd retry` exit with code 3 and name the phase, the handoff and
the reason. The ledger records one `handoff-blocked` event. When the handoff was already blocked
on disk, the command stops before opening a session or recording a retry or override intervention.
This includes an explicit `sdd run --phase TICKET` with `JIRA_ENABLED=false`.
If a session writes the block during `sdd run`, the runner escalates after that session.

**Cause** — The selected phase's gate read `status: blocked` in `10-ticket.md`,
`30-handoff-qa.md`, the latest `40-review-r<N>.md`, or `50-pr.md`. QA reads the block before
checking the TL;DR length. In REVIEW, record findings as `done` with the round's actual grade.
Use `blocked` when the round needs a human decision or could not be completed.

**What you do** — Read the handoff named in the message and resolve its open decisions.
Update the handoff's status as appropriate for the phase, then resume with `sdd run`.
For a PR blocked by a base conflict, follow the merge procedure in this guide.

**In QA specifically, check the bug's genre first.** If the phase is blocked by an `open` bug that
waits on a product decision, the answer is usually not for you to unblock the handoff by hand: it is
that the bug should carry `- **Closable by:** human` (see the section below and
[ADR 0006](adr/0006-qa-anchor-reads-genre-blocked-handoff-stops-the-line.md)).

---

## `sdd kaizen` exited 3 (piorou)

**Symptom:** `sdd kaizen` prints "the previous kit change made autonomy WORSE — the line is
stopped" and exits with code 3, with no plan born.

**Cause:** the judge compared the autonomy series before and after the latest kit change and
concluded the change hurt. That is the loop's own Jidoka (ADR 0002): planning the next mission on
top of a regression would compound it, so the verdict is written and the line stops.

**What you do:** read the `05-verdict.md` the message points at — it cites the series' numbers
(labels, `outcomes`, `advance_rate`, escalations, cost) and the hypotheses. Decide: revert the kit change, fix
it, or overrule the judge with your own reasons. Then run `sdd kaizen` again — a new verdict for
the new kit sha reopens the loop.

**Do not:** delete or edit the verdict to unblock the loop. The verdict is the series' memory;
a judged regression that disappears from the record will be re-attempted.

---

## The autonomy numbers contradict a handoff written last week

**Symptom:** `sdd autonomy` reports a far lower waste — or a far higher `advance_rate` — than the
number quoted for the same missions in a `KAIZEN_LOG` entry, a handoff or a PR body, and no session
behaved any differently in between.

**Cause:** the yardstick moved, and it has now moved **four times** (three of them in four days). Until 2026-08-28
a session was `stalled` when it wrote nothing to disk; `20260828-instrumento-honesto` replaced that
with `advanced`/`churned`/`idle`; `20260829-o-incremento-que-andou` made a session `advanced` when
the **increment** moved (`pending_after < pending_before`) and not only when its gate passed; and
`20260831-a-rodada-que-andou` carried the same reading one phase on, making a REVIEW session
`advanced` when the **round** moved (`rounds_after > rounds_before`). The 2026-08-29 change alone
took 46 of the 72 EXEC rows in the real ledger out of `churned`; the 2026-08-31 one moved four
`kit_sha` slices from `0 advanced · 1 churned · 100% waste` to `1 advanced · 0 churned · 0% waste`
(`churned` across the whole ledger 23 → 19, versions at `100% waste` 14 → 10) — measured by running
both binaries over the same 195 rows. A fourth move came with `20260930-a-sub-etapa-que-andou`: a
QA session reads `advanced` when its **sub-step** advanced (`step_after` later than `step` in
`plan < exec < close`) or when its close wrote `F<n>` increments — slice `5b98087` went from
`44 advanced · 9 churned` to `47 advanced · 6 churned` over the same rows. The reason is the same
one each time: a gate that refuses **by design** until the phase is done (`gate_EXEC` until the
last increment, `gate_REVIEW` until Grade A within any configured round ceiling, `gate_QA` until the close) had the pipeline's own designed loop counted as waste. Every reading is
computed by TODAY's binary over the whole ledger, so any single `sdd autonomy` run is internally
consistent — what is not comparable is a number on your screen against a number frozen in prose.

⚠️ A second, quieter version of the same trap since 2026-08-31: the ledger has **four row shapes**,
not two. The header's `N row(s)` is the whole file — sessions, escalations, recorded gate closures
(from the first run after 2026-08-31) **and**, since 2026-09-11, recorded ticket closures
(`event:"close"`, written by `sdd close`) — so a row total quoted as a session count was never one
and is now wrong by a wider margin. Under the table `sdd autonomy` closes an arithmetic over
**seven** buckets (comparable session, non-comparable session, escalation, recorded gate closure,
ticket closure, judge row and unrecognized) and prints a line for each that is **non-empty**: a
bucket you cannot see is a bucket at zero, not a bucket nobody counted. Read those lines, not the
header — and count the buckets off `cmd_autonomy`, never off this sentence, which has already been
left behind twice (`docs/pipeline.md` says why).

**What you do:** re-derive both sides with the same binary before concluding anything. The
comparison the judge makes is already apples to apples (`sdd kaizen --series` grades before and
after one `kit_sha`, both slices scored by the current rule). When you cite an older number, say
which yardstick produced it: ADR 0001 makes the mechanical rule code, and code is dated in the
history.

**Do not:** "correct" an old handoff to match today's number. It was true under the rule of its
day, and rewriting it destroys the only evidence that the rule changed. Field contract in
[the autonomy ledger](pipeline.md#the-autonomy-ledger); the measured before/after in
[`KAIZEN_LOG.md`](../KAIZEN_LOG.md).

---

## `sdd autonomy` says the rows "were born in another repo"

⚠️ **This is no longer a way for the JUDGE's series to come back empty.** Since
[ADR 0005](adr/0005-judge-reads-every-repo-with-visible-composition.md) part 1, `sdd kaizen` and
`sdd kaizen --series` read every repo in the ledger and report `excluded.other_repo: 0` — the
composition of the slice names which repos it came from instead. What follows is about
`sdd autonomy`, whose question really is "what did THIS project cost" and which still reads per
repo.

**Symptom:** `sdd autonomy` refuses with rc 1, or prints `N row(s) excluded: born in another repo`
under a table far shorter than the file. The ledger is right there and it is not empty.

**Cause:** the file is global, the **reading of `sdd autonomy` is per repo** — one predicate admits
only the rows whose `repo` equals the repo you are standing in. Three ordinary ways to land here:
reading from a directory that is no git repository at all; reading in the kit repo while every
session was spent on a target (or the reverse); or reaching the repo through a path the rows do not
carry — a symlink, or a **worktree row written before** `c514e36`, when identity still came from
`git rev-parse --show-toplevel` and every worktree therefore looked like a repo of its own.

**What you do:** run the reader **inside** the repo whose missions you want to judge, and compare
what `ledger_repo_root` derives — the shared `.git` **itself**, `cd "$(git rev-parse
--git-common-dir)" && pwd -P`, with a trailing `/.git` stripped off when the repo is not bare —
with `jq -r .repo ~/.sdd/autonomy-log.jsonl | sort -u`. ⚠️ Not the PARENT of that path, which was
the first spelling and merged repositories silently: in a submodule the common dir is
`/parent/.git/modules/<name>`, so the parent is the same string for every submodule of one parent,
and in a bare repo it is `.`, so the parent is whatever directory happens to hold the repo. If the
question really is cross-project
maturity, that is what `--all-repos` is for: `sdd autonomy --all-repos`. (On `sdd kaizen` the flag
is a no-op — that reader is already cross-project.) ⚠️ At read time the comparison is verbatim on
both sides by design: a `realpath` invented there would silently merge two checkouts the ledger
deliberately keeps apart. Full
contract in [`pipeline.md`](pipeline.md) § "The autonomy ledger".

**Do not:** read this as data loss. What the filter removed is **counted**, and by reason —
`excluded.other_repo` for rows born elsewhere and `excluded.no_repo` for rows that name no project
at all (field absent, `null`, or empty — one answer, not three), one `N row(s) excluded` line each
in the human table, plus its own "no data" voice per silence: an empty file, a wholly unattributable
ledger, a cwd in no repo, a ledger of somebody else's rows, and a **mixed** one, which says how the
rows split because `--all-repos` reaches the foreign ones and can reach none of the unattributable
ones. An empty series is `guard.sufficient: false`, which supports
only `indeterminado`. ⚠️ A throwaway fixture repo's numbers read as a verdict about this kit is
what the per-repo default used to prevent for the judge as well; since ADR 0005 that job belongs to
two other instruments — the writer refuses a checkout under `$TMPDIR` (the next section), and the
series publishes the composition of the slice, so a contaminated verdict is visible rather than
filtered away in silence.

⚠️ **`sufficient: false` in the kit repo is not this failure mode.** If `guard.degenerate_axis` is
`true`, the last three kit versions in the slice each hold exactly one **mission** — the unit the
floor counts, never sessions — and no number of
missions *here* will clear the floor — the axis is being read in the repo that builds the kit. It
reads a window and not the whole file on purpose: over all of history one ancient sha with two
sessions would switch the explanation off forever, and an append-only ledger could never switch it
back on. `sdd kaizen` says so
and names [ADR 0003](adr/0003-judge-axis-evidence-from-target-repos.md); the floor is not the
defect and does not loosen. ⚠️ Careful with the ancient-sha sentence above: the unit there is
missions too. One old version that carried two *missions* is what latches the window off — and the
second clause, "no version anywhere ever reached the floor", is what keeps the whole thing off a
healthy repo that is merely quiet.

---

## The runner refuses: "refusing to write the real autonomy ledger"

**Symptom:** a `sdd run`, `sdd retry`, `sdd kaizen` or `sdd close` dies with rc 1 —
`error: refusing to write the real autonomy ledger: <path> lives under the temp directory` — at the
moment it would have written its first row. Everything before that point already happened: the
phase ran, the gate was evaluated, the journal line is on disk. Only the ledger row is refused.

**Cause:** the repository lives under `$TMPDIR` or `/tmp` and `SDD_STATE_DIR` is unset, so the row
would land in the real `~/.sdd/autonomy-log.jsonl`. That is how five of the seven repositories in
the ledger got there — a throwaway checkout whose rows the judge then reads as missions, in a file
that is append-only and never migrated.
[ADR 0005](adr/0005-judge-reads-every-repo-with-visible-composition.md), part 3.

**What you do:** set `SDD_STATE_DIR` to a directory of that run's own and run again —
`SDD_STATE_DIR=$(mktemp -d) sdd run <mission>`. Nothing is lost: there is no state file, so the
runner resumes at exactly the phase whose gate is still unsatisfied. If the repository is a **real**
project that genuinely lives under a temp root, move it out; the guard cannot tell the two apart and
does not try.

**Do not** unset the check by exporting a `SDD_STATE_DIR` that points at `~/.sdd` — that is the
contamination spelled differently, and the composition published by the series will name the repo
in the judge's own slice.

⚠️ It is a **path heuristic** and it is declared as one: `/var/tmp`, `/var/folders/…` (macOS) and
anywhere else walk straight past it. Never treat a silent write as proof that the repo is a real
target — the instrument that covers that gap is the `composition` field of `sdd kaizen --series`.

---

## `sdd kaizen` refuses: "the ledger could not be read"

**Symptom:** `sdd kaizen` (or `--dry-run`) prints `malformed row in <path> — the ledger is not
readable` and then `error: the ledger could not be read (the series reader exited 1) — this is NOT
'not judged yet'`, rc 1, with **no session opened**. `sdd kaizen --series` alone warns the same and
exits 1 with no JSON on stdout. Two other sentences take the same road, for a ledger that parses
and still cannot be read: `unreadable row in <path> — a row is valid JSON but not an object; find
the writer that produced it`, and `unreadable row in <path> — a row has a field jq could not read:
<jq's own error>`, the second quoting jq because the runner does not know which field failed.

**Cause:** one row of `~/.sdd/autonomy-log.jsonl` is not valid JSON — a truncated write, a hand
edit, a file appended to by two processes at once — or, for the two other sentences, a row that is
valid JSON but not an object (find the writer), or an object with a field of the wrong type, such
as a cost written as a string (fix that row). Before this was checked, the reader's empty
output was assigned into `series=$(kaizen_series)` with the return code dropped, and `errexit` is
**off** inside every gate (each caller runs `gate_KAIZEN || rc=$?`), so an unreadable ledger read
back as "no verdict for the kit yet" — a doubled space in that message was the only tell — and the
runner went on to spend an opus session judging a series nobody could read.

**What you do:** run `sdd autonomy`, which names the file and dies on the same row. A row that is
not valid JSON you find with `jq -c . ~/.sdd/autonomy-log.jsonl` — the last line it prints before
failing is the one before the break. The two rows that parse go through that command without a
failure, so each has its own locator: a row that is not an object comes out of
`jq -c 'select(type != "object") | [input_line_number, .]' ~/.sdd/autonomy-log.jsonl` with its line
number, and for a field of the wrong type you `grep -n` the value jq quotes in the refusal
(`string ("4.0")` → `grep -n '"4.0"' ~/.sdd/autonomy-log.jsonl`). Do not use the `<stdin>:N` in
that quote: it counts the stream the series built, not the lines of the file. The ledger is append-only *facts*, so the repair is to fix or delete that one row; a row
that was never valid JSON never carried a fact.

**Do not:** re-run hoping a fresh session fixes it, and do not point a session at it. The file
lives in `$HOME`, **outside** the repo the session is given — no session can reach it, so the only
thing another attempt buys is a second opus bill and the same sentence. This is why the gate
publishes a reason of its own (`GATE_KAIZEN_UNREADABLE`, whose `GATE_WHY` names the remedy) instead
of letting the phase look merely unsatisfied — "unreadable" and "not judged yet" ask for opposite
things from you.

---

## A context window overflow in the middle of an increment

**Symptom:** the session dies or returns a truncated answer; the checkpoint did not advance.

**How the kit reacts:** the state lives on disk. `sdd run` again boots a **fresh** session from the
checkpoint — there is nothing to recover.

**If it repeats on the same increment:** the slice is too big. Go back to `sdd-planner` and
re-slice. Retrying forever against a badly sized slice is waste, not persistence.

---

## A flaky test

**Symptom:** the gate fails, you run the command by hand and it passes.

**How the kit reacts:** the gates memoize per process, so one runner execution measures once.

**What you do:** confirm the intermittency (run it 3×). A confirmed flaky becomes a line in the
target repo's `TODO.md` **and** a note in the mission handoff. Do not "fix" the flaky inside the
mission: it is another scope, and the kit has a place for it.

---

## A BSD userland (macOS without GNU tools)

**Symptom:** the runner starts and behaves strangely instead of stopping. Phases get escalated
for "no progress" even though the session committed; the mission journal has empty timestamps.

**Cause:** the kit calls `md5sum`, `date -Iseconds` and `sort -V`, and its own suite calls
`sed -i` with no argument and `grep -P`. The BSD tools macOS ships reject all of them. The
failure is quiet where it hurts most: `state_fingerprint()` pipes through `md5sum` with stderr
discarded, so a missing `md5sum` yields an EMPTY fingerprint — every session then looks identical
to the previous one, and the runner escalates work that was in fact advancing.

**How the kit reacts:** the bash-4 check at the top of `bin/sdd` speaks only for bash, and used to
imply that `brew install bash` was enough — it is not. `sdd preflight` now probes the three tools
by behaviour (not by presence: brew installs them as `gmd5sum`/`gdate` unless `gnubin` comes first
in `PATH`, so the name existing proves nothing).

**What you do:** use a supported Linux environment with the GNU tools on `PATH`.
The historical macOS remedy (`brew install bash coreutils gnu-sed grep` plus `gnubin` first)
only fixes userland differences; it does not provide the Linux subreaper now required for
coordinated execution. `tests/check-preflight.sh` keeps the GNU behaviour probe honest.

---

## `sdd preflight` warns: this git does not know `--path-format`

**Symptom:** a yellow `warn` line about `rev-parse --path-format` (2.31+). This warning does not
fail preflight. Missing `merge-tree --write-tree` support does. See [Git requirements](../README.md#requirements).

**Cause:** the autonomy ledger stamps a repository **identity** on every row, and that identity is
the shared `.git` resolved absolute. `ledger_repo_root` asks for it in one shot with
`git rev-parse --path-format=absolute --git-common-dir`, born in git 2.31. An older git does not
reject the flag — `git rev-parse` **echoes back** an option it does not recognise and still exits
0, so it answers two lines, the flag and a still-relative path. Ubuntu 20.04 ships 2.25 and
Debian 11 ships 2.30.

**How the kit reacts:** the function refuses that shape and then **resolves** the identity the old
way (`cd` + `pwd -P`, both `cd`s with an emptied `CDPATH`), which answers the same string. The
ledger stays correct; the cost is one extra `rev-parse` per ledger write. The mutation stamps and the
killer map, which live in that same common dir (ADR 0021), take the same fallback, and the warning
says so only in a tree that carries `tests/check-mutation.sh`: they are the kit's own machinery, and
a target repo never hears of them. The probe is by
**behaviour** and not by `git --version`, for the same reason as the GNU userland above: what the
runner needs is an answer, not a number.

**What you do:** nothing, unless you want the fast path back — then upgrade git. Do **not** "fix"
this by making the refusal return empty: empty is the contract for *"not a repository"*, so every
row would be filed under `excluded.no_repo`, a bucket `--all-repos` deliberately does not admit,
and `sdd autonomy` would answer "no data" while `sdd kaizen` could only ever say `indeterminado` —
silently, permanently, because the ledger is append-only. That regression shipped and was caught
in the r2 review of `20260818-lote-facil`; the differential assertion in `tests/check-autonomy.sh`
now demands the two gits **agree**, not that the old one stays quiet.

---

## `agent-browser` missing or hung

**Symptom:** `agent-browser: command not found`, or the QA phase hangs.

**Known cause:** a shim in `~/.nvm/versions/node/*/bin/agent-browser` pointing at
`~/.hermes/hermes-agent/node_modules/...`, which does not exist.

**How the kit reacts:** `sdd preflight` checks `agent-browser --version` whenever `E2E_CMD` or
`APP_URL` is set.

**What you do:**
```bash
ln -sf ../lib/node_modules/agent-browser/bin/agent-browser.js \
  ~/.nvm/versions/node/<version>/bin/agent-browser
```

---

## The app is down while the e2e runs

**Symptom:** `sdd run` exits 3 with `BLOCKED in QA — E2E_CMD failed (...) and nothing is listening
at <host>:<port> (APP_URL) — the app is down; no session can start it`, after **one** QA session.
Or, one step earlier, `sdd preflight` fails with the same address named.

**Cause:** the e2e came back non-zero and a TCP connect to `APP_URL` was refused. Nothing is
serving that port. This is not a QA finding and not a regression — it is the environment.

**Why it gets its own stop.** A red e2e says nothing about whose fault it is: a dead app, a stopped
database, a missing browser binary and a genuinely broken assertion all leave the same exit code,
and the runner used to read every one of them as "QA still has work to do". The session that
reported the problem honestly counted as progress, so the next lap bought another one. Measured on
the SQ-111 mission of 2026-08-27: US$ 14,16 for a QA phase reproved by the environment, plus
US$ 7,61 for the lap that reopened a mission whose PR was already open. Since the probe landed, the
gate asks — after the e2e, never before — and the line stops with the address in the message,
filed as `kind: app-down`.

**What you do:** start the app at the address the message names, then run `sdd run <mission>` again.
If the e2e is supposed to bring its own server up, then `APP_URL` should not point at a port nobody
serves between runs — clear it, or point it at the address that is up.

If you see this in `sdd status` with QA as the next phase, restore the right app and run
`sdd status <mission>` again first. The status still reports the failing gate and distinguishes a
QA handoff marked `done` on disk from an e2e result it cannot re-verify.

```bash
sdd preflight            # asks the same question before a session is opened
```

**Do not:** re-run the phase hoping a fresh session finds a different answer. No agent in this
pipeline is allowed to bring an environment up — that is declared policy in `config/schema.md`,
not an oversight — so another session runs the same e2e against the same dead address.

**If the message says `no verdict on the app at APP_URL` instead**, the runner could not decide
and deliberately did not escalate: `APP_URL` is empty or unparseable, `timeout(1)` is not on PATH,
this bash has no `/dev/tcp`, or the connect failed in a way the probe does not read as a refusal (a
name that does not resolve, a firewall that drops the packet). With `APP_EXPECT` declared it also
covers an app that answered but whose page was not checked — no `curl`, a read that failed, or a
redirect or error page without the literal. The reason is printed after the colon. Behaviour there is exactly what it was before the probe existed — the sensor is one-sided
on purpose, and a false stop costs a person where the loop only costs money.

---

## The QA⇄EXEC loop does not converge

**Symptom:** `BLOCKED in QA` after `QA_MAX_ITER` rounds, or `N bug(s) with Status: open in the
registry that an agent could close` on every lap.

**Not this section if the message names an address.** `nothing is listening at <host>:<port>` is the
environment, and its remedy is to start the app — see the section right above. Until that stop
existed, a dead app arrived here, where the advice is to replan the mission.

**First, check the genre of the bugs that are holding it.** Since `20260826-o-laco-da-qa` the gate
does not ask for an empty registry — it asks that no `open` bug be one **an agent could close**. A
bug waiting on a product decision stays open and needs `- **Closable by:** human` to release
the phase. The
count in the refusal includes every **unmarked** bug, which is exactly the bug whose genre nobody
has decided yet. Left unmarked, this is not a convergence problem at all: it is the loop that cost
7 of the 12 QA sessions of `20260825-frete-cif-fob`, US$ 73,32 of that mission's US$ 144,88, before
the field existed. The runner names the escape hatch in its own refusal;
[ADR 0006](adr/0006-qa-anchor-reads-genre-blocked-handoff-stops-the-line.md) has the reasoning.

When a done fix points to an open technical bug, check who recorded its retest. With a browser
interface, `QA:exec` updates the registry. With neither `E2E_CMD` nor `APP_URL`, `QA:close`
records the passing regression Check and terminal journey in the linked bug and marks it `verified`.
The closing handoff assesses the commit that includes that registry update.

**If the bug is one an agent CAN close and this mission simply will not pay for it, the genre is
`deferred`, not `human`.** Since [ADR 0009](adr/0009-the-genre-gains-deferred-and-hats-gain-project-exceptions.md)
the field has a third value for exactly that case: a human decided, another mission pays. It does
not block, and — unlike `human` — the gate's passing reason **names it on every evaluation**
(`N deferred (visible, not blocking): BUG-a`), so the debt stays in front of whoever runs
`sdd status`. Marking it requires the decision to be written in the bug's own body; *"not now"* with
nothing recorded is `agent`, and since #232 the gate reads it that way: with no `## Decis…` heading
outside a fence whose section carries a date (`YYYY-MM-DD`, in the heading or under it) (the plurals — `## Decisions for a Human`, and the pt-BR `## Decisoes …` with or without its
tilde — are open questions and do not count), the bug blocks
and the reason names it (`… with no dated '## Decision' section in the body count as agent: BUG-…`). Using `human` for this is what SQ-129 did, and the swap back became a
manual increment of the next mission.

Three cheap things get read as "unmarked", because the match is deliberately strict and its
looseness would fail **open**: a value written after the `<!-- agent | human | deferred -->` legend
instead of before it, a translated value (`humano`), and a capitalised one (`Human`). All three
block; none of them says so out loud. `agents/sdd-qa.md` § 5.1 spells the exact shape.

**If no bug has the field at all, the template is what to fix.** `sdd preflight` says so —
`qa bug template lacks 'Closable by:'` — and `sdd install --force` seeds the line. Without it every
bug the QA skills write is born unmarked, which is born blocking.

**Typical cause once the genres are right:** each fix breaks another journey — a sign the defect is
deeper than the recorded symptoms.

**What you do:** read the `30-handoff-qa.md` of each round. If the bugs move around every round,
the problem is one of design and belongs back in planning, not with the executor.

---

## The hat stopped correct work

**Symptom:** `BLOCKED in <PHASE> — the <step> session (<hat>) touched N path(s) outside its
writes:`, and the paths it names are ones your repo's own rules **require** that phase to touch —
the CI workflow whose case floor must be revised when a spec is added, the napkin your `CLAUDE.md`
sends gotchas to, a product document your process keeps beside the code.

**What is happening:** `writes:` in `agents/<hat>.md` is the **kit's** constant — what that hat owns
in every repo the kit is installed in. Your rule is **yours**. The guard is right that the boundary
was crossed and wrong about what to do next.

**What you do:** declare the path, in `.sdd/config.sh` of your repo:

```sh
HAT_WRITES_EXTRA="sdd-qa: .github/workflows/e2e-staging.yml; sdd-docs: .claude/napkin.md"
```

`;` between hats, `:` between a hat and its list, `,` between paths. The sum applies **only** to the
hat named, so one declaration never widens the rest of the pipeline. Then `sdd run` again. The
refusal itself now carries a `HAT-REMEDY` line naming this key.

**What you do NOT do:** widen the `writes:` of `agents/<hat>.md` in the kit. That widens the hat for
**every** project that installs the kit, and it is what happened before the key existed — `796e334`
put `PRODUCT.md` into every project's `writes:` to unblock one repo's DOCS phase. That list grows
one name per project and no project owns it.

**If the run is refused before any session opens** — `HAT_WRITES_EXTRA path '…' is not a literal
path inside the repo` — the value is not a path: the key takes literal, repo-relative paths only, no
`..`, nothing absolute, and no metacharacter except a trailing `/**` on a directory that is named.
That is deliberate: the value is matched as a shell **glob**, so a `*` that slipped through would
widen the hat far past what you meant (CWE-863, PR #45).

**If the declaration seems to do nothing**, check `sdd preflight`: an entry naming a hat whose own
`writes:` is empty — `sdd-executor` — is accepted and **ignored**, because that hat already writes
anywhere and narrowing it would be a regression. Reasoning and what was discarded in
[ADR 0009](adr/0009-the-genre-gains-deferred-and-hats-gain-project-exceptions.md).

---

## The line stopped with `foreign-commit`

**Symptom:** `BLOCKED in <PHASE> — while the <step> session (<hat>) ran, N git move(s) without its
label (a commit, checkout or reset made from outside it) changed path(s) outside its writes: <sha7>
<subject>; …`, a `FOREIGN-COMMIT` line in `.sdd/logs/<mission>/pipeline.log` naming the same moves,
and a `foreign-commit` row in the ledger.

**What is happening:** something other than the session moved this checkout while the phase ran —
you, from another shell or editor; another agent with a shell; a hook. Every session runs under
`GIT_REFLOG_ACTION=sdd:<step>:<sid8>`, so its own commits, checkouts, resets and rebases land in the
reflog of `HEAD` carrying that label, and the runner reads the entries written during the phase:
the ones without the session's label are not the session's. It stops the line anyway, because
nothing in the pipeline made that move and the next gate would judge a tree nobody approved. Issue
#51, [ADR 0012](adr/0012-o-commit-tem-dono.md).

**What you do:** let the phase end before committing into the checkout it runs in, check that the
named moves are what you meant, then `sdd run` again. A move that stayed inside the hat's `writes:`,
or that was undone before the phase ended, never stops the line.

**What you do NOT do:** declare the path in `HAT_WRITES_EXTRA`, or widen the hat's `writes:` in the
kit. The hat crossed nothing — widening either weakens a real guard for good to silence a race.

**If the reflog is off** (`core.logAllRefUpdates=false`, or `.git/logs` gone) the runner cannot tell
whose move it was, falls back to the range diff and blames the hat as it always did, `hat-crossed` —
see [the hat stopped correct work](#the-hat-stopped-correct-work).

---

## The line stopped with `kit-touched`

**Symptom:** `BLOCKED in <PHASE> — the kit at <path> was edited while <PHASE> ran (kit_before=<sha>|<dirty>
kit_after=<sha>|<dirty>) — who edited it was not measured … — what changed: commits: <sha7> <subject>;
paths: <XY path>, <XY path> (content changed), <XY path> (mode changed), <XY path> (index changed), <path> (no longer dirty)`, a `KIT-TOUCHED` line in
`.sdd/logs/<mission>/pipeline.log`, and a `kit-touched` row in the ledger (whose `gate_why` is cut at
200 characters: the terminal's `BLOCKED` line carries the whole `what changed` clause).

**What is happening:** the kit worktree named in the diagnostic moved while a phase
of another repository's mission ran: a commit, or a dirty path that appeared, changed content, mode or
staged entry, or went clean. A name holding a backslash, a newline or a CR is printed escaped, as `md5sum`
prints it (`\\`, `\n`, `\r`), so `notes<newline>draft.md` reads `notes\ndraft.md` (#240). Since #233 a kit that was already dirty when the phase opened is watched too, path by path and
by content, so saving a file in a dirty kit stops the line as well. The runner does not know who did
it: a session of this mission writing outside its repo, or you working on the kit in another terminal.

A verified external fast-forward confined to documentation and the backlog files emits
`KIT-DOCS-FF` with the full SHAs, and the run continues. The exception requires a single
verified reflog entry and equal dirty-tree samples. The runner checks those readings again
after examining the new history. A local edit to the active copy can still trigger the stop.
If the target's pipeline journal cannot be appended, the terminal warning carries the full
SHA pair. A failed read of the kit's working tree stops the run. Restore access before retrying.
[ADR 0031](adr/0031-kit-guard-external-docs-fast-forward.md)

**What you do:** inspect the named copy and review the `what changed` clause. Preserve any work in
that copy and use a clean, verified kit for the next invocation. If a project session tried to
edit the kit, record it in the handoff with `kit:`.
[Kit selection and copy maintenance](pipeline.md#the-kit-a-project-runs)

---

## The project cannot start with the selected kit or linked agent

**Symptom:** `cannot prepare a clean pinned kit`, `cannot verify the pinned kit`,
`manual kit worktree at … has uncommitted changes` or `linked agent … differs from the pinned kit
or cannot be read`. A linked-agent refusal can also occur between sessions.

**What you do:** inspect the kit path in the diagnostic and check that the selected copy is
accessible, clean and at the expected commit. Preserve local changes. Use another clean manual
worktree or remove an unused, clean managed copy through Git so a later invocation can recreate it.
For a linked Claude agent, restore a readable target with the selected kit's agent content or
install a regular agent file in the project before retrying.
[Kit selection and copy maintenance](pipeline.md#the-kit-a-project-runs)

---

## `sdd kaizen` refuses: "this is the checkout every target's 'sdd run' executes"

**Symptom:** `sdd kaizen` dies with rc 1 before any session — `this is the checkout every target's 'sdd
run' executes, and a KAIZEN session that commits here stops them with KIT-TOUCHED (ADR 0017) — run 'git
-C <root> fetch && git -C <root> worktree add ../<repo>-kaizen --no-track -b kaizen/<YYYYMMDD> origin/<branch>',
then 'sdd kaizen' from there`. With `--dry-run` the same sentence comes as a warning, after `a real run
here would refuse:`, and the projection follows.

**What is happening:** the judge retains the ADR 0017 restriction on the checkout the `sdd` on your
PATH resolves into. The diagnostic quotes the original reason. Project commands now select a
detached kit copy per invocation under ADR 0040.

**What you do:** run the fetch and worktree commands the message names, then run `sdd kaizen`
from the new worktree. Push its branch and open the PR from
there; after the merge, `git worktree remove` it.

---

## The review does not close at Grade A

**Symptom:** `BLOCKED in REVIEW` with `N review round(s) already on disk, REVIEW_MAX_ITER=M`.

A positive `REVIEW_MAX_ITER` enables this ceiling. The default is zero.
**The ceiling counts rounds IN TOTAL**, derived from the `40-review-r<N>.md` files — not sessions
per invocation. Re-running `sdd run` does **not** hand out a fresh set of rounds, which is exactly
what it used to do: 4 REVIEW sessions over 3 invocations, ~US$ 107, and no `BLOCKED` anywhere. So
the headline can name **0 sessions**: this invocation opened none, because the ceiling refused
before it could. The line under it names the count that actually refused.

**Since `20260901-o-revisor-so-acha`, a round only finds** — so read the two artifacts the loop
now runs on before blaming the slicing. In the last `40-review-r<N>.md`, `## Incrementos de conserto
(R<n>)` says what that round handed to EXEC; in `checkpoint.md`, the `R<n>` rows say what came back.
Three shapes and three different diagnoses:

- **`R<n>` rows still `pending`** — the loop never closed, it stalled. `current_phase()` sends a
  pending row back to EXEC before `gate_REVIEW` is ever read, so a `BLOCKED in REVIEW` with pending
  `R<n>` means the ceiling was reached by rounds that kept *finding*, never by a fix that failed.
- **`R<n>` rows `done`, and the next round found the same defect again** — the fix did not fix it.
  That is the honest "badly sliced" case, and the report of the later round says so in its own words.
- **A round that fixed instead of finding** — `grep HAT-CROSSED .sdd/logs/<mission>/pipeline.log`,
  and a `hat-crossed` row in the ledger. The runner writes both when a REVIEW session commits or
  leaves dirty anything outside its hat's `writes:` (the mission directory, plus `TODO_FILE` and
  `tests/health-baseline.txt`), and since `20260903-a-fronteira-do-chapeu` it is a **boundary**:
  the line stops with rc 3, because the round paid for a second hat and its Grade A would be the
  reviewer certifying its own repair. ⚠️ **The absence of the marker is not a measurement.** That grep
  answers `0` both when the round behaved and when the guard never ran: bash parses this script's
  functions as it reads the file, so a `sdd run` process that predates this guard carries the
  `bin/sdd` it parsed at startup and never calls it — which is how `20260901-o-revisor-so-acha`,
  the mission that added the guard, measured itself. The evidence that survives that window is the
  round's own `git diff --name-only --no-renames <head the session opened with> HEAD`; `docs/pipeline.md § The
  review scope guard` spells it out.

**What you do:** read the last `40-review-r<N>.md` — the real grade is there. If the findings are
legitimate and large, the mission was badly sliced. If you want the PR anyway, set
`PUBLISH_ON_REVIEW_BLOCKED="draft"`: out comes a **draft** PR with the current grade and the open
items visible, instead of hiding the problem.

**To run one more round anyway**, two ways, and they mean different things. `sdd run <mission>
--phase REVIEW` is exempt from the disk-derived ceiling — a human asking for one specific round
with their eyes on it — and is the right one when you know what that round has to fix. Changing
`REVIEW_MAX_ITER` in `.sdd/config.sh` raises or removes the ceiling for every mission in the repo, which is a decision about the project and not about this mission.

**Never:** edit the report to put an A there. That switches off the mission's only quality sensor.

---

## The session died and the gate took the blame

**Symptom:** `BLOCKED in <PHASE> — the <PHASE> session died: <a sentence from the harness>`, rc 3,
and a `kind: "session-died"` row in the ledger. **One session** was bought when the first pass
died; **two** when it was the inline retry that died, because the first one came back alive. What
never happens any more is a third.

**What it means:** the harness said why the session ended, and it was not the agent's doing — an
expired credential, a revoked token, a quota, a machine. The runner reads that sentence off the
same distilled `result` object it takes `cost_usd` and `turns` from, publishes it as
`session_error` on the session row, and stops **before** buying the retry.

**Why it stops instead of carrying on.** Measured on 2026-09-16 in `sales_quote`, before this
existed. An expired OAuth token killed a QA session after 35 turns and US$ 4,56. The runner said
`warn claude exited 1` — one line among dozens — the gate then refused for a reason entirely its
own (five open bugs in the registry), the runner bought a blind retry that died in one turn for
US$ 0, and the run ended `two sessions without moving the disk` with `kind: no-progress`. That
kind is what this pipeline calls pure friction and what D12/D16 read as the kit spinning, so an
expired credential was charged to the kit in the judge's own instrument. The operator, reading
the gate's refusal as the last word on the screen, spent the afternoon closing the five bugs.

**What you do:** fix what the sentence names, then `sdd run <mission>` again. Nothing on disk is
damaged and nothing needs undoing — the phase is derived from the artifacts, so the run resumes
where it stopped. For an expired login that is `claude` in your own terminal, not in the
pipeline.

**When Claude is the harness,** only a session whose summary carries `is_error: true`
**and** a non-empty `result` string escalates. A session that died with no cause (6 of the 11
errored sessions measured across the four target repos on 2026-09-18) behaves exactly as it
always did — `session_error` is `null` and the ordinary retry is still bought. So is the budget
ceiling (`error_max_budget_usd`, `result: null`), which is the kit's **designed** loop and must
never stop the line. Codex also stops on a failed adapter status, even if the artifact gate passes.
After addressing the failure, check the current phase with `sdd status <mission>`.
`sdd retry` re-derives the current phase and opens a fresh session only if a runnable phase is pending.

**Two doors, and the limit is declared.** The first pass and the inline retry, both in `cmd_run`'s
loop, and both **above their own gate-pass branch**: a session the environment killed stops the
line even on the rare lap whose gate is satisfied by artifacts an earlier run left behind. That
placement is the whole of it — with the retry door below the branch, a dying retry whose gate
passed walked on into the next phase and bought two more sessions against the same dead
environment before blocking there under the wrong kind. `sdd retry` can end on `retry-gate-red` when its gate fails or `session-died` when the Codex adapter fails.
`sdd close` does not go through `run_phase`, so nothing arms the marker there.

---

## The `sdd run` process itself disappeared

**Symptom:** no `BLOCKED`, no rc, no last line — the run is simply not there any more.
`pgrep -af '[b]in/sdd run'` comes back empty and `pipeline.log` stops mid-mission. The brackets are
the point: the pattern does not match its own text, so the command line of whoever searches never
answers for the run.

**What it is:** memory pressure killing the process from outside, not anything the pipeline did.
Measured three times on 2026-09-16, all three when the run had been launched as a **background
task of another agent's shell**; the same missions run in the **foreground**, one phase at a time
with `sdd run <mission> --max-phases 1`, went nine phases without a single death.

**What you do:** prefer `sdd run <mission>` in the foreground. If you need to detach from an
operator shell without job control, use a fresh log and an environment cleaned of the parent
harness (`env -u CLAUDECODE …`).

```bash
setsid -f nohup sdd run <mission> > <log> 2>&1 < /dev/null &
```

`setsid -f` forks even when job control is off. `$!` identifies the launcher, which can exit while
the runner is still active. A power cut or termination of the entire cgroup still requires
recovery. Launch from the operator shell so the run stays outside an agent's background task.

Find the effective runner PID and wait for it.
`pgrep -af '[b]in/sdd run .*<mission>'` lists it, options before the mission included
(`sdd run --phase EXEC <mission>`), and a wrapper on the PATH can show as a second line. Verify
the command line, start time and checkout of the candidate PID before waiting. Use this lookup
to observe the process without signalling it. `tail --pid=<pid> -f /dev/null` returns when that
process is gone. Run `sdd checkout-owner` in that worktree. Wait for it to report `CHECKOUT-FREE`
before editing or removing the worktree. Then read the end in this invocation's redirected output: the line `✓ pipeline complete` is the good end; without it, the last line of
`.sdd/logs/<mission>/pipeline.log` says where it stopped, if that line is this run's and the run
could write it. A run killed before it derived its first phase (deriving can run the whole
`TEST_CMD`) writes no line of its own, unless it had to switch branch. A run forced with `--phase`
derives nothing and writes no `PHASE` line: killed before its first session ends, it leaves at most
a `BRANCH` line or a `LEFTOVER` one (the dead session's streams or the dirty tree it found).
Otherwise the file is absent or ends on an older run's line, so compare the line's time with the
launch. A run that lost the journal mid-way carries on without it, and its redirected
output says `the pipeline journal at … cannot be written`: the journal's last line is then where
the writing stopped, not where the run did. Never wait with
`pgrep -f 'sdd run <mission>'` in a loop: that pattern is in the argv of the very shell that
waits, so it matches itself and the loop never ends.

**What is worth knowing before you panic — and it is design, not luck.** None of the three deaths
corrupted anything. The tree was clean, no artifact was half-written, and the next `sdd run`
picked up at exactly the right phase. That falls out of two principles this kit does not trade
away: state lives on disk and never in a session's context (principle 3), and the current phase is
**derived** from the artifacts rather than stored (principle 4). There is no state file to be left
lying about a disk that moved on, so *any* death of the runner — a kill, a reboot, a closed
laptop — is recoverable by rerunning the same command. `sdd status <mission> --no-gates` tells you
where it stopped without paying for a suite to find out.

**When the session died with it, the tree is NOT clean, and the status says so.** A session's
journal line is written when the session ENDS, so a runner that died mid-phase leaves
`pipeline.log` at its `PHASE` line and a `<PHASE>-<stamp>-<sid8>.stream.jsonl` that no line cites
— and whatever the session had edited and not committed. Measured in `dotp-remake`: session
`7e4567fd`, ten uncommitted entries; in its 3.5c, a session that died during the sabotage step left
the mutant applied, with its `.bak`, for the next one to commit. Both faces of `sdd status` print
`leftovers of a session that never closed:` with each such stream, and `uncommitted paths:` with
up to ten entries of `git status --porcelain`. Read the stream (`tail` it: one JSON event per
line) and inspect `git status`, `git diff` and `git diff --cached` before relaunching. The next
`sdd run <mission>` opens its session over that tree and names the interrupted work in the boot.
Keep the partial changes that belong to the named increment available for the session and
preserve changes belonging to other work. If you need to set work aside deliberately, use
`git stash -u -m "partial <mission>"` to save tracked edits and untracked files. Find the matching
entry in `git stash list` and record its object ID with `git rev-parse 'stash@{N}'` before
relaunching. When ready to recover it, use `git stash apply <stash-oid>` so the entry stays available.

While another command holds the checkout, `--no-gates` sets the newest stream apart as `(in course)`:
it is probably that command's live session, not a leftover. The stream stops being named once a
later session of the mission closes: that session's boot told it about the leftovers, so the
older stream is history from then on. To retire it sooner, move it out of `.sdd/logs/<mission>/`.

---

## The pipeline moved to draft publication before Grade A

**Symptom:** Claude proceeds to draft publication, or Codex returns a draft-only handoff to the worker.

**Cause:** `PUBLISH_ON_REVIEW_BLOCKED="draft"` plus a review out of `REVIEW_MAX_ITER` rounds. The
runner lowered its own bar and carried on — by design, and the one autonomy event where it decides
by itself to ship less.

**What you do:** the decision leaves a trail in three places. `warn "PUBLISH_ON_REVIEW_BLOCKED=draft
— moving on to PR in draft mode"` on the terminal, a `DEGRADED` line in
`.sdd/logs/<mission>/pipeline.log`, and one `event:"degraded"` / `kind:"review-to-draft"` row in the
autonomy ledger — visible in `sdd autonomy` and in the judge's `escalations`. Read the last
`40-review-r<N>.md` for the real grade, then choose: merge the draft with the open items visible, or
hand the mission back to REVIEW with more rounds.

**Reading the count:** all three trails are written **once per run**, so `review-to-draft: 3` in
either reader means three runs — never one run that degraded three times.

**On Claude,** the draft PR phase keeps its ordinary guards and retry. If control returns to
an exhausted REVIEW, the runner records `blocked` / `budget-exhausted` in REVIEW instead of
redirecting to draft publication again.
For Codex, rc 2 hands the draft to the worker under its separate PR authorization.
Use `sdd why <mission> PR` after publication to inspect the PR gate.

**Do not:** silence it by setting `PUBLISH_ON_REVIEW_BLOCKED="off"` and re-running until the review
passes. Off is the default precisely because a stop is louder than a draft; switching it on and then
hiding the record is the worst of the two.

---

## `sdd preflight` fails: an agent is `stale`

**Symptom:** `agent sdd-<x>.md stale — .claude/agents/sdd-<x>.md no longer matches <kit>/agents/…`,
and the preflight refuses before any mission starts. Under Codex this is a warning, because the
session reads the kit source.

**Cause:** Claude Code loads the **copy** in `.claude/agents/`, never the kit source. The two
drifted — usually a kit that moved (`git pull`, a kit mission) with nobody re-installing. Until the
mission `20260816-kit-como-alvo` the preflight only checked that the copy **existed**, so "source
corrected" and "agent still running the old text" looked identical: green on both.

**What you do:** `sdd install` to read the diff first, then `sdd install --force` to adopt the kit
version. If the divergence is a deliberate customisation, keep it and record in the kit's `TODO.md`
why — but the preflight will keep failing, and that is the point: a target running an agent of its
own should have to say so out loud.

**Not the same as** the next entry: that one is information at install time, this one is a gate
refusing to spend a session on an agent that is not the one you think you are running.

---

## `sdd run` refuses a phase: "agent sdd-<x> is not installed", in a linked worktree

**Symptom:** `agent sdd-<x> is not installed in <repo>/.claude/agents/ — the harness loads the copy
and refuses an unknown --agent; this is a linked worktree, and the agent mirrors are ignored links
of each checkout, so a new worktree starts without them: run 'sdd link-agents' here.` (a warning
under `--dry-run`).

**Cause:** the target keeps its agent mirrors as ignored links (`sdd-link-agents`), and a link that
Git ignores is not checked out: every new `git worktree add` starts without them.

**What you do:** `sdd link-agents` in that worktree. In a **main** checkout the same refusal names
`sdd install --force` instead — there the cause is a kit that gained a hat since the repo was
installed, and that is still the right command.

---

## `sdd run`, `sdd retry` or `sdd preflight` reports that the kit is off its default branch or behind it

**Symptom:** the command reports the kit's branch or lag once. On the default branch, commits
touching `bin/`, `agents/`, `templates/` or `config/` produce a warning on stderr with the count
of those commits. Each commit counts once, even if it touches several of those paths. Lag confined
to other paths, such as `TODO.md` and its baseline, produces an informational line on stdout.

**Cause:** the warning refers to the source checkout. Project runs that prepare a detached copy
report source lag before switching to the copy. The default branch comes from the kit's own
`origin/HEAD`, with
`origin/main` and `origin/master` as fallbacks. The count uses the kit's tracking ref from the last
fetch. These commands do not fetch.

**What you do:** the line names the command — `git -C <dir> switch <d>` or `git -C <dir> pull
--ff-only`. When the branch is on purpose, ignore it: it is a warning, never a stop. A linked
worktree of the kit (a kit mission), a detached `HEAD` and a kit that is not a git checkout of its
own say nothing, and neither does `--dry-run`.

---

## `sdd install` shows a diff in the agents

**Symptom:** warnings "agent X differs from the kit version" with a diff.

**Cause:** the target repo has a customised (or old) version of the agent. That is information,
not an error.

**What you do:** `sdd install --force` adopts the kit version. If the customisation was
deliberate, keep it — and record in the kit's `TODO.md` why it exists: a recurring customisation
is a sign the kit's agent needs to change.

**A symlinked agent is never written through.** When `.claude/agents/sdd-<x>.md` is a link (what
`sdd-link-agents` makes), `--force` says `linked to this kit` when it points here, and otherwise
warns `is a link to <path> — not touched`, a broken link included. The destination is left byte
for byte as it was: replacing the link would undo a choice the human made. To adopt this kit's
version, replace the link by hand.

---

## A suite step `timed out after N s`

**Symptom:** `tests/run-all.sh` prints `✗ <step> timed out after N s`, keeps going, and ends red.
Inside the mutation catalogue the same thing shows up as `FAIL TIMED-OUT: <mutant> — a step
outlived its timeout inside the mutant; inconclusive, never caught`, and `sdd health` is red.

**Cause:** every step runs under the deadline `step_timeout` (in `tests/run-all.sh`) gives it —
8 times its idle time, floor 60 s. A rule that recurses or a lock that never releases used to hang
the suite with no message; now it is named. A loaded machine can also be slow enough to hit it. In
a mutant, the suite exits 124 and the catalogue reads that as **inconclusive**: a deadline is not
a kill, and counting it as one would let a slow machine buy a point the sabotage did not earn.

**What you do:** run the named step alone. If it hangs, the bug is in that step. If it is only
slow, measure it idle and move its number in `step_timeout` in a commit with a reason. A step added
without a line in that table is refused (`declares no timeout`) and never run. Ctrl-C still stops
the suite while a step runs (`timeout --foreground`).

---

## A suite step exceeds its timeout

**Symptom:** `tests/run-all.sh` prints `exceeded its … timeout, retrying (2/2)` for a step.

**How the kit reacts:** in a normal suite, a deadline confirmed by GNU `timeout` gives that step
one more attempt with the same deadline. The second attempt determines the step's verdict.
A process that exits on its own with 124 or 137 fails on the first attempt. Inside a mutant,
the first confirmed timeout ends the measurement as inconclusive with rc 124.

**What you do:** read both attempts in the suite log. If the second succeeds, a later
`--green` runs that sensor again when a Check requests it. The outputs of other eligible
steps remain available for reuse. See [ADR 0039](adr/0039-reuse-green-suite-sensor-output.md).

---

## The Checks or the suite end red only when they run side by side

**Symptom:** one of these lines, in `tests/run-all.sh` or in `tests/check-checkpoint.sh --green`:
`the tree or HEAD changed while Checks ran side by side or shared a sensor`, `<step> died without a verdict`,
`no slot can be opened in <dir>`, or a step that is red in the suite and green when run by itself.

**Cause:** steps and Checks run up to six at a time (`tests/pool.sh`). A Check that writes to the
tree may have changed what the one beside it was reading, so no answer of that run counts. The same
goes for a sensor whose one run answers several Checks. A step
without a verdict was killed from outside, almost always by the kernel short of memory. The slots
are files in `/tmp/.sdd-test-slots-<uid>`, and something took the directory away.

**What you do:** run the same command with `SDD_TEST_JOBS=1`, which is the serial run. If it is green
there, the step or the Check shares something with another one: give it a fixture of its own. If it
is red there too, being side by side has nothing to do with it. Do not lower the number for everyone
to hide one sensor. The note `(tests run one at a time: <reason>)` is not a failure: the machine was
short of what the reason names, and the run took the slow way.

---

## The kit's own suite is red with `kit-touched` on an assertion about something else

**Symptom:** `tests/run-all.sh`, run in the kit, goes red in `check-autonomy.sh` or `check-gates.sh` on
an assertion whose subject is not the kit guard — it expected `kind:no-progress` (or another kind)
and got `kind:kit-touched`, or counted fewer sessions than it expected — and the same commit is
green when the suite runs again with the tree left alone.

**Cause:** the kit was edited while its own suite ran — by you, by an editor saving a buffer, by
another session, or by a step running beside this one that makes a folder in the checkout and is
not in `.gitignore` (`check-health.sh` names that folder). Those two sensors drive `sdd run`, `sdd retry` and `sdd close` with stubbed
sessions and with the kit under test as `SDD_HOME` (`grep -cE '"\$SDD" (run|retry|close)\b'`: 124
call sites in `check-autonomy.sh`, 47 in `check-gates.sh`), and the kit guard samples that checkout
around every one of them. A file saved in the middle is, to the guard, the kit moving during a
phase, so the fixture's run stops with `kit-touched` and the assertion reads the wrong kind. Since
#233 the guard compares the dirty tree path by path and by content, so this happens whether the kit
was clean or already dirty when the suite started; before it, the stamp compared `<sha>|<dirty>`
alone and only a clean kit turning dirty tripped it. The mutation catalogue is not affected: every
mutant runs on a copy in `mktemp -d`, which is not a git checkout, and the guard is silent there —
the stamp `sdd health` writes is as honest as ever.

**What you do:** run the suite again without touching the kit while it runs; draft elsewhere (a
scratchpad, another worktree). A red that comes back on the untouched tree is a real one.

---

## `sdd install` refuses to run: the kit has no `config/starter.conf`

**Symptom:** `error: the kit at <path> has no config/starter.conf …`, rc 1, and **no**
`.sdd/config.sh` in the target repo.

**Cause:** the kit checkout is incomplete — a partial copy, a clone that lost a file, a `$PATH`
pointing at a `bin/sdd` whose `config/` was left behind. `sdd install` builds `.sdd/config.sh`
out of that template.

**What you do:** re-copy or re-clone the kit, then run `sdd install` again. The guard fires
**before** the file is written, so there is nothing to clean up on the target side.

⚠️ **Reading an older target.** Before this guard existed the redirect ran anyway and left a
**0-byte** `.sdd/config.sh` behind. The damage is not the first run — it is the *second*: the
next `sdd install` finds the file, prints `ok … already exists (preserved)` with rc 0, and the
repo carries on with no `TEST_CMD` at all. A target whose gates behave as if every key were
empty is worth one `wc -c .sdd/config.sh`; on `0`, delete it and install again.

---

## The runner refused to switch to the declared branch

**Symptom:** `sdd run` (or `sdd retry`) exits before opening any session, naming the declared
branch or approved artifacts that differ between branches.

**Cause and what you do**, one per message:

| The runner said | What happened | What you do |
|---|---|---|
| `cannot switch from '<source>' to '<destination>': <files> differ or are missing …` | The existing destination does not carry byte-identical `00-missao.md` and `01-plano.md`. The checkout did not happen. | Compare the named files and decide which approved intent is current. Bring both branches into agreement before retrying; do not copy checkpoint, notes or handoffs merely to satisfy this check. |
| `could not switch to the branch '<name>' … — git said: <git's own message>` | git declined the checkout. Usually the working tree carries changes the switch would overwrite. | Deal with the tree the way you would for any checkout — `git stash`, commit, or discard. The kit will not choose for you: picking one of those three is deciding whose work survives. |
| `the branch '<name>' … starts with '-' — git would read it as an option` | the declared name would reach `git checkout` as a flag. `git checkout -f` is a legal command that returns 0 and throws the whole dirty tree away, so the shape is refused before git sees it. | Fix `branch:` in `00-missao.md`. |
| `after switching from '<source>' to '<destination>', <files> no longer match …` | The approved artifacts changed between the pre-check and the completed checkout. The runner is now on the destination, but stopped before writing an intervention or opening a session. | Return to the named source, inspect who moved the branch or working tree, and reconcile the named files before retrying. |

**How the kit reacts:** it stops, every time — `die`, no session spent, nothing guessed. Carrying
on from wherever the checkout left the tree is the SQ-97 class the field exists to close
([the mission's branch](pipeline.md#the-missions-branch)).

A mission that should not move branches at all names the branch it already runs on — the one
value on which the runner does nothing. The `<…>` placeholder the template ships is a no-op too,
but only with `JIRA_ENABLED=true`, where the TICKET phase fills it; with JIRA off `gate_PLAN`
refuses it, because nothing would ever create the branch.

---

## A conflict with the base branch on push

**Symptom:** `50-pr.md` with `status: blocked` and the reason for the conflict.

**Why:** `sdd-publisher` **does not resolve conflicts**, by design. Resolving a conflict is
deciding which of two intents wins — human judgement. An automatic rebase here is the cheapest way
to lose somebody else's work.

**What you do:** on the mission branch, `git merge origin/<DEFAULT_BRANCH>` and resolve the
conflict there — **never a rebase**: the checkpoint and the handoffs cite hashes that `gate_EXEC`
looks up in the history of `HEAD`, and a rebase takes them out of it. Then remove the `status:` line
from `50-pr.md` and `sdd run <mission>` for the PR phase to carry on. Since
`20261121-l3-gates-do-fim-da-linha` the blocked `50-pr.md` stops the line itself (`handoff-blocked`,
rc 3, see the section above), and the reason names this merge.

---

## TEST_CMD leaves a process running

**Symptom:** `sdd preflight` warns `TEST_CMD left a process running after it exited: pid <n>,
executable <name>`, and the command does not return until that process ends; a gate, `sdd status`
or `sdd why` waits the same way, with the supervisor saying that the processes it left running hold
the checkout.

**Cause:** the command started a process that outlives it, usually a build server. The kit's lock
on the checkout is released only when every descendant has been reaped, so a server that stays up
for minutes holds every kit command that runs `TEST_CMD`. Measured in `dotp-remake` (.NET):
`dotnet build` left seven MSBuild nodes and `VBCSCompiler`. The preflight finds them by a tag that
`run_check_cmd` puts in the command's environment (`SDD_CHECK_TAG`), and names each by pid and the
kernel's executable name, never by its arguments, which can carry a credential.

**What you do:** make `TEST_CMD` leave nothing behind. For .NET, both remedies were measured: pass
`--disable-build-servers` to `dotnet build`/`dotnet test` (nothing is left), or end the command
with `dotnet build-server shutdown`. Other toolchains were not measured; the rule is the same:
turn the build server off inside `TEST_CMD`, or shut it down as its last step. A process that
rebuilt its environment (`env -i`) is not seen by the warning.

---

## A gate says `TEST_CMD did not run (rc 126/127 …)`

**Symptom:** `gate_EXEC`, `gate_QA` or `gate_REVIEW` refuses with `TEST_CMD did not run (rc 127: …)
— the suite never started`, usually in a linked worktree; a second lap over the same tree stops as
`no-work` before opening a session. Over a dirty tree `gate_EXEC` stops the line at once instead
(rc 3, `dirty-tree`, below); `gate_QA` and `gate_REVIEW` have no dirty-tree stop.

**Cause:** the shell could not start the command (no such file, no execute bit). A linked worktree
is born without ignored paths such as `.venv` or `node_modules`, and a `TEST_CMD` that names one
exits 127 there. Since `20261121-l3-gates-do-fim-da-linha` this is its own reason
(`test_cmd_red_why`), not "the suite is red".

**What you do:** give the tree what the line of the reason names (create the `.venv`, run the
install), then `sdd run` again. Do not hand it to a session: no agent fixes a missing environment
by editing code. Over a dirty tree, in `gate_EXEC` only, the reason reads `…, or stopped at its
first step, over a DIRTY working tree` and the line stops (rc 3, `dirty-tree`): a log of one line
cannot tell a command that never started from a silent first step followed by a missing one, so
commit what belongs to the mission or `git restore` what does not, as well. An exit 127 **after**
the log printed output (one of the suite's own commands is missing) is read as a suite that
started, and says so, once the log holds more than one non-empty line: a log of exactly one, even
with output before the error (`printf x; no_such_cmd` puts the `x` and the shell's message on one
line), reads as a command that did not run; that suite ran against the tree, so over a dirty tree `gate_EXEC` answers
with its dirty-tree stop instead. An exit 126 or 127 with no output at all is read as
a red suite, citing its log: the shell always writes its own message when it cannot start a
command, so a silent one is the suite's own exit status.

---

## REVIEW reopens after a round graded A

**Symptom:** the newest `40-review-r<N>.md` has A in every criterion, and `gate_REVIEW` still refuses,
naming a short sha and a path committed after the round.

**Cause:** since `20261121-l3-gates-do-fim-da-linha` (ADR 0024) code committed after the round
reopens the phase (`review_later_code_ok`): a commit that is not a merge, newer than the one that
added the round, touched a path outside the `writes:` of the REVIEW and DOCS hats. The round did not
see that code.

**What you do:** with the default or below a positive `REVIEW_MAX_ITER`, nothing by hand — the next derived lap opens a delta round
(ADR 0023) over that code, and that round, a fresh review of the head, is what clears the refusal.
Reverting the commit does **not** clear it: the gate reads each commit after the round, never the
net diff, so the commit and its revert both stay in the range, and the head after the revert still
needs that fresh round. At the ceiling the derived lap opens no round (the line stops as
`BLOCKED in REVIEW`, rounds counted in total on disk); ask for the round explicitly with
`sdd run <mission> --phase REVIEW`, which the ceiling does not refuse. Prose the DOCS phase writes,
a merge of the base and a mission already in the base do not reopen.

---

## The `PR` gate passes while `sdd run` is still active

After the PR gate passes, `sdd run` rechecks the pipeline gates to detect any
artifact that changed during publication. This applies both on the first
attempt and after the inline retry. Wait for the runner to exit before editing or removing the worktree.
Run `sdd checkout-owner` from that worktree and wait for `CHECKOUT-FREE`. The supervisor can
hold the checkout after the worker exits while it waits for descendants.

---

## The `PR` gate refuses: the head of the PR, or `verified_head:`

**Symptom:** `gate_PR` refuses with the PR head and the mission head side by side, or says that
`verified_head:` in `50-pr.md` does not cover the head.

**Cause:** since `20261121-l3-gates-do-fim-da-linha` (ADR 0024) the gate reads `headRefOid` and
compares it with the head of the mission (`mission_tip`), and reads the sha the publisher ran step 2
on. A commit pushed after the verification, outside the mission folder, leaves the PR on code
nobody verified.

**What you do:** a head that differs is a `git push` away. A stale `verified_head:` is the
publisher's next lap: it runs step 2 again on the head and rewrites the sha. The value is a hex sha,
never a ref: `HEAD` or a branch name would resolve to the head itself and is refused as no commit
sha. A merged PR is not compared.

---

## The `PR` gate refuses: "no green mutation catalogue for this content"

**Symptom:** every other gate is green, the branch is ready, and `sdd why <mission> PR` answers
`no green mutation catalogue for this content — run 'sdd health' (since 4c86712 TEST_CMD does not
run the catalogue, so no gate before this one measures it)`. Running `tests/run-all.sh` by hand
answers `suite green`, which makes the refusal look like a lie. It is not.

**Cause:** the catalogue is opt-in — `TEST_CMD` does not run it — so no gate before this one has
measured whether the suite's assertions still bite. The `PR` gate therefore demands the **artifact**
`sdd health` leaves behind: a stamp keyed on the **tracked** content of `bin/ tests/ templates/
config/ agents/` (`agents/` since ADR 0015 §1), minus the backlog ratchet
`tests/health-baseline.txt` (ADR 0014). Three states produce
this message and only the first is common:

- **this content's key was never stamped** in this clone — the ordinary case, and usually it means
  a commit landed after the last `sdd health`. The stamps live in `<git-common-dir>/sdd-mutation/stamps/`,
  one file per key, shared by the main checkout and every linked worktree (ADR 0021), so a
  catalogue run over the same content in any checkout of the clone counts;
- **the catalogue judged this content against its key** — a census that disagrees, a gap, a survivor
  or a TIMED-OUT mutant — so the key was removed rather than left behind. A red fast suite alone
  removes nothing (ADR 0021 §4);
- **the tree moved while the catalogue was running** — a commit, or an editor swap file, landing
  during the round, which takes hours. `sdd health` says so out loud
  (`the measured tree moved WHILE the catalogue was running`), stamps nothing and takes no key away,
  because the green it just reported is about content that is no longer there.

A fourth state has a message of its own: `no mutation stamp is possible for this tree: <reason>,
then run 'sdd health'`. The key cannot be computed at all — one of the five paths is missing, the
root is not a git checkout, a tracked file was deleted from the working tree, nothing under the five
paths is tracked, or a tracked entry cannot be read (a submodule, a sparse entry, a broken symlink).
The reason names its own fix; `sdd health` refuses to stamp with the same sentence, and on a kit
installed as a plain copy (not a git checkout) it only warns, because no gate can demand a stamp
there.

**How the kit reacts:** it stops, and it stops **last** — after `50-pr.md` and `gh pr view`, so the
likelier failures still speak first. Nothing is pushed, nothing is merged. In a repo without
`tests/check-mutation.sh` this requirement does not exist at all. With the PR open and the stamp
the only thing missing, `sdd run` itself stops with rc 2 and opens no session (`the stamp is not
headless`): the publisher never runs `sdd health` (ADR 0015 §1). In the fourth state the stop says
so (`no './bin/sdd health' can stamp this tree as it stands (<kind>)`) and asks for the fix first;
for a stamp that is merely absent or stale it keeps the review-bot order (#228).

**What you do:** run `./bin/sdd health` from a checkout that holds the content the PR ships — the
mission's worktree, usually; the key lands where every checkout of the clone reads it — and run it
**after the last commit that touches a tracked file under `bin/ tests/ templates/ config/
agents/`**. The catalogue takes hours: 10 h 58 min for 775 mutants with no killer
map, on 2026-10-25 for PR #327 (ADR 0021). A green round ends with `mutation stamp written` and the
gate opens. Two things worth knowing before you start it:

- editing `CLAUDE.md`, `CONTEXT.md`, `docs/` or `TODO.md` does **not** invalidate the stamp, so the
  DOCS phase can work freely — and since ADR 0014 neither does `tests/health-baseline.txt`, where
  the backlog ratchet lives, nor a file git ignores (a `tests/debug.log`). Recording an
  out-of-scope finding used to cost the stamp (#117); it no longer does. A **new** file under the
  five paths stays outside the key until it is tracked (`git add` is enough), and from then on the
  gate refuses until `sdd health` runs again. The route the kit used while the collision stood is
  still the right way to carry findings — the one `20260901-o-revisor-so-acha` walked six times: EXEC, QA and each REVIEW round write the finding
  into their own handoff, under `## Achados fora de escopo`, and the DOCS phase transports the lot
  into `TODO.md` with the ratchet line moving in the **same commit**, before running `health`. Two
  things make that route work rather than lose findings. The line has to be **complete** where it
  is first written — a pointer to an entry nobody created yet is a lost finding; and a round that
  routes nothing new still says which earlier ones are still standing, or the transport carries
  half. Both were paid for here: seventeen findings, six phases, one commit;
- do not start it on a tree you are still committing to. The window guard will refuse the round and
  you will have spent the wall-clock for nothing.

Design, and why this is a stamp rather than CI, is
[ADR 0004](adr/0004-mutation-catalogue-owner-stamp-not-ci.md).

When the content key is new, `sdd health` evaluates the entire catalogue. The pilot command
`SDD_MUTATION_REUSE=1 ./bin/sdd health` checks eligible kill witnesses first. Missing receipts,
changes to the audited inputs, and unsupported toolchains cause execution. `./bin/sdd health --full`
forces every mutant to run even when the environment enables the pilot. Both paths require current
unsabotaged controls and the complete score.

If a control fails, the catalogue reports `HARNESS-BROKEN` and shows the last lines from that
control before cleaning up the sandbox. For a reordered control, the message names the step that
ran first. To reproduce its order in isolation, run `tests/check-mutation.sh --only <slug>` with
a slug whose recorded killer is that step. The catalogue runs the unsabotaged control in
that order and checks its result before reporting the mutant's verdict.

---

## `sdd health` ran three times for one branch

**Symptom:** nothing fails. The branch is fine, every round is green, and the stamp is valid at the
end. It just cost an hour and a quarter instead of twenty-five minutes, because the catalogue was
run once per review round instead of once per branch.

**Measured**, on PR #45 of this kit: three rounds of ~22 min. The first stamped the author's own
review fixes; Codex then posted four findings, all valid, and the fixes killed the stamp; CodeRabbit
then posted ten, eight valid, and two of those touched `bin/sdd` and killed it again. One round
would have covered all three, for the same final content.

**Cause:** the stamp is keyed on the **tracked content** of `bin/ tests/ templates/ config/ agents/`, so it is worth
exactly as much as the promise that the code will not change again. Stamping while review is still
in flight is stamping a draft. And the reviewers cannot be consulted earlier — the PR bots (Codex,
CodeRabbit, Copilot) only run **after** the pull request exists, so opening the PR is what starts
them, not what ends the work.

**What you do** — collect every review source first, fix in one batch, stamp last:

1. open the PR (this is what triggers the bots) and **do not stamp yet**;
2. run the local `codereview` pass in parallel, while they work;
3. wait for all of them to post — a bot that is silent has not necessarily finished, and one that
   reports a quota limit has not reviewed at all, which is a coverage gap rather than an approval;
4. verify and fix everything in **one** pass;
5. run `./bin/sdd health` **once**, after the last commit that touches the five stamped directories;
6. resolve the threads and merge.

Two things that keep the rule from becoming folklore:

- **A review round that only touches documentation does not cost a stamp.** Of the ten CodeRabbit
  findings above, six were prose; only the two in `bin/sdd` forced the re-run. Ask before you
  reach for the command, rather than re-running it on suspicion:

  ```bash
  git ls-files -z -c -- bin tests templates config agents ':(exclude)tests/health-baseline.txt' \
    | LC_ALL=C sort -zu | xargs -0 -r md5sum | md5sum | cut -d' ' -f1   # the key; a file of this name
  ls "$(git rev-parse --path-format=absolute --git-common-dir)/sdd-mutation/stamps/"   # ...here: measured green
  ```

  It is the same listing `mutation_stamp_key` hashes (ADR 0014). The `find` one-liner that stood
  here before measured untracked and ignored files and the ratchet, and answers differently now.
  And since ADR 0021 a run on suspicion costs the fast suite, not the catalogue: over a key already
  in that directory, `sdd health` skips the catalogue and says `catalogue skipped`.

- **An open PR carrying a stale stamp is only safe while nobody merges it.** `gate_PR` reads the
  stamp when the gate runs, which for a hand-opened PR is at merge time — so the protection is
  holding the merge, and the belt-and-braces version is opening the PR as a **draft** and marking it
  ready only once the final round is green. The same ordering that saves the wall-clock is what
  keeps unmeasured content off `main`, which is the whole subject of the section above.

Recording the out-of-scope findings this ordering produces no longer costs a round: since ADR
0014 `tests/health-baseline.txt` is outside the stamp key, so the `TODO.md` entry and its ratchet
line may land before or after the single round.

---

## `sdd health` in the main checkout is slow again after a kit mission

**Symptom:** a kit mission ran in its linked worktree (ADR 0016 §2), went green there, merged, and
the worktree was removed. The next `./bin/sdd health` in the main checkout runs the whole catalogue
instead of saying `catalogue skipped`, or `./bin/sdd health --release` says on line 6 that the stamp
is absent or stale, although the worktree's catalogue went green on the content `main` now carries.

**Cause, before ADR 0021:** the stamp lived in `.sdd/logs/` and the killer map in `.sdd/cache/`,
both ignored and both per checkout, so the worktree's `sdd health` wrote them **there** and
`git worktree remove` deleted them. Measured on batch 5 (2026-10-07): the worktree held a map of 676
mutants against 619 in the main checkout, and a stamp whose key was exactly the key of `main` after
the merge — 64 minutes of catalogue that the removal would have thrown away. The way out was to
bring both back by hand.

**Since ADR 0021** both live in the git common directory the worktree shares with the main checkout,
`<git-common-dir>/sdd-mutation/stamps/<key>` and `<git-common-dir>/sdd-mutation/killers.tsv`, so the
removal keeps them and nothing comes back by hand. When the main checkout still pays the catalogue,
one of these holds:

- **the merge carries content the worktree never measured:** another PR moved the key between the
  stamp and the merge. The catalogue runs, and it should;
- **the `bin/sdd` that ran predates ADR 0021:** it writes `.sdd/logs/mutation-stamp`, which nothing
  reads any more, and it never skips. The `sdd` on the `PATH` resolves to the main checkout (ADR 0016
  §2), so until that checkout reaches the merge that brought ADR 0021, `sdd health` is the old kit:
  inside a mission's worktree, run `./bin/sdd health`;
- **there is no shared map yet:** until the first catalogue run after ADR 0021, `killers.tsv` does
  not exist. Each checkout reads its own `.sdd/cache/mutation-killers.tsv` as a seed, and a worktree
  without one runs in the plain order, which costs time and never a verdict;
- **another clone** of the repository does not share the directory, and measures again.

**What you do:** read line 6 of `./bin/sdd health --release`, which never runs the suite. Green: the
key is in the set, and `./bin/sdd health` skips the catalogue. Red: this content was never measured
green in this clone, and one `./bin/sdd health` pays for it. Copy nothing. The union of the maps and
the copy of the stamp that this entry used to teach went away with the per-checkout files, and a
`.sdd/cache/mutation-killers.tsv` left in a checkout is read only for the mutants the shared map does
not know (ADR 0021 §5).

The gate logs are still per worktree. To keep them, before `git worktree remove`, run
`mkdir -p .sdd/logs && cp -Rn <worktree>/.sdd/logs/<mission> .sdd/logs/` from the main checkout (a
checkout that never ran the runner has no `.sdd/logs/`, and a `cp` into it fails). The `-R` because it is a
directory (a plain `cp -n` refuses it, and the logs go with the worktree); the `-n` so nothing of
the main checkout is overwritten. When `-n` skips a file that already exists here, upstream
coreutils 9.2+ exits non-zero; Debian and Ubuntu keep the old exit 0 and print a "non-portable"
warning instead (measured on Ubuntu's 9.4). Neither overwrites anything.

---

## `sdd health` fails: the backlog count moved

**Symptom:** `sdd health` exits 1 with **two** lines about the same number — `fail  finding
outside the baseline: todo-findings <N>` and `fail  stale baseline: 'todo-findings <M>' is no
longer a finding — delete the line` — while every other check stays green.

**Cause:** nothing is broken. `TODO.md` gained (or lost) findings and `tests/health-baseline.txt`
still freezes the old count. Both messages fire from a single edit because the emitted finding is
new **and** the frozen line lost its pair — the ratchet bites both ways on purpose: debt may not
grow in silence, and a list describing a world that no longer exists is worse than no list at all.

**How the kit reacts:** `sdd health` only. The ratchet is deliberately **outside** `TEST_CMD`: a
cap inside the suite would fail `gate_EXEC`/`QA`/`REVIEW` of every mission in flight, including the
one that just recorded the finding.

**What you do:** write the new number into `tests/health-baseline.txt` **in the same commit** as
the finding that moved it. That is the whole point — growing stays allowed, growing undeclared does
not, and the count moves in a diff with an author. Take `<N>` from the failure message or from
`tests/check-todo.sh` (`  ok    N finding(s) …`), never from a `grep -c` of your own: a grep does
not know where the open section ends. Findings closed with
`RESOLVED by <hash>` keep counting until the hashes are proven and the items are deleted.
Follow the [post-merge chore](finding-prs.md#the-post-merge-chore-of-a-mission) for the proof
and the recount. The count usually drops in that chore, not in the mission that fixed the items.

---

## Upstream skill drift

**Symptom:** a gate fails even though the artifact looks correct.

**Cause:** the kit anchors on **few** format points of third-party skills, and those can change:

| Gate | Anchor | Skill |
|---|---|---|
| QA | `**Status:** closed` in the report; `Pending` rows in the matrix; `**Status:** open` in the bugs | `qa-execution` / `qa-report` |
| REVIEW | the `### Overall Grade` section and the `Grade` column | `codereview` |

**What you do:** check the skill's current format and adjust the anchor in `bin/sdd` — and update
`tests/check-gates.sh` in the same commit, so the sensor catches the next drift. `sdd health`
compares the fixtures against the installed skills and reports the divergence on its own.

---

## Cost higher than expected

**What you do:** `.sdd/logs/<mission>/pipeline.log` has one line per session with cost and
duration; `<PHASE>-<ts>.stream.jsonl` beside it has that session's whole event stream, so an
expensive phase can be read turn by turn instead of guessed at — and `tail -f` on it answers
"what is it doing right now?" while the phase is still running.
The damage cap is a **per-session** ceiling, not a mission budget, and it is **four keys and not
one**. `BUDGET_PER_PHASE_USD` (default 15) applies only to the phases with no key of their own —
DOCS, PR, TICKET, KAIZEN. The three expensive phases read their own: `BUDGET_EXEC_USD` (25),
`BUDGET_QA_USD` (25), `BUDGET_REVIEW_USD` (40). ⚠️ **Raising the global does not raise those
three** — the commonest way to spend an afternoon wondering why a REVIEW keeps dying on the same
ceiling. Full table in [`config/schema.md`](../config/schema.md).

If a phase is expensive over and over, the problem is usually a badly sliced plan — big sessions
re-exploring what the "verified context" should have handed over ready. Raising the cap for that
phase buys a longer session against the same wall.
