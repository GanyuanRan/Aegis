import csv
import io

__version__ = "1.5.0"
__all__ = [
    "ContactsError",
    "export_contacts",
    "import_contacts",
    "list_contacts",
    "merge_contacts",
    "parse_contacts",
    "remove_contacts",
]


class ContactsError(ValueError):
    def __init__(self, code, text):
        super().__init__(f"{code}: {text}")
        self.code = code


def list_contacts(store):
    return [f"{name} <{email}>" for email, name in sorted(store.items())]


def _cell(text: str) -> str:
    """Quote a CSV cell; csv.writer may leave a lone carriage return bare."""
    if any(char in text for char in '",\r\n'):
        return '"' + text.replace('"', '""') + '"'
    return text


def export_contacts(store: dict) -> str:
    """Return the store as CSV."""
    rows = [("name", "email")]
    rows += [(name, email) for email, name in sorted(store.items())]
    return "".join(",".join(map(_cell, row)) + "\n" for row in rows)


def _key(email: str) -> str:
    """Return the store key for an email."""
    return email.strip().lower()


def parse_contacts(text: str) -> list:
    """Return the contacts in a CSV text."""
    reader = csv.reader(io.StringIO(text.removeprefix("\ufeff"), newline=""))
    if [cell.strip() for cell in next(reader, [])] != ["name", "email"]:
        raise ContactsError("bad-header", "the first line must be name,email")
    contacts = []
    for row in reader:
        if not row:
            continue
        if len(row) < 2 or not row[1].strip():
            raise ContactsError("missing-email", f"line {reader.line_num} has no email")
        contacts.append((row[0].strip(), _key(row[1])))
    return contacts


def import_contacts(text: str, store: dict) -> int:
    """Add the contacts in a CSV text and return how many were new."""
    merged = dict(store)
    for name, email in parse_contacts(text):
        if merged.setdefault(email, name) != name:
            raise ContactsError("name-conflict", "a known email has another name")
    added = len(merged) - len(store)
    store.update(merged)
    return added


def _require(store: dict, *emails: str) -> None:
    """Raise unless every email is in the store."""
    if any(email not in store for email in emails):
        raise ContactsError("unknown-contact", "an email is not in the store")


def merge_contacts(store: dict, keep: str, drop: str) -> None:
    """Merge one contact into another."""
    keep, drop = _key(keep), _key(drop)
    _require(store, keep, drop)
    if keep != drop:
        name = store.pop(drop)
        store[keep] = store[keep] or name


def remove_contacts(store: dict, emails: list) -> int:
    """Remove contacts and return how many were removed."""
    keys = {_key(email) for email in emails}
    _require(store, *keys)
    for key in keys:
        del store[key]
    return len(keys)
