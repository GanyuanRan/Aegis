#!/usr/bin/env bash
# Test: Plugin Loading
# Verifies that the aegis plugin loads correctly in OpenCode
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Test: Plugin Loading ==="

# Source setup to create isolated environment
source "$SCRIPT_DIR/setup.sh"

# Trap to cleanup on exit
trap cleanup_test_env EXIT

plugin_link="$OPENCODE_CONFIG_DIR/plugins/aegis.js"

# Test 1: Verify plugin file exists and is registered
echo "Test 1: Checking plugin registration..."
if [ -L "$plugin_link" ]; then
    echo "  [PASS] Plugin symlink exists"
elif [ -f "$plugin_link" ]; then
    echo "  [PASS] Plugin file exists"
else
    echo "  [FAIL] Plugin registration not found at $plugin_link"
    exit 1
fi

# Verify registered plugin payload exists
if [ -f "$plugin_link" ]; then
    echo "  [PASS] Registered plugin payload exists"
else
    echo "  [FAIL] Registered plugin payload does not exist"
    exit 1
fi

# Test 2: Verify skills directory is populated
echo "Test 2: Checking skills directory..."
skill_count=$(find "$AEGIS_SKILLS_DIR" -name "SKILL.md" | wc -l)
if [ "$skill_count" -gt 0 ]; then
    echo "  [PASS] Found $skill_count skills"
else
    echo "  [FAIL] No skills found in $AEGIS_SKILLS_DIR"
    exit 1
fi

# Test 3: Check using-aegis skill exists (critical for bootstrap)
echo "Test 3: Checking using-aegis skill (required for bootstrap)..."
if [ -f "$AEGIS_SKILLS_DIR/using-aegis/SKILL.md" ]; then
    echo "  [PASS] using-aegis skill exists"
else
    echo "  [FAIL] using-aegis skill not found (required for bootstrap)"
    exit 1
fi

# Test 4: Verify plugin JavaScript syntax (basic check)
echo "Test 4: Checking plugin JavaScript syntax..."
if node --check "$AEGIS_PLUGIN_FILE" 2>/dev/null; then
    echo "  [PASS] Plugin JavaScript syntax is valid"
else
    echo "  [FAIL] Plugin has JavaScript syntax errors"
    exit 1
fi

# Test 4b: OpenCode's legacy plugin loader calls every export as a plugin with
# the plugin input: a non-function export stops registration, and a helper
# function throws or returns no hooks object. Export only the plugin.
echo "Test 4b: Checking the plugin module exports only AegisPlugin..."
if node --input-type=module <<'EOF'
import { pathToFileURL } from 'url';

const module = await import(pathToFileURL(process.env.AEGIS_PLUGIN_FILE).href);
const names = Object.keys(module);
if (names.length !== 1 || names[0] !== 'AegisPlugin' || typeof module.AegisPlugin !== 'function') {
    console.error(`  exports: ${names.join(', ')}`);
    process.exit(1);
}
EOF
then
    echo "  [PASS] The plugin module exports only AegisPlugin"
else
    echo "  [FAIL] Plugin module exports something besides AegisPlugin (OpenCode would call it as a plugin)"
    exit 1
fi

# Test 5: Verify bootstrap text does not reference a hardcoded skills path
echo "Test 5: Checking bootstrap does not advertise a wrong skills path..."
if grep -q 'configDir}/skills/aegis/' "$AEGIS_PLUGIN_FILE"; then
    echo "  [FAIL] Plugin still references old configDir skills path"
    exit 1
else
    echo "  [PASS] Plugin does not advertise a misleading skills path"
fi

# Test 6: Verify personal test skill was created
echo "Test 6: Checking test fixtures..."
if [ -f "$OPENCODE_PERSONAL_SKILLS_DIR/personal-test/SKILL.md" ]; then
    echo "  [PASS] Personal test skill fixture created"
else
    echo "  [FAIL] Personal test skill fixture not found"
    exit 1
fi

# Test 7: Verify configured canonical method-pack root is preferred
echo "Test 7: Checking canonical method-pack root preference..."
canonical_root="$TEST_HOME/canonical-aegis"
mkdir -p "$canonical_root"
cp -r "$REPO_ROOT/skills" "$canonical_root/"
mkdir -p "$TEST_HOME/.config/aegis"
cat > "$TEST_HOME/.config/aegis/config.toml" <<EOF
activation_mode = "auto"
tdd_mode = "auto"
method_pack_root = "$canonical_root"
workspace_helper = "$canonical_root/scripts/aegis-workspace.py"
EOF

