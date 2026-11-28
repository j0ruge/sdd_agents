#!/usr/bin/env python3
"""Check worker launch admission and the public Claude runner with local processes."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(sys.argv[1]).resolve()
MISSION = "20260101-fixture"
ASK = "ask run needs pr, effective assisted — unsigned"
SUCCESS_BUDGET = "campaign US$ 0.00 of 100.00 — 1 mission(s); mission cap US$"


def bash(path, script, env):
    return subprocess.run(["bash", "-c", script], cwd=path, env=env, text=True,
                          capture_output=True, timeout=20)


def launch_cases(box, env):
    command = (ROOT / "commands/sdd-worker.md").read_text()
    block = command.split("### `run`\n", 1)[1].split("```bash\n", 1)[1].split("\n```", 1)[0]
    marker = box / "trace"
    # Answers become available only after the simulated preflight.
    script = r'''
trap 'wait' EXIT
cap=60
lot=L1
engine=claude
campaign_dir="$PWD/campaign"
worktree="$PWD"
mission=20260101-fixture
mission_dir="$PWD/docs/handoffs/$mission"
log="$PWD/run.log"
approved_run_ask="$FIXTURE_CONSENT"
export -n cap
sdd-worker() {
  [ "${2:-}" = "$campaign_dir" ] && [ -f "$FIXTURE_TRACE" ] || return 92
  printf '%s\n' "$1" >> "$FIXTURE_TRACE"
  case "$*" in
    "budget $campaign_dir") printf '%s\n' "$FIXTURE_BUDGET"; return "$FIXTURE_BUDGET_RC" ;;
    "next $campaign_dir") printf '%s\n' "$FIXTURE_NEXT"; return "$FIXTURE_NEXT_RC" ;;
    "allows $campaign_dir run --mission $mission_dir") printf '%s\n' "$FIXTURE_ALLOW"; return "$FIXTURE_ALLOW_RC" ;;
    *) return 92 ;;
  esac
}
'''
    shim = box / "sdd"
    shim.write_text(r'''#!/usr/bin/env bash
case "$*" in
  preflight) printf '%s\n' preflight > "$FIXTURE_TRACE" ;;
  'run 20260101-fixture')
    printf 'run|%s|%s\n' "$BUDGET_MISSION_USD" "$SDD_DELEGATED_MISSION_CAP_USD" >> "$FIXTURE_TRACE" ;;
  *) exit 92 ;;
esac
''')
    shim.chmod(0o755)
    selection = f"run L1 {MISSION} — approved\nahead plan L2"
    granted = "allowed run at pr"
    cases = (
        ("allowed", f"{SUCCESS_BUDGET} 60", 0, selection, 0, granted, 0, "", "60", ""),
        ("new-cap", f"{SUCCESS_BUDGET} 40", 0, selection, 0, granted, 0, "", "40", ""),
        ("known-cap", f"campaign known US$ 15.00 of 100.00 — 1 mission(s); mission cap US$ 30.50\nbilling — unknown",
         0, selection, 0, granted, 0, "", "30.50", ""),
        ("budget-stop", "no room — campaign ceiling", 1, selection, 0, granted, 0, "", "", "no room"),
        ("budget-unread", "missing cap", 0, selection, 0, granted, 0, "", "", "cap"),
        ("budget-noise", "junk; mission cap US$ 60", 0, selection, 0, granted, 0, "", "", "cap"),
        ("next-error", f"{SUCCESS_BUDGET} 60", 0, selection, 3, granted, 0, "", "", "approved"),
        ("changed-act", f"{SUCCESS_BUDGET} 60", 0, selection.replace("run", "review"), 0,
         granted, 0, "", "", "review L1"),
        ("changed-lot", f"{SUCCESS_BUDGET} 60", 0, selection.replace("L1", "L3"), 0,
         granted, 0, "", "", "run L3"),
        ("changed-mission", f"{SUCCESS_BUDGET} 60", 0, selection.replace(MISSION, MISSION + "-other"), 0,
         granted, 0, "", "", MISSION + "-other"),
        ("expiry", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK.replace("unsigned", "expired"), 1,
         "", "", "expired"),
        ("assisted", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK, 1, ASK, "60", ""),
        ("changed-ask", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK.replace("unsigned", "expired"), 1,
         ASK, "", "expired"),
        ("changed-assisted-cap", f"{SUCCESS_BUDGET} 40", 0, selection, 0, ASK, 1, ASK, "", "unsigned"),
        ("invalid-request", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK, 2, ASK, "", "unsigned"),
        ("unknown-ask", f"{SUCCESS_BUDGET} 60", 0, selection, 0, "no result", 1, "no result", "", "no result"),
    )
    failures = []
    for name, budget, budget_rc, next_, next_rc, allow, allow_rc, consent, cap, why in cases:
        (box / "run.log").unlink(missing_ok=True)
        result = bash(box, script + block + '\nwait "$!"', dict(
            env, PATH=f"{box}:{env['PATH']}", FIXTURE_TRACE=str(marker), FIXTURE_CONSENT=consent,
            FIXTURE_BUDGET=budget, FIXTURE_BUDGET_RC=str(budget_rc), FIXTURE_NEXT=next_,
            FIXTURE_NEXT_RC=str(next_rc), FIXTURE_ALLOW=allow, FIXTURE_ALLOW_RC=str(allow_rc)))
        calls = marker.read_text().splitlines()
        expected = ["preflight", "budget"]
        if budget_rc == 0 and budget.startswith(("campaign US$", "campaign known US$")):
            expected.append("next")
            if next_rc == 0 and next_ == selection:
                expected.append("allows")
        if cap:
            expected.append(f"run|{cap}|{cap}")
        expected_rc = 0 if cap else (budget_rc or next_rc or allow_rc or 1)
        if (calls != expected or result.returncode != expected_rc
                or (why and why not in result.stderr)
                or len(result.stdout.splitlines()) != bool(cap)
                or (box / "run.log").exists() != bool(cap)):
            failures.append(f"{name}: rc={result.returncode}, calls={calls}, stderr={result.stderr!r}")
    return failures


def runner_cases(box, env):
    repo = box / "repo"
    mission = repo / "docs/handoffs" / MISSION
    mission.mkdir(parents=True)
    for directory in (repo / ".sdd", repo / ".claude/agents"):
        directory.mkdir(parents=True)
    shutil.copy(ROOT / "agents/sdd-qa.md", repo / ".claude/agents")
    (repo / ".gitignore").write_text(".sdd/logs/\n")
    cfg = repo / ".sdd/config.sh"
    initial = "PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nTEST_CMD='bash fixture-test.sh'\nHAT_WRITES_EXTRA=sdd-qa:.sdd/config.sh\nBUDGET_MISSION_USD=60\n"
    cfg.write_text(initial)
    (mission / "00-missao.md").write_text(f"---\nmissao: {MISSION}\nbranch: mission\naprovacao: auto\n---\n")
    (mission / "01-plano.md").touch()
    (mission / "20-handoff-exec.md").write_text("# EXEC\n\n## TL;DR\n\nFixture.\n")
    (repo / "fixture-test.sh").write_text(r'''printf '%s\n' gate >> "$FIXTURE_TRACE"
case "$FIXTURE_EDIT" in
  missing) rm .sdd/config.sh ;;
  inline) : ;;
  *) printf '%s\n' "$FIXTURE_EDIT" >> .sdd/config.sh ;;
esac
''')
    marker = box / "trace"
    env = dict(env, PATH=f"{box}:{env['PATH']}", FIXTURE_TRACE=str(marker), PHASE_ENGINE="claude",
               BUDGET_MISSION_USD="60", SDD_DELEGATED_MISSION_CAP_USD="60")
    (box / "claude").write_text(r'''#!/usr/bin/env bash
cat >/dev/null
printf 'claude|%s\n' "$BUDGET_MISSION_USD" >> "$FIXTURE_TRACE"
if [ "$FIXTURE_EDIT" = inline ]; then
  printf '%s\n' 'return 17' >> .sdd/config.sh
fi
printf '{"type":"result","subtype":"success","is_error":false,"total_cost_usd":0,"num_turns":1}\n'
''')
    (box / "claude").chmod(0o755)
    (box / "gh").write_text("#!/usr/bin/env bash\nexit 97\n")
    (box / "gh").chmod(0o755)

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=repo, env=env, text=True).strip()

    git("init", "-qb", "mission")
    git("config", "user.email", "fixture@example.com")
    git("config", "user.name", "Fixture")
    git("add", ".")
    git("commit", "-qm", "Create the test mission")
    (mission / "checkpoint.md").write_text("| ID | Incremento | Check | Status | Commit |\n"
                                           "|---|---|---|---|---|\n"
                                           f"| I1 | Fixture | true | done | {git('rev-parse', 'HEAD')} |\n")
    git("add", ".")
    git("commit", "-qm", "Close the previous increment")
    cases = (
        ("standalone", "BUDGET_MISSION_USD=40", 0, "60", ""),
        ("valid", "BUDGET_MISSION_USD=40", 0, "40", ""),
        ("room-after-gate", "BUDGET_MISSION_USD=40", 0, "40", ""),
        ("raised", "BUDGET_MISSION_USD=100", 1, "", "outside the signed mission cap of 60"),
        ("zero", "BUDGET_MISSION_USD=0", 1, "", "outside the signed mission cap of 60"),
        ("spent", "BUDGET_MISSION_USD=30", 3, "", "US$ 30.00 spent against BUDGET_MISSION_USD=30"),
        ("missing", "missing", 1, "", "does not exist"),
        ("syntax", "broken=(", 1, "", "has a bash syntax error"),
        ("source", "return 17", 1, "", "could not be loaded"),
        ("source-mid-file", "false; BUDGET_MISSION_USD=40", 1, "", "could not be loaded"),
        ("source-no-cap", "exit 0", 1, "", "could not be loaded"),
        ("source-stdout", "echo config-output; BUDGET_MISSION_USD=40", 0, "40", ""),
        ("harness", "PHASE_ENGINE=codex", 1, "", "PHASE_ENGINE changed"),
    )
    failures = []
    for verb in ("run", "retry"):
        for name, edit, rc, cap, why in cases:
            cfg.write_text(initial.replace("=60", "=20") if name == "room-after-gate" else initial)
            marker.write_text("")
            logs = repo / ".sdd/logs" / MISSION
            shutil.rmtree(logs, ignore_errors=True)
            if name in {"spent", "room-after-gate"}:
                logs.mkdir(parents=True)
                (logs / "pipeline.log").write_text("cost_usd=30\n")
            extra = ["--max-phases", "1"] if verb == "run" else []
            case_env = dict(env, FIXTURE_EDIT=edit)
            if name == "standalone":
                del case_env["SDD_DELEGATED_MISSION_CAP_USD"]
            result = subprocess.run([str(ROOT / "bin/sdd"), verb, MISSION, *extra], cwd=repo,
                                    env=case_env, text=True, capture_output=True, timeout=20)
            calls = marker.read_text().splitlines()
            sessions = [line for line in calls if line.startswith("claude|")]
            # QA retry still fails its gate after opening a session that writes no artifacts.
            expected_rc = 3 if verb == "retry" and cap else rc
            if ("gate" not in calls or sessions != ([f"claude|{cap}"] if cap else [])
                    or result.returncode != expected_rc or why not in result.stdout + result.stderr):
                failures.append(f"{verb}/{name}: rc={result.returncode}, calls={calls}, "
                                f"output={(result.stdout + result.stderr)[-1800:]}")
    cfg.write_text(initial)
    marker.write_text("")
    result = subprocess.run([str(ROOT / "bin/sdd"), "run", MISSION, "--max-phases", "2"], cwd=repo,
                            env=dict(env, FIXTURE_EDIT="inline"), text=True, capture_output=True, timeout=20)
    if (marker.read_text().splitlines() != ["gate", "claude|60"] or result.returncode != 1
            or "60" in result.stdout.splitlines() or "could not be loaded" not in result.stderr):
        failures.append(f"inline: rc={result.returncode}, calls={marker.read_text()!r}, "
                        f"output={(result.stdout + result.stderr)[-1600:]}")
    return failures


with tempfile.TemporaryDirectory(prefix="sdd-admission-") as tmp:
    box = Path(tmp)
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "SDD_", "BUDGET_"))}
    env.update(SDD_STATE_DIR=str(box / "state"), SDD_PHASE_PROGRESS="off", HOME=str(box / "home"))
    (box / "launch").mkdir()
    (box / "runner").mkdir()
    mode = sys.argv[2:]
    failures = []
    if mode != ["runner"]:
        failures.extend(launch_cases(box / "launch", env))
    if mode != ["launch"]:
        failures.extend(runner_cases(box / "runner", env))
    if failures:
        sys.exit("\n".join(failures))
