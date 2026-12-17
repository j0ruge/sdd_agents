#!/usr/bin/env python3
"""Bind an independent planner readback to the three artifacts it examined."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import tempfile


RECEIPT = "03-leitura-independente.md"
FILES = ("00-missao.md", "01-plano.md", "checkpoint.md")


def read_plain(path):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"expected a regular plan file: {path.name}")
    return path.read_text(encoding="utf-8")


def normalized_mission(text):
    sections = text.split("---\n", 2)
    if len(sections) != 3 or sections[0]:
        raise ValueError("the mission must begin with frontmatter")
    frontmatter = sections[1]
    if re.findall(r"(?m)^[ \t]*plan_readback:[ \t]*(.*)$", frontmatter) != ["v1"]:
        raise ValueError("the mission must declare plan_readback: v1 once")
    frontmatter = re.sub(r"(?m)^[ \t]*aprovacao:[^\n]*\n", "", frontmatter)
    before, heading, after = sections[2].partition("## Gate PLAN-AUTO\n")
    if not heading:
        raise ValueError("the mission needs its Gate PLAN-AUTO table")
    table, separator, rest = after.partition("\n## ")
    table, count = re.subn(r"(?m)^\|[ \t]*c[ \t]*\|[^\n]*\n?", "", table)
    if count != 1:
        raise ValueError("the PLAN-AUTO table needs one criterion c")
    return frontmatter + "---\n" + before + heading + table + separator + rest


def normalized_checkpoint(text):
    lines = []
    for line in text.splitlines(keepends=True):
        if re.match(r"^\|[ \t]*[FR][0-9]+[ \t]*\|", line):
            continue
        if re.match(r"^\|[ \t]*I[0-9]+[ \t]*\|", line):
            cells = line.rsplit("|", 3)
            if len(cells) != 4:
                raise ValueError("a checkpoint row has no status or commit")
            line = cells[0] + "| pending | — |\n"
        lines.append(line)
    return "".join(lines)


def read_plan(folder):
    return {name: read_plain(folder / name) for name in FILES}


def fingerprint(artifacts):
    checks = (normalized_mission, lambda text: text, normalized_checkpoint)
    digest = hashlib.sha256()
    for name, normalize in zip(FILES, checks):
        value = normalize(artifacts[name]).encode("utf-8")
        digest.update(name.encode("ascii"))
        digest.update(len(value).to_bytes(8, "big"))
        digest.update(value)
    return digest.hexdigest()


def replace_file(path, text):
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as result:
        pending = Path(result.name)
        result.write(text)
    try:
        os.chmod(pending, 0o644)
        pending.replace(path)
    finally:
        pending.unlink(missing_ok=True)


def record(folder, expected, assessment):
    verdict, _, proof = assessment.strip().partition("\n")
    if verdict != "APTO" or not proof.strip():
        raise ValueError("the independent reading must report APTO with the evidence for I1")
    artifacts = read_plan(folder)
    if fingerprint(artifacts) != expected:
        raise ValueError("the plan changed during the independent reading")
    mission = folder / FILES[0]
    updated, count = re.subn(
        r"(?m)^(\|[ \t]*c[ \t]*\|[^|\n]+\|)[^\n]*$",
        r"\1 ✅ | Parecer independente em " + RECEIPT + " |",
        artifacts[FILES[0]],
    )
    if count != 1:
        raise ValueError("the PLAN-AUTO table needs one criterion c")
    receipt = f"# Leitura independente\n\nplan_sha256: {expected}\nverdict: APTO\n\n{proof.strip()}\n"
    replace_file(folder / RECEIPT, receipt)
    replace_file(mission, updated)
    verify(folder)


def verify(folder):
    artifacts = read_plan(folder)
    expected = fingerprint(artifacts)
    receipt = folder / RECEIPT
    if not receipt.is_file():
        raise ValueError(f"missing {RECEIPT}; obtain a fresh independent reading of I1")
    text = read_plain(receipt)
    header = f"# Leitura independente\n\nplan_sha256: {expected}\nverdict: APTO\n\n"
    if not text.startswith(header) or not text[len(header):].strip():
        raise ValueError("the receipt does not attest to this version of the plan")
    if not re.search(r"(?m)^\|[ \t]*c[ \t]*\|[^|\n]+\|[ \t]*✅[ \t]*\|",
                     artifacts[FILES[0]]):
        raise ValueError("criterion c has no recorded independent approval")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("snapshot", "record", "check"))
    parser.add_argument("folder", type=Path)
    parser.add_argument("expected", nargs="?")
    args = parser.parse_args()
    if args.mode == "snapshot":
        artifacts = read_plan(args.folder)
        print(json.dumps({"fingerprint": fingerprint(artifacts), "artifacts": artifacts}, ensure_ascii=False))
    elif args.mode == "record":
        record(args.folder, args.expected, sys.stdin.read())
        print(args.folder / RECEIPT)
    else:
        verify(args.folder)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(str(error))

