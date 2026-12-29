#!/usr/bin/env python3
"""Record local plan anchors at approval and verify them before the first EXEC."""
import argparse
import hashlib
from itertools import islice
import json
import os
from pathlib import Path
import re
from runpy import run_path
import signal
import subprocess
import sys
import tempfile
import time


RECEIPT = "04-ancoras-aprovadas.json"
START = "<!-- sdd:plan-anchors-v1 -->"
END = "<!-- /sdd:plan-anchors-v1 -->"


def git(root, *args):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    result = subprocess.run(
        ["git", "-C", str(root), "--no-replace-objects", *args],
        env=env, capture_output=True,
    )
    if result.returncode:
        raise ValueError("Git could not verify the approved anchor source")
    return result.stdout


def digest(data):
    return hashlib.sha256(data).hexdigest()


def normalize_eol(data):
    return data.replace(b"\r\n", b"\n")


def read_regular(path):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"{path.name}: expected a regular file")
    return path.read_bytes()


def write_json(path, value):
    tmp = None
    try:
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as out:
            tmp = Path(out.name)
            json.dump(value, out, ensure_ascii=False, sort_keys=True)
            out.write("\n")
            out.flush()
            os.fsync(out.fileno())
        tmp.replace(path)
        parent = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(parent)
        finally:
            os.close(parent)
    finally:
        if tmp is not None:
            tmp.unlink(missing_ok=True)


def without_examples(text):
    prose = []
    fence = ""
    for line in text.splitlines(keepends=True):
        marker = re.match(r"^[ \t]*(`{3,}|~{3,})([^\n]*)", line)
        if fence:
            if marker and marker[1].startswith(fence) and not marker[2].strip():
                fence = ""
        elif marker and (marker[1][0] == "~" or "`" not in marker[2]):
            fence = marker[1]
        else:
            prose.append(line)
    return "".join(prose)


def local_citations(prose, root):
    prose = re.sub(r"(?s)<!--.*?-->", "", prose)
    inline = r"\x60([^:\x60\n]+):([1-9][0-9]*)\x60"
    path = r"(?<![\w./:@-])((?:[\w.-]+/)+[\w.-]+|[\w-]+\.[\w.-]+):([1-9][0-9]*)\b"
    plain = re.sub(r"\x60[^\x60\n]*\x60", "", prose)
    return {
        (name, int(number))
        for name, number in re.findall(inline, prose) + re.findall(path, plain)
        if not Path(name).is_absolute() and ".." not in Path(name).parts
        and ("/" in name or re.fullmatch(r"\.[A-Za-z][A-Za-z0-9_-]*", Path(name).suffix)
             or (root / name).is_file())
    }


def declarations(plan, require_block, root):
    text = without_examples(plan.decode("utf-8"))
    context = re.search(r"(?ms)^## Contexto verificado[^\n]*\n(.*?)(?=^## |\Z)", text)
    if not require_block and "sdd:plan-anchor" not in text:
        if not local_citations(context[1] if context else text, root):
            return []
    if not context:
        raise ValueError("missing the verified context in 01-plano.md")
    lines = context[1].splitlines()
    if lines.count(START) != 1 or lines.count(END) != 1 or lines.index(START) >= lines.index(END):
        raise ValueError("the verified context needs one local anchor block")
    start, end = lines.index(START), lines.index(END)
    anchors = []
    for line in lines[start + 1:end]:
        if not line.strip():
            continue
        match = re.fullmatch(r"sdd:plan-anchor (.+):([1-9][0-9]*)", line)
        if not match:
            raise ValueError("expected sdd:plan-anchor PATH:LINE in the local anchor block")
        name, number = match[1], int(match[2])
        path = Path(name)
        if path.is_absolute() or ".." in path.parts or str(path) != name or ".git" in path.parts:
            raise ValueError("anchor paths must be repository-relative files")
        anchors.append([name, number])
    declared = {(name, number) for name, number in anchors}
    if len(declared) != len(anchors):
        raise ValueError("the local anchor block contains a duplicate")
    missing = local_citations("\n".join(lines[:start] + lines[end + 1:]), root) - declared
    if missing:
        name, number = min(missing)
        raise ValueError(f"{name}:{number}: local line citation has no anchor declaration")
    return anchors


