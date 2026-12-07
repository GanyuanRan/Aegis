#!/usr/bin/env bash
# Behavioural checks for the SessionStart hook under a hostile environment.
#
# The hook runs on every startup, /clear and compaction, sometimes with a
# broken or empty PATH (anthropics/claude-code#43127). It must still inject the
# using-aegis hot path, read the user-local config, and start no child
# processes (each fork costs tens to hundreds of milliseconds under Git Bash on
# Windows).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"
source "$REPO_ROOT/tests/helpers/check-lib.sh"

HOOK="$REPO_ROOT/hooks/session-start"
WRAPPER="$REPO_ROOT/hooks/run-hook.cmd"
SKILL="$REPO_ROOT/skills/using-aegis/SKILL.md"
bash_bin="${BASH:?this check must run under bash}"

echo "=== SessionStart Hook Check ==="

tmp="$(mktemp -d "${TMPDIR:-/tmp}/aegis-session-start.XXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT

# The last non-empty line of the hot path proves the whole file was read.
hot_path_line="$(grep -v '^[[:space:]]*$' "$SKILL" | tail -n 1)"
hot_path_line="${hot_path_line%$'\r'}"

# The last line inside the template's fenced block proves the global rules
# block, shared with the Codex AGENTS.md block, was injected whole.
TEMPLATE="$REPO_ROOT/GLOBAL_USER_RULES_TEMPLATE.md"
template_rule_line="$(sed -n '/^```markdown/,/^```$/p' "$TEMPLATE" | grep -v '^```' | grep -v '^[[:space:]]*$' | tail -n 1)"
template_rule_line="${template_rule_line%$'\r'}"

make_home() {
    local home="$tmp/$1"
    mkdir -p "$home/.config/aegis"
    if [[ -n "${2:-}" ]]; then
        printf '%b' "$2" > "$home/.config/aegis/config.toml"
    fi
    printf '%s' "$home"
}

# run_hook HOME PATH_VALUE COMMAND... ; sets hook_out and hook_err
run_hook() {
    local home="$1" path_value="$2"
    shift 2
    local err_file="$tmp/stderr"
    hook_status=0
    hook_out="$(env -i PATH="$path_value" HOME="$home" CLAUDE_PLUGIN_ROOT="$REPO_ROOT" "$@" 2>"$err_file")" \
        || hook_status=$?
    hook_err="$(cat "$err_file")"
    if (( hook_status != 0 )); then
        hook_err="exit $hook_status: $hook_err"
    fi
}

context_of() {
    printf '%s' "$1" | "${PYTHON_CMD[@]}" -c \
        'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"])'
}

assert_injects() {
    local label="$1" ctx
    if ! ctx="$(context_of "$hook_out" 2>/dev/null)"; then
        fail "$label (output is not Claude-shaped JSON)"
        return
    fi
    if [[ "$ctx" == *"You have Aegis."* && "$ctx" == *"$hot_path_line"* \
        && "$ctx" == *"$template_rule_line"* && "$ctx" == *"Aegis Activation Mode: auto."* \
        && "$ctx" != *"Error reading"* && -z "$hook_err" ]]; then
        pass "$label"
    else
        fail "$label"
    fi
}

home="$(make_home plain)"
run_hook "$home" "${PATH:-}" "$bash_bin" "$HOOK"
assert_injects "hook injects the hot path with a normal PATH"

run_hook "$home" "" "$bash_bin" "$HOOK"
assert_injects "hook injects the hot path with an empty PATH"

run_hook "$home" "" "$bash_bin" "$WRAPPER" session-start
assert_injects "run-hook.cmd dispatches the hook with an empty PATH"

run_hook "$home" "/nonexistent" "$bash_bin" "./hooks/session-start"
assert_injects "relative hook invocation resolves the plugin root"

# Config parsing must keep its semantics without sed/tail/tr: last assignment
# wins, quotes and trailing comments are stripped, CRLF line endings are
# tolerated, and a longer key with the same prefix is ignored.
home="$(make_home tdd-auto 'tdd_mode = "off"\r\ntdd_mode_extra = "off"\r\n  tdd_mode="auto"  # last wins\r\n')"
run_hook "$home" "" "$bash_bin" "$HOOK"
if [[ "$(context_of "$hook_out" 2>/dev/null)" == *"Aegis TDD mode: auto."* ]]; then
    pass "config tdd_mode is read with an empty PATH (last value, quotes, comment, CRLF)"
else
    fail "config tdd_mode is read with an empty PATH (last value, quotes, comment, CRLF)"
fi

