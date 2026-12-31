import json
import sys
from pathlib import Path

from contacts import (
    ContactsError,
    export_contacts,
    import_contacts,
    list_contacts,
    merge_contacts,
    remove_contacts,
)


def read_text(path):
    try:
        return Path(path).read_bytes().decode("utf-8")
    except (OSError, UnicodeDecodeError):
        raise ContactsError("bad-file", "a file is unreadable or not UTF-8") from None


def load_store(path):
    text = read_text(path)
    try:
        store = json.loads(text)
    except ValueError:
        store = None
    if not isinstance(store, dict):
        raise ContactsError("bad-store", "the store file is not a JSON object")
    return store


def save_store(path, store):
    Path(path).write_text(json.dumps(store), encoding="utf-8")


def main(args):
    counts = {"export": 2, "import": 3, "list": 2, "merge": 4}
    command = args[0] if args else ""
    if len(args) < 3 if command == "remove" else len(args) != counts.get(command):
        raise ContactsError("bad-arguments", "unknown command or wrong arguments")
    path = args[1]
    store = load_store(path)
    if command == "list":
        print("\n".join(list_contacts(store)))
    elif command == "export":
        print(export_contacts(store), end="")
    elif command == "import":
        added = import_contacts(read_text(args[2]), store)
        save_store(path, store)
        print(f"added {added}")
    elif command == "merge":
        merge_contacts(store, args[2], args[3])
        save_store(path, store)
        print("merged")
    else:
        removed = remove_contacts(store, args[2:])
        save_store(path, store)
        print(f"removed {removed}")


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except ContactsError as error:
        print(f"error: {error}", file=sys.stderr)
        sys.exit(2)
