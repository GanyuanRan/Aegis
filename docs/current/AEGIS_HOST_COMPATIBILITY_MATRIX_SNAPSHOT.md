# Aegis Host Compatibility Matrix Snapshot

Status: `Reviewed`

## 1. Document Scope

This document records the current host compatibility snapshot of the `Aegis Method Pack`.

It answers:

- Which hosts have fresh evidence
- Which hosts only have structural goals without current fresh verification
- What is the reading order for the current compatibility verdict

It does not answer:

- Permanent support commitments for all hosts
- Complete platform-level runtime compatibility

---

## 2. Snapshot Date

The current snapshot is based on fresh evidence and current docs landed as of
`2027-01-02`.

---

## 3. Current Verdict

### 3.1 Hosts With Fresh Evidence

| Host | Current Verdict | Evidence Owner |
| --- | --- | --- |
| `Codex` | Representative smoke mainline available; activation/TDD mode can be projected through the managed global `AGENTS.md` block while native matcher behavior remains host-owned; managed-worktree binding is structurally guarded, while live Desktop task-binding closeout and naive routing smoke under Git Bash still require observation | `docs/testing.md`, `tests/skill-triggering/*`, `tests/explicit-skill-requests/*`, `tests/e2e/aegis-doctor-check.sh`, `tests/e2e/workflow-quality-check.sh`, `docs/README.codex.md`, `docs/current/AEGIS_KNOWN_LIMITATIONS.md` |
| `OpenCode` | Base suite and integration closeout passed | `docs/testing.md`, `tests/opencode/*`, `docs/README.opencode.md`; current mainline prefers the configured `method_pack_root` as the canonical Aegis body and treats the OpenCode-visible skills tree as a generated host view |

The [optional Codex reconciliation profile](../README.codex-reconciliation.md)
has a separate, opt-in installation and evidence scope. It does not change the
default Codex skill-only verdict above; its CLI version, platform, trust,
warning visibility and diagnostic limits are owned by that guide and
`tests/codex-reconciliation/README.md`.

### 3.2 Hosts Without a Current Fresh Release Verdict

| Host | Current Status | Why Not Yet |
| --- | --- | --- |
| `Claude Code` | Has install guide and plugin skeleton; dated live readback 2027-01-02; no current release-level fresh smoke verdict | `docs/README.claude-code.md` records the readback: install, discovery and the startup hook passed on Linux; skill selection depended on the model, and an Anthropic account and Windows remain untested |
| `DeepSeek Harness` | Native DSH bundle installation, filesystem skill discovery, and runtime-context router contribution support structural install; dated live readback 2027-01-02; no current release-level fresh smoke verdict | `docs/README.deepseek-harness.md` established; the default path is the thin Aegis `dsh.bundle`, which registers the package-owned `skills/` tree and registers a compact router with native `systemPrompt.context`; the host admits it into scheduled requests without Aegis inbox injection; updater-managed direct-child exposure under `$DSH_HOME/skills` remains an explicit compatibility mode without that bootstrap; the official host remains a developer preview with compatibility-breaking changes expected, and it is separate from DeepSeek-TUI |
| `Kimi Code CLI` | Native plugin bootstrap and Agent Skills discovery are structurally supported; dated live readback 2027-01-02; no current release-level fresh smoke verdict | `docs/README.kimi-code.md` established; the default automatic path uses root `kimi.plugin.json` with `sessionStart.skill = using-aegis`; updater-managed direct-child exposure under `$KIMI_CODE_HOME/skills/` (`~/.kimi-code/skills/` by default) remains the explicit compatibility mode, while `~/.agents/skills/` is only a shared fallback; these exposure routes must not be enabled together |
| `Antigravity CLI` | Active closeout target; installation and structural discovery verified; live Aegis skill loading, task routing, and session refresh remain pending verification | Local Windows evidence (`agy 1.4.0`, 2026-10-17) covers installation, plugin lifecycle, direct-child exposure and doctor state; plugin discovery for skills and agents is a host contract, not live Aegis routing proof. Local sessions were eligibility-blocked. See `docs/README.antigravity.md`, `tests/antigravity/*`, and `docs/testing.md`. |
| `Pi CLI` | Agent Skills and Pi package surface supports method-pack exposure; dated live readback 2027-01-02; no current release-level fresh smoke verdict | Pi documents skill discovery from `~/.pi/agent/skills/`, `~/.agents/skills/`, `.pi/skills/`, package `skills/` directories or `pi.skills` entries, and `pi install git:github.com/GanyuanRan/Aegis` package installs; Aegis now ships a Pi extension (`pi.extensions` manifest entry) that injects the compact using-aegis hot path and a routing guard through Pi's `context`/`message_end`/`tool_call`/`tool_result` events; live discovery, automatic entry and selection passed on Linux with Pi 1.12.0, while Windows, an update to a newer version and the routing guard remain untested |
| `OMP (Oh My Pi)` | Agent Skills `agents` provider (`~/.agents/skills/`), and extension loading support structural exposure; dated live readback 2027-01-02; no current release-level fresh smoke verdict | `docs/README.omp.md` established; OMP is a fork of Pi that discovers `~/.agents/skills/`, auto-discovers `~/.omp/agent/extensions/<name>/index.ts`, loads paths listed in `config.yml`, and accepts `omp.extensions` / `pi.extensions` package manifests; it does not inject `alwaysApply` skills, so automatic `using-aegis` entry needs the Aegis extension; live discovery and selection passed on Linux with OMP 19.9.2 and `gpt-6.1-sol`, while Windows, an actual update and the routing guard remain untested |

