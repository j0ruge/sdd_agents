# Campaign worker guide

## The worker

Ask the worker for `status` in chat to get a [read-only progress report](../commands/sdd-worker.md#status-reports)
in your language. It separates planned work from fixes and shows test evidence, blockers
and the next action. It uses `sdd status <mission> --no-gates` without advancing the queue.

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
[checkout ownership](pipeline.md#checkout-ownership), the process the coordination supervisor watches: one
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
  While a run is alive, the session keeps campaign files untouched in both the checkout
  providing `sdd` on PATH and the mission checkout. If the campaign shares either checkout,
  the session buffers journal entries outside both and appends them after the run ends,
  preserving their timestamps, order and outcomes.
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
The adapter uses GNU `timeout` to enforce a wall-clock limit on each provider turn.
The default is 3600 seconds. For turns launched by the phase runner, set
`CODEX_MAX_TURN_SECONDS` to an integer between 1 and 14400 in `.sdd/config.sh`.
The runner ignores an inherited variable of that name. `SDD_CODEX_MAX_TURN_SECONDS`
can lower the active ceiling. PLAN, preflight, and the sandbox probe are unaffected by the project
setting. A timed-out turn fails and does not promote private commits. The time limit is not a token
quota or a billing ceiling.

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
the campaign verbs take it as the first argument. `pr-grill`, `codex-wait`, `pr-ready`, `review-ci`
and `review-findings` take the mission directory, and the internal `codex-run` guard takes
`--mission <dir>`. The worker finds the repo root by `git -C <dir> rev-parse --show-toplevel`.
`HANDOFF_DIR` comes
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
| `sdd-worker codex-wait <mission-dir> <pr> [--request <head> <unix-seconds>]` | `receipt <sha>`, `no-receipt`, or `stale-head <sha> <state>` | 0 completed; 1 deadline elapsed or PR changed; 2 invalid arguments; 3 unreadable evidence |
| `sdd-worker pr-ready <mission-dir> <pr>` | `ready <full head sha>`, or `not-ready <item>: <reason>` | 0 ready; 1 not ready; 3 when `gh` did not answer |
| `sdd-worker review-suite <mission-dir> <head>` | admits the checkout, verifies the resolved mission directory, runs the full configured suite and prints the green suite note when Git ignores the generated log path | 0 suite passed on that checkout; nonzero admission, suite or checkout check failed |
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
preflight must also report `TEST_CMD ran green` or a resume warning that names the selected
mission and includes the F/R IDs, suite exit status and output log. The worker journal keeps the
preflight output. Before starting the PID, the worker rereads the campaign budget, the selected run
and the permission. Assisted consent remains valid only for the same request, launch and cap.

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

#### Pull request readiness

**`pr-ready`** reads the pull request head (`headRefOid`) and requires nine items on that one sha,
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
4. `threads`: every page was read and every review thread is resolved. The PR author must have
   resolved the thread or replied after its first comment. Readiness names the thread when it
   cannot verify either. Inventory and readiness reject malformed comment metadata. A resolved
   thread may omit the comments field, in which case only the resolver can prove participation.
   A resolved thread with a disposition in the round still has to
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
   block publication and merge;
9. `docs`: read the committed `45-docs.md` and verify every excerpt for every `⛔` document
   against its destination blob at that head. A proposal names the repository-relative path and
   an exact, unique preceding line, with the proposed lines quoted immediately below the
   descriptor. An older proposal in the form `In <path>, section "<title>", append:` with
   quoted text can be verified at the end of a unique heading's own text. Ambiguous locations
   require an explicit anchor. Proposals retained for documents marked ✅ can coexist with
   proposals still under verification. A pending checklist status blocks readiness even when every
   proposed excerpt is applied. For new reports, start the checklist directly after the standalone
   `<!-- sdd:docs-checklist -->` marker, allowing blank lines in between.
   The marker accepts up to three leading spaces and trailing spaces or tabs. The marker
   on a second line blocks readiness wherever it is: an example, a quote, a sentence or a table
   cell. A marked table has one `Status`
   column, one separator immediately below the header and at least one data row. Each line starts with `|`
   after up to three spaces and has the header's number of cells. Write `\|` for a literal pipe
   inside a cell. A dash in a data row's `Status` is pending. The first blank line or end of file
   ends the table. A pipe-led line directly after the blank lines blocks readiness. Precede any
   later table with a heading or paragraph.
   Every table with a `Status` column counts, marked or not: a pending row inside an example, a
   fence or a list blocks readiness. For the closed table required by the marker and the legacy
   format without it, see [DOCS](pipeline.md#docs--drift-checklist).
   `not-ready docs`
   identifies duplicate markers, unreadable checklists, pending statuses or documents.
   Older missions can omit the report when it is absent throughout the head's history.
   A disappeared report or an unreadable Git object blocks readiness.

#### Review suite evidence

A REVIEW can reuse the configured suite from the green suite note in the runner's current
boot or the worker's `review-suite` output. The note gives the commit and log path. The reviewer
checks that Git reports a clean tree at that commit and runs the full configured suite when
the note is absent or no longer applies. Git status omits ignored files and changes hidden
by Git settings such as `core.filemode=false`. The round's `gate:` records the suite's rc
and the commit and original log when reused, independently of the Check verdict.
Runner gates revalidate after the phase.

The mission directory argument accepts a trailing slash or `/.`. The worker checks Git's
ignore rules for the log name pattern before creating a log. When Git does not ignore that path,
the worker runs the full suite, sends its output and the reason for the missing note to stderr,
and returns the suite's exit code. A second independent call on the same checkout returns
`CHECKOUT-BUSY` (rc 75) while the first holds it. Retry after the checkout is released.

After pushing the round, request `@codex review` on the published head, wait for its receipt and the other bot reviews, then read the findings.
If a disposition commit changes only the mission folder, push it, request `@codex review` again, wait for reviews on that head and reread the findings before `review-ci`.

For both requests, verify the published PR head, capture the request time with `date +%s`,
and record the repository, PR, full head and time in the campaign journal. Call
`sdd-worker codex-wait <mission-dir> <pr> --request <head> <unix-seconds>` immediately.
On resume, reuse the matching journal entry and reconcile any interrupted publication against the
PR comments before sending another request. With two arguments, the wait starts at invocation
and uses the first PR snapshot's head.

`codex-wait` is read-only. It rereads the paginated comments about every 30 seconds, including
edits to the same comment. It shares the author, marker and head checks of `pr-ready`.
`receipt <sha>` means the review completed, including a review with unresolved findings.
`no-receipt` means the fixed 60-minute window expired. Each GitHub query, including the final
PR recheck, uses the remaining time in that window. `stale-head <sha> <state>` sends the session
back to PR reconciliation. After a wait, recheck budget and authority and confirm the open PR
head before reading findings or acting on them. A GitHub response unreadable within the window
returns rc 3 with a diagnostic.

If any commit after `reviewed_head` touches a path outside the mission folder, restart the review round as for a code fix, with the new head as its input.
Fixes to code restart the round on the new head. After recording dispositions, run
`sdd-worker review-findings <mission-dir> <pr> --resolve`, wait for the bots' responses
and reread the findings.
Once the Codex receipt is completed on this head with no unresolved findings and all other findings are cleared, run `sdd-worker review-ci <mission-dir> <pr>` once on the head that will be merged.
Keep that head fixed through `pr-ready`, which reads both the Codex receipt and green `local/ci`.

`review-ci` checks that the open PR head equals the clean local checkout, writes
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
review and thread inventory before the round. A `COMMENTED` review from the Copilot bot whose
entire body is the insufficient-quota notice appears with its original ID, `finding: false` and
`skipReason: "quota"`. Report it in the PR as "did not review". The notice needs no disposition.
Bot findings still require verified dispositions. Human findings, active change requests and
unresolved threads still block readiness.
`pr-ready` requires the completed Codex receipt for the PR head.

The review act records dispositions as
`review-disposition <review|thread|comment> <id> <fingerprint> <fixed|deferred|rejected> <full-evidence-commit> <finding and evidence>`
in the round. Write each disposition on one line starting at column 1, with a blank line before
it, outside lists, fenced examples and HTML comments. A legacy disposition with the commit
immediately after the fingerprint means `fixed`.
Before asking for an automatic reply, the review act checks that the cited commit supports the
documented fix, deferral or rejection. `sdd-worker review-findings <mission-dir> <pr> --resolve`
uses the round on the clean, published PR head. For a single bot finding in an open thread with
verified evidence, it replies with `Fixed in`, `Deferred in`, or `Rejected in`, followed by the
evidence commit and finding fingerprint. The rationale stays in the round. Before resolving the
thread, it fetches it again, verifies the unchanged finding and the exact reply from the
authenticated worker, and rechecks the open PR head.
The same checks apply when reusing a reply left by an interrupted attempt. It then reads the
resolution back. If another identified account already closed the thread, the worker can reply
when the authenticated account is the PR author and the bot finding is still the only comment.
If CodeRabbit has already appended a terminal commit-range acknowledgment, the worker verifies
the original fingerprint before replying and checks the full remote comment on readback. It
verifies the exact reply with the thread still closed. Before returning success, it checks the
open PR head and fetches all review and thread pages again, including when there were no threads to resolve. If the first inventory was
empty, the final check consults the committed history for any threads it now sees. Human or
ambiguous findings stay pending. The worker reads every comment page for longer threads and refuses incomplete or
inconsistent snapshots. A resolved thread with a worker reply keeps its original disposition and
reply checks. Each additional bot comment needs a disposition bound to its thread, exact comment
and evidence commit in the PR history. A historical thread or follow-up disposition identifies the
handled thread regardless of its comment count. Readiness requires current evidence and refuses a
known follow-up in the finding or reply position. Resolution checks these positions before posting or
resolving a thread. A follow-up recorded in the newest round but absent from GitHub stops readiness.
A later human comment in that thread still needs a reviewer. For a handled closed thread, the
readiness diagnostic identifies which proof failed, such as the disposition, fingerprint, evidence
commit or exact reply.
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
selects the scope again on the published head. The conflict policy allows resolution of
the findings file and its ratchet. The additional exception is limited to the F6 row of
`docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`. The worker may merge that row by union
when both sides' facts and pending work survive. It records the resolution in the merge commit
and the journal. Ambiguity, information loss or a conflict outside these exceptions stops the act.
Under [ADR 0037](adr/0037-review-scope-and-merge-evidence.md),
the round keeps its delta when the reviewed head is on the first-parent chain and every merge on
that chain since the review has two parents and its integrated parent belongs to the history of
`refs/remotes/origin/<DEFAULT_BRANCH>`. The reviewer uses the verdict's `base=<sha>`, focuses on
mission changes, and runs `git show --remerge-diff <merge>` for each SHA in `integration merges:`.
The briefing supplies one `review-junction <full-sha> <result>` line per junction. The reviewer
replaces each placeholder with the result, including `empty diff`, and records the scope and the
completed lines, each with a blank line before it and starting at column 1, outside lists,
Markdown fences and HTML comments. The reader recognizes fences beginning at column 1.
Use that format for fenced examples that contain a disposition or junction record.
An example beginning at column 1 inside an indented fence can count as evidence.
Both `<result>` and `<resultado>` leave a junction pending. To check the published report, `pr-ready` asks the runner
for the interval ending at the report's `reviewed_head:`, using the previous round visible at that
commit. Any missing result or unreadable interval blocks readiness. A foreign merge calls for a full
round. Scope selection rejects untracked files even when
the local Git configuration hides them from its default status. Unknown mergeability or an
unreadable PR cannot start a round. The worker fixes a LOW with a specific input and a
demonstrable incorrect result in the current round with a regression test. It does not open
a round solely for that LOW and defers prose-only and record-only LOWs. The findings admission
rule governs cases that affect no real project. Code changes still require review of the new head.

`pipeline complete` in `sdd run` and `sdd status` reports the current PR state. The runner can
accept B for configured prose criteria. When the PR is open, finish the `pr` act, then check
`sdd-worker pr-ready <mission-dir> <pr>` on the published head. Delegated merge requires
`ready <sha>`. If readiness reports a grade below A, resume `review`. For a merged PR, use
`sdd close <mission>` to finish the post-merge steps. It is the owner's act, in no
level: ask for an explicit yes first, because with a Jira issue still open it authorizes the transition.
Under Codex it refuses that case, and the owner closes the issue.
For a PR closed without a merge, stop and report it to the owner.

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
