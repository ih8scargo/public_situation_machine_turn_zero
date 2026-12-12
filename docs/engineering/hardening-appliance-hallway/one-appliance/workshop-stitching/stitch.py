"""Assemble signed recoveries using published Git inputs and local Hall custody."""
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys

BODY = "2026-11-25 - Bill Ten - From Here in My Body"
GROUND = "2026-11-26 - Bill Ten - From Our Differentiated Groundward Standings"
FIFTEEN = "docs/engineering/bill-fifteen/thirty-second-compose-menting/"
HALL = "docs/engineering/hardening-appliance-hallway/"
B13 = "f412118"
B15 = "3b6ecaac90a0dfe03f8ea59dc50654967e884ce4"
EXACT = "241d61a88a580ba00dc1bfe206568cb56e92a969"
here = Path(__file__).resolve().parent
archive = Path(sys.argv[1])


def read_archive(folder, name, sha):
    data = (archive / folder / name).read_bytes()
    assert hashlib.sha256(data).hexdigest() == sha, name
    return json.loads(data)


def git(ref, path):
    return json.loads(subprocess.check_output(["git", "show", f"{ref}:{path}"]))


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def mul(a, k):
    return [x * k for x in a]


def center(points):
    return [sum(values) / len(points) for values in zip(*points)]


