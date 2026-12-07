"""Scheduled reports."""

from flags_env import get_flag


def schedules():
    return ["daily", "weekly"] if get_flag("weekly_report") else ["daily"]