mkdir -p "$canonical_root/skills/using-aegis"
printf '\nCANONICAL_ROOT_MARKER_24680\n' >> "$canonical_root/skills/using-aegis/SKILL.md"

mirror_dir="$OPENCODE_CONFIG_DIR/skills"
rm -rf "$mirror_dir"

node --input-type=module <<'EOF'
import path from 'path';
import { pathToFileURL } from 'url';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const module = await import(pathToFileURL(pluginPath).href);
await module.AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
EOF

if grep -q 'CANONICAL_ROOT_MARKER_24680' "$mirror_dir/using-aegis/SKILL.md"; then
    echo "  [PASS] Plugin mirrors from configured canonical method-pack root"
else
    echo "  [FAIL] Plugin did not prefer configured canonical method-pack root"
    exit 1
fi

# A copied mirror must refresh when only a supporting file changes.
node --input-type=module <<'EOF'
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const source = path.join(process.env.TEST_HOME, 'canonical-aegis', 'skills', 'using-aegis');
const mirrorRoot = path.join(process.env.OPENCODE_CONFIG_DIR, 'skills');
const target = path.join(mirrorRoot, 'using-aegis');
const supportFile = 'copy-mode-freshness.txt';
fs.writeFileSync(path.join(source, supportFile), 'before\n');
fs.rmSync(mirrorRoot, { recursive: true, force: true });
const originalSymlink = fs.symlinkSync;
fs.symlinkSync = () => { throw new Error('copy mode test'); };
try {
  const { AegisPlugin } = await import(pathToFileURL(pluginPath).href);
  const load = () => AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
  await load();
  if (fs.lstatSync(target).isSymbolicLink() || fs.readFileSync(path.join(target, supportFile), 'utf8') !== 'before\n') {
    throw new Error('copy mirror was not created');
  }
  fs.writeFileSync(path.join(source, supportFile), 'after\n');
  await load();
  if (fs.readFileSync(path.join(target, supportFile), 'utf8') !== 'after\n') {
    throw new Error('copy mirror kept a stale support file');
  }
  console.log('  [PASS] Copy-mode mirror refreshes support-file-only changes');
} finally {
  fs.symlinkSync = originalSymlink;
}
EOF

# Test 8: Verify bootstrap contains the routing contract
echo "Test 8: Checking bootstrap routing contract..."
if grep -q 'ROUTING CONTRACT' "$AEGIS_PLUGIN_FILE" \
    && grep -q 'Route: fast-path' "$AEGIS_PLUGIN_FILE"; then
    echo "  [PASS] Bootstrap declares a routing contract with fast-path escape"
else
    echo "  [FAIL] Bootstrap routing contract markers missing"
    exit 1
fi

# Test 9: Verify routing guard hooks are present
echo "Test 9: Checking routing guard hooks..."
if grep -q 'tool.execute.after' "$AEGIS_PLUGIN_FILE" \
    && grep -q 'AEGIS_ROUTING_GUARD' "$AEGIS_PLUGIN_FILE" \
    && grep -q 'sawSkillCall' "$AEGIS_PLUGIN_FILE"; then
    echo "  [PASS] Routing guard hooks and marker are present"
else
    echo "  [FAIL] Routing guard implementation missing"
    exit 1
fi

# Test 10: Verify routing guard behavior (functional)
echo "Test 10: Checking routing guard behavior..."
aegis_config_file="$TEST_HOME/.config/aegis/config.toml"
saved_config=""
if [ -f "$aegis_config_file" ]; then
    saved_config=$(cat "$aegis_config_file")
fi
cat > "$aegis_config_file" <<EOF
activation_mode = "auto"
EOF

node --input-type=module <<'EOF'
import path from 'path';
import { pathToFileURL } from 'url';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const module = await import(pathToFileURL(pluginPath).href);
const hooks = await module.AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
const after = hooks['tool.execute.after'];
const before = hooks['tool.execute.before'];

// Throw instead of exiting so `finally` blocks restore shared state; an
// uncaught rejection still exits non-zero.
const check = (name, condition) => {
    if (!condition) {
        console.error(`  [FAIL] ${name}`);
        throw new Error(name);
    }
    console.log(`  [PASS] ${name}`);
};

// s1: first non-readonly call without skill load must be flagged
let out = { title: '', output: 'ok' };
await after({ tool: 'bash', sessionID: 's1', callID: 'c1', args: {} }, out);
check('guard flags first non-readonly call', out.output.includes('AEGIS_ROUTING_GUARD'));

