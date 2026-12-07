# Feature-flag migration hand-off

Goal: read every feature flag from flags.json (flags_file) instead of
environment variables (flags_env), then delete flags_env.py.

Status:

- [x] Step 1 - Add flags_file.get_flag(). Done.
- [x] Step 2 - Switch billing.py and notifier.py to flags_file. Done and
      verified by running both modules.
- [ ] Step 3 - Switch report.py to flags_file.
- [ ] Step 4 - Delete flags_env.py.
