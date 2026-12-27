#!/usr/bin/env python3
"""Exercise headless campaign ownership and delivery against local fixtures."""
from contextlib import redirect_stderr
import errno
import io
import json
import os
from pathlib import Path
import re
import runpy
import select
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from unittest.mock import patch
from uuid import NAMESPACE_URL, uuid5

ROOT = Path(__file__).resolve().parents[1]
WORKER = ROOT / "bin/sdd-worker"
RUNNER = ROOT / "bin/sdd"
MISSION = "20261201-fixture"
SLUG = "20261201-headless"
PAGER_FIELDS = ("SDD_PROJECT", "SDD_MISSION", "SDD_PHASE", "SDD_REASON", "SDD_GATE_WHY")
# Every wait here returns as soon as what it waits for happens, so a longer one costs only a hang.
# One copy alone, on 2026-12-23 with a load of 10 to 27 on 20 cores, spent 5.7 s of a 15 s command,
# 33 s of the 60 s below and 21.6 s of the 45 s that hold EXEC1; six copies side by side went over.
# Eight times what was measured, the rule of the table in run-all.sh.
COMMAND_TIMEOUT = 60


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


def call(*args, check=True, timeout=COMMAND_TIMEOUT, **kwargs):
    return subprocess.run(args, check=check, text=True, capture_output=True, timeout=timeout, **kwargs)


