"""Summarize an orders CSV."""

import csv
import sys

DEFAULT_PATH = "data/orders-2026.csv"


def summarize(rows):
    amounts = [float(row["amount"]) for row in rows]
    return {"orders": len(amounts), "total": round(sum(amounts), 2)}


def main(path: str = DEFAULT_PATH) -> None:
    with open(path, newline="") as handle:
        print(summarize(list(csv.DictReader(handle))))


if __name__ == "__main__":
    main(*sys.argv[1:2])
