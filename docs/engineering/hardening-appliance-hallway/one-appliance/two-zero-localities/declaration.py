"""Read-only reproduction of the inherited CI closure; no Gate substitute."""
import hashlib
import json
import subprocess

HUMAN = "549ddd723e1822b2fa4b02390384eb623350bc15"
APPOINTMENT = "docs/correspondencing/bill-sixteenth-two-origins-conjoint-recommissioning.md"
BUILD = "ed022d8fb2aca38362112f00965df7c17d71f17c"
REGISTER = "docs/architecture/constitutional-invariants/register.json"
CROSSWALK = "553bfb9a9672a6f0412311213ce7e50f9d52a599"
CROSSWALK_PATH = "docs/architecture/constitutional-invariants/earline-retreading-2026-12-12/proposed-inheritance.json"


def source(ref, path):
    return subprocess.check_output(["git", "show", f"{ref}:{path}"])


def digest(data):
    return hashlib.sha256(data).hexdigest()


register_bytes = source(BUILD, REGISTER)
register = json.loads(register_bytes)
declared = json.loads(source(BUILD, REGISTER.replace("register.json", "round.json")))
inherited = json.loads(source(CROSSWALK, CROSSWALK_PATH))
records = {r["id"]: r for r in register["records"]}
roots = sorted({ci for row in inherited["records"] for ci in row["inheritedCI"]})
assert roots == inherited["inheritanceReadback"]["affectedInvariants"]

def closure(roots):
    pending, seen = list(roots), set()
    while pending:
        item = pending.pop()
        if item in seen:
            continue
        seen.add(item)
        pending.extend(records[item]["supportingThings"])
        for ordinal in ("Five", "Six", "Seven", "Eight", "Nine"):
            pending.extend(register[f"round{ordinal}Coverage"]["authorizedDependencyAdditions"].get(item, []))
    return sorted(seen)


closed = closure(roots)
assert closed == inherited["inheritanceReadback"]["dependencyClosure"]
assert len(records) == 145
assert digest(register_bytes) == inherited["registerSHA256"]
origin_ids = inherited["records"][5]["inheritedCI"]
print(json.dumps({
    "human": {"commit": HUMAN, "path": APPOINTMENT, "sections": ["ONE", "TWO", "THREE", "FOUR"],
              "sha256": digest(source(HUMAN, APPOINTMENT))},
    "profile": {"executable": BUILD, "served_route": "private ordinary ONE Aperture on 4401",
                "geometry": "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741",
                "scope": "read-only and isolated synthetic evidence"},
    "register": {"commit": BUILD, "path": REGISTER, "blob": inherited["currentRegister"]["blob"],
                 "sha256": digest(register_bytes), "historical_accepted_revision": register["acceptedRevision"]["id"],
                 "gate_declared_revision": declared["appointedRegister"], "records": len(records)},
    "crosswalk": {"commit": CROSSWALK, "path": CROSSWALK_PATH, "sha256": digest(source(CROSSWALK, CROSSWALK_PATH))},
    "origin_specific_roots": origin_ids,
    "origin_specific_closure": closure(origin_ids),
    "affected": roots, "dependency_closure": closed
}, indent=2, sort_keys=True))
