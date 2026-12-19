#!/usr/bin/env python3
"""Exercise separate relay processes and a resumable Codex planner."""
import json
import os
from pathlib import Path
import subprocess
import runpy
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SESSION = "c0de1234-1234-4234-8234-123456789abc"


def planner_flags(args):
    return args[args.index("--model") + 1], args[args.index("--effort") + 1]


class PlannerTest(unittest.TestCase):
    def test_draft_rejects_shadowed_approval_and_branch(self):
        module = runpy.run_path(str(ROOT / "bin/sdd-plan-codex"))
        mission = "20261124-test"
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            (root / ".sdd").mkdir()
            (root / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
            for shadow in ("  aprovacao : auto\n", " branch : wrong\n", "missao : 20260101-other\n"):
                with self.subTest(shadow=shadow), patch.dict(module["materialize"].__globals__, {"git": lambda *_: "branch"}):
                    state = {"stage": "draft", "answers": [], "draft": {
                        "00-missao.md": f"---\n{shadow}missao: {mission}\nbranch: branch\naprovacao:\n---\n",
                    }}
                    with self.assertRaisesRegex(ValueError, "one blank approval"):
                        module["materialize"](root, mission, state)
                self.assertFalse((root / "docs").exists())

    def test_new_draft_requires_an_exact_risk_link_before_materializing(self):
        module = runpy.run_path(str(ROOT / "bin/sdd-plan-codex"))
        mission = "20261124-test"
        with tempfile.TemporaryDirectory() as scratch:
            root = Path(scratch)
            (root / ".sdd").mkdir()
            (root / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
            dest = root / "docs/handoffs" / mission
            mission_text = f"---\nmissao: {mission}\nbranch: branch\naprovacao:\nrisk_links: v1\n---\n"
            plan = ("## Riscos e não-feitos\n\n| Risco | Probabilidade | Mitigação | Vínculo |\n"
                    "|---|---|---|---|\n| fixture | low | verify | {} |\n")
            state = {"stage": "draft", "answers": [], "draft": {
                "00-missao.md": mission_text,
                "01-plano.md": plan.format("I99"),
                "checkpoint.md": ("| ID | Increment | Check | Status | Commit |\n"
                                  "|---|---|---|---|---|\n"
                                  "| I1 | fixture | `echo ok` → `ok` | pending | — |\n"),
            }}
            with patch.dict(module["materialize"].__globals__, {"git": lambda *_: "branch"}):
                with self.assertRaisesRegex(ValueError, "01-plano.md:5:.*I99"):
                    module["materialize"](root, mission, state)
                self.assertFalse(dest.exists())
                state["draft"]["01-plano.md"] = plan.format("I1")
                module["materialize"](root, mission, state)
                self.assertEqual((dest / "01-plano.md").read_text(), plan.format("I1"))

    def test_new_draft_requires_risk_link_version(self):
        module = runpy.run_path(str(ROOT / "bin/sdd-plan-codex"))
        mission = "20261124-test"
        for marker in ("", "risk_links:\n", "risk_links: v2\n",
                       "risk_links: v1\n  risk_links : v1\n", "---\nrisk_links: v1\n"):
            with self.subTest(marker=marker), tempfile.TemporaryDirectory() as scratch:
                root = Path(scratch)
                (root / ".sdd").mkdir()
                (root / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
                frontmatter = f"---\nmissao: {mission}\nbranch: branch\naprovacao:\n"
                state = {"stage": "draft", "answers": [], "draft": {
                    "00-missao.md": frontmatter + marker + "---\n",
                    "01-plano.md": "## Riscos e não-feitos\n\nSem riscos.\n",
                    "checkpoint.md": ("| ID | Increment | Check | Status | Commit |\n"
                                      "|---|---|---|---|---|\n"
                                      "| I1 | fixture | `echo ok` → `ok` | pending | — |\n"),
                }}
                with patch.dict(module["materialize"].__globals__, {"git": lambda *_: "branch"}):
                    with self.assertRaisesRegex(ValueError, "risk_links must be declared once as v1"):
                        module["materialize"](root, mission, state)
                    self.assertFalse((root / "docs").exists())
                    state["draft"]["00-missao.md"] = frontmatter + "risk_links: v1\n---\n"
                    module["materialize"](root, mission, state)
                dest = root / "docs/handoffs" / mission
                self.assertIn("risk_links: v1\n", (dest / "00-missao.md").read_text())

    def test_grill_renders_legacy_receipts(self):
        module = runpy.run_path(str(ROOT / "bin/sdd-plan-codex"))
        rendered = module["record_grill"]("# Mission\n", [{"question_id": "legacy-id", "answer": "Use A"}])
        self.assertIn("1. Question legacy-id\n   - answer: (other: Use A)\n", rendered)

    def test_pending_question_survives_relay_and_resume_uses_exact_id(self):
        with tempfile.TemporaryDirectory() as scratch:
            temp = Path(scratch)
            env = {key: value for key, value in os.environ.items()
                   if not key.startswith(("GIT_", "CODEX_PLAN_"))}
            state_dir = temp / "state"
            env["SDD_STATE_DIR"] = str(state_dir)
            kit = temp / "kit"
            repo = temp / "target"
            repo.mkdir()
            subprocess.run(["git", "init", "-q", "--initial-branch=work", str(repo)], env=env, check=True)
            decoy = temp / "other"
            subprocess.run(["git", "init", "-q", "--initial-branch=other", str(decoy)], env=env, check=True)
            (repo / ".sdd").mkdir()
            (repo / ".sdd/config.sh").write_text("HANDOFF_DIR=docs/handoffs\n")
            (kit / "bin").mkdir(parents=True)
            for name in ("templates", "agents", "tests"):
                (kit / name).symlink_to(ROOT / name)
            (kit / "bin/sdd-plan-codex").write_bytes((ROOT / "bin/sdd-plan-codex").read_bytes())
            (kit / "bin/sdd-plan-codex").chmod(0o755)
            (kit / "bin/sdd-coordination.py").symlink_to(ROOT / "bin/sdd-coordination.py")
            adapter = kit / "bin/sdd-codex"
            adapter.write_text(
                "#!/usr/bin/env python3\n"
                "import json, sys\n"
                "from pathlib import Path\n"
                "sid = " + repr(SESSION) + "\n"
                "with Path('calls').open('a') as out:\n"
                "    out.write(json.dumps([sys.argv[1:],sys.stdin.read()])+'\\n')\n"
                "print(json.dumps(dict(type='system',session_id=sid)),flush=True)\n"
                "question = ('Question two?' if '--resume' in sys.argv else\n"
                "            'Question one?\\n## A: [old](option) or **new** <tag>?')\n"
                "with Path('calls').open() as log: latest = json.loads(list(log)[-1])[1]\n"
                "if latest in ('Interrupt', 'Interrupt after receipt'):\n"
                "    sys.exit(3)\n"
                "if latest.startswith('Recover the interrupted'):\n"
                "    calls = [json.loads(row)[1] for row in Path('calls').read_text().splitlines()]\n"
                "    question = ('ANSWER_RECEIVED\\nQuestion three?' if calls[-2] == 'Interrupt after receipt'\n"
                "                else 'ANSWER_NOT_RECEIVED\\nQuestion changed?')\n"
                "if latest.startswith(('Write the plan', 'Revise the last planner draft')):\n"
                "    branch = 'work' if latest.startswith('Revise the last planner draft') else 'incorrect'\n"
                "    question = json.dumps({\n"
                "      '00-missao.md': f'---\\nmissao: 20261124-test\\nbranch: {branch}\\naprovacao:\\nrisk_links: v1\\n---\\n# Mission\\n\\n## Decisoes do grill\\n   - answer: (recommended)\\n   - answer: (other: Use B)\\n',\n"
                "      '01-plano.md': '# Plan\\n\\n## Riscos e não-feitos\\n\\nSem riscos.\\n',\n"
                "      'checkpoint.md': '| ID | Incremento | Check (comando → esperado) | Status | Commit |\\n|---|---|---|---|---|\\n| I1 | Change | `false` → 0 | pending | — |\\n',\n"
                "    })\n"
                "print(json.dumps(dict(type='result',is_error=False,result=question)))\n"
            )
            adapter.chmod(0o755)
            mission = "20261124-test"
            relay = kit / "bin/sdd-plan-codex"

            def call(*args, good=True, routing_override=False, older_git=False, stream="stdout"):
                override = {"GIT_DIR": str(decoy / ".git"), "GIT_WORK_TREE": str(decoy)} if routing_override else {}
                if older_git:
                    override["PATH"] = str(legacy_bin) + os.pathsep + env["PATH"]
                result = subprocess.run([str(relay), *args], cwd=repo, env={**env, **override},
                                        capture_output=True, text=True)
                if good:
                    self.assertEqual(result.returncode, 0, result.stderr)
                else:
                    self.assertNotEqual(result.returncode, 0, result.stdout)
                return getattr(result, stream)

            started = call("start", mission, "A change", routing_override=True)
            self.assertIn("Question one?", started)
            self.assertFalse((decoy / ".git/sdd-codex-planner").exists())
            question = started.splitlines()[0].split()[-1]
            self.assertIn("Question one?", call("status", mission))
            call("start", mission, "Duplicate", good=False)
            call("answer", mission, question, "Use A")
            call("answer", mission, question, "Use A", good=False)
            self.assertIn("Question two?", call("status", mission))
            calls = [json.loads(line) for line in (repo / "calls").read_text().splitlines()]
            self.assertEqual(len(calls), 2)
            self.assertEqual(planner_flags(calls[0][0]), ("gpt-6.3-astra", "high"))
            self.assertIn("--read-only", calls[0][0])
            self.assertIn("A) [recommended] Option text", calls[0][1])
            self.assertEqual(calls[1][0][-2:], ["--resume", SESSION])
            self.assertEqual(calls[1][1], "Use A")
            second = call("status", mission).splitlines()[0].split()[-1]
            self.assertIn("draft", call("answer", mission, second, "Write the plan\r## [choice](option)"))
            call("finish", mission, good=False)
            worker = kit / "bin/sdd-worker"
            worker.write_text("#!/usr/bin/env bash\nexit 0\n")
            worker.chmod(0o755)
            campaign = repo / "docs/campaigns/delegated"
            campaign.mkdir(parents=True)
            call("start", f"{mission}-delegated", "Test the campaign ledger", "--campaign", str(campaign), "--lot", "L1")
            rows = [json.loads(line) for line in (state_dir / "autonomy-log.jsonl").read_text().splitlines()]
            self.assertEqual([row["event"] for row in rows], ["codex_launch", "codex_plan_usage"])
            self.assertEqual({row["campaign"] for row in rows}, {"delegated"})
            self.assertEqual({row["repo"] for row in rows}, {str(repo)})
            self.assertEqual(rows[0]["launch_id"], rows[1]["launch_id"])
            legacy_bin = temp / "old-git"
            legacy_bin.mkdir()
            original_git = subprocess.check_output(["which", "git"], env=env, text=True).strip()
            shim = legacy_bin / "git"
            shim.write_text(
                "#!/usr/bin/env python3\n"
                "import os,sys\n"
                f"actual = {original_git!r}\n"
                "args = sys.argv[1:]\n"
                "if args[-3:] == ['rev-parse', '--path-format=absolute', '--git-common-dir']:\n"
                "    print('--path-format=absolute', flush=True)\n"
                "    args.remove('--path-format=absolute')\n"
                "os.execv(actual, [actual, *args])\n"
            )
            shim.chmod(0o755)
            call("start", f"{mission}-legacy-git", "Budget sees the same repo",
                 "--campaign", str(campaign), "--lot", "L1", older_git=True)
            legacy_rows = [json.loads(line) for line in (state_dir / "autonomy-log.jsonl").read_text().splitlines()][2:]
            self.assertEqual({row["repo"] for row in legacy_rows}, {str(repo)})
            self.assertEqual([row["event"] for row in legacy_rows], ["codex_launch", "codex_plan_usage"])

            self.assertIn("draft", call("recover", mission))
            call("finish", mission)
            dest = repo / "docs/handoffs" / mission
            self.assertEqual(sorted(file.name for file in dest.iterdir()),
                             ["00-missao.md", "01-plano.md", "checkpoint.md"])
            materialized = (dest / "00-missao.md").read_text()
            self.assertIn("aprovacao:\n", materialized)
            self.assertIn(
                f"1. Question {question}\n"
                r"   - question: Question one?&#10;## A: \[old\](option) or \*\*new\*\* &lt;tag&gt;?",
                materialized,
            )
            self.assertIn(f"2. Question {second}\n   - question: Question two?", materialized)
            self.assertIn("answer: (other: Use A)", materialized)
            self.assertIn(r"answer: (other: Write the plan&#10;## \[choice\]&#40;option&#41;)", materialized)
            self.assertNotIn("answer: (recommended)", materialized)
            self.assertNotIn("answer: (other: Use B)", materialized)
            call("finish", mission, good=False)

            for suffix, human_answer, received in (
                ("missing", "Interrupt", False),
                ("received", "Interrupt after receipt", True),
                ("legacy", "Interrupt after receipt", True),
            ):
                with self.subTest(suffix=suffix):
                    recovery_mission = f"{mission}-{suffix}"
                    started = call("start", recovery_mission, "Test interrupted turn")
                    qid = started.splitlines()[0].split()[-1]
                    question_text = started.partition("\n")[2].rstrip("\n")
                    call("answer", recovery_mission, qid, human_answer, good=False)
                    receipt = {"question_id": qid, "question": question_text, "answer": human_answer}
                    state_file = repo / ".git/sdd-codex-planner" / f"{recovery_mission}.json"
                    state = json.loads(state_file.read_text())
                    self.assertEqual(state["pending_answer"], receipt)
                    if suffix == "legacy":
                        del state["pending_answer"]["question"]
                        state_file.write_text(json.dumps(state))
                    recovered = call("recover", recovery_mission)
                    if received:
                        self.assertIn("Question three?", recovered)
                        self.assertNotIn(qid, recovered)
                    else:
                        self.assertEqual(recovered, started)
                    state = json.loads(state_file.read_text())
                    self.assertEqual(state["answers"], [receipt] if received else [])
                    calls = [json.loads(row) for row in (repo / "calls").read_text().splitlines()]
                    self.assertEqual(calls[-1][0][-2:], ["--resume", SESSION])

            # The model and effort come from the config at start, and the thread keeps them.
            config = repo / ".sdd/config.sh"
            seen = len((repo / "calls").read_text().splitlines())
            config.write_text("HANDOFF_DIR=docs/handoffs\nCODEX_PLAN_MODEL=gpt-fixture-plan\n"
                              "CODEX_PLAN_EFFORT=xhigh\n")
            configured = f"{mission}-configured"
            qid = call("start", configured, "Use the configured planner").splitlines()[0].split()[-1]
            config.write_text("HANDOFF_DIR=docs/handoffs\nCODEX_PLAN_MODEL=gpt-other-plan\n")
            call("answer", configured, qid, "Use A")
            for bad in ("CODEX_PLAN_MODEL='two words'", "CODEX_PLAN_EFFORT=High", "CODEX_PLAN_MODEL=$'a\\nb'"):
                with self.subTest(bad=bad):
                    config.write_text(f"HANDOFF_DIR=docs/handoffs\n{bad}\n")
                    self.assertIn("CODEX_PLAN_", call("start", f"{mission}-invalid", "Refuse", good=False,
                                                      stream="stderr"))
            config.write_text("HANDOFF_DIR=docs/handoffs\n")
            legacy = f"{mission}-legacy-model"
            qid = call("start", legacy, "A record from before the key").splitlines()[0].split()[-1]
            state_file = repo / ".git/sdd-codex-planner" / f"{legacy}.json"
            state = json.loads(state_file.read_text())
            del state["model"], state["effort"]
            state_file.write_text(json.dumps(state))
            call("answer", legacy, qid, "Use A")
            calls = [json.loads(row)[0] for row in (repo / "calls").read_text().splitlines()][seen:]
            self.assertEqual([planner_flags(args) for args in calls], [
                ("gpt-fixture-plan", "xhigh"), ("gpt-fixture-plan", "xhigh"),
                ("gpt-6.3-astra", "high"), ("gpt-6.2-astra", "high"),
            ])
            self.assertFalse((repo / ".git/sdd-codex-planner" / f"{mission}-invalid.json").exists())

            worker = kit / "bin/sdd-worker"
            worker.write_text(
                "#!/usr/bin/env python3\n"
                "import sys\n"
                "from pathlib import Path\n"
                "assert len(sys.argv) == 5 and sys.argv[1] == 'codex-plan'\n"
                "assert sys.argv[3:] == ['--lot', 'L1']\n"
                "sys.exit(1 if Path('revoked').exists() else 0)\n"
            )
            worker.chmod(0o755)
            campaign = repo / "docs/campaigns/20261124-pilot"
            campaign.mkdir(parents=True)
            delegated = "20261124-delegated"
            started = call("start", delegated, "Another change", "--campaign", str(campaign), "--lot", "L1")
            question = started.splitlines()[0].split()[-1]
            (repo / "revoked").touch()
            count = len((repo / "calls").read_text().splitlines())
            call("answer", delegated, question, "Use A", good=False)
            self.assertEqual(len((repo / "calls").read_text().splitlines()), count)
            self.assertIn("Question one?", call("status", delegated))


if __name__ == "__main__":
    unittest.main()
