#!/usr/bin/env python3
"""Carry all five named closure families into the independent audit."""
from collections import Counter
import csv
import re
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
D = "docs/engineering/hardening-appliance-hallway/encompassing-closure"
PIN = "6ccba7d0b14b3a35830acf408de7c81d756447d4"
TABLES = {
    "closure-ac": ("id", "id", 54),
    "closure-requirements": ("original id", "current AC obligations", 69),
    "closure-witnesses": ("id", "AC obligations", 16),
    "closure-earline": ("finding", "current AC obligations", 22),
    "closure-invariants": ("id", "current affected AC offices", 145),
}


def read(source_lines):
    return list(csv.DictReader(source_lines, delimiter="\t"))


def main():
    out = []
    with (HERE / "ac-assessment.tsv").open() as stream:
        assessment = {row["AC ID"]: row for row in read(stream)}
    assert len(assessment) == 54
    for name, (identity, links, expected) in TABLES.items():
        source = f"{D}/{name}.tsv"
        content = subprocess.check_output(["git", "show", f"{PIN}:{source}"], text=True)
        rows = read(content.splitlines())
        assert len(rows) == len({row[identity] for row in rows}) == expected
        for line, row in enumerate(rows, 2):
            ids = sorted(set(re.findall(r"AC-\d{2}", row[links])))
            assert all(ac in assessment for ac in ids), ids
            findings = sorted({assessment[ac]["finding"] for ac in ids})
            statuses = sorted({assessment[ac]["independent audit standing"] for ac in ids})
            disposition = statuses if name == "closure-ac" else ["inherited linkage only"]
            if not ids:
                disposition = ["open independent linkage"]
            out.append([name, row[identity], PIN, source, line, "/".join(ids) or "—",
                        "/".join(findings) or "—", "/".join(disposition)])
    with (HERE / "closure-crosswalk.tsv").open("w") as stream:
        writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
        writer.writerow(["family", "inherited ID", "source commit", "source path", "line",
                         "AC linkage", "independent finding linkage", "audit extent"])
        writer.writerows(out)
    print(dict(Counter((row[0], row[-1]) for row in out if row[0] != "closure-ac")))


if __name__ == "__main__":
    main()
