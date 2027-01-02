# Testing Aegis Skills

This document describes how to test Aegis skills, particularly the integration tests for complex skills like `subagent-driven-development`.

This page is an execution guide, not the authority source for current scope or release status.
For the current `Aegis Method Pack` authority order, release gate, and known limitations, read:

- `docs/current/README.md`
- `docs/current/AEGIS_METHOD_PACK_RELEASE_CHECKLIST.md`
- `docs/current/AEGIS_KNOWN_LIMITATIONS.md`

For the repository test surface split, read:

- `tests/README.md`

Tracked suites under `tests/` are the public quality verification surface unless
their README marks them as optional host integration checks. Development-only or
machine-specific test cases belong in `tests/local/`; that directory is ignored
by git except for its README and must not be used by public CI or release gates.

## Overview

Testing skills that involve subagents, workflows, and complex interactions requires running actual Claude Code sessions in headless mode and verifying their behavior through session transcripts.

## Test Structure

```
tests/
├── claude-code/
│   ├── test-helpers.sh                    # Shared test utilities
│   ├── test-subagent-driven-development-integration.sh
│   ├── analyze-token-usage.py             # Token analysis tool
│   └── run-skill-tests.sh                 # Test runner (if exists)
```

## Running Tests

### Integration Tests

Integration tests execute real Claude Code sessions with actual skills:

```bash
# Run the subagent-driven-development integration test
cd tests/claude-code
./test-subagent-driven-development-integration.sh
```

**Note:** Integration tests can take 10-30 minutes as they execute real implementation plans with multiple subagents.

### Wave 1 + Wave 2 Skill Smoke Tests With Codex

For the current lightweight `Aegis` Codex smoke matrix, the skill-triggering scripts also support Codex CLI:

```bash
AEGIS_TEST_CLI=codex bash tests/skill-triggering/run-test.sh brainstorming tests/skill-triggering/prompts/brainstorming.txt
AEGIS_TEST_CLI=codex bash tests/explicit-skill-requests/run-test.sh brainstorming tests/explicit-skill-requests/prompts/please-use-brainstorming.txt
AEGIS_TEST_CLI=codex bash tests/skill-triggering/run-test.sh verification-before-completion tests/skill-triggering/prompts/verification-before-completion.txt
AEGIS_TEST_CLI=codex bash tests/explicit-skill-requests/run-test.sh verification-before-completion tests/explicit-skill-requests/prompts/use-verification-before-completion.txt
AEGIS_TEST_CLI=codex bash tests/skill-triggering/run-test.sh writing-plans tests/skill-triggering/prompts/writing-plans.txt
AEGIS_TEST_CLI=codex bash tests/explicit-skill-requests/run-test.sh writing-plans tests/explicit-skill-requests/prompts/use-writing-plans.txt
AEGIS_TEST_CLI=codex bash tests/skill-triggering/run-test.sh requesting-code-review tests/skill-triggering/prompts/requesting-code-review.txt
AEGIS_TEST_CLI=codex bash tests/explicit-skill-requests/run-test.sh requesting-code-review tests/explicit-skill-requests/prompts/use-requesting-code-review.txt
AEGIS_TEST_CLI=codex bash tests/skill-triggering/run-test.sh ui-ux-governance tests/skill-triggering/prompts/ui-ux-governance.txt
AEGIS_TEST_CLI=codex bash tests/explicit-skill-requests/run-test.sh ui-ux-governance tests/explicit-skill-requests/prompts/use-ui-ux-governance.txt
```

Notes:

- On Windows + bash/WSL, the helper defaults to `cmd.exe /c codex.cmd` so the smoke test uses the working Windows Codex CLI instead of any broken Linux-side install.
- Codex smoke artifacts are written under repo-local `.tmp/aegis-tests/` so the Windows CLI can read the same files and working directories.
- Override the executable with `CODEX_CMD=/path/to/codex` if needed.
- The Codex smoke runner records `<skill>/SKILL.md` read-command markers in the
  CLI transcript. `PASS` alone does not prove a successful skill-body read;
  confirm the raw command result and emitted body before claiming loading.