def file_lines(content):
    lines = normalize_eol(content).split(b"\n")
    if lines[-1] == b"":
        lines.pop()
    return lines


def approval_field(content):
    lines = file_lines(content)
    if lines and lines[0] == b"---":
        for number, line in enumerate(lines[1:], 2):
            if line == b"---":
                break
            key, separator, _ = line.partition(b":")
            if separator and key.strip(b" \t") == b"aprovacao":
                return number


def diagnostic_line(line, approved):
    if line is None:
        return "end of file"
    if not line:
        return "blank line"
    excerpt = line.decode("utf-8", errors="replace")
    secret_hint = r"(?i)secret|token|senha|password|credential|authorization|api[_ -]?key|bearer|cookie|private key"
    if (line in approved and 0 < len(line) <= 120 and excerpt.isprintable()
            and "\ufffd" not in excerpt and not re.search(secret_hint, excerpt)
            and not re.search(r"[A-Za-z0-9_+/=-]{24,}", excerpt)):
        return repr(excerpt)
    return f"sha256 {digest(line)}"


def check_lines(root, receipt):
    head = receipt["head"]
    sources = {}
    for name, number in receipt["anchors"]:
        path = root / name
        if path.resolve() != path or not path.is_file():
            raise ValueError(f"{name}:{number}: the local anchor file is missing or redirected")
        if name not in sources:
            expected = file_lines(git(root, "show", f"{head}:{name}"))
            found = file_lines(path.read_bytes())
            sources[name] = expected, found
        expected, found = sources[name]
        if number > len(expected) or not expected[number - 1].strip():
            raise ValueError(f"{name}:{number}: no evidence on that line in the approved Git object")
        line = expected[number - 1]
        actual = found[number - 1] if number <= len(found) else None
        if line == actual:
            continue
        positions = [index for index, value in enumerate(found, 1) if value == line]
        hint = f"; the expected line now appears at line {positions[0]}" if len(positions) == 1 else ""
        predicted = diagnostic_line(line, expected)
        observed = diagnostic_line(actual, expected)
        raise ValueError(f"{name}:{number}: expected {predicted}, found {observed}{hint}")


def previous_launch(marker, root, mission):
    if not marker.is_file():
        return False
    data = json.loads(read_regular(marker))
    if data.get("started") is True:
        return True
    previous = root / data["stream"]
    allowed = root / ".sdd/logs" / mission.name
    if previous.resolve() != previous or previous.parent != allowed or not previous.is_file():
        return False
    with previous.open(encoding="utf-8") as events:
        for line in islice(events, 24):
            try:
                event = json.loads(line)
            except json.JSONDecodeError:
                continue
            if isinstance(event, dict) and event.get("type") == "system" and event.get("subtype") == "init":
                return True
    return False


def relay_launch(marker, source):
    observed = False
    for line in source:
        if not observed:
            try:
                event = json.loads(line)
            except ValueError:
                event = {}
            if isinstance(event, dict) and event.get("type") == "system" and event.get("subtype") == "init":
                write_json(marker, {"started": True})
                observed = True
        sys.stdout.buffer.write(line)
        sys.stdout.buffer.flush()


