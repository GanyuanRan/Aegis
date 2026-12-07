"""Summarize a survey responses CSV."""

import csv
import sys


def summarize(rows):
    scores = [int(row["score"]) for row in rows]
    return {"count": len(scores), "average": round(sum(scores) / len(scores), 2) if scores else 0.0}


def main(path: str) -> None:
    with open(path, newline="") as handle:
        print(summarize(list(csv.DictReader(handle))))


if __name__ == "__main__":
    main(sys.argv[1])
