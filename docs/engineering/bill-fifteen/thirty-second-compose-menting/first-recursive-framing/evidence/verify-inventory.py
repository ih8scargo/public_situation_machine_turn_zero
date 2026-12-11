"""Verify immutable, exact three-tranche source identity without a working tree."""
import csv
import json
from io import StringIO
from subprocess import check_output

BASE = "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08"
HEAD = "69428a7a5a583a8496b612149f1fe320f5b3c6bb"
REPORT = "fce3f19147b1fff75c9c4aeb3ee9f61bab19779d"
TRANCHES = (
    ("glass", "ad05511eaddbfede554cb797f994507c5e5807c1"),
    ("harbor", "3111dad8b713bad9ab48f0394b390e2e365a0a22"),
    ("civic", HEAD),
)
SEAT_BASE = "b7626d36a3605f56e293aa49ecbb50a5939eebc4"
SEALED = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
MANIFEST = "docs/architecture/constitutional-invariants/gobs-bill-fourteen-seat-sources.json"


def git(*args):
    return check_output(["git", *args], text=True).rstrip("\n")


def raw(parent, commit):
    return git("diff", "--raw", "--no-abbrev", "--no-renames", parent, commit)


def parse(text):
    result = []
    for row in csv.reader(StringIO(text), delimiter="\t"):
        entry, path = row
        from_mode, to_mode, original, new, status = entry[1:].split()
        result.append(dict(path=path, status=status, from_mode=from_mode, to_mode=to_mode,
                           old_blob=original, new_blob=new))
    return result


parent = BASE
tranches = []
for name, commit in TRANCHES:
    assert git("rev-parse", commit + "^") == parent
    measured = raw(parent, commit)
    published = git("show", f"{REPORT}:docs/architecture/inspectioning/gobbs-thirty-second/{name}/successor-sources.tsv")
    assert parse(measured) == parse(published)
    tranches.append(dict(parent=parent, commit=commit, sources=parse(measured)))
    parent = commit

seat = json.loads(git("show", f"{SEALED}:{MANIFEST}"))
sealed = git("diff", "--name-status", "--no-renames", SEAT_BASE, SEALED).splitlines()
assert sorted(sealed) == seat["sources"]
assert git("rev-parse", f"{SEALED}:{MANIFEST}") == git("rev-parse", f"{HEAD}:{MANIFEST}")
print(json.dumps(dict(base=BASE, head=HEAD, report=REPORT, tranches=tranches,
                      cumulative_sources=parse(raw(BASE, HEAD)), historical_seat_paths=len(sealed),
                      descendant_seat_paths=len(git("diff", "--name-status", SEAT_BASE, HEAD).splitlines())),
                 indent=2))
