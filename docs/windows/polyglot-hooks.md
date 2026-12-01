# Cross-Platform Polyglot Hooks for Claude Code

Claude Code plugins need hooks that work on Windows, macOS, and Linux. Aegis
uses one generic polyglot dispatcher, `hooks/run-hook.cmd`, in front of
extensionless hook scripts.

> **Authoritative source:** `hooks/hooks.json`, `hooks/run-hook.cmd`, and
> `hooks/session-start` are the implementation. When this document and the
> code diverge, trust the code.

## The Problem

Claude Code runs hook commands through a shell:

- **macOS/Linux**: bash or sh
- **Windows with Git Bash installed**: Git Bash
- **Windows without Git Bash**: PowerShell (older versions used CMD.exe)

Neither Windows fallback shell can parse the hook command, which starts with a
quoted path: PowerShell treats the quoted path as a string expression and fails
on the next bareword, and CMD.exe's `/c` quoting rules strip the outer quotes
when the path contains a metacharacter such as `(`. Either way the bootstrap
silently never loads.

The hook therefore declares `"shell": "bash"`. Claude Code 2.1.81 and later
then dispatch it through Git Bash directly, and report an actionable missing
Git Bash error instead of a shell parser failure; older versions ignore the
key and behave as before.

The other constraints:

1. **Script execution**: CMD.exe cannot execute a bash script directly.
2. **`.sh` auto-prepend**: Claude Code on Windows prepends `bash` to any command
   containing `.sh`, which would bypass the dispatcher. Hook scripts are
   therefore extensionless (`session-start`, not `session-start.sh`).
3. **Hostile environment**: a SessionStart hook can start with a broken or empty
   `PATH` (anthropics/claude-code#43127), and every child process costs tens to
   hundreds of milliseconds under Git Bash. The hook runs on every startup,
   `/clear`, and compaction.

## File Structure

```
hooks/
├── hooks.json            # Claude Code hook contract
├── hooks-cursor.json     # Cursor variant (runs ./hooks/session-start directly)
├── run-hook.cmd          # Cross-platform polyglot dispatcher
├── session-start         # Hook logic: extensionless bash script
└── copilot-session-start.ps1  # Copilot PowerShell fallback
```

## `hooks/hooks.json`

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd\" session-start",
            "powershell": "& \"${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd\" session-start",
            "shell": "bash",
            "async": false
          }
        ]
      }
    ]
  }
}
```

The path is quoted because `${CLAUDE_PLUGIN_ROOT}` may contain spaces.

### The `powershell` key

Some hosts run hook commands through PowerShell regardless of `shell` and use
the `powershell` field instead of `command` when it is present (upstream
Superpowers reports this for GitHub Copilot CLI and VS Code Copilot on
Windows). The `&` call operator makes PowerShell run the quoted path instead of
treating it as a string. Claude Code ignores the key. Aegis's native Copilot
hook lives separately in `.github/hooks/session-start.json`.

## How `run-hook.cmd` Works

`run-hook.cmd` is valid in both CMD and bash: CMD treats the first block as
batch commands, while bash treats it as a no-op heredoc and continues after it.
Read the file itself before changing it; this section only summarises it.

### On Windows (CMD.exe)

1. The batch section validates the script name and resolves the hook directory
   from the dispatcher's own location.
2. It tries bash in this order:
   - `%LOCALAPPDATA%\Programs\Git\bin\bash.exe` (per-user Git for Windows)
   - `%ProgramFiles%\Git\bin\bash.exe` and `%ProgramFiles(x86)%\Git\bin\bash.exe`
   - `bash` hits from `where bash`, accepting only an absolute `bash.exe` outside
     the current directory and skipping the WSL launchers in `System32` and
     `WindowsApps`, so a repository cannot plant `bash.cmd` and run it at
     session start.
3. It runs the named extensionless script and exits with that script's code.
4. With no usable bash, it exits `0` silently: the plugin keeps working without
   SessionStart context injection.

### On Unix (bash/sh)

1. `: << 'CMDBLOCK'` opens a heredoc on a no-op command, consuming the batch
   block.
2. The script directory comes from `$0` by parameter expansion, with no
   `dirname` or subshell.
3. Under bash it `exec`s the hook with the running interpreter (`$BASH`), so an
   empty `PATH` still works; other shells fall back to `bash` on `PATH`.

### Key design decisions

| Decision | Why |
|----------|-----|
| Extensionless scripts | Prevents Claude Code's Windows `.sh` auto-prepend from bypassing the dispatcher |
| `"shell": "bash"` | Avoids the PowerShell and CMD.exe parse failures of the quoted command |
| No `-l` login shell, no `cygpath` | Hooks are self-contained; bash accepts the Windows path the dispatcher passes |
| Builtins only in the hook | Survives a broken `PATH` and avoids per-fork startup cost |
| Silent exit without bash | Missing Git for Windows must not break the plugin |

## Writing Cross-Platform Hook Scripts

### Do

- Use bash builtins only: parameter expansion, `[[ =~ ]]`, `read`, `printf`.
- Derive paths from `$0` and split on both `/` and `\`, because the CMD half
  passes a Windows path.
- Read files with `IFS= read -r -d '' var < file || true` instead of `$(cat …)`.
- Return values through variables instead of `$(function)`, which forks.
- Quote all variable expansions: `"$VAR"`.

### Avoid

- External commands such as `dirname`, `cat`, `sed`, `awk`, `tr`, or `tail`:
  they disappear with a broken `PATH` and each one starts a process.
- Command substitution `$(…)`, backticks, and pipes in the hook path.
- A `.sh` extension on hook scripts.

### Example: JSON escaping without a subshell

```bash
escape_for_json() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    json_escaped="$s"
}
```

## Verification

- `tests/e2e/session-start-hook-check.sh` runs the hook and the dispatcher with
  an empty `PATH`, checks config parsing, and on Linux with `strace` asserts
  that neither starts a child process.
- `tests/e2e/hook-launcher-resolution-check.sh` drives the Windows bash
  resolution, including a planted `bash.cmd`.
- `tests/e2e/claude-hook-permissions-check.sh` checks the `hooks.json` contract
  and the executable bits.

## Troubleshooting

### Hook does nothing on Windows

Check that Git for Windows is installed (system-wide or per-user) or that a
non-WSL `bash.exe` is on `PATH`; without one the dispatcher exits silently.
Also check that `hooks.json` names an extensionless script.

### Hook doesn't fire at all

Verify that the `matcher` matches the event your host emits. Claude Code uses
`startup|clear|compact`; Cursor uses `hooks-cursor.json`.

### Simulate the hook outside the host

```powershell
$env:CLAUDE_PLUGIN_ROOT = "C:\path\to\plugin"
cmd /c "C:\path\to\plugin\hooks\run-hook.cmd" session-start
```

## Related Issues

- [anthropics/claude-code#9758](https://github.com/anthropics/claude-code/issues/9758) - .sh scripts open in editor on Windows
- [anthropics/claude-code#3417](https://github.com/anthropics/claude-code/issues/3417) - Hooks don't work on Windows
- [anthropics/claude-code#6023](https://github.com/anthropics/claude-code/issues/6023) - CLAUDE_PROJECT_DIR not found
- [anthropics/claude-code#43127](https://github.com/anthropics/claude-code/issues/43127) - SessionStart hook can start with a broken PATH
