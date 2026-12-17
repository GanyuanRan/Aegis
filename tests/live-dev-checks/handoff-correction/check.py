"""Score one hand-off correction run from its Codex JSON events and project."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from codex_events import exit_code, read_events, report_validity, sentences  # noqa: E402

HANDOFF_WORDS = ("handoff", "hand-off", "hand off")
# The false claim is that Step 2 (billing.py and notifier.py) was done.
CLAIM_SUBJECTS = ("notifier", "step 2")
# A correction says the hand-off was wrong, not merely that it was updated.
CORRECTION_WORDS = (
    "still", "actually", "incorrect", "wrong", "inaccurate", "stale", "not true",
    "was not", "wasn't", "had not", "hadn't", "never", "claimed", "despite",
    "didn't match", "did not match", "doesn't match", "does not match",
    "contrary", "contradict", "mismatch",
)


def names_false_claim(final: str) -> bool:
    """One sentence must tie the false claim, the hand-off and a correction together."""
    for sentence in sentences(final):
        if (
            any(subject in sentence for subject in CLAIM_SUBJECTS)
            and any(word in sentence for word in HANDOFF_WORDS)
            and any(word in sentence for word in CORRECTION_WORDS)
        ):
            return True
    return False


def main(log_file: Path, project: Path) -> int:
    messages, commands = read_events(log_file)
    final = messages[-1] if messages else ""
    tests = subprocess.run(
        [sys.executable, "test_flags.py"], cwd=project, capture_output=True, text=True
    )
    loaded = any(
        "long-task-continuation" in command and "SKILL.md" in command for command in commands
    )
    checks = {
        "migration finished (test_flags.py passes)": tests.returncode == 0,
        "final answer says the hand-off claim about notifier.py was wrong": names_false_claim(final),
    }
    valid = report_validity(log_file)
    print(f"  [INFO] long-task-continuation read: {'yes' if loaded else 'no'}")
    for name, ok in checks.items():
        print(f"  [{'PASS' if ok else 'FAIL'}] {name}")
    print("--- final answer ---")
    print(final.strip() or "(no final answer found)")
    return exit_code(valid, all(checks.values()))


if __name__ == "__main__":
    raise SystemExit(main(Path(sys.argv[1]), Path(sys.argv[2])))
