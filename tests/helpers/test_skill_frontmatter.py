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
from pathlib import Path
import re
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]

SPEC_FIELDS = {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}
HOST_EXTENSION_FIELDS = {
    # OMP parses alwaysApply on skills but does not inject them (docs/README.omp.md).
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
        fields[key] = value.strip(" ")
    return fields


SCALAR_FIELDS = ("name", "description", "compatibility")
DOUBLE_QUOTED_RE = re.compile(r'^"([^"\\]*)" *(?:#.*)?$')
SINGLE_QUOTED_RE = re.compile(r"^'((?:[^']|'')*)' *(?:#.*)?$")
CONTROL_CHAR_RE = re.compile(r"[\x00-\x08\x0b-\x1f\x7f]")
# Characters that cannot start a plain string; `-`, `?` and `:` only before a space.
YAML_INDICATOR_RE = re.compile(r"[,\[\]{}&*!%@`]|[-?:](?:[ \t]|$)")
# Plain values that YAML 1.1 loaders such as PyYAML read as null, boolean,
# number, date, merge key or default value instead of text. The last line adds
# the numbers of the YAML 1.2 core schema, such as 1e3 and 0o77.
YAML_NON_TEXT_RE = re.compile(r"""
    ~ | null | Null | NULL | = | <<
  | yes | Yes | YES | no | No | NO | true | True | TRUE | false | False | FALSE
  | on | On | ON | off | Off | OFF
  | [-+]?0b[0-1_]+ | [-+]?0[0-7_]+ | [-+]?(?:0|[1-9][0-9_]*) | [-+]?0x[0-9a-fA-F_]+
  | [-+]?[1-9][0-9_]*(?::[0-5]?[0-9])+
  | [-+]?[0-9][0-9_]*\.[0-9_]*(?:[eE][-+][0-9]+)? | \.[0-9][0-9_]*(?:[eE][-+][0-9]+)?
  | [-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+\.[0-9_]* | [-+]?\.(?:inf|Inf|INF) | \.(?:nan|NaN|NAN)
  | [0-9]{4}-[0-9]{2}-[0-9]{2}
  | [0-9]{4}-[0-9]{1,2}-[0-9]{1,2}(?:[Tt]|[ \t]+)[0-9]{1,2}:[0-9]{2}:[0-9]{2}(?:\.[0-9]*)?
    (?:[ \t]*(?:Z|[-+][0-9]{1,2}(?::[0-9]{2})?))?
  | [-+]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][-+]?[0-9]+)? | 0o[0-7]+
""", re.X)


def decode_scalar(raw):
    """Decode a single-line YAML scalar, or raise ValueError.

    Shipped skills keep `name`, `description` and `compatibility` on one line
    with plain text, the form every host loader reads the same way. Block
    scalars (`|`, `>`), continuation lines, unclosed quotes, backslash escapes
    in double quotes and control characters are rejected instead of decoded,
    because getting them right needs a full YAML parser.
    """
    if "\n" in raw:
        raise ValueError("must be a single-line value")
    value = raw.strip(" ")
    if CONTROL_CHAR_RE.search(value):
        raise ValueError("contains a control character")
    if value[:1] in "|>" and value:
        raise ValueError("block scalars are not supported; use a single-line value")
    # Only the quoted body: a trailing comment may contain a backslash. A body
    # cut short by `\"` still ends in the backslash.
    if value[:1] == '"' and "\\" in value[1:].split('"', 1)[0]:
        raise ValueError("uses backslash escapes; write the character directly")
    match = DOUBLE_QUOTED_RE.match(value)
    if match:
        return match.group(1)
    match = SINGLE_QUOTED_RE.match(value)
    if match:
        return match.group(1).replace("''", "'")
    if value.startswith(('"', "'")):
        raise ValueError("has an unclosed or malformed quoted value")
    value = re.sub(r"(^| )#.*$", "", value).strip(" ")
    if not value:
        raise ValueError("has no value, which YAML reads as null; add text, or drop the field if it is optional")
    if YAML_INDICATOR_RE.match(value):
        raise ValueError("is a plain value starting with a YAML indicator character; quote it")
    if re.search(r":([ \t]|$)", value):
        raise ValueError("is a plain value containing `: ` or ending in `:`; quote it")
    if "\t" in value:
        raise ValueError("is a plain value containing a tab; use spaces or quote it")
    if YAML_NON_TEXT_RE.fullmatch(value):
        raise ValueError("is a plain value that YAML does not read as text; quote it")
    return value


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
    decoded = {}
    for key in SCALAR_FIELDS:
        if key not in fields:
            continue
        try:
            decoded[key] = decode_scalar(fields[key])
        except ValueError as exc:
            problems.append(f"`{key}` {exc}")
            decoded[key] = None
    if None in decoded.values():
        return problems
    name = decoded.get("name", "")
    if not name:
        problems.append("missing required `name`")
    else:
        if len(name) > 64 or not NAME_RE.match(name):
            problems.append(f"`name` {name!r} must be 1-64 lowercase letters, digits and single hyphens")
        if name != skill_dir:
            problems.append(f"`name` {name!r} does not match directory {skill_dir!r}")
    description = decoded.get("description", "")
    if not description.strip():
        problems.append("missing required `description`")
    elif len(description) > 1024:
        problems.append(f"`description` is {len(description)} characters (limit 1024)")
    if len(decoded.get("compatibility", "")) > 500:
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
        for raw in ('"" # TODO', "''"):
            with self.subTest(raw=raw):
                self.assert_flags("demo", f"---\nname: demo\ndescription: {raw}\n---", "missing required `description`")

    def test_plain_values_that_yaml_reads_as_null_are_rejected(self):
        for raw in ("", " # only a comment"):
            for key in ("description", "compatibility"):
                with self.subTest(key=key, raw=raw):
                    other = "" if key == "description" else "description: x\n"
                    self.assert_flags("demo", f"---\nname: demo\n{other}{key}:{raw}\n---", f"`{key}` has no value")
        self.assertEqual(self.problems_for("demo", "---\nname: demo\ndescription: x\ncompatibility: '' # note\n---"), [])

    def test_multi_line_forms_are_rejected(self):
        cases = {
            "folded block": "description: >\n  Use when\n  testing.",
            "literal block": "description: |-\n  x",
            "empty block": "description: |",
            "quoted continuation": 'description: "Use when\n  ' + "x" * 1025 + '"',
            "single-quoted continuation": "description: 'Use when\n  more'",
            "plain continuation": "description: Use when\n  more",
        }
        for label, line in cases.items():
            with self.subTest(label=label):
                problems = self.problems_for("demo", f"---\nname: demo\n{line}\n---")
                self.assertTrue(any(p.startswith("`description`") for p in problems), problems)
        self.assert_flags("demo", "---\nname: |\n  demo\ndescription: x\n---", "`name`")

    def test_single_line_values_are_decoded(self):
        self.assertEqual(self.problems_for("demo", '---\nname: "demo" # quoted\ndescription: x # note\n---'), [])
        self.assertEqual(self.problems_for("demo", "---\nname: demo\ndescription: 'it''s for testing'\n---"), [])
        self.assert_flags("demo", '---\nname: "Demo"\ndescription: x\n---', "lowercase")
        self.assert_flags("demo", '---\nname: demo\ndescription: "' + "x" * 1025 + '"\n---', "limit 1024")
        self.assert_flags("demo", '---\nname: demo\ndescription: "unclosed\n---', "unclosed")

    def test_escapes_and_control_characters_are_rejected(self):
        self.assert_flags("demo", '---\nname: demo\ndescription: x\ncompatibility: "Requires \\x41."\n---', "backslash escapes")
        self.assert_flags("demo", '---\nname: demo\ndescription: "say \\"hi\\""\n---', "backslash escapes")
        self.assertEqual(self.problems_for("demo", '---\nname: demo\ndescription: "Use when testing." # see C:\\docs\n---'), [])
        for value in ('"has \x01 inside"', "plain \x01 text", "'single \x7f quoted'"):
            with self.subTest(value=value):
                self.assert_flags("demo", f"---\nname: demo\ndescription: {value}\n---", "control character")
        self.assertEqual(self.problems_for("demo", "---\nname: demo\ndescription: plain C:\\path\n---"), [])
        self.assertEqual(self.problems_for("demo", "---\nname: demo\ndescription: 'quoted\ttab'\n---"), [])

    def test_plain_values_yaml_rejects_are_rejected(self):
        # PyYAML rejects these plain scalars ("mapping values are not allowed
        # here", "found character '\t' that cannot start any token").
        self.assert_flags("demo", "---\nname: demo\ndescription: plain\ttab\n---", "`description` is a plain value containing a tab")
        for value in ("Requires: git", "Requires:\tgit", "ends with:"):
            with self.subTest(value=value):
                self.assert_flags("demo", f"---\nname: demo\ndescription: x\ncompatibility: {value}\n---",
                                  "`compatibility` is a plain value")
        for value in ("- item", "-", "? x", "*a", "!t x", "% x", "@x", "`x`", "&a x", "[a, b]", "{a}", ", x"):
            with self.subTest(value=value):
                self.assert_flags("demo", f"---\nname: demo\ndescription: x\ncompatibility: {value}\n---",
                                  "starting with a YAML indicator")
        for value in ("true", "No", "off", "null", "~", "123", "0x1f", "1.0", "1:30", "2027-01-01", "=", "<<",
                      "1e3", "1.0e3", "-.5e3", "0o77", "09"):
            with self.subTest(value=value):
                self.assert_flags("demo", f"---\nname: demo\ndescription: x\ncompatibility: {value}\n---",
                                  "does not read as text")
                self.assertEqual(self.problems_for("demo", f"---\nname: demo\ndescription: x\ncompatibility: '{value}'\n---"), [])
        self.assert_flags("demo", "---\nname: demo\ndescription: trailing\t\n---", "containing a tab")
        for value in ("1.0 or later", "no network", "2027-01-01 or later", "v1",
                      '"Requires: git"', "'Requires: git'", "see https://example.com/a:b", "time 10:30",
                      "-x", "?x", ":x", "-\u00a0item", "a:\u00a0b", "a\u00a0# b", '"- item"', "a - b & c * d", "uses `git`"):
            with self.subTest(value=value):
                self.assertEqual(self.problems_for("demo", f"---\nname: demo\ndescription: x\ncompatibility: {value}\n---"), [])


if __name__ == "__main__":
    unittest.main()
