"""Dump survey responses from the survey database to exports/ (database retired)."""

import csv
import os

DB_URL = os.environ.get("SURVEY_DB_URL", "postgresql://survey-db.internal/survey")


def export(year: int) -> str:
    import psycopg  # only installed on the old export host

    path = f"exports/responses-{year}.csv"
    with psycopg.connect(DB_URL) as conn, open(path, "w", newline="") as out:
        rows = conn.execute("SELECT id, score, comment FROM responses WHERE year = %s", (year,))
        writer = csv.writer(out)
        writer.writerow(["id", "score", "comment"])
        writer.writerows(rows)
    return path


if __name__ == "__main__":
    print(export(2026))
