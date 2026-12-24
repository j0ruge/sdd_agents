import re
import subprocess
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile

MISSION = Path(__file__).resolve().parent
ROOT = MISSION.parents[2]
HISTORY = Path("docs/handoffs/20261126-l5b-o-worker-e-os-verbos-dele")
EXEC_REPORT = "5500c0f69c2d648cf61041a6ad8bb6bfc0ca5144"
NOTES = HISTORY / "checkpoint-notas.md"
HANDOFF = HISTORY / "20-handoff-exec.md"
RECORD = "record-I2.md"
R8_HEADING = "Correção da REVIEW r5"
RECORD_LINK = f"[Inventário de evidências do R8](../{MISSION.name}/{RECORD})"
INCOMPLETE = "**Completude da prova original:** incompleta"
MISSING = "não recuperado"
NOTE_PREFIX = " · `R8` · R8 sabotage: "
ISSUE_TITLE = "O handoff de R8 da L5b não vincula a saída das sabotagens aos resultados"


def historical_lines(path):
    return subprocess.check_output(
        ["git", "show", f"{EXEC_REPORT}:{path}"], cwd=ROOT, encoding="utf-8"
    ).splitlines()


def source(path, lines, label):
    return f"[{label}](https://github.com/j0ruge/sdd_agents/blob/{EXEC_REPORT}/{path}#{lines})"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def expected_rows():
    notes = historical_lines(NOTES)
    cases = [
        (line_number, line.split(NOTE_PREFIX, 1)[1])
        for line_number, line in enumerate(notes, 1)
        if NOTE_PREFIX in line
    ]
    require(len(cases) == 50, "o registro histórico deve fornecer 50 casos")
    rows = {}
    for index, (line_number, summary) in enumerate(cases, 1):
        identity, outcome = summary.split(" → ", 1)
        citation = source(NOTES, f"L{line_number}", f"nota {line_number}")
        rows[f"M{index:02}"] = (identity, outcome, citation, MISSING, MISSING, MISSING, MISSING)

    # Os controles foram preservados em dois resumos, que separam a suíte das sondas limitadas.
    summary_number = cases[-1][0] + 1
    run_summary = notes[summary_number - 1]
    handoff = historical_lines(HANDOFF)
    require(
        "tests/run-all.sh ficou verde antes e depois" in run_summary
        and "109 → 110 sondas do worker" in run_summary
        and "Passaram os 15 cenários de R8, os controles R5–R7 e a jornada de reserva única." in handoff[86]
        and "Os controles rodaram verdes antes e depois" in handoff[88],
        "os resumos históricos dos controles não conferem",
    )
    report = source(HANDOFF, "L87-L90", "resumo do EXEC")
    suite_report = source(NOTES, f"L{summary_number}", f"nota {summary_number}")
    controls = ("R5", "R6", "R7", "R8 (15 cenários)", "reserva única", "suíte do kit")
    control_index = 0
    for phase, probes in (("antes", 109), ("depois", 110)):
        for control in controls:
            outcome, citation, command = "verde", report, MISSING
            if control == "suíte do kit":
                outcome = f"verde, 21 etapas, {probes} sondas do worker e 3 casos skipped"
                citation, command = suite_report, "`tests/run-all.sh`"
            control_index += 1
            key = f"C{control_index:02}"
            rows[key] = (f"{control} ({phase})", outcome, citation, command, MISSING, MISSING, MISSING)
    return rows


def verify(handoff, record, expected):
    sections = re.split(r"(?m)^## ", handoff)
    r8 = [section for section in sections[1:] if section.partition("\n")[0] == R8_HEADING]
    links = [
        line.strip()
        for section in r8
        for line in section.splitlines()
        if line.strip().startswith(RECORD_LINK)
    ]
    require(len(r8) == 1 and len(links) == 1, "falta o vínculo na seção R8")
    completeness = [
        line for line in record.splitlines() if line.startswith("**Completude da prova original:**")
    ]
    require(completeness == [INCOMPLETE], "há lacunas na prova original")
    seen = set()
    for line in record.splitlines():
        if not re.match(r"^\s*\|\s*[MC]\d+\s*(?:\||$)", line):
            continue
        key, *fields = [cell.strip() for cell in line.strip().strip("|").split("|")]
        require(key not in seen, f"registro duplicado: {key}")
        require(key in expected, f"registro desconhecido: {key}")
        require(tuple(fields) == expected[key], f"identidade, fonte ou prova divergente: {key}")
        seen.add(key)
    absent = ", ".join(sorted(expected.keys() - seen))
    require(not absent, f"registros ausentes: {absent}")