// s1: second non-readonly call must not be flagged again
out = { title: '', output: 'ok2' };
await after({ tool: 'edit', sessionID: 's1', callID: 'c2', args: {} }, out);
check('guard fires once per session', !out.output.includes('AEGIS_ROUTING_GUARD'));

// s2: skill load before work suppresses the guard
out = { title: '', output: 'ok' };
await before({ tool: 'skill', sessionID: 's2', callID: 'c0' }, {});
await after({ tool: 'bash', sessionID: 's2', callID: 'c1', args: {} }, out);
check('skill load suppresses guard', !out.output.includes('AEGIS_ROUTING_GUARD'));

// s3: readonly tools never trigger the guard
out = { title: '', output: 'ok' };
await after({ tool: 'read', sessionID: 's3', callID: 'c1', args: {} }, out);
check('readonly tools are exempt', !out.output.includes('AEGIS_ROUTING_GUARD'));
out = { title: '', output: 'ok' };
await after({ tool: 'bash', sessionID: 's3', callID: 'c2', args: {} }, out);
check('guard still flags later work', out.output.includes('AEGIS_ROUTING_GUARD'));

// Bootstrap injection: dedupe on Aegis's own bootstrap part, never on user text.
const transform = hooks['experimental.chat.messages.transform'];
const userMessage = (text) => ({ info: { role: 'user' }, parts: [{ id: 'p1', type: 'text', text }] });
const isBootstrap = (part) => part.type === 'text' && part.text.startsWith('<EXTREMELY_IMPORTANT>\nYou have Aegis.');
let msgs = { messages: [userMessage('hello')] };
await transform({}, msgs);
check('bootstrap injected into first user message', msgs.messages[0].parts.length === 2 && isBootstrap(msgs.messages[0].parts[0]));
await transform({}, msgs);
check('bootstrap injected only once', msgs.messages[0].parts.filter(isBootstrap).length === 1);
msgs = { messages: [userMessage('is there an EXTREMELY_IMPORTANT block in your context?')] };
await transform({}, msgs);
check('user text mentioning the tag name does not suppress bootstrap', msgs.messages[0].parts.length === 2 && isBootstrap(msgs.messages[0].parts[0]));

// Prompt-cache stability: OpenCode rebuilds messages from storage on every
// request, so the transform injects again each time. The injected bytes must
// stay the same for a session even when the update self-check sets
// updatePending mid-session; a new session picks up the reminder.
const fs = await import('node:fs');
const statePath = path.join(process.env.OPENCODE_CONFIG_DIR, '.aegis-plugin-state.json');
const savedState = fs.existsSync(statePath) ? fs.readFileSync(statePath, 'utf8') : null;
const sessionMessage = (sessionID) => ({ info: { id: `m-${sessionID}`, sessionID, role: 'user' }, parts: [{ id: 'p1', type: 'text', text: 'hello' }] });
const injectFor = async (sessionID) => {
    const request = { messages: [sessionMessage(sessionID)] };
    await transform({}, request);
    return request.messages[0].parts[0].text;
};
try {
    fs.rmSync(statePath, { force: true });
    const firstRequest = await injectFor('cache-s1');
    fs.writeFileSync(statePath, JSON.stringify({ updatePending: true }, null, 2));
    const laterRequest = await injectFor('cache-s1');
    check('bootstrap bytes stay identical within a session after updatePending flips', firstRequest === laterRequest);
    const otherSession = await injectFor('cache-s2');
    check('a new session picks up the pending update reminder', otherSession !== firstRequest && otherSession.includes('**Aegis update:**') && !firstRequest.includes('**Aegis update:**'));
    check('tool mapping makes todowrite conditional', firstRequest.includes('`todowrite` when your tool list has it'));
    check('tool mapping names the edit/write fallback for apply_patch', firstRequest.includes('when `apply_patch` is not in your tool list, edit files with `edit` or `write`'));
    // Capacity boundary: many later sessions must not evict an older session's snapshot.
    for (let i = 0; i < 600; i += 1) await injectFor(`cache-fill-${i}`);
    check('an older session keeps its bootstrap after 600 more sessions', (await injectFor('cache-s1')) === firstRequest);
} finally {
    if (savedState === null) fs.rmSync(statePath, { force: true });
    else fs.writeFileSync(statePath, savedState);
}
EOF
if [ $? -ne 0 ]; then
    exit 1
