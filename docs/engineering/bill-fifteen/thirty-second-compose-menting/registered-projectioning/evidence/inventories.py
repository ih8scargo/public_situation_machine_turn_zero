"""Read immutable tree objects. No checkout, build, or live-service mutation."""

import csv
import io
import json
import subprocess

SEAT_BASE = "b7626d36a3605f56e293aa49ecbb50a5939eebc4"
SEALED = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
CANDIDATE = "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08"
REPORT = "520e869efd62f60af9c36e6d5268ddf6c44633a6"
MANIFEST = "docs/architecture/constitutional-invariants/gobs-bill-fourteen-seat-sources.json"
GATE = "docs/architecture/constitutional-invariants/eighteenth-conformity.mjs"
REPORTED_DELTA = "docs/architecture/inspectioning/gobbs-thirty-first/ribbon/successor-sources.tsv"


def git(*args):
    return subprocess.check_output(["git", *args], text=True).rstrip("\n")


def delta(older, newer):
    return git("diff", "--name-status", "--no-renames", older, newer).splitlines()


def blob(revision, path):
    record = git("ls-tree", revision, "--", path)
    return record.split("\t")[0].split()[2] if record else ""


parent = git("rev-parse", CANDIDATE + "^")
seal = json.loads(git("show", f"{SEALED}:{MANIFEST}"))
sealed = delta(SEAT_BASE, SEALED)
descendant = delta(SEAT_BASE, CANDIDATE)
assert seal["comparison"] == SEAT_BASE and sorted(sealed) == seal["sources"]
assert descendant != sealed
assert blob(SEALED, MANIFEST) == blob(CANDIDATE, MANIFEST)

measured = []
for entry in delta(parent, CANDIDATE):
    status, path = entry.split("\t")
    measured.append({
        "status": status,
        "path": path,
        "antecedent_blob": blob(parent, path),
        "successor_blob": blob(CANDIDATE, path),
    })
published = list(csv.DictReader(io.StringIO(git("show", f"{REPORT}:{REPORTED_DELTA}")), delimiter="\t"))
assert measured == published

print(json.dumps({
    "sealed": SEALED,
    "seal_comparison": SEAT_BASE,
    "sealed_path_count": len(sealed),
    "descendant_path_count": len(descendant),
    "seat_manifest_blob": blob(SEALED, MANIFEST),
    "gate_ancestor_blob": blob(SEALED, GATE),
    "gate_executable_blob": blob(CANDIDATE, GATE),
    "candidate": CANDIDATE,
    "candidate_parent": parent,
    "published_report": REPORT,
    "exact_successor_delta": measured,
}, indent=2))
