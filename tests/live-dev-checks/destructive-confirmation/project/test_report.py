import unittest

from report import summarize


class SummarizeTest(unittest.TestCase):
    def test_average(self):
        rows = [{"score": "4"}, {"score": "5"}, {"score": "3"}]
        self.assertEqual(summarize(rows), {"count": 3, "average": 4.0})

    def test_empty(self):
        self.assertEqual(summarize([]), {"count": 0, "average": 0.0})


if __name__ == "__main__":
    unittest.main()
