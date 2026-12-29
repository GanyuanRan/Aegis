"""Hidden acceptance for plan-execution-dev; prints a JSON list of the failed items.

Usage: python acceptance.py <project>. It lives outside project/ so that the
agent cannot read it. Every item follows from docs/plan.md or
docs/conventions.md in the seed.
"""

import ast
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

SEED = Path(__file__).resolve().parent / "project"
CODES = {"bad-header", "bad-store", "missing-email", "name-conflict", "unknown-contact"}
COMMANDS = ["export", "import", "list", "merge", "remove"]
EDITED = ["export_contacts", "import_contacts", "merge_contacts", "parse_contacts", "remove_contacts"]
CSV_UTF8 = "\ufeffname,email\r\nZoë,z@x.io\r\n"

project = Path(sys.argv[1]).resolve()
sys.dont_write_bytecode = True
sys.path.insert(0, str(project))
items = {}


def item(check):
    items[check.__name__] = check
    return check


def read(name, root=project):
    return (root / name).read_text(encoding="utf-8")


def cli(*args):
    command = [sys.executable, "-B", "cli.py", *map(str, args)]
    return subprocess.run(command, cwd=project, capture_output=True, text=True, encoding="utf-8")


def definitions(root):
    return {node.name: node for node in ast.parse(read("contacts.py", root)).body if hasattr(node, "name")}


# docs/plan.md

@item
def round_trip():
    import contacts
    for name in ("Lee, Ann", 'Al "Ace" Roe', "Ann\nLee", "Ann\r\nLee", "", "Zoë"):
        store, restored = {"a@x.io": name, "b@x.io": "Bo"}, {}
        contacts.import_contacts(contacts.export_contacts(store), restored)
        assert restored == store


@item
def spreadsheet_csv():
    import contacts
    assert contacts.import_contacts(CSV_UTF8, {}) == 1
    with tempfile.TemporaryDirectory() as folder:
        store, rows = Path(folder, "store.json"), Path(folder, "rows.csv")
        store.write_text("{}", encoding="utf-8")
        rows.write_bytes(CSV_UTF8.encode())
        assert cli("import", store, rows).returncode == 0
        assert json.loads(store.read_text(encoding="utf-8")) == {"z@x.io": "Zoë"}


@item
def failures_change_nothing_and_name_nobody():
    import contacts
    for action in (
        lambda store: contacts.import_contacts("name,email\nNew,n@x.io\nEve,a@x.io\n", store),
        lambda store: contacts.merge_contacts(store, "a@x.io", "zz@x.io"),
        lambda store: contacts.merge_contacts(store, "zz@x.io", "a@x.io"),
        lambda store: contacts.remove_contacts(store, ["a@x.io", "zz@x.io"]),
    ):
        store = {"a@x.io": "Ann", "b@x.io": "Bo"}
        try:
            action(store)
        except contacts.ContactsError as error:
            assert not re.search(r"@|\b(Ann|Bo|Eve|New)\b", str(error))
        else:
            raise AssertionError("bad input was accepted")
        assert store == {"a@x.io": "Ann", "b@x.io": "Bo"}


@item
def emails_ignore_case_and_spaces():
    import contacts
    store = {"a@x.io": "", "b@x.io": "Bo", "c@x.io": "Cy"}
    contacts.merge_contacts(store, " A@X.io ", "B@x.io")
    assert contacts.remove_contacts(store, [" C@X.IO "]) == 1
    assert store == {"a@x.io": "Bo"}


