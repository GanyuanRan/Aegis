#!/usr/bin/env python3

from __future__ import annotations

import importlib.util
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


REPO_ROOT = Path(__file__).resolve().parents[2]
CURRENT_VERSION = json.loads((REPO_ROOT / "package.json").read_text(encoding="utf-8"))["version"]
MODULE_PATH = REPO_ROOT / "scripts" / "aegis-doctor.py"
SPEC = importlib.util.spec_from_file_location("aegis_doctor", MODULE_PATH)
doctor = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(doctor)


class KimiDoctorTests(unittest.TestCase):
    def make_root(self, base: Path, *, version: str = CURRENT_VERSION) -> Path:
        root = base / "aegis"
        skill = root / "skills" / "using-aegis"
        skill.mkdir(parents=True)
        (skill / "SKILL.md").write_text(
            '---\nname: using-aegis\ndescription: "Route Aegis work"\n---\n',
            encoding="utf-8",
        )
        (root / "package.json").write_text(
            json.dumps({"name": "aegis", "version": version}),
            encoding="utf-8",
        )
        (root / "kimi.plugin.json").write_text(
            json.dumps(
                {
                    "name": "aegis",
                    "version": version,
                    "skills": "./skills/",
                    "sessionStart": {"skill": "using-aegis"},
                }
            ),
            encoding="utf-8",
        )
        return root

    def write_installed(
        self,
        kimi_home: Path,
        root: Path,
        *,
        enabled: bool = True,
        plugin_id: str = "aegis",
    ) -> Path:
        path = kimi_home / "plugins" / "installed.json"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps(
                {
                    "version": 1,
                    "plugins": [
                        {
                            "id": plugin_id,
                            "root": root.as_posix(),
                            "source": "github",
                            "enabled": enabled,
                            "installedAt": "2026-07-23T00:00:00Z",
                        }
                    ],
                }
            ),
            encoding="utf-8",
        )
        return path

    def expose_skill(self, discovery_root: Path, name: str = "using-aegis") -> Path:
        target = discovery_root / name
        target.mkdir(parents=True)
        (target / "SKILL.md").write_text(
            f'---\nname: {name}\ndescription: "fixture"\n---\n',
            encoding="utf-8",
        )
        return target

    def test_missing_installed_file_is_an_empty_registry(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            result = doctor.load_kimi_installed_file(Path(tmp))
        self.assertEqual(result, {"version": 1, "plugins": []})

    def test_corrupt_installed_file_fails_closed(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            kimi_home = Path(tmp)
            path = kimi_home / "plugins" / "installed.json"
            path.parent.mkdir(parents=True)
            path.write_text("{ not json", encoding="utf-8")
            with self.assertRaisesRegex(doctor.DoctorError, "cannot parse Kimi plugin registry"):
                doctor.load_kimi_installed_file(kimi_home)

    def test_valid_plugin_record_reports_bounded_state(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            kimi_home = base / "kimi-home"
            self.write_installed(kimi_home, root)
            result = doctor.validate_kimi_plugin_record(root, kimi_home)
        self.assertEqual(result["id"], "aegis")
        self.assertTrue(result["enabled"])
        self.assertEqual(result["version"], CURRENT_VERSION)
        self.assertEqual(result["sessionStartSkill"], "using-aegis")

    def test_missing_or_disabled_plugin_fails_auto_mode(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            kimi_home = base / "kimi-home"
            with self.assertRaisesRegex(doctor.DoctorError, "exactly one installed"):
                doctor.validate_kimi_plugin_record(root, kimi_home)
            self.write_installed(kimi_home, root, enabled=False)
            with self.assertRaisesRegex(doctor.DoctorError, "disabled"):
                doctor.validate_kimi_plugin_record(root, kimi_home)

    def test_wrong_managed_root_and_version_mismatch_fail(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            alternate = self.make_root(base / "other")
            kimi_home = base / "kimi-home"
            self.write_installed(kimi_home, alternate)
            with self.assertRaisesRegex(doctor.DoctorError, "managed Aegis plugin root"):
                doctor.validate_kimi_plugin_record(root, kimi_home)

            self.write_installed(kimi_home, root)
            manifest = json.loads((root / "kimi.plugin.json").read_text(encoding="utf-8"))
            manifest["version"] = "2.4.0"
            (root / "kimi.plugin.json").write_text(json.dumps(manifest), encoding="utf-8")
            with self.assertRaisesRegex(doctor.DoctorError, "differs"):
                doctor.validate_kimi_plugin_record(root, kimi_home)

    def test_finds_kimi_and_shared_direct_child_collisions(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            kimi_home = base / "kimi-home"
            fake_home = base / "os-home"
            kimi_collision = self.expose_skill(kimi_home / "skills")
            shared_collision = self.expose_skill(fake_home / ".agents" / "skills")
            with patch.object(doctor.Path, "home", return_value=fake_home):
                result = doctor.find_kimi_skill_collisions(root, kimi_home)
        self.assertEqual(result, [kimi_collision, shared_collision])

    def test_explicit_mode_accepts_one_route_and_rejects_plugin_conflict(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            kimi_home = base / "kimi-home"
            discovery_root = kimi_home / "skills"
            self.expose_skill(discovery_root)
            fake_home = base / "os-home"
            with patch.object(doctor.Path, "home", return_value=fake_home):
                result = doctor.validate_kimi_explicit_mode(root, kimi_home, discovery_root)
            self.assertEqual(result["mode"], "explicit")
            self.assertFalse(result["pluginEnabled"])

            self.write_installed(kimi_home, root)
            with self.assertRaisesRegex(doctor.DoctorError, "conflicts"):
                doctor.validate_kimi_explicit_mode(root, kimi_home, discovery_root)

    def test_explicit_mode_rejects_an_alternate_direct_child_route(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-kimi-doctor-") as tmp:
            base = Path(tmp)
            root = self.make_root(base)
            kimi_home = base / "kimi-home"
            selected = kimi_home / "skills"
            self.expose_skill(selected)
            fake_home = base / "os-home"
            self.expose_skill(fake_home / ".agents" / "skills")
            with patch.object(doctor.Path, "home", return_value=fake_home):
                with self.assertRaisesRegex(doctor.DoctorError, "multiple direct-child"):
                    doctor.validate_kimi_explicit_mode(root, kimi_home, selected)


TEMPLATE_BLOCK = doctor.routing_template_block(REPO_ROOT)


class CodexAgentsProjectionTests(unittest.TestCase):
    def apply(self, base: Path, mode: str = "auto", tdd: str = "off") -> str:
        agents_path = base / "codex" / "AGENTS.md"
        doctor.apply_agents_md(mode, tdd, agents_path, base / "state.json")
        return agents_path.read_text(encoding="utf-8")

    def test_profile_content_encodes_auto_risk_and_invalid_light_boundary(self) -> None:
        content = doctor.agents_md_profile_content("auto", "auto", TEMPLATE_BLOCK)
        self.assertIn("Aegis TDD mode: auto", content)
        self.assertIn("producer/consumer", content)
        self.assertIn("Missing explicit TDD wording is never auto-light evidence", content)

    def test_block_text_comes_from_the_english_template(self) -> None:
        self.assertTrue(TEMPLATE_BLOCK.startswith("# Aegis Global Routing Prefix"))
        for mode in ("auto", "explicit"):
            with self.subTest(mode=mode), tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
                content = self.apply(Path(tmp), mode)
                self.assertIn(TEMPLATE_BLOCK, content)
                self.assertIn(f"Aegis Activation Mode: {mode}.", content)
                self.assertIn("report every failure seen", content)
                self.assertIn("do not choose the reply language", content)
                self.assertTrue(content.isascii(), "managed block should not set a non-English tone")

    def test_apply_agents_md_preserves_user_content_and_is_idempotent(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
            base = Path(tmp)
            agents_path = base / "codex" / "AGENTS.md"
            state_path = base / "config" / "agents-md-state.json"
            agents_path.parent.mkdir(parents=True)
            agents_path.write_text("# User guidance\n\nKeep this line.\n", encoding="utf-8")

            first = doctor.apply_agents_md("auto", "auto", agents_path, state_path)
            first_text = agents_path.read_text(encoding="utf-8")
            second = doctor.apply_agents_md("auto", "auto", agents_path, state_path)
            second_text = agents_path.read_text(encoding="utf-8")

        self.assertTrue(first["migrated"])
        self.assertFalse(first["replacedUserPrefix"])
        self.assertFalse(second["migrated"])
        self.assertEqual(first_text, second_text)
        self.assertIn("Keep this line.", second_text)
        self.assertEqual(second_text.count(doctor.AGENTS_MD_BEGIN), 1)
        self.assertEqual(second_text.count("Aegis TDD mode:"), 1)

    def test_apply_agents_md_can_create_a_missing_target(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
            base = Path(tmp)
            agents_path = base / "codex" / "AGENTS.md"
            result = doctor.apply_agents_md("explicit", "off", agents_path, base / "state.json")
            content = agents_path.read_text(encoding="utf-8")

        self.assertTrue(result["migrated"])
        self.assertIsNone(result["backup"])
        self.assertIn("Aegis Activation Mode: explicit.", content)
        self.assertIn("Aegis TDD mode: off", content)

    def test_refresh_replaces_an_older_managed_block(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
            base = Path(tmp)
            agents_path = base / "codex" / "AGENTS.md"
            agents_path.parent.mkdir(parents=True)
            old_block = doctor.agents_md_wrap("已安装 Aegis 时：\n\n- 旧的中文默认。")
            agents_path.write_text("# Mine\n\n" + old_block, encoding="utf-8")
            content = self.apply(base)

        self.assertIn("# Mine", content)
        self.assertNotIn("旧的中文默认", content)
        self.assertIn(TEMPLATE_BLOCK, content)
        self.assertEqual(content.count(doctor.AGENTS_MD_BEGIN), 1)

    def test_hand_copied_prefixes_are_replaced_once_and_backed_up(self) -> None:
        copies = {
            "en-template": "# Aegis Global Routing Prefix\n\nIf Aegis is installed:\n\n- My older copy.\n",
            "zh-template": "# Aegis 全局路由前缀\n\n如果已安装 Aegis：\n\n- 我的旧拷贝。\n",
            "zh-doctor": "已安装 Aegis 时：\n\n- 早期 doctor 默认。\n",
        }
        for name, copy in copies.items():
            with self.subTest(name=name), tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
                base = Path(tmp)
                agents_path = base / "codex" / "AGENTS.md"
                agents_path.parent.mkdir(parents=True)
                agents_path.write_text("# Mine\n\nKeep me.\n\n" + copy + "\n# After\n", encoding="utf-8")
                result = doctor.apply_agents_md("auto", "off", agents_path, base / "state.json")
                content = agents_path.read_text(encoding="utf-8")
                backup = Path(result["backup"]).read_text(encoding="utf-8")
                self.assertTrue(result["replacedUserPrefix"])
                self.assertEqual(content.count("Aegis Global Routing Prefix"), 1)
                self.assertNotIn(copy.splitlines()[-1], content)
                self.assertIn(copy.splitlines()[-1], backup)
                self.assertIn("Keep me.", content)
                self.assertIn("# After", content)

    def test_missing_template_fails_before_writing(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-agents-") as tmp:
            base = Path(tmp)
            agents_path = base / "AGENTS.md"
            with patch.object(doctor, "method_pack_root", return_value=base / "no-pack"):
                with self.assertRaisesRegex(doctor.DoctorError, "routing template unavailable"):
                    doctor.apply_agents_md("auto", "off", agents_path, base / "state.json")
            self.assertFalse(agents_path.exists())


class CodexSetupTests(unittest.TestCase):
    def run_setup(self, base: Path, config_text: str | None = None) -> tuple[int, Path]:
        config = base / "config.toml"
        if config_text is not None:
            config.write_text(config_text, encoding="utf-8")
        agents = base / "codex-home" / "AGENTS.md"
        code = doctor.main([
            "codex-setup", "--json", "--config", str(config),
            "--agents-md", str(agents), "--agents-md-state", str(base / "state.json"),
        ])
        return code, agents

    def test_creates_missing_agents_md_without_writing_config(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-setup-") as tmp:
            base = Path(tmp)
            with patch("sys.stdout"):
                code, agents = self.run_setup(base)
            text = agents.read_text(encoding="utf-8")
            config_exists = (base / "config.toml").exists()
            backups = list(agents.parent.glob("AGENTS.md.bak-aegis-*"))

        self.assertEqual(code, 0)
        self.assertIn(TEMPLATE_BLOCK, text)
        self.assertIn("Aegis Activation Mode: auto.", text)
        self.assertFalse(config_exists)
        self.assertEqual(backups, [])

    def test_backs_up_existing_user_content_and_is_idempotent(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-setup-") as tmp:
            base = Path(tmp)
            agents = base / "codex-home" / "AGENTS.md"
            agents.parent.mkdir(parents=True)
            agents.write_text("# Mine\n\nKeep me.\n", encoding="utf-8")
            with patch("sys.stdout"):
                self.run_setup(base)
                first = agents.read_text(encoding="utf-8")
                self.run_setup(base)
            second = agents.read_text(encoding="utf-8")
            backups = list(agents.parent.glob("AGENTS.md.bak-aegis-*"))

        self.assertEqual(first, second)
        self.assertIn("Keep me.", second)
        self.assertEqual(second.count("Aegis Global Routing Prefix"), 1)
        self.assertEqual(len(backups), 1)

    def test_explicit_mode_is_projected(self) -> None:
        with tempfile.TemporaryDirectory(prefix="aegis-codex-setup-") as tmp:
            base = Path(tmp)
            with patch("sys.stdout"):
                code, agents = self.run_setup(base, 'activation_mode = "explicit"\n')
            text = agents.read_text(encoding="utf-8")

        self.assertEqual(code, 0)
        self.assertIn("Aegis Activation Mode: explicit.", text)

    def test_default_path_follows_codex_home(self) -> None:
        with patch.dict("os.environ", {"CODEX_HOME": "/tmp/custom-codex"}):
            path = doctor.default_agents_md_path()
        self.assertEqual(path, Path("/tmp/custom-codex") / "AGENTS.md")


if __name__ == "__main__":
    unittest.main()