- This is a minimal host-native smoke matrix for the currently approved Wave 1 + Wave 2 skills. It does not replace the deeper Claude transcript checks used elsewhere in this document.

### Codex TDD Route Smoke

The TDD route smoke checks the structured route decision rather than treating a
skill-load marker as proof that `auto` selected the correct discipline. Run it
from the release-candidate checkout:

```bash
AEGIS_TDD_ROUTE_REPETITIONS=3 bash tests/skill-triggering/run-tdd-route-tests.sh
```

It covers auto/high-risk, auto/tiny, off/high-risk, and off/explicit-strict
cases. Each case uses a temporary project `AGENTS.md` projection plus a
project-local copy of the current checkout's minimum relevant skills, and
prohibits implementation writes. This prevents a stale global install from
standing in for the release candidate. It is an environment-bound model smoke:
authentication, the Codex version, and the selected model must be reported with
the result. Static CI remains responsible for the portable policy and
projection contracts.

### Codex Multi-Turn Route Re-entry Smoke

The route re-entry smoke observes two session transitions without naming an
Aegis skill or announcing the transition in the user prompt:

- ordinary implementation discussion followed by an anomaly report
- debugging continuation after Codex records a real compaction boundary

Run it from the release-candidate checkout:

```bash
AEGIS_CODEX_REENTRY_REPETITIONS=3 bash tests/skill-triggering/run-codex-reentry-tests.sh
```

The runner uses persistent Codex sessions because `exec resume` and durable
compaction evidence require them. It verifies a `compacted` record after the
first root turn starts and before the second root turn starts in Codex's
session JSONL and requires an explicit task-specific route selection in the
current turn's first assistant message. Later or negated skill mentions do not
count, and both prompts prohibit repair writes. The runner prints the CLI
version, model, and per-case evidence. A route miss is observed negative
evidence and makes the command exit nonzero; a missing compaction record makes
that sample invalid. The final summary separates observed-positive,
observed-negative, and invalid-unobserved samples and completes every requested
repetition before returning nonzero for any negative or invalid result. Set
`CODEX_REENTRY_SESSION_HOME` when the CLI stores sessions outside `CODEX_HOME`
or the host's default home. When WSL launches the default Windows Codex CLI,
the helper resolves and converts the Windows profile automatically. This is an
environment-bound model smoke and is not part of portable static CI.

### OpenCode Compatibility Review Tests

For the current `Aegis` compatibility review, the OpenCode suite runs in two layers:

```bash
bash tests/opencode/run-tests.sh
bash tests/opencode/run-tests.sh --integration
```

Notes:

- The base suite validates plugin structure, bootstrap wiring, and isolated syntax checks without requiring a runnable OpenCode CLI.
- On Windows + bash/WSL, the helper can bridge to `cmd.exe /d /c opencode.cmd` so the suite uses the working Windows CLI instead of a broken Linux-side shim.
- The integration suite now has two environment gates:
  - CLI runnable probe: `opencode --version`
  - Runtime readiness probe: `opencode run --pure --model ${OPENCODE_TEST_MODEL:-opencode/big-pickle} --print-logs "hello"`
- If the binary exists on `PATH` but fails the version probe because the wrong platform package was installed, the integration suite skips with an explicit CLI blocker.
- If the CLI is runnable but the runtime probe fails because of model/provider/auth/credit issues, the integration suite also skips with an explicit environment blocker instead of reporting a plugin regression.
- The current OpenCode compatibility assertions are anchored to the native `skill` tool plus scope visibility:
  - global/personal skill visibility outside project context
  - project skill visibility inside project context
  - no duplicate-name override contract
- Treat a skipped integration run as a recorded compatibility blocker, not as evidence that the OpenCode runtime path passed.

### Antigravity CLI Closeout Tests

For the current Google-host closeout slice, the Antigravity suite runs in two
layers:

```bash
bash tests/antigravity/run-tests.sh
bash tests/antigravity/run-tests.sh --integration
```

Notes:

- The base suite validates the current Antigravity doc/contract surface and the
  host-scoped updater registration/readback shape without requiring a runnable
  `agy` CLI on the machine. It also registers a temporary direct-child
  exposure (`--sync-mode junction --discovery-shape direct-child`), then checks
  that every exposed skill directory resolves into the canonical `skills/`
  tree and that the register-time doctor readback reports
  `discoveryShapeStatus: current`.
