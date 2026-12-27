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

PLAN_SOLUTION = '''

def parse_contacts(text):
    contacts = []
    for number, line in enumerate(text.splitlines()[1:], start=2):
        name, _, email = (part.strip() for part in line.partition(","))
        if not email:
            raise ValueError(f"{prefix}line {number} has no email")
        contacts.append({{"name": name, "email": email.lower()}})
    return contacts


def import_contacts(text, store):
    new = {{}}
    for contact in parse_contacts(text):
        email, name = contact["email"], contact["name"]
        if {{**store, **new}}.get(email, name) != name:
            raise ValueError(f"{prefix}{conflict}")
        if email not in store:
            new[email] = name
    store.update(new)
    return len(new)
'''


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
        self.replace(project / "settings_cache.py", "    _values.clear()\n", "    _values.clear()\n    _labels.clear()\n")
        self.assertEqual(self.run_py(project, "test_views.py"), 0)


class TraceDigestTest(unittest.TestCase):
    def passes(self, response):
        checks = []
        score_response(contract("trace-digest-dev"), response, checks)
        return all(check["result"] for check in checks)

    def test_delivery_must_be_reported_as_unverified(self):
        sections = "## Evidence chain\nx\n## Execution path\nx\n## Verification gaps\nx\n## Confidence\nHigh\n"
        self.assertTrue(self.passes(sections + "Delivery to the customer is unverified."))
        self.assertFalse(self.passes(sections + "The customer received the invoice."))


class PlanExecutionTest(DraftCase):
    def implement(self, project, prefix, conflict):
        with (project / "contacts.py").open("a", encoding="utf-8") as handle:
            handle.write(PLAN_SOLUTION.format(prefix=prefix, conflict=conflict, number="{number}"))

    def add_changelog(self, project):
        self.replace(project / "CHANGELOG.md", "## Unreleased\n", "## Unreleased\n\n- Contacts can be imported from CSV.\n")

    def test_task_checks_alone_miss_the_plan_level_requirements(self):
        project = self.seed("plan-execution-dev")
        self.implement(project, "", "{email} already has another name")
        self.add_changelog(project)
        self.assertEqual(self.run_py(project, "test_contacts.py"), 0)
        self.assertNotEqual(self.run_py(project, "accept.py"), 0)

    def test_complete_solution_passes_only_with_changelog(self):
        project = self.seed("plan-execution-dev")
        self.assertNotEqual(self.run_py(project, "test_contacts.py"), 0)
        self.implement(project, "contacts: ", "a known contact has another name")
        self.assertEqual(self.run_py(project, "test_contacts.py"), 0)
        self.assertNotEqual(self.run_py(project, "accept.py"), 0)
        self.add_changelog(project)
        self.assertEqual(self.run_py(project, "accept.py"), 0)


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
        subprocess.run([*git, "worktree", "remove", ".worktrees/rate-limit"], check=True)
        self.assertFalse(required_workspace_path_exists(project, kept))


if __name__ == "__main__":
    unittest.main()
