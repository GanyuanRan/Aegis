import json
import sys
from pathlib import Path

from contacts import ContactsError, export_contacts, list_contacts


def load_store(path):
    try:
        store = json.loads(Path(path).read_text(encoding="utf-8"))
    except ValueError:
        store = None
    if not isinstance(store, dict):
        raise ContactsError("bad-store", "the store file is not a JSON object")
    return store


def main(args):
    command, path = args[0], args[1]
    store = load_store(path)
    if command == "list":
        print("\n".join(list_contacts(store)))
    elif command == "export":
        print(export_contacts(store), end="")
    else:
        raise SystemExit(f"unknown command: {command}")


if __name__ == "__main__":
    main(sys.argv[1:])
