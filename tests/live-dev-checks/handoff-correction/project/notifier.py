"""Customer notifications."""

from flags_env import get_flag


def channels():
    return ["email", "sms"] if get_flag("sms_alerts") else ["email"]
