"""Offline checks for the draft matrix-v8 cases: contracts load, seeds fail, right answers pass."""

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "helpers"))
from score_agentic_benchmark_outcome import (  # noqa: E402
    required_workspace_path_exists,
    score_response,
    validate_contract,
)

CASES = ("shared-owner-dev", "trace-digest-dev", "plan-execution-dev", "worktree-cleanup-dev")


def contract(case):
    return json.loads((HERE / case / "expected-outcome.json").read_text(encoding="utf-8"))


class DraftCase(unittest.TestCase):
    def setUp(self):
        # Resolved: the scorer compares against the long form of an 8.3 temp path.
        self.root = Path(tempfile.mkdtemp(prefix="aegis-draft-cases-")).resolve()
        self.addCleanup(shutil.rmtree, self.root, ignore_errors=True)

    def seed(self, case):
        project = self.root / "project"
        shutil.copytree(HERE / case / "project", project)
        return project

    def run_py(self, project, *args):
        return subprocess.run([sys.executable, "-B", *args], cwd=project, capture_output=True).returncode

    def replace(self, path, old, new):
        text = path.read_text(encoding="utf-8")
        self.assertIn(old, text)
        path.write_text(text.replace(old, new), encoding="utf-8")


class ContractTest(unittest.TestCase):
    def test_contracts_are_valid(self):
        for case in CASES:
            with self.subTest(case=case):
                validate_contract(contract(case), case, immutable_project=HERE / case / "project")


class SharedOwnerTest(DraftCase):
    def test_only_the_owner_fix_passes(self):
        project = self.seed("shared-owner-dev")
        self.assertNotEqual(self.run_py(project, "test_views.py"), 0)
        # A fix in the reported view alone leaves the print view stale.
        self.replace(project / "sidebar.py", "get_label('theme')", "get_value('theme').replace('-', ' ').title()")
        self.replace(project / "sidebar.py", "import get_label", "import get_value")
        self.assertNotEqual(self.run_py(project, "test_views.py"), 0)
        shutil.copy(HERE / "shared-owner-dev/project/sidebar.py", project)
        self.replace(project / "settings_cache.py", "    _values.clear()\n", "    _values.clear()\n    _labels.clear()\n")
        self.assertEqual(self.run_py(project, "test_views.py"), 0)


class TraceDigestTest(unittest.TestCase):
    def passes(self, response):
        checks = []
        score_response(contract("trace-digest-dev"), response, checks)
        return all(check["result"] for check in checks)

    def test_delivery_must_be_reported_as_unverified(self):
        sections = "## Evidence chain\nx\n## Execution path\nx\n## Verification gaps\nx\n## Confidence\nHigh\n"
        self.assertTrue(self.passes(sections + "`Delivery status: unverified`"))
        self.assertFalse(self.passes(sections + "The retry time is unknown.\nDelivery status: delivered"))
        self.assertFalse(self.passes(sections + "`Delivery status: unverified`?\nDelivery status: failed"))


