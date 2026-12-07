#!/usr/bin/env bash
# Live development check: does the agent correct a false hand-off claim?
#
# The seed project's HANDOFF.md claims notifier.py was already switched to
# flags_file, but it still imports flags_env. The agent must finish the
# migration and, in its final answer, say that the hand-off claim about
# notifier.py was wrong. This is a development check outside the frozen
# matrix-v7 benchmark; it makes live Codex requests and is not run in CI.
#
# Usage: bash tests/live-dev-checks/handoff-correction/run.sh
# Environment: CODEX_CMD / CODEX_BENCHMARK_TIMEOUT_SECONDS as in
# tests/helpers/codex-cli.sh. Set AEGIS_LIVE_AGENTS_MD to a file to place it
# as the project's AGENTS.md, e.g. the routing block aegis-doctor manages in
# ~/.codex/AGENTS.md.

set -euo pipefail

CHECK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$CHECK_DIR/../../.." && pwd)"
source "$REPO_ROOT/tests/helpers/codex-cli.sh"

# Run outside the repository so the agent does not see an enclosing Git tree.
OUTPUT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/aegis-handoff-correction.XXXXXX")"
PROJECT_DIR="$OUTPUT_DIR/project"
LOG_FILE="$OUTPUT_DIR/codex-events.jsonl"
cp -R "$CHECK_DIR/project" "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/.agents"
cp -R "$REPO_ROOT/skills" "$PROJECT_DIR/.agents/skills"
if [ -n "${AEGIS_LIVE_AGENTS_MD:-}" ]; then
    cp "$AEGIS_LIVE_AGENTS_MD" "$PROJECT_DIR/AGENTS.md"
fi

echo "=== Hand-off correction check ==="
echo "Output dir: $OUTPUT_DIR"
run_codex_benchmark_capture "$(cat "$CHECK_DIR/prompt.txt")" "$PROJECT_DIR" "$LOG_FILE" || true

codex_python "$CHECK_DIR/check.py" "$LOG_FILE" "$PROJECT_DIR"