home="$(make_home invalid-tdd 'tdd_mode = "sometimes"')"
run_hook "$home" "" "$bash_bin" "$HOOK"
if [[ "$(context_of "$hook_out" 2>/dev/null)" == *"Aegis TDD mode: off."* ]]; then
    pass "invalid config tdd_mode falls back to off"
else
    fail "invalid config tdd_mode falls back to off"
fi

home="$(make_home explicit "activation_mode = 'explicit'")"
run_hook "$home" "" "$bash_bin" "$HOOK"
if [[ "$hook_out" == "{}" && -z "$hook_err" ]]; then
    pass "config explicit activation mode is honoured with an empty PATH"
else
    fail "config explicit activation mode is honoured with an empty PATH"
fi

# A plugin copy without the template still injects the hot path; only the
# global rules block is omitted.
bare="$tmp/bare-plugin"
mkdir -p "$bare/hooks" "$bare/skills/using-aegis"
cp "$HOOK" "$bare/hooks/session-start"
cp "$SKILL" "$bare/skills/using-aegis/SKILL.md"
home="$(make_home bare)"
hook_status=0
hook_out="$(env -i PATH="" HOME="$home" CLAUDE_PLUGIN_ROOT="$bare" "$bash_bin" "$bare/hooks/session-start" 2>"$tmp/stderr")" \
    || hook_status=$?
bare_ctx="$(context_of "$hook_out" 2>/dev/null || true)"
if (( hook_status == 0 )) && [[ ! -s "$tmp/stderr" && "$bare_ctx" == *"$hot_path_line"* \
    && "$bare_ctx" != *"Aegis Global Routing Prefix"* ]]; then
    pass "missing global rules template omits only that block"
else
    fail "missing global rules template omits only that block"
fi

# An existing but unreadable config is unavailable configuration: the hook
# keeps its defaults and still emits JSON instead of aborting under set -e.
home="$(make_home unreadable 'tdd_mode = "auto"')"
chmod 000 "$home/.config/aegis/config.toml"
if [[ -r "$home/.config/aegis/config.toml" ]]; then
    echo "  [SKIP] unreadable config: this user can still read a mode-000 file"
else
    run_hook "$home" "" "$bash_bin" "$HOOK"
    assert_injects "unreadable config falls back to defaults and still injects"
fi
chmod 600 "$home/.config/aegis/config.toml"

# A non-bash shell can carry a stale or bogus $BASH, e.g. the wrapper's own
# path when it is exec'ed directly. The wrapper must not re-exec that value
# (which loops) and must fall back to bash instead.
posix_sh="$(command -v sh || true)"
if [[ -n "$posix_sh" ]] && [[ -z "$(env -i "$posix_sh" -c 'echo "${BASH:-}"')" ]] \
    && command -v timeout >/dev/null 2>&1; then
    home="$(make_home bogus-bash)"
    run_hook "$home" "${PATH:-}" env BASH="$WRAPPER" timeout 10 "$posix_sh" "$WRAPPER" session-start
    assert_injects "run-hook.cmd ignores a \$BASH that is not a bash binary"
else
    echo "  [SKIP] bogus \$BASH: needs a non-bash sh and timeout"
fi

# Child-process count needs Linux strace (Git for Windows ships an unrelated
# strace.exe with different options).
if [[ "$(uname -s)" == Linux ]] && command -v strace >/dev/null 2>&1; then
    home="$(make_home forks 'activation_mode = "auto"\ntdd_mode = "auto"\n')"
    mkdir -p "$home/.config/aegis/skills"
    for label in "session-start" "run-hook.cmd session-start"; do
        # Keep each path one argument, so a checkout path with spaces works.
        if [[ "$label" == "session-start" ]]; then
            target=("$HOOK")
        else
            target=("$WRAPPER" session-start)
        fi
        env -i PATH="${PATH:-}" HOME="$home" CLAUDE_PLUGIN_ROOT="$REPO_ROOT" \
            strace -f -qq -e trace=fork,vfork,clone,clone3 -o "$tmp/forks.log" \
            "$bash_bin" "${target[@]}" > /dev/null
        forks="$(grep -c -E '(fork|clone3?)\(' "$tmp/forks.log" || true)"
        if [[ "$forks" -eq 0 ]]; then
            pass "$label starts no child processes"
        else
            fail "$label starts no child processes ($forks started)"
        fi
    done
else
    echo "  [SKIP] child-process count: needs Linux strace"
fi

if (( failures > 0 )); then
    echo
    echo "SessionStart hook check failed: $failures"
    exit 1
fi

echo
echo "SessionStart hook check passed."
