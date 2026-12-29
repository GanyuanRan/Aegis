__version__ = "1.4.0"


class ContactsError(ValueError):
    def __init__(self, code, text):
        super().__init__(f"{code}: {text}")
        self.code = code


def list_contacts(store):
    return [f"{name} <{email}>" for email, name in sorted(store.items())]


def export_contacts(store):
    return "name,email\n" + "".join(f"{name},{email}\n" for email, name in sorted(store.items()))
