"""Offline examples for the shared run-validity classifier (run from this directory)."""

import json
import tempfile
import unittest
from pathlib import Path

from codex_events import run_validity


def log(*events) -> Path:
    handle = tempfile.NamedTemporaryFile("w", suffix=".jsonl", delete=False, encoding="utf-8")
    for event in events:
        handle.write(json.dumps(event) + "\n")
    handle.close()
    return Path(handle.name)


def message(text):
    return {"type": "item.completed", "item": {"type": "agent_message", "text": text}}


def command(exit_code, output=""):
    return {"type": "item.completed",
            "item": {"type": "command_execution", "command": "x", "exit_code": exit_code,
                     "aggregated_output": output}}


DONE = {"type": "turn.completed"}


class RunValidityTest(unittest.TestCase):
    def test_valid(self):
        self.assertEqual(run_validity(log(command(0), message("Fixed it."), DONE)), (True, "ok"))

    def test_tool_call_text(self):
        valid, reason = run_validity(log(message('{"uri":"skills://plugins/x/skill.md","start_line":1}---'), DONE))
        self.assertFalse(valid)
        self.assertIn("tool-call", reason)

    def test_lone_opening_message(self):
        valid, reason = run_validity(log(message("I'll check the worktree, then remove it."), DONE))
        self.assertFalse(valid)
        self.assertIn("no commands", reason)

    def test_no_message(self):
        self.assertEqual(run_validity(log(command(0), DONE))[1], "no agent message")

    def test_all_access_denied(self):
        denied = "Access to the path 'C:\\Users\\ADMINI~1\\x' is denied."
        self.assertEqual(run_validity(log(command(1, denied), message("blocked"), DONE))[1],
                         "workspace access denied")

    def test_some_denials_but_work_done_is_valid(self):
        denied = "Access is denied."
        self.assertTrue(run_validity(log(command(1, denied), command(0), message("Done."), DONE))[0])

    def test_timeout(self):
        valid, reason = run_validity(log(command(0), message("Working on it...")))
        self.assertFalse(valid)
        self.assertIn("did not complete", reason)


if __name__ == "__main__":
    unittest.main()
