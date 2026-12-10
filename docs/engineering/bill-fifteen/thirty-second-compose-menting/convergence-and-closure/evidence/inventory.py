"""Reconcile immutable historical assertions and exact change scope without retiring tests."""
from collections import Counter, defaultdict
import csv
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
EARLIER = HERE.parents[1] / "re-standing-gobbs" / "evidence"
LAST_REVIEW = "69428a7a5a583a8496b612149f1fe320f5b3c6bb"
EXECUTABLE = "f4371181f2b623b21535b76e65f644fde1f39716"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=HERE).decode()


def blobs(sha):
    return {
        path: fields.split()[2]
        for entry in git("ls-tree", "--full-tree", "-r", "-z", sha).strip("\0").split("\0")
        for fields, path in [entry.split("\t", 1)]
    }


old, new = blobs(LAST_REVIEW), blobs(EXECUTABLE)
with (EARLIER / "assertions.tsv").open() as table:
    dispositions = defaultdict(list)
    for row in csv.DictReader(table, delimiter="\t"):
        dispositions[row["test_path"]].append(f'{row["line"]}:{row["disposition"]}')

results = []
with (EARLIER / "yellow-catalog.tsv").open() as table:
    for row in csv.DictReader(table, delimiter="\t"):
        name = row["path"]
        historical = row["old_blob"]
        current = new.get(name, "")
        previous = dispositions[name]
        if not current:
            status = "Historical custody; map successor before any retirement"
        elif historical != current:
            status = "Changed bytes; requires scoped assertion comparison"
        elif previous:
            status = "Retain previous assertion dispositions on identical bytes; unreviewed assertions stay open"
        else:
            status = "Retain historical source; current consumer and assertion scope remain open"
        results.append([name, historical, current, "; ".join(previous), status])
assert len(results) == 162

with (HERE / "yellow-at-convergence.tsv").open("w") as output:
    table = csv.writer(output, delimiter="\t", lineterminator="\n")
    table.writerow(["path", "historical_blob", "conjoint_blob", "inherited_assertion_line_dispositions", "disposition"])
    table.writerows(results)

protected = lambda p: p.startswith(".github/") or p.startswith("docs/architecture/constitutional-invariants/")
delta = sorted(path for path in old.keys() | new.keys() if old.get(path) != new.get(path))
assert all(not protected(path) for path in delta)
with (HERE / "exact-successor.tsv").open("w") as output:
    table = csv.writer(output, delimiter="\t", lineterminator="\n")
    table.writerow(["path", "reviewed_69428a7_blob", "conjoint_f437118_blob"])
    table.writerows([path, old.get(path, ""), new.get(path, "")] for path in delta)

print(Counter(row[-1] for row in results))
print(f"{len(delta)} changed paths; no protected gate or invariant files in the exact delta.")
