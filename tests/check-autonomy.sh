#!/usr/bin/env bash
# Sensor for the autonomy ledger — the series the kaizen judge (I13.3) will read.
#
# The ledger records FACTS, never a score, and its value is entirely in being trustworthy: a row
# that should not exist (a projection, a fixture) poisons a metric that decides whether the kit
# graduates. So the assertions here are mostly about what must NOT be written.
#
# Hermetic: `claude` is stubbed, the PR recheck probe uses a local `gh` stub, and SDD_STATE_DIR
# points at a scratch directory of this test's own. Runs INSIDE mutants (unlike
# check-preflight), because the mutations that sabotage the writer have to kill the sandbox suite —
# guarded, they would score a point for nothing.
#
# DECLARED LIMIT (D15), moved here from TODO.md (issue #544): the REVIEW-retry hat probe recorded one
# session instead of two ONCE (2026-11-30), and never again. A false red. If it returns, print the
# reason of the first stop before counting the hats.
#
# DECLARED LIMIT (D15), moved here from TODO.md: this file was observed red ONCE, intermittently,
# in a kit mission of 2026-08-16, and the cause recorded then ("log name collision in a
# repo that versions .sdd/logs/") was refuted — `sdd install` runs before any log exists and
# ignores .sdd/logs/, and same-second log names are the norm with a clean tree. Not reproduced in
# 152 runs. Measure again before fixing anything; `%N` in the log name would be a no-op.
#
# Usage: tests/check-autonomy.sh   (exit 0 = the ledger tells the truth)

set -uo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-autonomy-XXXXXX")"
MISSION="20260101-fixture"
fails=0
# load_config keeps an exported EFFORT_* when the file sets none, and the effort pair below reads
# `effort=settings` off a fixture with no EFFORT_* in its config: a run launched as
# `EFFORT_EXEC=xhigh sdd run` handed its own gate a suite red on that line (L2, 2026-11-20). Cleared
# by prefix, so a phase key the runner adds later is cleared with no list to edit; armed first, so
# dropping the clear turns the pair red on every machine, not only where a launch exports one.
export EFFORT_EXEC=xhigh EFFORT_QA=xhigh EFFORT_REVIEW=xhigh EFFORT_DOCS=xhigh EFFORT_PUBLISH=xhigh
while IFS= read -r effort_var; do unset "$effort_var"; done < <(compgen -v EFFORT_)

# Everything this file writes that is NOT part of the target repo lives here, deliberately OUTSIDE
# $FIX — which becomes the fixture's git working tree below. The instrument must not end up inside
# the thing it measures: the moving stub further down runs `git add -A`, so a state directory under
# $FIX would get the ledger COMMITTED into the repo under test, `state_fingerprint` (git HEAD +
# mission dir + checkpoint md5) could then move because the LEDGER was written rather than because
# the session did anything, and the tree this file asserts about would end dirty. It is also the
# exact configuration the ledger's own design forbids (see the comment above autonomy_log_path in
# bin/sdd, and `SDD_STATE_DIR` in config/schema.md). Same choice, same reason, as check-gates.sh
# and check-dry-run.sh — which is why the two assertions at the end of this file pin it.
OUTSIDE="$(mktemp -d "${TMPDIR:-/tmp}/sdd-autonomy-outside-XXXXXX")"
trap 'stop_page_server 2>/dev/null; rm -rf "$FIX" "$OUTSIDE"' EXIT

sdd_fixture_plain_kit "$ROOT" "$OUTSIDE/fixture-kit" || exit 1
SDD="$OUTSIDE/fixture-kit/bin/sdd"

pass() { printf '  ok    %s\n' "$1"; }
# Inside a mutant the first red assertion is the verdict: fail() ends the sensor there, AFTER
# printing, so the mutant's log still names it. The census in check-health.sh holds all nine.
fail() { printf '  FAIL  %s\n         expected: %s\n         got:      %s\n' "$1" "$2" "$3" >&2
         fails=$((fails + 1)); [ -z "${SDD_MUTANT:-}" ] || exit 1; }
assert_eq() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "$2" "$3"; fi }

# num_before <text> <literal-that-follows-the-number, as an ERE> -> the integer, or "" if absent.
# One `grep -m1 -oE`, nothing piped after it: the match is trimmed with bash's own `${m%% *}`
# instead of a second process. That sidesteps the pipefail/SIGPIPE trap this repo warns about
# (`printf | grep -q` returns 141 when grep finds a match and closes the pipe before the writer is
# done) — there is no writer here for a downstream reader to cut off.
num_before() {
  local m; m="$(grep -m1 -oE "[0-9]+ $2" <<< "$1")"
  printf '%s' "${m%% *}"
}

# sum_sessions <reader output> -> total of every "N session(s)" occurrence (one per kit_sha row).
# A single awk process reading the whole herestring, same reason as num_before: no pipe, no
# early-exiting reader on the other end of one.
sum_sessions() {
  awk '{ while (match($0, /[0-9]+ session\(s\)/)) {
           s += substr($0, RSTART, RLENGTH) + 0
           $0 = substr($0, RSTART + RLENGTH)
         } }
       END { print s + 0 }' <<< "$1"
}

# sum_escalations <reader output> -> total of every "  <kit_sha>  <kind>: N" line. The leading
# kit_sha is optional in this pattern ON PURPOSE: this helper's job is to COUNT rows for the
# bucket sum, and pinning the shape belongs to the axis assertions further down — a helper that
# did both would report "0 escalations" on a shape change and blame the wrong bucket. Either way
# the pattern stays unique to escalation lines: the per-kit_sha session lines use "·" separators
# and end in "US$ <n>", never in "<word>: <digits>".
sum_escalations() {
  awk '/^  ([^ ]+  )?[A-Za-z][A-Za-z0-9_-]*: [0-9]+$/ { split($0, a, ": "); s += a[2] } END { print s + 0 }' \
    <<< "$1"
}

# assert_bucket_sum <description> <reader output>
# Every row lands in exactly one of EIGHT buckets: comparable session, non-comparable session,
# escalation, recorded gate closure, recorded ticket closure, phase done by hand, judge row,
# unrecognized. If the filter drops a row (finding 3) or
# double-counts one, this sum drifts from the header total — an anti-vacuity check a broken filter
# cannot pass by accident, unlike any single count in isolation.
#
# It was four until 2026-08-31, and the fifth is what an event added to the enum costs: a row the
# reader recognises has to be NAMED somewhere the arithmetic closes over, or "recognised" degrades
# into "silently dropped" — which is the same defect as `unrecognized`, only quieter.
#
# The SIXTH landed with r1 finding #1 of the 2026-09-11 judge mission, and it is the
# same sentence collected a second time: `event:"close"` was admitted to the enum (so it stopped
# being a stray) without being named anywhere this sum closes over. Measured on a two-row fixture —
# header 2, buckets 1 — and invisible to the whole suite because no fixture next to an
# assert_bucket_sum carried a close row.
#
# The SEVENTH landed with r1 finding #2 of the same round, one filter over: the `$meta` split
# drops every KAIZEN row before the buckets, but those rows are LOCAL, so the shell `total=` had
# already counted them. Same header 2 against buckets 1, and the comment beside the split asserted
# the opposite — which is why the property lives here and not in prose.
#
# The EIGHTH landed with #153 on purpose, not by finding: `sdd note-manual` writes `event:"manual"`,
# and the bucket was named in the same commit that admitted the event, before any writer existed.
assert_bucket_sum() {
  local desc="$1" out="$2" total comparable noncomp escal closed closes manuals meta stray sum
  total="$(num_before "$out" 'row\(s\)')"; total="${total:-0}"
  comparable="$(sum_sessions "$out")"
  noncomp="$(num_before "$out" 'non-comparable')"; noncomp="${noncomp:-0}"
  escal="$(sum_escalations "$out")"
  closed="$(num_before "$out" 'gate\(s\) closed without a session')"; closed="${closed:-0}"
  closes="$(num_before "$out" 'ticket closure\(s\) recorded')"; closes="${closes:-0}"
  manuals="$(num_before "$out" 'phase\(s\) recorded as done by hand')"; manuals="${manuals:-0}"
  meta="$(num_before "$out" 'row\(s\) written by the judge')"; meta="${meta:-0}"
  stray="$(num_before "$out" 'unrecognized')"; stray="${stray:-0}"
  sum=$((comparable + noncomp + escal + closed + closes + manuals + meta + stray))
  assert_eq "$desc" "$total" "$sum"
}

# The ledger under test. Never the real one: the export in run-all.sh already redirects every
# test, and this makes THIS file independent of that export holding.
export SDD_STATE_DIR="$OUTSIDE/state"
LEDGER="$SDD_STATE_DIR/autonomy-log.jsonl"

# rows <jq-filter> — applies the filter to every row and prints one result per line.
# -r (not -c): a compact string result still comes back quoted, and every string assertion below
# compares against the bare value.
rows() { jq -cr "$1" "$LEDGER" 2>/dev/null; }
# `grep -c .` on an EXISTING but empty file prints "0" and still exits 1 (no match), which would
# also fire the `||` fallback and double the output to "0\n0" — an explicit branch avoids that.
nrows() { [ -f "$LEDGER" ] || { echo 0; return; }; grep -c . "$LEDGER" 2>/dev/null; }

echo "== fixture at $FIX =="
cd "$FIX" || exit 1

# No test spends tokens or network. In this task nothing should reach claude at all: the blocked
# escalation returns before any session. The stub makes that a loud failure instead of a bill.
mkdir -p "$OUTSIDE/stub"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"
PATH="$OUTSIDE/stub:$PATH"

# One session's worth of `stream-json`, replayed by every stub in this file that answers at all.
# ONE copy, deliberately: three stubs pasting their own idea of the format is three chances for
# one of them to drift into a shape the CLI never emits, and the drifted one would still pass.
#
# PROVENANCE: captured from a REAL session on 2026-08-16 with
#     claude -p 'Reply with exactly: OK' --model haiku --output-format stream-json --verbose
# on Claude Code 2.1.233, and pasted VERBATIM — no field invented, none renamed. These are lines
# 1, 2 and 37 of that capture: two `system` events and the terminal `result` object. The 34
# omitted lines are the `init` blob, the hook events and the assistant turns, none of which the
# runner reads. Writing this shape from memory is the mistake the provenance rule exists to stop —
# stub and parser would share one author and one wrong assumption, and the suite would go on
# confirming it forever. Re-capture with the command above when the CLI major changes.
STREAM_SAMPLE="$OUTSIDE/stream-sample.jsonl"
cat > "$STREAM_SAMPLE" <<'EOF'
{"type":"system","subtype":"thinking_tokens","estimated_tokens":5,"estimated_tokens_delta":5,"uuid":"b53d314f-e6ef-41b2-9227-bf8375d962bd","session_id":"3b628c65-6068-442e-aedb-bc76c2e508b1"}
{"type":"system","subtype":"thinking_tokens","estimated_tokens":10,"estimated_tokens_delta":5,"uuid":"41cba195-10ef-4421-b806-4e3fde0069f2","session_id":"3b628c65-6068-442e-aedb-bc76c2e508b1"}
{"is_error":false,"duration_api_ms":14208,"num_turns":1,"stop_reason":"end_turn","session_id":"3b628c65-6068-442e-aedb-bc76c2e508b1","total_cost_usd":0.0362104,"usage":{"input_tokens":10,"cache_creation_input_tokens":15451,"cache_read_input_tokens":18134,"output_tokens":697,"output_tokens_details":{"thinking_tokens":690},"server_tool_use":{"web_search_requests":0,"web_fetch_requests":0},"service_tier":"standard","cache_creation":{"ephemeral_1h_input_tokens":15451,"ephemeral_5m_input_tokens":0},"inference_geo":"not_available","iterations":[{"input_tokens":10,"output_tokens":697,"cache_read_input_tokens":18134,"cache_creation_input_tokens":15451,"cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":15451},"type":"message"}],"speed":"standard"},"modelUsage":{"claude-haiku-4-5-20251001":{"inputTokens":10,"outputTokens":697,"cacheReadInputTokens":18134,"cacheCreationInputTokens":15451,"webSearchRequests":0,"costUSD":0.0362104,"contextWindow":200000,"maxOutputTokens":32000,"canonicalModel":"claude-haiku-4-5","provider":"firstParty"}},"permission_denials":[],"terminal_reason":"completed","fast_mode_state":"off","fast_mode_disabled_reason":"sdk_opt_in_required","subtype":"success","api_error_status":null,"result":"OK","ttft_ms":14187,"ttft_stream_ms":1324,"time_to_request_ms":28,"type":"result","duration_ms":14238,"uuid":"09a7a31e-9833-426b-8fdd-293522a57a35"}
EOF

# The `init` line the hat sensor reads — tools and mcp_servers as the session saw them.
# PROVENANCE: captured on 2026-09-04 with
#     claude -p 'Reply with exactly: OK' --model haiku --max-turns 1 --output-format stream-json --verbose \
#       --permission-mode acceptEdits --allowedTools Bash --strict-mcp-config --setting-sources project,local \
#       --disallowedTools "<HAT_DENY_BASE of bin/sdd>, Bash(git push:*), Bash(gh pr create:*), Bash(gh pr merge:*), ScheduleWakeup, Monitor" \
#       --max-budget-usd 1
# — the exact flags run_phase passes the EXEC hat — in an empty scratch repo on Claude Code
# 2.1.260, first line pasted VERBATIM. Under --strict-mcp-config the list has no MCP server, every
# denied tool is absent from `tools` (a first capture denying only two of them listed the other
# fifteen, and the clean probe read tools_leaked:14 — the fixture has to be born under the real
# flags),
# and the subagent tool is spelt `Task` here where the deny flag spells `Agent` (a second capture
# with `Agent` denied lost exactly that entry — the alias in bin/sdd's hat_init_facts is this
# measurement). The leaking fixtures below are DERIVED from this line with jq, never typed.
INIT_SAMPLE="$OUTSIDE/init-sample.jsonl"
cat > "$INIT_SAMPLE" <<'EOF'
{"type":"system","subtype":"init","cwd":"/tmp/tmp.blYioysMoW","session_id":"5400b3e9-db58-47db-a360-5080d5c3571a","tools":["Task","Bash","Edit","ListAgents","Read","Skill","TaskCreate","TaskGet","TaskList","TaskOutput","TaskStop","TaskUpdate","ToolSearch","Write"],"mcp_servers":[],"model":"claude-haiku-4-5-20251001","permissionMode":"acceptEdits","slash_commands":["deep-research","design-sync","dataviz","update-config","verify","debug","code-review","simplify","batch","fewer-permission-prompts","doctor","loop","schedule","claude-api","workflow-authoring","run","run-skill-generator","advisor","agents","auto-mode-setup","autocompact","clear","color","compact","config","context","effort","fast","heapdump","init","mcp","import","model","__remote-workflow","workflow-launch-exec","reload-plugins","reload-skills","rename","ultrareview","security-review","usage-credits","extra-usage","usage","insights","recap","skill-doctor","goal","design","design-consent","design-revoke","list-agents","team-onboarding"],"terminal_slash_commands":["doctor","color","reload-plugins"],"apiKeySource":"none","claude_code_version":"2.1.260","output_style":"default","agents":["claude","Explore","general-purpose","Plan","statusline-setup"],"skills":["deep-research","design-sync","dataviz","update-config","verify","debug","code-review","simplify","batch","fewer-permission-prompts","doctor","loop","schedule","claude-api","workflow-authoring","run","run-skill-generator"],"plugins":[],"capabilities":["interrupt_receipt_v1","interrupt_cancel_queued_v1","msg_lifecycle_v1"],"analytics_disabled":false,"product_feedback_disabled":false,"uuid":"70c30b5e-604a-4d7d-ab06-daae31a31453","memory_paths":{"auto":"/home/joruge/.claude/projects/-tmp-tmp-blYioysMoW/memory/"},"messaging_socket_path":"/run/user/1001/cc-socks/1456978.sock","fast_mode_state":"off","fast_mode_disabled_reason":"sdk_opt_in_required"}
EOF
INIT_CLEAN="$OUTSIDE/stream-init-clean.jsonl"
{ cat "$INIT_SAMPLE"; cat "$STREAM_SAMPLE"; } > "$INIT_CLEAN"
INIT_LEAK="$OUTSIDE/stream-init-leak.jsonl"
{ jq -c '.mcp_servers = [{"name":"atlassian","status":"connected"}] | .tools += ["WebSearch"]' "$INIT_SAMPLE"; cat "$STREAM_SAMPLE"; } > "$INIT_LEAK"

# What the harness REFUSED a session, for the journal's DENIED lines (ADR 0019). Each object below
# is pasted VERBATIM, byte for byte, from the summary run_phase itself distilled onto disk:
#   · the two Reads of the `ticket` skill's references, out of
#       ~/repos/jrc-libs/.sdd/logs/20261016-object-storage-distribuivel/TICKET-20261016-201644-1924a656.json
#     — the TICKET that stopped with `status: blocked` rather than read them through Bash;
#   · one Bash, out of
#       ~/repos/sales_quote/.sdd/logs/20261018-silencios-do-formulario-e-dos-dialogos/REVIEW-20261018-180237-0bee317a.json
#     — a denial that carries no path, only a command, which the journal must never carry.
# Both sessions ran on Claude Code 2.1.296 (the `init` line of their streams). The rest of the
# result is $STREAM_SAMPLE's: DENIED_SAMPLE is derived from it with jq, never typed. Derived on
# top, each from a real object: the first Read asked once more (a model asks twice — p2 of the
# mission's plan asked two Reads of one file), and three paths the session chose, which must not
# forge a field or a line of the journal.
DENIALS_REAL="$OUTSIDE/denials-real.jsonl"
cat > "$DENIALS_REAL" <<'EOF'
{"tool_name":"Read","tool_use_id":"toolu_01FLvWkCuYTFuBUX4PUGfjbS","tool_input":{"file_path":"/home/joruge/.claude/skills/ticket/references/start.md"}}
{"tool_name":"Read","tool_use_id":"toolu_016ourfWg7Zu88Tcf5ySp2Pd","tool_input":{"file_path":"/home/joruge/.claude/skills/ticket/references/campos.md"}}
{"tool_name":"Bash","tool_use_id":"toolu_01LMnS2fSBZzZUvzMGtqutNn","tool_input":{"command":"SK=/home/joruge/.claude/plugins/cache/chewiesoft-marketplace/codereview/2.19.0/skills/codereview; git rev-parse --is-inside-work-tree; git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null; git rev-parse --abbrev-ref HEAD; sed -n 's/^  version: //p' $SK/SKILL.md; grep -o '\"installPath\": *\"[^\"]*codereview[^\"]*\"' ~/.claude/plugins/installed_plugins.json; git merge-base origin/develop HEAD; echo ---; git diff 86d515e9...HEAD --name-only; git diff 86d515e9...HEAD --stat; git log 86d515e9..HEAD --oneline --no-decorate; git status --porcelain","description":"Gather git context for the review"}}
EOF
DENIED_SAMPLE="$OUTSIDE/stream-denied.jsonl"
{ cat "$INIT_SAMPLE"
  jq -c --slurpfile d "$DENIALS_REAL" '
      if .type == "result" then
        .permission_denials = $d + [ $d[0],
          ($d[0] | .tool_input.file_path = "cost_usd=999"),
          ($d[0] | .tool_input.file_path = "/tmp/x cost_usd=998"),
          ($d[0] | .tool_input.file_path = "/tmp/x\ncost_usd=997") ]
      else . end' "$STREAM_SAMPLE"; } > "$DENIED_SAMPLE"

# The terminal `result` of a session the ENVIRONMENT killed, and the control that separates it
# from the loop the kit runs on purpose.
#
# PROVENANCE: pasted VERBATIM from the summary run_phase itself distilled onto disk at
#     ~/repos/sales_quote/.sdd/logs/20260916-destino-frete-cif/QA-20260916-165635-35d43e05.json
# — the OAuth death of 2026-09-16 that cost 35 turns and US$ 4,56 and was then filed in the
# ledger as `no-progress`, which is the defect this family exists to delete. Copied rather than
# typed for one reason above all others: `is_error: true` arrives here carrying
# `subtype: "success"`, and nobody writing this shape from memory would have put those two
# fields on the same line. A rule anchored on "an error subtype" would miss exactly this session
# AND fire on the budget ceiling below.
DIED_RESULT="$OUTSIDE/died-result.json"
cat > "$DIED_RESULT" <<'EOF'
{"duration_api_ms":79859,"stop_reason":"stop_sequence","session_id":"35d43e05-e692-4010-b635-20328f69be56","total_cost_usd":4.563643999999999,"usage":{"input_tokens":68,"cache_creation_input_tokens":168869,"cache_read_input_tokens":5222108,"output_tokens":10140,"output_tokens_details":{"thinking_tokens":4207},"server_tool_use":{"web_search_requests":0,"web_fetch_requests":0},"service_tier":"standard","cache_creation":{"ephemeral_1h_input_tokens":168869,"ephemeral_5m_input_tokens":0},"inference_geo":"not_available","iterations":[{"input_tokens":2,"output_tokens":258,"cache_read_input_tokens":177442,"cache_creation_input_tokens":957,"cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":957},"type":"message"}],"speed":"standard"},"modelUsage":{"claude-haiku-4-5-20251001":{"inputTokens":9970,"outputTokens":18,"cacheReadInputTokens":0,"cacheCreationInputTokens":0,"webSearchRequests":0,"costUSD":0.01006,"contextWindow":200000,"maxOutputTokens":32000,"thinkingTokens":0,"canonicalModel":"claude-haiku-4-5","provider":"firstParty","costBasis":"list"},"claude-opus-5":{"inputTokens":68,"outputTokens":10140,"cacheReadInputTokens":5222108,"cacheCreationInputTokens":168869,"webSearchRequests":0,"costUSD":4.553583999999999,"contextWindow":1000000,"maxOutputTokens":64000,"thinkingTokens":4207,"canonicalModel":"claude-opus-5","provider":"firstParty","costBasis":"list"}},"permission_denials":[],"terminal_reason":"api_error","fast_mode_state":"off","fast_mode_disabled_reason":"sdk_opt_in_required","subagent_stats":{"spawned":0,"requested":{"background":0,"foreground":0,"unset":0},"started_in_background":0,"max_depth":0,"spawned_by_subagents":0,"completed":0,"failed":0,"killed":{"parent":0,"user":0,"system":0},"refused":{"depth_limit":0,"concurrency_limit":0,"budget":0},"by_type":{}},"is_error":true,"num_turns":35,"subtype":"success","api_error_status":null,"result":"Failed to authenticate: OAuth session expired and could not be refreshed","type":"result","duration_ms":552423,"uuid":"bac4f374-fa5e-4398-b0bd-7deb6486a612","queued_turn_count":0,"result_index":0}
EOF

# The control, DERIVED from the line above with jq so that exactly TWO fields differ — the same
# discipline the dead-app pair keeps with its one line of config. Both values are measured, not
# invented: on 2026-09-18 the four target repos held 11 sessions with `is_error: true`, and all 3
# of the `error_max_budget_usd` ones carry `result: null` (here in the kit,
# .sdd/logs/20260817-eixo-do-juiz/REVIEW-20260817-103556.json is one). The budget ceiling is the
# kit's NORMAL loop — a rule that stopped the line on it would stop the line on REVIEW_MAX_ITER.
BUDGET_RESULT="$OUTSIDE/budget-result.json"
jq -c '.subtype = "error_max_budget_usd" | .result = null' "$DIED_RESULT" > "$BUDGET_RESULT"

# NO `init` line on either side, and that is a decision rather than an omission. The pair below
# measures one thing — what the terminal `result` says about the death — and $INIT_SAMPLE was
# captured on 2026-09-04 under an EXEC deny list that has since grown `Agent` and `ListAgents`,
# so today it reads `tools_leaked: 2` for that hat. Concatenated here it would arm `hat-crossed`
# on BOTH halves, the control included, and the pair would be measuring the hat sensor's fixture
# drift while claiming to measure the cause of death. A stream with no init line is a shape the
# runner already has a documented answer for (hat_init_facts publishes "" and the row carries
# null — unmeasured is not zero), and it is the shape of a session killed before its init line.
# DECLARED LIMIT: the 2026-09-16 death ran 35 turns and certainly had one, so this pair says
# nothing about how the two families compose. The hat family keeps its own pair at
# "== hat boundary ==" below, and the ORDER of the doors is pinned there rather than here.
STREAM_DIED="$OUTSIDE/stream-died.jsonl"
cat "$DIED_RESULT" > "$STREAM_DIED"
STREAM_BUDGET="$OUTSIDE/stream-budget.jsonl"
cat "$BUDGET_RESULT" > "$STREAM_BUDGET"

git init -q -b main
git config user.email "fixture@example.com"
git config user.name "Fixture"
echo "content" > file.txt
git add -A && git commit -qm "init"

# The reader filters the ledger by the repo it is standing in, so every hand-written fixture row
# has to name THIS repo. Ask git for the path rather than reusing $FIX: TMPDIR may be a symlink
# and the reader resolves it exactly this way. The fixtures keep spelling it `/p1` — a 400-char
# JSON line is unreadable enough without an absolute temp path in it — and localize() is the one
# rewrite from that shorthand, applied as each ledger is written.
FIXROOT="$(git rev-parse --show-toplevel)"
localize() { sed -e "s|\"repo\":\"/p1\"|\"repo\":\"$FIXROOT\"|g"; }

"$SDD" install >/dev/null
cat > .sdd/config.sh <<'EOF'
PROJECT_NAME="fixture"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
EOF
# L6 of the 2026-09-03 audit: ON_ESCALATION_CMD is the human's pager — every rc 3 runs it with
# SDD_REASON, SDD_PHASE, SDD_MISSION and SDD_GATE_WHY in its env. Measured before it: zero
# notification sites in bin/sdd, and a human watching `tail -F` to learn the line had stopped.
# The fixture's hook reads the real ledger before reporting. It can also fail or ignore TERM so
# the blocks below exercise the notification boundary without replacing the durable writer.
export HOOK_LOG="$OUTSIDE/hook.log"
export HOOK_LEDGER="$LEDGER"
export HOOK_MODE="inspect"
HOOK_CMD="$OUTSIDE/escalation-hook"
cat > "$HOOK_CMD" <<'HOOK'
#!/usr/bin/env bash
if jq -e --arg kind "$SDD_REASON" --arg phase "$SDD_PHASE" \
     'select(.event == "blocked" and .kind == $kind and .phase == $phase)' \
     "$HOOK_LEDGER" >/dev/null 2>&1; then
  ledger=seen
else
  ledger=missing
fi
printf '%s|%s|%s|%s|%s\n' "$SDD_REASON" "$SDD_PHASE" "$SDD_MISSION" "$SDD_GATE_WHY" "$ledger" >> "$HOOK_LOG"
case "$HOOK_MODE" in
  fail) exit 42 ;;
  hang) trap '' TERM; while :; do sleep 1; done ;;
esac
HOOK
chmod +x "$HOOK_CMD"
cat >> .sdd/config.sh <<EOF
ON_ESCALATION_CMD='$HOOK_CMD'
EOF

MDIR="$FIX/docs/handoffs/$MISSION"
mkdir -p "$MDIR"
cat > "$MDIR/00-missao.md" <<'EOF'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
EOF
: > "$MDIR/01-plano.md"
# A `blocked` increment: the Jidoka path escalates with rc 3 BEFORE opening any session, which is
# what makes the real (non-dry) writer reachable without spending a token.
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | blocked | — |
EOF
git add -A && git commit -qm "chore: fixture mission"

# --- the projection writes nothing ------------------------------------------
echo "== dry-run =="
"$SDD" run "$MISSION" --dry-run >/dev/null 2>&1
assert_eq "the projection writes no ledger at all" "0" "$(nrows)"
assert_eq "and runs no ON_ESCALATION_CMD — the pager is for escalations, not for projections" "absent" \
  "$( [ -e "$HOOK_LOG" ] && echo present || echo absent)"

# --- the real escalation writes one honest row ------------------------------
echo "== blocked escalation =="
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "the blocked increment escalates with rc 3" "3" "$rc"
assert_eq "the escalation ran ON_ESCALATION_CMD once, with reason, phase, mission and gate_why in its env" \
  "1 increment-blocked|EXEC|$MISSION yes seen" \
  "$(grep -c . "$HOOK_LOG" 2>/dev/null || echo 0) $(cut -d'|' -f1-3 "$HOOK_LOG" 2>/dev/null) $(grep -q Jidoka "$HOOK_LOG" 2>/dev/null && echo yes || echo no) $(cut -d'|' -f5 "$HOOK_LOG" 2>/dev/null)"
rm -f "$HOOK_LOG"
assert_eq "exactly one row was written" "1" "$(nrows)"
assert_eq "every row is valid JSON" "1" "$(jq -e . "$LEDGER" >/dev/null 2>&1 && echo 1 || echo 0)"
assert_eq "schema version" "1" "$(rows '.v')"
assert_eq "event" "blocked" "$(rows '.event')"
assert_eq "kind distinguishes the three escalations by enum, not by prose" \
  "increment-blocked" "$(rows '.kind')"
assert_eq "project" "fixture" "$(rows '.project')"
assert_eq "mission" "$MISSION" "$(rows '.mission')"
assert_eq "phase" "EXEC" "$(rows '.phase')"
assert_eq "invocation" "run" "$(rows '.invocation')"
assert_eq "run_id is present" "true" "$(rows '(.run_id | length) > 0')"
# Session fields are ABSENT, never falsely zeroed: an escalation spent no session, and a 0 there
# would enter the judge's arithmetic as if it had.
assert_eq "no session fields on an escalation" "true" \
  "$(rows 'has("rc") == false and has("cost_usd") == false and has("moved") == false')"
# The gate reason carries quotes and an em-dash. Hand-rolled JSON would break here, and the only
# reader that would notice is the judge, months later, comparing garbage.
assert_eq "gate_why survived quoting" "true" "$(rows '(.gate_why | test("Jidoka"))')"

# A pager is downstream of the durable event. Failure and timeout warn, but neither can replace
# the escalation's rc or row. The hanging hook ignores TERM, exercising timeout's one-second KILL
# grace rather than escaping on the first signal.
: > "$LEDGER"
export HOOK_MODE="fail"
HOOK_FAIL_OUT="$( "$SDD" run "$MISSION" 2>&1 )"; HOOK_FAIL_RC=$?
assert_eq "a failing hook sees the row first and cannot replace the escalation" "3 1 seen 1" \
  "$HOOK_FAIL_RC $(nrows) $(cut -d'|' -f5 "$HOOK_LOG") $(grep -c 'ON_ESCALATION_CMD' <<< "$HOOK_FAIL_OUT")"
rm -f "$HOOK_LOG"

: > "$LEDGER"
export HOOK_MODE="hang"
HOOK_HANG_START="$(date +%s)"
HOOK_HANG_OUT="$( "$SDD" run "$MISSION" 2>&1 )"; HOOK_HANG_RC=$?
HOOK_HANG_ELAPSED=$(( $(date +%s) - HOOK_HANG_START ))
assert_eq "a stuck hook is killed after the five-second limit and one-second grace" "3 1 seen yes yes" \
  "$HOOK_HANG_RC $(nrows) $(cut -d'|' -f5 "$HOOK_LOG") $( [ "$HOOK_HANG_ELAPSED" -ge 5 ] && [ "$HOOK_HANG_ELAPSED" -le 9 ] && echo yes || echo no ) $(grep -q 'ON_ESCALATION_CMD' <<< "$HOOK_HANG_OUT" && echo yes || echo no)"
rm -f "$HOOK_LOG"

# Give the runner a PATH containing the tools this blocked path uses, except timeout. The hook log
# is the proof it did not launch an unbounded fallback.
: > "$LEDGER"
export HOOK_MODE="inspect"
HOOK_NO_TIMEOUT_PATH="$OUTSIDE/no-timeout-bin"
mkdir -p "$HOOK_NO_TIMEOUT_PATH"
for hook_tool in bash python3 git jq uuidgen date awk sed grep dirname mkdir md5sum find sort head tail wc tr readlink basename cut; do
  ln -s "$(command -v "$hook_tool")" "$HOOK_NO_TIMEOUT_PATH/$hook_tool"
done
HOOK_NO_TIMEOUT_RC=0
HOOK_NO_TIMEOUT_OUT="$( PATH="$HOOK_NO_TIMEOUT_PATH" "$SDD" run "$MISSION" 2>&1 )" || HOOK_NO_TIMEOUT_RC=$?
assert_eq "without timeout(1), the runner warns and does not execute an unbounded hook" "3 1 absent 1" \
  "$HOOK_NO_TIMEOUT_RC $(nrows) $( [ -e "$HOOK_LOG" ] && echo present || echo absent ) $(grep -c 'timeout(1)' <<< "$HOOK_NO_TIMEOUT_OUT")"
export HOOK_MODE="inspect"

# --- the interactive PLAN spends no session, so it records none --------------
# PLAN returns 2 before opening anything: there is no friction to measure in a phase that is
# interactive BY DESIGN, and a row here would count human collaboration as waste.
: > "$LEDGER"
sed -i 's/^aprovacao: auto$/aprovacao:/' "$MDIR/00-missao.md"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "the interactive PLAN exits 2" "2" "$rc"
assert_eq "and writes no row" "0" "$(nrows)"
sed -i 's/^aprovacao:$/aprovacao: auto/' "$MDIR/00-missao.md"

# --- real sessions, still offline -------------------------------------------
# The stub `claude` exits non-zero, so the session does nothing: the gate fails, the disk did not
# move, the runner retries once and escalates with `no-progress`. Three real rows, no token.
#
# It DOES answer with a stream, and that is what makes `turns` reachable here: run_phase reads the
# turn count out of the same distilled summary it reads the cost from, so a stub that prints
# nothing measures neither. The sample is the capture MINUS its money and WITH a turn count of its
# own, derived with jq and never pasted — the provenance rule at the top of this file covers this
# line too. Costless on purpose, so `unknown cost is null, not a string` below still measures the
# world it names; 7 and not the capture's own 1, so a writer that hard-coded a 1 (or wrote the
# `attempt`, which is also 1 on the first row) could not pass by coincidence.
echo "== session rows =="
: > "$LEDGER"
TURNS_SAMPLE="$OUTSIDE/stream-turns.jsonl"
jq -c 'del(.total_cost_usd, .cost_usd)
       | if .type == "result" then .num_turns = 7 | .usage.cache_read_input_tokens = 4242 else . end' \
  "$STREAM_SAMPLE" > "$TURNS_SAMPLE"
# The floor of the world this block asserts over: one result object, seven turns in it, no money
# anywhere. Without it the sample could stop being the sample the assertions name and the two
# verdicts below would go on agreeing with whatever it became.
turns_floor="$(jq -rs '[.[] | select(.type == "result")]
                       | "\(length) \(.[0].num_turns) \([.[] | select(has("total_cost_usd") or has("cost_usd"))] | length)"' \
                       "$TURNS_SAMPLE")"
# The second floor of the same world, kept apart from `turns_floor` on purpose: gluing the two
# would change the string the turns assertion already asserts, and a floor that moves with the
# thing it guards guards nothing.
cache_floor="$(jq -rs '[.[] | select(.type == "result")]
                       | "\(length) \(.[0].usage.cache_read_input_tokens)"' \
                       "$TURNS_SAMPLE")"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
EOF
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat "$TURNS_SAMPLE"
exit 1
STUB
git add -A && git commit -qm "chore: pending increment"

"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "two dead sessions escalate with rc 3" "3" "$rc"
assert_eq "two session rows plus one escalation" "3" "$(nrows)"
assert_eq "every row is valid JSON" "1" "$(jq -se . "$LEDGER" >/dev/null 2>&1 && echo 1 || echo 0)"

assert_eq "the first row is a session" "session" "$(jq -r -s '.[0].event' "$LEDGER")"
assert_eq "the first session is not a retry" "false" "$(jq -r -s '.[0].auto_retry' "$LEDGER")"
assert_eq "the second row is the retry" "true" "$(jq -r -s '.[1].auto_retry' "$LEDGER")"
# On an in-loop retry, `run_phase` is called with `--resume … --fork-session` and WITHOUT
# `--session-id`: the runner never learns the fork's own id, so the retry row has to carry the
# PARENT session's id — the two rows share one `session` value. Reverting
# `LAST_PHASE_SID="${resume_sid:-$sid}"` to `"$sid"` (the ghost-UUID bug fixed in `032c09c`) makes
# the retry row invent an id nobody ever gave `claude`, and leaves the suite green without this.
assert_eq "the two session rows share one session id (the retry has no fork id of its own)" \
  "true" "$(jq -s '.[1].session == .[0].session' "$LEDGER")"
# The whole point of the metric: a session that changed nothing on disk is waste, and until now
# the retry ran with no measurement at all. On THIS fixture the retry can only read false (it is
# reached after a first pass that did not move, and moves nothing) — the field is observed TRUE in
# the ceiling world, "the retry row carries its own moved" (issue #97).
assert_eq "the retry carries its own moved" "false" "$(jq -r -s '.[1].moved' "$LEDGER")"
assert_eq "the gate result rides with the session" "fail" "$(jq -r -s '.[0].gate' "$LEDGER")"
assert_eq "claude's rc is recorded" "1" "$(jq -r -s '.[0].rc' "$LEDGER")"
# The session log has no cost field when claude died: "?" must become null, never a string, or
# the judge sums text.
assert_eq "unknown cost is null, not a string" "true" "$(jq -s '.[0].cost_usd == null' "$LEDGER")"
assert_eq "all three rows share one run_id" "1" \
  "$(jq -s '[.[].run_id] | unique | length' "$LEDGER")"
assert_eq "the escalation is no-progress" "no-progress" "$(jq -r -s '.[2].kind' "$LEDGER")"
# How many turns a session spent is the OTHER half of what it cost — cache-read grows with turns²
# (corr 0.94 over 28 real rounds), so a phase that got cheaper by spending fewer turns and one
# that got cheaper by luck read the same on money alone. The floor rides beside the verdict for
# the reason the block header gives.
assert_eq "a session row carries the turns the session spent" \
  "1 7 0 7" "$turns_floor $(jq -r -s '.[0].turns' "$LEDGER")"
# ABSENT, never zeroed — the rule every other session field on an escalation already follows: an
# escalation spent no session, and a 0 here would enter the judge's arithmetic as a session that
# ran and said nothing. The event term is this assertion's own floor: `.[2]` has to BE the
# escalation, or "no turns" is a fact about the wrong row.
assert_eq "an escalation row carries no turns" "blocked false" \
  "$(jq -r -s '.[2].event' "$LEDGER") $(jq -r -s '.[2] | has("turns")' "$LEDGER")"
# Cache-read is HALF the bill (51-53%, measured 2026-09-03) and the only durable house it has is
# this row: .sdd/logs/ is gitignored, so before this field the judge could watch a mission get
# cheaper without being able to see whether it got cheaper by RE-READING LESS. The floor rides
# beside the verdict for the same reason the turns one does.
assert_eq "a session row carries the cache-read tokens the session burned" \
  "1 4242 4242" "$cache_floor $(jq -r -s '.[0].cache_read' "$LEDGER")"
# ABSENT, never zeroed — the same rule, and the same reason, as the turns assertion above.
assert_eq "an escalation row carries no cache_read" "blocked false" \
  "$(jq -r -s '.[2].event' "$LEDGER") $(jq -r -s '.[2] | has("cache_read")' "$LEDGER")"

# --- sdd retry is a human-forced session, and that is a first-class signal ---
# It is literally the rubric's "refez": the human looked at the result and pushed the phase
# again. Leaving it out of the ledger would hide the strongest friction signal there is.
echo "== retry invocation =="
: > "$LEDGER"
RETRY_LOG_BEFORE="$(grep -c 'BLOCKED' "$FIX/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
# #193: the intervention note used to `mktemp` in TMPDIR BEFORE choosing its branch, and the append
# branch neither used nor removed it — one empty `sdd-ck-*` leaked per note. Both retries of the
# note's two worlds (this one is the checkpoint.md world, the next block the sibling world) run
# with a TMPDIR private to the sensor, and the leftovers are counted after both.
CK_TMP="$OUTSIDE/ck-tmp"; mkdir -p "$CK_TMP"
ck_leftovers() { find "$CK_TMP" -maxdepth 1 -name 'sdd-ck-*' | grep -c . || true; }
TMPDIR="$CK_TMP" "$SDD" retry "$MISSION" >/dev/null 2>&1; RETRY_RC=$?
RETRY_LOG_AFTER="$(grep -c 'BLOCKED' "$FIX/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "sdd retry writes one session row" "1" "$(rows 'select(.event == "session") | 1' | grep -c .)"
assert_eq "and marks itself as a retry invocation" "retry" "$(rows 'select(.event == "session") | .invocation')"
assert_eq "with its own run_id" "true" "$(rows 'select(.event == "session") | (.run_id | length) > 0')"
# I4 — `sdd retry` that leaves the gate RED ends the run with rc 3, and an rc 3 is an escalation:
# `docs/pipeline.md` promises one JSON line per session spent OR escalation, and this door used to
# return 3 in silence — no ledger row, no BLOCKED line in the journal. The judge counts escalations
# by `kind`, so a human-forced retry that ended stopped simply did not exist for it, and `sdd
# autonomy` read the mission as one quiet session.
#
# READ AS A GROUP, and each term is a floor for the others: `rc:3` proves the run really ended
# stopped (on a green gate there is nothing to escalate and the assertion would be about the wrong
# world); the journal delta proves the human-facing half moved in the SAME invocation rather than
# having been there all along; and `kind` proves WHICH escalation, so a row copied from the
# no-progress site next door still fails by name.
assert_eq "sdd retry that leaves the gate red escalates: a ledger row and a journal line" \
  "rc:3 kind:retry-gate-red journal:+1" \
  "rc:$RETRY_RC kind:$(rows 'select(.event == "blocked") | .kind') journal:+$(( ${RETRY_LOG_AFTER:-0} - ${RETRY_LOG_BEFORE:-0} ))"
assert_eq "and the escalation names the phase the human relaunched" "EXEC" \
  "$(rows 'select(.event == "blocked") | .phase')"
# L4 of the 2026-09-03 audit: the human's hand is written by the RUNNER, not remembered by the
# human. Measured: three launches and zero `- intervention:` notes on 20260901-o-revisor-so-acha,
# three interventions and zero notes on 20260902-o-rascunho-legado-fala-cru. The reader did not
# change — `sdd autonomy --by-mission` still counts `^- intervention:` in the checkpoint — only who
# writes did. Committed ALONE and at once (the cmd_approve precedent), so the clean-tree gates of
# the phase that follows still hold. Read as a pair: "1 dirty" fails by name.
notes() { grep -cE '^[[:space:]]*-[[:space:]]*intervention:' "$MDIR/checkpoint.md" || true; }
ck_clean() { [ -z "$(git -C "$FIX" status --porcelain -- "docs/handoffs/$MISSION/checkpoint.md")" ] && echo clean || echo dirty; }
assert_eq "sdd retry writes the intervention note in the checkpoint and commits it alone" "1 clean" \
  "$(notes) $(ck_clean)"
assert_eq "the note names the command, the phase and the date, in the form the template shows" "1" \
  "$(grep -cE '^- intervention: sdd retry .* — EXEC — [0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2} · written by the runner$' "$MDIR/checkpoint.md" || true)"

# --- and when the sibling notes file exists, the note goes THERE ------------
# The writer picks its target by the presence of `checkpoint-notas.md`, which is the whole switch
# of the 20260904 split — no flag, no key. Differential, because neither half is the assertion:
# "the note is in the sibling" alone passes on a writer that puts it in BOTH, and "checkpoint.md
# did not grow" alone passes on a writer that wrote nowhere at all. The mutant
# RUN_intervention_ignores_notes_file survived a suite that asserted only the old world.
echo "== the sibling notes file takes the note when it is there =="
nnotes() { grep -cE '^[[:space:]]*-[[:space:]]*intervention:' "$MDIR/checkpoint-notas.md" 2>/dev/null || true; }
ck_before="$(notes)"
: > "$MDIR/checkpoint-notas.md"
( cd "$FIX" && git add -A && git commit -qm "chore: split the notes out" ) >/dev/null 2>&1
: > "$LEDGER"
TMPDIR="$CK_TMP" "$SDD" retry "$MISSION" >/dev/null 2>&1 || true
assert_eq "the intervention note lands in the sibling file, and the checkpoint does not grow" \
  "1 $ck_before" "$(nnotes) $(notes)"
# Committed alone, on the same terms as the checkpoint path: the gate of the next phase reads a
# clean tree, and a note left uncommitted would knock it down.
assert_eq "and it is committed alone, like the checkpoint one" "clean" \
  "$( [ -z "$(git -C "$FIX" status --porcelain -- "docs/handoffs/$MISSION/checkpoint-notas.md")" ] && echo clean || echo dirty )"
# Both worlds have now written one note each under TMPDIR=$CK_TMP. The floor is that both notes
# really landed (the two assertions above), so a zero here is not a zero of nothing having run.
assert_eq "the intervention note leaves no temporary file behind" "0" "$(ck_leftovers)"
# And the append path does not need TMPDIR at all: pointed at a path that does not exist (not a
# chmod, which does not stop root), the note still lands and is committed alone. Read the note and
# the tree, never the retry's rc — the stub session that follows may fail for its own reasons.
TMPDIR="$OUTSIDE/no-such-tmpdir" "$SDD" retry "$MISSION" >/dev/null 2>&1 || true
assert_eq "the notes-file path writes the note with an unwritable TMPDIR" "2 clean" \
  "$(nnotes) $( [ -z "$(git -C "$FIX" status --porcelain -- "docs/handoffs/$MISSION/checkpoint-notas.md")" ] && echo clean || echo dirty )"
rm -f "$MDIR/checkpoint-notas.md"
( cd "$FIX" && git add -A && git commit -qm "chore: back to one file for the rest of the block" ) >/dev/null 2>&1

# --- a note the runner could not write is never claimed (R1 of the r1, #193 follow-up) ---
# In the checkpoint.md world the note is a rewrite: awk into a temporary, then `mv` over the file.
# The #193 fix ended that chain with `|| rm -f "$tmp"`, so a failed `mv` was swallowed, the commit
# found nothing to commit, and the warning said "intervention noted … but the commit failed" — rc 0
# and a note that does not exist, the one line `sdd autonomy --by-mission` counts. The world is a
# `mv` shim that refuses the checkpoint as destination (a chmod would not stop root), and its own
# marker is the floor: without `fired` the assertion would be about a world where nothing failed.
# Read as a group: no claim, a warning that NAMES the note as not written, the checkpoint unchanged,
# and no temporary left behind in the sensor's private TMPDIR.
echo "== a note it could not write is never claimed =="
MV_SHIM="$OUTSIDE/mv-shim"; mkdir -p "$MV_SHIM"; rm -f "$MV_SHIM/fired"
cat > "$MV_SHIM/mv" <<'EOF'
#!/usr/bin/env bash
case "${!#}" in
  */checkpoint.md) : > "$MV_SHIM_DIR/fired"; echo "mv: cannot move to '${!#}': Permission denied" >&2; exit 1 ;;
esac
exec "$MV_SHIM_REAL" "$@"
EOF
chmod +x "$MV_SHIM/mv"
nb_before="$(notes)"
mv_out="$(PATH="$MV_SHIM:$PATH" MV_SHIM_DIR="$MV_SHIM" MV_SHIM_REAL="$(command -v mv)" TMPDIR="$CK_TMP" \
  "$SDD" retry "$MISSION" 2>&1)" || true
assert_eq "the intervention note never claims a note it could not write" \
  "fired claimed:0 named:1 notes:$nb_before leftovers:0" \
  "$( [ -f "$MV_SHIM/fired" ] && echo fired || echo not-fired ) claimed:$(grep -c 'intervention noted' <<< "$mv_out" || true) named:$(grep -c 'intervention NOT written' <<< "$mv_out" || true) notes:$(notes) leftovers:$(ck_leftovers)"
( cd "$FIX" && git add -A && git commit -qm "chore: whatever the stub session left" ) >/dev/null 2>&1 || true

echo "== --phase is the human's hand too, and the projection writes none =="
: > "$LEDGER"
"$SDD" run "$MISSION" --phase EXEC --max-phases 1 >/dev/null 2>&1 || true
assert_eq "sdd run --phase writes a second note, committed alone" "2 clean" "$(notes) $(ck_clean)"
"$SDD" run "$MISSION" --phase EXEC --dry-run >/dev/null 2>&1 || true
assert_eq "sdd run --phase --dry-run writes none and leaves the tree clean" "2 clean" \
  "$(notes) $( [ -z "$(git -C "$FIX" status --porcelain)" ] && echo clean || echo dirty)"
# #227: the note is the CLI's hand on a lap that BUYS a session. `--phase PLAN` stops before any
# session (rc 2: the planner is interactive), and so does `--phase PR` with only the stamp missing
# (check-gates.sh, world 4b) — a note written there was counted by `sdd autonomy --by-mission` as an
# intervention in a run that did nothing. DIFFERENTIAL against the `--phase EXEC` run above: same
# writer, same flag, and only whether the lap opened a session differs.
plan_rc=0; "$SDD" run "$MISSION" --phase PLAN >/dev/null 2>&1 || plan_rc=$?
assert_eq "sdd run --phase PLAN stops before any session and writes no note" "rc:2 notes:2 clean" \
  "rc:$plan_rc notes:$(notes) $(ck_clean)"
: > "$LEDGER"

# --- a phase done BY HAND gets the record a session would have left (#153) ---------------------
# Measured before the command existed: 0 ledger rows for the PR of 20260916-destino-frete-cif,
# published by hand after three deaths, and 0 of 4 missions with the `- intervention:` note
# checkpoint_note_intervention reserves for "a phase done by hand". The command writes BOTH, read
# as one group so "a note and no row" (or the reverse) fails by name: the note through the one
# writer, committed alone like every other door above; the row with the closure's shape — mission,
# run, kit stamp, the phase — and no session field, because none ran.
echo "== sdd note-manual records a phase done by hand =="
nm_notes_before="$(notes)"
NM_RC=0; "$SDD" note-manual "$MISSION" PR >/dev/null 2>&1 || NM_RC=$?
assert_eq "sdd note-manual writes one note committed alone and one manual row for the phase" \
  "rc:0 notes:+1 clean rows:1 manual:PR" \
  "rc:$NM_RC notes:+$(( $(notes) - nm_notes_before )) $(ck_clean) rows:$(nrows) manual:$(rows 'select(.event == "manual") | .phase')"
assert_eq "the manual note names the command, the phase and the date, in the form the template shows" "1" \
  "$(grep -cE '^- intervention: sdd note-manual .* — PR — [0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2} · written by the runner$' "$MDIR/checkpoint.md" || true)"
assert_eq "the manual row carries the mission, its own run and the kit stamp, and no session field" \
  "$MISSION note-manual true true false" \
  "$(rows 'select(.event == "manual") | "\(.mission) \(.invocation) \((.run_id | length) > 0) \(has("kit_sha")) \(has("rc") or has("cost_usd") or has("moved") or has("kind") or has("gate_why"))"')"
# PLAN is the human's by design and an unknown name is a typo: both refused BEFORE anything is
# written — the floor is the row and the note the call above left, unchanged.
NM_PLAN_RC=0; "$SDD" note-manual "$MISSION" PLAN >/dev/null 2>&1 || NM_PLAN_RC=$?
NM_BAD_RC=0; "$SDD" note-manual "$MISSION" PUBLISH >/dev/null 2>&1 || NM_BAD_RC=$?
assert_eq "note-manual refuses PLAN and an unknown phase and writes nothing" "1 1 rows:1 notes:+1" \
  "$NM_PLAN_RC $NM_BAD_RC rows:$(nrows) notes:+$(( $(notes) - nm_notes_before ))"
: > "$LEDGER"

echo "== the mission ceiling stops the line before a phase opens =="
# L2 of the 2026-09-03 audit. Measured: 20260902-o-rascunho-legado-fala-cru cost US$ 174.11 against
# a ceiling of US$ 150 that lived in the plan's prose — the runner had a cap per SESSION
# (--max-budget-usd) and none per mission, so a loop of cheap rounds never met a number. The sum is
# read off the mission journal (`cost_usd=` per line; `?` counts as nothing), BEFORE a phase opens,
# so the money that stops the line is money already spent, never a session cut mid-way. The
# fixture seeds three journal lines (100.5 + ? + 49.5 = 150.00) against a ceiling of 150.
: > "$LEDGER"
PLOG="$FIX/.sdd/logs/$MISSION/pipeline.log"; mkdir -p "$(dirname "$PLOG")"
if [ -f "$PLOG" ]; then cp "$PLOG" "$OUTSIDE/plog.bak"; else : > "$OUTSIDE/plog.bak"; fi
printf '%s\n' \
  "2026-01-01T10:00:00-03:00  EXEC  agent=sdd-executor  model=opus  session=a  rc=0  dur=1s  cost_usd=100.5  log=/dev/null" \
  "2026-01-01T10:01:00-03:00  REVIEW  agent=sdd-reviewer  model=opus  session=b  rc=1  dur=1s  cost_usd=?  log=/dev/null" \
  "2026-01-01T10:02:00-03:00  EXEC  agent=sdd-executor  model=opus  session=c  rc=0  dur=1s  cost_usd=49.5  log=/dev/null" >> "$PLOG"
printf 'BUDGET_MISSION_USD=150\n' >> .sdd/config.sh
mission_stop="$( "$SDD" run "$MISSION" 2>&1 >/dev/null )"; rc=$?
assert_eq "US\$ 150.00 spent against a ceiling of 150 stops with rc 3: one budget-exhausted row, no session" \
  "3 1 blocked budget-exhausted EXEC yes" \
  "$rc $(nrows) $(rows '.event') $(rows '.kind') $(rows '.phase') $(rows '(.gate_why | test("mission budget"))' | sed 's/true/yes/;s/false/no/')"
assert_eq "and the journal says why, naming the phase that did not open" "1" \
  "$(grep -c 'BLOCKED  EXEC  mission budget' "$PLOG")"
assert_eq "mission ceiling diagnostic keeps the blocked row's original reason" \
  "sdd run stop: mission-ceiling — $(rows '.gate_why')" \
  "$(grep '^sdd run stop:' <<< "$mission_stop")"
: > "$LEDGER"
# Read off the whole mission directory, so a note in either notes file counts.
mdir_notes() { grep -RhcE '^[[:space:]]*-[[:space:]]*intervention:' "$MDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}'; }
rt_notes0="$(mdir_notes)"; rt_head0="$(git -C "$FIX" rev-parse HEAD)"
"$SDD" retry "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "sdd retry is stopped by the same ceiling (second door)" "3 budget-exhausted" "$rc $(rows '.kind')"
# Decision 11a, #227's neighbour: the retry's note is the CLI's hand on a session, and the ceiling
# refuses that session. Written above the ceiling, it was committed into a mission whose run bought
# nothing, and `sdd autonomy --by-mission` counted an intervention beside zero sessions. HEAD is the
# witness that nothing was committed on the caller's behalf either.
assert_eq "sdd retry stopped by the mission ceiling writes no intervention note and commits nothing" \
  "notes:+0 head:same" \
  "notes:+$(( $(mdir_notes) - rt_notes0 )) head:$([ "$(git -C "$FIX" rev-parse HEAD)" = "$rt_head0" ] && echo same || echo moved)"
# The other half of the same door: lifted with --budget-override, the retry buys its session, and
# BOTH hands are written above it — the retry's and the override's, one each. The override's note is
# published by mission_budget_blown and written by cmd_retry, so this is what holds that writer.
: > "$LEDGER"
mdir_count() { grep -RhcF "$1" "$MDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}'; }
rt_notes0="$(mdir_notes)"; rt_retry0="$(mdir_count 'intervention: sdd retry (the phase')"
"$SDD" retry "$MISSION" --budget-override >/dev/null 2>&1 || true
assert_eq "sdd retry --budget-override buys its session and writes the retry note and the override note" \
  "session:1 notes:+2 retry:+1 override:1" \
  "session:$(rows 'select(.event == "session") | 1' | grep -c .) notes:+$(( $(mdir_notes) - rt_notes0 )) retry:+$(( $(mdir_count 'intervention: sdd retry (the phase') - rt_retry0 )) override:$(mdir_count 'intervention: sdd retry --budget-override')"
: > "$LEDGER"
dry_budget="$( "$SDD" run "$MISSION" --dry-run 2>&1 )"; rc=$?
assert_eq "the projection says how much is spent and never stops there" "0 0 1" \
  "$rc $(nrows) $(grep -c 'mission budget: US\$ 150.00 of 150' <<< "$dry_budget")"
n_before="$(notes)"
"$SDD" run "$MISSION" --budget-override --max-phases 1 >/dev/null 2>&1 || true
assert_eq "--budget-override goes on, and the runner notes it as an intervention, once" "$((n_before + 1)) 1" \
  "$(notes) $(grep -c 'intervention: sdd run --budget-override' "$MDIR/checkpoint.md")"
sed -i 's/^BUDGET_MISSION_USD=150$/BUDGET_MISSION_USD=0/' .sdd/config.sh
: > "$LEDGER"
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1 || true
assert_eq "BUDGET_MISSION_USD=0 means no ceiling: no budget-exhausted row, a session opens" "0 yes" \
  "$(grep -c . <<< "$(rows 'select(.kind == "budget-exhausted") | .kind')") $(grep -q . <<< "$(rows 'select(.event == "session") | .event')" && echo yes || echo no)"

# Zero is numeric, not a prefix. The former `0|0.*` case disabled every positive fractional
# ceiling, so the matrix below keeps zero's equivalent spelling beside positive values on both
# sides of the boundary. Each journal is rewritten to one literal cost: expectations do not reuse
# mission_cost_usd, and a session from one case cannot move the next case across its threshold.
budget_log_cost() { # budget_log_cost <literal USD already spent>
  printf '2026-01-01T10:00:00-03:00  EXEC  agent=sdd-executor  model=opus  session=budget-case  rc=0  dur=1s  cost_usd=%s  log=/dev/null\n' \
    "$1" > "$PLOG"
}

sed -i 's/^BUDGET_MISSION_USD=0$/BUDGET_MISSION_USD=0.00/' .sdd/config.sh
budget_log_cost 1.00
: > "$LEDGER"
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1 || true
assert_eq "numeric zero written as 0.00 also disables the ceiling" "0 yes" \
  "$(grep -c . <<< "$(rows 'select(.kind == "budget-exhausted") | .kind')") $(grep -q . <<< "$(rows 'select(.event == "session") | .event')" && echo yes || echo no)"

sed -i 's/^BUDGET_MISSION_USD=0.00$/BUDGET_MISSION_USD=0.50/' .sdd/config.sh
budget_log_cost 0.49
: > "$LEDGER"
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1 || true
assert_eq "a fractional ceiling permits spend below it" "0 yes" \
  "$(grep -c . <<< "$(rows 'select(.kind == "budget-exhausted") | .kind')") $(grep -q . <<< "$(rows 'select(.event == "session") | .event')" && echo yes || echo no)"

budget_log_cost 0.50
: > "$LEDGER"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "a fractional ceiling stops spend equal to it before a session" "3 1 budget-exhausted" \
  "$rc $(nrows) $(rows '.kind')"

budget_log_cost 1.00
: > "$LEDGER"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "a fractional ceiling stops spend above it before a session" "3 1 budget-exhausted" \
  "$rc $(nrows) $(rows '.kind')"

sed -i 's/^BUDGET_MISSION_USD=0.50$/BUDGET_MISSION_USD=2/' .sdd/config.sh
budget_log_cost 1.00
: > "$LEDGER"
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1 || true
assert_eq "an integer ceiling permits spend below it" "0 yes" \
  "$(grep -c . <<< "$(rows 'select(.kind == "budget-exhausted") | .kind')") $(grep -q . <<< "$(rows 'select(.event == "session") | .event')" && echo yes || echo no)"

budget_log_cost 3.00
: > "$LEDGER"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "an integer ceiling stops spend above it before a session" "3 1 budget-exhausted" \
  "$rc $(nrows) $(rows '.kind')"
sed -i '/^BUDGET_MISSION_USD=/d' .sdd/config.sh
cp "$OUTSIDE/plog.bak" "$PLOG"
: > "$LEDGER"

# --- the EXEC row carries how many increments were left --------------------
# `outcome` cannot tell the pipeline's DESIGNED loop (one session per increment, the gate red
# until the last one) from real churn while the only facts on the row are the gate's verdict and
# whether the disk moved. Measured on 2026-08-29 over the real ledger: 46 of 72 EXEC rows read
# `churned` and about 5 of them were. The count gate_EXEC already computes for its own "N of M"
# sentence is what closes the hole, and it has to reach the row as NUMBERS — prose in `gate_why`
# is not a field, and parsing it back is the reader guessing at what the writer knew.
#
# The stub closes ONE of two increments on its first call and does nothing afterwards: the
# designed loop in miniature. Session 1 advances (2 → 1) with the gate still red; session 2 and
# its inline retry stand still, which is what churn actually looks like.
echo "== the EXEC row carries how many increments were left =="
: > "$LEDGER"
CKPT_TALLY_SAVED="$OUTSIDE/checkpoint.tally-saved"
cp "$MDIR/checkpoint.md" "$CKPT_TALLY_SAVED"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
| I2 | slice two | `true` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: two pending increments"
# OUTSIDE the fixture repo, like every other instrument in this file: a marker under $FIX would be
# swept into the next block's `git add -A` and move `state_fingerprint` because the TEST wrote,
# not because the session did.
TALLY_MARKER="$OUTSIDE/tally-once"
rm -f "$TALLY_MARKER"
# The hash is read BEFORE the stub's own commit and a commit follows it, exactly like the
# `done`-with-a-real-commit stub further down: gate_EXEC demands an ANCESTOR of HEAD, not merely
# an object in the database, so a hash taken after the commit would be refused.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$TALLY_MARKER" ]; then
  : > "$TALLY_MARKER"
  h=\$(git -C "$FIX" rev-parse --short HEAD)
  sed -i "/^| I1 /s/| pending | — |/| done | \$h |/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the session closed one increment"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1
assert_eq "an EXEC row carries pending_before, pending_after and increments_total" "2 1 2" \
  "$(jq -r -s '.[0] | "\(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"
# The retry takes no snapshot of its own: the gate ran BETWEEN the two passes, so the first pass's
# `pending_after` already is the retry's starting point. Reading the checkpoint again there would
# sample a file the gate had judged one line earlier, and the retry would be credited with the
# progress of the pass before it. The `!= null` term is the floor — without it two absent fields
# satisfy the equality and the assertion measures nothing.
assert_eq "the inline retry starts where the first pass ended" "true" \
  "$(jq -s '.[2].auto_retry == true and .[1].pending_after != null
            and .[2].pending_before == .[1].pending_after' "$LEDGER")"

# --- a checkpoint the gate REFUSED publishes no count ----------------------
# `pending_before` is a photograph, `pending_after` is a VERDICT: the gate publishes it only after
# the validation loop, so a checkpoint marked `done` with no commit — the "a label is not an
# artifact" refusal — cannot buy its session an `advanced`. The row keeps the honest before and
# leaves the after null, which is exactly what makes the reader fall back to `moved`.
echo "== a refused checkpoint publishes no count =="
: > "$LEDGER"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
| I2 | slice two | `true` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: two pending increments again"
rm -f "$TALLY_MARKER"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$TALLY_MARKER" ]; then
  : > "$TALLY_MARKER"
  sed -i "/^| I1 /s/| pending | — |/| done | — |/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: a label with no artifact"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1
assert_eq "a done without commit publishes no pending_after" "2 null null" \
  "$(jq -r -s '.[0] | "\(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"

# --- blocking an increment is the line STOPPING, not an increment advancing ---
# The sibling of the block above, and the one the ordering inside gate_EXEC missed. `blocked` is a
# valid checkpoint status, so the validation loop lets it through; the counts are published, and
# only THEN does the Jidoka refusal fire. But checkpoint_tally counts `pending|doing` and files
# `blocked` in a bucket of its own, so a session that gave up on an increment lowers `pending` by
# one exactly like a session that finished it: pending_before 2, pending_after 1, and `outcome`
# reads `advanced` over the one session in the whole pipeline that stopped the line.
#
# Fail-open in the flattering direction, which is the failure this mission exists to prevent, and
# it is not hypothetical: of the 2 EXEC rows still reading `churned` in the real ledger on
# 2026-08-30, ONE is exactly this session (sales_quote/20260825-cif-forma-pagamento, gate_why
# "1 increment(s) 'blocked' — Jidoka: the line stops"). It reads honestly today only because it
# predates the fields; written by this runner it would read `advanced` at 0% waste, and the
# instrument would lose its last accusation about a stopped line. The usage text of `sdd autonomy`
# promises "the EXEC session that CLOSED an increment" — blocking one is not closing it.
#
# The refusal has to publish NOTHING, like the `done`-with-no-commit refusal above: `pending_after`
# is a verdict, and there is no verdict to give about a checkpoint the gate is about to refuse for
# Jidoka. `pending_before` stays — it is a photograph, taken before the session, and it is what
# keeps this assertion from passing over an empty ledger.
echo "== a blocked increment publishes no count =="
: > "$LEDGER"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
| I2 | slice two | `true` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: two pending increments, before the block"
rm -f "$TALLY_MARKER"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$TALLY_MARKER" ]; then
  : > "$TALLY_MARKER"
  sed -i "/^| I1 /s/| pending | — |/| blocked | — |/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the session gave up on the increment"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1
assert_eq "a blocked increment publishes no pending_after" "2 null null" \
  "$(jq -r -s '.[0] | "\(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"
# The witness, and it is not decoration: without it the assertion above is satisfied by ANY refusal
# that publishes nothing — an invalid status token, a checkpoint the stub failed to write — and it
# would go on passing over a fixture that stopped reaching the Jidoka path at all.
assert_eq "and the refusal that produced it is the Jidoka one" "true" \
  "$(jq -r -s '.[0].gate_why | test("Jidoka: the line stops")' "$LEDGER")"

# --- the inline retry starts where the pass before it stopped ---------------
# The third member of the family above, and the one the two blocks before it do NOT reach: they
# both stop at the FIRST pass, whose `pending_before` is the photograph cmd_run takes before the
# session opens. The inline retry gets its `pending_before` from a different place — `exec_after`,
# the first pass's PUBLISHED count — and when that first gate refused before publishing (either of
# the two refusals above) `exec_after` is the empty string, so the retry row was born with
# `pending_before: null`.
#
# That null is not inert, and this is the measured harm: `historic_progress` fires on ANY EXEC row
# whose `pending_before` is null and whose `gate_why` carries the `N of M` prose, so a row written
# by TODAY's runner falls down the compatibility path built for rows written before the fields
# existed. It is then handed a `pending_before` of M — the TOTAL, because the memory is empty —
# and reads `advanced` over a retry that advanced nothing. Reproduced end to end on 2026-08-30 with
# a real `sdd run` over this very fixture: the pass photographs `pending_before 1`, the retry
# leaves `pending_after 1`, and the reader answered `advanced` off a fabricated `2`. Fail-open in
# the flattering direction — the same family as the null guard of I2 and the Jidoka block above,
# and the failure this whole mission exists to prevent.
#
# Two further consequences the fix closes: `sdd autonomy` counted that row in its
# "older than the pending fields" disclosure, which is false about a row minutes old; and that
# count is the DELETION SIGNAL for the compatibility path, so the path could never reach zero.
#
# The fix is sound because cmd_run reaches its inline retry ONLY when `moved == "false"` — the
# first pass changed nothing, and `state_fingerprint` includes the checkpoint's md5 — so the file
# the retry starts on is byte-identical to the one the photograph read.
echo "== the inline retry records the count it started from =="
# THE REFUSAL THAT PUBLISHES NOTHING IS AN ADR DRIFT, and it used to be a `done` with no commit.
# Since 20260922-o-motivo-da-fase that one is an unreadable CELL: door 1 refuses it before any
# session and door 2 refuses the retry over it, so the runner no longer buys the world this block
# needs through a cell — which is the point of that mission, not an accident of this fixture. What
# still refuses before publishing WITHOUT arming GATE_EXEC_CELL is the ADR verdict at the top of
# gate_EXEC: ADR_CHECK=block over a mission with no `adr:`. `--phase EXEC` because under block the
# derivation would stop at PLAN, which asks for the same decision.
: > "$LEDGER"
printf 'ADR_CHECK=block\n' >> .sdd/config.sh
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $(git rev-parse --short HEAD) |
| I2 | slice two | \`true\` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: an undecided adr under block, and one increment still pending"
rm -f "$TALLY_MARKER"
# The FIRST session changes nothing — that is the only way to reach the inline retry, which is
# guarded on `moved == false`. The SECOND decides the ADR, so the retry's gate gets past the
# verdict and PUBLISHES a count while the pass before it did not.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$TALLY_MARKER" ]; then
  : > "$TALLY_MARKER"
elif ! grep -q '^adr: none$' "$MDIR/00-missao.md"; then
  sed -i 's/^aprovacao: auto$/aprovacao: auto\nadr: none/' "$MDIR/00-missao.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the retry decides the adr"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" --phase EXEC >/dev/null 2>&1
sed -i '/^ADR_CHECK=block$/d' .sdd/config.sh
sed -i '/^adr: none$/d' "$MDIR/00-missao.md"
git add -A && git commit -qm "chore: back to no ADR check" >/dev/null 2>&1
# The floor, and it is what keeps the assertion below from passing over a run that never retried:
# it names the FIRST pass, proves it is the non-retry one, and proves its gate published nothing.
assert_eq "the pass before the retry is the one that published nothing" "false 1 null null" \
  "$(jq -r -s '.[0] | "\(.auto_retry) \(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"
assert_eq "the inline retry records the count it started from" "true 1 1 2" \
  "$(jq -r -s '.[1] | "\(.auto_retry) \(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"
# The harm, asserted where it lands rather than only at the writer: with a measured
# `pending_before` no row of this run is eligible for the compatibility path, so the reader's
# disclosure — which is also the signal that says when that path can be deleted — stays silent.
autonomy_out="$("$SDD" autonomy --all-repos 2>/dev/null)"
assert_eq "and no row this runner wrote is read as one that predates the fields" "0" \
  "$(grep -c 'read their progress from gate_why' <<< "$autonomy_out" || true)"

# --- the EXEC counts do not follow the run into the next phase -------------
# GATE_EXEC_PENDING outlives the gate that set it BY DESIGN — cmd_run reads it one screen after
# the call — so the phase guard at the read site is the only thing keeping the next phase's row
# from inheriting it. This block builds the sequence where that is reachable, and it took a
# sabotage pass to find out which sequence that is: `current_phase` runs as `$(...)`, so the
# gate_EXEC it evaluates on every lap sets those globals in a SUBSHELL that dies immediately, and
# the run→REVIEW fixture further down cannot reach the leak at all. The one that can is an EXEC
# gate that PASSES in the parent shell — door 1's own `gate_"$phase"` call — followed by another
# lap that opens a session for the next phase.
#
# A QA row carrying `pending_after: 0` would tell the judge QA advanced an increment it never had,
# and `waste` would fall for free across every mission in the ledger.
echo "== the EXEC counts do not follow the run into the next phase =="
: > "$LEDGER"
cp "$CKPT_TALLY_SAVED" "$MDIR/checkpoint.md"
git add -A && git commit -qm "chore: back to the single pending increment"
rm -f "$TALLY_MARKER"
# One call closes the only increment AND writes the handoff, so gate_EXEC passes in the parent
# shell on this very lap; the next lap finds QA unsatisfied and opens a session for it.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$TALLY_MARKER" ]; then
  : > "$TALLY_MARKER"
  printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
  h=\$(git -C "$FIX" rev-parse --short HEAD)
  sed -i "/^| I1 /s/| pending | — |/| done | \$h |/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the last increment closed and the handoff written"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1
# The floor is the EXEC row itself: it proves the gate really did pass in the parent shell and
# really did publish, so the nulls one row later are a guard doing its job and not an empty ledger.
assert_eq "the EXEC row that closed the last increment says so" "EXEC pass 1 0 1" \
  "$(jq -r -s '.[0] | "\(.phase) \(.gate) \(.pending_before) \(.pending_after) \(.increments_total)"' "$LEDGER")"
# `step_after` is the QA sub-step derived AFTER the session (20260930-a-sub-etapa-que-andou), and
# it is QA's alone: an EXEC row carrying one would be a field no reader asked for, and the reader's
# sub-step arm keys on QA ranks. The EXEC row above is the floor — it proves the row exists.
assert_eq "a non-QA row carries step_after as null" "EXEC true" \
  "$(jq -r -s '.[0] | "\(.phase) \(has("step_after") and .step_after == null)"' "$LEDGER")"
# Since 20260930-a-sub-etapa-que-andou (I3) a QA row photographs its OWN checkpoint — the pair the
# reader's QA⇄EXEC arm reads — so the pair is `0 0`, the tally of a checkpoint with nothing pending,
# and never null. What still tells the leak apart is `increments_total`: QA never writes it, and
# EXEC's gate published `1` one lap earlier. That is the half `mut_LEDGER_progress_leaks_across_phases`
# turns red.
assert_eq "a non-EXEC row carries none of EXEC's counts" "QA 0 0 true" \
  "$(jq -r -s '.[1] | "\(.phase) \(.pending_before) \(.pending_after) \(.increments_total == null)"' "$LEDGER")"
# Row [2] is the same lap's INLINE RETRY of that QA session, and it is a THIRD read site of the
# globals — a door of its own, guarded by its own `if [ "$phase" = "EXEC" ]`. It was unprobed: with
# that guard removed the suite stayed green while the row came out carrying `pending_after: 0` and
# `increments_total: 1`, EXEC's numbers on a QA row, which is the reading that would tell the judge
# QA advanced an increment it never had. The fixture already wrote this row — the door cost a line
# to probe, not a world to build. One probe per door, the shape CLAUDE.md already spells out for
# handoff_blocked_escalation and app_down_escalation.
assert_eq "and so does the inline retry of that same non-EXEC phase" "QA true 0 0 true" \
  "$(jq -r -s '.[2] | "\(.phase) \(.auto_retry) \(.pending_before) \(.pending_after) \(.increments_total == null)"' "$LEDGER")"
# The REVIEW half of the same door is NOT asserted here, and the reason is measured rather than
# assumed: `current_phase` evaluates its gates in a `$(...)` subshell, so no gate_REVIEW ever runs
# in the parent shell of this fixture and GATE_REVIEW_ROUNDS is still the empty string it was born
# with. Removing the `[ "$phase" = "REVIEW" ]` guard at both read sites leaves this block GREEN —
# measured, 258 assertions, no failure. The world where the leak is reachable is a REVIEW gate that
# PASSES in the parent shell followed by a lap that opens a DOCS session, and it is built in
# `== a REVIEW round that passed does not follow the run into the next phase ==` below.

cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
rm -f "$MDIR/20-handoff-exec.md"
cp "$CKPT_TALLY_SAVED" "$MDIR/checkpoint.md"
git add -A && git commit -qm "chore: restore the single pending increment"
rm -f "$TALLY_MARKER"

# --- moved: true on a real change, false once nothing changes --------------
# Task 2 review measured this by hand: mutating `[ "$before" != "$after" ] && moved="true"` into a
# no-op left the whole suite GREEN, because every `claude` stub above is dead (rc 1) or dry — none
# of them ever touches the fixture repo, so `moved` was always "false" and nothing distinguished
# it from the mutant. `moved` is the headline number of the metric now (waste = sessions that did
# NOT move the disk), so this hole matters: a regression here both escalates BLOCKED on phases
# that are genuinely progressing and records every session as waste, with the suite still green.
#
# The stub is a SEPARATE PROCESS on every invocation of `claude`, so a shell variable set inside it
# would not survive to the next call — a marker FILE in the fixture counts invocations instead. On
# the first call it makes a real change (a new file) and commits it, which moves `git rev-parse
# HEAD` and therefore `state_fingerprint()`; on every later call it does nothing. No token, no
# network: the stub never shells out to the real `claude`.
#
# The real change CLOSES an increment, and it used to be a marker file alone. A commit that changes
# nothing the gate reads is the no-op commit of 20260922-o-motivo-da-fase: since then the second lap
# with the same reason stops as `no-work` before the second session this block measures. Closing
# I1 of two moves the gate's reason ("2 of 2" → "1 of 2"), so the second lap is still bought.
echo "== moved: true on a real change, false once nothing changes =="
: > "$LEDGER"
MOVE_MARKER="$FIX/.moved-once"
rm -f "$MOVE_MARKER"
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
| I2 | slice two | `true` → 0 | pending | — |
EOF
git add -A && git commit -qm "chore: two pending increments for the moved block"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$MOVE_MARKER" ]; then
  : > "$MOVE_MARKER"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: session made a real change"
  h=\$(git -C "$FIX" rev-parse --short HEAD)
  sed -i "0,/| pending | — |/s//| done | \$h |/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: and closed the increment it was for"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "the checkpoint never reaches done, so it still escalates no-progress" "3" "$rc"
assert_eq "three session rows plus one escalation" "4" "$(nrows)"
assert_eq "the first session actually moved the disk" "true" "$(jq -r -s '.[0].moved' "$LEDGER")"
assert_eq "the second session, with nothing left to change, records moved:false" "false" \
  "$(jq -r -s '.[1].moved' "$LEDGER")"
assert_eq "the inline retry (same iteration) also records moved:false" "false" \
  "$(jq -r -s '.[2].moved' "$LEDGER")"
assert_eq "escalates no-progress once the disk stops moving" "no-progress" \
  "$(jq -r -s '.[3].kind' "$LEDGER")"

# --- sdd retry, when it DOES move the disk, records moved:true -------------
# The "== retry invocation ==" block above ran against the DEAD stub (rc 1, never touches the
# fixture repo), so it never exercised `moved` for `cmd_retry` at all. Reusing the moving stub and
# marker file from the scenario above and resetting the marker makes the stub commit again on
# this next invocation — the mutation this catches: replacing `cmd_retry`'s own
# `[ "$before" != "$after" ] && moved="true"` with a no-op leaves the suite green today.
#
# The reset has to be COMMITTED, not just deleted from disk: the marker is already a tracked file
# from the section above, and an uncommitted `rm` followed by the stub recreating it with the same
# (empty) content is a no-op diff from HEAD — `git commit` finds nothing to commit, HEAD does not
# move, and the assertion would fail for a reason that has nothing to do with `cmd_retry`.
echo "== sdd retry that moves the disk records moved:true =="
: > "$LEDGER"
rm -f "$MOVE_MARKER"
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: reset move marker for the sdd-retry scenario"
"$SDD" retry "$MISSION" >/dev/null 2>&1
# Scoped to the session row: since I4 the escalation beside it carries no `moved` at all (the rule
# every non-session row here follows), and an unscoped filter would compare "true" against two lines.
assert_eq "sdd retry that changed the disk records moved:true" "true" \
  "$(rows 'select(.event == "session") | .moved')"

# --- the phase session stops being a blind spot while it runs ---------------
# `--output-format json` prints ONE blob, and only once the session is already over: the log file
# sits at 0 bytes for the ten minutes the phase takes, so a human watching a headless run has
# nothing to watch and a crashed session leaves no trace of how far it got. The runner now asks
# for `stream-json` and keeps the event stream in `<PHASE>-<ts>.stream.jsonl`, beside the
# `<PHASE>-<ts>.json` summary every other reader already knows. The replayed capture and its
# provenance are at the top of this file.
#
# Sabotage matrix (10 degradations of bin/sdd, control green, judged by the NAME of the assertion
# that falls — the I7 correction). Sole catchers, one per row:
#   buffered  — the session collected into a variable and written at exit → THE witness below
#   nostream  — the stream deleted once distilled                        → the whole-session shape
#   cost_field— the summary read for a field it no longer carries        → the cost parity
#   (in check-dry-run.sh: no_verbose → the --verbose count; both_formats → the absence half)
# Overlap, kept for the diagnosis and not for the coverage: `the .json summary is still exactly
# the result object` dies alongside the cost in all three sabotages that reach it, and never
# alone — it is what says WHY the cost went null instead of only that it did.
# Two survivors, named rather than hidden, and neither is reachable by any honest fixture: `head -1`
# for `tail -1`, and `select(true)` for `select(.type == "result")`. A real stream carries exactly
# one `result` object, so both are the SAME program on every input the CLI can produce — which is
# why mut_RUN_stream_summary_unfiltered anchors on the call site instead of on that body.
echo "== the phase session streams to disk while it runs =="
: > "$LEDGER"
# Hermetic: earlier blocks left their own phase logs here, written by stubs that answer nothing.
# `pipeline.log` is deliberately spared — a later block counts DEGRADED lines in it.
LOGDIR="$FIX/.sdd/logs/$MISSION"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err

# The witness of the whole increment, and the only way a test can tell "streamed" from
# "buffered": the stub replays the capture in TWO writes and, BETWEEN them, reads back the file
# its own stdout is pointing at. It records the file NAME and how many lines were already on disk
# mid-session. A bare line count would not separate the two worlds — the old runner also has a
# file under its stdout, so it would also answer 2. The NAME is what separates them: `.json`
# under the old format, `.stream.jsonl` under the new one.
STREAM_WITNESS="$OUTSIDE/stream-witness"
rm -f "$STREAM_WITNESS"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
head -2 "$STREAM_SAMPLE"
# /proc/\$\$/fd/1, never /proc/self/fd/1: command substitution runs in a forked subshell whose
# fd 1 is the capture PIPE, so \`self\` would resolve to \`pipe:[…]\` and the witness would report
# "no file under stdout" under BOTH runners — red, but for the mechanism instead of the defect.
# \$\$ keeps the stub's own pid inside the substitution, and that fd 1 is still the runner's file.
target="\$(readlink "/proc/\$\$/fd/1" 2>/dev/null)"
if [ -n "\$target" ] && [ -f "\$target" ]; then
  printf '%s %s\n' "\$(basename "\$target")" "\$(wc -l < "\$target")" > "$STREAM_WITNESS"
else
  printf 'no-file-under-stdout -1\n' > "$STREAM_WITNESS"
fi
tail -1 "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1

witness="$(cat "$STREAM_WITNESS" 2>/dev/null || echo 'no-witness -1')"
# `EXEC-20260816-120000.stream.jsonl 2` → suffix `stream.jsonl`, count `2`.
witness_suffix="${witness%% *}"; witness_suffix="${witness_suffix#*.}"
# ONE assertion for the pair, not two. The adversarial pass tried both halves separately and no
# sabotage separated them: the count alone caught nothing the suffix did not, because buffering the
# session puts a PIPE under stdout and both halves go at once. Two rules where the sabotage finds
# one is the duplication the I5 waiver collapse already paid for once in this mission.
assert_eq "mid-session the runner's stdout was ALREADY the stream file, with what it wrote on disk" \
  "stream.jsonl 2" "$witness_suffix ${witness##* }"

streams=(); for f in "$LOGDIR"/*.stream.jsonl; do [ -f "$f" ] && streams+=("$f"); done
# Whole session, not only its summary. Reported as "the first file that disagrees, named" instead
# of a boolean, so a red says WHICH phase lost its stream. The empty-set guard is not decoration:
# a `for` over zero files runs the body zero times and answers "ok", which is the vacuity this
# whole block exists to refuse — with no runner change at all it would have been born green.
stream_shape="ok"
[ "${#streams[@]}" -ge 1 ] || stream_shape="no stream file was written at all"
for f in "${streams[@]}"; do
  n="$(grep -c . "$f")"
  [ "$n" = 3 ] || { stream_shape="$(basename "$f") has $n line(s), expected 3"; break; }
done
assert_eq "each session left a stream holding the WHOLE session — the events AND the result" \
  "ok" "$stream_shape"

# Parity, the half that protects every existing reader. `--output-format json` printed exactly
# the terminal `result` object and nothing else, so the summary file has to keep holding exactly
# that: one line, `type == "result"`. Everything downstream (the cost below, the `.err` sibling,
# the journal's `log=`) was written against that shape and is untouched by the format change.
summary_shape="no summary file was written at all"   # same empty-set guard, same reason
for f in "$LOGDIR"/*.json; do
  [ -f "$f" ] || continue
  summary_shape="ok"
  n="$(grep -c . "$f")"
  t="$(jq -r '.type' "$f" 2>/dev/null)"
  [ "$n" = 1 ] && [ "$t" = "result" ] || { summary_shape="$(basename "$f"): $n line(s), type=$t"; break; }
done
assert_eq "the .json summary is still exactly the result object the old format printed" \
  "ok" "$summary_shape"
# The headline of the parity: the number the judge sums. Reading the stream as if it were one blob
# yields one jq answer PER LINE, `tonumber?` refuses the multi-line string, and the cost silently
# becomes null — the ledger going quiet about money with the suite still green.
assert_eq "the ledger reads the cost out of the streamed session, to the last digit" \
  "0.0362104" "$(jq -r -s '.[0].cost_usd' "$LEDGER")"

# --- two sessions inside one second are two transcripts, not one -----------
# BUG-20260821-session-log-overwritten-in-the-same-second, filed Data-Loss: the log file name
# carried second-resolution time and nothing else, so the second session of a phase landed on the
# first one's path and destroyed a transcript the runner had just told the operator to go read.
# The journal recorded both sessions faithfully, with two different ids, and pointed both at the
# SAME file — which is how the loss is provable rather than merely suspected.
#
# The phase that costs the most is the one most likely to lose its evidence, because retrying is
# what puts two sessions in the same second in the first place. This fixture does not wait for
# that coincidence: it FREEZES the clock for the ONE format a log name is built from — both naming
# sites, bin/sdd:330 and bin/sdd:1696, spell it `+%Y%m%d-%H%M%S` — so
# the collision is the regime the assertion runs in every time instead of a race it usually loses.
# Everything else the runner asks `date` for — the journal's -Iseconds stamp, the duration's %s —
# goes to the real binary untouched, and the floor below proves the freeze is armed before any
# verdict is read. An environment rule whose poison is not armed is decoration.
#
# One `sdd run` against a stub that answers and changes nothing spends TWO sessions of one phase
# (the session and the runner's own inline retry) and then escalates — the second reproduction the
# bug report names, and the one that needs no second invocation.
echo "== a second session in the same second does not overwrite the first =="
: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err "$LOGDIR"/gate-*.log

# Resolved through the DEFAULT path, never through $PATH: the stub directory is already in front
# of it, and a `date` that resolved to the stub being written would recurse forever.
REAL_DATE="$(command -p -v date)"
cat > "$OUTSIDE/stub/date" <<STUB
#!/usr/bin/env bash
case "\$*" in
  "+%Y%m%d-%H%M%S") printf '20260101-120000\n' ;;
  *)                exec "$REAL_DATE" "\$@" ;;
esac
STUB
chmod +x "$OUTSIDE/stub/date"

# The floor, read through the same PATH the runner will use. Two terms and not one: the frozen
# format has to be frozen AND the passthrough has to still answer, or a stub that froze everything
# would make the collision unreachable for a reason that has nothing to do with the runner.
freeze="frozen=$(date +%Y%m%d-%H%M%S) passthrough=$(date -Iseconds | grep -c .)"

# The check command counts its own executions. `printf` exits 0 exactly like the `true` it
# replaces, so no gate changes its mind — what changes is that the number of times run_check_cmd
# actually ran the command becomes readable, and that number is what its log files have to match.
# The memo makes the two equal by construction: a cache hit runs nothing and writes no file.
CHECK_WITNESS="$OUTSIDE/check-witness"
: > "$CHECK_WITNESS"
sed -i "s|^TEST_CMD=.*|TEST_CMD=\"printf 'x\\\\n' >> $CHECK_WITNESS\"|" "$FIX/.sdd/config.sh"

# The checkpoint is walked to `done` for this block ALONE, and the reason is that gate_EXEC returns
# on a pending increment BEFORE it ever reaches run_check_cmd — with the fixture's usual checkpoint
# the check command is unreachable and its log files could never exist to collide. Every increment
# done and the suite green, the gate now fails one line further on, at the missing
# 20-handoff-exec.md: the phase stays EXEC, the sessions still run, and TEST_CMD runs once per gate
# evaluation because invalidate_checks empties the memo after every phase. Restored below, so the
# blocks after this one read the fixture they were written against.
CKPT_SAVED="$OUTSIDE/checkpoint.saved"
cp "$MDIR/checkpoint.md" "$CKPT_SAVED"
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $(git -C "$FIX" rev-parse --short HEAD) |
EOF
git -C "$FIX" add -A && git -C "$FIX" commit -qm "chore: increment done, handoff still missing"

cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

# The journal is append-only and shared with every block above — deliberately never truncated here
# (a later block counts DEGRADED lines in it), so this run is read as the lines it ADDED.
JOURNAL="$FIX/.sdd/logs/$MISSION/pipeline.log"
jbefore="$(wc -l < "$JOURNAL" 2>/dev/null || echo 0)"
"$SDD" run "$MISSION" >/dev/null 2>&1
jnew="$(tail -n +$((jbefore + 1)) "$JOURNAL" 2>/dev/null || true)"

rm -f "$OUTSIDE/stub/date"
sed -i 's|^TEST_CMD=.*|TEST_CMD="true"|' "$FIX/.sdd/config.sh"
cp "$CKPT_SAVED" "$MDIR/checkpoint.md"
git -C "$FIX" add -A && git -C "$FIX" commit -qm "chore: restore the pending checkpoint"

sessions="$(grep -c "  EXEC  agent=" <<< "$jnew")"
pointers="$(grep -o 'log=[^ ]*' <<< "$jnew" | sort -u | grep -c .)"
# `transcripts` and not `streams`: an array by that name is live above, and shellcheck reads the
# reuse as SC2178 — the linter is right, two meanings for one name in one file.
transcripts=0; for f in "$LOGDIR"/EXEC-*.stream.jsonl; do [ -f "$f" ] && transcripts=$((transcripts + 1)); done

# Self-relative on purpose: the property is "one transcript per session", not "exactly two". The
# `ok` term is the anti-vacuity floor — with fewer than two sessions the counts agree trivially and
# the collision this block exists to reproduce never happened.
floor="ok"
[ "$sessions" -ge 2 ] || floor="only $sessions session(s) ran — the collision needs two"
[ "$freeze" = "frozen=20260101-120000 passthrough=1" ] || floor="the clock freeze is not armed: $freeze"
assert_eq "each session of one phase in one second left a transcript of its own, and the journal names it" \
  "$sessions $sessions ok" "$pointers $transcripts $floor"

# The same defect, one function over: run_check_cmd names the TEST_CMD log by time alone — and with
# no date at all, so two runs on different days at the same clock time collided too. It is the log
# GATE_WHY sends the operator to read, and `invalidate_checks` makes the gate run it again after
# every phase, so the overwrite is reachable inside a single process without any retry.
checklogs=0; for f in "$LOGDIR"/gate-*.log; do [ -f "$f" ] && checklogs=$((checklogs + 1)); done
runs="$(grep -c . "$CHECK_WITNESS")"
check_floor="ok"
[ "$runs" -ge 2 ] || check_floor="the check command ran $runs time(s) — the overwrite needs two"
assert_eq "each execution of the check command left the log the gate reason points at" \
  "$runs ok" "$checklogs $check_floor"

# --- and the human at the TERMINAL stops being the blind half -------------------------------
# The stream above closed the blind spot for whoever runs `tail -f` on the file. It did nothing
# for the person watching the run: `> "$streamfile"` takes claude's stdout off the terminal, so a
# phase prints its banner and then nothing for the ten to thirty minutes it lasts. Measured on
# the mission that introduced the stream: run alive, file growing 420 KB in 40 s, terminal silent.
# `stream_watch` is a background observer on the runner's OWN stderr — never a `tee`, because a
# pipeline would put the watcher's status where claude's has to be, which is the very defect the
# mutation below fixes in place.
#
# `SDD_PHASE_PROGRESS=1` forces it on: the guard is `auto` (a tty on fd 2) and no test has one, so
# without the override this whole behaviour would be unreachable from the suite — unsensored code
# shipped behind a condition the sensor can never meet.
echo "== the run says what it is doing while it does it =="
: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err

# The stub answers the sample AND exits non-zero: one run feeds both assertions, and the rc is
# what the second one is about.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat "$STREAM_SAMPLE"
exit 7
STUB
chmod +x "$OUTSIDE/stub/claude"

PROGRESS_ERR="$OUTSIDE/progress.err"
SDD_PHASE_PROGRESS=1 "$SDD" run "$MISSION" >/dev/null 2>"$PROGRESS_ERR" || true

# RED before the fix: nothing writes progress, so the marker is absent. The marker is asserted by
# NAME and not merely "stderr is non-empty" — warnings and gate reasons already land there, and a
# test that accepts any stderr would pass on a runner that only ever complains.
progress_seen="absent"
grep -q '⋯ session' "$PROGRESS_ERR" 2>/dev/null && progress_seen="present"
assert_eq "the phase reports progress on the terminal while the session runs" \
  "present" "$progress_seen"

# The watcher runs BESIDE the session, never in front of its exit status. Green before the fix by
# construction — there is no watcher to eat anything yet — and that is exactly what
# mut_RUN_progress_eats_rc is for: it moves the watcher into claude's pipeline, `rc` becomes the
# watcher's 0, and this line is the one that dies. Asserted from the JOURNAL and not from the
# runner's own exit code: the journal is what the kaizen judge reads, and a phase whose failure
# reaches the operator but not the record is the ledger blind spot all over again.
assert_eq "the session's own exit status still reaches the journal, not the watcher's" \
  "rc=7" "$(grep -o 'rc=[0-9]*' "$FIX/.sdd/logs/$MISSION/pipeline.log" | tail -1)"

# The session's stderr keeps going to its own file: progress is the RUNNER talking, and mixing the
# two would put the watcher's chatter inside the artifact that records what the session said.
assert_eq "the progress line did not leak into the session's .err sibling" \
  "" "$(cat "$LOGDIR"/*.err 2>/dev/null)"

# --- a session cut off mid-write does not take the whole run down with it ---
# The distillation above reads the stream with jq, and jq exits 5 the instant it meets a line it
# cannot parse — having already printed every well-formed object before it. A session killed while
# writing leaves exactly that shape: the whole events, the terminal `result` among them, and then
# a last line that starts and never ends. Under the runner's `set -euo pipefail` that 5 used to
# escape `stream_summary` and abort the bare call in `run_phase`. Measured on the un-fixed runner:
# rc **5**, terminal silent after the phase banner, `pipeline.log` without the phase line, and the
# ledger with **zero** rows — while `<PHASE>-<ts>.json` sat on disk holding the correct summary.
# The runner simply never lived to read what it had just written, and the session most worth
# recording is the one that produces this stream.
#
# The two assertions are ONE rule and its consequence, and the split is deliberate: the compound
# below dies to any degradation that lets the status escape, while the cost has an owner of its
# own — a "fix" that answers `{}` or `null` instead of the object jq did recover keeps the run
# alive and still empties the judge's money column. What is NOT here, for honesty: asserting that
# `<PHASE>-<ts>.json` still holds the result object would be born green, since the un-fixed runner
# writes that file correctly and only then dies.
echo "== a stream truncated by a killed session does not abort the run =="
: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat "$STREAM_SAMPLE"
# The kill, in one line: an object that starts and never closes, and no trailing newline after it.
printf '{"type":"assistant","message":{"content":[{"type":"tex'
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
# ONE assertion for the pair. The rc alone is a label and this repo does not grade labels; the row
# count alone would also read 0 in a world where jq is simply absent (`autonomy_have_jq` returns
# early and the run still ends 3). Together they are the artifact AND the verdict: the run reached
# its own no-progress escalation — two dead sessions plus the escalation — instead of dying on
# somebody else's exit status.
assert_eq "the run ends on its OWN verdict with the sessions in the ledger, not on jq's rc" \
  "3 3" "$rc $(nrows)"
assert_eq "and the cost is still distilled out of the truncated stream, to the last digit" \
  "0.0362104" "$(jq -r -s '.[0].cost_usd' "$LEDGER")"

# --- an unknown cost has a NAME, and the name is `?` ------------------------
# The journal's money column has two ways of coming out unknown and, until this block, no fixture
# reached either. Every stub above answers either the full capture (cost present, asserted to the
# last digit) or nothing at all with rc 1 — and the dead one leaves an EMPTY summary, which is the
# second shape below. The ledger could not tell the difference: `($cost | tonumber? // null)` maps
# "?", "null" and "" to the same null, so an assertion that only reads the ledger is green in every
# world. The JOURNAL is where it shows, and the journal is what a human reads to reconstruct a
# headless run: `cost_usd=` with nothing after it is an unlabelled hole where every other row says
# `?`, and `cost_usd=null` is jq's word for "the key was absent" being filed as if it were an answer.
#
# TWO worlds because the runner has two guards, one per shape, and neither had a fixture:
#   A. an answer that carries no money — the `// "?"` arm of the jq filter;
#   B. an answer with no terminal `result` at all, so the summary is empty and jq exits 0 having
#      printed nothing — the `[ -n "$cost" ]` arm, which the `|| echo "?"` does NOT cover.
# ONE assertion over both, with the floor of each world beside its verdict: the costless sample
# really is a result object with no money in it, and world B's summary really is empty. Without
# those two terms the world could stop being the world the assertion names and nothing would say so.
echo "== an unknown cost is journalled as '?' in both of its shapes =="
# The captured sample MINUS its money, derived with jq and never pasted: the provenance rule at the
# top of this file covers this line too. A result object typed out here would be this file's idea
# of the CLI's shape, and the runner would be measured against that idea forever.
COSTLESS_SAMPLE="$OUTSIDE/stream-costless.jsonl"
jq -c 'del(.total_cost_usd, .cost_usd)' "$STREAM_SAMPLE" > "$COSTLESS_SAMPLE"
costless_floor="$(jq -rs '[.[] | select(.type == "result")]
                          | "\(length) \([.[] | select(has("total_cost_usd") or has("cost_usd"))] | length)"' \
                          "$COSTLESS_SAMPLE")"

: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat "$COSTLESS_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" >/dev/null 2>&1
cost_a_journal="$(grep -o 'cost_usd=[^ ]*' "$FIX/.sdd/logs/$MISSION/pipeline.log" | tail -1)"
cost_a_ledger="$(jq -r -s '.[0].cost_usd' "$LEDGER")"

: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err
# The first two lines of the capture and no `result`: the shape a session killed before its verdict
# leaves behind. stream_summary finds nothing to distil, so the summary file is created and stays
# at zero bytes — which is the state the second guard exists for.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
head -2 "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" >/dev/null 2>&1
summary_b_lines="$(cat "$LOGDIR"/*.json 2>/dev/null | grep -c .)"
cost_b_journal="$(grep -o 'cost_usd=[^ ]*' "$FIX/.sdd/logs/$MISSION/pipeline.log" | tail -1)"
cost_b_ledger="$(jq -r -s '.[0].cost_usd' "$LEDGER")"

assert_eq "covered: an unknown cost is journalled as '?', both when the answer carries none and when there is no answer" \
  "1 0 cost_usd=? null 0 cost_usd=? null" \
  "$costless_floor $cost_a_journal $cost_a_ledger $summary_b_lines $cost_b_journal $cost_b_ledger"

# --- the journal says which effort the session was launched with ------------
# The stream carries no effort level (`per_turn_effort_active:true` is all it says), so the journal
# line is the only place a human can read it back. Both halves: with no EFFORT_* configured the
# field says the human's settings decided; with the phase's key set it says the value. The phase
# is read off the same line, so the pair cannot be satisfied by a line about another phase.
journal_effort() {
  awk '/  agent=/ { l = $0 } END {
    n = split(l, f, "  "); for (i = 1; i <= n; i++) if (f[i] ~ /^effort=/) e = f[i]
    print f[2] " " e
  }' "$FIX/.sdd/logs/$MISSION/pipeline.log"
}
effort_default="$(journal_effort)"
effort_phase="${effort_default%% *}"
case "$effort_phase" in PR) effort_key=EFFORT_PUBLISH ;; *) effort_key="EFFORT_$effort_phase" ;; esac
printf '%s="xhigh"\n' "$effort_key" >> "$FIX/.sdd/config.sh"
: > "$LEDGER"
rm -f "$LOGDIR"/*.json "$LOGDIR"/*.jsonl "$LOGDIR"/*.err
"$SDD" run "$MISSION" >/dev/null 2>&1
effort_set="$(journal_effort)"
sed -i '/^EFFORT_/d' "$FIX/.sdd/config.sh"
assert_eq "covered: the journal records effort=settings with no EFFORT_* and the configured value with one" \
  "$effort_phase effort=settings | $effort_phase effort=xhigh" \
  "$effort_default | $effort_set"

# --- --max-phases stops the run where the human asked -----------------------
# The option is parsed, counted and reported, and nothing ever ran it. It is the flag a human
# reaches for to spend ONE session and look at the result — the cheapest way to drive a headless
# runner by hand — so a regression here is silent and expensive in the same breath: the run simply
# keeps going and opens every session the pipeline has left.
#
# The row count is the half that says WHERE it stopped, and the ordering it pins is deliberate: the
# gate is evaluated and the ledger row written BEFORE the limit is tested, so the session that ran
# is recorded rather than dropped on the way out. One row and not zero; three (two sessions plus the
# no-progress escalation) is what the same fixture writes with no limit at all — measured two blocks
# up, where the dead stub runs to its own escalation.
#
# The message rides along because the count alone cannot tell a stop from a crash, and because the
# number in it is the parsed value: a parse that dropped the argument would leave `max_phases` at 0,
# the branch unreachable, and the run would escalate exactly as if the flag had never been typed.
echo "== --max-phases 1 stops after one phase, with the row already written =="
: > "$LEDGER"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
maxout="$( "$SDD" run "$MISSION" --max-phases 1 2>&1 )"; maxrc=$?
assert_eq "covered: --max-phases 1 stops after one phase, having written that phase's row first" \
  "0 1 said" \
  "$maxrc $(nrows) $(grep -q -- '--max-phases=1 reached' <<< "$maxout" && echo said || echo silent)"

# --- a kit without .git warns ONCE, not once per row ------------------------
# `autonomy_kit_stamp` used to be read as `stamp="$(autonomy_kit_stamp)"`, so the whole body ran in
# a subshell: its `AUTONOMY_SHA_WARNED=1` died with the command substitution, the flag was back to 0
# on the next call, and the warning its own comment calls "one-shot per process" fired once per
# ledger row. Nothing in the repo measured it, which is exactly why it survived review — the fix is
# publishing AUTONOMY_KIT_STAMP as a global instead of printing it.
#
# A kit copy WITHOUT .git is the only way to reach that branch at all: the real kit is a checkout.
# The copy takes the same set as check-mutation.sh's sandbox() — everything `sdd run` reads from
# $SDD_HOME and nothing more — and it lives in $OUTSIDE, since a kit copy under $FIX would be one
# more instrument inside the repo under test.
echo "== a kit that is not a git checkout warns once, not once per row =="
: > "$LEDGER"
KIT="$OUTSIDE/kit"
mkdir -p "$KIT"
# agents/ too: since the hat's boundary a kit copy without its hats is refused before any session
# (the hat's source file is a precondition of run_phase), and this regime is about the kit_sha.
cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$KIT/"
# Back to the dead stub: two sessions that change nothing, so the run writes three rows (two
# sessions plus the no-progress escalation) and the warning gets three chances to repeat.
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
# stderr only: `2>&1 >/dev/null` dups stderr onto the capture pipe FIRST, then sends stdout away.
err="$( "$KIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )"
assert_eq "three rows were written, so the warning had three chances" "3" "$(nrows)"
assert_eq "a kit with no .git yields kit_sha:null on every row" "true" \
  "$(jq -s 'all(.kit_sha == null)' "$LEDGER")"
assert_eq "and the warning appeared exactly once" "1" \
  "$(grep -c 'is not a git checkout' <<< "$err")"

# --- the REVIEW row carries the round it advanced ---------------------------
# The defect 20260829-o-incremento-que-andou closed for EXEC, one phase further on. REVIEW is a
# LOOP BY DESIGN — REVIEW_MAX_ITER rounds, each landing its own 40-review-r<N>.md — and `outcome`
# knew a single arm of progress, `pending_after < pending_before`, which exists for EXEC alone. An
# r1 that landed with real findings and did not reach Grade A therefore read `churned`. Measured on
# the real ledger of window 2: the REVIEW of 20260830-a-tela-que-mente-o-pagamento is the most
# expensive cell of the whole slice at US$ 47.81, labelled `leve` off `1 advanced · 1 churned`.
#
# `rounds_max` is a third field and not decoration: without it "3 of 3, the phase is out of budget"
# is indistinguishable from "3 of 10" — the reading the `increments_total` of EXEC exists to close.
#
# `--phase REVIEW`, and that is the point of this fixture rather than a shortcut to reach the
# phase. The ceiling check that already calls review_rounds_on_disk sits behind
# `[ "$phase" = "REVIEW" ] && [ -z "$force_phase" ]`, so a photograph taken THERE would write
# `rounds_before: null` on every round a human forces — and forcing a round is exactly how a human
# unblocks a mission, the case where the number matters most. Taken outside that guard, this run
# proves it.
#
# `--max-phases 1` keeps the run to the one session this block is about: the gate refuses (Grade B),
# the disk moved, and without the ceiling the loop would take another lap and another phase.
echo "== the REVIEW row carries the round it advanced =="
: > "$LEDGER"
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: exec handoff and a skipped QA, for the review round"
# Same ordering as every other done-increment fixture in this file: the hash is read BEFORE the
# commit that carries it, and a commit follows — gate_EXEC demands an ANCESTOR of HEAD.
REV_DONE_HASH="$(git rev-parse --short HEAD)"
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $REV_DONE_HASH |
EOF
git add -A && git commit -qm "chore: the increment is done, the mission is in REVIEW"
# Grade B, on purpose. A round that lands and PASSES is already `advanced` by the first arm of
# `outcome` (`gate == "pass"`), so a fixture whose gate passes cannot tell the new arm from the old
# one — the "red for the right reason" rule this repo pays for in CLAUDE.md. Here the gate refuses
# and the round still advanced, which is the only regime where the three fields mean anything.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat > "$MDIR/40-review-r1.md" <<'MD'
---
fase: REVIEW
gate: r1 landed with one real finding
---
### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Correctness | B | One real finding, fixed next round. |
MD
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: round one landed"
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" --phase REVIEW --max-phases 1 >/dev/null 2>&1
# The floor rides in the same assertion as the property: `REVIEW fail` proves the row is a REVIEW
# session whose gate REFUSED, so the round below is the designed loop advancing and not a passing
# gate wearing new fields. Read as three bare numbers this would go green over a gate that passed,
# where `outcome` never needed the new arm at all.
assert_eq "the REVIEW row carries rounds_before, rounds_after and rounds_max" "REVIEW fail 0 1 0" \
  "$(jq -r -s '.[0] | "\(.phase) \(.gate) \(.rounds_before) \(.rounds_after) \(.rounds_max)"' "$LEDGER")"
# Anti-vacuity of the regime: one lap, one session. A run that took a second lap would put another
# row here and the reading above would be about a session this block never described.
assert_eq "and --max-phases held the run to the one session this block is about" "1" "$(nrows)"

# --- a REVIEW round that passed does not follow the run into the next phase ---
# GATE_REVIEW_ROUNDS outlives the gate that set it BY DESIGN — cmd_run reads it one screen after the
# call — so the phase guard at the read site is the only thing keeping the next phase's row from
# inheriting a round count. A DOCS row carrying `rounds_after 1` over `rounds_before null` would
# tell the judge DOCS advanced a review round it never had.
#
# WHICH sequence reaches the leak took a sabotage pass to find out, exactly as it did for the EXEC
# sibling above: `current_phase` runs as `$(...)`, so every gate_REVIEW it evaluates sets the global
# in a subshell that dies immediately, and the `--phase REVIEW` block above cannot reach the leak at
# all. The one that can is a REVIEW gate that PASSES in the parent shell — door 1's own
# `gate_"$phase"` call — followed by another lap that opens a session for DOCS.
echo "== a REVIEW round that passed does not follow the run into the next phase =="
: > "$LEDGER"
rm -f "$MDIR"/40-review-r*.md
git add -A && git commit -qm "chore: no round on disk, so REVIEW is derived again"
# Call 1 lands a round that satisfies the gate — all Grade A, a real Rationale, a filled `gate:`
# field — and commits, so the tree is clean when gate_REVIEW reads it. Every later call does
# nothing: DOCS then spends a session and its inline retry without moving the disk, which is the
# cheapest way to get two non-REVIEW rows out of the lap that follows a passing REVIEW.
REVIEW_PASS_MARKER="$OUTSIDE/review-pass-once"
rm -f "$REVIEW_PASS_MARKER"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$REVIEW_PASS_MARKER" ]; then
  : > "$REVIEW_PASS_MARKER"
  cat > "$MDIR/40-review-r1.md" <<'MD'
---
fase: REVIEW
gate: suite green, tree clean, every criterion A
---
### Overall Grade

$(sed -n '/^| Criterion |/,/^$/p' "$ROOT/templates/review.md" | sed -e 's/<A>/A/g' -e 's/<[^|]*>/clean/g')
MD
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: round one landed clean"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" >/dev/null 2>&1
# The floor is the REVIEW row itself: it proves the gate really did pass in the parent shell and
# really did publish, so the nulls one row later are a guard doing its job and not an empty ledger.
assert_eq "the REVIEW row of the round that satisfied the gate says so" "REVIEW pass 0 1 0" \
  "$(jq -r -s '.[0] | "\(.phase) \(.gate) \(.rounds_before) \(.rounds_after) \(.rounds_max)"' "$LEDGER")"
assert_eq "a non-REVIEW row carries the three round fields as null" "DOCS true" \
  "$(jq -r -s '.[1] | "\(.phase) \(.rounds_before == null and .rounds_after == null
                                 and .rounds_max == null)"' "$LEDGER")"
# The inline retry is a read site of its own — a second door, with its own `if [ "$phase" = "REVIEW" ]`
# — and this fixture already writes the row, so probing it costs a line rather than a world. One
# probe per door, the shape CLAUDE.md spells out for handoff_blocked_escalation.
assert_eq "and so does the inline retry of that same non-REVIEW phase" "DOCS true true" \
  "$(jq -r -s '.[2] | "\(.phase) \(.auto_retry) \(.rounds_before == null and .rounds_after == null
                                 and .rounds_max == null)"' "$LEDGER")"

# The fixture is restored before the block below: a 40-review-r<N>.md left on disk is a round the
# NEXT block's REVIEW_MAX_ITER=1 ceiling would count, and its whole regime (the runner re-entering
# the draft branch lap after lap) depends on the ceiling not firing before the first session.
rm -f "$MDIR"/40-review-r*.md
git add -A && git commit -qm "chore: the round is off the disk again"

# --- the phase that closed WITHOUT buying a session -------------------------
# A gate that passes spending no session writes nothing anywhere, so the judge has to infer the
# closure from an ABSENCE — and it infers wrong: `phase_label`'s third clause asks "did the last
# SESSION pass?" and stamps `refez`, the loudest friction signal in the rubric, on a phase that
# closed clean. Measured on window 2, the QA of 20260830-o-rascunho-fantasma-do-mount. The runner
# records the FACT instead; check-kaizen.sh measures what the rubric then does with it.
#
# THE WORLD IS THE QA⇄EXEC FIX LOOP, and it is the one the pipeline is designed around rather than
# a contrivance: no state changes between a failing gate and the next derivation UNLESS a phase
# runs in between, so "the gate passed without a session" is reachable only by going BACKWARDS
# first. QA files a bug and the fix increment for it, gate_QA refuses; the next derivation lands on
# EXEC (an earlier phase, with an increment pending); EXEC closes both; the derivation after that
# finds gate_QA green with no second QA session anywhere.
#
# FOUR laps and not three, and the fourth is not padding: the row is written at the TOP of the lap
# that derives REVIEW, and `gate_failed[QA]` is never cleared, so a run that stops there proves
# nothing about the one-shot marker — the fixture's regime would be standing in for the property.
# Lap 4 derives DOCS with QA still carrying its failed verdict, which is the only world where a
# second row can be born. `--max-phases 4` then ends the run on the DOCS session, sparing the
# fixture the no-progress escalation a dead DOCS stub would otherwise reach.
echo "== the gate that closed without a session is recorded, not inferred =="
: > "$LEDGER"
rm -rf "$FIX/docs/qa"
rm -f "$MDIR/30-handoff-qa.md"
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: exec handoff, no QA artifact yet"
# The hash goes in only after its own commit exists, and a second commit follows: gate_EXEC demands
# the commit be an ANCESTOR of HEAD, not merely an object in the database.
GP_HASH="$(git rev-parse --short HEAD)"
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | true → 0 | done | $GP_HASH |
EOF
git add -A && git commit -qm "chore: the increment is done, so QA is what is derived"

GP_CALLS="$OUTSIDE/gatepass-calls"
: > "$GP_CALLS"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
echo x >> "$GP_CALLS"
n=\$(wc -l < "$GP_CALLS")
if [ "\$n" = "1" ]; then
  # The QA session: the handoff, one open bug an agent could close (anchor 3 refuses on it), and
  # the fix increment that will send the run BACKWARDS to EXEC.
  mkdir -p "$FIX/docs/qa/bugs"
  cat > "$FIX/docs/qa/bugs/b1.md" <<'MD'
# b1 — the mount draws a ghost
- **Status:** open
- **Closable by:** agent
MD
  printf -- '---\nfase: QA\nstatus: done\ngate: journey walked, evidence in the handoff\n---\n' \
    > "$MDIR/30-handoff-qa.md"
  cat > "$MDIR/checkpoint.md" <<'MD'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | true → 0 | done | HASH1 |
| F1 | fix the ghost | true → 0 | pending | — |
MD
  sed -i "s/HASH1/$GP_HASH/" "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: qa filed one bug and one fix increment"
elif [ "\$n" = "2" ]; then
  # The EXEC session: it closes the bug, which is what makes gate_QA pass later without QA ever
  # opening a second session — the whole point of this fixture.
  sed -i 's/Status:\*\* open/Status:** closed/' "$FIX/docs/qa/bugs/b1.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the fix increment landed"
  h2=\$(git -C "$FIX" rev-parse --short HEAD)
  sed -i "s/| F1 | fix the ghost | true → 0 | pending | — |/| F1 | fix the ghost | true → 0 | done | \$h2 |/" \
    "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: F1 is done"
  # Since the freshness of gate_QA (ADR 0018 §2) a handoff committed before a done F<n> holds QA, and
  # a real run would pay a QA:close session to rewrite it. This stub rewrites it here instead, so QA
  # still closes WITHOUT a session — which is what this fixture measures (the gate_pass row).
  printf -- '\nThe fixed bug was retested after F1.\n' >> "$MDIR/30-handoff-qa.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the QA handoff rewritten after the fix"
elif [ "\$n" = "3" ]; then
  # The REVIEW session lands a round that satisfies its gate, so the run takes a FOURTH lap and
  # gate_pass_rows is asked a second time with QA's failed verdict still on the books.
  cat > "$MDIR/40-review-r1.md" <<'MD'
---
fase: REVIEW
gate: suite green, tree clean, every criterion A
---
### Overall Grade

$(sed -n '/^| Criterion |/,/^$/p' "$ROOT/templates/review.md" | sed -e 's/<A>/A/g' -e 's/<[^|]*>/clean/g')
MD
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: round one landed clean"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" --max-phases 4 >/dev/null 2>&1
# THE FLOOR, and it comes first: without the QA→EXEC→REVIEW→DOCS sequence on disk every assertion
# below would be measuring an empty ledger and would pass by vacuity. The fourth phase is what
# makes "exactly one row" a statement about the one-shot marker instead of about the ceiling.
assert_eq "the fixture walked QA, back to EXEC, then on through REVIEW to DOCS" "QA EXEC REVIEW DOCS" \
  "$(jq -r -s '[.[] | select(.event == "session") | .phase] | join(" ")' "$LEDGER")"
# THE assertion of this increment: the closure is a row, not an absence.
assert_eq "the gate that closed without a session leaves a row naming the phase" "gate_pass QA" \
  "$(jq -r -s '[.[] | select(.event == "gate_pass")] | "\(.[0].event) \(.[0].phase)"' "$LEDGER")"
# THE ONE-SHOT, and it needs lap 4 to mean anything: `gate_failed[QA]` is never cleared, so every
# later derivation re-satisfies every other condition of the writer. Without the marker this reads
# 2 — one row per lap, into a file that is append-only by contract.
assert_eq "exactly one row: the closure is recorded once, not once per lap" "1" \
  "$(jq -s '[.[] | select(.event == "gate_pass")] | length' "$LEDGER")"
# THE NARROW CONDITION, and it is the assertion that keeps this writer from firing on every
# derivation. EXEC also closed its gate in this run — but it BOUGHT the session that closed it, so
# there is nothing here the ledger did not already say. `current_phase()` re-evaluates every gate
# on every derivation, so a writer without this condition would emit a row for every already-closed
# phase of every resumed run: up to six rows a lap, into a file that is append-only by contract.
assert_eq "a phase that closed WITH its own session gets no row" "0" \
  "$(jq -s '[.[] | select(.event == "gate_pass" and .phase == "EXEC")] | length' "$LEDGER")"
# The row belongs to the run and to the version, or the judge cannot put it on any axis. Same
# identity fields the escalation row carries, from the same three helpers.
assert_eq "it carries the run, the mission and the kit stamp" "true" \
  "$(jq -r -s --arg m "$MISSION" '[.[] | select(.event == "gate_pass")][0]
               | (.run_id | length) > 0 and .mission == $m
                 and .project == "fixture" and .invocation == "run"
                 and has("kit_sha") and has("kit_dirty")' "$LEDGER")"
# Session fields ABSENT, never zeroed — the same rule an escalation row obeys, for the same reason:
# a 0 here would enter the judge's arithmetic as a session that ran and did nothing.
# `. != null` is load-bearing and not belt-and-braces: jq 1.7 answers `null | has("rc")` with
# FALSE rather than an error (measured), so every conjunct below is satisfied by the absence of the
# row — the assertion would go green over an empty ledger, which is the vacuity this file spends
# its floors refusing.
assert_eq "and no session fields, because it spent no session" "true" \
  "$(jq -r -s '[.[] | select(.event == "gate_pass")][0]
               | . != null
                 and has("rc") == false and has("cost_usd") == false and has("moved") == false
                 and has("session") == false and has("gate") == false' "$LEDGER")"

# The human reader must not file a row the runner itself wrote under "unrecognized" — the same
# rule the `degraded` event bought one screen down, and the same failure it is: a disclosure line
# telling the operator the runner emitted something it does not understand.
gp_out="$("$SDD" autonomy 2>&1)"
assert_eq "the human reader does not call the recorded closure unrecognized" "0" \
  "$(grep -c 'unrecognized' <<< "$gp_out")"
assert_eq "it names the closure instead, so nothing leaves the accounting in silence" "1" \
  "$(num_before "$gp_out" 'gate\(s\) closed without a session')"
assert_bucket_sum "the buckets still sum to the header total (a recorded closure)" "$gp_out"

# --- cmd_retry photographs only the phase it is retrying --------------------
# `sdd retry` is the THIRD writer of the six count fields, beside cmd_run's first pass and cmd_run's
# inline retry, and it was the one with no assertion at all: the sibling probes above ("a non-REVIEW
# row carries the three round fields as null" and its EXEC twin) live in cmd_run and say nothing
# about this function. Sabotaged — either photograph guard deleted — the whole suite stayed green,
# and neither guard is inert: `review_rounds_on_disk` prints `0` rather than nothing, and
# `checkpoint_tally` always tallies. The row then carries counts the phase never had into the
# judge's arithmetic, which is the same contract break the cmd_run twin exists to refuse.
#
# THE FIXTURE IS FREE AT EXACTLY THIS POINT OF THE FILE, and that is why the block sits here rather
# than building a world of its own. The gate_pass block above leaves a mission whose EXEC, QA and
# REVIEW gates all pass, with a ROUND FILE and a full checkpoint still on disk — the one state where
# the sabotage is LOUD (`rounds_before: 1` on a DOCS row) instead of a `0` a reader could mistake for
# a count that was honestly taken.
#
# DECLARED, NO PROBE, and measured rather than assumed: the OTHER two guards of this function — the
# `review_after`/`review_max` and `exec_after`/`exec_total` pairs, read AFTER the gate call — are
# unreachable today. `cmd_retry` calls `gate_"$phase"` only for the phase it is retrying, and
# `current_phase()` runs its gates inside `$( )`, whose assignments die with the subshell; so
# `GATE_REVIEW_ROUNDS` and `GATE_EXEC_PENDING` still hold the empty string their declarations gave
# them (bin/sdd:736, :1015) and deleting those two guards changes no byte of the row. They stay
# because they decide WHICH failure the next writer gets the day a second gate call in the parent
# shell is added here. That is a world this fixture cannot build, NOT a claim that none exists —
# the distinction this repo paid for in d4deb35/7cbc8e2.
echo "== sdd retry photographs only the phase it is retrying =="
: > "$LEDGER"
# THE FLOOR, and it is a BLOCK-ORDERING CANARY rather than a probe of the guard — the distinction
# matters, and the first version of this comment got it wrong. It claimed that without the round
# file "the guarded and unguarded readings agree", which is measurably false: `review_rounds_on_disk`
# prints `0` when the glob matches nothing (bin/sdd:2686), `autonomy_session_row` maps `"0"` to the
# number 0 while `""` becomes null, and `0 == null` is FALSE in jq — so the sibling assertion below
# would catch the sabotage with or without this file. What the file actually protects is the
# IDENTITY of the block: remove it with an intact runner and the derivation lands on REVIEW instead
# of DOCS, so the three assertions below quietly stop being about a non-REVIEW `cmd_retry` row at
# all. Measured: four assertions of this block and the next go red that way. A floor whose stated
# reason is not its real reason is the false rationale this repo paid for in d4deb35/7cbc8e2, so the
# reason is written here as what it is.
assert_eq "the world has a round on disk, so the derived phase below is DOCS and not REVIEW" "1" \
  "$(find "$MDIR" -maxdepth 1 -name '40-review-r*.md' | wc -l)"
"$SDD" retry "$MISSION" >/dev/null 2>&1 || true
# The second floor: the phase actually retried is DOCS. If the derivation ever lands somewhere else
# the assertion below would be measuring the guard of the phase it is supposed to exempt.
# `length` counts the SESSION rows and not the file: since I4 a `sdd retry` that leaves the gate
# red also writes its escalation, so "one row" would be a claim about the escalation existing
# rather than about this retry having spent exactly one session.
assert_eq "the retried phase is DOCS, which is neither EXEC nor REVIEW" "DOCS retry 1" \
  "$(jq -r -s '[.[] | select(.event == "session")] | "\(.[0].phase) \(.[0].invocation) \(length)"' "$LEDGER")"
assert_eq "and its row carries all six count fields as null" "true" \
  "$(jq -r -s '.[0] | .rounds_before == null and .rounds_after == null and .rounds_max == null
                      and .pending_before == null and .pending_after == null
                      and .increments_total == null' "$LEDGER")"

# --- an inline retry that PASSES leaves no false closure --------------------
# `gate_failed[$phase]` is written at both session sites of cmd_run, and until now only the FIRST
# had a probe: deleting the retry's own write left the suite green under a comment that invokes "one
# probe per door". The consequence is not cosmetic. It is a FALSE `gate_pass` row — permanent, in a
# file that is append-only by contract — saying a phase closed WITHOUT a session about a phase that
# closed with the very retry sitting one row above it. It then feeds `phase_label` (where a closure
# outvotes the sessions before it) and the `$closed` count the human reader prints.
#
# THE WORLD IS THE ONE EVERY OTHER FIXTURE IN THIS FILE MISSES, and that is why it was still open:
# every inline-retry fixture here ends on a retry that FAILS, and a failing retry writes the same
# `1` the first pass already wrote, so the sabotage is invisible. The retry has to PASS — and then
# the run has to take ANOTHER lap, because gate_pass_rows speaks only from the derived branch.
echo "== an inline retry that passes leaves no false closure =="
: > "$LEDGER"
DOCS_CALLS="$OUTSIDE/docs-retry-calls"
: > "$DOCS_CALLS"
# Call 1 is the DOCS session and does NOTHING on purpose: cmd_run reaches its inline retry only
# through the `moved == "false"` guard. Call 2 IS that retry, and it lands the drift checklist that
# makes gate_DOCS pass, so the phase closes by BUYING a second session.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
echo x >> "$DOCS_CALLS"
n=\$(wc -l < "$DOCS_CALLS")
if [ "\$n" = "2" ]; then
  printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✅ | commit abc1234 |\n' \
    > "$MDIR/45-docs.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the retry landed the docs the first pass did not"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

"$SDD" run "$MISSION" --max-phases 2 >/dev/null 2>&1 || true
# FLOOR 1: the world was actually built. DOCS bought two sessions; the first failed its gate without
# moving the disk (the only route to the inline retry) and the second is the retry, which PASSED.
# Without this the assertion below goes green over any run that never reached a retry at all.
assert_eq "DOCS failed without moving, retried inline, and the retry passed" "2 fail false true pass" \
  "$(jq -r -s '[.[] | select(.event == "session" and .phase == "DOCS")]
               | "\(length) \(.[0].gate) \(.[0].moved) \(.[1].auto_retry) \(.[1].gate)"' "$LEDGER")"
# FLOOR 2: the run took the lap that ASKS. gate_pass_rows is called from the derived branch only, so
# a run that stopped on the passing retry would prove nothing about the verdict it left behind.
assert_eq "and the run took the next lap, so the writer was asked about DOCS" "DOCS DOCS PR" \
  "$(jq -r -s '[.[] | select(.event == "session") | .phase] | join(" ")' "$LEDGER")"
# THE assertion: a phase that closed WITH its own retry session did not close for free.
assert_eq "the phase whose inline retry passed gets no closure row" "0" \
  "$(jq -s '[.[] | select(.event == "gate_pass")] | length' "$LEDGER")"

# The fixture is restored for the block below, which needs a mission sitting in REVIEW: the QA
# tree, the QA handoff and — the one that bites — the round file lap 3 landed. A 40-review-r<N>.md
# left here is a round the next block's REVIEW_MAX_ITER=1 ceiling counts BEFORE its first session,
# and its whole regime (the runner re-entering the draft branch lap after lap) depends on the
# ceiling not firing that early. Measured: 15 assertions of that block died on the leftover file.
rm -rf "$FIX/docs/qa"
# `45-docs.md` joins the sweep because the block just above landed one: left on disk it makes
# gate_DOCS pass, and the degradation block below derives its phase from the same gates.
rm -f "$MDIR/30-handoff-qa.md" "$MDIR/45-docs.md" "$MDIR"/40-review-r*.md
git add -A && git commit -qm "chore: the qa artifacts, the round and the docs are off the disk again"

# --- the self-degradation review→draft leaves a trace -----------------------
# PUBLISH_ON_REVIEW_BLOCKED=draft is the runner deciding, ALONE, to stop reviewing and publish a
# draft PR anyway — the most interesting autonomy event a mission can produce. Until this
# assertion existed the branch's `force_phase="PR"; continue` jumped over BOTH writers (the
# journal and the ledger), so the whole history of the event was a run of failing REVIEW sessions
# followed by a PR phase, with nothing anywhere saying why. The judge reads the series; this
# event was invisible to it.
#
# Reaching the branch is the expensive part of the fixture: the mission has to actually BE in
# REVIEW, so PLAN, TICKET, EXEC and QA must all pass first. And the REVIEW session has to MOVE the
# disk — with a dead stub the no-progress escalation fires on the inline retry and the budget
# branch is never reached at all.
echo "== the self-degradation review→draft writes exactly one row =="
: > "$LEDGER"
cat >> .sdd/config.sh <<'EOF'
REVIEW_MAX_ITER=1
PUBLISH_ON_REVIEW_BLOCKED="draft"
EOF
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: exec handoff and a skipped QA"
# The hash goes into the checkpoint only AFTER its own commit exists, and a second commit follows:
# gate_EXEC demands the commit be an ANCESTOR of HEAD, not merely an object in the database.
DONE_HASH="$(git rev-parse --short HEAD)"
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $DONE_HASH |
EOF
git add -A && git commit -qm "chore: the increment is done"

# Moves the disk on EVERY call — the REPETITION regime, and the whole reason the F1 increment
# exists. This stub used to move on the first call only, which held the runner to a single lap of
# the draft branch; "the degradation wrote exactly one row" below was then a property of the
# FIXTURE, not of the code. Under a stub that always moves, the run goes REVIEW→PR→REVIEW with the
# REVIEW budget still blown, re-enters the branch on every lap, and the pre-F1 runner wrote one row
# per lap: 3 rows for 1 degradation, against the "exactly one" of the mission's metric 3. It is the
# THIRD vacuity of this mission — after I1's shared rc 3 and I2's never-reached draft branch — and
# the reason a fixture regime is never allowed to stand in for the property being asserted.
DRAFT_LAPS="$OUTSIDE/draft-laps"
: > "$DRAFT_LAPS"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
echo x >> "$DRAFT_LAPS"
wc -l < "$DRAFT_LAPS" > "$MDIR/churn.txt"
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: the session changed something"
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"

# stderr only (`2>&1 >/dev/null`), the same idiom the kit-stamp block above uses: the warn line is
# the runner announcing out loud that it entered the branch, and counting it is what proves the
# regime. It is deliberately OUTSIDE the one-shot guard in bin/sdd — the runner really is jumping
# to PR on this lap, and an assertion over the writers must not be its own witness.
draft_notes0="$(grep -RhcE '^[[:space:]]*-[[:space:]]*intervention:' "$MDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}')"
err="$( "$SDD" run "$MISSION" 2>&1 >/dev/null )"; rc=$?
assert_eq "the run still ends in an escalation, whichever path took it there" "3" "$rc"
# #227: the jump writes force_phase too, and that hand is the runner's — the PR lap it forces opens
# a session and must still write no `- intervention:` note. The CLI value is consumed by the first
# lap; read off the whole mission directory, so a note in either notes file counts.
assert_eq "the draft jump is the runner's hand: its forced PR lap writes no intervention note" "+0" \
  "+$(( $(grep -RhcE '^[[:space:]]*-[[:space:]]*intervention:' "$MDIR" 2>/dev/null | awk '{s += $1} END {print s + 0}') - draft_notes0 ))"
# I9 — THE LOOP HALF. `force_phase="PR"` never ended the run: PR ran, its own gate failed, and
# `current_phase` handed REVIEW straight back with the budget still blown, so the runner re-entered
# the branch lap after lap (measured before the fix: warn 3×, PR sessions 3). F1 closed the RECORD
# half — one row per run — and left the spin itself in TODO.md. This closes the spin: the draft PR
# gets ONE chance, and if its gate fails too the run ends on the `blocked`/`budget-exhausted` pair
# that already sat below the branch. No new event entered the ledger's enum.
#
# The five assertions below were put through a sabotage pass, and the matrix is worth writing down
# because it is NOT the obvious one. The announcement count no longer witnesses the loop at all:
# the warn moved inside the one-shot guard, so `degraded_logged` pins it and restoring the spin
# leaves it at 1. What it is the SOLE catcher of is the warn moving back OUTSIDE that guard, where
# the terminal announces "moving on to PR" on the very lap the run ends. The spin itself is caught
# by the session count and the phase; see each assertion for its own owner.
laps="$(grep -c 'moving on to PR in draft mode' <<< "$err")"
assert_eq "the draft jump is announced once, because it now happens once" "1" "${laps:-0}"
# Sole catcher of the spin's session cost, and the assertion that dies loudest if the branch stops
# being reached at all.
assert_eq "and the draft PR got exactly the one session it was promised" "1" \
  "$(jq -s '[.[] | select(.event == "session" and .phase == "PR")] | length' "$LEDGER")"
# ANTI-VACUITY OF THE REGIME, in its I9 form — and the assertion this increment could most easily
# have got wrong. The old witness was "the branch was entered >= 2 times", which is the very number
# the fix drives down to 1: kept as-is it would fail on the fix, and simply flipped to "== 1" it
# would go green on a fixture that never reached the branch a SECOND time at all — the fixture
# standing in for the property again, the vacuity this block already paid for once.
#
# So the witness moves to the only row a second entry can produce. The FIRST entry `continue`s past
# the blocked pair below; the only way to reach it in phase REVIEW is to come back with the budget
# still blown — which is exactly the lap the pre-I9 runner spent spinning. `budget-exhausted` in
# REVIEW therefore proves both halves at once: the fixture is still in the repeating regime, AND
# the runner stopped instead of taking another lap.
#
# It is also the assertion that measured the defect most sharply: against the pre-I9 runner this
# read **PR**, not REVIEW. The spin did not merely waste laps — it handed the escalation to the
# phase that was never over budget, so the ledger blamed PR for a ceiling REVIEW had blown three
# laps earlier, and every reader downstream inherited that.
assert_eq "the run came BACK to the blown REVIEW budget — the lap the old runner spun on" "REVIEW" \
  "$(jq -r -s '[.[] | select(.event == "blocked")][0].phase' "$LEDGER")"
# THESE TWO WERE BORN GREEN, and they stay — the I3 precedent in this mission. Against the pre-I9
# runner the ending already carried `budget-exhausted` and already happened once, just in the wrong
# phase, so neither measured the defect. The sabotage pass is what earned them their place: each is
# the SOLE catcher of one way the fix could be got wrong later — inventing a `draft-exhausted` kind
# instead of reusing the pair (which all three `is_escalation` readers would file as unrecognized),
# and writing the row on the fall-through as well as in the branch.
assert_eq "and it ends on the pair that already existed, with no new event in the enum" \
  "budget-exhausted" "$(jq -r -s '[.[] | select(.event == "blocked")][0].kind' "$LEDGER")"
assert_eq "phase ceiling diagnostic keeps the blocked row's phase and original reason" \
  "sdd run stop: phase-ceiling — REVIEW: $(jq -r 'select(.event == "blocked") | .gate_why' "$LEDGER")" \
  "$(grep '^sdd run stop:' <<< "$err")"
# The DERIVED-BRANCH-ONLY rule of gate_pass_rows, and THIS is the fixture that reaches it — the
# only path in cmd_run where `force_phase` survives into a lap that already has a failed phase
# behind it. The degradation jumps to PR over a REVIEW whose gate is still failing; a writer
# running on that lap would read "every phase before PR has closed" off a derivation that never
# happened, and record that the phase the runner GAVE UP ON closed cleanly. That is the loudest
# possible lie in a ledger whose whole purpose is to hold what the runner measured, and it is one
# `else` away: measured by moving the call out of the derived branch, this reads 1.
assert_eq "the phase the runner gave up on records no gate closure" "0" \
  "$(jq -s '[.[] | select(.event == "gate_pass")] | length' "$LEDGER")"
assert_eq "exactly one blocked row: a run ends once" "1" \
  "$(jq -s '[.[] | select(.event == "blocked")] | length' "$LEDGER")"
# Kept from F1: a PR session with the REVIEW gate still failing can only exist BECAUSE the runner
# degraded — `current_phase` would hand back REVIEW forever otherwise. It is what says every
# assertion in this block is pointed at the right branch, and it holds with or without the writer.
assert_eq "and no REVIEW gate ever passed, so nothing but the degradation could have moved it" \
  "0" "$(jq -s '[.[] | select(.phase == "REVIEW" and .gate == "pass")] | length' "$LEDGER")"
# THE METRIC OF F1, and now a property of the code rather than of the stub: the runner lowered its
# own bar ONCE in this run and the ledger says so once, however many laps the REVIEW→PR→REVIEW loop
# takes afterwards with the budget still blown. The laps are a defect of their own — the loop half
# — and it stays in TODO.md; what this asserts is the RECORD half.
assert_eq "the degradation wrote exactly one row, however many laps the loop took" "1" \
  "$(jq -s '[.[] | select(.event == "degraded")] | length' "$LEDGER")"
# `degraded` and not `blocked`: `blocked` means the line STOPPED and the runner returns 3. Here
# the run went ON, to PR. Reusing `blocked` would have been cheaper — it inherits the kit_sha axis
# and the series aggregation for free — but it would record "stopped" for a run that continued,
# and the ledger exists to record fact.
assert_eq "the event says the run degraded, not that it stopped" "degraded" \
  "$(jq -r -s '[.[] | select(.event == "degraded")][0].event' "$LEDGER")"
assert_eq "kind names the degradation by enum, not by prose" "review-to-draft" \
  "$(jq -r -s '[.[] | select(.event == "degraded")][0].kind' "$LEDGER")"
assert_eq "the phase that degraded" "REVIEW" \
  "$(jq -r -s '[.[] | select(.event == "degraded")][0].phase' "$LEDGER")"
assert_eq "and the mission it happened in" "$MISSION" \
  "$(jq -r -s '[.[] | select(.event == "degraded")][0].mission' "$LEDGER")"

# D6 — the blocked line counts SESSIONS, not laps of the loop. `attempts[$phase]` rises on every
# lap that reaches the top with this phase, including the lap that escalates (which opens no
# session at all) and every later lap the REVIEW→PR→REVIEW loop takes. The number is the last thing
# a human reads when a run ends, and here it said `3 sessions` over a ledger holding ONE REVIEW
# session. Prefixed `output:` with the reader assertions further down, but it lives HERE because
# this is the only fixture in the file that reaches the budget branch at all — the mission has to
# really be in REVIEW, and the stub has to move the disk on every call.
#
# DIFFERENTIAL against the ledger, and `agree/total` rather than a single number: the branch is
# entered twice in this run (once to degrade, once to end it), so an assertion reading only the
# first occurrence would go green on a fix that repaired one voice and left the other. `0/0` is the
# vacuity floor — a fixture that stopped reaching the branch fails instead of passing on nothing —
# and the REVIEW session count on the left pins the regime that makes laps and sessions differ.
#
# `session[^ ]*` and not the literal spelling: the defect is the NUMBER, and a pattern written
# against the post-fix wording would have gone red on the plural alone — measured, it read `0/0`
# against the old runner and would have called a pure rename a fix.
rev_sessions="$(jq -s '[.[] | select(.event == "session" and .phase == "REVIEW")] | length' "$LEDGER")"
blocked_says="$(awk -v n="$rev_sessions" '
  { s = $0
    while (match(s, /[0-9]+ session[^ ]* without satisfying the gate/)) {
      total++
      if (substr(s, RSTART, RLENGTH) + 0 == n) agree++
      s = substr(s, RSTART + RLENGTH)
    } }
  END { printf "%d/%d", agree + 0, total + 0 }' <<< "$err")"
assert_eq "output: the blocked line counts the sessions the phase spent, not the laps of the loop" \
  "1 2/2" "$rev_sessions $blocked_says"
# The kit stamp is what puts the row on the version axis the whole ledger exists to measure. A
# writer that forgot it would still look fine in `sdd autonomy` and vanish from the series.
assert_eq "the row carries the kit stamp, so it lands on the version axis" "true" \
  "$(jq -s '[.[] | select(.event == "degraded")][0] | has("kit_sha") and has("kit_dirty")' "$LEDGER")"
assert_eq "it shares the run_id of the run that produced it" "true" \
  "$(jq -s '([.[] | select(.event == "degraded")][0].run_id) == (.[0].run_id)' "$LEDGER")"
# Same refusal as autonomy_blocked_row: a degradation spends no session of its own, so a 0 in the
# session fields would enter the judge's arithmetic as if it had.
assert_eq "no session fields on a degradation" "true" \
  "$(jq -s '[.[] | select(.event == "degraded")][0]
            | has("rc") == false and has("cost_usd") == false and has("moved") == false' "$LEDGER")"
assert_eq "the gate reason that triggered it rides along" "true" \
  "$(jq -s '([.[] | select(.event == "degraded")][0].gate_why | length) > 0' "$LEDGER")"
# The journal is the human's trail and the ledger is the judge's; the `continue` skipped BOTH, so
# both are asserted here.
assert_eq "the pipeline journal records it too" "1" \
  "$(grep -c 'DEGRADED' "$FIX/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || echo 0)"
# The human reader must not file a row the runner itself wrote under "unrecognized": that would
# just move the blind spot from the judge to the human.
#
# The kit stamp is NORMALISED first, and only for the reader assertions below. Since I3 the
# escalation table lives on the kit_sha axis and drops non-comparable rows, and the stamp these
# rows carry is whatever the kit checkout happened to be at test time: a dirty working tree (any
# EXEC session) or the no-.git copy check-mutation.sh sandboxes into make every row here
# non-comparable, and the block would pass in CI and fail on the developer's machine, or the other
# way round. The rows stay exactly as the RUNNER wrote them in every other respect — that they
# carry a stamp at all is asserted above, against the untouched ledger. The behaviour pair goes too
# (ADR 0014): the readers group by kit_rev when the row carries it, so normalising only the raw pair
# left every row here off the axis whenever bin/ was dirty — the EXEC session that adds a reader.
jq -c '.kit_sha = "deadbee" | .kit_dirty = false | .kit_rev = "deadbee" | .kit_rev_dirty = false' "$LEDGER" > "$LEDGER.norm" && mv "$LEDGER.norm" "$LEDGER"
out="$( "$SDD" autonomy 2>&1 )"
assert_eq "the human reader does not call it unrecognized" "0" "$(grep -c 'unrecognized' <<< "$out")"
assert_eq "it is counted as an escalation, by its kind" "1" \
  "$(grep -c 'review-to-draft: 1' <<< "$out")"
assert_bucket_sum "the four buckets sum to the header total (a ledger with a degradation)" "$out"
# The other half of metric 3: the judge has to read the same single degradation the human does.
# One instrument counting 1 while the other counts 3 is the divergence I3 closed for the axis —
# cardinality is the same failure one field over, so both readers are asserted, not just one.
series="$( "$SDD" kaizen --series 2>/dev/null )"
assert_eq "and the judge counts the same one, not one per lap" "1" \
  "$(jq -r '.latest.escalations["review-to-draft"] // 0' <<< "$series")"
assert_eq "with nothing pushed into the unrecognized bucket to get there" "0" \
  "$(jq -r '.excluded.unrecognized' <<< "$series")"

# --- A blocked handoff stops admission; a new declaration stops after the session. ---
echo "== blocked handoffs stop run and retry before admission =="
HANDOFF_CALLS="$OUTSIDE/handoff-calls"
BLOCK_QA_IN_SESSION="$OUTSIDE/block-qa-in-session"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf 'session\n' >> "$HANDOFF_CALLS"
if [ -f "$BLOCK_QA_IN_SESSION" ]; then
  printf -- '---\nfase: QA\nstatus: blocked\n---\n' > "$MDIR/30-handoff-qa.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: QA declares blocked during the session"
fi
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"

# The ledger and the harness stub count independently.
blocked_shape() { # <rc> -> "<rc>|<session rows>|<event>|<kind>"
  printf '%s|%s|%s|%s' "$1" \
    "$(jq -s '[.[] | select(.event == "session")] | length' "$LEDGER")" \
    "$(jq -r -s '[.[] | select(.event == "blocked")][0].event' "$LEDGER")" \
    "$(jq -r -s '[.[] | select(.event == "blocked")][0].kind' "$LEDGER")"
}

reset_handoff_probe() {
  : > "$LEDGER"
  : > "$HANDOFF_CALLS"
}

assert_preexisting_block() { # <phase> <handoff basename> <CLI arguments>
  local phase="$1" handoff="$2" out rc head
  shift 2
  reset_handoff_probe
  head="$(git rev-parse HEAD)"
  out="$("$SDD" "$@" 2>&1)"; rc=$?
  assert_eq "$*: preexisting $phase block returns 3 without a session or intervention" \
    "3|0|blocked|handoff-blocked|0|$head" \
    "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")|$(git rev-parse HEAD)"
  assert_eq "$*: one escalation names the $phase handoff in the ledger and on the terminal" \
    "1|1" "$(jq -r -s --arg phase "$phase" --arg path "$handoff" '
      [.[] | select(.event == "blocked")] |
      if length == 1 and .[0].phase == $phase and (.[0].gate_why | contains($path))
      then 1 else 0 end' "$LEDGER")|$(grep -Fc "BLOCKED in $phase — $handoff" <<< "$out")"
}

cp "$MDIR/00-missao.md" "$OUTSIDE/00-missao.before-ticket"
sed -i '2i versao: 0.0.1' "$MDIR/00-missao.md"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' .sdd/config.sh
printf -- '---\nfase: TICKET\nstatus: blocked\nissue: SQ-0\nsprint: none\n---\n' > "$MDIR/10-ticket.md"
git add -A && git commit -qm "chore: ticket declares blocked, JIRA on"
assert_preexisting_block TICKET 10-ticket.md run "$MISSION"
assert_preexisting_block TICKET 10-ticket.md retry "$MISSION"
assert_preexisting_block TICKET 10-ticket.md run "$MISSION" --phase TICKET
reset_handoff_probe
out="$("$SDD" run "$MISSION" --dry-run 2>&1)"; rc=$?
assert_eq "dry-run projects a blocked TICKET without invoking the stub or escalating" \
  "0|0|null|null|0|1" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")|$(grep -c 'DRY RUN: phase TICKET' <<< "$out")"

# The operator changes the handoff after deciding what to do. An ordinary red gate still
# admits sessions, including a ticket that is still missing its sprint.
printf -- '---\nfase: TICKET\nstatus: done\nissue: SQ-0\n---\n' > "$MDIR/10-ticket.md"
git add -A && git commit -qm "chore: ticket no longer blocked, sprint still missing"
reset_handoff_probe
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "run after the ticket block is cleared reaches the ordinary no-progress stop" \
  "3|2|blocked|no-progress|2" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")"
reset_handoff_probe
"$SDD" retry "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "retry after the ticket block is cleared admits one session" \
  "3|1|blocked|retry-gate-red|1" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")"

sed -i 's/^JIRA_ENABLED=true$/JIRA_ENABLED=false/' .sdd/config.sh
printf -- '---\nfase: TICKET\nstatus: blocked\n---\n' > "$MDIR/10-ticket.md"
git add -A && git commit -qm "chore: ticket declares blocked, Jira off"
reset_handoff_probe
ticket_head="$(git rev-parse HEAD)"
out="$("$SDD" run "$MISSION" --phase TICKET --max-phases 1 2>&1)"; rc=$?
ticket_escalations="$(jq -sc '[.[] | select(.event == "blocked") | [.phase, .kind, .gate_why]]' "$LEDGER")"
assert_eq "a forced TICKET with Jira disabled stops before admission when its handoff is blocked" \
  "3|0|blocked|handoff-blocked|0|$ticket_head|1|[[\"TICKET\",\"handoff-blocked\",\"10-ticket.md has status: blocked\"]]" \
  "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")|$(git rev-parse HEAD)|$(grep -Fc 'BLOCKED in TICKET — 10-ticket.md' <<< "$out")|$ticket_escalations"

reset_handoff_probe
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
assert_eq "derived execution skips a blocked TICKET when Jira is disabled" \
  "0|1|null|null|1|REVIEW" \
  "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")|$(jq -r 'select(.event == "session").phase' "$LEDGER")"

rm "$MDIR/10-ticket.md"
git add -A && git commit -qm "chore: leave no ticket handoff with Jira off"
reset_handoff_probe
"$SDD" run "$MISSION" --phase TICKET --max-phases 1 >/dev/null 2>&1; rc=$?
assert_eq "a forced TICKET with Jira disabled still opens a session without a handoff" \
  "0|1|null|null|1|TICKET" \
  "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")|$(jq -r 'select(.event == "session").phase' "$LEDGER")"

cp "$OUTSIDE/00-missao.before-ticket" "$MDIR/00-missao.md"
for lines in 20 21; do
  echo "== preexisting QA block with a $lines-line TL;DR =="
  {
    printf -- '---\nfase: QA\nstatus: blocked\n---\n## TL;DR\n'
    awk -v lines="$lines" 'BEGIN { for (i = 0; i < lines; i++) print "Evidence." }'
  } > "$MDIR/30-handoff-qa.md"
  git add -A && git commit -qm "chore: QA handoff declares blocked with a $lines-line TL;DR"
  assert_preexisting_block QA 30-handoff-qa.md run "$MISSION"
  assert_preexisting_block QA 30-handoff-qa.md retry "$MISSION"
  assert_preexisting_block QA 30-handoff-qa.md run "$MISSION" --phase QA
done

# PR is deliberately forced while QA is blocked. Only the selected phase's gate may stop
# admission. A legacy PR handoff without status still reaches the ordinary missing-URL failure.
printf -- '---\nfase: PR\n---\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: legacy PR record with no status or URL"
reset_handoff_probe
"$SDD" run "$MISSION" --phase PR >/dev/null 2>&1; rc=$?
assert_eq "forced PR reads its legacy handoff independently of the blocked QA" \
  "3|2|blocked|no-progress|2" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")"

# Force PR over an unapproved PLAN so the next lap proves that the runner rechecks the pipeline.
cp "$MDIR/00-missao.md" "$OUTSIDE/00-missao.before-pr"
sed -i 's/^aprovacao:.*/aprovacao:/' "$MDIR/00-missao.md"
printf -- '---\nfase: PR\npr_url: https://example.invalid/pr/1\n---\n' > "$MDIR/50-pr.md"
git add -- "$MDIR/00-missao.md" "$MDIR/50-pr.md"
git commit -qm "chore: fixture with a confirmable PR and pending PLAN"
mkdir -p "$OUTSIDE/pr-stub"
cat > "$OUTSIDE/pr-stub/gh" <<'STUB'
#!/usr/bin/env bash
[ "$1:$2" = pr:view ] || exit 1
[ "$(wc -l < "$PR_CALLS")" -ge "$PR_READY_AFTER" ] || exit 1
printf '%s\n' "$3" OPEN "$(git rev-parse HEAD)"
STUB
chmod +x "$OUTSIDE/pr-stub/gh"

pr_recheck_shape() { # <publisher calls before gh confirms> [extra run arguments]
  local ready_after="$1" out rc
  shift
  reset_handoff_probe
  out="$(PATH="$OUTSIDE/pr-stub:$PATH" PR_CALLS="$HANDOFF_CALLS" PR_READY_AFTER="$ready_after" \
    "$SDD" run "$MISSION" --phase PR "$@" 2>&1)"; rc=$?
  printf '%s|%s|%s' "$rc" "$(wc -l < "$HANDOFF_CALLS")" \
    "$(jq -sr 'map(select(.event == "session" and .phase == "PR") | .gate) | join(",")' "$LEDGER")"
  awk '
    /ok +gate PR:/ { printf "|gate" }
    /ok +gate PR \(on the retry\):/ { printf "|retry-gate" }
    /Rechecking the pipeline gates.*Wait for the runner to exit before editing or removing the worktree.*sdd checkout-owner.*CHECKOUT-FREE/ { printf "|notice" }
    /the PLAN phase is not headless/ { printf "|plan" }
    /--max-phases=1 reached/ { printf "|limit" }
    /BLOCKED in PR/ { printf "|blocked" }
  ' <<< "$out"
}
assert_eq "PR success announces the recheck before consulting PLAN" "2|1|pass|gate|notice|plan" "$(pr_recheck_shape 1)"
assert_eq "PR retry success announces the recheck before consulting PLAN" "2|2|fail,pass|retry-gate|notice|plan" "$(pr_recheck_shape 2)"
assert_eq "PR success stopped by --max-phases announces no recheck" "0|1|pass|limit" "$(pr_recheck_shape 1 --max-phases 1)"
assert_eq "a blocked PR after two failed gates announces no recheck" "3|2|fail,fail|blocked" "$(pr_recheck_shape 3)"

cp "$OUTSIDE/00-missao.before-pr" "$MDIR/00-missao.md"
rm -f "$MDIR/50-pr.md"

printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "$MDIR/30-handoff-qa.md"
write_blocked_pair_round() { # <round number> <status>
  printf -- '---\nfase: REVIEW\nrodada: %s\nstatus: %s\ngate: tests/run-all.sh green\n---\n\n## TL;DR\n\nround\n' "$1" "$2"
  printf '\n### Overall Grade\n\n'
  sed -n '/^| Criterion |/,/^$/p' "$ROOT/templates/review.md" | sed -e 's/<A>/A/g' -e 's/<[^|]*>/clean/g'
}
write_blocked_pair_round 9 'done' > "$MDIR/40-review-r9.md"
write_blocked_pair_round 10 blocked > "$MDIR/40-review-r10.md"
git add -A && git commit -qm "chore: newest review round declares blocked"
assert_preexisting_block REVIEW 40-review-r10.md run "$MISSION"
assert_preexisting_block REVIEW 40-review-r10.md retry "$MISSION"
assert_preexisting_block REVIEW 40-review-r10.md run "$MISSION" --phase REVIEW

# An older blocked round yields to the latest passing round, so PR becomes current.
write_blocked_pair_round 9 blocked > "$MDIR/40-review-r9.md"
write_blocked_pair_round 10 'done' > "$MDIR/40-review-r10.md"
printf '# Docs\n\ndrift checklist\n\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| runner | README | ✅ | commit abc1234 |\n' > "$MDIR/45-docs.md"
printf -- '---\nfase: PR\nstatus: blocked\n---\n' > "$MDIR/50-pr.md"
git add -A && git commit -qm "chore: latest review clears the block, PR declares blocked"
assert_preexisting_block PR 50-pr.md run "$MISSION"
assert_preexisting_block PR 50-pr.md retry "$MISSION"
assert_preexisting_block PR 50-pr.md run "$MISSION" --phase PR

rm -f "$MDIR/40-review-r9.md" "$MDIR/40-review-r10.md" "$MDIR/45-docs.md" "$MDIR/50-pr.md"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: ordinary QA failure before the session"
: > "$BLOCK_QA_IN_SESSION"
reset_handoff_probe
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
qa_blocked="$(blocked_shape "$rc")"
assert_eq "a QA session that declares blocked stops even under --max-phases 1" \
  "3|1|blocked|handoff-blocked|1" "$qa_blocked|$(wc -l < "$HANDOFF_CALLS")"
rm -f "$BLOCK_QA_IN_SESSION"

printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: restore ordinary QA failure"
reset_handoff_probe
"$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
assert_eq "an ordinary QA failure with the same ceiling ends 0" \
  "0|1|null|null|1" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")"
reset_handoff_probe
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "an ordinary QA failure without a ceiling still spends two sessions" \
  "3|2|blocked|no-progress|2" "$(blocked_shape "$rc")|$(wc -l < "$HANDOFF_CALLS")"

# --- ...and it escalates from the INLINE RETRY on the same terms -------------
# The branch above sits on the FIRST pass only. The inline retry (bin/sdd:3538) calls the same gate,
# which sets the same marker, but the code below it consults `moved2` and nothing else — so a retry
# session that declares `blocked` and COMMITS the declaration reads as "moved forward, carrying on"
# and buys exactly the lap this mission exists to delete. The runner's own words for the marker are
# "another session would re-read the same handoff and refuse the same way", and that is precisely
# what the extra session then does: it re-reads the same `blocked` handoff and refuses identically.
#
# Reachable without contrivance: session 1 dies or writes nothing (moved=false is what SUMMONS the
# retry), and the retry is the one that does the honest work of declaring the line stopped.
#
# DIFFERENTIAL against the first-pass regime above, and on the SAME enum: both must land on
# `handoff-blocked`, so what the pair isolates is WHEN — the declaration itself, or one lap later.
# Asserting the retry shape alone would be satisfied by a runner that escalates every retry, which
# is the over-broad fix and would take the `no-progress` half of the block above red with it.
: > "$LEDGER"
RETRY_MARKER="$OUTSIDE/.retry-declares-blocked"
rm -f "$RETRY_MARKER" "$RETRY_MARKER.2"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: QA handoff the retry session will replace"
# Separate process per invocation, so the invocation count lives in marker FILES — same idiom as the
# `moved` block above. Call 1 changes nothing (that is what makes the runner retry at all); call 2,
# the inline retry, declares blocked and commits it.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$RETRY_MARKER" ]; then
  : > "$RETRY_MARKER"
  exit 1
fi
if [ ! -e "$RETRY_MARKER.2" ]; then
  : > "$RETRY_MARKER.2"
  printf -- '---\nfase: QA\nstatus: blocked\n---\n' > "$MDIR/30-handoff-qa.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the retry session declares the line stopped"
  exit 0
fi
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
qa_retry_blocked="$(blocked_shape "$rc")"

assert_eq "a retry session that declares blocked escalates on that declaration, not a lap later" \
  "3|1|blocked|handoff-blocked · 3|2|blocked|handoff-blocked" \
  "$qa_blocked · $qa_retry_blocked"

# ...and the lap it survives into escalates the WRONG PHASE, with a reason that is not true of it.
# The marker is a global; `current_phase` is a SUBSHELL and cannot clear the parent's copy; and
# gate_EXEC — like every gate but gate_QA — never touches it. So when the retry above carries on,
# the next lap runs gate_EXEC with the marker still 1 and the reader at :3498 fires for EXEC: the
# runner prints "the phase's handoff declares 'status: blocked'" about 20-handoff-exec.md, which
# says `done`, swallows the retry EXEC was owed, and writes {phase: EXEC, kind: handoff-blocked}
# into the ledger the kaizen judge reads. It is the exact failure the CONTRACT above
# GATE_HANDOFF_BLOCKED (:508-511) warns a SECOND setter about — reached with only the first one,
# because the marker outlives the lap rather than a gate.
#
# Reached by the pipeline's own instructions, not by contrivance: `agents/sdd-qa.md` § 4 tells the
# QA session to answer a fixable bug with an `F<n>` row that is `pending`, and a pending row is
# precisely what sends the next lap to EXEC. QA doing its job is the trigger.
#
# DIFFERENTIAL, and the control is what keeps it from passing vacuously: both regimes append the
# same `F<n>` row, so both genuinely offer EXEC as the next phase — asserting "it escalates QA"
# alone would also pass on a fixture that never left QA at all. Only the word in the QA handoff
# differs, and it must not be able to relabel an escalation that belongs to another phase.
CKPT_BEFORE_WRONG_PHASE="$OUTSIDE/checkpoint-before-wrong-phase.md"
cp "$MDIR/checkpoint.md" "$CKPT_BEFORE_WRONG_PHASE"
QA_DECL="$FIX/.qa-status-the-retry-declares"
# One stub for both regimes, reading the word from a file: two hand-written stubs would be two
# places for the regimes to drift apart, and what the pair measures is that ONLY that word differs.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$RETRY_MARKER" ]; then : > "$RETRY_MARKER"; exit 1; fi
if [ ! -e "$RETRY_MARKER.2" ]; then
  : > "$RETRY_MARKER.2"
  printf -- '---\nfase: QA\nstatus: %s\n---\n' "\$(cat "$QA_DECL")" > "$MDIR/30-handoff-qa.md"
  printf -- '| F1 | the fix QA asked for | \`true\` → 0 | pending | — |\n' >> "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the retry session reports, and opens a fix increment"
  exit 0
fi
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"

# blocked_where -> "<phase>|<kind>" of the escalation row.
blocked_where() {
  printf '%s|%s' \
    "$(jq -r -s '[.[] | select(.event == "blocked")][0].phase' "$LEDGER")" \
    "$(jq -r -s '[.[] | select(.event == "blocked")][0].kind'  "$LEDGER")"
}

: > "$LEDGER"; rm -f "$RETRY_MARKER" "$RETRY_MARKER.2"
printf 'blocked\n' > "$QA_DECL"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: baseline before the retry declares blocked"
out_blocked="$("$SDD" run "$MISSION" 2>&1)"
where_blocked="$(blocked_where)"

: > "$LEDGER"; rm -f "$RETRY_MARKER" "$RETRY_MARKER.2"
cp "$CKPT_BEFORE_WRONG_PHASE" "$MDIR/checkpoint.md"
printf 'done\n' > "$QA_DECL"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: control, the retry reports done"
out_ordinary="$("$SDD" run "$MISSION" 2>&1)"
where_ordinary="$(blocked_where)"

assert_eq "the escalation names the phase whose handoff declared it, never the one that came next" \
  "QA|handoff-blocked · EXEC|no-progress" \
  "$where_blocked · $where_ordinary"

# ...and it names that phase TO THE HUMAN, not only in the ledger. The two are written from the
# same `$phase`, but only the ledger half was measured: an adversarial pass in the REVIEW round of
# 20260826-o-laco-da-qa hardcoded the wrong phase into the `bad`/pipeline.log prose while leaving
# the ledger row correct, and the whole suite stayed green at 585 ok. That is precisely the damage
# the F2 narrative describes — the runner telling a human to go fix `status: blocked` in a
# 20-handoff-exec.md that says `done` — so the half a human actually READS was the unmeasured one.
# A Jidoka exists to be acted on by a person; its terminal output is not decoration.
#
# DIFFERENTIAL on the same pair of runs, and it costs no extra session: one word in the QA handoff
# has to move the name in the human line from QA to EXEC and back. Both halves assert the ABSENCE
# of the other phase's line too — "names QA" alone is satisfied by output that names both.
assert_eq "and it names that phase to the HUMAN too, not only in the ledger row" \
  "QA=1 EXEC=0 · QA=0 EXEC=1" \
  "QA=$(grep -c 'BLOCKED in QA' <<< "$out_blocked") EXEC=$(grep -c 'BLOCKED in EXEC' <<< "$out_blocked") · QA=$(grep -c 'BLOCKED in QA' <<< "$out_ordinary") EXEC=$(grep -c 'BLOCKED in EXEC' <<< "$out_ordinary")"

cp "$CKPT_BEFORE_WRONG_PHASE" "$MDIR/checkpoint.md"
rm -f "$QA_DECL"
# The fixture is left as the blocks below expect to find it: the dead stub, and a committed handoff
# that is not `blocked`. A `blocked` handoff left behind would escalate every later `sdd run` here
# on the FIRST session and quietly rewrite what those blocks measure.
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: restore the handoff the retry regime replaced"

# --- the app is down: the runner asks, and stops ---------------------------
echo "== a dead app escalates on the first session, where a red e2e alone still spends two =="
# A red e2e says nothing about WHOSE fault it is: a dead app, a stopped database, a missing
# browser binary and a genuinely broken assertion all leave the same non-zero rc, and the runner
# read every one of them as "QA still has work to do" — one gate failure, one more opus session,
# for ever. Measured on the SQ-111 mission of 2026-08-27: US$ 14,16 for a QA reproved by the
# environment, plus US$ 7,61 for the lap that reopened a mission whose PR was already open.
#
# FLOOR FIRST, and deliberately NOT written with the runner's own app_probe: a floor that reuses
# the function under test measures the runner with the runner. The fixture checks the transport and
# fails by name if it cannot find a refused port, instead of certifying a pair that proved nothing.
. "$ROOT/tests/app-probe-fixture.sh"
# BELOW the ephemeral range, and that is what makes the floor hold for the whole block. The floor
# proves the port refuses ONCE; the assertions under it then run several `sdd` invocations over
# minutes against that one measurement. Drawn from 49152-59171 the port sat INSIDE the kernel's
# `ip_local_port_range` (32768-60999 by default), so it could be handed out mid-block and the
# assertions would flip for a reason that has nothing to do with the runner. 20000-29999, plus the
# 19 steps the search below may take past it, is under that floor. DECLARED LIMIT: a machine that
# lowered `ip_local_port_range` past 20000, or that starts a real listener there mid-block, is back
# in the old window — the search loop below only re-measures at the start, and re-measuring per
# assertion would buy a smaller window at the price of a floor nobody can read.
dead_port=$(( 20000 + $$ % 10000 ))
app_floor_ok=1
if ! app_fixture_begin "$OUTSIDE/app-probe-bin"; then
  fail "app transport" "a loopback socket or an offline fixture" "could not prepare either transport"
  app_floor_ok=0
elif ! command -v timeout >/dev/null 2>&1; then
  fail "dead-app floor" "timeout(1) on PATH" "timeout is missing — the app-down pair was NOT measured"
  app_floor_ok=0
else
  tries=0
  while ! port_is_free "$dead_port"; do
    dead_port=$(( dead_port + 1 )); tries=$(( tries + 1 ))
    if [ "$tries" -ge 20 ]; then
      fail "dead-app floor" "a refused port on 127.0.0.1" \
           "20 consecutive ports were all listening — the pair would certify nothing"
      app_floor_ok=0; break
    fi
  done
fi

if [ "$app_floor_ok" = "1" ]; then
  pass "dead-app floor: 127.0.0.1:$dead_port refuses connections"

  # With E2E_CMD set, gate_QA takes the interface branch, so the dated report has to be there and
  # closed — otherwise the gate refuses ABOVE the e2e and the probe is never reached, which is a
  # pair that measures the report anchor while claiming to measure the probe.
  # PROVENANCE: ~/.claude/skills/qa-execution/assets/report-template.md:6, same capture the
  # equivalent fixture in tests/check-gates.sh carries — the `**Status:**` does not open the line
  # and the enum legend rides in the comment.
  mkdir -p "$FIX/docs/qa/reports"
  cat > "$FIX/docs/qa/reports/2026-01-01-fixture.md" <<'RPT'
# QA Run Report — 2026-01-01 — fixture
- **Started:** 2026-01-01T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
RPT
  printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"

  # ⭐ THE PAIR, and its control is the SAME fixture with APP_URL emptied — one line of config is
  # the only difference between the two runs. That is what makes it isolate the PROBE and not the
  # redness: E2E_CMD is `false` on both sides, so both gates refuse for a red e2e, and a runner
  # that escalated on a red e2e alone would take the control half red. The dead stub moves
  # nothing, so the control reaches `no-progress` — the two-session loop of today, which is
  # exactly what this pair exists to delete.
  sed -i 's|^E2E_CMD=.*|E2E_CMD="false"|' .sdd/config.sh
  if grep -q '^APP_URL=' .sdd/config.sh; then
    sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  else
    printf 'APP_URL="http://127.0.0.1:%s/"\n' "$dead_port" >> .sdd/config.sh
  fi
  git add -A && git commit -qm "chore: a red e2e over an app nobody is serving"
  : > "$LEDGER"
  "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
  app_down="$(blocked_shape "$rc")"
  # `kind == "app-down"` and NOT merely `event == "blocked"`: with the second spelling this line
  # reads the `no-progress` row of today, whose gate_why already carries the address (the probe
  # writes GATE_WHY one increment earlier than the escalation reads it) — so it would pass before
  # the escalation existed AND after, which is an assertion that measures nothing.
  why_down="$(jq -r -s '[.[] | select(.kind == "app-down")][0].gate_why' "$LEDGER")"

  sed -i 's|^APP_URL=.*|APP_URL=""|' .sdd/config.sh
  git add -A && git commit -qm "chore: control — the same red e2e, with no address to ask about"
  : > "$LEDGER"
  "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
  app_control="$(blocked_shape "$rc")"

  assert_eq "a dead app escalates on the first session, where the same red e2e with no APP_URL still spends two" \
    "3|1|blocked|app-down · 3|2|blocked|no-progress" \
    "$app_down · $app_control"

  # The row an operator acts on has to say WHERE nothing is listening. `app-down` in the `kind`
  # field names the class; the address is what turns the escalation into an instruction, and it is
  # the half a `kind` set by hand would leave empty. Read off the SAME run — no extra session.
  assert_eq "and the escalation row names the address nothing is listening on" \
    "names-it" \
    "$(grep -qE "nothing is listening at 127\.0\.0\.1:$dead_port" <<< "$why_down" && echo names-it || echo "$why_down")"

  # --- ...and a `--max-phases` ceiling does not turn that into rc 0 ----------
  # The sibling of the ceiling assertion in the handoff-blocked family above, and it is owed by
  # the same argument: door 1 sits ABOVE the ceiling check, so an operator or a CI wrapper pacing
  # the pipeline one phase at a time must not get a SUCCESS exit code for a phase no session can
  # satisfy. DIFFERENTIAL against the control, which under the same flag must still end 0 with no
  # escalation row at all — a runner that escalated whenever --max-phases is set takes it red.
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  git add -A && git commit -qm "chore: the dead app, under a ceiling"
  : > "$LEDGER"
  "$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
  app_ceiling_down="$(blocked_shape "$rc")"

  sed -i 's|^APP_URL=.*|APP_URL=""|' .sdd/config.sh
  git add -A && git commit -qm "chore: control, under the same ceiling"
  : > "$LEDGER"
  "$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
  app_ceiling_control="$(blocked_shape "$rc")"

  assert_eq "a --max-phases ceiling does not turn a dead app into rc 0, where the same red e2e still ends 0" \
    "3|1|blocked|app-down · 0|1|null|null" \
    "$app_ceiling_down · $app_ceiling_control"

  # --- ...and an app that answers but is NOT this product escalates the same way -------------
  # LH-4, 2026-09-27: two products on the same port, and the QA session opened against the other
  # one. With APP_EXPECT declared and absent from the page, gate_QA arms the SAME marker as a dead
  # app — no new door, no new kind (decision 7 of 20260928-os-achados-da-janela). THE PAIR moves
  # one config line: the same page carrying APP_EXPECT is `up`, and a red e2e over an app that
  # answers is today's two-session loop.
  page_dir="$OUTSIDE/.page"; mkdir -p "$page_dir"
  printf '<!doctype html><title>Other Product</title><p>not the fixture</p>\n' > "$page_dir/index.html"
  start_page_server "$page_dir"
  if [ -z "$PAGE_PORT" ]; then
    fail "wrong-app floor" "an HTTP endpoint for the fixture" \
         "the fixture did not provide an HTTP endpoint — the wrong-app pair was NOT measured"
  else
    page_port="$PAGE_PORT"
    sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$page_port/\"|" .sdd/config.sh
    printf 'APP_EXPECT="Fixture Product"\n' >> .sdd/config.sh
    git add -A && git commit -qm "chore: a red e2e over another product's page"
    : > "$LEDGER"
    "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
    app_wrong="$(blocked_shape "$rc")"
    why_wrong="$(jq -r -s '[.[] | select(.kind == "app-down")][0].gate_why' "$LEDGER")"

    sed -i 's|^APP_EXPECT=.*|APP_EXPECT="Other Product"|' .sdd/config.sh
    git add -A && git commit -qm "chore: control — the same page, carrying APP_EXPECT"
    : > "$LEDGER"
    "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
    app_right="$(blocked_shape "$rc")"
    stop_page_server

    assert_eq "an app that answers without APP_EXPECT escalates on the first session, where the page that carries it still spends two" \
      "3|1|blocked|app-down · 3|2|blocked|no-progress" \
      "$app_wrong · $app_right"
    assert_eq "and the escalation row says the app is not this product" "names-it" \
      "$(grep -qF "127.0.0.1:$page_port is not this product" <<< "$why_wrong" && echo names-it || echo "$why_wrong")"
    sed -i '/^APP_EXPECT=/d' .sdd/config.sh
    sed -i 's|^APP_URL=.*|APP_URL=""|' .sdd/config.sh
    git add -A && git commit -qm "chore: the wrong-app pair gives the fixture back"
  fi

  # NOT asserted here: "a projection over a dead app writes no ledger row". It was written, and
  # then removed because no single sabotage could make it red — the house rule for a rule the
  # sabotage cannot break, and the probes came BEFORE the removal rather than instead of it.
  # Three worlds were built and measured:
  #   · the escalation hoisted ABOVE cmd_run's projection early-exit  -> still green, because
  #   · autonomy_append carries its own DRY_RUN guard, and removing THAT is already owned by
  #     "the projection writes no ledger at all" at the top of this file (12 assertions go red);
  #   · pipeline_log_line's guard is owned by tests/check-dry-run.sh (3 assertions go red).
  # The escalation reaches the ledger only through autonomy_append, so a second assertion here
  # would have measured that function's guard for the third time and this path not at all.
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  git add -A && git commit -qm "chore: the dead app stays put for the retry regime"

  # --- ...and the INLINE RETRY escalates on the same terms ------------------
  # Everything above sits on the FIRST pass. The retry door is reached whenever the gate's FIRST
  # evaluation refuses ABOVE the e2e — the probe is never run, so the marker is not armed — and
  # the retry session then does the honest work that lets the gate get as far as the e2e and find
  # the app dead. Reachable without contrivance: session 1 dying or writing nothing is what
  # SUMMONS the retry, and the retry is the session that writes the report the gate was missing.
  #
  # Without door 2 the marker survives the LAP rather than the gate: the run carries on (the retry
  # DID move the disk), the next lap derives EXEC from the `F<n> pending` row the retry opened,
  # gate_EXEC never touches the marker, and door 1 fires for EXEC — an APP_URL diagnosis printed
  # over a phase that never ran an e2e, and {phase: EXEC, kind: app-down} written into the ledger
  # the kaizen judge reads. That is the F2 failure measured on the handoff-blocked sibling.
  #
  # DIFFERENTIAL, and the control is what stops it passing vacuously: BOTH regimes append the same
  # `F<n> pending` row, so both genuinely offer EXEC as the next phase — "it escalates QA" alone
  # would also pass on a fixture that never left QA. Only the APP_URL line of the config differs.
  APP_CKPT_BEFORE_RETRY="$OUTSIDE/checkpoint-before-app-retry.md"
  cp "$MDIR/checkpoint.md" "$APP_CKPT_BEFORE_RETRY"
  APP_RETRY_MARKER="$OUTSIDE/.app-down-retry"
  # ONE stub for both regimes: two hand-written stubs would be two places for the regimes to drift
  # apart, and what the pair measures is that only the config line differs.
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$APP_RETRY_MARKER" ]; then : > "$APP_RETRY_MARKER"; exit 1; fi
if [ ! -e "$APP_RETRY_MARKER.2" ]; then
  : > "$APP_RETRY_MARKER.2"
  mkdir -p "$FIX/docs/qa/reports"
  cat > "$FIX/docs/qa/reports/2026-01-01-fixture.md" <<'RPT'
# QA Run Report — 2026-01-01 — fixture
- **Started:** 2026-01-01T10:00:00Z · **Status:** closed <!-- in-progress | closed -->
| # | Charter | Status |
|---|---|---|
| 1 | CH-one | Pass |
RPT
  printf -- '| F1 | the fix QA asked for | \`true\` → 0 | pending | — |\n' >> "$MDIR/checkpoint.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the retry session files its report, and opens a fix increment"
  exit 0
fi
exit 1
STUB
  chmod +x "$OUTSIDE/stub/claude"

  # The report is REMOVED so the first evaluation refuses above the e2e: that is what leaves the
  # marker unarmed on the first pass and sends the run to the retry door at all.
  : > "$LEDGER"; rm -f "$APP_RETRY_MARKER" "$APP_RETRY_MARKER.2"; rm -rf "$FIX/docs/qa"
  sed -i "s|^APP_URL=.*|APP_URL=\"http://127.0.0.1:$dead_port/\"|" .sdd/config.sh
  git add -A && git commit -qm "chore: the report the retry session will file"
  "$SDD" run "$MISSION" >/dev/null 2>&1
  app_retry_where="$(blocked_where)"

  : > "$LEDGER"; rm -f "$APP_RETRY_MARKER" "$APP_RETRY_MARKER.2"; rm -rf "$FIX/docs/qa"
  cp "$APP_CKPT_BEFORE_RETRY" "$MDIR/checkpoint.md"
  sed -i 's|^APP_URL=.*|APP_URL=""|' .sdd/config.sh
  git add -A && git commit -qm "chore: control — the same retry, with no address to ask about"
  "$SDD" run "$MISSION" >/dev/null 2>&1
  app_retry_control="$(blocked_where)"

  assert_eq "a retry that reaches a dead app escalates QA, never the phase the next lap would derive" \
    "QA|app-down · EXEC|no-progress" \
    "$app_retry_where · $app_retry_control"

  cp "$APP_CKPT_BEFORE_RETRY" "$MDIR/checkpoint.md"
  # Back to the dead stub the blocks below expect.
  cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
  chmod +x "$OUTSIDE/stub/claude"
fi
app_fixture_end

# The fixture goes back to what the blocks below expect: no interface, and a QA handoff that is
# `done` without the `gate:` evidence — the ordinary refusal the reader blocks are built on. An
# E2E_CMD or an APP_URL left behind here would send every later gate_QA down the interface branch.
sed -i 's|^E2E_CMD=.*|E2E_CMD=""|; s|^APP_URL=.*||' .sdd/config.sh
rm -rf "$FIX/docs/qa"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: restore the fixture the app-down pair borrowed"

# --- a QA row carries the sub-step the session left behind -----------------
# QA is a loop by design — qa_substep routes plan → exec → close — and gate_QA refuses on its first
# line (`missing 30-handoff-qa.md`) every session before `close`. So the gate_why of a `QA:exec`
# that CLOSED the report is the same sentence as one that did not, and the judge read the closer as
# churn: 7 of the 9 `churned` sessions of the 2nd window's slice (20260930-a-sub-etapa-que-andou).
# `step_after` is the fact gate_why cannot say. The world: an interface (E2E_CMD set, no APP_URL),
# a charter, a report still in progress — so the derived step is `QA:exec` — and a stub that
# closes the report and commits, so the step derived after the session is `QA:close`.
echo "== a QA row carries the sub-step the session left behind =="
QA_STEP_CKPT_BEFORE="$OUTSIDE/checkpoint-before-qa-step.md"
cp "$MDIR/checkpoint.md" "$QA_STEP_CKPT_BEFORE"
QA_STEP_EXEC_HANDOFF="$OUTSIDE/exec-handoff-before-qa-step.md"
rm -f "$QA_STEP_EXEC_HANDOFF"
[ -e "$MDIR/20-handoff-exec.md" ] && cp "$MDIR/20-handoff-exec.md" "$QA_STEP_EXEC_HANDOFF"
sed -i 's|^E2E_CMD=.*|E2E_CMD="true"|' .sdd/config.sh
mkdir -p "$FIX/docs/qa/charters" "$FIX/docs/qa/reports"
printf '# CH-one\n' > "$FIX/docs/qa/charters/CH-one.md"
# PROVENANCE: ~/.claude/skills/qa-execution/assets/report-template.md:6, the same capture the
# dead-app pair above carries — here with the status still `in-progress`.
cat > "$FIX/docs/qa/reports/2026-01-01-fixture.md" <<'RPT'
# QA Run Report — 2026-01-01 — fixture
- **Started:** 2026-01-01T10:00:00Z · **Status:** in-progress <!-- in-progress | closed -->
RPT
rm -f "$MDIR/30-handoff-qa.md"
printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "$MDIR/20-handoff-exec.md"
git add -A && git commit -qm "chore: an interface, a charter and a report still open"
cat > "$MDIR/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $(git rev-parse --short HEAD) |
EOF
git add -A && git commit -qm "chore: every increment done, QA is next"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
sed -i 's/\*\*Status:\*\* in-progress/**Status:** closed/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: the report closed" >/dev/null 2>&1
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
: > "$LEDGER"
"$SDD" run "$MISSION" --phase QA --max-phases 1 >/dev/null 2>&1
# The floor: the row exists, is QA, and the step the runner derived BEFORE was `exec` — without it
# the assertion below would pass over a fixture that never reached the sub-step it names.
assert_eq "the QA row of that world opened on the exec sub-step" "QA QA:exec true" \
  "$(jq -r -s '[.[] | select(.event == "session")][0] | "\(.phase) \(.step) \(.moved)"' "$LEDGER")"
assert_eq "a QA row carries the step the session left behind" "QA:close" \
  "$(jq -r -s '[.[] | select(.event == "session")][0].step_after' "$LEDGER")"

# One probe per door: the field is written at three sites (cmd_run's first pass, its inline retry,
# cmd_retry), each with its own phase guard, and a door without a probe is one whose removal no
# assertion notices. DOOR 2: the first session changes nothing — the only way to reach the inline
# retry — and the retry's session closes the report.
QA_STEP_MARKER="$OUTSIDE/.qa-step-first"
reopen_qa_report() {
  sed -i 's/\*\*Status:\*\* closed/**Status:** in-progress/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
  git add -A && git commit -qm "chore: the report reopened"
}
reopen_qa_report
rm -f "$QA_STEP_MARKER"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
if [ ! -e "$QA_STEP_MARKER" ]; then
  : > "$QA_STEP_MARKER"
else
  sed -i 's/\*\*Status:\*\* in-progress/**Status:** closed/' "$FIX/docs/qa/reports/2026-01-01-fixture.md"
  git -C "$FIX" add -A
  git -C "$FIX" commit -qm "chore: the report closed" >/dev/null 2>&1
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
: > "$LEDGER"
# No `--max-phases` here: the ceiling sits ABOVE the inline retry, so under it the retry is never
# bought. The run goes on past row [1] and ends however the later laps end; only [0] and [1] count.
"$SDD" run "$MISSION" --phase QA >/dev/null 2>&1
assert_eq "the first pass that moved nothing stays on the exec sub-step" "false false QA:exec" \
  "$(jq -r -s '[.[] | select(.event == "session")][0] | "\(.auto_retry) \(.moved) \(.step_after)"' "$LEDGER")"
assert_eq "the inline retry carries the sub-step its own session left behind" "true QA:exec QA:close" \
  "$(jq -r -s '[.[] | select(.event == "session")][1] | "\(.auto_retry) \(.step) \(.step_after)"' "$LEDGER")"
# The QA pair at door 2 (I3): the retry starts where the first pass left the checkpoint and
# photographs its own end. Nothing was pending in this world, so `0 0` — the value a missing door
# would write as `null null`.
assert_eq "the inline retry of a QA session photographs its checkpoint too" "true 0 0" \
  "$(jq -r -s '[.[] | select(.event == "session")][1] | "\(.auto_retry) \(.pending_before) \(.pending_after)"' "$LEDGER")"

# DOOR 3: `sdd retry` derives QA over the same world and opens a fresh session that closes it.
reopen_qa_report
rm -f "$QA_STEP_MARKER"; : > "$QA_STEP_MARKER"
: > "$LEDGER"
"$SDD" retry "$MISSION" >/dev/null 2>&1
assert_eq "a QA row written by sdd retry carries step_after too" "retry QA:exec QA:close" \
  "$(jq -r -s '[.[] | select(.event == "session")][0] | "\(.invocation) \(.step) \(.step_after)"' "$LEDGER")"
assert_eq "a QA row written by sdd retry photographs its checkpoint too" "retry 0 0" \
  "$(jq -r -s '[.[] | select(.event == "session")][0] | "\(.invocation) \(.pending_before) \(.pending_after)"' "$LEDGER")"

# --- a QA close that wrote fix increments carries the pending it left behind (I3) ---
# The QA⇄EXEC loop is the other half of QA's design: a close that reproves a sanable bug writes an
# `F<n>` row, `pending`, and the runner hands the line back to EXEC. The gate_why of that session
# says the bugs "become fix increments", not that THIS session wrote them, so the fact has to come
# from the writer: the pending count before the session and after it, the same photograph EXEC
# takes. DOOR 1 here; doors 2 and 3 are the two `photographs its checkpoint too` lines above.
echo "== a QA close that wrote fix increments carries the pending it left behind =="
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf '| F1 | fix the bug | true → 0 | pending | — |\n' >> "$MDIR/checkpoint.md"
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: the QA wrote a fix increment" >/dev/null 2>&1
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
: > "$LEDGER"
"$SDD" run "$MISSION" --phase QA --max-phases 1 >/dev/null 2>&1
# The floor: the stub really did append the row the tally reads, so a `0 1` below is the writer's.
assert_eq "the QA session of that world wrote a pending fix increment" "1" \
  "$(grep -c '^| F1 .*| pending |' "$MDIR/checkpoint.md")"
assert_eq "a QA row carries the pending count before and after its session" "QA true 0 1 true" \
  "$(jq -r -s '[.[] | select(.event == "session")][0] | "\(.phase) \(.moved) \(.pending_before) \(.pending_after) \(.increments_total == null)"' "$LEDGER")"

cp "$QA_STEP_CKPT_BEFORE" "$MDIR/checkpoint.md"
if [ -e "$QA_STEP_EXEC_HANDOFF" ]; then cp "$QA_STEP_EXEC_HANDOFF" "$MDIR/20-handoff-exec.md"; else rm -f "$MDIR/20-handoff-exec.md"; fi
sed -i 's|^E2E_CMD=.*|E2E_CMD=""|' .sdd/config.sh
rm -rf "$FIX/docs/qa"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
git add -A && git commit -qm "chore: restore the fixture the QA sub-step block borrowed"

# --- the session died, and the runner says so ------------------------------
# THE PAIR of this family, and the same shape as the dead-app pair above: one stub, two regimes,
# and the only thing that differs between the two runs is which distilled `result` the stub
# replays. Everything else — the checkpoint, the gate, the number of sessions the runner would
# buy — is held still, which is what makes the pair isolate the CAUSE OF DEATH and not the
# redness around it.
#
# The defect it exists to delete, measured on 2026-09-16 in sales_quote: the session was killed
# by an expired OAuth token, `run_phase` said only `warn claude exited 1` among dozens of lines,
# the gate then refused for a reason of its own, the runner bought a blind retry that died in one
# turn for US$ 0, and the ledger recorded `kind: no-progress` — which docs/pipeline.md classes as
# pure friction and D12/D16 read as the pipeline spinning. An expired token entered the judge's
# instrument as the kit's own waste.
echo "== the session died and the runner names the cause =="
DIED_CKPT_BEFORE="$OUTSIDE/checkpoint-before-died.md"
cp "$MDIR/checkpoint.md" "$DIED_CKPT_BEFORE"
# A pending increment, so EXEC is the phase the run derives and a session is actually bought.
cat > "$MDIR/checkpoint.md" <<'EOF'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
EOF
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: a pending increment for the death pair"

DIED_COUNT="$OUTSIDE/.died-sessions"
# An explicit branch, for the reason `nrows` above carries: `grep -c .` on an existing but EMPTY
# file prints "0" and still exits 1, so a `|| echo 0` fallback fires as well and the helper
# answers "0\n0".
sessions_bought() { [ -s "$DIED_COUNT" ] || { echo 0; return; }; grep -c . "$DIED_COUNT"; }
# ONE stub for both regimes — $SDD_DEATH_STREAM picks which distilled summary it replays, so the
# two halves cannot drift apart in a hand-written second copy. It COUNTS its invocations: "the
# runner did not buy a second session" is the money half of this family's claim, and a rc alone
# would not say it.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf 'x\n' >> "$DIED_COUNT"
cat "\$SDD_DEATH_STREAM"
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"

: > "$LEDGER"; : > "$DIED_COUNT"
died_out="$( SDD_DEATH_STREAM="$STREAM_DIED" "$SDD" run "$MISSION" 2>&1 )"; died_rc=$?
died_err="$(jq -r -s '[.[] | select(.event == "session")][0].session_error' "$LEDGER")"
died_shape="$(blocked_shape "$died_rc")"
died_bought="$(sessions_bought)"
died_why="$(jq -r -s '[.[] | select(.event == "blocked")][0].gate_why' "$LEDGER")"

: > "$LEDGER"; : > "$DIED_COUNT"
budget_out="$( SDD_DEATH_STREAM="$STREAM_BUDGET" "$SDD" run "$MISSION" 2>&1 )"; budget_rc=$?
budget_err="$(jq -r -s '[.[] | select(.event == "session")][0].session_error' "$LEDGER")"
budget_shape="$(blocked_shape "$budget_rc")"
budget_bought="$(sessions_bought)"

says_died() { grep -qE 'session died: Failed to authenticate' <<< "$1" && echo says || echo silent; }

# I1. The cause reaches the TERMINAL, which is where the operator was looking when they spent an
# afternoon fixing the five bugs the gate had named instead. DIFFERENTIAL: the budget ceiling
# replays a summary that differs in two fields and must stay silent — a runner that printed the
# line for any `is_error` would take this half red.
assert_eq "the runner names the cause of a death it can name, and says nothing on the budget ceiling" \
  "says · silent" \
  "$(says_died "$died_out") · $(says_died "$budget_out")"

# I2. And it reaches the LEDGER, which is where the judge was looking. Same differential: the
# budget ceiling is the kit's designed loop, so its row carries `null` — and `null` is also what
# every session that did NOT die carries, which is what keeps the field from becoming a second
# spelling of `rc != 0`.
assert_eq "the session row carries the cause of death, and null where there is none to carry" \
  "Failed to authenticate: OAuth session expired and could not be refreshed · null" \
  "$died_err · $budget_err"

# I3, DOOR 1. The money half of the family, and the reason the escalation sits ABOVE the retry
# rather than beside it: the 2026-09-16 episode bought a second session that died in one turn for
# US$ 0 and taught the runner nothing — and it is that second session, not the first, that turns
# a dead token into `two sessions without moving the disk`. So the assertion counts the sessions
# the stub was actually asked for, and not only the rc.
#
# DIFFERENTIAL against the budget ceiling, which must keep TODAY's behaviour byte for byte: two
# sessions, `no-progress`, and no `session-died` anywhere. A runner that escalated on `is_error`
# alone takes this half red — and that half is the one that matters, because `error_max_budget_usd`
# is what REVIEW_MAX_ITER looks like from down here.
assert_eq "a named death stops the line on the FIRST session, where the budget ceiling still spends two" \
  "3|1|blocked|session-died|1 · 3|2|blocked|no-progress|2" \
  "$died_shape|$died_bought · $budget_shape|$budget_bought"

# The row an operator acts on has to say WHAT killed the session, not merely that something did.
# `kind` names the class; the sentence is what turns the escalation into an instruction (here:
# renew the credential and run again), and it is the half a `kind` set by hand would leave empty.
assert_eq "and the escalation row carries the cause, not just the class" \
  "names-it" \
  "$(grep -qE '^Failed to authenticate: OAuth session expired' <<< "$died_why" && echo names-it || echo "$died_why")"

# --- ...and a `--max-phases` ceiling does not turn that into rc 0 -----------
# Owed by the same argument as the dead-app sibling: door 1 sits ABOVE the ceiling check, so an
# operator or a CI wrapper pacing the pipeline one phase at a time must not be handed a SUCCESS
# exit code for a phase whose session the environment killed. DIFFERENTIAL against the budget
# ceiling, which under the same flag must still end 0 with no escalation row at all — a runner
# that escalated whenever --max-phases is set takes that half red.
: > "$LEDGER"; : > "$DIED_COUNT"
SDD_DEATH_STREAM="$STREAM_DIED" "$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
died_ceiling="$(blocked_shape "$rc")"
: > "$LEDGER"; : > "$DIED_COUNT"
SDD_DEATH_STREAM="$STREAM_BUDGET" "$SDD" run "$MISSION" --max-phases 1 >/dev/null 2>&1; rc=$?
budget_ceiling="$(blocked_shape "$rc")"
assert_eq "a --max-phases ceiling does not turn a dead session into rc 0, where the budget ceiling still ends 0" \
  "3|1|blocked|session-died · 0|1|null|null" \
  "$died_ceiling · $budget_ceiling"

# --- ...and the INLINE RETRY escalates on the same terms --------------------
# Everything above sits on the FIRST pass. The retry door is reached when session 1 comes back
# ALIVE and idle — the gate refuses, nothing moved — and it is session 2 that the environment
# kills. That is not a contrivance: a token expires at a moment, and the moment can fall between
# two sessions of one phase as easily as before the first.
#
# Without door 2 the run falls straight through to the `moved2 == false` branch and writes
# `no-progress` — the very row this family exists to stop being written about an environment
# failure, only now bought at TWO sessions instead of one. The control proves the branch is
# genuinely reachable in this fixture: with the budget ceiling replayed on the retry instead,
# the same two sessions must still end exactly there. Only the replayed summary differs.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf 'x\n' >> "$DIED_COUNT"
if [ "\$(grep -c . "$DIED_COUNT")" = "1" ]; then cat "$STREAM_SAMPLE"; exit 0; fi
cat "\$SDD_DEATH_STREAM"
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"

: > "$LEDGER"; : > "$DIED_COUNT"
SDD_DEATH_STREAM="$STREAM_DIED" "$SDD" run "$MISSION" >/dev/null 2>&1
died_retry_where="$(blocked_where)"
died_retry_bought="$(sessions_bought)"

: > "$LEDGER"; : > "$DIED_COUNT"
SDD_DEATH_STREAM="$STREAM_BUDGET" "$SDD" run "$MISSION" >/dev/null 2>&1
budget_retry_where="$(blocked_where)"
budget_retry_bought="$(sessions_bought)"

assert_eq "a retry the environment kills escalates as a death, where the budget ceiling is still no-progress" \
  "EXEC|session-died|2 · EXEC|no-progress|2" \
  "$died_retry_where|$died_retry_bought · $budget_retry_where|$budget_retry_bought"

# --- ...and a retry that dies with a PASSING gate does not slip through -----
# r1 of PR #46 (CodeRabbit), and the finding is real even though the reason given for it was not:
# door 2 sat BELOW the `gate_rc2 == 0` branch, so a retry the environment killed whose gate
# happened to pass `continue`d into the next lap and the death was never escalated. Door 1 has
# always sat above its own gate-pass branch, and the escalation's header claims that placement as
# a property of the FAMILY — so the comment was true of one door and asserted of two, which is the
# shape this repo refuses everywhere else.
#
# It is the same bug, one escalation later, that the review of 20260903-a-fronteira-do-chapeu
# found in the hat door ("found it sitting after the `continue`") — and the hat door's comment two
# lines up is what this one now matches.
#
# The world is not contrived: a token expires at a moment, and the moment can fall on the last
# turn of a session that had already written everything its gate asks for. The stub does exactly
# that — closes the increment with a real commit AND replays the death.
#
# DIFFERENTIAL, and the control is what stops it passing vacuously: the SAME stub replaying the
# budget ceiling must still sail through the gate-pass branch and carry on, which is what proves
# the fixture really does present a passing gate rather than a failing one.
DIED_PASS_CKPT="$OUTSIDE/checkpoint-before-died-pass.md"
cp "$MDIR/checkpoint.md" "$DIED_PASS_CKPT"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf 'x\n' >> "$DIED_COUNT"
if [ "\$(grep -c . "$DIED_COUNT")" = "1" ]; then cat "$STREAM_SAMPLE"; exit 0; fi
h=\$(git -C "$FIX" rev-parse --short HEAD)
sed -i "/^| I1 /s/| pending | — |/| done | \$h |/" "$MDIR/checkpoint.md"
git -C "$FIX" add -A
git -C "$FIX" commit -qm "chore: the retry closed the increment on its way out"
cat "\$SDD_DEATH_STREAM"
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"

: > "$LEDGER"; : > "$DIED_COUNT"; cp "$DIED_PASS_CKPT" "$MDIR/checkpoint.md"
git add -A && git commit -qm "chore: a pending increment the dying retry will close" >/dev/null 2>&1
SDD_DEATH_STREAM="$STREAM_DIED" "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
died_pass="$rc|$(blocked_where)|$(sessions_bought)"

: > "$LEDGER"; : > "$DIED_COUNT"; cp "$DIED_PASS_CKPT" "$MDIR/checkpoint.md"
git add -A && git commit -qm "chore: control — the same passing retry, under the budget ceiling" >/dev/null 2>&1
SDD_DEATH_STREAM="$STREAM_BUDGET" "$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
budget_pass="$rc|$(blocked_where)|$(sessions_bought)"

# The control's `4` is the load-bearing number, not decoration: it is what proves the retry's
# gate really PASSED. A fixture whose gate failed would stop at EXEC on both sides and this pair
# would certify nothing. Measured before the fix, the death side read `3|QA|no-progress|4` — the
# run swallowed the death, walked into QA, and bought TWO MORE opus sessions against the same
# dead environment before blocking there under the wrong kind and the wrong phase.
assert_eq "a dying retry whose gate PASSES stops the line at its own phase, where the budget ceiling walks on into QA" \
  "3|EXEC|session-died|2 · 3|QA|no-progress|4" \
  "$died_pass · $budget_pass"

cp "$DIED_PASS_CKPT" "$MDIR/checkpoint.md"
git add -A && git commit -qm "chore: restore the checkpoint the passing-retry pair borrowed" >/dev/null 2>&1

cp "$DIED_CKPT_BEFORE" "$MDIR/checkpoint.md"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
exit 1
STUB
chmod +x "$OUTSIDE/stub/claude"
printf -- '---\nfase: QA\nstatus: done\n---\n' > "$MDIR/30-handoff-qa.md"
git add -A && git commit -qm "chore: restore the fixture the death pair borrowed"

# --- the reader ------------------------------------------------------------
# Fixture ledger written by hand: this is OUR format, so there is no third-party source to copy
# from (the provenance rule covers skill output). Every row here exists to prove one refusal.
echo "== reader =="
mkdir -p "$OUTSIDE/read"
localize > "$OUTSIDE/read/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:02:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":3,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:03:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":4,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"gate":"fail","gate_why":"old schema, no moved"}
{"v":1,"ts":"2026-08-15T10:04:00-03:00","event":"blocked","kind":"no-progress","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
EOF
out="$( SDD_STATE_DIR="$OUTSIDE/read" "$SDD" autonomy 2>&1 )"; rc=$?

assert_eq "the reader exits 0 with data" "0" "$rc"
# 2 comparable sessions (rows 1 and 2): row 1 wrote and failed its gate (churned), row 2 wrote
# nothing (idle) — neither made the phase advance, so waste is 100%. This read 50% while waste was
# the approximation `moved == false`; the yardstick moved on 2026-08-28 (KAIZEN_LOG.md).
assert_eq "waste is computed over comparable sessions only" "1" \
  "$(grep -c '100% waste' <<< "$out")"
assert_eq "it says how many rows it excluded, and why" "1" \
  "$(grep -c '2 non-comparable' <<< "$out")"
assert_eq "escalations are counted apart from sessions" "1" \
  "$(grep -c 'no-progress: 1' <<< "$out")"
# Anti-vacuity floor, same family as the surface floor in check-lang: a broken jq filter would
# report "0 sessions, all good" forever.
assert_eq "the header states how many rows it read" "1" "$(grep -c '5 row(s)' <<< "$out")"
# The four buckets (2 comparable, 2 non-comparable, 1 escalation, 0 unrecognized) must sum to the
# 5 rows the header says it read.
assert_bucket_sum "the four buckets sum to the header total (mixed ledger)" "$out"

# --- what the session DID, not only whether it wrote ------------------------------------------
# `stalled` was `moved == false`: "the session wrote nothing", which is not "the phase did not
# advance". On the real ledger 68 of 145 sessions wrote something, failed their gate and bought the
# runner another session, and the window said `0 stalled` about all of them. Three outcomes now,
# ONE definition (`ledger_outcome_defs` in bin/sdd) spliced into BOTH readers. The counts below are
# all different on purpose, so two swapped fields cannot pass by coincidence.
echo "== reader: advanced · churned · idle =="
mkdir -p "$OUTSIDE/tristate"
localize > "$OUTSIDE/tristate/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:02:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":2,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:03:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":3,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:04:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:05:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s6","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:06:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"ddddddd","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m2","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"s7","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:07:00-03:00","event":"blocked","kind":"no-progress","run_id":"r3","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"QA","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:08:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":2,"auto_retry":false,"session":"s8","rc":0,"dur_s":10,"cost_usd":1.0,"gate":"fail","gate_why":"old schema, no moved"}
EOF
out_tri="$( SDD_STATE_DIR="$OUTSIDE/tristate" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger of three outcomes is data (rc 0)" "0" "$rc"
# 6 comparable sessions: the gate passed on 3 (advanced), 2 wrote and still failed (churned), 1
# wrote nothing and failed (idle). The dirty row (s7), the escalation, and the old-schema session
# with no `moved` field (s8) are the other three rows — 9 total, 6 + 2 non-comparable + 1
# escalation + 0 unrecognized. s8 is the row review found: an on-axis SESSION missing `moved` used
# to be admitted by kaizen_series (on_axis alone) while cmd_autonomy already refused it
# (`comparable` demands has("moved")) — 2 non-comparable here proves both readers refuse it now.
assert_eq "the version line says what the sessions did, in the order advanced · churned · idle" "1" \
  "$(grep -cE '^  ddddddd  6 session\(s\) · 3 advanced · 2 churned · 1 idle · ' <<< "$out_tri")"
assert_eq "and the word stalled is gone — idle is the same number under the name that says what it is" "0" \
  "$(grep -c 'stalled' <<< "$out_tri")"
assert_bucket_sum "the four buckets still sum to the header total (three outcomes)" "$out_tri"

# waste changed yardstick on 2026-08-28: churned + idle over the comparable sessions, floored. The
# old yardstick (idle alone, then called stalled) is 1/6 = 16% on this fixture; the new one is
# 3/6 = 50%. The line has to carry the second AND NOT the first — a differential on one fixture,
# so no regime satisfies it by accident. The two sides of the change are in KAIZEN_LOG.md.
assert_eq "waste counts churned and idle, not idle alone" "1 0" \
  "$(grep -c ' 50% waste ' <<< "$out_tri") $(grep -c ' 16% waste ' <<< "$out_tri")"

# PARITY, measured and never asserted in prose. The judge series reads the SAME file through its
# own jq program, and both programs splice ONE printed definition. A program that stopped splicing
# it and grew a local copy on the old yardstick (mut_KAIZEN_outcome_inlined_old) stays internally
# consistent — only the comparison between the two catches it, which is why this is not a
# constant on the right-hand side.
series_tri="$( SDD_STATE_DIR="$OUTSIDE/tristate" "$SDD" kaizen --series 2>/dev/null )"
table_tri="$(sed -nE 's/^  ddddddd  [0-9]+ session\(s\) · ([0-9]+) advanced · ([0-9]+) churned · ([0-9]+) idle · .*/\1 \2 \3/p' <<< "$out_tri")"
assert_eq "the human window and the judge count the outcomes of the latest version alike" \
  "$(jq -r '.latest.outcomes | "\(.advanced) \(.churned) \(.idle)"' <<< "$series_tri")" "$table_tri"
# ...and not by both being empty: the floor is the known histogram of this fixture. This fixture
# now carries the row shape (an on-axis session with no `moved` field) that made the two readers
# disagree before this fix — s8 above — and the parity assertion above only holds because both
# readers now refuse it the same way.
assert_eq "the parity is not vacuous — the table printed the three counts" "3 2 1" "$table_tri"
# The divergence review measured directly: the human count of excluded non-comparable rows and the
# series' own excluded.non_comparable field, over the SAME fixture that carries the row shape that
# used to split them (s7, dirty kit; s8, session with no moved). Both must read 2.
human_noncomp_tri="$(num_before "$out_tri" 'non-comparable')"; human_noncomp_tri="${human_noncomp_tri:-0}"
assert_eq "the judge excludes exactly the rows the human's reader excludes (session with no moved included)" \
  "2 2" "$human_noncomp_tri $(jq -r '.excluded.non_comparable' <<< "$series_tri")"

# --- the increment that advanced is not churn ----------------------------------------------------
# The gate is the artifact of the PHASE, and a phase of four increments only passes it on the last
# session — so `gate == pass` alone read the pipeline's DESIGNED loop as waste. Measured on the real
# ledger on 2026-08-29: 46 of the 72 EXEC rows read `churned` where the churn is about 5, and 49 of
# the 107 kit versions printed `100% waste` — every one of them a version whose only session was a
# middle increment of some mission. The row now carries the count gate_EXEC already had
# (pending_before/pending_after/increments_total, written by I1), and `outcome` reads it.
#
# The fixture is one coherent EXEC history of four increments, and its six rows exist to make the
# three regimes of this definition come out at three DIFFERENT histograms, so none is reachable by
# accident:
#   s1  4→3  moved, gate fail   the increment advanced; the phase did not          advanced
#   s2  3→3  moved, gate fail   wrote, closed nothing — the churn that is real     churned
#   s3  3→3  no move, fail      wrote nothing at all                               idle
#   s4  3→2  moved, gate fail   advanced again                                     advanced
#   s5  2→?  moved, gate fail   the gate REFUSED the checkpoint, so it published   churned
#                               no pending_after: `null`, not "it went to zero"
#   s6  2→0  moved, gate pass   the last increment closes the phase                advanced
# new rule      3 advanced · 2 churned · 1 idle · 50% waste
# gate-only     1 advanced · 4 churned · 1 idle · 83% waste   (mut_AUTONOMY_progress_ignored)
# no null guard 4 advanced · 1 churned · 1 idle · 33% waste   (mut_AUTONOMY_progress_null_blind)
#
# s5 is not decoration: jq orders `null` BELOW every number, so `.pending_after < .pending_before`
# with a null left-hand side is TRUE — a gate that refused the checkpoint would read as the loudest
# possible progress. The guard against that is code, and this is the row that measures it.
echo "== reader: the increment that advanced is not churn =="
mkdir -p "$OUTSIDE/progress"
localize > "$OUTSIDE/progress/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-29T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":4,"pending_after":3,"increments_total":4,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":3,"pending_after":3,"increments_total":4,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"pending_before":3,"pending_after":3,"increments_total":4,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:03:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":3,"pending_after":2,"increments_total":4,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:04:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":2,"pending_after":null,"increments_total":null,"gate":"fail","gate_why":"increment I3 is done with no commit"}
{"v":1,"ts":"2026-08-29T10:05:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s6","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":2,"pending_after":0,"increments_total":4,"gate":"pass","gate_why":""}
EOF
out_prog="$( SDD_STATE_DIR="$OUTSIDE/progress" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger of increment counts is data (rc 0)" "0" "$rc"

assert_eq "a session that advanced its increment reads advanced, not churned" "1" \
  "$(grep -cE '^  eeeeeee  6 session\(s\) · 3 advanced · 2 churned · 1 idle · ' <<< "$out_prog")"

# Differential on ONE fixture: the new number has to be there AND the gate-only number has to be
# gone. A count asserted alone is satisfied by any regime that happens to land on it.
assert_eq "waste counts only the increment that did not move" "1 0" \
  "$(grep -c ' 50% waste ' <<< "$out_prog") $(grep -c ' 83% waste ' <<< "$out_prog")"

# The null guard, measured and not asserted in prose: without it s5 reads `advanced` and the
# histogram goes 4 · 1 · 1 at 33% waste. Both halves, so deleting the row cannot satisfy it.
assert_eq "a gate that published no pending_after is not an increment that advanced" "0 0" \
  "$(grep -c ' 4 advanced · 1 churned ' <<< "$out_prog") $(grep -c ' 33% waste ' <<< "$out_prog")"

# Parity again, on the fixture where the definition CHANGED: the judge splices the same printed
# defs, so a copy that stayed on the gate-only yardstick shows up only in the comparison.
series_prog="$( SDD_STATE_DIR="$OUTSIDE/progress" "$SDD" kaizen --series 2>/dev/null )"
table_prog="$(sed -nE 's/^  eeeeeee  [0-9]+ session\(s\) · ([0-9]+) advanced · ([0-9]+) churned · ([0-9]+) idle · .*/\1 \2 \3/p' <<< "$out_prog")"
assert_eq "the human window and the judge agree on the increment that advanced" \
  "$(jq -r '.latest.outcomes | "\(.advanced) \(.churned) \(.idle)"' <<< "$series_prog")" "$table_prog"
assert_eq "that parity is not vacuous — the table printed the three counts" "3 2 1" "$table_prog"
assert_bucket_sum "the four buckets sum to the header total (increment counts)" "$out_prog"

# --- the QA close that wrote fix increments is the designed loop (20260930-a-sub-etapa-que-andou, I3)
# A QA close that reproves a sanable bug writes an `F<n>` row, `pending`, and hands the line back
# to EXEC: the loop QA⇄EXEC the pipeline draws. Its gate fails on purpose (`N bug(s) with Status:
# open`), so gate-only it read `churned`. The arm reads the pending pair the writer photographs on
# QA rows and counts it GROWING — and only on QA: on EXEC a pending count that grew is the opposite
# of progress. DIFFERENTIAL on one fixture: the same row, `phase` apart, one version each, two
# answers. The QA row ends on the sub-step it started on (`QA:close` → `QA:close`), so the sub-step
# arm cannot be what grades it.
echo "== reader: the QA close that wrote fix increments is the designed loop =="
mkdir -p "$OUTSIDE/fixloop"
localize > "$OUTSIDE/fixloop/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-30T10:00:00-03:00","event":"session","run_id":"f1","invocation":"run","kit_sha":"fff8080","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m80","phase":"QA","step":"QA:close","step_after":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"f1a","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":0,"pending_after":1,"increments_total":null,"gate":"fail","gate_why":"2 bug(s) with Status: open"}
{"v":1,"ts":"2026-09-30T10:00:00-03:00","event":"session","run_id":"f1","invocation":"run","kit_sha":"fff8181","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m81","phase":"EXEC","step":"EXEC","step_after":null,"agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"f1b","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":0,"pending_after":1,"increments_total":null,"gate":"fail","gate_why":"2 bug(s) with Status: open"}
EOF
out_fix="$( SDD_STATE_DIR="$OUTSIDE/fixloop" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger of fix-loop rows is data (rc 0)" "0" "$rc"
assert_eq "a QA close that wrote fix increments is the designed loop" "1" \
  "$(grep -cE '^  fff8080  1 session\(s\) · 1 advanced · 0 churned · 0 idle · ' <<< "$out_fix")"
assert_eq "an EXEC row whose pending grew is still churn" "1" \
  "$(grep -cE '^  fff8181  1 session\(s\) · 0 advanced · 1 churned · 0 idle · ' <<< "$out_fix")"

# --- the historical path: a row older than the fields recovers its count from gate_why -----------
# 49 of the 72 EXEC rows in the real ledger were written before the three pending fields existed,
# and they carry the SAME fact in prose: gate_EXEC has always written `N of M increment(s) still to
# execute` into gate_why. Migrating them is not an option (the ledger is append-only by contract),
# and leaving them on the `moved` arm would have the human window reading `churned` over the whole
# history it exists to explain — for ever, since nothing will ever rewrite those lines.
#
# So the readers recover it, and the assertions below are about the recovery being a reading of ONE
# history rather than a second opinion about it. The fixture is the SAME six-session history the
# block above just measured through the fields, respelled the way the runner wrote it in July:
# no pending_* keys, the count in the prose, and the real gate_EXEC sentences — including the
# passing one, `4 increment(s) done, suite green, handoff written`, which opens with a number and
# must NOT be mistaken for a count (it has no `of`).
echo "== reader: the historical path reads the count from gate_why =="
mkdir -p "$OUTSIDE/historic"
localize > "$OUTSIDE/historic/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-29T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:03:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T10:04:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"increment I3 is done with no commit"}
{"v":1,"ts":"2026-08-29T10:05:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s6","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"4 increment(s) done, suite green, handoff written"}
EOF
out_hist="$( SDD_STATE_DIR="$OUTSIDE/historic" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger written before the pending fields is data (rc 0)" "0" "$rc"

# THE differential, and it is the whole increment: two ledgers, one history, two spellings of it.
# The full version line is compared — sessions, the three outcomes, waste, missions and money — so
# a recovery that agreed on the histogram by landing on some other regime still fails. Asserted
# against the line the block above printed from the FIELDS, never against a literal: a literal
# would let both sides drift together, which is the failure this comparison exists to catch.
line_fields="$(grep -E '^  eeeeeee  ' <<< "$out_prog")"
line_prose="$(grep -E '^  eeeeeee  ' <<< "$out_hist")"
assert_eq "the historical path and the fields agree on one history" "$line_fields" "$line_prose"
# Not vacuous: two empty strings are equal. The line has to be the one this fixture is about.
assert_eq "that agreement is not vacuous — both lines carry the three counts" "1 1" \
  "$(grep -c ' 3 advanced · 2 churned · 1 idle · 50% waste ' <<< "$line_fields") $(grep -c ' 3 advanced · 2 churned · 1 idle · 50% waste ' <<< "$line_prose")"

# The path SAYS it ran, and how far it reached. A reader that silently reinterprets half its input
# is the silent instrument this whole command was rewritten to stop being — and the sentence is
# also the deletion signal: the day `sdd autonomy --all-repos` stops printing it, the code below
# it in bin/sdd has no rows left to serve and comes out.
assert_eq "the historical path says how many rows it read from prose" "1" \
  "$(grep -c '(4 EXEC row(s) older than the pending fields read their progress from gate_why)' <<< "$out_hist")"

# Parity again, over the ledger where the count is RECOVERED rather than read: the judge splices
# the same printed defs, so a series that skipped the recovery shows up only here.
series_hist="$( SDD_STATE_DIR="$OUTSIDE/historic" "$SDD" kaizen --series 2>/dev/null )"
table_hist="$(sed -nE 's/^  eeeeeee  [0-9]+ session\(s\) · ([0-9]+) advanced · ([0-9]+) churned · ([0-9]+) idle · .*/\1 \2 \3/p' <<< "$out_hist")"
assert_eq "the human window and the judge agree on the recovered history" \
  "$(jq -r '.latest.outcomes | "\(.advanced) \(.churned) \(.idle)"' <<< "$series_hist")" "$table_hist"
assert_eq "that parity is not vacuous — the recovered table printed the three counts" "3 2 1" "$table_hist"
assert_bucket_sum "the four buckets sum to the header total (historical path)" "$out_hist"

# --- the memory of the historical path: the total DONE ---------------------------------------------
# The memory is how many increments the mission had DONE after its previous EXEC row, and an old
# row is measured against `pending_before := M - done` with its OWN M. One invariant, adopted on
# 2026-10-02 (issue #147) in place of the two rules of grill decision 3 ("a changed M counts from
# M", "a passing gate clears the memory"), which both fell back to M — the largest value the field
# can take — and so credited a session that reopened work as one that advanced it. Measured over the
# real ledger when it was prototyped (r1 of 20260829-o-incremento-que-andou): 0 of 158 rows move.
# Each world gets a mission of its own, built so that breaking the invariant flips its outcome — a
# rule whose removal no fixture notices is a rule with no probe.
#
#   m4  the total GREW between two FAILING sessions: the checkpoint went from 4 increments to 6
#       (a fix increment appended to a phase still in flight, or a human amendment) and the next
#       row says `3 of 6` after 2 done. 6 - 2 = 4 pending before, 3 after: the session that did
#       the work reads advanced. A memory that kept the PENDING count instead (2) reads 3 > 2 as
#       churn. No passing row anywhere in this mission, deliberately, so the pass world below
#       cannot decide it. A return of the old "a changed M counts from M" rule reads this row
#       `advanced` too (6 > 3): the world that catches THAT is m14, where M moves after a pass.
#   m5  the phase closed at `4 increment(s) done` and a later session left `3 of 4`: 3 increments
#       were set back to pending, and the session measured against the 0 the pass left reads
#       churned. The two rules read it `advanced` — the cleared memory handed it M — which is the
#       flattering reading this assertion used to DEMAND.
#   m14 the same close, then QA wrote a fix increment (`1 of 5`) and the next session did not close
#       it: 5 - 4 = 1 before, 1 after, churned. This is the world that needs the PASS to write the
#       memory: a pass that left it at the 1 done before the close hands this row 5 - 1 = 4, and a
#       pass that cleared it hands it 5 — both `advanced`.
#   m15 only the PASS sentence (`N increment(s) done`) writes the memory. The Jidoka refusal also
#       opens with `N increment(s)` — 7 session rows of the real ledger carry it, one without the
#       fields — and a rule that read any `N increment` would hand the row after it 4 - 1 = 3
#       instead of 4 - 2 = 2: the session that left `2 of 4` where it found it reads `advanced`.
echo "== reader: the memory of the historical path (total done) =="
mkdir -p "$OUTSIDE/histfix"
localize > "$OUTSIDE/histfix/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-29T11:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m4","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"g1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m4","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"g2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m4","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"g3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 6 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:10:00-03:00","event":"session","run_id":"r4","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m5","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"h1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:11:00-03:00","event":"session","run_id":"r4","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m5","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"h2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"4 increment(s) done, suite green, handoff written"}
{"v":1,"ts":"2026-08-29T11:12:00-03:00","event":"session","run_id":"r5","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m5","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"h3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:20:00-03:00","event":"session","run_id":"r6","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m14","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"k1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:21:00-03:00","event":"session","run_id":"r6","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m14","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"k2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"4 increment(s) done, suite green, handoff written"}
{"v":1,"ts":"2026-08-29T11:22:00-03:00","event":"session","run_id":"r7","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m14","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"k3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"1 of 5 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:23:00-03:00","event":"session","run_id":"r7","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m14","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"k4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"5 increment(s) done, suite green, handoff written"}
{"v":1,"ts":"2026-08-29T11:30:00-03:00","event":"session","run_id":"r8","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m15","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"b1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T11:31:00-03:00","event":"session","run_id":"r8","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m15","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"b2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"1 increment(s) 'blocked' — Jidoka: the line stops"}
{"v":1,"ts":"2026-08-29T11:32:00-03:00","event":"session","run_id":"r9","invocation":"run","kit_sha":"ddddddd","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m15","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"b3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
EOF
out_histfix="$( SDD_STATE_DIR="$OUTSIDE/histfix" "$SDD" autonomy --by-mission 2>&1 )"

assert_eq "a growing total is a fix increment, not churn" "1" \
  "$(grep -c '^  m4  3 session(s) · 3 advanced · 0 churned · 0 idle · ' <<< "$out_histfix")"
assert_eq "a session that reopens work after a passing gate is churn, not progress" "1" \
  "$(grep -c '^  m5  3 session(s) · 2 advanced · 1 churned · 0 idle · ' <<< "$out_histfix")"
assert_eq "a passing gate leaves its total done in the memory, so a fix increment is counted from it" "1" \
  "$(grep -c '^  m14  4 session(s) · 3 advanced · 1 churned · 0 idle · ' <<< "$out_histfix")"
assert_eq "the Jidoka sentence is not a pass, and writes nothing to the memory" "1" \
  "$(grep -c '^  m15  3 session(s) · 1 advanced · 2 churned · 0 idle · ' <<< "$out_histfix")"

# --- an inference never credits a session that provably wrote nothing -----------------------------
# The historical path RECOVERS `pending_before` from prose; it does not measure it. Where the memory
# is empty it recovers M (nothing done yet), the largest value the field can take, so the `advanced`
# arm is satisfied by any prose that is not `M of M`. Since the memory keeps the total DONE (issue
# #147) it is empty only on the first EXEC row of a mission — right when the mission started under
# the runner, wrong when its first increments were executed OUTSIDE it (interactively, then `sdd
# run`), or when the ledger was truncated by hand. Such a row reading `1 of 5` is handed a
# `pending_before` of 5 and reads `advanced` — over a session that never touched the disk. `0%
# waste` on a session that did nothing is the flattering direction, the same family as the null
# guard and the Jidoka block, and it is the one place an INFERENCE outranks a MEASUREMENT.
# (Until 2026-10-02 the memory was also empty after a passing gate; the fixture below used that
# world, and moved to this one when the pass started writing the memory.)
#
# The guard is `.moved != false`, and it is a tautology rather than a policy: `state_fingerprint`
# hashes the checkpoint, and closing an increment means editing the checkpoint, so a session whose
# fingerprint did not move CANNOT have lowered the count. It therefore costs the field path nothing
# (a measured pair with `moved: false` is unreachable) and it does not touch which rows the path
# annotates — the disclosure count and the memory invariant above are deliberately left alone, so
# this assertion cannot be satisfied by the path simply failing to reach the row. Measured over the
# real ledger on 2026-08-30: 53 recovered rows, 48 `advanced`, and the guard moves NONE of them.
# `!= false` and not `== true`: an escalation row carries no `moved` at all, and `null != false`
# leaves it exactly where the two readers already file it.
echo "== reader: a recovered count never credits a session that wrote nothing =="
mkdir -p "$OUTSIDE/histmoved"
localize > "$OUTSIDE/histmoved/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-29T13:01:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"bbbbbbb","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m11","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"j2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"1 of 5 increment(s) still to execute"}
EOF
out_histmoved="$( SDD_STATE_DIR="$OUTSIDE/histmoved" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "a recovered count never credits a session that wrote nothing" "1" \
  "$(grep -c '^  m11  1 session(s) · 0 advanced · 0 churned · 1 idle · ' <<< "$out_histmoved")"
# The witness, and without it the assertion above is satisfied by a path that never reached the row
# at all — which is the cheapest way to make it green for the wrong reason.
assert_eq "and the row it declined to credit is one the path did read" "1" \
  "$(grep -c '1 EXEC row(s) older than the pending fields read their progress from gate_why' <<< "$out_histmoved")"

# --- the historical path never touches a row that carries the fields -----------------------------
# The guard is `.pending_before == null` and NOT `has("pending_before")`: autonomy_session_row
# builds the object with `($pbefore | tonumber? // null)`, so the KEY is on every row the runner has
# written since I1 — `has` answers true for all 49 historical rows and the path would annotate none
# of them. Measured on this mission's own first ledger row.
#
# The mirror image is this fixture: the same six-session history with s1 and s2 respelled in the new
# schema, their prose left in place. A path that ignored the guard would annotate 4 rows instead of
# 2 — and would ALSO have to be fed by those two rows to keep the histogram, which is the second
# thing measured here: s3 reads its `pending_before` off s2, a row the path never annotated.
echo "== reader: the historical path leaves a row with fields alone =="
mkdir -p "$OUTSIDE/histmixed"
localize > "$OUTSIDE/histmixed/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-29T12:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":4,"pending_after":3,"increments_total":4,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T12:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"pending_before":3,"pending_after":3,"increments_total":4,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T12:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":false,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T12:03:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-29T12:04:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"increment I3 is done with no commit"}
{"v":1,"ts":"2026-08-29T12:05:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m6","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s6","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"4 increment(s) done, suite green, handoff written"}
EOF
out_mixed="$( SDD_STATE_DIR="$OUTSIDE/histmixed" "$SDD" autonomy 2>&1 )"
assert_eq "the historical path never touches a row that carries the fields" "1 1" \
  "$(grep -c '(2 EXEC row(s) older than the pending fields read their progress from gate_why)' <<< "$out_mixed") $(grep -c ' 3 advanced · 2 churned · 1 idle · 50% waste ' <<< "$out_mixed")"
# The other half of that guard: over a ledger where EVERY row carries the fields, the path reaches
# nothing and the sentence does not print at all.
assert_eq "a ledger written entirely in the new schema prints no historical sentence" "0" \
  "$(grep -c 'read their progress from gate_why' <<< "$out_prog")"

# --- the dated path for REVIEW: a row older than the round fields recovers it from gate_why -------
# The same change, one phase on, and the same reason: on 2026-08-31 the real ledger held 25 REVIEW
# rows and ZERO of them carried `rounds_before` — every one predates the fields. Migrating them is
# not an option (the ledger is append-only by contract) and leaving them on the `moved` arm keeps
# the human window and the judge reading `churned` over the whole REVIEW history they exist to
# explain. gate_REVIEW has always written the round file's own name into GATE_WHY, so the row
# carries `40-review-r<N>.md` verbatim and the count is recoverable from it: measured over that
# ledger, 24 of the 25 rows are reachable, the one that is not being a `TEST_CMD failed` refusal
# that names no file. Which is why the third assertion of this block is about that row STAYING out.
#
# `rounds_before` is the recovered `rounds_after` of the previous REVIEW row of the same
# (repo, mission) in FILE order, seeded at 0 — and 0 is a MEASUREMENT and not a default: a fresh
# mission dir holds no `40-review-r*.md`, so the first REVIEW session of a mission genuinely starts
# at zero rounds. The repo filter runs before this path and a mission belongs to one repo, so the
# filter cannot truncate a mission's history and leave the seed reading a middle row as a first one.
# DECLARED LIMIT: a ledger file truncated by hand mid-mission can, and the row after the cut then
# reads its round against 0. Same shape as the EXEC sibling's empty-memory case, same guard
# (`.moved != false`, in `outcome`), and the same remedy — do not truncate the ledger.
echo "== reader: the dated path reads the REVIEW round from gate_why =="
mkdir -p "$OUTSIDE/histrounds"
localize > "$OUTSIDE/histrounds/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-31T09:00:00-03:00","event":"session","run_id":"q1","invocation":"run","kit_sha":"fff0000","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m7","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"q1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r1.md: Code Quality (Zen) = B — the gate requires Grade A on every criterion"}
{"v":1,"ts":"2026-08-31T09:01:00-03:00","event":"session","run_id":"q1","invocation":"run","kit_sha":"fff0000","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m7","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":2,"auto_retry":false,"session":"q2s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r1.md: Test Coverage = B — the gate requires Grade A on every criterion"}
{"v":1,"ts":"2026-08-31T09:02:00-03:00","event":"session","run_id":"q2","invocation":"run","kit_sha":"fff0000","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m7","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"q3s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"40-review-r2.md all Grade A, suite green, tree clean"}
{"v":1,"ts":"2026-08-31T09:03:00-03:00","event":"session","run_id":"q3","invocation":"run","kit_sha":"fff0000","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m8","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"q4s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"no 40-review-r<N>.md"}
{"v":1,"ts":"2026-08-31T09:04:00-03:00","event":"session","run_id":"q4","invocation":"run","kit_sha":"fff0000","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m9","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"q5s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"TEST_CMD failed (tests/run-all.sh) — see /tmp/gate-review-test.log"}
EOF
out_rounds="$( SDD_STATE_DIR="$OUTSIDE/histrounds" "$SDD" autonomy 2>&1 )"; rc=$?
out_rounds_bym="$( SDD_STATE_DIR="$OUTSIDE/histrounds" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "a REVIEW ledger written before the round fields is data (rc 0)" "0" "$rc"

# THE assertion of this increment. The r1 that landed with real findings and did not reach Grade A
# advanced a round; the second session on the SAME r1 did not. One fixture, both readings, so a
# path that simply annotated everything cannot satisfy it: 2 advanced (q1s off the recovered round,
# q3s off its passing gate) · 3 churned (q2s, q4s, q5s) · 0 idle.
assert_eq "a pre-schema REVIEW row recovers its round from gate_why" "1" \
  "$(grep -c ' 5 session(s) · 2 advanced · 3 churned · 0 idle · 60% waste ' <<< "$out_rounds")"

# The row the real ledger's most expensive cell is actually made of, and it must NOT move. `no
# 40-review-r<N>.md` means the session landed no round file at all, so it recovers ZERO rounds and
# 0 > 0 is false. A recovery that read the sentence as "a round" would turn the one shape that
# genuinely spun into the loudest progress in the ledger — the flattering direction this whole
# family of guards exists to refuse.
assert_eq "a REVIEW session that landed no round file did not advance a round" "1" \
  "$(grep -c '^  m8  1 session(s) · 0 advanced · 1 churned · 0 idle · ' <<< "$out_rounds_bym")"
# The DECLARED limit, asserted rather than promised: two of gate_REVIEW's eight refusals name no
# file (`TEST_CMD failed`, `working tree dirty after the review`), and those rows stay where they
# were instead of being guessed at. Measured over the real ledger: 1 row of 25.
assert_eq "a REVIEW refusal that names no round file is not annotated" "1" \
  "$(grep -c '^  m9  1 session(s) · 0 advanced · 1 churned · 0 idle · ' <<< "$out_rounds_bym")"

# The path SAYS it ran, and how far it reached — the same deletion signal the EXEC sibling carries:
# the day this sentence stops printing, the def below it in bin/sdd has no rows left to serve.
# FOUR and not five: q3s (the passing gate) is annotated too, and q5s is the `TEST_CMD failed` row
# that is not.
assert_eq "the dated REVIEW path says how many rows it read from prose" "1" \
  "$(grep -c '(4 REVIEW row(s) older than the round fields read their round from gate_why)' <<< "$out_rounds")"

# Parity, over a ledger where the round is RECOVERED and not read: the judge splices the same
# printed defs, so a series that skipped the recovery shows up only here. Asserted against the
# window's own line, never against a literal — a literal lets both sides drift together.
series_rounds="$( SDD_STATE_DIR="$OUTSIDE/histrounds" "$SDD" kaizen --series 2>/dev/null )"
table_rounds="$(sed -nE 's/^  fff0000  [0-9]+ session\(s\) · ([0-9]+) advanced · ([0-9]+) churned · ([0-9]+) idle · .*/\1 \2 \3/p' <<< "$out_rounds")"
assert_eq "the human window and the judge agree on the recovered REVIEW history" \
  "$(jq -r '.latest.outcomes | "\(.advanced) \(.churned) \(.idle)"' <<< "$series_rounds")" "$table_rounds"
assert_eq "that parity is not vacuous — the recovered REVIEW table printed the three counts" "2 3 0" "$table_rounds"
assert_bucket_sum "the four buckets sum to the header total (dated REVIEW path)" "$out_rounds"

# --- the REVIEW memory carries across a passing gate --------------------------------------------
# Both dated paths carry their memory across a PASSING gate: EXEC keeps the total DONE (since issue
# #147 the pass writes its own total instead of clearing the memory), and REVIEW keeps the round
# count — `review_rounds_on_disk` counts FILES, the files are never deleted, and `sdd run`
# deliberately does not reset the ceiling against them (bin/sdd, the round-ceiling block of
# cmd_run). A reset on a pass would be a fail-open in the flattering direction here: this fixture
# is the world that proves it, and it is here so that the next reader who adds one gets a red
# suite instead of a plausible commit.
#
#   m10  r1 lands and the gate PASSES; the phase is reopened and a session spins on the same r1.
#        Memory carried: 1 → 1 is not progress, `churned`. Memory reset: 1 > 0 reads `advanced`
#        over a session that landed nothing.
#   m11  the memory is fed by rows that carry the FIELDS too, which is load-bearing on a mixed
#        ledger: the new-schema row publishes rounds_after 1, and the pre-schema row after it must
#        be measured against that 1 and not against an empty seed of 0.
echo "== reader: the memory rules of the dated REVIEW path =="
mkdir -p "$OUTSIDE/histroundfix"
localize > "$OUTSIDE/histroundfix/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-31T09:10:00-03:00","event":"session","run_id":"w1","invocation":"run","kit_sha":"fff1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m10","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"w1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"40-review-r1.md all Grade A, suite green, tree clean"}
{"v":1,"ts":"2026-08-31T09:11:00-03:00","event":"session","run_id":"w2","invocation":"run","kit_sha":"fff1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m10","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"w2s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r1.md: Correctness = B — the gate requires Grade A on every criterion"}
{"v":1,"ts":"2026-08-31T09:12:00-03:00","event":"session","run_id":"w3","invocation":"run","kit_sha":"fff1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m11","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"w3s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"rounds_before":0,"rounds_after":1,"rounds_max":3,"gate":"fail","gate_why":"40-review-r1.md: Correctness = B — the gate requires Grade A on every criterion"}
{"v":1,"ts":"2026-08-31T09:13:00-03:00","event":"session","run_id":"w3","invocation":"run","kit_sha":"fff1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m11","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":2,"auto_retry":false,"session":"w4s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r1.md: Test Coverage = B — the gate requires Grade A on every criterion"}
EOF
out_roundfix="$( SDD_STATE_DIR="$OUTSIDE/histroundfix" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "a passing REVIEW gate does NOT clear the round the next session is measured against" "1" \
  "$(grep -c '^  m10  2 session(s) · 1 advanced · 1 churned · 0 idle · ' <<< "$out_roundfix")"
assert_eq "the round memory is fed by the rows that carry the fields too" "1" \
  "$(grep -c '^  m11  2 session(s) · 1 advanced · 1 churned · 0 idle · ' <<< "$out_roundfix")"
# The witness: both assertions above are satisfiable by a path that never reached those rows at
# all, which is the cheapest way to be green for the wrong reason. THREE rows recovered of the four
# — w1s and w2s of m10, w4s of m11 — and w3s left alone because it was born with the fields.
assert_eq "and the rows they judge are rows the dated path did read" "1" \
  "$(grep -c '3 REVIEW row(s) older than the round fields read their round from gate_why' <<< "$out_roundfix")"

# --- the dated REVIEW path never touches a row born with the fields ------------------------------
# The guard is `.rounds_before == null AND .rounds_after == null`, and the second half is the one
# with a measurement behind it. A row carrying `rounds_after` with a null `rounds_before` is not a
# pre-schema row — it is a row this runner wrote whose PHOTOGRAPH went missing, which is exactly
# the shape `mut_RUN_review_rounds_photo_missing` produces and exactly what the non-null guard in
# `outcome` exists to catch. Recovering it from prose would repair the sabotage and leave that
# mutant scoring a point for nothing, which is the measured harm bin/sdd records for the EXEC
# sibling one screen up (a retry born with `pending_before: null` read `advanced` off a fabricated
# count). The dated path serves rows written before the fields existed, and those carry NEITHER.
echo "== reader: the dated REVIEW path leaves a row born with the fields alone =="
mkdir -p "$OUTSIDE/histroundmixed"
localize > "$OUTSIDE/histroundmixed/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-31T09:20:00-03:00","event":"session","run_id":"y1","invocation":"run","kit_sha":"fff2222","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m12","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"y1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"rounds_before":null,"rounds_after":2,"rounds_max":3,"gate":"fail","gate_why":"40-review-r2.md: Correctness = B — the gate requires Grade A on every criterion"}
EOF
out_roundmixed="$( SDD_STATE_DIR="$OUTSIDE/histroundmixed" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "a REVIEW row whose photograph went missing is not repaired from prose" "1" \
  "$(grep -c '^  m12  1 session(s) · 0 advanced · 1 churned · 0 idle · ' <<< "$out_roundmixed")"
assert_eq "and the dated path says it reached nothing, rather than saying nothing" "0" \
  "$(grep -c 'read their round from gate_why' <<< "$out_roundmixed")"

# --- the disclosure sentences count what the table shows -----------------------------------------
# Both sentences are DELETION SIGNALS: they say how much of the window was read through a dated
# compatibility path, and therefore when that path may come out. A count bound before the
# comparability filter counts rows that then leave as non-comparable, and the number cannot be
# reconciled with anything on screen — measured on the real ledger, the EXEC sentence said "2 rows"
# over a table of 1 session. Both counts are bound over `is_session and comparable`, which is the
# population the table above them is made of. The fixture carries one annotated row of each phase
# on a DIRTY kit_sha, so a count bound too early says 2 where the table says 1.
echo "== reader: the dated-path sentences count only rows the table shows =="
mkdir -p "$OUTSIDE/histdisclose"
localize > "$OUTSIDE/histdisclose/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-31T09:30:00-03:00","event":"session","run_id":"z1","invocation":"run","kit_sha":"fff3333","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m13","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"z1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"3 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-31T09:31:00-03:00","event":"session","run_id":"z1","invocation":"run","kit_sha":"fff3333","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m13","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"z2s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"2 of 4 increment(s) still to execute"}
{"v":1,"ts":"2026-08-31T09:32:00-03:00","event":"session","run_id":"z2","invocation":"run","kit_sha":"fff3333","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m13","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"z3s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r1.md: Correctness = B — the gate requires Grade A on every criterion"}
{"v":1,"ts":"2026-08-31T09:33:00-03:00","event":"session","run_id":"z2","invocation":"run","kit_sha":"fff3333","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m13","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":2,"auto_retry":false,"session":"z4s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"40-review-r2.md: Correctness = B — the gate requires Grade A on every criterion"}
EOF
out_disclose="$( SDD_STATE_DIR="$OUTSIDE/histdisclose" "$SDD" autonomy 2>&1 )"
# Not vacuous: the fixture really does hold rows the table does not show, and says so.
assert_eq "the fixture really does hide two rows behind the comparability filter" "1" \
  "$(grep -c '2 non-comparable row(s) excluded' <<< "$out_disclose")"
assert_eq "the EXEC sentence counts only the rows the table is made of" "1" \
  "$(grep -c '(1 EXEC row(s) older than the pending fields read their progress from gate_why)' <<< "$out_disclose")"
assert_eq "the REVIEW sentence counts only the rows the table is made of" "1" \
  "$(grep -c '(1 REVIEW row(s) older than the round fields read their round from gate_why)' <<< "$out_disclose")"

# --- the reader gives a full accounting, never a silent gap --------------------------------------
# Two findings from review, one root cause: a bucket the reader does not name is a bucket that can
# vanish with no trace (finding 3 — the reviewer's ledger with no `event` key printed nothing and
# exited 0). The fix makes every row land in one of four buckets and names each non-empty one.

# Only escalations, zero comparable sessions: the table must not go blank. Blank reads as "checked,
# found nothing" — the same vacuity as the empty-ledger case below, just one layer deeper.
echo "== reader: only escalations, no comparable sessions =="
mkdir -p "$OUTSIDE/onlyesc"
localize > "$OUTSIDE/onlyesc/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"blocked","kind":"no-progress","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"blocked","kind":"increment-blocked","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
EOF
out="$( SDD_STATE_DIR="$OUTSIDE/onlyesc" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "exits 0 (escalations are still data)" "0" "$rc"
assert_eq "says there are no comparable sessions, in place of the table" "1" \
  "$(grep -c 'no comparable sessions' <<< "$out")"
assert_eq "and never prints a percentage when there is nothing to compute one over" "0" \
  "$(grep -c '%' <<< "$out")"
assert_eq "the escalations are still both named" "1" "$(grep -c 'no-progress: 1' <<< "$out")"
assert_eq "the second kind too" "1" "$(grep -c 'increment-blocked: 1' <<< "$out")"
assert_bucket_sum "the four buckets sum to the header total (escalations only)" "$out"

# --- a recorded ticket closure is NAMED, not silently dropped ------------------------------------
# r1 finding #1. `is_close` was added to the enum so a row the runner writes on purpose would stop
# landing in `unrecognized` — and admitting it there was only half the job: the row entered the
# header total (computed by the shell `total=` over ledger_row_is_local, which knows nothing about
# any filter inside the big program) and then fell into no bucket at all. "Recognised" degraded
# into "silently dropped", which is the same defect as `unrecognized`, only quieter — the exact
# sentence the assert_bucket_sum header warns about.
#
# Why no fixture caught it: every probe of `close` above measures the WRITER (autonomy_close_row
# emits the right row); none measured the READER. `grep -c '"event":"close"'` over this file read 0
# before this block existed, so no ledger carrying a close row ever reached assert_bucket_sum.
echo "== reader: a recorded ticket closure lands in a bucket of its own =="
mkdir -p "$OUTSIDE/closerow"
localize > "$OUTSIDE/closerow/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"c1","invocation":"run","kit_sha":"ccc1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m20","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"c1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"close","run_id":"c1","invocation":"close","kit_sha":"ccc1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m20","issue":"SQ-999","session":"c2s","rc":0,"verified":true}
EOF
out_close="$( SDD_STATE_DIR="$OUTSIDE/closerow" "$SDD" autonomy 2>&1 )"
# THE FLOOR, and it comes first: without it every assertion below would be measuring a reader that
# never saw a close row, and the bucket sum would close by vacuity over a one-row ledger.
assert_eq "the fixture really does put a close row in the header total" "2" \
  "$(num_before "$out_close" 'row\(s\)')"
# The row the runner wrote on purpose is still not a stray — the half of the enum that already
# worked, pinned here so a fix to the bucket cannot be made by demoting the row back.
assert_eq "the human reader does not call the recorded closure unrecognized" "0" \
  "$(grep -c 'unrecognized' <<< "$out_close")"
assert_eq "it names the closure instead, so nothing leaves the accounting in silence" "1" \
  "$(num_before "$out_close" 'ticket closure\(s\) recorded')"
assert_bucket_sum "the buckets still sum to the header total (a close row)" "$out_close"

# --- a phase done by hand is NAMED, and grades nothing (#153) -----------------------------------
# The sixth event, on the terms the closure above was admitted on, and asked DIFFERENTIALLY: the
# same ledger with and without the `manual` row. Everything the reader grades — sessions, the
# outcomes, the US$ — reads the same; only the header total and the line of its own bucket move.
# The row is copied from the shape autonomy_manual_row builds (the closure's shape, `phase` set).
echo "== reader: a phase done by hand lands in a bucket of its own =="
mkdir -p "$OUTSIDE/manualoff" "$OUTSIDE/manualon"
manual_base() { cat <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"m1","invocation":"run","kit_sha":"mmm1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m22","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"m1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
EOF
}
manual_base | localize > "$OUTSIDE/manualoff/autonomy-log.jsonl"
{ manual_base
  printf '{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"manual","run_id":"m2","invocation":"note-manual","kit_sha":"mmm1111","kit_dirty":false,"kit_rev":null,"kit_rev_dirty":null,"project":"p1","repo":"/p1","mission":"m22","phase":"PR"}\n'
} | localize > "$OUTSIDE/manualon/autonomy-log.jsonl"
out_moff="$( SDD_STATE_DIR="$OUTSIDE/manualoff" "$SDD" autonomy 2>&1 )"
out_mon="$( SDD_STATE_DIR="$OUTSIDE/manualon" "$SDD" autonomy 2>&1 )"
out_moff_bm="$( SDD_STATE_DIR="$OUTSIDE/manualoff" "$SDD" autonomy --by-mission 2>&1 )"
out_mon_bm="$( SDD_STATE_DIR="$OUTSIDE/manualon" "$SDD" autonomy --by-mission 2>&1 )"
# THE FLOOR: the row really is in the header total, or the bucket sum closes by vacuity.
assert_eq "the fixture really does put a manual row in the header total" "1 2" \
  "$(num_before "$out_moff" 'row\(s\)') $(num_before "$out_mon" 'row\(s\)')"
assert_eq "the human reader names the manual row and never calls it unrecognized" "1 0" \
  "$(num_before "$out_mon" 'phase\(s\) recorded as done by hand') $(grep -c 'unrecognized' <<< "$out_mon")"
# ⭐ DIFFERENTIAL, over both views: drop the header (it names the ledger file and counts the row)
# and the manual line, and the page with the row is the page without it — the substitution eats
# the blank line the paragraph opened. A reader that graded the row moves a number on the table.
assert_eq "a manual row moves no graded number: each page with it is the page without it" \
  "$(grep -v -e 'row(s)' <<< "$out_moff")|$(grep -v -e 'row(s)' <<< "$out_moff_bm")" \
  "$(grep -v -e 'row(s)' -e 'recorded as done by hand' <<< "$out_mon")|$(grep -v -e 'row(s)' -e 'recorded as done by hand' <<< "$out_mon_bm")"
assert_bucket_sum "the buckets still sum to the header total (a manual row)" "$out_mon"

# --- a judge row leaves the AXIS, never the header ------------------------------------------------
# r1 finding #2 of the 2026-09-11 judge mission, and it is finding #1 collected one filter over: the
# `$meta` split drops every `phase == "KAIZEN"` row before the buckets (the judge must never grade
# the version it is observing), but the header total is the shell `total=`, computed over
# ledger_row_is_local — which knows nothing about any filter inside the big program. A judge row is
# LOCAL, so it entered that total and then left no line: header 2, buckets 1.
#
# What made it worse than a missing count is that the comment beside the split ASSERTED the
# opposite ("these rows were never in the header total"), and the sentence printed rode in the
# `$outside` group under "never part of the N counted above" — which is true of $foreign and
# $norepo, because ledger_row_is_local already dropped those, and false of this one. A comment
# asserting a property is not the property; this block is.
echo "== reader: a judge row leaves the axis but stays in the header =="
mkdir -p "$OUTSIDE/metarow"
localize > "$OUTSIDE/metarow/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"k1","invocation":"run","kit_sha":"kkk1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m21","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"k1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"session","run_id":"k2","invocation":"kaizen","kit_sha":"kkk1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"2026-09-12-kaizen","phase":"KAIZEN","step":"KAIZEN","agent":"sdd-kaizen","model":"opus","attempt":1,"auto_retry":false,"session":"k2s","rc":0,"dur_s":10,"cost_usd":2.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:06:00-03:00","event":"session","run_id":"k3","invocation":"run","kit_sha":"kkk1111","kit_dirty":false,"project":"other","repo":"/elsewhere","mission":"m22","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"k3s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
EOF
out_meta="$( SDD_STATE_DIR="$OUTSIDE/metarow" "$SDD" autonomy 2>&1 )"
# THE FLOOR, first: without it every assertion below would close by vacuity over a ledger whose
# judge row the reader never saw at all.
assert_eq "the fixture really does put a judge row in the header total" "2" \
  "$(num_before "$out_meta" 'row\(s\)')"
# The half that already worked, pinned so the bucket cannot be fixed by putting the judge row back
# on the axis it must never grade.
assert_eq "the judge row still does not grade the version it observes" "1" \
  "$(sum_sessions "$out_meta")"
assert_eq "and it is named where the arithmetic can reach it" "1" \
  "$(num_before "$out_meta" 'row\(s\) written by the judge')"
# The OTHER half of the same finding, and it needs the foreign row above to be reachable at all:
# the sentence that introduces the truly-outside rows quotes a total, and that total has to be the
# one the header printed. $meta had left it, so over this ledger it said "never part of the 1" under
# a header reading "2 row(s)" — a subtraction the reader cannot make.
assert_eq "the outside group quotes the header total, judge row included" "1" \
  "$(grep -c 'never part of the 2 counted above' <<< "$out_meta")"
assert_bucket_sum "the buckets still sum to the header total (a judge KAIZEN row)" "$out_meta"

# --- a MALFORMED judge row is a stray, never a judge session -------------------------------------
# The `$meta` split read `.phase == "KAIZEN"` and nothing else, so a row carrying that phase with an
# `event` this reader does not know was filed as a legitimate judge session and left the list before
# `is_unrecognized` ever ran. `kaizen_series` derives ITS $meta from $all — rows already admitted by
# event — so the same row landed in `excluded.unrecognized` there. Two readers, one file, opposite
# answers, and the human view was the one hiding the defect: the judge said "the kit wrote a row it
# does not understand", the table said "the judge observed a version".
#
# DIFFERENTIAL, per CLAUDE.md: the two sides are compared to EACH OTHER, never each to a literal.
# A fixture regime cannot satisfy that by accident, and it fails whichever side drifts.
echo "== reader: a KAIZEN row with an unknown event is a stray in BOTH readers =="
mkdir -p "$OUTSIDE/metabad"
localize > "$OUTSIDE/metabad/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"b1","invocation":"run","kit_sha":"bbb1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m31","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"b1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"future_event","run_id":"b2","invocation":"run","kit_sha":"bbb1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"2026-09-12-kaizen","phase":"KAIZEN","session":"b2s","rc":0}
EOF
out_metabad="$( SDD_STATE_DIR="$OUTSIDE/metabad" "$SDD" autonomy 2>&1 )"
series_metabad="$( SDD_STATE_DIR="$OUTSIDE/metabad" "$SDD" kaizen --series 2>/dev/null )"
# THE FLOOR: both readers have to have SEEN the row, or the agreement below is two silences matching.
assert_eq "the fixture really does put the malformed judge row in the header total" "2"   "$(num_before "$out_metabad" 'row\(s\)')"
# The differential itself: stray on the left, judge-row on the right, one pair of numbers per reader.
# TRULY differential: the series on the left, the TABLE on the right — never series on both sides.
# The first draft of this line read `.excluded` for both terms and survived the sabotage that put
# the bug back, because a term that cannot vary between the two worlds is a constant wearing the
# clothes of a measurement. The two literal assertions below are its floor.
tbl_stray="$(num_before "$out_metabad" 'unrecognized row\(s\)')"; tbl_stray="${tbl_stray:-0}"
assert_eq "the two readers classify the malformed judge row the same way" \
  "stray=$(jq -r '.excluded.unrecognized' <<< "$series_metabad") meta=$(jq -r '.excluded.meta' <<< "$series_metabad")" \
  "stray=$tbl_stray meta=$(grep -c 'row(s) written by the judge' <<< "$out_metabad")"
assert_eq "the human table files it as unrecognized" "1"   "$(num_before "$out_metabad" 'unrecognized row\(s\)')"
assert_eq "and NOT as a judge row — the half that was wrong" "0"   "$(grep -c 'row(s) written by the judge' <<< "$out_metabad")"
assert_bucket_sum "the buckets still sum to the header total (a malformed judge row)" "$out_metabad"

# The POSITIVE control, and it is what stops the fix above from being "call every KAIZEN row a
# stray": a well-formed judge session must still be $meta in both readers. Without this, deleting
# the phase test entirely would pass every assertion above.
mkdir -p "$OUTSIDE/metagood"
localize > "$OUTSIDE/metagood/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"g1","invocation":"run","kit_sha":"ggg1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m32","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"g1s","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"session","run_id":"g2","invocation":"kaizen","kit_sha":"ggg1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"2026-09-12-kaizen","phase":"KAIZEN","step":"KAIZEN","agent":"sdd-kaizen","model":"opus","attempt":1,"auto_retry":false,"session":"g2s","rc":0,"dur_s":10,"cost_usd":2.0,"moved":true,"gate":"pass","gate_why":""}
EOF
out_metagood="$( SDD_STATE_DIR="$OUTSIDE/metagood" "$SDD" autonomy 2>&1 )"
series_metagood="$( SDD_STATE_DIR="$OUTSIDE/metagood" "$SDD" kaizen --series 2>/dev/null )"
assert_eq "a WELL-FORMED judge session is still meta in both readers"   "series=0/1 table=1/0"   "series=$(jq -r '.excluded.unrecognized' <<< "$series_metagood")/$(jq -r '.excluded.meta' <<< "$series_metagood") table=$(grep -c 'row(s) written by the judge' <<< "$out_metagood")/$(grep -c 'unrecognized row(s)' <<< "$out_metagood")"

# --- the two readers of the ledger agree on the axis -------------------------
# `sdd autonomy` (the human's window) and `sdd kaizen --series` (the judge's source of truth) read
# the SAME file. The series has always sliced escalations INSIDE a kit_sha group; this reader
# grouped them by `.kind` over the whole file, with no version axis and no comparability filter.
# A human reading the table next to a verdict saw different escalation counts for the same period
# with nothing explaining the divergence — and the kit version is precisely the axis the ledger
# exists to measure, so the divergence corrodes trust in the instrument the whole loop depends on.
echo "== reader: escalations carry the kit_sha axis =="
mkdir -p "$OUTSIDE/escaxis"
localize > "$OUTSIDE/escaxis/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"blocked","kind":"no-progress","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"blocked","kind":"increment-blocked","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:02:00-03:00","event":"blocked","kind":"no-progress","run_id":"r2","invocation":"run","kit_sha":"bbbbbbb","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:03:00-03:00","event":"degraded","kind":"review-to-draft","run_id":"r2","invocation":"run","kit_sha":"bbbbbbb","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"REVIEW","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:04:00-03:00","event":"blocked","kind":"no-progress","run_id":"r3","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:05:00-03:00","event":"blocked","kind":"no-progress","run_id":"r4","invocation":"run","kit_sha":null,"kit_dirty":null,"project":"p1","repo":"/p1","mission":"m4","phase":"EXEC","gate_why":"x"}
EOF
out="$( SDD_STATE_DIR="$OUTSIDE/escaxis" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "exits 0 (a ledger of escalations across two kit versions is data)" "0" "$rc"

# The same kind under two kit versions is two facts, not one number: summing them is exactly the
# arithmetic that makes "did the change help?" unanswerable.
assert_eq "no-progress under the version it happened in" "1" \
  "$(grep -c '^  aaaaaaa  no-progress: 1$' <<< "$out")"
assert_eq "and the one under the other version, counted apart" "1" \
  "$(grep -c '^  bbbbbbb  no-progress: 1$' <<< "$out")"
assert_eq "a second kind stays with its own version too" "1" \
  "$(grep -c '^  aaaaaaa  increment-blocked: 1$' <<< "$out")"
assert_eq "a degradation is an escalation on the axis, like any other" "1" \
  "$(grep -c '^  bbbbbbb  review-to-draft: 1$' <<< "$out")"
# Anti-vacuity: an escalation line with no version in front of it IS the old axis-less shape, so
# asserting its absence is what makes the four assertions above impossible to satisfy by accident.
assert_eq "no escalation line is printed without a version" "0" \
  "$(grep -cE '^  [A-Za-z][A-Za-z0-9_-]*: [0-9]+$' <<< "$out")"
# Non-comparable escalations are excluded and COUNTED, the same refusal the session block already
# makes: a dirty kit and a null sha cannot be attributed to a version, and a row silently summed
# into one is worse than a row excluded out loud.
assert_eq "the dirty kit and the null sha are excluded, not summed into a version" "1" \
  "$(grep -c '2 non-comparable' <<< "$out")"
assert_bucket_sum "the buckets sum to the header total (escalations on two versions)" "$out"

# The increment's metric, stated as the two instruments agreeing — compared as DATA, kind by kind,
# not as prose. Whatever `sdd kaizen --series` reports for the latest kit version, the human table
# has to report the same. A divergence fails here even when each side looks plausible alone, which
# is the only way to catch the two readers drifting apart again.
series="$( SDD_STATE_DIR="$OUTSIDE/escaxis" "$SDD" kaizen --series 2>/dev/null )"
latest_sha="$(jq -r '.latest.kit_sha' <<< "$series")"
assert_eq "the series and the reader are talking about the same latest version" "bbbbbbb" "$latest_sha"
series_esc="$(jq -r '.latest.escalations | to_entries | sort_by(.key)
                     | map("\(.key): \(.value)") | join("\n")' <<< "$series")"
# $1 is the sha, $2 the "<kind>:" token and $3 the count; the session table lines have "session(s)"
# in $3, so the numeric guard keeps them out without a second pattern to maintain.
reader_esc="$(awk -v sha="$latest_sha" '$1 == sha && $3 ~ /^[0-9]+$/ { print $2, $3 }' <<< "$out" | sort)"
assert_eq "the human reader and the judge count the latest version's escalations alike" \
  "$series_esc" "$reader_esc"

# --- one test of comparability, not three that agree by luck -----------------
# "Can this row be attributed to a kit version?" was asked in three places with two different sets
# of words: `.kit_dirty == false` in the session table, `.kit_dirty != true` in the escalation
# table, and `.kit_dirty != true` again inside `kaizen_series`. On every row the runner writes the
# spellings agree — the stamp emits `kit_dirty:null` only together with `kit_sha:null`, and a null
# sha already fails all three — which is precisely why they could sit there disagreeing unseen.
# `kit_dirty:null` WITH a sha filled (a hand edit, a partial write, a future stamp that learns the
# sha before the dirtiness) is the one input that separates them, and on it the human's own table
# counted an escalation under a version while refusing the session standing right next to it.
#
# The assertions below are DIFFERENTIAL on purpose: the readers are compared TO EACH OTHER over
# twin rows, never to a constant, so no fixture regime satisfies them by accident and whichever
# side is "improved" alone is the side that fails. The known-clean control is what stops a reader
# that excludes everything from passing them all.
echo "== reader: the three comparability tests are one =="

# How many lines each reader printed for one version. The session line ends in "US$ <n>"; the
# escalation line is "<sha>  <kind>: <n>" — the numeric tail keeps the two patterns disjoint.
axis_sessions()    { grep -cE "^  $2  [0-9]+ session\(s\)" <<< "$1"; }
axis_escalations() { grep -cE "^  $2  [A-Za-z][A-Za-z0-9_-]*: [0-9]+$" <<< "$1"; }

mkdir -p "$OUTSIDE/axisnull" "$OUTSIDE/axisclean"
# Twin rows — one session, one escalation, same version, dirtiness UNKNOWN.
localize > "$OUTSIDE/axisnull/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":null,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"blocked","kind":"no-progress","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":null,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
EOF
# The same twins with the dirtiness KNOWN-clean: the control that keeps the agreement above from
# being satisfied by a reader which simply drops everything.
localize > "$OUTSIDE/axisclean/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"blocked","kind":"no-progress","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
EOF
out_null="$( SDD_STATE_DIR="$OUTSIDE/axisnull" "$SDD" autonomy 2>&1 )"
out_clean="$( SDD_STATE_DIR="$OUTSIDE/axisclean" "$SDD" autonomy 2>&1 )"

assert_eq "unknown dirtiness: the session table and the escalation table give the same verdict" \
  "$(axis_sessions "$out_null" ccccccc)" "$(axis_escalations "$out_null" ccccccc)"
assert_eq "known-clean: the two tables give the same verdict there too" \
  "$(axis_sessions "$out_clean" ccccccc)" "$(axis_escalations "$out_clean" ccccccc)"
# ...and they do not agree merely by both being empty: the control has to COUNT its twins.
assert_eq "the control is not vacuous — a known-clean pair is counted by both readers" \
  "1 1" "$(axis_sessions "$out_clean" ccccccc) $(axis_escalations "$out_clean" ccccccc)"
# Direction, not just agreement: unknown is never read as clean. A row nobody can attribute to a
# version is excluded OUT LOUD, the same refusal the dirty kit and the null sha already get.
assert_eq "unknown dirtiness is non-comparable, never assumed clean" "1" \
  "$(grep -c '2 non-comparable' <<< "$out_null")"
assert_bucket_sum "the four buckets sum to the header total (unknown dirtiness)" "$out_null"
assert_bucket_sum "the four buckets sum to the header total (known-clean twins)" "$out_clean"

# The judge reads the SAME file through its own jq program, where the predicate was spelled a third
# time. Fixing only `sdd autonomy` would not remove the divergence — it would move it from inside
# one command to between two commands, which is the harder one to notice.
series_null="$( SDD_STATE_DIR="$OUTSIDE/axisnull" "$SDD" kaizen --series 2>/dev/null )"
# The `:-0` matters: the reader PRINTS NO LINE when it excludes nothing, so num_before gives "" and
# jq gives "0". Left raw, this assertion would go red on a reader that excludes nothing — red for a
# formatting difference instead of for the divergence it exists to measure, and the direction
# assertion above would stop being the thing that catches that case.
human_noncomp="$(num_before "$out_null" 'non-comparable')"; human_noncomp="${human_noncomp:-0}"
assert_eq "the judge excludes exactly the rows the human's reader excludes" \
  "$human_noncomp" "$(jq -r '.excluded.non_comparable' <<< "$series_null")"
series_clean="$( SDD_STATE_DIR="$OUTSIDE/axisclean" "$SDD" kaizen --series 2>/dev/null )"
assert_eq "and admits exactly the ones it admits — the control again, so neither side can just refuse everything" \
  "0 ccccccc" \
  "$(jq -r '.excluded.non_comparable' <<< "$series_clean") $(jq -r '.latest.kit_sha' <<< "$series_clean")"

# --- the ledger is global, the reader is not ---------------------------------
# One file per machine, on purpose: cross-repo questions stay answerable. What was missing is the
# reader asking "mine?" — until this, a `sdd run` in a /tmp fixture repo wrote rows the judge in
# the kit repo counted as its own. The twin of the series assertion in check-kaizen.sh, over the
# HUMAN's table: the two instruments read the same file and neither may see what is not its own.
#
# DIFFERENTIAL, because one reading cannot tell "filters by repo" from "returns everything": the
# same ledger read from two repos, two sessions here and three there. No filter prints 5 and 5;
# a filter that refuses everything prints 0 and 0; only the honest one prints 2 and 3.
echo "== reader: the ledger is global, the reader is not =="
mkdir -p "$OUTSIDE/otherrepo" "$OUTSIDE/tworepos" "$OUTSIDE/onlyhere"
( cd "$OUTSIDE/otherrepo" && git init -q -b main )
OTHER="$( cd "$OUTSIDE/otherrepo" && git rev-parse --show-toplevel )"
ledger_row() {   # ledger_row <repo> <mission> — one clean comparable session on kit ccccccc
  jq -cn --arg repo "$1" --arg mission "$2" \
    '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", run_id:"r", invocation:"run",
      kit_sha:"ccccccc", kit_dirty:false, project:"p", repo:$repo, mission:$mission,
      phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
      auto_retry:false, session:"s", rc:0, dur_s:10, cost_usd:1.0, moved:true,
      gate:"pass", gate_why:"x"}'
}
# Interleaved, so no split on file order can pass by accident.
{ ledger_row "$FIXROOT" h1; ledger_row "$OTHER" t1; ledger_row "$FIXROOT" h2
  ledger_row "$OTHER" t2;   ledger_row "$OTHER" t3; } > "$OUTSIDE/tworepos/autonomy-log.jsonl"
{ ledger_row "$FIXROOT" h1; ledger_row "$FIXROOT" h2; } > "$OUTSIDE/onlyhere/autonomy-log.jsonl"

out_here="$(  SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" autonomy 2>&1 )"
out_there="$( cd "$OTHER" && SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" autonomy 2>&1 )"
assert_eq "a row from another repo never enters the human table" "2 3" \
  "$(sum_sessions "$out_here") $(sum_sessions "$out_there")"
assert_eq "the header counts the rows of this repo, never the lines of the file" "1" \
  "$(grep -c '· 2 row(s) ·' <<< "$out_here")"
# What left has to be NAMED. A filter that drops rows in silence is the same instrument this
# mission exists to kill: the number would be right and nobody could tell why it moved.
assert_eq "and what left is counted, never dropped in silence" "1" \
  "$(grep -c '3 row(s) excluded: born in another repo' <<< "$out_here")"
assert_eq "symmetrically, read from the other repo" "1" \
  "$(grep -c '2 row(s) excluded: born in another repo' <<< "$out_there")"
assert_bucket_sum "the four buckets still sum to the header total, per repo" "$out_here"

# A ledger that holds rows, none of them yours: 'no data' and rc 1, saying WHERE they are. The
# three silences are named apart on purpose — an empty file sends you looking for a runner that
# never wrote, which is the wrong hunt when the rows are right there under another path.
out_none="$( cd "$OTHER" && SDD_STATE_DIR="$OUTSIDE/onlyhere" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger with no row of yours refuses, same rc as any other refusal" "1" "$rc"
assert_eq "and says the rows exist, under another repo — not that nothing was recorded" "1" \
  "$(grep -c 'none of the 2 row(s)' <<< "$out_none")"
assert_eq "never a percentage computed out of somebody else's sessions" "0" \
  "$(grep -c '%' <<< "$out_none")"

# --- ...and --all-repos is the door back to the cross-repo question ----------
# The filter above is right as a DEFAULT and wrong as the only option. The ledger is ONE file per
# machine precisely so maturity stays comparable BETWEEN projects (docs/pipeline.md), and once the
# filter landed no reader could ask that question at all — the fixture contamination it removed
# took the cross-repo number with it. The flag is the explicit door back; leaving the default open
# is what let a /tmp fixture repo move the judge's own numbers in the first place.
#
# DIFFERENTIAL over ONE ledger, like every pair in this file: the two readings are compared to EACH
# OTHER and never to a constant. A flag that is a no-op prints the same numbers twice; a flag that
# opened the default prints the whole file twice (and the assertions above go red); only an honest
# one is STRICTLY wider with the flag than without, with the foreign bucket emptied because with it
# nothing is foreign any more. Both readers are pinned, because the flag has to reach the predicate
# and not one command's own copy of the question.
echo "== reader: --all-repos =="

# wider <a> <b> -> "wider" when a is strictly greater than b, "not wider" otherwise. A side that is
# not a number (an unknown-option death printing nothing, a jq miss) is NEVER evidence of widening:
# it answers "not wider" instead of letting `[ -gt ]` die and leaving the assertion to read the
# shell's own noise. Same reason num_before defaults to "" rather than guessing.
wider() {
  case "${1:-x}" in *[!0-9]*) printf 'not wider'; return 0 ;; esac
  case "${2:-x}" in *[!0-9]*) printf 'not wider'; return 0 ;; esac
  if [ "$1" -gt "$2" ]; then printf 'wider'; else printf 'not wider'; fi
}
foreign_of() { local m; m="$(num_before "$1" 'row\(s\) excluded: born in another repo')"; printf '%s' "${m:-0}"; }

out_all="$( SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" autonomy --all-repos 2>&1 )"
assert_eq "all-repos: the human table widens to the whole ledger, and nothing is foreign under it" \
  "wider 3 0" \
  "$(wider "$(sum_sessions "$out_all")" "$(sum_sessions "$out_here")") $(foreign_of "$out_here") $(foreign_of "$out_all")"

# The judge reads the same file through its own jq program, and the two instruments must not drift.
#
# ⚠️ This pair used to demand that the flag CHANGE the judge's series (other_repo 3 → 0, missions
# rising). ADR 0005 part 1 deletes that premise: the judge reads every repo by DEFAULT — ADR 0003
# says verdict evidence comes from real target repos, and the per-repo default kept it looking at
# exactly the one repo 0003 declared unusable. So the flag decides nothing here, and the old pair
# would now be one value compared with itself. What replaced it is the same concern stated for the
# world the ADR built: the flag is a no-op on the judge, and the two commands answer DIFFERENT
# questions over one file on purpose.
ser_here="$( SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" kaizen --series 2>/dev/null )"
ser_all="$(  SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" kaizen --series --all-repos 2>/dev/null )"
assert_eq "all-repos: the judge already reads every repo, so the flag moves nothing in its series" \
  "0 0 same" \
  "$(jq -r '.excluded.other_repo' <<< "$ser_here") $(jq -r '.excluded.other_repo' <<< "$ser_all") $( [ "$ser_here" = "$ser_all" ] && echo same || echo differ )"
# The control, and it is what stops the line above from reading as "the repo filter was deleted":
# over the SAME file the human's default table still excludes the other repo's rows. Two commands,
# two answers, one ledger — asserted against each other rather than each against a literal.
assert_eq "all-repos: ...and the human's default table over that same file still filters per repo" \
  "0 3" "$(jq -r '.excluded.other_repo' <<< "$ser_here") $(foreign_of "$out_here")"
# Anti-vacuity: a flag that widened the reading by losing rows on the way would still be "wider".
assert_bucket_sum "the four buckets sum to the header total (--all-repos over two repos)" "$out_all"

# --- an exclusion that was NEVER in the header total says so -----------------
# The header counts the rows this reader admitted; the accounting paragraph under the table lists
# what left. Two of its four lines name populations that were bound BEFORE the repo filter — they
# never entered the total in the first place — so a reader adding the paragraph up against the
# header could not make it close. Measured on the real ledger: header 96, table 89 sessions, 7
# non-comparable (89 + 7 = 96, correct), and then "11 row(s) excluded: born in another repo"
# printed underneath, inviting 96 - 11.
#
# What is NOT done here, and the reason: deleting those two lines would close the arithmetic and
# break something older and better — "what left has to be NAMED", the invariant three assertions
# above this one exist to hold. The fix is a sentence that says the two populations were never in
# the total, so both hold at once. Hence the assertion is about ORDER and PRESENCE, not about a
# number: the disclaimer has to be there exactly when there is something to disclaim, and above it.
declared_scope() { # declared_scope <reader output> -> declared | silent | none | <what is wrong>
  local o="$1" dis oos
  dis="$(grep -n 'never part of the' <<< "$o" | head -1 | cut -d: -f1)"
  oos="$(grep -n 'born in another repo\|no repo field' <<< "$o" | head -1 | cut -d: -f1)"
  if [ -z "$oos" ]; then
    [ -z "$dis" ] && printf 'none' || printf 'a disclaimer with nothing to disclaim'
    return 0
  fi
  [ -n "$dis" ] || { printf 'silent'; return 0; }
  if [ "$dis" -lt "$oos" ]; then printf 'declared'; else printf 'the disclaimer sits below the lines it disclaims'; fi
}
# DIFFERENTIAL over one ledger: the same file read per repo (3 foreign rows) and with --all-repos
# (nothing is foreign). A fix that printed the sentence unconditionally would answer "declared" for
# both and be caught by the second term; one that never printed it answers "silent".
assert_eq "an exclusion that never entered the header total says so, and only when there is one" \
  "declared none" "$(declared_scope "$out_here") $(declared_scope "$out_all")"

# --- ...and the mission is a unit the reader can ask about ------------------
# The kit_sha table answers "did this VERSION get better". D12 asks a different question — US$ per
# merged PR, and how many times a human had to step in — and its unit is the MISSION. Without this
# view the pilot measures it by hand, which is the form of proof principle 1 refuses.
#
# The grouping key is (repo, mission), the one kaizen_series already holds: two projects run the
# same dated slug on the same day, and --all-repos puts their rows in one reading.
echo "== reader: --by-mission =="
# Two `- intervention:` notes for h1 and none for h2 — the count has to come from the ARTEFACT.
# The marker is a TOKEN and the text after it is prose, exactly like the status words the boot
# prompt tells every session to leave in English: the third bullet below carries the word in the
# middle of a sentence and must NOT be counted, or the reader is a word-frequency meter rather
# than a census of a marker.
mkdir -p "$FIX/docs/handoffs/h1" "$FIX/docs/handoffs/h2"
cat > "$FIX/docs/handoffs/h1/checkpoint.md" <<'EOF'
| ID | Incremento | Check | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` -> 0 | done | abc1234 |

## Execution notes

- intervention: the human redid the REVIEW phase by hand — REVIEW — US$ 12.40
- intervention: the human fixed the branch by hand — PR
- 2026-01-01 10:00 · `I1` · no intervention was needed here, and this line is prose
EOF
printf '# no notes here\n' > "$FIX/docs/handoffs/h2/checkpoint.md"

out_bm="$( SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" autonomy --by-mission 2>&1 )"
mission_line() { grep -m1 -E "^  $1  " <<< "$2"; }
# Summed in integer CENTS, never as a float: `printf "%.2f"` writes `0,00` under a pt-BR locale and
# `0.00` under C, so a float comparison here would pass or fail by the environment of whoever ran
# the suite. The money is already printed to exactly two places by the reader's own `usd`.
usd_cents() {
  grep -oE 'US\$ [0-9]+\.[0-9][0-9]' <<< "$1" \
    | sed 's/US\$ //; s/\.//' \
    | awk '{ s += $1 + 0 } END { print s + 0 }'
}

# ONE assertion for the shape: a line per mission of THIS repo, the interventions read off the
# artifact (2 for h1, 0 for h2), and nothing from the other repo's three missions.
assert_eq "--by-mission prints one line per mission of this repo, with the interventions the checkpoint records" \
  "2 h1:2 h2:0" \
  "$(grep -cE '^  h[12]  ' <<< "$out_bm") h1:$(mission_line h1 "$out_bm" | grep -oE '[0-9]+ intervention note' | grep -oE '^[0-9]+') h2:$(mission_line h2 "$out_bm" | grep -oE '[0-9]+ intervention note' | grep -oE '^[0-9]+')"

# The Check of the increment: two groupings of ONE population have to agree about the money. A
# view that summed a different set of rows would be a second instrument disagreeing with the first
# over one file — the divergence the kit_sha axis of this reader was rewritten to remove.
# Floor beside the verdict: a comparison of two zeros is green in every broken world, and the
# reader printing nothing at all is exactly one of them.
assert_eq "the money adds up the same however the rows are grouped" \
  "$(usd_cents "$out_here") over-zero" \
  "$(usd_cents "$out_bm") $([ "$(usd_cents "$out_here")" -gt 0 ] && echo over-zero || echo 'both sides are zero')"

# --- a recorded closure costs money, and BOTH groupings have to spend it -------------------------
# `cost_usd` was put on the close row so D12 (US$ per merged PR) could include it, and then neither
# view spent it: both drew their US$ from `comparable` session rows alone, so a mission with a US$2
# phase and a US$3 close reported US$ 2.00. Recorded and unspent is the same class as
# admitted-and-unnamed that $closes itself was born to close, one column over.
echo "== reader: closure money lands on the mission AND on the version =="
mkdir -p "$OUTSIDE/closemoney"
localize > "$OUTSIDE/closemoney/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"z1","invocation":"run","kit_sha":"zzz1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m40","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"z1s","rc":0,"dur_s":10,"cost_usd":2.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"close","run_id":"z1","invocation":"close","kit_sha":"zzz1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m40","issue":"SQ-40","session":"z2s","dur_s":30,"cost_usd":3.0,"turns":5,"cache_read":1,"harness":"2.1.263","rc":0,"verified":true}
EOF
out_cm="$( SDD_STATE_DIR="$OUTSIDE/closemoney" "$SDD" autonomy 2>&1 )"
out_cm_bm="$( SDD_STATE_DIR="$OUTSIDE/closemoney" "$SDD" autonomy --by-mission 2>&1 )"
# THE FLOOR: the close row has to be in the ledger at all, or both cells below read US$ 2.00 for
# the honest reason and the assertions pass over a world with no closure in it.
assert_eq "the fixture really does record a paid closure" "1" \
  "$(num_before "$out_cm" 'ticket closure\(s\)')"
# US$ 5.00 and not US$ 2.00: the session plus the closure, on BOTH keys.
assert_eq "the version line spends the closure money" "1" \
  "$(grep -c 'US\$ 5\.00' <<< "$out_cm")"
assert_eq "the mission line spends the same closure money" "1" \
  "$(grep -c 'US\$ 5\.00' <<< "$out_cm_bm")"
# The closure is money, never a graded phase: every OTHER cell on the line must be unmoved. Without
# this, folding the close row into $mgroups outright would satisfy the two assertions above and
# quietly turn a ticket closure into a session that advanced.
assert_eq "and it grades nothing — one session, one advanced, on both views" \
  "1 session(s) · 1 advanced|1 session(s) · 1 advanced" \
  "$(grep -oE '1 session\(s\) · 1 advanced' <<< "$out_cm" | head -1)|$(grep -oE '1 session\(s\) · 1 advanced' <<< "$out_cm_bm" | head -1)"

# The ASYMMETRIC case, and it is the one the remainder exists for: the two views group ONE
# population by different keys, so a closure can be attributable in one and orphaned in the other.
# Here the mission (m41) HAS a comparable session and the closure sha (qqq9999) has none — so
# --by-mission puts the money on the line while the table has to carry it as a remainder. If the
# remainder were missing, or double-counted, the two totals diverge: that is the whole invariant.
mkdir -p "$OUTSIDE/closeasym"
localize > "$OUTSIDE/closeasym/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-12T10:00:00-03:00","event":"session","run_id":"y1","invocation":"run","kit_sha":"yyy1111","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m41","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"y1s","rc":0,"dur_s":10,"cost_usd":2.0,"moved":true,"gate":"pass","gate_why":""}
{"v":1,"ts":"2026-09-12T10:05:00-03:00","event":"close","run_id":"y1","invocation":"close","kit_sha":"qqq9999","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m41","issue":"SQ-41","session":"y2s","dur_s":30,"cost_usd":4.0,"turns":5,"cache_read":1,"harness":"2.1.263","rc":0,"verified":true}
EOF
out_ca="$( SDD_STATE_DIR="$OUTSIDE/closeasym" "$SDD" autonomy 2>&1 )"
out_ca_bm="$( SDD_STATE_DIR="$OUTSIDE/closeasym" "$SDD" autonomy --by-mission 2>&1 )"
# The floor for THIS block: the two views really did attribute the row differently, or the equality
# below is two identical worlds agreeing and measures nothing.
assert_eq "the fixture really does split the two views: orphaned on the table, on the line by mission" \
  "table=1 bymission=0" \
  "table=$(grep -c 'on no line above' <<< "$out_ca") bymission=$(grep -c 'on no line above' <<< "$out_ca_bm")"
# The invariant itself, in integer cents for the locale reason usd_cents already documents.
assert_eq "the money adds up the same however the rows are grouped (a closure on neither key)" \
  "$(usd_cents "$out_ca") over-zero" \
  "$(usd_cents "$out_ca_bm") $([ "$(usd_cents "$out_ca")" -gt 0 ] && echo over-zero || echo 'both sides are zero')"
assert_bucket_sum "the buckets still sum to the header total (an orphaned closure)" "$out_ca"

# The fixture repo has to end clean — the two assertions at the bottom of this file say so, and
# these handoff directories are this block's own litter.
# A checkpoint straight out of the template owes ZERO interventions. The template ships one
# `- intervention:` line to show the FORM of the marker, and that stub used to be counted verbatim
# by the reader: every mission was born owing a phantom intervention to the very instrument that
# judges how much the human had to step in. Measured on 2026-08-25, on the M2 pilot — the executor
# deleted the line by hand and nothing checked that it had.
# The fixture is `cp` of the real template, never a hand-written imitation: an imitation would be
# written by whoever writes the fix, and would agree with the fix instead of measuring it.
# Its own ledger, never `tworepos`: the counts of that file sustain eight assertions above.
mkdir -p "$FIX/docs/handoffs/h3" "$OUTSIDE/bymission3"
cp "$ROOT/templates/checkpoint.md" "$FIX/docs/handoffs/h3/checkpoint.md"
{ ledger_row "$FIXROOT" h1; ledger_row "$FIXROOT" h2; ledger_row "$FIXROOT" h3; } \
  > "$OUTSIDE/bymission3/autonomy-log.jsonl"
out_bm3="$( SDD_STATE_DIR="$OUTSIDE/bymission3" "$SDD" autonomy --by-mission 2>&1 )"
# The presence term comes FIRST and as its own field: a reader that printed no h3 line at all would
# leave the count field empty, and "absent" is not "zero" — without the term, deleting the mission
# from the report would be one of the worlds this assertion calls green.
assert_eq "a checkpoint born verbatim from the template owes no intervention" \
  "1 h3:0" \
  "$(grep -cE '^  h3  ' <<< "$out_bm3") h3:$(mission_line h3 "$out_bm3" | grep -oE '[0-9]+ intervention note' | grep -oE '^[0-9]+')"


# --- the notes moved out of the checkpoint, and the reader has TWO worlds -----
# 20260904-a-dieta-de-contexto split the execution notes into a sibling file, and did NOT migrate
# missions in flight: the writer picks its target by the presence of that file, so on disk both
# layouts exist at once. A reader that knew only one of them would report zero interventions for
# half the missions — the silent kind of wrong, since this report already gives "absent" and "zero"
# different meanings. h1 and h2 above are the old world; these two are the new one.
#
# h5 is the same trap h3 catches, one file over: the notes TEMPLATE also ships an `- intervention:`
# stub to show the form of the marker, inside a blockquote so it cannot be counted. `cp` of the
# real template and never an imitation, for the reason written above h3.
mkdir -p "$FIX/docs/handoffs/h4" "$FIX/docs/handoffs/h5" "$OUTSIDE/bymission4"
printf '| ID | Incremento | Check | Status | Commit |\n' > "$FIX/docs/handoffs/h4/checkpoint.md"
cat > "$FIX/docs/handoffs/h4/checkpoint-notas.md" <<'EOF'
- intervention: the human redid the REVIEW phase by hand — REVIEW — US$ 12.40
- 2026-01-01 10:00 · `I1` · no intervention was needed here, and this line is prose
- intervention: the human fixed the branch by hand — PR
EOF
printf '| ID | Incremento | Check | Status | Commit |\n' > "$FIX/docs/handoffs/h5/checkpoint.md"
cp "$ROOT/templates/checkpoint-notas.md" "$FIX/docs/handoffs/h5/checkpoint-notas.md"
{ ledger_row "$FIXROOT" h4; ledger_row "$FIXROOT" h5; } > "$OUTSIDE/bymission4/autonomy-log.jsonl"
out_bm4="$( SDD_STATE_DIR="$OUTSIDE/bymission4" "$SDD" autonomy --by-mission 2>&1 )"
# Presence first, for the reason h3 gives: a reader that dropped the line entirely would leave the
# count empty, and empty is not zero.
assert_eq "the interventions are counted in the sibling notes file, and prose is still not a marker" \
  "1 h4:2" \
  "$(grep -cE '^  h4  ' <<< "$out_bm4") h4:$(mission_line h4 "$out_bm4" | grep -oE '[0-9]+ intervention note' | grep -oE '^[0-9]+')"
assert_eq "a notes file born verbatim from its template owes no intervention either" \
  "1 h5:0" \
  "$(grep -cE '^  h5  ' <<< "$out_bm4") h5:$(mission_line h5 "$out_bm4" | grep -oE '[0-9]+ intervention note' | grep -oE '^[0-9]+')"

rm -rf "$FIX/docs/handoffs/h1" "$FIX/docs/handoffs/h2" "$FIX/docs/handoffs/h3" \
       "$FIX/docs/handoffs/h4" "$FIX/docs/handoffs/h5"

# --- ...and the review loop is a cell of its own ----------------------------
# The metric of `20260901-o-revisor-so-acha`: what the REVIEW phase costs is not the REVIEW rows
# alone. Every EXEC session the review sends back — the `R<n>` increments a round writes — is part
# of the same loop, and summing only the REVIEW rows would report a cut that merely MOVED money
# into the phase next door. The EXEC sessions BEFORE the first round are the mission's own work
# and are not in it.
#
# DIFFERENTIAL, because one reading cannot tell "counts the loop" from "counts every EXEC": over
# the same four sessions, the honest cell reads 16.00 (REVIEW 10 + the EXEC after it 6), a reader
# that dropped the index filter reads 20.00 (the EXEC before it too), and one that summed
# everything after the round reads 18.00 (the DOCS row rides along). The twin without the round
# pins the other direction: no REVIEW row, no cell at all — a suffix printed unconditionally would
# be a "review loop" on a mission that never had one.
echo "== reader: --by-mission prints the review loop =="
mkdir -p "$OUTSIDE/reviewloop" "$OUTSIDE/reviewloop_norev"
localize > "$OUTSIDE/reviewloop/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-01T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"fffffff","kit_dirty":false,"project":"p1","repo":"/p1","mission":"rl1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":4.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-09-01T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"fffffff","kit_dirty":false,"project":"p1","repo":"/p1","mission":"rl1","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":10.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-09-01T10:02:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"fffffff","kit_dirty":false,"project":"p1","repo":"/p1","mission":"rl1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":6.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-09-01T10:03:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"fffffff","kit_dirty":false,"project":"p1","repo":"/p1","mission":"rl1","phase":"DOCS","step":"DOCS","agent":"sdd-docs","model":"opus","attempt":1,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":2.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
# The twin is DERIVED from the first file, never a second hand-written ledger: two hand-written
# fixtures drift, and the one that drifted would still be green.
grep -v '"phase":"REVIEW"' "$OUTSIDE/reviewloop/autonomy-log.jsonl" \
  > "$OUTSIDE/reviewloop_norev/autonomy-log.jsonl"
out_rl="$(  SDD_STATE_DIR="$OUTSIDE/reviewloop"       "$SDD" autonomy --by-mission 2>&1 )"
out_rl0="$( SDD_STATE_DIR="$OUTSIDE/reviewloop_norev" "$SDD" autonomy --by-mission 2>&1 )"
# `|| echo none` covers the whole pipeline, which is the point: "the cell is not there" is an
# ANSWER here, and the fallback has to name it instead of letting an empty field pass for it.
rl_cell() { mission_line rl1 "$1" | grep -oE 'review loop US\$ [0-9]+\.[0-9][0-9] \([0-9]+%\)' || echo none; }
# The presence term comes first, and for the reason the h3 assertion above states: a reader that
# printed no rl1 line at all would leave the cell field empty, and "absent" is not "none".
assert_eq "the review loop counts REVIEW and the EXEC sessions after it, never the EXEC before" \
  "1 review loop US\$ 16.00 (73%) 1 none" \
  "$(grep -cE '^  rl1  ' <<< "$out_rl") $(rl_cell "$out_rl") $(grep -cE '^  rl1  ' <<< "$out_rl0") $(rl_cell "$out_rl0")"

# The zero guard of that cell, measured (issue #110). A mission whose every session cost null sums
# to 0 — a session that died before its `result` writes `cost_usd: null` — and `$loop * 100 / $whole`
# is then a division by zero that jq dies of, taking the whole --by-mission with it. The
# `$whole > 0` guard was right and unmeasured: loosened to `>= 0`, every sensor stayed green. The
# third twin is the first file with every cost nulled, DERIVED like the second, and the count of
# nulled rows is the floor that proves the derivation landed.
mkdir -p "$OUTSIDE/reviewloop_null"
sed -E 's/"cost_usd":[0-9.]+/"cost_usd":null/' "$OUTSIDE/reviewloop/autonomy-log.jsonl" \
  > "$OUTSIDE/reviewloop_null/autonomy-log.jsonl"
rc_rlnull=0
out_rlnull="$( SDD_STATE_DIR="$OUTSIDE/reviewloop_null" "$SDD" autonomy --by-mission 2>&1 )" || rc_rlnull=$?
rl_cell_any() { mission_line rl1 "$1" | grep -oE 'review loop US\$ [0-9]+\.[0-9][0-9]( \([0-9]+%\))?' || echo none; }
assert_eq "a review loop whose sessions all cost null prints the cell with no percentage, and does not abort" \
  "rc 0 · 4 nulled · review loop US\$ 0.00" \
  "rc $rc_rlnull · $(grep -c '"cost_usd":null' "$OUTSIDE/reviewloop_null/autonomy-log.jsonl") nulled · $(rl_cell_any "$out_rlnull")"

# --- launches and reopenings: the intervention count comes from the ledger, not from prose --------
# D16 read the D12 count off `- intervention:` notes, and the notes were never written: the
# mission with three launches (SQ-111, 2026-08-27) had zero. `run_id` is on every row of every
# repo, so the count is distinct run_id per mission — the FACT, never `launches - 1` ("interventions
# = launches - 1" is the reading, written in CONTEXT.md; a `- 1` here would print 0 on a mission
# abandoned after its first launch, which is an intervention).
echo "== reader: --by-mission counts launches =="
mkdir -p "$OUTSIDE/launches"
localize > "$OUTSIDE/launches/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":2,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:02:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":3,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:03:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:04:00-03:00","event":"session","run_id":"r3","invocation":"retry","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:05:00-03:00","event":"session","run_id":"r4","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s6","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
out_l="$( SDD_STATE_DIR="$OUTSIDE/launches" "$SDD" autonomy --by-mission 2>&1 )"
# cell_of <mission> <output> <cell-word>  -> the integer in front of that cell word, or "".
# The writer is mission_line (a grep over a herestring); the readers consume all of its output, so
# nothing on the reading end exits early — the SIGPIPE trap this repo warns about needs a reader
# that quits, and -o never does.
cell_of() { mission_line "$1" "$2" | grep -oE "[0-9]+ $3" | grep -oE '^[0-9]+'; }
assert_eq "launches count distinct run_id per mission: three rows of one run are one launch" \
  "m1:1 m2:2 m3:1" \
  "m1:$(cell_of m1 "$out_l" 'launch') m2:$(cell_of m2 "$out_l" 'launch') m3:$(cell_of m3 "$out_l" 'launch')"

# reopened: a session in a phase BELOW one whose gate had already PASSED, in $PHASES order. NOT
# "the phase index went down" — that counts the designed loop (QA fails, opens a fix increment,
# EXEC runs it), which frete-cif-fob did three times with QA REFUSED, all of it the pipeline
# working. The pair below is identical but for the gate of the QA row, so only the gate can
# separate 1 from 0. The KAIZEN row after PR sits outside $PHASES: null index, counted on neither
# side — jq orders null below every number, so with the null guard gone the pass twin reads 2.
echo "== reader: --by-mission counts reopenings by the gate, not by the direction =="
mkdir -p "$OUTSIDE/reopen_pass" "$OUTSIDE/reopen_fail"
localize > "$OUTSIDE/reopen_pass/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"the QA row"}
{"v":1,"ts":"2026-08-15T10:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:03:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"s4","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:04:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"KAIZEN","step":"KAIZEN","agent":"sdd-kaizen","model":"opus","attempt":1,"auto_retry":false,"session":"s5","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
sed 's|"gate":"pass","gate_why":"the QA row"|"gate":"fail","gate_why":"the QA row"|' \
  "$OUTSIDE/reopen_pass/autonomy-log.jsonl" > "$OUTSIDE/reopen_fail/autonomy-log.jsonl"
# The twin has to differ, or the differential below compares a file with itself.
assert_eq "the twin differs from its pair on exactly one row" "1" \
  "$(diff "$OUTSIDE/reopen_pass/autonomy-log.jsonl" "$OUTSIDE/reopen_fail/autonomy-log.jsonl" | grep -c '^<')"
out_rp="$( SDD_STATE_DIR="$OUTSIDE/reopen_pass" "$SDD" autonomy --by-mission 2>&1 )"
out_rf="$( SDD_STATE_DIR="$OUTSIDE/reopen_fail" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "EXEC after a PASSED QA is a reopening; EXEC after a FAILED QA is the loop working" \
  "pass:1 fail:0" "pass:$(cell_of m1 "$out_rp" 'reopened') fail:$(cell_of m1 "$out_rf" 'reopened')"

# The population. session(s), the outcomes and US$ are drawn over the COMPARABLE sessions — that is
# the sum this file closes against the version table. launches and reopened are drawn over EVERY
# local session of the mission: a launch that landed on a dirty kit was a launch, and on SQ-111 the
# post-PR QA row — the reopening that motivated the field — carries kit_dirty:true, so over the
# comparable rows alone reopened read 0 exactly where it mattered. This fixture mirrors SQ-111
# exactly: EXEC passes, PR passes (both comparable, clean kit), then QA runs AGAIN on a DIRTY kit
# and also passes — a phase index below PR, which had already passed, which is exactly what
# `reopened` exists to count, and the row `reopened` needs is the one row `comparable` refuses.
# When the two populations differ the accounting paragraph says so, once. Differential: the same
# mission with the dirty row removed reads one launch and zero reopened, and the sentence is gone.
echo "== reader: --by-mission draws launches and reopened over every session of the mission =="
mkdir -p "$OUTSIDE/population" "$OUTSIDE/populationclean"
localize > "$OUTSIDE/population/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-15T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:00:30-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"s1b","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-15T10:01:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":true,"project":"p1","repo":"/p1","mission":"m1","phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
grep -v '"kit_dirty":true' "$OUTSIDE/population/autonomy-log.jsonl" > "$OUTSIDE/populationclean/autonomy-log.jsonl"
out_pop="$(  SDD_STATE_DIR="$OUTSIDE/population"      "$SDD" autonomy --by-mission 2>&1 )"
out_popc="$( SDD_STATE_DIR="$OUTSIDE/populationclean" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "two comparable sessions, two launches, one reopened: the dirty QA below a passed PR reopens" \
  "2 2 1" \
  "$(cell_of m1 "$out_pop" 'session') $(cell_of m1 "$out_pop" 'launch') $(cell_of m1 "$out_pop" 'reopened')"
assert_eq "and the accounting paragraph names the population difference, once" "1" \
  "$(grep -c '(launches, reopened and the review loop are counted over every session of the mission, 1 of them non-comparable)' <<< "$out_pop")"
assert_eq "without the dirty row: one launch, no reopening, and the sentence is gone" "1 0 0" \
  "$(cell_of m1 "$out_popc" 'launch') $(cell_of m1 "$out_popc" 'reopened') $(grep -c 'counted over every session' <<< "$out_popc")"
assert_bucket_sum "the four buckets still sum to the header total (--by-mission, a dirty launch)" "$out_pop"

# --- one population decision, two defects: the closure and the loop frontier -------------------
# Both halves were TODO items of the same shape — a cell drawn over a population narrower than the
# fact it names — and one decision closes them: the mission HISTORY is every local row of the
# mission, comparable or not, session or recorded closure.
#
# (a) `reopened` was blind to the closure. It reads "a phase whose gate had already PASSED", and
# since 2026-08-31 a gate can pass WITHOUT buying a session: `gate_pass_rows` writes an
# `event: "gate_pass"` row when the pipeline moves on for free. Over `is_session` alone that
# closure is invisible, so the same pipeline history answered 0 or 1 depending on whether the phase
# had COST MONEY. The pair below is exactly that: the same five phases, the two closures recorded
# once as free rows and once as paid sessions.
#
# WITNESS, because the property is universal and one fixture walks one regime: the closure ledger
# carries TWO reopenings, not one. A reader that entered the branch once by accident reads 1; only
# a reader that carries `maxpass` across both closures reads 2.
echo "== reader: --by-mission sees a closure as a pass, whether or not it cost money =="
mkdir -p "$OUTSIDE/reopen_free" "$OUTSIDE/reopen_paid"
localize > "$OUTSIDE/reopen_free/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-05T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-09-05T10:01:00-03:00","event":"gate_pass","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"QA"}
{"v":1,"ts":"2026-09-05T10:02:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-09-05T10:03:00-03:00","event":"gate_pass","run_id":"r2","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"PR"}
{"v":1,"ts":"2026-09-05T10:04:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
# The twin is DERIVED, never hand-written twice: the two free closures become paid sessions of the
# same phase and the same order. Only the EVENT of those two rows differs between the files.
# `localize` rewrites the repo field, so the sed anchors on the EVENT and the PHASE alone — a
# pattern carrying the literal `/p1` matched nothing and left two identical files, which is why
# the floor assertion below counts the rows it expects to have changed.
sed -e 's|"event":"gate_pass"\(.*\)"phase":"QA"|"event":"session"\1"phase":"QA","step":"QA:close","agent":"sdd-qa","model":"opus","attempt":1,"auto_retry":false,"session":"p1s","rc":0,"dur_s":10,"cost_usd":0.0,"moved":true,"gate":"pass","gate_why":"x"|' \
    -e 's|"event":"gate_pass"\(.*\)"phase":"PR"|"event":"session"\1"phase":"PR","step":"PR","agent":"sdd-publisher","model":"sonnet","attempt":1,"auto_retry":false,"session":"p2s","rc":0,"dur_s":10,"cost_usd":0.0,"moved":true,"gate":"pass","gate_why":"x"|' \
    "$OUTSIDE/reopen_free/autonomy-log.jsonl" > "$OUTSIDE/reopen_paid/autonomy-log.jsonl"
# The twin has to DIFFER, and on exactly the two rows the argument is about — a sed whose pattern
# stopped matching would leave two identical files and the differential would compare a file
# with itself, green and empty.
assert_eq "the paid twin differs from the free one on exactly the two closure rows" "2 0 2" \
  "$(diff "$OUTSIDE/reopen_free/autonomy-log.jsonl" "$OUTSIDE/reopen_paid/autonomy-log.jsonl" | grep -c '^<') $(grep -c '"event":"gate_pass"' "$OUTSIDE/reopen_paid/autonomy-log.jsonl") $(grep -c '"event":"gate_pass"' "$OUTSIDE/reopen_free/autonomy-log.jsonl")"
out_rfree="$( SDD_STATE_DIR="$OUTSIDE/reopen_free" "$SDD" autonomy --by-mission 2>&1 )"
out_rpaid="$( SDD_STATE_DIR="$OUTSIDE/reopen_paid" "$SDD" autonomy --by-mission 2>&1 )"
assert_eq "reopened reads the same history whether the closure was free or paid, and counts BOTH" \
  "free:2 paid:2" \
  "free:$(cell_of m1 "$out_rfree" 'reopened') paid:$(cell_of m1 "$out_rpaid" 'reopened')"
# The other half of the population promise: admitting the closure into the reopened history must
# NOT move `session(s)`, the outcomes or US$, which are the comparable sum this file closes against
# the version table — and must not move `launch(es)` either, which is distinct run_id over sessions.
assert_eq "and the comparable cells do not move: three sessions, US\$ 3.00, three launches" "1" \
  "$(grep -cE '^  m1  3 session\(s\) · 3 advanced · 0 churned · 0 idle · 3 launch\(es\) · 2 reopened · US\$ 3\.00$' <<< "$out_rfree")"
assert_bucket_sum "the four buckets still sum to the header total (a free closure in the history)" "$out_rfree"

# (b) the review loop FRONTIER was computed over the comparable subset, so a non-comparable round
# hid the EXEC sessions that round itself had sent back — and in the limit the cell VANISHED from a
# mission that had laced. It is the metric the janela-4 verdict quotes (52%, 23%, 66%), so it
# sub-reported exactly what it exists to count. Same decision as (a): the frontier and the loop are
# drawn over every local session of the mission, and so is the percentage denominator — a numerator
# over one population and a denominator over another is how a cell reads 160%.
#
# DIFFERENTIAL, and the strongest shape available here: the SAME three sessions, once with the
# REVIEW row clean and once with it dirty. The cell has to be identical — a round that landed on a
# dirty kit was still a round.
echo "== reader: --by-mission draws the review loop over every session of the mission =="
mkdir -p "$OUTSIDE/loopclean" "$OUTSIDE/loopdirty"
localize > "$OUTSIDE/loopclean/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-05T11:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":4.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-09-05T11:01:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"REVIEW","step":"REVIEW","agent":"sdd-reviewer","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":10.0,"moved":true,"gate":"fail","gate_why":"x"}
{"v":1,"ts":"2026-09-05T11:02:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"eeeeeee","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":6.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
sed '/"phase":"REVIEW"/s|"kit_dirty":false|"kit_dirty":true|' \
  "$OUTSIDE/loopclean/autonomy-log.jsonl" > "$OUTSIDE/loopdirty/autonomy-log.jsonl"
assert_eq "the dirty twin differs from the clean one on exactly the REVIEW row" "1 1" \
  "$(diff "$OUTSIDE/loopclean/autonomy-log.jsonl" "$OUTSIDE/loopdirty/autonomy-log.jsonl" | grep -c '^<') $(grep -c '"kit_dirty":true' "$OUTSIDE/loopdirty/autonomy-log.jsonl")"
out_lc="$( SDD_STATE_DIR="$OUTSIDE/loopclean" "$SDD" autonomy --by-mission 2>&1 )"
out_ld="$( SDD_STATE_DIR="$OUTSIDE/loopdirty" "$SDD" autonomy --by-mission 2>&1 )"
# rl_cell above is bound to the rl1 fixture; this one takes the mission, same shape and same
# `|| echo none` covering the whole pipeline — "the cell is not there" is an ANSWER below.
loop_cell() { mission_line "$1" "$2" | grep -oE 'review loop US\$ [0-9]+\.[0-9][0-9] \([0-9]+%\)' || echo none; }
assert_eq "the review loop cell is the same whether the round was comparable or not" \
  "clean:review loop US\$ 16.00 (80%) dirty:review loop US\$ 16.00 (80%)" \
  "clean:$(loop_cell m1 "$out_lc") dirty:$(loop_cell m1 "$out_ld")"
# And the cell does not VANISH: with the frontier over the comparable subset alone the dirty
# ledger had no REVIEW row to index, so `$fr` was null and the whole suffix went missing — the
# limit case the TODO item named. `none` is what rl_cell answers then, and it must not appear.
assert_eq "a mission that laced on a dirty kit still prints the cell" "1 0" \
  "$(grep -cE '^  m1  ' <<< "$out_ld") $(loop_cell m1 "$out_ld" | grep -c '^none$')"

# --- the narrative cell, and the `?` that is gone --------------------------------------------------
# The official count is `launch(es)`, on every line. The `- intervention:` notes stay as what the
# human DID, printed as `intervention note(s)` when the checkpoint is on disk and not printed at all
# when it is not: `?` existed so that no false zero reached the official number, and the official
# number no longer comes from the file. Measured on the real ledger: the three missions of the
# pilot carried 0, 1 and 0 notes — the mission with three launches had none.
echo "== reader: --by-mission prints the notes as narrative, and never a ? =="
out_all_bm="$( SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" autonomy --all-repos --by-mission 2>&1 )"
assert_eq "no mission line carries a ? any more, this repo or another" "0 0" \
  "$(grep -c '? intervention' <<< "$out_bm") $(grep -c '? intervention' <<< "$out_all_bm")"
assert_eq "the notes print under the name that says what they are" "1" \
  "$(mission_line h1 "$out_bm" | grep -c '2 intervention note(s)')"
# The `launches` fixture has no docs/handoffs/m1 in $FIX at all: the cell is absent and the line
# still exists — absent is not zero, and the line has to be there for absent to mean anything.
assert_eq "with no checkpoint on disk the cell does not exist, and the line still does" "1 0" \
  "$(grep -cE '^  m1  ' <<< "$out_l") $(mission_line m1 "$out_l" | grep -c 'intervention')"
# The whole line once, in its final shape, every cell in order — so no reordering passes.
assert_eq "the mission line, cell by cell" "1" \
  "$(grep -cE '^  m1  3 session\(s\) · 1 advanced · 2 churned · 0 idle · 1 launch\(es\) · 0 reopened · US\$ 3\.00$' <<< "$out_l")"
# A foreign mission that shares a SLUG with a mission of this repo must not borrow its notes: the
# map of counts is keyed by slug alone (it is built from this repo rows), so the guard on the cell
# is the row repo. Two missions named h1 — ours, with a checkpoint on disk, and theirs — read
# together under --all-repos: both lines print (2), ours carries the cell (1), theirs does not (0).
# Without the guard the third number is 1: the same slug, our notes, their line.
mkdir -p "$OUTSIDE/noteclash" "$FIX/docs/handoffs/h1"
printf -- '- intervention: ours\n' > "$FIX/docs/handoffs/h1/checkpoint.md"
{ ledger_row "$FIXROOT" h1; ledger_row "$OTHER" h1; } > "$OUTSIDE/noteclash/autonomy-log.jsonl"
out_clash="$( SDD_STATE_DIR="$OUTSIDE/noteclash" "$SDD" autonomy --all-repos --by-mission 2>&1 )"
assert_eq "a mission of another repo never borrows the notes of a same-slug mission of this one" "2 1 0" \
  "$(grep -cE '^  [^ ]+/h1  ' <<< "$out_clash") $(grep -E '^  [^ ]+/h1  ' <<< "$out_clash" | grep -vE '^  otherrepo/' | grep -c 'intervention note') $(grep -E '^  otherrepo/h1  ' <<< "$out_clash" | grep -c 'intervention note')"
rm -rf "$FIX/docs/handoffs/h1"

# The header has to name the SCOPE it actually read. Under the flag the rows below come from every
# project on the machine, and a header still ending in one repo path reads as a claim ABOUT that
# repo — the same misattribution the filter was added to remove, now printed by the reader itself.
# Both halves are asserted: the right text present AND the other repo path absent, because a header
# that carried both would satisfy either half alone.
# ⚠️ NOT prefixed `all-repos` — the checkpoint Check for I3 counts `^  ok    all-repos` and demands
# exactly two. A new clause that needs a probe takes a new name, never a counted prefix.
assert_eq "scope header: it names the scope it read, never the one repo path it did not confine itself to" \
  "1 0" \
  "$( printf '%s %s' "$(grep -c 'all repos (--all-repos)' <<< "$out_all")" \
                     "$(grep -c "row(s) · $FIXROOT\$" <<< "$out_all")" )"
# And the control: WITHOUT the flag the header does end in this repo path, so the assertion above
# is about the flag and not about a header that never names a repo at all.
assert_eq "and without it the header does name this repo — the scope line is not merely blank" "1" \
  "$(grep -c "row(s) · $FIXROOT\$" <<< "$out_here")"

# `sdd help` advertises the flag; the parsers accept one. Nothing tied the two together, so a typo
# in either was green in both sensors — measured, `--allrepos` in the help text passed everything.
# The flag token is READ OUT of the help output and handed to both parsers, so the two can only
# agree by really agreeing. A parser that does not know it dies naming it (`unknown … option`).
HELPFLAG="$( "$SDD" help 2>&1 | sed -n 's/^  \(--[a-z][a-z-]*\) *read the WHOLE ledger.*/\1/p' | head -1 )"
assert_eq "the ledger flag the help advertises is one the help itself states — and not empty" "yes" \
  "$( case "${HELPFLAG:-}" in --?*) echo yes ;; *) echo "no:${HELPFLAG:-<empty>}" ;; esac )"
# ⚠️ ACCEPTANCE is read as rc 0, never as the absence of the word "unknown", and the near-miss is
# half the assertion. Both were measured on the previous spelling of this pair, which read
# `grep -c 'unknown'` on each parser: (a) replacing both `*) die "unknown … option"` arms with
# `*) : ;;` left it GREEN — a parser that accepts everything says "unknown" about nothing, so the
# typo in the help text this pair exists to catch sailed through the very assertion aimed at it;
# (b) making the `--all-repos)` arm die with a different sentence also left it green, while the
# command rejected the flag the help advertises. The word was the death's WORDING, not the answer.
# rc 0 on the advertised token says accepted; rc non-zero on `<token>x` says the arm matches the
# token and not a prefix of it, which is what kills the accept-everything degrade.
parser_rc() {  # parser_rc <args…> -> the rc of the runner, run against the two-repo fixture
  ( SDD_STATE_DIR="$OUTSIDE/tworepos" "$SDD" "$@" >/dev/null 2>&1 ); printf '%s' "$?"
}
assert_eq "BOTH parsers accept the very token the help prints, and BOTH reject a near-miss of it" \
  "0 0 reject reject" \
  "$( printf '%s %s %s %s' \
       "$(parser_rc autonomy "${HELPFLAG:-–none}")" \
       "$(parser_rc kaizen --series "${HELPFLAG:-–none}")" \
       "$( [ "$(parser_rc autonomy "${HELPFLAG:-–none}x")" != 0 ] && echo reject || echo accept )" \
       "$( [ "$(parser_rc kaizen --series "${HELPFLAG:-–none}x")" != 0 ] && echo reject || echo accept )" )"

# --- ...and one mission is one mission in BOTH readers -----------------------
# The comment on `def mission_key` in bin/sdd promises that this file compares the two readers to
# each other so neither can be "improved" alone. It did not: nothing here mentioned mission_key,
# and the catalogue's mutant rewrites both spellings at once (`/g` on purpose), so not even it
# would see them diverge. A comment promising a sensor that does not exist is the same debt this
# mission removed three times over, so the sensor is written rather than the comment deleted.
#
# TWO clauses, because either alone fails open. The pair compared to EACH OTHER catches a fork (one
# reader taught the repo, the other left on the slug); the absolute `2` catches both being wrong
# TOGETHER, which is exactly the shape of the catalogue mutant. The fixture is the collision that
# made this real: `cmd_kaizen` mints `$(date +%Y%m%d)-kaizen`, so two projects judged on the same
# day carry the identical slug, and under --all-repos their rows land in one reading.
mkdir -p "$OUTSIDE/slugclash"
{ ledger_row "$FIXROOT" 20260817-kaizen; ledger_row "$OTHER" 20260817-kaizen; } \
  > "$OUTSIDE/slugclash/autonomy-log.jsonl"
assert_eq "mission identity: two projects sharing one dated slug are two missions in both readers" \
  "2 2" \
  "$( h="$( SDD_STATE_DIR="$OUTSIDE/slugclash" "$SDD" autonomy --all-repos 2>&1 \
              | sed -n 's/^  ccccccc  .* · \([0-9][0-9]*\) mission(s) · .*/\1/p' )"
      j="$( SDD_STATE_DIR="$OUTSIDE/slugclash" "$SDD" kaizen --series --all-repos 2>/dev/null \
              | jq -r '.latest.missions' )"
      printf '%s %s' "${h:-<empty>}" "${j:-<empty>}" )"

# --- ...and the historical path's memory is per repo too -----------------------------------------
# historic_progress keys its memory of the total done on `[repo, mission]` for the same collision:
# without the repo half, under --all-repos the second repo's FIRST row is measured against the
# first repo's memory — `3 of 4` there, `3 of 4` here reads 4 - 1 = 3 before and 3 after — and a
# session that advanced reads churn (issue #149). Both readers, since they splice one definition,
# plus the disclosure sentence as the witness that the dated path reached both rows at all.
hist_row() {   # hist_row <repo> <session> — an EXEC row older than the pending fields, `3 of 4`
  jq -cn --arg repo "$1" --arg s "$2" \
    '{v:1, ts:"2026-08-29T14:00:00-03:00", event:"session", run_id:"r", invocation:"run",
      kit_sha:"ddd1616", kit_dirty:false, project:"p", repo:$repo, mission:"m16",
      phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
      auto_retry:false, session:$s, rc:0, dur_s:10, cost_usd:1.0, moved:true,
      gate:"fail", gate_why:"3 of 4 increment(s) still to execute"}'
}
mkdir -p "$OUTSIDE/histrepos"
{ hist_row "$FIXROOT" q1; hist_row "$OTHER" q2; } > "$OUTSIDE/histrepos/autonomy-log.jsonl"
assert_eq "the historical memory of one repo never measures a row of another" "2 2 1" \
  "$( h="$( SDD_STATE_DIR="$OUTSIDE/histrepos" "$SDD" autonomy --all-repos 2>&1 )"
      n="$( sed -n 's/^  ddd1616  .* · \([0-9][0-9]*\) advanced · .*/\1/p' <<< "$h" )"
      j="$( SDD_STATE_DIR="$OUTSIDE/histrepos" "$SDD" kaizen --series --all-repos 2>/dev/null \
              | jq -r '.latest.outcomes.advanced' )"
      printf '%s %s %s' "${n:-<empty>}" "${j:-<empty>}" \
        "$(grep -c '(2 EXEC row(s) older than the pending fields read their progress from gate_why)' <<< "$h")" )"

# --- ...and a worktree of one repo is still that repo ------------------------
# `git rev-parse --show-toplevel` answers per WORKTREE, so a mission run from `git worktree add`
# stamped a `repo` path the main checkout had never heard of. The row was born in the same repo
# and the reader called it foreign: the series went empty in the very workflow this kit tells you
# to use for isolation (superpowers:using-git-worktrees, and the multi-mission item in TODO.md).
#
# The rows here are written by the REAL writer, not by hand: what is under test is that the writer
# and the readers resolve ONE identity, and a hand-written `repo` field would just be this test
# agreeing with itself about the formula. The `blocked` increment reaches the writer with rc 3
# before any session opens — no token, same door the fixture at the top of this file uses.
#
# DIFFERENTIAL, and ASYMMETRIC on purpose: ONE row born in the main checkout, TWO born in the
# worktree, into ONE ledger. Broken, the two readings are 1-own/2-foreign and 2-own/1-foreign —
# they DISAGREE, and no swap of the two sides makes them match. Fixed, both read 3-own/0-foreign.
# A reader that refused everything would read 0/3 on both sides and agree — which is why the
# absolute assertion sits next to the differential one and neither is enough alone.
echo "== reader: a worktree is not another repo =="
WTMAIN="$OUTSIDE/wtrepo"
WTLINK="$OUTSIDE/wtlinked"
WTSTATE="$OUTSIDE/wtledger"
mkdir -p "$WTMAIN" "$WTSTATE"
(
  cd "$WTMAIN" || exit 1
  git init -q -b main
  git config user.email "fixture@example.com"
  git config user.name "Fixture"
  mkdir -p .sdd "docs/handoffs/$MISSION"
  printf '.sdd/logs/\n' > .gitignore
  cat > .sdd/config.sh <<'CFG'
PROJECT_NAME="wtfixture"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
CFG
  cat > "docs/handoffs/$MISSION/00-missao.md" <<'MIS'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
MIS
  : > "docs/handoffs/$MISSION/01-plano.md"
  cat > "docs/handoffs/$MISSION/checkpoint.md" <<'CPT'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | blocked | — |
CPT
  git add -A && git commit -qm "init"
  git worktree add "$WTLINK" -b wtprobe
  # Each checkout's mission names the branch that checkout stands on — the one value on which
  # ensure_mission_branch does nothing. `branch: main` in the worktree would ask git to check out a
  # branch the main checkout already holds.
  cd "$WTLINK" || exit 1
  sed -i 's/^branch: main$/branch: wtprobe/' "docs/handoffs/$MISSION/00-missao.md"
  git commit -qam "the worktree's mission names its own branch"
) >/dev/null 2>&1

( cd "$WTMAIN" && SDD_STATE_DIR="$WTSTATE" "$SDD" run "$MISSION" ) >/dev/null 2>&1
( cd "$WTLINK" && SDD_STATE_DIR="$WTSTATE" "$SDD" run "$MISSION" ) >/dev/null 2>&1
( cd "$WTLINK" && SDD_STATE_DIR="$WTSTATE" "$SDD" run "$MISSION" ) >/dev/null 2>&1

# Floor, and NOT named `worktree…`: the checkpoint's Check counts `^  ok    worktree` and expects
# exactly two. Without this line a fixture that silently wrote nothing would leave both assertions
# below reading "0 0" on each side — absolutely equal, and absolutely vacuous.
assert_eq "the worktree probe reached the real writer from both checkouts" "3" \
  "$( [ -f "$WTSTATE/autonomy-log.jsonl" ] && grep -c . "$WTSTATE/autonomy-log.jsonl" || echo 0 )"

# "<own rows> <foreign rows>", read by the human's table from the checkout given.
wt_summary() {
  local o m; o="$( cd "$1" && SDD_STATE_DIR="$WTSTATE" "$SDD" autonomy 2>&1 )"
  m="$(num_before "$o" 'row\(s\) ·')"
  printf '%s %s' "${m:-0}" "$(foreign_of "$o")"
}
assert_eq "worktree: a row born in a worktree is local in the main checkout, and none is foreign" \
  "3 0" "$(wt_summary "$WTMAIN")"
assert_eq "worktree: and the two checkouts read one ledger identically — same rows, same buckets" \
  "$(wt_summary "$WTMAIN")" "$(wt_summary "$WTLINK")"

# --- ...but two repositories are never ONE ------------------------------------
# The fix above resolves the identity from the shared `.git`, and its FIRST spelling took the
# PARENT of that path — which merged distinct repositories in two shapes, both SILENTLY. In a
# SUBMODULE the common dir is `/parent/.git/modules/<name>`, so the parent is `/parent/.git/modules`
# for every submodule of that parent. In a BARE repo it is `.`, so the parent is whatever directory
# happens to hold the repo, shared with every bare repo beside it. Writer and readers then agree on
# the merged string, so nothing is excluded and `other_repo` stays 0: exactly the contamination
# d99a7fc closed, arriving through another door, and with no line of output admitting it.
# `--show-toplevel` answered both of these correctly and only worktrees wrong, so a fix for
# worktrees that lost them was a regression the pair above could not see.
#
# The identity is read back FROM THE RUNNER and never composed here: the fourth "no data" voice
# names the repo it resolved, so every comparison below is between things the command itself said.
# A probe that rebuilt the path from its own idea of the formula would agree with itself in every
# shape, which is how a green suite confirms an assumption instead of measuring it.
#
# The submodule shape comes from `git init --separate-git-dir`, which writes the very same `.git`
# FILE a submodule carries (`gitdir: /parent/.git/modules/<name>`) with no `submodule add` and no
# file-protocol config a modern git would demand for it.
echo "== reader: two repositories are never one =="
IDROOT="$OUTSIDE/identity"
IDSTATE="$OUTSIDE/identityledger"
mkdir -p "$IDROOT/parent/.git/modules" "$IDSTATE"
(
  git init -q "$IDROOT/parent"
  git init -q --separate-git-dir="$IDROOT/parent/.git/modules/suba" "$IDROOT/suba"
  git init -q --separate-git-dir="$IDROOT/parent/.git/modules/subb" "$IDROOT/subb"
  git init -q --bare "$IDROOT/bare1.git"
  git init -q --bare "$IDROOT/bare2.git"
  git init -q "$IDROOT/plain"
  mkdir -p "$IDROOT/hidden"
  git init -q --bare "$IDROOT/hidden/.git"
  # ...and a linked worktree OF that same bare repo, which is the shape that split its identity in
  # two: `rev-parse --is-bare-repository` answers about the ENTRY POINT, so the bare repo read from
  # itself said `true` and read from this worktree said `false`, and the cosmetic `/.git` strip fired
  # on one reading only. `worktree add` needs a commit and a bare repo has no index to make one
  # with, so it is minted with plumbing straight into the bare repo — no second checkout, no push.
  # The identity is passed explicitly: a machine with no `user.email` would otherwise fail HERE, and
  # a fixture that failed to build is caught by the floor below rather than read as a passing rule.
  GIT_AUTHOR_NAME=sdd GIT_AUTHOR_EMAIL=sdd@invalid \
  GIT_COMMITTER_NAME=sdd GIT_COMMITTER_EMAIL=sdd@invalid \
    git -C "$IDROOT/hidden/.git" commit-tree \
      "$( git -C "$IDROOT/hidden/.git" hash-object -w -t tree /dev/null )" -m seed \
    > "$IDROOT/hidden-seed"
  git -C "$IDROOT/hidden/.git" branch -f main "$(cat "$IDROOT/hidden-seed")"
  git -C "$IDROOT/hidden/.git" worktree add -q "$IDROOT/hiddenwt" main
) >/dev/null 2>&1
ln -sfn "$IDROOT/plain" "$IDROOT/plain-link"

# One row from a repo that is none of these, so every reading below has rows to REJECT and reaches
# the voice that names the identity it resolved. Over an empty file the first voice fires instead
# and names nothing, and every comparison here would be "" against "" — equal, and vacuous.
ledger_row "/elsewhere/notmine" x1 > "$IDSTATE/autonomy-log.jsonl"
id_of() { ( cd "$1" && SDD_STATE_DIR="$IDSTATE" "$SDD" autonomy 2>&1 ) \
            | sed -n 's/.*no data for \([^:]*\):.*/\1/p'; }

# Floor against exactly that vacuity: a fixture that failed to build resolves nothing, and "" is
# equal to "" in every pair below. Deliberately NOT named `identity…`, so it cannot be mistaken for
# one of the properties — it only says the instrument is plugged in.
assert_eq "the identity probe resolved a repo from all five shapes through the runner own voice" "5" \
  "$( n=0; for p in suba subb bare1.git bare2.git plain; do
        if [ -n "$(id_of "$IDROOT/$p")" ]; then n=$((n + 1)); fi
      done; echo "$n" )"

assert_eq "identity: two sibling submodules are two repos, never the modules dir that holds both" \
  "differ" \
  "$( if [ "$(id_of "$IDROOT/suba")" != "$(id_of "$IDROOT/subb")" ]
      then echo differ; else echo "same:$(id_of "$IDROOT/suba")"; fi )"
assert_eq "identity: two sibling bare repos are two repos, never the directory that merely holds them" \
  "differ" \
  "$( if [ "$(id_of "$IDROOT/bare1.git")" != "$(id_of "$IDROOT/bare2.git")" ]
      then echo differ; else echo "same:$(id_of "$IDROOT/bare1.git")"; fi )"
# The `pwd -P` half of the fix, which the worktree pair above never exercises: TMPDIR may itself be
# a symlink (the comment at the top of this file already says so), and one repo reached by two
# paths read as two repos is the same "series went empty" the worktree case was about.
assert_eq "identity: a checkout reached through a symlink is the SAME repo, not a second one" \
  "$(id_of "$IDROOT/plain")" "$(id_of "$IDROOT/plain-link")"
# The `/repo/.git` -> `/repo` step is COSMETIC and must not fire on a repository that IS a
# directory called `.git` — a bare repo there is the repo itself, and stripping the last component
# would name the directory that merely contains it, which is not a repo at all. That was the second
# half of the bare-repo defect: an identity that is non-empty and wrong silences the honest
# "not inside a git repository" warning and returns an empty series with nothing explaining it.
# Asserted as the PROPERTY (the last component survived) and not against a composed path: TMPDIR
# may be a symlink, so a literal expectation would be comparing a logical path against a resolved
# one and could go red for the normalization instead of for the rule.
assert_eq "identity: a bare repo that lives in a dir named .git is itself, not the dir above it" \
  "yes" \
  "$( id="$(id_of "$IDROOT/hidden/.git")"
      case "$id" in */hidden/.git) echo yes ;; *) echo "no:${id:-<empty>}" ;; esac )"
# ...and the OTHER entry point into that same repository has to agree, which is the half the rule
# above cannot state about itself. `--is-bare-repository` is a property of the entry point, not of
# the repository: it said `true` from the bare repo and `false` from this worktree of it, the strip
# fired on the second reading only, and one repository answered `/x/.git` and `/x` — the very
# collapse-and-split this function exists to prevent, reached without any exotic environment.
# DIFFERENTIAL and not a literal path: the two readings are compared to EACH OTHER, so no spelling
# of the formula satisfies it by agreeing with the test's own idea of it. `/hidden/.git` on the
# right is the anti-vacuity half — two empty reads are also "equal", and a reader that stripped
# BOTH would agree at `/hidden`, which is a directory that is nobody's repository.
assert_eq "identity: and a worktree of that bare repo resolves to the SAME repo, not to its parent" \
  "same /hidden/.git" \
  "$( a="$(id_of "$IDROOT/hidden/.git")"; b="$(id_of "$IDROOT/hiddenwt")"
      if [ "$a" = "$b" ]; then s=same; else s="split:${a:-<empty>}|${b:-<empty>}"; fi
      case "$b" in */hidden/.git) t=/hidden/.git ;; *) t="${b:-<empty>}" ;; esac
      printf '%s %s' "$s" "$t" )"

# Differing strings are not yet the property that matters. THIS is: a row born in one submodule is
# not readable as its sibling own. Broken, both readings answer 1 — they AGREE, and the agreement
# is the contamination. The `1` on the left is the anti-vacuity half: a reader that refused
# everything would answer `0 0` and fail here.
own_of() {
  local o; o="$( cd "$1" && SDD_STATE_DIR="$IDSTATE" "$SDD" autonomy 2>&1 )"
  if grep -q 'no data' <<< "$o"; then printf '0'; else printf '%s' "$(num_before "$o" 'row\(s\) ·')"; fi
}
ledger_row "$(id_of "$IDROOT/suba")" s1 > "$IDSTATE/autonomy-log.jsonl"
assert_eq "identity: a row born in one submodule is that submodule row and never its sibling" \
  "1 0" "$(printf '%s %s' "$(own_of "$IDROOT/suba")" "$(own_of "$IDROOT/subb")")"
ledger_row "$(id_of "$IDROOT/bare1.git")" b1 > "$IDSTATE/autonomy-log.jsonl"
assert_eq "identity: and a row born in a bare repo is never the neighbouring bare repo row" \
  "1 0" "$(printf '%s %s' "$(own_of "$IDROOT/bare1.git")" "$(own_of "$IDROOT/bare2.git")")"

# --- ...not even when the environment answers `cd` for us -------------------
# `--git-common-dir` comes back RELATIVE at the root of a checkout (`.git`), and bash searches
# $CDPATH for any `cd` operand whose first component is neither `/`, `.` nor `..` — so `cd .git`
# at a repo root is an environment-controlled lookup. Two ways it lied, both measured:
#
#   * with CDPATH naming any directory that holds a `.git` (a dotfiles checkout in $HOME is the
#     everyday shape), EVERY repo on the machine resolved to that one identity. Writer and readers
#     agree on it, so `other_repo` stays 0 and not one line of output admits it — the same silent
#     contamination d99a7fc closed, this time reachable from an env var;
#   * bash PRINTS the directory it found through CDPATH, on stdout, straight into this command
#     substitution — so `CDPATH=.` appended a second LINE to the identity and put a newline inside
#     the ledger's `repo` field.
#
# Both are shut by emptying CDPATH for the duration of each `cd`. The rule is the environment's,
# not git's, so no fixture of repository SHAPES could reach it: this block is the only probe.
#
# ⚠️ The floor below is not decoration and is deliberately NOT named `cdpath…`: it proves the
# poison is ARMED in this shell before any conclusion is drawn from it. A CDPATH that is not being
# consulted (a bash built with it off, a fixture whose poison directory holds no `.git`) makes
# every assertion here pass while measuring nothing — a probe that cannot sabotage what it claims
# to sabotage concludes nothing, and this file has already been bitten by exactly that.
echo "== reader: the environment does not get to answer 'which repo is this' =="
CDROOT="$OUTSIDE/cdpath"
mkdir -p "$CDROOT"
( git init -q "$CDROOT/poison"; git init -q "$CDROOT/one"; git init -q "$CDROOT/two" ) >/dev/null 2>&1

assert_eq "the CDPATH poison is armed: an unguarded relative cd .git lands in the poison checkout" \
  "yes" \
  "$( p="$( CDPATH="$CDROOT/poison" bash -c 'cd "$1" && cd .git >/dev/null && pwd -P' _ "$CDROOT/one" )"
      case "$p" in */poison/.git) echo yes ;; *) echo "no:${p:-<empty>}" ;; esac )"

# Read back from the runner's own "no data for <repo>" voice, like id_of above, and never composed
# here — a probe that rebuilt the path from its own idea of the formula would agree with itself
# under any CDPATH. The env goes on the EXTERNAL command (never as a prefix to a shell function,
# where bash's export rules differ), so what the runner sees is what this line says.
id_cd() {  # id_cd <cdpath> <dir> — the identity the runner resolves with CDPATH set to <cdpath>
  ( cd "$2" && CDPATH="$1" SDD_STATE_DIR="$IDSTATE" "$SDD" autonomy 2>&1 ) \
    | sed -n 's/.*no data for \([^:]*\):.*/\1/p'
}

# Basenames, not "differ" alone: two repos collapsed onto the POISON is the defect, and a pair that
# only said "they differ" would also be satisfied by two identities that are both wrong. An empty
# read (the vacuous way to pass) prints nothing and fails here too.
assert_eq "cdpath: a poisoned CDPATH leaves two repos two, and leaves each of them itself" \
  "one two differ" \
  "$( a="$(id_cd "$CDROOT/poison" "$CDROOT/one")"; b="$(id_cd "$CDROOT/poison" "$CDROOT/two")"
      if [ "$a" != "$b" ]; then d=differ; else d="same:${a:-<empty>}"; fi
      printf '%s %s %s' "${a##*/}" "${b##*/}" "$d" )"

# The other half, and a different failure entirely: here the identity is not moved to another repo,
# it is DOUBLED — bash echoes what it found and the answer becomes two lines. One line is as much
# part of the contract as the right path, because the readers compare `repo` verbatim.
assert_eq "cdpath: CDPATH=. yields the repo on ONE line, not the path echoed by cd as well" \
  "one 1" \
  "$( id="$(id_cd . "$CDROOT/one")"; printf '%s %s' "${id##*/}" "$(grep -c . <<< "$id")" )"

# --- the same identity, asked of a git that predates --path-format ----------
# `ledger_repo_root` asks git for `--path-format=absolute`, born in git 2.31. An OLDER git does not
# refuse it: `rev-parse` echoes a token it does not recognize straight back to stdout and still
# exits 0, so it answers TWO lines — the flag, then the common dir, still relative. `|| return 0`
# cannot fire (rc is 0) and `-n` cannot fire (the string is not empty), so the whole two-line
# string used to become the repository IDENTITY, newline and all, in every row of an append-only
# ledger that is never migrated. Same shape as the CDPATH pair above and a strictly worse
# consequence, which is why it sits beside it: there the identity moved, here it is not a path.
GITSHIM="$CDROOT/oldgit"; mkdir -p "$GITSHIM"
# Every rev-parse the shim answers is appended to $GITSHIM_TRACE when the caller sets it — the
# INTERCEPTION witness of the agreement assertion below (issue #73).
GITSHIM_TRACE_FILE="$CDROOT/oldgit.trace"
{ printf '#!/usr/bin/env bash\n'
  printf 'is_rp=0; for a in "$@"; do [ "$a" = rev-parse ] && is_rp=1; done\n'
  printf 'if [ "$is_rp" = 1 ] && [ -n "${GITSHIM_TRACE:-}" ]; then printf "%%s\\n" "$*" >> "$GITSHIM_TRACE"; fi\n'
  printf 'if [ "$is_rp" = 1 ]; then\n'
  printf '  keep=(); echoed=()\n'
  printf '  for a in "$@"; do case "$a" in --path-format=*) echoed+=("$a");; *) keep+=("$a");; esac; done\n'
  printf '  if [ "${#echoed[@]}" -gt 0 ]; then\n'
  printf '    for e in "${echoed[@]}"; do printf "%%s\\n" "$e"; done\n'
  printf '    exec %s "${keep[@]}"\n' "$(command -v git)"
  printf '  fi\n'
  printf 'fi\n'
  printf 'exec %s "$@"\n' "$(command -v git)"
} > "$GITSHIM/git"
chmod +x "$GITSHIM/git"

# ⚠️ The floor, before any conclusion: a shim that failed to imitate the old git would make the
# assertion below pass over a modern git and say nothing. Two properties, because either one alone
# is satisfiable by a broken shim — it must ECHO the unknown flag (two lines, the first being the
# flag itself) and it must stay transparent for every other rev-parse.
assert_eq "the pre-2.31 git shim is armed: rev-parse echoes the flag it does not know, rc 0" \
  "2 --path-format=absolute ok" \
  "$( o="$( PATH="$GITSHIM:$PATH" git -C "$CDROOT/one" rev-parse --path-format=absolute --git-common-dir 2>&1 )"
      t="$( PATH="$GITSHIM:$PATH" git -C "$CDROOT/one" rev-parse --git-common-dir 2>/dev/null )"
      printf '%s %s %s' "$(grep -c . <<< "$o")" "$(head -1 <<< "$o")" \
        "$( [ "$t" = .git ] && echo ok || echo "opaque:$t" )" )"

# ⚠️ RAW, and never through the `no data for <repo>:` extractor `id_cd` uses. That extractor was
# the first spelling of this probe and it could not see the defect BY CONSTRUCTION: its `sed`
# needs `no data for X:` on ONE line, while the leak is two lines by definition — the echoed flag
# is always a whole line of its own, so the pattern never matched and the probe read the empty
# string in BOTH worlds, reporting `clean 0` whether the guard was there or not. Measured: with
# `mut_LEDGER_repo_root_shape_blind` applied — guard gone, `bash -n` clean — the whole of
# check-autonomy.sh stayed green. A sensor written to protect a CRITICAL, blind to that CRITICAL.
raw_oldgit() { ( cd "$1" && PATH="$GITSHIM:$PATH" GITSHIM_TRACE="$GITSHIM_TRACE_FILE" SDD_STATE_DIR="$IDSTATE" "$SDD" autonomy 2>&1 ); }

# ⚠️ REFUSING the shape was only half the contract, and asserting the refusal alone is what let the
# second defect live: the r2 of 20260818-lote-facil made the old git yield NOTHING and this
# assertion called that a pass. Empty is the contract for "not a repo", so on git 2.25 and 2.30
# every ledger row would be written `repo: ""`, land in `no_repo` — a bucket `--all-repos` does not
# admit — and the whole judge would go dark, silently and permanently, on a spelling that used to
# work. The property is AGREEMENT, not silence: the answer is the real repo, the same string the
# modern git resolves, and never the echoed flag.
#
# Four fields, each answering an objection the other three cannot. `said` is the FLOOR — the old-git
# run must still produce the runner's per-repo voice, because "the flag does not appear" is free for
# a run that printed nothing or died. `leak` is the shape property, read RAW (see above: the `no
# data for X:` extractor cannot see a two-line answer BY CONSTRUCTION). `same` is the identity
# property, and it is DIFFERENTIAL — the two gits compared to each other, so no fixture regime
# satisfies it by accident and either side moving reproves it. Requiring `old` non-empty is what
# stops "resolved nothing" from buying the green a third time.
#
# `seen` and `fell` are INTERCEPTION, and without them the four above could all be satisfied by a
# runner that never met the shim (issue #73, measured: git resolved by an absolute path in
# ledger_repo_root AND the shape guard deleted left the whole file green — the modern git answered,
# and agreed with itself). The shim writes every rev-parse it answers to a trace: `seen` is the
# flagged question reaching it, `fell` is the plain `--git-common-dir` the guard sent the runner to
# afterwards. A response cannot carry this — the AGREEMENT above says the old git must answer the
# same as the new one — so the witness is the trace, never the answer.
assert_eq "cdpath: a git older than --path-format resolves the SAME identity, never the echoed flag" \
  "one said clean same seen fell" \
  "$( new="$(id_cd '' "$CDROOT/one")"; : > "$GITSHIM_TRACE_FILE"; raw="$(raw_oldgit "$CDROOT/one")"
      tr="$(cat "$GITSHIM_TRACE_FILE" 2>/dev/null)"
      if grep -q -- 'rev-parse --path-format=absolute --git-common-dir' <<< "$tr"; then i=seen; else i=unseen; fi
      if grep -qE -- 'rev-parse --git-common-dir$' <<< "$tr"; then f=fell; else f=nofall; fi
      old="$(sed -n 's/.*no data for \([^:]*\):.*/\1/p' <<< "$raw")"
      case "$raw" in *"no data"*) s=said ;; *) s="mute:$(head -c 40 <<< "$raw")" ;; esac
      case "$raw" in *--path-format*) g=leaked ;; *) g=clean ;; esac
      if [ -n "$old" ] && [ "$old" = "$new" ]; then m=same
      else m="split:${old:-<empty>}|${new:-<empty>}"; fi
      printf '%s %s %s %s %s %s' "${new##*/}" "$s" "$g" "$m" "$i" "$f" )"

# --- a repo whose PATH holds a newline is that path ---------------------------
# Issue #72. The shape guard's first arm used to empty an absolute answer that spans two lines, and
# the only absolute answer that does is a repository whose path contains `\n` — the pre-2.31 leak
# starts with the echoed flag, never with `/`, and the second arm owns it. Emptied, the identity
# became "not a repo": the sentinel of the OTHER meaning, which this file already refused once for
# the old git. The property is the round trip: a row stamped with that path, read from inside that
# repo, is local. The floor proves the world is armed — git really answers two lines for it — so a
# fixture that failed to build a newline into the path cannot pass for the rule.
NLDIR="$CDROOT/nl"$'\n'"repo"; NLSTATE="$OUTSIDE/nlstate"; mkdir -p "$NLSTATE"
git init -q "$NLDIR" >/dev/null 2>&1
# The ROOT, not the common dir: ledger_repo_root resolves `<root>/.git` and strips the `/.git` for
# the human (the cosmetic strip), so the root is what the writer stamps and the reader compares — a
# row carrying `<root>/.git` reads as another repo's (measured on the PR #208 review).
NLID="$( CDPATH='' cd "$NLDIR" 2>/dev/null && pwd -P )"
assert_eq "the newline world is armed: git answers that repo's common dir on two lines, absolute" \
  "2 /" \
  "$( o="$(git -C "$NLDIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
      printf '%s %s' "$(grep -c '' <<< "$o")" "$(head -c 1 <<< "$o")" )"
jq -cn --arg repo "$NLID" '{"v":1,"ts":"2026-09-30T10:00:00-03:00","event":"session","run_id":"nl1","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"nl","repo":$repo,"mission":"m1","phase":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"nl1a","rc":0,"dur_s":10,"cost_usd":1.5,"moved":true,"gate":"pass","gate_why":"ok"}' \
  > "$NLSTATE/autonomy-log.jsonl"
assert_eq "identity: a repo whose path holds a newline keeps that path, and its own row reads local" \
  "rc:0 local:1 nodata:0" \
  "$( out="$( cd "$NLDIR" && SDD_STATE_DIR="$NLSTATE" "$SDD" autonomy 2>&1 )"; rc=$?
      printf 'rc:%s local:%s nodata:%s' "$rc" "$(grep -c '1 session(s) · 1 advanced' <<< "$out")" \
        "$(grep -c 'no data' <<< "$out")" )"

# --- ...and a row that cannot say where it came from is nobody's ------------
# `ledger_row_is_local` used to answer `true` for a row with no `repo` key — local in EVERY repo.
# The comment above it claimed the readers then classified those rows out loud, and for a bare
# array that is true (one dies naming the file). For a WELL-FORMED session row it was false:
# `is_unrecognized` looks at `.event`, never at `.repo`, so three sessions that named no project
# walked straight into the slice and cleared the judge's floor of 3 — a guard moved by rows nobody
# can attribute to anything, in silence. They now land in `excluded.no_repo`: counted, never summed
# into the slice, never dropped without a word.
#
# DIFFERENTIAL over TWO ledgers that differ in exactly one key: the same three clean sessions, on
# the same kit_sha, in the same three missions — with and without `repo`. Read once, nothing tells
# "excludes the unattributable" from "excludes everything": a blanket refusal answers `false` on
# both, the old behaviour answers `true` on both, and only the honest one splits them.
echo "== reader: a row that says no repo belongs to no repo =="
mkdir -p "$OUTSIDE/norepo" "$OUTSIDE/withrepo" "$OUTSIDE/norepomix"
norepo_row() {   # norepo_row <mission> — ledger_row's twin, minus the one key under test
  jq -cn --arg mission "$1" \
    '{v:1, ts:"2026-08-16T15:00:00-03:00", event:"session", run_id:"r", invocation:"run",
      kit_sha:"ccccccc", kit_dirty:false, project:"p", mission:$mission,
      phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
      auto_retry:false, session:"s", rc:0, dur_s:10, cost_usd:1.0, moved:true,
      gate:"pass", gate_why:"x"}'
}
{ norepo_row n1;            norepo_row n2;            norepo_row n3; }            > "$OUTSIDE/norepo/autonomy-log.jsonl"
{ ledger_row "$FIXROOT" n1; ledger_row "$FIXROOT" n2; ledger_row "$FIXROOT" n3; } > "$OUTSIDE/withrepo/autonomy-log.jsonl"
# Interleaved with two local rows, so the human table has a slice to print beside the exclusion.
{ ledger_row "$FIXROOT" h1; norepo_row n1; ledger_row "$FIXROOT" h2
  norepo_row n2;            norepo_row n3; } > "$OUTSIDE/norepomix/autonomy-log.jsonl"

triple() { jq -r '[.excluded.no_repo, .excluded.other_repo, .guard.sufficient] | map(tostring) | join(" ")' <<< "$1"; }
ser_norepo="$(   SDD_STATE_DIR="$OUTSIDE/norepo"   "$SDD" kaizen --series 2>/dev/null )"
ser_withrepo="$( SDD_STATE_DIR="$OUTSIDE/withrepo" "$SDD" kaizen --series 2>/dev/null )"
assert_eq "no-repo: three well-formed sessions that name no project are counted apart, and never reach the guard" \
  "3 0 false" "$(triple "$ser_norepo")"
# The control, and it is what makes the line above an assertion instead of a refusal: the same
# three rows WITH a repo do clear the floor. A bucket that swallowed everything fails here.
assert_eq "no-repo: and the same three rows WITH a repo still clear the floor — the bucket is not a blanket refusal" \
  "0 0 true" "$(triple "$ser_withrepo")"

# `--all-repos` has its OWN branch of the predicate, and the two-repo fixture further up holds no
# unattributable row — so without this line that branch could answer a plain `true` and nothing in
# the file would notice. The flag widens the question BETWEEN projects; a row that names none is
# out of every scope, so it stays counted and stays out. Sessions, not just the bucket: a flag that
# admitted the three would read 5 here, and the bucket alone cannot tell that apart.
ser_mix_all="$( SDD_STATE_DIR="$OUTSIDE/norepomix" "$SDD" kaizen --series --all-repos 2>/dev/null )"
assert_eq "the cross-project door widens the scope, it does not admit rows that belong to no scope" \
  "3 2" "$(jq -r '[.excluded.no_repo, .guard.sessions] | map(tostring) | join(" ")' <<< "$ser_mix_all")"

out_mix="$( SDD_STATE_DIR="$OUTSIDE/norepomix" "$SDD" autonomy 2>&1 )"
assert_eq "the human table names them out loud, never drops them in silence" "1" \
  "$(grep -c '3 row(s) excluded: no repo' <<< "$out_mix")"
assert_eq "and never files them under another repo — the two exclusions are different accusations" \
  "0" "$(foreign_of "$out_mix")"
assert_bucket_sum "the four buckets sum to the header total (unattributable rows beside local ones)" "$out_mix"

# The fourth silence. Without it the reader blames THIS repo ("none of the 3 row(s) were born
# here") for rows that were born in no repo at all — sending the human hunting for a path that
# does not exist, which is the same wrong hunt the other three silences are named apart to avoid.
out_only="$( SDD_STATE_DIR="$OUTSIDE/norepo" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a ledger of nothing but unattributable rows refuses, and says which silence it is" "1 1" \
  "$rc $(grep -c 'say which repo they came from' <<< "$out_only")"

# ...and the FIFTH state, which the four voices used to answer wrongly: a MIXED ledger with no local
# row at all — some rows born elsewhere, some naming no repo. The headline was true and the remedy
# was false for part of the file: `--all-repos` deliberately does not admit rows that belong to no
# project, so "run it over there / open the scope" is advice nobody can carry out for them.
#
# It is also the probe the third voice never had: its condition is `norepo -eq lines`, and relaxing
# it to `norepo -gt 0` was green in this whole file. Here it would print "none of the 3 row(s) say
# which repo they came from" over a file where one of them says exactly that — a falsehood about
# rows that HAVE a repo. So both halves are asserted: the right voice present and the wrong one
# ABSENT, which is what makes the pair distinguish the two branches instead of counting messages.
mkdir -p "$OUTSIDE/norepoforeign"
{ ledger_row "$OTHER" f1; norepo_row n1; norepo_row n2; } > "$OUTSIDE/norepoforeign/autonomy-log.jsonl"
out_mixnone="$( SDD_STATE_DIR="$OUTSIDE/norepoforeign" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a mixed ledger with nothing of yours refuses through the voice that fits it, not the one next door" \
  "1 1 0" \
  "$rc $(grep -c 'were born in this repo' <<< "$out_mixnone") $(grep -c 'say which repo they came from' <<< "$out_mixnone")"
# And the remedy is split, because it is two remedies: one reachable, one not. A single sentence
# here sent the human hunting for a cwd or a flag that can never surface two of the three rows.
assert_eq "and the advice separates what a cwd or a flag can reach from what nothing can" "1 1" \
  "$( printf '%s %s' "$(grep -c '1 row(s) came from other repos; 2 name no repo at all' <<< "$out_mixnone")" \
                     "$(grep -c 'neither reaches the 2 unattributable row(s)' <<< "$out_mixnone")" )"

# The three shapes of "this row names no project": key absent, key present and null, key present and
# empty. Only the first is one the writer can produce; the other two arrive by hand edit or partial
# write, which is the corruption the bucket exists to report. Under `has("repo") | not` they fell
# through to `.repo == $repo` and were accused of being `other_repo` — "born elsewhere", a wrong
# reason with the confidence of a right one. Asserted as ONE object so neither bucket can drift
# alone, exactly as the excluded assertion in check-kaizen.sh does.
mkdir -p "$OUTSIDE/norepshapes"
{ norepo_row n1
  jq -cn '{v:1, ts:"2026-08-16T15:00:00-03:00", event:"session", run_id:"r", invocation:"run",
           kit_sha:"ccccccc", kit_dirty:false, project:"p", repo:null, mission:"n2",
           phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
           auto_retry:false, session:"s", rc:0, dur_s:10, cost_usd:1.0, moved:true,
           gate:"pass", gate_why:"x"}'
  jq -cn '{v:1, ts:"2026-08-16T15:00:00-03:00", event:"session", run_id:"r", invocation:"run",
           kit_sha:"ccccccc", kit_dirty:false, project:"p", repo:"", mission:"n3",
           phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
           auto_retry:false, session:"s", rc:0, dur_s:10, cost_usd:1.0, moved:true,
           gate:"pass", gate_why:"x"}'
} > "$OUTSIDE/norepshapes/autonomy-log.jsonl"
ser_shapes="$( SDD_STATE_DIR="$OUTSIDE/norepshapes" "$SDD" kaizen --series 2>/dev/null )"
# ⚠️ NOT prefixed `no-repo` — the checkpoint Check for I5 counts `^  ok    no-repo` and demands
# exactly two, and these two clauses are new. Same rule as the scope-header assertion above.
assert_eq "unattributable shapes: absent, null and empty are one 'names no project', never three verdicts" \
  '{"non_comparable":0,"unrecognized":0,"codex_telemetry":0,"meta":0,"other_repo":0,"no_repo":3}' \
  "$(jq -c '.excluded' <<< "$ser_shapes")"
# The one that mattered outside a git repo: there $repo is itself empty, so a `repo: ""` row
# compared EQUAL to it and was counted local in a repo that does not exist.
# ⚠️ PAIRED with the bucket, in ONE invocation, and that is the whole point: read alone, the `0` on
# the left is indistinguishable from a command that read nothing at all — a `kaizen --series` that
# died, printed no JSON and left jq with empty input answers `0` too, and the assertion would call
# that a passing rule. The `3` is the witness that the three rows were seen and placed; only then
# does the `0` mean "seen and refused" instead of "never looked".
assert_eq "unattributable shapes: and standing outside any repo, an empty repo field is still nobody's" "0 3" \
  "$( cd "$OUTSIDE" && SDD_STATE_DIR="$OUTSIDE/norepshapes" "$SDD" kaizen --series 2>/dev/null \
       | jq -r '"\(.guard.sessions) \(.excluded.no_repo)"' )"

# A row with no `event` at all, or an event nobody recognizes yet: the reviewer's exact repro. It
# must be counted, not merely fail to crash. It carries a `repo` ON PURPOSE, and that is the
# change: the repo filter runs FIRST, so a row that names no project is excluded as `no_repo`
# before anything looks at its event, and would never reach the bucket under test here.
echo "== reader: unrecognized row =="
mkdir -p "$OUTSIDE/stray"
printf '{"v":1,"ts":"2026-08-15T10:00:00-03:00","repo":"%s"}\n' "$FIXROOT" > "$OUTSIDE/stray/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/stray" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "exits 0 (an unrecognized row is not a malformed one)" "0" "$rc"
assert_eq "says there are no comparable sessions" "1" "$(grep -c 'no comparable sessions' <<< "$out")"
assert_eq "and says how many rows it could not classify" "1" \
  "$(grep -c '1 unrecognized' <<< "$out")"
assert_bucket_sum "the four buckets sum to the header total (one unrecognized row)" "$out"

# A row that is syntactically valid JSON but the wrong SHAPE (a bare array, not an object) cannot
# be classified either — indexing it is a jq runtime error, not a false comparison. Before the fix
# this leaked jq's own exit code (the reviewer saw rc 5); now it dies through the same rc-1
# convention as every other refusal in this command.
echo "== reader: valid JSON, wrong shape =="
mkdir -p "$OUTSIDE/shape"
printf '[1,2,3]\n' > "$OUTSIDE/shape/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/shape" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a shape error dies with rc 1, not jq's own exit code" "1" "$rc"
assert_eq "and the die message names the file" "1" \
  "$(grep -c "error:.*$OUTSIDE/shape/autonomy-log.jsonl" <<< "$out")"
assert_eq "and the shape refusal says the row is not an object" "1" "$(grep -c 'not an object' <<< "$out")"

# The other half of that sentence (issue #206): a row that IS an object but carries a field the
# program cannot read. `"cost_usd":"4.0"` — a number written as a string — failed the same jq, and
# the shape sentence above went out for it, sending the operator after a writer of non-objects that
# does not exist. Two rows, one healthy, so the sum `+` meets the string; run with --all-repos so
# the row's repo field does not depend on where the sensor stands.
echo "== reader: an object row with a field jq cannot read =="
mkdir -p "$OUTSIDE/field"
FIELD_ROW='{"v":1,"ts":"2026-09-30T10:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"abc1234","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.5,"moved":true,"gate":"pass","gate_why":"ok"}'
printf '%s\n%s\n' "$FIELD_ROW" "${FIELD_ROW/\"cost_usd\":1.5/\"cost_usd\":\"4.0\"}" > "$OUTSIDE/field/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/field" "$SDD" autonomy --all-repos 2>&1 )"; rc=$?
assert_eq "a field jq cannot read dies with rc 1" "1" "$rc"
assert_eq "and the die message names the file" "1" \
  "$(grep -c "error: unreadable row in $OUTSIDE/field/autonomy-log.jsonl" <<< "$out")"
assert_eq "and it does NOT blame a row that is not an object" "0" "$(grep -c 'not an object' <<< "$out")"
assert_eq "and it hands over jq's own diagnosis" "1" "$(grep -c 'cannot be added' <<< "$out")"

# An empty ledger is NOT 0% waste. Zeros that look like excellence are the vacuity the whole kit
# exists to kill.
mkdir -p "$OUTSIDE/empty"
out="$( SDD_STATE_DIR="$OUTSIDE/empty" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "no ledger yet exits 1" "1" "$rc"
assert_eq "and says 'no data' instead of printing zeros" "1" "$(grep -c 'no data' <<< "$out")"
assert_eq "and never prints a percentage" "0" "$(grep -c '%' <<< "$out")"

# A malformed row dies loudly: skipping it in silence is how the judge ends up reading a subset
# and calling it the whole history.
mkdir -p "$OUTSIDE/bad"
printf '{"v":1,"event":"session"\n' > "$OUTSIDE/bad/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/bad" "$SDD" autonomy 2>&1 )"; rc=$?
assert_eq "a malformed row fails loudly" "1" "$rc"

# --- the human-facing output ------------------------------------------------
# Five defects that sat open through three missions, and they sat open for one reason: none of them
# moves a COUNT, so not one assertion above this line could go red on any of them. `sdd autonomy` is
# the human's window — a column that stops lining up, a refusal that names the wrong remedy and a
# table whose last row is not the latest version are defects of the same instrument as a wrong sum.
# Prefixed `output:` so the increment's Check can count them without reading them.
# =============================================================================
# writer: the real ledger is refused to a throwaway checkout (ADR 0005, part 3)
# =============================================================================
# Five of the seven repositories in the real ledger are fixtures, and every one of them sits under
# /tmp. All five came from MANUAL runs that forgot SDD_STATE_DIR, never from this suite — the
# isolation mechanism exists and works, and what leaked, leaked through discipline. This section
# measures the instrument that replaced the reminder.
#
# FOUR regimes, and they are two differential PAIRS rather than one refusal plus decoration:
#   A/B  the same repo under /tmp, one environment variable apart. Unset refuses, set writes.
#        Without B, "the runner refuses every ledger everywhere" satisfies A.
#   C/D  the same repo outside /tmp, one environment variable apart. TMPDIR unset writes,
#        TMPDIR naming that root refuses. Without D the $TMPDIR arm of the heuristic has NO probe
#        at all — every path mktemp hands this suite lands under /tmp, so the two arms are
#        otherwise indistinguishable; without C nothing shows that a repo outside the temp roots
#        is still written, and "refuses temp checkouts" would be unseparable from "refuses".
#
# The control root must be outside /tmp. Inside the Codex sandbox /var/tmp is read-only,
# so a checkout outside /tmp supplies a writable root for the same differential.
#
# HOME is redirected in every regime: with SDD_STATE_DIR unset the writer targets $HOME/.sdd, and
# a probe that wrote into the developer's real ledger would BE the contamination it exists to
# forbid. The fake home is counted afterwards, and that count is the half proving the refusal
# happened before the write rather than after it.
echo "== writer: the real ledger is refused to a temp checkout =="

TMPGUARD="$OUTSIDE/tmpguard"
mkdir -p "$TMPGUARD/home"
# NOT under $OUTSIDE, which is where mktemp puts things and therefore under /tmp. This one has to
# live outside both temp roots the guard knows, or regimes C and D have nothing to stand on.
TMPGUARD_CONTROL="$(mktemp -d /var/tmp/sdd-tmpguard-XXXXXX 2>/dev/null)" ||
  TMPGUARD_CONTROL="$(mktemp -d "${SDD_MUTATION_FIXTURE_ROOT:-$ROOT}/.sdd-tmpguard-XXXXXX")" || exit 1
trap 'rm -rf "$FIX" "$OUTSIDE" "$TMPGUARD_CONTROL"' EXIT

# tmpguard_fixture <dir> — a repo whose only increment is `blocked`, so `sdd run` escalates with
# rc 3 BEFORE opening any session: the real writer is reachable without spending a token. Same
# shape as the fixture at the top of this file, built as a function because two roots need one
# each and a second hand-written copy is how two fixtures come to disagree.
tmpguard_fixture() {
  local d="$1"
  mkdir -p "$d" || return 1
  ( cd "$d" \
    && git init -q -b main \
    && git config user.email "fixture@example.com" \
    && git config user.name "Fixture" \
    && "$SDD" install >/dev/null ) || return 1
  cat > "$d/.sdd/config.sh" <<'CFG'
PROJECT_NAME="tmpguard"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
CFG
  mkdir -p "$d/docs/handoffs/$MISSION"
  cat > "$d/docs/handoffs/$MISSION/00-missao.md" <<'MSN'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
MSN
  : > "$d/docs/handoffs/$MISSION/01-plano.md"
  cat > "$d/docs/handoffs/$MISSION/checkpoint.md" <<'CKP'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | blocked | — |
CKP
  ( cd "$d" && git add -A && git commit -qm "chore: fixture mission" >/dev/null ) || return 1
}

# tmpguard_run <dir> <state-dir-or-empty> <tmpdir-or-empty> -> "<rc> <refused|silent> <rows>"
#
# `env -u` FIRST and then the conditional re-set, because run-all.sh exports SDD_STATE_DIR for
# everything it runs: without the -u every regime here would silently be regime B, and the four
# would agree with each other for a reason that has nothing to do with the guard.
# The array and not `${var:+VAR=value}`: the conditional expansion carries quotes that are not
# quotes, and a path with a space in it would split into two arguments.
tmpguard_run() {
  local d="$1" state="$2" tmp="$3" out rc home rows=0
  home="$TMPGUARD/home"
  rm -rf "$home"; mkdir -p "$home"
  local -a envv=( env -u SDD_STATE_DIR -u TMPDIR "HOME=$home" )
  if [ -n "$state" ]; then rm -rf "$state"; mkdir -p "$state"; envv+=( "SDD_STATE_DIR=$state" ); fi
  if [ -n "$tmp" ]; then envv+=( "TMPDIR=$tmp" ); fi
  out="$( cd "$d" && "${envv[@]}" "$SDD" run "$MISSION" 2>&1 )"; rc=$?
  # `grep -c` answers 1 when it counts zero, so the capture carries `|| true` — under this file's
  # pipefail an unguarded one would hand the caller an empty string instead of a number.
  [ -f "$home/.sdd/autonomy-log.jsonl" ] \
    && rows="$(grep -c . "$home/.sdd/autonomy-log.jsonl" || true)"
  printf '%s %s %s' "$rc" \
    "$(grep -q 'SDD_STATE_DIR' <<< "$out" && echo refused || echo silent)" \
    "${rows:-0}"
}

tmpguard_fixture "$TMPGUARD/under-tmp" \
  || fail "PROBE-BROKEN: the /tmp fixture did not build" "built" "failed"
tmpguard_fixture "$TMPGUARD_CONTROL/repo" \
  || fail "PROBE-BROKEN: the control fixture outside /tmp did not build" "built" "failed"

# A — under /tmp with no SDD_STATE_DIR: refused, loudly, and nothing reached the real ledger path.
assert_eq "writer: a repo under the temp dir may not write the real ledger" \
  "1 refused 0" "$(tmpguard_run "$TMPGUARD/under-tmp" "" "")"
# B — the control, one environment variable apart. rc 3 is the fixture's own escalation: asserting
# the PRE-GUARD rc is what makes "the guard did not fire" a value instead of an absence.
assert_eq "writer: ...and with SDD_STATE_DIR set the same repo writes its row" \
  "3 silent 0" "$(tmpguard_run "$TMPGUARD/under-tmp" "$TMPGUARD/state" "")"
# C — outside both temp roots the real ledger is written: the guard refuses throwaway checkouts,
# not repositories. The control directory is outside the guard's built-in /tmp root.
assert_eq "writer: a repo outside the temp roots still writes the real ledger" \
  "3 silent 1" "$(tmpguard_run "$TMPGUARD_CONTROL/repo" "" "")"
# D — the same repo, refused the moment $TMPDIR names its root. The only probe of that arm.
assert_eq "writer: ...and refused as soon as TMPDIR names that root" \
  "1 refused 0" "$(tmpguard_run "$TMPGUARD_CONTROL/repo" "" "$TMPGUARD_CONTROL")"

# =============================================================================
# the phase ceiling counts SESSIONS, not laps of the loop
# =============================================================================
# `attempts` rises once per lap, before the first run_phase of that lap, and the retry INSIDE the
# lap opens a second session without touching it. So a budget of N bought up to 2N sessions, and
# QA's `QA_MAX_ITER * 3` = 9 was a ceiling of 18. Measured on 20260825-frete-cif-fob: the ceiling
# WORKED — 9 laps, exactly the limit — and 3 of those laps bought a retry, turning 9 sessions into
# 12 at US$ 11.27. Every budget in phase_budget is already written in sessions ("3 sub-steps per
# round"), so counting them makes the unit match the arithmetic rather than lowering a limit.
#
# `sessions` is the counter cmd_run already kept at BOTH session sites and the blocked headline
# already read; `attempts` keeps the ledger's `attempt` field, so no row shape moves.
#
# THE WITNESS COMES FIRST, and it is not decoration: on a fixture where every lap costs one session
# laps and sessions are the SAME number, and the count below is satisfied by the defect it exists
# to forbid. The alternating stub is what puts the fixture in the regime that separates them —
# odd sessions change nothing (so the runner retries inside the lap), even sessions commit (so the
# lap ends "carrying on" instead of escalating no-progress).
#
# The even sessions CLOSE an increment, and they used to commit a note. A commit that changes nothing
# the gate reads is the no-op commit of 20260922-o-motivo-da-fase: since then the second lap with
# the same reason stops as `no-work` before this ceiling is ever reached. Closing a row changes the
# reason ("3 of 3" → "2 of 3" → …), which keeps the regime this block needs — laps that move and
# buy a retry — honest under that guard.
echo "== the phase ceiling counts sessions, not laps =="

CEIL="$OUTSIDE/ceiling"
CEILSTATE="$OUTSIDE/ceilstate"
mkdir -p "$CEIL/stub" "$CEILSTATE"
CEILLEDGER="$CEILSTATE/autonomy-log.jsonl"
tmpguard_fixture "$CEIL/repo" \
  || fail "PROBE-BROKEN: the ceiling fixture did not build" "built" "failed"
# `pending`, not `blocked`: the Jidoka of a blocked increment escalates before any session and this
# section is about the sessions. EXEC_MAX_RETRY is pinned so the budget below is derivable by hand
# instead of by whatever the default happens to be: rows + EXEC_MAX_RETRY + 2 = 3 + 1 + 2 = 6.
sed -i 's/| blocked | — |/| pending | — |/' "$CEIL/repo/docs/handoffs/$MISSION/checkpoint.md"
printf '| I2 | slice two | `true` → 0 | pending | — |\n| I3 | slice three | `true` → 0 | pending | — |\n' \
  >> "$CEIL/repo/docs/handoffs/$MISSION/checkpoint.md"
printf 'EXEC_MAX_RETRY=1\n' >> "$CEIL/repo/.sdd/config.sh"
( cd "$CEIL/repo" && git add -A && git commit -qm "chore: a pending increment" ) >/dev/null 2>&1

rm -f "$CEIL/n"
cat > "$CEIL/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$CEIL/n" 2>/dev/null || echo 0) + 1 ))
echo "\$n" > "$CEIL/n"
if [ \$(( n % 2 )) -eq 1 ]; then exit 9; fi
h=\$(git -C "$CEIL/repo" rev-parse --short HEAD)
sed -i "0,/| pending | — |/s//| done | \$h |/" "$CEIL/repo/docs/handoffs/$MISSION/checkpoint.md"
git -C "$CEIL/repo" add -A >/dev/null 2>&1
git -C "$CEIL/repo" commit -qm "chore: session \$n closed an increment" >/dev/null 2>&1
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$CEIL/stub/claude"

( cd "$CEIL/repo" && PATH="$CEIL/stub:$PATH" SDD_STATE_DIR="$CEILSTATE" \
    "$SDD" run "$MISSION" >/dev/null 2>&1 )
ceil_sessions="$(jq -rs '[.[] | select(.event == "session")] | length' "$CEILLEDGER" 2>/dev/null)"
ceil_retries="$(jq -rs '[.[] | select(.event == "session" and .auto_retry == true)] | length' "$CEILLEDGER" 2>/dev/null)"
ceil_laps="$(jq -rs '[.[] | select(.event == "session") | .attempt] | max // 0' "$CEILLEDGER" 2>/dev/null)"

assert_eq "witness: the fixture really does buy a retry inside a lap" "yes" \
  "$( [ "${ceil_retries:-0}" -ge 1 ] && echo yes || echo "no:${ceil_retries:-<none>}" )"
# EXEC's budget here is 6 SESSIONS. Three laps of two sessions each spend them, and the fourth lap
# is refused before it opens anything: 6 rows, then `budget-exhausted`. Counting LAPS the same
# fixture would buy a session per lap more before the same escalation — the bill that happened in
# QA.
# The escalation KIND is part of the same string on purpose: 6 sessions followed by `no-progress`
# would be a different run altogether (the alternating stub having stopped alternating), and a
# count asserted alone would call it green.
assert_eq "the ceiling stops the phase by sessions spent, not by laps of the loop" \
  "6 budget-exhausted" \
  "$(printf '%s %s' "${ceil_sessions:-0}" \
       "$(jq -rs '[.[] | select(.event == "blocked")] | last | .kind // "none"' "$CEILLEDGER" 2>/dev/null)")"
# The differential that makes the number mean something: on THIS fixture laps really are fewer than
# sessions, so "6" was not reached by the two being the same quantity under another name.
assert_eq "...and on this fixture the two units really do disagree" "fewer" \
  "$( if [ "${ceil_laps:-0}" -lt "${ceil_sessions:-0}" ]; then echo fewer
      else echo "same:${ceil_laps:-0}/${ceil_sessions:-0}"; fi )"
# Issue #97: the retry row's own `moved`, observed TRUE through the real path. Everywhere else the
# retry is reached only after a first pass that moved nothing, and then moves nothing itself, so a
# retry row that wrote a literal `false` read exactly like the truth — run-all stayed green with
# it. Here every first pass fails without moving and every retry closes an increment: grouped by
# `auto_retry`, the first passes read false and the retries true, and a pinned row reads "false false".
assert_eq "the retry row carries its own moved: true where the retry committed" "false true" \
  "$(jq -rs '[.[] | select(.event == "session")] | group_by(.auto_retry) | map(map(.moved | tostring) | unique | join(",")) | join(" ")' "$CEILLEDGER" 2>/dev/null)"

echo "== reader: the human-facing output =="

# One clean comparable session, with the three fields these assertions vary. Same shape as
# `ledger_row` above; a second helper rather than a fourth parameter on that one, because that one
# is the fixture of the repo-filter section and its callers pin its arity.
out_row() {   # out_row <kit_sha> <mission> <cost_usd>
  jq -cn --arg repo "$FIXROOT" --arg sha "$1" --arg mission "$2" --argjson cost "$3" \
    '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", run_id:"r", invocation:"run",
      kit_sha:$sha, kit_dirty:false, project:"p", repo:$repo, mission:$mission,
      phase:"EXEC", step:"EXEC", agent:"sdd-executor", model:"opus", attempt:1,
      auto_retry:false, session:"s", rc:0, dur_s:10, cost_usd:$cost, moved:true,
      gate:"pass", gate_why:"x"}'
}
# The ledger path is part of every refusal message on purpose, and the two fixtures below live in
# different directories — so a differential assertion that compared the messages raw would find them
# "different" for a reason that has nothing to do with what they accuse, and would go on passing
# after both were rewritten into one sentence. Normalised out, once, for both.
norm_ledger() { sed -e "s|$OUTSIDE/[A-Za-z0-9]*/autonomy-log\.jsonl|<LEDGER>|g" <<< "$1"; }

# D1 — money is a COLUMN. jq interpolates NUMBERS, not formatted strings, so a total of 2.0 printed
# `US$ 2` in a column next to `US$ 1.5`: the table stops lining up and a reader in a hurry reads "no
# cents were computed". Both shapes in one ledger (a whole number and a one-place number) and the
# TOTAL of money columns asserted alongside, so a formatter that fixes only the integer case fails,
# and so does an output that lost the column altogether.
mkdir -p "$OUTSIDE/money"
{ out_row zzzzzzz m1 2.0; out_row aaaaaaa m2 1.5; } > "$OUTSIDE/money/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/money" "$SDD" autonomy 2>&1 )"
assert_eq "output: every money column carries two decimals, and there are two of them" "2 2" \
  "$(grep -c 'US\$ ' <<< "$out") $(grep -cE 'US\$ [0-9]+\.[0-9][0-9]$' <<< "$out")"

# D2 — two defects, one sentence. `[1,2,3]` is valid JSON of the wrong SHAPE (a writer produced a
# non-object: somebody has to find the writer); a truncated line is not JSON at all (somebody has to
# fix the line). The remedies are different and the reader could not tell which had happened.
# DIFFERENTIAL, because an assertion that only looked for the text of one of them stays green after
# the other is rewritten to say the same thing again — which is how these two got here.
die_line() { grep -m1 'error:' <<< "$(norm_ledger "$1")"; }
bad_msg="$(die_line "$( SDD_STATE_DIR="$OUTSIDE/bad" "$SDD" autonomy 2>&1 )")"
shape_msg="$(die_line "$( SDD_STATE_DIR="$OUTSIDE/shape" "$SDD" autonomy 2>&1 )")"
assert_eq "output: the two malformed-ledger refusals accuse different things" \
  "spoke spoke different" \
  "$(printf '%s %s %s' "${bad_msg:+spoke}" "${shape_msg:+spoke}" \
       "$( [ "$bad_msg" = "$shape_msg" ] && echo same || echo different )")"

# D3 — the "no data" block was written twice, word for word: once for a file that is not there and
# once for a file that holds no row. Both guards are necessary and they test different things, but
# they are ONE refusal, and two copies is how one of them gets rewritten alone — leaving two voices
# for the very sentence that separates "empty ledger" from "corrupt ledger". Asserted at BOTH ends,
# in one assertion: the sentence exists once in the source (which is the debt), and the two guards
# still reach it (which is what makes one copy a refactor instead of a deletion). The `1` on the
# left is also the floor — a source that lost the sentence counts 0, and two silent guards would
# otherwise compare equal.
mkdir -p "$OUTSIDE/blanklines"
printf '\n\n\n' > "$OUTSIDE/blanklines/autonomy-log.jsonl"
out_nofile="$( SDD_STATE_DIR="$OUTSIDE/empty" "$SDD" autonomy 2>&1 )"
out_norows="$( SDD_STATE_DIR="$OUTSIDE/blanklines" "$SDD" autonomy 2>&1 )"
assert_eq "output: the two empty-ledger refusals are one sentence, written once" \
  "1 $(norm_ledger "$out_nofile")" \
  "$(grep -cF 'no data: the ledger at ' "$SDD") $(norm_ledger "$out_norows")"
# r3 finding #4. The assertion above reads the PREFIX of the refusal and nothing of its body, so the
# second line — the one that tells a human which commands would have written a row — had no probe at
# all: dropping a writer from it passed green, while the comment beside it in bin/sdd declares the
# rule "writer added to the runner ⇒ writer added to this sentence". Read from the OUTPUT and not
# from the source, because what a human is told is the thing that can be wrong; the names are
# harvested rather than grepped one by one so that a writer dropped OR a writer invented both move
# the term. Four today: `sdd run`, `sdd retry`, `sdd close` and `sdd kaizen` — the fourth runs a
# real KAIZEN phase through run_phase and writes a session row like any other.
assert_eq "autonomy_no_data names every writer the runner has" \
  "'sdd close' 'sdd kaizen' 'sdd retry' 'sdd run'" \
  "$(grep -oE "'sdd [a-z]+'" <<< "$out_nofile" | sort -u | tr '\n' ' ' | sed 's/ $//')"

# D4 — `group_by(.kit_sha)` sorts by KEY, so "the last line of the table" was the lexically-largest
# version and not the most recent one. `kaizen_series` has always ordered by first appearance in the
# file (`shas_in_file_order`), so the human's window and the judge's series disagreed about which
# version is latest — over the same file, with nothing on screen explaining it, in the table a human
# reads to decide whether the kit got better. DIFFERENTIAL against the judge, over a ledger whose
# file order is the REVERSE of its sort order: no single ordering satisfies both readings by chance.
mkdir -p "$OUTSIDE/vorder"
{ out_row zzzzzzz m1 1.0; out_row aaaaaaa m2 1.0; } > "$OUTSIDE/vorder/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/vorder" "$SDD" autonomy 2>&1 )"
vseries="$( SDD_STATE_DIR="$OUTSIDE/vorder" "$SDD" kaizen --series 2>/dev/null )"
# awk and not `grep | tail`: $3 is "session(s)" on the table lines and a count on the escalation
# lines, so one field test keeps them apart with no pipe to trip over pipefail. An output with no
# table at all leaves `sha` empty, which fails against the judge's answer instead of matching it.
assert_eq "output: the table's last version is the judge's latest, not the lexically largest" \
  "aaaaaaa aaaaaaa" \
  "$(jq -r '.latest.kit_sha' <<< "$vseries") $(awk '$3 == "session(s)" { sha = $1 } END { print sha }' <<< "$out")"

# D4b — the SAME question, over the one file order where reading it off the wrong POPULATION still
# splits the two answers. D4 above is satisfied by any first-appearance order, because its ledger
# holds nothing but comparable sessions; the judge, though, reads first appearance off the rows it
# admits through `comparable_row` — comparable sessions and on_axis escalations — never every
# on_axis row. So a version whose first admitted row is an escalation is already known to the
# series while the table has never heard of it — and a table that ordered by its OWN population put
# that version last while the judge called another one latest. Found in the r1 review by
# reproduction, not by reading: rows blocked(aaaaaaa), session(bbbbbbb), session(aaaaaaa) answered
# `aaaaaaa` here and `bbbbbbb` there over one file. Written DIFFERENTIAL for the same reason D4 is,
# and the escalation goes FIRST because that is the only placement in which the two populations
# disagree at all.
esc_row() {   # esc_row <kit_sha> <mission> — same shape autonomy_escalation_row writes
  jq -cn --arg repo "$FIXROOT" --arg sha "$1" --arg mission "$2" \
    '{v:1, ts:"2026-08-16T13:00:00-03:00", event:"blocked", kind:"increment-blocked",
      run_id:"r", invocation:"run", kit_sha:$sha, kit_dirty:false, project:"p", repo:$repo,
      mission:$mission, phase:"EXEC", gate_why:"x"}'
}
mkdir -p "$OUTSIDE/vorder2"
{ esc_row aaaaaaa m0; out_row bbbbbbb m1 1.0; out_row aaaaaaa m2 1.0
} > "$OUTSIDE/vorder2/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/vorder2" "$SDD" autonomy 2>&1 )"
vseries2="$( SDD_STATE_DIR="$OUTSIDE/vorder2" "$SDD" kaizen --series 2>/dev/null )"
# The FLOOR travels with the claim: two table rows, or a reader that lost half its table would
# agree with the judge by having nothing left to disagree with.
assert_eq "output: the table orders versions off the judge's population, escalations included" \
  "bbbbbbb bbbbbbb 2" \
  "$(jq -r '.latest.kit_sha' <<< "$vseries2") $(awk '$3 == "session(s)" { sha = $1 } END { print sha }' <<< "$out") $(grep -cE '^  [a-z]{7}  [0-9]+ session\(s\)' <<< "$out")"

# D4c — the placement D4b cannot reach: a SESSION missing `moved` (old schema), never an
# escalation. D4b's only non-session row is an escalation, and BOTH readers admit an escalation
# through the same `on_axis` test, so D4b cannot see a divergence there. The only placement where
# the two populations disagree is a session missing `moved` FIRST: `on_axis` alone admits it
# (kit_dirty:false, kit_sha set) while `comparable_row` in the judge does not, because a session
# additionally needs `has("moved")`. Reproduced on session(aaaaaaa, no moved) ·
# session(bbbbbbb) · session(aaaaaaa): the last row of the table read bbbbbbb while the judge's
# `.latest.kit_sha` read aaaaaaa, over the same file.
mkdir -p "$OUTSIDE/vorder3"
localize > "$OUTSIDE/vorder3/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-08-16T14:00:00-03:00","event":"session","run_id":"r1","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s1","rc":0,"dur_s":10,"cost_usd":1.0,"gate":"fail","gate_why":"old schema, no moved"}
{"v":1,"ts":"2026-08-16T14:01:00-03:00","event":"session","run_id":"r2","invocation":"run","kit_sha":"bbbbbbb","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s2","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
{"v":1,"ts":"2026-08-16T14:02:00-03:00","event":"session","run_id":"r3","invocation":"run","kit_sha":"aaaaaaa","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m3","phase":"EXEC","step":"EXEC","agent":"sdd-executor","model":"opus","attempt":1,"auto_retry":false,"session":"s3","rc":0,"dur_s":10,"cost_usd":1.0,"moved":true,"gate":"pass","gate_why":"x"}
EOF
out="$( SDD_STATE_DIR="$OUTSIDE/vorder3" "$SDD" autonomy 2>&1 )"
vseries3="$( SDD_STATE_DIR="$OUTSIDE/vorder3" "$SDD" kaizen --series 2>/dev/null )"
assert_eq "output: a session missing moved cannot lead the table's order, only the judge's population does" \
  "aaaaaaa aaaaaaa" \
  "$(jq -r '.latest.kit_sha' <<< "$vseries3") $(awk '$3 == "session(s)" { sha = $1 } END { print sha }' <<< "$out")"

# D5 — with no escalations and one unrecognized row, two blank lines opened between the table and
# the exclusion line. Each exclusion string already begins with `\n` AND jq's `,` puts every output
# on its own line, so an exclusion that prints "" for a count of zero contributes a blank line of
# its own. Cosmetic and confirmed by reproduction: no count moves. The exclusion line is the floor —
# an output that dropped its accounting has no double blank either, and would pass on nothing.
mkdir -p "$OUTSIDE/gap"
{ out_row aaaaaaa m1 1.0
  jq -cn --arg repo "$FIXROOT" '{v:1, ts:"2026-08-16T14:00:00-03:00", repo:$repo}'
} > "$OUTSIDE/gap/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/gap" "$SDD" autonomy 2>&1 )"
gap_blanks="$(awk 'prev == "" && $0 == "" { n++ } { prev = $0 } END { print n + 0 }' <<< "$out")"
gap_excl="$(grep -c '1 unrecognized row(s) excluded' <<< "$out")"
assert_eq "output: never two blank lines in a row, and the accounting still prints" "0 1" \
  "$gap_blanks $gap_excl"

# D7 — the SAME family as D5, and the half it left behind. Each of the four exclusion strings opens
# with `\n` AND the jq comma puts every output on its own line, so with more than one bucket filled
# the accounting came out block+blank+block+blank+block: four unrelated remarks where there is one
# paragraph. D5 cannot see it — it counts CONSECUTIVE blanks, and this defect never makes two in a
# row. All four buckets are filled at once, so a fix that groups only some of them fails here.
#
# Three numbers, and none of them is redundant: the four lines are the anti-vacuity floor (an
# output that lost its accounting has no internal blank either, and would pass on nothing), the
# zero is the defect, and the blank ABOVE the first line is what still separates the block from the
# table — a fix that deleted every newline would satisfy the middle number and glue the accounting
# onto the last row of the table.
mkdir -p "$OUTSIDE/excl"
{ out_row aaaaaaa m1 1.0
  # non-comparable: on this repo, but the kit was dirty when the row was born
  jq -cn --arg repo "$FIXROOT" \
    '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", kit_sha:"aaaaaaa", kit_dirty:true,
      repo:$repo, mission:"m2", phase:"EXEC", moved:true}'
  # unrecognized: no event field at all (counted after the repo filter, so it names this repo)
  jq -cn --arg repo "$FIXROOT" '{v:1, ts:"2026-08-16T14:00:00-03:00", repo:$repo}'
  # born in another repo, and says no repo at all — the two exclusions bound before the filter
  jq -cn '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", kit_sha:"aaaaaaa",
      kit_dirty:false, repo:"/somewhere/else", mission:"m3", phase:"EXEC", moved:true}'
  jq -cn '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", kit_sha:"aaaaaaa",
      kit_dirty:false, mission:"m4", phase:"EXEC", moved:true}'
} > "$OUTSIDE/excl/autonomy-log.jsonl"
out="$( SDD_STATE_DIR="$OUTSIDE/excl" "$SDD" autonomy 2>&1 )"
excl_inner="$(awk '/row\(s\) excluded/ { if (started) n += blank; started = 1; blank = 0; next }
                   started && $0 == "" { blank++ }
                   END { print n + 0 }' <<< "$out")"
excl_above="$(awk 'prev == "" && /row\(s\) excluded/ && !seen { seen = 1; n = 1 }
                   { prev = $0 } END { print n + 0 }' <<< "$out")"
assert_eq "output: the exclusion accounting is one paragraph, not one remark per bucket" "4 0 1" \
  "$(grep -c 'row(s) excluded' <<< "$out") $excl_inner $excl_above"

# D8 — the axis note kept a SECOND copy of the guard floor. Its own comment reads "no count in the
# sentence on purpose ... writing 3 here would be a third copy of a number the jq program already
# owns", and the `dim` two lines below it printed "The floor of 3 missions per kit version". Of the
# floor's several voices this is the ONLY one a human reads out loud, and it was the one that would
# drift in silence the day the floor moved.
#
# The note prints from `sdd kaizen` alone, which refuses to run anywhere but the KIT repo (SDD_HOME
# has to BE the repo root), so this is the one assertion in this file that needs a kit-SHAPED
# fixture — the $KIT copy above deliberately has no .git and is a target repo. `--dry-run` is
# enough: the note prints before the gate and before anything that could spend a session.
echo "== reader: the guard floor has one owner and one voice =="
KITREPO="$OUTSIDE/kitrepo"
mkdir -p "$KITREPO"
cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$KITREPO/"
git -C "$KITREPO" init -q -b main
git -C "$KITREPO" config user.email "fixture@example.com"
git -C "$KITREPO" config user.name "Fixture"
( cd "$KITREPO" && "$KITREPO/bin/sdd" install >/dev/null 2>&1 )
mkdir -p "$KITREPO/.sdd"
cat > "$KITREPO/.sdd/config.sh" <<'EOF'
PROJECT_NAME="kitfix"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
EOF
git -C "$KITREPO" add -A >/dev/null && git -C "$KITREPO" commit -qm "init kit fixture" >/dev/null
KITROOT="$(git -C "$KITREPO" rev-parse --show-toplevel)"
# Three consecutive phases of one mission, each landing on its own kit_sha because the phase before
# it committed: the gemba of the repo that BUILDS the kit, where no number of missions ever reaches
# the floor. Same shape as check-kaizen.sh's degenerate-axis fixture, pointed at this repo.
mkdir -p "$OUTSIDE/degenaxis"
axis_row() {   # axis_row <kit_sha> <phase>
  jq -cn --arg repo "$KITROOT" --arg sha "$1" --arg phase "$2" \
    '{v:1, ts:"2026-08-16T14:00:00-03:00", event:"session", run_id:"k", invocation:"run",
      kit_sha:$sha, kit_dirty:false, project:"kitfix", repo:$repo, mission:"m20",
      phase:$phase, step:$phase, agent:"a", model:"opus", attempt:1, auto_retry:false,
      session:"s", rc:0, dur_s:10, cost_usd:1.0, moved:true, gate:"pass", gate_why:"x"}'
}
{ axis_row a000001 EXEC; axis_row a000002 DOCS; axis_row a000003 PR
} > "$OUTSIDE/degenaxis/autonomy-log.jsonl"
axis_out="$(    cd "$KITREPO" && SDD_STATE_DIR="$OUTSIDE/degenaxis" "$KITREPO/bin/sdd" kaizen --dry-run 2>&1 )"
axis_series="$( cd "$KITREPO" && SDD_STATE_DIR="$OUTSIDE/degenaxis" "$KITREPO/bin/sdd" kaizen --series 2>/dev/null )"
# Four terms, three of them floors. `degenerate_axis: true` proves the note was reachable at all
# (it returns early on every other series, so a fixture that stopped degenerating would leave the
# number empty and read as a fix); the series field is the owner; the printed number is the voice;
# and the source count is what makes the two the SAME number — with a literal written back into the
# sentence the first three still agree, and only the fourth goes red.
#
# That fourth term reads the PRINTING lines of `kaizen_axis_note` and nothing else. A plain grep
# over the file counts the prose too: the comment above the sentence quotes the defect it is about,
# so the first spelling of this assertion failed on its own documentation while the code was
# already right — a source rule that cannot tell code from a comment about the code.
#
# It is written `<literals>/<lines read>` and not as a bare count, because a bare count FAILS OPEN:
# rename the function, move the sentence into a helper, and the awk range matches nothing, `n`
# stays 0 and the assertion goes on reporting "no literal" about a body it never opened. The
# denominator is the floor — 0 lines read fails instead of passing on nothing.
axis_literal="$(awk '/^kaizen_axis_note\(\) \{/ { inf = 1; next }
                     inf && /^\}/ { inf = 0 }
                     inf && /^ *(dim|warn) / { lines++; if ($0 ~ /[0-9]+ missions/) n++ }
                     END { printf "%d/%d", n + 0, lines + 0 }' "$SDD")"
assert_eq "output: the axis note quotes the guard floor instead of keeping a copy of its own" \
  "true 3 3 0/4" \
  "$(jq -r '.guard.degenerate_axis' <<< "$axis_series") $(jq -r '.guard.floor' <<< "$axis_series") $(num_before "$axis_out" 'missions per kit version') $axis_literal"

# --- a target-repo session that edits the KIT ------------------------------
# Measured on 2026-08-25: an EXEC session whose mission was another repo entirely committed a kit
# finding straight into this kit's `main` (2d28d13). The kit's own suite went red, and the ledger
# rows of that very run stamped the sha of the commit the run had just made — the instrument
# recording a kit version that only existed because the run created it.
#
# The world here is a FAKE KIT: a `cp -r` (never a symlink — `_resolve_self` resolves symlinks and
# would land back on the real kit) of the four directories `sdd` reads from. Invoking
# `$OUTSIDE/fakekit/bin/sdd` makes SDD_HOME the fake, which is what makes "the kit changed under
# the run" a thing a test may cause. It also keeps the mutation catalogue honest: inside a mutant
# the sandbox is what gets copied here, so the sabotage travels into the fake kit too.
#
# EVERY regime carries a floor proving its sessions ran, the two that expect SILENCE included. That
# is not symmetry for its own sake: a regime whose whole expectation is `lines:0 warns:0` is green
# in the world where `kitguard_world` quietly failed and no run happened at all — measured, by
# deleting the control world and its run and watching the assertion still say ok. `kitguard_world`
# silences its own subshell, so nothing else would have said a word.
# --- the hat's boundary: what the session SAW is read off the init line into the ledger ------
# Three fields on every session row — mcp_seen, tools_leaked, denials — read from the stream's
# `init` line and the result's `permission_denials`. A server the hat did not declare, or a denied
# tool still listed, is the same hat-crossed stop with its own reason. A stream with no init line
# (a session dead before it) records null: unmeasured is not zero.
echo "== hat boundary: what the session saw is read off the init line =="
: > "$LEDGER"
cat > "$OUTSIDE/stub/claude" <<STUB
cat "$INIT_CLEAN"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" >/dev/null 2>&1 || true
assert_eq "init: a clean session records 0 MCP seen, 0 tools leaked, 0 denials" "0 0 0" \
  "$(jq -r -s '.[0] | "\(.mcp_seen) \(.tools_leaked) \(.denials)"' "$LEDGER")"
assert_eq "init: nothing crossed" "0" "$(jq -r -s '[.[] | select(.kind == "hat-crossed")] | length' "$LEDGER")"
# The harness version rides the same line into the row, and from the row into the slice the judge
# reads. On 2026-09-06 the harness went 2.1.259 -> 2.1.263 inside a window and took Bash away from
# every hat; the series showed one kit_sha and nothing else. The value is the fixture's own
# (`claude_code_version` of INIT_SAMPLE), so a reader that invented a default could not match it.
assert_eq "init: the harness version is read off the init line into the row" "2.1.260" \
  "$(jq -r -s '.[0].harness' "$LEDGER")"
# Both stamp pairs, for the reason written at the degradation block above.
jq -c '.kit_sha = "deadbee" | .kit_dirty = false | .kit_rev = "deadbee" | .kit_rev_dirty = false' "$LEDGER" > "$LEDGER.norm" && mv "$LEDGER.norm" "$LEDGER"
assert_eq "series: the slice lists the harness versions its sessions ran on" "2.1.260" \
  "$(jq -r '.latest.harness | join(",")' <<< "$( "$SDD" kaizen --series 2>/dev/null )")"
: > "$LEDGER"
cat > "$OUTSIDE/stub/claude" <<STUB
cat "$INIT_LEAK"
exit 0
STUB
"$SDD" run "$MISSION" >/dev/null 2>&1; rc=$?
assert_eq "init: an MCP server the hat did not declare, and a denied tool still visible, stop the line" \
  "3 1 1 hat-crossed" \
  "$rc $(jq -r -s '.[0] | "\(.mcp_seen) \(.tools_leaked)"' "$LEDGER") $(jq -r -s '[.[] | select(.event=="blocked") | .kind] | join(",")' "$LEDGER")"
assert_eq "init: the reason names what leaked" "1" "$(grep -c 'atlassian' <<< "$(jq -r -s '.[1].gate_why' "$LEDGER")")"
: > "$LEDGER"
cat > "$OUTSIDE/stub/claude" <<STUB
cat "$STREAM_SAMPLE"
exit 0
STUB
"$SDD" run "$MISSION" >/dev/null 2>&1 || true
assert_eq "init: a stream without an init line (a session dead before it) records null, not 0" "null null null" \
  "$(jq -r -s '.[0] | "\(.mcp_seen) \(.tools_leaked) \(.denials)"' "$LEDGER")"
assert_eq "init: and a null harness, for the same reason — unmeasured is not a version" "null" \
  "$(jq -r -s '.[0].harness' "$LEDGER")"
cat > "$OUTSIDE/stub/claude" <<'STUB'
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# --- every call the harness denied is named in the journal ----------------------------------
# The ledger's `denials` says HOW MANY calls the harness refused, never WHICH, and the journal —
# what the person on `tail -F` reads — said nothing at all: in the window of bad6168 a REVIEW of
# the lighthouse ran without its skill's references through 30 denied Reads, and a TICKET of
# jrc-libs stopped as handoff-blocked (ADR 0019). Every distinct (tool, path) of the result's
# `permission_denials` is now one DENIED line, written right after hat_init_facts at both doors;
# this block probes run_phase's, and the close door has its own probe in the `sdd close` section.
#
# The stub serves DENIED_SAMPLE to the FIRST session only and the clean stream to any retry, so the
# counts below are one session's. The control world replays INIT_CLEAN, the same stream with
# `permission_denials: []`, so the two worlds differ in that array and in nothing else — and it
# carries its own floor (its session line is in the journal), because a world whose whole
# expectation is silence is green when nothing ran at all.
echo "== every call the harness denied is named in the journal =="
DEN_PLOG="$FIX/.sdd/logs/$MISSION/pipeline.log"
DEN_COUNT="$OUTSIDE/denied-count"
den_stub() {   # den_stub <stream the first session answers with>
  cat > "$OUTSIDE/stub/claude" <<STUB
n=\$(( \$(cat "$DEN_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$DEN_COUNT"
if [ "\$n" -eq 1 ]; then cat "$1"; else cat "$INIT_CLEAN"; fi
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
# den_lines <journal> -> its DENIED lines, timestamp cut off; den_n <journal> <exact line> -> count.
den_lines() { sed -n 's/^[^ ]*  \(DENIED  .*\)$/\1/p' "$1" 2>/dev/null || true; }
den_n() { grep -cxF -- "$2" <<< "$(den_lines "$1")" || true; }
den_world() {   # den_world <stream the first session answers with>
  rm -f "$DEN_COUNT"; : > "$LEDGER"; : > "$DEN_PLOG" 2>/dev/null || true
  den_stub "$1"
  "$SDD" run "$MISSION" >/dev/null 2>&1 || true
}
DEN_TICKET="/home/joruge/.claude/skills/ticket/references"
den_world "$DENIED_SAMPLE"
# The phase the fixture derives here is whatever the blocks above left it at (QA when this was
# written), so it is read off the session's own ledger row rather than pinned: the DENIED line has
# to name the phase that session ran under, and the row is the independent witness of which.
DEN_PHASE="$(jq -r -s '.[0].phase' "$LEDGER" 2>/dev/null || echo "?")"
DEN_START="$(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Read  path=$DEN_TICKET/start.md")"
DEN_CAMPOS="$(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Read  path=$DEN_TICKET/campos.md")"
DEN_BARE="$(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Bash")"
DEN_ALL="$(den_lines "$DEN_PLOG" | grep -c . || true)"
# A substring of the denied Bash command, and of nothing else this journal carries.
DEN_INPUT="$(grep -c 'installed_plugins.json' "$DEN_PLOG" || true)"
DEN_FORGED_NAMED=$(( $(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Read  path=cost_usd=999") \
  + $(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Read  path=/tmp/x?cost_usd=998") \
  + $(den_n "$DEN_PLOG" "DENIED  $DEN_PHASE  tool=Read  path=/tmp/x?cost_usd=997") ))
# mission_cost_usd sums every whitespace-separated `cost_usd=<number>` field of this journal, and
# reads it to stop the line as budget-exhausted. A path that became such a field — on its own line
# by a newline, after a space, or as the field itself — would spend money nobody spent.
DEN_FORGED_FIELDS="$(awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^cost_usd=99[789]$/) n++ } END { print n + 0 }' "$DEN_PLOG" 2>/dev/null || echo "?")"
DEN_LEDGER="$(jq -r -s '.[0].denials' "$LEDGER" 2>/dev/null || echo "?")"
den_world "$INIT_CLEAN"
DEN_CTL="$(den_lines "$DEN_PLOG" | grep -c . || true)"
DEN_CTL_RAN="$(grep -cF "  $(jq -r -s '.[0].phase' "$LEDGER" 2>/dev/null)  agent=" "$DEN_PLOG" || true)"
assert_eq "every tool call the harness denied is named in the journal" \
  "start:1 campos:1 bash:1 control:0 control-ran:1" \
  "start:$(( DEN_START > 0 )) campos:$(( DEN_CAMPOS > 0 )) bash:$(( DEN_BARE > 0 )) control:$DEN_CTL control-ran:$(( DEN_CTL_RAN > 0 ))"
assert_eq "denied: a call denied twice is one journal line, and the ledger still counts every denial" \
  "start-lines:1 lines:6 ledger:7" "start-lines:$DEN_START lines:$DEN_ALL ledger:$DEN_LEDGER"
assert_eq "denied: a denial with no path names the tool, and never its input" \
  "bare:1 input:0" "bare:$DEN_BARE input:$DEN_INPUT"
assert_eq "denied: a path the session chose cannot forge a field or a line of the journal" \
  "named:3 forged-fields:0" "named:$DEN_FORGED_NAMED forged-fields:$DEN_FORGED_FIELDS"
rm -f "$DEN_COUNT"
cat > "$OUTSIDE/stub/claude" <<'STUB'
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# --- the hat's boundary: a session that writes outside its writes: stops the line ------------
# The reviewer of SQ-115 wrote a scratch test into the code tree three times and the runner only
# warned (REVIEW-EDITED-CODE). Since the 2026-09-03 spec the runner reads the hat's `writes:` and
# a path outside it — committed OR left dirty — arms HAT_CROSSED_WHY, which the one door
# (hat_crossed_escalation) turns into rc 3 and a `hat-crossed` ledger row AFTER the session row.
# `--phase REVIEW` forces the phase: the fixture is stalled at EXEC and the reviewer is the hat
# whose writes: is narrow (the executor writes anywhere).
echo "== hat boundary: the reviewer that edits code stops the line =="
: > "$LEDGER"
HAT_PLOG="$FIX/.sdd/logs/$MISSION/pipeline.log"
hat_stub() {   # hat_stub <path the session writes, relative to the repo> <commit|leave> [fire on]
  local fire="${3:-1}"
  cat > "$OUTSIDE/stub/claude" <<STUB
n=\$(( \$(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$OUTSIDE/hat-count"
if [ "\$n" -eq $fire ]; then
  mkdir -p "\$(dirname "$1")"
  printf 'probe\n' > "$1"
  if [ "$2" = commit ]; then git add -- "$1"; git commit -qm "chore: the session wrote $1"; fi
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
hat_rows() { jq -r -s '[.[] | select(.event == "blocked") | .kind] | join(",")' "$LEDGER" 2>/dev/null; }
hat_reset() { rm -f "$OUTSIDE/hat-count"; : > "$LEDGER"; : > "$HAT_PLOG" 2>/dev/null || true; }
hat_reset
hat_stub "src/zz-scratch-probe.test.ts" commit
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: a REVIEW session that commits a code file stops the line with rc 3" "3" "$rc"
assert_eq "hat: the escalation row is hat-crossed and comes after the session row" "session,blocked hat-crossed" \
  "$(jq -r -s '[.[0].event, .[1].event] | join(",")' "$LEDGER") $(hat_rows)"
assert_eq "hat: the pipeline log names the file" "1" \
  "$(grep -c 'HAT-CROSSED  REVIEW .*src/zz-scratch-probe.test.ts' "$HAT_PLOG")"
assert_eq "hat: one session, not two — the door is read before the inline retry" "1" "$(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0)"
git -C "$FIX" reset -q --hard HEAD~1; git -C "$FIX" clean -qfd

hat_reset
hat_stub "src/zz-scratch-probe.test.ts" leave
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: a file LEFT in the tree outside writes: is a crossing too" "3 hat-crossed" "$rc $(hat_rows)"
git -C "$FIX" clean -qfd; git -C "$FIX" checkout -q -- .

hat_reset
hat_stub "docs/handoffs/$MISSION/40-review-r1.md" commit
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: a review that writes only its own artifact is not accused" "0" "$(grep -c 'hat-crossed' <<< "$(hat_rows)")"
assert_eq "hat: …and the pipeline log carries no HAT-CROSSED" "0" "$(grep -c HAT-CROSSED "$HAT_PLOG")"
git -C "$FIX" reset -q --hard HEAD~1 2>/dev/null || true; git -C "$FIX" clean -qfd

# The human's own dirt is not the hat's crossing. hat_guard_arm snapshots `git status` before the
# session and hat_guard_check reads only what is NEW — a file left untracked before the phase
# opened must not stop the line and blame the reviewer. Committing that same file IS the hat's
# doing (it lands in the diff half), and the second half of the pair proves the guard still sees it.
hat_reset
printf 'the human was here first\n' > "$FIX/human-wip.txt"
hat_stub "docs/handoffs/$MISSION/40-review-r1.md" commit
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: a file the human left untracked BEFORE the session is not the hat's crossing" "0 0" \
  "$(grep -c 'hat-crossed' <<< "$(hat_rows)") $(grep -c HAT-CROSSED "$HAT_PLOG")"
git -C "$FIX" reset -q --hard HEAD~1 2>/dev/null || true; git -C "$FIX" clean -qfd -e human-wip.txt
hat_reset
printf 'the human was here first\n' > "$FIX/human-wip.txt"
cat > "$OUTSIDE/stub/claude" <<STUB
git add -A
git commit -qm "chore: the session swept the human's file into its commit"
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: …but the session that COMMITS that file crossed — the diff half still sees it" "3 hat-crossed" "$rc $(hat_rows)"
git -C "$FIX" reset -q --hard HEAD~1; git -C "$FIX" clean -qfd
# The DOCS hat no longer declares `.claude/rules/**` (20260928-os-achados-da-janela, finding 6):
# headless `claude -p` refuses Edit/Write there, and in SQ-145 and SQ-146 the session routed around
# the refusal with python through Bash — which this guard accepted, the path being in writes:. With
# it out, the same route is a crossing. The catalogue mutates bin/, not agents/: this assertion is
# what holds the cut in the hat's frontmatter.
hat_reset
hat_stub ".claude/rules/zz-probe.md" commit
"$SDD" run "$MISSION" --phase DOCS >/dev/null 2>&1; rc=$?
assert_eq "hat: a DOCS session that writes .claude/rules/ stops the line" "3 hat-crossed" "$rc $(hat_rows)"
git -C "$FIX" reset -q --hard HEAD~1; git -C "$FIX" clean -qfd
# Door 2 sits BEFORE the gate-pass branch: a retry that crosses its hat AND satisfies the gate
# still stops (the review of this branch found the door after the `continue`). DOCS is the phase:
# gate_DOCS reads one artifact, so the stub can satisfy it and cross in the same commit.
hat_reset
cat > "$OUTSIDE/stub/claude" <<STUB
n=\$(( \$(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$OUTSIDE/hat-count"
if [ "\$n" -eq 2 ]; then
  printf -- '---\nfase: DOCS\nstatus: done\n---\n# drift checklist\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| code | README | ✅ | abc |\n' > "docs/handoffs/$MISSION/45-docs.md"
  mkdir -p src; printf 'probe\n' > src/zz-door2.ts
  git add -A; git commit -qm "chore: the retry crossed and passed"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
"$SDD" run "$MISSION" --phase DOCS >/dev/null 2>&1; rc=$?
assert_eq "hat: door 2 — a retry that crosses AND passes the gate still stops" "3 2 session,session,blocked hat-crossed" \
  "$rc $(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0) $(jq -r -s '[.[].event] | join(",")' "$LEDGER") $(hat_rows)"
git -C "$FIX" reset -q --hard HEAD~1; git -C "$FIX" clean -qfd

# --- HAT_WRITES_EXTRA: the project's exception, proved by the line it does NOT stop -----------
# `writes:` is a constant of the KIT; the obligation that crosses it belongs to the TARGET. Measured
# on the pilot repo 2026-09-17: a QA session of 759 s / US$ 11,32 and a DOCS of 916 s / US$ 6,24
# died in BLOCKED doing exactly what their own repo's rules demanded — revise the case floor in the
# CI workflow when a spec is added, put the gotcha in .claude/napkin.md. The third occurrence was
# repaired by widening the hat for EVERY project, which is the list this key exists to stop.
echo "== hat boundary: the project's declared exception =="
hwx_cfg() {   # hwx_cfg <value|''> — the key alone on its own line, replacing any earlier one
  sed -i '/^HAT_WRITES_EXTRA=/d' "$FIX/.sdd/config.sh"
  [ -n "$1" ] && printf 'HAT_WRITES_EXTRA=%s\n' "$1" >> "$FIX/.sdd/config.sh"
  # COMMITTED before the run, and this is not tidiness. The stub below ends in `git add -A`, so a
  # config left dirty is swept into the session's own commit — and .sdd/config.sh is outside
  # sdd-docs's writes: too. The differential would then read `hat-crossed` in every regime, for a
  # path the fixture wrote rather than the one under test, and the key would look broken.
  git -C "$FIX" add -A >/dev/null 2>&1 || true
  git -C "$FIX" diff --cached --quiet || git -C "$FIX" commit -qm "chore(fixture): HAT_WRITES_EXTRA=${1:-<unset>}"
  return 0
}
# ONE stub for all three runs: a DOCS session that satisfies its own gate AND writes the CI
# workflow. Only the CONFIG LINE differs between the runs, which is what makes the three a
# differential instead of three unrelated observations — the house rule for "X behaves like Y".
hwx_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
printf -- '---\nfase: DOCS\nstatus: done\n---\n# drift checklist\n| Area | Doc | Status | Evidence |\n|---|---|---|---|\n| code | README | \xe2\x9c\x85 | abc |\n' > "docs/handoffs/$MISSION/45-docs.md"
mkdir -p .github/workflows
printf 'on: push\n' > .github/workflows/e2e-staging.yml
git add -A; git commit -qm "chore: the docs session revised the workflow its repo demands"
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
hwx_run() {   # hwx_run — "rc=<rc> kinds=<kinds|none>" for one DOCS run; the tree is put back after
  local rc=0 kinds
  hat_reset; hwx_stub
  # `--max-phases 1`, or the run that the key LETS THROUGH walks on to the next phase, where this
  # stub does nothing and the lap ends `no-progress` — an rc 3 about the fixture, not about the
  # frontier. Measured while writing this pair: the crossing was already gone and the assertion
  # still read red.
  "$SDD" run "$MISSION" --phase DOCS --max-phases 1 >/dev/null 2>&1 || rc=$?
  kinds="$(hat_rows)"
  printf 'rc=%s kinds=%s\n' "$rc" "${kinds:-none}"
  git -C "$FIX" reset -q --hard HEAD~1 >/dev/null 2>&1 || true
  git -C "$FIX" clean -qfd >/dev/null 2>&1 || true
}
hwx_cfg ''
hwx_without="$(hwx_run)"
hwx_plog_without="$(grep -c 'HAT_WRITES_EXTRA' "$HAT_PLOG" 2>/dev/null || true)"
hwx_cfg '"sdd-docs: .github/workflows/e2e-staging.yml"'
hwx_with="$(hwx_run)"
hwx_cfg '"sdd-qa: .github/workflows/e2e-staging.yml"'
hwx_other="$(hwx_run)"
hwx_cfg ''

# ⭐ THE DIFFERENTIAL. One session, one path, one config line apart: without the key the line stops
# with rc 3 and a hat-crossed row; with it the same session finishes clean. Two separate "it
# stopped" / "it passed" assertions would each be satisfied by a runner that always did one of them.
assert_eq "HAT_WRITES_EXTRA lets the declared path through, where the same session without it stops" \
  "rc=3 kinds=hat-crossed · rc=0 kinds=none" "$hwx_without · $hwx_with"
# ...and the sum is PER HAT. A key that named some OTHER hat's exception must not save this one:
# without this half, a hat_writes that appends the whole key to every hat reads green above, and
# one project's declaration would widen every phase of the pipeline.
assert_eq "a path declared for another hat does not save this one — the sum is per hat" \
  "rc=3 kinds=hat-crossed" "$hwx_other"
# The operator of the three measured occurrences had no way to learn the exception exists: the
# refusal named the paths and then sent them to widen the hat IN THE KIT, which is the repair that
# put PRODUCT.md into every project. The reason now carries the key.
assert_eq "the refusal names the remedy, so the operator does not widen the hat for everyone" "1" \
  "$hwx_plog_without"

# The status half reads names LITERAL: a mission-directory file with a space in its name, left
# uncommitted, must not read as outside (the line-mode porcelain C-quotes it; -z does not).
hat_reset
hat_stub "docs/handoffs/$MISSION/nota de drift.md" leave
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: a mission-directory file whose name has a SPACE, left uncommitted, is not a crossing" "0 0" \
  "$(grep -c 'hat-crossed' <<< "$(hat_rows)") $(grep -c HAT-CROSSED "$HAT_PLOG")"
git -C "$FIX" clean -qfd; git -C "$FIX" checkout -q -- .

# A hat the target never installed: the harness refuses an unknown --agent at startup, so the
# runner refuses first, names the fix, and spends no session.
hat_reset
rm -f "$FIX/.claude/agents/sdd-reviewer.md"
out="$( "$SDD" run "$MISSION" --phase REVIEW 2>&1 >/dev/null )"; rc=$?
assert_eq "hat: a hat missing from .claude/agents/ refuses the phase, names sdd install --force, spends nothing" "1 1 0" \
  "$rc $(grep -c 'sdd install --force' <<< "$out") $(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0)"
"$SDD" install --force >/dev/null 2>&1
git -C "$FIX" checkout -q -- . 2>/dev/null; git -C "$FIX" clean -qfd

hat_reset
hat_stub "src/zz-scratch-probe.test.ts" commit 2
"$SDD" run "$MISSION" --phase REVIEW >/dev/null 2>&1; rc=$?
assert_eq "hat: door 2 — the inline retry's crossing is caught by the retry's own read" "3 2 session,session,blocked" \
  "$rc $(cat "$OUTSIDE/hat-count" 2>/dev/null || echo 0) $(jq -r -s '[.[].event] | join(",")' "$LEDGER")"
git -C "$FIX" reset -q --hard HEAD~1; git -C "$FIX" clean -qfd
hat_reset
cat > "$OUTSIDE/stub/claude" <<'STUB'
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

echo "== reader: a target-repo session that edits the kit =="
FAKEKIT="$OUTSIDE/fakekit"
mkdir -p "$FAKEKIT"
cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$FAKEKIT/"
# And the kit's own ignore rules: the guard reads the kit through `git status`, which honours them,
# and regime 2c measures one of them (editor temp files are not the kit).
cp "$ROOT/.gitignore" "$FAKEKIT/"
# These guard probes start at the selected kit, including trees already dirty
# when the guard takes its first sample. The pin probe restores the real entry point.
sed -i 's/^  kit_pin_project "\$@"$/  :/' "$FAKEKIT/bin/sdd"
( cd "$FAKEKIT" && git init -q -b main && git config user.email "fixture@example.com" \
    && git config user.name "Fixture" && git add -A && git commit -qm "chore: the kit" \
    && git switch -q --detach ) >/dev/null

# The guard stubs edit the detached active checkout; main seeds the pin probe.
# The same four directories with NO `git init`, which is the whole difference: a kit installed as a
# plain copy is the world `autonomy_kit_stamp` warns about, and regime 6 is the only one that needs
# it. Built next to the checkout rather than derived from it so neither can drift into the other.
PLAINKIT="$OUTSIDE/plainkit"
mkdir -p "$PLAINKIT"
cp -r "$ROOT/bin" "$ROOT/templates" "$ROOT/config" "$ROOT/agents" "$PLAINKIT/"

# kitguard_world <dir> [kit] — a target repo sitting at EXEC with a `pending` increment. CALLED,
# never substituted: it cds and writes, and there is nothing here worth losing to a subshell.
kitguard_world() {
  local kit="${2:-$FAKEKIT}"
  mkdir -p "$1"
  ( cd "$1" || exit 1
    git init -q -b main
    git config user.email "fixture@example.com"
    git config user.name "Fixture"
    echo content > file.txt
    "$kit/bin/sdd" install >/dev/null
    cat > .sdd/config.sh <<'CFG'
PROJECT_NAME="kitguard"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
CFG
    mkdir -p "docs/handoffs/$MISSION"
    cat > "docs/handoffs/$MISSION/00-missao.md" <<'MIS'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
MIS
    : > "docs/handoffs/$MISSION/01-plano.md"
    # `pending`, not `blocked`: the Jidoka path escapes BEFORE opening a session, and this block
    # needs sessions to actually run. The increment never reaches `done`, so the gate fails, the
    # session moved nothing in THIS repo, and the runner spends its inline retry too — which is
    # the second half of regime 1: one divergence must be reported once, not once per session.
    cat > "docs/handoffs/$MISSION/checkpoint.md" <<'CK'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | `true` → 0 | pending | — |
CK
    git add -A && git commit -qm "chore: fixture mission" ) >/dev/null 2>&1
}

# The session that commits into the kit, on one chosen invocation. TWO files and not one, because
# they answer different questions: the COUNTER says how many sessions ran (every regime's floor,
# and the silent ones need it most), the MARK says a commit into a kit actually happened (the floor
# of the regimes that expect a warning). One file could not tell a control run apart from a fixture
# that stopped working.
#
# Files and not shell variables: the stub is a separate process per `claude` call, so nothing in it
# survives to the next one. Which call it fires on is a parameter because the four call sites of the
# guard are reached by different sessions — a stub that always fired first would leave three of them
# unmeasured, which is exactly what the sabotage pass caught before these regimes existed.
#
# `git add` of the ONE file it wrote, never `-A`: a blanket add inside a kit checkout would sweep up
# whatever else the run happened to drop there, and the assertion would stop being about the file
# the session actually wrote.
KIT_SESSION_COUNT="$OUTSIDE/kit-session-count"
KIT_COMMIT_MARK="$OUTSIDE/kit-commit-mark"
kitguard_stub() {   # kitguard_stub <repo to commit into, or "" for benign> [invocation to fire on]
  local fire="${2:-1}"
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ -n "$1" ] && [ "\$n" -eq $fire ]; then
  printf 'a finding the session had no business committing here\n' >> "$1/TODO.md"
  git -C "$1" add TODO.md
  git -C "$1" commit -qm "chore: the session wrote into the kit"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}

kitguard_reset()    { rm -f "$KIT_SESSION_COUNT" "$KIT_COMMIT_MARK"; : > "$LEDGER"; }
kitguard_touched()  { if [ -e "$KIT_COMMIT_MARK" ]; then printf 1; else printf 0; fi }
kitguard_sessions() { cat "$KIT_SESSION_COUNT" 2>/dev/null || printf 0; }
# kitguard_has <text> <fixed string> -> 1|0. A boolean and not a count, wherever the number is not
# the property: regime 6's projection prints one banner per phase, and pinning that number here
# would make the regime fail the day the phase list grows — an assertion about the wrong thing.
kitguard_has()      { if grep -qF "$2" <<< "$1"; then printf 1; else printf 0; fi }

# #311: a target session sees a real Git fast-forward of the kit. The session
# counter proves it reached the retry after a warning. A second change in that
# retry must still be detected.
kitguard_ff_history() (
  set -e
  local kit="$1" scenario="$2" seed before first other
  cd "$kit"
  git config user.name Fixture
  git config user.email fixture@example.com
  mkdir -p docs tests
  printf 'before\n' > docs/ff-journal.md
  printf 'old\n' > bin/ff-canary
  printf 'outside the allowed paths\n' > tests/ff-original.txt
  git add -- docs/ff-journal.md bin/ff-canary tests/ff-original.txt
  if [ "$scenario" = rename-source ]; then
    printf 'identical contents\n' > bin/ff-rename-left
    cp -- bin/ff-rename-left bin/ff-rename-right
    git add -- bin/ff-rename-left bin/ff-rename-right
  fi
  git commit -qm 'fixture: seed the kit'
  seed="$(git rev-parse HEAD)"

  case "$scenario" in
    sync|side-revert|sync-resolution|sync-foreign)
      git branch ff-side "$seed"
      if [ "$scenario" = sync-foreign ]; then
        git switch -qc ff-foreign "$seed"
        printf 'foreign behavior\n' > bin/ff-foreign
        git add -- bin/ff-foreign
        git commit -qm 'fixture: behavior from outside the starting history'
        other="$(git rev-parse HEAD)"
        git switch -q main
      fi
      printf 'already present on the kit base\n' > bin/ff-canary
      git commit -qam 'fixture: establish the behavior before the session'
      before="$(git rev-parse HEAD)"
      git switch -q ff-side
      printf 'documentation from the side branch\n' > docs/ff-side.md
      git add -- docs/ff-side.md
      git commit -qm 'fixture: document the side branch'
      if [ "$scenario" = side-revert ]; then
        printf 'intermediate behavior\n' > bin/ff-canary
        git commit -qam 'fixture: change behavior on the side branch'
        git show "$seed:bin/ff-canary" > bin/ff-canary
        git commit -qam 'fixture: restore behavior on the side branch'
      fi
      git merge -q --no-ff --no-commit "${other:-$before}"
      if [ "$scenario" = sync-resolution ]; then
        printf 'behavior introduced by the merge\n' > bin/ff-resolution
        git add -- bin/ff-resolution
      fi
      git commit -qm 'fixture: synchronize the side branch'
      git switch -qc ff-integration main
      git merge -q --no-ff -m 'fixture: integrate the docs branch' ff-side
      first="$(git rev-parse HEAD)"
      ;;
    *)
      before="$seed"
      git switch -qc ff-integration
      printf 'first documentation change\n' > docs/ff-doc.md
      git add -- docs/ff-doc.md
      git commit -qm 'fixture: update documentation'
      first="$(git rev-parse HEAD)"
      printf 'record a finding\n' > TODO.md
      printf 'todo-findings 1\n' > tests/health-baseline.txt
      git add -- TODO.md tests/health-baseline.txt
      git commit -qm 'fixture: update the backlog and its baseline'
      case "$scenario" in
        bin|agents|templates|config|tests)
          printf 'outside the allowed paths\n' > "$scenario/ff-forbidden"
          git add -- "$scenario/ff-forbidden"
          git commit -qm 'fixture: change a protected path'
          ;;
        todo-slot|baseline-slot)
          local slot=TODO.md
          if [ "$scenario" = baseline-slot ]; then slot=tests/health-baseline.txt; fi
          git rm -q -- "$slot"
          mkdir -- "$slot"
          printf 'child of an exact path\n' > "$slot/note.md"
          git add -- "$slot"
          git commit -qm 'fixture: replace an exact file with a directory'
          ;;
        docs-root)
          git rm -qr -- docs
          printf 'root file called docs\n' > docs
          git add -- docs
          git commit -qm 'fixture: replace the docs directory with a root file'
          ;;
        rename)
          git mv -- tests/ff-original.txt docs/ff-original.txt
          git commit -qm 'fixture: rename a path into docs'
          ;;
        revert)
          printf 'intermediate behavior\n' > bin/ff-canary
          git commit -qam 'fixture: change behavior'
          git show "$seed:bin/ff-canary" > bin/ff-canary
          git commit -qam 'fixture: restore behavior'
          ;;
      esac
      ;;
  esac

  git update-ref refs/remotes/origin/ff-first "$first"
  git update-ref refs/remotes/origin/main HEAD
  git switch -q main
  case "$scenario" in
    rename-source) git mv -- bin/ff-rename-left docs/ff-rename-target ;;
    dirty-kept|dirty-edit|dirty-and-ff|index-error)
      printf 'uncommitted before the session\n' >> docs/ff-journal.md
      ;;
  esac
  test "$(git rev-parse HEAD)" = "$before"
)

kitguard_ff_case() {
  local scenario="$1" expected="$2" kit="$OUTSIDE/ff-kit-$1" target="$OUTSIDE/ff-target-$1"
  local before after want rc=0 setup_rc=0 log transcript expected_counts real_git
  local flag="$OUTSIDE/ff-status-error-$1" shim="$OUTSIDE/ff-shim-$1"
  git clone -q --shared -b main "$FAKEKIT" "$kit" || { fail "kit-guard FF $scenario could not clone the kit"; return; }
  kitguard_ff_history "$kit" "$scenario" > "$OUTSIDE/ff-history-$scenario.log" 2>&1
  setup_rc=$?
  if [ "$setup_rc" -ne 0 ]; then fail "kit-guard FF $scenario could not prepare its history"; return; fi
  git -C "$kit" switch -q --detach || { fail "kit-guard FF $scenario could not detach the active kit"; return; }
  before="$(git -C "$kit" rev-parse HEAD)"
  want="$(git -C "$kit" rev-parse origin/main)"
  if [[ "$scenario" == dirty-edit || "$scenario" == stationary-error || "$scenario" == root-error ]]; then want="$before"; fi
  kitguard_world "$target" "$kit" || { fail "kit-guard FF $scenario could not prepare the target"; return; }
  kitguard_reset
  real_git="$(command -v git)"
  mkdir -p "$shim"
  cat > "$shim/git" <<STUB
#!/usr/bin/env bash
if [ -e "$flag" ] && [ "\${1:-}" = -C ] && [ "\${2:-}" = "$kit" ]; then
  if [ "$scenario" = late-dirty ] && [ "\${3:-}" = --no-replace-objects ] &&
     [ "\${4:-}" = rev-parse ] && [ "\${5:-}" = --verify ] && [ ! -e "$shim/late-edit" ]; then
    printf 'changed after the tree read\n' >> "$kit/bin/ff-canary"
    : > "$shim/late-edit"
  fi
  if [ "$scenario" = root-error ] && [ -e "$shim/root-armed" ] && [ "\${3:-}" = rev-parse ] && [ "\${4:-}" = --show-toplevel ]; then
    : > "$shim/root-read-failed"
    exit 97
  fi
  case "$scenario:\${3:-}" in
    status-error:status|stationary-error:status|root-error:status|index-error:ls-files)
      : > "$shim/read-failed"
      exit 97
      ;;
  esac
fi
exec "$real_git" "\$@"
STUB
  chmod +x "$shim/git"
  if [[ "$scenario" == index-error || "$scenario" == stationary-error || "$scenario" == root-error ]]; then : > "$flag"; fi

  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
set -euo pipefail
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  case "$scenario" in
    labelled) git -C "$kit" merge -q --ff-only origin/main ;;
    reset) git -C "$kit" reset -q --hard origin/main ;;
    two|session-then-ff)
      if [ "$scenario" = two ]; then
        env -u GIT_REFLOG_ACTION git -C "$kit" merge -q --ff-only origin/ff-first
        env -u GIT_REFLOG_ACTION git -C "$kit" merge -q --ff-only origin/main
      else
        git -C "$kit" merge -q --ff-only origin/ff-first
        env -u GIT_REFLOG_ACTION git -C "$kit" merge -q --ff-only origin/main
      fi
      ;;
    stationary-error) : ;;
    root-error) : > "$shim/root-armed" ;;
    dirty-edit)
      printf 'edited during the session\n' >> "$kit/docs/ff-journal.md"
      ;;
    *)
      env -u GIT_REFLOG_ACTION git -C "$kit" merge -q --ff-only origin/main
      case "$scenario" in
        dirty-and-ff) printf 'edited during the session\n' >> "$kit/docs/ff-journal.md" ;;
        late-dirty) : > "$flag" ;;
        rename-source)
          git -C "$kit" reset -q HEAD -- bin/ff-rename-left docs/ff-rename-target
          git -C "$kit" restore --worktree -- bin/ff-rename-left
          rm -- "$kit/bin/ff-rename-right"
          git -C "$kit" add -A -- bin/ff-rename-right docs/ff-rename-target
          ;;
        no-journal) chmod 000 "$target/.sdd/logs/$MISSION/pipeline.log" ;;
        no-reflog) git -C "$kit" reflog expire --expire=all --all ;;
        missing-anchor) git -C "$kit" reflog delete --rewrite 'HEAD@{1}' ;;
        status-error) printf 'the status read must prove this state\n' >> "$kit/docs/ff-journal.md"; : > "$flag" ;;
      esac
      ;;
  esac
  : > "$KIT_COMMIT_MARK"
elif [ "$scenario" = next-change ] && [ "\$n" -eq 2 ]; then
  printf 'edited during the retry\n' >> "$kit/docs/ff-journal.md"
fi
cat "$STREAM_SAMPLE"
STUB
  chmod +x "$OUTSIDE/stub/claude"
  transcript="$(cd "$target" && PATH="$shim:$PATH" "$kit/bin/sdd" run "$MISSION" 2>&1)" || rc=$?
  log="$(cat "$target/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
  after="$(git -C "$kit" rev-parse HEAD)"
  assert_eq "kit-guard FF $scenario exercises the planned operation" "1 $want" "$(kitguard_touched) $after"
  case "$expected" in
    warn) expected_counts="2 1 0 0" ;;
    warn-terminal) expected_counts="2 0 0 0" ;;
    next-stop) expected_counts="2 1 1 1" ;;
    stop) expected_counts="1 0 1 1" ;;
  esac
  assert_eq "kit-guard FF $scenario classifies the divergence and controls continuation"     "$expected_counts"     "$(kitguard_sessions) $(grep -cF '  KIT-DOCS-FF  ' <<< "$log") $(grep -cF '  KIT-TOUCHED  ' <<< "$log") $(jq -s '[.[] | select(.kind=="kit-touched")] | length' "$LEDGER")"
  if [ "$expected" = warn ] || [ "$expected" = next-stop ]; then
    assert_eq "kit-guard FF $scenario names the phase and both heads"       1 "$(kitguard_has "$log" "KIT-DOCS-FF  EXEC  kit_before=$before kit_after=$after")"
  fi
  if [ "$expected" != stop ]; then
    assert_eq "kit-guard FF $scenario emits the warning only once"       1 "$(grep -cF 'external documentation fast-forward' <<< "$transcript")"
  fi
  if [ "$expected" = stop ] || [ "$expected" = next-stop ]; then
    assert_eq "kit-guard FF $scenario keeps the stop exit code" 3 "$rc"
  fi
  if [[ "$scenario" == stationary-error || "$scenario" == root-error ]]; then
    assert_eq "kit-guard FF refuses equal values when status reads fail" \
      1 "$(kitguard_has "$transcript" 'could not be verified')"
  fi
  case "$scenario" in
    late-dirty)
      assert_eq "kit-guard FF late-dirty witnesses the write during ref discovery" \
        1 "$(test -e "$shim/late-edit" && printf 1 || printf 0)"
      assert_eq "kit-guard FF late-dirty names the changed kit file" \
        1 "$(kitguard_has "$log" 'bin/ff-canary')"
      ;;
    rename-source)
      assert_eq "kit-guard FF rename-source witnesses the new staged source" \
        1 "$(git -C "$kit" status --porcelain --renames | grep -cFx 'R  bin/ff-rename-right -> docs/ff-rename-target')"
      ;;
    no-journal)
      assert_eq "kit-guard FF no-journal witnesses the append failure" \
        1 "$(kitguard_has "$transcript" 'the pipeline journal at')"
      assert_eq "kit-guard FF no-journal keeps both heads in the warning" \
        1 "$(kitguard_has "$transcript" "kit_before=$before kit_after=$after")"
      ;;
    docs-root)
      assert_eq "kit-guard FF docs-root witnesses the tree replaced by a blob" \
        "tree blob" "$(git -C "$kit" cat-file -t "$before:docs") $(git -C "$kit" cat-file -t "$after:docs")"
      ;;
    root-error)
      assert_eq "kit-guard FF root-error witnesses the missing root and status reads" \
        "1 1" "$(test -e "$shim/root-read-failed" && printf 1 || printf 0) $(test -e "$shim/read-failed" && printf 1 || printf 0)"
      ;;
    status-error|index-error|stationary-error)
      assert_eq "kit-guard FF $scenario witnesses the failed read" 1 "$(test -e "$shim/read-failed" && printf 1 || printf 0)"
      ;;
    dirty-edit|dirty-and-ff|next-change)
      if [ "$expected" = stop ]; then
        assert_eq "kit-guard FF $scenario names the edited journal"           1 "$(kitguard_has "$log" 'docs/ff-journal.md (content changed)')"
      else
        assert_eq "kit-guard FF $scenario names the journal edited in the retry"           1 "$(kitguard_has "$log" 'docs/ff-journal.md')"
      fi
      ;;
  esac
}

kit_ff_fails_before="$fails"
for kit_ff_case in clean dirty-kept sync; do kitguard_ff_case "$kit_ff_case" warn; done
for kit_ff_case in labelled reset two session-then-ff no-reflog missing-anchor status-error index-error stationary-error root-error \
    bin agents templates config tests docs-root todo-slot baseline-slot \
    rename rename-source revert side-revert sync-resolution sync-foreign \
    dirty-edit dirty-and-ff late-dirty; do
  kitguard_ff_case "$kit_ff_case" stop
done
kitguard_ff_case no-journal warn-terminal
kitguard_ff_case next-change next-stop
if [ "$fails" -eq "$kit_ff_fails_before" ]; then pass "kit-guard: external docs fast-forward matrix"; fi

# 1. THE INCIDENT. Exactly one KIT-TOUCHED for one divergence — not one per session, and
#    `sessions:2` is what makes that sentence mean something: the retry guarantees there were two.
#    `kit_before` and `kit_after` are demanded DIFFERENT: a line that printed the same stamp twice
#    would satisfy "a line exists" while saying nothing.
kitguard_reset
KGT="$OUTSIDE/kitguard-target"
kitguard_world "$KGT"
kitguard_stub "$FAKEKIT"
KG1_ERR="$( cd "$KGT" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >"$OUTSIDE/kg1.out" )"; KG1_RC=$?
KG1_OUT="$(cat "$OUTSIDE/kg1.out" 2>/dev/null || true)"
KG1_LOG="$(cat "$KGT/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
KG1_BEFORE="$(grep -oE 'kit_before=[^ ]+' <<< "$KG1_LOG" | head -1)"
KG1_AFTER="$(grep -oE 'kit_after=[^ ]+' <<< "$KG1_LOG" | head -1)"
assert_eq "kit-guard: a session that edits the kit during another repo's mission is warned once and journalled once" \
  "sessions:1 moved:1 lines:1 warns:1 phase:EXEC differ:1 rc:3 kind:kit-touched" \
  "sessions:$(kitguard_sessions) moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG1_LOG") warns:$(grep -c 'changed during' <<< "$KG1_ERR") phase:$(grep -oE 'KIT-TOUCHED[[:space:]]+[A-Z]+' <<< "$KG1_LOG" | head -1 | awk '{print $2}') differ:$([ "${KG1_BEFORE#kit_before=}" != "${KG1_AFTER#kit_after=}" ] && echo 1 || echo 0) rc:$KG1_RC kind:$(hat_rows)"
# Issue #139: the row says what the runner MEASURED — the kit moved during the phase — and that who
# moved it was not measured. Both kit-touched rows of the real ledger were a human working on the
# kit, one of them with no commit at all, and the old tail blamed "a session committing outside its
# mission's repo"; the old remedy sent that human to undo their own work. Three terms, so a reworded
# accusation, a dropped admission and a generic remedy each turn one of them.
KG1_WHY="$(jq -r -s '[.[] | select(.event == "blocked" and .kind == "kit-touched") | .gate_why] | first // ""' "$LEDGER" 2>/dev/null)"
# ⚠️ DECLARED LIMIT (D15), measured in 20261003-lote-3-a-catraca-desce: the ledger caps gate_why at
# 200 characters and KIT_TOUCHED_WHY opens with the kit's PATH, so the `unmeasured` term below reads
# a sentence that sits past the path. The fixture kit lives under $TMPDIR: with /tmp the sentence
# ends near character 140; with a TMPDIR of 98 characters it fell past the cap and this assertion
# went red in all ten controls of a catalogue run. It fails CLOSED and the kit at its real path
# keeps ~60 characters of slack, so it is a limit, not a backlog item — run the suite with a short
# TMPDIR, or unset it.
assert_eq "kit-guard: the row admits the editor was not measured, accuses no session, and the remedy names both readings" \
  "unmeasured:1 accuses:0 remedy:1" \
  "unmeasured:$(kitguard_has "$KG1_WHY" 'who edited it was not measured') accuses:$(kitguard_has "$KG1_WHY" 'a session committing') remedy:$(kitguard_has "$KG1_OUT" 'If that was you working on the kit')"

# 2. CONTROL. The same run, same sessions, same everything — with a session that leaves the kit
#    alone. Without this term the guard could be a line printed unconditionally; without the
#    `sessions:2` FLOOR the term itself is satisfied by a run that never happened, which is the
#    measured hole this regime carried when it shipped.
kitguard_reset
KGC="$OUTSIDE/kitguard-control"
kitguard_world "$KGC"
kitguard_stub ""
KG2_ERR="$( cd "$KGC" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )"
KG2_LOG="$(cat "$KGC/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "kit-guard: a session that leaves the kit alone is not accused of anything" \
  "sessions:2 moved:0 lines:0 warns:0" \
  "sessions:$(kitguard_sessions) moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG2_LOG") warns:$(grep -c 'changed during' <<< "$KG2_ERR")"

# 1b. WHAT MOVED (#233). The BLOCKED line names the commit the kit gained, so the human reading it
#     does not have to open the kit to find out what happened under the run. Read off stderr, where
#     `bad` writes the whole reason: the ledger caps gate_why at 200 characters.
assert_eq "kit-guard: the BLOCKED line names the commit the kit gained during the phase" "1" \
  "$(grep -c 'what changed: commits: [0-9a-f]* chore: the session wrote into the kit' <<< "$KG1_ERR")"

# 2b. THE KIT WAS ALREADY DIRTY (#233). The stamp is `<sha>|<dirty>`, so dirty -> dirty on the same
#     sha compared equal and a kit someone was already editing could be edited again in silence —
#     measured on the sales_quote. DIFFERENTIAL, one pre-dirty kit and two sessions: the one that
#     edits the SAME already-modified file again (porcelain gives the identical ` M TODO.md` line
#     before and after, so only the content can tell) has to stop the line and name the path; the
#     one that leaves the kit alone has to say nothing, or the human editing the kit pays a stop on
#     every phase. `same:1` is the witness that the stamps agree, so the regime really is the one
#     the stamp cannot see. TODO.md is tracked in the fake kit since regime 1 committed it. The
#     benign run ends on no-progress (rc 3 too, its session moved nothing) — `kind` tells them apart.
kitguard_dirty_stub() {   # kitguard_dirty_stub <file to append to, or "" for benign>
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ -n "$1" ] && [ "\$n" -eq 1 ]; then
  printf 'the session edits the already-dirty file once more\n' >> "$1"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_dirty_run() {   # kitguard_dirty_run <target dir> <file or ""> — sessions, lines, rc, stamps, named
  local err log rc=0 before after
  kitguard_reset
  kitguard_world "$1"
  printf 'the human is editing the kit\n' >> "$FAKEKIT/TODO.md"
  kitguard_dirty_stub "$2"
  err="$( cd "$1" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || rc=$?
  log="$(cat "$1/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
  before="$(grep -oE 'kit_before=[^ ]+' <<< "$log" | head -1)"; after="$(grep -oE 'kit_after=[^ ]+' <<< "$log" | head -1)"
  printf 'sessions:%s lines:%s rc:%s kind:%s same:%s named:%s' "$(kitguard_sessions)" "$(grep -c 'KIT-TOUCHED' <<< "$log")" "$rc" "$(hat_rows)" \
    "$([ -n "$before" ] && [ "${before#kit_before=}" = "${after#kit_after=}" ] && echo 1 || echo 0)" \
    "$(grep -c 'what changed: paths: .M TODO.md (content changed)' <<< "$err")"
  git -C "$FAKEKIT" checkout -q -- TODO.md
}
assert_eq "kit-guard: a kit already dirty and edited again stops the line and names the path, and left alone it is silent" \
  "sessions:1 lines:1 rc:3 kind:kit-touched same:1 named:1|sessions:2 lines:0 rc:3 kind:no-progress same:0 named:0" \
  "$(kitguard_dirty_run "$OUTSIDE/kitguard-dirty-edit" "$FAKEKIT/TODO.md")|$(kitguard_dirty_run "$OUTSIDE/kitguard-dirty-alone" "")"

# 2c. AN EDITOR'S TEMP FILE IS NOT THE KIT (final review of 20261006-lote-5-o-que-o-lote-4-deixou).
#     The tree term of 2b digests every untracked, non-ignored path, and vim rewrites its swap file
#     every few seconds of TYPING, with nothing saved: a human with the kit's TODO.md open in a dirty
#     kit would stop a target's run without saving anything — wider than the "saves a file" the
#     human accepted. The kit's .gitignore lists the editor temp files, so `git status` (and both
#     terms of the guard) never see them. Same pre-dirty kit as 2b; the session rewrites
#     `.TODO.md.swp` and nothing else, and has to end like the benign run. `swap:written` is the
#     witness that the session really wrote the file. The rule lives in .gitignore, which no mutant
#     reaches: this assertion is its whole sensor.
kg_swap="$FAKEKIT/.TODO.md.swp"
kg_swap_out="$(kitguard_dirty_run "$OUTSIDE/kitguard-dirty-swap" "$kg_swap")"
assert_eq "kit-guard: an editor's swap file rewritten in a dirty kit is not the kit, and stops nothing" \
  "sessions:2 lines:0 rc:3 kind:no-progress same:0 named:0 swap:written" \
  "$kg_swap_out swap:$(grep -qF 'the session edits the already-dirty file once more' "$kg_swap" 2>/dev/null && echo written || echo missing)"
rm -f "$kg_swap"

# 2d. A PATH DIRTY BEFORE THE PHASE AND CLEAN AFTER IS NAMED (final review of
#     20261006-lote-5-o-que-o-lote-4-deixou, findings 6 and 8). The kit is dirty in three places —
#     TODO.md modified, `zz.md` and `notes<TAB>draft.md` untracked — and the session puts all three
#     back. The stamp moves (dirty -> clean), so the line stops in every version of the guard; what
#     this regime measures is the REASON. Three rules, one mutant each: the `(no longer dirty)`
#     clause exists at all; it follows git's order, which is the tree before, and not awk's hash
#     order (mawk walks these three keys as notes, zz, TODO — measured); and the key runs to the
#     LAST tab, the separator kit_guard_tree writes, so a tab inside a name does not cut it to
#     `notes`. `clean:1` is the witness that the session really put the kit back.
kitguard_clean_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  git -C "$FAKEKIT" checkout -q -- TODO.md
  rm -f "$FAKEKIT/zz.md" "$FAKEKIT/notes"\$'\t'"draft.md"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kg_tabbed="$FAKEKIT/notes"$'\t'"draft.md"
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-clean"
printf 'the human is editing the kit\n' >> "$FAKEKIT/TODO.md"
printf 'scratch\n' > "$FAKEKIT/zz.md"
printf 'scratch\n' > "$kg_tabbed"
kitguard_clean_stub
kg_clean_rc=0
kg_clean_err="$( cd "$OUTSIDE/kitguard-dirty-clean" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_clean_rc=$?
assert_eq "kit-guard: a kit path dirty before the phase and clean after is named whole, in git's order" \
  "sessions:1 rc:3 kind:kit-touched named:1 clean:1" \
  "sessions:$(kitguard_sessions) rc:$kg_clean_rc kind:$(hat_rows) named:$(grep -cF "paths: TODO.md (no longer dirty), notes"$'\t'"draft.md (no longer dirty), zz.md (no longer dirty)" <<< "$kg_clean_err") clean:$([ -z "$(git -C "$FAKEKIT" status --porcelain)" ] && echo 1 || echo 0)"
rm -f "$FAKEKIT/zz.md" "$kg_tabbed"
git -C "$FAKEKIT" checkout -q -- TODO.md

# 2e. THE MODE OF AN ALREADY-DIRTY PATH (Codex review of PR #237). The kit's TODO.md is already
#     modified, and the session changes only its executable bit: porcelain still says ` M TODO.md`
#     and the content digest is the same, so the tree compared equal and the guard said nothing.
#     The executable bit is the one mode git tracks for a regular file (100644/100755), and the
#     tree now carries it beside the digest; the reason names the change as a mode change, not a
#     content one. `x:1` is the witness that the session really flipped the bit.
kitguard_mode_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  chmod +x "$FAKEKIT/TODO.md"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-mode"
printf 'the human is editing the kit\n' >> "$FAKEKIT/TODO.md"
kitguard_mode_stub
kg_mode_rc=0
kg_mode_err="$( cd "$OUTSIDE/kitguard-dirty-mode" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_mode_rc=$?
assert_eq "kit-guard: a kit path already dirty whose executable bit alone changes stops the line, named as a mode change" \
  "sessions:1 rc:3 kind:kit-touched named:1 x:1" \
  "sessions:$(kitguard_sessions) rc:$kg_mode_rc kind:$(hat_rows) named:$(grep -c 'paths: .M TODO.md (mode changed)' <<< "$kg_mode_err") x:$([ -x "$FAKEKIT/TODO.md" ] && echo 1 || echo 0)"
chmod -x "$FAKEKIT/TODO.md"
git -C "$FAKEKIT" checkout -q -- TODO.md

# 2f. A SYMLINK IS ITS TARGET TEXT, NOT THE FILE IT POINTS AT (3rd Codex review of PR #237). The
#     kit tracks `link -> a.txt`; the human has already retargeted it to `b.txt`, and the session
#     retargets it to `c.txt`, which has b's content and mode. Porcelain stays ` M link`, and a
#     digest that FOLLOWS the link hashed b and then c — the same bytes — so the trees compared
#     equal and the guard said nothing. Git stores a symlink as its target text (mode 120000), and
#     the tree now does too. The fixture commits into the fake kit and is reset to the commit
#     before it afterwards, so the regimes below see the kit they always saw. `c:1` is the witness.
kg_link_base="$(git -C "$FAKEKIT" rev-parse HEAD)"
( cd "$FAKEKIT" && printf 'same\n' > a.txt && printf 'same\n' > b.txt && printf 'same\n' > c.txt \
    && ln -s a.txt link && git add a.txt b.txt c.txt link && git commit -qm "fixture: a tracked symlink" ) >/dev/null
kitguard_link_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  ln -sfn c.txt "$FAKEKIT/link"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-link"
ln -sfn b.txt "$FAKEKIT/link"
kitguard_link_stub
kg_link_rc=0
kg_link_err="$( cd "$OUTSIDE/kitguard-dirty-link" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_link_rc=$?
assert_eq "kit-guard: an already-dirty symlink retargeted to an identical file stops the line and names the link" \
  "sessions:1 rc:3 kind:kit-touched named:1 c:1" \
  "sessions:$(kitguard_sessions) rc:$kg_link_rc kind:$(hat_rows) named:$(grep -c 'paths: .M link (content changed)' <<< "$kg_link_err") c:$([ "$(readlink "$FAKEKIT/link")" = c.txt ] && echo 1 || echo 0)"
git -C "$FAKEKIT" reset -q --hard "$kg_link_base"

# 2g. THE INDEX OF AN ALREADY-DIRTY PATH (4th Codex review of PR #237). The kit's TODO.md has a
#     staged change and an unstaged one (`MM`), and the session replaces only the blob in the
#     INDEX. Porcelain stays `MM TODO.md` and the worktree file is untouched, so a tree of the
#     worktree alone compared equal — while the next commit in the kit would carry the session's
#     content. The tree now carries the index blob of each dirty path too: HEAD is in the stamp, so
#     the guard reads the three places git keeps a path. `mm:1` is the witness that the status
#     really stayed `MM` and the session's blob is the one staged.
kitguard_index_stub() {   # kitguard_index_stub blob|mode — what the session replaces in the index
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  if [ "$1" = mode ]; then
    git -C "$FAKEKIT" update-index --cacheinfo "100755,\$(git -C "$FAKEKIT" rev-parse :TODO.md),TODO.md"
  else
    blob="\$(printf 'staged by the session\n' | git -C "$FAKEKIT" hash-object -w --stdin)"
    git -C "$FAKEKIT" update-index --cacheinfo "100644,\$blob,TODO.md"
  fi
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-index"
printf 'staged by the human\n' >> "$FAKEKIT/TODO.md"
git -C "$FAKEKIT" add TODO.md
printf 'unstaged by the human\n' >> "$FAKEKIT/TODO.md"
kitguard_index_stub blob
kg_index_rc=0
kg_index_err="$( cd "$OUTSIDE/kitguard-dirty-index" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_index_rc=$?
kg_index_mm="$( [ "$(git -C "$FAKEKIT" status --porcelain -- TODO.md)" = "MM TODO.md" ] \
  && [ "$(git -C "$FAKEKIT" show :TODO.md)" = "staged by the session" ] && echo 1 || echo 0 )"
assert_eq "kit-guard: a session that replaces only the staged blob of an already-dirty kit path stops the line, named as an index change" \
  "sessions:1 rc:3 kind:kit-touched named:1 mm:1" \
  "sessions:$(kitguard_sessions) rc:$kg_index_rc kind:$(hat_rows) named:$(grep -c 'paths: MM TODO.md (index changed)' <<< "$kg_index_err") mm:$kg_index_mm"
git -C "$FAKEKIT" checkout -q HEAD -- TODO.md

# 2h. THE STAGED MODE OF AN ALREADY-DIRTY PATH — the same place, the other half of its identity. The
#     session flips only the executable bit of the INDEX entry, by `--cacheinfo` with the blob it
#     already had: `update-index --chmod=+x <path>` would re-read the worktree file and stage its
#     content too, and the probe would then measure the blob again (measured: the mutant that drops
#     the mode survived that version). The worktree is untouched and not executable, porcelain stays
#     `MM`, and a tree that kept the staged blob alone compared equal. `mm:1` is the witness: status
#     `MM`, staged mode 100755, staged blob the one from before the session, worktree not executable.
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-index-mode"
printf 'staged by the human\n' >> "$FAKEKIT/TODO.md"
git -C "$FAKEKIT" add TODO.md
printf 'unstaged by the human\n' >> "$FAKEKIT/TODO.md"
kg_ixmode_blob="$(git -C "$FAKEKIT" rev-parse :TODO.md)"
kitguard_index_stub mode
kg_ixmode_rc=0
kg_ixmode_err="$( cd "$OUTSIDE/kitguard-dirty-index-mode" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_ixmode_rc=$?
kg_ixmode_mm="$( [ "$(git -C "$FAKEKIT" status --porcelain -- TODO.md)" = "MM TODO.md" ] \
  && [ "$(git -C "$FAKEKIT" ls-files -s -- TODO.md | cut -c1-6)" = 100755 ] \
  && [ "$(git -C "$FAKEKIT" rev-parse :TODO.md)" = "$kg_ixmode_blob" ] && [ ! -x "$FAKEKIT/TODO.md" ] && echo 1 || echo 0 )"
assert_eq "kit-guard: a session that flips only the staged mode of an already-dirty kit path stops the line, named as an index change" \
  "sessions:1 rc:3 kind:kit-touched named:1 mm:1" \
  "sessions:$(kitguard_sessions) rc:$kg_ixmode_rc kind:$(hat_rows) named:$(grep -c 'paths: MM TODO.md (index changed)' <<< "$kg_ixmode_err") mm:$kg_ixmode_mm"
git -C "$FAKEKIT" checkout -q HEAD -- TODO.md

# 2i. A KIT PATH THAT BEGINS WITH `-` (5th Codex review of PR #237). The digests come from ONE
#     `xargs md5sum` over every dirty regular file, and a name like `-dash.md` reached it as an
#     option: md5sum refused the batch and printed no digest at all, so every dirty path read `-`
#     before and after, and an edit to any of them went unseen. The fixture commits the file into the
#     fake kit and resets to the commit before it afterwards, as 2f does. `d:1` is the witness that
#     the session's line really landed in `-dash.md`.
kg_dash_base="$(git -C "$FAKEKIT" rev-parse HEAD)"
( cd "$FAKEKIT" && printf 'tracked\n' > ./-dash.md && git add -- -dash.md && git commit -qm "fixture: a name that begins with a dash" ) >/dev/null
kitguard_dash_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  printf 'edited by the session\n' >> "$FAKEKIT/-dash.md"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-dash"
printf 'edited by the human\n' >> "$FAKEKIT/-dash.md"
kitguard_dash_stub
kg_dash_rc=0
kg_dash_err="$( cd "$OUTSIDE/kitguard-dirty-dash" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_dash_rc=$?
assert_eq "kit-guard: a kit path whose name begins with a dash, already dirty and edited again, stops the line and is named" \
  "sessions:1 rc:3 kind:kit-touched named:1 d:1" \
  "sessions:$(kitguard_sessions) rc:$kg_dash_rc kind:$(hat_rows) named:$(grep -c 'paths: .M -dash.md (content changed)' <<< "$kg_dash_err") d:$(grep -c 'edited by the session' "$FAKEKIT/-dash.md")"
git -C "$FAKEKIT" reset -q --hard "$kg_dash_base"

# 2j. A KIT PATH WITH A BACKSLASH IN ITS NAME (6th Codex review of PR #237). GNU md5sum ESCAPES such
#     a record — a leading `\`, and `\\` for each backslash in the name — and the parser read it by
#     position: neither the digest nor the path came out, the file read `-` before and after, and an
#     edit to it went unseen. The fixture commits the file and resets afterwards, as 2f and 2i do.
#     `b:1` is the witness that the session's line really landed in the file. Since #240 the tree
#     publishes every name encoded the way md5sum escapes one, so the reason names `back\\slash.md`.
kg_bs_name='back\slash.md'
kg_bs_base="$(git -C "$FAKEKIT" rev-parse HEAD)"
( cd "$FAKEKIT" && printf 'tracked\n' > "$kg_bs_name" && git add -- "$kg_bs_name" && git commit -qm "fixture: a name with a backslash" ) >/dev/null
kitguard_bs_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  printf 'edited by the session\n' >> '$FAKEKIT/$kg_bs_name'
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-dirty-backslash"
printf 'edited by the human\n' >> "$FAKEKIT/$kg_bs_name"
kitguard_bs_stub
kg_bs_rc=0
kg_bs_err="$( cd "$OUTSIDE/kitguard-dirty-backslash" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_bs_rc=$?
assert_eq "kit-guard: a kit path with a backslash in its name, already dirty and edited again, stops the line and is named" \
  "sessions:1 rc:3 kind:kit-touched named:1 b:1" \
  "sessions:$(kitguard_sessions) rc:$kg_bs_rc kind:$(hat_rows) named:$(grep -cF ' M back\\slash.md (content changed)' <<< "$kg_bs_err") b:$(grep -c 'edited by the session' "$FAKEKIT/$kg_bs_name")"
# ...and its INDEX entry meets it under the same encoding (#240): the path is staged and dirty again
#    (`MM`), and the session replaces only the staged blob. The index reaches awk NUL-terminated and
#    keyed by the raw name like every other side, or the entry never meets the line and the change
#    goes unseen.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  blob="\$(printf 'staged by the session\n' | git -C "$FAKEKIT" hash-object -w --stdin)"
  git -C "$FAKEKIT" update-index --cacheinfo "100644,\$blob,$kg_bs_name"
  : > "$KIT_COMMIT_MARK"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-index-backslash"
git -C "$FAKEKIT" add -- "$kg_bs_name"
printf 'unstaged by the human\n' >> "$FAKEKIT/$kg_bs_name"
kg_bsix_rc=0
kg_bsix_err="$( cd "$OUTSIDE/kitguard-index-backslash" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_bsix_rc=$?
assert_eq "kit-guard: the staged entry of a path with a backslash in its name meets it — replaced alone, it is named as an index change" \
  "sessions:1 rc:3 kind:kit-touched named:1" \
  "sessions:$(kitguard_sessions) rc:$kg_bsix_rc kind:$(hat_rows) named:$(grep -cF 'MM back\\slash.md (index changed)' <<< "$kg_bsix_err")"
git -C "$FAKEKIT" reset -q --hard "$kg_bs_base"

# 2k. THOUSANDS OF DIRTY PATHS IN THE KIT (#240). The tree reached awk through four environment
#     variables — digests, executable bits, links, and the tree before — and one variable holds at
#     most 131 063 bytes of value (measured: MAX_ARG_STRLEN less the name and the NUL). Past that the
#     `awk` of kit_guard_arm failed to exec (`Argument list too long`, rc 126 on the extracted
#     functions), and under `set -e` the target's `sdd run` died before its session. The bulk is
#     sized to overflow EACH of the four on its own — 1000 executable regular files and 700
#     symlinks, every name ~200 bytes — so a channel handed back to the environment is caught by
#     itself. Same differential as 2b, over the same pre-dirty TODO.md: the edit stops the line and
#     is named, the kit left alone is silent. `bulk/` is not in the fake kit's .gitignore, and
#     kitguard_reset does not clean the kit, so the bulk is removed by hand afterwards.
kg_bulk="$FAKEKIT/bulk"; mkdir -p "$kg_bulk"
kg_long="$(printf '%0190d' 0 | tr 0 n)"
( cd "$kg_bulk" && for i in $(seq -w 1 1000); do : > "x-$kg_long-$i"; done && chmod +x x-* \
  && for i in $(seq -w 1 700); do ln -s "x-$kg_long-0001" "l-$kg_long-$i"; done )
assert_eq "kit-guard: a kit with thousands of dirty paths still opens the session, sees the edit, and stays silent left alone" \
  "sessions:1 lines:1 rc:3 kind:kit-touched same:1 named:1|sessions:2 lines:0 rc:3 kind:no-progress same:0 named:0" \
  "$(kitguard_dirty_run "$OUTSIDE/kitguard-bulk-edit" "$FAKEKIT/TODO.md")|$(kitguard_dirty_run "$OUTSIDE/kitguard-bulk-alone" "")"
rm -rf "$kg_bulk"
# ...and the tree BEFORE reaches awk as a file of its own (#240): from a clean kit it is an empty file,
# with no record, so only `FILENAME == ARGV[1]` keeps the tree after out of it. A clean kit that gains
# one dirty path names exactly that path — no other item, no empty one beside it.
kitguard_reset
kitguard_world "$OUTSIDE/kitguard-clean-gains"
kitguard_dirty_stub "$FAKEKIT/gained-by-the-session.md"
kg_gain_rc=0
kg_gain_err="$( cd "$OUTSIDE/kitguard-clean-gains" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || kg_gain_rc=$?
assert_eq "kit-guard: a clean kit that gains one dirty path names exactly that path" \
  "sessions:1 rc:3 kind:kit-touched named:1" \
  "sessions:$(kitguard_sessions) rc:$kg_gain_rc kind:$(hat_rows) named:$(grep -cE 'paths: [?][?] gained-by-the-session[.]md($|[^,])' <<< "$kg_gain_err")"
rm -f "$FAKEKIT/gained-by-the-session.md"

# 2l. A DIRTY NAME HOLDING A NEWLINE (#240). hat_status_lines read `git status -z` and printed each
#     entry with `\n`, so `notes<LF>draft.md` came out as two lines, `?? notes` and `draft.md`: both
#     read `-`, the tree was the same before and after an edit to the file, and the edit went unseen
#     (reproduced). The kit guard now reads the status NUL-terminated and publishes each name ENCODED
#     the way md5sum escapes one — `\\`, `\n`, `\r` — so the path is one line and its digest meets it.
#     Differential: edited again it stops the line and is named, encoded; left alone it is silent.
kg_nl_name="notes"$'\n'"draft.md"
kitguard_nl_run() {   # kitguard_nl_run <target dir> <1 = the session edits the file> — sessions, rc, kind, named
  local err rc=0
  kitguard_reset
  kitguard_world "$1"
  printf 'scratch\n' > "$FAKEKIT/$kg_nl_name"
  if [ "$2" = 1 ]; then kitguard_dirty_stub "$FAKEKIT/$kg_nl_name"; else kitguard_dirty_stub ""; fi
  err="$( cd "$1" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )" || rc=$?
  printf 'sessions:%s rc:%s kind:%s named:%s' "$(kitguard_sessions)" "$rc" "$(hat_rows)" \
    "$(grep -cF '?? notes\ndraft.md (content changed)' <<< "$err")"
  rm -f "$FAKEKIT/$kg_nl_name"
}
assert_eq "kit-guard: a dirty name holding a newline is one path — edited again it stops the line and is named, left alone it is silent" \
  "sessions:1 rc:3 kind:kit-touched named:1|sessions:2 rc:3 kind:no-progress named:0" \
  "$(kitguard_nl_run "$OUTSIDE/kitguard-newline-edit" 1)|$(kitguard_nl_run "$OUTSIDE/kitguard-newline-alone" 0)"

# 3. SELF-EXCLUSION. A mission whose target IS the kit edits the kit for a living. A guard that
#    fired on every phase of every kit mission would train its only reader to ignore it, and the
#    run it finally mattered on would scroll past unread. This regime is why the guard compares
#    the kit root against REPO_ROOT rather than merely asking "did the kit change".
kitguard_reset
git -C "$FAKEKIT" switch -q main || exit 1
kitguard_world "$FAKEKIT"
kitguard_stub "$FAKEKIT"
# The kit HEAD this run is LAUNCHED from — read before the run, for the runner_sha probe below.
KG3_LAUNCH="$(git -C "$FAKEKIT" rev-parse --short HEAD)"
KG3_ERR="$( cd "$FAKEKIT" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )"
KG3_LOG="$(cat "$FAKEKIT/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
git -C "$FAKEKIT" switch -q --detach || exit 1
assert_eq "kit-guard: a mission whose own repo IS the kit is left alone — the guard must not cry wolf" \
  "moved:1 lines:0 warns:0" \
  "moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG3_LOG") warns:$(grep -c 'changed during' <<< "$KG3_ERR")"
# 3b. THE RUNNER THAT WROTE THE ROW (#129; the item "a session writes the ledger with the bin/sdd it
#     had in MEMORY"). This is the kit's own mission, and its session commits into the kit: every
#     row born after that commit reads kit_sha off the disk and names a version this process never
#     ran — measured, 22 of 35 `sdd run` of the kit stamped more than one kit_sha. Each row carries
#     runner_sha, the HEAD the process was launched from, beside it. Four terms, so no fixture
#     regime satisfies it by accident: every row names the launch (runner), at least one row names
#     the moved disk (moved — the witness that the kit really changed under the run, without which
#     "runner == launch" is a constant), the rows say so where a human reads (journal: one RUNNER
#     line, not one per row), and a row count floor (rows).
KG3_RUNNERS="$(jq -r -s 'map(.runner_sha // "absent") | unique | join(",")' "$LEDGER" 2>/dev/null)"
KG3_MOVED="$(jq -r -s --arg l "$KG3_LAUNCH" 'map(select(.kit_sha != null and .kit_sha != $l)) | length' "$LEDGER" 2>/dev/null)"
assert_eq "ledger: every row carries the launch-time runner, beside a kit_sha read off the moved disk" \
  "runner:$KG3_LAUNCH moved:yes journal:1 rows:yes" \
  "runner:$KG3_RUNNERS moved:$([ "${KG3_MOVED:-0}" -ge 1 ] && echo yes || echo no) journal:$(grep -c '  RUNNER  ' <<< "$KG3_LOG") rows:$([ "$(nrows)" -ge 1 ] && echo yes || echo no)"

# 3c. THE CONFIG IS RE-READ AT THE TOP OF EVERY LAP (#129; SQ-141: four EXEC sessions, US$ 5,93,
#     against a TEST_CMD already fixed on disk — the run had sourced .sdd/config.sh once, before its
#     loop). The first session closes I1 and, meanwhile, the human edits the config and commits it;
#     nothing after that moves the disk, so the run ends on an escalation (rc 3) and the pager runs
#     — AFTER a reload. Three properties, three terms: the next lap's gate runs
#     the EDITED TEST_CMD (the gate right after the edit still runs the lap's own, `launch` — also
#     the floor that the gate was reached at all); a key DELETED from the file goes back to its
#     default instead of surviving from the last read (the file's ON_ESCALATION_CMD is gone, so its
#     hook must not run); and a key the ENVIRONMENT supplied survives the reload (an exported
#     ON_ESCALATION_CMD the file never sets still pages). Each command appends its own word to a file
#     outside the repo, so the answer is what RAN, never what the config says.
echo "== config: the run re-reads .sdd/config.sh at the top of every lap =="
CFG_MARKS="$OUTSIDE/config-reload-marks"
cfg_world() {   # cfg_world <dir> <extra config line or ""> — a target at EXEC, I1 pending
  kitguard_reset
  kitguard_world "$1" "$ROOT"
  sed -i "s|^TEST_CMD=.*|TEST_CMD='echo launch >> $CFG_MARKS'|" "$1/.sdd/config.sh"
  [ -z "$2" ] || printf '%s\n' "$2" >> "$1/.sdd/config.sh"
  git -C "$1" commit -qam "chore: the config the run is launched with"
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
if [ "\$n" -eq 1 ]; then
  sed -i -e "s|^TEST_CMD=.*|TEST_CMD='echo edited >> $CFG_MARKS'|" -e '/^ON_ESCALATION_CMD=/d' "$1/.sdd/config.sh"
  h=\$(git -C "$1" rev-parse --short HEAD)
  sed -i "/^| I1 /s/| pending | — |/| done | \$h |/" "$1/docs/handoffs/$MISSION/checkpoint.md"
  git -C "$1" add -A
  git -C "$1" commit -qm "feat: I1 — and the human edits the config meanwhile"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
: > "$CFG_MARKS"
cfg_world "$OUTSIDE/config-reload-file" "ON_ESCALATION_CMD='echo file-hook >> $CFG_MARKS'"
( cd "$OUTSIDE/config-reload-file" && "$SDD" run "$MISSION" >/dev/null 2>&1 ) || true
CFG_FILE_MARKS="$(cat "$CFG_MARKS")"
: > "$CFG_MARKS"
cfg_world "$OUTSIDE/config-reload-env" ""
( cd "$OUTSIDE/config-reload-env" && ON_ESCALATION_CMD="echo env-hook >> $CFG_MARKS" "$SDD" run "$MISSION" >/dev/null 2>&1 ) || true
CFG_ENV_MARKS="$(cat "$CFG_MARKS")"
cfg_has() { if grep -qx "$2" <<< "$1"; then printf yes; else printf no; fi; }
assert_eq "config: the next lap runs the edited TEST_CMD, drops a key deleted from the file, keeps one the environment set" \
  "launch:yes edited:yes deleted-hook:no env-hook:yes" \
  "launch:$(cfg_has "$CFG_FILE_MARKS" launch) edited:$(cfg_has "$CFG_FILE_MARKS" edited) deleted-hook:$(cfg_has "$CFG_FILE_MARKS" file-hook) env-hook:$(cfg_has "$CFG_ENV_MARKS" env-hook)"

# A key the file declares `readonly` cannot be put back by the reload. Found by the final review of
# the lot, reproduced: lap 1 died on bash's own `unset: …: readonly variable`, rc 1, where the first
# and only load_config used to take the file. The run still stops — the schema says assignments
# only — but with the runner's sentence naming the key, never bash's. The control is the same world
# without `readonly`, whose dry-run passes: the refusal is about the word, not about the key.
echo "== config: a key declared readonly stops the run with the runner's sentence =="
ro_says() {    # ro_says <dir> <config line> — rc, the runner's sentence, bash's own
  local rc=0 out
  kitguard_world "$1" "$ROOT"
  printf '%s\n' "$2" >> "$1/.sdd/config.sh"
  git -C "$1" commit -qam "chore: one more key" >/dev/null 2>&1
  out="$( cd "$1" && "$SDD" run "$MISSION" --dry-run 2>&1 )" || rc=$?
  printf 'rc:%s named:%s raw:%s' "$rc" "$(grep -c 'MODEL_EXEC is declared readonly' <<< "$out")" \
    "$(grep -c 'unset: MODEL_EXEC' <<< "$out")"
}
assert_eq "config: a readonly key stops the run with a sentence that names it, and a plain one passes" \
  "rc:1 named:1 raw:0|rc:0 named:0 raw:0" \
  "$(ro_says "$OUTSIDE/config-readonly" 'readonly MODEL_EXEC="opus"')|$(ro_says "$OUTSIDE/config-plain" 'MODEL_EXEC="opus"')"
: > "$LEDGER"

# The record is written AFTER the fact, often after the merge (the PR of the motivating case was
# published by hand), so the human runs it from the base. Found by the final review of the lot,
# reproduced: the command moved the checkout to the spent mission branch, committed the note there
# and LEFT the human on it. Two worlds, one apart: the mission branch merged into main, and the
# same branch one commit ahead of it. Both end where the human stood, both record the note on the
# mission branch and the row in the ledger, and only the merged one says the base will not see it.
# It sits HERE, beside the kit-guard regimes, because its worlds are built by kitguard_world.
echo "== sdd note-manual leaves the human where they stood =="
nm_world() {   # nm_world <dir> <merged|ahead> — mission on branch feat/x, the human on main
  kitguard_world "$1" "$ROOT"
  ( cd "$1" || exit 1
    sed -i 's/^branch: main$/branch: feat\/x/' "docs/handoffs/$MISSION/00-missao.md"
    git commit -qam "chore: the mission declares feat/x"
    git checkout -q -b feat/x
    echo work >> file.txt && git commit -qam "feat: the mission's work"
    git checkout -q main
    if [ "$2" = merged ]; then git merge -q --no-ff -m "merge feat/x" feat/x; fi ) >/dev/null 2>&1
}
nm_says() {    # nm_says <dir> — rc, branch after, warning, note on feat/x, the row
  local rc=0 err
  err="$( cd "$1" && "$SDD" note-manual "$MISSION" PR 2>&1 >/dev/null )" || rc=$?
  printf 'rc:%s branch:%s warn:%s note:%s row:%s' "$rc" \
    "$(git -C "$1" symbolic-ref -q --short HEAD)" \
    "$(grep -c 'will not see' <<< "$err")" \
    "$(git -C "$1" show "feat/x:docs/handoffs/$MISSION/checkpoint.md" | grep -c '^- intervention: sdd note-manual')" \
    "$(rows 'select(.event == "manual") | .phase' | tr -d '\n')"
  : > "$LEDGER"
}
nm_world "$OUTSIDE/nm-merged" merged
nm_world "$OUTSIDE/nm-ahead" ahead
assert_eq "note-manual returns the human to the branch they stood on, and only a merged mission is told the base will not see the note" \
  "rc:0 branch:main warn:1 note:1 row:PR|rc:0 branch:main warn:0 note:1 row:PR" \
  "$(nm_says "$OUTSIDE/nm-merged")|$(nm_says "$OUTSIDE/nm-ahead")"
# A DETACHED HEAD is a place to stand too (Codex review of PR #222, reproduced): `symbolic-ref`
# answers empty there, ensure_mission_branch still switches, and the way home was guarded by a
# non-empty branch name — the human was left on the spent mission branch. Back to the same commit,
# still detached: `branch:` empty and HEAD on the sha they stood on.
nm_world "$OUTSIDE/nm-detached" merged
git -C "$OUTSIDE/nm-detached" checkout -q --detach main
NM_DET_SHA="$(git -C "$OUTSIDE/nm-detached" rev-parse HEAD)"
NM_DET="$(nm_says "$OUTSIDE/nm-detached")"
assert_eq "note-manual from a detached HEAD returns the human to that commit, still detached" \
  "rc:0 branch: warn:1 note:1 row:PR|$NM_DET_SHA" \
  "$NM_DET|$(git -C "$OUTSIDE/nm-detached" rev-parse HEAD)"
# #230: the closing `ok` said "the note in the checkpoint" whatever the writer did. With no
# checkpoint.md, checkpoint_note_intervention returns 0 in silence (it must: three other doors call
# it), and the `ok` claimed a note that does not exist — a label with no artifact, on the human's
# screen. The writer now PUBLISHES what it did (CHECKPOINT_NOTE) and the `ok` reads it. Four worlds,
# one per value the writer publishes: no checkpoint at all, a rewrite refused (the mv shim of the
# retry probe above), a checkpoint already dirty, and the plain one. Each `said` term is that
# world's own reason, so a setter that stops publishing falls to the generic arm and fails by name.
# Every world still writes the manual row: it is the record every reader of the ledger gets, and a
# missing note is no reason to lose it.
nm_bare_says() {   # nm_bare_says <dir> <reason ERE> [PATH prefix] — rc, claimed, said, row, commits
  local rc=0 out before
  before="$(git -C "$1" rev-list --count HEAD)"
  out="$( cd "$1" && PATH="${3:+$3:}$PATH" MV_SHIM_DIR="$MV_SHIM" MV_SHIM_REAL="$(command -v mv)" \
          "$SDD" note-manual "$MISSION" PR 2>&1 )" || rc=$?
  printf 'rc:%s claimed:%s said:%s row:%s commits:+%s' "$rc" \
    "$(grep -c 'the note in the checkpoint' <<< "$out")" \
    "$(grep -cE "ok .*recorded as done by hand: $2" <<< "$out")" \
    "$(rows 'select(.event == "manual") | .phase' | tr -d '\n')" \
    "$(( $(git -C "$1" rev-list --count HEAD) - before ))"
  : > "$LEDGER"
}
for w in nockpt mvfail dirty plain; do kitguard_world "$OUTSIDE/nm-$w" "$ROOT"; done
( cd "$OUTSIDE/nm-nockpt" && git rm -q "docs/handoffs/$MISSION/checkpoint.md" \
    && git commit -qm "chore: a mission with no checkpoint" ) >/dev/null 2>&1
echo "| I2 | edited by hand | \`true\` → 0 | pending | — |" >> "$OUTSIDE/nm-dirty/docs/handoffs/$MISSION/checkpoint.md"
rm -f "$MV_SHIM/fired"
assert_eq "note-manual's ok says what the note writer did, and the manual row is written in every case" \
  "rc:0 claimed:0 said:1 row:PR commits:+0|rc:0 claimed:0 said:1 row:PR commits:+0 fired|rc:0 claimed:1 said:1 row:PR commits:+0|rc:0 claimed:1 said:1 row:PR commits:+1" \
  "$(nm_bare_says "$OUTSIDE/nm-nockpt" 'a manual row in the ledger, and no note — [^ ]+ has no checkpoint\.md$')|$(nm_bare_says "$OUTSIDE/nm-mvfail" 'a manual row in the ledger, and no note — it could not be written' "$MV_SHIM") $( [ -f "$MV_SHIM/fired" ] && echo fired || echo not-fired )|$(nm_bare_says "$OUTSIDE/nm-dirty" 'the note in the checkpoint, NOT committed')|$(nm_bare_says "$OUTSIDE/nm-plain" 'the note in the checkpoint, a manual row in the ledger$')"

# 4. THE INLINE RETRY has a guard of its own. When the first session leaves the kit alone and the
#    RETRY is the one that writes into it, only the check on the retry path can see it — measured:
#    with that call site deleted, regimes 1-3 stay green and this one goes to lines:0. The stub
#    fires on invocation 2 because a gate that fails over a session which moved nothing is exactly
#    what makes cmd_run spend its one inline retry.
kitguard_reset
KGR="$OUTSIDE/kitguard-inline-retry"
kitguard_world "$KGR"
kitguard_stub "$FAKEKIT" 2
KG4_ERR="$( cd "$KGR" && "$FAKEKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )"; KG4_RC=$?
KG4_LOG="$(cat "$KGR/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "kit-guard: the kit edited by the inline RETRY is caught by the retry's own check" \
  "sessions:2 moved:1 lines:1 warns:1 rc:3 kind:kit-touched" \
  "sessions:$(kitguard_sessions) moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG4_LOG") warns:$(grep -c 'changed during' <<< "$KG4_ERR") rc:$KG4_RC kind:$(hat_rows)"

# 5. `sdd retry` is ANOTHER door that opens a session which commits, and it does not go through
#    cmd_run's loop at all: its arm/check pair is its own. Measured the same way — delete that pair
#    and every regime above stays green while this one reports nothing.
kitguard_reset
KGT2="$OUTSIDE/kitguard-retry-cmd"
kitguard_world "$KGT2"
kitguard_stub "$FAKEKIT" 1
KG5_ERR="$( cd "$KGT2" && "$FAKEKIT/bin/sdd" retry "$MISSION" 2>&1 >/dev/null )"; KG5_RC=$?
KG5_LOG="$(cat "$KGT2/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "kit-guard: sdd retry is another door that opens a session, and it is guarded too" \
  "sessions:1 moved:1 lines:1 warns:1 rc:3 kind:kit-touched" \
  "sessions:$(kitguard_sessions) moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG5_LOG") warns:$(grep -c 'changed during' <<< "$KG5_ERR") rc:$KG5_RC kind:$(hat_rows)"

# 6. THE PROJECTION IS DISARMED, and this regime exists because the first round of this work argued
#    the opposite and shipped it. It reasoned that a dry run opens no session, so no window exists
#    and no sabotage could turn a probe red — and the window was never the point. `autonomy_kit_stamp`
#    is reached from NOWHERE ELSE during a projection, so arming the pair made `sdd run --dry-run`
#    inherit that function's warning about ledger rows a projection never writes.
#
#    DIFFERENTIAL, and it has to be: `dry-warn:0` alone is satisfied by a runner with the warning
#    deleted outright, by a plain-copy kit that stopped being plain, and by a dry run that died
#    before reaching anything. So the same kit and the same repo answer in a REAL run too
#    (`real-warn:1`), the projection has to prove it projected (`projected:1`), and it has to prove
#    it spent nothing (`dry-sessions:0`) — which is also the term that keeps this a statement about
#    the guard rather than about the warning's spelling.
kitguard_reset
KGP="$OUTSIDE/kitguard-projection"
kitguard_world "$KGP" "$PLAINKIT"
kitguard_stub ""
KG6_DRY_OUT="$( cd "$KGP" && "$PLAINKIT/bin/sdd" run "$MISSION" --dry-run 2>/dev/null )"
KG6_DRY_ERR="$( cd "$KGP" && "$PLAINKIT/bin/sdd" run "$MISSION" --dry-run 2>&1 >/dev/null )"
KG6_DRY_SESSIONS="$(kitguard_sessions)"
KG6_REAL_ERR="$( cd "$KGP" && "$PLAINKIT/bin/sdd" run "$MISSION" 2>&1 >/dev/null )"
assert_eq "kit-guard: the projection arms nothing — and the same plain-copy kit in a real run still warns" \
  "dry-warn:0 real-warn:1 projected:1 dry-sessions:0" \
  "dry-warn:$(kitguard_has "$KG6_DRY_ERR" 'not a git checkout') real-warn:$(kitguard_has "$KG6_REAL_ERR" 'not a git checkout') projected:$(kitguard_has "$KG6_DRY_OUT" 'DRY RUN: phase') dry-sessions:$KG6_DRY_SESSIONS"

# 7. `sdd close` is the LAST door that opens a session able to commit, and it is not a phase: it
#    never goes through run_phase or cmd_run's loop, so its arm/check pair is its own too. Without
#    this regime the guard's own sentence — "a target-repo session has no business editing the kit"
#    — would be wider than what it measures, which is the shape this repo calls fail-open.
#
#    The acli stub answers `[]`: a JSON array, so the pre-check finds the tool reachable and lets
#    the session run, and an issue that is not Done, so nothing about the close verdict is what this
#    regime is reading. `phase:CLOSE` is demanded so a pair copied from cmd_run with the wrong label
#    still fails.
kitguard_reset
KGCL="$OUTSIDE/kitguard-close"
kitguard_world "$KGCL"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$KGCL/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-1\n---\n# TICKET\n' > "$KGCL/docs/handoffs/$MISSION/10-ticket.md"
cat > "$OUTSIDE/stub/acli" <<'STUB'
#!/usr/bin/env bash
printf '[]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
kitguard_stub "$FAKEKIT" 1
KG7_ERR="$( cd "$KGCL" && "$FAKEKIT/bin/sdd" close "$MISSION" 2>&1 >/dev/null )"; KG7_RC=$?
KG7_LOG="$(cat "$KGCL/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "kit-guard: sdd close opens a session too, and it is guarded like every other door" \
  "sessions:1 moved:1 lines:1 warns:1 phase:CLOSE rc:3 kind:kit-touched" \
  "sessions:$(kitguard_sessions) moved:$(kitguard_touched) lines:$(grep -c 'KIT-TOUCHED' <<< "$KG7_LOG") warns:$(grep -c 'changed during' <<< "$KG7_ERR") phase:$(grep -oE 'KIT-TOUCHED[[:space:]]+[A-Z]+' <<< "$KG7_LOG" | head -1 | awk '{print $2}') rc:$KG7_RC kind:$(hat_rows)"

# The stubs go back the way they were found. "This block runs last" is not a property a sensor can
# hold: a future author appending below would inherit a `claude` that returns success without doing
# anything and an `acli` that answers `[]` to every question, and would never see why their new
# assertion passed.
rm -f "$OUTSIDE/stub/acli"
# The close session wears the ticket hat: a close that edits code stops the line with hat-crossed
# (the review of this branch found cmd_close armed but never checked).
kitguard_reset
KGCL2="$OUTSIDE/kitguard-close-hat"
kitguard_world "$KGCL2"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$KGCL2/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-1\n---\n# TICKET\n' > "$KGCL2/docs/handoffs/$MISSION/10-ticket.md"
( cd "$KGCL2" && git add -A && git commit -qm "chore: ticket" ) >/dev/null
cat > "$OUTSIDE/stub/acli" <<'STUB'
printf '[]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
cat > "$OUTSIDE/stub/claude" <<STUB
mkdir -p "$KGCL2/src"; printf 'probe\n' > "$KGCL2/src/close-wrote-this.ts"
git -C "$KGCL2" add -A; git -C "$KGCL2" commit -qm "chore: the close session edited code"
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
( cd "$KGCL2" && "$FAKEKIT/bin/sdd" close "$MISSION" >/dev/null 2>&1 ); KG8_RC=$?
assert_eq "hat: sdd close wears the ticket hat — a close session that edits code stops the line" "3 hat-crossed" "$KG8_RC $(hat_rows)"
# r1 finding #6 of the 2026-09-11 judge mission. The `return 3` used to run BETWEEN the paid session
# and `autonomy_close_row`, so the one close in the kit's history most worth counting — the one that
# crossed its hat — was the one the ledger never saw. The escalation row alone does not replace it:
# it carries no issue, no session id and no money, so D12 would read a mission whose close cost
# nothing. Both rows, in that order, and the rc unchanged — the line still stops.
assert_eq "close writes its row even when the hat guard fires, and still stops the line" \
  "3 1 1 SQ-1" \
  "$KG8_RC $(rows 'select(.event == "close") | 1' | grep -c . || true) $(rows 'select(.event == "blocked") | 1' | grep -c . || true) $(rows 'select(.event == "close") | .issue')"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

echo "== kit_rev: the behaviour version the row carries =="
# The judge's axis used to be the raw HEAD (kit_sha), so a commit that touched only TODO.md and the
# ratchet minted a "new kit version" and split the measurement window in two (window 2, 6323c6f,
# ADR 0014). Every row now ALSO carries kit_rev — the last first-parent commit that changed
# KIT_BEHAVIOR_PATHS — and kit_rev_dirty, scoped to the same paths. kit_sha/kit_dirty stay the raw
# fact, and the kit guard keeps reading the raw pair (regime 1 above is the proof it did not narrow).
#
# Here, after regime 7 and not inside the guard block, so the FAKEKIT the regimes share is left as
# they expect it; it is restored to KR_START at the end. The ORDER 1 -> 2 is what gives world 2 a
# known expected value (KR_BIN) without re-computing the runner's algorithm inside the sensor.
# A fresh target per world: re-running one target at the same step would be a different regime.
KR_START="$(git -C "$FAKEKIT" rev-parse HEAD)"
kr_run() {   # kr_run <target dir> — one benign run of the fake kit; prints the first session row's stamp
  kitguard_reset
  kitguard_world "$1"
  kitguard_stub ""
  ( cd "$1" && "$FAKEKIT/bin/sdd" run "$MISSION" >/dev/null 2>&1 )
  jq -r -s '[.[] | select(.event == "session")][0] | "\(.kit_sha) \(.kit_rev) \(.kit_dirty) \(.kit_rev_dirty)"' "$LEDGER" 2>/dev/null
}
kr_touched() { rows 'select(.kind == "kit-touched") | 1' | grep -c . || true; }

# 1. A commit INSIDE the behaviour paths: the raw sha and the behaviour version are the same commit.
printf '# kit_rev probe\n' >> "$FAKEKIT/bin/sdd-link-agents"
git -C "$FAKEKIT" add bin/sdd-link-agents && git -C "$FAKEKIT" commit -qm "chore: a behaviour commit" >/dev/null
KR_BIN="$(git -C "$FAKEKIT" rev-parse --short HEAD)"
read -r KR1_SHA KR1_REV _ _ <<< "$(kr_run "$OUTSIDE/kitrev-1")"
assert_eq "kit_rev: a kit commit inside the behaviour paths moves both" \
  "sha:$KR_BIN rev:$KR_BIN" "sha:$KR1_SHA rev:$KR1_REV"

# 2. A commit OUTSIDE them (only TODO.md, the shape of 6323c6f): kit_sha moves, kit_rev stays put.
printf 'a finding\n' >> "$FAKEKIT/TODO.md"
git -C "$FAKEKIT" add TODO.md && git -C "$FAKEKIT" commit -qm "chore: a finding, no behaviour" >/dev/null
KR_TODO="$(git -C "$FAKEKIT" rev-parse --short HEAD)"
read -r KR2_SHA KR2_REV _ _ <<< "$(kr_run "$OUTSIDE/kitrev-2")"
assert_eq "kit_rev: a kit commit outside the behaviour paths moves kit_sha and leaves kit_rev on the last behaviour commit" \
  "sha:$KR_TODO rev:$KR_BIN differ:1" \
  "sha:$KR2_SHA rev:$KR2_REV differ:$([ "$KR_TODO" != "$KR_BIN" ] && echo 1 || echo 0)"

# 3. Uncommitted dirt OUTSIDE the paths. Dirt that already exists before the session does not
#    change between the guard's two samples, so the guard stays silent — demanded, not assumed.
printf 'uncommitted\n' >> "$FAKEKIT/TODO.md"
read -r _ _ KR3_DIRTY KR3_RDIRTY <<< "$(kr_run "$OUTSIDE/kitrev-3")"
assert_eq "kit_rev: dirt outside the behaviour paths dirties kit_dirty and not kit_rev_dirty" \
  "dirty:true rdirty:false touched:0" "dirty:$KR3_DIRTY rdirty:$KR3_RDIRTY touched:$(kr_touched)"
git -C "$FAKEKIT" checkout -q -- TODO.md

# 4. An untracked file INSIDE the paths. Not a `.md`: agents/sdd-*.md is what install mirrors.
printf 'probe\n' > "$FAKEKIT/agents/kr-probe.txt"
read -r _ _ KR4_DIRTY KR4_RDIRTY <<< "$(kr_run "$OUTSIDE/kitrev-4")"
assert_eq "kit_rev: dirt inside the behaviour paths dirties both" \
  "dirty:true rdirty:true touched:0" "dirty:$KR4_DIRTY rdirty:$KR4_RDIRTY touched:$(kr_touched)"

git -C "$FAKEKIT" reset -q --hard "$KR_START"
git -C "$FAKEKIT" clean -qfd
kitguard_reset
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# =============================================================================
# I4 — `sdd close` SPENDS a session, so it writes a row
# =============================================================================
# `docs/pipeline.md` promises one JSON line per session spent or escalation, and `sdd close` was
# the one door that spent a paid session and wrote nothing: only a CLOSE line in the journal, which
# is per-mission and per-machine and which no reader of the ledger ever opens. The judge's D12
# counts `launches`, and every close in the kit's history was invisible to it.
#
# A FOURTH event, `close`, and not a `session` row wearing `phase: "CLOSE"`: a session row carries
# `moved` and `gate` and enters the judge's arithmetic as a graded phase, and CLOSE is not a phase —
# it has no gate, it derives nothing, and `current_phase()` never mentions it. The readers learn
# the event in the same commit, through the ONE definition each program keeps.
#
# THE FLOOR IS DIFFERENTIAL, and it is the whole assertion rather than decoration: `sdd close` has
# two arms, and only one of them buys a session. The already-Done arm returns before `claude` is
# ever launched (the journal says `session=none`), so a writer that emitted the row from the top of
# the function — the obvious wrong fix — would record a session nobody spent, which is the exact
# class of lie `event: "gate_pass"` exists to avoid. One arm writes one row, the other writes none,
# and neither half alone says that.
echo "== sdd close spends a session, so it writes a row =="
kitguard_reset
CLW="$OUTSIDE/close-ledger"
kitguard_world "$CLW"
sed -i '2i campaign: fixture-campaign' "$CLW/docs/handoffs/$MISSION/00-missao.md"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$CLW/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-9\n---\n# TICKET\n' > "$CLW/docs/handoffs/$MISSION/10-ticket.md"
# An issue that is NOT Done: the pre-check finds acli reachable, so the session runs.
cat > "$OUTSIDE/stub/acli" <<'STUB'
#!/usr/bin/env bash
printf '[]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
# A benign session — the empty first argument is `kitguard_stub`'s own "commit nothing anywhere",
# so nothing here is about the kit guard and a hat-crossed row cannot be mistaken for the row
# under test.
# The stream this world replays carries the `init` line as well as the terminal `result`, which
# `kitguard_stub` omits: r1 finding #7 of the 2026-09-11 judge mission is that the close row knew
# WHICH session was spent and not what it COST, and the harness version lives on the init line.
# Same two captured fixtures every other stub in this file replays, concatenated by $INIT_CLEAN —
# nothing typed from memory here either.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
cat "$INIT_CLEAN"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
( cd "$CLW" && "$FAKEKIT/bin/sdd" close "$MISSION" >/dev/null 2>&1 ) || true
CLOSE_ROWS="$(rows 'select(.event == "close") | 1' | grep -c . || true)"
CLOSE_SID="$(rows 'select(.event == "close") | .session')"
# The row has to name the SESSION the runner handed `claude` via `--session-id`, or it records a
# closure without saying which paid session produced it — the same defect `032c09c` fixed for the
# forked retry row. The journal is the independent witness: it already carried that id before this
# row existed, so agreement between the two is a fact neither writer can fake alone.
CLOSE_JOURNAL_SID="$(grep -oE 'CLOSE .*session=[^ ]+' "$CLW/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null | tail -1 | grep -oE 'session=[^ ]+' | cut -d= -f2 || true)"
assert_eq "close writes one row naming the issue, the session it spent and its own invocation" \
  "rows:1 issue:SQ-9 invocation:close verified:false sid-agrees:true" \
  "rows:$CLOSE_ROWS issue:$(rows 'select(.event == "close") | .issue') invocation:$(rows 'select(.event == "close") | .invocation') verified:$(rows 'select(.event == "close") | .verified') sid-agrees:$( [ -n "$CLOSE_SID" ] && [ "$CLOSE_SID" = "$CLOSE_JOURNAL_SID" ] && echo true || echo false )"
# NO session fields, on the rule every non-session row in this file already follows: a close spent
# no gate and moved no increment, and a zeroed `moved` or `gate` would enter the judge's arithmetic
# as a phase that ran and said nothing.
assert_eq "close writes a row that is not a session row wearing a CLOSE label" "close false false" \
  "$(rows 'select(.event == "close") | .event') $(rows 'select(.event == "close") | has("moved")') $(rows 'select(.event == "close") | has("gate")')"
# r1 finding #7. The row named the session and stayed silent about the money: `sdd close` buys an
# opus-class session per mission, and D12 — US$ per merged PR — read every one of them as free. The
# four numbers come from the SAME two definitions run_phase uses (`stream_summary` for the terminal
# result, `hat_init_facts` for the harness the session ran on), never from a second parser written
# here, which is why the close arm now streams like every other session this file replays.
# The values are the captured fixture's own: 0.0362104 USD, 1 turn, 18134 cache-read tokens, harness
# 2.1.260. `dur_s` is wall clock, so it is asked as "a number, not null" — pinning a duration would
# be pinning the machine the suite runs on.
assert_eq "close row carries cost_usd, and the turns, cache and harness beside it" \
  "0.0362104 1 18134 2.1.260 true" \
  "$(rows 'select(.event == "close") | "\(.cost_usd) \(.turns) \(.cache_read) \(.harness) \(.dur_s != null and (.dur_s | type) == "number")"')"
assert_eq "close row names the campaign of the paid session" "fixture-campaign" \
  "$(rows 'select(.event == "close") | .campaign')"
# The close door's DENIED lines (ADR 0019): cmd_close reads its session through the same
# hat_init_facts as run_phase and names the denials right after it, as run_phase does — two doors
# and one probe each, since a call removed from either one is invisible to the other's probe. The
# same world as above with DENIED_SAMPLE in place of INIT_CLEAN, so only the array differs.
# `sessions:1` is the floor: no DENIED line is also the answer of a close that never spent one.
kitguard_reset
CLWD="$OUTSIDE/close-denied"
kitguard_world "$CLWD"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$CLWD/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-9\n---\n# TICKET\n' > "$CLWD/docs/handoffs/$MISSION/10-ticket.md"
cat > "$OUTSIDE/stub/acli" <<'STUB'
#!/usr/bin/env bash
printf '[]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
cat "$DENIED_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
( cd "$CLWD" && "$FAKEKIT/bin/sdd" close "$MISSION" >/dev/null 2>&1 ) || true
CLWD_PLOG="$CLWD/.sdd/logs/$MISSION/pipeline.log"
assert_eq "close: every tool call the harness denied is named in the journal" \
  "start:1 bash:1 sessions:1" \
  "start:$(den_n "$CLWD_PLOG" "DENIED  CLOSE  tool=Read  path=$DEN_TICKET/start.md") bash:$(den_n "$CLWD_PLOG" "DENIED  CLOSE  tool=Bash") sessions:$(kitguard_sessions)"
# r2 finding #1, and the reason the assertion ABOVE could not see it: no `claude` stub in this file
# ever wrote a byte to stderr, so "the close row carries the money" was true over a stream that was
# never dirty. `jq` ABORTS on the first line that is not JSON — it does not skip it — so a single
# notice printed ahead of the stream empties both `stream_summary` and `hat_init_facts`, the two
# `2>/dev/null || echo ""` guards swallow the rc, and the four numbers fall back to `null`: r1
# finding #7 back, now with a green sensor on top of it. The fix is the shape `run_phase` already
# uses (stderr to a sibling `.err`), and THIS is the world that tells the two shapes apart.
kitguard_reset
CLW3="$OUTSIDE/close-ledger-dirty-stderr"
kitguard_world "$CLW3"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$CLW3/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-9\n---\n# TICKET\n' > "$CLW3/docs/handoffs/$MISSION/10-ticket.md"
cat > "$OUTSIDE/stub/acli" <<'STUB'
#!/usr/bin/env bash
printf '[]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
# The SAME stream every other stub replays, plus one ordinary notice on stderr — the kind a real
# `claude` prints (a deprecation, an update notice). Nothing else about this world differs.
CLOSE_STDERR_MARK="$OUTSIDE/close-stderr-was-written"
rm -f "$CLOSE_STDERR_MARK"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$KIT_SESSION_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$KIT_SESSION_COUNT"
printf 'armed\n' > "$CLOSE_STDERR_MARK"
printf 'Warning: some notice on stderr\n' >&2
cat "$INIT_CLEAN"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
( cd "$CLW3" && "$FAKEKIT/bin/sdd" close "$MISSION" >/dev/null 2>&1 ) || true
# FLOOR, and it is the whole assertion: without proof that the stub actually printed to stderr,
# a green here would only mean "the poison was never armed" — the regime this file refuses.
#
# ⚠️ r3 finding #3, and the floor used to be dependent on the very property it guards: `armed:` read
# the `.err` file, which exists ONLY because of the fix, so under the mutant it answered
# `armed:false` — "the poison was never armed" in exactly the world where it went off, and the pair
# `armed:true pure:false` the comment promises was unreachable. The witness now comes from the
# STUB's own side: a marker the stub writes on the line before it prints to stderr, in a directory
# no redirection of `cmd_close` can reach. It says the same thing under both shapes of the code,
# which is what makes it a floor and not a second reading of the fix.
CLOSE_DIRTY_STREAM="$(find "$CLW3/.sdd/logs/$MISSION" -name '*.stream.jsonl' 2>/dev/null | tail -1 || true)"
CLOSE_DIRTY_ARMED=false
if [ -s "$CLOSE_STDERR_MARK" ]; then CLOSE_DIRTY_ARMED=true; fi
# The stream file has to be PURE JSON — every line parseable — which is the property the `.err`
# sibling buys and `2>&1` destroys. Asked of the file itself, not of the row, so it names the cause.
#
# ⚠️ r3 finding #5: `jq -e` was the wrong question. `-e` makes the rc depend on the LAST value, so a
# file that is 100% JSON whose final value is `null`/`false` exits 1 — indistinguishable from the 5
# that a parse error gives, which is the only rc this line wants. Failed CLOSED today (the fixture
# ends on the `result` object), so it was robustness and not a fail-open; without `-e` the rc says
# "parseable" and nothing else.
CLOSE_DIRTY_PURE=false
if [ -n "$CLOSE_DIRTY_STREAM" ] && jq . "$CLOSE_DIRTY_STREAM" >/dev/null 2>&1; then CLOSE_DIRTY_PURE=true; fi
assert_eq "close keeps stderr out of the stream it parses, so a noisy session still carries its money" \
  "armed:true pure:true 0.0362104 2.1.260" \
  "armed:$CLOSE_DIRTY_ARMED pure:$CLOSE_DIRTY_PURE $(rows 'select(.event == "close") | "\(.cost_usd) \(.harness)"')"
# Both readers have to ADMIT the fourth event, or a row the runner wrote on purpose lands in
# `excluded.unrecognized` — which the judge prompt is told to read as a bug in the kit itself. This
# is the measured regression `gate_pass` already paid for once (`unrecognized: 1` over a ledger of
# four sessions and one recorded closure); the pair below is what stops the fourth event repeating
# it, in both programs, over the SAME file.
#
# ⚠️ It lives HERE, and the position is the assertion. r2 finding #2: the pair used to sit in the
# already-Done arm below — three lines after `kitguard_reset` truncates the ledger and right after
# the assertion that PROVES `rows:0` — so it asked two readers to admit a row that was not in the
# file. Both answer `0 unrecognized` over an empty ledger no matter what they admit, and sabotaging
# `is_close` alone in both programs left it green while its neighbours died. An admission assertion
# whose input carries nothing of what it admits is an assertion about nothing.
CLOSE_ADMIT_ROWS="$(rows 'select(.event == "close") | 1' | grep -c . || true)"
assert_eq "floor: the close admission pair reads a ledger carrying a close row" "1" "$CLOSE_ADMIT_ROWS"
# ⚠️ SECOND FLOOR, and r3 finding #1 is why there are two. The row being in the FILE is not the row
# being in the READING: `sdd autonomy` shows only the rows born in the repo it is invoked from
# (`ledger_row_is_local`), and this close row is born in `$CLW3` while the command used to run from
# `$FIX`. It was discarded as `other_repo` BEFORE any classification, the command fell into the
# "none of the N row(s) ... were born in this repo" arm — which prints no `unrecognized` line no
# matter what the reader admits — and the `human:` term of the pair below was a CONSTANT. Measured:
# sabotaging `is_close` in cmd_autonomy alone killed the two neighbouring assertions and left the
# one whose title says "both readers" green. Running the human reader inside the row's own repo is
# the fix; this floor is what keeps it honest, because a future cwd change puts the term back to a
# constant in silence.
CLOSE_AUT="$( CDPATH='' cd "$CLW3" && "$SDD" autonomy 2>&1 || true )"
assert_eq "floor: the human reader reads the repo the close row was born in" "0" \
  "$(grep -cF 'were born in this repo' <<< "$CLOSE_AUT" || true)"
CLOSE_SER="$( "$SDD" kaizen --series 2>/dev/null || true )"
assert_eq "both readers admit the close row instead of filing it as unrecognized" \
  "human:0 judge:0" \
  "human:$(grep -cE '[0-9]+ unrecognized row' <<< "$CLOSE_AUT" || true) judge:$(jq -r '.excluded.unrecognized // 0' <<< "$CLOSE_SER" 2>/dev/null || echo ?)"
# THE OTHER HALF of the differential: an issue JIRA already reports Done returns before any session
# is bought, and a closure nobody paid for is not a row.
kitguard_reset
CLW2="$OUTSIDE/close-ledger-already-done"
kitguard_world "$CLW2"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$CLW2/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-9\n---\n# TICKET\n' > "$CLW2/docs/handoffs/$MISSION/10-ticket.md"
cat > "$OUTSIDE/stub/acli" <<'STUB'
#!/usr/bin/env bash
printf '[{"key":"SQ-9","fields":{"status":{"name":"Done"}}}]\n'
STUB
chmod +x "$OUTSIDE/stub/acli"
kitguard_stub "" 1
( cd "$CLW2" && "$FAKEKIT/bin/sdd" close "$MISSION" >/dev/null 2>&1 ); CLOSE_DONE_RC=$?
# `sessions:0` is this half's own floor: without it "no row" is also the answer of a world where
# the close never ran at all, and the assertion would be about nothing.
assert_eq "close writes no row when no session was spent — the already-Done arm" \
  "rc:0 sessions:0 rows:0" \
  "rc:$CLOSE_DONE_RC sessions:$(kitguard_sessions) rows:$(rows 'select(.event == "close") | 1' | grep -c . || true)"
rm -f "$OUTSIDE/stub/acli"
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# =============================================================================
# THE REVIEW SCOPE GUARD — the reviewer finds, the executor fixes
# =============================================================================
# Since 20260901-o-revisor-so-acha the REVIEW session is READ-ONLY over the code: it reproduces,
# grades honestly, and turns every finding that must be fixed into an `R<n>` increment the EXEC
# phase closes in a session of its own. `review_scope_check` is the instrument that says whether
# the contract held — a WARN and a journal line, never a boundary, exactly like the kit guard one
# screen up. The prompt is what asks; this is what measures.
#
# THREE DOORS, one probe each, the shape CLAUDE.md spells out: cmd_run's first pass, cmd_run's
# inline retry, and cmd_retry. `cmd_close` is the fourth kit-guard door and deliberately NOT a
# fourth here — it runs with `phase=CLOSE`, and the function's first line answers only to REVIEW.
#
# The regimes below are built on a world of their own rather than on $FIX: this block has to derive
# REVIEW with no `--phase` flag (the retry door lives past `--max-phases`, which returns before
# cmd_run ever spends its retry), and a run that takes several laps would leave $FIX in a state the
# assertions after this block describe.

# reviewscope_world <dir> [HANDOFF_DIR, as the target repo spells it] — a target repo sitting at
# REVIEW with nothing left pending: the increment is `done` and its commit is an ancestor of HEAD,
# the EXEC handoff is on disk and QA is skipped, so `current_phase` derives REVIEW without being
# told. CALLED, never substituted: it cds and writes, and there is nothing here worth losing to a
# subshell.
#
# The second argument is the SPELLING of the key and never the directory: the mission always lands
# in `docs/handoffs/$MISSION` on disk, because a trailing slash resolves to the same directory and
# regime 5 is about the string the allowlist matches, not about where the files are.
reviewscope_world() {
  mkdir -p "$1"
  ( cd "$1" || exit 1
    git init -q -b main
    git config user.email "fixture@example.com"
    git config user.name "Fixture"
    # core.quotePath is git's OWN DEFAULT; it is pinned here so regime 6 measures the world it
    # names on a machine whose ~/.gitconfig turned it off — a probe whose venom depends on the
    # reader's global config is a probe that quietly stops being one. Regimes 1-5 are all-ASCII,
    # so for them this line is a no-op.
    git config core.quotePath true
    mkdir -p bin tests
    printf 'echo hello\n' > bin/tool.sh
    printf 'sensor 1\n' > tests/health-baseline.txt
    : > TODO.md
    "$SDD" install >/dev/null
    cat > .sdd/config.sh <<CFG
PROJECT_NAME="reviewscope"
DEFAULT_BRANCH="main"
TEST_CMD="true"
E2E_CMD=""
HANDOFF_DIR="${2:-docs/handoffs}"
QA_DOCS_PATH="docs/qa"
TODO_FILE="TODO.md"
JIRA_ENABLED=false
CFG
    mkdir -p "docs/handoffs/$MISSION"
    cat > "docs/handoffs/$MISSION/00-missao.md" <<'MIS'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
MIS
    : > "docs/handoffs/$MISSION/01-plano.md"
    printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "docs/handoffs/$MISSION/20-handoff-exec.md"
    printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "docs/handoffs/$MISSION/30-handoff-qa.md"
    git add -A && git commit -qm "chore: fixture mission"
    # Same ordering as every other done-increment fixture in this file: the hash is read BEFORE the
    # commit that carries it, and a commit follows — gate_EXEC demands an ANCESTOR of HEAD.
    cat > "docs/handoffs/$MISSION/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | done | $(git rev-parse --short HEAD) |
EOF
    git add -A && git commit -qm "chore: the increment is done, the mission is in REVIEW" ) >/dev/null 2>&1
}

# reviewscope_stub <dir> <invocation to fire on> <code|clean> — the REVIEW session.
#
# On the chosen invocation it lands `40-review-r1.md` graded B and rewrites the checkpoint with an
# `R1` line, which is precisely what the new contract asks of the reviewer; in `code` mode it also
# edits a tracked source file, which is precisely what it must not do. Every other invocation does
# NOTHING, and that is what makes the retry regime reachable: cmd_run spends its inline retry only
# when the first pass moved no disk at all.
#
# TARGETED `git add`, never `-A`: a blanket add inside the world would sweep up whatever else the
# run happened to drop there, and the assertion would stop being about the files the session
# actually wrote. `clean` mode writes all THREE allowed paths — the mission directory, $TODO_FILE
# and tests/health-baseline.txt — so the control is a statement about the allowlist rather than
# about one entry of it.
#
# The optional FOURTH argument is one more file the round drops inside its own mission directory,
# named by the caller. Regime 6 uses it for a name that is not ASCII; it is empty everywhere else,
# and then the block below is written into the stub as a dead `if [ -n "" ]`.
REVIEWSCOPE_COUNT="$OUTSIDE/reviewscope-count"
reviewscope_stub() {   # <dir> <fire on> <code|clean> [extra file inside the mission directory]
  local extra="${4:-}"
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$REVIEWSCOPE_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$REVIEWSCOPE_COUNT"
if [ "\$n" -eq $2 ]; then
  cat > "$1/docs/handoffs/$MISSION/40-review-r1.md" <<'MD'
---
fase: REVIEW
gate: r1 landed with one real finding
---
### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Correctness | B | One real finding, handed to EXEC as R1. |
MD
  cat > "$1/docs/handoffs/$MISSION/checkpoint.md" <<'CK'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| R1 | finding one | \`true\` → 0 | pending | — |
CK
  printf 'a finding for the executor\n' >> "$1/TODO.md"
  printf 'sensor 2\n' > "$1/tests/health-baseline.txt"
  git -C "$1" add "docs/handoffs/$MISSION/40-review-r1.md" "docs/handoffs/$MISSION/checkpoint.md" TODO.md tests/health-baseline.txt
  if [ -n "$extra" ]; then
    printf 'one more artifact of the round\n' > "$1/docs/handoffs/$MISSION/$extra"
    git -C "$1" add "docs/handoffs/$MISSION/$extra"
  fi
  if [ "$3" = "code" ]; then
    printf 'echo fixed by the reviewer\n' > "$1/bin/tool.sh"
    git -C "$1" add bin/tool.sh
  fi
  git -C "$1" commit -qm "chore: round one landed"
fi
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}

reviewscope_sessions() { cat "$REVIEWSCOPE_COUNT" 2>/dev/null || printf 0; }
# The names the journal line reports, or "" when there is no line. `-F': '` (colon SPACE) and not
# `-F:`: the ISO timestamp that opens every journal line is full of bare colons and none of them is
# followed by a space.
# DECLARED LIMIT (D15): `$NF` keeps the LAST field, so a reported path that itself contains
# `": "` is truncated to whatever follows the final one, silently and in the diagnostic only.
# Not a fail-open — the assertions that read this helper compare it against a fixture whose paths
# are house-style (no colon), so a truncation here changes the compared value and turns the probe
# RED rather than green; what degrades is the message a human reads on the way to the cause. The
# honest fix is to recover the list by a separator a path cannot hold, not to widen the split.
reviewscope_files() { awk -F': ' '/HAT-CROSSED/ { print $NF; exit }' <<< "$1"; }
# The warn and the BLOCKED line both carry the reason; `warns` counts the warn alone.
reviewscope_warns() { grep -v 'BLOCKED' <<< "$1" | grep -c 'outside its writes'; }

# 1. DOOR 1 — the first pass of cmd_run's loop. `--phase REVIEW --max-phases 1` holds the run to the
#    one session this regime is about; the ceiling returns before the inline retry, which is why
#    regime 2 below cannot use it. `phase:REVIEW` is demanded so a call copied from the kit guard
#    with the wrong label still fails, and `files:bin/tool.sh` so a line that fired over the
#    reviewer's OWN artifacts — the failure mode that would make the guard noise — still fails.
echo "== the hat crossed its boundary: the reviewer that edits code stops the line =="
rm -f "$REVIEWSCOPE_COUNT"
RS1="$OUTSIDE/reviewscope-door1"
reviewscope_world "$RS1"
reviewscope_stub "$RS1" 1 code
: > "$LEDGER"
RS1_ERR="$( cd "$RS1" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )"; RS1_RC=$?
RS1_LOG="$(cat "$RS1/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "a REVIEW session that edited code outside its writes: is logged HAT-CROSSED, and the line stops" \
  "sessions:1 lines:1 warns:1 phase:REVIEW n:1 files:bin/tool.sh rc:3 kind:hat-crossed" \
  "sessions:$(reviewscope_sessions) lines:$(grep -c 'HAT-CROSSED' <<< "$RS1_LOG") warns:$(reviewscope_warns "$RS1_ERR") phase:$(grep -oE 'HAT-CROSSED[[:space:]]+[A-Z]+' <<< "$RS1_LOG" | head -1 | awk '{print $2}') n:$(num_before "$RS1_LOG" 'path\(s\) outside') files:$(reviewscope_files "$RS1_LOG") rc:$RS1_RC kind:$(hat_rows)"

# 2. CONTROL, and it carries the whole allowlist. The same world, the same session count, a session
#    that COMMITS — `committed:1` is the floor, without which `lines:0` is also the answer of a run
#    that never opened anything — writing the round, the checkpoint, $TODO_FILE and the health
#    baseline. Every one of those is a path the new contract expects the reviewer to touch, so a
#    guard that flagged them would fire on every healthy round and train its only reader to scroll.
rm -f "$REVIEWSCOPE_COUNT"
RS2="$OUTSIDE/reviewscope-control"
reviewscope_world "$RS2"
reviewscope_stub "$RS2" 1 clean
RS2_HEAD_BEFORE="$(git -C "$RS2" rev-parse HEAD)"
RS2_ERR="$( cd "$RS2" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )"
RS2_LOG="$(cat "$RS2/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "a REVIEW session that only wrote the round and the checkpoint is not flagged" \
  "sessions:1 committed:1 lines:0 warns:0" \
  "sessions:$(reviewscope_sessions) committed:$([ "$RS2_HEAD_BEFORE" != "$(git -C "$RS2" rev-parse HEAD)" ] && echo 1 || echo 0) lines:$(grep -c 'HAT-CROSSED' <<< "$RS2_LOG") warns:$(reviewscope_warns "$RS2_ERR")"

# 3. DOOR 2 — cmd_run's INLINE RETRY has a check of its own, and only it can see this: the first
#    session moves nothing (which is exactly what makes the runner spend the retry), the RETRY is
#    the one that commits into bin/, and door 1 of that lap had already looked and found an
#    unchanged HEAD. Measured the same way as the kit guard's sibling regime — delete the retry
#    call site and regimes 1 and 2 stay green while this one reports nothing.
rm -f "$REVIEWSCOPE_COUNT"
RS3="$OUTSIDE/reviewscope-retry"
reviewscope_world "$RS3"
reviewscope_stub "$RS3" 2 code
: > "$LEDGER"
RS3_ERR="$( cd "$RS3" && "$SDD" run "$MISSION" 2>&1 >/dev/null )"; RS3_RC=$?
RS3_LOG="$(cat "$RS3/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "the inline retry door logs HAT-CROSSED too, and stops" \
  "retried:1 lines:1 warns:1 files:bin/tool.sh rc:3 kind:hat-crossed" \
  "retried:$([ "$(reviewscope_sessions)" -ge 2 ] && echo 1 || echo 0) lines:$(grep -c 'HAT-CROSSED' <<< "$RS3_LOG") warns:$(reviewscope_warns "$RS3_ERR") files:$(reviewscope_files "$RS3_LOG") rc:$RS3_RC kind:$(hat_rows)"

# 4. DOOR 3 — `sdd retry` is another door that opens a session which commits, and it does not go
#    through cmd_run's loop at all: its call is its own. THIS REGIME WAS MISSING when the guard
#    first went green, and the sabotage pass is what said so: deleting the cmd_retry call left
#    regimes 1-3 green and the suite at rc 0, which is the definition of a door whose removal no
#    assertion notices. Written the moment that was measured, never after.
rm -f "$REVIEWSCOPE_COUNT"
RS4="$OUTSIDE/reviewscope-retry-cmd"
reviewscope_world "$RS4"
reviewscope_stub "$RS4" 1 code
: > "$LEDGER"
RS4_ERR="$( cd "$RS4" && "$SDD" retry "$MISSION" 2>&1 >/dev/null )"; RS4_RC=$?
RS4_LOG="$(cat "$RS4/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "sdd retry is another door that opens a REVIEW session, and it is guarded too" \
  "sessions:1 lines:1 warns:1 files:bin/tool.sh rc:3 kind:hat-crossed" \
  "sessions:$(reviewscope_sessions) lines:$(grep -c 'HAT-CROSSED' <<< "$RS4_LOG") warns:$(reviewscope_warns "$RS4_ERR") files:$(reviewscope_files "$RS4_LOG") rc:$RS4_RC kind:$(hat_rows)"

# 5. THE ALLOWLIST IS A GLOB MATCHED AGAINST A STRING, and the two sides of that match come from
#    different worlds: `git diff --name-only` prints a path git has already normalised, while
#    `$HANDOFF_DIR` arrives VERBATIM from the target repo's .sdd/config.sh. `HANDOFF_DIR=
#    "docs/handoffs/"` — a spelling nothing in the kit forbids, documents against, or normalises —
#    makes the pattern `docs/handoffs//<mission>/*`, which matches no path git ever prints. The
#    round's OWN report is then counted as code, and the guard warns on EVERY healthy round: the
#    noise the allowlist exists to prevent, reachable through a config key rather than a bug.
#
#    `slash:1` is the floor that the venom is ARMED. Without it a world whose config quietly lost
#    the trailing slash would satisfy this regime by being regime 2 over again — a probe concluding
#    about a world it never built, which is the failure this file has already paid for twice.
#
#    The expectation string after that floor is regime 2's, character for character, ON PURPOSE:
#    the two regimes are the differential ("the slash reads the same as no slash"), and writing it
#    out literally on both sides is what stops them from drifting into agreement by moving together.
rm -f "$REVIEWSCOPE_COUNT"
RS5="$OUTSIDE/reviewscope-trailing-slash"
reviewscope_world "$RS5" "docs/handoffs/"
reviewscope_stub "$RS5" 1 clean
RS5_HEAD_BEFORE="$(git -C "$RS5" rev-parse HEAD)"
RS5_ERR="$( cd "$RS5" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )"
RS5_LOG="$(cat "$RS5/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
assert_eq "a trailing slash in HANDOFF_DIR does not turn a healthy round into a warning" \
  "slash:1 sessions:1 committed:1 lines:0 warns:0" \
  "slash:$(grep -c 'HANDOFF_DIR="docs/handoffs/"$' "$RS5/.sdd/config.sh") sessions:$(reviewscope_sessions) committed:$([ "$RS5_HEAD_BEFORE" != "$(git -C "$RS5" rev-parse HEAD)" ] && echo 1 || echo 0) lines:$(grep -c 'HAT-CROSSED' <<< "$RS5_LOG") warns:$(reviewscope_warns "$RS5_ERR")"

# 6. THE OTHER SIDE OF THAT SAME MATCH — and this one is git's doing, not the config key's. With
#    `core.quotePath` (git's DEFAULT) a tracked path carrying one byte outside ASCII leaves
#    `git diff --name-only` C-quoted and octal-escaped: `"docs/handoffs/<mission>/round\302\267
#    one.md"`. It OPENS WITH A `"`, so it matches no arm of the allowlist, and a file the round
#    wrote INSIDE its own mission directory is counted as code — the guard shouting on a healthy
#    round, which is regime 2's failure reached by a filename instead of by a config key.
#
#    THE NAME BELOW CARRIES A MIDDLE DOT AND NOT AN ACCENT, and that is a constraint of this file
#    rather than of the property. git quotes PER BYTE: every byte >= 0x80 goes the same way, so the
#    real-world instance — a mission artifact named in pt-BR, in the repo whose OUTPUT_LANG is
#    pt-BR — travels this exact code path. It cannot be typed here: tests/ is the kit's ENGLISH
#    surface and check-lang.sh reads a Latin-1 LETTER class, so an accented filename would fail the
#    language sensor, and rewording a file to quiet a detector is what that sensor's own header
#    forbids. `·` is non-ASCII (C2 B7), is not a Latin-1 letter, and is punctuation the kit already
#    writes on nearly every page. Verified by hand that the two spellings quote identically.
#
#    `nonascii:1` is the floor that the venom is ARMED. It reads the RAW diff of the fixture, where
#    core.quotePath is pinned on, so the runner's command-line override cannot reach it, and it
#    demands the ESCAPED spelling — without that floor a world where git printed the literal path
#    would satisfy this regime by being regime 2 over again, which is the vacuous probe this file
#    has already paid for twice.
#
#    The expectation after the floor is regime 2's, character for character, for regime 5's reason:
#    the claim is "a non-ASCII name reads the same as an ASCII one", and that is a differential.
rm -f "$REVIEWSCOPE_COUNT"
RS6="$OUTSIDE/reviewscope-nonascii"
reviewscope_world "$RS6"
reviewscope_stub "$RS6" 1 clean "round·one.md"
RS6_HEAD_BEFORE="$(git -C "$RS6" rev-parse HEAD)"
RS6_ERR="$( cd "$RS6" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )"
RS6_LOG="$(cat "$RS6/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
RS6_RAW="$(git -C "$RS6" diff --name-only "$RS6_HEAD_BEFORE" HEAD 2>/dev/null || true)"
assert_eq "a mission-directory file whose name is not ASCII is not flagged HAT-CROSSED" \
  "nonascii:1 sessions:1 committed:1 lines:0 warns:0" \
  "nonascii:$(grep -cF 'round\302\267one.md' <<< "$RS6_RAW") sessions:$(reviewscope_sessions) committed:$([ "$RS6_HEAD_BEFORE" != "$(git -C "$RS6" rev-parse HEAD)" ] && echo 1 || echo 0) lines:$(grep -c 'HAT-CROSSED' <<< "$RS6_LOG") warns:$(reviewscope_warns "$RS6_ERR")"

# 7. THE WARNING BRANCH CANNOT STOP THE LINE. Every regime above measures what the guard SAYS;
#    this one measures what saying it COSTS. The warn is followed by `pipeline_log_line`, whose
#    last act is a `printf` redirected into a file the runner does not own — and under `set -e` a
#    failed redirection kills the shell where it happens, so the sentence three places of this kit
#    repeat ("it warns and records; it does not stop the line") stopped being true the moment
#    `.sdd/logs/<mission>/pipeline.log` could not be written.
#
#    THE FIRST VICTIM IS NOT THE GUARD, which is why the fix is not a `|| true` at the guard's call
#    site. Measured in exactly this world before the fix: `sdd run` died inside `pipeline_log_line`
#    on run_phase's OWN session line — one caller earlier — with `rc=1`, no ledger row and the
#    guard never reached. Guarding only the guard would have left the runner dying one line up
#    while its header claimed the property. So the guard lives in the ONE definition, beside the
#    DRY_RUN and empty-path guards already there and for the reason that function's header gives:
#    a caller added tomorrow is born with it.
#
#    `armed:1` is the floor that the venom is ARMED — as root, or on a filesystem that ignores the
#    mode, this regime would quietly be regime 1 under another name. `warns:1` is the floor that
#    the GUARD FIRED: a run that never triggered it would reach the ledger trivially. `journal:1`
#    and not 2 pins the announcement as ONE-SHOT — two journal writes fail in this run (run_phase's
#    line and the guard's), and a warning repeated per line would train its only reader to scroll,
#    which is what the allowlist above exists to prevent. `rc:0 rows:1` is the property itself: the
#    run ended cleanly and reached the line AFTER the guard, which is the ledger row.
rm -f "$REVIEWSCOPE_COUNT"
RS7="$OUTSIDE/reviewscope-nojournal"
reviewscope_world "$RS7"
reviewscope_stub "$RS7" 1 code
mkdir -p "$RS7/.sdd/logs/$MISSION"
: > "$RS7/.sdd/logs/$MISSION/pipeline.log"
chmod 000 "$RS7/.sdd/logs/$MISSION/pipeline.log"
RS7_ARMED=0
( printf 'x' >> "$RS7/.sdd/logs/$MISSION/pipeline.log" ) 2>/dev/null || RS7_ARMED=1
: > "$LEDGER"
RS7_ROWS_BEFORE="$(nrows)"
RS7_RC=0
RS7_ERR="$( cd "$RS7" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )" || RS7_RC=$?
assert_eq "the hat guard still stops the line when the pipeline log cannot be written — the ledger row is the artifact" \
  "armed:1 sessions:1 warns:1 journal:1 rc:3 rows:2 kind:hat-crossed" \
  "armed:$RS7_ARMED sessions:$(reviewscope_sessions) warns:$(reviewscope_warns "$RS7_ERR") journal:$(grep -c 'the pipeline journal at' <<< "$RS7_ERR") rc:$RS7_RC rows:$(( $(nrows) - RS7_ROWS_BEFORE )) kind:$(hat_rows)"

# 8. THE SAME FAILURE, IN THE CHANNEL THE HUMAN ACTUALLY READS. Regime 7 measured that the run
#    SURVIVES an unwritable journal, and stopped there — the evidence for this regime was already
#    sitting in `RS7_ERR` and no assertion looked at it. `2>/dev/null` was written to the RIGHT of
#    the `>>` in both writers, and bash applies redirections LEFT TO RIGHT: when the `open` of the
#    append fails, the shell's own complaint goes to an fd 2 that has not been redirected yet. So
#    the curated one-shot regime 7 pins with `journal:1` arrived escorted by one raw
#    `Permission denied` PER journal line, in the same stderr — the one-shot defeated where its
#    only reader stands. Reproduced before this regime was written, in a throwaway script: three
#    calls, `2>` on the right ⇒ 3 raw lines; `2>` on the left ⇒ 0, with the guard branch still
#    firing.
#
#    ONE ASSERTION, BOTH WRITERS, and that is not tidiness. `pipeline_log_line` and
#    `autonomy_append` carry the same spelling because the R8 of `20260901-o-revisor-so-acha`
#    aligned them on purpose ("one rule, one spelling, in both writers"); two assertions that can
#    be closed one at a time are how the two spellings drift apart a third time. Hence a world in
#    which BOTH files are unwritable, with a floor per venom.
#
#    THE RAW COUNT IS A SUBTRACTION AND NOT A MESSAGE MATCH, deliberately: the shell's complaint is
#    `<script>: line N: <path>: <strerror>`, and both halves after the path are LOCALE-dependent —
#    neither the word before the line number nor the `strerror` is English on a machine whose
#    locale is not (measured on this one, whose two words cannot be written on the kit's English
#    surface — the constraint regime 6 above spells out). What is stable is the PATH, which every raw
#    line names and which both curated warnings embed. So `named - curated` counts exactly the
#    lines that mention a journal path without being one of the kit's own sentences, in any locale.
#
#    `jarmed:1 larmed:1` are the floors that each venom is ARMED — as root, or on a filesystem that
#    ignores the mode, this regime would quietly become regime 1 with a longer name. `journal:1`
#    and `ledger:1` are the floor that each writer was actually REACHED and warned: `raw:0` over a
#    run where neither write failed is the answer of a world nobody built. `rc:0` keeps regime 7's
#    property from regressing here — the ledger row cannot be the witness in this world, because
#    the ledger is the second thing this regime breaks.
rm -f "$REVIEWSCOPE_COUNT"
RS8="$OUTSIDE/reviewscope-rawerror"
reviewscope_world "$RS8"
reviewscope_stub "$RS8" 1 code
mkdir -p "$RS8/.sdd/logs/$MISSION" "$OUTSIDE/rs8-state"
: > "$RS8/.sdd/logs/$MISSION/pipeline.log"
: > "$OUTSIDE/rs8-state/autonomy-log.jsonl"
chmod 000 "$RS8/.sdd/logs/$MISSION/pipeline.log" "$OUTSIDE/rs8-state/autonomy-log.jsonl"
RS8_JARMED=0
RS8_LARMED=0
( printf 'x' >> "$RS8/.sdd/logs/$MISSION/pipeline.log" ) 2>/dev/null || RS8_JARMED=1
( printf 'x' >> "$OUTSIDE/rs8-state/autonomy-log.jsonl" ) 2>/dev/null || RS8_LARMED=1
RS8_RC=0
RS8_ERR="$( cd "$RS8" && SDD_STATE_DIR="$OUTSIDE/rs8-state" "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 2>&1 >/dev/null )" || RS8_RC=$?
RS8_NAMED="$(grep -cE 'pipeline\.log|autonomy-log\.jsonl' <<< "$RS8_ERR")"
RS8_CURATED="$(grep -cE 'the pipeline journal at|could not write the autonomy ledger at' <<< "$RS8_ERR")"
# ledger:2 since the hat guard stops the line: the session row AND the blocked row both try the
# unwritable file, and each is refused with the curated sentence — never the raw redirection.
assert_eq "neither journal writer leaks a raw redirection error when its file cannot be written" \
  "jarmed:1 larmed:1 sessions:1 journal:1 ledger:2 raw:0 rc:3" \
  "jarmed:$RS8_JARMED larmed:$RS8_LARMED sessions:$(reviewscope_sessions) journal:$(grep -c 'the pipeline journal at' <<< "$RS8_ERR") ledger:$(grep -c 'could not write the autonomy ledger at' <<< "$RS8_ERR") raw:$(( RS8_NAMED - RS8_CURATED )) rc:$RS8_RC"

# 9. THE SESSION'S GIT LABEL (issue #51, part 1). Every session runs under
#    GIT_REFLOG_ACTION=sdd:<step>:<sid8>, so every commit, amend, checkout or reset it makes lands in
#    the reflog carrying WHO made it — the artifact hat_guard_check reads to tell the session's
#    commits from a concurrent writer's. The close session opens its own `claude` outside
#    run_phase, so it is a door of its own and is asserted in the same outcome.
#    The 8 hex are compared against the NAME of the session's log file: that is the cross-proof
#    that the label names this invocation, and not some id that merely has the right shape.
RS9="$OUTSIDE/reviewscope-label"
RS9_LABELS="$OUTSIDE/git-labels"
reviewscope_world "$RS9"
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf '%s\n' "\$GIT_REFLOG_ACTION" >> "$RS9_LABELS"
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
rm -f "$RS9_LABELS"
( cd "$RS9" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 ) >/dev/null 2>&1
RS9_RUN="$(head -n 1 "$RS9_LABELS" 2>/dev/null || true)"
RS9_LOGHEX=""
for f in "$RS9/.sdd/logs/$MISSION"/REVIEW-*.json; do
  [ -e "$f" ] || continue
  RS9_LOGHEX="${f##*-}"; RS9_LOGHEX="${RS9_LOGHEX%.json}"; break
done
RS9_CL="$OUTSIDE/label-close"
kitguard_world "$RS9_CL"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$RS9_CL/.sdd/config.sh"
printf -- '---\nfase: TICKET\nissue: SQ-1\n---\n# TICKET\n' > "$RS9_CL/docs/handoffs/$MISSION/10-ticket.md"
( cd "$RS9_CL" && git add -A && git commit -qm "chore: ticket" ) >/dev/null
printf '#!/usr/bin/env bash\nprintf "[]\\n"\n' > "$OUTSIDE/stub/acli"
chmod +x "$OUTSIDE/stub/acli"
rm -f "$RS9_LABELS"
( cd "$RS9_CL" && "$FAKEKIT/bin/sdd" close "$MISSION" ) >/dev/null 2>&1
RS9_CLOSE="$(head -n 1 "$RS9_LABELS" 2>/dev/null || true)"
rm -f "$OUTSIDE/stub/acli"
assert_eq "every session runs under its own git label, the close session too" \
  "run:1 log:1 close:1" \
  "run:$(grep -cE '^sdd:REVIEW:[0-9a-f]{8}$' <<< "$RS9_RUN") log:$(if [ -n "$RS9_LOGHEX" ] && [ "$RS9_RUN" = "sdd:REVIEW:$RS9_LOGHEX" ]; then echo 1; else echo 0; fi) close:$(grep -cE '^sdd:CLOSE:[0-9a-f]{8}$' <<< "$RS9_CLOSE")"

# 10-12. THE COMMIT HAS AN OWNER (issue #51, part 2; ADR 0012). The REVIEW session lands its round
#    WITH its label, and then one more commit touches bin/tool.sh — outside the reviewer's writes: —
#    in one of three ways: WITHOUT the label (`env -u GIT_REFLOG_ACTION`, which is what a human
#    committing from another shell into the same checkout looks like in the reflog), WITH it (the
#    session's own), or without it but INSIDE the writes:. The first used to stop as `hat-crossed`,
#    blaming the hat and naming two wrong remedies; it stops now as `foreign-commit`, naming the
#    commit. Both STOP: the attribution picks the kind and the remedy, never whether the line stops —
#    a session that stripped its own label would otherwise cross its hat for free.
foreign_stub() {   # foreign_stub <dir> <foreign|labelled|inside|roundtrip|rebase>
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
cat > "$1/docs/handoffs/$MISSION/40-review-r1.md" <<'MD'
---
fase: REVIEW
gate: r1 landed with one real finding
---
### Overall Grade

| Criterion | Grade | Rationale |
|---|---|---|
| Correctness | B | One real finding, handed to EXEC as R1. |
MD
git -C "$1" add "docs/handoffs/$MISSION/40-review-r1.md"
git -C "$1" commit -qm "chore: round one landed"
case "$2" in
  foreign)  printf 'echo from elsewhere\n' > "$1/bin/tool.sh"; git -C "$1" add bin/tool.sh
            env -u GIT_REFLOG_ACTION git -C "$1" commit -qm "chore: a concurrent writer" ;;
  labelled) printf 'echo from elsewhere\n' > "$1/bin/tool.sh"; git -C "$1" add bin/tool.sh
            git -C "$1" commit -qm "chore: a concurrent writer" ;;
  inside)   printf 'a note\n' > "$1/docs/handoffs/$MISSION/notes.md"; git -C "$1" add "docs/handoffs/$MISSION/notes.md"
            env -u GIT_REFLOG_ACTION git -C "$1" commit -qm "chore: a concurrent writer" ;;
  roundtrip) git -C "$1" checkout -q elsewhere; git -C "$1" checkout -q main ;;
  rebase)   git -C "$1" rebase -q elsewhere ;;
esac
cat "$STREAM_SAMPLE"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
# foreign_run <dir> — PUBLISHES FR_RC, FR_LOG and FR_KIND. CALLED, never `$( )`.
foreign_run() {
  : > "$LEDGER"
  FR_RC=0
  ( cd "$1" && "$SDD" run "$MISSION" --phase REVIEW --max-phases 1 ) >/dev/null 2>&1 || FR_RC=$?
  FR_LOG="$(cat "$1/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true)"
  FR_KIND="$(hat_rows)"
}
RSF="$OUTSIDE/reviewscope-foreign"
reviewscope_world "$RSF"
foreign_stub "$RSF" foreign
foreign_run "$RSF"
RSF_RC="$FR_RC"; RSF_LOG="$FR_LOG"; RSF_KIND="$FR_KIND"
RSF_SHA="$(git -C "$RSF" rev-parse HEAD)"; RSF_SHA="${RSF_SHA:0:7}"
RSF_NAMED="$(grep 'FOREIGN-COMMIT' <<< "$RSF_LOG" | grep -F "$RSF_SHA" | grep -c 'a concurrent writer')"
RSL="$OUTSIDE/reviewscope-labelled"
reviewscope_world "$RSL"
foreign_stub "$RSL" labelled
foreign_run "$RSL"
assert_eq "a commit without the session label stops the line as foreign-commit, the same commit with it as hat-crossed" \
  "rc=3 kind=foreign-commit journal=1 named=1 hat=0 · rc=3 kind=hat-crossed" \
  "rc=$RSF_RC kind=$RSF_KIND journal=$(grep -c 'FOREIGN-COMMIT' <<< "$RSF_LOG") named=$RSF_NAMED hat=$(grep -c 'HAT-CROSSED' <<< "$RSF_LOG") · rc=$FR_RC kind=$FR_KIND"
# Inside the writes: a foreign commit is nobody's crossing, exactly as today. `fired:1` is the floor:
# a stub that stopped committing would satisfy every zero on the right.
RSI="$OUTSIDE/reviewscope-inside"
reviewscope_world "$RSI"
foreign_stub "$RSI" inside
foreign_run "$RSI"
assert_eq "a foreign commit inside the hat writes is not a stop" \
  "fired:1 kind: journal:0 hat:0" \
  "fired:$(git -C "$RSI" log --oneline | grep -c 'a concurrent writer') kind:$FR_KIND journal:$(grep -c 'FOREIGN-COMMIT' <<< "$FR_LOG") hat:$(grep -c 'HAT-CROSSED' <<< "$FR_LOG")"
# With no reflog there is nothing to attribute by, and the guard falls back to the range diff of
# today: every path is the session's. `logs:0` is the floor that the venom is ARMED — a reflog that
# quietly came back would make this the foreign regime with a different name.
RSN="$OUTSIDE/reviewscope-noreflog"
reviewscope_world "$RSN"
git -C "$RSN" config core.logAllRefUpdates false
rm -rf "$RSN/.git/logs"
foreign_stub "$RSN" foreign
foreign_run "$RSN"
assert_eq "without a reflog the guard blames the session as before" \
  "logs:0 rc=3 kind=hat-crossed" \
  "logs:$(git -C "$RSN" reflog show HEAD 2>/dev/null | grep -c .) rc=$FR_RC kind=$FR_KIND"
# The window never widens the net diff (review r1 of this mission). A reviewer that checks another
# branch out and comes back touches, entry by entry, every path the two branches differ in — and puts
# all of it back. Summed per entry that read as a crossing of bin/tool.sh, the false accusation with
# the wrong remedy #51 exists to end, caused by its own fix. `elsewhere` differs from main in
# bin/tool.sh and is cut BEFORE the session; `trips:2` is the floor that the two labelled checkouts
# really happened (a labelled checkout writes the bare label).
# The fixture's own checkouts run with the label scrubbed: they happen BEFORE the session, so a label
# inherited from whoever runs the suite (a REVIEW session, #186) must not count as the session's trips.
foreign_elsewhere() {   # foreign_elsewhere <dir> — a branch that differs from main in bin/tool.sh
  ( cd "$1" && unset GIT_REFLOG_ACTION && git checkout -qb elsewhere && printf 'echo elsewhere\n' > bin/tool.sh \
      && git commit -qam "chore: elsewhere" && git checkout -q main ) >/dev/null 2>&1
}
# The world runs under a REVIEW session label the sensor arms ITSELF (#186): a REVIEW session that
# ran the suite inherited its own label into the fixture's checkouts and read trips:4. Armed here on
# every run, a fixture that stops scrubbing the label is red everywhere, not only inside a REVIEW.
# The floor proves the venom is armed: the value is in the environment, and a bare checkout in a
# throwaway repo writes it to the reflog.
export GIT_REFLOG_ACTION=sdd:REVIEW:0badc0de
RSV="$OUTSIDE/reviewscope-venom"
( git init -q -b main "$RSV" \
    && git -C "$RSV" -c user.name=Fixture -c user.email=fixture@example.com commit -q --allow-empty -m seed \
    && git -C "$RSV" checkout -qb venom ) >/dev/null 2>&1
assert_eq "the round-trip world runs under an armed session label" \
  "env:sdd:REVIEW:0badc0de reflog:1" \
  "env:${GIT_REFLOG_ACTION:-} reflog:$(git -C "$RSV" reflog show --format='%gs' HEAD 2>/dev/null | grep -cxF 'sdd:REVIEW:0badc0de')"
RSR="$OUTSIDE/reviewscope-roundtrip"
reviewscope_world "$RSR"
foreign_elsewhere "$RSR"
foreign_stub "$RSR" roundtrip
foreign_run "$RSR"
assert_eq "a round trip through another branch inside the window is not a crossing" \
  "trips:2 kind: hat:0 foreign:0" \
  "trips:$(git -C "$RSR" reflog show --format='%gs' HEAD | grep -cxE 'sdd:REVIEW:[0-9a-f]{8}') kind:$FR_KIND hat:$(grep -c 'HAT-CROSSED' <<< "$FR_LOG") foreign:$(grep -c 'FOREIGN-COMMIT' <<< "$FR_LOG")"
unset GIT_REFLOG_ACTION
# A rebase the session makes is the session's move. git writes it as `<label> (start|pick|finish): …`
# — measured on git 2.43 — and read as foreign it printed the session's own label under "without
# its label", with the concurrent-writer remedy. Rebasing onto `elsewhere` brings bin/tool.sh in, so
# the stop is the hat's, as the range diff always said. `picked:yes` is the floor that the rebase ran
# (it replays the round's commit and the runner's `intervention:` note, so the count is not fixed).
RSB="$OUTSIDE/reviewscope-rebase"
reviewscope_world "$RSB"
foreign_elsewhere "$RSB"
foreign_stub "$RSB" rebase
foreign_run "$RSB"
assert_eq "a rebase the session makes is its own move, not a foreign commit" \
  "picked:yes rc=3 kind=hat-crossed foreign:0" \
  "picked:$(if grep -qE '^sdd:REVIEW:[0-9a-f]{8} \(pick\): ' <<< "$(git -C "$RSB" reflog show --format='%gs' HEAD)"; then echo yes; else echo no; fi) rc=$FR_RC kind=$FR_KIND foreign:$(grep -c 'FOREIGN-COMMIT' <<< "$FR_LOG")"

# The stub goes back the way it was found, for the reason spelled out one screen up.
cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# --- the phase reason and the no-work guard (20260922-o-motivo-da-fase) --------
# One world per regime, built from scratch, on the reviewscope pattern above: the mission sits at
# a chosen checkpoint row, TEST_CMD counts its own executions into a file OUTSIDE the world (inside
# it, the count would dirty the tree the gates read), and the stub counts sessions the same way.
#
# nowork_world <dir> <pending|done> [commit cell, `{sha}` = the real short hash] [handoff: 1|0]
# NW_TEST is the verdict TEST_CMD returns after counting (`true` unless a regime says otherwise).
NW_COUNT="$OUTSIDE/nowork-count"
NW_TEST="true"
NW_E2E=""
nowork_world() {
  local dir="$1" status="$2" cell="${3:-—}" handoff="${4:-0}"
  rm -rf "$dir"; mkdir -p "$dir"
  ( cd "$dir" || exit 1
    git init -q -b main
    git config user.email "fixture@example.com"
    git config user.name "Fixture"
    printf 'content\n' > file.txt
    "$SDD" install >/dev/null
    cat > .sdd/config.sh <<CFG
PROJECT_NAME="nowork"
DEFAULT_BRANCH="main"
TEST_CMD="echo x >> '$dir.testruns'; $NW_TEST"
E2E_CMD="$NW_E2E"
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
CFG
    mkdir -p "docs/handoffs/$MISSION"
    cat > "docs/handoffs/$MISSION/00-missao.md" <<'MIS'
---
missao: 20260101-fixture
branch: main
aprovacao: auto
---
# Mission
MIS
    : > "docs/handoffs/$MISSION/01-plano.md"
    if [ "$handoff" = "1" ]; then
      printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "docs/handoffs/$MISSION/20-handoff-exec.md"
    fi
    git add -A && git commit -qm "chore: fixture mission"
    cell="${cell//\{sha\}/$(git rev-parse --short HEAD)}"
    cat > "docs/handoffs/$MISSION/checkpoint.md" <<EOF
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | slice one | \`true\` → 0 | $status | $cell |
EOF
    git add -A && git commit -qm "chore: the checkpoint row" ) >/dev/null 2>&1
  rm -f "$dir.testruns" "$NW_COUNT"
}
# nowork_stub <dir> <empty-commit|nothing> [stream] — the session. `empty-commit` is the incident's
# session: no pending row to take, so it commits a no-op, which moves HEAD and reads as progress.
# The optional stream is what the session answers with ($STREAM_SAMPLE unless a regime says).
nowork_stub() {
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$NW_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$NW_COUNT"
if [ "$2" = "empty-commit" ]; then git -C "$1" commit --allow-empty -qm 'docs(checkpoint): no-op'; fi
cat "${3:-$STREAM_SAMPLE}"
exit 0
STUB
  chmod +x "$OUTSIDE/stub/claude"
}
nw_sessions() { cat "$NW_COUNT" 2>/dev/null || printf 0; }
nw_testruns() { grep -c . "$1.testruns" 2>/dev/null || printf 0; }
nw_log() { cat "$1/.sdd/logs/$MISSION/pipeline.log" 2>/dev/null || true; }

echo "== the derived phase writes its reason to the journal =="
NW1="$OUTSIDE/nowork-reason"
nowork_world "$NW1" pending
nowork_stub "$NW1" empty-commit
( cd "$NW1" && "$SDD" run "$MISSION" --max-phases 1 ) >/dev/null 2>&1
assert_eq "every derived phase writes its reason to the journal" \
  "sessions:1 lines:1" \
  "sessions:$(nw_sessions) lines:$(grep -cF 'PHASE  EXEC  reason="1 of 1 increment(s) still to execute"' <<< "$(nw_log "$NW1")")"

# TODO.md: "the economy of current_phase depends on the memo and nobody counts" and "the memo
# scores zero hits in a whole sdd run". Deriving through `$(current_phase)` ran the gates in a
# subshell, so the memo died with it and the parent's own gate_EXEC ran TEST_CMD again over the
# same epoch. DIFFERENTIAL: the same world, derived versus forced with --phase (which derives
# nothing) — deriving must run TEST_CMD exactly as often as forcing does. `floor:1` is the witness that
# the world reaches TEST_CMD at all: every increment done, the handoff missing, so gate_EXEC runs
# the suite and still refuses.
NW2="$OUTSIDE/nowork-derived"
nowork_world "$NW2" "done" '{sha}' 0
nowork_stub "$NW2" nothing
( cd "$NW2" && "$SDD" run "$MISSION" --max-phases 1 ) >/dev/null 2>&1
NW2_RUNS="$(nw_testruns "$NW2")"
NW3="$OUTSIDE/nowork-forced"
nowork_world "$NW3" "done" '{sha}' 0
nowork_stub "$NW3" nothing
( cd "$NW3" && "$SDD" run "$MISSION" --phase EXEC --max-phases 1 ) >/dev/null 2>&1
NW3_RUNS="$(nw_testruns "$NW3")"
assert_eq "deriving the phase runs TEST_CMD exactly as often as forcing it" \
  "floor:1 runs:$NW3_RUNS" \
  "floor:$([ "$NW3_RUNS" -ge 1 ] && echo 1 || echo 0) runs:$NW2_RUNS"

echo "== the boot prompt says why the phase was opened =="
# `sdd boot` prints the prompt run_phase would hand the session, without opening one. With one
# increment pending the derived phase is EXEC and its reason is the gate's; asking for DOCS on the
# same mission is a phase the runner did not derive, and the prompt has to say so rather than
# borrow EXEC's reason. The pair is the differential: one world, two phases, two answers.
NW4="$OUTSIDE/nowork-boot"
nowork_world "$NW4" pending
NW4_EXEC="$( cd "$NW4" && "$SDD" boot "$MISSION" EXEC 2>&1 )"
NW4_DOCS="$( cd "$NW4" && "$SDD" boot "$MISSION" DOCS 2>&1 )"
assert_eq "the boot prompt carries the phase reason" "1" \
  "$(grep -cF 'Why this phase: 1 of 1 increment(s) still to execute' <<< "$NW4_EXEC")"
assert_eq "a phase the runner did not derive says so in the boot" "forced:1 borrowed:0" \
  "forced:$(grep -cF 'Why this phase: forced from the CLI' <<< "$NW4_DOCS") borrowed:$(grep -cF 'still to execute' <<< "$NW4_DOCS")"

echo "== the boot prompt points to places revisited by fixes =="
FP="$OUTSIDE/fix-places"
nowork_world "$FP" pending
FP_CHECKPOINT="$FP/docs/handoffs/$MISSION/checkpoint.md"
(
  cd "$FP" || exit 1
  if [ -f "$ROOT/.gitattributes" ]; then cp "$ROOT/.gitattributes" .; fi
  mkdir -p tests bin
  cat > work.sh <<'FIXTURE'
shared_place() {
  echo old
}
single_place() {
  echo once
}
FIXTURE
  cp work.sh tests/excluded.sh
  cp work.sh notes.md
  cp work.sh "docs/handoffs/$MISSION/excluded.sh"
  cp work.sh bin/sdd
  cat > bin/sdd-codex <<'FIXTURE'
def python_place():
    return "old"

def python_neighbor():
    return "once"
FIXTURE
  git add -A && git commit -qm "chore: places fixture"
  sed -i 's/old/new/' work.sh tests/excluded.sh notes.md "docs/handoffs/$MISSION/excluded.sh" bin/sdd bin/sdd-codex
  if [ -f .gitattributes ]; then
    git check-attr diff -- bin/sdd bin/sdd-codex
    git diff -U0 -- bin/sdd bin/sdd-codex | awk '/^@@ /'
  fi
  git add -A && git commit -qm "fix: first visit"
) > "$OUTSIDE/fix-attrs"
fp_attrs="$(cat "$OUTSIDE/fix-attrs")"
assert_eq "the kit names bash and python functions in its hunk headers" "1 1 1 1" \
  "$(grep -cFx 'bin/sdd: diff: bash' <<< "$fp_attrs") $(grep -cFx 'bin/sdd-codex: diff: python' <<< "$fp_attrs") $(grep -cE '^@@ .* @@ shared_place' <<< "$fp_attrs") $(grep -cE '^@@ .* @@ def python_place' <<< "$fp_attrs")"
fp_first="$(git -C "$FP" rev-parse --short HEAD)"
(
  cd "$FP" || exit 1
  sed -i 's/new/newer/' work.sh tests/excluded.sh notes.md "docs/handoffs/$MISSION/excluded.sh"
  git add -A && git commit -qm "fix: second visit"
)
fp_second="$(git -C "$FP" rev-parse --short HEAD)"
(
  cd "$FP" || exit 1
  sed -i 's/once/once-more/' work.sh
  git add -A && git commit -qm "fix: single visit"
)
fp_third="$(git -C "$FP" rev-parse --short HEAD)"
cat >> "$FP_CHECKPOINT" <<EOF
| F1 | first | \`true\` → 0 | done | $fp_first |
| F1 | same ID again | \`true\` → 0 | done | $fp_second |
EOF
fp_before="$( cd "$FP" && "$SDD" boot "$MISSION" REVIEW )"
cat >> "$FP_CHECKPOINT" <<EOF
| R1 | second | \`true\` → 0 | done | $fp_second |
| R2 | third | \`true\` → 0 | done | $fp_third |
| R3 | pending | \`true\` → 0 | pending | $fp_third |
| R4 | missing commit | \`true\` → 0 | done | fffffff |
EOF
fp_review="$( cd "$FP" && "$SDD" boot "$MISSION" REVIEW )"
fp_qa="$( cd "$FP" && "$SDD" boot "$MISSION" QA )"
fp_exec="$( cd "$FP" && "$SDD" boot "$MISSION" EXEC )"
fp_docs="$( cd "$FP" && "$SDD" boot "$MISSION" DOCS )"
fp_expected_line='work\.sh.*shared_place.*F1, R1$'
fp_hidden='single_place|excluded\.sh|notes\.md|bin/sdd-codex.*python_place|R[234].*single_place'
fp_all="$fp_review"$'\n'"$fp_qa"$'\n'"$fp_exec"
fp_judges="$fp_review"$'\n'"$fp_qa"
assert_eq "three hats share repeated fix locations" "1 1 1 0 0 2 1 0" \
  "$(grep -cE "$fp_expected_line" <<< "$fp_review") $(grep -cE "$fp_expected_line" <<< "$fp_qa") $(grep -cE "$fp_expected_line" <<< "$fp_exec") $(grep -cE "$fp_hidden" <<< "$fp_all") $(grep -cF 'Repeated fix locations' <<< "$fp_before"$'\n'"$fp_docs") $(grep -cF 'simplificar e refazer <parte>' <<< "$fp_judges") $(grep -cF 'Remove the earlier patches' <<< "$fp_exec") $(nw_testruns "$FP")"

echo "== the boot prompt names the suite the gate just ran green on this commit =="
# In 20261221-l8a-os-reincidentes every QA session opened on the commit gate_EXEC had just run the
# suite on, and ran it again: ten suites of ~31 min. The runner now says what it measured. Every
# world but the first is one where the sentence would be false, or where nobody measured anything.
green_note() { # green_note <dir> <phase> — "<note lines> <names HEAD> <the log it names exists>"
  local out sha log
  out="$( cd "$1" && "$SDD" boot "$MISSION" "$2" 2>/dev/null )" || true
  sha="$(git -C "$1" rev-parse HEAD)"
  log="$(sed -n 's/^  its output: //p' <<< "$out")"
  printf '%s %s %s' "$(grep -cF 'TEST_CMD already ran green on this commit' <<< "$out")" \
    "$(grep -cF "green on this commit, $sha," <<< "$out")" "$([ -n "$log" ] && [ -f "$log" ] && echo log || echo no-log)"
}
GN1="$OUTSIDE/green-exec"
nowork_world "$GN1" "done" '{sha}' 0
assert_eq "the boot names the suite the gate ran green on this commit, and its log" "1 1 log" "$(green_note "$GN1" EXEC)"
# QA is the phase that pays: with the handoff in place gate_EXEC passes on its suite and QA opens.
GN2="$OUTSIDE/green-qa"
nowork_world "$GN2" "done" '{sha}' 1
assert_eq "and the QA session opened right after gate_EXEC reads it too" "1 1 log" "$(green_note "$GN2" QA)"
# REVIEW reads the same note, while DOCS does not need a suite baseline.
assert_eq "the REVIEW session reads the green suite note too" "1 1 log|0 0 no-log" \
  "$(green_note "$GN2" REVIEW)|$(green_note "$GN2" DOCS)"
reviewer="$ROOT/agents/sdd-reviewer.md"
assert_eq "the runner carries no REVIEW suite evidence mechanism" "0 1 0 1" \
  "$(grep -cE 'review_suite_(context|snapshot|observe|offer|use)|_review-suite-(context|observe|use)|_REVIEW_SUITE_|review_suite_capture' "$SDD") $(grep -cE '^review_suite_produce\(\)' "$SDD") $(grep -cE 'review_suite|_review-suite-use|sdd:review-suite' "$reviewer") $(grep -cFx '<!-- sdd:review-measurement -->' "$reviewer")"
# The same sentence through a real `sdd run`: what the session is handed, not what `sdd boot` prints.
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf '%s\\n' "\$*" > "$OUTSIDE/green-prompt"
cat "$STREAM_SAMPLE"
STUB
chmod +x "$OUTSIDE/stub/claude"
GN2_SHA="$(git -C "$GN2" rev-parse HEAD)"
( cd "$GN2" && "$SDD" run "$MISSION" --max-phases 1 ) >/dev/null 2>&1 || true
assert_eq "and a real run hands it to the QA session" "phase:1 note:1" \
  "phase:$(grep -cF 'You are in phase QA' "$OUTSIDE/green-prompt") note:$(grep -cF "already ran green on this commit, $GN2_SHA," "$OUTSIDE/green-prompt")"
# QA opens a fix, and EXEC is next on the commit gate_QA has just measured. With an interface the
# E2E runs AFTER the suite, so the note has to survive it and still name the suite's own log.
GN9="$OUTSIDE/green-qa-to-exec"
NW_E2E="true" nowork_world "$GN9" "done" '{sha}' 1
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
printf '%s\\n' "\$*" > "$OUTSIDE/green-prompt"
if [ ! -d "$GN9/docs/qa/reports" ]; then
  mkdir -p "$GN9/docs/qa/charters" "$GN9/docs/qa/reports"
  printf 'charter\\n' > "$GN9/docs/qa/charters/c1.md"
  printf -- '- **Started:** 2026-01-01 · **Status:** closed\\n' > "$GN9/docs/qa/reports/2026-01-01-r.md"
  printf -- '---\\nfase: QA\\nstatus: done\\ngate: walked\\n---\\n\\n## TL;DR\\n\\nOne fix.\\n' > "$GN9/docs/handoffs/$MISSION/30-handoff-qa.md"
  printf '| F1 | the fix | \`true\` → 0 | pending | — |\\n' >> "$GN9/docs/handoffs/$MISSION/checkpoint.md"
  git -C "$GN9" add -A && git -C "$GN9" commit -qm "qa: opens F1"
fi
cat "$STREAM_SAMPLE"
STUB
( cd "$GN9" && "$SDD" run "$MISSION" --max-phases 2 ) >/dev/null 2>&1 || true
assert_eq "the EXEC session a QA fix opens reads the suite of gate_QA, not its E2E" \
  "phase:1 note:1 log:gate-qa-test" \
  "phase:$(grep -cF 'You are in phase EXEC' "$OUTSIDE/green-prompt") note:$(grep -cF "already ran green on this commit, $(git -C "$GN9" rev-parse HEAD)," "$OUTSIDE/green-prompt") log:$(sed -n 's@^  its output: .*/\(gate-[a-z]*-[a-z0-9]*\)-.*@\1@p' "$OUTSIDE/green-prompt")"
GN3="$OUTSIDE/green-not-run"
nowork_world "$GN3" pending
assert_eq "a gate that did not reach the suite says nothing" "0 0 no-log" "$(green_note "$GN3" EXEC)"
GN4="$OUTSIDE/green-red-suite"
NW_TEST="exit 1" nowork_world "$GN4" "done" '{sha}' 0
assert_eq "a red suite is never named as green" "0 0 no-log" "$(green_note "$GN4" EXEC)"
GN5="$OUTSIDE/green-dirty"
nowork_world "$GN5" "done" '{sha}' 0
printf 'edited\n' >> "$GN5/file.txt"
assert_eq "a suite that ran over uncommitted work is not a suite of the commit" "0 0 no-log" "$(green_note "$GN5" EXEC)"
GN8="$OUTSIDE/green-suite-restores"
NW_TEST="git checkout -q -- file.txt" nowork_world "$GN8" "done" '{sha}' 0
printf 'edited\n' >> "$GN8/file.txt"
assert_eq "not even when the suite put the tree back" "0 0 no-log" "$(green_note "$GN8" EXEC)"
GN6="$OUTSIDE/green-suite-writes"
NW_TEST="echo x > '$OUTSIDE/green-suite-writes/left-behind'" nowork_world "$GN6" "done" '{sha}' 0
assert_eq "nor is one that left the tree dirty" "0 0 no-log" "$(green_note "$GN6" EXEC)"
# A submodule configured `ignore = all`, and a repo that hides untracked files: plain `git status`
# calls both clean (CodeRabbit on #645). The session is handed the command that is not fooled.
GN10="$OUTSIDE/green-submodule"
nowork_world "$GN10" "done" '{sha}' 0
( git init -q "$GN10.dep" && cd "$GN10.dep" && printf 'a\n' > a && git add a \
  && git -c user.name=F -c user.email=f@example.com commit -qm dep ) >/dev/null 2>&1
( cd "$GN10" && git -c protocol.file.allow=always submodule --quiet add "$GN10.dep" dep \
  && git config -f .gitmodules submodule.dep.ignore all && git add -A && git commit -qm "chore: a dependency" ) >/dev/null 2>&1
assert_eq "a committed submodule is a clean tree" "1 1 log" "$(green_note "$GN10" EXEC)"
printf 'edited\n' >> "$GN10/dep/a"
assert_eq "and an edited one is not, whatever its ignore setting" "0 0 no-log" "$(green_note "$GN10" EXEC)"
assert_eq "the session is handed the runner's own check of a clean tree" "1" \
  "$( cd "$GN1" && "$SDD" boot "$MISSION" EXEC 2>/dev/null | grep -cF 'git status --porcelain --untracked-files=all --ignore-submodules=none' )"
GN7="$OUTSIDE/green-suite-commits"
NW_TEST="git commit --allow-empty -qm moved" nowork_world "$GN7" "done" '{sha}' 0
assert_eq "nor one that moved HEAD while it ran" "0 0 no-log" "$(green_note "$GN7" EXEC)"

# The kit and mission are sibling worktrees. The test script and the session both
# write witnesses outside Git, so a reused result cannot masquerade as an execution.
suite_reuse_world() {
  local kit="$1" target="$2" scenario="$3" mission_path="docs/handoffs/$MISSION"
  local base
  mkdir -p "$kit"
  cp -R "$ROOT"/{bin,agents,commands,config,templates} "$kit/"
  ( cd "$kit" &&
    git init -q -b main &&
    git config user.name Fixture &&
    git config user.email fixture@example.com &&
    DEFAULT_BRANCH=main ./bin/sdd install >/dev/null &&
    mkdir -p "$mission_path" docs/qa/{charters,reports} &&
    printf 'base\n' > file.txt &&
    printf 'move me\n' > "$mission_path/movable.md" &&
    printf 'base outside\n' > outside.md &&
    printf 'charter\n' > docs/qa/charters/c1.md &&
    git add -A && git commit -qm 'Fixture base' &&
    git switch -qc journey ) || return 1
  base="$(git -C "$kit" rev-parse --short HEAD)"
  (
    cd "$kit" || exit 1
    printf '%s\n' '---' "missao: $MISSION" 'branch: journey' 'aprovacao: auto' '---' > "$mission_path/00-missao.md"
    : > "$mission_path/01-plano.md"
    cat > "$mission_path/checkpoint.md" <<ROW
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Fixture | `true` → 0 | pending | $base |
ROW
    cat > .sdd/config.sh <<CFG
PROJECT_NAME="sdd_agents"
DEFAULT_BRANCH="main"
TEST_CMD="bash '$target.check'"
E2E_CMD=""
HANDOFF_DIR="docs/handoffs"
QA_DOCS_PATH="docs/qa"
JIRA_ENABLED=false
CFG
    if [ "$scenario" = e2e ]; then
      mkdir -p docs/qa/reports
      printf -- '- **Started:** fixture · **Status:** closed\n' > docs/qa/reports/2026-01-01-r.md
      printf "E2E_CMD=\"bash '%s.check'\"\nAPP_URL=\"http://127.0.0.1:1\"\n" "$target" >> .sdd/config.sh
    fi
    git add -A && git commit -qm 'Fixture mission' && git switch -q --detach main
  ) || return 1
  if [[ "$scenario" == project* ]]; then
    git clone -q -b journey "$kit" "$target" &&
      git -C "$target" config user.name Fixture &&
      git -C "$target" config user.email fixture@example.com &&
      git -C "$target" branch --quiet --no-track main origin/main || return 1
  else
    git -C "$kit" worktree add -q "$target" journey || return 1
  fi
  cat > "$target.check" <<WITNESS
#!/usr/bin/env bash
case "\$SDD_CHECK_TAG" in
  sdd-session-*) tally='$target.session-calls' ;;
  *) tally='$target.calls' ;;
esac
printf '%s %s\n' "\$(git rev-parse HEAD)" "\$SDD_CHECK_TAG" >> "\$tally"
case "\$SDD_CHECK_TAG" in
  *-e2e-*) echo 'fixture E2E failed'; exit 17 ;;
esac
echo 'fixture suite executed'
WITNESS
}

suite_reuse_stub() {
  local target="$1"
  cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
set -e
cd "$target"
mission_path="docs/handoffs/$MISSION"
case "\$*" in
  *'You are in phase EXEC'*)
    phase=EXEC
    sed -i 's/| pending |/| done |/' "\$mission_path/checkpoint.md"
    printf -- '---\nfase: EXEC\nstatus: done\n---\n' > "\$mission_path/20-handoff-exec.md"
    ;;
  *'You are in phase QA'*)
    phase=QA
    printf -- '---\nfase: QA\nstatus: done\ngate: fixture walked the journey\n---\n' > "\$mission_path/30-handoff-qa.md"
    ;;
  *'You are in phase REVIEW'*)
    phase=REVIEW
    if [[ "\$*" != *'TEST_CMD already ran green on this commit'* ]]; then
      SDD_CHECK_TAG=sdd-session-review bash "$target.check" > "$target.session-log"
    fi
    cat > "\$mission_path/40-review-r1.md" <<MD
---
fase: REVIEW
gate: fixture walked each review criterion
reviewed_head: \$(git rev-parse HEAD)
---
### Overall Grade

$(sed -n '/^| Criterion |/,/^$/p' "$ROOT/templates/review.md" | sed -e 's/<A>/A/g' -e 's/<[^|]*>/clean/g')
MD
    ;;
  *'You are in phase DOCS'*) cat "$STREAM_SAMPLE"; exit 0 ;;
  *) exit 97 ;;
esac
printf '%s\n' "\$*" > "$target.prompt.\$phase"
git add -A
git commit -qm "Fixture \$phase"
git rev-parse HEAD > "$target.head.\$phase"
cat "$STREAM_SAMPLE"
STUB
  chmod +x "$OUTSIDE/stub/claude"
}

suite_reuse_review_ci() (
  local kit="$1" target="$2" reviewed="$3" published="$4"
  local mission="$target/docs/handoffs/$MISSION" stub="$target.ci-stub" before expected observed
  [ "$reviewed" != "$published" ] &&
    grep -qxF "reviewed_head: $reviewed" "$mission/40-review-r1.md" || return 1
  mkdir "$stub" || return 1
  cat > "$stub/gh" <<'GH' || return 1
#!/usr/bin/env bash
case "$*" in
  'pr view 1 --json headRefOid,mergeable,state')
    printf '{"headRefOid":"%s","mergeable":"MERGEABLE","state":"OPEN"}\n' "$FIXTURE_CI_HEAD" ;;
  'repo view --json nameWithOwner -q .nameWithOwner') echo fixture/repo ;;
  'api user --jq .id') echo 123 ;;
  "api --method POST repos/fixture/repo/statuses/$FIXTURE_CI_HEAD -f context=local/ci -f state="*)
    state="${!#}"
    state="${state#state=}"
    printf '%s %s\n' "$state" "$FIXTURE_CI_HEAD" >> "$FIXTURE_CI_CALLS"
    printf '{"context":"local/ci","state":"%s","creator":{"id":123}}\n' "$state" ;;
  *) exit 97 ;;
esac
GH
  chmod +x "$stub/gh" || return 1
  before="$(cat "$target.calls")" || return 1
  PATH="$stub:$PATH" FIXTURE_CI_HEAD="$published" FIXTURE_CI_CALLS="$target.calls" \
    env -u SDD_CHECK_TAG "$kit/bin/sdd-worker" review-ci "$mission" 1 || return 1
  expected="$(printf '%s\n' "$before" "pending $published" "$published " "success $published")"
  observed="$(cat "$target.calls")"
  if [ "$observed" != "$expected" ]; then
    printf '  fixture review-ci: expected trace <%s>, got <%s>\n' "$expected" "$observed" >&2
    return 1
  fi
  printf '  fixture review-ci: reviewed=%s published=%s calls=1\n' "$reviewed" "$published"
)

suite_reuse_journey() {
  local scenario="$1" expected_calls="$2" expected_reuses="$3" expected_rc="$4" expected_gates="$5"
  local kit="$OUTSIDE/suite-kit-$scenario" target="$OUTSIDE/suite-run-$scenario"
  local origin qa_head review_head rc=0 gates notices calls elapsed=0
  suite_reuse_world "$kit" "$target" "$scenario" || return 1
  suite_reuse_stub "$target" || return 1
  local install="$kit"
  case "$scenario" in
    project-plain-external) install="$OUTSIDE/suite-plain-external" ;;
    project-plain-nested)
      install="$target/.sdd/local-kit"
      printf '%s\n' '/.sdd/local-kit/' >> "$target/.git/info/exclude" || return 1
      ;;
  esac
  if [ "$install" != "$kit" ]; then
    mkdir -p "$install" &&
      cp -R "$kit"/{bin,agents,commands,config,templates} "$install/" &&
      [ ! -e "$install/.git" ] && [ ! -L "$install/.git" ] &&
      [ -z "$(git -C "$target" status --porcelain --untracked-files=all --ignore-submodules=none)" ] ||
      return 1
  fi
  mkdir -p "$SDD_STATE_DIR"
  : > "$LEDGER"
  local started=$SECONDS
  (
    cd "$target" || exit 1
    if [ "$scenario" = e2e ]; then
      # Replace only the app's TCP connect, leaving the runner's escalation intact.
      local tcp_stub="$target.tcp-stub"
      mkdir -p "$tcp_stub"
      cat > "$tcp_stub/timeout" <<'TCP'
#!/usr/bin/env bash
if [ "${4:-}" = 'exec 3<>"/dev/tcp/$0/$1"' ]; then
  echo 'Connection refused' >&2
  exit 1
fi
exec "$FIXTURE_TIMEOUT" "$@"
TCP
      chmod +x "$tcp_stub/timeout"
      export FIXTURE_TIMEOUT
      FIXTURE_TIMEOUT="$(command -v timeout)"
      export PATH="$tcp_stub:$PATH"
    fi
    HOME="$target.home" "$install/bin/sdd" run "$MISSION" --max-phases 3
  ) > "$target.output" 2>&1 || rc=$?
  elapsed=$((SECONDS - started))
  gates="$(rows 'select(.event == "session") | "\(.phase)=\(.gate)"' | paste -sd ' ')"
  calls="$(grep -c . "$target.calls" 2>/dev/null || true)"
  notices="$(grep -cF 'reusing TEST_CMD from ' "$target.output")"
  printf '  fixture %s: %ss rc=%s calls=%s reuse=%s gates=%s\n' "$scenario" "$elapsed" "$rc" "$calls" "$notices" "$gates"
  cat "$target.calls" 2>/dev/null
  grep -F 'reusing TEST_CMD from ' "$target.output" || true
  if [ "$rc $calls $notices $gates" != "$expected_rc $expected_calls $expected_reuses $expected_gates" ]; then
    cat "$target.output" >&2
    return 1
  fi
  origin="$(cat "$target.head.EXEC")"
  qa_head="$(cat "$target.head.QA")"
  grep -qFx 'fixture suite executed' "$target"/.sdd/logs/"$MISSION"/gate-exec-test-*.log || return 1
  grep -qF "already ran green on this commit, $origin," "$target.prompt.QA" || return 1
  if [ "$scenario" = eligible ]; then
    review_head="$(cat "$target.head.REVIEW")"
    [ "$(cut -d' ' -f1 "$target.calls")" = "$origin" ] &&
      grep -qF "gate-qa-test: reusing TEST_CMD from $origin for $qa_head" "$target.output" &&
      grep -qF "gate-review-test: reusing TEST_CMD from $origin for $review_head" "$target.output" &&
      ! grep -qF 'TEST_CMD already ran green' "$target.prompt.REVIEW" &&
      grep -qFx "$qa_head sdd-session-review" "$target.session-calls" || return 1
    printf '  fixture REVIEW session: 1 independent TEST_CMD call at %s\n' "$qa_head"
    if suite_reuse_review_ci "$kit" "$target" "$qa_head" "$review_head"; then
      pass "review-ci measures the published head independently of gate reuse"
    else
      fail "review-ci measures the published head independently of gate reuse" \
        "one suite call on $review_head between pending and success" "missing or different review-ci trace"
      return 1
    fi
    local next
    for next in real dry; do
      : > "$target.calls"
      local -a args=(--max-phases 1)
      [ "$next" = real ] || args+=(--dry-run)
      ( cd "$target" && "$kit/bin/sdd" run "$MISSION" "${args[@]}" ) > "$target.$next" 2>&1 || return 1
      [ "$(cut -d' ' -f1 "$target.calls")" = "$review_head" ] &&
        ! grep -qF 'reusing TEST_CMD from ' "$target.$next" || return 1
      printf '  fixture %s invocation: 1 new TEST_CMD call at %s\n' "$next" "$review_head"
    done
  elif [ "$scenario" = e2e ]; then
    [ "$(rows 'select(.event == "blocked") | .kind')" = app-down ] &&
      grep -qF "$qa_head sdd-gate-qa-e2e-" "$target.calls" &&
      grep -qFx 'fixture E2E failed' "$target"/.sdd/logs/"$MISSION"/gate-qa-e2e-*.log &&
      grep -qE 'app is down.*gate-qa-e2e-' "$target.output" || return 1
  elif [ "$install" != "$kit" ]; then
    review_head="$(cat "$target.head.REVIEW")"
    [ "$(sed -E 's/-[[:digit:]]{8}-[[:digit:]]{6}-[^ ]+$//' "$target.calls")" = \
      "$(printf '%s\n' "$origin sdd-gate-exec-test" "$qa_head sdd-gate-qa-test" "$review_head sdd-gate-review-test")" ] &&
      [ -z "$(rows 'select(.event == "session" and (.kit_sha != null or .runner_sha != null))')" ] ||
      return 1
  fi
}

# Exercise the same gate command reader with changes that would stop an actual
# session at the hat guard. Each case starts with a fresh proof and Git index.
suite_reuse_controls() {
  local kit="$OUTSIDE/suite-kit-eligible" driver="$OUTSIDE/suite-kit-eligible/bin/reuse-probe"
  local mode target rc failed=0
  cat > "$kit/bin/sdd-codex" <<'CODEX'
#!/usr/bin/env bash
[ "$1" = --sandbox-check ] || exit 97
printf '%s\n' "${3:-} ${4:-}" >> "$REPO_ROOT.profile"
bash -c "$2"
CODEX
  {
    sed '$d' "$kit/bin/sdd"
    cat <<'PROBE'

cd "$1"
REPO_ROOT="$PWD"
MISSION="$2"
HANDOFF_DIR=docs/handoffs
MISSION_DIR="$REPO_ROOT/$HANDOFF_DIR/$MISSION"
AUTONOMY_INVOCATION=run
PHASE_ENGINE=claude
DRY_RUN=0
mode="$3"
calls="$REPO_ROOT.calls"
mission="$HANDOFF_DIR/$MISSION"
suite_witness() {
  git rev-parse HEAD >> "$calls"
  printf 'fixture executed\n'
  [ ! -f "$REPO_ROOT.fail" ]
}
if [ "$mode" = positive ]; then
  git switch -qc publisher-fixture
  sed -i 's/^branch: journey$/branch: publisher-fixture/' "$mission/00-missao.md"
  git add -A && git commit -qm 'Fixture publisher branch'
fi
if [ "$mode" = submodule ]; then
  command git -c protocol.file.allow=always submodule add -q "$SDD_HOME" dep
  git config -f .gitmodules submodule.dep.ignore all
  git add .gitmodules dep
  git commit -qm 'Fixture submodule'
fi
TEST_CMD=suite_witness
if [ "$mode" = profile ]; then
  export -f suite_witness
  export REPO_ROOT calls
  PHASE_ENGINE=codex
  CODEX_TEST_LOOPBACK=off
fi
if [ "$mode" = during ]; then
  TEST_CMD='suite_witness; if [ -e "$REPO_ROOT.move" ]; then
    mv "$REPO_ROOT.move" "$REPO_ROOT.moved"
    echo during > "$mission/during.md"
    git add -A && git commit -qm "Fixture moved during TEST_CMD"
  fi'
  : > "$REPO_ROOT.move"
fi
run_check_cmd "$TEST_CMD" gate-exec-test
origin="$(cat "$calls")"
origin_log="$LAST_CHECK_LOG" origin_tag="$LAST_CHECK_TAG"

case "$mode" in
  outside|mixed|red) echo outside >> file.txt ;;
  other) mkdir -p "$HANDOFF_DIR/20260102-other"; echo other > "$HANDOFF_DIR/20260102-other/notes.md" ;;
  prefix) mkdir -p "$mission-extra"; echo other > "$mission-extra/notes.md" ;;
  rename-in) git mv outside.md "$mission/renamed.md" ;;
  rename-out) git mv "$mission/movable.md" moved.md ;;
  divergent) git switch -q --detach HEAD^ ;;
  empty) git commit --allow-empty -qm 'Fixture empty delta' ;;
  missing-log) mv "$LAST_CHECK_LOG" "$REPO_ROOT.missing-log" ;;
esac
if [ "$mode" != empty ]; then
  if [ "$mode" != outside ]; then echo docs > "$mission/progress.md"; fi
  git add -A && git commit -qm 'Fixture gate delta'
fi
if [ "$mode" = red ]; then
  : > "$REPO_ROOT.fail"
  invalidate_checks
  rc=0
  run_check_cmd "$TEST_CMD" gate-qa-test || rc=$?
  [ "$rc" = 1 ]
  mv "$REPO_ROOT.fail" "$REPO_ROOT.failed"
  git show "$origin:file.txt" > file.txt
  echo post-red >> "$mission/progress.md"
  git add -A && git commit -qm 'Fixture documentary delta after red'
fi
case "$mode" in
  tracked) echo edit >> file.txt ;;
  staged) echo edit >> file.txt; git add file.txt ;;
  untracked) git config status.showUntrackedFiles no; echo edit > untracked.txt ;;
  submodule) echo edit >> dep/bin/sdd ;;
  config) TEST_CMD='suite_witness && true' ;;
  profile) CODEX_TEST_LOOPBACK=on ;;
  git-error|git-error-inside)
    git() {
      if [ "${3:-}" = diff ] && [ "${4:-}" = --quiet ] &&
        { [ "$mode" = git-error ] || [[ "${!#}" != *exclude* ]]; }; then return 128; fi
      command git "$@"
    } ;;
esac
invalidate_checks
run_check_cmd "$TEST_CMD" gate-review-test
head="$(git rev-parse HEAD)"
printf '  fixture %s: rc=0 calls=%s origin=%s HEAD=%s\n' "$mode" "$(wc -l < "$calls")" "$origin" "$head"
case "$mode" in
  positive)
    [ "$(cat "$calls")" = "$origin" ]
    [ "$LAST_CHECK_LOG" = "$origin_log" ] && [ "$LAST_CHECK_TAG" = "$origin_tag" ] || exit 1
    [ -z "$(green_suite_note REVIEW)" ]
    # The publisher runs an independent suite, then records the commit it measured.
    invalidate_checks
    run_check_cmd "$TEST_CMD" publisher-test
    verified_head="$(tail -1 "$calls")"
    [ "$(wc -l < "$calls")" = 2 ] && [ "$verified_head" = "$head" ] || exit 1
    url=https://github.com/fixture/repo/pull/1
    gh() {
      [ "$1 $2" = "pr view" ] || return 97
      printf '%s\nOPEN\n%s\n' "$url" "$(git rev-parse HEAD)"
    }
    printf -- '---\nfase: PR\npr_url: %s\nverified_head: %s\n---\n' "$url" "$verified_head" > "$mission/50-pr.md"
    git add -A && git commit -qm 'Fixture publisher evidence'
    gate_PR || { printf '%s\n' "$GATE_WHY" >&2; exit 1; }
    echo outside >> file.txt
    git add -A && git commit -qm 'Fixture unmeasured publisher change'
    if gate_PR; then exit 1; fi
    [[ "$GATE_WHY" == *'file.txt changed between verified_head'* ]] || { printf '%s\n' "$GATE_WHY" >&2; exit 1; }
    printf '  fixture publisher: measured %s, accepted mission delta, rejected external change\n' "$verified_head"
    ;;
  profile)
    [ "$(cat "$REPO_ROOT.profile")" = $' \n--qa-host 127.0.0.1' ] &&
      [ "$(wc -l < "$calls")" = 2 ] && [ "$(tail -1 "$calls")" = "$head" ] ;;
  red)
    [ "$(wc -l < "$calls")" = 3 ] && [ "$(tail -1 "$calls")" = "$head" ] &&
      [ "$LAST_CHECK_LOG" != "$origin_log" ] ;;
  *)
    [ "$(wc -l < "$calls")" = 2 ] && [ "$(tail -1 "$calls")" = "$head" ] &&
      [ "$LAST_CHECK_LOG" != "$origin_log" ] ;;
esac
PROBE
  } > "$driver"
  for mode in positive outside other prefix mixed rename-in rename-out divergent empty     git-error git-error-inside tracked staged untracked submodule during config profile missing-log red; do
    target="$OUTSIDE/suite-control-$mode"
    git -C "$kit" worktree add -q --detach "$target" journey || return 1
    rc=0
    bash "$driver" "$target" "$MISSION" "$mode" || rc=$?
    if [ "$rc" != 0 ]; then
      printf '  fixture %s failed with rc=%s\n' "$mode" "$rc" >&2
      failed=1
    fi
  done
  return "$failed"
}

echo "== kit gates reuse the last measured suite within one run =="
suite_reuse_ok=true
suite_reuse_journey eligible 1 2 0 'EXEC=pass QA=pass REVIEW=pass' || suite_reuse_ok=false
suite_reuse_journey project 3 0 0 'EXEC=pass QA=pass REVIEW=pass' || suite_reuse_ok=false
suite_reuse_journey e2e 2 1 3 'EXEC=pass QA=fail' || suite_reuse_ok=false
suite_reuse_controls || suite_reuse_ok=false
assert_eq "kit gates reuse only a clean mission delta in one run" true "$suite_reuse_ok"
plain_suite_ok=true
suite_reuse_journey project-plain-external 3 0 0 'EXEC=pass QA=pass REVIEW=pass' || plain_suite_ok=false
suite_reuse_journey project-plain-nested 3 0 0 'EXEC=pass QA=pass REVIEW=pass' || plain_suite_ok=false
assert_eq "nested plain kit uses fresh project gate tests" true "$plain_suite_ok"

# One Git origin built from the runner under test. The stub witnesses the
# actual template grant, the selected agent, and every process admission.
kit_pin_probe() (
  set -Ee
  trap 'printf "pin fixture stopped at line %s: %s\n" "$LINENO" "$BASH_COMMAND" >&2' ERR
  local origin_mode="$1" world="$OUTSIDE/pin-$1" kit target linked cmd rc
  local base initial_short identity copy next next_short next_copy rev entered start stops
  kit="$world/origin"
  mkdir -p "$world"/{home,stub,witness/{project,linked,close}}
  export HOME="$world/home" SDD_STATE_DIR="$world/state" PATH="$world/stub:$PATH"
  mkdir -p "$SDD_STATE_DIR"
  git clone -q -b main "$FAKEKIT" "$kit"
  cp -p "$ROOT/bin/sdd" "$kit/bin/sdd"
  git -C "$kit" config user.name Fixture
  git -C "$kit" config user.email fixture@example.com
  printf 'base journal\n' > "$kit/TODO.md"
  git -C "$kit" add bin/sdd TODO.md
  git -C "$kit" commit -qm 'Fixture journal'
  if [ "$origin_mode" = detached ]; then
    git -C "$kit" switch -q --detach
    test -d "$kit/.git"
    rc=0
    git -C "$kit" symbolic-ref --quiet HEAD >/dev/null || rc=$?
    test "$rc" = 1
  fi
  base="$(git -C "$kit" rev-parse HEAD)"
  initial_short="$(git -C "$kit" rev-parse --short HEAD)"
  rev="$(git -C "$kit" log -1 --first-parent --format=%h HEAD -- bin agents templates config)"
  identity="$(printf '%s' "$kit/.git" | sha256sum)"
  copy="$HOME/.cache/sdd/kits/${identity%% *}/$base"
  target="$world/project"
  linked="$world/linked"
  kitguard_world "$target" "$kit"
  kitguard_world "$linked" "$kit"
  ln -sfn "$kit/agents/sdd-executor.md" "$linked/.claude/agents/sdd-executor.md"

  export PIN_WITNESS="$world/witness"
  cat > "$world/stub/claude" <<STUB
#!/usr/bin/env bash
set -euo pipefail
witness="\$PIN_WITNESS/\${PWD##*/}"
n=1
if [ -f "\$witness"/sessions ]; then n=\$((\$(cat "\$witness"/sessions) + 1)); fi
printf '%s\\n' "\$n" > "\$witness"/sessions
printf '%s\\n' "\$@" > "\$witness"/args
if [ "\$PWD" = '$target' ] && [ "\$n" -eq 1 ]; then
  printf 'journal edited during execution\\n' >> '$kit/TODO.md'
elif [ '$origin_mode' = branch ] && [ "\$PWD" = '$target' ] && [ "\$n" -eq 2 ]; then
  git -C '$kit' add TODO.md
  git -C '$kit' commit -qm 'Fixture journal update'
fi
if [ -e "\$witness"/edit-agent ] && [ "\$n" -eq 3 ]; then
  printf 'divergent agent\\n' >> '$kit/agents/sdd-executor.md'
fi
if [ -e "\$witness"/hold ]; then
  : > "\$witness"/ready
  deadline=\$((SECONDS + 60))
  until [ -e "\$witness"/release ]; do
    if [ "\$SECONDS" -ge "\$deadline" ]; then echo 'pin fixture release timed out' >&2; exit 98; fi
    sleep 0.1
  done
fi
if [ -e "\$witness"/mutate ]; then
  for arg in "\$@"; do
    case "\$arg" in
      Read\(//*'/templates/**)')
        active="\${arg#Read(/}"
        printf 'active copy edited during execution\\n' >> "\${active%/templates/**)}/TODO.md"
        ;;
    esac
  done
fi
cat '$STREAM_SAMPLE'
STUB
  chmod +x "$world/stub/claude"
  printf 'already dirty before execution\n' >> "$kit/TODO.md"
  ( cd "$target" && "$kit/bin/sdd" run "$MISSION" --help ) > "$world/help.log" 2>&1
  ( cd "$target" && "$kit/bin/sdd" run "$MISSION" --dry-run ) > "$world/dry-run.log" 2>&1
  ( cd "$target" && "$kit/bin/sdd" status "$MISSION" --no-gates ) > "$world/status.log" 2>&1
  test ! -e "$HOME/.cache/sdd/kits"
  test ! -e "$PIN_WITNESS/project/sessions"
  # No progress is intentional. The old runner stops after one session with
  # KIT-TOUCHED. A pinned run reaches the ordinary two-session no-progress stop.
  rc=0 start=$SECONDS
  ( cd "$target" && timeout -k 5 90 "$kit/bin/sdd" run "$MISSION" ) > "$world/origin-edit.log" 2>&1 || rc=$?
  entered="$(cat "$PIN_WITNESS/project/sessions" 2>/dev/null || printf 0)"
  stops="$(grep -cF '  KIT-TOUCHED  ' "$target/.sdd/logs/$MISSION/pipeline.log" || true)"
  printf 'pin %s origin edit: rc=%s sessions=%s kit-touched=%s sha=%s duration=%ss\n' \
    "$origin_mode" "$rc" "$entered" "$stops" "$base" "$((SECONDS-start))"
  if [ "$rc $entered $stops" != '3 2 0' ]; then
    cat "$world/origin-edit.log" >&2
    return 1
  fi
  if [ "$origin_mode" = detached ]; then
    test "$(git -C "$kit" rev-parse HEAD)" = "$base"
    grep -qxF 'already dirty before execution' "$kit/TODO.md"
    grep -qxF 'journal edited during execution' "$kit/TODO.md"
    jq -es 'any(.[]; .event == "blocked" and .kind == "no-progress")' \
      "$SDD_STATE_DIR/autonomy-log.jsonl" > /dev/null
    pass "detached primary origin edit leaves the project run uninterrupted"
  fi
  test "$(grep -cF "Pinned kit $base at $copy" "$world/origin-edit.log")" = 1
  grep -qxF "Read(/$copy/templates/**)" "$PIN_WITNESS/project/args"
  grep -qxF -- '--agent' "$PIN_WITNESS/project/args"
  grep -qxF 'sdd-executor' "$PIN_WITNESS/project/args"
  ! grep -qF "Read(/$kit/" "$PIN_WITNESS/project/args"
  test "$(git -C "$copy" rev-parse HEAD)" = "$base"
  test "$(git -C "$copy" status --porcelain --untracked-files=all)" = ''
  test "$(git -C "$copy" show HEAD:TODO.md)" = "$(cat "$copy/TODO.md")"
  jq -es --arg sha "$initial_short" --arg rev "$rev" --arg repo "$target" '
    map(select(.event == "session")) | length == 2 and all(
      .kit_sha == $sha and .runner_sha == $sha and .kit_rev == $rev and
      .kit_dirty == false and .kit_rev_dirty == false and .repo == $repo)' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" > /dev/null

  if [ "$origin_mode" = detached ]; then
    pass "detached primary kit uses a clean managed copy"
    return 0
  fi

  # A newer origin commit creates a single cold copy under concurrent admission.
  # Hold the first project open and also probe the checkout lock while it is held.
  next="$(git -C "$kit" rev-parse HEAD)"
  test "$next" != "$base"
  next_short="$(git -C "$kit" rev-parse --short HEAD)"
  next_copy="${copy%/*}/$next"
  : > "$PIN_WITNESS/project/hold"
  local first second first_rc=0 second_rc=0 busy_rc=0 deadline
  ( cd "$target" && timeout -k 5 90 "$kit/bin/sdd" retry "$MISSION" ) > "$world/retry.log" 2>&1 &
  first=$!
  ( cd "$linked" && timeout -k 5 90 "$kit/bin/sdd" run "$MISSION" ) > "$world/linked.log" 2>&1 &
  second=$!
  deadline=$((SECONDS + 60))
  until [ -e "$PIN_WITNESS/project/ready" ]; do
    if ! kill -0 "$first" 2>/dev/null || [ "$SECONDS" -ge "$deadline" ]; then break; fi
    sleep 0.1
  done
  if [ -e "$PIN_WITNESS/project/ready" ]; then
    ( cd "$target" && timeout -k 5 15 "$kit/bin/sdd" close "$MISSION" ) > "$world/busy.log" 2>&1 || busy_rc=$?
  fi
  : > "$PIN_WITNESS/project/release"
  wait "$first" || first_rc=$?
  wait "$second" || second_rc=$?
  printf 'pin concurrent cold copy: retry=%s run=%s same checkout=%s sha=%s\n' "$first_rc" "$second_rc" "$busy_rc" "$next"
  test "$first_rc $second_rc $busy_rc" = '3 3 75'
  grep -qF 'CHECKOUT-BUSY' "$world/busy.log"
  grep -qxF "Read(/$next_copy/templates/**)" "$PIN_WITNESS/project/args"
  grep -qxF "Read(/$next_copy/templates/**)" "$PIN_WITNESS/linked/args"
  test "$(cat "$PIN_WITNESS/linked/sessions")" = 2
  test "$(git -C "$kit" worktree list --porcelain | awk -v path="$next_copy" '$0 == "worktree " path {n++} END {print n+0}')" = 1
  test "$(git -C "$next_copy" status --porcelain --untracked-files=all)" = ''
  jq -es --arg sha "$next_short" --arg rev "$rev" '
    map(select(.event == "session" and .kit_sha == $sha)) | length == 3 and all(
      .runner_sha == $sha and .kit_rev == $rev and .kit_dirty == false and .kit_rev_dirty == false)' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" > /dev/null

  ( cd "$target" && "$kit/bin/sdd" close "$MISSION" ) > "$world/close-no-jira.log" 2>&1
  grep -qF 'JIRA_ENABLED=false' "$world/close-no-jira.log"
  grep -qF "$next_copy" "$world/close-no-jira.log"
  test "$(cat "$PIN_WITNESS/project/sessions")" = 3

  # CLOSE has its own provider path. Measure it with a behavior revision, a
  # merged PR and a Jira status that becomes Done only after the stub ran.
  local close_target="$world/close" new_sha new_short new_copy
  kitguard_world "$close_target" "$kit"
  sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$close_target/.sdd/config.sh"
  printf '%s\n' '---' 'issue: FIX-1' '---' > "$close_target/docs/handoffs/$MISSION/10-ticket.md"
  printf '%s\n' '---' 'pr_url: https://example.invalid/pull/1' '---' > "$close_target/docs/handoffs/$MISSION/50-pr.md"
  local close_head
  close_head="$(git -C "$close_target" rev-parse HEAD)"
  printf '# fixture behavior update\n' >> "$kit/bin/sdd-link-agents"
  git -C "$kit" add bin/sdd-link-agents
  git -C "$kit" commit -qm 'Fixture behavior update'
  new_sha="$(git -C "$kit" rev-parse HEAD)"
  new_short="$(git -C "$kit" rev-parse --short HEAD)"
  new_copy="${copy%/*}/$new_sha"
  cat > "$world/stub/gh" <<STUB
#!/usr/bin/env bash
[ "\$1 \$2" = 'pr view' ] || exit 97
printf '%s\\n' MERGED '$close_head'
STUB
  cat > "$world/stub/acli" <<'STUB'
#!/usr/bin/env bash
[ "$1 $2 $3" = 'jira workitem search' ] || exit 97
if [ -f "$PIN_WITNESS/close/sessions" ]; then printf '[{"key":"FIX-1"}]\n'; else printf '[]\n'; fi
STUB
  chmod +x "$world/stub/gh" "$world/stub/acli"
  ( cd "$close_target" && "$kit/bin/sdd" close "$MISSION" ) > "$world/close-jira.log" 2>&1
  test "$(cat "$PIN_WITNESS/close/sessions")" = 1
  grep -qxF "Read(/$new_copy/templates/**)" "$PIN_WITNESS/close/args"
  if grep -qxF -- '--agent' "$PIN_WITNESS/close/args"; then return 1; fi
  jq -es --arg sha "$new_short" --arg repo "$close_target" '
    map(select(.event == "close" and .verified == true)) | length == 1 and all(
      .kit_sha == $sha and .runner_sha == $sha and .kit_rev == $sha and
      .kit_dirty == false and .kit_rev_dirty == false and .repo == $repo)' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" > /dev/null

  # Return the origin to the previous commit to exercise divergence against
  # the same cached copy. Leave the behavior commit as the last fetched ref.
  git -C "$kit" update-ref refs/remotes/origin/main "$new_sha"
  git -C "$kit" reset -q --hard "$next"
  git -C "$kit" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main

  : > "$PIN_WITNESS/linked/edit-agent"
  rc=0
  ( cd "$linked" && "$kit/bin/sdd" run "$MISSION" ) > "$world/divergent-inline.log" 2>&1 || rc=$?
  test "$rc" = 1
  grep -qF 'linked agent sdd-executor' "$world/divergent-inline.log"
  test "$(cat "$PIN_WITNESS/linked/sessions")" = 3
  for cmd in run retry; do
    rc=0
    ( cd "$linked" && "$kit/bin/sdd" "$cmd" "$MISSION" ) > "$world/divergent-$cmd.log" 2>&1 || rc=$?
    test "$rc" = 1
    grep -qF 'linked agent sdd-executor' "$world/divergent-$cmd.log"
    test "$(cat "$PIN_WITNESS/linked/sessions")" = 3
  done
  ln -sfn "$kit/agents/absent.md" "$linked/.claude/agents/sdd-executor.md"
  rc=0
  ( cd "$linked" && "$kit/bin/sdd" run "$MISSION" ) > "$world/broken-link.log" 2>&1 || rc=$?
  test "$rc" = 1
  grep -qF 'linked agent sdd-executor' "$world/broken-link.log"
  test "$(cat "$PIN_WITNESS/linked/sessions")" = 3

  # The regular agent in the first project still reaches the active-copy guard.
  : > "$PIN_WITNESS/project/mutate"
  rc=0
  ( cd "$target" && "$kit/bin/sdd" run "$MISSION" ) > "$world/active-edit.log" 2>&1 || rc=$?
  test "$rc" = 3
  test "$(cat "$PIN_WITNESS/project/sessions")" = 4
  grep -qF KIT-TOUCHED "$target/.sdd/logs/$MISSION/pipeline.log"
  test "$(grep -cF 'commit(s) behind origin/main in kit behavior paths' "$world/active-edit.log")" = 1
  grep -qF 'what changed: paths:  M TODO.md' "$world/active-edit.log"

  # A later command finds the dirty copy and refuses it at admission.
  # A changed HOME must not relabel the executable as a manual installation.
  mkdir -p "$world/other-home"
  rc=0
  ( cd "$target" && HOME="$world/other-home" "$next_copy/bin/sdd" retry "$MISSION" ) \
    > "$world/direct-dirty-copy.log" 2>&1 || rc=$?
  test "$rc" = 1
  grep -qF "cannot verify the pinned kit at $next_copy" "$world/direct-dirty-copy.log"
  test "$(cat "$PIN_WITNESS/project/sessions")" = 4

  rc=0
  ( cd "$target" && "$kit/bin/sdd" retry "$MISSION" ) > "$world/dirty-copy.log" 2>&1 || rc=$?
  test "$rc" = 1
  grep -qF "$next_copy" "$world/dirty-copy.log"
  test "$(cat "$PIN_WITNESS/project/sessions")" = 4
  grep -qxF 'active copy edited during execution' "$next_copy/TODO.md"
  local clone="$world/second-clone" clone_identity clone_copy
  git clone -q -b main "$kit" "$clone"
  clone_identity="$(printf '%s' "$clone/.git" | sha256sum)"
  clone_copy="$HOME/.cache/sdd/kits/${clone_identity%% *}/$next"
  ( cd "$target" && "$clone/bin/sdd" close "$MISSION" ) > "$world/second-clone.log" 2>&1
  grep -qF "$clone_copy" "$world/second-clone.log"
  test "$(git -C "$clone_copy" rev-parse HEAD)" = "$next"
  test "$(git -C "$clone_copy" rev-parse --path-format=absolute --git-common-dir)" = "$clone/.git"
  git -C "$clone" reset -q --hard "$base"
  # A redirected cache entry and an unrelated clone must never share a copy.
  local redirected_copy="${clone_copy%/*}/$base"
  ln -s "$copy" "$redirected_copy"
  rc=0
  ( cd "$target" && "$clone/bin/sdd" retry "$MISSION" ) > "$world/redirected-copy.log" 2>&1 || rc=$?
  test "$rc" = 1
  test -L "$redirected_copy"
  grep -qF "$redirected_copy" "$world/redirected-copy.log"
  test "$(cat "$PIN_WITNESS/project/sessions")" = 4

  local manual="$world/manual" clean_target="$world/manual-clean" dirty_target="$world/manual-dirty"
  local worktrees
  git -C "$kit" worktree add -q --detach "$manual" "$base"
  worktrees="$(git -C "$kit" worktree list --porcelain)"
  kitguard_world "$clean_target" "$kit"
  kitguard_world "$dirty_target" "$kit"
  mkdir -p "$PIN_WITNESS"/{manual-clean,manual-dirty}
  rc=0 start=$SECONDS
  ( cd "$clean_target" && timeout -k 5 30 "$manual/bin/sdd" run "$MISSION" --max-phases 1 ) \
    > "$world/manual-clean.log" 2>&1 || rc=$?
  entered="$(cat "$PIN_WITNESS/manual-clean/sessions" 2>/dev/null || printf 0)"
  printf 'manual kit clean: rc=%s sessions=%s sha=%s duration=%ss\n' "$rc" "$entered" "$base" "$((SECONDS-start))"
  test "$rc $entered" = '0 1'
  grep -qxF "Read(/$manual/templates/**)" "$PIN_WITNESS/manual-clean/args"
  test "$(git -C "$kit" worktree list --porcelain)" = "$worktrees"
  jq -es --arg repo "$clean_target" --arg sha "$initial_short" '
    map(select(.event == "session" and .repo == $repo)) | length == 1 and all(
      .kit_sha == $sha and .runner_sha == $sha and .kit_dirty == false)' \
    "$SDD_STATE_DIR/autonomy-log.jsonl" > /dev/null
  pass "clean manual kit admits a project run without another copy"

  ln -sfn "$kit/agents/sdd-executor.md" "$dirty_target/.claude/agents/sdd-executor.md"
  rc=0
  ( cd "$dirty_target" && timeout -k 5 30 "$manual/bin/sdd" run "$MISSION" --max-phases 1 ) \
    > "$world/manual-linked.log" 2>&1 || rc=$?
  test "$rc" = 1
  grep -qF 'linked agent sdd-executor' "$world/manual-linked.log"
  test ! -e "$PIN_WITNESS/manual-dirty/sessions"
  pass "clean manual kit refuses a divergent linked agent"

  printf 'uncommitted change in manual kit\n' >> "$manual/TODO.md"
  rc=0 start=$SECONDS
  ( cd "$dirty_target" && timeout -k 5 30 "$manual/bin/sdd" run "$MISSION" --max-phases 1 ) \
    > "$world/manual-dirty.log" 2>&1 || rc=$?
  entered="$(cat "$PIN_WITNESS/manual-dirty/sessions" 2>/dev/null || printf 0)"
  local dirty_rows
  dirty_rows="$(jq -s --arg repo "$dirty_target" 'map(select(.event == "session" and .repo == $repo)) | length' \
    "$SDD_STATE_DIR/autonomy-log.jsonl")"
  printf 'manual kit dirty: rc=%s sessions=%s ledger=%s sha=%s duration=%ss\n' \
    "$rc" "$entered" "$dirty_rows" "$base" "$((SECONDS-start))"
  if [ "$rc $entered $dirty_rows" != '1 0 0' ] ||
    ! grep -qF "manual kit worktree at $manual has uncommitted changes" "$world/manual-dirty.log"; then
    cat "$world/manual-dirty.log" >&2
    return 1
  fi
  test "$(git -C "$manual" status --porcelain --untracked-files=all)" = ' M TODO.md'
  test "$(git -C "$kit" worktree list --porcelain)" = "$worktrees"
  pass "dirty manual kit is refused before a project session"

  printf 'pin refusals: divergent inline retry and fresh sessions=0 dirty or redirected copy sessions=0 active copy edits=1 stop=KIT-TOUCHED\n'
  printf 'pin close: Jira off rc=0 and sessions=0, Jira on rc=0 and sessions=1, behavior sha=%s\n' "$new_sha"
)

echo "== project kit selection =="
kit_pin_probe branch
kit_pin_rc=$?
pin_grant_rc=0
if pin_grant_output="$(python3 -B "$ROOT/tests/check-worker-admission.py" "$ROOT" grant 2>&1)"; then
  pass "pinned kit preserves the delegated grant through coordinated admission"
else
  pin_grant_rc=$?
  fail "pinned kit preserves the delegated grant through coordinated admission" \
    "a coordinated session on the managed copy with the authorized cap and refusals after grant changes" \
    "$pin_grant_output"
fi
assert_eq "project runs pin one clean kit and guard linked agents" "0 0" "$kit_pin_rc $pin_grant_rc"
kit_pin_probe detached
assert_eq "detached primary kit scenario completed" 0 "$?"

echo "== no-work: an unreadable checkpoint cell stops the line before any session =="
# The incident, in its unrecoverable variant: a `done` row whose Commit cell names a commit that
# does not exist. The phase is EXEC, and no EXEC session can have anything to execute — the stub
# is the incident's session (a no-op commit that moves HEAD and used to read as progress). Every
# door is asserted with the witness that NO session opened: the stub's own counter and the ledger's
# session rows, both zero.
nw_session_rows() { jq -s '[.[] | select(.event == "session")] | length' "$LEDGER" 2>/dev/null || printf 0; }
nw_last_kind() { jq -r -s 'map(select(.event == "blocked")) | last | .kind // "none"' "$LEDGER" 2>/dev/null || printf none; }
NW5="$OUTSIDE/nowork-door1"
nowork_world "$NW5" "done" deadbee 1
nowork_stub "$NW5" empty-commit
: > "$LEDGER"
( cd "$NW5" && "$SDD" run "$MISSION" ) >/dev/null 2>&1; NW5_RC=$?
assert_eq "door 1: an unreadable cell stops the line before any session" \
  "rc:3 kind:no-work stub:0 rows:0" \
  "rc:$NW5_RC kind:$(nw_last_kind) stub:$(nw_sessions) rows:$(nw_session_rows)"

# Door 3 is `sdd retry`, which never goes through cmd_run's loop. It refuses before writing its
# `intervention:` note, because no session was opened to attribute it to — HEAD unmoved is the
# witness that nothing was committed on the human's behalf either.
NW6="$OUTSIDE/nowork-door3"
nowork_world "$NW6" "done" deadbee 1
nowork_stub "$NW6" empty-commit
NW6_HEAD="$(git -C "$NW6" rev-parse HEAD)"
: > "$LEDGER"
( cd "$NW6" && "$SDD" retry "$MISSION" ) >/dev/null 2>&1; NW6_RC=$?
assert_eq "door 3: sdd retry refuses an unreadable cell before any session" \
  "rc:3 kind:no-work stub:0 rows:0 notes:0 head:same" \
  "rc:$NW6_RC kind:$(nw_last_kind) stub:$(nw_sessions) rows:$(nw_session_rows) notes:$(cat "$NW6/docs/handoffs/$MISSION"/*.md | grep -c '^- intervention:') head:$([ "$(git -C "$NW6" rev-parse HEAD)" = "$NW6_HEAD" ] && echo same || echo moved)"

# Decision 11a: the `--budget-override` note waits for the session it buys. mission_budget_blown is
# called ABOVE the REVIEW ceiling and door 1 of no-work, and it used to write the note itself, so a
# lap the override let through and the next guard stopped committed an intervention into a run that
# bought nothing. DIFFERENTIAL, one world each side and the same blown ceiling (US$ 5 spent against
# 1, the key from the environment): the unreadable cell stops before any session and must write no
# note; the pending row opens one and must write exactly one. HEAD is the stop's second witness.
nw_budget() { mkdir -p "$1/.sdd/logs/$MISSION"
  printf '2026-01-01T10:00:00-03:00  EXEC  agent=sdd-executor  model=opus  session=nw  rc=0  dur=1s  cost_usd=5  log=/dev/null\n' \
    > "$1/.sdd/logs/$MISSION/pipeline.log"; }
nw_notes() { cat "$1/docs/handoffs/$MISSION"/*.md | grep -c '^- intervention: sdd run --budget-override' || true; }
NW6B="$OUTSIDE/nowork-override-stop"
nowork_world "$NW6B" "done" deadbee 1
nowork_stub "$NW6B" empty-commit
nw_budget "$NW6B"
NW6B_HEAD="$(git -C "$NW6B" rev-parse HEAD)"
: > "$LEDGER"
( cd "$NW6B" && BUDGET_MISSION_USD=1 "$SDD" run "$MISSION" --budget-override ) >/dev/null 2>&1; NW6B_RC=$?
assert_eq "--budget-override on a lap that stops before any session writes no note" \
  "rc:3 kind:no-work stub:0 notes:0 head:same" \
  "rc:$NW6B_RC kind:$(nw_last_kind) stub:$(nw_sessions) notes:$(nw_notes "$NW6B") head:$([ "$(git -C "$NW6B" rev-parse HEAD)" = "$NW6B_HEAD" ] && echo same || echo moved)"
NW6C="$OUTSIDE/nowork-override-go"
nowork_world "$NW6C" pending
nowork_stub "$NW6C" empty-commit
nw_budget "$NW6C"
: > "$LEDGER"
( cd "$NW6C" && BUDGET_MISSION_USD=1 "$SDD" run "$MISSION" --budget-override --max-phases 1 ) >/dev/null 2>&1
assert_eq "--budget-override on a lap that opens a session writes exactly one note" \
  "stub:1 notes:1" \
  "stub:$(nw_sessions) notes:$(nw_notes "$NW6C")"
# The pending note crosses a lap, and this is the world that says so. A REVIEW whose rounds on disk
# already meet REVIEW_MAX_ITER, under PUBLISH_ON_REVIEW_BLOCKED=draft: the REVIEW lap lifts the
# ceiling and leaves through the draft jump's `continue` with no session; the PR lap it forces
# calls mission_budget_blown again and opens the session the override bought. One note, and it
# names PR — a pending note reset on that second call (the marker contract applied blindly) is lost.
# The stub moves nothing, so the PR lap also buys its inline retry: `PR,PR` with one note is the
# witness that the retry is the same lap and writes nothing more.
NW6D="$OUTSIDE/nowork-override-draft"
nowork_world "$NW6D" "done" '{sha}' 1
( cd "$NW6D" || exit 1
  printf -- '---\nfase: QA\nstatus: skipped\n---\n' > "docs/handoffs/$MISSION/30-handoff-qa.md"
  printf 'round one\n' > "docs/handoffs/$MISSION/40-review-r1.md"
  printf 'REVIEW_MAX_ITER=1\nPUBLISH_ON_REVIEW_BLOCKED="draft"\n' >> .sdd/config.sh
  git add -A && git commit -qm "chore: a mission out of review rounds" ) >/dev/null 2>&1
nowork_stub "$NW6D" nothing
nw_budget "$NW6D"
: > "$LEDGER"
( cd "$NW6D" && BUDGET_MISSION_USD=1 "$SDD" run "$MISSION" --budget-override ) >/dev/null 2>&1
assert_eq "--budget-override lifted on the draft jump's REVIEW lap is written above the PR session it bought" \
  "sessions:PR,PR notes:1 on-pr:1" \
  "sessions:$(jq -r -s '[.[] | select(.event == "session") | .phase] | join(",")' "$LEDGER") notes:$(nw_notes "$NW6D") on-pr:$(cat "$NW6D/docs/handoffs/$MISSION"/*.md | grep -c '^- intervention: sdd run --budget-override .* — PR — ' || true)"

# Form (a): the same phase derived twice in a row with the SAME reason. The stub is the incident's
# session over a pending row it never executes — its no-op commit moves HEAD, so without the guard
# the lap is bought again and again until the phase ceiling.
NW7="$OUTSIDE/nowork-same"
nowork_world "$NW7" pending
nowork_stub "$NW7" empty-commit
: > "$LEDGER"
( cd "$NW7" && "$SDD" run "$MISSION" ) >/dev/null 2>&1; NW7_RC=$?
assert_eq "door 1: the same reason twice stops the line as no-work" \
  "rc:3 kind:no-work stub:1 rows:1" \
  "rc:$NW7_RC kind:$(nw_last_kind) stub:$(nw_sessions) rows:$(nw_session_rows)"

# Form (a) does not read a lap that follows a HARNESS CUT. A session that hits its per-session
# budget (`error_max_budget_usd`, the kit's designed loop — see the D25 pair above) may have
# committed half an increment and never reached the row: same step, same reason, and the next
# session is the one that finishes it. Found by the final review of 20260922-o-motivo-da-fase and
# decided by the human the same day. The world is NW7's with one difference — every session ends
# on the budget ceiling ($STREAM_BUDGET, derived from a real capture) — so `stub:1` there against
# `laps:1` here is the differential; `died:0` is the witness that session-died did not take the run.
NW13="$OUTSIDE/nowork-cut"
nowork_world "$NW13" pending
nowork_stub "$NW13" empty-commit "$STREAM_BUDGET"
: > "$LEDGER"
( cd "$NW13" && "$SDD" run "$MISSION" ) >/dev/null 2>&1
assert_eq "a lap after a session cut by its budget is not no-work" \
  "laps:1 no-work:0 died:0" \
  "laps:$([ "$(nw_sessions)" -ge 2 ] && echo 1 || echo 0) no-work:$(jq -s '[.[] | select(.kind == "no-work")] | length' "$LEDGER") died:$(jq -s '[.[] | select(.kind == "session-died")] | length' "$LEDGER")"

# The other side of form (a): a red suite is a reason a session may be halfway through fixing, and
# it must never stop the line as no-work. `laps:1` is the witness that the regime REPEATS — at least
# two sessions over the same phase — so the absence of no-work is a fact about a world where form
# (a) had its chance, not about a run that ended first. What ends it is not asserted: that belongs
# to the ceilings.
NW_TEST="false"
NW8="$OUTSIDE/nowork-log"
nowork_world "$NW8" "done" '{sha}' 1
NW_TEST="true"
nowork_stub "$NW8" empty-commit
: > "$LEDGER"
( cd "$NW8" && "$SDD" run "$MISSION" ) >/dev/null 2>&1
assert_eq "a reason that cites a log never stops the line as no-work" \
  "laps:1 no-work:0" \
  "laps:$([ "$(nw_sessions)" -ge 2 ] && echo 1 || echo 0) no-work:$(jq -s '[.[] | select(.kind == "no-work")] | length' "$LEDGER")"

# Form (a) is keyed on the STEP, and QA is why. With an interface, QA is three sessions derived
# from the artifacts — plan (charters), walk (a report), close (the handoff) — and gate_QA says
# "missing 30-handoff-qa.md" after the first two alike. Keyed on the phase, the walk was never
# opened. The stub writes a charter on its first call and an unclosed report on its second, then
# nothing: `stub:2` is the walk being opened, and `kind:no-work` is the repeated QA:exec — the same
# step, the same reason — still stopping the line.
NW_E2E="true"
NW10="$OUTSIDE/nowork-qa"
nowork_world "$NW10" "done" '{sha}' 1
NW_E2E=""
cat > "$OUTSIDE/stub/claude" <<STUB
#!/usr/bin/env bash
n=\$(( \$(cat "$NW_COUNT" 2>/dev/null || echo 0) + 1 ))
printf '%s\n' "\$n" > "$NW_COUNT"
mkdir -p "$NW10/docs/qa/charters" "$NW10/docs/qa/reports"
if [ "\$n" -eq 1 ]; then printf 'charter\n' > "$NW10/docs/qa/charters/c1.md"; fi
if [ "\$n" -eq 2 ]; then printf -- '---\nstatus: in-progress\n---\n' > "$NW10/docs/qa/reports/2026-01-01-r.md"; fi
git -C "$NW10" add -A && git -C "$NW10" commit -qm "qa: step \$n" || true
cat "$STREAM_SAMPLE"
exit 0
STUB
chmod +x "$OUTSIDE/stub/claude"
: > "$LEDGER"
( cd "$NW10" && "$SDD" run "$MISSION" ) >/dev/null 2>&1; NW10_RC=$?
assert_eq "a QA that advances its step behind the same reason is not no-work, and a repeated step still is" \
  "rc:3 kind:no-work stub:2 phases:QA,QA" \
  "rc:$NW10_RC kind:$(nw_last_kind) stub:$(nw_sessions) phases:$(jq -r -s '[.[] | select(.event == "session") | .phase] | join(",")' "$LEDGER")"
# The same two-session run under a blown ceiling and --budget-override: ONE note per process, never
# one per lap that buys a session. The note is published once (the BUDGET_OVERRIDE_NOTED one-shot)
# and the writer zeroes it; a writer that kept it would write it again above the second session.
# The twin world gets the same stub with its own path; `stub:2` is the witness that two laps bought.
NW_E2E="true"
NW10B="$OUTSIDE/nowork-qa-override"
nowork_world "$NW10B" "done" '{sha}' 1
NW_E2E=""
sed -i "s|$NW10|$NW10B|g" "$OUTSIDE/stub/claude"
nw_budget "$NW10B"
: > "$LEDGER"
( cd "$NW10B" && BUDGET_MISSION_USD=1 "$SDD" run "$MISSION" --budget-override ) >/dev/null 2>&1
assert_eq "--budget-override over two sessions of one run writes one note, not one per session" \
  "stub:2 notes:1" "stub:$(nw_sessions) notes:$(nw_notes "$NW10B")"

# Door 2 is cmd_run's inline retry, reachable only when the first session moved nothing — so the
# stub does nothing — and only under `--phase`, because door 1 refuses the derived lap first. Without
# the door the retry is bought and the pair ends as no-progress, two sessions later.
NW9="$OUTSIDE/nowork-door2"
nowork_world "$NW9" "done" deadbee 1
nowork_stub "$NW9" nothing
: > "$LEDGER"
( cd "$NW9" && "$SDD" run "$MISSION" --phase EXEC ) >/dev/null 2>&1; NW9_RC=$?
assert_eq "door 2: the inline retry is refused on an unreadable cell" \
  "rc:3 kind:no-work stub:1 rows:1" \
  "rc:$NW9_RC kind:$(nw_last_kind) stub:$(nw_sessions) rows:$(nw_session_rows)"

echo "== incident replay: 20260921-amep-backend-0-1-0 =="
# The incident end to end, in its two variants. Every increment is done, the suite is green and the
# EXEC handoff is written; one Commit cell is fenced in backticks among bare ones — the shape the
# executor wrote there. The stub is that incident's session: no pending row to take, a no-op commit.
#
# Variant 1 — the backticked cell names a REAL commit. It is read as the SHA it carries, gate_EXEC
# passes, and the first derived phase is the one after it: no EXEC session is bought at all, and
# the journal says which phase was derived. `phase:QA` is the term that reverting I1 turns red —
# the cell would then be unreadable and the line would stop in EXEC instead.
NW11="$OUTSIDE/nowork-replay-tick"
nowork_world "$NW11" "done" '{sha}' 1
( cd "$NW11" && printf '| I2 | slice two | `true` → 0 | done | `%s` |\n' "$(git rev-parse --short HEAD)" \
    >> "docs/handoffs/$MISSION/checkpoint.md" && git add -A && git commit -qm "chore: a fenced hash among bare ones" ) >/dev/null 2>&1
nowork_stub "$NW11" empty-commit
: > "$LEDGER"
( cd "$NW11" && "$SDD" run "$MISSION" --max-phases 1 ) >/dev/null 2>&1
assert_eq "incident replay: a backticked cell buys no EXEC session" \
  "fenced:1 exec:0 phase:QA no-work:0" \
  "fenced:$(grep -c '| done | `[0-9a-f]*` |$' "$NW11/docs/handoffs/$MISSION/checkpoint.md") exec:$(jq -s '[.[] | select(.event == "session" and .phase == "EXEC")] | length' "$LEDGER") phase:$(grep -oE 'PHASE  [A-Z]+' <<< "$(nw_log "$NW11")" | head -1 | awk '{print $2}') no-work:$(jq -s '[.[] | select(.kind == "no-work")] | length' "$LEDGER")"

# Variant 2 — the cell names a commit that does not exist. No session can repair that: rc 3,
# `no-work`, and zero sessions of any phase — where the incident paid two and was heading for the
# mission ceiling.
NW12="$OUTSIDE/nowork-replay-missing"
nowork_world "$NW12" "done" '{sha}' 1
( cd "$NW12" && printf '| I2 | slice two | `true` → 0 | done | deadbee |\n' \
    >> "docs/handoffs/$MISSION/checkpoint.md" && git add -A && git commit -qm "chore: a hash that does not exist" ) >/dev/null 2>&1
nowork_stub "$NW12" empty-commit
: > "$LEDGER"
( cd "$NW12" && "$SDD" run "$MISSION" ) >/dev/null 2>&1; NW12_RC=$?
assert_eq "incident replay: a missing commit ends rc 3 no-work with zero sessions" \
  "rc:3 kind:no-work stub:0 rows:0" \
  "rc:$NW12_RC kind:$(nw_last_kind) stub:$(nw_sessions) rows:$(nw_session_rows)"

# The kind is new, and it travels in `event: "blocked"`, so both readers' single is_escalation
# admits it without an edit. The DIFFERENTIAL is what proves they count it alike: the judge's series
# on one side, the human's table on the other, over one hand-written ledger — never a constant.
# `floor:no-work: 1` is the witness that the series really saw the row; without it two readers
# that both dropped it would agree on nothing.
mkdir -p "$OUTSIDE/noworkaxis"
localize > "$OUTSIDE/noworkaxis/autonomy-log.jsonl" <<'EOF'
{"v":1,"ts":"2026-09-22T10:00:00-03:00","event":"blocked","kind":"no-work","run_id":"r1","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m1","phase":"EXEC","gate_why":"x"}
{"v":1,"ts":"2026-09-22T10:01:00-03:00","event":"blocked","kind":"no-progress","run_id":"r2","invocation":"run","kit_sha":"ccccccc","kit_dirty":false,"project":"p1","repo":"/p1","mission":"m2","phase":"EXEC","gate_why":"x"}
EOF
NWA_OUT="$( cd "$FIX" && SDD_STATE_DIR="$OUTSIDE/noworkaxis" "$SDD" autonomy 2>&1 )"
NWA_SERIES="$( cd "$FIX" && SDD_STATE_DIR="$OUTSIDE/noworkaxis" "$SDD" kaizen --series 2>/dev/null )"
NWA_SERIES_ESC="$(jq -r '.latest.escalations | to_entries | sort_by(.key) | map("\(.key): \(.value)") | join("\n")' <<< "$NWA_SERIES")"
NWA_READER_ESC="$(awk '$1 == "ccccccc" && $3 ~ /^[0-9]+$/ { print $2, $3 }' <<< "$NWA_OUT" | sort)"
assert_eq "no-work rows are counted alike by both readers" \
  "floor:1 $NWA_SERIES_ESC" \
  "floor:$(grep -cx 'no-work: 1' <<< "$NWA_SERIES_ESC") $NWA_READER_ESC"

cat > "$OUTSIDE/stub/claude" <<'STUB'
#!/usr/bin/env bash
echo "ERROR: the test invoked the real claude" >&2
exit 97
STUB
chmod +x "$OUTSIDE/stub/claude"

# --- the instrument never lands inside the thing it measures ----------------
# Pins the $OUTSIDE decision at the top of this file. If the ledger, a reader fixture or the kit
# copy ever moves back under $FIX, the moving stub's `git add -A` commits it into the repo under
# test: `state_fingerprint` reads git HEAD, so the LEDGER being written could move the fingerprint
# by itself and the waste metric would start measuring its own instrument. The second assertion is
# the general form — any stray file this test leaves in the target repo fails it, including ones
# nobody has thought of yet.
assert_eq "the ledger is never tracked by the repo under test" "0" \
  "$(git -C "$FIX" ls-files | grep -c 'autonomy-log\.jsonl')"
assert_eq "the repo under test ends with a clean tree" "" \
  "$(git -C "$FIX" status --porcelain)"

# sdd health check 6 fails on a subcommand missing from the help — assert it here too, so the
# reason is visible at the point of change instead of three files away.
assert_eq "the subcommand is in sdd help" "1" "$( "$SDD" help 2>&1 | grep -c 'sdd autonomy' )"

echo
if [ "$fails" -eq 0 ]; then printf '  ok    the ledger records facts and stays quiet on projections\n'; exit 0; fi
printf '%d autonomy check(s) failed\n' "$fails" >&2
exit 1
