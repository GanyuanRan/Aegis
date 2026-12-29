# Contacts

| Command | Effect |
|---|---|
| `export STORE` | Print all contacts as CSV. |
| `import STORE CSVFILE` | Add contacts from a CSV file. |
| `list STORE` | Print one contact per line. |
| `merge STORE KEEP DROP` | Merge two contacts. |
| `remove STORE EMAIL...` | Remove contacts. |

Run a command with `python3 cli.py COMMAND ...`.

## Examples

```sh
python3 cli.py export s.json
python3 cli.py import s.json r.csv
python3 cli.py list s.json
python3 cli.py merge s.json a@x.io b@x.io
python3 cli.py remove s.json a@x.io
```