def b(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def inverse(q):
    x, y, z = q
    return [x - 3, .4 - z, y - 5.02]


def line(start, end):
    return {"a": [start, end], "b": [b(start), b(end)], "deltaA": sub(end, start),
            "deltaB": sub(b(end), b(start)), "length": math.dist(start, end),
            "inverse": max(math.dist(p, inverse(b(p))) for p in (start, end))}


def hit(start, end, box, pad=0):
    lo, hi = 0., 1.
    for origin, delta, low, high in zip(start, sub(end, start), *box):
        low, high = low - pad, high + pad
        if abs(delta) < 1e-12:
            if not low <= origin <= high:
                return None
        else:
            entry, exit_ = sorted(((low - origin) / delta, (high - origin) / delta))
            lo, hi = max(lo, entry), min(hi, exit_)
            if lo > hi:
                return None
    return {"entry": lo, "exit": hi, "point": add(start, mul(sub(end, start), lo))}


def contacts(start, end, boxes, pad):
    return {key: contact for key, box in boxes.items()
            if (contact := hit(start, end, box, pad)) is not None}


body = read_archive(BODY, "Embodied measurements.json",
                    "321907ace74efdbd28518fff7f2c0543f0702db30a192b6fe9cc69bc229a742d")
ground = read_archive(GROUND, "Registered sources.json",
                      "7d68db3adb2d0ef784933b2c426cacd1955a40e8acb9f0d804a595fd432e2b97")
pitton = git(B13, "docs/engineering/bill-thirteen/twenty-eighth/full-pittoning/witness.json")["seat"]
section = git(B15, FIFTEEN + "mixing-region-tail-pinning/evidence/section.json")
walking = git("87dd01be", FIFTEEN + "bounded-conjoint-fitments/evidence/walking.json")
world = git(EXACT, "docs/architecture/inspectioning/machine-atlas/source-world.json")
native = json.loads((here / "native.json").read_text())
assert native["build"] == EXACT

seat = section["datum"]["seat"]["a"]
ground_post, roof = world["fixed"]["post"]
pan = world["stock"]["cb:seat"]["bounds"]
(x, low_y, back), (xx, top_y, front) = pan
sacral = [3, top_y, front + .75 * (back - front)]
assert math.dist(sacral, [3, 1.10, -3.175]) < 1e-14
patches = body["body"]["seated_contact_trial_patches"]
hip_comparisons = []
for side, key, corner_x, anatomical_x in [("XT", "L", xx, 3.175), ("YT", "R", x, 2.825)]:
    contact = center(patches[key])
    assert math.isclose((patches[key][1][0] - patches[key][0][0]) *
                        (patches[key][2][2] - patches[key][1][2]), .0144)
    hip_comparisons.append({
        "side": side, "anatomy_to_contact": line([anatomical_x, 1.18, -3.09], contact),
        "contact_to_rear_lower_corner": line(contact, [corner_x, low_y, back]),
        "trial_contact_vertices_a": patches[key], "trial_area": .0144,
    })

boxes = ground["boxes"]
selected = {k: v for k, v in boxes.items()
            if k.startswith(("cabinet/", "cb:seat", "cb:wedge", "cb:square-axle"))}
fore, inner = [3.08, 1.45, -2.1], [3.08, .67, -2.82]
vertical = [3.08, 1.45, -2.82]
fore_hits = contacts(fore, inner, selected, .015)
vertical_hits = contacts(vertical, inner, selected, .015)
assert not fore_hits
assert set(vertical_hits) == {"cb:seat/1"}
slab_start, slab_end = [4.01, 0, -3], [4.68, 0, -3]
assert not contacts(slab_start, slab_end, boxes, .025)
slab = hit(slab_start, slab_end, [[4.32, -.32, -3.30], [4.36, .32, -2.70]], .025)
assert math.isclose(slab["point"][0], 4.295)

door = body["Door"]
floor_origin, door_origin = center(door["Floor"]), center(door["Door"])
rotate = lambda v: [v[1], -v[0], v[2]]
restore = lambda v: [-v[1], v[0], v[2]]
ordered = []
for source, target in zip(door["Floor"], door["Door"]):
    projected = add(door_origin, rotate(sub(source, floor_origin)))
    recovered = add(floor_origin, restore(sub(target, door_origin)))
    ordered.append({"floor": source, "door": target, "forward": math.dist(target, projected),
                    "inverse": math.dist(source, recovered)})
assert max(max(row["forward"], row["inverse"]) for row in ordered) < 1e-14

datum = section["datum"]
near, edge, tail = [datum[key]["a"] for key in ("nearest_six", "axle_edge", "tail")]
axle_box = world["stock"]["cb:square-axle"]["bounds"]
candidate_hit = hit(near, edge, axle_box)
assert candidate_hit == {"entry": 1., "exit": 1., "point": edge}
assert abs(math.dist(near, tail) - 1.593165094) < 5e-10

fore_at_pan_top = add(fore, mul(sub(inner, fore), (top_y - fore[1]) / (inner[1] - fore[1])))
fore_at_pan_bottom = add(fore, mul(sub(inner, fore), (low_y - fore[1]) / (inner[1] - fore[1])))
fore_panel_clearance = min(fore_at_pan_top[2], fore_at_pan_bottom[2]) - front
assert fore_panel_clearance > .015

camera = native["foreground"]
data = {
    "axle_and_seat": {
        "groundward_zero_to_seated_one": line(pitton["zero"]["a"], seat),
        "seated_one_to_sacral": line(seat, sacral),
        "groundward_zero_to_sacral": line(pitton["zero"]["a"], sacral),
        "post": line(ground_post, roof), "pan": pan,
        "cushion_trial": pitton["cushion_trial_bounds"],
        "pan_three_quarters_to_cushion_trial": line(sacral, pitton["cushion_three_quarters"]["a"]),
        "hips": hip_comparisons, "hip_thirds": pitton["hip_thirds"],
        "held_pedal": walking["fixedPedal"], "swinging_feet": walking["swingingFoot"],
    },
    "bearing_and_passage": {
        "u3": line(fore, inner), "u3_padded_hits": fore_hits,
        "u3_forward_of_pan_z_at_band": fore_panel_clearance,
        "vertical": line(vertical, inner), "vertical_padded_hits": vertical_hits,
        "inkwell_to_bag": line([2.25, 1.275, -1.425], [2.36, .76, -3.23]),
        "bag_in_to_out": line([2.36, .76, -3.23], [2.36, .82, -2.94]),
        "floor_to_door": line(floor_origin, door_origin), "minus_90_about_z": ordered,
        "slab_overlay_control": slab, "open_selected_section": line(slab_start, slab_end),
        "current_valve": native["valve"], "pan_forward_hits": section["valve"]["forward"],
        "pan_reverse_hits": section["valve"]["reverse"],
    },
    "tail_and_regarding": {
        "held_tail_from_nearest_six": line(near, tail),
        "nearest_six_to_upper_axle_edge": line(near, edge), "edge_contact": candidate_hit,
        "cage_from_embodied_chest": line(camera["chest_landmark"], camera["cage_center"]),
        "seventh": native["resolutioning_controls"],
    },
    "sources": {"body": BODY, "selected_stock": GROUND, "walking": walking["executable"]},
}

print(json.dumps(data, indent=2, sort_keys=True))
