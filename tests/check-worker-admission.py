#!/usr/bin/env python3
"""Check worker launch admission and the public Claude runner with local processes."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(sys.argv[1]).resolve()
MISSION = "20260101-fixture"
ASK = "ask run needs pr, effective assisted — unsigned"
DIGEST = "0123456789ab"
SUCCESS_BUDGET = "campaign US$ 0.00 of 100.00 — 1 mission(s); mission cap US$"


def bash(path, script, env):
    return subprocess.run(["bash", "-c", script], cwd=path, env=env, text=True,
                          capture_output=True, timeout=20)


def launch_cases(box, env):
    command = (ROOT / "commands/sdd-worker.md").read_text()
    block = command.split("### `run`\n", 1)[1].split("```bash\n", 1)[1].split("\n```", 1)[0]
    marker = box / "trace"
    config = box / ".sdd/config.sh"
    config.parent.mkdir()
    config.write_text("PROJECT_NAME=fixture\nPHASE_ENGINE=claude\n")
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
grant_digest=previous
export -n cap
sdd-worker() {
  [ "${2:-}" = "$campaign_dir" ] && [ -f "$FIXTURE_TRACE" ] || return 92
  printf '%s\n' "$1" >> "$FIXTURE_TRACE"
  case "$*" in
    "budget $campaign_dir") printf '%s\n' "$FIXTURE_BUDGET"; return "$FIXTURE_BUDGET_RC" ;;
    "next $campaign_dir") printf '%s\n' "$FIXTURE_NEXT"; return "$FIXTURE_NEXT_RC" ;;
    "run-grant $campaign_dir --mission $mission_dir")
      [ "${SDD_EXPECTED_PHASE_ENGINE:-}" = claude ] || return 94
      printf '%s\n' "$FIXTURE_GRANT"; return "$FIXTURE_GRANT_RC" ;;
    "allows $campaign_dir run --mission $mission_dir") printf '%s\n' "$FIXTURE_ASK_AFTER"; return "$FIXTURE_ASK_AFTER_RC" ;;
    *) return 92 ;;
  esac
}
'''
    shim = box / "sdd"
    shim.write_text(r'''#!/usr/bin/env bash
case "$*" in
  preflight)
    [ -z "${SDD_DELEGATED_RUN_GRANT:-}${SDD_DELEGATED_CAMPAIGN_DIR:-}" ] || exit 93
    printf '%s\n' preflight > "$FIXTURE_TRACE"
    [ "${SDD_EXPECTED_PHASE_ENGINE:-}" = claude ] || { printf '%s\n' 'missing preflight engine witness' >&2; exit 94; } ;;
  'run 20260101-fixture')
    [ "${SDD_EXPECTED_PHASE_ENGINE:-}" = claude ] || exit 94
    printf 'run|%s|%s|%s|%s\n' "$BUDGET_MISSION_USD" "$SDD_DELEGATED_MISSION_CAP_USD" \
      "$SDD_DELEGATED_RUN_GRANT" "$SDD_DELEGATED_CAMPAIGN_DIR" >> "$FIXTURE_TRACE" ;;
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
        ("ask-changed-after-budget", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK, 1, ASK,
         "", "Assisted run consent changed"),
        ("ask-status-changed", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK, 1, ASK,
         "", "Assisted run consent changed"),
        ("changed-ask", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK.replace("unsigned", "expired"), 1,
         ASK, "", "expired"),
        ("changed-assisted-cap", f"{SUCCESS_BUDGET} 40", 0, selection, 0, ASK, 1, ASK, "", "Assisted mission cap changed"),
        ("assisted-budget-noise", "junk; mission cap US$ 60", 0, selection, 0, ASK, 1,
         ASK, "", "Unreadable mission cap"),
        ("assisted-budget-stop", f"{SUCCESS_BUDGET} 60", 7, selection, 0, ASK, 1, ASK, "", "mission cap US$ 60"),
        ("invalid-request", f"{SUCCESS_BUDGET} 60", 0, selection, 0, ASK, 2, ASK, "", "unsigned"),
        ("unknown-ask", f"{SUCCESS_BUDGET} 60", 0, selection, 0, "no result", 1, "no result", "", "no result"),
    )
    failures = []
    for name, budget, budget_rc, next_, next_rc, allow, allow_rc, consent, cap, why in cases:
        (box / "run.log").unlink(missing_ok=True)
        assisted = allow_rc == 1 and allow == consent and allow.startswith("ask run needs ")
        good_budget = budget.startswith(("campaign US$", "campaign known US$"))
        grant, grant_rc = allow, allow_rc
        if not allow_rc:
            amount = budget.splitlines()[0].split()[-1]
            grant, grant_rc = (f"{amount} {DIGEST}" if good_budget else budget), budget_rc
        same_cap = budget.splitlines()[0].endswith("mission cap US$ 60") and good_budget
        ask_after = ASK.replace("unsigned", "expired") if name == "ask-changed-after-budget" else allow
        result = bash(box, script + block + '\nwait "$!"', dict(
            env, PATH=f"{box}:{env['PATH']}", FIXTURE_TRACE=str(marker), FIXTURE_CONSENT=consent,
            SDD_DELEGATED_RUN_GRANT="old proof", SDD_DELEGATED_CAMPAIGN_DIR="old campaign",
            FIXTURE_BUDGET=budget, FIXTURE_BUDGET_RC=str(budget_rc), FIXTURE_NEXT=next_,
            FIXTURE_NEXT_RC=str(next_rc), FIXTURE_GRANT=grant, FIXTURE_GRANT_RC=str(grant_rc), FIXTURE_ASK_AFTER=ask_after,
            FIXTURE_ASK_AFTER_RC="0" if name == "ask-status-changed" else str(grant_rc)))
        calls = marker.read_text().splitlines()
        expected = ["preflight", "next"]
        if next_rc == 0 and next_ == selection:
            expected.append("run-grant")
            if assisted:
                expected.append("budget")
                if same_cap and budget_rc == 0:
                    expected.append("allows")
        if cap:
            proof = "" if assisted else DIGEST
            expected.append(f"run|{cap}|{cap}|{proof}|{box / 'campaign'}")
        expected_rc = 0 if cap else (next_rc or (budget_rc if assisted else grant_rc) or 1)
        if (calls != expected or result.returncode != expected_rc
                or (why and why not in result.stderr)
                or len(result.stdout.splitlines()) != bool(cap)
                or (box / "run.log").exists() != bool(cap)):
            failures.append(f"{name}: rc={result.returncode}, calls={calls}, stderr={result.stderr!r}")

    subprocess.run(["git", "init", "-q"], cwd=box, env=env, check=True, timeout=10)
    result = subprocess.run([str(ROOT / "bin/sdd"), "preflight"], cwd=box,
                            env=dict(env, PHASE_ENGINE="codex", SDD_EXPECTED_PHASE_ENGINE="codex"),
                            capture_output=True, text=True, timeout=10)
    if result.returncode != 1 or "selects PHASE_ENGINE=claude but the launch requires codex" not in result.stderr:
        failures.append(f"preflight engine: rc={result.returncode}, stderr={result.stderr!r}")
    return failures


def runner_cases(box, env, runner):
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
            result = subprocess.run([str(runner), verb, MISSION, *extra], cwd=repo,
                                    env=case_env, text=True, capture_output=True, timeout=20)
            calls = marker.read_text().splitlines()
            sessions = [line for line in calls if line.startswith("claude|")]
            # QA retry still fails its gate after opening a session that writes no artifacts.
            expected_rc = 3 if verb == "retry" and cap else rc
            if (calls[:1] != ["gate"] or sessions != ([f"claude|{cap}"] if cap else [])
                    or result.returncode != expected_rc or why not in result.stdout + result.stderr):
                failures.append(f"{verb}/{name}: rc={result.returncode}, calls={calls}, "
                                f"output={(result.stdout + result.stderr)[-1800:]}")
    cfg.write_text(initial)
    marker.write_text("")
    result = subprocess.run([str(runner), "run", MISSION, "--max-phases", "2"], cwd=repo,
                            env=dict(env, FIXTURE_EDIT="inline"), text=True, capture_output=True, timeout=20)
    if (marker.read_text().splitlines() != ["gate", "claude|60"] or result.returncode != 1
            or "60" in result.stdout.splitlines() or "could not be loaded" not in result.stderr):
        failures.append(f"inline: rc={result.returncode}, calls={marker.read_text()!r}, "
                        f"output={(result.stdout + result.stderr)[-1600:]}")
    return failures


def grant_cases(box, env, runner):
    repo = box / "repo"
    common = runner.resolve().parent.parent / ".git"
    head = subprocess.check_output(["git", "--git-dir", str(common), "rev-parse", "HEAD"],
                                   env=env, text=True, timeout=15).strip()
    pin = Path(env["HOME"]) / ".cache/sdd/kits" / hashlib.sha256(os.fsencode(common)).hexdigest() / head
    campaign = repo / "docs/campaigns/grant"
    mission = repo / "docs/handoffs" / MISSION
    mission.mkdir(parents=True)
    campaign.mkdir(parents=True)
    (repo / ".sdd").mkdir()
    (repo / ".claude/agents").mkdir(parents=True)
    shutil.copy(ROOT / "agents/sdd-qa.md", repo / ".claude/agents")
    cfg = repo / ".sdd/config.sh"
    initial = ("PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nTEST_CMD='bash fixture-test.sh'\n"
               "ON_ESCALATION_CMD=: \nBUDGET_MISSION_USD=60\n")
    cfg.write_text(initial)
    delegation = campaign / "delegation.md"
    campaign_file = campaign / "campaign.md"
    campaign_file.write_text(
        "---\ncampaign: grant\nharness: claude\nexec_model: opus\n---\n\n## Lotes\n\n"
        "| Lot | Title | Ceiling | Items |\n|---|---|---|---|\n| L1 | Fixture | - | 1 |\n")
    unsigned = ("---\ncampaign: grant\nlevel: pr\nlots: all\nexpires: 2099-06-01 00:00\n"
                "budget_mission_usd: 60\nbudget_campaign_usd: 100\nsigned:\n---\n")
    (mission / "00-missao.md").write_text(
        f"---\nmissao: {MISSION}\nbranch: mission\naprovacao: auto\ncampaign: grant\nlot: L1\n---\n")
    (mission / "01-plano.md").touch()
    (mission / "20-handoff-exec.md").write_text("# EXEC\n\n## TL;DR\n\nFixture.\n")
    (repo / ".gitignore").write_text(".sdd/logs/\n")
    (repo / "fixture-test.sh").write_text(
        'printf "gate\\n" >> "$FIXTURE_TRACE"\n'
        'printf "BUDGET_MISSION_USD=40\\n" >> .sdd/config.sh\n'
        'if [ "$FIXTURE_RENEW" = yes ]; then cp "$FIXTURE_GRANT" "$FIXTURE_DELEGATION"; fi\n')
    marker = box / "trace"
    (box / "claude").write_text(
        '#!/usr/bin/env bash\ncat >/dev/null\n'
        '[ -z "${SDD_DELEGATED_RUN_GRANT:-}${SDD_DELEGATED_CAMPAIGN_DIR:-}" ] || exit 98\n'
        '[[ " $* " == *" Read(/$FIXTURE_PIN/templates/**) "* ]] || exit 98\n'
        'python3 -I -S "$FIXTURE_PIN/bin/sdd-coordination.py" check "$PWD" "$PWD/.git" checkout || exit 98\n'
        'printf "claude|%s\\n" "$BUDGET_MISSION_USD" >> "$FIXTURE_TRACE"\n'
        """printf '%s\\n' '{"type":"result","subtype":"success","is_error":false,"total_cost_usd":0,"num_turns":1}'\n""")
    (box / "claude").chmod(0o755)
    (box / "gh").write_text("#!/usr/bin/env bash\nexit 97\n")
    (box / "gh").chmod(0o755)
    env = dict(env, PATH=f"{box}:{env['PATH']}", SDD_STATE_DIR=str(box / "state"),
               FIXTURE_PIN=str(pin),
               FIXTURE_TRACE=str(marker), PHASE_ENGINE="claude", BUDGET_MISSION_USD="60",
               SDD_DELEGATED_MISSION_CAP_USD="60", SDD_DELEGATED_CAMPAIGN_DIR=str(campaign),
               FIXTURE_DELEGATION=str(delegation), FIXTURE_GRANT=str(box / "renewal"))

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=repo, env=env, text=True).strip()

    def worker(*args, **extra):
        return subprocess.run([str(ROOT / "bin/sdd-worker"), *args], cwd=repo,
                              env=dict(env, **extra), input="y\n", text=True, capture_output=True, timeout=20)

    def sign(terms):
        delegation.write_text(terms)
        result = worker("delegate", str(campaign))
        if result.returncode:
            raise AssertionError(result.stdout + result.stderr)
        signed = delegation.read_text()
        digest = next(line.split()[-1] for line in signed.splitlines() if line.startswith("signed:"))
        return signed, digest

    git("init", "-qb", "mission")
    git("config", "user.email", "fixture@example.com")
    git("config", "user.name", "Fixture")
    old, digest = sign(unsigned)
    renewed, renewed_digest = sign(unsigned.replace("budget_campaign_usd: 100", "budget_campaign_usd: 110"))
    (box / "renewal").write_text(renewed)
    delegation.write_text(old)
    git("add", ".")
    git("commit", "-qm", "Create grant fixture")
    (mission / "checkpoint.md").write_text("| ID | Incremento | Check | Status | Commit |\n"
                                           "|---|---|---|---|---|\n"
                                           f"| I1 | Fixture | true | done | {git('rev-parse', 'HEAD')} |\n")
    git("add", ".")
    git("commit", "-qm", "Close the previous increment")

    failures = []
    for terms, proof in ((old, digest), (renewed, renewed_digest)):
        delegation.write_text(terms)
        result = worker("run-grant", str(campaign), "--mission", str(mission))
        if (result.returncode, result.stdout.strip(), result.stderr) != (0, f"60 {proof}", ""):
            failures.append(f"grant: rc={result.returncode}, output={result.stdout + result.stderr!r}")

    def check_grant(expected_rc, expected_text, *args, **extra):
        result = worker("run-grant", str(campaign), "--mission", str(mission), *args, **extra)
        if expected_rc:
            good = result.returncode == expected_rc and expected_text in result.stdout + result.stderr
        else:
            good = (result.returncode, result.stdout.strip(), result.stderr) == (0, expected_text, "")
        if not good:
            failures.append(f"grant probe: rc={result.returncode}, output={result.stdout + result.stderr!r}")

    _, lower_digest = sign(unsigned.replace("budget_mission_usd: 60", "budget_mission_usd: 50"))
    cfg.write_text(initial.replace("=60", "=40"))
    check_grant(0, f"50 {lower_digest}")
    delegation.write_text(old)
    cfg.write_text(initial)
    check_grant(0, f"60 {digest}", SDD_EXPECTED_PHASE_ENGINE="claude")
    check_grant(1, "signed campaign harness claude does not match the selected engine codex",
                SDD_EXPECTED_PHASE_ENGINE="codex")
    check_grant(2, "cap and digest from the signed run grant", "extra")
    result = worker("allows", str(campaign), "run", "--mission", str(mission))
    if (result.returncode, result.stdout.strip(), result.stderr) != (0, "allowed run at pr", ""):
        failures.append(f"ordinary allows: rc={result.returncode}, output={result.stdout + result.stderr!r}")
    cfg.write_text(initial.replace("=60", "=80"))
    check_grant(1, "over the signed budget_mission_usd: 60")
    cfg.write_text(
        'if [ "$BUDGET_MISSION_USD" = 60 ]; then cp "$FIXTURE_GRANT" "$FIXTURE_DELEGATION"; fi\n' + initial)
    check_grant(1, "delegation changed", BUDGET_MISSION_USD="42")
    delegation.write_text(old)
    draft = box / "draft"
    draft.write_text(old.replace("budget_campaign_usd: 100", "budget_campaign_usd: 105"))
    check_grant(1, "delegation changed", BUDGET_MISSION_USD="42", FIXTURE_GRANT=str(draft))
    delegation.write_text(old)
    (box / "original").write_text(old)
    cfg.write_text(
        'if [ "$BUDGET_MISSION_USD" = 60 ]; then cp "$FIXTURE_ORIGINAL" "$FIXTURE_DELEGATION"; '
        'else : > "$FIXTURE_DELEGATION"; fi\n' + initial)
    check_grant(0, f"60 {digest}", BUDGET_MISSION_USD="42", FIXTURE_ORIGINAL=str(box / "original"))

    real_date = shutil.which("date", path=env["PATH"])
    clock = box / "date"
    clock.write_text("""#!/usr/bin/env bash
