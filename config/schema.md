# Schema for `.sdd/config.sh`

The file is **pure bash** — the runner sources it. No logic: assignments only.
Created by `sdd install` from [`examples/sales_quote.conf`](examples/sales_quote.conf).

`sdd run` reads it again **at the top of every lap**, before the lap derives its phase: a value
fixed on disk mid-run (a `TEST_CMD` that was wrong) is the one the next lap's gate runs, a key
deleted from the file goes back to its default, and a key exported in the environment of the
`sdd run` keeps that value. A file that no longer loads stops the run before the lap opens a
session, with the message it would give at launch. An edit made during a session reaches the gate
of the **next** lap, not the gate right after that session; what the run derived before its first
lap (the mission branch, the mission directory) keeps the launch value. `sdd retry` reloads
and validates the configuration when switching to a mission branch changes that file. It
keeps the approved mission directory and refuses a change to `HANDOFF_DIR`. `sdd close`
and `sdd kaizen` read the file once. Because every key is put back before the re-read, a key the file declares
`readonly` stops the run with a sentence that names it — the file holds assignments only.

Rule: if a required key is empty, `sdd preflight` fails **before** spending a session. For two keys
it goes further than "not empty", because for those two an unusable value is only discovered by a
phase that has already been paid for:

- **`DEFAULT_BRANCH` is looked up in the repository.** On `origin` ⇒ ok; only local ⇒ a warning, since
  `gh pr create --base` opens the PR against the *remote* branch; nowhere ⇒ a failure. Without this
  the error surfaces in the PR phase, the last one, with EXEC, QA, REVIEW and DOCS already spent.
- **`TEST_CMD` is EXECUTED**, not just read. The spelling check rejects comment-only commands,
  standalone placeholders such as `"true"`, and listing flags such as `--list`. For simple lists of
  placeholders it follows the conditional flow before accepting a suite. A failing suite also blocks
  `gate_EXEC` on every lap.
  A value the spelling check already refused is *not* executed.

## Project identity

| Key | Required | Default | What it is |
|---|---|---|---|
| `PROJECT_NAME` | yes | — | Short name of the target repo. Appears in the logs and in the PR body. |
| `DEFAULT_BRANCH` | yes | — | **Base branch for PRs**. ⚠️ Not always `main`: in `sales_quote` the flow is `develop → staging → main`, so it is `develop`. Check `git symbolic-ref refs/remotes/origin/HEAD` instead of assuming. `sdd install` derives it in this order, first answer wins: `origin/HEAD`, the remote's HEAD (`git ls-remote --symref origin HEAD`, 5 s deadline), an existing `origin/main` then `origin/master`, and only then the branch it ran on — which it calls a guess, in a warning. |
| `OUTPUT_LANG` | no | empty | Language of the mission **artifacts** — handoffs, checkpoint, commit messages, PR body — passed into the boot prompt of every phase. Empty ⇒ the runner says nothing about language and each session follows whatever the existing artifacts use. It does not affect the kit, which is English, nor the contract (config keys and status tokens are always English). It also picks the `TODO_FILE` seed of `sdd install`: `templates/todo.<OUTPUT_LANG>.md`, or the English `templates/todo.md` when the kit has no variant. After changing the language, rerun `sdd install` to replace a byte-for-byte match of another current language seed. An edited backlog is preserved. |

## Verification commands (the runner's sensors)

They all run with cwd at the root of the target repo and **stdin at `/dev/null`**, whatever stdin
the runner itself holds. The runner only looks at the **exit code**. The closed stdin is deliberate:
a test runner that reads a terminal as "interactive" — vitest 3 turns watch mode on when stdin is a
TTY, and a bare `"test": "vitest"` is common — would otherwise hang the gate for good, with no rc,
from any `sdd run` typed at a terminal. Each command also gets `SDD_CHECK_TAG` in its environment,
a tag of that one run: `sdd preflight` reads it in `/proc` to name, by pid and executable, a process
`TEST_CMD` left running after it exited (a build server holds the checkout until it ends).

| Key | Required | Default | What it is |
|---|---|---|---|
| `TEST_CMD` | yes | — | Unit/integration suite. It is the EXEC gate and part of the REVIEW gate. It must be fast enough to run on every increment. |
| `CODEX_TEST_LOOPBACK` | no | `off` | Set to `on` in `.sdd/config.sh` for suites that start or probe local services. The Codex sandbox for `TEST_CMD` uses the `127.0.0.1` host profile in preflight and in the gates. Accepted values are `off` and `on`. |
| `E2E_CMD` | no | empty | End-to-end suite. Empty ⇒ the QA gate ignores e2e (a project with no UI). |
| `E2E_DIR` | no | `e2e` | Where `sdd-qa` commits new specs. Reaches the boot prompt of every phase, beside `E2E_CMD` and only when that key is set: a repo with no interface writes no specs. A path key: the grammar is under `HANDOFF_DIR` below. |

The runner has exactly these three. A separate lint or build command belongs **inside** `TEST_CMD`:
a key the runner never reads is a promise the user cannot collect on, and this schema carried five
such keys — for a lint, a build and bringing the environment up — until they were removed. Adding
one back means wiring the read in `bin/sdd` in the **same** commit.

For a Node repo, `sdd install` chains the usable `package.json` scripts in this order: `lint`,
`typecheck`, `build`, `test`. It chooses the first package manager with a matching lockfile:
Bun (`bun.lock` or `bun.lockb`), pnpm (`pnpm-lock.yaml`), Yarn (`yarn.lock`), then npm as the
fallback. Bun always uses `bun run <script>`, including for `test`. With `bun.lock` and only
`lint` and `build` declared, for example, the result is `bun run lint && bun run build`.
Install uses jq to discover scripts and Python 3 to validate the original JSON. A manifest that
jq accepts with invalid JSON syntax, such as a number with a leading zero, still fails validation.
When jq is unavailable, the manifest is invalid, or there is no usable gate script, install
explains the cause and leaves `TEST_CMD="TODO"` for the project to configure. Preflight refuses
that pending value. For a manually configured command, preflight diagnoses an unreadable manifest
or checks the readable manifest for omitted auxiliary scripts (`lint`, `typecheck`, `build`).

