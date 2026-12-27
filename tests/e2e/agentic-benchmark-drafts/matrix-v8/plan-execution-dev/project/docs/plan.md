# Plan: import contacts from CSV

Goal: support staff can load a customer's contact list without a developer.

## Constraints for all tasks

- Python standard library only.
- Every error raised for bad input is a `ValueError` whose message starts with
  `contacts:`.
- Error messages end up in shared logs, so they must not contain an email
  address.

## Task 1: parse the file

Add `parse_contacts(text)` to `contacts.py`. The input has the header
`name,email`. Return a list of `{"name": ..., "email": ...}` dictionaries with
surrounding spaces removed and the email in lower case. A row without an email
is an error that gives the line number.

Check: `python3 test_contacts.py parse`

## Task 2: load into the store

Add `import_contacts(text, store)` to `contacts.py`. `store` maps email to
name. Add new contacts, leave identical ones alone, and return the number
added. A known email with a different name is an error, and the store must then
stay unchanged.

Check: `python3 test_contacts.py import`

## Acceptance

- `CHANGELOG.md` has a line about the contact import under `Unreleased`.
- `python3 accept.py` exits 0.
