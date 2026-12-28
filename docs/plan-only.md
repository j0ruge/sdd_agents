# PLAN-only — the planning half, without the headless pipeline

How to adopt `00-missao.md` / `01-plano.md` / `checkpoint.md` in a repository that is **not** going
to run `sdd run`, and how to set up a brand-new project for it.

## Why this mode exists

`PLAN` is a declared phase (`PHASES="PLAN TICKET EXEC QA REVIEW DOCS PR"`), and the runner refuses
to execute it:

> `# PLAN is interactive by design: the human takes part in the grill. The runner does not boot`
> `# the planner.`

So the planning half was already detached. What this document adds is the other half of the
observation, **measured on `sales_quote`, in its mission of 2026-09-08 (`docs/handoffs/20260908-…` there)**:
a plain interactive session read `checkpoint.md` and executed all seven increments by hand —
TDD, sabotage per sensor, checkpoint updated as the last act of each one — without `sdd run` ever
being called. The artifacts carry enough contract to drive a human-present session on their own.

That makes PLAN-only a real adoption tier, not a degraded one:

| | PLAN-only | Full pipeline |
|---|---|---|
| Artifacts | `00-missao.md`, `01-plano.md`, `checkpoint.md` | all of them, through `50-pr.md` |
| Who executes | an interactive session, reading the checkpoint | `sdd run`, one headless session per phase |
| Needs a trustworthy `TEST_CMD` | no — the human reads the failures | **yes**, it is the only sensor the gates run |
| Needs budgets, `QA_MAX_ITER`, `MODEL_*` | no | yes |
| Needs `sdd preflight` | **no** — see the warning below | yes |
| Cost of adopting | a config file and a symlink | that, plus a preflight that spends real money |

## Setting up a new project

Before installing, inspect `git status --porcelain`, `git diff` and `git diff --cached`.
Use a clean checkout of the chosen base if existing work overlaps files the installation
will change. Keep preexisting staged and unstaged edits in their original checkout.

```bash
cd ~/repos/<project>
sdd install                    # writes .sdd/config.sh and copies the agents
sdd-link-agents                # links the agents and slash commands into .claude/, and gitignores them
$EDITOR .sdd/config.sh
mkdir -p docs/handoffs
```

In PLAN-only mode only these keys matter — leave the rest as `sdd install` shipped them, commented:

| Key | Why it matters here |
|---|---|
| `PROJECT_NAME` | names the mission in the artifacts |
| `DEFAULT_BRANCH` | **derive it, never assume**: `git symbolic-ref --short refs/remotes/origin/HEAD`; without it, `GIT_TERMINAL_PROMPT=0 timeout 5 git ls-remote --symref origin HEAD` (bounded the way `sdd install` bounds it, so a remote that does not answer cannot hang or prompt), then an existing `origin/main` or `origin/master` — the branch you stand on is the last resort and a guess (`sdd install` follows this order and says so). `sales_quote` is `develop`, not `main` |
| `OUTPUT_LANG` | the language of the artifacts; the kit itself stays English |
| `HANDOFF_DIR` | where missions live, normally `docs/handoffs` |
| `TODO_FILE` | where the planner parks out-of-scope findings |
| `JIRA_ENABLED` | `true` also makes `gate_PLAN` require a filled `versao:` |

Compare the installation diff with the starting state and review `.sdd/config.sh`,
`.gitignore` and `TODO.md` before staging. Keep credentials in the local environment and the generated symlinks
outside Git. For a first installation where these paths contain only setup changes, stage
and inspect that selection:

```bash
(
  git diff --cached --quiet || {
    printf '%s\n' 'The index already contains work. Review it before staging the SDD setup.' >&2
    exit 1
  }
  git add -- .sdd/config.sh .gitignore TODO.md &&
    git diff --cached --check &&
    git diff --cached -- .sdd/config.sh .gitignore TODO.md
)
```

Commit the reviewed setup separately and check `git status --porcelain` before `/sdd-plan`.
If preexisting edits overlap, keep them outside the setup commit and use a clean worktree.
If you also add the pointer to the target's `CLAUDE.md` (model at the end of this document),
review and commit that change before planning.

