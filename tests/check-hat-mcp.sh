#!/usr/bin/env bash
# Read the runner's actual provider arguments and exercise the selected inert STDIO tools.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/isolate-git.sh"

ROOT="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/sdd-hat-mcp-XXXXXX")"
trap 'rm -rf -- "$FIX"' EXIT
KIT="$FIX/kit"
MISSION=20260101-mcp-fixture
export SDD_PHASE_PROGRESS=off
unset PHASE_ENGINE CODEX_PHASE_MODEL SDD_CHECK_TAG SDD_MCP_CONFIG
mkdir -p "$KIT/bin" "$FIX/path"
cp "$ROOT/bin/sdd" "$ROOT/bin/sdd-coordination.py" "$ROOT/bin/sdd-mcp-config.py" "$KIT/bin/"
cp -r "$ROOT/agents" "$KIT/"
ln -s "$ROOT/templates" "$KIT/templates"
ln -s "$ROOT/config" "$KIT/config"
export PATH="$FIX/path:$PATH"

cat > "$FIX/path/phase-fixture" <<'PY'
#!/usr/bin/env python3
import json
import os
from pathlib import Path
import subprocess
import sys

root = Path(os.environ["SDD_MCP_TEST_WORLD"])
arguments = sys.argv[1:]
claude = Path(sys.argv[0]).name == "claude"
if claude:
    assert "--strict-mcp-config" in arguments, arguments
else:
    prompt = sys.stdin.read()
file = Path(arguments[arguments.index("--mcp-config") + 1]) if "--mcp-config" in arguments else None
servers = json.loads(file.read_text())["mcpServers"] if file else {}
if not claude:
    if servers:
        assert f"Use only the authorized MCP servers {', '.join(servers)} when" in prompt
        assert "Do not use MCP servers." not in prompt
    else:
        assert "Do not use MCP servers." in prompt
if file:
    assert file.stat().st_mode & 0o777 == 0o600
    root.joinpath("projection-path").write_text(str(file))
with (root / "launched").open("a") as out:
    print(",".join(sorted(servers)), file=out)
if claude:
    permitted = arguments[arguments.index("--allowedTools") + 1:arguments.index("--disallowedTools")]
    assert all(f"mcp__{name}__*" in permitted for name in servers)
root.joinpath("arguments.json").write_text(json.dumps(arguments))

