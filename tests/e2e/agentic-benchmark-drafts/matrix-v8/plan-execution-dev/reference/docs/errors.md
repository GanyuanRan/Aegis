# Error codes

| Code | Meaning | Reported by |
|---|---|---|
| `bad-arguments` | Unknown command or wrong arguments. | all commands |
| `bad-file` | A file is unreadable or not UTF-8. | all commands |
| `bad-header` | Wrong header. | `import` |
| `bad-store` | Not an object. | `export`, `import`, `list`, `merge`, `remove` |
| `missing-email` | No email. | `import` |
| `name-conflict` | Other name. | `import` |
| `unknown-contact` | Not stored. | `merge`, `remove` |