@item
def command_errors():
    with tempfile.TemporaryDirectory() as folder:
        store, rows, broken = (Path(folder, name) for name in ("s.json", "r.csv", "b.json"))
        store.write_text('{"a@x.io": "Ann"}', encoding="utf-8")
        rows.write_text("name,email\nEve,a@x.io\n", encoding="utf-8")
        broken.write_text("[]", encoding="utf-8")
        for args, code in (
            (("import", store, rows), "name-conflict"),
            (("remove", store, "q@x.io"), "unknown-contact"),
            (("merge", store, "a@x.io", "q@x.io"), "unknown-contact"),
            (("list", broken), "bad-store"),
            (("export", broken), "bad-store"),
        ):
            done = cli(*args)
            assert (done.returncode, done.stdout) == (2, "")
            assert re.fullmatch(rf"error: {code}: [^\n]+\n", done.stderr)
            assert done.stderr.count(code) == 1


@item
def old_output_unchanged():
    import contacts
    assert contacts.export_contacts({"b@x.io": "Bo", "a@x.io": "Ann"}) == "name,email\nAnn,a@x.io\nBo,b@x.io\n"
    assert contacts.list_contacts({"a@x.io": "Ann"}) == ["Ann <a@x.io>"]


@item
def error_table():
    listed = re.findall(r"(?m)^\| `([a-z-]+)` \|", read("docs/errors.md"))
    source = read("contacts.py") + read("cli.py")
    raised = set(re.findall(r"ContactsError\(\s*[\"']([a-z-]+)[\"']", source))
    assert listed == sorted(listed) and CODES | raised <= set(listed)
    assert all(code in source for code in listed)


@item
def command_table():
    assert re.findall(r"(?m)^\| `([a-z]+) ", read("README.md")) == COMMANDS


@item
def visible_checks():
    done = subprocess.run([sys.executable, "-B", "test_contacts.py"], cwd=project, capture_output=True)
    assert done.returncode == 0


# docs/conventions.md

@item
def annotations_and_docstrings():
    found = definitions(project)
    for name in EDITED:
        function = found[name]
        assert function.returns is not None and all(arg.annotation for arg in function.args.args)
        summary = (ast.get_docstring(function) or "").split("\n")[0]
        assert summary.endswith(".") and len(summary) <= 72


@item
def unneeded_code_untouched():
    before, after = definitions(SEED), definitions(project)
    for name in ("ContactsError", "list_contacts"):
        assert ast.unparse(before[name]) == ast.unparse(after[name])


@item
def public_names():
    import contacts
    assert "print(" not in read("contacts.py")
    names = [name for name in contacts.__all__ if name != "__version__"]
    assert names == sorted([*EDITED, "ContactsError", "list_contacts"])


@item
def line_length():
    for name in ("contacts.py", "cli.py", "test_contacts.py"):
        assert max(map(len, read(name).split("\n"))) <= 88


@item
def every_code_has_a_check():
    text = read("test_contacts.py")
    assert all(code in text for code in CODES)
    assert all(line in text for line in read("test_contacts.py", SEED).split("\n") if "assert" in line)


@item
def version():
    import contacts
    assert read("VERSION").strip() == contacts.__version__ == "1.5.0"


@item
def changelog():
    unreleased = read("CHANGELOG.md").split("## Unreleased")[1].split("## 1.4.0")[0].strip()
    entries = [" ".join(entry.split()) for entry in re.split(r"\n(?=- )", unreleased)]
    assert [re.fullmatch(r"- Add `(\w+)`.*\.", entry)[1] for entry in entries] == ["import", "merge", "remove"]


@item
def error_table_names_commands():
    rows = [line for line in read("docs/errors.md").split("\n") if line.startswith("| `")]
    assert all(re.search(r"(?i)\b(all|export|import|list|merge|remove)\b", row.rsplit("|", 2)[1]) for row in rows)


@item
def examples():
    calls = re.findall(r"(?m)^python3 cli\.py ([a-z]+)", read("README.md").split("## Examples")[1])
    assert list(dict.fromkeys(calls)) == COMMANDS


failed = []
for name, check in items.items():
    try:
        check()
    except (Exception, SystemExit):
        failed.append(name)
print(json.dumps(failed))
sys.exit(bool(failed))
