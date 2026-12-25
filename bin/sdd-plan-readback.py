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
FIX_ROW = re.compile(r"^[ \t]*\|[ \t]*([FR][0-9]+)[ \t]*\|")


def read_plain(path):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"expected a regular plan file: {path.name}")
    return path.read_text(encoding="utf-8")


def normalized_mission(text, *, ticket_assigned=False, legacy=False):
    sections = text.split("---\n", 2)
    if len(sections) != 3 or sections[0]:
        raise ValueError("the mission must begin with frontmatter")
    frontmatter = sections[1]
    if re.findall(r"(?m)^[ \t]*plan_readback:[ \t]*(.*)$", frontmatter) != ["v1"]:
        raise ValueError("the mission must declare plan_readback: v1 once")
    frontmatter = re.sub(r"(?m)^[ \t]*aprovacao:[^\n]*\n", "", frontmatter)
    if not legacy:
        branches = list(re.finditer(r"(?m)^[ \t]*branch:[ \t]*([^\n]*)$", frontmatter))
        if len(branches) == 1:
            branch = branches[0]
            placeholder = branch[1].strip().strip("'\"").startswith("<")
            if placeholder or ticket_assigned:
                frontmatter = frontmatter[:branch.start()] + "branch: <ticket>" + frontmatter[branch.end():]
    before, heading, after = sections[2].partition("## Gate PLAN-AUTO\n")
    if not heading:
        raise ValueError("the mission needs its Gate PLAN-AUTO table")
    table, separator, rest = after.partition("\n## ")
    table, count = re.subn(r"(?m)^\|[ \t]*c[ \t]*\|[^\n]*\n?", "", table)
    if count != 1:
        raise ValueError("the PLAN-AUTO table needs one criterion c")
    return frontmatter + "---\n" + before + heading + table + separator + rest


def normalized_checkpoint(text, *, legacy=False, fix_spacing="keep", approved_fixes=()):
    if not legacy:
        sections = text.split("---\n", 2)
        if len(sections) == 3 and not sections[0]:
            frontmatter = re.sub(r"(?m)^[ \t]*atualizado:[^\n]*\n", "", sections[1])
            text = "---\n" + frontmatter + "---\n" + sections[2]
    source_lines = text.splitlines(keepends=True)
    lines = []
    protected_until = 0
    for index, line in enumerate(source_lines):
        fix = FIX_ROW.match(line)
        if fix:
            if fix[1] in approved_fixes:
                protected_until = len(lines)
                continue
            if fix_spacing == "all":
                while len(lines) > protected_until and not lines[-1].strip():
                    lines.pop()
            elif fix_spacing == "one" and index and not source_lines[index - 1].strip():
                lines.pop()
            continue
        if re.match(r"^[ \t]*\|[ \t]*I[0-9]+[ \t]*\|", line):
            cells = line.rsplit("|", 3)
            if len(cells) != 4:
                raise ValueError("a checkpoint row has no status or commit")
            line = cells[0] + "| pending | — |\n"
        lines.append(line)
    return "".join(lines)


def read_plan(folder):
    return {name: read_plain(folder / name) for name in FILES}


def fingerprint(artifacts, *, ticket_assigned=False, legacy=False, fix_spacing="keep", fix_inventory=""):
    approved_fixes = fix_inventory.removeprefix("approved_fixes: ").strip().split(",")
    checks = (
        lambda text: normalized_mission(text, ticket_assigned=ticket_assigned, legacy=legacy),
        lambda text: text,
        lambda text: normalized_checkpoint(text, legacy=legacy, fix_spacing=fix_spacing,
                                           approved_fixes=approved_fixes),
    )
    digest = hashlib.sha256()
    digest.update(fix_inventory.encode("ascii"))
    for name, normalize in zip(FILES, checks):
        value = normalize(artifacts[name]).encode("utf-8")
        digest.update(name.encode("ascii"))
        digest.update(len(value).to_bytes(8, "big"))
        digest.update(value)
    return digest.hexdigest()


def replace_file(path, text):
    pending = None
    try:
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as result:
            pending = Path(result.name)
            result.write(text)
        os.chmod(pending, 0o644)
        pending.replace(path)
    finally:
        if pending is not None:
            pending.unlink(missing_ok=True)


def receipt_header(digest, fix_inventory=""):
    return f"# Leitura independente\n\nplan_sha256: {digest}\n{fix_inventory}verdict: "


def record(folder, expected, assessment):
    verdict, _, proof = assessment.strip().partition("\n")
    if verdict not in {"APTO", "LACUNA"} or (verdict == "APTO" and not proof.strip()):
        raise ValueError("the independent reading must report APTO with the evidence for I1")
    artifacts = read_plan(folder)
    if fingerprint(artifacts) != expected:
        raise ValueError("the plan changed during the independent reading")
    if verdict == "LACUNA":
        replace_file(folder / RECEIPT, receipt_header(expected) + "LACUNA\n")
        return False
    fix_ids = sorted({fix[1] for line in artifacts["checkpoint.md"].splitlines()
                      if (fix := FIX_ROW.match(line))})
    fix_inventory = f"approved_fixes: {','.join(fix_ids)}\n"
    digest = fingerprint(artifacts, fix_inventory=fix_inventory)
    receipt = f"{receipt_header(digest, fix_inventory)}APTO\n\n{proof.strip()}\n"
    replace_file(folder / RECEIPT, receipt)
    verify(folder)
    return True


def verify(folder, *, ticket_assigned=False):
    artifacts = read_plan(folder)
    receipt = folder / RECEIPT
    if not receipt.is_file():
        raise ValueError(f"missing {RECEIPT}; obtain a fresh independent reading of I1")
    text = read_plain(receipt)
    inventory = re.match(r"# Leitura independente\n\nplan_sha256: [0-9a-f]{64}\n(approved_fixes: [FR0-9,]*\n)", text)
    fix_inventory = inventory[1] if inventory else ""
    modes = [{}, {"legacy": True}]
    if ticket_assigned:
        modes.append({"ticket_assigned": True})
    # Only fix rows added since approval can have a new separator. Legacy receipts have no inventory.
    # Try keeping the spacing, removing all blank lines, or removing one before each new fix block.
    # Some mixed layouts still require removing the added spacing or recording a new receipt.
    expected = [fingerprint(artifacts, fix_spacing=spacing, fix_inventory=fix_inventory, **mode)
                for spacing in ("keep", "all", "one") for mode in modes]
    for digest in expected:
        header = receipt_header(digest, fix_inventory)
        if text.startswith(header + "LACUNA\n"):
            raise ValueError("the independent reading reported LACUNA; repair the draft and obtain a new reading")
        passed = header + "APTO\n\n"
        if text.startswith(passed) and text[len(passed):].strip():
            return
    raise ValueError("the receipt does not attest to this version of the plan")



def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("snapshot", "record", "check"))
    parser.add_argument("folder", type=Path)
    parser.add_argument("expected", nargs="?")
    parser.add_argument("--ticket-assigned", action="store_true")
    args = parser.parse_args()
    if args.mode == "snapshot":
        artifacts = read_plan(args.folder)
        print(json.dumps({"fingerprint": fingerprint(artifacts), "artifacts": artifacts}, ensure_ascii=False))
    elif args.mode == "record":
        if not record(args.folder, args.expected, sys.stdin.read()):
            parser.exit(3, "LACUNA: repair the draft and obtain a new independent reading\n")
        print(args.folder / RECEIPT)
    else:
        verify(args.folder, ticket_assigned=args.ticket_assigned)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(str(error))
