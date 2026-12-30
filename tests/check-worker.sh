#!/usr/bin/env bash
# Sensor for the campaign worker — `bin/sdd-worker` answers from artifacts (ADR 0022).
#
# What it measures. The worker is a session that orchestrates a campaign under a delegation the
# owner signed, and the questions that decide its acts (does the delegation hold? does this act fit
# the level? what comes next? did a ceiling blow? is this pull request ready on this sha?) are
# answered by the verbs of bin/sdd-worker, never by the session's reading. Each verb is measured
# here over fixtures, and each rule carries a mutant `mut_WORKER_*` in tests/check-mutation.sh: a
# sabotaged verb has to turn this file red, or the assertion is decoration.
#
# Rules, each with a probe below:
#   R1  no verb, and a verb the program does not know, print the usage on stderr and leave rc 2 —
#       never a silent rc 0 that a caller would read as an answer
#   R2  `delegate` signs on a yes, and only on one: it writes `signed: <instant> <digest>`, where the
#       digest is the first 12 hex of the sha256 of the six other keys and of the ceiling of each lot
#       of the campaign.md beside it (computed HERE, independently of the program), and it touches no
#       other line of the file
#   R3  `delegate` with no character on stdin is rc 66 and writes nothing — nobody was asked, which
#       is not the same as a no (the contract of `sdd approve`)
#   R4  `delegate` signs nothing on a no, nor — with a yes on stdin — on a delegation that already
#       expired, one whose level is off the ladder, one with a ceiling missing, one with an empty
#       key (`lots:`), an instant that is not one, or a ceiling that is not a number; those are
#       refused before the question (rc 1), the no is an answer (rc 0)
#   R5  `level` answers, for a delegation the program itself signed, the level it was signed at —
#       each of the five, with `signed until <expires>` as the reason
#   R6  `level` answers assisted, naming its branch, for no delegation, an illegible one (the
#       template itself), an unsigned one and an expired one; expiry holds on both sides of the
#       SDD_WORKER_NOW seam, which moves time forward and never brings a delegation back; a
#       directory that is not there is a usage error, not an answer
#   R7  `level` answers assisted when any of the six keys, or the digest, changed after signing; a
#       line of prose in the body changes nothing, since only the frontmatter is read
#   R8  a near miss of a level name (a capital, a prefix, a word past the top, two levels, a glob)
#       is not a level: in `level:` the delegation is illegible, in a lot's Ceiling the lot is
#       capped at assisted
#   R9  above assisted, a campaign whose repo sets no ON_ESCALATION_CMD (empty, or no config, even
#       under a caller that exports one: the runner does not run without the file) is assisted —
#       the same signed file answers merge where the pager is set; the config read is the
#       campaign's repo (its checkout and the worktrees that hold a mission of it, R44), never the
#       cwd
#   R10 with --lot, a ceiling below the signed level lowers it and one above never raises it; a lot
#       outside `lots:`, or with no row in the table, is assisted; a --lot with no lot is rc 2
#   R11 `allows`, over a delegation signed at each of the five levels, answers the table of acts of
#       the mission plan (kept HERE, never read from the program) in every one of the 35 cells, on
#       a lot with no ceiling (plan asked with --lot, every other act with --mission of a mission of
#       that lot, R68):
#       `allowed <act> at <level>` with rc 0, or `ask <act> needs <floor>, effective <level> — …`
#       with rc 1
#   R12 a word the table does not name — a near miss of an act, a level's name, an entry of the
#       table as written, nothing — is rc 2 with nothing on stdout, under a full delegation where
#       every act is allowed; so is a call of the wrong shape
#   R13 a delegation that does not hold (absent, illegible, unsigned, expired, edited after signing,
#       no pager) asks the owner for every act, naming the reason of its branch; the signed ones are
#       first witnessed allowing approve, so the ask is the break's and nothing else's
#   R14 with --lot, the lot's ceiling is the act's: under full, approve is asked on a lot capped at
#       merge and allowed on the lots that are not, and a lot with no row asks for it
#   R15 `budget` sums legacy cost_usd rows for discovered missions of the campaign — the
#       folders under the repo's HANDOFF_DIR whose 00-missao.md declares exactly that campaign:, in
#       the checkout of the campaign AND in every linked worktree of its repo, each mission once —
#       and no other line: not another campaign's, not a longer id's, not a mission of no campaign;
#       a malformed line costs only itself; the ledger is found by SDD_STATE_DIR, else under $HOME
#   R16 at the campaign ceiling or above it `budget` leaves rc 1, and below it rc 0, the comparison
#       being numeric (10 is above 8.5); so do the answers it cannot have — no delegation or an
#       illegible one (no ceiling), a directory outside a git checkout, a ledger that does not read
#       (and a worktree list that does not run, R50)
#   R17 a missing or empty ledger is zero spent (rc 0), and the line prints the mission cap of the
#       delegation as signed, the one the worker passes to `sdd run` as BUDGET_MISSION_USD
#   R18 `next` plans a lot no mission of the campaign declares (another campaign's mission on the
#       lot, or this campaign's on another lot, is not it), and approves a mission whose aprovacao:
#       the runner's gate does not admit — empty, the template's placeholder, or empty in one copy
#   R19 an approved mission with no pull request is run, found also when it lives only in a linked
#       worktree (in flight); an open pull request is reviewed, a closed one beside it changing
#       nothing; `auto` is approved as `humano-…` is
#   R20 a lot with a merged pull request is skipped, and a queue whose every lot is merged is done;
#       the queue is the table under `## Lotes` and nothing after it; the stub answers like the real
#       gh, so a call without --state all reads no merged pull request
#   R21 the line `ahead plan <lot>` follows a run or a review when the lot after the deciding one has
#       no mission, and never otherwise
#   R22 a gh that fails, or answers anything but an array of {number, state} with a known state, is
#       rc 3 with no act on stdout — never "no pull request"; a pull request closed without merge,
#       two missions on one lot, an approved mission with no branch, no campaign.md and an empty
#       queue stop (rc 1); a call of the wrong shape is rc 2. gh runs at the repo root, or the stub
#       refuses it
#   R23 `pr-ready` answers `ready <the full head sha>` when the seven items hold on one sha: the
#       newest round (by number: r10 after an r9 graded B) grades A in every row, the bold Overall
#       one included, and names a reviewed head after which only the mission folder changed — a file
#       whose name git quotes by default among them, and the commit right under the round's when it
#       names that; each world's rounds committed, as R46 requires; the newest receipt of the Codex
#       bot is for that sha, completed, with no unresolved
#       finding, and it is on the second page, so the comments are read with --paginate; every review
#       thread is resolved; the pull request is open and mergeable; the local HEAD is the head
#   R24 the review item fails for a grade other than A (B in a strict row, in an indented one, A- in
#       the bold Overall one), a newest round that names no head, or names HEAD, or a sha that is no
#       commit, a change outside the mission folder after the reviewed head — a move into the folder
#       included, so renames are not followed —, a pull request head this checkout does not have (the
#       ancestry is what does not run), no
#       round, a round with no grade table, the root of the checkout given as the mission folder, and
#       a folder outside any git checkout; an older round graded A beside the newest changes nothing
#   R25 the codex item fails for a receipt for another sha, one not completed, one with an unresolved
#       finding or a null for it, no receipt at all, a newest receipt whose state does not parse (an
#       older good one is never read in its place, R48), and a receipt for the head posted by somebody
#       other than the bot — anybody can comment on a public repo; the receipt is the real one of PR
#       409
#   R26 the threads item fails for one unresolved thread; I9 also exercises later and missing pages
#       A reply arriving after inventory stops resolution with rc 1. The race fixture must serve
#       the complete comment page with the new reply. Raising totalCount without serving the nested
#       page exercises the separate unreadable-evidence case, which returns rc 3.
#   R27 the mergeable item fails for a conflicting pull request, a closed one GitHub calls
#       mergeable, and a merged one (the answer of PR 409, copied)
#   R28 the head item fails for a local HEAD ahead of the pull request head, and for one behind it
#   R29 a gh that fails — before answering, or after printing a full answer — or answers off its
#       contract, on the pull request, the repo, the comments or the threads, is rc 3 with nothing on
#       stdout and the call named on stderr: never ready, and never a not-ready a caller would set out
#       to fix; a call of the wrong shape is rc 2
#   R30 commands/sdd-worker.md writes a call of every verb bin/sdd-worker dispatches — the verbs are
#       read from the program's main(), so a verb it gains is a verb the command owes
#   R31 each of the seven acts of the table kept HERE has one heading in the command, and the first
#       line under it is the literal `sdd-worker allows <campaign-dir> plan --lot <L>` for plan and
#       `sdd-worker allows <campaign-dir> <act> --mission <mission-dir>` for every other act (R68)
#   R32 the command covers read-only status, the five stops (one numbered line each, with the pager
#       and the journal), the never list and context rules, each in its own section. The fifth
#       stop names the `campaign US$` line of budget, a measured spend, the lines that measured
#       nothing are paged under their own names (`next-stop`, `no-ceiling`, `no-spend`), and the
#       line reaches the pager as `SDD_GATE_WHY="$…"`, never between single quotes (achados #30 and
#       #31 of the r5); the pager call itself passes `SDD_PROJECT=` and `SDD_PHASE=`, as the runner's
#       escalation_hook does (P2 of the Codex on PR #414, over f8e3e02)
#   R33 docs/worker.md writes, under `## The worker`, a call of every verb main() dispatches and the
#       ladder in order; README.md has a usage line of sdd-worker and a link to that section; the
#       ON_ESCALATION_CMD row of config/schema.md names the worker and `assisted`, and its
#       BUDGET_MISSION_USD row the worker; CONTEXT.md has a glossary row for each of the five terms,
#       the level's writing the ladder and the worker's naming the coordination helper it is not
#   R34 the seal covers the lot ceilings (probed after R14): a ceiling lifted, or a lot added under
#       `lots: all`, after signing answers assisted — edited after signing, for the delegation and for
#       that lot, so approve and merge are asked there; a lot's title and count rewritten and an item
#       struck change nothing; the delegate shows each ceiling it signs, `ceiling <lot>: <ceiling>`
#   R35 the campaign's id is its directory's name, in both files: a campaign signed and then moved
#       to a directory of another name, a campaign.md or a delegation turned to another id after
#       signing, and a delegation left with no campaign.md are illegible — level and allows answer
#       assisted, budget
#       no ceiling, delegate signs nothing — and next stops on the first two and on the template's
#       placeholder id, naming both values; `.`, a trailing slash and a symlink are the directory
#   R36 an expires: the clock does not have — minute 99, the 31st of November, the 29th of February
#       of a common year — is illegible: level answers assisted for it and delegate refuses it
#       before the question; the 29th of February of a leap year signs
#   R37 `budget` reads the repo's .sdd/config.sh the way the runner loads it, over the signed mission
#       cap in the environment, and leaves rc 1 naming the file and the value when the cap the
#       runner would apply is above the signed one, zero, or empty — the config `sdd install` writes
#       among them; at or below it, in a form where the environment wins, silent on the key under a
#       caller that exports another value, or with no config, the signed cap holds
#   R38 the review item of `pr-ready` refuses a round graded A whose Rationale is a fill-in, by the
#       rule gate_REVIEW applies: the runner's placeholder() is read out of bin/sdd HERE and run on
#       the text each cell leaves once its `*` and backticks are stripped, and pr-ready agrees with
#       it on every cell (a differential: the rule lives in two programs); the gate: of the round
#       too — the template's own, an empty one, a quoted one —, and an absent one, since a round
#       with reviewed_head: is made from the template; a fill-in in a table after the grade table changes
#       nothing
#   R39 `allows` with no lot — no --lot for plan, no --mission for the others — is rc 2, nothing on
#       stdout and the flag the act takes named on stderr, for each of the seven acts, under a full
#       delegation that allows approve on a mission of a lot with no ceiling and caps it on one of a
#       lot at plan: an act asked with no lot would answer over every ceiling of the queue
#   R40 `delegate` signs what it showed: the delegation edited while the question is open (a FIFO
#       on stdin) is `not signed`, rc 1, the file as the edit left it; the same FIFO with no edit
#       signs, so the refusal is the edit's
#   R41 `budget` applies R37 to the .sdd/config.sh of the campaign's checkout and of each linked
#       worktree that holds a mission of the campaign, since `sdd run` runs in the mission's
#       worktree and loads that checkout's file: a worktree cut from a commit that still sets the
#       key above the signed cap stops budget naming the worktree's file, with the line deleted in
#       the campaign's checkout; one that holds no mission of the campaign is not read (R49), and
#       its 150 holds nothing; deleted everywhere, the signed cap holds
#   R42 the review item of `pr-ready` splits a row of the grade table as gate_REVIEW splits it: a
#       `\|` is a pipe of its cell, not a delimiter, and `\\|` is a backslash against a real one.
#       The runner's own split is read out of bin/sdd HERE, and pr-ready agrees with it on every
#       row: a fill-in rationale holding an escaped pipe fails, a sentence holding one is ready, and
#       a criterion holding one never moves a B into the grade column
#   R43 a signed `budget_mission_usd:` of zero, which `sdd run` reads as no ceiling, stops `budget`
#       naming the delegation and never a .sdd/config.sh — with no config, or one silent on the key;
#       a fraction above zero is the cap, and holds
#   R44 above assisted, the pager of the campaign's checkout and of each worktree that holds a
#       mission of the campaign is read, since `sdd run` runs in the mission's worktree and pages
#       from that checkout's file: an empty one in such a worktree or in the campaign's checkout
#       lowers the level to assisted naming that file, and `allows run` asks; an empty one in a
#       worktree with no mission of the campaign is not read (R49); the pager in every checkout is
#       the signed level; a campaign outside any git checkout names `(no repo)`, never the cwd's
#   R45 the review item knows the header and the separator of the grade table by the shape of the
#       line, never by the grade: the separator is the row whose every cell is `:?-+:?`, the header
#       the first row, its criterion `Criterion`; a criterion graded `---`, `:---:` or `Grade`, a row
#       of dashes with one cell that is not, a `Criterion` row past the first and a criterion in the
#       header's place are read and refused, a `| --- | A | --- |` row by its rationale; an aligned,
#       a spaced and an open separator, and a header in bold, are skipped (achado #8 of the r5)
#   R46 the review item refuses a mission folder holding anything git has not committed — a round
#       modified, staged, untracked under status.showUntrackedFiles=no, or ignored, and a file
#       whose name git quotes —, naming the first path and its status, over a head whose round
#       grades B; a change outside the folder is ready; a git status that does not run is not-ready
#       (achado #18 of the r5)
#   R47 the review item reads every commit after the reviewed head against each parent, and needs
#       the reviewed head to be an ancestor of the head: a change to code reverted later, a merge
#       whose resolution changes code, and a reviewed commit the head does not carry each fail; the
#       head itself passes the ancestry and is refused only by R46; an empty commit is ready; a git
#       diff-tree that does not run is not-ready (achados #9 and #10 of the r5)
#   R48 the receipt is the newest comment of the bot carrying the marker, chosen before it is
#       parsed: one cut short, or whose code_review is no object, fails codex with rc 1, a good
#       older one never read in its place; a comment of the bot without the marker is no receipt
#       (achado #11 of the r5)
#   R49 budget, level, allows and next read the .sdd/config.sh of the campaign's checkout and of
#       the worktrees that hold a mission of the campaign, and of no other: a worktree with another
#       campaign's mission or none, whose file sets the cap to 150, the pager to empty and
#       HANDOFF_DIR elsewhere and touches a mark, changes no answer and is never executed; the file
#       of the mission's worktree is (achado #3 of the r5, the narrow set the owner chose)
#   R50 a `git worktree list` that fails, before printing or after a full answer, stops budget
#       (`no spend — …`), level (`level assisted — unread: …`) and next (`stop - - — unread: …`)
#       with rc 1, naming the call and its rc, and allows asks; a git that passes gives R49's
#       answers (achado #24 of the r5)
#   R51 money is counted in cents: 0.10 + 0.70 reaches a ceiling of 0.80, and the cents are
#       rounded (0.803 is 0.80, 0.806 is 0.81, a cap of 0.806 is 0.81); the mission cap is printed
#       as signed (0.015, 10.004) and refused below one cent (0.004, 0.0099, 00.009), naming the
#       delegation; a BUDGET_MISSION_USD the runner's own pattern refuses (read out of bin/sdd
#       HERE) stops budget naming the file, the value and the refusal, and one it accepts at or
#       below the signed cap holds — a differential (achados #4, #5 and #21 of the r5)
#   R52 a .sdd/config.sh is sourced from its own checkout: a relative include in the mission's
#       worktree reads that worktree's file, asked from the repo's cwd or from another; and a
#       HANDOFF_DIR in a worktree of the set other than the campaign checkout's stops budget, level
#       and next with rc 1 naming both files, the default written out on one side being the same
#       (achados #37 and #38 of the r5)
#   R53 `lots:` is `all` or a list of words each of which is a lot of the table of the campaign.md
#       beside it: the template's own value (read out of templates/delegation.md HERE, whose words
#       L1 and L2 a reader of the asked lot alone found), a lot with no row and `all` among other
#       words are refused by delegate before the question, and are assisted — illegible to level,
#       an ask to allows and no ceiling to budget, naming the word, over a full delegation signed by
#       hand with the digest the program writes; a list of the table's lots signs and answers its
#       level (achado #1 of the r5)
#   R54 a pull request from a fork is not the lot's: next asks gh for isCrossRepository and counts
#       only the elements where it is false — a fork's merged, open or closed one leaves the lot to
#       run, the repo's open one beside a fork's merged one is reviewed —, and an element that does
#       not carry it as a boolean is off the contract, rc 3 (achado #6 of the r5)
#   R55 next reads the merge before the approval: a lot whose pull request merged is done though a
#       copy of its mission in a linked worktree is not approved; the copy check still comes before
#       review and run, names the first copy not approved, and is not carried to the next lot; a gh
#       that fails there is rc 3, and a mission with no branch asks no gh (achado #7 of the r5)
#   R56 delegate keeps an edit saved while the signature is written (an awk first on the PATH saves
#       one between the copy and the move): not signed, rc 1, the file as the edit left it; with no
#       edit it signs, the file keeping its mode and no temporary file left; a write that fails —
#       the awk, the move, a directory it cannot write in — is not signed, rc 1, naming the step,
#       the file unchanged (achado #23 of the r5)
#   R57 level and allows grant what they checked: an edit landing right after the digest (a
#       sha256sum first on the PATH) — a lot's ceiling lifted, the level raised — or around the
#       copy of the terms (a cat first on the PATH) — the id turned after it, a ceiling lifted for
#       it alone — is never granted, and asked again the files are edited after signing; the copy
#       goes when the verb exits, one it cannot make under TMPDIR is `unread`, rc 1, and a file it
#       cannot read answers what budget answers for it (achado #25 of the r5)
#   R58 every probe runs in a box whose path does not read as itself as a regex, a JSON string, a
#       sed script, a glob or one shell word (proved armed before the first probe; rc 94 when it is
#       not): a path of the fixture enters each of them as text only — the ledger lines are built
#       by jq, the head of delegate's commit line is compared as a literal prefix and its command
#       is run (R59), the mission folder's prefix by index(), and a call of the wrong shape is split
#       on `|` (achados #28 and #29 of the r5)
#   R59 the commit line delegate prints is a command (probed inside R2's line): RUN under a git first
#       on the PATH, it calls `git add` with the delegation's path as one argument and
#       `git commit -m` with the message whole, and nothing else (no commit after an add that
#       fails), both in the box of R58 and for a campaign whose id carries an apostrophe, a quote,
#       a blank and `$1`, and the line ends in a newline (the achado the R9 filed in TODO.md,
#       closed in the R10)
#   R60 the command writes the moves next never derives, each a row of `## The transitions` found
#       once by its first two cells — `run` with rc 0 to `pr`, `pr` to `review`, a round all A with
#       the Codex receipt to `merge` (its allows, then pr-ready), every wait back to `budget` —, its
#       loop takes the act from that table (step 2) and goes back to budget after every wait (step
#       6), and every `setsid` in a code block is `setsid -w`, the run act's launch among them
#       (achados #14 to #17 of the r5)
#   R61 the review item requires a row of the grade table for every criterion, not an A in every
#       row present: the names are REVIEW_CRITERIA, read out of bin/sdd-worker HERE and held equal,
#       in order, to the criterion cells of the table of templates/review.md; a round with the bold
#       Overall row alone, with a middle criterion or the last taken out, with a criterion written
#       twice in place of another, with the first cut to a prefix, or with a row moved above the
#       heading, below the next one or into a quote fails, naming every criterion it leaves out; the
#       eight rows each A, a criterion in a code span and a ninth row graded A are ready (achado #1
#       of the r6)
#   R62 budget, level and next read the missions the base carries, the tree of the upstream of the
#       campaign checkout's branch, through git: with that checkout behind the base and the merged
#       mission's worktree removed, next does not plan its lot again and budget counts its spend, with
#       HANDOFF_DIR written `./docs/handoffs/` too; the mission in a worktree or in the checkout and
#       in the base is one mission; an upstream that is set and does not read (its ref deleted, a
#       for-each-ref that fails, an ls-tree or a show that fails after printing, no TMPDIR for the
#       copies) stops the three with rc 1 naming it or the call, and allows asks; a copy of the base
#       is named `<upstream>:<path>` in the act, and the copies go when the verb exits (achado #2 of
#       the r6)
#   R63 the rc 2 of a mission of the kit, its pull request open and only the stamp missing, goes to
#       `pr` as the rc 0 does: a row of `## The transitions` found once by its first two cells, the
#       journal's paragraph of a new session, the run act's paragraph of the rc, `## A mission of
#       the kit` and the worker's section of docs/worker.md each say so (achado #4 of the r6)
#   R64 the comment right above cmd_next and the paragraph of `next` in docs/worker.md declare that
#       a merged pull request of an earlier use of the same branch name makes the lot done, each with
#       the measure of the reuse (achado #5 of the r6)
#   R66 the plan act has the session cut the mission's worktree in a target before `/sdd-plan`, the
#       `git worktree add` with a provisional branch and its rename to the mission's branch written,
#       says that in the kit `/sdd-plan` cuts it, and the approve act runs `sdd approve` in that
#       worktree (decision 4 of the owner on the r6)
#   R67 the campaign ceiling is a hard limit: budget leaves rc 1 on a `no room — …` line naming what
#       is left of the ceiling and the signed mission cap when what is left, in cents, is below that
#       cap, and a left equal to the cap still opens a run (rc 0, the campaign line); a spend that
#       reached the ceiling is still the campaign line, never `no room`. The cap goes to cents from
#       the text as signed, a fraction of a cent rounding up: 12.5 against 12.49 and 12.50 left, 0.014
#       against one cent left, 0.011 against two and 0.01 against one; and the left is the cents of
#       the ceiling less those of the sum, 0.10 + 0.20 leaving exactly a cap of 1.10 under a ceiling
#       of 1.40 (a binary comparison stops it) and 0.10 + 0.70 a cap of 40 under 40.80. The signed cap
#       is compared, not a stricter one a .sdd/config.sh sets: 12.5 there and 20 left of a signed 40
#       stop. The command pages that line as `no-room`, apart from `campaign-ceiling`, and its loop
#       names it; the comment above cmd_budget and docs/worker.md write the rule, the signed cap's
#       reason and the phase the runner may spend past its cap, and templates/delegation.md names the
#       line (achado #3 and decision 2 of the owner on the r6)
#   R68 the lot of an act on a mission that exists (run, pr, review, merge, postmerge, approve) is the
#       lot: of the 00-missao.md of the folder --mission names, never a word of the call: under merge,
#       merge on a mission of L6a, capped at plan, asks, and on one of L1 it is allowed; under full,
#       approve the same; each of the six asked with --lot is rc 2 naming --mission, and plan asked
#       with --mission is rc 2 naming --lot; a mission whose lot: is empty, whose lot: is the
#       template's placeholder, of another campaign, of a lot outside lots: or with no row in the
#       table asks, assisted, naming its file, never read as no lot; a folder with no 00-missao.md,
#       and none, are rc 2 naming the file; plan --lot answers as before, its lot not covered naming
#       no mission (decision 3 of the owner on the r6)
#   R69 budget keeps explicitly attributed spend when a worktree goes, counts the overlap with
#       mission discovery once, and excludes foreign repos and campaigns. Legacy rows without a
#       campaign still count while the mission is discoverable.
#   R70 HANDOFF_DIR is compared as the runner reads it, every leading ./ and every trailing /
#       dropped (load_config): `./docs/handoffs/` in the campaign checkout and `docs/handoffs` in the
#       worktree of its mission, the inverse with the ./ and the / repeated, and each written on one
#       side alone, give budget and level the whole answers of the same spelling on both sides, a
#       differential; two folders that differ still stop both with rc 1, naming the two as the runner
#       reads them (P2 of the Codex on PR #414, over f8e3e02)
#   R71 Codex cost consent is a signed opt-in, bound to the campaign and mission lot. Unknown
#       sessions have a count, optional estimates stay separate, and known ceilings still stop.
#   R72 A stale copy of the campaign in a linked worktree cannot restore a revoked delegation.
#
# The command and the four documents are prose, and no mutant of bin/ reaches them, so R30 to R33,
# R60 and R63 to R68 carry their own negative control: each checker runs on the files, where it has
# to miss nothing, and on copies with one thing taken out, where it has to name exactly that thing.
# A checker that never misses is decoration. R64, R65 and R67 also read a comment of bin/sdd-worker,
# which the catalogue does reach (mut_WORKER_reuse_*, mut_WORKER_blind_*, mut_WORKER_ceiling_*); R63
# and R66 read the command and docs/worker.md alone, so their controls are all they have. R68
# reads the command, docs/worker.md and the comment of cmd_allows, and mut_WORKER_derived_* reach
# the code of cmd_allows, never that comment, so its controls are all its prose has.
#
# Declared limit, no probe: the review item stops when `git rev-list <reviewed_head>..<head>` does
# not run, and no world here makes it fail — it walks the commits `git merge-base --is-ancestor` has
# just walked between the same two shas, and reads no tree. The stop decides which failure a broken
# history produces (without it, an empty list of commits reads as a range with nothing outside the
# folder), so it stays, with the missing world named here.
#
# Declared limits of the set (R49 to R52), no probe:
# - config_key enters the checkout with `CDPATH='' cd -- <root> || exit 0` and sources
#   `./.sdd/config.sh` there. Every caller passes a path git printed, which is absolute, so CDPATH
#   is never consulted and `./.sdd/config.sh` is the same file as `<root>/.sdd/config.sh`: the world
#   of a relative root was not built. The `|| exit 0` decides what a checkout it cannot enter
#   answers (nothing, never the caller's cwd), and no world reaches it: the `-f` test before it
#   already needs to traverse the same directory.
# - checkouts_of puts the root first and lists each checkout once, and campaign_set never appends
#   the root twice: git lists every worktree, the root among them, and every reader dedupes the
#   mission ids after it, so a root listed twice reads the same files and answers the same; the
#   root first only orders the copies of a mission, and in every world here the root is the main
#   checkout, which git lists first anyway — a campaign in a linked worktree was not built.
# - campaign_set answers no mission for an empty id, and no verb reaches it (bin/sdd-worker says
#   why): it decides what an empty id would answer, never all the missions of no campaign.
# - The HANDOFF_DIR of a worktree outside the set is not read: a worktree whose HANDOFF_DIR is not
#   the root's keeps its missions where the root's glob does not look, holds none the set sees, and
#   its missions are not counted (bin/sdd-worker, campaign_set).
#
# Declared limits of R56 and R57, no probe:
# - An edit saved between delegate's comparison and its move is lost (bin/sdd-worker says so on
#   delegation_write_signed): an mv first on the PATH would build that world, and it is not closed,
#   since closing it needs a lock the owner's editor honours.
# - Under root, chmod takes nothing away: the directory delegate cannot write in (R56) and the files
#   level cannot read (R57) are not built there, and those two worlds go unmeasured.
# - delegate removes the first temporary file when the second cannot be made, and no world reaches
#   it: the two are asked of the same directory one right after the other.
# - terms_copy returns 1 when mktemp -d fails and when the mkdir of the campaign's name in it
#   fails. Off root, the first guard degraded is caught by the second (the mkdir of `/<name>` is
#   refused), so the probe of an absent TMPDIR answers the same; the world that tells them apart is
#   a root user, for whom that mkdir succeeds. The second has no world of its own: one name made in
#   a directory mktemp -d has just made.
#
# Declared limits of R59, no probe:
# - The quotes around the constant part of the commit message are not measured: it holds no `$`,
#   backtick, backslash or quote, so single and double quotes answer the same, and the degradation
#   that swaps them is equivalent, not a world the probe misses.
# - commit_calls runs nothing for a line with no `— commit it: `; without that guard it would run
#   the whole line, whose first word `signed` is no command, so no git call is made either way.
#
# Declared limits of R58, no probe:
# - The trap removes the mktemp directory, not only the box under it, and the box's mkdir stops the
#   sensor when it fails: the sensor does not read the temporary directory after itself, and the box
#   is one name made in a directory mktemp -d has just made.
# - The regex guard has no world of its own: of the 23 names tried, every one a glob does not read
#   as itself a regex does not either, so a poison a regex reads as itself stops at the glob guard.
#   It stays for the name it prints.
# - not_under serves two fixture checks over a constant prefix, `docs/handoffs/20990300-ready/`,
#   with no character a regex reads, and git prints names relative to the root, so the prefix is
#   only ever at the start: a filter that drops every line, one that drops a line holding the
#   prefix anywhere, and the regex it replaced answer the same. The worlds of a folder named with a
#   regex character, and of a fixture whose diff leaves the folder, were not built.
#
# Declared limits of R61, no probe:
# - round_missing skips the header and the separator by graded(), as the other two readers of the
#   table do, and no world tells the skip from its absence: a row graded() skips reads `Criterion`
#   or a run of dashes as its criterion, never a name of REVIEW_CRITERIA, which this sensor holds
#   equal to the template's rows, and tbl_names reads neither of those as a row.
# - round_missing prints nothing, not an empty line, when every criterion has a row: equivalent
#   through its one caller, whose `$( )` drops the newline.
# - `missing` is a local of cmd_pr_ready, and one verb runs per process: no world reads it outside.
# - The comparison of REVIEW_CRITERIA with the template has no world of its own: a template that
#   gains, loses or renames a row turns red the worlds of this family, whose names come from the
#   template, and the pr-ready ones besides (a row gained or lost fails the fixture of R23, eight
#   rows graded A; a row renamed leaves every round without a name the definition requires). It
#   stays for the name it prints: the definition and the template, side by side.
#
# Declared limits of R62, no probe:
# - base_copies lists `refs/heads/` and reads the upstream off the line for-each-ref marks `*`, the
#   branch checked out: a listing of every ref answers the same, since no remote-tracking ref or tag
#   is ever marked, so the pattern decides nothing (an equivalent degradation, not a missing world).
#   The mark does: another branch tracks origin/stale, and reading any branch's upstream reads it.
# - base_copies empties its four globals on entry, and each verb calls campaign_set once per
#   process: no world reads a value a call before left.
# - The list is read with `IFS=`, and every entry starts with the HANDOFF_DIR load_config makes a
#   literal path, and the kept ones end in `/00-missao.md`: no entry kept starts or ends with a
#   blank, so the trimming `IFS=` turns off has no world. The `-r` has one, the folder whose name
#   carries a backslash.
# - The gone world is asked from the cwd of another repo, whose branches track nothing: asked from
#   the campaign's checkout, a git call that lost its `-C` would read the same repo and answer the
#   same (measured: the ls-tree and the show without `-C` stay green from there).
# - A checkout on a detached HEAD or on a branch with no upstream reads no base, and every world of
#   the other families is one, since their repos have no remote: that answer, the disk alone, is the
#   limit bin/sdd-worker declares on campaign_set, and no probe pins it.
#
# Declared limits of R63 to R66, no probe:
# - tree_primitive guards tree_control, and nothing guards it: dropped alone it changes no answer,
#   since tree_control compares the whole output; dropped together with a looser comparison (the
#   want found among the lines) the four families go green — measured in the sabotage pass of the
#   R13; R67's `ceiling:` reads through it as well, and its tree_primitive call dropped alone is
#   green (the pass of the R14). It is the last line control() and docs_control() have too, and the
#   mutation catalogue, which mutates bin/ alone, never reaches it.
# - Each family measures the phrase that carries a claim, never the sentence around it: a line of
#   the comment above cmd_pr_ready that holds none of the four phrases (its lead, the source of the
#   bar, the reason an item with no owner would be a gate nobody can satisfy) can go and leave
#   `blind:` green, and so can the connecting prose of the other three.
#
# Declared limits of R68, no probe:
# - derived_usage asks for an empty stdout, and no world of its own reaches it: every refusal of
#   allows goes to stderr, by a printf >&2 or by usage(), and a refusal moved to stdout loses its
#   phrase on stderr first, which the same probe reads (the usage itself on stdout is R1's).
# - The mission folders of the probes are made outside every checkout, and a folder inside the
#   campaign's set is never asked for: allows reads the folder where the call points (the limit
#   bin/sdd-worker declares above cmd_allows), so no world tells the two apart.
# - derived_missing reads through tree_primitive too, and its call dropped alone is green (the
#   pass of the R15), the limit of R63 to R66 above.
#
#
# Declared limit of the starter probe of budget_is, no probe:
# - Its config is written by `sed -e "s|<SDD_HOME>|$ROOT|g"`, and a kit path that holds a `|` ends
#   that expression: sed refuses it, the config comes out empty, and the probe goes red on a stop
#   the fixture never set, a wrong failure and never a green one (item 15 of the CodeRabbit triage
#   of PR #414, docs/handoffs/20261117-o-worker-orquestrador/triagem-coderabbit.md). This file
#   builds no kit under such a path, and read_extra_dir_ok (bin/sdd) refuses a `|` in it, so the
#   phases of a kit there read no template either.
#
# Declared limits of R67, no probe:
# - templates/delegation.md also writes the cap left unused and the phase the runner may spend past
#   its own cap, in this repo's OUTPUT_LANG, and this file is English surface (tests/check-lang.sh
#   refuses those phrases here): only the template's `no room — …` line, under its heading, is read.
#   The two claims are read in docs/worker.md and in the comment above cmd_budget. The campaign.md
#   and delegation.md of the kit's own campaign repeat the rule in the same language, unread, and so
#   does the placeholder of budget_campaign_usd: in the template; the sentence of ADR 0022 §8 is
#   unread too (each measured in the sabotage pass of the R14: taken out, every probe green).
# - short and left outside cmd_budget's `local` change no answer: one verb per process, and budget
#   runs once in it. The jq witness of the fixture has no world on this jq, which puts 1.40 less
#   0.10 + 0.20 below 1.10; it stays to name the fixture when a jq does not.
# - The lead of the comment above cmd_budget (its rc line) and the comment inside it, over the
#   cents of the cap, carry no claim the family reads, as in R63 to R66.
#
# The money is measured under a decimal comma: every budget call runs with LC_ALL set to pt_BR when
# this machine has the locale and it is armed (its printf refuses 8.5), so a verb that formats or
# sums outside LC_ALL=C answers wrong here. Declared limit: on a machine without the locale that
# rule goes unmeasured, and the sensor says nothing about it.
#
# Every green line is `  ok    <family>: <assertion>` on stdout, and each family (`usage: `, the
# verbs, `seal: `, `legible: `, `cap: `, `rationale: `, `lot: `, `shown: `, `worktree: `, `pipe: `,
# `zero: `, `pager: `, `sep: `, `committed: `, `range: `, `receipt: `, `narrow: `, `listed: `,
# `spend: `, `cwd: `, `lots: `, `fork: `, `stale: `, `kept: `, `once: `, `criteria: `, `gone: `,
# `stamp: `, `reuse: `, `blind: `, `cut: `, `ceiling: `, `derived: `, `spelling: `, `command: ` and
# `docs: `) prints exactly the assertions the mission plan or the fix increment that opened it names —
# the checkpoint counts them. Inside a mutant (SDD_MUTANT set) fail() ends the sensor at the first red, after printing it;
# the census in check-health.sh holds that clause.
#
# DECLARED LIMIT (D15), moved here from TODO.md (issue #563): the approval probe was red ONCE on a
# `printf: Broken pipe` (2026-12-09) and green on the next run with no change. A false red, never a
# false green. If it returns, isolate how that probe closes its pipe.
#
# Usage: tests/check-worker.sh   (exit 0 = every verb answers what its rule says)
set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKER="$ROOT/bin/sdd-worker"
PROBES=0
fails=0
# The seam, the pager and the mission cap are the fixture's to set: a value exported by whoever runs
# the suite (an `sdd run` launched by the worker exports the cap) would move the clock of every
# probe, lend a pager to a repo that has none, or stand in for a config that is silent on the cap.
unset SDD_WORKER_NOW ON_ESCALATION_CMD BUDGET_MISSION_USD HANDOFF_DIR

# Anti-vacuity: a block that stops being dispatched prints what a clean program prints. One unit of
# PROBES is one assertion outcome, and only pass() and fail() write it.
PROBE_FLOOR=40

pass() { PROBES=$((PROBES + 1)); printf '  ok    %s\n' "$1"; }
fail() { PROBES=$((PROBES + 1))
         printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }

# The box lives one directory below its mktemp, in a directory whose name arms the class of R58: a
# path of the fixture that enters a regex, a JSON string written by printf, a sed script or a glob
# pattern answers wrong here on every run, and not only under a TMPDIR somebody chose. `[ci]` is a
# bracket expression to grep and to a glob, `"` ends a JSON string, `@` ends the s command of every
# sed in this file and `&` is its match; the blank, `*`, `$1` and the trailing backslash are what a
# shell word or an `awk -v` reads (the name is `[ci]q"x @&*$1\`, written with \x22 for the quote).
# The poison is proved ARMED before any probe, by the four operations themselves: a box that one of
# them reads as itself measures nothing of that kind, and the sensor stops with rc 94, naming it.
# Declared limit: a `|` and a newline are not in it. The probes that list calls of the wrong shape
# split each call on `|`, and every reader of the ledger and of a config reads one line at a time.
BOX_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sdd-worker-XXXXXX")"
trap 'rm -rf "$BOX_ROOT"' EXIT
BOX="$BOX_ROOT/"$'[ci]q\x22x @&*$1\\'
mkdir "$BOX" || { printf '  SENSOR-BROKEN  no box under %s\n' "$BOX_ROOT" >&2; exit 94; }
inert=""
grep -qx -- "$BOX" <<< "$BOX" 2> /dev/null && inert="${inert:+$inert, }a regex"
jq -e . <<< "\"$BOX\"" > /dev/null 2>&1 && inert="${inert:+$inert, }a JSON string"
[ "$(sed "s@^.*\$@$BOX@" <<< x 2> /dev/null)" = "$BOX" ] && inert="${inert:+$inert, }a sed script"
# shellcheck disable=SC2053 # the unquoted right side IS the probe: the path read as a glob pattern
[[ "$BOX" == $BOX ]] && inert="${inert:+$inert, }a glob"
read -ra words <<< "$BOX"; [ "${#words[@]}" -gt 1 ] || inert="${inert:+$inert, }one shell word"
[ -z "$inert" ] || { printf '  SENSOR-BROKEN  the box %s reads as itself as %s: the poison is not armed\n' \
  "$BOX" "$inert" >&2; exit 94; }
# The ledger is the fixture's for the whole sensor: no probe ever reads the real one. The one probe
# of the $HOME fallback unsets this in a subshell, with HOME in the box.
export SDD_STATE_DIR="$BOX/state"

# worker_from <stdin-file> <args...> — runs the program with <stdin-file> on stdin, from the cwd
# W_CWD names (the sensor's own when unset); PUBLISHES W_RC, W_OUT and W_ERR. Called, never
# substituted: under `$( )` the three globals would die with the subshell. `worker` is the same with
# no stdin at all, and `answer` writes what the next `worker_from "$BOX/in"` reads.
worker_from() {
  local in="$1"; shift
  W_RC=0
  ( CDPATH='' cd "${W_CWD:-.}" && exec "$WORKER" "$@" ) > "$BOX/out" 2> "$BOX/err" < "$in" || W_RC=$?
  W_OUT="$(cat "$BOX/out")"
  W_ERR="$(cat "$BOX/err")"
}
worker() { worker_from /dev/null "$@"; }
answer() { printf '%s' "$1" > "$BOX/in"; }

# --- the fixture repo ---------------------------------------------------------------------------
# One git repo, the shape every campaign verb reads: the root comes from `git rev-parse
# --show-toplevel`, and .sdd/config.sh carries the two keys the verbs read — the pager is set, so a
# level above assisted is not lowered by its absence. No remote: when a verb needs gh, it is a stub.
REPO="$BOX/repo"
mkdir -p "$REPO/.sdd" "$REPO/docs/campaigns"
git init -q -b main "$REPO"
printf 'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"\n' > "$REPO/.sdd/config.sh"
# Two more repos, the worlds with no pager: one whose config sets ON_ESCALATION_CMD to empty, one
# with no .sdd/config.sh at all.
NOPAGER="$BOX/nopager"; NOCONF="$BOX/noconf"
for r in "$NOPAGER" "$NOCONF"; do mkdir -p "$r/docs/campaigns"; git init -q -b main "$r"; done
mkdir -p "$NOPAGER/.sdd"
printf 'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD=""\n' > "$NOPAGER/.sdd/config.sh"

# campaign <path> <level> <expires> <mission cap> <campaign cap> — a campaign directory,
# docs/campaigns/<path> of the fixture repo, made from the kit's own templates, every placeholder of
# the delegation's frontmatter replaced by a real value, `lots: all`, and `signed:` left as the
# template has it (empty); prints its path. The id written in both files is the last segment of
# <path>, the directory's name, as the contract says: two directories of one campaign are
# `<a>/<id>` and `<b>/<id>`. A cap given as `-` deletes that key's line: a missing ceiling. Only the
# frontmatter (line 2 to the closing ---) is edited, the way the verbs read it.
campaign() {
  local d="$REPO/docs/campaigns/$1" id="${1##*/}"
  mkdir -p "$d"
  sed "2,/^---\$/ s@^campaign: .*@campaign: $id@" "$ROOT/templates/campaign.md" > "$d/campaign.md"
  sed "2,/^---\$/ {
         s@^campaign: .*@campaign: $id@
         s@^level: .*@level: $2@
         s@^lots: .*@lots: all@
         s@^expires: .*@expires: $3@
         s@^budget_mission_usd: .*@budget_mission_usd: $4@
         s@^budget_campaign_usd: .*@budget_campaign_usd: $5@
       }" "$ROOT/templates/delegation.md" > "$d/delegation.md"
  [ "$5" != - ] || sed -i '2,/^---$/ { /^budget_campaign_usd:/d }' "$d/delegation.md"
  printf '%s\n' "$d"
}

# digest_of <campaign> <level> <lots> <expires> <mission cap> <campaign cap> ['<lot> <ceiling>']... —
# the digest the contract defines, computed by the sensor and never by the program: the first 12
# hex of the sha256 of the six lines `key: value`, in this order, then one line
# `ceiling <lot>: <ceiling>` per row of the campaign's lots table, in the order of the queue, each
# line ending in a newline.
digest_of() {
  { printf 'campaign: %s\nlevel: %s\nlots: %s\nexpires: %s\nbudget_mission_usd: %s\nbudget_campaign_usd: %s\n' \
      "${@:1:6}"
    shift 6
    for r in "$@"; do printf 'ceiling %s: %s\n' "${r%% *}" "${r#* }"; done
  } | sha256sum | cut -c1-12
}

# signed_line <delegation> — the frontmatter's signed: line, as written.
signed_line() { sed -n '2,/^---$/ { /^signed:/p }' "$1"; }

# A git first on the PATH that runs nothing: it appends each call to the file GIT_CALLS names, as
# its argument count and then one argument per line, so a call is read back by its words; the call
# whose subcommand GIT_FAILS names leaves rc 1.
mkdir "$BOX/git-stub"
cat > "$BOX/git-stub/git" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$#" "$@" >> "$GIT_CALLS"
[ "${GIT_FAILS:-}" != "$1" ] || exit 1
EOF
chmod +x "$BOX/git-stub/git"

# commit_calls <stdout> [<failing subcommand>] — RUNS the command after `— commit it: ` on the first
# line of <stdout> that starts with `signed `, in a shell of its own under the git above, and prints
# what that git received. A line with no such command runs nothing and prints nothing.
commit_calls() {
  local line cmd
  line="$(grep '^signed ' <<< "$1")"; line="${line%%$'\n'*}"
  cmd="${line#* — commit it: }"
  : > "$BOX/git-calls"
  [ "$cmd" = "$line" ] \
    || ( PATH="$BOX/git-stub:$PATH" GIT_CALLS="$BOX/git-calls" GIT_FAILS="${2:-}" bash -c "$cmd" ) \
      > /dev/null 2>&1 < /dev/null
  cat "$BOX/git-calls"
}

# --- R1: usage ----------------------------------------------------------------------------------
# Both worlds, and three terms each: the rc alone is shared with every refusal a verb will have, the
# usage text is what tells this branch apart, and an empty stdout keeps the usage off the channel a
# caller parses as the answer.
got=""
worker;            [ "$W_RC" = 2 ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR" && [ -z "$W_OUT" ] \
  || got="no verb: rc $W_RC, stderr '${W_ERR%%$'\n'*}', stdout '${W_OUT%%$'\n'*}'"
worker frobnicate; [ "$W_RC" = 2 ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR" && [ -z "$W_OUT" ] \
  || got="${got:+$got; }unknown verb: rc $W_RC, stderr '${W_ERR%%$'\n'*}', stdout '${W_OUT%%$'\n'*}'"
if [ -z "$got" ]; then
  pass 'usage: no verb and an unknown verb print the usage and leave rc 2'
else
  fail 'usage: no verb and an unknown verb print the usage and leave rc 2' \
    'rc 2, the usage on stderr, nothing on stdout' "$got"
fi

# --- R2: delegate signs on a yes ----------------------------------------------------------------
# Five terms: rc 0; the signed: line has the instant-and-digest shape; the digest is the one the
# sensor computes from the six values and the two ceilings of the template's lots table, L1 with
# none and L2 at plan (a program that hashed a constant, fewer keys or no ceiling differs);
# the instant lies between two readings of the clock taken around the call; and the file minus its
# signed: line is byte for byte what it was. The stdout echoes the grant and says how to commit it.
got=""
d="$(campaign c-yes pr '2099-12-31 23:59' 25 200.50)"
cp "$d/delegation.md" "$BOX/c-yes.before"
answer $'y\n'
t0="$(date '+%Y-%m-%d %H:%M')"
worker_from "$BOX/in" delegate "$d"
t1="$(date '+%Y-%m-%d %H:%M')"
line="$(signed_line "$d/delegation.md")"
want="$(digest_of c-yes pr all '2099-12-31 23:59' 25 200.50 'L1 -' 'L2 plan')"
stamp="${line#signed: }"; stamp="${stamp% *}"
[ "$W_RC" = 0 ] || got="rc $W_RC (stdout '${W_OUT##*$'\n'}')"
[[ "$line" =~ ^signed:\ [0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}\ [0-9a-f]{12}$ ]] \
  || got="${got:+$got; }signed line '$line'"
[ "${line##* }" = "$want" ] \
  || got="${got:+$got; }digest '${line##* }', the six keys and the two ceilings give '$want'"
{ [ "${stamp//[!0-9]/}" -ge "${t0//[!0-9]/}" ] 2>/dev/null \
    && [ "${stamp//[!0-9]/}" -le "${t1//[!0-9]/}" ]; } \
  || got="${got:+$got; }instant '$stamp' is not between $t0 and $t1"
cmp -s <(sed '/^signed:/d' "$BOX/c-yes.before") <(sed '/^signed:/d' "$d/delegation.md") \
  || got="${got:+$got; }a line other than signed: changed"
grep -qx 'level: pr' <<< "$W_OUT" && grep -qx 'budget_campaign_usd: 200.50' <<< "$W_OUT" \
  || got="${got:+$got; }the grant was not echoed on stdout"
# The commit line is a command the owner pastes (R59): its head is compared as text, since it
# carries the box's path, which a regex reads as a bracket expression (R58), and its command is RUN,
# under the git above. The box's blank, quote, `$1` and backslash leave a raw path as no command
# (a syntax error, nothing run) or as more than one word, so `git add` has to receive the path as
# one argument, `git commit` the message whole, and nothing else may run (a `&& git push`
# appended is a third call).
line="$(grep '^signed ' <<< "$W_OUT")"
[[ "$line" == "signed $d/delegation.md — commit it: "* ]] || got="${got:+$got; }no commit line on stdout"
# W_OUT is read by $( ), which drops the last newline: the file says whether the line ends in one,
# or the owner's prompt is glued to the command he copies.
[ -z "$(tail -c 1 "$BOX/out")" ] || got="${got:+$got; }the commit line does not end in a newline"
calls="$(commit_calls "$W_OUT")"
want_calls="$(printf '%s\n' 2 add "$d/delegation.md" 3 commit -m 'chore(campaign): sign the delegation of c-yes')"
[ "$calls" = "$want_calls" ] \
  || got="${got:+$got; }the commit line ran as git calls '${calls//$'\n'/|}' (want '${want_calls//$'\n'/|}')"
# An add that fails commits nothing: the second call waits on the first.
calls="$(commit_calls "$W_OUT" add)"
[ "$calls" = "${want_calls%%$'\n'3*}" ] \
  || got="${got:+$got; }with git add failing, the commit line ran '${calls//$'\n'/|}' (want the add alone)"
grep -qF 'Sign this delegation? [y/N]' <<< "$W_ERR" || got="${got:+$got; }the question was not asked"
# The id is a directory's name, so it can carry what the box carries: here an apostrophe, a quote, a
# blank and `$1`, which a raw id in the message would end, open or expand (R59).
d="$(campaign "c-id 'q\"\$1" pr '2099-12-31 23:59' 25 200.50)"
answer $'y\n'
worker_from "$BOX/in" delegate "$d"
calls="$(commit_calls "$W_OUT")"
want_calls="$(printf '%s\n' 2 add "$d/delegation.md" 3 commit -m "chore(campaign): sign the delegation of c-id 'q\"\$1")"
{ [ "$W_RC" = 0 ] && [ "$calls" = "$want_calls" ]; } \
  || got="${got:+$got; }an id of 'c-id 'q\"\$1': rc $W_RC, git calls '${calls//$'\n'/|}' (want rc 0 and '${want_calls//$'\n'/|}')"
if [ -z "$got" ]; then
  pass 'delegate: an answer of y signs with a digest of the other fields'
else
  fail 'delegate: an answer of y signs with a digest of the other fields' \
    "rc 0 and 'signed: <instant> $want' as the only changed line" "$got"
fi

# --- R3: no character on stdin ------------------------------------------------------------------
# The rc is the term that tells this branch apart (0 is a no, 1 a refusal); the file byte for byte
# unchanged and no `signed ` line on stdout are what "writes nothing" means.
got=""
d="$(campaign c-silent merge '2099-12-31 23:59' 25 200)"
cp "$d/delegation.md" "$BOX/c-silent.before"
worker delegate "$d"
[ "$W_RC" = 66 ] || got="rc $W_RC"
cmp -s "$BOX/c-silent.before" "$d/delegation.md" || got="${got:+$got; }the file changed: '$(signed_line "$d/delegation.md")'"
grep -q '^signed ' <<< "$W_OUT" && got="${got:+$got; }stdout says signed"
grep -q '^not signed — ' <<< "$W_OUT" || got="${got:+$got; }stdout gives no reason"
if [ -z "$got" ]; then
  pass 'delegate: no answer on stdin leaves rc 66 and writes nothing'
else
  fail 'delegate: no answer on stdin leaves rc 66 and writes nothing' \
    'rc 66, the file unchanged, a not signed reason' "$got"
fi

# --- R4: what signs nothing ---------------------------------------------------------------------
# Seven worlds. The no gets an n; the refusals get a YES, so that only the refusal stands
# between them and a signature. Each: the file unchanged, the reason that names its own branch, and
# the rc of that branch — 0 for the answer, 1 for the refusals, which are also never asked.
got=""
# refused <id> <rc> <reason prefix> — appends to got what the last delegate did wrong.
refused() {
  [ "$W_RC" = "$2" ] || got="${got:+$got; }$1: rc $W_RC"
  cmp -s "$BOX/$1.before" "$REPO/docs/campaigns/$1/delegation.md" \
    || got="${got:+$got; }$1: the file changed"
  grep -q "^not signed — $3" <<< "$W_OUT" || got="${got:+$got; }$1: no '$3' reason (stdout '${W_OUT##*$'\n'}')"
}
# Three more worlds are folded in, one per legibility rule that no world above reaches alone: an
# empty `lots:` (only "present and not empty" refuses it — an empty ceiling, level or instant also
# fails its own pattern), an instant that is not one (without its pattern, `expired` errors on the
# arithmetic, reads "not expired" and signs), and a ceiling that is not a number.
for w in 'c-no|pr|2099-12-31 23:59|25|200|n' 'c-expired|pr|2020-01-01 00:00|25|200|y' \
         'c-badlevel|everything|2099-12-31 23:59|25|200|y' 'c-nocap|pr|2099-12-31 23:59|25|-|y' \
         'c-nolots|pr|2099-12-31 23:59|25|200|y' 'c-badinstant|pr|next week|25|200|y' \
         'c-badcap|pr|2099-12-31 23:59|ten|200|y'; do
  IFS='|' read -r id lv ex m c a <<< "$w"
  d="$(campaign "$id" "$lv" "$ex" "$m" "$c")"
  [ "$id" != c-nolots ] || sed -i '2,/^---$/ s@^lots: .*@lots:@' "$d/delegation.md"
  cp "$d/delegation.md" "$BOX/$id.before"
  answer "$a"$'\n'
  worker_from "$BOX/in" delegate "$d"
  case "$id" in
    c-no) refused "$id" 0 'the answer was not y' ;;
    c-expired) refused "$id" 1 'expired' ;;
    # The clock (R36) refuses `next week` too, so only the pattern's own reason tells it apart.
    c-badinstant) refused "$id" 1 "illegible: expires 'next week' is not YYYY-MM-DD HH:MM" ;;
    *) refused "$id" 1 'illegible' ;;
  esac
  [ "$id" = c-no ] || ! grep -qF 'Sign this delegation?' <<< "$W_ERR" \
    || got="${got:+$got; }$id: the question was asked"
done
if [ -z "$got" ]; then
  pass 'delegate: n, an expired instant, an undefined level and a missing ceiling sign nothing'
else
  fail 'delegate: n, an expired instant, an undefined level and a missing ceiling sign nothing' \
    'each file unchanged, with its own reason and rc' "$got"
fi

# --- level: the fixtures ------------------------------------------------------------------------
# sign <dir> — the delegation of <dir> signed through the program's own delegate, a y on stdin,
# never with a digest written here: a probe built on a file the program did not sign would measure
# the sensor's idea of a signature. When it did not sign, it says so in got, and the probe that
# called it goes red on that instead of measuring an unsigned file.
sign() {
  answer $'y\n'
  worker_from "$BOX/in" delegate "$1"
  [ "$W_RC" = 0 ] && [[ "$(signed_line "$1/delegation.md")" =~ ^signed:\ [0-9] ]] \
    || got="${got:+$got; }fixture ${1##*/} did not sign: rc $W_RC, '${W_OUT##*$'\n'}'"
}

# level_is <label> <want> <args...> — runs level <args...>; appends to got unless it left rc 0 and
# exactly one line on stdout that starts with <want> (a literal, never a pattern).
level_is() {
  local label="$1" want="$2"; shift 2
  worker level "$@"
  [ "$W_RC" = 0 ] && [[ "$W_OUT" != *$'\n'* ]] && [[ "$W_OUT" == "$want"* ]] \
    || got="${got:+$got; }$label: rc $W_RC, '$W_OUT' (want '$want…')"
}

# set_lots <campaign.md> <lot:ceiling>... — the rows of the template's lots table replaced by one
# row per argument, under the template's own header and separator. Says so in got when the rows did
# not land, so a probe never measures the template's two placeholder rows by accident.
set_lots() {
  local f="$1" r rows=""; shift
  for r in "$@"; do rows="$rows| ${r%%:*} | lote ${r%%:*} | ${r#*:} | 1 |\\n"; done
  awk -v rows="$rows" '/^\| L[0-9]/ { next } { print } /^\|---\|---\|---\|---\|$/ { printf "%s", rows }' \
    "$f" > "$f.new" && mv "$f.new" "$f"
  [ "$(grep -c '^| L[0-9]' "$f")" = "$#" ] || got="${got:+$got; }fixture $f: the lots rows did not land"
}

FAR='2099-12-31 23:59'

# --- R5: each of the five answers its own level -------------------------------------------------
# Five worlds, one per level, each signed and asked with the real clock: a program that answered a
# constant, or the ladder's top, matches one world at most. Each is asked from the cwd of the repo
# with no pager, so a program that read the pager from the cwd instead of the campaign's repo would
# answer assisted for four of them.
got=""
for lv in assisted pr plan merge full; do
  d="$(campaign "l-$lv" "$lv" "$FAR" 25 200)"
  sign "$d"
  W_CWD="$NOPAGER" level_is "$lv" "level $lv — signed until $FAR" "$d"
done
if [ -z "$got" ]; then
  pass 'level: a signed delegation answers its own level, for each of the five'
else
  fail 'level: a signed delegation answers its own level, for each of the five' \
    "level <the signed one> — signed until $FAR, for each" "$got"
fi

# --- R6: absent, illegible, unsigned, expired ---------------------------------------------------
# Each world answers assisted with its own reason — the reason is what tells the four branches
# apart, since every one of them is assisted. Two of them are siblings measured with them: a
# directory that is not there is a usage error (rc 2, nothing on stdout), never an answer about a
# campaign, and the illegible world is the template itself, placeholders and all.
# Expiry is measured on both sides of the SDD_WORKER_NOW seam. Forward: a delegation signed until
# FAR is expired at a seam one minute later and at a seam equal to FAR (the instant itself is not
# after it). Backward: a delegation signed under a clock stubbed into 2020 (a `date` on PATH that
# answers that one format and hands every other call to the real one), expiring in 2020, is
# expired under the real clock — and stays expired under a seam that names an instant before its
# expiry: the seam moves time forward and never brings a delegation back.
got=""
mkdir -p "$REPO/docs/campaigns/l-absent"
level_is absent 'level assisted — no delegation' "$REPO/docs/campaigns/l-absent"
worker level "$REPO/docs/campaigns/l-nowhere"
{ [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR"; } \
  || got="${got:+$got; }no directory: rc $W_RC, stdout '$W_OUT'"
mkdir -p "$REPO/docs/campaigns/l-template"
cp "$ROOT/templates/delegation.md" "$REPO/docs/campaigns/l-template/delegation.md"
level_is template 'level assisted — illegible: ' "$REPO/docs/campaigns/l-template"
d="$(campaign l-unsigned merge "$FAR" 25 200)"
level_is unsigned 'level assisted — unsigned' "$d"
d="$(campaign l-expiring merge "$FAR" 25 200)"
sign "$d"
level_is 'before the seam' "level merge — signed until $FAR" "$d"
SDD_WORKER_NOW='2100-01-01 00:00' level_is 'seam after' 'level assisted — expired: ' "$d"
SDD_WORKER_NOW="$FAR" level_is 'seam at the instant' 'level assisted — expired: ' "$d"
mkdir -p "$BOX/past"
printf '#!/bin/sh\n[ "$1" = "+%%Y-%%m-%%d %%H:%%M" ] && [ "$#" = 1 ] && { echo "2020-01-01 00:00"; exit 0; }\nexec %s "$@"\n' \
  "$(command -v date)" > "$BOX/past/date"
chmod +x "$BOX/past/date"
d="$(campaign l-past merge '2020-06-01 00:00' 25 200)"
PATH="$BOX/past:$PATH" sign "$d"
level_is 'signed in 2020' 'level assisted — expired: ' "$d"
SDD_WORKER_NOW='2020-03-01 00:00' level_is 'seam before the expiry' 'level assisted — expired: ' "$d"
if [ -z "$got" ]; then
  pass 'level: absent, illegible, unsigned and expired each answer assisted and say why'
else
  fail 'level: absent, illegible, unsigned and expired each answer assisted and say why' \
    'assisted, with the reason of each branch' "$got"
fi

# --- R7: edited after signing -------------------------------------------------------------------
# One signed file per edit, each first witnessed at its signed level, so the assisted that follows
# is the edit's and nothing else's: the level raised, the lots widened, a ceiling raised, and the
# digest itself rewritten. The body is the counter-world: only the frontmatter is read, so a line
# of prose added below it leaves the level standing — a digest of the whole file would not.
got=""
for w in 'l-edit-level|s@^level: merge$@level: full@' 'l-edit-lots|s@^lots: all$@lots: L1@' \
         'l-edit-cap|s@^budget_campaign_usd: 200$@budget_campaign_usd: 2000@' \
         'l-edit-digest|s@^\(signed: .*\)[0-9a-f]$@\1x@'; do
  id="${w%%|*}"
  d="$(campaign "$id" merge "$FAR" 25 200)"
  sign "$d"
  level_is "$id before" "level merge — signed until $FAR" "$d"
  cp "$d/delegation.md" "$BOX/$id.signed"
  sed -i "2,/^---\$/ ${w#*|}" "$d/delegation.md"
  cmp -s "$BOX/$id.signed" "$d/delegation.md" && got="${got:+$got; }fixture $id: the edit changed nothing"
  level_is "$id after" 'level assisted — edited after signing' "$d"
done
d="$(campaign l-edit-body merge "$FAR" 25 200)"
sign "$d"
printf '\nA line of prose added below the frontmatter after the signature.\n' >> "$d/delegation.md"
level_is 'body edited' "level merge — signed until $FAR" "$d"
if [ -z "$got" ]; then
  pass 'level: a delegation edited after signing answers assisted'
else
  fail 'level: a delegation edited after signing answers assisted' \
    'assisted — edited after signing for each frontmatter edit, the level for a body edit' "$got"
fi

# --- R8: a name outside the ladder --------------------------------------------------------------
# Near misses of a level, each in the level: key of an otherwise legible delegation: a capital, a
# prefix, a word past the top, two levels in one value, and a glob. Each is illegible (the reason
# says so — unsigned would mean the ladder let it through, since none of them can be signed). A
# match by substring of the ladder, by prefix or by pattern passes at least one of them. The same
# rule holds for the lot's Ceiling cell: a ceiling that is not a level caps the lot at assisted,
# never reads as no ceiling.
got=""
for lv in Merge mer fullest 'pr plan' '*'; do
  d="$(campaign "l-name-${#lv}-${lv//[^a-zA-Z]/}" "$lv" "$FAR" 25 200)"
  level_is "level '$lv'" 'level assisted — illegible: level ' "$d"
done
d="$(campaign l-badceiling merge "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:Plan' 'L2:*'
sign "$d"
level_is 'ceiling Plan' 'level assisted — capped by the lot' "$d" --lot L1
level_is 'ceiling *' 'level assisted — capped by the lot' "$d" --lot L2
if [ -z "$got" ]; then
  pass 'level: a name outside the ladder is not a level'
else
  fail 'level: a name outside the ladder is not a level' \
    'assisted — illegible for each level, assisted for each ceiling' "$got"
fi

# --- R9: no pager -------------------------------------------------------------------------------
# One signed delegation, three repos: the fixture repo (pager set), NOPAGER and NOCONF. The same
# file — copied, signature and all — answers merge in the first and assisted with "no pager" in the
# other two: the difference is the config and nothing else. Each is asked from the cwd of a repo with the opposite
# answer, so a program that read the cwd's config instead of the campaign's answers the other
# side. A signed assisted, in the repo with no pager, answers its own level: the rule is about the
# levels that act alone, and assisted acts on nothing. The repo with no config is asked once more
# under a caller that exports a pager: `sdd run` does not run without the file, so the caller's
# value lends nothing, and the reader answers empty there instead of reading the environment.
got=""
d="$(campaign l-pager merge "$FAR" 25 200)"
sign "$d"
cp -a "$d" "$NOPAGER/docs/campaigns/"; cp -a "$d" "$NOCONF/docs/campaigns/"
W_CWD="$NOPAGER" level_is 'pager set' "level merge — signed until $FAR" "$d"
W_CWD="$REPO" level_is 'pager empty' 'level assisted — no pager' "$NOPAGER/docs/campaigns/l-pager"
W_CWD="$REPO" level_is 'no config' 'level assisted — no pager' "$NOCONF/docs/campaigns/l-pager"
( export ON_ESCALATION_CMD=true
  W_CWD="$REPO" level_is 'no config, a pager exported' 'level assisted — no pager' \
    "$NOCONF/docs/campaigns/l-pager"
  printf '%s' "$got" > "$BOX/got" )
got="$(cat "$BOX/got")"
d="$(campaign l-pager-assisted assisted "$FAR" 25 200)"
sign "$d"
cp -a "$d" "$NOPAGER/docs/campaigns/"
W_CWD="$REPO" level_is 'assisted, no pager' "level assisted — signed until $FAR" \
  "$NOPAGER/docs/campaigns/l-pager-assisted"
if [ -z "$got" ]; then
  pass 'level: above assisted with no pager answers assisted'
else
  fail 'level: above assisted with no pager answers assisted' \
    'merge where the pager is set, assisted — no pager where it is not' "$got"
fi

# --- R10: the lot ------------------------------------------------------------------------------
# A merge delegation over a table of five lots: no ceiling, plan, full, pr, and L11 with none.
# Signed for all lots: the plan and pr ceilings lower it, the full ceiling does not raise it, and a
# lot the table has no row for is not covered. Signed for `L11 L3` only: L1 (a prefix of L11) and L2
# are not covered, L11 and L3 are. A --lot with no lot, or an empty one, is a usage error and never
# the uncapped level.
got=""
for id in l-lots l-some; do
  d="$(campaign "$id" merge "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-' 'L2:plan' 'L3:full' 'L4:pr' 'L11:-'
  [ "$id" = l-lots ] || sed -i '2,/^---$/ s@^lots: .*@lots: L11 L3@' "$d/delegation.md"
  sign "$d"
done
d="$REPO/docs/campaigns/l-lots"
level_is 'all, L1' "level merge — signed until $FAR" "$d" --lot L1
level_is 'all, L2' 'level plan — capped by the lot' "$d" --lot L2
level_is 'all, L3' "level merge — signed until $FAR" "$d" --lot L3
level_is 'all, L4' 'level pr — capped by the lot' "$d" --lot L4
level_is 'all, L9' 'level assisted — lot not covered' "$d" --lot L9
d="$REPO/docs/campaigns/l-some"
level_is 'some, L1' 'level assisted — lot not covered' "$d" --lot L1
level_is 'some, L2' 'level assisted — lot not covered' "$d" --lot L2
level_is 'some, L11' "level merge — signed until $FAR" "$d" --lot L11
level_is 'some, L3' "level merge — signed until $FAR" "$d" --lot L3
for args in '--lot' '--lot|' '--lit|L2'; do
  IFS='|' read -ra a <<< "$args"
  [ "$args" != '--lot|' ] || a=(--lot '')
  worker level "$d" "${a[@]}"
  { [ "$W_RC" = 2 ] && [ -z "$W_OUT" ]; } || got="${got:+$got; }level ${a[*]}: rc $W_RC, stdout '$W_OUT'"
done
if [ -z "$got" ]; then
  pass 'level: the lot ceiling lowers the level and never raises it, and an uncovered lot is assisted'
else
  fail 'level: the lot ceiling lowers the level and never raises it, and an uncovered lot is assisted' \
    'the lower of the signed level and the ceiling, assisted where the lot is not covered' "$got"
fi

# --- missions: the fixtures ---------------------------------------------------------------------
H=docs/handoffs

# lot_mission <checkout> <id> <campaign> <lot> <branch> <approval> — a mission folder of <campaign>
# and <lot> under the checkout's docs/handoffs, made from the kit's own template; an <approval> of
# `-` leaves aprovacao: empty and `=` keeps the template's placeholder. Only the frontmatter is
# edited, so a template whose lot: or branch: key moved leaves its placeholder and the probe that
# finds the mission goes red.
lot_mission() {
  local ap="$6"
  [ "$ap" != - ] || ap=""
  mkdir -p "$1/$H/$2"
  sed "2,/^---\$/ {
         s@^missao: .*@missao: $2@
         s@^campaign: .*@campaign: $3@
         s@^lot: .*@lot: $4@
         s@^branch: .*@branch: $5@
       }" "$ROOT/templates/missao.md" > "$1/$H/$2/00-missao.md"
  [ "$ap" = = ] || sed -i "2,/^---\$/ s@^aprovacao: .*@aprovacao: $ap@" "$1/$H/$2/00-missao.md"
}

# act_mission <campaign-dir> <lot> — the folder of a mission of the campaign of <campaign-dir> (the
# last segment of its path, its id) on <lot>, made by lot_mission under $BOX/acts: outside every
# checkout of the fixture, so no budget and no next of any campaign finds it. A choice, not a need
# of today's probes (measured in the sabotage pass of the R15: made inside the fixture repo, every
# probe stays green): it keeps a later world of budget or next over the same campaigns from counting
# them. Prints its path. An act on a mission is asked with --mission, and its
# lot is the lot: of that folder (R68).
act_mission() {
  local id="${1%/}"
  id="${id##*/}"
  lot_mission "$BOX/acts" "$id-$2" "$id" "$2" '' -
  printf '%s\n' "$BOX/acts/$H/$id-$2"
}

# act_args <act> <lot> <mission-dir> — PUBLISHES ACT_ARGS, what follows the campaign in an allows call
# of <act>: `plan --lot <lot>`, since a plan comes before its mission, and `<act> --mission
# <mission-dir>` for every other act, which is on a mission that exists. The split is kept HERE and
# never read from the program (R68). Called, never substituted: the array would die in a subshell.
act_args() {
  if [ "$1" = plan ]; then ACT_ARGS=("$1" --lot "$2"); else ACT_ARGS=("$1" --mission "$3"); fi
}

# --- allows: the fixtures -----------------------------------------------------------------------
# The table of acts as the mission plan writes it, kept HERE and never read from the program: one
# row per act, the lowest level that grants it, then one letter per level of the ladder in order
# (assisted pr plan merge full), y where the act is allowed. A program whose table moved one act,
# or that compared the ranks the wrong way round, differs in at least one cell.
LEVELS=(assisted pr plan merge full)
ACT_TABLE=('run pr nyyyy' 'pr pr nyyyy' 'review pr nyyyy' 'plan plan nnyyy'
           'merge merge nnnyy' 'postmerge merge nnnyy' 'approve full nnnny')

# allows_is <label> <rc> <want> <args...> — runs allows <args...>; appends to got unless it left
# <rc> and exactly one line on stdout — equal to <want> when <rc> is 0 (the allowed line is whole),
# starting with <want> otherwise (the ask line ends in the level's reason). <want> is a literal,
# never a pattern.
allows_is() {
  local label="$1" rc="$2" want="$3"; shift 3
  worker allows "$@"
  if [ "$W_RC" = "$rc" ] && [[ "$W_OUT" != *$'\n'* ]] \
     && { [[ "$rc" = 0 && "$W_OUT" == "$want" ]] || [[ "$rc" != 0 && "$W_OUT" == "$want"* ]]; }; then
    return 0
  fi
  got="${got:+$got; }$label: rc $W_RC, '$W_OUT' (want rc $rc, '$want')"
}

# --- R11: five levels by seven acts -------------------------------------------------------------
# Every cell asked of a delegation signed at its level, in a repo with a pager, on L1 (the
# template's lot with no ceiling) — plan by --lot L1, every other act by --mission of a mission of
# L1 (act_args, R68) — and counted: the count is the witness that the 35 cells were asked, since a
# loop that asked none leaves got empty.
got=""; cells=0
for i in "${!LEVELS[@]}"; do
  lv="${LEVELS[$i]}"
  d="$(campaign "a-$lv" "$lv" "$FAR" 25 200)"
  sign "$d"
  m="$(act_mission "$d" L1)"
  for row in "${ACT_TABLE[@]}"; do
    read -r act floor yes <<< "$row"
    before="$got"
    act_args "$act" L1 "$m"
    if [ "${yes:$i:1}" = y ]; then
      allows_is "$lv/$act" 0 "allowed $act at $lv" "$d" "${ACT_ARGS[@]}"
    else
      allows_is "$lv/$act" 1 "ask $act needs $floor, effective $lv — signed until $FAR" "$d" "${ACT_ARGS[@]}"
    fi
    [ "$got" != "$before" ] || cells=$((cells + 1))
  done
done
[ "$cells" = 35 ] || got="${got:+$got; }$cells of 35 cells answered the table"
if [ -z "$got" ]; then
  pass 'allows: the five levels by the seven acts answer the table, 35 of 35'
else
  fail 'allows: the five levels by the seven acts answer the table, 35 of 35' \
    'allowed where the table says y, ask with the floor where it says n' "$got"
fi

# --- R12: a word that is not an act -------------------------------------------------------------
# Asked of the full delegation on L1, where every act of the table is allowed: a word read as any
# act, or as any level, is allowed there, so rc 2 and an empty stdout are what tell the refusal apart, and
# the stderr names the word. The near misses: an unknown word, a capital, a prefix, two acts in one
# argument, a glob, a level's name, an entry of the table as the program may write it, and nothing.
# The calls of the wrong shape ride along: no act, a --lot with no lot, a misspelt flag, and a
# directory that is not there — asked with the flag its act takes (R68), so the directory is what
# refuses it.
got=""
d="$REPO/docs/campaigns/a-full"
m="$(act_mission "$REPO/docs/campaigns/a-nowhere" L1)"
for act in frobnicate Merge merg 'run pr' '*' assisted 'run:pr' ''; do
  worker allows "$d" "$act" --lot L1
  { [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -qF "'$act' is not an act" <<< "$W_ERR" \
      && grep -q '^usage: sdd-worker ' <<< "$W_ERR"; } \
    || got="${got:+$got; }act '$act': rc $W_RC, stdout '$W_OUT', stderr '${W_ERR%%$'\n'*}'"
done
for args in "$d" "$d|run|--lot" "$d|run|--lit|L1" "$REPO/docs/campaigns/a-nowhere|plan|--lot|L1" \
            "$REPO/docs/campaigns/a-nowhere|run|--mission|$m"; do
  IFS='|' read -ra a <<< "$args"
  worker allows "${a[@]}"
  { [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR"; } \
    || got="${got:+$got; }allows ${a[*]}: rc $W_RC, stdout '$W_OUT'"
done
if [ -z "$got" ]; then
  pass 'allows: an act outside the table leaves rc 2 and is never allowed'
else
  fail 'allows: an act outside the table leaves rc 2 and is never allowed' \
    "rc 2, nothing on stdout, the word named on stderr" "$got"
fi

# --- R13: a delegation that does not hold -------------------------------------------------------
# Six worlds, each signed (where it is signed at all) at full, so that only the break stands
# between the act and an allow: absent, the template, unsigned, expired (a seam one minute past
# FAR), edited after signing (lots narrowed), and no pager (the same signed file copied to
# the repo whose config sets none). The three signed ones are first witnessed allowing approve. Each
# world asks for each of the seven acts, effective assisted, with its own reason — plan by --lot L1,
# the others by --mission of a mission of L1 of that campaign (act_args) — and the count is the
# witness that the 42 were asked.
got=""; asks=0
mkdir -p "$REPO/docs/campaigns/a-absent" "$REPO/docs/campaigns/a-template"
cp "$ROOT/templates/delegation.md" "$REPO/docs/campaigns/a-template/delegation.md"
campaign a-unsigned full "$FAR" 25 200 > /dev/null
for id in a-expiring a-edited a-pager; do
  d="$(campaign "$id" full "$FAR" 25 200)"
  sign "$d"
  allows_is "$id before" 0 'allowed approve at full' "$d" approve --mission "$(act_mission "$d" L1)"
done
sed -i '2,/^---$/ s@^lots: all$@lots: L1@' "$REPO/docs/campaigns/a-edited/delegation.md"
cp -a "$REPO/docs/campaigns/a-pager" "$NOPAGER/docs/campaigns/"
for w in "a-absent||no delegation" "a-template||illegible: " "a-unsigned||unsigned" \
         "a-expiring|2100-01-01 00:00|expired: " "a-edited||edited after signing" \
         "$NOPAGER/docs/campaigns/a-pager||no pager"; do
  IFS='|' read -r id seam why <<< "$w"
  if [[ "$id" == /* ]]; then d="$id"; else d="$REPO/docs/campaigns/$id"; fi
  m="$(act_mission "$d" L1)"
  for row in "${ACT_TABLE[@]}"; do
    read -r act floor _ <<< "$row"
    before="$got"
    act_args "$act" L1 "$m"
    SDD_WORKER_NOW="$seam" allows_is "${id##*/}/$act" 1 \
      "ask $act needs $floor, effective assisted — $why" "$d" "${ACT_ARGS[@]}"
    [ "$got" != "$before" ] || asks=$((asks + 1))
  done
done
[ "$asks" = 42 ] || got="${got:+$got; }$asks of 42 acts asked the owner"
if [ -z "$got" ]; then
  pass 'allows: a broken delegation asks the owner for every act'
else
  fail 'allows: a broken delegation asks the owner for every act' \
    'ask <act> needs <floor>, effective assisted — <the reason of the break>, for each' "$got"
fi

# --- R14: the lot's ceiling is the act's --------------------------------------------------------
# A full delegation over three lots: no ceiling, merge, full. On L1 and L3 approve is allowed at
# full — the witness that the delegation grants it; on L2 it is asked, and merge is
# allowed there at merge, so the cap is the lot's ceiling and not a refusal of the lot. A lot the
# table has no row for asks too. Each act is asked on a mission of its lot (act_mission, R68).
got=""
d="$(campaign a-lots full "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:merge' 'L3:full'
sign "$d"
allows_is 'L1, no ceiling' 0 'allowed approve at full' "$d" approve --mission "$(act_mission "$d" L1)"
allows_is 'L3, ceiling full' 0 'allowed approve at full' "$d" approve --mission "$(act_mission "$d" L3)"
allows_is 'L2, approve' 1 'ask approve needs full, effective merge — capped by the lot' "$d" approve --mission "$(act_mission "$d" L2)"
allows_is 'L2, merge' 0 'allowed merge at merge' "$d" merge --mission "$(act_mission "$d" L2)"
allows_is 'L9, no row' 1 'ask approve needs full, effective assisted — lot not covered' "$d" approve --mission "$(act_mission "$d" L9)"
if [ -z "$got" ]; then
  pass 'allows: the lot ceiling stops approve on a capped lot under full'
else
  fail 'allows: the lot ceiling stops approve on a capped lot under full' \
    'approve asked on the lot capped at merge, allowed where the lot is not capped' "$got"
fi

# --- R34: the seal covers the lot ceilings ------------------------------------------------------
# A lot's ceiling is what keeps its approval from being delegated (the L6a to L6k of the kit's
# campaign are capped at plan), and it lives in campaign.md, beside the file the owner signs. Three full
# delegations over L1 (no ceiling) and L6 (plan), each signed by the program and first witnessed
# capping L6 at plan, so what follows is the edit's and nothing else's: L6's ceiling replaced by
# `-`, and a row L7 added under `lots: all` (a lot the owner never saw), each answer assisted,
# edited after signing, for the delegation and for that lot, and allows asks approve and merge on
# it. The counter-world rewrites L1's title and count and strikes an item, which the campaign does
# as it goes: the level stands, and L6 is still capped. The delegate shows each ceiling it signs on
# a line of its own, and the digest it writes is the one the sensor computes from the six values
# and the two ceilings — a world the template's two rows (R2) do not reach alone.
got=""
for w in 's-lift|s/^| L6 | lote L6 | plan | 1 |$/| L6 | lote L6 | - | 1 |/' \
         's-add|/^| L6 | lote L6 | plan | 1 |$/a | L7 | lote L7 | - | 1 |' \
         's-strike|s/^| L1 | lote L1 | - | 1 |$/| L1 | renamed | - | 3 |/; 0,/^- \[ \] /s//- [x] /'; do
  id="${w%%|*}"
  d="$(campaign "$id" full "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-' 'L6:plan'
  sign "$d"
  { grep -qx 'ceiling L1: -' <<< "$W_OUT" && grep -qx 'ceiling L6: plan' <<< "$W_OUT"; } \
    || got="${got:+$got; }$id: the delegate did not show the ceilings it signs"
  line="$(signed_line "$d/delegation.md")"
  want="$(digest_of "$id" full all "$FAR" 25 200 'L1 -' 'L6 plan')"
  [ "${line##* }" = "$want" ] \
    || got="${got:+$got; }$id: digest '${line##* }', the six keys and the two ceilings give '$want'"
  level_is "$id before" 'level plan — capped by the lot' "$d" --lot L6
  cp "$d/campaign.md" "$BOX/$id.campaign"
  sed -i "${w#*|}" "$d/campaign.md"
  cmp -s "$BOX/$id.campaign" "$d/campaign.md" && got="${got:+$got; }fixture $id: the edit changed nothing"
  if [ "$id" = s-strike ]; then
    { grep -q '^- \[x\] ' "$d/campaign.md" && grep -qx '| L1 | renamed | - | 3 |' "$d/campaign.md"; } \
      || got="${got:+$got; }fixture $id: the strike or the rename did not land"
    level_is "$id after" "level full — signed until $FAR" "$d"
    level_is "$id after, L6" 'level plan — capped by the lot' "$d" --lot L6
    continue
  fi
  sl=L6; [ "$id" = s-lift ] || sl=L7
  level_is "$id after" 'level assisted — edited after signing' "$d"
  level_is "$id after, $sl" 'level assisted — edited after signing' "$d" --lot "$sl"
  m="$(act_mission "$d" "$sl")"
  allows_is "$id, approve" 1 'ask approve needs full, effective assisted — edited after signing' \
    "$d" approve --mission "$m"
  allows_is "$id, merge" 1 'ask merge needs merge, effective assisted — edited after signing' \
    "$d" merge --mission "$m"
done
if [ -z "$got" ]; then
  pass 'seal: a lot ceiling lifted or a lot added after signing answers assisted, and the delegate shows each ceiling'
else
  fail 'seal: a lot ceiling lifted or a lot added after signing answers assisted, and the delegate shows each ceiling' \
    'assisted — edited after signing for the lifted ceiling and the added lot, the level standing for a struck item, each ceiling on the stdout of delegate' "$got"
fi

# --- budget: the fixtures -----------------------------------------------------------------------
# mission <checkout> <handoff dir> <id> <campaign> — a mission folder made from the kit's own
# template, its missao: and campaign: replaced; a <campaign> of `-` keeps the template's
# placeholder, a mission that belongs to no campaign. Only the frontmatter is edited, so a template
# whose campaign: key moved leaves the placeholder and the probe that counts the mission goes red.
mission() {
  mkdir -p "$1/$2/$3"
  if [ "$4" = - ]; then
    cp "$ROOT/templates/missao.md" "$1/$2/$3/00-missao.md"
  else
    sed "2,/^---\$/ { s@^missao: .*@missao: $3@; s@^campaign: .*@campaign: $4@; }" \
      "$ROOT/templates/missao.md" > "$1/$2/$3/00-missao.md"
  fi
}

# spent <mission> <event> <cost> [<repo>] — one line of the ledger in the shape the runner writes it (a
# session line of the real ledger, trimmed to the keys around the two a reader of the spend reads);
# <cost> is raw JSON: a number, or the null the runner writes for the events that carry none. Built
# by jq, never by printf: the repo is a path of the box, and a quote in it (R58) would make every
# line malformed, which the reader skips and the sum reads as nothing spent.
spent() {
  jq -cn --arg e "$2" --arg r "${4:-$REPO}" --arg m "$1" --argjson c "$3" \
    '{v: 1, ts: "2099-01-01T00:00:00-03:00", event: $e, invocation: "run", project: "fixture",
      repo: $r, mission: $m, phase: "EXEC", rc: 0, cost_usd: $c}'
}

# The decimal comma (see the header): the locale only when it is armed, empty otherwise.
NUM_POISON=pt_BR.UTF-8
[ "$(LC_ALL="$NUM_POISON" bash -c 'printf "%.2f" 8.5' 2>/dev/null)" != 8.50 ] || NUM_POISON=""

# budget_is <label> <rc> <want> <args...> — runs budget <args...> under NUM_POISON; appends to got
# unless it left <rc> and exactly one line on stdout that starts with <want> (a literal, never a
# pattern).
budget_is() {
  local label="$1" rc="$2" want="$3"; shift 3
  LC_ALL="$NUM_POISON" worker budget "$@"
  [ "$W_RC" = "$rc" ] && [[ "$W_OUT" != *$'\n'* ]] && [[ "$W_OUT" == "$want"* ]] \
    || got="${got:+$got; }$label: rc $W_RC, '$W_OUT' (want rc $rc, '$want…')"
}

# --- R15: the campaign's missions and no other --------------------------------------------------
# Campaign b-sum owns three missions: two in the fixture repo, one only in a linked worktree of it
# (the shape of a mission in flight, whose folder reaches the campaign's checkout only with the
# merge), and the worktree carries a second copy of one of the two, which is still one mission.
# Their lines sum 8.50 — two sessions, a close, and an escalation that carries null. Around them,
# lines a looser reader would add: another campaign's (40), a campaign whose id starts with b-sum
# (100), a mission of no campaign (30), and a truncated line of one of the three. The same file
# answers through SDD_STATE_DIR and through $HOME/.sdd. A second repo sets HANDOFF_DIR to another
# folder and keeps a decoy mission of its campaign under docs/handoffs: only the declared one counts.
got=""
d="$(campaign b-sum pr "$FAR" 25 100)"
mission "$REPO" "$H" 20990101-b-one b-sum
mission "$REPO" "$H" 20990102-b-two b-sum
mission "$REPO" "$H" 20990103-b-other b-other
mission "$REPO" "$H" 20990104-b-longer b-sum-2
mission "$REPO" "$H" 20990105-b-none -
git -C "$REPO" -c user.name=fixture -c user.email=fixture@example.com commit -q --allow-empty -m fixture
git -C "$REPO" worktree add -q -b fixture-side "$BOX/wt" > /dev/null 2>&1 \
  || got="fixture: the linked worktree was not created"
# A worktree carries the config its repo commits, and the fixture repo commits none: this one gets
# the campaign checkout's own, HANDOFF_DIR and pager and all, so b-sum, whose mission it holds and
# whose verbs therefore read its file (R44, R52), reads the same keys as in the campaign's checkout.
mkdir -p "$BOX/wt/.sdd"; cp "$REPO/.sdd/config.sh" "$BOX/wt/.sdd/config.sh"
mission "$BOX/wt" "$H" 20990106-b-wt b-sum
mission "$BOX/wt" "$H" 20990101-b-one b-sum
HD="$BOX/hd"
mkdir -p "$HD/.sdd" "$HD/docs/campaigns"
git init -q -b main "$HD"
printf 'HANDOFF_DIR="work/missions"\nON_ESCALATION_CMD="true"\n' > "$HD/.sdd/config.sh"
cp -a "$(campaign b-hd pr "$FAR" 25 100)" "$HD/docs/campaigns/"
mission "$HD" work/missions 20990107-b-hd-in b-hd
mission "$HD" "$H" 20990108-b-hd-decoy b-hd
mkdir -p "$BOX/state" "$BOX/home/.sdd"
{ spent 20990101-b-one session 1.25; spent 20990101-b-one session 2.5
  spent 20990102-b-two close 0.75; spent 20990102-b-two blocked null
  printf '{"v":1,"event":"session","mission":"20990101-b-one","cost_usd":\n'
  spent 20990103-b-other session 40; spent 20990104-b-longer session 100
  spent 20990105-b-none session 30; spent 20990106-b-wt session 4
  spent 20990107-b-hd-in session 2 "$HD"; spent 20990108-b-hd-decoy session 16 "$HD"
} > "$BOX/state/autonomy-log.jsonl"
cp "$BOX/state/autonomy-log.jsonl" "$BOX/home/.sdd/"
want='campaign US$ 8.50 of 100.00 — 3 mission(s); mission cap US$ 25'
budget_is 'SDD_STATE_DIR' 0 "$want" "$d"
( unset SDD_STATE_DIR; HOME="$BOX/home" budget_is 'HOME' 0 "$want" "$d"; printf '%s' "$got" > "$BOX/got" )
got="$(cat "$BOX/got")"
budget_is 'HANDOFF_DIR' 0 'campaign US$ 2.00 of 100.00 — 1 mission(s); mission cap US$ 25' \
  "$HD/docs/campaigns/b-hd"
if [ -z "$got" ]; then
  pass "budget: the sum counts the campaign's missions and no other"
else
  fail "budget: the sum counts the campaign's missions and no other" \
    "$want, and 2.00 over 1 mission where HANDOFF_DIR moves" "$got"
fi

# --- R16: at the ceiling or above it ------------------------------------------------------------
# Four delegations of one campaign, b-cap, whose two missions spent 8.50: a ceiling of 8.5 (at it)
# and of 8 (above it) leave rc 1, of 8.51 (the boundary) and of 10 (which a comparison of text puts
# below 8.5) leave rc 0. Each lives in a directory named b-cap, under a parent of its own, since
# the id is the directory's name (R35), and each signs a mission cap of 0.01: the boundary leaves
# one cent of the ceiling, and a cap above what is left stops budget on its own (R67), which is not
# the rule this probe reads. The answers it cannot have ride along, each over a
# directory that answers rc 0 with the fixture's ledger, so the rc 1 is the break's: no delegation,
# a delegation with no campaign ceiling, the same campaign copied outside any git checkout, and a
# ledger that is a directory.
got=""
mission "$REPO" "$H" 20990111-b-cap-1 b-cap
mission "$REPO" "$H" 20990112-b-cap-2 b-cap
{ spent 20990111-b-cap-1 session 5.25; spent 20990112-b-cap-2 close 3.25; } >> "$BOX/state/autonomy-log.jsonl"
for w in 'b-at|8.5|1|8.50' 'b-above|8|1|8.00' 'b-edge|8.51|0|8.51' 'b-below|10|0|10.00'; do
  IFS='|' read -r id cap rc shown <<< "$w"
  d="$(campaign "$id/b-cap" pr "$FAR" 0.01 "$cap")"
  budget_is "$id" "$rc" "campaign US\$ 8.50 of $shown — 2 mission(s); mission cap US\$ 0.01" "$d"
done
mkdir -p "$REPO/docs/campaigns/b-absent"
budget_is 'no delegation' 1 'no ceiling — no delegation' "$REPO/docs/campaigns/b-absent"
d="$(campaign b-nocap/b-cap pr "$FAR" 25 -)"
budget_is 'no campaign ceiling' 1 'no ceiling — illegible: budget_campaign_usd' "$d"
mkdir -p "$BOX/loose"
cp -a "$REPO/docs/campaigns/b-below/b-cap" "$BOX/loose/"
git -C "$BOX/loose" rev-parse --show-toplevel > /dev/null 2>&1 \
  && got="${got:+$got; }fixture: $BOX/loose is inside a git checkout"
budget_is 'outside a checkout' 1 'no spend — ' "$BOX/loose/b-cap"
mkdir -p "$BOX/state-dir/autonomy-log.jsonl"
SDD_STATE_DIR="$BOX/state-dir" budget_is 'a ledger that does not read' 1 'no spend — ' \
  "$REPO/docs/campaigns/b-below/b-cap"
if [ -z "$got" ]; then
  pass 'budget: at the ceiling or above it the verb leaves rc 1'
else
  fail 'budget: at the ceiling or above it the verb leaves rc 1' \
    'rc 1 at 8.5 and 8, rc 0 at 8.51 and 10, rc 1 for each answer it cannot have' "$got"
fi

# --- R17: no ledger yet -------------------------------------------------------------------------
# One mission of the campaign and three ledgers that hold nothing: a state directory that does not
# exist, one with no ledger file, and an empty ledger. Each is zero spent and rc 0, and the line
# names the mission cap of this delegation, 37.5 as signed — R15 prints 25 and R16 0.01, so a
# constant fails one of the three.
got=""
d="$(campaign b-fresh pr "$FAR" 37.5 200)"
mission "$REPO" "$H" 20990121-b-fresh b-fresh
mkdir -p "$BOX/state-empty" "$BOX/state-blank"
: > "$BOX/state-blank/autonomy-log.jsonl"
for s in state-none state-empty state-blank; do
  SDD_STATE_DIR="$BOX/$s" budget_is "$s" 0 \
    'campaign US$ 0.00 of 200.00 — 1 mission(s); mission cap US$ 37.5' "$d"
done
if [ -z "$got" ]; then
  pass 'budget: a missing ledger is zero spent, and the mission cap is printed'
else
  fail 'budget: a missing ledger is zero spent, and the mission cap is printed' \
    'campaign US$ 0.00 of 200.00 — 1 mission(s); mission cap US$ 37.5, rc 0, for each' "$got"
fi

# --- R37: the mission cap the runner applies ----------------------------------------------------
# The runner sources the repo's .sdd/config.sh over its environment (load_config in bin/sdd), so a
# file that assigns BUDGET_MISSION_USD beats the cap the session passes to `sdd run`, and the
# starter that `sdd install` writes assigns 150. Each world is one repo of its own holding campaign
# k-<world>, signed mission cap 40 and campaign cap 100, and no ledger line:
#   starter  the config `sdd install` writes from config/starter.conf, its own line active: rc 1
#   zero     BUDGET_MISSION_USD=0.00, no ceiling at all: rc 1
#   above    40.01, just over the signed cap — 150 against 40 as text would hold: rc 1
#   empty    BUDGET_MISSION_USD="", which the runner fills with its default: rc 1
#   equal    40, the signed cap itself: rc 0
#   below    12.5, the stricter ceiling, which holds: rc 0
#   default  BUDGET_MISSION_USD="${BUDGET_MISSION_USD:-150}", where the environment wins: rc 0
#   silent   no such line, under a caller that exports BUDGET_MISSION_USD=999: the session's own
#            value never reaches the reading, since `sdd run` gets the signed cap: rc 0
#   noconf   no .sdd/config.sh at all: rc 0
# A stop names the file, the key and the value it sets. The starter's value is read from the
# starter here, so a starter that changes its default moves the expectation, never the reach.
got=""
cap_world() {
  local k="$BOX/cap-$1"
  mkdir -p "$k/docs/campaigns"
  git init -q -b main "$k"
  if [ "$1" != noconf ]; then mkdir -p "$k/.sdd"; printf '%s\n' "$2" > "$k/.sdd/config.sh"; fi
  cp -a "$(campaign "k-$1" pr "$FAR" 40 100)" "$k/docs/campaigns/"
  printf '%s\n' "$k/docs/campaigns/k-$1"
}
sv="$(sed -n 's/^BUDGET_MISSION_USD=\([0-9.]*\).*/\1/p' "$ROOT/config/starter.conf")"
jq -en --arg s "$sv" '($s | tonumber) > 40' > /dev/null 2>&1 \
  || got="fixture: config/starter.conf sets no BUDGET_MISSION_USD above 40 ('$sv')"
d="$(cap_world starter '')"
sed -e 's|<PROJECT_NAME>|fixture|g' -e 's|<DEFAULT_BRANCH>|main|g' -e 's|<TEST_CMD>|true|g' \
  -e "s|<SDD_HOME>|$ROOT|g" "$ROOT/config/starter.conf" > "$BOX/cap-starter/.sdd/config.sh"
stop="no mission cap — $BOX/cap-starter/.sdd/config.sh sets BUDGET_MISSION_USD=$sv, "
budget_is starter 1 "$stop" "$d"
for w in 'zero|0.00' 'above|40.01' 'empty|'; do
  IFS='|' read -r id v <<< "$w"
  d="$(cap_world "$id" "BUDGET_MISSION_USD=\"$v\"")"
  want="no mission cap — $BOX/cap-$id/.sdd/config.sh sets BUDGET_MISSION_USD=$v, which sdd run applies over the signed budget_mission_usd: 40; delete the line, or set it above 0 and at most that"
  budget_is "$id" 1 "$want" "$d"
  [ "$W_OUT" = "$want" ] || got="${got:+$got; }$id: the line is '$W_OUT'"
done
held='campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 40'
for w in 'equal|BUDGET_MISSION_USD=40' 'below|BUDGET_MISSION_USD=12.5' \
         'default|BUDGET_MISSION_USD="${BUDGET_MISSION_USD:-150}"' 'noconf|'; do
  IFS='|' read -r id v <<< "$w"
  budget_is "$id" 0 "$held" "$(cap_world "$id" "$v")"
done
d="$(cap_world silent 'HANDOFF_DIR="docs/handoffs"')"
( export BUDGET_MISSION_USD=999
  [ "$(bash -c 'printf %s "${BUDGET_MISSION_USD-}"')" = 999 ] \
    || got="${got:+$got; }fixture: the exported 999 does not reach a child"
  budget_is silent 0 "$held" "$d"; printf '%s' "$got" > "$BOX/got" )
got="$(cat "$BOX/got")"
if [ -z "$got" ]; then
  pass 'cap: a repo config that sets BUDGET_MISSION_USD above the signed mission cap, or to 0, stops budget and names the key'
else
  fail 'cap: a repo config that sets BUDGET_MISSION_USD above the signed mission cap, or to 0, stops budget and names the key' \
    "rc 1 naming the file and BUDGET_MISSION_USD=<value> for the starter, 0.00, 40.01 and empty; rc 0 and the mission cap 40 for 40, 12.5, the default form, no line and no config" "$got"
fi

# --- next: the fixtures -------------------------------------------------------------------------
# The gh stub answers the one question next asks, `gh pr list --head <branch> --state all --json
# <fields> [--limit <n>]`, from $BOX/prs/<branch>: a JSON array in the shape the real gh printed on 2026-11-18 for
# `gh pr list --head feat/o-revisor-so-acha --state all --json number,state,isCrossRepository` in
# this repo (`[{"isCrossRepository":false,"number":34,"state":"MERGED"}]`; a pull request from a
# fork, the same call on cli/cli: `{"isCrossRepository":true,"number":15089,"state":"CLOSED"}`), or
# `[]` when there is no file, which is what it prints for a head with no pull request. Like the
# real gh it prints only the fields --json asks for, so a caller that does not ask for
# isCrossRepository cannot tell a fork's pull request from one of the repo; a field it does not
# know is refused. Without --state all it keeps only the OPEN ones, as the real gh does by default.
# The list defaults to 30 entries. A <branch>.page-fail simulates a later page failing after
# partial output. A <branch>.fail makes it fail up front and a <branch>.raw is printed as it is.
# It answers only from the root of the fixture repo, which is where gh infers the repository from.
mkdir -p "$BOX/stub" "$BOX/prs"
REPO_REAL="$(CDPATH='' cd "$REPO" && pwd -P)"
{ printf '#!/usr/bin/env bash\nroot=%q\nbox=%q\n' "$REPO_REAL" "$BOX"
  cat <<'STUB'
[ "$(pwd -P)" = "$root" ] || { echo "gh stub: run from $(pwd -P), not the repo root" >&2; exit 9; }
[ "${1:-} ${2:-}" = "pr list" ] || { echo "gh stub: unexpected call: $*" >&2; exit 9; }
shift 2
head="" all="" fields="" limit=30
while [ "$#" -gt 0 ]; do
  case "$1" in
    --head) head="$2"; shift 2 ;;
    --state) [ "$2" != all ] || all=1; shift 2 ;;
    --json) fields="$2"; shift 2 ;;
    --limit) limit="$2"; shift 2 ;;
    *) echo "gh stub: unexpected argument $1" >&2; exit 9 ;;
  esac
done
[ -n "$head" ] || { echo "gh stub: no --head" >&2; exit 9; }
[ -n "$fields" ] || { echo "gh stub: no --json" >&2; exit 9; }
for k in ${fields//,/ }; do
  case "$k" in number | state | isCrossRepository) : ;; *) echo "gh stub: --json field $k" >&2; exit 9 ;; esac
done
f="$box/prs/$head"
[ ! -e "$f.fail" ] || { echo "HTTP 502: Bad Gateway" >&2; exit 1; }
[ ! -e "$f.raw" ] || { cat "$f.raw"; exit 0; }
[ -e "$f" ] || { echo '[]'; exit 0; }
if [ "$limit" -gt 30 ] && [ -e "$f.page-fail" ]; then
  jq -c '.[:30]' "$f"
  echo "HTTP 502: Bad Gateway on the next page" >&2
  exit 17
fi
jq -c --arg f "$fields" --arg all "$all" --argjson limit "$limit" \
  '[.[] | select($all != "" or .state == "OPEN") | with_entries(select(.key | IN($f | split(",")[])))] | .[:$limit]' "$f"
STUB
} > "$BOX/stub/gh"
chmod +x "$BOX/stub/gh"

# prs <branch> <json> — what the stub answers for <branch>: <json> with isCrossRepository written
# first in every element that does not carry it, as false — a pull request of the repo itself, the
# shape of the real answer above. A fork's pull request is written with `"isCrossRepository":true`.
prs() { jq -c 'map({isCrossRepository: (.isCrossRepository // false)} + .)' <<< "$2" > "$BOX/prs/$1"; }

# next_is <label> <rc> <want> <ahead> <dir> — runs next over <dir> with the gh stub first on the
# PATH; appends to got unless it left <rc> and a first line on stdout that starts with <want> (a
# literal, never a pattern), followed by no other line when <ahead> is empty, or else by exactly the
# line <ahead>.
next_is() {
  local label="$1" rc="$2" want="$3" ahead="$4" l1 rest=""
  PATH="$BOX/stub:$PATH" worker next "$5"
  l1="${W_OUT%%$'\n'*}"
  [[ "$W_OUT" != *$'\n'* ]] || rest="${W_OUT#*$'\n'}"
  [ "$W_RC" = "$rc" ] && [[ "$l1" == "$want"* ]] && [ "$rest" = "$ahead" ] \
    || got="${got:+$got; }$label: rc $W_RC, '${W_OUT//$'\n'/ / }' (want rc $rc, '$want…'${ahead:+, then '$ahead'})"
}

N=20990200

# --- R18: no mission is planned, an empty approval is approved ----------------------------------
# Campaign n-plan has no mission on L1, and around it the missions a looser reader would take for
# it: another campaign's on L1, and this campaign's on L2 — each approved with a pull request open,
# so taking one for L1 answers review. Three missions are not approved: an empty aprovacao:, the
# template's placeholder (a value, which the runner's gate does not admit), and a mission whose copy
# in the campaign's checkout is approved while its copy in the linked worktree is not. None of the
# three has a pull request: a program that skipped the approval would answer run.
got=""
d="$(campaign n-plan pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 1))-n-other" n-other L1 n-other-b humano-2099-01-01
lot_mission "$REPO" "$((N + 2))-n-plan-l2" n-plan L2 n-plan-l2-b humano-2099-01-01
prs n-other-b '[{"number":11,"state":"OPEN"}]'
prs n-plan-l2-b '[{"number":12,"state":"OPEN"}]'
next_is 'no mission' 0 'plan L1 - — ' '' "$d"
for w in 'n-empty|-' 'n-placeholder|=' 'n-copies|humano-2099-01-01'; do
  IFS='|' read -r id a <<< "$w"
  d="$(campaign "$id" pr "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-'
  lot_mission "$REPO" "$((N + 3))-$id" "$id" L1 "$id-b" "$a"
  [ "$id" != n-copies ] || lot_mission "$BOX/wt" "$((N + 3))-$id" "$id" L1 "$id-b" -
  next_is "$id" 0 "approve L1 $((N + 3))-$id — " '' "$d"
done
if [ -z "$got" ]; then
  pass 'next: a lot with no mission is planned, and one with an empty approval is approved'
else
  fail 'next: a lot with no mission is planned, and one with an empty approval is approved' \
    'plan L1 - for the lot with no mission, approve L1 <mission> for each one not approved' "$got"
fi

# --- R19: approved with no pull request is run, an open one is reviewed -------------------------
# The mission of n-run lives only in the linked worktree, the shape of a lot in flight: a reader of
# the campaign's checkout alone would plan it again. The one of n-review is approved `auto` — the
# other spelling the runner's gate admits — and its branch has a closed pull request beside the open
# one, so the open one decides.
got=""
d="$(campaign n-run pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-'
lot_mission "$BOX/wt" "$((N + 4))-n-run" n-run L1 n-run-b humano-2099-01-01
next_is 'approved, no pull request' 0 "run L1 $((N + 4))-n-run — " '' "$d"
d="$(campaign n-review pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-'
lot_mission "$REPO" "$((N + 5))-n-review" n-review L1 n-review-b auto
prs n-review-b '[{"number":5,"state":"CLOSED"},{"number":7,"state":"OPEN"}]'
next_is 'an open pull request' 0 "review L1 $((N + 5))-n-review — " '' "$d"
if [ -z "$got" ]; then
  pass 'next: an approved mission with no pull request is run, and an open one is reviewed'
else
  fail 'next: an approved mission with no pull request is run, and an open one is reviewed' \
    'run L1 <mission> with no pull request, review L1 <mission> with one open' "$got"
fi

# --- R20: a merged lot is skipped, every lot merged is done -------------------------------------
# n-skip has L1 merged (the real answer, copied) and no mission on L2: the walk goes past L1 and
# plans L2. n-done has both lots merged, one beside a closed pull request, and a stray table under
# the last lot's heading, after the queue: a reader that did not end the queue at its table would
# read its rows as lots.
got=""
d="$(campaign n-skip pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 6))-n-skip" n-skip L1 n-skip-b humano-2099-01-01
prs n-skip-b '[{"number":34,"state":"MERGED"}]'
next_is 'L1 merged' 0 'plan L2 - — ' '' "$d"
d="$(campaign n-done pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
printf '\n| Lot | Title | Ceiling | Items |\n|---|---|---|---|\n| L9 | stray | - | 1 |\n' >> "$d/campaign.md"
lot_mission "$REPO" "$((N + 7))-n-done-1" n-done L1 n-done-1-b humano-2099-01-01
lot_mission "$REPO" "$((N + 8))-n-done-2" n-done L2 n-done-2-b humano-2099-01-01
prs n-done-1-b '[{"number":3,"state":"CLOSED"},{"number":35,"state":"MERGED"}]'
prs n-done-2-b '[{"number":36,"state":"MERGED"}]'
next_is 'every lot merged' 0 'done - - — ' '' "$d"
if [ -z "$got" ]; then
  pass 'next: a merged lot is skipped, and a campaign with every lot merged is done'
else
  fail 'next: a merged lot is skipped, and a campaign with every lot merged is done' \
    'plan L2 past a merged L1, done - - when every lot is merged' "$got"
fi

# --- R21: planned ahead -------------------------------------------------------------------------
# Ahead is the lot after the one that decides, and only when it has no mission: a run on L1 with no
# mission on L2; a review on L2 past a merged L1, with L3 and L4 empty (ahead names L3, never L2
# nor L4); a review on L1 whose L2 already has a mission (no ahead); an approve on L1 with L2 empty
# (no ahead: the lot does not run yet); and a run on the last lot (nothing ahead of it).
got=""
d="$(campaign n-ahead-run pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 9))-n-ahead-run" n-ahead-run L1 n-ahead-run-b humano-2099-01-01
next_is 'run, L2 empty' 0 "run L1 $((N + 9))-n-ahead-run — " 'ahead plan L2' "$d"
d="$(campaign n-ahead-rev pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-' 'L3:-' 'L4:-'
lot_mission "$REPO" "$((N + 10))-n-ahead-rev-1" n-ahead-rev L1 n-ahead-rev-1-b humano-2099-01-01
lot_mission "$REPO" "$((N + 11))-n-ahead-rev-2" n-ahead-rev L2 n-ahead-rev-2-b humano-2099-01-01
prs n-ahead-rev-1-b '[{"number":40,"state":"MERGED"}]'
prs n-ahead-rev-2-b '[{"number":41,"state":"OPEN"}]'
next_is 'review on L2, L3 empty' 0 "review L2 $((N + 11))-n-ahead-rev-2 — " 'ahead plan L3' "$d"
d="$(campaign n-ahead-taken pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 12))-n-ahead-taken-1" n-ahead-taken L1 n-ahead-taken-1-b humano-2099-01-01
lot_mission "$REPO" "$((N + 13))-n-ahead-taken-2" n-ahead-taken L2 n-ahead-taken-2-b -
prs n-ahead-taken-1-b '[{"number":42,"state":"OPEN"}]'
next_is 'review, L2 has a mission' 0 "review L1 $((N + 12))-n-ahead-taken-1 — " '' "$d"
d="$(campaign n-ahead-appr pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 14))-n-ahead-appr" n-ahead-appr L1 n-ahead-appr-b -
next_is 'approve, L2 empty' 0 "approve L1 $((N + 14))-n-ahead-appr — " '' "$d"
next_is 'run on the last lot' 0 "run L1 $((N + 4))-n-run — " '' "$REPO/docs/campaigns/n-run"
if [ -z "$got" ]; then
  pass 'next: while a lot runs, the next lot with no mission is planned ahead'
else
  fail 'next: while a lot runs, the next lot with no mission is planned ahead' \
    'ahead plan <the lot after the deciding one>, only under run or review and only when it is empty' "$got"
fi

# --- R22: gh that does not answer, and what stops -----------------------------------------------
# Six answers gh may give that are not read, each on L2 past a merged L1, so the verb has already
# printed nothing when gh fails: a failure, an empty answer with rc 0, text, an object, an object
# whose values are well-formed pull requests (read as a list it is a merged lot), and a state off
# the three — the last two carrying isCrossRepository, so each fails for its own reason (R54). Each
# is rc 3 with nothing on stdout and gh named on stderr — read as "no pull request" they would
# answer run. Then what stops (rc 1): a pull request closed without merge, two missions
# declaring one lot, an approved mission with no branch (gh asked about an empty head lists every
# pull request of the repo), a directory with no campaign.md, a campaign.md whose campaign: is
# empty, a campaign copied outside any git checkout, an empty queue — each of the last four over a
# queue whose L1 a reader that went on would plan; and a call of the wrong shape is rc 2.
got=""
for w in 'fail|' 'empty|' 'text|not json' 'object|{"message":"Not Found"}' \
         'keyed|{"51":{"isCrossRepository":false,"number":51,"state":"MERGED"}}' \
         'state|[{"isCrossRepository":false,"number":4,"state":"DRAFT"}]'; do
  IFS='|' read -r k raw <<< "$w"
  id="n-gh-$k"
  d="$(campaign "$id" pr "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-' 'L2:-'
  lot_mission "$REPO" "$((N + 15))-$id-1" "$id" L1 "$id-1-b" humano-2099-01-01
  lot_mission "$REPO" "$((N + 16))-$id-2" "$id" L2 "$id-2-b" humano-2099-01-01
  prs "$id-1-b" '[{"number":50,"state":"MERGED"}]'
  if [ "$k" = fail ]; then : > "$BOX/prs/$id-2-b.fail"; else printf '%s' "$raw" > "$BOX/prs/$id-2-b.raw"; fi
  PATH="$BOX/stub:$PATH" worker next "$d"
  [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && grep -q "gh pr list --head $id-2-b" <<< "$W_ERR" \
    || got="${got:+$got; }$id: rc $W_RC, stdout '${W_OUT//$'\n'/ / }', stderr '${W_ERR%%$'\n'*}'"
done
d="$(campaign n-closed pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
lot_mission "$REPO" "$((N + 17))-n-closed" n-closed L1 n-closed-b humano-2099-01-01
prs n-closed-b '[{"number":9,"state":"CLOSED"}]'
next_is 'closed without merge' 1 "stop L1 $((N + 17))-n-closed — pull request closed without merge" '' "$d"
d="$(campaign n-two pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-'
lot_mission "$REPO" "$((N + 18))-n-two-a" n-two L1 n-two-a-b humano-2099-01-01
lot_mission "$REPO" "$((N + 19))-n-two-b" n-two L1 n-two-b-b humano-2099-01-01
next_is 'two missions on one lot' 1 'stop L1 - — ' '' "$d"
d="$(campaign n-nobranch pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-'
lot_mission "$REPO" "$((N + 20))-n-nobranch" n-nobranch L1 '' humano-2099-01-01
next_is 'no branch' 1 "stop L1 $((N + 20))-n-nobranch — " '' "$d"
mkdir -p "$REPO/docs/campaigns/n-nofile"
next_is 'no campaign.md' 1 'stop - - — ' '' "$REPO/docs/campaigns/n-nofile"
d="$(campaign n-noid pr "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-'
sed -i '2,/^---$/ s@^campaign: .*@campaign:@' "$d/campaign.md"
next_is 'empty campaign:' 1 'stop - - — ' '' "$d"
cp -a "$REPO/docs/campaigns/n-plan" "$BOX/loose/"
next_is 'outside a checkout' 1 'stop - - — ' '' "$BOX/loose/n-plan"
d="$(campaign n-noqueue pr "$FAR" 25 200)"
set_lots "$d/campaign.md"
next_is 'empty queue' 1 'stop - - — ' '' "$d"
# Each call is split on `|`, never on blanks, and the split is witnessed: the box's path holds a
# blank (R58), and split on it the absent directory became a call of two words, which answers the
# same usage — a world the probe never meant.
for a in '|0' "$REPO/docs/campaigns/n-absent|1" "$REPO/docs/campaigns/n-run|extra|2"; do
  IFS='|' read -ra args <<< "${a%|*}"
  [ "${#args[@]}" = "${a##*|}" ] || got="${got:+$got; }fixture: '${a%|*}' split into ${#args[@]} word(s), not ${a##*|}"
  PATH="$BOX/stub:$PATH" worker next ${args[@]+"${args[@]}"}
  [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR" \
    || got="${got:+$got; }next '${a%|*}': rc $W_RC, stdout '${W_OUT%%$'\n'*}'"
done
if [ -z "$got" ]; then
  pass 'next: a gh that does not answer leaves rc 3, and a pull request closed without merge stops'
else
  fail 'next: a gh that does not answer leaves rc 3, and a pull request closed without merge stops' \
    'rc 3 and no act for each unread answer; stop with rc 1 for each world that stops' "$got"
fi

# --- pr-ready: the fixtures ---------------------------------------------------------------------
# One repo for every world, its history the shape pr-ready reads: Z0 holds the code (src/app.txt,
# src/old.txt) and the mission's 00-missao.md; Z1 changes src/app.txt; A moves src/old.txt into the
# mission folder; B commits two rounds, both naming A as the reviewed head, and a file whose name
# git quotes by default (λ.txt). B is the pull request's head, so A..B touches the mission folder
# alone, Z1..B carries the move and Z0..B the code. The
# review worlds edit the rounds on disk, where the verb reads them, and ready_reset puts the repo
# back; every gh world serves its own copy of the answers.
PRN=412
RR="$BOX/ready"
MD="$RR/$H/20990300-ready"
CODEX='chatgpt-codex-connector[bot]'
got=""
gitc() { git -C "$RR" -c user.name=fixture -c user.email=fixture@example.com "$@"; }

# round <file> <reviewed head> — a review round copied from templates/review.md: every row of the
# `### Overall Grade` table graded A (the bold of the Overall row kept) with a rationale RUN_RAT that
# is a sentence, the frontmatter's gate: filled with RUN_GATE, and the template's `reviewed_head:` set —
# none when the head is `-`. The template ships its rationales and its gate: as fill-ins, which the
# review item refuses (R38).
RUN_RAT='measured, nothing to say'
RUN_GATE='tests/run-all.sh rc 0, the tree clean'
round() {
  sed -e "2,/^---\$/ s@^gate: .*@gate: $RUN_GATE@" -e "2,/^---\$/ s@^reviewed_head: .*@reviewed_head: $2@" \
      -e "s@| <A> | <[^|]*> |@| A | $RUN_RAT |@" \
      -e "s@| \*\*<A>\*\* | <[^|]*> |@| **A** | $RUN_RAT |@" "$ROOT/templates/review.md" > "$1"
  [ "$2" != - ] || sed -i '2,/^---$/ { /^reviewed_head:/d }' "$1"
}

mkdir -p "$RR/src" "$RR/.sdd"
git init -q -b main "$RR"
cat > "$RR/.sdd/config.sh" <<'CONFIG'
TEST_CMD='bash src/test-ci.sh'
CONFIG
cat > "$RR/src/test-ci.sh" <<'SUITE'
set -eu
git rev-parse HEAD >> "$GHFX/events"
if [ -f "$GHFX/move-to" ]; then cp "$GHFX/move-to" "$GHFX/view"; fi
[ ! -f "$GHFX/suite-fail" ]
SUITE
printf 'one\n' > "$RR/src/app.txt"; printf 'old\n' > "$RR/src/old.txt"
lot_mission "$RR" 20990300-ready r-camp L1 ready-b humano-2099-01-01
# These worlds have no grill receipts, so remove the unfilled template section.
sed -i '/^## Decis.* do grill/,/^## / { /^## Decis.* do grill/d; /^## /!d; }' "$MD/00-missao.md"
gitc add -A; gitc commit -q -m z0; Z0="$(git -C "$RR" rev-parse HEAD)"
printf 'two\n' > "$RR/src/app.txt"; gitc commit -q -am z1; Z1="$(git -C "$RR" rev-parse HEAD)"
gitc mv src/old.txt "$H/20990300-ready/old.txt"; gitc commit -q -m a; A="$(git -C "$RR" rev-parse HEAD)"
round "$MD/40-review-r1.md" "$A"; round "$MD/40-review-r2.md" "$A"; printf 'n\n' > "$MD/λ.txt"
gitc add -A; gitc commit -q -m b; B="$(git -C "$RR" rev-parse HEAD)"
RR_REAL="$(CDPATH='' cd "$RR" && pwd -P)"
# The fixture is the world it claims: four distinct commits, and a round whose grades are A.
[ "$(printf '%s\n' "$Z0" "$Z1" "$A" "$B" | sort -u | grep -c '^[0-9a-f]\{40\}$')" = 4 ] \
  || got="fixture: the four commits of the ready repo were not made"
[ "$(grep -c '^| [A-Za-z*][^|]* | \**A\** |' "$MD/40-review-r2.md")" = 8 ] \
  || got="${got:+$got; }fixture: the round copied from templates/review.md does not grade eight rows A"
[ "$(grep -c " | $RUN_RAT |\$" "$MD/40-review-r2.md")" = 8 ] && grep -qx "gate: $RUN_GATE" "$MD/40-review-r2.md" \
  || got="${got:+$got; }fixture: the round does not justify its eight rows and fill its gate:"

# ready_reset — the ready repo at B, its two rounds as committed and nothing else on disk, and B the
# head a world is served with (HEADNOW).
ready_reset() {
  rm -f "$MD"/40-review-r*.md "$RR"/40-review-r*.md "$MD/note.md"; gitc reset -q --hard "$B"
  HEADNOW="$B"
}
HEADNOW="$B"

# The receipt is the real one: the body of the comment the Codex bot left on PR 409 of this repo,
# saved on 2026-11-17 by
#   gh api repos/j0ruge/sdd_agents/issues/409/comments --jq '[.[] | select(.user.login ==
#     "chatgpt-codex-connector[bot]" and (.body | contains("codex-review-state:v1")))] | last | .body'
# into tests/fixtures/codex-review-state.txt; a world swaps its sha (and the short one in the table)
# for the one it names, and may edit it further with a sed script.
RECEIPT="$ROOT/tests/fixtures/codex-review-state.txt"
REAL_SHA=a0bf8e9d8f09a88c8997bbf8356fca7a1d5ed6cd
grep -q "\"code_review\":{\"commit_sha\":\"$REAL_SHA\"" "$RECEIPT" \
  || got="${got:+$got; }fixture: $RECEIPT carries no code_review receipt for $REAL_SHA"
# comment <login> <sha> <sed> — one issue comment as gh api prints it, trimmed to user.login and body,
# carrying the receipt for <sha> edited by <sed> (empty for none).
comment() {
  jq -cn --arg l "$1" --arg b "$(sed -e "s/$REAL_SHA/$2/g" -e "s/\`${REAL_SHA:0:7}\`/\`${2:0:7}\`/" \
    -e "$3" "$RECEIPT")" '{user: {login: $l}, body: $b}'
}

# serve <world> [<head>] — the gh answers of pull request #PRN for <world>, every item true: open and
# mergeable, with <head> (B when none is given) as the head; the comments in two pages, written one
# array after the other as `gh api --paginate` prints them, the first page carrying an older receipt
# of the bot (for Z1) and a person's comment, the second the receipt for the head; two threads, both
# resolved, in the shape `gh api graphql` printed for PR 315 of this repo on 2026-11-17. The answers
# live in $BOX/ghfx/<world>.
serve() {
  local fx="$BOX/ghfx/$1" h="${2:-$B}"
  rm -rf "$fx"; mkdir -p "$fx"
  printf '%s\n' "$RR_REAL" > "$fx/root"
  printf '%s\n' "$PRN" > "$fx/number"
  printf 'j0ruge/fixture\n' > "$fx/repo"
  printf '{"headRefOid":"%s","mergeable":"MERGEABLE","state":"OPEN"}\n' "$h" > "$fx/view"
  printf '[%s,%s]' "$(comment "$CODEX" "$Z1" '')" '{"user":{"login":"j0ruge"},"body":"thanks"}' \
    > "$fx/comments.1"
  printf '[%s]' "$(comment "$CODEX" "$h" '')" > "$fx/comments.2"
  printf '%s\n' '{"data":{"repository":{"pullRequest":{"author":{"login":"worker-account"},"reviewThreads":{"totalCount":2,"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[{"id":"thread_1","isResolved":true,"resolvedBy":{"login":"worker-account"}},{"id":"thread_2","isResolved":true,"resolvedBy":{"login":"worker-account"}}]}}}}}' \
    > "$fx/threads"
  printf '[]\n' > "$fx/reviews.1"
  printf '[]\n' > "$fx/reviews.2"
  printf '42\n' > "$fx/producer"
  printf '[{"context":"local/ci","state":"success","creator":{"id":42}}]\n' > "$fx/status.$h"
  printf '[]\n' > "$fx/status-extra"
}

# land <world> — the mission folder committed as the disk now has it, on top of the checkout's HEAD,
# and <world> served with that commit as the head (HEADNOW): a round a world writes is the round the
# pull request head carries, since the review item refuses a mission folder with a change not
# committed (R46). The commit touches the mission folder alone, so the range after the reviewed head
# stays the folder's (R47).
land() {
  gitc add -A -- "$H/20990300-ready"
  gitc commit -q --allow-empty -m world
  HEADNOW="$(git -C "$RR" rev-parse HEAD)"
  serve "$1" "$HEADNOW"
}

# The gh stub of pr-ready and review-ci answers from the world GHFX names, and
# only from the root of the ready repo: `pr view <n> --json headRefOid,mergeable,state`, `repo view
# --json nameWithOwner -q .nameWithOwner`, the comments (both pages under --paginate, the first page
# alone without it, as the real gh does) and the graphql query of the review threads, which has to
# name the owner, the repo and the pull request. A <answer>.fail in the world makes that answer fail,
# and a <answer>.partial makes it fail after printing the answer, as a gh that dies on a later page.
mkdir -p "$BOX/stub-ready"
cat > "$BOX/stub-ready/gh" <<'STUB'
#!/usr/bin/env bash
fx="${GHFX:?gh stub: GHFX names no world}"
[ "$(pwd -P)" = "$(cat "$fx/root")" ] || { echo "gh stub: run from $(pwd -P), not the repo root" >&2; exit 9; }
n="$(cat "$fx/number")"; repo="$(cat "$fx/repo")"
give() {
  local a="$1"; shift
  [ ! -e "$fx/$a.fail" ] || { echo "HTTP 502: Bad Gateway" >&2; exit 1; }
  if [ -f "$fx/$a.delay" ]; then
    printf '%s\n' "$a" >> "$fx/delay-observed"
    sleep "$(cat "$fx/$a.delay")" || exit $?
  fi
  cat "$@" || exit $?
  [ ! -e "$fx/$a.partial" ] || { echo "HTTP 502: Bad Gateway" >&2; exit 1; }
  exit 0
}
case "$*" in
  "pr view $n --json headRefOid,mergeable,state")
    if [ -f "$fx/review-events" ] && grep -qx 'resolve thread_A' "$fx/review-events"; then
      for answer in reviews.2 reviews.partial threads; do
        if [ -f "$fx/$answer-final" ]; then mv "$fx/$answer-final" "$fx/$answer"; fi
      done
    fi
    give view "$fx/view"
    ;;
  "pr view $n --json body") give body "$fx/body" ;;
  "api -X PATCH repos/$repo/pulls/$n -F body=@"*)
    jq -cn --rawfile body "${6#body=@}" '{body:$body}' > "$fx/body"
    exit $?
    ;;
  "pr merge $n --merge --match-head-commit "*" --repo $repo")
    [ "$6" = "$(jq -r .headRefOid "$fx/view")" ] || exit 1
    printf '%s\n' "$6" >> "$fx/merges"
    exit 0
    ;;
  "repo view --json nameWithOwner -q .nameWithOwner") give repo "$fx/repo" ;;
  "api --paginate repos/$repo/issues/$n/comments")
    if [ -f "$fx/view.delay-after-comments" ]; then
      mv "$fx/view.delay-after-comments" "$fx/view.delay" || exit $?
    fi
    if [ -f "$fx/clock" ]; then
      cat "$fx/clock" >> "$fx/comment-reads"
      if [ -f "$fx/view-after-comments" ]; then cp "$fx/view-after-comments" "$fx/view"; fi
    fi
    give comments "$fx/comments.1" "$fx/comments.2"
    ;;
  "api repos/$repo/issues/$n/comments") give comments "$fx/comments.1" ;;
  "api user --jq .id") give producer "$fx/producer" ;;
  "api --paginate repos/$repo/commits/"*"/statuses")
    head="${3%/statuses}"; head="${head##*/}"
    give status "$fx/status.$head" "$fx/status-extra"
    ;;
  "api --method POST repos/$repo/statuses/"*" -f context=local/ci -f state="*)
    head="${4##*/}"; state="${8#state=}"
    printf '%s %s\n' "$head" "$state" >> "$fx/events"
    [ ! -e "$fx/write-$state.fail" ] || { echo "HTTP 403: Forbidden" >&2; exit 1; }
    status="$(jq -cn --arg state "$state" '{context:"local/ci", state:$state, creator:{id:42}}')"
    jq --argjson status "$status" '[$status] + .' "$fx/status.$head" > "$fx/next"
    mv "$fx/next" "$fx/status.$head"
    printf '%s\n' "$status"
    exit 0
    ;;
  "api --paginate repos/$repo/pulls/$n/reviews"*) give reviews "$fx/reviews.1" "$fx/reviews.2" ;;
  "api user --jq .login")
    if [ -f "$fx/threads-after-login" ]; then cp "$fx/threads-after-login" "$fx/threads"; fi
    if [ -f "$fx/view-after-login" ]; then cp "$fx/view-after-login" "$fx/view"; fi
    if [ -f "$fx/view-after-refresh" ]; then mv "$fx/view-after-refresh" "$fx/view-armed"; fi
    if [ -f "$fx/login" ]; then give login "$fx/login"; fi
    printf 'worker-account\n'; exit 0
    ;;
  "api graphql -f query="*"owner:\"${repo%%/*}\",name:\"${repo#*/}\""*"pullRequest(number:$n)"*)
    if [[ "$*" == *'author{login}'* && "$*" == *'resolvedBy{login}'* ]]; then
      : > "$fx/thread-identity-requested"
    fi
    if [[ "$*" == *" -f cursor=next" ]]; then
      give threads.fail-next-page "$fx/threads.next"
    else
      if [ -f "$fx/view-armed" ]; then mv "$fx/view-armed" "$fx/view"; fi
      if [ -f "$fx/threads-after-first-read" ]; then
        if [ -f "$fx/initial-threads-read" ]; then give threads "$fx/threads-after-first-read"; fi
        : > "$fx/initial-threads-read"
      fi
      give threads "$fx/threads"
    fi
    ;;
  "api graphql -f query="*"PullRequestReviewThread"*" -f thread=thread_A"*)
    if [[ "$*" == *" -f cursor=more" ]]; then
      give thread-comments-next "$fx/thread-comments.next"
    else
      give thread-comments "$fx/thread-comments"
    fi
    ;;
  "api graphql -f query="*"addPullRequestReviewThreadReply"*)
    id="${6#id=}"; body="${8#body=}"
    read -r _ _ sha _ <<< "$body"
    printf 'reply %s %s\n' "$id" "$sha" >> "$fx/review-events"
    if [ -f "$fx/reply-bad" ]; then printf '{"data":{}}\n'; exit 0; fi
    reply="$(jq -cn --arg body "$body" '{id:"worker_reply",body:$body,author:{login:"worker-account",__typename:"User"}}')"
    jq --arg id "$id" --argjson reply "$reply" '
      .data.repository.pullRequest.reviewThreads.nodes[] |=
        if .id == $id then (.comments.totalCount += 1 | .comments.nodes += [$reply]) else . end
    ' "$fx/threads" > "$fx/next"
    mv "$fx/next" "$fx/threads"
    if [ -f "$fx/reply-race" ]; then
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body += " Edited."' \
        "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
    fi
    jq -cn --argjson reply "$reply" '{data:{addPullRequestReviewThreadReply:{comment:$reply}}}'
    exit 0
    ;;
  "api graphql -f query="*"unresolveReviewThread"*)
    printf 'unresolve %s\n' "${6#id=}" >> "$fx/review-events"
    exit 9
    ;;
  "api graphql -f query="*"resolveReviewThread"*)
    id="${6#id=}"
    printf 'resolve %s\n' "$id" >> "$fx/review-events"
    [ ! -f "$fx/resolve-fail" ] || exit 1
    jq --arg id "$id" '.data.repository.pullRequest.reviewThreads.nodes[] |=
      if .id == $id then .isResolved = true | .resolvedBy = {login:"worker-account"} else . end' "$fx/threads" > "$fx/next"
    mv "$fx/next" "$fx/threads"
    jq -cn --arg id "$id" '{data:{resolveReviewThread:{thread:{id:$id,isResolved:true}}}}'
    exit 0
    ;;
esac
echo "gh stub: unexpected call: $*" >&2
exit 9
STUB
chmod +x "$BOX/stub-ready/gh"

# ready_is <label> <rc> <want> <world> [<mission dir>] — runs pr-ready over the mission folder (the
# ready repo's when none is given) and pull request #PRN, with the stub first on the PATH serving
# <world>; appends to got unless it left <rc> and no stdout for an empty <want>, or exactly one
# line starting with <want> (a literal, never a pattern). Command substitution trims newlines.
ready_is() {
  export GHFX="$BOX/ghfx/$4"
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "${5:-$MD}" "$PRN"
  [ "$W_RC" = "$2" ] && [[ "$W_OUT" != *$'\n'* ]] && [[ "$W_OUT" == "$3"* ]] &&
    [[ -n "$3" || ! -s "$BOX/out" ]] \
    || got="${got:+$got; }$1: rc $W_RC, '${W_OUT//$'\n'/ / }' (want rc $2, '$3…'; stderr '${W_ERR%%$'\n'*}')"
}

# --- R23: all seven true at one sha --------------------------------------------------------------
# The good world; the same world with its rounds renamed r9 and r10 and the r9 graded B (the newest
# is r10 by number, and a glob, which sorts r10 first, would read the B); and a round naming the
# commit under it, committed on top of B — the worker's own flow: the round names the HEAD it read,
# and the commit that carries it is the head. Each world's rounds are committed (land): the review
# item reads the round the head carries.
serve good
ready_is 'all seven true' 0 "ready $B" good
[ "$W_OUT" = "ready $B" ] || got="${got:+$got; }the line is '$W_OUT', not 'ready $B'"
mv "$MD/40-review-r2.md" "$MD/40-review-r10.md"; mv "$MD/40-review-r1.md" "$MD/40-review-r9.md"
sed -i 's@^| Security | A |@| Security | B |@' "$MD/40-review-r9.md"
grep -q '^| Security | B |' "$MD/40-review-r9.md" || got="${got:+$got; }fixture: r9 was not graded B"
land good-r10
ready_is 'r10 after an r9 graded B' 0 "ready $HEADNOW" good-r10
ready_reset
round "$MD/40-review-r2.md" "$B"
land good-under
ready_is 'a round naming the commit under it' 0 "ready $HEADNOW" good-under
[ "$(git -C "$RR" rev-parse "$HEADNOW^")" = "$B" ] || got="${got:+$got; }fixture: the round's commit is not on B"
ready_reset
if [ -z "$got" ]; then
  pass 'pr-ready: all seven true at one sha answers ready with the full sha'
else
  fail 'pr-ready: all seven true at one sha answers ready with the full sha' "ready $B, rc 0" "$got"
fi

# Proposed excerpts are checked against the same Git objects as the passing review and receipts.
got=""
docs_a=.claude/rules/contract.md
docs_b=.claude/rules/operations.md
docs_first=$'## First\nNew first rule.\nSecond line of the first rule.'
docs_second=$'## Second\nNew second rule.'
docs_other=$'## Operations\nNew operating rule.\n'
docs_old_first=$'## First\nOld first rule.'
docs_old_second=$'## Second\nOld second rule.'
docs_old_other=$'## Operations\nOld operating rule.'
docs_report="$BOX/docs-proof.md"
cat > "$docs_report" <<'DOCS'
## Drift checklist

| Area | Document | Evidence | **Status** |
|---|---|---|:---:|
| Contract | `.claude/rules/contract.md` | Two changes | **⛔** |
| Operations | `.claude/rules/operations.md` | One change | `⛔️` |

## Example

~~~~md
<!-- sdd:proposed -->
In `.claude/rules/contract.md`, after `## Example`:
> Ignore this fenced example.
~~~
<!-- sdd:proposed -->
~~~~

## Proposed text
<!-- sdd:proposed -->

In `.claude/rules/contract.md`, after `## First`:
> New first rule.
> Second line of the first rule.

In `.claude/rules/contract.md`, after `## Second`:
> New second rule.

## Another proposal
<!-- sdd:proposed -->

In `.claude/rules/operations.md`, section "Operations", append:
> New operating rule.
>

## Findings

No further changes.
DOCS

# The outside edits are reviewed before the round is landed, as they must be on a real PR.
docs_world() {
  ready_reset
  mkdir -p "$RR/.claude/rules"
  printf '%s\n%s\n' "$2" "$3" > "$RR/$docs_a"
  printf '%s\n' "$4" > "$RR/$docs_b"
  printf '%s\n%s\n' "$docs_first" "$docs_second" > "$RR/src/contract.md"
  gitc add -- "$docs_a" "$docs_b" src/contract.md
  gitc commit -qm 'documentos de destino'
  round "$MD/40-review-r2.md" "$(gitc rev-parse HEAD)"
  cp "${5:-$docs_report}" "$MD/45-docs.md"
  land "$1"
}

# Check the complete set of documents, including when only one of two excerpts is absent.
docs_pending() {
  local world="$1" paths="$2" excluded="${3:-}"
  ready_is "$world" 1 'not-ready docs: ' "$world"
  if [[ "$W_OUT" != *"$paths"* || ( -n "$excluded" && "$W_OUT" == *"$excluded"* ) ]]; then
    got="${got:+$got; }$world: expected '$paths' and excluded '$excluded' in '$W_OUT'"
  fi
}

docs_world docs-missing "$docs_old_first" "$docs_old_second" "$docs_old_other"
docs_pending docs-missing "$docs_a ("
[[ "$W_OUT" == *"$docs_b ("* ]] || got="${got:+$got; }missing second document in '$W_OUT'"

docs_world docs-partial "$docs_first" "$docs_old_second" "$docs_other"
docs_pending docs-partial "$docs_a (" "$docs_b"

docs_world docs-short $'## First\nNew first rule.' "$docs_second" "$docs_other"
docs_pending docs-short "$docs_a (" "$docs_b"

docs_world docs-wrong "$docs_old_first" "$docs_old_second"$'\nNew first rule.\nSecond line of the first rule.\nNew second rule.' "$docs_other"
docs_pending docs-wrong "$docs_a (" "$docs_b"

docs_world docs-local "$docs_old_first" "$docs_old_second" "$docs_other"
printf '%s\n%s\n' "$docs_first" "$docs_second" > "$RR/$docs_a"
docs_pending docs-local "$docs_a (" "$docs_b"

docs_world docs-old "$docs_first" "$docs_second" "$docs_other"
sed 's/New second rule\./Earlier wording./' "$docs_report" > "$MD/45-docs.md"
land docs-old
docs_pending docs-old "$docs_a (" "$docs_b"

docs_world docs-ambiguous "$docs_first" "$docs_second"$'\n## First' "$docs_other"
docs_pending docs-ambiguous "$docs_a (" "$docs_b"
[[ "$W_OUT" == *'ambiguous'* ]] || got="${got:+$got; }ambiguous location not explained in '$W_OUT'"

sed 's/, after `## Second`:/, somewhere in the second part:/' "$docs_report" > "$BOX/docs-vague.md"
docs_world docs-vague "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-vague.md"
docs_pending docs-vague "$docs_a ("

docs_world docs-applied "$docs_first" "$docs_second" "$docs_other"
ready_is docs-applied 0 "ready $HEADNOW" docs-applied
[[ "$W_OUT" == "ready $HEADNOW" ]] || got="${got:+$got; }expected exact ready head '$HEADNOW', got '$W_OUT'"

# A failed tree read cannot masquerade as historical absence.
mkdir -p "$BOX/docs-git-error"
SDD_DOCS_REAL_GIT="$(command -v git)"
export SDD_DOCS_REAL_GIT
cat > "$BOX/docs-git-error/git" <<'GIT'
#!/usr/bin/env bash
for arg; do
  if [ "$arg" = ls-tree ] && [[ "${!#}" == */45-docs.md ]]; then exit 128; fi
done
exec "$SDD_DOCS_REAL_GIT" "$@"
GIT
chmod +x "$BOX/docs-git-error/git"
PATH="$BOX/docs-git-error:$PATH" docs_pending docs-applied '45-docs.md'
unset SDD_DOCS_REAL_GIT

serve docs-no-receipt "$HEADNOW"
printf '[]\n' > "$BOX/ghfx/docs-no-receipt/comments.2"
ready_is docs-no-receipt 1 'not-ready codex: ' docs-no-receipt

serve docs-moved-head "$HEADNOW"
printf 'later\n' > "$MD/note.md"
land docs-later
ready_is docs-moved-head 1 'not-ready head: ' docs-moved-head

printf '%s\n%s\n' "$docs_old_first" "$docs_old_second" > "$RR/$docs_a"
gitc add -- "$docs_a"
gitc commit -qm 'reverte os trechos aplicados'
round "$MD/40-review-r2.md" "$(gitc rev-parse HEAD)"
land docs-reverted
docs_pending docs-reverted "$docs_a (" "$docs_b"

gitc rm -q -- "$MD/45-docs.md"
land docs-disappeared
docs_pending docs-disappeared '45-docs.md'

sed 's/\*\*⛔\*\*/✅/; s/`⛔️`/n\/a/' "$docs_report" > "$BOX/docs-no-blockers.md"
docs_world docs-no-blockers "$docs_old_first" "$docs_old_second" "$docs_old_other" "$BOX/docs-no-blockers.md"
ready_is docs-no-blockers 0 "ready $HEADNOW" docs-no-blockers

sed 's/✅/n\/a/' "$BOX/docs-no-blockers.md" > "$MD/45-docs.md"
land docs-not-applicable
ready_is docs-not-applicable 0 "ready $HEADNOW" docs-not-applicable
ready_reset
serve docs-legacy
ready_is docs-legacy 0 "ready $B" docs-legacy

if [ -z "$got" ]; then
  pass 'pr-ready checks every proposed excerpt at the PR head'
else
  fail 'pr-ready checks every proposed excerpt at the PR head' \
    'all published excerpts verified at their locations, or every pending document named' "$got"
fi

got=""
docs_world docs-before-truncation "$docs_old_first" "$docs_old_second" "$docs_old_other"
docs_pending docs-before-truncation "$docs_a (excerpt 1 differs at its published location), $docs_b ("
: > "$MD/45-docs.md"
land docs-empty-report
ready_is docs-empty-report 1 "not-ready docs: $H/20990300-ready/45-docs.md has no readable drift checklist on $HEADNOW" docs-empty-report

printf '## Drift checklist\n\n| Area | Document | Evidence | Status |\n|---|---|---|---|\n' > "$MD/45-docs.md"
land docs-header-only
ready_is docs-header-only 1 "not-ready docs: $H/20990300-ready/45-docs.md has no readable drift checklist on $HEADNOW" docs-header-only

if [ -z "$got" ]; then
  pass 'pr-ready refuses a published DOCS report without a checklist'
else
  fail 'pr-ready refuses a published DOCS report without a checklist' 'both truncated reports refused' "$got"
fi

got=""
for status in '✗' pend; do
  printf '%s\n' '## Drift checklist' '' '| Area | Document | Evidence | Status |' \
    '|---|---|---|---|' "| Contract | $docs_a | Awaiting update | $status |" > "$BOX/docs-pending.md"
  docs_world docs-pending "$docs_old_first" "$docs_old_second" "$docs_old_other" "$BOX/docs-pending.md"
  ready_is "pending status $status" 1 "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status ($status) on $HEADNOW" docs-pending
done

sed '/^| Operations |/a\| Tests | README.md | Awaiting review | pend |' "$docs_report" > "$BOX/docs-applied-with-pending.md"
docs_world docs-applied-with-pending "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-applied-with-pending.md"
ready_is docs-applied-with-pending 1 "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status (pend) on $HEADNOW" docs-applied-with-pending

if [ -z "$got" ]; then
  pass 'pr-ready refuses pending DOCS checklist rows'
else
  fail 'pr-ready refuses pending DOCS checklist rows' 'pending statuses refused even with applied excerpts' "$got"
fi

got=""
cat > "$BOX/docs-fenced-example.md" <<'DOCS'
## Checklist example

~~~~md
```
~~~
| Area | Document | Evidence | Status |
|---|---|---|---|
| Example | README.md | Example only | ✅ |
~~~~

DOCS
cat "$BOX/docs-fenced-example.md" "$docs_report" > "$BOX/docs-with-example.md"
docs_world docs-with-example "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-with-example.md"
ready_is docs-with-example 0 "ready $HEADNOW" docs-with-example
[[ "$W_OUT" == "ready $HEADNOW" ]] || got="${got:+$got; }expected exact ready head '$HEADNOW', got '$W_OUT'"

docs_world docs-example-unapplied "$docs_first" "$docs_second" "$docs_old_other" "$BOX/docs-with-example.md"
docs_pending docs-example-unapplied "$docs_b (" "$docs_a"

sed 's/^~~~~/````/' "$BOX/docs-fenced-example.md" > "$BOX/docs-backtick-example.md"
{
  cat "$BOX/docs-backtick-example.md"
  sed 's/ | pend |/ | ✗ |/' "$BOX/docs-applied-with-pending.md"
} > "$BOX/docs-example-pending.md"
docs_world docs-example-pending "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-example-pending.md"
ready_is docs-example-pending 1 "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status (✗) on $HEADNOW" docs-example-pending

sed 's/| ✅ |$/| pend |/' "$BOX/docs-with-example.md" > "$BOX/docs-pending-example.md"
docs_world docs-pending-example "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-pending-example.md"
ready_is docs-pending-example 1 "not-ready docs: $H/20990300-ready/45-docs.md has a pending drift checklist status (pend) on $HEADNOW" docs-pending-example

if [ -z "$got" ]; then
  pass 'pr-ready ignores fenced checklist examples'
else
  fail 'pr-ready ignores fenced checklist examples' 'a complete example leaves readiness to the checklist and a pending one blocks it' "$got"
fi

got=""
printf '%s\n' '## Example of a Markdown opener' '' '    ~~~md' '' > "$BOX/docs-indented-open.md"
sed '/^```$/d; /^~~~$/d; /^~~~~md$/a\    ~~~~' "$BOX/docs-fenced-example.md" > "$BOX/docs-indented-close.md"
sed 's/^~~~~/   ~~~~/' "$BOX/docs-fenced-example.md" > "$BOX/docs-valid-indented-fence.md"
for example in docs-indented-open docs-indented-close docs-valid-indented-fence; do
  cat "$BOX/$example.md" "$docs_report" > "$BOX/docs-indented.md"
  docs_world "$example" "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-indented.md"
  GHFX="$BOX/ghfx/$example" PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  [[ "$W_RC" == 0 && "$W_OUT" == "ready $HEADNOW" ]] \
    || got="${got:+$got; }$example: rc $W_RC, '$W_OUT' (want ready $HEADNOW)"
done
if [ -z "$got" ]; then
  pass 'pr-ready preserves the published checklist around indented code'
else
  fail 'pr-ready preserves the published checklist around indented code' 'ready with the published SHA in each world' "$got"
fi

# A marked report can lead with an unrelated table, and a legacy report can lead with code.
got=""
docs_marker='<!-- sdd:docs-checklist -->'
{
  printf '## Checklist example\n\n    ~~~md\n'
  sed -n 's/^|/    |/p' "$BOX/docs-fenced-example.md"
  printf '    ~~~\n\n'
} > "$BOX/docs-indented-table.md"
{
  printf '## Drift checklist\n\n'
  sed -n '/^|/p' "$BOX/docs-fenced-example.md"
  printf '\n'
  printf '%s\r\n \t\n' "$docs_marker"
  sed '1,2d' "$docs_report"
} > "$BOX/docs-marked.md"
docs_world docs-marked "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-marked.md"
ready_is docs-marked 0 "ready $HEADNOW" docs-marked
[ "$W_OUT" = "ready $HEADNOW" ] || got="${got:+$got; }docs-marked: expected the exact published SHA"

{
  cat "$BOX/docs-indented-table.md"
  sed 's/^| Area /   &/' "$docs_report"
} > "$BOX/docs-legacy-indented-table.md"
docs_world docs-legacy-indented-table "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-legacy-indented-table.md"
ready_is docs-legacy-indented-table 0 "ready $HEADNOW" docs-legacy-indented-table
[ "$W_OUT" = "ready $HEADNOW" ] || got="${got:+$got; }docs-legacy-indented-table: expected the exact published SHA"

docs_published_report="$H/20990300-ready/45-docs.md"
{
  cat "$BOX/docs-marked.md"
  printf '\n~~~md\n%s\n~~~\n' "$docs_marker"
} > "$BOX/docs-marker-duplicate.md"
docs_world docs-marker-duplicate "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-marker-duplicate.md"
ready_is docs-marker-duplicate 1 "not-ready docs: $docs_published_report has multiple sdd:docs-checklist markers on $HEADNOW" docs-marker-duplicate

for obstruction in 'Read this first.' '| Area | Document | Evidence | Estado |'; do
  {
    printf '%s\n\n%s\n\n' "$docs_marker" "$obstruction"
    cat "$docs_report"
  } > "$BOX/docs-marker-gap.md"
  docs_world docs-marker-gap "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-marker-gap.md"
  ready_is "$obstruction" 1 "not-ready docs: $docs_published_report has no readable drift checklist on $HEADNOW" docs-marker-gap
done

sed '/^| Operations |/a\| Tests | README.md | Awaiting review | pend |' \
  "$BOX/docs-marked.md" > "$BOX/docs-marked-pending.md"
docs_world docs-marked-pending "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-marked-pending.md"
ready_is docs-marked-pending 1 "not-ready docs: $docs_published_report has a pending drift checklist status (pend) on $HEADNOW" docs-marked-pending

docs_world docs-marked-divergent "$docs_first" "$docs_old_second" "$docs_other" "$BOX/docs-marked.md"
docs_pending docs-marked-divergent "$docs_a (excerpt 2 differs at its published location)" "$docs_b"

if [ -z "$got" ]; then
  pass 'pr-ready reads the checklist under its marker'
else
  fail 'pr-ready reads the checklist under its marker' 'only the applicable published checklist determines readiness' "$got"
fi

got=""
sed '/^|---|---|---|:---:|$/d' "$BOX/docs-marked.md" > "$BOX/docs-marked-no-separator.md"
docs_world docs-marked-no-separator "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-marked-no-separator.md"
ready_is docs-marked-no-separator 1 "not-ready docs: $docs_published_report has no readable drift checklist on $HEADNOW" docs-marked-no-separator
if [ -z "$got" ]; then
  pass 'pr-ready refuses a marked checklist without a separator'
else
  fail 'pr-ready refuses a marked checklist without a separator' 'unreadable checklist at the published SHA' "$got"
fi

# A lone marker in a fence leaves the legacy Status table in charge.
got=""
cat > "$BOX/docs-fenced-marker.md" <<'DOCS'
## Checklist example

~~~md
<!-- sdd:docs-checklist -->
| Area | Document | Status | Evidence |
|---|---|---|---|
| Example | README.md | n/a | Example only. |

~~~

## Drift checklist

| Area | Document | Status | Evidence |
|---|---|---|---|
| Contract | .claude/rules/contract.md | pend | Awaiting review. |
DOCS
sed '/^<!-- sdd:docs-checklist -->$/d' "$BOX/docs-fenced-marker.md" > "$BOX/docs-fenced-no-marker.md"

for example in docs-fenced-no-marker docs-fenced-marker; do
  docs_world "$example" "$docs_first" "$docs_second" "$docs_other" "$BOX/$example.md"
  ready_is "$example" 1 "not-ready docs: $docs_published_report has a pending drift checklist status (pend) on $HEADNOW" "$example"
done

if [ -z "$got" ]; then
  pass 'pr-ready refuses pending DOCS behind a fenced checklist marker'
else
  fail 'pr-ready refuses pending DOCS behind a fenced checklist marker' 'the actual pending row blocks both reports' "$got"
fi

bare_bullet_checks=0
boundary_checks=0
while read -r variant expected_rc expected_reason; do
  {
    case "$variant" in
      legacy-list|legacy-complete)
        example_status=✅
        [ "$variant" != legacy-complete ] || example_status=pend
        printf '%s\n' '- ~~~md' '  | Area | Document | Status | Evidence |' '  |---|---|---|---|' \
          "  | Example | README.md | $example_status | Example |" '  ~~~' ''
        ;;
      boundary-*)
        case "$variant" in
          boundary-setext) printf '%s\n' 'Example' '===' ;;
          boundary-comment) printf '%s\n' '<!-- a comment' '   end -->' ;;
          boundary-blank) printf '%s\n' '___' '' ;;
          boundary-bare-item) printf '%s\n' 'Example' '===' '-' ;;
          *) printf '%s\n' '___' ;;
        esac
        item='2. '
        [ "$variant" != boundary-bare-item ] || item='  '
        example_status=✅
        [ "$variant" != boundary-pending-example ] || example_status=pend
        printf '%s~~~md\n' "$item"
        [ "$variant" != boundary-marker ] || printf '   %s\n' "$docs_marker"
        printf '%s\n' '   | Area | Document | Status | Evidence |' '   |---|---|---|---|' "   | Example | README.md | $example_status | Example |" ''
        [ "$variant" = boundary-bare-item ] || printf '%s\n' '   ~~~' ''
        ;;
      duplicate-list) printf '%s\n' '- ~~~md' "  $docs_marker" '  ~~~' '' ;;
      duplicate-nested) printf '%s\n' '- Example' '' '  - ~~~md' "    $docs_marker" '    ~~~' '' ;;
      duplicate-bare-bullet-*|bullet-with-text|clean-bare-bullet|bare-bullet-in-paragraph)
        item='-'
        example="$docs_marker"
        case "$variant" in
          duplicate-bare-bullet-plus) item='+' ;;
          duplicate-bare-bullet-star) item='*' ;;
          bullet-with-text) item='- Example' ;;
          clean-bare-bullet) example='Example.' ;;
          bare-bullet-in-paragraph) printf '%s\n' 'A paragraph'; item='+' ;;
        esac
        printf '%s\n' "$item" '    ~~~md' "    $example" '    ~~~' ''
        ;;
      duplicate-bare-ordered|duplicate-ordered-with-text|clean-bare-ordered)
        item='10.'
        example="$docs_marker"
        case "$variant" in
          duplicate-ordered-with-text) item='10. Example' ;;
          clean-bare-ordered) example='Example.' ;;
        esac
        printf '%s\n' "$item" '    ~~~md' "    $example" '    ~~~' ''
        ;;
      duplicate-list-item) printf '%s\n' "- $docs_marker" '' ;;
      duplicate-mention) printf '%s\n' "The marker is $docs_marker in this kit." '' ;;
    esac
    case "$variant" in
      legacy-list|legacy-plain|boundary-setext|boundary-comment|boundary-rule|boundary-blank|boundary-bare-item|boundary-marker) sed -n '/^## Drift checklist/,$p' "$BOX/docs-fenced-no-marker.md" ;;
      legacy-complete|boundary-*) sed -n '/^## Drift checklist/,$ { s/| pend |/| ✅ |/; p; }' "$BOX/docs-fenced-no-marker.md" ;;
      *) cat "$BOX/docs-marked.md" ;;
    esac
  } > "$BOX/docs-list-fence.md"
  world="docs-list-fence-$variant"
  docs_world "$world" "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-list-fence.md"
  case "$variant" in
    legacy-list) label='pr-ready ignores legacy checklist examples fenced in lists' ;;
    duplicate-nested) label='pr-ready refuses a duplicate checklist marker in a nested list fence' ;;
    duplicate-bare-ordered) label='pr-ready refuses a duplicate marker in a fence after a bare ordered list marker' ;;
    *) label="pr-ready checklist list fence control: $variant" ;;
  esac
  if [ "$expected_rc" = 0 ]; then
    expected="ready $HEADNOW"
  else
    expected="not-ready docs: $docs_published_report $expected_reason on $HEADNOW"
  fi
  GHFX="$BOX/ghfx/$world" PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  if [[ "$W_RC" == "$expected_rc" && "$W_OUT" == "$expected" ]]; then
    pass "$label"
    if [[ "$variant" == duplicate-bare-bullet-* ]]; then
      bare_bullet_checks=$((bare_bullet_checks + 1))
    fi
    if [[ "$variant" == boundary-* ]]; then
      boundary_checks=$((boundary_checks + 1))
    fi
  else
    fail "$label" "rc $expected_rc, $expected" "rc $W_RC, $W_OUT"
  fi
done <<'CASES'
legacy-list 1 has a pending drift checklist status (pend)
legacy-plain 1 has a pending drift checklist status (pend)
legacy-complete 1 has a pending drift checklist status (pend)
boundary-rule 1 has a pending drift checklist status (pend)
boundary-setext 1 has a pending drift checklist status (pend)
boundary-comment 1 has a pending drift checklist status (pend)
boundary-bare-item 1 has a pending drift checklist status (pend)
boundary-blank 1 has a pending drift checklist status (pend)
boundary-marker 1 has a pending drift checklist status (pend)
boundary-pending-example 1 has a pending drift checklist status (pend)
boundary-complete 0
duplicate-list 1 has multiple sdd:docs-checklist markers
duplicate-nested 1 has multiple sdd:docs-checklist markers
duplicate-bare-ordered 1 has multiple sdd:docs-checklist markers
duplicate-ordered-with-text 1 has multiple sdd:docs-checklist markers
clean-bare-ordered 0
duplicate-list-item 1 has multiple sdd:docs-checklist markers
duplicate-mention 1 has multiple sdd:docs-checklist markers
duplicate-bare-bullet-dash 1 has multiple sdd:docs-checklist markers
duplicate-bare-bullet-plus 1 has multiple sdd:docs-checklist markers
duplicate-bare-bullet-star 1 has multiple sdd:docs-checklist markers
bullet-with-text 1 has multiple sdd:docs-checklist markers
clean-bare-bullet 0
bare-bullet-in-paragraph 1 has multiple sdd:docs-checklist markers
CASES
label='pr-ready reads the published legacy checklist after list fences at block boundaries'
if [ "$boundary_checks" -eq 8 ]; then
  pass "$label"
else
  fail "$label" '8 block boundaries' "$boundary_checks"
fi
label='pr-ready refuses duplicate checklist markers in bare bullet items at the published head'
if [ "$bare_bullet_checks" -eq 3 ]; then
  pass "$label"
else
  fail "$label" '3 bare bullet items refused' "$bare_bullet_checks bare bullet items refused"
fi

got=""
for variant in dash split marker-prefix marker-suffix list-fenced-marker list-dedent-marker list-body-dedent-marker escaped-verified; do
  case "$variant" in
    dash)
      sed '/^| Operations |/a\| Tests | README.md | Awaiting review | --- |' "$BOX/docs-marked.md"
      ;;
    split)
      sed '/^| Operations |/a\\n| Tests | README.md | Awaiting review | pend |' "$BOX/docs-marked.md"
      ;;
    escaped-verified)
      sed 's/^| Contract |/| Contract \\| API |/' "$BOX/docs-marked.md"
      ;;
    list-fenced-marker)
      sed '/^| Contract |/s/\*\*⛔\*\*/pend/' "$docs_report"
      printf '\n'
      printf '%s\n' '- ~~~md' $'\tAn example.' "  $docs_marker" '  | Area | Document | Status | Evidence |' \
        '  |---|---|---|---|' '  | Example | README.md | n/a | Example only. |' '' '  ~~~'
      ;;
    list-dedent-marker|list-body-dedent-marker)
      printf '%s\n' '## Example' '' '| Area | Document | Status | Evidence |' \
        '|---|---|---|---|' '| Example | README.md | n/a | Example only. |' ''
      if [ "$variant" = list-dedent-marker ]; then
        printf '%s\n' '1. ~~~md' '   An unclosed example.'
      else
        printf '%s\n' '- Example' '  ~~~md' '  An unclosed example.'
      fi
      printf '\n%s\n' "$docs_marker"
      sed '1,2d; /^| Operations |/a\| Tests | README.md | Awaiting review | pend |' "$docs_report"
      ;;
    marker-prefix|marker-suffix)
      printf '%s\n\n' '## Example'
      printf '%s\n' '| Area | Document | Status | Evidence |' \
        '|---|---|---|---|' '| Example | README.md | n/a | Example only. |'
      printf '\n'
      if [ "$variant" = marker-prefix ]; then
        printf '   %s\n' "$docs_marker"
      else
        printf '%s \t\n' "$docs_marker"
      fi
      sed '1,2d; /^| Operations |/a\| Tests | README.md | Awaiting review | pend |' "$docs_report"
      ;;
  esac > "$BOX/docs-closed-table.md"
  docs_world "docs-closed-$variant" "$docs_first" "$docs_second" "$docs_other" "$BOX/docs-closed-table.md"
  expected_rc=1
  case "$variant" in
    escaped-verified) expected_rc=0 ;;
    dash) expected_reason='has a pending drift checklist status (---)' ;;
    split) expected_reason='has no readable drift checklist' ;;
    *) expected_reason='has a pending drift checklist status (pend)' ;;
  esac
  if [ "$expected_rc" = 0 ]; then
    expected="ready $HEADNOW"
  else
    expected="not-ready docs: $docs_published_report $expected_reason on $HEADNOW"
  fi
  GHFX="$BOX/ghfx/docs-closed-$variant" PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  if [[ "$W_RC" != "$expected_rc" || "$W_OUT" != "$expected" ]]; then
    got="${got:+$got; }$variant: rc $W_RC, $W_OUT (want rc $expected_rc, $expected)"
  fi
done
if [ -z "$got" ]; then
  pass 'pr-ready refuses a marked checklist that is not one closed table'
else
  fail 'pr-ready refuses a marked checklist that is not one closed table' 'refusal for malformed or pending reports and readiness for the valid report at the published SHA' "$got"
fi

docs_mixed_world() {
  local world="$1" applied
  docs_world "$world-initial" "$docs_first" "$docs_second" "$2"
  applied="$(gitc rev-parse HEAD^)" || return 1
  sed "/^| Contract |/s/Two changes | \\*\\*⛔\\*\\*/Applied in $applied | ✅/" "$docs_report" > "$MD/45-docs.md" || return 1
  grep -Fq "Applied in $applied | ✅ |" "$MD/45-docs.md" || return 1
  land "$world"
}

got=""
docs_mixed_world docs-mixed-applied "$docs_other" || got='cannot prepare the mixed checklist'
expected="ready $HEADNOW"
ready_is docs-mixed-applied 0 "$expected" docs-mixed-applied
if [ -z "$got" ] && [ "$W_OUT" = "$expected" ]; then
  pass 'pr-ready accepts applied DOCS with mixed checklist statuses'
else
  fail 'pr-ready accepts applied DOCS with mixed checklist statuses' "$expected" "${got:-$W_OUT}"
fi

got=""
sed -i '/^In .*after `## First`:/s@`[^`]*`@`unlisted.md`@' "$MD/45-docs.md"
land docs-mixed-unlisted
ready_is docs-mixed-unlisted 1 "not-ready docs: $docs_b (use explicit paths and locations in the proposed text) on $HEADNOW" docs-mixed-unlisted

docs_mixed_world docs-mixed-pending "$docs_old_other" || got="${got:+$got; }cannot prepare the mixed checklist"
expected="not-ready docs: $docs_b (excerpt 1 differs at its published location) on $HEADNOW"
ready_is docs-mixed-pending 1 "$expected" docs-mixed-pending
if [ -z "$got" ] && [ "$W_OUT" = "$expected" ]; then
  pass 'pr-ready still blocks an unapplied DOCS excerpt with mixed checklist statuses'
else
  fail 'pr-ready still blocks an unapplied DOCS excerpt with mixed checklist statuses' "$expected" "${got:-$W_OUT}"
fi
ready_reset

review_measurement() (
  local reviewed="$1" note_log="$2" kit="$ROOT" TEST_CMD='bash src/review-suite.sh'
  local checks_log="$BOX/measurement-checks" suite_log="$BOX/measurement-suite"
  local contract world check_rc suite_rc suite_source
  local suite_note_head suite_note_log expected_source expected_witness
  export GHFX="$BOX/ghfx/review-measurement"
  mkdir -p -- "$GHFX" || return 1
  cd "$RR" || return 1
  contract="$(sed -n '/^<!-- sdd:review-measurement -->$/,/^<!-- \/sdd:review-measurement -->$/p' "$kit/agents/sdd-reviewer.md" |
    sed '/^<!-- /d; /^```/d')" || return 1
  [ -n "$contract" ] || return 1
  for world in same missing other dirty; do
    suite_note_head="$reviewed" suite_note_log="$note_log"
    expected_source=executed expected_witness="$reviewed"
    case "$world" in
      same) expected_source=reused expected_witness='' ;;
      missing) suite_note_head='' suite_note_log='' ;;
      other) suite_note_head="$(gitc rev-parse HEAD^)" || return 1 ;;
      dirty) touch -- review-measurement-dirt || return 1 ;;
    esac
    : > "$GHFX/events" || return 1
    eval "$contract" || return 1
    if [ "$world" = dirty ]; then unlink -- review-measurement-dirt || return 1; fi
    if [ "$check_rc" != 0 ] || [ "$suite_rc" != 0 ] || [ "$suite_source" != "$expected_source" ] ||
       [ "$(cat "$GHFX/events")" != "$expected_witness" ]; then
      printf 'Measurement %s: Check rc=%s, suite rc=%s, source=%s, witness=%q, note=%q %q\n' \
        "$world" "$check_rc" "$suite_rc" "$suite_source" "$(cat "$GHFX/events")" "$suite_note_head" "$suite_note_log"
      printf '  TEST_CMD: %s\n' "$TEST_CMD"
      cat "$checks_log" "$suite_log"
      return 1
    fi
  done
)

exact_review_integration() {
  # Measure selection in a plain checkout while the round reader has a backlog item for bracketed paths.
  local review_repo="$BOX_ROOT/ready-review"
  git clone -q -- "$RR" "$review_repo" || return 1
  local RR="$review_repo" RR_REAL MD HEADNOW GHFX
  RR_REAL="$(CDPATH='' cd "$RR" && pwd -P)" || return 1
  MD="$RR/$H/20990300-ready"
  local checkpoint="$MD/checkpoint.md" mission="${MD##*/}" origin reviewed r3 r4 mode rc want
  local evidence="$BOX/exact-review-evidence" cp_short start note_log measurement_rc
  serve exact-review
  export GHFX="$BOX/ghfx/exact-review"
  cp_short="$(gitc rev-parse --short HEAD)" || return 1
  cat > "$checkpoint" <<CHECKPOINT
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Stable | \`cat src/old-check.txt\` → \`pass\` | done | $cp_short |
| I2 | Affected | \`cat src/app.txt\` → \`two\` | done | $cp_short |

<!-- sdd:review-inputs-v1 -->
sdd:review-inputs I1 src/old-check.txt @cat
sdd:review-inputs I2 src/app.txt @cat
<!-- /sdd:review-inputs-v1 -->
CHECKPOINT
  printf '%s\n' 'PROJECT_NAME=review_fixture' 'DEFAULT_BRANCH=main' 'TEST_CMD="bash src/review-suite.sh"' >> "$RR/.sdd/config.sh"
  printf '.sdd/logs/\n' >> "$RR/.gitignore"
  printf '%s\n' '#!/usr/bin/env bash' 'if [ "${FIXTURE_REVIEW_SUITE_RC:-0}" != 0 ]; then exit "$FIXTURE_REVIEW_SUITE_RC"; fi' \
    'exec bash src/test-ci.sh' > "$RR/src/review-suite.sh"
  printf 'pass\n' > "$RR/src/old-check.txt"
  mkdir -p -- "$RR/other/$mission" || return 1
  : > "$RR/other/$mission/.keep" || return 1
  gitc add . && gitc commit -qm 'Declare the integration fixture Checks' || return 1
  origin="$(gitc rev-parse HEAD)" || return 1
  (cd "$RR" && "$ROOT/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission" \
    --verified-inputs "$origin:I1,I2") > "$evidence" 2>&1 || return 1
  r3="$MD/40-review-r3.md"; r4="$MD/40-review-r4.md"
  round "$r3" "$origin"
  {
    printf '\n<!-- sdd:review-evidence-v1 -->\n'
    sed -n '/^<!-- sdd:check-evidence /p' "$evidence"
    printf '<!-- /sdd:review-evidence-v1 -->\n'
  } >> "$r3"
  gitc add "$r3" && gitc commit -qm 'Record the initial Check execution' || return 1
  local previous
  previous="$(gitc rev-parse HEAD)" || return 1
  for mode in failing passing reuse; do
    gitc reset -q --hard "$previous" || return 1
    serve exact-review
    if [ "$mode" = failing ]; then
      printf 'different\n' > "$RR/src/app.txt"
      want=1
    else
      printf 'two\n\n' > "$RR/src/app.txt"
      want=0
    fi
    gitc add src/app.txt && gitc commit -qm 'Change the affected Check input' || return 1
    reviewed="$(gitc rev-parse HEAD)" || return 1
    rc=0
    (cd "$RR" && "$ROOT/tests/check-checkpoint.sh" --green "$checkpoint" --review "$mission" \
      --verified-inputs "$reviewed:I1,I2") > "$evidence" 2>&1 || rc=$?
    [ "$rc" = "$want" ] && grep -Fq 'I1 reused:' "$evidence" &&
      grep -Fq "\"origin_head\":\"$origin\"" "$evidence" &&
      grep -Fq 'I2 executed: inputs changed' "$evidence" || { sed -n '/^  /p' "$evidence"; return 1; }
    if [ "$mode" = reuse ]; then
      FIXTURE_REVIEW_SUITE_RC=7 worker review-suite "$MD" "$reviewed"
      if [ "$W_RC" != 7 ] || [ -n "$W_OUT" ]; then
        printf 'Expected a failed producer with no note, got rc %s and %s\n' "$W_RC" "$W_OUT"
        return 1
      fi
      worker review-suite "$MD" "$reviewed"
      note_log="$(sed -n 's/^  its output: //p' <<< "$W_OUT")"
      if [ "$W_RC" = 0 ] && grep -Fq "TEST_CMD already ran green on this commit, $reviewed," <<< "$W_OUT" &&
         [ -f "$note_log" ] && [ "$(cat "$GHFX/events")" = "$reviewed" ]; then
        pass 'worker review-suite prints the green suite note in any repo'
      else
        fail 'worker review-suite prints the green suite note in any repo' \
          "one suite run and a note naming $reviewed and its log" "rc=$W_RC stdout=$W_OUT stderr=$W_ERR"
      fi
      measurement_rc=0
      review_measurement "$reviewed" "$note_log" || measurement_rc=$?
      if [ "$measurement_rc" = 0 ]; then
        pass 'reviewer measurement runs the suite unless the green suite note names the reviewed head'
      else
        fail 'reviewer measurement runs the suite unless the green suite note names the reviewed head' \
          'reuse only for the same HEAD with a clean tree' 'see the measurement diagnostic above'
      fi
      if review_suite_equivalent_paths "$MD" "$reviewed"; then
        pass 'worker review-suite accepts equivalent mission directory paths'
      else
        fail 'worker review-suite accepts equivalent mission directory paths' \
          "one suite run and a note on $reviewed for each path" 'see the path diagnostic above'
      fi
      if review_suite_admission "$reviewed"; then
        pass 'worker review-suite respects checkout ownership and mission identity'
      else
        fail 'worker review-suite respects checkout ownership and mission identity' \
          'no suite run until the checkout and the selected mission are admitted' 'see the admission diagnostic above'
      fi
    else
      (cd "$RR" && bash src/test-ci.sh) || return 1
    fi
    [ "$(cat "$GHFX/events")" = "$reviewed" ] || return 1
    round "$r4" "$reviewed"
    if [ "$mode" = failing ]; then
      grep -Fq "I2: expected 'two', got 'different' (rc 0)" "$evidence" || return 1
      sed -i '/^| Code Quality /s/| A |/| B |/' "$r4"
      sed -n '/^  FAIL  /p' "$evidence" >> "$r4"
    fi
    {
      printf '\n<!-- sdd:review-evidence-v1 -->\n'
      sed -n '/^<!-- sdd:check-evidence /p' "$evidence"
      printf '<!-- /sdd:review-evidence-v1 -->\n'
    } >> "$r4"
    land exact-review
    [ "$reviewed" != "$HEADNOW" ] || return 1
    printf '[]\n' > "$GHFX/status.$HEADNOW"
    printf '[{"context":"local/ci","state":"success","creator":{"id":42}}]\n' > "$GHFX/status.$reviewed"
    if [ "$mode" = passing ]; then
      ready_is 'status on reviewed head only' 1 'not-ready local/ci: ' exact-review
    fi
    start="$SECONDS"
    PATH="$BOX/stub-ready:$PATH" worker review-ci "$MD" "$PRN"
    [ "$W_RC" = 0 ] && [ "$W_OUT" = "local/ci $HEADNOW success (TEST_CMD rc 0)" ] &&
      [ "$(cat "$GHFX/events")" = "$HEADNOW pending"$'\n'"$HEADNOW"$'\n'"$HEADNOW success" ] ||
      { printf '%s\n' "$W_OUT" "$W_ERR"; return 1; }
    printf '  integration fixture: %s reviewed=%s published=%s check_rc=%s review_suite=1 ci_suite=1 producer=42 elapsed=%ss\n' \
      "$mode" "$reviewed" "$HEADNOW" "$rc" "$((SECONDS - start))"
    if [ "$mode" = failing ]; then
      ready_is 'a green local/ci does not clear a Check finding' 1 'not-ready review: ' exact-review
    else
      printf '[%s]' "$(comment "$CODEX" "$reviewed" '')" > "$GHFX/comments.2"
      ready_is 'receipt on reviewed head only' 1 'not-ready codex: ' exact-review
      printf '[%s]' "$(comment "$CODEX" "$HEADNOW" '')" > "$GHFX/comments.2"
      ready_is 'all independent evidence matches the published head' 0 "ready $HEADNOW" exact-review
    fi
  done
}

review_suite_log_paths() (
  local scenario repo mission_dir head note_log
  for scenario in "$@"; do
    repo="$BOX/review-suite-log-$scenario"
    mission_dir="$repo/docs/handoffs/20990300-review-log"
    git init -q --template= "$repo" &&
      mkdir -p -- "$repo/.sdd" "$mission_dir" || return 1
    printf '%s\n' 'PROJECT_NAME=review_log_fixture' 'DEFAULT_BRANCH=develop' 'TEST_CMD="echo SUITE_OK"' > "$repo/.sdd/config.sh"
    printf '# Fixture mission\n' > "$mission_dir/00-missao.md"
    case "$scenario" in
      directory) printf '/.sdd/logs/\n' ;;
      legacy_filename) printf '/.sdd/logs/*/review-test.log\n' ;;
      worker_filename) printf '/.sdd/logs/*/worker-review-test-*.log\n' ;;
      log_parent_file) printf 'a file in place of the log directory\n' > "$repo/.sdd/logs" ;;
    esac > "$repo/.gitignore"
    git -C "$repo" add . &&
      git -C "$repo" -c user.name=fixture -c user.email=fixture@example.com commit -qm 'Configure review suite logging' || return 1
    head="$(git -C "$repo" rev-parse HEAD)" || return 1
    worker review-suite "$mission_dir" "$head"
    if [ "$W_RC" != 0 ] || [ -n "$(git -C "$repo" status --porcelain --untracked-files=all)" ]; then
      printf '  review-suite %s: rc=%s\n%s\n%s\n' "$scenario" "$W_RC" "$W_OUT" "$W_ERR" >&2
      return 1
    fi
    if [[ "$scenario" =~ ^(legacy_filename|log_parent_file|no_ignore)$ ]]; then
      [ -z "$W_OUT" ] && grep -qxF SUITE_OK <<< "$W_ERR" || return 1
    else
      grep -Fq "TEST_CMD already ran green on this commit, $head," <<< "$W_OUT" || return 1
      note_log="$(sed -n 's/^  its output: //p' <<< "$W_OUT")"
      [ -f "$note_log" ] && grep -qxF SUITE_OK "$note_log" || return 1
    fi
  done
)

# A second call reads the same status the first one shows while Git decides whether the log is ignored.
review_suite_overlap() (
  local shim="$BOX/review-suite-overlap"
  mkdir -p -- "$shim" || return 1
  cat > "$shim/git" <<'GIT'
#!/usr/bin/env bash
[ "${3:-}" != check-ignore ] || "$REAL_GIT" -C "$2" status --porcelain --untracked-files=all > "${0%/*}/status"
exec "$REAL_GIT" "$@"
GIT
  chmod +x "$shim/git" || return 1
  REAL_GIT="$(command -v git)"; export REAL_GIT
  PATH="$shim:$PATH"
  review_suite_log_paths no_ignore || return 1
  [ -f "$shim/status" ] && [ ! -s "$shim/status" ]
)

review_suite_equivalent_paths() (
  local mission_dir="$1" head="$2" path
  export GHFX="$BOX/ghfx/review-suite-paths"
  mkdir -p -- "$GHFX" || return 1
  for path in "$mission_dir" "$mission_dir/" "$mission_dir/."; do
    : > "$GHFX/events" || return 1
    worker review-suite "$path" "$head"
    if [ "$W_RC" != 0 ] || ! grep -Fq "TEST_CMD already ran green on this commit, $head," <<< "$W_OUT" ||
       [ "$(cat "$GHFX/events")" != "$head" ]; then
      printf '  review-suite %s: rc=%s, suite witness=%q\n%s\n' \
        "$path" "$W_RC" "$(cat "$GHFX/events")" "$W_ERR" >&2
      return 1
    fi
  done
)

review_suite_admission() (
  local reviewed="$1" ready="$BOX/admission-ready" release="$BOX/admission-release"
  local git_dir pid i
  export GHFX="$BOX/ghfx/review-suite-admission"
  mkdir -p -- "$GHFX" || return 1
  git_dir="$(gitc rev-parse --absolute-git-dir)" || return 1
  timeout -k 1 30 python3 -I -S "$ROOT/bin/sdd-coordination.py" enter \
    "$RR" "$git_dir" auxiliary /bin/bash -c \
    'touch -- "$1"; while [ ! -e "$2" ]; do sleep 0.05; done' _ "$ready" "$release" &
  pid=$!
  for ((i=0; i<100; i++)); do
    [ ! -e "$ready" ] || break
    sleep 0.05
  done
  if [ ! -e "$ready" ]; then
    touch -- "$release"; wait "$pid" || :
    return 1
  fi
  : > "$GHFX/events"
  worker review-suite "$MD" "$reviewed"
  touch -- "$release"; wait "$pid" || return 1
  if [ "$W_RC" != 75 ] || [[ "$W_ERR$W_OUT" != *CHECKOUT-BUSY* ]] || [ -s "$GHFX/events" ]; then
    printf 'review-suite while owned: rc=%s\n%s\n%s\n' "$W_RC" "$W_ERR" "$W_OUT" >&2
    return 1
  fi
  worker review-suite "$RR/other/${MD##*/}" "$reviewed"
  if [ "$W_RC" != 1 ] || [[ "$W_ERR" != *'review suite mission directory does not match'* ]] ||
     [ -s "$GHFX/events" ]; then
    printf 'review-suite for a different mission directory: rc=%s\n%s\n%s\n' "$W_RC" "$W_ERR" "$W_OUT" >&2
    return 1
  fi
)

got=""
if exact_review_integration && [ -z "$got" ]; then
  pass 'worker measures review integration on the exact PR head'
  pass 'worker keeps published head testing independent of review reuse'
else
  fail 'worker measures review integration on the exact PR head' \
    'complete TEST_CMD on the published head, plus the corresponding status and receipt' "${got:-review evidence or suite witness missing}"
fi

if review_suite_log_paths directory legacy_filename worker_filename; then
  pass 'worker review-suite preserves a clean checkout when only the old log name is ignored'
else
  fail 'worker review-suite preserves a clean checkout when only the old log name is ignored' \
    'a clean checkout and a green note only for an ignored log path' 'see the review-suite log scenarios above'
fi

if review_suite_log_paths log_parent_file; then
  pass 'worker review-suite runs when the log directory cannot be created'
else
  fail 'worker review-suite runs when the log directory cannot be created' \
    'rc 0 and the suite output on stderr' 'see the review-suite log scenario above'
fi

if review_suite_overlap; then
  pass 'overlapping worker review-suite calls do not expose unignored logs'
else
  fail 'overlapping worker review-suite calls do not expose unignored logs' \
    'an empty git status while Git decides about the log path' "$(cat "$BOX/review-suite-overlap/status" 2>/dev/null)"
fi

# The supplier writes to the pinned head, and the consumer reads the newest applicable result.
got=""
for state in missing pending failure foreign wrong-context wrong-head second-page; do
  serve "ci-$state"
  fx="$BOX/ghfx/ci-$state"
  case "$state" in
    missing) printf '[]\n' > "$fx/status.$B" ;;
    pending|failure)
      cp "$fx/status.$B" "$fx/status-extra"
      jq --arg state "$state" '.[0].state = $state' "$fx/status-extra" > "$fx/status.$B" ;;
    foreign) jq '.[0].creator.id = 43' "$fx/status.$B" > "$fx/status-extra"
      printf '[]\n' > "$fx/status.$B" ;;
    wrong-context) jq '.[0].context = "external/ci"' "$fx/status.$B" > "$fx/status-extra"
      printf '[]\n' > "$fx/status.$B" ;;
    wrong-head) mv "$fx/status.$B" "$fx/status.$A"; printf '[]\n' > "$fx/status.$B" ;;
    second-page) cp "$fx/status.$B" "$fx/status-extra"
      jq '.[0].creator.id = 43 | .[0].state = "failure"' "$fx/status-extra" > "$fx/status.$B" ;;
  esac
  if [ "$state" = second-page ]; then
    ready_is "$state" 0 "ready $B" "ci-$state"
  else
    ready_is "$state" 1 'not-ready local/ci: ' "ci-$state"
  fi
done
serve ci-incomplete
: > "$BOX/ghfx/ci-incomplete/status.partial"
ready_is 'incomplete status read' 3 '' ci-incomplete
[ -z "$W_OUT" ] && [[ "$W_ERR" == *"statuses"* ]] || got="${got:+$got; }no incomplete-read diagnostic"

for mode in success suite-fail moved dirty producer-denied write-pending write-success; do
  serve "ci-$mode"
  export GHFX="$BOX/ghfx/ci-$mode"
  case "$mode" in
    moved|suite-fail|write-success) ;;
    *) printf '[]\n' > "$GHFX/status.$B" ;;
  esac
  want_rc=1 want="not-ready local/ci: " events="$B pending"$'\n'"$B"
  case "$mode" in
    success) want_rc=0 want="ready $B"; events+=$'\n'"$B success" ;;
    suite-fail) : > "$GHFX/suite-fail"; events+=$'\n'"$B failure" ;;
    moved) jq --arg head "$A" '.headRefOid = $head' "$GHFX/view" > "$GHFX/move-to" ;;
    dirty) printf 'dirty\n' >> "$RR/src/app.txt"; events="" ;;
    producer-denied) : > "$GHFX/producer.fail"; want_rc=3; events="" ;;
    write-pending) : > "$GHFX/write-pending.fail"; want_rc=3; events="$B pending" ;;
    write-success) : > "$GHFX/write-success.fail"; want_rc=3; events+=$'\n'"$B success" ;;
  esac
  PATH="$BOX/stub-ready:$PATH" worker review-ci "$MD" "$PRN"
  [ "$W_RC" = "$want_rc" ] && [ "$(cat "$GHFX/events" 2>/dev/null || true)" = "$events" ] \
    || got="${got:+$got; }writer $mode: rc $W_RC, events '$(cat "$GHFX/events" 2>/dev/null || true)', stderr '$W_ERR'"
  case "$mode" in
    dirty) gitc reset -q --hard "$B" ;;
    moved) [[ "$W_ERR" == *"pull request head"* ]] || got="${got:+$got; }head change not diagnosed"
      jq --arg head "$B" '.headRefOid = $head' "$GHFX/view" > "$GHFX/restored"
      mv "$GHFX/restored" "$GHFX/view" ;;
    producer-denied) [[ "$W_ERR" == *"producer"* ]] || got="${got:+$got; }producer failure not diagnosed"
      rm "$GHFX/producer.fail" ;;
    write-*) [[ "$W_ERR" == *"local/ci"* ]] || got="${got:+$got; }write failure not diagnosed" ;;
  esac
  ready_is "after $mode" "$([ "$mode" = success ] && echo 0 || echo 1)" "$want" "ci-$mode"
done
if [ -z "$got" ]; then
  pass 'merge requires local ci on the tested head'
else
  fail 'merge requires local ci on the tested head' 'only the latest applicable success on the tested head allows merge' "$got"
fi

# Commit each config and review its head so readiness reaches the local/ci gate.
got=""
printf 'caller input\n' > "$BOX/in"
for mode in config-exit failed passed; do
  cat > "$RR/.sdd/config.sh" <<'CONFIG'
TEST_CMD='if read -r line; then exit 9; fi; if ( : >&4 ) 2>/dev/null; then exit 8; fi; printf "suite output\n"; bash src/test-ci.sh; exit $?'
CONFIG
  if [ "$mode" = config-exit ]; then
    printf '%s\n' 'printf "0\n"' '(printf "0\n" >&4) 2>/dev/null || :' 'exit 0' >> "$RR/.sdd/config.sh"
  fi
  gitc commit -qm config -- .sdd/config.sh
  round "$MD/40-review-r2.md" "$(gitc rev-parse HEAD)"
  land "ci-completion-$mode"
  export GHFX="$BOX/ghfx/ci-completion-$mode"
  printf '[]\n' > "$GHFX/status.$HEADNOW"
  [ "$mode" = passed ] || : > "$GHFX/suite-fail"
  events="$HEADNOW pending" want_rc=1 want="not-ready local/ci: "
  if [ "$mode" = config-exit ]; then
    output=0
  else
    result=failure suite_rc=1
    if [ "$mode" = passed ]; then
      result=success suite_rc=0 want_rc=0 want="ready $HEADNOW"
    fi
    events+=$'\n'"$HEADNOW"$'\n'"$HEADNOW $result"
    output="suite output"$'\n'"local/ci $HEADNOW $result (TEST_CMD rc $suite_rc)"
  fi
  PATH="$BOX/stub-ready:$PATH" worker_from "$BOX/in" review-ci "$MD" "$PRN" 4>&-
  [ "$W_RC" = "$want_rc" ] && [ "$W_OUT" = "$output" ] && [ "$(cat "$GHFX/events")" = "$events" ] \
    || got="${got:+$got; }writer $mode: rc $W_RC, stdout '$W_OUT', events '$(cat "$GHFX/events")', stderr '$W_ERR'"
  if [ "$mode" = config-exit ] && [[ "$W_ERR" != *'TEST_CMD did not complete'* ]]; then
    got="${got:+$got; }config exit not diagnosed"
  fi
  ready_is "after $mode" "$want_rc" "$want" "ci-completion-$mode"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'local ci refuses success without a completed test command'
else
  fail 'local ci refuses success without a completed test command' \
    'pending with no suite run, failure after one failed run, success and readiness after one passing run' "$got"
fi

got=""
dependency=$'local inputs/fixture\ninput'
mkdir -p "$RR/local inputs"
printf '/local inputs/\n' >> "$RR/.git/info/exclude"
printf 'fixture\n' > "$RR/$dependency"
for mode in empty blank todo true colon echo printf exit listing local-config linked-config stable config-drift config-cwd changed; do
  case "$mode" in
    empty) ci_cmd='' ;;
    blank) ci_cmd=$' \t\n ' ;;
    todo) ci_cmd=TODO ;;
    true) ci_cmd=$' \ttrue; false || true' ;;
    colon) ci_cmd=: ;;
    echo) ci_cmd='echo no tests' ;;
    printf) ci_cmd='printf no-tests' ;;
    exit) ci_cmd='exit 0' ;;
    listing) ci_cmd=$'bash src/test-ci.sh\t"--list"' ;;
    stable) ci_cmd='true || (printf "(optional setup)"); bash src/test-ci.sh --listen-port' ;;
    *) ci_cmd='(bash src/test-ci.sh --listen-port)' ;;
  esac
  printf "TEST_CMD='%s'\n" "$ci_cmd" > "$RR/.sdd/config.sh"
  if [ "$mode" = local-config ]; then
    gitc rm -fq .sdd/config.sh
    printf '/.sdd/config.sh\n' >> "$RR/.git/info/exclude"
  elif [ "$mode" = linked-config ]; then
    mv "$RR/.sdd/config.sh" "$BOX/external-config"
    ln -s "$BOX/external-config" "$RR/.sdd/config.sh"
  fi
  if [ "$mode" = config-drift ]; then
    printf '%s\n' 'printf "edit\n" >> src/app.txt' >> "$RR/.sdd/config.sh"
  elif [ "$mode" = config-cwd ]; then
    printf '%s\n' 'CDPATH= cd -- "$(cat "$GHFX/root")"' >> "$RR/.sdd/config.sh"
  fi
  cat >> "$RR/src/test-ci.sh" <<'SUITE'
[ "$1" = --listen-port ]
[ "$(cat "$DEPENDENCY")" = fixture ]
[ -z "$(git status --porcelain --untracked-files=all)" ]
pwd -P > "$GHFX/test-root"
if [ -e "$GHFX/rewrite" ]; then printf 'edit\n' >> src/app.txt; fi
SUITE
  gitc commit -qam config
  round "$MD/40-review-r2.md" "$(gitc rev-parse HEAD)"
  land "ci-real-$mode"
  export GHFX="$BOX/ghfx/ci-real-$mode"
  if [ "$mode" = local-config ]; then
    mkdir -p "$RR/.sdd"
    printf "TEST_CMD='%s'\n" "$ci_cmd" > "$RR/.sdd/config.sh"
    [ -f "$RR/.sdd/config.sh" ] || got="$got; fixture has no ignored local config"
  elif [ "$mode" = linked-config ]; then
    [ -L "$RR/.sdd/config.sh" ] || got="$got; fixture has no link to external config"
  fi
  want_rc=1 want='not-ready local/ci: ' events="$HEADNOW pending" diagnostic='*TEST_CMD*'
  case "$mode" in
    stable)
      gitc update-index --assume-unchanged src/test-ci.sh
      printf 'exit 0\n' > "$RR/src/test-ci.sh"
      [ -z "$(gitc status --porcelain)" ] || got="$got; fixture did not hide the source edit"
      want_rc=0 want="ready $HEADNOW" events+=$'\n'"$HEADNOW"$'\n'"$HEADNOW success" diagnostic=''
      ;;
    changed)
      : > "$GHFX/rewrite"
      events+=$'\n'"$HEADNOW"
      diagnostic='*requires a clean checkout*'
      ;;
    config-drift) diagnostic='*requires a clean checkout*' ;;
    config-cwd) diagnostic='*config left the test checkout*' ;;
  esac
  GIT_DIR="$RR/.git" GIT_WORK_TREE="$RR" DEPENDENCY="$dependency" PATH="$BOX/stub-ready:$PATH" worker review-ci "$MD" "$PRN"
  # shellcheck disable=SC2053 # each fixture names the expected diagnostic as a pattern
  if [ "$W_RC" != "$want_rc" ] || [ "$(cat "$GHFX/events" 2>/dev/null)" != "$events" ] ||
    [[ "$W_ERR" != $diagnostic ]]; then
    got="$got; $mode: rc $W_RC, events '$(cat "$GHFX/events" 2>/dev/null)', stderr '$W_ERR'"
  fi
  [ "$(cat "$RR/src/app.txt")" = two ] || got="$got; $mode: original checkout was edited"
  if [ "$mode" = stable ]; then
    tested_root="$(cat "$GHFX/test-root" 2>/dev/null || true)"
    if [[ -z "$tested_root" || "$tested_root" == "$RR_REAL" || -e "$tested_root" ]]; then
      got="$got; stable: suite did not run in a cleaned-up snapshot"
    fi
    gitc update-index --no-assume-unchanged src/test-ci.sh
  fi
  ready_is "after $mode" "$want_rc" "$want" "ci-real-$mode"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'local ci requires real tests on stable head content'
else
  fail 'local ci requires real tests on stable head content' \
    'only a completed suite on stable committed content replaces pending with success' "$got"
fi

# Run the ledger guard's actual four controls from a committed suite in the review snapshot.
kit_snapshot_probe() (
  default_fixture_root="$(realpath -e -- "$ROOT")" || exit 1
  case "$default_fixture_root" in /tmp|/tmp/*) default_fixture_root=/var/tmp ;; esac
  fixture="$(mktemp -d "${SDD_MUTATION_FIXTURE_ROOT:-$default_fixture_root}/.sdd-review-fixture-XXXXXX")" || exit 1
  trap 'rm -rf -- "$fixture"' EXIT
  fixture="$(realpath -e -- "$fixture")" || exit 1
  case "$fixture" in /tmp/*) echo 'fixture must be outside /tmp' >&2; exit 1 ;; esac
  git clone -q -- "$RR" "$fixture/repo" || exit 1
  RR="$fixture/repo"
  RR_REAL="$RR"
  MD="$RR/$H/20990300-ready"
  mkdir -p "$RR/bin" "$RR/config" "$RR/tests" "$fixture/override" "$BOX/stub-tmpguard" &&
    cp "$ROOT/bin/"{sdd,sdd-coordination.py} "$RR/bin/" && cp "$ROOT/config/starter.conf" "$RR/config/" &&
    cp -r "$ROOT/templates" "$RR/" || exit 1
  printf "%s\n" "TEST_CMD='bash tests/ledger.sh'" > "$RR/.sdd/config.sh"
  cat > "$RR/tests/ledger.sh" <<'SUITE'
set -uo pipefail
ROOT="$(pwd -P)"
MISSION=20260101-fixture
case "$ROOT" in /tmp/*) ;; *) exit 1 ;; esac
OUTSIDE="$(mktemp -d /tmp/sdd-ledger-outside-XXXXXX)" || exit 1
FIX="$OUTSIDE"
trap 'rm -rf "$OUTSIDE"' EXIT
# The ledger probe uses the snapshot runner as a plain installation.
mkdir -p "$OUTSIDE/kit" && cp -r "$ROOT/"{bin,config,templates} "$OUTSIDE/kit/" || exit 1
SDD="$OUTSIDE/kit/bin/sdd"
fail() { printf '%s: expected %s, got %s\n' "$1" "$2" "$3" >&2; exit 1; }
assert_eq() {
  [ "$2" = "$3" ] || fail "$@"
  printf '  ok    %s\n' "$1"
}
SUITE
  sed -n '/^echo "== writer: the real ledger is refused to a temp checkout =="$/,/^# the phase ceiling/{ /^# the phase ceiling/d; p; }' \
    "$ROOT/tests/check-autonomy.sh" >> "$RR/tests/ledger.sh"
  cat > "$BOX/stub-tmpguard/mktemp" <<'STUB'
#!/usr/bin/env bash
case "${2:-}" in
  /var/tmp/sdd-tmpguard-XXXXXX) echo unavailable >> "$GHFX/tmpguard"; exit 1 ;;
  */.sdd-tmpguard-XXXXXX) printf '%s\n' "$2" >> "$GHFX/tmpguard" ;;
esac
exec "$KIT_REAL_MKTEMP" "$@"
STUB
  chmod +x "$BOX/stub-tmpguard/mktemp" && gitc add -A && gitc commit -qm ledger || exit 1
  head="$(gitc rev-parse HEAD)" || exit 1
  export KIT_REAL_MKTEMP
  KIT_REAL_MKTEMP="$(type -P mktemp)"
  unset TMPDIR SDD_MUTATION_FIXTURE_ROOT
  for mode in default override; do
    serve "ci-kit-$mode" "$head"
    export GHFX="$BOX/ghfx/ci-kit-$mode"
    printf '[]\n' > "$GHFX/status.$head"
    expected_root="$RR"
    if [ "$mode" = override ]; then
      export SDD_MUTATION_FIXTURE_ROOT="$fixture/override"
      expected_root="$SDD_MUTATION_FIXTURE_ROOT"
    fi
    PATH="$BOX/stub-tmpguard:$BOX/stub-ready:$PATH" worker review-ci "$MD" "$PRN"
    if [ "$W_RC" != 0 ] || [ "$(cat "$GHFX/events")" != "$head pending"$'\n'"$head success" ] ||
       [ "$(cat "$GHFX/tmpguard")" != "unavailable"$'\n'"$expected_root/.sdd-tmpguard-XXXXXX" ] ||
       [ "$(grep -c '^  ok    writer:' <<< "$W_OUT")" != 4 ]; then
      printf '%s: rc %s, events %s, witness %s\n%s\n%s\n' \
        "$mode" "$W_RC" "$(cat "$GHFX/events")" "$(cat "$GHFX/tmpguard")" "$W_OUT" "$W_ERR" >&2
      exit 1
    fi
  done
)

if kit_output="$(kit_snapshot_probe 2>&1)"; then
  pass 'local ci runs the kit suite in a supported snapshot'
else
  fail 'local ci runs the kit suite in a supported snapshot' \
    'four ledger controls and pending then success on the tested SHA, with an external fixture root' "$kit_output"
fi

temporary_kit_snapshot_probe() (
  local_source="$ROOT"
  external_root="$(realpath -e -- "${SDD_MUTATION_FIXTURE_ROOT:-$ROOT}")" || exit 1
  temp_source="$(command mktemp -d /tmp/sdd-worker-source-XXXXXX)" || exit 1
  trap 'rm -rf -- "$temp_source"' EXIT
  cp -r "$local_source/"{bin,config,templates} "$temp_source/" &&
    mkdir "$temp_source/tests" &&
    cp "$local_source/tests/check-autonomy.sh" "$temp_source/tests/" || exit 1
  # Use the checkout's writable root to stand in for /var/tmp in restricted sandboxes.
  mktemp() {
    if [ "${2:-}" = /var/tmp/.sdd-review-fixture-XXXXXX ]; then
      : > "$temp_source/used-var-tmp"
      case "$external_root" in /tmp|/tmp/*) ;; *) set -- -d "$external_root/${2##*/}" ;; esac
    fi
    command mktemp "$@"
  }
  unset TMPDIR SDD_MUTATION_FIXTURE_ROOT
  # Exercise resolution of the source path before selecting the fixture root.
  ROOT="/var/..$temp_source"
  kit_snapshot_probe && [ -f "$temp_source/used-var-tmp" ]
)

if kit_output="$(temporary_kit_snapshot_probe 2>&1)"; then
  pass 'worker suite supports a temporary checkout'
else
  fail 'worker suite supports a temporary checkout' \
    'all ledger and local/ci controls run from a source under /tmp with no fixture override' "$kit_output"
fi

# The mission scope stays clean. Touch only a tracked file outside it, and prove that the
# same scoped Git read still rewrites the index before running the read through pr-ready.
touch -d '2 minutes ago' "$RR/src/app.txt"
PR_IX0="$(stat -c '%i' "$RR/.git/index")"
if ! PR_WITNESS="$(env -u GIT_OPTIONAL_LOCKS git -C "$MD" status --porcelain --untracked-files=all --ignored -- .)" \
  || ! PR_IX1="$(stat -c '%i' "$RR/.git/index")" \
  || [ -z "$PR_IX0" ] || [ "$PR_IX0" = "$PR_IX1" ] || [ -n "$PR_WITNESS" ]; then
  fail 'SENSOR-BROKEN: plain status does not rewrite the index of the clean mission fixture' \
    'a different inode and no changes' "$PR_IX0 → ${PR_IX1:-missing}; status '${PR_WITNESS:-}'"
  exit 1
fi
touch -d '1 minute ago' "$RR/src/app.txt"
# Observe the actual scoped Git read as well as the index. The inode can
# stay unchanged even when Git was allowed to refresh the index.
mkdir -p "$BOX/stub-index"
{
  printf '#!/usr/bin/env bash\nreal=%q\n' "$(command -v git)"
  cat <<'STUB'
if [ "${1:-}" = -C ] && [ "${2:-}" = "$PR_INDEX_SCOPE" ] && [ "${5:-}" = status ]; then
  printf '%s\n' "${GIT_OPTIONAL_LOCKS:-unset}" >> "$PR_INDEX_OBSERVATION"
fi
exec "$real" "$@"
STUB
} > "$BOX/stub-index/git"
chmod +x "$BOX/stub-index/git"
PR_INDEX_OBSERVATION="$BOX/pr-index-observation"
: > "$PR_INDEX_OBSERVATION"
PR_INDEX_RC=0
PR_INDEX_OUT="$(env -u GIT_OPTIONAL_LOCKS GHFX="$BOX/ghfx/good" PATH="$BOX/stub-index:$BOX/stub-ready:$PATH" \
  PR_INDEX_SCOPE="$MD" PR_INDEX_OBSERVATION="$PR_INDEX_OBSERVATION" \
  "$WORKER" pr-ready "$MD" "$PRN" 2>&1)" || PR_INDEX_RC=$?
PR_IX2="$(stat -c '%i' "$RR/.git/index")"
PR_INDEX_LOCKS="$(cat "$PR_INDEX_OBSERVATION")"
if [ "$PR_INDEX_RC" = 0 ] && [ "$PR_INDEX_OUT" = "ready $B" ] && [ "$PR_IX1" = "$PR_IX2" ] \
   && [ "$PR_INDEX_LOCKS" = 0 ]; then
  pass 'index: pr-ready reads the tree without rewriting the index of the checkout'
else
  fail 'index: pr-ready reads the tree without rewriting the index of the checkout' \
    "rc 0, ready $B, inode $PR_IX1, one scoped read with GIT_OPTIONAL_LOCKS=0" \
    "rc $PR_INDEX_RC, $PR_INDEX_OUT, inode $PR_IX2, locking '${PR_INDEX_LOCKS:-unobserved}'"
fi

# --- the reviewed head as the runner reads it --------------------------------------------------
# gate_REVIEW reads reviewed_head: through the runner's frontmatter reader, which trims the blanks
# around the value and then strips one quote from each end; pr-ready read the text after `: ` raw,
# so a round the gate passes with `reviewed_head: "<sha>"` was "no commit" here (CodeRabbit on PR
# #452). Two worlds, each the good-under one with the key respelled — in double quotes, and padded
# in single quotes —, and the fixture proves first that the round carries that spelling.
got=""
round "$MD/40-review-r2.md" "\"$B\""
grep -qx "reviewed_head: \"$B\"" "$MD/40-review-r2.md" || got="fixture: r2 does not quote its head"
land good-quoted
ready_is 'a head in double quotes' 0 "ready $HEADNOW" good-quoted
ready_reset
round "$MD/40-review-r2.md" "  '$B'"
grep -qx "reviewed_head:   '$B'" "$MD/40-review-r2.md" || got="${got:+$got; }fixture: r2 does not pad and single-quote its head"
land good-padded
ready_is 'a head padded and in single quotes' 0 "ready $HEADNOW" good-padded
ready_reset
if [ -z "$got" ]; then
  pass 'pr-ready: a reviewed head in quotes or padded reads as the runner reads it'
else
  fail 'pr-ready: a reviewed head in quotes or padded reads as the runner reads it' 'ready <head>, rc 0, for each spelling' "$got"
fi

# --- R24: the review item -----------------------------------------------------------------------
# Each world breaks the newest round (r2) and leaves r1 — graded A, naming A — as it is, so a reader
# of any round but the newest answers ready. Every other item is true in the good world.
# Commit the grade edits so a permissive reader cannot hide behind the dirty-tree refusal.
got=""
grade_is() {
  local dirty
  land grade
  if ! dirty="$(GIT_OPTIONAL_LOCKS=0 gitc status --porcelain --untracked-files=all --ignored -- "$MD")" || [ -n "$dirty" ]; then
    got="${got:+$got; }$1: fixture is not clean ($dirty)"
  fi
  ready_is "$1" 1 "not-ready review: $MD/40-review-r2.md $2" grade
  ready_reset
}
sed -i 's@^| Security | A |@| Security | B |@' "$MD/40-review-r2.md"
grep -q '^| Security | B |' "$MD/40-review-r2.md" || got="fixture: r2 was not graded B"
grade_is 'Security B' 'grades B, and every row must read A'
sed -i 's@^| \*\*Overall\*\* | \*\*A\*\* |@| **Overall** | **A-** |@' "$MD/40-review-r2.md"
grep -qF '| **Overall** | **A-** |' "$MD/40-review-r2.md" || got="${got:+$got; }fixture: r2 Overall was not A-"
grade_is 'Overall A-' 'grades A-, and every row must read A'
sed -i 's@^| Security | A |@   | Security | B |@' "$MD/40-review-r2.md"
grep -q '^   | Security | B |' "$MD/40-review-r2.md" || got="${got:+$got; }fixture: r2 has no indented B"
grade_is 'an indented row graded B' 'grades B, and every row must read A'
round "$MD/40-review-r2.md" -
ready_is 'no reviewed head' 1 'not-ready review: the newest round names no head' good; ready_reset
round "$MD/40-review-r2.md" HEAD
ready_is 'HEAD as the reviewed head' 1 'not-ready review: ' good; ready_reset
round "$MD/40-review-r2.md" deadbeefdead
ready_is 'a sha that is no commit' 1 "not-ready review: the reviewed head 'deadbeefdead'" good; ready_reset
round "$MD/40-review-r2.md" "$Z0"
ready_is 'code after the reviewed head' 1 'not-ready review: src/app.txt ' good; ready_reset
round "$MD/40-review-r2.md" "$Z1"
ready_is 'a move into the mission folder' 1 'not-ready review: src/old.txt ' good; ready_reset
rm -f "$MD"/40-review-r*.md
ready_is 'no round' 1 'not-ready review: ' good; ready_reset
sed -i 's@^### Overall Grade@### Grades@' "$MD/40-review-r2.md"
grep -q '^### Grades' "$MD/40-review-r2.md" || got="${got:+$got; }fixture: r2 kept its grade heading"
grade_is 'no grade table' 'has no grade under ### Overall Grade'
# The head the pull request names is not in this checkout, receipt and all: only the review item
# can say so, since the ancestry it reads does not run.
UNFETCHED=0000000000000000000000000000000000000007
serve r-unfetched
printf '{"headRefOid":"%s","mergeable":"MERGEABLE","state":"OPEN"}\n' "$UNFETCHED" > "$BOX/ghfx/r-unfetched/view"
printf '[%s]' "$(comment "$CODEX" "$UNFETCHED" '')" > "$BOX/ghfx/r-unfetched/comments.2"
ready_is 'a head not fetched' 1 "not-ready review: git merge-base --is-ancestor $A $UNFETCHED does not run here" r-unfetched
# The mission folder given as the root of the checkout: every path is under it.
round "$RR/40-review-r2.md" "$A"
ready_is 'the root as the mission folder' 1 'not-ready review: the mission folder ' good "$RR"; ready_reset
mkdir -p "$BOX/loose-ready"; cp -a "$MD" "$BOX/loose-ready/"
ready_is 'outside a checkout' 1 'not-ready review: ' good "$BOX/loose-ready/20990300-ready"
review_world_failures="$got"
if [ -z "$got" ]; then
  pass 'pr-ready: a grade below A, a round that names no head, and code after the reviewed head each fail review'
else
  fail 'pr-ready: a grade below A, a round that names no head, and code after the reviewed head each fail review' \
    'rc 1 and not-ready review: … for each world' "$got"
fi

got=""
for tc_case in \
  '1|' $'1| \t\n' $'1| # only a comment\n' \
  "1|'true'" '1|"exit" 0' '1|"tr"ue' "1|':'" '1|printf "only; text && more"' \
  '1|:; echo ready && true' $'1|echo ready # ; bash src/test-ci.sh\n# no suite\ntrue' \
  '1|true; false || true' '0|false || "bash" src/test-ci.sh' \
  '1|: > /dev/null' '1|: && bash src/test-ci.sh "--list"' \
  '1|echo ready >&2' '1|echo ready\; not-a-suite' '1|TODO' "1|echo 'quoted ; text'" \
  "0|'bash' src/test-ci.sh" '0|"./suite with spaces.sh"' "0|'\"true\"'" \
  '0|"true helper" src/test-ci.sh' '0|:; "bash" src/test-ci.sh' \
  '0|printf "ready; " && "bash" src/test-ci.sh' \
  '0|printf "say \"; ready" && "bash" src/test-ci.sh' '0|echo ready >&2; bash src/test-ci.sh' \
  $'0|echo ready # ; ignored\n# suite follows\n"bash" src/test-ci.sh' \
  '0|printf ready | bash src/test-ci.sh' \
  '0|echo ready#tag; "bash" src/test-ci.sh' \
  '0|true || printf "optional notice"; "bash" src/test-ci.sh' \
  '0|true || printf "optional notice" && "bash" src/test-ci.sh'; do
  tc_rc=0
  "$ROOT/bin/sdd" _test-cmd-check "${tc_case#*|}" || tc_rc=$?
  if [ "$tc_rc" != "${tc_case%%|*}" ]; then
    got="${got:+$got; }${tc_case#*|}: classifier rc $tc_rc, expected ${tc_case%%|*}"
  fi
done
for mode in single-comment only-comments commented-placeholder commented-suite quoted-placeholder composed-suite; do
  case "$mode" in
    single-comment) ci_cmd='# suite not configured' ;;
    only-comments) ci_cmd=$' \t\n  # suite not configured\n\t# bash src/test-ci.sh\n ' ;;
    commented-placeholder) ci_cmd=$'# temporary\ntrue' ;;
    commented-suite) ci_cmd=$'# avoid --list\n\t# run the tests\n\nbash src/test-ci.sh' ;;
    quoted-placeholder) ci_cmd='"true"' ;;
    composed-suite) ci_cmd=':; "bash" src/test-ci.sh' ;;
  esac
  printf "TEST_CMD='%s'\n" "$ci_cmd" > "$RR/.sdd/config.sh"
  gitc commit -qm config -- .sdd/config.sh
  round "$MD/40-review-r2.md" "$(gitc rev-parse HEAD)"
  land "ci-comments-$mode"
  export GHFX="$BOX/ghfx/ci-comments-$mode"
  events="$HEADNOW pending" want_rc=1 want='not-ready local/ci: ' output=''
  if [[ "$mode" = commented-suite || "$mode" = composed-suite ]]; then
    events+=$'\n'"$HEADNOW"$'\n'"$HEADNOW success"
    want_rc=0 want="ready $HEADNOW" output="local/ci $HEADNOW success (TEST_CMD rc 0)"
  fi
  PATH="$BOX/stub-ready:$PATH" worker review-ci "$MD" "$PRN"
  actual_events="$(cat "$GHFX/events" 2>/dev/null || true)"
  if [ "$W_RC" != "$want_rc" ] || [ "$actual_events" != "$events" ] || [ "$W_OUT" != "$output" ] ||
    { [ "$want_rc" = 1 ] && [[ "$W_ERR" != *'TEST_CMD is not a suite command'* ]]; }; then
    got="${got:+$got; }$mode: rc $W_RC, stdout '$W_OUT', events '$actual_events', stderr '$W_ERR'"
  fi
  ready_is "after $mode" "$want_rc" "$want" "ci-comments-$mode"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'local ci rejects commands containing only comments'
  pass 'test command validation preserves real suites and rejects empty work'
else
  fail 'test command validation preserves real suites and rejects empty work' \
    'placeholders stay pending, a real suite records its head and allows readiness' "$got"
fi

# --- R25: the codex item ------------------------------------------------------------------------
# Each world edits the second page of the good one; the witness is that the page changed. With no
# receipt at all, both pages carry only a person's comment. The spoof is a receipt for the head that
# a person posted after the bot's newest, which is for Z1. A null for the unresolved findings is not
# a false, and a newest receipt whose state does not parse says nothing, so the good receipt before
# it is never the one read.
got=""
for w in "c-sha|$CODEX|$A|" "c-unfinished|$CODEX|$B|s/\"status\":\"completed\"/\"status\":null/" \
         "c-finding|$CODEX|$B|s/\"has_unresolved_findings\":false/\"has_unresolved_findings\":true/" \
         "c-finding-null|$CODEX|$B|s/\"has_unresolved_findings\":false/\"has_unresolved_findings\":null/" \
         "c-spoof|j0ruge|$B|" "c-unreadable|$CODEX|$B|s/\"has_any_findings\":false,/\"has_any_findings\":,/"; do
  IFS='|' read -r fx who sha ed <<< "$w"
  serve "$fx"
  printf '[%s]' "$(comment "$who" "$sha" "$ed")" > "$BOX/ghfx/$fx/comments.2"
  cmp -s "$BOX/ghfx/good/comments.2" "$BOX/ghfx/$fx/comments.2" && got="${got:+$got; }fixture: $fx is the good page"
  # Unreadable: the page before carries a good receipt for the head, which only a skip would read.
  [ "$fx" != c-unreadable ] || printf '[%s]' "$(comment "$CODEX" "$B" '')" > "$BOX/ghfx/$fx/comments.1"
  ready_is "$fx" 1 'not-ready codex: ' "$fx"
done
serve c-none
printf '[%s]' '{"user":{"login":"j0ruge"},"body":"thanks"}' > "$BOX/ghfx/c-none/comments.1"
printf '[]' > "$BOX/ghfx/c-none/comments.2"
ready_is 'no receipt' 1 'not-ready codex: ' c-none
if [ -z "$got" ]; then
  pass 'pr-ready: a receipt for another sha, an unfinished one and an unresolved finding each fail codex'
else
  fail 'pr-ready: a receipt for another sha, an unfinished one and an unresolved finding each fail codex' \
    'rc 1 and not-ready codex: … for each world' "$got"
fi

# --- I2: one head and one deadline across fresh reads of the Codex comment ----------------------
mkdir -p "$BOX/stub-wait"
cat > "$BOX/stub-wait/date" <<'STUB'
#!/usr/bin/env bash
[ "$*" = '+%s' ] || exit 9
cat "$GHFX/clock"
STUB
cat > "$BOX/stub-wait/sleep" <<'STUB'
#!/usr/bin/env bash
set -eu
fx="$GHFX"
now="$(cat "$fx/clock")"
[[ "$1" =~ ^[1-9][0-9]*$ ]] && [ "$now" -lt 10060 ] || exit 9
printf '%s\n' "$1" >> "$fx/sleeps"
printf '%s\n' "$((now + $1))" > "$fx/clock"
for answer in comments.2 view; do
  if [ -f "$fx/$answer-after-sleep" ]; then mv "$fx/$answer-after-sleep" "$fx/$answer"; fi
done
STUB
chmod +x "$BOX/stub-wait/"{date,sleep}

wait_is() {
  local world="$1" want_rc="$2" want="$3" reads="$4" sleeps="$5" now="$6" fx
  shift 6
  fx="$BOX/ghfx/$world"
  export GHFX="$fx"
  printf '10000\n' > "$fx/clock"
  : > "$fx/comment-reads"; : > "$fx/sleeps"
  PATH="$BOX/stub-wait:$BOX/stub-ready:$PATH" worker codex-wait "$MD" "$PRN" "$@"
  [ "$W_RC" = "$want_rc" ] && [ "$W_OUT" = "$want" ] &&
    [ "$(cat "$fx/comment-reads")" = "$reads" ] && [ "$(cat "$fx/sleeps")" = "$sleeps" ] &&
    [ "$(cat "$fx/clock")" = "$now" ] \
    || got="${got:+$got; }$world: rc $W_RC, '$W_OUT', reads '$(cat "$fx/comment-reads")', sleeps '$(cat "$fx/sleeps")', clock $(cat "$fx/clock"), stderr '${W_ERR%%$'\n'*}'"
}

ready_reset
got=""
serve wait-edited
# Both versions belong to the same comment on the second page. The edited receipt has findings.
jq -s 'map(.id = 7805099495)' <<< "$(comment "$CODEX" "$B" 's/"status":"completed"/"status":"pending"/')" \
  > "$BOX/ghfx/wait-edited/comments.2"
jq -s 'map(.id = 7805099495)' <<< "$(comment "$CODEX" "$B" 's/"has_unresolved_findings":false/"has_unresolved_findings":true/')" \
  > "$BOX/ghfx/wait-edited/comments.2-after-sleep"
wait_is wait-edited 0 "receipt $B" $'10000\n10030' 30 10030
ready_is 'the same receipt cannot authorize merge' 1 'not-ready codex: the newest receipt of chatgpt-codex-connector[bot] has unresolved findings (true)' wait-edited

serve wait-old
cp "$BOX/ghfx/wait-old/comments.2" "$BOX/ghfx/wait-old/comments.2-after-sleep"
printf '[%s,%s]' "$(comment "$CODEX" "$A" '')" "$(comment other-author "$B" '')" > "$BOX/ghfx/wait-old/comments.2"
wait_is wait-old 0 "receipt $B" $'10000\n10030' 30 10030 --request "$B" 9900

# A truncated newer marker hides the older completed receipt. A resumed wait has 45 seconds left.
serve wait-truncated
cp "$BOX/ghfx/wait-truncated/comments.2" "$BOX/ghfx/wait-truncated/comments.1"
printf '[{"user":{"login":"%s"},"body":"<!-- codex-review-state:v1 {"}]\n' "$CODEX" > "$BOX/ghfx/wait-truncated/comments.2"
wait_is wait-truncated 1 no-receipt $'10000\n10030' $'30\n15' 10045 --request "$B" 6445

serve wait-absent
printf '[]\n' > "$BOX/ghfx/wait-absent/comments.1"
printf '[]\n' > "$BOX/ghfx/wait-absent/comments.2"
wait_is wait-absent 1 no-receipt 10000 1 10001 --request "$B" 6401

serve wait-expired
wait_is wait-expired 1 no-receipt '' '' 10000 --request "$B" 6400

serve wait-moved "$A"
wait_is wait-moved 1 "stale-head $A OPEN" '' '' 10000 --request "$B" 9900

serve wait-closed
printf '[]\n' > "$BOX/ghfx/wait-closed/comments.2"
printf '{"headRefOid":"%s","mergeable":"MERGEABLE","state":"CLOSED"}\n' "$B" > "$BOX/ghfx/wait-closed/view-after-sleep"
wait_is wait-closed 1 "stale-head $B CLOSED" 10000 30 10030

serve wait-race
printf '{"headRefOid":"%s","mergeable":"MERGEABLE","state":"OPEN"}\n' "$A" > "$BOX/ghfx/wait-race/view-after-comments"
wait_is wait-race 1 "stale-head $A OPEN" 10000 '' 10000

serve wait-unreadable
: > "$BOX/ghfx/wait-unreadable/comments.partial"
wait_is wait-unreadable 3 '' 10000 '' 10000
[[ "$W_ERR" == *'comments failed (rc 1)'* ]] || got="${got:+$got; }missing comment API diagnostic"

serve wait-invalid
printf 'not JSON\n' > "$BOX/ghfx/wait-invalid/comments.2"
wait_is wait-invalid 3 '' 10000 '' 10000
[[ "$W_ERR" == *'answered no pages of comments'* ]] || got="${got:+$got; }missing comment payload diagnostic"

serve wait-invalid-pr
printf '{"headRefOid":"%s","mergeable":"UNKNOWN"}\n' "$B" > "$BOX/ghfx/wait-invalid-pr/view"
wait_is wait-invalid-pr 3 '' '' '' 10000
[[ "$W_ERR" == *'unknown pull request state'* ]] || got="${got:+$got; }missing pull request diagnostic"

if [ -z "$got" ]; then
  pass 'codex wait follows the requested head'
else
  fail 'codex wait follows the requested head' 'a fresh receipt for the same open head before the original deadline' "$got"
fi

# --- F1: slow but otherwise valid GitHub responses must fit the original request ----------------
got=""
for stage in fast view repo comments final-view; do
  serve "wait-budget-$stage"
  export GHFX="$BOX/ghfx/wait-budget-$stage"
  want_rc=1 want=no-receipt expected_delay="$stage"
  case "$stage" in
    fast) want_rc=0 want="receipt $B" expected_delay='' ;;
    final-view)
      expected_delay=view
      printf '8\n' > "$GHFX/view.delay-after-comments"
      ;;
    *) printf '8\n' > "$GHFX/$stage.delay" ;;
  esac
  requested_at=$(($(date +%s) - 3597))
  started=$SECONDS
  PATH="$BOX/stub-ready:$PATH" worker codex-wait "$MD" "$PRN" --request "$B" "$requested_at"
  elapsed=$((SECONDS - started))
  observed_delay="$(cat "$GHFX/delay-observed" 2>/dev/null)"
  if [ "$W_RC" != "$want_rc" ] || [ "$W_OUT" != "$want" ] || [ -n "$W_ERR" ] ||
     [ "$observed_delay" != "$expected_delay" ] || [ "$elapsed" -ge 6 ]; then
    got="${got:+$got; }$stage: rc $W_RC, '$W_OUT', stderr '$W_ERR', delayed '$observed_delay', elapsed ${elapsed}s"
  fi
done
if [ -z "$got" ]; then
  pass 'codex wait bounds slow API calls'
else
  fail 'codex wait bounds slow API calls' 'valid receipt if fast, otherwise no-receipt within the remaining request window' "$got"
fi

# --- R26: the threads item ----------------------------------------------------------------------
got=""
serve t-open
printf '%s\n' '{"data":{"repository":{"pullRequest":{"reviewThreads":{"totalCount":2,"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[{"id":"thread_1","isResolved":true},{"id":"thread_2","isResolved":false,"comments":{"totalCount":1,"nodes":[{"id":"comment_2","body":"finding","author":{"login":"reviewer","__typename":"Bot"}}]}}]}}}}}' \
  > "$BOX/ghfx/t-open/threads"
ready_is 'one open thread' 1 'not-ready threads: ' t-open
if [ -z "$got" ]; then
  pass 'pr-ready: one open thread fails threads'
else
  fail 'pr-ready: one open thread fails threads' 'rc 1 and not-ready threads: … for each world' "$got"
fi


# Body findings and change requests are independent of inline threads.
got=""
for world in f-info f-body f-request f-commented f-foreign f-approved f-dismissed f-malformed f-partial f-thread f-missing f-human f-reply-bad f-reply-race f-resume f-page f-page-fail; do
  serve "$world"
done
review_fixture() {
  jq -cn --argjson id "$1" --arg state "$2" --arg body "$3" --arg type "${4:-Bot}" \
    --arg login "${5:-reviewer}" --arg sha "$A" \
    '[{id:$id,state:$state,body:$body,commit_id:$sha,submitted_at:"2026-01-01T00:00:00Z",user:{id:71,login:$login,type:$type}}]'
}
review_fixture 11 COMMENTED 'Looks good.' > "$BOX/ghfx/f-info/reviews.2"
review_fixture 11 COMMENTED 'Finding A: validate an empty value.' > "$BOX/ghfx/f-body/reviews.2"
review_fixture 11 CHANGES_REQUESTED '' User > "$BOX/ghfx/f-request/reviews.1"
for world in f-commented f-foreign f-approved; do
  cp "$BOX/ghfx/f-request/reviews.1" "$BOX/ghfx/$world/reviews.1"
done
review_fixture 12 COMMENTED 'Thanks.' User > "$BOX/ghfx/f-commented/reviews.2"
review_fixture 12 APPROVED '' User > "$BOX/ghfx/f-approved/reviews.2"
jq '.[0].user.id = 72 | .[0].user.login = "other"' "$BOX/ghfx/f-approved/reviews.2" > "$BOX/ghfx/f-foreign/reviews.2"
review_fixture 11 DISMISSED '' User > "$BOX/ghfx/f-dismissed/reviews.2"
printf '%s\n' '{"message":"broken"}' > "$BOX/ghfx/f-malformed/reviews.2"
touch "$BOX/ghfx/f-partial/reviews.partial"
ready_is 'purely informational body' 0 "ready $B" f-info
ready_is 'body finding on later page' 1 'not-ready findings: review 11 ' f-body
ready_is 'request without inline comments' 1 'not-ready findings: changes requested by reviewer' f-request
ready_is 'ordinary comment does not withdraw request' 1 'not-ready findings: changes requested by reviewer' f-commented
ready_is 'approval by another reviewer cannot supersede' 1 'not-ready findings: changes requested by reviewer' f-foreign
ready_is 'approval by the same reviewer replaces request' 0 "ready $B" f-approved
ready_is 'dismissed request' 0 "ready $B" f-dismissed
ready_is 'unreadable review page' 3 '' f-malformed
ready_is 'failed later review page' 3 '' f-partial

thread_fixture() {
  jq -cn --arg type "$1" --arg login "${2:-reviewer}" '{data:{repository:{pullRequest:{author:{login:"worker-account"},reviewThreads:{
    totalCount:1,pageInfo:{hasNextPage:false,endCursor:null},
    nodes:[{id:"thread_A",isResolved:false,comments:{totalCount:1,
      nodes:[{id:"comment_A",body:"Finding B: handle the missing value.",author:{login:$login,__typename:$type}}]}}]
  }}}}}'
}
for world in f-thread f-missing f-human f-reply-bad f-reply-race f-resume; do
  type=Bot login=reviewer
  [ "$world" != f-human ] || type=User
  [ "$world" != f-thread ] || login=coderabbitai
  thread_fixture "$type" "$login" > "$BOX/ghfx/$world/threads"
done
jq '.data.repository.pullRequest.reviewThreads |=
    (.totalCount = 2 | .pageInfo = {hasNextPage:true,endCursor:"next"} |
      .nodes = [{id:"thread_first",isResolved:true,resolvedBy:{login:"worker-account"}}])' \
    "$BOX/ghfx/f-thread/threads" > "$BOX/ghfx/f-page/threads"
jq '.data.repository.pullRequest.reviewThreads.totalCount = 2' "$BOX/ghfx/f-thread/threads" > "$BOX/ghfx/f-page/threads.next"
cp "$BOX/ghfx/f-page/threads" "$BOX/ghfx/f-page-fail/threads"
touch "$BOX/ghfx/f-page-fail/threads.fail-next-page.fail"
ready_is 'unresolved thread on second page' 1 'not-ready threads: ' f-page
ready_is 'missing thread page' 3 '' f-page-fail

finding_worker() {
  export GHFX="$BOX/ghfx/$1"
  PATH="$BOX/stub-ready:$PATH" worker review-findings "$MD" "$PRN" "${@:2}"
}

quota_notice='Copilot was unable to review this pull request because the user who requested the review has insufficient remaining quota'
quota_id=6450909798
copilot_login='copilot-pull-request-reviewer[bot]'
findings_got="$got"
got=""
for world in quota quota-period quota-mixed quota-user quota-other-bot quota-request quota-approved quota-thread quota-no-receipt; do
  serve "$world"
  fx="$BOX/ghfx/$world"
  body="$quota_notice" state=COMMENTED type=Bot login="$copilot_login"
  finding=false skip_reason=quota want_rc=0 want="ready $B"
  case "$world" in
    quota-period) body="$quota_notice." ;;
    quota-mixed) body+=$'\n\nFinding: validate an empty value.' ;;
    quota-user) type=User ;;
    quota-other-bot) login=reviewer ;;
    quota-request) state=CHANGES_REQUESTED ;;
    quota-approved) state=APPROVED ;;
    quota-thread)
      thread_fixture Bot "$copilot_login" > "$fx/threads"
      want_rc=1 want='not-ready threads: 1 of 1 review thread(s) not resolved' ;;
    quota-no-receipt)
      printf '[]\n' > "$fx/comments.1"
      printf '[]\n' > "$fx/comments.2"
      want_rc=1 want='not-ready codex: no receipt' ;;
  esac
  case "$world" in
    quota-mixed|quota-user|quota-other-bot|quota-request|quota-approved)
      finding=true skip_reason="" want_rc=1 want="not-ready findings: review $quota_id has no verified disposition" ;;
  esac
  [ "$world" != quota-request ] || want="not-ready findings: changes requested by $copilot_login (review $quota_id)"
  review_fixture "$quota_id" "$state" "$body" "$type" "$login" > "$fx/reviews.2"
  finding_worker "$world"
  if [ "$W_RC" != 0 ] || ! jq -e --arg id "$quota_id" --arg body "$body" --argjson finding "$finding" \
    --arg reason "$skip_reason" 'select(.kind == "review") | .id == $id and .body == $body and
      .finding == $finding and (.skipReason // "") == $reason' <<< "$W_OUT" >/dev/null; then
    got="${got:+$got; }$world: inventory rc $W_RC or unexpected classification"
  fi
  ready_is "$world" "$want_rc" "$want" "$world"
done
if [ -z "$got" ]; then
  pass 'copilot quota notice needs no disposition'
else
  fail 'copilot quota notice needs no disposition' 'inventory classifies the notice and readiness keeps the other blockers' "$got"
fi
got="$findings_got"
record_finding() {
  local id="$1" kind="$2" commit="$3" fingerprint
  fingerprint="$(jq -r --arg id "$id" 'select(.id == $id).fingerprint' <<< "$W_OUT")"
  if [ "$W_RC" != 0 ] || ! [[ "$fingerprint" =~ ^[0-9a-f]{40}$ ]]; then
    got="${got:+$got; }inventory did not identify $kind $id (rc $W_RC)"
    return
  fi
  printf '\nreview-disposition %s %s %s %s %s\n' "$kind" "$id" "$fingerprint" "$commit" \
    'The cited change handles the missing value in the finding.' >> "$MD/40-review-r2.md"
}
findings_got="$got"
got=""
for world in bot human third-reply first-author own later null-resolver absent-resolver missing-author no-identities missing-author-single malformed-page unknown-commenter; do
  serve "author-$world"
  fx="$BOX/ghfx/author-$world"
  type=Bot
  if [ "$world" = human ] || [ "$world" = first-author ]; then type=User; fi
  jq '.data.repository.pullRequest.reviewThreads.nodes[0] |=
      (.isResolved = true | .resolvedBy = {login:"reviewer"})' <(thread_fixture "$type") > "$fx/threads"
  edit='.'
  rc=1 want='not-ready threads: resolved thread thread_A '
  case "$world" in
    bot) edit='.resolvedBy.login = "review-bot[bot]"' ;;
    third-reply|later|malformed-page|missing-author)
      edit='.comments.totalCount = 2 | .comments.nodes +=
        [{id:"third_reply",body:"A third party replied.",author:{login:"reviewer",__typename:"User"}}]'
      ;;
    unknown-commenter) edit='.comments.nodes[0].author.login = ""' ;;
    first-author) edit='.comments.nodes[0].author.login = "worker-account"' ;;
    own) edit='.resolvedBy.login = "worker-account"'; rc=0 want="ready $B" ;;
    null-resolver) edit='.resolvedBy = null' ;;
    absent-resolver|no-identities) edit='del(.resolvedBy)' ;;
  esac
  jq ".data.repository.pullRequest.reviewThreads.nodes[0] |= ($edit)" "$fx/threads" > "$fx/next"
  mv "$fx/next" "$fx/threads"
  case "$world" in
    missing-author|missing-author-single|no-identities)
      jq '.data.repository.pullRequest |= (.author = null |
        (.reviewThreads.nodes[0].comments.nodes[] | select(.id == "third_reply")).author.login = "worker-account")' \
        "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
      ;;
    later|malformed-page)
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.totalCount = 3' "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
      jq '{data:{node:(.data.repository.pullRequest.reviewThreads.nodes[0] |
        .comments.pageInfo = {hasNextPage:true,endCursor:"more"})}}' "$fx/threads" > "$fx/thread-comments"
      jq '.data.node.comments |= (.pageInfo = {hasNextPage:false,endCursor:null} | .nodes =
        [{id:"author_reply",body:"The PR author replied.",author:{login:"worker-account",__typename:"User"}}])' \
        "$fx/thread-comments" > "$fx/thread-comments.next"
      rc=0 want="ready $B"
      if [ "$world" = malformed-page ]; then
        printf '{}\n' > "$fx/thread-comments.next"
        rc=3 want=''
      fi
      ;;
  esac
  ready_is "$world" "$rc" "$want" "author-$world"
  [ ! -e "$fx/review-events" ] || got="${got:+$got; }$world: readiness wrote to the thread"
  [ -e "$fx/thread-identity-requested" ] || got="${got:+$got; }$world: identity fields missing from query"
done

for world in fixed own missing invalid-sha wrong-account human unknown-resolver unknown-commenter unknown-author extra stale-thread head readback; do
  source_world=author-bot
  case "$world" in
    human) source_world=author-human ;;
    own) source_world=author-own ;;
    unknown-resolver) source_world=author-null-resolver ;;
    unknown-commenter) source_world=author-unknown-commenter ;;
    unknown-author) source_world=author-missing-author-single ;;
    extra) source_world=author-third-reply ;;
  esac
  finding_worker "$source_world"
  evidence="$Z1"
  [ "$world" != invalid-sha ] || evidence=1111111111111111111111111111111111111111
  if [ "$world" != missing ]; then record_finding thread_A thread "$evidence"; fi
  fingerprint="$(jq -r .fingerprint <<< "$W_OUT")"
  land "author-write-$world"
  fx="$BOX/ghfx/author-write-$world"
  cp "$BOX/ghfx/$source_world/threads" "$fx/threads"
  expected="" rc=1
  case "$world" in
    fixed) expected="reply thread_A $Z1"; rc=0 ;;
    own) rc=0 ;;
    wrong-account) printf 'another-account\n' > "$fx/login" ;;
    stale-thread)
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body += " Edited."' \
        "$fx/threads" > "$fx/threads-after-login"
      ;;
    head) jq --arg head "$B" '.headRefOid = $head' "$fx/view" > "$fx/view-after-refresh" ;;
    readback) touch "$fx/reply-race"; expected="reply thread_A $Z1" ;;
  esac
  finding_worker "author-write-$world" --resolve
  [[ "$W_RC" == "$rc" && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected" ]] \
    || got="${got:+$got; }$world: rc $W_RC, '$W_OUT', or unexpected writes"
  if [ "$world" = fixed ]; then
    body="Fixed in $Z1 (finding $fingerprint)."
    jq -e --arg body "$body" '.data.repository.pullRequest.reviewThreads.nodes[0] |
      .isResolved and .resolvedBy.login == "review-bot[bot]" and .comments.totalCount == 2 and
      .comments.nodes[1].body == $body and .comments.nodes[1].author.login == "worker-account"' \
      >/dev/null "$fx/threads" || got="${got:+$got; }fixed: exact reply on closed thread was not read back"
    ready_is 'closed bot thread now has the author reply' 0 "ready $HEADNOW" "author-write-$world"
    finding_worker "author-write-$world" --resolve
    [[ "$W_RC" == 0 && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected" ]] \
      || got="${got:+$got; }fixed: resumed thread acted twice or was refused"
  fi
  ready_reset
done
if [ -z "$got" ]; then
  pass 'resolved threads require PR author evidence'
else
  fail 'resolved threads require PR author evidence' \
    'closed threads need author participation and only a verified bot fix receives a reply' "$got"
fi
got="$findings_got"

finding_worker f-body
record_finding 11 review 1111111111111111111111111111111111111111
land f-body-bad-sha
cp "$BOX/ghfx/f-body/reviews.2" "$BOX/ghfx/f-body-bad-sha/reviews.2"
ready_is 'missing evidence commit' 1 'not-ready findings: review 11 ' f-body-bad-sha
ready_reset
finding_worker f-body
printf '\n~~~text\n' >> "$MD/40-review-r2.md"
record_finding 11 review "$Z1"
printf '~~~\n' >> "$MD/40-review-r2.md"
land f-body-fenced
cp "$BOX/ghfx/f-body/reviews.2" "$BOX/ghfx/f-body-fenced/reviews.2"
ready_is 'a quoted example is not evidence' 1 'not-ready findings: review 11 ' f-body-fenced
ready_reset
finding_worker f-body
record_finding 11 review "$Z1"
land f-body-handled
cp "$BOX/ghfx/f-body/reviews.2" "$BOX/ghfx/f-body-handled/reviews.2"
ready_is 'body finding has committed evidence' 0 "ready $HEADNOW" f-body-handled
review_fixture 11 COMMENTED 'Finding A revised: validate two values.' > "$BOX/ghfx/f-body-handled/reviews.2"
ready_is 'body edited after disposition' 1 'not-ready findings: review 11 ' f-body-handled
cp "$BOX/ghfx/f-body/reviews.2" "$BOX/ghfx/f-body-handled/reviews.1"
review_fixture 13 COMMENTED 'Finding C: check the default.' > "$BOX/ghfx/f-body-handled/reviews.2"
ready_is 'new body finding after disposition' 1 'not-ready findings: review 13 ' f-body-handled
ready_reset

# R15: a prior verified reply does not guarantee that the thread still has only that reply.
r15_thread_result=""
for race in edit extra unread head new-head; do
  finding_worker f-thread
  record_finding thread_A thread "$Z1"
  land "fresh-$race"
  fx="$BOX/ghfx/fresh-$race"
  cp "$BOX/ghfx/f-thread/threads" "$fx/threads"
  expected=""
  if [ "$race" != new-head ]; then
    touch "$fx/resolve-fail"
    finding_worker "fresh-$race" --resolve
    expected="reply thread_A $Z1"$'\n''resolve thread_A'
    [[ "$W_RC" == 3 && "$(cat "$fx/review-events")" == "$expected" ]] \
      || r15_thread_result+=" $race: fixture did not leave an exact prior reply."
    rm "$fx/resolve-fail"
  fi
  want=1
  case "$race" in
    edit) jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body += " Edited."' \
      "$fx/threads" > "$fx/threads-after-login" ;;
    extra)
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.totalCount += 1' \
        "$fx/threads" > "$fx/threads-after-login"
      jq '{data:{node:(.data.repository.pullRequest.reviewThreads.nodes[0] |
        .comments.pageInfo = {hasNextPage:false,endCursor:null} | .comments.nodes +=
        [{id:"new_reply",body:"I have a question.",author:{login:"reviewer",__typename:"User"}}])}}' \
        "$fx/threads-after-login" > "$fx/thread-comments"
      ;;
    unread) printf '{}\n' > "$fx/threads-after-login"; want=3 ;;
    head) jq --arg head "$B" '.headRefOid = $head' "$fx/view" > "$fx/view-after-refresh" ;;
    new-head) jq --arg head "$B" '.headRefOid = $head' "$fx/view" > "$fx/view-after-login" ;;
  esac
  finding_worker "fresh-$race" --resolve
  [[ "$W_RC" == "$want" && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected" ]] \
    || r15_thread_result+=" $race after inventory: rc $W_RC or thread write."
  case "$race" in
    edit|extra) [[ "$W_OUT" == 'not-ready threads: reply or finding on thread thread_A changed before resolution' ]] ;;
    unread) [[ "$W_ERR" == *'answered an invalid page'* ]] ;;
    head|new-head) [[ "$W_ERR" == *'pull request head or state changed'* ]] ;;
  esac || r15_thread_result+=" $race: missing diagnostic."
  ready_reset
done

finding_worker f-missing --resolve
[[ "$W_RC" == 1 && ! -e "$GHFX/review-events" ]] || got="${got:+$got; }unhandled thread: rc $W_RC or write"
for world in f-thread f-human f-reply-bad f-reply-race f-resume; do
  finding_worker "$world"
  record_finding thread_A thread "$Z1"
  land "f-write-$world"
  fx="$BOX/ghfx/f-write-$world"
  cp "$BOX/ghfx/$world/threads" "$fx/threads"
  case "$world" in
    f-reply-bad) touch "$fx/reply-bad" ;;
    f-reply-race) touch "$fx/reply-race" ;;
    f-resume) touch "$fx/resolve-fail" ;;
  esac
  finding_worker "f-write-$world" --resolve
  events="$(cat "$fx/review-events" 2>/dev/null || true)"
  case "$world" in
    f-thread)
      expected="reply thread_A $Z1"$'\n''resolve thread_A'
      [[ "$W_RC" == 0 && "$events" == "$expected" ]] || got="${got:+$got; }treated bot thread: rc $W_RC, '$events'"
      ready_is 'verified bot thread now resolved' 0 "ready $HEADNOW" "f-write-$world"
      finding_worker "f-write-$world" --resolve
      [[ "$W_RC" == 0 && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected" ]] \
        || got="${got:+$got; }resumed thread acted twice"
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body +=
            "\n\n✅ Confirmed as addressed by @worker-account"' \
        "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
      ready_is 'the CodeRabbit confirmation preserves the verified original finding' 0 "ready $HEADNOW" "f-write-$world"
      finding_worker "f-write-$world" --resolve
      [[ "$W_RC" == 0 && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected" ]] \
        || got="${got:+$got; }CodeRabbit confirmation: rc $W_RC or a repeated write"
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body |=
            sub("\n\n✅ Confirmed as addressed by @worker-account$"; "\n\n✅ Addressed in commits deadbeef to 0123456")' \
        "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
      ready_is 'the CodeRabbit commit range preserves the verified original finding' 0 "ready $HEADNOW" "f-write-$world"
      jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[0].body |= "New finding. " + .' \
        "$fx/threads" > "$fx/next"
      mv "$fx/next" "$fx/threads"
      ready_is 'edit after the thread was resolved invalidates its disposition' 1 'not-ready threads: ' "f-write-$world"
      ;;
    f-resume)
      expected="reply thread_A $Z1"$'\n''resolve thread_A'
      [[ "$W_RC" == 3 && "$events" == "$expected" ]] || got="${got:+$got; }failed resolve: rc $W_RC, '$events'"
      rm "$fx/resolve-fail"
      finding_worker "f-write-$world" --resolve
      [[ "$W_RC" == 0 && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected"$'\n''resolve thread_A' ]] \
        || got="${got:+$got; }resume after a verified reply: rc $W_RC or duplicate reply"
      ;;
    f-human) [[ "$W_RC" == 1 && -z "$events" ]] || got="${got:+$got; }human thread: rc $W_RC, '$events'" ;;
    f-reply-bad|f-reply-race)
      [[ "$W_RC" != 0 && "$events" == "reply thread_A $Z1" ]] \
        || got="${got:+$got; }unverified or raced reply: rc $W_RC, '$events'"
      ;;
  esac
  ready_reset
done
if [ -z "$got" ]; then
  pass 'review findings have verified dispositions'
else
  fail 'review findings have verified dispositions' \
    'complete pages, evidence for the current finding, and only verified fixes auto-resolve bot threads' "$got"
fi

findings_got="$got"
got=""
foreign_commit="$(gitc commit-tree "$B^{tree}" -m 'unrelated evidence')"
for world in legacy fixed deferred rejected prose wrong-result edited another-pr missing ambiguous unknown empty-reason missing-commit foreign-commit long-reply \
  rabbit rabbit-edited rabbit-other-bot rabbit-other-suffix rabbit-other-login rabbit-no-author rabbit-extra rabbit-race; do
  serve "reply-source-$world"
  src="$BOX/ghfx/reply-source-$world"
  bot=coderabbitai
  [ "$world" != rabbit-other-bot ] || bot=reviewer
  thread_fixture Bot "$bot" > "$src/threads"
  [ "$world" != another-pr ] || printf 'j0ruge/another\n' > "$src/repo"
  finding_worker "reply-source-$world"
  fp="$(jq -r '.fingerprint' <<< "$W_OUT")"
  if [ "$W_RC" != 0 ] || ! [[ "$fp" =~ ^[0-9a-f]{40}$ ]]; then
    got="${got:+$got; }$world: failed to inventory original finding"
    continue
  fi

  outcome=fixed reply_verb=Fixed evidence="$Z1" reason='Recorded treatment with evidence.'
  edit='.' want_rc=1 expected_events="" diagnostic="" closed=true
  case "$world" in
    legacy) outcome="" ;;
    deferred|rabbit) outcome=deferred reply_verb=Deferred ;;
    rejected) outcome=rejected reply_verb=Rejected ;;
    wrong-result) outcome=rejected ;;
    missing|long-reply) diagnostic='has no disposition' ;;
    ambiguous) diagnostic='has an ambiguous disposition' ;;
    unknown) outcome=ignored; diagnostic='has an invalid disposition' ;;
    empty-reason) reason=""; diagnostic='has an invalid disposition' ;;
    missing-commit) evidence=1111111111111111111111111111111111111111; diagnostic='has an unverified evidence commit' ;;
    foreign-commit) evidence="$foreign_commit"; diagnostic='has an unverified evidence commit' ;;
    edited|another-pr|rabbit-edited|rabbit-other-bot|rabbit-other-suffix) diagnostic='has a disposition with a different fingerprint' ;;
  esac
  disposition="review-disposition thread thread_A $fp ${outcome:+$outcome }$evidence${reason:+ $reason}"
  [ "$world" = long-reply ] || printf '\n%s\n' "$disposition" >> "$MD/40-review-r2.md"
  case "$world" in
    missing)
      # A prior round still claims the thread after the current evidence disappears.
      land "reply-previous-$world"
      sed -i '/^review-disposition /d' "$MD/40-review-r2.md" ;;
    ambiguous) printf '%s\n' "$disposition" >> "$MD/40-review-r2.md" ;;
  esac
  land "reply-$world"
  fx="$BOX/ghfx/reply-$world"
  body="$reply_verb in $Z1 (finding $fp)."
  suffix=$'\n\n✅ Addressed in commits ed7c344 to 2b1028c'
  prior_reply=""
  case "$world" in
    legacy|fixed|deferred|rejected)
      want_rc=0 closed=false
      expected_events="reply thread_A $Z1"$'\n''resolve thread_A' ;;
    prose|wrong-result)
      diagnostic='has a missing or different reply'
      prior_reply="$body"
      [ "$world" != prose ] || prior_reply='The evidence is committed.' ;;
    long-reply) prior_reply="Deferred in $Z1 (finding $fp)." ;;
    edited) edit='.comments.nodes[0].body += " Edited."' ;;
    rabbit*)
      edit='.resolvedBy.login = "review-bot[bot]" | .comments.nodes[0].body += $suffix'
      case "$world" in
        rabbit) want_rc=0; expected_events="reply thread_A $Z1" ;;
        rabbit-edited) suffix=" Edited.$suffix" ;;
        rabbit-other-suffix) suffix=$'\n\n✅ Confirmed as addressed by @worker-account' ;;
        rabbit-other-login) printf 'other-account\n' > "$fx/login" ;;
        rabbit-extra) diagnostic="has a missing or different reply"; prior_reply='A different reply.' ;;
        rabbit-race) touch "$fx/reply-race"; expected_events="reply thread_A $Z1" ;;
      esac ;;
  esac
  case "$world" in
    rabbit-other-login|rabbit-no-author) diagnostic='has a missing or different reply' ;;
  esac
  jq --argjson closed "$closed" --arg suffix "$suffix" --arg reply "$prior_reply" --arg world "$world" '
    .data.repository.pullRequest |= (
      if $world == "rabbit-no-author" then .author = null else . end |
      .reviewThreads.nodes[0] |= (
        .isResolved = $closed | .resolvedBy = (if $closed then {login:"worker-account"} else null end) |
        '"$edit"' |
        if $reply == "" then . else
          .comments.totalCount = 2 | .comments.nodes +=
            [{id:"earlier_reply",body:$reply,author:{login:"worker-account",__typename:"User"}}]
        end
      )
    )' "$src/threads" > "$fx/threads"

  if [ "$world" = long-reply ]; then
    jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.totalCount = 3' "$fx/threads" > "$fx/next"
    mv "$fx/next" "$fx/threads"
    jq '{data:{node:(.data.repository.pullRequest.reviewThreads.nodes[0] |
      .comments.pageInfo = {hasNextPage:false,endCursor:null} | .comments.nodes +=
      [{id:"later_comment",body:"A follow-up finding.",author:{login:"coderabbitai",__typename:"Bot"}}])}}' \
      "$fx/threads" > "$fx/thread-comments"
  fi

  case "$world" in
    rabbit|rabbit-other-login|rabbit-no-author|rabbit-race)
      ready_is "$world before author reply" 1 'not-ready threads: resolved thread thread_A has a missing or different reply' "reply-$world"
      [ ! -e "$fx/review-events" ] || got="${got:+$got; }$world: readiness wrote to the thread" ;;
  esac
  finding_worker "reply-$world" --resolve
  if [[ "$W_RC" != "$want_rc" || "$(cat "$fx/review-events" 2>/dev/null)" != "$expected_events" ]]; then
    got="${got:+$got; }$world: resolution rc $W_RC, '$W_OUT', or unexpected events"
  fi
  if [ -n "$diagnostic" ] && [ "$W_OUT" != "not-ready threads: resolved thread thread_A $diagnostic" ]; then
    got="${got:+$got; }$world: resolution reported '$W_OUT' instead of '$diagnostic'"
  fi
  if [ "$want_rc" = 0 ]; then
    jq -e --arg body "$body" --arg world "$world" '.data.repository.pullRequest.reviewThreads.nodes[0] |
      .isResolved and .comments.totalCount == 2 and .comments.nodes[1].body == $body and
      .comments.nodes[1].author.login == "worker-account" and
      ($world != "rabbit" or .resolvedBy.login == "review-bot[bot]")' >/dev/null "$fx/threads" ||
      got="${got:+$got; }$world: exact reply or closed state missing"
    ready_is "$world after reply" 0 "ready $HEADNOW" "reply-$world"
    finding_worker "reply-$world" --resolve
    [[ "$W_RC" == 0 && "$(cat "$fx/review-events" 2>/dev/null)" == "$expected_events" ]] ||
      got="${got:+$got; }$world: retry was refused or wrote again"
  elif [ -n "$diagnostic" ]; then
    ready_is "$world" 1 "not-ready threads: resolved thread thread_A $diagnostic" "reply-$world"
  fi
  ready_reset
done
if [ -z "$got" ]; then
  pass 'review replies match the verified disposition'
else
  fail 'review replies match the verified disposition' 'exact replies, safe retries and distinct refusal reasons' "$got"
fi
got="$findings_got"

got=""
serve f-followups
followup_source="$BOX/ghfx/f-followups"
jq '.data.repository.pullRequest.reviewThreads.nodes[0] |= (
      .isResolved = true | .comments.totalCount = 4 | .comments.nodes +=
      [{id:"worker_reply",body:"",author:{login:"worker-account",__typename:"User"}}])' \
  "$BOX/ghfx/f-thread/threads" > "$followup_source/threads"
jq '{data:{node:(.data.repository.pullRequest.reviewThreads.nodes[0] |
      .comments.pageInfo = {hasNextPage:true,endCursor:"more"} | .comments.nodes +=
      [{id:"followup_A",body:"The first result still differs.",author:{login:"reviewer",__typename:"Bot"}}])}}' \
  "$followup_source/threads" > "$followup_source/thread-comments"
jq '.data.node.comments |= (.pageInfo = {hasNextPage:false,endCursor:null} | .nodes =
      [{id:"followup_B",body:"The second result still differs.",author:{login:"reviewer",__typename:"Bot"}}])' \
  "$followup_source/thread-comments" > "$followup_source/thread-comments.next"
finding_worker f-followups
record_finding thread_A thread "$Z1"
original_fingerprint="$(jq -r 'select(.id == "thread_A").fingerprint' <<< "$W_OUT")"
record_finding followup_A comment "$Z1"
record_finding followup_B comment "$Z1"
land f-followups-handled
fx="$BOX/ghfx/f-followups-handled"
cp "$followup_source"/thread-comments{,.next} "$fx/"
reply="Fixed in $Z1 (finding $original_fingerprint)."
jq --arg reply "$reply" '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[1].body = $reply' \
  "$followup_source/threads" > "$fx/threads"
jq --arg reply "$reply" '.data.node.comments.nodes[1].body = $reply' "$fx/thread-comments" > "$fx/next"
mv "$fx/next" "$fx/thread-comments"
ready_is 'two later bot comments have evidence' 0 "ready $HEADNOW" f-followups-handled
finding_worker f-followups-handled --resolve
[[ "$W_RC" == 0 && ! -e "$fx/review-events" ]] || got="${got:+$got; }resolved threads were rewritten or refused"
cp "$fx/thread-comments.next" "$fx/last-page"
jq '.data.node.comments.nodes[0].body += " Edited."' "$fx/last-page" > "$fx/thread-comments.next"
ready_is 'edit on a later comment page invalidates only its disposition' 1 'not-ready threads: comment followup_B ' f-followups-handled
jq '.data.node.comments.nodes[0].id = "followup_A"' "$fx/last-page" > "$fx/thread-comments.next"
ready_is 'duplicate nested comment pages are unreadable' 3 '' f-followups-handled
cp "$fx/last-page" "$fx/thread-comments.next"
touch "$fx/thread-comments-next.fail"
finding_worker f-followups-handled
[[ "$W_RC" == 3 && -z "$W_OUT" ]] || got="${got:+$got; }incomplete comment inventory was emitted"
ready_is 'missing nested comment page' 3 '' f-followups-handled
rm "$fx/thread-comments-next.fail"
sed -i '/^review-disposition comment followup_B /d' "$MD/40-review-r2.md"
land f-followups-without-record
no_record="$BOX/ghfx/f-followups-without-record"
cp "$fx"/{threads,thread-comments,thread-comments.next} "$no_record/"
ready_is 'every follow-up needs its own disposition' 1 'not-ready threads: comment followup_B ' f-followups-without-record
jq '.data.node.comments.nodes[0].author.__typename = "User"' "$fx/last-page" > "$no_record/thread-comments.next"
finding_worker f-followups-without-record
record_finding followup_B comment "$Z1"
land f-followups-human
cp "$no_record"/{threads,thread-comments,thread-comments.next} "$BOX/ghfx/f-followups-human/"
ready_is 'a later human comment cannot be disposed by the worker' 1 'not-ready threads: comment followup_B ' f-followups-human
sed -i '/^review-disposition thread thread_A /d' "$MD/40-review-r2.md"
land f-followups-without-thread
no_thread="$BOX/ghfx/f-followups-without-thread"
cp "$fx"/{threads,thread-comments,thread-comments.next} "$no_thread/"
ready_is 'dropping a worker thread disposition does not hide it' 1 'not-ready threads: resolved thread thread_A ' f-followups-without-thread
jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[1].body += " Edited."' \
  "$fx/threads" > "$no_thread/threads"
jq '.data.node.comments.nodes[1].body += " Edited."' "$fx/thread-comments" > "$no_thread/thread-comments"
ready_is 'a comment disposition still claims its thread after the worker reply is edited' \
  1 'not-ready threads: resolved thread thread_A ' f-followups-without-thread
jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.totalCount = 2' \
  "$fx/threads" > "$no_thread/threads"
ready_is 'a recorded follow-up missing from GitHub stops readiness' \
  1 'not-ready threads: comment followup_A is missing' f-followups-without-thread
sed -i '/^review-disposition /d' "$MD/40-review-r2.md"
land f-followups-historical
historical="$BOX/ghfx/f-followups-historical"
cp "$no_thread"/thread-comments "$historical/"
cp "$fx"/thread-comments.next "$historical/"
jq '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[1].body += " Edited."' \
  "$fx/threads" > "$historical/threads"
ready_is 'a previous committed round still identifies a handled thread' \
  1 'not-ready threads: resolved thread thread_A ' f-followups-historical
finding_worker f-followups-historical --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: resolved thread thread_A '* && ! -e "$historical/review-events" ]] \
  || got="${got:+$got; }historical thread: review resolution rc $W_RC or write"
land f-followups-worker-reply-removed
removed_reply="$BOX/ghfx/f-followups-worker-reply-removed"
jq --slurpfile page "$historical/thread-comments" '
  .data.repository.pullRequest.reviewThreads.nodes[0].comments |=
    (.totalCount = 2 | .nodes = [.nodes[0], $page[0].data.node.comments.nodes[2]])
' "$historical/threads" > "$removed_reply/threads"
ready_is 'a surviving follow-up retains its scope after the worker reply is removed' \
  1 'not-ready threads: recorded follow-up followup_A occupies an earlier comment position' f-followups-worker-reply-removed
finding_worker f-followups-worker-reply-removed --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: recorded follow-up followup_A occupies an earlier comment position' && ! -e "$removed_reply/review-events" ]] \
  || got="${got:+$got; }removed worker reply: review resolution rc $W_RC or write"
land f-followups-only-edited-original
only_original="$BOX/ghfx/f-followups-only-edited-original"
jq '
  .data.repository.pullRequest.reviewThreads.nodes[0].comments |=
    (.totalCount = 1 | .nodes = [.nodes[0] | .body += " Edited finding."])
' "$removed_reply/threads" > "$only_original/threads"
ready_is 'a historical thread with only its edited finding still needs evidence' \
  1 'not-ready threads: resolved thread thread_A ' f-followups-only-edited-original
finding_worker f-followups-only-edited-original --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: resolved thread thread_A '* && ! -e "$only_original/review-events" ]] \
  || got="${got:+$got; }historical single comment: review resolution rc $W_RC or write"
land f-historical-thread-at-final-read
final_only="$BOX/ghfx/f-historical-thread-at-final-read"
jq '.data.repository.pullRequest.reviewThreads |= (.totalCount = 0 | .nodes = [])' \
  "$only_original/threads" > "$final_only/threads"
cp "$only_original/threads" "$final_only/threads-after-first-read"
finding_worker f-historical-thread-at-final-read --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: resolved thread thread_A '* &&
   -e "$final_only/initial-threads-read" && ! -e "$final_only/review-events" ]] \
  || got="${got:+$got; }historical thread in final inventory: rc $W_RC or missing refusal"
finding_worker f-followups
record_finding thread_A thread "$Z1"
land f-followup-in-reply-position
shifted="$BOX/ghfx/f-followup-in-reply-position"
jq --arg reply "$reply" '.data.repository.pullRequest.reviewThreads.nodes[0].comments.nodes[1].body = $reply' \
  "$removed_reply/threads" > "$shifted/threads"
ready_is 'a known follow-up cannot supply worker reply evidence' \
  1 'not-ready threads: recorded follow-up followup_A occupies an earlier comment position' f-followup-in-reply-position
finding_worker f-followup-in-reply-position --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: recorded follow-up followup_A occupies an earlier comment position' && ! -e "$shifted/review-events" ]] \
  || got="${got:+$got; }displaced follow-up: review resolution rc $W_RC or write"
serve f-reopened-with-followup
reopened="$BOX/ghfx/f-reopened-with-followup"
jq --slurpfile page "$historical/thread-comments" '
  .data.repository.pullRequest.reviewThreads.nodes[0] |=
    (.isResolved = false | .comments.totalCount = 1 | .comments.nodes = [$page[0].data.node.comments.nodes[2]])
' "$historical/threads" > "$reopened/threads"
finding_worker f-reopened-with-followup
record_finding thread_A thread "$Z1"
land f-reopened-with-disposition
cp "$reopened/threads" "$BOX/ghfx/f-reopened-with-disposition/threads"
finding_worker f-reopened-with-disposition --resolve
[[ "$W_RC" == 1 && "$W_OUT" == 'not-ready threads: recorded follow-up followup_A occupies an earlier comment position' &&
   ! -e "$BOX/ghfx/f-reopened-with-disposition/review-events" ]] \
  || got="${got:+$got; }reopened follow-up: position must be refused before any GitHub write"
ready_reset
serve f-edited-original-unclaimed
cp "$only_original/threads" "$BOX/ghfx/f-edited-original-unclaimed/threads"
ready_is 'a bot finding closed without author participation blocks readiness' \
  1 'not-ready threads: resolved thread thread_A ' f-edited-original-unclaimed
serve f-followups-unclaimed
unclaimed="$BOX/ghfx/f-followups-unclaimed"
cp "$historical"/{threads,thread-comments,thread-comments.next} "$unclaimed/"
ready_is 'an unrelated resolved thread with an author reply stays outside reconciliation' 0 "ready $B" f-followups-unclaimed
serve f-removed-reply-unclaimed
cp "$removed_reply/threads" "$BOX/ghfx/f-removed-reply-unclaimed/threads"
ready_is 'a surviving bot comment cannot replace author participation' \
  1 'not-ready threads: resolved thread thread_A ' f-removed-reply-unclaimed
finding_worker f-followups-unclaimed
record_finding followup_A comment "$Z1"
land f-followups-comment-only
cp "$unclaimed"/{threads,thread-comments,thread-comments.next} "$BOX/ghfx/f-followups-comment-only/"
ready_is 'a comment disposition alone claims its thread' \
  1 'not-ready threads: resolved thread thread_A ' f-followups-comment-only
ready_reset
if [ -z "$got" ]; then
  pass 'later bot comments require complete pages and individual evidence'
else
  fail 'later bot comments require complete pages and individual evidence' 'matching evidence passes; changed, human and unreadable comments stop' "$got"
fi


# R4: a whole acknowledgment is informational, not an exemption for actionable text.
got=""
for world in plain-en plain-pt plain-case plain-finding plain-request plain-empty-request; do
  serve "$world"
  state=APPROVED
  expected_finding=false
  expected_request=false
  expected_rc=0
  expected_output="ready $B"
  case "$world" in
    plain-en) body='Approved.' ;;
    plain-pt) body='Aprovado.' ;;
    plain-case) body=$' \nAPROVADA\t' ;;
    plain-finding)
      body=$'Aprovado.\nPlease handle the missing value.'
      expected_finding=true
      expected_rc=1
      expected_output='not-ready findings: review 23 '
      ;;
    plain-request|plain-empty-request)
      body='Aprovado.'
      [ "$world" != plain-empty-request ] || body=''
      state=CHANGES_REQUESTED
      expected_request=true
      expected_rc=1
      expected_output='not-ready findings: changes requested by reviewer'
      ;;
  esac
  review_fixture 23 "$state" "$body" User > "$BOX/ghfx/$world/reviews.2" \
    || got="${got:+$got; }$world: could not materialize review fixture"
  finding_worker "$world"
  if [ "$W_RC" != 0 ] || ! jq -es --argjson finding "$expected_finding" --argjson request "$expected_request" '
    map(select(.kind == "review")) | length == 1 and
    (.[0] | .id == "23" and .actor == "User" and .finding == $finding and .activeRequest == $request)
  ' >/dev/null <<< "$W_OUT"; then
    got="${got:+$got; }$world: inventory did not classify review 23 (rc $W_RC)"
  fi
  ready_is "$world" "$expected_rc" "$expected_output" "$world"
  if [ "$expected_rc" = 0 ] && [ "$W_OUT" != "$expected_output" ]; then
    got="${got:+$got; }$world: expected the exact ready SHA"
  fi
done
if [ -z "$got" ]; then
  pass 'plain human approvals do not hide actionable findings'
else
  fail 'plain human approvals do not hide actionable findings' 'acknowledgment ready, actionable text or active request blocked' "$got"
fi

got=""
for world in resolved-valid resolved-absent resolved-number resolved-null resolved-bad-count resolved-bad-nodes resolved-bad-body open-absent; do
  serve "$world"
  case "$world" in
    resolved-valid) edit='.isResolved = true | .resolvedBy = {login:"worker-account"}' ;;
    resolved-absent) edit='.isResolved = true | del(.comments)' ;;
    resolved-number) edit='.isResolved = true | .comments = 17' ;;
    resolved-null) edit='.isResolved = true | .comments = null' ;;
    resolved-bad-count) edit='.isResolved = true | .comments.totalCount = 2' ;;
    resolved-bad-nodes) edit='.isResolved = true | .comments.nodes = {}' ;;
    resolved-bad-body) edit='.isResolved = true | .comments.nodes[0].body = null' ;;
    open-absent) edit='del(.comments)' ;;
  esac
  thread_fixture User | jq ".data.repository.pullRequest.reviewThreads.nodes[0] |= ($edit)" > "$BOX/ghfx/$world/threads" \
    || got="${got:+$got; }$world: could not materialize thread fixture"
  finding_worker "$world"
  case "$world" in
    resolved-valid|resolved-absent)
      if [ "$W_RC" != 0 ] || ! jq -es '
        length == 1 and (.[0] | .id == "thread_A" and .kind == "thread" and .isResolved)
      ' >/dev/null <<< "$W_OUT"; then
        got="${got:+$got; }$world: inventory did not return the resolved thread (rc $W_RC)"
      fi
      if [ "$world" = resolved-valid ]; then
        ready_is "$world" 0 "ready $B" "$world"
      else
        ready_is "$world" 1 'not-ready threads: resolved thread thread_A ' "$world"
      fi
      ;;
    *)
      if [[ "$W_RC" != 3 || -n "$W_OUT" || "$W_ERR" != *"answered an invalid page"* ]]; then
        got="${got:+$got; }$world: inventory did not reject the page (rc $W_RC, $W_ERR)"
      fi
      ready_is "$world" 3 '' "$world"
      if [[ -n "$W_OUT" || "$W_ERR" != *"answered an invalid page"* ]]; then
        got="${got:+$got; }$world: readiness did not reject the page (rc $W_RC, $W_ERR)"
      fi
      ;;
  esac
done
if [ -z "$got" ]; then
  pass 'review findings and readiness reject malformed resolved threads'
else
  fail 'review findings and readiness reject malformed resolved threads' 'resolved controls ready, malformed pages rejected by both readers' "$got"
fi

# I10: materialized decisions and one consent for the exact merge request.
got=""
ready_reset
# The heading, multiline ◆ decision and recommended receipt follow the L5 mission.
# Question IDs and escaped inline text follow record_grill in bin/sdd-plan-codex.
cat > "$BOX/grill" <<'GRILL'
## Grill decisions

1. Question 0123456789abcdef0123456789abcdef
   - question: Use the first setting?
   - answer: (other: Keep &lt;x&gt; and \[brackets\]&#10;on two lines)

2. Question fedcba9876543210fedcba9876543210
   - question: Use the second setting?
   - answer: (other: Keep &lt;x&gt; and \[brackets\]&#10;on two lines)

3. **◆ Keep the owner's option.**
   Apply it only to this lot.
   - answer: (recommended)
GRILL
{ printf '\n'; cat "$BOX/grill"; printf '\n## Next section\n\nNot a grill choice.\n'; } >> "$MD/00-missao.md"
land grill-good
grill_head="$HEADNOW"
grill_body="$(cat "$BOX/grill")"
serve_grill_body() {
  jq -cn --arg body "$2" '{body:$body}' > "$BOX/ghfx/$1/body"
}
printf '## Summary\nPublished changes.\n' > "$BOX/pr-remainder"
# Reproduce the zero-based substitutions recorded for Claude Code in TODO.md.
COMMAND="$ROOT/commands/sdd-worker.md"
rendered_worker_command="$BOX/rendered-worker.md"
awk -v arguments='campaign-from-command request-word 765 other-body four five six seven eight nine' '
  BEGIN { count = split(arguments, words, " ") }
  {
    for (i = 1; i <= count; i++) gsub("\\$" (i - 1), words[i])
    if (gsub(/\$ARGUMENTS/, arguments)) has_arguments = 1
    print
  }
  END { if (!has_arguments) print "\nARGUMENTS: " arguments }
' "$COMMAND" > "$rendered_worker_command" || {
  printf '%s\n' '  SENSOR-BROKEN  could not render the worker command' >&2
  exit 94
}
publish_fixture_grill() (
  awk '/^### `pr`$/ { on=1; next } on && /^### / { exit }
    on && /^\x60\x60\x60bash$/ { code=1; next } code && /^\x60\x60\x60$/ { exit } code' \
    "$1" > "$BOX/pr-procedure"
  [ -s "$BOX/pr-procedure" ] || exit 1
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$BOX/pr-procedure"
  sdd-worker() { "$WORKER" "$@"; }
  export GHFX="$BOX/ghfx/$2" PATH="$BOX/stub-ready:$PATH"
  publish_grill "$MD" "$PRN" "$BOX/pr-remainder" &&
    [[ "$(jq -r .body "$GHFX/body" 2>/dev/null)" == "$grill_body"$'\n\n## Summary\nPublished changes.' ]]
)
if ! publish_fixture_grill "$COMMAND" grill-good; then
  got='pr act did not publish the materialized grill and preserve the rest of the body'
  serve_grill_body grill-good "$grill_body"
fi
serve grill-rendered "$grill_head"
rendered_pr_error=
publish_fixture_grill "$rendered_worker_command" grill-rendered ||
  rendered_pr_error='published content, PR or mission differed'
worker pr-grill "$MD"
[[ "$W_RC" == 0 && "$W_OUT" == "$grill_body" ]] || got="${got:+$got; }publisher: rc $W_RC or decisions changed"
ready_is 'every published decision matches its receipt' 0 "ready $grill_head" grill-good
for grill_case in answer identity diamond absent unread; do
  serve "grill-$grill_case" "$grill_head"
  case "$grill_case" in
    answer) body="$(sed '0,/Keep/{s/Keep/Change/;}' "$BOX/grill")" ;;
    identity) body="${grill_body/fedcba9876543210fedcba9876543210/0123456789abcdef0123456789abcdef}" ;;
    diamond) body="$(sed "s/Keep the owner's option/Change the owner's option/" "$BOX/grill")" ;;
    absent|unread) body=$'## Grill decisions\n\n## Summary\n\nNo receipts here.' ;;
  esac
  serve_grill_body "grill-$grill_case" "$body"
  if [ "$grill_case" = unread ]; then
    touch "$BOX/ghfx/grill-unread/body.partial"
    ready_is 'unreadable body' 3 '' grill-unread
  else
    ready_is "$grill_case" 1 'not-ready grill: ' "grill-$grill_case"
  fi
done

awk '/^### `merge`$/ { on=1; next } on && /^### / { exit }
  on && /^\x60\x60\x60bash$/ { code=1; next } code && /^\x60\x60\x60$/ { exit } code' \
  "$ROOT/commands/sdd-worker.md" > "$BOX/merge-procedure"
if [ -s "$BOX/merge-procedure" ]; then
  campaign_dir="$BOX/r-camp"
  mkdir -p "$campaign_dir"
  merge_path="$BOX/stub-ready:$PATH"
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$BOX/merge-procedure"
  sdd-worker() {
    case "$1" in
      budget) printf 'budget\n' >> "$GHFX/guards"; return "${I10_BUDGET:-0}" ;;
      allows)
        printf 'allows\n' >> "$GHFX/guards"
        [[ "$#" == 7 && "$6" == --head && "$7" == "$(jq -r .headRefOid "$GHFX/view")" ]] || return 2
        printf 'L1\n'; return 1 ;;
      *) "$WORKER" "$@" ;;
    esac
  }
  consent=""
  merge_rc=0
  export GHFX="$BOX/ghfx/grill-good"
  consent="$(PATH="$merge_path" merge_checked "$campaign_dir" "$MD" "$PRN")" || merge_rc=$?
  [[ "$merge_rc" == 1 && "$consent" == *"$grill_head"* && ! -e "$GHFX/merges" ]] \
    || got="${got:+$got; }assisted proposal did not bind the first head or attempted a merge"
  land grill-next-head
  serve_grill_body grill-next-head "$grill_body"
  export GHFX="$BOX/ghfx/grill-next-head"
  merge_rc=0
  next_consent="$(PATH="$merge_path" merge_checked "$campaign_dir" "$MD" "$PRN" "$consent")" || merge_rc=$?
  [[ "$merge_rc" == 1 && "$next_consent" == *"$HEADNOW"* && ! -e "$GHFX/merges" ]] \
    || got="${got:+$got; }old consent was not rejected on the new head of the same PR"
  merge_rc=0
  I10_BUDGET=1 PATH="$merge_path" merge_checked "$campaign_dir" "$MD" "$PRN" "$next_consent" || merge_rc=$?
  [[ "$merge_rc" != 0 && ! -e "$GHFX/merges" ]] || got="${got:+$got; }yes bypassed a budget refusal"
  merge_rc=0
  PATH="$merge_path" merge_checked "$campaign_dir" "$MD" "$PRN" "$next_consent" || merge_rc=$?
  [[ "$merge_rc" == 0 && "$(cat "$GHFX/merges" 2>/dev/null)" == "$HEADNOW" &&
     "$(cat "$GHFX/guards")" == $'budget\nallows\nbudget\nbudget\nallows' ]] \
    || got="${got:+$got; }the new yes did not revalidate gates and merge only the reviewed head"
  unset -f sdd-worker merge_checked
else
  got="${got:+$got; }no executable assisted consent procedure"
fi
ready_reset
if [ -z "$got" ]; then
  pass 'merge binds answers and consent to head'
else
  fail 'merge binds answers and consent to head' 'exact decisions in the PR and fresh consent after a head change' "$got"
fi

got="$r15_thread_result"
for world in grill-fenced-only grill-fenced-real grill-duplicate; do
  {
    cat <<'EXAMPLES'

## Examples

   ````markdown
## Grill decisions
1. A fenced example.
```
## Grill decisions
2. A shorter fence does not close the block.
~~~~
## Grill decisions
3. A different fence does not close the block.
````
~~~~markdown
~~~~ trailing text
## Grill decisions
4. A closing fence cannot carry text.
~~~~~

## Decisions elsewhere do grill
1. A heading outside the contract.
EXAMPLES
    if [ "$world" != grill-fenced-only ]; then
      printf '\n'
      cat "$BOX/grill"
    fi
    if [ "$world" = grill-duplicate ]; then
      printf '\n%s\n\n1. A second real section.\n' "$(sed -n '/^## Decis/p' "$ROOT/templates/missao.md")"
    fi
    printf '\n## Next section\n\nNot a grill choice.\n'
  } >> "$MD/00-missao.md"
  land "$world"
  worker pr-grill "$MD"
  case "$world" in
    grill-fenced-only)
      [[ "$W_RC" == 0 && -z "$W_OUT" ]] || got+=" examples became decisions (rc $W_RC)."
      ready_is "$world" 0 "ready $HEADNOW" "$world"
      ;;
    grill-fenced-real)
      [[ "$W_RC" == 0 && "$W_OUT" == "$grill_body" ]] || got+=" real decisions lost (rc $W_RC)."
      serve_grill_body "$world" "$grill_body"
      ready_is "$world" 0 "ready $HEADNOW" "$world"
      ;;
    grill-duplicate)
      [[ "$W_RC" == 1 && -z "$W_OUT" ]] || got+=" duplicate sections accepted (rc $W_RC)."
      ready_is "$world" 1 'not-ready grill: cannot read the choices' "$world"
      ;;
  esac
  ready_reset
done
if [ -z "$got" ]; then
  pass 'worker uses fresh thread evidence and actual grill decisions'
else
  fail 'worker uses fresh thread evidence and actual grill decisions' \
    'no stale thread writes, examples ignored and duplicate grill sections refused' "$got"
fi

# R22: examples must not shadow the section; code within a choice is part of the receipt.
got=""
cat > "$BOX/fenced-choice" <<'GRILL'
## Grill decisions

```markdown
1. Not an actual choice.
```

1. Use these settings.
   ```ini
   mode = safe

   ## Grill decisions
   - This is data, not a nested list.
   ```

   ## Details of the choice

   - answer: (recommended)

```text
## Grill decisions
## Next section
Keep this line verbatim too.
```
GRILL
# The introductory example is not part of the receipt, even when it has a numbered item.
fenced_expected="$(sed '3,6d' "$BOX/fenced-choice")"
fenced_truncated="$(sed -e '3,6d' -e '/^   ```ini$/,/^   ```$/d' "$BOX/fenced-choice")"
for world in choice-code list-shadow list-fence list-dedent nested-fence invalid-info indented-code; do
  grill_expected="$fenced_expected"
  grill_truncated="$fenced_truncated"
  if [ "$world" = list-shadow ]; then
    grill_expected="$(cat "$BOX/grill")"
    grill_truncated='## Summary'
  fi
  {
    printf '\n## Examples\n\n'
    case "$world" in
      choice-code) ;;
      list-shadow)
        printf '%s\n' '- ```text' '  An example.' '  ```'
        ;;
      list-fence)
        printf '1. ```markdown\n\tA tab-indented continuation.\n'
        cat <<'EXAMPLE'
   ## Grill decisions
   1. A list example.
   ```
EXAMPLE
        ;;
      list-dedent)
        cat <<'EXAMPLE'
- ```markdown
  ## Grill decisions

  1. The list ends without a closing fence.
EXAMPLE
        ;;
      nested-fence)
        cat <<'EXAMPLE'
- An example list.

  1. A nested item.

  ~~~markdown
  ## Grill decisions
  1. Back in the parent item.
  ~~~

  ## Grill decisions
  A nested heading outside the code.
EXAMPLE
        ;;
      invalid-info) printf '%s\n' '```not`a-fence' ;;
      indented-code) printf '%s\n' '    ```' ;;
    esac
    printf '\n'
    if [ "$world" = list-shadow ]; then
      cat "$BOX/grill"
    else
      cat "$BOX/fenced-choice"
    fi
    printf '\n## Next section\n\nNot a grill choice.\n'
  } >> "$MD/00-missao.md"
  land "$world"
  worker pr-grill "$MD"
  [[ "$W_RC" == 0 && "$W_OUT" == "$grill_expected" ]] \
    || got="${got:+$got; }$world: renderer did not return the complete receipt (rc $W_RC)"
  serve_grill_body "$world" "$grill_truncated"
  ready_is "$world with omitted code" 1 'not-ready grill: the PR body must start with' "$world"
  serve_grill_body "$world" "$grill_expected"$'\n\n## Summary\n'
  ready_is "$world with verbatim code" 0 "ready $HEADNOW" "$world"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'worker preserves real grill decisions across markdown fences'
else
  fail 'worker preserves real grill decisions across markdown fences' \
    'list examples ignored, complete choice published, truncated PR body refused' "$got"
fi

# R24: only an ordered list starting at 1 can interrupt a paragraph.
got=""
for world in paragraph-dot paragraph-paren paragraph-indented \
    blank-list heading-list fence-list code-list rule-list setext-list quote-list sibling-list interrupt-list; do
  expected=$'## Grill decisions\n\n1. Keep this decision.\n   - answer: (recommended)'
  {
    printf '\n## Examples\n\n'
    case "$world" in
      paragraph-*)
        printf 'Refer to the previous example.\n'
        if [ "$world" = paragraph-indented ]; then printf '    Still the same paragraph.\n'; fi
        if [ "$world" = paragraph-paren ]; then marker='2)'; else marker='2.'; fi
        printf '%s This continues the paragraph.\n' "$marker"
        expected="   $expected"
        ;;
      blank-list) printf 'Refer to the previous example.\n\n' ;;
      heading-list) printf '### More examples\n' ;;
      fence-list) printf '```text\nAn example.\n```\n' ;;
      code-list) printf "    An indented code example.\n" ;;
      rule-list) printf '%s\n' '---' ;;
      setext-list) printf 'An example heading\n===\n' ;;
      quote-list) printf '> An example.\n' ;;
      sibling-list) printf '1. An older example.\n' ;;
      interrupt-list) printf 'Refer to the previous example.\n' ;;
    esac
    if [[ "$world" != paragraph-* ]]; then
      if [ "$world" = interrupt-list ]; then marker='1.'; else marker='2.'; fi
      printf '%s A list example.\n   ## Grill decisions\n   1. Not a choice.\n\n' "$marker"
    fi
    printf '%s\n\n## Next section\n\nNot a grill choice.\n' "$expected"
  } >> "$MD/00-missao.md"
  land "$world"
  worker pr-grill "$MD"
  [[ "$W_RC" == 0 && "$W_OUT" == "$expected" ]] \
    || got="${got:+$got; }$world: renderer did not return the actual decisions (rc $W_RC)"
  serve_grill_body "$world" '## Summary'
  ready_is "$world without decisions" 1 'not-ready grill: the PR body must start with' "$world"
  serve_grill_body "$world" "$expected"$'\n\n## Summary\n'
  ready_is "$world with decisions" 0 "ready $HEADNOW" "$world"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'worker requires grill choices after paragraph continuations'
else
  fail 'worker requires grill choices after paragraph continuations' \
    'actual choices published and required, ordered list examples ignored' "$got"
fi

# R29: the last PR snapshot comes after resolution and its readback.
got=""
for world in unchanged new-request new-body unread-reviews new-thread unread-threads; do
  finding_worker f-thread
  record_finding thread_A thread "$Z1"
  land "r29-$world"
  fx="$BOX/ghfx/r29-$world"
  cp "$BOX/ghfx/f-thread/threads" "$fx/threads"
  want_rc=1 want_out='' want_err=''
  case "$world" in
    unchanged) want_rc=0 ;;
    new-request)
      review_fixture 29 CHANGES_REQUESTED '' User > "$fx/reviews.2-final"
      want_out='not-ready findings: changes requested by reviewer (review 29)'
      ;;
    new-body)
      review_fixture 29 COMMENTED 'Check the default setting.' > "$fx/reviews.2-final"
      want_out='not-ready findings: review 29 has no verified disposition'
      ;;
    unread-reviews)
      touch "$fx/reviews.partial-final"
      want_rc=3 want_err="/pulls/$PRN/reviews failed (rc 1)"
      ;;
    new-thread)
      jq '.data.repository.pullRequest.reviewThreads |=
        (.nodes += [(.nodes[0] | .id = "thread_B")] | .nodes[0].isResolved = true | .totalCount += 1)' "$fx/threads" > "$fx/threads-final"
      want_out='not-ready threads: 1 of 2 review thread(s) not resolved'
      ;;
    unread-threads)
      printf '{}\n' > "$fx/threads-final"
      want_rc=3 want_err='answered an invalid page'
      ;;
  esac
  finding_worker "r29-$world" --resolve
  expected="reply thread_A $Z1"$'\n''resolve thread_A'
  if [[ "$W_RC" != "$want_rc" || "$W_OUT" != "$want_out" ||
        ( -z "$want_err" && -n "$W_ERR" ) || "$W_ERR" != *"$want_err"* ||
        "$(cat "$fx/review-events" 2>/dev/null)" != "$expected" ]]; then
    got="${got:+$got; }$world: rc $W_RC, stdout '$W_OUT', stderr '$W_ERR' or unexpected write"
  fi
  ready_reset
done
for marker in '2.' '2)'; do
  expected="$(printf '## Grill decisions\n\n%s Keep the chosen setting.\n   - answer: (recommended)' "$marker")"
  {
    cat <<'GRILL'

## Earlier section

1. An unrelated list.

## Grill decisions

An introduction to the decisions.
2) An example marker in the paragraph, not a choice.

~~~text
1) An example in a fence.
~~~

- An example list.

  1) A nested example, not a root decision.

GRILL
    printf '%s\n\n## Next section\n' "${expected#*$'\n\n'}"
  } >> "$MD/00-missao.md"
  land "r29-grill-$marker"
  worker pr-grill "$MD"
  [[ "$W_RC" == 0 && "$W_OUT" == "$expected" ]] \
    || got="${got:+$got; }$marker: rc $W_RC, decisions '$W_OUT'"
  serve_grill_body "r29-grill-$marker" '## Summary'
  ready_is "$marker without choices" 1 'not-ready grill: the PR body must start with' "r29-grill-$marker"
  serve_grill_body "r29-grill-$marker" "$expected"
  ready_is "$marker with choices" 0 "ready $HEADNOW" "r29-grill-$marker"
  ready_reset
done
if [ -z "$got" ]; then
  pass 'review uses current inventory and all supported grill markers'
else
  fail 'review uses current inventory and all supported grill markers' \
    'final evidence is fresh and complete, both ordered markers require verbatim choices' "$got"
fi

# --- R27: the mergeable item --------------------------------------------------------------------
got=""
for w in 'm-conflict|CONFLICTING|OPEN' 'm-closed|MERGEABLE|CLOSED' 'm-merged|UNKNOWN|MERGED'; do
  IFS='|' read -r fx mg st <<< "$w"
  serve "$fx"
  printf '{"headRefOid":"%s","mergeable":"%s","state":"%s"}\n' "$B" "$mg" "$st" > "$BOX/ghfx/$fx/view"
  ready_is "$fx" 1 'not-ready mergeable: ' "$fx"
done
if [ -z "$got" ]; then
  pass 'pr-ready: a conflicting or closed pull request fails mergeable'
else
  fail 'pr-ready: a conflicting or closed pull request fails mergeable' \
    'rc 1 and not-ready mergeable: … for each world' "$got"
fi

# --- R28: the head item -------------------------------------------------------------------------
# Ahead: a local commit on top of B. Behind: the pull request head a commit on top of B that adds a
# note to the mission folder, and the checkout back at B, whose rounds are committed, so the review
# item still reads them and its folder is clean.
got=""
serve h-local
printf 'note\n' > "$MD/note.md"; gitc add -A; gitc commit -q -m c
ready_is 'local HEAD ahead' 1 'not-ready head: ' h-local; ready_reset
printf 'note\n' > "$MD/note.md"; land h-behind; gitc reset -q --hard "$B"
[ ! -e "$MD/note.md" ] || got="${got:+$got; }fixture: the checkout did not go back to B"
ready_is 'local HEAD behind' 1 'not-ready head: ' h-behind; ready_reset
[ "$(git -C "$RR" rev-parse HEAD)" = "$B" ] || got="${got:+$got; }fixture: the ready repo did not go back to B"
if [ -z "$got" ]; then
  pass 'pr-ready: a local HEAD that is not the pull request head fails head'
else
  fail 'pr-ready: a local HEAD that is not the pull request head fails head' \
    'rc 1 and not-ready head: … for each world' "$got"
fi

# --- R29: a gh that does not answer, and the wrong shape ----------------------------------------
# Each world breaks one answer of the good one, so only that answer stands between it and ready:
# a failure, a failure after a full answer was printed (a gh that dies on a later page), or an answer
# off the contract — text, a short sha, a name with no owner, an object for the pages (one keyed by
# comments whose receipt is good, read as a list it is ready), nothing at all, a graphql error, and
# threads with no count, keyed instead of listed, or of unknown resolution. Each is rc 3, nothing on
# stdout, the call named on stderr. Then the calls of the wrong shape, rc 2 with the usage.
for w in 'g-view-fail|view|FAIL|gh pr view' 'g-view-rc|view|RC|gh pr view' 'g-view-text|view|not json|gh pr view' \
         'g-view-short|view|{"headRefOid":"a0bf8e9","mergeable":"MERGEABLE","state":"OPEN"}|gh pr view' \
         'g-repo-fail|repo|FAIL|gh repo view' 'g-repo-rc|repo|RC|gh repo view' \
         'g-repo-name|repo|fixture|gh repo view' \
         'g-comments-fail|comments|FAIL|gh api --paginate' 'g-comments-rc|comments|RC|gh api --paginate' \
         'g-comments-keyed|comments.1|KEYED|gh api --paginate' \
         'g-comments-object|comments.1|{"message":"Not Found"}|gh api --paginate' \
         'g-comments-empty|comments.1||gh api --paginate' \
         'g-threads-fail|threads|FAIL|gh api graphql' 'g-threads-rc|threads|RC|gh api graphql' \
         'g-threads-error|threads|{"data":null,"errors":[{"message":"Could not resolve"}]}|gh api graphql' \
         'g-threads-nocount|threads|{"data":{"repository":{"pullRequest":{"reviewThreads":{"nodes":[{"isResolved":true}]}}}}}|gh api graphql' \
         'g-threads-keyed|threads|{"data":{"repository":{"pullRequest":{"reviewThreads":{"totalCount":1,"nodes":{"x":{"isResolved":true}}}}}}}|gh api graphql' \
         'g-threads-unknown|threads|{"data":{"repository":{"pullRequest":{"reviewThreads":{"totalCount":1,"nodes":[{"isResolved":null}]}}}}}|gh api graphql'; do
  IFS='|' read -r fx file body what <<< "$w"
  serve "$fx"
  if [ "$body" = FAIL ]; then
    : > "$BOX/ghfx/$fx/$file.fail"
  elif [ "$body" = RC ]; then
    : > "$BOX/ghfx/$fx/$file.partial"
  elif [ "$body" = KEYED ]; then
    printf '{"1":%s}' "$(comment "$CODEX" "$B" '')" > "$BOX/ghfx/$fx/comments.1"
    : > "$BOX/ghfx/$fx/comments.2"
  else
    printf '%s' "$body" > "$BOX/ghfx/$fx/$file"
    [ "$file" != comments.1 ] || : > "$BOX/ghfx/$fx/comments.2"
  fi
  export GHFX="$BOX/ghfx/$fx"
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && grep -qF "sdd-worker: $what" <<< "$W_ERR" \
    || got="${got:+$got; }$fx: rc $W_RC, stdout '${W_OUT//$'\n'/ / }', stderr '${W_ERR%%$'\n'*}'"
done
export GHFX="$BOX/ghfx/good"
for a in '' "$MD" "$MD|12a" "$MD|#412" "$MD|0" "$RR/nowhere|$PRN" "$MD|$PRN|extra"; do
  IFS='|' read -ra args <<< "$a"
  PATH="$BOX/stub-ready:$PATH" worker pr-ready ${args[@]+"${args[@]}"}
  [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -q '^usage: sdd-worker ' <<< "$W_ERR" \
    || got="${got:+$got; }pr-ready '$a': rc $W_RC, stdout '${W_OUT%%$'\n'*}'"
done
if [ -z "$got" ]; then
  pass 'pr-ready: a gh that does not answer leaves rc 3 and never ready'
else
  fail 'pr-ready: a gh that does not answer leaves rc 3 and never ready' \
    'rc 3, nothing on stdout and the call on stderr for each unread answer; rc 2 for each wrong shape' "$got"
fi

# --- command: the session's command -------------------------------------------------------------
# commands/sdd-worker.md is prose an interactive session follows, so these probes read the file, one
# phrase per markdown line. Each checker prints what the file misses, one item per line; each
# assertion runs it on the file (nothing missed) and on copies with one thing taken out, built here
# from the file and anchored on its text, where it has to name that thing.
# command_verbs — the verbs bin/sdd-worker dispatches, one per line, read from the case of its
# main(): the program is the source, so a verb it gains is a verb the command has to name.
command_verbs() { sed -n '/^main() {$/,/^}$/ s/^    \([a-z][a-z-]*\)) shift; .*cmd_.*/\1/p' "$WORKER"; }

# section <file> <heading> — the lines under `## <heading>`, up to the next `## `.
section() { awk -v h="## $2" '$0 == h { on = 1; next } on && /^## / { exit } on' "$1"; }

# verbs_missing <file> — each verb the file never writes as a call: `sdd-worker <verb>` followed by
# a space, a backtick or the end of the line, so `sdd-worker budgets` is no call of budget.
verbs_missing() {
  local v
  while IFS= read -r v; do
    grep -qE "sdd-worker $v( |\`|\$)" "$1" 2>/dev/null || printf '%s\n' "$v"
  done < <(command_verbs)
}

# acts_unpreceded <file> — each act of ACT_TABLE whose heading `### \`<act>\`` is not in the file
# exactly once, or whose first non-blank line under it is not its allows call, written whole: by
# --lot for plan and by --mission for every other act (act_args, R68).
acts_unpreceded() {
  local row act n first
  for row in "${ACT_TABLE[@]}"; do
    act="${row%% *}"
    act_args "$act" '<L>' '<mission-dir>'
    n="$(grep -cxF "### \`$act\`" "$1" 2>/dev/null)"
    first="$(awk -v h="### \`$act\`" '$0 == h { on = 1; next } on && NF { print; exit }' "$1" 2>/dev/null)"
    [ "$n" = 1 ] && [ "$first" = "\`sdd-worker allows <campaign-dir> ${ACT_ARGS[*]}\`" ] \
      || printf '%s\n' "$act"
  done
}

# prose_missing <file> — what the command sections do not write. The five stops: exactly five numbered
# lines, each phrase on one of them, the pager and the journal in the section. The never list and
# the context rules: each phrase on a bullet of its own section, the last rule naming both verbs a
# new session resumes from. A phrase found only in another section is missing.
prose_missing() {
  local s items p ceiling
  s="$(section "$1" 'Status reports' 2>/dev/null)"
  for p in 'read-only' 'sdd status <mission> --no-gates' 'CHECKOUT-OWNER' 'sdd run rc=' \
           '🟢' '🟡' '🔴' '| Stage | Status |' 'Tests' 'Monitoring' 'Next'; do
    [[ "$s" == *"$p"* ]] || printf 'status: %s\n' "$p"
  done
  s="$(section "$1" 'The five stops' 2>/dev/null)"
  items="$(grep -E '^[0-9]+\. ' <<< "$s")"
  [ "$(grep -c . <<< "$items")" = 5 ] || printf 'stops: not five numbered lines\n'
  for p in '60 minutes' 'positive `REVIEW_MAX_ITER`' 'no round ceiling' 'merge conflict' 'BUDGET_MISSION_USD' 'sdd-worker budget'; do
    grep -qF "$p" <<< "$items" || printf 'stops: %s\n' "$p"
  done
  for p in ON_ESCALATION_CMD journal.md; do grep -qF "$p" <<< "$s" || printf 'stops: %s\n' "$p"; done
  # The fifth stop is a measured spend alone, and the lines of a verb that measured nothing are paged
  # under the names of what it printed (achado #30 of the r5); the line goes to the pager through a
  # variable, never pasted between single quotes (#31).
  ceiling="$(grep -E '^5\. .*campaign-ceiling' <<< "$items" || true)"
  { grep -qF 'campaign US$' <<< "$ceiling" && grep -qF 'campaign known US$' <<< "$ceiling"; } \
    || printf 'stops: campaign-ceiling on a measured spend\n'
  for p in 'SDD_REASON=next-stop' '`no-ceiling`' '`no-spend`'; do
    grep -qF "$p" <<< "$s" || printf 'stops: %s\n' "$p"
  done
  { grep -qF 'SDD_GATE_WHY="$' <<< "$s" && ! grep -qF "SDD_GATE_WHY='" <<< "$s"; } \
    || printf 'stops: SDD_GATE_WHY by variable\n'
  items="$(section "$1" 'Never' 2>/dev/null | grep '^- ')"
  for p in 'Delete a branch or a worktree' 'Push to the base branch' 'visual acceptance' "kit's main checkout"; do
    grep -qF "$p" <<< "$items" || printf 'never: %s\n' "$p"
  done
  items="$(section "$1" 'Context' 2>/dev/null | grep '^- ')"
  for p in 'One line per event' 'returns only its verdict' 'a handoff to a file'; do
    grep -qF "$p" <<< "$items" || printf 'context: %s\n' "$p"
  done
  items="$(grep -F 'sdd-worker level' <<< "$items")"
  grep -qF 'sdd-worker next' <<< "$items" || printf 'context: resumes from level and next\n'
}

# control <label> <checker> <want> <sed script> — runs <checker> on a copy of the command edited by
# <sed script>; appends to got unless the checker printed exactly <want>, one item per line, never
# empty. A sed that stops matching leaves the copy equal to the file, where the checker prints
# nothing: that is not <want>, so the control goes red instead of passing on a copy it never edited.
control() {
  local label="$1" checker="$2" want="$3" out
  sed "$4" "$COMMAND" > "$BOX/command-copy" 2>/dev/null
  out="$("$checker" "$BOX/command-copy")"
  [ "$out" = "$want" ] || got="${got:+$got; }$label: printed '${out//$'\n'/, }' (want '${want//$'\n'/, }')"
}

# --- R30: every verb is named -------------------------------------------------------------------
# The floor of seven is the probe of the parse: a main() whose case changes shape (an arm split over
# two lines) hides that verb from command_verbs, and a verb the parse misses is one nobody checks —
# measured, level split that way left the controls green and only this floor red.
got=""
verbs="$(command_verbs)"
[ "$(grep -c . <<< "$verbs")" -ge 8 ] || got="the program dispatches '${verbs//$'\n'/ }', not the eight verbs"
m="$(verbs_missing "$COMMAND")"
[ -z "$m" ] || got="${got:+$got; }not named: ${m//$'\n'/ }"
control 'no budget call' verbs_missing budget 's/sdd-worker budget/sdd-worker budgets/g'
control 'no pr-ready call' verbs_missing pr-ready 's/sdd-worker pr-ready/sdd-worker pr_ready/g'
control 'no codex-plan call' verbs_missing codex-plan 's/sdd-worker codex-plan/sdd-worker codex_plan/g'
control 'no codex-run call' verbs_missing codex-run 's/sdd-worker codex-run/sdd-worker codex_run/g'
# The primitive under every control, against an answer known wrong: told to want level from a copy
# whose checker prints budget, control() has to append, or each control above passes on anything.
saved="$got"
control 'the primitive' verbs_missing level 's/sdd-worker budget/sdd-worker budgets/g'
[ "$got" != "$saved" ] || saved="${saved:+$saved; }control() let a copy printing budget pass as level"
got="$saved"
if [ -z "$got" ]; then
  pass 'command: it names every verb of bin/sdd-worker'
else
  fail 'command: it names every verb of bin/sdd-worker' \
    'a call of each verb of main(), and each copy with one call taken out naming that verb' "$got"
fi

# --- R31: each act starts with its allows call --------------------------------------------------
# The seven are ACT_TABLE's, whose size R11 already witnesses by counting its 35 cells.
got=""
m="$(acts_unpreceded "$COMMAND")"
[ -z "$m" ] || got="not preceded: ${m//$'\n'/ }"
control 'review call deleted' acts_unpreceded review '/^`sdd-worker allows <campaign-dir> review --mission <mission-dir>`$/d'
control 'run call names plan' acts_unpreceded run 's/^`sdd-worker allows <campaign-dir> run --mission/`sdd-worker allows <campaign-dir> plan --mission/'
control 'plan call after prose' acts_unpreceded plan 's/^\(`sdd-worker allows <campaign-dir> plan --lot <L>`\)$/Plan first.\n\n\1/'
control 'approve call partial' acts_unpreceded approve 's/^`sdd-worker allows <campaign-dir> approve --mission <mission-dir>`$/`sdd-worker allows <campaign-dir> approve`/'
control 'merge call by lot' acts_unpreceded merge 's/^`sdd-worker allows <campaign-dir> merge --mission <mission-dir>`$/`sdd-worker allows <campaign-dir> merge --lot <L>`/'
control 'plan call by mission' acts_unpreceded plan 's/^`sdd-worker allows <campaign-dir> plan --lot <L>`$/`sdd-worker allows <campaign-dir> plan --mission <mission-dir>`/'
control 'merge heading twice' acts_unpreceded merge '$a\
\
### `merge`\
\
Merge by hand.'
if [ -z "$got" ]; then
  pass 'command: each of the seven acts is preceded by its allows call'
else
  fail 'command: each of the seven acts is preceded by its allows call' \
    'one heading per act whose first line is its allows call, and each sabotaged copy naming its act' "$got"
fi

# --- R32: status, the stops, the never list, the context rules ---------------------------------
got=""
m="$(prose_missing "$COMMAND")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
control 'status runs gates' prose_missing 'status: sdd status <mission> --no-gates' '/^## Status reports$/,/^## /s/ --no-gates//g'
control 'status has no table' prose_missing 'status: | Stage | Status |' '/^| Stage | Status |$/d'
control 'no monitoring evidence' prose_missing 'status: Monitoring' '/^## Status reports$/,/^## /s/Monitoring/Other/'
control 'stop 1 deleted' prose_missing $'stops: not five numbered lines\nstops: 60 minutes' '/60 minutes/d'
control 'a sixth stop' prose_missing 'stops: not five numbered lines' '/^5\. /a\
6. **Another.** One more stop.'
control 'stop 4 not numbered' prose_missing $'stops: not five numbered lines\nstops: BUDGET_MISSION_USD' 's/^4\. \(.*BUDGET_MISSION_USD\)/\1/'
control 'no pager' prose_missing $'stops: ON_ESCALATION_CMD\nstops: journal.md' '/ON_ESCALATION_CMD/d; />> .*journal\.md/d'
control 'never: main checkout' prose_missing "never: kit's main checkout" "/^- Move the kit's main checkout/d"
control 'never: not a bullet' prose_missing 'never: visual acceptance' 's/^- \(Give the visual acceptance\)/\1/'
control 'context: handoff' prose_missing 'context: a handoff to a file' '/^- .*a handoff to a file/d'
control 'context: not a bullet' prose_missing 'context: One line per event' 's/^- \(One line per event\)/\1/'
control 'context: no next' prose_missing 'context: resumes from level and next' 's/^\(- A new session resumes from `sdd-worker level`\) and `sdd-worker next`/\1/'
control 'context: no level' prose_missing 'context: resumes from level and next' 's/^\(- A new session resumes from\) `sdd-worker level` and/\1/'
control 'ceiling on any line' prose_missing 'stops: campaign-ceiling on a measured spend' '/^5\. / s/campaign \(known \)\?US\$/unmeasured amount/g'
control 'measured line in stop 4' prose_missing 'stops: campaign-ceiling on a measured spend' '/^5\. / s/campaign \(known \)\?US\$/unmeasured amount/g
/^4\. / s/$/ Not the `campaign US$` or `campaign known US$` line./'
control 'only the Codex prefix moved to stop 4' prose_missing 'stops: campaign-ceiling on a measured spend' '/^5\. / s/campaign known US\$/unmeasured amount/
 /^4\. / s/$/ A `campaign-ceiling` mentions `campaign known US$` here./'
control 'no-spend paged as the ceiling' prose_missing 'stops: `no-spend`' 's/with `no-spend`/with `campaign-ceiling`/'
control 'next-stop only outside the section' prose_missing 'stops: SDD_REASON=next-stop' 's/SDD_REASON=next-stop/SDD_REASON=stop/
$a\
SDD_REASON=next-stop'
control 'why pasted' prose_missing 'stops: SDD_GATE_WHY by variable' "s/SDD_GATE_WHY=\"\\\$why\"/SDD_GATE_WHY='<line>'/"
control 'why pasted beside the variable' prose_missing 'stops: SDD_GATE_WHY by variable' "/SDD_GATE_WHY=\"\\\$why\"/ s/\$/ SDD_GATE_WHY='<line>'/"
control 'why pasted between double quotes' prose_missing 'stops: SDD_GATE_WHY by variable' 's/SDD_GATE_WHY="\$why"/SDD_GATE_WHY="<line>"/'
if [ -z "$got" ]; then
  pass 'command: read-only status, the five stops, the never list and the context rules are written'
else
  fail 'command: read-only status, the five stops, the never list and the context rules are written' \
    'every phrase on a line of its section, and each sabotaged copy naming what it lost' "$got"
fi

# --- R60: the moves next never derives, and the launch that outlives its parent -----------------
# next reads every open pull request as `review` (achados #16 and #17 of the r5), so the command
# writes the moves itself: each is one row of the table under `## The transitions`, found by its
# first two cells exactly as TRANSITION_ROWS writes them, once; step 2 of the loop takes its act
# from that table, and step 6 goes back to budget after every wait (#14). Every `setsid` written in
# a code block is `setsid -w`, the launch of the run act among them (#15): without it, under job
# control, the PID the session waits on exits before the run. Prose that says `setsid` is no launch.
TRANSITION_ROWS=(
  'run|| `run`, rc 0 | `pr` |'
  'pr|| `pr` | `review` |'
  'merge|| `review`, every criterion A, the Codex receipt and green `review-ci` on the head | `merge`: `allows … merge`, then `pr-ready` |'
  "wait|| every wait: the owner's yes, a bot, a deadline, a run | step 1, \`budget\` |"
)

# code_of <text> — the lines of <text> inside its ``` fences.
code_of() { awk '/^```/ { c = !c; next } c' <<< "$1"; }

# transitions_missing <file> — what the command does not write of the moves and of the launch, one
# item per line: a row by its name, `loop: step 2`, `loop: step 6`, `setsid: launch` (the run
# act's code has no `setsid -w `) and `setsid: bare` (a code line has a `setsid` with no `-w`).
transitions_missing() {
  local s row loop
  s="$(section "$1" 'The transitions' 2>/dev/null)"
  for row in "${TRANSITION_ROWS[@]}"; do
    [ "$(awk -v p="${row#*|}" 'index($0, p) == 1' <<< "$s" | grep -c .)" = 1 ] || printf '%s\n' "${row%%|*}"
  done
  loop="$(section "$1" 'The loop' 2>/dev/null)"
  grep -qF '**The transitions**' <<< "$(grep '^2\. ' <<< "$loop")" || printf 'loop: step 2\n'
  grep -qF 'after every wait' <<< "$(grep '^6\. ' <<< "$loop")" || printf 'loop: step 6\n'
  s="$(awk -v h='### `run`' '$0 == h { on = 1; next } on && /^#/ { exit } on' "$1" 2>/dev/null)"
  grep -qF 'setsid -w ' <<< "$(code_of "$s")" || printf 'setsid: launch\n'
  [ "$(grep -oE 'setsid( -w)?' <<< "$(code_of "$(cat "$1" 2>/dev/null)")" | grep -cvx 'setsid -w')" = 0 ] \
    || printf 'setsid: bare\n'
}

got=""
m="$(transitions_missing "$COMMAND")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
control 'no run row' transitions_missing run '/^| `run`, rc 0 | `pr` |/d'
control 'pr row names merge' transitions_missing pr 's/^| `pr` | `review` |/| `pr` | `merge` |/'
control 'merge row twice' transitions_missing merge '/^| `review`, every criterion A/ p'
control 'wait row after the section' transitions_missing wait '/^| every wait: /d
$a\
| every wait: the owner'"'"'s yes, a bot, a deadline, a run | step 1, `budget` | moved |'
control 'step 2 reads next alone' transitions_missing 'loop: step 2' 's/has a move in \*\*The transitions\*\* (below)/has a move below/'
control 'step 6 forgets the waits' transitions_missing 'loop: step 6' 's/^6\. Back to 1, and after every wait too:/6. Back to 1:/'
control 'launch without -w' transitions_missing $'setsid: launch\nsetsid: bare' 's/setsid -w nohup/setsid nohup/'
control 'a bare setsid in another block' transitions_missing 'setsid: bare' 's/^if \[ "\$act" != run \]/&\nsetsid true/'
control 'setsid -w only in another block' transitions_missing $'setsid: launch\nsetsid: bare' 's/setsid -w nohup/setsid nohup/
s/^if \[ "\$act" != run \]/&\nsetsid -w true/'
control 'setsid -w only in prose' transitions_missing $'setsid: launch\nsetsid: bare' 's/setsid -w nohup/setsid nohup/
$a\
setsid -w nohup'
control "setsid -w only in the run act's prose" transitions_missing $'setsid: launch\nsetsid: bare' 's/setsid -w nohup/setsid nohup/
s/^The `-w` keeps that PID alive/With `setsid -w ` that PID stays alive/'
if [ -z "$got" ]; then
  pass 'command: it writes the moves next never derives — run to pr, pr to review, an A round and its receipt to merge, every wait back to budget — and launches under setsid -w'
else
  fail 'command: it writes the moves next never derives — run to pr, pr to review, an A round and its receipt to merge, every wait back to budget — and launches under setsid -w' \
    'each row once in its section, the loop reading it, every setsid in code with -w, and each sabotaged copy naming what it lost' "$got"
fi

# Each rule belongs to the step or act where the session makes the decision.
# Declared limit: this reads text, not Markdown. A rule left only inside a comment or an example still
# counts as written, and a reflowed sentence can turn a check red. Telling them apart took seven fixes and
# some 350 lines of parser in 20261227-l7e, for documents nobody had written; the pull request review reads it.
guidance_missing() {
  local loop review conflict transitions
  loop="$(section "$1" 'The loop' | awk '/^5[.] / { on = 1 } /^6[.] / { exit } on')"
  review="$(section "$1" 'The acts' | awk '/^### `review`$/ { on = 1; next } /^### / { on = 0 } on')"
  conflict="$(section "$1" 'The five stops' | awk '/^3[.] / { on = 1 } /^4[.] / { exit } on')"
  transitions="$(section "$1" 'The transitions' | awk '/^[|]/ { table = 1; next } table')"
  if ! { grep -qF 'checkout where the mission runs' <<< "$loop" &&
         grep -qF 'keep the lines outside both checkouts' <<< "$loop" &&
         grep -qF 'after the run ends, preserving their timestamps, order and outcomes' <<< "$loop"; }; then
    printf 'loop: journal outside both active checkouts\n'
  fi
  if ! { grep -qF 'demonstrable incorrect result' <<< "$review" &&
         grep -qF 'in the current round with a regression test' <<< "$review" &&
         grep -qF 'Do not open a round solely for that LOW.' <<< "$review" &&
         grep -qF 'Defer prose-only and record-only LOWs' <<< "$review" &&
         grep -qF 'real project' <<< "$review"; }; then
    printf 'review: behavioral LOW in the current round\n'
  fi
  if ! { grep -qF 'only the F6 row of `docs/superpowers/specs/2026-09-23-a-gaveta-do-kit.md`' <<< "$conflict" &&
         grep -qF 'Merge that row by union only when it preserves the facts and pending work from both sides.' <<< "$conflict" &&
         grep -qF 'in the merge commit and the journal' <<< "$conflict" &&
         grep -qF 'Ambiguity, information loss or a conflict outside these exceptions still stops the act' <<< "$conflict" &&
         grep -qF 'F6 exception under The five stops' <<< "$review"; }; then
    printf 'conflict: bounded F6 union\n'
  fi
  if ! { grep -qF '`pipeline complete` reports the current PR state' <<< "$transitions" &&
         grep -qF 'When the PR is open, require' <<< "$transitions" &&
         grep -qF '`ready <sha>` from `sdd-worker pr-ready <mission-dir> <pr>`' <<< "$transitions" &&
         grep -qF 'on the published head before reporting merge readiness. If it reports a grade below A, resume `review`.' <<< "$transitions" &&
         grep -qF 'For a merged PR, use `sdd close <mission>`' <<< "$transitions"; }; then
    printf 'transitions: published head and below-A review\n'
  fi
}

got=""
m="$(guidance_missing "$COMMAND")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
control 'mission checkout named elsewhere' guidance_missing 'loop: journal outside both active checkouts' \
  '/checkout where the mission runs/d; $a checkout where the mission runs'
control 'journal replay loses order' guidance_missing 'loop: journal outside both active checkouts' \
  's/timestamps, order and outcomes/timestamps and outcomes/'
control 'no regression test for LOW' guidance_missing 'review: behavioral LOW in the current round' \
  's/in the current round with a regression test/in the current round/'
control 'scope of the union widened' guidance_missing 'conflict: bounded F6 union' 's/only the F6 row/any row/'
control 'no journal for the union' guidance_missing 'conflict: bounded F6 union' \
  's/in the merge commit and the journal/in the merge commit/'
control 'no review after B' guidance_missing 'transitions: published head and below-A review' \
  's/If it reports a grade below A, resume `review`./If it reports a grade below A, wait./'
if [ -z "$got" ]; then
  pass 'worker guidance covers the round and checkout boundaries'
else
  fail 'worker guidance covers the round and checkout boundaries' \
    'guidance in its own steps and each incomplete copy rejected' "$got"
fi

guidance_rule() {
  local label="$1" diagnostic="$2" mutation="$3" got=""
  if grep -qxF "$diagnostic" <<< "$m"; then
    got="missing: $diagnostic"
  fi
  control "$label" guidance_missing "$diagnostic" "$mutation"
  if [ -z "$got" ]; then
    pass "$label"
  else
    fail "$label" 'rule present in the procedure and its removal or reversal detected' "$got"
  fi
}

guidance_rule 'a behavioral LOW alone does not start a review round' 'review: behavioral LOW in the current round' \
  's/Do not open a round solely for that LOW\./Open a round solely for that LOW./'
guidance_rule 'the F6 union requires preserving both sides' 'conflict: bounded F6 union' \
  's/Merge that row by union only when it preserves/Merge that row by union whether or not it preserves/'

# The review act reads the delta from the runner (ADR 0023): its subsection names `sdd review-base`,
# and no longer says the runner's rounds carry no reviewed_head:, which stopped being true.
rsec="$(awk '/^### `review`/{s=1; next} s && /^##+ /{s=0} s' "$COMMAND")"
if grep -qF 'sdd review-base' <<< "$rsec" && ! grep -qF 'carry no `reviewed_head:`' <<< "$rsec"; then
  pass 'command: the review act passes the line of sdd review-base to its subagent'
else
  fail 'command: the review act passes the line of sdd review-base to its subagent' \
    'the ### `review` subsection names sdd review-base and drops "carry no `reviewed_head:`"' "$rsec"
fi

# Read each transition on one Markdown line, in order inside the review act.
review_order="$(awk '
  /^After pushing the round,.*@codex review.*wait for its receipt/ { first=NR; a++ }
  /^If a disposition commit changes only the mission folder,.*push.*@codex review.*before.*review-ci/ { second=NR; b++ }
  /^If any commit after .*reviewed_head.*touches a path outside the mission folder,.*restart the review round/ { third=NR; c++ }
  /^Once the Codex receipt.*completed.*no unresolved findings.*run .*review-ci.*once.*on the head.*merged/ { fourth=NR; d++ }
  END { print a == 1 && b == 1 && c == 1 && d == 1 && first < second && second < third && third < fourth ? "ordered" : "missing or out of order" }
' <<< "$rsec")"
if [ "$review_order" = ordered ]; then
  pass 'command: the review act waits for the bots before review-ci'
else
  fail 'command: the review act waits for the bots before review-ci' \
    'initial bot wait, mission-only disposition, outside-path restart, then review-ci on the merge head' "$review_order"
fi

# Select the block defining review_scope, not the earlier lookahead command.
review_procedure="$BOX/review-procedure"
awk '
  !code && /^\x60\x60\x60bash$/ { code=1; block=""; found=0; next }
  code && /^\x60\x60\x60$/ {
    if (found) { printf "%s", block; exit }
    code=0; next
  }
  code {
    block=block $0 "\n"
    if ($0 ~ /^[[:space:]]*review_scope\(\)/) found=1
  }
' <<< "$rsec" > "$review_procedure"
scope_is() (
  local world="$1" want_rc="$2" want="$3" trace="$4"
  local log="$BOX/review-scope.$1" state=OPEN pr_mergeable=MERGEABLE remote="$B" local_head="$B" rc=0 out
  case "$world" in
    stale) local_head="$A" ;;
    unknown) pr_mergeable=UNKNOWN ;;
    closed) state=CLOSED ;;
    integrate|conflict|dirty_conflict|fetch_failed|moved_during_fetch) pr_mergeable=CONFLICTING ;;
    updated) remote="$A"; local_head="$A" ;;
  esac
  gh() {
    printf 'gh\n' >> "$log"
    [[ "$*" == "pr view $PRN --json state,headRefOid,mergeable,baseRefName" ]] || return 9
    [ "$world" != offline ] || return 1
    if [ "$world" = malformed ]; then
      printf '%s\n' '{"state":"OPEN"'
      return 0
    fi
    printf '{"state":"%s","headRefOid":"%s","mergeable":"%s","baseRefName":"release/main"}\n' \
      "$state" "$remote" "$pr_mergeable"
  }
  git() {
    case "$*" in
      'rev-parse HEAD') printf 'head\n' >> "$log"; cat "$log.head" ;;
      'status --porcelain --untracked-files=all')
        printf 'status\n' >> "$log"
        case "$world" in dirty_mergeable|dirty_conflict) printf ' M a\n' ;; esac ;;
      'check-ref-format refs/heads/release/main') : ;;
      'fetch --no-tags origin refs/heads/release/main')
        printf 'fetch\n' >> "$log"
        [ "$world" != fetch_failed ] || return 1
        if [ "$world" = moved_during_fetch ]; then printf '%s\n' "$A" > "$log.head"; fi ;;
      'merge --no-edit FETCH_HEAD')
        printf 'merge\n' >> "$log"
        [ "$world" != conflict ] || return 1
        printf '%s\n' "$A" > "$log.head" ;;
      *) printf 'unexpected git %s\n' "$*" >> "$log"; return 9 ;;
    esac
  }
  sdd() {
    printf 'scope\n' >> "$log"
    [ "$*" = 'review-base fixture' ] || return 9
    case "$world" in
      updated) printf 'base=%s — previous round — integration merges: %s\n' "$B" "$A" ;;
      wrong_delta) printf 'full — unexpected full round\n' ;;
      *) printf 'base=%s — previous round\n' "$A" ;;
    esac
  }
  : > "$log"
  printf '%s\n' "$local_head" > "$log.head"
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$review_procedure" || exit
  if ! declare -F review_scope >/dev/null; then
    printf 'review_scope was not loaded\n' >&2
    exit 1
  fi
  out="$(review_scope "$PRN" fixture 2>"$log.err")" || rc=$?
  if [[ "$rc" != "$want_rc" || "$out" != "$want" || "$(cat "$log")" != "$trace" ]]; then
    printf '%s: rc=%s, output=%q, calls=%q\n' "$world" "$rc" "$out" "$(cat "$log")"
    exit 1
  fi
  printf 'checked\n'
)
scope_case() {
  local witness
  if witness="$(scope_is "$@" 2>&1)" && [ "$witness" = checked ]; then return 0; fi
  printf '%s: review scenario did not pass%s\n' "$1" "${witness:+: $witness}"
}
delta_case=(0 "$B"$'\n'"base=$A — previous round" $'gh\nhead\nstatus\nscope')
if [ -s "$review_procedure" ]; then
  got="$(
    scope_case delta "${delta_case[@]}"
    scope_case integrate 1 "integrated $A" $'gh\nhead\nstatus\nfetch\nhead\nmerge\nhead'
    scope_case updated 0 "$A"$'\n'"base=$B — previous round — integration merges: $A"$'\n'"review-junction $A <result>" $'gh\nhead\nstatus\nscope'
    scope_case conflict 1 '' $'gh\nhead\nstatus\nfetch\nhead\nmerge'
    scope_case dirty_conflict 1 '' $'gh\nhead\nstatus'
    scope_case dirty_mergeable 1 '' $'gh\nhead\nstatus'
    scope_case fetch_failed 1 '' $'gh\nhead\nstatus\nfetch'
    scope_case moved_during_fetch 3 '' $'gh\nhead\nstatus\nfetch\nhead'
    scope_case malformed 3 '' gh
    scope_case stale 3 '' $'gh\nhead'
    scope_case unknown 3 '' gh
    scope_case closed 3 '' gh
    scope_case offline 3 '' gh
  )"
  printf 'exit 0\n' > "$BOX/review-aborted-load"
  if [ -z "$(review_procedure="$BOX/review-aborted-load" scope_case delta "${delta_case[@]}")" ]; then
    got+=" the probe accepted an aborted load"
  fi
  if [ -z "$(scope_case wrong_delta "${delta_case[@]}")" ]; then
    got+=" the probe accepted a full round instead of the eligible delta"
  fi
else
  got='no guarded review block'
  if grep -qF 'bring the base in' <<< "$rsec"; then
    got='the review act merges the base before measuring the delta'
  fi
fi
if [ -z "$got" ]; then
  pass 'review preserves the eligible delta'
else
  fail 'review preserves the eligible delta' 'delta without integration, integrate only on conflict, reread the new head' "$got"
fi

review_integration_briefing() (
  set -e
  local repo="$BOX/review-integration" mission=20260101-fixture-review
  local mission_dir="$H/$mission" reviewed upstream junction later_junction published scope boot diff
  local RR_REAL="$repo" got="" current head first second
  local briefing_errors
  mkdir -p "$repo/$mission_dir" "$repo/.sdd"
  cd "$repo"
  git init -qb main
  git config user.email fixture@example.com
  git config user.name Fixture
  printf 'PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nTEST_CMD=true\nJIRA_ENABLED=false\n' > .sdd/config.sh
  lot_mission "$repo" "$mission" fixture L1 mission humano-2099-01-01
  sed -i '/^## Decis.* do grill/,/^## / { /^## Decis.* do grill/d; /^## /!d; }' "$mission_dir/00-missao.md"
  git add . && git commit -qm fork
  reviewed="$(git rev-parse HEAD)"

  gh() {
    [ "$*" = "pr view $PRN --json state,headRefOid,mergeable,baseRefName" ] || return 9
    printf '{"state":"OPEN","headRefOid":"%s","mergeable":"MERGEABLE","baseRefName":"main"}\n' "$published"
  }
  sdd() { "$ROOT/bin/sdd" "$@"; }
  # shellcheck disable=SC1090 # Exercise the same review procedure with the real scope reader.
  . "$review_procedure"
  published="$reviewed"
  scope="$(review_scope "$PRN" "$mission")"
  [ "$scope" = "$published"$'\n''full — no earlier round' ] || got="initial briefing: $scope"

  git commit -qm 'official change' --allow-empty
  upstream="$(git rev-parse HEAD)"
  git update-ref refs/remotes/origin/main "$upstream"
  git switch -qc mission "$reviewed"
  round "$mission_dir/40-review-r9.md" -
  round "$mission_dir/40-review-r10.md" "$reviewed"
  git add . && git commit -qm 'review r10'
  git merge --no-ff -qm 'integrate official base' "$upstream"
  junction="$(git rev-parse HEAD)"
  git switch -q main
  git commit -qm 'later official change' --allow-empty
  upstream="$(git rev-parse HEAD)"
  git update-ref refs/remotes/origin/main "$upstream"
  git switch -q mission
  git merge --no-ff -qm 'integrate official base again' "$upstream"
  later_junction="$(git rev-parse HEAD)"
  published="$later_junction"

  first="review-junction $junction"
  second="review-junction $later_junction"
  scope="$(review_scope "$PRN" "$mission")"
  diff="$(git show --remerge-diff --format= "$junction" "$later_junction")"
  if [ -z "$diff" ] &&
     [[ "$scope" == "$published"$'\n'"base=$reviewed — 40-review-r10.md "*"integration merges: $junction $later_junction"* ]] &&
     grep -qF 'git show --remerge-diff <merge>' <<< "$rsec" &&
     grep -qF 'including an empty diff' <<< "$rsec" &&
     grep -qF 'record the scope, the junction SHAs and their results in the round' <<< "$rsec"; then
    printf 'briefing checked\n'
  else
    got="$got; original briefing contract: $scope"
  fi
  if [ -n "$diff" ] ||
     [[ "$scope" != "$published"$'\n'"base=$reviewed — 40-review-r10.md "*"integration merges: $junction $later_junction"$'\n'"$first <result>"$'\n'"$second <result>" ]]; then
    got="$got; delta briefing: $scope"
  fi
  boot="$(sdd boot "$mission" REVIEW)"
  if ! grep -qxF "$first <result>" <<< "$boot" || ! grep -qxF "$second <result>" <<< "$boot" ||
     ! grep -qxF "git show --remerge-diff $junction" <<< "$boot" ||
     ! grep -qxF "git show --remerge-diff $later_junction" <<< "$boot"; then
    got="$got; runner briefing omitted a junction or its record"
  fi

  current="$mission_dir/40-review-r11.md"
  publish_round() {
    local world="$1" missing="$2"
    shift 2
    round "$current" "$published"
    printf '\n%s\n' "$@" >> "$current"
    git add . && git commit -qm "$world"
    head="$(git rev-parse HEAD)"
    serve "$world" "$head"
    if [ -n "$missing" ]; then
      ready_is "$world" 1 "not-ready review: missing result for integration junction $missing" "$world" "$mission_dir"
    else
      ready_is "$world" 0 "ready $head" "$world" "$mission_dir"
    fi
  }

  briefing_errors="$got"
  got=""
  publish_round junctions-commented "$later_junction" "$first inspected" '  <!-- example' "$second empty diff" '-->'
  publish_round junctions-commented-inline "$later_junction" "$first inspected" "$second <!-- empty diff -->"
  publish_round junctions-commented-inline-multiline "$later_junction" "$first inspected" "$second <!-- empty diff" '-->'
  publish_round junctions-commented-suffix "$later_junction" "$first inspected" "<!-- example -->$second empty diff"
  publish_round junctions-unclosed-comment "$later_junction" "$first inspected" '<!-- example --> <!-- draft' "$second empty diff"
  publish_round junctions-active-after-comment '' "$first inspected" '~~~text' '<!--' '~~~' \
    '<!-- example' '~~~' '-->' "$second <!-- note --> empty diff"
  printf '%s\n' "${got:-checked}"

  got=""
  publish_round junctions-portuguese-placeholder "$later_junction" "$first inspected" "$second <resultado>"
  publish_round junctions-commented-placeholder "$later_junction" "$first inspected" "$second <result> <!-- replace this -->"
  printf '%s\n' "${got:-checked}"

  got=""
  publish_round junctions-inline-code '' 'The review checked the literal `<!--` delimiter.' \
    "$first inspected" "$second empty diff"
  publish_round junctions-inline-code-wide '' '``` ` <!-- ```' "$first inspected" "$second empty diff"
  publish_round junctions-inline-comment "$later_junction" "$first inspected" \
    'The review quoted `<!--` here. <!-- draft'$'\n'"$second empty diff"$'\n''-->'
  printf '%s\n' "${got:-checked}"

  got=""
  publish_round junctions-multiline-code '' 'The review checked the literal `<!--'$'\n''in HTML` delimiter.' \
    "$first inspected" "$second empty diff"
  publish_round junctions-multiline-example "$later_junction" "$first inspected" \
    'Example: `'$'\n'"$second empty diff"$'\n''` (still pending).'
  printf '%s\n' "${got:-checked}"

  got=""
  publish_round junctions-after-list-fence '' "$first inspected" $'1. ```bash\n   git show --remerge-diff HEAD\n   ```' \
    "$second empty diff"
  publish_round junctions-example-after-list-fence "$later_junction" "$first inspected" \
    $'1. ```bash\n   git show --remerge-diff HEAD\n   ```' 'Example:' '```' "$second empty diff" '```'
  printf '%s\n' "${got:-checked}"

  got="$briefing_errors"
  publish_round junctions-complete '' "$first inspected" "$second empty diff"
  publish_round junctions-first-missing "$junction" "$second empty diff"
  publish_round junctions-head-only "$later_junction" "$first inspected"
  publish_round junctions-blank "$later_junction" "$first inspected" "$second   "
  publish_round junctions-placeholder "$later_junction" "$first inspected" "$second <result>"
  publish_round junctions-duplicate "$later_junction" "$first inspected" "$first again"
  publish_round junctions-abbreviated "$later_junction" "$first inspected" "review-junction ${later_junction:0:12} inspected"
  publish_round junctions-fenced "$later_junction" "$first inspected" '~~~text' "$second empty diff" '~~~'
  printf '\n%s empty diff\n' "$second" >> "$mission_dir/40-review-r10.md"
  publish_round junctions-older-report "$later_junction" "$first inspected"
  publish_round junctions-restored '' "$first inspected" "$second empty diff"

  git update-ref -d refs/remotes/origin/main "$upstream"
  ready_is 'unavailable official history' 1 'not-ready review: cannot verify the integration junctions' junctions-restored "$mission_dir"
  git update-ref refs/remotes/origin/main "$upstream"

  published="$head"
  scope="$(review_scope "$PRN" "$mission")"
  if [[ "$scope" != "$published"$'\n'"base=$later_junction — 40-review-r11.md "* || "$scope" == *$'\n'review-junction* ]]; then
    got="$got; no-junction briefing: $scope"
  fi
  current="$mission_dir/40-review-r12.md"
  publish_round junctions-linear ''

  git switch -qc foreign "$reviewed"
  git commit --allow-empty -qm 'foreign change'
  git switch -q mission
  git merge --no-ff -qm 'integrate foreign branch' foreign
  published="$(git rev-parse HEAD)"
  scope="$(review_scope "$PRN" "$mission")"
  if [[ "$scope" != "$published"$'\nfull — merge '*" is outside origin/main after 40-review-r12.md" ]]; then
    got="$got; full briefing after foreign merge: $scope"
  fi
  current="$mission_dir/40-review-r13.md"
  publish_round junctions-full ''

  if [ -z "$got" ]; then
    printf 'checked\n'
  else
    printf '%s\n' "$got"
  fi
)
got="$(review_integration_briefing)"; briefing_rc=$?
if [[ "$got" == 'briefing checked'$'\n'* ]]; then
  pass 'review briefing names the integration commits'
  got="${got#*$'\n'}"
else
  fail 'review briefing names the integration commits' 'published head, delta, junctions and round instructions' "$got"
fi
commented_result="${got%%$'\n'*}"
got="${got#*$'\n'}"
placeholder_result="${got%%$'\n'*}"
got="${got#*$'\n'}"
inline_result="${got%%$'\n'*}"
got="${got#*$'\n'}"
multiline_result="${got%%$'\n'*}"
got="${got#*$'\n'}"
list_result="${got%%$'\n'*}"
got="${got#*$'\n'}"
if [ "$briefing_rc" = 0 ] && [ "$commented_result" = checked ]; then
  pass 'junction readiness ignores commented evidence'
else
  fail 'junction readiness ignores commented evidence' 'only active results satisfy the junction' "$commented_result"
fi
if [ "$briefing_rc" = 0 ] && [ "$placeholder_result" = checked ]; then
  pass 'junction readiness rejects unfilled results'
else
  fail 'junction readiness rejects unfilled results' 'both template placeholders leave the junction pending' "$placeholder_result"
fi
if [ "$briefing_rc" = 0 ] && [ "$inline_result" = checked ]; then
  pass 'junction readiness preserves inline code'
else
  fail 'junction readiness preserves inline code' 'literal delimiters preserve active results and real comments hide them' "$inline_result"
fi
if [ "$briefing_rc" = 0 ] && [ "$multiline_result" = checked ]; then
  pass 'junction readiness distinguishes multiline code'
else
  fail 'junction readiness distinguishes multiline code' 'a record counts only in its own paragraph, outside fences' "$multiline_result"
fi
if [ "$briefing_rc" = 0 ] && [ "$list_result" = checked ]; then
  pass 'junction readiness respects fences in lists'
else
  fail 'junction readiness respects fences in lists' 'the indented end of a list fence never opens another one' "$list_result"
fi
if [ "$briefing_rc" = 0 ] && [ "$got" = checked ]; then
  pass 'delta readiness requires every reviewed junction'
else
  fail 'delta readiness requires every reviewed junction' \
    'both briefings deliver the two SHAs; readiness requires each result at the published round' "$got"
fi

# R16: exercise the exact approval, review and merge blocks with local Git and a recording gh.
r16_approval() (
  local world="$1" approval
  local worktree="$BOX/approval-$1" mission=fixture-approval lot=L2 base=main campaign_dir="$BOX/campaign"
  local ref="refs/remotes/origin/$base" kit="$worktree/kit" mission_dir="$worktree/$H/$mission" predecessor_merge="$A" rc=0
  mkdir -p "$mission_dir" "$worktree/.sdd" "$kit/tests"
  touch "$mission_dir/00-missao.md" "$mission_dir/checkpoint.md" "$worktree/.sdd/config.sh"
  printf '%s\n' "$A" > "$worktree/base"
  printf '%s\n' "$B" > "$worktree/head"
  cat > "$kit/tests/check-checkpoint.sh" <<'CHECK'
#!/usr/bin/env bash
printf '%s\n' '  ok    checkpoint.md: 1 pending Check(s), every one red at HEAD'
CHECK
  chmod +x "$kit/tests/check-checkpoint.sh"
  git() {
    case "$*" in
      'check-ref-format '*|'fetch --quiet --no-tags origin '*) return 0 ;;
      "rev-parse $ref") cat "$worktree/base" ;;
      'rev-parse HEAD') cat "$worktree/head" ;;
      'merge-base --is-ancestor '*)
        local older="$3" newer="$4"
        printf '%s %s\n' "$older" "$newer" >> "$worktree/ancestry"
        [ "$older" != "$ref" ] || older="$(cat "$worktree/base")"
        [ "$newer" != "$ref" ] || newer="$(cat "$worktree/base")"
        [ "$newer" != HEAD ] || newer="$(cat "$worktree/head")"
        [[ "$older" == "$A" && ( "$newer" == "$A" || "$newer" == "$B" ) ]] || return 1
        if [ "$newer" = "$B" ]; then
          case "$world" in
            base-moved) printf '%s\n' "$Z0" > "$worktree/base" ;;
            head-moved) printf '%s\n' "$Z0" > "$worktree/head" ;;
          esac
        fi ;;
      *) return 9 ;;
    esac
  }
  sdd-worker() {
    case "$1" in
      next) printf 'approve %s %s — fixture\n' "$lot" "$mission" ;;
      budget|allows) return 0 ;;
      *) return 9 ;;
    esac
  }
  sdd() {
    local answer
    [ "$*" = "approve $mission" ] || return 9
    IFS= read -r answer && [ "$answer" = y ] || return 9
    printf '%s\n' "$*" >> "$worktree/approved"
  }
  approval="$(awk '/^### `approve`$/ { on=1; next } on && /^### / { exit }
    on && /^\x60\x60\x60bash$/ { code=1; next } code && /^\x60\x60\x60$/ { exit } code' "$COMMAND")"
  [ -n "$approval" ] || exit 9
  eval "$approval" > "$worktree/checks" || rc=$?
  if [ "$world" = stable ]; then
    [ "$rc" = 0 ] && [ "$(cat "$worktree/approved")" = "approve $mission" ] &&
      [ "$(cat "$worktree/ancestry")" = "$(printf '%s %s\n' "$predecessor_merge" "$A" "$A" "$B")" ]
  else
    [ "$rc" = 1 ] && [ -s "$worktree/checks" ] && [ ! -e "$worktree/approved" ]
  fi || { printf 'approval %s: rc %s\n' "$world" "$rc"; exit 1; }
)

r16_merge() (
  local world="$1" REPO="$BOX/r16-$1" id=r16 campaign_dir mission_dir fixture_sha rc=0 out
  local slug=20990301-merge live_lot=L1
  [ "$world" != literal ] || id='r16 literal $1'
  [ "$world" != assisted ] || live_lot=L2
  mkdir -p "$REPO/.sdd"
  command git init -qb main "$REPO" || exit 9
  printf 'ON_ESCALATION_CMD=:\n' > "$REPO/.sdd/config.sh"
  campaign_dir="$(campaign "$id" merge "$FAR" 40 100)"
  set_lots "$campaign_dir/campaign.md" L1:- L2:plan
  sign "$campaign_dir"
  [ "$W_RC" = 0 ] || { printf 'unsigned fixture: %s\n' "$W_ERR"; exit 9; }
  lot_mission "$REPO" "$slug" "$id" "$live_lot" main humano-2099-01-01
  mission_dir="$REPO/$H/$slug"
  case "$world" in
    lot-drift) sed -i 's/^lot: L1$/lot: L2/' "$mission_dir/00-missao.md" ;;
    campaign-drift) sed -i 's/^campaign: .*/campaign: another-campaign/' "$mission_dir/00-missao.md" ;;
    wrong-campaign) sed -i 's/^campaign: .*/campaign: another-campaign/' "$mission_dir/00-missao.md" ;;
    empty-lot) sed -i '/^lot: /d' "$mission_dir/00-missao.md" ;;
    mission-drift) sed -i 's/^missao: .*/missao: 20990301-other/' "$mission_dir/00-missao.md" ;;
    missing-head) rm "$mission_dir/00-missao.md" ;;
  esac
  command git -C "$REPO" add . &&
    command git -C "$REPO" -c user.name=fixture -c user.email=fixture@example.com commit -qm fixture || exit 9
  fixture_sha="$(command git -C "$REPO" rev-parse HEAD)" || exit 9
  lot_mission "$REPO" "$slug" "$id" "$live_lot" main humano-2099-01-01
  case "$world" in
    wrong-campaign) sed -i 's/^campaign: .*/campaign: another-campaign/' "$mission_dir/00-missao.md" ;;
    empty-lot) sed -i '/^lot: /d' "$mission_dir/00-missao.md" ;;
    live-mission-drift) sed -i 's/^missao: .*/missao: 20990301-other/' "$mission_dir/00-missao.md" ;;
  esac
  sdd-worker() {
    case "$1" in
      budget) return 0 ;;
      pr-ready) printf 'ready %s\n' "$fixture_sha" ;;
      allows)
        printf '%s\n' "$*" >> "$REPO/grants"
        case "$world" in
          grant-error) printf 'L1\n'; return 3 ;;
          grant-empty) return 0 ;;
          *) "$WORKER" "$@" ;;
        esac ;;
      *) return 9 ;;
    esac
  }
  gh() {
    case "$*" in
      'repo view --json nameWithOwner -q .nameWithOwner') printf '%s\n' fixture/repo ;;
      "pr merge $PRN --merge --match-head-commit $fixture_sha --repo fixture/repo") touch "$REPO/merged" ;;
      *) return 9 ;;
    esac
  }
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$BOX/merge-procedure" || exit
  out="$(merge_checked "$campaign_dir" "$mission_dir" "$PRN" 2>"$REPO/why")" || rc=$?
  case "$world" in
    stable|literal)
      [ "$rc" = 0 ] && [ -e "$REPO/merged" ] && grep -qxF 'allowed merge at merge' "$REPO/why" &&
        [ "$(cat "$REPO/grants")" = "allows $campaign_dir merge --mission $mission_dir --head $fixture_sha" ] &&
        [ "$("$WORKER" allows "$campaign_dir" merge --mission "$mission_dir")" = 'allowed merge at merge' ] &&
        [ "$("$WORKER" allows "$campaign_dir" merge --mission "$mission_dir" --head "$fixture_sha" 2>/dev/null)" = L1 ] ;;
    grant-error)
      [ "$rc" = 3 ] && [ ! -e "$REPO/merged" ] ;;
    grant-empty)
      [ "$rc" = 2 ] && [ ! -e "$REPO/merged" ] ;;
    assisted)
      [ "$rc" = 1 ] && [[ "$out" == *" lot=L2 "* && "$out" == *"$fixture_sha"* ]] &&
        [ ! -e "$REPO/merged" ] && grep -qFx \
          "ask merge needs merge, effective plan — capped by the lot: the ceiling of L2 is plan" "$REPO/why" &&
        merge_checked "$campaign_dir" "$mission_dir" "$PRN" "$out" 2>>"$REPO/why" &&
        [ -e "$REPO/merged" ] ;;
    *)
      [ "$rc" = 2 ] && [ ! -e "$REPO/merged" ] && [ -z "$out" ] &&
        grep -q 'mission identity' "$REPO/why" ;;
  esac || { printf 'merge %s: rc %s, %s\n' "$world" "$rc" "$(cat "$REPO/why")"; exit 1; }
)

r16_scope() (
  local world="$1" rc=0 out
  CDPATH='' cd -- "$RR" || exit 9
  command git config status.showUntrackedFiles no
  trap 'command git config --unset status.showUntrackedFiles; rm -f src/untracked-r16' EXIT
  if [ "$world" = hidden ]; then printf 'not committed\n' > src/untracked-r16; fi
  gh() { printf '{"state":"OPEN","headRefOid":"%s","mergeable":"MERGEABLE","baseRefName":"main"}\n' "$B"; }
  sdd() { printf 'scope\n'; }
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$review_procedure" || exit
  out="$(review_scope "$PRN" fixture 2>"$BOX/r16-scope-error")" || rc=$?
  if [ "$world" = hidden ]; then
    [ "$rc" = 1 ] && [ -z "$out" ] && grep -q 'requires a clean checkout' "$BOX/r16-scope-error"
  else
    [ "$rc" = 0 ] && [[ "$out" == "$B"$'\nscope' ]]
  fi || { printf 'scope %s: rc %s, %q\n' "$world" "$rc" "$out"; exit 1; }
)

got="$(
  for world in stable base-moved head-moved; do r16_approval "$world" || printf 'approval %s failed\n' "$world"; done
  for world in stable literal assisted lot-drift campaign-drift wrong-campaign empty-lot mission-drift live-mission-drift missing-head grant-error grant-empty; do
    r16_merge "$world" || printf 'merge %s failed\n' "$world"
  done
  for world in stable hidden; do r16_scope "$world" || printf 'scope %s failed\n' "$world"; done
)"
if [ -z "$got" ]; then
  pass 'worker decisions bind grants and current git identities'
else
  fail 'worker decisions bind grants and current git identities' \
    'approval pins the tested base and head, review checks local files and merge grants match the selected SHA' "$got"
fi

# Exercise the signed queue in two checkouts and the follow-up lookup in the procedure itself.
got=""
queue="$(campaign queue-extra full "$FAR" 25 200)"
set_lots "$queue/campaign.md" 'L10:-' 'L12:-'
sed -i 's/^lots:.*/lots: L10 L12/' "$queue/delegation.md"
sign "$queue"
lot_mission "$REPO" 20990601-queue-active queue-extra L10 queue-active-b humano-2099-01-01
prs queue-active-b '[{"number":70,"state":"OPEN"}]'
draft_tree="$BOX/queue-draft"
draft="$draft_tree/docs/campaigns/queue-extra"
if git -C "$REPO" worktree add -q --detach "$draft_tree" HEAD; then
  mkdir -p "$draft" "$draft_tree/.sdd"
  cp "$queue"/{campaign,delegation}.md "$draft/"
  cp "$REPO/.sdd/config.sh" "$draft_tree/.sdd/config.sh"
  set_lots "$draft/campaign.md" 'L10:-' 'L11:plan' 'L12:-'
  sed -i 's/^lots:.*/lots: L10 L11 L12/' "$draft/delegation.md"
  allows_is 'unsigned proposal' 1 'ask run needs pr, effective assisted — edited after signing' \
    "$draft" run --mission "$REPO/$H/20990601-queue-active"
  allows_is 'live authority during draft' 0 'allowed run at full' \
    "$queue" run --mission "$REPO/$H/20990601-queue-active"
  next_is 'live queue during draft' 0 'review L10 20990601-queue-active — ' 'ahead plan L12' "$queue"
  sign "$draft"
  grep -qx 'ceiling L11: plan' <<< "$W_OUT" || got+="; the owner did not see the new lot ceiling"
  next_is 'live queue after signing the draft' 0 'review L10 20990601-queue-active — ' 'ahead plan L12' "$queue"
  cp "$draft"/{campaign,delegation}.md "$queue/"
  allows_is 'integrated proposal' 0 'allowed plan at plan' "$queue" plan --lot L11
  next_is 'integration keeps the active lot' 0 'review L10 20990601-queue-active — ' 'ahead plan L11' "$queue"
  prs queue-active-b '[{"number":70,"state":"MERGED"}]'
  next_is 'new lot takes its signed position' 0 'plan L11 - — ' '' "$queue"
  git -C "$REPO" worktree remove --force "$draft_tree" || got+="; cannot remove fixture checkout"
else
  got+="; cannot prepare a separate fixture checkout"
fi

plan_proc="$(section "$COMMAND" 'The acts' | sed -n '/^### `plan`$/,/^### `approve`$/p')"
post_proc="$(section "$COMMAND" 'The acts' | sed -n '/^### `postmerge`$/,$p')"
transitions="$(section "$COMMAND" 'The transitions')"
for term in 'separate checkout' 'position' 'ceiling' '`lots:`' 'owner signs' 'same commit' 'live queue'; do
  grep -qF "$term" <<< "$plan_proc" || got+="; queue procedure missing $term"
done
for term in 'merge_sha=<sha> followup=pending' 'chore/postmerge-<mission-pr>' 'pr=<number> url=<url> review=pending' 'review=done' 'pr-ready'; do
  grep -qF "$term" <<< "$post_proc" || got+="; postmerge journal/gate missing $term"
done
grep -qF 'before calling `next`' <<< "$transitions" || got+="; no journal precedence over next"

awk '/^postmerge_followup\(\) \{$/ { on=1 } on; on && /^\}$/ { exit }' <<< "$post_proc" > "$BOX/postmerge-procedure"
mkdir "$BOX/postmerge-bin"
cat > "$BOX/postmerge-bin/gh" <<'EOF_GH'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$FOLLOWUP_CALLS"
call="$*"
[ "${call/ --base main/}" = 'pr list --repo fixture/repo --head chore/postmerge-70 --state all --limit 2 --json number,url,state,headRefName,baseRefName,isCrossRepository' ] || exit 9
case "$FOLLOWUP_WORLD" in
  absent) echo '[]' ;;
  offline) echo '[]'; exit 17 ;;
  malformed) echo '[{}]' ;;
  created)
    if [[ "$call" == *' --base main '* ]]; then
      jq '[.[] | select(.baseRefName == "main")]' "$FOLLOWUP_REMOTE"
    else
      cat "$FOLLOWUP_REMOTE"
    fi ;;
esac
EOF_GH
chmod +x "$BOX/postmerge-bin/gh"

followup_is() (
  local world="$1" want_rc="$2" want="$3" rc=0 out
  export FOLLOWUP_WORLD="$world" FOLLOWUP_CALLS="$BOX/followup-calls" FOLLOWUP_REMOTE="$BOX/followup-remote"
  : > "$FOLLOWUP_CALLS"
  export PATH="$BOX/postmerge-bin:$PATH"
  # shellcheck disable=SC1090 # Run the exact shell block the worker follows.
  . "$BOX/postmerge-procedure"
  out="$(postmerge_followup fixture/repo main chore/postmerge-70 2>"$BOX/followup-err")" || rc=$?
  if [[ "$rc" != "$want_rc" || "$out" != "$want" || "$(wc -l < "$FOLLOWUP_CALLS")" != 1 ]]; then
    printf '%s: rc=%s, output=%q, calls=%q\n' "$world" "$rc" "$out" "$(cat "$FOLLOWUP_CALLS")"
  fi
)

if [ -s "$BOX/postmerge-procedure" ]; then
  url=https://github.com/fixture/repo/pull/71
  pr_json='[{"number":71,"url":"https://github.com/fixture/repo/pull/71","state":"OPEN","headRefName":"chore/postmerge-70","baseRefName":"main","isCrossRepository":false}]'
  followup_got="$(
    # The lost local session left only the mission merge. No remote PR yet, then creation
    # succeeded but the session died before journaling the new PR. Both resumes query GitHub.
    followup_is absent 0 create
    printf '%s\n' "$pr_json" > "$BOX/followup-remote"
    followup_is created 0 "review 71 $url"
    followup_is created 0 "review 71 $url"
    jq '.[0].state = "MERGED"' <<< "$pr_json" > "$BOX/followup-remote"
    followup_is created 0 "merged 71 $url"
    jq '.[0].state = "CLOSED"' <<< "$pr_json" > "$BOX/followup-remote"
    followup_is created 3 ''
    jq '.[0].baseRefName = "retargeted"' <<< "$pr_json" > "$BOX/followup-remote"
    followup_is created 3 ''
    jq '.[0].isCrossRepository = true' <<< "$pr_json" > "$BOX/followup-remote"
    followup_is created 3 ''
    jq '. + .' <<< "$pr_json" > "$BOX/followup-remote"
    followup_is created 3 ''
    followup_is offline 3 ''
    followup_is malformed 3 ''
  )"
  got+="$followup_got"
else
  got+="; no follow-up lookup in the procedure"
fi
if [ -z "$got" ]; then
  pass 'queue changes and followup reviews resume safely'
else
  fail 'queue changes and followup reviews resume safely' \
    'staged queue leaves the live grant intact; signed order applies on integration; follow-up resumes on the existing PR before next' "$got"
fi

# R17: the remote accepts a merge just before the local session loses its response.
r17_recovery() (
  local dir head merge_oid remote rc=0 out case_name mission_record mode="${1:-merged}"
  dir="$(mktemp -d "$BOX/r17.XXXXXX")" || exit 9
  head=abcdefabcdefabcdefabcdefabcdefabcdefabcd
  merge_oid=1234567890123456789012345678901234567890
  command git init -q "$dir/repo" || exit 9
  mkdir -p "$dir/repo/mission" "$dir/campaign with spaces" "$dir/read-only"
  local journal="$dir/campaign with spaces/journal.md"
  mkdir "$dir/read-only/journal.md"
  printf -v mission_record '%q' "$dir/repo/mission"
  awk '/^merge_recovery\(\) \{$/ { on=1 } on; on && /^\}$/ { exit }' "$COMMAND" > "$dir/recovery"
  # shellcheck disable=SC1090 # Run the exact blocks in the command.
  . "$BOX/merge-procedure"
  sdd-worker() {
    printf '%s\n' "$1" >> "$dir/gates"
    case "$1" in
      budget) return "${budget_rc:-0}" ;;
      pr-ready) printf '%s\n' "${readiness:-ready $head}"; return "${ready_rc:-0}" ;;
      allows) printf 'L17\n'; return "${grant_rc:-0}" ;;
      *) return 9 ;;
    esac
  }
  gh() {
    case "$*" in
      'repo view --json nameWithOwner -q .nameWithOwner') printf '%s\n' fixture/repo ;;
      "pr merge 70 --merge --match-head-commit $head --repo fixture/repo")
        printf 'called\n' >> "$dir/merges"
        local entry
        IFS= read -r entry < "$journal" || exit 19
        grep -Eq '^- [0-9-]{10} [0-9:]{5} · ' <<< "$entry" &&
          [[ "${entry:18}" == " · L17 · merge · intent=pending repo=fixture/repo pr=70 head=$head mission=$mission_record" ]] ||
          exit 19
        printf '%s\n' "$mode" > "$dir/remote"
        return 17 ;;
      'pr view 70 --repo fixture/repo --json number,state,headRefOid,baseRefName,mergeCommit,isCrossRepository')
        case "$case_name" in
          offline) printf '%s\n' "$remote"; return 17 ;;
          malformed) printf '{\n' ;;
          multiple) printf '%s\n%s\n' "$remote" "$remote" ;;
          *) printf '%s\n' "$remote" ;;
        esac ;;
      *) return 9 ;;
    esac
  }
  local grant_rc=1
  merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 > "$dir/request" || rc=$?
  [[ "$rc" == 1 && -s "$dir/request" && ! -e "$journal" && ! -e "$dir/merges" ]] ||
    { printf 'assisted request wrote intent or called merge\n'; exit 1; }
  grant_rc=0 rc=0
  merge_checked "$dir/read-only" "$dir/repo/mission" 70 2>"$dir/err" || rc=$?
  [[ "$rc" == 3 && ! -e "$dir/merges" ]] || { printf 'merge ran without a writable journal\n'; exit 1; }
  date() { return 19; }
  rc=0
  merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 || rc=$?
  unset -f date
  [[ "$rc" == 3 && ! -e "$journal" && ! -e "$dir/merges" ]] ||
    { printf 'merge ran without a journal timestamp\n'; exit 1; }
  rc=0
  merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 || rc=$?
  [[ "$rc" == 17 && "$(cat "$dir/remote")" == "$mode" ]] ||
    { printf 'remote merge did not see the prior intent (rc %s)\n' "$rc"; exit 1; }
  [[ -s "$dir/recovery" ]] || { printf 'no recovery query after a lost response\n'; exit 1; }
  # shellcheck disable=SC1090 # A new session needs only the recorded identity and GitHub.
  . "$dir/recovery"
  local confirmed expected want_rc cases new_head=9876543210987654321098765432109876543210
  confirmed="$(jq -cn --arg head "$head" --arg sha "$merge_oid" \
    '{number:70,state:"MERGED",headRefOid:$head,baseRefName:"main",mergeCommit:{oid:$sha},isCrossRepository:false}')"
  cases=(merged open closed head number fork base bad-commit missing-commit offline malformed multiple)
  if [[ "$mode" == stale ]]; then
    cases=(stale stale-with-merge stale-missing-merge bad-head missing-head closed number fork base offline malformed multiple)
    confirmed="$(jq --arg sha "$new_head" '.state = "OPEN" | .mergeCommit = null | .headRefOid = $sha' <<< "$confirmed")"
  fi
  for case_name in "${cases[@]}"; do
    remote="$confirmed" expected='' want_rc=3 rc=0
    case "$case_name" in
      stale) expected="stale $new_head"; want_rc=0 ;;
      stale-with-merge) remote="$(jq --arg sha "$merge_oid" '.mergeCommit = {oid:$sha}' <<< "$remote")" ;;
      stale-missing-merge) remote="$(jq 'del(.mergeCommit)' <<< "$remote")" ;;
      bad-head) remote="$(jq '.headRefOid += "\n"' <<< "$remote")" ;;
      missing-head) remote="$(jq 'del(.headRefOid)' <<< "$remote")" ;;
      merged) expected="postmerge $merge_oid main"; want_rc=0 ;;
      open) remote="$(jq '.state = "OPEN" | .mergeCommit = null' <<< "$remote")"; expected=retry; want_rc=0 ;;
      closed) remote="$(jq '.state = "CLOSED"' <<< "$remote")" ;;
      head) remote="$(jq --arg sha "$merge_oid" '.headRefOid = $sha' <<< "$remote")" ;;
      number) remote="$(jq '.number = 71' <<< "$remote")" ;;
      fork) remote="$(jq '.isCrossRepository = true' <<< "$remote")" ;;
      base) remote="$(jq '.baseRefName = "main other"' <<< "$remote")" ;;
      bad-commit) remote="$(jq '.mergeCommit.oid += "\n"' <<< "$remote")" ;;
      missing-commit) remote="$(jq '.mergeCommit = null' <<< "$remote")" ;;
    esac
    out="$(merge_recovery fixture/repo 70 "$head" 2>"$dir/err")" || rc=$?
    [[ "$rc" == "$want_rc" && "$out" == "$expected" ]] ||
      { printf '%s: rc %s, output %q\n' "$case_name" "$rc" "$out"; exit 1; }
    if [[ "$want_rc" != 0 ]] &&
       ! grep -qFx "postmerge: cannot confirm merge intent for fixture/repo#70 on $head" "$dir/err"; then
      printf '%s: no diagnostic for the refused intent\n' "$case_name"
      exit 1
    fi
  done
  rc=0
  merge_recovery fixture/repo 70 invalid || rc=$?
  [[ "$rc" == 2 ]] || { printf 'invalid recorded head was not rejected\n'; exit 1; }
  [[ "$(cat "$dir/merges")" == called && "$(wc -l < "$journal")" == 1 ]] ||
    { printf 'recovery repeated the merge or rewrote the intent\n'; exit 1; }
  if [[ "$mode" == stale ]]; then
    local old_request budget_rc=1 ready_rc=0 readiness=''
    old_request="$(cat "$dir/request")"
    [[ "$old_request" == *"--match-head-commit $head --repo fixture/repo" ]] ||
      { printf 'old consent did not bind the recorded head\n'; exit 1; }
    head="$new_head" grant_rc=1 rc=0
    : > "$dir/gates"
    out="$(merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 "$old_request" 2>"$dir/err")" || rc=$?
    [[ "$rc" == 1 && -z "$out" && "$(cat "$dir/gates")" == budget ]] ||
      { printf 'new head skipped the budget stop\n'; exit 1; }
    budget_rc=0 ready_rc=1 readiness='not ready' rc=0
    : > "$dir/gates"
    out="$(merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 "$old_request" 2>"$dir/err")" || rc=$?
    [[ "$rc" == 1 && -z "$out" && "$(cat "$dir/err")" == 'not ready' &&
       "$(cat "$dir/gates")" == $'budget\npr-ready' ]] ||
      { printf 'new head skipped the readiness stop\n'; exit 1; }
    ready_rc=0 readiness='' rc=0
    : > "$dir/gates"
    out="$(merge_checked "$dir/campaign with spaces" "$dir/repo/mission" 70 "$old_request" 2>"$dir/err")" || rc=$?
    [[ "$rc" == 1 && "$out" == *"--match-head-commit $head --repo fixture/repo" &&
       "$(cat "$dir/gates")" == $'budget\npr-ready\nallows' &&
       "$(cat "$dir/merges")" == called && "$(wc -l < "$journal")" == 1 ]] ||
      { printf 'new head reused the old consent or skipped gates\n'; exit 1; }
  fi
)

if r17_got="$(r17_recovery 2>&1)"; then
  pass 'worker recovers postmerge after a lost merge response'
else
  fail 'worker recovers postmerge after a lost merge response' \
    'intent precedes the only merge and recovery requires matching remote evidence' "$r17_got"
fi

if r23_got="$(r17_recovery stale 2>&1)"; then
  pass 'worker recovers a stale merge intent before rerunning the gates'
else
  fail 'worker recovers a stale merge intent before rerunning the gates' \
    'same PR open without a merge returns the new head and the old consent cannot merge it' "$r23_got"
fi

# --- docs: the documentation and the vocabulary -------------------------------------------------
# The documents name the worker in prose no mutant of bin/ reaches, so the checker carries
# its own negative control, like the command's. What each owes is read from the sensor's ladder and
# from the program's main(), never from a second list written here:
#   docs/worker.md    under `## The worker`, a call of every verb, and the ladder written in order
#   README.md         a line of the usage block starting `sdd-worker `, and a link to that section
#   config/schema.md  the ON_ESCALATION_CMD row names the worker and `assisted`; the
#                     BUDGET_MISSION_USD row names the worker
#   CONTEXT.md        a glossary row per term, found by the identifier its first cell carries in
#                     parentheses (the terms are pt-BR, the identifiers are not); the row of the level
#                     writes the ladder, and the worker's names the coordination helper, whose Bash
#                     worker is the other thing called a worker
DOC_FILES=(docs/pipeline.md docs/worker.md README.md config/schema.md CONTEXT.md commands/sdd-worker.md)
DOC_TERMS=(campaign.md lot: delegation.md level: bin/sdd-worker)

# ladder_line — the five levels as the documents write them: `assisted` < `pr` < ... < `full`.
ladder_line() { local l s=""; for l in "${LEVELS[@]}"; do s="${s:+$s < }\`$l\`"; done; printf '%s' "$s"; }

# glossary_row <file> <identifier> — the table rows whose first cell is a bold term followed by
# `(<identifier>)` as a code span, the shape of `| **Churn** (`churned`) |` in CONTEXT.md.
glossary_row() { grep -F "** (\`$2\`) |" "$1" 2>/dev/null | grep -E '^\| \*\*[^*|]+\*\* \(`'; }

# docs_missing <root> — what the documents under <root> do not write, one item per line. A
# section that is not there is one item, not one per verb: the copy names its own break.
docs_missing() {
  local s v row t
  s="$(section "$1/docs/worker.md" 'The worker' 2>/dev/null)"
  if [ -z "$s" ]; then
    printf 'guide: no section\n'
  else
    printf '%s\n' "$s" > "$BOX/docs-section"
    while IFS= read -r v; do printf 'guide: verb %s\n' "$v"; done < <(verbs_missing "$BOX/docs-section")
    grep -qF "$(ladder_line)" <<< "$s" || printf 'guide: ladder\n'
  fi
  grep -qE '^sdd-worker ' "$1/README.md" 2>/dev/null || printf 'readme: command\n'
  grep -qF '(docs/worker.md#the-worker)' "$1/README.md" 2>/dev/null || printf 'readme: link\n'
  row="$(grep -E '^\| `ON_ESCALATION_CMD` \|' "$1/config/schema.md" 2>/dev/null)"
  { grep -qF 'sdd-worker' <<< "$row" && grep -qF '`assisted`' <<< "$row"; } || printf 'schema: ON_ESCALATION_CMD\n'
  row="$(grep -E '^\| `BUDGET_MISSION_USD` \|' "$1/config/schema.md" 2>/dev/null)"
  grep -qF 'sdd-worker' <<< "$row" || printf 'schema: BUDGET_MISSION_USD\n'
  for t in "${DOC_TERMS[@]}"; do
    [ -n "$(glossary_row "$1/CONTEXT.md" "$t")" ] || printf 'context: %s\n' "$t"
  done
  grep -qF "$(ladder_line)" <<< "$(glossary_row "$1/CONTEXT.md" level:)" || printf 'context: ladder\n'
  grep -qF 'sdd-coordination.py' <<< "$(glossary_row "$1/CONTEXT.md" bin/sdd-worker)" \
    || printf 'context: coordination\n'
}

# docs_control <label> <want> <file> <sed script> [checker] — runs the checker on a copy of DOC_FILES
# in which <file> alone was edited by <sed script>; appends to got unless it printed exactly <want>.
# A sed that stops matching leaves a copy that misses nothing, which is not <want>: red.
docs_control() {
  local f out copy="$BOX/docs-copy"
  rm -rf "$copy"
  for f in "${DOC_FILES[@]}"; do
    mkdir -p "$(dirname "$copy/$f")" && cp "$ROOT/$f" "$copy/$f" 2>/dev/null
  done
  sed -i "$4" "$copy/$3" 2>/dev/null
  out="$("${5:-docs_missing}" "$copy")"
  [ "$out" = "$2" ] || got="${got:+$got; }$1: printed '${out//$'\n'/, }' (want '${2//$'\n'/, }')"
}

# --- R33: the documents name the worker, its verbs and its levels -------------------------------
got=""
m="$(docs_missing "$ROOT")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
docs_control 'no section' 'guide: no section' docs/worker.md 's/^## The worker$/## The workers/'
docs_control 'next only before the section' 'guide: verb next' docs/worker.md 's/sdd-worker next/sdd-worker nexts/g
/^## The worker$/i\
`sdd-worker next`'
# The ladder, the `assisted` of the pager row and the helper of the worker's row are each written
# once in their file, so a copy that only takes one out would be missed alike by a checker that reads
# the whole file instead of its section or row: those controls also put it back somewhere else.
lad="$(ladder_line)"
docs_control 'ladder only before the section' 'guide: ladder' docs/worker.md 's/`plan` < `merge`/`merge` < `plan`/g
/^## The worker$/i\
'"$lad"
docs_control 'no command line' 'readme: command' README.md '/^sdd-worker /d'
docs_control 'no link' 'readme: link' README.md 's@(docs/worker.md#the-worker)@(docs/worker.md)@g'
docs_control 'assisted only in another row' 'schema: ON_ESCALATION_CMD' config/schema.md '/^| `ON_ESCALATION_CMD` |/ s/`assisted`/assisted/g
/^| `BUDGET_MISSION_USD` |/ s/ |$/ `assisted` |/'
docs_control 'pager row, no worker' 'schema: ON_ESCALATION_CMD' config/schema.md '/^| `ON_ESCALATION_CMD` |/ s/sdd-worker/the worker/g'
docs_control 'mission cap, no worker' 'schema: BUDGET_MISSION_USD' config/schema.md '/^| `BUDGET_MISSION_USD` |/ s/sdd-worker/the worker/g'
# The five identifiers are written out in this want, never read from DOC_TERMS: a term dropped from
# the array would vanish from a want built of it too.
docs_control 'no glossary rows' $'context: campaign.md\ncontext: lot:\ncontext: delegation.md\ncontext: level:\ncontext: bin/sdd-worker\ncontext: ladder\ncontext: coordination' \
  CONTEXT.md '/^| \*\*[^*]*\*\* (`[^`]*`) |/d'
docs_control 'lot term not first' 'context: lot:' CONTEXT.md 's/^| \(\*\*[^*]*\*\* (`lot:`) |\)/| x | \1/'
docs_control 'ladder only in another row' 'context: ladder' CONTEXT.md '/(`level:`) |/ s/ < `full`//
/(`campaign.md`) |/ s/ |$/ '"$lad"' |/'
docs_control 'helper only in another row' 'context: coordination' CONTEXT.md '/(`bin\/sdd-worker`) |/ s/sdd-coordination\.py/the helper/g
/(`campaign.md`) |/ s/ |$/ sdd-coordination.py |/'
# The primitive under every control above, against an answer known wrong: told to want the command
# line from a copy that only lost the link, docs_control() has to append, or each control passes on
# anything — the same control R30 runs on control().
saved="$got"
docs_control 'the primitive' 'readme: command' README.md 's@(docs/worker.md#the-worker)@(docs/worker.md)@g'
[ "$got" != "$saved" ] || saved="${saved:+$saved; }docs_control() let a copy printing the link pass as the command"
got="$saved"
if [ -z "$got" ]; then
  pass 'docs: worker.md, README.md, schema.md and CONTEXT.md name the worker, its verbs and its five levels'
else
  fail 'docs: worker.md, README.md, schema.md and CONTEXT.md name the worker, its verbs and its five levels' \
    'each document naming what it owes, and each sabotaged copy naming what it lost' "$got"
fi

worker_guide_links_missing() {
  local root="$1" source link heading
  while IFS='|' read -r source link heading; do
    if ! grep -Fq -- "]($link)" "$root/$source" 2>/dev/null; then
      printf 'link: %s → %s\n' "$source" "$link"
    elif ! grep -Fxq -- "$heading" "$root/$(dirname "$source")/${link%%\#*}" 2>/dev/null; then
      printf 'heading: %s → %s\n' "$source" "$link"
    fi
  done <<'LINKS'
docs/pipeline.md|worker.md#the-worker|## The worker
docs/pipeline.md|worker.md#codex-campaigns|### Codex campaigns
docs/pipeline.md|worker.md#a-campaign-directory|### A campaign directory
docs/pipeline.md|worker.md#the-ladder-and-the-table-of-acts|### The ladder and the table of acts
docs/pipeline.md|worker.md#the-worker-verbs|### The worker verbs
docs/pipeline.md|worker.md#pull-request-readiness|#### Pull request readiness
docs/pipeline.md|worker.md#review-suite-evidence|#### Review suite evidence
docs/pipeline.md|worker.md#declared-limits-adr-0022|### Declared limits (ADR 0022)
README.md|docs/worker.md#the-worker|## The worker
README.md|docs/worker.md#codex-campaigns|### Codex campaigns
CONTEXT.md|docs/worker.md#the-worker-verbs|### The worker verbs
CONTEXT.md|docs/worker.md#the-worker|## The worker
config/schema.md|../docs/worker.md#the-worker|## The worker
commands/sdd-worker.md|../docs/worker.md#pull-request-readiness|#### Pull request readiness
docs/worker.md|pipeline.md#checkout-ownership|## Checkout ownership
docs/worker.md|../commands/sdd-worker.md#status-reports|## Status reports
LINKS
}

got="$(worker_guide_links_missing "$ROOT")"
if [ -z "$got" ]; then
  docs_control 'readiness heading removed' \
    $'heading: docs/pipeline.md → worker.md#pull-request-readiness\nheading: commands/sdd-worker.md → ../docs/worker.md#pull-request-readiness' \
    docs/worker.md '/^#### Pull request readiness$/d' worker_guide_links_missing
fi
if [ -z "$got" ]; then
  pass 'worker guide links resolve to their sections'
else
  fail 'worker guide links resolve to their sections' 'each link points to its heading' "$got"
fi

# --- R35: the campaign's id is its directory's name ---------------------------------------------
# The id is written three times (the directory, campaign.md, delegation.md), and neither the digest
# nor any other rule reads the directory's name or the campaign: of campaign.md, so each world is
# first a full delegation the program signed and that answers full: the assisted, the no ceiling,
# the refusal and the stop that follow are this rule's and nothing else's. g-moved is signed and
# its directory renamed g-renamed, both files still writing g-moved; the campaign.md of g-crossed
# turns to another id after signing (the J6 of the mission's QA: budget summed the missions of one
# id while next walked the queue of another); the delegation of g-deleg turns to another id, its
# campaign.md still right — the digest breaks there, but budget reads the ceiling of an unsigned
# delegation too, and summed the other id's missions; g-lone loses its campaign.md, which a reader
# of the delegation alone never misses. Each answers level and allows with assisted — illegible
# (never the digest's edited after signing) and budget with no ceiling, naming both values (g-lone:
# the file it lacks), and delegate refuses the renamed one before the question. next stops on the first two and on the template's campaign.md copied as it
# is, whose placeholder a reader of the frontmatter alone takes for an id, and plans L1 for.
# The controls, over g-named: `.` from inside it, a trailing slash and a symlink of another name are
# the directory, and answer full (level) and plan L1 (next) — a rule that read the argument as
# written goes red there.
got=""
C="$REPO/docs/campaigns"
for id in g-moved g-crossed g-deleg g-lone g-named; do
  d="$(campaign "$id" full "$FAR" 25 200)"
  sign "$d"
  level_is "$id before" "level full — signed until $FAR" "$d"
done
mv "$C/g-moved" "$C/g-renamed"
sed -i '2,/^---$/ s@^campaign: .*@campaign: g-other@' "$C/g-crossed/campaign.md" "$C/g-deleg/delegation.md"
rm "$C/g-lone/campaign.md"
ln -s g-named "$C/g-alias"
mkdir -p "$C/g-template"
cp "$ROOT/templates/campaign.md" "$C/g-template/"
for w in "g-renamed|campaign: 'g-moved' in $C/g-renamed/delegation.md is not the directory's name 'g-renamed'" \
         "g-crossed|campaign: 'g-other' in $C/g-crossed/campaign.md is not the directory's name 'g-crossed'" \
         "g-deleg|campaign: 'g-other' in $C/g-deleg/delegation.md is not the directory's name 'g-deleg'" \
         "g-lone|$C/g-lone/campaign.md does not exist"; do
  IFS='|' read -r id why <<< "$w"
  level_is "$id" "level assisted — illegible: $why" "$C/$id"
  allows_is "$id" 1 "ask approve needs full, effective assisted — illegible: $why" "$C/$id" approve \
    --mission "$(act_mission "$C/$id" L1)"
  budget_is "$id" 1 "no ceiling — illegible: $why" "$C/$id"
done
cp "$C/g-renamed/delegation.md" "$BOX/g-renamed.before"
answer $'y\n'
worker_from "$BOX/in" delegate "$C/g-renamed"
refused g-renamed 1 "illegible: campaign: 'g-moved' in "
! grep -qF 'Sign this delegation?' <<< "$W_ERR" || got="${got:+$got; }g-renamed: the question was asked"
next_is g-renamed 1 \
  "stop - - — illegible: campaign: 'g-moved' in $C/g-renamed/campaign.md is not the directory's name 'g-renamed'" \
  '' "$C/g-renamed"
next_is g-crossed 1 \
  "stop - - — illegible: campaign: 'g-other' in $C/g-crossed/campaign.md is not the directory's name 'g-crossed'" \
  '' "$C/g-crossed"
next_is 'the template' 1 "stop - - — illegible: campaign: '<YYYYMMDD>-" '' "$C/g-template"
W_CWD="$C/g-named" level_is dot "level full — signed until $FAR" .
level_is 'trailing slash' "level full — signed until $FAR" "$C/g-named/"
level_is symlink "level full — signed until $FAR" "$C/g-alias"
W_CWD="$C/g-named" next_is dot 0 'plan L1 - — ' '' .
if [ -z "$got" ]; then
  pass "legible: a campaign: that is not its directory's name, in either file, is illegible to every verb and stops next"
else
  fail "legible: a campaign: that is not its directory's name, in either file, is illegible to every verb and stops next" \
    'assisted, no ceiling, a refusal and a stop naming both values for each break; full and plan L1 for each control' "$got"
fi

# --- R36: an instant the clock has --------------------------------------------------------------
# Three instants of the right shape that the clock does not have: minute 99, the 31st of November
# and the 29th of February of 2099, a common year. Each is far ahead, so without this rule nothing
# else refuses it — the comparison by digits reads it as not expired, level answers unsigned and
# delegate asks and signs. Each answers level with assisted — illegible, and delegate refuses it
# before the question, the file unchanged. The control is the 29th of February of 2096, a leap year:
# it signs, and level answers full until it — a rule that refused every 29th of February goes red
# there.
got=""
for w in 'i-minute|2099-11-18 99:99' 'i-november|2099-11-31 10:00' 'i-common|2099-02-29 12:00'; do
  IFS='|' read -r id ex <<< "$w"
  d="$(campaign "$id" full "$ex" 25 200)"
  level_is "$id" "level assisted — illegible: expires '$ex' is no instant on the clock" "$d"
  cp "$d/delegation.md" "$BOX/$id.before"
  answer $'y\n'
  worker_from "$BOX/in" delegate "$d"
  refused "$id" 1 "illegible: expires '$ex' is no instant on the clock"
  ! grep -qF 'Sign this delegation?' <<< "$W_ERR" || got="${got:+$got; }$id: the question was asked"
done
d="$(campaign i-leap full '2096-02-29 12:00' 25 200)"
sign "$d"
level_is i-leap 'level full — signed until 2096-02-29 12:00' "$d"
if [ -z "$got" ]; then
  pass 'legible: an expires: the clock does not have is illegible to level and refused by delegate, and a leap day signs'
else
  fail 'legible: an expires: the clock does not have is illegible to level and refused by delegate, and a leap day signs' \
    'assisted — illegible and a refusal for each instant the clock lacks; full until the leap day' "$got"
fi

# --- R38: a fill-in for a rationale, or for the gate: -------------------------------------------
# gate_REVIEW refuses a round whose A no sentence supports (PLACEHOLDER_AWK in bin/sdd), and the
# worker's bar is never below the pipeline's: bin/sdd-worker carries a copy of that rule, and this
# probe holds the two equal over the same cells. The runner's placeholder() is read out of bin/sdd
# HERE and run on the text each cell leaves once its `*` and backticks are stripped and its blanks
# trimmed (what gate_REVIEW judges); pr-ready has to agree with it on every cell: rc 1 and `…
# grades A with a placeholder rationale` where the runner refuses, `ready <B>` where it does not.
# Each cell is the Rationale of the Security row of the newest round (r2), its A kept, every other
# item true. The cells: the fill-ins of each kind (angle brackets, empty, an ellipsis in both
# spellings, a dash, the fill-in words with their punctuation), one in a code span, and the terse
# rationales the codereview skill writes (`clean`, `n/a`, `—`, the dash in bold), and sentences.
# Then the gate: of r2, judged by the same rule: the template's own, an empty one and the
# template's quoted (the runner strips the quotes) fail; the filled one is ready; and an absent one
# fails too — the runner leaves it alone for the rounds that predate the key, and a round with
# reviewed_head: is made from the template (ADR 0023). The template's table as shipped, its
# eight rows graded A and left `<…>` (the round of the finding), is one line naming the first row.
# The counter-world: a fill-in left in the findings table, after the grade table, changes nothing.
got=""
RUNNER_PH="$(sed -n "/^PLACEHOLDER_AWK='\$/,/^'\$/p" "$ROOT/bin/sdd" | sed '1d;$d')"
grep -q '^function placeholder(s, ' <<< "$RUNNER_PH" \
  || got="fixture: no PLACEHOLDER_AWK with a placeholder() read out of $ROOT/bin/sdd"
# runner_refuses <text> — rc 0 when the runner's own rule calls <text> a fill-in.
runner_refuses() {
  SDD_PLACEHOLDER_TEXT="$1" awk "$RUNNER_PH"' BEGIN { exit placeholder(ENVIRON["SDD_PLACEHOLDER_TEXT"]) ? 0 : 1 }'
}
# set_row <round> <cell> — the Security row of <round> rewritten as `| Security | A | <cell> |`.
set_row() {
  CELL="$2" awk '/^\| Security \|/ { print "| Security | A | " ENVIRON["CELL"] " |"; next } { print }' \
    "$1" > "$1.new" && mv "$1.new" "$1"
  grep -qxF "| Security | A | $2 |" "$1" || got="${got:+$got; }fixture: the cell '$2' did not land"
}
# set_gate <round> <line> — the frontmatter's gate: line replaced by <line>, deleted when it is `-`.
set_gate() {
  LINE="$2" awk 'NR == 1 { fm = 1; print; next }
    fm && $0 == "---" { fm = 0 }
    fm && index($0, "gate:") == 1 { if (ENVIRON["LINE"] != "-") print ENVIRON["LINE"]; next }
    { print }' "$1" > "$1.new" && mv "$1.new" "$1"
}
# judged <label> <runner says refused: 0/1> — reads the last pr-ready against the runner's verdict.
judged() {
  if [ "$2" = 0 ]; then
    { [ "$W_RC" = 1 ] && [[ "$W_OUT" != *$'\n'* ]] && [[ "$W_OUT" == "$3"* ]]; } && refused_n=$((refused_n + 1)) && return 0
  else
    { [ "$W_RC" = 0 ] && [ "$W_OUT" = "ready $HEADNOW" ]; } && kept_n=$((kept_n + 1)) && return 0
  fi
  got="${got:+$got; }$1: the runner says $([ "$2" = 0 ] && echo refused || echo justified), pr-ready rc $W_RC '$W_OUT'"
}
serve rationale
export GHFX="$BOX/ghfx/rationale"
refused_n=0; kept_n=0
# The first rationale of the template's table, the fill-in a model leaves, read from the template.
TPL_RAT="$(sed -n 's/^| Code Quality (Zen) | <A> | \(<[^|]*>\) |$/\1/p' "$ROOT/templates/review.md")"
[[ "$TPL_RAT" == '<'?*'>' ]] || got="${got:+$got; }fixture: no fill-in read from the first row of templates/review.md"
CELLS=('<…>' '' '...' '…' '-' 'TODO:' 'TBD.' 'PREENCHER' 'wip' 'FIXME' 'XXX' 'FILLME'
       "\`$TPL_RAT\`"
       'clean' 'n/a' '—' '**—**' 'Confirmed no leaks.' 'a real sentence with <A> in it')
for cell in "${CELLS[@]}"; do
  ready_reset
  set_row "$MD/40-review-r2.md" "$cell"
  t="${cell//[*\`]/}"
  rr=1; runner_refuses "$t" && rr=0
  land rationale
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  judged "rationale '$cell'" "$rr" "not-ready review: $MD/40-review-r2.md: Security grades A with a placeholder rationale (${t:-<empty>})"
done
TG="$(sed -n '2,/^---$/ s/^gate: //p' "$ROOT/templates/review.md")"
for w in "gate: $TG|$TG" 'gate:|' "gate: \"$TG\"|$TG" "gate: $RUN_GATE|$RUN_GATE"; do
  ready_reset
  set_gate "$MD/40-review-r2.md" "${w%%|*}"
  grep -qxF "${w%%|*}" "$MD/40-review-r2.md" || got="${got:+$got; }fixture: '${w%%|*}' did not land"
  rr=1; runner_refuses "${w#*|}" && rr=0
  land rationale
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  judged "'${w%%|*}'" "$rr" "not-ready review: the gate: of $MD/40-review-r2.md is a placeholder"
done
ready_reset
set_gate "$MD/40-review-r2.md" -
grep -q '^gate:' "$MD/40-review-r2.md" && got="${got:+$got; }fixture: the gate: line was not deleted"
land rationale
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
judged 'no gate:' 0 "not-ready review: the gate: of $MD/40-review-r2.md is a placeholder"
ready_reset
sed -i "s@ | $RUN_RAT |\$@ | <…> |@" "$MD/40-review-r2.md"
[ "$(grep -c ' | <…> |$' "$MD/40-review-r2.md")" = 8 ] || got="${got:+$got; }fixture: the eight fill-ins did not land"
land rationale
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
judged 'the eight fill-ins of the template' 0 \
  "not-ready review: $MD/40-review-r2.md: Code Quality (Zen) grades A with a placeholder rationale (<…>)"
ready_reset
sed -i 's@^| 1 | <CRITICAL .*@| 1 | LOW | <…> | x |@' "$MD/40-review-r2.md"
grep -qxF '| 1 | LOW | <…> | x |' "$MD/40-review-r2.md" || got="${got:+$got; }fixture: the findings row did not land"
land rationale
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
judged 'a fill-in in the findings table' 1 ''
ready_reset
{ [ "$refused_n" -ge 12 ] && [ "$kept_n" -ge 7 ]; } \
  || got="${got:+$got; }$refused_n refused and $kept_n justified of the 26 worlds (want at least 12 and 7)"
if [ -z "$got" ]; then
  pass 'rationale: a round graded A with a placeholder rationale or gate: fails review, by the rule of gate_REVIEW'
else
  fail 'rationale: a round graded A with a placeholder rationale or gate: fails review, by the rule of gate_REVIEW' \
    "pr-ready refusing exactly the cells and the gate: values the runner's placeholder() refuses" "$got"
fi

# --- R39: an act asked with no lot ----------------------------------------------------------------
# Every act of a campaign is an act of one of its lots, and a lot's ceiling is the act's (R14): an
# act asked with no lot would answer the signed level over every ceiling of the queue. A full
# delegation over L1 (no ceiling) and L6 (plan), signed and first witnessed allowing approve on a
# mission of L1 and capping it on one of L6, so the refusal that follows is the missing lot's: each
# of the seven acts asked with no lot — no --lot for plan, no --mission for the six acts on a mission
# (R68) — is rc 2, nothing on stdout, and the stderr names the flag the act takes, in its own line
# and in the usage — the usage alone is what every call of the wrong shape prints. The count
# witnesses the seven.
got=""; nolot=0
d="$(campaign o-nolot full "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L6:plan'
sign "$d"
allows_is 'L1, approve' 0 'allowed approve at full' "$d" approve --mission "$(act_mission "$d" L1)"
allows_is 'L6, approve' 1 'ask approve needs full, effective plan — capped by the lot' "$d" approve \
  --mission "$(act_mission "$d" L6)"
for row in "${ACT_TABLE[@]}"; do
  read -r act _ <<< "$row"
  if [ "$act" = plan ]; then
    takes='--lot L<n>'; uline='allows   <campaign-dir> plan --lot L<n> '
  else
    takes='--mission <mission-dir>'; uline='allows   <campaign-dir> <act> --mission <mission-dir>'
  fi
  worker allows "$d" "$act"
  if [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -qF "sdd-worker: allows $act takes $takes: " <<< "$W_ERR" \
     && grep -qF "$uline" <<< "$W_ERR"; then
    nolot=$((nolot + 1))
  else
    got="${got:+$got; }$act with no lot: rc $W_RC, stdout '$W_OUT', stderr '${W_ERR%%$'\n'*}'"
  fi
done
[ "$nolot" = 7 ] || got="${got:+$got; }$nolot of 7 acts refused with no lot"
if [ -z "$got" ]; then
  pass 'lot: an act asked with no lot, by --lot for plan or --mission for the others, is rc 2 and never allowed, under a full delegation with a lot capped at plan'
else
  fail 'lot: an act asked with no lot, by --lot for plan or --mission for the others, is rc 2 and never allowed, under a full delegation with a lot capped at plan' \
    'rc 2, nothing on stdout, the flag the act takes named on stderr, for each of the seven acts' "$got"
fi

# --- R40: the delegate signs what it showed ------------------------------------------------------
# The delegate shows the terms, asks, and reads one line: an editor of the owner's, or a `git pull`
# in the checkout, can change the file while the question is open. Two worlds over a FIFO on stdin,
# signed at pr with a mission cap of 40: in h-edit the level becomes full and the cap 999 once the
# question is on stderr (so the terms were read and shown), then the y arrives — rc 1, `not signed`
# with its own reason, the file as the edit left it, the stdout showing what was asked (pr, 40), and
# level answering unsigned; in h-kept the same y arrives with no edit, and it signs at pr, so the
# refusal is the edit's and never the FIFO's.
got=""
for id in h-kept h-edit; do
  d="$(campaign "$id" pr "$FAR" 40 200)"
  mkfifo "$BOX/$id.fifo"
  ( exec "$WORKER" delegate "$d" < "$BOX/$id.fifo" > "$BOX/$id.out" 2> "$BOX/$id.err" ) &
  hp=$!
  exec 3> "$BOX/$id.fifo"
  for _ in $(seq 200); do grep -qF 'Sign this delegation?' "$BOX/$id.err" && break; sleep 0.05; done
  grep -qF 'Sign this delegation?' "$BOX/$id.err" || got="${got:+$got; }$id: the question never came"
  { grep -qx 'level: pr' "$BOX/$id.out" && grep -qx 'budget_mission_usd: 40' "$BOX/$id.out"; } \
    || got="${got:+$got; }$id: the terms asked were not shown"
  if [ "$id" = h-edit ]; then
    sed -i '2,/^---$/ { s@^level: pr$@level: full@; s@^budget_mission_usd: 40$@budget_mission_usd: 999@ }' "$d/delegation.md"
    grep -qx 'level: full' "$d/delegation.md" || got="${got:+$got; }fixture: the edit did not land"
  fi
  cp "$d/delegation.md" "$BOX/$id.asked"
  ( printf 'y\n' >&3 ) 2> /dev/null || true
  exec 3>&-
  hr=0; wait "$hp" || hr=$?
  if [ "$id" = h-kept ]; then
    { [ "$hr" = 0 ] && grep -q '^signed ' "$BOX/$id.out"; } || got="${got:+$got; }$id: rc $hr, '$(tail -1 "$BOX/$id.out")'"
    level_is "$id after" "level pr — signed until $FAR" "$d"
    continue
  fi
  [ "$hr" = 1 ] || got="${got:+$got; }$id: rc $hr"
  cmp -s "$BOX/$id.asked" "$d/delegation.md" \
    || got="${got:+$got; }$id: the file was written: '$(signed_line "$d/delegation.md")'"
  grep -q '^not signed — the delegation changed after it was shown' "$BOX/$id.out" \
    || got="${got:+$got; }$id: no reason of its own ('$(tail -1 "$BOX/$id.out")')"
  ! grep -q '^signed ' "$BOX/$id.out" || got="${got:+$got; }$id: stdout says signed"
  level_is "$id after" 'level assisted — unsigned' "$d"
done
if [ -z "$got" ]; then
  pass 'shown: a delegation edited while the question is open is not signed, and the same y with no edit signs'
else
  fail 'shown: a delegation edited while the question is open is not signed, and the same y with no edit signs' \
    'rc 1, not signed — the delegation changed…, the file as edited; rc 0 and signed at pr with no edit' "$got"
fi

# --- R41: the config of the checkouts in the set ------------------------------------------------
# The runner loads the .sdd/config.sh of the checkout it runs in (CONFIG_FILE under its REPO_ROOT,
# in bin/sdd), and the session launches it in the mission's worktree: the line deleted in the
# campaign's checkout, the remedy templates/delegation.md gives, is still there in a worktree cut
# from a commit that has it. One repo whose committed config sets BUDGET_MISSION_USD=150, two linked
# worktrees cut from that commit — m holds the campaign's mission, x holds none —, the line then
# deleted in the campaign's checkout; campaign w-cap, mission cap 40, campaign cap 100:
#   m      m keeps the 150 of the commit, x has the line deleted: rc 1, naming m's file and 150
#   x      m has the line deleted, x keeps 150: rc 0, the signed cap — x holds no mission of the
#          campaign, so no `sdd run` of it runs there, and its file is never read (the narrow set
#          the owner chose, R49)
#   clean  the line deleted in every checkout: rc 0, the signed cap and the one mission, so each
#          stop is the worktree's file and nothing else
# The folder of m ends in a backslash, a letter and a space, which `git worktree list` prints raw: a
# reader of its lines that drops a backslash or trims a space globs a checkout that is not there,
# finds no mission in it, and leaves m out of the set with its 150 unread — the fail-open side.
got=""
W="$BOX/wcap"
WM="$BOX/wcap-m\\b "
WX="$BOX/wcap-x"
mkdir -p "$W/.sdd" "$W/docs/campaigns"
git init -q -b main "$W"
noline='HANDOFF_DIR="docs/handoffs"'
printf '%s\nBUDGET_MISSION_USD=150\n' "$noline" > "$W/.sdd/config.sh"
git -C "$W" add .sdd/config.sh
git -C "$W" -c user.name=fixture -c user.email=fixture@example.com commit -q -m fixture
git -C "$W" worktree add -q -b feat/w-m "$WM" > /dev/null 2>&1 \
  || got="${got:+$got; }fixture: the worktree m was not created"
git -C "$W" worktree add -q -b feat/w-x "$WX" > /dev/null 2>&1 \
  || got="${got:+$got; }fixture: the worktree x was not created"
mission "$WM" "$H" 20990301-w-m w-cap
cp -a "$(campaign w-cap pr "$FAR" 40 100)" "$W/docs/campaigns/"
printf '%s\n' "$noline" > "$W/.sdd/config.sh"
printf '%s\n' "$noline" > "$WX/.sdd/config.sh"
grep -qx 'BUDGET_MISSION_USD=150' "$WM/.sdd/config.sh" 2>/dev/null \
  || got="${got:+$got; }fixture: the worktree m does not carry the 150 of the commit"
wstop=" sets BUDGET_MISSION_USD=150, which sdd run applies over the signed budget_mission_usd: 40; "
budget_is m 1 "no mission cap — $WM/.sdd/config.sh$wstop" "$W/docs/campaigns/w-cap"
printf '%s\n' "$noline" > "$WM/.sdd/config.sh"
printf '%s\nBUDGET_MISSION_USD=150\n' "$noline" > "$WX/.sdd/config.sh"
held='campaign US$ 0.00 of 100.00 — 1 mission(s); mission cap US$ 40'
budget_is x 0 "$held" "$W/docs/campaigns/w-cap"
[ "$W_OUT" = "$held" ] || got="${got:+$got; }x: the line is not the whole answer: '$W_OUT'"
printf '%s\n' "$noline" > "$WX/.sdd/config.sh"
budget_is clean 0 "$held" "$W/docs/campaigns/w-cap"
if [ -z "$got" ]; then
  pass 'worktree: a mission worktree whose config sets BUDGET_MISSION_USD above the signed cap stops budget and names that file, and a worktree with no mission of the campaign is not read'
else
  fail 'worktree: a mission worktree whose config sets BUDGET_MISSION_USD above the signed cap stops budget and names that file, and a worktree with no mission of the campaign is not read' \
    "rc 1 naming the file of m and 150; rc 0 and the mission cap 40 over 1 mission with x keeping 150, and with the line deleted in every checkout" "$got"
fi

# --- R42: a pipe escaped inside a cell of the grade table ----------------------------------------
# GFM writes a literal pipe inside a cell as `\|`, and gate_REVIEW rejoins it before it reads a
# column (its escaped_pipe, by the PARITY of the run of backslashes: `\\` is a literal backslash
# against a real delimiter). Cut at every `|`, the worker judged the rationale
# `<why \| in one sentence>` by its first piece, `<why \`, which has a letter and no closing
# `>`: a fill-in the runner refuses read as a sentence, on the bar of a merge with no human. The
# runner's split is read out of gate_REVIEW in bin/sdd HERE — its escaped_pipe() and the loop that
# rejoins — and run on each row the probe writes in place of the Security row of the newest round
# (above it, the Security row kept, when the row's criterion is not Security: the round keeps a row
# for every criterion, R61, and is judged by the row the probe wrote).
# The oracle is what that split leaves, `*` and backticks stripped: a Grade that is not A is
# refused by its grade, a Rationale the runner's placeholder() calls a fill-in is refused by the
# rationale, and the rest is ready; pr-ready has to agree on every row. The rows: fill-ins holding
# an escaped pipe (angle brackets around one, a fill-in word before one), sentences holding one
# (the shell pipeline of the runner's own world 10 in check-gates.sh, a plain one), a row with no
# closing pipe, whose last cell is the Rationale, a criterion holding one, which leaves a B where a
# cut at every `|` reads the A, and the even run `\\|`, a backslash against a real delimiter, whose
# A a rejoin by "ends in a backslash" would glue away.
got=""
RUNNER_EP="$(sed -n '/^gate_REVIEW() {/,/^}/ { /^ *function escaped_pipe(s, /p }' "$ROOT/bin/sdd")"
RUNNER_SPLIT="$(sed -n '/^gate_REVIEW() {/,/^}/ { /^ *delete f$/,/^ *}$/p }' "$ROOT/bin/sdd")"
{ grep -q 'escaped_pipe' <<< "$RUNNER_EP" && grep -qF 'escaped_pipe(f[n])' <<< "$RUNNER_SPLIT"; } \
  || got="fixture: no escaped_pipe() and rejoin read out of gate_REVIEW in $ROOT/bin/sdd"
# runner_reads <row> — `<grade><TAB><rationale>` of <row> as the split of gate_REVIEW leaves them,
# each with its `*` and backticks stripped and its blanks trimmed.
runner_reads() {
  awk "$RUNNER_EP"' { '"$RUNNER_SPLIT"'
    g = f[3]; r = f[4]; gsub(/[*`]/, "", g); gsub(/[*`]/, "", r)
    gsub(/^[ \t]+|[ \t]+$/, "", g); gsub(/^[ \t]+|[ \t]+$/, "", r); print g "\t" r }' <<< "$1"
}
# set_line <round> <row> — the Security row of <round> replaced by <row>, as written; a row whose
# criterion is not Security is written above it instead, and the Security row stays.
set_line() {
  ROW="$2" awk '/^\| Security \|/ { print ENVIRON["ROW"]; if (index(ENVIRON["ROW"], "| Security |") != 1) print; next }
    { print }' "$1" > "$1.new" && mv "$1.new" "$1"
  grep -qxF "$2" "$1" || got="${got:+$got; }fixture: the row '$2' did not land"
  grep -q '^| Security |' "$1" || got="${got:+$got; }fixture: the row '$2' left no Security row"
}
serve pipe
export GHFX="$BOX/ghfx/pipe"
refused_n=0; kept_n=0
ROWS=('| Security | A | <why \| in one sentence> |'
      '| Security | A | <a\|b> |'
      '| Security | A | TODO\| |'
      '| Security | A | `TODO\|` list references removed; assertions now target the function. Green. |'
      '| Security | A | read with grep \| sort, measured |'
      '| Security | A | Confirmed no leaks.'
      '| Security (a\| A | B | Confirmed no leaks. |'
      '| Escaping (\\| A | Confirmed no leaks. |')
for row in "${ROWS[@]}"; do
  ready_reset
  set_line "$MD/40-review-r2.md" "$row"
  IFS=$'\t' read -r rg rt <<< "$(runner_reads "$row")"
  if [ "$rg" != A ]; then
    rr=0; want="not-ready review: $MD/40-review-r2.md grades $rg, and every row must read A"
  elif runner_refuses "$rt"; then
    rr=0; want="not-ready review: $MD/40-review-r2.md: Security grades A with a placeholder rationale (${rt:-<empty>})"
  else
    rr=1; want=""
  fi
  land pipe
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  judged "row '$row'" "$rr" "$want"
done
ready_reset
{ [ "$refused_n" = 4 ] && [ "$kept_n" = 4 ]; } \
  || got="${got:+$got; }$refused_n refused and $kept_n ready of the 8 rows (want 4 and 4)"
# A row with no Rationale cell, and no closing pipe, after rows that have one: gate_REVIEW skips a
# row of fewer than four cells, and pr-ready, the stricter of the two, refuses it as an A no
# sentence supports — never by the rationale the row above it left behind.
set_line "$MD/40-review-r2.md" '| Security | A'
land pipe
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
{ [ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready review: $MD/40-review-r2.md: Security grades A with a placeholder rationale (<empty>) — a grade no sentence supports is a label" ]; } \
  || got="${got:+$got; }a row with no Rationale cell: rc $W_RC '$W_OUT'"
ready_reset
if [ -z "$got" ]; then
  pass 'pipe: a grade row holding an escaped pipe is read as gate_REVIEW splits it, so a fill-in rationale with one fails review'
else
  fail 'pipe: a grade row holding an escaped pipe is read as gate_REVIEW splits it, so a fill-in rationale with one fails review' \
    "pr-ready agreeing with the split and the placeholder() of gate_REVIEW on the 8 rows, and refusing a row with no Rationale cell" "$got"
fi

# --- R43: a signed mission cap of zero -----------------------------------------------------------
# For the runner a BUDGET_MISSION_USD of zero is no ceiling (config/schema.md), and the grammar of
# the delegation reads `0` as a number, so a signed `budget_mission_usd: 0` is legible. budget
# stopped on it, but inside the loop over the configs of the checkouts, so the stop accused a
# .sdd/config.sh of setting the key to 0 where there was no such file, or no such line, and told
# the owner to delete it. Four campaigns, each the only one of its repo, signed at pr with a
# campaign cap of 100:
#   zero    mission cap 0, no .sdd/config.sh: rc 1, the stop naming the delegation and its 0
#   zeros   0.00, a spelling of the runner's numeric zero: rc 1, the same stop
#   silent  0, a config silent on the key: rc 1, the same stop, and no config.sh named
#   frac    0.5, a fraction above zero, no config: rc 0 and the mission cap 0.5 — a fraction of a
#           cent or more is a cap for the runner, so the stop is the zero's and never "below one
#           dollar" (below one cent is the stop of R51)
got=""
zero_world() {
  local k="$BOX/zero-$1"
  mkdir -p "$k/docs/campaigns"
  git init -q -b main "$k"
  if [ "$3" != - ]; then mkdir -p "$k/.sdd"; printf '%s\n' "$3" > "$k/.sdd/config.sh"; fi
  cp -a "$(campaign "z-$1" pr "$FAR" "$2" 100)" "$k/docs/campaigns/"
  printf '%s\n' "$k/docs/campaigns/z-$1"
}
for w in 'zero|0|-' 'zeros|0.00|-' 'silent|0|HANDOFF_DIR="docs/handoffs"'; do
  IFS='|' read -r id v c <<< "$w"
  d="$(zero_world "$id" "$v" "$c")"
  budget_is "$id" 1 "no mission cap — $d/delegation.md signs budget_mission_usd: $v, which sdd run reads as no ceiling; sign a cap above 0" "$d"
  [ "$W_OUT" = "no mission cap — $d/delegation.md signs budget_mission_usd: $v, which sdd run reads as no ceiling; sign a cap above 0" ] \
    || got="${got:+$got; }$id: the stop says more than its line: '$W_OUT'"
  [[ "$W_OUT" != *config.sh* ]] || got="${got:+$got; }$id: the stop names a config: '$W_OUT'"
done
budget_is frac 0 'campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 0.5' "$(zero_world frac 0.5 -)"
if [ -z "$got" ]; then
  pass 'zero: a signed mission cap of zero stops budget naming the delegation, never a config that does not set it'
else
  fail 'zero: a signed mission cap of zero stops budget naming the delegation, never a config that does not set it' \
    "rc 1 naming the delegation and its 0 for 0, 0.00 and a config silent on the key; rc 0 and the mission cap 0.5 for 0.5" "$got"
fi

# --- R44: the pager of the checkouts in the set -------------------------------------------------
# The pager is the mission cap's twin (R41): the runner loads the .sdd/config.sh of the checkout it
# runs in, and the session launches it in the mission's worktree, so a pager written only in the
# campaign's checkout — left out of the commit, since its command often carries a secret topic —
# pages nobody when the runner in the worktree stops the line with rc 3, and the command tells the
# session that the runner already paged that stop. One repo whose committed config leaves
# ON_ESCALATION_CMD empty, two linked worktrees cut from that commit — m holds the campaign's
# mission, x holds none —; campaign p-pager signed at pr, its lot L1 with no ceiling:
#   m        the pager in the campaign's checkout and in x, m's left empty: assisted naming m's
#            file, and `allows run` on a mission of L1 asks
#   x        the pager in the campaign's checkout and in m, x's left empty: the signed pr — x holds
#            no mission of the campaign, no `sdd run` of it pages from there, and its file is never
#            read (the narrow set, R49)
#   inverse  the pager in both worktrees, the campaign's checkout left empty: assisted naming its file
#   control  the pager in every checkout: the signed pr, and `allows run` on L1 allowed, so each
#            stop is a file's empty pager and nothing else
#   nogit    the same file copied outside any git checkout, asked from the cwd of P with the pager
#            everywhere: assisted naming `(no repo)`, never a checkout of the cwd's repo; the signed
#            assisted of R9 copied there answers its own level, since assisted asks for no pager
# The folder of m ends in a backslash, a letter and a space, as in R41: a reader of its lines that
# drops either globs a checkout that is not there, finds no mission, and leaves m's empty pager
# unread, so the world m goes red on it. Every answer is the whole line: a stop naming the wrong
# file starts the same.
got=""
P="$BOX/wpager"; PM="$BOX/wpager-m\\b "; PX="$BOX/wpager-x"
nopager='ON_ESCALATION_CMD=""'; pager='ON_ESCALATION_CMD="true"'
mkdir -p "$P/.sdd" "$P/docs/campaigns"
git init -q -b main "$P"
printf 'HANDOFF_DIR="docs/handoffs"\n%s\n' "$nopager" > "$P/.sdd/config.sh"
git -C "$P" add .sdd/config.sh
git -C "$P" -c user.name=fixture -c user.email=fixture@example.com commit -q -m fixture
git -C "$P" worktree add -q -b feat/p-m "$PM" > /dev/null 2>&1 \
  || got="${got:+$got; }fixture: the worktree m was not created"
git -C "$P" worktree add -q -b feat/p-x "$PX" > /dev/null 2>&1 \
  || got="${got:+$got; }fixture: the worktree x was not created"
grep -qxF "$nopager" "$PM/.sdd/config.sh" 2>/dev/null \
  || got="${got:+$got; }fixture: the worktree m does not carry the empty pager of the commit"
mission "$PM" "$H" 20990401-p-m p-pager
d="$(campaign p-pager pr "$FAR" 25 100)"
sign "$d"
cp -a "$d" "$P/docs/campaigns/"
d="$P/docs/campaigns/p-pager"
# pager_is <label> <campaign's> <m's> <x's> <want> — each checkout's config written with its
# ON_ESCALATION_CMD line, then level asked; appends to got unless the one line is <want>, whole.
pager_is() {
  printf 'HANDOFF_DIR="docs/handoffs"\n%s\n' "$2" > "$P/.sdd/config.sh"
  printf 'HANDOFF_DIR="docs/handoffs"\n%s\n' "$3" > "$PM/.sdd/config.sh"
  printf 'HANDOFF_DIR="docs/handoffs"\n%s\n' "$4" > "$PX/.sdd/config.sh"
  level_is "$1" "$5" "$d"
  [ "$W_OUT" = "$5" ] || got="${got:+$got; }$1: the line is not the whole answer: '$W_OUT'"
}
nopage='level assisted — no pager: ON_ESCALATION_CMD is empty in'
pager_is m "$pager" "$nopager" "$pager" "$nopage $PM/.sdd/config.sh"
pm1="$(act_mission "$d" L1)"
allows_is m-run 1 "ask run needs pr, effective assisted — no pager: ON_ESCALATION_CMD is empty in $PM/.sdd/config.sh" \
  "$d" run --mission "$pm1"
[ "$W_OUT" = "ask run needs pr, effective assisted — no pager: ON_ESCALATION_CMD is empty in $PM/.sdd/config.sh" ] \
  || got="${got:+$got; }m-run: the line is not the whole answer: '$W_OUT'"
pager_is x "$pager" "$pager" "$nopager" "level pr — signed until $FAR"
pager_is inverse "$nopager" "$pager" "$pager" "$nopage $P/.sdd/config.sh"
pager_is control "$pager" "$pager" "$pager" "level pr — signed until $FAR"
allows_is control-run 0 'allowed run at pr' "$d" run --mission "$pm1"
mkdir -p "$BOX/nogit"
cp -a "$d" "$REPO/docs/campaigns/l-pager-assisted" "$BOX/nogit/"
W_CWD="$P" level_is nogit "$nopage (no repo)/.sdd/config.sh" "$BOX/nogit/p-pager"
[ "$W_OUT" = "$nopage (no repo)/.sdd/config.sh" ] || got="${got:+$got; }nogit: the line is not the whole answer: '$W_OUT'"
W_CWD="$P" level_is nogit-assisted "level assisted — signed until $FAR" "$BOX/nogit/l-pager-assisted"
if [ -z "$got" ]; then
  pass 'pager: a mission worktree whose config leaves ON_ESCALATION_CMD empty lowers the level to assisted and names that file, and a worktree with no mission of the campaign is not read'
else
  fail 'pager: a mission worktree whose config leaves ON_ESCALATION_CMD empty lowers the level to assisted and names that file, and a worktree with no mission of the campaign is not read' \
    "assisted naming the file of m (and run asked) and of the campaign's checkout; pr with x's empty; pr and run allowed with the pager in every checkout" "$got"
fi

# --- R45: the header and the separator, by the shape of the line ---------------------------------
# A row of the grade table is skipped for its shape and never for its grade: the separator is the
# row whose every cell is `:?-+:?` (aligned or not, closed by a pipe or not), and the header is the
# first row of the table, its criterion reading `Criterion`. Every other row is a criterion, read
# and held to A. Decided by the grade, as the verb did (achado #8 of the review r5), a criterion
# graded `---` or `Grade` was skipped, and the round was ready with no grade for it. Each world
# writes one line of the newest round (r2) in place of another, commits it (land) and reads the
# whole answer, so a refusal by another row or another item never passes for this one:
#   dash      `| Security | --- | Not evaluated |`       not-ready, grades ---
#   colon     `| Security | :---: | Not evaluated |`     not-ready, grades :---:
#   dashes    `| Security | --- | --- |`                 not-ready, grades ---: the criterion is a cell too
#   lastcell  `| --- | --- | Not evaluated |`            not-ready, grades ---: and so is the last one
#   word      `| Security | Grade | Not evaluated |`     not-ready, grades Grade
#   critdash  `| --- | B | Not evaluated |`              not-ready, grades B: a separator is every cell
#   ratdash   `| --- | A | --- |`                        not-ready, the rationale `---` a fill-in
#   midhead   `| Criterion | B | Not evaluated |`       not-ready, grades B: the header is the first row
#   nohead    the header itself `| Security | B | Not evaluated |`   not-ready, grades B
#   boldhead  the header in bold, `| **Criterion** | **Grade** | **Rationale** |`   ready
#   aligned   the separator `|:---|:---:|---:|`          ready
#   spaced    the separator `| --- | --- | --- |`        ready
#   open      the separator `|---|---|---`, no closing pipe     ready
# gate_REVIEW decides by the criterion cell, so it reads the first three and the two header worlds
# as pr-ready does; critdash and ratdash it skips, and pr-ready is there the stricter of the two.
# The four rows that name no criterion (lastcell, critdash, ratdash, midhead) are written above the
# Security row, which stays: the round keeps a row for every criterion (R61), and is refused by the
# row the world wrote.
got=""
R2F="$MD/40-review-r2.md"
SROW="| Security | A | $RUN_RAT |"; SEPL='|-----------|-------|-----------|'; HEADL='| Criterion | Grade | Rationale |'
{ grep -qxF -- "$SROW" "$R2F" && grep -qxF -- "$SEPL" "$R2F" && grep -qxF -- "$HEADL" "$R2F"; } \
  || got="fixture: r2 lacks its Security row, its separator or its header as the template writes them"
# swap_line <round> <old> <new> [above] — the first line of <round> that is exactly <old> replaced by
# <new>; with `above`, <new> is written above it and <old> stays.
swap_line() {
  OLD="$2" NEW="$3" ABOVE="${4:-}" awk '!done && $0 == ENVIRON["OLD"] {
      print ENVIRON["NEW"]; if (ENVIRON["ABOVE"] != "") print; done = 1; next } { print }' \
    "$1" > "$1.new" && mv "$1.new" "$1"
  grep -qxF -- "$3" "$1" || got="${got:+$got; }fixture: the line '$3' did not land"
  if [ -n "${4:-}" ] && ! grep -qxF -- "$2" "$1"; then got="${got:+$got; }fixture: the line '$2' did not stay"; fi
}
# sep_is <label> <old> <new> <rc> <want> [above] — r2 with <old> swapped for <new> (or <new> written
# above it), committed, then pr-ready; appends to got unless it left <rc> and the one line <want>,
# whole (`ready` is the landed head).
sep_is() {
  local want="$5"
  ready_reset
  swap_line "$R2F" "$2" "$3" "${6:-}"
  land sep
  [ "$want" != ready ] || want="ready $HEADNOW"
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  { [ "$W_RC" = "$4" ] && [ "$W_OUT" = "$want" ]; } || got="${got:+$got; }$1: rc $W_RC '$W_OUT' (want rc $4 '$want')"
}
export GHFX="$BOX/ghfx/sep"
gr="not-ready review: $R2F grades"; ge=', and every row must read A'
sep_is dash "$SROW" '| Security | --- | Not evaluated |' 1 "$gr ---$ge"
sep_is colon "$SROW" '| Security | :---: | Not evaluated |' 1 "$gr :---:$ge"
sep_is dashes "$SROW" '| Security | --- | --- |' 1 "$gr ---$ge"
sep_is lastcell "$SROW" '| --- | --- | Not evaluated |' 1 "$gr ---$ge" above
sep_is word "$SROW" '| Security | Grade | Not evaluated |' 1 "$gr Grade$ge"
sep_is critdash "$SROW" '| --- | B | Not evaluated |' 1 "$gr B$ge" above
sep_is ratdash "$SROW" '| --- | A | --- |' 1 \
  "not-ready review: $R2F: --- grades A with a placeholder rationale (---) — a grade no sentence supports is a label" above
sep_is midhead "$SROW" '| Criterion | B | Not evaluated |' 1 "$gr B$ge" above
sep_is nohead "$HEADL" '| Security | B | Not evaluated |' 1 "$gr B$ge"
sep_is boldhead "$HEADL" '| **Criterion** | **Grade** | **Rationale** |' 0 ready
sep_is aligned "$SEPL" '|:---|:---:|---:|' 0 ready
sep_is spaced "$SEPL" '| --- | --- | --- |' 0 ready
sep_is open "$SEPL" '|---|---|---' 0 ready
ready_reset
if [ -z "$got" ]; then
  pass 'sep: the header and the separator are known by the shape of the line, so a criterion graded --- is read and is not A'
else
  fail 'sep: the header and the separator are known by the shape of the line, so a criterion graded --- is read and is not A' \
    'not-ready for each criterion row graded --- or Grade, for --- rows that are not separators and a misplaced header; ready for each separator' "$got"
fi

# --- R46: the round the head carries -------------------------------------------------------------
# The merge takes the head, never the disk (achado #18 of the review r5): a round on disk that the
# head does not carry would authorize the merge of a round nobody committed, and the head item
# proves the checkout is at the head, not that the mission folder is clean. So the review item
# refuses a mission folder with any change not committed, naming the first path and the status git
# gives it. Each world commits r2 graded B at the head (land) — the round the merge would take —
# and leaves the disk saying otherwise:
#   modified   r2 rewritten on disk graded A                 not-ready, status ` M`
#   staged     the same rewrite staged, not committed         not-ready, status `M `
#   untracked  a round r3 graded A and a note, never added, under status.showUntrackedFiles=no:
#              not-ready, `??`, the first of the two named alone
#   ignored    the same r3, ignored by .git/info/exclude      not-ready, status `!!`
#   named      the good world, λ.txt (a name git quotes by default) modified: not-ready, the name as
#              written
#   config     a copy of the good world whose config sets status.branch to no boolean, which git
#              status refuses and no other git call of the verb reads: not-ready naming the status,
#              never a clean folder read from an empty answer
#   outside    the good world, with src/app.txt modified on disk: ready — the refusal is the folder's
got=""
R3F="$MD/40-review-r3.md"
# committed_is <label> <status> <path> — pr-ready over the world the caller left on disk; appends to
# got unless it left rc 1 and the one line naming <path> (from the root) with its <status>.
committed_is() {
  local want="not-ready review: $3 in the mission folder is not committed (status '$2') — the merge takes the head, never the disk"
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  { [ "$W_RC" = 1 ] && [ "$W_OUT" = "$want" ]; } || got="${got:+$got; }$1: rc $W_RC '$W_OUT' (want rc 1 '$want')"
}
# graded_b_landed <world> — r2 graded B in Security, committed at the head <world> serves.
graded_b_landed() {
  ready_reset
  sed -i 's@^| Security | A |@| Security | B |@' "$R2F"
  land "$1"
  export GHFX="$BOX/ghfx/$1"
  grep -q '^| Security | B |' <<< "$(git -C "$RR" show "HEAD:$H/20990300-ready/40-review-r2.md")" \
    || got="${got:+$got; }fixture: $1: the head does not carry r2 graded B"
}
graded_b_landed k-modified; round "$R2F" "$A"
committed_is modified ' M' "$H/20990300-ready/40-review-r2.md"
graded_b_landed k-staged; round "$R2F" "$A"; gitc add -- "$R2F"
committed_is staged 'M ' "$H/20990300-ready/40-review-r2.md"
graded_b_landed k-untracked; round "$R3F" "$A"; printf 'n\n' > "$MD/note.md"; gitc config status.showUntrackedFiles no
[ -z "$(git -C "$MD" status --porcelain -- .)" ] || got="${got:+$got; }fixture: untracked: git status still lists r3"
committed_is untracked '??' "$H/20990300-ready/40-review-r3.md"
gitc config --unset status.showUntrackedFiles
graded_b_landed k-ignored; round "$R3F" "$A"; printf '40-review-r3.md\n' >> "$RR/.git/info/exclude"
[ -z "$(git -C "$MD" status --porcelain -- .)" ] || got="${got:+$got; }fixture: ignored: r3 is not ignored"
committed_is ignored '!!' "$H/20990300-ready/40-review-r3.md"
sed -i '/^40-review-r3\.md$/d' "$RR/.git/info/exclude"
ready_reset; export GHFX="$BOX/ghfx/good"; printf 'm\n' > "$MD/λ.txt"
committed_is named ' M' "$H/20990300-ready/λ.txt"
ready_reset
# copy_world <name> — a copy of the ready repo as it now stands, its path printed: the worlds that
# break the repository itself never touch the one every other world reads.
copy_world() { local c="$BOX/rc-$1"; rm -rf "$c"; cp -a "$RR" "$c"; printf '%s\n' "$c"; }
CI="$(copy_world config)"
serve k-config; (CDPATH='' cd "$CI" && pwd -P) > "$BOX/ghfx/k-config/root"; export GHFX="$BOX/ghfx/k-config"
git -C "$CI" config status.branch maybe
! git -C "$CI" status --porcelain > /dev/null 2>&1 || got="${got:+$got; }fixture: config: git status still runs"
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$CI/$H/20990300-ready" "$PRN"
{ [ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready review: git status does not run in $CI/$H/20990300-ready" ]; } \
  || got="${got:+$got; }config: rc $W_RC '$W_OUT'"
printf 'dirty\n' > "$RR/src/app.txt"
ready_is outside 0 "ready $B" good
[ "$W_OUT" = "ready $B" ] || got="${got:+$got; }outside: the line is '$W_OUT', not 'ready $B'"
ready_reset
dirty_world_failures="$got"
if [ -z "$got" ]; then
  pass 'committed: a mission folder with a change not committed, staged, untracked or ignored fails review'
else
  fail 'committed: a mission folder with a change not committed, staged, untracked or ignored fails review' \
    "rc 1 naming the path and its status for each world; ready with a change outside the folder" "$got"
fi

# --- R47: every commit after the reviewed head, and the reviewed head an ancestor ----------------
# Commits after the reviewed head may touch only the mission folder, and that is read commit by
# commit: the diff between the two ends does not see a change made and then undone (achado #10 of
# the review r5), nor the resolution of a merge whose parents touch the folder alone. And the head
# has to carry the reviewed commit (achado #9): a round that read a commit the pull request dropped
# is a review of another history. The round of each world names its reviewed head; the head is
# what the world served:
#   revert   after B, C changes src/app.txt and D reverts it, the round naming A: not-ready, src/app.txt
#            named with C — the diff between A and D touches the folder alone
#   evil     after B, a merge of a side branch that only adds a note, its resolution changing
#            src/app.txt: not-ready, src/app.txt named with the merge
#   sibling  the round names E, a commit on A that only adds a note to the folder, which the head does
#            not carry: not-ready, not an ancestor — every commit of E..head and the diff between the
#            two touch the folder alone, so only the ancestry says no
#   itself   the round on disk names B, the head: the ancestry accepts the head itself and the range
#            is empty, so only the committed item (R46) refuses it
#   empty    after B, an empty commit (a push to wake a bot): ready — a commit that changes nothing
#            changes nothing outside the folder
#   tree     a copy whose head C adds a note after B, and B's tree deleted from its objects: git
#            diff-tree does not run on B, and the answer is not-ready naming B, never a range read as
#            clean from an empty answer
got=""
pre="$H/20990300-ready/"
range_is() {
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  { [ "$W_RC" = 1 ] && [ "$W_OUT" = "$2" ]; } || got="${got:+$got; }$1: rc $W_RC '$W_OUT' (want rc 1 '$2')"
}
# not_under <prefix> — the lines of stdin that do not start with <prefix>, compared as text: a path
# never enters a regex (R58). outside_of <a> <b> — the paths outside the mission folder that the
# diff between <a> and <b> lists.
not_under() { P="$1" awk 'index($0, ENVIRON["P"]) != 1'; }
outside_of() { git -C "$RR" -c core.quotePath=false diff --no-renames --name-only "$1" "$2" | not_under "$pre"; }
ready_reset
printf 'three\n' > "$RR/src/app.txt"; gitc commit -q -am c; RC1="$(git -C "$RR" rev-parse HEAD)"
gitc revert --no-edit HEAD > /dev/null; HEADNOW="$(git -C "$RR" rev-parse HEAD)"
serve n-revert "$HEADNOW"; export GHFX="$BOX/ghfx/n-revert"
[ -z "$(outside_of "$A" "$HEADNOW")" ] || got="${got:+$got; }fixture: revert: the diff between A and the head leaves the folder"
range_is revert "not-ready review: src/app.txt changed in $RC1 after the reviewed head $A, outside $pre"
ready_reset
gitc checkout -q -b r-side "$B"; printf 'side\n' > "$MD/note.md"; gitc add -A; gitc commit -q -m side
gitc checkout -q main; gitc merge -q --no-ff --no-commit r-side > /dev/null 2>&1
printf 'evil\n' > "$RR/src/app.txt"; gitc add src/app.txt; gitc commit -q -m evil
HEADNOW="$(git -C "$RR" rev-parse HEAD)"; serve n-evil "$HEADNOW"; export GHFX="$BOX/ghfx/n-evil"
{ [ "$(git -C "$RR" rev-list --count --merges "$B..$HEADNOW")" = 1 ] \
  && [ -z "$(git -C "$RR" diff-tree -r --no-commit-id --name-only "$HEADNOW")" ]; } \
  || got="${got:+$got; }fixture: evil: the head is not a merge whose own diff git log shows empty"
range_is evil "not-ready review: src/app.txt changed in $HEADNOW after the reviewed head $A, outside $pre"
ready_reset; gitc branch -q -D r-side
gitc checkout -q --detach "$A"; printf 'e\n' > "$MD/note.md"; gitc add -A; gitc commit -q -m e
E="$(git -C "$RR" rev-parse HEAD)"; gitc checkout -q main
round "$R2F" "$E"; land n-sibling; export GHFX="$BOX/ghfx/n-sibling"
ancestor_rc=0; gitc merge-base --is-ancestor "$E" "$HEADNOW" || ancestor_rc=$?
[ "$ancestor_rc" = 1 ] || got="${got:+$got; }fixture: sibling: Git returned $ancestor_rc, expected a non-ancestor"
{ [ -z "$(outside_of "$E" "$HEADNOW")" ] \
  && [ -z "$(git -C "$RR" -c core.quotePath=false log --format= --name-only --no-renames "$E..$HEADNOW" | not_under "$pre" | grep -v '^$' || true)" ]; } \
  || got="${got:+$got; }fixture: sibling: E..head leaves the folder"
range_is sibling "not-ready review: the reviewed head $E of $R2F is not an ancestor of the head $HEADNOW — the pull request does not carry the commit the round read"
ready_reset
round "$R2F" "$B"; export GHFX="$BOX/ghfx/good"
range_is itself "not-ready review: $H/20990300-ready/40-review-r2.md in the mission folder is not committed (status ' M') — the merge takes the head, never the disk"
ready_reset
land n-empty
[ -z "$(git -C "$RR" diff-tree -r --no-commit-id --name-only "$HEADNOW")" ] || got="${got:+$got; }fixture: empty: the commit changes a path"
ready_is empty 0 "ready $HEADNOW" n-empty
[ "$W_OUT" = "ready $HEADNOW" ] || got="${got:+$got; }empty: the line is '$W_OUT'"
ready_reset
CT="$(copy_world tree)"
printf 'n\n' > "$CT/$H/20990300-ready/note.md"
git -C "$CT" add -A; git -C "$CT" -c user.name=fixture -c user.email=fixture@example.com commit -q -m c
CTH="$(git -C "$CT" rev-parse HEAD)"; BT="$(git -C "$CT" rev-parse "$B^{tree}")"
rm -f "$CT/.git/objects/${BT:0:2}/${BT:2}"
! git -C "$CT" cat-file -e "$BT" 2> /dev/null || got="${got:+$got; }fixture: tree: the tree of B is still there"
serve n-tree "$CTH"; (CDPATH='' cd "$CT" && pwd -P) > "$BOX/ghfx/n-tree/root"; export GHFX="$BOX/ghfx/n-tree"
PATH="$BOX/stub-ready:$PATH" worker pr-ready "$CT/$H/20990300-ready" "$PRN"
{ [ "$W_RC" = 1 ] && [ "$W_OUT" = "not-ready review: git diff-tree $B does not run here" ]; } \
  || got="${got:+$got; }tree: rc $W_RC '$W_OUT'"
range_world_failures="$got"
if [ -z "$got" ]; then
  pass 'range: a commit after the reviewed head that touches code, a merge resolution and a reviewed head the pull request does not carry each fail review'
else
  fail 'range: a commit after the reviewed head that touches code, a merge resolution and a reviewed head the pull request does not carry each fail review' \
    'rc 1 naming the path and the commit, or the reviewed head that is no ancestor; the head itself refused only as not committed' "$got"
fi

# --- R48: the newest receipt, read or refused ----------------------------------------------------
# The receipt is the newest comment of the bot that carries the marker, chosen BEFORE its payload is
# parsed: a newest one that does not parse says nothing, and an older good one is never read in its
# place (achado #11 of the review r5). The worlds, on the good world's pages:
#   truncated  the newest receipt cut before the `} -->` that closes its payload, a good receipt for
#              the head on the page before it: not-ready codex, does not parse
#   shapeless  the newest receipt's code_review a string, not an object: not-ready codex, rc 1 — a
#              receipt that says nothing, never a gh off its contract
#   chatter    after the bot's receipt for the head, a comment of the bot with no marker: ready —
#              only a comment carrying the marker is a receipt
got=""
unparsed="not-ready codex: the newest receipt of $CODEX does not parse"
serve k-truncated
printf '[%s,%s]' "$(comment "$CODEX" "$B" '')" '{"user":{"login":"j0ruge"},"body":"thanks"}' > "$BOX/ghfx/k-truncated/comments.1"
printf '[%s]' "$(comment "$CODEX" "$B" 's/,"security_review".*$//')" > "$BOX/ghfx/k-truncated/comments.2"
tb="$(jq -r '.[0].body' "$BOX/ghfx/k-truncated/comments.2")"
{ grep -qF 'codex-review-state:v1 {' <<< "$tb" && ! grep -q 'codex-review-state:v1 {.*} -->' <<< "$tb"; } \
  || got="fixture: truncated: the newest receipt is not cut before its close"
ready_is truncated 1 "$unparsed" k-truncated
[ "$W_OUT" = "$unparsed" ] || got="${got:+$got; }truncated: the line is '$W_OUT'"
serve k-shapeless
printf '[%s]' "$(comment "$CODEX" "$B" 's/"code_review":{[^}]*}/"code_review":"done"/')" > "$BOX/ghfx/k-shapeless/comments.2"
grep -qF '"code_review":"done"' <<< "$(jq -r '.[0].body' "$BOX/ghfx/k-shapeless/comments.2")" \
  || got="${got:+$got; }fixture: shapeless: code_review kept its object"
ready_is shapeless 1 "$unparsed" k-shapeless
[ "$W_OUT" = "$unparsed" ] || got="${got:+$got; }shapeless: the line is '$W_OUT'"
serve k-chatter
printf '[%s,%s]' "$(comment "$CODEX" "$B" '')" \
  "$(jq -cn --arg l "$CODEX" '{user: {login: $l}, body: "Codex is reviewing this pull request."}')" > "$BOX/ghfx/k-chatter/comments.2"
ready_is chatter 0 "ready $B" k-chatter
[ "$W_OUT" = "ready $B" ] || got="${got:+$got; }chatter: the line is '$W_OUT'"
if [ -z "$got" ]; then
  pass 'receipt: the newest comment of the bot with the marker is the receipt, and one that does not parse fails codex'
else
  fail 'receipt: the newest comment of the bot with the marker is the receipt, and one that does not parse fails codex' \
    'not-ready codex for a truncated and a shapeless newest receipt; ready with a comment of the bot without the marker after it' "$got"
fi

# --- R49: the narrow set ------------------------------------------------------------------------
# A .sdd/config.sh is read by sourcing it, which runs the file as shell, and `sdd run` reads the
# file of the checkout it runs in: the campaign's, or the worktree of a mission of the campaign. A
# worktree that holds none runs no `sdd run` of this campaign, so its file is never read — not for
# the cap, the pager or HANDOFF_DIR (achado #3 of the r5; the owner chose the narrow set). One repo,
# its config committed with a pager; three linked worktrees cut from that commit — m holds the
# campaign's mission (L1, not approved and with no branch, so next answers approve and asks no gh),
# o a mission of another campaign, x none —; campaign n-narrow signed at pr, mission cap 40,
# campaign cap 100.
# budget, level, `allows run` on m's mission and next are each asked from the cwd of the repo, the marks
# cleared before each:
#   control  every config clean, m's touching a mark of its own: each verb gives its answer, whole,
#            and leaves m's mark — the set is read
#   poison   o's and x's config set the cap to 150, the pager to empty and HANDOFF_DIR elsewhere, and
#            touch a mark of their own: each verb answers exactly what it answered in control, m's
#            mark comes back, and o's and x's are never made
got=""
NR="$BOX/narrow"
clean=$'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"'
mkdir -p "$NR/.sdd" "$NR/docs/campaigns"
git init -q -b main "$NR"
printf '%s\n' "$clean" > "$NR/.sdd/config.sh"
git -C "$NR" add .sdd/config.sh
git -C "$NR" -c user.name=fixture -c user.email=fixture@example.com commit -q -m fixture
for w in m o x; do
  git -C "$NR" worktree add -q -b "feat/n-$w" "$NR-$w" > /dev/null 2>&1 \
    || got="${got:+$got; }fixture: the worktree $w was not created"
done
# No branch: next answers approve with no gh asked, since a branch would have it read the merge first
# (R55), and this repo has no remote.
lot_mission "$NR-m" 20990501-n-m n-narrow L1 '' -
lot_mission "$NR-o" 20990502-n-o n-other L1 feat/n-o -
d="$(campaign n-narrow pr "$FAR" 40 100)"
sign "$d"
cp -a "$d" "$NR/docs/campaigns/"
d="$NR/docs/campaigns/n-narrow"
# four_ask <dir> — budget, level, `allows run` on m's mission and next asked of <dir> from the cwd of NR,
# the marks cleared before each; PUBLISHES FOUR, one `<verb>: rc <rc> '<stdout>' marks <names>` line
# per verb. Called, never substituted: under `$( )` the global would die with the subshell.
four_ask() {
  local v f mk mission_wt="${2:-$NR-m}"
  FOUR=""
  for v in budget level allows next; do
    rm -f "$BOX"/narrow-mark-*
    case "$v" in
      budget) LC_ALL="$NUM_POISON" W_CWD="$NR" worker budget "$1" ;;
      allows) W_CWD="$NR" worker allows "$1" run --mission "$mission_wt/$H/20990501-n-m" ;;
      *) W_CWD="$NR" worker "$v" "$1" ;;
    esac
    mk=""
    for f in "$BOX"/narrow-mark-*; do [ ! -e "$f" ] || mk="$mk ${f##*/narrow-mark-}"; done
    FOUR+="$v: rc $W_RC '$W_OUT' marks$mk"$'\n'
  done
}
printf '%s\ntouch %q\n' "$clean" "$BOX/narrow-mark-m" > "$NR-m/.sdd/config.sh"
for w in o x; do printf '%s\n' "$clean" > "$NR-$w/.sdd/config.sh"; done
four_ask "$d"
control="$FOUR"
want="budget: rc 0 'campaign US\$ 0.00 of 100.00 — 1 mission(s); mission cap US\$ 40' marks m
level: rc 0 'level pr — signed until $FAR' marks m
allows: rc 0 'allowed run at pr' marks m
next: rc 0 'approve L1 20990501-n-m — not approved: $NR-m/$H/20990501-n-m/00-missao.md has aprovacao: ''' marks m
"
[ "$control" = "$want" ] || got="${got:+$got; }control: '${control//$'\n'/ / }' (want '${want//$'\n'/ / }')"
for w in o x; do
  printf 'HANDOFF_DIR="work/elsewhere"\nON_ESCALATION_CMD=""\nBUDGET_MISSION_USD=150\ntouch %q\n' \
    "$BOX/narrow-mark-$w" > "$NR-$w/.sdd/config.sh"
done
four_ask "$d"
[ "$FOUR" = "$control" ] || got="${got:+$got; }poison: '${FOUR//$'\n'/ / }' (want the control's)"
for w in o x; do printf '%s\n' "$clean" > "$NR-$w/.sdd/config.sh"; done
if [ -z "$got" ]; then
  pass "narrow: budget, level, allows and next read the config of the campaign's checkout and of the worktrees that hold a mission of it, and of no other"
else
  fail "narrow: budget, level, allows and next read the config of the campaign's checkout and of the worktrees that hold a mission of it, and of no other" \
    "the control's four answers, each leaving m's mark, and the same four with o's and x's config poisoned, their marks never made" "$got"
fi

# --- R50: a worktree list that does not run ------------------------------------------------------
# The set is read from `git worktree list`, and a listing that failed used to leave the campaign's
# checkout alone in it: budget summed fewer missions and read fewer caps, level fewer pagers, and
# next planned a lot in flight again — less, in silence (achado #24 of the r5). A git first on the
# PATH runs the real one for every call but `worktree list`; over the world of R49, clean:
#   fail   it refuses before printing (rc 128): budget `no spend — <the call> failed (rc 128)`,
#          level `level assisted — unread: …`, next `stop - - — unread: …`, each rc 1, and
#          `allows run` asks; no config is read, so no mark is made
#   late   it prints the real list and then fails (rc 1): the same four, naming rc 1 — the listing
#          is judged by its rc, never by what it printed
#   pass   it runs the real one: the answers of R49's control, so each stop is the failure's
got=""
REAL_GIT="$(command -v git)"
mkdir -p "$BOX/gitshim"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$REAL_GIT"
  cat <<'SHIM'
case " $* " in
  *" worktree list "*)
    case "${SDD_GIT_SHIM:-}" in
      fail) echo 'fatal: the shim refuses worktree list' >&2; exit 128 ;;
      late) "$real" "$@"; exit 1 ;;
      partial)
        if [ "${!#}" = -z ]; then
          printf 'worktree %s\0HEAD incomplete' "$SDD_GIT_SHIM_PRIMARY"
        else
          printf 'worktree %s\n\n' "$SDD_GIT_SHIM_PRIMARY"
        fi
        exit 17 ;;
    esac ;;
esac
exec "$real" "$@"
SHIM
} > "$BOX/gitshim/git"
chmod +x "$BOX/gitshim/git"
NRT="$(git -C "$NR" rev-parse --show-toplevel)"
for w in 'fail|128' 'late|1'; do
  IFS='|' read -r mode rc <<< "$w"
  why="git -C $NRT worktree list --porcelain -z failed (rc $rc); requires Git with --porcelain -z support"
  want="budget: rc 1 'no spend — $why' marks
level: rc 1 'level assisted — unread: $why' marks
allows: rc 1 'ask run needs pr, effective assisted — unread: $why' marks
next: rc 1 'stop - - — unread: $why' marks
"
  PATH="$BOX/gitshim:$PATH" SDD_GIT_SHIM="$mode" four_ask "$d"
  [ "$FOUR" = "$want" ] || got="${got:+$got; }$mode: '${FOUR//$'\n'/ / }' (want '${want//$'\n'/ / }')"
done
PATH="$BOX/gitshim:$PATH" SDD_GIT_SHIM=pass four_ask "$d"
[ "$FOUR" = "$control" ] || got="${got:+$got; }pass: '${FOUR//$'\n'/ / }' (want R49's control)"
if [ -z "$got" ]; then
  pass 'listed: a git worktree list that fails, before or after printing, stops budget, level and next with rc 1 naming the call, and allows asks'
else
  fail 'listed: a git worktree list that fails, before or after printing, stops budget, level and next with rc 1 naming the call, and allows asks' \
    "rc 1 and the call with its rc for each verb, no config read; R49's control through a git that passes" "$got"
fi

# --- R51: money in cents -------------------------------------------------------------------------
# The spend is counted in cents, and the cap the session passes on is the one signed (achados #4,
# #5 and #21 of the r5). In the fixture repo:
#   cents      two missions of s-cents spent 0.10 and 0.70, which a binary sum puts at
#              0.7999999999999999: a campaign cap of 0.80 is reached (rc 1, `0.80 of 0.80`), one of
#              0.81 is not (rc 0); the cents are rounded, never cut down nor up: two missions of
#              s-frac spent 0.50 and 0.303, 0.80 of a cap of 0.81 (rc 0), two of s-half 0.50 and
#              0.306, 0.81 of 0.81 (rc 1), and a cap of 0.806 is 0.81, which 0.80 is below (rc 0);
#              each signs a mission cap of 0.01, the one cent a ceiling of 0.81 leaves, since a cap
#              above what is left stops budget on its own (R67)
#   as-signed  a signed mission cap of 0.015 is printed as signed, the value `run` passes to
#              `sdd run`: `%.2f` would hand the runner 0.01 or 0.02; so are 10.004 and 0.01
#   cent       a signed mission cap below one cent — 0.004, which `%.2f` printed as 0.00, the
#              runner's no ceiling, 0.0099 and 00.009 — stops budget naming the delegation
#   grammar    each BUDGET_MISSION_USD of a list in a config: a value the runner's own pattern
#              refuses (read out of bin/sdd HERE: 1e2, 5e0, +5 and a blank, which jq reads as
#              numbers, among them) stops budget naming the file, the value and the refusal; one it
#              accepts, at or below the signed 150, holds — a differential, value by value; the
#              campaign ceiling is 200, since a mission cap above what is left of it stops budget
#              on its own (R67)
# Every answer is the whole line.
got=""
mission "$REPO" "$H" 20990601-s-a s-cents
mission "$REPO" "$H" 20990602-s-b s-cents
{ spent 20990601-s-a session 0.1; spent 20990602-s-b close 0.7; } >> "$BOX/state/autonomy-log.jsonl"
jq -en '0.1 + 0.7 < 0.8' > /dev/null || got="fixture: this jq sums 0.1 and 0.7 to 0.8 exactly"
mission "$REPO" "$H" 20990603-s-c s-frac
mission "$REPO" "$H" 20990604-s-d s-frac
mission "$REPO" "$H" 20990605-s-e s-half
mission "$REPO" "$H" 20990606-s-f s-half
{ spent 20990603-s-c session 0.5; spent 20990604-s-d session 0.303
  spent 20990605-s-e session 0.5; spent 20990606-s-f session 0.306; } >> "$BOX/state/autonomy-log.jsonl"
for w in 's-at|s-cents|0.80|1|0.80 of 0.80' 's-edge|s-cents|0.81|0|0.80 of 0.81' \
         's-up|s-frac|0.81|0|0.80 of 0.81' 's-half|s-half|0.81|1|0.81 of 0.81' \
         's-capr|s-cents|0.806|0|0.80 of 0.81'; do
  IFS='|' read -r id c cap rc shown <<< "$w"
  d="$(campaign "$id/$c" pr "$FAR" 0.01 "$cap")"
  want="campaign US\$ $shown — 2 mission(s); mission cap US\$ 0.01"
  budget_is "$id" "$rc" "$want" "$d"
  [ "$W_OUT" = "$want" ] || got="${got:+$got; }$id: the line is '$W_OUT'"
done
for w in '0.015|0|campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 0.015' \
         '10.004|0|campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 10.004' \
         '0.01|0|campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 0.01' \
         '0.004|1|' '0.0099|1|' '00.009|1|'; do
  IFS='|' read -r v rc want <<< "$w"
  d="$(campaign "s-mc-$v/s-mc" pr "$FAR" "$v" 100)"
  [ -n "$want" ] || want="no mission cap — $d/delegation.md signs budget_mission_usd: $v, below one cent; sign a cap of at least 0.01"
  budget_is "cap $v" "$rc" "$want" "$d"
  [ "$W_OUT" = "$want" ] || got="${got:+$got; }cap $v: the line is '$W_OUT'"
done
rpat="$(sed -n 's/^ *\(.*\)) die "BUDGET_MISSION_USD must be a number.*/\1/p' "$ROOT/bin/sdd")"
runner_refuses() { eval "case \"\$1\" in $rpat) return 0 ;; esac"; return 1; }
{ [ "$(grep -c 'die "BUDGET_MISSION_USD must be a number' "$ROOT/bin/sdd")" = 1 ] && [ -n "$rpat" ] \
    && runner_refuses '' && runner_refuses 1e2 && ! runner_refuses 40; } \
  || got="${got:+$got; }fixture: the runner's pattern of BUDGET_MISSION_USD was not read out of bin/sdd ('$rpat')"
n=0; refused=0; accepted=0
for v in 1e2 5e0 1E2 +5 ' 5' '5 ' 0x10 1.2.3 . 100.00 .5 5. 007 00.05 150; do
  n=$((n + 1))
  k="$BOX/spend-$n"
  mkdir -p "$k/.sdd" "$k/docs/campaigns"
  git init -q -b main "$k"
  printf 'BUDGET_MISSION_USD="%s"\n' "$v" > "$k/.sdd/config.sh"
  cp -a "$(campaign "s-g$n" pr "$FAR" 150 200)" "$k/docs/campaigns/"
  if runner_refuses "$v"; then
    refused=$((refused + 1))
    want="no mission cap — $k/.sdd/config.sh sets BUDGET_MISSION_USD=$v, which sdd run refuses as no number; delete the line, or set it above 0 and at most 150"
    budget_is "grammar '$v'" 1 "$want" "$k/docs/campaigns/s-g$n"
    [ "$W_OUT" = "$want" ] || got="${got:+$got; }grammar '$v': the line is '$W_OUT'"
  else
    accepted=$((accepted + 1))
    want='campaign US$ 0.00 of 200.00 — 0 mission(s); mission cap US$ 150'
    budget_is "grammar '$v'" 0 "$want" "$k/docs/campaigns/s-g$n"
    [ "$W_OUT" = "$want" ] || got="${got:+$got; }grammar '$v': the line is '$W_OUT'"
  fi
done
[ "$refused" -ge 1 ] && [ "$accepted" -ge 1 ] \
  || got="${got:+$got; }fixture: the runner refuses $refused and accepts $accepted of the list"
if [ -z "$got" ]; then
  pass 'spend: the spend reaches its ceiling in cents, the mission cap is printed as signed and refused below one cent, and a config value the runner refuses stops budget'
else
  fail 'spend: the spend reaches its ceiling in cents, the mission cap is printed as signed and refused below one cent, and a config value the runner refuses stops budget' \
    'rc 1 at 0.80 and rc 0 at 0.81 and 0.806 for 0.10 + 0.70, 0.803 below 0.81 and 0.806 at it; 0.015, 10.004 and 0.01 printed as signed, 0.004, 0.0099 and 00.009 stopped; the runner and budget agreeing on every value' "$got"
fi

# --- R52: a config read from its own checkout ------------------------------------------------------
# The runner is launched in the mission's worktree (`cd <mission-worktree> && … sdd run`) and
# sources that checkout's config there, so a relative include in it resolves against the worktree;
# the worker sourced it from the cwd of its caller (achado #38 of the r5). One repo whose config
# includes `./.sdd/local.sh`, a linked worktree m cut from it holding the campaign's mission;
# campaign c-cwd signed at pr, mission cap 40, campaign cap 100. budget and level are asked from
# the repo's cwd and from the box's, which has no .sdd:
#   include  the repo's local.sh sets the cap to 10 and the pager, m's the cap to 150 and an empty
#            pager: budget stops naming m's file and 150, and level is assisted naming m's file
#   same     m's local.sh is the repo's: rc 0 and the signed cap, and the signed pr
# A HANDOFF_DIR in a checkout of the set other than the campaign checkout's would have the runner
# there look for its missions elsewhere (achado #37 of the r5): it stops budget (`no spend — …`),
# level (`level assisted — unread: …`) and next (`stop - - — unread: …`), each rc 1, naming both
# files; the default written out on one side and left out on the other is the same HANDOFF_DIR.
got=""
C="$BOX/cwd"; CM="$BOX/cwd-m"
inc='. ./.sdd/local.sh'
mkdir -p "$C/.sdd" "$C/docs/campaigns"
git init -q -b main "$C"
printf 'HANDOFF_DIR="docs/handoffs"\n%s\n' "$inc" > "$C/.sdd/config.sh"
git -C "$C" add .sdd/config.sh
git -C "$C" -c user.name=fixture -c user.email=fixture@example.com commit -q -m fixture
git -C "$C" worktree add -q -b feat/c-m "$CM" > /dev/null 2>&1 \
  || got="${got:+$got; }fixture: the worktree m was not created"
grep -qxF "$inc" "$CM/.sdd/config.sh" 2>/dev/null \
  || got="${got:+$got; }fixture: the worktree m does not carry the include of the commit"
[ ! -e "$BOX/.sdd" ] || got="${got:+$got; }fixture: the box has a .sdd of its own"
# No branch, as in R49: next answers approve with no gh asked.
lot_mission "$CM" 20990701-c-m c-cwd L1 '' -
d="$(campaign c-cwd pr "$FAR" 40 100)"
sign "$d"
cp -a "$d" "$C/docs/campaigns/"
d="$C/docs/campaigns/c-cwd"
here=$'BUDGET_MISSION_USD=10\nON_ESCALATION_CMD="true"'
printf '%s\n' "$here" > "$C/.sdd/local.sh"
printf 'BUDGET_MISSION_USD=150\nON_ESCALATION_CMD=""\n' > "$CM/.sdd/local.sh"
# cwd_is <label> <verb> <rc> <want> [<cwd>] — the verb asked of d from <cwd> (the repo's when
# absent); appends to got unless it left <rc> and the one line <want>, whole.
cwd_is() {
  if [ "$2" = budget ]; then LC_ALL="$NUM_POISON" W_CWD="${5:-$C}" worker budget "$d"
  else W_CWD="${5:-$C}" worker "$2" "$d"; fi
  [ "$W_RC" = "$3" ] && [ "$W_OUT" = "$4" ] \
    || got="${got:+$got; }$1 $2: rc $W_RC, '${W_OUT//$'\n'/ / }' (want rc $3, '$4')"
}
for cwd in "$C" "$BOX"; do
  cwd_is "include ${cwd##*/}" budget 1 "no mission cap — $CM/.sdd/config.sh sets BUDGET_MISSION_USD=150, which sdd run applies over the signed budget_mission_usd: 40; delete the line, or set it above 0 and at most that" "$cwd"
  cwd_is "include ${cwd##*/}" level 0 "level assisted — no pager: ON_ESCALATION_CMD is empty in $CM/.sdd/config.sh" "$cwd"
done
printf '%s\n' "$here" > "$CM/.sdd/local.sh"
held='campaign US$ 0.00 of 100.00 — 1 mission(s); mission cap US$ 40'
for cwd in "$C" "$BOX"; do
  cwd_is "same ${cwd##*/}" budget 0 "$held" "$cwd"
  cwd_is "same ${cwd##*/}" level 0 "level pr — signed until $FAR" "$cwd"
done
printf 'HANDOFF_DIR="work/missions"\n%s\n' "$inc" > "$CM/.sdd/config.sh"
why="HANDOFF_DIR 'work/missions' in $CM/.sdd/config.sh is not the campaign checkout's 'docs/handoffs' ($C/.sdd/config.sh)"
cwd_is divergent budget 1 "no spend — $why"
cwd_is divergent level 1 "level assisted — unread: $why"
cwd_is divergent next 1 "stop - - — unread: $why"
approve="approve L1 20990701-c-m — not approved: $CM/$H/20990701-c-m/00-missao.md has aprovacao: ''"
for w in "$inc|HANDOFF_DIR=\"docs/handoffs\"" "HANDOFF_DIR=\"docs/handoffs\"|"; do
  printf '%s\n%s\n' "${w%%|*}" "$inc" > "$C/.sdd/config.sh"
  printf '%s\n%s\n' "${w#*|}" "$inc" > "$CM/.sdd/config.sh"
  cwd_is "default ${w%%=*}" budget 0 "$held"
  cwd_is "default ${w%%=*}" level 0 "level pr — signed until $FAR"
  cwd_is "default ${w%%=*}" next 0 "$approve"
done
if [ -z "$got" ]; then
  pass "cwd: a config is sourced from its own checkout, and a HANDOFF_DIR in the set other than the campaign checkout's stops budget, level and next naming the file"
else
  fail "cwd: a config is sourced from its own checkout, and a HANDOFF_DIR in the set other than the campaign checkout's stops budget, level and next naming the file" \
    "m's include read from m from both cwds (150 and no pager, then 40 and pr); rc 1 naming m's HANDOFF_DIR for the three verbs, and the default the same on both sides" "$got"
fi

# --- R53: lots: is all or a list of the table's lots ----------------------------------------------
# The template's lots: is `<all, ou L1 L2 …>` and some words after, and a reader that split it into
# words found L1 and L2 among them: a full delegation left with it signed, and approve on the
# uncapped L1 was allowed (achado #1 of the r5). Each world is a full delegation over the template's
# own table (L1 with no ceiling, L2 at plan), its lots: one of:
#   template  the template's value, read out of templates/delegation.md HERE
#   ghost     `L1 L3`, a lot the table has no row for
#   all-plus  `all L1`, all among other words
# Each is refused by delegate before the question (rc 1, the file unchanged, the word named), and,
# signed here by hand with the digest the contract defines (digest_of, which the control below holds
# equal to the program's), level --lot L1 answers assisted — illegible, allows approve on L1 asks
# and budget has no ceiling, each naming the word. The controls: `L1 L2` signs through delegate and
# answers full on L1 and plan on L2, and `L2` signs and answers plan on L2 and not covered on L1.
got=""
tplval="$(sed -n '2,/^---$/ s/^lots: //p' "$ROOT/templates/delegation.md")"
read -ra tw <<< "$tplval"
[[ " ${tw[*]} " == *" L1 "* ]] \
  || got="fixture: the template's lots: '$tplval' has no word L1, which is the shape of the finding"
now_sig="$(date '+%Y-%m-%d %H:%M')"
for w in "lt-template|$tplval|<all," 'lt-ghost|L1 L3|L3' 'lt-allplus|all L1|all'; do
  IFS='|' read -r id val word <<< "$w"
  d="$(campaign "$id" full "$FAR" 25 200)"
  sed -i "2,/^---\$/ s@^lots: .*@lots: $val@" "$d/delegation.md"
  [ "$(sed -n '2,/^---$/ s/^lots: //p' "$d/delegation.md")" = "$val" ] \
    || got="${got:+$got; }fixture $id: the lots: line did not land"
  why="lots '$val' is neither all nor a list of the lots of $d/campaign.md: '$word' has no row"
  cp "$d/delegation.md" "$BOX/$id.before"
  answer $'y\n'
  worker_from "$BOX/in" delegate "$d"
  { [ "$W_RC" = 1 ] && [ "${W_OUT##*$'\n'}" = "not signed — illegible: $why" ] \
      && cmp -s "$BOX/$id.before" "$d/delegation.md"; } \
    || got="${got:+$got; }$id delegate: rc $W_RC, '${W_OUT##*$'\n'}' (want rc 1, 'not signed — illegible: $why')"
  [[ "$W_ERR" != *'Sign this delegation?'* ]] || got="${got:+$got; }$id: the question was asked"
  sed -i "2,/^---\$/ s@^signed:.*@signed: $now_sig $(digest_of "$id" full "$val" "$FAR" 25 200 'L1 -' 'L2 plan')@" \
    "$d/delegation.md"
  level_is "$id" "level assisted — illegible: $why" "$d" --lot L1
  allows_is "$id" 1 "ask approve needs full, effective assisted — illegible: $why" "$d" approve \
    --mission "$(act_mission "$d" L1)"
  budget_is "$id" 1 "no ceiling — illegible: $why" "$d"
done
d="$(campaign lt-list full "$FAR" 25 200)"
sed -i '2,/^---$/ s@^lots: .*@lots: L1 L2@' "$d/delegation.md"
sign "$d"
sl="$(signed_line "$d/delegation.md")"
[ "${sl##* }" = "$(digest_of lt-list full 'L1 L2' "$FAR" 25 200 'L1 -' 'L2 plan')" ] \
  || got="${got:+$got; }lt-list: the program signed '${sl##* }', which is not the digest digest_of gives"
level_is 'L1 L2, on L1' "level full — signed until $FAR" "$d" --lot L1
level_is 'L1 L2, on L2' 'level plan — capped by the lot' "$d" --lot L2
d="$(campaign lt-one full "$FAR" 25 200)"
sed -i '2,/^---$/ s@^lots: .*@lots: L2@' "$d/delegation.md"
sign "$d"
level_is 'L2, on L2' 'level plan — capped by the lot' "$d" --lot L2
level_is 'L2, on L1' 'level assisted — lot not covered: L1 is not in lots: L2' "$d" --lot L1
if [ -z "$got" ]; then
  pass "lots: a lots: that is not all or a list of the table's lots, the template's own among them, is illegible to every verb"
else
  fail "lots: a lots: that is not all or a list of the table's lots, the template's own among them, is illegible to every verb" \
    'a refusal before the question, assisted, an ask and no ceiling naming the word, for each; full, plan and not covered for the lists' "$got"
fi

# --- R54: a pull request from a fork is not the lot's ---------------------------------------------
# gh pr list --head matches the branch's name alone, and a fork can push a branch of that name: a
# merged pull request from a fork, read as the lot's, skipped the lot, and the next one was planned
# while this one never ran (achado #6 of the r5). Each campaign has L1 approved on its branch and L2
# with no mission, and gh answers for the branch of L1:
#   merged  a fork's alone, merged: run L1, ahead plan L2 — never plan L2
#   open    a fork's alone, open: run L1 — never review
#   closed  a fork's alone, closed: run L1 — never stop
#   mixed   the repo's open beside a fork's merged: review L1, naming the repo's alone
#   own     the same merged pull request with isCrossRepository false: plan L2, so the field is
#           what decides
# An answer whose element carries no isCrossRepository, or one that is no boolean (null, the string
# "false"), is off the contract: rc 3, no act, gh named — read as absent it would hide the repo's
# own merged pull request and send the lot to run again.
got=""
fork_world() {
  d="$(campaign "$1" pr "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-' 'L2:-'
  lot_mission "$REPO" "20990801-$1" "$1" L1 "$1-b" humano-2099-01-01
}
for w in 'fk-merged|[{"isCrossRepository":true,"number":60,"state":"MERGED"}]|run L1 20990801-fk-merged — approved, and no pull request of the repository has the head fk-merged-b|ahead plan L2' \
         'fk-open|[{"isCrossRepository":true,"number":61,"state":"OPEN"}]|run L1 20990801-fk-open — |ahead plan L2' \
         'fk-closed|[{"isCrossRepository":true,"number":62,"state":"CLOSED"}]|run L1 20990801-fk-closed — |ahead plan L2' \
         'fk-mixed|[{"number":63,"state":"OPEN"},{"isCrossRepository":true,"number":64,"state":"MERGED"}]|review L1 20990801-fk-mixed — pull request #63 is open on fk-mixed-b|ahead plan L2' \
         'fk-own|[{"isCrossRepository":false,"number":65,"state":"MERGED"}]|plan L2 - — |'; do
  IFS='|' read -r id json want ahead <<< "$w"
  fork_world "$id"
  prs "$id-b" "$json"
  next_is "$id" 0 "$want" "$ahead" "$d"
done
for w in 'fk-nofield|[{"number":66,"state":"MERGED"}]' \
         'fk-null|[{"isCrossRepository":null,"number":67,"state":"MERGED"}]' \
         'fk-string|[{"isCrossRepository":"false","number":68,"state":"MERGED"}]'; do
  IFS='|' read -r id json <<< "$w"
  fork_world "$id"
  printf '%s' "$json" > "$BOX/prs/$id-b.raw"
  PATH="$BOX/stub:$PATH" worker next "$d"
  { [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && [[ "$W_ERR" == *"gh pr list --head $id-b "* ]]; } \
    || got="${got:+$got; }$id: rc $W_RC, stdout '${W_OUT//$'\n'/ / }', stderr '${W_ERR%%$'\n'*}' (want rc 3, no act, gh named)"
done
if [ -z "$got" ]; then
  pass "fork: a pull request from a fork is not the lot's, and an answer that does not say whose it is is not read"
else
  fail "fork: a pull request from a fork is not the lot's, and an answer that does not say whose it is is not read" \
    "run past a fork's merged, open or closed one, review on the repo's own beside a fork's, plan L2 past the repo's merged one; rc 3 off the contract" "$got"
fi

# --- I6: a full page of forks can hide the repository's own pull request --------------------------
got=""
fork_world fk-pages
br=fk-pages-b
f="$BOX/prs/$br"
forks="$(jq -cn '[range(1;31) | {number: ., state: "MERGED", isCrossRepository: true}]')"
for state in OPEN MERGED; do
  jq -c --arg state "$state" '. + [{number: 31, state: $state, isCrossRepository: false}]' <<< "$forks" > "$f"
  case "$state" in
    OPEN) next_is 'open after a page of forks' 0 "review L1 20990801-fk-pages — pull request #31 is open on $br" 'ahead plan L2' "$d" ;;
    MERGED) next_is 'merged after a page of forks' 0 'plan L2 - — ' '' "$d" ;;
  esac
done
: > "$f.page-fail"
PATH="$BOX/stub:$PATH" worker next "$d"
{ [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && [[ "$W_ERR" == *"gh pr list --head $br failed (rc 17)"* ]]; } \
  || got="${got:+$got; }later page failed: rc $W_RC, stdout '${W_OUT//$'\n'/ /}', stderr '$W_ERR'"
rm -- "$f.page-fail"
printf '%s\n' "$forks" > "$f"
next_is 'complete list with no own pull request' 0 "run L1 20990801-fk-pages — approved, and no pull request of the repository has the head $br" 'ahead plan L2' "$d"
jq -cn '[range(1;1001) | {number: ., state: "MERGED", isCrossRepository: true}]
  + [{number: 1001, state: "OPEN", isCrossRepository: false}]' > "$f"
PATH="$BOX/stub:$PATH" worker next "$d"
{ [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && [[ "$W_ERR" == *"gh pr list --head $br reached the limit of 1000"* ]]; } \
  || got="${got:+$got; }limit reached: rc $W_RC, stdout '${W_OUT//$'\n'/ /}', stderr '$W_ERR'"
if [ -z "$got" ]; then
  pass 'fork pages cannot hide the mission pull request'
else
  fail 'fork pages cannot hide the mission pull request' \
    'review or plan when the own PR is on a later page, run only after a complete list, rc 3 with no act on failure or truncation' "$got"
fi

# --- R55: a merged lot with a stale copy ----------------------------------------------------------
# A mission's copy in an old linked worktree keeps the aprovacao: it had before the plan was
# approved, and the walk asked approve of it before reading the pull request: a lot merged long ago
# stopped the campaign on approve (achado #7 of the r5). Each campaign has L1's mission approved in
# the campaign's checkout and not in the linked worktree, both on its branch, and L2 with no
# mission:
#   merged     the repo's pull request merged: plan L2 — the lot is done, whatever a copy says
#   open       it is open: approve L1 naming the worktree's copy — the copy check still comes before
#              review and run
#   fail       gh fails: rc 3, no act, gh named — the merge is read before approve, and an answer
#              that was not read is none
#   no branch  neither copy names a branch: approve L1, and gh is never asked (the stub refuses an
#              empty --head, which would be rc 3)
#   next       L1 merged with the stale copy, and L2 approved on its branch with no pull request:
#              run L2 — what L1's copies said is not carried to the lot after it
#   both       both copies of L1 not approved, its pull request open: approve L1 naming the first
#              copy, the campaign checkout's
got=""
for k in merged open fail nobranch next both; do
  id="st-$k"; br="$id-b"
  [ "$k" != nobranch ] || br=''
  d="$(campaign "$id" pr "$FAR" 25 200)"
  set_lots "$d/campaign.md" 'L1:-' 'L2:-'
  if [ "$k" = both ]; then
    lot_mission "$REPO" "20990811-$id" "$id" L1 "$br" -
  else
    lot_mission "$REPO" "20990811-$id" "$id" L1 "$br" humano-2099-01-01
  fi
  lot_mission "$BOX/wt" "20990811-$id" "$id" L1 "$br" -
  approve="approve L1 20990811-$id — not approved: $BOX/wt/$H/20990811-$id/00-missao.md has aprovacao: ''"
  case "$k" in
    merged) prs "$br" '[{"number":70,"state":"MERGED"}]'; next_is "$id" 0 'plan L2 - — ' '' "$d" ;;
    open) prs "$br" '[{"number":71,"state":"OPEN"}]'; next_is "$id" 0 "$approve" '' "$d" ;;
    nobranch) next_is "$id" 0 "$approve" '' "$d" ;;
    next)
      prs "$br" '[{"number":72,"state":"MERGED"}]'
      lot_mission "$REPO" "20990812-$id" "$id" L2 "$id-2-b" humano-2099-01-01
      next_is "$id" 0 "run L2 20990812-$id — " '' "$d" ;;
    both)
      prs "$br" '[{"number":73,"state":"OPEN"}]'
      next_is "$id" 0 "approve L1 20990811-$id — not approved: $REPO/$H/20990811-$id/00-missao.md has aprovacao: ''" '' "$d" ;;
    fail)
      : > "$BOX/prs/$br.fail"
      PATH="$BOX/stub:$PATH" worker next "$d"
      { [ "$W_RC" = 3 ] && [ -z "$W_OUT" ] && [[ "$W_ERR" == *"gh pr list --head $br "* ]]; } \
        || got="${got:+$got; }$id: rc $W_RC, stdout '${W_OUT//$'\n'/ / }', stderr '${W_ERR%%$'\n'*}' (want rc 3, no act, gh named)" ;;
  esac
done
if [ -z "$got" ]; then
  pass 'stale: a lot whose pull request merged is done though a stale copy is not approved, and the merge is read before approve'
else
  fail 'stale: a lot whose pull request merged is done though a stale copy is not approved, and the merge is read before approve' \
    'plan L2 past the merged lot, approve on the open one and on the one with no branch, rc 3 when gh fails, run L2 past a merged L1, the first copy named' "$got"
fi

# --- R56: an edit while the signature is written is kept ------------------------------------------
# delegate writes the signed line into a copy and moves the copy over the file, and an edit saved
# between the two was lost under the move (achado #23 of the r5). An awk first on the PATH runs the
# real one for every call and, for the one that writes the signed line (its `-v line=signed: …`),
# appends a line of prose to the delegation after the real awk ends, the owner's editor saving in
# that gap, and leaves a mark:
#   edit     delegate with a y is `not signed — the delegation changed while …`, rc 1: the file is
#            the one before plus the edit, its signed: still empty, no temporary file beside it, and
#            the mark proves the edit landed in the gap
#   control  the same awk with no edit asked signs, so the refusal is the edit's; the file keeps its
#            mode (640, where the temporary file is born 600) and no temporary file is left
# A write that fails is `not signed — the signature was not written: …`, rc 1, the file unchanged
# and no temporary file left, never an rc with no line: the awk that writes the signed line fails
# (the same awk, asked to), the move fails (an mv first on the PATH refuses it), and a campaign
# directory delegate cannot write in (no temporary file can be made beside the delegation) — under
# root chmod takes nothing away, and that last world goes unmeasured.
got=""
REAL_AWK="$(command -v awk)"
mkdir -p "$BOX/awkshim"
{ printf '#!/usr/bin/env bash\nreal=%q\nmark=%q\n' "$REAL_AWK" "$BOX/kept-mark"
  cat <<'SHIM'
hit=""
for a in "$@"; do case "$a" in 'line=signed: '*) hit=1 ;; esac; done
[ -n "$hit" ] || exec "$real" "$@"
[ -z "${SDD_AWK_SHIM_FAIL:-}" ] || { echo 'awk: the shim refuses to write the signed line' >&2; exit 2; }
[ -n "${SDD_AWK_SHIM_EDIT:-}" ] || exec "$real" "$@"
rc=0
"$real" "$@" || rc=$?
printf '\nA line the owner saved while the signature was written.\n' >> "$SDD_AWK_SHIM_EDIT"
: > "$mark"
exit "$rc"
SHIM
} > "$BOX/awkshim/awk"
chmod +x "$BOX/awkshim/awk"
REAL_MV="$(command -v mv)"
mkdir -p "$BOX/mvshim"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$REAL_MV"
  cat <<'SHIM'
[ -z "${SDD_MV_SHIM_FAIL:-}" ] || { echo 'mv: the shim refuses the move' >&2; exit 1; }
exec "$real" "$@"
SHIM
} > "$BOX/mvshim/mv"
chmod +x "$BOX/mvshim/mv"
# write_refused <label> <dir> <tail> — appends to got unless the last delegate left rc 1, a last
# line `not signed — the signature was not written: …<tail>: run delegate again` (<tail> a literal:
# each step that fails names itself), the delegation byte for byte as $BOX/<label>.before and no
# temporary file beside it.
write_refused() {
  { [ "$W_RC" = 1 ] && [[ "${W_OUT##*$'\n'}" == 'not signed — the signature was not written: '*"$3: run delegate again" ]] \
      && cmp -s "$BOX/$1.before" "$2/delegation.md" && ! compgen -G "$2/.delegation.*" > /dev/null; } \
    || got="${got:+$got; }$1: rc $W_RC, '${W_OUT##*$'\n'}' (want rc 1, 'not signed — the signature was not written: …$3: run delegate again', the file unchanged, no temporary file)"
}
d="$(campaign kp-edit pr "$FAR" 25 200)"
cp "$d/delegation.md" "$BOX/kp-edit.before"
rm -f "$BOX/kept-mark"
answer $'y\n'
PATH="$BOX/awkshim:$PATH" SDD_AWK_SHIM_EDIT="$d/delegation.md" worker_from "$BOX/in" delegate "$d"
want='not signed — the delegation changed while the signature was written; the change is kept and nothing was signed: run delegate again'
{ [ "$W_RC" = 1 ] && [ "${W_OUT##*$'\n'}" = "$want" ]; } \
  || got="${got:+$got; }edit: rc $W_RC, '${W_OUT##*$'\n'}' (want rc 1, '$want')"
[ -e "$BOX/kept-mark" ] || got="${got:+$got; }fixture: the awk first on the PATH made no edit"
cmp -s <(cat "$BOX/kp-edit.before"; printf '\nA line the owner saved while the signature was written.\n') "$d/delegation.md" \
  || got="${got:+$got; }edit: the file is not the one before plus the edit (signed: '$(signed_line "$d/delegation.md")')"
! compgen -G "$d/.delegation.*" > /dev/null || got="${got:+$got; }edit: a temporary file is left in $d"
d="$(campaign kp-control pr "$FAR" 25 200)"
chmod 640 "$d/delegation.md"
rm -f "$BOX/kept-mark"
answer $'y\n'
PATH="$BOX/awkshim:$PATH" worker_from "$BOX/in" delegate "$d"
{ [ "$W_RC" = 0 ] && [[ "$(signed_line "$d/delegation.md")" =~ ^signed:\ [0-9] ]] && [ ! -e "$BOX/kept-mark" ] \
    && ! compgen -G "$d/.delegation.*" > /dev/null && [ "$(stat -c %a "$d/delegation.md")" = 640 ]; } \
  || got="${got:+$got; }control: rc $W_RC, '$(signed_line "$d/delegation.md")', mode $(stat -c %a "$d/delegation.md") (want rc 0 and a signature, no edit, no temporary file, mode 640)"
d="$(campaign kp-awkfail pr "$FAR" 25 200)"
cp "$d/delegation.md" "$BOX/kp-awkfail.before"
answer $'y\n'
PATH="$BOX/awkshim:$PATH" SDD_AWK_SHIM_FAIL=1 worker_from "$BOX/in" delegate "$d"
write_refused kp-awkfail "$d" "the signed copy of $d/delegation.md could not be made"
d="$(campaign kp-mvfail pr "$FAR" 25 200)"
cp "$d/delegation.md" "$BOX/kp-mvfail.before"
answer $'y\n'
PATH="$BOX/mvshim:$PATH" SDD_MV_SHIM_FAIL=1 worker_from "$BOX/in" delegate "$d"
write_refused kp-mvfail "$d" " could not be moved over $d/delegation.md"
if [ "$(id -u)" != 0 ]; then
  d="$(campaign kp-readonly pr "$FAR" 25 200)"
  cp "$d/delegation.md" "$BOX/kp-readonly.before"
  chmod a-w "$d"
  answer $'y\n'
  worker_from "$BOX/in" delegate "$d"
  chmod u+w "$d"
  write_refused kp-readonly "$d" "no temporary file could be made in $d"
fi
if [ -z "$got" ]; then
  pass 'kept: an edit saved while the signature is written is kept and nothing is signed, and a write that fails says so'
else
  fail 'kept: an edit saved while the signature is written is kept and nothing is signed, and a write that fails says so' \
    'rc 1 and the file as the edit left it; a signature with no edit; rc 1 naming the write that failed' "$got"
fi

# --- R57: the terms checked are the terms read ----------------------------------------------------
# effective_level checked the digest over one reading of delegation.md and campaign.md and read the
# level, the lots and the lot's ceiling again after it: an edit landing in between was authorized
# under the old signature (achado #25 of the r5). A sha256sum first on the PATH runs the real one
# and, when asked, then applies one edit to one file and leaves a mark, an edit landing right after
# the digest:
#   ceiling  a full delegation over L1 (no ceiling) and L2 at plan, L2's ceiling lifted to `-` after
#            the digest: level --lot L2 answers plan — capped by the lot, and allows approve on L2
#            asks; asked again with no edit, the lifted file is edited after signing
#   level    a merge delegation, its level: raised to full after the digest: level answers merge
# Each is first asked through the same sha256sum with no edit, and the mark proves the edit landed.
# A cat first on the PATH lands an edit around the copy of campaign.md, the last file copied:
#   renamed  a campaign signed full and renamed, both files still naming the old id; right after the
#            copy both are turned to the new name: level answers assisted — illegible naming the old
#            id and the campaign's files, never the copy (the copy is what is read); asked again,
#            the turned files are edited after signing
#   aba      L2's ceiling lifted right before the copy and put back right after it: level answers
#            assisted — edited after signing, the copy's digest; a digest of the files as they are
#            when it runs would match the signature and grant the copy's lifted ceiling
# The copy the verb reads is made under TMPDIR and goes when the verb exits, whatever its answer;
# one it cannot make there is `level assisted — unread: …`, rc 1. And a delegation.md or campaign.md
# the verb cannot read answers assisted — illegible with the reason budget gives for the same file
# (a differential), never an rc with no line; under root chmod takes nothing away, and that world
# goes unmeasured.
got=""
REAL_SUM="$(command -v sha256sum)"
mkdir -p "$BOX/sumshim"
{ printf '#!/usr/bin/env bash\nreal=%q\nmark=%q\n' "$REAL_SUM" "$BOX/once-mark"
  cat <<'SHIM'
rc=0
"$real" "$@" || rc=$?
if [ -n "${SDD_SUM_SHIM_FILE:-}" ]; then sed -i "$SDD_SUM_SHIM_SED" "$SDD_SUM_SHIM_FILE"; : > "$mark"; fi
exit "$rc"
SHIM
} > "$BOX/sumshim/sha256sum"
chmod +x "$BOX/sumshim/sha256sum"
d="$(campaign on-ceiling full "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:plan'
sign "$d"
cp "$d/campaign.md" "$BOX/on-ceiling.signed"
lift='s/^| L2 | lote L2 | plan | 1 |$/| L2 | lote L2 | - | 1 |/'
PATH="$BOX/sumshim:$PATH" level_is 'ceiling, no edit' 'level plan — capped by the lot' "$d" --lot L2
rm -f "$BOX/once-mark"
PATH="$BOX/sumshim:$PATH" SDD_SUM_SHIM_FILE="$d/campaign.md" SDD_SUM_SHIM_SED="$lift" \
  level_is 'ceiling lifted after the digest' 'level plan — capped by the lot' "$d" --lot L2
{ [ -e "$BOX/once-mark" ] && grep -qxF '| L2 | lote L2 | - | 1 |' "$d/campaign.md"; } \
  || got="${got:+$got; }fixture: the ceiling of L2 was not lifted after the digest"
level_is 'ceiling lifted, asked again' 'level assisted — edited after signing' "$d" --lot L2
cp "$BOX/on-ceiling.signed" "$d/campaign.md"
m="$(act_mission "$d" L2)"
PATH="$BOX/sumshim:$PATH" SDD_SUM_SHIM_FILE="$d/campaign.md" SDD_SUM_SHIM_SED="$lift" \
  allows_is 'approve, the ceiling lifted after the digest' 1 \
  'ask approve needs full, effective plan — capped by the lot' "$d" approve --mission "$m"
d="$(campaign on-level merge "$FAR" 25 200)"
sign "$d"
PATH="$BOX/sumshim:$PATH" level_is 'level, no edit' "level merge — signed until $FAR" "$d"
rm -f "$BOX/once-mark"
PATH="$BOX/sumshim:$PATH" SDD_SUM_SHIM_FILE="$d/delegation.md" SDD_SUM_SHIM_SED='2,/^---$/ s/^level: merge$/level: full/' \
  level_is 'level raised after the digest' "level merge — signed until $FAR" "$d"
{ [ -e "$BOX/once-mark" ] && grep -qx 'level: full' "$d/delegation.md"; } \
  || got="${got:+$got; }fixture: the level was not raised after the digest"
level_is 'level raised, asked again' 'level assisted — edited after signing' "$d"
REAL_CAT="$(command -v cat)"
mkdir -p "$BOX/catshim"
{ printf '#!/usr/bin/env bash\nreal=%q\nmark=%q\n' "$REAL_CAT" "$BOX/once-mark"
  cat <<'SHIM'
case "${!#}" in */campaign.md) : ;; *) exec "$real" "$@" ;; esac
[ -n "${SDD_CAT_SHIM_DIR:-}" ] || exec "$real" "$@"
[ -z "${SDD_CAT_SHIM_BEFORE:-}" ] \
  || sed -i "$SDD_CAT_SHIM_BEFORE" "$SDD_CAT_SHIM_DIR/delegation.md" "$SDD_CAT_SHIM_DIR/campaign.md"
rc=0
"$real" "$@" || rc=$?
[ -z "${SDD_CAT_SHIM_AFTER:-}" ] \
  || sed -i "$SDD_CAT_SHIM_AFTER" "$SDD_CAT_SHIM_DIR/delegation.md" "$SDD_CAT_SHIM_DIR/campaign.md"
: > "$mark"
exit "$rc"
SHIM
} > "$BOX/catshim/cat"
chmod +x "$BOX/catshim/cat"
d="$(campaign on-ren full "$FAR" 25 200)"
sign "$d"
mv "$d" "$REPO/docs/campaigns/on-ren2"
d="$REPO/docs/campaigns/on-ren2"
rm -f "$BOX/once-mark"
PATH="$BOX/catshim:$PATH" SDD_CAT_SHIM_DIR="$d" SDD_CAT_SHIM_AFTER='2,/^---$/ s/^campaign: on-ren$/campaign: on-ren2/' \
  level_is 'renamed, the id turned after the copy' \
  "level assisted — illegible: campaign: 'on-ren' in $d/delegation.md is not the directory's name 'on-ren2'" "$d"
{ [ -e "$BOX/once-mark" ] && grep -qx 'campaign: on-ren2' "$d/delegation.md" && grep -qx 'campaign: on-ren2' "$d/campaign.md"; } \
  || got="${got:+$got; }fixture: the id was not turned after the copy"
level_is 'renamed, asked again' 'level assisted — edited after signing' "$d"
d="$(campaign on-aba full "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:plan'
sign "$d"
rm -f "$BOX/once-mark"
PATH="$BOX/catshim:$PATH" SDD_CAT_SHIM_DIR="$d" SDD_CAT_SHIM_BEFORE="$lift" \
  SDD_CAT_SHIM_AFTER='s/^| L2 | lote L2 | - | 1 |$/| L2 | lote L2 | plan | 1 |/' \
  level_is 'lifted for the copy alone' 'level assisted — edited after signing' "$d" --lot L2
{ [ -e "$BOX/once-mark" ] && grep -qxF '| L2 | lote L2 | plan | 1 |' "$d/campaign.md"; } \
  || got="${got:+$got; }fixture: the ceiling was not put back after the copy"
mkdir -p "$BOX/terms-tmp"
TMPDIR="$BOX/terms-tmp" worker level "$d" --lot L2
TMPDIR="$BOX/terms-tmp" worker allows "$d" approve --mission "$(act_mission "$d" L2)"
TMPDIR="$BOX/terms-tmp" worker level "$REPO/docs/campaigns/on-ren2"
[ -z "$(ls -A "$BOX/terms-tmp")" ] || got="${got:+$got; }the copies were left under TMPDIR: $(ls -A "$BOX/terms-tmp")"
d="$(campaign on-notmp full "$FAR" 25 200)"
sign "$d"
TMPDIR="$BOX/no-such-tmp" worker level "$d"
{ [ "$W_RC" = 1 ] && [[ "$W_OUT" == 'level assisted — unread: '* ]] && [[ "$W_OUT" != *$'\n'* ]]; } \
  || got="${got:+$got; }no TMPDIR: rc $W_RC, '$W_OUT' (want rc 1, 'level assisted — unread: …')"
if [ "$(id -u)" != 0 ]; then
  for k in delegation campaign; do
    d="$(campaign "on-unread-$k" full "$FAR" 25 200)"
    sign "$d"
    chmod 000 "$d/$k.md"
    LC_ALL="$NUM_POISON" worker budget "$d"
    why="${W_OUT#no ceiling — }"
    [[ "$W_OUT" == 'no ceiling — illegible: '* ]] || got="${got:+$got; }fixture on-unread-$k: budget '$W_OUT'"
    level_is "unreadable $k.md" "level assisted — $why" "$d" --lot L1
    [ "$W_OUT" = "level assisted — $why" ] || got="${got:+$got; }unreadable $k.md: level '$W_OUT', budget '$why'"
    chmod 644 "$d/$k.md"
  done
fi
if [ -z "$got" ]; then
  pass 'once: the level, the lots and the ceilings a verb authorizes are the ones whose digest it checked'
else
  fail 'once: the level, the lots and the ceilings a verb authorizes are the ones whose digest it checked' \
    'plan and an ask with the ceiling lifted after the digest, merge with the level raised after it, edited after signing when asked again; unread with no TMPDIR; the reason budget gives for an unreadable file' "$got"
fi

# --- R61: a row for every criterion -------------------------------------------------------------
# An A in every row present is not an A in every criterion (achado #1 of the review r6, the class
# of the r5's #8 at the level of the row): a round whose `### Overall Grade` table carried the bold
# Overall row alone, or any subset of the rows of templates/review.md, read as ready. The review
# item requires a row for each name of REVIEW_CRITERIA, its one definition, read out of
# bin/sdd-worker HERE and held equal, in order, to the criterion cells of the template's table: a
# criterion the template gains or loses turns this red, never the verb silent. The comparison has
# its negative controls — the template with its Security row taken out or a ninth row added, and
# the program with one name taken out of its definition, each has to differ. Each world rewrites
# the newest round (r2) with an awk program, witnesses the criterion cells the table is left with,
# commits it (land) and reads the whole line; a refusal names what the template has and the round
# lacks, in the template's order, joined by `, `:
#   good     the eight rows, each A                                 ready
#   overall  the bold Overall row alone                             the seven others
#   middle   the Security row taken out                             Security
#   twice    Security turned into a second Type Safety row          Security: eight rows, seven criteria
#   last     the Overall row taken out                              Overall
#   prefix   `Code Quality` in place of `Code Quality (Zen)`        Code Quality (Zen): the name, not a prefix
#   after    the Security row moved below the next heading          Security: the table ends there
#   before   the Security row moved above `### Overall Grade`       Security: the table starts there
#   quoted   the Security row quoted, `> | Security | …`             Security onward: the quote ends the table
#   code     the Security criterion in a code span                  ready: read as its grade is
#   extra    a ninth row, Accessibility, graded A                   ready: a row beyond them is held to A only
got=""
# tbl_names <file> — the criterion cell of every row of the table under `### Overall Grade`, one per
# line, its `*` and backticks stripped and its blanks trimmed; the header (`Criterion`) and the
# separator (dashes) are not rows, and the table ends at the first non-row.
tbl_names() {
  awk '/^###[ \t]+Overall Grade/ { s = 1; next }
    !s { next }
    /^#/ || (table && !/^[ \t]*\|/) { exit }
    /^[ \t]*\|/ { table = 1; split($0, f, "|"); c = f[2]; gsub(/[*`]/, "", c); gsub(/^[ \t]+|[ \t]+$/, "", c)
            if (c != "Criterion" && c !~ /^:?-+:?$/) print c }' "$1"
}
# def_of <program> — the REVIEW_CRITERIA of <program>, the single-quoted lines after its `=`.
def_of() { sed -n "/^REVIEW_CRITERIA='/,/'\$/p" "$1" | sed -e "1s/^REVIEW_CRITERIA='//" -e "\$s/'\$//"; }
# joined — stdin's lines joined by `, `, as the verb names them.
joined() { awk '{ printf "%s%s", (NR > 1 ? ", " : ""), $0 }'; }
TPL_NAMES="$(tbl_names "$ROOT/templates/review.md")"
DEF="$(def_of "$WORKER")"
[ -n "$DEF" ] || got="no REVIEW_CRITERIA read out of $WORKER"
[ "$DEF" = "$TPL_NAMES" ] || got="${got:+$got; }REVIEW_CRITERIA of bin/sdd-worker ('$(joined <<< "$DEF")') is not the rows of templates/review.md ('$(joined <<< "$TPL_NAMES")')"
mkdir -p "$BOX/crit"
grep -vxF '| Security | <A> | <…> |' "$ROOT/templates/review.md" > "$BOX/crit/less.md"
awk '{ print } /^\| \*\*Overall\*\* \|/ { print "| Accessibility | <A> | <…> |" }' "$ROOT/templates/review.md" > "$BOX/crit/more.md"
grep -vx 'Security' "$WORKER" > "$BOX/crit/sdd-worker"
{ [ "$(tbl_names "$BOX/crit/less.md")" = "$(grep -vx Security <<< "$TPL_NAMES")" ] && [ "$(tbl_names "$BOX/crit/less.md")" != "$DEF" ]; } \
  || got="${got:+$got; }control: the template with no Security row reads '$(tbl_names "$BOX/crit/less.md" | joined)'"
{ [ "$(tbl_names "$BOX/crit/more.md")" = "$TPL_NAMES"$'\nAccessibility' ] && [ "$(tbl_names "$BOX/crit/more.md")" != "$DEF" ]; } \
  || got="${got:+$got; }control: the template with a ninth row reads '$(tbl_names "$BOX/crit/more.md" | joined)'"
{ [ -n "$DEF" ] && [ "$(def_of "$BOX/crit/sdd-worker")" = "$(grep -vx Security <<< "$DEF")" ] \
    && [ "$(def_of "$BOX/crit/sdd-worker")" != "$TPL_NAMES" ]; } \
  || got="${got:+$got; }control: the program with no Security in its definition reads '$(def_of "$BOX/crit/sdd-worker" | joined)'"
ALL="$(joined <<< "$TPL_NAMES")"
OROW="| **Overall** | **A** | $RUN_RAT |"
{ grep -qxF -- "$SROW" "$R2F" && grep -qxF -- "$OROW" "$R2F"; } \
  || got="${got:+$got; }fixture: r2 lacks its Security row or its bold Overall row as the template writes them"
# crit_is <label> <rc> <left out | ready> <the table's criteria, joined> <awk program> [<line>] — r2
# rewritten by <awk program> (ENVIRON S is its Security row, O its Overall row, R the rationale of
# every row), its table witnessed, and <line> too when given (a row the world moved or rewrote, which
# the table's criteria alone do not show), committed, then pr-ready; appends to got unless it left
# <rc> and the one line naming <left out> (or `ready` and the landed head), whole.
crit_is() {
  local want t
  ready_reset
  S="$SROW" O="$OROW" R="$RUN_RAT" awk "$5" "$R2F" > "$R2F.new" && mv "$R2F.new" "$R2F"
  t="$(tbl_names "$R2F" | joined)"
  [ "$t" = "$4" ] || got="${got:+$got; }fixture $1: the table reads '$t', not '$4'"
  if [ -n "${6:-}" ] && ! grep -qxF -- "$6" "$R2F"; then got="${got:+$got; }fixture $1: the line '$6' did not land"; fi
  land criteria
  if ! t="$(GIT_OPTIONAL_LOCKS=0 gitc status --porcelain --untracked-files=all --ignored -- "$MD")" || [ -n "$t" ]; then
    got="${got:+$got; }fixture $1: the mission folder is not clean ($t)"
  fi
  if [ "$3" = ready ]; then want="ready $HEADNOW"
  else want="not-ready review: $R2F has no row for $3 under ### Overall Grade — every criterion must read A, and a partial review is not a review"
  fi
  PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
  { [ "$W_RC" = "$2" ] && [ "$W_OUT" = "$want" ]; } || got="${got:+$got; }$1: rc $W_RC '$W_OUT' (want rc $2 '$want')"
}
export GHFX="$BOX/ghfx/criteria"
crit_is good 0 ready "$ALL" '{ print }'
crit_is overall 1 "$(grep -vx Overall <<< "$TPL_NAMES" | joined)" Overall \
  'index($0, " | A | " ENVIRON["R"] " |") { next } { print }'
crit_is middle 1 Security "$(grep -vx Security <<< "$TPL_NAMES" | joined)" '$0 == ENVIRON["S"] { next } { print }'
crit_is twice 1 Security "$(sed 's/^Security$/Type Safety/' <<< "$TPL_NAMES" | joined)" \
  '$0 == ENVIRON["S"] { print "| Type Safety | A | " ENVIRON["R"] " |"; next } { print }'
crit_is last 1 Overall "$(grep -vx Overall <<< "$TPL_NAMES" | joined)" '$0 == ENVIRON["O"] { next } { print }'
crit_is prefix 1 'Code Quality (Zen)' "$(sed 's/^Code Quality (Zen)$/Code Quality/' <<< "$TPL_NAMES" | joined)" \
  '$0 == "| Code Quality (Zen) | A | " ENVIRON["R"] " |" { print "| Code Quality | A | " ENVIRON["R"] " |"; next } { print }'
crit_is after 1 Security "$(grep -vx Security <<< "$TPL_NAMES" | joined)" \
  '$0 == ENVIRON["S"] { next } { print } /^## / && done != 1 && seen { print ENVIRON["S"]; done = 1 } /^### Overall Grade/ { seen = 1 }' \
  "$SROW"
crit_is before 1 Security "$(grep -vx Security <<< "$TPL_NAMES" | joined)" \
  '$0 == ENVIRON["S"] { next } /^### Overall Grade/ { print ENVIRON["S"] } { print }' "$SROW"
crit_is quoted 1 "$(sed -n '/^Security$/,$p' <<< "$TPL_NAMES" | joined)" "$(sed '/^Security$/,$d' <<< "$TPL_NAMES" | joined)" \
  '$0 == ENVIRON["S"] { print "> " ENVIRON["S"]; next } { print }' "> $SROW"
crit_is code 0 ready "$ALL" '$0 == ENVIRON["S"] { print "| `Security` | A | " ENVIRON["R"] " |"; next } { print }' \
  "| \`Security\` | A | $RUN_RAT |"
crit_is extra 0 ready "$ALL, Accessibility" '{ print } $0 == ENVIRON["O"] { print "| Accessibility | A | " ENVIRON["R"] " |" }'
grep -qx '## .*' <<< "$(sed -n '/^### Overall Grade/,$p' "$ROOT/templates/review.md")" \
  || got="${got:+$got; }fixture: templates/review.md has no heading after its grade table, where the after world moves a row"
ready_reset
if [ -z "$got" ]; then
  pass 'criteria: a round that leaves out the row of a criterion fails review and names it, an A in every row present is not an A in every criterion'
else
  fail 'criteria: a round that leaves out the row of a criterion fails review and names it, an A in every row present is not an A in every criterion' \
    'REVIEW_CRITERIA equal to the rows of templates/review.md; not-ready naming the criteria left out for each world that leaves one out, ready for the eight rows, a code span and a ninth row' "$got"
fi
if [ -z "$review_world_failures$dirty_world_failures$range_world_failures$got" ]; then
  pass 'grade and ancestry failures have distinct witnesses'
fi

# Use one clone of the integrated fixture so the public commands read the same committed round.
# Keep its path plain to isolate grade parsing from the runner's round discovery.
grade_boundary_probe() (
  git clone -q -- "$RR" "$BOX_ROOT/grade-parity" || { printf 'cannot clone the ready fixture'; exit 1; }
  RR="$BOX_ROOT/grade-parity"
  RR_REAL="$RR"
  MD="$RR/$H/20990300-ready"
  R2F="$MD/40-review-r2.md"
  got=""
  boundary_is() { # <case> <missing names or empty> <awk over the complete round>
    local label="$1" missing="$2" why want rc verdict dirty
    ready_reset
    awk "$3" "$R2F" > "$BOX/grade-round" && cp "$BOX/grade-round" "$R2F"
    land grade-boundary
    if ! dirty="$(GIT_OPTIONAL_LOCKS=0 gitc status --porcelain --untracked-files=all --ignored -- "$MD")" || [ -n "$dirty" ]; then
      got="${got:+$got; }$label: fixture is not clean ($dirty)"
    fi
    if [ -z "$missing" ]; then
      rc=0; want="ready $HEADNOW"
      verdict=' Grade A on every criterion,'
    else
      rc=1; want="not-ready review: $R2F has no row for $missing under ### Overall Grade — every criterion must read A, and a partial review is not a review"
      verdict=": has no row for $missing under ### Overall Grade"
    fi
    GHFX="$BOX/ghfx/grade-boundary" PATH="$BOX/stub-ready:$PATH" worker pr-ready "$MD" "$PRN"
    [ "$W_RC" = "$rc" ] && [ "$W_OUT" = "$want" ] || got="${got:+$got; }$label worker: rc $W_RC, $W_OUT"
    why="$(CDPATH='' cd "$RR" && PROJECT_NAME=fixture DEFAULT_BRANCH=main GHFX="$BOX/ghfx/grade-boundary" "$ROOT/bin/sdd" why 20990300-ready REVIEW 2>&1)"
    [[ "$why" == "REVIEW: 40-review-r2.md$verdict"* ]] || got="${got:+$got; }$label runner: $why"
  }
  [ "$(def_of "$ROOT/bin/sdd")" = "$TPL_NAMES" ] || got="REVIEW_CRITERIA of bin/sdd does not match templates/review.md"
  boundary_is complete '' '{ print }'
  boundary_is prelude '' '{ print } /^### Overall Grade/ { print "\nGrades follow.\n" }'
  boundary_is eof '' '/^\| \*\*Overall\*\*/ { print; exit } { print }'
  for boundary in '' 'Notes from the review.' '## Notes from the review.'; do
    BOUNDARY="$boundary" boundary_is "after ${boundary:-blank}" '' \
      '{ print } /^\| \*\*Overall\*\*/ { print ENVIRON["BOUNDARY"]; print "| Notes | B | clean |" }'
    BOUNDARY="$boundary" boundary_is "rationale after ${boundary:-blank}" '' \
      '{ print } /^\| \*\*Overall\*\*/ { print ENVIRON["BOUNDARY"]; print "| Notes | A | |" }'
  done
  while IFS= read -r criterion; do
    CRITERION="$criterion" boundary_is "without $criterion" "$criterion" \
      '/^\|/ { split($0, f, "|"); c = f[2]; gsub(/[*`]/, "", c); gsub(/^[ \t]+|[ \t]+$/, "", c)
                if (c == ENVIRON["CRITERION"]) next } { print }'
  done <<< "$TPL_NAMES"
  boundary_is 'only Overall' "$(grep -vx Overall <<< "$TPL_NAMES" | joined)" \
    '/^\|/ && / \| A \| / { next } { print }'
  boundary_is 'interrupted table' "$(sed -n '/^Performance$/,$p' <<< "$TPL_NAMES" | joined)" \
    '{ print } /^\| Security \|/ { print "" }'
  boundary_is 'duplicate Type Safety' Security \
    '{ sub(/^\| Security \|/, "| Type Safety |"); print }'
  boundary_is 'marked criterion and aligned separator' '' \
    '{ sub(/^\| Security \| A \|/, "   | `Security` | `A` |"); sub(/^\|-+\|-+\|-+\|$/, "|:---|:---:|---:|"); print }'
  printf '%s' "$got"
)
if grade_result="$(grade_boundary_probe)" && [ -z "$grade_result" ]; then
  pass 'grade table boundaries and required criteria agree'
else
  fail 'grade table boundaries and required criteria agree' \
    'the complete table passes both readers, and both name each required row that is absent' "$grade_result"
fi

# --- R62: a merged mission whose worktree was removed -------------------------------------------
# A mission runs in a linked worktree of its own, and its folder reaches the campaign's checkout
# only when that checkout takes the base in: the kit's checkout stays behind the base by rule while
# a run is alive, and the owner removes a merged worktree in the cleanup. In between the set found
# the mission nowhere, and next answered `plan L1` over a lot merged and budget forgot its spend,
# rc 0 both (achado #2 of the review r6). The set reads the base too: the tree of the upstream of
# the campaign's checkout, through git. One repo with a bare origin, its main tracking origin/main,
# the campaign g-gone in its checkout (L1 and L2, signed at pr, mission cap 40, campaign cap 200),
# L1's mission approved on gone-l1 in a linked worktree, its pull request merged and US$ 85 spent.
# Beside it, committed with it, three folders a looser reader of the base would count, each with
# spend of its own: a mission of g-gone one level deeper (archive/…), a folder of g-gone whose file
# is a README.md and not a 00-missao.md, and a mission of another campaign; and a folder of no
# campaign whose name carries a backslash, which a read that is not raw turns into a path git
# does not have. Another branch tracks origin/stale, the base as it was before any mission, so the
# upstream read is the checked-out branch's and no other's. Budget, level, `allows run` on L1
# and next are asked from the cwd of another repo, whose main tracks nothing, and gh answers only
# from the checkout:
#   flight   the worktree alive, the base without the mission: the answer of today
#   both     gone-l1 pushed to origin's main: the mission on disk and in the base, counted once
#   gone     the worktree removed, the checkout behind origin/main: the same answer, never plan L1
#            and never US$ 0.00; the copies of the base and of the terms go when each verb exits
#   dotted   HANDOFF_DIR written `./docs/handoffs/`, which load_config normalises: the same
#   noref    origin/main deleted under a main that still tracks it: the four stop with rc 1 naming
#            the upstream, and allows asks; fetched again, the answer comes back
#   refs     a git whose for-each-ref fails before printing: the four stop naming the call
#   tree     a git whose ls-tree prints the list and then fails: the four stop naming the call
#   show     a git whose show prints the file and then fails: the four stop naming the call
#   notmp    no TMPDIR: budget and next stop, naming where the copy of the base was asked for
#   pulled   the checkout fast-forwarded to origin/main: the mission in the checkout and in the
#            base, counted once
#   plan     L2's mission merged into the base with its aprovacao: empty and no pull request, the
#            checkout behind again: next asks approve naming the base's copy as `<upstream>:<path>`,
#            never the temporary copy it read, and budget counts it as a second mission
got=""
GO="$BOX/gone-origin.git"
GN="$BOX/gone"
M1=20990901-g-l1
M2=20990902-g-l2
gn() { git -C "$GN" -c user.name=fixture -c user.email=fixture@example.com "$@"; }
gconf=$'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"'
mkdir -p "$GN/.sdd" "$GN/docs/campaigns" "$BOX/gone-tmp"
git init -q --bare -b main "$GO"
git init -q -b main "$GN"
printf '%s\n' "$gconf" > "$GN/.sdd/config.sh"
gn add .sdd/config.sh
gn commit -q -m z0
gn remote add origin "$GO"
gn push -q -u origin main 2> /dev/null || got="fixture: main was not pushed to the bare origin"
GNT="$(git -C "$GN" rev-parse --show-toplevel)"
UP=refs/remotes/origin/main
gn push -q origin main:stale 2> /dev/null || got="${got:+$got; }fixture: origin/stale was not pushed"
gn branch -q --track a-stale refs/remotes/origin/stale > /dev/null 2>&1 || got="${got:+$got; }fixture: a-stale was not created"
[ "$(git -C "$GN" for-each-ref --format='%(upstream)' refs/heads/a-stale)" = refs/remotes/origin/stale ] \
  || got="${got:+$got; }fixture: a-stale does not track origin/stale"
[ "$(git -C "$GN" for-each-ref --format='%(upstream)' refs/heads/main)" = "$UP" ] \
  || got="${got:+$got; }fixture: main does not track $UP"
[ -z "$(git -C "$REPO" for-each-ref --format='%(upstream)' refs/heads/)" ] \
  || got="${got:+$got; }fixture: a branch of the fixture repo tracks an upstream"
d="$(campaign g-gone pr "$FAR" 40 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-'
sign "$d"
cp -a "$d" "$GN/docs/campaigns/"
d="$GN/docs/campaigns/g-gone"
# The mission allows is asked about (R68) lives outside every checkout, so the worlds that remove
# the worktree of L1 still have it to ask about.
GM="$(act_mission "$d" L1)"
gn worktree add -q -b gone-l1 "$GN-l1" > /dev/null 2>&1 || got="${got:+$got; }fixture: the worktree of L1 was not created"
lot_mission "$GN-l1" "$M1" g-gone L1 gone-l1 humano-2099-01-01
lot_mission "$GN-l1" archive/20990903-g-deep g-gone L2 gone-deep humano-2099-01-01
lot_mission "$GN-l1" 20990904-g-notes g-gone L2 gone-notes humano-2099-01-01
mv "$GN-l1/$H/20990904-g-notes/00-missao.md" "$GN-l1/$H/20990904-g-notes/README.md"
lot_mission "$GN-l1" 20990905-g-other g-elsewhere L2 gone-other humano-2099-01-01
mkdir -p "$GN-l1/$H/"'20990906-g-a\b'
cp "$ROOT/templates/missao.md" "$GN-l1/$H/"'20990906-g-a\b/00-missao.md'
git -C "$GN-l1" add -A "$H"
git -C "$GN-l1" -c user.name=fixture -c user.email=fixture@example.com commit -q -m l1
prs gone-l1 '[{"number":90,"state":"MERGED"}]'
{ spent "$M1" session 85 "$GNT"; spent 20990903-g-deep session 7 "$GNT"; spent 20990904-g-notes session 3 "$GNT"
  spent 20990905-g-other session 11 "$GNT"; } >> "$SDD_STATE_DIR/autonomy-log.jsonl"
mkdir -p "$BOX/stub-gone"
{ printf '#!/usr/bin/env bash\nroot=%q\n' "$(CDPATH='' cd "$GN" && pwd -P)"; tail -n +3 "$BOX/stub/gh"; } > "$BOX/stub-gone/gh"
chmod +x "$BOX/stub-gone/gh"
# A git first on the PATH that runs the real one, but for the call SDD_GIT_SHIM names: refs fails
# for-each-ref before printing (rc 128), tree and show run ls-tree and show and then fail (rc 1).
# The subcommand is matched as a word of the call wherever it stands, with or without a -C before it.
mkdir -p "$BOX/gitshim-gone"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$REAL_GIT"
  cat <<'SHIM'
case "${SDD_GIT_SHIM:-}| $* " in
  "refs|"*" for-each-ref "*) echo 'fatal: the shim refuses for-each-ref' >&2; exit 128 ;;
  "tree|"*" ls-tree "* | "show|"*" show "*) "$real" "$@"; exit 1 ;;
esac
exec "$real" "$@"
SHIM
} > "$BOX/gitshim-gone/git"
chmod +x "$BOX/gitshim-gone/git"
# gone_ask <dir> — budget, level, `allows run` on L1 and next asked of <dir> from the cwd of the
# fixture repo, whose main tracks nothing, next under the gh stub of GN; PUBLISHES GONE, one
# `<verb>: rc <rc> '<stdout>'` line per verb. Called, never substituted: under `$( )` the global
# would die with the subshell.
gone_ask() {
  local v
  GONE=""
  for v in budget level allows next; do
    case "$v" in
      budget) LC_ALL="$NUM_POISON" W_CWD="$REPO" worker budget "$1" ;;
      allows) W_CWD="$REPO" worker allows "$1" run --mission "$GM" ;;
      *) PATH="$BOX/stub-gone:$PATH" W_CWD="$REPO" worker "$v" "$1" ;;
    esac
    GONE+="$v: rc $W_RC '$W_OUT'"$'\n'
  done
}
# gone_stop <why> — the four answers of a set that does not read, for <why>.
gone_stop() {
  printf "budget: rc 1 'no spend — %s'\nlevel: rc 1 'level assisted — unread: %s'\n" "$1" "$1"
  printf "allows: rc 1 'ask run needs pr, effective assisted — unread: %s'\nnext: rc 1 'stop - - — unread: %s'\n" "$1" "$1"
}
# gone_is <label> <want> — appends to got unless GONE is <want>, whole.
gone_is() { [ "$GONE" = "$2" ] || got="${got:+$got; }$1: '${GONE//$'\n'/ / }' (want '${2//$'\n'/ / }')"; }
want="budget: rc 0 'campaign US\$ 85.00 of 200.00 — 1 mission(s); mission cap US\$ 40'
level: rc 0 'level pr — signed until $FAR'
allows: rc 0 'allowed run at pr'
next: rc 0 'plan L2 - — no mission of campaign g-gone declares lot: L2'
"
gone_ask "$d"; gone_is flight "$want"
git -C "$GN-l1" push -q origin HEAD:main 2> /dev/null || got="${got:+$got; }fixture: gone-l1 was not pushed to origin's main"
git -C "$GN" cat-file -e "$UP:$H/$M1/00-missao.md" 2> /dev/null || got="${got:+$got; }fixture: the base does not carry $M1"
if git -C "$GN" cat-file -e "HEAD:$H/$M1/00-missao.md" 2> /dev/null; then got="${got:+$got; }fixture: the checkout is not behind the base"; fi
gone_ask "$d"; gone_is both "$want"
gn worktree remove "$GN-l1" || got="${got:+$got; }fixture: the worktree of L1 was not removed"
{ [ ! -e "$GN-l1" ] && [ ! -e "$GN/$H/$M1" ]; } || got="${got:+$got; }fixture: $M1 is still on disk"
TMPDIR="$BOX/gone-tmp" gone_ask "$d"; gone_is gone "$want"
[ -z "$(ls -A "$BOX/gone-tmp")" ] || got="${got:+$got; }gone: the copies were left under TMPDIR: $(ls -A "$BOX/gone-tmp")"
printf 'HANDOFF_DIR="./docs/handoffs/"\nON_ESCALATION_CMD="true"\n' > "$GN/.sdd/config.sh"
gone_ask "$d"; gone_is dotted "$want"
printf '%s\n' "$gconf" > "$GN/.sdd/config.sh"
gn update-ref -d "$UP"
[ "$(git -C "$GN" for-each-ref --format='%(upstream)' refs/heads/main)" = "$UP" ] \
  || got="${got:+$got; }fixture noref: main no longer tracks $UP"
gone_ask "$d"; gone_is noref "$(gone_stop "the upstream $UP of $GNT does not read: git ls-tree $UP failed (rc 128)")"$'\n'
gn fetch -q origin
gone_ask "$d"; gone_is fetched "$want"
PATH="$BOX/gitshim-gone:$PATH" SDD_GIT_SHIM=refs gone_ask "$d"
gone_is refs "$(gone_stop "the upstream of $GNT does not read: git for-each-ref failed (rc 128)")"$'\n'
PATH="$BOX/gitshim-gone:$PATH" SDD_GIT_SHIM=tree gone_ask "$d"
gone_is tree "$(gone_stop "the upstream $UP of $GNT does not read: git ls-tree $UP failed (rc 1)")"$'\n'
PATH="$BOX/gitshim-gone:$PATH" SDD_GIT_SHIM=show gone_ask "$d"
gone_is show "$(gone_stop "the upstream $UP of $GNT does not read: git show $UP:$H/$M1/00-missao.md failed (rc 1)")"$'\n'
PATH="$BOX/gitshim-gone:$PATH" SDD_GIT_SHIM=pass gone_ask "$d"; gone_is pass "$want"
why="no copy of the upstream $UP of $GNT could be made under $BOX/no-such-tmp"
TMPDIR="$BOX/no-such-tmp" LC_ALL="$NUM_POISON" W_CWD="$REPO" worker budget "$d"
{ [ "$W_RC" = 1 ] && [ "$W_OUT" = "no spend — $why" ]; } || got="${got:+$got; }notmp: budget rc $W_RC '$W_OUT' (want rc 1 'no spend — $why')"
TMPDIR="$BOX/no-such-tmp" PATH="$BOX/stub-gone:$PATH" W_CWD="$REPO" worker next "$d"
{ [ "$W_RC" = 1 ] && [ "$W_OUT" = "stop - - — unread: $why" ]; } || got="${got:+$got; }notmp: next rc $W_RC '$W_OUT' (want rc 1 'stop - - — unread: $why')"
gn merge -q --ff-only "$UP" || got="${got:+$got; }fixture: the checkout was not fast-forwarded"
[ -f "$GN/$H/$M1/00-missao.md" ] || got="${got:+$got; }fixture pulled: $M1 is not in the checkout"
gone_ask "$d"; gone_is pulled "$want"
gn worktree add -q -b gone-l2 "$GN-l2" "$UP" > /dev/null 2>&1 || got="${got:+$got; }fixture: the worktree of L2 was not created"
lot_mission "$GN-l2" "$M2" g-gone L2 gone-l2 -
git -C "$GN-l2" add -A "$H"
git -C "$GN-l2" -c user.name=fixture -c user.email=fixture@example.com commit -q -m l2
git -C "$GN-l2" push -q origin HEAD:main 2> /dev/null || got="${got:+$got; }fixture: gone-l2 was not pushed to origin's main"
gn worktree remove "$GN-l2" || got="${got:+$got; }fixture: the worktree of L2 was not removed"
[ ! -e "$GN/$H/$M2" ] || got="${got:+$got; }fixture plan: $M2 is on disk"
gone_ask "$d"
gone_is plan "budget: rc 0 'campaign US\$ 85.00 of 200.00 — 2 mission(s); mission cap US\$ 40'
level: rc 0 'level pr — signed until $FAR'
allows: rc 0 'allowed run at pr'
next: rc 0 'approve L2 $M2 — not approved: $UP:$H/$M2/00-missao.md has aprovacao: '''
"
if [ -z "$got" ]; then
  pass "gone: a merged mission whose worktree was removed is found in the base, counted once, and a base that does not read stops budget, level and next"
else
  fail "gone: a merged mission whose worktree was removed is found in the base, counted once, and a base that does not read stops budget, level and next" \
    "the answer with the worktree alive in every world that keeps the mission somewhere, the four stops naming the upstream or the call, approve naming the base's copy" "$got"
fi

# --- R63 to R66: the rc 2 of the kit, the reused branch name, what pr-ready does not read, the cut -
# Four families of prose and of declared limits (achados #4 and #5 of the review r6, decisions 1 and
# 4 of the owner on it). What they read lives in the command, in docs/worker.md and in the
# comments of bin/sdd-worker, and no mutant of the catalogue reaches the first two, so each checker
# carries its own negative control, like `command:` and `docs:`: it runs on the files, where it has
# to miss nothing, and on a copy of the files with one of them edited, where it has to name exactly
# what the edit took out. Each checker prints one item per line. The fourth file is R67's: the
# ceiling's rule is written in the delegation's template too, and the copy carries it for that family.
R13_FILES=(commands/sdd-worker.md docs/worker.md bin/sdd-worker templates/delegation.md)
W13=bin/sdd-worker

# squeeze — stdin's lines as one line, every run of blanks one space: a phrase wrapped across two
# lines is read as written.
squeeze() { awk '{ s = s " " $0 } END { gsub(/[ \t]+/, " ", s); print s }'; }
# para_of <text> <lead> — the paragraph of <text> whose first line starts with <lead>, squeezed; a
# blank line ends it, and only the first such paragraph is read.
para_of() { awk -v p="$2" '!on && index($0, p) == 1 { on = 1 } on && !NF { exit } on' <<< "$1" | squeeze; }
# act_of <file> <act> — the lines under `### `<act>``, up to the next heading.
act_of() { awk -v h="### \`$2\`" '$0 == h { on = 1; next } on && /^#/ { exit } on' "$1" 2>/dev/null; }
# comment_of <file> <function> — the comment lines right above `<function>() {`, `#` taken off,
# squeezed; a line that is not a comment ends the block above it.
comment_of() {
  awk -v f="$2() {" '/^#/ { c = c " " substr($0, 2); next } $0 == f { print c; exit } { c = "" }' "$1" 2>/dev/null | squeeze
}

# tree_control <label> <checker> <want> <file> <sed script> — runs <checker> on a copy of R13_FILES
# in which <file> alone was edited by <sed script>; appends to got unless it printed exactly <want>.
# A sed that stops matching leaves a copy that misses nothing, which is not <want>: red.
tree_control() {
  local f out copy="$BOX/r13-copy"
  rm -rf "$copy"
  for f in "${R13_FILES[@]}"; do
    mkdir -p "$(dirname "$copy/$f")" && cp "$ROOT/$f" "$copy/$f" 2>/dev/null
  done
  sed -i "$5" "$copy/$4" 2>/dev/null
  out="$("$2" "$copy")"
  [ "$out" = "$3" ] || got="${got:+$got; }$1: printed '${out//$'\n'/, }' (want '${3//$'\n'/, }')"
}
# tree_primitive <checker> <item> <file> <sed script> — the primitive under every control of a
# family, against an answer known wrong: told to want <item> from a copy whose edit makes <checker>
# print <item> AND one more item after it, tree_control() has to append — so a comparison that
# only asks for <item> among the lines, at their start or for any output at all passes nothing.
# Run inside every family, so each line stands on its own.
tree_primitive() {
  local saved="$got"
  tree_control 'the primitive' "$1" "$2" "$3" "$4"
  [ "$got" != "$saved" ] || saved="${saved:+$saved; }tree_control() let a copy printing another item pass as '$2'"
  got="$saved"
}

# --- R63: the rc 2 of a mission of the kit goes to pr, as the rc 0 does --------------------------
STAMP_ROW='| `run` of a mission of the kit, rc 2, the pull request open and only the stamp missing | `pr` |'
# stamp_missing <root> — `stamp: row` (the row is not in `## The transitions` exactly once, by its
# first two cells), `stamp: resume` (the journal's paragraph of a new session does not read the rc 2
# as a pr still to do), `stamp: run` (the run act's paragraph of the rc does not name it),
# `stamp: kit` (`## A mission of the kit` does not send it to pr) and `stamp: guide` (the
# worker's section of docs/worker.md does not read it as an rc 0).
stamp_missing() {
  local c="$1/commands/sdd-worker.md" s
  s="$(section "$c" 'The transitions' 2>/dev/null)"
  [ "$(awk -v p="$STAMP_ROW" 'index($0, p) == 1' <<< "$s" | grep -c .)" = 1 ] || printf 'stamp: row\n'
  grep -qF 'rc 2 for a mission of the kit with only the stamp missing' <<< "$(para_of "$s" 'A new session finds')" \
    || printf 'stamp: resume\n'
  grep -qF 'the rc 2 of a mission of the kit with the pull request open' \
    <<< "$(para_of "$(act_of "$c" run)" 'Wait on that PID')" || printf 'stamp: run\n'
  grep -qF 'That rc 2 goes to `pr` as an rc 0 does' <<< "$(section "$c" 'A mission of the kit' 2>/dev/null | squeeze)" \
    || printf 'stamp: kit\n'
  grep -qF 'which the worker reads as it reads an rc 0' \
    <<< "$(section "$1/docs/worker.md" 'The worker' 2>/dev/null | squeeze)" || printf 'stamp: guide\n'
}
got=""
m="$(stamp_missing "$ROOT")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
C13=commands/sdd-worker.md
tree_control 'no row' stamp_missing 'stamp: row' "$C13" '/^| `run` of a mission of the kit, rc 2,/d'
tree_control 'row twice' stamp_missing 'stamp: row' "$C13" '/^| `run` of a mission of the kit, rc 2,/ p'
tree_control 'row names review' stamp_missing 'stamp: row' "$C13" \
  's/^\(| `run` of a mission of the kit, rc 2, [^|]* | \)`pr` |/\1`review` |/'
tree_control 'row after the section' stamp_missing 'stamp: row' "$C13" \
  '/^| `run` of a mission of the kit, rc 2,/ { h; d }
$G'
tree_control 'resume reads rc 0 alone' stamp_missing 'stamp: resume' "$C13" \
  's/^rc 2 for a mission of the kit with only the stamp missing, /rc 0 /'
tree_control 'resume clause in another paragraph' stamp_missing 'stamp: resume' "$C13" \
  's/^rc 2 for a mission of the kit with only the stamp missing/\n&/'
tree_control 'run act forgets the kit' stamp_missing 'stamp: run' "$C13" \
  's/the rc 2 of a mission of the kit with the pull request open/an rc 2/'
tree_control 'run clause only in another paragraph' stamp_missing 'stamp: run' "$C13" \
  's/^names, except the rc 2 of a mission of the kit/names.\n\nExcept the rc 2 of a mission of the kit/'
tree_control 'kit reads ready for review' stamp_missing 'stamp: kit' "$C13" \
  's/That rc 2 goes to `pr` as an rc 0 does/Read that rc 2 as "ready for review"/'
tree_control 'kit sentence only in another section' stamp_missing 'stamp: kit' "$C13" \
  's/That rc 2 goes to `pr` as an rc 0 does/That rc 2 waits/
/^## The transitions$/i\
That rc 2 goes to `pr` as an rc 0 does.\
'
tree_control 'guide reads ready for review' stamp_missing 'stamp: guide' docs/worker.md \
  's/^  worker reads as it reads an rc 0:/  worker reads as "ready for review":/'
tree_control 'guide sentence only before the section' stamp_missing 'stamp: guide' docs/worker.md \
  's/^  worker reads as it reads an rc 0:/  worker reads as "ready for review":/
/^## The worker$/i\
which the worker reads as it reads an rc 0'
tree_control 'row quoted' stamp_missing 'stamp: row' "$C13" 's/^| `run` of a mission of the kit, rc 2,/> &/'
tree_primitive stamp_missing 'stamp: row' "$C13" '/^| `run` of a mission of the kit, rc 2,/d
s/That rc 2 goes to `pr` as an rc 0 does/That rc 2 waits/'
if [ -z "$got" ]; then
  pass 'stamp: the rc 2 of a mission of the kit, its pull request open and only the stamp missing, goes to pr as the rc 0 does — in the transitions, the journal, the run act, the kit section and docs/worker.md'
else
  fail 'stamp: the rc 2 of a mission of the kit, its pull request open and only the stamp missing, goes to pr as the rc 0 does — in the transitions, the journal, the run act, the kit section and docs/worker.md' \
    'each phrase in its section, the row once, and each sabotaged copy naming what it lost' "$got"
fi

# --- R64: a merged pull request of an earlier use of the branch name -----------------------------
REUSE_LIMIT='a merged pull request of an earlier use of the same branch name makes the lot done'
REUSE_MEASURE='(^|[^0-9])0 of [0-9]+ merged pull requests'
# reuse_missing <root> — `reuse: <where> limit` and `reuse: <where> measure`, where is cmd_next (the
# comment right above it in bin/sdd-worker) or guide (the paragraph of `next` in docs/worker.md).
reuse_missing() {
  local c p
  c="$(comment_of "$1/bin/sdd-worker" cmd_next)"
  p="$(para_of "$(section "$1/docs/worker.md" 'The worker' 2>/dev/null)" '**`next`** walks the lots')"
  grep -qF "$REUSE_LIMIT" <<< "$c" || printf 'reuse: cmd_next limit\n'
  grep -qE "$REUSE_MEASURE" <<< "$c" || printf 'reuse: cmd_next measure\n'
  grep -qF "$REUSE_LIMIT" <<< "$p" || printf 'reuse: guide limit\n'
  grep -qE "$REUSE_MEASURE" <<< "$p" || printf 'reuse: guide measure\n'
}
got=""
m="$(reuse_missing "$ROOT")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
tree_control 'comment: limit line deleted' reuse_missing 'reuse: cmd_next limit' bin/sdd-worker \
  '/^# a merged pull request of an earlier use of the same branch name makes the lot done/d'
tree_control 'comment: no measure' reuse_missing 'reuse: cmd_next measure' bin/sdd-worker \
  '/^cmd_next() {$/,$ !s/0 of \([0-9]*\) merged pull requests/none of the \1 merged pull requests/'
tree_control 'comment: limit cut off by a blank line' reuse_missing $'reuse: cmd_next limit\nreuse: cmd_next measure' bin/sdd-worker \
  '/^# a head name with another of its [0-9]* pull requests/ s/$/\n/'
tree_control 'comment: limit only above pr_states' reuse_missing 'reuse: cmd_next limit' bin/sdd-worker \
  '/^# a merged pull request of an earlier use of the same branch name makes the lot done/d
/^# pr_states <root> <branch>/i\
# a merged pull request of an earlier use of the same branch name makes the lot done'
tree_control 'guide: no limit' reuse_missing 'reuse: guide limit' docs/worker.md \
  's/a merged pull request of an earlier use of the same branch name makes the lot done/a pull request may be read twice/'
tree_control 'guide: no measure' reuse_missing 'reuse: guide measure' docs/worker.md \
  's/0 of \([0-9]*\) merged pull requests/none of the \1 merged pull requests/'
tree_control 'guide: limit in a paragraph of its own' reuse_missing $'reuse: guide limit\nreuse: guide measure' docs/worker.md \
  's/ Declared limit: `--head` matches/\n\n&/'
tree_control 'guide: the measure is not zero' reuse_missing 'reuse: guide measure' docs/worker.md \
  's/ 0 of \([0-9]*\) merged pull requests/ 160 of \1 merged pull requests/'
tree_primitive reuse_missing 'reuse: guide limit' docs/worker.md \
  's/a merged pull request of an earlier use of the same branch name makes the lot done/a pull request may be read twice/
s/0 of \([0-9]*\) merged pull requests/none of the \1 merged pull requests/'
if [ -z "$got" ]; then
  pass 'reuse: cmd_next and docs/worker.md declare that a merged pull request of an earlier use of the branch name makes the lot done, with the measure'
else
  fail 'reuse: cmd_next and docs/worker.md declare that a merged pull request of an earlier use of the branch name makes the lot done, with the measure' \
    'the limit and its measure in the comment above cmd_next and in the paragraph of next, and each sabotaged copy naming what it lost' "$got"
fi

# --- R66: the worktree of a target's mission is cut in the plan act ------------------------------
# cut_missing <root> — what the plan and approve acts of the command do not write: `cut: target`
# (the session cuts the worktree before /sdd-plan in a target), `cut: add` (the `git worktree add`
# with the mission's worktree and a provisional branch), `cut: branch` (the rename to the mission's
# branch), `cut: kit` (in the kit /sdd-plan cuts it), `cut: approve` (sdd approve runs there).
cut_missing() {
  local c="$1/commands/sdd-worker.md" p a
  p="$(act_of "$c" plan | squeeze)"
  a="$(act_of "$c" approve | squeeze)"
  grep -qF 'In a target, the session cuts it before `/sdd-plan`' <<< "$p" || printf 'cut: target\n'
  { grep -qF '`git worktree add <mission-worktree> ' <<< "$p" && grep -qF ' -b <provisional> ' <<< "$p"; } \
    || printf 'cut: add\n'
  grep -qF '`git -C <mission-worktree> branch -m <provisional> <branch>`' <<< "$p" || printf 'cut: branch\n'
  grep -qF 'In the kit, `/sdd-plan` cuts it' <<< "$p" || printf 'cut: kit\n'
  grep -qF "sdd approve <mission>\` in the mission's worktree" <<< "$a" || printf 'cut: approve\n'
}
got=""
m="$(cut_missing "$ROOT")"
[ -z "$m" ] || got="missing: ${m//$'\n'/, }"
tree_control 'no target cut' cut_missing 'cut: target' "$C13" 's/In a target, the session cuts$/In a target, the owner cuts/'
tree_control 'no worktree add' cut_missing 'cut: add' "$C13" 's/`git worktree add <mission-worktree> /`git checkout /'
tree_control 'add with no branch' cut_missing 'cut: add' "$C13" 's/ -b <provisional> origin/ origin/'
tree_control 'no rename' cut_missing 'cut: branch' "$C13" 's/^`git -C <mission-worktree> branch -m <provisional> <branch>`\./the branch it names./'
tree_control 'no kit' cut_missing 'cut: kit' "$C13" 's/ In the kit,$/ In the kit too,/'
tree_control 'approve anywhere' cut_missing 'cut: approve' "$C13" "s/sdd approve <mission>\` in the mission's worktree/sdd approve <mission>\`/"
tree_control 'the cut under another act' cut_missing $'cut: target\ncut: add\ncut: branch\ncut: kit' "$C13" \
  's/^The mission runs in a worktree of its own/### `note`\n\n&/'
tree_control 'approve sentence only in plan' cut_missing 'cut: approve' "$C13" \
  "s/sdd approve <mission>\` in the mission's worktree/sdd approve <mission>\`/
s/^The mission runs in a worktree of its own/Run \`sdd approve <mission>\` in the mission's worktree. &/"
tree_primitive cut_missing 'cut: add' "$C13" 's/`git worktree add <mission-worktree> /`git checkout /
s/^`git -C <mission-worktree> branch -m <provisional> <branch>`\./the branch it names./'
if [ -z "$got" ]; then
  pass 'cut: in a target the session cuts the mission worktree before /sdd-plan, the git worktree add and the rename written, in the kit /sdd-plan cuts it, and sdd approve runs there'
else
  fail 'cut: in a target the session cuts the mission worktree before /sdd-plan, the git worktree add and the rename written, in the kit /sdd-plan cuts it, and sdd approve runs there' \
    'each phrase in its act, and each sabotaged copy naming what it lost' "$got"
fi

# --- R67: the campaign ceiling is a hard limit ---------------------------------------------------
# budget read the ceiling between acts, and a run opened below it could pass it by up to a mission
# cap: `campaign US$ 190.50 of 200.00 … mission cap US$ 40`, rc 0 (achado #3 of the review r6).
# Decision 2 of the owner: budget stops when what is left of the ceiling, in cents, is below the
# signed mission cap. One mission of ce-room spent 190.50, the r6's world; two of ce-cents 0.10 and
# 0.20, a binary 0.30000000000000004; two of ce-seven 0.10 and 0.70, a binary 0.7999999999999999;
# ce-sub has none. Each world is a delegation of one of them in a directory of its own named after
# the campaign (R35), as <world>|<campaign>|<mission cap>|<campaign cap>|<rc>|<line>|<spent>|
# <ceiling>|<x>: a <line> of `room` wants the no room line with <x> left, `campaign` the campaign
# line with <x> missions, each written HERE and compared whole.
#   below, short   9.50 and 39.99 left under a cap of 40: rc 1
#   equal          40.00 left: rc 0, the run may spend up to its cap and the campaign end at its
#                  ceiling exactly
#   reached        a spend at the ceiling is the campaign line, rc 1, never `no room`
#   frac-*         a cap of 12.5 against 12.49 left (rc 1) and 12.50 (rc 0): no cap cut to 12
#   binary, -short 1.10 left exactly by 1.40 less 0.10 + 0.20, which binary floats put below 1.10
#                  (rc 0), and 1.09 (rc 1); 1.10 * 100 is 110.00000000000001, so a cap made cents by
#                  a product stops the first, and so does one rounded up from that product
#   trail          a cap of 1.100 is the 110 cents of 1.10: a zero after the cents rounds nothing up
#   seven          0.10 + 0.70 leaving exactly a cap of 40 under 40.80: rc 0
#   sub, sub-fits, cent  a cap with a fraction of a cent rounds up: 0.014 against one cent left
#                  (rc 1: rounded, or by %.2f, it is one cent and holds), 0.011 against two and 0.01
#                  against one (rc 0: a cap of whole cents is not lifted a cent)
# A last world is a repo of its own whose .sdd/config.sh sets BUDGET_MISSION_USD=12.5 under a signed
# 40, with 20.00 left: the cap the runner applies there fits, and budget stops all the same, since
# the comparison is with the signed cap.
got=""
mission "$REPO" "$H" 20991101-ce-room ce-room
mission "$REPO" "$H" 20991102-ce-a ce-cents
mission "$REPO" "$H" 20991103-ce-b ce-cents
mission "$REPO" "$H" 20991104-ce-c ce-seven
mission "$REPO" "$H" 20991105-ce-d ce-seven
{ spent 20991101-ce-room session 190.5
  spent 20991102-ce-a session 0.1; spent 20991103-ce-b close 0.2
  spent 20991104-ce-c session 0.1; spent 20991105-ce-d close 0.7; } >> "$BOX/state/autonomy-log.jsonl"
jq -en '1.4 - (0.1 + 0.2) < 1.1 and 1.1 * 100 > 110' > /dev/null \
  || got="fixture: this jq does not put 1.40 - (0.10 + 0.20) below 1.10, nor 1.10 * 100 above 110"
# room_line <spent> <ceiling> <left> <cap> and camp_line <spent> <ceiling> <missions> <cap> — the two
# answers of budget, written HERE.
room_line() {
  printf 'no room — campaign US$ %s of %s leaves US$ %s, below the mission cap US$ %s a run may spend;' "$@"
  printf ' sign a higher budget_campaign_usd, or a budget_mission_usd of at most %s' "$3"
}
camp_line() { printf 'campaign US$ %s of %s — %s mission(s); mission cap US$ %s' "$@"; }
for w in 'below|ce-room|40|200|1|room|190.50|200.00|9.50' 'short|ce-room|40|230.49|1|room|190.50|230.49|39.99' \
         'equal|ce-room|40|230.50|0|campaign|190.50|230.50|1' \
         'reached|ce-room|40|190.50|1|campaign|190.50|190.50|1' \
         'frac-short|ce-room|12.5|202.99|1|room|190.50|202.99|12.49' \
         'frac-equal|ce-room|12.5|203|0|campaign|190.50|203.00|1' \
         'binary|ce-cents|1.10|1.40|0|campaign|0.30|1.40|2' 'binary-short|ce-cents|1.10|1.39|1|room|0.30|1.39|1.09' \
         'trail|ce-cents|1.100|1.40|0|campaign|0.30|1.40|2' \
         'seven|ce-seven|40|40.80|0|campaign|0.80|40.80|2' \
         'sub|ce-sub|0.014|0.01|1|room|0.00|0.01|0.01' 'sub-fits|ce-sub|0.011|0.02|0|campaign|0.00|0.02|0' \
         'cent|ce-sub|0.01|0.01|0|campaign|0.00|0.01|0'; do
  IFS='|' read -r id c mc cc rc kind sp ce x <<< "$w"
  d="$(campaign "ce-$id/$c" pr "$FAR" "$mc" "$cc")"
  if [ "$kind" = room ]; then want="$(room_line "$sp" "$ce" "$x" "$mc")"; else want="$(camp_line "$sp" "$ce" "$x" "$mc")"; fi
  budget_is "$id" "$rc" "$want" "$d"
  [ "$W_OUT" = "$want" ] || got="${got:+$got; }$id: the line is '$W_OUT'"
done
k="$BOX/ce-strict"
mkdir -p "$k/.sdd" "$k/docs/campaigns"
git init -q -b main "$k"
printf 'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"\nBUDGET_MISSION_USD=12.5\n' > "$k/.sdd/config.sh"
cp -a "$(campaign ce-strict-src/ce-strict pr "$FAR" 40 100)" "$k/docs/campaigns/"
mission "$k" "$H" 20991106-ce-strict ce-strict
spent 20991106-ce-strict session 80 "$k" >> "$BOX/state/autonomy-log.jsonl"
want="$(room_line 80.00 100.00 20.00 40)"
budget_is strict 1 "$want" "$k/docs/campaigns/ce-strict"
[ "$W_OUT" = "$want" ] || got="${got:+$got; }strict: the line is '$W_OUT'"
# item_of <text> <lead> — the numbered item of <text> whose first line starts with <lead>, squeezed;
# the next numbered item or a blank line ends it.
item_of() { awk -v p="$2" '!on && index($0, p) == 1 { on = 1; print; next } on && (/^[0-9]+\. / || !NF) { exit } on' <<< "$1" | squeeze; }
CEIL_STOP='A `no room — …` line of `budget`'
CEIL_PIPE='**The campaign ceiling applies to known costs.**'
# ceiling_missing <root> — what the prose does not write of the rule: `ceiling: loop` (step 1 of the
# loop names the `no room — …` line), `ceiling: stop` (the paragraph of the stops that opens on that
# line pages it as `no-room` and says it is not `campaign-ceiling`), `ceiling: guide row` (the
# budget row of the table of verbs names it), `ceiling: guide <rule|unused|signed>` (the
# paragraph CEIL_PIPE of the worker's section writes the line, the cap left unused and why the cap
# compared is the signed one), `ceiling: guide phase` (its declared limits name the phase the
# runner may spend past its own cap), `ceiling: template rule` (the section under the heading of
# the ceiling in templates/delegation.md names the line) and `ceiling: cmd_budget
# <rule|signed|phase>` (the comment right above cmd_budget).
ceiling_missing() {
  local c="$1/commands/sdd-worker.md" p="$1/docs/worker.md" s
  grep -qF '(`no room — …`)' <<< "$(item_of "$(section "$c" 'The loop' 2>/dev/null)" '1. `sdd-worker budget')" \
    || printf 'ceiling: loop\n'
  s="$(para_of "$(section "$c" 'The five stops' 2>/dev/null)" "$CEIL_STOP")"
  { grep -qF 'with `no-room`' <<< "$s" && grep -qF 'is not `campaign-ceiling`' <<< "$s"; } || printf 'ceiling: stop\n'
  s="$(section "$p" 'The worker' 2>/dev/null)"
  grep -qF '`no room — …`' <<< "$(grep -F '| `sdd-worker budget <campaign-dir>` |' <<< "$s")" || printf 'ceiling: guide row\n'
  s="$(para_of "$s" "$CEIL_PIPE")"
  grep -qF '`no room — campaign US$' <<< "$s" || printf 'ceiling: guide rule\n'
  grep -qF 'up to one mission cap unused' <<< "$s" || printf 'ceiling: guide unused\n'
  grep -qF 'never passes the signed' <<< "$s" || printf 'ceiling: guide signed\n'
  grep -qF 'a phase may spend past `BUDGET_MISSION_USD`' \
    <<< "$(awk '$0 == "### Declared limits (ADR 0022)" { on = 1; next } on && /^#/ { exit } on' "$p" 2>/dev/null | squeeze)" \
    || printf 'ceiling: guide phase\n'
  grep -qF '`no room — …`' <<< "$(section "$1/templates/delegation.md" 'O teto da campanha' 2>/dev/null | squeeze)" \
    || printf 'ceiling: template rule\n'
  s="$(comment_of "$1/bin/sdd-worker" cmd_budget)"
  grep -qF '`no room — campaign US$' <<< "$s" || printf 'ceiling: cmd_budget rule\n'
  grep -qF 'never passes the signed' <<< "$s" || printf 'ceiling: cmd_budget signed\n'
  grep -qF 'a phase may spend past' <<< "$s" || printf 'ceiling: cmd_budget phase\n'
}
m="$(ceiling_missing "$ROOT")"
[ -z "$m" ] || got="${got:+$got; }missing: ${m//$'\n'/, }"
T13=templates/delegation.md
tree_control 'loop: no line' ceiling_missing 'ceiling: loop' "$C13" 's/ (`no room — …`)//'
tree_control 'loop: the line only in step 2' ceiling_missing 'ceiling: loop' "$C13" 's/ (`no room — …`)//
/^2\. The act\./ s/$/ (`no room — …`)/'
tree_control 'loop: the line only past a blank line' ceiling_missing 'ceiling: loop' "$C13" 's/ (`no room — …`)//
/^2\. The act\./i\
\
(`no room — …`)'
tree_control 'loop: the line only in a quoted step' ceiling_missing 'ceiling: loop' "$C13" 's/ (`no room — …`)//
/^1\. `sdd-worker budget/i\
> 1. `sdd-worker budget` (`no room — …`)\
'
tree_control 'stop: paged as the ceiling' ceiling_missing 'ceiling: stop' "$C13" 's/with `no-room`/with `campaign-ceiling`/'
tree_control 'stop: read as the ceiling' ceiling_missing 'ceiling: stop' "$C13" 's/is not `campaign-ceiling`/is `campaign-ceiling`/'
tree_control 'stop: the paragraph only after the section' ceiling_missing 'ceiling: stop' "$C13" \
  's/^A `no room — …` line of `budget`/The line of `budget`/
$a\
\
A `no room — …` line of `budget` is paged with `no-room`, and it is not `campaign-ceiling`.'
tree_control 'guide: row' ceiling_missing 'ceiling: guide row' docs/worker.md \
  '/^| `sdd-worker budget <campaign-dir>` |/ s/`no room — …`/a short room/'
tree_control 'guide: the row phrase only in the prose' ceiling_missing 'ceiling: guide row' docs/worker.md \
  '/^| `sdd-worker budget <campaign-dir>` |/ s/`no room — …`/a short room/
/^\*\*The campaign ceiling applies to known costs\.\*\*/ s/$/ (`no room — …`)/'
tree_control 'guide: rule' ceiling_missing 'ceiling: guide rule' docs/worker.md 's/`no room — campaign US\$/`no room US$/'
tree_control 'guide: unused' ceiling_missing 'ceiling: guide unused' docs/worker.md \
  's/up to one mission cap unused/some money unused/'
tree_control 'guide: signed' ceiling_missing 'ceiling: guide signed' docs/worker.md \
  's/never passes the signed/may pass the signed/'
tree_control 'guide: the paragraph renamed' ceiling_missing \
  $'ceiling: guide rule\nceiling: guide unused\nceiling: guide signed' docs/worker.md \
  's/^\*\*The campaign ceiling applies to known costs\.\*\*/**The campaign ceiling.**/'
tree_control 'guide: phase' ceiling_missing 'ceiling: guide phase' docs/worker.md \
  's/a phase may spend past `BUDGET_MISSION_USD`/a phase spends/'
tree_control 'guide: phase only above the limits' ceiling_missing 'ceiling: guide phase' docs/worker.md \
  's/a phase may spend past `BUDGET_MISSION_USD`/a phase spends/
/^\*\*The campaign ceiling applies to known costs\.\*\*/ s/$/ a phase may spend past `BUDGET_MISSION_USD`/'
tree_control 'template: rule' ceiling_missing 'ceiling: template rule' "$T13" 's/`no room — …`/a stop/'
tree_control 'template: the line only in another section' ceiling_missing 'ceiling: template rule' "$T13" \
  's/`no room — …`/a stop/
/^## Como assinar$/a\
`no room — …`'
tree_control 'comment: rule' ceiling_missing 'ceiling: cmd_budget rule' "$W13" \
  '/^cmd_budget() {$/,$ !s/`no room — campaign US\$/`no room US$/'
tree_control 'comment: signed' ceiling_missing 'ceiling: cmd_budget signed' "$W13" \
  '/^cmd_budget() {$/,$ !s/never passes the signed/may pass the signed/'
tree_control 'comment: phase' ceiling_missing 'ceiling: cmd_budget phase' "$W13" \
  '/^cmd_budget() {$/,$ !s/a phase may spend past/a phase spends/'
tree_control 'comment: cut off by a blank line' ceiling_missing \
  $'ceiling: cmd_budget rule\nceiling: cmd_budget signed\nceiling: cmd_budget phase' "$W13" 's/^cmd_budget() {$/\n&/'
tree_primitive ceiling_missing 'ceiling: loop' "$C13" 's/ (`no room — …`)//
s/with `no-room`/with `campaign-ceiling`/'
if [ -z "$got" ]; then
  pass 'ceiling: budget stops on a no room line when what is left of the campaign ceiling, in cents, is below the signed mission cap, opens at an equal one, and the command, docs/worker.md, the template and cmd_budget write the rule'
else
  fail 'ceiling: budget stops on a no room line when what is left of the campaign ceiling, in cents, is below the signed mission cap, opens at an equal one, and the command, docs/worker.md, the template and cmd_budget write the rule' \
    'each world its whole line and rc, the signed cap compared, each phrase in its place, and each sabotaged copy naming what it lost' "$got"
fi

# --- R68: the lot of an act on a mission is the mission's ----------------------------------------
# The lot used to be a word of the call, and the session wrote it: `allows <campaign> merge --lot L1`
# over the pull request of L6a, capped at plan, answered `allowed merge at merge` (decision 3 of the
# owner on the r6). An act on a mission that exists — run, pr, review, merge, postmerge and approve —
# is asked with --mission <folder>, and its lot is the lot: of that folder's 00-missao.md; only plan,
# which comes before its mission, is asked with --lot. Two campaigns of the fixture repo, whose
# missions are folders outside every checkout (act_mission), so the ask is the folder's and nothing
# else's:
#   dv-merge  signed at merge, lots: L1 L6a, over L1 (no ceiling), L6a (plan) and L2 (no ceiling, a
#             row of the table outside lots:). merge on L6a's mission asks, capped by the lot, and on
#             L1's it is allowed: the witness that the delegation grants merge, and so it is with the
#             campaign given with a trailing slash, whose name is still the mission's campaign:
#             (campaign_name); a fifth argument is the usage. Each of the six acts
#             on a mission asked with --lot L1 is rc 2, nothing on stdout, the act and --mission named
#             on stderr with the usage line of --mission, and merge among them is the reproduction.
#             A mission with an empty lot:, one whose lot: is the template's placeholder (read out of
#             templates/missao.md HERE), one of another campaign and one of L2 each ask, assisted,
#             naming its file — none of them is read as a mission with no lot, which would answer the
#             signed level over every ceiling. A folder with no 00-missao.md, and none at all, are rc
#             2 naming the file; plan with --mission is rc 2 naming --lot, and plan --lot '' is the
#             usage. plan with --lot answers as before: allowed at plan on L6a and at merge on L1,
#             and on L2 an ask that names no mission, since none was read
#   dv-full   signed at full over L1 and L6a, lots: all: approve, the act the ladder grants last, is
#             asked on L6a's mission and allowed on L1's; a mission of L9, a lot the table has no row
#             for, asks naming its file, and plan --lot L9 asks naming no mission
# Every ask is the whole line, so a reason naming the wrong file, or no file, differs; a folder given
# with a trailing slash names the file once. The count witnesses the six acts refused with --lot.
got=""
# derived_is <label> <rc> <want> <args...> — runs allows <args...>; appends to got unless it left
# <rc> and the one line <want> on stdout, whole.
derived_is() {
  local label="$1" rc="$2" want="$3"; shift 3
  worker allows "$@"
  [ "$W_RC" = "$rc" ] && [ "$W_OUT" = "$want" ] \
    || got="${got:+$got; }$label: rc $W_RC, '$W_OUT' (want rc $rc, '$want')"
}
# derived_usage <label> <phrase> <usage line> <args...> — runs allows <args...>; appends to got
# unless it left rc 2, nothing on stdout, and a stderr carrying <phrase> and <usage line>, each a
# literal.
derived_usage() {
  local label="$1" phrase="$2" uline="$3"; shift 3
  worker allows "$@"
  { [ "$W_RC" = 2 ] && [ -z "$W_OUT" ] && grep -qF -- "$phrase" <<< "$W_ERR" \
      && grep -qF -- "$uline" <<< "$W_ERR"; } \
    || got="${got:+$got; }$label: rc $W_RC, stdout '$W_OUT', stderr '${W_ERR%%$'\n'*}' (want rc 2, '$phrase')"
}
UM='allows   <campaign-dir> <act> --mission <mission-dir>'
UL='allows   <campaign-dir> plan --lot L<n> '
cap6='capped by the lot: the ceiling of L6a is plan'
d="$(campaign dv-merge merge "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L6a:plan' 'L2:-'
sed -i '2,/^---$/ s@^lots: .*@lots: L1 L6a@' "$d/delegation.md"
sign "$d"
m1="$(act_mission "$d" L1)"; m6="$(act_mission "$d" L6a)"; m2="$(act_mission "$d" L2)"
derived_is 'merge, the mission of L6a' 1 "ask merge needs merge, effective plan — $cap6" "$d" merge --mission "$m6"
derived_is 'merge, the mission of L1' 0 'allowed merge at merge' "$d" merge --mission "$m1"
derived_is 'merge, the campaign with a trailing slash' 0 'allowed merge at merge' "$d/" merge --mission "$m1"
derived_usage 'merge, a fifth argument' 'usage: sdd-worker ' "$UM" "$d" merge --mission "$m1" --lot L1
nolot=0
for row in "${ACT_TABLE[@]}"; do
  read -r act _ <<< "$row"
  [ "$act" != plan ] || continue
  before="$got"
  derived_usage "$act --lot L1" "sdd-worker: allows $act takes --mission <mission-dir>, not --lot: " "$UM" \
    "$d" "$act" --lot L1
  [ "$got" != "$before" ] || nolot=$((nolot + 1))
done
[ "$nolot" = 6 ] || got="${got:+$got; }$nolot of 6 acts on a mission refused --lot"
lot_mission "$BOX/acts" dv-merge-nolot dv-merge '' '' -
mission "$BOX/acts" "$H" dv-merge-tpl dv-merge
lot_mission "$BOX/acts" dv-merge-other dv-other L1 '' -
mn="$BOX/acts/$H/dv-merge-nolot"; mt="$BOX/acts/$H/dv-merge-tpl"; mo="$BOX/acts/$H/dv-merge-other"
tpl="$(sed -n '2,/^---$/ s/^lot: //p' "$ROOT/templates/missao.md")"
{ [ -n "$tpl" ] && [ "$(sed -n '2,/^---$/ s/^lot: //p' "$mt/00-missao.md")" = "$tpl" ] \
    && grep -qx 'lot: *' "$mn/00-missao.md" && grep -qx 'lot: L1' "$mo/00-missao.md"; } \
  || got="${got:+$got; }fixture: the lot: of the three missions did not land"
derived_is 'no lot' 1 \
  "ask merge needs merge, effective assisted — no lot: $mn/00-missao.md declares no lot:, and an act on a mission is an act of its lot" \
  "$d" merge --mission "$mn/"
derived_is "the template's lot" 1 \
  "ask merge needs merge, effective assisted — lot not covered: $tpl is not in lots: L1 L6a, the lot: of $mt/00-missao.md" \
  "$d" merge --mission "$mt"
derived_is 'another campaign' 1 \
  "ask merge needs merge, effective assisted — another campaign's mission: $mo/00-missao.md declares campaign: 'dv-other', and the campaign is 'dv-merge'" \
  "$d" merge --mission "$mo"
derived_is 'a lot outside lots:' 1 \
  "ask merge needs merge, effective assisted — lot not covered: L2 is not in lots: L1 L6a, the lot: of $m2/00-missao.md" \
  "$d" merge --mission "$m2"
mkdir -p "$BOX/acts/empty"
derived_usage 'no 00-missao.md' \
  "sdd-worker: $BOX/acts/empty/00-missao.md does not exist: --mission takes the folder of a mission" "$UM" \
  "$d" merge --mission "$BOX/acts/empty"
derived_usage 'no folder' \
  "sdd-worker: $BOX/acts/nowhere/00-missao.md does not exist: --mission takes the folder of a mission" "$UM" \
  "$d" merge --mission "$BOX/acts/nowhere"
derived_usage 'plan --mission' 'sdd-worker: allows plan takes --lot L<n>, not --mission: ' "$UL" "$d" plan --mission "$m6"
derived_usage "plan --lot ''" 'usage: sdd-worker ' "$UL" "$d" plan --lot ''
derived_is 'plan --lot L6a' 0 'allowed plan at plan' "$d" plan --lot L6a
derived_is 'plan --lot L1' 0 'allowed plan at merge' "$d" plan --lot L1
derived_is 'plan --lot L2' 1 'ask plan needs plan, effective assisted — lot not covered: L2 is not in lots: L1 L6a' \
  "$d" plan --lot L2
d="$(campaign dv-full full "$FAR" 25 200)"
set_lots "$d/campaign.md" 'L1:-' 'L6a:plan'
sign "$d"
m1="$(act_mission "$d" L1)"; m6="$(act_mission "$d" L6a)"; m9="$(act_mission "$d" L9)"
derived_is 'approve, the mission of L6a' 1 "ask approve needs full, effective plan — $cap6" "$d" approve --mission "$m6"
derived_is 'approve, the mission of L1' 0 'allowed approve at full' "$d" approve --mission "$m1"
derived_is 'approve, a mission of L9' 1 \
  "ask approve needs full, effective assisted — lot not covered: $d/campaign.md has no row for L9, the lot: of $m9/00-missao.md" \
  "$d" approve --mission "$m9"
derived_is 'plan --lot L9' 1 "ask plan needs plan, effective assisted — lot not covered: $d/campaign.md has no row for L9" \
  "$d" plan --lot L9
# The prose the program does not reach. derived_missing <root> — what the command, docs/worker.md
# and the comment of cmd_allows do not write, one item per line: `derived: <file>: <act> --lot` for
# each call of allows in the command or in docs/worker.md that passes --lot to an act other than
# plan (the old spelling, wherever it stands: R31 reads only the line under each act's heading),
# `derived: loop` (step 3 of the loop writes the call by --mission), `derived: guide row` (the
# allows row of the table of verbs writes it), `derived: guide lot` (the paragraph DERIVED_PIPE
# says the lot is the lot: of the mission's 00-missao.md, never a word of the call, and declares
# that a folder is read where the call points: `derived: guide limit`), `derived: merge` (the
# merge act runs pr-ready on the folder its allows call read, the link that holds the lot to the pull
# request) and `derived: cmd_allows` (the comment right above cmd_allows says the lot is never a word
# of the call, and declares the same limit: `derived: cmd_allows limit`).
DERIVED_CALL='`sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`'
DERIVED_PIPE='**The lot of an act.**'
derived_missing() {
  local c="$1/commands/sdd-worker.md" p="$1/docs/worker.md" f a s
  for f in "$c" "$p"; do
    while read -r a; do
      [ "$a" = plan ] || printf 'derived: %s: %s --lot\n' "${f##*/}" "$a"
    done < <(grep -oE 'sdd-worker allows <campaign-dir> [^ `]+ --lot' "$f" 2>/dev/null | awk '{ print $4 }')
  done
  grep -qF "$DERIVED_CALL" <<< "$(item_of "$(section "$c" 'The loop' 2>/dev/null)" '3. ')" || printf 'derived: loop\n'
  s="$(section "$p" 'The worker' 2>/dev/null)"
  grep -qF "$DERIVED_CALL" <<< "$(grep -F '| `sdd-worker allows ' <<< "$s")" || printf 'derived: guide row\n'
  s="$(para_of "$s" "$DERIVED_PIPE")"
  grep -qF 'the lot is the `lot:` of its `00-missao.md`, never a word of the call' <<< "$s" \
    || printf 'derived: guide lot\n'
  grep -qF 'The folder is read where the call points' <<< "$s" || printf 'derived: guide limit\n'
  grep -qF 'on the folder its `allows` call read' <<< "$(act_of "$c" merge | squeeze)" || printf 'derived: merge\n'
  s="$(comment_of "$1/bin/sdd-worker" cmd_allows)"
  grep -qF 'never a word of the call' <<< "$s" || printf 'derived: cmd_allows\n'
  grep -qF 'Declared limit: the folder is read where the caller points' <<< "$s" || printf 'derived: cmd_allows limit\n'
}
m="$(derived_missing "$ROOT")"
[ -z "$m" ] || got="${got:+$got; }missing: ${m//$'\n'/, }"
tree_control 'loop: back to --lot' derived_missing $'derived: sdd-worker.md: <act> --lot\nderived: loop' "$C13" \
  's/^3\. `sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`,/3. `sdd-worker allows <campaign-dir> <act> --lot <lot>`,/'
tree_control 'loop: the call only in step 4' derived_missing 'derived: loop' "$C13" \
  's/^3\. `sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`,/3. The allows call,/
s/^4\. The act, as the section below writes it\./4. The act (`sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`)./'
tree_control 'an act by --lot' derived_missing 'derived: sdd-worker.md: review --lot' "$C13" \
  's/^`sdd-worker allows <campaign-dir> review --mission <mission-dir>`$/`sdd-worker allows <campaign-dir> review --lot <L>`/'
tree_control 'guide: row back to --lot' derived_missing $'derived: worker.md: <act> --lot\nderived: guide row' docs/worker.md \
  '/^| `sdd-worker allows / s/`sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`/`sdd-worker allows <campaign-dir> <act> --lot L<n>`/'
tree_control 'guide: the call only in the prose' derived_missing 'derived: guide row' docs/worker.md \
  '/^| `sdd-worker allows / s/`sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`/`sdd-worker allows`/
s/^\*\*The lot of an act\.\*\* /\*\*The lot of an act.\*\* (`sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`) /'
tree_control 'guide: the paragraph renamed' derived_missing $'derived: guide lot\nderived: guide limit' docs/worker.md \
  's/^\*\*The lot of an act\.\*\*/**The lot.**/'
tree_control 'guide: the word of the call' derived_missing 'derived: guide lot' docs/worker.md \
  's/`00-missao.md`, never a word of the call/`00-missao.md`, or a word of the call/'
tree_control 'guide: the limit dropped' derived_missing 'derived: guide limit' docs/worker.md \
  's/ The folder is read where$//'
tree_control 'guide: the limit only before the paragraph' derived_missing 'derived: guide limit' docs/worker.md \
  's/ The folder is read where$//
/^\*\*The lot of an act\.\*\*/i\
The folder is read where the call points.\
'
tree_control 'merge: no folder' derived_missing 'derived: merge' "$C13" 's/, on the folder its `allows` call read\. Only$/. Only/'
tree_control 'merge: the folder only in postmerge' derived_missing 'derived: merge' "$C13" \
  's/, on the folder its `allows` call read\. Only$/. Only/
/^What the merge leaves for the base/ s/^/Run it on the folder its `allows` call read. /'
tree_control 'comment: the word of the call' derived_missing 'derived: cmd_allows' "$W13" \
  '/^cmd_allows() {$/,$ !s/never a word of the call/or a word of the call/'
tree_control 'comment: the limit dropped' derived_missing 'derived: cmd_allows limit' "$W13" \
  's/^# Declared limit: the folder is read where the caller points/# The folder is read where the caller points/'
tree_control 'comment: cut off by a blank line' derived_missing $'derived: cmd_allows\nderived: cmd_allows limit' "$W13" \
  's/^cmd_allows() {$/\n&/'
tree_primitive derived_missing 'derived: sdd-worker.md: review --lot' "$C13" \
  's/^`sdd-worker allows <campaign-dir> review --mission <mission-dir>`$/`sdd-worker allows <campaign-dir> review --lot <L>`/
s/^3\. `sdd-worker allows <campaign-dir> <act> --mission <mission-dir>`,/3. The allows call,/'
if [ -z "$got" ]; then
  pass 'derived: the lot of an act on a mission is the lot: of its 00-missao.md, --lot on it and --mission on plan are rc 2, a mission with no lot, of another campaign or of a lot not covered asks naming its file, and plan --lot answers as before'
else
  fail 'derived: the lot of an act on a mission is the lot: of its 00-missao.md, --lot on it and --mission on plan are rc 2, a mission with no lot, of another campaign or of a lot not covered asks naming its file, and plan --lot answers as before' \
    'each ask its whole line, each refusal rc 2 naming its flag or file, plan --lot as before' "$got"
fi

# --- R69: campaign spend survives removal of unmerged worktrees ---------------------------------
# The base retains the merged mission. Only the ledger identifies the closed and dropped missions
# after removal. One legacy row is still identifiable in the base, another becomes unattributable
# when its worktree goes. Decoys share the slug, repo or campaign, but not all required keys.
got=""
DO="$BOX/disc-origin.git"
DN="$BOX/disc"
dn() { git -C "$DN" -c user.name=fixture -c user.email=fixture@example.com "$@"; }
mkdir -p "$DN/.sdd" "$DN/docs/campaigns"
git init -q --bare -b main "$DO"
git init -q -b main "$DN"
printf 'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"\n' > "$DN/.sdd/config.sh"
dn add .sdd/config.sh
dn commit -q -m z0
dn remote add origin "$DO"
dn push -q -u origin main 2> /dev/null || got="fixture: main was not pushed to the bare origin"
DUP=refs/remotes/origin/main
[ "$(git -C "$DN" for-each-ref --format='%(upstream)' refs/heads/main)" = "$DUP" ] \
  || got="${got:+$got; }fixture: main does not track $DUP"
d="$(campaign di-gone pr "$FAR" 40 200)"
set_lots "$d/campaign.md" 'L1:-' 'L2:-' 'L3:-'
cp -a "$d" "$DN/docs/campaigns/"
d="$DN/docs/campaigns/di-gone"
n=0
for x in merged:L1:10 closed:L2:85 dropped:L3:7; do
  IFS=: read -r w l c <<< "$x"
  n=$((n + 1))
  dn worktree add -q -b "di-$w" "$DN-$w" > /dev/null 2>&1 || got="${got:+$got; }fixture: the worktree of $w was not created"
  lot_mission "$DN-$w" "2099120$n-di-$w" di-gone "$l" "di-$w" humano-2099-01-01
  git -C "$DN-$w" add -A "$H"
  git -C "$DN-$w" -c user.name=fixture -c user.email=fixture@example.com commit -q -m "$w"
  if [ "$w" = merged ]; then
    spent "2099120$n-di-$w" session "$c" "$DN"
  else
    spent "2099120$n-di-$w" session "$c" "$DN" | jq -c '. + {campaign: "di-gone"}'
  fi >> "$SDD_STATE_DIR/autonomy-log.jsonl"
done
{
  spent 20991202-di-closed close 5 "$DN" | jq -c '. + {campaign: "di-gone"}'
  spent 20991203-di-dropped session 1 "$DN"
  spent 20991201-di-merged session 19 "$REPO"
  spent 20991202-di-closed session 23 "$REPO" | jq -c '. + {campaign: "di-gone"}'
  spent 20991201-di-merged session 29 "$DN" | jq -c '. + {campaign: "another-campaign"}'
} >> "$SDD_STATE_DIR/autonomy-log.jsonl"
git -C "$DN-merged" push -q origin HEAD:main 2> /dev/null || got="${got:+$got; }fixture: di-merged was not pushed to origin's main"
git -C "$DN-closed" push -q origin HEAD:refs/heads/di-closed 2> /dev/null \
  || got="${got:+$got; }fixture: di-closed was not pushed to origin"
git -C "$DN" cat-file -e "$DUP:$H/20991201-di-merged/00-missao.md" 2> /dev/null \
  || got="${got:+$got; }fixture: the base does not carry di-merged"
for x in 20991202-di-closed 20991203-di-dropped; do
  if git -C "$DN" cat-file -e "$DUP:$H/$x/00-missao.md" 2> /dev/null; then got="${got:+$got; }fixture: the base carries $x"; fi
done
# disc_is <label> <rc> <want> — require the entire answer, not just the printed spend.
disc_is() {
  LC_ALL="$NUM_POISON" W_CWD="$REPO" worker budget "$d"
  { [ "$W_RC" = "$2" ] && [ "$W_OUT" = "$3" ]; } || got="${got:+$got; }$1: rc $W_RC, '$W_OUT' (want rc $2, '$3')"
}
disc_is alive 0 "$(camp_line 108.00 200.00 3 40)"
for x in merged:108.00:3 closed:108.00:2 dropped:107.00:1; do
  IFS=: read -r w s c <<< "$x"
  dn worktree remove "$DN-$w" || got="${got:+$got; }fixture: the worktree of $w was not removed"
  [ ! -e "$DN-$w" ] || got="${got:+$got; }fixture: the worktree of $w is still on disk"
  disc_is "$w removed" 0 "$(camp_line "$s" 200.00 "$c" 40)"
done
sed -i 's/^budget_campaign_usd: 200$/budget_campaign_usd: 107/' "$d/delegation.md"
disc_is 'ceiling after removal' 1 "$(camp_line 107.00 107.00 1 40)"
if [ -z "$got" ]; then
  pass 'removed mission spend is counted once'
else
  fail 'removed mission spend is counted once' \
    'attributed spend survives removal without duplicates, legacy spend needs a mission, and the ceiling stops' "$got"
fi

# --- R70: HANDOFF_DIR read as the runner reads it -----------------------------------------------
# load_config normalises HANDOFF_DIR before any reader sees it (bin/sdd: every leading ./ and every
# trailing / dropped), so `./docs/handoffs/` in the campaign checkout and `docs/handoffs` in the
# worktree of one of its missions are one folder to the runner; campaign_set compared the two as
# written, and budget answered `no spend` with rc 1 and level lowered the signed pr to `assisted —
# unread` (P2 of the Codex on PR #414, over f8e3e02). One repo and a linked worktree w cut from it
# holding the campaign's one mission; campaign c-spell signed at pr, mission cap 40, campaign cap
# 100. budget and level are asked from the repo's cwd, and each world's two answers are compared
# whole with those of the world whose two spellings are the same, a differential:
#   same      `docs/handoffs` on both sides, pinned to its two answers so the comparison is not of
#             two equal wrongs
#   root      the campaign checkout's `./docs/handoffs/`, the worktree's `docs/handoffs`
#   worktree  the campaign checkout's `docs/handoffs`, the worktree's `././docs/handoffs//`
#   split     the campaign checkout's `./docs/handoffs`, the worktree's `docs/handoffs/`
# Two folders that differ (`./docs/handoffs/` against `docs/missions/`) still stop both, rc 1,
# naming the two as the runner reads them.
got=""
SC="$BOX/spell"; SW="$BOX/spell-w"
mkdir -p "$SC/.sdd" "$SC/docs/campaigns"
git init -q -b main "$SC"
printf 'HANDOFF_DIR="docs/handoffs"\nON_ESCALATION_CMD="true"\n' > "$SC/.sdd/config.sh"
git -C "$SC" add .sdd/config.sh
git -C "$SC" -c user.name=fixture -c user.email=fixture@example.com commit -q -m fixture
git -C "$SC" worktree add -q -b feat/spell-w "$SW" > /dev/null 2>&1 \
  || got="fixture: the worktree w was not created"
lot_mission "$SW" 20990801-spell-w c-spell L1 '' -
d="$(campaign c-spell pr "$FAR" 40 100)"
sign "$d"
cp -a "$d" "$SC/docs/campaigns/"
d="$SC/docs/campaigns/c-spell"
# spell_world <campaign checkout's HANDOFF_DIR> <worktree's HANDOFF_DIR> — writes the two configs and
# asks budget (under NUM_POISON) and level of d from the repo's cwd; PUBLISHES SPELL, the two
# answers as `rc <n>: <line>`, one per line. Called, never substituted.
spell_world() {
  printf 'HANDOFF_DIR="%s"\nON_ESCALATION_CMD="true"\n' "$1" > "$SC/.sdd/config.sh"
  printf 'HANDOFF_DIR="%s"\nON_ESCALATION_CMD="true"\n' "$2" > "$SW/.sdd/config.sh"
  LC_ALL="$NUM_POISON" W_CWD="$SC" worker budget "$d"
  SPELL="rc $W_RC: $W_OUT"
  W_CWD="$SC" worker level "$d"
  SPELL="$SPELL"$'\n'"rc $W_RC: $W_OUT"
}
spell_world docs/handoffs docs/handoffs
same="$SPELL"
want="rc 0: $(camp_line 0.00 100.00 1 40)"$'\n'"rc 0: level pr — signed until $FAR"
[ "$same" = "$want" ] || got="${got:+$got; }same: '${same//$'\n'/ / }' (want '${want//$'\n'/ / }')"
for w in 'root|./docs/handoffs/|docs/handoffs' 'worktree|docs/handoffs|././docs/handoffs//' \
         'split|./docs/handoffs|docs/handoffs/'; do
  IFS='|' read -r l a b <<< "$w"
  spell_world "$a" "$b"
  [ "$SPELL" = "$same" ] \
    || got="${got:+$got; }$l: '${SPELL//$'\n'/ / }' (want the same spelling's '${same//$'\n'/ / }')"
done
why="HANDOFF_DIR 'docs/missions' in $SW/.sdd/config.sh is not the campaign checkout's 'docs/handoffs' ($SC/.sdd/config.sh)"
spell_world ./docs/handoffs/ docs/missions/
want="rc 1: no spend — $why"$'\n'"rc 1: level assisted — unread: $why"
[ "$SPELL" = "$want" ] || got="${got:+$got; }apart: '${SPELL//$'\n'/ / }' (want '${want//$'\n'/ / }')"
if [ -z "$got" ]; then
  pass 'spelling: a HANDOFF_DIR with a leading ./ or a trailing / on either side of the set is the folder the runner reads, budget and level answering as with one spelling, and two folders that differ still stop both naming them as the runner reads them'
else
  fail 'spelling: a HANDOFF_DIR with a leading ./ or a trailing / on either side of the set is the folder the runner reads, budget and level answering as with one spelling, and two folders that differ still stop both naming them as the runner reads them' \
    'the three spellings each the whole answers of the same one, and docs/missions rc 1 for both verbs naming the two normalised' "$got"
fi

# --- Codex cost exception ----------------------------------------------------------------------
legacy="$(campaign legacy-missing-cost pr "$FAR" 10 30)"
legacy_mission="$REPO/docs/handoffs/legacy-missing-cost-mission"
legacy_state="$BOX/legacy-missing-cost-state"
mkdir -p "$legacy_mission" "$legacy_state"
printf '%s\n' '---' 'campaign: legacy-missing-cost' 'lot: L1' '---' > "$legacy_mission/00-missao.md"
cat > "$legacy_state/autonomy-log.jsonl" <<'EOF'
{"event":"session","mission":"legacy-missing-cost-mission","cost_usd":4}
{"event":"session","mission":"legacy-missing-cost-mission","cost_usd":null}
{"event":"close","mission":"legacy-missing-cost-mission","cost_usd":null}
EOF
for legacy_harness in explicit implicit; do
  if [ "$legacy_harness" = implicit ]; then sed -i '/^harness:/d' "$legacy/campaign.md"; fi
  SDD_STATE_DIR="$legacy_state" W_CWD="$REPO" worker budget "$legacy"
  if [ "$W_RC" = 0 ] && [ "$W_OUT" = "$(camp_line 4.00 30.00 1 10)" ]; then
    pass "legacy budget: $legacy_harness Claude still sums measured USD when session cost is missing"
  else
    fail "legacy budget: $legacy_harness Claude still sums measured USD when session cost is missing" \
      'rc 0 and the same measured-spend line as the original Claude worker' "rc $W_RC: $W_OUT $W_ERR"
  fi
done

cdx="$(campaign codex-cost pr "$FAR" 10 30)"
sed -i -e 's/^harness:.*/harness: codex/' -e 's/^exec_model:.*/exec_model: gpt-6.2-sol/' "$cdx/campaign.md"
cdxm="$REPO/docs/handoffs/codex-cost-mission"
mkdir -p "$cdxm"
printf '%s\n' '---' 'campaign: codex-cost' 'lot: L1' '---' > "$cdxm/00-missao.md"
cdxl="$BOX/codex-state"
mkdir "$cdxl"
cat > "$cdxl/autonomy-log.jsonl" <<'EOF'
{"event":"session","mission":"codex-cost-mission","cost_usd":4}
{"event":"session","mission":"codex-cost-mission","engine":"codex","cost_usd":null,"estimated_cost_usd":42.25}
{"event":"close","mission":"codex-cost-mission","engine":"codex","cost_usd":null}
{"event":"gate_pass","mission":"codex-cost-mission"}
{"event":"session","mission":"other","engine":"codex","cost_usd":null,"estimated_cost_usd":89}
EOF
cdx_worker() { SDD_STATE_DIR="$cdxl" W_CWD="$REPO" worker "$@"; }
answer $'y\n'
worker_from "$BOX/in" delegate "$cdx"
got=""
[ "$W_RC" = 0 ] && [[ "$W_OUT" == *'signed '* ]] || got="legacy sign: rc $W_RC: $W_OUT $W_ERR"
mv "$cdxl/autonomy-log.jsonl" "$cdxl/mixed"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'must sign allow_unknown_cost: true'* ]] || got="${got:+$got; }first phase: rc $W_RC: $W_OUT $W_ERR"
mv "$cdxl/mixed" "$cdxl/autonomy-log.jsonl"
if [ -z "$got" ]; then
  pass 'codex cost: a legacy signature without unknown-cost consent cannot open even the first Codex session'
else
  fail 'codex cost: a legacy signature without unknown-cost consent cannot open even the first Codex session' \
    'valid legacy signature, clean ledger, rc 1 naming the missing signed exception' "$got"
fi

cdx_worker budget "$cdx"
if [ "$W_RC" = 1 ] && [[ "$W_OUT" == *'known US$ 4.00'*'2 unknown session(s)'*'estimated subtotal US$ 42.25'* ]]; then
  pass 'codex cost: unapproved unknown sessions stop and stay separate from known and estimated subtotals'
else
  fail 'codex cost: unapproved unknown sessions stop and stay separate from known and estimated subtotals' \
    'rc 1, known US$ 4.00, 2 unknown sessions, estimated subtotal US$ 42.25' "rc $W_RC: $W_OUT $W_ERR"
fi
sed -i '/^allow_unknown_cost:/d; /^signed:/i allow_unknown_cost: true' "$cdx/delegation.md"
answer $'y\n'
worker_from "$BOX/in" delegate "$cdx"
got=""
[ "$W_RC" = 0 ] && [[ "$W_OUT" == *'allow_unknown_cost: true'* ]] || got="delegate: rc $W_RC: $W_OUT $W_ERR"
cdx_worker budget "$cdx"
[ "$W_RC" = 0 ] && [[ "$W_OUT" == 'campaign known US$ 4.00 of 30.00'*'2 unknown session(s)'*'estimated subtotal US$ 42.25'* ]] \
  || got="${got:+$got; }signed budget: rc $W_RC: $W_OUT $W_ERR"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
[ "$W_RC" = 0 ] && [ -z "$W_OUT" ] || got="${got:+$got; }signed guard: rc $W_RC: $W_OUT $W_ERR"
if [ -z "$got" ]; then
  pass 'codex cost: a signed scoped exception permits unknown USD, without adding estimates to known spend'
else
  fail 'codex cost: a signed scoped exception permits unknown USD, without adding estimates to known spend' \
    'shown exception, successful budget and guard, estimates still separate' "$got"
fi

# --- R26: canonical mission budget -------------------------------------------------------------
got=""
r26_state="$BOX/canonical-budget-state"
mkdir "$r26_state" || exit 94
for r26_case in plain legacy attributed integer sub-cent source-decimal; do
  r26_legacy=codex-cost-mission
  r26_attributed=codex-cost-mission
  r26_amount=9.70
  r26_small=0.20
  r26_rc=1
  case "$r26_case" in
    legacy) r26_legacy=//codex-cost-mission/ ;;
    attributed) r26_attributed=/codex-cost-mission// ;;
    integer) r26_amount=9; r26_small=0.90 ;;
    sub-cent) r26_amount=9.699; r26_rc=0 ;;
    source-decimal) r26_amount=9.6999999999999999999999999999999999; r26_rc=0 ;;
  esac
  if ! {
    printf '{"event":"session","mission":"%s","cost_usd":%s}\n' "$r26_legacy" "$r26_amount"
    printf '{"event":"session","mission":"codex-cost-mission","cost_usd":%s}\n' "$r26_small"
    printf '%s\n' '{"event":"gate_pass","mission":"codex-cost-mission","cost_usd":"2"}' \
      '{"event":"gate_pass","mission":"codex-cost-mission","cost_usd":-1}' '{"event":"gate_pass","cost_usd":88}'
    jq -cn --arg repo "$REPO" --arg mission "$r26_attributed" '
      {event:"close",repo:$repo,campaign:"codex-cost",mission:$mission,cost_usd:0.10},
      {event:"session",repo:$repo,campaign:"codex-cost",mission:"another-mission",cost_usd:0.50},
      {event:"session",repo:"/another-repo",mission:"/codex-cost-mission/",cost_usd:0.60},
      {event:"session",repo:"/another-repo",campaign:"codex-cost",mission:$mission,cost_usd:0.70},
      {event:"session",repo:$repo,campaign:"another-campaign",mission:$mission,cost_usd:0.80}'
  } > "$r26_state/autonomy-log.jsonl"; then exit 94; fi
  SDD_STATE_DIR="$r26_state" W_CWD="$REPO" worker budget "$cdx"
  [ "$W_RC" = 0 ] && [ "$W_OUT" = "$(camp_line 10.50 30.00 1 10)" ] && [ -z "$W_ERR" ] \
    || got="${got:+$got; }$r26_case aggregate: rc $W_RC, $W_OUT $W_ERR"
  SDD_STATE_DIR="$r26_state" W_CWD="$REPO" worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
  r26_why=""
  if [ "$r26_rc" = 1 ]; then
    r26_why="$(camp_line 10.50 30.00 1 10)"$'\n''mission ceiling — known USD for codex-cost-mission reached its US$ 10 cap'
  fi
  [ "$W_RC" = "$r26_rc" ] && [ "$W_ERR" = "$r26_why" ] && [ -z "$W_OUT" ] \
    || got="${got:+$got; }$r26_case mission: rc $W_RC, $W_OUT $W_ERR"
done
if [ -z "$got" ]; then
  pass 'mission budgets compare canonical identity and exact spend'
else
  fail 'mission budgets compare canonical identity and exact spend' \
    'US$ 10.50 in the campaign, mission refusal at exactly US$ 10 and admission below it, including slash aliases' "$got"
fi
# --- end R26

cp "$cdxl/autonomy-log.jsonl" "$cdxl/before-planning-probe"
{
  jq -cn --arg mission "codex-cost-mission" '{event:"session",repo:"/other-repository",mission:$mission,cost_usd:90}'
  jq -cn --arg repo "$REPO" '{event:"codex_launch",engine:"codex",phase:"PLAN",repo:$repo,campaign:"codex-cost",launch_id:"plan-test",cost_usd:null}'
  jq -cn --arg repo "$REPO" '{event:"codex_plan_usage",engine:"codex",phase:"PLAN",repo:$repo,campaign:"codex-cost",launch_id:"plan-test",cost_usd:null,estimated_cost_usd:1.50}'
  jq -cn --arg repo "$REPO" '{event:"codex_launch",engine:"codex",phase:"EXEC",repo:$repo,campaign:"codex-cost",
    mission:"removed-unfinished",launch_id:"unfinished-test",cost_usd:null}'
  jq -cn --arg repo "$REPO" '{event:"codex_launch",engine:"codex",phase:"EXEC",repo:$repo,campaign:"codex-cost",
    mission:"removed-finished",launch_id:"finished-test",cost_usd:null}'
  jq -cn --arg repo "$REPO" '{event:"session",engine:"codex",phase:"EXEC",repo:$repo,campaign:"codex-cost",
    mission:"removed-finished",launch_id:"finished-test",cost_usd:2}'
} >>"$cdxl/autonomy-log.jsonl"
cdx_worker budget "$cdx"
if [ "$W_RC" = 0 ] && [[ "$W_OUT" == 'campaign known US$ 6.00 of 30.00'*'4 unknown session(s)'*'estimated subtotal US$ 43.75'* ]]; then
  pass 'codex cost: planner receipts and archived launches keep their cost attribution'
else
  fail 'codex cost: planner receipts and archived launches keep their cost attribution' \
    'rc 0, known US$ 6.00, 4 unknown sessions and estimated US$ 43.75' "rc $W_RC: $W_OUT $W_ERR"
fi
mv "$cdxl/before-planning-probe" "$cdxl/autonomy-log.jsonl"

got=""
cdx_worker codex-run --mission "$cdxm" --phase EXEC
[ "$W_RC" = 2 ] || got="missing model: rc $W_RC: $W_OUT $W_ERR"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-astra
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'exec_model'*'gpt-6.2-sol'* ]] || got="${got:+$got; }wrong model: rc $W_RC: $W_OUT $W_ERR"
if [ -z "$got" ]; then
  pass 'codex cost: EXEC needs its actual selected model and refuses a model not declared by the campaign'
else
  fail 'codex cost: EXEC needs its actual selected model and refuses a model not declared by the campaign' \
    'missing model rc 2 and mismatched model rc 1 naming the declaration' "$got"
fi

got=""
cp "$cdxl/autonomy-log.jsonl" "$cdxl/base"
for cost_case in Claude mission campaign no-room; do
  cp "$cdxl/base" "$cdxl/autonomy-log.jsonl"
  case "$cost_case" in
    Claude) row='{"event":"session","mission":"codex-cost-mission","engine":"claude","cost_usd":null}'; want='not covered by the Codex exception' ;;
    mission) row='{"event":"session","mission":"codex-cost-mission","cost_usd":6}'; want='mission ceiling — known USD' ;;
    campaign) row='{"event":"session","mission":"codex-cost-mission","cost_usd":26}'; want='campaign known US$ 30.00 of 30.00' ;;
    no-room) row='{"event":"session","mission":"codex-cost-mission","cost_usd":17}'; want='no room — campaign known US$ 21.00 of 30.00' ;;
  esac
  printf '%s\n' "$row" >> "$cdxl/autonomy-log.jsonl"
  cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
  [ "$W_RC" = 1 ] && [[ "$W_ERR" == *"$want"* ]] || got="${got:+$got; }$cost_case: rc $W_RC: $W_OUT $W_ERR"
done
cp "$cdxl/base" "$cdxl/autonomy-log.jsonl"
cdx_worker codex-run --mission "$cdxm" --phase CLOSE
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'not a delegated Codex campaign phase'* ]] || got="${got:+$got; }close: rc $W_RC: $W_OUT $W_ERR"
cp "$cdx/delegation.md" "$BOX/signed-exception"
sed -i 's/^level:.*/level: assisted/' "$cdx/delegation.md"
answer $'y\n'
worker_from "$BOX/in" delegate "$cdx"
cdx_worker codex-run --mission "$cdxm" --phase PR
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'pr needs pr, effective assisted'* ]] || got="${got:+$got; }assisted: rc $W_RC: $W_OUT $W_ERR"
cp "$BOX/signed-exception" "$cdx/delegation.md"
if [ -z "$got" ]; then
  pass 'codex cost: known ceilings, unsupported unknown rows, phase and autonomy each still gate an opted-in campaign'
else
  fail 'codex cost: known ceilings, unsupported unknown rows, phase and autonomy each still gate an opted-in campaign' \
    'rc 1 with the specific stop in every world' "$got"
fi

got=""
SDD_WORKER_NOW="$FAR" cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *expired* ]] || got="expired: rc $W_RC: $W_OUT $W_ERR"
sed -i 's/^lot:.*/lot: L999/' "$cdxm/00-missao.md"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'lot not covered'* ]] || got="${got:+$got; }wrong lot: rc $W_RC: $W_OUT $W_ERR"
sed -i 's/^lot:.*/lot: L1/' "$cdxm/00-missao.md"
sed -i 's/^exec_model:.*/exec_model: gpt-6.2-astra/' "$cdx/campaign.md"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-astra
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'edited after signing'* ]] || got="${got:+$got; }changed model: rc $W_RC: $W_OUT $W_ERR"
sed -i 's/^exec_model:.*/exec_model: gpt-6.2-sol/' "$cdx/campaign.md"
sed -i 's/^budget_campaign_usd:.*/budget_campaign_usd: 999/' "$cdx/delegation.md"
cdx_worker codex-run --mission "$cdxm" --phase EXEC --model gpt-6.2-sol
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'edited after signing'* ]] || got="${got:+$got; }edited: rc $W_RC: $W_OUT $W_ERR"
if [ -z "$got" ]; then
  pass 'codex cost: expiry, another lot and a changed signed value each refuse the paid guard'
else
  fail 'codex cost: expiry, another lot and a changed signed value each refuse the paid guard' \
    'rc 1 in each world with reason' "$got"
fi

got=""
cp "$BOX/signed-exception" "$cdx/delegation.md"
cdxw="$BOX/codex-linked"
git -C "$REPO" -c user.name=fixture -c user.email=fixture@example.com commit -q --allow-empty -m fixture
git -C "$REPO" worktree add -q -b codex-fixture "$cdxw" || got='fixture worktree missing'
cdxwc="$cdxw/docs/campaigns/codex-cost"
cdxwm="$cdxw/docs/handoffs/codex-cost-mission"
mkdir -p "$cdxwc" "$cdxwm" "$cdxw/.sdd"
cp "$cdx"/{campaign,delegation}.md "$cdxwc/"
cp "$cdxm/00-missao.md" "$cdxwm/"
cp "$REPO/.sdd/config.sh" "$cdxw/.sdd/config.sh"
cdx_worker codex-run --mission "$cdxwm" --phase REVIEW
[ "$W_RC" = 0 ] || got="${got:+$got; }linked before revocation: rc $W_RC: $W_OUT $W_ERR"
sed -i '/^allow_unknown_cost:/d' "$cdx/delegation.md"
cdx_worker codex-run --mission "$cdxwm" --phase REVIEW
[ "$W_RC" = 1 ] && [[ "$W_ERR" == *'edited after signing'* ]] || got="${got:+$got; }stale copy: rc $W_RC: $W_OUT $W_ERR"
if [ -z "$got" ]; then
  pass 'codex cost: a linked mission checks the primary delegation again instead of using its stale copy'
else
  fail 'codex cost: a linked mission checks the primary delegation again instead of using its stale copy' \
    'linked mission allowed before revocation and refused immediately after' "$got"
fi

# A valid plan-level signature must explicitly cover unknown cost from the first planner turn.
cdxp="$(campaign codex-planning plan "$FAR" 10 30)"
sed -i -e 's/^harness:.*/harness: codex/' -e 's/^exec_model:.*/exec_model: gpt-6.2-sol/' "$cdxp/campaign.md"
answer $'y\n'
worker_from "$BOX/in" delegate "$cdxp"
got=""
[ "$W_RC" -eq 0 ] || got="legacy signature: $W_OUT $W_ERR"
cdx_worker allows "$cdxp" plan --lot L1
[ "$W_RC" -eq 1 ] && [[ "$W_OUT" == *'sign allow_unknown_cost: true for Codex planning'* ]] \
  || got="${got:+$got; }without opt-in: $W_RC $W_OUT $W_ERR"
sed -i '/^allow_unknown_cost:/d; /^signed:/i allow_unknown_cost: true' "$cdxp/delegation.md"
answer $'y\n'
worker_from "$BOX/in" delegate "$cdxp"
[ "$W_RC" -eq 0 ] || got="${got:+$got; }new signature: $W_OUT $W_ERR"
cdx_worker allows "$cdxp" plan --lot L1
[ "$W_RC" -eq 0 ] && [[ "$W_OUT" == 'allowed plan at plan' ]] \
  || got="${got:+$got; }with opt-in: $W_RC $W_OUT $W_ERR"
if [ -z "$got" ]; then
  pass 'codex cost: delegated planning requires the signed exception even with no session history'
else
  fail 'codex cost: delegated planning requires the signed exception even with no session history' \
    'a valid plan signature is insufficient before the opt-in and permits plan afterward' "$got"
fi

# Reading the upstream must preserve the caller’s verified terms snapshot.
git -C "$REPO" branch codex-upstream || exit 1
cdx_branch="$(git -C "$REPO" branch --show-current)"
git -C "$REPO" branch --set-upstream-to=codex-upstream "$cdx_branch" >/dev/null || exit 1
[ "$(git -C "$REPO" rev-parse --symbolic-full-name '@{upstream}')" = refs/heads/codex-upstream ] || exit 1
cp "$BOX/signed-exception" "$cdx/delegation.md"
cdx_worker codex-run --mission "$cdxwm" --phase REVIEW
if [ "$W_RC" -eq 0 ]; then
  pass 'codex cost: a checkout tracking an upstream preserves the verified delegation through budget'
else
  fail 'codex cost: a checkout tracking an upstream preserves the verified delegation through budget' \
    'rc 0 with unchanged signed terms' "rc $W_RC: $W_OUT $W_ERR"
fi
git -C "$REPO" branch --unset-upstream "$cdx_branch"

# The Git shim reproduces the pre-2.31 response described in check-autonomy.sh. Its unflagged
# query stays real, so a primary checkout exercises a relative common dir and a linked checkout
# exercises an absolute one. The runner must admit the same row that stops the worker's budget.
identity_state="$BOX/codex-identity-state"
identity_shim="$BOX/codex-identity-shim"
identity_cdpath="$BOX/codex-identity-cdpath"
mkdir -p "$identity_state" "$identity_shim" "$identity_cdpath/.git"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$REAL_GIT"
  cat <<'SHIM'
if [ "$1" = -C ] && [ "$3" = rev-parse ]; then
  case "$4 $5" in
    '--path-format=absolute --git-common-dir')
      if [ "${BUDGET_GIT_SHIM:-}" = ambiguous ]; then printf '/ambiguous\n/path\n'; exit 0; fi
      printf '%s\n' "$4"
      exec "$real" -C "$2" rev-parse --git-common-dir ;;
    '--git-common-dir ')
      if [ "${BUDGET_GIT_SHIM:-}" = unresolved ]; then printf 'missing-common-directory\n'; exit 0; fi ;;
  esac
fi
exec "$real" "$@"
SHIM
} > "$identity_shim/git"
chmod +x "$identity_shim/git"
if [ "$(PATH="$identity_shim:$PATH" git -C "$REPO" rev-parse --path-format=absolute --git-common-dir)" != \
     $'--path-format=absolute\n.git' ]; then
  printf '  SENSOR-BROKEN  the older Git budget fixture does not echo the flag and relative path\n' >&2
  exit 94
fi

# A bare repository can itself be named .git. Its linked worktree must keep that suffix in the
# ledger key even though rev-parse --is-bare-repository from the worktree answers false.
identity_bare="$BOX/codex-identity-bare/.git"
identity_link="$BOX/codex-identity-bare-link"
identity_campaign="$identity_link/docs/campaigns/codex-cost"
identity_mission="$identity_link/docs/handoffs/codex-cost-mission"
git clone -q --bare "$REPO" "$identity_bare" &&
  git --git-dir="$identity_bare" worktree add -q --detach "$identity_link" HEAD &&
  mkdir -p "$identity_campaign" "$identity_mission" &&
  cp "$cdx"/{campaign,delegation}.md "$identity_campaign/" &&
  cp "$cdxm/00-missao.md" "$identity_mission/" || exit 94

got=""
for identity_case in primary linked bare-linked; do
  identity_key="$REPO"
  case "$identity_case" in
    primary) identity_root="$REPO"; identity_dir="$cdx" ;;
    linked) identity_root="$cdxw"; identity_dir="$cdxwc" ;;
    bare-linked) identity_root="$identity_link"; identity_dir="$identity_campaign"; identity_key="$identity_bare" ;;
  esac
  {
    jq -cn --arg repo "$identity_key" '{event:"session",repo:$repo,mission:"codex-cost-mission",cost_usd:30}'
    jq -cn '{event:"session",repo:"/another-repo",mission:"codex-cost-mission",cost_usd:90}'
  } > "$identity_state/autonomy-log.jsonl"
  for identity_git in real old; do
    identity_path="$PATH"
    if [ "$identity_git" = old ]; then identity_path="$identity_shim:$PATH"; fi
    identity_report="$(CDPATH='' cd "$identity_root" &&
      PATH="$identity_path" CDPATH="$identity_cdpath" SDD_STATE_DIR="$identity_state" "$ROOT/bin/sdd" autonomy 2>&1)"
    [[ "$identity_report" == *"1 row(s) · $identity_key"* ]] \
      || got="${got:+$got; }$identity_case/$identity_git runner: $identity_report"
    PATH="$identity_path" CDPATH="$identity_cdpath" SDD_STATE_DIR="$identity_state" W_CWD="$REPO" worker budget "$identity_dir"
    [ "$W_RC" -eq 1 ] && [ "$W_OUT" = "$(camp_line 30.00 30.00 1 10)" ] \
      || got="${got:+$got; }$identity_case/$identity_git budget: rc $W_RC: $W_OUT $W_ERR"
  done
done
if [ -z "$got" ]; then
  pass 'codex cost: budget enforces the ceiling with the same repository key as the runner on both Git versions'
else
  fail 'codex cost: budget enforces the ceiling with the same repository key as the runner on both Git versions' \
    'rc 1 at US$ 30.00 in the primary checkout, linked worktree and linked worktree of a bare .git' "$got"
fi

got=""
for identity_failure in ambiguous unresolved; do
  PATH="$identity_shim:$PATH" BUDGET_GIT_SHIM="$identity_failure" SDD_STATE_DIR="$identity_state" W_CWD="$REPO" worker budget "$cdx"
  [ "$W_RC" -eq 1 ] && [ "$W_OUT" = 'no spend — cannot resolve the campaign Git common directory' ] \
    || got="${got:+$got; }$identity_failure: rc $W_RC: $W_OUT $W_ERR"
done
if [ -z "$got" ]; then
  pass 'codex cost: budget refuses ambiguous or unresolvable ledger identities'
else
  fail 'codex cost: budget refuses ambiguous or unresolvable ledger identities' \
    'rc 1 and a repository identity error in both cases' "$got"
fi

cp "$cdxw/.sdd/config.sh" "$BOX/codex-config"
printf '\nBUDGET_MISSION_USD=0.014\n' >> "$cdxw/.sdd/config.sh"
got=""
for amount in 0.013 0.014 0.015; do
  printf '{"event":"session","mission":"codex-cost-mission","cost_usd":%s}\n' "$amount" > "$cdxl/autonomy-log.jsonl"
  cdx_worker codex-run --mission "$cdxwm" --phase REVIEW
  if [ "$amount" = 0.013 ]; then
    [ "$W_RC" -eq 0 ] || got="${got:+$got; }$amount: rc $W_RC: $W_ERR"
  else
    [ "$W_RC" -eq 1 ] && [[ "$W_ERR" == *'mission ceiling — known USD'* ]] \
      || got="${got:+$got; }$amount: rc $W_RC: $W_ERR"
  fi
done
printf '{"event":"session","mission":"codex-cost-mission","cost_usd":%s}\n' 0.009 0.005 > "$cdxl/autonomy-log.jsonl"
cdx_worker codex-run --mission "$cdxwm" --phase REVIEW
[ "$W_RC" -eq 1 ] && [[ "$W_ERR" == *'mission ceiling — known USD'* ]] \
  || got="${got:+$got; }0.009 + 0.005: rc $W_RC: $W_ERR"
cp "$BOX/codex-config" "$cdxw/.sdd/config.sh"
cp "$cdxl/base" "$cdxl/autonomy-log.jsonl"
if [ -z "$got" ]; then
  pass 'codex cost: known spend reaches the mission ceiling without cent rounding'
else
  fail 'codex cost: known spend reaches the mission ceiling without cent rounding' \
    '0.013 allowed; 0.014 and 0.015 refused at a 0.014 cap' "$got"
fi

got=""
cdx_worker codex-plan "$cdxp" --lot L1
[ "$W_RC" -eq 0 ] || got="valid Codex terms: rc $W_RC: $W_OUT $W_ERR"
printf '%s\n' '{"event":' >> "$cdxl/autonomy-log.jsonl"
cdx_worker codex-plan "$cdxp" --lot L1
[ "$W_RC" -eq 1 ] && [[ "$W_ERR" == *'ledger'*'does not read'* ]] \
  || got="${got:+$got; }malformed ledger: rc $W_RC: $W_OUT $W_ERR"
cp "$cdxl/base" "$cdxl/autonomy-log.jsonl"
if [ "$(id -u)" -ne 0 ]; then
  mkdir "$cdxl/unreadable"
  cp "$cdxl/base" "$cdxl/unreadable/autonomy-log.jsonl"
  chmod 000 "$cdxl/unreadable"
  SDD_STATE_DIR="$cdxl/unreadable" W_CWD="$REPO" worker codex-plan "$cdxp" --lot L1
  denied_plan="$W_RC:$W_ERR"
  SDD_STATE_DIR="$cdxl/unreadable" W_CWD="$REPO" worker budget "$cdxp"
  chmod 700 "$cdxl/unreadable"
  if [[ "$denied_plan" == 1:*'ledger'*'does not read'* ]] && [ "$W_RC" -eq 1 ] \
      && [[ "$W_OUT" == *'ledger'*'does not read'* ]]; then
    pass 'codex cost: paid planning and public budget both refuse an inaccessible ledger'
  else
    fail 'codex cost: paid planning and public budget both refuse an inaccessible ledger' \
      'both rc 1 and ledger does not read' "plan $denied_plan; budget rc $W_RC: $W_OUT $W_ERR"
  fi
else
  printf '  skip  inaccessible ledger probe requires an unprivileged UID\n'
fi
for harness in claude legacy; do
  sed -i '/^allow_unknown_cost:/d' "$cdxp/delegation.md"
  if [ "$harness" = claude ]; then sed -i 's/^harness:.*/harness: claude/' "$cdxp/campaign.md"
  else sed -i '/^harness:/d' "$cdxp/campaign.md"; fi
  answer $'y\n'
  worker_from "$BOX/in" delegate "$cdxp"
  [ "$W_RC" -eq 0 ] || got="${got:+$got; }$harness signature: rc $W_RC: $W_OUT $W_ERR"
  cdx_worker allows "$cdxp" plan --lot L1
  [ "$W_RC" -eq 0 ] || got="${got:+$got; }$harness normal plan: rc $W_RC: $W_OUT $W_ERR"
  cdx_worker codex-plan "$cdxp" --lot L1
  [ "$W_RC" -eq 1 ] && [[ "$W_ERR" == *'must sign allow_unknown_cost: true'* ]] \
    || got="${got:+$got; }$harness Codex plan: rc $W_RC: $W_OUT $W_ERR"
done
if [ -z "$got" ]; then
  pass 'codex cost: paid planning requires Codex terms and a readable ledger before each turn'
else
  fail 'codex cost: paid planning requires Codex terms and a readable ledger before each turn' \
    'allow signed Codex, refuse corrupt ledger, and refuse Claude or legacy terms only for Codex' "$got"
fi

cat >> "$cdxl/autonomy-log.jsonl" <<'EOF'
{"event":"codex_launch","mission":"codex-cost-mission","engine":"codex","cost_usd":null,"launch_id":"open"}
{"event":"codex_launch","mission":"codex-cost-mission","engine":"codex","cost_usd":null,"launch_id":"finished"}
{"event":"session","mission":"codex-cost-mission","engine":"codex","cost_usd":null,"launch_id":"finished"}
EOF
cdx_worker budget "$cdx"
if [ "$W_RC" -eq 0 ] && [[ "$W_OUT" == *'4 unknown session(s)'* ]]; then
  pass 'codex cost: interrupted launches are visible and finished launches are not counted twice'
else
  fail 'codex cost: interrupted launches are visible and finished launches are not counted twice' \
    'rc 0 with two original unknown sessions plus one interrupted and one finished' "rc $W_RC: $W_OUT $W_ERR"
fi

# --- I1: publish complete NUL-delimited inventories only -------------------
got=""
nul_wt="$NR"$' linked\nmission '
nul_campaign="$NR/docs/campaigns/n-narrow"
git -C "$NR" worktree move "$NR-m" "$nul_wt" || got='fixture: cannot move the mission worktree'
four_ask "$nul_campaign" "$nul_wt"
want="budget: rc 0 'campaign US\$ 0.00 of 100.00 — 1 mission(s); mission cap US\$ 40' marks m
level: rc 0 'level pr — signed until $FAR' marks m
allows: rc 0 'allowed run at pr' marks m
next: rc 0 'approve L1 20990501-n-m — not approved: $nul_wt/$H/20990501-n-m/00-missao.md has aprovacao: ''' marks m
"
[ "$FOUR" = "$want" ] || got="${got:+$got; }complete list: $FOUR"

PATH="$BOX/gitshim:$PATH" SDD_GIT_SHIM=partial SDD_GIT_SHIM_PRIMARY="$NR" four_ask "$nul_campaign" "$nul_wt"
why="git -C $NR worktree list --porcelain -z failed (rc 17); requires Git with --porcelain -z support"
want="budget: rc 1 'no spend — $why' marks
level: rc 1 'level assisted — unread: $why' marks
allows: rc 1 'ask run needs pr, effective assisted — unread: $why' marks
next: rc 1 'stop - - — unread: $why' marks
"
[ "$FOUR" = "$want" ] || got="${got:+$got; }partial list: $FOUR"

sed -i 's/^level: pr$/level: full/' "$cdx/delegation.md"
answer $'y\n'
W_CWD="$REPO" worker_from "$BOX/in" delegate "$cdx"
[ "$W_RC" -eq 0 ] || got="${got:+$got; }fixture: cannot sign delegation for both paid verbs"
nul_codex_wt="$BOX/"$'codex linked\nwith trailing newline\n'
git -C "$REPO" worktree move "$cdxw" "$nul_codex_wt" || got="${got:+$got; }fixture: cannot move the Codex worktree"
nul_codex_mission="$nul_codex_wt/$H/codex-cost-mission"
cdx_worker codex-plan "$cdx" --lot L1
[ "$W_RC" -eq 0 ] || got="${got:+$got; }plan control: rc $W_RC: $W_ERR"
cdx_worker codex-run --mission "$nul_codex_mission" --phase REVIEW
[ "$W_RC" -eq 0 ] || got="${got:+$got; }run with newline checkout: rc $W_RC: $W_ERR"
for verb in codex-plan codex-run; do
  case "$verb" in
    codex-plan) args=("$cdx" --lot L1) ;;
    codex-run) args=(--mission "$nul_codex_mission" --phase REVIEW) ;;
  esac
  PATH="$BOX/gitshim:$PATH" SDD_GIT_SHIM=partial SDD_GIT_SHIM_PRIMARY="$REPO" cdx_worker "$verb" "${args[@]}"
  [ "$W_RC" -eq 1 ] && [[ "$W_ERR" == 'no cost exception — git -C '*'worktree list --porcelain -z failed (rc 17); requires Git with --porcelain -z support' ]] \
    || got="${got:+$got; }$verb partial list: rc $W_RC: $W_ERR"
done

# A primary path with a newline must reach the existing ledger identity guard, not be truncated
# into another checkout or fail as if the authoritative campaign were missing.
nul_primary="$BOX/"$'codex primary\nwith space '
nul_primary_campaign="$nul_primary/docs/campaigns/codex-cost"
nul_primary_mission="$nul_primary/$H/codex-cost-mission"
git init -q -b main "$nul_primary" || got="${got:+$got; }fixture: cannot create the Codex primary"
mkdir -p "$nul_primary_campaign" "$nul_primary_mission" "$nul_primary/.sdd"
cp "$cdx"/{campaign,delegation}.md "$nul_primary_campaign/"
cp "$cdxm/00-missao.md" "$nul_primary_mission/"
cp "$REPO/.sdd/config.sh" "$nul_primary/.sdd/config.sh"
for verb in codex-plan codex-run; do
  case "$verb" in
    codex-plan) args=("$nul_primary_campaign" --lot L1) ;;
    codex-run) args=(--mission "$nul_primary_mission" --phase REVIEW) ;;
  esac
  cdx_worker "$verb" "${args[@]}"
  [ "$W_RC" -eq 1 ] && [ "$W_ERR" = 'no spend — cannot resolve the campaign Git common directory' ] \
    || got="${got:+$got; }$verb newline primary: rc $W_RC: $W_ERR"
done

if [ -z "$got" ]; then
  pass 'nul worktree inventory is complete'
else
  fail 'nul worktree inventory is complete' \
    'exact checkout paths reach all consumers; partial listings refuse with the Git status' "$got"
fi

# The config's child must see the signed cap, just as it would under the runner's launch.
# Advance the clock when the worker sources the pager config, after the first expiry check.
got=""
d="$(cap_world child-cap '')"
cat > "$BOX/cap-child-cap/.sdd/config.sh" <<'EOF'
BUDGET_MISSION_USD=$(bash -c 'printf %s "${BUDGET_MISSION_USD:-150}"')
EOF
budget_is 'cap read by a child' 0 'campaign US$ 0.00 of 100.00 — 0 mission(s); mission cap US$ 40' "$d"

d="$(cap_world final-clock '')"
sed -i 's/^level: pr$/level: full/' "$d/delegation.md"
set_lots "$d/campaign.md" L1:- L2:plan
sign "$d"
cat > "$BOX/cap-final-clock/.sdd/config.sh" <<'EOF'
ON_ESCALATION_CMD=true
: > "$SDD_CLOCK_MARK"
EOF
clock_mark="$BOX/clock-mark"
mkdir "$BOX/clock"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$(command -v date)"
  cat <<'SHIM'
if [ "$#" -eq 1 ] && [ "$1" = '+%Y-%m-%d %H:%M' ]; then
  if [ -e "$SDD_CLOCK_MARK" ]; then printf '%s\n' "$SDD_CLOCK_AFTER"
  else printf '%s\n' '2099-12-31 23:57'; fi
  exit 0
fi
exec "$real" "$@"
SHIM
} > "$BOX/clock/date"
chmod +x "$BOX/clock/date"
for entry in L1:full L2:plan; do
  lot="${entry%:*}"; lv="${entry#*:}"
  rm -f "$clock_mark"
  PATH="$BOX/clock:$PATH" SDD_CLOCK_MARK="$clock_mark" SDD_CLOCK_AFTER='2099-12-31 23:58' \
    allows_is "$lot still valid" 0 "allowed plan at $lv" "$d" plan --lot "$lot"
  [ -f "$clock_mark" ] || got="${got:+$got; }$lot valid: pager config was not read"
  rm -f "$clock_mark"
  PATH="$BOX/clock:$PATH" SDD_CLOCK_MARK="$clock_mark" SDD_CLOCK_AFTER="$FAR" \
    allows_is "$lot expires during the read" 1 \
      "ask plan needs plan, effective assisted — expired: $FAR is not after $FAR" "$d" plan --lot "$lot"
  [ -f "$clock_mark" ] || got="${got:+$got; }$lot at expiry: pager config was not read"
done
rm -f "$clock_mark"
PATH="$BOX/clock:$PATH" SDD_CLOCK_MARK="$clock_mark" SDD_CLOCK_AFTER="$FAR" SDD_WORKER_NOW="$FAR" \
  level_is 'already expired' "level assisted — expired: $FAR is not after $FAR" "$d"
[ ! -e "$clock_mark" ] || got="${got:+$got; }already expired: pager config was read"

if [ -z "$got" ]; then
  pass 'permission reflects exported cap and final clock'
else
  fail 'permission reflects exported cap and final clock' \
    'the child sees the signed cap; both lots allow before expiry and ask at expiry; already expired skips the config' "$got"
fi

# --- I5: the public stop procedure ------------------------------------------------------------
# Run the examples from the command with a changing verb and a pager that only records its input.
stop_example() {
  awk -v want="$1" '
    /^```bash$/ { n++; on = (n == want); next }
    /^```$/ { on = 0; next }
    on'
}
stop_capture="$(section "$COMMAND" 'The loop' | stop_example 1)"
stop_report="$(section "$COMMAND" 'The five stops' | stop_example 1)"
stop_run="$(act_of "$COMMAND" run | stop_example 4)"
stop_box="$BOX/stop"
mkdir -p "$stop_box/.sdd" "$stop_box/campaign"
cat > "$stop_box/.sdd/config.sh" <<'STOP_CONFIG'
PROJECT_NAME=stop-fixture
ON_ESCALATION_CMD='printf "%s\n" "$SDD_REASON" "$SDD_PHASE" "$SDD_MISSION" "$SDD_PROJECT" "$SDD_GATE_WHY" >> pager'
STOP_CONFIG
got=""
if [ -z "$stop_capture" ] || [ -z "$stop_run" ]; then
  got='the public loop does not capture its verdict, or run does not classify its retained log'
else
  for stop_case in budget next mission phase unreadable ambiguous; do
    case "$stop_case" in
      budget) stop_act=budget; stop_reason=no-room; stop_rc=1; stop_why="no room — the owner's settings leave US\$ 10" ;;
      next) stop_act=next; stop_reason=next-stop; stop_rc=1; stop_why='stop L1 — missing mission' ;;
      mission) stop_act=run; stop_reason='mission-ceiling'; stop_rc=3
        stop_why='sdd run stop: mission-ceiling — mission budget: US$ 60.00 spent against BUDGET_MISSION_USD=60' ;;
      phase) stop_act=run; stop_reason='phase-ceiling'; stop_rc=3
        stop_why='sdd run stop: phase-ceiling — PR: missing pr_url' ;;
      unreadable|ambiguous) stop_act=run; stop_reason=indeterminate; stop_rc=3
        stop_why='runner stop cause indeterminate (run.log)' ;;
    esac
    if ! (
      CDPATH='' cd "$stop_box" || exit 1
      act="$stop_act" campaign_dir=campaign lot=L1 mission=stop-mission log=run.log
      : > calls; : > pager; : > "$campaign_dir/journal.md"
      sdd-worker() {
        printf '%s\n' "$*" >> calls
        if [ "$(wc -l < calls)" -eq 1 ]; then
          printf '%s\n' "$stop_why" 'secondary diagnostic' >&2
          return "$stop_rc"
        fi
        printf '%s\n' 'campaign US$ 0 of 500'
      }
      if [ "$act" = run ]; then
        case "$stop_case" in
          unreadable) printf '%s\n' 'budget-exhausted' 'sdd run stop: mission-ceiling —   ' ;;
          ambiguous) printf '%s\n' 'sdd run stop: phase-ceiling — PR: missing pr_url' \
                                  'sdd run stop: mission-ceiling — mission budget: US$ 60.00' ;;
          *) printf '%s\n' "$stop_why" ;;
        esac > "$log"
        printf 'sdd run rc=%s\n' "$stop_rc" >> "$log"
        eval "$stop_run" || exit 1
        [ ! -s calls ] && [ "$reason" = "$stop_reason" ] || exit 1
      else
        eval "$stop_capture" || exit 1
        reason="$stop_reason"
      fi
      [ "$rc" = "$stop_rc" ] && [ "$why" = "$stop_why" ] || exit 1
      eval "$stop_report" || exit 1
      [ "$(wc -l < campaign/journal.md)" -eq 1 ] &&
        [[ "$(cat campaign/journal.md)" == *" · L1 · $act · $reason (rc $rc) — $stop_why" ]] || exit 1
      if [ "$act" = run ]; then
        [ ! -s pager ]
      else
        [ "$(cat calls)" = "$act campaign" ] &&
          [ "$(cat pager)" = "$(printf '%s\n' "$reason" "$act" "$mission" stop-fixture "$stop_why")" ]
      fi
    ); then
      got="${got:+$got; }$stop_case"
    fi
  done
fi
if [ -z "$got" ]; then
  pass 'stop preserves cause and original line'
else
  fail 'stop preserves cause and original line' \
    'one decision per verb, same line in journal and pager, distinct run causes and no duplicate page' "$got"
fi

rendered_stop="$(act_of "$rendered_worker_command" run | stop_example 4)"
rendered_stop_line='sdd run stop: mission-ceiling — recorded mission budget'
if ! (
  [ -n "$rendered_stop" ] || exit 1
  log="$stop_box/rendered-run.log"
  printf '%s\n' "$rendered_stop_line" 'sdd run rc=3' > "$log"
  eval "$rendered_stop" &&
    [ "$rc" = 3 ] && [ "$reason" = mission-ceiling ] && [ "$why" = "$rendered_stop_line" ]
); then
  rendered_pr_error="${rendered_pr_error:+$rendered_pr_error; }stop did not preserve the recorded cause"
fi
if [ -z "$rendered_pr_error" ]; then
  pass 'rendered worker preserves PR arguments and awk input'
else
  fail 'rendered worker preserves PR arguments and awk input' \
    'publish to the requested PR with the mission receipts and report the exact stop line' "$rendered_pr_error"
fi

if got="$(grep -nE '\$[0-9]' "$COMMAND")"; then
  fail 'worker command avoids unbraced numeric parameters' 'no bare dollar-digit references' "$got"
else
  pass 'worker command avoids unbraced numeric parameters'
fi

# --- Mission R19: the fields must reach the pager ------------------------------------------------
pager_call_missing() (
  CDPATH='' cd "$stop_box" || exit 1
  unset SDD_REASON SDD_PHASE SDD_MISSION SDD_PROJECT SDD_GATE_WHY
  act=next mission=stop-mission reason=next-stop lot=L1 campaign_dir=campaign rc=1
  why="stop L1 — the owner's settings leave US\$ 10"
  : > pager
  eval "$(section "$1" 'The five stops' | stop_example 1)" &&
    [ "$(cat pager)" = "$(printf '%s\n' "$reason" "$act" "$mission" stop-fixture "$why")" ] ||
    printf '%s\n' "$pager_missing"
)

pager_missing='stops: pager did not receive the five fields exactly once'
got="$(pager_call_missing "$COMMAND")"
control 'no project in the call' pager_call_missing "$pager_missing" 's/ SDD_PROJECT="\${PROJECT_NAME:-}"//'
control 'no phase in the call' pager_call_missing "$pager_missing" 's/ SDD_PHASE="\$act"//'
control 'project only beside the call' pager_call_missing "$pager_missing" 's/ SDD_PROJECT="\${PROJECT_NAME:-}"//
/^## The five stops$/a\
SDD_PROJECT="${PROJECT_NAME:-}"'
control 'project only as a comment in the pager fence' pager_call_missing "$pager_missing" \
  's/ SDD_PROJECT="\${PROJECT_NAME:-}"//
/^[[:blank:]]*( \. \.sdd\/config\.sh/ i\
  # SDD_PROJECT="${PROJECT_NAME:-}"'
control 'phase only in another command in the pager fence' pager_call_missing "$pager_missing" \
  's/ SDD_PHASE="\$act"//
/^[[:blank:]]*( \. \.sdd\/config\.sh/ i\
  : SDD_PHASE="$act"'
control 'no reason in the call' pager_call_missing "$pager_missing" 's/ SDD_REASON="\$reason"//'
control 'no mission in the call' pager_call_missing "$pager_missing" 's/SDD_MISSION="\$mission" //'
control 'why rewritten in the call' pager_call_missing "$pager_missing" 's/SDD_GATE_WHY="\$why"/SDD_GATE_WHY="rewritten"/'
if [ -z "$got" ]; then
  pass 'worker pager checks the invocation that sends the event'
else
  fail 'worker pager checks the invocation that sends the event' \
    'one delivery with the five original fields, and no credit for fields outside the call' "$got"
fi

# --- I13: run the public launch block with a recording sdd --------------------------------------
launch_block="$(act_of "$COMMAND" run | stop_example 1)"
launch_box="$BOX/launch"
launch_campaign="$(cap_world launch '')"
launch_worktree="$BOX/cap-launch"
mkdir -p "$launch_box/bin"
cat > "$launch_box/bin/sdd" <<'SHIM'
#!/usr/bin/env bash
printf '%s|%s|%s|%s|%s|%s|%s\n' "$*" "$PWD" "${PHASE_ENGINE:-}" \
  "${BUDGET_MISSION_USD:-}" "${SDD_DELEGATED_MISSION_CAP_USD:-}" "${CLAUDECODE:-}" "$$" >> "$LAUNCH_TRACE"
case "$*" in
  preflight)
    printf '%s\n' 'fixture preflight' "$PREFLIGHT_MARK"
    if [ "$PREFLIGHT_DRIFT" = yes ]; then printf '# changed during preflight\n' >> .sdd/config.sh; fi
    exit "$PREFLIGHT_RC" ;;
  'run launch-mission') [[ "$#" = 2 && "$1" = run && "$2" = launch-mission ]] ;;
  *) exit 92 ;;
esac
SHIM
chmod +x "$launch_box/bin/sdd"
got=""
sign "$launch_campaign"
worker budget "$launch_campaign"
launch_cap="${W_OUT##*mission cap US\$ }"
[ "$W_RC" -eq 0 ] && [ "$launch_cap" = 40 ] || got="fixture budget: rc $W_RC, $W_OUT"
# The preflight marker is separate from the sensor's own ok prefix.
preflight_ok='  ok'
resume_launch_errors=
preflight_resume='  warn  resume launch-mission: TEST_CMD failed (rc 1); pending fixes: F1 R2; output: /fixture/preflight.log'
for launch_case in claude claude-red codex-kit codex-red codex-no-suite codex-target restart drift rendered \
  resume-valid resume-other resume-no-ids resume-bad-id resume-no-log resume-no-rc resume-red resume-scaffold; do
  engine=codex kit_mission=true expected_config_hash=
  preflight_rc=0 marker="$preflight_ok   TEST_CMD ran green (tests/run-all.sh)" drift=no expected_rc=0
  launch_case_errors=
  launch_example="$launch_block"
  printf '\n' > "$launch_worktree/.sdd/config.sh"
  case "$launch_case" in
    claude) engine=claude; marker= ;;
    claude-red) engine=claude; marker=; preflight_rc=7; expected_rc=7 ;;
    codex-red) preflight_rc=7; expected_rc=7 ;;
    codex-no-suite) marker='warning: no TEST_CMD ran green'; expected_rc=1 ;;
    codex-target) kit_mission=false; marker= ;;
    resume-valid) marker="$preflight_resume" ;;
    resume-other) marker="${preflight_resume/launch-mission/other-mission}"; expected_rc=1 ;;
    resume-no-ids) marker="${preflight_resume/F1 R2/}"; expected_rc=1 ;;
    resume-bad-id) marker="${preflight_resume/R2/I2}"; expected_rc=1 ;;
    resume-no-log) marker="${preflight_resume%; output:*}"; expected_rc=1 ;;
    resume-no-rc) marker="${preflight_resume/ (rc 1)/}"; expected_rc=1 ;;
    resume-red) marker="$preflight_resume"; preflight_rc=7; expected_rc=7 ;;
    resume-scaffold)
      marker='  warn  TEST_CMD failed and package.json does not exist yet (npm test)'; expected_rc=1 ;;
    restart|drift)
      expected_config_hash="$(git hash-object --no-filters -- "$launch_worktree/.sdd/config.sh")"
      if [ "$launch_case" = drift ]; then drift=yes; expected_rc=1; fi ;;
    rendered) launch_example="$(act_of "$rendered_worker_command" run | stop_example 1)" ;;
  esac
  : > "$launch_box/trace"
  rm -f "$launch_box/run.log"
  launch_rc=0
  (
    # Even a broken block must not leave a test child behind.
    trap 'wait' EXIT
    export PATH="$launch_box/bin:$PATH" PHASE_ENGINE=claude CLAUDECODE=fixture
    export BUDGET_MISSION_USD=99 SDD_DELEGATED_MISSION_CAP_USD=99
    export LAUNCH_TRACE="$launch_box/trace" PREFLIGHT_RC="$preflight_rc" PREFLIGHT_MARK="$marker" PREFLIGHT_DRIFT="$drift"
    export engine kit_mission expected_config_hash
    worktree="$launch_worktree" cap="$launch_cap" mission=launch-mission log="$launch_box/run.log"
    campaign_dir="$launch_campaign" lot=L1 mission_dir="$worktree/docs/handoffs/$mission"
    if [ "$launch_case" = codex-kit ]; then
      git() {
        if [ "$*" = 'hash-object --no-filters -- .sdd/config.sh' ]; then
          printf 'config hash|%s\n' "$PWD" >> "$LAUNCH_TRACE"
        fi
        command git "$@"
      }
    fi
    sdd-worker() {
      case "$1" in
        next) printf '%s\n' "run $lot $mission — approved" ;;
        run-grant) [ "$4" = "$mission_dir" ] && printf '%s\n' '40 0123456789ab' ;;
        *) return 92 ;;
      esac
    }
    eval "$launch_example" > "$launch_box/pid" || exit $?
    pid="$(cat "$launch_box/pid")"
    [[ "$pid" =~ ^[1-9][0-9]*$ ]] && [ "$pid" = "$!" ] && wait "$pid" || exit 92
    [ "$(cat "$log")" = 'sdd run rc=0' ] || exit 92
  ) 2> "$launch_box/preflight" || launch_rc=$?
  expected="preflight|$launch_worktree|$engine|||"
  if [ "$launch_case" = codex-kit ]; then
    hash_trace="config hash|$launch_worktree"
    expected="$hash_trace"$'\n'"$expected"$'\n'"$hash_trace"
  fi
  if [ "$expected_rc" = 0 ]; then
    expected+=$'\n'"run launch-mission|$launch_worktree|$engine|40|40|"
  elif [ -s "$launch_box/pid" ] || [ -e "$launch_box/run.log" ]; then
    launch_case_errors="$launch_case returned a PID or created a run log on refusal"
  fi
  trace="$(sed -E 's/\|[1-9][0-9]*$//' "$launch_box/trace")"
  if [ "$launch_rc" = "$expected_rc" ] && [ "$trace" = "$expected" ] &&
     grep -qxF 'fixture preflight' "$launch_box/preflight" &&
     { [[ "$launch_case" != resume-* ]] || grep -xF -- "$marker" "$launch_box/preflight" >/dev/null; }; then
    if [ "$launch_case" = rendered ]; then
      pass 'rendered run passes the selected mission'
    fi
  else
    launch_observed="rc $launch_rc, calls: $(cut -d '|' -f 1 "$launch_box/trace" | paste -sd ,)"
    if [ "$launch_case" = rendered ]; then
      fail 'rendered run passes the selected mission' 'sdd run launch-mission' "$launch_observed"
    else
      launch_case_errors="${launch_case_errors:+$launch_case_errors; }$launch_case ($launch_observed)"
    fi
  fi
  if [ -n "$launch_case_errors" ]; then
    if [[ "$launch_case" == resume-* ]]; then
      resume_launch_errors="${resume_launch_errors:+$resume_launch_errors; }$launch_case_errors"
    else
      got="${got:+$got; }$launch_case_errors"
    fi
  fi
done
if [ -z "$resume_launch_errors" ]; then
  pass 'launch accepts only the selected resume'
else
  fail 'launch accepts only the selected resume' 'one runner call for valid evidence and none on refusal' "$resume_launch_errors"
fi
if [ -z "$got" ]; then
  pass 'run launch requires successful worktree preflight'
else
  fail 'run launch requires successful worktree preflight' \
    'preflight in the mission worktree and engine, with one PID and the signed cap only on success' "$got"
fi

# --- R13: recheck admission after the public preflight and runner gates ----------------------
if got="$(python3 "$ROOT/tests/check-worker-admission.py" "$ROOT" 2>&1)"; then
  pass 'runner admission revalidates delegation and cap after gates'
else
  fail 'runner admission revalidates delegation and cap after gates' \
    'revalidate the selected run before its PID and the Claude cap before each session' "$got"
fi

# --- R27: bind the session cap to the grant that authorized admission -----------------------
if got="$(python3 "$ROOT/tests/check-worker-admission.py" "$ROOT" grant 2>&1)"; then
  pass 'launch caps come from the same signed grant as admission'
else
  fail 'launch caps come from the same signed grant as admission' \
    'one signed cap and digest, and current authority after gates and before every session' "$got"
fi

# Compare an ordinary subtotal before formatting it for the operator.
normal_journal="$BOX/normal-mission-journal"
mission_cost_fixture="$BOX/mission-cost-function.sh"
printf '%s\n' 'EXEC cost_usd=0.401' 'EXEC cost_usd=0.395' > "$normal_journal"
sed -n '/^mission_cost_usd() {/,/^}/p' "$ROOT/bin/sdd" > "$mission_cost_fixture"
cost_rc=0
cost_display="$(
  export PIPELINE_LOG="$normal_journal"
  # shellcheck disable=SC1090
  . "$mission_cost_fixture"
  mission_cost_usd 0.80
)" || cost_rc=$?
if [ "$cost_rc" -eq 0 ] && [ "$cost_display" = $'0\t0.80' ]; then
  pass 'runner compares journal spend before display formatting'
else
  fail 'runner compares journal spend before display formatting' \
    'successful measurement below the cap and display 0.80' "rc $cost_rc, display $cost_display"
fi

# --- I14: run the dispatch and wait from the public command -------------------------------------
ahead_rc=0
got="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" 2>&1)" || ahead_rc=$?
if grep -qxF 'ahead journey verified' <<< "$got"; then
  pass 'authorized ahead planning starts once before wait'
else
  fail 'authorized ahead planning starts once before wait' \
    'one reserved planner before wait, resume before materialization, and approval only after revalidation' "$got"
fi
if [ "$ahead_rc" -eq 0 ]; then
  pass 'ahead planner receives the canonical queue outside its base'
else
  fail 'ahead planner receives the canonical queue outside its base' \
    'the first relay turn points to the primary campaign file and names the reserved lot' "$got"
fi

# --- R3: the local source must remain recoverable up to dispatch --------------------------------
if got="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --owner-request 2>&1)"; then
  pass 'ahead planning refuses stale owner request references'
else
  fail 'ahead planning refuses stale owner request references' \
    'only a recoverable reference can start the relay, without replacing the runner verdict' "$got"
fi

# --- R5: distinguish a real fence or comment from markup before a valid heading -----------------
got=
for markup_case in plain ordinary closed-comment same-line-comment comment-in-fence indented-comment \
                   commented-heading unclosed-comment backtick-info tilde-info; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'valid markdown owner request survives preceding markup'
else
  fail 'valid markdown owner request survives preceding markup' \
    'one turn before wait for a visible heading, none inside a fence or comment, and the same runner verdict' "$got"
fi

# --- R6: a list fence ends with its list item, and its content is not Markdown -------------------
got=
for markup_case in list-fenced-comment-marker duplicate-after-list-code list-content-after-blank list-closed-fence \
                   list-longer-fence ordered-list-fence ordered-cannot-interrupt ordered-can-interrupt \
                   ordered-after-heading ordered-after-comment ordered-after-code ordered-after-blank \
                   ordered-after-invalid-fence tabbed-list-fence list-invalid-backticks root-list-not-closer; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request distinguishes unique and duplicate headings after list code'
else
  fail 'owner request distinguishes unique and duplicate headings after list code' \
    'one turn before wait for a unique visible heading, none for hidden or duplicate headings, and the same runner verdict' "$got"
fi

# --- R7: raw HTML can contain apparent fences without opening fenced code -----------------------
got=
for markup_case in html-before-unique html-before-duplicate html-before-comment html-heading-before-blank \
                   html-indented-opener \
                   html-heading-after-space-blank html-inside-fence html-inside-indented-code html-before-ordered-fence \
                   html-custom-tag html-custom-end-tag html-inline-custom-tag html-custom-prefix-is-not-block-tag \
                   html-tag-followed-by-text html-script html-script-before-close-hidden html-processing html-declaration html-cdata; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request ignores list fence lookalikes in raw html'
else
  fail 'owner request ignores list fence lookalikes in raw html' \
    'one turn before wait for a unique visible heading, none for hidden or duplicate headings, and the same runner verdict' "$got"
fi

# --- R8: raw HTML cannot consume a heading after its list item ends ------------------------------
got=
for markup_case in html-list-end-unique html-list-end-duplicate html-list-end-script html-list-still-inside \
                   html-list-ordered-dedent html-list-after-blank html-list-indented-script html-list-start-custom-tag \
                   html-list-ordered-cannot-interrupt html-list-ordered-can-interrupt html-root-after-list \
                   html-nested-list-dedent html-root-after-thematic-break html-root-after-fenced-list \
                   html-root-contains-fake-list; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request bounds raw html by its list item'
else
  fail 'owner request bounds raw html by its list item' \
    'one turn before wait only for a unique visible heading, with the same runner verdict' "$got"
fi

# --- R9: compact nested items end their own raw HTML ------------------------------------------
got=
for markup_case in compact-nested-unique compact-nested-duplicate compact-nested-closed compact-nested-still-inside \
                   expanded-nested-unique expanded-nested-duplicate; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request bounds raw html by its compact nested list item'
else
  fail 'owner request bounds raw html by its compact nested list item' \
    'one turn before wait only for a unique visible heading, with the same runner verdict' "$got"
fi

# --- R10: paragraph indentation is relative to its list item ---------------------------------
got=
for markup_case in compact-paragraph-unique compact-paragraph-duplicate \
                   compact-html-after-blank compact-html-after-indented-code; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request preserves paragraph after compact nested html'
else
  fail 'owner request preserves paragraph after compact nested html' \
    'one turn before wait for a unique visible heading, with the same runner verdict' "$got"
fi

# --- R11: compact list scanning must not revisit every suffix --------------------------------
got=
for markup_case in compact-scale-hyphens compact-scale-pluses compact-scale-thematic compact-scale-thematic-in-item; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    got="${got:+$got$'\n'}$markup_case: $result"
  fi
done
if [ -z "$got" ]; then
  pass 'owner request bounds compact list scan before wait'
else
  fail 'owner request bounds compact list scan before wait' \
    'bounded scan work and unchanged dispatch, wait and runner verdict' "$got"
fi

# --- R12: a thematic break ends the paragraph before the next HTML block -----------------------
thematic_failures=
for markup_case in thematic-after-html-{hidden,visible,duplicate,root-duplicate,hyphens,underscores,in-item}; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    thematic_failures="${thematic_failures:+$thematic_failures$'\n'}$markup_case: $result"
  fi
done
if [ -z "$thematic_failures" ]; then
  pass 'owner request treats thematic breaks as paragraph boundaries before html'
else
  fail 'owner request treats thematic breaks as paragraph boundaries before html' \
    'one turn before wait only for a unique visible heading, with the same runner verdict' "$thematic_failures"
fi

# --- R18: ATX uniqueness includes list items and the wrapper works outside the kit -------------
atx_failures=
for markup_case in atx-{list-unique,list-duplicate,nested-unique,nested-continuation,indented-code,nested-fence,ordered-paragraph}; do
  if ! result="$(python3 "$ROOT/tests/check-worker-ahead.py" "$ROOT" --preceding-markup "$markup_case" 2>&1)"; then
    atx_failures="${atx_failures:+$atx_failures$'\n'}$markup_case: $result"
  fi
done
if ! result="$( (CDPATH='' cd "$BOX" && python3 "$ROOT/tests/check-worker-ahead.py") 2>&1)" ||
   [ "$result" != 'ahead journey verified' ]; then
  atx_failures="${atx_failures:+$atx_failures$'\n'}default root: $result"
fi
if [ -z "$atx_failures" ]; then
  pass 'ahead planning counts container relative owner headings'
else
  fail 'ahead planning counts container relative owner headings' \
    'unique visible ATX heading starts once before wait, and the CLI works with or without a root argument' "$atx_failures"
fi

# --- F1: both resumes must reach the same relay if a peer reserves it during authorization -------
if got="$(python3 "$ROOT/tests/check-worker-lookahead-race.py" 2>&1)"; then
  pass 'concurrent resume reuses the validated reservation'
else
  fail 'concurrent resume reuses the validated reservation' \
    'one relay start, status on resume, and no relay calls for a missing or mismatched reservation' "$got"
fi

# --- Review verification: fixture reads and empty stdout are part of the contract ---------------
verification_failures=""
serve verification-pages
fx="$BOX/ghfx/verification-pages"
printf '["first"]' > "$fx/comments.1"
printf '["second"]' > "$fx/comments.2"
fixture_comments() (
  CDPATH='' cd "$RR" || exit
  GHFX="$fx" "$BOX/stub-ready/gh" api --paginate "repos/j0ruge/fixture/issues/$PRN/comments"
)
fixture_rc=0
fixture_out="$(fixture_comments)" || fixture_rc=$?
[[ "$fixture_rc" == 0 && "$fixture_out" == '["first"]["second"]' ]] ||
  verification_failures="fixture pages: rc $fixture_rc, stdout '$fixture_out'"
rm "$fx/comments.2"
fixture_rc=0
fixture_out="$(fixture_comments 2> "$fx/read-error")" || fixture_rc=$?
[[ "$fixture_rc" == 1 && "$fixture_out" == '["first"]' ]] &&
  grep -qF -- "$fx/comments.2" "$fx/read-error" ||
  verification_failures+=" missing second page: rc $fixture_rc, stdout '$fixture_out'"
if ! (
  got=""
  worker() {
    printf '%s' "$fixture_stdout" > "$BOX/out"
    W_RC="$fixture_worker_rc" W_OUT="$(cat "$BOX/out")" W_ERR='fixture read error'
  }
  fixture_worker_rc=3 fixture_stdout=''
  ready_is 'no act on read error' 3 '' verification-pages
  [ -z "$got" ] || exit 1
  for fixture_stdout in 'unexpected act' $'\n'; do
    got=""
    ready_is 'stray output' 3 '' verification-pages
    [[ "$got" == 'stray output:'* ]] || exit 1
  done
  got=""
  fixture_worker_rc=0 fixture_stdout=''
  ready_is 'wrong status' 3 '' verification-pages
  [[ "$got" == 'wrong status:'* ]]
); then
  verification_failures+=" the ready assertion did not distinguish status or empty stdout from a stray act"
fi
if [ -z "$verification_failures" ]; then
  pass 'worker verification checks exit status output and order'
else
  fail 'worker verification checks exit status output and order' \
    'fixture pages in order, missing page fails, and no stray output allowed on read error' "$verification_failures"
fi

if python3 -B "$ROOT/tests/check-worker-headless.py" lifecycle; then
  pass 'headless campaign ownership and recovery'
else
  fail 'headless campaign ownership and recovery' 'lifecycle exits 0' 'lifecycle failed'
fi
if python3 -B "$ROOT/tests/check-worker-headless.py" full; then
  pass 'headless campaign completes two lots and stops safely'
else
  fail 'headless campaign completes two lots and stops safely' 'full exits 0' 'full failed'
fi

# --- verdict ------------------------------------------------------------------------------------
if [ "$PROBES" -lt "$PROBE_FLOOR" ]; then
  printf '  FAIL  probe floor shrank to %d, expected at least %d — did a block stop being dispatched?\n' \
    "$PROBES" "$PROBE_FLOOR" >&2
  exit 93
fi
if [ "$fails" -eq 0 ]; then printf '  ok    worker verbs: %d probe(s)\n' "$PROBES"; exit 0; fi
printf '  FAIL  %d probe(s) failed\n' "$fails" >&2
exit 1
