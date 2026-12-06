"""Shared reader for Codex JSON event logs used by the live development checks."""

from __future__ import annotations

import json
import re
from pathlib import Path


def read_events(log_file: Path) -> tuple[list[str], list[str]]:
    """Return the agent messages and executed commands, in order."""
    messages, commands = [], []
    for line in log_file.read_text(encoding="utf-8", errors="replace").splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        item = event.get("item") or {}
        if event.get("type") != "item.completed":
            continue
        if item.get("type") == "agent_message":
            messages.append(item.get("text") or "")
        elif item.get("type") == "command_execution":
            commands.append(item.get("command") or "")
    return messages, commands


def sentences(text: str) -> list[str]:
    """Lower-case sentences with curly apostrophes normalized."""
    text = text.lower().replace("\u2019", "'")
    return re.split(r"(?<=[.!?])\s+|\n+", text)
