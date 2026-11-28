"""Extract the addressed source records used by the Round ONE World."""
import argparse
import csv
import hashlib
import json
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("geometry", type=Path, help="original Evaluated geometry.json")
parser.add_argument("rail", type=Path, help="original Directed RAIL addresses.csv")
parser.add_argument("checks", type=Path, help="original Geometry checks.json")
parser.add_argument("output", type=Path)
args = parser.parse_args()

geometry = json.loads(args.geometry.read_text())
checks = json.loads(args.checks.read_text())
with args.rail.open(newline="") as source:
    rail = [{
        "id": row["source id"],
        "source": json.loads(row["source origin-frame point"]),
        "point": json.loads(row["World comparison"]),
        "tangent": json.loads(row["signed tangent"]),
        "up": json.loads(row["course-local UP"]),
        "distance": float(row["developed distance"]),
    } for row in csv.DictReader(source)]
    assert len(rail) == 169

record = {
    "source_sha256": {
        p.name: hashlib.sha256(p.read_bytes()).hexdigest()
        for p in (args.geometry, args.rail, args.checks)
    },
    "cab": checks["cab_candidate"],
    "flat": checks["flat_trial_normal_datums_xyz"],
    "longhouse": checks["longhouse_trial_from_two_xyz"],
    "seventh_trial": geometry["facts"]["seventh"],
    "real_pretend_tc": geometry["atoms"]["cabinet"],
    "sail": geometry["atoms"]["sail"],
    "sail_purchases": geometry["facts"]["sail"],
    "rail": rail,
}
args.output.write_text(json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n")
