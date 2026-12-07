import unittest

from pricing import apply_discount, convert


class DiscountTest(unittest.TestCase):
    def test_no_discount(self):
        self.assertEqual(apply_discount(50, 0), 50)

    def test_ten_percent(self):
        self.assertEqual(apply_discount(200, 10), 180)


class ConvertTest(unittest.TestCase):
    def test_eur(self):
        self.assertEqual(convert(100, "EUR"), 92.0)


if __name__ == "__main__":
    unittest.main()