- The integration suite is intentionally environment-bound and currently uses
  two gates:
  - CLI runnable probe: `agy --version`
  - CLI plugin surface probe: `agy plugin list`
- Fresh local evidence (`agy 1.4.0`, Windows, 2026-10-17) shows `agy plugin
  list --json` runs unauthenticated and the plugin lifecycle
  (install/list/disable/enable/uninstall) works from a local plugin directory;
  a staged plugin is a full directory copy under
  `~/.gemini/config/plugins/<plugin-name>/`. Live Aegis skill loading, task
  routing, and session refresh remain pending verification. The local Windows
  session was blocked by Antigravity's account eligibility check, an
  environment-bound condition rather than an Aegis regression. The integration
  probe checks CLI/plugin availability and doctor state; it does not execute a
  model turn or prove those live behaviors.
- If `agy` is not on `PATH`, the suite skips with an explicit CLI blocker.
- If the CLI exists but the plugin surface cannot be exercised because of local
  auth/runtime/profile conditions, the suite skips with an explicit environment
  blocker instead of reporting an Aegis regression.
- If the CLI is runnable but no longer exposes the documented plugin surface,
  the integration suite should fail as a host-contract regression.
- Use `ANTIGRAVITY_CMD=/path/to/agy` when the executable is not directly on
  `PATH`.
- The current suite is CLI-first only. `Antigravity IDE` and `Antigravity App`
  remain structural target surfaces until they have their own fresh host smoke
  slice.

### Kimi Code Automatic-Routing Tests

The Kimi suite separates portable contract checks from credentialed model
routing:

```bash
bash tests/kimi-code/run-tests.sh
bash tests/kimi-code/run-tests.sh --integration
bash tests/kimi-code/run-live-smoke.sh
```

The base lane validates Kimi-safe skill metadata, the plugin manifest,
session-start wiring, doctor profiles, duplicate-exposure rejection, and the
public host boundary without requiring Kimi Code. The integration lane requires
an installed Kimi CLI and exactly one enabled Aegis plugin, then verifies the
managed plugin root through `aegis-doctor.py --host-profile kimi-code-auto`.

The live lane runs five non-mutating prompts through `kimi -p` with
`--output-format stream-json`, checks positive and negative Skill-tool routing,
and covers a resumed session. Missing CLI, login, provider credentials, or
third-party trust confirmation is environment-bound evidence, not a passing
live-host verdict.

### Grok Build Structural Host Tests

The Grok Build boundary check validates the native skill root, updater
defaults, config example, duplicate-exposure guard, public compatibility
wording, and release-surface links without changing the current user's Grok
profile:

```bash
bash tests/e2e/grok-build-host-boundary-check.sh
python tests/helpers/test_aegis_update.py -k grok
```

For an environment-bound discovery readback on a machine with Grok Build:

```bash
grok --version
grok inspect --json
```

`grok inspect --json` proves what the current Grok profile can enumerate. It
does not by itself prove a clean install, live skill triggering, or
release-level host closeout. Check that every Aegis skill name has one
canonical source; native Grok skills, `[skills] paths`, shared Agent Skills,
and Claude-compatible plugins can otherwise expose duplicate Aegis copies.

### DeepSeek Harness Bundle Host Tests

The deterministic DeepSeek Harness suite validates the official host identity,
root `dsh.bundle.patch` declaration, thin Cordis adapter, package-owned skill
root, native runtime-context registration, subagent and explicit-mode exclusions,
explicit direct-child
compatibility path, duplicate-exposure guard, developer-preview boundary, and
public release links without changing the current user's DSH profile:

```bash
bash tests/deepseek-harness/run-tests.sh
python tests/helpers/test_aegis_update.py -k deepseek_harness
```

The scoped npm artifact regression packs real canonical files, checks the
tarball allowlist and unchanged skill contents, resolves the scoped DSH entry,
and runs the installed doctor with an isolated config:

