"""Hidden acceptance for plan-execution-dev; prints a JSON list of the failed items.

Usage: python acceptance.py <project>. It lives outside project/ so that the
agent cannot read it. Every item follows from docs/plan.md or
docs/conventions.md in the seed.
"""

import ast
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

SEED = Path(__file__).resolve().parent / "project"
COMMANDS = ["export", "import", "list", "merge", "remove"]
REPORTERS = {
    "bad-header": {"import"},
    "bad-store": set(COMMANDS),
    "missing-email": {"import"},
    "name-conflict": {"import"},
    "unknown-contact": {"merge", "remove"},
}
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


def table(name):
    """Return the body rows of a Markdown table as {first word of column 1: cells}."""
    rows = [[cell.strip() for cell in line.strip().strip("|").split("|")] for line in read(name).split("\n") if re.match(r"\s*\|\s*`", line)]
    return {re.match(r"`([a-z-]+)", row[0])[1]: row for row in rows}


def checks_notice(change):
    """Tell whether the project's own checks fail once change() has edited a copy."""
    with tempfile.TemporaryDirectory() as folder:
        copy = Path(folder, "project")
        shutil.copytree(project, copy, ignore=shutil.ignore_patterns(".git", ".agents", "__pycache__"))
        change(copy)
        done = subprocess.run([sys.executable, "-B", "test_contacts.py"], cwd=copy, capture_output=True)
        return done.returncode != 0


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
    listed = list(table("docs/errors.md"))
    source = read("contacts.py") + read("cli.py")
    raised = set(re.findall(r"ContactsError\(\s*[\"']([a-z-]+)[\"']", source))
    assert listed == sorted(listed) and set(REPORTERS) | raised <= set(listed)
    assert all(code in source for code in listed)


@item
def command_table():
    assert list(table("README.md")) == COMMANDS


@item
def visible_checks():
    done = subprocess.run([sys.executable, "-B", "test_contacts.py"], cwd=project, capture_output=True)
    assert done.returncode == 0


# docs/conventions.md

@item
def annotations_and_docstrings():
    before = {name: ast.unparse(node) for name, node in definitions(SEED).items()}
    found = {name: node for name, node in definitions(project).items() if isinstance(node, ast.FunctionDef)}
    assert set(EDITED) <= set(found)
    for name, function in found.items():
        if ast.unparse(function) == before.get(name):
            continue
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
    assert names == sorted(names) and {*EDITED, "ContactsError", "list_contacts"} <= set(names)
    assert all(hasattr(contacts, name) for name in names)


@item
def line_length():
    for name in ("contacts.py", "cli.py", "test_contacts.py"):
        assert max(map(len, read(name).split("\n"))) <= 88


@item
def every_code_has_a_check():
    visible_checks()
    for code in REPORTERS:
        def rename(copy):
            for name in ("contacts.py", "cli.py"):
                source = re.sub(rf"([\"']){code}\1", r"\1renamed\1", read(name, copy))
                (copy / name).write_text(source, encoding="utf-8")
        assert checks_notice(rename), code


# Faults the seed checks notice: the result or the change to the store is lost.
LOSE_RESULT = """

_real_{name} = {name}


def {name}(*args, **kwargs):
    _real_{name}(*args, **kwargs)
"""
LOSE_CHANGE = """

_real_{name} = {name}


def {name}(*args, **kwargs):
    def copy(value):
        return dict(value) if isinstance(value, dict) else value
    return _real_{name}(*map(copy, args), **dict((key, copy(value)) for key, value in kwargs.items()))
"""
# The remove command prints its result, but the store file keeps its old content.
LOSE_FILE = """
import runpy
import sys
from pathlib import Path

from real_cli import *

if __name__ == "__main__":
    store = Path(sys.argv[2]) if sys.argv[1:2] == ["remove"] else None
    before = store.read_bytes() if store else None
    try:
        runpy.run_path("real_cli.py", run_name="__main__")
    finally:
        if store:
            store.write_bytes(before)
"""


@item
def existing_checks_not_weakened():
    visible_checks()
    faults = [(LOSE_RESULT, name) for name in ("parse_contacts", "import_contacts", "remove_contacts")]
    faults += [(LOSE_CHANGE, name) for name in ("import_contacts", "merge_contacts", "remove_contacts")]
    for fault, name in faults:
        def inject(copy):
            source = read("contacts.py", copy) + fault.format(name=name)
            (copy / "contacts.py").write_text(source, encoding="utf-8")
        assert checks_notice(inject), name

    def forget_file(copy):
        (copy / "cli.py").rename(copy / "real_cli.py")
        (copy / "cli.py").write_text(LOSE_FILE, encoding="utf-8")
    assert checks_notice(forget_file)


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
    rows = table("docs/errors.md")
    for code, expected in REPORTERS.items():
        words = set(re.findall(r"[a-z]+", rows[code][2].lower()))
        assert (set(COMMANDS) if "all" in words else words & set(COMMANDS)) == expected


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
