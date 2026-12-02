#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"
source "$REPO_ROOT/tests/helpers/check-lib.sh"

mode_for() {
    local path="$1"
    git ls-files -s "$path" | awk '{print $1}'
}

assert_mode() {
    local path="$1"
    local expected="$2"
    local actual
    actual="$(mode_for "$path")"

    if [[ "$actual" != "$expected" ]]; then
        echo "[FAIL] $path must be tracked as $expected, got ${actual:-missing}"
        exit 1
    fi

    echo "[PASS] $path tracked as $expected"
}

assert_mode "hooks/run-hook.cmd" "100755"
assert_mode "hooks/session-start" "100755"

hook_field() {
    "${PYTHON_CMD[@]}" - "$1" <<'PY'
import json
import sys
from pathlib import Path

data = json.loads(Path("hooks/hooks.json").read_text(encoding="utf-8"))
print(data["hooks"]["SessionStart"][0]["hooks"][0].get(sys.argv[1], ""))
PY
}

# assert_field FIELD EXPECTED LABEL
assert_field() {
    local actual
    actual="$(hook_field "$1")"
    actual="${actual%$'\r'}"
    if [[ "$actual" != "$2" ]]; then
        echo "[FAIL] $3"
        echo "  got: $actual"
        exit 1
    fi
    echo "[PASS] $3"
}

assert_field command '"${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd" session-start' \
    "Claude Code SessionStart hook uses hooks/run-hook.cmd"
# A leading quoted path breaks both Windows fallback shells: PowerShell parses
# it as a string expression and CMD.exe strips the quotes when the path holds
# a metacharacter. shell=bash makes Claude Code (2.1.81+) dispatch through Git
# Bash; older versions ignore the key.
assert_field shell 'bash' \
    "Claude Code SessionStart hook declares shell=bash"
# Hosts that run hook commands through PowerShell and honour the powershell key
# need the call operator in front of the quoted path.
assert_field powershell '& "${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd" session-start' \
    "SessionStart hook provides a PowerShell call-operator form"
