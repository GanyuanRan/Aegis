# Installing Aegis for Codex

This page only covers the Codex host install path. For the current `Aegis Method Pack`
authority order, release gate, and known limitations, read:

- `docs/current/README.md`
- `docs/current/AEGIS_METHOD_PACK_RELEASE_CHECKLIST.md`
- `docs/current/AEGIS_KNOWN_LIMITATIONS.md`

## Prerequisites

- OpenAI Codex CLI
- Git

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/GanyuanRan/Aegis.git ~/.codex/aegis
   ```

2. Create the skills symlink:

   ```bash
   mkdir -p ~/.agents/skills
   ln -s ~/.codex/aegis/skills ~/.agents/skills/aegis
   ```

   **Windows (PowerShell):**

   ```powershell
   New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.agents\skills"
   cmd /c mklink /J "$env:USERPROFILE\.agents\skills\aegis" "$env:USERPROFILE\.codex\aegis\skills"
   ```

3. Add the Aegis block to Codex's global `AGENTS.md` (`$CODEX_HOME/AGENTS.md`,
   default `~/.codex/AGENTS.md`). It creates the file if missing, backs up
   existing content, replaces any hand-copied Aegis routing prefix, and keeps
   your other guidance:

   ```bash
   python ~/.codex/aegis/scripts/aegis-doctor.py codex-setup
   ```

   The block is the `GLOBAL_USER_RULES_TEMPLATE.md` routing prefix plus your
   configured modes; in `auto` mode it carries the completion rules Codex must
   see every session. Re-run the command after updating Aegis to refresh it. To
   undo, delete the `AEGIS-ROUTING-BEGIN/END` block or restore the printed backup.

4. Restart Codex.

5. Optional: enable multi-agent support for subagent-heavy skills:

   ```toml
   [features]
   multi_agent = true
   ```

## Activation Mode

`AEGIS_ACTIVATION_MODE=auto|explicit` is the cross-host Aegis activation
profile. It is an environment variable read by host processes that have an
Aegis bootstrap hook; it is not a Codex config file field. Codex uses native
skill discovery, so this environment variable does not override Codex's own
semantic matcher by itself. For an explicit-only Codex setup, keep Aegis skills
available for direct calls and avoid installing an automatic entry profile that
asks Codex to start every conversation with Aegis.

TDD mode defaults to `off`. For Codex, enable automatic route selection and
project the mode into the next Codex instruction chain with:

```bash
python scripts/aegis-doctor.py tdd-mode auto --agents-md ~/.codex/AGENTS.md
```

PowerShell:

```powershell
python scripts/aegis-doctor.py tdd-mode auto --agents-md "$env:USERPROFILE\.codex\AGENTS.md"
```

This creates or updates only the managed Aegis routing block while preserving
existing user guidance. Use `--no-agents-md` for config-only or hook-host
setup. The projection makes the current mode visible to Aegis workflows, but
it does not directly control Codex's native matcher. Keep the
`test-driven-development` trigger narrow, anchored to literal conversation
markers such as `TDD Route: strict`, `strict TDD`, `test-first`, or
`RED / GREEN / REFACTOR`, and rely on explicit invocation or
the source-edit-owning workflow to record strict-route work instead of
expecting the environment variable alone to suppress or force every automatic
TDD load. Missing explicit user TDD wording is never evidence for `light` in
`auto`. If Codex loads
the skill without those markers while TDD mode is `off`, the skill should exit
back to non-TDD routing rather than starting RED by inference.

For hook-based hosts, the recommended user-local config is:

```text
~/.config/aegis/config.toml
```

with:

```toml
activation_mode = "explicit"
```

You can also write the shared config from the installed Aegis method-pack root:

```bash
cd <aegis-method-pack-root>
python scripts/aegis-doctor.py activation-mode explicit
```

Switch back to automatic mode with:

```bash
cd <aegis-method-pack-root>
python scripts/aegis-doctor.py activation-mode auto
```

Restart Codex or start a new session after changing local Aegis config. In
Codex, this command does not override the host's own semantic skill matcher;
it only configures Aegis bootstrap/profile-aware surfaces.

## Verify

```bash
ls -la ~/.agents/skills/aegis
```

You should see a symlink or junction pointing to your aegis skills directory.

For full host guidance and troubleshooting details, read `docs/README.codex.md`.