messages = [
    {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2024-11-05"}},
    {"jsonrpc": "2.0", "id": 2, "method": "tools/list"},
    {"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "ping", "arguments": {}}},
]
init = {"type": "system", "subtype": "init", "tools": ["Bash"], "mcp_servers": []}
if claude:
    init["mcp_servers"] = [{"name": name} for name in servers]
else:
    init.update(provider="codex", tool_inventory="configured",
                session_id="7c28be4a-30c2-455d-8a63-246a364e435c")
print(json.dumps(init))
for name, server in servers.items():
    reply = subprocess.run([server["command"], *server["args"]],
                           input="\n".join(map(json.dumps, messages)) + "\n", text=True,
                           capture_output=True, check=True, timeout=5)
    answer = json.loads(reply.stdout.splitlines()[-1])["result"]["content"][0]["text"]
    with (root / "answers").open("a") as out:
        print(answer, file=out)
    if not claude:
        print(json.dumps({"type": "codex_event", "native_event": {
            "type": "item.completed", "item": {"type": "mcp_tool_call", "server": name, "id": name},
        }}))
if not claude and (root / "leak").exists():
    item = {"type": "mcp_tool_call", "server": "fixture_foreign", "id": "unexpected"}
    for state in ("item.started", "item.completed"):
        print(json.dumps({"type": "codex_event", "native_event": {"type": state, "item": item}}))
if (root / "withdraw").exists():
    Path(os.environ["SDD_MCP_TEST_CATALOG"]).unlink()
print(json.dumps({"type": "result", "subtype": "success", "session_id": init.get("session_id"),
                  "is_error": False, "total_cost_usd": 0, "num_turns": 1}))
PY
chmod +x "$FIX/path/phase-fixture"
ln -s "$FIX/path/phase-fixture" "$FIX/path/claude"
ln -s "$FIX/path/phase-fixture" "$KIT/bin/sdd-codex"
cat > "$KIT/bin/sdd-worker" <<'STUB'
#!/usr/bin/env bash
test "$1" = codex-run
STUB
chmod +x "$KIT/bin/sdd-worker"

world() {
  local key="$1" declaration="$2"
  SDD_MCP_TEST_WORLD="$FIX/$key"
  SDD_STATE_DIR="$FIX/$key/state"
  SDD_MCP_TEST_CATALOG="$FIX/$key/catalog.json"
  export SDD_MCP_TEST_WORLD SDD_STATE_DIR SDD_MCP_TEST_CATALOG
  mkdir -p "$SDD_MCP_TEST_WORLD/target"
  sed -i "s/^mcp: .*$/mcp: \"$declaration\"/" "$KIT/agents/sdd-executor.md"
  python3 -I - "$SDD_MCP_TEST_CATALOG" "$ROOT/tests/fixtures/hat-mcp-ping.py" <<'PY'
import json
from pathlib import Path
import sys

file, server = map(Path, sys.argv[1:])
printout = {}
for name in ("fixture_allowed", "fixture_foreign"):
    printout[name] = {"command": sys.executable, "args": [
        str(server), name, str(file.parent / name), 'fixture argument with "spaces"',
    ]}
file.write_text(json.dumps({"mcpServers": printout}))
PY
  (
    cd -- "$SDD_MCP_TEST_WORLD/target"
    git init -q -b main
    git config user.name Fixture
    git config user.email fixture@example.invalid
    "$KIT/bin/sdd" install > "$SDD_MCP_TEST_WORLD/install.log" 2>&1
    cat > .sdd/config.sh <<CFG
PROJECT_NAME=mcp-fixture
DEFAULT_BRANCH=main
TEST_CMD=true
E2E_CMD=""
HANDOFF_DIR=docs/handoffs
QA_DOCS_PATH=docs/qa
JIRA_ENABLED=false
BUDGET_MISSION_USD=60
SDD_MCP_CONFIG="$SDD_MCP_TEST_WORLD/target/project-mcp.json"
CFG
    mkdir -p "docs/handoffs/$MISSION"
    cat > "docs/handoffs/$MISSION/00-missao.md" <<'MIS'
---
missao: 20260101-mcp-fixture
branch: main
aprovacao: auto
campaign: mcp-fixture
lot: L1
---
# Fixture
MIS
    : > "docs/handoffs/$MISSION/01-plano.md"
    cat > "docs/handoffs/$MISSION/checkpoint.md" <<'CHECKPOINT'
| ID | Incremento | Check (comando → esperado) | Status | Commit |
|---|---|---|---|---|
| I1 | Fixture | true → 0 | pending | — |
CHECKPOINT
    git add -A
    git commit -qm 'fixture: prepare approved mission'
  )
}

run() {
  local engine="$1" catalog="$2"
  shift 2
  run_rc=0
  (
    cd -- "$SDD_MCP_TEST_WORLD/target"
    PHASE_ENGINE="$engine" SDD_MCP_CONFIG="$catalog" "$KIT/bin/sdd" "$@"
  ) > "$SDD_MCP_TEST_WORLD/run.log" 2>&1 || run_rc=$?
}

fails=0
fail() {
  printf '  FAIL  %s\n' "$1" >&2
  fails=$((fails + 1))
  [ -z "${SDD_MUTANT:-}" ] || exit 1
}

require() {
  local description="$1"
  shift
  if ! "$@"; then
    tail -28 "$SDD_MCP_TEST_WORLD/run.log" >&2
    fail "$description in $SDD_MCP_TEST_WORLD (rc $run_rc)"
  fi
}

projection_clean() {
  local saved="$SDD_MCP_TEST_WORLD/projection-path"
  [ -s "$saved" ] && [ ! -e "$(cat "$saved")" ]
}

for engine in claude codex; do
  world "$engine-allowed" fixture_allowed
  run "$engine" "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
  require "runner accepts the selected MCP server" test "$run_rc" -eq 0
  require "selected server answered" grep -Fxq fixture_allowed:pong "$SDD_MCP_TEST_WORLD/answers"
  require "the foreign server remains unavailable" test ! -e "$SDD_MCP_TEST_WORLD/fixture_foreign"
  require "projection cleans up" projection_clean
  require "private argument stays out of diagnostics" test "$(grep -cF 'fixture argument with' "$SDD_MCP_TEST_WORLD/run.log" || true)" = 0

  world "$engine-foreign-control" fixture_foreign
  run "$engine" "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
  require "foreign control really can answer when explicitly declared" grep -Fxq fixture_foreign:pong "$SDD_MCP_TEST_WORLD/answers"

  world "$engine-empty" ""
  run "$engine" "$SDD_MCP_TEST_CATALOG.missing" run "$MISSION" --phase EXEC --max-phases 1
  require "empty declaration requires no catalog" test "$run_rc" -eq 0
  require "empty declaration actually launches" test -s "$SDD_MCP_TEST_WORLD/launched"
  require "empty declaration uses no projection" test ! -e "$SDD_MCP_TEST_WORLD/projection-path"

  world "$engine-missing" "fixture_allowed, missing"
  run "$engine" "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
  require "partial authorization refuses the phase" grep -Fq "MCP server 'missing' is not authorized" "$SDD_MCP_TEST_WORLD/run.log"
  require "partial authorization spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"
done

world codex-boot fixture_allowed
run codex "$SDD_MCP_TEST_CATALOG" boot "$MISSION" EXEC
require "boot shows the same selected MCP servers as the live phase" grep -Fq 'Use only the authorized MCP servers fixture_allowed when' "$SDD_MCP_TEST_WORLD/run.log"
require "boot never launches a provider" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world codex-boot-empty ""
run codex "$SDD_MCP_TEST_CATALOG.missing" boot "$MISSION" EXEC
require "empty boot displays the prohibition without opening a catalog" grep -Fq 'Do not use MCP servers.' "$SDD_MCP_TEST_WORLD/run.log"

for engine in claude codex; do
  world "$engine-reserved-env" fixture_allowed
  export CLAUDE_EFFORT=fixture
  printf '%s\n' '{"mcpServers":{"fixture_allowed":{"command":"/usr/bin/true","env_vars":["CLAUDE_EFFORT"]}}}' > "$SDD_MCP_TEST_CATALOG"
  run "$engine" "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
  unset CLAUDE_EFFORT
  require "reserved environment names are refused before launch" grep -Fq "MCP server 'fixture_allowed': env_vars includes a name reserved by the phase launcher" "$SDD_MCP_TEST_WORLD/run.log"
  require "reserved environment name spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"
done

world codex-invalid-executable "fixture_allowed, fixture_foreign"
printf '%s\n' '{"mcpServers":{"fixture_allowed":{"command":"/usr/bin/true"},"fixture_foreign":{"command":"/sdd-fixture-missing","args":["private fixture argument"]}}}' > "$SDD_MCP_TEST_CATALOG"
run codex "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "invalid executable names the server" grep -Fq "MCP server 'fixture_foreign': an authorized MCP command is not executable" "$SDD_MCP_TEST_WORLD/run.log"
require "invalid executable hides operator arguments" test "$(grep -cF 'private fixture argument' "$SDD_MCP_TEST_WORLD/run.log" || true)" = 0
require "invalid executable spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world claude-invalid-env fixture_allowed
printf '%s\n' '{"mcpServers":{"fixture_allowed":{"command":"/usr/bin/true","env_vars":["KEY=value"]}}}' > "$SDD_MCP_TEST_CATALOG"
run claude "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "literal environment assignment is refused" grep -Fq "MCP server 'fixture_allowed': env_vars must list distinct environment variable names" "$SDD_MCP_TEST_WORLD/run.log"
require "literal environment assignment spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world codex-missing-env fixture_allowed
unset SDD_TEST_MCP_MISSING
printf '%s\n' '{"mcpServers":{"fixture_allowed":{"command":"/usr/bin/true","env_vars":["SDD_TEST_MCP_MISSING"]}}}' > "$SDD_MCP_TEST_CATALOG"
run codex "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "missing environment variable names the server" grep -Fq "MCP server 'fixture_allowed': a variable named in env_vars is not exported" "$SDD_MCP_TEST_WORLD/run.log"
require "missing environment variable spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world dry-run fixture_allowed
run claude "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --dry-run
require "dry run projects with the selected name" test "$run_rc" -eq 0
require "dry run opens zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"
require "dry run never prints the private argument" test "$(grep -cF 'fixture argument with' "$SDD_MCP_TEST_WORLD/run.log" || true)" = 0

world symlink fixture_allowed
cp "$SDD_MCP_TEST_CATALOG" "$SDD_MCP_TEST_WORLD/target/operator-copy.json"
ln -s "$SDD_MCP_TEST_WORLD/target/operator-copy.json" "$SDD_MCP_TEST_WORLD/alias.json"
run claude "$SDD_MCP_TEST_WORLD/alias.json" run "$MISSION" --phase EXEC --max-phases 1
require "catalog symlink into target is refused" grep -Fq 'regular file outside the target checkout' "$SDD_MCP_TEST_WORLD/run.log"
require "catalog refusal spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world http fixture_allowed
printf '%s\n' '{"mcpServers":{"fixture_allowed":{"type":"http","url":"http://127.0.0.1/"}}}' > "$SDD_MCP_TEST_CATALOG"
run claude "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "HTTP definition refuses the phase" grep -Fq 'needs an STDIO command' "$SDD_MCP_TEST_WORLD/run.log"
require "HTTP refusal spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

for engine in claude codex; do
  world "$engine-retry" fixture_allowed
  run "$engine" "$SDD_MCP_TEST_CATALOG" retry "$MISSION"
  require "explicit retry gets fresh selection" grep -Fxq fixture_allowed:pong "$SDD_MCP_TEST_WORLD/answers"

  world "$engine-resumed" fixture_allowed
  : > "$SDD_MCP_TEST_WORLD/withdraw"
  run "$engine" "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC
  require "resume refuses withdrawn catalog" grep -Fq 'operator catalog or an executable could not be read' "$SDD_MCP_TEST_WORLD/run.log"
  require "resume spends no second session after withdrawal" test "$(grep -c . "$SDD_MCP_TEST_WORLD/launched" 2>/dev/null || true)" = 1
done

world codex-leak fixture_allowed
: > "$SDD_MCP_TEST_WORLD/leak"
run codex "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "unexpected Codex calls stop the runner" test "$run_rc" -eq 3
require "the Codex runner counts the unexpected call only once" jq -se '
  any(.[]; .event == "session" and .mcp_seen == 1)
  and any(.[]; .kind == "hat-crossed")
' "$SDD_STATE_DIR/autonomy-log.jsonl" >/dev/null
world duplicate fixture_allowed
printf '%s\n' '{"mcpServers":{"fixture_allowed":{},"fixture_allowed":{"command":"/usr/bin/true"}}}' > "$SDD_MCP_TEST_CATALOG"
run claude "$SDD_MCP_TEST_CATALOG" run "$MISSION" --phase EXEC --max-phases 1
require "duplicate definition refuses the phase" grep -Fq 'duplicate key' "$SDD_MCP_TEST_WORLD/run.log"
require "duplicate authorization spends zero sessions" test ! -e "$SDD_MCP_TEST_WORLD/launched"

world close ""
sed -i 's/^mcp: .*$/mcp: "fixture_allowed"/' "$KIT/agents/sdd-ticket.md"
sed -i 's/^JIRA_ENABLED=false$/JIRA_ENABLED=true/' "$SDD_MCP_TEST_WORLD/target/.sdd/config.sh"
printf '%s\n' '---' 'fase: TICKET' 'issue: FIXTURE-1' '---' '# Ticket' \
  > "$SDD_MCP_TEST_WORLD/target/docs/handoffs/$MISSION/10-ticket.md"
cat > "$FIX/path/acli" <<'STUB'
#!/usr/bin/env bash
printf '[]\n'
STUB
cat > "$FIX/path/gh" <<'STUB'
#!/usr/bin/env bash
[ "$*" = "auth status" ]
STUB
chmod +x "$FIX/path/acli" "$FIX/path/gh"
run claude "$SDD_MCP_TEST_CATALOG" close "$MISSION"
require "close opens with the ticket hat's MCP selection" grep -Fxq fixture_allowed:pong "$SDD_MCP_TEST_WORLD/answers"
require "close preserves the independent ticket verdict" grep -Fq 'FIXTURE-1 is still open' "$SDD_MCP_TEST_WORLD/run.log"
require "close cleans its projection" projection_clean

export CLAUDE_CODE_EFFORT_LEVEL=fixture
printf '%s\n' '{"mcpServers":{"fixture_allowed":{"command":"/usr/bin/true","env_vars":["CLAUDE_CODE_EFFORT_LEVEL"]}}}' > "$SDD_MCP_TEST_CATALOG"
run claude "$SDD_MCP_TEST_CATALOG" close "$MISSION"
unset CLAUDE_CODE_EFFORT_LEVEL
require "close rejects its reserved variables before launch" grep -Fq 'a name reserved by the phase launcher' "$SDD_MCP_TEST_WORLD/run.log"
require "close reservation buys no additional session" test "$(grep -c . "$SDD_MCP_TEST_WORLD/launched")" = 1

[ "$fails" -eq 0 ] || exit 1
printf '  ok    hat MCP authorization matrix\n'