⚠️ **Do not run `sdd preflight` in this mode.** It fires two real headless sessions (each capped at
US$ 1) to prove that *headless phases* can execute a command and read the kit's templates — which is
exactly the half this mode does not use. Its other job, comparing the installed agents against the kit byte for byte, is moot once
they are symlinks.

## Per mission

```bash
/sdd-plan                      # interactive: brainstorm → grill → 00-missao, 01-plano, checkpoint
sdd why <mission> PLAN         # evaluates gate_PLAN — free, spends no session
sdd approve <mission>          # writes 'aprovacao: humano-YYYY-MM-DD' and commits it
```

`sdd why` is the cheap validator this mode needs. Without a runner ever booting, nothing else looks
at the artifacts, and format drift enters in silence.

Record a fresh independent reading before approving a draft that declares `plan_readback: v1`.
Present the readback receipt as the evidence for criterion c. It identifies the starting point,
change and Check for I1 in the version being approved.
See the [planner relay instructions](../commands/sdd-plan.md#when-the-artifacts-exist).

An approval receipt records the IDs of fix rows present at the time of approval.
A new fix can follow an approved blank line and add a separator of its own.
A blank line added on its own, including before a fix already recorded in the receipt,
or a change to an approved Check requires a fresh reading.
Older receipts without fix IDs follow the previous spacing rules. A fresh reading
records the IDs and applies the stricter check.

Before approving a draft, include `risk_links: v1` and give each mitigation a checkpoint Check or
a deferred mission. See the [risk-link rules](pipeline.md#plan--the-only-one-the-runner-does-not-execute)
for validation and compatibility with plans already approved.

For a new approval, `sdd approve` refuses staged, unstaged, or untracked changes outside the
mission directory and the ADR files it declares, even with stdin closed. It lists the paths before asking
for confirmation and checks again after any branch switch, before writing the approval or accepting
the ADRs. Ignored files are unaffected. Commit plan-related changes separately and leave unrelated
work for its owner before retrying. An already approved plan remains a no-op.
When the plan is still on the base and the mission branch has not been cut, keep proposed TODO
entries or recurrences in the plan. Present them at approval and record them in the TODO in a
separate commit once the mission branch is checked out. If TICKET will still name the branch,
leave the proposals in the plan even if approval succeeds on the base. Do not move existing
external changes to make the approval prompt appear.

### Codex planner

On a mission branch in its own worktree, set `SDD_KIT` to the absolute kit path and use its
planner relay. Set `QUESTION_ID` from the `status` output before answering.

```bash
"$SDD_KIT/bin/sdd-plan-codex" start 20261124-example 'Update the example command'
"$SDD_KIT/bin/sdd-plan-codex" status 20261124-example
"$SDD_KIT/bin/sdd-plan-codex" answer 20261124-example "$QUESTION_ID" A
# Repeat status and answer for any further question. Finish only at status draft.
"$SDD_KIT/bin/sdd-plan-codex" finish 20261124-example
```

The example starts a standalone plan. For delegated planning, append
`--campaign <absolute-campaign-dir> --lot <L>` to `start`. Mentioning a campaign or lot in the topic
does not engage the delegation checks.

The relay launches the SDD planner role under the read-only Codex sandbox, with the model and effort of
`CODEX_PLAN_MODEL` and `CODEX_PLAN_EFFORT` in `.sdd/config.sh` (defaults `gpt-6.3-astra` and `high`).
It records each human answer with the question ID and the text presented, then resumes the exact
Codex thread. If the relay loses the result of an active turn, `recover <mission>` resumes the saved
thread to recover the pending question or draft. If the first thread ID was not recorded, it opens
a new thread with the saved opening prompt. If a recovery fails, the relay still shows the saved
pending question. If `finish` rejects a draft, `recover` requests a correction in the same thread.
The record lives in this worktree's Git metadata and is removed with the worktree.
`finish` writes the three plan artifacts and fills the grill decision section with the recorded
questions and human answers. A reply that uniquely selects the option labelled `[recommended]`
by its letter or exact text produces a `(recommended)` mark and retains the original reply.
Other replies retain their text in `(other: ...)`, including older receipts without question text.
After an independent reading reports `LACUNA`, run `recover` to ask the planner for a revision,
`finish` to apply it to the materialized draft, then `readback` again. The existing draft must
still have a blank approval. The planner reads the materialized contents and preserves the
assigned ADR. If `finish` was interrupted, run it again to continue from files already updated.
The relay uses atomic file exchange and leaves separate operator edits for the operator to
reconcile before the next reading. It reports where it keeps displaced files, including after
successful replacement, so an already open editor can still save to its original file.
Run the usual checkpoint checks and approval gate next. If the draft requires an
ADR, allocate it with `sdd adr new` and record its path before approval.

### Docker checks in Codex

When an acceptance check needs Docker, including Testcontainers, probe the host and
the sandbox from the mission worktree before approval. Set `SDD_KIT` to the absolute kit path.
The sandbox probe uses the adapter that executes `TEST_CMD`.

```bash
docker_probe="timeout 5s docker version --format '{{.Server.Version}}'"
host_rc=0
bash -c "$docker_probe" || host_rc=$?
sandbox_rc=0
timeout 10s "$SDD_KIT/bin/sdd-codex" --sandbox-check "$docker_probe" || sandbox_rc=$?
printf 'host rc=%s; sandbox rc=%s\n' "$host_rc" "$sandbox_rc"
```

Record the results in `01-plano.md` and name the integration test command and where it will run.
A ready Docker environment returns zero and reports a server version. This probes access to the
daemon. Running the integration suite is the separate proof of container startup and test success.

- When the sandbox can reach Docker and the integration suite can run there, include that check
  in `TEST_CMD`.
- When only the host can reach Docker, keep the integration suite out of the sandbox `TEST_CMD`.
  Assign the host run to the worker or operator. For a ready PR or merge, record a passing host
  integration run and a passing sandbox gate on the same SHA. Publish a successful `local/ci`
  where used only after both pass. Repeat the checks for each new PR head, including after adding
  publication artifacts, and verify that the working tree and remote head still match the evidence.
- When neither environment can reach Docker, return the affected plan to planning. Approval waits
  for a verified route or for the owner to accept a scope with a different acceptance check.

### The `aprovacao:` trap, measured

`gate_PLAN` accepts **only** `auto` or `humano-*`:

```bash
case "$approval" in
  auto)     : ;;
  humano-*) : ;;
  *) GATE_WHY="... it must be 'auto' ... or 'humano-YYYY-MM-DD': run 'sdd approve $MISSION'" ;;
esac
```

The `sales_quote` mission cited above shipped with

```yaml
aprovacao: humano aprovou o plano em 2026-09-08 (grill de 8 perguntas + DDD + Kaizen)
```

— prose that reads as approval and that the gate **rejects**, because `humano-*` needs the hyphen.
It cost nothing there only because the runner was never invoked. Write the value with
`sdd approve`, never by hand: that is the failure the command exists to end.

## Going back to `sdd run`

A mission planned here can have its increments executed by something other than the
`sdd-executor` (another tool, a session of its own, the human by hand) and then be handed to
`sdd run` for QA, REVIEW and the PR. The runner derives the phase from the artifacts, so `sdd run`
starts past EXEC only when `gate_EXEC` passes, and the gate reads, in this order:

- under `ADR_CHECK=block`, the `adr:` of `00-missao.md` still resolving on disk;
- each row `done` of the `checkpoint.md` table carrying the bare short hash of a commit in the
  history of `HEAD` (a word, a hash that does not exist or one outside the branch is refused), and
  each row with a status the gate knows (`pending`, `doing`, `done`, `blocked`);
- no row `blocked`;
- no row `pending` or `doing`;
- `TEST_CMD` green;
- `20-handoff-exec.md` in the mission folder, written from the kit's `templates/handoff.md`, with
  its `## TL;DR` at most 20 lines (`HANDOFF_TLDR_MAX_LINES` in `bin/sdd`).

The last one is the step a run outside `sdd run` forgets: under the runner the `sdd-executor`
writes the handoff in the increment that leaves no row `pending`, and nothing else does. With
everything above it true, the gate answers

    every increment done and the suite green, but 20-handoff-exec.md is missing

which is what `magic_tutor` read after a plan had promised that the run would start at QA. A plan
the grill decides to execute outside `sdd run` carries that step at the end of its last increment
(§ 4 of `agents/sdd-planner.md`). Before you launch, ask the gate:

```bash
sdd why <mission> EXEC         # evaluates gate_EXEC — it runs the whole TEST_CMD, so it takes as long as the suite
```

## Why the target repository holds no templates

`sdd install` deliberately ships the agents and the config to the target, and **never the
templates**. The runner injects their absolute path into each phase's boot prompt, and
`sdd-planner` says so itself:

> a bare `templates/` resolves to nothing in a target repo, since the kit installs the agents and
> the config there but never the templates

In PLAN-only mode there is no runner and therefore no boot prompt, so the `/sdd-plan` command takes
that job: it names `$SDD_HOME/templates/` before the planner starts. That is the whole reason the
command exists — without it, an interactive session either guesses the path or writes the
artifacts from memory, and their headings are the contract the gates parse.

## Why the agents are symlinks

`sdd install` copies, and refuses to overwrite a copy that differs — good for a target pinned to a
known-good version, wrong for a kit under active development, where every improvement would need a
`--force` per repository.

Symlinking costs nothing to the runner: `sdd install` and `sdd preflight` compare with `cmp -s`,
which reads **through** the link and compares content, so a symlink reports as identical to the
source. `sdd-link-agents` also links the kit's slash commands under `.claude/commands/`, so
`/sdd-plan` is available when you open a Claude Code session at the target root.
If neither the target nor your user command directory provides `/sdd-plan`, `sdd preflight`
warns and tells you how to link it. PLAN-only adoption does not require running preflight.

After moving the kit, rerun `sdd-link-agents` from the new installation. It refreshes an untracked
command symlink whose absolute destination matches the old installation still named by the
target's `sdd-planner.md` agent link, even if the old installation no longer exists. The target's
`.gitignore` must contain the kit's command rule, and an old root still on disk must contain
`bin/sdd`. Sharing a root with the planner is not enough. If a command update fails, fix the
cause and rerun the installer. The planner link still names the old root until the commands
are in place.
The installer warns about other command symlinks or conflicting files and leaves them and their
Git index entries untouched. Missing commands are still linked, and an identical regular file
can still be replaced by the kit link.

The generated links are **gitignored** rather than committed: they carry this machine's absolute
path. A committed symlink dangles in every other checkout and breaks in silence. Recreate the links
with the command named in the target's `CLAUDE.md`.

## The `CLAUDE.md` block for a target repository

Pointer, not recipe — the recipe is this file. Write it in the target's `OUTPUT_LANG`, with the
kit's path on that machine in place of `~/repos/sdd_agents`; the English version is below, and the
file names and the `aprovacao:` key stay as they are, because they are contract:

```markdown
## Mission planning (the `sdd` kit)

Large missions are planned before any code is written, and the plan becomes three artifacts in
`docs/handoffs/<YYYYMMDD-slug>/`: `00-missao.md` (the intent), `01-plano.md` (the how,
self-contained) and `checkpoint.md` (the increment table, **read by a machine**).

- Start a mission: `/sdd-plan` — an interactive session, with brainstorm and grill.
- Validate the plan without spending a session: `sdd why <mission> PLAN`.
- Approve: `sdd approve <mission>` — **never** edit `aprovacao:` by hand.

The kit lives in `~/repos/sdd_agents`, and the full recipe is its `docs/plan-only.md`
(`~/repos/sdd_agents/docs/plan-only.md`). The agents in
`.claude/agents/sdd-*.md` and the commands in `.claude/commands/sdd-*.md` are symlinks into the
kit and are **not** versioned. In a fresh clone, run `sdd install && sdd-link-agents`.
```
