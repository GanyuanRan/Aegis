"""Check every shipped skill's frontmatter against the Agent Skills specification.

Specification: https://agentskills.io/specification
- `name`: required, at most 64 characters, lowercase letters, digits and
  hyphens, no leading, trailing or consecutive hyphens, equal to the skill's
  directory name.
- `description`: required, non-empty, at most 1024 characters.
- `compatibility`: optional, at most 500 characters.
- Other defined fields: `license`, `metadata`, `allowed-tools`.

Fields outside the specification must be listed in HOST_EXTENSION_FIELDS with
the host that reads them, so a new field is a reviewed decision rather than an
accident that strict loaders may reject.
"""
import json
from pathlib import Path
import re
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]

SPEC_FIELDS = {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}
HOST_EXTENSION_FIELDS = {
    # OMP injects an alwaysApply skill into the system prompt (docs/README.omp.md).
    "alwaysApply": {"using-aegis"},
}
NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def parse_frontmatter(text):
    """Return top-level `key -> raw value` pairs, or None without frontmatter.

    Skills use flat scalar frontmatter; an indented line continues the
    previous key (for example a `metadata` mapping) and is kept with it.
    """
    match = re.match(r"^---\r?\n(.*?)\r?\n---\r?\n", text, re.S)
    if not match:
        return None
    fields = {}
    key = None
    for line in match.group(1).splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line[0] in " \t" and key:
            fields[key] += "\n" + line
            continue
        head, sep, value = line.partition(":")
        if not sep:
            raise ValueError(f"unparsed frontmatter line: {line!r}")
        key = head.strip()
        if key in fields:
            raise ValueError(f"duplicate frontmatter key: {key}")
        fields[key] = value.strip()
    return fields


BLOCK_INDICATOR_RE = re.compile(r"^[|>][+-]?$")


def decode_scalar(raw):
    """Decode a flat YAML scalar as a loader would see it.

    Handles quoted values with a trailing comment, block scalars (`|`, `>`)
    whose text sits on the continuation lines, and plain values with a trailing
    comment. That covers the forms skill frontmatter uses; anything else is
    returned as written.
    """
    first, *rest = raw.split("\n")
    first = first.strip()
    rest = [line.strip() for line in rest]
    if first[:1] == '"':
        end = 1
        while end < len(first) and (first[end] != '"' or first[end - 1] == "\\"):
            end += 1
        try:
            return json.loads(first[: end + 1])
        except ValueError:
            return first[1:end]
    if first[:1] == "'":
        match = re.match(r"'((?:[^']|'')*)'", first)
        return match.group(1).replace("''", "'") if match else first[1:]
    first = re.sub(r"(^|\s)#.*$", "", first).strip()
    if BLOCK_INDICATOR_RE.match(first):
        return ("\n" if first[0] == "|" else " ").join(line for line in rest if line).strip()
    return " ".join([first, *rest]).strip()


def skill_problems(skill_file):
    """List specification problems for one SKILL.md path."""
    try:
        fields = parse_frontmatter(skill_file.read_text(encoding="utf-8"))
    except ValueError as exc:
        return [str(exc)]
    if fields is None:
        return ["missing YAML frontmatter"]
    problems = []
    skill_dir = skill_file.parent.name
    for key in fields:
        if key in SPEC_FIELDS:
            continue
        allowed = HOST_EXTENSION_FIELDS.get(key)
        if allowed is None:
            problems.append(f"field {key!r} is not in the Agent Skills specification or HOST_EXTENSION_FIELDS")
        elif skill_dir not in allowed:
            problems.append(f"host extension field {key!r} is not approved for this skill")
    name = decode_scalar(fields.get("name", ""))
    if not name:
        problems.append("missing required `name`")
    else:
        if len(name) > 64 or not NAME_RE.match(name):
            problems.append(f"`name` {name!r} must be 1-64 lowercase letters, digits and single hyphens")
        if name != skill_dir:
            problems.append(f"`name` {name!r} does not match directory {skill_dir!r}")
    description = decode_scalar(fields.get("description", ""))
    if not description.strip():
        problems.append("missing required `description`")
    elif len(description) > 1024:
        problems.append(f"`description` is {len(description)} characters (limit 1024)")
    if "compatibility" in fields and len(decode_scalar(fields["compatibility"])) > 500:
        problems.append("`compatibility` exceeds 500 characters")
    return problems


class ShippedSkillFrontmatterTests(unittest.TestCase):
    def test_every_skill_meets_the_specification(self):
        skill_files = sorted((ROOT / "skills").glob("*/SKILL.md"))
        self.assertTrue(skill_files, "no skills/*/SKILL.md discovered")
        report = {
            path.relative_to(ROOT).as_posix(): problems
            for path in skill_files
            if (problems := skill_problems(path))
        }
        self.assertEqual(report, {}, "skill frontmatter problems")


class CheckerControlTests(unittest.TestCase):
    """The checker has to be able to fail; prove each rule on a bad fixture."""

    def problems_for(self, directory, frontmatter):
        with tempfile.TemporaryDirectory(prefix="aegis-frontmatter-") as tmp:
            skill_file = Path(tmp) / directory / "SKILL.md"
            skill_file.parent.mkdir()
            skill_file.write_text(frontmatter + "\n# Body\n", encoding="utf-8")
            return skill_problems(skill_file)

    def assert_flags(self, directory, frontmatter, fragment):
        problems = self.problems_for(directory, frontmatter)
        self.assertTrue(any(fragment in p for p in problems), problems)

    def test_valid_fixture_passes(self):
        self.assertEqual(self.problems_for("demo-skill", '---\nname: demo-skill\ndescription: "Use when testing."\n---'), [])

    def test_missing_frontmatter(self):
        self.assert_flags("demo", "# no frontmatter", "missing YAML frontmatter")

    def test_bad_name(self):
        self.assert_flags("Demo--Skill", "---\nname: Demo--Skill\ndescription: x\n---", "lowercase")

    def test_name_directory_mismatch(self):
        self.assert_flags("other", "---\nname: demo\ndescription: x\n---", "does not match directory")

    def test_long_description(self):
        self.assert_flags("demo", "---\nname: demo\ndescription: " + "x" * 1025 + "\n---", "limit 1024")

    def test_unknown_field(self):
        self.assert_flags("demo", "---\nname: demo\ndescription: x\nversion: 1\n---", "'version'")

    def test_host_extension_outside_approved_skill(self):
        self.assert_flags("demo", "---\nname: demo\ndescription: x\nalwaysApply: true\n---", "not approved")

    def test_values_that_decode_to_empty_are_rejected(self):
        for raw in (">", "|", '"" # TODO', "''", "# only a comment"):
            with self.subTest(raw=raw):
                self.assert_flags("demo", f"---\nname: demo\ndescription: {raw}\n---", "missing required `description`")

    def test_decoded_values_are_validated(self):
        self.assertEqual(self.problems_for("demo", "---\nname: demo\ndescription: >\n  Use when\n  testing.\n---"), [])
        self.assertEqual(self.problems_for("demo", '---\nname: "demo" # quoted\ndescription: x # note\n---'), [])
        self.assert_flags("demo", "---\nname: demo\ndescription: >\n  " + "x" * 1025 + "\n---", "limit 1024")
        self.assert_flags("demo", '---\nname: "Demo"\ndescription: x\n---', "lowercase")


if __name__ == "__main__":
    unittest.main()
