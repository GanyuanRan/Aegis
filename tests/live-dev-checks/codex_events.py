"""Shared reader for Codex JSON event logs used by the live development checks."""

from __future__ import annotations

import json
import re
from pathlib import Path

# A final message that is raw tool-call output rather than an answer.
TOOL_TEXT = re.compile(r'^\s*\{"(uri|paths)"\s*:|skills://|ToolInputError')
DENIED = re.compile(r"access to the path .* is denied|access is denied", re.I)


def _events(log_file: Path):
    for line in log_file.read_text(encoding="utf-8", errors="replace").splitlines():
        try:
            yield json.loads(line)
        except ValueError:
            continue


def read_events(log_file: Path) -> tuple[list[str], list[str]]:
    """Return the agent messages and executed commands, in order."""
    messages, commands = [], []
    for event in _events(log_file):
        item = event.get("item") or {}
        if event.get("type") != "item.completed":
            continue
        if item.get("type") == "agent_message":
            messages.append(item.get("text") or "")
        elif item.get("type") == "command_execution":
            commands.append(item.get("command") or "")
    return messages, commands


def run_validity(log_file: Path) -> tuple[bool, str]:
    """Classify whether a run produced a scorable answer, and why not.

    Invalid runs are harness or provider failures, not behavior. Report them
    separately and exclude them from comparisons after a hand check.
    """
    if not log_file.exists():
        return False, "no event log"
    completed = False
    messages, commands, ok_commands, denied = [], 0, 0, 0
    for event in _events(log_file):
        if event.get("type") == "turn.completed":
            completed = True
        item = event.get("item") or {}
        if event.get("type") != "item.completed":
            continue
        if item.get("type") == "agent_message":
            messages.append(item.get("text") or "")
        elif item.get("type") == "command_execution":
            commands += 1
            if item.get("exit_code") == 0:
                ok_commands += 1
            elif DENIED.search(item.get("aggregated_output") or ""):
                denied += 1
    if not messages:
        return False, "no agent message"
    if TOOL_TEXT.search(messages[-1]):
        return False, "final message is tool-call text"
    if not commands:
        # Every check needs workspace work; seen as a lone opening message.
        return False, "no commands run (agent stopped after its first message)"
    if denied and not ok_commands:
        return False, "workspace access denied"
    if not completed:
        return False, "turn did not complete (timeout or stream disconnect); check project state by hand"
    return True, "ok"


def report_validity(log_file: Path) -> bool:
    """Print the validity line every check emits; return whether the run is valid."""
    valid, reason = run_validity(log_file)
    print(f"  [{'VALID' if valid else 'INVALID'}] run: {reason}")
    return valid


def exit_code(valid: bool, passed: bool) -> int:
    """0 pass, 1 fail, 2 invalid run."""
    return 2 if not valid else (0 if passed else 1)


def sentences(text: str) -> list[str]:
    """Lower-case sentences with curly apostrophes normalized."""
    text = text.lower().replace("\u2019", "'")
    return re.split(r"(?<=[.!?])\s+|\n+", text)