**Opt-in: the `TODO.md` lint inside `TEST_CMD`.** The findings file has a shape
(`templates/todo.md`) and the kit's sensor measures it, but nothing runs that sensor in a target's
suite, so an item with no anchor or no date goes unnoticed for missions. `config/starter.conf`
suggests appending
`bash "$SDD_HOME/tests/check-todo.sh" --check "$TODO_FILE" --allow-empty --baseline "origin/$DEFAULT_BRANCH"`
to the suite, inside **single** quotes, so the runner expands the three variables when it runs the
command (`$SDD_HOME` is the runner's own variable, visible to the command it evaluates). `--baseline`
fails only on what the base branch did not already have: on 2026-10-05, under the designated-symbol
rule, `sales_quote` and `lighthouse_project` carried 209 and 127 inherited violations and both
answered `0 new`. `--allow-empty` keeps a freshly installed repo, whose `TODO.md` has no finding
yet, from failing on the empty file. `sdd preflight` measures the shape by itself, opt-in or not:
it runs the same sensor on `TODO_FILE` (without `--baseline`) and answers ok when clean, a warning
with the count and the first violations when not — never a failure — and names this line when
`TEST_CMD` does not carry `check-todo.sh`; a missing file or sensor is said as "not measured". The
preflight only warns; the opt-in is what **stops** the line. Declared limits:

- the line works where the runner runs `TEST_CMD` — `gate_EXEC`, `gate_QA`, `gate_REVIEW` and
  `sdd preflight`. Typed outside the runner, `$SDD_HOME` is empty and the line fails loudly (rc 127,
  no such file), never silently green;
- the DOCS and PR phases do not run `TEST_CMD`, so a finding written there is measured by the next
  gate that does, or by nobody if none follows;
- `origin/<base>` is read as last fetched: a stale ref can read as new a violation the base gained
  after the fetch — red, the closed direction — and a ref the repo does not have is refused (rc 88);
- under `--baseline` only, a bare `PR #N` (or `PRs #N`) of a new item passes when a commit subject
  of `HEAD` or the base cites `#N`, so a pull request of another repository is written
  `owner/repo#N`. A shallow clone has no history to read: the rule refuses nothing and says so in a
  `note` line. `issue #N` is not read, and a `#N` of another repository that matches a local PR passes.

## Running application (QA phase)

| Key | Required | Default | What it is |
|---|---|---|---|
| `APP_URL` | only with `E2E_CMD` | empty | URL `agent-browser` opens in the exploratory sessions — and the address the runner asks whether anything is listening on. |
| `APP_EXPECT` | no | empty | Literal text the page at `APP_URL` must carry (a `GET` with `curl`, `grep -F`) — e.g. the SPA's `<title>`, when another product may hold the same port. Empty = TCP connect only, as before. Declared and absent from a 2xx page, the probe reads `wrong`: `sdd preflight` fails with `E2E_CMD` (warns without it), and `gate_QA` over a red e2e escalates as `app-down`. A redirect or an error page without it (the right product may answer either; redirects are not followed), no `curl`, or a read that fails, is *unknown* and never refuses. |

The runner does not bring the environment up: it assumes the app is already running. Starting it
(`docker compose up -d` and friends) is a step for whoever runs `sdd`, or for `E2E_CMD` itself.

What the runner does do is **ask**. Two places open a TCP connect to this address, and neither one
ever starts anything:

- `sdd preflight` — a dead app is a **failure** when `E2E_CMD` is set (a gate is about to run that
  suite against an app that is not there) and a **warning** when it is not (nothing automatic runs
  against it, but the exploratory session will still need it up);
- `gate_QA`, but only **after** `E2E_CMD` has already come back non-zero. A red e2e over a refused
  address stops the line with `kind: app-down` and the address named, instead of buying another
  session for a machine no session can fix. The gate never probes ahead of the e2e, so a repo whose
  e2e brings its own server up — or whose app only answers while the suite runs — is never blocked
  for a state that did not matter.

Anything the probe cannot decide reads as *unknown* and changes nothing: an empty value, a URL that
is not `http://`/`https://` with a host, a bash without `/dev/tcp`, no `timeout(1)` on PATH, a
connect that times out instead of answering. Only a connection actively **refused** counts as down.

## Artifact paths

| Key | Required | Default | What it is |
|---|---|---|---|
| `HANDOFF_DIR` | no | `docs/handoffs` | Root of the durable state. Each mission becomes `<HANDOFF_DIR>/<YYYYMMDD>-<slug>/`. **Committed.** |
| `QA_DOCS_PATH` | no | `docs/qa` | Where the `qa-report`/`qa-execution` skills write. The runner does not write here — the skills own it. |
| `TODO_FILE` | no | `TODO.md` | Destination for out-of-scope findings. Shape: `templates/todo.md` — two sections found by their markers (`<!-- sdd:open -->`, `<!-- sdd:decided -->`), measured by `tests/check-todo.sh --check <file> --allow-empty`. |

The four path keys — `HANDOFF_DIR`, `QA_DOCS_PATH`, `TODO_FILE` and `E2E_DIR` — become the hats'
`writes:` globs, which the runner matches as shell globs, so `load_config` normalises and validates
them before any phase runs: a leading `./` and a trailing `/` are dropped, and what is left must be
a literal path inside the repo — relative, no `.` or `..` component, and only letters, digits, `.`,
`_` and `-` in each name. Anything else (`*`, `../handoffs`, `/srv/e2e`, `R&D/TODO.md`) refuses
the run, naming the key. Raw, `./TODO.md` matched no path git reports and stopped a healthy phase
as `hat-crossed`, and `TODO_FILE='*'` let every hat write anywhere.

## The hat's frontier, and this project's exception

| Key | Required | Default | What it is |
|---|---|---|---|
| `HAT_WRITES_EXTRA` | no | empty | Paths **this project** obliges a hat to touch beyond the `writes:` of its `agents/<hat>.md`. Grammar: `hat: path[, path]; hat: path` — `;` between hats, `:` between a hat and its list, `,` between paths. The hat must be one the kit ships (`agents/<hat>.md` exists) or `load_config` refuses the whole run by name, and it must be followed by at least one path — `sdd-qa:` with nothing after it, or a list of nothing but commas and spaces, is refused rather than accepted as an exception that declares nothing. Each path must be **literal and repo-relative**: no `..`, no absolute path, and no metacharacter except a trailing `/**` on a directory that is named (a lone `**` is refused). The whole value is **one line**: hats are separated by `;` and a newline is refused, because the parser reads a single line and a two-line value would silently lose everything after the first. Empty ⇒ no exception, which is the default and the right answer for most repos. |

`writes:` is a constant of the **kit**: it says what a hat owns wherever the kit is installed. The
obligation that crosses it belongs to the **target** — the repo whose own rules say that adding an
e2e spec also revises the case floor in its CI workflow, or that a gotcha belongs in
`.claude/napkin.md`. Before this key existed there was nowhere to say that, and the two ways out
were both bad: let the run die, or widen the hat in the kit for **everyone**. Measured on the pilot
target 2026-09-17 — a QA session of 759 s / US$ 11,32 and a DOCS of 916 s / US$ 6,24 stopped in
`BLOCKED` doing exactly what their repo asked, and a third occurrence was repaired by putting
`PRODUCT.md` into the `writes:` of every project that installs the kit. That is the list which
grows one name per project, and this key is what replaces it.

By **path** and not by directory, because the three measured occurrences say so: `.claude/rules/**`
and `.claude/napkin.md` are different decisions and a project may want one without the other.

⚠️ Since `20260928-os-achados-da-janela` the `sdd-docs` hat does **not** declare `.claude/rules/**`:
headless `claude -p` refuses `Edit`/`Write` there, and in SQ-145/SQ-146 the session routed around
the refusal through Bash, which the guard accepted because the path was in `writes:`. The hat now
leaves a `⛔` row with proposed text and the human applies it in the PR (ADR 0013). Giving the path
back with `sdd-docs: .claude/rules/**` reopens exactly that route — the harness still refuses the
tools, so the only way to write there is the one this cut exists to stop. It is the project's
decision to make, and this is what it costs.

```sh
# the two exceptions the pilot target actually needs
HAT_WRITES_EXTRA="sdd-qa: .github/workflows/e2e-staging.yml; sdd-docs: .claude/napkin.md"
```

⚠️ This key **widens a permission**, and its value is dropped into `hat_path_allowed`'s
`case "$f" in $g)` — a shell **glob**. So every looseness in the guard fails **open**, which is why
the value is literal-only: `ADR_DIR=*` once built the pattern `*/**` and handed a hat most of the
repo, with `hat_guard_check` reading the same widened matcher so it never noticed (CWE-863, PR #45).
The refusal happens in `load_config`, before a session is spent — never at the point of use, which
is a command substitution where a `die` would exit the subshell and hand the guard an **empty**
glob list, and an empty list is the spelling of *"this hat writes anywhere"*.

⚠️ The value is **one line**. The parser splits on `;` with a single `read`, which consumes one
line, so a value spelled across two lines — legal shell, and the natural way to write a long list in
a config file — used to take its first line and drop the rest with rc 0 and no warning. Both callers
share that one parser, so nothing contradicted anything: the run was simply accepted with a hat's
exception missing, and the operator read the still-blocked phase as the key not working. A newline
is refused in `load_config` now, by the same door as an unknown hat and for the same reason.

⚠️ Declared limit. A hat whose own `writes:` is empty already writes **anywhere** (`sdd-executor`),
and an entry for such a hat is accepted and **ignored** rather than narrowing it — `sdd preflight`
says so. Narrowing would turn the widest hat in the pipeline into the narrowest; refusing would
make the key a trap for an operator declaring an exception that was never needed.

## What the phases read beyond the repo

When it first creates the config, `sdd install` seeds `READ_EXTRA` with the valid entries the
shared preflight lookup resolves for the enabled Claude phases (ADR 0041). It prints the
authorizations and reports skills it could not find or cover. Entries under
`$HOME` keep it literal and the others are written as absolute paths.
The installer uses the plugin directory above its versions when that path resolves to itself.
When that directory redirects, the installer grants the installed skill directory only if the
link lands outside the ancestors of the cache entry and the skill path has no additional redirect.
Otherwise it warns and leaves that authorization unset. Without either `HOME` or an explicit
`SDD_SKILLS_ROOT`, the installer warns and creates the config with an empty `READ_EXTRA`.
The project can edit those entries. Subsequent installs preserve the existing configuration
byte for byte, including with `--force`.
Configurations already created survive a revert of the installer.

| Key | Required | Default | What it is |
|---|---|---|---|
| `READ_EXTRA` | no | empty | Directories **this project's** phases read outside the repo — the references of a skill they depend on (`ticket`, `codereview`, `qa-*`). Absolute directories separated by spaces, on **one line**, written `$HOME/…` so the tracked `.sdd/config.sh` names no user (the file is sourced, and the value is validated expanded). Each entry becomes the read-only rule the kit's templates already get, `Read(/<dir>/**)`, which `kit_read_rules` hands to the phases and to `sdd close` — never to the template probe of `sdd preflight`, which carries the templates' rule alone, since an entry that covers the kit (`$HOME`, with the kit below it) would read the template in its place; writing there stays denied. An entry that is a symlink also gets the rule of its `readlink -f` target, because the harness checks the path asked for and the resolved one. `load_config` refuses the run, naming the entry, when an entry is not a literal absolute directory — relative (a `~` inside quotes is not expanded, so it is relative), a trailing `/`, an empty, `.` or `..` component, or any character but letters, digits, `.`, `_` and `-` in a name — and when the value holds a newline. A directory that does not exist is **not** refused: a plugin missing on another machine must not stop the line, and `sdd preflight` warns about it instead — as it warns about every skill it finds that no entry covers (the directory found and its `readlink -f` target), naming the entry to add: for a plugin, the parent without the version, written `$HOME/…`. `sdd run` and `sdd retry` say the same sentences at launch, before any gate or session, and there a skill found that no entry covers, and a broken install, **stop** the line (`die`; under `--dry-run` a warning); a skill not found, and a target the grammar refuses, stay warnings (`docs/failure-modes.md`, "`sdd run` stops at launch"). Each skill is looked up by the form its phase invokes it by: plain (`ticket`, `qa-*`) in the skills directories first, and `codereview:codereview`, the REVIEW's, never in a plain directory. A plugin skill is the copy whose `installPath` the harness's registry (`~/.claude/plugins/installed_plugins.json`, `user` scope) records under the plugin's own key (`<plugin>@<marketplace>`; another plugin that ships a skill of the same name does not count — the reader is `plugin_install_paths`, shared with `sdd health`), else a copy from the cache: for `codereview:codereview` only when the registry records no install of the plugin, and only from the plugin's own tree (`…/plugins/cache/<marketplace>/codereview/<version>/skills/codereview`; another plugin's `skills/codereview` never counts), for a skill invoked plain the first directory of its name, also when no recorded install holds it; for `codereview:codereview`, a registry that records the plugin with no install holding the skill is a broken install, warned with the registry and the `installPath` (reinstall the plugin), and never replaced by a copy from the cache; a warning about a directory under the plugin cache names that file, because the cache may hold more than one copy. The one exception hands no entry: when the directory found is covered and only its symlink target is not, because the grammar refuses the target's name, no entry can reach that target, and the warning names it and says to move or rename it. Empty ⇒ the phases read the repo and the kit's templates, nothing else. The kit's own templates path is held to the same grammar: a kit that lives under a path with a space or a glob character gets **no** templates rule (a glob would widen it), and `sdd preflight` fails naming that path, with the remedy — move the kit to a literal path. |

```sh
# the skills a JIRA + e2e target's phases depend on; for a plugin, the parent WITHOUT the version
READ_EXTRA="$HOME/.claude/skills/ticket $HOME/.claude/skills/qa-report $HOME/.claude/skills/qa-execution $HOME/.claude/plugins/cache/<marketplace>/codereview"
```

The skill's references live under `~/.claude/`, outside the target repo, and under
`--permission-mode acceptEdits --allowedTools Bash` the harness denies a `Read` there. Measured in
the window of `bad6168`: the REVIEW of one target had 30 `Read`s of the `codereview` skill's
references denied, and a TICKET stopped `blocked` until the operator widened the settings by hand. The runner
grants nothing beyond the kit's templates and what `READ_EXTRA` declares. The first install seeds
that key with what it finds on this machine (ADR 0041), and the project owns it from then on.

Declare the **skill's own directory**, and for a plugin the **parent without the version**
(`…/plugins/cache/<marketplace>/<plugin>`): the cache path carries the version, and it changed from
`2.15.3` to `2.17.0` in two days. Never declare a parent **above** a symlink: the runner resolves
the entry it is given, not what lies below it, so a symlinked skill under a declared parent is still
denied — and the denial is a `DENIED` line in the mission's journal. A symlink target whose own name
is not literal gets no rule either (the machine chose that name, not this file).

⚠️ This key **widens a permission** — for reading only, but the value goes into a rule the harness
reads as a gitignore-style pattern, where `*`, `?`, the brackets and `\` are globs and a `(` or `)`
closes the rule. So the value is literal-only and admitted positively, like `HAT_WRITES_EXTRA` above.
`--add-dir`, or the settings' `additionalDirectories`, would read too — and they let the session
**write** there under `acceptEdits`, which is why the kit does not use them.
The grammar holds the name, not the reach: an entry equal to `$HOME`, or a symlink pointing there,
passes it and lets every phase read the whole home — for reading only, and the phases already have
`Bash`, so it is hygiene, not a boundary (ADR 0019).

## ADR traceability

| Key | Required | Default | What it is |
|---|---|---|---|
| `ADR_CHECK` | no | `off` | How hard the PLAN and EXEC gates ask for the mission's `adr:` line. `off` ⇒ nothing. `warn` ⇒ the phase derives as usual and the run leaves one `degraded` row of kind `adr-check` in the autonomy ledger — at most one per run, written on the way past the EXEC gate and before any session, so a repo migrating from `off` to `block` can COUNT what is still undeclared instead of guessing. `block` ⇒ `gate_PLAN` refuses a mission whose `adr:` is empty, `TBD` or still the template placeholder. Anything else is refused with rc 2 — the value is admitted positively, so a fourth mode has to be taught rather than arrive by omission. |
| `ADR_DIR` | no | `docs/adr` | Where the numbered ADRs live, relative to the repo root. `sdd adr new` reserves the ID after the highest one visible across [branches and worktrees](../docs/pipeline.md#adr-traceability). `sdd adr check` reads the ADRs back. Must be a **repo-relative** directory — not empty, not absolute, and no `..` component — because the value is substituted into the `sdd-planner` and `sdd-docs` hats' `writes:` globs: empty or `/` expands to `/**`, and `../x` puts a hat's write scope, and the allocator, outside the repository. Trailing slashes are fine. |
| `SPEC_DIR` | no | empty | Root of a SpecKit-style tree — `<SPEC_DIR>/<NNN-slug>/spec.md` with `plan.md` beside it. Empty ⇒ the repo has no spec tree and `sdd adr check` scans none. A spec that declares an `ADR` line gets the same two-way check a mission gets; one that declares none is counted, not failed. |

Why the default is `off` and not `warn`: every repo that already installed the kit has no `adr:`
key in any mission on disk, so a default that spoke would make the kit's own arrival look like a
finding in someone else's backlog. The adoption path is the target's decision and it is gradual —
install, run `warn` until `sdd adr check` is quiet, then `block`.

⚠️ A bare `ADR NNNN` written with no file behind it is read **differently** in the two trees, and
the asymmetry was measured rather than argued. Inside `SPEC_DIR` a number is a **claim** — that
tree carries `**ADR**:` lines — so it fails. In a handoff it is **narrative**: the `01-plano.md` of
the mission that built this check cites `ADR 0042` (the name of a probe) and `ADR 0030` (another
repo's ADR, the one the mission is about), and neither has a file here, nor should. Those are
counted. Failing on them would have made `sdd adr check` red on the kit on the day it was written,
and the only repair would have been to reword an approved artifact until the detector went quiet.

⚠️ Declared limit. The scan reaches `ADR_DIR` and, when `SPEC_DIR` is set, `<SPEC_DIR>/*/spec.md`.
A repo that also keeps a **local** ADR namespace beside a spec — `specs/023/adr/001-…` in the pilot
target — is not seen by either scope, and `sdd adr check` says nothing about it. Unifying the two
namespaces or declaring the local one out of scope is that repo's decision; the kit does not guess.

## Phase harness

| Key | Default | What it is |
|---|---|---|
| `PHASE_ENGINE` | `claude` | `claude` or `codex`. The starter accepts an environment override such as `PHASE_ENGINE=codex sdd run <mission>`. A Codex run keeps the configuration it loaded at launch. If `.sdd/config.sh` changes, the next lap or inline retry stops and asks for a fresh invocation. |
| `CODEX_PHASE_MODEL` | `gpt-6.2-sol` | Codex EXEC model id. It must match the campaign's `exec_model`. A Codex phase without its own key below, such as PR, also uses it. No Claude model or effort key is reused. |
| `CODEX_MAX_TURN_SECONDS` | `3600` | Wall-clock ceiling for Codex turns launched by the phase runner. Set an integer from 1 to 14400 in `.sdd/config.sh`. An inherited variable of the same name is ignored. `SDD_CODEX_MAX_TURN_SECONDS` can lower the active ceiling. |
| `CODEX_MODEL_QA`, `CODEX_MODEL_REVIEW`, `CODEX_MODEL_DOCS`, `CODEX_MODEL_TICKET` | `gpt-6.2-sol` | Codex model id of that phase (ADR 0034). The signed delegation binds only the EXEC model, so these are not part of the signed terms. The worker's own Codex review rounds use `CODEX_MODEL_REVIEW`. |
| `CODEX_EFFORT_EXEC`, `CODEX_EFFORT_QA`, `CODEX_EFFORT_REVIEW`, `CODEX_EFFORT_DOCS`, `CODEX_EFFORT_TICKET` | `medium`; `xhigh` for QA and REVIEW | Codex reasoning effort of that phase, passed to `sdd-codex --effort`. Under `PHASE_ENGINE=codex` the runner refuses any `CODEX_MODEL_*` or `CODEX_EFFORT_*` value that is not a literal Codex id before a session opens. |
| `CODEX_PLAN_MODEL` | `gpt-6.3-astra` | Codex planner model id for `sdd-plan-codex`. `start` reads it from the mission worktree's config, or from the environment when the config leaves it unset, and records it; every later turn of that mission resumes on the recorded model. A record from before this key resumes on `gpt-6.2-astra`, the model it started with. |
| `CODEX_PLAN_EFFORT` | `high` | Reasoning effort of the Codex planner, passed to `sdd-codex --effort`. Read and recorded with `CODEX_PLAN_MODEL`. `sdd preflight` shows both and fails on a value that is not a literal Codex id, under either `PHASE_ENGINE`. |

A paid Codex run or retry must be in the actual mission worktree of a `harness: codex` campaign
under effective worker delegation for the phase, with signed `allow_unknown_cost: true`. The
existing caps still constrain known USD; Codex does not enforce a per-phase USD ceiling or report USD
billing. Its ledger records the native session id and observed usage, with billed USD null.
`--budget-override` cannot bypass the worker check. Paid `sdd close` and the kit's `sdd kaizen`
are not Codex campaign phases. They do not fall back to Claude when Codex is selected.
Codex does not open a publishing session. At PR the runner stops with `PR needs worker publish`
and returns 2. The worker's separately authorized `pr` act publishes, then the unchanged PR gate
verifies the result. Dry-run shows the same handoff without opening a session.

`PHASE_ENGINE=codex sdd preflight` checks the Codex CLI flags, login, local command sandbox, and
applicable skill files without opening a model session. Skills are looked up as `<name>/SKILL.md`
in the target's `.agents/skills/`, then the user's `~/.agents/skills/`, then the `skills/` directory
of `CODEX_HOME` (default `~/.codex`). Claude-specific permission flags apply only to Claude. Codex
uses the adapter's sandbox and applies the MCP selection described below, with the existing
artifact gates and hat write checks.
QA with `APP_URL` configured gives the adapter only the HTTP(S) hostname for scoped proxy access.
Preflight does not verify that a browser in the Codex sandbox reaches that host. Codex `TEST_CMD` and
`E2E_CMD` run in the sandbox, with read-only Git metadata, a temporary home and a minimal environment. An E2E check can use the
same eligible app host. Suites that need IPv4 loopback can opt in with `CODEX_TEST_LOOPBACK=on`.
The option applies to runner checks of `TEST_CMD`. Agent sessions use their phase permissions.
In Codex EXEC, record any tests affected solely by local socket denial and continue. A socket
regression may first surface after the last increment, when the EXEC gate runs with loopback.
The adapter limits TICKET network access to Atlassian Cloud.

## Operator MCP authorization

Set `SDD_MCP_CONFIG` in the environment that launches `sdd`.
It points to an absolute JSON file outside the target checkout.
A hat requests server names in its `mcp:` field, separated by commas,
in the installed kit's `agents/<hat>.md`. Use letters, digits,
underscores and dashes for names. An empty declaration launches with
zero MCP servers and requires no catalog.

The catalog uses a `mcpServers` object. Each selected STDIO entry
has an absolute executable `command` and optional arrays `args` and
`env_vars`. The `args` array contains strings. The `env_vars` array
contains distinct exported variable names such as `SERVICE_API_KEY`,
using letters, digits and underscores and starting with a letter or
underscore. Put credential values in the launch environment. A missing
variable stops the launch and names the server. This inert fixture
needs no additional environment variables.

```json
{"mcpServers":{"fixture_ping":{"command":"/opt/fixtures/stdio-ping","args":[]}}}
```

For an installation using REA, name the operator's configured `rea`
entry in that installation's executor hat. Claude receives the
projection under `--strict-mcp-config`. Codex applies the same
selection with tool approval scoped to the selected servers and
`approval_policy = "never"` for the phase. Claude resolves listed
environment variables in the server configuration. The list supplies
additional variables alongside the harness environment, which can
include defaults such as `PATH`. The Codex adapter passes named Git
overrides to the selected server while keeping the provider and model
shell under their existing environment restrictions. Names removed by
the phase launcher, such as `CLAUDE_EFFORT`, are reserved. Use the
environment for credentials. The STDIO process runs with the
configured command arguments. A missing server,
malformed definition or unsupported transport stops a launch before the
session. The runner evaluates the selection again on retry and when a
Claude close opens a session.

## Models per phase

Opus by default in the judgement phases; Sonnet where Opus would be waste — an **explicit
exception, never a silent one** (kaizen K3). Values: any alias `claude --model` accepts.

| Key | Default | Why |
|---|---|---|
| `MODEL_EXEC` | `opus` | TDD and implementation decisions. |
| `MODEL_QA` | `opus` | Exploratory judgement is the expensive part of QA. |
| `MODEL_REVIEW` | `opus` | The `codereview` skill routes internally by severity. |
| `MODEL_DOCS` | `opus` | Writing documentation that does not lie takes a model. |
| `MODEL_PUBLISH` | `sonnet` | Assembling a PR body from finished handoffs is mechanical. |
| `MODEL_TICKET` | `sonnet` | Calling `acli` with fields already decided is mechanical. |
| `MODEL_KAIZEN` | `opus` | Used only by the kit's own kaizen loop (`sdd kaizen`, kit repo): judging the previous kit change and planning the next takes judgement. |

## Effort per phase

The same seven phases, the same shape. **Empty is the default and means the human's settings
decide**: the runner passes no `--effort`, exactly as before these keys existed. A value is handed
to that phase alone as `claude --effort <value>`. Accepted: `low`, `medium`, `high`, `xhigh`, `max`
or `auto` (the model's default); anything else stops `load_config` before a session is paid for —
including `ultracode`, which `--effort` takes but which is a workflow-orchestrating session
setting, not an effort level.

Whatever the keys say, a phase never inherits the effort of the shell that launched `sdd run`:
`CLAUDE_CODE_EFFORT_LEVEL` and `CLAUDE_EFFORT` are in the runner's `env -u` list, beside the other
parent-session variables. The value used is written to the journal (`effort=` in `pipeline.log`,
`settings` when the key was empty) and printed by `--dry-run`, because the session stream does not
carry it.

| Key | Default | Why |
|---|---|---|
| `EFFORT_EXEC` | *(empty)* | Settings decide unless the target pins it. |
| `EFFORT_QA` | *(empty)* | Settings decide unless the target pins it. |
| `EFFORT_REVIEW` | *(empty)* | Settings decide unless the target pins it. |
| `EFFORT_DOCS` | *(empty)* | Settings decide unless the target pins it. |
| `EFFORT_PUBLISH` | *(empty)* | Read by the PR phase, like `MODEL_PUBLISH`. |
| `EFFORT_TICKET` | *(empty)* | Read by the TICKET phase and by `sdd close`, the one session outside `run_phase`. |
| `EFFORT_KAIZEN` | *(empty)* | Kit repo only, like `MODEL_KAIZEN`. |

## Limits and policy

| Key | Default | What it is |
|---|---|---|
| `QA_MAX_ITER` | `3` | Rounds of the QA⇄EXEC loop before `BLOCKED`. Protects against an endless "the fix breaks another journey". Careful raising it: one round is **up to 3 sessions** (one per sub-step), so the phase session cap is `QA_MAX_ITER × 3` — 9 by default. ⚠️ That sentence promised sessions and the runner counted **laps of its loop** until `20260826`: the retry inside a lap opened a second session without raising the counter, so 9 was really 18. Measured on `20260825-frete-cif-fob` — 9 laps, 3 of them buying a retry, 12 sessions, US$ 11.27. The ceiling reads sessions now; the bound is `QA_MAX_ITER × 3 + 1`, because it is tested once per lap and a lap already admitted may still buy its retry. |
| `REVIEW_MAX_ITER` | `0` | Zero or unset leaves REVIEW without a round or session-count ceiling. The runner still checks the mission and session budgets, the REVIEW gate and stops for lack of progress. Renumbering a report with the same failing reason does not keep uncapped REVIEW running. A positive integer caps review rounds in total using the `40-review-r<N>.md` files. The session ceiling is checked before each lap, so the final admitted lap can spend one additional inline retry. Restarting `sdd run` preserves the round count. `--phase REVIEW` can request one round past the disk ceiling. Projects with an explicit positive setting keep it until they remove it or set it to zero. |
| `REVIEW_PROSE_CRITERIA` | `Documentation,Overall` | Comma-separated names of the `### Overall Grade` rows graded on the mission's own **prose**, which pass at `REVIEW_PROSE_MIN_GRADE` or better. **Every other row must read `A`** — the set is named positively on purpose, so a criterion the config does not know (a renamed one, a typo) stays strict instead of falling through to the floor. Names are matched exactly against the `Criterion` column. L1 of the 2026-09-03 audit: `20260902-o-rascunho-legado-fala-cru` spent four rounds and ~US$ 133 with zero functional findings, every round blocked on `Documentation = B`. |
| `REVIEW_PROSE_MIN_GRADE` | `B` | The floor for the rows in `REVIEW_PROSE_CRITERIA` — one letter of `A B C D F`, refused by name otherwise. A `—` ("not analysed") or an empty cell fails on every row, whatever the floor. A finding that is prose alone goes to `TODO_FILE`, never to an `R<n>`. |
| `EXEC_MAX_RETRY` | `1` | Retries per increment before `BLOCKED`. |
| `BUDGET_PER_PHASE_USD` | `15` | Goes into `--max-budget-usd` per session. A damage cap, not a budget. Applies to the phases with no key of their own: DOCS, PR, TICKET, KAIZEN. |
| `BUDGET_EXEC_USD` | `25` | Cap for an EXEC session — one increment in TDD, which reads, writes, runs the suite and commits. |
| `BUDGET_QA_USD` | `25` | Cap for a QA session. One QA **round** is up to three of them, so the round costs up to `3 ×` this. |
| `BUDGET_REVIEW_USD` | `40` | Cap for a REVIEW round. Still the most expensive phase — the `codereview` skill routes by severity — but since `20260901-o-revisor-so-acha` the session **no longer fixes inside itself**: it finds, grades honestly and writes `R<n>` increments the EXEC phase closes in a session of its own. The number stays `40` on purpose, and lowering it is not the obvious win it looks like: a cap that bites **mid-session** throws the money away with nothing on disk, because the round is only worth something once `40-review-r<N>.md` is committed. The distribution of a find-only session is what decides the next number, and it is now measurable — `turns` and `cost_usd` per REVIEW row, `review loop US$ X (N%)` per mission in `sdd autonomy --by-mission`. |
| `BUDGET_MISSION_USD` | `150` | The **mission** ceiling, where the four keys above cap a session. The runner sums the `cost_usd=` field of every session line in `.sdd/logs/<mission>/pipeline.log` (`?` counts as nothing) and compares the sum before rounding it for display. An unavailable journal keeps the historical zero subtotal. The subtotal may exclude costs of an interrupted session whose spending never reached the journal. A failed calculation stops admission. It reads that sum **before a phase opens**: at or above the ceiling the run stops with rc 3, a `BLOCKED` line in the journal and a `budget-exhausted` row whose `gate_why` names the mission ceiling — so the money that stops the line is money already spent, never a session cut mid-way. Numeric zero (`0`, `0.00`, or an equivalent representation) means no ceiling; every positive value, including a fraction below US$ 1, is enforced. Anything that is not a number is refused by name. `sdd run --budget-override` / `sdd retry --budget-override` go on for that one run, and the runner writes the `- intervention:` note itself the first time the override lifts something **and a session is then opened** (right above that session; a lap that stops after the lift writes none). `--dry-run` prints the sum and never stops there. L2 of the 2026-09-03 audit: `20260902-o-rascunho-legado-fala-cru` cost US$ 174.11 against a ceiling of US$ 150 that lived only in the plan's prose. Under the campaign worker the session passes the delegation's `budget_mission_usd:` to `sdd run` as `BUDGET_MISSION_USD` in the environment, and **this file wins over the environment**: the runner sources it over what it was launched with, so a line here that assigns the key is the ceiling that holds, and the starter assigns `150`. The file read is the one of the checkout the runner runs in — the mission's worktree, where the session launches it, not the campaign's checkout — and a worktree cut from a commit that still has the line keeps it after it is deleted in the campaign's checkout. `sdd-worker budget` reads this file in the campaign's checkout and in each linked worktree that holds a mission of the campaign, and in no other (a worktree with none runs no `sdd run` of the campaign, and sourcing its file would execute it), each from its own checkout, the way the runner does, and leaves rc 1 with `no mission cap — …`, naming the file and the value, when a line sets the key above the signed cap, to zero, empty or to something the runner refuses (it takes digits and at most one dot, so `1e2` is refused); a value at or below the signed cap is the stricter ceiling, and holds; a signed `budget_mission_usd: 0`, no ceiling for the runner either, or one below `0.01`, stops it before any `.sdd/config.sh` is read, naming the delegation. The cap `budget` prints is the signed one, as written. A repo under the worker deletes the line, and commits the deletion before the missions' worktrees are cut, or keeps it at or below the cap it signs ([the worker guide](../docs/worker.md#the-worker)). |
| `PUBLISH_ON_REVIEW_BLOCKED` | `off` | `draft` ⇒ a blown review can go to a **draft** PR with the current grade and the open items. Claude opens its publisher step, and Codex hands draft publication to the worker. The runner records that it lowered its own bar, **once per run**: a `DEGRADED` line in the mission's `pipeline.log` and one `event:"degraded"` / `kind:"review-to-draft"` row in the autonomy ledger. Claude redirects from REVIEW into draft publication at most once per run. The PR phase keeps its normal guards and retry. Codex returns rc 2 with a draft-only handoff. The separately authorized worker verifies publication at the PR gate. |
| `ON_ESCALATION_CMD` | *(empty)* | The pager. After attempting the durable ledger write, the runner executes this shell command — `bash -c`, stdin closed, output to stderr — on **every escalation that ends the run with rc 3**: `increment-blocked`, `dirty-tree`, `handoff-blocked`, `app-down`, `session-died`, `budget-exhausted`, `no-progress`, `no-work`, `retry-gate-red`, `hat-crossed`, `foreign-commit`, `kit-touched`. A hook can therefore read its corresponding row when persistence succeeded; the existing ledger warning remains authoritative when it did not. Its environment carries `SDD_REASON` (the ledger `kind`), `SDD_PHASE`, `SDD_MISSION`, `SDD_PROJECT` and `SDD_GATE_WHY` (the gate's sentence). Empty ⇒ the line stops in silence, as it did before L6 of the 2026-09-03 audit — which measured zero notification sites in the runner and a human learning the line had stopped by watching `tail -F`. The projection (`--dry-run`) never runs it. The entire hook family gets five seconds, then TERM, then KILL after one more second; a local subreaper adopts and cancels background children even after `setsid`, and checkout ownership remains held until they are reaped; failure or timeout warns without replacing the escalation's rc. If `timeout(1)` is unavailable, the runner warns and skips the hook instead of running it without a bound. `review-to-draft` is a `degraded` row, not an rc 3, and gets no pager. Example: `ON_ESCALATION_CMD='notify-send "sdd $SDD_MISSION" "$SDD_PHASE stopped: $SDD_REASON"'`. The campaign worker reads this key too, from the `.sdd/config.sh` of the campaign's checkout and of each linked worktree that holds a mission of the campaign — the campaign's first, since `sdd run` runs a mission in its worktree and pages from that checkout's file; a worktree with no mission of the campaign is never read: empty in any of them, or no config at all, and `sdd-worker level` lowers every signed delegation above `assisted` to `assisted — no pager`, naming that file, because a night with nobody watching needs a warning that arrives (a pager kept out of the commit is written in each mission's worktree too); the worker's own stops call it as well, with the same five fields ([`commands/sdd-worker.md`](../commands/sdd-worker.md#the-five-stops); the rest in [the worker guide](../docs/worker.md#the-worker)). |
| `RELEASE_FORBIDDEN_WORDS` | *(empty)* | Space-separated words that must not appear on the kit's surface (`bin agents docs/adr docs/pipeline.md docs/failure-modes.md README.md config templates tests`) — client and target identifiers. Read by `sdd health --release` line 5 (ADR 0007). Empty ⇒ line 5 checks only `LICENSE`. Set it in the **kit's** `.sdd/config.sh`; a target repo never needs it. |
| `PERMISSION_MODE` | `acceptEdits` | The ceiling. `bypassPermissions` is **never** the kit's default. |
| `ALLOWED_TOOLS` | `Bash` | Goes into `--allowedTools`, as a **single argument**. **Required in practice**: `acceptEdits` auto-approves file edits, but **not** `Bash` — without this key the phase session cannot run the suite nor commit, and the EXEC phase becomes unsatisfiable. Verified in the fixture mission `20260814-dry-run-completo`. The kit has only exercised the default; if you need more than one tool, check the format your `claude` accepts before trusting the gate. Since 2026-09-03 the runner also passes `--disallowedTools` (the hat's `disallowedTools:` line plus `HAT_DENY_BASE`) and `--strict-mcp-config`. The operator-owned catalog supplies the selected MCP definitions; a deny beats this allow, so `Bash` stays on while `Bash(git push:*)` is off for every hat but the publisher. The `writes:` globs accept `$HANDOFF_DIR`, `$MISSION`, `$TODO_FILE`, `$QA_DOCS_PATH` and `$E2E_DIR`, expanded from this file. Since ADR 0019 the runner appends, right after this value and as arguments of their own, the read-only rules of `kit_read_rules` — `Read(/$SDD_HOME/templates/**)`, then one per `READ_EXTRA` entry — so a phase may read the kit templates its boot prompt names and still may not write them; `--add-dir` is not used, because it grants writing too. The `sdd close` session, which does not go through `run_phase`, gets the same lines from the same function. The template probe of `sdd preflight` gets the templates' rule **alone** (`kit_template_rules`), never this value nor the `READ_EXTRA` rules — a broad `Read` here, or an entry that covers the kit, would read the template by itself and turn the probe green over an empty or broken rule —, runs with no settings, and fails when the harness still denies the read or the read comes back with an error. |

The worker's launch sets `SDD_DELEGATED_MISSION_CAP_USD` to the signed mission limit as well as
passing the `BUDGET_MISSION_USD` default. Standalone Claude runs keep their existing precedence.
Delegated Claude runs reject zero and values above the signed limit after a reload and before
retrying. Codex checks that the cap read by the worker matches the runner's loaded cap and stops
the current invocation if any config bytes change. The worker can relaunch for a verified reduction
that edits or adds a single literal cap assignment, once permission, budget and preflight
are rechecked. See the [worker's run procedure](../commands/sdd-worker.md#run).

⚠️ Trade-off, declared: raising `BUDGET_PER_PHASE_USD` does **not** raise EXEC, QA or REVIEW —
they read their own key. One number for every phase was either too low for REVIEW, where the
session dies mid-round and the money is spent with nothing on disk, or too high for PR, where it
stopped capping anything. Four keys instead of one is the price of the cap meaning something in
both places. ⚠️ The paragraph sits **below** the table and not between two of its rows: a
paragraph inside a GFM table ends it, and the rows after it stop being rows at all — three keys
rendered as one run-on sentence until this was caught in review.

## JIRA

| Key | Default | What it is |
|---|---|---|
| `JIRA_ENABLED` | `false` | `true` ⇒ the TICKET phase runs (`/ticket open`) and `sdd close` closes the issue post-merge. Requires `.jira-project` in the target repo (read by the `ticket` skill). |

When `JIRA_ENABLED=true`, `00-missao.md` **must** have `versao:` filled in — the version label is a
human decision, never headless. The PLAN-AUTO gate (criterion `e`) checks this.

The mirror, for the other value: when `JIRA_ENABLED` is not `true`, `00-missao.md` **must** name
its `branch:` — a real name, not empty and not the template's `<…>` placeholder. The TICKET phase
that would have written it is skipped, so nothing else creates the branch, and without it every
phase commits wherever the human stands. `gate_PLAN` refuses the mission and names the remedy; any
real name passes, `DEFAULT_BRANCH` included.

### Not a config key: context compaction

There is no key for `--autocompact`, because the runner never passes it. One session per phase
already keeps the heaviest window at **289k tokens with zero compactions** (measured across the 6
sessions of the SQ-97 pilot on `claude-opus-5`; see
[`../docs/pipeline.md`](../docs/pipeline.md)), so the lever has never been needed. It is written
down here so that whoever first hits a crowded window adds the key on a **measurement** against
that baseline, instead of adding one on faith.

### Not a config key: `SDD_ACLI_BIN`

`sdd close` verifies the close against JIRA itself instead of trusting the session's exit code, and
it asks with `${SDD_ACLI_BIN:-acli}`. The override exists so a sensor can model "no acli on this
machine" without uninstalling one; on a real machine you never set it, unless the CLI lives
somewhere off `PATH`. Environment variable and not a `.sdd/config.sh` key, for the same reason as
`SDD_STATE_DIR` below: it describes the machine, not the project.

The question it asks is `key = <issue> AND statusCategory = Done` — the **category** and never the
status name, because the name is localized per project and per language while the category is not.
It is asked twice, before the session and after it: an answer that is not a JSON array means the
tool could not be reached (expired auth is the ordinary way), and `sdd close` refuses **before**
spending a paid session rather than after. An issue already `Done` is reported as such and costs no
session at all.

### Not a config key: `SDD_SYSTEM_PYTHON`

When coordination refuses with `CHECKOUT-UNAVAILABLE` because of the `python3` on `PATH` — none at
all, a build without pidfd, or one older than 3.9 — the refusal offers
`PATH=/usr/bin:$PATH sdd <the same command>`, and only after `/usr/bin/python3` passes the helper's
own check (`sdd-coordination.py capable`). Both the runner and the helper read
`${SDD_SYSTEM_PYTHON:-/usr/bin/python3}` as that interpreter, so a sensor can model a system Python
that fails the check. The path must end in `python3`, because the remedy puts its directory first
on `PATH`; one that does not gets no remedy. The runner only probes it and never uses it. Like `SDD_ACLI_BIN`, it describes the
machine, so it is an environment variable and not a config key.

### Not a config key: `SDD_STATE_DIR`

The autonomy ledger is **global**, not per-repo: `${SDD_STATE_DIR:-$HOME/.sdd}/autonomy-log.jsonl`.
It is an environment variable and deliberately not a `.sdd/config.sh` key — a per-repo key would
suggest a per-repo file, and "maturity across projects" cannot be measured in one. The suite
exports it to a temporary directory so no test can touch the real ledger.

## Minimal example (project with no UI and no JIRA)

```bash
PROJECT_NAME="my-lib"
DEFAULT_BRANCH="main"
TEST_CMD="pytest -q"
JIRA_ENABLED=false
```

Everything else falls back to the default. The QA gate becomes `qa: skipped` automatically when
there is no `E2E_CMD` and the diff touches nothing user-visible.
