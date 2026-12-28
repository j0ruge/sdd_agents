# sdd_agents

A kit of **autonomous development agents**: from an approved plan to an **open PR**, with no human intervention in between.

The human takes part in two things: **planning** and **merging**. Everything else (TDD execution, QA, review, documentation, PR) runs in headless sessions chained by the `bin/sdd` runner.

## How it works (30 seconds)

```
[you] ──approve plan──▶ sdd-planner ──▶ bin/sdd run <mission>
                                             │
     TICKET → EXEC → QA ⇄ EXEC → REVIEW ⇄ EXEC → DOCS → PR
                                             │
                                        [you] ──▶ merge
```

Every phase is at least one **fresh session** of `claude -p` (context-overflow protection) — QA is
up to three, one per sub-step (in a project with no interface, just one). The state lives on disk,
in `docs/handoffs/<mission>/` of the target repo. There is no state file: the runner **derives**
the current phase from the artifacts and runs the first one whose gate is not satisfied — if it
died halfway, `sdd run` again resumes at the exact point.

**Success is never the model's answer.** Every gate is re-evaluated by the runner (it runs the
tests, greps the checkpoint, reads the `git log`). A label is not an artifact.

## Runtime requirements and checkout ownership

Coordinated commands require **Linux 5.3+ with readable `/proc`, Python 3.9+ (standard library),
Bash 4+ and the GNU userland**. The helper checks the kernel's `flock` and child-subreaper
capabilities before starting the command, including pidfd syscall availability under seccomp
and procfs task children enumeration (`CONFIG_PROC_CHILDREN`),
and before the paid preflight probes. No Python packages, daemon or service are required. macOS is not supported for coordinated execution.