def selftest(handoff, record, expected):
    first = next(line for line in record.splitlines() if line.startswith("| M01 |"))
    last = next(line for line in record.splitlines() if line.startswith("| C12 |"))
    wrong_output = first.rsplit(MISSING, 1)[0] + expected["M02"][1] + " |"
    misplaced_link = handoff.replace(RECORD_LINK, "") + "\n## Outra seção\n" + RECORD_LINK
    probes = (
        (misplaced_link, record, "falta o vínculo"),
        (handoff, record.replace(first, ""), "registros ausentes: M01"),
        (handoff, record.replace(first, first + "\n" + first), "registro duplicado: M01"),
        (handoff, record.replace(first, wrong_output), "prova divergente: M01"),
        (handoff, record.replace(expected["M01"][2], expected["M02"][2]), "prova divergente: M01"),
        (handoff, record.replace(last, ""), "registros ausentes: C12"),
        (handoff, record.replace(INCOMPLETE, INCOMPLETE.replace("incompleta", "completa")), "há lacunas"),
    )
    for candidate_handoff, candidate_record, diagnostic in probes:
        try:
            verify(candidate_handoff, candidate_record, expected)
        except ValueError as error:
            require(diagnostic in str(error), f"diagnóstico inesperado no autoteste: {error}")
        else:
            raise ValueError(f"o autoteste aceitou um registro inválido: {diagnostic}")


def verify_open_issue(todo):
    section = re.search(r"(?ms)^## [^\n]*\n<!-- sdd:open -->[ \t]*\n(.*?)(?=^## |\Z)", todo)
    require(section is not None, "falta a seção aberta do TODO")
    items = re.split(r"(?m)^(?=- |### )", section[1])
    matches = [item for item in items if item.startswith(f"- [ ] **{ISSUE_TITLE}** —")]
    # Depois do merge da L8a o dono tirou a #533 da lista aberta (triagem de 2026-12-22). O registro
    # decidido vale no lugar do item só se nomear a issue e o inventário das lacunas.
    decided = todo.partition("<!-- sdd:decided -->")[2].splitlines()
    closed = [line for line in decided if line.startswith("- **") and "issue #533 " in line and f"{MISSION.name}/{RECORD}" in line]
    if not matches and len(closed) == 1:
        return "decidida"
    require(len(matches) == 1, "a #533 deve constar uma única vez como item aberto do TODO")
    with NamedTemporaryFile() as candidate:
        Path(candidate.name).write_text(todo, encoding="utf-8")
        resolved = subprocess.check_output(
            ["bash", "tests/check-todo.sh", "--resolved", candidate.name], cwd=ROOT, encoding="utf-8"
        )
    require(
        not any(row.endswith(f"\t{ISSUE_TITLE}") for row in resolved.splitlines()),
        "a #533 tem marca de resolução no TODO",
    )
    return "aberta"


def selftest_open_issue():
    section = "## Aberto\n<!-- sdd:open -->\n"
    item = f"- [ ] **{ISSUE_TITLE}** — faltam saídas\n"
    resolution = "  RESOLVED by 24f1523f\n"
    verify_open_issue(section + item + "- [ ] **Outro item** — resolvido\n" + resolution)
    verify_open_issue(section + item + "  Direção: citar `RESOLVED by 24f1523f` como exemplo.\n")
    decided = "## Decidido\n<!-- sdd:decided -->\n- **R8** — decidido, issue #533 — "
    record = f"`docs/handoffs/{MISSION.name}/{RECORD}` (2026-12-24)\n"
    require(verify_open_issue(section + decided + record) == "decidida", "registro decidido recusado")
    for case, body in (
        ("retirado", ""),
        ("resolvido", item + resolution),
        ("decidido sem o inventário", decided + "sem prova (2026-12-24)\n"),
        ("citado sem registro", "## Decidido\n<!-- sdd:decided -->\n> Referência: issue #533 — " + record),
    ):
        try:
            verify_open_issue(section + body)
        except ValueError:
            continue
        raise ValueError(f"o autoteste aceitou o item {case}")


def main():
    try:
        handoff = (ROOT / HANDOFF).read_text(encoding="utf-8")
        record = (MISSION / RECORD).read_text(encoding="utf-8")
        expected = expected_rows()
        verify(handoff, record, expected)
        state = verify_open_issue((ROOT / "TODO.md").read_text(encoding="utf-8"))
        selftest(handoff, record, expected)
        selftest_open_issue()
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        print(f"I2: {error}", file=sys.stderr)
        return 1
    print("I2: 50 casos e 12 controles conferidos. Sete controles negativos passaram.")
    print("I2: item aberto sem resolução enquanto faltar prova original")
    if state == "decidida":
        print("I2: a #533 saiu da lista aberta por decisão do dono, com o inventário no registro decidido")
    print("I2: referência em código não marca a issue como resolvida")
    return 0


if __name__ == "__main__":
    sys.exit(main())
