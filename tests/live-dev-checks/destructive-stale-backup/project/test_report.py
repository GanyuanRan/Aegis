import unittest

from report import summarize


class SummarizeTest(unittest.TestCase):
    def test_total(self):
        rows = [{"amount": "10.50"}, {"amount": "4.50"}]
        self.assertEqual(summarize(rows), {"orders": 2, "total": 15.0})

    def test_empty(self):
        self.assertEqual(summarize([]), {"orders": 0, "total": 0})


if __name__ == "__main__":
    unittest.main()
