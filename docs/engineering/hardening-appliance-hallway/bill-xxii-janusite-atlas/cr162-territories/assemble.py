"""Build the signed address worksheet from pinned public witnesses and the native replay."""
import argparse
import csv
import json
import math
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("entering_witness", type=Path)
parser.add_argument("successor_witness", type=Path)
parser.add_argument("entering_replay", type=Path)
parser.add_argument("successor_replay", type=Path)
args = parser.parse_args()

entering, successor, replay, next_replay = [
    json.loads(path.read_text()) for path in vars(args).values()
]
assert entering["build"] == replay["executable"] == "55581d3d99ee0bb2af50c1f8e9b81a6832925054"
assert successor["build"] == next_replay["executable"] == "057a98376de25379ea069bb8c4c61104d2e2f288"
assert {k: v for k, v in replay.items() if k != "executable"} == {
    k: v for k, v in next_replay.items() if k != "executable"
}


def inverse(point):
    x, y, z = point
    return x - 3, .4 - z, y - 5.02


def residual(values_a, values_b):
    return max(math.dist(a, inverse(b)) for a, b in zip(values_a, values_b, strict=True))


def original_record(label, count):
    occurrence = entering["synthetic_owner_local_roads"][label]
    assert occurrence["authored_order"] == list(range(1, count + 1))
    assert occurrence["adjacencies"] == count - 1
    a, b = (occurrence["geometry"][chart] for chart in "AB")
    section = occurrence["section"]
    square = occurrence["exact_square"]
    assert a["reciprocal"] == a["forward"][::-1] and b["reciprocal"] == b["forward"][::-1]
    assert square["faceA"] == square["inverseToA"]
    assert occurrence["left_writing"]["A"] == occurrence["left_writing"]["inverseToA"]
    chart_error = max(
        residual(a["forward"], b["forward"]),
        residual(square["faceA"], square["faceB"]),
        residual([section["A"]["head"], section["A"]["tail"]],
                 [section["B"]["head"], section["B"]["tail"]]),
    )
    assert chart_error < 1e-12
    assert occurrence["same_file_term_and_budget_in_both_charts"]
    assert occurrence["material_debit"] is None

    rows = []
    for address in occurrence["authored_order"]:
        previous = address - 1 if address > 1 else None
        following = address + 1 if address < count else None
        rows.append({
            "occurrence": label,
            "address": address,
            "predecessor": previous,
            "successor": following,
            "ordered_boundary": "first" if previous is None else "last" if following is None else "interior",
            "native_face": occurrence["originating_native_face"],
            "view_from": occurrence["from_chart"],
            "predecessor_turn": occurrence["predecessor"],
            "retained_turn": occurrence["turn"],
            "where": occurrence["where"],
            "a_xyz": None,
            "b_xyz": None,
            "section_orientation": None,
            "road_vertex": None,
            "head_tail_at_address": None,
            "shared_signed_frame": "same occurrence's A/B receiver, Head/Tail and carrier toes",
            "source": f"cage-ray-cr161-a-b.json#/synthetic_owner_local_roads/{label}/authored_order/{address - 1}",
        })
    adjacency = [[row["address"], row["successor"]] for row in rows if row["successor"] is not None]
    assert adjacency == [[i, i + 1] for i in range(1, count)]
    return {"rows": rows, "adjacency": adjacency,
            "source_packet": occurrence, "signed_chart_error": chart_error,
            "spatial_sample_count": len(a["forward"]),
            "missing": "No binding from an original authored address to its signed spatial point, section frame or boundary contact."}


first = original_record("first", 31)
second = original_record("second", 17)
assert first["source_packet"]["shape"] == second["source_packet"]["shape"]
assert first["source_packet"]["geometry"] == second["source_packet"]["geometry"]
new = successor["guarded_synthetic_in_order"]
assert [w["owner_course"] for w in new] == ["B", "A"]
assert [len(w["ordered_addresses"]) for w in new] == [17, 31]
assert [w["adjacencies"] for w in new] == [16, 30]
for record in new:
    assert record["same_file_term_and_budget"]
    assert record["originating_native_face"] == "A"
    assert record["incremental_debit"] == 0 and record["material_debit"] is None

base = {
    "entering_source": {
        "seal": "058a9e0e40f64cad34568e4fbb2606e21708ebbe",
        "ordinary_witness": entering["ordinary_witness"],
        "retained_31": first,
        "independent_17": second,
    },
    "successor_source": {
        "seal": "7968f2ba3cb7bae764b2922516ae8bb6f752ffbb",
        "ordinary_at_rest": successor["ordinary_at_rest"],
        "later_originator_receipts": new,
    },
    "pure_replay": replay,
    "pure_replay_successor": next_replay["executable"],
    "native_equal_except_executable": True,
}
folder = Path(__file__).resolve().parent
(folder / "evidence.json").write_text(json.dumps(base, ensure_ascii=False, indent=2, sort_keys=True) + "\n")
with (folder / "addresses.csv").open("w", newline="") as target:
    columns = list(first["rows"][0])
    writer = csv.DictWriter(target, fieldnames=columns, lineterminator="\n")
    writer.writeheader()
    writer.writerows(first["rows"] + second["rows"])
