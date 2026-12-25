#!/usr/bin/env python3
"""Compare DOCS checklist rows with a Markdown reference parser.

Generator ported from the kit's L8a experiment (insumo-gerador-l8a.py in the
20261224-l9a-menos-voltas-e-menos-espera mission directory).
"""

import random
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

try:
    from markdown_it import MarkdownIt
except ModuleNotFoundError as error:
    if error.name != "markdown_it":
        raise
    sys.exit(77)

SEED = 20261224
DOCUMENTS = 2500
MIN_DOCUMENTS = 2000
CONTROL_DOCUMENTS = 64
WORKERS = 6
MARKER = "<!-- sdd:docs-checklist -->"
MARKDOWN = MarkdownIt("commonmark").enable("table")


def table(status, indent=""):
    return [
        indent + "| Area | Document | Status | Evidence |",
        indent + "|---|---|---|---|",
        indent + f"| Guide | README.md | {status} | x |",
    ]


def example(rng):
    """Generate a fence or indented code, optionally nested in lists or quotes."""
    body = (
        ([MARKER] if rng.random() < 0.35 else []) + table("✅")
        if rng.random() < 0.85
        else ["text"]
    )
    if rng.random() < 0.2:
        body = ["```"] + body if rng.random() < 0.5 else body + ["", "| a | b |"]
    fence = rng.choice(["```", "~~~", "````", "~~~~"])
    info = rng.choice(["", "md", "markdown"])
    if rng.random() < 5 / 6:
        closing = fence if rng.random() < 0.93 else fence + rng.choice(["~", "`"])
        block = [fence + info, *body, closing]
    else:
        block = ["    " + line for line in body]
    if rng.random() < 0.15:
        block = ["" if i and rng.random() < 0.1 else line for i, line in enumerate(block)]
    for _ in range(rng.choice([0, 1, 1, 1, 2, 2, 3])):
        leader = rng.choice(["- ", "* ", "+ ", "1. ", "10. ", "1) ", "-   ", "> ", "2. "])
        if leader == "> ":
            block = [leader + line for line in block]
            continue
        padding = " " * len(leader)
        nested = [padding + line if line else line for line in block]
        if rng.random() < 0.55:
            block = [leader + block[0], *nested[1:]]
        else:
            gap = [""] if rng.random() < 0.5 else []
            block = [leader + "item", *gap, *nested]
    indent = rng.choice(["", "", "", " ", "  ", "   "])
    return [indent + line if line else line for line in block]


def document(rng):
    status = rng.choice(["pending", "✗", "", "maybe"]) if rng.random() < 0.6 else "✅"
    marked = rng.random() < 0.5
    lines = ["# Docs", ""]
    for _ in range(rng.choice([1, 1, 2, 3])):
        lines.extend(example(rng) + rng.choice([[""], [""], ["", "text", ""], []]))
    if lines[-1] != "":
        lines.extend(rng.choice([[""], ["## Checklist"], ["text", ""]]))
    if marked:
        lines.append(MARKER)
    lines.extend(table(status, rng.choice([""] * 6 + [" ", "   "])))
    if rng.random() < 0.3:
        lines.extend(["", *example(rng)])
    return "\n".join(lines) + "\n", marked


def must_refuse(source, marked):
    """Use the visible top-level table to decide whether the document is pending."""
    tokens = MARKDOWN.parse(source)
    tables = []
    table_token = None
    for token in tokens:
        if token.type == "table_open":
            table_token = token
            cells = []
        elif token.type == "inline" and table_token is not None:
            cells.append(token.content.strip())
        elif token.type == "table_close":
            if "Status" in cells[:4]:
                tables.append((table_token, cells))
            table_token = None
    if len(tables) != 1:
        return None
    table_token, cells = tables[0]
    if table_token.level or len(cells) <= 4 or len(cells) % 4:
        return None
    if marked:
        marker_line = table_token.map[0] - 1
        if source.splitlines()[marker_line].strip() != MARKER:
            return None
        if not any(
            token.type == "html_block" and token.level == 0
            and token.map[0] <= marker_line < token.map[1]
            for token in tokens
        ):
            return None
    status_column = cells[:4].index("Status")
    return any(cell != "✅" for cell in cells[4 + status_column :: 4]) or source.count(MARKER) > 1


def corpus(directory):
    rng = random.Random(SEED)
    expected = []
    for _ in range(DOCUMENTS * 30):
        source, marked = document(rng)
        refuse = must_refuse(source, marked)
        if refuse is None:
            continue
        (directory / f"{len(expected)}.md").write_text(source, encoding="utf-8")
        expected.append(refuse)
        if len(expected) == DOCUMENTS:
            break
    if len(expected) < MIN_DOCUMENTS:
        raise ValueError(f"reference parser accepted only {len(expected)} generated documents")
    return expected


def read_checklists(runner, directory, count):
    function = re.search(
        r"^docs_checklist_rows\(\) \{\n.*?^\}\n", runner.read_text(encoding="utf-8"), re.M | re.S
    )
    if function is None:
        raise ValueError("cannot locate docs_checklist_rows in the runner")
    reader = directory / "reader.sh"
    reader.write_text(function[0], encoding="utf-8")

    def worker(start):
        return subprocess.run(
            [
                "timeout", "-k", "2", "30", "bash", "-ec",
                """
                ulimit -v 524288
                . "$1"
                for ((i=$2; i<$3; i+=$4)); do
                    rows="$(docs_checklist_rows "$5/$i.md" 2>&1)"
                    printf '%s\\x01%s\\x00' "$i" "$rows"
                done
                """,
                "check-docs-checklist", str(reader), str(start), str(count), str(WORKERS),
                str(directory),
            ],
            check=True, capture_output=True, encoding="utf-8",
        ).stdout

    results = {}
    with ThreadPoolExecutor(WORKERS) as pool:
        for chunk in pool.map(worker, range(WORKERS)):
            for record in chunk.rstrip("\0").split("\0"):
                index, output = record.split("\1", 1)
                results[int(index)] = bool(output.strip())
    return [results[index] for index in range(count)]


def main(runner):
    with tempfile.TemporaryDirectory(prefix="sdd-docs-checklist-") as scratch:
        directory = Path(scratch)
        expected = corpus(directory)
        actual = read_checklists(runner, directory, len(expected))
        escapes = [i for i, (want, got) in enumerate(zip(expected, actual)) if want and not got]
        extra_refusals = sum(got and not want for want, got in zip(expected, actual))
        if escapes:
            print(f"  note  seed {SEED}, pending document escaped at index {escapes[0]}")
            return 1

        mutated = directory / "sdd"
        with mutated.open("w", encoding="utf-8") as stream:
            # Remove only the last branch that reports an ordinary pending status.
            subprocess.run(
                ["sed", r'/^docs_checklist_rows() {/,/^}/s/^        out = out "P|" cell "\\n"$/        next/', str(runner)],
                stdout=stream, check=True,
            )
        control = read_checklists(mutated, directory, CONTROL_DOCUMENTS)
        control_escapes = sum(want and not got for want, got in zip(expected, control))
        print(
            f"  note  seed {SEED}, {len(expected)} documents, {extra_refusals} extra refusals, "
            f"{control_escapes} pending escapes in the {CONTROL_DOCUMENTS}-document control"
        )
        return 0 if control_escapes else 1


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1])))
