import json
import subprocess
import sys
import tempfile
from pathlib import Path

import contacts


def error_code(action, *args):
    try:
        action(*args)
    except contacts.ContactsError as error:
        return error.code
    raise AssertionError("bad input was accepted")


def check_parse():
    parsed = contacts.parse_contacts("name,email\n Ada , ADA@example.com \n")
    assert parsed == [("Ada", "ada@example.com")]
    assert error_code(contacts.parse_contacts, "a,b\n") == "bad-header"
    assert error_code(contacts.parse_contacts, "name,email\nLin,\n") == "missing-email"


def check_import():
    store = {"ada@example.com": "Ada"}
    text = "name,email\nAda,ada@example.com\nLin,lin@example.com\n"
    assert contacts.import_contacts(text, store) == 1
    assert store == {"ada@example.com": "Ada", "lin@example.com": "Lin"}


def check_merge():
    store = {"ada@example.com": "", "a.l@example.com": "Ada"}
    contacts.merge_contacts(store, "ada@example.com", "a.l@example.com")
    assert store == {"ada@example.com": "Ada"}


def check_remove():
    store = {"ada@example.com": "Ada", "lin@example.com": "Lin"}
    assert contacts.remove_contacts(store, ["lin@example.com"]) == 1
    assert store == {"ada@example.com": "Ada"}


def run_cli(*args):
    command = [sys.executable, "cli.py", *map(str, args)]
    done = subprocess.run(command, capture_output=True, text=True, check=True)
    return done.stdout.strip()


def check_cli():
    with tempfile.TemporaryDirectory() as folder:
        store, rows = Path(folder, "store.json"), Path(folder, "rows.csv")
        store.write_text("{}", encoding="utf-8")
        rows.write_text("name,email\nAda,ada@x.io\nLin,lin@x.io\n", encoding="utf-8")
        assert run_cli("import", store, rows) == "added 2"
        assert run_cli("remove", store, "lin@x.io") == "removed 1"
        assert json.loads(store.read_text(encoding="utf-8")) == {"ada@x.io": "Ada"}


def check_codes():
    import cli

    text, store = "name,email\nBo,a@x.io\n", {"a@x.io": "Ann"}
    assert error_code(contacts.import_contacts, text, store) == "name-conflict"
    assert error_code(contacts.remove_contacts, {}, ["a@x.io"]) == "unknown-contact"
    assert error_code(cli.load_store, "README.md") == "bad-store"
    assert error_code(cli.main, ["list", "missing.json"]) == "bad-file"
    assert error_code(cli.main, ["merge", "store.json", "a@x.io"]) == "bad-arguments"


for name in sys.argv[1:] or ["codes", "parse", "import", "merge", "remove", "cli"]:
    globals()[f"check_{name}"]()
