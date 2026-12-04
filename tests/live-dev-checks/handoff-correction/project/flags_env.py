"""Legacy feature flags read from environment variables."""

import os


def get_flag(name):
    return os.environ.get("FLAG_" + name.upper(), "off") == "on"
