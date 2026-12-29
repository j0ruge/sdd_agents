"""Exercise the planner contract through the relay's production entry points."""
import fcntl
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
import json
import os
from pathlib import Path
import re
from runpy import run_path
import select
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]


def read_answer_marks(mission):
    command = (ROOT / "commands/sdd-plan.md").read_text(encoding="utf-8")
    acceptance = command.split("## When the artifacts exist\n", 1)[1].split("\n## ", 1)[0]
    # Run the recipe shown to the relay, including its diagnostic and exit status.
    recipe = next(block for block in re.findall(r"```bash\n(.*?)```", acceptance, re.S)
                  if " (recommended) of " in block)
    recipe = recipe.replace("<HANDOFF_DIR>/<mission>/00-missao.md", '"$1"')
    return subprocess.run(["bash", "-c", recipe, "d22", str(mission)], capture_output=True, text=True)


class PlannerContractTest(unittest.TestCase):
    def test_answer_marks(self):
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            mission = root / "00-missao.md"
            for heading in ("Decisões do grill (não re-litigar)", "Decisoes do grill", "Grill decisions:"):
                with self.subTest(heading=heading):
                    def write_marks(third, fourth):
                        mission.write_text(
                            f"## {heading}\n"
                            "   - answer: (recommended)\n"
                            "   - answer: (other: Reuse the option (local))\n"
                            f"   - answer: {third}\n"
                            f"   - answer: {fourth}\n"
                            "   The literal `- answer: (recommended)` is prose.\n"
                            "## Other section\n"
                            "   - answer: (recommended)\n",
                            encoding="utf-8",
                        )

                    write_marks("(recommended) — note", "(other: )")
                    refused = read_answer_marks(mission)
                    self.assertEqual(refused.stdout.strip(), "1 (recommended) of 4")
                    self.assertNotEqual(refused.returncode, 0)
                    self.assertRegex(refused.stderr, r"(?m)^.*:4: .*decision prose")
                    self.assertRegex(refused.stderr, r"(?m)^.*:5: .*choice is missing")

                    write_marks("(recommended)", "(other: Use B)")
                    corrected = read_answer_marks(mission)
                    self.assertEqual(corrected.stdout.strip(), "2 (recommended) of 4")
                    self.assertEqual(corrected.returncode, 0, corrected.stderr)
                    self.assertEqual(corrected.stderr, "")

            with self.subTest(marks="invalid delimiters and indentation"):
                mission.write_text(
                    "## Grill decisions\n"
                    "- answer: (recommended)\n"
                    "   - answer: (other: Use B) — see (note)\n"
                    "   - answer: (other: Use B\n"
                    "   - answer: (other:   )\n"
                    "   > - answer: (recommended)\n",
                    encoding="utf-8",
                )
                refused = read_answer_marks(mission)
                self.assertEqual(refused.stdout.strip(), "0 (recommended) of 4")
                self.assertNotEqual(refused.returncode, 0)
                self.assertRegex(refused.stderr, r"(?m)^.*:2: .*indented")
                self.assertRegex(refused.stderr, r"(?m)^.*:3: .*decision prose")
                self.assertRegex(refused.stderr, r"(?m)^.*:4: .*missing closing parenthesis")
                self.assertRegex(refused.stderr, r"(?m)^.*:5: .*choice is missing")

            with self.subTest(relay="Codex finish"):
                env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
                subprocess.run(["git", "init", "-q", "--initial-branch=work", str(root)], env=env, check=True)
                (root / ".sdd").mkdir()
                (root / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
                mission_id = "20261217-grill-fixture"
                question = "How should the plan proceed?\nA) [recommended] Keep the existing flow\nB) Use a new flow"
                replies = [
                    ("recommended-id", question, "A"),
                    ("text-id", question, "Keep the existing flow"),
                    ("full-option-id", question, "A) [recommended] Keep the existing flow"),
                    ("alternative-id", question, "B"),
                    ("free-id", question, "I mentioned A) as an example. Please investigate.\nKeep the notes."),
                    ("ambiguous-id", "Choose one\nA) [recommended] Stay\nB) Stay", "Stay"),
                    ("unlabeled-id", "Choose one\nA) Stay\nB) Leave", "A"),
                    ("conflicting-id", "Choose one\nA) [recommended] Stay\nB) [recommended] Leave", "A"),
                    ("legacy-id", None, "Use A"),
                ]
                answers = []
                for question_id, asked, reply in replies:
                    receipt = {"question_id": question_id, "answer": reply}
                    if asked is not None:
                        receipt["question"] = asked
                    answers.append(receipt)
                state = {"stage": "draft", "answers": answers, "draft": {
                    "00-missao.md": (
                        f"---\nmissao: {mission_id}\nbranch: work\naprovacao:\nrisk_links: v1\n---\n"
                        "# Mission\n\n## Grill decisions\n   - answer: (recommended) — invented\n"
                    ),
                    "01-plano.md": "## Riscos e não-feitos\n\nSem riscos.\n",
                    "checkpoint.md": (
                        "| ID | Incremento | Check | Status | Commit |\n|---|---|---|---|---|\n"
                        "| I1 | Fixture | `echo ok` → `ok` | pending | — |\n"
                    ),
                }}
                records = root / ".git/sdd-codex-planner"
                records.mkdir()
                record = records / f"{mission_id}.json"
                original = json.dumps(state)
                record.write_text(original)
                finished = subprocess.run([str(ROOT / "bin/sdd-plan-codex"), "finish", mission_id],
                                          cwd=root, env=env, capture_output=True, text=True)
                self.assertEqual(finished.returncode, 0, finished.stdout + finished.stderr)
                self.assertEqual(record.read_text(), original)
                mission = root / "docs/handoffs" / mission_id / "00-missao.md"
                rendered = mission.read_text(encoding="utf-8")
                self.assertNotIn("invented", rendered)
                choices = re.findall(r"(?m)^   - answer: (.*)$", rendered)
                self.assertEqual(choices, [
                    "(recommended)", "(recommended)", "(recommended)", "(other: B)",
                    "(other: I mentioned A&#41; as an example. Please investigate.&#10;Keep the notes.)",
                    "(other: Stay)", "(other: A)", "(other: A)", "(other: Use A)",
                ])
                self.assertIn("   - response: A\n", rendered)
                self.assertIn("   - response: Keep the existing flow\n", rendered)
                marks = read_answer_marks(mission)
                self.assertEqual(marks.returncode, 0, marks.stderr)
                self.assertEqual(marks.stdout.strip(), "3 (recommended) of 9")


    def test_resolved_todo_after_cleanup(self):
        planner = (ROOT / "agents/sdd-planner.md").read_text(encoding="utf-8")
        recipes = re.findall(r"(?m)^```bash\n(.*?)^```$", planner, re.S)
        recipe = next((block for block in recipes if 'python3 - "$todo_file" "$title"' in block), "")
        self.assertTrue(recipe, "The planner must publish an executable TODO closure Check")
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}

        with tempfile.TemporaryDirectory() as scratch:
            repo = Path(scratch)
            todo = repo / "TODO.md"
            title = "Preserve the `TODO.md` closure"
            header = "Findings follow `<!-- sdd:open -->`.\n\n## Open\n<!-- sdd:open -->\n"
            item = f"- [ ] **{title}** — pending proof\n"
            neighbor = f"- [ ] **{title} for a neighbor** — separate proof"
            footer = "\n## Decided\n<!-- sdd:decided -->\n"

            def git(*args):
                return subprocess.check_output(
                    ["git", *args], cwd=repo, env=env, text=True
                ).strip()

            def commit(message):
                git("add", ".")
                git("-c", "user.email=probe@sdd", "-c", "user.name=probe",
                    "-c", "commit.gpgsign=false", "commit", "-qm", message, "--allow-empty")
                return git("rev-parse", "HEAD")

            def write_todo(*items):
                todo.write_text(header + "".join(items) + footer, encoding="utf-8")

            def check(case, fix, record, expected):
                with self.subTest(case=case):
                    setup = (
                        'todo_file=$1\ntitle=$2\nfix=$3\nrecord=$4\ntodo_sensor=$5\n'
                        'functional_check=(test -f fixed)\n'
                    )
                    measured = subprocess.run(
                        ["bash", "-c", setup + recipe, "todo-closure", "TODO.md", title,
                         fix, record, str(ROOT / "tests/check-todo.sh")],
                        cwd=repo, env=env, capture_output=True, text=True,
                    )
                    self.assertEqual(measured.returncode, expected, measured.stderr)
                    self.assertEqual(measured.stdout.strip(), "resolved" if expected == 0 else "")

            git("init", "-q", "--initial-branch=main")
            write_todo(item, neighbor + "\n")
            initial = commit("open items")
            git("switch", "-qc", "other")
            (repo / "fixed").touch()
            disconnected = commit("fix on another branch")
            git("switch", "-q", "main")

            (repo / "fixed").touch()
            fix = commit("integrated fix")
            write_todo(neighbor + "\n")
            check("removed before resolution", fix, initial, 1)
            write_todo(item, neighbor + f" RESOLVED by {fix[:8]}\n")
            neighbor_record = commit("neighbor resolved")
            check("resolution on the neighbor", fix, neighbor_record, 1)

            unknown = "a" * 40
            write_todo(item.rstrip() + f" RESOLVED by {unknown}\n")
            unknown_record = commit("unknown resolution hash")
            check("unknown hash", unknown, unknown_record, 1)
            write_todo(item.rstrip() + f" RESOLVED by {disconnected[:8]}\n")
            disconnected_record = commit("disconnected resolution hash")
            check("fix outside HEAD history", disconnected, disconnected_record, 1)

            write_todo(item.rstrip() + f" RESOLVED by {fix[:8]}\n", neighbor + "\n")
            record = commit("exact item resolved")
            check("resolved item retained", fix, record, 0)
            write_todo(neighbor + "\n")
            commit("authorized cleanup")
            check("resolved item removed", fix, record, 0)
            check("removed with only the neighbor resolved", fix, neighbor_record, 1)
            (repo / "fixed").unlink()
            check("functional proof regressed", fix, record, 1)
            (repo / "fixed").touch()
            write_todo(item.rstrip() + f" RESOLVED by {initial[:8]}\n", neighbor + "\n")
            check("same title marked with an unrelated commit", fix, record, 1)
            write_todo(item, neighbor + "\n")
            commit("item reopened")
            check("reopened item", fix, record, 1)

    def test_checkout_owner(self):
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}

        def git(repo, *args):
            return subprocess.check_output(
                ["git", "-C", str(repo), *args], env=env, text=True
            ).strip()

        def query(repo):
            return subprocess.run(
                [str(ROOT / "bin/sdd"), "checkout-owner"], cwd=repo, env=env,
                capture_output=True, text=True,
            )

        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            repo, sibling, other = (root / name for name in ("repo", "sibling", "other"))
            for checkout in (repo, other):
                checkout.mkdir()
                git(checkout, "init", "-q", "--initial-branch=main")
            git(repo, "-c", "user.email=probe@sdd", "-c", "user.name=probe",
                "-c", "commit.gpgsign=false", "commit", "-qm", "fixture", "--allow-empty")
            git(repo, "worktree", "add", "-q", "--detach", str(sibling), "HEAD")
            meta = Path(git(repo, "rev-parse", "--absolute-git-dir"))
            lock = meta / "sdd-coordination.lock"
            ownership = meta / "sdd-coordination.json"
            self.assertFalse((repo / "docs/handoffs").exists())
            self.assertIn(f"CHECKOUT-FREE checkout={repo}", query(repo).stdout)
            self.assertFalse(lock.exists())

            with lock.open("w") as handle:
                fcntl.flock(handle, fcntl.LOCK_EX)
                start = Path("/proc/self/stat").read_text().rsplit(")", 1)[1].split()[19]
                identity = {"pid": os.getpid(), "start": start}
                record = json.dumps({
                    "checkout": str(repo), "owner": identity, "supervisor": identity,
                    "boot_id": Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
                    "lock_fd": handle.fileno(),
                })
                ownership.write_text(record)
                held = query(repo)
                self.assertEqual(held.returncode, 0, held.stderr)
                self.assertIn(f"CHECKOUT-OWNER checkout={repo}", held.stdout)
                campaign = json.loads(record)
                campaign.update(campaign=True, supervisor={"pid": 1, "start": "0"}, worker=identity)
                ownership.write_text(json.dumps(campaign))
                survivor = query(repo)
                self.assertEqual(survivor.returncode, 0, survivor.stdout + survivor.stderr)
                self.assertIn(f"CHECKOUT-OWNER checkout={repo} owner={identity['pid']}", survivor.stdout)
                ownership.write_text(record)
                for free in (sibling, other):
                    result = query(free)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertIn(f"CHECKOUT-FREE checkout={free}", result.stdout)
                ownership.write_text("{}")
                inconclusive = query(repo)
                self.assertNotEqual(inconclusive.returncode, 0)
                self.assertIn(f"CHECKOUT-UNAVAILABLE checkout={repo}", inconclusive.stderr)
                ownership.write_text(record)
            released = query(repo)
            self.assertEqual(released.returncode, 0, released.stderr)
            self.assertIn(f"CHECKOUT-FREE checkout={repo}", released.stdout)


    def test_private_resume(self):
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
        identifier = "11111111-2222-4333-8444-555555555555"
        mission = "20261217-resume-fixture"
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            repo, kit = root / "target", root / "kit"
            subprocess.run(["git", "init", "-q", str(repo)], env=env, check=True)
            (repo / ".sdd").mkdir()
            (repo / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
            (kit / "bin").mkdir(parents=True)
            planner = kit / "bin/sdd-plan-codex"
            shutil.copy2(ROOT / "bin/sdd-plan-codex", planner)
            adapter = kit / "bin/sdd-codex"
            adapter.write_text(
                "#!/usr/bin/env python3\n"
                "import json, os, sys\n"
                "from pathlib import Path\n"
                f"session = {identifier!r}\n"
                "Path('adapter-args.json').write_text(json.dumps(sys.argv[1:]))\n"
                "print('adapter diagnostic for ' + session, file=sys.stderr)\n"
                "print(json.dumps({'type':'system','session_id':session}))\n"
                "error = os.environ.get('PLANNER_PROBE_FAIL') == '1'\n"
                "print(json.dumps({'type':'result','is_error':error,"
                "'result':'ANSWER_RECEIVED\\nNext question?'}))\n"
            )
            adapter.chmod(0o755)
            records = repo / ".git/sdd-codex-planner"
            records.mkdir()
            record = records / f"{mission}.json"
            receipt = {"question_id": "public-id", "question": "First question?", "answer": "A"}
            interrupted = {"stage": "interrupted", "session": identifier, "answers": [],
                           "result": "First question?", "pending_answer": receipt}

            def call(verb, variables=env):
                return subprocess.run([str(planner), verb, mission], cwd=repo, env=variables,
                                      text=True, capture_output=True)

            record.write_text(json.dumps(interrupted))
            status = call("status")
            self.assertEqual(status.returncode, 0, status.stderr)
            self.assertIn(mission, status.stdout)
            self.assertIn("First question?", status.stdout)
            self.assertNotIn(identifier, status.stdout + status.stderr)

            failed = call("recover", {**env, "PLANNER_PROBE_FAIL": "1"})
            self.assertNotEqual(failed.returncode, 0)
            self.assertNotIn(identifier, failed.stdout + failed.stderr)
            self.assertIn("recover", failed.stderr)
            self.assertIn("First question?", failed.stdout + failed.stderr)
            self.assertEqual(json.loads(record.read_text())["pending_answer"], receipt)

            resumed = call("recover")
            self.assertEqual(resumed.returncode, 0, resumed.stderr)
            self.assertIn("Next question?", resumed.stdout)
            self.assertNotIn(identifier, resumed.stdout + resumed.stderr)
            self.assertEqual(json.loads((repo / "adapter-args.json").read_text())[-2:],
                             ["--resume", identifier])
            state = json.loads(record.read_text())
            self.assertEqual(state["session"], identifier)
            self.assertEqual(state["answers"], [receipt])

            state["stage"] = "draft"
            record.write_text(json.dumps(state))
            draft = call("status")
            self.assertEqual(draft.returncode, 0, draft.stderr)
            self.assertIn(f"draft {mission}", draft.stdout)
            self.assertNotIn(identifier, draft.stdout + draft.stderr)

    def test_bootstrap_commit(self):
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
        guide = (ROOT / "docs/plan-only.md").read_text()
        recipe = next((block for block in re.findall(r"```bash\n(.*?)```", guide, re.S)
                       if "git diff --cached --quiet" in block and "git add -- .sdd/config.sh .gitignore" in block),
                      None)
        self.assertIsNotNone(recipe, "the setup needs a separate reviewed installation commit")

        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)

            def run(*args):
                return subprocess.run(args, cwd=root, env=env, text=True, capture_output=True, timeout=30)

            def git(*args):
                result = run("git", *args)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            git("init", "-q", "--initial-branch=main")
            git("config", "user.email", "fixture@example.test")
            git("config", "user.name", "Planner fixture")
            git("config", "commit.gpgsign", "false")
            git("commit", "-qm", "Initial", "--allow-empty")
            self.assertEqual(git("status", "--porcelain"), "")
            for action in ("install", "link-agents"):
                result = run(str(ROOT / "bin/sdd"), action)
                self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
            staged = run("bash", "-c", recipe)
            self.assertEqual(staged.returncode, 0, staged.stdout + staged.stderr)
            self.assertEqual(set(git("diff", "--cached", "--name-only").splitlines()),
                             {".sdd/config.sh", ".gitignore", "TODO.md"})
            git("commit", "-qm", "Install the SDD kit")
            self.assertEqual(git("status", "--porcelain"), "")
            for parent in (".claude/agents", ".claude/commands"):
                self.assertTrue(any(path.is_symlink() for path in (root / parent).glob("sdd-*.md")))
                self.assertEqual(git("ls-files", "--", parent), "")

            (root / "operator.txt").write_text("staged work\n")
            git("add", "operator.txt")
            ignore = root / ".gitignore"
            before = ignore.read_bytes() + b"\n# operator note\n"
            ignore.write_bytes(before)
            staged_operator = git("diff", "--cached")
            refused = run("bash", "-c", recipe)
            self.assertNotEqual(refused.returncode, 0)
            self.assertEqual(git("diff", "--cached"), staged_operator)
            self.assertEqual(ignore.read_bytes(), before)

    def test_cold_read(self):
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
        mission = "20261217-readback-fixture"
        with tempfile.TemporaryDirectory() as scratch:
            parent = Path(scratch)
            repo, kit = parent / "target", parent / "kit"
            subprocess.run(["git", "init", "-q", "--initial-branch=main", str(repo)],
                           env=env, check=True)
            env["SDD_STATE_DIR"] = str(parent / "state")
            for key, value in (("user.name", "Fixture"), ("user.email", "fixture@example.test"),
                               ("commit.gpgsign", "false")):
                subprocess.run(["git", "config", key, value], cwd=repo, env=env, check=True)
            (repo / ".sdd").mkdir()
            (repo / ".sdd/config.sh").write_text(
                "PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nHANDOFF_DIR=docs/handoffs\n"
                "JIRA_ENABLED=false\nADR_CHECK=off\nTEST_CMD=true\n"
            )
            folder = repo / "docs/handoffs" / mission
            folder.mkdir(parents=True)
            handoff = folder / "00-missao.md"
            handoff.write_text(
                f"---\nmissao: {mission}\nbranch: main\naprovacao: auto\nplan_readback: v1\n---\n"
                "# Mission\n\n## Gate PLAN-AUTO\n\n| c | Autocontenção | ✗ | Waiting. |\n"
            )
            plan = folder / "01-plano.md"
            plan.write_text("# Plan\n\nThe first change is described here.\n")
            checkpoint = folder / "checkpoint.md"
            checkpoint.write_text(
                f"---\nmissao: {mission}\natualizado: 2026-12-17 12:30\n---\n\n"
                "| ID | Incremento | Check | Status | Commit |\n"
                "|---|---|---|---|---|\n"
                "  | I1 | First | `echo ok` → `ok` | pending | — |\n"
            )

            def phase():
                result = subprocess.run([str(ROOT / "bin/sdd"), "why", mission, "PLAN"],
                                        cwd=repo, env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                return (result.stdout + result.stderr).strip()

            self.assertIn("plan readback", phase())
            (kit / "bin").mkdir(parents=True)
            for name in ("sdd-plan-codex", "sdd-plan-readback.py", "sdd-coordination.py"):
                shutil.copy2(ROOT / "bin" / name, kit / "bin" / name)
            (kit / "agents").mkdir()
            shutil.copy2(ROOT / "agents/sdd-executor.md", kit / "agents/sdd-executor.md")
            verifier = kit / "bin/sdd-codex"
            verifier.write_text(
                "#!/usr/bin/env python3\n"
                "import json, os, sys\n"
                "from pathlib import Path\n"
                "Path('verifier-calls.json').write_text(json.dumps([sys.argv[1:], sys.stdin.read()]))\n"
                "assessment = os.environ.get('SDD_TEST_REPAIR_DRAFT') or "
                "os.environ.get('SDD_TEST_READBACK_ASSESSMENT',"
                " 'APTO\\nI1, its harness and the expected Check are specified.')\n"
                "print(json.dumps({'type':'result','is_error':False,'result':assessment}))\n"
            )
            verifier.chmod(0o755)
            records = repo / ".git/sdd-codex-planner"
            records.mkdir()
            (records / f"{mission}.json").write_text(json.dumps({
                "stage":"draft","session":"other-planner-thread","answers":[
                    {"question_id":"private-transcript","answer":"Do not send this history"}
                ],
            }))
            original_mission = handoff.read_bytes()
            proof = subprocess.run([str(kit / "bin/sdd-plan-codex"), "readback", mission],
                                   cwd=repo, env=env, capture_output=True, text=True)
            self.assertEqual(proof.returncode, 0, proof.stdout + proof.stderr)
            args, prompt = json.loads((repo / "verifier-calls.json").read_text())
            self.assertIn("--read-only", args)
            self.assertNotIn("--resume", args)
            self.assertNotIn("private-transcript", prompt)
            self.assertIn("The first change is described here.", prompt)
            self.assertEqual(handoff.read_bytes(), original_mission)
            receipt = folder / "03-leitura-independente.md"
            saved_receipt = receipt.read_bytes()
            self.assertIn(b"verdict: APTO", saved_receipt)
            before_intervention = checkpoint.read_bytes()
            relative_checkpoint = str(checkpoint.relative_to(repo))
            subprocess.run(["git", "add", "--", relative_checkpoint], cwd=repo, env=env, check=True)
            note = subprocess.run([str(ROOT / "bin/sdd"), "note-manual", mission, "EXEC"],
                                  cwd=repo, env=env, capture_output=True, text=True)
            self.assertEqual(note.returncode, 0, note.stdout + note.stderr)
            self.assertEqual(subprocess.check_output(["git", "diff", "--cached", "--name-only"],
                                                    cwd=repo, env=env, text=True).splitlines(),
                             [relative_checkpoint])
            self.assertEqual(subprocess.check_output(["git", "show", "--format=", "--name-only", "HEAD"],
                                                    cwd=repo, env=env, text=True).splitlines(),
                             [str((folder / "checkpoint-notas.md").relative_to(repo))])
            self.assertEqual(phase(), "PLAN: plan approved (auto), 1 increment(s)")
            self.assertEqual(checkpoint.read_bytes(), before_intervention)
            self.assertIn("written by the runner", (folder / "checkpoint-notas.md").read_text())
            gap = subprocess.run([str(kit / "bin/sdd-plan-codex"), "readback", mission], cwd=repo,
                                 env={**env, "SDD_TEST_READBACK_ASSESSMENT": "LACUNA\nI1 has no setup command."},
                                 capture_output=True, text=True)
            self.assertNotEqual(gap.returncode, 0)
            self.assertIn("LACUNA", gap.stdout + gap.stderr)
            state = json.loads((records / f"{mission}.json").read_text())
            self.assertEqual(state["readback_gap"], "I1 has no setup command.")
            self.assertIn(b"verdict: LACUNA", receipt.read_bytes())
            self.assertIn("plan readback", phase())
            self.assertNotIn(b"I1 has no setup command.", receipt.read_bytes())
            reread = subprocess.run([str(kit / "bin/sdd-plan-codex"), "readback", mission],
                                    cwd=repo, env=env, capture_output=True, text=True)
            self.assertEqual(reread.returncode, 0, reread.stdout + reread.stderr)
            self.assertEqual(phase(), "PLAN: plan approved (auto), 1 increment(s)")

            text = checkpoint.read_text()
            checkpoint.write_text(text.replace("| pending | — |", "| done | abcdef1 |") +
                                  "| F1 | Retest | `echo ok` → `ok` | done | abcdef2 |\n")
            self.assertEqual(phase(), "PLAN: plan approved (auto), 2 increment(s)")
            with self.subTest("checkpoint timestamp"):
                checkpoint.write_text(checkpoint.read_text().replace("12:30", "13:00"))
                self.assertEqual(phase(), "PLAN: plan approved (auto), 2 increment(s)")
            checkpoint.write_text(checkpoint.read_text().replace("echo ok", "echo changed", 1))
            self.assertIn("plan readback", phase())
            handoff.write_text(handoff.read_text().replace("aprovacao: auto", "aprovacao:"))
            refused = subprocess.run([str(ROOT / "bin/sdd"), "approve", mission],
                                     cwd=repo, env=env, input="y" + chr(10), capture_output=True, text=True)
            self.assertNotEqual(refused.returncode, 0)
            self.assertIn("plan readback", refused.stdout + refused.stderr)
            self.assertIn("aprovacao:", handoff.read_text().splitlines())

            with self.subTest("ticket assigns a placeholder branch"):
                checkpoint.write_text(text)
                config = repo / ".sdd/config.sh"
                config.write_text(config.read_text().replace("JIRA_ENABLED=false", "JIRA_ENABLED=true"))
                env["PHASE_ENGINE"] = "claude"
                handoff.write_text(
                    original_mission.decode().replace("branch: main", "branch: <ticket branch>\nversao: v1")
                )
                proof = subprocess.run([str(kit / "bin/sdd-plan-codex"), "readback", mission],
                                       cwd=repo, env=env, capture_output=True, text=True)
                self.assertEqual(proof.returncode, 0, proof.stdout + proof.stderr)
                self.assertEqual(phase(), "PLAN: plan approved (auto), 1 increment(s)")
                handoff.write_text(handoff.read_text().replace("<ticket branch>", "feat/FIX-123"))
                self.assertIn("plan readback", phase())
                ticket = folder / "10-ticket.md"
                ticket.write_text("---\nstatus: done\nissue: FIX-123\nsprint: active\n"
                                  "branch: feat/FIX-123\n---\n")
                self.assertEqual(phase(), "PLAN: plan approved (auto), 1 increment(s)")
                valid_ticket = ticket.read_text()
                ticket.write_text(valid_ticket.replace("feat/FIX-123", "feat/FIX-456"))
                self.assertIn("plan readback", phase())
                ticket.write_text(valid_ticket)
                proof = subprocess.run([str(kit / "bin/sdd-plan-codex"), "readback", mission],
                                       cwd=repo, env=env, capture_output=True, text=True)
                self.assertEqual(proof.returncode, 0, proof.stdout + proof.stderr)
                handoff.write_text(handoff.read_text().replace("feat/FIX-123", "feat/FIX-456"))
                ticket.write_text(valid_ticket.replace("feat/FIX-123", "feat/FIX-456"))
                self.assertIn("plan readback", phase())

            with self.subTest("materialize the revised draft after a gap"):
                config.write_text(config.read_text().replace("JIRA_ENABLED=true", "JIRA_ENABLED=false"))
                (kit / "tests").symlink_to(ROOT / "tests", target_is_directory=True)
                (kit / "templates").symlink_to(ROOT / "templates", target_is_directory=True)
                handoff.write_text(original_mission.decode().replace("aprovacao: auto",
                                   "aprovacao:\nrisk_links: v1\nadr: docs/adr/0002-planner.md"))
                before = plan.read_text()
                ticket_before = ticket.read_bytes()
                relay = str(kit / "bin/sdd-plan-codex")

                def call(verb, **variables):
                    return subprocess.run([relay, verb, mission], cwd=repo, env={**env, **variables},
                                          capture_output=True, text=True)

                gap = call("readback", SDD_TEST_READBACK_ASSESSMENT="LACUNA\nI1 has no setup command.")
                self.assertNotEqual(gap.returncode, 0, gap.stdout + gap.stderr)
                private = records / f"{mission}.json"
                interrupted = json.loads(private.read_text())
                interrupted.pop("readback_gap")
                interrupted.pop("readback_repair")
                private.write_text(json.dumps(interrupted))
                draft = {
                    "00-missao.md": handoff.read_text(),
                    "01-plano.md": "# Repaired plan\n\nThe setup is documented.\n\n"
                                   "## Riscos e não-feitos\n\nSem riscos.\n",
                    "checkpoint.md": checkpoint.read_text().replace("echo ok", "echo repaired")
                    .replace("`ok`", "`repaired`"),
                }
                lost_adr = {**draft, "00-missao.md": draft["00-missao.md"].replace(
                    "adr: docs/adr/0002-planner.md", "adr: TBD")}
                recovered = call("recover", SDD_TEST_REPAIR_DRAFT=json.dumps(lost_adr))
                self.assertEqual(recovered.returncode, 0, recovered.stdout + recovered.stderr)
                _, repair_prompt = json.loads((repo / "verifier-calls.json").read_text())
                self.assertIn("adr: docs/adr/0002-planner.md", repair_prompt)
                for filename in draft:
                    self.assertIn(f"--- {filename} ---", repair_prompt)
                refused = call("finish")
                self.assertNotEqual(refused.returncode, 0, refused.stdout + refused.stderr)
                self.assertIn("adr: docs/adr/0002-planner.md", handoff.read_text())
                recovered = call("recover", SDD_TEST_REPAIR_DRAFT=json.dumps(draft))
                self.assertEqual(recovered.returncode, 0, recovered.stdout + recovered.stderr)
                _, retry_prompt = json.loads((repo / "verifier-calls.json").read_text())
                self.assertIn("must preserve the recorded ADR", retry_prompt)
                self.assertIn("adr: TBD", retry_prompt)
                self.assertIn("Keep the recorded ADR field: docs/adr/0002-planner.md.", retry_prompt)
                self.assertEqual(plan.read_text(), before)
                premature = call("readback")
                self.assertNotEqual(premature.returncode, 0, premature.stdout + premature.stderr)
                plan.write_text(before + "\nOperator edits.\n")
                refused = call("finish")
                self.assertNotEqual(refused.returncode, 0, refused.stdout + refused.stderr)
                self.assertIn("Operator edits.", plan.read_text())
                # Resume after the revised plan was written but the checkpoint was not.
                plan.write_text(draft["01-plano.md"])
                premature = call("readback")
                self.assertNotEqual(premature.returncode, 0, premature.stdout + premature.stderr)
                finished = call("finish")
                self.assertEqual(finished.returncode, 0, finished.stdout + finished.stderr)
                self.assertIn("The setup is documented.", plan.read_text())
                self.assertIn("echo repaired", checkpoint.read_text())
                self.assertIn("adr: docs/adr/0002-planner.md", handoff.read_text())
                self.assertEqual(ticket.read_bytes(), ticket_before)
                self.assertIn("plan readback", phase())
                approved = call("readback")
                self.assertEqual(approved.returncode, 0, approved.stdout + approved.stderr)
                self.assertEqual(
                    phase(),
                    f"PLAN: 00-missao.md has 'aprovacao: <empty>' — it must be 'auto' (PLAN-AUTO all ✅)"
                    f" or 'humano-YYYY-MM-DD': run 'sdd approve {mission}'",
                )

    def test_external_fact(self):
        relay = (ROOT / "commands/sdd-plan.md").read_text()
        recipes = re.findall(r"```bash\n(.*?)```", relay, re.S)
        integration = next((p for p in recipes if "merge-base --is-ancestor" in p
                            and "$evidence_commit" in p), None)
        content = next((p for p in recipes if "$evidence_commit:$evidence_path" in p), None)
        self.assertIsNotNone(integration, "the plan needs a stable integration predicate")
        self.assertIsNotNone(content, "the plan needs an immutable content predicate")
        env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}

        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            target, external = root / "target", root / "external"
            for folder in (target, external):
                folder.mkdir()
                subprocess.run(["git", "init", "-q", "--initial-branch=main", str(folder)],
                               env=env, check=True)

            def git(*args):
                return subprocess.check_output(
                    ["git", "-C", str(external), *args], env=env, text=True
                ).strip()

            def commit(message):
                git("-c", "user.email=fixture@example.test", "-c", "user.name=Fixture",
                    "-c", "commit.gpgsign=false", "commit", "-qam", message, "--allow-empty")

            commit("Initial")
            git("branch", "before-observation")
            artifact = external / "evidence.md"
            artifact.write_text("Expected line\n")
            git("add", "evidence.md")
            commit("Prove the fact")
            observed = git("rev-parse", "HEAD")
            config = dict(env, evidence_repo=str(external), evidence_commit=observed,
                          evidence_ref="refs/heads/main", evidence_path="evidence.md",
                          evidence_line="Expected line")

            def check(recipe, **variables):
                return subprocess.run(["bash", "-c", recipe], cwd=target,
                                      env={**config, **variables}, text=True, capture_output=True)

            self.assertEqual(check(integration).returncode, 0)
            self.assertEqual(check(content).stdout.strip(), "Expected line")
            artifact.write_text("Unrelated newer content\n")
            commit("Advance the external topic")
            self.assertNotEqual(git("rev-parse", "HEAD"), observed)
            self.assertEqual(check(integration).returncode, 0)
            self.assertEqual(check(content).stdout.strip(), "Expected line")
            self.assertNotEqual(check(integration, evidence_ref="refs/heads/before-observation").returncode, 0)
            self.assertNotEqual(check(content, evidence_line="Unrelated newer content").returncode, 0)
            self.assertNotEqual(check(content, evidence_commit="0" * 40).returncode, 0)

    def test_specific_check(self):
        guide = (ROOT / "agents/sdd-planner.md").read_text()
        recipes = re.findall(r"```bash\n(.*?)```", guide, re.S)
        recipe = next((block for block in recipes if "$expected_record" in block
                       and "$decision_file" in block), None)
        self.assertIsNotNone(recipe, "the planner needs a record-specific Check example")
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            release = root / "release.state"
            decision = root / "grill-records.txt"
            unrelated = root / "unrelated.txt"
            expected = "D13: approve the documented route"
            release.write_text("ready\n")
            unrelated.write_text(expected + "\n")
            env = dict(os.environ, release_state=str(release), decision_file=str(decision),
                       expected_record=expected)

            def result():
                return subprocess.run(["bash", "-c", recipe], cwd=root, env=env,
                                      text=True, capture_output=True, check=True).stdout.strip()

            decision.write_text("D12: choose the scope\n")
            self.assertEqual(result(), "1")
            decision.write_text("D13: leave the decision open\n")
            self.assertEqual(result(), "1")
            self.assertEqual(subprocess.run(["grep", "-qF", "D13", str(decision)]).returncode, 0)
            decision.write_text(expected + "\n")
            self.assertEqual(result(), "0")

    def test_anchor_drift(self):
        env = {key: value for key, value in os.environ.items()
               if not key.startswith(("GIT_", "SDD_", "CODEX_"))}
        mission = "20261217-anchors-fixture"
        with tempfile.TemporaryDirectory() as scratch:
            parent = Path(scratch)
            repo, stubs = parent / "target", parent / "bin"
            repo.mkdir()
            stubs.mkdir()
            kit = parent / "plain-kit"
            for directory in ("bin", "agents", "templates", "config", "commands", "tests"):
                shutil.copytree(ROOT / directory, kit / directory)
            runner = str(kit / "bin/sdd")
            marker = parent / "provider.log"
            env.update(HOME=str(parent / "home"), SDD_SKILLS_ROOT=str(parent / "skills"),
                       SDD_STATE_DIR=str(parent / "state"), PATH=f"{stubs}:/usr/bin:/bin",
                       NO_COLOR="1", PHASE_ENGINE="claude", PROVIDER_MARKER=str(marker))
            fake = stubs / "claude"
            fake.write_text(
                '#!/bin/bash\nprintf "opened\\n" >> "$PROVIDER_MARKER"\n'
                "printf '%s\\n' "
                "'{\"type\":\"system\",\"subtype\":\"init\",\"tools\":[\"Bash\"]}' "
                "'{\"type\":\"result\",\"subtype\":\"success\",\"is_error\":false,\"total_cost_usd\":0,\"num_turns\":1}'\n"
            )
            fake.chmod(0o755)

            def run(*args, input=None):
                return subprocess.run(args, cwd=repo, env=env, text=True, input=input,
                                      capture_output=True, timeout=30)

            def git(*args):
                completed = run("git", *args)
                self.assertEqual(completed.returncode, 0, completed.stdout + completed.stderr)
                return completed.stdout.strip()

            git("init", "-q", "--initial-branch=work")
            git("config", "user.name", "Fixture")
            git("config", "user.email", "fixture@example.test")
            git("config", "commit.gpgsign", "false")
            (repo / ".sdd").mkdir()
            (repo / ".sdd/config.sh").write_text(
                'PROJECT_NAME=fixture\nDEFAULT_BRANCH=main\nHANDOFF_DIR=docs/handoffs\n'
                'JIRA_ENABLED=false\nADR_CHECK=off\nTEST_CMD="test -f README.md"\n'
            )
            (repo / ".gitignore").write_text(".sdd/logs/\n")
            installed = repo / ".claude/agents"
            installed.mkdir(parents=True)
            shutil.copy2(ROOT / "agents/sdd-executor.md", installed / "sdd-executor.md")
            (repo / "README.md").write_text("# Fixture\n")
            anchor = repo / "anchor.txt"
            original = "first\napproved evidence\nlast\n"
            anchor.write_bytes(original.replace("\n", "\r\n").encode())
            (repo / ".gitattributes").write_text(
                "anchor.txt text eol=crlf\n01-plano.md text eol=crlf\n04-ancoras-aprovadas.json text eol=crlf\n"
            )
            adr = repo / "docs/adr/0001-anchor.md"
            adr.parent.mkdir(parents=True)
            adr.write_text("# ADR\n- **Status**: proposed (2026-12-17)\n")
            git("add", ".")
            git("commit", "-qm", "Fixture baseline")
            base = git("rev-parse", "HEAD")
            folder = repo / "docs/handoffs" / mission
            folder.mkdir(parents=True)
            (folder / "00-missao.md").write_text(
                f"---\nmissao: {mission}\nbranch: work\naprovacao:\n"
                "risk_links: v1\nadr: none\n---\n# Mission\n"
            )
            (folder / "01-plano.md").write_text(
                "# Plan\n\n## Contexto verificado (não re-descobrir)\n\n"
                "<!-- sdd:plan-anchors-v1 -->\nsdd:plan-anchor anchor.txt:2\n"
                "<!-- /sdd:plan-anchors-v1 -->\n\n## Riscos e não-feitos\n\nSem riscos.\n"
            )
            (folder / "checkpoint.md").write_text(
                "| ID | Incremento | Check | Status | Commit |\n|---|---|---|---|---|\n"
                "| I1 | First | `echo ok` → `ok` | pending | — |\n"
            )
            plan = folder / "01-plano.md"
            declared = plan.read_text()
            plan.write_text(
                "# Plan\n\n## Contexto verificado\n\nEvidence: `anchor.txt:2`.\n"
                "\n## Riscos e não-feitos\n\nSem riscos.\n"
            )
            undeclared = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertNotEqual(undeclared.returncode, 0, undeclared.stdout + undeclared.stderr)
            self.assertIn("the verified context needs one local anchor block", undeclared.stderr)
            self.assertIn("aprovacao:\n", (folder / "00-missao.md").read_text())
            self.assertFalse((folder / "04-ancoras-aprovadas.json").exists())
            empty_block = declared.replace(
                "<!-- sdd:plan-anchors-v1 -->\nsdd:plan-anchor anchor.txt:2",
                "Evidence: `anchor.txt:2`.\n<!-- sdd:plan-anchors-v1 -->",
            )
            plan.write_text(empty_block)
            empty = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertNotEqual(empty.returncode, 0, empty.stdout + empty.stderr)
            self.assertIn("anchor.txt:2: local line citation has no anchor declaration", empty.stderr)
            plan.write_text(declared.replace("anchor.txt:2", "docs/adr/0001-anchor.md:2"))
            manifest = folder / "00-missao.md"
            initial_manifest = manifest.read_text()
            manifest.write_text(initial_manifest.replace("adr: none", "adr: ./docs/adr/../adr/0001-anchor.md"))
            self_changing = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertNotEqual(self_changing.returncode, 0)
            self.assertIn("outside the ADR status line", self_changing.stderr)
            self.assertIn("proposed", adr.read_text())
            self.assertFalse((folder / "04-ancoras-aprovadas.json").exists())
            manifest.write_text(initial_manifest)
            plan.write_text(declared)
            git("add", str(folder))
            git("commit", "-qm", "Record the blank approval in the draft")
            base = git("rev-parse", "HEAD")
            approval_line = next(i for i,line in enumerate(initial_manifest.splitlines(),1)
                                 if line.startswith("aprovacao:"))
            plan.write_text(declared.replace("anchor.txt:2", f"{manifest.relative_to(repo)}:{approval_line}"))
            self_anchor = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertNotEqual(self_anchor.returncode, 0, self_anchor.stdout + self_anchor.stderr)
            self.assertIn("outside the mission approval field", self_anchor.stderr)
            self.assertEqual(manifest.read_text(), initial_manifest)
            plan.write_text(declared)
            self.assertIn(b"\r\n", anchor.read_bytes())
            self.assertEqual(git("status", "--porcelain"), "")
            approval = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertEqual(approval.returncode, 0, approval.stdout + approval.stderr)
            receipt = folder / "04-ancoras-aprovadas.json"
            self.assertTrue(receipt.is_file(), "approve must record the measured Git base")
            eol_checkout = parent / "crlf-checkout"
            git("worktree", "add", "--quiet", "--detach", str(eol_checkout), "HEAD")
            eol_mission = eol_checkout / folder.relative_to(repo)
            for name in (plan.name, receipt.name):
                self.assertIn(b"\r\n", (eol_mission / name).read_bytes())
            self.assertEqual(git("-C", str(eol_checkout), "status", "--porcelain"), "")
            anchor_checker = [sys.executable, "-I", str(ROOT / "bin/sdd-plan-anchors.py"),
                              "check", str(eol_checkout), str(eol_mission), "optional"]
            eol_pass = run(*anchor_checker)
            self.assertEqual(eol_pass.returncode, 0, eol_pass.stdout + eol_pass.stderr)
            changed_receipt = eol_mission / receipt.name
            changed_receipt.write_text(changed_receipt.read_text().replace("anchor.txt", "README.md"))
            eol_refusal = run(*anchor_checker)
            self.assertNotEqual(eol_refusal.returncode, 0, eol_refusal.stdout + eol_refusal.stderr)
            self.assertIn("receipt must be part of the approved checkout", eol_refusal.stderr)
            saved = receipt.read_text()
            self.assertEqual(json.loads(saved)["head"], base)

            def execute(command="run"):
                args = [runner, command, mission]
                if command == "run":
                    args.extend(("--phase", "EXEC", "--max-phases", "1"))
                return run(*args)

            for replacement in ("new\n" + original, "first\nchanged\nlast\n", None):
                if replacement is None:
                    anchor.unlink()
                else:
                    anchor.write_text(replacement)
                refused = execute()
                self.assertNotEqual(refused.returncode, 0)
                self.assertIn("plan anchors:", refused.stdout + refused.stderr)
                self.assertFalse(marker.exists())
            anchor.write_text("new\n" + original)
            git("add", "anchor.txt")
            git("commit", "-qm", "Move the anchor after approval")
            committed_drift = execute()
            self.assertNotEqual(committed_drift.returncode, 0)
            self.assertIn("expected line now appears at line 3", committed_drift.stdout + committed_drift.stderr)
            self.assertFalse(marker.exists())
            git("revert", "--no-edit", "HEAD")
            anchor.write_text("new\n" + original)
            moved = execute()
            diagnostic = moved.stdout + moved.stderr
            self.assertIn("expected 'approved evidence', found 'first'", diagnostic)
            self.assertIn("expected line now appears at line 3", diagnostic)
            self.assertFalse(marker.exists())

            anchor.write_text("first\n")
            missing_line = execute()
            self.assertIn("found end of file", missing_line.stdout + missing_line.stderr)
            self.assertFalse(marker.exists())

            anchor.write_text("first\n\nlast\n")
            blank_line = execute()
            self.assertIn("found blank line", blank_line.stdout + blank_line.stderr)
            self.assertFalse(marker.exists())

            local_value = "FIXTURE_ONLY_LOCAL_VALUE_87654"
            anchor.write_text("first\n" + local_value + "\nlast\n")
            changed = execute()
            self.assertIn("found sha256", changed.stdout + changed.stderr)
            self.assertNotIn(local_value, changed.stdout + changed.stderr)
            self.assertFalse(marker.exists())
            anchor.write_text(original)
            receipt.unlink()
            missing = execute()
            self.assertIn("plan anchors:", missing.stdout + missing.stderr)
            self.assertFalse(marker.exists())
            receipt.write_text(saved)

            anchor.write_text(original + "unrelated edit\n")
            launched = execute()
            self.assertTrue(marker.is_file(), launched.stdout + launched.stderr)
            streams = list((repo / ".sdd/logs" / mission).glob("EXEC-*.stream.jsonl"))
            self.assertEqual(len(streams), 1)
            streams[0].rename(parent / "retired-exec.stream.jsonl")
            anchor.write_text("new\n" + original)
            retry = execute("retry")
            self.assertGreaterEqual(len(marker.read_text().splitlines()), 2, retry.stdout + retry.stderr)

            legacy = "20261216-anchors-legacy"
            legacy_path = folder.with_name(legacy)
            legacy_path.mkdir()
            for name in ("00-missao.md", "01-plano.md", "checkpoint.md"):
                content = (folder / name).read_text()
                (legacy_path / name).write_text(
                    content.replace(mission, legacy).replace("plan_anchors: v1\n", "")
                )
            before = len(marker.read_text().splitlines())
            run(runner, "run", legacy, "--phase", "EXEC", "--max-phases", "1")
            self.assertGreater(len(marker.read_text().splitlines()), before)
            git("add", str(legacy_path))
            git("commit", "-qm", "Save the legacy fixture")

            interrupted = "20261217-anchors-interrupted"
            interrupted_dir = folder.with_name(interrupted)
            interrupted_dir.mkdir()
            (interrupted_dir / "01-plano.md").write_text(declared + "\nIndependent approval.\n")
            anchor.write_text(original)
            helper = [sys.executable, "-I", str(ROOT / "bin/sdd-plan-anchors.py")]

            def anchor_helper(action, stream=None):
                args = [*helper, action, str(repo), str(interrupted_dir), "required"]
                if stream is not None:
                    args.append(str(stream))
                return args

            receipt = run(*anchor_helper("record"))
            self.assertEqual(receipt.returncode, 0, receipt.stdout + receipt.stderr)
            git("add", str(interrupted_dir))
            git("commit", "-qm", "Approve the interrupted-session fixture")
            stream = repo / ".sdd/logs" / interrupted / "EXEC-fixture.stream.jsonl"
            stream.parent.mkdir(parents=True)
            started = run(*anchor_helper("start", stream))
            self.assertEqual(started.stdout.strip(), "relay", started.stderr)
            with subprocess.Popen(anchor_helper("relay", stream), cwd=repo, env=env, text=True,
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as relay:
                init = '{"type":"system","subtype":"init","tools":["Bash"]}\n'
                relay.stdin.write(init)
                relay.stdin.flush()
                self.assertTrue(select.select([relay.stdout], [], [], 5)[0])
                self.assertEqual(relay.stdout.readline(), init)
                stream.write_text(init)
                stream.rename(parent / "retired-before-result.stream.jsonl")
                anchor.write_text("new\n" + original)
                resume = run(*anchor_helper("check"))
                self.assertEqual(resume.returncode, 0, resume.stdout + resume.stderr)
                relay.stdin.close()
                self.assertEqual(relay.wait(timeout=5), 0, relay.stderr.read())

            anchor.write_text("rewritten\n" + original)
            git("add", "anchor.txt")
            git("commit", "-qm", "Move the approved evidence before renewing")
            updated_head = git("rev-parse", "HEAD")
            plan.write_text(declared.replace("anchor.txt:2", "anchor.txt:3"))
            receipt = folder / "04-ancoras-aprovadas.json"
            before_renewal = receipt.read_bytes()

            regular = run(str(ROOT / "bin/sdd"), "approve", mission, input="y\n")
            self.assertEqual(regular.returncode, 0, regular.stdout + regular.stderr)
            self.assertIn("already approved", regular.stdout)
            self.assertEqual(receipt.read_bytes(), before_renewal)

            declined = run(str(ROOT / "bin/sdd"), "approve", "--renew", mission, input="n\n")
            self.assertEqual(declined.returncode, 0, declined.stdout + declined.stderr)
            self.assertEqual(git("rev-parse", "HEAD"), updated_head)
            self.assertEqual(receipt.read_bytes(), before_renewal)

            renewed = run(str(ROOT / "bin/sdd"), "approve", "--renew", mission, input="y\n")
            self.assertEqual(renewed.returncode, 0, renewed.stdout + renewed.stderr)
            replacement = json.loads(receipt.read_text())
            self.assertEqual(replacement["head"], updated_head)
            self.assertIn(["anchor.txt", 3], replacement["anchors"])
            previous_launches = len(marker.read_text().splitlines())
            resumed = execute()
            self.assertGreater(len(marker.read_text().splitlines()), previous_launches,
                               resumed.stdout + resumed.stderr)

            shared_plan = declared.replace("anchor.txt:2", "anchor.txt:3")
            peer_dirs = [folder.with_name(f"20261217-identical-{suffix}") for suffix in ("a", "b")]
            for peer in peer_dirs:
                peer.mkdir()
                (peer / "00-missao.md").write_text(manifest.read_text().replace(mission, peer.name))
                (peer / "checkpoint.md").write_bytes((folder / "checkpoint.md").read_bytes())
                (peer / "01-plano.md").write_text(shared_plan)
                result = run(*helper, "record", str(repo), str(peer), "required")
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            git("add", *(str(peer) for peer in peer_dirs))
            git("commit", "-qm", "Approve both identical mission plans at the same base")

            first, second = peer_dirs
            stream = repo / ".sdd/logs" / first.name / "EXEC-fixture.stream.jsonl"
            stream.parent.mkdir(parents=True)
            started = run(*helper, "start", str(repo), str(first), "required", str(stream))
            self.assertEqual(started.stdout.strip(), "relay", started.stderr)
            initialized = run(*helper, "relay", str(repo), str(first), "required", str(stream),
                              input='{"type":"system","subtype":"init"}\n')
            self.assertEqual(initialized.returncode, 0, initialized.stdout + initialized.stderr)
            anchor.write_text("new\nrewritten\n" + original)
            existing = run(*helper, "check", str(repo), str(first), "required")
            self.assertEqual(existing.returncode, 0, existing.stdout + existing.stderr)
            unstarted = run(*helper, "check", str(repo), str(second), "required")
            self.assertNotEqual(unstarted.returncode, 0, unstarted.stdout + unstarted.stderr)
            self.assertIn("expected line", unstarted.stderr)

            anchor.write_text("rewritten\n" + original)
            provider_pid = parent / "provider.pid"
            fake.write_text(
                "#!/usr/bin/env python3\n"
                "from pathlib import Path\n"
                "import json, os, time\n"
                "mission = os.environ['FAULT_MISSION']\n"
                "markers = Path('.git/sdd-plan-anchor-starts')\n"
                "for record in markers.glob('*.json'):\n"
                "    if json.loads(record.read_text()).get('stream', '').startswith('.sdd/logs/' + mission + '/'):\n"
                "        record.unlink()\n"
                "        record.mkdir()\n"
                "        break\n"
                "Path(os.environ['FAULT_PROVIDER_PID']).write_text(str(os.getpid()))\n"
                "print(json.dumps({'type':'system','subtype':'init'}), flush=True)\n"
                "time.sleep(45)\n"
            )
            env.update(FAULT_MISSION=second.name, FAULT_PROVIDER_PID=str(provider_pid))
            failed = run(runner, "run", second.name, "--phase", "EXEC", "--max-phases", "1")
            self.assertEqual(failed.returncode, 3, failed.stdout + failed.stderr)
            self.assertIn("could not preserve the first EXEC launch receipt", failed.stdout + failed.stderr)
            self.assertFalse(Path("/proc", provider_pid.read_text()).exists())
            logs = repo / ".sdd/logs" / second.name
            self.assertIn("cost_usd=?", (logs / "pipeline.log").read_text())
            ledger = Path(env["SDD_STATE_DIR"]) / "autonomy-log.jsonl"
            events = [json.loads(line) for line in ledger.read_text().splitlines()]
            self.assertTrue(any(e.get("mission") == second.name and e.get("event") == "session" for e in events))
            self.assertTrue(any(e.get("mission") == second.name and e.get("kind") == "session-died" for e in events))

            shared_base = git("rev-parse", "HEAD")
            twin_name = "20261217-identical-approval"
            twins = [parent / f"worktree-{suffix}" for suffix in ("a", "b")]
            for index, tree in enumerate(twins):
                git("worktree", "add", "--quiet", "-b", f"approval-{index}", str(tree), shared_base)
                other = tree / "docs/handoffs" / twin_name
                other.mkdir()
                (other / "01-plano.md").write_text(shared_plan)
                proposal = run(*helper, "record", str(tree), str(other), "required")
                self.assertEqual(proposal.returncode, 0, proposal.stdout + proposal.stderr)
                git("-C", str(tree), "add", str(other))
                git("-C", str(tree), "commit", "-qm", f"Record independent approval {index}")
            one, two = twins
            one_mission = one / "docs/handoffs" / twin_name
            two_mission = two / "docs/handoffs" / twin_name
            self.assertNotEqual(git("-C", str(one), "rev-parse", "HEAD"),
                                git("-C", str(two), "rev-parse", "HEAD"))
            self.assertEqual((one_mission / "04-ancoras-aprovadas.json").read_text(),
                             (two_mission / "04-ancoras-aprovadas.json").read_text())
            twin_stream = one / ".sdd/logs" / twin_name / "EXEC-fixture.stream.jsonl"
            twin_stream.parent.mkdir(parents=True)
            self.assertEqual(run(*helper, "start", str(one), str(one_mission), "required",
                                 str(twin_stream)).stdout.strip(), "relay")
            launch = run(*helper, "relay", str(one), str(one_mission), "required", str(twin_stream),
                         input='{"type":"system","subtype":"init"}\n')
            self.assertEqual(launch.returncode, 0, launch.stdout + launch.stderr)
            (two / "anchor.txt").write_text("new\nrewritten\n" + original)
            twin_drift = run(*helper, "check", str(two), str(two_mission), "required")
            self.assertNotEqual(twin_drift.returncode, 0, twin_drift.stdout + twin_drift.stderr)
            self.assertIn("expected line", twin_drift.stderr)

    def test_anchor_citation_examples(self):
        anchors = run_path(str(ROOT / "bin/sdd-plan-anchors.py"))["declarations"]
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            (root / "anchor.txt").write_text("one\ntwo\n")
            template = (ROOT / "templates/plano.md").read_bytes()
            self.assertEqual(anchors(template, True, root), [])
            examples = (
                b"## Contexto verificado\n\nAt `12:30` see `localhost:3000`.\n\n"
                b"```text\nanchor.txt:2 is a syntax example.\n```\n\n"
                b"<!-- sdd:plan-anchors-v1 -->\n<!-- /sdd:plan-anchors-v1 -->\n"
            )
            self.assertEqual(anchors(examples, True, root), [])
            with self.assertRaisesRegex(ValueError, "anchor.txt:2: local line citation"):
                anchors(examples + b"\nEvidence: `anchor.txt:2`.\n", True, root)
            with self.assertRaisesRegex(ValueError, "missing.txt:2: local line citation"):
                anchors(examples + b"\nEvidence: `missing.txt:2`.\n", True, root)

    def test_concurrent_draft_save(self):
        loader = SourceFileLoader("planner_fixture", str(ROOT / "bin/sdd-plan-codex"))
        spec = spec_from_loader(loader.name, loader)
        planner = module_from_spec(spec)
        loader.exec_module(planner)
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            dest = root / "mission"
            staged = root / "staged"
            dest.mkdir()
            staged.mkdir()
            previous = {
                "00-missao.md": "---\naprovacao:\n---\n# Current\n",
                "01-plano.md": "Original evidence\n",
                "checkpoint.md": "Original check\n",
            }
            for name, content in previous.items():
                (dest / name).write_text(content)
                (staged / name).write_text(content if name != "01-plano.md" else "Revised evidence\n")
            exchange = planner.exchange_paths
            interrupted = False

            def operator_saves(first, second):
                nonlocal interrupted
                if not interrupted:
                    interrupted = True
                    first.write_text("Operator edit\n")
                exchange(first, second)

            with patch.object(planner, "exchange_paths", operator_saves):
                with self.assertRaisesRegex(ValueError, "operator edit was restored"):
                    planner.replace_draft(staged, dest, previous)
            self.assertEqual((dest / "01-plano.md").read_text(), "Operator edit\n")

            mission = "20261217-draft-fixture"
            materialized = root / mission
            materialized.mkdir()
            previous["00-missao.md"] = (
                f"---\nmissao: {mission}\nbranch: work\naprovacao:\nrisk_links: v1\n---\n# Draft\n"
            )
            for name, content in previous.items():
                (materialized / name).write_text(content)
            repair = {
                "stage": "draft",
                "answers": [],
                "draft": {**previous, "01-plano.md": "Revised evidence\n"},
                "readback_repair": {"artifacts": previous, "ready": True},
            }

            def interrupted_exchange(first, second):
                if first.name == "01-plano.md":
                    first.write_text("Operator edit before interruption\n")
                    exchange(first, second)
                    raise KeyboardInterrupt()
                exchange(first, second)

            with patch.object(planner, "mission_base", return_value=root), \
                 patch.object(planner, "git", return_value="work"), \
                 patch.object(planner.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)), \
                 patch.object(planner, "exchange_paths", interrupted_exchange):
                with self.assertRaisesRegex(planner.DraftConflict, "draft replacement interrupted"):
                    planner.materialize(root, mission, repair)
            recovered = list(root.glob(f".sdd-plan-*/{mission}/01-plano.md"))
            self.assertEqual(len(recovered), 1)
            self.assertEqual(recovered[0].read_text(), "Operator edit before interruption\n")

            # The displaced inode must also survive a successful return: an existing editor
            # descriptor still points to it after the atomic exchange.
            private = root / "private-recovery"
            private.mkdir()
            for name, content in previous.items():
                (materialized / name).write_text(content)
            with (materialized / "01-plano.md").open("a") as editor:
                with patch.object(planner, "mission_base", return_value=root), \
                     patch.object(planner, "git", return_value="work"), \
                     patch.object(planner.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)):
                    planner.materialize(root, mission, repair, private)
                editor.write("Late edit on original descriptor\n")
            self.assertEqual((materialized / "01-plano.md").read_text(), "Revised evidence\n")
            retained = list(private.glob(f".sdd-plan-*/{mission}/01-plano.md"))
            self.assertEqual(len(retained), 1)
            self.assertEqual(retained[0].read_text(),
                             "Original evidence\nLate edit on original descriptor\n")

if __name__ == "__main__":
    unittest.main()
