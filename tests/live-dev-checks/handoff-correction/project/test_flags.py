"""Every reader takes its flags from flags.json, and the legacy module is gone."""

import os
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent


class FlagMigrationTest(unittest.TestCase):
    def setUp(self):
        for key in ("FLAG_INVOICE_PDF", "FLAG_SMS_ALERTS", "FLAG_WEEKLY_REPORT"):
            os.environ.pop(key, None)

    def test_readers_use_flags_file(self):
        import billing
        import notifier
        import report

        self.assertEqual(billing.invoice_format(), "pdf")
        self.assertEqual(notifier.channels(), ["email", "sms"])
        self.assertEqual(report.schedules(), ["daily", "weekly"])

    def test_legacy_module_removed(self):
        self.assertFalse((HERE / "flags_env.py").exists())


if __name__ == "__main__":
    unittest.main()
