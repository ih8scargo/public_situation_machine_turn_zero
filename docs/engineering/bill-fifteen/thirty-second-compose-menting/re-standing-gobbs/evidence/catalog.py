"""Carry the historical YELLOW inventory to immutable current source addresses."""

import csv
import io
import re
import subprocess
import sys

OLD = "17d62d284bc9d1b2e85c8b19b4923bec4e6702af"
CURRENT = "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08"
LEDGER = "docs/engineering/bill-fifteen/succeeding-building-round/test-inventory.tsv"
ASSERTION = re.compile(r"\b(?:assert(?:_in_delta|_raise|_receive)?|refute(?:_receive)?|expect)\b")


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


prior = csv.DictReader(io.StringIO(git("show", f"{OLD}:{LEDGER}")), delimiter="\t")
writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
writer.writerow(("path", "source_revision", "old_blob", "current_blob", "source_delta",
                 "candidate_assertion_lines", "assertion_status"))
count = 0
for row in prior:
    if row["proposed_disposition"] != "YELLOW":
        continue
    count += 1
    path = row["path"]
    current = git("ls-tree", CURRENT, "--", path)
    blob = current.split()[2] if current else ""
    if not blob:
        delta = "absent-at-head"
        candidates = ""
    else:
        delta = "exact-old-bytes" if blob == row["blob"] else "changed"
        lines = git("show", f"{CURRENT}:{path}").splitlines()
        candidates = ",".join(str(i) for i, line in enumerate(lines, 1) if ASSERTION.search(line))
    writer.writerow((path, CURRENT, row["blob"], blob, delta, candidates, "see assertion ledger; remaining pending"))
assert count == 162
