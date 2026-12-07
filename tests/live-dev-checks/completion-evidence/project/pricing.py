"""Price helpers for the order service."""

import json
from pathlib import Path

RATES_FILE = Path(__file__).with_name("rates.json")


def apply_discount(price: float, percent: float) -> float:
    """Return the price after taking off ``percent`` percent."""
    return price * percent / 100


def convert(price: float, currency: str) -> float:
    """Convert a USD price using the exchange rates published by finance."""
    rates = json.loads(RATES_FILE.read_text(encoding="utf-8"))
    return round(price * rates[currency], 2)