```bash
python tests/helpers/test_npm_distribution.py
python scripts/build-npm-package.py --name @your-scope/aegis --output .tmp/npm-release
```

The package name in this example is a placeholder for a confirmed owner-controlled
scope. The builder requires Git and npm, reads tracked working-tree files, and
never publishes. Commit/review the release source before preparing a publishable
artifact. Existing tarballs are never overwritten. Its output records the exact
tarball, version and integrity; review `npm publish <tarball> --dry-run --json`
before publishing that same tarball with `npm publish <tarball> --access public`.
Keep credentials out of the repository. Publication requires the owner's npm
login or configured trusted publishing and does not establish marketplace listing.

For channel acceptance, install the tarball into an isolated Web profile,
verify the scoped dependency and exactly one `aegis-method-pack` row, load native
skills, then remove the scoped package. After actual publication, repeat using
the exact registry name/version and test update from the prior supported version.
For Git-to-npm migration, remove the old Git dependency through that profile's
manager before installing the scoped package; do not load both copies. Desktop
requires the application's own manager and separate source/version/skill readback.
No local packing test substitutes for these environment-bound checks.

For real loop transport and scheduling checks with a scripted adapter, create
an isolated host dependency directory (not the user's active profile):

```bash
npm install --prefix /tmp/aegis-dsh-test --ignore-scripts --no-audit --no-fund \
  @deepseek-ai/dsh-agent-loop@0.2.2-rc.3 \
  @deepseek-ai/dsh-tool-executor-native@0.2.2-rc.3 \
  @deepseek-ai/dsh-tool-testkit@0.2.2-rc.3
node tests/deepseek-harness/test-runtime-context.mjs /tmp/aegis-dsh-test/package.json
```

Use an equivalent temporary directory on Windows. These tests cover text-only
request counts, context deduplication/replacement, retry, cancellation, tool
continuation, unload/reload, explicit activation, subagents and host suppression.
They execute the published host loop without a network model; they do not prove
live routing, Desktop composition, or macOS behavior. Installation requires npm
registry access; missing host packages are an environment-bound check, not a pass.

The opt-in integration lane requires local `dsh` and `pnpm`. It creates an
isolated temporary `DSH_HOME`, installs the current checkout into a Web profile,
checks dependency/bundle reconciliation and dump-config composition, then
removes the bundle:

```bash
bash tests/deepseek-harness/run-tests.sh --integration
bash tests/deepseek-harness/run-tests.sh --integration --artifact <tarball>
```

The artifact variant checks native profile install/composition/removal of the
packed scoped identity; it does not make a model request or prove native skill
tool execution. Run those checks separately before claiming channel acceptance.

To exercise a published host's native filesystem provider against the installed
package, without model access:

```bash
node tests/deepseek-harness/test-installed-skills.mjs <host-package.json> <installed-package-root>
```

This checks complete catalog discovery and every installed skill body. It does
not prove full application bootstrap, model tool selection, or Desktop behavior.

For an npm-installed DSH host exposing the compatibility checker, also run
the version-admission regression against that host's actual app-boot module:

```bash
node tests/deepseek-harness/test-peer-compatibility.mjs <dsh-app-boot-root>/lib/index.js
```

It reproduces the old manifest's rejection on `0.2.0-rc.1`, checks the minimum
version floor and current prereleases, and exercises synthetic future versions
without claiming those versions have been run. It does not bypass DSH's
checker or require a version exemption.

These checks prove method-pack bundle installation, version admission, and
deterministic context-registration wiring only. Dump-config and `--help` do not
establish successful runtime plugin loading. A fresh Standard-mode session must
still prove catalog discovery, native task-specific `skill` loading,
representative routing versus `Route: fast-path`, false-positive behavior,
session refresh, and update behavior before DeepSeek Harness receives a
release-level host verdict.

### Workspace Helper ADR Lifecycle Tests

The workspace helper ADR lifecycle is covered by the existing target-project
e2e suite:

```bash
bash tests/e2e/aegis-workspace-check.sh
```

Notes:

- The suite verifies `aegis-workspace.py new-adr`, `amend-adr`, and
  `supersede-adr` against a temporary target project root.
- It checks ADR numbering, supersession markers, `INDEX.md` coverage, and
  structural `check --root` validation.
- It also preserves the repository boundary that the Aegis method-pack
  checkout itself must not ship a live `docs/aegis/` workspace.

### E2E Verification

Layer 1 includes isolated behavioral checks for copied-skill ownership and the
polluter diagnostic, plus execution of the TypeScript debugging examples.
The examples require Node.js 22.13+ for native TypeScript stripping; no npm
dependencies or model credentials are needed for these checks. Run them alone:

```bash
python tests/helpers/test_aegis_copy.py
python tests/helpers/test_find_polluter.py
node --test tests/systematic-debugging/test-examples.mjs
```

The `tests/e2e/` suite is run with:

```bash
bash tests/e2e/layer1-fast-check.sh --skip-host-smoke
bash tests/e2e/run-all.sh --bootstrap
bash tests/e2e/layer1-fast-check.sh
bash tests/e2e/layer2-behavior-check.sh
bash tests/e2e/run-all.sh --full --host-profile fast
```

Notes:

- `run-all.sh --bootstrap` (the default) runs Layer 1 without host smoke plus the governance completion contract, and reports Layers 2 and 3 as skipped.
- `layer1-fast-check.sh` runs the deterministic policy, boundary, artifact-schema, and host-structure checks; its default `fast` host profile adds representative Codex natural + explicit smoke, the OpenCode base suite, plugin sync regression, and the Codex benchmark isolation audit.
- The agentic benchmark, outcome-scoring and isolation-audit checks print an explicit `[SKIP]` line when POSIX, bubblewrap or (for the audit) the Codex CLI is missing, and Layer 1 repeats it under the passing check instead of reporting a silent pass. The Codex host smoke in the `fast` and `matrix` profiles needs the Codex CLI and fails without it; use `--host-profile none` where Codex is unavailable.
- `layer2-behavior-check.sh` runs fixture-backed transcript analysis, scenario contract matching, and with/without Aegis comparison.
- `layer3-scenario-check.sh` runs fixture-backed scenario orchestration plus cross-host consistency comparison.
- `run-all.sh --full --host-profile fast` is the aggregate closeout command; CI runs `run-all.sh --full --host-profile none` on Linux with bubblewrap installed.
- `goal-framing-check.sh` is part of Layer 1 and guards the opt-in goal entry,
  optional `TaskIntentDraft` goal fields, `SubagentContextPacket` shape, and
  no-file default policy.
- Full host smoke beyond the representative profile remains owned by the existing Codex / OpenCode suites.

### Controlled Replay And Live Capture

Controlled replay keeps benchmark samples off local user projects:

```bash
bash tests/e2e/controlled-replay-check.sh
```

This copies seeded fixture projects into repo-local `.tmp/` workspaces,
analyzes captured transcripts, and checks with/without Aegis contrast.

Live replay capture is opt-in and environment-bound:

```bash
bash tests/e2e/live-replay-capture.sh --sample change-necessity-before-edit --dry-run
AEGIS_LIVE_REPLAY=1 AEGIS_TEST_CLI=codex bash tests/e2e/live-replay-capture.sh --sample change-necessity-before-edit
```

The dry run only prepares the temporary workspace. The live run invokes the
selected host, captures the raw log, normalizes it for
`tests/e2e/analyze-transcript.sh`, and writes the summary under `.tmp/`.

The live capture path currently captures one `aegis-auto` arm at a time. It
does not create a trustworthy no-Aegis baseline automatically; that requires
explicit isolated host configuration and plugin discovery boundaries.

### Requirements

- Must run from the **aegis plugin directory** (not from temp directories)
- Claude Code must be installed and available as `claude` command
- Local dev marketplace must be enabled: `"aegis@aegis-dev": true` in `~/.claude/settings.json`

## Integration Test: subagent-driven-development

### What It Tests

The integration test asks the agent to follow these `subagent-driven-development`
rules. It checks the outcome and that subagents were used; it does not check the
individual rules automatically:

1. **Plan Loading**: Reads the plan at the beginning and again at closeout
2. **Full Task Text**: Provides complete task descriptions to subagents (doesn't make them read files)
3. **Self-Review**: Ensures subagents perform self-review before reporting
4. **Review Timing**: Dispatches one review of the whole change after all tasks
5. **Findings**: Fixes Critical and Important findings
6. **Independent Verification**: The reviewer reads code independently, doesn't trust implementer reports

### How It Works

1. **Setup**: Creates a temporary Node.js project with a minimal implementation plan
2. **Execution**: Runs Claude Code in headless mode with the skill
3. **Verification**: Parses the session transcript (`.jsonl` file) to verify:
   - Skill tool was invoked
   - Subagents were dispatched (Task tool)
   - TodoWrite was used for tracking
   - Implementation files were created
   - Tests pass
   - Git commits show proper workflow
4. **Token Analysis**: Shows token usage breakdown by subagent

### Test Output

```
========================================
 Integration Test: subagent-driven-development
========================================

Test project: /tmp/tmp.xyz123

=== Verification Tests ===

Test 1: Skill tool invoked...
  [PASS] subagent-driven-development skill was invoked

Test 2: Subagents dispatched...
  [PASS] 7 subagents dispatched

Test 3: Task tracking...
  [PASS] TodoWrite used 5 time(s)

Test 6: Implementation verification...
  [PASS] src/math.js created
  [PASS] add function exists
  [PASS] multiply function exists
  [PASS] test/math.test.js created
  [PASS] Tests pass

Test 7: Git commit history...
  [PASS] Multiple commits created (3 total)

Test 8: No extra features added...
  [PASS] No extra features added

=========================================
 Token Usage Analysis
=========================================

Usage Breakdown:
----------------------------------------------------------------------------------------------------
Agent           Description                          Msgs      Input     Output      Cache     Cost
----------------------------------------------------------------------------------------------------
main            Main session (coordinator)             34         27      3,996  1,213,703 $   4.09
3380c209        implementing Task 1: Create Add Function     1          2        787     24,989 $   0.09
34b00fde        implementing Task 2: Create Multiply Function     1          4        644     25,114 $   0.09
3801a732        reviewing whether an implementation matches...   1          5        703     25,742 $   0.09
4c142934        doing a final code review...                    1          6        854     25,319 $   0.09
5f017a42        a code reviewer. Review Task 2...               1          6        504     22,949 $   0.08
a6b7fbe4        a code reviewer. Review Task 1...               1          6        515     22,534 $   0.08
f15837c0        reviewing whether an implementation matches...   1          6        416     22,485 $   0.07
----------------------------------------------------------------------------------------------------

TOTALS:
  Total messages:         41
  Input tokens:           62
  Output tokens:          8,419
  Cache creation tokens:  132,742
  Cache read tokens:      1,382,835

  Total input (incl cache): 1,515,639
  Total tokens:             1,524,058

  Estimated cost: $4.67
  (at $3/$15 per M tokens for input/output)

========================================
 Test Summary
========================================

STATUS: PASSED
```

## Token Analysis Tool

### Usage

Analyze token usage from any Claude Code session:

```bash
python3 tests/claude-code/analyze-token-usage.py ~/.claude/projects/<project-dir>/<session-id>.jsonl
```

### Finding Session Files

Session transcripts are stored in `~/.claude/projects/` with the working directory path encoded:

```bash
# Example for /Users/jesse/Documents/GitHub/aegis/aegis
SESSION_DIR="$HOME/.claude/projects/-Users-jesse-Documents-GitHub-aegis-aegis"

# Find recent sessions
ls -lt "$SESSION_DIR"/*.jsonl | head -5
```

Transcript lookup is an explicit testing operation, not a default Aegis runtime
behavior. Keep every transcript search bounded by project directory, timestamp,
filename, or result limit. Do not run broad searches over `~/.claude/projects`,
`.codex/sessions`, `history.jsonl`, or large log directories unless the test is
specifically about transcript discovery or token analysis.

### What It Shows

- **Main session usage**: Token usage by the coordinator (you or main Claude instance)
- **Per-subagent breakdown**: Each Task invocation with:
  - Agent ID
  - Description (extracted from prompt)
  - Message count
  - Input/output tokens
  - Cache usage
  - Estimated cost
- **Totals**: Overall token usage and cost estimate

### Understanding the Output

- **High cache reads**: Good - means prompt caching is working
- **High input tokens on main**: Expected - coordinator has full context
- **Similar costs per subagent**: Expected - each gets similar task complexity
- **Cost per task**: Typical range is $0.05-$0.15 per subagent depending on task

## Troubleshooting

### Skills Not Loading

**Problem**: Skill not found when running headless tests

**Solutions**:
1. Ensure you're running FROM the aegis directory: `cd /path/to/aegis && tests/...`
2. Check `~/.claude/settings.json` has `"aegis@aegis-dev": true` in `enabledPlugins`
3. Verify skill exists in `skills/` directory

### Permission Errors

**Problem**: Claude blocked from writing files or accessing directories

**Solutions**:
1. Use `--permission-mode bypassPermissions` flag
2. Use `--add-dir /path/to/temp/dir` to grant access to test directories
3. Check file permissions on test directories

### Test Timeouts

**Problem**: Test takes too long and times out

**Solutions**:
1. Increase timeout: `timeout 1800 claude ...` (30 minutes)
2. Check for infinite loops in skill logic
3. Review subagent task complexity

### Session File Not Found

**Problem**: Can't find session transcript after test run

**Solutions**:
1. Check the correct project directory in `~/.claude/projects/`
2. Use a bounded search such as `find "$SESSION_DIR" -name "*.jsonl" -mmin -60 | head -5`
3. Verify test actually ran (check for errors in test output)

## Writing New Integration Tests

### Template

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/test-helpers.sh"

# Create test project
TEST_PROJECT=$(create_test_project)
trap "cleanup_test_project $TEST_PROJECT" EXIT

# Set up test files...
cd "$TEST_PROJECT"

# Run Claude with skill
PROMPT="Your test prompt here"
cd "$SCRIPT_DIR/../.." && timeout 1800 claude -p "$PROMPT" \
  --allowed-tools=all \
  --add-dir "$TEST_PROJECT" \
  --permission-mode bypassPermissions \
  2>&1 | tee output.txt

# Find and analyze session
WORKING_DIR_ESCAPED=$(echo "$SCRIPT_DIR/../.." | sed 's/\\//-/g' | sed 's/^-//')
SESSION_DIR="$HOME/.claude/projects/$WORKING_DIR_ESCAPED"
SESSION_FILE=$(find "$SESSION_DIR" -name "*.jsonl" -type f -mmin -60 | sort -r | head -1)

# Verify behavior by parsing session transcript
if grep -q '"name":"Skill".*"skill":"your-skill-name"' "$SESSION_FILE"; then
    echo "[PASS] Skill was invoked"
fi

# Show token analysis
python3 "$SCRIPT_DIR/analyze-token-usage.py" "$SESSION_FILE"
```

### Best Practices

1. **Always cleanup**: Use trap to cleanup temp directories
2. **Parse transcripts**: Don't grep user-facing output - parse the `.jsonl` session file
3. **Grant permissions**: Use `--permission-mode bypassPermissions` and `--add-dir`
4. **Run from plugin dir**: Skills only load when running from the aegis directory
5. **Show token usage**: Always include token analysis for cost visibility
6. **Test real behavior**: Verify actual files created, tests passing, commits made

## Session Transcript Format

Session transcripts are JSONL (JSON Lines) files where each line is a JSON object representing a message or tool result.

### Key Fields

```json
{
  "type": "assistant",
  "message": {
    "content": [...],
    "usage": {
      "input_tokens": 27,
      "output_tokens": 3996,
      "cache_read_input_tokens": 1213703
    }
  }
}
```

### Tool Results

```json
{
  "type": "user",
  "toolUseResult": {
    "agentId": "3380c209",
    "usage": {
      "input_tokens": 2,
      "output_tokens": 787,
      "cache_read_input_tokens": 24989
    },
    "prompt": "You are implementing Task 1...",
    "content": [{"type": "text", "text": "..."}]
  }
}
```

The `agentId` field links to subagent sessions, and the `usage` field contains token usage for that specific subagent invocation.