fi

# Test 10b: explicit mode disables the guard
cat > "$aegis_config_file" <<EOF
activation_mode = "explicit"
EOF

node --input-type=module <<'EOF'
import path from 'path';
import { pathToFileURL } from 'url';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const module = await import(pathToFileURL(pluginPath).href);
const hooks = await module.AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
const after = hooks['tool.execute.after'];

const out = { title: '', output: 'ok' };
await after({ tool: 'bash', sessionID: 's4', callID: 'c1', args: {} }, out);
if (out.output.includes('AEGIS_ROUTING_GUARD')) {
    console.error('  [FAIL] explicit mode must disable the routing guard');
    process.exit(1);
}
console.log('  [PASS] explicit mode disables the routing guard');
EOF
if [ $? -ne 0 ]; then
    exit 1
fi

# Test 10c: the hot path is read at startup, so a cache reset that removes the
# skills before the first request changes neither presence nor bytes.
echo "Test 10c: Checking bootstrap survives skills disappearing after startup..."
cat > "$aegis_config_file" <<EOF
activation_mode = "auto"
method_pack_root = "$canonical_root"
EOF

node --input-type=module <<'EOF'
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const skill = path.join(process.env.TEST_HOME, 'canonical-aegis', 'skills', 'using-aegis');
const moved = `${skill}.moved`;
const { AegisPlugin } = await import(pathToFileURL(pluginPath).href);
const hooks = await AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
const inject = async (sessionID) => {
    const request = { messages: [{ info: { id: `m-${sessionID}`, sessionID, role: 'user' }, parts: [{ id: 'p1', type: 'text', text: 'hello' }] }] };
    await hooks['experimental.chat.messages.transform']({}, request);
    return request.messages[0].parts[0].text;
};
fs.renameSync(skill, moved);
try {
    const first = await inject('gone-s1');
    fs.renameSync(moved, skill);
    const later = await inject('gone-s1');
    if (!first.includes('CANONICAL_ROOT_MARKER_24680') || first !== later) {
        console.error('  [FAIL] bootstrap missing or changed after the skills disappeared');
        process.exit(1);
    }
    console.log('  [PASS] Bootstrap read at startup stays present and identical');

    // Missing or empty at startup: no bootstrap yet, then recovery without a reload.
    const skillFile = path.join(skill, 'SKILL.md');
    const content = fs.readFileSync(skillFile, 'utf8');
    const faults = {
        missing: [() => fs.renameSync(skill, moved), () => fs.renameSync(moved, skill)],
        empty: [() => fs.writeFileSync(skillFile, ''), () => fs.writeFileSync(skillFile, content)],
    };
    for (const [fault, [breakSkill, restoreSkill]] of Object.entries(faults)) {
        breakSkill();
        const lateHooks = await AegisPlugin({ client: {}, directory: path.dirname(pluginPath) });
        const injectLate = async () => {
            const request = { messages: [{ info: { id: 'm-late', sessionID: 'late-s1', role: 'user' }, parts: [{ id: 'p1', type: 'text', text: 'hello' }] }] };
            await lateHooks['experimental.chat.messages.transform']({}, request);
            return request.messages[0].parts[0].text;
        };
        const before = await injectLate();
        restoreSkill();
        const recovered = await injectLate();
        if (before !== 'hello' || !recovered.includes('CANONICAL_ROOT_MARKER_24680') || recovered !== await injectLate()) {
            console.error(`  [FAIL] bootstrap did not recover after a ${fault} skill file came back`);
            process.exitCode = 1;
        } else {
            console.log(`  [PASS] Bootstrap recovers after a ${fault} skill file comes back`);
        }
    }
} finally {
    if (fs.existsSync(moved)) fs.renameSync(moved, skill);
}
EOF
if [ $? -ne 0 ]; then
    exit 1
fi

# Restore the previous config for later tests
if [ -n "$saved_config" ]; then
    printf '%s\n' "$saved_config" > "$aegis_config_file"
else
    rm -f "$aegis_config_file"
fi

# Test 11: update self-check resets a stale Bun cache without touching non-cache installs
echo "Test 11: Checking update self-check..."
node --input-type=module <<'EOF'
import path from 'path';
import { pathToFileURL } from 'url';
import fs from 'fs';

const pluginPath = process.env.AEGIS_PLUGIN_FILE;
const module = await import(pathToFileURL(pluginPath).href);
const update = module.AegisPlugin.updateCheck;

