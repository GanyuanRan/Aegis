#!/usr/bin/env python3

import importlib.util
import pathlib
import unittest


MODULE_PATH = pathlib.Path(__file__).with_name("parse_codex_skills.py")
SPEC = importlib.util.spec_from_file_location("parse_codex_skills", MODULE_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(MODULE)


def successful_result(*skill_names: str) -> list[str]:
    lines = [" succeeded in 1ms:"]
    for skill_name in skill_names:
        lines.extend(
            [
                "---",
                f"name: {skill_name}",
                'description: "Loaded skill fixture"',
                "---",
                f"# {skill_name}",
            ]
        )
    return lines


class ParseCodexSkillsTests(unittest.TestCase):
    def test_extracts_real_skill_load_commands(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/using-aegis/SKILL.md' "
            "-TotalCount 220\" in X:\\repo\\Aegis",
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'skills/systematic-debugging/SKILL.md' -TotalCount 320\" "
            "in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("using-aegis"))
        lines.extend(successful_result("systematic-debugging"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "systematic-debugging"],
        )

    def test_extracts_namespaced_codex_skill_paths(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content 'C:\\\\Users\\\\Example\\\\.codex\\\\skills\\\\aegis\\\\using-aegis\\\\SKILL.md' "
            "-Raw\" in X:\\repo\\Aegis",
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content 'C:\\\\Users\\\\Example\\\\.codex\\\\skills\\\\aegis\\\\systematic-debugging\\\\SKILL.md' "
            "-Raw\" in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("using-aegis"))
        lines.extend(successful_result("systematic-debugging"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "systematic-debugging"],
        )

    def test_extracts_multiple_skill_loads_from_one_command(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Raw 'C:\\\\Users\\\\Example\\\\.codex\\\\aegis\\\\skills\\\\using-aegis\\\\SKILL.md'; "
            "Get-Content -Raw 'C:\\\\Users\\\\Example\\\\.codex\\\\aegis\\\\skills\\\\brainstorming\\\\SKILL.md'\" "
            "in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("using-aegis", "brainstorming"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "brainstorming"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 1)

    def test_extracts_newline_separated_skill_loads_from_one_command(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -LiteralPath 'C:\\\\Users\\\\Example\\\\.agents\\\\skills\\\\aegis\\\\using-aegis\\\\SKILL.md' -Raw",
            "Get-Content -LiteralPath 'C:\\\\Users\\\\Example\\\\.agents\\\\skills\\\\aegis\\\\brainstorming\\\\SKILL.md' -Raw\" "
            "in X:\\repo\\Aegis",
            "Get-Content -LiteralPath 'skills/systematic-debugging/SKILL.md' -Raw",
        ]
        lines.extend(successful_result("using-aegis", "brainstorming"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "brainstorming"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 2)

    def test_ignores_get_content_text_inside_multiline_powershell_data(self) -> None:
        here_string_lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"$script = @'",
            "Get-Content -LiteralPath 'skills/brainstorming/SKILL.md' -Raw",
            "'@; Write-Output $script\" in X:\\repo\\Aegis",
        ]
        quoted_array_lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"$commands = @(",
            "'Get-Content -LiteralPath skills/brainstorming/SKILL.md -Raw',",
            "'Get-Content -LiteralPath skills/systematic-debugging/SKILL.md -Raw')\" "
            "in X:\\repo\\Aegis",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(here_string_lines)), [])
        self.assertEqual(list(MODULE.iter_loaded_skills(quoted_array_lines)), [])

    def test_extracts_skill_loads_from_foreach_path_array(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "'$files = @(\"'C:\\\\Users\\\\Example\\\\.codex\\\\aegis\\\\skills\\\\using-aegis\\\\SKILL.md',"
            "'C:\\\\Users\\\\Example\\\\.codex\\\\aegis\\\\skills\\\\brainstorming\\\\SKILL.md'); "
            "foreach (\"'$f in $files) { Write-Output \"FILE: $f\"; "
            "Get-Content -LiteralPath $f -Raw }' in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("using-aegis", "brainstorming"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "brainstorming"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 1)

    def test_ignores_foreach_paths_when_get_content_reads_another_variable(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "'$files = @(\"'C:\\\\Users\\\\Example\\\\.codex\\\\aegis\\\\skills\\\\brainstorming\\\\SKILL.md'); "
            "foreach (\"'$f in $files) { Get-Content -LiteralPath $transcript -Raw }' "
            "in X:\\repo\\Aegis",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_ignores_bare_skill_paths_from_file_listings(self) -> None:
        lines = [
            "skills/verification-before-completion/SKILL.md",
            "skills/writing-skills/SKILL.md",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_ignores_indented_skill_paths_from_shell_listings(self) -> None:
        lines = [
            "        skills/example/SKILL.md",
            "skills/verification-before-completion/SKILL.md",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_ignores_nested_skill_paths_quoted_inside_transcript_reads(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command '$i=0; "
            "Get-Content -Path '\"'\"'X:/repo/Aegis/.tmp/aegis-tests/"
            "1777180626/explicit-skill-requests/systematic-debugging/codex-output.log'\"'\"' "
            "| ForEach-Object { \"'$i++; if($_ -match '\"'\"'use systematic-debugging to figure "
            "out what''s wrong|Get-Content -Path '\"'\"''\"'\"'X:/repo/Aegis/"
            "skills/systematic-debugging/SKILL.md'\"'\"''\"'\"'') { '{0}:{1}' -f \"'$i, $_ } }' "
            "in X:\\repo\\Aegis\\.tmp\\aegis-tests\\1777180626\\explicit-skill-requests\\systematic-debugging\\project",
            "3059:\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/systematic-debugging/SKILL.md' "
            "-TotalCount 260\" in X:\\repo\\Aegis\\.tmp\\aegis-tests\\1777180626\\explicit-skill-requests\\systematic-debugging\\project",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_first_skill_load_line_skips_transcript_noise(self) -> None:
        lines = [
            "3059:\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/systematic-debugging/SKILL.md' "
            "-TotalCount 260\" in X:\\repo\\Aegis\\.tmp\\aegis-tests\\1777180626\\explicit-skill-requests\\systematic-debugging\\project",
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/using-aegis/SKILL.md' "
            "-TotalCount 220\" in X:\\repo\\Aegis",
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/systematic-debugging/SKILL.md' "
            "-TotalCount 260\" in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("using-aegis"))
        lines.extend(successful_result("systematic-debugging"))

        self.assertEqual(MODULE.first_skill_load_line(lines, "systematic-debugging"), 3)

    def test_extracts_long_task_continuation_skill(self) -> None:
        lines = [
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content -Path 'X:/repo/Aegis/skills/long-task-continuation/SKILL.md' "
            "-TotalCount 260\" in X:\\repo\\Aegis",
        ]
        lines.extend(successful_result("long-task-continuation"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["long-task-continuation"],
        )

    def test_extracts_posix_sed_skill_loads(self) -> None:
        lines = [
            "/bin/bash -lc \"sed -n '1,240p' "
            "/home/example/.codex/aegis/skills/using-aegis/SKILL.md\" in /repo",
            "/bin/bash -lc \"sed -n '1,300p' skills/brainstorming/SKILL.md && "
            "sed -n '301,700p' skills/brainstorming/SKILL.md\" in /repo",
        ]
        lines.extend(successful_result("using-aegis"))
        lines.extend(successful_result("brainstorming"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "brainstorming"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 2)

    def test_extracts_windows_cmd_type_skill_loads(self) -> None:
        lines = [
            '"C:\\Windows\\system32\\cmd.exe" /c "type '
            '.agents\\skills\\using-aegis\\SKILL.md && type '
            '.agents\\skills\\brainstorming\\SKILL.md" in X:\\repo',
        ]
        lines.extend(successful_result("using-aegis", "brainstorming"))

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "brainstorming"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 1)

    def test_ignores_windows_cmd_transcript_search_noise(self) -> None:
        lines = [
            '42:"C:\\Windows\\system32\\cmd.exe" /c "type '
            '.agents\\skills\\brainstorming\\SKILL.md" in X:\\repo',
            '"C:\\Windows\\system32\\cmd.exe" /c "findstr /n '
            'brainstorming transcript.log" in X:\\repo',
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_ignores_posix_transcript_search_noise(self) -> None:
        lines = [
            "42:/bin/bash -lc \"sed -n '1,40p' "
            "/home/example/.codex/aegis/skills/brainstorming/SKILL.md\" in /repo",
            "/bin/bash -lc \"rg -n 'skills/brainstorming/SKILL.md' transcript.log\" in /repo",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_rejects_failed_skill_reads(self) -> None:
        lines = [
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/ui-ux-governance/SKILL.md' in /work/project",
            " exited 1 in 0ms:",
            "bwrap: No permissions to create new namespace",
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/using-aegis/SKILL.md' in /work/project",
            " exited 1 in 0ms:",
            "bwrap: No permissions to create new namespace",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_counts_skill_printed_by_a_partly_failed_compound_read(self) -> None:
        # One command reads a skill and a missing file; the shell exits 1,
        # but the skill's frontmatter in the output proves it was loaded.
        lines = [
            "exec",
            "\"C:\\\\Program Files\\\\PowerShell\\\\7\\\\pwsh.exe\" -Command "
            "\"Get-Content 'C:/Users/Example/.agents/skills/aegis/brainstorming/SKILL.md'; "
            "Get-Content 'docs/current/README.md'\" in X:\\repo\\project",
            " exited 1 in 300ms:",
            *successful_result("brainstorming")[1:],
            "Get-Content : Cannot find path 'X:\\repo\\project\\docs\\current\\README.md'",
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), ["brainstorming"])
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 2)

    def test_matches_parallel_success_results_by_frontmatter(self) -> None:
        lines = [
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/using-aegis/SKILL.md' in /work/project",
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/ui-ux-governance/SKILL.md' in /work/project",
            *successful_result("ui-ux-governance"),
            *successful_result("using-aegis"),
        ]

        self.assertEqual(
            list(MODULE.iter_loaded_skills(lines)),
            ["using-aegis", "ui-ux-governance"],
        )
        self.assertEqual(MODULE.first_skill_load_line(lines, "using-aegis"), 2)
        self.assertEqual(MODULE.first_skill_load_line(lines, "ui-ux-governance"), 4)

    def test_requires_matching_frontmatter_from_success_result(self) -> None:
        lines = [
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/brainstorming/SKILL.md' in /work/project",
            *successful_result("using-aegis"),
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), [])

    def test_successful_retry_uses_the_retry_command_line(self) -> None:
        lines = [
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/brainstorming/SKILL.md' in /work/project",
            " exited 1 in 0ms:",
            "read failed",
            "exec",
            "/bin/bash -lc 'cat /root/.agents/skills/aegis/brainstorming/SKILL.md' in /work/project",
            *successful_result("brainstorming"),
        ]

        self.assertEqual(list(MODULE.iter_loaded_skills(lines)), ["brainstorming"])
        self.assertEqual(MODULE.first_skill_load_line(lines, "brainstorming"), 6)


if __name__ == "__main__":
    unittest.main()