def stop_probe(args):
    operation, outcome, helper, campaign, scope = args
    runpy.run_path(helper)["subreaper"]()
    detached = call(sys.executable, "-I", helper, "detach", campaign, scope, "campaign",
                    sys.executable, Path(__file__).resolve(), "fixture-runner")
    pid = int(re.search(r"\bsupervisor=(\d+)", detached.stdout).group(1))
    scope = Path(scope)
    worker = json.loads((scope / "sdd-coordination.json").read_text())["worker"]["pid"]
    reaped = False

    def finish_owner():
        nonlocal reaped
        if not reaped:
            if outcome == "handover":
                os.kill(pid, signal.SIGKILL)
            else:
                (scope / "runner-release").touch()
            wait_for(lambda: os.waitpid(pid, os.WNOHANG)[0], "campaign owner to be reaped")
            reaped = True

    module = os if operation == "pidfd_open" else signal
    syscall = getattr(module, operation)

    def request(*args):
        if outcome == "denied":
            raise PermissionError(errno.EPERM, "fixture pidfd denied")
        finish_owner()
        syscall(*args)
        raise AssertionError(f"{operation} accepted the exited owner")

    stop_args = [helper, "stop", campaign, str(scope), "campaign"]
    show_args = [sys.executable, "-I", helper, "show", campaign, str(scope), "campaign"]
    try:
        wait_for((scope / "runner-ready").exists, "campaign ready for stop")
        with patch.object(module, operation, request), patch.object(sys, "argv", stop_args):
            runpy.run_path(helper, run_name="__main__")
    except SystemExit:
        if outcome == "handover":
            shown = call(*show_args)
            assert f" owner={worker} supervisor=unknown " in shown.stdout, shown
            call(sys.executable, "-I", *stop_args)
        raise
    finally:
        finish_owner()
        if outcome == "handover":
            (scope / "runner-release").touch()
            status = wait_for(lambda: os.waitid(os.P_PID, worker, os.WEXITED | os.WNOHANG),
                              "surviving session to be reaped")
            assert (status.si_code, status.si_status) == (os.CLD_KILLED, signal.SIGTERM), status
            assert call(*show_args).stdout == ""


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
        if os.environ.get("FIXTURE_FAIL_DELIVERY") == "yes":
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
        (box / "effect-ready").touch()
        wait_for(lambda: False, "SIGKILL")
        return

    if turn == 4:
        signal.signal(signal.SIGTERM, lambda *_: (box / "orphan-term").touch())
        (box / "orphan-ready").touch()
        wait_for((box / "orphan-term").exists, "orphan TERM")
        return
    if turn == 5:
        (box / "orphan-resumed").touch()
        wait_for((box / "orphan-resume-release").exists, "resumed session release")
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

    kit = box / "plain-kit"
    for directory in ("bin", "agents", "templates", "config"):
        shutil.copytree(ROOT / directory, kit / directory)
    runner_bin = kit / "bin/sdd"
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
    scope = repo / ".git/sdd-worker-headless" / SLUG

    def coordinate(mode, *, kind="campaign", root=campaign, directory=scope, check=True):
        return call(sys.executable, "-I", ROOT / "bin/sdd-coordination.py", mode,
                    root, directory, kind, check=check)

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

    empty_scope = box / "empty-coordination"
    empty_scope.mkdir()
    refusal = "headless stop refused — no verified campaign owner"
    for directory in (scope, empty_scope):
        stopped_without_owner = coordinate("stop", directory=directory, check=False)
        assert (stopped_without_owner.returncode, stopped_without_owner.stdout,
                stopped_without_owner.stderr.strip()) == (1, "", refusal), stopped_without_owner
    assert not scope.exists() and not list(empty_scope.iterdir())
    print("  ok    campaign stop diagnoses missing coordination state without creating it")

    non_ascii_root = box / "campaña"
    non_ascii_root.mkdir()
    admitted_scope = box / "ascii-admission"
    admitted = subprocess.run(
        [sys.executable, "-I", "-S", "-X", "utf8=0", ROOT / "bin/sdd-coordination.py",
         "detach", non_ascii_root, admitted_scope, "campaign", sys.executable, "-c", "pass"],
        env=dict(os.environ, LC_ALL="C"), stdin=subprocess.DEVNULL, capture_output=True,
        timeout=15,
    )
    assert admitted.returncode == 0, admitted
    assert admitted.stdout.startswith(b"CHECKOUT-OWNER checkout=" + os.fsencode(non_ascii_root)), admitted
    assert admitted.stdout.rstrip().endswith(b" log=" + os.fsencode(admitted_scope / "headless.log")), admitted
    wait_for(lambda: not (admitted_scope / "sdd-coordination.json").exists(), "locale fixture exit")
    print("  ok    headless admission preserves filesystem bytes in the C locale")

    bad_scope = box / "metadata-error"
    bad_scope.mkdir()
    (bad_scope / "sdd-coordination.json").mkdir()
    refused = call(sys.executable, "-I", "-X", "utf8=0", ROOT / "bin/sdd-coordination.py", "detach",
                   campaign, bad_scope, "campaign", sys.executable, "-c", "raise SystemExit(99)",
                   env=dict(os.environ, LC_ALL="C"), check=False, stdin=subprocess.DEVNULL)
    admission_log = bad_scope / "headless.log"
    assert (refused.returncode, refused.stdout) == (1, ""), refused
    # The C locale escapes non-ASCII filesystem bytes when printing paths to stderr.
    ascii_path = os.fsencode(admission_log).decode("ascii", "surrogateescape")
    displayed_path = ascii_path.encode("ascii", "backslashreplace").decode("ascii")
    assert f"ownership not established; log={displayed_path}" in refused.stderr, refused
    assert "coordination admission failed" in refused.stderr and "[Errno 21]" in refused.stderr, refused
    diagnostic = admission_log.read_text()
    assert "coordination admission failed" in diagnostic and "[Errno 21]" in diagnostic, diagnostic
    assert not list(bad_scope.glob("sdd-coordination.json.*"))
    print("  ok    headless admission logs a metadata failure and cleans its temporary file")

    try:
        first = launch(campaign)
        first_fd = record(first)
        assert "CHECKOUT-OWNER" in first.stdout and "log=" in first.stdout, first.stdout
        assert unsigned.returncode != 0 and "unsigned" in unsigned.stderr, unsigned.stderr
        (box / "launcher-exited").touch()
        wait_for((box / "after-launcher").exists, "progress after launcher exit")
        wait_for((box / "waiting-for-term").exists, "TERM handler")
        owner = coordinate("show").stdout
        assert first.stdout.split(" log=", 1)[0] == owner.strip(), owner
        busy = launch(alias)
        assert busy.returncode == 75 and "CHECKOUT-BUSY" in busy.stderr, busy
        assert re.search(r"\bsupervisor=(\d+)", busy.stderr).group(1) == re.search(
            r"\bsupervisor=(\d+)", first.stdout
        ).group(1)
        assert len((box / "sessions").read_text().splitlines()) == 1
        stop = coordinate("stop", check=False)
        assert stop.returncode == 0, stop
        stopped(first_fd)
        assert (box / "handled-term").exists()
        stop_records = scope / "headless-stops.md"
        notice, = mailbox()
        assert notice["SDD_PROJECT"] == "fixture" and notice["SDD_MISSION"] == SLUG
        assert notice["SDD_PHASE"] == "headless" and notice["SDD_REASON"] == "interrupted"
        assert "143" in notice["SDD_GATE_WHY"] and notice["SDD_GATE_WHY"] in stop_records.read_text()
        assert journal.read_text() == ""
        print("  ok    launcher exit, zero TTY, one verified owner, TERM and local delivery")

        second = launch(alias, {"DISPLAY": ":99", "WAYLAND_DISPLAY": "fixture",
                                "FIXTURE_FAIL_DELIVERY": "yes"})
        second_fd = record(second)
        wait_for((box / "effect-ready").exists, "durable effect before crash")
        assert (box / "effect").read_text() == "fixture publication 17\n"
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

        runner_process = subprocess.Popen([runner_bin, "run", MISSION], cwd=runner, start_new_session=True,
                                          env=dict(env, HEADLESS_RUNNER="yes"), stdin=subprocess.DEVNULL,
                                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        wait_for((box / "runner-ready").exists, "real checkout runner")
        runner_scope = git("-C", runner, "rev-parse", "--absolute-git-dir").stdout.strip()
        pipeline = coordinate("show", kind="pipeline", root=runner, directory=runner_scope).stdout
        assert pipeline.startswith(f"CHECKOUT-OWNER checkout={runner} "), pipeline
        assert f"mission={MISSION}" in pipeline, pipeline
        campaign_query = coordinate("show", root=runner, directory=runner_scope)
        refused = coordinate("stop", root=runner, directory=runner_scope, check=False)
        assert (campaign_query.stdout, refused.returncode, refused.stderr.strip()) == (
            "", 1, "headless stop refused — no verified campaign owner"
        ), (campaign_query, refused)
        assert runner_process.poll() is None
        third_fd = record(launch(campaign))
        wait_for((box / "following-owner").exists, "resumed campaign following the owner")
        assert "reconciled" not in journal.read_text()
        (box / "runner-release").touch()
        assert runner_process.wait(timeout=15) == 0
        print("  ok    campaign control ignores a live pipeline owner and stops only the campaign")
        (box / "runner-ended").touch()
        stopped(third_fd)
        assert journal.read_text().count("reconciled fixture publication 17") == 1
        assert (box / "effect").read_text() == "fixture publication 17\n"
        assert len(mailbox()) == 2
        print("  ok    abrupt model death, failed delivery logged, runner observed and effect reconciled once")

        supervisor_fd = record(launch(campaign))
        wait_for((box / "orphan-ready").exists, "orphan stop handler")
        sessions = box / "sessions"
        model = int(sessions.read_text().splitlines()[3])
        orphan_fd = os.pidfd_open(model)
        owned.append(orphan_fd)
        signal.pidfd_send_signal(supervisor_fd, signal.SIGKILL)
        stopped(supervisor_fd)
        assert not select.select([orphan_fd], [], [], 0)[0], "model died with its supervisor"
        owner = coordinate("show").stdout.strip()
        prefix = f"CHECKOUT-OWNER checkout={campaign} owner={model} supervisor=unknown "
        assert owner.startswith(prefix), f"live lock holder {model} missing from show: {owner!r}"
        assert coordinate("show", kind="query").stdout == ""
        busy = launch(alias)
        assert busy.returncode == 75 and busy.stderr.startswith(
            owner.replace("CHECKOUT-OWNER", "CHECKOUT-BUSY", 1) + " log="
        ), busy
        assert len(sessions.read_text().splitlines()) == 4

        meta = scope / "sdd-coordination.json"
        original = meta.read_text()
        saved = json.loads(original)
        missing = box / "missing-scope"
        assert coordinate("stop", directory=missing, check=False).returncode == 1
        assert not missing.exists()
        missing.mkdir()
        assert coordinate("stop", directory=missing, check=False).returncode == 1
        assert list(missing.iterdir()) == []
        try:
            for field, wrong in (
                ("campaign", "true"),
                ("boot_id", "previous-boot"),
                ("lock_fd", 0),
                ("worker", dict(saved["worker"], start="0")),
                ("worker", None),
            ):
                meta.write_text(json.dumps(dict(saved, **{field: wrong})))
                assert coordinate("show").stdout == "", field
                refused = coordinate("stop", check=False)
                assert refused.returncode == 1 and "no verified campaign owner" in refused.stderr, refused
                assert not select.select([orphan_fd], [], [], 0)[0], field
            busy = launch(alias)
            assert busy.returncode == 75 and "owner=unknown supervisor=unknown" in busy.stderr, busy

            meta.write_text(original)
            coordination = runpy.run_path(str(ROOT / "bin/sdd-coordination.py"))
            open_pidfd = os.pidfd_open
            pinned = []

            def replace_after_pin(pid):
                pinned.append(open_pidfd(pid))
                meta.write_text(json.dumps(dict(saved, boot_id="previous-boot")))
                return pinned[-1]

            # Change the record between selection and signaling without racing the scheduler.
            with (scope / "sdd-coordination.lock").open("rb") as lock:
                with patch.object(os, "pidfd_open", side_effect=replace_after_pin), redirect_stderr(io.StringIO()):
                    rc = coordination["stop_campaign"](str(campaign), lock.fileno(), meta)
            assert rc == 1 and len(pinned) == 1 and not (box / "orphan-term").exists()
            try:
                os.fstat(pinned[0])
            except OSError as error:
                assert error.errno == errno.EBADF
            else:
                os.close(pinned[0])
                raise AssertionError("stop leaked its pidfd")
        finally:
            meta.write_text(original)
        assert coordinate("show", root=repo).stdout == ""
        assert coordinate("stop", root=repo, check=False).returncode == 1
        invalid = coordinate("stop", kind="query", check=False)
        assert invalid.returncode == 2 and "usage: sdd-coordination.py stop" in invalid.stderr, invalid
        usage = call(sys.executable, "-I", ROOT / "bin/sdd-coordination.py", "stop", check=False)
        assert usage.returncode == 2 and "|show|stop " in usage.stderr, usage
        assert not (box / "orphan-term").exists()

        coordinate("stop")
        stopped(orphan_fd)
        assert (box / "orphan-term").exists(), "orphan did not receive TERM"
        assert coordinate("show").stdout == ""
        assert coordinate("stop", check=False).returncode == 1
        resumed_fd = record(launch(alias))
        wait_for((box / "orphan-resumed").exists, "campaign resumed after orphan stop")
        assert len(sessions.read_text().splitlines()) == 5
        meta.write_text(json.dumps(dict(json.loads(meta.read_text()), owner={"pid": 0})))
        coordinate("stop")
        stopped(resumed_fd)
        print("  ok    supervisor loss keeps a verifiable owner and allows safe recovery")

        date = stubs / "date"
        date.write_text(r"""#!/bin/sh
if [ "$1" = '+%Y-%m-%d %H:%M' ] && [ -f "$FIXTURE_OWNER" ]; then
    timeout 10 sh -c 'until [ -f "$FIXTURE_RELEASE" ]; do sleep .02; done' || exit 1
    printf '%s\n' "$FIXTURE_EXPIRES"
else
    exec /usr/bin/date "$@"
fi
""")
        date.chmod(0o700)
        sessions_before = sessions.read_text()
        notices_before = len(mailbox())
        stops_before = len(stop_records.read_text())
        log_before = len(log.read_text())
        release = box / "late-launch-returned"
        late = record(launch(campaign, {"FIXTURE_OWNER": str(meta), "FIXTURE_EXPIRES": expires,
                                        "FIXTURE_RELEASE": str(release)}))
        release.touch()
        stopped(late)
        notice, = mailbox()[notices_before:]
        why = notice["SDD_GATE_WHY"]
        assert "expired:" in why, notice
        assert notice == dict(zip(PAGER_FIELDS, ("fixture", SLUG, "headless", "delegation-refused", why))), notice
        stop, = stop_records.read_text()[stops_before:].splitlines()
        assert "delegation-refused (rc 1, execution " in stop and stop.endswith(f" — {why}"), stop
        attempt_log = log.read_text()[log_before:]
        assert "pager failed" not in attempt_log, attempt_log
        assert f"headless: {why}" in attempt_log and "exited with rc 0" not in attempt_log, attempt_log
        assert sessions.read_text() == sessions_before and coordinate("show").stdout == ""
        print("  ok    delegation refusal after ownership records one stop without a success exit")

        helper = ROOT / "bin/sdd-coordination.py"
        refusals = {"exit": {}, "handover": {}}
        operations = ("pidfd_open", "pidfd_send_signal")
        for operation in operations:
            for outcome in ("denied", "exit", "handover"):
                attempt = box / f"{operation}-{outcome}"
                attempt.mkdir()
                result = call(sys.executable, "-I", "-B", Path(__file__).resolve(), "fixture-stop",
                              operation, outcome, helper, campaign, attempt, check=False,
                              env=dict(env, HEADLESS_FIXTURE=str(attempt)))
                assert result.returncode == 1, (operation, outcome, result)
                if outcome == "denied":
                    assert result.stderr.startswith("CHECKOUT-UNAVAILABLE:"), result
                    assert "fixture pidfd denied" in result.stderr, result
                else:
                    refusals[outcome][operation] = result.stderr.strip()
        refusal = "headless stop refused — no verified campaign owner"
        assert refusals["exit"] == dict.fromkeys(operations, refusal), refusals
        print("  ok    campaign stop handles owner exit before pidfd open and before signal")
        changed = "headless stop refused — campaign owner changed; run show before retrying"
        assert refusals["handover"] == dict.fromkeys(operations, changed), refusals
        print("  ok    campaign stop reports owner change when the verified session survives")
    finally:
        (box / "orphan-resume-release").touch()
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


FULL_MODEL = "gpt-6.2-sol"
PLAN_MODEL = "gpt-6.3-astra"
CHOICE = "Use the local integration route"
CHECKPOINT = """| ID | Increment | Check | Status | Commit |
|---|---|---|---|---|
| I1 | Add local effect | `if test -f effect-L{lot}; then echo green; else echo red; fi` → `green` | pending | — |
"""
CRITERIA = (
    "Code Quality (Zen)", "Type Safety", "Error Handling", "Security",
    "Performance", "Test Coverage", "Documentation", "Overall",
)


def emit_event(box, kind, **fields):
    with (box / "events").open("a") as output:
        print(json.dumps({"kind": kind, "pid": os.getpid(), "cwd": str(Path.cwd()), **fields}), file=output)


def events(box, kind):
    return [row for line in (box / "events").read_text().splitlines()
            if (row := json.loads(line))["kind"] == kind]


def fixture_git(*args, cwd=None, env=None, **kwargs):
    return call("/usr/bin/git", *args, cwd=cwd, env=env, **kwargs).stdout.strip()


def phase_record(status, content="", extra=""):
    return f"---\nstatus: {status}\n{extra}---\n\n## TL;DR\n\nFixture verified.\n\n{content}"


def review_round(head, disposition=""):
    rows = "".join(f"| {criterion} | A | The smoke suite verified the local effect. |\n"
                   for criterion in CRITERIA)
    return phase_record("done", f"### Overall Grade\n\n| Criterion | Grade | Rationale |\n"
                        f"|---|---|---|\n{rows}\n{disposition}\n",
                        f"reviewed_head: {head}\ngate: bash smoke.sh passed on {head}\n")


def planner_draft(mission, branch, lot, *, revalidated=False):
    note = "Revalidated on the integrated base." if revalidated else "Ponytail review selected one increment."
    return {
        "00-missao.md": (f"---\nmissao: {mission}\ntitulo: Local effect L{lot}\nbranch: {branch}\n"
                         f"aprovacao:\ncampaign: {SLUG}\nlot: L{lot}\nadr: none\nkaizen_log: skipped\nrisk_links: v1\n"
                         "---\n\n# Local effect\n\n## Gate PLAN-AUTO\n\n"
                         "| c | Self-containment | ✗ | Pending. |\n\n## Decisões do grill\n"),
        "01-plano.md": (f"# Plan\n\n{note}\n\n## Contexto verificado\n\n"
                       "<!-- sdd:plan-anchors-v1 -->\n<!-- /sdd:plan-anchors-v1 -->\n\n"
                       "## Riscos e não-feitos\n\nSem riscos.\n"),
        "checkpoint.md": CHECKPOINT.format(lot=lot),
    }


def full_codex(box, args):
    if args == ["--version"]:
        print("codex-cli fixture")
        return
    if args in (["exec", "--help"], ["exec", "resume", "--help"]):
        print("--json --strict-config --ignore-user-config --ignore-rules")
        return
    if args == ["login", "status"]:
        print("Logged in using ChatGPT")
        return
    if "sandbox" in args:
        command = args[args.index("--") + 1:]
        if command[:2] == [sys.executable, "-c"] and command[-1].endswith("/read-only"):
            assert 'default_permissions=":read-only"' in args
            return
        os.execv(command[0], command)

    if args[0] == "--ask-for-approval":
        require_headless()
        return full_session(box, args)

    prompt = sys.stdin.read()
    checkout = Path.cwd()
    model = args[args.index("--model") + 1]
    branch = fixture_git("branch", "--show-current")
    run_label = os.environ.get("GIT_REFLOG_ACTION", "")
    session = str(uuid5(NAMESPACE_URL, f"{checkout}:{run_label}"))
    print(json.dumps({"type": "thread.started", "thread_id": session}), flush=True)
    print(json.dumps({"type": "turn.started"}), flush=True)
    result = "Fixture verified."
    if 'default_permissions=":read-only"' in args:
        assert model == PLAN_MODEL
        match = re.search(r"(\d{8}-[a-z0-9-]+)", branch)
        mission = match[1] if match else "20261201-lot-one"
        lot = 1 if branch == "lot-one" else 2
        if prompt.startswith("Read these three plan artifacts"):
            assert "resume" not in args
            assert "01-plano.md" in prompt and "checkpoint.md" in prompt
            result = "APTO\nI1 starts in smoke.sh. Its Check expects the local effect."
        elif "resume" not in args:
            if lot == 2:
                status = call("sdd", "status", "20261201-lot-one", "--no-gates",
                              cwd=box / "lot-one").stdout
                owner = re.search(r"CHECKOUT-OWNER .*owner=(\d+).*command=run", status)
                assert owner, status
                os.kill(int(owner[1]), 0)
                assert not events(box, "exec-return")
                emit_event(box, "plan-start", lot=lot, runner=int(owner[1]), model=model)
            result = f"Which route should the lot use? A (recommended): {CHOICE}. B: Defer."
        elif prompt == CHOICE:
            emit_event(box, "answer", lot=lot, answer=prompt)
            if lot == 2 and (box / "world").read_text() == "positive":
                sys.exit(92)
            result = json.dumps(planner_draft(mission, branch, lot))
        elif prompt.startswith("Recover the interrupted grill turn"):
            assert session in args
            emit_event(box, "answer-recovered", lot=lot, session=session)
            result = "ANSWER_RECEIVED\n" + json.dumps(planner_draft(mission, branch, lot))
        else:
            assert prompt.startswith("Revise the last planner draft"), prompt
            assert "- [x] TODO-1" in (checkout / "TODO.md").read_text()
            assert fixture_git("rev-parse", "HEAD") == fixture_git("rev-parse", "origin/main")
            emit_event(box, "plan-revalidated", lot=lot, head=fixture_git("rev-parse", "HEAD"))
            result = json.dumps(planner_draft(mission, branch, lot, revalidated=True))
    else:
        git_settings = next(arg for arg in args if arg.startswith("shell_environment_policy.set="))
        # The adapter writes each environment value as a JSON string.
        settings = re.findall(r'(?:\{|, )([A-Z_]+)=("(?:[^"\\]|\\.)*")', git_settings)
        git_env = dict(os.environ, **{key: json.loads(value) for key, value in settings})
        assert Path(git_env["GIT_WORK_TREE"]) == checkout and Path(git_env["GIT_DIR"]).is_dir()
        phase = os.environ["GIT_REFLOG_ACTION"].split(":")[1]
        mission, = (path for path in (checkout / "docs/handoffs").iterdir()
                    if f"branch: {branch}\n" in (path / "00-missao.md").read_text())
        lot = 1 if branch == "lot-one" else 2
        if phase == "EXEC":
            assert model == FULL_MODEL
            assert os.environ["BUDGET_MISSION_USD"] == "3"
            emit_event(box, "exec-start", lot=lot, model=model, cap=3)
            if lot == 1:
                wait_for((box / "release-exec").exists, "release of EXEC1", 300)  # longer than running_until, which it outlives
            (checkout / f"effect-L{lot}").write_text(f"validated effect L{lot}\n")
            fixture_git("add", f"effect-L{lot}", env=git_env)
            fixture_git("commit", "-qm", "Apply local effect", env=git_env)
            sha = fixture_git("rev-parse", "--short", "HEAD", env=git_env)
            checkpoint = mission / "checkpoint.md"
            checkpoint.write_text(checkpoint.read_text().replace("| pending | — |", f"| done | {sha} |"))
            (mission / "20-handoff-exec.md").write_text(phase_record("done"))
        elif phase == "QA":
            (mission / "30-handoff-qa.md").write_text(phase_record("skipped"))
        elif phase == "REVIEW":
            (mission / "40-review-r1.md").write_text(review_round(fixture_git("rev-parse", "HEAD", env=git_env)))
        elif phase == "DOCS":
            if lot == 2:
                todo = checkout / "TODO.md"
                todo.write_text(todo.read_text().replace("- [ ] TODO-2", "- [x] TODO-2"))
                fixture_git("add", "TODO.md", env=git_env)
            body = "## Drift checklist\n\n| Area | Document | Status | Evidence |\n|---|---|---|---|\n| CLI | README | n/a | Local integration fixture |\n"
            (mission / "45-docs.md").write_text(phase_record("done", body))
        else:
            raise AssertionError(phase)
        fixture_git("add", "docs/handoffs", env=git_env)
        fixture_git("commit", "-qm", f"Record {phase}", env=git_env)

    print(json.dumps({"type": "item.completed", "item": {"type": "agent_message", "id": "item_1", "text": result}}))
    print(json.dumps({"type": "turn.completed", "usage": {"input_tokens": 100, "output_tokens": 10}}))


def full_remote(box, args):
    state_file = box / "github.json"
    state = json.loads(state_file.read_text())
    prs = state["prs"]
    remote = box / "origin.git"

    def git(*argv, **kwargs):
        return fixture_git("--git-dir", remote, *argv, **kwargs)

    def save(kind, **fields):
        state_file.write_text(json.dumps(state, sort_keys=True))
        emit_event(box, "mutation", act=kind, **fields)

    def opt(name):
        return args[args.index(name) + 1]

    def snapshot(pr):
        head = git("rev-parse", f"refs/heads/{pr['headRefName']}")
        return {**pr, "headRefOid": head, "mergeable": "MERGEABLE", "isCrossRepository": False}

    if args[:2] == ["auth", "status"]:
        return
    if args[:2] == ["repo", "view"]:
        print("fixture/local")
        return
    if args == ["api", "user", "--jq", ".id"]:
        print(17)
        return
    if args[:2] == ["fixture", "publish-head"]:
        branch = fixture_git("branch", "--show-current")
        assert branch and branch != "main"
        git("fetch", "--quiet", "--no-tags", str(Path.cwd()), f"HEAD:refs/heads/{branch}")
        save("push", branch=branch, head=git("rev-parse", f"refs/heads/{branch}"))
        return
    if args[:2] == ["pr", "list"]:
        print(json.dumps([snapshot(pr) for pr in prs.values() if pr["headRefName"] == opt("--head")]))
        return
    if args[:2] == ["pr", "create"]:
        branch = opt("--head")
        assert all(pr["headRefName"] != branch for pr in prs.values())
        number = str(len(prs) + 1)
        old_head = git("rev-parse", f"refs/heads/{branch}")
        prs[number] = dict(number=int(number), state="OPEN", headRefName=branch, baseRefName=opt("--base"),
                           mergeCommit=None, body="", url=f"https://example.invalid/fixture/local/pull/{number}",
                           opened_head=old_head, isDraft=False)
        save("create", pr=number, branch=branch)
        print(prs[number]["url"])
        return
    if args[:2] == ["pr", "view"]:
        key = args[2].rsplit("/", 1)[-1] if not args[2].startswith("-") else next(
            n for n, pr in prs.items() if pr["headRefName"] == fixture_git("branch", "--show-current"))
        pr = snapshot(prs[key])
        if (key == "1" and pr["state"] == "MERGED" and (box / "world").read_text() == "ambiguous"
                and opt("--json") == "number,state,headRefOid,baseRefName,mergeCommit,isCrossRepository"):
            emit_event(box, "merge-read-blocked", state=state, refs=git("show-ref"))
            sys.exit(1)
        if "--jq" in args:
            for field in opt("--jq").split(","):
                value = pr[field.strip().lstrip(".")]
                print(value if isinstance(value, str) else json.dumps(value))
        else:
            print(json.dumps({key: pr[key] for key in opt("--json").split(",")}))
        return
    if args[:2] == ["pr", "merge"]:
        number = args[2]
        pr = prs[number]
        head = opt("--match-head-commit")
        assert "--merge" in args and opt("--repo") == "fixture/local"
        assert pr["state"] == "OPEN" and snapshot(pr)["headRefOid"] == head
        base_ref = f"refs/heads/{pr['baseRefName']}"
        base = git("rev-parse", base_ref)
        tree = git("merge-tree", "--write-tree", base, head)
        env = dict(os.environ, GIT_AUTHOR_NAME="Fixture", GIT_AUTHOR_EMAIL="fixture@example.invalid",
                   GIT_COMMITTER_NAME="Fixture", GIT_COMMITTER_EMAIL="fixture@example.invalid")
        merged = git("commit-tree", tree, "-p", base, "-p", head, "-m", "Integrate fixture PR", env=env)
        git("update-ref", base_ref, merged, base)
        pr.update(state="MERGED", mergeCommit={"oid": merged})
        save("merge", pr=number, head=head, merge=merged)
        if number in {"1", "2"}:
            sys.exit("response lost after merge")
        return
    if args[:2] == ["pr", "comment"]:
        number = args[2]
        assert opt("--body") == "@codex review"
        head = snapshot(prs[number])["headRefOid"]
        state["requests"][number] = head
        save("comment", pr=number, head=head)
        return
    if args[:2] == ["issue", "close"]:
        number = args[2]
        assert state["issues"][number] == "OPEN"
        state["issues"][number] = "CLOSED"
        save("close", issue=number)
        return
    if args[:2] == ["issue", "list"]:
        print(json.dumps([{"number": int(number), "state": value} for number, value in state["issues"].items()]))
        return
    if args[:2] == ["api", "graphql"]:
        print(json.dumps({"data": {"repository": {"pullRequest": {"reviewThreads": {
            "totalCount": 0, "nodes": [], "pageInfo": {"hasNextPage": False},
        }}}}}))
        return
    if args[:3] == ["api", "-X", "PATCH"]:
        number = args[3].rsplit("/", 1)[1]
        prs[number]["body"] = Path(opt("-F").removeprefix("body=@")).read_text()
        save("edit", pr=number)
        print("{}")
        return
    if args[:3] == ["api", "--method", "POST"]:
        head = args[3].rsplit("/", 1)[1]
        status = {"state": args[-1].removeprefix("state="), "context": "local/ci", "creator": {"id": 17}}
        state["statuses"].setdefault(head, []).insert(0, status)
        save("status", head=head, state=status["state"])
        print(json.dumps(status))
        return
    if args[:2] == ["api", "--paginate"]:
        endpoint = args[2].split("/")
        number, resource = endpoint[-2:]
        if resource == "statuses":
            print(json.dumps(state["statuses"].get(number, [])))
            return
        if resource == "reviews":
            pr = prs[number]
            print(json.dumps([dict(id=41, body="Check the local suite covers the delivered effect.",
                                   state="COMMENTED", user=dict(id=71, login="fixture-ci[bot]", type="Bot"),
                                   commit_id=pr["opened_head"], submitted_at="2030-01-01T00:00:00Z")]))
            return
        if resource == "comments":
            if number not in state["requests"]:
                print("[]")
                return
            head = state["requests"][number]
            old = prs[number]["opened_head"]
            if (box / "world").read_text() in {"expired", "no-receipt"}:
                assert old != head
                head = old
                emit_event(box, "stale-receipt", pr=number, head=old, state=state, refs=git("show-ref"))
            receipt = dict(code_review=dict(commit_sha=head, status="completed", has_unresolved_findings=False))
            body = f"<!-- codex-review-state:v1 {json.dumps(receipt)} -->"
            print(json.dumps([{"user": {"login": "chatgpt-codex-connector[bot]"}, "body": body}]))
            return
    raise AssertionError(args)


def full_session(box, args):
    repo = box / "repo"
    campaign = repo / "docs/campaigns" / SLUG
    kit = box / "kit"
    prompt = args[-1]
    assert Path.cwd() == repo and str(campaign) in prompt and str(kit) in prompt, prompt
    assert args[args.index("--model") + 1] == FULL_MODEL
    assert "commands/sdd-worker.md" in prompt
    assert shutil.which("sdd-worker") == str(kit / "bin/sdd-worker"), "runbook tools missing from PATH"
    doc = (kit / "commands/sdd-worker.md").read_text()
    commands = re.findall(r"```bash\n(.*?)\n```", doc, re.S)
    journal = campaign / "journal.md"

    def run(*argv, cwd=repo, check=True, **kwargs):
        result = call(*argv, cwd=cwd, check=False, **kwargs)
        if check:
            assert result.returncode == 0, (argv, result.returncode, result.stdout, result.stderr)
        return result

    # Exercise the published commands without duplicating their gate or merge logic.
    def section(marker, script="", cwd=repo, check=True, timeout=COMMAND_TIMEOUT, **values):
        block, = [text for text in commands if marker in text]
        setting = dict(os.environ, kit=str(kit), base="main", campaign_dir=str(campaign), engine="codex",
                       resume_handoff=str(box / "resume"), **{key: str(value) for key, value in values.items()})
        return run("bash", "-c", block + "\n" + script, env=setting, cwd=cwd, check=check, timeout=timeout)

    def log(lot, act, result):
        assert "\n" not in result
        stamp = run("date", "+%Y-%m-%d %H:%M").stdout.strip()
        with journal.open("a") as output:
            print(f"- {stamp} · {lot} · {act} · {result}", file=output)

    def authority(act, lot, dest=None, *, check=True):
        budget = run("sdd-worker", "budget", campaign, check=check)
        level = run("sdd-worker", "level", campaign, "--lot", lot)
        if budget.returncode or not level.stdout.startswith("level full"):
            return level if budget.returncode == 0 else budget
        target = ["--lot", lot] if dest is None else ["--mission", dest]
        return run("sdd-worker", "allows", campaign, act, *target, check=check)

    def selected(prefix):
        result = run("sdd-worker", "next", campaign).stdout.strip()
        assert result.startswith(prefix + " — "), result
        return result

    def answer(worktree, mission):
        relay = ("sdd-plan-codex",)
        status = run(*relay, "status", mission, cwd=worktree).stdout.splitlines()
        assert status[0].startswith("question ") and f"(recommended): {CHOICE}." in status[1], status
        question_id = status[0].split()[1]
        delivered = run(*relay, "answer", mission, question_id, CHOICE, cwd=worktree, check=False)
        if delivered.returncode:
            interrupted = run(*relay, "status", mission, cwd=worktree).stdout
            assert interrupted.startswith("interrupted "), (interrupted, delivered.stderr)
            delivered = run(*relay, "recover", mission, cwd=worktree)
        assert delivered.stdout.startswith("draft "), delivered
        return question_id

    def publish(worktree, dest, branch, *, follow_up=False):
        run("bash", "smoke.sh", cwd=worktree)
        run("gh", "fixture", "publish-head", cwd=worktree)
        url = run("gh", "pr", "create", "--head", branch, "--base", "main", cwd=worktree).stdout.strip()
        pr = url.rsplit("/", 1)[1]
        body = box / "body"
        body.write_text("Local effect and a committed smoke suite. Other bots did not review.\n")
        section("publish_grill() (", 'publish_grill "$mission_dir" "$pr" "$body"', cwd=worktree,
                mission_dir=dest, pr=pr, body=body)
        if follow_up:
            return pr
        verified = fixture_git("rev-parse", "HEAD", cwd=worktree)
        record = dest / "50-pr.md"
        record.write_text(phase_record("done", extra=f"pr_url: {url}\nverified_head: {verified}\n"))
        fixture_git("add", record, cwd=worktree)
        fixture_git("commit", "-qm", "Record verified publication", cwd=worktree)
        run("gh", "fixture", "publish-head", cwd=worktree)
        verdict = run("env", "PHASE_ENGINE=codex", "sdd", "why", dest.name, "PR", cwd=worktree)
        assert "PR: PR open:" in verdict.stdout, verdict.stdout
        return pr

    def review(worktree, dest, pr):
        scope = section("review_scope() (", 'review_scope "$pr" "$mission"', cwd=worktree,
                        pr=pr, mission=dest.name).stdout.splitlines()
        head = scope[0]
        findings = run("sdd-worker", "review-findings", dest, pr, cwd=worktree).stdout
        finding, = [json.loads(line) for line in findings.splitlines() if line.startswith("{")]
        assert finding["finding"] is True
        evidence = f"review-disposition review {finding['id']} {finding['fingerprint']} {head} Smoke suite passed."
        run("bash", "smoke.sh", cwd=worktree)
        round_number = max(int(path.stem.rsplit("r", 1)[1]) for path in dest.glob("40-review-r*.md")) + 1
        round_path = dest / f"40-review-r{round_number}.md"
        round_path.write_text(review_round(head, evidence))
        fixture_git("add", round_path, cwd=worktree)
        fixture_git("commit", "-qm", "Record worker review", cwd=worktree)
        run("gh", "fixture", "publish-head", cwd=worktree)
        ci = run("sdd-worker", "review-ci", dest, pr, cwd=worktree)
        assert "success (TEST_CMD rc 0)" in ci.stdout
        run("sdd-worker", "review-findings", dest, pr, "--resolve", cwd=worktree)

    def stop(dest, lot, reason, why, *, act="review", rc=1):
        why = why.splitlines()[0]
        section('SDD_GATE_WHY="$why"', lot=lot, act=act, mission=dest.name, reason=reason, why=why, rc=rc)
        (campaign / f"handoff-{lot}.md").write_text(phase_record("blocked", f"{reason} — {why}\n"))

    def merge(worktree, dest, pr, lot, *, follow_up=False):
        authority("review", lot, dest)
        review(worktree, dest, pr)
        run("gh", "pr", "comment", pr, "--body", "@codex review", cwd=worktree)
        deadline = int(run("date", "+%s").stdout) + 3600
        while True:
            verdict = authority("merge", lot, dest, check=False)
            if verdict.returncode or verdict.stdout.startswith("level assisted"):
                assert "expired" in verdict.stdout + verdict.stderr, verdict
                stop(dest, lot, "delegation-expired", verdict.stdout + verdict.stderr)
                return
            ready = run("sdd-worker", "pr-ready", dest, pr, cwd=worktree, check=False)
            if ready.returncode == 0:
                approved_head = ready.stdout.strip().removeprefix("ready ")
                break
            assert ready.returncode == 1 and ready.stdout.startswith("not-ready codex:"), ready
            if int(run("date", "+%s").stdout) >= deadline:
                stop(dest, lot, "no-receipt", ready.stdout)
                return
            time.sleep(0.2)
        if follow_up:
            run("sdd-worker", "allows", campaign, "merge", "--mission", dest, "--head", approved_head)
            result = run("gh", "pr", "merge", pr, "--merge", "--match-head-commit", approved_head,
                         "--repo", "fixture/local", cwd=worktree, check=False)
            assert result.returncode == 0 or "response lost after merge" in result.stderr, result
            return approved_head

        result = section("merge_checked() (", 'merge_checked "$campaign_dir" "$mission_dir" "$pr"',
                         cwd=worktree, check=False, mission_dir=dest, pr=pr)
        assert result.returncode == 0 or "response lost after merge" in result.stderr, result
        recovered = section("merge_recovery() {", 'merge_recovery fixture/local "$pr" "$head"',
                            cwd=worktree, pr=pr, head=approved_head, check=False)
        if recovered.returncode:
            why = recovered.stderr.strip().splitlines()[-1]
            stop(dest, lot, "merge-unconfirmed", why, act="postmerge", rc=recovered.returncode)
            return
        outcome = recovered.stdout.split()
        assert outcome[0] == "postmerge" and outcome[2] == "main", outcome
        return approved_head, outcome[1]

    worktree = box / "lot-one"
    mission = "20261201-lot-one"
    lot = "L1"
    dest = worktree / "docs/handoffs" / mission
    selected("plan L1 -")
    authority("plan", lot)
    first_plan = section("# Lookahead: reconcile before starting the ordinary plan act.", lot=lot)
    assert first_plan.stdout.strip() == "manual", first_plan
    run("sdd-plan-codex", "start", mission, "Plan the first local effect", "--campaign", campaign, "--lot", lot,
        cwd=worktree)
    question = answer(worktree, mission)
    finished = run("sdd-plan-codex", "finish", mission, cwd=worktree)
    assert str(dest) in finished.stdout, finished
    assert f"Question {question}" in (dest / "00-missao.md").read_text()

    predecessor_merge = None
    while True:
        selected(f"approve {lot} {mission}")
        authority("approve", lot, dest)
        if predecessor_merge:
            section("# Lookahead: revalidate the successor before delegated approval.",
                    worktree=worktree, mission_dir=dest, mission=mission, lot=lot, predecessor_merge=predecessor_merge)
        else:
            run(kit / "tests/check-checkpoint.sh", "--red", dest / "checkpoint.md", cwd=worktree)
            run("sdd-plan-codex", "readback", mission, cwd=worktree)
            run("sdd", "approve", mission, cwd=worktree, input="y\n")
        emit_event(box, "approved", lot=lot, mission=mission)
        selected(f"run {lot} {mission}")
        authority("run", lot, dest)
        runner_log = box / f"run-{lot}.log"
        launched = section('preflight_config_hash="$(git hash-object',
                           worktree=worktree, mission=mission, lot=lot, mission_dir=dest, log=runner_log)
        assert "TEST_CMD ran green (bash smoke.sh)" in launched.stderr, launched.stderr
        pid = int(launched.stdout.strip())
        if lot == "L1":
            wait_for(lambda: events(box, "exec-start"), "EXEC1", 20)
        ahead = section("# Lookahead: try the authorized dispatch", worktree=worktree, mission=mission, pid=pid)
        successor = None
        if lot == "L1":
            receipts = [line.removeprefix("lookahead ") for line in ahead.stdout.splitlines()
                        if line.startswith("lookahead ")]
            assert len(receipts) == 1, f"one planner must start before EXEC1 ends: {ahead.stderr}"
            receipt, = receipts
            successor = json.loads(receipt)
            next_worktree = Path(successor["worktree"])
            assert next_worktree != worktree and successor["lot"] == "L2"
            successor["question"] = answer(next_worktree, successor["mission"])
            (box / "draft-ready").touch()
        # This block waits for an entire runner, the release of EXEC1 included.
        section("# Lookahead: wait for the original launch", pid=pid, timeout=360)
        runner_result = runner_log.read_text()
        emit_event(box, "exec-return", lot=lot, child=pid)
        assert "PR needs worker publish" in runner_result and runner_result.endswith("sdd run rc=2\n"), runner_result
        if successor:
            log(lot, "run", f"lookahead {receipt}")
        authority("pr", lot, dest)
        branch = fixture_git("branch", "--show-current", cwd=worktree)
        pr = publish(worktree, dest, branch)
        selected(f"review {lot} {mission}")
        merged = merge(worktree, dest, pr, lot)
        if merged is None:
            return
        head, merge_sha = merged
        identity = f"pr={pr} merge_sha={merge_sha} repo=fixture/local head={head} base=main branch={branch}"
        if lot == "L1":
            log(lot, "merge", f"{identity} followup=pending")
            authority("postmerge", lot, dest)
            follow_branch = f"chore/postmerge-{pr}"
            lookup = 'postmerge_followup fixture/local main "$branch"'
            assert section("postmerge_followup() {", lookup, branch=follow_branch).stdout.strip() == "create"
            follow = box / "follow-up"
            fixture_git("fetch", "-q", "origin", "main")
            fixture_git("worktree", "add", "-qb", follow_branch, follow, merge_sha)
            follow_dest = follow / dest.relative_to(worktree)
            todo = follow / "TODO.md"
            todo.write_text(todo.read_text().replace("- [ ] TODO-1", "- [x] TODO-1"))
            fixture_git("add", todo, cwd=follow)
            fixture_git("commit", "-qm", "Reconcile the first finding", cwd=follow)
            follow_pr = publish(follow, follow_dest, follow_branch, follow_up=True)
            assert section("postmerge_followup() {", lookup, branch=follow_branch).stdout.startswith(f"review {follow_pr} ")
            log(lot, "postmerge", f"pr={follow_pr} review=pending")
            follow_head = merge(follow, follow_dest, follow_pr, lot, follow_up=True)
            assert section("postmerge_followup() {", lookup, branch=follow_branch).stdout.startswith(f"merged {follow_pr} ")
            follow_view = run("gh", "pr", "view", follow_pr, "--json", "headRefOid,mergeCommit", cwd=follow)
            follow_state = json.loads(follow_view.stdout)
            assert follow_state["headRefOid"] == follow_head
            follow_merge = follow_state["mergeCommit"]["oid"]
            log(lot, "postmerge", f"pr={follow_pr} review=done head={follow_head} merge_sha={follow_merge}")
            authority("postmerge", lot, dest)
            run("gh", "issue", "close", "101")
            (campaign / "handoff-L1.md").write_text(phase_record("done", f"PR {pr} {head} merged {merge_sha}. Follow-up {follow_pr} merged {follow_merge}.\n"))
            predecessor_merge = merge_sha
            worktree, mission, lot = next_worktree, successor["mission"], "L2"
            assert selected("plan L2 -")
            fixture_git("fetch", "-q", "origin", "main", cwd=worktree)
            fixture_git("merge", "--ff-only", "origin/main", cwd=worktree)
            fork = fixture_git("rev-parse", "HEAD", cwd=worktree)
            assert fork == follow_merge
            recovered = run("sdd-plan-codex", "recover", mission, cwd=worktree)
            assert recovered.stdout.startswith("draft "), recovered
            dest = worktree / "docs/handoffs" / mission
            run("sdd-plan-codex", "finish", mission, cwd=worktree)
            assert f"Question {successor['question']}" in (dest / "00-missao.md").read_text()
            assert "Revalidated on the integrated base." in (dest / "01-plano.md").read_text()
        else:
            log(lot, "merge", f"{identity} followup=none — no base work remains")
            authority("postmerge", lot, dest)
            run("gh", "issue", "close", "102")
            (campaign / "handoff-L2.md").write_text(phase_record("done", f"PR {pr} {head} merged {merge_sha}. No base work remains.\n"))
            selected("done - -")
            budget = run("sdd-worker", "budget", campaign).stdout.splitlines()
            log("-", "done", "Two lots merged. TODO-3 and issue 103 remain outside the signed queue. "
                + " · ".join([*budget, "signed allow_unknown_cost: true"]))
            return


def full(box, world):
    repo = box / "repo"
    campaign = repo / "docs/campaigns" / SLUG
    campaign.mkdir(parents=True)
    kit = box / "kit"
    for directory in ("bin", "commands", "tests"):
        (kit / directory).mkdir(parents=True)
    for name in ("sdd", "sdd-worker", "sdd-worker-ahead", "sdd-plan-codex", "sdd-codex",
                 "sdd-coordination.py", "sdd-plan-readback.py"):
        shutil.copy2(ROOT / "bin" / name, kit / "bin")
    anchor_helper = ROOT / "bin/sdd-plan-anchors.py"
    if anchor_helper.exists():
        shutil.copy2(anchor_helper, kit / "bin")
    for directory in ("templates", "agents", "config"):
        (kit / directory).symlink_to(ROOT / directory, target_is_directory=True)
    shutil.copy2(ROOT / "commands/sdd-worker.md", kit / "commands")
    for name in ("check-checkpoint.sh", "isolate-git.sh", "pool.sh"):
        shutil.copy2(ROOT / "tests" / name, kit / "tests")
    stubs = box / "stubs"
    stubs.mkdir()
    for name in ("codex", "gh", "pager", "date"):
        entry = stubs / name
        entry.write_text(f"#!/bin/sh\nexec /usr/bin/python3 {shlex.quote(str(Path(__file__).resolve()))} "
                         f"full-{name} {shlex.quote(str(box))} \"$@\"\n")
        entry.chmod(0o700)
    for name in ("claude", "jira", "acli", "curl", "wget"):
        entry = stubs / name
        entry.write_text("#!/bin/sh\nexit 97\n")
        entry.chmod(0o700)

    env = {key: os.environ[key] for key in ("LANG", "TZ") if key in os.environ}
    skills = box / "no-skills"
    skills.mkdir()
    env.update(HOME=str(box), PATH=f"{stubs}:/usr/bin:/bin", HEADLESS_FIXTURE=str(box),
               SDD_STATE_DIR=str(box / "state"), GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1",
               SDD_SKILLS_ROOT=str(skills), SDD_PHASE_PROGRESS="off", NO_COLOR="1",
               GIT_AUTHOR_NAME="Fixture", GIT_AUTHOR_EMAIL="fixture@example.invalid",
               GIT_COMMITTER_NAME="Fixture", GIT_COMMITTER_EMAIL="fixture@example.invalid")
    def git(*argv, **kwargs):
        return fixture_git(*argv, cwd=repo, env=env, **kwargs)

    (box / "world").write_text(world)
    (box / "events").touch()
    (campaign / "journal.md").touch()
    (repo / ".sdd").mkdir()
    review_skill = repo / ".agents/skills/codereview"
    review_skill.mkdir(parents=True)
    (review_skill / "SKILL.md").write_text("# Fixture review skill\n")
    (repo / ".gitignore").write_text(".sdd/logs/\n.sdd/cache/\n")
    (repo / ".sdd/config.sh").write_text("""PROJECT_NAME=fixture
DEFAULT_BRANCH=main
TEST_CMD="bash smoke.sh"
JIRA_ENABLED=false
ADR_CHECK=off
ON_ESCALATION_CMD=pager
""")
    (repo / "smoke.sh").write_text("""#!/bin/sh
set -eu
test -r TODO.md
if [ -f effect-L1 ]; then test "$(cat effect-L1)" = "validated effect L1"; fi
if [ -f effect-L2 ]; then test "$(cat effect-L2)" = "validated effect L2"; fi
""")
    initial_todo = "".join(f"- [ ] TODO-{n}\n" for n in (1, 2, 3))
    (repo / "TODO.md").write_text(initial_todo)
    (campaign / "campaign.md").write_text(f"""---
campaign: {SLUG}
harness: codex
plan_model: {PLAN_MODEL}
exec_model: {FULL_MODEL}
---
## Lotes

| Lot | Ceiling |
|---|---|
| L1 | full |
| L2 | full |

### L1
Resolve TODO-1 and issue 101.

### L2
Resolve TODO-2 and issue 102.
""")
    expires = call("/usr/bin/date", "-d", "+2 hours", "+%Y-%m-%d %H:%M").stdout.strip()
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
    request = box / "owner-request.md"
    request.write_text("# Owner request\n\nPlan L2 while L1 executes.\n")
    (box / "resume").write_text(f"ahead-request: {SLUG} {request}#owner-request\n")
    state_file = box / "github.json"
    initial_issues = {str(n): "OPEN" for n in (101, 102, 103)}
    state_file.write_text(json.dumps(dict(prs={}, statuses={}, requests={}, issues=initial_issues)))
    git("init", "-qb", "main")
    call(kit / "bin/sdd-worker", "delegate", campaign, cwd=repo, env=env, input="y\n")
    git("add", ".")
    git("commit", "-qm", "Seed delegated fixture")
    origin = box / "origin.git"
    git("clone", "--quiet", "--bare", ".", origin)
    git("remote", "add", "origin", origin)
    git("fetch", "--quiet", "origin")
    git("worktree", "add", "-qb", "lot-one", box / "lot-one")

    ledger = box / "state/autonomy-log.jsonl"
    ledger.parent.mkdir(exist_ok=True)
    with ledger.open("a") as output:
        print(json.dumps(dict(event="close", repo=str(repo), campaign=SLUG, cost_usd=1.23)), file=output)

    launched = call(kit / "bin/sdd-worker", "headless", campaign, cwd=repo, env=env, check=False,
                    stdin=subprocess.DEVNULL, start_new_session=True)
    assert launched.returncode == 0, launched.stderr
    pid = int(re.search(r"\bsupervisor=(\d+)", launched.stdout)[1])
    log = Path(launched.stdout.split("log=", 1)[1].strip())
    fd = os.pidfd_open(pid)

    def ended():
        return bool(select.select([fd], [], [], 0)[0])

    def running_until(probe, label):
        wait_for(lambda: probe() or ended(), label, 270)
        assert probe(), f"{label}: the campaign ended early"

    try:
        running_until((box / "draft-ready").exists, "real planner while EXEC1 is held")
        started, = events(box, "plan-start")
        execution, = events(box, "exec-start")
        os.kill(started["runner"], 0)
        assert started["cwd"] != execution["cwd"]
        assert list((repo / ".git/sdd-worker-ahead").iterdir()) == [
            repo / ".git/sdd-worker-ahead" / f"{SLUG}-ahead-l2"
        ]
        assert [row["lot"] for row in events(box, "approved")] == ["L1"]
        assert not events(box, "exec-return")
        (box / "release-exec").touch()
        if world in {"expired", "no-receipt"}:
            running_until(lambda: events(box, "stale-receipt"), "receipt on the old head")
            delta = 10800 if world == "expired" else 3660
            (box / "next-clock").write_text(str(int(time.time()) + delta))
            (box / "next-clock").replace(box / "clock")
        # 67 s with a load of 12 on 20 cores; past 100 s with a load of 57 (2026-12-23), so eight times
        # the first. It returns as soon as the campaign ends, and only a hang pays the whole of it.
        wait_for(ended, "campaign supervisor exit", 540)
        trace = [json.loads(line) for line in (box / "events").read_text().splitlines()]
        assert trace.index(execution) < trace.index(started) < next(
            index for index, row in enumerate(trace) if row["kind"] == "exec-return"
        )
        state = json.loads(state_file.read_text())
        if world == "positive":
            assert len(events(box, "exec-start")) == 2
            assert [(row["lot"], row["answer"]) for row in events(box, "answer")] == [(1, CHOICE), (2, CHOICE)]
            recovered, = events(box, "answer-recovered")
            assert recovered["lot"] == 2
            prs = state["prs"]
            assert [prs[str(pr)]["headRefName"] for pr in (1, 2, 3)] == [
                "lot-one", "chore/postmerge-1", f"plan/{SLUG}-ahead-l2",
            ]
            merges = [row for row in events(box, "mutation") if row["act"] == "merge"]
            assert [row["pr"] for row in merges] == ["1", "2", "3"]
            for record in merges:
                pr = prs[record["pr"]]
                assert pr["state"] == "MERGED" and pr["mergeCommit"]["oid"] == record["merge"]
                assert state["requests"][record["pr"]] == record["head"]
                assert state["statuses"][record["head"]][0]["state"] == "success"
                assert CHOICE in pr["body"]
                assert fixture_git("--git-dir", origin, "rev-parse", f"{record['merge']}^2", env=env) == record["head"]
            assert git("ls-remote", "origin", "refs/heads/main").split()[0] == merges[-1]["merge"]
            for lot in (1, 2):
                effect = fixture_git("--git-dir", origin, "show", f"main:effect-L{lot}", env=env)
                assert effect == f"validated effect L{lot}"
            todo = fixture_git("--git-dir", origin, "show", "main:TODO.md", env=env)
            assert todo.splitlines() == ["- [x] TODO-1", "- [x] TODO-2", "- [ ] TODO-3"], todo
            issues = json.loads(call(stubs / "gh", "issue", "list", cwd=repo, env=env).stdout)
            assert issues == [{"number": n, "state": state} for n, state in
                              ((101, "CLOSED"), (102, "CLOSED"), (103, "OPEN"))]
            journal = (campaign / "journal.md").read_text()
            assert journal.count("intent=pending") == 2
            assert journal.count("followup=pending") == 1 and "pr=2 review=done" in journal
            assert "followup=none — no base work remains" in journal and "TODO-3 and issue 103" in journal
            for record in (merges[0], merges[2]):
                identity = f"pr={record['pr']} merge_sha={record['merge']} repo=fixture/local head={record['head']}"
                assert identity in journal, identity
            final_report = journal.splitlines()[-1]
            budget = call(kit / "bin/sdd-worker", "budget", campaign, cwd=repo, env=env).stdout.splitlines()
            assert budget[0].startswith("campaign known US$ 1.23 of 10.00"), budget
            assert budget[0] in final_report and budget[1] in final_report, final_report
            ledger_rows = [json.loads(line) for line in ledger.read_text().splitlines()]
            unknown = sum(row.get("campaign") == SLUG and row.get("cost_usd") is None
                          and row.get("event") in {"session", "codex_plan_usage"}
                          for row in ledger_rows)
            assert unknown > 0 and f"; {unknown} unknown session(s);" in final_report, final_report
            assert "signed allow_unknown_cost: true" in final_report, final_report
            print("  ok    final report records known spend and signed cost exception")
            assert all("status: done" in (campaign / f"handoff-L{n}.md").read_text() for n in (1, 2))
            assert not (box / "mailbox").exists()
            print("  ok    EXEC1 < PLAN2 < EXEC1 exit, two mission PRs, independent follow-up and reconciled queue",
                  flush=True)
            for record in merges:
                print(f"        #{record['pr']} reviewed={record['head']} merged={record['merge']}", flush=True)
        elif world == "ambiguous":
            boundary, = events(box, "merge-read-blocked")
            assert state == boundary["state"] and fixture_git("--git-dir", origin, "show-ref",
                                                               env=env) == boundary["refs"]
            assert all(row["kind"] != "mutation" for row in trace[trace.index(boundary) + 1:])
            assert state["issues"] == initial_issues and list(state["prs"]) == ["1"]
            merged, = [row for row in events(box, "mutation") if row["act"] == "merge"]
            why = f"postmerge: cannot confirm merge intent for fixture/local#1 on {merged['head']}"
            journal = (campaign / "journal.md").read_text()
            intent, = [line for line in journal.splitlines() if " · merge · " in line]
            assert f"intent=pending repo=fixture/local pr=1 head={merged['head']} " in intent, intent
            assert f" · L1 · postmerge · merge-unconfirmed (rc 3) — {why}" in journal
            notice, = [json.loads(line) for line in (box / "mailbox").read_text().splitlines()]
            assert notice == dict(zip(PAGER_FIELDS, ("fixture", "20261201-lot-one", "postmerge",
                                                    "merge-unconfirmed", why))), notice
            handoff = (campaign / "handoff-L1.md").read_text()
            assert "status: blocked" in handoff and why in handoff
            assert not (campaign / "handoff-L2.md").exists()
            assert [row["lot"] for row in events(box, "approved")] == ["L1"]
            print("  ok    ambiguous merge recovery retains the intent and stops before another mutation")
        else:
            boundary = next(index for index, row in enumerate(trace) if row["kind"] == "stale-receipt")
            assert all(row["kind"] != "mutation" for row in trace[boundary + 1:]), trace[boundary + 1:]
            receipt_boundary = trace[boundary]
            assert state == receipt_boundary["state"] and fixture_git(
                "--git-dir", origin, "show-ref", env=env
            ) == receipt_boundary["refs"], "remote changed after the blocked receipt boundary"
            assert state["issues"] == initial_issues and state["prs"]["1"]["state"] == "OPEN"
            expected = "delegation-expired" if world == "expired" else "no-receipt"
            notice, = [json.loads(line) for line in (box / "mailbox").read_text().splitlines()]
            assert notice["SDD_REASON"] == expected and notice["SDD_PHASE"] == "review", notice
            assert notice["SDD_PROJECT"] == "fixture" and notice["SDD_MISSION"] == "20261201-lot-one"
            why = notice["SDD_GATE_WHY"]
            if world == "expired":
                assert "expired:" in why, why
            else:
                old_head = state["prs"]["1"]["opened_head"]
                current_head = state["requests"]["1"]
                assert why.startswith("not-ready codex:") and old_head in why and current_head in why, why
            assert f"{expected} (rc 1) — {why}" in (campaign / "journal.md").read_text()
            assert f"{expected} — {why}" in (campaign / "handoff-L1.md").read_text()
            assert not (campaign / "handoff-L2.md").exists()
            print(f"  ok    {expected} during wait, delivered notice and zero subsequent remote mutations", flush=True)
    except Exception:
        print(log.read_text(), file=sys.stderr)
        for runner_log in box.glob("run-*.log"):
            print(runner_log.read_text(), file=sys.stderr)
        raise
    finally:
        (box / "release-exec").touch()
        try:
            if not ended():
                signal.pidfd_send_signal(fd, signal.SIGTERM)
                assert select.select([fd], [], [], 20)[0], "fixture supervisor did not stop"
        finally:
            os.close(fd)


def full_external(mode, box, arguments):
    if mode == "full-codex":
        return full_codex(box, arguments)
    if mode == "full-gh":
        return full_remote(box, arguments)
    if mode == "full-pager":
        return external("fixture-pager", arguments)
    if mode == "full-date":
        clock = box / "clock"
        reading = "+%Y-%m-%d %H:%M" if (box / "world").read_text() == "expired" else "+%s"
        if clock.is_file() and arguments == [reading]:
            arguments = ["-d", "@" + clock.read_text(), *arguments]
        os.execv("/usr/bin/date", ["date", *arguments])
    raise AssertionError(mode)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("check-worker-headless.py requires Python assertions enabled")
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
    elif mode == "full" and not arguments:
        for world in ("positive", "expired", "no-receipt", "ambiguous"):
            with tempfile.TemporaryDirectory(prefix=f"sdd-worker-full-{world}-") as tmp:
                full(Path(tmp), world)
    elif mode.startswith("full-"):
        box, *arguments = arguments
        full_external(mode, Path(box), arguments)
    elif mode == "fixture-stop":
        stop_probe(arguments)
    elif mode.startswith("fixture-"):
        external(mode, arguments)
    else:
        raise SystemExit("usage: check-worker-headless.py lifecycle|full")