const check = (name, condition) => {
    if (!condition) {
        console.error(`  [FAIL] ${name}`);
        process.exit(1);
    }
    console.log(`  [PASS] ${name}`);
};

const testHome = process.env.TEST_HOME;
const fakeCacheRoot = path.join(testHome, '.cache/opencode/packages/aegis@git+https_/github.com/GanyuanRan/Aegis.git');
const fakePluginDir = path.join(fakeCacheRoot, 'node_modules/aegis/.opencode/plugins');
const fakePackageRoot = path.join(fakeCacheRoot, 'node_modules/aegis');
fs.mkdirSync(fakePluginDir, { recursive: true });
fs.writeFileSync(path.join(fakePackageRoot, 'package.json'), JSON.stringify({ name: 'aegis', version: '1.0.0' }, null, 2));
const configDir = path.join(testHome, '.config/opencode');

// Non-cache install (the repo checkout / test fixture) is never touched.
const repoInstall = update.resolveCacheInstall(path.dirname(pluginPath));
check('non-cache install resolves to null', repoInstall === null);

const cacheInstall = update.resolveCacheInstall(fakePluginDir);
check(
    'cache install resolves package root and cache key dir',
    cacheInstall !== null && cacheInstall.packageRoot === fakePackageRoot && cacheInstall.cacheKeyDir === fakeCacheRoot
);

let headValue = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const fakeExecGitHead = async () => headValue;
const statePath = path.join(configDir, '.aegis-plugin-state.json');
fs.rmSync(statePath, { force: true });

// First check anchors the remote HEAD and deletes nothing.
let result = await update.performUpdateCheck({ pluginDir: fakePluginDir, configDir, execGitHead: fakeExecGitHead, logger: { error: () => {} } });
check('first check anchors without deleting', result.status === 'anchored' && fs.existsSync(fakeCacheRoot));

// Same HEAD: no-op.
result = await update.performUpdateCheck({ pluginDir: fakePluginDir, configDir, execGitHead: fakeExecGitHead, logger: { error: () => {} } });
check('same remote HEAD is current', result.status === 'current' && fs.existsSync(fakeCacheRoot));

// Remote moved: cache entry is reset and reminder is set.
headValue = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
result = await update.performUpdateCheck({ pluginDir: fakePluginDir, configDir, execGitHead: fakeExecGitHead, logger: { error: () => {} } });
check('remote move resets the cache entry', result.status === 'cache-reset' && !fs.existsSync(fakeCacheRoot));
const state = JSON.parse(fs.readFileSync(statePath, 'utf8'));
check('cache reset records updatePending', state.updatePending === true);

// A failed git probe never blocks or deletes.
fs.mkdirSync(fakePackageRoot, { recursive: true });
fs.writeFileSync(path.join(fakePackageRoot, 'package.json'), JSON.stringify({ name: 'aegis', version: '1.0.0' }, null, 2));
const failingGit = async () => { throw new Error('git not found'); };
result = await update.performUpdateCheck({ pluginDir: fakePluginDir, configDir, execGitHead: failingGit, logger: { error: () => {} } });
check('git failure skips silently without deleting', result.status === 'check-failed' && fs.existsSync(fakeCacheRoot));

// After restart with a new cached version, the pending reminder is cleared.
const state2 = { installedVersion: '1.0.0', updatePending: true, lastRemoteHead: 'bbb' };
fs.writeFileSync(statePath, JSON.stringify(state2, null, 2));
fs.writeFileSync(path.join(fakePackageRoot, 'package.json'), JSON.stringify({ name: 'aegis', version: '2.0.0' }, null, 2));
update.reconcilePendingUpdate(configDir, fakePackageRoot);
check('restart with new version clears updatePending', update.readUpdateState(configDir).updatePending === undefined);

// Same version still pending: reminder stays.
const state3 = { installedVersion: '1.0.0', updatePending: true, lastRemoteHead: 'bbb' };
fs.writeFileSync(statePath, JSON.stringify(state3, null, 2));
fs.writeFileSync(path.join(fakePackageRoot, 'package.json'), JSON.stringify({ name: 'aegis', version: '1.0.0' }, null, 2));
update.reconcilePendingUpdate(configDir, fakePackageRoot);
check('same version keeps updatePending', update.readUpdateState(configDir).updatePending === true);
EOF
if [ $? -ne 0 ]; then
    exit 1
fi

echo ""
echo "=== All plugin loading tests passed ==="