def relay_provider(marker, command):
    path = Path(__file__).with_name("sdd-coordination.py")
    coordination = run_path(str(path))
    coordination["subreaper"]()
    provider = subprocess.Popen(command, stdout=subprocess.PIPE)
    try:
        with provider.stdout as source:
            relay_launch(marker, source)
    except BaseException:
        stopped = {"number": signal.SIGTERM, "time": time.monotonic(), "timed_out": False}
        provider.returncode = coordination["wait_family"](provider.pid, stopped)
        raise
    rc = provider.wait()
    return rc if rc >= 0 else 128 - rc


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("record", "check", "start", "relay"))
    parser.add_argument("root", type=Path)
    parser.add_argument("mission", type=Path)
    parser.add_argument("block", choices=("required", "optional"))
    parser.add_argument("stream", type=Path, nargs="?")
    parser.add_argument("--approval-adr", nargs=3, action="append", default=[],
                        metavar=("PATH", "STATUS_PREFIX", "PROPOSED"))
    parser.add_argument("--human-approval", action="store_true")
    argv = sys.argv[1:]
    command = []
    if argv[:1] == ["relay"] and "--" in argv:
        separator = argv.index("--")
        command = argv[separator + 1:]
        argv = argv[:separator]
        if not command:
            parser.error("an executable is required after --")
    args = parser.parse_args(argv)
    root, mission = args.root.resolve(), args.mission.resolve()
    relative = mission.relative_to(root)
    if not relative.parts or ".git" in relative.parts:
        raise ValueError("the mission must be in the target checkout")
    plan = normalize_eol(read_regular(mission / "01-plano.md"))
    anchors = declarations(plan, args.block == "required", root)
    path = mission / RECEIPT
    if args.action == "record":
        if args.human_approval:
            name = (relative / "00-missao.md").as_posix()
            if any(anchor == name for anchor, _ in anchors):
                number = approval_field(read_regular(root / name))
                if [name, number] in anchors:
                    raise ValueError(
                        f"{name}:{number}: choose an anchor outside the mission approval field that approval updates"
                    )
        for name, prefix, proposed in args.approval_adr:
            name = (root / name).resolve(strict=True).relative_to(root).as_posix()
            if any(path == name for path, _ in anchors):
                for number, line in enumerate(file_lines(read_regular(root / name)), 1):
                    if line.startswith(prefix.encode()):
                        if line.startswith((prefix + proposed).encode()) and [name, number] in anchors:
                            raise ValueError(
                                f"{name}:{number}: choose an anchor outside the ADR status line that approval updates"
                            )
                        break
        head = git(root, "rev-parse", "--verify", "HEAD^{commit}").decode().strip()
        receipt = {"head": head, "plan": digest(plan), "anchors": anchors}
        check_lines(root, receipt)
        write_json(path, receipt)
        return

    receipt_name = (relative / RECEIPT).as_posix()
    raw = normalize_eol(read_regular(path))
    if normalize_eol(git(root, "show", f"HEAD:{receipt_name}")) != raw:
        raise ValueError("the anchor receipt must be part of the approved checkout")
    receipt = json.loads(raw)
    if not re.fullmatch(r"[a-f0-9]{40}|[a-f0-9]{64}", receipt["head"]) \
            or receipt["anchors"] != anchors or receipt["plan"] != digest(plan):
        raise ValueError("the anchor receipt belongs to a different plan")
    common_dir = os.fsdecode(git(root, "rev-parse", "--git-common-dir")).removesuffix("\n")
    if not common_dir:
        raise ValueError("cannot identify the checkout Git common directory")
    common = (root / common_dir).resolve(strict=True)
    approval = git(root, "--literal-pathspecs", "log", "-1", "--format=%H", "HEAD", "--", receipt_name).strip()
    if not re.fullmatch(rb"[a-f0-9]{40}|[a-f0-9]{64}", approval):
        raise ValueError("cannot identify the Git commit that recorded the anchor approval")
    # A first launch belongs to one mission and one approval commit.
    marker_id = digest(os.fsencode(relative) + b"\0" + approval + b"\0" + raw)
    marker = common / "sdd-plan-anchor-starts" / f"{marker_id}.json"
    if marker.parent.is_symlink():
        raise ValueError("the checkout anchor proof directory is redirected")
    if args.action == "relay":
        if args.stream is None:
            raise ValueError("cannot identify the first EXEC stream")
        pending = json.loads(read_regular(marker))
        if pending.get("stream") != str(args.stream.relative_to(root)):
            raise ValueError("the first EXEC stream does not match its pending receipt")
        if command:
            return relay_provider(marker, command)
        relay_launch(marker, sys.stdin.buffer)
        return
    if previous_launch(marker, root, mission):
        return
    check_lines(root, receipt)
    if args.action == "start":
        if args.stream is None or args.stream.parent != root / ".sdd/logs" / mission.name:
            raise ValueError("cannot identify the first EXEC stream")
        marker.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        write_json(marker, {"stream": str(args.stream.relative_to(root))})
        print("relay")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"plan anchors: {error}", file=sys.stderr)
        sys.exit(125 if sys.argv[1:2] == ["relay"] and "--" in sys.argv[2:] else 1)