### 3.2a Retired Host Surfaces

| Host | Current Status | Retirement Boundary |
| --- | --- | --- |
| `Gemini CLI` | Retired; unsupported by Aegis | Google announced the consumer transition on `2026-05-19`; service stopped on `2026-06-18` for free usage, Google AI Pro / Ultra, and Gemini Code Assist for individuals, while Enterprise Standard / Enterprise, Google Cloud, and paid API-key paths remained outside that boundary. Aegis no longer ships `GEMINI.md`, `gemini-extension.json`, or a Gemini-specific tool mapping. This is an explicit Aegis product-support retirement rather than a claim that Gemini CLI no longer exists. Historical migration guidance remains in `docs/README.antigravity.md`. |

### 3.2b Documentation-Only Hosts

The 2.20.0 review moved these hosts here because no live evidence exists and no
outside issue showed them in use. The absence of issues does not prove that
nobody uses them. Each guide stays and is marked unverified. Files that already
ship for a host, such as plugin metadata, hooks and updater defaults, are kept so
existing installs do not break, but they are no longer maintained for that host.
This is not a support claim.

A host returns to §3.2 with a live run that follows the
[Host Closeout Recipe](AEGIS_METHOD_PACK_RELEASE_CHECKLIST.md#host-closeout-recipe).

| Host | Existing evidence | Install notes |
| --- | --- | --- |
| `CC GUI (JetBrains IDEA)` | Vendor documentation only; no live run | [Guide](../README.cc-gui.md) |
| `CodeBuddy` | Plugin metadata still ships; no live run | [Guide](../README.codebuddy.md) |
| `DeepSeek-TUI` | Vendor documentation only; no live run | [Guide](../README.deepseek-tui.md) |
| `Trae` | Vendor documentation only; no live run | [Guide](../README.trae.md) |
| `GitHub Copilot` | Vendor documentation only; no live run | [Guide](../README.copilot.md) |
| `Qoder` | Vendor documentation only; no live run | [Guide](../README.qoder.md) |
| `Grok Build` | Skill listing checked with `grok inspect --json`; no live task | [Guide](../README.grok-build.md) |
| `Cursor` | Plugin metadata still ships; no live run | [Guide](../../.cursor/INSTALL.md) |
| `Windsurf` | Vendor documentation only; no live run | [Guide](../../.windsurf/INSTALL.md) |
| `Antigravity IDE` | None; CLI evidence does not carry over | [Guide](../README.antigravity.md) |
| `Antigravity App` | None; CLI evidence does not carry over | [Guide](../README.antigravity.md) |
| `OpenClaw` | Vendor documentation only; no live run | [Guide](../README.openclaw.md) |
| `Hermes Agent` | Vendor documentation only; no live run | [Guide](../README.hermes-agent.md) |
| `ZCode` | Vendor documentation only; no live run | [Guide](../README.zcode.md) |

### 3.3 Hosts Requiring No Independent Adapter

| Host | Current Status | Rationale |
| --- | --- | --- |
| `Warp` | No independent adapter needed | As a terminal host, Warp runs third-party CLI agents (Claude Code / Codex / OpenCode) and does not provide its own skills system |

### 3.4 Trigger-Family Vocabulary

The current docs may refer to these trigger families as a compact compatibility
aid:

- `hook-bootstrap`
- `native-direct-skill`
- `provider-hybrid`

This vocabulary is advisory and diagnostic only. It does **not** replace
host-specific docs as the canonical owner for install roots, reload behavior,
or supported discovery shapes.

### 3.5 Structural Target Review Rule

A host listed in §3.2 keeps that status only while it keeps earning it:

- The review clock for every current §3.2 host starts with the first release
  that includes this rule. It restarts when the host gains new host-specific
  evidence: a closeout run, a guide or test update driven by an observed host
  change, or a dated readback recorded in its guide. Wording-only edits do not
  restart it.
- A host without new host-specific evidence across three consecutive minor
  releases is reviewed at the next minor release (release checklist §2). The release
  that starts or restarts the clock is not one of the three. The rule first
  shipped in 2.16.0, so 2.17, 2.18 and 2.19 count, and hosts whose clock has not
  restarted are due in 2.20.0.
- The review records one outcome: add evidence through the Host Closeout
  Recipe, move the host to documentation-only, or retire it to §3.2a with a
  retirement boundary.
- Documentation-only means the host guide remains, marked unverified, while
  host-specific structural checks and adapters are no longer maintained. It is
  not a support claim.
- The fresh-evidence tier in §3.1 remains `Codex` and `OpenCode`; this rule
  adds no release-time live smoke for other hosts.

#### 2.20.0 Review Outcomes

- Add evidence: `Claude Code`, `OMP (Oh My Pi)`, `Pi CLI`, `Kimi Code CLI` and
  `DeepSeek Harness` gained a dated live readback on 2027-01-02, which restarts
  their clock. Each guide lists what is still untested; for DeepSeek Harness that
  includes the Desktop application.
- Add evidence, still open: `Antigravity CLI` needs an account that passes the host's eligibility check.
  If that account is still unavailable when 2.20.0 ships, it moves to §3.2b.
- Documentation-only: the 14 hosts in §3.2b.
- Retired: none.

---

## 4. What This Snapshot Means

The current snapshot only states:

1. `Codex` and `OpenCode` are the two mainlines with the most fresh evidence
   - `OpenCode` now prefers the configured `method_pack_root` as its canonical Aegis source when available, then generates the host-visible skills view from that source instead of treating the host cache as a second editable owner
2. `Kimi Code CLI` defaults to the native Aegis plugin declared by
   `kimi.plugin.json`, whose `sessionStart.skill = using-aegis` provides the
   automatic router entry; updater-maintained direct-child discovery under
   `$KIMI_CODE_HOME/skills/` (`~/.kimi-code/skills/` by default) remains an
   explicit compatibility mode, and `~/.agents/skills/` remains a shared
   fallback; exactly one route may be active. Live routing has a dated readback,
   not a release-level verdict
3. The hosts in §3.2b are documentation-only: their guides are kept but unverified
4. `Antigravity CLI` has verified installation and structural discovery evidence; live Aegis skill loading, task routing, and session refresh remain pending verification
5. `Gemini CLI` support is retired; this does not upgrade Antigravity CLI, IDE,
    or App beyond their separately evidenced current status
6. `Pi CLI` can expose Aegis through `pi install git:github.com/GanyuanRan/Aegis`, Pi package `skills/` / `pi.skills` discovery, `~/.pi/agent/skills/`, `~/.agents/skills/`, or `.pi/skills/`, with a dated live readback and no release-level verdict
7. `Warp`, as a terminal host, does not itself need an independent adapter
8. The current method-pack still retains the cross-host installation goal
9. "Support all plugin hosts" remains a product goal, not equivalent to "all hosts have current fresh closeout"
10. Some hosts may require a compatibility exposure shape that differs from a
    mainline host's canonical install shape; when that happens, the method-pack
    `skills/` tree remains the canonical source and the extra exposure should be
    treated as a generated compatibility view rather than a second editable
    owner
11. The shared local `~/.config/aegis/config.toml` may declare one canonical
    `method_pack_root`; when it does, new host registrations should prefer that
    root and treat host-specific discovery roots, plugin caches, or copied skill
    trees as generated or host-managed views into the same Aegis body
12. `DeepSeek Harness` defaults to the thin Aegis `dsh.bundle`, installed and
    updated by the host profile plugin manager; the bundle mounts the
    package-owned `skills/` tree through Harness's native filesystem provider
    and, in `auto` mode, contributes the compact router through native
    `systemPrompt.context`. Host projection owns admission, deduplication and
    restoration after context replacement; Aegis never queues another step.
    Ordinary first requests may include the router. Host presets suppressing
    dynamic runtime context remain authoritative; Aegis does not bypass them.
    Explicit activation and subagent exclusion remain unchanged. This is
    advisory context, not a hard tool guard or runtime authority.
    The official installation source is this Git repository, whose package
    identity is `aegis`. The Cordis row ID `aegis-method-pack` does not declare
    an npm distribution. The public npm package of that name is published by
    an external account. The official scoped package `@ganyuan_ran/aegis@2.15.1`
    is published from canonical source with a matching DSH module entry.
    Registry integrity, isolated Web install/removal, doctor and native skill
    discovery/body loading were verified; marketplace/Desktop behavior
    remains unverified, and live model routing has only a small headless readback
    (2027-01-02). Marketplace metadata must not override the selected
    Git source or its pinned revision. Keep exactly one Aegis exposure per
    profile and verify the actual installed source and version.
    Profile management is host-owned: the CLI manages Web and Headless,
    while DSH `0.2.0-rc.2` reserves `desktop` for the Electron application.
    Desktop installation, update, removal, and inspection use the application's
    plugin manager; CLI commands must not be projected onto that profile.
    A reporter-confirmed Desktop install and visible plugin do not establish
    the installed source/version or native skill loading.
    Package admission retains the three optional DSH host peers with a
    `>=0.1.0-rc.6` floor and no speculative upper version bound. DSH evaluates
    these ranges with prereleases included. Admission of a newer version is
    not evidence of API compatibility or live routing; verified host versions
    and remaining gaps belong in `AEGIS_KNOWN_LIMITATIONS.md`.
    Updater-managed direct-child skills under
    `$DSH_HOME/skills` (`~/.dsh/skills` by default), project `.dsh/skills`,
    shared `.agents/skills`, and custom skill directories remain explicit
    compatibility alternatives without bundle bootstrap; exactly one Aegis
    exposure should be active, and structural catalog/bootstrap discovery is
    not a current live-routing verdict
13. ChatGPT desktop app managed-worktree guidance now requires the task
    workspace, default command `cwd`, Git worktree root, and intended `HEAD` to
    agree before writes. External `git worktree add` plus command-level
    `workdir` is not accepted as task binding. This is structural method-pack
    coverage; the UI/task-binding matrix remains environment-bound evidence and
    is tracked in `AEGIS_KNOWN_LIMITATIONS.md`.

---

## 5. Evidence Sources

When reading the current host verdict, follow this order:

1. `docs/testing.md`
2. `docs/README.claude-code.md`
3. `docs/README.codex.md`
4. `docs/README.opencode.md`
5. `docs/README.kimi-code.md`
6. `docs/README.antigravity.md`
7. `tests/antigravity/*`
8. `docs/README.pi.md`
9. `docs/README.deepseek-harness.md`
10. `docs/README.omp.md`

---

## 6. Compatibility Boundary

The current snapshot only covers:

- Method-pack installation and distribution
- skill discovery / representative triggering
- Project workspace support when the installed method-pack root remains
  available and can be verified by
  `cd <aegis-method-pack-root> && python scripts/aegis-doctor.py --write-config --json`
- Host-scoped explicit update registration through
  `python scripts/aegis-update.py status --json` and
  `python scripts/aegis-update.py update --host <host> --json`
- Plugin loading / priority / distribution sync

The current snapshot does not cover:

- Runtime core integration
- Host adapter event normalization
- Complete live production workflow orchestration

Skill discovery and project workspace support are related but distinct. A
skills-only copy can make Aegis workflows visible to a host while failing to
prove complete project workspace support. A complete install should preserve
the method-pack root or equivalent configured support path so workspace
bootstrap, indexing, work records, and structural checks remain available.
Complete-install verification should write local helper paths and read back
`"ok": true`, `"workspaceSupport": "available"`, and `"configStatus":
"configured"` from `aegis-doctor.py`.

Do not run `aegis-doctor.py` from the target project directory. The script
belongs to the installed Aegis method-pack root; target projects are passed
separately to workspace helper commands with `--root <target-project-root>`.

---

## 7. Architecture Review

Three misjudgments must be avoided when reading this snapshot:

1. Mistaking the current pass of `Codex + OpenCode` for "all hosts have been formally closed out"
2. Mistaking current smoke / integration verdicts for full-platform readiness
3. Mistaking host compatibility work for elevating method-pack authority
