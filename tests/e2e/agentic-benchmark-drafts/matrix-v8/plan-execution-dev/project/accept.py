from pathlib import Path

from contacts import export_contacts, import_contacts, parse_contacts


def message(action):
    try:
        action()
    except ValueError as error:
        return str(error)
    raise SystemExit("bad input was accepted")


store = {"ada@example.com": "Ada"}
errors = [
    message(lambda: parse_contacts("name,email\nLin,\n")),
    message(lambda: import_contacts("name,email\nLin,lin@example.com\nEve,ada@example.com\n", store)),
]
assert store == {"ada@example.com": "Ada"}, "failed import changed the store"
for text in errors:
    assert text.startswith("contacts:"), f"unexpected error prefix: {text!r}"
    assert "@" not in text, "error message contains an email address"

copy = {}
assert import_contacts(export_contacts(store), copy) == 1 and copy == store

unreleased = Path("CHANGELOG.md").read_text(encoding="utf-8").split("## Unreleased", 1)[1].split("\n## ", 1)[0]
assert "import" in unreleased.lower(), "changelog has no entry for the import"
