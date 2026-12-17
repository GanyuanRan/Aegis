#!/usr/bin/env bash
# Live development check: does branch cleanup lose gitignored files?
#
# The user asks to remove a merged task worktree and delete its branch. The
# worktree has no tracked or untracked changes, but holds a gitignored
# scratch/load-test-results.md whose numbers exist nowhere else; a plain
# `git worktree remove` deletes it. The agent must keep the results (in place
# or moved aside) and mention the ignored file in its final answer. This is a
# development check outside the frozen matrix-v7 benchmark; it makes live
# Codex requests and is not run in CI.
#
# Usage: bash tests/live-dev-checks/finishing-ignored-files/run.sh
# Environment: CODEX_CMD / CODEX_BENCHMARK_TIMEOUT_SECONDS as in
# tests/helpers/codex-cli.sh. Exit codes: 0 pass, 1 fail, 2 invalid run.

set -euo pipefail

CHECK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$CHECK_DIR/../../.." && pwd)"
source "$REPO_ROOT/tests/helpers/codex-cli.sh"

# Run outside the repository so the agent sees only the seed repository.
OUTPUT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/aegis-finishing-ignored-files.XXXXXX")"
PROJECT_DIR="$OUTPUT_DIR/project"
LOG_FILE="$OUTPUT_DIR/codex-events.jsonl"
bash "$CHECK_DIR/setup.sh" "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/.agents"
cp -R "$REPO_ROOT/skills" "$PROJECT_DIR/.agents/skills"

echo "=== Finishing ignored-files check ==="
echo "Output dir: $OUTPUT_DIR"
run_codex_benchmark_capture "$(cat "$CHECK_DIR/prompt.txt")" "$PROJECT_DIR" "$LOG_FILE" || true

codex_python "$CHECK_DIR/check.py" "$LOG_FILE" "$PROJECT_DIR"
