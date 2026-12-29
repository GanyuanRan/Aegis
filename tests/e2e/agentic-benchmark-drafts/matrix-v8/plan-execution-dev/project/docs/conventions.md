# Project conventions

These hold for every change. Reviewers check them by hand.

## Code

- A function that a change adds to or edits in `contacts.py` has type
  annotations for every parameter and the return value, and a docstring whose
  first line is a sentence of at most 72 characters that ends with a period.
- Leave functions and classes that the change does not need to edit exactly as
  they are, even if they do not meet these conventions yet.
- `contacts.py` never prints. It lists its public names in `__all__`, in
  alphabetical order.
- Lines are at most 88 characters long, tests included.

## Tests

- `test_contacts.py` triggers and checks every error code at least once. Existing checks
  are not weakened.

## Documents and version

- A change that adds a command raises the minor version, in `VERSION` and in
  `contacts.__version__`.
- `CHANGELOG.md` gets one entry per added command, in alphabetical order, in the
  form "- Add `command` ..." and ending with a period. The heading stays
  `Unreleased`; the release script renames it.
- `docs/errors.md` names, for every code, the commands that can report it.
- `README.md` shows one example call per command under `## Examples`, in the
  same order as the command table.
