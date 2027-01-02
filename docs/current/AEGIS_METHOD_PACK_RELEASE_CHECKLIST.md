# Aegis Method Pack Release Checklist

Status: `Reviewed`

## 1. Document Scope

This document defines the minimum release checklist for the current `Aegis Method Pack` prior to an open-source release or controlled release.

This document applies only to:

- `Aegis Method Pack (runtime-ready)`
- Multi-host plugin-installable distribution skeleton

This document does not apply to:

- The full `Aegis Platform`
- `Host Adapters`
- `Runtime Core`

---

## 2. Release Gate

Before executing any formal release, the following must be confirmed item by item:

1. The current release target is still `Aegis Method Pack`
2. Current authority docs do not misrepresent this repository as a full platform
3. Current host installation instructions and testing instructions can point back to the real owner
4. Current known limitations have been written back, rather than hidden in session conclusions
5. If activation, TDD, routing, priority, verification, or authority semantics
   changed, both language mirrors of the unified global routing prefix were
   reviewed and any manual-copy migration was documented
6. Every structural target due under the
   [structural target review rule](AEGIS_HOST_COMPATIBILITY_MATRIX_SNAPSHOT.md#35-structural-target-review-rule)
   has a recorded outcome: evidence added, documentation-only, or retired
7. If the release changes hot-path skill text or routing, verification, or
   completion semantics, the
   [hot-path behavioral gate](AEGIS_WORKFLOW_QUALITY_BASELINE.md#hot-path-behavioral-gate)
   result is recorded, or the release notes mark that change
   `needs-verification`

---

## 3. Baseline Readback

The following must be re-read before release:

1. `docs/current/README.md`
2. `docs/current/AEGIS_TARGET_STATE.md`
3. `docs/current/AEGIS_RUNTIME_READY_BOUNDARY.md`
4. `docs/current/AEGIS_HOST_COMPATIBILITY_MATRIX_SNAPSHOT.md`
5. `docs/current/AEGIS_KNOWN_LIMITATIONS.md`
6. `docs/current/AEGIS_PROMPT_HYGIENE_AND_INJECTION_BOUNDARY.md`
7. `docs/current/AEGIS_RULE_LAYERING.md`
8. `docs/current/AEGIS_ACTIVATION_MODE.md`
9. `docs/current/AEGIS_TDD_MODE.md`

If there are conflicts among these documents, resolve them according to the authority order in `docs/current/README.md`.

---

## 4. Required Verification

Minimum fresh verification for the current method-pack release:

```bash
bash tests/e2e/run-all.sh --full --host-profile fast
```

If this release explicitly includes OpenCode runtime-side changes, it is recommended to supplement with:

```bash
bash tests/opencode/run-tests.sh --integration
```

If this release explicitly includes Codex distribution chain changes, it is recommended to supplement with:

```bash
bash tests/codex-plugin-sync/test-sync-to-codex-plugin.sh
```

If this release explicitly includes Antigravity host-surface changes, it is
recommended to supplement with:

```bash
bash tests/antigravity/run-tests.sh
bash tests/antigravity/run-tests.sh --integration
```

The base lane also registers a temporary direct-child exposure and verifies
link resolution plus the doctor readback. A fresh local Windows closeout
(2026-10-17, `agy 1.4.0`) covered the official install, the plugin lifecycle,
direct-child exposure, and update dry-run planning. Live Aegis skill loading,
task routing, and session refresh remain pending verification; the local Windows
session was eligibility-blocked. Neither the base lane nor the current CLI
surface integration probe establishes those live behaviors.

If this release explicitly includes Grok Build host-surface changes, supplement
with:

```bash
bash tests/e2e/grok-build-host-boundary-check.sh
python tests/helpers/test_aegis_update.py -k grok
```

If this release explicitly includes DeepSeek Harness bundle changes, supplement
with:

```bash
bash tests/deepseek-harness/run-tests.sh
bash tests/deepseek-harness/run-tests.sh --integration
python tests/helpers/test_aegis_update.py -k deepseek_harness
```

The integration lane is environment-bound when local `dsh` or `pnpm` is absent.
It proves profile installation and configuration composition. Dump-config and
`--help` do not establish runtime plugin loading, representative model routing,
or release-level host closeout; those need separate evidence.

When Grok Build is installed locally, also capture `grok inspect --json` as an
environment-bound discovery readback. Do not treat enumeration alone as a
clean-install or live-trigger closeout.

If the current machine's default `bash` points to the WSL launcher rather than a usable Git Bash, or if known smoke latency still exists under Git Bash,
record it in `AEGIS_KNOWN_LIMITATIONS.md`; do not misdiagnose environment and latency blockers as method-pack boundary regressions.

### Host Closeout Recipe

Use this recipe when a host moves from structural support toward a fresh
closeout verdict. It standardizes the evidence steps and the classification;
it does not grant runtime authority.

1. Preconditions: the host guide exists, a `tests/<host>/` lane exists, and the
   guide names one canonical Aegis exposure path.
2. Fresh install: install or update the host CLI from its official source on a
   real machine; record the version and install path.
3. Non-mutating probe: capture the host's machine-readable readback before
   Aegis exposure (for example `agy plugin list --json`).
4. Exposure: register the documented path through the shared updater when the
   host consumes a discovery root (`--sync-mode junction --discovery-shape
   direct-child`), then record the register-time sync summary and the doctor
   `discoveryShapeStatus`.
5. Update path: capture
   `python scripts/aegis-update.py update --host <host> --dry-run --json` or an
   equivalent bounded update readback.
6. Live half: in a signed-in or otherwise runnable host, ask the host to list
   Aegis skills and run one representative routing smoke; record raw output.
7. Classify honestly: `fresh verdict | structural-only | environment-blocked`,
   and write the earned status back to
   `AEGIS_HOST_COMPATIBILITY_MATRIX_SNAPSHOT.md`,
   `AEGIS_KNOWN_LIMITATIONS.md`, and the host guide. Never upgrade structural
   or enumeration-only evidence into a live-routing verdict.
8. Evidence hygiene: keep raw readbacks in the local archive; keep the public
   docs to summarized, machine-independent facts.

---

## 5. Required Doc Checks

The following host documentation must be re-read before release:

1. `docs/README.codex.md`
2. `docs/README.opencode.md`
3. `docs/README.claude-code.md`
4. `docs/README.codebuddy.md`
5. `docs/README.deepseek-tui.md`
6. `docs/README.deepseek-harness.md`
7. `docs/README.trae.md`
8. `docs/README.copilot.md`
9. `docs/README.qoder.md`
10. `docs/README.antigravity.md`
11. `docs/README.cc-gui.md`
12. `docs/README.kimi-code.md`
13. `docs/README.pi.md`
14. `docs/README.omp.md`
15. `docs/README.openclaw.md`
16. `docs/README.hermes-agent.md`
17. `docs/README.zcode.md`
18. `docs/README.grok-build.md`
19. `docs/testing.md`

Confirm:

- Installation methods do not reference obsolete paths
- Host-specific fallbacks are not misrepresented as the canonical chain
- Testing docs are consistent with the naming of current owners
- CodeBuddy still distinguishes between `.codebuddy-plugin/` skeleton, manual `SKILL.md` install, and incomplete live smoke
- DeepSeek-TUI is still described as manual `SKILL.md` copy install, not a one-click GitHub installer for multi-skill repos
- DeepSeek Harness is distinct from DeepSeek-TUI and remains a developer-preview
  structural target; its default install uses the thin Aegis `dsh.bundle` and
  package-owned `skills/` tree plus native `systemPrompt.context` routing
  guidance; host projection owns admission and deduplication, Aegis never queues
  an extra step, respects host context suppression, skips subagents, honors
  explicit activation mode, and does
  not add a hard tool guard. Updater-managed direct-child links require
  `--compatibility-mode`; `$DSH_HOME/skills`
  (`~/.dsh/skills` by default), project `.dsh/skills`, shared `.agents/skills`,
  and custom directories are explicit compatibility routes without bundle
  bootstrap and must not be active beside the bundle
- The GitHub `dsh-plugin` topic is added only after the public default revision
  contains the bundle and a fresh package/profile install has passed; the topic
  means ecosystem discoverability, not an official DeepSeek marketplace listing
- DSH install guidance distinguishes CLI-managed Web/Headless profiles from
  the Electron-owned Desktop profile. Do not instruct Desktop users to run
  CLI plugin commands or install into Web as a substitute. App-managed
  installation needs actual source/ref/version readback; plugin visibility
  alone does not prove native skill loading or marketplace source preservation
- Trae is still described as manual `.trae/skills` / `~/.trae/skills` install, and the `.agents/skills/` optional capability is not written as the canonical chain
- GitHub Copilot is still described through prefixed
  `.github/skills/aegis-<skill-name>/SKILL.md`,
  `.github/copilot-instructions.md`, optional `.github/hooks/*.json`, and
  `AGENTS.md`, not as a repository-local runtime authority or a host adapter
  owned by Aegis
- Qoder is still described through native `~/.qoder/skills/`, `.qoder/skills/`,
  `.qoder/rules/`, and `AGENTS.md` surfaces, not as a fresh live smoke closeout
- Kimi Code CLI defaults to the native Aegis plugin declared by
  `kimi.plugin.json`, with `sessionStart.skill = using-aegis`; plugin identity,
  managed root, version, reload/new-session boundary, and automatic-entry smoke
  are required in addition to generic doctor evidence
- Kimi's updater-managed `$KIMI_CODE_HOME/skills/`
  (`~/.kimi-code/skills/` by default) direct-child discovery remains an
  explicit compatibility installation, while `~/.agents/skills/` is only a
  shared fallback; the plugin and either direct-child route must not be active
  together
- Antigravity CLI records installation and structural discovery evidence while
  live Aegis skill loading, task routing, and session refresh remain pending
  verification; preserve the local eligibility blocker as environment-bound.
  Antigravity IDE and Antigravity App require their own fresh evidence
- `docs/testing.md` names `tests/antigravity/run-tests.sh` and its
  `--integration` lane as the current Antigravity CLI verification entrypoints
- CC GUI is described as a structural JetBrains IDEA plugin layer target,
  direct `~/.agents/skills/<skill-name>/SKILL.md` skill-directory exposure is
  preserved for its OpenAI/GPT provider scanner regardless of selected GPT
  model profile, and host adapter event normalization is not claimed as
  Aegis-owned
- Pi CLI is described as a structural Agent Skills / Pi package host surface,
  not current release-level fresh smoke closeout
- OMP (Oh My Pi) is described as a structural `~/.agents/skills/` skill-view
  host surface whose automatic entry and routing guard come from the Aegis
  extension rather than `alwaysApply`, not current release-level fresh smoke closeout
- OpenClaw is described as individual local `SKILL.md` skill-directory install,
  not a canonical whole-repo `git:GanyuanRan/Aegis` install
- Hermes Agent is described as structural skill-host exposure until a fresh
  Hermes install smoke proves the current local discovery path
- ZCode is described as a structural host target that natively reads
  `.claude-plugin/marketplace.json` (Claude Code plugin format), so the
  existing Claude Code plugin skeleton works with zero code changes, not as
  fresh live smoke closeout
- Grok Build is described through one canonical Aegis exposure route at a
  time: updater-managed `$GROK_HOME/skills` direct-child entries, explicit
  `[skills] paths`, or a Claude-compatible plugin. `grok inspect --json`
  enumeration is not misrepresented as clean-install and live-trigger closeout
- Gemini CLI is described as retired and unsupported by Aegis; enterprise,
  Google Cloud, and paid API-key caveats remain explicit so the repository does
  not imply that the upstream CLI itself has ceased to exist
- Gemini retirement does not upgrade Antigravity CLI, IDE, or App beyond their
  separately verified current status

---

## 6. Artifact / Boundary Checks

The following must be confirmed before release:

1. `Aegis` still produces `draft / hint / projection`
2. No new authoritative `GateDecision` has been added
3. No new authoritative `completion authority` has been added
4. No single-host implementation logic has been elevated to baseline
5. The unified global routing prefix remains a manual host/profile projection
   rather than a second method owner
6. The English and Chinese routing-prefix mirrors keep one functional profile;
   detailed planning, debugging, TDD, verification, governance, and output
   contracts remain owned by the loaded Aegis skills and approved current docs
7. Changes to manually copied profile semantics include a release-note migration notice

The following checks may be directly relied upon:

```bash
bash tests/e2e/boundary-compliance-check.sh
bash tests/e2e/artifact-schema-check.sh
bash tests/e2e/host-instruction-invariants-check.sh
```

---

## 7. Release Output Package

### Official Installation Source

Release the repository and existing host plugin surfaces described by their
installation guides. For DSH, the official source is the Git repository with
package identity `aegis` and Cordis row ID `aegis-method-pack`. The root
manifest is private to prevent accidental npm registry publication; Git-based
package-manager installation remains supported.

An official scoped npm distribution may be generated from the same canonical
source with `scripts/build-npm-package.py`. This retires Git-only as a permanent
distribution policy, not the supported Git installation path. The root manifest
stays private; only the generated manifest carries the confirmed scoped name
and public registry configuration. The DSH module path must use that same name;
the Cordis row ID remains `aegis-method-pack`. Do not maintain a second skill tree.

The confirmed official npm identity is `@ganyuan_ran/aegis`, controlled by
`ganyuan_ran`. Before publication, verify login and publishing access and ensure
the exact artifact passes installation verification.
The first registry release is `2.15.1`; its registry readback and isolated Web
installation checks are recorded in the current known limitations. A publish
command may return success before npm processing makes the version installable;
wait for registry readback rather than repeating the publish.
Do not describe a prepared tarball as published, marketplace-listed, or verified
on Desktop. The public npm `aegis-method-pack` package belongs to an external
publishing account.
Repository and author metadata, package-manager installation, and marketplace
discoverability do not establish an official registry publication.

Do not add npm account access or publication as a prerequisite for a GitHub
release. A GitHub release also does not repair a marketplace that selects a
different source: closing that issue requires the marketplace's actual source,
revision, and installed version readback plus successful profile verification.

For an npm release, pack only tracked public distribution files, review the
tarball manifest/file list, and verify native bundle registration and skill
loading from the artifact. Publish that exact tarball under the confirmed
owner-controlled scope. Read back registry name/version/integrity and ownership;
then test registry installation, upgrade and removal in an isolated profile.
Market listing and Desktop installation require separate checks through their
actual UI. Never infer those results from local packing or Web-profile checks.

A single method-pack release must include at minimum:

1. Installable repository state
2. Host installation instructions
3. Testing docs
4. Compatibility snapshot
5. Known limitations
6. Release notes or tag notes
7. A manual-copy migration note when global user-rule profile semantics changed

---

## 8. Stop Conditions

The release shall be stopped if any of the following occurs:

1. `tests/e2e/run-all.sh --full --host-profile fast` fails
2. Authority documents have conflicts regarding the current repository positioning
3. README and testing docs clearly deviate from current canonical owners
4. The current release attempts to promise full platform capabilities
5. Global user-rule projections conflict with current activation, TDD, priority, verification, or authority semantics

---

## 9. Architecture Review

The final architecture review before release must answer:

- Does the current release still only ship `Method Pack`
- Does the current release maintain plugin-installable properties
- Has the current release misrepresented real-environment regression follow-ups as "completed"

Only when all three questions can be answered with a clear `yes / no` conclusion and there is no authority drift may the release proceed.