One physical checkout has one execution owner. A competing command exits immediately with
**75 / `CHECKOUT-BUSY`**, before config, gates, branch changes or sessions. Symlinks share
ownership; separate Git worktrees can run independently. `sdd status <mission> --no-gates`
remains available and prints the current owner. A surviving child retains ownership even after
the CLI is killed; it is released automatically when the last descendant exits. See
[the execution contract](docs/pipeline.md#checkout-ownership) and
[recovery guidance](docs/failure-modes.md#checkout-busy-or-an-owner-that-died).

In a Git project, `sdd run`, `sdd retry` and `sdd close` select the kit commit for each invocation.
See [kit selection and copy maintenance](docs/pipeline.md#the-kit-a-project-runs) for cache
location, linked Claude agents and recovery.

## Installing into a target repo

```bash
# git clone https://github.com/j0ruge/sdd_agents.git
export PATH="$HOME/repos/sdd_agents/bin:$PATH"     # or ln -s .../bin/sdd ~/.local/bin/sdd
                                                   #   (and .../bin/sdd-worker beside it, for the worker)

cd ~/repos/my-project
sdd install            # creates .sdd/config.sh and copies .claude/agents/sdd-*.md
$EDITOR .sdd/config.sh # review TEST_CMD and READ_EXTRA, then set E2E_CMD, APP_URL, OUTPUT_LANG...
sdd preflight          # checks CLI tools, GNU userland, Git capabilities, agent-browser and a clean tree
```

Adopting **only** the planning half — the three artifacts, executed by an interactive session
instead of `sdd run` — is a supported tier with a lighter setup (no budgets, no `TEST_CMD` the
gates depend on, no preflight). See [`docs/plan-only.md`](docs/plan-only.md). With `sdd-link-agents`,
both the agents and slash commands are linked to this kit, so updates reach every target at once.
`sdd install --force` never writes through those links (a broken one included): it reports them and
leaves them alone.

For Node projects, the first install builds `TEST_CMD` from declared gate scripts. If it leaves
`TEST_CMD="TODO"`, follow the installer warning and set a working command before preflight.
[Verification commands](config/schema.md#verification-commands-the-runners-sensors)

Reinstalling preserves `.sdd/config.sh`, including with `--force`. A regular reinstall shows
agent diffs for review.
`sdd preflight` compares the installed copies with the kit source **byte for byte** and fails on a
stale one: the harness loads `.claude/agents/`, so a corrected source proves nothing on its own.

⚠️ `sdd preflight` fires **two real headless sessions** (each capped at US$ 1): one proves the phase
sessions can actually execute a command, the other, with no settings at all and nothing but the
read rule for the kit's templates on its allowlist, that they can read the kit's templates
([ADR 0019](docs/adr/0019-the-session-reads-what-the-boot-names.md)) — that is what makes it
valuable, and what makes it cost money. Do not run it in a loop.

On first install, the kit reports which external skill directories it authorized in `READ_EXTRA`
for the enabled Claude phases. Review those entries and address any warnings before running a
mission. [External skill reads](config/schema.md#what-the-phases-read-beyond-the-repo)

The kit is English. The **artifacts** of a mission — handoffs, checkpoint, commit messages, PR
body — are written in whatever the target repo declares in `OUTPUT_LANG`; leave it empty and the
runner says nothing about language, and each session follows whatever the existing artifacts use.

For a phase that uses a local MCP server, declare its name in the installed
hat and provide the operator catalog through `SDD_MCP_CONFIG`.
[Operator MCP authorization](config/schema.md#operator-mcp-authorization)

## Usage

```bash
sdd approve <mission>        # show the plan and, on an explicit y, switch to the declared branch, write the approval and commit the mission directory
sdd run <mission>            # run from the first unsatisfied gate through to the PR
sdd status <mission>         # where it stands, what is missing, why it stalled — and, when this machine ran
                             #   a session of it, each green phase its ledger holds no session of, with the
                             #   `sdd note-manual` that records it
sdd why <mission> [PHASE]    # why that phase's gate did not pass — start any diagnosis here
sdd phase <mission>          # print only the current phase (or DONE) — for scripts
sdd review-base <mission>    # base=<sha> when the next REVIEW round can review only the delta since the
                             #   reviewed_head: of the latest round, or full and why — no gate, no suite (ADR 0023)
sdd retry <mission>          # retry the current phase with a fresh session
sdd close <mission>          # post-merge: return to the base, fast-forward if possible, and list TODO cleanup
                             #   with JIRA enabled, closing a still-open issue uses a paid session
                             #   that records its cost in the ledger (`event:"close"`)
sdd note-manual <mission> <PHASE>  # record a phase done BY HAND: an intervention note in the checkpoint
                             #   and a `manual` row in the ledger, which grades nothing (PLAN is refused)
sdd health                   # KIT sensor (≠ preflight, which is about the target's environment)
sdd health --full            # ...and the mutation catalogue even over content already measured green
sdd autonomy                 # what the sessions did per kit version (advanced · churned · idle, waste), for THIS repo,
                             #   from the global ledger (~/.sdd/autonomy-log.jsonl)
sdd autonomy --all-repos     # ...for EVERY repo on this machine (the cross-project question; never the default)
sdd autonomy --by-mission    # ...per mission: the same outcomes, launch(es) (distinct run_id — the intervention
                             #   count), reopened phases, the checkpoint's intervention notes, the review loop
                             #   (REVIEW plus the EXEC sessions after it, in US$ and as a share), and the mission cost
sdd kaizen                   # judge the previous kit change and plan the next kit mission (kit repo only);
                             #   it reads EVERY repo (ADR 0005) — --all-repos is accepted and is a no-op here;
                             #   it refuses the checkout the `sdd` on the PATH runs from, and names the
                             #   `git worktree add` to run it from (ADR 0017); --dry-run there only warns
sdd kaizen --series          # the deterministic series (JSON) the judge cites, on its own, with the
                             #   composition of the slice it read: how many missions came from which repo,
                             #   and the guard that REFUSES a slice it cannot answer for (`guard.sufficient`
                             #   false with `why` naming the reason: too few missions, or two harness
                             #   versions in one slice) — see docs/pipeline.md

sdd run <mission> --dry-run         # project the whole pipeline without spending tokens
sdd run <mission> --phase EXEC      # force one specific phase
sdd run <mission> --max-phases 2    # stop after N phases
sdd run <mission> --budget-override # lift the mission ceiling for this invocation (also on retry)

sdd adr new --slug <s> --spec <path>  # reserve the id after the highest visible ADR and write both sides of the link
sdd adr check [--mission <m>]         # read the links back; rc 0 clean, 1 violation, 2 bad configuration

sdd-worker <verb> <dir> [args]        # the campaign worker's verbs (headless, delegate, level, allows, budget, next, pr-grill, pr-ready, review-ci, review-findings)
```

Prefer `sdd run` in the foreground. For `setsid -f nohup sdd run`, see `sdd help` and the [detached-run guide](docs/failure-modes.md#the-sdd-run-process-itself-disappeared).
For rc 3 on a relaunch, see [blocked handoffs](docs/failure-modes.md#a-handoff-that-declares-status-blocked).

`sdd approve <mission>` is the human gate with a command instead of a hand edit. It prints what you
are about to approve — the title, the PLAN-AUTO evidence, the increments, the open questions —
asks `[y/N]`, and only on an explicit yes switches to the declared branch, writes
`aprovacao: humano-<date>` and commits the mission directory (plus the file `adr:` names, when it
is a path). It never opens a session: approving is the one decision in the pipeline that has to come from
outside it. `N` or a bare Enter is an answer and exits 0; no answer at all — stdin closed, an empty
pipe, a harness with no terminal — exits **66** and writes nothing, so a caller can tell "the human
said no" from "nobody was asked". On a plan born of `sdd kaizen` it is the **only** way through the gate — `auto` is
refused there, because nobody was in the room
([why](docs/pipeline.md#plan--the-only-one-the-runner-does-not-execute)).
If Claude TICKET will cut the branch, approve from the configured base so TICKET can pick up the plan.
[Approval and branch selection](docs/pipeline.md#plan--the-only-one-the-runner-does-not-execute).

Use `sdd adr new` to allocate IDs and `--spec` to write both sides of the mission link. See
[ADR traceability](docs/pipeline.md#adr-traceability) for where the allocator looks and what its
reservation protects.

**Adoption is gradual, and it is your repo's decision.** `ADR_CHECK` ships as `off`: a repo that
just installed the kit has no `adr:` in any mission on disk, and a default that spoke would make
the kit's arrival look like a finding in somebody else's backlog. The path is

1. `off` → install, and read `sdd adr check` when you feel like it;
2. `warn` → the phases derive as usual, and a run that reaches the EXEC gate with the `adr:`
   unsatisfied leaves one `degraded` row of kind `adr-check` in the ledger, so you can **count**
   what is still undeclared instead of guessing. A run that stops earlier writes none, so an
   absent row means "this run did not get there", never "the migration is done" — the number that
   answers that question is the undecided count in `sdd adr check`;
3. fix or declare — `sdd adr new` for the decisions that exist, `adr: none` for the missions that
   take none;
4. `block` → the PLAN gate refuses an undecided `adr:`, and EXEC refuses one that drifted.

Set `SPEC_DIR` if the repo keeps a SpecKit-style tree, and the same two-way check reaches
`<SPEC_DIR>/*/spec.md`. The grammar, the two scopes and the CI/SpecKit recipes are in
[`docs/pipeline.md`](docs/pipeline.md#adr-traceability); the decision itself is
[ADR 0008](docs/adr/0008-adr-ids-are-allocated-and-links-are-checked.md).

`sdd-worker` lives beside `sdd` in the kit's `bin/`, and it is the program of the **campaign
worker** ([ADR 0022](docs/adr/0022-the-worker-is-a-session-orchestrator.md)): a session that
follows `commands/sdd-worker.md` and takes a queue of missions through plan, approval,
run, review and merge inside a delegation the owner signed with `sdd-worker delegate` — a file with
a level (`assisted` < `pr` < `plan` < `merge` < `full`), the lots it covers, an end and two
ceilings. The read verbs report the effective level, whether an act fits it, the spend, the next
act, and whether a pull request meets the merge bar. The review act uses `review-findings --resolve`
to post replies and mark verified bot threads resolved on GitHub. Once the bot reviews are complete
and all findings are cleared, `review-ci` publishes the suite result as `local/ci` on the tested
PR head. `pr-ready` requires success from the worker's GitHub account on that same PR head. An absent, unsigned, expired
or illegible delegation answers `assisted`, and then the worker does nothing alone. With the
`bin/` directory on the `PATH`, `sdd-worker` is there too; with only `sdd` symlinked, link
`sdd-worker` as well, or call it by the path `commands/sdd-worker.md` resolves:
`"$(dirname "$(readlink -f "$(command -v sdd)")")/sdd-worker"`. After `sdd install`,
`sdd-link-agents` links `/sdd-plan` and `/sdd-worker` into the target's `.claude/commands/`.
If you keep the agent copies from `sdd install`, link the slash commands by hand. For example,
after creating `~/.claude/commands/`, run
`ln -s ~/repos/sdd_agents/commands/sdd-worker.md ~/.claude/commands/`. The contracts, the rules and
the declared limits are in the [campaign worker guide](docs/worker.md#the-worker).

For a Codex campaign, set `harness: codex`. Link the worker skill and use `$sdd-worker <campaign-dir>`
in a new Codex session, or open the worker command instructions directly.
On Linux, use `sdd-worker headless <campaign-dir>` to start or resume a signed Codex campaign
without keeping a terminal open. See the [headless procedure](commands/sdd-worker.md#headless-launch-and-recovery)
for the pager, ownership checks, and stop and recovery commands.

```bash
mkdir -p ~/.agents/skills
ln -s ~/repos/sdd_agents/skills/sdd-worker ~/.agents/skills/sdd-worker
```

Use the kit's `bin/sdd-plan-codex` to start and resume the grill and `PHASE_ENGINE=codex` for the
mission runner.
See [Codex campaigns](docs/worker.md#codex-campaigns) for prerequisites and delegation.

`sdd run` and `sdd retry` put you on the branch the plan declares (`branch:` in `00-missao.md`)
before the first gate — checking it out, or cutting it from where you stand. A `<…>` placeholder or
an empty value means "stay here". What happens when git refuses, and why the field is not
decorative, is in [`docs/pipeline.md`](docs/pipeline.md#the-missions-branch).

`sdd health` answers *"does the kit still measure what it claims to?"* — it runs the suite,
requires a **100% mutation score** (both numbers of the `score:` line compared, not just the gap
count — a catalogue with one live survivor used to print `ok`), refuses a catalogue too small to
have measured anything, refuses a `TEST_CMD` carrying `--list` (a command that exits 0 having run
nothing would pass every gate instantly), demands one mutation per gate, and reports drift between
`load_config()` and `config/schema.md`, a command missing from `--help`, a variable with a default
that is never read, and a fixture that diverged from the skill it imitates. It also freezes **how
many open findings `TODO.md` carries**, as `todo-findings <N>`, so the backlog cannot grow in
silence: growing stays allowed, growing undeclared does not. Known debt lives frozen in
`tests/health-baseline.txt` — almost every line owned by the `TODO.md` entry that will pay it off,
and one, the count itself, owned by the file: a new finding fails, and so does a baseline line
that stopped being a finding. It spends no paid session and does not need `.sdd/config.sh`. `sdd health --release` is the scoreboard of ADR 0007 — six lines that say whether the kit is apt for another repo of the organisation, read from artifacts and never from the suite — and `sdd census <mission>` reads a mission's logs back: tools by name, MCP seen, denials, bytes re-read per phase.

**In the kit repo it is also a gate, not only a report.** Since the catalogue became opt-in it had
no automatic owner, and the base branch once carried a live survivor for days because nobody typed
the command. So a green catalogue now **stamps** the tracked content of
`bin/ tests/ templates/ config/ agents/` (minus the backlog ratchet): its key joins a set of keys
measured green, one file per key under `<git-common-dir>/sdd-mutation/stamps/`, which the main
checkout and every linked worktree of the clone share, so `git worktree remove` takes nothing with
it. The `PR` gate refuses while this content's key is not in the set:
`no green mutation catalogue for this content — run 'sdd health'`. The gate never runs the
catalogue itself — asking a gate to hold the tree for twenty minutes is what made a phase
unsatisfiable once. The requirement exists only where `tests/check-mutation.sh` does, so a target
repo sees none of it. Run it **after the last code commit**: editing docs or registering a finding
(`TODO.md` + `tests/health-baseline.txt`) does not invalidate the stamp, editing tracked files under
`bin/ tests/ templates/ config/ agents/` does ([ADR 0014](docs/adr/0014-a-identidade-do-kit-e-o-que-ele-executa.md)).
Over content whose key is already in the set, `sdd health` **skips the catalogue**: it runs the fast
suite, the ratchet and every static check, and its `catalogue skipped` line names
`./bin/sdd health --full`, which measures the catalogue again (`--with-mutation` stays a synonym of
the default, and `--full` beside `--release` is refused). A new key runs every mutant by default.
The pilot opts in with `SDD_MUTATION_REUSE=1 ./bin/sdd health`. It can reuse a kill when its original
witness and all verified inputs match. Fresh controls and the full catalogue census still apply.
The initial witness covers the runner's entry point on Linux. The Git common directory holds the
records under `sdd-mutation/witnesses/`. See
[ADR 0030](docs/adr/0030-reuse-proven-mutation-verdicts.md).
Only the catalogue's own verdict — a census
that disagrees, a gap, a survivor, a TIMED-OUT mutant — takes a key away; a red fast suite fails the
health and leaves the key alone. Design and discarded alternatives in
[ADR 0004](docs/adr/0004-mutation-catalogue-owner-stamp-not-ci.md) and, for the place and the skip,
[ADR 0021](docs/adr/0021-the-stamp-lives-in-the-common-dir.md); the way out of a refusal in
[`docs/failure-modes.md`](docs/failure-modes.md).

Every one of those checks **says its verdict out loud and the run carries on** — including the one
case the command exists for, a red suite. It did not always: a bare `out="$(cmd)"` under
`set -euo pipefail` killed the process at the assignment, so `sdd health` answered a red suite with
one line of header and rc 1, and the four checks after it never ran. What keeps the class from
coming back is the `guard:` rule of `tests/check-health.sh`, which enumerates the whole region
instead of probing site by site — the reasoning is in that file's header.

`--dry-run` answers *"what happens if I run this?"*: it prints **every** phase the mission would
go through from today's state — in order, each with its agent, model and boot prompt — without
opening a single session. It projects the **current** state, it does not simulate the future; the
details, and what it does (and does not) touch on disk, are in
[`docs/pipeline.md`](docs/pipeline.md#dry-run--the-projection).

A mission is born in planning (`sdd-planner`, interactive, with you present) and is identified by
the directory `docs/handoffs/<YYYYMMDD>-<slug>/`.

## Documentation

| Where | What is in it |
|---|---|
| [`docs/pipeline.md`](docs/pipeline.md) | state machine, gates per phase, what each agent reads and writes |
| [Campaign worker guide](docs/worker.md#the-worker) | delegation, Codex campaigns, worker verbs and pull request readiness |
| [Gate suite reuse](docs/pipeline.md#when-gates-reuse-a-green-suite) | reuse within one kit run and the published-head check |
| [REVIEW evidence](docs/pipeline.md#review--grade-a-where-a-sensor-exists-b-tolerated-on-prose) | selective and full Check replay, plus the green suite note |
| [`docs/failure-modes.md`](docs/failure-modes.md) | what breaks, how the kit reacts, how to get unstuck |
| [`docs/plan-only.md`](docs/plan-only.md) | adopting the planning half alone, and setting up a new project for it |
| [`docs/finding-prs.md`](docs/finding-prs.md) | merging a queue of PRs that only register `TODO.md` findings, and the post-merge chore |
| [`docs/adr/`](docs/adr/) | the architectural decisions taken, and the alternatives discarded with them |
| [`config/schema.md`](config/schema.md) | every `.sdd/config.sh` key, with its default and why |
| [`CONTEXT.md`](CONTEXT.md) | glossary of the kit's own vocabulary, and the decisions resolved in interview |
| [`agents/`](agents/) | the 8 agents (open markdown — portable to other harnesses) |
| [`templates/`](templates/) | mission, plan, handoff, checkpoint, review, PR body, campaign, delegation |
| [`commands/`](commands/) | the session commands: `/sdd-plan` (planning, with you present) and `/sdd-worker` (the campaign loop) |
| [`CLAUDE.md`](CLAUDE.md) | conventions for whoever (human or agent) works on **this** kit |
| [`KAIZEN_LOG.md`](KAIZEN_LOG.md) | history of improvements with a measured before/after |
| [`TODO.md`](TODO.md) | findings about the kit itself, recorded by any agent |

## The 8 agents

| Agent | Phase | Model | Delivers |
|---|---|---|---|
| `sdd-planner` | plan | Fable (interactive) | `00-missao.md`, `01-plano.md`, `checkpoint.md` |
| `sdd-executor` | TDD execution, 1 session per increment | Opus | commits + updated `checkpoint.md` |
| `sdd-qa` | closes the QA cycle (sub-step `QA:close`) | Opus | e2e specs, fix increments, `30-handoff-qa.md` |
| `sdd-reviewer` | code review until Grade A where a sensor exists (B tolerated on prose), read-only over the code | Opus | `40-review-r<N>.md` + `R<n>` increments |
| `sdd-docs` | living documentation | Opus | target docs synced + `45-docs.md` |
| `sdd-publisher` | PR (push + opens the PR) | Sonnet | open PR + `50-pr.md` |
| `sdd-ticket` | TICKET (opens the issue, in the active sprint) | Sonnet | `10-ticket.md`, the mission branch |
| `sdd-kaizen` | KAIZEN — the kit judging its own last change (`sdd kaizen`, kit repo only) | Opus | `05-verdict.md` + the next mission's plan |

The `docs/qa/` tree is **not** delivered by `sdd-qa`: it is written by the `qa-report` and
`qa-execution` skills, in the `QA:plan` and `QA:exec` sub-steps — two sessions of their own, with
no kit agent.

## Requirements

authenticated `claude` CLI · authenticated `gh` · `bash` 4+ · `git` · `uuidgen` (util-linux) ·
`jq` · Python 3.9+ · Linux 5.3+ procfs and flock/subreaper/pidfd support · `agent-browser` (only for the QA phase of projects with a UI).

Worker operations that read the worktree inventory require Git with
`git worktree list --porcelain -z` support (Git 2.36+). If Git cannot list the worktrees,
the worker reports the failed command and its exit status without acting on a partial list.

Publishing requires `git merge-tree --write-tree` support (Git 2.38+).
`sdd preflight` checks for this capability before a run. The publisher still verifies
the projected TODO for the exact base and head before each push.

**Linux with the GNU userland.** The kit calls `md5sum`, `date -Iseconds` and `sort -V`,
and its own suite calls `sed -i` with no argument and `grep -P`. `sdd preflight` measures these
behaviours instead of trusting executable names. Installing GNU tools on macOS addresses those
userland differences, but does not provide the Linux subreaper required for coordinated commands.

## Credits

This kit stands on other people's work. Thank you to everyone below.

### Honorable mention: CompozyOS

[CompozyOS](https://github.com/compozy/compozy), created by [Pedro Nauck](https://github.com/pedronauck), is this
kit's source of inspiration.

- **What it has already improved here: the suite is not run twice for nothing.** CompozyOS keeps the proof of a green
  test run and skips what already passed
  ([`gate.sh`](https://github.com/compozy/compozy/blob/0807f002219452a1cb14dfe6de02f2f3ba2012fa/scripts/gate.sh#L218-L276)).
  Adapted here, the runner tells the next EXEC or QA session that `TEST_CMD` has just passed on that same commit
  ([#645](https://github.com/j0ruge/sdd_agents/pull/645)). In the mission that motivated it, 10 of the 11 QA sessions
  had repeated a suite of about 31 minutes with no new commit in between.
- **What is approved and not built yet:** closing a class of defect instead of one case per round, watching for a
  silent session instead of a long one, a closed format for the contracts a gate reads, and a kit version pinned per
  run.

On the roadmap, with CompozyOS as the reference: a worker that is always on and picks up new GitHub and Jira issues of
the projects it is asked to watch. Until that is designed, the kit stays a script without a daemon, and it adds no
database or screens. The
[study](docs/superpowers/specs/2026-12-24-a-direcao-do-compozyos.md) (in Portuguese) says what was read, what was
measured and what we chose not to copy.

### Skills and tools the kit uses

Each one is installed separately, under its own license.

| Project | Author | License | What it does here |
|---|---|---|---|
| [`qa-report` and `qa-execution`](https://github.com/pedronauck/skills) | Pedro Nauck | MIT | the `QA:plan` and `QA:exec` sessions: QA walks journeys like a person |
| [`grilling`, `domain-modeling` and `grill-with-docs`](https://github.com/mattpocock/skills) | Matt Pocock | MIT | the planner's interview, the vocabulary and the ADRs |
| [`superpowers`](https://github.com/obra/superpowers) | Jesse Vincent | MIT | the shape of the plan `/sdd-plan` renders for approval |
| [`ponytail`](https://github.com/DietrichGebert/ponytail) | DietrichGebert | MIT | keeps a plan made under `sdd-worker` as small as it can be |
| [`agent-browser`](https://github.com/vercel-labs/agent-browser) | Vercel Labs | Apache-2.0 | the browser of the QA phase |
| [markdown-it-py](https://github.com/executablebooks/markdown-it-py) | Chris Sewell (Executable Books Project) | MIT | the optional reference parser for generated DOCS checklists |
| [ShellCheck](https://github.com/koalaman/shellcheck) | Vidar Holen | GPL-3.0 | the lint step of the kit's own suite |

`sdd health` reminds you to compare installed versions after 30 days or when the latest review
cannot be dated. Record a completed review in a commit with the exact subject
`chore(deps): conferir versões de terceiros` and the results in its body. The reminder uses the
commit date from local kit history. Update components individually, retain the previous version
and run the suite and health checks before and after each update.

### Copied excerpts

Fixtures in `tests/` carry a few lines of the report and bug templates of `qa-execution` and `qa-report` (MIT,
Copyright (c) 2026 Pedro Nauck). A `PROVENANCE` comment beside each one names the source file, and `sdd health`
compares the two lines the QA gate reads with the installed skills.
