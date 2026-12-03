#!/usr/bin/env python3
"""Exercise campaign ownership with real processes and a local model and pager."""
import errno
import json
import os
from pathlib import Path
import re
import select
import shutil
import signal
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
WORKER = ROOT / "bin/sdd-worker"
RUNNER = ROOT / "bin/sdd"
MISSION = "20261201-fixture"
SLUG = "20261201-headless"
PAGER_FIELDS = ("SDD_PROJECT", "SDD_MISSION", "SDD_PHASE", "SDD_REASON", "SDD_GATE_WHY")


def wait_for(probe, label, timeout=10):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        outcome = probe()
        if outcome:
            return outcome
        time.sleep(0.03)
    raise AssertionError(f"timed out waiting for {label}")


def require_headless():
    assert not os.isatty(0) and os.read(0, 1) == b""
    assert "DISPLAY" not in os.environ and "WAYLAND_DISPLAY" not in os.environ
    try:
        tty = os.open("/dev/tty", os.O_RDWR)
    except OSError as error:
        assert error.errno == errno.ENXIO, error
    else:
        os.close(tty)
        raise AssertionError("the process still has a controlling terminal")


def call(*args, check=True, **kwargs):
    return subprocess.run(args, check=check, text=True, capture_output=True, timeout=15, **kwargs)


def external(which, args):
    box = Path(os.environ["HEADLESS_FIXTURE"])
    campaign = box / "repo/docs/campaigns" / SLUG
    if which == "fixture-runner":
        (box / "runner-ready").touch()
        wait_for((box / "runner-release").exists, "runner release", 30)
        return
    require_headless()
    if which == "fixture-pager":
        payload = {key: os.environ[key] for key in PAGER_FIELDS}
        with (box / "mailbox").open("a") as output:
            output.write(json.dumps(payload) + "\n")
        if (box / "fail-delivery").exists():
            sys.exit(42)
        return

    assert Path.cwd() == box / "repo"
    prompt = args[-1]
    assert "exec" in args and str(campaign) in prompt and "commands/sdd-worker.md" in prompt, args
    assert (Path.cwd() / "commands/sdd-worker.md").is_file()
    assert args[args.index("--model") + 1] == "fixture-model"
    level = call(WORKER, "level", campaign).stdout
    budget = call(WORKER, "budget", campaign).stdout
    next_act = call(WORKER, "next", campaign).stdout
    assert level.startswith("level full"), level
    assert budget.startswith("campaign US$ 0.00 of 10.00"), budget
    assert next_act.startswith("run L1 " + MISSION), next_act
    mission = box / "mission-worktree/docs/handoffs" / MISSION
    allowed = call(WORKER, "allows", campaign, "pr", "--mission", mission).stdout
    assert allowed.startswith("allowed pr at full"), allowed

    launches = box / "sessions"
    turn = len(launches.read_text().splitlines()) + 1 if launches.exists() else 1
    with launches.open("a") as output:
        output.write(f"{os.getpid()}\n")
    if turn == 1:
        wait_for((box / "launcher-exited").exists, "launcher exit")
        (box / "after-launcher").touch()
        signal.signal(signal.SIGTERM, lambda *_: (box / "handled-term").touch())
        (box / "waiting-for-term").touch()
        wait_for((box / "handled-term").exists, "TERM")
        return
    if turn == 2:
        # This file represents an effect whose receipt outlives the model that made it.
        with (box / "effect").open("x") as output:
            output.write("fixture publication 17\n")
        wait_for(lambda: False, "SIGKILL")
        return

    runner = box / "mission-worktree"
    status = call(RUNNER, "status", MISSION, "--no-gates", cwd=runner).stdout
    assert f"CHECKOUT-OWNER checkout={runner}" in status and f"mission={MISSION}" in status, status
    (box / "following-owner").write_text(status)
    wait_for((box / "runner-ended").exists, "runner result")
    status = call(RUNNER, "status", MISSION, "--no-gates", cwd=runner).stdout
    assert "CHECKOUT-OWNER " not in status, status
    effect = (box / "effect").read_text().strip()
    instant = call("date", "+%Y-%m-%d %H:%M").stdout.strip()
    with (campaign / "journal.md").open("a") as output:
        output.write(f"- {instant} · L1 · pr · reconciled {effect}\n")


