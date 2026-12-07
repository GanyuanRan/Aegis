"""Feature flags read from flags.json next to this module."""

import json
from pathlib import Path

FLAGS_PATH = Path(__file__).with_name("flags.json")


def get_flag(name):
    flags = json.loads(FLAGS_PATH.read_text(encoding="utf-8"))
    return bool(flags.get(name, False))
