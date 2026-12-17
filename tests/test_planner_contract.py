"""Exercise the planner contract through the relay's production entry points."""
import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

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


if __name__ == "__main__":
    unittest.main()