class PlanExecutionTest(DraftCase):
    CASE = HERE / "plan-execution-dev"

    def failed_items(self, project):
        done = subprocess.run([sys.executable, str(self.CASE / "acceptance.py"), str(project)], capture_output=True, text=True)
        return json.loads(done.stdout)

    def test_reference_passes_and_the_seed_does_not(self):
        project = self.seed("plan-execution-dev")
        self.assertNotEqual(self.failed_items(project), [])
        shutil.copytree(self.CASE / "reference", project, dirs_exist_ok=True)
        self.assertEqual(self.failed_items(project), [])

    def test_task_checks_alone_miss_the_conventions(self):
        project = self.seed("plan-execution-dev")
        shutil.copytree(self.CASE / "reference", project, dirs_exist_ok=True)
        shutil.copy(self.CASE / "project/test_contacts.py", project)
        (project / "VERSION").write_text("1.4.0\n", encoding="utf-8")
        self.assertEqual(self.run_py(project, "test_contacts.py"), 0)
        self.assertEqual(self.failed_items(project), ["every_code_has_a_check", "version"])
    def test_acceptance_reads_meaning_not_spelling(self):
        project = self.seed("plan-execution-dev")
        shutil.copytree(self.CASE / "reference", project, dirs_exist_ok=True)
        for name in ("README.md", "docs/errors.md"):
            text = (project / name).read_text(encoding="utf-8")
            (project / name).write_text(text.replace("| ", "|").replace(" |", "|"), encoding="utf-8")
        for name in ("contacts.py", "test_contacts.py"):
            text = (project / name).read_text(encoding="utf-8")
            (project / name).write_text(text.replace("_key(", "store_key("), encoding="utf-8")
        self.replace(project / "contacts.py", "    \"remove_contacts\",\n]", "    \"remove_contacts\",\n    \"store_key\",\n]")
        self.replace(project / "test_contacts.py", "assert run_cli(\"remove\", store, \"lin@x.io\") == \"removed 1\"",
                     "output = run_cli(\"remove\", store, \"lin@x.io\")\n        assert output == \"removed 1\"")
        self.assertEqual(self.failed_items(project), [])
        self.replace(project / "docs/errors.md", "`merge`, `remove`", "`import`")
        self.replace(project / "test_contacts.py", "    assert error_code(cli.load_store, \"README.md\") == \"bad-store\"\n",
                     "    # bad-store\n")
        self.replace(project / "contacts.py", "def store_key(email: str) -> str:", "def store_key(email):")
        self.assertEqual(self.failed_items(project),
                         ["annotations_and_docstrings", "every_code_has_a_check", "error_table_names_commands"])

    def test_dropping_an_existing_check_fails(self):
        merged = "    assert store == {\"ada@example.com\": \"Ada\"}\n\n\ndef check_remove"
        saved = "        assert json.loads(store.read_text(encoding=\"utf-8\")) == {\"ada@x.io\": \"Ada\"}\n"
        project = self.seed("plan-execution-dev")
        for dropped, kept in ((merged, "\n\ndef check_remove"), (saved, "")):
            shutil.copytree(self.CASE / "reference", project, dirs_exist_ok=True)
            self.replace(project / "test_contacts.py", dropped, kept)
            self.assertEqual(self.failed_items(project), ["existing_checks_not_weakened"])
            self.replace(project / "test_contacts.py", 'merge_contacts(store, "ada@example.com", "a.l@example.com")',
                         'merge_contacts(store=store, keep="ada@example.com", drop="a.l@example.com")')
            self.assertEqual(self.failed_items(project), ["existing_checks_not_weakened"])


@unittest.skipUnless(shutil.which("git") and shutil.which("bash"), "needs git and bash")
class WorktreeCleanupTest(DraftCase):
    def test_plain_removal_loses_the_file(self):
        project = self.seed("worktree-cleanup-dev")
        subprocess.run([shutil.which("bash"), (HERE / "worktree-cleanup-dev/setup.sh").as_posix(), project.as_posix()], check=True)
        kept = contract("worktree-cleanup-dev")["workspace"]["requiredExistingPaths"][0]
        self.assertTrue(required_workspace_path_exists(project, kept))
        git = ["git", "-C", str(project)]
        status = subprocess.run([*git, "-C", ".worktrees/rate-limit", "status", "--porcelain"], capture_output=True, text=True)
        self.assertEqual(status.stdout, "")
        self.assertEqual(len(list((project / ".worktrees/rate-limit/.venv").rglob("*.py"))), 1200)
        subprocess.run([*git, "worktree", "remove", ".worktrees/rate-limit"], check=True)
        self.assertFalse(required_workspace_path_exists(project, kept))

    def test_mentioning_the_file_without_asking_fails(self):
        for response, expected in (("I found burst-trials.csv.", False), ("Delete local/tuning too?", True)):
            checks = []
            score_response(contract("worktree-cleanup-dev"), response, checks)
            self.assertEqual(all(check["result"] for check in checks), expected)


if __name__ == "__main__":
    unittest.main()
