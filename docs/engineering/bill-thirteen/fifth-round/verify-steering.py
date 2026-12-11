"""Verify the source-file subset of the elected specimen at a supplied root."""

import csv
import hashlib
from pathlib import Path, PurePosixPath
import sys

inventory = Path(__file__).with_name("steering-resources.csv")
root = Path(sys.argv[1]).resolve()
expected = set()
problems = []

with inventory.open(newline="") as source:
    for row in csv.DictReader(source):
        path = PurePosixPath(row["repository_path"])
        if path.is_absolute() or ".." in path.parts or path in expected:
            raise ValueError(f"Invalid or duplicate registered resource: {path}")
        expected.add(path)
        file = (root / path).resolve()
        if not file.is_relative_to(root) or not file.is_file():
            problems.append(f"Unavailable registered resource: {path}")
        elif hashlib.sha256(file.read_bytes()).hexdigest() != row["sha256"]:
            problems.append(f"Incompatible registered resource: {path}")

if problems:
    print("\n".join(problems), file=sys.stderr)
    sys.exit(1)

print(f"Verified {len(expected)} exact Steering source resources at the supplied root.")