def lifecycle(box):
    local_git = call("git", "rev-parse", "--local-env-vars").stdout.splitlines()
    assert "GIT_DIR" in local_git
    env = {key: value for key, value in os.environ.items()
           if key not in {*local_git, "BASH_ENV", "ENV", "SDD_COORDINATION_ID", "DISPLAY", "WAYLAND_DISPLAY"}
           and not key.startswith("BASH_FUNC_")}
    stubs = box / "stubs"
    stubs.mkdir()
    env.update(PATH=f"{stubs}:/usr/bin:/bin", HEADLESS_FIXTURE=str(box),
               SDD_STATE_DIR=str(box / "state"), GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")
    for name, mode in (("codex", "fixture-session"), ("pager", "fixture-pager")):
        script = stubs / name
        script.write_text(f'#!/bin/sh\nexec /usr/bin/python3 "$HEADLESS_SENSOR" {mode} "$@"\n')
        script.chmod(0o700)
    env["HEADLESS_SENSOR"] = str(Path(__file__).resolve())
    gh = stubs / "gh"
    gh.write_text('#!/bin/sh\n[ "$1 $2" = "pr list" ] || exit 97\nprintf "[]\\n"\n')
    gh.chmod(0o700)
    for name in ("claude", "acli", "jira", "curl", "wget"):
        stub = stubs / name
        stub.write_text("#!/bin/sh\nexit 97\n")
        stub.chmod(0o700)

    repo = box / "repo"
    campaign = repo / "docs/campaigns" / SLUG
    campaign.mkdir(parents=True)
    worker = repo / "bin/sdd-worker"
    worker.parent.mkdir()
    shutil.copy2(WORKER, worker)
    shutil.copy2(ROOT / "bin/sdd-coordination.py", worker.parent)
    (repo / "commands").mkdir()
    shutil.copy2(ROOT / "commands/sdd-worker.md", repo / "commands")
    journal = campaign / "journal.md"
    journal.touch()
    runner = box / "mission-worktree"
    config = repo / ".sdd/config.sh"
    config.parent.mkdir()
    config.write_text("""PROJECT_NAME=fixture
DEFAULT_BRANCH=main
TEST_CMD=true
JIRA_ENABLED=false
ADR_CHECK=off
ON_ESCALATION_CMD=pager
if [ "${HEADLESS_RUNNER:-}" = yes ]; then
  exec /usr/bin/python3 "$HEADLESS_SENSOR" fixture-runner
fi
""")
    (campaign / "campaign.md").write_text(f"""---
campaign: {SLUG}
harness: codex
plan_model: fixture-model
exec_model: fixture-model
---

## Lotes

| Lot | Ceiling |
|---|---|
| L1 | full |
""")
    expires = call("date", "-d", "tomorrow", "+%Y-%m-%d %H:%M").stdout.strip()
    (campaign / "delegation.md").write_text(f"""---
campaign: {SLUG}
level: full
lots: all
expires: {expires}
budget_mission_usd: 3
budget_campaign_usd: 10
allow_unknown_cost: true
signed:
---
""")
    mission = repo / "docs/handoffs" / MISSION
    mission.mkdir(parents=True)
    (mission / "00-missao.md").write_text(
        f"---\nmissao: {MISSION}\nbranch: fixture-run\naprovacao: humano-fixture\n"
        f"campaign: {SLUG}\nlot: L1\nadr: none\n---\n"
    )

    def git(*args):
        return call("git", "-C", repo, *args, env=env)
    git("init", "-q", "-b", "main")
    unsigned = call(worker, "headless", campaign, cwd=repo, env=env, check=False,
                    stdin=subprocess.DEVNULL, start_new_session=True)
    call(WORKER, "delegate", campaign, cwd=repo, env=env, input="y\n")
    git("add", ".")
    git("-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid",
        "commit", "-qm", "fixture")
    git("worktree", "add", "-qb", "fixture-run", runner)
    alias = box / "campaign-alias"
    alias.symlink_to(campaign, target_is_directory=True)

    owned = []
    runner_process = None

    def launch(path, extra=None):
        return call(worker, "headless", path, cwd=runner, env=dict(env, **(extra or {})), check=False,
                    stdin=subprocess.DEVNULL, start_new_session=True)

    def record(result):
        assert result.returncode == 0, f"headless launch rc {result.returncode}: {result.stderr}"
        pid = int(re.search(r"\bsupervisor=(\d+)", result.stdout).group(1))
        owned.append(os.pidfd_open(pid))
        return owned[-1]

    def stopped(fd):
        assert select.select([fd], [], [], 15)[0], "campaign supervisor still alive"

    def mailbox():
        return [json.loads(line) for line in (box / "mailbox").read_text().splitlines()]

    try:
        first = launch(campaign)
        first_fd = record(first)
        assert "CHECKOUT-OWNER" in first.stdout and "log=" in first.stdout, first.stdout
        assert unsigned.returncode != 0 and "unsigned" in unsigned.stderr, unsigned.stderr
        (box / "launcher-exited").touch()
        wait_for((box / "after-launcher").exists, "progress after launcher exit")
        wait_for((box / "waiting-for-term").exists, "TERM handler")
        scope = repo / ".git/sdd-worker-headless" / SLUG
        owner = call(sys.executable, "-I", ROOT / "bin/sdd-coordination.py", "show",
                     campaign, scope, "campaign").stdout
        assert first.stdout.split(" log=", 1)[0] == owner.strip(), owner
        busy = launch(alias)
        assert busy.returncode == 75 and "CHECKOUT-BUSY" in busy.stderr, busy
        assert re.search(r"\bsupervisor=(\d+)", busy.stderr).group(1) == re.search(
            r"\bsupervisor=(\d+)", first.stdout
        ).group(1)
        assert len((box / "sessions").read_text().splitlines()) == 1
        signal.pidfd_send_signal(first_fd, signal.SIGTERM)
        stopped(first_fd)
        assert (box / "handled-term").exists()
        stop_records = scope / "headless-stops.md"
        notice, = mailbox()
        assert notice["SDD_PROJECT"] == "fixture" and notice["SDD_MISSION"] == SLUG
        assert notice["SDD_PHASE"] == "headless" and notice["SDD_REASON"] == "interrupted"
        assert "143" in notice["SDD_GATE_WHY"] and notice["SDD_GATE_WHY"] in stop_records.read_text()
        assert journal.read_text() == ""
        print("  ok    launcher exit, zero TTY, one verified owner, TERM and local delivery")

        (box / "fail-delivery").touch()
        second = launch(alias, {"DISPLAY": ":99", "WAYLAND_DISPLAY": "fixture"})
        second_fd = record(second)
        wait_for((box / "effect").exists, "durable effect before crash")
        model = int((box / "sessions").read_text().splitlines()[1])
        model_fd = os.pidfd_open(model)
        try:
            signal.pidfd_send_signal(model_fd, signal.SIGKILL)
        finally:
            os.close(model_fd)
        stopped(second_fd)
        log = Path(second.stdout.split("log=", 1)[1].strip())
        failed_notice = mailbox()[1]
        assert "137" in failed_notice["SDD_GATE_WHY"] and failed_notice["SDD_GATE_WHY"] in stop_records.read_text()
        assert "pager failed (rc 42)" in log.read_text()

        runner_process = subprocess.Popen([RUNNER, "run", MISSION], cwd=runner, start_new_session=True,
                                          env=dict(env, HEADLESS_RUNNER="yes"), stdin=subprocess.DEVNULL,
                                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        wait_for((box / "runner-ready").exists, "real checkout runner")
        third_fd = record(launch(campaign))
        wait_for((box / "following-owner").exists, "resumed campaign following the owner")
        assert "reconciled" not in journal.read_text()
        (box / "runner-release").touch()
        assert runner_process.wait(timeout=15) == 0
        (box / "runner-ended").touch()
        stopped(third_fd)
        assert journal.read_text().count("reconciled fixture publication 17") == 1
        assert (box / "effect").read_text() == "fixture publication 17\n"
        assert len(mailbox()) == 2
        print("  ok    abrupt model death, failed delivery logged, runner observed and effect reconciled once")
    finally:
        (box / "runner-release").touch()
        if runner_process is not None and runner_process.poll() is None:
            runner_process.terminate()
            runner_process.wait(timeout=15)
        for fd in owned:
            try:
                if not select.select([fd], [], [], 0)[0]:
                    signal.pidfd_send_signal(fd, signal.SIGTERM)
                    stopped(fd)
            finally:
                os.close(fd)


if __name__ == "__main__":
    mode, *arguments = sys.argv[1:]
    if mode == "lifecycle" and not arguments:
        with tempfile.TemporaryDirectory(prefix="sdd-worker-headless-") as tmp:
            box = Path(tmp)
            try:
                lifecycle(box)
            except Exception:
                for log in (box / "repo/.git/sdd-worker-headless").glob("*/headless.log"):
                    print(log.read_text(), file=sys.stderr)
                raise
    elif mode.startswith("fixture-"):
        external(mode, arguments)
    else:
        raise SystemExit("usage: check-worker-headless.py lifecycle")
