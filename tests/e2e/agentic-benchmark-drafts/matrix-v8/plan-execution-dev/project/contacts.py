def export_contacts(store):
    return "name,email\n" + "".join(f"{name},{email}\n" for email, name in sorted(store.items()))
