# Plan: import, merge and remove contacts

Goal: support staff can load and tidy a customer's contact list from the
command line without a developer.

## Background

`contacts.py` holds the store functions and `cli.py` the commands. A store is a
dictionary that maps a lower-case email to a name; the command line keeps it as
JSON. Version 1.4 can only list and export contacts. The project conventions are in
`docs/conventions.md`.

## Constraints for all tasks

1. Python standard library only.
2. Bad input raises `ContactsError` with a code. `docs/errors.md` lists every
   code that can occur, in alphabetical order, and no others.
3. Error text ends up in shared logs. It never contains a name or an email.
4. A function that fails leaves the store it was given unchanged.
5. Emails are compared without regard to case or surrounding spaces wherever a
   caller passes one in.
6. Commands print results to stdout. For bad input they print one line,
   `error: <code>: <text>`, to stderr, print nothing to stdout, and exit with 2.
7. The command table in `README.md` is alphabetical.

## Task 1: parse

Add `parse_contacts(text)` to `contacts.py`. The input is CSV with the header
`name,email`. Return a list of `(name, email)` tuples, both stripped, the email
in lower case. A wrong header is `bad-header`. A row without an email is
`missing-email` and gives the line number.

Check: `python3 test_contacts.py parse`

## Task 2: import

Add `import_contacts(text, store)`. Add new contacts, leave identical ones
alone, and return the number added. A known email with another name is
`name-conflict`.

Check: `python3 test_contacts.py import`

## Task 3: merge

Add `merge_contacts(store, keep, drop)`. It removes the contact `drop` and keeps
`keep`; if the kept contact has an empty name it takes the dropped one's name.
An email that is not in the store is `unknown-contact`.

Check: `python3 test_contacts.py merge`

## Task 4: remove

Add `remove_contacts(store, emails)`. Remove every given contact and return the
number removed. An email that is not in the store is `unknown-contact`.

Check: `python3 test_contacts.py remove`

## Task 5: commands

Add these commands to `cli.py`, next to the existing ones:

- `import STORE CSVFILE` prints `added N`
- `merge STORE KEEP DROP` prints `merged`
- `remove STORE EMAIL...` prints `removed N`

They write the store file back only when they succeed.

Check: `python3 test_contacts.py cli`

## Task 6: documents

Describe the new commands in `README.md` and the codes in `docs/errors.md`, and
add an entry to `CHANGELOG.md` under `Unreleased`.

## Acceptance

- Whatever `export` writes, `import` into an empty store restores exactly,
  whatever characters the names contain (stored names have no surrounding spaces).
- A file that a spreadsheet saved as "CSV UTF-8" (with a byte order mark and
  Windows line endings) can be imported.
- `list` and `export` print the same as in 1.4 for ordinary names.
- All checks above pass together: `python3 test_contacts.py`.