if [ "$*" = '+%Y-%m-%d %H:%M' ] && [ -f "$FIXTURE_BUDGET_READ" ]; then
  if [ "$FIXTURE_ROTATE" = yes ]; then
    cp "$FIXTURE_GRANT" "$FIXTURE_DELEGATION"
  else
    printf '%s\\n' '2099-06-01 00:00'
    exit 0
  fi
fi
exec "$FIXTURE_REAL_DATE" "$@"
""")
    clock.chmod(0o755)
    budget_read = box / "budget-read"
    cfg.write_text('if [ "$BUDGET_MISSION_USD" = 60 ]; then : > "$FIXTURE_BUDGET_READ"; fi\n' + initial)
    for rotate, why in (("no", "delegation expired"), ("yes", "delegation changed")):
        budget_read.unlink(missing_ok=True)
        check_grant(1, why, BUDGET_MISSION_USD="42", FIXTURE_ROTATE=rotate,
                    FIXTURE_REAL_DATE=real_date, FIXTURE_BUDGET_READ=str(budget_read))
    clock.unlink()

    for verb in ("run", "retry"):
        for label, renewal, signed_cap in (("reduced", "no", "60"), ("renewed", "yes", "60"),
                                           ("wrong cap", "no", "70"), ("missing cap", "no", "")):
            cfg.write_text(initial)
            delegation.write_text(old)
            marker.write_text("")
            shutil.rmtree(repo / ".sdd/logs", ignore_errors=True)
            extra = ["--max-phases", "1"] if verb == "run" else []
            result = subprocess.run(
                [str(runner), verb, MISSION, *extra], cwd=repo,
                env=dict(env, FIXTURE_RENEW=renewal, SDD_DELEGATED_RUN_GRANT=digest,
                         SDD_DELEGATED_MISSION_CAP_USD=signed_cap),
                text=True, capture_output=True, timeout=20)
            calls = marker.read_text().splitlines()
            if renewal == "yes":
                good = (calls == ["gate"] and result.returncode == 1
                        and "delegation changed" in result.stderr
                        and "worker did not authorize this delegated Claude session" in result.stderr)
            elif signed_cap != "60":
                good = (calls == ["gate"] and result.returncode == 1
                        and "cap does not match its run grant" in result.stderr)
            else:
                sessions = [line for line in calls if line.startswith("claude|")]
                good = (calls[:2] == ["gate", "claude|40"] and sessions == ["claude|40"]
                        and result.returncode == (0 if verb == "run" else 3))
            if not good:
                failures.append(f"{verb}/{label}: rc={result.returncode}, calls={calls}, "
                                f"output={(result.stdout + result.stderr)[-1600:]}")

    cfg.write_text(initial)
    campaign_file.write_text(campaign_file.read_text().replace("harness: claude", "harness: codex")
                             .replace("exec_model: opus", "exec_model: gpt-6.2-sol"))
    _, codex_digest = sign(unsigned.replace("level: pr", "level: plan")
                           .replace("signed:", "allow_unknown_cost: true\nsigned:"))
    plan = worker("codex-plan", str(campaign), "--lot", "L1")
    if plan.returncode or plan.stdout or "mission cap US$ 60" not in plan.stderr:
        failures.append(f"Codex plan: rc={plan.returncode}, output={plan.stdout + plan.stderr!r}")
    for proof, cap, rc, why in ((codex_digest, "60", 0, ""), (digest, "60", 1, "delegation changed"),
                                (codex_digest, "40", 1, "the runner would use 40")):
        result = worker("codex-run", "--mission", str(mission), "--phase", "EXEC", "--model", "gpt-6.2-sol",
                        SDD_EXPECTED_RUN_GRANT=proof, SDD_CODEX_RUN_CAP=cap)
        if result.returncode != rc or result.stdout or why not in result.stderr:
            failures.append(f"Codex grant: rc={result.returncode}, output={result.stdout + result.stderr!r}")
    return failures


with tempfile.TemporaryDirectory(prefix="sdd-admission-") as tmp:
    box = Path(tmp)
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "SDD_", "BUDGET_"))}
    env.update(SDD_STATE_DIR=str(box / "state"), SDD_PHASE_PROGRESS="off", HOME=str(box / "home"))
    (box / "launch").mkdir()
    (box / "runner").mkdir()
    mode = sys.argv[2:]
    failures = []
    kit = box / "kit"
    for directory in ("bin", "agents", "templates", "config"):
        shutil.copytree(ROOT / directory, kit / directory)
    for args in (("init", "-qb", "main"), ("add", "--all"),
                 ("-c", "user.email=fixture@example.com", "-c", "user.name=Fixture",
                  "commit", "-qm", "Kit fixture")):
        subprocess.run(["git", *args], cwd=kit, env=env, check=True, timeout=15)
    runner = kit / "bin/sdd"
    if mode not in (["runner"], ["grant"]):
        failures.extend(launch_cases(box / "launch", env))
    if mode not in (["launch"], ["grant"]):
        failures.extend(runner_cases(box / "runner", env, runner))
    if mode == ["grant"]:
        failures.extend(grant_cases(box / "runner", env, runner))
    if failures:
        sys.exit("\n".join(failures))
